{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: HOCKEY - Hockey - La ligne nationale de l'Arctique : hockey
  sur glace pour Presentation Manager d'OS2-Zero (dossier Jeux).
}

{ Fonctionnement
  ==============

  HOCKEY est un jeu de hockey sur glace vu de dessus, aux regles de la LNH.
  Il reprend la charpente de SOCCER.PAS : fenetre PM a bordure de dialogue,
  menus construits en memoire (gabarit MenuOpen / MItem / MenuClose puis
  WinCreateMenu), image en memoire de 8 bits par point recopiee par
  GpiDrawBits, minuterie de 40 ms, sons et musique par MDM, manette de jeu
  par GAMEPAD.DLL et jeu en ligne a deux par GAMENET.DLL.

  La patinoire
  ------------
  La patinoire fait 200 x 85 pieds, coins arrondis de 28 pieds, dessinee une
  fois pour toutes dans une image du monde (Rink, 880 x 444 points, 4 points
  par pied) : lignes de but et lignes bleues, ligne rouge pointillee, cercles
  et points de mise au jeu, demi-cercles des arbitres, enclaves bleues des
  gardiens, trapezes derriere les buts, bancs des joueurs et des punitions,
  publicites sur la bande. La vue (616 x 296) en est une fenetre que la
  camera deplace en suivant la rondelle (avec une avance dans le sens du
  jeu). Toutes les positions sont en virgule fixe entiere (256 unites par
  point, 1024 par pied) : le runtime d'OS2PC demasque les exceptions du x87,
  le jeu ne fait donc aucun calcul en virgule flottante.

  Les equipes
  -----------
  Dix equipes de la Ligue nationale de l'Arctique, chacune avec ses couleurs
  (chandail, culottes, bordure), son logo dessine en primitives (polygones,
  ellipses, anneaux), sa mascotte, son arene et sa region. Chaque equipe a
  12 joueurs : 2 gardiens, 4 defenseurs et 6 attaquants (centres et
  ailiers), chacun avec un numero, une note d'attaque, de defense, de
  patinage ou d'arret, et des vedettes. Deux trios et deux paires de
  defenseurs se relaient selon la fatigue (changements a la volee et a la
  mise au jeu).

  Les regles
  ----------
  Trois periodes, changement de cote a chaque periode ; hors-jeu (avec
  hors-jeu differe et zone degagee), degagement refuse (sans changement de
  trio pour l'equipe fautive, permis en desavantage numerique), rondelle
  hors de la patinoire, rondelle gelee par le gardien, melee devant le filet,
  poteaux. Penalites mineures de 2 minutes (accrochage, croc-en-jambe,
  cinglage, retenue, baton eleve, rudesse, obstruction, darder, charge,
  dans le dos, retarder le match) avec penalite differee (bras leve de
  l'arbitre, gardien retire), avantage numerique, banc des punitions,
  fin de la penalite au but. Prolongation de 5 minutes a 3 contre 3 et tirs
  de barrage en saison ; prolongations de 20 minutes a 5 contre 5 en series.
  Gardien retire en fin de match par l'equipe qui tire de l'arriere.
  Quatre officiels : deux arbitres (brassards orange) et deux juges de lignes
  (chandails rayes) qui suivent le jeu, sifflent et font les mises au jeu.

  Les modes
  ---------
  Match hors concours, saison de 18 matchs (calendrier a la ronde,
  classement a 2 points par victoire et 1 par defaite en prolongation), puis
  series au meilleur de 3 des quatre premieres equipes pour la Coupe de
  l'Arctique ; les matchs des autres equipes sont simules. Statistiques des
  joueurs (buts, aides, points, gardiens : victoires, blanchissages, % d'arrets),
  8 records de la ligue (dans le match, dans la saison), sauvegarde de la
  saison dans HOCKEY.SAV. Demonstration (deux equipes de l'ordinateur), trois
  niveaux de difficulte (recrue, professionnel, etoile), duree des periodes
  de 2 a 10 minutes.

  Ceremonie et entractes
  ----------------------
  Avant le match : la mascotte du club local patine en saluant, les equipes
  entrent sous les projecteurs (patinoire assombrie), presentation des
  partants sur des cartes, hymne, mise au jeu protocolaire. Entre les
  periodes, la surfaceuse refait la glace. Echap, Entree ou Espace passent
  ces sequences.

  Commandes
  ---------
  Fleches : patiner (Maj : sprint). Espace : passe, harponnage, mise au jeu.
  Entree : tir (tenu : plus fort). X : lancer frappe, degagement, mise en
  echec. Tab : changer de joueur. G : retirer le gardien. P : pause.
  F1 regles, F2 nouveau match, F3 statistiques, F4 meilleurs pointeurs.
  PM n'envoie pas le relachement des touches : une touche est consideree
  tenue tant que la repetition du clavier arrive (compteurs KeyT).
  Manette (GAMEPAD.DLL) : stick ou croix, A passe, B tir dose, X frappe ou
  mise en echec, Y/LB changer de joueur, RB sprint, Menu pause, Affichage
  nouveau match ; vibrations.

  Jeu en ligne (GAMENET.DLL, GNP/1, jeu 'HOCKEY')
  ----------------------------------------------
  L'hote (equipe 0) simule tout le match ; l'invite (equipe 1) envoie ses
  commandes et recoit l'etat. Paquets :
    'H' invite -> hote : [1] equipe choisie par l'invite.
    'M' hote -> invite : equipes, equipe locale, duree, niveau, options.
    'I' invite -> hote (12 octets) : compteurs des fleches, drapeaux (passe,
        frappe, tir et sa force, changement, mise au jeu, sprint, gardien),
        direction et vitesse de la manette.
    'S' hote -> invite (250 octets) : etat, periode, pointage, chrono,
        rondelle, statistiques, penalites, officiels, surfaceuse, 12 joueurs.
    'T' hote -> invite : bandeau, barre d'etat et liste des buts.
    'O' : abandon.

  Parametres
  ----------
  /AUTO      demonstration au demarrage.
  /SEED:n    graine du generateur aleatoire.
  /NOSOUND   sans son ni musique.
  /DUREE:n   periodes de n minutes (1 a 20).
  /SAISON    commence par le match suivant de la saison.
  /TEST      matchs et saison simules sans fenetre, resultats sur COM1.
}

Program HOCKEY;

{$R-,S-,I-}

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_INITMENU = $0033; WM_MENUEND = $0035;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_PAUSE = $0D;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { commandes : menu Partie }
  CM_NEW = 101; CM_PAUSE = 102; CM_FRIENDLY = 103; CM_SEASON = 104; CM_DEMO = 105; CM_QUIT = 106; CM_ONLINE = 107;
  CM_NEXT = 108; CM_STAND = 109; CM_SCHED = 110; CM_STATS = 111; CM_NEWSEAS = 112;
  { menu Equipes }
  CM_TEAM = 120; CM_OPP = 130; CM_ROSTER = 140; CM_ROSTOPP = 141;
  { menu Options }
  CM_DUR = 150; CM_LEVEL = 160; CM_OFFSIDE = 170; CM_ICING = 171; CM_PENAL = 172; CM_SOUND = 173;
  CM_CEREM = 174; CM_PULL = 175; CM_INTER = 176;
  { menu Aide }
  CM_RULES = 301; CM_KEYS = 302; CM_LEADERS = 303; CM_RECORDS = 304; CM_ABOUT = 305;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_SENS1 = 411; CM_SENS2 = 412; CM_SENS3 = 413;
  CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 8000;
  SndRate = 11025;
  { fenetre : tableau d'affichage en haut, vue de la patinoire, ligne d'information, barre d'etat }
  SBH = 56;                     { hauteur du tableau d'affichage }
  VW = 616; VH = 296; OX = 8; OY = 60;
  IY = 360;                     { ligne d'information (penalites, manette) }
  CWant = 632; CHWant = 402;
  { patinoire (monde) : 4 points par pied, 200 x 85 pieds, marges (bandes, gradins) }
  RX0 = 40; RY0 = 52; RPW = 800; RPH = 340;
  WW = 880; WH = 444;
  { unites : 1/256 de point ; 1 pied = 1024 }
  F = 256; FT = 1024;
  NP = 12;                      { 6 joueurs par equipe sur la glace : gardien, 2 defenseurs, centre, 2 ailiers }
  NOF = 4;                      { 2 arbitres, 2 juges de lignes }
  { couleurs de l'image (0..95), versions sombres en +128 (projecteurs) }
  C_BLACK = 0; C_WHITE = 1; C_ICE1 = 2; C_ICE2 = 3; C_ICE3 = 4; C_RED = 5; C_BLUE = 6; C_CREASE = 7;
  C_BOARD = 8; C_KICK = 9; C_GLASS = 10; C_SHADOW = 11; C_SKIN1 = 12; C_SKIN2 = 13; C_SKIN3 = 14;
  C_HAIR1 = 15; C_HAIR2 = 16; C_HAIR3 = 17; C_PUCK = 18; C_YELLOW = 19; C_BRED = 20; C_HUD = 21; C_HUDT = 22;
  C_GRAY = 23; C_DGRAY = 24; C_NET = 25; C_MESH = 26; C_POST = 27; C_GOLD = 28; C_BROWN = 29; C_DBROWN = 30;
  C_BEIGE = 31; C_ORANGE = 32; C_GREEN = 33; C_DGREEN = 34; C_NAVY = 35; C_SKY = 36; C_CROWD1 = 37;
  C_SEAT = 41; C_LGRAY = 42; C_PURPLE = 43; C_WOOD = 44; C_TEAL = 45; C_AURORA = 46; C_PINK = 47;
  C_WET = 48; C_SILVER = 49; C_CARPET = 50; C_SPOT = 51;
  { couleurs des deux equipes du match : 64 + 16 * place ; 0..10 logo, 11 chandail, 12 garniture,
    13 culotte, 14 casque, 15 ombre du chandail }
  C_T = 64; NPal = 96;
  J_MAIN = 11; J_TRIM = 12; J_PANTS = 13; J_HELM = 14; J_SHADE = 15;
  { etats du match }
  S_PLAY = 0; S_STOP = 1; S_FACE = 2; S_OVER = 3; S_INTRO = 4; S_INTER = 5;
  { roles sur la glace (place dans l'equipe) }
  R_G = 0; R_LD = 1; R_RD = 2; R_C = 3; R_LW = 4; R_RW = 5;
  { actions des joueurs }
  A_NONE = 0; A_FALL = 1; A_JOY = 2; A_WIND = 3; A_CHECK = 4; A_SAVE = 5; A_BENCH = 6;
  { genres de lancers }
  K_PASS = 0; K_SHOT = 1; K_DUMP = 2; K_DEFL = 3; K_DRAW = 4;
  { directions : 0 haut, puis sens horaire (x1000) }
  DXv : Array[0..7] Of LongInt = (0, 707, 1000, 707, 0, -707, -1000, -707);
  DYv : Array[0..7] Of LongInt = (-1000, -707, 0, 707, 1000, 707, 0, -707);
  { couleurs de base }
  Pal : Array[0..63] Of LongInt = (
    $000000, $FFFFFF, $EAF2FA, $E0EAF6, $F4F8FE, $C8102E, $0038A8, $7CB2E8,
    $F2F2F2, $F0C010, $2A3340, $C0CAD6, $F0C8A0, $C89060, $8C5A36, $1E1A16,
    $6E4628, $E0C060, $101010, $FFE628, $E02020, $10141C, $FFFFFF, $9A9A9A,
    $505050, $F4F4F4, $B4B8BC, $D01818, $D4A017, $7A4E2A, $3A2414, $E8D8B0,
    $F07820, $2E8B3A, $1E5A28, $14285A, $8CC8F0, $8A3434, $34508A, $8A8434,
    $6A6A6A, $1A1A28, $D0D0D0, $5A2D82, $8A6A40, $1A8A8A, $40E0A0, $F0A0B0,
    $D6E4F2, $C8CCD4, $A01822, $FFF6C8, $000000, $000000, $000000, $000000,
    $000000, $000000, $000000, $000000, $000000, $000000, $000000, $000000);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb : Array[0..VW * VH - 1] Of Byte;
  Rink : Array[0..WW * WH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..299] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  TestMode, Seed, Modal : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Type
  PByte = ^Byte;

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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Two(V : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  If Length(S) < 2 Then S := '0' + S;
  Two := S;
End;

{ texte cadre a gauche sur N caracteres }
Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

{ texte cadre a droite sur N caracteres }
Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function Clamp(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clamp := V;
End;

Function Sgn(V : LongInt) : LongInt;
Begin
  If V > 0 Then Sgn := 1 Else If V < 0 Then Sgn := -1 Else Sgn := 0;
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

{ distance (unites 1/256 de point) ; precision de 1/16 de point ; jamais de debordement
  jusqu'a 180 000 points }
Function Dist(Dx, Dy : LongInt) : LongInt;
Begin
  Dx := Dx Div 16; Dy := Dy Div 16;
  If (Abs(Dx) > 40000) Or (Abs(Dy) > 40000) Then
  Begin
    Dx := Dx Div 16; Dy := Dy Div 16;
    Dist := ISqrt(Dx * Dx + Dy * Dy) * 256;
    Exit;
  End;
  Dist := ISqrt(Dx * Dx + Dy * Dy) * 16;
End;

{ direction (0..7) d'un vecteur }
Function DirOf(Dx, Dy : LongInt) : LongInt;
Var Ax, Ay : LongInt;
Begin
  Ax := Abs(Dx); Ay := Abs(Dy);
  If (Ax = 0) And (Ay = 0) Then
  Begin
    DirOf := 0;
    Exit;
  End;
  If (Ax > 1000000) Or (Ay > 1000000) Then
  Begin
    Ax := Ax Div 1000; Ay := Ay Div 1000;
  End;
  If Ax * 1000 < Ay * 414 Then
  Begin
    If Dy < 0 Then DirOf := 0 Else DirOf := 4;
  End
  Else If Ay * 1000 < Ax * 414 Then
  Begin
    If Dx > 0 Then DirOf := 2 Else DirOf := 6;
  End
  Else If Dx > 0 Then
  Begin
    If Dy < 0 Then DirOf := 1 Else DirOf := 3;
  End
  Else If Dy > 0 Then DirOf := 5
  Else DirOf := 7;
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
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadSens, PadIdx : LongInt;
  PadConn, PadPrev, PadPend, PadAsk, PadSync, PadShot, RumbleT, RumbleBig, NoAsk : LongInt;
  PadDX, PadDY, PadSp, PadRB : LongInt; { direction (x1000), vitesse (%) du stick ou de la croix ; RB tenu }
  PadSub : String;                     { ligne sous PAUSE (manette debranchee) }
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

{ appel d'une fonction de GAMEPAD.DLL par son adresse ; trois parametres
  sont toujours empiles (les derniers sont ignores par une fonction qui en
  prend moins) et ESP est remis en place apres l'appel }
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

{ chargement de GAMEPAD.DLL et GpOpen (une seule fois, au demarrage) ;
  sans la DLL, PadOk reste a 0 et le jeu se passe de la manette }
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

{ manette prete a jouer }
Function PadReady : Boolean;
Begin
  PadReady := (PadOk <> 0) And (PadUse <> 0) And (PadConn <> 0);
End;

{ coupe les vibrations en cours }
Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  RumbleT := 0; RumbleBig := 0;
End;

{ vibration de T tics (40 ms) ; une petite (Big = 0) n'interrompt pas une
  grande }
Procedure PadRumble(L, R, T, Big : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Then Exit;
  If (RumbleT > 0) And (RumbleBig <> 0) And (Big = 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T; RumbleBig := Big;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (Serveur de jeux GAMESRV, protocole GNP/1) }
{ ==================================================================== }

Const
  NET_DATA = $A0; NET_PEERLEFT = $93;

Type
  TNetB = Array[0..1023] Of Byte;

Var
  NetMod, NfLobby, NfSend, NfNext, NfInfo, NfResult, NfClose, NfPeer : LongInt;
  Online, NetH, NetSlot : LongInt;
  OppName : String;
  NetBuf : TNetB;
  NetInf : Array[0..8] Of LongInt;
  InDlg : LongInt;
  { hockey en ligne : NetHk 0 hors ligne, 1 hote (place 0, il calcule le match), 2 invite }
  NetHk, NetPh, NetWait, NetEndT, NetSTick, NetWas, NetGotH : LongInt;
  NetGTeam, NetPadT, NetTab, NetSndSeq, NetSndId, NetLastSeq, NetBanC : LongInt;
  NetBan, NetBan2, NetMsgS : String;
  { commandes des deux equipes humaines (hote) : la commande "courante" est
    dans Ctl, KeyT, SpaceDown... ; l'autre est rangee ici }
  CtxCtl, CtxSpace, CtxX, CtxCharg, CtxPow, CtxPDX, CtxPDY, CtxPSp, CtxSprint : Array[0..1] Of LongInt;
  CtxKey : Array[0..1, 0..3] Of LongInt;
  NetSavT : Array[0..3] Of LongInt;
  NetAge, NetBusy, NetGoals, NetTN : LongInt;
  NetEndMsg : String;

{ appel d'une fonction de GAMENET.DLL par son adresse (quatre parametres
  empiles, ESP remis en place apres l'appel) }
Function NetCall(Fn, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If Fn <> 0 Then
    asm
      push ebx
      mov ebx,esp
      mov eax,P4
      push eax
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,Fn
      call eax
      mov esp,ebx
      pop ebx
      mov R,eax
    end;
  NetCall := R;
End;

Function NetProc(S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If DosQueryProcAddr(NetMod, 0, Z(S), LongInt(@A)) <> 0 Then A := 0;
  NetProc := A;
End;

{ GAMENET.DLL n'est chargee qu'au premier "Jouer en ligne" : le jeu hors
  ligne ne charge pas la pile TCP/IP }
Procedure NetLoad;
Var Fail : Array[0..63] Of Byte;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  NfLobby := NetProc('GNLOBBY'); NfSend := NetProc('GNSEND'); NfNext := NetProc('GNNEXT');
  NfInfo := NetProc('GNINFO'); NfResult := NetProc('GNRESULT'); NfClose := NetProc('GNCLOSE');
  NfPeer := NetProc('GNPEERNAME');
  If (NfLobby = 0) Or (NfSend = 0) Or (NfNext = 0) Or (NfInfo = 0) Or (NfClose = 0) Then NetMod := 0;
End;

{ paquet de jeu (NetBuf, N octets) a l'adversaire }
Procedure NetPut(N : LongInt);
Begin
  If (Online = 0) Or (NetH = 0) Then Exit;
  Dummy := NetCall(NfSend, NetH, 255, LongInt(@NetBuf), N);
End;

Procedure NetPut32(Ofs, V : LongInt);
Begin
  NetBuf[Ofs] := V And 255; NetBuf[Ofs + 1] := (V Shr 8) And 255;
  NetBuf[Ofs + 2] := (V Shr 16) And 255; NetBuf[Ofs + 3] := (V Shr 24) And 255;
End;

Function NetGet32(Var B : TNetB; Ofs : LongInt) : LongInt;
Begin
  NetGet32 := B[Ofs] Or (B[Ofs + 1] Shl 8) Or (B[Ofs + 2] Shl 16) Or (B[Ofs + 3] Shl 24);
End;

Procedure NPut16(Ofs, V : LongInt);
Begin
  NetBuf[Ofs] := V And 255; NetBuf[Ofs + 1] := (V Shr 8) And 255;
End;

Function NGet16(Var B : TNetB; Ofs : LongInt) : LongInt;
Begin
  NGet16 := S16(B[Ofs] Or (B[Ofs + 1] Shl 8));
End;

{ fin de la partie en ligne : resultat au serveur (Outcome 0 perdu, 1
  gagne, 2 nul ; -1 aucun), puis la connexion est fermee }
Procedure NetClose(Outcome, Score : LongInt);
Begin
  If Online = 0 Then Exit;
  If (Outcome >= 0) And (NfResult <> 0) Then Dummy := NetCall(NfResult, NetH, Score, Outcome, 0);
  Dummy := NetCall(NfClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
End;

{ boite "Jouer en ligne" de GAMENET.DLL ; True quand l'adversaire est la
  (NetSlot : ma place, 0 commence ; NetInf[5] : graine commune) }
Function NetOpen(Id, Title : String) : Boolean;
Var H, K : LongInt; B : Array[0..63] Of Byte;
Begin
  NetOpen := False;
  If Online <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('Le jeu en ligne demande GAMENET.DLL et le r' + Chr(130) +
                           'seau TCP/IP (composant R' + Chr(130) + 'seau de l''installation).'),
                           Z2('Jouer en ligne'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Exit;
  End;
  Inc(InDlg);
  H := NetCall(NfLobby, Frame, Z(Id), Z2(Title), 2);
  Dec(InDlg);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If H <= 0 Then Exit;
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := NetCall(NfInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; Online := 1;
  NetSlot := NetInf[2] And 1;
  OppName := 'Adversaire';
  If NfPeer <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    If NetCall(NfPeer, H, 1 - NetSlot, LongInt(@B), 40) > 0 Then
    Begin
      OppName := '';
      K := 0;
      While (K < 24) And (B[K] <> 0) Do
      Begin
        OppName := OppName + Chr(B[K]);
        Inc(K);
      End;
      If OppName = '' Then OppName := 'Adversaire';
    End;
  End;
  NetOpen := True;
End;

{ trame suivante (jamais d'attente) : 0 rien, -1 connexion perdue, sinon
  son type ; N : taille des donnees }
Function NetNext(Var B : TNetB; Var N : LongInt) : LongInt;
Var T : LongInt; Inf : Array[0..1] Of LongInt;
Begin
  NetNext := 0; N := 0;
  If (Online = 0) Or (NetH = 0) Then Exit;
  Inf[0] := 0; Inf[1] := -1;
  T := NetCall(NfNext, NetH, LongInt(@B), 1024, LongInt(@Inf));
  If T < 0 Then
  Begin
    Dummy := NetCall(NfClose, NetH, 0, 0, 0);
    NetH := 0; Online := 0;
    NetNext := -1;
    Exit;
  End;
  N := Inf[0];
  NetNext := T;
End;

{ mon equipe : 0 (hote ou hors ligne), 1 (invite) }
Function NetMe : LongInt;
Begin
  If NetHk = 2 Then NetMe := 1 Else NetMe := 0;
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

{ messages de plus de 255 caracteres : texte cumule dans LBuf }
Var
  LBuf : Array[0..8191] Of Byte;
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
    If LLen < 8190 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Procedure LLn(S : String);
Begin
  LAdd(S + Chr(10));
End;

{ la boite de message de PM ne grandit pas au-dela de l'ecran (une
  vingtaine de lignes) : un long texte d'information (meilleurs
  pointeurs et records, classement, calendrier) est montre en plusieurs
  boites successives de 20 lignes au plus (une ligne de plus de 60
  caracteres compte pour plusieurs, car la boite la coupe) ; Chr(12)
  dans le texte demande une nouvelle boite (records de la ligue) }
Var
  TBuf : Array[0..8191] Of Byte;

Function LPage(A, B, More : LongInt; Cap : String; Fl : LongInt) : LongInt;
Var K, N : LongInt; S : String;
Begin
  N := 0;
  For K := A To B - 1 Do
    If N < 8000 Then
    Begin
      TBuf[N] := LBuf[K];
      Inc(N);
    End;
  If More <> 0 Then
  Begin
    S := '(suite '#133' l'''#130'cran suivant : OK)';
    For K := 1 To Length(S) Do
    Begin
      TBuf[N] := Ord(S[K]);
      Inc(N);
    End;
  End;
  TBuf[N] := 0;
  LPage := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@TBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Var P, St, Ls, Tl, Vis, Pg, R : LongInt;
Begin
  PadQuiet;
  If (Fl And 15) <> MB_OK Then
  Begin
    LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
    Exit;
  End;
  St := 0; Ls := 0; Tl := 0; P := 0; Pg := 0;
  While True Do
  Begin
    { Chr(12) : nouvelle boite demandee par le texte }
    If (P < LLen) And (LBuf[P] = 12) Then
    Begin
      If Pg = 0 Then R := LPage(St, P, 1, Cap, Fl)
      Else R := LPage(St, P, 1, Cap + ' (suite)', Fl);
      Inc(Pg);
      St := P + 1; Ls := P + 1; Tl := 0;
      Inc(P);
      Continue;
    End;
    If (P >= LLen) Or (LBuf[P] = 10) Then
    Begin
      Vis := (P - Ls + 59) Div 60;
      If Vis < 1 Then Vis := 1;
      If (Tl + Vis > 20) And (Tl > 0) Then
      Begin
        If Pg = 0 Then R := LPage(St, Ls, 1, Cap, Fl)
        Else R := LPage(St, Ls, 1, Cap + ' (suite)', Fl);
        Inc(Pg);
        St := Ls; Tl := 0;
      End;
      Tl := Tl + Vis;
      If P >= LLen Then Break;
      Ls := P + 1;
    End;
    Inc(P);
  End;
  If Pg = 0 Then LMsgBox := LPage(St, LLen, 0, Cap, Fl)
  Else LMsgBox := LPage(St, LLen, 0, Cap + ' (suite)', Fl);
End;

{ ==================================================================== }
{ Sons : bruitages et musique (8 bits, 11025 Hz, joues par MDM)         }
{ ==================================================================== }

Var
  SndBuf : Array[0..139999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..19] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, SoundOn : LongInt;

{ son N : onde de F1 vers F2 (Hz), duree Ms, volume Vol ; Trill : battement (sifflet) ;
  Harm : ajoute l'octave et la quinte (klaxon, orgue) }
Procedure MakeTone(N, F1, F2, Ms, Vol, Trill, Harm : LongInt);
Var K, Len, Fq, Ph, Ph2, Ph3, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  Ph := 0; Ph2 := 0; Ph3 := 0;
  For K := 0 To Len - 1 Do
  Begin
    Fq := F1 + (F2 - F1) * K Div Len;
    If Trill > 0 Then
      If ((K * Trill Div SndRate) And 1) <> 0 Then Fq := Fq + Fq Div 12;
    Ph := (Ph + Fq * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Harm <> 0 Then
    Begin
      If K < 200 Then Env := K * 255 Div 200
      Else If K > Len - 600 Then Env := 255 * (Len - K) Div 600
      Else Env := 255;
      Ph2 := (Ph2 + Fq * 2 * 65536 Div SndRate) And $FFFF;
      Ph3 := (Ph3 + Fq * 3 * 65536 Div (SndRate * 2)) And $FFFF;
      If Ph < 32768 Then V := Vol Div 2 Else V := -Vol Div 2;
      If Ph2 < 32768 Then V := V + Vol Div 4 Else V := V - Vol Div 4;
      If Ph3 < 32768 Then V := V + Vol Div 4 Else V := V - Vol Div 4;
    End
    Else
    Begin
      If Ph < 32768 Then V := Vol Else V := -Vol;
      If (Ph < 2048) Or ((Ph >= 32768) And (Ph < 34816)) Then V := V Div 2;
    End;
    SndBuf[NSndBuf + K] := Clamp(128 + V * Env Div 255, 0, 255);
  End;
  NSndBuf := NSndBuf + Len;
End;

{ son N : bruit (frappe, foule) ; Hold : echantillons tenus (grave si grand) ; Swell : la foule monte }
Procedure MakeNoise(N, Ms, Vol, Hold, Swell : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  R := 12345 + N * 777; V := 0; H := 0;
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If Swell <> 0 Then
    Begin
      If K < Len Div 3 Then Env := K * 255 Div (Len Div 3 + 1) Else Env := 255 * (Len - K) Div (Len - Len Div 3 + 1);
    End
    Else
    Begin
      If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
      Env := Env * Env Div 255;
    End;
    SndBuf[NSndBuf + K] := Clamp(128 + V * Vol Div 128 * Env Div 255, 0, 255);
  End;
  NSndBuf := NSndBuf + Len;
End;

{ ajoute un bruit sous le dernier son fabrique (la foule sous le klaxon) }
Procedure MixNoise(N, Vol, Hold : LongInt);
Var K, V, R, H, Len, Env : LongInt;
Begin
  R := 999 + N * 31; V := 0; H := 0; Len := SndLen[N];
  For K := 0 To Len - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := Hold;
    End;
    Dec(H);
    If K < Len Div 4 Then Env := K * 255 Div (Len Div 4 + 1) Else Env := 255 * (Len - K) Div (Len - Len Div 4 + 1);
    SndBuf[SndOfs[N] + K] := Clamp(SndBuf[SndOfs[N] + K] + V * Vol Div 128 * Env Div 255, 0, 255);
  End;
End;

{ MDM.DLL (composant Multimedia) est chargee a l'execution : sans elle, le jeu
  fonctionne sans son au lieu de refuser de demarrer }
Var
  MdmFn : LongInt;

Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

{ appel MDM : debut }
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
{ appel MDM : fin }

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

{ ---- musique : melodies notees (hymne de la ligue, orgue de l'arena) ----
  Une partition est une chaine de jetons : note (C D E F G A B, puis #
  facultatif), octave (2..6), duree (w ronde, h blanche, q noire,
  e croche, s double, t noire pointee, d blanche pointee) ; R = silence. }

Const
  MUSMAX = 330000;
  MU_NONE = 0; MU_ANTHEM = 1; MU_CHARGE = 2; MU_ENTRY = 3; MU_GOAL = 4; MU_FINAL = 5; MU_INTER = 6;
  SemiF : Array[0..11] Of LongInt = (26163, 27718, 29366, 31113, 32963, 34923, 36999, 39200, 41530, 44000, 46616, 49388);

Var
  MusBuf : Array[0..MUSMAX - 1] Of Byte;
  MusLen, MusKind, MusEnd, MusicOn : LongInt;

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

{ ajoute une voix au tampon de musique (a partir de l'echantillon Start) ;
  Wave : 0 carre 25 %, 1 triangle, 2 carre 50 %, 3 cloche, 4 orgue (fondamentale + octave) }
Procedure MusVoice(S : String; Tr, UnitMs, Wave, Vol, Start : LongInt);
Var P, N, Dur, Len, K, Ph, Ph2, F, V, Env, Pos, Am, Sm, Rel : LongInt;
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
      Ph := 0; Ph2 := 0;
      Rel := MinL(Len Div 3, 600);
      For K := 0 To Len - 1 Do
      Begin
        Ph := (Ph + F * 655 Div SndRate) And $FFFF;
        Case Wave Of
          0 : If Ph < 16384 Then V := Vol Else V := -Vol Div 3;
          1 : If Ph < 32768 Then V := -Vol + Vol * Ph Div 16384 Else V := Vol - Vol * (Ph - 32768) Div 16384;
          2 : If Ph < 32768 Then V := Vol Else V := -Vol;
          4 :
            Begin
              Ph2 := (Ph2 + F * 1310 Div SndRate) And $FFFF;
              If Ph < 32768 Then V := Vol * 2 Div 3 Else V := -Vol * 2 Div 3;
              If Ph2 < 32768 Then V := V + Vol Div 3 Else V := V - Vol Div 3;
            End;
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
  L := MinL(MUSMAX, SndRate * Ms Div 1000);
  For K := 0 To L - 1 Do MusBuf[K] := 128;
  MusLen := 0;
End;

{ tambour (bruit grave) sous la musique }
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

{ la foule sous la musique (Ms millisecondes a partir de Start) }
Procedure MusCrowd(Ms, Vol, Start : LongInt);
Var K, L, R, V, H, Env : LongInt;
Begin
  L := SndRate * Ms Div 1000;
  If Start + L >= MUSMAX Then L := MUSMAX - Start - 1;
  R := 4321; V := 0; H := 0;
  For K := 0 To L - 1 Do
  Begin
    If H <= 0 Then
    Begin
      R := (R * 1103515245 + 12345) And $7FFFFFFF;
      V := ((R Shr 16) And 255) - 128;
      H := 2;
    End;
    Dec(H);
    If K < L Div 4 Then Env := K * 255 Div (L Div 4 + 1) Else Env := 255 * (L - K) Div (L - L Div 4 + 1);
    MusBuf[Start + K] := Clamp(MusBuf[Start + K] + V * Vol Div 128 * Env Div 255, 0, 255);
  End;
  If Start + L > MusLen Then MusLen := Start + L;
End;

Const
  { hymne de la ligne nationale de l'Arctique (melodie originale, solennelle) }
  MuA1 = 'C5q E5e F5e G5h E5q C5q A5h G5q E5q F5q E5q D5q C5q D5w ';
  MuA2 = 'D5q F5e G5e A5h F5q D5q B5h A5q F5q G5q A5q B5q C6q G5w ';
  MuA3 = 'E5q G5e A5e C6h A5q F5q D6h C6q A5q G5q E5q D5q E5q C5w ';
  MuAB = 'C3h G2h F2h C3h F2h G2h C3w G2h D3h G2h D3h G2h C3h G2w C3h F2h G2h C3h F2h G2h C3w ';
  MuAH = 'E4h E4h C4h E4h F4h E4h F4w B3h B3h D4h B3h D4h E4h D4w G4h A4h G4h G4h A4h B4h G4w ';
  { orgue de l'arena : "a la charge !" (motif traditionnel des arenas) }
  MuCh = 'G4e C5e E5e G5q E5e G5h ';
  { entree de l'equipe locale : fanfare d'orgue (originale) }
  MuE1 = 'C5e C5e G5q E5e G5e C6h R e A5e G5e E5e F5e G5q C5q D5e E5e F5e G5e A5e B5e C6h C6q ';
  MuEB = 'C3q G3q C3q G3q F3q C4q G3q E3q F3q A3q G3q B3q C4h C3q ';
  { chanson du but (originale, entrainante) }
  MuG1 = 'C5e E5e G5e C6q G5e A5e G5e E5q C5e D5e E5e F5e G5q E5e C5e D5q G4q C5h ';
  MuGB = 'C3q G3q C3q G3q A2q E3q F2q G2q C3q G3q F3q G3q C3q G2q C3h ';
  { fin du match : theme de victoire (original) }
  MuF1 = 'G4q C5q E5q G5h E5e G5e C6h B5q A5q G5q F5q E5q D5q C5w ';
  MuFB = 'C3h E3h G2h C3h F2h G2h C3w ';
  { entracte : valse de la surfaceuse (originale) }
  MuI1 = 'G4h C5q E5h C5q D5h F5q A5h F5q E5h G5q C6h G5q F5q E5q D5q C5d ';
  MuIB = 'C3q E3q G3q C3q E3q G3q D3q F3q A3q D3q F3q A3q C3q E3q G3q C3q E3q G3q G2q B2q D3q C3q E3q G3q ';

Procedure BuildMusic(Kind : LongInt);
Var U : LongInt;
Begin
  MusClear(MUSMAX * 1000 Div SndRate - 10);
  Case Kind Of
    MU_ANTHEM :
      Begin
        U := 130;
        MusVoice(MuA1 + MuA2 + MuA3, 0, U, 4, 26, 0);
        MusVoice(MuAH, 0, U, 1, 20, 0);
        MusVoice(MuAB, 0, U, 1, 32, 0);
        MusDrum(U, 16, 12, 22, 0);
      End;
    MU_CHARGE :
      Begin
        U := 90;
        MusVoice(MuCh, 0, U, 4, 40, 0);
        MusVoice('C3e E3e G3e C4q G3e C4h', 0, U, 1, 30, 0);
        MusCrowd(2600, 40, SndRate * U * 14 Div 1000);
      End;
    MU_ENTRY :
      Begin
        U := 110;
        MusVoice(MuE1, 0, U, 4, 30, 0);
        MusVoice(MuEB, 0, U, 1, 32, 0);
        MusDrum(U, 4, 14, 26, 0);
        MusCrowd(5000, 30, 0);
      End;
    MU_GOAL :
      Begin
        U := 95;
        MusVoice(MuG1, 0, U, 4, 30, 0);
        MusVoice(MuGB, 0, U, 1, 30, 0);
        MusDrum(U, 4, 14, 22, 0);
      End;
    MU_FINAL :
      Begin
        U := 140;
        MusVoice(MuF1, 0, U, 4, 30, 0);
        MusVoice(MuFB, 0, U, 1, 30, 0);
        MusCrowd(4000, 28, 0);
      End;
    MU_INTER :
      Begin
        U := 120;
        MusVoice(MuI1 + MuI1, 0, U, 3, 36, 0);
        MusVoice(MuIB + MuIB, 0, U, 1, 26, 0);
      End;
  End;
  If MusLen < 100 Then MusLen := 100;
End;

Procedure MusicStop;
Begin
  If (MusKind <> MU_NONE) And (MdmFn <> 0) And (TestMode = 0) And (SndNow < MusEnd) Then
  Begin
    MusBuf[0] := 128;
    Dummy := MdmPlay(LongInt(@MusBuf), 64, SndRate, 8, 1);
  End;
  MusKind := MU_NONE;
  MusEnd := 0;
End;

Procedure PlayMusic(Kind : LongInt);
Begin
  MusKind := MU_NONE;
  If (MusicOn = 0) Or (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Then Exit;
  BuildMusic(Kind);
  MusKind := Kind;
  MusEnd := SndNow + MusLen * 1000 Div SndRate;
  SndEnd := 0;
  Dummy := MdmPlay(LongInt(@MusBuf), MusLen, SndRate, 8, 1);
End;

{ la musique est-elle finie ? }
Function MusicDone : Boolean;
Var T : LongInt;
Begin
  T := SndNow;
  MusicDone := (MusKind = MU_NONE) Or (T >= MusEnd) Or (T < MusEnd - 600000);
End;

Const
  SN_STICK = 0; SN_WHISTLE = 1; SN_LONGWH = 2; SN_HORN = 3; SN_OOH = 4; SN_POST = 5; SN_BOARD = 6; SN_SAVE = 7;
  SN_SHOT = 8; SN_CHECK = 9; SN_SIREN = 10; SN_CHEER = 11; SN_PASS = 12; SN_BOO = 13; SN_SLAP = 14; SN_GLASS = 15;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If NetHk = 1 Then
  Begin
    NetSndSeq := (NetSndSeq + 1) And 255; NetSndId := N;
  End;
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  { la musique a la priorite (sauf le klaxon et la sirene) }
  If (MusKind <> MU_NONE) And (T < MusEnd) And (T >= MusEnd - 600000) And (N <> SN_HORN) And (N <> SN_SIREN) Then Exit;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  MusKind := MU_NONE;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; MakeNoise(SN_STICK, 40, 80, 1, 0);                    { la rondelle touche la palette }
  SndPrio := 1; MakeNoise(SN_PASS, 55, 90, 1, 0);                     { passe }
  SndPrio := 2; MakeNoise(SN_SHOT, 80, 120, 1, 0);                    { tir du poignet }
  SndPrio := 2; MakeNoise(SN_SLAP, 120, 127, 1, 0);                   { tir frappe }
  SndPrio := 4; MakeTone(SN_WHISTLE, 2900, 2800, 300, 45, 28, 0);     { coup de sifflet }
  SndPrio := 5; MakeTone(SN_LONGWH, 2900, 2750, 900, 45, 24, 0);      { fin de periode }
  SndPrio := 7; MakeTone(SN_HORN, 196, 190, 1800, 60, 0, 1);          { klaxon du but }
  MixNoise(SN_HORN, 50, 1);
  SndPrio := 6; MakeTone(SN_SIREN, 330, 320, 2200, 60, 0, 1);         { sirene de fin de periode }
  SndPrio := 3; MakeNoise(SN_OOH, 900, 50, 3, 1);                     { la foule : occasion manquee }
  SndPrio := 3; MakeTone(SN_POST, 1250, 980, 220, 60, 0, 0);          { poteau }
  SndPrio := 2; MakeNoise(SN_BOARD, 90, 110, 7, 0);                   { la rondelle frappe la bande }
  SndPrio := 2; MakeNoise(SN_GLASS, 120, 90, 3, 0);                   { la baie vitree }
  SndPrio := 2; MakeNoise(SN_SAVE, 70, 90, 5, 0);                     { arret du gardien }
  SndPrio := 3; MakeNoise(SN_CHECK, 160, 125, 9, 0);                  { mise en echec contre la bande }
  SndPrio := 5; MakeNoise(SN_CHEER, 2200, 70, 1, 1);                  { la foule acclame }
  SndPrio := 3; MakeTone(SN_BOO, 140, 120, 900, 30, 0, 0);            { la foule hue }
  MixNoise(SN_BOO, 40, 4);
  SndPrio := 0;
End;

{ ==================================================================== }
{ Les dix equipes de la ligne nationale de l'Arctique                   }
{ ==================================================================== }

Const
  NTeams = 10;
  NRos = 12;                    { alignement : 2 gardiens, 4 defenseurs, 6 avants (2 trios) }
  NPl = NTeams * NRos;
  TCity : Array[0..9] Of String[20] = ('Alma', 'Rimouski', 'Sept-'#140'les', 'Montr'#130'al', 'Paris', 'Moscou',
                                       'Saint-P'#130'tersbourg', 'Edmonton', 'Yellowknife', 'Juneau');
  TNick : Array[0..9] Of String[20] = ('Jeannois', 'B'#130'lugas', 'Titans de Fer', 'Chevaliers',
                                       'R'#130'volutionnaires', 'Tsars', 'Amiraux', 'Bisons', 'Loups arctiques',
                                       'Orques');
  TArt : Array[0..9] Of String[4] = ('Les', 'Les', 'Les', 'Les', 'Les', 'Les', 'Les', 'Les', 'Les', 'Les');
  TAbbr : Array[0..9] Of String[3] = ('ALM', 'RIM', 'SEP', 'MTL', 'PAR', 'MOS', 'STP', 'EDM', 'YKN', 'JNU');
  TRegion : Array[0..9] Of String[28] = ('Qu'#130'bec', 'Qu'#130'bec', 'Qu'#130'bec', 'Qu'#130'bec', 'France',
                                         'Russie', 'Russie', 'Alberta', 'Territoires du Nord-Ouest', 'Alaska');
  TArena : Array[0..9] Of String[24] = ('Centre Bleuet', 'Colis'#130'e du Fleuve', 'La Forge du Nord',
                                        'Forum de la Montagne', 'Palais de la Bastille', 'Palais des Glaces',
                                        'Ar'#130'na de la Neva', 'Centre des Prairies', 'D'#147'me Aurore',
                                        'Ar'#130'na du Glacier');
  TMascot : Array[0..9] Of String[16] = ('Bleuet', 'Bubulle', 'Ferraille', 'Sire Gaston', 'Tambour', 'Micha',
                                         'Barbe-Neige', 'Tonnerre', 'Aurore', 'Mar'#130'e');
  TMascotW : Array[0..9] Of String[24] = ('le bleuet g'#130'ant', 'le b'#130'luga', 'le titan de fer',
                                          'le chevalier', 'le tambour de la garde', 'l''ours du tsar',
                                          'le vieux capitaine', 'le bison', 'la louve blanche', 'l''orque');
  TRate : Array[0..9] Of LongInt = (80, 83, 78, 88, 82, 90, 86, 85, 81, 79);
  { chandail domicile (fonce), garniture, culotte, casque ; au loin : chandail blanc }
  THome : Array[0..9] Of LongInt = ($33287A, $123C6E, $3A3D44, $1E4FA8, $1B2E7A, $B3121D, $0C4650, $6B3A1E,
                                    $3E5C7A, $0B0F14);
  TTrim : Array[0..9] Of LongInt = ($7FB2E5, $9AD0F0, $B0242A, $D4A017, $D7263D, $E0B020, $C9A24A, $F08A24,
                                    $C8E4FF, $1FA6A0);
  TPants : Array[0..9] Of LongInt = ($1C1640, $0C2440, $18191C, $10306E, $15215A, $5E0A10, $082A32, $3A1E0E,
                                     $26384A, $0B0F14);
  { couleurs du logo (11 par equipe) }
  TLogo : Array[0..109] Of LongInt = (
    { Alma : fond, anneau, lac, vagues, bleuet fonce, bleuet, reflet, feuille, feuille claire, soleil, or }
    $1B2A5E, $7FB2E5, $2F6FB4, $DCEBFA, $2E1F66, $4B3699, $A898E8, $2E8B3A, $7CC85A, $F2C230, $D4A017,
    { Rimouski : fond, anneau, eau, ecume, beluga, ombre, oeil, joue, or, -, - }
    $123C6E, $9AD0F0, $1F5F9E, $BFE3F7, $F4F8FC, $C4D4E4, $101820, $E8A0B0, $D4A017, $FFFFFF, $FFFFFF,
    { Sept-Iles : fond, bordure, acier fonce, acier, acier clair, fente, yeux, panache, panache fonce, rivet, - }
    $1A1C20, $B0242A, $4A4F58, $7A808A, $B8C0CC, $050608, $FF3A2A, $C01A20, $7A0E12, $D0D4DA, $FFFFFF,
    { Montreal : fond, blanc, or, argent, argent fonce, visiere, lys, lys fonce, panache, rouge, - }
    $1E4FA8, $F4F4F4, $D4A017, $C8CED6, $8A929C, $10141C, $F0C028, $B08010, $F4F4F4, $C8102E, $FFFFFF,
    { Paris : fond, anneau, drapeau bleu, blanc, rouge, habit, bicorne, peau, or, hampe, cocarde }
    $F2EAD8, $1B2E7A, $1F3FA0, $F8F8F8, $D7263D, $1B2E7A, $14141A, $F0C8A0, $D4A017, $6E4628, $D7263D,
    { Moscou : fond, or, anneau, couronne, couronne fonce, rubis, saphir, peau, barbe, barbe fonce, hermine }
    $B3121D, $E0B020, $5E0A10, $F0C030, $B08010, $E02020, $2050D0, $F0C8A0, $6E4628, $3A2414, $F4F4F4,
    { Saint-Petersbourg : fond, or, anneau, tricorne, galon, crane, peau, barbe, bandeau, habit, boucle }
    $0C4650, $C9A24A, $0A1E30, $14141A, $E0B850, $F4F4F4, $E8B890, $DCDCDC, $000000, $9A1A1A, $F0C030,
    { Edmonton : fond, anneau, creme, criniere, poil, museau, corne, pointe, oeil, nez, - }
    $F08A24, $3A1E0E, $F2E2C0, $3A2414, $6B3A1E, $9A6638, $F2E8D0, $5A5048, $000000, $201410, $FFFFFF,
    { Yellowknife : fond, argent, anneau, aurore, aurore 2, loup, ombre, gris, oeil, nez, etoile }
    $0E1C3A, $C8D4E0, $3E5C7A, $40E0A0, $30A0C0, $F4F8FC, $B8C8D8, $6A7A8A, $5AC8FF, $101010, $FFF6C8,
    { Juneau : fond, anneau, anneau 2, eau, ecume, orque, blanc, montagne, ombre, soleil, - }
    $1FA6A0, $0B0F14, $F4F4F4, $0B4A6A, $BFF0EC, $0B0F14, $F8F8F8, $E4EEF6, $9AB0C4, $F2C230, $FFFFFF);

  { joueurs : par equipe, 0-1 gardiens, 2-5 defenseurs (gauche, droit, gauche, droit), 6-8 premier trio
    (centre, ailier gauche, ailier droit), 9-11 deuxieme trio }
  PName : Array[0..119] Of String[26] = (
    { Alma }
    'Jean-Philippe Gagnon', 'Mathieu Lavoie', 'Olivier Tremblay', 'Samuel Boudreault', 'F'#130'lix C'#147't'#130,
    'Antoine Girard', 'Maxime Simard', 'Gabriel Fortin', 'Alexis Ouellet', 'Nicolas Gauthier', 'Vincent Pelletier',
    'Rapha'#130'l Dufour',
    { Rimouski }
    #144'tienne B'#130'langer', 'Kevin Michaud', 'Guillaume L'#130'vesque', 'Patrick Morin', 'David Th'#130'riault',
    'Simon Leclerc', 'J'#130'r'#130'mie Desrosiers', 'Hugo B'#130'rub'#130, 'Thomas Lepage', 'Marc-Andr'#130' St-Pierre',
    'Justin Caron', 'Beno'#140't Rioux',
    { Sept-Iles }
    'Charles Vollant', 'Louis Jourdain', 'Jacques Fontaine', 'Kevin St-Onge', 'Pierre Bacon', #144'ric McKenzie',
    'Shawn Picard', 'Mathis Gr'#130'goire', 'Yanick Rock', 'Dany Basile', 'Steeve Vachon', 'Jonathan Hervieux',
    { Montreal }
    'Luc D'#130'silets', 'Francis Lacasse', 'Alexandre Champagne', 'Julien Mercier', 'William Bergeron',
    'Laurent Dagenais', #144'mile Lachance', 'Zachary Lapointe', 'Nathan Poirier', 'Mika'#130'l Charbonneau',
    'F'#130'lix-Antoine Robidoux', 'Jordan H'#130'bert',
    { Paris }
    'Hugo Lef'#138'vre', 'Bastien Moreau', 'K'#130'vin Dupont', 'Romain Faure', 'Arnaud Leroux', 'Quentin Garnier',
    'Lucas Bertrand', 'Th'#130'o Marchand', 'Cl'#130'ment Rousseau', 'Baptiste Lambert', 'Damien Fabre',
    'Yohann Perrin',
    { Moscou }
    'Ilya Sokolov', 'Artem Belov', 'Nikola'#139' Morozov', 'Sergue'#139' Pavlov', 'Andre'#139' Smirnov', 'Pavel Orlov',
    'Dmitri Volkov', 'Alexe'#139' Petrov', 'Maxim Lebedev', 'Ivan Semionov', 'Kirill Egorov', 'Roman Goussev',
    { Saint-Petersbourg }
    'Oleg Vinogradov', 'Mikha'#139'l Antonov', 'Viktor Romanov', 'Boris Zakharov', 'Stanislav Nikitine',
    'Gleb Melnikov', 'Anton Rybakov', 'Iouri Sorokine', 'Denis Frolov', 'Evgueni Baranov', 'Vadim Goloubev',
    'Arseni Krylov',
    { Edmonton }
    'Tyler McCallum', 'Ryan Kowalchuk', 'Brett Halvorsen', 'Cody Sinclair', 'Jason Fraser', 'Mitch Pawluk',
    'Logan Henderson', 'Dylan Thorsen', 'Jesse Lindgren', 'Kyle Andrychuk', 'Brandon Muir', 'Travis Dempsey',
    { Yellowknife }
    'Noah Kakfwi', 'Aaron Lafferty', 'Riley Mackenzie', 'Owen Beaulieu', 'Ethan Catholique', 'Liam Tsetso',
    'Jordan Ittinuar', 'Caleb Sangris', 'Mason Firth', 'Dakota Yakeleya', 'Wyatt Norn', 'Kieran Bonnetrouge',
    { Juneau }
    'Elijah Kadashan', 'Cole Bergstrom', 'Hunter Willard', 'Garrett Lindqvist', 'Tanner Kookesh',
    'Dawson Sheakley', 'Colton Shotridge', 'Blake Jackson', 'Ivan Kashevarov', 'Austin Reid', 'Brody Hansen',
    'Grayson Petersen');
  PNum : Array[0..119] Of Byte = (
    31, 35, 44, 5, 27, 8, 19, 11, 22, 14, 17, 9,
    30, 1, 2, 55, 4, 6, 91, 18, 23, 15, 21, 12,
    33, 29, 3, 77, 24, 7, 10, 16, 26, 20, 13, 28,
    35, 39, 6, 74, 26, 43, 8, 71, 13, 24, 63, 92,
    30, 1, 4, 5, 44, 23, 88, 17, 9, 21, 12, 27,
    31, 40, 3, 55, 7, 2, 97, 14, 18, 29, 10, 61,
    33, 50, 5, 44, 24, 8, 71, 19, 22, 16, 27, 11,
    35, 31, 2, 44, 6, 77, 29, 19, 12, 15, 24, 9,
    30, 1, 4, 22, 5, 3, 87, 20, 11, 16, 8, 27,
    31, 35, 4, 55, 2, 44, 91, 19, 13, 22, 18, 10);
  { vedettes : bonus d'attaque (0 a 12) }
  PStar : Array[0..119] Of Byte = (
    6, 0, 2, 0, 0, 0, 11, 4, 3, 0, 0, 0,
    4, 0, 0, 3, 0, 0, 12, 2, 5, 0, 0, 0,
    3, 0, 0, 2, 0, 0, 10, 0, 3, 2, 0, 0,
    7, 0, 6, 0, 0, 0, 12, 6, 2, 3, 0, 0,
    2, 0, 0, 0, 4, 0, 12, 3, 4, 0, 0, 0,
    8, 0, 4, 2, 0, 0, 12, 7, 3, 2, 0, 0,
    5, 0, 3, 0, 0, 0, 12, 5, 2, 0, 3, 0,
    4, 0, 0, 5, 0, 0, 11, 4, 4, 0, 0, 2,
    3, 0, 0, 10, 0, 0, 12, 3, 2, 0, 0, 0,
    2, 0, 0, 3, 0, 0, 9, 10, 2, 0, 0, 0);
  PosName : Array[0..11] Of String[16] = ('gardien', 'gardien', 'd'#130'fenseur', 'd'#130'fenseur', 'd'#130'fenseur',
                                          'd'#130'fenseur', 'centre', 'ailier gauche', 'ailier droit', 'centre',
                                          'ailier gauche', 'ailier droit');
  PosAbbr : Array[0..11] Of String[2] = ('G', 'G', 'D', 'D', 'D', 'D', 'C', 'AG', 'AD', 'C', 'AG', 'AD');
  { records de la ligue au depart (saison de 18 matchs) }
  NRec = 8;
  RecName : Array[0..7] Of String[44] = ('Buts en une saison', 'Passes en une saison', 'Points en une saison',
                                         'Buts en un match', 'Points en un match', 'Buts d''une '#130'quipe en un match',
                                         'Points d''un d'#130'fenseur (saison)', 'Blanchissages d''un gardien (saison)');
  RecInitV : Array[0..7] Of LongInt = (19, 24, 38, 5, 6, 11, 21, 4);
  RecInitP : Array[0..7] Of LongInt = (66, 42, 66, 6, 78, 7, 99, 60);   { detenteur (joueur, ou equipe pour 5) }
  RecInitY : Array[0..7] Of LongInt = (2025, 2024, 2025, 2023, 2025, 2022, 2024, 2025);

{ joueur de l'alignement : numero global }
Function PG(T, R : LongInt) : LongInt;
Begin
  PG := T * NRos + R;
End;

{ evaluation (60 a 99) : attaque, defense, patin ; gardien : arrets }
Function POff(G : LongInt) : LongInt;
Var T, R, V : LongInt;
Begin
  T := G Div NRos; R := G Mod NRos;
  V := TRate[T] - 8 + ((G * 37 + 11) Mod 9);
  If R >= 6 Then V := V + 6 Else If R >= 2 Then V := V - 4 Else V := 40;
  If R In [9, 10, 11] Then V := V - 4;
  V := V + PStar[G];
  POff := Clamp(V, 40, 99);
End;

Function PDef(G : LongInt) : LongInt;
Var T, R, V : LongInt;
Begin
  T := G Div NRos; R := G Mod NRos;
  V := TRate[T] - 6 + ((G * 53 + 7) Mod 9);
  If (R >= 2) And (R <= 5) Then V := V + 6;
  If R >= 6 Then V := V - 3;
  V := V + PStar[G] Div 3;
  PDef := Clamp(V, 40, 99);
End;

Function PSkate(G : LongInt) : LongInt;
Var T, V : LongInt;
Begin
  T := G Div NRos;
  V := TRate[T] - 5 + ((G * 71 + 3) Mod 11) + PStar[G] Div 2;
  PSkate := Clamp(V, 50, 99);
End;

Function PSave(G : LongInt) : LongInt;
Var T, V : LongInt;
Begin
  T := G Div NRos;
  V := TRate[T] - 3 + ((G * 29 + 5) Mod 5) + PStar[G];
  If (G Mod NRos) = 1 Then V := V - 5;
  PSave := Clamp(V, 50, 99);
End;

Function TeamName(T : LongInt) : String;
Begin
  TeamName := TNick[T] + ' de ' + TCity[T];
  If (T = 0) Or (T = 7) Then TeamName := TNick[T] + ' d''' + TCity[T];
End;

{ "Les Jeannois d'Alma" }
Function TeamFull(T : LongInt) : String;
Begin
  TeamFull := TArt[T] + ' ' + TeamName(T);
End;

Function PlName(G : LongInt) : String;
Begin
  PlName := PName[G];
End;

{ nom de famille (ce qui suit le premier espace) }
Function PlLast(G : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := PName[G];
  K := Pos(' ', S);
  If K > 0 Then S := Copy(S, K + 1, 30);
  PlLast := S;
End;

Function PlTag(G : LongInt) : String;
Begin
  PlTag := 'n' + Chr(248) + ' ' + IStr(PNum[G]) + ' ' + PName[G];
End;

{ ==================================================================== }
{ Dessin : toiles (vue, logos du tableau, patinoire), primitives        }
{ ==================================================================== }

Const
  LgW = 96; LgH = 44;           { deux logos de 44 x 44 pour le tableau d'affichage }

Var
  Lg : Array[0..LgW * LgH - 1] Of Byte;
  LgBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Cv : LongInt;                 { toile : 0 vue (Fb), 1 logos (Lg), 2 patinoire (Rink) }
  LX16, LY16, LS : LongInt;     { origine (1/16 de point) et taille (points) des dessins en 0..100 }
  LSlot : LongInt;              { place (0, 1) de l'equipe dont on dessine le logo }
  PolX, PolY : Array[0..47] Of LongInt;
  NPol : LongInt;
  CvX1, CvY1, CvX2, CvY2 : LongInt;   { decoupe }

Procedure CvSet(C : LongInt);
Begin
  Cv := C;
  Case C Of
    0 : Begin CvX1 := 0; CvY1 := 0; CvX2 := VW - 1; CvY2 := VH - 1; End;
    1 : Begin CvX1 := 0; CvY1 := 0; CvX2 := LgW - 1; CvY2 := LgH - 1; End;
  Else
    Begin CvX1 := 0; CvY1 := 0; CvX2 := WW - 1; CvY2 := WH - 1; End;
  End;
End;

Procedure CHLine(Xa, Xb, Y, C : LongInt);
Var X, B : LongInt;
Begin
  If (Y < CvY1) Or (Y > CvY2) Then Exit;
  If Xa < CvX1 Then Xa := CvX1;
  If Xb > CvX2 Then Xb := CvX2;
  If Xa > Xb Then Exit;
  Case Cv Of
    0 : Begin B := (VH - 1 - Y) * VW; For X := Xa To Xb Do Fb[B + X] := C; End;
    1 : Begin B := (LgH - 1 - Y) * LgW; For X := Xa To Xb Do Lg[B + X] := C; End;
  Else
    Begin B := Y * WW; For X := Xa To Xb Do Rink[B + X] := C; End;
  End;
End;

Procedure CPix(X, Y, C : LongInt);
Begin
  If (X < CvX1) Or (X > CvX2) Or (Y < CvY1) Or (Y > CvY2) Then Exit;
  Case Cv Of
    0 : Fb[(VH - 1 - Y) * VW + X] := C;
    1 : Lg[(LgH - 1 - Y) * LgW + X] := C;
  Else
    Rink[Y * WW + X] := C;
  End;
End;

Function CGet(X, Y : LongInt) : LongInt;
Begin
  CGet := 0;
  If (X < CvX1) Or (X > CvX2) Or (Y < CvY1) Or (Y > CvY2) Then Exit;
  Case Cv Of
    0 : CGet := Fb[(VH - 1 - Y) * VW + X];
    1 : CGet := Lg[(LgH - 1 - Y) * LgW + X];
  Else
    CGet := Rink[Y * WW + X];
  End;
End;

{ division par 16 arrondie vers le bas (valeurs negatives comprises) }
Function Fl16(V : LongInt) : LongInt;
Begin
  If V >= 0 Then Fl16 := V Div 16 Else Fl16 := -((-V + 15) Div 16);
End;

{ polygone plein (sommets PolX/PolY en 1/16 de point), regle pair-impair }
Procedure FillPoly(C : LongInt);
Var Ya, Yb, Y, Ys, I, J, N, K, T, X : LongInt; Xs : Array[0..47] Of LongInt;
Begin
  If NPol < 3 Then Exit;
  Ya := PolY[0]; Yb := PolY[0];
  For I := 1 To NPol - 1 Do
  Begin
    If PolY[I] < Ya Then Ya := PolY[I];
    If PolY[I] > Yb Then Yb := PolY[I];
  End;
  Ya := Fl16(Ya); Yb := Fl16(Yb) + 1;
  If Ya < CvY1 Then Ya := CvY1;
  If Yb > CvY2 Then Yb := CvY2;
  For Y := Ya To Yb Do
  Begin
    Ys := Y * 16 + 8; N := 0;
    For I := 0 To NPol - 1 Do
    Begin
      J := I + 1;
      If J = NPol Then J := 0;
      If ((PolY[I] <= Ys) And (PolY[J] > Ys)) Or ((PolY[J] <= Ys) And (PolY[I] > Ys)) Then
      Begin
        X := PolX[I] + (Ys - PolY[I]) * (PolX[J] - PolX[I]) Div (PolY[J] - PolY[I]);
        If N < 48 Then
        Begin
          Xs[N] := X;
          Inc(N);
        End;
      End;
    End;
    { tri par insertion }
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
      CHLine(Fl16(Xs[I] + 8), Fl16(Xs[I + 1] - 8), Y, C);
      I := I + 2;
    End;
  End;
End;

{ coordonnees 0..100 du dessin -> 1/16 de point }
Function SX(X : LongInt) : LongInt;
Begin
  SX := LX16 + X * LS * 16 Div 100;
End;

Function SY(Y : LongInt) : LongInt;
Begin
  SY := LY16 + Y * LS * 16 Div 100;
End;

{ boite du dessin : coin (X, Y) en points, taille S points }
Procedure LBox(X, Y, S : LongInt);
Begin
  LX16 := X * 16; LY16 := Y * 16; LS := S;
  If LS < 1 Then LS := 1;
End;

{ couleur K du logo de l'equipe dessinee }
Function LC(K : LongInt) : LongInt;
Begin
  LC := C_T + 16 * LSlot + K;
End;

{ polygone donne par une chaine "x,y x,y ..." (coordonnees 0..100) }
Procedure LPoly(S : String; C : LongInt);
Var P, V, Ax, Neg : LongInt; HaveX : Boolean;
Begin
  NPol := 0; P := 1; HaveX := False; Ax := 0;
  While P <= Length(S) Do
  Begin
    While (P <= Length(S)) And Not (S[P] In ['0'..'9', '-']) Do Inc(P);
    If P > Length(S) Then Break;
    Neg := 1;
    If S[P] = '-' Then
    Begin
      Neg := -1;
      Inc(P);
    End;
    V := 0;
    While (P <= Length(S)) And (S[P] In ['0'..'9']) Do
    Begin
      V := V * 10 + Ord(S[P]) - 48;
      Inc(P);
    End;
    V := V * Neg;
    If Not HaveX Then
    Begin
      Ax := V; HaveX := True;
    End
    Else
    Begin
      If NPol < 48 Then
      Begin
        PolX[NPol] := SX(Ax); PolY[NPol] := SY(V);
        Inc(NPol);
      End;
      HaveX := False;
    End;
  End;
  FillPoly(C);
End;

Procedure LTri(X1, Y1, X2, Y2, X3, Y3, C : LongInt);
Begin
  NPol := 3;
  PolX[0] := SX(X1); PolY[0] := SY(Y1); PolX[1] := SX(X2); PolY[1] := SY(Y2); PolX[2] := SX(X3); PolY[2] := SY(Y3);
  FillPoly(C);
End;

Procedure LRect(X1, Y1, X2, Y2, C : LongInt);
Begin
  NPol := 4;
  PolX[0] := SX(X1); PolY[0] := SY(Y1); PolX[1] := SX(X2); PolY[1] := SY(Y1);
  PolX[2] := SX(X2); PolY[2] := SY(Y2); PolX[3] := SX(X1); PolY[3] := SY(Y2);
  FillPoly(C);
End;

{ trait epais (W en unites du dessin, au moins un point) }
Procedure LLine(X1, Y1, X2, Y2, W, C : LongInt);
Var Ax, Ay, Bx_, By_, Dx, Dy, L, Ox, Oy, Wd : LongInt;
Begin
  Ax := SX(X1); Ay := SY(Y1); Bx_ := SX(X2); By_ := SY(Y2);
  Dx := Bx_ - Ax; Dy := By_ - Ay;
  L := ISqrt(Dx * Dx + Dy * Dy);
  If L = 0 Then L := 1;
  Wd := W * LS * 16 Div 100;
  If Wd < 16 Then Wd := 16;
  Ox := -Dy * Wd Div (2 * L); Oy := Dx * Wd Div (2 * L);
  NPol := 4;
  PolX[0] := Ax + Ox; PolY[0] := Ay + Oy; PolX[1] := Bx_ + Ox; PolY[1] := By_ + Oy;
  PolX[2] := Bx_ - Ox; PolY[2] := By_ - Oy; PolX[3] := Ax - Ox; PolY[3] := Ay - Oy;
  FillPoly(C);
End;

{ ellipse pleine, limitee aux lignes Ya..Yb du dessin }
Procedure LEllB(Cx, Cy, Rx, Ry, Ya, Yb, C : LongInt);
Var X16, Y16, Rx16, Ry16, Y, Dy, W, Y1_, Y2_, Ra, Rb_ : LongInt;
Begin
  X16 := SX(Cx); Y16 := SY(Cy);
  Rx16 := Rx * LS * 16 Div 100; Ry16 := Ry * LS * 16 Div 100;
  If Rx16 < 8 Then Rx16 := 8;
  If Ry16 < 8 Then Ry16 := 8;
  Y1_ := Fl16(Y16 - Ry16); Y2_ := Fl16(Y16 + Ry16) + 1;
  Ra := Fl16(SY(Ya)); Rb_ := Fl16(SY(Yb) + 15);
  If Y1_ < Ra Then Y1_ := Ra;
  If Y2_ > Rb_ Then Y2_ := Rb_;
  If Y1_ < CvY1 Then Y1_ := CvY1;
  If Y2_ > CvY2 Then Y2_ := CvY2;
  For Y := Y1_ To Y2_ Do
  Begin
    Dy := Y * 16 + 8 - Y16;
    If Abs(Dy) > Ry16 Then Continue;
    W := Rx16 * ISqrt(Ry16 * Ry16 - Dy * Dy) Div Ry16;
    CHLine(Fl16(X16 - W + 8), Fl16(X16 + W - 8), Y, C);
  End;
End;

Procedure LEll(Cx, Cy, Rx, Ry, C : LongInt);
Begin
  LEllB(Cx, Cy, Rx, Ry, -1000, 1000, C);
End;

Procedure LDisk(Cx, Cy, R, C : LongInt);
Begin
  LEllB(Cx, Cy, R, R, -1000, 1000, C);
End;

Procedure LBand(Cx, Cy, R, Ya, Yb, C : LongInt);
Begin
  LEllB(Cx, Cy, R, R, Ya, Yb, C);
End;

{ cercle (anneau d'epaisseur W) }
Procedure LRing(Cx, Cy, R, W, C : LongInt);
Var X16, Y16, R16, I16, Y, Dy, Wo, Wi : LongInt;
Begin
  X16 := SX(Cx); Y16 := SY(Cy);
  R16 := R * LS * 16 Div 100; I16 := (R - W) * LS * 16 Div 100;
  If I16 > R16 - 16 Then I16 := R16 - 16;
  If I16 < 0 Then I16 := 0;
  For Y := Fl16(Y16 - R16) To Fl16(Y16 + R16) + 1 Do
  Begin
    Dy := Y * 16 + 8 - Y16;
    If Abs(Dy) > R16 Then Continue;
    Wo := ISqrt(R16 * R16 - Dy * Dy);
    If Abs(Dy) < I16 Then
    Begin
      Wi := ISqrt(I16 * I16 - Dy * Dy);
      CHLine(Fl16(X16 - Wo + 8), Fl16(X16 - Wi - 8), Y, C);
      CHLine(Fl16(X16 + Wi + 8), Fl16(X16 + Wo - 8), Y, C);
    End
    Else CHLine(Fl16(X16 - Wo + 8), Fl16(X16 + Wo - 8), Y, C);
  End;
End;

{ ==================================================================== }
{ Logos des equipes (dessin vectoriel, coordonnees 0..100)              }
{ ==================================================================== }

Procedure LogoBase(Ring1, Ring2, Bg : LongInt);
Begin
  LDisk(50, 50, 50, Ring1);
  LDisk(50, 50, 46, Ring2);
  LDisk(50, 50, 42, Bg);
End;

Procedure LogoAlma;
Begin
  LogoBase(LC(10), LC(1), LC(0));
  { soleil levant sur le lac Saint-Jean }
  LBand(50, 64, 24, 0, 64, LC(9));
  LBand(50, 50, 42, 64, 100, LC(2));
  LRect(22, 71, 42, 72, LC(3)); LRect(56, 71, 78, 72, LC(3));
  LRect(30, 79, 70, 80, LC(3)); LRect(40, 87, 60, 88, LC(3));
  { trois bleuets }
  LDisk(36, 52, 13, LC(4)); LDisk(36, 52, 11, LC(5)); LDisk(32, 48, 4, LC(6));
  LDisk(64, 52, 13, LC(4)); LDisk(64, 52, 11, LC(5)); LDisk(60, 48, 4, LC(6));
  LDisk(50, 38, 14, LC(4)); LDisk(50, 38, 12, LC(5)); LDisk(45, 33, 4, LC(6));
  { couronnes des fruits }
  LTri(46, 26, 50, 21, 54, 26, LC(4)); LTri(32, 41, 36, 37, 40, 41, LC(4)); LTri(60, 41, 64, 37, 68, 41, LC(4));
  { feuilles }
  LPoly('52,24 60,15 76,11 70,20 58,26', LC(7));
  LPoly('57,22 64,16 74,13', LC(8));
  LPoly('48,24 40,15 24,11 30,20 42,26', LC(7));
  LPoly('43,22 36,16 26,13', LC(8));
End;

Procedure LogoRimouski;
Begin
  LogoBase(LC(8), LC(1), LC(0));
  LBand(50, 50, 42, 66, 100, LC(2));
  LRect(16, 74, 36, 75, LC(3)); LRect(60, 74, 84, 75, LC(3)); LRect(32, 83, 68, 84, LC(3));
  { beluga }
  LEll(54, 56, 30, 13, LC(5));
  LEll(53, 54, 29, 12, LC(4));
  LDisk(29, 47, 13, LC(4));
  LEll(18, 54, 8, 5, LC(4));
  LTri(78, 52, 94, 40, 90, 55, LC(4));
  LTri(78, 56, 94, 68, 88, 55, LC(5));
  LTri(46, 62, 38, 74, 56, 64, LC(5));
  LDisk(26, 48, 2, LC(6));
  LLine(13, 56, 24, 58, 1, LC(6));
  LDisk(24, 54, 3, LC(7));
  { gouttelettes }
  LDisk(70, 30, 3, LC(3)); LDisk(77, 25, 2, LC(3)); LDisk(64, 26, 2, LC(3));
End;

Procedure LogoSeptIles;
Begin
  { ecu }
  LPoly('10,4 90,4 93,48 81,73 50,97 19,73 7,48', LC(1));
  LPoly('15,9 85,9 88,47 77,69 50,91 23,69 12,47', LC(0));
  { heaume }
  LEll(50, 34, 22, 12, LC(2));
  LPoly('28,34 72,34 75,44 75,78 67,87 33,87 25,78 25,44', LC(2));
  LPoly('28,34 50,22 50,87 33,87 25,78 25,44', LC(3));
  LRect(49, 22, 51, 87, LC(4));
  LRect(26, 49, 74, 54, LC(5));
  LRect(35, 50, 44, 53, LC(6)); LRect(56, 50, 65, 53, LC(6));
  LRect(35, 63, 37, 73, LC(5)); LRect(41, 63, 43, 73, LC(5)); LRect(57, 63, 59, 73, LC(5)); LRect(63, 63, 65, 73, LC(5));
  LDisk(30, 42, 2, LC(9)); LDisk(70, 42, 2, LC(9)); LDisk(30, 81, 2, LC(9)); LDisk(70, 81, 2, LC(9));
  { panache }
  LPoly('50,24 58,10 74,5 67,15 58,27', LC(7));
  LPoly('57,14 68,8 64,14', LC(8));
End;

Procedure LogoMontreal;
Begin
  LogoBase(LC(2), LC(1), LC(0));
  { heaume du chevalier }
  LEll(50, 26, 12, 11, LC(3));
  LRect(38, 26, 62, 39, LC(3));
  LRect(38, 26, 44, 39, LC(4));
  LRect(40, 28, 60, 31, LC(5));
  LRect(49, 31, 51, 38, LC(5));
  LPoly('50,15 58,5 68,7 59,16', LC(9));
  { fleur de lys }
  LPoly('50,39 56,50 58,60 50,72 42,60 44,50', LC(6));
  LPoly('46,67 37,59 27,58 23,66 30,64 35,67 41,73', LC(6));
  LPoly('54,67 63,59 73,58 77,66 70,64 65,67 59,73', LC(6));
  LRect(37, 70, 63, 75, LC(7));
  LPoly('46,75 54,75 56,84 50,89 44,84', LC(6));
  LPoly('40,75 46,75 38,86 32,83', LC(6));
  LPoly('54,75 60,75 68,83 62,86', LC(6));
  LLine(50, 44, 50, 66, 1, LC(7));
End;

Procedure LogoParis;
Begin
  LogoBase(LC(8), LC(1), LC(0));
  { drapeau tricolore }
  LLine(33, 92, 29, 10, 2, LC(9));
  LDisk(29, 9, 2, LC(8));
  LPoly('30,13 44,11 44,37 30,39', LC(2));
  LPoly('44,11 58,14 58,40 44,37', LC(3));
  LPoly('58,14 72,11 72,37 58,40', LC(4));
  { soldat au bicorne }
  LPoly('46,60 66,60 71,90 41,90', LC(5));
  LPoly('52,60 56,73 60,60', LC(3));
  LLine(47, 62, 66, 87, 2, LC(3));
  LRect(43, 59, 48, 62, LC(8)); LRect(64, 59, 69, 62, LC(8));
  LPoly('46,62 36,64 33,71 45,68', LC(5));
  LDisk(33, 68, 3, LC(7));
  LDisk(56, 52, 7, LC(7));
  LDisk(53, 51, 1, C_BLACK); LDisk(59, 51, 1, C_BLACK);
  LPoly('41,47 49,39 63,39 71,47 56,45', LC(6));
  LLine(42, 47, 70, 47, 1, LC(8));
  LDisk(56, 43, 2, LC(10));
End;

Procedure LogoMoscou;
Begin
  LogoBase(LC(1), LC(2), LC(0));
  { manteau }
  LPoly('16,92 28,78 40,82 50,92 60,82 72,78 84,92', LC(4));
  { visage }
  LEll(50, 56, 14, 16, LC(7));
  LDisk(44, 52, 2, C_BLACK); LDisk(56, 52, 2, C_BLACK);
  LTri(50, 53, 47, 60, 53, 60, C_SKIN2);
  { barbe et moustache }
  LPoly('36,58 42,66 50,69 58,66 64,58 64,72 57,86 50,90 43,86 36,72', LC(8));
  LPoly('42,62 50,60 58,62 55,65 50,63 45,65', LC(9));
  { couronne }
  LRect(33, 36, 67, 42, LC(10));
  LPoly('34,36 34,19 40,28 45,13 50,24 55,13 60,28 66,19 66,36', LC(3));
  LPoly('34,36 34,19 40,28 42,36', LC(4));
  LDisk(45, 15, 2, LC(5)); LDisk(55, 15, 2, LC(5)); LDisk(50, 31, 3, LC(6));
  LRect(49, 5, 51, 14, LC(3)); LRect(46, 8, 54, 10, LC(3));
End;

Procedure LogoStPete;
Begin
  LogoBase(LC(1), LC(2), LC(0));
  LPoly('24,92 36,79 50,87 64,79 76,92', LC(9));
  { visage, bandeau sur l'oeil }
  LEll(50, 58, 13, 15, LC(6));
  LDisk(44, 55, 4, LC(8));
  LLine(36, 50, 63, 58, 1, LC(8));
  LDisk(56, 55, 2, C_BLACK);
  { barbe blanche }
  LPoly('37,60 44,69 50,71 56,69 63,60 62,76 50,91 38,76', LC(7));
  LPoly('43,64 50,62 57,64 50,66', LC(7));
  LDisk(63, 64, 2, LC(10));
  { tricorne }
  LPoly('22,45 33,23 50,30 67,23 78,45 50,40', LC(3));
  LLine(23, 45, 50, 40, 1, LC(4)); LLine(50, 40, 77, 45, 1, LC(4));
  LDisk(50, 32, 4, LC(5));
  LLine(45, 37, 55, 40, 1, LC(5)); LLine(55, 37, 45, 40, 1, LC(5));
End;

Procedure LogoEdmonton;
Begin
  LogoBase(LC(1), LC(2), LC(0));
  { criniere }
  LEll(50, 46, 34, 26, LC(3));
  { cornes }
  LPoly('30,38 18,31 13,17 22,26 33,31', LC(6));
  LPoly('70,38 82,31 87,17 78,26 67,31', LC(6));
  LTri(13, 17, 15, 23, 18, 21, LC(7)); LTri(87, 17, 85, 23, 82, 21, LC(7));
  { tete }
  LPoly('34,38 66,38 64,70 58,85 42,85 36,70', LC(4));
  LPoly('42,48 58,48 56,79 44,79', LC(5));
  LDisk(42, 52, 2, LC(8)); LDisk(58, 52, 2, LC(8));
  LLine(37, 47, 45, 51, 1, LC(8)); LLine(63, 47, 55, 51, 1, LC(8));
  LEll(50, 80, 9, 6, LC(9));
  LDisk(46, 80, 1, LC(5)); LDisk(54, 80, 1, LC(5));
  LTri(43, 85, 57, 85, 50, 95, LC(3));
End;

Procedure LogoYellowknife;
Begin
  LogoBase(LC(1), LC(2), LC(0));
  { aurore boreale et etoiles }
  LPoly('8,42 28,22 50,30 70,17 92,30 92,36 70,24 50,37 28,29 8,48', LC(3));
  LPoly('10,52 30,34 50,42 70,30 90,42 90,46 70,35 50,47 30,39 10,57', LC(4));
  LDisk(24, 18, 1, LC(10)); LDisk(72, 10, 1, LC(10)); LDisk(84, 22, 1, LC(10)); LDisk(40, 12, 1, LC(10));
  { louve blanche }
  LPoly('50,93 30,71 24,50 29,28 39,44 50,40 61,44 71,28 76,50 70,71', LC(5));
  LPoly('50,40 61,44 71,28 76,50 70,71 50,93', LC(6));
  LTri(31, 33, 34, 44, 38, 44, LC(7)); LTri(69, 33, 66, 44, 62, 44, LC(7));
  LPoly('42,64 58,64 55,83 45,83', LC(5));
  LEll(50, 81, 4, 3, LC(9));
  LPoly('36,54 46,56 44,59 37,57', LC(8)); LPoly('64,54 54,56 56,59 63,57', LC(8));
  LDisk(43, 57, 1, C_BLACK); LDisk(57, 57, 1, C_BLACK);
  LLine(50, 84, 50, 88, 1, LC(7));
End;

Procedure LogoJuneau;
Begin
  LogoBase(LC(1), LC(2), LC(0));
  LDisk(72, 28, 7, LC(9));
  { montagnes de l'Alaska }
  LPoly('6,66 26,34 40,52 56,24 76,50 94,66', LC(7));
  LPoly('26,34 32,44 26,46 20,44', LC(8));
  LPoly('56,24 64,38 56,40 50,36', LC(8));
  LBand(50, 50, 42, 64, 100, LC(3));
  LRect(14, 82, 34, 83, LC(4)); LRect(62, 86, 84, 87, LC(4));
  { orque qui saute }
  LPoly('16,74 28,56 46,45 66,44 80,51 87,61 74,60 60,58 44,62 30,75', LC(5));
  LTri(50, 46, 58, 24, 63, 46, LC(5));
  LTri(18, 73, 6, 64, 10, 81, LC(5));
  LPoly('33,68 46,60 62,59 75,62 60,64 44,67', LC(6));
  LEll(72, 50, 4, 2, LC(6));
  LTri(50, 60, 45, 71, 57, 62, LC(5));
  LDisk(84, 70, 2, LC(4)); LDisk(90, 64, 1, LC(4)); LDisk(10, 88, 2, LC(4));
End;

{ logo de l'equipe Id (couleurs de la place Slot) dans la boite (X, Y, S) de la toile courante }
Procedure DrawLogo(Id, Slot, X, Y, S : LongInt);
Begin
  LSlot := Slot;
  LBox(X, Y, S);
  Case Id Of
    0 : LogoAlma;
    1 : LogoRimouski;
    2 : LogoSeptIles;
    3 : LogoMontreal;
    4 : LogoParis;
    5 : LogoMoscou;
    6 : LogoStPete;
    7 : LogoEdmonton;
    8 : LogoYellowknife;
  Else
    LogoJuneau;
  End;
End;

{ ==================================================================== }
{ Mascottes (costume aux couleurs de l'equipe, tete propre a chacune)   }
{ ==================================================================== }

{ corps de la mascotte : Wave fait saluer le bras droit ; Step : jambes }
Procedure MascotBody(Wave, Step : LongInt);
Var A : LongInt;
Begin
  LEll(50, 99, 26, 3, C_SHADOW);
  { patins et jambes }
  LRect(33 + Step, 95, 47 + Step, 98, C_BLACK); LRect(53 - Step, 95, 67 - Step, 98, C_BLACK);
  LRect(32 + Step, 98, 48 + Step, 99, C_SILVER); LRect(52 - Step, 98, 68 - Step, 99, C_SILVER);
  LRect(36 + Step, 74, 46 + Step, 95, LC(J_PANTS)); LRect(54 - Step, 74, 64 - Step, 95, LC(J_PANTS));
  LRect(36 + Step, 84, 46 + Step, 88, LC(J_TRIM)); LRect(54 - Step, 84, 64 - Step, 88, LC(J_TRIM));
  { chandail }
  LPoly('30,46 70,46 73,78 27,78', LC(J_MAIN));
  LRect(27, 68, 73, 72, LC(J_TRIM));
  LPoly('30,46 70,46 66,52 34,52', LC(J_TRIM));
  { bras gauche le long du corps, bras droit qui salue }
  LPoly('31,48 20,64 25,68 35,55', LC(J_MAIN));
  LDisk(21, 67, 5, LC(J_PANTS));
  A := Wave;
  If A = 0 Then
  Begin
    LPoly('69,48 80,64 75,68 65,55', LC(J_MAIN));
    LDisk(79, 67, 5, LC(J_PANTS));
  End
  Else
  Begin
    LPoly('68,49 79,30 85,33 72,56', LC(J_MAIN));
    LDisk(83 + A, 28, 6, LC(J_PANTS));
  End;
End;

Procedure MascotEyes(Ax, Bx, Y, R : LongInt);
Begin
  LDisk(Ax, Y, R, C_WHITE); LDisk(Bx, Y, R, C_WHITE);
  LDisk(Ax + 1, Y + 1, R Div 2, C_BLACK); LDisk(Bx + 1, Y + 1, R Div 2, C_BLACK);
End;

Procedure MascotHead(Id : LongInt);
Begin
  Case Id Of
    0 :
      Begin
        { bleuet geant }
        LDisk(50, 26, 24, LC(4)); LDisk(50, 26, 22, LC(5)); LDisk(41, 17, 6, LC(6));
        LTri(43, 4, 50, -3, 57, 4, LC(4));
        LPoly('52,4 64,-4 78,-4 70,4', LC(7));
        MascotEyes(42, 58, 24, 6);
        LPoly('40,36 50,42 60,36 50,39', C_BLACK);
      End;
    1 :
      Begin
        { beluga : grosse tete blanche au melon arrondi }
        LEll(50, 28, 24, 21, LC(5)); LEll(50, 26, 23, 20, LC(4));
        LEll(50, 10, 16, 9, LC(4));
        MascotEyes(41, 59, 26, 5);
        LLine(38, 38, 62, 38, 2, LC(6));
        LDisk(34, 34, 4, LC(7)); LDisk(66, 34, 4, LC(7));
      End;
    2 :
      Begin
        { titan de fer : heaume d'acier, panache rouge }
        LPoly('28,8 72,8 76,18 76,48 68,50 32,50 24,48 24,18', LC(2));
        LPoly('28,8 50,4 50,50 32,50 24,48 24,18', LC(3));
        LRect(49, 4, 51, 50, LC(4));
        LRect(26, 22, 74, 28, LC(5));
        LRect(34, 23, 44, 27, LC(6)); LRect(56, 23, 66, 27, LC(6));
        LPoly('50,6 60,-6 76,-8 66,2 58,8', LC(7));
      End;
    3 :
      Begin
        { chevalier : heaume argent, panache blanc, ecu a la fleur de lys }
        LEll(50, 24, 20, 20, LC(3));
        LRect(30, 24, 70, 48, LC(3));
        LRect(30, 24, 38, 48, LC(4));
        LRect(33, 24, 67, 29, LC(5));
        LRect(48, 29, 52, 44, LC(5));
        LPoly('50,6 62,-8 76,-6 62,6', LC(8));
        LPoly('14,52 34,52 34,68 24,78 14,68', LC(1));
        LPoly('20,55 24,52 28,55 24,66', LC(6));
        LRect(18, 62, 30, 64, LC(6));
      End;
    4 :
      Begin
        { tambour de la garde : bicorne, visage, tambour }
        LDisk(50, 28, 17, C_SKIN1);
        MascotEyes(43, 57, 26, 4);
        LLine(44, 37, 56, 37, 2, C_SKIN3);
        LPoly('22,16 38,2 62,2 78,16 50,12', LC(6));
        LLine(24, 16, 76, 16, 2, LC(8));
        LDisk(50, 8, 4, LC(10));
        LEll(50, 64, 15, 9, LC(3));
        LRect(35, 58, 65, 62, LC(4));
        LLine(30, 52, 44, 60, 2, LC(9)); LLine(70, 52, 56, 60, 2, LC(9));
      End;
    5 :
      Begin
        { ours du tsar : tete brune, oreilles rondes, couronne d'or }
        LDisk(30, 14, 8, C_BROWN); LDisk(70, 14, 8, C_BROWN);
        LDisk(30, 14, 4, C_DBROWN); LDisk(70, 14, 4, C_DBROWN);
        LDisk(50, 28, 21, C_BROWN);
        LEll(50, 38, 10, 7, C_BEIGE);
        LEll(50, 34, 4, 3, C_BLACK);
        MascotEyes(42, 58, 24, 4);
        LPoly('34,12 34,-2 40,6 45,-6 50,4 55,-6 60,6 66,-2 66,12', LC(3));
        LDisk(50, 6, 2, LC(5));
      End;
    6 :
      Begin
        { vieux capitaine : tricorne, bandeau, barbe blanche }
        LDisk(50, 28, 18, LC(6));
        LPoly('32,30 40,44 50,50 60,44 68,30 66,46 50,58 34,46', LC(7));
        LDisk(43, 26, 4, LC(8)); LLine(33, 20, 66, 28, 1, LC(8));
        LDisk(58, 26, 3, C_WHITE); LDisk(58, 27, 1, C_BLACK);
        LPoly('20,16 32,-2 50,4 68,-2 80,16 50,12', LC(3));
        LLine(21, 16, 79, 16, 2, LC(4));
        LDisk(50, 6, 4, LC(5));
      End;
    7 :
      Begin
        { bison : criniere, cornes }
        LEll(50, 22, 28, 18, LC(3));
        LPoly('24,16 12,8 8,-4 18,6 28,10', LC(6));
        LPoly('76,16 88,8 92,-4 82,6 72,10', LC(6));
        LPoly('34,14 66,14 64,40 56,50 44,50 36,40', LC(4));
        LPoly('42,22 58,22 56,46 44,46', LC(5));
        MascotEyes(40, 60, 24, 4);
        LEll(50, 46, 9, 5, LC(9));
      End;
    8 :
      Begin
        { louve blanche }
        LPoly('50,52 30,36 24,18 29,-4 40,10 50,7 60,10 71,-4 76,18 70,36', LC(5));
        LPoly('50,7 60,10 71,-4 76,18 70,36 50,52', LC(6));
        LTri(32, 2, 35, 12, 39, 12, LC(7)); LTri(68, 2, 65, 12, 61, 12, LC(7));
        LPoly('42,30 58,30 55,46 45,46', LC(5));
        LEll(50, 44, 4, 3, LC(9));
        LPoly('36,22 46,24 44,27 37,25', LC(8)); LPoly('64,22 54,24 56,27 63,25', LC(8));
      End;
  Else
    Begin
      { orque : tete noire, taches blanches, nageoire }
      LTri(46, 6, 52, -12, 58, 6, LC(5));
      LEll(50, 28, 24, 22, LC(5));
      LEll(50, 40, 16, 9, LC(6));
      LEll(38, 22, 6, 4, LC(6)); LEll(62, 22, 6, 4, LC(6));
      LDisk(39, 23, 2, C_BLACK); LDisk(61, 23, 2, C_BLACK);
      LLine(38, 36, 62, 36, 1, C_BLACK);
    End;
  End;
End;

{ mascotte de l'equipe Id (place Slot) : pieds en (X, Y), hauteur S points }
Procedure DrawMascot(Id, Slot, X, Y, S, Wave, Step : LongInt);
Begin
  LSlot := Slot;
  LBox(X - S Div 2, Y - S, S);
  MascotBody(Wave, Step);
  { la tete occupe le haut de la boite (de -10 a 50) }
  MascotHead(Id);
End;

{ ==================================================================== }
{ Geometrie de la patinoire (unites 1/256 de point, 1 pied = 1024)      }
{ ==================================================================== }

Const
  X0 = RX0 * F; X1 = (RX0 + RPW) * F; Y0 = RY0 * F; Y1 = (RY0 + RPH) * F;
  CXf = (RX0 + RPW Div 2) * F; CYf = (RY0 + RPH Div 2) * F;
  HalfH = 43520;                { 42,5 pieds }
  CornR = 28 * FT;              { coins arrondis : 28 pieds }
  GLX0 = X0 + 11 * FT; GLX1 = X1 - 11 * FT;     { lignes de but }
  BLX0 = CXf - 25 * FT; BLX1 = CXf + 25 * FT;   { lignes bleues (milieu de la ligne) }
  GHW = 3 * FT;                 { demi-largeur du but : 3 pieds }
  NetD = 3413;                  { profondeur du filet : 40 pouces }
  BarH = 4 * FT;                { barre horizontale : 4 pieds }
  CreaseR = 6 * FT;
  CircR = 15 * FT;
  DotY = 22 * FT;
  BoardH = 3584;                { bande : 42 pouces ; au-dessus, la baie vitree }
  GlassH = 12 * FT;             { une rondelle plus haute sort de la patinoire }

Var
  { joueurs sur la glace : 0..5 equipe 0, 6..11 equipe 1 ; place = role }
  Px, Py, Vx, Vy, Dir, Phase, Act, ActT, Role, OnIce, Ros, Spd, TgX, TgY, TgS, DecT, ChkCD, PokeCD,
  Skin, Hair, NoTouch, ShiftE : Array[0..NP - 1] Of LongInt;
  { rondelle (hauteur Bz dans la meme unite) }
  Bx, By, Bz, Bvx, Bvy, Bvz, Own, LastT, LastP, NoCatchP, NoCatchT, ShotKind, ShotT, ShotP, ShotTick, ShotOn : LongInt;
  ShotDist, ShotY0, RebT, LooseT, PassTarget, RecvT, IceT, PuckZone, ScrumT, PrevBx, PrevBy : LongInt;
  TH : Array[0..1, 0..2] Of LongInt;       { derniers joueurs (numero global) a toucher la rondelle, par equipe }
  { equipes du match }
  TeamId, Side, Score, Shots, ShotAtt, Hits, FOW, PIM, PPG, PPOpp, Saves, FLine, DPair, ShiftT, Pulled,
  GoalieG, Chaser, GKHold, NoChange, Blocks : Array[0..1] Of LongInt;
  { penalites : 4 au plus par equipe (2 qui courent, les autres attendent) }
  PenG, PenLeft, PenSlot, PenKind : Array[0..1, 0..3] Of LongInt;
  NPen : Array[0..1] Of LongInt;
  DelT, DelG, DelSlot, DelKind, DelTick : LongInt;
  { officiels : 0-1 arbitres (brassard orange), 2-3 juges de lignes }
  OfX, OfY, OfVx, OfVy, OfDir, OfPh, OfArm : Array[0..NOF - 1] Of LongInt;
  { match }
  State, Period, PerTick, PerLen, PerMin, Level, Tick, StopT, FaceX, FaceY, FaceT, FaceDrop, FaceKey, FaceBy : LongInt;
  OffsideOn, IcingOn, PenOn, CeremOn, PullOn, InterOn, AutoAll, Paused, Human, Ctl, HomeT, Winner, EndPending : LongInt;
  Playoff, Celebrate, NextFace, DemoT, GameType, InterT, ZamX, ZamY, ZamDir : LongInt;
  CamX, CamY, CamL, CamT : LongInt;
  Banner, Banner2, Msg : String;
  BannerT, BannerC, PanelDirty : LongInt;
  { buts du match : periode, temps (secondes de jeu), equipe, buteur, passeurs, avantage numerique }
  GPer, GSec, GTeam, GScr, GA1, GA2, GPP : Array[0..39] Of LongInt;
  NGoals : LongInt;
  { tirs de barrage }
  SOScore, SOTaken : Array[0..1] Of LongInt;
  SORes : Array[0..1, 0..19] Of LongInt;
  SOTeam, SOPh, SOT, SODeke : LongInt;
  { statistiques du match par joueur (numero global) : buts, passes, tirs, minutes de penalite }
  MG, MA, MS, MPim : Array[0..NPl - 1] Of LongInt;
  { essais (/TEST) }
  TFace, TOff, TIce, TPen, TFreeze, TOut, TScrum, TPost, TStuck, TPassOk, TPass, TChk, TPoke, TReb, TEmpty : LongInt;
  { saisie }
  KeyT : Array[0..3] Of LongInt;
  SpaceDown, XDown, Charging, ShootPow, SprintT, WindT, WindPow : LongInt;
  SpaceT, XT, EnterT : LongInt;

{ ==================================================================== }
{ Reperes                                                               }
{ ==================================================================== }

Function TeamOf(P : LongInt) : LongInt;
Begin
  TeamOf := P Div 6;
End;

Function SlotOf(P : LongInt) : LongInt;
Begin
  SlotOf := P Mod 6;
End;

Function Active(P : LongInt) : Boolean;
Begin
  Active := (OnIce[P] <> 0) And (Act[P] <> A_BENCH);
End;

Function IsGoalie(P : LongInt) : Boolean;
Begin
  IsGoalie := (SlotOf(P) = 0) And (Pulled[TeamOf(P)] = 0);
End;

{ ligne de but de l'equipe T (la sienne) et de l'adversaire }
Function GLOwn(T : LongInt) : LongInt;
Begin
  If Side[T] > 0 Then GLOwn := GLX0 Else GLOwn := GLX1;
End;

Function GLOpp(T : LongInt) : LongInt;
Begin
  If Side[T] > 0 Then GLOpp := GLX1 Else GLOpp := GLX0;
End;

{ repere de l'equipe T : Fx 0 = sa ligne de but, 1000 = celle de l'adversaire ; Fy -1000 (gauche) a 1000 (droite) }
Function FxOf(T, X : LongInt) : LongInt;
Begin
  FxOf := (X - GLOwn(T)) * Side[T] * 10 Div ((GLX1 - GLX0) Div 100);
End;

Function FyOf(T, Y : LongInt) : LongInt;
Begin
  FyOf := (Y - CYf) * Side[T] * 10 Div (HalfH Div 100);
End;

Function WX(T, Fx : LongInt) : LongInt;
Begin
  WX := GLOwn(T) + Side[T] * Fx * ((GLX1 - GLX0) Div 100) Div 10;
End;

Function WY(T, Fy : LongInt) : LongInt;
Begin
  WY := CYf + Side[T] * Fy * (HalfH Div 100) Div 10;
End;

{ ligne bleue adverse dans le repere (cote de la zone) : 640 }
Const
  FxBlueOpp = 640; FxBlueOwn = 360; FxRed = 500;

{ zone de la rondelle pour l'equipe T : 0 defensive, 1 neutre, 2 offensive }
Function ZoneFor(T : LongInt) : LongInt;
Begin
  If PuckZone = 0 Then ZoneFor := 1
  Else If PuckZone = Side[T] Then ZoneFor := 2
  Else ZoneFor := 0;
End;

{ penalites qui courent (joueurs au banc des punitions) }
Function PenRun(T : LongInt) : LongInt;
Begin
  PenRun := MinL(NPen[T], 2);
End;

{ joueurs (hors gardien) sur la glace }
Function Skaters(T : LongInt) : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := T * 6 + 1 To T * 6 + 5 Do
    If OnIce[P] <> 0 Then Inc(N);
  If (Pulled[T] <> 0) And (OnIce[T * 6] <> 0) Then Inc(N);
  Skaters := N;
End;

{ secondes de jeu qui restent a la periode }
Function PerSec : LongInt;
Begin
  If Period >= 4 Then
  Begin
    If Playoff <> 0 Then PerSec := 1200 Else PerSec := 300;
  End
  Else PerSec := 1200;
End;

Function PerTicks : LongInt;
Begin
  PerTicks := MaxL(PerLen * PerSec Div 1200, 25);
End;

Function SecLeft : LongInt;
Begin
  SecLeft := MaxL(0, PerSec - PerTick * PerSec Div PerTicks);
End;

{ secondes de jeu ecoulees dans la periode }
Function SecGone : LongInt;
Begin
  SecGone := PerSec - SecLeft;
End;

Function ClockStr(S : LongInt) : String;
Begin
  ClockStr := IStr(S Div 60) + ':' + Two(S Mod 60);
End;

{ tics de jeu pour S secondes de jeu }
Function GameTicks(S : LongInt) : LongInt;
Begin
  GameTicks := MaxL(S * PerLen Div 1200, 1);
End;

Function PeriodShort : String;
Begin
  Case Period Of
    1 : PeriodShort := '1re';
    2 : PeriodShort := '2e';
    3 : PeriodShort := '3e';
    4 : PeriodShort := 'Prol.';
  Else
    If (Playoff <> 0) And (Period < 9) Then PeriodShort := IStr(Period - 3) + 'e prol.' Else PeriodShort := 'T.B.';
  End;
End;

Function PeriodName : String;
Begin
  If State = S_OVER Then PeriodName := 'Fin du match'
  Else If State = S_INTER Then PeriodName := 'Entracte'
  Else If State = S_INTRO Then PeriodName := 'Avant-match'
  Else
    Case Period Of
      1 : PeriodName := '1re p'#130'riode';
      2 : PeriodName := '2e p'#130'riode';
      3 : PeriodName := '3e p'#130'riode';
      4 : PeriodName := 'Prolongation';
    Else
      If Playoff <> 0 Then PeriodName := IStr(Period - 3) + 'e prolongation' Else PeriodName := 'Tirs de barrage';
    End;
End;

{ ==================================================================== }
{ Image de la patinoire (monde de WW x WH points, ligne par ligne)      }
{ ==================================================================== }

Procedure RPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < WW) And (Y >= 0) And (Y < WH) Then Rink[Y * WW + X] := C;
End;

Procedure RRect(Xa, Ya, Xb, Yb, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := MaxL(Ya, 0) To MinL(Yb, WH - 1) Do
    For X := MaxL(Xa, 0) To MinL(Xb, WW - 1) Do Rink[Y * WW + X] := C;
End;

{ distance (en 1/4 de point, positive dehors) au bord de la glace, coins arrondis }
Function EdgeD(X, Y : LongInt) : LongInt;
Var Qx, Qy, Cx, Cy, Hw, Hh, R, O : LongInt;
Begin
  { coordonnees en quarts de point, centre de la patinoire }
  Cx := (RX0 * 2 + RPW) * 2; Cy := (RY0 * 2 + RPH) * 2;
  Hw := RPW * 2; Hh := RPH * 2; R := 28 * 16;
  Qx := Abs(X * 4 + 2 - Cx) - (Hw - R); Qy := Abs(Y * 4 + 2 - Cy) - (Hh - R);
  If (Qx > 0) And (Qy > 0) Then O := ISqrt(Qx * Qx + Qy * Qy)
  Else If Qx > 0 Then O := Qx
  Else If Qy > 0 Then O := Qy
  Else O := MaxL(Qx, Qy);
  EdgeD := O - R;
End;

Function OnRinkPix(X, Y : LongInt) : Boolean;
Begin
  OnRinkPix := EdgeD(X, Y) <= 0;
End;

{ trait sur la glace seulement }
Procedure IcePix(X, Y, C : LongInt);
Begin
  If OnRinkPix(X, Y) Then RPix(X, Y, C);
End;

Procedure IceRect(Xa, Ya, Xb, Yb, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Ya To Yb Do
    For X := Xa To Xb Do IcePix(X, Y, C);
End;

{ cercle (trait de 2 points) }
Procedure IceCircle(Cx, Cy, R, C : LongInt);
Var X, Y, K, Rr : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    Rr := (R - K) * (R - K);
    For X := -(R - K) To R - K Do
    Begin
      Y := ISqrt(Rr - X * X);
      IcePix(Cx + X, Cy - Y, C); IcePix(Cx + X, Cy + Y, C);
    End;
    For Y := -(R - K) To R - K Do
    Begin
      X := ISqrt(Rr - Y * Y);
      IcePix(Cx - X, Cy + Y, C); IcePix(Cx + X, Cy + Y, C);
    End;
  End;
End;

Procedure IceDisk(Cx, Cy, R, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
      If X * X + Y * Y <= R * R + R Then IcePix(Cx + X, Cy + Y, C);
End;

{ texte de la police VGA dans l'image de la patinoire }
Procedure RText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then RPix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

{ cercle de mise au jeu de zone : cercle, point, traits de hachure }
Procedure EndCircle(Cx, Cy : LongInt);
Var S : LongInt;
Begin
  IceCircle(Cx, Cy, 60, C_RED);
  IceDisk(Cx, Cy, 4, C_RED);
  For S := -1 To 1 Do
    If S <> 0 Then
    Begin
      IceRect(Cx + S * 12, Cy - 69, Cx + S * 12 + 1, Cy - 60, C_RED);
      IceRect(Cx + S * 12, Cy + 60, Cx + S * 12 + 1, Cy + 69, C_RED);
      { petits L autour du point }
      IceRect(Cx + S * 8, Cy - 8, Cx + S * 8 + S * 6, Cy - 7, C_RED);
      IceRect(Cx + S * 8, Cy + 7, Cx + S * 8 + S * 6, Cy + 8, C_RED);
    End;
End;

{ filet (vu de dessus) derriere la ligne de but Gx (Dx : -1 filet a gauche, 1 a droite) }
Procedure NetImage(Gx, Cy, Dx : LongInt);
Var X, Y, Xa, Xb, D : LongInt;
Begin
  D := NetD Div F;
  If Dx < 0 Then
  Begin
    Xa := Gx - D; Xb := Gx;
  End
  Else
  Begin
    Xa := Gx; Xb := Gx + D;
  End;
  For Y := Cy - 12 To Cy + 12 Do
    For X := Xa To Xb Do
      If ((X + Y) Mod 3 = 0) Or ((X - Y + 300) Mod 3 = 0) Then RPix(X, Y, C_MESH) Else RPix(X, Y, C_NET);
  { cadre rouge }
  RRect(Xa, Cy - 13, Xb, Cy - 12, C_POST); RRect(Xa, Cy + 12, Xb, Cy + 13, C_POST);
  If Dx < 0 Then RRect(Xa - 1, Cy - 13, Xa, Cy + 13, C_POST) Else RRect(Xb, Cy - 13, Xb + 1, Cy + 13, C_POST);
End;

{ bancs des joueurs (en haut) et des punitions (en bas) }
Procedure Benches;
Var X, K, T, C : LongInt;
Begin
  { bancs des joueurs : equipe locale a gauche de la ligne rouge }
  For T := 0 To 1 Do
  Begin
    If T = HomeT Then X := RX0 + 400 - 150 Else X := RX0 + 400 + 30;
    RRect(X, RY0 - 24, X + 120, RY0 - 9, C_WOOD);
    RRect(X, RY0 - 24, X + 120, RY0 - 21, C_T + 16 * T + J_MAIN);
    { reservistes : casques et epaules }
    For K := 0 To 8 Do
    Begin
      C := C_T + 16 * T + J_HELM;
      RRect(X + 6 + K * 13, RY0 - 18, X + 11 + K * 13, RY0 - 13, C_T + 16 * T + J_MAIN);
      RRect(X + 7 + K * 13, RY0 - 21, X + 10 + K * 13, RY0 - 18, C);
    End;
    { porte }
    RRect(X + 118, RY0 - 9, X + 120, RY0 - 8, C_GRAY);
  End;
  { banc des punitions et chronometreurs }
  RRect(RX0 + 400 - 62, RY0 + RPH + 9, RX0 + 400 + 62, RY0 + RPH + 26, C_DGRAY);
  RRect(RX0 + 400 - 60, RY0 + RPH + 10, RX0 + 400 - 14, RY0 + RPH + 24, C_WOOD);
  RRect(RX0 + 400 + 14, RY0 + RPH + 10, RX0 + 400 + 60, RY0 + RPH + 24, C_WOOD);
  RRect(RX0 + 400 - 10, RY0 + RPH + 10, RX0 + 400 + 10, RY0 + RPH + 24, C_LGRAY);
  RRect(RX0 + 400 - 6, RY0 + RPH + 13, RX0 + 400 + 5, RY0 + RPH + 17, C_BLACK);
End;

{ panneaux publicitaires lumineux autour des gradins }
Procedure Ribbon(Y : LongInt);
Var X, K, C : LongInt; S : String;
Begin
  K := 0; X := 0;
  While X < WW Do
  Begin
    Case K Mod 5 Of
      0 : Begin C := C_NAVY; S := 'OS2-ZERO'; End;
      1 : Begin C := C_BRED; S := 'LNA'; End;
      2 : Begin C := C_DGREEN; S := 'PASCAL'; End;
      3 : Begin C := C_PURPLE; S := 'OS/2 WARP'; End;
    Else
      Begin C := C_DBROWN; S := 'GLADIR'; End;
    End;
    RRect(X, Y, X + 108, Y + 17, C);
    RRect(X + 109, Y, X + 109, Y + 17, C_BLACK);
    RText(X + (109 - Length(S) * 8) Div 2, Y + 1, S, C_WHITE);
    X := X + 110;
    Inc(K);
  End;
End;

Procedure RenderRink;
Var X, Y, D, C, Cx, Cy, K, S, Gl : LongInt;
Begin
  Cx := RX0 + RPW Div 2; Cy := RY0 + RPH Div 2;
  { gradins : sieges et spectateurs }
  For Y := 0 To WH - 1 Do
    For X := 0 To WW - 1 Do
    Begin
      C := C_SEAT;
      If ((X + (Y Div 6) * 3) Mod 6 < 4) And (Y Mod 6 < 4) Then
      Begin
        K := Rnd(9);
        If K < 4 Then C := C_CROWD1 + K
        Else If K = 4 Then C := C_SKIN1
        Else If K = 5 Then C := C_SKIN2;
      End;
      Rink[Y * WW + X] := C;
    End;
  Ribbon(4);
  Ribbon(WH - 22);
  { glace, bande (blanche), plinthe (jaune), baie vitree }
  For Y := RY0 - 12 To RY0 + RPH + 12 Do
    For X := RX0 - 12 To RX0 + RPW + 12 Do
    Begin
      D := EdgeD(X, Y);
      If D <= 0 Then
      Begin
        K := Rnd(14);
        If K = 0 Then C := C_ICE2 Else If K = 1 Then C := C_ICE3 Else C := C_ICE1;
      End
      Else If D <= 4 Then C := C_KICK
      Else If D <= 22 Then C := C_BOARD
      Else If D <= 30 Then C := C_GLASS
      Else Continue;
      Rink[Y * WW + X] := C;
    End;
  Benches;
  { logo de l'equipe locale au centre de la glace }
  CvSet(2);
  DrawLogo(TeamId[HomeT], HomeT, Cx - 38, Cy - 38, 76);
  { ligne rouge centrale (12 pouces) avec ses tirets blancs }
  For Y := RY0 To RY0 + RPH Do
    For X := Cx - 2 To Cx + 1 Do
    Begin
      C := C_RED;
      If (X >= Cx - 1) And (X <= Cx) And (Y Mod 14 < 3) Then C := C_ICE1;
      IcePix(X, Y, C);
    End;
  { lignes bleues }
  For S := -1 To 1 Do
    If S <> 0 Then IceRect(Cx + S * 100 - 2, RY0, Cx + S * 100 + 1, RY0 + RPH, C_BLUE);
  { lignes de but et filets }
  For S := 0 To 1 Do
  Begin
    If S = 0 Then Gl := RX0 + 44 Else Gl := RX0 + RPW - 44;
    IceRect(Gl, RY0, Gl, RY0 + RPH, C_RED);
    { enclave (demi-cercle de 6 pieds) }
    For Y := -24 To 24 Do
      For X := 1 To 24 Do
        If X * X + Y * Y <= 576 Then
        Begin
          If S = 0 Then D := Gl + X Else D := Gl - X;
          If X * X + Y * Y >= 520 Then IcePix(D, Cy + Y, C_RED) Else IcePix(D, Cy + Y, C_CREASE);
        End;
    { trapeze derriere le filet }
    For X := 0 To 44 Do
    Begin
      If S = 0 Then D := Gl - X Else D := Gl + X;
      IcePix(D, Cy - 36 - X * 20 Div 44, C_RED);
      IcePix(D, Cy + 36 + X * 20 Div 44, C_RED);
    End;
    If S = 0 Then NetImage(Gl, Cy, -1) Else NetImage(Gl, Cy, 1);
    { cercles de mise au jeu de zone }
    If S = 0 Then D := Gl + 80 Else D := Gl - 80;
    EndCircle(D, Cy - 88);
    EndCircle(D, Cy + 88);
  End;
  { cercle et point de mise au jeu au centre, points de la zone neutre }
  IceCircle(Cx, Cy, 60, C_BLUE);
  IceDisk(Cx, Cy, 2, C_BLUE);
  For S := -1 To 1 Do
    If S <> 0 Then
    Begin
      IceDisk(Cx + S * 80, Cy - 88, 4, C_RED);
      IceDisk(Cx + S * 80, Cy + 88, 4, C_RED);
    End;
  { demi-cercle des arbitres devant la table }
  For X := -40 To 40 Do
  Begin
    Y := ISqrt(1600 - X * X);
    IcePix(Cx + X, RY0 + RPH - Y, C_RED);
  End;
  CvSet(0);
End;

{ ==================================================================== }
{ Dessin dans la vue (Fb : lignes de bas en haut)                       }
{ ==================================================================== }

Procedure VPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < VW) And (Y >= 0) And (Y < VH) Then Fb[(VH - 1 - Y) * VW + X] := C;
End;

Procedure VHLine(Xa, Xb, Y, C : LongInt);
Var X, B : LongInt;
Begin
  If (Y < 0) Or (Y >= VH) Then Exit;
  If Xa < 0 Then Xa := 0;
  If Xb > VW - 1 Then Xb := VW - 1;
  B := (VH - 1 - Y) * VW;
  For X := Xa To Xb Do Fb[B + X] := C;
End;

Procedure VRect(Xa, Ya, Xb, Yb, C : LongInt);
Var Y : LongInt;
Begin
  For Y := Ya To Yb Do VHLine(Xa, Xb, Y, C);
End;

Procedure VEll(Cx, Cy, Rx, Ry, C : LongInt);
Var Y, W : LongInt;
Begin
  If Ry <= 0 Then
  Begin
    VHLine(Cx - Rx, Cx + Rx, Cy, C);
    Exit;
  End;
  For Y := -Ry To Ry Do
  Begin
    W := Rx * ISqrt((Ry * Ry - Y * Y) * 100) Div (Ry * 10);
    VHLine(Cx - W, Cx + W, Cy + Y, C);
  End;
End;

Procedure VLine(Xa, Ya, Xb, Yb, C : LongInt);
Var Dx, Dy, N, K : LongInt;
Begin
  Dx := Xb - Xa; Dy := Yb - Ya;
  N := MaxL(Abs(Dx), Abs(Dy));
  If N = 0 Then
  Begin
    VPix(Xa, Ya, C);
    Exit;
  End;
  For K := 0 To N Do VPix(Xa + Dx * K Div N, Ya + Dy * K Div N, C);
End;

Procedure VText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then VPix(X + (I - 1) * 8 + K, Y + R, C);
    End;
End;

{ texte avec ombre }
Procedure VTextS(X, Y : LongInt; S : String; C : LongInt);
Begin
  VText(X + 1, Y + 1, S, C_BLACK);
  VText(X, Y, S, C);
End;

{ texte agrandi deux fois, avec ombre }
Procedure VBig(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K, Px_, Py_ : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Px_ := X + (I - 1) * 16 + K * 2; Py_ := Y + R * 2;
          VRect(Px_ + 2, Py_ + 2, Px_ + 3, Py_ + 3, C_BLACK);
        End;
    End;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Px_ := X + (I - 1) * 16 + K * 2; Py_ := Y + R * 2;
          VRect(Px_, Py_, Px_ + 1, Py_ + 1, C);
        End;
    End;
End;

{ ==================================================================== }
{ Joueurs, gardiens, officiels, rondelle                                }
{ ==================================================================== }

Function SkinC(P : LongInt) : LongInt;
Begin
  Case Skin[P] Of
    0 : SkinC := C_SKIN1;
    1 : SkinC := C_SKIN2;
  Else
    SkinC := C_SKIN3;
  End;
End;

{ patineur P, patins en (Sx, Sy) dans la vue }
Procedure DrawSkater(P, Sx, Sy : LongInt);
Var T, D, S, Ex, Ey, Jm, Jt, Pn, Hl, Hx, Hy, Bx_, By_, K, Lx, Rx, Sk : LongInt;
Begin
  T := TeamOf(P); D := Dir[P];
  Ex := DXv[D]; Ey := DYv[D];
  Jm := C_T + 16 * T + J_MAIN; Jt := C_T + 16 * T + J_TRIM; Pn := C_T + 16 * T + J_PANTS; Hl := C_T + 16 * T + J_HELM;
  Sk := SkinC(P);
  If Act[P] = A_FALL Then
  Begin
    { joueur etendu sur la glace }
    VEll(Sx, Sy, 9, 3, C_SHADOW);
    VHLine(Sx + 3, Sx + 9, Sy - 2, Pn);
    VPix(Sx + 10, Sy - 2, C_BLACK); VPix(Sx + 10, Sy - 1, C_BLACK);
    VEll(Sx - 2, Sy - 3, 4, 2, Jm);
    VHLine(Sx - 4, Sx, Sy - 3, Jt);
    VEll(Sx - 7, Sy - 3, 2, 2, Hl);
    VLine(Sx - 5, Sy + 1, Sx + 6, Sy + 3, C_DGRAY);
    Exit;
  End;
  { foulee : jambes en opposition }
  K := (Phase[P] Div 3) Mod 4;
  If Abs(Vx[P]) + Abs(Vy[P]) < 60 Then K := 0;
  Case K Of
    1 : S := 3;
    3 : S := -3;
  Else
    S := 0;
  End;
  If Act[P] = A_CHECK Then
  Begin
    Sx := Sx + Ex * 2 Div 1000; Sy := Sy + Ey Div 1000;
  End;
  VEll(Sx + 2, Sy, 6, 2, C_SHADOW);
  { patins }
  Lx := Sx - 2 + Ex * S Div 1000; Rx := Sx + 2 - Ex * S Div 1000;
  VLine(Lx - Ex * 2 Div 1000, Sy + Ey * S Div 1000, Lx + Ex * 2 Div 1000, Sy + Ey * S Div 1000, C_BLACK);
  VLine(Rx - Ex * 2 Div 1000, Sy - Ey * S Div 1000, Rx + Ex * 2 Div 1000, Sy - Ey * S Div 1000, C_BLACK);
  { bas (couleur du chandail, rayure) }
  VLine(Sx - 2, Sy - 6, Lx, Sy - 1 + Ey * S Div 1000, Jm);
  VLine(Sx + 1, Sy - 6, Rx, Sy - 1 - Ey * S Div 1000, Jm);
  VPix(Sx - 2, Sy - 4, Jt); VPix(Sx + 1, Sy - 4, Jt);
  { culotte }
  VRect(Sx - 3, Sy - 9, Sx + 2, Sy - 6, Pn);
  { chandail : epaules larges, bandes aux bras }
  VEll(Sx, Sy - 12, 5, 3, Jm);
  VHLine(Sx - 3, Sx + 2, Sy - 9, Jt);
  If D In [0, 1, 7] Then VHLine(Sx - 2, Sx + 2, Sy - 14, Jt);
  { baton et gants : la palette va devant le joueur, la ou il porte la rondelle }
  Bx_ := Sx + Ex * 8 Div 1000 + Ey * 2 Div 1000; By_ := Sy + Ey * 4 Div 1000 - 1;
  If Act[P] = A_JOY Then
  Begin
    VLine(Sx + 3, Sy - 14, Sx + 6, Sy - 26, C_DGRAY);
    VLine(Sx - 4, Sy - 13, Sx + 3, Sy - 15, Jm);
    VPix(Sx + 3, Sy - 15, Pn);
  End
  Else If Act[P] = A_WIND Then
  Begin
    { elan du tir frappe : baton leve derriere }
    Hx := Sx - Ex * 3 Div 1000; Hy := Sy - 11;
    VLine(Hx, Hy, Hx - Ex * 9 Div 1000, Hy - 9, C_DGRAY);
    VPix(Hx, Hy, Pn);
  End
  Else
  Begin
    Hx := Sx + Ex * 3 Div 1000 + 2; Hy := Sy - 11;
    VLine(Hx, Hy, Bx_, By_, C_DGRAY);
    VLine(Bx_, By_, Bx_ - Ey * 3 Div 1000, By_ + Ex * 2 Div 1000, C_BLACK);
    VPix(Bx_, By_, C_WHITE);
    VPix(Hx, Hy, Pn); VPix(Hx - 2, Hy - 1, Pn);
  End;
  { casque, visage du cote du regard }
  VEll(Sx, Sy - 17, 3, 3, Hl);
  If D <> 0 Then
  Begin
    VPix(Sx + Ex * 2 Div 1000, Sy - 17 + Ey * 1 Div 1000, Sk);
    VPix(Sx + Ex * 2 Div 1000, Sy - 16 + Ey * 1 Div 1000, Sk);
  End;
  VPix(Sx - 1, Sy - 19, Jt);
End;

{ gardien : jambieres, mitaine, biscuit, masque }
Procedure DrawGoalie(P, Sx, Sy : LongInt);
Var T, Jm, Jt, Pn, D, Ex, Gx : LongInt;
Begin
  T := TeamOf(P);
  Jm := C_T + 16 * T + J_MAIN; Jt := C_T + 16 * T + J_TRIM; Pn := C_T + 16 * T + J_PANTS;
  D := Dir[P]; Ex := DXv[D];
  If Act[P] = A_FALL Then
  Begin
    DrawSkater(P, Sx, Sy);
    Exit;
  End;
  If Act[P] = A_SAVE Then
  Begin
    { papillon : jambieres a plat sur la glace }
    VEll(Sx + 1, Sy, 11, 3, C_SHADOW);
    VRect(Sx - 11, Sy - 3, Sx - 1, Sy, C_WHITE); VRect(Sx + 1, Sy - 3, Sx + 11, Sy, C_WHITE);
    VHLine(Sx - 10, Sx - 2, Sy - 2, Jt); VHLine(Sx + 2, Sx + 10, Sy - 2, Jt);
    VRect(Sx - 3, Sy - 7, Sx + 3, Sy - 3, Pn);
    VEll(Sx, Sy - 10, 6, 4, Jm);
    VEll(Sx - 8, Sy - 11, 3, 3, C_WHITE); VRect(Sx + 6, Sy - 13, Sx + 9, Sy - 9, C_WHITE);
    VEll(Sx, Sy - 16, 3, 3, C_WHITE); VPix(Sx, Sy - 16, C_DGRAY); VPix(Sx - 1, Sy - 18, Jm); VPix(Sx + 1, Sy - 18, Jm);
    Exit;
  End;
  VEll(Sx + 2, Sy, 8, 2, C_SHADOW);
  { jambieres }
  VRect(Sx - 6, Sy - 8, Sx - 1, Sy, C_WHITE); VRect(Sx + 1, Sy - 8, Sx + 6, Sy, C_WHITE);
  VHLine(Sx - 6, Sx - 1, Sy - 5, Jt); VHLine(Sx + 1, Sx + 6, Sy - 5, Jt);
  VHLine(Sx - 6, Sx - 1, Sy - 2, Jt); VHLine(Sx + 1, Sx + 6, Sy - 2, Jt);
  { culotte et plastron }
  VRect(Sx - 4, Sy - 11, Sx + 3, Sy - 8, Pn);
  VEll(Sx, Sy - 14, 7, 4, Jm);
  VHLine(Sx - 6, Sx + 5, Sy - 12, Jt);
  { mitaine (a gauche) et biscuit (a droite), baton large }
  VEll(Sx - 9, Sy - 12, 3, 3, C_WHITE); VPix(Sx - 9, Sy - 12, Jt);
  VRect(Sx + 6, Sy - 15, Sx + 9, Sy - 10, C_WHITE);
  VLine(Sx + 7, Sy - 10, Sx + 4, Sy + 1, C_DGRAY);
  Gx := Sx + 4 - Ex * 4 Div 1000;
  VHLine(MinL(Sx + 4, Gx), MaxL(Sx + 4, Gx), Sy + 1, C_DGRAY);
  { masque blanc, grille }
  VEll(Sx, Sy - 20, 3, 3, C_WHITE);
  VPix(Sx + Ex * 1 Div 1000, Sy - 20, C_DGRAY); VPix(Sx + Ex * 1 Div 1000, Sy - 19, C_DGRAY);
  VPix(Sx - 1, Sy - 22, Jm); VPix(Sx + 1, Sy - 22, Jm);
End;

{ officiel K : chandail raye noir et blanc ; brassard orange pour les arbitres }
Procedure DrawOfficial(K, Sx, Sy : LongInt);
Var S, Ex, Ey, Ph, Y, C : LongInt;
Begin
  Ex := DXv[OfDir[K]]; Ey := DYv[OfDir[K]];
  Ph := (OfPh[K] Div 3) Mod 4;
  If Abs(OfVx[K]) + Abs(OfVy[K]) < 60 Then Ph := 0;
  Case Ph Of
    1 : S := 3;
    3 : S := -3;
  Else
    S := 0;
  End;
  VEll(Sx + 2, Sy, 5, 2, C_SHADOW);
  VLine(Sx - 2, Sy - 6, Sx - 2 + Ex * S Div 1000, Sy + Ey * S Div 1000, C_BLACK);
  VLine(Sx + 1, Sy - 6, Sx + 1 - Ex * S Div 1000, Sy - Ey * S Div 1000, C_BLACK);
  VRect(Sx - 3, Sy - 9, Sx + 2, Sy - 6, C_BLACK);
  For Y := Sy - 15 To Sy - 9 Do
  Begin
    If ((Y - Sy) And 1) = 0 Then C := C_BLACK Else C := C_WHITE;
    VHLine(Sx - 4, Sx + 3, Y, C);
  End;
  { bras : leve (penalite differee, sifflet) ou le long du corps }
  If OfArm[K] > 0 Then
  Begin
    VLine(Sx + 3, Sy - 14, Sx + 5, Sy - 24, C_WHITE);
    VPix(Sx + 5, Sy - 25, C_SKIN1);
    If K < 2 Then VPix(Sx + 4, Sy - 19, C_ORANGE);
  End
  Else
  Begin
    VLine(Sx + 4, Sy - 14, Sx + 5, Sy - 9, C_WHITE);
    If K < 2 Then VPix(Sx + 4, Sy - 13, C_ORANGE);
  End;
  VLine(Sx - 5, Sy - 14, Sx - 6, Sy - 9, C_WHITE);
  If K < 2 Then
  Begin
    VPix(Sx - 5, Sy - 13, C_ORANGE); VPix(Sx - 5, Sy - 12, C_ORANGE);
  End;
  VEll(Sx, Sy - 17, 2, 2, C_SKIN1);
  VHLine(Sx - 2, Sx + 2, Sy - 19, C_BLACK);
End;

Procedure DrawPuck;
Var Sx, Sy, H : LongInt;
Begin
  Sx := Bx Div F - CamL; Sy := By Div F - CamT; H := Bz Div F;
  If H > 0 Then VEll(Sx + H Div 3, Sy, 2, 1, C_SHADOW);
  VRect(Sx - 1, Sy - 1 - H, Sx + 1, Sy - H, C_PUCK);
  VPix(Sx - 1, Sy - 1 - H, C_DGRAY);
End;

{ montants et barre des buts : par-dessus les joueurs }
Procedure DrawGoalFrames;
Var K, Gx, Cy : LongInt;
Begin
  Cy := CYf Div F - CamT;
  For K := 0 To 1 Do
  Begin
    If K = 0 Then Gx := GLX0 Div F - CamL Else Gx := GLX1 Div F - CamL;
    VRect(Gx - 1, Cy - 13 - 4, Gx, Cy - 12, C_POST);
    VRect(Gx - 1, Cy + 12 - 4, Gx, Cy + 13, C_POST);
    VRect(Gx - 1, Cy - 17, Gx, Cy + 9, C_POST);
  End;
End;

{ ==================================================================== }
{ Equipes humaines, jeu en ligne                                        }
{ ==================================================================== }

{ tirs de barrage (saison : 5e "periode") }
Function InSO : Boolean;
Begin
  InSO := (Period = 5) And (Playoff = 0);
End;

Var
  { commandes en attente : changement de joueur, retrait du gardien, tir (force), mise au jeu de l'invite }
  TabDown, GoalDown, ShotReq, FaceKeyO : LongInt;
  CtxTab, CtxGoal : Array[0..1] Of LongInt;

Function HumanTeam(T : LongInt) : Boolean;
Begin
  HumanTeam := (AutoAll = 0) And (T = Human);
  If NetHk = 1 Then HumanTeam := (T = 0) Or (T = 1);
End;

Function IsHuman(P : LongInt) : Boolean;
Begin
  IsHuman := (AutoAll = 0) And (TeamOf(P) = Human) And (P = Ctl);
  { en ligne : le joueur controle de l'autre equipe humaine }
  If (NetHk = 1) And (AutoAll = 0) And (TeamOf(P) <> Human) And (P = CtxCtl[TeamOf(P)]) Then IsHuman := True;
End;

{ joueur controle de l'equipe humaine T }
Function CtlOf(T : LongInt) : LongInt;
Begin
  If T = Human Then CtlOf := Ctl Else If NetHk = 1 Then CtlOf := CtxCtl[T] Else CtlOf := -1;
End;

{ en ligne (hote) : la commande courante devient celle de l'equipe T }
Procedure NetCtx(T : LongInt);
Var K : LongInt;
Begin
  If (NetHk <> 1) Or (T = Human) Or (T < 0) Or (T > 1) Then Exit;
  CtxCtl[Human] := Ctl; CtxSpace[Human] := SpaceDown; CtxX[Human] := XDown; CtxCharg[Human] := ShotReq;
  CtxTab[Human] := TabDown; CtxGoal[Human] := GoalDown;
  CtxPow[Human] := ShootPow; CtxPDX[Human] := PadDX; CtxPDY[Human] := PadDY; CtxPSp[Human] := PadSp;
  CtxSprint[Human] := SprintT;
  For K := 0 To 3 Do CtxKey[Human, K] := KeyT[K];
  Human := T;
  Ctl := CtxCtl[T]; SpaceDown := CtxSpace[T]; XDown := CtxX[T]; ShotReq := CtxCharg[T];
  TabDown := CtxTab[T]; GoalDown := CtxGoal[T];
  ShootPow := CtxPow[T]; PadDX := CtxPDX[T]; PadDY := CtxPDY[T]; PadSp := CtxPSp[T]; SprintT := CtxSprint[T];
  For K := 0 To 3 Do KeyT[K] := CtxKey[T, K];
End;

Function OffR(P : LongInt) : LongInt;
Begin
  OffR := POff(Ros[P]);
End;

Function DefR(P : LongInt) : LongInt;
Begin
  DefR := PDef(Ros[P]);
End;

{ ==================================================================== }
{ Alignements, trios, penalites                                         }
{ ==================================================================== }

Const
  NPK = 11;
  PenName : Array[0..10] Of String[30] = ('Accrochage', 'Croc-en-jambe', 'Cinglage', 'Retenue',
                                          'B'#131'ton '#130'lev'#130, 'Rudesse', 'Obstruction', 'Darder',
                                          'Retarder le match', 'Charge', 'Mise en '#130'chec par-derri'#138're');
  PK_HOOK = 0; PK_TRIP = 1; PK_SLASH = 2; PK_HOLD = 3; PK_HIGH = 4; PK_ROUGH = 5; PK_INTERF = 6; PK_SPEAR = 7;
  PK_DELAY = 8; PK_CHARGE = 9; PK_BOARD = 10;

Var
  ShiftMax, GoalSongT, HatN, LastFaceT : LongInt;
  HatX, HatY, HatC : Array[0..11] Of LongInt;
  Star : Array[0..2] Of LongInt;

{ joueur (numero global) de la place S de l'equipe T selon les trios }
Function SlotRos(T, S : LongInt) : LongInt;
Var R : LongInt;
Begin
  Case S Of
    0 : If Pulled[T] <> 0 Then R := 6 + 3 * (1 - FLine[T]) Else R := GoalieG[T] Mod NRos;
    1 : R := 2 + 2 * DPair[T];
    2 : R := 3 + 2 * DPair[T];
    3 : R := 6 + 3 * FLine[T];
    4 : R := 7 + 3 * FLine[T];
  Else
    R := 8 + 3 * FLine[T];
  End;
  SlotRos := TeamId[T] * NRos + R;
End;

Procedure AssignSlot(P : LongInt);
Var T : LongInt;
Begin
  T := TeamOf(P);
  Ros[P] := SlotRos(T, SlotOf(P));
  Skin[P] := (Ros[P] * 7 + 1) Mod 5;
  If Skin[P] > 2 Then Skin[P] := 0;
  Hair[P] := Ros[P] Mod 3;
  If IsGoalie(P) Then Spd[P] := 640 + PSave(Ros[P]) * 2 Else Spd[P] := 700 + PSkate(Ros[P]) * 5;
End;

Procedure AssignLines(T : LongInt);
Var S : LongInt;
Begin
  For S := 0 To 5 Do AssignSlot(T * 6 + S);
End;

{ porte du banc des punitions (equipe T) }
Procedure BoxDoor(T : LongInt; Var X, Y : LongInt);
Begin
  If T = 0 Then X := CXf - 30 * F Else X := CXf + 30 * F;
  Y := Y1 - 2 * FT;
End;

{ porte du banc des joueurs }
Procedure BenchDoor(T : LongInt; Var X, Y : LongInt);
Begin
  If T = HomeT Then X := CXf - 30 * F Else X := CXf + 150 * F;
  Y := Y0 + 2 * FT;
End;

{ qui est sur la glace : penalites, prolongation a 3 contre 3 }
Procedure UpdateOnIce;
Var T, S, P, N, K, Was, X, Y : LongInt; On : Boolean;
Begin
  If InSO Then Exit;
  For T := 0 To 1 Do
    For S := 0 To 5 Do
    Begin
      P := T * 6 + S;
      Was := OnIce[P];
      If S = 0 Then On := True
      Else If (Period = 4) And (Playoff = 0) Then
      Begin
        N := 3 + MaxL(0, PenRun(1 - T) - PenRun(T));
        On := (S = 1) Or (S = 3) Or (S = 4) Or ((N >= 4) And (S = 5)) Or ((N >= 5) And (S = 2));
      End
      Else
      Begin
        On := True;
        For K := 0 To PenRun(T) - 1 Do
          If PenSlot[T, K] = S Then On := False;
      End;
      If On Then OnIce[P] := 1 Else OnIce[P] := 0;
      If (OnIce[P] <> 0) And (Was = 0) Then
      Begin
        { retour sur la glace : par la porte du banc des punitions }
        BoxDoor(T, X, Y);
        Px[P] := X; Py[P] := Y; Vx[P] := 0; Vy[P] := 0; Act[P] := A_NONE; ActT[P] := 0;
        TgX[P] := X; TgY[P] := Y - 6 * FT; TgS[P] := 80;
        AssignSlot(P);
      End;
      If (OnIce[P] = 0) And (Act[P] <> A_BENCH) Then Act[P] := A_NONE;
    End;
End;

{ penalite K de l'equipe T terminee }
Procedure EndPenalty(T, K : LongInt);
Var J, Sl : LongInt;
Begin
  If (K < 0) Or (K >= NPen[T]) Then Exit;
  Sl := PenSlot[T, K];
  For J := K To NPen[T] - 2 Do
  Begin
    PenG[T, J] := PenG[T, J + 1]; PenLeft[T, J] := PenLeft[T, J + 1];
    PenSlot[T, J] := PenSlot[T, J + 1]; PenKind[T, J] := PenKind[T, J + 1];
  End;
  Dec(NPen[T]);
  { une penalite en attente commence : la place reste vide }
  If (NPen[T] >= 2) And (PenSlot[T, 1] < 0) Then PenSlot[T, 1] := Sl;
  UpdateOnIce;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Arbitres : arrets de jeu                                              }
{ ==================================================================== }

Function TeamTag(T : LongInt) : String;
Begin
  TeamTag := TAbbr[TeamId[T]];
End;

{ point de mise au jeu le plus proche ; K : 0 centre, 1-4 zone neutre, 5-8 zones }
Procedure DotPos(K : LongInt; Var X, Y : LongInt);
Begin
  Case K Of
    0 : Begin X := CXf; Y := CYf; End;
    1 : Begin X := CXf - 20 * FT; Y := CYf - DotY; End;
    2 : Begin X := CXf - 20 * FT; Y := CYf + DotY; End;
    3 : Begin X := CXf + 20 * FT; Y := CYf - DotY; End;
    4 : Begin X := CXf + 20 * FT; Y := CYf + DotY; End;
    5 : Begin X := GLX0 + 20 * FT; Y := CYf - DotY; End;
    6 : Begin X := GLX0 + 20 * FT; Y := CYf + DotY; End;
    7 : Begin X := GLX1 - 20 * FT; Y := CYf - DotY; End;
  Else
    Begin X := GLX1 - 20 * FT; Y := CYf + DotY; End;
  End;
End;

Procedure NearDot(X, Y : LongInt; Var Fx, Fy : LongInt);
Var K, Ax, Ay, D, Bd : LongInt;
Begin
  Bd := MaxLongInt; Fx := CXf; Fy := CYf;
  For K := 0 To 8 Do
  Begin
    DotPos(K, Ax, Ay);
    D := Dist(X - Ax, Y - Ay);
    If D < Bd Then
    Begin
      Bd := D; Fx := Ax; Fy := Ay;
    End;
  End;
End;

{ point de la zone defensive de l'equipe T, du cote de Y }
Procedure EndDot(T, Y : LongInt; Var Fx, Fy : LongInt);
Begin
  Fx := GLOwn(T) + Side[T] * 20 * FT;
  If Y < CYf Then Fy := CYf - DotY Else Fy := CYf + DotY;
End;

{ penalite : le joueur va au banc des punitions }
Procedure AddPenalty(T, G, Slot, Kind : LongInt);
Var K, Sk0, Sk1 : LongInt; S : String;
Begin
  If NPen[T] >= 4 Then Exit;
  Sk0 := PenRun(T); Sk1 := PenRun(1 - T);
  K := NPen[T];
  PenG[T, K] := G; PenLeft[T, K] := GameTicks(120); PenKind[T, K] := Kind;
  If K < 2 Then PenSlot[T, K] := Slot Else PenSlot[T, K] := -1;
  Inc(NPen[T]);
  PIM[T] := PIM[T] + 2;
  If (G >= 0) And (G < NPl) Then MPim[G] := MPim[G] + 2;
  Inc(TPen);
  If (PenRun(T) > Sk0) And (PenRun(T) > Sk1) Then Inc(PPOpp[1 - T]);
  S := TeamTag(T) + ' ' + PlTag(G) + ' : ' + PenName[Kind] + ' (2 min)';
  Banner := 'P'#144'NALIT'#144; Banner2 := S; BannerC := C_ORANGE; BannerT := 90;
  Msg := 'P'#130'nalit'#130' mineure : ' + S;
  If T = HomeT Then PlaySnd(SN_BOO);
  PanelDirty := 1;
End;

{ arret de jeu : coup de sifflet, mise au jeu en (Fx, Fy) }
Procedure Whistle(Fx, Fy, Ticks : LongInt; B1, B2 : String; C : LongInt);
Var K, T : LongInt;
Begin
  State := S_STOP; StopT := Ticks;
  FaceX := Fx; FaceY := Fy;
  Banner := B1; Banner2 := B2; BannerC := C; BannerT := Ticks;
  Msg := B1;
  If B2 <> '' Then Msg := B1 + ' : ' + B2;
  For K := 0 To NOF - 1 Do OfArm[K] := 20;
  PlaySnd(SN_WHISTLE);
  { penalite differee : elle est imposee maintenant, mise au jeu dans la zone de l'equipe fautive }
  If DelT >= 0 Then
  Begin
    T := DelT; DelT := -1;
    AddPenalty(T, DelG, DelSlot, DelKind);
    EndDot(T, By, FaceX, FaceY);
    StopT := MaxL(StopT, 90);
  End;
  If (Own >= 0) And IsGoalie(Own) Then GKHold[TeamOf(Own)] := 0;
  PanelDirty := 1;
End;

{ faute de P (place) sur V : penalite immediate ou differee }
Procedure Foul(P, V, Kind : LongInt);
Var T : LongInt;
Begin
  T := TeamOf(P);
  If (V >= 0) And (Kind In [PK_HOOK, PK_TRIP, PK_SLASH, PK_SPEAR]) Then
  Begin
    Act[V] := A_FALL; ActT[V] := 22;
    If Own = V Then
    Begin
      Own := -1; Bvx := Vx[V] Div 2 + Rnd(400) - 200; Bvy := Vy[V] Div 2 + Rnd(400) - 200;
      NoCatchP := V; NoCatchT := 8;
    End;
    { manette : faute subie (secousse) }
    If HumanTeam(TeamOf(V)) Then PadRumble(200, 120, 7, 0);
  End;
  If (PenOn = 0) Or InSO Or (State <> S_PLAY) Then Exit;
  If DelT >= 0 Then
  Begin
    If DelT = T Then Exit;
    { les deux equipes fautives : coup de sifflet, deux penalites }
    AddPenalty(T, Ros[P], SlotOf(P), Kind);
    Whistle(CXf, CYf, 110, 'P'#144'NALIT'#144'S', 'aux deux '#130'quipes', C_ORANGE);
    NearDot(Bx, By, FaceX, FaceY);
    Exit;
  End;
  If (Own >= 0) And (TeamOf(Own) <> T) Then
  Begin
    DelT := T; DelG := Ros[P]; DelSlot := SlotOf(P); DelKind := Kind; DelTick := Tick;
    OfArm[0] := 1000000;
    Msg := 'P'#130'nalit'#130' diff'#130'r'#130'e contre ' + TeamTag(T) + ' ' + PlTag(Ros[P]) + ' (' + PenName[Kind] +
           ') : le bras de l''arbitre est lev'#130'.';
    PanelDirty := 1;
    Exit;
  End;
  DelT := T; DelG := Ros[P]; DelSlot := SlotOf(P); DelKind := Kind;
  Whistle(Bx, By, 100, 'P'#144'NALIT'#144, '', C_ORANGE);
End;

{ ==================================================================== }
{ But                                                                   }
{ ==================================================================== }

Procedure LiveRecord(G : LongInt); Forward;

Procedure Celebration(T : LongInt);
Var K : LongInt;
Begin
  Celebrate := -1;
  For K := T * 6 + 1 To T * 6 + 5 Do
    If Active(K) And (Ros[K] = TH[T, 0]) Then Celebrate := K;
  If Celebrate >= 0 Then
  Begin
    Act[Celebrate] := A_JOY; ActT[Celebrate] := 90;
  End;
End;

Procedure GoalScored(T : LongInt);
Var S, S2 : String; Sc, A1, A2, K, Pp, En : LongInt;
Begin
  Inc(Score[T]); Inc(Shots[T]);
  Sc := TH[T, 0]; A1 := TH[T, 1]; A2 := TH[T, 2];
  Pp := 0;
  If (Skaters(T) > Skaters(1 - T)) And (PenRun(1 - T) > 0) Then Pp := 1;
  If (Skaters(T) < Skaters(1 - T)) And (PenRun(T) > 0) Then Pp := 2;
  En := 0;
  If Pulled[1 - T] <> 0 Then
  Begin
    En := 1; Inc(TEmpty);
  End;
  If NGoals < 40 Then
  Begin
    GPer[NGoals] := Period; GSec[NGoals] := SecGone; GTeam[NGoals] := T;
    GScr[NGoals] := Sc; GA1[NGoals] := A1; GA2[NGoals] := A2; GPP[NGoals] := Pp + En * 4;
    Inc(NGoals);
  End;
  If Sc >= 0 Then
  Begin
    Inc(MG[Sc]); Inc(MS[Sc]);
  End;
  If A1 >= 0 Then Inc(MA[A1]);
  If A2 >= 0 Then Inc(MA[A2]);
  If Pp = 1 Then Inc(PPG[T]);
  { but en avantage numerique : la penalite mineure qui finit le plus tot prend fin }
  If Pp = 1 Then
  Begin
    K := 0;
    If (PenRun(1 - T) > 1) And (PenLeft[1 - T, 1] < PenLeft[1 - T, 0]) Then K := 1;
    EndPenalty(1 - T, K);
  End;
  If Sc >= 0 Then S2 := PlTag(Sc) + ' (' + IStr(MG[Sc]) + ')' Else S2 := 'but marqu'#130' par ' + TeamTag(T);
  S := '';
  If A1 >= 0 Then S := ' ; aides : ' + PlLast(A1);
  If A2 >= 0 Then S := S + ', ' + PlLast(A2);
  If A1 < 0 Then S := ' (sans aide)';
  { penalite differee contre l'equipe qui encaisse : annulee (mineure) }
  If DelT = 1 - T Then
  Begin
    DelT := -1; OfArm[0] := 0;
    S := S + '. La p'#130'nalit'#130' diff'#130'r'#130'e est annul'#130'e';
  End;
  If (Sc >= 0) And (MG[Sc] = 3) Then
  Begin
    Banner := 'TOUR DU CHAPEAU !';
    HatN := 12;
    For K := 0 To HatN - 1 Do
    Begin
      HatX[K] := X0 + Rnd(RPW * F); HatY[K] := Y0 + 3 * FT + Rnd(RPH * F - 6 * FT); HatC[K] := Rnd(4);
    End;
  End
  Else If En <> 0 Then Banner := 'BUT DANS UN FILET D'#144'SERT !'
  Else If Pp = 1 Then Banner := 'BUT EN AVANTAGE NUM'#144'RIQUE !'
  Else If Pp = 2 Then Banner := 'BUT EN INF'#144'RIORIT'#144' NUM'#144'RIQUE !'
  Else Banner := 'BUT !';
  State := S_STOP; StopT := 140;
  FaceX := CXf; FaceY := CYf;
  Banner2 := S2; BannerC := C_YELLOW; BannerT := 140;
  Msg := 'But de ' + TeamTag(T) + ' : ' + S2 + S + ' (' + ClockStr(SecGone) + ', ' + PeriodShort + ') - ' +
         TeamTag(0) + ' ' + IStr(Score[0]) + ', ' + TeamTag(1) + ' ' + IStr(Score[1]) + '.';
  Own := -1;
  Celebration(T);
  For K := 0 To NOF - 1 Do OfArm[K] := 30;
  If (T = HomeT) Or (AutoAll <> 0) Then
  Begin
    PlaySnd(SN_HORN);
    GoalSongT := 50;
  End
  Else
  Begin
    PlaySnd(SN_OOH);
    GoalSongT := 0;
  End;
  { manette : but marque (longue et forte), but encaisse (plus courte) }
  If HumanTeam(T) Then PadRumble(255, 220, 20, 1)
  Else If HumanTeam(1 - T) Then PadRumble(220, 90, 12, 1);
  If Sc >= 0 Then LiveRecord(Sc);
  { prolongation : mort subite }
  If Period >= 4 Then EndPending := 2;
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Rondelle : glisse, bandes, filets, buts, zones, degagement refuse      }
{ ==================================================================== }

Var
  ShotEndT, RelZone, RelP, GoalT : LongInt;

{ a qui la rondelle ? (prise de controle) ; False si le jeu s'arrete }
Function TouchPuck(P : LongInt) : Boolean;
Var T, G : LongInt;
Begin
  TouchPuck := True;
  T := TeamOf(P); G := Ros[P];
  IceT := -1;
  If DelT = T Then
  Begin
    { l'equipe fautive touche la rondelle : coup de sifflet }
    TouchPuck := False;
    Whistle(Bx, By, 100, 'P'#144'NALIT'#144, '', C_ORANGE);
    Exit;
  End;
  If LastT <> T Then
  Begin
    TH[1 - T, 0] := -1; TH[1 - T, 1] := -1; TH[1 - T, 2] := -1;
  End;
  If TH[T, 0] <> G Then
  Begin
    TH[T, 2] := TH[T, 1]; TH[T, 1] := TH[T, 0]; TH[T, 0] := G;
  End;
  LastT := T; LastP := P; LooseT := 0;
End;

{ contact sans prise de controle (deviation, tir bloque) }
Procedure Brush(P : LongInt);
Begin
  IceT := -1;
  LastT := TeamOf(P); LastP := P;
End;

{ la rondelle quitte la palette de P vers (Tx, Ty) }
Procedure Release(P, Tx, Ty, Sp, Kind, Lift : LongInt);
Var D, T : LongInt;
Begin
  T := TeamOf(P);
  D := Dist(Tx - Bx, Ty - By);
  If D < 64 Then D := 64;
  Bvx := (Tx - Bx) Div 4 * Sp Div (D Div 4 + 1); Bvy := (Ty - By) Div 4 * Sp Div (D Div 4 + 1);
  Bvz := Lift; Bz := MaxL(Bz, 0);
  Own := -1; NoCatchP := P; NoCatchT := 5;
  ShotKind := Kind; LastT := T; LastP := P; LooseT := 0; RelP := P;
  RelZone := 1;
  If FxOf(T, Bx) < FxBlueOwn Then RelZone := 0;
  { degagement refuse possible : la rondelle part de son cote de la ligne rouge }
  If FxOf(T, Bx) < FxRed - 3 Then IceT := T Else IceT := -1;
  If Kind <> K_SHOT Then ShotOn := 0;
  If IsGoalie(P) Then GKHold[T] := 0;
End;

{ un rebond sur la bande (coins arrondis) }
Procedure Boards(Var Hit : LongInt);
Var Cx, Cy, Dx, Dy, D, Nx, Ny, Dt, R, M : LongInt;
Begin
  M := 200; Cx := -1; Cy := -1;
  If (Bx < X0 + CornR) And (By < Y0 + CornR) Then Begin Cx := X0 + CornR; Cy := Y0 + CornR; End
  Else If (Bx > X1 - CornR) And (By < Y0 + CornR) Then Begin Cx := X1 - CornR; Cy := Y0 + CornR; End
  Else If (Bx < X0 + CornR) And (By > Y1 - CornR) Then Begin Cx := X0 + CornR; Cy := Y1 - CornR; End
  Else If (Bx > X1 - CornR) And (By > Y1 - CornR) Then Begin Cx := X1 - CornR; Cy := Y1 - CornR; End;
  If Cx >= 0 Then
  Begin
    Dx := Bx - Cx; Dy := By - Cy;
    D := Dist(Dx, Dy);
    R := CornR - M;
    If D > R Then
    Begin
      If D = 0 Then D := 1;
      Nx := Dx * 1000 Div D; Ny := Dy * 1000 Div D;
      Dt := (Bvx * Nx + Bvy * Ny) Div 1000;
      If Dt > 0 Then
      Begin
        Bvx := Bvx - Dt * Nx Div 1000 * 16 Div 10;
        Bvy := Bvy - Dt * Ny Div 1000 * 16 Div 10;
        Hit := MaxL(Hit, Dt);
      End;
      Bx := Cx + Nx * R Div 1000; By := Cy + Ny * R Div 1000;
    End;
    Exit;
  End;
  If Bx < X0 + M Then
  Begin
    Bx := X0 + M;
    If Bvx < 0 Then Begin Hit := MaxL(Hit, -Bvx); Bvx := -Bvx * 6 Div 10; Bvy := Bvy * 9 Div 10; End;
  End;
  If Bx > X1 - M Then
  Begin
    Bx := X1 - M;
    If Bvx > 0 Then Begin Hit := MaxL(Hit, Bvx); Bvx := -Bvx * 6 Div 10; Bvy := Bvy * 9 Div 10; End;
  End;
  If By < Y0 + M Then
  Begin
    By := Y0 + M;
    If Bvy < 0 Then Begin Hit := MaxL(Hit, -Bvy); Bvy := -Bvy * 6 Div 10; Bvx := Bvx * 9 Div 10; End;
  End;
  If By > Y1 - M Then
  Begin
    By := Y1 - M;
    If Bvy > 0 Then Begin Hit := MaxL(Hit, Bvy); Bvy := -Bvy * 6 Div 10; Bvx := Bvx * 9 Div 10; End;
  End;
End;

{ filets : but, poteau, rebond sur le cadre ou le filet }
Procedure Nets(Ox, Oy : LongInt);
Var K, Gx, Dn, Bk, T, Fr : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    If K = 0 Then
    Begin
      Gx := GLX0; Dn := -1;
    End
    Else
    Begin
      Gx := GLX1; Dn := 1;
    End;
    Bk := Gx + Dn * NetD;
    If (Abs(By - CYf) > GHW + 200) Or (Dn * (Bx - Gx) < -150) Or (Dn * (Bx - Bk) > 200) Then Continue;
    Fr := Dn * (Ox - Gx);
    If Fr <= 0 Then
    Begin
      { de face : but, poteau, ou par-dessus la barre }
      If Bz > BarH + 300 Then Continue;
      If Abs(By - CYf) < GHW - 120 Then
      Begin
        If Dn * (Bx - Gx) > 128 Then
        Begin
          { la rondelle a franchi la ligne entre les poteaux, sous la barre }
          If Gx = GLOpp(0) Then T := 0 Else T := 1;
          GoalT := T;
          Bvx := Bvx Div 5; Bvy := Bvy Div 5; Bvz := 0; Bz := 0;
          If Dn * (Bx - Bk) > -300 Then Bx := Bk - Dn * 300;
          Exit;
        End;
      End
      Else If Dn * (Bx - Gx) > -120 Then
      Begin
        { poteau }
        Bx := Gx - Dn * 200;
        Bvx := -Bvx * 6 Div 10; Bvy := Bvy + Sgn(By - CYf) * 300;
        PlaySnd(SN_POST);
        Inc(TPost);
        If (ShotKind = K_SHOT) And (ShotOn = 0) Then Msg := 'Sur le poteau !';
        PanelDirty := 1;
      End;
    End
    Else If Dn * (Ox - Bk) > 0 Then
    Begin
      { par derriere }
      Bx := Bk + Dn * 220; Bvx := -Bvx * 5 Div 10;
    End
    Else
    Begin
      { par les cotes }
      If Oy < CYf Then By := CYf - GHW - 220 Else By := CYf + GHW + 220;
      Bvy := -Bvy * 5 Div 10;
    End;
  End;
End;

Procedure Offside(P, Z : LongInt);
Var Fx, Fy : LongInt;
Begin
  Inc(TOff);
  Fx := CXf + Z * 20 * FT;
  If By < CYf Then Fy := CYf - DotY Else Fy := CYf + DotY;
  If NetHk = 0 Then OfArm[2] := 40;
  Whistle(Fx, Fy, 75, 'HORS-JEU', TeamTag(TeamOf(P)) + ' ' + PlTag(Ros[P]), C_WHITE);
End;

{ la rondelle entre dans la zone Z (-1 gauche, 1 droite) }
Procedure ZoneEntry(Z : LongInt);
Var A, P, Bl : LongInt;
Begin
  If (OffsideOn = 0) Or InSO Or (State <> S_PLAY) Then Exit;
  If Side[0] = Z Then A := 0 Else A := 1;
  If LastT <> A Then Exit;
  If Z > 0 Then Bl := BLX1 Else Bl := BLX0;
  For P := A * 6 To A * 6 + 5 Do
  Begin
    If Not Active(P) Or IsGoalie(P) Or (P = Own) Or (P = LastP) Then Continue;
    If Z * (Px[P] - Bl) > 512 + 400 Then
    Begin
      Offside(P, Z);
      Exit;
    End;
  End;
End;

Procedure ZoneUpdate;
Var Nz : LongInt;
Begin
  Nz := PuckZone;
  If Bx > BLX1 + 512 Then Nz := 1
  Else If Bx < BLX0 - 512 Then Nz := -1
  Else If (Bx < BLX1 - 512) And (Bx > BLX0 + 512) Then Nz := 0;
  If Nz <> PuckZone Then
  Begin
    PuckZone := Nz;
    If Nz <> 0 Then ZoneEntry(Nz);
  End;
End;

{ degagement refuse : la rondelle franchit la ligne de but adverse sans etre touchee }
Procedure CheckIcing(Ox : LongInt);
Var T, Gl, Fx, Fy : LongInt;
Begin
  If (IceT < 0) Or (IcingOn = 0) Or InSO Or (State <> S_PLAY) Or (Own >= 0) Then Exit;
  T := IceT; Gl := GLOpp(T);
  If (Side[T] * (Ox - Gl) < 0) And (Side[T] * (Bx - Gl) >= 0) And (Abs(By - CYf) > GHW) Then
  Begin
    IceT := -1;
    { une equipe en desavantage numerique peut degager }
    If Skaters(T) < Skaters(1 - T) Then Exit;
    Inc(TIce);
    NoChange[T] := 1;
    EndDot(T, By, Fx, Fy);
    If NetHk = 0 Then OfArm[3] := 40;
    Whistle(Fx, Fy, 80, 'D'#144'GAGEMENT REFUS'#144, TeamTag(T) + ' : mise au jeu dans sa zone', C_WHITE);
  End;
End;

{ une passe ou un tir est-il dangereux ? hauteur et sortie de la patinoire }
Procedure OutOfRink;
Var Fx, Fy, T : LongInt;
Begin
  Inc(TOut);
  NearDot(Bx, By, Fx, Fy);
  T := LastT;
  Bz := 0; Bvx := 0; Bvy := 0; Bvz := 0;
  { lancee directement hors de la patinoire de sa zone defensive : retarder le match }
  If (PenOn <> 0) And (RelZone = 0) And (LastP = RelP) And (LastP >= 0) And (Not IsGoalie(LastP)) And
     (Rnd(100) < 70) Then
  Begin
    DelT := T; DelG := Ros[LastP]; DelSlot := SlotOf(LastP); DelKind := PK_DELAY;
  End;
  Bx := Fx; By := Fy;
  Whistle(Fx, Fy, 80, 'HORS DE LA PATINOIRE', 'la rondelle est sortie', C_WHITE);
End;

Procedure PuckStep;
Var N, K, Ox, Oy, Hit, Sx, Sy, Sz, Sp : LongInt;
Begin
  PrevBx := Bx; PrevBy := By;
  If Own >= 0 Then
  Begin
    ZoneUpdate;
    Exit;
  End;
  GoalT := -1;
  Sp := MaxL(Abs(Bvx), Abs(Bvy));
  N := Sp Div 400 + 1;
  If N > 16 Then N := 16;
  Sx := Bvx Div N; Sy := Bvy Div N; Sz := Bvz Div N;
  Hit := 0;
  For K := 1 To N Do
  Begin
    Ox := Bx; Oy := By;
    Bx := Bx + Sx; By := By + Sy; Bz := Bz + Sz;
    If K = N Then
    Begin
      Bx := Bx + Bvx - Sx * N; By := By + Bvy - Sy * N;
    End;
    Nets(Ox, Oy);
    If GoalT >= 0 Then Break;
    CheckIcing(Ox);
    If State <> S_PLAY Then Exit;
    Boards(Hit);
    If (Hit > 0) And (Bz > BoardH) Then
    Begin
      { baie vitree ; au-dessus (ou au-dessus des bancs, sans baie vitree) : hors de la patinoire }
      If (Bz > GlassH) Or ((By < Y0 + FT) And (Abs(Bx - CXf) < 152 * F) And (Abs(Bx - CXf) > 28 * F)) Then
      Begin
        OutOfRink;
        Exit;
      End;
      PlaySnd(SN_GLASS);
      Bvz := -Abs(Bvz) Div 2;
    End;
    Sx := Bvx Div N; Sy := Bvy Div N;
  End;
  If GoalT >= 0 Then
  Begin
    If InSO Then Exit;
    GoalScored(GoalT);
    Exit;
  End;
  If (Hit > 900) Then PlaySnd(SN_BOARD);
  If Hit > 0 Then
  Begin
    If ShotKind = K_SHOT Then ShotKind := K_DUMP;
  End;
  { hauteur : gravite, rebond sur la glace }
  If (Bz > 0) Or (Bvz > 0) Then
  Begin
    Bvz := Bvz - 52;
    If Bz <= 0 Then
    Begin
      Bz := 0;
      If Bvz < -300 Then Bvz := -Bvz * 3 Div 10 Else Bvz := 0;
      Bvx := Bvx * 92 Div 100; Bvy := Bvy * 92 Div 100;
    End;
  End;
  { glisse sur la glace }
  Bvx := Bvx * 252 Div 256; Bvy := Bvy * 252 Div 256;
  If (Abs(Bvx) < 30) And (Abs(Bvy) < 30) Then
  Begin
    Bvx := 0; Bvy := 0;
  End;
  If NoCatchT > 0 Then Dec(NoCatchT);
  Inc(LooseT);
  ZoneUpdate;
End;

{ ==================================================================== }
{ Gardiens : arrets                                                     }
{ ==================================================================== }

Var
  RecvP, RecvTick : LongInt;

{ vrai si le gardien G arrete le tir }
Function SaveShot(G : LongInt) : Boolean;
Var T, Pr, D, Sp, Q, K, Ix, Iy, Ex, Ey : LongInt;
Begin
  T := TeamOf(G);
  Sp := Dist(Bvx, Bvy);
  Pr := 905 + (PSave(Ros[G]) - 80) * 4;
  If (ShotP >= 0) And (ShotP < NP) Then Pr := Pr - (OffR(ShotP) - 80) * 3;
  D := ShotDist Div FT;
  Pr := Pr + (D - 25) * 3;
  { angle ferme }
  If Abs(ShotY0 - CYf) > ShotDist * 7 Div 10 Then Pr := Pr + 40;
  Pr := Pr - (Sp - 3400) Div 30;
  { tir sur reception (passe recue moins d'une demi-seconde avant) }
  If (Tick - RecvTick < 14) And (RecvP = ShotP) Then Pr := Pr - 55;
  { rebond }
  If Tick - RebT < 30 Then Pr := Pr - 110;
  { deviation devant le filet }
  If ShotKind = K_DEFL Then Pr := Pr - 90;
  { ecran : un attaquant entre le tireur et le gardien, pres du filet }
  For K := (1 - T) * 6 To (1 - T) * 6 + 5 Do
    If Active(K) And (K <> ShotP) And (Dist(Px[K] - Px[G], Py[K] - Py[G]) < 5 * FT) Then
    Begin
      Pr := Pr - 35;
      Break;
    End;
  { gardien hors de position }
  Ix := GLOwn(T) + Side[T] * 2 * FT; Iy := CYf + (ShotY0 - CYf) Div 6;
  Ex := Dist(Px[G] - Ix, Py[G] - Iy) Div FT;
  If Ex > 3 Then Pr := Pr - (Ex - 3) * 30;
  If Act[G] = A_FALL Then Pr := Pr - 300;
  { tirs de barrage }
  If InSO Then
  Begin
    Pr := Pr - 230;
    If SODeke <> 0 Then Pr := Pr - 140;
  End;
  { niveau de difficulte }
  If HumanTeam(1 - T) And Not HumanTeam(T) Then
    Case Level Of
      0 : Pr := Pr - 60;
      2 : Pr := Pr + 25;
    End;
  If HumanTeam(T) And Not HumanTeam(1 - T) Then
    Case Level Of
      0 : Pr := Pr + 40;
      2 : Pr := Pr - 25;
    End;
  Pr := Clamp(Pr, 420, 975);
  Q := Rnd(1000);
  SaveShot := Q < Pr;
End;

Procedure Freeze(G : LongInt);
Var T, Fx, Fy : LongInt;
Begin
  T := TeamOf(G);
  Inc(TFreeze);
  EndDot(T, Py[G] + Rnd(3) - 1, Fx, Fy);
  GKHold[T] := 0;
  Whistle(Fx, Fy, 60, '', '', C_WHITE);
  Banner := ''; BannerT := 0;
  Msg := 'Le gardien ' + PlTag(Ros[G]) + ' immobilise la rondelle : mise au jeu.';
End;

{ le gardien G arrete un tir : il bloque (capte) ou donne un rebond }
Procedure GoalieSave(G : LongInt);
Var T, Sp, Q : LongInt;
Begin
  T := TeamOf(G);
  Sp := Dist(Bvx, Bvy);
  Inc(Saves[T]); Inc(Shots[1 - T]);
  If (ShotP >= 0) And (ShotP < NP) Then Inc(MS[Ros[ShotP]]);
  Act[G] := A_SAVE; ActT[G] := 12;
  PlaySnd(SN_SAVE);
  Q := Rnd(100);
  If (Q < 38) Or ((Bz > 1200) And (Q < 60)) Or InSO Then
  Begin
    { la mitaine : il garde la rondelle }
    Own := G; GKHold[T] := 12 + Rnd(16);
    Bvx := 0; Bvy := 0; Bvz := 0; Bz := 0;
    If TouchPuck(G) Then;
    Msg := 'Arr'#136't de la mitaine : ' + PlTag(Ros[G]) + '.';
  End
  Else
  Begin
    { rebond (jambieres) ou deviation vers le coin (biscuit) }
    Brush(G);
    Q := Rnd(100);
    If Q < 55 Then
    Begin
      Bvx := -Bvx * (15 + Rnd(20)) Div 100; Bvy := Bvy Div 3 + Rnd(1600) - 800;
      Inc(TReb);
      Msg := 'Arr'#136't de la jambi'#138're : rebond !';
    End
    Else
    Begin
      Bvx := -Bvx Div 6; Bvy := Sgn(By - CYf + 1) * (900 + Rnd(800));
      Msg := 'Arr'#136't du biscuit, vers le coin.';
    End;
    Bvz := Rnd(200);
    RebT := Tick;
    NoCatchP := G; NoCatchT := 8;
    TH[1 - T, 0] := TH[1 - T, 0];
    ShotKind := K_DUMP;
  End;
  { la foule : occasion manquee }
  If (Sp > 3000) And (Rnd(3) = 0) Then PlaySnd(SN_OOH);
  PanelDirty := 1;
End;

{ distance (et position relative 0..1000 le long du trajet) du point (X, Y) au trajet de la rondelle }
Function SegDist(X, Y : LongInt; Var Tp : LongInt) : LongInt;
Var Ax, Ay, Dx, Dy, L2, Q, Cx, Cy : LongInt;
Begin
  Ax := PrevBx; Ay := PrevBy;
  Dx := (Bx - Ax) Div 16; Dy := (By - Ay) Div 16;
  L2 := Dx * Dx + Dy * Dy;
  If L2 < 4 Then
  Begin
    Tp := 1000;
    SegDist := Dist(X - Bx, Y - By);
    Exit;
  End;
  Q := ((X - Ax) Div 16 * Dx + (Y - Ay) Div 16 * Dy);
  If Q < 0 Then Q := 0;
  If Q > L2 Then Q := L2;
  Tp := Q * 10 Div (L2 Div 100 + 1);
  Cx := Ax + Dx * 16 * (Q Div 16) Div (L2 Div 16 + 1);
  Cy := Ay + Dy * 16 * (Q Div 16) Div (L2 Div 16 + 1);
  SegDist := Dist(X - Cx, Y - Cy);
End;

{ qui touche la rondelle libre ? }
Procedure Captures;
Var P, T, D, Best, BestT, Tp, Reach, Sp, Hz, HeadN : LongInt; Gk : Boolean;
Begin
  If (Own >= 0) Or (State <> S_PLAY) Then Exit;
  Best := -1; BestT := 100000;
  Sp := Dist(Bvx, Bvy);
  For P := 0 To NP - 1 Do
  Begin
    If Not Active(P) Or (Act[P] = A_FALL) Then Continue;
    If (P = NoCatchP) And (NoCatchT > 0) Then Continue;
    If NoTouch[P] > 0 Then Continue;
    Gk := IsGoalie(P);
    If Gk Then
    Begin
      Reach := 2300;
      If Act[P] = A_SAVE Then Reach := 3200;
      If Bz > 6 * FT Then Continue;
    End
    Else
    Begin
      Reach := 2000;
      If Bz > 5 * FT Then Continue;
    End;
    D := SegDist(Px[P], Py[P], Tp);
    If (D < Reach) And (Tp < BestT) Then
    Begin
      Best := P; BestT := Tp;
    End;
  End;
  If Best < 0 Then Exit;
  P := Best; T := TeamOf(P);
  Gk := IsGoalie(P);
  { tir vers le filet : le gardien }
  If Gk And (ShotKind In [K_SHOT, K_DEFL]) And (ShotT <> T) And (Sp > 1200) Then
  Begin
    If ShotOn = 0 Then
    Begin
      NoTouch[P] := 6;
      Exit;
    End;
    If SaveShot(P) Then GoalieSave(P)
    Else
    Begin
      NoTouch[P] := 12;
      If InSO Then SODeke := 2;
    End;
    Exit;
  End;
  { tir bloque par un defenseur }
  If (Not Gk) And (ShotKind = K_SHOT) And (ShotT <> T) And (Sp > 1800) Then
  Begin
    If Rnd(100) < 50 Then
    Begin
      Brush(P);
      Bvx := -Bvx Div 5 + Rnd(800) - 400; Bvy := Bvy Div 5 + Rnd(800) - 400; Bvz := Rnd(150);
      ShotKind := K_DUMP; NoCatchP := P; NoCatchT := 6;
      Inc(Blocks[T]);
      Msg := 'Tir bloqu'#130' par ' + PlTag(Ros[P]) + '.';
      PlaySnd(SN_STICK);
      PanelDirty := 1;
    End
    Else NoTouch[P] := 8;
    Exit;
  End;
  { deviation d'un coequipier devant le filet }
  If (Not Gk) And (ShotKind = K_SHOT) And (ShotT = T) And (P <> ShotP) Then
  Begin
    If (Dist(Px[P] - GLOpp(T), Py[P] - CYf) < 14 * FT) And (Rnd(100) < 22) Then
    Begin
      If TouchPuck(P) Then;
      HeadN := CYf + Rnd(GHW * 2 - 600) - GHW + 300;
      D := Dist(GLOpp(T) - Bx, HeadN - By);
      If D < FT Then D := FT;
      Bvx := (GLOpp(T) - Bx) Div 4 * (Sp * 8 Div 10) Div (D Div 4);
      Bvy := (HeadN - By) Div 4 * (Sp * 8 Div 10) Div (D Div 4);
      ShotKind := K_DEFL; ShotP := P; ShotOn := 1; NoCatchP := P; NoCatchT := 6;
      Msg := 'D'#130'viation de ' + PlTag(Ros[P]) + ' !';
      PlaySnd(SN_STICK);
      Exit;
    End;
    NoTouch[P] := 8;
    Exit;
  End;
  { rondelle trop rapide : elle saute la palette }
  If (Not Gk) And (Sp > 2600) And (Rnd(100) < 35) Then
  Begin
    NoTouch[P] := 6;
    Exit;
  End;
  { interception d'une passe par l'adversaire : une chance par joueur }
  If (Not Gk) And (Sp > 900) And (ShotKind = K_PASS) And (T <> LastT) Then
  Begin
    Hz := 40 + (DefR(P) - 80) - (Sp - 900) Div 50;
    If Not HumanTeam(T) Then Hz := Hz + (Level - 1) * 8;
    If Rnd(100) >= Clamp(Hz, 10, 75) Then
    Begin
      NoTouch[P] := 10;
      Exit;
    End;
  End;
  { le gardien prend une rondelle lente pres de son filet }
  If Gk Then
  Begin
    If Not TouchPuck(P) Then Exit;
    Own := P;
    Bvx := 0; Bvy := 0; Bvz := 0; Bz := 0;
    GKHold[T] := 14 + Rnd(10);
    PanelDirty := 1;
    Exit;
  End;
  If (ShotKind = K_PASS) And (P = PassTarget) And (T = LastT) Then
  Begin
    Inc(TPassOk);
    RecvP := P; RecvTick := Tick;
  End;
  If Not TouchPuck(P) Then Exit;
  Own := P; Bz := 0; Bvz := 0;
  DecT[P] := 2 + Rnd(4);
  PlaySnd(SN_STICK);
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Passes, tirs, degagements                                             }
{ ==================================================================== }

{ meilleur coequipier pour une passe (Aim : direction voulue ou -1) }
Function BestMate(P, Aim : LongInt) : LongInt;
Var T, Q, O, K, Dq, Sc, Best, BestS, Op, Fq, Fp, Mx, My, Dm, Lane, Al : LongInt;
Begin
  T := TeamOf(P);
  Best := -1; BestS := -1000000;
  Fp := FxOf(T, Px[P]);
  For Q := T * 6 To T * 6 + 5 Do
  Begin
    If (Q = P) Or Not Active(Q) Or (Act[Q] = A_FALL) Then Continue;
    If IsGoalie(Q) Then Continue;
    Dq := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
    If (Dq < 6 * FT) Or (Dq > 90 * FT) Then Continue;
    Fq := FxOf(T, Px[Q]);
    { le receveur ne doit pas etre hors-jeu : la rondelle hors de la zone, lui dedans }
    If (ZoneFor(T) <> 2) And (Fq > FxBlueOpp + 5) Then Continue;
    { liberte : adversaire le plus proche du receveur }
    Op := 100000000;
    For O := (1 - T) * 6 To (1 - T) * 6 + 5 Do
      If Active(O) Then Op := MinL(Op, Dist(Px[O] - Px[Q], Py[O] - Py[Q]));
    { couloir de passe : adversaire pres du trajet }
    Lane := 0;
    For K := 1 To 3 Do
    Begin
      Mx := Px[P] + (Px[Q] - Px[P]) * K Div 4; My := Py[P] + (Py[Q] - Py[P]) * K Div 4;
      For O := (1 - T) * 6 To (1 - T) * 6 + 5 Do
        If Active(O) Then
        Begin
          Dm := Dist(Px[O] - Mx, Py[O] - My);
          If Dm < 3 * FT Then Lane := Lane + 1;
        End;
    End;
    Sc := (Fq - Fp) * 2 + MinL(Op, 20 * FT) Div 64 - Lane * 260 - Dq Div 300;
    { dans la zone offensive : l'enclave vaut cher }
    If (Fq > 820) And (Abs(FyOf(T, Py[Q])) < 350) Then Sc := Sc + 120;
    If Aim >= 0 Then
    Begin
      Al := (DXv[Aim] * (Px[Q] - Px[P]) Div 16 + DYv[Aim] * (Py[Q] - Py[P]) Div 16) Div (Dq Div 16 + 1);
      If Al < 300 Then Continue;
      Sc := Sc + Al;
    End;
    If Sc > BestS Then
    Begin
      BestS := Sc; Best := Q;
    End;
  End;
  BestMate := Best;
End;

Procedure PassTo(P, Q : LongInt);
Var D, Sp, Tx, Ty, Lead, Er : LongInt;
Begin
  D := Dist(Px[Q] - Bx, Py[Q] - By);
  Sp := Clamp(1300 + D Div 20, 1500, 2700);
  Lead := D Div Sp;
  Tx := Px[Q] + Vx[Q] * Lead; Ty := Py[Q] + Vy[Q] * Lead;
  Er := (100 - OffR(P)) * 12 + D Div 60;
  Tx := Tx + Rnd(Er * 2 + 1) - Er; Ty := Ty + Rnd(Er * 2 + 1) - Er;
  Release(P, Tx, Ty, Sp, K_PASS, 0);
  PassTarget := Q;
  Inc(TPass);
  PlaySnd(SN_PASS);
End;

{ tir de P : Power 50..100, Slap : tir frappe, SideAim -1 gauche, 1 droite, 0 au choix }
Procedure Shoot(P, Power, Slap, SideAim : LongInt);
Var T, G, Gx, Ty, Sp, Mx, Er, H, Tt, Lift, Off, Gk : LongInt;
Begin
  T := TeamOf(P); Gx := GLOpp(T);
  ShotDist := Dist(Gx - Bx, CYf - By);
  ShotY0 := By;
  { coin vise : le cote que le gardien couvre mal }
  Gk := (1 - T) * 6;
  If SideAim = 0 Then
  Begin
    If Active(Gk) And IsGoalie(Gk) Then
    Begin
      If Py[Gk] > CYf Then SideAim := -1 Else SideAim := 1;
      If Rnd(100) < 35 Then SideAim := -SideAim;
    End
    Else If Rnd(2) = 0 Then SideAim := -1 Else SideAim := 1;
  End;
  Off := OffR(P);
  Ty := CYf + SideAim * (GHW - 650 - Rnd(700));
  If (Not Active(Gk)) Or Not IsGoalie(Gk) Then Ty := CYf + Rnd(GHW) - GHW Div 2;
  { precision : distance, adresse, puissance }
  Mx := 600 + ShotDist Div 22 + (99 - Off) * 40;
  If Slap <> 0 Then Mx := Mx + 700;
  If Power > 85 Then Mx := Mx + (Power - 85) * 30;
  Er := (Rnd(Mx * 2 + 1) - Mx + Rnd(Mx * 2 + 1) - Mx) Div 2;
  Ty := Ty + Er;
  If Slap <> 0 Then Sp := 4000 + Power * 9 Else Sp := 2500 + Power * 11;
  Sp := Sp + (Off - 80) * 10;
  { hauteur au filet : de la glace a 4 pieds ; parfois par-dessus }
  H := Rnd(3 * FT);
  If Rnd(100) < 6 + (Power - 70) Div 4 Then H := BarH + 400;
  Tt := MaxL(ShotDist Div MaxL(Sp, 1), 1);
  Lift := H Div Tt + 52 * Tt Div 2;
  ShotOn := Ord((Abs(Ty - CYf) < GHW - 150) And (H < BarH));
  If ShotOn = 0 Then
  Begin
    Inc(ShotAtt[T]);
  End
  Else Inc(ShotAtt[T]);
  Release(P, Gx + Side[T] * 2 * FT, Ty + (Ty - By) Div 20, Sp, K_SHOT, Lift);
  ShotT := T; ShotP := P; ShotTick := Tick;
  If Slap <> 0 Then PlaySnd(SN_SLAP) Else PlaySnd(SN_SHOT);
End;

{ dans le fond de la zone (Fx, Fy dans le repere de l'equipe) }
Procedure Dump(P, Fx, Fy, Sp : LongInt);
Var T : LongInt;
Begin
  T := TeamOf(P);
  Release(P, WX(T, Fx), WY(T, Fy), Sp, K_DUMP, 0);
  PlaySnd(SN_SHOT);
End;

{ ==================================================================== }
{ Mises en echec, harponnages, fautes                                    }
{ ==================================================================== }

Function RandomFoul : LongInt;
Var R : LongInt;
Begin
  R := Rnd(100);
  If R < 28 Then RandomFoul := PK_HOOK
  Else If R < 50 Then RandomFoul := PK_TRIP
  Else If R < 68 Then RandomFoul := PK_SLASH
  Else If R < 84 Then RandomFoul := PK_HOLD
  Else If R < 97 Then RandomFoul := PK_HIGH
  Else RandomFoul := PK_SPEAR;
End;

{ harponnage (coup de baton sur la rondelle) de P contre le porteur Q }
Procedure PokeTry(P, Bonus : LongInt);
Var Q, Pr : LongInt;
Begin
  Q := Own;
  If (Q < 0) Or (TeamOf(Q) = TeamOf(P)) Or IsGoalie(Q) Then Exit;
  PokeCD[P] := 16 + Rnd(10);
  Inc(TPoke);
  Pr := 20 + (DefR(P) - OffR(Q)) Div 2 + Bonus;
  If Not HumanTeam(TeamOf(P)) Then Pr := Pr + (Level - 1) * 5;
  If HumanTeam(TeamOf(Q)) And (Q = CtlOf(TeamOf(Q))) Then Pr := Pr - 5;
  If Rnd(100) >= Clamp(Pr, 5, 70) Then Exit;
  If Rnd(100) < 7 Then
  Begin
    Foul(P, Q, RandomFoul);
    Exit;
  End;
  Own := -1;
  If Rnd(2) = 0 Then
  Begin
    If TouchPuck(P) Then Own := P;
  End
  Else
  Begin
    Bvx := Vx[Q] Div 2 + Rnd(1200) - 600; Bvy := Vy[Q] Div 2 + Rnd(1200) - 600;
    Brush(P);
    ShotKind := K_DUMP;
    NoCatchP := Q; NoCatchT := 10;
  End;
  PlaySnd(SN_STICK);
  If HumanTeam(TeamOf(P)) And (P = CtlOf(TeamOf(P))) Then PadRumble(110, 60, 3, 0);
End;

{ debut d'une mise en echec de P vers Q }
Procedure StartCheck(P, Q : LongInt);
Var D, Ux, Uy : LongInt;
Begin
  If (Q < 0) Or (Act[P] <> A_NONE) Or (ChkCD[P] > 0) Then Exit;
  D := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
  If D < 1 Then D := 1;
  Ux := (Px[Q] - Px[P]) Div 4 * 1000 Div (D Div 4 + 1); Uy := (Py[Q] - Py[P]) Div 4 * 1000 Div (D Div 4 + 1);
  Vx[P] := Vx[P] + Ux * 420 Div 1000; Vy[P] := Vy[P] + Uy * 420 Div 1000;
  Act[P] := A_CHECK; ActT[P] := 10; ChkCD[P] := 55;
  Dir[P] := DirOf(Ux, Uy);
End;

Procedure Challenges;
Var P, Q, T, D, Pr, Rv, Kind, Bk, Dt, Ag : LongInt;
Begin
  For P := 0 To NP - 1 Do
  Begin
    If ChkCD[P] > 0 Then Dec(ChkCD[P]);
    If PokeCD[P] > 0 Then Dec(PokeCD[P]);
    If NoTouch[P] > 0 Then Dec(NoTouch[P]);
  End;
  { mises en echec en cours : contact avec un adversaire }
  For P := 0 To NP - 1 Do
  Begin
    If (Act[P] <> A_CHECK) Or Not Active(P) Then Continue;
    T := TeamOf(P);
    For Q := (1 - T) * 6 To (1 - T) * 6 + 5 Do
    Begin
      If Not Active(Q) Or IsGoalie(Q) Or (Act[Q] = A_FALL) Then Continue;
      D := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
      If D > 2 * FT Then Continue;
      Act[P] := A_NONE; ActT[P] := 0;
      Inc(TChk);
      Rv := Dist(Vx[P] - Vx[Q], Vy[P] - Vy[Q]);
      Pr := 50 + (DefR(P) - DefR(Q)) Div 2 + Rv Div 45;
      If Q = Own Then Pr := Pr + 8;
      If HumanTeam(1 - T) And (Q = CtlOf(1 - T)) Then Pr := Pr - 8;
      Bk := Ord((Py[Q] < Y0 + 5 * FT) Or (Py[Q] > Y1 - 5 * FT) Or (Px[Q] < X0 + 5 * FT) Or (Px[Q] > X1 - 5 * FT));
      If Rnd(100) < Clamp(Pr, 15, 88) Then
      Begin
        Act[Q] := A_FALL; ActT[Q] := 24 + Rnd(10);
        Vx[Q] := Vx[Q] Div 2 + Vx[P] Div 2; Vy[Q] := Vy[Q] Div 2 + Vy[P] Div 2;
        Vx[P] := Vx[P] Div 3; Vy[P] := Vy[P] Div 3;
        Inc(Hits[T]);
        If Own = Q Then
        Begin
          Own := -1;
          Bvx := Vx[Q] + Rnd(900) - 450; Bvy := Vy[Q] + Rnd(900) - 450;
          NoCatchP := Q; NoCatchT := 10; ShotKind := K_DUMP;
        End;
        If Bk <> 0 Then PlaySnd(SN_CHECK) Else PlaySnd(SN_BOARD);
        If Bk <> 0 Then Msg := 'Solide mise en '#130'chec contre la bande de ' + PlLast(Ros[P]) + ' !'
        Else Msg := 'Mise en '#130'chec de ' + PlLast(Ros[P]) + ' sur ' + PlLast(Ros[Q]) + '.';
        PanelDirty := 1;
        { manette : mise en echec donnee (breve) ou recue (secousse) }
        If HumanTeam(T) And (P = CtlOf(T)) Then PadRumble(170, 110, 5, 0);
        If HumanTeam(1 - T) And (Q = CtlOf(1 - T)) Then PadRumble(240, 160, 9, 0);
        { faute ? obstruction (sans la rondelle), par-derriere, charge, rudesse }
        Kind := -1;
        Dt := (DXv[Dir[Q]] * Vx[P] + DYv[Dir[Q]] * Vy[P]) Div 1000;
        If (Q <> Own) And (LastP <> Q) And (Dist(Bx - Px[Q], By - Py[Q]) > 12 * FT) And (Rnd(100) < 65) Then
          Kind := PK_INTERF
        Else If (Dt > 500) And (Bk <> 0) And (Rnd(100) < 40) Then Kind := PK_BOARD
        Else If (Rv > 1500) And (Rnd(100) < 10) Then Kind := PK_CHARGE
        Else If Rnd(100) < 3 Then Kind := PK_ROUGH;
        If Kind >= 0 Then Foul(P, -1, Kind);
      End
      Else
      Begin
        { rate : le joueur rebondit, parfois il tombe }
        Vx[P] := -Vx[P] Div 3; Vy[P] := -Vy[P] Div 3;
        If Rnd(100) < 18 Then
        Begin
          Act[P] := A_FALL; ActT[P] := 18;
        End;
        PlaySnd(SN_BOARD);
      End;
      Break;
    End;
  End;
  { harponnages et mises en echec de l'ordinateur sur le porteur }
  Q := Own;
  If (Q < 0) Or IsGoalie(Q) Or (State <> S_PLAY) Then Exit;
  T := 1 - TeamOf(Q);
  Case Level Of
    0 : Ag := 5;
    1 : Ag := 9;
  Else
    Ag := 13;
  End;
  If HumanTeam(T) Then Ag := 9;
  For P := T * 6 To T * 6 + 5 Do
  Begin
    If Not Active(P) Or IsGoalie(P) Or (Act[P] <> A_NONE) Or IsHuman(P) Then Continue;
    D := Dist(Bx - Px[P], By - Py[P]);
    If (D < 3 * FT) And (PokeCD[P] = 0) Then
    Begin
      PokeTry(P, 0);
      If Own <> Q Then Exit;
    End;
    D := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
    If (D < 5 * FT) And (D > FT) And (ChkCD[P] = 0) And (Rnd(100) < Ag) And (Not InSO) Then StartCheck(P, Q)
    Else If (D < 5 * FT) And (ChkCD[P] = 0) Then ChkCD[P] := 8;
  End;
End;

{ ==================================================================== }
{ Deplacements                                                          }
{ ==================================================================== }

Var
  WPow : Array[0..NP - 1] Of LongInt;
  CarOx, CarOy, OwnPrev, SOShooter, SOWho : LongInt;
  DShiftT : Array[0..1] Of LongInt;
  SOUsed : Array[0..1, 0..11] Of LongInt;

Procedure MatchDone; Forward;
Procedure InterStart; Forward;
Procedure InterStep; Forward;
Procedure IntroStep; Forward;

{ garde le point (X, Y) dans la patinoire, a M de la bande }
Procedure KeepIn(Var X, Y : LongInt; M : LongInt);
Var Cx, Cy, D, R : LongInt;
Begin
  If X < X0 + M Then X := X0 + M;
  If X > X1 - M Then X := X1 - M;
  If Y < Y0 + M Then Y := Y0 + M;
  If Y > Y1 - M Then Y := Y1 - M;
  Cx := -1; Cy := -1;
  If X < X0 + CornR Then Cx := X0 + CornR Else If X > X1 - CornR Then Cx := X1 - CornR;
  If Y < Y0 + CornR Then Cy := Y0 + CornR Else If Y > Y1 - CornR Then Cy := Y1 - CornR;
  If (Cx >= 0) And (Cy >= 0) Then
  Begin
    D := Dist(X - Cx, Y - Cy); R := CornR - M;
    If (D > R) And (D > 0) Then
    Begin
      X := Cx + (X - Cx) * (R Div 16) Div (D Div 16 + 1);
      Y := Cy + (Y - Cy) * (R Div 16) Div (D Div 16 + 1);
    End;
  End;
End;

{ les filets sont des obstacles }
Procedure NetPush(Var X, Y : LongInt; Gk : Boolean);
Var K, Gx, Dn, Bk, Xa, Xb, Ya, Yb, M, Px_, Py_ : LongInt;
Begin
  M := 900;
  For K := 0 To 1 Do
  Begin
    If K = 0 Then
    Begin
      Gx := GLX0; Dn := -1;
    End
    Else
    Begin
      Gx := GLX1; Dn := 1;
    End;
    Bk := Gx + Dn * NetD;
    If Dn > 0 Then
    Begin
      Xa := Gx - M; Xb := Bk + M;
    End
    Else
    Begin
      Xa := Bk - M; Xb := Gx + M;
    End;
    { le gardien se tient devant sa ligne : seul l'arriere du filet le bloque }
    If Gk Then
    Begin
      If Dn > 0 Then Xa := Gx + 200 Else Xb := Gx - 200;
    End;
    Ya := CYf - GHW - M; Yb := CYf + GHW + M;
    If (X <= Xa) Or (X >= Xb) Or (Y <= Ya) Or (Y >= Yb) Then Continue;
    Px_ := MinL(X - Xa, Xb - X); Py_ := MinL(Y - Ya, Yb - Y);
    If Px_ < Py_ Then
    Begin
      If X - Xa < Xb - X Then X := Xa Else X := Xb;
    End
    Else If Y - Ya < Yb - Y Then Y := Ya Else Y := Yb;
  End;
End;

Procedure Goto_(P, X, Y, S : LongInt);
Begin
  TgX[P] := X; TgY[P] := Y; TgS[P] := S;
End;

{ patineur le plus proche du point (X, Y) dans l'equipe T (sans gardien) }
Function NearestTo(T, X, Y, Excl : LongInt) : LongInt;
Var P, D, Bd, B : LongInt;
Begin
  B := -1; Bd := MaxLongInt;
  For P := T * 6 To T * 6 + 5 Do
  Begin
    If (P = Excl) Or Not Active(P) Or IsGoalie(P) Then Continue;
    D := Dist(Px[P] - X, Py[P] - Y);
    If Act[P] = A_FALL Then D := D + 20 * FT;
    If D < Bd Then
    Begin
      Bd := D; B := P;
    End;
  End;
  NearestTo := B;
End;

Function OppDist(P : LongInt; Var Q : LongInt) : LongInt;
Var O, D, Bd : LongInt;
Begin
  Bd := 100000000; Q := -1;
  For O := (1 - TeamOf(P)) * 6 To (1 - TeamOf(P)) * 6 + 5 Do
  Begin
    If Not Active(O) Or (Act[O] = A_FALL) Then Continue;
    D := Dist(Px[O] - Px[P], Py[O] - Py[P]);
    If D < Bd Then
    Begin
      Bd := D; Q := O;
    End;
  End;
  OppDist := Bd;
End;

Procedure MoveSkaters;
Var P, Q, D, Sp, Dvx, Dvy, M, Ac, Ox, Oy, Mv, K : LongInt;
Begin
  For P := 0 To NP - 1 Do
  Begin
    If OnIce[P] = 0 Then Continue;
    If Act[P] = A_BENCH Then Continue;
    If ActT[P] > 0 Then
    Begin
      Dec(ActT[P]);
      If ActT[P] = 0 Then
      Begin
        If (Act[P] = A_WIND) And (Own = P) And (State = S_PLAY) Then
        Begin
          Act[P] := A_NONE;
          Shoot(P, WPow[P], 1, 0);
          WindT := 0;
        End;
        Act[P] := A_NONE;
      End;
    End;
    If Act[P] = A_FALL Then
    Begin
      Vx[P] := Vx[P] * 90 Div 100; Vy[P] := Vy[P] * 90 Div 100;
    End
    Else If Act[P] <> A_CHECK Then
    Begin
      D := Dist(TgX[P] - Px[P], TgY[P] - Py[P]);
      Sp := Spd[P] * TgS[P] Div 100;
      If Own = P Then Sp := Sp * 95 Div 100;
      If Act[P] = A_WIND Then Sp := Sp Div 3;
      If Sp > D Div 5 Then Sp := D Div 5;
      If D > 0 Then
      Begin
        Dvx := (TgX[P] - Px[P]) Div 4 * Sp Div (D Div 4 + 1);
        Dvy := (TgY[P] - Py[P]) Div 4 * Sp Div (D Div 4 + 1);
      End
      Else
      Begin
        Dvx := 0; Dvy := 0;
      End;
      Dvx := Dvx - Vx[P]; Dvy := Dvy - Vy[P];
      M := Dist(Dvx, Dvy);
      Ac := Spd[P] Div 13;
      If IsGoalie(P) Then Ac := Spd[P] Div 7;
      If TgS[P] = 0 Then Ac := Ac Div 2;
      If (M > Ac) And (M > 0) Then
      Begin
        Dvx := Dvx * Ac Div M; Dvy := Dvy * Ac Div M;
      End;
      Vx[P] := Vx[P] + Dvx; Vy[P] := Vy[P] + Dvy;
    End
    Else
    Begin
      Vx[P] := Vx[P] * 97 Div 100; Vy[P] := Vy[P] * 97 Div 100;
    End;
    Ox := Px[P]; Oy := Py[P];
    Px[P] := Px[P] + Vx[P]; Py[P] := Py[P] + Vy[P];
    KeepIn(Px[P], Py[P], 700);
    NetPush(Px[P], Py[P], IsGoalie(P));
    { contre la bande : la vitesse s'annule dans ce sens }
    If Px[P] - Ox <> Vx[P] Then Vx[P] := (Px[P] - Ox) Div 2;
    If Py[P] - Oy <> Vy[P] Then Vy[P] := (Py[P] - Oy) Div 2;
    Mv := Dist(Vx[P], Vy[P]);
    If Act[P] <> A_FALL Then
    Begin
      If (Mv > 160) And Not IsGoalie(P) Then Dir[P] := DirOf(Vx[P], Vy[P])
      Else If State = S_FACE Then Dir[P] := DirOf(FaceX - Px[P], FaceY - Py[P])
      Else Dir[P] := DirOf(Bx - Px[P], By - Py[P]);
    End;
    Phase[P] := Phase[P] + Mv Div 300;
  End;
  { les joueurs ne se traversent pas }
  For P := 0 To NP - 2 Do
  Begin
    If Not Active(P) Then Continue;
    For Q := P + 1 To NP - 1 Do
    Begin
      If Not Active(Q) Then Continue;
      D := Dist(Px[Q] - Px[P], Py[Q] - Py[P]);
      If (D >= 1700) Or (D = 0) Then Continue;
      K := (1700 - D) Div 2;
      Dvx := (Px[Q] - Px[P]) * K Div D; Dvy := (Py[Q] - Py[P]) * K Div D;
      If Not IsGoalie(P) Then
      Begin
        Px[P] := Px[P] - Dvx; Py[P] := Py[P] - Dvy;
      End;
      If Not IsGoalie(Q) Then
      Begin
        Px[Q] := Px[Q] + Dvx; Py[Q] := Py[Q] + Dvy;
      End;
    End;
  End;
End;

{ la rondelle suit la palette du porteur }
Procedure CarryPuck;
Var P, Tx, Ty, Mv : LongInt;
Begin
  P := Own;
  If P < 0 Then Exit;
  If Not Active(P) Then
  Begin
    Own := -1;
    Exit;
  End;
  If IsGoalie(P) Then
  Begin
    Tx := DXv[Dir[P]] * 900 Div 1000; Ty := DYv[Dir[P]] * 900 Div 1000 + 300;
  End
  Else
  Begin
    Mv := Dist(Vx[P], Vy[P]);
    If Mv > 160 Then
    Begin
      Tx := Vx[P] * 1900 Div Mv; Ty := Vy[P] * 1900 Div Mv;
    End
    Else
    Begin
      Tx := DXv[Dir[P]] * 1900 Div 1000; Ty := DYv[Dir[P]] * 1900 Div 1000;
    End;
    { le joueur promene la rondelle d'un cote a l'autre }
    Tx := Tx + DXv[(Dir[P] + 2) And 7] * ((Phase[P] Div 4) Mod 5 - 2) * 120 Div 1000;
    Ty := Ty + DYv[(Dir[P] + 2) And 7] * ((Phase[P] Div 4) Mod 5 - 2) * 120 Div 1000;
  End;
  CarOx := CarOx + (Tx - CarOx) Div 2; CarOy := CarOy + (Ty - CarOy) Div 2;
  Bx := Px[P] + CarOx; By := Py[P] + CarOy; Bz := 0;
  KeepIn(Bx, By, 250);
  Bvx := Vx[P]; Bvy := Vy[P]; Bvz := 0;
End;

{ ==================================================================== }
{ Officiels                                                             }
{ ==================================================================== }

Procedure OfficialsStep;
Var K, Tx, Ty, Dx, Dy, D, Sp, Dn, Vxx, Vyy : LongInt;
Begin
  If Own >= 0 Then Dn := Side[TeamOf(Own)]
  Else If Bvx > 200 Then Dn := 1
  Else If Bvx < -200 Then Dn := -1
  Else If Bx > CXf Then Dn := 1
  Else Dn := -1;
  For K := 0 To NOF - 1 Do
  Begin
    Case K Of
      0 : Begin Tx := Clamp(Bx + Dn * 34 * FT, X0 + 14 * FT, X1 - 14 * FT); Ty := Y1 - 5 * FT; End;
      1 : Begin Tx := Clamp(Bx - Dn * 30 * FT, X0 + 14 * FT, X1 - 14 * FT); Ty := Y0 + 5 * FT; End;
      2 : Begin
            If Bx > CXf Then Tx := BLX1 + 2 * FT Else Tx := BLX0 - 2 * FT;
            If Abs(Bx - CXf) < 10 * FT Then Tx := CXf + Dn * 27 * FT;
            Ty := Y0 + 3 * FT;
          End;
    Else
      Begin
        If Bx > CXf Then Tx := BLX0 - 2 * FT Else Tx := BLX1 + 2 * FT;
        If Abs(Bx - CXf) < 10 * FT Then Tx := CXf - Dn * 27 * FT;
        Ty := Y1 - 3 * FT;
      End;
    End;
    If (State = S_FACE) Or ((State = S_STOP) And (StopT < 45) And (EndPending = 0)) Then
    Begin
      If K = FaceBy Then
      Begin
        Tx := FaceX + 2 * FT; Ty := FaceY - 2 * FT;
      End
      Else If (FaceBy <> 0) And (K = 0) Then Ty := Y1 - 6 * FT;
    End;
    If State = S_OVER Then
    Begin
      Tx := CXf + (K - 2) * 6 * FT; Ty := Y0 + 3 * FT;
    End;
    Dx := Tx - OfX[K]; Dy := Ty - OfY[K];
    D := Dist(Dx, Dy);
    Sp := MinL(950, D Div 6);
    If D > 0 Then
    Begin
      Vxx := Dx Div 4 * Sp Div (D Div 4 + 1); Vyy := Dy Div 4 * Sp Div (D Div 4 + 1);
    End
    Else
    Begin
      Vxx := 0; Vyy := 0;
    End;
    OfVx[K] := OfVx[K] + Clamp(Vxx - OfVx[K], -70, 70);
    OfVy[K] := OfVy[K] + Clamp(Vyy - OfVy[K], -70, 70);
    OfX[K] := OfX[K] + OfVx[K]; OfY[K] := OfY[K] + OfVy[K];
    KeepIn(OfX[K], OfY[K], 900);
    NetPush(OfX[K], OfY[K], False);
    D := Dist(OfVx[K], OfVy[K]);
    If D > 120 Then OfDir[K] := DirOf(OfVx[K], OfVy[K]) Else OfDir[K] := DirOf(Bx - OfX[K], By - OfY[K]);
    OfPh[K] := OfPh[K] + D Div 300;
    If OfArm[K] >= 1000000 Then
    Begin
      If DelT < 0 Then OfArm[K] := 0;
    End
    Else If OfArm[K] > 0 Then Dec(OfArm[K]);
  End;
End;

{ ==================================================================== }
{ Positions pour la mise au jeu                                         }
{ ==================================================================== }

Procedure LineupPos(P : LongInt; Var X, Y : LongInt);
Var T, S, Sd, Fx, Fd : LongInt;
Begin
  T := TeamOf(P); S := SlotOf(P); Sd := Side[T];
  Fd := FxOf(T, FaceX);
  Case S Of
    0 : If IsGoalie(P) Then
        Begin
          X := GLOwn(T) + Sd * 2 * FT; Y := CYf + (FaceY - CYf) Div 10;
        End
        Else
        Begin
          X := FaceX - Sd * 22 * FT; Y := CYf;
        End;
    1, 2 :
        Begin
          Fx := Clamp(Fd - 110, 45, 690);
          If Fd > 700 Then Fx := 690;
          X := WX(T, Fx);
          If S = 1 Then Y := FaceY - Sd * 11 * FT Else Y := FaceY + Sd * 11 * FT;
          If Abs(Y - CYf) > HalfH - 6 * FT Then Y := CYf + Sgn(Y - CYf) * (HalfH - 6 * FT);
        End;
    3 : Begin
          X := FaceX - Sd * 1300; Y := FaceY;
        End;
    4 : Begin
          X := FaceX - Sd * 3 * FT; Y := FaceY - Sd * 15 * FT;
        End;
  Else
    Begin
      X := FaceX - Sd * 3 * FT; Y := FaceY + Sd * 15 * FT;
    End;
  End;
  { en prolongation a 3 contre 3, le defenseur se place au centre }
  If (Period = 4) And (Playoff = 0) And (S = 1) Then Y := CYf + (FaceY - CYf) Div 3;
  KeepIn(X, Y, 1500);
End;

{ changements de trios (aux arrets de jeu, ou a la volee) }
Procedure LineChange(T : LongInt; Fly : Boolean);
Var S, Ch : LongInt;
Begin
  If InSO Then Exit;
  Ch := 0;
  If ShiftT[T] >= GameTicks(42) Then
  Begin
    FLine[T] := 1 - FLine[T]; ShiftT[T] := 0; Ch := 1;
    For S := 3 To 5 Do AssignSlot(T * 6 + S);
  End;
  If DShiftT[T] >= GameTicks(56) Then
  Begin
    DPair[T] := 1 - DPair[T]; DShiftT[T] := 0; Ch := 1;
    For S := 1 To 2 Do AssignSlot(T * 6 + S);
  End;
  If (Ch <> 0) And Not Fly And (TestMode = 0) And HumanTeam(T) Then
    Msg := Msg + ' Changement de trio pour ' + TeamTag(T) + '.';
End;

Procedure PrepareFace;
Var T, P, X, Y : LongInt;
Begin
  For T := 0 To 1 Do
  Begin
    If NoChange[T] = 0 Then LineChange(T, False);
    NoChange[T] := 0;
    { gardien remis devant le filet (penalite differee, ou mise au jeu dans sa zone) }
    If Pulled[T] = 2 Then Pulled[T] := 0;
    If (Pulled[T] = 1) And (FxOf(T, FaceX) < FxBlueOwn) Then Pulled[T] := 0;
    AssignLines(T);
  End;
  UpdateOnIce;
  For P := 0 To NP - 1 Do
  Begin
    If OnIce[P] = 0 Then Continue;
    LineupPos(P, X, Y);
    Px[P] := X; Py[P] := Y; Vx[P] := 0; Vy[P] := 0; TgX[P] := X; TgY[P] := Y; TgS[P] := 0;
    If Act[P] <> A_BENCH Then Act[P] := A_NONE;
    ActT[P] := 0;
  End;
  Own := -1; Bx := FaceX; By := FaceY; Bz := 3 * FT; Bvx := 0; Bvy := 0; Bvz := 0;
  IceT := -1; ShotKind := K_DUMP; ShotOn := 0; NoCatchT := 0; LooseT := 0; ScrumT := 0;
  For T := 0 To 1 Do
  Begin
    TH[T, 0] := -1; TH[T, 1] := -1; TH[T, 2] := -1;
    GKHold[T] := 0;
  End;
  If Bx > BLX1 + 512 Then PuckZone := 1 Else If Bx < BLX0 - 512 Then PuckZone := -1 Else PuckZone := 0;
  FaceT := 0; FaceDrop := 22 + Rnd(16); FaceKey := 0;
  If (FaceX = CXf) And (FaceY = CYf) Then FaceBy := 0
  Else If FaceY < CYf Then FaceBy := 2
  Else FaceBy := 3;
  OfX[FaceBy] := FaceX + 2 * FT; OfY[FaceBy] := FaceY - 2 * FT;
  Celebrate := -1;
  State := S_FACE;
  If (AutoAll = 0) And (Human >= 0) Then
  Begin
    Ctl := Human * 6 + 3;
    If Not Active(Ctl) Then Ctl := NearestTo(Human, FaceX, FaceY, -1);
  End;
  If NetHk = 1 Then
  Begin
    CtxCtl[1 - Human] := (1 - Human) * 6 + 3;
    If Not Active(CtxCtl[1 - Human]) Then CtxCtl[1 - Human] := NearestTo(1 - Human, FaceX, FaceY, -1);
  End;
  PanelDirty := 1;
End;

{ centre de l'equipe T pour la mise au jeu }
Function FaceMan(T : LongInt) : LongInt;
Begin
  If Active(T * 6 + 3) Then FaceMan := T * 6 + 3 Else FaceMan := NearestTo(T, FaceX, FaceY, -1);
End;

Procedure FaceStep;
Var C0, C1, Pr, W, Cw, T, Tx, Ty, Q, K : LongInt;
Begin
  Inc(FaceT);
  If FaceT < FaceDrop Then
  Begin
    Bx := FaceX; By := FaceY; Bz := 3 * FT;
    Exit;
  End;
  { la rondelle tombe }
  Bz := 0;
  C0 := FaceMan(0); C1 := FaceMan(1);
  Pr := 50;
  If (C0 >= 0) And (C1 >= 0) Then Pr := 50 + ((OffR(C0) + DefR(C0)) - (OffR(C1) + DefR(C1))) Div 3;
  For T := 0 To 1 Do
  Begin
    If HumanTeam(T) Then
    Begin
      If T = Human Then K := FaceKey Else K := FaceKeyO;
      If (K > 0) And (K >= FaceDrop - 3) And (K <= FaceDrop + 6) Then
      Begin
        If T = 0 Then Pr := Pr + 30 Else Pr := Pr - 30;
      End
      Else If (K > 0) And (K < FaceDrop - 3) Then
      Begin
        { trop tot : le centre est chasse du cercle }
        If T = 0 Then Pr := Pr - 25 Else Pr := Pr + 25;
      End;
    End
    Else If HumanTeam(1 - T) Then
    Begin
      If T = 0 Then Pr := Pr + (Level - 1) * 8 Else Pr := Pr - (Level - 1) * 8;
    End;
  End;
  If Rnd(100) < Clamp(Pr, 10, 90) Then W := 0 Else W := 1;
  If W = 0 Then Cw := C0 Else Cw := C1;
  If Cw < 0 Then
  Begin
    If C0 >= 0 Then Cw := C0 Else Cw := C1;
    If Cw < 0 Then Exit;
    W := TeamOf(Cw);
  End;
  Inc(FOW[W]); Inc(TFace);
  State := S_PLAY;
  FaceKeyO := 0; FaceKey := 0;
  { la rondelle est ramenee vers un defenseur }
  Q := W * 6 + 1 + Rnd(2);
  If Not Active(Q) Then Q := NearestTo(W, FaceX - Side[W] * 15 * FT, FaceY, Cw);
  If (Q >= 0) And Active(Q) Then
  Begin
    Tx := Px[Q]; Ty := Py[Q];
  End
  Else
  Begin
    Tx := FaceX - Side[W] * 10 * FT; Ty := FaceY;
  End;
  Bx := FaceX; By := FaceY;
  If TouchPuck(Cw) Then;
  Release(Cw, Tx, Ty, 1300, K_DRAW, 0);
  IceT := -1;
  PlaySnd(SN_STICK);
  OwnPrev := -2;
End;

{ ==================================================================== }
{ Intelligence artificielle                                             }
{ ==================================================================== }

{ adversaire couvert par la place S (marquage individuel) }
Function MarkOf(T, S : LongInt) : LongInt;
Var O : LongInt;
Begin
  Case S Of
    1 : O := 5;
    2 : O := 4;
    3 : O := 3;
    4 : O := 2;
    5 : O := 1;
  Else
    O := 3;
  End;
  MarkOf := (1 - T) * 6 + O;
End;

{ position dans la formation offensive (repere de l'equipe) }
Procedure AttackPos(P : LongInt; Var Fx, Fy : LongInt);
Var T, S, Fb, Yb, Sg : LongInt;
Begin
  T := TeamOf(P); S := SlotOf(P);
  Fb := FxOf(T, Bx); Yb := FyOf(T, By);
  If Yb >= 0 Then Sg := 1 Else Sg := -1;
  If ZoneFor(T) = 2 Then
  Begin
    Case S Of
      0 : Begin Fx := 840; Fy := -Sg * 120; End;
      1 : Begin Fx := 680; Fy := -560 + Yb Div 5; End;
      2 : Begin Fx := 680; Fy := 560 + Yb Div 5; End;
      3 : Begin Fx := 815; Fy := -Yb Div 4; End;
    Else
      Begin
        { l'ailier du cote de la rondelle appuie le porteur, l'autre va devant le filet }
        If ((S = 4) And (Sg < 0)) Or ((S = 5) And (Sg > 0)) Then
        Begin
          Fx := Clamp(Fb - 90, 700, 950); Fy := Yb * 6 Div 10;
        End
        Else
        Begin
          Fx := 930; Fy := -Sg * 170;
        End;
      End;
    End;
    { un peu de mouvement }
    Fx := Fx + ((Tick Div 30 + P * 7) Mod 5 - 2) * 12;
    Fy := Fy + ((Tick Div 40 + P * 3) Mod 5 - 2) * 40;
  End
  Else
  Begin
    Case S Of
      0 : Begin Fx := Fb + 80; Fy := 0; End;
      1 : Begin Fx := Fb - 210; Fy := -430; End;
      2 : Begin Fx := Fb - 210; Fy := 430; End;
      3 : Begin Fx := Fb + 70; Fy := Clamp(Yb Div 2, -300, 300); End;
      4 : Begin Fx := Fb + 150; Fy := -650; End;
    Else
      Begin Fx := Fb + 150; Fy := 650; End;
    End;
    If ZoneFor(T) = 0 Then
    Begin
      { sortie de zone : les ailiers le long des bandes pres de la ligne bleue }
      If S = 4 Then Begin Fx := 330; Fy := -800; End;
      If S = 5 Then Begin Fx := 330; Fy := 800; End;
    End;
    { pas de hors-jeu : on attend que la rondelle entre dans la zone }
    Fx := Clamp(Fx, 40, FxBlueOpp - 14);
    If (S = 1) Or (S = 2) Then Fx := Clamp(Fx, 40, 600);
  End;
End;

{ position defensive : entre son adversaire et son filet }
Procedure DefendPos(P : LongInt; Var X, Y : LongInt);
Var T, S, M, Gx, K, Fx, Fy, Fb : LongInt;
Begin
  T := TeamOf(P); S := SlotOf(P);
  M := MarkOf(T, S);
  Gx := GLOwn(T) + Side[T] * 3 * FT;
  If (S = 0) Or Not Active(M) Then
  Begin
    { personne a couvrir (penalite) : zone }
    Fb := FxOf(T, Bx);
    Case S Of
      1 : Begin Fx := Fb - 160; Fy := -330; End;
      2 : Begin Fx := Fb - 160; Fy := 330; End;
      3 : Begin Fx := Fb - 80; Fy := 0; End;
      4 : Begin Fx := Fb - 40; Fy := -450; End;
    Else
      Begin Fx := Fb - 40; Fy := 450; End;
    End;
    Fx := Clamp(Fx, 60, 600);
    X := WX(T, Fx); Y := WY(T, Fy);
    Exit;
  End;
  If (S = 1) Or (S = 2) Then K := 22 Else K := 12;
  { la rondelle loin dans la zone adverse : les defenseurs restent pres de la ligne rouge }
  X := Px[M] + (Gx - Px[M]) * K Div 100;
  Y := Py[M] + (CYf - Py[M]) * K Div 100;
  If (S = 1) Or (S = 2) Then
  Begin
    Fx := FxOf(T, X);
    If Fx > 560 Then X := WX(T, 560);
  End;
End;

Procedure GoalieAI(G : LongInt);
Var T, Gl, Sd, D, Out, X, Y, Q, Ys : LongInt;
Begin
  T := TeamOf(G); Gl := GLOwn(T); Sd := Side[T];
  If Own = G Then
  Begin
    Goto_(G, Px[G], Py[G], 0);
    Exit;
  End;
  If Sd * (Bx - Gl) < 0 Then
  Begin
    { rondelle derriere la ligne de but : il colle au poteau }
    If By < CYf Then Ys := -1 Else Ys := 1;
    X := Gl + Sd * 700; Y := CYf + Ys * (GHW - 350);
  End
  Else
  Begin
    D := Dist(Bx - Gl, By - CYf);
    Out := Clamp(D Div 9, 1300, 4 * FT);
    If D < 1 Then D := 1;
    X := Gl + (Bx - Gl) Div 16 * (Out Div 16) Div (D Div 256 + 1);
    Y := CYf + (By - CYf) Div 16 * (Out Div 16) Div (D Div 256 + 1);
    If Sd * (X - Gl) < 600 Then X := Gl + Sd * 600;
    Y := Clamp(Y, CYf - GHW - 600, CYf + GHW + 600);
    { rondelle lente pres du filet, aucun adversaire plus pres : il va la chercher }
    If (Own < 0) And (Dist(Bvx, Bvy) < 900) And (Dist(Bx - Gl, By - CYf) < 14 * FT) And (Sd * (Bx - Gl) > 0) Then
    Begin
      Q := NearestTo(1 - T, Bx, By, -1);
      If (Q < 0) Or (Dist(Px[Q] - Bx, Py[Q] - By) > Dist(Px[G] - Bx, Py[G] - By) + 2 * FT) Then
      Begin
        X := Bx; Y := By;
      End;
    End;
  End;
  Goto_(G, X, Y, 100);
End;

{ decisions du porteur (ordinateur) }
Procedure OwnerAI(P : LongInt);
Var T, Fb, Fy, Q, Pd, Dg, Gl, Ch, Pow, Sg, Brk, O, Tx, Ty, Z : LongInt;
Begin
  T := TeamOf(P);
  Fb := FxOf(T, Bx); Fy := FyOf(T, By);
  Gl := GLOpp(T);
  Dg := Dist(Gl - Bx, CYf - By);
  Pd := OppDist(P, Q);
  If Fy >= 0 Then Sg := 1 Else Sg := -1;
  Z := ZoneFor(T);
  { echappee : aucun patineur adverse entre lui et le filet }
  Brk := 1;
  For O := (1 - T) * 6 To (1 - T) * 6 + 5 Do
    If Active(O) And Not IsGoalie(O) And (Side[T] * (Px[O] - Px[P]) > -FT) Then Brk := 0;
  { la ou il patine }
  If Brk <> 0 Then
  Begin
    Tx := WX(T, 935); Ty := WY(T, Sg * 160);
  End
  Else If Z = 2 Then
  Begin
    Tx := WX(T, 880); Ty := WY(T, Sg * 260);
    If (Pd < 6 * FT) And (Q >= 0) Then Ty := Ty + Sgn(Py[P] - Py[Q]) * 6 * FT;
  End
  Else
  Begin
    Tx := WX(T, MinL(Fb + 160, 900));
    Ty := WY(T, Fy);
    If (Q >= 0) And (Pd < 14 * FT) Then Ty := Py[P] + Sgn(Py[P] - Py[Q] + 1) * 10 * FT
    Else Ty := Ty + (CYf - Ty) Div 4;
  End;
  Goto_(P, Tx, Ty, 100);
  If (Brk <> 0) Or (Pd > 18 * FT) Then TgS[P] := 110;
  If DecT[P] > 0 Then
  Begin
    Dec(DecT[P]);
    Exit;
  End;
  DecT[P] := 3 + Rnd(5);
  If Act[P] <> A_NONE Then Exit;
  { tir }
  If (Z = 2) Or (Fb > 680) Then
    If (Dg < 52 * FT) And (Abs(FyOf(T, By)) < 800) And (Side[T] * (Gl - Bx) > 4 * FT) Then
    Begin
      Ch := (55 - Dg Div FT) * 3;
      If Dg < 25 * FT Then Ch := Ch + 25;
      If Pd < 7 * FT Then Ch := Ch + 15;
      If Brk <> 0 Then
      Begin
        If Dg < 17 * FT + Rnd(10) * FT Then Ch := 100 Else Ch := 0;
      End;
      If Rnd(100) < Ch Then
      Begin
        Pow := 70 + Rnd(30);
        If (Dg > 36 * FT) And (Pd > 12 * FT) And (Rnd(100) < 60) Then
        Begin
          Act[P] := A_WIND; ActT[P] := 7; WPow[P] := 80 + Rnd(20);
        End
        Else Shoot(P, Pow, 0, 0);
        Exit;
      End;
    End;
  { passe }
  Q := BestMate(P, -1);
  If Q >= 0 Then
  Begin
    Ch := 10;
    If FxOf(T, Px[Q]) > Fb + 80 Then Ch := Ch + 18;
    If Pd < 8 * FT Then Ch := Ch + 35;
    If (Z = 2) And (Abs(FyOf(T, Py[Q])) < 350) And (FxOf(T, Px[Q]) > 820) Then Ch := Ch + 25;
    If Brk <> 0 Then Ch := 0;
    If Rnd(100) < Ch Then
    Begin
      PassTo(P, Q);
      Exit;
    End;
  End;
  { sous pression dans sa zone : il degage le long de la bande }
  If (Pd < 7 * FT) And (Fb < FxBlueOwn) Then
  Begin
    If Rnd(100) < 55 Then
    Begin
      Dump(P, 700, Sg * 930, 1900);
      Exit;
    End;
  End;
  { bloque en zone neutre : il lance au fond de la zone }
  If (Pd < 9 * FT) And (Fb > FxRed + 10) And (Fb < FxBlueOpp) And (Q >= 0) Then
    If (Side[T] * (Px[Q] - Px[P]) > 0) And (Rnd(100) < 45) Then
    Begin
      Dump(P, 960, -Sg * 700, 2200);
      Exit;
    End;
End;

{ tireur des tirs de barrage (ordinateur) }
Procedure SOAI(P : LongInt);
Var T, Gl, Dg, Sg : LongInt;
Begin
  T := TeamOf(P); Gl := GLOpp(T);
  Dg := Dist(Gl - Bx, CYf - By);
  If (SOT Div 25) Mod 2 = 0 Then Sg := 1 Else Sg := -1;
  If SODeke <> 0 Then
  Begin
    If Dg < 20 * FT Then Goto_(P, WX(T, 965), WY(T, -Sg * 300), 100)
    Else Goto_(P, WX(T, 900), WY(T, Sg * 200), 100);
    If Dg < 9 * FT Then Shoot(P, 60, 0, 0);
  End
  Else
  Begin
    Goto_(P, WX(T, 900), WY(T, Sg * 150), 105);
    If Dg < SOWho Then Shoot(P, 75 + Rnd(25), 0, 0);
  End;
End;

Procedure TeamAI(T : LongInt);
Var P, S, Ch, Pr, OwnT, X, Y, Fx, Fy, Pbx, Pby, Mv : LongInt; Att : Boolean;
Begin
  OwnT := -1;
  If Own >= 0 Then OwnT := TeamOf(Own);
  If State = S_STOP Then
  Begin
    For P := T * 6 To T * 6 + 5 Do
    Begin
      If Not Active(P) Or IsHuman(P) And (StopT > 60) Then Continue;
      If (Celebrate >= 0) And (StopT > 70) Then
      Begin
        If (TeamOf(Celebrate) = T) And (P <> Celebrate) And Not IsGoalie(P) Then
          Goto_(P, Px[Celebrate] + (P Mod 3 - 1) * 1500, Py[Celebrate] + (P Mod 2) * 1500 - 700, 90)
        Else If P = Celebrate Then
        Begin
          If Py[P] < CYf Then Goto_(P, Px[P] + Vx[P] * 4, Y0 + 2 * FT, 100) Else Goto_(P, Px[P] + Vx[P] * 4, Y1 - 2 * FT, 100);
        End
        Else Goto_(P, Px[P], Py[P], 0);
      End
      Else If (StopT < 60) And (EndPending = 0) Then
      Begin
        LineupPos(P, X, Y);
        Goto_(P, X, Y, 55);
      End
      Else Goto_(P, Px[P], Py[P], 0);
    End;
    Exit;
  End;
  If State <> S_PLAY Then Exit;
  If InSO Then
  Begin
    For P := T * 6 To T * 6 + 5 Do
    Begin
      If Not Active(P) Then Continue;
      If IsGoalie(P) Then GoalieAI(P)
      Else If Not IsHuman(P) Then
      Begin
        If Own = P Then SOAI(P)
        Else Goto_(P, Bx, By, 100);
      End;
    End;
    Exit;
  End;
  Mv := Dist(Bvx, Bvy);
  Pbx := Bx + Bvx * 6; Pby := By + Bvy * 6;
  KeepIn(Pbx, Pby, 1000);
  Ch := -1; Pr := -1;
  If OwnT < 0 Then Ch := NearestTo(T, Pbx, Pby, -1)
  Else If OwnT <> T Then Pr := NearestTo(T, Bx, By, -1);
  Chaser[T] := Ch;
  If Pr >= 0 Then Chaser[T] := Pr;
  Att := (OwnT = T) Or ((OwnT < 0) And (LastT = T) And (ZoneFor(T) <> 0));
  For P := T * 6 To T * 6 + 5 Do
  Begin
    If Not Active(P) Or (Act[P] = A_FALL) Then Continue;
    If IsGoalie(P) Then
    Begin
      GoalieAI(P);
      Continue;
    End;
    If IsHuman(P) Then Continue;
    If P = Own Then Continue;
    S := SlotOf(P);
    If P = Ch Then
    Begin
      If Mv < 300 Then Goto_(P, Bx, By, 108) Else Goto_(P, Pbx, Pby, 108);
      Continue;
    End;
    If P = Pr Then
    Begin
      Goto_(P, Px[Own] + Vx[Own] * 3, Py[Own] + Vy[Own] * 3, 104);
      Continue;
    End;
    If Att Then
    Begin
      AttackPos(P, Fx, Fy);
      X := WX(T, Clamp(Fx, 20, 975)); Y := WY(T, Clamp(Fy, -900, 900));
    End
    Else DefendPos(P, X, Y);
    If Dist(X - Px[P], Y - Py[P]) > 20 * FT Then Goto_(P, X, Y, 98) Else Goto_(P, X, Y, 80);
    { niveau de difficulte : l'equipe de l'ordinateur patine plus ou moins vite }
    If Not HumanTeam(T) And (AutoAll = 0) Then TgS[P] := TgS[P] + (Level - 1) * 6;
  End;
End;

Procedure OwnerStep;
Var P, T, Q : LongInt;
Begin
  P := Own;
  If P < 0 Then Exit;
  T := TeamOf(P);
  If IsGoalie(P) Then
  Begin
    If InSO Then Exit;
    If GKHold[T] > 0 Then
    Begin
      Dec(GKHold[T]);
      Exit;
    End;
    If OppDist(P, Q) < 14 * FT Then
    Begin
      Freeze(P);
      Exit;
    End;
    Q := BestMate(P, -1);
    If Q >= 0 Then PassTo(P, Q) Else Freeze(P);
    Exit;
  End;
  If IsHuman(P) Then Exit;
  OwnerAI(P);
End;

{ ==================================================================== }
{ Joueur humain                                                         }
{ ==================================================================== }

Procedure HumanDir(Var Dx, Dy : LongInt);
Var Kx, Ky, D : LongInt;
Begin
  If PadSp > 0 Then
  Begin
    Dx := PadDX; Dy := PadDY;
    Exit;
  End;
  Kx := Ord(KeyT[1] > 0) - Ord(KeyT[0] > 0);
  Ky := Ord(KeyT[3] > 0) - Ord(KeyT[2] > 0);
  Dx := Kx * 1000; Dy := Ky * 1000;
  If (Kx <> 0) And (Ky <> 0) Then
  Begin
    Dx := Kx * 707; Dy := Ky * 707;
  End;
  D := 0;
End;

Procedure HumanShot(Pow : LongInt);
Var Dx, Dy, Sa : LongInt;
Begin
  If (Own <> Ctl) Or (Ctl < 0) Then Exit;
  HumanDir(Dx, Dy);
  Sa := 0;
  If Dy < -300 Then Sa := -1 Else If Dy > 300 Then Sa := 1;
  Shoot(Ctl, Clamp(Pow, 40, 100), 0, Sa);
End;

Procedure HumanSwitch(Excl : LongInt);
Var Q : LongInt;
Begin
  Q := NearestTo(Human, Bx + Bvx * 5, By + Bvy * 5, Excl);
  If Q >= 0 Then Ctl := Q;
End;

{ commandes de l'equipe humaine courante (Human) }
Procedure HumanCtx;
Var Dx, Dy, Q, D, Bd, O, Dp, Sp : LongInt;
Begin
  If (Ctl < 0) Or (TeamOf(Ctl) <> Human) Or Not Active(Ctl) Or (IsGoalie(Ctl) And Not InSO) Then HumanSwitch(-1);
  If Ctl < 0 Then Exit;
  { changement automatique : le porteur de l'equipe, sinon le plus proche quand la rondelle change de mains }
  If (Own >= 0) And (TeamOf(Own) = Human) And Not IsGoalie(Own) Then Ctl := Own
  Else If (Own <> OwnPrev) And ((Own < 0) Or (TeamOf(Own) <> Human)) And (ShotKind <> K_PASS) Then
  Begin
    If (Own >= 0) Or (Dist(Px[Ctl] - Bx, Py[Ctl] - By) > 12 * FT) Then HumanSwitch(-1);
  End;
  If TabDown <> 0 Then
  Begin
    TabDown := 0;
    If Own <> Ctl Then HumanSwitch(Ctl);
  End;
  If InSO And (SOTeam <> Human) Then Exit;
  If Act[Ctl] = A_FALL Then Exit;
  HumanDir(Dx, Dy);
  If (Dx <> 0) Or (Dy <> 0) Then
  Begin
    Sp := 100;
    If SprintT > 0 Then Sp := 116;
    If PadSp > 0 Then Sp := Sp * MaxL(PadSp, 35) Div 100;
    Goto_(Ctl, Px[Ctl] + Dx * 20, Py[Ctl] + Dy * 20, Sp);
  End
  Else Goto_(Ctl, Px[Ctl], Py[Ctl], 0);
  { passe ou harponnage }
  If SpaceDown <> 0 Then
  Begin
    SpaceDown := 0;
    If Own = Ctl Then
    Begin
      If InSO Then SODeke := 1
      Else
      Begin
        If (Dx <> 0) Or (Dy <> 0) Then Q := BestMate(Ctl, DirOf(Dx, Dy)) Else Q := -1;
        If Q < 0 Then Q := BestMate(Ctl, -1);
        If Q >= 0 Then
        Begin
          PassTo(Ctl, Q);
          Ctl := Q;
        End;
      End;
    End
    Else If (Own >= 0) And (TeamOf(Own) <> Human) And (PokeCD[Ctl] = 0) And
            (Dist(Bx - Px[Ctl], By - Py[Ctl]) < 4 * FT) Then PokeTry(Ctl, 4)
    Else If PokeCD[Ctl] = 0 Then PokeCD[Ctl] := 10;
  End;
  { tir du poignet : la force a ete dosee (touche ou bouton tenu) }
  If ShotReq > 0 Then
  Begin
    Dp := ShotReq; ShotReq := 0;
    HumanShot(Dp);
  End;
  { tir frappe ou degagement ; sans la rondelle : mise en echec }
  If XDown <> 0 Then
  Begin
    XDown := 0;
    If Own = Ctl Then
    Begin
      If (FxOf(Human, Bx) < FxBlueOwn) And Not InSO Then Dump(Ctl, 760, Sgn(FyOf(Human, By) + 1) * 900, 2000)
      Else If Act[Ctl] = A_NONE Then
      Begin
        Act[Ctl] := A_WIND; ActT[Ctl] := 8; WPow[Ctl] := 92;
      End;
    End
    Else If Not InSO Then
    Begin
      Bd := 7 * FT; Q := -1;
      For O := (1 - Human) * 6 To (1 - Human) * 6 + 5 Do
      Begin
        If Not Active(O) Or IsGoalie(O) Or (Act[O] = A_FALL) Then Continue;
        D := Dist(Px[O] - Px[Ctl], Py[O] - Py[Ctl]);
        Dp := (DXv[Dir[Ctl]] * (Px[O] - Px[Ctl]) Div 16 + DYv[Dir[Ctl]] * (Py[O] - Py[Ctl]) Div 16) Div 1000;
        If Dp < -300 Then D := D + 4 * FT;
        If D < Bd Then
        Begin
          Bd := D; Q := O;
        End;
      End;
      If Q >= 0 Then StartCheck(Ctl, Q);
    End;
  End;
  { retrait du gardien (touche G) }
  If GoalDown <> 0 Then
  Begin
    GoalDown := 0;
    If (Not InSO) And (Period >= 3) Then
    Begin
      If Pulled[Human] = 0 Then
      Begin
        Pulled[Human] := 1; AssignSlot(Human * 6);
        BenchDoor(Human, Px[Human * 6], Py[Human * 6]);
        Msg := TeamTag(Human) + ' retire son gardien : un attaquant de plus.';
      End
      Else If (Own < 0) Or (TeamOf(Own) <> Human) Then
      Begin
        Pulled[Human] := 0; AssignSlot(Human * 6);
        Px[Human * 6] := GLOwn(Human) + Side[Human] * 2 * FT; Py[Human * 6] := CYf;
        If Ctl = Human * 6 Then HumanSwitch(Human * 6);
        Msg := 'Le gardien de ' + TeamTag(Human) + ' revient devant son filet.';
      End;
      PanelDirty := 1;
    End;
  End;
End;

Procedure HumanStep;
Var H : LongInt;
Begin
  If AutoAll <> 0 Then Exit;
  If (Human < 0) Or (Human > 1) Then Exit;
  If NetHk = 1 Then
  Begin
    H := Human;
    HumanCtx;
    NetCtx(1 - H);
    HumanCtx;
    NetCtx(H);
  End
  Else HumanCtx;
  OwnPrev := Own;
End;

{ ==================================================================== }
{ Retrait du gardien, melees, periodes                                  }
{ ==================================================================== }

Procedure PullGoalie(T, Mode : LongInt);
Var G, X, Y : LongInt;
Begin
  If Pulled[T] <> 0 Then Exit;
  Pulled[T] := Mode;
  G := T * 6;
  AssignSlot(G);
  BenchDoor(T, X, Y);
  Px[G] := X; Py[G] := Y + 2 * FT; Vx[G] := 0; Vy[G] := 0; Act[G] := A_NONE;
  If Mode = 1 Then
  Begin
    Msg := TeamTag(T) + ' retire son gardien pour un sixi'#138'me attaquant !';
    Banner := 'FILET D'#144'SERT'; Banner2 := TeamTag(T) + ' : un attaquant de plus'; BannerC := C_YELLOW; BannerT := 50;
  End;
  PanelDirty := 1;
End;

Procedure PullCheck;
Var T, Df : LongInt;
Begin
  If (PullOn = 0) Or InSO Then Exit;
  For T := 0 To 1 Do
  Begin
    If HumanTeam(T) Then Continue;
    { penalite differee : l'equipe victime remplace son gardien }
    If (DelT = 1 - T) And (Pulled[T] = 0) And (Own >= 0) And (TeamOf(Own) = T) Then PullGoalie(T, 2);
    Df := Score[1 - T] - Score[T];
    If (Period = 3) And (Df >= 1) And (Df <= 2) And (SecLeft < 80 + Df * 20) And (Pulled[T] = 0) And
       (Own >= 0) And (TeamOf(Own) = T) And (ZoneFor(T) <> 0) Then PullGoalie(T, 1);
  End;
End;

Procedure ScrumCheck;
Var P, N, Fx, Fy : LongInt;
Begin
  N := 0;
  If (Own < 0) And (Dist(Bvx, Bvy) < 250) Then
    For P := 0 To NP - 1 Do
      If Active(P) And (Dist(Px[P] - Bx, Py[P] - By) < 5 * FT) Then Inc(N);
  If N >= 3 Then Inc(ScrumT) Else ScrumT := 0;
  If (ScrumT > 70) Or (LooseT > 375) Then
  Begin
    If ScrumT > 70 Then Inc(TScrum) Else Inc(TStuck);
    ScrumT := 0;
    NearDot(Bx, By, Fx, Fy);
    { melee devant le filet : mise au jeu dans la zone }
    Whistle(Fx, Fy, 60, 'M'#144'L'#144'E', 'la rondelle est immobilis'#130'e', C_WHITE);
  End;
End;

Procedure ClockStep;
Var T, K : LongInt;
Begin
  Inc(PerTick);
  For T := 0 To 1 Do
  Begin
    Inc(ShiftT[T]); Inc(DShiftT[T]);
    K := 0;
    While K < PenRun(T) Do
    Begin
      Dec(PenLeft[T, K]);
      If PenLeft[T, K] <= 0 Then
      Begin
        Msg := 'Fin de la p'#130'nalit'#130' : ' + TeamTag(T) + ' ' + PlTag(PenG[T, K]) + ' revient au jeu.';
        EndPenalty(T, K);
      End
      Else Inc(K);
    End;
  End;
  If PerTick >= PerTicks Then
  Begin
    Whistle(CXf, CYf, 70, 'FIN DE LA ' + PeriodShort, TeamTag(0) + ' ' + IStr(Score[0]) + ' - ' + TeamTag(1) + ' ' +
            IStr(Score[1]), C_YELLOW);
    If Period >= 4 Then Banner := 'FIN DE LA PROLONGATION'
    Else If Period = 1 Then Banner := 'FIN DE LA 1re P'#144'RIODE'
    Else Banner := 'FIN DE LA ' + IStr(Period) + 'e P'#144'RIODE';
    PlaySnd(SN_SIREN);
    EndPending := 1;
  End;
End;

{ ==================================================================== }
{ Tirs de barrage                                                       }
{ ==================================================================== }

{ meilleur tireur pas encore utilise de l'equipe T }
Function SOPick(T : LongInt) : LongInt;
Var K, R, B, Bv, V : LongInt;
Begin
  B := 6; Bv := -1;
  For K := 2 To NRos - 1 Do
  Begin
    R := TeamId[T] * NRos + K;
    If SOUsed[T, K] <> 0 Then Continue;
    V := POff(R) * 10 + PStar[R] * 15;
    If V > Bv Then
    Begin
      Bv := V; B := K;
    End;
  End;
  If Bv < 0 Then
  Begin
    For K := 0 To 11 Do SOUsed[T, K] := 0;
    B := 6;
  End;
  SOUsed[T, B] := 1;
  SOPick := TeamId[T] * NRos + B;
End;

Procedure SOSetup;
Var P, T, Sh, G : LongInt;
Begin
  T := SOTeam;
  Sh := T * 6 + 3; G := (1 - T) * 6;
  For P := 0 To NP - 1 Do
  Begin
    OnIce[P] := 0; Act[P] := A_NONE; ActT[P] := 0; Vx[P] := 0; Vy[P] := 0;
  End;
  Pulled[0] := 0; Pulled[1] := 0;
  OnIce[Sh] := 1; OnIce[G] := 1;
  AssignSlot(G);
  Ros[Sh] := SOPick(T); Spd[Sh] := 700 + PSkate(Ros[Sh]) * 5;
  SOShooter := Ros[Sh];
  Px[Sh] := CXf - Side[T] * 3 * FT; Py[Sh] := CYf;
  Px[G] := GLOwn(1 - T) + Side[1 - T] * 2 * FT; Py[G] := CYf;
  Bx := CXf; By := CYf; Bz := 0; Bvx := 0; Bvy := 0; Bvz := 0;
  Own := -1; LastT := T; ShotKind := K_DUMP; ShotOn := 0; NoCatchT := 0;
  If TouchPuck(Sh) Then;
  Own := Sh; CarOx := Side[T] * 1900; CarOy := 0;
  SODeke := Ord(Rnd(100) < 40);
  SOWho := 16 * FT + Rnd(14) * FT;
  SOT := 0; SOPh := 1;
  State := S_PLAY;
  If HumanTeam(T) Then
  Begin
    If T = Human Then Ctl := Sh Else CtxCtl[T] := Sh;
  End;
  Banner := 'TIR DE BARRAGE';
  Banner2 := TeamTag(T) + ' ' + PlTag(SOShooter) + ' contre ' + PlTag(Ros[G]);
  BannerC := C_YELLOW; BannerT := 40;
  Msg := 'Tirs de barrage : ' + Banner2 + '.';
  PanelDirty := 1;
End;

Procedure SOStart;
Var K : LongInt;
Begin
  Period := 5; PerTick := 0;
  For K := 0 To 11 Do
  Begin
    SOUsed[0, K] := 0; SOUsed[1, K] := 0;
  End;
  SOScore[0] := 0; SOScore[1] := 0; SOTaken[0] := 0; SOTaken[1] := 0;
  SOTeam := HomeT;
  NPen[0] := 0; NPen[1] := 0; DelT := -1;
  SOSetup;
End;

Function SODone : Boolean;
Var A, B : LongInt;
Begin
  SODone := False;
  A := SOTaken[0]; B := SOTaken[1];
  If (A <= 3) And (B <= 3) Then
  Begin
    If SOScore[0] + (3 - A) < SOScore[1] Then SODone := True;
    If SOScore[1] + (3 - B) < SOScore[0] Then SODone := True;
    If (A = 3) And (B = 3) And (SOScore[0] <> SOScore[1]) Then SODone := True;
  End
  Else If (A = B) And (SOScore[0] <> SOScore[1]) Then SODone := True;
End;

Procedure SOResult(Goal : Boolean);
Var T : LongInt;
Begin
  T := SOTeam;
  If SOTaken[T] < 20 Then SORes[T, SOTaken[T]] := Ord(Goal);
  Inc(SOTaken[T]);
  If Goal Then Inc(SOScore[T]);
  SOPh := 2;
  State := S_STOP; StopT := 60; EndPending := 3;
  If Goal Then
  Begin
    Banner := 'BUT !'; BannerC := C_YELLOW;
    Banner2 := PlTag(SOShooter) + ' d'#130'joue le gardien';
    If T = HomeT Then PlaySnd(SN_HORN) Else PlaySnd(SN_OOH);
    If HumanTeam(T) Then PadRumble(255, 200, 14, 1);
  End
  Else
  Begin
    Banner := 'ARR'#144'T !'; BannerC := C_WHITE;
    Banner2 := 'le gardien bloque ' + PlTag(SOShooter);
    PlaySnd(SN_SAVE);
  End;
  BannerT := 60;
  Msg := 'Tirs de barrage : ' + TeamTag(0) + ' ' + IStr(SOScore[0]) + ' (' + IStr(SOTaken[0]) + ' tirs), ' +
         TeamTag(1) + ' ' + IStr(SOScore[1]) + ' (' + IStr(SOTaken[1]) + ' tirs).';
  PanelDirty := 1;
End;

Procedure SOStep;
Var T, Gl : LongInt;
Begin
  Inc(SOT);
  T := SOTeam; Gl := GLOpp(T);
  If GoalT >= 0 Then
  Begin
    SOResult(True);
    Exit;
  End;
  If (Own = (1 - T) * 6) Or (SOT > 260) Or
     ((Own < 0) And (SOT > 30) And (Dist(Bvx, Bvy) < 250)) Or
     ((Own < 0) And (ShotKind <> K_SHOT) And (ShotKind <> K_DEFL) And (Side[T] * (Gl - Bx) < 0)) Or
     ((Own < 0) And (LastT <> T)) Then SOResult(False);
End;

{ ==================================================================== }
{ Fin de periode, fin du match                                          }
{ ==================================================================== }

Procedure StartPeriod;
Var T : LongInt;
Begin
  Inc(Period);
  PerTick := 0;
  Side[0] := -Side[0]; Side[1] := -Side[1];
  For T := 0 To 1 Do
  Begin
    Pulled[T] := 0; ShiftT[T] := 0; DShiftT[T] := 0; FLine[T] := 0; DPair[T] := 0;
    AssignLines(T);
  End;
  UpdateOnIce;
  FaceX := CXf; FaceY := CYf;
  EndPending := 0;
  PrepareFace;
  FaceBy := 0;
  Banner := PeriodName;
  If Period = 4 Then
  Begin
    If Playoff = 0 Then Banner2 := '3 contre 3, mort subite (5 min)' Else Banner2 := 'mort subite';
  End
  Else Banner2 := '';
  BannerC := C_YELLOW; BannerT := 50;
  Msg := 'D'#130'but de la ' + PeriodName + '.';
  PanelDirty := 1;
End;

Procedure FinishGame;
Var S : String;
Begin
  State := S_OVER; StopT := 0;
  If InSO Then
  Begin
    If SOScore[0] > SOScore[1] Then Winner := 0 Else Winner := 1;
    Inc(Score[Winner]);
  End
  Else If Score[0] > Score[1] Then Winner := 0
  Else If Score[1] > Score[0] Then Winner := 1
  Else Winner := -1;
  Own := -1;
  S := TeamTag(0) + ' ' + IStr(Score[0]) + ' - ' + TeamTag(1) + ' ' + IStr(Score[1]);
  If InSO Then S := S + ' (t.b.)' Else If Period >= 4 Then S := S + ' (prol.)';
  Banner := 'FIN DU MATCH'; Banner2 := S; BannerC := C_YELLOW; BannerT := 1000000;
  If Winner >= 0 Then Msg := 'Fin du match : victoire de ' + TeamName(TeamId[Winner]) + ', ' + S + '.'
  Else Msg := 'Fin du match : ' + S + '.';
  PlaySnd(SN_SIREN);
  If (Winner >= 0) And HumanTeam(Winner) Then PadRumble(200, 200, 18, 1);
  MatchDone;
  PanelDirty := 1;
End;

Procedure EndOfPeriod;
Begin
  If EndPending = 3 Then
  Begin
    EndPending := 0;
    If SODone Then
    Begin
      FinishGame;
      Exit;
    End;
    SOTeam := 1 - SOTeam;
    SOSetup;
    Exit;
  End;
  If EndPending = 2 Then
  Begin
    EndPending := 0;
    FinishGame;
    Exit;
  End;
  EndPending := 0;
  If (Period >= 3) And (Score[0] <> Score[1]) Then
  Begin
    FinishGame;
    Exit;
  End;
  If (Period = 4) And (Playoff = 0) Then
  Begin
    SOStart;
    Exit;
  End;
  If (Period < 3) Or (Playoff <> 0) Then
  Begin
    { entracte (sauf en prolongation de saison reguliere) }
    InterStart;
    Exit;
  End;
  StartPeriod;
End;

Procedure StopStep;
Var P : LongInt;
Begin
  Dec(StopT);
  TeamAI(0); TeamAI(1);
  MoveSkaters;
  If Own < 0 Then
  Begin
    Bvx := Bvx * 230 Div 256; Bvy := Bvy * 230 Div 256;
    Bx := Bx + Bvx; By := By + Bvy;
    KeepIn(Bx, By, 250);
    If Bz > 0 Then
    Begin
      Bz := MaxL(Bz - 300, 0);
    End;
  End
  Else CarryPuck;
  For P := 0 To NP - 1 Do
    If (Act[P] = A_JOY) And (ActT[P] = 0) Then Act[P] := A_NONE;
  If StopT <= 0 Then
  Begin
    If InSO Then
    Begin
      If SOPh = 1 Then
      Begin
        SOResult(False);
        Exit;
      End;
      EndOfPeriod;
      Exit;
    End;
    If EndPending <> 0 Then EndOfPeriod Else PrepareFace;
  End;
End;

Procedure PlayStep;
Var T : LongInt;
Begin
  TeamAI(0); TeamAI(1);
  HumanStep;
  OwnerStep;
  If State <> S_PLAY Then Exit;
  MoveSkaters;
  If State <> S_PLAY Then Exit;
  Challenges;
  If State <> S_PLAY Then Exit;
  CarryPuck;
  PuckStep;
  If InSO Then
  Begin
    If State = S_PLAY Then SOStep;
    Exit;
  End;
  If State <> S_PLAY Then Exit;
  Captures;
  If State <> S_PLAY Then Exit;
  ScrumCheck;
  If State <> S_PLAY Then Exit;
  PullCheck;
  { changements a la volee : l'equipe a la rondelle dans la moitie adverse }
  For T := 0 To 1 Do
    If (ShiftT[T] > GameTicks(70)) Or (DShiftT[T] > GameTicks(90)) Then
      If (Own >= 0) And (TeamOf(Own) = T) And (FxOf(T, Bx) > 560) And (Own <> T * 6 + 3) And
         (Own <> T * 6 + 1) And (Own <> T * 6 + 2) And (Own <> T * 6 + 4) And (Own <> T * 6 + 5) Then
        LineChange(T, True);
  ClockStep;
End;

{ apres le match : les joueurs se rassemblent, les gagnants celebrent }
Procedure OverStep;
Var P, T : LongInt;
Begin
  Inc(StopT);
  If (StopT = 110) And (Star[0] >= 0) And (Star[2] >= 0) Then
  Begin
    Banner := 'LES TROIS '#144'TOILES';
    Banner2 := '1. ' + PlLast(Star[0]) + '   2. ' + PlLast(Star[1]) + '   3. ' + PlLast(Star[2]);
    BannerC := C_YELLOW; BannerT := 150;
  End;
  For P := 0 To NP - 1 Do
  Begin
    If OnIce[P] = 0 Then Continue;
    T := TeamOf(P);
    If T = Winner Then
    Begin
      Goto_(P, GLOwn(T) + Side[T] * 8 * FT + (P Mod 3 - 1) * 1600, CYf + (P Mod 2) * 1600 - 800 + (SlotOf(P) - 3) * 500, 60);
      If (StopT Mod 40 = SlotOf(P) * 5) And (Act[P] = A_NONE) Then
      Begin
        Act[P] := A_JOY; ActT[P] := 20;
      End;
    End
    Else Goto_(P, CXf - Side[T] * 25 * FT + (SlotOf(P) - 3) * 2 * FT, CYf + (SlotOf(P) - 3) * 3 * FT, 30);
  End;
  MoveSkaters;
  Bvx := Bvx * 230 Div 256; Bvy := Bvy * 230 Div 256;
End;

Procedure GameStep;
Begin
  Inc(Tick);
  Case State Of
    S_PLAY : PlayStep;
    S_STOP : StopStep;
    S_FACE : Begin
               TeamAI(0); TeamAI(1);
               FaceStep;
             End;
    S_OVER : OverStep;
    S_INTER : InterStep;
    S_INTRO : IntroStep;
  End;
  If (State <> S_INTRO) And (State <> S_INTER) Then OfficialsStep;
  If BannerT > 0 Then
  Begin
    Dec(BannerT);
    If BannerT = 0 Then
    Begin
      Banner := ''; Banner2 := '';
    End;
  End;
  { musique : chanson du but, puis musique de fin de match }
  If GoalSongT > 0 Then
  Begin
    Dec(GoalSongT);
    If GoalSongT = 0 Then PlayMusic(MU_GOAL);
  End
  Else If GoalSongT < 0 Then
  Begin
    Inc(GoalSongT);
    If GoalSongT = 0 Then PlayMusic(MU_FINAL);
  End;
End;

{ ==================================================================== }
{ Saison, series eliminatoires, statistiques, records                   }
{ ==================================================================== }

Const
  NRnd = 18; NGm = 5; NSch = NRnd * NGm;
  { genres de match }
  G_FRIEND = 0; G_SEASON = 1; G_PLAYOFF = 2; G_DEMO = 3; G_ONLINE = 4;

Var
  SeasOn, SeasY, SRound, SPhase, MyTeam, OppTeam, CurGame, CurSer, Champ : LongInt;
  SchH, SchA, ResH, ResA, ResX : Array[0..NSch - 1] Of LongInt;
  StGP, StW, StL, StOTL, StGF, StGA : Array[0..NTeams - 1] Of LongInt;
  SG, SA, SGP, SPim, SShots, GWin, GSO, GGA, GSV : Array[0..NPl - 1] Of LongInt;
  RecV, RecP, RecY, RecNew : Array[0..NRec - 1] Of LongInt;
  POT : Array[0..3] Of LongInt;            { tetes de serie 1 a 4 }
  POA, POB : Array[0..2] Of LongInt;       { series : 0 (1 c. 4), 1 (2 c. 3), 2 finale }
  POWa, POWb : Array[0..2] Of LongInt;     { victoires dans la serie (2 pour gagner) }
  RecMsg, RndMsg : String;
  TPal : Array[0..31] Of LongInt;          { couleurs des deux equipes du match (64..95) }
  SimG, SimA : Array[0..NRos * 2 - 1] Of LongInt;

Procedure MatchVisuals; Forward;
Procedure IntroBegin; Forward;

Function Pts(T : LongInt) : LongInt;
Begin
  Pts := StW[T] * 2 + StOTL[T];
End;

Function Darker(C, Pc : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; B := C And 255;
  Darker := ((R * Pc Div 100) Shl 16) + ((G * Pc Div 100) Shl 8) + B * Pc Div 100;
End;

{ couleurs de l'equipe Id a la place Slot ; l'equipe locale porte son chandail fonce }
Procedure SetTeamPal(Slot, Id, Away : LongInt);
Var K, B : LongInt;
Begin
  B := Slot * 16;
  For K := 0 To 10 Do TPal[B + K] := TLogo[Id * 11 + K];
  If Away = 0 Then
  Begin
    TPal[B + J_MAIN] := THome[Id]; TPal[B + J_TRIM] := TTrim[Id];
    TPal[B + J_SHADE] := Darker(THome[Id], 70);
  End
  Else
  Begin
    TPal[B + J_MAIN] := $F2F2F2; TPal[B + J_TRIM] := THome[Id];
    TPal[B + J_SHADE] := $C0C6CE;
  End;
  TPal[B + J_PANTS] := TPants[Id];
  TPal[B + J_HELM] := THome[Id];
  If Away <> 0 Then TPal[B + J_HELM] := $F2F2F2;
End;

{ ---------- records ---------- }

Procedure RecInit;
Var K : LongInt;
Begin
  For K := 0 To NRec - 1 Do
  Begin
    RecV[K] := RecInitV[K]; RecP[K] := RecInitP[K]; RecY[K] := RecInitY[K]; RecNew[K] := 0;
  End;
End;

Function RecHolder(K : LongInt) : String;
Begin
  If K = 5 Then RecHolder := TeamName(RecP[K])
  Else RecHolder := PName[RecP[K]] + ' (' + TAbbr[RecP[K] Div NRos] + ')';
End;

{ nouveau record ? (V depasse la marque) }
Function NewRecord(K, V, P : LongInt) : Boolean;
Begin
  NewRecord := False;
  If V <= RecV[K] Then Exit;
  NewRecord := (RecP[K] <> P) Or (RecY[K] <> SeasY) Or (K = 3) Or (K = 4) Or (K = 5);
  RecV[K] := V; RecP[K] := P; RecY[K] := SeasY; RecNew[K] := 1;
  RecMsg := 'RECORD DE LA LIGUE ! ' + RecName[K] + ' : ' + IStr(V) + ', ' + RecHolder(K) + '.';
End;

Function IsDef(G : LongInt) : Boolean;
Begin
  IsDef := ((G Mod NRos) >= 2) And ((G Mod NRos) <= 5);
End;

{ records de saison d'un joueur (totaux deja a jour, plus le match en cours) }
Function SeasonRecs(G, Mg, Ma : LongInt) : Boolean;
Var R : Boolean;
Begin
  R := False;
  If NewRecord(0, SG[G] + Mg, G) Then R := True;
  If NewRecord(1, SA[G] + Ma, G) Then R := True;
  If NewRecord(2, SG[G] + SA[G] + Mg + Ma, G) Then R := True;
  If IsDef(G) Then
    If NewRecord(6, SG[G] + SA[G] + Mg + Ma, G) Then R := True;
  SeasonRecs := R;
End;

{ un record tombe pendant le match (appele a chaque but) }
Procedure LiveRecord(G : LongInt);
Var K, P, T : LongInt; Hit : Boolean;
Begin
  If (GameType <> G_SEASON) Or (SeasOn = 0) Or (SPhase <> 0) Then Exit;
  Hit := False;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : P := G;
      1 : P := GA1[NGoals - 1];
    Else
      P := GA2[NGoals - 1];
    End;
    If (P < 0) Or (P >= NPl) Then Continue;
    If SeasonRecs(P, MG[P], MA[P]) Then Hit := True;
    If NewRecord(3, MG[P], P) Then Hit := True;
    If NewRecord(4, MG[P] + MA[P], P) Then Hit := True;
  End;
  For T := 0 To 1 Do
    If NewRecord(5, Score[T], TeamId[T]) Then Hit := True;
  If Hit Then
  Begin
    Banner := 'RECORD DE LA LIGUE !';
    Banner2 := Copy(RecMsg, 22, 60);
    Msg := RecMsg;
    PlaySnd(SN_CHEER);
  End;
End;

{ ---------- calendrier ---------- }

Procedure BuildSchedule;
Var A : Array[0..9] Of LongInt; R, I, H, Aw, L, K, X : LongInt;
Begin
  For K := 0 To 9 Do A[K] := K;
  { ordre des equipes melange (toujours le meme pour une saison donnee) }
  For K := 9 DownTo 2 Do
  Begin
    L := 1 + (SeasY * 7 + K * 13) Mod K;
    X := A[K]; A[K] := A[L]; A[L] := X;
  End;
  For R := 0 To 8 Do
  Begin
    For I := 0 To 4 Do
    Begin
      H := A[I]; Aw := A[9 - I];
      If (R + I) Mod 2 = 1 Then
      Begin
        X := H; H := Aw; Aw := X;
      End;
      SchH[R * 5 + I] := H; SchA[R * 5 + I] := Aw;
      SchH[(R + 9) * 5 + I] := Aw; SchA[(R + 9) * 5 + I] := H;
    End;
    L := A[9];
    For K := 9 DownTo 2 Do A[K] := A[K - 1];
    A[1] := L;
  End;
  For K := 0 To NSch - 1 Do
  Begin
    ResH[K] := 0; ResA[K] := 0; ResX[K] := -1;
  End;
End;

Procedure NewSeason;
Var K : LongInt;
Begin
  SeasOn := 1; SRound := 0; SPhase := 0; Champ := -1; CurGame := -1; CurSer := -1;
  For K := 0 To NTeams - 1 Do
  Begin
    StGP[K] := 0; StW[K] := 0; StL[K] := 0; StOTL[K] := 0; StGF[K] := 0; StGA[K] := 0;
  End;
  For K := 0 To NPl - 1 Do
  Begin
    SG[K] := 0; SA[K] := 0; SGP[K] := 0; SPim[K] := 0; SShots[K] := 0; GWin[K] := 0; GSO[K] := 0;
    GGA[K] := 0; GSV[K] := 0;
  End;
  For K := 0 To NRec - 1 Do RecNew[K] := 0;
  For K := 0 To 2 Do
  Begin
    POA[K] := -1; POB[K] := -1; POWa[K] := 0; POWb[K] := 0;
  End;
  BuildSchedule;
End;

{ match de l'equipe Team a la ronde R }
Function GameOf(R, Team : LongInt) : LongInt;
Var I : LongInt;
Begin
  GameOf := -1;
  If (R < 0) Or (R >= NRnd) Then Exit;
  For I := R * NGm To R * NGm + NGm - 1 Do
    If (SchH[I] = Team) Or (SchA[I] = Team) Then GameOf := I;
End;

{ ---------- classement ---------- }

Procedure StandAdd(H, A, Gh, Ga, X : LongInt);
Begin
  Inc(StGP[H]); Inc(StGP[A]);
  StGF[H] := StGF[H] + Gh; StGA[H] := StGA[H] + Ga;
  StGF[A] := StGF[A] + Ga; StGA[A] := StGA[A] + Gh;
  If Gh > Ga Then
  Begin
    Inc(StW[H]);
    If X > 0 Then Inc(StOTL[A]) Else Inc(StL[A]);
  End
  Else
  Begin
    Inc(StW[A]);
    If X > 0 Then Inc(StOTL[H]) Else Inc(StL[H]);
  End;
End;

{ ordre du classement : points, victoires, difference }
Procedure StandOrder(Var O : Array Of LongInt);
Var I, J, X : LongInt;

  Function Better(A, B : LongInt) : Boolean;
  Begin
    If Pts(A) <> Pts(B) Then Better := Pts(A) > Pts(B)
    Else If StW[A] <> StW[B] Then Better := StW[A] > StW[B]
    Else If StGF[A] - StGA[A] <> StGF[B] - StGA[B] Then Better := StGF[A] - StGA[A] > StGF[B] - StGA[B]
    Else Better := A < B;
  End;

Begin
  For I := 0 To NTeams - 1 Do O[I] := I;
  For I := 0 To NTeams - 2 Do
    For J := I + 1 To NTeams - 1 Do
      If Better(O[J], O[I]) Then
      Begin
        X := O[I]; O[I] := O[J]; O[J] := X;
      End;
End;

{ ---------- matchs simules ---------- }

Function PickScorer(T, Excl1, Excl2 : LongInt) : LongInt;
Var K, G, W, Sum, R : LongInt; Wt : Array[0..11] Of LongInt;
Begin
  Sum := 0;
  For K := 0 To NRos - 1 Do
  Begin
    G := T * NRos + K;
    W := 0;
    If (K >= 2) And (G <> Excl1) And (G <> Excl2) Then
    Begin
      W := MaxL(POff(G) - 40, 4) + PStar[G] * 4;
      If K >= 6 Then W := W * 3;
    End;
    Wt[K] := W; Sum := Sum + W;
  End;
  PickScorer := T * NRos + 6;
  If Sum <= 0 Then Exit;
  R := Rnd(Sum);
  For K := 0 To NRos - 1 Do
  Begin
    If R < Wt[K] Then
    Begin
      PickScorer := T * NRos + K;
      Exit;
    End;
    R := R - Wt[K];
  End;
End;

Procedure SimGoal(T, Slot : LongInt; Count : Boolean);
Var S, A1, A2 : LongInt;
Begin
  S := PickScorer(T, -1, -1);
  Inc(SimG[Slot * NRos + S Mod NRos]);
  If Count Then Inc(SG[S]);
  If Rnd(100) < 88 Then
  Begin
    A1 := PickScorer(T, S, -1);
    Inc(SimA[Slot * NRos + A1 Mod NRos]);
    If Count Then Inc(SA[A1]);
    If Rnd(100) < 70 Then
    Begin
      A2 := PickScorer(T, S, A1);
      Inc(SimA[Slot * NRos + A2 Mod NRos]);
      If Count Then Inc(SA[A2]);
    End;
  End;
End;

{ match simule entre H (local) et A ; Po : series ; X : 0 temps reglementaire, 1 prolongation, 2 tirs de barrage }
Procedure SimGame(H, A, Po : LongInt; Var Gh, Ga, X : LongInt);
Var M, Lh, La, K, T, Sl, Gs, Gk, Sh, Sv, Opp, Cnt : LongInt; Cn : Boolean;
Begin
  Gh := 0; Ga := 0; X := 0;
  Cn := (Po = 0);
  For K := 0 To NRos * 2 - 1 Do
  Begin
    SimG[K] := 0; SimA[K] := 0;
  End;
  Lh := 30 + (TRate[H] + 2 - TRate[A]) * 3 Div 2;
  La := 30 + (TRate[A] - TRate[H] - 2) * 3 Div 2;
  For M := 1 To 60 Do
  Begin
    If Rnd(600) < Lh Then
    Begin
      Inc(Gh); SimGoal(H, 0, Cn);
    End;
    If Rnd(600) < La Then
    Begin
      Inc(Ga); SimGoal(A, 1, Cn);
    End;
  End;
  If Gh = Ga Then
  Begin
    If (Po <> 0) Or (Rnd(100) < 58) Then
    Begin
      X := 1;
      If Rnd(Lh + La) < Lh Then
      Begin
        Inc(Gh); SimGoal(H, 0, Cn);
      End
      Else
      Begin
        Inc(Ga); SimGoal(A, 1, Cn);
      End;
    End
    Else
    Begin
      X := 2;
      If Rnd(100) < 50 + (TRate[H] - TRate[A]) Then Inc(Gh) Else Inc(Ga);
    End;
  End;
  If Po <> 0 Then Exit;
  { statistiques de saison : matchs joues, tirs, penalites, gardiens }
  For Sl := 0 To 1 Do
  Begin
    If Sl = 0 Then
    Begin
      T := H; Opp := A; Gs := Gh; Cnt := Ga;
    End
    Else
    Begin
      T := A; Opp := H; Gs := Ga; Cnt := Gh;
    End;
    If X = 2 Then Cnt := Cnt - Ord(Cnt > Gs);
    For K := 0 To NRos - 1 Do
    Begin
      If K = 1 Then Continue;
      Inc(SGP[T * NRos + K]);
    End;
    For K := 2 To NRos - 1 Do
      SShots[T * NRos + K] := SShots[T * NRos + K] + SimG[Sl * NRos + K] + Rnd(3);
    For K := 0 To Rnd(4) Do
    Begin
      Gk := T * NRos + 2 + Rnd(10);
      SPim[Gk] := SPim[Gk] + 2;
    End;
    Gk := T * NRos;
    Sh := 24 + Rnd(14) + (TRate[Opp] - TRate[T]) Div 2;
    Sv := MaxL(Sh - Cnt, 0);
    GSV[Gk] := GSV[Gk] + Sv; GGA[Gk] := GGA[Gk] + Cnt;
    If Gs > Cnt Then Inc(GWin[Gk]);
    If Cnt = 0 Then Inc(GSO[Gk]);
  End;
  { records : buts et points en un match, buts d'une equipe }
  For K := 0 To NRos * 2 - 1 Do
  Begin
    T := H;
    If K >= NRos Then T := A;
    If SimG[K] > 0 Then
      If NewRecord(3, SimG[K], T * NRos + K Mod NRos) Then RndMsg := RndMsg + ' ' + RecMsg;
    If SimG[K] + SimA[K] > 0 Then
      If NewRecord(4, SimG[K] + SimA[K], T * NRos + K Mod NRos) Then RndMsg := RndMsg + ' ' + RecMsg;
  End;
  If NewRecord(5, Gh, H) Then RndMsg := RndMsg + ' ' + RecMsg;
  If NewRecord(5, Ga, A) Then RndMsg := RndMsg + ' ' + RecMsg;
End;

{ records de saison apres une ronde (tous les joueurs) }
Procedure SeasonRecordsAll;
Var G : LongInt;
Begin
  For G := 0 To NPl - 1 Do
  Begin
    If (G Mod NRos) < 2 Then
    Begin
      If NewRecord(7, GSO[G], G) Then RndMsg := RndMsg + ' ' + RecMsg;
    End
    Else If SeasonRecs(G, 0, 0) Then RndMsg := RndMsg + ' ' + RecMsg;
  End;
End;

{ ---------- series eliminatoires ---------- }

Procedure PlayoffSetup;
Var O : Array[0..9] Of LongInt;
Begin
  StandOrder(O);
  POT[0] := O[0]; POT[1] := O[1]; POT[2] := O[2]; POT[3] := O[3];
  POA[0] := O[0]; POB[0] := O[3]; POA[1] := O[1]; POB[1] := O[2];
  POA[2] := -1; POB[2] := -1;
  POWa[0] := 0; POWb[0] := 0; POWa[1] := 0; POWb[1] := 0; POWa[2] := 0; POWb[2] := 0;
  SPhase := 1;
End;

Function SerDone(S : LongInt) : Boolean;
Begin
  SerDone := (POWa[S] >= 2) Or (POWb[S] >= 2);
End;

Function SerWinner(S : LongInt) : LongInt;
Begin
  If POWa[S] >= 2 Then SerWinner := POA[S] Else SerWinner := POB[S];
End;

{ local du prochain match de la serie : la meilleure equipe aux matchs 1 et 3 }
Procedure SerNext(S : LongInt; Var H, A : LongInt);
Begin
  If (POWa[S] + POWb[S]) Mod 2 = 0 Then
  Begin
    H := POA[S]; A := POB[S];
  End
  Else
  Begin
    H := POB[S]; A := POA[S];
  End;
End;

Procedure SerResult(S, H, Gh, Ga : LongInt);
Var Wn : LongInt;
Begin
  If Gh > Ga Then Wn := H Else If H = POA[S] Then Wn := POB[S] Else Wn := POA[S];
  If Wn = POA[S] Then Inc(POWa[S]) Else Inc(POWb[S]);
End;

{ apres une journee des series : finale, champion }
Procedure PlayoffAdvance;
Begin
  If (SPhase = 1) And SerDone(0) And SerDone(1) Then
  Begin
    POA[2] := SerWinner(0); POB[2] := SerWinner(1);
    { la meilleure tete de serie recoit }
    If (POB[2] = POT[0]) Or ((POB[2] = POT[1]) And (POA[2] <> POT[0])) Then
    Begin
      POA[2] := SerWinner(1); POB[2] := SerWinner(0);
    End;
    SPhase := 2;
    RndMsg := RndMsg + ' Finale de la Coupe de l''Arctique : ' + TeamName(POA[2]) + ' contre ' + TeamName(POB[2]) + '.';
  End
  Else If (SPhase = 2) And SerDone(2) Then
  Begin
    Champ := SerWinner(2);
    SPhase := 3;
    RndMsg := RndMsg + ' ' + TeamFull(Champ) + ' remportent la Coupe de l''Arctique ' + IStr(SeasY) + ' !';
  End;
End;

{ simule une journee des series (sauf la serie Skip, jouee par le joueur) }
Procedure PlayoffDay(Skip : LongInt);
Var S, H, A, Gh, Ga, X, S0, S1 : LongInt;
Begin
  If SPhase = 1 Then
  Begin
    S0 := 0; S1 := 1;
  End
  Else
  Begin
    S0 := 2; S1 := 2;
  End;
  For S := S0 To S1 Do
  Begin
    If (S = Skip) Or SerDone(S) Then Continue;
    SerNext(S, H, A);
    SimGame(H, A, 1, Gh, Ga, X);
    SerResult(S, H, Gh, Ga);
    RndMsg := RndMsg + ' ' + TAbbr[H] + ' ' + IStr(Gh) + ' - ' + TAbbr[A] + ' ' + IStr(Ga);
    If X > 0 Then RndMsg := RndMsg + ' (prol.)';
    RndMsg := RndMsg + '.';
  End;
End;

{ serie du joueur dans la phase en cours, ou -1 }
Function MySeries : LongInt;
Var S, S0, S1 : LongInt;
Begin
  MySeries := -1;
  If SPhase = 1 Then
  Begin
    S0 := 0; S1 := 1;
  End
  Else If SPhase = 2 Then
  Begin
    S0 := 2; S1 := 2;
  End
  Else Exit;
  For S := S0 To S1 Do
    If ((POA[S] = MyTeam) Or (POB[S] = MyTeam)) And Not SerDone(S) Then MySeries := S;
End;

{ simule les autres matchs de la ronde (saison reguliere) }
Procedure SimRound(R, Skip : LongInt);
Var I, Gh, Ga, X : LongInt;
Begin
  For I := R * NGm To R * NGm + NGm - 1 Do
  Begin
    If (I = Skip) Or (ResX[I] >= 0) Then Continue;
    SimGame(SchH[I], SchA[I], 0, Gh, Ga, X);
    ResH[I] := Gh; ResA[I] := Ga; ResX[I] := X;
    StandAdd(SchH[I], SchA[I], Gh, Ga, X);
  End;
End;

Procedure RoundDone;
Begin
  SeasonRecordsAll;
  Inc(SRound);
  If SRound >= NRnd Then
  Begin
    PlayoffSetup;
    RndMsg := RndMsg + ' Fin de la saison r'#130'guli'#138're : les quatre premi'#138'res '#130'quipes passent aux s'#130'ries.';
  End;
End;

{ ---------- sauvegarde de la saison (C:\HOCKEY.SAV, texte) ---------- }

Const
  SavName = 'HOCKEY.SAV';

Procedure SaveSeason;
Var F : Text; K : LongInt;
Begin
  If (TestMode <> 0) Or (SeasOn = 0) Then Exit;
  {$I-}
  Assign(F, SavName);
  Rewrite(F);
  {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, 'HOCKEY 1');
  WriteLn(F, SeasY); WriteLn(F, SRound); WriteLn(F, SPhase); WriteLn(F, MyTeam); WriteLn(F, Champ);
  For K := 0 To NSch - 1 Do
  Begin
    WriteLn(F, SchH[K]); WriteLn(F, SchA[K]); WriteLn(F, ResH[K]); WriteLn(F, ResA[K]); WriteLn(F, ResX[K]);
  End;
  For K := 0 To NTeams - 1 Do
  Begin
    WriteLn(F, StGP[K]); WriteLn(F, StW[K]); WriteLn(F, StL[K]); WriteLn(F, StOTL[K]); WriteLn(F, StGF[K]);
    WriteLn(F, StGA[K]);
  End;
  For K := 0 To NPl - 1 Do
  Begin
    WriteLn(F, SG[K]); WriteLn(F, SA[K]); WriteLn(F, SGP[K]); WriteLn(F, SPim[K]); WriteLn(F, SShots[K]);
    WriteLn(F, GWin[K]); WriteLn(F, GSO[K]); WriteLn(F, GGA[K]); WriteLn(F, GSV[K]);
  End;
  For K := 0 To NRec - 1 Do
  Begin
    WriteLn(F, RecV[K]); WriteLn(F, RecP[K]); WriteLn(F, RecY[K]); WriteLn(F, RecNew[K]);
  End;
  For K := 0 To 3 Do WriteLn(F, POT[K]);
  For K := 0 To 2 Do
  Begin
    WriteLn(F, POA[K]); WriteLn(F, POB[K]); WriteLn(F, POWa[K]); WriteLn(F, POWb[K]);
  End;
  WriteLn(F, 'FIN');
  {$I-}
  Close(F);
  {$I+}
  K := IOResult;
End;

Var
  LdF : Text;
  LdBad : Boolean;

Function LdNum(Lo, Hi : LongInt) : LongInt;
Var S : String; V, E : LongInt;
Begin
  LdNum := Lo;
  If LdBad Or Eof(LdF) Then
  Begin
    LdBad := True;
    Exit;
  End;
  ReadLn(LdF, S);
  Val(S, V, E);
  If (E <> 0) Or (V < Lo) Or (V > Hi) Then
  Begin
    LdBad := True;
    Exit;
  End;
  LdNum := V;
End;

Function LoadSeason : Boolean;
Var K : LongInt; S : String;
Begin
  LoadSeason := False;
  {$I-}
  Assign(LdF, SavName);
  Reset(LdF);
  {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  If Not Eof(LdF) Then ReadLn(LdF, S);
  LdBad := S <> 'HOCKEY 1';
  SeasY := LdNum(2000, 3000); SRound := LdNum(0, NRnd); SPhase := LdNum(0, 3); MyTeam := LdNum(0, NTeams - 1);
  Champ := LdNum(-1, NTeams - 1);
  For K := 0 To NSch - 1 Do
  Begin
    SchH[K] := LdNum(0, 9); SchA[K] := LdNum(0, 9); ResH[K] := LdNum(0, 99); ResA[K] := LdNum(0, 99);
    ResX[K] := LdNum(-1, 2);
  End;
  For K := 0 To NTeams - 1 Do
  Begin
    StGP[K] := LdNum(0, 999); StW[K] := LdNum(0, 999); StL[K] := LdNum(0, 999); StOTL[K] := LdNum(0, 999);
    StGF[K] := LdNum(0, 9999); StGA[K] := LdNum(0, 9999);
  End;
  For K := 0 To NPl - 1 Do
  Begin
    SG[K] := LdNum(0, 999); SA[K] := LdNum(0, 999); SGP[K] := LdNum(0, 999); SPim[K] := LdNum(0, 9999);
    SShots[K] := LdNum(0, 9999); GWin[K] := LdNum(0, 999); GSO[K] := LdNum(0, 999); GGA[K] := LdNum(0, 9999);
    GSV[K] := LdNum(0, 99999);
  End;
  For K := 0 To NRec - 1 Do
  Begin
    RecV[K] := LdNum(0, 9999); RecP[K] := LdNum(0, NPl - 1); RecY[K] := LdNum(1900, 3000); RecNew[K] := LdNum(0, 1);
  End;
  For K := 0 To 3 Do POT[K] := LdNum(-1, 9);
  For K := 0 To 2 Do
  Begin
    POA[K] := LdNum(-1, 9); POB[K] := LdNum(-1, 9); POWa[K] := LdNum(0, 2); POWb[K] := LdNum(0, 2);
  End;
  {$I-}
  Close(LdF);
  {$I+}
  K := IOResult;
  If LdBad Then
  Begin
    RecInit;
    SeasY := 2026;
    NewSeason;
    SeasOn := 0;
    Exit;
  End;
  SeasOn := 1; CurGame := -1; CurSer := -1;
  LoadSeason := True;
End;

{ ==================================================================== }
{ Nouveau match                                                         }
{ ==================================================================== }

Procedure NewMatch(Id0, Id1, HomeSlot, Kind : LongInt);
Var T, P, K : LongInt;
Begin
  TeamId[0] := Id0; TeamId[1] := Id1; HomeT := HomeSlot; GameType := Kind;
  If Kind = G_PLAYOFF Then Playoff := 1 Else Playoff := 0;
  For T := 0 To 1 Do
  Begin
    Score[T] := 0; Shots[T] := 0; ShotAtt[T] := 0; Hits[T] := 0; FOW[T] := 0; PIM[T] := 0; PPG[T] := 0;
    PPOpp[T] := 0; Saves[T] := 0; FLine[T] := 0; DPair[T] := 0; ShiftT[T] := 0; DShiftT[T] := 0; Pulled[T] := 0;
    GKHold[T] := 0; NoChange[T] := 0; Blocks[T] := 0; NPen[T] := 0; Chaser[T] := -1;
    GoalieG[T] := TeamId[T] * NRos;
    If (Kind = G_SEASON) And (SRound Mod 4 = 3) Then GoalieG[T] := TeamId[T] * NRos + 1;
    SOScore[T] := 0; SOTaken[T] := 0;
    For K := 0 To 3 Do
    Begin
      CtxKey[T, K] := 0;
    End;
  End;
  Side[HomeT] := 1; Side[1 - HomeT] := -1;
  For K := 0 To NPl - 1 Do
  Begin
    MG[K] := 0; MA[K] := 0; MS[K] := 0; MPim[K] := 0;
  End;
  Period := 1; PerTick := 0; PerLen := MaxL(PerMin, 1) * 1500;
  Tick := 0; DelT := -1; Own := -1; NGoals := 0; Winner := -1; EndPending := 0; Celebrate := -1; HatN := 0;
  LastT := 0; LastP := -1; IceT := -1; PuckZone := 0; ShotKind := K_DUMP; ShotOn := 0; GoalSongT := 0;
  Banner := ''; Banner2 := ''; BannerT := 0; Msg := '';
  Star[0] := -1; Star[1] := -1; Star[2] := -1;
  For P := 0 To NP - 1 Do
  Begin
    OnIce[P] := 1; Act[P] := A_NONE; ActT[P] := 0; Vx[P] := 0; Vy[P] := 0; Phase[P] := P * 5; ChkCD[P] := 0;
    PokeCD[P] := 0; NoTouch[P] := 0; DecT[P] := 0; Dir[P] := 2;
  End;
  AssignLines(0); AssignLines(1);
  For K := 0 To NOF - 1 Do
  Begin
    OfArm[K] := 0; OfVx[K] := 0; OfVy[K] := 0; OfDir[K] := 4;
  End;
  OfX[0] := CXf + 4 * FT; OfY[0] := CYf - 3 * FT;
  OfX[1] := CXf - 30 * FT; OfY[1] := Y0 + 5 * FT;
  OfX[2] := BLX0 - 2 * FT; OfY[2] := Y0 + 3 * FT;
  OfX[3] := BLX1 + 2 * FT; OfY[3] := Y1 - 3 * FT;
  SetTeamPal(0, Id0, Ord(HomeT <> 0));
  SetTeamPal(1, Id1, Ord(HomeT <> 1));
  { deux chandails trop semblables : l'equipe visiteuse garde le blanc, c'est le cas ici }
  If TestMode = 0 Then MatchVisuals;
  Human := 0; Ctl := 3;
  CtxCtl[0] := 3; CtxCtl[1] := 9;
  FaceX := CXf; FaceY := CYf;
  Paused := 0;
  If (CeremOn <> 0) And (TestMode = 0) And (AutoAll = 0) And (NetHk = 0) Then IntroBegin
  Else
  Begin
    PrepareFace;
    FaceBy := 0;
    Banner := PeriodName; Banner2 := TeamName(Id0) + ' contre ' + TeamName(Id1);
    BannerC := C_YELLOW; BannerT := 60;
  End;
  Msg := TeamName(TeamId[1 - HomeT]) + ' en visite chez ' + TeamName(TeamId[HomeT]) + ' (' + TArena[TeamId[HomeT]] + ').';
  PanelDirty := 1;
End;

{ ==================================================================== }
{ Fin du match : trois etoiles, saison                                  }
{ ==================================================================== }

Procedure ThreeStars;
Var P, K, T, V, G, Best, Bv : LongInt; Sc : Array[0..23] Of LongInt; Used : Array[0..23] Of LongInt;
Begin
  For K := 0 To 23 Do
  Begin
    T := K Div NRos; G := TeamId[T] * NRos + K Mod NRos;
    If (K Mod NRos) < 2 Then
    Begin
      V := -1000;
      If G = GoalieG[T] Then
      Begin
        V := Saves[T] * 2 + Ord(Score[1 - T] = 0) * 40 + Ord(Winner = T) * 10 - Score[1 - T] * 8;
      End;
    End
    Else V := MG[G] * 30 + MA[G] * 20 + MS[G] * 2 + Ord(Winner = T) * 4 - MPim[G];
    Sc[K] := V; Used[K] := 0;
  End;
  For P := 0 To 2 Do
  Begin
    Best := -1; Bv := -100000;
    For K := 0 To 23 Do
      If (Used[K] = 0) And (Sc[K] > Bv) Then
      Begin
        Bv := Sc[K]; Best := K;
      End;
    If Best < 0 Then Break;
    Used[Best] := 1;
    Star[P] := TeamId[Best Div NRos] * NRos + Best Mod NRos;
  End;
End;

{ ajoute le match joue aux statistiques de la saison }
Procedure AddMatchStats;
Var T, K, G, Gk, Ga : LongInt;
Begin
  For T := 0 To 1 Do
  Begin
    For K := 0 To NRos - 1 Do
    Begin
      G := TeamId[T] * NRos + K;
      If (K < 2) And (G <> GoalieG[T]) Then Continue;
      Inc(SGP[G]);
      SG[G] := SG[G] + MG[G]; SA[G] := SA[G] + MA[G]; SPim[G] := SPim[G] + MPim[G]; SShots[G] := SShots[G] + MS[G];
    End;
    Gk := GoalieG[T];
    Ga := Score[1 - T];
    If InSO And (Winner = 1 - T) Then Dec(Ga);
    GGA[Gk] := GGA[Gk] + Ga; GSV[Gk] := GSV[Gk] + Saves[T];
    If Winner = T Then Inc(GWin[Gk]);
    If Ga = 0 Then Inc(GSO[Gk]);
  End;
End;

Procedure MatchDone;
Var Gh, Ga, X, H, A, S : LongInt;
Begin
  ThreeStars;
  RndMsg := '';
  If Period >= 5 Then X := 2 Else If Period = 4 Then X := 1 Else X := 0;
  If InSO Then X := 2 Else If Period >= 4 Then X := 1;
  H := TeamId[HomeT]; A := TeamId[1 - HomeT];
  Gh := Score[HomeT]; Ga := Score[1 - HomeT];
  If (GameType = G_SEASON) And (SeasOn <> 0) And (CurGame >= 0) And (SPhase = 0) Then
  Begin
    ResH[CurGame] := Gh; ResA[CurGame] := Ga; ResX[CurGame] := X;
    StandAdd(H, A, Gh, Ga, X);
    AddMatchStats;
    SimRound(SRound, CurGame);
    RoundDone;
    CurGame := -1;
    SaveSeason;
  End
  Else If (GameType = G_PLAYOFF) And (SeasOn <> 0) And (CurSer >= 0) Then
  Begin
    SerResult(CurSer, H, Gh, Ga);
    S := CurSer;
    PlayoffDay(S);
    PlayoffAdvance;
    CurSer := -1;
    SaveSeason;
  End;
  If (TestMode = 0) And (Winner >= 0) Then
  Begin
    If (Winner = HomeT) Or (GameType = G_DEMO) Or ((NetHk = 0) And (Winner = Human)) Then GoalSongT := -60;
  End;
End;

{ ==================================================================== }
{ Ceremonie d'avant-match et entracte                                   }
{ ==================================================================== }

Var
  IntroPh, IntroT, IntroT0, Dark, MasOn, MasX, MasY, MasWave, MasStep, Card, CardN, CardT0, SpotP : LongInt;
  SpX, SpY, SpR : Array[0..2] Of LongInt;
  NSpot : LongInt;
  InterLen, ZamOn, NWet : LongInt;
  WetX, WetY : Array[0..95] Of LongInt;

{ sinus (x1000) d'un angle en 256e de tour }
Function ISin(A : LongInt) : LongInt;
Const Q : Array[0..16] Of LongInt = (0, 98, 195, 290, 383, 471, 556, 634, 707, 773, 831, 882, 924, 957, 981, 995, 1000);
Var B, R : LongInt;
Begin
  A := A And 255;
  B := A And 63;
  Case A Shr 6 Of
    0 : R := Q[B Div 4] + (Q[MinL(B Div 4 + 1, 16)] - Q[B Div 4]) * (B Mod 4) Div 4;
    1 : R := Q[(64 - B) Div 4] + (Q[MinL((64 - B) Div 4 + 1, 16)] - Q[(64 - B) Div 4]) * ((64 - B) Mod 4) Div 4;
    2 : R := -(Q[B Div 4] + (Q[MinL(B Div 4 + 1, 16)] - Q[B Div 4]) * (B Mod 4) Div 4);
  Else
    R := -(Q[(64 - B) Div 4] + (Q[MinL((64 - B) Div 4 + 1, 16)] - Q[(64 - B) Div 4]) * ((64 - B) Mod 4) Div 4);
  End;
  ISin := R;
End;

Function ICos(A : LongInt) : LongInt;
Begin
  ICos := ISin(A + 64);
End;

{ place de l'alignement de depart presente (0 G, 1-2 D, 3 C, 4-5 ailiers) }
Function StarterSlot(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : StarterSlot := 0;
    1 : StarterSlot := 1;
    2 : StarterSlot := 2;
    3 : StarterSlot := 3;
    4 : StarterSlot := 4;
  Else
    StarterSlot := 5;
  End;
End;

{ place sur la ligne bleue pendant la presentation }
Procedure BluePos(P : LongInt; Var X, Y : LongInt);
Var T, S : LongInt;
Begin
  T := TeamOf(P); S := SlotOf(P);
  X := WX(T, FxBlueOwn - 8);
  Y := CYf + (S * 2 - 5) * 7 * FT Div 2 * Side[T];
End;

Procedure IntroBegin;
Var P, X, Y : LongInt;
Begin
  State := S_INTRO; IntroPh := 0; IntroT := 0; IntroT0 := 0; Dark := 1; Card := -1; CardN := 0; SpotP := -1;
  MasOn := 1; MasWave := 0; MasStep := 0;
  BenchDoor(HomeT, MasX, MasY);
  MasY := MasY + 3 * FT;
  NSpot := 3;
  For P := 0 To NP - 1 Do
  Begin
    Act[P] := A_BENCH; ActT[P] := 0; Vx[P] := 0; Vy[P] := 0;
    BenchDoor(TeamOf(P), X, Y);
    Px[P] := X; Py[P] := Y + 2 * FT; TgX[P] := Px[P]; TgY[P] := Py[P]; TgS[P] := 0;
  End;
  Own := -1; Bx := CXf; By := CYf; Bz := 0; Bvx := 0; Bvy := 0;
  OfX[0] := CXf - 8 * FT; OfY[0] := Y1 - 3 * FT; OfX[1] := CXf + 8 * FT; OfY[1] := Y1 - 3 * FT;
  OfX[2] := CXf - 4 * FT; OfY[2] := Y1 - 3 * FT; OfX[3] := CXf + 4 * FT; OfY[3] := Y1 - 3 * FT;
  For P := 0 To NOF - 1 Do OfDir[P] := 0;
  Banner := 'Mesdames et messieurs...';
  Banner2 := 'bienvenue au ' + TArena[TeamId[HomeT]] + ' !';
  BannerC := C_YELLOW; BannerT := 110;
  Msg := 'C'#130'r'#130'monie d''avant-match (' + TArena[TeamId[HomeT]] + ', ' + TCity[TeamId[HomeT]] +
         ') : '#130'chap ou Entr'#130'e pour passer.';
  PlayMusic(MU_ENTRY);
  PlaySnd(SN_CHEER);
  PanelDirty := 1;
End;

{ fin de la ceremonie : la vraie mise au jeu }
Procedure IntroEnd;
Var P : LongInt;
Begin
  MusicStop;
  Dark := 0; MasOn := 0; Card := -1;
  For P := 0 To NP - 1 Do
  Begin
    Act[P] := A_NONE; ActT[P] := 0;
  End;
  Banner := ''; Banner2 := '';
  FaceX := CXf; FaceY := CYf;
  PrepareFace;
  FaceBy := 0;
  Banner := PeriodName; Banner2 := TeamName(TeamId[0]) + ' contre ' + TeamName(TeamId[1]);
  BannerC := C_YELLOW; BannerT := 60;
  Msg := 'Mise au jeu au centre : que le match commence !';
  PlaySnd(SN_WHISTLE);
  PanelDirty := 1;
End;

Procedure IntroSkip;
Begin
  If State = S_INTRO Then IntroEnd;
End;

Procedure MasGo(X, Y, Sp : LongInt);
Var D : LongInt;
Begin
  D := Dist(X - MasX, Y - MasY);
  If D <= Sp Then
  Begin
    MasX := X; MasY := Y;
  End
  Else
  Begin
    MasX := MasX + (X - MasX) Div 4 * Sp Div (D Div 4 + 1);
    MasY := MasY + (Y - MasY) Div 4 * Sp Div (D Div 4 + 1);
    Inc(MasStep);
  End;
End;

Procedure IntroStep;
Var P, T, K, X, Y, A, Hs, Vs, G, N : LongInt;
Begin
  Inc(IntroT);
  Hs := HomeT; Vs := 1 - HomeT;
  If (IntroT Mod 6) = 0 Then MasWave := 1 - MasWave;
  { projecteurs qui balaient la glace }
  For K := 0 To 2 Do
  Begin
    A := IntroT * (2 + K) + K * 85;
    SpX[K] := CXf + ISin(A) * (RPW * F * 36 Div 100) Div 1000;
    SpY[K] := CYf + ISin(A * 2 + 64) * (RPH * F * 30 Div 100) Div 1000;
    SpR[K] := 14 * FT;
  End;
  Case IntroPh Of
    0 :
      Begin
        { la mascotte entre et fait le tour du cercle central }
        If IntroT < 40 Then MasGo(CXf, CYf - 15 * FT, 900)
        Else
        Begin
          A := (IntroT - 40) * 3;
          MasGo(CXf + ISin(A) * 15 * FT Div 1000, CYf - ICos(A) * 15 * FT Div 1000, 1000);
        End;
        SpX[0] := MasX; SpY[0] := MasY; SpR[0] := 10 * FT;
        If IntroT >= 110 Then
        Begin
          IntroPh := 1; IntroT0 := IntroT;
          Banner := 'Voici les visiteurs...'; Banner2 := TeamFull(TeamId[Vs]) + ' !'; BannerC := C_WHITE; BannerT := 60;
          PlaySnd(SN_BOO);
        End;
      End;
    1 :
      Begin
        { les visiteurs sortent, puis l'equipe locale, un joueur a la fois }
        N := IntroT - IntroT0;
        For K := 0 To 5 Do
        Begin
          P := Vs * 6 + K;
          If (N = K * 4) And (Act[P] = A_BENCH) Then Act[P] := A_NONE;
          P := Hs * 6 + K;
          If (N = 50 + K * 12) And (Act[P] = A_BENCH) Then
          Begin
            Act[P] := A_NONE;
            If K = 0 Then
            Begin
              Banner := 'Et maintenant...'; Banner2 := 'vos ' + TNick[TeamId[Hs]] + ' !'; BannerC := C_YELLOW; BannerT := 70;
              PlayMusic(MU_CHARGE);
              PlaySnd(SN_CHEER);
            End;
          End;
        End;
        For P := 0 To NP - 1 Do
          If Act[P] <> A_BENCH Then
          Begin
            BluePos(P, X, Y);
            { l'equipe locale fait d'abord un tour de patinoire derriere la mascotte }
            If (TeamOf(P) = Hs) And (N < 120) Then
            Begin
              A := (N - 50 - SlotOf(P) * 12) * 3;
              X := CXf + ISin(A + 128) * 30 * FT Div 1000; Y := CYf - ICos(A + 128) * 22 * FT Div 1000;
            End;
            Goto_(P, X, Y, 90);
          End;
        If N > 50 Then
        Begin
          A := (N - 50) * 3;
          MasGo(CXf + ISin(A + 128) * 34 * FT Div 1000, CYf - ICos(A + 128) * 26 * FT Div 1000, 1100);
        End;
        SpX[0] := MasX; SpY[0] := MasY; SpR[0] := 10 * FT;
        If N > 160 Then
        Begin
          IntroPh := 2; IntroT0 := IntroT; Card := Vs; CardN := 0;
        End;
      End;
    2 :
      Begin
        { presentation des alignements partants : visiteurs puis locaux }
        N := IntroT - IntroT0;
        If N < 170 Then Card := Vs Else Card := Hs;
        If N >= 170 Then N := N - 170;
        K := (N - 24) Div 22;
        If (N >= 24) And ((N - 24) Mod 22 = 0) And (K <= 5) Then
        Begin
          CardN := K + 1;
          P := Card * 6 + StarterSlot(K);
          SpotP := P;
          G := Ros[P];
          Msg := PosName[G Mod NRos] + ', le num'#130'ro ' + IStr(PNum[G]) + ', ' + PName[G] + ' !';
          If Card = Hs Then PlaySnd(SN_CHEER);
          BluePos(P, X, Y);
          Goto_(P, X + Side[Card] * 3 * FT, Y, 40);
        End;
        If N < 24 Then CardN := 0;
        If (SpotP >= 0) Then
        Begin
          SpX[1] := Px[SpotP]; SpY[1] := Py[SpotP]; SpR[1] := 6 * FT;
        End;
        MasGo(CXf, CYf + 10 * FT, 600);
        If IntroT - IntroT0 >= 340 Then
        Begin
          IntroPh := 3; IntroT0 := IntroT; Card := -1; Dark := 0; SpotP := -1;
          For P := 0 To NP - 1 Do
          Begin
            BluePos(P, X, Y);
            Goto_(P, X, Y, 40);
          End;
          Banner := 'Hymne de la ligue'; Banner2 := 'Veuillez vous lever'; BannerC := C_WHITE; BannerT := 120;
          Msg := 'Hymne de la Ligue nationale de l''Arctique.';
          PlayMusic(MU_ANTHEM);
        End;
      End;
    3 :
      Begin
        { hymne : tout le monde immobile, face au drapeau (le haut de la patinoire) }
        For P := 0 To NP - 1 Do Dir[P] := 0;
        N := IntroT - IntroT0;
        MasGo(CXf, Y0 + 6 * FT, 500);
        If ((N > 60) And MusicDone And (N > 150)) Or (N > 520) Or ((MusKind = MU_NONE) And (N > 120)) Then
        Begin
          IntroPh := 4; IntroT0 := IntroT;
          Banner := 'Mise au jeu protocolaire'; Banner2 := TMascot[TeamId[Hs]] + ', ' + TMascotW[TeamId[Hs]];
          BannerC := C_YELLOW; BannerT := 80;
          PlaySnd(SN_CHEER);
        End;
      End;
  Else
    Begin
      { mise au jeu protocolaire : la mascotte laisse tomber la rondelle entre les deux capitaines }
      N := IntroT - IntroT0;
      MasGo(CXf, CYf - 3 * FT, 900);
      For T := 0 To 1 Do
      Begin
        P := T * 6 + 3;
        Goto_(P, CXf - Side[T] * 1300, CYf, 60);
      End;
      If N < 50 Then
      Begin
        Bx := MasX; By := MasY + 2 * FT; Bz := 4 * FT;
      End
      Else
      Begin
        Bx := CXf; By := CYf; Bz := 0;
        If N = 50 Then PlaySnd(SN_CHEER);
      End;
      If N > 90 Then IntroEnd;
    End;
  End;
  If State = S_INTRO Then MoveSkaters;
End;

{ ---------- entracte : la surfaceuse fait des tours ---------- }

Procedure InterStart;
Var P, S0, S1 : LongInt;
Begin
  If (TestMode <> 0) Or (InterOn = 0) Then
  Begin
    StartPeriod;
    Exit;
  End;
  State := S_INTER; InterT := 0; ZamOn := 1; NWet := 0;
  For P := 0 To NP - 1 Do
  Begin
    Act[P] := A_BENCH; ActT[P] := 0;
  End;
  Own := -1;
  If AutoAll <> 0 Then InterLen := 100 Else If NetHk <> 0 Then InterLen := 125 Else InterLen := 420;
  S0 := Shots[0]; S1 := Shots[1];
  Banner := 'ENTRACTE';
  Banner2 := 'apr'#138's ' + IStr(Period) + ' p'#130'r. : ' + TeamTag(0) + ' ' + IStr(Score[0]) + ' - ' + TeamTag(1) + ' ' +
             IStr(Score[1]) + ' (tirs ' + IStr(S0) + '-' + IStr(S1) + ')';
  If Period >= 3 Then Banner2 := 'avant la prolongation : ' + TeamTag(0) + ' ' + IStr(Score[0]) + ' - ' + TeamTag(1) +
                                 ' ' + IStr(Score[1]);
  BannerC := C_YELLOW; BannerT := InterLen;
  Msg := 'Entracte : la surfaceuse refait la glace (Entr'#130'e ou '#130'chap pour reprendre).';
  ZamX := X0 + 30 * FT; ZamY := CYf; ZamDir := 0;
  PlayMusic(MU_INTER);
  PanelDirty := 1;
End;

Procedure InterEnd;
Var P : LongInt;
Begin
  MusicStop;
  ZamOn := 0; NWet := 0;
  For P := 0 To NP - 1 Do Act[P] := A_NONE;
  Banner := ''; Banner2 := '';
  StartPeriod;
End;

Procedure InterSkip;
Begin
  If State = S_INTER Then InterEnd;
End;

{ position de la surfaceuse (trajet en ovales de plus en plus petits) et glace mouillee }
Procedure ZamPos;
Var A, Rx, Ry, Lap, K : LongInt;
Begin
  Lap := InterT Div 160;
  A := InterT * 256 Div 160;
  Rx := RPW * F * (40 - Lap * 6) Div 100; Ry := RPH * F * (38 - Lap * 7) Div 100;
  If Rx < 20 * FT Then Rx := 20 * FT;
  If Ry < 8 * FT Then Ry := 8 * FT;
  ZamX := CXf - ICos(A) * (Rx Div 64) Div 1000 * 64;
  ZamY := CYf - ISin(A) * (Ry Div 64) Div 1000 * 64;
  ZamDir := DirOf(ISin(A) * (Rx Div 64) Div 1000, -ICos(A) * (Ry Div 64) Div 1000);
  If InterT Mod 3 = 0 Then
  Begin
    If NWet < 96 Then Inc(NWet);
    For K := NWet - 1 DownTo 1 Do
    Begin
      WetX[K] := WetX[K - 1]; WetY[K] := WetY[K - 1];
    End;
    WetX[0] := ZamX; WetY[0] := ZamY;
  End;
End;

Procedure InterStep;
Begin
  Inc(InterT);
  ZamPos;
  If InterT >= InterLen Then InterEnd;
End;

{ ==================================================================== }
{ Palette, images en memoire                                            }
{ ==================================================================== }

Const
  SbW = CWant; SbHt = 56;

Var
  Sb : Array[0..SbW * SbHt - 1] Of Byte;
  SbBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  OrdK, OrdI : Array[0..23] Of LongInt;
  LastPanel, LastBoard : LongInt;

Procedure SetPalAll(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
  A := LongInt(@SbBmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
  A := LongInt(@LgBmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

{ couleur I et sa copie assombrie (I + 128, hors des projecteurs) }
Procedure SetPal2(I, C : LongInt);
Begin
  SetPalAll(I, C);
  SetPalAll(I + 128, Darker(C, 30));
End;

Procedure BmiHead(A, W, H : LongInt);
Begin
  WrL(A, 16); WrL(A + 4, W); WrL(A + 8, H); WrW(A + 12, 1); WrW(A + 14, 8);
End;

Procedure InitBmi;
Var I : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  FillChar(SbBmi, SizeOf(SbBmi), 0);
  FillChar(LgBmi, SizeOf(LgBmi), 0);
  BmiHead(LongInt(@Bmi), VW, VH);
  BmiHead(LongInt(@SbBmi), SbW, SbHt);
  BmiHead(LongInt(@LgBmi), LgW, LgH);
  For I := 0 To 63 Do SetPal2(I, Pal[I]);
  For I := 64 To 127 Do SetPal2(I, $808080);
End;

{ logos des deux equipes pour le tableau d'affichage (44 x 44 chacun) }
Procedure BuildLogos;
Begin
  FillChar(Lg, SizeOf(Lg), C_BLACK);
  CvSet(1);
  DrawLogo(TeamId[0], 0, 0, 0, 44);
  DrawLogo(TeamId[1], 1, 48, 0, 44);
  CvSet(0);
End;

{ couleurs des equipes, patinoire (logo du centre), logos }
Procedure MatchVisuals;
Var I : LongInt;
Begin
  For I := 0 To 31 Do SetPal2(64 + I, TPal[I]);
  RenderRink;
  BuildLogos;
  CvSet(0);
  CamX := (WW - VW) Div 2; CamY := (WH - VH) Div 2;
  LastBoard := -1000;
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ==================================================================== }
{ Vue de la patinoire                                                   }
{ ==================================================================== }

Procedure UpdateCam;
Var Tx, Ty, Lx, Ly, D, Fx, Fy, Sp : LongInt;
Begin
  Lx := Clamp(Bvx * 10 Div F, -60, 60); Ly := Clamp(Bvy * 6 Div F, -30, 30);
  Fx := Bx; Fy := By - Bz Div 2;
  If Own >= 0 Then
  Begin
    Lx := Clamp(Vx[Own] * 24 Div F, -60, 60); Ly := Clamp(Vy[Own] * 12 Div F, -30, 30);
  End;
  Sp := 6;
  If State = S_INTRO Then
  Begin
    Lx := 0; Ly := 0; Sp := 10;
    If SpotP >= 0 Then
    Begin
      Fx := Px[SpotP]; Fy := Py[SpotP];
    End
    Else If (IntroPh <= 1) Or (IntroPh = 4) Then
    Begin
      Fx := MasX; Fy := MasY;
    End
    Else
    Begin
      Fx := CXf; Fy := CYf;
    End;
  End
  Else If State = S_INTER Then
  Begin
    Fx := ZamX; Fy := ZamY; Lx := 0; Ly := 0; Sp := 8;
  End
  Else If State = S_OVER Then
  Begin
    Lx := 0; Ly := 0; Sp := 12;
  End;
  Tx := Fx Div F + Lx - VW Div 2; Ty := Fy Div F + Ly - VH Div 2;
  D := Tx - CamX;
  If D <> 0 Then CamX := CamX + D Div Sp + Ord(D > 0) - Ord(D < 0);
  D := Ty - CamY;
  If D <> 0 Then CamY := CamY + D Div Sp + Ord(D > 0) - Ord(D < 0);
  CamX := Clamp(CamX, 0, WW - VW); CamY := Clamp(CamY, 0, WH - VH);
  CamL := CamX; CamT := CamY;
End;

{ la surfaceuse }
Procedure DrawZamboni(Sx, Sy : LongInt);
Var Hz : Boolean; Dx : LongInt;
Begin
  Hz := (ZamDir = 2) Or (ZamDir = 6) Or (ZamDir = 1) Or (ZamDir = 5) Or (ZamDir = 3) Or (ZamDir = 7);
  If (ZamDir = 0) Or (ZamDir = 4) Then Hz := False;
  VEll(Sx + 2, Sy + 1, 18, 5, C_SHADOW);
  If Hz Then
  Begin
    If DXv[ZamDir] >= 0 Then Dx := 1 Else Dx := -1;
    VRect(Sx - 16, Sy - 14, Sx + 16, Sy - 2, C_WHITE);
    VRect(Sx - 16, Sy - 6, Sx + 16, Sy - 4, C_SKY);
    { reservoir et conditionneur a l'arriere }
    VRect(Sx - Dx * 18 - 2, Sy - 8, Sx - Dx * 15 + 2, Sy, C_GRAY);
    { cabine et conducteur a l'avant }
    VRect(Sx + Dx * 6 - 4, Sy - 22, Sx + Dx * 6 + 4, Sy - 14, C_GLASS);
    VEll(Sx + Dx * 6, Sy - 18, 2, 2, C_SKIN1);
    VRect(Sx + Dx * 6 - 2, Sy - 21, Sx + Dx * 6 + 2, Sy - 20, C_RED);
    VEll(Sx - 10, Sy - 1, 3, 2, C_BLACK); VEll(Sx + 10, Sy - 1, 3, 2, C_BLACK);
    VText(Sx - 12, Sy - 15, 'LNA', C_NAVY);
  End
  Else
  Begin
    VRect(Sx - 9, Sy - 24, Sx + 9, Sy - 2, C_WHITE);
    VRect(Sx - 9, Sy - 14, Sx + 9, Sy - 12, C_SKY);
    VRect(Sx - 11, Sy - 3, Sx + 11, Sy, C_GRAY);
    VRect(Sx - 4, Sy - 28, Sx + 4, Sy - 22, C_GLASS);
    VEll(Sx, Sy - 25, 2, 2, C_SKIN1);
    VEll(Sx - 9, Sy - 8, 2, 3, C_BLACK); VEll(Sx + 9, Sy - 8, 2, 3, C_BLACK);
  End;
End;

{ fleche : joueur controle (triangle jaune au-dessus de la tete) }
Procedure DrawMark(P, C : LongInt);
Var Sx, Sy : LongInt;
Begin
  If (P < 0) Or Not Active(P) Then Exit;
  Sx := Px[P] Div F - CamL; Sy := Py[P] Div F - CamT - 25;
  VHLine(Sx - 4, Sx + 4, Sy - 1, C_BLACK);
  VHLine(Sx - 3, Sx + 3, Sy, C);
  VHLine(Sx - 2, Sx + 2, Sy + 1, C);
  VHLine(Sx - 1, Sx + 1, Sy + 2, C);
  VPix(Sx, Sy + 3, C);
End;

{ carton de presentation : grand logo, alignement partant }
Procedure DrawCard;
Var T, Id, K, P, G, C, X, Y : LongInt; S : String;
Begin
  T := Card; Id := TeamId[T];
  VRect(14, 12, VW - 15, VH - 13, C_HUD);
  VRect(14, 12, VW - 15, 13, C_GOLD); VRect(14, VH - 14, VW - 15, VH - 13, C_GOLD);
  VRect(14, 12, 15, VH - 13, C_GOLD); VRect(VW - 16, 12, VW - 15, VH - 13, C_GOLD);
  CvSet(0);
  DrawLogo(Id, T, 30, 40, 130);
  If T = HomeT Then S := 'L'''#130'quipe locale' Else S := 'L'''#130'quipe visiteuse';
  VTextS(30, 20, S, C_LGRAY);
  VTextS(30, 182, TCity[Id], C_WHITE);
  VBig(30, 200, TNick[Id], C_YELLOW);
  VTextS(30, 240, TArena[Id] + ' - ' + TRegion[Id], C_LGRAY);
  X := 300; Y := 34;
  VTextS(X, Y, 'Alignement partant', C_GOLD);
  For K := 0 To 5 Do
  Begin
    P := T * 6 + StarterSlot(K);
    G := Ros[P];
    If K < CardN Then C := C_WHITE Else C := C_DGRAY;
    If K = CardN - 1 Then C := C_YELLOW;
    S := PadR(PosAbbr[G Mod NRos], 3) + PadL(IStr(PNum[G]), 2) + '  ' + PName[G];
    If K < CardN Then VTextS(X, Y + 28 + K * 30, S, C) Else VText(X, Y + 28 + K * 30, S, C);
    If (K < CardN) And (PStar[G] >= 5) Then VTextS(X + Length(S) * 8 + 8, Y + 28 + K * 30, Chr(15), C_GOLD);
  End;
  VTextS(X, Y + 26 + 6 * 30, Chr(15) + ' vedette de la ligue', C_GOLD);
  VTextS(X, VH - 40, 'Mascotte : ' + TMascot[Id], C_LGRAY);
End;

Procedure Darken;
Var Y, X, B, K, Dy, W : LongInt; L, R : Array[0..2] Of LongInt;
Begin
  For Y := 0 To VH - 1 Do
  Begin
    For K := 0 To 2 Do
    Begin
      L[K] := 1; R[K] := 0;
      If K < NSpot Then
      Begin
        Dy := Y - (SpY[K] Div F - CamT);
        W := SpR[K] Div F;
        If Abs(Dy) < W Then
        Begin
          W := ISqrt(W * W - Dy * Dy);
          L[K] := SpX[K] Div F - CamL - W; R[K] := SpX[K] Div F - CamL + W;
        End;
      End;
    End;
    B := (VH - 1 - Y) * VW;
    For X := 0 To VW - 1 Do
      If Not (((X >= L[0]) And (X <= R[0])) Or ((X >= L[1]) And (X <= R[1])) Or ((X >= L[2]) And (X <= R[2]))) Then
        Fb[B + X] := Fb[B + X] Or 128;
  End;
End;

Procedure DrawHud;
Var T, K, X, C, W, Sx, Sy : LongInt;
Begin
  { tirs de barrage : pastilles des essais }
  If InSO Then
  Begin
    VRect(VW - 140, 4, VW - 5, 43, C_HUD);
    For T := 0 To 1 Do
    Begin
      VText(VW - 136, 5 + T * 19, TAbbr[TeamId[T]], C_HUDT);
      For K := 0 To MaxL(2, MaxL(SOTaken[0], SOTaken[1]) - 1) Do
      Begin
        If K > 9 Then Break;
        X := VW - 104 + K * 9;
        If K >= SOTaken[T] Then C := C_GRAY Else If SORes[T, K] = 1 Then C := C_GREEN Else C := C_RED;
        VEll(X, 13 + T * 19, 3, 3, C);
      End;
    End;
  End;
  { force du tir en preparation }
  If (Charging <> 0) And (Ctl >= 0) And (AutoAll = 0) Then
    If Active(Ctl) Then
    Begin
      Sx := Px[Ctl] Div F - CamL; Sy := Py[Ctl] Div F - CamT - 34;
      W := ShootPow * 24 Div 100;
      VRect(Sx - 13, Sy - 1, Sx + 12, Sy + 3, C_BLACK);
      If ShootPow > 85 Then C := C_BRED Else C := C_YELLOW;
      VRect(Sx - 12, Sy, Sx - 12 + W, Sy + 2, C);
    End;
  { penalite differee : bras leve et message }
  If (DelT >= 0) And (State = S_PLAY) Then
  Begin
    VRect(4, 4, 4 + 25 * 8 + 6, 22, C_HUD);
    VText(7, 5, 'P'#130'nalit'#130' diff'#130'r'#130'e : ' + TAbbr[TeamId[DelT]], C_ORANGE);
  End;
End;

Procedure DrawBanner;
Var W, X, Y : LongInt;
Begin
  If (Paused <> 0) And (PadAsk <> 0) Then
  Begin
    W := 15 * 16; X := (VW - W) Div 2; Y := VH Div 2 - 46;
    VRect(X - 10, Y - 6, X + W + 10, Y + 36, C_HUD);
    VBig(X, Y, 'NOUVEAU MATCH ?', C_YELLOW);
    W := 39 * 8; X := (VW - W) Div 2;
    VRect(X - 6, Y + 44, X + W + 6, Y + 63, C_HUD);
    VText(X, Y + 46, 'A ou Affichage : oui    B ou Menu : non', C_HUDT);
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    W := 5 * 16; X := (VW - W) Div 2; Y := VH Div 2 - 20;
    VRect(X - 10, Y - 6, X + W + 10, Y + 36, C_HUD);
    VBig(X, Y, 'PAUSE', C_YELLOW);
    If PadSub <> '' Then
    Begin
      W := Length(PadSub) * 8; X := (VW - W) Div 2;
      VRect(X - 6, Y + 44, X + W + 6, Y + 63, C_HUD);
      VText(X, Y + 46, PadSub, C_RED);
    End;
    Exit;
  End;
  If (BannerT <= 0) Or (Banner = '') Or (Card >= 0) Then Exit;
  W := Length(Banner) * 16;
  If W > VW - 24 Then W := VW - 24;
  X := (VW - W) Div 2; Y := VH Div 2 - 46;
  If State = S_INTRO Then Y := 24;
  VRect(X - 10, Y - 6, X + W + 10, Y + 36, C_HUD);
  VRect(X - 10, Y + 37, X + W + 10, Y + 37, C_BLACK);
  VBig(X, Y, Copy(Banner, 1, (VW - 24) Div 16), BannerC);
  If Banner2 <> '' Then
  Begin
    W := Length(Banner2) * 8;
    If W > VW - 12 Then W := VW - 12;
    X := (VW - W) Div 2;
    VRect(X - 6, Y + 44, X + W + 6, Y + 63, C_HUD);
    VText(X, Y + 46, Copy(Banner2, 1, (VW - 12) Div 8), C_HUDT);
  End;
End;

Procedure RenderView;
Var Y, N, K, J, Kk, Ki, P, Sx, Sy, X, B, C : LongInt;
Begin
  For Y := 0 To VH - 1 Do Move(Rink[(CamT + Y) * WW + CamL], Fb[(VH - 1 - Y) * VW], VW);
  { glace mouillee derriere la surfaceuse }
  If (State = S_INTER) And (NWet > 0) Then
    For K := 0 To NWet - 1 Do
    Begin
      Sx := WetX[K] Div F - CamL; Sy := WetY[K] Div F - CamT;
      For Y := Sy - 5 To Sy + 5 Do
      Begin
        If (Y < 0) Or (Y >= VH) Then Continue;
        B := (VH - 1 - Y) * VW;
        For X := Sx - 13 To Sx + 13 Do
          If (X >= 0) And (X < VW) Then
          Begin
            C := Fb[B + X];
            If (C = C_ICE1) Or (C = C_ICE2) Or (C = C_ICE3) Then Fb[B + X] := C_WET;
          End;
      End;
    End;
  { chapeaux lances sur la glace (tour du chapeau) }
  If (HatN > 0) And (State = S_STOP) Then
    For K := 0 To HatN - 1 Do
    Begin
      Sx := HatX[K] Div F - CamL; Sy := HatY[K] Div F - CamT;
      VEll(Sx, Sy, 4, 2, C_DGRAY + HatC[K] Mod 2);
      VEll(Sx, Sy - 2, 2, 2, C_BLACK);
    End;
  If State = S_FACE Then HatN := 0;
  { objets tries de haut en bas : joueurs (0..11), officiels (12..15), rondelle (16), mascotte (17), surfaceuse (18) }
  N := 0;
  For P := 0 To NP + NOF + 2 Do
  Begin
    If (P < NP) And ((OnIce[P] = 0) Or (Act[P] = A_BENCH)) Then Continue;
    If (P >= NP) And (P < NP + NOF) And (State = S_INTER) Then Continue;
    If (P = NP + NOF) And ((State = S_INTER) Or (Own >= 0) And (State <> S_FACE)) Then Continue;
    If (P = NP + NOF + 1) And ((State <> S_INTRO) Or (MasOn = 0)) Then Continue;
    If (P = NP + NOF + 2) And (State <> S_INTER) Then Continue;
    If P < NP Then Kk := Py[P]
    Else If P < NP + NOF Then Kk := OfY[P - NP]
    Else If P = NP + NOF Then Kk := By + 100
    Else If P = NP + NOF + 1 Then Kk := MasY
    Else Kk := ZamY;
    K := N;
    While (K > 0) And (OrdK[K - 1] > Kk) Do
    Begin
      OrdK[K] := OrdK[K - 1]; OrdI[K] := OrdI[K - 1];
      Dec(K);
    End;
    OrdK[K] := Kk; OrdI[K] := P;
    Inc(N);
  End;
  CvSet(0);
  For J := 0 To N - 1 Do
  Begin
    Ki := OrdI[J];
    If Ki < NP Then
    Begin
      Sx := Px[Ki] Div F - CamL; Sy := Py[Ki] Div F - CamT;
      If (Sx > -20) And (Sx < VW + 20) And (Sy > -6) And (Sy < VH + 30) Then
        If IsGoalie(Ki) Then DrawGoalie(Ki, Sx, Sy) Else DrawSkater(Ki, Sx, Sy);
      { la rondelle portee est dessinee avec son porteur }
      If Ki = Own Then DrawPuck;
    End
    Else If Ki < NP + NOF Then
    Begin
      Sx := OfX[Ki - NP] Div F - CamL; Sy := OfY[Ki - NP] Div F - CamT;
      If (Sx > -20) And (Sx < VW + 20) And (Sy > -6) And (Sy < VH + 30) Then DrawOfficial(Ki - NP, Sx, Sy);
    End
    Else If Ki = NP + NOF Then DrawPuck
    Else If Ki = NP + NOF + 1 Then
    Begin
      Sx := MasX Div F - CamL; Sy := MasY Div F - CamT;
      If (Sx > -40) And (Sx < VW + 40) And (Sy > -6) And (Sy < VH + 50) Then
      Begin
        VEll(Sx + 2, Sy, 9, 3, C_SHADOW);
        DrawMascot(TeamId[HomeT], HomeT, Sx, Sy, 36, MasWave, MasStep Div 3);
      End;
    End
    Else DrawZamboni(ZamX Div F - CamL, ZamY Div F - CamT);
  End;
  DrawGoalFrames;
  If (State = S_INTRO) And (Dark <> 0) Then Darken;
  If State = S_INTRO Then
  Begin
    If Card >= 0 Then DrawCard;
    VRect(VW - 228, VH - 20, VW - 4, VH - 4, C_HUD);
    VText(VW - 224, VH - 19, #130'chap : passer la c'#130'r'#130'monie', C_HUDT);
  End;
  If (AutoAll = 0) And (State <> S_OVER) And (State <> S_INTRO) And (State <> S_INTER) Then
  Begin
    DrawMark(Ctl, C_YELLOW);
    If NetHk <> 0 Then DrawMark(CtxCtl[1 - Human], C_SKY);
  End;
  DrawHud;
  DrawBanner;
End;

{ ==================================================================== }
{ Tableau d'affichage (image Sb) et fenetre PM                          }
{ ==================================================================== }

Procedure SbRect(Xa, Ya, Xb, Yb, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If Xa < 0 Then Xa := 0;
  If Ya < 0 Then Ya := 0;
  If Xb > SbW - 1 Then Xb := SbW - 1;
  If Yb > SbHt - 1 Then Yb := SbHt - 1;
  For Y := Ya To Yb Do
  Begin
    B := (SbHt - 1 - Y) * SbW;
    For X := Xa To Xb Do Sb[B + X] := C;
  End;
End;

Procedure SbText(X, Y : LongInt; S : String; C : LongInt);
Var I, R, B, K, Xx, Yy : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      Yy := Y + R;
      If (Yy < 0) Or (Yy >= SbHt) Then Continue;
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Xx := X + (I - 1) * 8 + K;
          If (Xx >= 0) And (Xx < SbW) Then Sb[(SbHt - 1 - Yy) * SbW + Xx] := C;
        End;
    End;
End;

Procedure SbTextR(X, Y : LongInt; S : String; C : LongInt);
Begin
  SbText(X - Length(S) * 8, Y, S, C);
End;

{ chiffres agrandis (2 x en largeur, 2 x en hauteur) avec un halo }
Procedure SbBig(X, Y : LongInt; S : String; C, Halo : LongInt);
Var I, R, B, K, Xx, Yy : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Xx := X + (I - 1) * 16 + K * 2; Yy := Y + R * 2;
          If Halo >= 0 Then SbRect(Xx + 1, Yy + 1, Xx + 2, Yy + 2, Halo);
          SbRect(Xx, Yy, Xx + 1, Yy + 1, C);
        End;
    End;
End;

{ copie d'un logo (44 x 44) de Lg dans le tableau }
Procedure SbLogo(Slot, X, Y : LongInt);
Var R, K, C : LongInt;
Begin
  For R := 0 To LgH - 1 Do
    For K := 0 To 43 Do
    Begin
      C := Lg[(LgH - 1 - R) * LgW + Slot * 48 + K];
      If (X + K < SbW) And (Y + R < SbHt) Then Sb[(SbHt - 1 - (Y + R)) * SbW + X + K] := C;
    End;
End;

Function PenStr(T : LongInt) : String;
Var S, K, Sc : LongInt;
Begin
  PenStr := '';
  If PenRun(T) = 0 Then Exit;
  S := MaxLongInt;
  For K := 0 To PenRun(T) - 1 Do S := MinL(S, PenLeft[T, K]);
  Sc := S * 1200 Div MaxL(PerLen, 1) + 1;
  PenStr := 'P'#130'n. ' + ClockStr(MinL(Sc, 120));
End;

Procedure DrawBoard;
Var T, Id, X, C, K : LongInt; S : String;
Begin
  FillChar(Sb, SizeOf(Sb), C_BLACK);
  SbRect(0, 0, SbW - 1, 1, C_GOLD); SbRect(0, SbHt - 2, SbW - 1, SbHt - 1, C_GOLD);
  SbRect(0, 0, 1, SbHt - 1, C_GOLD); SbRect(SbW - 2, 0, SbW - 1, SbHt - 1, C_GOLD);
  For T := 0 To 1 Do
  Begin
    Id := TeamId[T];
    If T = 0 Then X := 6 Else X := SbW - 50;
    SbLogo(T, X, 6);
    If T = 0 Then X := 53 Else X := SbW - 57;
    SbRect(X, 6, X + 1, 49, C_T + 16 * T + J_MAIN);
    SbRect(X + 2, 6, X + 3, 49, C_T + 16 * T + J_TRIM);
    If (AutoAll = 0) And ((T = Human) Or (NetHk <> 0)) Then C := C_YELLOW Else C := C_WHITE;
    If T = 0 Then
    Begin
      SbText(60, 4, TCity[Id], C);
      SbText(60, 20, Copy(TNick[Id], 1, 20), C_LGRAY);
      SbText(60, 36, 'Tirs ' + IStr(Shots[T]), C_SKY);
      S := PenStr(T);
      If S <> '' Then SbText(60 + 8 * 8, 36, S, C_ORANGE)
      Else If Pulled[T] <> 0 Then SbText(60 + 8 * 8, 36, 'Filet d'#130'sert', C_ORANGE);
      SbBig(236, 8, IStr(Score[T]), C_WHITE, C_DGRAY);
    End
    Else
    Begin
      SbTextR(SbW - 61, 4, TCity[Id], C);
      SbTextR(SbW - 61, 20, Copy(TNick[Id], 1, 20), C_LGRAY);
      SbTextR(SbW - 61, 36, 'Tirs ' + IStr(Shots[T]), C_SKY);
      S := PenStr(T);
      If S <> '' Then SbTextR(SbW - 61 - 8 * 8, 36, S, C_ORANGE)
      Else If Pulled[T] <> 0 Then SbTextR(SbW - 61 - 8 * 8, 36, 'Filet d'#130'sert', C_ORANGE);
      S := IStr(Score[T]);
      SbBig(SbW - 236 - Length(S) * 16, 8, S, C_WHITE, C_DGRAY);
    End;
  End;
  { chronometre (temps qui reste) et periode }
  If State = S_OVER Then S := 'FINAL'
  Else If InSO Then S := 'T.B.'
  Else If State = S_INTRO Then S := ClockStr(PerSec)
  Else If State = S_INTER Then S := ClockStr(PerSec)
  Else S := ClockStr(SecLeft);
  If Length(S) < 5 Then S := ' ' + S;
  SbRect(SbW Div 2 - 46, 4, SbW Div 2 + 45, 39, C_DGRAY);
  SbRect(SbW Div 2 - 44, 6, SbW Div 2 + 43, 37, C_BLACK);
  SbBig(SbW Div 2 - 40, 6, S, C_YELLOW, -1);
  S := PeriodName;
  If InSO Then S := 'Tirs de barrage ' + IStr(SOScore[0]) + '-' + IStr(SOScore[1]);
  If (State = S_PLAY) Or (State = S_STOP) Or (State = S_FACE) Then
  Begin
    K := Skaters(0) - Skaters(1);
    If (K <> 0) And Not InSO And (DelT < 0) Then
    Begin
      If K > 0 Then S := 'Avantage ' + TAbbr[TeamId[0]] Else S := 'Avantage ' + TAbbr[TeamId[1]];
      S := S + ' (' + IStr(Skaters(0)) + ' c. ' + IStr(Skaters(1)) + ')';
    End;
  End;
  SbText((SbW - Length(S) * 8) Div 2, 39, S, C_WHITE);
End;

Procedure BlitBoard(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := 0; P[1] := CH - SbHt; P[2] := SbW; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := SbW; P[7] := SbHt;
  Dummy := GpiDrawBits(H, LongInt(@Sb), LongInt(@SbBmi), 4, LongInt(@P), $CC, 0);
End;

Procedure FBar(X1_, Y1_, X2_, Y2_, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2_ < X1_) Or (Y2_ < Y1_) Then Exit;
  Rc[0] := X1_; Rc[1] := CH - 1 - Y2_; Rc[2] := X2_ + 1; Rc[3] := CH - Y1_;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1_, Y1_, X2_, Y2_, Lt, Dk : LongInt);
Begin
  FBar(X1_, Y1_, X2_, Y1_, Lt); FBar(X1_, Y1_, X1_, Y2_, Lt);
  FBar(X1_, Y2_, X2_, Y2_, Dk); FBar(X2_, Y1_, X2_, Y2_, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure OutR(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  OutTxt(X - Length(S) * 8, Y, S, Fg, Bg);
End;

Procedure BlitView(H : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := OX; P[1] := CH - OY - VH; P[2] := OX + VW; P[3] := CH - OY;
  P[4] := 0; P[5] := 0; P[6] := VW; P[7] := VH;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

Function ModeStr : String;
Var S : String;
Begin
  If NetHk <> 0 Then S := 'En ligne contre ' + OppName
  Else If AutoAll <> 0 Then S := 'D'#130'monstration'
  Else If GameType = G_SEASON Then S := 'Saison ' + IStr(SeasY) + ', match ' + IStr(MinL(SRound + 1, NRnd)) + '/' + IStr(NRnd)
  Else If GameType = G_PLAYOFF Then
  Begin
    If SPhase = 2 Then S := 'Finale de la Coupe' Else S := 'Demi-finale';
  End
  Else S := 'Match hors concours';
  ModeStr := S;
End;

{ ligne d'information : penalites, manette }
Procedure DrawInfo;
Var S, S2 : String; T, K, Sc : LongInt;
Begin
  FBar(OX - 2, IY, OX + VW + 1, IY + 16, CLR_PALEGRAY);
  S := '';
  For T := 0 To 1 Do
    For K := 0 To PenRun(T) - 1 Do
    Begin
      Sc := PenLeft[T, K] * 1200 Div MaxL(PerLen, 1) + 1;
      If S <> '' Then S := S + '   ';
      S := S + TAbbr[TeamId[T]] + ' n' + Chr(248) + IStr(PNum[PenG[T, K]]) + ' ' + ClockStr(MinL(Sc, 120));
    End;
  If S = '' Then S := ModeStr;
  OutTxt(OX, IY, Copy(S, 1, 50), CLR_DARKBLUE, CLR_PALEGRAY);
  S2 := '';
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then S2 := 'Manette : inactive'
    Else If PadConn <> 0 Then S2 := 'Manette ' + IStr(PadIdx + 1) + ' : pr'#136'te'
    Else S2 := 'Manette ' + IStr(PadIdx + 1) + ' : aucune';
  End
  Else
  Begin
    Case Level Of
      0 : S2 := 'Niveau : recrue';
      1 : S2 := 'Niveau : professionnel';
    Else
      S2 := 'Niveau : '#130'toile';
    End;
  End;
  OutR(OX + VW, IY, S2, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  If (NetHk <> 0) And (NetPh <> 0) Then
    OutTxt(8, CH - 19, 'En ligne contre ' + OppName + ' : le match va commencer...', CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + VW + 1, OY + VH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + VW, OY + VH, CLR_BLACK, CLR_PALEGRAY);
  UpdateCam;
  RenderView;
  BlitView(Hps);
  DrawBoard;
  BlitBoard(Hps);
  DrawInfo;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
  PanelDirty := 0; LastPanel := Tick; LastBoard := Tick;
End;

Procedure PanelOnly;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawInfo;
  DrawStatus;
  Dummy := WinReleasePS(Hps);
  PanelDirty := 0; LastPanel := Tick;
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ image : vue, tableau d'affichage (4 fois par seconde), informations si besoin }
Procedure ShowFrame;
Begin
  If Client = 0 Then Exit;
  UpdateCam;
  RenderView;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  BlitView(Hps);
  If (Tick - LastBoard >= 6) Or (Tick < LastBoard) Or (PanelDirty <> 0) Then
  Begin
    DrawBoard;
    BlitBoard(Hps);
    LastBoard := Tick;
  End;
  Dummy := WinReleasePS(Hps);
  If ((PanelDirty <> 0) And (Tick - LastPanel >= 4)) Or (Tick - LastPanel >= 25) Or (Tick < LastPanel) Then
    PanelOnly;
End;

{ ==================================================================== }
{ Match en ligne : l'hote calcule, l'invite envoie ses commandes        }
{ ==================================================================== }

Var
  MenuUp, MenuStale, WasActive, LastMs, AccMs, NetFace, NetShot, NetGoalK, NetSprint : LongInt;

Procedure PadPoll; Forward;

Procedure NetEnd(Why : String; Oc : LongInt);
Var Me : LongInt;
Begin
  Me := NetMe;
  If NetHk = 1 Then NetCtx(0);
  If Oc >= 0 Then NetClose(Oc, Score[Me]) Else NetClose(-1, 0);
  Online := 0; NetH := 0;
  NetHk := 0; Human := 0; Ctl := -1;
  MyTeam := NetSavT[0]; OppTeam := NetSavT[1];
  If State <> S_OVER Then
  Begin
    State := S_OVER; Own := -1; StopT := 0;
    If Oc = 1 Then
    Begin
      Winner := Me;
      Banner := 'VICTOIRE'; Banner2 := 'par forfait'; BannerC := C_YELLOW; BannerT := 1000000;
    End
    Else
    Begin
      Winner := -1;
      Banner := 'MATCH ARR'#144'T'#144; Banner2 := ''; BannerC := C_WHITE; BannerT := 1000000;
    End;
  End;
  Msg := Why;
  NetEndMsg := Why;
  PanelDirty := 1;
End;

Procedure NetBad(What : String);
Begin
  NetEnd('Trame incoh'#130'rente (' + What + ') re'#135'ue de ' + OppName + ' : le match s''arr'#136'te.', -1);
End;

Function ScoreStr : String;
Begin
  ScoreStr := TAbbr[TeamId[0]] + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' + TAbbr[TeamId[1]];
End;

{ fin normale (sirene finale) }
Procedure NetFinal;
Var Me, Oc : LongInt; S : String;
Begin
  Me := NetMe;
  If Winner = Me Then
  Begin
    Oc := 1; S := 'Vous gagnez !';
  End
  Else If Winner < 0 Then
  Begin
    Oc := 2; S := 'Match nul.';
  End
  Else
  Begin
    Oc := 0; S := 'Vous perdez.';
  End;
  NetEnd('Fin du match en ligne contre ' + OppName + ' : ' + ScoreStr + '. ' + S, Oc);
End;

{ hote : etat du match ('S', 250 octets) }
Procedure NetSendS;
Var P, K, O, T, V : LongInt;
Begin
  NetBuf[0] := Ord('S');
  NetBuf[1] := State; NetBuf[2] := Period; NetBuf[3] := Score[0] And 255; NetBuf[4] := Score[1] And 255;
  NetPut32(5, PerTick);
  If BannerT >= 255 Then NetBuf[9] := 255 Else NetBuf[9] := MaxL(BannerT, 0);
  NetBuf[10] := NetSndSeq And 255; NetBuf[11] := NetSndId And 255;
  NetBuf[12] := (CtxCtl[1] + 1) And 255; NetBuf[13] := (Ctl + 1) And 255; NetBuf[14] := (Own + 1) And 255;
  NetBuf[15] := (DelT + 1) And 3;
  NPut16(16, Bx Div 16); NPut16(18, By Div 16); NPut16(20, Bz Div 16);
  NPut16(22, Bvx); NPut16(24, Bvy); NPut16(26, Bvz);
  For K := 0 To 1 Do
  Begin
    NetBuf[28 + K] := Shots[K] And 255; NetBuf[30 + K] := Hits[K] And 255; NetBuf[32 + K] := FOW[K] And 255;
    NetBuf[34 + K] := PIM[K] And 255; NetBuf[36 + K] := PPG[K] And 255; NetBuf[38 + K] := PPOpp[K] And 255;
    NetBuf[40 + K] := Saves[K] And 255; NetBuf[42 + K] := (Pulled[K] And 3) Or ((NPen[K] And 7) Shl 2);
    NetBuf[46 + K] := SOScore[K] And 255; NetBuf[48 + K] := SOTaken[K] And 255;
    NetBuf[50 + K] := (FLine[K] And 1) Or ((DPair[K] And 1) Shl 1);
    V := 0;
    For O := 0 To 9 Do
      If SORes[K, O] = 1 Then V := V Or (1 Shl O);
    NPut16(70 + K * 2, V);
  End;
  For T := 0 To 1 Do
    For K := 0 To 1 Do
    Begin
      O := 52 + (T * 2 + K) * 4;
      NPut16(O, PenG[T, K]); NPut16(O + 2, PenLeft[T, K]);
    End;
  NetBuf[68] := (Winner + 1) And 255; NetBuf[69] := (Celebrate + 1) And 255;
  For K := 0 To NOF - 1 Do
  Begin
    O := 74 + K * 8;
    NPut16(O, OfX[K] Div 16); NPut16(O + 2, OfY[K] Div 16);
    NetBuf[O + 4] := OfDir[K] And 7; NetBuf[O + 5] := OfPh[K] And 255; NetBuf[O + 6] := MinL(MaxL(OfArm[K], 0), 255);
    NetBuf[O + 7] := 0;
  End;
  NPut16(44, InterT);
  For P := 0 To NP - 1 Do
  Begin
    O := 106 + P * 12;
    NPut16(O, Px[P] Div 16); NPut16(O + 2, Py[P] Div 16); NPut16(O + 4, Vx[P]); NPut16(O + 6, Vy[P]);
    NetBuf[O + 8] := Dir[P] And 7; NetBuf[O + 9] := Phase[P] And 255; NetBuf[O + 10] := Act[P] And 255;
    NetBuf[O + 11] := (OnIce[P] And 1) Or ((Ros[P] Mod NRos) Shl 1);
  End;
  NetPut(250);
End;

{ hote : bandeau, barre d'etat et buts ('T'), quand ils changent }
Procedure NetPutS(S : String);
Var J : LongInt;
Begin
  NetBuf[NetTN] := Length(S); Inc(NetTN);
  For J := 1 To Length(S) Do
  Begin
    NetBuf[NetTN] := Ord(S[J]); Inc(NetTN);
  End;
End;

Procedure NetSendT;
Var N, K, G : LongInt;
Begin
  If (Banner = NetBan) And (Banner2 = NetBan2) And (Msg = NetMsgS) And (BannerC = NetBanC) And (NGoals = NetGoals) Then
    Exit;
  NetBan := Banner; NetBan2 := Banner2; NetMsgS := Msg; NetBanC := BannerC; NetGoals := NGoals;
  NetBuf[0] := Ord('T'); NetBuf[1] := BannerC And 255;
  NetTN := 2;
  NetPutS(Banner); NetPutS(Banner2); NetPutS(Msg);
  N := NetTN;
  G := MinL(MaxL(NGoals, 0), 31);
  NetBuf[N] := G; Inc(N);
  For K := 0 To G - 1 Do
  Begin
    NetBuf[N] := GPer[K] And 255; NetBuf[N + 1] := (GTeam[K] And 1) Or ((GPP[K] And 7) Shl 1);
    NetBuf[N + 2] := GSec[K] And 255; NetBuf[N + 3] := (GSec[K] Shr 8) And 255;
    If GScr[K] < 0 Then NetBuf[N + 4] := 255 Else NetBuf[N + 4] := GScr[K] Mod NRos;
    If GA1[K] < 0 Then NetBuf[N + 5] := 255 Else NetBuf[N + 5] := GA1[K] Mod NRos;
    If GA2[K] < 0 Then NetBuf[N + 6] := 255 Else NetBuf[N + 6] := GA2[K] Mod NRos;
    N := N + 7;
  End;
  NetPut(N);
End;

{ options du match envoyees a l'invite }
Function NetOpts : LongInt;
Begin
  NetOpts := (OffsideOn And 1) Or ((IcingOn And 1) Shl 1) Or ((PenOn And 1) Shl 2) Or ((PullOn And 1) Shl 3);
End;

{ hote : debut du match (equipe de l'invite recue) }
Procedure NetBegin;
Begin
  If NetGotH = 0 Then NetGTeam := (MyTeam + 1) Mod NTeams;
  If NetGTeam = MyTeam Then NetGTeam := (MyTeam + 1) Mod NTeams;
  AutoAll := 0; Paused := 0;
  NewMatch(MyTeam, NetGTeam, 0, G_ONLINE);
  Human := 0;
  NetPh := 0; NetEndT := 0; NetSTick := 0;
  NetBan := #1; NetGoals := -1;
  NetBuf[0] := Ord('M');
  NetBuf[1] := TeamId[0]; NetBuf[2] := TeamId[1]; NetBuf[3] := HomeT; NetBuf[4] := PerMin; NetBuf[5] := Level;
  NetBuf[6] := NetOpts;
  NetPut(7);
  Redraw;
End;

{ invite : le match commence ('M') }
Procedure NetGotM(Var B : TNetB; N : LongInt);
Begin
  If (N <> 7) Or (B[1] >= NTeams) Or (B[2] >= NTeams) Or (B[1] = B[2]) Or (B[3] > 1) Or (B[4] < 1) Or (B[4] > 20) Or
     (B[5] > 2) Or (B[6] > 15) Then
  Begin
    NetBad('d'#130'but du match');
    Exit;
  End;
  PerMin := B[4]; Level := B[5];
  OffsideOn := B[6] And 1; IcingOn := (B[6] Shr 1) And 1; PenOn := (B[6] Shr 2) And 1; PullOn := (B[6] Shr 3) And 1;
  AutoAll := 0; Paused := 0;
  NewMatch(B[1], B[2], B[3], G_ONLINE);
  Human := 1; Ctl := -1;
  NetPh := 0; NetAge := 0; NetLastSeq := -1; NetSTick := 0;
  Msg := 'En ligne contre ' + OppName + ' : vous jouez avec ' + TeamName(B[2]) + ' (triangle jaune).';
  Redraw;
End;

{ invite : etat du match ('S') }
Procedure NetGotS(Var B : TNetB; N : LongInt);
Var P, O, K, V, Ch, T : LongInt;
Begin
  If (N <> 250) Or (B[1] > 5) Or (B[2] < 1) Or (B[2] > 30) Or (B[12] > NP) Or (B[13] > NP) Or (B[14] > NP) Or
     (B[15] > 2) Or ((B[68] > 2) And (B[68] <> 255)) Then
  Begin
    NetBad(#130'tat');
    Exit;
  End;
  For P := 0 To NP - 1 Do
  Begin
    O := 106 + P * 12;
    If (NGet16(B, O) < -200) Or (NGet16(B, O) > WW * 16 + 200) Or (NGet16(B, O + 2) < -200) Or
       (NGet16(B, O + 2) > WH * 16 + 200) Or (B[O + 8] > 7) Or (B[O + 10] > A_BENCH) Or ((B[O + 11] Shr 1) >= NRos) Then
    Begin
      NetBad('joueur');
      Exit;
    End;
  End;
  If (NGet16(B, 16) < -400) Or (NGet16(B, 16) > WW * 16 + 400) Or (NGet16(B, 18) < -400) Or
     (NGet16(B, 18) > WH * 16 + 400) Then
  Begin
    NetBad('rondelle');
    Exit;
  End;
  Ch := 0;
  If (State <> B[1]) Or (Period <> B[2]) Or (Score[0] <> B[3]) Or (Score[1] <> B[4]) Then Ch := 1;
  If (B[1] = S_INTER) And (State <> S_INTER) Then
  Begin
    NWet := 0; ZamOn := 1;
  End;
  State := B[1]; Period := B[2]; Score[0] := B[3]; Score[1] := B[4];
  PerTick := NetGet32(B, 5);
  If (PerTick < 0) Or (PerTick > 10000000) Then PerTick := 0;
  BannerT := B[9];
  If B[9] = 255 Then BannerT := 1000000;
  If B[10] <> NetLastSeq Then
  Begin
    If (NetLastSeq >= 0) And (B[11] < 16) Then PlaySnd(B[11]);
    NetLastSeq := B[10];
  End;
  Ctl := B[12] - 1; CtxCtl[0] := B[13] - 1; Own := B[14] - 1; DelT := B[15] - 1;
  Bx := NGet16(B, 16) * 16; By := NGet16(B, 18) * 16; Bz := NGet16(B, 20) * 16;
  Bvx := NGet16(B, 22); Bvy := NGet16(B, 24); Bvz := NGet16(B, 26);
  For K := 0 To 1 Do
  Begin
    V := B[28 + K] + B[34 + K] + (B[42 + K] And 3) + (B[42 + K] Shr 2) + B[46 + K] + B[48 + K];
    If V <> Shots[K] + PIM[K] + Pulled[K] + NPen[K] + SOScore[K] + SOTaken[K] Then Ch := 1;
    Shots[K] := B[28 + K]; Hits[K] := B[30 + K]; FOW[K] := B[32 + K]; PIM[K] := B[34 + K]; PPG[K] := B[36 + K];
    PPOpp[K] := B[38 + K]; Saves[K] := B[40 + K]; Pulled[K] := B[42 + K] And 3; NPen[K] := MinL(B[42 + K] Shr 2, 4);
    SOScore[K] := B[46 + K]; SOTaken[K] := B[48 + K];
    FLine[K] := B[50 + K] And 1; DPair[K] := (B[50 + K] Shr 1) And 1;
    V := NGet16(B, 70 + K * 2) And 1023;
    For O := 0 To 9 Do SORes[K, O] := (V Shr O) And 1;
  End;
  For T := 0 To 1 Do
    For K := 0 To 1 Do
    Begin
      O := 52 + (T * 2 + K) * 4;
      PenG[T, K] := Clamp(NGet16(B, O), 0, NPl - 1); PenLeft[T, K] := NGet16(B, O + 2);
    End;
  If B[68] = 255 Then Winner := -1 Else Winner := B[68] - 1;
  Celebrate := B[69] - 1;
  If (Celebrate < -1) Or (Celebrate >= NP) Then Celebrate := -1;
  For K := 0 To NOF - 1 Do
  Begin
    O := 74 + K * 8;
    OfX[K] := NGet16(B, O) * 16; OfY[K] := NGet16(B, O + 2) * 16;
    OfDir[K] := B[O + 4] And 7; OfPh[K] := B[O + 5]; OfArm[K] := B[O + 6];
  End;
  InterT := NGet16(B, 44);
  If InterT < 0 Then InterT := 0;
  For P := 0 To NP - 1 Do
  Begin
    O := 106 + P * 12;
    Px[P] := NGet16(B, O) * 16; Py[P] := NGet16(B, O + 2) * 16; Vx[P] := NGet16(B, O + 4); Vy[P] := NGet16(B, O + 6);
    Dir[P] := B[O + 8]; Phase[P] := B[O + 9]; Act[P] := B[O + 10];
    OnIce[P] := B[O + 11] And 1;
    Ros[P] := TeamId[TeamOf(P)] * NRos + (B[O + 11] Shr 1);
    Skin[P] := (Ros[P] * 7 + 1) Mod 5;
    If Skin[P] > 2 Then Skin[P] := 0;
    Hair[P] := Ros[P] Mod 3;
  End;
  NetAge := 0;
  If Ch <> 0 Then PanelDirty := 1;
  If State = S_OVER Then NetFinal;
End;

{ invite : bandeau, barre d'etat, buts ('T') }
Procedure NetGotT(Var B : TNetB; N : LongInt);
Var I, K, L, G, T : LongInt; S : Array[0..2] Of String;
Begin
  If N < 6 Then Begin NetBad('texte'); Exit; End;
  I := 2;
  For K := 0 To 2 Do
  Begin
    L := B[I]; Inc(I);
    If I + L > N Then Begin NetBad('texte'); Exit; End;
    S[K] := '';
    While L > 0 Do
    Begin
      If (B[I] >= 32) Then S[K] := S[K] + Chr(B[I]);
      Inc(I); Dec(L);
    End;
  End;
  If I >= N Then Begin NetBad('buts'); Exit; End;
  L := B[I]; Inc(I);
  If (L > 31) Or (I + L * 7 > N) Then Begin NetBad('buts'); Exit; End;
  Banner := S[0]; Banner2 := S[1]; Msg := S[2]; BannerC := B[1] And 127;
  NGoals := L;
  For K := 0 To NPl - 1 Do
  Begin
    MG[K] := 0; MA[K] := 0;
  End;
  For K := 0 To L - 1 Do
  Begin
    T := B[I + 1] And 1;
    GPer[K] := B[I]; GTeam[K] := T; GPP[K] := (B[I + 1] Shr 1) And 7;
    GSec[K] := B[I + 2] Or (B[I + 3] Shl 8);
    G := TeamId[T] * NRos;
    If B[I + 4] < NRos Then GScr[K] := G + B[I + 4] Else GScr[K] := -1;
    If B[I + 5] < NRos Then GA1[K] := G + B[I + 5] Else GA1[K] := -1;
    If B[I + 6] < NRos Then GA2[K] := G + B[I + 6] Else GA2[K] := -1;
    If GScr[K] >= 0 Then Inc(MG[GScr[K]]);
    If GA1[K] >= 0 Then Inc(MA[GA1[K]]);
    If GA2[K] >= 0 Then Inc(MA[GA2[K]]);
    I := I + 7;
  End;
  PanelDirty := 1;
End;

{ hote : commandes de l'invite ('I', 12 octets) }
Procedure NetGotI(Var B : TNetB; N : LongInt);
Var K, F : LongInt;
Begin
  If N <> 12 Then Begin NetBad('commandes'); Exit; End;
  For K := 0 To 3 Do CtxKey[1, K] := MinL(B[1 + K], 20);
  F := B[5];
  If (F And 1) <> 0 Then CtxSpace[1] := 2;
  If (F And 2) <> 0 Then CtxX[1] := 2;
  If (F And 4) <> 0 Then CtxCharg[1] := Clamp(B[6], 40, 100);
  If (F And 8) <> 0 Then CtxTab[1] := 1;
  If ((F And 16) <> 0) And (State = S_FACE) And (FaceKeyO = 0) Then FaceKeyO := MaxL(FaceT, 1);
  If (F And 32) <> 0 Then CtxSprint[1] := 4;
  If (F And 64) <> 0 Then CtxGoal[1] := 1;
  CtxPDX[1] := Clamp(NGet16(B, 7), -1000, 1000); CtxPDY[1] := Clamp(NGet16(B, 9), -1000, 1000);
  CtxPSp[1] := MinL(B[11], 100);
  NetPadT := 12;
End;

{ invite : mes commandes ('I') }
Procedure NetSendI(Force : Boolean);
Var K, F : LongInt;
Begin
  F := 0;
  If SpaceDown <> 0 Then Begin F := F Or 1; SpaceDown := 0; End;
  If XDown <> 0 Then Begin F := F Or 2; XDown := 0; End;
  If ShotReq > 0 Then F := F Or 4;
  If TabDown <> 0 Then Begin F := F Or 8; TabDown := 0; End;
  If NetFace <> 0 Then Begin F := F Or 16; NetFace := 0; End;
  If SprintT > 0 Then F := F Or 32;
  If GoalDown <> 0 Then Begin F := F Or 64; GoalDown := 0; End;
  If ((F And Not 32) = 0) And Not Force Then Exit;
  NetBuf[0] := Ord('I');
  For K := 0 To 3 Do NetBuf[1 + K] := MinL(MaxL(KeyT[K], 0), 255);
  NetBuf[5] := F; NetBuf[6] := MinL(MaxL(ShotReq, 0), 255);
  ShotReq := 0;
  NPut16(7, PadDX); NPut16(9, PadDY); NetBuf[11] := MinL(MaxL(PadSp, 0), 100);
  NetPut(12);
End;

{ trames recues (16 au plus par tic, jamais d'attente) }
Procedure NetRecv;
Var K, T, N : LongInt; B : TNetB;
Begin
  For K := 1 To 16 Do
  Begin
    If NetHk = 0 Then Exit;
    T := NetNext(B, N);
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetEnd('Connexion au serveur de jeux perdue : le match s''arr'#136'te.', -1);
      Exit;
    End;
    If T = NET_PEERLEFT Then
    Begin
      If (NetHk = 1) And (NetPh = 0) And (State = S_OVER) Then Continue;
      NetEnd(OppName + ' a quitt'#130' le match : vous gagnez par forfait.', 1);
      Exit;
    End;
    If (T <> NET_DATA) Or (N < 1) Then Continue;
    Case Chr(B[0]) Of
      'H' :
        If (NetHk = 1) And (NetPh = 1) And (N >= 2) Then
        Begin
          If (B[1] < NTeams) Then NetGTeam := B[1] Else NetGTeam := (MyTeam + 1) Mod NTeams;
          NetGotH := 1;
        End;
      'M' : If (NetHk = 2) And (NetPh = 1) Then NetGotM(B, N);
      'S' : If (NetHk = 2) And (NetPh = 0) Then NetGotS(B, N);
      'T' : If (NetHk = 2) And (NetPh = 0) Then NetGotT(B, N);
      'I' : If (NetHk = 1) And (NetPh = 0) Then NetGotI(B, N);
      'O' :
        Begin
          NetEnd(OppName + ' abandonne : vous gagnez le match en ligne !', 1);
          Exit;
        End;
    End;
  End;
End;

{ un pas (40 ms) de l'hote }
Procedure NetHostStep;
Var K : LongInt;
Begin
  For K := 0 To 3 Do
    If CtxKey[1, K] > 0 Then Dec(CtxKey[1, K]);
  If CtxSprint[1] > 0 Then Dec(CtxSprint[1]);
  If NetPadT > 0 Then
  Begin
    Dec(NetPadT);
    If NetPadT = 0 Then CtxPSp[1] := 0;
  End;
  If NetPh = 1 Then
  Begin
    Inc(NetWait);
    If (NetGotH <> 0) Or (NetWait > 125) Then NetBegin;
    Exit;
  End;
  GameStep;
  { fin : l'etat final part encore 2 s, puis le resultat }
  If State = S_OVER Then Inc(NetEndT);
  Inc(NetSTick);
  If (NetSTick And 1) = 0 Then
  Begin
    NetSendT;
    NetSendS;
  End;
  If NetEndT >= 50 Then NetFinal;
End;

{ un pas de l'invite : rien n'est calcule, les objets avancent selon leur
  vitesse en attendant l'etat suivant }
Procedure NetGuestStep;
Var P : LongInt;
Begin
  If NetPh = 1 Then Exit;
  Inc(Tick);
  If (BannerT > 0) And (BannerT < 1000000) Then Dec(BannerT);
  If NetAge < 3 Then
  Begin
    For P := 0 To NP - 1 Do
    Begin
      Px[P] := Px[P] + Vx[P]; Py[P] := Py[P] + Vy[P];
    End;
    If Own < 0 Then
    Begin
      Bx := Bx + Bvx; By := By + Bvy;
      If Bz + Bvz > 0 Then Bz := Bz + Bvz;
    End;
  End;
  If State = S_INTER Then
  Begin
    Inc(InterT);
    ZamPos;
  End;
  Inc(NetAge);
  Inc(NetSTick);
  NetSendI((NetSTick And 1) = 0);
End;

Procedure LocalInput; Forward;

Procedure NetTick;
Var K, Now, Steps, N, Cap : LongInt; Show : Boolean; S : String;
Begin
  If NetBusy <> 0 Then Exit;
  NetBusy := 1;
  Cap := WinQueryCapture(HWND_DESKTOP);
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  { le match continue meme si la fenetre n'est pas active ; il n'est alors pas dessine }
  Show := (Modal = 0) And (InDlg = 0) And (MenuUp = 0) And ((Cap = 0) Or (Cap = Client)) And
          (WinQueryActiveWindow(HWND_DESKTOP) = Frame);
  If Not Show Then
  Begin
    WasActive := 0;
    PadSp := 0;
  End
  Else
  Begin
    If WasActive = 0 Then
    Begin
      WasActive := 1;
      Redraw;
    End;
    PadPoll;
  End;
  Paused := 0; PadAsk := 0;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 5 Then Steps := 5;
  NetRecv;
  For N := 1 To Steps Do
  Begin
    If NetHk = 0 Then Break;
    LocalInput;
    If NetHk = 1 Then NetHostStep Else NetGuestStep;
  End;
  If Show And ((Steps > 0) Or (NetEndMsg <> '')) Then ShowFrame;
  NetBusy := 0;
  If NetEndMsg <> '' Then
  Begin
    S := NetEndMsg;
    NetEndMsg := '';
    PanelOnly;
    Modal := 1;
    Dummy := Ask(S, 'Hockey en ligne', MB_OK Or MB_INFORMATION);
    Modal := 0;
    LastMs := SndNow; AccMs := 0; WasActive := 0;
    Redraw;
  End;
End;

{ Jouer en ligne... }
Procedure NetStart;
Var Ok : Boolean;
Begin
  If NetHk <> 0 Then Exit;
  AutoAll := 0; Paused := 0; PadAsk := 0;
  MusicStop;
  Modal := 1;
  Ok := NetOpen('HOCKEY', 'Hockey');
  Modal := 0;
  LastMs := SndNow; AccMs := 0; WasActive := 0;
  If Not Ok Then
  Begin
    Redraw;
    Exit;
  End;
  NetHk := 1 + NetSlot;
  NetSavT[0] := MyTeam; NetSavT[1] := OppTeam;
  NetPh := 1; NetWait := 0; NetGotH := 0; NetLastSeq := -1; NetSndSeq := 0; NetTab := 0; NetSTick := 0;
  NetEndT := 0; NetPadT := 0; NetBusy := 0; NetEndMsg := ''; NetBan := #1; NetGoals := -1;
  Human := NetMe; Ctl := -1;
  SpaceDown := 0; XDown := 0; Charging := 0; ShootPow := 0; ShotReq := 0; TabDown := 0; GoalDown := 0;
  FaceKeyO := 0; NetFace := 0;
  CtxCharg[0] := 0; CtxCharg[1] := 0; CtxTab[0] := 0; CtxTab[1] := 0; CtxGoal[0] := 0; CtxGoal[1] := 0;
  CtxSpace[0] := 0; CtxSpace[1] := 0; CtxX[0] := 0; CtxX[1] := 0; CtxSprint[0] := 0; CtxSprint[1] := 0;
  NetBuf[0] := Ord('H'); NetBuf[1] := MyTeam;
  NetPut(2);
  State := S_OVER; Own := -1; StopT := 0;
  Banner := 'EN LIGNE'; Banner2 := 'Contre ' + OppName; BannerC := C_YELLOW; BannerT := 1000000;
  Msg := '';
  PanelDirty := 1;
  Redraw;
End;

{ commande qui quitte le match en ligne : demander d'abandonner }
Function LeaveOnline : Boolean;
Var A : LongInt;
Begin
  LeaveOnline := True;
  If NetHk = 0 Then Exit;
  Inc(InDlg);
  A := Ask('Un match en ligne contre ' + OppName + ' est en cours. L''abandonner (match perdu) ?',
           'Hockey en ligne', MB_YESNO Or MB_QUERY);
  Dec(InDlg);
  If NetHk = 0 Then Exit;
  If A <> MBID_YES Then
  Begin
    LeaveOnline := False;
    Exit;
  End;
  NetBuf[0] := Ord('O');
  NetPut(1);
  NetEnd('Match en ligne abandonn'#130'.', 0);
  NetEndMsg := '';
  LastMs := SndNow; AccMs := 0;
  Redraw;
End;

{ ==================================================================== }
{ Saisie locale (clavier, manette) a chaque pas                         }
{ ==================================================================== }

Var
  ChargeKb, ChargeT : LongInt;

Procedure ReleaseShot;
Begin
  ShotReq := Clamp(ShootPow, 40, 100);
  Charging := 0; ChargeT := 0; EnterT := 0;
End;

Procedure LocalInput;
Var K : LongInt;
Begin
  For K := 0 To 3 Do
    If KeyT[K] > 0 Then Dec(KeyT[K]);
  If SpaceT > 0 Then Dec(SpaceT);
  If XT > 0 Then Dec(XT);
  If SprintT > 0 Then Dec(SprintT);
  If Charging <> 0 Then
  Begin
    Inc(ChargeT);
    ShootPow := MinL(ShootPow + 2, 100);
    If ChargeKb <> 0 Then
    Begin
      If EnterT > 0 Then Dec(EnterT);
      If EnterT = 0 Then ReleaseShot;
    End;
    { tenu longtemps : le tir part seul }
    If ChargeT > 45 Then ReleaseShot;
    { plus de rondelle : la preparation est annulee }
    If (Charging <> 0) And (State = S_PLAY) And (Own <> Ctl) And (ChargeT > 6) Then
    Begin
      Charging := 0; ChargeT := 0;
    End;
  End;
End;

Procedure NewDemo;
Var A, B : LongInt;
Begin
  A := Rnd(NTeams);
  Repeat
    B := Rnd(NTeams);
  Until B <> A;
  NewMatch(A, B, Rnd(2), G_DEMO);
  DemoT := 0;
End;

{ le match avance au temps reel (un pas = 40 ms) : si l'image est lente a
  produire, on fait jusqu'a cinq pas de rattrapage }
Procedure TimerTick;
Var K, Now, Steps, N, Cap : LongInt;
Begin
  { en ligne : le match continue pendant une boite de message (il n'est pas dessine) }
  If (NetHk <> 0) And (Client <> 0) Then
  Begin
    NetTick;
    Exit;
  End;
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
    LastMs := SndNow;
    PadQuiet;
    PadSync := 1; PadSp := 0;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    LastMs := SndNow;
    Redraw;
    Exit;
  End;
  PadPoll;
  Now := SndNow;
  K := Now - LastMs;
  LastMs := Now;
  If (K < 0) Or (K > 1000) Then K := 40;
  AccMs := AccMs + K;
  Steps := AccMs Div 40;
  AccMs := AccMs Mod 40;
  If Steps > 5 Then Steps := 5;
  If Paused <> 0 Then Steps := 0;
  For N := 1 To Steps Do
  Begin
    LocalInput;
    GameStep;
    If (AutoAll <> 0) And (State = S_OVER) Then
    Begin
      Inc(DemoT);
      If DemoT > 300 Then NewDemo;
    End;
  End;
  If (Steps = 0) And (Paused = 0) Then Exit;
  ShowFrame;
End;

{ ==================================================================== }
{ Textes : statistiques, classement, calendrier, records, alignements    }
{ ==================================================================== }

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Const
  DurMin : Array[0..4] Of LongInt = (2, 3, 4, 6, 10);

Procedure Marks;
Var K : LongInt;
Begin
  For K := 0 To NTeams - 1 Do
  Begin
    SetMark(CM_TEAM + K, K = MyTeam);
    SetMark(CM_OPP + K, K = OppTeam);
  End;
  For K := 0 To 4 Do SetMark(CM_DUR + K, PerMin = DurMin[K]);
  For K := 0 To 2 Do SetMark(CM_LEVEL + K, K = Level);
  SetMark(CM_OFFSIDE, OffsideOn <> 0); SetMark(CM_ICING, IcingOn <> 0); SetMark(CM_PENAL, PenOn <> 0);
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_CEREM, CeremOn <> 0); SetMark(CM_PULL, PullOn <> 0);
  SetMark(CM_INTER, InterOn <> 0);
  SetMark(CM_FRIENDLY, (GameType = G_FRIEND) And (AutoAll = 0));
  SetMark(CM_SEASON, ((GameType = G_SEASON) Or (GameType = G_PLAYOFF)) And (AutoAll = 0));
  SetMark(CM_DEMO, AutoAll <> 0);
  SetMark(CM_PAUSE, Paused <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 2 Do SetMark(CM_SENS1 + K, PadSens = K);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

Function ModalAsk(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  ModalAsk := Ask(Text, Cap, Fl);
  Modal := 0;
  LastMs := SndNow; AccMs := 0;
End;

Function ModalBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  ModalBox := LMsgBox(Cap, Fl);
  Modal := 0;
  LastMs := SndNow; AccMs := 0;
End;

Function GoalPer(P : LongInt) : String;
Begin
  Case P Of
    1 : GoalPer := '1re';
    2 : GoalPer := '2e ';
    3 : GoalPer := '3e ';
    4 : If Playoff <> 0 Then GoalPer := '1re prol.' Else GoalPer := 'Prol.';
  Else
    GoalPer := IStr(P - 3) + 'e prol.';
  End;
End;

Function Plus(V : LongInt) : String;
Begin
  If V > 0 Then Plus := '+' + IStr(V) Else Plus := IStr(V);
End;

Procedure ShowStats;
Var K, T : LongInt; S : String;
Begin
  LClr;
  S := TeamName(TeamId[0]) + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' + TeamName(TeamId[1]);
  LAdd(S);
  If InSO Then LAdd(' (tirs de barrage ' + IStr(SOScore[0]) + '-' + IStr(SOScore[1]) + ')')
  Else If (Period >= 4) And (State = S_OVER) Then LAdd(' (prolongation)');
  LLn('');
  LLn(PeriodName + ' - ' + TArena[TeamId[HomeT]] + ', ' + TCity[TeamId[HomeT]]);
  LLn('');
  If NGoals > 0 Then
  Begin
    LLn('Buts :');
    For K := 0 To NGoals - 1 Do
    Begin
      S := '  ' + GoalPer(GPer[K]) + ' ' + ClockStr(GSec[K]) + '  ' + TAbbr[TeamId[GTeam[K]]] + '  ';
      If GScr[K] >= 0 Then S := S + PlName(GScr[K]) Else S := S + '?';
      If GA1[K] >= 0 Then
      Begin
        S := S + ' (' + PlLast(GA1[K]);
        If GA2[K] >= 0 Then S := S + ', ' + PlLast(GA2[K]);
        S := S + ')';
      End;
      If (GPP[K] And 3) = 1 Then S := S + ' AN';
      If (GPP[K] And 3) = 2 Then S := S + ' DN';
      If (GPP[K] And 4) <> 0 Then S := S + ' FD';
      LLn(S);
    End;
    LLn('');
  End;
  LLn(PadR('', 26) + PadL(TAbbr[TeamId[0]], 6) + PadL(TAbbr[TeamId[1]], 6));
  LLn(PadR('Tirs au but', 26) + PadL(IStr(Shots[0]), 6) + PadL(IStr(Shots[1]), 6));
  LLn(PadR('Arr'#136'ts', 26) + PadL(IStr(Saves[0]), 6) + PadL(IStr(Saves[1]), 6));
  LLn(PadR('Mises en '#130'chec', 26) + PadL(IStr(Hits[0]), 6) + PadL(IStr(Hits[1]), 6));
  LLn(PadR('Mises au jeu gagn'#130'es', 26) + PadL(IStr(FOW[0]), 6) + PadL(IStr(FOW[1]), 6));
  LLn(PadR('Tirs bloqu'#130's', 26) + PadL(IStr(Blocks[0]), 6) + PadL(IStr(Blocks[1]), 6));
  LLn(PadR('Minutes de p'#130'nalit'#130, 26) + PadL(IStr(PIM[0]), 6) + PadL(IStr(PIM[1]), 6));
  LLn(PadR('Avantages num'#130'riques', 26) + PadL(IStr(PPG[0]) + '/' + IStr(PPOpp[0]), 6) +
      PadL(IStr(PPG[1]) + '/' + IStr(PPOpp[1]), 6));
  If (State = S_OVER) And (Star[0] >= 0) And (NetHk = 0) Then
  Begin
    LLn('');
    LLn('Les trois '#130'toiles :');
    For K := 0 To 2 Do
      If Star[K] >= 0 Then
      Begin
        T := Star[K];
        LLn('  ' + IStr(K + 1) + '. ' + PlName(T) + ' (' + TAbbr[T Div NRos] + ') ' + IStr(MG[T]) + ' B, ' +
            IStr(MA[T]) + ' A');
      End;
  End;
  Dummy := ModalBox('Statistiques du match', MB_OK Or MB_INFORMATION);
End;

Procedure ShowStandings;
Var O : Array[0..9] Of LongInt; K, T : LongInt; S : String;
Begin
  LClr;
  If SeasOn = 0 Then
  Begin
    LLn('Aucune saison en cours : menu Partie, Saison.');
    Dummy := ModalBox('Classement', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  StandOrder(O);
  LLn('Ligue nationale de l''Arctique - saison ' + IStr(SeasY) + ' (' + IStr(MinL(SRound, NRnd)) + ' rondes sur ' +
      IStr(NRnd) + ')');
  LLn('');
  LLn('    ' + PadR(#144'quipe', 19) + ' PJ   V   D  DP   BP   BC  PTS');
  For K := 0 To NTeams - 1 Do
  Begin
    T := O[K];
    S := PadL(IStr(K + 1), 2) + '. ' + PadR(TCity[T], 19) + PadL(IStr(StGP[T]), 3) + PadL(IStr(StW[T]), 4) +
         PadL(IStr(StL[T]), 4) + PadL(IStr(StOTL[T]), 4) + PadL(IStr(StGF[T]), 5) + PadL(IStr(StGA[T]), 5) +
         PadL(IStr(Pts(T)), 5);
    If T = MyTeam Then S := S + ' <';
    If (K = 3) And (SPhase = 0) Then S := S + Chr(10) + '    ----------------------------------------------';
    LLn(S);
  End;
  If SPhase >= 1 Then
  Begin
    LLn('');
    LLn('S'#130'ries (au meilleur de 3) pour la Coupe de l''Arctique :');
    For K := 0 To 2 Do
      If (POA[K] >= 0) And (POB[K] >= 0) Then
      Begin
        If K = 2 Then S := '  Finale : ' Else S := '  Demi-finale : ';
        LLn(S + TCity[POA[K]] + ' ' + IStr(POWa[K]) + ' - ' + IStr(POWb[K]) + ' ' + TCity[POB[K]]);
      End;
    If Champ >= 0 Then LLn('  Champions ' + IStr(SeasY) + ' : ' + TeamFull(Champ) + ' !');
  End;
  If RndMsg <> '' Then
  Begin
    LLn('');
    LLn('Derniers r'#130'sultats :' + RndMsg);
  End;
  Dummy := ModalBox('Classement', MB_OK Or MB_INFORMATION);
End;

Procedure ShowSchedule;
Var R, I, H, A, Me, Op : LongInt; S : String;
Begin
  LClr;
  If SeasOn = 0 Then
  Begin
    LLn('Aucune saison en cours : menu Partie, Saison.');
    Dummy := ModalBox('Calendrier', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  LLn('Calendrier ' + IStr(SeasY) + ' : ' + TeamName(MyTeam));
  LLn('');
  For R := 0 To NRnd - 1 Do
  Begin
    I := GameOf(R, MyTeam);
    If I < 0 Then Continue;
    H := SchH[I]; A := SchA[I];
    If H = MyTeam Then
    Begin
      S := 'contre ' + TCity[A]; Op := A;
    End
    Else
    Begin
      S := #133' ' + TCity[H]; Op := H;
    End;
    S := PadL(IStr(R + 1), 2) + '. ' + PadR(S, 24);
    If ResX[I] >= 0 Then
    Begin
      If H = MyTeam Then
      Begin
        Me := ResH[I]; Op := ResA[I];
      End
      Else
      Begin
        Me := ResA[I]; Op := ResH[I];
      End;
      S := S + IStr(Me) + '-' + IStr(Op);
      If Me > Op Then S := S + ' V' Else If ResX[I] > 0 Then S := S + ' DP' Else S := S + ' D';
      If ResX[I] = 1 Then S := S + ' (prol.)';
      If ResX[I] = 2 Then S := S + ' (t.b.)';
    End
    Else If R = SRound Then S := S + '<- prochain match';
    LLn(S);
  End;
  Dummy := ModalBox('Calendrier', MB_OK Or MB_INFORMATION);
End;

{ meilleurs pointeurs, gardiens, records }
Procedure ShowLeaders;
Var Used : Array[0..NPl - 1] Of Byte; K, J, B, Bv, V, G : LongInt; S : String;
Begin
  LClr;
  FillChar(Used, SizeOf(Used), 0);
  If SeasOn <> 0 Then LLn('Meilleurs pointeurs, saison ' + IStr(SeasY) + ' :')
  Else LLn('Meilleurs pointeurs (aucune saison en cours) :');
  LLn('    ' + PadR('Joueur', 22) + #144'Q.  PJ   B   A  PTS');
  For K := 0 To 9 Do
  Begin
    B := -1; Bv := -1;
    For G := 0 To NPl - 1 Do
    Begin
      If ((G Mod NRos) < 2) Or (Used[G] <> 0) Then Continue;
      V := (SG[G] + SA[G]) * 1000 + SG[G] * 10 + POff(G) Div 10;
      If V > Bv Then
      Begin
        Bv := V; B := G;
      End;
    End;
    If B < 0 Then Break;
    Used[B] := 1;
    LLn(PadL(IStr(K + 1), 2) + '. ' + PadR(PName[B], 22) + TAbbr[B Div NRos] + PadL(IStr(SGP[B]), 4) +
        PadL(IStr(SG[B]), 4) + PadL(IStr(SA[B]), 4) + PadL(IStr(SG[B] + SA[B]), 5));
  End;
  LLn('');
  LLn('Gardiens :    ' + PadR('', 18) + 'V  BL  % arr.');
  For K := 0 To 2 Do
  Begin
    B := -1; Bv := -1;
    For G := 0 To NPl - 1 Do
    Begin
      If ((G Mod NRos) >= 2) Or (Used[G] <> 0) Then Continue;
      V := GWin[G] * 100 + GSO[G] * 10 + PSave(G) Div 10;
      If V > Bv Then
      Begin
        Bv := V; B := G;
      End;
    End;
    If B < 0 Then Break;
    Used[B] := 1;
    V := GSV[B] + GGA[B];
    If V > 0 Then S := '.' + Copy(IStr(1000 + GSV[B] * 1000 Div V), 2, 3) Else S := '-';
    LLn(PadL(IStr(K + 1), 2) + '. ' + PadR(PName[B], 22) + TAbbr[B Div NRos] + PadL(IStr(GWin[B]), 4) +
        PadL(IStr(GSO[B]), 4) + '  ' + S);
  End;
  LAdd(Chr(12));
  LLn('Records de la ligue (* : '#130'tabli cette saison) :');
  For K := 0 To NRec - 1 Do
  Begin
    S := '  ' + RecName[K] + ' : ' + IStr(RecV[K]) + ' - ' + RecHolder(K) + ', ' + IStr(RecY[K]);
    If RecNew[K] <> 0 Then S := S + ' *';
    LLn(S);
  End;
  Dummy := ModalBox('Meilleurs pointeurs et records', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRoster(T : LongInt);
Var K, G : LongInt; S : String;
Begin
  LClr;
  LLn(TeamFull(T) + ' (' + TArena[T] + ', ' + TRegion[T] + ')');
  LLn('Mascotte : ' + TMascot[T] + ', ' + TMascotW[T] + '.');
  LLn('');
  LLn(' N' + Chr(248) + '  ' + PadR('Joueur', 22) + 'Pos  Att D'#130'f Pat   PJ  B  A PTS');
  For K := 0 To NRos - 1 Do
  Begin
    G := T * NRos + K;
    S := PadL(IStr(PNum[G]), 3) + '  ' + PadR(PName[G], 22) + PadR(PosAbbr[K], 4);
    If K < 2 Then S := S + ' Arr' + PadL(IStr(PSave(G)), 3) + '    '
    Else S := S + PadL(IStr(POff(G)), 4) + PadL(IStr(PDef(G)), 4) + PadL(IStr(PSkate(G)), 4);
    S := S + PadL(IStr(SGP[G]), 5);
    If K < 2 Then S := S + '  V ' + IStr(GWin[G]) + ' BL ' + IStr(GSO[G])
    Else S := S + PadL(IStr(SG[G]), 3) + PadL(IStr(SA[G]), 3) + PadL(IStr(SG[G] + SA[G]), 4);
    If PStar[G] >= 5 Then S := S + ' *';
    LLn(S);
  End;
  LLn('');
  LLn('* : vedette de la ligue.  Premier trio : n' + Chr(248) + ' ' + IStr(PNum[T * NRos + 6]) + ', ' +
      IStr(PNum[T * NRos + 7]) + ', ' + IStr(PNum[T * NRos + 8]) + '.');
  Dummy := ModalBox('Alignement', MB_OK Or MB_INFORMATION);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Six joueurs par '#130'quipe : un gardien, deux d'#130'fenseurs, un centre et deux ailiers. Trois p'#130'riodes ' +
       'de 20 minutes de jeu (la dur'#130'e r'#130'elle se r'#138'gle dans Options) ; on change de c'#147't'#130' ' +
       #133' chaque p'#130'riode. Le chronom'#138'tre s''arr'#136'te au coup de sifflet.' + Chr(10));
  LAdd('But : la rondelle franchit enti'#138'rement la ligne de but, entre les poteaux et sous la barre.' + Chr(10));
  LAdd('Hors-jeu : un attaquant entre dans la zone adverse avant la rondelle ; mise au jeu en zone neutre.' + Chr(10));
  LAdd('D'#130'gagement refus'#130' : la rondelle part de son c'#147't'#130' de la ligne rouge et franchit la ligne ' +
       'de but adverse sans '#136'tre touch'#130'e ; mise au jeu dans la zone fautive, sans changement de trio ' +
       '(permis en d'#130'savantage num'#130'rique).' + Chr(10));
  LAdd('P'#130'nalit'#130's mineures (2 min) : accrochage, croc-en-jambe, cinglage, retenue, b'#131'ton '#130'lev'#130', ' +
       'rudesse, obstruction, darder, charge, mise en '#130'chec par-derri'#138're, retarder le match. ');
  LAdd('L'''#130'quipe joue '#133' 4 contre 5 ; un but en avantage num'#130'rique met fin '#133' la p'#130'nalit'#130'. ' +
       'P'#130'nalit'#130' diff'#130'r'#130'e : l''arbitre l'#138've le bras, le jeu continue tant que l'''#130'quipe ' +
       'victime a la rondelle (elle remplace son gardien par un attaquant).' + Chr(10));
  LAdd('Prolongation en saison : 5 minutes '#133' 3 contre 3, mort subite, puis tirs de barrage (3 tireurs, puis ' +
       'mort subite). S'#130'ries : prolongations de 20 minutes '#133' 5 contre 5 jusqu''au but.' + Chr(10));
  LAdd('Classement : 2 points par victoire, 1 point pour une d'#130'faite en prolongation ou en tirs de barrage. ' +
       'Les quatre premi'#138'res '#130'quipes jouent les s'#130'ries (demi-finales et finale au meilleur de 3) ' +
       'pour la Coupe de l''Arctique.');
  Dummy := ModalBox('Hockey - R'#138'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Fl'#138'ches : patiner (Maj + fl'#138'che : sprint). Le joueur contr'#147'l'#130' porte un triangle jaune.' + Chr(10));
  LAdd('Espace : passe (vers le co'#130'quipier dans la direction tenue) ; sans la rondelle : harponnage ; ' +
       #133' la mise au jeu : au moment o'#151' la rondelle tombe.' + Chr(10));
  LAdd('Entr'#130'e : tir du poignet (tenir pour plus de force ; fl'#138'che haut ou bas : coin vis'#130').' + Chr(10));
  LAdd('X : lancer frapp'#130', ou d'#130'gagement dans sa zone ; sans la rondelle : mise en '#130'chec.' + Chr(10));
  LAdd('Tab : changer de joueur. G : retirer ou remettre le gardien (3e p'#130'riode). P : pause. ' +
       #144'chap ou Entr'#130'e : passer la c'#130'r'#130'monie ou l''entracte.' + Chr(10));
  LAdd('F1 : r'#138'gles. F2 : nouveau match. F3 : statistiques. F4 : meilleurs pointeurs et records.' + Chr(10) + Chr(10));
  LAdd('Manette (menu Manette) : stick gauche ou croix : patiner ; A : passe, harponnage, mise au jeu ; ' +
       'B : tir (tenu : plus fort) ; X : lancer frapp'#130' ou mise en '#130'chec ; Y ou LB : changer de joueur ; ');
  LAdd('RB : sprint ; Menu : pause ; Affichage : nouveau match. Vibrations : buts, mises en '#130'chec, fautes.');
  Dummy := ModalBox('Hockey - Commandes', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Manette : etat, question "Nouveau match ?"                            }
{ ==================================================================== }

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

Function PadName : String;
Var S : String;
Begin
  PadName := '';
  If (FnInfo = 0) Or (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) <> 0) Then Exit;
  S := GpZStr(192);
  If Length(S) > 24 Then S := Copy(S, 1, 24);
  If S <> '' Then PadName := ' (' + S + ')';
End;

Function Hex4(V : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do S := S + Copy('0123456789ABCDEF', ((V Shr (K * 4)) And 15) + 1, 1);
  Hex4 := S;
End;

Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au clavier.');
    Dummy := ModalBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg'#130'e, mais il lui manque des fonctions (GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg'#130'e, mais GpOpen a '#130'chou'#130' (code ' + IStr(PadErr) +
              ') : pas de contr'#147'leur USB utilisable.');
    Dummy := ModalBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis'#130'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch'#130'e et pr'#136'te (' + IStr(GpSt[8]) + ' rapports re'#135'us).' + Chr(10))
  Else If PadIdx < N Then LAdd('Connexion : d'#130'branch'#130'e.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d'#130'tect'#130'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(' ; vibreur : oui' + Chr(10)) Else LAdd(' ; vibreur : non' + Chr(10));
    LAdd('Contr'#147'leur : ' + GpZStr(384) + ', port ' + IStr(RdL(LongInt(@GpInf) + 20)) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr'#147'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.');
  Dummy := ModalBox(#144'tat de la manette', MB_OK Or MB_INFORMATION);
End;

Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPend := 0; PadPrev := 0; PadShot := 0; PadSp := 0; PadAsk := 0;
End;

Function GameRunning : Boolean;
Begin
  GameRunning := Not ((State = S_OVER) Or (AutoAll <> 0) Or (Tick < 50));
End;

Procedure PadAskNew;
Begin
  If NetHk <> 0 Then Exit;
  If Paused = 0 Then Paused := 1;
  PadAsk := 1;
  Msg := 'Abandonner le match en cours ? A : oui ; B ou Menu : non.';
  PanelDirty := 1;
  Marks;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

{ match en cours : demander avant de l'abandonner }
Function MayRestart : Boolean;
Begin
  MayRestart := True;
  If (State = S_OVER) Or (AutoAll <> 0) Or (Tick < 50) Or (NoAsk <> 0) Then Exit;
  MayRestart := ModalAsk('Abandonner le match en cours et en commencer un nouveau ?', 'Hockey',
                         MB_YESNO Or MB_QUERY) = MBID_YES;
End;

Procedure Friendly;
Begin
  AutoAll := 0;
  If OppTeam = MyTeam Then OppTeam := (MyTeam + 1) Mod NTeams;
  CurGame := -1; CurSer := -1;
  NewMatch(MyTeam, OppTeam, 0, G_FRIEND);
  Msg := 'Match hors concours : ' + Msg;
End;

{ prochain match de la saison (ou des series) }
Procedure CmdNext;
Var I, H, A, S : LongInt;
Begin
  AutoAll := 0;
  If SeasOn = 0 Then
  Begin
    NewSeason;
    SaveSeason;
  End;
  If SPhase = 0 Then
  Begin
    I := GameOf(SRound, MyTeam);
    If I < 0 Then Exit;
    CurGame := I; CurSer := -1;
    H := SchH[I]; A := SchA[I];
    If H = MyTeam Then NewMatch(MyTeam, A, 0, G_SEASON) Else NewMatch(MyTeam, H, 1, G_SEASON);
    Exit;
  End;
  If SPhase = 3 Then
  Begin
    Dummy := ModalAsk(TeamFull(Champ) + ' ont remport'#130' la Coupe de l''Arctique ' + IStr(SeasY) +
                      '. Menu Partie, Nouvelle saison, pour la saison suivante.', 'Saison termin'#130'e',
                      MB_OK Or MB_INFORMATION);
    Exit;
  End;
  S := MySeries;
  If S >= 0 Then
  Begin
    SerNext(S, H, A);
    CurSer := S; CurGame := -1;
    If H = MyTeam Then NewMatch(MyTeam, A, 0, G_PLAYOFF) Else NewMatch(MyTeam, H, 1, G_PLAYOFF);
    Exit;
  End;
  { l'equipe du joueur est eliminee (ou absente des series) : une journee simulee }
  RndMsg := '';
  PlayoffDay(-1);
  PlayoffAdvance;
  SaveSeason;
  Msg := 'S'#130'ries (votre '#130'quipe n''y joue pas) :' + RndMsg;
  PanelDirty := 1;
  ShowStandings;
End;

Procedure CmdNew;
Begin
  If AutoAll <> 0 Then
  Begin
    NewDemo;
    Exit;
  End;
  If (GameType = G_SEASON) Or (GameType = G_PLAYOFF) Then
  Begin
    If (State = S_OVER) Or MayRestart Then CmdNext;
    Exit;
  End;
  If MayRestart Then Friendly;
End;

Procedure SetLength_(Id : LongInt);
Var Old : LongInt;
Begin
  Old := PerLen;
  PerMin := DurMin[Id];
  PerLen := PerMin * 1500;
  If Old > 0 Then
  Begin
    PerTick := PerTick * PerLen Div Old;
    For Id := 0 To 1 Do
      For Old := 0 To 3 Do PenLeft[Id, Old] := PenLeft[Id, Old] * PerMin * 1500 Div MaxL(PerLen, 1);
  End;
End;

Procedure Command(Id : LongInt);
Var K, Old : LongInt;
Begin
  If NetHk <> 0 Then
  Begin
    If Id = CM_PAUSE Then
    Begin
      Msg := 'Pas de pause en ligne.';
      PanelDirty := 1;
      Exit;
    End;
    If (Id <> CM_RULES) And (Id <> CM_STATS) And (Id <> CM_ABOUT) And (Id <> CM_SOUND) And (Id <> CM_QUIT) And
       (Id <> CM_KEYS) And (Id <> CM_LEADERS) And (Id <> CM_STAND) And (Id <> CM_SCHED) And
       (Id <> CM_ROSTER) And (Id <> CM_ROSTOPP) And ((Id < CM_PADUSE) Or (Id > CM_PADINFO)) Then
      If Not LeaveOnline Then Exit;
  End;
  Case Id Of
    CM_ONLINE : NetStart;
    CM_NEW : CmdNew;
    CM_PAUSE :
      Begin
        Paused := 1 - Paused;
        If (Paused <> 0) And PadReady Then Msg := 'Pause (P, Menu ou A pour reprendre).'
        Else If Paused <> 0 Then Msg := 'Pause (P pour reprendre).' Else Msg := '';
        If Paused = 0 Then
        Begin
          PadAsk := 0; PadSub := '';
        End;
        PanelDirty := 1;
      End;
    CM_FRIENDLY : If MayRestart Then Friendly;
    CM_SEASON, CM_NEXT :
      If MayRestart Then
      Begin
        If SeasOn = 0 Then
          Dummy := ModalAsk('Nouvelle saison ' + IStr(SeasY) + ' de la Ligue nationale de l''Arctique avec ' +
                            TeamFull(MyTeam) + ' : ' + IStr(NRnd) + ' matchs, puis les s'#130'ries des quatre ' +
                            'premi'#138'res '#130'quipes pour la Coupe de l''Arctique.', 'Saison',
                            MB_OK Or MB_INFORMATION);
        CmdNext;
      End;
    CM_NEWSEAS :
      If ModalAsk('Commencer une nouvelle saison avec ' + TeamFull(MyTeam) + ' ? (Les records de la ligue sont ' +
                  'conserv'#130's.)', 'Nouvelle saison', MB_YESNO Or MB_QUERY) = MBID_YES Then
      Begin
        If (SeasOn <> 0) And (SRound > 0) Then Inc(SeasY);
        NewSeason;
        SaveSeason;
        CmdNext;
      End;
    CM_STAND : ShowStandings;
    CM_SCHED : ShowSchedule;
    CM_DEMO :
      If MayRestart Then
      Begin
        AutoAll := 1;
        NewDemo;
      End;
    CM_STATS : ShowStats;
    CM_LEADERS, CM_RECORDS : ShowLeaders;
    CM_ROSTER : ShowRoster(MyTeam);
    CM_ROSTOPP : If NetHk <> 0 Then ShowRoster(TeamId[1 - NetMe]) Else ShowRoster(TeamId[1]);
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_TEAM..CM_TEAM + 9 :
      If Id - CM_TEAM <> MyTeam Then
      Begin
        Old := MyTeam;
        MyTeam := Id - CM_TEAM;
        If (SeasOn <> 0) And ((SRound > 0) Or (SPhase > 0)) Then
        Begin
          If ModalAsk('Changer d''' + #130'quipe commence une nouvelle saison avec ' + TeamFull(MyTeam) +
                      '. Continuer ?', 'Hockey', MB_YESNO Or MB_QUERY) <> MBID_YES Then
          Begin
            MyTeam := Old;
            Marks;
            Exit;
          End;
          NewSeason;
          SaveSeason;
        End
        Else If SeasOn <> 0 Then SaveSeason;
        If OppTeam = MyTeam Then OppTeam := (MyTeam + 1) Mod NTeams;
        Marks;
        If (AutoAll = 0) And MayRestart Then
        Begin
          If (GameType = G_SEASON) Or (GameType = G_PLAYOFF) Then CmdNext Else Friendly;
        End;
      End;
    CM_OPP..CM_OPP + 9 :
      Begin
        OppTeam := Id - CM_OPP;
        If OppTeam = MyTeam Then MyTeam := (OppTeam + 1) Mod NTeams;
        Marks;
        If (AutoAll = 0) And MayRestart Then Friendly;
      End;
    CM_DUR..CM_DUR + 4 : SetLength_(Id - CM_DUR);
    CM_LEVEL..CM_LEVEL + 2 :
      Begin
        Level := Id - CM_LEVEL;
        PanelDirty := 1;
      End;
    CM_OFFSIDE : OffsideOn := 1 - OffsideOn;
    CM_ICING : IcingOn := 1 - IcingOn;
    CM_PENAL : PenOn := 1 - PenOn;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        If SoundOn = 0 Then MusicStop;
      End;
    CM_CEREM : CeremOn := 1 - CeremOn;
    CM_PULL : PullOn := 1 - PullOn;
    CM_INTER : InterOn := 1 - InterOn;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        If PadUse <> 0 Then
        Begin
          PadUse := 0;
          Msg := 'Manette de jeu d'#130'sactiv'#130'e.';
        End
        Else
        Begin
          PadUse := 1;
          Msg := 'Manette de jeu activ'#130'e.';
        End;
        PanelDirty := 1;
      End;
    CM_PADVIB :
      Begin
        If PadVib <> 0 Then PadVib := 0 Else PadVib := 1;
        PadQuiet;
      End;
    CM_SENS1, CM_SENS2, CM_SENS3 : PadSens := Id - CM_SENS1;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' choisie.';
        PanelDirty := 1;
      End;
    CM_PADINFO : PadStatus;
    CM_ABOUT :
      Begin
        LClr;
        LAdd('Hockey - La ligne nationale de l''Arctique, pour OS2-Zero (Presentation Manager).' + Chr(10) + Chr(10));
        LAdd('Hockey sur glace vu de dessus, aux r'#138'gles de la LNH : six joueurs par '#130'quipe, hors-jeu, ' +
             'd'#130'gagement refus'#130', p'#130'nalit'#130's et avantages num'#130'riques, prolongation '#133' 3 contre 3 ' +
             'et tirs de barrage. ');
        LAdd('Dix '#130'quipes (Alma, Rimouski, Sept-'#140'les, Montr'#130'al, Paris, Moscou, Saint-P'#130'tersbourg, ' +
             'Edmonton, Yellowknife, Juneau), leurs logos et leurs mascottes, une saison de ' + IStr(NRnd) +
             ' matchs, les s'#130'ries et la Coupe de l''Arctique, ');
        LAdd('les records de la ligue, la c'#130'r'#130'monie d''avant-match, la manette de jeu et le jeu en ligne.' +
             Chr(10) + Chr(10) + 'Programme '#130'crit en Pascal et compil'#130' par OS2PC.');
        Dummy := ModalBox('A propos de Hockey', MB_OK Or MB_INFORMATION);
      End;
  End;
  K := 0;
  Marks;
End;

{ touches : PM n'envoie pas le relachement ; une touche reste tenue tant que la repetition du clavier arrive }
Procedure Arrow(K : LongInt);
Var J : LongInt;
Begin
  If KeyT[K] > 0 Then KeyT[K] := 6 Else KeyT[K] := 14;
  KeyT[K Xor 1] := 0;
  For J := 0 To 3 Do
    If (J Shr 1 <> K Shr 1) And (KeyT[J] > 0) And (KeyT[J] < 6) Then KeyT[J] := 6;
End;

{ Espace (ou A) : mise au jeu, sinon passe ou harponnage }
Procedure KeySpace;
Begin
  If (State = S_INTRO) Or (State = S_INTER) Then
  Begin
    If NetHk = 0 Then
    Begin
      IntroSkip; InterSkip;
    End;
    Exit;
  End;
  If State = S_FACE Then
  Begin
    If NetHk = 2 Then NetFace := 1
    Else If FaceKey = 0 Then FaceKey := MaxL(FaceT, 1);
    Exit;
  End;
  If SpaceT = 0 Then SpaceDown := 2;
  SpaceT := 8;
End;

Procedure KeyX;
Begin
  If XT = 0 Then XDown := 2;
  XT := 8;
End;

Procedure KeyEnter;
Begin
  If (State = S_INTRO) Or (State = S_INTER) Then
  Begin
    If NetHk = 0 Then
    Begin
      IntroSkip; InterSkip;
    End;
    Exit;
  End;
  If Charging = 0 Then
  Begin
    Charging := 1; ChargeKb := 1; ChargeT := 0; ShootPow := 40;
    EnterT := 14;
  End
  Else If ChargeKb <> 0 Then EnterT := 6;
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
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If (Fl And KC_SHIFT) <> 0 Then SprintT := 8;
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_STATS); Exit; End;
      VK_F4 : Begin Command(CM_LEADERS); Exit; End;
      VK_PAUSE : Begin Command(CM_PAUSE); Exit; End;
      VK_LEFT : Begin Arrow(0); Exit; End;
      VK_RIGHT : Begin Arrow(1); Exit; End;
      VK_UP : Begin Arrow(2); Exit; End;
      VK_DOWN : Begin Arrow(3); Exit; End;
      VK_SPACE : Begin KeySpace; Exit; End;
      VK_NEWLINE, VK_ENTER : Begin KeyEnter; Exit; End;
      VK_ESC :
        Begin
          If NetHk = 0 Then
          Begin
            IntroSkip; InterSkip;
          End;
          Exit;
        End;
      VK_TAB :
        Begin
          If (State = S_PLAY) And (AutoAll = 0) Then TabDown := 1;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      ' ' : KeySpace;
      'X' : KeyX;
      'P' : Command(CM_PAUSE);
      'G' : If AutoAll = 0 Then GoalDown := 1;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ ==================================================================== }
{ Manette : lecture a chaque tic de la minuterie                        }
{ ==================================================================== }

Procedure PadPoll;
Var R, B, Nw, Cn, X, Y, Mg, T, Lo, Kx, Ky, D : LongInt;
Begin
  PadSp := 0;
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
    PadConn := Cn; PadShot := 0;
    If Cn <> 0 Then
    Begin
      PadPend := 0; PadPrev := GpSt[1]; PadSub := '';
      If (GpSt[1] And GB_B) <> 0 Then PadShot := -1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch'#130'e' + PadName + '.';
      If Paused <> 0 Then Msg := Msg + ' Menu ou A : reprendre.';
    End
    Else
    Begin
      RumbleT := 0; RumbleBig := 0; PadAsk := 0;
      If (State <> S_OVER) And (AutoAll = 0) Then PadPend := 1;
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' d'#130'branch'#130'e.';
    End;
    PanelDirty := 1;
  End;
  If PadConn = 0 Then
  Begin
    If State = S_OVER Then PadPend := 0;
    If (PadPend <> 0) And (NetHk = 0) Then
    Begin
      PadPend := 0;
      Paused := 1;
      PadSub := 'Manette d'#130'branch'#130'e - rebranchez-la';
      Msg := 'Manette d'#130'branch'#130'e : match en pause (Menu, A ou P : reprendre).';
      PanelDirty := 1;
      Marks;
    End;
    Exit;
  End;
  B := GpSt[1];
  If PadSync <> 0 Then
  Begin
    PadSync := 0; PadPrev := B;
    If (B And GB_B) <> 0 Then PadShot := -1 Else PadShot := 0;
  End;
  Nw := B And Not PadPrev;
  PadPrev := B;
  If (PadAsk <> 0) And (Paused = 0) Then PadAsk := 0;
  If PadAsk <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_VIEW)) <> 0 Then
    Begin
      PadAsk := 0; Paused := 0; PadSub := ''; Msg := '';
      NoAsk := 1;
      CmdNew;
      NoAsk := 0;
      Marks;
    End
    Else If (Nw And (GB_B Or GB_X Or GB_MENU)) <> 0 Then Command(CM_PAUSE);
    If (B And GB_B) <> 0 Then PadShot := -1;
    Exit;
  End;
  If Paused <> 0 Then
  Begin
    If (Nw And (GB_A Or GB_MENU)) <> 0 Then Command(CM_PAUSE)
    Else If (Nw And GB_VIEW) <> 0 Then PadAskNew;
    If (B And GB_B) <> 0 Then PadShot := -1 Else PadShot := 0;
    Exit;
  End;
  If (Nw And GB_MENU) <> 0 Then
  Begin
    Command(CM_PAUSE);
    PadShot := 0;
    Exit;
  End;
  If (Nw And GB_VIEW) <> 0 Then
  Begin
    If GameRunning Then PadAskNew
    Else
    Begin
      CmdNew;
      Marks;
    End;
    Exit;
  End;
  { deplacement : croix (8 directions) ou stick gauche (vitesse selon l'inclinaison) }
  Kx := 0; Ky := 0;
  If (B And GB_LEFT) <> 0 Then Dec(Kx);
  If (B And GB_RIGHT) <> 0 Then Inc(Kx);
  If (B And GB_UP) <> 0 Then Dec(Ky);
  If (B And GB_DOWN) <> 0 Then Inc(Ky);
  If (Kx <> 0) Or (Ky <> 0) Then
  Begin
    D := DirOf(Kx, Ky);
    PadDX := DXv[D]; PadDY := DYv[D]; PadSp := 100;
  End
  Else
  Begin
    X := GpSt[2] Div 4; Y := -(GpSt[3] Div 4);
    Mg := ISqrt(X * X + Y * Y);
    Lo := GP_DZ Div 4;
    If Mg > Lo Then
    Begin
      PadDX := X * 1000 Div Mg; PadDY := Y * 1000 Div Mg;
      T := (Mg - Lo) * 100 Div (8191 - Lo);
      If T > 100 Then T := 100;
      Case PadSens Of
        0 : PadSp := 25 + 75 * T * T Div 10000;
        2 : PadSp := 50 + T;
      Else
        PadSp := 35 + 65 * T Div 100;
      End;
      If PadSp > 100 Then PadSp := 100;
    End;
  End;
  { RB tenu : sprint }
  If (B And GB_RB) <> 0 Then
  Begin
    SprintT := 3; PadRB := 1;
  End
  Else PadRB := 0;
  If (Nw And GB_A) <> 0 Then KeySpace;
  If (Nw And GB_X) <> 0 Then XDown := 2;
  If (Nw And (GB_Y Or GB_LB)) <> 0 Then
    If (State = S_PLAY) And (AutoAll = 0) Then TabDown := 1;
  { B : tir dose (tenu : plus fort) }
  If (B And GB_B) <> 0 Then
  Begin
    If (PadShot >= 0) And (State <> S_INTRO) And (State <> S_INTER) Then
    Begin
      If PadShot = 0 Then
      Begin
        Charging := 1; ChargeKb := 0; ChargeT := 0; ShootPow := 40;
      End;
      Inc(PadShot);
      If Charging = 0 Then PadShot := -1;
    End;
  End
  Else
  Begin
    If (PadShot > 0) And (Charging <> 0) And (ChargeKb = 0) Then ReleaseShot;
    PadShot := 0;
  End;
  If ((Nw And GB_B) <> 0) And ((State = S_INTRO) Or (State = S_INTER)) And (NetHk = 0) Then
  Begin
    IntroSkip; InterSkip;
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
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : If LeaveOnline Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Gabarit des menus                                                     }
{ ==================================================================== }

Var
  MStk, MCnt : Array[0..7] Of LongInt;
  MDepth : LongInt;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Procedure MenuOpen;
Begin
  MStk[MDepth] := MenuLen; MCnt[MDepth] := 0;
  Inc(MDepth);
  MW(0); MW(0); MW(0);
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
  MW(Style_); MW(Attr); MW(Id);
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

Procedure MCheck(Id : LongInt; On : Boolean; S : String);
Begin
  If On Then MItem(MIS_TEXT, MIA_CHECKED, Id, S) Else MItem(MIS_TEXT, 0, Id, S);
End;

Procedure BuildMenu;
Var K : LongInt;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau match' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_PAUSE, '~Pause' + Chr(9) + 'P');
  MSep;
  MCheck(CM_FRIENDLY, False, 'Match ~hors concours');
  MCheck(CM_SEASON, False, '~Saison');
  MItem(MIS_TEXT, 0, CM_NEXT, '~Match suivant de la saison');
  MItem(MIS_TEXT, 0, CM_STAND, '~Classement et s'#130'ries...');
  MItem(MIS_TEXT, 0, CM_SCHED, 'Ca~lendrier...');
  MItem(MIS_TEXT, 0, CM_NEWSEAS, 'No~uvelle saison...');
  MSep;
  MCheck(CM_DEMO, AutoAll <> 0, '~D'#130'monstration');
  MItem(MIS_TEXT, 0, CM_ONLINE, '~Jouer en ligne...');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, 'S~tatistiques du match' + Chr(9) + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 110, #144'qui~pes');
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 111, '~Votre '#130'quipe');
  MenuOpen;
  For K := 0 To NTeams - 1 Do MCheck(CM_TEAM + K, K = MyTeam, '~' + Chr(48 + (K + 1) Mod 10) + ' ' + TeamName(K));
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 112, '~Adversaire (hors concours)');
  MenuOpen;
  For K := 0 To NTeams - 1 Do MCheck(CM_OPP + K, K = OppTeam, '~' + Chr(48 + (K + 1) Mod 10) + ' ' + TeamName(K));
  MenuClose;
  MSep;
  MItem(MIS_TEXT, 0, CM_ROSTER, 'A~lignement de votre '#130'quipe...');
  MItem(MIS_TEXT, 0, CM_ROSTOPP, 'Alignement de l''a~dversaire...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MCheck(CM_DUR + 0, PerMin = 2, 'P'#130'riodes de ~2 minutes');
  MCheck(CM_DUR + 1, PerMin = 3, 'P'#130'riodes de ~3 minutes');
  MCheck(CM_DUR + 2, PerMin = 4, 'P'#130'riodes de ~4 minutes');
  MCheck(CM_DUR + 3, PerMin = 6, 'P'#130'riodes de ~6 minutes');
  MCheck(CM_DUR + 4, PerMin = 10, 'P'#130'riodes de 1~0 minutes');
  MSep;
  MCheck(CM_LEVEL + 0, Level = 0, 'Niveau ~recrue');
  MCheck(CM_LEVEL + 1, Level = 1, 'Niveau ~professionnel');
  MCheck(CM_LEVEL + 2, Level = 2, 'Niveau '#130'~toile');
  MSep;
  MCheck(CM_OFFSIDE, OffsideOn <> 0, '~Hors-jeu');
  MCheck(CM_ICING, IcingOn <> 0, '~D'#130'gagement refus'#130);
  MCheck(CM_PENAL, PenOn <> 0, 'P'#130'~nalit'#130's');
  MCheck(CM_PULL, PullOn <> 0, '~Gardien retir'#130' en fin de match');
  MSep;
  MCheck(CM_CEREM, CeremOn <> 0, '~C'#130'r'#130'monie d''avant-match');
  MCheck(CM_INTER, InterOn <> 0, '~Entractes (surfaceuse)');
  MCheck(CM_SOUND, SoundOn <> 0, '~Son et musique');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  MenuOpen;
  If PadOk <> 0 Then K := 0 Else K := MIA_DISABLED;
  MItem(MIS_TEXT, K, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, K, CM_PADVIB, '~Vibrations');
  MSep;
  MItem(MIS_TEXT, K, CM_SENS1, 'Sensibilit'#130' ~lente');
  MItem(MIS_TEXT, K, CM_SENS2, 'Sensibilit'#130' ~normale');
  MItem(MIS_TEXT, K, CM_SENS3, 'Sensibilit'#130' ~rapide');
  MSep;
  MItem(MIS_TEXT, K, CM_PAD1, 'Manette ~1');
  MItem(MIS_TEXT, K, CM_PAD2, 'Manette ~2');
  MItem(MIS_TEXT, K, CM_PAD3, 'Manette ~3');
  MItem(MIS_TEXT, K, CM_PAD4, 'Manette ~4');
  MSep;
  MItem(MIS_TEXT, 0, CM_PADINFO, #144'tat de la ~manette...');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R'#138'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_LEADERS, '~Meilleurs pointeurs et records' + Chr(9) + 'F4');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Hockey');
  MenuClose;
  MenuClose;
End;

{ police 8 x 16 du VGA (VIOCALLS) pour les textes dessines dans les images }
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
{ Mode /TEST : matchs simules sans fenetre, resultats sur COM1          }
{ ==================================================================== }

Procedure RunTests;
Var M, N, Tot, K, A, B, H, Gh, Ga, X, Bad : LongInt; O : Array[0..9] Of LongInt; S : String;
Begin
  Log('HOCKEY /TEST : debut (graine ' + IStr(Seed) + ')');
  AutoAll := 1; PerMin := 2; Level := 1; OffsideOn := 1; IcingOn := 1; PenOn := 1; PullOn := 1;
  CeremOn := 0; InterOn := 1;
  Tot := 0; Bad := 0;
  For M := 0 To 5 Do
  Begin
    A := M Mod NTeams; B := (M * 3 + 1) Mod NTeams;
    If A = B Then B := (B + 1) Mod NTeams;
    TFace := 0; TOff := 0; TIce := 0; TPen := 0; TFreeze := 0; TOut := 0; TScrum := 0; TPost := 0; TStuck := 0;
    TPassOk := 0; TPass := 0; TChk := 0; TPoke := 0; TReb := 0; TEmpty := 0;
    If M = 5 Then NewMatch(A, B, 0, G_PLAYOFF) Else NewMatch(A, B, M Mod 2, G_DEMO);
    N := 0;
    While (State <> S_OVER) And (N < 60000) Do
    Begin
      GameStep;
      Inc(N);
    End;
    Tot := Tot + Score[0] + Score[1];
    S := 'Match ' + IStr(M + 1) + ' : ' + TAbbr[TeamId[0]] + ' ' + IStr(Score[0]) + ' - ' + IStr(Score[1]) + ' ' +
         TAbbr[TeamId[1]];
    If Period = 5 Then S := S + ' (tirs de barrage ' + IStr(SOScore[0]) + '-' + IStr(SOScore[1]) + ')'
    Else If Period >= 4 Then S := S + ' (prolongation, periode ' + IStr(Period) + ')';
    If M = 5 Then S := S + ' [series]';
    Log(S + '  pas ' + IStr(N));
    Log('  tirs ' + IStr(Shots[0]) + '/' + IStr(Shots[1]) + ' tentatives ' + IStr(ShotAtt[0]) + '/' + IStr(ShotAtt[1]) +
        ' arrets ' + IStr(Saves[0]) + '/' + IStr(Saves[1]) + ' mises en echec ' + IStr(Hits[0]) + '/' + IStr(Hits[1]) +
        ' mises au jeu ' + IStr(FOW[0]) + '/' + IStr(FOW[1]) + ' tirs bloques ' + IStr(Blocks[0]) + '/' + IStr(Blocks[1]));
    Log('  penalites ' + IStr(PIM[0]) + '/' + IStr(PIM[1]) + ' min, AN ' + IStr(PPG[0]) + '/' + IStr(PPOpp[0]) + ' - ' +
        IStr(PPG[1]) + '/' + IStr(PPOpp[1]) + ', hors-jeu ' + IStr(TOff) + ', degagements refuses ' + IStr(TIce) +
        ', mises au jeu ' + IStr(TFace) + ', gelees ' + IStr(TFreeze) + ', sorties ' + IStr(TOut));
    Log('  passes ' + IStr(TPass) + ' (recues ' + IStr(TPassOk) + ') harponnages ' + IStr(TPoke) + ' charges ' +
        IStr(TChk) + ' rebonds ' + IStr(TReb) + ' poteaux ' + IStr(TPost) + ' melees ' + IStr(TScrum) + ' blocages ' +
        IStr(TStuck) + ' filet desert ' + IStr(TEmpty));
    If NGoals > 0 Then
    Begin
      S := '  buts :';
      For K := 0 To MinL(NGoals, 8) - 1 Do
      Begin
        S := S + ' ' + IStr(GPer[K]) + 'e ' + ClockStr(GSec[K]) + ' ' + TAbbr[TeamId[GTeam[K]]];
        If GScr[K] >= 0 Then S := S + ' ' + PlLast(GScr[K]);
        If S <> '' Then S := S + ';';
        If Length(S) > 200 Then Break;
      End;
      Log(S);
    End;
    If (Star[0] >= 0) And (Star[1] >= 0) And (Star[2] >= 0) Then
      Log('  etoiles : ' + PlName(Star[0]) + ', ' + PlName(Star[1]) + ', ' + PlName(Star[2]));
    If State <> S_OVER Then
    Begin
      Log('  ERREUR : match non termine');
      Inc(Bad);
    End;
  End;
  Log('Buts : ' + IStr(Tot) + ' en 6 matchs');
  { une saison complete simulee, les series et les records }
  SeasY := 2026;
  RecInit;
  NewSeason;
  MyTeam := 0;
  RndMsg := '';
  For K := 0 To NRnd - 1 Do
  Begin
    SimRound(SRound, -1);
    RoundDone;
  End;
  StandOrder(O);
  Log('Saison ' + IStr(SeasY) + ' simulee : ' + IStr(NRnd) + ' rondes');
  For K := 0 To NTeams - 1 Do
  Begin
    H := O[K];
    Log('  ' + IStr(K + 1) + '. ' + PadR(TAbbr[H], 4) + ' PJ ' + IStr(StGP[H]) + ' V ' + IStr(StW[H]) + ' D ' + IStr(StL[H]) +
        ' DP ' + IStr(StOTL[H]) + ' BP ' + IStr(StGF[H]) + ' BC ' + IStr(StGA[H]) + ' PTS ' + IStr(Pts(H)));
    If StGP[H] <> NRnd Then Inc(Bad);
  End;
  N := 0;
  While (SPhase < 3) And (N < 20) Do
  Begin
    PlayoffDay(-1);
    PlayoffAdvance;
    Inc(N);
  End;
  If Champ >= 0 Then Log('  Coupe de l''Arctique : ' + TAbbr[Champ] + ' (finale ' + IStr(POWa[2]) + '-' + IStr(POWb[2]) + ')')
  Else
  Begin
    Log('  ERREUR : series non terminees');
    Inc(Bad);
  End;
  A := -1; B := -1;
  For K := 0 To NPl - 1 Do
    If (K Mod NRos >= 2) And ((A < 0) Or (SG[K] + SA[K] > SG[A] + SA[A])) Then A := K;
  If A >= 0 Then Log('  meilleur pointeur : ' + PlName(A) + ' (' + TAbbr[A Div NRos] + ') ' + IStr(SG[A]) + ' B ' +
                     IStr(SA[A]) + ' A');
  For K := 0 To NRec - 1 Do
    If RecNew[K] <> 0 Then Log('  record : ' + RecName[K] + ' = ' + IStr(RecV[K]) + ' (' + RecHolder(K) + ')');
  SimGame(3, 5, 0, Gh, Ga, X);
  If Bad = 0 Then Log('HOCKEY /TEST : fin (OK)') Else Log('HOCKEY /TEST : fin (' + IStr(Bad) + ' erreurs)');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw_, Sh_, Fw, Fh, M, K, E, X, Y, StartSeas : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; Banner := ''; Banner2 := ''; AutoAll := 0; TestMode := 0; Client := 0; Modal := 0;
  SoundOn := 1; MusicOn := 1; SndCur := 0; SndEnd := 0; Paused := 0; MusKind := MU_NONE;
  MyTeam := 3; OppTeam := 5; PerMin := 4; PerLen := PerMin * 1500; Level := 1;
  OffsideOn := 1; IcingOn := 1; PenOn := 1; CeremOn := 1; PullOn := 1; InterOn := 1;
  Human := 0; Ctl := -1; FontH := 0; GameType := G_FRIEND; StartSeas := 0;
  InDlg := 0; Online := 0; NetH := 0; NetMod := 0; NetHk := 0; NetWas := 0; NetSndSeq := 0; NetTab := 0;
  PadOk := 0; PadUse := 0; PadConn := 0; GpMod := 0; PadSp := 0; RumbleT := 0; PadRB := 0;
  SeasOn := 0; SeasY := 2026; CurGame := -1; CurSer := -1; Champ := -1; RndMsg := '';
  ShotReq := 0; TabDown := 0; GoalDown := 0; FaceKeyO := 0; Charging := 0; ChargeKb := 0; SprintT := 0;
  Dark := 0; MasOn := 0; Card := -1; SpotP := -1; ZamOn := 0; NWet := 0; NSpot := 3;
  For K := 0 To 3 Do KeyT[K] := 0;
  RecInit;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
    If S = '/SAISON' Then StartSeas := 1;
    If Copy(S, 1, 7) = '/DUREE:' Then
    Begin
      Val(Copy(S, 8, 5), Fw, E);
      If (E = 0) And (Fw >= 1) And (Fw <= 20) Then PerMin := Fw;
    End;
  End;
  PerLen := PerMin * 1500;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  If LoadSeason Then
  Begin
    If StartSeas = 0 Then Msg := 'Saison ' + IStr(SeasY) + ' en cours avec ' + TeamName(MyTeam) +
                                 ' : menu Partie, Match suivant de la saison.';
  End;
  If OppTeam = MyTeam Then OppTeam := (MyTeam + 1) Mod NTeams;
  MakeSounds;
  MdmInit;
  PadUse := 1; PadVib := 1; PadSens := 1; PadIdx := 0; NoAsk := 0; PadSub := '';
  PadConn := 0; PadPrev := 0; PadPend := 0; PadAsk := 0; PadSync := 0; PadShot := 0; PadSp := 0;
  PadDX := 0; PadDY := 0; RumbleT := 0; RumbleBig := 0;
  PadLoad;
  If PadOk = 0 Then PadUse := 0
  Else
  Begin
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
    End;
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitBmi;
  CvSet(0);
  Dummy := WinRegisterClass(Hab, Z('HOCKEY'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('HOCKEY'),
                              Z2('Hockey - La ligne nationale de l''Arctique'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw_ := WinQuerySysValue(HWND_DESKTOP, 20); Sh_ := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw_ - Fw) Div 2; Y := (Sh_ - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh_ - Fh;
  CW := CWant; CH := CHWant;
  If AutoAll <> 0 Then NewDemo
  Else If StartSeas <> 0 Then CmdNext
  Else
  Begin
    S := Msg;
    Friendly;
    If S <> '' Then Msg := S;
  End;
  Marks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  LastMs := SndNow; AccMs := 0; MenuUp := 0; MenuStale := 0; WasActive := 1;
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  MusicStop;
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
