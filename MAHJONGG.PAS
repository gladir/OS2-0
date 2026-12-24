{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MAHJONGG - patience Mahjongg (jeu de tuiles) pour le
                Presentation Manager d'OS/2-0.
}

Program MAHJONGG;

{$R-,S-,I-}

{ Compilation : OS2PC MAHJONGG.PAS   (produit MAHJONGG.EXE)

  Mahjongg Solitaire (la patience traditionnelle aux tuiles de mah-jong),
  du dossier Jeux du bureau (Systeme OS2-Zero, Jeux). 144 tuiles empilees
  en cinq etages selon la disposition classique de la tortue : 4 tuiles de
  chacune des 34 figures (cercles, bambous et caracteres de 1 a 9, quatre
  vents E, S, O, N, trois dragons rouge, vert et blanc) et 8 tuiles
  uniques (4 fleurs, 4 saisons ; deux fleurs ou deux saisons forment une
  paire).

  But : retirer toutes les tuiles, par paires de tuiles semblables. Une
  tuile est libre si aucune tuile ne la recouvre et si son cote gauche
  ou son cote droit est degage. Chaque donne est faisable : elle est
  construite en retirant des paires d'un plateau plein.

  Souris : cliquer une tuile libre (elle s'eclaire), puis sa pareille.
  Clavier : F2 nouvelle partie, Ctrl+Z annuler, I indice, F1 regles.
  Parametre : /SEED:n (donne reproductible, pour les essais).

  Demande 157 : manette de jeu, sons et musique de fond.

  Curseur : un cadre rouge entoure une tuile libre. Les fleches du clavier
  (ou la croix et le stick gauche de la manette) le font passer a la tuile
  libre la plus proche dans cette direction (distance dans la direction,
  plus deux fois l'ecart de cote ; les tuiles bloquees sont sautees) ;
  Entree ou Espace choisit la tuile du curseur (comme un clic), Echap
  annule le choix. Le premier appui ne fait que montrer le curseur ; un
  clic de souris le cache (il reste sur la tuile cliquee). Apres le
  retrait d'une paire, le curseur va a la tuile libre la plus proche.

  Manette (GAMEPAD.DLL, chargee par DosLoadModule, fonctions cherchees
  par nom puis appelees par leur adresse comme dans les Bulles du marsien
  ou Imperium) : lue a chaque tic de la minuterie (30 ms) quand la fenetre
  est active, sans menu ni boite ouverte. Croix ou stick : deplacer le
  curseur (repetition apres 0,3 s, puis toutes les 0,12 s) ; A : choisir
  ou apparier ; B : annuler le choix ; X : indice ; Y : annuler la
  derniere paire ; LB et RB : tuile libre precedente ou suivante (ordre
  de lecture) ; Menu (Start) : nouvelle partie ; Affichage (View/Back) :
  recommencer la partie. Si une partie est en cours, la question est posee
  dans la barre d'etat (A : oui, B : non). Une fin de partie amenee par la
  manette s'annonce dans la barre d'etat plutot que dans une boite (que la
  manette ne saurait pas fermer). Vibration courte a chaque paire, plus
  longue a la victoire (Options -> Vibrations). Sans la DLL ou sans
  manette, le jeu se joue comme avant a la souris et au clavier.

  Sons (Options -> Sons) : claquement de tuile au choix, carillon
  pentatonique quand une paire disparait, deux notes graves et douces pour
  une paire impossible, petit son sourd pour une tuile bloquee, tuiles
  melangees a la nouvelle donne, petit air montant a la victoire et
  descendant quand aucun coup ne reste. Sons fabriques en memoire a
  11 025 Hz (ondes triangulaires adoucies et bruit), sans fichier.

  Musique de fond (Options -> Musique de fond) : composition originale
  propre au jeu, dans le style chinois : gamme pentatonique de re (re, mi,
  fa diese, la, si), 75 a la noire, 16 mesures (51,2 s) jouees en boucle.
  Guzheng (cordes pincees : fondamentale et harmoniques 2 et 3 qui
  s'eteignent de plus en plus vite, vibrato de la main gauche sur les
  notes tenues, glissandos pentatoniques en fin de phrase), flute de
  bambou (sinus et harmoniques, souffle, vibrato, glissement entre les
  notes) a partir de la 5e mesure, bourdon grave qui respire et bol
  chantant (partiels inharmoniques) au debut des phrases ; echo stereo a
  0,3 s. Avec la musique, le son est un flux de MDM.DLL (MDMSTREAM,
  MDMFEED) fabrique a 11 025 Hz et joue a 44 100 Hz, 16 bits, stereo : le
  jeu ecrit 91 ms d'avance (au plus 0,13 s, recale sur la position jouee)
  dans un anneau de 8192 echantillons en
  melangeant la musique et le bruitage en cours (MDM ne joue qu'un son a
  la fois). Le flux est nourri a chaque tic, apres chaque touche et
  pendant un grand dessin (toutes les 8 tuiles) et pendant la donne (PM
  ne donne WM_TIMER que si la file est vide) ;
  le curseur et le choix ne redessinent que les tuiles touchees (zone
  rendue par WinBeginPaint). Le flux s'arrete quand une autre fenetre est
  active ou que la fenetre est reduite, et en quittant. Sans musique (ou
  sans MDMSTREAM), les bruitages sont joues par MDMPLAY. Retard d'un
  bruitage avec la musique, mesure dans QEMU : environ 0,13 s (0,49 s
  avant que MDM.DLL cesse de remplir l'anneau de la carte de silence,
  demande 167).

  Reglages retenus dans OS2.INI (application MAHJONGG : SOUND, MUSIC,
  PAD, PADVIB). Parametres : /NOSOUND (ni sons ni musique), /NOMUSIC,
  /TEST (donne, curseur, manette simulee, parties entieres a la manette,
  sons et musique ; resultats sur le port serie COM1). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  QWL_STYLE = -2; WS_MINIMIZED = $01000000;
  MB_OK = 0; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40; VK_F1 = $20; VK_F2 = $21;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  CM_NEW = 101; CM_RESTART = 102; CM_UNDO = 103; CM_HINT = 104; CM_QUIT = 105; CM_RULES = 301; CM_ABOUT = 302;
  CM_KEYS = 303;
  CM_SOUND = 201; CM_MUSIC = 202; CM_PADUSE = 203; CM_PADVIB = 204; CM_PADINFO = 205;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 12000;
  { directions du curseur }
  D_LEFT = 1; D_RIGHT = 2; D_UP = 3; D_DOWN = 4;
  { sons : fabriques a 11 025 Hz ; flux joue a 44 100 Hz, 16 bits, stereo }
  SndRate = 11025;
  OutRate = 44100;
  RingS = 8192;                   { anneau : 8192 echantillons (0,74 s) }
  RingBytes = RingS * 16;         { 4 trames de 4 octets par echantillon }
  SndLead = 1000;                 { avance ecrite a chaque tic : 91 ms }
  SndSlack = 400;                 { avance toleree en plus (36 ms) }
  SN_CLICK = 0; SN_UNSEL = 1; SN_PAIR = 2; SN_ERR = 3; SN_BLOCK = 4; SN_WIN = 5; SN_NOMOVE = 6; SN_UNDO = 7;
  SN_HINT = 8; SN_SHUFFLE = 9;
  NSND = 10;
  { musique : une croche = 4410 echantillons (0,4 s : 75 a la noire) ;
    16 mesures de 8 croches }
  MStep = 4410;
  NBar = 16;
  NZ = 6;                         { voix du guzheng }
  DlyLen = 3308;                  { echo a 0,3 s }
  GlGap = 551;                    { glissando : une note toutes les 50 ms }
  { guzheng (note MIDI pincee a chaque croche, 0 = rien ; 200 :
    glissando montant, 201 : descendant). Gamme pentatonique de re :
    re 50/62/74, mi 52/64/76, fa diese 54/66/78, la 45/57/69/81,
    si 47/59/71/83 }
  ZhT : Array[0..NBar * 8 - 1] Of LongInt = (
    50, 57, 62, 0, 66, 0, 64, 0,         { 1 re : introduction, guzheng seul }
    47, 54, 59, 0, 62, 0, 64, 0,         { 2 si }
    52, 59, 64, 0, 66, 0, 69, 0,         { 3 mi }
    45, 52, 57, 0, 200, 0, 0, 0,         { 4 la, glissando }
    50, 0, 57, 0, 62, 0, 57, 0,          { 5 re : entree de la flute }
    45, 0, 57, 0, 64, 0, 57, 0,          { 6 la }
    47, 0, 54, 0, 59, 0, 54, 0,          { 7 si }
    50, 0, 57, 0, 62, 66, 69, 0,         { 8 re }
    50, 0, 57, 0, 62, 0, 57, 0,          { 9 re }
    52, 0, 59, 0, 64, 0, 59, 0,          { 10 mi }
    47, 0, 54, 0, 59, 0, 62, 0,          { 11 si }
    52, 0, 59, 0, 64, 69, 71, 74,        { 12 mi : le guzheng repond }
    50, 0, 57, 0, 62, 0, 57, 0,          { 13 re }
    47, 0, 54, 0, 59, 0, 62, 0,          { 14 si }
    52, 0, 59, 0, 45, 0, 52, 0,          { 15 mi, la }
    50, 57, 62, 0, 201, 0, 0, 0);        { 16 re, glissando descendant }
  { flute (note MIDI, 0 = tenue, -1 = silence) }
  FlT : Array[0..NBar * 8 - 1] Of LongInt = (
    -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1,
    74, 0, 0, 0, 76, 0, 78, 0,
    81, 0, 0, 0, 0, 0, 78, 0,
    76, 0, 0, 0, 74, 0, 71, 0,
    74, 0, 0, 0, 0, 0, -1, -1,
    81, 0, 0, 83, 81, 0, 78, 0,
    76, 0, 0, 0, 78, 0, 76, 0,
    74, 0, 71, 0, 69, 0, 0, 0,
    71, 0, 0, 0, 0, -1, -1, -1,
    78, 0, 0, 0, 81, 0, 0, 0,
    83, 0, 0, 0, 81, 0, 78, 0,
    76, 0, 0, 0, 78, 0, 76, 0,
    74, 0, 0, 0, 0, 0, -1, -1);
  { basse de chaque mesure (bourdon : une octave plus bas et la quinte) }
  BarRoot : Array[0..NBar - 1] Of LongInt = (50, 47, 52, 45, 50, 45, 47, 50, 50, 52, 47, 52, 50, 47, 52, 50);
  { notes du glissando (re 4 a si 5) }
  GlUp : Array[0..9] Of LongInt = (62, 64, 66, 69, 71, 74, 76, 78, 81, 83);
  NT = 144;                     { tuiles }
  TW = 36; TH = 44;             { face d'une tuile (pels) }
  Lift = 4;                     { decalage d'un etage }
  { figures : 0..8 cercles, 9..17 bambous, 18..26 caracteres, 27..30 vents,
    31..33 dragons, 34..37 fleurs, 38..41 saisons }
  K_BAMBOO = 9; K_CHAR = 18; K_WIND = 27; K_DRAGON = 31; K_FLOWER = 34; K_SEASON = 38;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH : LongInt;
  { plateau : position en demi-tuiles (X2, Y2, ligne 0 en haut), etage Z,
    figure, presence ; ordre de dessin }
  TX2, TY2, TZ, Kind, Alive, Order : Array[0..NT - 1] Of LongInt;
  NPos : LongInt;
  { tuiles retirees (par paires, pour Annuler) }
  Removed : Array[0..NT - 1] Of LongInt;
  NRem : LongInt;
  Sel, HintA, HintB : LongInt;
  Seed, GameNo : LongInt;
  OX, OY : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Pairs : Array[0..NT - 1] Of LongInt;       { figures a placer, par paires }
  Free : Array[0..NT - 1] Of LongInt;
  { ordre de construction de la donne (une solution : pour les essais) }
  DOrdA, DOrdB : Array[0..71] Of LongInt;
  { curseur (clavier, manette) ; message de la barre d'etat }
  Cur, CurOn, CurMoves : LongInt;
  Msg : String;
  { options, etat de la fenetre }
  SoundOn, MusicOn, TestMode, Modal, MenuUp, FromPad : LongInt;
  { textes longs des boites de message }
  LBuf : Array[0..2047] Of Byte;
  LLen : LongInt;
  FailBuf : Array[0..63] Of Byte;

{ --- PMWIN.DLL, PMGPI.DLL, DOSCALLS.DLL --- }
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
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowULong(H, Index : LongInt) : LongInt; External 'PMWIN';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure WrB(A, V : LongInt);
Type PByte = ^Byte;
Var Q : PByte;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  Rnd := (Seed Shr 8) Mod N;
End;

Procedure GBox(Hps, X1, Y1, X2, Y2, C, Fl, R : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hps, Fl, LongInt(@P), R, R);
End;

Procedure GLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ disque de centre (X, Y) et de rayon R }
Procedure Disc(Hps, X, Y, R, C : LongInt);
Begin
  GBox(Hps, X - R, Y - R, X + R, Y + R, C, DRO_FILL, 2 * R);
End;

Procedure TextXY(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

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

Function GetZ(A : LongInt) : String;
Type PByte = ^Byte;
Var S : String; Q : PByte; K : LongInt;
Begin
  S := ''; K := 0;
  Q := Pointer(A);
  While (K < 250) And (Q^ <> 0) Do
  Begin
    S := S + Chr(Q^);
    Inc(K);
    Q := Pointer(A + K);
  End;
  GetZ := S;
End;

{ ==================================================================== }
{ Appels par adresse, horloge, journal, profil                          }
{ ==================================================================== }

{ appel d'une fonction d'une DLL par son adresse : cinq parametres sont
  toujours empiles (une fonction qui en prend moins ignore les derniers)
  et ESP est remis en place apres l'appel }
Function DllCall5(F, A1, A2, A3, A4, A5 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,A5
      push eax
      mov eax,A4
      push eax
      mov eax,A3
      push eax
      mov eax,A2
      push eax
      mov eax,A1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  DllCall5 := R;
End;

Function ProcOf(M : LongInt; S : String) : LongInt;
Var A : LongInt;
Begin
  A := 0;
  If (M = 0) Or (DosQueryProcAddr(M, 0, Z(S), LongInt(@A)) <> 0) Then A := 0;
  ProcOf := A;
End;

{ compteur de millisecondes du systeme (QSV_MS_COUNT) }
Function NowMs : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  NowMs := T;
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

{ reglages : OS2.INI, application MAHJONGG }
Function PrfInt(Key : String; Def : LongInt) : LongInt;
Var B : Array[0..63] Of Byte; S : String; V, E : LongInt;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z('MAHJONGG'), Z2(Key), 0, LongInt(@B), 60);
  S := GetZ(LongInt(@B));
  V := Def;
  If S <> '' Then
  Begin
    Val(S, V, E);
    If E <> 0 Then V := Def;
  End;
  PrfInt := V;
End;

Procedure PrfPut(Key : String; V : LongInt);
Var B : Array[0..63] Of Byte;
Begin
  If TestMode <> 0 Then Exit;
  PutZ(LongInt(@B), IStr(V));
  Dummy := PrfWriteProfileString(-1, Z('MAHJONGG'), Z2(Key), LongInt(@B));
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
  PadDirH, PadRep, PadAsk : LongInt;
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

Procedure PadLoad;
Var R : LongInt;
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
  R := DllCall5(FnOpen, 0, 0, 0, 0, 0);
  If R < 0 Then
  Begin
    PadErr := R;
    Exit;
  End;
  PadOk := 1;
End;

{ coupe les vibrations en cours }
Procedure PadQuiet;
Begin
  If (PadOk <> 0) And (RumbleT > 0) And (FnRumble <> 0) Then Dummy := DllCall5(FnRumble, PadIdx, 0, 0, 0, 0);
  RumbleT := 0;
End;

{ vibration de T tics (30 ms) }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (FnRumble = 0) Or (TestMode <> 0) Then Exit;
  Dummy := DllCall5(FnRumble, PadIdx, L, R, 0, 0);
  RumbleT := T;
End;

{ ==================================================================== }
{ Sons et musique (MDM.DLL)                                             }
{ ==================================================================== }

Var
  SndBuf : Array[0..59999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..NSND - 1] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd : LongInt;
  MdmFn, FnStream, FnFeed, FnStop : LongInt;
  { flux : musique + bruitage melanges a chaque tic }
  StreamOn, Fed, SndT0, StrRetry, LastL, LastR : LongInt;
  SRing : Array[0..RingBytes - 1] Of Byte;
  FxPos, FxEnd, FxPri : LongInt;
  { musique }
  SinT : Array[0..1023] Of LongInt;
  PInc : Array[0..127] Of LongInt;
  Dly : Array[0..4095] Of LongInt;
  MSmp, MStepN, DlyPos : LongInt;
  ZPh, ZInc, ZE1, ZE2, ZE3, ZAge : Array[0..NZ - 1] Of LongInt;
  ZNext, GlCnt, GlI, GlT, GlDir : LongInt;
  FPh, FInc, FTgt, FEnv, FOn, FVib, FVPh, NSeed, NLp : LongInt;
  DPh1, DPh2, DInc1, DInc2, DTg1, DTg2, DLfo : LongInt;
  BPh, BPh2, BPh3, BInc, BEnv : LongInt;
  NPluck, NBlow : LongInt;               { notes jouees (essais) }

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; FnStream := 0; FnFeed := 0; FnStop := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  MdmFn := ProcOf(H, 'MDMPLAY');
  FnStream := ProcOf(H, 'MDMSTREAM');
  FnFeed := ProcOf(H, 'MDMFEED');
  FnStop := ProcOf(H, 'MDMSTOP');
  If FnFeed = 0 Then FnStream := 0;
End;

Procedure SndBegin(N : LongInt);
Begin
  If SndLen[N] = 0 Then
  Begin
    SndOfs[N] := NSndBuf; SndPri[N] := SndPrio;
  End;
End;

{ ton de F1 a F2 Hz ajoute a la suite du son N ; Tri <> 0 : onde
  triangulaire (douce), sinon carree adoucie }
Procedure AddToneW(N, F1, F2, Ms, Vol, Tri : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndBegin(N);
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

{ bruit (Hold : nombre d'echantillons gardes, plus grand = plus grave) }
Procedure AddNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndBegin(N);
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
    If K < 20 Then Env := K * 255 Div 20 Else Env := 255 * (Len - K) Div (Len - 20 + 1);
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
  SndBegin(N);
  For K := 0 To Len - 1 Do SndBuf[NSndBuf + K] := 128;
  NSndBuf := NSndBuf + Len;
  SndLen[N] := SndLen[N] + Len;
End;

{ les bruitages (notes de la gamme pentatonique de re) }
Procedure MakeSounds;
Var K : LongInt;
Begin
  NSndBuf := 0;
  For K := 0 To NSND - 1 Do SndLen[K] := 0;
  { tuile choisie : petit claquement d'ivoire }
  SndPrio := 1; AddNoise(SN_CLICK, 10, 45, 1); AddToneW(SN_CLICK, 1700, 1400, 35, 35, 1);
  { choix annule }
  SndPrio := 1; AddNoise(SN_UNSEL, 8, 30, 1); AddToneW(SN_UNSEL, 1100, 900, 40, 30, 1);
  { paire retiree : claquement et carillon la 5 -> re 6 }
  SndPrio := 3; AddNoise(SN_PAIR, 12, 55, 1); AddToneW(SN_PAIR, 880, 880, 90, 50, 1);
  AddToneW(SN_PAIR, 1175, 1175, 240, 50, 1);
  { paire impossible : deux notes graves et douces }
  SndPrio := 2; AddToneW(SN_ERR, 247, 220, 110, 45, 1); AddSilence(SN_ERR, 30); AddToneW(SN_ERR, 220, 196, 170, 45, 1);
  { tuile bloquee }
  SndPrio := 1; AddToneW(SN_BLOCK, 330, 294, 90, 32, 1);
  { victoire : re 5, mi, fa diese, la, si, re 6 }
  SndPrio := 6;
  AddToneW(SN_WIN, 587, 587, 120, 50, 1); AddToneW(SN_WIN, 659, 659, 120, 50, 1);
  AddToneW(SN_WIN, 740, 740, 120, 50, 1); AddToneW(SN_WIN, 880, 880, 120, 50, 1);
  AddToneW(SN_WIN, 988, 988, 120, 50, 1); AddToneW(SN_WIN, 1175, 1175, 500, 55, 1);
  { plus aucun coup : la 5, fa diese, mi, re }
  SndPrio := 5;
  AddToneW(SN_NOMOVE, 880, 880, 160, 45, 1); AddToneW(SN_NOMOVE, 740, 740, 160, 45, 1);
  AddToneW(SN_NOMOVE, 659, 659, 160, 45, 1); AddToneW(SN_NOMOVE, 587, 587, 450, 45, 1);
  { annuler : glissement vers le grave }
  SndPrio := 2; AddToneW(SN_UNDO, 900, 600, 90, 35, 1);
  { indice : deux notes claires }
  SndPrio := 2; AddToneW(SN_HINT, 1568, 1568, 60, 35, 1); AddToneW(SN_HINT, 2093, 2093, 130, 35, 1);
  { nouvelle donne : tuiles melangees }
  SndPrio := 4;
  For K := 0 To 7 Do
  Begin
    AddNoise(SN_SHUFFLE, 18, 50 - K * 3, 1);
    AddSilence(SN_SHUFFLE, 25 + (K * 37) Mod 30);
  End;
End;

{ tables : sinus (amplitude 1024 sur 1024 pas) et pas de phase de chaque
  note MIDI (phase sur 26 bits : 1024 pas de 65536) }
Procedure MusInit;
Var K : LongInt; F : Real;
Begin
  For K := 0 To 1023 Do SinT[K] := Round(Sin(K * 6.2831853 / 1024.0) * 1024.0);
  For K := 0 To 127 Do
  Begin
    F := 440.0 * Exp((K - 69) / 12.0 * 0.69314718);
    If F > 4000.0 Then F := 4000.0;
    PInc[K] := Round(F * 67108864.0 / SndRate);
  End;
  For K := 0 To 4095 Do Dly[K] := 0;
  MSmp := 0; MStepN := 0; DlyPos := 0;
  For K := 0 To NZ - 1 Do
  Begin
    ZPh[K] := 0; ZInc[K] := 0; ZE1[K] := 0; ZE2[K] := 0; ZE3[K] := 0; ZAge[K] := 0;
  End;
  ZNext := 0; GlCnt := 0; GlI := 0; GlT := 0; GlDir := 1;
  FPh := 0; FInc := 0; FTgt := 0; FEnv := 0; FOn := 0; FVib := 0; FVPh := 0; NSeed := 555; NLp := 0;
  DPh1 := 0; DPh2 := 0; DInc1 := PInc[38]; DInc2 := PInc[45]; DTg1 := DInc1; DTg2 := DInc2; DLfo := 0;
  BPh := 0; BPh2 := 0; BPh3 := 0; BInc := 0; BEnv := 0;
  NPluck := 0; NBlow := 0;
End;

{ une corde du guzheng pincee (Vol : 65536 = fort) }
Procedure Pluck(N, Vol : LongInt);
Begin
  ZPh[ZNext] := 0; ZInc[ZNext] := PInc[N];
  ZE1[ZNext] := Vol; ZE2[ZNext] := Vol; ZE3[ZNext] := Vol; ZAge[ZNext] := 0;
  ZNext := (ZNext + 1) Mod NZ;
  Inc(NPluck);
End;

{ debut d'une croche : guzheng, flute, bourdon, bol chantant }
Procedure MusStep;
Var Bar, St, Zn, F, R : LongInt;
Begin
  Bar := MStepN Div 8;
  St := MStepN Mod 8;
  Zn := ZhT[MStepN];
  If Zn = 200 Then
  Begin
    GlCnt := 10; GlI := 0; GlT := 0; GlDir := 1;
  End
  Else If Zn = 201 Then
  Begin
    GlCnt := 10; GlI := 0; GlT := 0; GlDir := -1;
  End
  Else If Zn > 0 Then
  Begin
    If St = 0 Then Pluck(Zn, 60000) Else Pluck(Zn, 44000);
  End;
  F := FlT[MStepN];
  If F > 0 Then
  Begin
    FTgt := PInc[F];
    { attaque apres un silence : sans glissement ; sinon un leger coup de
      langue }
    If (FOn = 0) Or (FEnv < 256) Then FInc := FTgt Else FEnv := FEnv * 3 Div 4;
    FOn := 1; FVib := 0;
    Inc(NBlow);
  End
  Else If F < 0 Then FOn := 0;
  If St = 0 Then
  Begin
    R := BarRoot[Bar];
    DTg1 := PInc[R - 12];
    DTg2 := PInc[R - 5];
    If (Bar Mod 4) = 0 Then
    Begin
      BInc := PInc[62];
      BPh := 0; BPh2 := 0; BPh3 := 0; BEnv := 65536;
    End;
  End;
  Inc(MStepN);
  If MStepN >= NBar * 8 Then MStepN := 0;
End;

{ un echantillon de musique (environ -50 a 50) ; E : echo rendu (pour la
  stereo) }
Function MusSample(Var E : LongInt) : LongInt;
Var K, V, D, A, W, Zh, Fl, Dr, Bl, Mz : LongInt;
Begin
  If MSmp = 0 Then MusStep;
  Inc(MSmp);
  If MSmp >= MStep Then MSmp := 0;
  { glissando : une corde toutes les 50 ms }
  If GlCnt > 0 Then
  Begin
    Dec(GlT);
    If GlT <= 0 Then
    Begin
      If GlDir > 0 Then Pluck(GlUp[GlI], 30000) Else Pluck(GlUp[9 - GlI], 30000);
      Inc(GlI); Dec(GlCnt);
      GlT := GlGap;
    End;
  End;
  { guzheng : fondamentale et harmoniques 2 et 3 qui s'eteignent de plus
    en plus vite ; vibrato de la main gauche (5,5 Hz) qui vient apres
    0,2 s sur une note tenue }
  Zh := 0;
  For K := 0 To NZ - 1 Do
    If ZE1[K] > 64 Then
    Begin
      Inc(ZAge[K]);
      D := 0;
      If ZAge[K] > 2200 Then
      Begin
        A := (ZAge[K] - 2200) Div 300;
        If A > 10 Then A := 10;
        D := (ZInc[K] Div 1024) * SinT[((ZAge[K] * 523) Shr 10) And 1023] Div 1024 * A;
      End;
      ZPh[K] := (ZPh[K] + ZInc[K] + D) And $3FFFFFF;
      V := SinT[ZPh[K] Shr 16] * (ZE1[K] Shr 6) Div 1024 +
           SinT[((ZPh[K] * 2) And $3FFFFFF) Shr 16] * (ZE2[K] Shr 6) Div 2048 +
           SinT[((ZPh[K] * 3) And $3FFFFFF) Shr 16] * (ZE3[K] Shr 6) Div 3072;
      Zh := Zh + V;
      ZE1[K] := ZE1[K] - ZE1[K] Shr 13;
      ZE2[K] := ZE2[K] - ZE2[K] Shr 11;
      ZE3[K] := ZE3[K] - ZE3[K] Shr 10;
    End;
  { flute de bambou : sinus et harmoniques, souffle, vibrato a 5 Hz,
    glissement vers la note visee }
  Fl := 0;
  FInc := FInc + (FTgt - FInc) Div 128;
  If FOn <> 0 Then
  Begin
    If FEnv < 4096 Then FEnv := FEnv + 3;
    If FEnv > 4096 Then FEnv := 4096;
    If FVib < 1024 Then Inc(FVib);
  End
  Else If FEnv > 0 Then
  Begin
    FEnv := FEnv - 2;
    If FEnv < 0 Then FEnv := 0;
  End;
  If FEnv > 0 Then
  Begin
    FVPh := (FVPh + 485) And $FFFFF;
    D := (FInc Div 1024) * SinT[FVPh Shr 10] Div 1024 * 6 * FVib Div 1024;
    FPh := (FPh + FInc + D) And $3FFFFFF;
    V := SinT[FPh Shr 16] + SinT[((FPh * 2) And $3FFFFFF) Shr 16] Div 5 +
         SinT[((FPh * 3) And $3FFFFFF) Shr 16] Div 14;
    NSeed := (NSeed * 1103515245 + 12345) And $7FFFFFFF;
    A := ((NSeed Shr 16) And 2047) - 1024;
    NLp := NLp + (A - NLp) Div 3;
    Fl := (V + NLp Div 8) * FEnv Div 4096;
  End;
  { bourdon : basse de la mesure et sa quinte, qui respirent (0,2 Hz) }
  DInc1 := DInc1 + (DTg1 - DInc1) Div 1024;
  DInc2 := DInc2 + (DTg2 - DInc2) Div 1024;
  DPh1 := (DPh1 + DInc1) And $3FFFFFF;
  DPh2 := (DPh2 + DInc2) And $3FFFFFF;
  DLfo := (DLfo + 1) And $FFFFF;
  W := 600 + SinT[(DLfo * 20 Div 1024) And 1023] * 3 Div 8;
  Dr := (SinT[DPh1 Shr 16] + SinT[DPh2 Shr 16] Div 2 + SinT[((DPh1 * 2) And $3FFFFFF) Shr 16] Div 4) * W Div 1024;
  { bol chantant : partiels 1, 2,76 et 5,4 }
  Bl := 0;
  If BEnv > 64 Then
  Begin
    BPh := (BPh + BInc) And $3FFFFFF;
    BPh2 := (BPh2 + BInc * 276 Div 100) And $3FFFFFF;
    BPh3 := (BPh3 + BInc * 540 Div 100) And $3FFFFFF;
    Bl := (SinT[BPh Shr 16] + SinT[BPh2 Shr 16] Div 2 + SinT[BPh3 Shr 16] Div 4) * (BEnv Shr 6) Div 1024;
    BEnv := BEnv - BEnv Shr 14;
  End;
  { echo a 0,3 s sur le guzheng et la flute }
  Mz := (Zh * 9 + Fl * 14) Div 1024;
  D := Dly[(DlyPos + 4096 - DlyLen) And 4095];
  Dly[DlyPos] := Mz + D * 2 Div 5;
  DlyPos := (DlyPos + 1) And 4095;
  E := D Div 2;
  MusSample := Mz + (Dr * 4 + Bl * 4) Div 1024;
End;

{ fabrique N echantillons a la position Fed de l'anneau }
Procedure Synth(N : LongInt);
Var K, M, E, L, R, Ph, P, A, B : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    M := 0; E := 0;
    If MusicOn <> 0 Then M := MusSample(E);
    If FxPos < FxEnd Then
    Begin
      M := M + (SndBuf[FxPos] - 128);
      Inc(FxPos);
    End;
    { echo a gauche un peu moins fort qu'a droite }
    L := M + E * 3 Div 4;
    R := M + E;
    If L > 127 Then L := 127;
    If L < -127 Then L := -127;
    If R > 127 Then R := 127;
    If R < -127 Then R := -127;
    L := L * 200; R := R * 200;
    P := LongInt(@SRing) + ((Fed + K) Mod RingS) * 16;
    For Ph := 1 To 4 Do
    Begin
      A := LastL + (L - LastL) * Ph Div 4;
      B := LastR + (R - LastR) * Ph Div 4;
      WrW(P, A And $FFFF); WrW(P + 2, B And $FFFF);
      P := P + 4;
    End;
    LastL := L; LastR := R;
  End;
End;

Procedure SndStop;
Begin
  If (StreamOn <> 0) And (FnStop <> 0) Then Dummy := DllCall5(FnStop, 0, 0, 0, 0, 0);
  StreamOn := 0;
End;

Procedure SndStart;
Begin
  StreamOn := 0; Fed := 0;
  If (MusicOn = 0) Or (TestMode <> 0) Or (FnStream = 0) Then Exit;
  FillChar(SRing, RingBytes, 0); LastL := 0; LastR := 0;
  { un peu de son d'avance avant de lancer le flux }
  Synth(SndLead);
  Fed := SndLead;
  SndT0 := NowMs;
  If DllCall5(FnStream, LongInt(@SRing), RingBytes, OutRate, 16, 2) = 0 Then
  Begin
    StreamOn := 1;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

{ a chaque tic : ecrire le son 91 ms en avance (sur l'horloge, sans
  jamais recouvrir ce qui n'a pas ete joue). Want : le jeu veut du son
  maintenant (fenetre active, menu ou boite du jeu) }
Procedure SndPump(Want : Boolean);
Var Played, Target, N, Lim : LongInt;
Begin
  If FnStream = 0 Then Exit;
  If (Not Want) Or (MusicOn = 0) Or (TestMode <> 0) Then
  Begin
    SndStop;
    Exit;
  End;
  If StreamOn = 0 Then
  Begin
    { flux arrete (autre fenetre, ou un autre programme a pris la carte) :
      on le relance, au plus une fois par seconde }
    If (StrRetry = 0) Or (NowMs - StrRetry > 1000) Or (NowMs < StrRetry) Then
    Begin
      StrRetry := NowMs;
      SndStart;
    End;
    Exit;
  End;
  Played := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  If Played < 0 Then
  Begin
    StreamOn := 0;
    Exit;
  End;
  Played := Played Div 16;
  Target := (NowMs - SndT0) * (SndRate Div 25) Div 40 + SndLead;
  If Target < Played + SndLead Then
  Begin
    Target := Played + SndLead;
    SndT0 := NowMs - (Target - SndLead) * 40 Div (SndRate Div 25);
  End;
  { ni trop en avance : depuis que MDM.DLL rend la position exacte
    (demande 167), l'horloge est recalee sur la position jouee si elle
    la devance de plus d'un tic (demarrage de la carte, derive), sinon
    l'avance (donc le retard des bruitages) grandirait }
  Lim := Played + SndLead + SndSlack;
  If Lim > Played + RingS - 256 Then Lim := Played + RingS - 256;
  If Target > Lim Then
  Begin
    Target := Lim;
    SndT0 := NowMs - (Target - SndLead) * 40 Div (SndRate Div 25);
  End;
  N := Target - Fed;
  If N > 4000 Then N := 4000;
  If N > 0 Then
  Begin
    Synth(N);
    Fed := Fed + N;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

{ avant d'ouvrir une boite de message : son ecrit presque un anneau
  d'avance (0,7 s), le temps que la boite se dessine }
Procedure SndAhead;
Var Played, N : LongInt;
Begin
  If StreamOn = 0 Then Exit;
  Played := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  If Played < 0 Then
  Begin
    StreamOn := 0;
    Exit;
  End;
  N := Played Div 16 + RingS - 512 - Fed;
  If N > 0 Then
  Begin
    Synth(N);
    Fed := Fed + N;
    Dummy := DllCall5(FnFeed, Fed * 16, 0, 0, 0, 0);
  End;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Then Exit;
  If (FnStream <> 0) And (MusicOn <> 0) Then
  Begin
    { dans le flux : un bruitage moins important n'interrompt pas l'autre }
    If (FxPos < FxEnd) And (SndPri[N] < FxPri) Then Exit;
    FxPri := SndPri[N];
    FxPos := SndOfs[N]; FxEnd := FxPos + SndLen[N];
    { flux arrete (premier son, reprise) : on le relance tout de suite }
    If StreamOn = 0 Then
    Begin
      StrRetry := NowMs;
      SndStart;
    End;
    Exit;
  End;
  If MdmFn = 0 Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := DllCall5(MdmFn, LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Boites de message                                                     }
{ ==================================================================== }

Procedure ShowMsg(Text, Cap : String);
Begin
  If TestMode <> 0 Then Exit;
  Modal := 1;
  PadQuiet;
  SndAhead;
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Modal := 0;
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
    If LLen < SizeOf(LBuf) - 1 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Procedure LMsgBox(Cap : String);
Begin
  If TestMode <> 0 Then Exit;
  Modal := 1;
  PadQuiet;
  SndAhead;
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Modal := 0;
End;

{ ==================================================================== }
{ Plateau : la tortue                                                   }
{ ==================================================================== }

Procedure AddPos(X2, Y2, Zz : LongInt);
Begin
  TX2[NPos] := X2; TY2[NPos] := Y2; TZ[NPos] := Zz;
  Inc(NPos);
End;

{ une rangee de tuiles (en tuiles entieres) de X1 a X2 a la ligne Y }
Procedure AddRow(X1, X2, Y, Zz : LongInt);
Var X : LongInt;
Begin
  For X := X1 To X2 Do AddPos(X * 2, Y * 2, Zz);
End;

Procedure BuildLayout;
Var Y, K, J, T : LongInt;
Begin
  NPos := 0;
  { etage 0 : 84 tuiles et les trois tuiles des extremites }
  AddRow(1, 12, 0, 0);
  AddRow(3, 10, 1, 0);
  AddRow(2, 11, 2, 0);
  AddRow(1, 12, 3, 0);
  AddRow(1, 12, 4, 0);
  AddRow(2, 11, 5, 0);
  AddRow(3, 10, 6, 0);
  AddRow(1, 12, 7, 0);
  AddPos(0, 7, 0);
  AddPos(26, 7, 0);
  AddPos(28, 7, 0);
  { etage 1 : 6 x 6 ; etage 2 : 4 x 4 ; etage 3 : 2 x 2 ; sommet }
  For Y := 1 To 6 Do AddRow(4, 9, Y, 1);
  For Y := 2 To 5 Do AddRow(5, 8, Y, 2);
  For Y := 3 To 4 Do AddRow(6, 7, Y, 3);
  AddPos(13, 7, 4);
  { ordre de dessin : etages croissants, puis lignes du haut vers le bas,
    puis de droite a gauche (le flanc d'une tuile est a sa gauche et en
    bas : la tuile voisine de gauche le recouvre) }
  For K := 0 To NT - 1 Do Order[K] := K;
  For K := 1 To NT - 1 Do
  Begin
    T := Order[K]; J := K - 1;
    While (J >= 0) And ((TZ[Order[J]] * 10000 + TY2[Order[J]] * 100 + (40 - TX2[Order[J]])) >
                        (TZ[T] * 10000 + TY2[T] * 100 + (40 - TX2[T]))) Do
    Begin
      Order[J + 1] := Order[J];
      Dec(J);
    End;
    Order[J + 1] := T;
  End;
End;

{ la tuile I est-elle libre ? }
Function IsFree(I : LongInt) : Boolean;
Var K : LongInt; Left, Right : Boolean;
Begin
  IsFree := False;
  Left := False; Right := False;
  For K := 0 To NT - 1 Do
    If (Alive[K] <> 0) And (K <> I) Then
    Begin
      If (TZ[K] = TZ[I] + 1) And (AbsI(TX2[K] - TX2[I]) < 2) And (AbsI(TY2[K] - TY2[I]) < 2) Then Exit;
      If (TZ[K] = TZ[I]) And (AbsI(TY2[K] - TY2[I]) < 2) Then
      Begin
        If TX2[K] = TX2[I] - 2 Then Left := True;
        If TX2[K] = TX2[I] + 2 Then Right := True;
      End;
    End;
  IsFree := Not (Left And Right);
End;

Function Match(A, B : LongInt) : Boolean;
Begin
  If (Kind[A] >= K_SEASON) Then Match := Kind[B] >= K_SEASON
  Else If (Kind[A] >= K_FLOWER) Then Match := (Kind[B] >= K_FLOWER) And (Kind[B] < K_SEASON)
  Else Match := Kind[A] = Kind[B];
End;

{ donne faisable : on vide un plateau plein en retirant des paires de
  tuiles libres, auxquelles on donne les figures dans cet ordre }
Procedure SndTick; Forward;

Procedure Deal;
Var K, J, T, N, A, B, Tries : LongInt; Ok : Boolean;
Begin
  { 72 paires : 2 de chaque figure ordinaire, fleurs et saisons }
  N := 0;
  For K := 0 To K_FLOWER - 1 Do
  Begin
    Pairs[N] := K; Pairs[N + 1] := K; Pairs[N + 2] := K; Pairs[N + 3] := K;
    N := N + 4;
  End;
  For K := K_FLOWER To K_SEASON + 3 Do
  Begin
    Pairs[N] := K;
    Inc(N);
  End;
  { melange des paires (les fleurs 34-35, 36-37 et les saisons 38-39,
    40-41 restent ensemble) }
  For K := 71 DownTo 1 Do
  Begin
    J := Rnd(K + 1);
    T := Pairs[K * 2]; Pairs[K * 2] := Pairs[J * 2]; Pairs[J * 2] := T;
    T := Pairs[K * 2 + 1]; Pairs[K * 2 + 1] := Pairs[J * 2 + 1]; Pairs[J * 2 + 1] := T;
  End;
  Tries := 0;
  Repeat
    Inc(Tries);
    For K := 0 To NT - 1 Do Alive[K] := 1;
    Ok := True;
    K := 0;
    While Ok And (K < 72) Do
    Begin
      N := 0;
      For J := 0 To NT - 1 Do
        If (Alive[J] <> 0) And IsFree(J) Then
        Begin
          Free[N] := J;
          Inc(N);
        End;
      If N < 2 Then Ok := False
      Else
      Begin
        A := Free[Rnd(N)];
        Repeat
          B := Free[Rnd(N)];
        Until B <> A;
        Kind[A] := Pairs[K * 2]; Kind[B] := Pairs[K * 2 + 1];
        DOrdA[K] := A; DOrdB[K] := B;
        Alive[A] := 0; Alive[B] := 0;
        { deux tuiles libres en meme temps : la seconde ne doit pas
          devenir libre seulement apres le retrait de la premiere }
        Inc(K);
        { la donne prend du temps : le son est nourri en cours de route }
        If (K And 7) = 0 Then SndTick;
      End;
    End;
  Until Ok Or (Tries > 200);
  For K := 0 To NT - 1 Do Alive[K] := 1;
  NRem := 0; Sel := -1; HintA := -1; HintB := -1;
End;

Function Remaining : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NT - 1 Do If Alive[K] <> 0 Then Inc(N);
  Remaining := N;
End;

{ paires jouables ; la premiere dans HintA, HintB }
Function CountMoves : LongInt;
Var K, J, N, C : LongInt;
Begin
  N := 0;
  For K := 0 To NT - 1 Do
    If (Alive[K] <> 0) And IsFree(K) Then
    Begin
      Free[N] := K;
      Inc(N);
    End;
  C := 0; HintA := -1; HintB := -1;
  For K := 0 To N - 2 Do
    For J := K + 1 To N - 1 Do
      If Match(Free[K], Free[J]) Then
      Begin
        If C = 0 Then
        Begin
          HintA := Free[K]; HintB := Free[J];
        End;
        Inc(C);
      End;
  CountMoves := C;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

{ coin bas gauche de la face de la tuile I }
Procedure TileXY(I : LongInt; Var X, Y : LongInt);
Begin
  X := OX + TX2[I] * (TW Div 2) + TZ[I] * Lift;
  Y := OY + (14 - TY2[I]) * (TH Div 2) + TZ[I] * Lift;
End;

{ figure de la grille 3 x 3 (0 en haut a gauche ... 8 en bas a droite) }
Function GridOf(N : LongInt) : String;
Begin
  Case N Of
    1 : GridOf := '4';
    2 : GridOf := '17';
    3 : GridOf := '048';
    4 : GridOf := '0268';
    5 : GridOf := '02468';
    6 : GridOf := '023568';
    7 : GridOf := '0243568';
    8 : GridOf := '01235678';
  Else
    GridOf := '012345678';
  End;
End;

Procedure GridXY(X, Y, Cell : LongInt; Var Px, Py : LongInt);
Begin
  Px := X + 8 + (Cell Mod 3) * 10;
  Py := Y + TH - 10 - (Cell Div 3) * 12;
End;

Procedure DrawFace(Hps, X, Y, K : LongInt);
Var G : String; J, Px, Py, N, C : LongInt;
Begin
  If K < K_BAMBOO Then
  Begin
    { cercles }
    G := GridOf(K + 1);
    For J := 1 To Length(G) Do
    Begin
      GridXY(X, Y, Ord(G[J]) - 48, Px, Py);
      If K = 0 Then
      Begin
        Disc(Hps, X + TW Div 2, Y + TH Div 2, 13, CLR_DARKBLUE);
        Disc(Hps, X + TW Div 2, Y + TH Div 2, 9, CLR_RED);
        Disc(Hps, X + TW Div 2, Y + TH Div 2, 4, CLR_DARKGREEN);
      End
      Else
      Begin
        Case J Mod 3 Of
          0 : C := CLR_DARKBLUE;
          1 : C := CLR_DARKGREEN;
        Else
          C := CLR_RED;
        End;
        Disc(Hps, Px, Py, 4, C);
      End;
    End;
  End
  Else If K < K_CHAR Then
  Begin
    { bambous }
    N := K - K_BAMBOO + 1;
    If N = 1 Then
    Begin
      { un bambou : une tige et ses noeuds }
      GBox(Hps, X + TW Div 2 - 3, Y + 6, X + TW Div 2 + 3, Y + TH - 7, CLR_DARKGREEN, DRO_FILL, 4);
      GLn(Hps, X + TW Div 2 - 4, Y + 16, X + TW Div 2 + 4, Y + 16, CLR_WHITE);
      GLn(Hps, X + TW Div 2 - 4, Y + 28, X + TW Div 2 + 4, Y + 28, CLR_WHITE);
      Disc(Hps, X + TW Div 2, Y + TH - 8, 4, CLR_RED);
    End
    Else
    Begin
      G := GridOf(N);
      For J := 1 To Length(G) Do
      Begin
        GridXY(X, Y, Ord(G[J]) - 48, Px, Py);
        If (N >= 5) And ((Ord(G[J]) - 48) = 4) Then C := CLR_RED Else C := CLR_DARKGREEN;
        GBox(Hps, Px - 2, Py - 5, Px + 2, Py + 5, C, DRO_FILL, 2);
        GLn(Hps, Px - 2, Py, Px + 2, Py, CLR_WHITE);
      End;
    End;
  End
  Else If K < K_WIND Then
  Begin
    { caracteres : le nombre, et dessous un signe rouge }
    N := K - K_CHAR + 1;
    TextXY(Hps, X + TW Div 2 - 4, Y + TH - 20, IStr(N), CLR_DARKBLUE, CLR_WHITE);
    GLn(Hps, X + 9, Y + 20, X + TW - 10, Y + 20, CLR_RED);
    GLn(Hps, X + 11, Y + 15, X + TW - 12, Y + 15, CLR_RED);
    GLn(Hps, X + TW Div 2, Y + 22, X + TW Div 2, Y + 6, CLR_RED);
    GLn(Hps, X + TW Div 2, Y + 13, X + 9, Y + 5, CLR_RED);
    GLn(Hps, X + TW Div 2, Y + 13, X + TW - 9, Y + 5, CLR_RED);
  End
  Else If K < K_DRAGON Then
  Begin
    { vents : Est, Sud, Ouest, Nord }
    Case K - K_WIND Of
      0 : G := 'E';
      1 : G := 'S';
      2 : G := 'O';
    Else
      G := 'N';
    End;
    GBox(Hps, X + 9, Y + 9, X + TW - 10, Y + TH - 10, CLR_DARKBLUE, DRO_OUTLINE, 6);
    TextXY(Hps, X + TW Div 2 - 4, Y + TH Div 2 - 8, G, CLR_DARKBLUE, CLR_WHITE);
  End
  Else If K < K_FLOWER Then
  Begin
    Case K - K_DRAGON Of
      0 :
        Begin
          { dragon rouge }
          GBox(Hps, X + 8, Y + 16, X + TW - 9, Y + 30, CLR_RED, DRO_OUTLINE, 0);
          GBox(Hps, X + 9, Y + 17, X + TW - 10, Y + 29, CLR_RED, DRO_OUTLINE, 0);
          GBox(Hps, X + TW Div 2 - 1, Y + 6, X + TW Div 2 + 1, Y + TH - 6, CLR_RED, DRO_FILL, 0);
        End;
      1 :
        Begin
          { dragon vert }
          GBox(Hps, X + 9, Y + 26, X + 16, Y + 36, CLR_DARKGREEN, DRO_FILL, 0);
          GBox(Hps, X + TW - 17, Y + 26, X + TW - 10, Y + 36, CLR_DARKGREEN, DRO_FILL, 0);
          GLn(Hps, X + 8, Y + 22, X + TW - 9, Y + 22, CLR_DARKGREEN);
          GBox(Hps, X + TW Div 2 - 1, Y + 6, X + TW Div 2 + 1, Y + 22, CLR_DARKGREEN, DRO_FILL, 0);
          GLn(Hps, X + TW Div 2, Y + 16, X + 9, Y + 7, CLR_DARKGREEN);
          GLn(Hps, X + TW Div 2, Y + 16, X + TW - 10, Y + 7, CLR_DARKGREEN);
        End;
    Else
      Begin
        { dragon blanc : double cadre bleu }
        GBox(Hps, X + 6, Y + 6, X + TW - 7, Y + TH - 7, CLR_DARKBLUE, DRO_OUTLINE, 0);
        GBox(Hps, X + 9, Y + 9, X + TW - 10, Y + TH - 10, CLR_BLUE, DRO_OUTLINE, 0);
      End;
    End;
  End
  Else If K < K_SEASON Then
  Begin
    { fleurs : petales autour d'un coeur jaune, et le numero }
    Case K - K_FLOWER Of
      0 : C := CLR_RED;
      1 : C := CLR_PINK;
      2 : C := CLR_BLUE;
    Else
      C := CLR_DARKPINK;
    End;
    Px := X + TW Div 2; Py := Y + TH Div 2 + 2;
    GLn(Hps, Px, Py, Px, Y + 5, CLR_DARKGREEN);
    Disc(Hps, Px - 6, Py, 5, C); Disc(Hps, Px + 6, Py, 5, C);
    Disc(Hps, Px, Py - 6, 5, C); Disc(Hps, Px, Py + 6, 5, C);
    Disc(Hps, Px, Py, 3, CLR_YELLOW);
    TextXY(Hps, X + 3, Y + TH - 18, IStr(K - K_FLOWER + 1), CLR_DARKRED, CLR_WHITE);
  End
  Else
  Begin
    { saisons : un arbre de la couleur de la saison, et le numero }
    Case K - K_SEASON Of
      0 : C := CLR_GREEN;
      1 : C := CLR_DARKGREEN;
      2 : C := CLR_BROWN;
    Else
      C := CLR_CYAN;
    End;
    Px := X + TW Div 2;
    GBox(Hps, Px - 2, Y + 5, Px + 2, Y + 18, CLR_BROWN, DRO_FILL, 0);
    Disc(Hps, Px, Y + 24, 10, C);
    TextXY(Hps, X + 3, Y + TH - 18, IStr(K - K_SEASON + 1), CLR_DARKBLUE, CLR_WHITE);
  End;
End;

Procedure DrawTile(Hps, I : LongInt);
Var X, Y, Bg : LongInt;
Begin
  TileXY(I, X, Y);
  { flanc (epaisseur) a gauche et en bas }
  GBox(Hps, X - Lift, Y - Lift, X + TW - 1 - Lift, Y + TH - 1 - Lift, CLR_DARKGRAY, DRO_FILL, 4);
  GBox(Hps, X - Lift, Y - Lift, X + TW - 1 - Lift, Y + TH - 1 - Lift, CLR_BLACK, DRO_OUTLINE, 4);
  If I = Sel Then Bg := CLR_YELLOW
  Else If (I = HintA) Or (I = HintB) Then Bg := CLR_CYAN
  Else Bg := CLR_WHITE;
  GBox(Hps, X, Y, X + TW - 1, Y + TH - 1, Bg, DRO_FILL, 4);
  GBox(Hps, X, Y, X + TW - 1, Y + TH - 1, CLR_BLACK, DRO_OUTLINE, 4);
  If Bg = CLR_WHITE Then DrawFace(Hps, X, Y, Kind[I])
  Else
  Begin
    { face eclairee : on dessine la figure puis on garde le cadre colore }
    GBox(Hps, X + 2, Y + 2, X + TW - 3, Y + TH - 3, CLR_WHITE, DRO_FILL, 2);
    DrawFace(Hps, X, Y, Kind[I]);
    GBox(Hps, X + 1, Y + 1, X + TW - 2, Y + TH - 2, Bg, DRO_OUTLINE, 3);
    GBox(Hps, X + 2, Y + 2, X + TW - 3, Y + TH - 3, Bg, DRO_OUTLINE, 2);
    GBox(Hps, X + 3, Y + 3, X + TW - 4, Y + TH - 4, Bg, DRO_OUTLINE, 0);
  End;
End;


Procedure PaintAll(H : LongInt);
Var Hps, K, I, N, M, X, Y : LongInt; Rc, Up : Array[0..3] Of LongInt; S : String;
Begin
  { Up : zone a redessiner ; les tuiles hors de cette zone ne sont pas
    dessinees (dessin partiel du curseur et du choix) }
  Up[0] := 0; Up[1] := 0; Up[2] := 0; Up[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Up));
  If Hps = 0 Then Exit;
  If (Up[2] <= Up[0]) Or (Up[3] <= Up[1]) Then
  Begin
    Up[0] := 0; Up[1] := 0; Up[2] := CW; Up[3] := CH;
  End;
  Dummy := WinFillRect(Hps, LongInt(@Up), CLR_DARKCYAN);
  OX := (CW - 15 * TW) Div 2 + Lift;
  OY := 26 + Lift;
  For K := 0 To NT - 1 Do
  Begin
    I := Order[K];
    If Alive[I] <> 0 Then
    Begin
      TileXY(I, X, Y);
      If (X - Lift - 4 < Up[2]) And (X + TW + 4 > Up[0]) And (Y - Lift - 4 < Up[3]) And (Y + TH + 4 > Up[1]) Then
        DrawTile(Hps, I);
    End;
    { tout le plateau : le son est nourri en cours de dessin }
    If (K And 7) = 7 Then SndTick;
  End;
  { curseur du clavier et de la manette : cadre rouge par-dessus tout }
  If (CurOn <> 0) And (Cur >= 0) And (Cur < NT) Then
    If Alive[Cur] <> 0 Then
    Begin
      TileXY(Cur, N, M);
      For K := 1 To 3 Do GBox(Hps, N - K, M - K, N + TW - 1 + K, M + TH - 1 + K, CLR_RED, DRO_OUTLINE, 4 + K);
    End;
  If Up[1] < 20 Then
  Begin
    N := Remaining;
    M := HintA; K := HintB;
    If Msg <> '' Then S := Msg
    Else S := 'Tuiles : ' + IStr(N) + '    Paires jouables : ' + IStr(CountMoves) + '    Partie n' + Chr(248) + ' ' +
              IStr(GameNo);
    HintA := M; HintB := K;
    Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := 20;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    TextXY(Hps, 8, 2, S, CLR_BLACK, CLR_PALEGRAY);
  End;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

{ dessin partiel : quand seuls le curseur, le choix, l'indice ou le
  message changent, on ne redessine que les tuiles touchees (et la barre
  d'etat), pas tout le plateau : une fleche tenue (repetition du clavier
  ou de la manette) reste fluide et le flux du son n'a pas de manque }
Var
  PSel, PCur, PCurOn, PHA, PHB : LongInt;
  PMsg : String;

Procedure InvalTile(I : LongInt);
Var Rc : Array[0..3] Of LongInt; X, Y : LongInt;
Begin
  If (Client = 0) Or (I < 0) Or (I >= NT) Then Exit;
  TileXY(I, X, Y);
  Rc[0] := X - Lift - 4; Rc[1] := Y - Lift - 4; Rc[2] := X + TW + 4; Rc[3] := Y + TH + 4;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 1);
End;

Procedure InvalStatus;
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := 20;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 1);
End;

Procedure PartBegin;
Begin
  PSel := Sel; PCur := Cur; PCurOn := CurOn; PHA := HintA; PHB := HintB; PMsg := Msg;
End;

Procedure PartEnd;
Begin
  If Client = 0 Then Exit;
  If PSel <> Sel Then
  Begin
    InvalTile(PSel); InvalTile(Sel);
  End;
  If (PCur <> Cur) Or (PCurOn <> CurOn) Then
  Begin
    InvalTile(PCur); InvalTile(Cur);
  End;
  If (PHA <> HintA) Or (PHB <> HintB) Then
  Begin
    InvalTile(PHA); InvalTile(PHB); InvalTile(HintA); InvalTile(HintB);
  End;
  If PMsg <> Msg Then InvalStatus;
End;

{ ==================================================================== }
{ Curseur : d'une tuile libre a l'autre                                 }
{ ==================================================================== }

{ centre de la face de la tuile I a l'ecran (Y vers le bas), sans OX }
Procedure TileC(I : LongInt; Var Px, Py : LongInt);
Begin
  Px := TX2[I] * (TW Div 2) + TZ[I] * Lift;
  Py := TY2[I] * (TH Div 2) - TZ[I] * Lift;
End;

Function Selectable(I : LongInt) : Boolean;
Begin
  Selectable := False;
  If (I < 0) Or (I >= NT) Then Exit;
  If Alive[I] = 0 Then Exit;
  Selectable := IsFree(I);
End;

{ tuile libre la plus proche de la tuile I dans la direction Dir
  (distance dans la direction + deux fois l'ecart de cote), -1 sinon }
Function NextInDir(I, Dir : LongInt) : LongInt;
Var K, Cx, Cy, Kx, Ky, P, Q, Sc, Best, BestSc : LongInt;
Begin
  Best := -1; BestSc := $7FFFFFFF;
  TileC(I, Cx, Cy);
  For K := 0 To NT - 1 Do
    If (K <> I) And (Alive[K] <> 0) Then
    Begin
      TileC(K, Kx, Ky);
      Case Dir Of
        D_LEFT : Begin P := Cx - Kx; Q := AbsI(Ky - Cy); End;
        D_RIGHT : Begin P := Kx - Cx; Q := AbsI(Ky - Cy); End;
        D_UP : Begin P := Cy - Ky; Q := AbsI(Kx - Cx); End;
      Else
        Begin P := Ky - Cy; Q := AbsI(Kx - Cx); End;
      End;
      If P > 4 Then
      Begin
        Sc := P + 2 * Q;
        If (Sc < BestSc) And IsFree(K) Then
        Begin
          Best := K; BestSc := Sc;
        End;
      End;
    End;
  NextInDir := Best;
End;

{ curseur sur une tuile libre : la plus proche de sa place, sinon la
  premiere dans l'ordre de lecture }
Procedure CurFix;
Var K, Cx, Cy, Kx, Ky, D, Best, BestD : LongInt;
Begin
  If Selectable(Cur) Then Exit;
  Best := -1; BestD := $7FFFFFFF;
  If (Cur >= 0) And (Cur < NT) Then TileC(Cur, Cx, Cy)
  Else
  Begin
    Cx := 0; Cy := 0;
  End;
  For K := 0 To NT - 1 Do
    If Selectable(K) Then
    Begin
      TileC(K, Kx, Ky);
      D := AbsI(Kx - Cx) + AbsI(Ky - Cy);
      If D < BestD Then
      Begin
        Best := K; BestD := D;
      End;
    End;
  Cur := Best;
End;

Procedure CurMove(Dir : LongInt);
Var N : LongInt;
Begin
  Inc(CurMoves);
  PartBegin;
  If (CurOn = 0) Or Not Selectable(Cur) Then
  Begin
    { premier appui : on montre le curseur }
    CurFix;
    CurOn := 1;
    PartEnd;
    Exit;
  End;
  N := NextInDir(Cur, Dir);
  If N >= 0 Then Cur := N;
  PartEnd;
End;

{ tuile libre suivante (D = 1) ou precedente (D = -1) dans l'ordre de
  lecture (ligne, puis colonne) }
Procedure CurCycle(D : LongInt);
Var K, Key, CKey, Best, BestK, First, FirstK : LongInt;
Begin
  PartBegin;
  If (CurOn = 0) Or Not Selectable(Cur) Then
  Begin
    CurFix;
    CurOn := 1;
    PartEnd;
    Exit;
  End;
  CKey := TY2[Cur] * 1000 + TX2[Cur] * 10 + TZ[Cur];
  Best := -1; First := -1;
  If D > 0 Then
  Begin
    BestK := $7FFFFFFF; FirstK := $7FFFFFFF;
  End
  Else
  Begin
    BestK := -1; FirstK := -1;
  End;
  For K := 0 To NT - 1 Do
    If (K <> Cur) And Selectable(K) Then
    Begin
      Key := TY2[K] * 1000 + TX2[K] * 10 + TZ[K];
      If D > 0 Then
      Begin
        If (Key > CKey) And (Key < BestK) Then Begin Best := K; BestK := Key; End;
        If Key < FirstK Then Begin First := K; FirstK := Key; End;
      End
      Else
      Begin
        If (Key < CKey) And (Key > BestK) Then Begin Best := K; BestK := Key; End;
        If Key > FirstK Then Begin First := K; FirstK := Key; End;
      End;
    End;
  If Best < 0 Then Best := First;
  If Best >= 0 Then Cur := Best;
  PartEnd;
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Procedure NewGame;
Begin
  GameNo := Seed Mod 100000;
  Seed := GameNo;
  Deal;
  Msg := ''; PadAsk := 0;
  CurFix;
  PlaySnd(SN_SHUFFLE);
  Redraw;
End;

Procedure Restart;
Var K : LongInt;
Begin
  For K := 0 To NT - 1 Do Alive[K] := 1;
  NRem := 0; Sel := -1; HintA := -1; HintB := -1;
  Msg := ''; PadAsk := 0;
  CurFix;
  PlaySnd(SN_SHUFFLE);
  Redraw;
End;

{ paires jouables, sans toucher a l'indice affiche }
Function MovesLeft : LongInt;
Var A, B : LongInt;
Begin
  A := HintA; B := HintB;
  MovesLeft := CountMoves;
  HintA := A; HintB := B;
End;

{ fin de partie : une boite, ou la barre d'etat si le coup vient de la
  manette (elle ne saurait pas fermer la boite) }
Procedure CheckEnd;
Var M : LongInt;
Begin
  If Remaining = 0 Then
  Begin
    PlaySnd(SN_WIN);
    PadRumble(30000, 30000, 25);
    Redraw;
    If FromPad <> 0 Then
      Msg := 'Bravo ! Toutes les tuiles sont retir' + Chr(130) + 'es.  Menu (Start) : nouvelle partie.'
    Else ShowMsg('Bravo ! Toutes les tuiles sont retir' + Chr(130) + 'es.', 'Mahjongg');
    Exit;
  End;
  M := CountMoves;
  HintA := -1; HintB := -1;
  If M = 0 Then
  Begin
    PlaySnd(SN_NOMOVE);
    Redraw;
    If FromPad <> 0 Then
      Msg := 'Plus aucune paire jouable (' + IStr(Remaining) + ' tuiles). Y : annuler, Menu : nouvelle partie.'
    Else
      ShowMsg('Plus aucune paire jouable (' + IStr(Remaining) + ' tuiles restent). Annulez des coups (Ctrl+Z) ou ' +
              'recommencez la partie.', 'Mahjongg');
  End;
End;

Function HitTile(X, Y : LongInt) : LongInt;
Var K, I, Tx, Ty : LongInt;
Begin
  HitTile := -1;
  For K := NT - 1 DownTo 0 Do
  Begin
    I := Order[K];
    If Alive[I] <> 0 Then
    Begin
      TileXY(I, Tx, Ty);
      If (X >= Tx - Lift) And (X < Tx + TW) And (Y >= Ty - Lift) And (Y < Ty + TH) Then
      Begin
        HitTile := I;
        Exit;
      End;
    End;
  End;
End;

{ choix de la tuile I (souris, Entree, bouton A) }
Procedure ClickTile(I : LongInt);
Begin
  PartBegin;
  HintA := -1; HintB := -1; Msg := ''; PadAsk := 0;
  If I < 0 Then
  Begin
    Sel := -1;
    PartEnd;
    Exit;
  End;
  If Not IsFree(I) Then
  Begin
    { tuile bloquee : petit son sourd }
    PlaySnd(SN_BLOCK);
    Sel := -1;
    PartEnd;
    Exit;
  End;
  If Sel = I Then
  Begin
    Sel := -1;
    PlaySnd(SN_UNSEL);
  End
  Else If (Sel >= 0) And Match(Sel, I) Then
  Begin
    Alive[Sel] := 0; Alive[I] := 0;
    Removed[NRem] := Sel; Removed[NRem + 1] := I;
    NRem := NRem + 2;
    Sel := -1;
    PlaySnd(SN_PAIR);
    PadRumble(12000, 12000, 4);
    CurFix;
    InvalTile(Removed[NRem - 2]); InvalTile(Removed[NRem - 1]);
    PartEnd;
    InvalStatus;
    CheckEnd;
    Exit;
  End
  Else If Sel >= 0 Then
  Begin
    { paire impossible : son d'erreur doux, la nouvelle tuile est choisie }
    PlaySnd(SN_ERR);
    Sel := I;
  End
  Else
  Begin
    PlaySnd(SN_CLICK);
    Sel := I;
  End;
  PartEnd;
End;

Procedure Click(X, Y : LongInt);
Var I : LongInt;
Begin
  I := HitTile(X, Y);
  { la souris cache le curseur, qui reste sur la tuile cliquee }
  If CurOn <> 0 Then InvalTile(Cur);
  If I >= 0 Then Cur := I;
  CurOn := 0;
  ClickTile(I);
End;

Procedure UndoPair;
Begin
  If NRem < 2 Then Exit;
  PartBegin;
  NRem := NRem - 2;
  Alive[Removed[NRem]] := 1; Alive[Removed[NRem + 1]] := 1;
  Sel := -1; HintA := -1; HintB := -1; Msg := '';
  PlaySnd(SN_UNDO);
  CurFix;
  InvalTile(Removed[NRem]); InvalTile(Removed[NRem + 1]);
  PartEnd;
  InvalStatus;
End;

Procedure Hint;
Begin
  PartBegin;
  Sel := -1; Msg := '';
  If CountMoves = 0 Then
  Begin
    PlaySnd(SN_NOMOVE);
    If FromPad <> 0 Then Msg := 'Aucune paire jouable.';
    PartEnd;
    If FromPad = 0 Then ShowMsg('Aucune paire jouable.', 'Mahjongg');
  End
  Else
  Begin
    PlaySnd(SN_HINT);
    PartEnd;
  End;
End;

{ ==================================================================== }
{ Options, menus                                                        }
{ ==================================================================== }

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
  SetMark(CM_SOUND, SoundOn <> 0); SetMark(CM_MUSIC, MusicOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
End;

Procedure SaveOpts;
Begin
  PrfPut('SOUND', SoundOn); PrfPut('MUSIC', MusicOn); PrfPut('PAD', PadUse); PrfPut('PADVIB', PadVib);
End;

{ chaine ASCIIZ de TGpInfo (64 octets au plus) }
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

{ Options -> Etat de la manette... }
Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue ' + Chr(133) +
         ' la souris et au clavier.');
    LMsgBox(Chr(144) + 'tat de la manette');
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + Chr(147) + 'leur USB utilisable.');
    LMsgBox(Chr(144) + 'tat de la manette');
    Exit;
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall5(FnPoll, PadIdx, LongInt(@GpSt), 0, 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := 0;
  If FnCount <> 0 Then N := DllCall5(FnCount, 0, 0, 0, 0, 0);
  If PadUse <> 0 Then LAdd('Le jeu utilise la manette 1.' + Chr(10))
  Else LAdd('Le jeu n''utilise pas la manette (Options -> Utiliser la manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te (' + IStr(GpSt[8]) +
                       ' rapports re' + Chr(135) + 'us).' + Chr(10))
  Else LAdd('Connexion : aucune manette branch' + Chr(130) + 'e.' + Chr(10));
  If (N > 0) And (FnInfo <> 0) And (DllCall5(FnInfo, PadIdx, LongInt(@GpInf), 0, 0, 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N) + '.');
  LMsgBox(Chr(144) + 'tat de la manette');
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquer une tuile libre, puis sa pareille.' + Chr(10) + Chr(10));
  LAdd('Clavier : fl' + Chr(138) + 'ches = d' + Chr(130) + 'placer le curseur (cadre rouge) d''une tuile libre ' +
       Chr(133) + ' l''autre ; Entr' + Chr(130) + 'e ou Espace = choisir la tuile ; ' +
       Chr(144) + 'chap = annuler le choix ; I = indice ; Ctrl+Z = annuler ; F2 = nouvelle partie ; ' +
       'F1 = r' + Chr(138) + 'gles.' + Chr(10) + Chr(10));
  LAdd('Manette : croix ou stick gauche = d' + Chr(130) + 'placer le curseur ; A = choisir ou apparier ; ' +
       'B = annuler le choix ; X = indice ; Y = annuler la derni' + Chr(138) + 're paire ; LB / RB = tuile libre ' +
       'pr' + Chr(130) + 'c' + Chr(130) + 'dente / suivante ; ');
  LAdd('Menu (Start) = nouvelle partie ; Affichage (Back) = recommencer la partie (si une partie est en cours, ' +
       'A confirme et B renonce, dans la barre d''' + Chr(130) + 'tat).' + Chr(10) + Chr(10));
  LAdd('Options : Sons, Musique de fond (air pentatonique original au guzheng et ' + Chr(133) +
       ' la fl' + Chr(150) + 'te), manette et vibrations ; r' + Chr(130) + 'glages gard' + Chr(130) +
       's dans OS2.INI.');
  LMsgBox('Mahjongg - Clavier et manette');
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

Procedure Command(Id : LongInt); Forward;

{ un etat de la manette : branchee (Cn), boutons (B), stick gauche (Lx,
  Ly : Ly > 0 vers le haut) ; appele a chaque tic par PadPoll, et par
  les essais avec des etats fabriques }
Procedure PadInput(Cn, B, Lx, Ly : LongInt);
Var Nw, Dir, Ax, Ay : LongInt;
Begin
  If Cn <> PadConn Then
  Begin
    PadConn := Cn; PadPrev := B; PadDirH := 0; PadRep := 0; PadAsk := 0;
    If Cn <> 0 Then Msg := 'Manette branch' + Chr(130) + 'e : croix pour le curseur, A pour choisir.'
    Else Msg := 'Manette d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Redraw;
    Exit;
  End;
  If Cn = 0 Then Exit;
  Nw := B And Not PadPrev;
  PadPrev := B;
  FromPad := 1;
  { question de la barre d'etat (1 : nouvelle partie, 2 : recommencer) }
  If PadAsk <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then
    Begin
      If PadAsk = 1 Then
      Begin
        PadAsk := 0;
        Command(CM_NEW);
      End
      Else
      Begin
        PadAsk := 0;
        Command(CM_RESTART);
      End;
    End
    Else If (Nw And (GB_B Or GB_MENU Or GB_VIEW)) <> 0 Then
    Begin
      PadAsk := 0;
      Msg := 'La partie continue.';
      Redraw;
    End;
    PadDirH := 0;
    FromPad := 0;
    Exit;
  End;
  If (Nw And GB_A) <> 0 Then
  Begin
    If (CurOn = 0) Or Not Selectable(Cur) Then
    Begin
      CurFix;
      CurOn := 1;
      Redraw;
    End
    Else ClickTile(Cur);
  End
  Else If (Nw And GB_B) <> 0 Then
  Begin
    If Sel >= 0 Then PlaySnd(SN_UNSEL);
    Sel := -1; HintA := -1; HintB := -1; Msg := '';
    Redraw;
  End
  Else If (Nw And GB_X) <> 0 Then Command(CM_HINT)
  Else If (Nw And GB_Y) <> 0 Then Command(CM_UNDO)
  Else If (Nw And GB_LB) <> 0 Then CurCycle(-1)
  Else If (Nw And GB_RB) <> 0 Then CurCycle(1)
  Else If (Nw And GB_MENU) <> 0 Then
  Begin
    If (NRem > 0) And (Remaining > 0) And (MovesLeft > 0) Then
    Begin
      PadAsk := 1;
      Msg := 'Nouvelle partie ?  A : oui    B : non';
      Redraw;
    End
    Else Command(CM_NEW);
  End
  Else If (Nw And GB_VIEW) <> 0 Then
  Begin
    If NRem > 0 Then
    Begin
      PadAsk := 2;
      Msg := 'Recommencer cette partie ?  A : oui    B : non';
      Redraw;
    End;
  End;
  { direction : croix, sinon stick gauche (axe dominant) ; repetition
    apres 10 tics (0,3 s), puis tous les 4 (0,12 s) }
  Dir := 0;
  If (B And GB_LEFT) <> 0 Then Dir := D_LEFT
  Else If (B And GB_RIGHT) <> 0 Then Dir := D_RIGHT
  Else If (B And GB_UP) <> 0 Then Dir := D_UP
  Else If (B And GB_DOWN) <> 0 Then Dir := D_DOWN
  Else
  Begin
    Ax := AbsI(Lx); Ay := AbsI(Ly);
    If MaxI(Ax, Ay) >= GP_DZ Then
    Begin
      If Ax >= Ay Then
      Begin
        If Lx > 0 Then Dir := D_RIGHT Else Dir := D_LEFT;
      End
      Else If Ly > 0 Then Dir := D_UP Else Dir := D_DOWN;
    End;
  End;
  If Dir <> PadDirH Then
  Begin
    PadDirH := Dir;
    If Dir <> 0 Then
    Begin
      CurMove(Dir);
      PadRep := 10;
    End;
  End
  Else If Dir <> 0 Then
  Begin
    Dec(PadRep);
    If PadRep <= 0 Then
    Begin
      CurMove(Dir);
      PadRep := 4;
    End;
  End;
  FromPad := 0;
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If (RumbleT = 0) And (FnRumble <> 0) Then Dummy := DllCall5(FnRumble, PadIdx, 0, 0, 0, 0);
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := DllCall5(FnPoll, PadIdx, LongInt(@GpSt), 0, 0, 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  PadInput(Cn, GpSt[1], GpSt[2], GpSt[3]);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      Begin
        Seed := Seed + 7919;
        NewGame;
      End;
    CM_RESTART : Restart;
    CM_UNDO : UndoPair;
    CM_HINT : Hint;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        If SoundOn = 0 Then FxEnd := FxPos;
        SetMarks; SaveOpts;
      End;
    CM_MUSIC :
      Begin
        MusicOn := 1 - MusicOn;
        { sans musique, les bruitages passent par MDMPLAY (sans le retard
          de l'anneau du flux) ; avec, le flux reprend au tic suivant }
        If MusicOn = 0 Then SndStop Else StrRetry := 0;
        SetMarks; SaveOpts;
      End;
    CM_PADUSE :
      Begin
        PadUse := 1 - PadUse;
        If PadUse = 0 Then
        Begin
          PadQuiet;
          PadConn := 0;
        End;
        SetMarks; SaveOpts;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        If PadVib = 0 Then PadQuiet;
        SetMarks; SaveOpts;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES : ShowMsg('Retirez les tuiles par paires semblables. Une tuile est libre si rien ne la recouvre et si ' +
                       'son cote gauche ou droit est degage. Deux fleurs, ou deux saisons, forment une paire. ' +
                       'I : indice, Ctrl+Z : annuler, F2 : nouvelle partie.', 'Mahjongg - Regles');
    CM_KEYS : ShowKeys;
    CM_ABOUT : ShowMsg('Mahjongg pour OS2-Zero (Presentation Manager) : 144 tuiles, disposition de la tortue, ' +
                       'donnes toujours faisables, manette, sons et musique de fond pentatonique originale. ' +
                       'Programme ecrit en Pascal et compile par OS2PC.',
                       'A propos de Mahjongg');
  End;
End;

{ clavier : rend False si la touche n'est pas pour le jeu }
Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, C, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); C := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If ((Fl And KC_CTRL) <> 0) And ((C = 26) Or (C = Ord('z')) Or (C = Ord('Z'))) Then
  Begin
    Command(CM_UNDO);
    Exit;
  End;
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_LEFT : Begin CurMove(D_LEFT); Exit; End;
      VK_RIGHT : Begin CurMove(D_RIGHT); Exit; End;
      VK_UP : Begin CurMove(D_UP); Exit; End;
      VK_DOWN : Begin CurMove(D_DOWN); Exit; End;
      VK_NEWLINE, VK_ENTER, VK_SPACE :
        Begin
          If (CurOn = 0) Or Not Selectable(Cur) Then
          Begin
            CurFix;
            CurOn := 1;
            Redraw;
          End
          Else ClickTile(Cur);
          Exit;
        End;
      VK_ESC :
        Begin
          If Sel >= 0 Then PlaySnd(SN_UNSEL);
          Sel := -1; HintA := -1; HintB := -1; Msg := ''; PadAsk := 0;
          Redraw;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
    If (C = Ord('i')) Or (C = Ord('I')) Then
    Begin
      Command(CM_HINT);
      Exit;
    End;
  KeyChar := False;
End;

{ son ecrit d'avance : a chaque tic, mais aussi apres un dessin ou une
  touche (PM ne donne WM_TIMER que si la file est vide : une rafale de
  touches avec leurs dessins affamerait le flux) ; tant que le jeu, un
  de ses menus ou une de ses boites est devant (fenetre reduite ou autre
  programme actif : le flux s'arrete) }
Procedure SndTick;
Begin
  If (WinQueryWindowULong(Frame, QWL_STYLE) And WS_MINIMIZED) <> 0 Then SndPump(False)
  Else SndPump((Modal <> 0) Or (MenuUp <> 0) Or (WinQueryActiveWindow(HWND_DESKTOP) = Frame));
End;

Function MainProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Act : Boolean;
Begin
  MainProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT :
      Begin
        PaintAll(H);
        SndTick;
      End;
    WM_TIMER :
      If Lo16(Mp1) = 1 Then
      Begin
        Act := (WinQueryActiveWindow(HWND_DESKTOP) = Frame) And
               ((WinQueryWindowULong(Frame, QWL_STYLE) And WS_MINIMIZED) = 0);
        { manette lue seulement quand le jeu est devant (ni menu, ni boite) }
        If (Modal = 0) And (MenuUp = 0) And Act Then PadPoll Else PadQuiet;
        SndTick;
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        SndTick;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU :
      Begin
        { le menu se dessine sans que les tics arrivent : son d'avance }
        MenuUp := 1;
        SndAhead;
      End;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      Begin
        If KeyChar(Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
        SndTick;
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Check(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    Log('OK    ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('ECHEC ' + S);
  End;
End;

{ un appui bref sur des boutons de la manette (appui puis relachement) }
Procedure PadPress(B : LongInt);
Begin
  PadInput(1, B, 0, 0);
  PadInput(1, 0, 0, 0);
End;

{ amene le curseur sur la tuile T par RB (tuile libre suivante) ; rend
  le nombre d'appuis, -1 si la tuile n'est jamais atteinte }
Function PadGoTo(T : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (Cur <> T) And (N < 150) Do
  Begin
    PadPress(GB_RB);
    Inc(N);
  End;
  If Cur = T Then PadGoTo := N Else PadGoTo := -1;
End;

Procedure RunTests;
Var
  K, J, N, P, Q, A, B, G, Px, Py, Qx, Qy, Cnt, Mx, Sum, E, V, Sil, MaxSil, T0, T1, Wins, Navs, Bad, Reached : LongInt;
  Cnt42 : Array[0..41] Of LongInt;
  Seen : Array[0..NT - 1] Of Byte;
  Stack : Array[0..NT - 1] Of LongInt;
  Ok : Boolean;
Begin
  TOk := 0; TBad := 0;
  Log('MAHJONGG /TEST : debut');
  { 1. donne }
  Seed := 12345;
  NewGame;
  For K := 0 To 41 Do Cnt42[K] := 0;
  For K := 0 To NT - 1 Do Inc(Cnt42[Kind[K]]);
  Ok := True;
  For K := 0 To K_FLOWER - 1 Do If Cnt42[K] <> 4 Then Ok := False;
  For K := K_FLOWER To 41 Do If Cnt42[K] <> 1 Then Ok := False;
  Check(Ok, 'donne : 34 figures x 4, 4 fleurs et 4 saisons');
  Check(Remaining = 144, 'donne : 144 tuiles');
  N := MovesLeft;
  Check(N > 0, 'donne : ' + IStr(N) + ' paires jouables au depart');
  { 2. curseur }
  Cur := -1; CurOn := 1;
  CurFix;
  Check(Selectable(Cur), 'curseur : place sur une tuile libre (' + IStr(Cur) + ')');
  Ok := True;
  For K := D_LEFT To D_DOWN Do
  Begin
    P := Cur;
    CurMove(K);
    If Not Selectable(Cur) Then Ok := False;
    If Cur <> P Then
    Begin
      TileC(P, Px, Py); TileC(Cur, Qx, Qy);
      Case K Of
        D_LEFT : If Qx >= Px Then Ok := False;
        D_RIGHT : If Qx <= Px Then Ok := False;
        D_UP : If Qy >= Py Then Ok := False;
        D_DOWN : If Qy <= Py Then Ok := False;
      End;
    End;
  End;
  Check(Ok, 'curseur : les 4 directions vont vers une tuile libre dans le bon sens');
  { toutes les tuiles libres atteignables par les fleches, depuis le curseur }
  For K := 0 To NT - 1 Do Seen[K] := 0;
  N := 0; Seen[Cur] := 1; Stack[0] := Cur; Q := 1; Reached := 1;
  While Q > 0 Do
  Begin
    Dec(Q);
    P := Stack[Q];
    For K := D_LEFT To D_DOWN Do
    Begin
      J := NextInDir(P, K);
      If (J >= 0) And (Seen[J] = 0) Then
      Begin
        Seen[J] := 1; Stack[Q] := J; Inc(Q); Inc(Reached);
      End;
    End;
  End;
  N := 0;
  For K := 0 To NT - 1 Do If Selectable(K) Then Inc(N);
  Check(Reached = N, 'curseur : ' + IStr(Reached) + ' tuiles libres sur ' + IStr(N) + ' atteintes par les fleches');
  { 3. manette simulee }
  PadUse := 1; PadConn := 0;
  PadInput(1, 0, 0, 0);
  Check(PadConn = 1, 'manette : branchement vu');
  N := CountMoves;
  A := HintA; B := HintB;
  HintA := -1; HintB := -1;
  Cur := A; CurOn := 1;
  PadPress(GB_A);
  Check(Sel = A, 'manette : A choisit la tuile du curseur');
  PadPress(GB_B);
  Check(Sel = -1, 'manette : B annule le choix');
  PadPress(GB_A);
  Cur := B;
  PadPress(GB_A);
  Check((Alive[A] = 0) And (Alive[B] = 0) And (NRem = 2), 'manette : A sur la pareille retire la paire');
  Check(Selectable(Cur), 'manette : curseur replace sur une tuile libre apres la paire');
  PadPress(GB_Y);
  Check((NRem = 0) And (Alive[A] = 1) And (Alive[B] = 1), 'manette : Y annule la paire');
  PadPress(GB_X);
  Check((HintA >= 0) And (HintB >= 0), 'manette : X montre un indice');
  P := Cur;
  K := NextInDir(P, D_RIGHT);
  PadPress(GB_RIGHT);
  Check(Cur = K, 'manette : croix droite (' + IStr(P) + ' -> ' + IStr(Cur) + ')');
  P := Cur;
  K := NextInDir(P, D_LEFT);
  PadInput(1, 0, -30000, 0); PadInput(1, 0, 0, 0);
  Check(Cur = K, 'manette : stick a gauche (' + IStr(P) + ' -> ' + IStr(Cur) + ')');
  P := Cur;
  K := NextInDir(P, D_UP);
  PadInput(1, 0, 0, 30000); PadInput(1, 0, 0, 0);
  Check(Cur = K, 'manette : stick vers le haut (' + IStr(P) + ' -> ' + IStr(Cur) + ')');
  PadInput(1, 0, 5000, -5000); PadInput(1, 0, 0, 0);
  Check(Cur = K, 'manette : stick dans la zone morte, curseur immobile');
  CurMoves := 0;
  For K := 1 To 20 Do PadInput(1, GB_DOWN, 0, 0);
  PadInput(1, 0, 0, 0);
  Check(CurMoves = 4, 'manette : croix tenue 20 tics = ' + IStr(CurMoves) + ' pas (0, 0,3 s, puis 0,12 s)');
  P := Cur;
  PadPress(GB_RB);
  Q := Cur;
  PadPress(GB_LB);
  Check((Q <> P) And Selectable(Q) And (Cur = P), 'manette : RB puis LB (tuile suivante, puis retour)');
  { Start pendant une partie : question, B renonce, A confirme }
  N := CountMoves; A := HintA; B := HintB; HintA := -1; HintB := -1;
  Cur := A; PadPress(GB_A); Cur := B; PadPress(GB_A);
  G := GameNo;
  PadPress(GB_MENU);
  Check(PadAsk = 1, 'manette : Start pendant une partie pose la question');
  PadPress(GB_B);
  Check((PadAsk = 0) And (NRem = 2), 'manette : B garde la partie');
  PadPress(GB_VIEW);
  PadPress(GB_A);
  Check((NRem = 0) And (GameNo = G) And (Remaining = 144), 'manette : Affichage puis A recommence la partie');
  Cur := A; PadPress(GB_A); Cur := B; PadPress(GB_A);
  PadPress(GB_MENU);
  PadPress(GB_A);
  Check((NRem = 0) And (GameNo <> G) And (Remaining = 144), 'manette : Start puis A donne une nouvelle partie');
  PadInput(0, 0, 0, 0);
  Check(PadConn = 0, 'manette : debranchement vu');
  PadInput(1, 0, 0, 0);
  { 4. parties entieres a la manette : la solution de la donne (ordre de
    construction), le curseur amene par RB }
  Wins := 0; Navs := 0; Bad := 0;
  For G := 1 To 5 Do
  Begin
    Seed := G * 1111;
    NewGame;
    For K := 0 To 71 Do
    Begin
      A := DOrdA[K]; B := DOrdB[K];
      N := PadGoTo(A);
      If N < 0 Then Inc(Bad) Else Navs := Navs + N;
      PadPress(GB_A);
      N := PadGoTo(B);
      If N < 0 Then Inc(Bad) Else Navs := Navs + N;
      PadPress(GB_A);
    End;
    If Remaining = 0 Then Inc(Wins);
    Log('      partie ' + IStr(GameNo) + ' : ' + IStr(144 - Remaining) + ' tuiles retirees ; ' + Msg);
  End;
  Check((Wins = 5) And (Bad = 0), 'parties a la manette : ' + IStr(Wins) + ' gagnees sur 5, ' + IStr(Navs) +
        ' appuis sur RB, ' + IStr(Bad) + ' tuile(s) jamais atteinte(s)');
  Check(Copy(Msg, 1, 5) = 'Bravo', 'victoire a la manette annoncee dans la barre d''etat');
  { 5. sons }
  Ok := True;
  For K := 0 To NSND - 1 Do
  Begin
    Mx := 0;
    For J := SndOfs[K] To SndOfs[K] + SndLen[K] - 1 Do If AbsI(SndBuf[J] - 128) > Mx Then Mx := AbsI(SndBuf[J] - 128);
    Log('      son ' + IStr(K) + ' : ' + IStr(SndLen[K] * 1000 Div SndRate) + ' ms, crete ' + IStr(Mx));
    If (SndLen[K] = 0) Or (Mx < 10) Or (Mx > 100) Then Ok := False;
  End;
  Check(Ok, 'sons : ' + IStr(NSND) + ' bruitages fabriques (' + IStr(NSndBuf) + ' octets)');
  { 6. musique : une boucle entiere }
  MusInit;
  Mx := 0; Sum := 0; Sil := 0; MaxSil := 0;
  T0 := NowMs;
  For K := 1 To NBar * 8 * MStep Do
  Begin
    V := MusSample(E);
    If AbsI(V) > Mx Then Mx := AbsI(V);
    Sum := Sum + AbsI(V);
    If AbsI(V) < 2 Then
    Begin
      Inc(Sil);
      If Sil > MaxSil Then MaxSil := Sil;
    End
    Else Sil := 0;
  End;
  T1 := NowMs;
  N := NBar * 8 * MStep;
  Log('      musique : ' + IStr(N) + ' echantillons (' + IStr(N Div SndRate) + ' s), crete ' + IStr(Mx) +
      ', moyenne ' + IStr(Sum Div N) + ', plus long silence ' + IStr(MaxSil * 1000 Div SndRate) + ' ms, ' +
      IStr(NPluck) + ' cordes pincees, ' + IStr(NBlow) + ' notes de flute, synthese en ' + IStr(T1 - T0) + ' ms');
  Check((Mx >= 20) And (Mx <= 110), 'musique : niveau modere (crete ' + IStr(Mx) + ' sur 127)');
  Check(Sum Div N >= 3, 'musique : jamais muette longtemps (moyenne ' + IStr(Sum Div N) + ')');
  Check(MaxSil < SndRate Div 2, 'musique : aucun silence de plus de 0,5 s');
  Check((NPluck = 68 + 20) And (NBlow = 29), 'musique : ' + IStr(NPluck) + ' cordes et ' + IStr(NBlow) +
        ' notes de flute par boucle');
  Check((MStepN = 0) And (MSmp = 0), 'musique : boucle de 16 mesures revenue au debut');
  { 7. anneau du flux : musique et bruitage melanges, stereo 16 bits }
  MusInit;
  SoundOn := 1; MusicOn := 1;
  FxPos := SndOfs[SN_PAIR]; FxEnd := FxPos + SndLen[SN_PAIR];
  FillChar(SRing, RingBytes, 0); LastL := 0; LastR := 0; Fed := 0;
  Synth(4000);
  Mx := 0;
  For K := 0 To 4000 * 8 - 1 Do
  Begin
    V := SRing[K * 2] Or (SRing[K * 2 + 1] Shl 8);
    If V >= 32768 Then V := V - 65536;
    If AbsI(V) > Mx Then Mx := AbsI(V);
  End;
  Check((Mx > 4000) And (Mx < 32000) And (FxPos = FxEnd), 'flux : 44 100 Hz stereo 16 bits, crete ' + IStr(Mx) +
        ', bruitage joue en entier');
  Log('MAHJONGG /TEST : ' + IStr(TOk) + ' reussis, ' + IStr(TBad) + ' echecs');
End;

Var
  Fl, H0, H1, H2, H3, Sw, Sh, M, K, E, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  SoundOn := 1; MusicOn := 1; TestMode := 0; Modal := 0; MenuUp := 0; FromPad := 0;
  Cur := -1; CurOn := 0; CurMoves := 0; Msg := ''; Client := 0; Frame := 0;
  PadOk := 0; GpMod := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
  PadDirH := 0; PadRep := 0; PadAsk := 0;
  MdmFn := 0; FnStream := 0; FnFeed := 0; FnStop := 0; StreamOn := 0; StrRetry := 0; Fed := 0;
  FxPos := 0; FxEnd := 0; FxPri := 0; SndCur := 0; SndEnd := 0;
  Sel := -1; HintA := -1; HintB := -1; NRem := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/TEST' Then TestMode := 1;
  End;
  BuildLayout;
  MakeSounds;
  MusInit;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  { reglages gardes (OS2.INI), puis les parametres }
  SoundOn := PrfInt('SOUND', 1); MusicOn := PrfInt('MUSIC', 1);
  PadUse := PrfInt('PAD', 1); PadVib := PrfInt('PADVIB', 1);
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/NOSOUND' Then
    Begin
      SoundOn := 0;
      MusicOn := 0;
    End;
    If S = '/NOMUSIC' Then MusicOn := 0;
  End;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    { manette deja branchee : pas de message de branchement }
    FillChar(GpSt, SizeOf(GpSt), 0);
    If (DllCall5(FnPoll, PadIdx, LongInt(@GpSt), 0, 0, 0) = 0) And (GpSt[0] = 1) Then
    Begin
      PadConn := 1;
      PadPrev := GpSt[1];
    End;
  End;
  MdmInit;
  Dummy := WinRegisterClass(Hab, Z('MAHJONGG'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('MAHJONGG'), Z2('Mahjongg Solitaire'), 0, 0, 0,
                              LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_RESTART, '~Recommencer la partie');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_HINT, '~Indice' + Chr(9) + 'I');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_TEXT, 0, CM_MUSIC, '~Musique de fond');
  MItem(MIS_SEPARATOR, 0, 0, '');
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, 'Utiliser la ma~nette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations de la manette');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + '~tat de la manette...');
  MenuClose(H3, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~Regles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Clavier et manette');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Mahjongg');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  SetMarks;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, MaxI(0, Sh - 470), MinI(Sw, 640), MinI(Sh, 470),
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, 30);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := DllCall5(FnClose, 0, 0, 0, 0, 0);
  End;
  SndStop;
  Dummy := WinDestroyWindow(Frame);
END.
