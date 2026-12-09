{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: DOMINO - jeu de dominos contre l'ordinateur pour le
                Presentation Manager d'OS2-Zero (dossier Jeux du bureau),
                d'apres le prototype DOMINO.PAS du depot 7iles.
}

Program DOMINO;

{$R-,S-,I-}

{ Compilation : OS2PC DOMINO.PAS   (produit DOMINO.EXE)

  Porte du prototype DOMINO.PAS du depot 7iles (Turbo Pascal et BGI :
  28 dominos double-six, sept chacun, clic pour choisir un domino puis G
  ou D pour le poser a gauche ou a droite de la chaine, P pour passer, un
  point par manche gagnee) vers Presentation Manager : fenetre avec menus
  a l'OS/2, table verte entouree de bois, dominos blancs en relief (points
  noirs, ligne de separation et clou de laiton), chaine qui tourne aux
  bords de la table, main du joueur cliquable, main de l'ordinateur face
  cachee, panneau des pointages, barre d'etat, sons et GAMERS.DLL.

  Ce qui reprend le prototype : le jeu double-six de 28 dominos melange,
  sept dominos chacun, le reste en pioche, la chaine a deux bouts, la
  regle de pose (une moitie du domino egale au bout choisi, le domino
  retourne au besoin), le choix du bout (G et D), le passage (P) quand
  rien ne va, la fin de manche quand une main est vide ou que personne ne
  peut jouer, le compte des points restant en main pour departager une
  manche bloquee, l'ordinateur qui joue seul apres un temps de reflexion.

  Ce qui est corrige :
  - la pioche n'etait jamais utilisee (les 14 dominos restants etaient
    seulement retires du compte) : on pioche maintenant un domino a la
    fois tant qu'aucun ne va, et on ne passe que si la pioche est vide ;
  - la main ne pouvait pas depasser 7 dominos et la table 20 (alors
    qu'une chaine peut en compter 28) : tableaux de 28 partout ;
  - la chaine etait une rangee de dominos debout poses cote a cote, qui
    sortait de l'ecran (decalage de toute la chaine sans limite, dominos
    sous les textes) : elle est maintenant couchee, part du centre de la
    table et tourne aux bords (en serpent : la branche droite descend, la
    branche gauche monte), sans jamais sortir de la table ; les doubles
    sont poses en travers ;
  - le joueur commencait toujours : la premiere manche est ouverte par
    le plus gros double (a defaut, le domino le plus lourd), qui doit
    etre pose ; les suivantes par le gagnant de la manche precedente ;
  - une manche gagnee valait un point : le gagnant marque les points
    restant dans la main de l'adversaire, et la partie se joue en 50,
    100, 150 ou 200 points (menu Options) ;
  - le Delay(1000) de l'ordinateur bloquait tout le programme ;
  - l'ordinateur posait toujours le premier domino possible : il a deux
    niveaux (voir plus bas).

  Ce qui s'ajoute : animation de pose, bandeaux de fin de manche et de
  fin de partie, annulation (Ctrl+Z), aide (dominos jouables souleves),
  variante bloquee (sans pioche), jeu rapide, demonstration, sons,
  statistiques et trophees de GAMERS.DLL, essais automatiques (/TEST).

  Regles (jeu a la pioche, pour deux) : chacun recoit sept dominos, les
  quatorze autres forment la pioche, face cachee. On pose a tour de role
  un domino a l'un des deux bouts de la chaine : une de ses moities doit
  porter le meme nombre de points que ce bout. Qui ne peut pas jouer
  pioche un domino, puis un autre, jusqu'a pouvoir jouer ; si la pioche
  est vide, il passe. La manche finit quand un joueur a pose tous ses
  dominos (il fait "domino") ou quand plus personne ne peut jouer (la
  manche est bloquee : celui qui a le moins de points en main la gagne ;
  a egalite, personne ne marque). Le gagnant marque la somme des points
  restant dans la main de l'adversaire. Le premier qui atteint le nombre
  de points de la partie gagne. Variante bloquee : la pioche reste hors
  jeu (dominos dormants) et qui ne peut pas jouer passe aussitot.

  Souris : cliquer un domino de sa main. S'il ne va qu'a un bout, il y
  est pose ; s'il va aux deux, les deux places possibles s'affichent au
  bout de la chaine : cliquer celle voulue (bouton droit : annuler).
  Boutons du panneau : Piocher, Passer, Annuler.
  Clavier : fleches gauche et droite (choisir un domino, puis le bout),
  Entree ou Espace (poser), G et D (bout gauche ou droit), P (piocher ou
  passer), Ctrl+Z (annuler le dernier coup), Echap (annuler le choix du
  bout), N ou Entree (manche suivante), F2 (nouvelle partie), F1 (regles).

  Ordinateur : Facile pose un domino permis au hasard. Normal evalue
  chaque coup permis : se debarrasser des gros points (trois fois la
  valeur du domino), garder les doubles quand on a d'autres dominos de
  leur couleur (sinon les poser tant qu'ils vont), garder des dominos
  pour les deux nouveaux bouts (souplesse), bloquer : favoriser les bouts
  dont l'adversaire n'a plus (il a pioche ou passe devant ce nombre) ou
  dont il ne reste plus aucun domino invisible, et, la pioche vide,
  bloquer la manche quand il a moins de points en main que l'adversaire
  (les dominos invisibles sont alors exactement ceux de l'adversaire).
  L'ordinateur ne regarde jamais la main du joueur ni la pioche.

  Pointage pour GAMERS.DLL : dix fois vos points de partie, plus cinq
  fois l'avance sur l'ordinateur en cas de victoire (moitie au niveau
  Facile). Trophee a la victoire : or si l'ordinateur a au plus le tiers
  des points de la partie, argent s'il en a au plus les deux tiers,
  bronze sinon ; un rang de moins au niveau Facile ou si un coup a ete
  annule. GAMERS.DLL est chargee par DosLoadModule (le jeu s'en passe si
  elle manque) : GmGameStart au debut d'une partie, GmGameEnd a la fin
  (gagnee, perdue ou abandonnee), GmAward pour le trophee, GmBestScore
  pour le record affiche. Les parties de demonstration ne comptent pas.

  Parametres : /SEED:n (hasard reproductible) ; /AUTO (l'ordinateur joue
  les deux cotes, en demonstration, au niveau Normal) ; /NOSOUND ; /TEST
  (essais des regles sans fenetre, resultats sur le port serie COM1, puis
  fin du programme). Sans MDM.DLL, le jeu est muet.

  Fonctionnement interne : la position (mains, pioche, chaine, nombres
  dont chaque joueur est prive, passes, joueur au trait) tient dans un
  enregistrement TGame. La chaine est rangee du bout gauche au bout
  droit (CA[i] et CB[i] : moities gauche et droite, CB[i] = CA[i + 1]),
  avec l'indice Root du premier domino pose. Layout la dispose a chaque
  dessin : le premier domino au centre de la table, la branche droite
  vers la droite puis, au bord, un domino debout qui tourne vers le bas
  et repart vers la gauche (et ainsi de suite), la branche gauche en
  miroir vers le haut ; les doubles sont en travers, sauf dans un coin.
  La place d'un domino a venir (choix du bout, animation) est calculee
  en disposant une copie de la chaine ou il est deja pose. Le dessin se
  fait dans une image de 608 x 400 points (8 bits, palette en vraies
  couleurs) recopiee par GpiDrawBits, seulement la partie qui a change.
  Une minuterie de 40 ms fait avancer l'ordinateur et les animations ;
  rien n'avance pendant qu'un menu ou une boite de message est ouvert.
  L'annulation garde une copie de TGame au debut de chacun de vos tours
  de la manche ; Ctrl+Z revient au debut du tour precedent (votre coup
  et la reponse de l'ordinateur). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_BUTTON1DOWN = $0071; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_END = $13; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  { commandes }
  CM_NEW = 101; CM_NEXT = 102; CM_DRAW = 103; CM_PASS = 104; CM_UNDO = 105; CM_QUIT = 106;
  CM_T0 = 201;                                  { 201..204 : partie en 50, 100, 150, 200 points }
  CM_EASY = 211; CM_NORMAL = 212; CM_VDRAW = 221; CM_VBLOCK = 222;
  CM_HINTS = 231; CM_FAST = 232; CM_SOUND = 233; CM_DEMO = 234;
  CM_RULES = 301; CM_KEYS = 302; CM_ABOUT = 303;
  { image : BW x BH, recopiee en (OX, OY) de la zone client }
  BW = 608; BH = 400; OX = 8; OY = 8;
  CWant = 624; CHWant = 436;
  { dominos : 28 (double-six) ; joueurs }
  NT = 28; SH = 0; SC = 1;
  { tailles d'une moitie de domino : chaine, main du joueur, main de l'ordinateur }
  CC = 18; GAP = 2; HC = 24; KC = 16;
  { table : centre de la chaine, limites de la chaine, mains }
  TCX = 232; CY = 181; XMin = 16; XMax = 448; YMin = 56; YMax = 312;
  HY = 334; KY = 14; HandW = 432;
  { panneau }
  PX0 = 472; PX1 = 603; PTx = 480; PTx2 = 596;
  BtX = 480; BtW = 117; BtH = 24; BtY0 = 240; BtDy = 30;
  { bandeau }
  BnX1 = 52; BnX2 = 411; BnY1 = 108; BnY2 = 250;
  { etats }
  S_HUMAN = 0; S_THINK = 1; S_ANIM = 2; S_ROUND = 3; S_OVER = 4;
  UndoMax = 48;
  TargetVal : Array[0..3] Of LongInt = (50, 100, 150, 200);
  { couleurs de l'image }
  C_FELT = 1; C_SHADOW = 2; C_WOOD = 3; C_WOODL = 4; C_WOODD = 5; C_TILE = 6; C_WHITE = 7; C_EDGE = 8;
  C_BLACK = 9; C_LINE = 10; C_PIN = 11; C_BACK = 12; C_BACKL = 13; C_BACKD = 14; C_GRAY = 15; C_DKGRAY = 16;
  C_YEL = 17; C_RED = 18; C_NAVY = 19; C_BLUE = 20; C_MAT = 21; C_PIPG = 22; C_TEXT = 23; C_DIMT = 24;
  C_GREEN = 25; C_FELTL = 26;
  SndRate = 11025;
  GameName = 'Dominos';

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  { une position complete (copiee pour l'annulation) }
  TGame = Record
    HN : Array[0..1] Of LongInt;                  { dominos en main }
    Hand : Array[0..1, 0..27] Of LongInt;         { numeros des dominos en main }
    BN : LongInt;                                 { dominos dans la pioche }
    Bone : Array[0..27] Of LongInt;               { la pioche (on tire le dernier) }
    N, Root : LongInt;                            { chaine : longueur, premier domino pose }
    CA, CB, CI : Array[0..27] Of LongInt;         { moitie gauche, droite, numero du domino }
    Void : Array[0..1, 0..6] Of LongInt;          { nombres que le joueur n'a plus (vu de l'adversaire) }
    Passes, Turn, OpenId, NewT : LongInt;         { passes de suite ; au trait ; domino d'ouverture ; pioche }
  End;
  { disposition de la chaine : rectangle et moities dans l'ordre du dessin }
  TLay = Record
    X, Y, W, H, V1, V2, Vt : Array[0..28] Of LongInt;
  End;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Prv : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  TA, TB : Array[0..27] Of LongInt;               { valeurs du domino n (TA <= TB) }
  G, Tmp : TGame;
  Lay, TmpL : TLay;
  USt : Array[0..UndoMax - 1] Of TGame;
  UndoN, Undos : LongInt;
  { partie }
  State, StT, Level, Variant, NextVariant, Target, NextTarget, Hints, Fast, AutoAll, SoundOn, TestMode : LongInt;
  Seed, Tick, Modal, MenuUp, MenuStale, WasActive, Dirty, DemoT, GameTicks : LongInt;
  PtsH, PtsC, RoundNo, WinsH, WinsC, LeadNext, RoundWin, RoundPts, RoundKind, LastC, DrawnNow : LongInt;
  Sel, ChE, Cur, KeyMode : LongInt;               { domino choisi, bout choisi, curseur clavier }
  GhX, GhY, GhW, GhH, GhV1, GhV2, GhVt : Array[0..1] Of LongInt;
  { animation de pose }
  AnS, AnI, AnE, AnT, AnLen, AnX0, AnY0, AnX1, AnY1, AnVt, AnV1, AnV2 : LongInt;
  { GAMERS.DLL }
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, GmId, Reported, Best, LastScore : LongInt;
  Banner, Banner2, Banner3, Banner4, BnTitle, Msg, LastMsg : String;
  BannerC : LongInt;
  { bruitages }
  SndBuf : Array[0..29999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;
  { dessin des points d'une moitie }
  FX, FY, FC : LongInt;
  FRot : Boolean;
  FO : Array[0..2] Of LongInt;
  { branche en cours de disposition }
  LCy, LDx, LVy, LHx, LDbl : LongInt;
  { evaluation de l'ordinateur }
  UnS, Cnt : Array[0..6] Of LongInt;
  UnPips : LongInt;
  MvI, MvE : Array[0..63] Of LongInt;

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

{ ==================================================================== }
{ Utilitaires                                                           }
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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  If N <= 0 Then Rnd := 0 Else Rnd := (Seed Shr 8) Mod N;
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

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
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

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ appel d'une fonction d'une DLL par son adresse : quatre parametres
  sont toujours empiles (une fonction qui en prend moins ignore les
  derniers) et ESP est remis en place apres l'appel }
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
{ Regles : dominos, distribution, pose, fin de manche                   }
{ ==================================================================== }

{ les 28 dominos : 0-0, 0-1, ..., 6-6 }
Procedure MakeSet;
Var I, J, K : LongInt;
Begin
  K := 0;
  For I := 0 To 6 Do
    For J := I To 6 Do
    Begin
      TA[K] := I; TB[K] := J;
      Inc(K);
    End;
End;

Function IsDbl(Id : LongInt) : Boolean;
Begin
  IsDbl := TA[Id] = TB[Id];
End;

Function LeftEnd : LongInt;
Begin
  If G.N = 0 Then LeftEnd := -1 Else LeftEnd := G.CA[0];
End;

Function RightEnd : LongInt;
Begin
  If G.N = 0 Then RightEnd := -1 Else RightEnd := G.CB[G.N - 1];
End;

{ le domino Id va-t-il au bout E (0 gauche, 1 droite) ? Chaine vide : bout
  0 seulement, et le domino d'ouverture s'il est impose }
Function Fits(Id, E : LongInt) : Boolean;
Var V : LongInt;
Begin
  If G.N = 0 Then
  Begin
    Fits := (E = 0) And ((G.OpenId < 0) Or (G.OpenId = Id));
    Exit;
  End;
  If E = 0 Then V := G.CA[0] Else V := G.CB[G.N - 1];
  Fits := (TA[Id] = V) Or (TB[Id] = V);
End;

Function CanPlay(S : LongInt) : Boolean;
Var I : LongInt;
Begin
  CanPlay := False;
  For I := 0 To G.HN[S] - 1 Do
    If Fits(G.Hand[S, I], 0) Or Fits(G.Hand[S, I], 1) Then
    Begin
      CanPlay := True;
      Exit;
    End;
End;

Function HandPips(S : LongInt) : LongInt;
Var I, P : LongInt;
Begin
  P := 0;
  For I := 0 To G.HN[S] - 1 Do P := P + TA[G.Hand[S, I]] + TB[G.Hand[S, I]];
  HandPips := P;
End;

{ pose le domino Id au bout E de la chaine de K (retourne s'il le faut) }
Procedure Place(Var K : TGame; Id, E : LongInt);
Var I, A, B : LongInt;
Begin
  If K.N = 0 Then
  Begin
    K.CA[0] := TA[Id]; K.CB[0] := TB[Id]; K.CI[0] := Id;
    K.N := 1; K.Root := 0;
    Exit;
  End;
  If E = 0 Then
  Begin
    If TB[Id] = K.CA[0] Then Begin A := TA[Id]; B := TB[Id]; End
    Else Begin A := TB[Id]; B := TA[Id]; End;
    For I := K.N DownTo 1 Do
    Begin
      K.CA[I] := K.CA[I - 1]; K.CB[I] := K.CB[I - 1]; K.CI[I] := K.CI[I - 1];
    End;
    K.CA[0] := A; K.CB[0] := B; K.CI[0] := Id;
    Inc(K.N); Inc(K.Root);
  End
  Else
  Begin
    If TA[Id] = K.CB[K.N - 1] Then Begin A := TA[Id]; B := TB[Id]; End
    Else Begin A := TB[Id]; B := TA[Id]; End;
    K.CA[K.N] := A; K.CB[K.N] := B; K.CI[K.N] := Id;
    Inc(K.N);
  End;
End;

Procedure RemoveAt(S, I : LongInt);
Var K : LongInt;
Begin
  For K := I To G.HN[S] - 2 Do G.Hand[S, K] := G.Hand[S, K + 1];
  Dec(G.HN[S]);
End;

{ le joueur S pose son domino I au bout E }
Procedure PlayMove(S, I, E : LongInt);
Var Id : LongInt;
Begin
  Id := G.Hand[S, I];
  RemoveAt(S, I);
  Place(G, Id, E);
  G.Passes := 0; G.OpenId := -1;
  If Id = G.NewT Then G.NewT := -1;
End;

{ le joueur S, prive des nombres des deux bouts, pioche un domino }
Procedure DrawOne(S : LongInt);
Var V, Id : LongInt;
Begin
  If G.BN <= 0 Then Exit;
  For V := 0 To 6 Do G.Void[S, V] := 0;
  If G.N > 0 Then
  Begin
    G.Void[S, LeftEnd] := 1; G.Void[S, RightEnd] := 1;
  End;
  Dec(G.BN);
  Id := G.Bone[G.BN];
  G.Hand[S, G.HN[S]] := Id;
  Inc(G.HN[S]);
  If S = SH Then G.NewT := Id;
End;

{ le joueur S passe : il n'a aucun des nombres des deux bouts }
Procedure PassOne(S : LongInt);
Begin
  If G.N > 0 Then
  Begin
    G.Void[S, LeftEnd] := 1; G.Void[S, RightEnd] := 1;
  End;
  Inc(G.Passes);
End;

Procedure SortHand(S : LongInt);
Var I, J, T : LongInt;
Begin
  For I := 1 To G.HN[S] - 1 Do
  Begin
    T := G.Hand[S, I];
    J := I - 1;
    While (J >= 0) And (TA[G.Hand[S, J]] * 8 + TB[G.Hand[S, J]] > TA[T] * 8 + TB[T]) Do
    Begin
      G.Hand[S, J + 1] := G.Hand[S, J];
      Dec(J);
    End;
    G.Hand[S, J + 1] := T;
  End;
End;

{ ouverture : le plus gros double des deux mains, a defaut le domino le
  plus lourd ; rend le joueur, Id le domino }
Procedure FindOpener(Var S, Id : LongInt);
Var P, I, K, V, Bv : LongInt;
Begin
  Bv := -1; S := SH; Id := -1;
  For P := 0 To 1 Do
    For I := 0 To G.HN[P] - 1 Do
    Begin
      K := G.Hand[P, I];
      If IsDbl(K) Then V := 1000 + TA[K] Else V := (TA[K] + TB[K]) * 10 + TB[K];
      If V > Bv Then
      Begin
        Bv := V; S := P; Id := K;
      End;
    End;
End;

{ nouvelle donne : melange, sept dominos chacun, pioche ; Lead : joueur
  qui commence avec le domino de son choix (-1 : le plus gros double) }
Procedure Deal(Lead : LongInt);
Var I, J, T, S, Id : LongInt;
Begin
  FillChar(G, SizeOf(G), 0);
  For I := 0 To NT - 1 Do G.Bone[I] := I;
  For I := NT - 1 DownTo 1 Do
  Begin
    J := Rnd(I + 1);
    T := G.Bone[I]; G.Bone[I] := G.Bone[J]; G.Bone[J] := T;
  End;
  G.BN := NT;
  For I := 0 To 6 Do
    For S := 0 To 1 Do
    Begin
      Dec(G.BN);
      G.Hand[S, G.HN[S]] := G.Bone[G.BN];
      Inc(G.HN[S]);
    End;
  SortHand(SH);
  G.N := 0; G.Root := 0; G.Passes := 0; G.NewT := -1;
  If Lead >= 0 Then
  Begin
    G.Turn := Lead; G.OpenId := -1;
  End
  Else
  Begin
    FindOpener(S, Id);
    G.Turn := S; G.OpenId := Id;
  End;
End;

{ fin de manche : rend le gagnant (-1 : personne) et les points marques ;
  Kind 0 : domino (main vide), 1 : manche bloquee }
Procedure Score(Var W, Pts, Kind : LongInt);
Var Ph, Pc : LongInt;
Begin
  Ph := HandPips(SH); Pc := HandPips(SC);
  W := -1; Pts := 0; Kind := 1;
  If G.HN[SH] = 0 Then
  Begin
    W := SH; Pts := Pc; Kind := 0;
  End
  Else If G.HN[SC] = 0 Then
  Begin
    W := SC; Pts := Ph; Kind := 0;
  End
  Else If Ph < Pc Then
  Begin
    W := SH; Pts := Pc;
  End
  Else If Pc < Ph Then
  Begin
    W := SC; Pts := Ph;
  End;
End;

{ ==================================================================== }
{ Ordinateur                                                            }
{ ==================================================================== }

{ dominos invisibles pour S (ni dans sa main ni sur la table) : nombre
  de ceux qui portent chaque valeur (UnS) et leurs points (UnPips) }
Procedure Unseen(S : LongInt);
Var Kn : Array[0..27] Of LongInt; I, V : LongInt;
Begin
  For I := 0 To NT - 1 Do Kn[I] := 0;
  For I := 0 To G.HN[S] - 1 Do Kn[G.Hand[S, I]] := 1;
  For I := 0 To G.N - 1 Do Kn[G.CI[I]] := 1;
  For V := 0 To 6 Do UnS[V] := 0;
  UnPips := 0;
  For I := 0 To NT - 1 Do
    If Kn[I] = 0 Then
    Begin
      Inc(UnS[TA[I]]);
      If TB[I] <> TA[I] Then Inc(UnS[TB[I]]);
      UnPips := UnPips + TA[I] + TB[I];
    End;
End;

{ valeur d'un nouveau bout E pour S : dominos a soi pour le suivre,
  l'adversaire prive de ce nombre (ou aucun domino invisible) }
Function EndVal(S, E : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 4 * MinI(Cnt[E], 2);
  If (G.Void[1 - S, E] <> 0) Or (UnS[E] = 0) Then V := V + 10
  Else V := V + 7 - MinI(UnS[E], 7);
  EndVal := V;
End;

{ evaluation (niveau Normal) du domino I de S pose au bout E ; Unseen(S)
  doit avoir ete appele }
Function EvalMove(S, I, E : LongInt) : LongInt;
Var Id, A, B, NL, NR, K, J, V, MyP : LongInt;
Begin
  Id := G.Hand[S, I]; A := TA[Id]; B := TB[Id];
  If G.N = 0 Then
  Begin
    NL := A; NR := B;
  End
  Else If E = 0 Then
  Begin
    If B = G.CA[0] Then NL := A Else NL := B;
    NR := G.CB[G.N - 1];
  End
  Else
  Begin
    NL := G.CA[0];
    If A = G.CB[G.N - 1] Then NR := B Else NR := A;
  End;
  For K := 0 To 6 Do Cnt[K] := 0;
  MyP := 0;
  For K := 0 To G.HN[S] - 1 Do
    If K <> I Then
    Begin
      J := G.Hand[S, K];
      Inc(Cnt[TA[J]]);
      If TB[J] <> TA[J] Then Inc(Cnt[TB[J]]);
      MyP := MyP + TA[J] + TB[J];
    End;
  { se debarrasser des gros points }
  V := (A + B) * 3;
  If G.HN[S] = 1 Then V := V + 1000;
  { garder les doubles qui ont des compagnons ; poser les doubles isoles }
  If A = B Then
  Begin
    If Cnt[A] > 0 Then V := V - 6 Else V := V + 6;
  End;
  { souplesse et blocage aux deux nouveaux bouts }
  V := V + EndVal(S, NL) + EndVal(S, NR);
  { pioche vide : bloquer la manche si on a moins de points en main }
  If (G.BN = 0) And (Variant = 0) And (G.HN[S] > 1) And (Cnt[NL] = 0) And (Cnt[NR] = 0) And (UnS[NL] = 0) And
     (UnS[NR] = 0) Then
  Begin
    If MyP < UnPips Then V := V + 400
    Else If MyP > UnPips Then V := V - 400;
  End;
  EvalMove := V;
End;

{ coup de S au niveau Lvl (0 Facile, 1 Normal) : False s'il ne peut pas jouer }
Function ChooseMove(S, Lvl : LongInt; Var BI, BE : LongInt) : Boolean;
Var I, E, N, K, V, Bv : LongInt;
Begin
  N := 0;
  For I := 0 To G.HN[S] - 1 Do
    For E := 0 To 1 Do
      If Fits(G.Hand[S, I], E) And (N < 64) Then
      Begin
        MvI[N] := I; MvE[N] := E;
        Inc(N);
      End;
  ChooseMove := N > 0;
  If N = 0 Then Exit;
  If Lvl = 0 Then
  Begin
    K := Rnd(N);
    BI := MvI[K]; BE := MvE[K];
    Exit;
  End;
  Unseen(S);
  Bv := -100000000;
  For K := 0 To N - 1 Do
  Begin
    V := EvalMove(S, MvI[K], MvE[K]) * 4 + Rnd(4);
    If V > Bv Then
    Begin
      Bv := V; BI := MvI[K]; BE := MvE[K];
    End;
  End;
End;

{ ==================================================================== }
{ Disposition de la chaine sur la table                                 }
{ ==================================================================== }

{ place le domino I d'une branche (C0 : moitie qui touche la chaine, O :
  moitie libre) apres la tete LHx de la rangee LCy (sens LDx) ; au bord,
  domino debout qui tourne (LVy : sens vertical de la branche) }
Procedure LPlace(Var L : TLay; I, C0, O : LongInt);
Var Dbl, Wl, Nx, G2 : LongInt;
Begin
  If C0 = O Then Dbl := 1 Else Dbl := 0;
  If Dbl <> 0 Then Wl := CC Else Wl := 2 * CC;
  If LDx > 0 Then Nx := LHx + GAP Else Nx := LHx - GAP - Wl;
  If ((LDx > 0) And (Nx + Wl - 1 <= XMax)) Or ((LDx < 0) And (Nx >= XMin)) Then
  Begin
    L.X[I] := Nx; L.W[I] := Wl;
    If Dbl <> 0 Then
    Begin
      L.Vt[I] := 1; L.H[I] := 2 * CC; L.Y[I] := LCy - CC;
      L.V1[I] := C0; L.V2[I] := C0;
    End
    Else
    Begin
      L.Vt[I] := 0; L.H[I] := CC; L.Y[I] := LCy - CC Div 2;
      If LDx > 0 Then
      Begin
        L.V1[I] := C0; L.V2[I] := O;
      End
      Else
      Begin
        L.V1[I] := O; L.V2[I] := C0;
      End;
    End;
    If LDx > 0 Then LHx := Nx + Wl Else LHx := Nx;
    LDbl := Dbl;
  End
  Else
  Begin
    { coin : debout sous (ou sur) la fin de la rangee }
    L.Vt[I] := 1; L.W[I] := CC; L.H[I] := 2 * CC;
    If LDx > 0 Then L.X[I] := LHx - CC Else L.X[I] := LHx;
    If LDbl <> 0 Then G2 := CC Div 2 Else G2 := 0;
    If LVy > 0 Then
    Begin
      L.Y[I] := LCy + CC Div 2 + G2 + GAP;
      L.V1[I] := C0; L.V2[I] := O;
      LCy := L.Y[I] + CC + CC Div 2;
    End
    Else
    Begin
      L.Y[I] := LCy - CC Div 2 - G2 - GAP - 2 * CC;
      L.V1[I] := O; L.V2[I] := C0;
      LCy := L.Y[I] + CC Div 2;
    End;
    If LDx > 0 Then LHx := L.X[I] Else LHx := L.X[I] + CC;
    LDx := -LDx; LDbl := 0;
  End;
End;

Procedure Layout(Var K : TGame; Var L : TLay);
Var R, I : LongInt;
Begin
  If K.N = 0 Then Exit;
  R := K.Root;
  If K.CA[R] = K.CB[R] Then
  Begin
    L.Vt[R] := 1; L.W[R] := CC; L.H[R] := 2 * CC; L.X[R] := TCX - CC Div 2; L.Y[R] := CY - CC;
  End
  Else
  Begin
    L.Vt[R] := 0; L.W[R] := 2 * CC; L.H[R] := CC; L.X[R] := TCX - CC; L.Y[R] := CY - CC Div 2;
  End;
  L.V1[R] := K.CA[R]; L.V2[R] := K.CB[R];
  { branche droite : vers la droite, puis vers le bas }
  LCy := CY; LDx := 1; LVy := 1; LHx := L.X[R] + L.W[R];
  If K.CA[R] = K.CB[R] Then LDbl := 1 Else LDbl := 0;
  For I := R + 1 To K.N - 1 Do LPlace(L, I, K.CA[I], K.CB[I]);
  { branche gauche : vers la gauche, puis vers le haut }
  LCy := CY; LDx := -1; LVy := -1; LHx := L.X[R];
  If K.CA[R] = K.CB[R] Then LDbl := 1 Else LDbl := 0;
  For I := R - 1 DownTo 0 Do LPlace(L, I, K.CB[I], K.CA[I]);
End;

{ place qu'aurait le domino Id pose au bout E : Tmp, TmpL ; rend l'indice }
Function PlaceOf(Id, E : LongInt) : LongInt;
Begin
  Move(G, Tmp, SizeOf(TGame));
  Place(Tmp, Id, E);
  Layout(Tmp, TmpL);
  If (E = 0) Or (Tmp.N = 1) Then PlaceOf := 0 Else PlaceOf := Tmp.N - 1;
End;

{ verification d'une disposition : dans la zone de la chaine, sans chevauchement }
Function LayoutOk(Var K : TGame; Var L : TLay) : Boolean;
Var I, J : LongInt;
Begin
  LayoutOk := False;
  For I := 0 To K.N - 1 Do
  Begin
    If (L.X[I] < XMin) Or (L.X[I] + L.W[I] - 1 > XMax) Or (L.Y[I] < YMin) Or (L.Y[I] + L.H[I] - 1 > YMax) Then Exit;
    For J := I + 1 To K.N - 1 Do
      If (L.X[I] < L.X[J] + L.W[J]) And (L.X[J] < L.X[I] + L.W[I]) And (L.Y[I] < L.Y[J] + L.H[J]) And
         (L.Y[J] < L.Y[I] + L.H[I]) Then Exit;
    { moities dans l'ordre de la chaine }
    If (L.V1[I] <> K.CA[I]) And (L.V1[I] <> K.CB[I]) Then Exit;
  End;
  LayoutOk := True;
End;

{ ==================================================================== }
{ Image en memoire (8 bits, palette en vraies couleurs)                 }
{ ==================================================================== }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Procedure InitPal;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  SetPal(C_FELT, $1E6E3C); SetPal(C_SHADOW, $0C3418); SetPal(C_WOOD, $7A4A20); SetPal(C_WOODL, $B07C40);
  SetPal(C_WOODD, $4A2A10); SetPal(C_TILE, $F8F4EA); SetPal(C_WHITE, $FFFFFF); SetPal(C_EDGE, $B4AE9C);
  SetPal(C_BLACK, $000000); SetPal(C_LINE, $6C6C6C); SetPal(C_PIN, $C89A3C); SetPal(C_BACK, $1C3C9C);
  SetPal(C_BACKL, $7090E8); SetPal(C_BACKD, $0C1C5C); SetPal(C_GRAY, $CCCCCC); SetPal(C_DKGRAY, $808080);
  SetPal(C_YEL, $FFE040); SetPal(C_RED, $C82020); SetPal(C_NAVY, $000080); SetPal(C_BLUE, $2050D0);
  SetPal(C_MAT, $16582E); SetPal(C_PIPG, $8C8C8C); SetPal(C_TEXT, $FFFFFF); SetPal(C_DIMT, $A8D8B4);
  SetPal(C_GREEN, $20A040); SetPal(C_FELTL, $2E8A50);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    For X := X1 To X2 Do Fb[B + X] := C;
  End;
End;

Procedure Frame2(X1, Y1, X2, Y2, C : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, C); Rect(X1, Y2, X2, Y2, C);
  Rect(X1, Y1, X1, Y2, C); Rect(X2, Y1, X2, Y2, C);
End;

{ cadre en pointilles }
Procedure Dashed(X1, Y1, X2, Y2, C : LongInt);
Var K : LongInt;
Begin
  For K := X1 To X2 Do
    If ((K - X1) Div 3) Mod 2 = 0 Then
    Begin
      Pix(K, Y1, C); Pix(K, Y2, C);
    End;
  For K := Y1 To Y2 Do
    If ((K - Y1) Div 3) Mod 2 = 0 Then
    Begin
      Pix(X1, K, C); Pix(X2, K, C);
    End;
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
Var Y, D, W : LongInt;
Begin
  For Y := Y1 To Y2 Do
  Begin
    D := 0;
    If Y < Y1 + R Then D := Y1 + R - Y;
    If Y > Y2 - R Then D := Y - (Y2 - R);
    If D > 0 Then W := R - ISqrt(R * R - D * D) Else W := 0;
    Rect(X1 + W, Y, X2 - W, Y, C);
  End;
End;

Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      For K := 0 To 7 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
          Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1, Y + R * Sc + Sc - 1, C);
        End;
    End;
End;

Procedure FbCenter(Cx, Y : LongInt; S : String; C, Sc : LongInt);
Begin
  FbText(Cx - Length(S) * 4 * Sc, Y, S, C, Sc);
End;

Procedure FbRight(X2, Y : LongInt; S : String; C : LongInt);
Begin
  FbText(X2 - Length(S) * 8 + 1, Y, S, C, 1);
End;

{ points d'une moitie : grille 3 x 3 (colonne I, rangee J ; Rot : moitie couchee) }
Procedure FP(I, J : LongInt);
Var T, Cx, Cy : LongInt;
Begin
  If FRot Then
  Begin
    T := I; I := J; J := T;
  End;
  Cx := FX + FO[I]; Cy := FY + FO[J];
  If FC >= 22 Then Disc(Cx, Cy, 2, C_BLACK)
  Else
  Begin
    Rect(Cx - 1, Cy - 1, Cx + 1, Cy + 1, C_BLACK);
    Pix(Cx - 1, Cy - 1, C_PIPG); Pix(Cx + 1, Cy - 1, C_PIPG);
    Pix(Cx - 1, Cy + 1, C_PIPG); Pix(Cx + 1, Cy + 1, C_PIPG);
  End;
End;

Procedure Face(X, Y, C, V : LongInt; Rot : Boolean);
Begin
  FX := X; FY := Y; FC := C; FRot := Rot;
  FO[0] := C Div 4; FO[1] := (C - 1) Div 2; FO[2] := C - 1 - FO[0];
  Case V Of
    1 : FP(1, 1);
    2 : Begin FP(0, 0); FP(2, 2); End;
    3 : Begin FP(0, 0); FP(1, 1); FP(2, 2); End;
    4 : Begin FP(0, 0); FP(2, 0); FP(0, 2); FP(2, 2); End;
    5 : Begin FP(0, 0); FP(2, 0); FP(0, 2); FP(2, 2); FP(1, 1); End;
    6 : Begin FP(0, 0); FP(0, 1); FP(0, 2); FP(2, 0); FP(2, 1); FP(2, 2); End;
  End;
End;

{ un domino en (X, Y), moitie C ; Vt : debout (V1 en haut) sinon couche
  (V1 a gauche). Fl : 1 ombre, 2 cadre jaune, 4 face cachee, 8 en vol
  (ombre lointaine), 16 cadre rouge (dernier coup de l'ordinateur) }
Procedure Tile(X, Y, Vt, V1, V2, C, Fl : LongInt);
Var W, H, Cx, Cy : LongInt;
Begin
  If Vt <> 0 Then
  Begin
    W := C; H := 2 * C;
  End
  Else
  Begin
    W := 2 * C; H := C;
  End;
  If (Fl And 8) <> 0 Then RRect(X + 5, Y + 6, X + W + 4, Y + H + 5, 2, C_SHADOW)
  Else If (Fl And 1) <> 0 Then RRect(X + 2, Y + 2, X + W + 1, Y + H + 1, 2, C_SHADOW);
  If (Fl And 2) <> 0 Then RRect(X - 3, Y - 3, X + W + 2, Y + H + 2, 3, C_YEL)
  Else If (Fl And 16) <> 0 Then RRect(X - 2, Y - 2, X + W + 1, Y + H + 1, 3, C_RED);
  RRect(X, Y, X + W - 1, Y + H - 1, 2, C_BLACK);
  If (Fl And 4) <> 0 Then
  Begin
    { dos : bleu, filet clair et motif }
    RRect(X + 1, Y + 1, X + W - 2, Y + H - 2, 1, C_BACKD);
    Rect(X + 1, Y + 1, X + W - 3, Y + H - 3, C_BACKL);
    Rect(X + 2, Y + 2, X + W - 3, Y + H - 3, C_BACK);
    Frame2(X + 4, Y + 4, X + W - 5, Y + H - 5, C_BACKD);
    Cx := X + W Div 2; Cy := Y + H Div 2;
    Disc(Cx, Cy, 3, C_BACKL);
    Disc(Cx, Cy, 1, C_BACKD);
    Exit;
  End;
  { corps blanc en relief : arete grise en bas a droite, reflet en haut a gauche }
  RRect(X + 1, Y + 1, X + W - 2, Y + H - 2, 1, C_EDGE);
  Rect(X + 1, Y + 1, X + W - 3, Y + H - 3, C_TILE);
  Rect(X + 2, Y + 1, X + W - 4, Y + 1, C_WHITE);
  Rect(X + 1, Y + 2, X + 1, Y + H - 4, C_WHITE);
  { ligne de separation (rainure) et clou }
  If Vt <> 0 Then
  Begin
    Rect(X + 3, Y + C - 1, X + W - 4, Y + C - 1, C_LINE);
    Rect(X + 3, Y + C, X + W - 4, Y + C, C_WHITE);
    If C >= 18 Then Rect(X + W Div 2 - 1, Y + C - 1, X + W Div 2, Y + C, C_PIN);
    Face(X, Y, C, V1, False);
    Face(X, Y + C, C, V2, False);
  End
  Else
  Begin
    Rect(X + C - 1, Y + 3, X + C - 1, Y + H - 4, C_LINE);
    Rect(X + C, Y + 3, X + C, Y + H - 4, C_WHITE);
    If C >= 18 Then Rect(X + C - 1, Y + H Div 2 - 1, X + C, Y + H Div 2, C_PIN);
    Face(X, Y, C, V1, True);
    Face(X + C, Y, C, V2, True);
  End;
End;

{ ==================================================================== }
{ Scene                                                                 }
{ ==================================================================== }

{ position des dominos d'une main de N dominos (largeur T) }
Function HandX(I, N, T, Sp0 : LongInt) : LongInt;
Var Sp, W : LongInt;
Begin
  Sp := Sp0;
  If (N > 1) And ((N - 1) * Sp + T > HandW) Then Sp := (HandW - T) Div (N - 1);
  If N > 0 Then W := (N - 1) * Sp + T Else W := 0;
  HandX := TCX - W Div 2 + I * Sp;
End;

Function PX(I : LongInt) : LongInt;
Begin
  PX := HandX(I, G.HN[SH], HC, 30);
End;

Function KX(I : LongInt) : LongInt;
Begin
  KX := HandX(I, G.HN[SC], KC, 20);
End;

Function Playable(Id : LongInt) : Boolean;
Begin
  Playable := Fits(Id, 0) Or Fits(Id, 1);
End;

Function Human : Boolean;
Begin
  Human := (State = S_HUMAN) And (AutoAll = 0);
End;

Procedure DrawTable;
Begin
  Rect(0, 0, 463, BH - 1, C_WOOD);
  Rect(0, 0, 463, 0, C_WOODL); Rect(0, 0, 0, BH - 1, C_WOODL);
  Rect(0, BH - 1, 463, BH - 1, C_WOODD); Rect(463, 0, 463, BH - 1, C_WOODD);
  Rect(1, 1, 462, 1, C_WOODL); Rect(1, 1, 1, BH - 2, C_WOODL);
  Rect(6, 6, 457, BH - 7, C_FELT);
  Rect(6, 6, 457, 6, C_WOODD); Rect(6, 6, 6, BH - 7, C_WOODD);
  Rect(6, BH - 7, 457, BH - 7, C_WOODL); Rect(457, 6, 457, BH - 7, C_WOODL);
  { tapis des deux mains }
  RRect(12, 9, 451, 51, 6, C_MAT);
  RRect(12, 318, 451, 391, 6, C_MAT);
  { rappel discret des bouts sur le feutre }
  If G.N = 0 Then FbCenter(TCX, CY - 8, 'Table vide', C_DIMT, 1);
End;

Procedure DrawChain;
Var I, Fl : LongInt;
Begin
  If G.N = 0 Then Exit;
  Layout(G, Lay);
  For I := 0 To G.N - 1 Do
  Begin
    Fl := 1;
    If (G.CI[I] = LastC) And (State = S_HUMAN) Then Fl := Fl Or 16;
    Tile(Lay.X[I], Lay.Y[I], Lay.Vt[I], Lay.V1[I], Lay.V2[I], CC, Fl);
  End;
End;

{ choix du bout : places possibles du domino choisi }
Procedure DrawGhosts;
Var E : LongInt;
Begin
  If (Sel < 0) Or Not Human Then Exit;
  For E := 0 To 1 Do
    If E = ChE Then
      Tile(GhX[E], GhY[E], GhVt[E], GhV1[E], GhV2[E], CC, 2)
    Else
    Begin
      Dashed(GhX[E] - 2, GhY[E] - 2, GhX[E] + GhW[E] + 1, GhY[E] + GhH[E] + 1, C_YEL);
      Dashed(GhX[E] - 1, GhY[E] - 1, GhX[E] + GhW[E], GhY[E] + GhH[E], C_YEL);
    End;
End;

Procedure DrawHands;
Var I, Id, X, Y, Fl, Reveal : LongInt;
Begin
  If (State = S_ROUND) Or (State = S_OVER) Then Reveal := 1 Else Reveal := 0;
  { ordinateur : face cachee (montree en fin de manche) }
  For I := 0 To G.HN[SC] - 1 Do
    If Not ((State = S_ANIM) And (AnS = SC) And (AnI = I)) Then
    Begin
      Id := G.Hand[SC, I];
      If (Reveal <> 0) Or (AutoAll <> 0) Then Tile(KX(I), KY, 1, TA[Id], TB[Id], KC, 1)
      Else Tile(KX(I), KY, 1, 0, 0, KC, 5);
    End;
  { vous }
  For I := 0 To G.HN[SH] - 1 Do
    If Not ((State = S_ANIM) And (AnS = SH) And (AnI = I)) Then
    Begin
      Id := G.Hand[SH, I];
      X := PX(I); Y := HY; Fl := 1;
      If Human And (Hints <> 0) And Playable(Id) Then Y := Y - 6;
      If Human And (I = Sel) Then
      Begin
        Y := HY - 12; Fl := Fl Or 2;
      End
      Else If Human And (KeyMode <> 0) And (I = Cur) And (Sel < 0) Then Fl := Fl Or 2;
      Tile(X, Y, 1, TA[Id], TB[Id], HC, Fl);
      { domino qu'on vient de piocher }
      If (Id = G.NewT) And (State <> S_ROUND) And (State <> S_OVER) Then
        Rect(X + 4, HY + 2 * HC + 4, X + HC - 5, HY + 2 * HC + 6, C_YEL);
    End;
End;

Procedure DrawMoving;
Var X, Y, F, D : LongInt;
Begin
  If State <> S_ANIM Then Exit;
  F := AnT * (2 * AnLen - AnT); D := AnLen * AnLen;
  X := AnX0 + (AnX1 - AnX0) * F Div D;
  Y := AnY0 + (AnY1 - AnY0) * F Div D;
  Tile(X, Y, AnVt, AnV1, AnV2, CC, 8);
End;

{ cadre grave avec titre (boite de groupe d'OS/2) }
Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  Frame2(X1 + 1, Y1 + 8, X2 + 1, Y2 + 1, C_WHITE);
  Frame2(X1, Y1 + 7, X2, Y2, C_DKGRAY);
  Rect(X1 + 5, Y1, X1 + 10 + Length(T) * 8, Y1 + 15, C_GRAY);
  FbText(X1 + 8, Y1, T, C_NAVY, 1);
End;

{ barre de progression vers le nombre de points de la partie }
Procedure Gauge(Y, V, C : LongInt);
Var W : LongInt;
Begin
  Rect(PTx, Y, PTx2, Y + 7, C_DKGRAY);
  Rect(PTx + 1, Y + 1, PTx2, Y + 7, C_WHITE);
  Rect(PTx + 1, Y + 1, PTx2 - 1, Y + 6, C_GRAY);
  If Target > 0 Then W := (PTx2 - PTx - 2) * MinI(V, Target) Div Target Else W := 0;
  If W > 0 Then Rect(PTx + 1, Y + 1, PTx + W, Y + 6, C);
End;

Procedure Button(Y : LongInt; S : String; On : Boolean);
Var C : LongInt;
Begin
  Rect(BtX, Y, BtX + BtW - 1, Y + BtH - 1, C_GRAY);
  Rect(BtX, Y, BtX + BtW - 1, Y, C_WHITE); Rect(BtX, Y, BtX, Y + BtH - 1, C_WHITE);
  Rect(BtX, Y + BtH - 1, BtX + BtW - 1, Y + BtH - 1, C_BLACK); Rect(BtX + BtW - 1, Y, BtX + BtW - 1, Y + BtH - 1, C_BLACK);
  Rect(BtX + 1, Y + BtH - 2, BtX + BtW - 2, Y + BtH - 2, C_DKGRAY);
  Rect(BtX + BtW - 2, Y + 1, BtX + BtW - 2, Y + BtH - 2, C_DKGRAY);
  If On Then C := C_BLACK Else C := C_DKGRAY;
  FbCenter(BtX + BtW Div 2, Y + 4, S, C, 1);
End;

Function CanDraw : Boolean;
Begin
  CanDraw := Human And (Variant = 0) And (G.BN > 0) And Not CanPlay(SH);
End;

Function CanPass : Boolean;
Begin
  CanPass := Human And ((Variant <> 0) Or (G.BN = 0)) And Not CanPlay(SH);
End;

Function CanUndo : Boolean;
Begin
  CanUndo := Human And (UndoN >= 2);
End;

Procedure Line2(Y : LongInt; L, R : String; Hi : Boolean);
Begin
  If Hi Then
  Begin
    Rect(PTx - 3, Y - 1, PTx2 + 2, Y + 15, C_NAVY);
    FbText(PTx, Y, L, C_WHITE, 1);
    FbRight(PTx2, Y, R, C_WHITE);
  End
  Else
  Begin
    FbText(PTx, Y, L, C_BLACK, 1);
    FbRight(PTx2, Y, R, C_BLACK);
  End;
End;

Procedure DrawPanel;
Var S : String; Tn : LongInt;
Begin
  Rect(464, 0, BW - 1, BH - 1, C_GRAY);
  Group(PX0, 2, PX1, 110, 'Pointages');
  Line2(20, 'Vous', IStr(PtsH), False);
  Gauge(38, PtsH, C_BLUE);
  Line2(50, 'Ordinateur', IStr(PtsC), False);
  Gauge(68, PtsC, C_RED);
  FbText(PTx, 84, 'Partie en ' + IStr(Target), C_BLACK, 1);
  Group(PX0, 116, PX1, 232, 'Manche ' + IStr(RoundNo));
  If Variant = 0 Then
  Begin
    If G.BN > 0 Then S := IStr(G.BN) Else S := 'vide';
    Line2(134, 'Pioche', S, False);
  End
  Else Line2(134, 'Dormants', IStr(G.BN), False);
  If G.N > 0 Then S := IStr(LeftEnd) + ' et ' + IStr(RightEnd) Else S := '-';
  Line2(152, 'Bouts', S, False);
  If (State = S_ROUND) Or (State = S_OVER) Then Tn := -1 Else Tn := G.Turn;
  Line2(176, 'Vous', IStr(G.HN[SH]), Tn = SH);
  Line2(194, 'Ordinateur', IStr(G.HN[SC]), Tn = SC);
  FbText(PTx, 212, 'dominos en main', C_DKGRAY, 1);
  Button(BtY0, 'Piocher (P)', CanDraw);
  Button(BtY0 + BtDy, 'Passer (P)', CanPass);
  Button(BtY0 + 2 * BtDy, 'Annuler (^Z)', CanUndo);
  Group(PX0, 330, PX1, 397, 'Partie');
  If Level = 0 Then S := 'Facile' Else S := 'Normal';
  Line2(346, 'Niveau', S, False);
  Line2(362, 'Manches', IStr(WinsH) + ' - ' + IStr(WinsC), False);
  Line2(378, 'Record', IStr(Best), False);
End;

{ bandeau de fin de manche ou de partie (boite a l'OS/2) }
Procedure DrawBanner;
Begin
  If (State <> S_ROUND) And (State <> S_OVER) Then Exit;
  Rect(BnX1 + 4, BnY1 + 4, BnX2 + 4, BnY2 + 4, C_SHADOW);
  Rect(BnX1, BnY1, BnX2, BnY2, C_GRAY);
  Frame2(BnX1, BnY1, BnX2, BnY2, C_BLACK);
  Rect(BnX1 + 1, BnY1 + 1, BnX2 - 1, BnY1 + 1, C_WHITE); Rect(BnX1 + 1, BnY1 + 1, BnX1 + 1, BnY2 - 1, C_WHITE);
  Rect(BnX1 + 1, BnY2 - 1, BnX2 - 1, BnY2 - 1, C_DKGRAY); Rect(BnX2 - 1, BnY1 + 1, BnX2 - 1, BnY2 - 1, C_DKGRAY);
  Rect(BnX1 + 3, BnY1 + 3, BnX2 - 3, BnY1 + 20, C_NAVY);
  FbCenter((BnX1 + BnX2) Div 2, BnY1 + 4, BnTitle, C_WHITE, 1);
  FbCenter((BnX1 + BnX2) Div 2 + 1, BnY1 + 30, Banner, C_DKGRAY, 2);
  FbCenter((BnX1 + BnX2) Div 2, BnY1 + 29, Banner, BannerC, 2);
  FbCenter((BnX1 + BnX2) Div 2, BnY1 + 68, Banner2, C_BLACK, 1);
  FbCenter((BnX1 + BnX2) Div 2, BnY1 + 86, Banner3, C_BLACK, 1);
  Rect(BnX1 + 10, BnY1 + 108, BnX2 - 10, BnY1 + 108, C_DKGRAY);
  Rect(BnX1 + 10, BnY1 + 109, BnX2 - 10, BnY1 + 109, C_WHITE);
  FbCenter((BnX1 + BnX2) Div 2, BnY1 + 116, Banner4, C_NAVY, 1);
End;

Procedure RenderScene;
Begin
  DrawTable;
  DrawChain;
  DrawGhosts;
  DrawHands;
  DrawMoving;
  DrawPanel;
  DrawBanner;
End;

{ ==================================================================== }
{ Bruitages (MDM.DLL)                                                   }
{ ==================================================================== }

Procedure MdmInit;
Var H : LongInt;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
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

Procedure MakeTone(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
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
End;

Procedure MakeNoise(N, Ms, Vol, Hold : LongInt);
Var K, Len, V, Env, R, H : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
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
    If K < 20 Then Env := K * 255 Div 20 Else Env := 255 * (Len - K) Div (Len - 20 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Function SndNow : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  SndNow := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := SndNow;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

Const
  SN_CLACK = 0; SN_DRAW = 1; SN_PASS = 2; SN_SEL = 3; SN_BAD = 4; SN_RWIN = 5; SN_RLOSE = 6; SN_WIN = 7;
  SN_LOSE = 8; SN_START = 9;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 1; MakeNoise(SN_CLACK, 45, 70, 1);           { domino pose sur la table }
  SndPrio := 1; MakeNoise(SN_DRAW, 140, 30, 3);           { domino tire de la pioche }
  SndPrio := 1; MakeTone(SN_PASS, 320, 220, 220, 35);     { on passe }
  SndPrio := 0; MakeTone(SN_SEL, 1400, 1400, 25, 25);     { choix d'un domino }
  SndPrio := 1; MakeTone(SN_BAD, 180, 160, 160, 35);      { coup impossible }
  SndPrio := 2; MakeTone(SN_RWIN, 520, 1200, 420, 40);    { manche gagnee }
  SndPrio := 2; MakeTone(SN_RLOSE, 600, 300, 420, 35);    { manche perdue }
  SndPrio := 3; MakeTone(SN_WIN, 400, 1800, 1000, 45);    { partie gagnee }
  SndPrio := 3; MakeTone(SN_LOSE, 500, 150, 900, 40);     { partie perdue }
  SndPrio := 1; MakeTone(SN_START, 800, 1100, 120, 30);   { nouvelle donne }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Fenetre : recopie de l'image, barre d'etat                            }
{ ==================================================================== }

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

Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := OX + X1; P[1] := CH - OY - 1 - Y2; P[2] := OX + X2 + 1; P[3] := CH - OY - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ compare Fb a Prv (par mots de 4 octets) et recopie le rectangle qui englobe les changements }
Procedure BlitChanged(H : LongInt);
Var R, K, A, B, NW, X1, X2, R1, R2, F, L : LongInt; P, Q : PLong;
Begin
  NW := BW Div 4;
  X1 := NW; X2 := -1; R1 := -1; R2 := -1;
  A := LongInt(@Fb); B := LongInt(@Prv);
  For R := 0 To BH - 1 Do
  Begin
    F := -1; L := -1;
    For K := 0 To NW - 1 Do
    Begin
      P := Pointer(A + K * 4); Q := Pointer(B + K * 4);
      If P^ <> Q^ Then
      Begin
        If F < 0 Then F := K;
        L := K;
        Q^ := P^;
      End;
    End;
    If F >= 0 Then
    Begin
      If R1 < 0 Then R1 := R;
      R2 := R;
      If F < X1 Then X1 := F;
      If L > X2 Then X2 := L;
    End;
    A := A + BW; B := B + BW;
  End;
  If R1 < 0 Then Exit;
  BlitRect(H, X1 * 4, BH - 1 - R2, X2 * 4 + 3, BH - 1 - R1);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Copy(Msg, 1, (CW - 16) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(OX - 2, OY - 2, OX + BW + 1, OY + BH + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(OX - 1, OY - 1, OX + BW, OY + BH, CLR_BLACK, CLR_PALEGRAY);
  RenderScene;
  Move(Fb, Prv, SizeOf(Fb));
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  DrawStatus;
  LastMsg := Msg; Dirty := 0;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure Frame1;
Begin
  If (Client = 0) Or (TestMode <> 0) Then Exit;
  If (Dirty = 0) And (Msg = LastMsg) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If Dirty <> 0 Then
  Begin
    RenderScene;
    BlitChanged(Hps);
    Dirty := 0;
  End;
  If Msg <> LastMsg Then
  Begin
    LastMsg := Msg;
    DrawStatus;
  End;
  Dummy := WinReleasePS(Hps);
End;

Procedure Touch;
Begin
  Dirty := 1;
End;

{ ==================================================================== }
{ GAMERS.DLL : statistiques du joueur                                   }
{ ==================================================================== }

Procedure GmLoad;
Begin
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; GmId := -1;
  If DosLoadModule(LongInt(@FailBuf), 64, Z('GAMERS'), LongInt(@GmMod)) <> 0 Then
  Begin
    GmMod := 0;
    Exit;
  End;
  FnGmStart := ProcOf(GmMod, 'GmGameStart'); FnGmEnd := ProcOf(GmMod, 'GmGameEnd');
  FnGmAward := ProcOf(GmMod, 'GmAward'); FnGmBest := ProcOf(GmMod, 'GmBestScore');
End;

Function GmBest : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If FnGmBest <> 0 Then R := DllCall(FnGmBest, Z(GameName), 0, 0, 0);
  If R < 0 Then R := 0;
  GmBest := R;
End;

{ fin de partie pour GAMERS.DLL (Res : 1 gagnee, 0 perdue, 2 abandonnee) }
Procedure Report(Res, Sc : LongInt);
Begin
  If (Reported <> 0) Or (GmId < 0) Or (AutoAll <> 0) Or (FnGmEnd = 0) Then Exit;
  Reported := 1;
  Dummy := DllCall(FnGmEnd, GmId, Sc, Res, GameTicks * 40 Div 1000);
End;

{ partie commencee et pas finie : abandon }
Procedure Abandon;
Begin
  If (State <> S_OVER) And ((RoundNo > 1) Or (G.N > 0)) Then Report(2, PtsH * 10);
End;

Function MedalName(M : LongInt) : String;
Begin
  Case M Of
    1 : MedalName := 'or';
    2 : MedalName := 'argent';
  Else
    MedalName := 'bronze';
  End;
End;

{ ==================================================================== }
{ Deroulement                                                           }
{ ==================================================================== }

{ les bouts en clair : "au 6 ou au 4", ou "au 6" s'ils sont egaux }
Function EndsTxt : String;
Begin
  If LeftEnd = RightEnd Then EndsTxt := 'au ' + IStr(LeftEnd)
  Else EndsTxt := 'au ' + IStr(LeftEnd) + ' ou au ' + IStr(RightEnd);
End;

Function NiTxt : String;
Begin
  If LeftEnd = RightEnd Then NiTxt := 'pas au ' + IStr(LeftEnd)
  Else NiTxt := 'ni au ' + IStr(LeftEnd) + ' ni au ' + IStr(RightEnd);
End;

Procedure HumanMsg;
Var S : String;
Begin
  If G.N = 0 Then
  Begin
    If G.OpenId >= 0 Then
    Begin
      If IsDbl(G.OpenId) Then S := 'le double ' + IStr(TA[G.OpenId])
      Else S := 'le ' + IStr(TA[G.OpenId]) + '-' + IStr(TB[G.OpenId]);
      Msg := 'Vous avez ' + S + ' (le plus fort) : vous commencez en le posant.';
    End
    Else Msg := 'Vous commencez : cliquez le domino de votre choix (ou fl' + #138 + 'ches et Entr' + #130 + 'e).';
    Exit;
  End;
  If CanPlay(SH) Then
  Begin
    If G.NewT >= 0 Then
      Msg := 'Le domino pioch' + #130 + ' va : posez-le (' + EndsTxt + ').'
    Else
      Msg := 'Votre tour. Cliquez un domino qui va ' + EndsTxt + ' (fl' + #138 +
             'ches et Entr' + #130 + 'e).';
  End
  Else If (Variant = 0) And (G.BN > 0) Then
    Msg := 'Aucun domino ne va ' + NiTxt + ' : piochez (P ou bouton Piocher).'
  Else Msg := 'Aucun domino ne va ' + NiTxt + ' : passez (P ou bouton Passer).';
End;

Procedure PushUndo;
Var K : LongInt;
Begin
  If UndoN >= UndoMax Then
  Begin
    For K := 0 To UndoMax - 2 Do Move(USt[K + 1], USt[K], SizeOf(TGame));
    UndoN := UndoMax - 1;
  End;
  Move(G, USt[UndoN], SizeOf(TGame));
  Inc(UndoN);
End;

Function ThinkLen : LongInt;
Begin
  If Fast <> 0 Then ThinkLen := 5 Else ThinkLen := 14;
End;

Procedure StartTurn(S : LongInt);
Begin
  G.Turn := S; Sel := -1; DrawnNow := 0;
  If (S = SH) And (AutoAll = 0) Then
  Begin
    State := S_HUMAN;
    PushUndo;
    If Cur >= G.HN[SH] Then Cur := G.HN[SH] - 1;
    If Cur < 0 Then Cur := 0;
    HumanMsg;
  End
  Else
  Begin
    State := S_THINK; StT := ThinkLen;
    If S = SC Then Msg := 'L''ordinateur r' + #130 + 'fl' + #130 + 'chit...'
    Else Msg := 'D' + #130 + 'monstration : l''ordinateur joue pour vous...';
  End;
  Touch;
End;

Procedure NewRound;
Begin
  Inc(RoundNo);
  Deal(LeadNext);
  UndoN := 0; LastC := -1; Sel := -1; Cur := 0;
  PlaySnd(SN_START);
  StartTurn(G.Turn);
  If (G.Turn = SC) And (G.OpenId >= 0) Then
    Msg := 'L''ordinateur a le plus fort domino : il commence.';
End;

Procedure NewGame;
Begin
  Target := NextTarget; Variant := NextVariant;
  PtsH := 0; PtsC := 0; RoundNo := 0; WinsH := 0; WinsC := 0; LeadNext := -1; Undos := 0; GameTicks := 0;
  GmId := -1; Reported := 0;
  If (FnGmStart <> 0) And (AutoAll = 0) And (TestMode = 0) Then GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
  If GmMod <> 0 Then Best := MaxI(Best, GmBest);
  NewRound;
End;

{ fin de partie : bandeau, GAMERS.DLL }
Procedure GameOver;
Var Sc, Medal : LongInt; R : String;
Begin
  State := S_OVER; DemoT := 0;
  BnTitle := 'Fin de la partie';
  If PtsH >= Target Then
  Begin
    Sc := PtsH * 10 + (PtsH - PtsC) * 5;
    If Level = 0 Then Sc := Sc Div 2;
    If PtsC * 3 <= Target Then Medal := 1
    Else If PtsC * 3 <= Target * 2 Then Medal := 2
    Else Medal := 3;
    If (Level = 0) And (Medal < 3) Then Inc(Medal);
    If (Undos > 0) And (Medal < 3) Then Inc(Medal);
    Banner := 'VICTOIRE !'; BannerC := C_NAVY;
    Banner2 := 'Vous gagnez ' + IStr(PtsH) + ' ' + #133 + ' ' + IStr(PtsC) + ' en ' + IStr(RoundNo) + ' manches.';
    If AutoAll = 0 Then Banner3 := 'Troph' + #130 + 'e ' + MedalName(Medal) + ', pointage ' + IStr(Sc) + '.'
    Else Banner3 := '';
    Msg := 'Partie gagn' + #130 + 'e ! F2 ou Entr' + #130 + 'e : nouvelle partie.';
    If (GmId >= 0) And (AutoAll = 0) And (Reported = 0) And (FnGmAward <> 0) Then
    Begin
      R := 'Victoire ' + IStr(PtsH) + ' a ' + IStr(PtsC) + ' en ' + IStr(RoundNo) + ' manches (';
      If Level = 0 Then R := R + 'Facile)' Else R := R + 'Normal)';
      Dummy := DllCall(FnGmAward, GmId, Medal, Z(R), Sc);
    End;
    Report(1, Sc);
    PlaySnd(SN_WIN);
  End
  Else
  Begin
    Sc := PtsH * 10;
    If Level = 0 Then Sc := Sc Div 2;
    Banner := 'D' + #144 + 'FAITE'; BannerC := C_RED;
    Banner2 := 'L''ordinateur gagne ' + IStr(PtsC) + ' ' + #133 + ' ' + IStr(PtsH) + ' en ' + IStr(RoundNo) +
               ' manches.';
    Banner3 := 'Pointage ' + IStr(Sc) + '.';
    Msg := 'Partie perdue. F2 ou Entr' + #130 + 'e : nouvelle partie.';
    Report(0, Sc);
    PlaySnd(SN_LOSE);
  End;
  LastScore := Sc;
  If (AutoAll = 0) And (Sc > Best) Then Best := Sc;
  Banner4 := 'Entr' + #130 + 'e ou clic : nouvelle partie';
  Touch;
End;

Procedure EndRound;
Var W, Pts, Kind : LongInt;
Begin
  Score(W, Pts, Kind);
  RoundWin := W; RoundPts := Pts; RoundKind := Kind;
  If W = SH Then
  Begin
    PtsH := PtsH + Pts; Inc(WinsH);
  End
  Else If W = SC Then
  Begin
    PtsC := PtsC + Pts; Inc(WinsC);
  End;
  LeadNext := W;
  Sel := -1; UndoN := 0; DemoT := 0;
  If (PtsH >= Target) Or (PtsC >= Target) Then
  Begin
    GameOver;
    Exit;
  End;
  State := S_ROUND;
  BnTitle := 'Fin de la manche ' + IStr(RoundNo);
  If Kind = 0 Then
  Begin
    If W = SH Then Banner := 'DOMINO !' Else Banner := 'L''ORDI FAIT DOMINO';
  End
  Else Banner := 'MANCHE BLOQU' + #144 + 'E';
  If W = SH Then
  Begin
    BannerC := C_NAVY;
    Banner2 := 'Vous marquez ' + IStr(Pts) + ' points.';
    PlaySnd(SN_RWIN);
  End
  Else If W = SC Then
  Begin
    BannerC := C_RED;
    Banner2 := 'L''ordinateur marque ' + IStr(Pts) + ' points.';
    PlaySnd(SN_RLOSE);
  End
  Else
  Begin
    BannerC := C_BLACK;
    Banner2 := 'Egalit' + #130 + ' : personne ne marque.';
    PlaySnd(SN_PASS);
  End;
  Banner3 := 'En main : vous ' + IStr(HandPips(SH)) + ', ordinateur ' + IStr(HandPips(SC)) + ' points.';
  Banner4 := 'Entr' + #130 + 'e ou clic : manche suivante';
  Msg := Banner2 + ' Total : vous ' + IStr(PtsH) + ', ordinateur ' + IStr(PtsC) + ' (partie en ' + IStr(Target) + ').';
  Touch;
End;

{ anime la pose du domino I de S au bout E }
Procedure StartAnim(S, I, E : LongInt);
Var Id, K, Sx, Sy : LongInt;
Begin
  Id := G.Hand[S, I];
  K := PlaceOf(Id, E);
  AnS := S; AnI := I; AnE := E; AnT := 0;
  If Fast <> 0 Then AnLen := 4 Else AnLen := 9;
  AnX1 := TmpL.X[K]; AnY1 := TmpL.Y[K]; AnVt := TmpL.Vt[K]; AnV1 := TmpL.V1[K]; AnV2 := TmpL.V2[K];
  If S = SH Then
  Begin
    Sx := PX(I) + HC Div 2; Sy := HY + HC;
  End
  Else
  Begin
    Sx := KX(I) + KC Div 2; Sy := KY + KC;
  End;
  AnX0 := Sx - TmpL.W[K] Div 2; AnY0 := Sy - TmpL.H[K] Div 2;
  Sel := -1;
  State := S_ANIM;
  Touch;
End;

Procedure AnimDone;
Var S, Id : LongInt;
Begin
  S := AnS;
  Id := G.Hand[S, AnI];
  PlayMove(S, AnI, AnE);
  If S = SC Then LastC := Id Else LastC := -1;
  PlaySnd(SN_CLACK);
  If G.HN[S] = 0 Then EndRound Else StartTurn(1 - S);
End;

Procedure DoPass(S : LongInt);
Begin
  PassOne(S);
  PlaySnd(SN_PASS);
  If G.Passes >= 2 Then
  Begin
    EndRound;
    Exit;
  End;
  StartTurn(1 - S);
  If S = SC Then Msg := 'L''ordinateur passe. ' + Msg
  Else If AutoAll = 0 Then Msg := 'Vous passez.';
End;

{ un pas de l'ordinateur (ou du cote du joueur en demonstration) }
Procedure ThinkStep;
Var S, Lv, I, E : LongInt;
Begin
  Dec(StT);
  If StT > 0 Then Exit;
  S := G.Turn;
  If S = SC Then Lv := Level Else Lv := 1;
  If ChooseMove(S, Lv, I, E) Then
  Begin
    StartAnim(S, I, E);
    Exit;
  End;
  If (Variant = 0) And (G.BN > 0) Then
  Begin
    DrawOne(S);
    Inc(DrawnNow);
    PlaySnd(SN_DRAW);
    If S = SC Then Msg := 'L''ordinateur pioche (' + IStr(DrawnNow) + ')...'
    Else Msg := 'D' + #130 + 'monstration : vous piochez (' + IStr(DrawnNow) + ')...';
    If Fast <> 0 Then StT := 3 Else StT := 7;
    Touch;
    Exit;
  End;
  DoPass(S);
End;

Procedure NextRound;
Begin
  If State = S_OVER Then
  Begin
    NewGame;
    Exit;
  End;
  If State = S_ROUND Then NewRound;
End;

Procedure TimerTick;
Var Cap : LongInt;
Begin
  If (Modal <> 0) Or (Client = 0) Then Exit;
  { rien n'avance pendant qu'un menu est ouvert ou qu'une autre fenetre est active }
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
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    Redraw;
    Exit;
  End;
  Inc(Tick);
  If State <> S_OVER Then Inc(GameTicks);
  Case State Of
    S_THINK : ThinkStep;
    S_ANIM :
      Begin
        Inc(AnT);
        If AnT >= AnLen Then AnimDone;
        Touch;
      End;
    S_ROUND, S_OVER :
      If AutoAll <> 0 Then
      Begin
        Inc(DemoT);
        If ((State = S_ROUND) And (DemoT > 60)) Or (DemoT > 110) Then NextRound;
      End;
  End;
  Frame1;
End;

{ ==================================================================== }
{ Actions du joueur                                                     }
{ ==================================================================== }

{ places possibles du domino choisi aux deux bouts }
Procedure MakeGhosts;
Var E, K, Id : LongInt;
Begin
  Id := G.Hand[SH, Sel];
  For E := 0 To 1 Do
  Begin
    K := PlaceOf(Id, E);
    GhX[E] := TmpL.X[K]; GhY[E] := TmpL.Y[K]; GhW[E] := TmpL.W[K]; GhH[E] := TmpL.H[K];
    GhV1[E] := TmpL.V1[K]; GhV2[E] := TmpL.V2[K]; GhVt[E] := TmpL.Vt[K];
  End;
End;

Procedure ChooseMsg;
Var S : String;
Begin
  If ChE = 0 Then S := 'gauche' Else S := 'droite';
  Msg := 'Ce domino va aux deux bouts : cliquez la place voulue (fl' + #138 + 'ches, Entr' + #130 + 'e).';
End;

{ le joueur choisit son domino I }
Procedure PickTile(I : LongInt);
Var Id : LongInt; F0, F1 : Boolean;
Begin
  If Not Human Or (I < 0) Or (I >= G.HN[SH]) Then Exit;
  Cur := I;
  Id := G.Hand[SH, I];
  F0 := Fits(Id, 0); F1 := Fits(Id, 1);
  If Not F0 And Not F1 Then
  Begin
    Sel := -1;
    PlaySnd(SN_BAD);
    If (G.N = 0) And (G.OpenId >= 0) Then Msg := 'Il faut commencer par le domino le plus fort (le plus gros double).'
    Else Msg := 'Le ' + IStr(TA[Id]) + '-' + IStr(TB[Id]) + ' ne va ' + NiTxt + '.';
    Touch;
    Exit;
  End;
  If F0 And F1 And (LeftEnd <> RightEnd) Then
  Begin
    If Sel = I Then
    Begin
      { deuxieme clic sur le meme domino : le bout choisi }
      StartAnim(SH, I, ChE);
      Exit;
    End;
    Sel := I; ChE := 1;
    MakeGhosts;
    PlaySnd(SN_SEL);
    ChooseMsg;
    Touch;
    Exit;
  End;
  If F0 And F1 Then
  Begin
    { memes bouts : la branche la plus courte }
    If G.Root <= G.N - 1 - G.Root Then StartAnim(SH, I, 0) Else StartAnim(SH, I, 1);
  End
  Else If F0 Then StartAnim(SH, I, 0)
  Else StartAnim(SH, I, 1);
End;

Procedure CancelSel;
Begin
  If Sel < 0 Then Exit;
  Sel := -1;
  If Human Then HumanMsg;
  Touch;
End;

Procedure DrawOrPass;
Begin
  If Not Human Then Exit;
  Sel := -1;
  If CanPlay(SH) Then
  Begin
    PlaySnd(SN_BAD);
    Msg := 'Vous pouvez jouer : on ne pioche (ou ne passe) que si aucun domino ne va.';
    Touch;
    Exit;
  End;
  If (Variant = 0) And (G.BN > 0) Then
  Begin
    DrawOne(SH);
    PlaySnd(SN_DRAW);
    HumanMsg;
    Touch;
    Exit;
  End;
  DoPass(SH);
End;

Procedure DoUndo;
Begin
  If Not CanUndo Then
  Begin
    If Human Then Msg := 'Rien ' + #133 + ' annuler dans cette manche.';
    Exit;
  End;
  Dec(UndoN);
  Move(USt[UndoN - 1], G, SizeOf(TGame));
  Inc(Undos);
  Sel := -1; LastC := -1;
  If Cur >= G.HN[SH] Then Cur := G.HN[SH] - 1;
  State := S_HUMAN;
  Msg := 'Coup annul' + #130 + ' : rejouez (un domino qui va ' + EndsTxt + ').';
  If Not CanPlay(SH) Or (G.N = 0) Then HumanMsg;
  Touch;
End;

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetDis(Id : LongInt; Dis : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If Dis Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED);
End;

Procedure SetMarks;
Var K : LongInt;
Begin
  For K := 0 To 3 Do SetMark(CM_T0 + K, NextTarget = TargetVal[K]);
  SetMark(CM_EASY, Level = 0); SetMark(CM_NORMAL, Level = 1);
  SetMark(CM_VDRAW, NextVariant = 0); SetMark(CM_VBLOCK, NextVariant = 1);
  SetMark(CM_HINTS, Hints <> 0); SetMark(CM_FAST, Fast <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_DEMO, AutoAll <> 0);
  SetDis(CM_NEXT, (State <> S_ROUND) And (State <> S_OVER));
  SetDis(CM_DRAW, Not CanDraw);
  SetDis(CM_PASS, Not CanPass);
  SetDis(CM_UNDO, Not CanUndo);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('Le jeu compte 28 dominos, du 0-0 au 6-6. Chacun en re' + #135 + 'oit sept ; les quatorze autres forment ' +
       'la pioche.' + Chr(10) + Chr(10));
  LAdd('La premi' + #138 + 're manche est ouverte par le plus gros double (' + #133 + ' d' + #130 + 'faut le domino le ' +
       'plus lourd), les suivantes par le gagnant de la manche pr' + #130 + 'c' + #130 + 'dente. ');
  LAdd('On pose ' + #133 + ' tour de r' + #147 + 'le un domino ' + #133 + ' l''un des deux bouts de la cha' + #140 +
       'ne : une de ses moiti' + #130 + 's doit porter le m' + #136 + 'me nombre que ce bout. Les doubles se ' +
       'posent en travers.' + Chr(10) + Chr(10));
  LAdd('Qui ne peut pas jouer pioche, un domino ' + #133 + ' la fois, jusqu''' + #133 + ' pouvoir jouer ; si la ' +
       'pioche est vide, il passe. (Jeu bloqu' + #130 + ' : pas de pioche, on passe tout de suite.)' + Chr(10) + Chr(10));
  LAdd('La manche finit quand un joueur a pos' + #130 + ' tous ses dominos (domino !) ou quand personne ne peut ' +
       'plus jouer : celui qui a le moins de points en main gagne alors la manche. ');
  LAdd('Le gagnant marque les points restant dans la main de l''adversaire. La partie se joue en 50, 100, 150 ' +
       'ou 200 points (menu Options).');
  Dummy := LMsgBox('R' + #138 + 'gles des dominos', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquez un domino de votre main (ceux qui vont sont soulev' + #130 + 's). S''il va aux deux ' +
       'bouts, cliquez ensuite la place voulue, encadr' + #130 + 'e de jaune ; bouton droit : annuler le choix. ');
  LAdd('Boutons Piocher, Passer et Annuler du panneau.' + Chr(10) + Chr(10));
  LAdd('Clavier :' + Chr(10) +
       '  Fl' + #138 + 'ches gauche et droite : choisir un domino, puis le bout' + Chr(10) +
       '  Entr' + #130 + 'e ou Espace : poser le domino' + Chr(10) +
       '  G et D : poser au bout gauche ou droit' + Chr(10) +
       '  P : piocher (ou passer, la pioche vide)' + Chr(10));
  LAdd('  Ctrl+Z : annuler votre dernier coup' + Chr(10) +
       '  Echap : annuler le choix du bout' + Chr(10) +
       '  N ou Entr' + #130 + 'e : manche suivante' + Chr(10) +
       '  F2 : nouvelle partie     F1 : r' + #138 + 'gles');
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      If (State = S_OVER) Or (AutoAll <> 0) Or ((RoundNo <= 1) And (G.N = 0)) Or
         (Ask('Abandonner la partie en cours et en commencer une nouvelle ?', 'Dominos', MB_YESNO Or MB_QUERY) =
          MBID_YES) Then
      Begin
        Abandon;
        NewGame;
      End;
    CM_NEXT : NextRound;
    CM_DRAW, CM_PASS : DrawOrPass;
    CM_UNDO : DoUndo;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    201..204 :
      Begin
        NextTarget := TargetVal[Id - CM_T0];
        If (State = S_OVER) Or ((RoundNo <= 1) And (PtsH + PtsC = 0)) Then Target := NextTarget
        Else If NextTarget <> Target Then
          Msg := 'Partie en ' + IStr(NextTarget) + ' points : ' + #133 + ' partir de la prochaine partie.';
      End;
    CM_EASY : Level := 0;
    CM_NORMAL : Level := 1;
    CM_VDRAW, CM_VBLOCK :
      Begin
        NextVariant := Id - CM_VDRAW;
        If (State = S_OVER) Or ((RoundNo <= 1) And (G.N = 0) And (PtsH + PtsC = 0)) Then
        Begin
          Variant := NextVariant;
          If Human Then HumanMsg;
        End
        Else If NextVariant <> Variant Then
          Msg := 'Variante chang' + #130 + 'e : ' + #133 + ' partir de la prochaine partie.';
      End;
    CM_HINTS : Hints := 1 - Hints;
    CM_FAST : Fast := 1 - Fast;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_DEMO :
      Begin
        AutoAll := 1 - AutoAll;
        DemoT := 0; Sel := -1;
        If AutoAll <> 0 Then
        Begin
          If State = S_HUMAN Then StartTurn(SH);
        End
        Else If (State = S_THINK) And (G.Turn = SH) Then StartTurn(SH);
      End;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_ABOUT : Dummy := Ask('Dominos pour OS2-Zero (Presentation Manager) : jeu double-six ' + #133 + ' la pioche ' +
                            'contre l''ordinateur, deux niveaux, partie en 50 ' + #133 + ' 200 points.' + Chr(10) +
                            'Port' + #130 + ' du prototype DOMINO.PAS du d' + #130 + 'p' + #147 + 't 7iles ; ' +
                            'programme en Pascal compil' + #130 + ' par OS2PC.', 'A propos de Dominos',
                            MB_OK Or MB_INFORMATION);
  End;
  SetMarks;
  Touch;
  Frame1;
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
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 26) Or (Ch = Ord('z')) Or (Ch = Ord('Z')) Then Command(CM_UNDO) Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_ESC : Begin CancelSel; Frame1; Exit; End;
      VK_LEFT, VK_RIGHT, VK_HOME, VK_END :
        Begin
          If Human Then
          Begin
            KeyMode := 1;
            If Sel >= 0 Then
            Begin
              If (Vk = VK_LEFT) Or (Vk = VK_HOME) Then ChE := 0 Else ChE := 1;
              ChooseMsg;
            End
            Else If G.HN[SH] > 0 Then
            Begin
              If Vk = VK_LEFT Then Cur := (Cur + G.HN[SH] - 1) Mod G.HN[SH]
              Else If Vk = VK_RIGHT Then Cur := (Cur + 1) Mod G.HN[SH]
              Else If Vk = VK_HOME Then Cur := 0
              Else Cur := G.HN[SH] - 1;
            End;
            PlaySnd(SN_SEL);
            Touch;
          End;
          Frame1;
          Exit;
        End;
      VK_NEWLINE, VK_ENTER, VK_SPACE :
        Begin
          If (State = S_ROUND) Or (State = S_OVER) Then NextRound
          Else If Human Then
          Begin
            If Sel >= 0 Then StartAnim(SH, Sel, ChE)
            Else Begin KeyMode := 1; PickTile(Cur); End;
          End;
          SetMarks; Frame1;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case UpCase(Chr(Ch)) Of
      'G', 'D' :
        If Human And (Sel >= 0) Then
        Begin
          If UpCase(Chr(Ch)) = 'G' Then StartAnim(SH, Sel, 0) Else StartAnim(SH, Sel, 1);
          Frame1;
        End
        Else If Human Then
        Begin
          { sans choix : le domino du curseur a ce bout, s'il y va }
          If (Cur >= 0) And (Cur < G.HN[SH]) Then
          Begin
            If (UpCase(Chr(Ch)) = 'G') And Fits(G.Hand[SH, Cur], 0) Then StartAnim(SH, Cur, 0)
            Else If (UpCase(Chr(Ch)) = 'D') And Fits(G.Hand[SH, Cur], 1) Then StartAnim(SH, Cur, 1)
            Else PickTile(Cur);
          End;
          Frame1;
        End;
      'P' : Command(CM_DRAW);
      'N' : If (State = S_ROUND) Or (State = S_OVER) Then Command(CM_NEXT);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

Function InRect(X, Y, X1, Y1, W, H : LongInt) : Boolean;
Begin
  InRect := (X >= X1) And (X < X1 + W) And (Y >= Y1) And (Y < Y1 + H);
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, I, E : LongInt;
Begin
  X := Mx - OX; Y := CH - 1 - My - OY;
  KeyMode := 0;
  If (State = S_ROUND) Or (State = S_OVER) Then
  Begin
    If X < 464 Then Command(CM_NEXT);
    Exit;
  End;
  { boutons du panneau }
  If (X >= BtX) And (X < BtX + BtW) Then
  Begin
    If InRect(X, Y, BtX, BtY0, BtW, BtH) Then Command(CM_DRAW)
    Else If InRect(X, Y, BtX, BtY0 + BtDy, BtW, BtH) Then Command(CM_PASS)
    Else If InRect(X, Y, BtX, BtY0 + 2 * BtDy, BtW, BtH) Then Command(CM_UNDO);
    Exit;
  End;
  If Not Human Then Exit;
  { choix du bout : la place encadree, ou le domino du bout }
  If Sel >= 0 Then
  Begin
    Layout(G, Lay);
    For E := 0 To 1 Do
    Begin
      If InRect(X, Y, GhX[E] - 4, GhY[E] - 4, GhW[E] + 8, GhH[E] + 8) Then
      Begin
        StartAnim(SH, Sel, E);
        Frame1;
        Exit;
      End;
      If E = 0 Then I := 0 Else I := G.N - 1;
      If InRect(X, Y, Lay.X[I], Lay.Y[I], Lay.W[I], Lay.H[I]) Then
      Begin
        StartAnim(SH, Sel, E);
        Frame1;
        Exit;
      End;
    End;
  End;
  { un domino de la main (le dernier dessine est au-dessus) }
  If (Y >= HY - 14) And (Y < HY + 2 * HC + 2) Then
    For I := G.HN[SH] - 1 DownTo 0 Do
      If (X >= PX(I)) And (X < PX(I) + HC) Then
      Begin
        PickTile(I);
        SetMarks;
        Frame1;
        Exit;
      End;
  CancelSel;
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
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        CancelSel;
        Frame1;
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU :
      Begin
        MenuUp := 1;
        SetMarks;
      End;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        Abandon;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TOk, TNb : LongInt;

Procedure Verdict(B : Boolean; S : String);
Begin
  Inc(TNb);
  If B Then
  Begin
    Inc(TOk);
    Log('TEST' + IStr(TNb) + ' OK ' + S);
  End
  Else Log('TEST' + IStr(TNb) + ' ECHEC ' + S);
End;

{ coherence d'une position : 28 dominos distincts, chaine continue }
Function Consistent : Boolean;
Var Seen : Array[0..27] Of LongInt; I, S, Id : LongInt;
Begin
  Consistent := False;
  For I := 0 To NT - 1 Do Seen[I] := 0;
  If G.HN[0] + G.HN[1] + G.BN + G.N <> NT Then Exit;
  For S := 0 To 1 Do
    For I := 0 To G.HN[S] - 1 Do Inc(Seen[G.Hand[S, I]]);
  For I := 0 To G.BN - 1 Do Inc(Seen[G.Bone[I]]);
  For I := 0 To G.N - 1 Do
  Begin
    Id := G.CI[I];
    Inc(Seen[Id]);
    If Not (((G.CA[I] = TA[Id]) And (G.CB[I] = TB[Id])) Or ((G.CA[I] = TB[Id]) And (G.CB[I] = TA[Id]))) Then Exit;
    If (I < G.N - 1) And (G.CB[I] <> G.CA[I + 1]) Then Exit;
  End;
  For I := 0 To NT - 1 Do If Seen[I] <> 1 Then Exit;
  If (G.N > 0) And ((G.Root < 0) Or (G.Root >= G.N)) Then Exit;
  Consistent := True;
End;

{ une manche simulee : niveaux L0 (vous) et L1 (ordinateur) ; rend le
  gagnant (-1 egalite), Bad : erreurs ; ChkLay : verifier la disposition }
Function SimRound(Lead, L0, L1 : LongInt; ChkLay : Boolean; Var Bad, Pts, Blocked, MaxN : LongInt) : LongInt;
Var S, I, E, Lv, Steps, W, Kind, P0, P1 : LongInt; Done : Boolean;
Begin
  Deal(Lead);
  If Not Consistent Then Inc(Bad);
  Done := False; Steps := 0;
  While Not Done Do
  Begin
    Inc(Steps);
    If Steps > 400 Then
    Begin
      Inc(Bad);
      Done := True;
    End;
    S := G.Turn;
    If S = SH Then Lv := L0 Else Lv := L1;
    If ChooseMove(S, Lv, I, E) Then
    Begin
      If Not Fits(G.Hand[S, I], E) Then Inc(Bad);
      PlayMove(S, I, E);
      If Not Consistent Then Inc(Bad);
      If ChkLay Then
      Begin
        Layout(G, Lay);
        If Not LayoutOk(G, Lay) Then Inc(Bad);
      End;
      If G.N > MaxN Then MaxN := G.N;
      If G.HN[S] = 0 Then Done := True Else G.Turn := 1 - S;
    End
    Else If (Variant = 0) And (G.BN > 0) Then
    Begin
      DrawOne(S);
      If Not Consistent Then Inc(Bad);
    End
    Else
    Begin
      PassOne(S);
      If G.Passes >= 2 Then
      Begin
        Done := True;
        If CanPlay(0) Or CanPlay(1) Then Inc(Bad);
        If (Variant = 0) And (G.BN > 0) Then Inc(Bad);
      End
      Else G.Turn := 1 - S;
    End;
  End;
  P0 := HandPips(SH); P1 := HandPips(SC);
  Score(W, Pts, Kind);
  If Kind = 1 Then Inc(Blocked);
  { points : ceux de la main du perdant }
  If (W = SH) And (Pts <> P1) Then Inc(Bad);
  If (W = SC) And (Pts <> P0) Then Inc(Bad);
  If (W = -1) And ((Kind = 0) Or (P0 <> P1)) Then Inc(Bad);
  If (Kind = 0) And (G.HN[0] <> 0) And (G.HN[1] <> 0) Then Inc(Bad);
  SimRound := W;
End;

{ chaine de 28 dominos (circuit eulerien au hasard) pour l'essai de disposition }
Procedure RandomChain;
Var Used : Array[0..27] Of LongInt; Stk, Path : Array[0..40] Of LongInt; NS, NP, U, I, K, C, V : LongInt;
Begin
  For I := 0 To NT - 1 Do Used[I] := 0;
  NS := 1; Stk[0] := Rnd(7); NP := 0;
  While NS > 0 Do
  Begin
    U := Stk[NS - 1];
    C := 0;
    For I := 0 To NT - 1 Do If (Used[I] = 0) And ((TA[I] = U) Or (TB[I] = U)) Then Inc(C);
    If C > 0 Then
    Begin
      K := Rnd(C);
      For I := 0 To NT - 1 Do
        If (Used[I] = 0) And ((TA[I] = U) Or (TB[I] = U)) Then
        Begin
          If K = 0 Then
          Begin
            Used[I] := 1;
            If TA[I] = U Then V := TB[I] Else V := TA[I];
            Stk[NS] := V; Inc(NS);
          End;
          Dec(K);
        End;
    End
    Else
    Begin
      Path[NP] := U; Inc(NP);
      Dec(NS);
    End;
  End;
  FillChar(G, SizeOf(G), 0);
  G.N := NP - 1;
  For I := 0 To G.N - 1 Do
  Begin
    G.CA[I] := Path[I]; G.CB[I] := Path[I + 1];
    For K := 0 To NT - 1 Do
      If ((TA[K] = Path[I]) And (TB[K] = Path[I + 1])) Or ((TB[K] = Path[I]) And (TA[K] = Path[I + 1])) Then
        G.CI[I] := K;
  End;
End;

Procedure RunTests;
Var I, K, S, Id, Bad, Sum, Dbl, W, Pts, Blk, MaxN, WinN, WinE, Ties, R, Games, Rounds, MaxR : LongInt;
    OkB : Boolean; Sv : TGame; P : PByte; Q : PByte;
Begin
  TOk := 0; TNb := 0;
  Log('DOMINO /TEST : debut (graine ' + IStr(Seed) + ')');
  { 1 : le jeu double-six }
  Sum := 0; Dbl := 0; Bad := 0;
  For I := 0 To NT - 1 Do
  Begin
    Sum := Sum + TA[I] + TB[I];
    If IsDbl(I) Then Inc(Dbl);
    For K := I + 1 To NT - 1 Do If (TA[I] = TA[K]) And (TB[I] = TB[K]) Then Inc(Bad);
  End;
  Verdict((Sum = 168) And (Dbl = 7) And (Bad = 0), 'jeu de 28 dominos : 168 points, 7 doubles, tous differents');
  { 2 : distribution et ouverture }
  Bad := 0;
  For R := 1 To 1000 Do
  Begin
    Deal(-1);
    If (G.HN[0] <> 7) Or (G.HN[1] <> 7) Or (G.BN <> 14) Or Not Consistent Then Inc(Bad);
    For I := 1 To 6 Do
      If TA[G.Hand[SH, I - 1]] * 8 + TB[G.Hand[SH, I - 1]] > TA[G.Hand[SH, I]] * 8 + TB[G.Hand[SH, I]] Then Inc(Bad);
    { le plus gros double en main ouvre }
    K := -1;
    For S := 0 To 1 Do
      For I := 0 To 6 Do
      Begin
        Id := G.Hand[S, I];
        If IsDbl(Id) And ((K < 0) Or (TA[Id] > TA[K])) Then K := Id;
      End;
    If (K >= 0) And (G.OpenId <> K) Then Inc(Bad);
    OkB := False;
    For I := 0 To 6 Do If G.Hand[G.Turn, I] = G.OpenId Then OkB := True;
    If Not OkB Then Inc(Bad);
    { seul le domino d'ouverture va }
    For I := 0 To 6 Do
      If Fits(G.Hand[G.Turn, I], 0) <> (G.Hand[G.Turn, I] = G.OpenId) Then Inc(Bad);
  End;
  Verdict(Bad = 0, '1000 donnes : 7 + 7 + 14 dominos, main triee, le plus gros double ouvre (erreurs ' +
          IStr(Bad) + ')');
  { 3 : manches a la pioche, Normal (ordinateur) contre Facile }
  Variant := 0; Bad := 0; Blk := 0; MaxN := 0; WinN := 0; WinE := 0; Ties := 0;
  For R := 1 To 2000 Do
  Begin
    W := SimRound(R Mod 2, 0, 1, R <= 300, Bad, Pts, Blk, MaxN);
    If W = SC Then Inc(WinN) Else If W = SH Then Inc(WinE) Else Inc(Ties);
  End;
  Verdict((Bad = 0) And (WinN > WinE), '2000 manches a la pioche : Normal ' + IStr(WinN) + ', Facile ' + IStr(WinE) +
          ', egalites ' + IStr(Ties) + ', bloquees ' + IStr(Blk) + ', chaine max ' + IStr(MaxN) + ', erreurs ' +
          IStr(Bad));
  { 4 : manches bloquees (sans pioche) }
  Variant := 1; Bad := 0; Blk := 0; MaxN := 0; WinN := 0; WinE := 0; Ties := 0;
  For R := 1 To 1000 Do
  Begin
    W := SimRound(R Mod 2, 1, 1, R <= 200, Bad, Pts, Blk, MaxN);
    If W = SC Then Inc(WinN) Else If W = SH Then Inc(WinE) Else Inc(Ties);
    If G.BN <> 14 Then Inc(Bad);
  End;
  Verdict((Bad = 0) And (Blk > 0), '1000 manches sans pioche : ' + IStr(WinE) + ' - ' + IStr(WinN) + ', egalites ' +
          IStr(Ties) + ', bloquees ' + IStr(Blk) + ', erreurs ' + IStr(Bad));
  Variant := 0;
  { 5 : disposition des chaines extremes : 28 dominos, toute la chaine d'un cote }
  Bad := 0;
  For R := 1 To 300 Do
  Begin
    RandomChain;
    If (G.N <> NT) Or Not Consistent Then Inc(Bad);
    For K := 0 To 3 Do
    Begin
      Case K Of
        0 : G.Root := 0;
        1 : G.Root := NT - 1;
        2 : G.Root := 13;
      Else
        G.Root := Rnd(NT);
      End;
      Layout(G, Lay);
      If Not LayoutOk(G, Lay) Then Inc(Bad);
    End;
    { chaines partielles qui grandissent d'un cote }
    S := G.N;
    G.N := 1 + Rnd(S); G.Root := 0;
    Layout(G, Lay);
    If Not LayoutOk(G, Lay) Then Inc(Bad);
  End;
  Verdict(Bad = 0, '300 chaines de 28 dominos (tout a droite, tout a gauche, au milieu, au hasard) : sur la ' +
          'table, sans chevauchement (erreurs ' + IStr(Bad) + ')');
  { 6 : annulation : copie et retour exacts }
  Bad := 0;
  Deal(-1);
  Move(G, Sv, SizeOf(TGame));
  UndoN := 0;
  PushUndo;
  For R := 1 To 5 Do
    If ChooseMove(G.Turn, 1, I, K) Then
    Begin
      PlayMove(G.Turn, I, K);
      G.Turn := 1 - G.Turn;
    End;
  PushUndo;
  Dec(UndoN);
  Move(USt[UndoN - 1], G, SizeOf(TGame));
  P := @G; Q := @Sv;
  For I := 0 To SizeOf(TGame) - 1 Do
  Begin
    If P^ <> Q^ Then Inc(Bad);
    P := Pointer(LongInt(P) + 1); Q := Pointer(LongInt(Q) + 1);
  End;
  Verdict((Bad = 0) And (UndoN = 1), 'annulation : la position du tour precedent est rendue a l''octet pres');
  { 7 : choix de l'ordinateur : gros points d'abord, domino gagnant }
  Bad := 0;
  FillChar(G, SizeOf(G), 0);
  G.N := 1; G.CA[0] := 5; G.CB[0] := 5; G.CI[0] := 25; G.OpenId := -1;
  { 5-6 (id 26) et 0-5 (id 5) en main : le 5-6, plus lourd }
  G.HN[SC] := 2; G.Hand[SC, 0] := 5; G.Hand[SC, 1] := 26;
  G.HN[SH] := 5; G.BN := 0;
  If Not ChooseMove(SC, 1, I, K) Or (G.Hand[SC, I] <> 26) Then Inc(Bad);
  { un seul domino : il le pose (domino) }
  G.HN[SC] := 1; G.Hand[SC, 0] := 5;
  If Not ChooseMove(SC, 1, I, K) Or (I <> 0) Then Inc(Bad);
  { rien ne va : pas de coup }
  G.Hand[SC, 0] := 1;
  If ChooseMove(SC, 1, I, K) Then Inc(Bad);
  Verdict(Bad = 0, 'ordinateur Normal : gros points d''abord, dernier domino pose, aucun coup sans domino permis');
  { 8 : parties completes en 100 points }
  Bad := 0; Games := 0; MaxR := 0; WinN := 0;
  For R := 1 To 200 Do
  Begin
    PtsH := 0; PtsC := 0; Rounds := 0; LeadNext := -1;
    While (PtsH < 100) And (PtsC < 100) And (Rounds < 100) Do
    Begin
      Inc(Rounds);
      W := SimRound(LeadNext, 0, 1, False, Bad, Pts, Blk, MaxN);
      { l'ouverture : gagnant precedent, sinon le plus gros double }
      If W = SH Then PtsH := PtsH + Pts Else If W = SC Then PtsC := PtsC + Pts;
      LeadNext := W;
    End;
    If Rounds >= 100 Then Inc(Bad);
    If (PtsH >= 100) And (PtsC >= 100) Then Inc(Bad);
    If PtsC >= 100 Then Inc(WinN);
    Inc(Games);
    If Rounds > MaxR Then MaxR := Rounds;
  End;
  Verdict((Bad = 0) And (WinN > 100), '200 parties en 100 points : Normal en gagne ' + IStr(WinN) + ', manches au plus ' +
          IStr(MaxR) + ', erreurs ' + IStr(Bad));
  Log('DOMINO /TEST : ' + IStr(TOk) + '/' + IStr(TNb) + ' essais reussis');
  Log('DOMINO /TEST : fin');
End;

{ ==================================================================== }
{ Menus                                                                 }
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

Procedure BuildMenu;
Begin
  MenuLen := 0; MDepth := 0;
  MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_NEXT, '~Manche suivante' + Chr(9) + 'Entr' + #130 + 'e');
  MSep;
  MItem(MIS_TEXT, 0, CM_DRAW, '~Piocher' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_PASS, 'Pa~sser' + Chr(9) + 'P');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le coup' + Chr(9) + 'Ctrl+Z');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_T0, 'Partie en ~50 points');
  MItem(MIS_TEXT, 0, CM_T0 + 1, 'Partie en ~100 points');
  MItem(MIS_TEXT, 0, CM_T0 + 2, 'Partie en 15~0 points');
  MItem(MIS_TEXT, 0, CM_T0 + 3, 'Partie en ~200 points');
  MSep;
  MItem(MIS_TEXT, 0, CM_EASY, 'Ordinateur ~facile');
  MItem(MIS_TEXT, 0, CM_NORMAL, 'Ordinateur ~normal');
  MSep;
  MItem(MIS_TEXT, 0, CM_VDRAW, 'Jeu ' + #133 + ' la ~pioche');
  MItem(MIS_TEXT, 0, CM_VBLOCK, 'Jeu ~bloqu' + #130 + ' (sans pioche)');
  MSep;
  MItem(MIS_TEXT, 0, CM_HINTS, '~Montrer les dominos jouables');
  MItem(MIS_TEXT, 0, CM_FAST, 'Jeu ~rapide');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MItem(MIS_TEXT, 0, CM_DEMO, '~D' + #130 + 'monstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Dominos');
  MenuClose;
  MenuClose;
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
  Flg, ScrW, ScrH, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; AutoAll := 0; Banner := ''; Banner2 := ''; Banner3 := ''; Banner4 := ''; BnTitle := '';
  Tick := 0; Client := 0; Frame := 0; SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Dirty := 1; Modal := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; BannerC := C_NAVY;
  MdmFn := 0; FontH := 0; DemoT := 0; Level := 1; Variant := 0; NextVariant := 0; Target := 100; NextTarget := 100;
  Hints := 1; Fast := 0; Sel := -1; ChE := 1; Cur := 0; KeyMode := 0; LastC := -1; State := S_HUMAN;
  GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; GmId := -1; Reported := 1; Best := 0;
  UndoN := 0; Undos := 0; RoundNo := 0; PtsH := 0; PtsC := 0; WinsH := 0; WinsC := 0; LeadNext := -1;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then AutoAll := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
  MakeSet;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  GmLoad;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  InitPal;
  Dummy := WinRegisterClass(Hab, Z('DOMINO'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('DOMINO'), Z2('Dominos'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScrW - FrW) Div 2; Y := (ScrH - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScrH - FrH;
  NewGame;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
