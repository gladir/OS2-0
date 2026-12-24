{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ECHECS - jeu d'echecs contre l'ordinateur pour le
                Presentation Manager d'OS/2-0.
}

Program ECHECS;

{$R-,S-,I-}

{ Compilation : OS2PC ECHECS.PAS   (produit ECHECS.EXE)

  Jeu d'echecs du dossier Jeux du bureau (Systeme OS2-Zero, Jeux). Toutes les
  regles : deplacements, prises, roque (petit et grand), prise en
  passant, promotion (en dame), echec, echec et mat, pat, regle des
  50 coups et materiel insuffisant.

  L'ordinateur joue les noirs (ou les blancs : Options, Jouer avec les
  noirs ; ou personne : Deux joueurs). Recherche alpha-beta (negamax) a
  profondeur 1, 2 ou 3 selon le niveau, suivie d'une recherche des prises
  (quiescence) ; evaluation : materiel et position des pieces.

  Souris : cliquer une piece (ses cases d'arrivee sont marquees), puis la
  case d'arrivee. Clavier : F2 nouvelle partie, Ctrl+Z annuler le dernier
  coup (et la reponse de l'ordinateur).
  Notation des coups (francaise) : R roi, D dame, T tour, F fou,
  C cavalier ; "Cg1-f3", "e5xd6", "O-O", "+" echec, "#" mat.

  Jeu en ligne (Partie -> Jouer en ligne...) : a deux, par le Serveur de
  jeux d'OS2-Zero (GAMESRV.EXE, protocole GNP/1 sur TCP 7700, jeu
  "CHESS"). GAMENET.DLL n'est chargee qu'a ce moment (DosLoadModule,
  fonctions cherchees par nom et appelees par NetCall) ; sa boite "Jouer
  en ligne" demande le serveur, le joueur et le mot de passe (ou une clef
  .GSK, ou rien pour un invite) et rend la main quand l'adversaire est la.
  La place 0 du salon a les blancs et commence ; l'echiquier est tourne
  pour celui qui a les noirs. Paquets (premier octet : une lettre) :
    'M' n(2) depart arrivee promotion : le coup numero n (demi-coups
        depuis le debut) ; le recepteur verifie que n est attendu et que
        le coup est dans ses coups legaux, sinon la partie s'arrete ;
    'O' : abandon (Nouvelle partie ou Quitter pendant la partie).
  Mat, pat et nulles (50 coups, materiel insuffisant) sont reconnus des
  deux cotes avec les memes regles ; chacun envoie son resultat au
  serveur (GnResult : 1 gagne, 0 perdu, 2 nul), qui tient le classement.
  Un adversaire qui quitte (ou dont la connexion tombe) perd par forfait.
  Une minuterie de 100 ms lit le reseau (GnNext, 16 trames au plus par
  tic, jamais d'attente). Pas d'annulation, de niveau ni d'ordinateur
  pendant une partie en ligne.

  Vue 3D (Options -> Vue 3D, demande 158) : l'echiquier est vu en
  perspective, de derriere les blancs (ou les noirs quand on joue les
  noirs). Projection : camera horizontale a la hauteur Hc3 (en cases),
  a D3 cases devant le bord le plus proche, focale F3 (points) ; une case
  (X, Z) du plateau (X de -4 a 4 de gauche a droite, Z de 0 a 8 vers le
  fond) et une hauteur Y vont a l'ecran (y vers le bas) en
    x = Cx3 + X * F3 / (Z + D3)
    y = Yh3 + (Hc3 - Y) * F3 / (Z + D3).
  Les verticales restent verticales (objectif decentre, comme une chambre
  photographique). Le plateau est calcule point par point par la
  projection inverse (Z + D3 = Hc3 * F3 / (y - Yh3), X = (x - Cx3) *
  (Z + D3) / F3) : c'est aussi elle qui donne la case d'un clic. Les
  pieces sont des solides de revolution (profils en centiemes de case :
  tranches de rayon r a la hauteur h) dessines du fond vers l'avant, avec
  leur ombre portee sur le plateau ; le cavalier a une tete profilee
  (tournee vers la gauche pour les blancs, la droite pour les noirs). Le
  modele se dessine dans une image en memoire de 8 bits (Fb3) avec les 16
  couleurs de la VGA seulement ; les degrades sont tramees (matrice de
  Bayer 4 x 4), lisibles en 16 couleurs. Ob3 garde, pour chaque point, la
  piece dessinee : un clic sur une piece choisit sa case. L'image est
  recopiee par GpiDrawBits ; la vue 2D reste celle par defaut.

  Sons (Options -> Sons) : fabriques au demarrage (8 bits, 11025 Hz,
  ondes triangulaires et bruit, enveloppes percussives) et joues par
  MDM.DLL, chargee a l'execution (DosLoadModule, MDMPLAY) : sans le
  composant Multimedia, le jeu reste muet. Piece posee (chaque coup, le
  sien comme celui de l'ordinateur), prise, echec, petit air de fin de
  partie (mat, pat, nulle) et son doux pour un coup refuse.

  Manette de jeu (menu Manette, GAMEPAD.DLL chargee a l'execution comme
  dans les autres jeux) : la croix ou le stick deplacent le curseur de
  case (cadre rouge, en 2D comme en 3D ; repetition quand on la tient) ;
  A choisit la piece puis la case d'arrivee, B annule la selection, X
  annule le coup, Y passe de la vue 2D a la vue 3D, Menu (Start) :
  nouvelle partie (confirmee par A pendant une partie), Affichage :
  demonstration. Au clavier : fleches (curseur), Entree ou Espace (comme
  A), Echap (comme B).

  Demonstration (Partie -> Demonstration) : l'ordinateur joue les deux
  camps avec le moteur du jeu (niveau choisi, moyen au plus, et un peu
  de hasard entre des coups presque egaux pour que les parties varient),
  un coup a peu pres chaque seconde (minuterie 3, 50 ms) ; apres un mat,
  une nulle ou 200 demi-coups, une nouvelle partie commence trois
  secondes plus tard. Un clic, une touche, un bouton de la manette ou une
  commande du menu (sauf Vue 3D et Sons) arretent la demonstration.

  Reglages (niveau, couleur, deux joueurs, vue 3D, sons, manette) : dans
  C:\ECHECS.INI, relus au demarrage.
  /TEST : essais sans fenetre, resultats sur COM1 (projection et
  projection inverse de la vue 3D, curseur et boutons de la manette,
  clavier, sons choisis, demonstration). /NOINI : sans ECHECS.INI. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_THINK = $1001; WM_TIMER = $0024;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_KEYUP = $40; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_YELLOW = 6; CLR_DARKGRAY = 8;
  CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  CM_NEW = 101; CM_UNDO = 102; CM_QUIT = 103; CM_ONLINE = 104; CM_LEVEL1 = 201; CM_LEVEL2 = 202; CM_LEVEL3 = 203;
  CM_BLACK = 210; CM_TWO = 211; CM_RULES = 301; CM_ABOUT = 302;
  CM_DEMO = 105; CM_VIEW3D = 220; CM_SOUND = 221;
  CM_PADUSE = 401; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E;
  { manette (GAMEPAD.DLL) : boutons de TGpState, zone morte du stick }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  GP_DZ = 12000;
  { sons }
  SndRate = 11025;
  SND_MOVE = 0; SND_CAPT = 1; SND_CHECK = 2; SND_END = 3; SND_BAD = 4;
  { vue 3D : image W3 x H3 (H3 <= H3Max), camera (en cases) }
  W3 = 408; H3Max = 448;
  F3 = 640; D3 = 16; Hc3 = 14; Cx3 = 204;
  { couleurs de la VGA (index de l'image 3D) }
  P_BLACK = 0; P_DKBLUE = 1; P_DKRED = 2; P_DKGREEN = 3; P_DKCYAN = 4; P_BROWN = 5; P_DKGRAY = 6;
  P_GRAY = 7; P_WHITE = 8; P_BLUE = 9; P_RED = 10; P_GREEN = 11; P_CYAN = 12; P_YELLOW = 13;
  { les couleurs memes de l'ecran VGA (celles de CLR_PALEGRAY, CLR_DARKCYAN...
    dans la vue 2D) : l'image 3D a les memes teintes que la fenetre }
  VgaPal : Array[0..15] Of LongInt = ($000000, $0000AA, $AA0000, $00AA00, $00AAAA, $AA5500, $555555,
                                      $AAAAAA, $FFFFFF, $5555FF, $FF5555, $55FF55, $55FFFF, $FFFF55,
                                      $AA00AA, $FF55FF);
  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
  DemoMaxPly = 200;
  { pieces : 1 pion, 2 cavalier, 3 fou, 4 tour, 5 dame, 6 roi (noir < 0) }
  PAWN = 1; KNIGHT = 2; BISHOP = 3; ROOK = 4; QUEEN = 5; KING = 6;
  Sq = 46;                       { taille d'une case (pels) }
  MaxPly = 32;                   { profondeur de la recherche (avec les prises) }
  MaxHist = 600;                 { demi-coups de la partie }
  MaxMoves = 256;
  Inf = 1000000; MateVal = 100000;
  PieceVal : Array[0..6] Of LongInt = (0, 100, 320, 330, 500, 900, 0);
  { tables de position (pour les blancs, case a1 = 0) }
  PstPawn : Array[0..63] Of LongInt = (
     0,  0,  0,  0,  0,  0,  0,  0,
     5, 10, 10,-20,-20, 10, 10,  5,
     5, -5,-10,  0,  0,-10, -5,  5,
     0,  0,  0, 20, 20,  0,  0,  0,
     5,  5, 10, 25, 25, 10,  5,  5,
    10, 10, 20, 30, 30, 20, 10, 10,
    50, 50, 50, 50, 50, 50, 50, 50,
     0,  0,  0,  0,  0,  0,  0,  0);
  PstKnight : Array[0..63] Of LongInt = (
   -50,-40,-30,-30,-30,-30,-40,-50,
   -40,-20,  0,  5,  5,  0,-20,-40,
   -30,  5, 10, 15, 15, 10,  5,-30,
   -30,  0, 15, 20, 20, 15,  0,-30,
   -30,  5, 15, 20, 20, 15,  5,-30,
   -30,  0, 10, 15, 15, 10,  0,-30,
   -40,-20,  0,  0,  0,  0,-20,-40,
   -50,-40,-30,-30,-30,-30,-40,-50);
  PstBishop : Array[0..63] Of LongInt = (
   -20,-10,-10,-10,-10,-10,-10,-20,
   -10,  5,  0,  0,  0,  0,  5,-10,
   -10, 10, 10, 10, 10, 10, 10,-10,
   -10,  0, 10, 10, 10, 10,  0,-10,
   -10,  5,  5, 10, 10,  5,  5,-10,
   -10,  0,  5, 10, 10,  5,  0,-10,
   -10,  0,  0,  0,  0,  0,  0,-10,
   -20,-10,-10,-10,-10,-10,-10,-20);
  PstKing : Array[0..63] Of LongInt = (
    20, 30, 10,  0,  0, 10, 30, 20,
    20, 20,  0,  0,  0,  0, 20, 20,
   -10,-20,-20,-20,-20,-20,-20,-10,
   -20,-30,-30,-40,-40,-30,-30,-20,
   -30,-40,-40,-50,-50,-40,-40,-30,
   -30,-40,-40,-50,-50,-40,-40,-30,
   -30,-40,-40,-50,-50,-40,-40,-30,
   -30,-40,-40,-50,-50,-40,-40,-30);
  KnightD : Array[0..7] Of LongInt = (-17, -15, -10, -6, 6, 10, 15, 17);
  KnightF : Array[0..7] Of LongInt = (-1, 1, -2, 2, -2, 2, -1, 1);
  KingD : Array[0..7] Of LongInt = (-9, -8, -7, -1, 1, 7, 8, 9);
  KingF : Array[0..7] Of LongInt = (-1, 0, 1, -1, 1, -1, 0, 1);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH : LongInt;
  { position : Bd (a1 = 0, h8 = 63), trait (1 blancs, -1 noirs), roques
    (1 petit blanc, 2 grand blanc, 4 petit noir, 8 grand noir), case de
    prise en passant (-1), demi-coups sans prise ni pion }
  Bd : Array[0..63] Of LongInt;
  Side, Castle, EpSq, Fifty : LongInt;
  { pile de la recherche (copie de la position a chaque demi-coup) }
  SBd : Array[0..MaxPly * 64 - 1] Of LongInt;
  SSide, SCastle, SEp, SFifty : Array[0..MaxPly - 1] Of LongInt;
  Ply : LongInt;
  { coups generes : par niveau de la recherche }
  MvList : Array[0..MaxPly * MaxMoves - 1] Of LongInt;
  MvScore : Array[0..MaxPly * MaxMoves - 1] Of LongInt;
  LegL : Array[0..MaxMoves - 1] Of LongInt;      { coups legaux (LegalMoves) }
  { partie : positions et coups joues }
  HBd : Array[0..MaxHist * 64 - 1] Of Byte;          { piece + 8 }
  HSide, HCastle, HEp, HFifty, HMove : Array[0..MaxHist - 1] Of LongInt;
  HText : Array[0..MaxHist - 1] Of String[12];
  NHist : LongInt;
  Level, CompSide, TwoPlayers : LongInt;
  Sel : LongInt;                      { case choisie (-1) }
  LastFrom, LastTo : LongInt;
  Over : LongInt;                     { 0 en cours, 1 mat, 2 pat, 3 nulle }
  Thinking : LongInt;
  Nodes : LongInt;
  InDlg, MyColor, NetRemote, NetWas : LongInt;   { jeu en ligne : boite ouverte, mes pieces, coup recu }
  Status : String;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { demande 158 : vue 3D, sons, manette, demonstration, essais }
  View3D, SoundOn, TestMode, NoIni : LongInt;
  Demo, DemoTick, DemoWait, RndSeed : LongInt;
  Cur, CurOn : LongInt;                  { curseur de case (clavier, manette) }
  PadAsk : LongInt;                      { question "Nouvelle partie ?" (manette) }
  LastSnd, NSndPlayed : LongInt;         { dernier son demande (essais) }
  LBuf : Array[0..4095] Of Byte;         { textes de plus de 255 caracteres }
  LLen : LongInt;
  { image de la vue 3D (8 bits, lignes de bas en haut), piece de chaque point }
  Fb3, Ob3 : Array[0..W3 * H3Max - 1] Of Byte;
  Bmi3 : Array[0..16 + 256 * 4 - 1] Of Byte;
  H3, Yh3, Ok3 : LongInt;
  ObSq, ObCol : Array[0..40] Of LongInt;
  NOb : LongInt;

{ --- PMWIN.DLL, PMGPI.DLL --- }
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
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';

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

Procedure WrL(A, V : LongInt);
Begin
  WrW(A, V And $FFFF);
  WrW(A + 2, (V Shr 16) And $FFFF);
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

{ fenetre a redessiner (rien sans fenetre : mode /TEST) }
Procedure Inval;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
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

Procedure LMsgBox(Cap : String);
Begin
  If TestMode <> 0 Then Exit;
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure ShowMsg(Text, Cap : String);
Begin
  If TestMode <> 0 Then
  Begin
    Log('  [' + Cap + '] ' + Text);
    Exit;
  End;
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function AskYes(Text, Cap : String) : Boolean;
Begin
  Inc(InDlg);
  AskYes := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES;
  Dec(InDlg);
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (Serveur de jeux GAMESRV, protocole GNP/1) }
{ ==================================================================== }

Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';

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

{ abandon d'une partie en ligne : 'O' a l'adversaire, partie perdue }
Procedure NetResign;
Begin
  If Online = 0 Then Exit;
  NetBuf[0] := Ord('O');
  NetPut(1);
  NetClose(0, 0);
  Dummy := WinStopTimer(Hab, Client, 2);
End;

{ ==================================================================== }
{ Sons : fabriques au demarrage (8 bits, 11025 Hz), joues par MDM.DLL   }
{ ==================================================================== }

Var
  SndBuf : Array[0..39999] Of Byte;
  SndOfs, SndLen : Array[0..7] Of LongInt;
  NSndBuf, MdmFn : LongInt;
  Mix : Array[0..19999] Of LongInt;      { son en cours de fabrication (signe) }
  MixLen : LongInt;

{ MDM.DLL (composant Multimedia) est chargee a l'execution : sans elle, le
  jeu fonctionne sans son au lieu de refuser de demarrer }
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

Procedure MixClear;
Var K : LongInt;
Begin
  For K := 0 To 19999 Do Mix[K] := 0;
  MixLen := 0;
End;

{ onde triangulaire de F1 vers F2 (Hz) a partir de At (ms), duree Ms,
  volume Vol (0..127) ; Perc : 0 enveloppe douce (attaque et chute
  lineaires), sinon chute exponentielle (constante Perc ms) }
Procedure MixTone(At, F1, F2, Ms, Vol, Perc : LongInt);
Var K, P0, Len, F, Ph, V, E, Att, Tau : LongInt;
Begin
  P0 := SndRate * At Div 1000; Len := SndRate * Ms Div 1000;
  If P0 + Len > 19999 Then Len := 19999 - P0;
  If Len <= 0 Then Exit;
  Ph := 0; Att := SndRate Div 500;              { 2 ms d'attaque }
  E := 65536; Tau := SndRate * Perc Div 1000;
  If Tau < 1 Then Tau := 1;
  For K := 0 To Len - 1 Do
  Begin
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If Ph < 32768 Then V := Ph - 16384 Else V := 49151 - Ph;
    V := V * Vol Div 16384;
    If Perc > 0 Then
    Begin
      If K < Att Then V := V * K Div Att;
      V := V * (E Shr 8) Div 256;
      E := E - E Div Tau;
    End
    Else
    Begin
      If K < Len Div 8 Then V := V * K Div (Len Div 8 + 1)
      Else If K > Len - Len Div 4 Then V := V * (Len - K) Div (Len Div 4 + 1);
    End;
    Mix[P0 + K] := Mix[P0 + K] + V;
  End;
  If P0 + Len > MixLen Then MixLen := P0 + Len;
End;

{ bruit bref (attaque d'un choc de bois) : chute exponentielle Perc ms }
Procedure MixNoise(At, Ms, Vol, Perc : LongInt);
Var K, P0, Len, V, E, Tau, R : LongInt;
Begin
  P0 := SndRate * At Div 1000; Len := SndRate * Ms Div 1000;
  If P0 + Len > 19999 Then Len := 19999 - P0;
  If Len <= 0 Then Exit;
  E := 65536; Tau := SndRate * Perc Div 1000;
  If Tau < 1 Then Tau := 1;
  R := 4321 + At;
  For K := 0 To Len - 1 Do
  Begin
    R := (R * 1103515245 + 12345) And $7FFFFFFF;
    V := ((R Shr 16) And 255) - 128;
    V := V * Vol Div 128 * (E Shr 8) Div 256;
    E := E - E Div Tau;
    Mix[P0 + K] := Mix[P0 + K] + V;
  End;
  If P0 + Len > MixLen Then MixLen := P0 + Len;
End;

{ choc d'une piece de bois posee sur l'echiquier (a At ms ; Pitch Hz) }
Procedure MixKnock(At, Pitch, Vol : LongInt);
Begin
  MixTone(At, Pitch, Pitch - Pitch Div 5, 90, Vol, 18);
  MixTone(At, Pitch * 5 Div 2, Pitch * 2, 40, Vol Div 4, 8);
  MixNoise(At, 25, Vol Div 3, 4);
End;

{ le son en cours de fabrication devient le son N }
Procedure StoreSnd(N : LongInt);
Var K, V : LongInt;
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0;
  If NSndBuf + MixLen > SizeOf(SndBuf) Then Exit;
  For K := 0 To MixLen - 1 Do
  Begin
    V := 128 + Mix[K];
    If V < 0 Then V := 0;
    If V > 255 Then V := 255;
    SndBuf[NSndBuf + K] := V;
  End;
  SndLen[N] := MixLen;
  NSndBuf := NSndBuf + MixLen;
End;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  { piece posee : un choc sourd }
  MixClear; MixKnock(0, 520, 90); StoreSnd(SND_MOVE);
  { prise : la piece prise est renversee (choc aigu) puis la piece posee }
  MixClear; MixKnock(0, 900, 70); MixNoise(0, 60, 40, 20); MixKnock(110, 520, 95); StoreSnd(SND_CAPT);
  { echec : la piece posee puis deux notes d'alerte }
  MixClear; MixKnock(0, 520, 80);
  MixTone(90, 988, 988, 130, 55, 0); MixTone(230, 784, 784, 200, 55, 0);
  StoreSnd(SND_CHECK);
  { fin de partie : la piece posee puis un petit air (do mi sol do) }
  MixClear; MixKnock(0, 520, 80);
  MixTone(120, 523, 523, 170, 50, 0); MixTone(300, 659, 659, 170, 50, 0);
  MixTone(480, 784, 784, 170, 50, 0); MixTone(660, 1047, 1047, 520, 55, 0);
  MixTone(660, 523, 523, 520, 25, 0);
  StoreSnd(SND_END);
  { coup refuse : une note grave et douce qui descend }
  MixClear; MixTone(0, 247, 196, 160, 35, 0); StoreSnd(SND_BAD);
End;

Procedure PlaySnd(N : LongInt);
Begin
  LastSnd := N; Inc(NSndPlayed);
  If (SoundOn = 0) Or (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadIdx, PadConn, PadPrev : LongInt;
  PadDir, PadHold : LongInt;           { direction tenue (repetition) }
  GpSt : Array[0..15] Of LongInt;      { TGpState (64 octets) }
  GpInf : Array[0..511] Of Byte;       { TGpInfo }

{ appel d'une fonction de GAMEPAD.DLL par son adresse ; trois parametres
  sont toujours empiles et ESP est remis en place apres l'appel }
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
  FnOpen := 0; FnClose := 0; FnCount := 0; FnPoll := 0; FnInfo := 0; FnHosts := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
  Begin
    GpMod := 0;
    Exit;
  End;
  FnOpen := GpProc('GpOpen'); FnClose := GpProc('GpClose'); FnCount := GpProc('GpCount');
  FnPoll := GpProc('GpPoll'); FnInfo := GpProc('GpInfo'); FnHosts := GpProc('GpHostCount');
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

Procedure GBox(Hps, X1, Y1, X2, Y2, C, Fl, R : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiBox(Hps, Fl, LongInt(@P), R, R);
End;

{ rectangle plein (Fill) borde (Edge), coins arrondis R }
Procedure Shape(Hps, X1, Y1, X2, Y2, Fill, Edge, R : LongInt);
Begin
  GBox(Hps, X1, Y1, X2, Y2, Fill, DRO_FILL, R);
  GBox(Hps, X1, Y1, X2, Y2, Edge, DRO_OUTLINE, R);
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

Procedure CheckItem(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  If Frame = 0 Then Exit;
  M := WinWindowFromID(Frame, $8005);
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

{ ==================================================================== }
{ Regles : coups, echecs                                                }
{ ==================================================================== }
{ coup : depart + arrivee * 64 + promotion * 4096 + drapeaux * 32768
  (1 prise en passant, 2 roque, 4 avance de deux cases) }

Function MvFrom(M : LongInt) : LongInt;
Begin
  MvFrom := M And 63;
End;

Function MvTo(M : LongInt) : LongInt;
Begin
  MvTo := (M Shr 6) And 63;
End;

Function MvPromo(M : LongInt) : LongInt;
Begin
  MvPromo := (M Shr 12) And 7;
End;

Function MvFlags(M : LongInt) : LongInt;
Begin
  MvFlags := (M Shr 15) And 7;
End;

Function Mk(F, T, P, Fl : LongInt) : LongInt;
Begin
  Mk := F + T * 64 + P * 4096 + Fl * 32768;
End;

{ la case Sq est-elle attaquee par le camp By (1 ou -1) ? }
Function Attacked(Sq, By : LongInt) : Boolean;
Var K, T, F, R, Df, Dr, P, Dir : LongInt;
Begin
  Attacked := True;
  F := Sq And 7; R := Sq Shr 3;
  { pions }
  If By = 1 Then
  Begin
    If (R > 0) And (F > 0) And (Bd[Sq - 9] = PAWN) Then Exit;
    If (R > 0) And (F < 7) And (Bd[Sq - 7] = PAWN) Then Exit;
  End
  Else
  Begin
    If (R < 7) And (F > 0) And (Bd[Sq + 7] = -PAWN) Then Exit;
    If (R < 7) And (F < 7) And (Bd[Sq + 9] = -PAWN) Then Exit;
  End;
  { cavaliers et roi }
  For K := 0 To 7 Do
  Begin
    T := Sq + KnightD[K];
    If (T >= 0) And (T < 64) And (AbsI((T And 7) - F) <= 2) And (Bd[T] = By * KNIGHT) Then Exit;
    T := Sq + KingD[K];
    If (T >= 0) And (T < 64) And (AbsI((T And 7) - F) <= 1) And (Bd[T] = By * KING) Then Exit;
  End;
  { lignes et diagonales }
  For Dir := 0 To 7 Do
  Begin
    Case Dir Of
      0 : Begin Df := 1; Dr := 0; End;
      1 : Begin Df := -1; Dr := 0; End;
      2 : Begin Df := 0; Dr := 1; End;
      3 : Begin Df := 0; Dr := -1; End;
      4 : Begin Df := 1; Dr := 1; End;
      5 : Begin Df := -1; Dr := 1; End;
      6 : Begin Df := 1; Dr := -1; End;
    Else
      Begin Df := -1; Dr := -1; End;
    End;
    T := F + Df; P := R + Dr;
    While (T >= 0) And (T < 8) And (P >= 0) And (P < 8) Do
    Begin
      K := Bd[P * 8 + T];
      If K <> 0 Then
      Begin
        If K = By * QUEEN Then Exit;
        If (Dir < 4) And (K = By * ROOK) Then Exit;
        If (Dir >= 4) And (K = By * BISHOP) Then Exit;
        T := 99;
      End
      Else
      Begin
        T := T + Df; P := P + Dr;
      End;
    End;
  End;
  Attacked := False;
End;

Function KingSq(S : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To 63 Do
    If Bd[K] = S * KING Then R := K;
  KingSq := R;
End;

Function InCheck(S : LongInt) : Boolean;
Var K : LongInt;
Begin
  K := KingSq(S);
  InCheck := (K >= 0) And Attacked(K, -S);
End;

{ coups pseudo-legaux du camp au trait, a partir de Base dans MvList ;
  Caps : prises (et promotions) seulement ; rend le nombre }
Var GN, GBase : LongInt; GCaps : Boolean;

Procedure Add(Fr, To_, Pr, Fl : LongInt);
Begin
  If GN < MaxMoves Then
  Begin
    MvList[GBase + GN] := Mk(Fr, To_, Pr, Fl);
    Inc(GN);
  End;
End;

Procedure AddPawn(Fr, To_, Fl : LongInt);
Begin
  If ((To_ Shr 3) = 7) Or ((To_ Shr 3) = 0) Then
  Begin
    Add(Fr, To_, QUEEN, Fl);
    If Not GCaps Then
    Begin
      Add(Fr, To_, KNIGHT, Fl); Add(Fr, To_, ROOK, Fl); Add(Fr, To_, BISHOP, Fl);
    End;
  End
  Else Add(Fr, To_, 0, Fl);
End;

Function GenMoves(Base : LongInt; Caps : Boolean) : LongInt;
Var Sq, P, A, F, R, T, K, Df, Dr, Tf, Tr, Dir, Fwd, Start, Last : LongInt;
Begin
  GN := 0; GBase := Base; GCaps := Caps;
  For Sq := 0 To 63 Do
  Begin
    P := Bd[Sq];
    If P * Side <= 0 Then Continue;
    A := AbsI(P); F := Sq And 7; R := Sq Shr 3;
    Case A Of
      PAWN :
        Begin
          Fwd := Side * 8;
          If Side = 1 Then
          Begin
            Start := 1; Last := 6;
          End
          Else
          Begin
            Start := 6; Last := 1;
          End;
          T := Sq + Fwd;
          If (T >= 0) And (T < 64) And (Bd[T] = 0) Then
          Begin
            If (Not Caps) Or (R = Last) Then AddPawn(Sq, T, 0);
            If (Not Caps) And (R = Start) And (Bd[T + Fwd] = 0) Then Add(Sq, T + Fwd, 0, 4);
          End;
          For K := 0 To 1 Do
          Begin
            If K = 0 Then Df := -1 Else Df := 1;
            If (F + Df >= 0) And (F + Df < 8) Then
            Begin
              T := Sq + Fwd + Df;
              If (T >= 0) And (T < 64) Then
              Begin
                If Bd[T] * Side < 0 Then AddPawn(Sq, T, 0)
                Else If T = EpSq Then Add(Sq, T, 0, 1);
              End;
            End;
          End;
        End;
      KNIGHT, KING :
        For K := 0 To 7 Do
        Begin
          If A = KNIGHT Then
          Begin
            T := Sq + KnightD[K]; Df := 2;
          End
          Else
          Begin
            T := Sq + KingD[K]; Df := 1;
          End;
          If (T >= 0) And (T < 64) And (AbsI((T And 7) - F) <= Df) Then
            If Bd[T] * Side <= 0 Then
              If (Bd[T] <> 0) Or Not Caps Then Add(Sq, T, 0, 0);
        End;
    Else
      For Dir := 0 To 7 Do
      Begin
        If (A = ROOK) And (Dir >= 4) Then Continue;
        If (A = BISHOP) And (Dir < 4) Then Continue;
        Case Dir Of
          0 : Begin Df := 1; Dr := 0; End;
          1 : Begin Df := -1; Dr := 0; End;
          2 : Begin Df := 0; Dr := 1; End;
          3 : Begin Df := 0; Dr := -1; End;
          4 : Begin Df := 1; Dr := 1; End;
          5 : Begin Df := -1; Dr := 1; End;
          6 : Begin Df := 1; Dr := -1; End;
        Else
          Begin Df := -1; Dr := -1; End;
        End;
        Tf := F + Df; Tr := R + Dr;
        While (Tf >= 0) And (Tf < 8) And (Tr >= 0) And (Tr < 8) Do
        Begin
          T := Tr * 8 + Tf;
          If Bd[T] = 0 Then
          Begin
            If Not Caps Then Add(Sq, T, 0, 0);
          End
          Else
          Begin
            If Bd[T] * Side < 0 Then Add(Sq, T, 0, 0);
            Tf := 99;
          End;
          Tf := Tf + Df; Tr := Tr + Dr;
        End;
      End;
    End;
  End;
  { roques (le roi n'est pas en echec et ne traverse pas une case attaquee) }
  If Not Caps Then
  Begin
    If Side = 1 Then
    Begin
      If ((Castle And 1) <> 0) And (Bd[5] = 0) And (Bd[6] = 0) And (Bd[4] = KING) And (Bd[7] = ROOK) Then
        If Not Attacked(4, -1) And Not Attacked(5, -1) And Not Attacked(6, -1) Then Add(4, 6, 0, 2);
      If ((Castle And 2) <> 0) And (Bd[3] = 0) And (Bd[2] = 0) And (Bd[1] = 0) And (Bd[4] = KING) And (Bd[0] = ROOK) Then
        If Not Attacked(4, -1) And Not Attacked(3, -1) And Not Attacked(2, -1) Then Add(4, 2, 0, 2);
    End
    Else
    Begin
      If ((Castle And 4) <> 0) And (Bd[61] = 0) And (Bd[62] = 0) And (Bd[60] = -KING) And (Bd[63] = -ROOK) Then
        If Not Attacked(60, 1) And Not Attacked(61, 1) And Not Attacked(62, 1) Then Add(60, 62, 0, 2);
      If ((Castle And 8) <> 0) And (Bd[59] = 0) And (Bd[58] = 0) And (Bd[57] = 0) And (Bd[60] = -KING) And
         (Bd[56] = -ROOK) Then
        If Not Attacked(60, 1) And Not Attacked(59, 1) And Not Attacked(58, 1) Then Add(60, 58, 0, 2);
    End;
  End;
  GenMoves := GN;
End;

{ sauvegarde et restauration de la position (pile de la recherche) }
Procedure PushPos;
Var K : LongInt;
Begin
  For K := 0 To 63 Do SBd[Ply * 64 + K] := Bd[K];
  SSide[Ply] := Side; SCastle[Ply] := Castle; SEp[Ply] := EpSq; SFifty[Ply] := Fifty;
  Inc(Ply);
End;

Procedure PopPos;
Var K : LongInt;
Begin
  Dec(Ply);
  For K := 0 To 63 Do Bd[K] := SBd[Ply * 64 + K];
  Side := SSide[Ply]; Castle := SCastle[Ply]; EpSq := SEp[Ply]; Fifty := SFifty[Ply];
End;

{ jouer le coup M (sans verifier) }
Procedure DoMove(M : LongInt);
Var F, T, P, Pr, Fl : LongInt;
Begin
  F := MvFrom(M); T := MvTo(M); Pr := MvPromo(M); Fl := MvFlags(M);
  P := Bd[F];
  If (AbsI(P) = PAWN) Or (Bd[T] <> 0) Then Fifty := 0 Else Inc(Fifty);
  Bd[T] := P; Bd[F] := 0;
  If (Fl And 1) <> 0 Then Bd[T - Side * 8] := 0;           { prise en passant }
  If Pr <> 0 Then Bd[T] := Side * Pr;
  If (Fl And 2) <> 0 Then
  Begin
    { roque : la tour suit }
    Case T Of
      6 : Begin Bd[5] := Bd[7]; Bd[7] := 0; End;
      2 : Begin Bd[3] := Bd[0]; Bd[0] := 0; End;
      62 : Begin Bd[61] := Bd[63]; Bd[63] := 0; End;
      58 : Begin Bd[59] := Bd[56]; Bd[56] := 0; End;
    End;
  End;
  If (Fl And 4) <> 0 Then EpSq := (F + T) Div 2 Else EpSq := -1;
  { droits de roque }
  If (F = 4) Or (T = 4) Then Castle := Castle And Not 3;
  If (F = 60) Or (T = 60) Then Castle := Castle And Not 12;
  If (F = 7) Or (T = 7) Then Castle := Castle And Not 1;
  If (F = 0) Or (T = 0) Then Castle := Castle And Not 2;
  If (F = 63) Or (T = 63) Then Castle := Castle And Not 4;
  If (F = 56) Or (T = 56) Then Castle := Castle And Not 8;
  Side := -Side;
End;

{ coup legal (le roi du camp qui joue n'est pas en echec ensuite) }
Function MakeLegal(M : LongInt) : Boolean;
Begin
  PushPos;
  DoMove(M);
  If InCheck(-Side) Then
  Begin
    PopPos;
    MakeLegal := False;
  End
  Else MakeLegal := True;
End;

{ coups legaux dans L (rend le nombre) }
Function LegalMoves : LongInt;
Var N, K, C, Base : LongInt;
Begin
  Base := Ply * MaxMoves;
  N := GenMoves(Base, False);
  C := 0;
  For K := 0 To N - 1 Do
    If MakeLegal(MvList[Base + K]) Then
    Begin
      PopPos;
      LegL[C] := MvList[Base + K];
      Inc(C);
    End;
  LegalMoves := C;
End;

{ materiel insuffisant (roi seul, ou roi et une piece mineure) }
Function Insufficient : Boolean;
Var K, Minor, Other : LongInt;
Begin
  Minor := 0; Other := 0;
  For K := 0 To 63 Do
    Case AbsI(Bd[K]) Of
      KNIGHT, BISHOP : Inc(Minor);
      PAWN, ROOK, QUEEN : Inc(Other);
    End;
  Insufficient := (Other = 0) And (Minor <= 1);
End;

{ ==================================================================== }
{ Recherche                                                             }
{ ==================================================================== }

Function Evaluate : LongInt;
Var K, P, A, S, V : LongInt;
Begin
  V := 0;
  For K := 0 To 63 Do
  Begin
    P := Bd[K];
    If P <> 0 Then
    Begin
      A := AbsI(P);
      If P > 0 Then S := K Else S := (7 - (K Shr 3)) * 8 + (K And 7);
      Case A Of
        PAWN : S := PieceVal[A] + PstPawn[S];
        KNIGHT : S := PieceVal[A] + PstKnight[S];
        BISHOP : S := PieceVal[A] + PstBishop[S];
        KING : S := PstKing[S];
      Else
        S := PieceVal[A];
      End;
      If P > 0 Then V := V + S Else V := V - S;
    End;
  End;
  Evaluate := V * Side;
End;

{ ordre : prises (victime chere, attaquant bon marche) puis promotions }
Procedure OrderMoves(Base, N : LongInt);
Var K, J, M, S, T : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    M := MvList[Base + K];
    S := 0;
    If Bd[MvTo(M)] <> 0 Then S := 10 * PieceVal[AbsI(Bd[MvTo(M)])] - PieceVal[AbsI(Bd[MvFrom(M)])] + 1000;
    If MvPromo(M) = QUEEN Then S := S + 800;
    MvScore[Base + K] := S;
  End;
  For K := 1 To N - 1 Do
  Begin
    M := MvList[Base + K]; S := MvScore[Base + K]; J := K - 1;
    While (J >= 0) And (MvScore[Base + J] < S) Do
    Begin
      MvList[Base + J + 1] := MvList[Base + J]; MvScore[Base + J + 1] := MvScore[Base + J];
      Dec(J);
    End;
    MvList[Base + J + 1] := M; MvScore[Base + J + 1] := S;
  End;
  T := 0;
End;

Function Quiesce(Alpha, Beta : LongInt) : LongInt;
Var Stand, N, K, Base, V : LongInt;
Begin
  Inc(Nodes);
  Stand := Evaluate;
  If (Stand >= Beta) Or (Ply >= MaxPly - 2) Then
  Begin
    Quiesce := Stand;
    Exit;
  End;
  If Stand > Alpha Then Alpha := Stand;
  Base := Ply * MaxMoves;
  N := GenMoves(Base, True);
  OrderMoves(Base, N);
  For K := 0 To N - 1 Do
    If MakeLegal(MvList[Base + K]) Then
    Begin
      V := -Quiesce(-Beta, -Alpha);
      PopPos;
      If V >= Beta Then
      Begin
        Quiesce := V;
        Exit;
      End;
      If V > Alpha Then Alpha := V;
    End;
  Quiesce := Alpha;
End;

Function Search(Depth, Alpha, Beta : LongInt) : LongInt;
Var N, K, Base, V, Legal : LongInt;
Begin
  If Depth <= 0 Then
  Begin
    Search := Quiesce(Alpha, Beta);
    Exit;
  End;
  Inc(Nodes);
  Base := Ply * MaxMoves;
  N := GenMoves(Base, False);
  OrderMoves(Base, N);
  Legal := 0;
  For K := 0 To N - 1 Do
    If MakeLegal(MvList[Base + K]) Then
    Begin
      Inc(Legal);
      V := -Search(Depth - 1, -Beta, -Alpha);
      PopPos;
      If V >= Beta Then
      Begin
        Search := V;
        Exit;
      End;
      If V > Alpha Then Alpha := V;
    End;
  If Legal = 0 Then
  Begin
    If InCheck(Side) Then Search := -MateVal + Ply Else Search := 0;
    Exit;
  End;
  Search := Alpha;
End;

{ meilleur coup du camp au trait (profondeur D) }
Function BestMove(D : LongInt) : LongInt;
Var N, K, Base, V, Best, BestV, Alpha : LongInt;
Begin
  Nodes := 0;
  Base := Ply * MaxMoves;
  N := GenMoves(Base, False);
  OrderMoves(Base, N);
  Best := 0; BestV := -Inf; Alpha := -Inf;
  For K := 0 To N - 1 Do
    If MakeLegal(MvList[Base + K]) Then
    Begin
      V := -Search(D - 1, -Inf, -Alpha);
      PopPos;
      If (V > BestV) Or (Best = 0) Then
      Begin
        BestV := V; Best := MvList[Base + K];
      End;
      If V > Alpha Then Alpha := V;
    End;
  BestMove := Best;
End;

{ ==================================================================== }
{ Partie                                                                }
{ ==================================================================== }

Function PieceLetter(A : LongInt) : String;
Begin
  Case A Of
    KNIGHT : PieceLetter := 'C';
    BISHOP : PieceLetter := 'F';
    ROOK : PieceLetter := 'T';
    QUEEN : PieceLetter := 'D';
    KING : PieceLetter := 'R';
  Else
    PieceLetter := '';
  End;
End;

Function SqName(S : LongInt) : String;
Begin
  SqName := Chr(97 + (S And 7)) + Chr(49 + (S Shr 3));
End;

{ notation du coup M (position avant le coup) }
Function MoveText(M : LongInt) : String;
Var S : String; F, T, P : LongInt;
Begin
  F := MvFrom(M); T := MvTo(M); P := AbsI(Bd[F]);
  If (MvFlags(M) And 2) <> 0 Then
  Begin
    If (T And 7) = 6 Then S := 'O-O' Else S := 'O-O-O';
  End
  Else
  Begin
    S := PieceLetter(P) + SqName(F);
    If (Bd[T] <> 0) Or ((MvFlags(M) And 1) <> 0) Then S := S + 'x' Else S := S + '-';
    S := S + SqName(T);
    If MvPromo(M) <> 0 Then S := S + '=' + PieceLetter(MvPromo(M));
  End;
  MoveText := S;
End;

Procedure SaveHist(M : LongInt; T : String);
Var K : LongInt;
Begin
  If NHist >= MaxHist Then Exit;
  For K := 0 To 63 Do HBd[NHist * 64 + K] := Bd[K] + 8;
  HSide[NHist] := Side; HCastle[NHist] := Castle; HEp[NHist] := EpSq; HFifty[NHist] := Fifty;
  HMove[NHist] := M; HText[NHist] := T;
  Inc(NHist);
End;

Procedure UpdateStatus;
Var N : LongInt; Who : String;
Begin
  N := LegalMoves;
  If Side = 1 Then Who := 'blancs' Else Who := 'noirs';
  Over := 0;
  If N = 0 Then
  Begin
    If InCheck(Side) Then
    Begin
      Over := 1;
      If Side = 1 Then Status := 'Echec et mat : les noirs gagnent.' Else Status := 'Echec et mat : les blancs gagnent.';
      If NHist > 0 Then HText[NHist - 1] := HText[NHist - 1] + '#';
    End
    Else
    Begin
      Over := 2;
      Status := 'Pat : partie nulle.';
    End;
  End
  Else If Fifty >= 100 Then
  Begin
    Over := 3; Status := 'Nulle (50 coups sans prise ni pion).';
  End
  Else If Insufficient Then
  Begin
    Over := 3; Status := 'Nulle (materiel insuffisant).';
  End
  Else If InCheck(Side) Then
  Begin
    Status := 'Echec ! Aux ' + Who + ' de jouer.';
    If NHist > 0 Then HText[NHist - 1] := HText[NHist - 1] + '+';
  End
  Else Status := 'Aux ' + Who + ' de jouer.';
End;

Procedure PlayMove(M : LongInt);
Var T : String; Oc, Cap : LongInt;
Begin
  T := MoveText(M);
  If (Bd[MvTo(M)] <> 0) Or ((MvFlags(M) And 1) <> 0) Then Cap := 1 Else Cap := 0;
  SaveHist(M, T);
  If (Online <> 0) And (NetRemote = 0) Then
  Begin
    NetBuf[0] := Ord('M');
    NetBuf[1] := (NHist - 1) And 255; NetBuf[2] := ((NHist - 1) Shr 8) And 255;
    NetBuf[3] := MvFrom(M); NetBuf[4] := MvTo(M); NetBuf[5] := MvPromo(M);
    NetPut(6);
  End;
  DoMove(M);
  LastFrom := MvFrom(M); LastTo := MvTo(M);
  Sel := -1;
  UpdateStatus;
  { son du coup : fin de partie, echec, prise ou piece posee }
  If Over <> 0 Then PlaySnd(SND_END)
  Else If InCheck(Side) Then PlaySnd(SND_CHECK)
  Else If Cap <> 0 Then PlaySnd(SND_CAPT)
  Else PlaySnd(SND_MOVE);
  If (Online <> 0) And (Over <> 0) Then
  Begin
    { fin de partie reconnue des deux cotes : resultat au serveur }
    If Over <> 1 Then Oc := 2 Else If Side <> MyColor Then Oc := 1 Else Oc := 0;
    NetClose(Oc, Ord(Oc = 1));
    Dummy := WinStopTimer(Hab, Client, 2);
    If Oc = 1 Then T := ' Victoire en ligne contre ' + OppName + ' !'
    Else If Oc = 0 Then T := ' D' + Chr(130) + 'faite en ligne contre ' + OppName + '.'
    Else T := ' Partie nulle en ligne.';
    Inval;
    ShowMsg(Status + T, 'Echecs en ligne');
    Exit;
  End;
  Inval;
  { la demonstration enchaine les coups a la minuterie, sans boite }
  If Demo <> 0 Then Exit;
  If Over <> 0 Then ShowMsg(Status, 'Echecs')
  Else If (TwoPlayers = 0) And (Side = CompSide) And (NetWas = 0) Then
  Begin
    Thinking := 1;
    Status := 'L''ordinateur reflechit...';
    If Client <> 0 Then Dummy := WinPostMsg(Client, WM_THINK, 0, 0);
  End;
End;

Procedure NewGame;
Const Back : Array[0..7] Of LongInt = (ROOK, KNIGHT, BISHOP, QUEEN, KING, BISHOP, KNIGHT, ROOK);
Var K : LongInt;
Begin
  For K := 0 To 63 Do Bd[K] := 0;
  For K := 0 To 7 Do
  Begin
    Bd[K] := Back[K]; Bd[8 + K] := PAWN;
    Bd[48 + K] := -PAWN; Bd[56 + K] := -Back[K];
  End;
  Side := 1; Castle := 15; EpSq := -1; Fifty := 0; Ply := 0;
  NHist := 0; Sel := -1; LastFrom := -1; LastTo := -1; Thinking := 0; PadAsk := 0;
  { curseur sur le pion du roi du joueur }
  If (Demo = 0) And (((NetWas <> 0) And (MyColor = -1)) Or ((NetWas = 0) And (CompSide = 1) And (TwoPlayers = 0))) Then
    Cur := 52
  Else Cur := 12;
  UpdateStatus;
  Inval;
  If (TwoPlayers = 0) And (CompSide = 1) And (NetWas = 0) And (Demo = 0) Then
  Begin
    Thinking := 1;
    Status := 'L''ordinateur reflechit...';
    If Client <> 0 Then Dummy := WinPostMsg(Client, WM_THINK, 0, 0);
  End;
End;

Procedure ComputerMove;
Var M : LongInt;
Begin
  Thinking := 0;
  If (Over <> 0) Or (Side <> CompSide) Or (TwoPlayers <> 0) Or (NetWas <> 0) Or (Demo <> 0) Then Exit;
  Ply := 0;
  M := BestMove(Level);
  If M <> 0 Then PlayMove(M) Else UpdateStatus;
  Inval;
End;

Procedure UndoMove;
Var N, K : LongInt;
Begin
  If (NHist = 0) Or (Thinking <> 0) Or (NetWas <> 0) Or (Demo <> 0) Then Exit;
  { le coup du joueur (et la reponse de l'ordinateur) }
  If (TwoPlayers = 0) And (Side <> CompSide) And (NHist >= 2) Then N := 2 Else N := 1;
  If (TwoPlayers = 0) And (Side <> CompSide) And (NHist = 1) Then Exit;
  NHist := NHist - N;
  For K := 0 To 63 Do Bd[K] := LongInt(HBd[NHist * 64 + K]) - 8;
  Side := HSide[NHist]; Castle := HCastle[NHist]; EpSq := HEp[NHist]; Fifty := HFifty[NHist];
  If NHist > 0 Then
  Begin
    LastFrom := MvFrom(HMove[NHist - 1]); LastTo := MvTo(HMove[NHist - 1]);
  End
  Else
  Begin
    LastFrom := -1; LastTo := -1;
  End;
  Sel := -1;
  UpdateStatus;
  Inval;
End;

{ --- jeu en ligne : debut, reception --- }

{ Partie -> Jouer en ligne... : la place 0 a les blancs }
Procedure NetStart;
Begin
  If Thinking <> 0 Then Exit;
  If Not NetOpen('CHESS', 'Echecs') Then
  Begin
    If Online = 0 Then Status := 'Partie en ligne annul' + Chr(130) + 'e.';
    Inval;
    Exit;
  End;
  If NetSlot = 0 Then MyColor := 1 Else MyColor := -1;
  NetWas := 1; NetRemote := 0;
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 2, 100);
  If MyColor = 1 Then
    ShowMsg('Partie en ligne contre ' + OppName + ' : vous avez les blancs et commencez.', 'Echecs en ligne')
  Else
    ShowMsg('Partie en ligne contre ' + OppName + ' : vous avez les noirs ; ' + OppName + ' commence.',
            'Echecs en ligne');
End;

{ fin forcee (abandon ou depart de l'adversaire, connexion perdue, paquet
  incoherent) }
Procedure NetStop(Why : String; Oc : LongInt);
Begin
  If Oc >= 0 Then NetClose(Oc, Ord(Oc = 1));
  Online := 0; NetH := 0;
  Dummy := WinStopTimer(Hab, Client, 2);
  If Over = 0 Then Over := 4;
  Status := Why;
  Sel := -1;
  Inval;
  ShowMsg(Why, 'Echecs en ligne');
End;

{ trames recues (16 au plus par tic de 100 ms, jamais d'attente) }
Procedure NetPoll;
Var T, K, N, I, M, Fr, To_, Pr, Ply_ : LongInt; B : TNetB;
Begin
  For K := 1 To 16 Do
  Begin
    If (Online = 0) Or (InDlg > 0) Then Exit;
    T := NetNext(B, N);
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetStop('Connexion au serveur de jeux perdue : la partie s''arr' + Chr(136) + 'te.', -1);
      Exit;
    End;
    If (T = NET_DATA) And (N >= 1) Then
    Begin
      If (B[0] = Ord('M')) And (N >= 6) Then
      Begin
        Ply_ := B[1] Or (B[2] Shl 8); Fr := B[3]; To_ := B[4]; Pr := B[5];
        M := 0;
        If (Over = 0) And (Side <> MyColor) And (Ply_ = NHist) And (Fr < 64) And (To_ < 64) Then
        Begin
          Ply := 0;
          N := LegalMoves;
          For I := 0 To N - 1 Do
            If (MvFrom(LegL[I]) = Fr) And (MvTo(LegL[I]) = To_) And (MvPromo(LegL[I]) = Pr) Then M := LegL[I];
        End;
        If M = 0 Then
        Begin
          NetStop('Coup incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de ' + OppName + ' : partie arr' + Chr(136) +
                  't' + Chr(130) + 'e.', 2);
          Exit;
        End;
        NetRemote := 1;
        PlayMove(M);
        NetRemote := 0;
      End
      Else If B[0] = Ord('O') Then
      Begin
        NetStop(OppName + ' abandonne : vous gagnez la partie en ligne !', 1);
        Exit;
      End;
    End
    Else If T = NET_PEERLEFT Then
    Begin
      NetStop(OppName + ' a quitt' + Chr(130) + ' la partie : vous gagnez par forfait.', 1);
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

{ echiquier tourne : l'ordinateur a les blancs, ou j'ai les noirs en ligne }
Function Flipped : Boolean;
Begin
  If NetWas <> 0 Then Flipped := MyColor = -1
  Else If Demo <> 0 Then Flipped := False
  Else Flipped := (CompSide = 1) And (TwoPlayers = 0);
End;

Procedure BoardOrigin(Var X0, Y0 : LongInt);
Begin
  X0 := 24; Y0 := (CH - 8 * Sq) Div 2 + 4;
End;

{ case -> coin bas gauche (l'echiquier se retourne quand l'ordinateur a
  les blancs) }
Procedure SqXY(S : LongInt; Var X, Y : LongInt);
Var X0, Y0, F, R : LongInt;
Begin
  BoardOrigin(X0, Y0);
  F := S And 7; R := S Shr 3;
  If Flipped Then
  Begin
    F := 7 - F; R := 7 - R;
  End;
  X := X0 + F * Sq; Y := Y0 + R * Sq;
End;

Function SqAt(X, Y : LongInt) : LongInt;
Var X0, Y0, F, R : LongInt;
Begin
  BoardOrigin(X0, Y0);
  SqAt := -1;
  If (X < X0) Or (Y < Y0) Or (X >= X0 + 8 * Sq) Or (Y >= Y0 + 8 * Sq) Then Exit;
  F := (X - X0) Div Sq; R := (Y - Y0) Div Sq;
  If Flipped Then
  Begin
    F := 7 - F; R := 7 - R;
  End;
  SqAt := R * 8 + F;
End;

{ piece P dans la case de coin bas gauche (X, Y) : dessins vectoriels }
Procedure DrawPiece(Hps, X, Y, P : LongInt);
Var A, Fill, Edge, Cx : LongInt;
Begin
  A := AbsI(P);
  If P > 0 Then
  Begin
    Fill := CLR_WHITE; Edge := CLR_BLACK;
  End
  Else
  Begin
    Fill := CLR_BLACK; Edge := CLR_PALEGRAY;
  End;
  Cx := X + Sq Div 2;
  { socle }
  Shape(Hps, Cx - 14, Y + 5, Cx + 14, Y + 10, Fill, Edge, 4);
  Case A Of
    PAWN :
      Begin
        Shape(Hps, Cx - 8, Y + 10, Cx + 8, Y + 22, Fill, Edge, 6);
        Shape(Hps, Cx - 7, Y + 21, Cx + 7, Y + 35, Fill, Edge, 14);
      End;
    ROOK :
      Begin
        Shape(Hps, Cx - 9, Y + 10, Cx + 9, Y + 30, Fill, Edge, 0);
        Shape(Hps, Cx - 12, Y + 30, Cx + 12, Y + 35, Fill, Edge, 0);
        Shape(Hps, Cx - 12, Y + 35, Cx - 7, Y + 40, Fill, Edge, 0);
        Shape(Hps, Cx - 2, Y + 35, Cx + 2, Y + 40, Fill, Edge, 0);
        Shape(Hps, Cx + 7, Y + 35, Cx + 12, Y + 40, Fill, Edge, 0);
      End;
    KNIGHT :
      Begin
        Shape(Hps, Cx - 7, Y + 10, Cx + 9, Y + 28, Fill, Edge, 6);
        Shape(Hps, Cx - 13, Y + 24, Cx + 7, Y + 36, Fill, Edge, 8);
        Shape(Hps, Cx + 1, Y + 34, Cx + 7, Y + 41, Fill, Edge, 0);
        GBox(Hps, Cx - 3, Y + 30, Cx - 1, Y + 32, Edge, DRO_FILL, 0);
        GLn(Hps, Cx + 9, Y + 30, Cx + 9, Y + 14, Edge);
      End;
    BISHOP :
      Begin
        Shape(Hps, Cx - 9, Y + 10, Cx + 9, Y + 15, Fill, Edge, 0);
        Shape(Hps, Cx - 8, Y + 14, Cx + 8, Y + 36, Fill, Edge, 16);
        Shape(Hps, Cx - 3, Y + 35, Cx + 3, Y + 41, Fill, Edge, 6);
        GLn(Hps, Cx - 3, Y + 28, Cx + 4, Y + 22, Edge);
      End;
    QUEEN :
      Begin
        Shape(Hps, Cx - 10, Y + 10, Cx + 10, Y + 16, Fill, Edge, 0);
        Shape(Hps, Cx - 8, Y + 15, Cx + 8, Y + 30, Fill, Edge, 0);
        Shape(Hps, Cx - 13, Y + 28, Cx + 13, Y + 33, Fill, Edge, 0);
        Shape(Hps, Cx - 14, Y + 33, Cx - 9, Y + 38, Fill, Edge, 5);
        Shape(Hps, Cx - 7, Y + 33, Cx - 2, Y + 41, Fill, Edge, 5);
        Shape(Hps, Cx + 2, Y + 33, Cx + 7, Y + 41, Fill, Edge, 5);
        Shape(Hps, Cx + 9, Y + 33, Cx + 14, Y + 38, Fill, Edge, 5);
      End;
    KING :
      Begin
        Shape(Hps, Cx - 10, Y + 10, Cx + 10, Y + 16, Fill, Edge, 0);
        Shape(Hps, Cx - 8, Y + 15, Cx + 8, Y + 31, Fill, Edge, 0);
        Shape(Hps, Cx - 11, Y + 29, Cx + 11, Y + 34, Fill, Edge, 0);
        Shape(Hps, Cx - 2, Y + 33, Cx + 2, Y + 43, Fill, Edge, 0);
        Shape(Hps, Cx - 6, Y + 36, Cx + 6, Y + 40, Fill, Edge, 0);
      End;
  End;
End;

{ ==================================================================== }
{ Vue 3D : image en memoire (Fb3), projection et projection inverse     }
{ ==================================================================== }

Const
  { profils des pieces : paires (hauteur, rayon) en centiemes de case,
    du bas vers le haut ; (-1, -1) termine le profil }
  PR_PAWN = 0; PR_KNIGHT = 32; PR_BISHOP = 48; PR_ROOK = 86; PR_QUEEN = 102; PR_KING = 126;
  PR_BALL = 150; PR_MERLON = 162; PR_QTOP = 168; PR_KTOP = 180;
  PrData : Array[0..187] Of LongInt = (
    { pion }
    0, 30, 8, 30, 11, 24, 16, 19, 42, 11, 45, 18, 49, 18, 51, 10, 55, 12, 60, 15, 66, 16, 72, 15,
    77, 12, 81, 7, 83, 0, -1, -1,
    { cavalier : socle (la tete est un profil plat, KnHead) }
    0, 34, 8, 34, 11, 28, 16, 24, 30, 21, 34, 23, 38, 23, -1, -1,
    { fou : mitre et bouton }
    0, 32, 8, 32, 11, 26, 16, 21, 40, 13, 44, 20, 48, 20, 50, 12, 56, 15, 66, 17, 76, 16, 86, 11,
    92, 6, 94, 4, 97, 6, 101, 6, 104, 4, 106, 0, -1, -1,
    { tour (les creneaux sont des merlons poses sur le dessus) }
    0, 34, 8, 34, 11, 28, 16, 25, 64, 21, 68, 27, 86, 27, -1, -1,
    { dame (couronne : boules et sommet a part) }
    0, 34, 8, 34, 11, 28, 16, 23, 50, 12, 54, 20, 58, 20, 60, 12, 72, 14, 86, 21, 90, 19, -1, -1,
    { roi (bouton et croix a part) }
    0, 34, 8, 34, 11, 28, 16, 23, 52, 13, 56, 21, 60, 21, 62, 13, 76, 15, 90, 19, 94, 17, -1, -1,
    { boule de la couronne }
    0, 3, 3, 5, 6, 5, 9, 3, 10, 0, -1, -1,
    { merlon de la tour }
    0, 7, 12, 7, -1, -1,
    { sommet de la dame }
    0, 9, 4, 10, 8, 9, 12, 5, 14, 0, -1, -1,
    { bouton du roi }
    0, 8, 3, 8, 5, 5, -1, -1);
  { tete du cavalier : (hauteur, bord gauche, bord droit), tournee vers la
    gauche (le museau a gauche) }
  KnHead : Array[0..41] Of LongInt = (
    34, -20, 20, 45, -18, 19, 55, -17, 19, 65, -22, 18, 72, -30, 17, 78, -36, 16, 84, -38, 15,
    90, -34, 15, 95, -22, 16, 100, -14, 15, 105, -10, 13, 110, -8, 10, 114, -5, 7, 116, 0, 1);
  { couronne de la dame : position des boules (centiemes), du fond vers l'avant }
  CrownX : Array[0..5] Of LongInt = (8, -8, 17, -17, 8, -8);
  CrownZ : Array[0..5] Of LongInt = (15, 15, 0, 0, -15, -15);
  { ombre plus sombre de chaque couleur (-1 : tramee de noir) }
  DarkC : Array[0..16] Of LongInt = (-1, -1, -1, -1, -1, -1, -1, P_DKGRAY, P_GRAY, P_DKBLUE, P_DKRED, P_DKGREEN,
                                    P_DKCYAN, P_BROWN, -1, -1, -1);
  P_BACK = 16;                           { fond (gris pale, hors du plateau) }

Var
  ShadeT : Array[0..256] Of LongInt;    { eclairage d'un cote (t de -128 a 128) }
  Tgt3 : Array[0..63] Of LongInt;       { cases d'arrivee de la piece choisie }

Function ISqrt(N : LongInt) : LongInt;
Var R, B : LongInt;
Begin
  R := 0;
  If N > 0 Then
  Begin
    B := 1 Shl 30;
    While B > N Do B := B Shr 2;
    While B <> 0 Do
    Begin
      If N >= R + B Then
      Begin
        N := N - R - B;
        R := (R Shr 1) + B;
      End
      Else R := R Shr 1;
      B := B Shr 2;
    End;
  End;
  ISqrt := R;
End;

{ palette (16 couleurs de la VGA, puis le fond) et table d'eclairage :
  lumiere venant de la gauche, devant (cote eclaire a t = -0,55) }
Procedure Init3D;
Var K, T, S, D, A : LongInt;
Begin
  FillChar(Bmi3, SizeOf(Bmi3), 0);
  For K := 0 To 16 Do
  Begin
    If K < 16 Then T := VgaPal[K] Else T := $AAAAAA;
    A := LongInt(@Bmi3) + 16 + K * 4;
    WrB(A, T And 255); WrB(A + 1, (T Shr 8) And 255); WrB(A + 2, (T Shr 16) And 255);
  End;
  For K := 0 To 256 Do
  Begin
    T := K - 128;
    S := ISqrt(16384 - T * T);
    D := (-55 * T + 84 * S) Div 100;
    If D < 0 Then D := 0;
    ShadeT[K] := 34 + D * 221 Div 128;
    If ShadeT[K] > 255 Then ShadeT[K] := 255;
  End;
  Ok3 := 0;
End;

{ disposition : hauteur de l'image, horizon (le plateau centre en hauteur) }
Procedure Layout3D;
Var Top, Bot : LongInt;
Begin
  H3 := MinI(CH, H3Max);
  If H3 < 120 Then H3 := 120;
  Top := (Hc3 * 100 - 125) * F3 Div (D3 * 100 + 750);
  Bot := (Hc3 * 100 + 30) * F3 Div (D3 * 100 - 35) + 22;
  Yh3 := (H3 - (Bot - Top)) Div 2 - Top;
End;

{ case -> colonne et rangee a l'ecran (0 a gauche, 0 devant) }
Procedure SqColRow(S : LongInt; Var Col, Rw : LongInt);
Begin
  Col := S And 7; Rw := S Shr 3;
  If Flipped Then
  Begin
    Col := 7 - Col; Rw := 7 - Rw;
  End;
End;

Function ColRowSq(Col, Rw : LongInt) : LongInt;
Begin
  If Flipped Then
  Begin
    Col := 7 - Col; Rw := 7 - Rw;
  End;
  ColRowSq := Rw * 8 + Col;
End;

{ projection : point du plateau (X, Z en centiemes de case) a la hauteur
  Y -> point de l'image (x, y vers le bas) }
Procedure Proj3D(X, Z, Y : LongInt; Var Px, Py : LongInt);
Var ZD : LongInt;
Begin
  ZD := Z + D3 * 100;
  Px := Cx3 + X * F3 Div ZD;
  Py := Yh3 + (Hc3 * 100 - Y) * F3 Div ZD;
End;

{ projection inverse : point (x, y) de l'image -> case du plateau (-1 hors
  des cases) }
Function Floor3DSq(Px, Py : LongInt) : LongInt;
Var Q, ZD, Z, X : LongInt;
Begin
  Floor3DSq := -1;
  Q := Py - Yh3;
  If Q <= 0 Then Exit;
  ZD := Hc3 * 100 * F3 Div Q;
  Z := ZD - D3 * 100;
  X := (Px - Cx3) * ZD Div F3;
  If (Z < 0) Or (Z >= 800) Or (X < -400) Or (X >= 400) Then Exit;
  Floor3DSq := ColRowSq((X + 400) Div 100, Z Div 100);
End;

Procedure Px3(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < W3) And (Y >= 0) And (Y < H3) Then Fb3[(H3 - 1 - Y) * W3 + X] := C;
End;

{ couleur tramee d'une intensite I (0..255) : pieces blanches (gris fonce,
  gris pale, blanc) ou noires (noir, gris fonce, gris pale) }
Function Ramp(I, X, Y, Wh : LongInt) : LongInt;
Var V, Sg, F, C0, C1 : LongInt;
Begin
  If I < 0 Then I := 0;
  If I > 255 Then I := 255;
  If Wh <> 0 Then V := I * 2 Else V := I * 9 Div 10;
  Sg := V Shr 8; F := (V And 255) Shr 4;
  If Sg >= 2 Then
  Begin
    If Wh <> 0 Then Ramp := P_WHITE Else Ramp := P_GRAY;
    Exit;
  End;
  If Wh <> 0 Then
  Begin
    If Sg = 0 Then Begin C0 := P_DKGRAY; C1 := P_GRAY; End Else Begin C0 := P_GRAY; C1 := P_WHITE; End;
  End
  Else
  Begin
    If Sg = 0 Then Begin C0 := P_BLACK; C1 := P_DKGRAY; End Else Begin C0 := P_DKGRAY; C1 := P_GRAY; End;
  End;
  If F > Bayer[(Y And 3) * 4 + (X And 3)] Then Ramp := C1 Else Ramp := C0;
End;

{ ligne Y d'une piece, de Xc - W a Xc + W ; eclairage selon la position
  sur la demi-largeur Rx (Mode 0 cote, 1 dessus, 2 creux sombre) }
Procedure Span3(Y, Xc, Rx, W, Mode, Wh, Id : LongInt);
Var X, T, I, A : LongInt;
Begin
  If (Y < 0) Or (Y >= H3) Then Exit;
  A := (H3 - 1 - Y) * W3;
  For X := Xc - W To Xc + W Do
    If (X >= 0) And (X < W3) Then
    Begin
      If Rx > 0 Then T := (X - Xc) * 128 Div Rx Else T := 0;
      If T < -128 Then T := -128;
      If T > 128 Then T := 128;
      Case Mode Of
        0 : I := ShadeT[T + 128];
        1 : I := 236 - T Div 3;
      Else
        I := 40 + T Div 4;
      End;
      Fb3[A + X] := Ramp(I, X, Y, Wh);
      Ob3[A + X] := Id;
    End;
End;

{ ellipse (centre Xc, Yc ; demi-axes Rx, Ry) : Mode 0 moitie avant (cote),
  1 entiere (dessus eclaire), 2 entiere (creux) }
Procedure Ell3(Xc, Yc, Rx, Ry, Mode, Wh, Id : LongInt);
Var Dy, W : LongInt;
Begin
  If Rx <= 0 Then Exit;
  For Dy := -Ry To Ry Do
  Begin
    If (Mode = 0) And (Dy < 0) Then Continue;
    If Ry > 0 Then W := ISqrt((Ry * Ry - Dy * Dy) * 256) * Rx Div (Ry * 16) Else W := Rx;
    Span3(Yc + Dy, Xc, Rx, W, Mode, Wh, Id);
  End;
End;

{ solide de revolution (profil PrData a Ofs) pose a la hauteur Hb au
  point (Xc, Zc) du plateau (centiemes de case) }
Procedure Solid3(Xc, Zc, Hb, Ofs, Wh, Id : LongInt);
Var ZD, X0, Y0, K, H1, R1, H2, R2, Y, Ya, Yb, H, R, Last, Md : LongInt;
Begin
  ZD := Zc + D3 * 100;
  X0 := Cx3 + Xc * F3 Div ZD;
  Y0 := Yh3 + Hc3 * 100 * F3 Div ZD;
  K := Ofs;
  While PrData[K + 2] >= 0 Do
  Begin
    H1 := PrData[K] + Hb; R1 := PrData[K + 1]; H2 := PrData[K + 2] + Hb; R2 := PrData[K + 3];
    If PrData[K + 4] < 0 Then Last := 1 Else Last := 0;
    { bas du troncon : moitie avant (cote), ou ellipse entiere quand le
      troncon se resserre vite (surface tournee vers le haut) }
    If R1 - R2 > H2 - H1 Then Md := 1 Else Md := 0;
    If R1 > 0 Then
      Ell3(X0, Y0 - H1 * F3 Div ZD, R1 * F3 Div ZD, R1 * F3 Div ZD * (Hc3 * 100 - H1) Div ZD, Md, Wh, Id);
    Ya := Y0 - H2 * F3 Div ZD; Yb := Y0 - H1 * F3 Div ZD;
    For Y := Ya To Yb Do
    Begin
      H := (Y0 - Y) * ZD Div F3;
      If H2 > H1 Then R := R1 + (R2 - R1) * (H - H1) Div (H2 - H1) Else R := R2;
      If R > MaxI(R1, R2) Then R := MaxI(R1, R2);
      If R < MinI(R1, R2) Then R := MinI(R1, R2);
      Span3(Y, X0, R * F3 Div ZD, R * F3 Div ZD, 0, Wh, Id);
    End;
    { dessus plat du dernier troncon }
    If (Last <> 0) And (R2 > 0) Then
      Ell3(X0, Ya, R2 * F3 Div ZD, R2 * F3 Div ZD * (Hc3 * 100 - H2) Div ZD, 1, Wh, Id);
    K := K + 2;
  End;
End;

{ ligne plate (tete du cavalier, croix du roi) de Xl a Xr, eclairee
  selon la position dans la ligne }
Procedure Flat3(Y, Xl, Xr, Wh, Id : LongInt);
Var M, Hw : LongInt;
Begin
  If Xr < Xl Then Exit;
  M := (Xl + Xr) Div 2; Hw := (Xr - Xl + 1) Div 2;
  Span3(Y, M, Hw, Hw, 0, Wh, Id);
End;

{ point plus sombre d'une piece (oeil, criniere, fente de la mitre) }
Procedure Dot3(X, Y, Wh : LongInt);
Begin
  If Wh <> 0 Then Px3(X, Y, P_DKGRAY) Else Px3(X, Y, P_BLACK);
End;

{ tete du cavalier (profil plat), museau a gauche pour les blancs, a
  droite pour les noirs }
Procedure Knight3(Xc, Zc, Wh, Id : LongInt);
Var ZD, X0, Y0, K, Y, Ya, Yb, H, L, R, L1, R1, L2, R2, H1, H2, Sg, Ex, Ey, Xl, Xr : LongInt;
Begin
  ZD := Zc + D3 * 100;
  X0 := Cx3 + Xc * F3 Div ZD;
  Y0 := Yh3 + Hc3 * 100 * F3 Div ZD;
  If Wh <> 0 Then Sg := 1 Else Sg := -1;
  K := 0;
  While K < 39 Do
  Begin
    H1 := KnHead[K]; L1 := KnHead[K + 1]; R1 := KnHead[K + 2];
    H2 := KnHead[K + 3]; L2 := KnHead[K + 4]; R2 := KnHead[K + 5];
    Ya := Y0 - H2 * F3 Div ZD; Yb := Y0 - H1 * F3 Div ZD;
    For Y := Ya To Yb Do
    Begin
      H := (Y0 - Y) * ZD Div F3;
      If H < H1 Then H := H1;
      If H > H2 Then H := H2;
      L := L1 + (L2 - L1) * (H - H1) Div (H2 - H1);
      R := R1 + (R2 - R1) * (H - H1) Div (H2 - H1);
      If Sg > 0 Then
      Begin
        Xl := X0 + L * F3 Div ZD; Xr := X0 + R * F3 Div ZD;
      End
      Else
      Begin
        Xl := X0 - R * F3 Div ZD; Xr := X0 - L * F3 Div ZD;
      End;
      Flat3(Y, Xl, Xr, Wh, Id);
      { criniere : le bord arriere plus sombre }
      If (H >= 58) And (H <= 108) Then
      Begin
        If Sg > 0 Then Dot3(Xr, Y, Wh) Else Dot3(Xl, Y, Wh);
        If Sg > 0 Then Dot3(Xr - 1, Y, Wh) Else Dot3(Xl + 1, Y, Wh);
      End;
    End;
    K := K + 3;
  End;
  { oeil et naseau }
  Ex := X0 - Sg * 16 * F3 Div ZD; Ey := Y0 - 93 * F3 Div ZD;
  Px3(Ex, Ey, P_BLACK); Px3(Ex + 1, Ey, P_BLACK); Px3(Ex, Ey + 1, P_BLACK); Px3(Ex + 1, Ey + 1, P_BLACK);
  If Wh = 0 Then
  Begin
    Px3(Ex, Ey, P_GRAY); Px3(Ex + 1, Ey, P_WHITE);
  End;
  Ex := X0 - Sg * 33 * F3 Div ZD; Ey := Y0 - 82 * F3 Div ZD;
  Dot3(Ex, Ey, Wh); Dot3(Ex + Sg, Ey, Wh);
End;

{ croix du roi (flat) }
Procedure Cross3(Xc, Zc, Wh, Id : LongInt);
Var ZD, X0, Y0, Y, H : LongInt;
Begin
  ZD := Zc + D3 * 100;
  X0 := Cx3 + Xc * F3 Div ZD;
  Y0 := Yh3 + Hc3 * 100 * F3 Div ZD;
  For Y := Y0 - 126 * F3 Div ZD To Y0 - 98 * F3 Div ZD Do
  Begin
    H := (Y0 - Y) * ZD Div F3;
    If (H >= 110) And (H <= 117) Then Flat3(Y, X0 - 12 * F3 Div ZD, X0 + 12 * F3 Div ZD, Wh, Id)
    Else Flat3(Y, X0 - 4 * F3 Div ZD, X0 + 4 * F3 Div ZD, Wh, Id);
  End;
End;

{ ombre portee de la piece de la case (col, rangee) : ellipse sur le
  plateau, derriere et a droite (lumiere devant a gauche) ; Ht : hauteur
  de la piece }
Procedure Shadow3(Col, Rw, Ht : LongInt);
Var Xc, Zc, ZD, X0, Y0, Rx, Ry, Dy, Dx, W, X, Y, A, C, Rz : LongInt;
Begin
  Rz := 26 + Ht Div 6;
  Xc := Col * 100 - 350 + 12; Zc := Rw * 100 + 50 + Rz Div 2;
  ZD := Zc + D3 * 100;
  X0 := Cx3 + Xc * F3 Div ZD;
  Y0 := Yh3 + Hc3 * 100 * F3 Div ZD;
  Rx := 37 * F3 Div ZD;
  Ry := Hc3 * 100 * F3 Div ZD * Rz Div ZD;
  If Ry < 1 Then Ry := 1;
  For Dy := -Ry To Ry Do
  Begin
    Y := Y0 + Dy;
    If (Y < 0) Or (Y >= H3) Then Continue;
    W := ISqrt((Ry * Ry - Dy * Dy) * 256) * Rx Div (Ry * 16);
    A := (H3 - 1 - Y) * W3;
    For Dx := -W To W Do
    Begin
      X := X0 + Dx;
      If (X < 0) Or (X >= W3) Then Continue;
      C := Fb3[A + X];
      If C = P_BACK Then Continue;
      If DarkC[C] >= 0 Then Fb3[A + X] := DarkC[C]
      Else If ((X + Y) And 1) = 0 Then Fb3[A + X] := P_BLACK;
    End;
  End;
End;

Function PieceHt(A : LongInt) : LongInt;
Begin
  Case A Of
    PAWN : PieceHt := 83;
    KNIGHT : PieceHt := 116;
    BISHOP : PieceHt := 106;
    ROOK : PieceHt := 98;
    QUEEN : PieceHt := 114;
  Else
    PieceHt := 126;
  End;
End;

{ piece P de la case (col, rangee) : solides du fond vers l'avant }
Procedure Piece3(Col, Rw, P, Id : LongInt);
Var Xc, Zc, Wh, K, ZD, X0, Y0, Y, Ya, Yb : LongInt;
Begin
  Xc := Col * 100 - 350; Zc := Rw * 100 + 50;
  If P > 0 Then Wh := 1 Else Wh := 0;
  Case AbsI(P) Of
    PAWN : Solid3(Xc, Zc, 0, PR_PAWN, Wh, Id);
    KNIGHT :
      Begin
        Solid3(Xc, Zc, 0, PR_KNIGHT, Wh, Id);
        Knight3(Xc, Zc, Wh, Id);
      End;
    BISHOP :
      Begin
        Solid3(Xc, Zc, 0, PR_BISHOP, Wh, Id);
        { fente de la mitre }
        ZD := Zc + D3 * 100;
        X0 := Cx3 + Xc * F3 Div ZD;
        Y0 := Yh3 + Hc3 * 100 * F3 Div ZD;
        Ya := Y0 - 82 * F3 Div ZD; Yb := Y0 - 68 * F3 Div ZD;
        For Y := Ya To Yb Do
        Begin
          K := X0 - 3 + (Y - Ya) * 6 Div MaxI(1, Yb - Ya);
          Dot3(K, Y, Wh); Dot3(K + 1, Y, Wh);
        End;
      End;
    ROOK :
      Begin
        Solid3(Xc, Zc, 0, PR_ROOK, Wh, Id);
        { creux du dessus, puis les merlons du fond et ceux de devant }
        ZD := Zc + D3 * 100;
        X0 := Cx3 + Xc * F3 Div ZD;
        Y0 := Yh3 + Hc3 * 100 * F3 Div ZD;
        Ell3(X0, Y0 - 86 * F3 Div ZD, 17 * F3 Div ZD, 17 * F3 Div ZD * (Hc3 * 100 - 86) Div ZD, 2, Wh, Id);
        Solid3(Xc - 17, Zc + 17, 86, PR_MERLON, Wh, Id);
        Solid3(Xc + 17, Zc + 17, 86, PR_MERLON, Wh, Id);
        Solid3(Xc - 17, Zc - 17, 86, PR_MERLON, Wh, Id);
        Solid3(Xc + 17, Zc - 17, 86, PR_MERLON, Wh, Id);
      End;
    QUEEN :
      Begin
        Solid3(Xc, Zc, 0, PR_QUEEN, Wh, Id);
        For K := 0 To 3 Do Solid3(Xc + CrownX[K], Zc + CrownZ[K], 88, PR_BALL, Wh, Id);
        Solid3(Xc, Zc, 90, PR_QTOP, Wh, Id);
        For K := 4 To 5 Do Solid3(Xc + CrownX[K], Zc + CrownZ[K], 88, PR_BALL, Wh, Id);
      End;
    KING :
      Begin
        Solid3(Xc, Zc, 0, PR_KING, Wh, Id);
        Solid3(Xc, Zc, 94, PR_KTOP, Wh, Id);
        Cross3(Xc, Zc, Wh, Id);
      End;
  End;
End;

{ plateau : chaque point de l'image par la projection inverse }
Procedure Floor3D;
Var Y, X, A, Q, ZD, Z, Xp, Col, Rw, S, Fx, Fz, C, YE, YF, XF, Dx, Dz : LongInt;
Begin
  YE := Yh3 + Hc3 * 100 * F3 Div (D3 * 100 - 35);
  YF := Yh3 + (Hc3 * 100 + 30) * F3 Div (D3 * 100 - 35);
  XF := 435 * F3 Div (D3 * 100 - 35);
  For Y := 0 To H3 - 1 Do
  Begin
    A := (H3 - 1 - Y) * W3;
    For X := 0 To W3 - 1 Do
    Begin
      Fb3[A + X] := P_BACK; Ob3[A + X] := 0;
    End;
    Q := Y - Yh3;
    If Q <= 0 Then Continue;
    If Y > YE Then
    Begin
      { face avant du plateau (bois dans l'ombre) }
      If Y <= YF Then
        For X := MaxI(0, Cx3 - XF) To MinI(W3 - 1, Cx3 + XF) Do
          If (Y = YE + 1) Or (Bayer[(Y And 3) * 4 + (X And 3)] < 9) Then Fb3[A + X] := P_BROWN
          Else Fb3[A + X] := P_BLACK;
      Continue;
    End;
    ZD := Hc3 * 100 * F3 Div Q;
    Z := ZD - D3 * 100;
    If (Z < -35) Or (Z >= 835) Then Continue;
    For X := 0 To W3 - 1 Do
    Begin
      Xp := (X - Cx3) * ZD Div F3;
      If (Xp < -435) Or (Xp >= 435) Then Continue;
      If (Xp < -400) Or (Xp >= 400) Or (Z < 0) Or (Z >= 800) Then
      Begin
        { cadre de bois, filet noir contre les cases }
        If (Xp >= -406) And (Xp < 406) And (Z >= -6) And (Z < 806) Then C := P_BLACK Else C := P_BROWN;
        Fb3[A + X] := C;
        Continue;
      End;
      Col := (Xp + 400) Div 100; Rw := Z Div 100;
      Fx := (Xp + 400) Mod 100; Fz := Z Mod 100;
      S := ColRowSq(Col, Rw);
      If Odd((S And 7) + (S Shr 3)) Then C := P_GRAY Else C := P_DKCYAN;
      If S = Sel Then C := P_YELLOW;
      If (S = LastFrom) Or (S = LastTo) Then
        If (Fx < 7) Or (Fx > 92) Or (Fz < 6) Or (Fz > 93) Then C := P_BLUE;
      If (CurOn <> 0) And (S = Cur) Then
        If (Fx < 10) Or (Fx > 89) Or (Fz < 9) Or (Fz > 90) Then C := P_RED;
      If Tgt3[S] <> 0 Then
      Begin
        Dx := Fx - 50; Dz := Fz - 50;
        If Dx * Dx + Dz * Dz < 13 * 13 Then C := P_GREEN
        Else If Dx * Dx + Dz * Dz < 17 * 17 Then C := P_DKGREEN;
      End;
      Fb3[A + X] := C;
    End;
  End;
End;

{ image complete : plateau, ombres, pieces (du fond vers l'avant),
  contours }
Procedure Render3D;
Var Col, Rw, S, N, K, X, Y, A, Id, C : LongInt;
Begin
  Layout3D;
  For K := 0 To 63 Do Tgt3[K] := 0;
  If Sel >= 0 Then
  Begin
    Ply := 0;
    N := LegalMoves;
    For K := 0 To N - 1 Do
      If MvFrom(LegL[K]) = Sel Then Tgt3[MvTo(LegL[K])] := 1;
  End;
  Floor3D;
  For Rw := 7 DownTo 0 Do
    For Col := 0 To 7 Do
    Begin
      S := ColRowSq(Col, Rw);
      If Bd[S] <> 0 Then Shadow3(Col, Rw, PieceHt(AbsI(Bd[S])));
    End;
  NOb := 0;
  For Rw := 7 DownTo 0 Do
    For Col := 0 To 7 Do
    Begin
      S := ColRowSq(Col, Rw);
      If (Bd[S] <> 0) And (NOb < 40) Then
      Begin
        Inc(NOb);
        ObSq[NOb] := S;
        { contour : rouge sous le curseur, jaune pour la piece choisie }
        If (CurOn <> 0) And (S = Cur) Then ObCol[NOb] := P_RED
        Else If S = Sel Then ObCol[NOb] := P_YELLOW
        Else ObCol[NOb] := P_BLACK;
        Piece3(Col, Rw, Bd[S], NOb);
      End;
    End;
  { contour d'une piece : ses points voisins d'une piece plus lointaine
    ou du plateau }
  For Y := 0 To H3 - 1 Do
  Begin
    A := (H3 - 1 - Y) * W3;
    For X := 0 To W3 - 1 Do
    Begin
      Id := Ob3[A + X];
      If Id = 0 Then Continue;
      C := 0;
      If (X > 0) And (Ob3[A + X - 1] < Id) Then C := 1;
      If (X < W3 - 1) And (Ob3[A + X + 1] < Id) Then C := 1;
      If (Y > 0) And (Ob3[A + W3 + X] < Id) Then C := 1;
      If (Y < H3 - 1) And (Ob3[A - W3 + X] < Id) Then C := 1;
      If C <> 0 Then Fb3[A + X] := ObCol[Id];
    End;
  End;
  Ok3 := 1;
End;

{ case sous le point (Mx, My) de la fenetre (vue 3D) : la piece dessinee
  a cet endroit, sinon la case du plateau (projection inverse) }
Function SqAt3(Mx, My : LongInt) : LongInt;
Var Y, Id : LongInt;
Begin
  SqAt3 := -1;
  If Ok3 = 0 Then Exit;
  Y := CH - 1 - My;
  If (Mx < 0) Or (Mx >= W3) Or (Y < 0) Or (Y >= H3) Then Exit;
  Id := Ob3[(H3 - 1 - Y) * W3 + Mx];
  If (Id > 0) And (Id <= NOb) Then SqAt3 := ObSq[Id]
  Else SqAt3 := Floor3DSq(Mx, Y);
End;

{ dessin de la vue 3D dans la fenetre : image, puis lettres et chiffres }
Procedure Paint3D(Hps : LongInt);
Var P : Array[0..7] Of LongInt; K, X, Y, ZD : LongInt;
Begin
  Render3D;
  WrL(LongInt(@Bmi3), 16);
  WrL(LongInt(@Bmi3) + 4, W3);
  WrL(LongInt(@Bmi3) + 8, H3);
  WrW(LongInt(@Bmi3) + 12, 1);
  WrW(LongInt(@Bmi3) + 14, 8);
  P[0] := 0; P[1] := CH - H3; P[2] := W3; P[3] := CH;
  P[4] := 0; P[5] := 0; P[6] := W3; P[7] := H3;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb3), LongInt(@Bmi3), 4, LongInt(@P), $CC, 0);
  { colonnes sous la face avant, rangees a gauche du cadre }
  For K := 0 To 7 Do
  Begin
    ZD := D3 * 100 - 35;
    X := Cx3 + (K * 100 - 350) * F3 Div ZD;
    Y := Yh3 + (Hc3 * 100 + 30) * F3 Div ZD + 3;
    TextXY(Hps, X - 4, CH - Y - 16, Chr(97 + (ColRowSq(K, 0) And 7)), CLR_BLACK, CLR_PALEGRAY);
    ZD := K * 100 + 50 + D3 * 100;
    X := Cx3 - 435 * F3 Div ZD - 14;
    Y := Yh3 + Hc3 * 100 * F3 Div ZD;
    TextXY(Hps, X, CH - Y - 8, Chr(49 + (ColRowSq(0, K) Shr 3)), CLR_BLACK, CLR_PALEGRAY);
  End;
End;
End;

Procedure PaintAll(H : LongInt);
Var Hps, S, X, Y, X0, Y0, K, N, Base, C, Row : LongInt; Rc : Array[0..3] Of LongInt; T : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  BoardOrigin(X0, Y0);
  If View3D <> 0 Then
  Begin
    { vue 3D : l'image recouvre la gauche de la fenetre }
    Layout3D;
    Rc[0] := W3;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    If CH > H3 Then
    Begin
      Rc[0] := 0; Rc[1] := 0; Rc[2] := W3; Rc[3] := CH - H3;
      Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    End;
    Paint3D(Hps);
  End
  Else
  Begin
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Shape(Hps, X0 - 4, Y0 - 4, X0 + 8 * Sq + 3, Y0 + 8 * Sq + 3, CLR_BROWN, CLR_BLACK, 0);
  { coups possibles de la piece choisie }
  N := 0;
  If Sel >= 0 Then N := LegalMoves;
  For S := 0 To 63 Do
  Begin
    SqXY(S, X, Y);
    If Odd((S And 7) + (S Shr 3)) Then C := CLR_PALEGRAY Else C := CLR_DARKCYAN;
    If S = Sel Then C := CLR_YELLOW;
    Rc[0] := X; Rc[1] := Y; Rc[2] := X + Sq; Rc[3] := Y + Sq;
    Dummy := WinFillRect(Hps, LongInt(@Rc), C);
    If (S = LastFrom) Or (S = LastTo) Then
    Begin
      GBox(Hps, X + 1, Y + 1, X + Sq - 2, Y + Sq - 2, CLR_BLUE, DRO_OUTLINE, 0);
      GBox(Hps, X + 2, Y + 2, X + Sq - 3, Y + Sq - 3, CLR_BLUE, DRO_OUTLINE, 0);
    End;
    If Bd[S] <> 0 Then DrawPiece(Hps, X, Y, Bd[S]);
  End;
  For K := 0 To N - 1 Do
    If MvFrom(LegL[K]) = Sel Then
    Begin
      SqXY(MvTo(LegL[K]), X, Y);
      Shape(Hps, X + Sq Div 2 - 5, Y + Sq Div 2 - 5, X + Sq Div 2 + 5, Y + Sq Div 2 + 5, CLR_GREEN, CLR_DARKGREEN, 10);
    End;
  { coordonnees }
  For K := 0 To 7 Do
  Begin
    SqXY(K, X, Y);
    TextXY(Hps, X + Sq Div 2 - 4, Y0 - 22, Chr(97 + K), CLR_BLACK, CLR_PALEGRAY);
    SqXY(K * 8, X, Y);
    TextXY(Hps, X0 - 18, Y + Sq Div 2 - 8, Chr(49 + K), CLR_BLACK, CLR_PALEGRAY);
  End;
  { curseur de case (clavier, manette) : cadre rouge }
  If CurOn <> 0 Then
  Begin
    SqXY(Cur, X, Y);
    For K := 0 To 2 Do GBox(Hps, X + K, Y + K, X + Sq - 1 - K, Y + Sq - 1 - K, CLR_RED, DRO_OUTLINE, 0);
  End;
  End;
  { panneau : etat et coups joues }
  X := X0 + 8 * Sq + 20;
  TextXY(Hps, X, CH - 24, 'Echecs', CLR_DARKBLUE, CLR_PALEGRAY);
  If NetWas <> 0 Then
  Begin
    If Online <> 0 Then T := 'En ligne : ' + OppName Else T := 'Contre ' + OppName + ' (fini)';
    If Length(T) > 26 Then T := Copy(T, 1, 26);
  End
  Else If Demo <> 0 Then T := 'D' + Chr(130) + 'monstration'
  Else If TwoPlayers <> 0 Then T := 'Deux joueurs'
  Else
  Begin
    Case Level Of
      1 : T := 'Niveau : facile';
      2 : T := 'Niveau : moyen';
    Else
      T := 'Niveau : difficile';
    End;
  End;
  TextXY(Hps, X, CH - 42, T, CLR_BLACK, CLR_PALEGRAY);
  { etat sur deux lignes au besoin }
  T := Status;
  If (Online <> 0) And (Over = 0) Then
  Begin
    If MyColor = 1 Then T := 'Blancs' Else T := 'Noirs';
    If Side = MyColor Then T := T + ' : ' + Chr(133) + ' vous de jouer.' Else T := T + ' ; au tour de ' + OppName + '.';
    If Copy(Status, 1, 7) = 'Echec !' Then T := 'Echec ! ' + T;
  End;
  If Length(T) > 26 Then
  Begin
    K := 26;
    While (K > 1) And (T[K] <> ' ') Do Dec(K);
    TextXY(Hps, X, CH - 66, Copy(T, 1, K - 1), CLR_DARKRED, CLR_PALEGRAY);
    TextXY(Hps, X, CH - 82, Copy(T, K + 1, 255), CLR_DARKRED, CLR_PALEGRAY);
  End
  Else TextXY(Hps, X, CH - 66, T, CLR_DARKRED, CLR_PALEGRAY);
  TextXY(Hps, X, CH - 108, 'Coups :', CLR_DARKBLUE, CLR_PALEGRAY);
  Base := MaxI(0, ((NHist + 1) Div 2) - 16);
  Row := 0;
  K := Base * 2;
  While K < NHist Do
  Begin
    T := IStr(K Div 2 + 1) + '. ' + HText[K];
    If K + 1 < NHist Then
    Begin
      While Length(T) < 15 Do T := T + ' ';
      T := T + HText[K + 1];
    End;
    TextXY(Hps, X, CH - 126 - Row * 16, T, CLR_BLACK, CLR_PALEGRAY);
    Inc(Row);
    K := K + 2;
  End;
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then TextXY(Hps, X, 6, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then TextXY(Hps, X, 6, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else TextXY(Hps, X, 6, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Fenetre                                                               }
{ ==================================================================== }

Procedure ClickSquare(S : LongInt);
Var N, K, M : LongInt;
Begin
  If (S < 0) Or (Over <> 0) Or (Thinking <> 0) Or (Demo <> 0) Then Exit;
  Cur := S;
  If (NetWas = 0) And (TwoPlayers = 0) And (Side = CompSide) Then Exit;
  If (NetWas <> 0) And ((Online = 0) Or (Side <> MyColor)) Then
  Begin
    If Online <> 0 Then PlaySnd(SND_BAD);
    Exit;
  End;
  If Bd[S] * Side > 0 Then
  Begin
    { piece du camp au trait : choisie }
    If Sel = S Then Sel := -1 Else Sel := S;
    Inval;
    Exit;
  End;
  If Sel < 0 Then
  Begin
    { piece de l'adversaire sans piece choisie : refuse }
    If Bd[S] <> 0 Then PlaySnd(SND_BAD);
    Inval;
    Exit;
  End;
  N := LegalMoves;
  M := 0;
  For K := 0 To N - 1 Do
    If (MvFrom(LegL[K]) = Sel) And (MvTo(LegL[K]) = S) Then
      If (M = 0) Or (MvPromo(LegL[K]) = QUEEN) Then M := LegL[K];
  If M <> 0 Then PlayMove(M)
  Else
  Begin
    { coup refuse : son doux, la selection est levee }
    Sel := -1;
    PlaySnd(SND_BAD);
    Inval;
  End;
End;

{ case designee par un clic dans la vue 3D : une case d'arrivee de la
  piece choisie sous le point l'emporte sur la piece dessinee devant elle
  (une piece cache le bas de la case qui est derriere elle) }
Function Click3D(Mx, My : LongInt) : LongInt;
Var F, N, K, R : LongInt;
Begin
  R := SqAt3(Mx, My);
  F := Floor3DSq(Mx, CH - 1 - My);
  If (Sel >= 0) And (F >= 0) And (F <> R) Then
  Begin
    Ply := 0;
    N := LegalMoves;
    For K := 0 To N - 1 Do
      If (MvFrom(LegL[K]) = Sel) And (MvTo(LegL[K]) = F) Then R := F;
  End;
  Click3D := R;
End;

{ --- curseur de case (clavier, manette) --- }

{ deplacement du curseur : Dx vers la droite de l'ecran, Dy vers le haut
  (le fond de l'echiquier) ; l'echiquier tourne inverse les sens }
Procedure MoveCursor(Dx, Dy : LongInt);
Var F, R : LongInt;
Begin
  If (Cur < 0) Or (Cur > 63) Then Cur := 12;
  If Flipped Then
  Begin
    Dx := -Dx; Dy := -Dy;
  End;
  F := (Cur And 7) + Dx; R := (Cur Shr 3) + Dy;
  If F < 0 Then F := 0;
  If F > 7 Then F := 7;
  If R < 0 Then R := 0;
  If R > 7 Then R := 7;
  Cur := R * 8 + F; CurOn := 1;
  Inval;
End;

{ A, Entree, Espace : la piece sous le curseur, puis la case d'arrivee }
Procedure CursorAct;
Begin
  CurOn := 1;
  ClickSquare(Cur);
  Inval;
End;

{ B, Echap : la selection est levee }
Procedure CursorCancel;
Begin
  CurOn := 1;
  If Sel >= 0 Then Sel := -1;
  Inval;
End;

{ --- demonstration : l'ordinateur contre lui-meme --- }

Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Echecs - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Echecs'));
End;

Procedure DemoStart;
Begin
  Demo := 1; DemoTick := 0; DemoWait := 0;
  CheckItem(CM_DEMO, True);
  NewGame;
  Status := 'L''ordinateur joue les deux camps.';
  SetTitle;
  Inval;
End;

Procedure DemoStop;
Begin
  If Demo = 0 Then Exit;
  Demo := 0; DemoWait := 0;
  CheckItem(CM_DEMO, False);
  SetTitle;
  NewGame;
End;

Function Rnd(N : LongInt) : LongInt;
Begin
  RndSeed := (RndSeed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 1 Then Rnd := 0 Else Rnd := (RndSeed Shr 8) Mod N;
End;

{ coup de la demonstration : la recherche du jeu (profondeur D), puis un
  coup au hasard parmi ceux qui valent le meilleur a Tol centiemes de
  pion pres (les autres coups sont cherches avec Alpha = meilleur - Tol :
  ceux qui echouent valent moins) }
Function DemoBest(D, Tol : LongInt) : LongInt;
Var N, K, Base, V, BestV, Alpha, NC : LongInt; Mv, Vl : Array[0..MaxMoves - 1] Of LongInt;
Begin
  Nodes := 0; Ply := 0;
  Base := 0;
  N := GenMoves(Base, False);
  OrderMoves(Base, N);
  BestV := -Inf; Alpha := -Inf; NC := 0;
  For K := 0 To N - 1 Do
    If MakeLegal(MvList[Base + K]) Then
    Begin
      V := -Search(D - 1, -Inf, -Alpha);
      PopPos;
      Mv[NC] := MvList[Base + K]; Vl[NC] := V;
      Inc(NC);
      If V > BestV Then BestV := V;
      If BestV - Tol > Alpha Then Alpha := BestV - Tol;
    End;
  DemoBest := 0;
  If NC = 0 Then Exit;
  N := 0;
  For K := 0 To NC - 1 Do
    If (Vl[K] > BestV - Tol) Or (Vl[K] = BestV) Then
    Begin
      Mv[N] := Mv[K];
      Inc(N);
    End;
  DemoBest := Mv[Rnd(N)];
End;

{ un tic de la minuterie (50 ms) : un coup a peu pres chaque seconde ;
  apres la fin d'une partie, une autre commence trois secondes plus tard }
Procedure DemoStep;
Var M : LongInt;
Begin
  If (Demo = 0) Or (InDlg > 0) Then Exit;
  Inc(DemoTick);
  If (Over <> 0) Or (NHist >= DemoMaxPly) Then
  Begin
    If DemoWait = 0 Then
    Begin
      DemoWait := 60;
      If Over = 0 Then
      Begin
        Over := 3;
        Status := 'Nulle : ' + IStr(DemoMaxPly Div 2) + ' coups joues.';
        PlaySnd(SND_END);
      End;
      Inval;
    End;
    Dec(DemoWait);
    If DemoWait = 0 Then
    Begin
      NewGame;
      Status := 'Nouvelle partie de d' + Chr(130) + 'monstration.';
      DemoTick := 0;
      Inval;
    End;
    Exit;
  End;
  If DemoTick < 20 Then Exit;
  DemoTick := 0;
  M := DemoBest(MinI(Level, 2), 12);
  If M <> 0 Then PlayMove(M) Else UpdateStatus;
End;

Procedure SetLevel(N : LongInt);
Begin
  Level := N;
  CheckItem(CM_LEVEL1, N = 1); CheckItem(CM_LEVEL2, N = 2); CheckItem(CM_LEVEL3, N = 3);
  Inval;
End;

{ une partie en ligne en cours : demander d'abandonner (partie perdue) }
Function LeaveOnline : Boolean;
Begin
  LeaveOnline := True;
  If Online = 0 Then Exit;
  If Over <> 0 Then Exit;
  If AskYes('Une partie en ligne contre ' + OppName + ' est en cours. L''abandonner (partie perdue) ?',
            'Echecs en ligne') Then NetResign
  Else LeaveOnline := False;
End;

{ --- reglages : C:\ECHECS.INI --- }

Const
  IniName = 'C:\ECHECS.INI';

Procedure SaveIni;
Var F : Text;
Begin
  If (TestMode <> 0) Or (NoIni <> 0) Then Exit;
  Assign(F, IniName);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '[Echecs]');
  WriteLn(F, 'Niveau=' + IStr(Level));
  If CompSide = 1 Then WriteLn(F, 'Noirs=1') Else WriteLn(F, 'Noirs=0');
  WriteLn(F, 'DeuxJoueurs=' + IStr(TwoPlayers));
  WriteLn(F, 'Vue3D=' + IStr(View3D));
  WriteLn(F, 'Sons=' + IStr(SoundOn));
  WriteLn(F, 'Manette=' + IStr(PadUse));
  WriteLn(F, 'NumeroManette=' + IStr(PadIdx + 1));
  Close(F);
  Dummy := IOResult;
End;

Procedure LoadIni;
Var F : Text; S, Key : String; V, E, P : LongInt;
Begin
  If (TestMode <> 0) Or (NoIni <> 0) Then Exit;
  Assign(F, IniName);
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then S := '';
    P := Pos('=', S);
    If P > 1 Then
    Begin
      Key := Copy(S, 1, P - 1);
      Val(Copy(S, P + 1, 10), V, E);
      If E = 0 Then
      Begin
        If (Key = 'Niveau') And (V >= 1) And (V <= 3) Then Level := V;
        If Key = 'Noirs' Then
        Begin
          If V <> 0 Then CompSide := 1 Else CompSide := -1;
        End;
        If Key = 'DeuxJoueurs' Then TwoPlayers := Ord(V <> 0);
        If Key = 'Vue3D' Then View3D := Ord(V <> 0);
        If Key = 'Sons' Then SoundOn := Ord(V <> 0);
        If Key = 'Manette' Then PadUse := Ord(V <> 0);
        If (Key = 'NumeroManette') And (V >= 1) And (V <= 4) Then PadIdx := V - 1;
      End;
    End;
  End;
  Close(F);
  Dummy := IOResult;
End;

{ boite "Etat de la manette" }
Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue au ' +
         'clavier et ' + Chr(133) + ' la souris.');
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
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  N := GpCall(FnCount, 0, 0, 0);
  LAdd('Manette choisie : ' + IStr(PadIdx + 1));
  If PadUse <> 0 Then LAdd(' (utilis' + Chr(130) + 'e par le jeu).' + Chr(10))
  Else LAdd(' (le jeu ne l''utilise pas : menu Manette).' + Chr(10));
  If Cn <> 0 Then LAdd('Connexion : branch' + Chr(130) + 'e et pr' + Chr(136) + 'te (' + IStr(GpSt[8]) +
                       ' rapports re' + Chr(135) + 'us).' + Chr(10))
  Else If PadIdx < N Then LAdd('Connexion : d' + Chr(130) + 'branch' + Chr(130) + 'e.' + Chr(10))
  Else LAdd('Connexion : aucune manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'tect' + Chr(130) + 'e.' + Chr(10));
  If (PadIdx < N) And (FnInfo <> 0) And (GpCall(FnInfo, PadIdx, LongInt(@GpInf), 0) = 0) Then
  Begin
    LAdd('Nom : ' + GpZStr(192) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.' + Chr(10) + Chr(10) + 'Croix ou stick : curseur ; A : choisir la pi' + Chr(138) + 'ce puis la case ; ' +
       'B : annuler la s' + Chr(130) + 'lection ; X : annuler le coup ; Y : vue 2D ou 3D ; Menu : nouvelle ' +
       'partie ; Affichage : d' + Chr(130) + 'monstration.');
  LMsgBox(Chr(144) + 'tat de la manette');
End;

Procedure Command(Id : LongInt);
Begin
  If Thinking <> 0 Then Exit;
  { une commande arrete la demonstration (sauf l'affichage, les sons et
    l'aide) }
  If (Demo <> 0) And (Id <> CM_DEMO) And (Id <> CM_VIEW3D) And (Id <> CM_SOUND) And (Id <> CM_RULES) And
     (Id <> CM_ABOUT) And (Id <> CM_PADINFO) Then DemoStop;
  If (NetWas <> 0) And ((Id = CM_NEW) Or (Id = CM_BLACK) Or (Id = CM_TWO) Or (Id = CM_ONLINE) Or (Id = CM_DEMO)) Then
  Begin
    If Not LeaveOnline Then Exit;
    NetWas := 0;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_ONLINE : NetStart;
    CM_UNDO : If NetWas = 0 Then UndoMove;
    CM_DEMO : If Demo <> 0 Then DemoStop Else DemoStart;
    CM_QUIT : If Client <> 0 Then Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_LEVEL1 : SetLevel(1);
    CM_LEVEL2 : SetLevel(2);
    CM_LEVEL3 : SetLevel(3);
    CM_BLACK :
      Begin
        CompSide := -CompSide;
        CheckItem(CM_BLACK, CompSide = 1);
        NewGame;
      End;
    CM_TWO :
      Begin
        TwoPlayers := 1 - TwoPlayers;
        CheckItem(CM_TWO, TwoPlayers <> 0);
        NewGame;
      End;
    CM_VIEW3D :
      Begin
        View3D := 1 - View3D;
        CheckItem(CM_VIEW3D, View3D <> 0);
        Inval;
      End;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        CheckItem(CM_SOUND, SoundOn <> 0);
      End;
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadUse := 1 - PadUse;
        PadConn := 0; PadPrev := 0; PadAsk := 0;
        CheckItem(CM_PADUSE, PadUse <> 0);
        Inval;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      Begin
        PadIdx := Id - CM_PAD1;
        PadConn := 0; PadPrev := 0; PadAsk := 0;
        CheckItem(CM_PAD1, PadIdx = 0); CheckItem(CM_PAD2, PadIdx = 1);
        CheckItem(CM_PAD3, PadIdx = 2); CheckItem(CM_PAD4, PadIdx = 3);
        Inval;
      End;
    CM_PADINFO : PadStatus;
    CM_RULES :
      Begin
        LClr;
        LAdd('Cliquez une de vos pi' + Chr(138) + 'ces : ses cases d''arriv' + Chr(130) + 'e sont marqu' + Chr(130) +
             'es ; cliquez ensuite la case choisie. Roque : d' + Chr(130) + 'placez le roi de deux cases. ');
        LAdd('Un pion qui atteint la derni' + Chr(138) + 're rang' + Chr(130) + 'e devient une dame. ' +
             'F2 : nouvelle partie, Ctrl+Z : annuler le dernier coup.' + Chr(10) + Chr(10));
        LAdd('Clavier : fl' + Chr(138) + 'ches (curseur de case, cadre rouge), Entr' + Chr(130) + 'e ou Espace ' +
             '(choisir la pi' + Chr(138) + 'ce, puis la case), Echap (annuler la s' + Chr(130) + 'lection).' + Chr(10));
        LAdd('Manette (menu Manette) : croix ou stick (curseur), A (choisir), B (annuler la s' + Chr(130) +
             'lection), X (annuler le coup), Y (vue 2D ou 3D), Menu (nouvelle partie), Affichage ' +
             '(d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
        LAdd('Options -> Vue 3D : l''' + Chr(130) + 'chiquier en perspective, vu de votre c' + Chr(147) + 't' +
             Chr(130) + ' ; un clic sur une pi' + Chr(138) + 'ce ou sur une case la choisit. Options -> Sons : ' +
             'pi' + Chr(138) + 'ce pos' + Chr(130) + 'e, prise, ' + Chr(130) + 'chec, fin de partie, coup refus' +
             Chr(130) + '.' + Chr(10));
        LAdd('Partie -> D' + Chr(130) + 'monstration : l''ordinateur joue contre lui-m' + Chr(136) + 'me, un coup ' +
             'chaque seconde ; un clic, une touche ou le menu l''arr' + Chr(136) + 'te.');
        LMsgBox('Echecs - R' + Chr(138) + 'gles');
      End;
    CM_ABOUT : ShowMsg('Echecs pour OS2-Zero (Presentation Manager) : r' + Chr(138) + 'gles compl' + Chr(138) +
                       'tes, recherche alpha-b' + Chr(136) + 'ta, vue 3D, sons, manette de jeu et d' + Chr(130) +
                       'monstration. Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                       'A propos des Echecs');
  End;
  Case Id Of
    CM_LEVEL1, CM_LEVEL2, CM_LEVEL3, CM_BLACK, CM_TWO, CM_VIEW3D, CM_SOUND, CM_PADUSE, CM_PAD1, CM_PAD2, CM_PAD3,
    CM_PAD4 : SaveIni;
  End;
End;

{ --- manette : boutons et directions a chaque tic (50 ms) --- }

Var
  PadSave : String;                    { etat cache par la question }

{ etat de la manette : boutons B (TGpState), chapeau Hat (-1 au repos),
  stick gauche (Lx, Ly ; haut > 0) }
Procedure PadButtons(B, Hat, Lx, Ly : LongInt);
Var Nw, Dx, Dy, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  If Thinking <> 0 Then Exit;
  { demonstration : un bouton l'arrete }
  If Demo <> 0 Then
  Begin
    If Nw <> 0 Then DemoStop;
    PadDir := 4;
    Exit;
  End;
  { question "Nouvelle partie ?" : A oui, B ou Menu non }
  If PadAsk <> 0 Then
  Begin
    If (Nw And GB_A) <> 0 Then
    Begin
      PadAsk := 0;
      Command(CM_NEW);
    End
    Else If (Nw And (GB_B Or GB_MENU)) <> 0 Then
    Begin
      PadAsk := 0;
      Status := PadSave;
      Inval;
    End;
    Exit;
  End;
  { direction : croix (boutons ou chapeau), sinon stick gauche }
  Dx := 0; Dy := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Then Dx := -1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Then Dx := 1;
  If ((B And GB_UP) <> 0) Or (Hat = 0) Or (Hat = 1) Or (Hat = 7) Then Dy := 1;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Then Dy := -1;
  If (Dx = 0) And (Dy = 0) Then
  Begin
    If AbsI(Lx) >= AbsI(Ly) Then
    Begin
      If Lx > GP_DZ Then Dx := 1 Else If Lx < -GP_DZ Then Dx := -1;
    End
    Else
    Begin
      If Ly > GP_DZ Then Dy := 1 Else If Ly < -GP_DZ Then Dy := -1;
    End;
  End;
  { une case a l'appui, puis une tous les 3 tics apres 6 tics tenus }
  Dir := (Dx + 1) * 3 + (Dy + 1);
  If Dir = 4 Then
  Begin
    PadDir := 4; PadHold := 0;
  End
  Else If Dir <> PadDir Then
  Begin
    PadDir := Dir; PadHold := 0;
    MoveCursor(Dx, Dy);
  End
  Else
  Begin
    Inc(PadHold);
    If (PadHold >= 6) And ((PadHold - 6) Mod 3 = 0) Then MoveCursor(Dx, Dy);
  End;
  { boutons (a l'appui) }
  If (Nw And GB_A) <> 0 Then CursorAct
  Else If (Nw And GB_B) <> 0 Then CursorCancel
  Else If (Nw And GB_X) <> 0 Then Command(CM_UNDO)
  Else If (Nw And GB_Y) <> 0 Then Command(CM_VIEW3D)
  Else If (Nw And GB_VIEW) <> 0 Then Command(CM_DEMO)
  Else If (Nw And GB_MENU) <> 0 Then
  Begin
    If (NHist > 0) And (Over = 0) And (NetWas = 0) Then
    Begin
      PadAsk := 1; PadSave := Status;
      Status := 'Nouvelle partie ? A : oui, B : non.';
      Inval;
    End
    Else Command(CM_NEW);
  End;
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (InDlg > 0) Then Exit;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  If Cn <> PadConn Then
  Begin
    PadConn := Cn;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1]; PadDir := 4; CurOn := 1;
    End
    Else If PadAsk <> 0 Then
    Begin
      PadAsk := 0;
      Status := PadSave;
    End;
    Inval;
  End;
  If PadConn = 0 Then Exit;
  PadButtons(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ touche virtuelle (clavier) : True si elle est servie }
Function KeyVk(Vk : LongInt) : Boolean;
Begin
  KeyVk := True;
  Case Vk Of
    VK_LEFT : MoveCursor(-1, 0);
    VK_RIGHT : MoveCursor(1, 0);
    VK_UP : MoveCursor(0, 1);
    VK_DOWN : MoveCursor(0, -1);
    VK_NEWLINE, VK_ENTER, VK_SPACE : If Thinking = 0 Then CursorAct;
    VK_ESC : CursorCancel;
  Else
    KeyVk := False;
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        Ok3 := 0;
      End;
    WM_PAINT : PaintAll(H);
    WM_BUTTON1DOWN :
      Begin
        If Demo <> 0 Then DemoStop
        Else If View3D <> 0 Then ClickSquare(Click3D(S16(Mp1), S16(Mp1 Shr 16)))
        Else ClickSquare(SqAt(S16(Mp1), S16(Mp1 Shr 16)));
        MainProc := 1;
      End;
    WM_THINK :
      Begin
        Dummy := WinUpdateWindow(H);
        ComputerMove;
      End;
    WM_TIMER :
      If Lo16(Mp1) = 2 Then NetPoll
      Else If Lo16(Mp1) = 3 Then
      Begin
        PadPoll;
        DemoStep;
      End
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If (Lo16(Mp1) And KC_KEYUP) = 0 Then
      Begin
        If Demo <> 0 Then
        Begin
          { une touche arrete la demonstration }
          DemoStop;
          MainProc := 1;
        End
        Else If ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_F2) Then Command(CM_NEW)
        Else If ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_F1) Then Command(CM_RULES)
        Else If ((Lo16(Mp1) And KC_CTRL) <> 0) And ((Lo16(Mp2) = 26) Or (Lo16(Mp2) = Ord('z')) Or
                (Lo16(Mp2) = Ord('Z'))) Then Command(CM_UNDO)
        Else If ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And KeyVk(Hi16(Mp2)) Then MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : If LeaveOnline Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Mode /TEST : essais sans fenetre, resultats sur COM1                  }
{ ==================================================================== }

Var
  TOk, TBad : LongInt;

Procedure Check(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    Log('OK     ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('ECHEC  ' + S);
  End;
End;

{ coup de la case F a la case T dans la position (0 s'il n'est pas legal) }
Function FindMv(F, T : LongInt) : LongInt;
Var N, K, M : LongInt;
Begin
  Ply := 0;
  N := LegalMoves;
  M := 0;
  For K := 0 To N - 1 Do
    If (MvFrom(LegL[K]) = F) And (MvTo(LegL[K]) = T) Then
      If (M = 0) Or (MvPromo(LegL[K]) = QUEEN) Then M := LegL[K];
  FindMv := M;
End;

{ case par son nom ("e4") }
Function SqN(S : String) : LongInt;
Begin
  SqN := (Ord(S[2]) - 49) * 8 + Ord(S[1]) - 97;
End;

{ joue "e2e4" (deux joueurs) ; rend False si le coup n'est pas legal }
Function TPlay(S : String) : Boolean;
Var M : LongInt;
Begin
  M := FindMv(SqN(Copy(S, 1, 2)), SqN(Copy(S, 3, 2)));
  TPlay := M <> 0;
  If M <> 0 Then PlayMove(M);
End;

{ etat de la manette pendant un tic : bouton(s) presses puis relaches }
Procedure TPad(B : LongInt);
Begin
  PadButtons(B, -1, 0, 0);
  PadButtons(0, -1, 0, 0);
End;

Procedure RunTests;
Var K, S, Col, Rw, Px, Py, Bad, Fl, Dx, Dz, N, X, Y, Id, Games, Moves, MaxN, Snd0 : LongInt;
    Seen : Array[0..63] Of LongInt;
Begin
  TOk := 0; TBad := 0;
  Log('ECHECS /TEST : debut');
  CH := 422; CW := 632;
  Level := 1; CompSide := -1; TwoPlayers := 0; NetWas := 0; Demo := 0;
  { 1. sons fabriques }
  For K := 0 To 4 Do
    Check(SndLen[K] > SndRate Div 20, 'son ' + IStr(K) + ' fabrique : ' + IStr(SndLen[K]) + ' octets');
  { 2. projection et projection inverse de la vue 3D (les deux sens) }
  For Fl := 0 To 1 Do
  Begin
    If Fl = 0 Then CompSide := -1 Else CompSide := 1;
    Layout3D;
    Bad := 0;
    For S := 0 To 63 Do
    Begin
      SqColRow(S, Col, Rw);
      For K := 0 To 4 Do
      Begin
        Case K Of
          0 : Begin Dx := 0; Dz := 0; End;
          1 : Begin Dx := -40; Dz := -40; End;
          2 : Begin Dx := 40; Dz := -40; End;
          3 : Begin Dx := -40; Dz := 40; End;
        Else
          Begin Dx := 40; Dz := 40; End;
        End;
        Proj3D(Col * 100 - 350 + Dx, Rw * 100 + 50 + Dz, 0, Px, Py);
        If Floor3DSq(Px, Py) <> S Then Inc(Bad);
      End;
    End;
    If Fl = 0 Then Check(Bad = 0, 'vue 3D des blancs : 320 points du plateau, projection inverse exacte (' +
                         IStr(Bad) + ' erreurs)')
    Else Check(Bad = 0, 'vue 3D des noirs (tournee) : 320 points, projection inverse exacte (' +
               IStr(Bad) + ' erreurs)');
  End;
  CompSide := -1;
  Layout3D;
  Check((Yh3 + Hc3 * 100 * F3 Div (D3 * 100 + 800) > 0) And
        (Yh3 + (Hc3 * 100 + 30) * F3 Div (D3 * 100 - 35) < H3), 'vue 3D : le plateau tient dans l''image (' +
        IStr(W3) + ' x ' + IStr(H3) + ')');
  { 3. clic dans la vue 3D : chaque piece se choisit en cliquant dessus }
  NewGame;
  Render3D;
  For K := 0 To 63 Do Seen[K] := 0;
  For Y := 0 To H3 - 1 Do
    For X := 0 To W3 - 1 Do
    Begin
      Id := Ob3[(H3 - 1 - Y) * W3 + X];
      If Id > 0 Then
      Begin
        S := SqAt3(X, CH - 1 - Y);
        If (S >= 0) And (Bd[S] <> 0) Then Seen[S] := 1;
      End;
    End;
  N := 0;
  For K := 0 To 63 Do If Seen[K] <> 0 Then Inc(N);
  Check((N = 32) And (NOb = 32), 'vue 3D : les 32 pieces dessinees et designees par un clic (' + IStr(N) + ')');
  Bad := 0;
  For S := 24 To 39 Do
  Begin
    SqColRow(S, Col, Rw);
    Proj3D(Col * 100 - 350, Rw * 100 + 50, 0, Px, Py);
    If SqAt3(Px, CH - 1 - Py) <> S Then Inc(Bad);
  End;
  Check(Bad = 0, 'vue 3D : clic au centre des cases vides des rangees 4 et 5 (' + IStr(Bad) + ' erreurs)');
  Sel := SqN('e2');
  Render3D;
  SqColRow(SqN('e3'), Col, Rw);
  Proj3D(Col * 100 - 350, Rw * 100 + 50, 0, Px, Py);
  N := Ob3[(H3 - 1 - Py) * W3 + Px];
  Check(Click3D(Px, CH - 1 - Py) = SqN('e3'), 'vue 3D : e2 choisi, un clic au centre de e3 (cache par le pion, piece ' +
        IStr(N) + ') donne e3');
  Sel := -1;
  { 4. sons choisis pour chaque coup (deux joueurs) }
  TwoPlayers := 1;
  NewGame;
  Check(TPlay('e2e4') And (LastSnd = SND_MOVE), 'son : e2-e4, piece posee');
  Check(TPlay('d7d5') And (LastSnd = SND_MOVE), 'son : d7-d5, piece posee');
  Check(TPlay('e4d5') And (LastSnd = SND_CAPT), 'son : e4xd5, prise');
  NewGame;
  Check(TPlay('e2e4') And TPlay('f7f6') And TPlay('d1h5') And (LastSnd = SND_CHECK), 'son : Dd1-h5+, echec');
  NewGame;
  Check(TPlay('e2e4') And TPlay('e7e5') And TPlay('f1c4') And TPlay('b8c6') And TPlay('d1h5') And TPlay('g8f6') And
        TPlay('h5f7') And (LastSnd = SND_END) And (Over = 1), 'son : Dh5xf7#, mat et petit air de fin');
  NewGame;
  Sel := SqN('g1');
  ClickSquare(SqN('g4'));
  Check((LastSnd = SND_BAD) And (Sel = -1) And (NHist = 0), 'son : Cg1-g4 refuse (son doux, selection levee)');
  { 5. manette : curseur, A, B, X, Menu (contre l'ordinateur, niveau 1) }
  TwoPlayers := 0; CompSide := -1;
  NewGame;
  PadPrev := 0; PadDir := 4; PadAsk := 0; CurOn := 0;
  Check(Cur = SqN('e2'), 'manette : curseur au depart sur e2');
  TPad(GB_UP);
  Check((Cur = SqN('e3')) And (CurOn = 1), 'manette : croix haut, curseur en e3 (visible)');
  PadButtons(0, 0, 0, 0); PadButtons(0, -1, 0, 0);
  Check(Cur = SqN('e4'), 'manette : chapeau haut, curseur en e4');
  PadButtons(0, -1, 0, -30000); PadButtons(0, -1, 0, 0);
  PadButtons(0, -1, 0, -30000); PadButtons(0, -1, 0, 0);
  Check(Cur = SqN('e2'), 'manette : stick vers le bas deux fois, curseur en e2');
  TPad(GB_A);
  Check(Sel = SqN('e2'), 'manette : A choisit le pion e2');
  TPad(GB_B);
  Check(Sel = -1, 'manette : B annule la selection');
  TPad(GB_A); TPad(GB_UP); TPad(GB_UP); TPad(GB_A);
  Check((NHist = 1) And (Bd[SqN('e4')] = PAWN), 'manette : A, haut, haut, A joue e2-e4');
  Check(Thinking = 1, 'manette : l''ordinateur doit repondre');
  ComputerMove;
  Check(NHist = 2, 'manette : l''ordinateur a repondu (' + HText[1] + ')');
  TPad(GB_X);
  Check((NHist = 0) And (Bd[SqN('e2')] = PAWN), 'manette : X annule le coup et la reponse');
  Cur := SqN('a1');
  For K := 1 To 20 Do PadButtons(GB_RIGHT, -1, 0, 0);
  PadButtons(0, -1, 0, 0);
  Check(Cur = SqN('g1'), 'manette : droite tenue 20 tics (1 s), une case puis la repetition : g1 (' + SqName(Cur) + ')');
  For K := 1 To 40 Do PadButtons(0, -1, 30000, 0);
  PadButtons(0, -1, 0, 0);
  Check(Cur = SqN('h1'), 'manette : stick a droite tenu, le curseur s''arrete au bord (h1)');
  Cur := SqN('g1'); TPad(GB_A); Cur := SqN('f3'); TPad(GB_A);
  ComputerMove;
  TPad(GB_MENU);
  Check((PadAsk = 1) And (NHist = 2), 'manette : Menu pendant la partie demande "Nouvelle partie ?"');
  TPad(GB_B);
  Check((PadAsk = 0) And (NHist = 2), 'manette : B garde la partie');
  TPad(GB_MENU); TPad(GB_A);
  Check((PadAsk = 0) And (NHist = 0), 'manette : Menu puis A : nouvelle partie');
  TPad(GB_Y);
  Check(View3D = 1, 'manette : Y passe a la vue 3D');
  TPad(GB_Y);
  Check(View3D = 0, 'manette : Y revient a la vue 2D');
  { echiquier tourne (on joue les noirs) : haut = vers la rangee 1 }
  CompSide := 1;
  NewGame;
  ComputerMove;
  Check(Cur = SqN('e7'), 'manette : avec les noirs, curseur au depart sur e7');
  TPad(GB_UP); TPad(GB_LEFT);
  Check(Cur = SqN('f6'), 'manette : echiquier tourne, haut puis gauche : f6');
  CompSide := -1;
  { 6. clavier : fleches, Entree, Echap }
  NewGame;
  Check(KeyVk(VK_UP) And KeyVk(VK_UP) And (Cur = SqN('e4')), 'clavier : fleche haut deux fois, e4');
  Dummy := Ord(KeyVk(VK_DOWN)); Dummy := Ord(KeyVk(VK_DOWN)); Dummy := Ord(KeyVk(VK_LEFT));
  Check(KeyVk(VK_ENTER) And (Sel = SqN('d2')), 'clavier : bas, bas, gauche, Entree choisit d2');
  Check(KeyVk(VK_ESC) And (Sel = -1), 'clavier : Echap annule la selection');
  Dummy := Ord(KeyVk(VK_ENTER)); Dummy := Ord(KeyVk(VK_UP)); Dummy := Ord(KeyVk(VK_UP));
  Check(KeyVk(VK_SPACE) And (NHist = 1) And (Bd[SqN('d4')] = PAWN), 'clavier : Entree, haut, haut, Espace joue d2-d4');
  ComputerMove;
  { 7. demonstration : l'ordinateur contre lui-meme, a la minuterie }
  Level := 1;
  DemoStart;
  Check((Demo = 1) And (NHist = 0) And (Thinking = 0), 'demonstration : commencee (pas de WM_THINK)');
  For K := 1 To 19 Do DemoStep;
  Check(NHist = 0, 'demonstration : rien avant 20 tics (1 s)');
  DemoStep;
  Check(NHist = 1, 'demonstration : un coup apres 20 tics (' + HText[0] + ')');
  Games := 0; Moves := 1; MaxN := 0; Snd0 := NSndPlayed; Bad := 0;
  For K := 1 To 40000 Do
  Begin
    N := NHist;
    DemoStep;
    If NHist > N Then
    Begin
      Inc(Moves);
      If NHist <> N + 1 Then Inc(Bad);
    End;
    If NHist > MaxN Then MaxN := NHist;
    If (N > 0) And (NHist = 0) Then
    Begin
      Inc(Games);
      Log('       partie de demonstration ' + IStr(Games) + ' : ' + IStr(N) + ' demi-coups');
      If Games >= 3 Then Break;
    End;
  End;
  Check((Games >= 3) And (Bad = 0) And (MaxN <= DemoMaxPly), 'demonstration : ' + IStr(Games) +
        ' parties finies puis recommencees seules (' + IStr(Moves) + ' coups, ' + IStr(MaxN) + ' demi-coups au plus)');
  Check(NSndPlayed - Snd0 >= Moves - 1, 'demonstration : un son a chaque coup (' + IStr(NSndPlayed - Snd0) + ')');
  N := NHist;
  TPad(GB_A);
  Check(Demo = 0, 'demonstration : un bouton de la manette l''arrete');
  DemoStart;
  Command(CM_VIEW3D);
  Check((Demo = 1) And (View3D = 1), 'demonstration : Vue 3D ne l''arrete pas');
  Command(CM_VIEW3D);
  Command(CM_LEVEL2);
  Check(Demo = 0, 'demonstration : une autre commande du menu l''arrete');
  Log('ECHECS /TEST : ' + IStr(TOk + TBad) + ' essais, ' + IStr(TOk) + ' OK, ' + IStr(TBad) + ' ECHEC');
End;

Var
  Fl, H0, H1, H2, H3_, H4, Sw, Sh, M, K, Dis : LongInt;
  Arg : String;

BEGIN
  Level := 2; CompSide := -1; TwoPlayers := 0; Status := ''; Ply := 0;
  InDlg := 0; Online := 0; NetH := 0; NetMod := 0; NetWas := 0; NetRemote := 0; MyColor := 1;
  View3D := 0; SoundOn := 1; TestMode := 0; NoIni := 0; Demo := 0; DemoTick := 0; DemoWait := 0;
  Cur := 12; CurOn := 0; PadAsk := 0; LastSnd := -1; NSndPlayed := 0; Frame := 0; Client := 0;
  PadUse := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; PadDir := 4; PadHold := 0; GpMod := 0; PadOk := 0;
  CH := 422; CW := 632;
  For K := 1 To ParamCount Do
  Begin
    Arg := ParamStr(K);
    For M := 1 To Length(Arg) Do Arg[M] := UpCase(Arg[M]);
    If Arg = '/TEST' Then TestMode := 1;
    If Arg = '/NOINI' Then NoIni := 1;
  End;
  Dummy := DosGetDateTime(LongInt(@NameZ));
  RndSeed := ((NameZ[0] * 60 + NameZ[1]) * 60 + NameZ[2]) * 100 + NameZ[3] + 1;
  MakeSounds;
  Init3D;
  If TestMode <> 0 Then
  Begin
    RndSeed := 2026;
    RunTests;
    Halt(0);
  End;
  LoadIni;
  MdmInit;
  PadLoad;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('ECHECS'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ECHECS'), Z2('Echecs'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le coup' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H2 := MenuOpen;
  If Level = 1 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_LEVEL1, 'Niveau ~facile');
  If Level = 2 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_LEVEL2, 'Niveau ~moyen');
  If Level = 3 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_LEVEL3, 'Niveau ~difficile');
  MItem(MIS_SEPARATOR, 0, 0, '');
  If CompSide = 1 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_BLACK, 'Jouer avec les ~noirs');
  If TwoPlayers <> 0 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_TWO, '~Deux joueurs');
  MItem(MIS_SEPARATOR, 0, 0, '');
  If View3D <> 0 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_VIEW3D, '~Vue 3D');
  If SoundOn <> 0 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, K, CM_SOUND, '~Sons');
  MenuClose(H2, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  H4 := MenuOpen;
  If PadOk = 0 Then Dis := MIA_DISABLED Else Dis := 0;
  If PadUse <> 0 Then K := MIA_CHECKED Else K := 0;
  MItem(MIS_TEXT, Dis Or K, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For M := 0 To 3 Do
  Begin
    If PadIdx = M Then K := MIA_CHECKED Else K := 0;
    MItem(MIS_TEXT, Dis Or K, CM_PAD1 + M, 'Manette ~' + IStr(M + 1));
  End;
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H4, 8);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H3_ := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~Comment jouer' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos des Echecs');
  MenuClose(H3_, 2);
  MenuClose(H0, 4);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - 640) Div 2), MaxI(0, Sh - 470), MinI(Sw, 640),
                           MinI(Sh, 470), SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 3, 50);
  NewGame;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, Client, 3);
  SaveIni;
  If PadOk <> 0 Then Dummy := GpCall(FnClose, 0, 0, 0);
  Dummy := WinDestroyWindow(Frame);
END.
