{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: POWER4 - Puissance 4 pour le Presentation Manager d'OS/2-0
                (dossier Jeux du bureau).
}

Program POWER4;

{$R-,S-,I-}

{ Compilation : OS2PC POWER4.PAS   (produit POWER4.EXE)

  Portage vers OS/2-0 du prototype POWER4.PAS du depot 7iles (Turbo
  Pascal et BGI, fleches et souris) : fenetre de Presentation Manager avec
  menus, chute animee des jetons, panneau des scores, barre d'etat et
  apparence d'OS/2.

  But : aligner quatre jetons de sa couleur (horizontale, verticale ou
  diagonale) sur la grille de 7 colonnes et 6 rangees ; chaque jeton tombe
  au plus bas de la colonne choisie. Grille pleine sans alignement :
  partie nulle.

  Contre l'ordinateur (vous avez les rouges, comme le prototype) ou a deux
  joueurs. L'ordinateur cherche par alpha-beta (Facile : 2 demi-coups et
  du hasard ; Moyen : 5 ; Difficile : 7) en comptant les alignements
  possibles ; le prototype ne voyait que le coup gagnant immediat.
  Souris : cliquer une colonne. Clavier : fleches gauche et droite (le
  jeton au-dessus de la grille sert de curseur), Debut et Fin (premiere,
  derniere colonne), Entree, Espace ou fleche bas (jouer), 1 a 7
  (colonne), C (conseil : le curseur va a la colonne que jouerait
  l'ordinateur), Ctrl+Z (annuler), D (demonstration), F2 (nouvelle
  partie), F1 (regles).
  Parametres : /SEED:n ; /AUTO (demarre en mode Demonstration :
  l'ordinateur joue les deux couleurs) ; /NOSOUND (sans les sons) ; /TEST
  (essais sans fenetre, resultat sur le port serie COM1).

  Sons (demande 197). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello : sans elle, ou sans carte son (MDMPLAY rend 5053, et le jeu
  cesse alors de l'appeler), le jeu reste muet et rien n'attend. Les sons
  sont fabriques en memoire au demarrage (8 bits, 11025 Hz, aucun
  fichier) : ondes triangulaires et bruit additionnes dans un
  accumulateur (AccTone), ramenes sur 8 bits (AccBake). Comme au Poker,
  SndAt place un son dans une ligne de temps (maintenant ou plus tard, a
  un volume donne) et SndFlush la fait jouer avec la fin des sons deja
  partis (MDM ne joue qu'un son a la fois : rien n'est coupe net) ; deux
  tampons de sortie servent a tour de role. Jeton lache : un petit
  frottement en entrant dans la colonne ; jeton pose : un claquement de
  plastique, plus grave au fond de la grille, d'autant plus fort que la
  chute est haute, suivi de rebonds (un a trois selon la hauteur de la
  chute, de plus en plus faibles et rapproches) ; colonne pleine refusee
  : un "toc" sur le bord et deux notes douces ; alignement de quatre :
  quatre notes de carillon qui montent, une par jeton aligne ; victoire :
  petite fanfare ; defaite (l'ordinateur ou l'adversaire en ligne aligne
  quatre) : quatre notes qui descendent ; nulle : trois notes qui
  hesitent ; jetons retires (annuler) : petit clic qui monte ; nouvelle
  partie apres une partie : les jetons tombent de la grille (rafale de
  claquements). Partie -> Sons coupe ou remet les sons (sans eux, un coup
  refuse fait le bip de WinAlarm, comme avant).

  Manette de jeu (demande 197, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage si elle est la (fonctions cherchees par nom :
  GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu Manette est
  grise (sauf "Etat de la manette..."). GpPoll est appele a chaque tic de
  la minuterie (50 ms) et PadApply traduit l'etat lu : croix, chapeau ou
  stick gauche (gauche, droite) deplacent le jeton au-dessus de la grille
  (repetition apres 300 ms, puis toutes les 150 ms) ; A, ou la croix (ou
  le stick) vers le bas, lache le jeton ; X : conseil (le jeton va a la
  colonne que jouerait l'ordinateur) ; B : retour a la colonne du milieu ;
  Y : annuler le coup ; LB et RB : premiere et derniere colonne ; Start
  (Menu) : nouvelle partie ; Affichage (View) : demonstration. Avec la
  manette, la fin de partie ne passe pas par une boite de message : le
  resultat est dans la barre d'etat et A ou Start commence une autre
  partie. Courte vibration pour une colonne pleine, plus longue pour une
  partie perdue (option Vibrations).

  Demonstration (demande 197, Partie -> Demonstration, ou D) :
  l'ordinateur joue les deux couleurs avec le niveau choisi (la meme
  recherche alpha-beta), un jeton environ toutes les 1,1 s (16 tics de
  50 ms d'attente, puis la chute : PM n'est jamais bloque entre deux
  coups), avec les sons ; une partie finie, l'alignement reste affiche et
  la suivante commence 4 s plus tard. Un clic, une touche, un bouton (ou
  la croix) de la manette, ou une commande du menu Partie arrete la
  demonstration : une nouvelle partie commence dans le mode choisi. Le
  titre de la fenetre devient "Puissance 4 - Demonstration" et le panneau
  le rappelle. Le panneau compte les victoires de la demonstration ; a
  l'arret, les scores d'avant la demonstration sont remis.

  Corrige (demande 197) : quand tous ses coups perdaient, l'ancienne
  recherche (niveaux Moyen et Difficile) ne choisissait aucune colonne
  (le meilleur score de depart etait plus haut que celui d'une partie
  perdue) et l'ordinateur ne jouait plus : la partie restait bloquee. Et
  la recherche se faisait d'un seul coup (jusqu'a 3 s au niveau
  Difficile, bureau fige) ; elle est maintenant iterative (pile
  explicite, BcBegin et BcStep, 64 noeuds par pas) et decoupee sur les
  tics de la minuterie (40 ms au plus par tic) : PM n'est plus bloque, et
  la colonne choisie est la meme qu'avant (essai TEST6).

  Reglages : POWER4.INI, a cote de POWER4.EXE (mode, niveau, qui commence,
  sons, manette, vibrations, numero de la manette), lu au demarrage et
  ecrit a chaque changement ; sur le CD-ROM (lecture seule), l'ecriture
  echoue sans bruit.

  Jeu en ligne (Partie -> Jouer en ligne...) : a deux, par le Serveur de
  jeux d'OS2-Zero (GAMESRV.EXE, protocole GNP/1 sur TCP 7700, jeu
  POWER4). GAMENET.DLL n'est chargee qu'a ce moment (DosLoadModule,
  fonctions cherchees par nom, appelees par NetCall) ; sa boite "Jouer en
  ligne" demande le serveur, le joueur et le mot de passe (ou un fichier
  de clef .GSK, ou rien pour un invite) et rend la main quand
  l'adversaire est la. La place 0 du salon a les rouges et commence ; la
  place 1 a les jaunes. Paquets (relayes tels quels par le serveur) :
    'M' n c   coup numero n (0 a 41) dans la colonne c (0 a 6)
    'O'       abandon
  Le coup recu est verifie (numero attendu, tour de l'adversaire, colonne
  pas pleine) ; un paquet incoherent arrete la partie. La reception
  (GnNext, 16 trames au plus par tic de la minuterie de 50 ms) ne bloque
  jamais ; un coup qui arrive pendant la chute d'un jeton attend la fin
  de la chute. Pendant le tour de l'adversaire, on ne peut pas jouer ;
  pas d'annulation en ligne ; Nouvelle partie demande d'abandonner (la
  partie est perdue). Fin : chacun envoie son resultat au serveur
  (GnResult : gagne, perdu ou nul) ; un adversaire qui quitte perd par
  forfait ; une connexion perdue arrete la partie. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_SPACE = $10; VK_HOME = $14; VK_LEFT = $15; VK_RIGHT = $17; VK_DOWN = $18;
  VK_END = $13; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_UNDO = 102; CM_CPUFIRST = 103; CM_QUIT = 104;
  CM_VSCPU = 111; CM_TWO = 112;
  CM_EASY = 121; CM_MEDIUM = 122; CM_HARD = 123;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  CM_ONLINE = 105; CM_DEMO = 106; CM_SOUND = 107;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; la chute d'un jeton descend d'une rangee par tic ;
    l'ordinateur joue apres 6 tics (0,3 s), 16 en demonstration (0,8 s) ;
    une partie de demonstration finie, la suivante 4 s plus tard }
  TickMs = 50; CpuWait = 6; DemoWaitMove = 16; DemoWaitGame = 80;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_LAND = 0;                   { 0 a 5 : jeton pose sur la rangee 0 (haut) a 5 (fond) }
  SN_SLIDE = 6; SN_EDGE = 7; SN_DENY = 8; SN_FOUR = 9; SN_WIN = 10; SN_LOSE = 11; SN_DRAW = 12;
  SN_PICK = 13; SN_EMPTY = 14; NSnd = 15;
  AccMax = 16000; LiveMax = 44100;
  NET_DATA = $A0; NET_PEERLEFT = $93;
  NCol = 7; NRow = 6; NCell = 42;
  PRouge = 1; PJaune = 2;
  { disposition (zone client, Y vers le bas) }
  Cs = 54; BX0 = 14; BY0 = 64; TRad = 21;
  PnX = 418; PW = 186;
  CWant = 614; CHWant = 436;
  Inf = 1000000;

Type
  TBd = Array[0..NCell - 1] Of LongInt;   { rangee * 7 + colonne ; rangee 0 en haut }

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Bd : TBd;
  Turn, Mode, Level, CpuFirst, SelCol, Over, Winner, Thinking, Seed, Demo, NMoves : LongInt;
  DemoWait, DemoGames : LongInt;
  SaveWins : Array[0..2] Of LongInt;             { scores d'avant la demonstration }
  Hist : Array[0..NCell - 1] Of LongInt;          { colonnes jouees }
  WinCells : Array[0..3] Of LongInt;
  Wins : Array[0..2] Of LongInt;                 { nuls, rouges, jaunes }
  AnimCol, AnimRow, AnimTo, AnimP : LongInt;     { chute d'un jeton }
  Msg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;


{ --- PMWIN.DLL, PMGPI.DLL, VIOCALLS.DLL, DOSCALLS.DLL --- }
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
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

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

Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  Rnd := (Seed Shr 8) Mod N;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Var
  TestMode, SoundOn, DenyN : LongInt;

{ journal : port serie COM1 (mode /TEST) }
Procedure ComLog(S : String);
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

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), joues par MDM         }
{ ==================================================================== }

Var
  SndBuf : Array[0..89999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, MdmFn, NoiseR, LpPrev : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays : LongInt;
  SndCount : Array[0..NSnd - 1] Of LongInt;    { sons places (essais) }
  LastLandVol, LastBounces, LastEnd : LongInt;  { dernier jeton pose (essais) }

{ onde triangulaire : phase sur 16 bits, amplitude Vol }
Function Tri(Ph, Vol : LongInt) : LongInt;
Begin
  Ph := Ph And $FFFF;
  If Ph < 32768 Then Tri := Ph * Vol Div 16384 - Vol
  Else Tri := Vol - (Ph - 32768) * Vol Div 16384;
End;

Procedure AccClear(Ms : LongInt);
Var K : LongInt;
Begin
  AccLen := MinL(SndRate * Ms Div 1000, AccMax);
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 percussion (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif, 3 souffle (bruit filtre en cloche), 4 bruit filtre
  percussif }
Procedure AccTone(AtMs, Ms, F1, F2, Vol, Kind : LongInt);
Var K, I, St, Len, F, Ph, V, Env, Rel : LongInt;
Begin
  St := SndRate * AtMs Div 1000; Len := SndRate * Ms Div 1000;
  If Len < 2 Then Exit;
  Ph := 0; Rel := Len * 65 Div 100;
  For K := 0 To Len - 1 Do
  Begin
    I := St + K;
    If I >= AccLen Then Break;
    F := F1 + (F2 - F1) * K Div Len;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If Kind = 1 Then
    Begin
      If K < 60 Then Env := K * 255 Div 60
      Else If K > Rel Then Env := 255 * (Len - K) Div (Len - Rel)
      Else Env := 255 - (K * 40 Div Len);
    End
    Else If Kind = 3 Then
    Begin
      If K < Len Div 2 Then Env := K * 510 Div Len Else Env := (Len - K) * 510 Div Len;
    End
    Else
    Begin
      Env := 255 * (Len - K) Div Len;
      Env := Env * Env Div 255;
      If K < 16 Then Env := Env * K Div 16;
    End;
    If Kind >= 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
      If Kind >= 3 Then
      Begin
        LpPrev := (LpPrev * 3 + V * 2) Div 4;
        V := LpPrev;
      End;
    End
    Else V := Tri(Ph, Vol);
    Acc[I] := Acc[I] + V * Env Div 255;
  End;
End;

{ l'accumulateur devient le son N (8 bits non signes) }
Procedure AccBake(N : LongInt);
Var K, V : LongInt;
Begin
  SndOfs[N] := NSndBuf; SndLen[N] := 0;
  If NSndBuf + AccLen > SizeOf(SndBuf) Then Exit;
  For K := 0 To AccLen - 1 Do
  Begin
    V := Acc[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    SndBuf[NSndBuf + K] := 128 + V;
  End;
  SndLen[N] := AccLen;
  NSndBuf := NSndBuf + AccLen;
End;

Procedure MakeSounds;
Var K, F, T : LongInt;
Begin
  NSndBuf := 0; NoiseR := 4242; LpPrev := 0;
  { jeton pose sur la rangee K : claquement de plastique (bruit tres
    court, deux partiels) ; plus grave au fond de la grille (rangee 5) }
  For K := 0 To 5 Do
  Begin
    F := 1150 - K * 90;
    AccClear(95);
    AccTone(0, 6, 0, 0, 60, 2);
    AccTone(0, 55, F, F - 120, 80, 0);
    AccTone(0, 30, F * 9 Div 4, F * 2, 30, 0);
    AccTone(2, 80, F Div 2, F Div 2 - 40, 45 + K * 6, 0);
    AccBake(SN_LAND + K);
  End;
  { jeton lache : frottement en entrant dans la colonne }
  AccClear(110);
  AccTone(0, 100, 0, 0, 55, 3);
  AccTone(0, 25, 900, 1300, 18, 0);
  AccBake(SN_SLIDE);
  { colonne pleine : "toc" sur le bord du dernier jeton }
  AccClear(70);
  AccTone(0, 5, 0, 0, 50, 2);
  AccTone(0, 60, 700, 650, 85, 0);
  AccBake(SN_EDGE);
  { coup refuse : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 220, 220, 55, 1);
  AccTone(125, 140, 185, 185, 55, 1);
  AccBake(SN_DENY);
  { alignement de quatre : carillon de quatre notes qui montent (une par
    jeton aligne : sol do mi sol) }
  AccClear(800);
  T := 0;
  For K := 0 To 3 Do
  Begin
    Case K Of
      0 : F := 784;
      1 : F := 1047;
      2 : F := 1319;
    Else
      F := 1568;
    End;
    AccTone(T, 420, F, F, 42, 0);
    AccTone(T, 260, F * 2, F * 2, 14, 0);
    T := T + 110;
  End;
  AccBake(SN_FOUR);
  { victoire : petite fanfare (do do mi sol) et accord }
  AccClear(1250);
  AccTone(0, 110, 523, 523, 65, 1);
  AccTone(130, 110, 523, 523, 65, 1);
  AccTone(260, 150, 659, 659, 65, 1);
  AccTone(420, 800, 784, 784, 60, 1);
  AccTone(420, 800, 523, 523, 28, 1);
  AccTone(420, 800, 659, 659, 25, 1);
  AccBake(SN_WIN);
  { defaite : quatre notes qui descendent (mi re do la) }
  AccClear(1350);
  AccTone(0, 230, 330, 330, 70, 1);
  AccTone(240, 230, 294, 294, 70, 1);
  AccTone(480, 230, 262, 262, 70, 1);
  AccTone(720, 620, 220, 220, 75, 1);
  AccBake(SN_LOSE);
  { nulle : trois notes qui hesitent (do si do), un sol en dessous }
  AccClear(950);
  AccTone(0, 200, 523, 523, 60, 1);
  AccTone(210, 200, 494, 494, 60, 1);
  AccTone(420, 500, 523, 523, 60, 1);
  AccTone(420, 500, 392, 392, 35, 1);
  AccBake(SN_DRAW);
  { jeton retire (annuler) : petit clic qui monte }
  AccClear(70);
  AccTone(0, 5, 0, 0, 30, 2);
  AccTone(0, 55, 700, 1250, 60, 0);
  AccBake(SN_PICK);
  { la grille se vide : rafale de claquements qui s'espacent, puis
    s'eteignent }
  AccClear(650);
  T := 0;
  For K := 0 To 17 Do
  Begin
    AccTone(T, 5, 0, 0, 40 - K, 2);
    AccTone(T, 40, 900 - (K Mod 4) * 80, 780 - (K Mod 4) * 80, 60 - K * 2, 0);
    T := T + 18 + K * 2;
  End;
  AccBake(SN_EMPTY);
End;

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

{ temps ecoule depuis le dernier depart de MDM (echantillons) }
Function LiveNow : LongInt;
Begin
  LiveNow := LiveTicks * TickMs * SndRate Div 1000;
End;

{ place le son N dans le melange, DelayMs apres maintenant, au volume
  Vol (256 : plein) ; SndFlush le fait entendre }
Procedure SndAt(N, DelayMs, Vol : LongInt);
Var K, At, I : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  Inc(SndCount[N]);
  If (SoundOn = 0) Or ((MdmFn = 0) And (TestMode = 0)) Or (SndLen[N] = 0) Then Exit;
  If Vol > 256 Then Vol := 256;
  If Vol <= 0 Then Exit;
  { plus rien ne joue : la ligne de temps repart de maintenant }
  If (LivePend = 0) And (LiveNow >= LiveEnd) Then
  Begin
    For K := 0 To LiveEnd - 1 Do Live[K] := 0;
    LiveEnd := 0; LiveTicks := 0;
  End;
  At := LiveNow + DelayMs * SndRate Div 1000;
  If (LivePend = 0) Or (At < LiveMin) Then LiveMin := At;
  LivePend := 1;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    I := At + K;
    If I >= LiveMax Then Break;
    Live[I] := Live[I] + (SndBuf[SndOfs[N] + K] - 128) * Vol Div 256;
  End;
  I := At + SndLen[N];
  If I > LiveMax Then I := LiveMax;
  If I > LiveEnd Then LiveEnd := I;
End;

{ joue le melange a partir de maintenant (avec la fin des sons deja
  partis) ; l'indice 0 devient maintenant }
Procedure SndFlush;
Var S, K, V, L, Base, Pk : LongInt;
Begin
  If LivePend = 0 Then Exit;
  S := LiveNow;
  If LiveMin < S Then S := LiveMin;
  If S < 0 Then S := 0;
  If S > LiveEnd Then S := LiveEnd;
  L := LiveEnd - S;
  For K := 0 To L - 1 Do Live[K] := Live[K + S];
  For K := L To LiveEnd - 1 Do Live[K] := 0;
  LiveEnd := L; LiveTicks := 0; LivePend := 0;
  Base := LiveCur * LiveMax; Pk := 0;
  For K := 0 To L - 1 Do
  Begin
    V := Live[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    If Abs(V) > Pk Then Pk := Abs(V);
    LiveOut[Base + K] := 128 + V;
  End;
  LiveLen := L; LivePeak := Pk; Inc(LivePlays);
  If (TestMode = 0) And (MdmFn <> 0) And (L > 0) Then
  Begin
    { sans carte son, MDM rend 5053 : on cesse de l'appeler }
    If MdmPlay(LongInt(@LiveOut[Base]), L, SndRate, 8, 1) = MCIERR_NO_CARD Then MdmFn := 0;
    LiveCur := 1 - LiveCur;
  End;
End;

{ un son tout de suite }
Procedure PlaySnd(N : LongInt);
Begin
  SndAt(N, 0, 256);
  SndFlush;
End;

{ jeton pose sur la rangee R apres une chute de Drop rangees (1 a 6) :
  claquement d'autant plus fort que la chute est haute, puis 1 a 3
  rebonds plus faibles et plus rapproches ; rend la fin (ms) }
Function LandAt(R, Drop, AtMs : LongInt) : LongInt;
Var V, G, T, K, N : LongInt;
Begin
  V := MinL(256, 130 + Drop * 21);
  If Drop >= 5 Then N := 3 Else If Drop >= 3 Then N := 2 Else N := 1;
  LastLandVol := V; LastBounces := N;
  SndAt(SN_LAND + R, AtMs, V);
  T := AtMs; G := 45 + Drop * 12;
  For K := 1 To N Do
  Begin
    T := T + G;
    V := V * 2 Div 5;
    SndAt(SN_LAND + R, T, V);
    G := G * 3 Div 5;
  End;
  LandAt := T + SndLen[SN_LAND + R] * 1000 Div SndRate;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadRepD, PadRepT, PadDir : LongInt;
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
  RumbleT := 0;
End;

{ vibration de T tics (50 ms) ; rien pendant la demonstration }
Procedure PadRumble(L, R, T : LongInt);
Begin
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Demo <> 0) Or (TestMode <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

{ coup refuse ou impossible : son doux (ou bip, sans les sons) et courte
  vibration }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then
  Begin
    SndAt(SN_DENY, 0, 256);
    SndFlush;
    Exit;
  End;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';

Var
  InDlg : LongInt;                               { boite ouverte : la minuterie ne lit pas le reseau }

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Function Opp(P : LongInt) : LongInt;
Begin
  Opp := 3 - P;
End;

{ ==================================================================== }
{ Jeu en ligne : GAMENET.DLL (Serveur de jeux, protocole GNP/1)         }
{ ==================================================================== }

Type
  TNetBuf = Array[0..1023] Of Byte;

Var
  NetMod, FnLobby, FnSend, FnNext, FnNInfo, FnResult, FnNClose, FnPeer : LongInt;
  Online, NetGame, NetH, NetSlot, MyP, NetPend, NetPendNo, NetGone : LongInt;
  OppName : String;
  NetBuf : TNetBuf;
  NetInf : Array[0..8] Of LongInt;

{ appel d'une fonction de GAMENET.DLL par son adresse (quatre parametres
  empiles, ESP remis en place apres l'appel) }
Function NetCall(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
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
      mov eax,F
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

{ GAMENET.DLL n'est chargee qu'au premier "Jouer en ligne" }
Procedure NetLoad;
Var Fail : Array[0..63] Of Byte;
Begin
  NetMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMENET'), LongInt(@NetMod)) <> 0 Then
  Begin
    NetMod := 0;
    Exit;
  End;
  FnLobby := NetProc('GNLOBBY'); FnSend := NetProc('GNSEND'); FnNext := NetProc('GNNEXT');
  FnNInfo := NetProc('GNINFO'); FnResult := NetProc('GNRESULT'); FnNClose := NetProc('GNCLOSE');
  FnPeer := NetProc('GNPEERNAME');
  If (FnLobby = 0) Or (FnSend = 0) Or (FnNext = 0) Or (FnNInfo = 0) Or (FnNClose = 0) Then NetMod := 0;
End;

Procedure NetPut(N : LongInt);
Begin
  If (Online = 0) Or (NetH = 0) Then Exit;
  Dummy := NetCall(FnSend, NetH, 255, LongInt(@NetBuf), N);
End;

{ fin de la partie en ligne : resultat au serveur (0 perdu, 1 gagne,
  2 nul ; -1 : aucun), puis la connexion est fermee }
Procedure NetEnd(Score, Outcome : LongInt);
Begin
  If Online = 0 Then Exit;
  If (FnResult <> 0) And (Outcome >= 0) Then Dummy := NetCall(FnResult, NetH, Score, Outcome, 0);
  Dummy := NetCall(FnNClose, NetH, 0, 0, 0);
  NetH := 0; Online := 0;
End;

{ boite "Jouer en ligne" de GAMENET.DLL ; True quand l'adversaire est la }
Function NetOpen(Id, Title : String) : Boolean;
Var H, K : LongInt; B : Array[0..63] Of Byte;
Begin
  NetOpen := False;
  If Online <> 0 Then Exit;
  If NetMod = 0 Then NetLoad;
  If NetMod = 0 Then
  Begin
    Inc(InDlg);
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('Le jeu en ligne demande GAMENET.DLL et le r' + Chr(130) +
                           'seau TCP/IP (composant R' + Chr(130) + 'seau de l''installation).'),
                           Z2('Jouer en ligne'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Dec(InDlg);
    Exit;
  End;
  Inc(InDlg);
  H := NetCall(FnLobby, Frame, Z(Id), Z2(Title), 2);
  Dec(InDlg);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If H <= 0 Then Exit;
  FillChar(NetInf, SizeOf(NetInf), 0);
  Dummy := NetCall(FnNInfo, H, LongInt(@NetInf), 0, 0);
  NetH := H; Online := 1;
  NetSlot := NetInf[2] And 1;
  NetPend := -1; NetPendNo := 0; NetGone := 0;
  OppName := 'Adversaire';
  If FnPeer <> 0 Then
  Begin
    FillChar(B, SizeOf(B), 0);
    If NetCall(FnPeer, H, 1 - NetSlot, LongInt(@B), 40) > 0 Then
    Begin
      OppName := '';
      K := 0;
      While (K < 40) And (B[K] <> 0) Do
      Begin
        OppName := OppName + Chr(B[K]);
        Inc(K);
      End;
      If OppName = '' Then OppName := 'Adversaire';
    End;
  End;
  NetOpen := True;
End;

Function IsCpu(P : LongInt) : Boolean;
Begin
  IsCpu := (NetGame = 0) And ((Demo <> 0) Or ((Mode = 0) And (P = PJaune)));
End;

Function PName(P : LongInt) : String;
Begin
  If NetGame <> 0 Then
  Begin
    If P = MyP Then PName := 'Vous' Else PName := OppName;
  End
  Else If Demo <> 0 Then
  Begin
    If P = PRouge Then PName := 'Rouges' Else PName := 'Jaunes';
  End
  Else If Mode = 0 Then
  Begin
    If P = PRouge Then PName := 'Vous' Else PName := 'Ordinateur';
  End
  Else If P = PRouge Then PName := 'Joueur 1 (rouges)' Else PName := 'Joueur 2 (jaunes)';
End;

{ ==================================================================== }
{ Regles                                                                }
{ ==================================================================== }

{ rangee ou tomberait un jeton dans la colonne C (-1 : pleine) }
Function DropRow(Var B : TBd; C : LongInt) : LongInt;
Var R : LongInt;
Begin
  DropRow := -1;
  For R := NRow - 1 DownTo 0 Do
    If B[R * NCol + C] = 0 Then
    Begin
      DropRow := R;
      Exit;
    End;
End;

{ nombre de jetons P alignes depuis (R, C) dans la direction (Dr, Dc),
  sans compter (R, C) }
Function Run(Var B : TBd; R, C, Dr, Dc, P : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  R := R + Dr; C := C + Dc;
  While (R >= 0) And (R < NRow) And (C >= 0) And (C < NCol) And (N < 4) Do
  Begin
    If B[R * NCol + C] <> P Then
    Begin
      Run := N;
      Exit;
    End;
    Inc(N);
    R := R + Dr; C := C + Dc;
  End;
  Run := N;
End;

{ le jeton en (R, C) fait-il un alignement de quatre ? }
Function Wins4(Var B : TBd; R, C : LongInt) : Boolean;
Var P, D, Dr, Dc : LongInt;
Begin
  Wins4 := False;
  P := B[R * NCol + C];
  If P = 0 Then Exit;
  For D := 0 To 3 Do
  Begin
    Case D Of
      0 : Begin Dr := 0; Dc := 1; End;
      1 : Begin Dr := 1; Dc := 0; End;
      2 : Begin Dr := 1; Dc := 1; End;
    Else
      Begin Dr := 1; Dc := -1; End;
    End;
    If Run(B, R, C, Dr, Dc, P) + Run(B, R, C, -Dr, -Dc, P) >= 3 Then
    Begin
      Wins4 := True;
      Exit;
    End;
  End;
End;

{ cases de l'alignement gagnant passant par (R, C) }
Procedure FindWin(R, C : LongInt);
Var P, D, Dr, Dc, A, K : LongInt;
Begin
  P := Bd[R * NCol + C];
  For D := 0 To 3 Do
  Begin
    Case D Of
      0 : Begin Dr := 0; Dc := 1; End;
      1 : Begin Dr := 1; Dc := 0; End;
      2 : Begin Dr := 1; Dc := 1; End;
    Else
      Begin Dr := 1; Dc := -1; End;
    End;
    A := Run(Bd, R, C, -Dr, -Dc, P);
    If A + Run(Bd, R, C, Dr, Dc, P) >= 3 Then
    Begin
      For K := 0 To 3 Do WinCells[K] := (R + (K - A) * Dr) * NCol + C + (K - A) * Dc;
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Ordinateur : alpha-beta                                               }
{ ==================================================================== }

Const
  Order : Array[0..6] Of LongInt = (3, 2, 4, 1, 5, 0, 6);

{ valeur d'une fenetre de quatre cases pour P }
Function Window4(N, M : LongInt) : LongInt;
Begin
  Window4 := 0;
  If (N > 0) And (M > 0) Then Exit;
  If N = 3 Then Window4 := 50
  Else If N = 2 Then Window4 := 10
  Else If N = 1 Then Window4 := 1
  Else If M = 3 Then Window4 := -60
  Else If M = 2 Then Window4 := -10
  Else If M = 1 Then Window4 := -1;
End;

Function Eval(Var B : TBd; P : LongInt) : LongInt;
Var R, C, D, Dr, Dc, K, N, M, V, Q : LongInt;
Begin
  V := 0;
  For R := 0 To NRow - 1 Do
  Begin
    If B[R * NCol + 3] = P Then V := V + 6 Else If B[R * NCol + 3] <> 0 Then V := V - 6;
  End;
  For R := 0 To NRow - 1 Do
    For C := 0 To NCol - 1 Do
      For D := 0 To 3 Do
      Begin
        Case D Of
          0 : Begin Dr := 0; Dc := 1; End;
          1 : Begin Dr := 1; Dc := 0; End;
          2 : Begin Dr := 1; Dc := 1; End;
        Else
          Begin Dr := 1; Dc := -1; End;
        End;
        If (R + 3 * Dr >= 0) And (R + 3 * Dr < NRow) And (C + 3 * Dc >= 0) And (C + 3 * Dc < NCol) Then
        Begin
          N := 0; M := 0;
          For K := 0 To 3 Do
          Begin
            Q := B[(R + K * Dr) * NCol + C + K * Dc];
            If Q = P Then Inc(N) Else If Q <> 0 Then Inc(M);
          End;
          V := V + Window4(N, M);
        End;
      End;
  Eval := V;
End;

Function Search(Var B : TBd; P, Depth, Alpha, Beta, Ply : LongInt) : LongInt;
Var I, C, R, V, Best, Any : LongInt;
Begin
  If Depth <= 0 Then
  Begin
    Search := Eval(B, P);
    Exit;
  End;
  Best := -Inf; Any := 0;
  For I := 0 To NCol - 1 Do
  Begin
    C := Order[I];
    R := DropRow(B, C);
    If R >= 0 Then
    Begin
      Any := 1;
      B[R * NCol + C] := P;
      If Wins4(B, R, C) Then V := Inf - Ply
      Else V := -Search(B, Opp(P), Depth - 1, -Beta, -Alpha, Ply + 1);
      B[R * NCol + C] := 0;
      If V > Best Then Best := V;
      If V > Alpha Then Alpha := V;
      If Alpha >= Beta Then
      Begin
        Search := Best;
        Exit;
      End;
    End;
  End;
  If Any = 0 Then Best := 0;                    { grille pleine : nulle }
  Search := Best;
End;

{ Recherche du meilleur coup, decoupee en petits pas (demande 197) : PM
  n'est pas preemptif, et une recherche Difficile (7 demi-coups) pouvait
  bloquer le bureau plusieurs secondes. C'est l'alpha-beta de Search,
  deroule avec une pile explicite (un cadre par demi-coup : joueur,
  profondeur, fenetre, meilleure valeur, colonne en cours), qu'on peut
  donc arreter et reprendre n'importe ou : BcStep avance de 64 noeuds au
  plus, et la minuterie lui laisse 40 ms par tic. Le resultat est
  exactement celui de l'ancienne recherche d'un seul tenant (memes
  valeurs, meme hasard, dans le meme ordre : essai /TEST 6). BcStep rend
  True quand la colonne choisie est dans BcBestC. }

Const
  MaxPly = 9;

Var
  BcT : TBd;
  BcP, BcDepth, BcI, BcR, BcC, BcBest, BcBestC, BcWait, BcL, BcRet, BcSteps : LongInt;
  FP, FDep, FAl, FBe, FBest, FAny, FI, FC, FR, FWait : Array[0..MaxPly] Of LongInt;
  Searching : LongInt;                           { recherche de l'ordinateur en cours (par la minuterie) }

{ heure en centiemes de seconde }
Function Hund : LongInt;
Var D : Array[0..15] Of Byte;
Begin
  FillChar(D, SizeOf(D), 0);
  Dummy := DosGetDateTime(LongInt(@D));
  Hund := ((D[0] * 60 + D[1]) * 60 + D[2]) * 100 + D[3];
End;

Procedure BcBegin(P : LongInt);
Begin
  Case Level Of
    0 : BcDepth := 2;
    2 : BcDepth := 7;
  Else
    BcDepth := 5;
  End;
  BcT := Bd; BcP := P;
  BcBest := -2000000000; BcBestC := -1;   { (l'ancien -Inf - 10 laissait la colonne a -1 si tout perdait) }
  BcI := 0; BcWait := 0; BcL := 0; BcSteps := 0;
End;

{ fin de l'evaluation de la colonne BcC (valeur V pour BcP) }
Procedure BcRoot(V : LongInt);
Begin
  BcT[BcR * NCol + BcC] := 0;
  If Level = 0 Then V := V + Rnd(40)
  Else V := V * 4 + Rnd(4);
  If V > BcBest Then
  Begin
    BcBest := V; BcBestC := BcC;
  End;
  Inc(BcI);
End;

{ entree dans Search(BcT, P, Dep, Al, Be, L) : un cadre de plus (True),
  ou la valeur tout de suite dans BcRet (feuille : False) }
Function BcEnter(L, P, Dep, Al, Be : LongInt) : Boolean;
Begin
  If Dep <= 0 Then
  Begin
    BcRet := Eval(BcT, P);
    BcEnter := False;
    Exit;
  End;
  FP[L] := P; FDep[L] := Dep; FAl[L] := Al; FBe[L] := Be; FBest[L] := -Inf; FAny[L] := 0; FI[L] := 0;
  FWait[L] := 0;
  BcL := L;
  BcEnter := True;
End;

{ valeur V d'un coup du cadre L ; True : coupure alpha-beta }
Function BcTake(L, V : LongInt) : Boolean;
Begin
  If V > FBest[L] Then FBest[L] := V;
  If V > FAl[L] Then FAl[L] := V;
  BcTake := FAl[L] >= FBe[L];
End;

{ fin du cadre L : sa valeur remonte au cadre du dessous }
Procedure BcLeave(L : LongInt);
Begin
  If FAny[L] = 0 Then BcRet := 0 Else BcRet := FBest[L];   { grille pleine : nulle }
  BcL := L - 1;
End;

Function BcStep : Boolean;
Var N, C, R, V, L : LongInt;
Begin
  BcStep := False;
  Inc(BcSteps);
  For N := 1 To 64 Do
  Begin
    L := BcL;
    If L = 0 Then
    Begin
      If BcWait <> 0 Then
      Begin
        { valeur de la colonne BcC rendue par le cadre 1 }
        BcWait := 0;
        BcRoot(-BcRet);
      End
      Else
      Begin
        { colonne suivante de l'ordinateur }
        While (BcI < NCol) And (DropRow(BcT, Order[BcI]) < 0) Do Inc(BcI);
        If BcI >= NCol Then
        Begin
          BcStep := True;
          Exit;
        End;
        BcC := Order[BcI]; BcR := DropRow(BcT, BcC);
        BcT[BcR * NCol + BcC] := BcP;
        If Wins4(BcT, BcR, BcC) Then BcRoot(Inf)
        Else
        Begin
          BcWait := 1;
          Dummy := Ord(BcEnter(1, Opp(BcP), BcDepth - 1, -Inf - 1, Inf + 1));
        End;
      End;
    End
    Else If FWait[L] <> 0 Then
    Begin
      { valeur rendue par le cadre L + 1 (ou par une feuille) }
      FWait[L] := 0;
      V := -BcRet;
      BcT[FR[L] * NCol + FC[L]] := 0;
      Inc(FI[L]);
      If BcTake(L, V) Then BcLeave(L);
    End
    Else
    Begin
      While (FI[L] < NCol) And (DropRow(BcT, Order[FI[L]]) < 0) Do Inc(FI[L]);
      If FI[L] >= NCol Then BcLeave(L)
      Else
      Begin
        C := Order[FI[L]]; R := DropRow(BcT, C);
        FAny[L] := 1;
        BcT[R * NCol + C] := FP[L];
        If Wins4(BcT, R, C) Then
        Begin
          BcT[R * NCol + C] := 0;
          Inc(FI[L]);
          If BcTake(L, Inf - L) Then BcLeave(L);
        End
        Else
        Begin
          FC[L] := C; FR[L] := R; FWait[L] := 1;
          Dummy := Ord(BcEnter(L + 1, Opp(FP[L]), FDep[L] - 1, -FBe[L], -FAl[L]));
        End;
      End;
    End;
  End;
End;

{ recherche d'un seul tenant (conseil, essais) }
Function BestCol(P : LongInt) : LongInt;
Begin
  BcBegin(P);
  While Not BcStep Do;
  BestCol := BcBestC;
End;


{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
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
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;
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

{ texte agrandi deux fois (police du VGA) }
Procedure BigText(X, Y : LongInt; S : String; C, Bg : LongInt);
Var I, R, K, B, Run : LongInt;
Begin
  If FontH = 0 Then
  Begin
    OutTxt(X, Y + 8, S, C, Bg);
    Exit;
  End;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      K := 0;
      While K < 8 Do
        If (B And ($80 Shr K)) <> 0 Then
        Begin
          Run := K;
          While (K < 8) And ((B And ($80 Shr K)) <> 0) Do Inc(K);
          FBar(X + (I - 1) * 16 + Run * 2, Y + R * 2, X + (I - 1) * 16 + K * 2 - 1, Y + R * 2 + 1, C);
        End
        Else Inc(K);
    End;
End;

{ disque plein de rayon R centre en (X, Y) }
Procedure Disc(X, Y, R, C : LongInt);
Var Dy, W, Rr : LongInt;
Begin
  Rr := R * R + R;
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= Rr Do Inc(W);
    FBar(X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

{ ==================================================================== }
{ Dessin (Y vers le bas)                                                }
{ ==================================================================== }

Procedure Token(X, Y, P : LongInt);
Var C, Cd : LongInt;
Begin
  If P = PRouge Then
  Begin
    C := CLR_RED; Cd := CLR_DARKRED;
  End
  Else
  Begin
    C := CLR_YELLOW; Cd := CLR_BROWN;
  End;
  Disc(X, Y, TRad, Cd);
  Disc(X - 1, Y - 1, TRad - 2, C);
  Disc(X - 1, Y - 1, TRad - 7, Cd);
  Disc(X - 2, Y - 2, TRad - 8, C);
  FBar(X - 8, Y - 10, X - 5, Y - 8, CLR_WHITE);
End;

Procedure CellXY(Q : LongInt; Var X, Y : LongInt);
Begin
  X := BX0 + (Q Mod NCol) * Cs + Cs Div 2;
  Y := BY0 + (Q Div NCol) * Cs + Cs Div 2;
End;

Function IsWinCell(Q : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsWinCell := False;
  If Winner <= 0 Then Exit;
  For K := 0 To 3 Do If WinCells[K] = Q Then IsWinCell := True;
End;

{ une case de la grille (trou ou jeton) }
Procedure DrawCell(Q, P : LongInt);
Var X, Y : LongInt;
Begin
  CellXY(Q, X, Y);
  FBar(X - Cs Div 2, Y - Cs Div 2, X + Cs Div 2 - 1, Y + Cs Div 2 - 1, CLR_BLUE);
  Disc(X, Y, TRad + 2, CLR_DARKBLUE);
  If P = 0 Then Disc(X + 1, Y + 1, TRad, CLR_WHITE)
  Else
  Begin
    Disc(X + 1, Y + 1, TRad, CLR_WHITE);
    Token(X, Y, P);
  End;
  If IsWinCell(Q) Then
  Begin
    Disc(X, Y, 6, CLR_BLACK);
    Disc(X, Y, 4, CLR_WHITE);
  End;
End;

{ jeton au-dessus de la grille (colonne choisie) }
Procedure DrawPreview;
Var X : LongInt;
Begin
  FBar(BX0 - 4, 8, BX0 + NCol * Cs + 3, BY0 - 8, CLR_PALEGRAY);
  If (Over <> 0) Or IsCpu(Turn) Or (AnimCol >= 0) Then Exit;
  X := BX0 + SelCol * Cs + Cs Div 2;
  Token(X, 8 + TRad + 2, Turn);
  FBar(X - 4, BY0 - 14, X + 4, BY0 - 12, CLR_DARKGRAY);
  FBar(X - 2, BY0 - 11, X + 2, BY0 - 10, CLR_DARKGRAY);
End;

Procedure DrawBoard;
Var Q, K, X : LongInt;
Begin
  Edge(BX0 - 4, BY0 - 4, BX0 + NCol * Cs + 3, BY0 + NRow * Cs + 3, CLR_CYAN, CLR_DARKBLUE);
  Edge(BX0 - 3, BY0 - 3, BX0 + NCol * Cs + 2, BY0 + NRow * Cs + 2, CLR_CYAN, CLR_DARKBLUE);
  FBar(BX0 - 2, BY0 - 2, BX0 + NCol * Cs + 1, BY0 + NRow * Cs + 1, CLR_BLUE);
  For Q := 0 To NCell - 1 Do
    If (AnimCol >= 0) And (Q = AnimTo * NCol + AnimCol) Then DrawCell(Q, 0) Else DrawCell(Q, Bd[Q]);
  If AnimCol >= 0 Then
  Begin
    X := BX0 + AnimCol * Cs + Cs Div 2;
    If AnimRow >= 0 Then Token(X, BY0 + AnimRow * Cs + Cs Div 2, AnimP);
  End;
  For K := 0 To NCol - 1 Do
    OutTxt(BX0 + K * Cs + Cs Div 2 - 4, BY0 + NRow * Cs + 6, IStr(K + 1), CLR_DARKGRAY, CLR_PALEGRAY);
  DrawPreview;
End;

Procedure Button(X, Y, W, H : LongInt; S : String);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PlayerBox(Y, P : LongInt);
Var S : String;
Begin
  FBar(PnX, Y, PnX + PW - 1, Y + 53, CLR_WHITE);
  Edge(PnX, Y, PnX + PW - 1, Y + 53, CLR_DARKGRAY, CLR_WHITE);
  If (Turn = P) And (Over = 0) Then
  Begin
    Edge(PnX + 1, Y + 1, PnX + PW - 2, Y + 52, CLR_BLUE, CLR_BLUE);
    Edge(PnX + 2, Y + 2, PnX + PW - 3, Y + 51, CLR_BLUE, CLR_BLUE);
  End;
  Token(PnX + 28, Y + 27, P);
  S := PName(P);
  If Length(S) > 16 Then S := Copy(S, 1, 8);
  OutTxt(PnX + 56, Y + 6, S, CLR_BLACK, CLR_WHITE);
  OutTxt(PnX + 56, Y + 26, 'Victoires : ' + IStr(Wins[P]), CLR_DARKBLUE, CLR_WHITE);
End;

Procedure DrawPanel;
Var S : String;
Begin
  BigText(PnX + (PW - 11 * 16) Div 2, 10, 'PUISSANCE 4', CLR_DARKBLUE, CLR_PALEGRAY);
  PlayerBox(56, PRouge);
  PlayerBox(118, PJaune);
  OutTxt(PnX, 184, 'Parties nulles : ' + IStr(Wins[0]), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, 202, 'Jetons jou' + Chr(130) + 's : ' + IStr(NMoves), CLR_BLACK, CLR_PALEGRAY);
  If NetGame <> 0 Then
  Begin
    If Online <> 0 Then S := 'En ligne : ' Else S := 'Partie en ligne : ';
    If MyP = PRouge Then S := S + 'rouges' Else S := S + 'jaunes';
    OutTxt(PnX, 220, S, CLR_DARKRED, CLR_PALEGRAY);
  End
  Else If (Mode = 0) Or (Demo <> 0) Then
  Begin
    Case Level Of
      0 : S := 'Facile';
      2 : S := 'Difficile';
    Else
      S := 'Moyen';
    End;
    If Demo <> 0 Then OutTxt(PnX, 220, 'D' + Chr(130) + 'monstration (' + S + ')', CLR_DARKRED, CLR_PALEGRAY)
    Else OutTxt(PnX, 220, 'Niveau : ' + S, CLR_BLACK, CLR_PALEGRAY);
  End
  Else OutTxt(PnX, 220, 'Deux joueurs', CLR_BLACK, CLR_PALEGRAY);
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, 246, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, 246, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, 246, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
  Button(PnX, 300, PW, 30, 'Nouvelle partie');
  Button(PnX, 336, PW, 30, 'Annuler le coup');
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  DrawBoard;
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ dessin sans effacer (chute du jeton, jeton au-dessus de la grille) }
Procedure ShowAnim(Prev : LongInt);
Var X, Y : LongInt;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If Prev >= 0 Then DrawCell(Prev * NCol + AnimCol, Bd[Prev * NCol + AnimCol]);
  If AnimRow >= 0 Then
  Begin
    X := BX0 + AnimCol * Cs + Cs Div 2; Y := BY0 + AnimRow * Cs + Cs Div 2;
    Token(X, Y, AnimP);
  End;
  DrawPreview;
  Dummy := WinReleasePS(Hps);
End;

Procedure ShowPreview;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  DrawPreview;
  Dummy := WinReleasePS(Hps);
End;

{ ==================================================================== }
{ Partie                                                                }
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
Var K : LongInt;
Begin
  SetMark(CM_VSCPU, Mode = 0); SetMark(CM_TWO, Mode = 1);
  SetMark(CM_EASY, Level = 0); SetMark(CM_MEDIUM, Level = 1); SetMark(CM_HARD, Level = 2);
  SetMark(CM_CPUFIRST, CpuFirst <> 0);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Puissance 4 - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Puissance 4'));
End;

{ attente avant un coup de l'ordinateur, en tics de 50 ms }
Function CpuDelay : LongInt;
Begin
  If Demo <> 0 Then CpuDelay := DemoWaitMove Else CpuDelay := CpuWait;
End;

Procedure TurnMsg;
Begin
  If NetGame <> 0 Then
  Begin
    If Turn = MyP Then
    Begin
      Msg := 'En ligne contre ' + OppName + ' : ' + Chr(133) + ' vous de jouer (';
      If MyP = PRouge Then Msg := Msg + 'rouges).' Else Msg := Msg + 'jaunes).';
    End
    Else Msg := 'En ligne : au tour de ' + OppName + '...';
  End
  Else If Demo <> 0 Then
  Begin
    If Turn = PRouge Then Msg := 'rouges' Else Msg := 'jaunes';
    Msg := 'D' + Chr(130) + 'monstration : les ' + Msg + ' r' + Chr(130) + 'fl' + Chr(130) +
           'chissent... (clic ou touche : arr' + Chr(136) + 't)';
  End
  Else If IsCpu(Turn) Then Msg := 'L''ordinateur r' + Chr(130) + 'fl' + Chr(130) + 'chit...'
  Else If PadReady Then
  Begin
    If Mode = 0 Then Msg := 'A vous (rouges) : ' Else Msg := 'Au tour de ' + PName(Turn) + ' : ';
    Msg := Msg + 'croix ou stick (colonne), A ou bas (l' + Chr(131) + 'cher).';
  End
  Else If Mode = 0 Then Msg := 'A vous (rouges) : cliquez une colonne (ou fl' + Chr(138) + 'ches et Entr' + Chr(130) +
    'e).'
  Else Msg := 'Au tour de ' + PName(Turn) + '.';
End;

Procedure NewGame;
Var Q : LongInt;
Begin
  { une partie commencee : les jetons tombent de la grille }
  If NMoves > 0 Then PlaySnd(SN_EMPTY);
  For Q := 0 To NCell - 1 Do Bd[Q] := 0;
  NetGame := 0; NetPend := -1;
  If (CpuFirst <> 0) And (Mode = 0) Then Turn := PJaune Else Turn := PRouge;
  { demonstration : les deux couleurs commencent a tour de role }
  If (Demo <> 0) And Odd(DemoGames) Then Turn := PJaune;
  Over := 0; Winner := 0; NMoves := 0; SelCol := 3; AnimCol := -1; Thinking := 0; DemoWait := 0; Searching := 0;
  TurnMsg;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  Redraw;
End;

{ air de fin de partie selon le gagnant (0 : nulle) }
Function EndSnd(W : LongInt) : LongInt;
Begin
  If W = 0 Then EndSnd := SN_DRAW
  Else If NetGame <> 0 Then
  Begin
    If W = MyP Then EndSnd := SN_WIN Else EndSnd := SN_LOSE;
  End
  Else If (Mode = 0) And (Demo = 0) And (W = PJaune) Then EndSnd := SN_LOSE
  Else EndSnd := SN_WIN;
End;

Procedure GameOver;
Var S : String; R : LongInt;
Begin
  Over := 1;
  Inc(Wins[Winner]);
  If NetGame <> 0 Then
  Begin
    { partie en ligne : resultat au serveur (gagne, perdu ou nul) }
    If Winner = 0 Then
    Begin
      R := 2;
      S := 'Partie nulle contre ' + OppName + ' : la grille est pleine.';
    End
    Else If Winner = MyP Then
    Begin
      R := 1;
      S := 'Victoire en ligne contre ' + OppName + ' : quatre jetons align' + Chr(130) + 's !';
    End
    Else
    Begin
      R := 0;
      S := 'D' + Chr(130) + 'faite en ligne : ' + OppName + ' a align' + Chr(130) + ' quatre jetons.';
    End;
    NetEnd(NMoves, R);
    Msg := S + '  F2 : nouvelle partie.';
    Redraw;
    Dummy := Ask(S, 'Puissance 4 en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { partie perdue contre l'ordinateur : vibration plus longue }
  If (Winner = PJaune) And (Mode = 0) And (Demo = 0) Then PadRumble(70, 70, 8);
  If Winner = 0 Then S := 'Partie nulle : la grille est pleine.'
  Else If (Mode = 0) And (Demo = 0) Then
  Begin
    If Winner = PRouge Then S := 'Bravo, vous avez align' + Chr(130) + ' quatre jetons !'
    Else S := 'L''ordinateur a align' + Chr(130) + ' quatre jetons.';
  End
  Else S := PName(Winner) + ' gagnent : quatre jetons align' + Chr(130) + 's !';
  Msg := S + '  F2 : nouvelle partie.';
  If Demo <> 0 Then
  Begin
    { demonstration : la partie suivante commence 4 s plus tard }
    Inc(DemoGames);
    Msg := 'D' + Chr(130) + 'monstration : ' + S + ' Autre partie...';
    DemoWait := DemoWaitGame;
    Redraw;
    Exit;
  End;
  If PadReady Or (TestMode <> 0) Then
  Begin
    { manette : pas de boite de message, A ou Start pour rejouer }
    Msg := S + '  A, Start ou F2 : nouvelle partie.';
    Redraw;
    Exit;
  End;
  Redraw;
  If Ask(S + Chr(10) + Chr(10) + 'Une nouvelle partie ?', 'Puissance 4', MB_YESNO Or MB_QUERY) = MBID_YES Then
    NewGame;
End;

{ fin de la chute : le jeton est pose }
Procedure Landed;
Var R, C, T : LongInt;
Begin
  C := AnimCol; R := AnimTo;
  Bd[R * NCol + C] := AnimP;
  Hist[NMoves] := C;
  Inc(NMoves);
  AnimCol := -1;
  { son : le jeton se pose et rebondit (la chute part du haut de la
    grille : R + 1 rangees) ; puis l'alignement et l'air de fin }
  T := LandAt(R, R + 1, 0);
  LastEnd := -1;
  If Wins4(Bd, R, C) Then
  Begin
    Winner := AnimP;
    FindWin(R, C);
    SndAt(SN_FOUR, 120, 256);
    LastEnd := EndSnd(Winner);
    SndAt(LastEnd, 120 + SndLen[SN_FOUR] * 1000 Div SndRate - 250, 256);
    SndFlush;
    GameOver;
    Exit;
  End;
  If NMoves = NCell Then
  Begin
    Winner := 0;
    LastEnd := SN_DRAW;
    SndAt(SN_DRAW, T + 60, 256);
    SndFlush;
    GameOver;
    Exit;
  End;
  SndFlush;
  Turn := Opp(Turn);
  TurnMsg;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  Redraw;
End;

{ joue dans la colonne C : le jeton tombe (minuterie) }
Procedure Play(C : LongInt);
Var R : LongInt;
Begin
  If (Over <> 0) Or (AnimCol >= 0) Or (C < 0) Or (C >= NCol) Then Exit;
  R := DropRow(Bd, C);
  If R < 0 Then
  Begin
    { colonne pleine : "toc" sur le bord, puis le refus }
    SndAt(SN_EDGE, 0, 256);
    Deny;
    Msg := 'Cette colonne est pleine.';
    Redraw;
    Exit;
  End;
  If (Online <> 0) And (Turn = MyP) Then
  Begin
    NetBuf[0] := Ord('M'); NetBuf[1] := NMoves And 255; NetBuf[2] := C;
    NetPut(3);
  End;
  If (NetGame = 0) Or (Turn = MyP) Then SelCol := C;
  AnimCol := C; AnimRow := -1; AnimTo := R; AnimP := Turn;
  PlaySnd(SN_SLIDE);
  ShowPreview;
End;

{ quelques pas de la recherche (40 ms au plus par tic de la minuterie,
  et 200 pas de 64 noeuds au plus) ; la colonne trouvee, le jeton tombe }
Procedure CpuSearch;
Var H0, H, N : LongInt; Done : Boolean;
Begin
  H0 := Hund; N := 0;
  Repeat
    Done := BcStep;
    Inc(N);
    H := Hund - H0;
    If H < 0 Then H := H + 8640000;
  Until Done Or (H >= 4) Or (N >= 200);
  If Not Done Then Exit;
  Searching := 0; Thinking := 0;
  If (Over <> 0) Or Not IsCpu(Turn) Then Exit;
  Play(BcBestC);
End;

Procedure CpuMove;
Begin
  Thinking := 0;
  If (Over <> 0) Or Not IsCpu(Turn) Then Exit;
  BcBegin(Turn);
  Searching := 1; Thinking := 1;
  CpuSearch;
End;

Procedure Undo;
Var C, R, N : LongInt;
Begin
  If NetGame <> 0 Then
  Begin
    Deny;
    Msg := 'Pas d''annulation dans une partie en ligne.';
    Redraw;
    Exit;
  End;
  If (NMoves = 0) Or (AnimCol >= 0) Or (Thinking <> 0) Then
  Begin
    Deny;
    Exit;
  End;
  { contre l'ordinateur : jusqu'au dernier jeton du joueur }
  If Over <> 0 Then Dec(Wins[Winner]);
  N := 0;
  Repeat
    Dec(NMoves);
    C := Hist[NMoves];
    R := DropRow(Bd, C) + 1;
    Turn := Bd[R * NCol + C];
    Bd[R * NCol + C] := 0;
    { un petit clic par jeton retire }
    SndAt(SN_PICK, N * 90, 256);
    Inc(N);
  Until (NMoves = 0) Or Not IsCpu(Turn);
  SndFlush;
  Over := 0; Winner := 0;
  TurnMsg;
  If IsCpu(Turn) Then Thinking := CpuDelay;
  Redraw;
End;

{ ==================================================================== }
{ Reglages : POWER4.INI, a cote de POWER4.EXE (sinon C:\)               }
{ ==================================================================== }

{ Le fichier est lu et ecrit par DosOpen / DosRead / DosWrite : sur le
  CD-ROM (lecture seule) l'ecriture echoue sans bruit et la lecture d'un
  fichier absent rend une erreur franche (reglages par defaut). }

Var
  IniPath : String;
  IniBuf : Array[0..1023] Of Byte;
  IniLen : LongInt;

Procedure IniPathSet;
Var S : String; K : LongInt;
Begin
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If K > 0 Then S := Copy(S, 1, K) Else S := 'C:\';
  IniPath := S + 'POWER4.INI';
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

Procedure SaveIni;
Var H, Act : LongInt;
Begin
  If TestMode <> 0 Then Exit;
  IniLen := 0;
  IniPut('[Puissance4]');
  IniPut('Mode=' + IStr(Mode));
  IniPut('Niveau=' + IStr(Level));
  IniPut('OrdinateurCommence=' + IStr(CpuFirst));
  IniPut('Son=' + IStr(SoundOn));
  IniPut('Manette=' + IStr(PadUse));
  IniPut('Vibrations=' + IStr(PadVib));
  IniPut('NumManette=' + IStr(PadIdx + 1));
  H := 0; Act := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then Exit;
  Dummy := DosWrite(H, LongInt(@IniBuf), IniLen, LongInt(@Act));
  Dummy := DosClose(H);
End;

Procedure IniLine(S : String);
Var Key : String; P, V, E, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Val(Copy(S, P + 1, 10), V, E);
  If E <> 0 Then Exit;
  If Key = 'MODE' Then Mode := Ord(V = 1)
  Else If Key = 'NIVEAU' Then Level := MaxL(0, MinL(V, 2))
  Else If Key = 'ORDINATEURCOMMENCE' Then CpuFirst := Ord(V <> 0)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxL(0, MinL(V - 1, 3));
End;

Procedure LoadIni;
Var H, Act, K : LongInt; S : String;
Begin
  H := 0; Act := 0; IniLen := 0;
  If DosOpen(Z(IniPath), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@IniBuf), SizeOf(IniBuf), LongInt(@IniLen)) <> 0 Then IniLen := 0;
  Dummy := DosClose(H);
  If (IniLen < 0) Or (IniLen > SizeOf(IniBuf)) Then IniLen := 0;
  S := '';
  For K := 0 To IniLen Do
    If (K = IniLen) Or (IniBuf[K] = 13) Or (IniBuf[K] = 10) Then
    Begin
      If S <> '' Then IniLine(S);
      S := '';
    End
    Else If Length(S) < 60 Then S := S + Chr(IniBuf[K]);
End;

Procedure SetLevel(L : LongInt);
Begin
  Level := L;
  SetMarks;
  SaveIni;
  Redraw;
End;

Procedure SetMode(M : LongInt);
Begin
  Mode := M;
  SetMarks;
  SaveIni;
  NewGame;
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur joue les deux couleurs                   }
{ ==================================================================== }

Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  AnimCol := -1;
  SaveWins := Wins;
  Demo := 1; DemoGames := 0; PadRepD := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie dans le mode choisi (scores d'avant la demonstration) }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0;
  AnimCol := -1;
  Wins := SaveWins;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ ==================================================================== }
{ Manette : etat, choix                                                 }
{ ==================================================================== }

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

{ nom de la manette choisie, entre parentheses, ou rien }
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

{ Manette -> Etat de la manette... }
Procedure PadStatus;
Var R, N, Cn : LongInt;
Begin
  LClr;
  If GpMod = 0 Then
  Begin
    LAdd('GAMEPAD.DLL est introuvable : la manette de jeu n''est pas utilisable. Le jeu se joue ' + Chr(133) +
         ' la souris et au clavier.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PadOk = 0 Then
  Begin
    If PadErr = -1000 Then LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais il lui manque des fonctions ' +
                               '(GpOpen, GpPoll ou GpClose).')
    Else LAdd('GAMEPAD.DLL est charg' + Chr(130) + 'e, mais GpOpen a ' + Chr(130) + 'chou' + Chr(130) +
              ' (code ' + IStr(PadErr) + ') : pas de contr' + Chr(147) + 'leur USB utilisable.');
    Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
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
    If GpZStr(128) <> '' Then LAdd('Fabricant : ' + GpZStr(128) + Chr(10));
    LAdd('Protocole : ' + GpZStr(320) + Chr(10));
    LAdd('Identifiant USB : ' + Hex4(RdL(LongInt(@GpInf))) + ':' + Hex4(RdL(LongInt(@GpInf) + 4)));
    If RdL(LongInt(@GpInf) + 64) <> 0 Then LAdd(' ; vibreur : oui' + Chr(10)) Else LAdd(' ; vibreur : non' + Chr(10));
    LAdd('Contr' + Chr(147) + 'leur : ' + GpZStr(384) + ', port ' + IStr(RdL(LongInt(@GpInf) + 20)) + Chr(10));
  End;
  LAdd(Chr(10) + 'Manettes connues : ' + IStr(N));
  If FnHosts <> 0 Then LAdd(' ; contr' + Chr(147) + 'leurs USB : ' + IStr(GpCall(FnHosts, 0, 0, 0)));
  LAdd('.');
  Dummy := LMsgBox(Chr(144) + 'tat de la manette', MB_OK Or MB_INFORMATION);
End;

{ changement de manette ou arret : on repart sans etat ni vibration }
Procedure PadReset;
Begin
  PadQuiet;
  PadConn := 0; PadPrev := 0; PadRepD := 0; PadRepT := 0; PadDir := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquer une colonne (le jeton suit la souris au-dessus de la grille) ; boutons du panneau ' +
       '(Nouvelle partie, Annuler le coup).' + Chr(10) + Chr(10));
  LAdd('Clavier : fl' + Chr(138) + 'ches gauche et droite (colonne), D' + Chr(130) + 'but et Fin (premi' +
       Chr(138) + 're, derni' + Chr(138) + 're colonne), Entr' + Chr(130) + 'e, Espace ou fl' + Chr(138) +
       'che bas (l' + Chr(131) + 'cher le jeton), 1 ' + Chr(133) + ' 7 (colonne), ');
  LAdd('C (conseil), Ctrl+Z (annuler), D (d' + Chr(130) + 'monstration), F2, F1.' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (colonne), A ou bas ' +
       '(l' + Chr(131) + 'cher le jeton), X (conseil), B (colonne du milieu), Y (annuler le coup), LB et RB ' +
       '(premi' + Chr(138) + 're, derni' + Chr(138) + 're colonne), ');
  LAdd('Start (nouvelle partie), Affichage (d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue les deux couleurs, un jeton environ ' +
       'toutes les 1,1 s ; une autre partie suit la fin. Un clic, une touche, un bouton de la manette ou le ' +
       'menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Puissance 4 - Commandes', MB_OK Or MB_INFORMATION);
End;

{ --- jeu en ligne : partie, reception, abandon --- }

{ la partie en ligne s'arrete sans resultat (connexion perdue, paquet
  incoherent) }
Procedure NetStop(Why : String);
Begin
  NetEnd(0, -1);
  If Over = 0 Then Over := 1;
  NetPend := -1;
  Msg := Why + '  F2 : nouvelle partie.';
  Redraw;
End;

{ victoire par forfait (l'adversaire abandonne ou quitte) }
Procedure NetForfeit(Why : String);
Var S : String;
Begin
  If Over <> 0 Then
  Begin
    NetEnd(0, -1);
    Exit;
  End;
  Over := 1; Winner := MyP; AnimCol := -1; NetPend := -1;
  Inc(Wins[Winner]);
  NetEnd(NMoves, 1);
  S := 'Victoire en ligne par forfait : ' + Why;
  Msg := S + '  F2 : nouvelle partie.';
  Redraw;
  Dummy := Ask(S, 'Puissance 4 en ligne', MB_OK Or MB_INFORMATION);
End;

{ abandon demande par le joueur (Nouvelle partie, mode, fermeture) ;
  True : la partie en ligne est finie, on peut continuer }
Function NetQuit(AskIt : Boolean) : Boolean;
Begin
  NetQuit := True;
  If NetGame = 0 Then Exit;
  If (Online <> 0) And (Over = 0) Then
  Begin
    If AskIt Then
      If Ask('Abandonner la partie en ligne contre ' + OppName + ' ? Elle sera perdue.', 'Puissance 4 en ligne',
             MB_YESNO Or MB_QUERY) <> MBID_YES Then
      Begin
        NetQuit := False;
        Exit;
      End;
    If (Online <> 0) And (Over = 0) Then
    Begin
      NetBuf[0] := Ord('O');
      NetPut(1);
      Inc(Wins[Opp(MyP)]);
      NetEnd(NMoves, 0);
    End;
  End;
  NetEnd(0, -1);
  NetGame := 0;
End;

{ coup recu en attente : joue quand la chute precedente est finie }
Procedure NetApply;
Var C, N : LongInt;
Begin
  C := NetPend; N := NetPendNo;
  NetPend := -1;
  If Over <> 0 Then Exit;
  If (Turn = MyP) Or (N <> (NMoves And 255)) Or (C < 0) Or (C >= NCol) Then
  Begin
    NetStop('Coup incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de ' + OppName + ' : partie arr' + Chr(136) + 't' +
            Chr(130) + 'e.');
    Exit;
  End;
  If DropRow(Bd, C) < 0 Then
  Begin
    NetStop(OppName + ' a jou' + Chr(130) + ' dans une colonne pleine : partie arr' + Chr(136) + 't' + Chr(130) +
            'e.');
    Exit;
  End;
  Play(C);
End;

Procedure NetRecv(Var B : TNetBuf; N : LongInt);
Begin
  Case Chr(B[0]) Of
    'M' :
      If N >= 3 Then
      Begin
        If NetPend >= 0 Then
        Begin
          NetStop('Deux coups re' + Chr(135) + 'us de ' + OppName + ' : partie arr' + Chr(136) + 't' + Chr(130) +
                  'e.');
          Exit;
        End;
        NetPend := B[2]; NetPendNo := B[1];
      End;
    'O' : NetForfeit(OppName + ' abandonne la partie.');
  End;
End;

{ trames recues (16 au plus par tic) ; l'appel ne bloque jamais }
Procedure NetPoll;
Var T, K : LongInt; Inf : Array[0..1] Of LongInt; B : TNetBuf;
Begin
  For K := 1 To 16 Do
  Begin
    If Online = 0 Then Exit;
    Inf[0] := 0; Inf[1] := -1;
    T := NetCall(FnNext, NetH, LongInt(@B), 1024, LongInt(@Inf));
    If T = 0 Then Exit;
    If T < 0 Then
    Begin
      NetStop('Connexion au serveur de jeux perdue : partie arr' + Chr(136) + 't' + Chr(130) + 'e.');
      Exit;
    End;
    If (T = NET_DATA) And (Inf[0] >= 1) Then NetRecv(B, Inf[0])
    Else If T = NET_PEERLEFT Then
    Begin
      { le dernier coup de l'adversaire (gagnant) peut arriver juste avant :
        le forfait n'est compte qu'apres l'avoir joue }
      NetGone := 1;
      Exit;
    End;
  End;
End;

{ Partie -> Jouer en ligne... }
Procedure NetStart;
Begin
  If (NetGame <> 0) And (Online <> 0) And (Over = 0) Then
  Begin
    Deny;
    Exit;
  End;
  If AnimCol >= 0 Then Exit;
  Dummy := NetQuit(False);
  If Not NetOpen('POWER4', 'Puissance 4') Then
  Begin
    Msg := 'Partie en ligne annul' + Chr(130) + 'e.';
    Redraw;
    Exit;
  End;
  If Demo <> 0 Then
  Begin
    Demo := 0;
    Wins := SaveWins;
  End;
  SetMarks;
  SetTitle;
  NewGame;
  NetGame := 1;
  If NetSlot = 0 Then MyP := PRouge Else MyP := PJaune;
  Turn := PRouge; Thinking := 0; Over := 0;
  TurnMsg;
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons et
    Quitter) ; Nouvelle partie et Annuler s'arretent la }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then
  Begin
    StopDemo;
    If (Id = CM_NEW) Or (Id = CM_UNDO) Then Exit;
  End;
  If (NetGame <> 0) And ((Id = CM_NEW) Or (Id = CM_CPUFIRST) Or (Id = CM_VSCPU) Or (Id = CM_TWO) Or
                         (Id = CM_DEMO)) Then
    If Not NetQuit(True) Then Exit;
  Case Id Of
    CM_ONLINE : NetStart;
    CM_NEW : NewGame;
    CM_UNDO : Undo;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_CPUFIRST : Begin CpuFirst := 1 - CpuFirst; SetMarks; SaveIni; NewGame; End;
    CM_VSCPU : SetMode(0);
    CM_TWO : SetMode(1);
    CM_EASY : SetLevel(0);
    CM_MEDIUM : SetLevel(1);
    CM_HARD : SetLevel(2);
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_PADUSE :
      If PadOk <> 0 Then
      Begin
        PadReset;
        PadUse := 1 - PadUse;
        If PadUse <> 0 Then Msg := 'Manette de jeu activ' + Chr(130) + 'e.'
        Else Msg := 'Manette de jeu d' + Chr(130) + 'sactiv' + Chr(130) + 'e.';
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADVIB :
      Begin
        PadVib := 1 - PadVib;
        PadQuiet;
        SetMarks;
        SaveIni;
      End;
    CM_PAD1, CM_PAD2, CM_PAD3, CM_PAD4 :
      If PadIdx <> Id - CM_PAD1 Then
      Begin
        PadReset;
        PadIdx := Id - CM_PAD1;
        Msg := 'Manette ' + IStr(PadIdx + 1) + ' choisie.';
        SetMarks;
        SaveIni;
        Redraw;
      End;
    CM_PADINFO : PadStatus;
    CM_KEYS : ShowKeys;
    CM_RULES :
      Begin
        LClr;
        LAdd('Alignez quatre jetons de votre couleur (horizontale, verticale ou diagonale) sur la grille de ' +
             '7 colonnes et 6 rang' + Chr(130) + 'es. Chaque jeton tombe au plus bas de la colonne choisie. ');
        LAdd('Grille pleine sans alignement : partie nulle. Les rouges commencent (menu Partie : ' +
             'l''ordinateur peut commencer).' + Chr(10) + Chr(10));
        LAdd('Souris : cliquer une colonne. Clavier : fl' + Chr(138) + 'ches gauche et droite, Entr' + Chr(130) +
             'e, Espace ou fl' + Chr(138) + 'che bas (jouer), 1 ' + Chr(133) + ' 7 (colonne), Ctrl+Z (annuler), ' +
             'F2 (nouvelle partie), D (d' + Chr(130) + 'monstration).' + Chr(10));
        LAdd('Manette : croix ou stick (colonne), A ou bas (l' + Chr(131) + 'cher), X (conseil), Y (annuler). ' +
             'D' + Chr(130) + 'tails : Aide, Commandes.' + Chr(10) + Chr(10));
        LAdd('Sons : jeton qui tombe et rebondit, colonne pleine, alignement de quatre, fin de partie (menu ' +
             'Partie, Sons).');
        Dummy := LMsgBox('Puissance 4 - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT : Dummy := Ask('Puissance 4 pour OS/2-0 (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'POWER4.PAS de 7iles : contre l''ordinateur (alpha-b' + Chr(130) + 'ta) ou ' + Chr(133) +
                            ' deux joueurs ; sons, manette de jeu et d' + Chr(130) + 'monstration.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' +
                            Chr(130) + ' par OS2PC.', 'A propos de Puissance 4', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Function ColAt(X : LongInt) : LongInt;
Begin
  ColAt := -1;
  If (X >= BX0) And (X < BX0 + NCol * Cs) Then ColAt := (X - BX0) Div Cs;
End;

Function Human : Boolean;
Begin
  Human := (Over = 0) And Not IsCpu(Turn) And (AnimCol < 0) And (Thinking = 0) And
           ((NetGame = 0) Or ((Online <> 0) And (Turn = MyP)));
End;

Procedure Click(Mx, My : LongInt);
Var X, Y, C : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  C := ColAt(X);
  If (C >= 0) And (Y < BY0 + NRow * Cs) Then
  Begin
    If Human Then Play(C);
    Exit;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 300) And (Y < 330) Then Command(CM_NEW)
    Else If (Y >= 336) And (Y < 366) Then Undo;
  End;
End;

{ ==================================================================== }
{ Curseur de colonne (clavier, manette)                                 }
{ ==================================================================== }

{ le jeton au-dessus de la grille va a la colonne C }
Procedure SetCol(C : LongInt);
Begin
  If C < 0 Then C := 0;
  If C > NCol - 1 Then C := NCol - 1;
  If C = SelCol Then Exit;
  SelCol := C;
  ShowPreview;
End;

{ A, Entree, bas : lacher le jeton ; fin de partie : nouvelle partie }
Procedure CurDrop;
Begin
  If (Over <> 0) And (AnimCol < 0) Then
  Begin
    Command(CM_NEW);
    Exit;
  End;
  If Human Then Play(SelCol) Else Deny;
End;

{ X, C : conseil, le jeton va a la colonne que jouerait l'ordinateur
  (au niveau choisi) ; pas en ligne }
Procedure Hint;
Var C : LongInt;
Begin
  If (NetGame <> 0) Or Not Human Then
  Begin
    Deny;
    Exit;
  End;
  C := BestCol(Turn);
  If C < 0 Then Exit;
  SetCol(C);
  Msg := 'Conseil : la colonne ' + IStr(C + 1) + '.';
  Redraw;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> curseur et commandes ; appele a chaque tic par PadPoll
  (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir, Nd, H : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Or (LX < -PadStick) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Or (LX > PadStick) Then Dir := Dir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (LY > PadStick) Then Dir := Dir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Or (LY < -PadStick) Then Dir := Dir Or 8;
  Nd := Dir And Not PadDir;
  PadDir := Dir;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If Demo <> 0 Then
  Begin
    If (Nw <> 0) Or (Nd <> 0) Then
    Begin
      StopDemo;
      PadRepD := Dir And 3; PadRepT := PadRep1;
    End;
    Exit;
  End;
  { gauche, droite : colonne, tout de suite puis repetition }
  H := Dir And 3;
  If (H = 0) Or (H = 3) Then PadRepD := 0
  Else If H <> PadRepD Then
  Begin
    PadRepD := H; PadRepT := PadRep1;
    If H = 1 Then SetCol(SelCol - 1) Else SetCol(SelCol + 1);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      If H = 1 Then SetCol(SelCol - 1) Else SetCol(SelCol + 1);
    End;
  End;
  { bas (a l'appui) : lacher le jeton }
  If (Nd And 8) <> 0 Then
  Begin
    CurDrop;
    Exit;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then Command(CM_NEW)
  Else If (Nw And GB_VIEW) <> 0 Then Command(CM_DEMO)
  Else If (Nw And GB_A) <> 0 Then CurDrop
  Else If (Nw And GB_X) <> 0 Then Hint
  Else If (Nw And GB_B) <> 0 Then SetCol(3)
  Else If (Nw And GB_Y) <> 0 Then Undo
  Else If (Nw And GB_LB) <> 0 Then SetCol(0)
  Else If (Nw And GB_RB) <> 0 Then SetCol(NCol - 1);
End;

Procedure PadPoll;
Var R, Cn : LongInt;
Begin
  If (PadOk = 0) Or (PadUse = 0) Then Exit;
  If RumbleT > 0 Then
  Begin
    Dec(RumbleT);
    If RumbleT = 0 Then Dummy := GpCall(FnRumble, PadIdx, 0, 0);
  End;
  FillChar(GpSt, SizeOf(GpSt), 0);
  R := GpCall(FnPoll, PadIdx, LongInt(@GpSt), 0);
  If (R = 0) And (GpSt[0] = 1) Then Cn := 1 Else Cn := 0;
  { branchement, debranchement }
  If Cn <> PadConn Then
  Begin
    PadConn := Cn; PadRepD := 0; PadDir := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Redraw;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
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
  { une touche arrete la demonstration (Alt reste aux menus) }
  If Demo <> 0 Then
  Begin
    If (Fl And KC_ALT) <> 0 Then KeyChar := False Else StopDemo;
    Exit;
  End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 26) Or (Ch = Ord('z')) Or (Ch = Ord('Z')) Then Undo Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_LEFT Then Begin SetCol(SelCol - 1); Exit; End;
    If Vk = VK_RIGHT Then Begin SetCol(SelCol + 1); Exit; End;
    If Vk = VK_HOME Then Begin SetCol(0); Exit; End;
    If Vk = VK_END Then Begin SetCol(NCol - 1); Exit; End;
    If (Vk = VK_DOWN) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Or (Vk = VK_SPACE) Then
    Begin
      If Human Then Play(SelCol);
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) And ((Fl And KC_ALT) = 0) Then
  Begin
    If (Ch >= 49) And (Ch <= 55) Then
    Begin
      If Human Then Play(Ch - 49);
      Exit;
    End;
    If Ch = 32 Then
    Begin
      If Human Then Play(SelCol);
      Exit;
    End;
    If (Ch = 68) Or (Ch = 100) Then Begin Command(CM_DEMO); Exit; End;     { D : demonstration }
    If (Ch = 67) Or (Ch = 99) Then Begin Hint; Exit; End;                  { C : conseil }
  End;
  KeyChar := False;
End;

{ tic de la minuterie (50 ms) : sons, manette, reseau, chute du jeton,
  demonstration, coup de l'ordinateur ; rien tant qu'une boite de
  message est ouverte }
Procedure TimerTick;
Var Prev : LongInt;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  If InDlg > 0 Then Exit;
  PadPoll;
  If InDlg > 0 Then Exit;
  If Online <> 0 Then NetPoll;
  If Over <> 0 Then
  Begin
    If (Demo <> 0) And (DemoWait > 0) Then
    Begin
      Dec(DemoWait);
      If DemoWait = 0 Then NewGame;
    End;
    Exit;
  End;
  If AnimCol >= 0 Then
  Begin
    Prev := AnimRow;
    Inc(AnimRow);
    If AnimRow >= AnimTo Then
    Begin
      AnimRow := AnimTo;
      ShowAnim(Prev);
      Landed;
    End
    Else ShowAnim(Prev);
    Exit;
  End;
  If NetPend >= 0 Then
  Begin
    NetApply;
    Exit;
  End;
  If (NetGone <> 0) And (Online <> 0) Then
  Begin
    NetGone := 0;
    NetForfeit(OppName + ' a quitt' + Chr(130) + ' la partie.');
    Exit;
  End;
  If Searching <> 0 Then
  Begin
    CpuSearch;
    Exit;
  End;
  If Thinking > 0 Then
  Begin
    { attente : le coup precedent reste affiche }
    Dec(Thinking);
    If Thinking = 0 Then
    Begin
      Thinking := 1;
      CpuMove;
    End;
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; C : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_MOUSEMOVE :
      Begin
        C := ColAt(S16(Mp1));
        If (C >= 0) And (C <> SelCol) And Human Then
        Begin
          SelCol := C;
          ShowPreview;
        End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        Dummy := NetQuit(False);
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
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
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

{ police 8 x 16 du VGA (VIOCALLS) pour les textes agrandis }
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
{ Essais (/TEST) : sans fenetre, resultat sur COM1                      }
{ ==================================================================== }

Var
  TOk, TBad, TN : LongInt;

Procedure Bad(S : String);
Begin
  Inc(TBad);
  ComLog('  erreur : ' + S);
End;

Procedure Verdict(S : String);
Begin
  Inc(TN);
  If TBad = 0 Then
  Begin
    Inc(TOk);
    ComLog('TEST' + IStr(TN) + ' OK ' + S);
  End
  Else ComLog('TEST' + IStr(TN) + ' ECHEC ' + S + ' (' + IStr(TBad) + ' erreurs)');
  TBad := 0;
End;

{ amplitude la plus forte du son N (ecart a 128) }
Function SndPeak(N : LongInt) : LongInt;
Var K, Pk, V : LongInt;
Begin
  Pk := 0;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    V := Abs(SndBuf[SndOfs[N] + K] - 128);
    If V > Pk Then Pk := V;
  End;
  SndPeak := Pk;
End;

{ energie moyenne du dernier melange entre A et B ms }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base, I1, I2 : LongInt;
Begin
  I1 := A * SndRate Div 1000; I2 := B * SndRate Div 1000;
  If I2 > LiveLen Then I2 := LiveLen;
  Base := LiveCur * LiveMax; S := 0;
  For K := I1 To I2 - 1 Do S := S + Abs(LiveOut[Base + K] - 128);
  If I2 > I1 Then MixEnergy := S Div (I2 - I1) Else MixEnergy := 0;
End;

{ melange vide (rien ne joue) }
Procedure LiveReset;
Var K : LongInt;
Begin
  For K := 0 To LiveMax - 1 Do Live[K] := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveLen := 0; LivePeak := 0;
End;

Procedure Pad(B, Hat, LX, LY : LongInt);
Begin
  PadApply(B, Hat, LX, LY);
End;

{ appui puis relache d'un bouton }
Procedure Press(B : LongInt);
Begin
  PadApply(B, -1, 0, 0);
  PadApply(0, -1, 0, 0);
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do TimerTick;
End;

Procedure Key(Fl, Vk, Ch : LongInt);
Begin
  Dummy := Ord(KeyChar(Fl, (Vk Shl 16) Or Ch));
End;

{ nombre de jetons poses entendus (claquements, rebonds compris) }
Function LandSnd : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 5 Do N := N + SndCount[SN_LAND + K];
  LandSnd := N;
End;

{ attend la fin de la recherche et de la chute en cours }
Procedure Fall;
Var K : LongInt;
Begin
  K := 0;
  While ((AnimCol >= 0) Or (Searching <> 0)) And (K < 400) Do
  Begin
    TimerTick;
    Inc(K);
  End;
End;

{ partie de demonstration complete au niveau L ; rend le nombre de tics }
Function DemoGame(L : LongInt; Var Moves, Gap, Mute, Slow : LongInt) : LongInt;
Var T, Last, G0, S0, N0, Q, NR, NJ, H0 : LongInt;
Begin
  Level := L;
  Demo := 0; StartDemo;
  T := 0; Moves := 0; Gap := -1; Last := -1; Mute := 0; Slow := 0;
  G0 := DemoGames;
  While (DemoGames = G0) And (T < 20000) Do
  Begin
    S0 := LandSnd; N0 := NMoves; H0 := Hund;
    TimerTick; Inc(T);
    H0 := Hund - H0;
    If H0 < 0 Then H0 := H0 + 8640000;
    If H0 > Slow Then Slow := H0;
    If NMoves <> N0 Then
    Begin
      { un jeton pose : ecart avec le precedent, son entendu }
      If Last >= 0 Then
        If (Gap < 0) Or (T - Last < Gap) Then Gap := T - Last;
      Last := T;
      Inc(Moves);
      If LandSnd = S0 Then Inc(Mute);
      NR := 0; NJ := 0;
      For Q := 0 To NCell - 1 Do
      Begin
        If Bd[Q] = PRouge Then Inc(NR);
        If Bd[Q] = PJaune Then Inc(NJ);
        { pas de jeton en l'air }
        If (Bd[Q] <> 0) And (Q < NCell - NCol) Then
          If Bd[Q + NCol] = 0 Then
          Begin
            Bad('jeton en l''air en ' + IStr(Q));
            T := 20000;
          End;
      End;
      If (Abs(NR - NJ) > 1) Or (NR + NJ <> NMoves) Then
      Begin
        Bad('jetons : ' + IStr(NR) + ' rouges, ' + IStr(NJ) + ' jaunes');
        T := 20000;
      End;
    End;
  End;
  DemoGame := T;
End;

{ l'ancienne recherche d'un seul tenant (reference des essais) }
Function RefBestCol(P : LongInt) : LongInt;
Var I, C, R, V, Best, BestC, Depth : LongInt; T : TBd;
Begin
  Case Level Of
    0 : Depth := 2;
    2 : Depth := 7;
  Else
    Depth := 5;
  End;
  T := Bd;
  Best := -2000000000; BestC := -1;
  For I := 0 To NCol - 1 Do
  Begin
    C := Order[I];
    R := DropRow(T, C);
    If R >= 0 Then
    Begin
      T[R * NCol + C] := P;
      If Wins4(T, R, C) Then V := Inf
      Else V := -Search(T, Opp(P), Depth - 1, -Inf - 1, Inf + 1, 1);
      T[R * NCol + C] := 0;
      If Level = 0 Then V := V + Rnd(40)
      Else V := V * 4 + Rnd(4);
      If V > Best Then
      Begin
        Best := V; BestC := C;
      End;
    End;
  End;
  RefBestCol := BestC;
End;

Procedure RunTests;
Var K, T, E, E1, E2, E3, S0, D0, L0, Moves, Gap, Mute, Slow, N0, C, H : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('POWER4 /TEST : Puissance 4 (sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0; Demo := 0; Mode := 0; Level := 1; CpuFirst := 0; SoundOn := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; jeton pose et rebonds selon la
    hauteur ; alignement + air de fin }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes jeton (haut, fond) ' + IStr(SndPeak(SN_LAND)) + ', ' +
         IStr(SndPeak(SN_LAND + 5)) + ', lache ' + IStr(SndPeak(SN_SLIDE)) + ', bord ' + IStr(SndPeak(SN_EDGE)) +
         ', alignement ' + IStr(SndPeak(SN_FOUR)) + ', victoire ' + IStr(SndPeak(SN_WIN)) + ', defaite ' +
         IStr(SndPeak(SN_LOSE)) + ', nulle ' + IStr(SndPeak(SN_DRAW)) + ', grille videe ' + IStr(SndPeak(SN_EMPTY)));
  { chute de 6 rangees : claquement fort et trois rebonds (117, 187, 229 ms) }
  LiveReset;
  T := LandAt(5, 6, 0); SndFlush;
  E := MixEnergy(0, 30); E1 := MixEnergy(117, 140); E2 := MixEnergy(187, 210); E3 := MixEnergy(100, 115);
  ComLog('  chute de 6 rangees : ' + IStr(LastBounces) + ' rebonds, volume ' + IStr(LastLandVol) + ', ' + IStr(T) +
         ' ms ; energie choc ' + IStr(E) + ', rebond 1 ' + IStr(E1) + ', rebond 2 ' + IStr(E2) + ', entre les deux ' +
         IStr(E3));
  If LastBounces <> 3 Then Bad('chute haute : ' + IStr(LastBounces) + ' rebonds');
  If Not ((E > E1) And (E1 > E2) And (E2 > E3)) Then Bad('rebonds de la chute haute mal places ou muets');
  L0 := E;
  { chute d'une rangee : claquement plus faible et un rebond (57 ms) }
  LiveReset;
  T := LandAt(0, 1, 0); SndFlush;
  E := MixEnergy(0, 30); E1 := MixEnergy(57, 80);
  ComLog('  chute d''une rangee : ' + IStr(LastBounces) + ' rebond, volume ' + IStr(LastLandVol) + ', ' + IStr(T) +
         ' ms ; energie choc ' + IStr(E) + ', rebond ' + IStr(E1));
  If LastBounces <> 1 Then Bad('chute courte : ' + IStr(LastBounces) + ' rebonds');
  If (E1 = 0) Or (E1 >= E) Then Bad('rebond de la chute courte');
  If E >= L0 * 2 Then Bad('la chute courte n''est pas plus douce');
  Verdict('sons (' + IStr(NSnd) + ' sons, chute et rebonds selon la hauteur)');

  { TEST2 : clavier, chute, coup de l'ordinateur, annuler, colonne pleine }
  PadOk := 0; NewGame;
  If (SelCol <> 3) Or (Turn <> PRouge) Or (Thinking <> 0) Then Bad('depart');
  Key(KC_VIRTUALKEY, VK_RIGHT, 0);
  If SelCol <> 4 Then Bad('fleche droite : ' + IStr(SelCol));
  Key(KC_VIRTUALKEY, VK_LEFT, 0);
  Key(KC_VIRTUALKEY, VK_LEFT, 0);
  If SelCol <> 2 Then Bad('fleche gauche : ' + IStr(SelCol));
  Key(KC_VIRTUALKEY, VK_HOME, 0);
  If SelCol <> 0 Then Bad('Debut : ' + IStr(SelCol));
  Key(KC_VIRTUALKEY, VK_LEFT, 0);
  If SelCol <> 0 Then Bad('fleche gauche au bord : ' + IStr(SelCol));
  Key(KC_VIRTUALKEY, VK_END, 0);
  If SelCol <> 6 Then Bad('Fin : ' + IStr(SelCol));
  S0 := SndCount[SN_SLIDE]; L0 := LandSnd;
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If (AnimCol <> 6) Or (AnimTo <> 5) Then Bad('Entree : pas de chute');
  If SndCount[SN_SLIDE] <> S0 + 1 Then Bad('son du jeton lache');
  Ticks(5);
  If NMoves <> 0 Then Bad('jeton pose trop tot');
  Ticks(1);
  If (NMoves <> 1) Or (Bd[5 * NCol + 6] <> PRouge) Then Bad('jeton non pose apres 6 tics');
  If LandSnd <> L0 + 4 Then Bad('chute de 6 rangees : ' + IStr(LandSnd - L0) + ' claquements au lieu de 4');
  If (Turn <> PJaune) Or (Thinking <> CpuWait) Then Bad('attente de l''ordinateur : ' + IStr(Thinking));
  Ticks(CpuWait);
  If (AnimCol < 0) And (Searching = 0) Then Bad('l''ordinateur n''a pas joue apres ' + IStr(CpuWait) + ' tics');
  Fall;
  If (NMoves <> 2) Or (Turn <> PRouge) Then Bad('coup de l''ordinateur non pose');
  S0 := SndCount[SN_PICK];
  Key(KC_CTRL Or KC_CHAR, 0, 26);
  If NMoves <> 0 Then Bad('Ctrl+Z');
  E := 0;
  For K := 0 To NCell - 1 Do If Bd[K] <> 0 Then E := 1;
  If E <> 0 Then Bad('Ctrl+Z : grille non videe');
  If SndCount[SN_PICK] <> S0 + 2 Then Bad('sons des jetons retires : ' + IStr(SndCount[SN_PICK] - S0));
  { une colonne pleine est refusee }
  Mode := 1; NewGame;
  For K := 0 To NRow - 1 Do Bd[K * NCol] := 1 + (K And 1);
  D0 := DenyN; S0 := SndCount[SN_EDGE];
  Key(KC_VIRTUALKEY, VK_HOME, 0);
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If (DenyN <> D0 + 1) Or (SndCount[SN_EDGE] <> S0 + 1) Or (AnimCol >= 0) Then Bad('colonne pleine acceptee');
  Key(KC_CHAR, 0, Ord('4'));
  Fall;
  If Bd[5 * NCol + 3] <> PRouge Then Bad('touche 4');
  { conseil : le jeton va a la colonne de l'ordinateur ; temps d'une recherche }
  Mode := 0;
  For E := 0 To 2 Do
  Begin
    Level := E; NewGame;
    Bd[5 * NCol + 3] := PRouge; Bd[4 * NCol + 3] := PRouge; Bd[3 * NCol + 3] := PRouge; NMoves := 3;
    Bd[5 * NCol + 0] := PJaune; Bd[5 * NCol + 1] := PJaune; Bd[5 * NCol + 6] := PJaune;
    SelCol := 0; H := Hund;
    Key(KC_CHAR, 0, Ord('c'));
    H := Hund - H;
    If H < 0 Then H := H + 8640000;
    ComLog('  conseil au niveau ' + IStr(E) + ' : colonne ' + IStr(SelCol + 1) + ' en ' + IStr(H * 10) + ' ms');
    If SelCol <> 3 Then Bad('conseil : colonne gagnante 4 non trouvee (' + IStr(SelCol + 1) + ')');
  End;
  Level := 1;
  Verdict('clavier (fleches, Debut, Fin, Entree, 1-7, C, Ctrl+Z, chute en 6 tics, colonne pleine)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0; PadDir := 0;
  Mode := 0; NewGame;
  Pad(GB_RIGHT, -1, 0, 0);
  If SelCol <> 4 Then Bad('croix droite : ' + IStr(SelCol));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelCol <> 4 Then Bad('repetition trop tot : ' + IStr(SelCol));
  Pad(GB_RIGHT, -1, 0, 0);
  If SelCol <> 5 Then Bad('premiere repetition (300 ms) : ' + IStr(SelCol));
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelCol <> 6 Then Bad('repetition (150 ms) : ' + IStr(SelCol));
  Pad(0, -1, 0, 0);
  Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If SelCol <> 5 Then Bad('chapeau gauche : ' + IStr(SelCol));
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If SelCol <> 4 Then Bad('stick gauche : ' + IStr(SelCol));
  Pad(0, -1, 5000, -5000); Pad(0, -1, 0, 0);
  If (SelCol <> 4) Or (AnimCol >= 0) Then Bad('zone morte du stick : ' + IStr(SelCol));
  Press(GB_LB);
  If SelCol <> 0 Then Bad('LB : ' + IStr(SelCol));
  Press(GB_RB);
  If SelCol <> 6 Then Bad('RB : ' + IStr(SelCol));
  Press(GB_B);
  If SelCol <> 3 Then Bad('B : ' + IStr(SelCol));
  Press(GB_A);
  If AnimCol <> 3 Then Bad('A n''a pas lache le jeton');
  Fall;
  If Bd[5 * NCol + 3] <> PRouge Then Bad('A : jeton non pose');
  D0 := DenyN;
  Press(GB_A);
  If (DenyN <> D0 + 1) Or (AnimCol >= 0) Then Bad('A pendant le tour de l''ordinateur non refuse');
  Ticks(CpuWait); Fall;
  If NMoves <> 2 Then Bad('coup de l''ordinateur');
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If AnimCol < 0 Then Bad('stick vers le bas n''a pas lache le jeton');
  Fall; Ticks(CpuWait); Fall;
  Pad(0, 4, 0, 0); Pad(0, -1, 0, 0);
  If AnimCol < 0 Then Bad('chapeau vers le bas n''a pas lache le jeton');
  Fall; Ticks(CpuWait); Fall;
  If NMoves <> 6 Then Bad('six jetons attendus : ' + IStr(NMoves));
  Press(GB_Y);
  If NMoves <> 4 Then Bad('Y n''a pas annule (' + IStr(NMoves) + ')');
  Press(GB_X);
  If Copy(Msg, 1, 7) <> 'Conseil' Then Bad('X : conseil');
  { victoire a la manette : pas de boite, A rejoue }
  NewGame;
  Bd[5 * NCol] := PRouge; Bd[4 * NCol] := PRouge; Bd[3 * NCol] := PRouge; NMoves := 6;
  Bd[5 * NCol + 1] := PJaune; Bd[5 * NCol + 2] := PJaune; Bd[5 * NCol + 5] := PJaune;
  S0 := SndCount[SN_FOUR];
  Press(GB_LB); Press(GB_A); Fall;
  If (Over <> 1) Or (Winner <> PRouge) Then Bad('victoire non vue');
  If (SndCount[SN_FOUR] <> S0 + 1) Or (LastEnd <> SN_WIN) Then Bad('sons de l''alignement et de la victoire');
  If Not (IsWinCell(2 * NCol) And IsWinCell(5 * NCol)) Then Bad('alignement non marque');
  E := MixEnergy(130, 200); E1 := MixEnergy(560, 700);
  If (E < 3) Or (E1 < 3) Then Bad('carillon ou fanfare muets (' + IStr(E) + ', ' + IStr(E1) + ')');
  ComLog('  victoire : ' + IStr(LiveLen * 1000 Div SndRate) + ' ms de son, ' + Msg);
  S0 := SndCount[SN_EMPTY];
  Press(GB_A);
  If (Over <> 0) Or (NMoves <> 0) Then Bad('A en fin de partie : nouvelle partie');
  If SndCount[SN_EMPTY] <> S0 + 1 Then Bad('son de la grille videe');
  Press(GB_A); Fall;
  Press(GB_MENU);
  If NMoves <> 0 Then Bad('Start : nouvelle partie');
  Press(GB_VIEW);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  Press(GB_A);
  If (Demo <> 0) Or (AnimCol >= 0) Then Bad('A n''a pas arrete la demonstration (ou a joue)');
  Press(GB_VIEW);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, Y, LB, RB, Start, Affichage, victoire)');

  { TEST4 : demonstration (minuterie simulee, trois niveaux) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  Wins[1] := 5; Wins[2] := 7; Wins[0] := 1;
  For N0 := 0 To 2 Do
  Begin
    T := DemoGame(N0, Moves, Gap, Mute, Slow);
    ComLog('  niveau ' + IStr(N0) + ' : ' + IStr(Moves) + ' jetons, ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) +
           ' s), plus court ecart ' + IStr(Gap) + ' tics, tic le plus long ' + IStr(Slow * 10) + ' ms ; ' + Msg);
    If Over = 0 Then Bad('niveau ' + IStr(N0) + ' : partie non finie');
    If Moves < 7 Then Bad('trop peu de jetons');
    If Gap < DemoWaitMove + 1 Then Bad('ecart entre deux jetons : ' + IStr(Gap) + ' tics');
    If Mute <> 0 Then Bad(IStr(Mute) + ' jetons sans son');
    If DemoWait <> DemoWaitGame Then Bad('attente avant la partie suivante');
    Ticks(DemoWaitGame);
    If (Over <> 0) Or (NMoves <> 0) Or (Demo <> 1) Then Bad('la partie suivante n''a pas commence');
    If Turn <> PJaune Then Bad('la partie suivante ne commence pas par les jaunes');
    Ticks(DemoWaitMove); Fall;
    If NMoves <> 1 Then Bad('premier jeton de la partie suivante');
    Key(KC_CHAR, 0, Ord('x'));
    If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  End;
  If (Wins[1] <> 5) Or (Wins[2] <> 7) Or (Wins[0] <> 1) Then Bad('scores d''avant la demonstration non remis');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (NMoves <> 0) Or (AnimCol >= 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo;
  Command(CM_HARD);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  If Level <> 2 Then Bad('la commande du menu n''a pas suivi');
  Level := 1;
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Key(KC_CHAR, 0, Ord('d'));
  If Demo <> 1 Then Bad('touche D');
  Command(CM_DEMO);
  Verdict('demonstration (3 parties completes, au moins 0,85 s par jeton, reprise, arret)');

  { TEST5 : reglages (POWER4.INI) et sons de fin de partie }
  IniLine('Son=0'); IniLine('Niveau=2'); IniLine('Mode=1'); IniLine('OrdinateurCommence=1'); IniLine('NumManette=3');
  IniLine('Manette=0');
  If (SoundOn <> 0) Or (Level <> 2) Or (Mode <> 1) Or (CpuFirst <> 1) Or (PadIdx <> 2) Or (PadUse <> 0) Then
    Bad('lecture des reglages');
  IniLine('niveau=9'); IniLine('Son=x');
  If (Level <> 2) Or (SoundOn <> 0) Then Bad('reglage invalide accepte');
  SoundOn := 1; Level := 1; Mode := 0; CpuFirst := 0; PadIdx := 0;
  If (EndSnd(PRouge) <> SN_WIN) Or (EndSnd(PJaune) <> SN_LOSE) Or (EndSnd(0) <> SN_DRAW) Then
    Bad('air de fin selon le gagnant');
  { l'ordinateur aligne quatre (diagonale) : defaite }
  NewGame;
  Bd[5 * NCol + 0] := PJaune; Bd[5 * NCol + 1] := PRouge; Bd[4 * NCol + 1] := PJaune;
  Bd[5 * NCol + 2] := PRouge; Bd[4 * NCol + 2] := PRouge; Bd[3 * NCol + 2] := PJaune;
  Bd[5 * NCol + 3] := PRouge; Bd[4 * NCol + 3] := PRouge; Bd[3 * NCol + 3] := PRouge;
  Bd[5 * NCol + 6] := PJaune; Bd[4 * NCol + 6] := PJaune; Bd[3 * NCol + 6] := PJaune; NMoves := 12;
  Turn := PJaune; Thinking := 0;
  Play(3); Fall;
  If (Over <> 1) Or (Winner <> PJaune) Or (LastEnd <> SN_LOSE) Then Bad('defaite : son ' + IStr(LastEnd));
  { grille pleine sans alignement : nulle }
  Mode := 1; NewGame;
  For K := 0 To NCell - 1 Do Bd[K] := 1 + (((K Mod NCol) Div 2 + K Div NCol) Mod 2);
  Bd[6] := 0; NMoves := NCell - 1; Turn := PJaune;
  Play(6); Fall;
  If (Over <> 1) Or (Winner <> 0) Or (LastEnd <> SN_DRAW) Then Bad('nulle : son ' + IStr(LastEnd));
  Mode := 0;
  Verdict('reglages (POWER4.INI) et sons de fin de partie');

  { TEST6 : la recherche decoupee en pas donne les memes coups que
    l'ancienne recherche d'un seul tenant ; duree du plus long pas }
  E1 := 0; E2 := 0; E3 := 0;
  For L0 := 0 To 2 Do
  Begin
    Level := L0;
    For K := 0 To 11 Do
    Begin
      { position : 2 a 24 jetons au hasard (sans alignement) }
      Mode := 1; NewGame;
      T := 2 + (K * 2) Mod 23; E := 0;
      While (NMoves < T) And (E < 200) Do
      Begin
        Inc(E);
        C := Rnd(NCol);
        N0 := DropRow(Bd, C);
        If N0 >= 0 Then
        Begin
          Bd[N0 * NCol + C] := Turn;
          If Wins4(Bd, N0, C) Then Bd[N0 * NCol + C] := 0
          Else
          Begin
            Inc(NMoves); Turn := Opp(Turn);
          End;
        End;
      End;
      S0 := Seed;
      D0 := RefBestCol(Turn);
      Seed := S0;
      BcBegin(Turn); Slow := 0;
      Repeat
        H := Hund;
        Moves := Ord(BcStep);
        H := Hund - H;
        If H < 0 Then H := H + 8640000;
        If H > Slow Then Slow := H;
      Until Moves <> 0;
      If BcBestC <> D0 Then Bad('niveau ' + IStr(L0) + ', position ' + IStr(K) + ' : colonne ' + IStr(BcBestC + 1) +
                               ' au lieu de ' + IStr(D0 + 1));
      If Slow > E1 Then E1 := Slow;
      E2 := E2 + BcSteps; Inc(E3);
    End;
    ComLog('  niveau ' + IStr(L0) + ' : 12 positions identiques, ' + IStr(E2 Div E3) + ' pas de 64 noeuds en moyenne');
    E1 := 0; E2 := 0; E3 := 0;
  End;
  { tout perd : l'ordinateur joue quand meme (l'ancienne recherche ne
    trouvait aucune colonne et la partie restait bloquee) }
  Level := 1; Mode := 0; NewGame;
  Bd[5 * NCol + 1] := PRouge; Bd[5 * NCol + 2] := PRouge; Bd[5 * NCol + 4] := PRouge;
  Bd[4 * NCol + 1] := PRouge; Bd[4 * NCol + 2] := PRouge; Bd[4 * NCol + 4] := PRouge;
  Bd[5 * NCol + 0] := PJaune; Bd[5 * NCol + 6] := PJaune; Bd[4 * NCol + 0] := PJaune; Bd[4 * NCol + 6] := PJaune;
  Bd[3 * NCol + 0] := PJaune; Bd[5 * NCol + 3] := PJaune; NMoves := 12; Turn := PJaune;
  C := BestCol(PJaune);
  If C < 0 Then Bad('position perdue : aucune colonne choisie');
  Thinking := 0; CpuMove; Fall;
  If NMoves <> 13 Then Bad('position perdue : l''ordinateur n''a pas joue');
  Mode := 0; Level := 1;
  Verdict('recherche decoupee (memes coups, position perdue)');

  ComLog('POWER4 /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;


Var
  Fl, H0, H1, H2, H3, Dis, Sw, Sh, Fw, Fh, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Online := 0; NetGame := 0; NetMod := 0; NetH := 0; InDlg := 0; NetPend := -1; MyP := PRouge;
  Msg := ''; Demo := 0; Mode := 0; Level := 1; CpuFirst := 0; Over := 1; AnimCol := -1; Thinking := 0;
  Wins[0] := 0; Wins[1] := 0; Wins[2] := 0; SaveWins := Wins; SelCol := 3; NMoves := 0;
  Client := 0; Frame := 0; DemoWait := 0; DemoGames := 0; Searching := 0;
  TestMode := 0; SoundOn := 1; MdmFn := 0; DenyN := 0; LastEnd := -1; LastLandVol := 0; LastBounces := 0;
  LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0; LiveLen := 0; LivePeak := 0;
  LivePlays := 0;
  For K := 0 To NSnd - 1 Do SndCount[K] := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadRepD := 0; PadRepT := 0; PadDir := 0;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/TEST' Then TestMode := 1;
  End;
  If TestMode = 0 Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then Demo := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  MdmInit;
  PadLoad;
  If PadOk <> 0 Then
  Begin
    { manette deja branchee : les messages de la premiere partie la citent }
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
  Dummy := WinRegisterClass(Hab, Z('POWER4'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('POWER4'), Z2('Puissance 4'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le coup' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_CPUFIRST, 'L''ordinateur ~commence');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, MIA_CHECKED, CM_VSCPU, 'Contre l''~ordinateur');
  MItem(MIS_TEXT, 0, CM_TWO, '~Deux joueurs');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, MIA_CHECKED, CM_MEDIUM, '~Moyen');
  MItem(MIS_TEXT, 0, CM_HARD, 'Di~fficile');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'mons~tration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 16);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  H3 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H3, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Puissance 4');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  SetMarks;
  SetTitle;
  NewGame;
  Dummy := WinStartTimer(Hab, Client, 1, TickMs);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PadOk <> 0 Then
  Begin
    PadQuiet;
    Dummy := GpCall(FnClose, 0, 0, 0);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
