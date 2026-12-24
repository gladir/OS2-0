{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BACKGAM - jeu de backgammon contre l'ordinateur pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program BACKGAM;

{$R-,S-,I-}

{ Compilation : OS2PC BACKGAM.PAS   (produit BACKGAM.EXE)

  Portage vers OS/2-0 du prototype BACKGAM.PAS du depot 7iles (Turbo
  Pascal et BGI, coups tapes au clavier par lettres de fleches) : fenetre
  de Presentation Manager avec menus, souris, plateau en bois, des, panneau
  des joueurs, barre d'etat et apparence d'OS/2. Les regles completes y
  sont : barre, entree, pions frappes, sortie (bear off), obligation de
  jouer le plus de des possible (ou le plus fort), doubles joues quatre
  fois, gammon et backgammon.

  Vous jouez les pions blancs, de la case 24 vers votre jan interieur
  (cases 1 a 6, en bas a droite) puis vous les sortez dans le plateau de
  droite ; l'ordinateur joue les noirs en sens inverse. Le premier qui a
  sorti ses quinze pions gagne (gammon : l'autre n'en a sorti aucun,
  points doubles ; backgammon : il lui en reste en plus sur la barre ou
  dans le jan interieur du gagnant, points triples).

  Souris : Lancer les des (bouton, ou clic sur le plateau), puis cliquer
  un de ses pions (les cases ou il peut aller sont marquees d'un point
  jaune) et la case d'arrivee (ou le plateau de sortie). Clavier : Espace
  ou Entree (lancer les des ; ensuite, comme un clic sur la case du
  curseur), fleches (curseur de case, cadre bleu), Tab (pion jouable ou
  case d'arrivee suivante), Ctrl+Z (annuler les pions joues dans le
  tour), Echap (deselectionner), D (demonstration), F2 (nouvelle
  partie), F1 (regles).
  Niveaux de l'ordinateur : Facile (coups au hasard) et Normal (evaluation
  de toutes les suites de coups : course, pions exposes, cases faites,
  barrages).
  Parametres : /SEED:n (hasard reproductible, pour les essais) ; /AUTO
  (demarre en mode Demonstration : l'ordinateur joue les deux couleurs) ;
  /NOSOUND (sans les sons) ; /TEST (essais sans fenetre, resultat sur le
  port serie COM1).

  Sons (demande 191). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello et 1942 : sans elle (ou sans carte son), le jeu reste muet et
  rien n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier) : ondes triangulaires et bruit additionnes dans
  un accumulateur (AccTone), ramenes sur 8 bits (AccBake). Des : les des
  secoues dans le cornet (petits chocs de plus en plus serres) puis deux
  chocs sur le plateau ; pion deplace : un "toc" de bois ; pion frappe :
  un choc plus fort et une note qui tombe (le pion part sur la barre) ;
  pion sorti : une petite note qui monte ; aucun coup possible : deux
  notes qui descendent ; coup refuse : deux notes douces et graves (au
  lieu du bip) ; victoire : arpege montant de sol majeur ; defaite :
  arpege descendant mineur. Le dernier pion sorti et l'air de fin sont
  assembles dans un tampon (PlayPair) ; comme MDM lit le son la ou il
  est, deux tampons servent a tour de role. Partie -> Sons coupe ou remet
  les sons.

  Manette de jeu (demande 191, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage si elle est la (fonctions cherchees par nom :
  GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu Manette est
  grise (sauf "Etat de la manette..."). GpPoll est appele a chaque tic de
  la minuterie (50 ms) et PadApply traduit l'etat lu. Un curseur de case
  (cadre bleu) parcourt les deux rangees du plateau, la barre et le
  plateau de sortie : croix, chapeau ou stick gauche le deplacent
  (repetition apres 300 ms, puis toutes les 150 ms) ; A lance les des
  quand c'est le moment, sinon choisit le pion sous le curseur (le
  curseur saute alors a sa premiere case d'arrivee) ou le joue sur la
  case du curseur ; X va au pion jouable (ou a la case d'arrivee)
  suivant ; B annule le choix du pion ; Y remet les pions du tour (comme
  Ctrl+Z) ; Start (Menu) commence une nouvelle partie ; Affichage (View)
  lance la demonstration. Avec la manette, la fin de partie ne passe pas
  par une boite de message : le resultat est dans la barre d'etat et A ou
  Start commence une autre partie. Courte vibration pour un coup refuse
  ou un de vos pions frappe (option Vibrations).

  Demonstration (demande 191, Partie -> Demonstration, ou D) :
  l'ordinateur joue les deux couleurs avec le niveau choisi ; le jeu
  avance d'un pas toutes les 450 ms (9 tics de 50 ms de la minuterie :
  des, puis chaque pion l'un apres l'autre, PM n'est jamais bloque), avec
  les sons ; une partie finie, la suivante commence environ 4 s plus
  tard. Les parties de demonstration ne comptent pas dans les parties
  gagnees. Un clic, une touche, un bouton (ou la croix) de la manette, ou
  une commande du menu Partie arrete la demonstration : une nouvelle
  partie commence contre l'ordinateur. Le titre de la fenetre devient
  "Backgammon - Demonstration" et le panneau le rappelle.

  Reglages : BACKGAM.INI, a cote de BACKGAM.EXE (niveau, sons, manette),
  lu au demarrage et ecrit a chaque changement ; sur le CD-ROM (lecture
  seule), l'ecriture echoue sans bruit.

  Jeu en ligne (Partie -> Jouer en ligne...) : a deux, par le Serveur de
  jeux d'OS2-Zero (GAMESRV.EXE, protocole GNP/1 sur TCP 7700, jeu
  "BACKGAM"). GAMENET.DLL n'est chargee qu'a ce moment (DosLoadModule,
  fonctions cherchees par nom, appelees par NetCall) ; sa boite "Jouer en
  ligne" rend la main quand l'adversaire est la. Chaque joueur voit ses
  pions en blanc, en bas a droite comme hors ligne : les cases relatives
  (R = 1..24 vers sa sortie, 25 la barre) sont les memes pour les deux,
  et un coup (R, D) de l'adversaire se joue tel quel avec ses pions noirs.
  Le lancer d'ouverture vient de la graine commune donnee par le serveur
  (un de pour la place 0, un pour la place 1 : les deux postes tirent les
  memes). Le joueur au trait lance ses des (son propre hasard), joue, et
  a la fin du tour (ou tant qu'il peut encore annuler par Ctrl+Z, rien
  n'est envoye) le poste envoie :
    'T' d1 d2 n (R D) x n : les des et les pions joues (R : case
        relative, 25 la barre ; D : le de) ;
    'O' : abandon (Nouvelle partie ou Quitter pendant la partie).
  Le recepteur verifie chaque pion avec ses propres regles (Legal :
  obligation de jouer le plus de des possible, le plus fort...) avant de
  les rejouer un par un ; un tour incoherent arrete la partie. Le premier
  qui sort ses quinze pions gagne (1, 2 ou 3 points, envoyes au serveur
  par GnResult). Un adversaire qui quitte perd par forfait. Une deuxieme
  minuterie de 100 ms lit le reseau (GnNext, jamais d'attente) ; pendant
  le tour de l'adversaire, ni des ni pions ne repondent. }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_UNDO = 102; CM_ROLL = 103; CM_QUIT = 104; CM_ONLINE = 105; CM_DEMO = 106; CM_SOUND = 107;
  CM_EASY = 121; CM_NORMAL = 122;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; un pas du jeu (des, pion de l'ordinateur) tous les 9 tics (450 ms) }
  TickMs = 50; StepTicks = 9;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025;
  SN_DICE = 0; SN_MOVE = 1; SN_HIT = 2; SN_OFF = 3; SN_DENY = 4; SN_PASS = 5; SN_WIN = 6; SN_LOSE = 7; NSnd = 8;
  AccMax = 16000; MixMax = 22000;
  { joueurs }
  SH = 1; SC = 2;                   { vous (blancs), l'ordinateur (noirs) }
  IBarH = 25; IBarC = 26; IOffH = 27; IOffC = 28;
  { plateau (zone client, Y vers le bas) }
  BdL = 8; BdT = 8; BdR = 459; BdB = 379;
  FL = 18; FR = 228; BarX = 198; PtW = 30;
  FT = 26; FB = 361; PtH = 136; MidY = 193;
  TrayX = 418;
  Rad = 13;
  PnX = 472; PW = 142;
  CWant = 624; CHWant = 412;
  Inf = 100000000;

Type
  TBg = Array[0..28] Of LongInt;    { 1..24 cases (> 0 blancs, < 0 noirs) ; barres ; sortis }
  TDc = Array[0..4] Of LongInt;     { des restants ([4] = nombre) }

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Bd, TurnB : TBg;                  { position ; position au debut du tour }
  Dc, TurnDc : TDc;
  Turn, Phase, Wait, Over, Level, Seed, Demo, Sel, CurMax, Roll1, Roll2 : LongInt;
  WinsH, WinsC : LongInt;
  CurR, CurC, CurShow : LongInt;    { curseur de case (clavier, manette) : rangee 0 haut, 1 bas ; colonne 0..13 }
  DemoGames : LongInt;              { parties de demonstration finies (essais) }
  QR, QD : Array[0..3] Of LongInt;  { coups prevus de l'ordinateur }
  NQ, IQ : LongInt;
  LastTo : Array[0..3] Of LongInt;  { cases d'arrivee du dernier tour de l'ordinateur }
  NLast : LongInt;
  { recherche }
  PathR, PathD, BestR, BestD : Array[0..3] Of LongInt;
  BestV, BestN, SearchS, HiDie, HiReq, NLeaf : LongInt;
  BHit, CpuHit : Boolean;
  ShownSig : Array[0..40] Of LongInt;
  DestA : Array[0..25] Of LongInt;  { cases d'arrivee permises du pion choisi (0 : sortie) }
  Msg, LMsg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { jeu en ligne : boite ouverte, partie en ligne (en cours ou finie), graine commune, pions du tour }
  NetWas, NSeed, NTm : LongInt;
  TmR, TmD : Array[0..3] Of LongInt;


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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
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

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Var
  TestMode, SoundOn, DenyN, InDlg : LongInt;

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
  SndBuf : Array[0..59999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, MdmFn, MixCur, NoiseR, LastSnd, SndCount, LastSndLen, LastSndPeak : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  Mix : Array[0..MixMax - 1] Of LongInt; { assemblage de deux sons }
  MixOut : Array[0..2 * MixMax - 1] Of Byte;  { deux tampons joues a tour de role }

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
    Else
    Begin
      Env := 255 * (Len - K) Div Len;
      Env := Env * Env Div 255;
      If K < 16 Then Env := Env * K Div 16;
    End;
    If Kind = 2 Then
    Begin
      NoiseR := (NoiseR * 1103515245 + 12345) And $7FFFFFFF;
      V := (((NoiseR Shr 16) And 255) - 128) * Vol Div 128;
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
Var K, T : LongInt;
Begin
  NSndBuf := 0; NoiseR := 2468;
  { des : secoues dans le cornet (petits chocs de plus en plus serres),
    puis deux chocs sur le plateau et un petit rebond }
  AccClear(520);
  T := 0;
  For K := 0 To 6 Do
  Begin
    AccTone(T, 12, 0, 0, 55 + K * 4, 2);
    AccTone(T, 26, 2100 - K * 90, 1900 - K * 90, 50, 0);
    T := T + 52 - K * 5;
  End;
  AccTone(300, 14, 0, 0, 70, 2);
  AccTone(300, 70, 820, 640, 90, 0);
  AccTone(395, 12, 0, 0, 55, 2);
  AccTone(395, 60, 980, 760, 70, 0);
  AccTone(455, 40, 900, 700, 30, 0);
  AccBake(SN_DICE);
  { pion deplace : "toc" de bois }
  AccClear(110);
  AccTone(0, 10, 0, 0, 55, 2);
  AccTone(0, 95, 460, 330, 100, 0);
  AccTone(0, 30, 1250, 1100, 35, 0);
  AccBake(SN_MOVE);
  { pion frappe : choc fort, craquement, puis une note qui tombe (le pion
    part sur la barre) }
  AccClear(420);
  AccTone(0, 14, 0, 0, 90, 2);
  AccTone(0, 90, 300, 200, 110, 0);
  AccTone(55, 20, 0, 0, 60, 2);
  AccTone(55, 60, 1500, 1200, 45, 0);
  AccTone(110, 290, 900, 260, 55, 1);
  AccBake(SN_HIT);
  { pion sorti : petite note qui monte, puis une note claire }
  AccClear(330);
  AccTone(0, 8, 0, 0, 30, 2);
  AccTone(0, 120, 440, 880, 70, 1);
  AccTone(110, 200, 1319, 1319, 45, 1);
  AccBake(SN_OFF);
  { coup refuse : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 247, 247, 55, 1);
  AccTone(125, 140, 208, 208, 55, 1);
  AccBake(SN_DENY);
  { aucun coup possible : deux notes qui descendent }
  AccClear(420);
  AccTone(0, 160, 659, 659, 60, 1);
  AccTone(175, 230, 440, 440, 60, 1);
  AccBake(SN_PASS);
  { victoire : arpege montant de sol majeur (sol si re sol) et accord }
  AccClear(1200);
  AccTone(0, 130, 392, 392, 70, 1);
  AccTone(130, 130, 494, 494, 70, 1);
  AccTone(260, 130, 587, 587, 70, 1);
  AccTone(390, 760, 784, 784, 60, 1);
  AccTone(390, 760, 494, 494, 28, 1);
  AccTone(390, 760, 587, 587, 28, 1);
  AccBake(SN_WIN);
  { defaite : arpege descendant de la mineur, plus lent (la fa mi la) }
  AccClear(1350);
  AccTone(0, 230, 440, 440, 70, 1);
  AccTone(240, 230, 349, 349, 70, 1);
  AccTone(480, 230, 330, 330, 70, 1);
  AccTone(720, 620, 220, 220, 75, 1);
  AccBake(SN_LOSE);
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

{ joue le son N (compte pour les essais : LastSnd, SndCount) }
Procedure PlaySnd(N : LongInt);
Begin
  If SoundOn = 0 Then Exit;
  LastSnd := N; Inc(SndCount);
  If (TestMode <> 0) Or (MdmFn = 0) Or (SndLen[N] = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

{ ajoute le son N au tampon d'assemblage, a l'echantillon At }
Procedure AddSnd(N, At, Tot : LongInt);
Var K : LongInt;
Begin
  For K := 0 To SndLen[N] - 1 Do
    If (At + K >= 0) And (At + K < Tot) Then Mix[At + K] := Mix[At + K] + SndBuf[SndOfs[N] + K] - 128;
End;

{ deux sons a la suite (le second GapMs apres la fin du premier ; GapMs
  negatif : ils se chevauchent), assembles dans le tampon MixCur }
Procedure PlayPair(N1, N2, GapMs : LongInt);
Var K, A, Tot, V, Base, Pk : LongInt;
Begin
  If SoundOn = 0 Then Exit;
  LastSnd := N2; Inc(SndCount);
  A := MaxL(0, SndLen[N1] + SndRate * GapMs Div 1000);
  Tot := MinL(A + SndLen[N2], MixMax);
  For K := 0 To Tot - 1 Do Mix[K] := 0;
  AddSnd(N1, 0, Tot);
  AddSnd(N2, A, Tot);
  Base := MixCur * MixMax; Pk := 0;
  For K := 0 To Tot - 1 Do
  Begin
    V := Mix[K];
    If V > 127 Then V := 127;
    If V < -127 Then V := -127;
    If Abs(V) > Pk Then Pk := Abs(V);
    MixOut[Base + K] := 128 + V;
  End;
  LastSndLen := Tot; LastSndPeak := Pk;
  If (TestMode <> 0) Or (MdmFn = 0) Then Exit;
  Dummy := MdmPlay(LongInt(@MixOut[Base]), Tot, SndRate, 8, 1);
  MixCur := 1 - MixCur;
End;

{ ==================================================================== }
{ Manette de jeu : GAMEPAD.DLL chargee si elle est la                   }
{ ==================================================================== }

Var
  GpMod, FnOpen, FnClose, FnCount, FnPoll, FnInfo, FnRumble, FnHosts : LongInt;
  PadOk, PadErr, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT, PadRepD, PadRepT : LongInt;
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
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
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

Function Opp(S : LongInt) : LongInt;
Begin
  Opp := 3 - S;
End;

{ l'adversaire : l'ordinateur, ou le joueur en ligne }
Function Rival : String;
Begin
  If NetWas <> 0 Then Rival := OppName Else Rival := 'L''ordinateur';
End;

{ ==================================================================== }
{ Regles. Chaque joueur compte ses cases a sa facon : R = 1..24 est la   }
{ distance a la sortie (R = 25 : la barre ; R <= 0 : sorti).             }
{ ==================================================================== }

{ case reelle de la case relative R du joueur S }
Function Act(S, R : LongInt) : LongInt;
Begin
  If S = SH Then Act := R Else Act := 25 - R;
End;

Function BarIx(S : LongInt) : LongInt;
Begin
  If S = SH Then BarIx := IBarH Else BarIx := IBarC;
End;

Function OffIx(S : LongInt) : LongInt;
Begin
  If S = SH Then OffIx := IOffH Else OffIx := IOffC;
End;

{ pions du joueur S sur la case reelle P }
Function OwnP(Var B : TBg; S, P : LongInt) : LongInt;
Begin
  OwnP := 0;
  If (S = SH) And (B[P] > 0) Then OwnP := B[P];
  If (S = SC) And (B[P] < 0) Then OwnP := -B[P];
End;

{ pions de S sur sa case relative R (25 : la barre) }
Function Own(Var B : TBg; S, R : LongInt) : LongInt;
Begin
  If R = 25 Then Own := B[BarIx(S)]
  Else If (R < 1) Or (R > 24) Then Own := 0
  Else Own := OwnP(B, S, Act(S, R));
End;

Function OppAt(Var B : TBg; S, R : LongInt) : LongInt;
Begin
  OppAt := OwnP(B, Opp(S), Act(S, R));
End;

Function AllHome(Var B : TBg; S : LongInt) : Boolean;
Var R : LongInt;
Begin
  AllHome := False;
  If B[BarIx(S)] > 0 Then Exit;
  For R := 7 To 24 Do If Own(B, S, R) > 0 Then Exit;
  AllHome := True;
End;

{ le pion de la case R peut-il avancer de D ? }
Function CanMv(Var B : TBg; S, R, D : LongInt) : Boolean;
Var T, K : LongInt;
Begin
  CanMv := False;
  If Own(B, S, R) = 0 Then Exit;
  If (B[BarIx(S)] > 0) And (R <> 25) Then Exit;
  T := R - D;
  If T >= 1 Then
  Begin
    CanMv := OppAt(B, S, T) <= 1;
    Exit;
  End;
  If Not AllHome(B, S) Then Exit;
  If T < 0 Then
    For K := R + 1 To 6 Do If Own(B, S, K) > 0 Then Exit;
  CanMv := True;
End;

{ joue le pion ; resultat : True s'il a frappe un pion adverse }
Function DoMv(Var B : TBg; S, R, D : LongInt) : Boolean;
Var T, P : LongInt;
Begin
  DoMv := False;
  If R = 25 Then Dec(B[BarIx(S)])
  Else
  Begin
    P := Act(S, R);
    If S = SH Then Dec(B[P]) Else Inc(B[P]);
  End;
  T := R - D;
  If T <= 0 Then
  Begin
    Inc(B[OffIx(S)]);
    Exit;
  End;
  P := Act(S, T);
  If OwnP(B, Opp(S), P) = 1 Then
  Begin
    B[P] := 0;
    Inc(B[BarIx(Opp(S))]);
    DoMv := True;
  End;
  If S = SH Then Inc(B[P]) Else Dec(B[P]);
End;

Procedure DropDie(Var Src, Dst : TDc; I : LongInt);
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To Src[4] - 1 Do
    If K <> I Then
    Begin
      Dst[N] := Src[K];
      Inc(N);
    End;
  Dst[4] := N;
End;

Function DieIx(Var D : TDc; V : LongInt) : LongInt;
Var K : LongInt;
Begin
  DieIx := -1;
  For K := D[4] - 1 DownTo 0 Do If D[K] = V Then DieIx := K;
End;

{ nombre maximal de des que S peut jouer }
Function MaxUse(Var B : TBg; S : LongInt; Var D : TDc) : LongInt;
Var I, R, V, Best : LongInt; T : TBg; Nd : TDc;
Begin
  Best := 0;
  I := 0;
  While (I < D[4]) And (Best < D[4]) Do
  Begin
    If (I = 0) Or (D[I] <> D[I - 1]) Then
    Begin
      R := 25;
      While (R >= 1) And (Best < D[4]) Do
      Begin
        If CanMv(B, S, R, D[I]) Then
        Begin
          T := B;
          BHit := DoMv(T, S, R, D[I]);
          DropDie(D, Nd, I);
          V := 1 + MaxUse(T, S, Nd);
          If V > Best Then Best := V;
        End;
        Dec(R);
      End;
    End;
    Inc(I);
  End;
  MaxUse := Best;
End;

{ le de le plus fort, si un seul de deux des differents peut etre joue }
Function HigherRule(Var B : TBg; S : LongInt; Var D : TDc; Mx : LongInt) : LongInt;
Var R, Hi : LongInt;
Begin
  HigherRule := 0;
  If (Mx <> 1) Or (D[4] <> 2) Or (D[0] = D[1]) Then Exit;
  Hi := D[0];
  If D[1] > Hi Then Hi := D[1];
  For R := 1 To 25 Do If CanMv(B, S, R, Hi) Then HigherRule := Hi;
End;

{ coup permis : le pion de R avance de V (en respectant les obligations) }
Function Legal(Var B : TBg; S : LongInt; Var D : TDc; Mx, R, V : LongInt) : Boolean;
Var I, H : LongInt; T : TBg; Nd : TDc;
Begin
  Legal := False;
  I := DieIx(D, V);
  If (I < 0) Or (Mx = 0) Then Exit;
  If Not CanMv(B, S, R, V) Then Exit;
  H := HigherRule(B, S, D, Mx);
  If (H <> 0) And (V <> H) Then Exit;
  T := B;
  BHit := DoMv(T, S, R, V);
  DropDie(D, Nd, I);
  Legal := 1 + MaxUse(T, S, Nd) = Mx;
End;

Function Pips(Var B : TBg; S : LongInt) : LongInt;
Var R, N : LongInt;
Begin
  N := B[BarIx(S)] * 25;
  For R := 1 To 24 Do N := N + Own(B, S, R) * R;
  Pips := N;
End;

{ ==================================================================== }
{ Ordinateur : evaluation de la position pour S                         }
{ ==================================================================== }

Function Eval(Var B : TBg; S : LongInt) : LongInt;
Var O, R, X, V, MaxS, MaxO, Dir, Ind, Dist, Run, BestRun, N, C : LongInt;
    OppX : Array[0..24] Of LongInt;
Begin
  O := Opp(S);
  V := (Pips(B, O) - Pips(B, S)) * 8;
  V := V + B[OffIx(S)] * 4;
  { le pion le plus en arriere de chacun }
  MaxS := 0;
  If B[BarIx(S)] > 0 Then MaxS := 25
  Else For R := 1 To 24 Do If Own(B, S, R) > 0 Then MaxS := R;
  MaxO := 0;
  If B[BarIx(O)] > 0 Then MaxO := 25
  Else For R := 1 To 24 Do If Own(B, O, R) > 0 Then MaxO := R;
  If MaxS <= 25 - MaxO Then
  Begin
    { course pure : plus de contact }
    Eval := V;
    Exit;
  End;
  { pions adverses vus dans les cases de S : X = 25 - case relative adverse }
  For X := 0 To 24 Do OppX[X] := 0;
  OppX[0] := B[BarIx(O)];
  For R := 1 To 24 Do OppX[25 - R] := Own(B, O, R);
  BestRun := 0; Run := 0;
  For R := 1 To 24 Do
  Begin
    N := Own(B, S, R);
    If N = 1 Then
    Begin
      { pion expose : coups directs (1 a 6) et indirects (7 a 12) }
      Dir := 0; Ind := 0;
      For X := 0 To R - 1 Do
        If OppX[X] > 0 Then
        Begin
          Dist := R - X;
          If Dist <= 6 Then Inc(Dir) Else If Dist <= 12 Then Inc(Ind);
        End;
      C := Dir * 4 + Ind;
      If C > 12 Then C := 12;
      V := V - C * (25 - R + 8) * 2;
    End;
    If N >= 2 Then
    Begin
      If R <= 6 Then V := V + 40
      Else If R = 7 Then V := V + 32
      Else If R <= 12 Then V := V + 14
      Else If R >= 18 Then V := V + 18
      Else V := V + 8;
      If N > 4 Then V := V - (N - 4) * 6;
      Inc(Run);
      If Run > BestRun Then BestRun := Run;
    End
    Else Run := 0;
  End;
  V := V + BestRun * BestRun * 6;
  V := V + B[BarIx(O)] * 40 - B[BarIx(S)] * 40;
  Eval := V;
End;

{ toutes les suites de coups (le plus de des possible) ; garde la
  meilleure (Normal) ou une au hasard (Facile) }
Procedure Gen(Var B : TBg; Var D : TDc; Depth, LastR : LongInt);
Var I, R, V, Lim, K : LongInt; T : TBg; Nd : TDc; Any : Boolean;
Begin
  Any := False;
  If Depth < CurMax Then
  Begin
    I := 0;
    While I < D[4] Do
    Begin
      If ((I = 0) Or (D[I] <> D[I - 1])) And ((Depth > 0) Or (HiReq = 0) Or (D[I] = HiReq)) Then
      Begin
        { doubles : sources dans l'ordre (evite les permutations) }
        Lim := 25;
        If (Roll1 = Roll2) And (LastR > 0) Then Lim := LastR;
        For R := Lim DownTo 1 Do
          If CanMv(B, SearchS, R, D[I]) Then
          Begin
            T := B;
            BHit := DoMv(T, SearchS, R, D[I]);
            DropDie(D, Nd, I);
            PathR[Depth] := R; PathD[Depth] := D[I];
            Any := True;
            Gen(T, Nd, Depth + 1, R);
          End;
      End;
      Inc(I);
    End;
  End;
  If Any Or (Depth < CurMax) Then Exit;
  Inc(NLeaf);
  If Level = 0 Then V := Rnd(1000) Else V := Eval(B, SearchS);
  If V > BestV Then
  Begin
    BestV := V; BestN := Depth;
    For K := 0 To Depth - 1 Do
    Begin
      BestR[K] := PathR[K]; BestD[K] := PathD[K];
    End;
  End;
End;

{ prepare les coups de S (file QR, QD) }
Procedure Think(S : LongInt);
Var K : LongInt;
Begin
  SearchS := S;
  BestV := -Inf; BestN := 0; NLeaf := 0;
  HiReq := HigherRule(Bd, S, Dc, CurMax);
  If CurMax > 0 Then Gen(Bd, Dc, 0, 0);
  NQ := BestN; IQ := 0;
  For K := 0 To NQ - 1 Do
  Begin
    QR[K] := BestR[K]; QD[K] := BestD[K];
  End;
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
{ Plateau                                                               }
{ ==================================================================== }

Function PtX(P : LongInt) : LongInt;
Begin
  If P >= 19 Then PtX := FR + (P - 19) * PtW
  Else If P >= 13 Then PtX := FL + (P - 13) * PtW
  Else If P >= 7 Then PtX := FL + (12 - P) * PtW
  Else PtX := FR + (6 - P) * PtW;
End;

{ pion (blanc ou noir) centre en (X, Y) ; Ring : anneau jaune (choisi) }
Procedure Checker(X, Y, S : LongInt; Ring : Boolean);
Begin
  If Ring Then Disc(X, Y, Rad + 2, CLR_YELLOW)
  Else Disc(X + 1, Y + 1, Rad, CLR_BLACK);
  Disc(X, Y, Rad, CLR_BLACK);
  If S = SH Then
  Begin
    Disc(X, Y, Rad - 1, CLR_PALEGRAY);
    Disc(X - 1, Y - 1, Rad - 3, CLR_WHITE);
    Disc(X, Y, 4, CLR_PALEGRAY);
  End
  Else
  Begin
    Disc(X, Y, Rad - 1, CLR_DARKGRAY);
    Disc(X + 1, Y + 1, Rad - 3, CLR_BLACK);
    Disc(X, Y, 4, CLR_DARKGRAY);
  End;
End;

{ case visee par le curseur : colonnes 0 a 5 et 7 a 12 les cases (vues
  des blancs, comme le plateau), 6 la barre (25), 13 la sortie (0) }
Function CurTarget : LongInt;
Begin
  If CurC = 6 Then CurTarget := 25
  Else If CurC = 13 Then CurTarget := 0
  Else If CurR = 0 Then
  Begin
    If CurC < 6 Then CurTarget := 13 + CurC Else CurTarget := 19 + CurC - 7;
  End
  Else
  Begin
    If CurC < 6 Then CurTarget := 12 - CurC Else CurTarget := 6 - (CurC - 7);
  End;
End;

{ curseur place sur la case T (1..24), la barre (25) ou la sortie (0) }
Procedure CurTo(T : LongInt);
Begin
  If T = 25 Then CurC := 6
  Else If T <= 0 Then
  Begin
    CurC := 13; CurR := 1;
  End
  Else If T >= 19 Then
  Begin
    CurR := 0; CurC := 7 + T - 19;
  End
  Else If T >= 13 Then
  Begin
    CurR := 0; CurC := T - 13;
  End
  Else If T >= 7 Then
  Begin
    CurR := 1; CurC := 12 - T;
  End
  Else
  Begin
    CurR := 1; CurC := 7 + 6 - T;
  End;
End;

{ le curseur est-il visible sur la case T ? }
Function CurOn(T : LongInt) : Boolean;
Begin
  CurOn := (CurShow <> 0) And (Demo = 0) And (Over = 0) And (CurTarget = T);
End;

{ etat affiche d'une case (pour ne redessiner que ce qui change) }
Function DestOf(S, P : LongInt) : Boolean;
Begin
  DestOf := DestA[P] <> 0;
End;

Function PtSig(P : LongInt) : LongInt;
Var F, K : LongInt;
Begin
  F := 0;
  If (Sel > 0) And (Sel <= 24) And (Sel = P) Then F := F Or 2;
  If DestOf(SH, P) Then F := F Or 1;
  For K := 0 To NLast - 1 Do If LastTo[K] = P Then F := F Or 4;
  If CurOn(P) Then F := F Or 8;
  PtSig := (Bd[P] + 20) * 16 + F;
End;

Procedure DrawPoint(P : LongInt);
Var X, I, W, C, N, K, Y, Cx, S, F, Y1, Y2 : LongInt; T : String;
Begin
  F := PtSig(P) Mod 16;
  X := PtX(P); Cx := X + PtW Div 2;
  If P >= 13 Then
  Begin
    Y1 := FT; Y2 := MidY - 18;
  End
  Else
  Begin
    Y1 := MidY + 19; Y2 := FB;
  End;
  FBar(X, Y1, X + PtW - 1, Y2, CLR_DARKGREEN);
  If P Mod 2 = 0 Then C := CLR_DARKRED Else C := CLR_PALEGRAY;
  For I := 0 To PtH - 1 Do
  Begin
    W := (PtW Div 2 - 1) * (PtH - I) Div PtH;
    If P >= 13 Then Y := FT + I Else Y := FB - I;
    FBar(Cx - W, Y, Cx + W - 1, Y, C);
  End;
  N := Abs(Bd[P]);
  If Bd[P] > 0 Then S := SH Else S := SC;
  For K := 0 To N - 1 Do
    If K < 5 Then
    Begin
      If P >= 13 Then Y := FT + Rad + 1 + K * 27 Else Y := FB - Rad - 1 - K * 27;
      Checker(Cx, Y, S, ((F And 2) <> 0) And ((K = N - 1) Or (K = 4)));
      If (K = 4) And (N > 5) Then
      Begin
        T := IStr(N);
        If S = SH Then OutTxt(Cx - Length(T) * 4, Y - 8, T, CLR_BLACK, CLR_WHITE)
        Else OutTxt(Cx - Length(T) * 4, Y - 8, T, CLR_WHITE, CLR_BLACK);
      End;
    End;
  If P >= 13 Then Y := FT + PtH + 6 Else Y := FB - PtH - 6;
  If (F And 1) <> 0 Then
  Begin
    Disc(Cx, Y, 5, CLR_BLACK);
    Disc(Cx, Y, 4, CLR_YELLOW);
  End
  Else If (F And 4) <> 0 Then Disc(Cx, Y, 3, CLR_CYAN);
  { curseur de case (clavier, manette) : cadre bleu }
  If (F And 8) <> 0 Then
  Begin
    Edge(X, Y1, X + PtW - 1, Y2, CLR_BLUE, CLR_BLUE);
    Edge(X + 1, Y1 + 1, X + PtW - 2, Y2 - 1, CLR_BLUE, CLR_BLUE);
  End;
End;

Function BarSig : LongInt;
Var V : LongInt;
Begin
  V := Bd[IBarH] * 256 + Bd[IBarC] * 8;
  If Sel = 25 Then V := V + 1;
  If CurOn(25) Then V := V + 2 + CurR * 4;
  BarSig := V;
End;

Procedure DrawBar;
Var K, Y, Cx : LongInt;
Begin
  FBar(BarX, FT, BarX + PtW - 1, FB, CLR_BROWN);
  FBar(BarX, FT, BarX, FB, CLR_BLACK);
  FBar(BarX + PtW - 1, FT, BarX + PtW - 1, FB, CLR_BLACK);
  Cx := BarX + PtW Div 2;
  For K := 0 To Bd[IBarH] - 1 Do
    If K < 4 Then
    Begin
      Y := MidY - 20 - K * 27;
      Checker(Cx, Y, SH, (Sel = 25) And (K = Bd[IBarH] - 1));
    End;
  If Bd[IBarH] > 1 Then OutTxt(Cx - 4, MidY - 28, IStr(Bd[IBarH]), CLR_BLACK, CLR_WHITE);
  For K := 0 To Bd[IBarC] - 1 Do
    If K < 4 Then
    Begin
      Y := MidY + 20 + K * 27;
      Checker(Cx, Y, SC, False);
    End;
  If Bd[IBarC] > 1 Then OutTxt(Cx - 4, MidY + 12, IStr(Bd[IBarC]), CLR_WHITE, CLR_BLACK);
  If CurOn(25) Then
  Begin
    If CurR = 0 Then K := FT Else K := MidY + 1;
    Edge(BarX + 1, K + 1, BarX + PtW - 2, K + MidY - FT - 2, CLR_BLUE, CLR_BLUE);
    Edge(BarX + 2, K + 2, BarX + PtW - 3, K + MidY - FT - 3, CLR_BLUE, CLR_BLUE);
  End;
End;

Function TraySig : LongInt;
Var V : LongInt;
Begin
  V := Bd[IOffH] * 256 + Bd[IOffC] * 4;
  If DestOf(SH, 0) Then V := V + 1;
  If CurOn(0) Then V := V + 2;
  TraySig := V;
End;

{ plateau de sortie : pions sortis vus de profil }
Procedure DrawTray;
Var K, Y : LongInt;
Begin
  FBar(TrayX, FT, TrayX + 33, FB, CLR_DARKGREEN);
  FBar(TrayX, MidY - 1, TrayX + 33, MidY, CLR_BROWN);
  For K := 0 To Bd[IOffC] - 1 Do
  Begin
    Y := FT + 2 + K * 8;
    FBar(TrayX + 3, Y, TrayX + 30, Y + 6, CLR_BLACK);
    FBar(TrayX + 4, Y + 1, TrayX + 29, Y + 2, CLR_DARKGRAY);
  End;
  For K := 0 To Bd[IOffH] - 1 Do
  Begin
    Y := FB - 8 - K * 8;
    FBar(TrayX + 3, Y, TrayX + 30, Y + 6, CLR_BLACK);
    FBar(TrayX + 4, Y + 1, TrayX + 29, Y + 5, CLR_WHITE);
    FBar(TrayX + 4, Y + 5, TrayX + 29, Y + 5, CLR_PALEGRAY);
  End;
  If DestOf(SH, 0) Then
  Begin
    Edge(TrayX, MidY + 2, TrayX + 33, FB, CLR_YELLOW, CLR_YELLOW);
    Edge(TrayX + 1, MidY + 3, TrayX + 32, FB - 1, CLR_YELLOW, CLR_YELLOW);
  End;
  If CurOn(0) Then
  Begin
    Edge(TrayX + 2, MidY + 4, TrayX + 31, FB - 2, CLR_BLUE, CLR_BLUE);
    Edge(TrayX + 3, MidY + 5, TrayX + 30, FB - 3, CLR_BLUE, CLR_BLUE);
  End;
End;

{ un de (V points) ; Used : deja joue (grise) }
Procedure Die(X, Y, V : LongInt; Used : Boolean);
Var Bg, Fg, C : LongInt;
Begin
  If Used Then
  Begin
    Bg := CLR_PALEGRAY; Fg := CLR_DARKGRAY;
  End
  Else
  Begin
    Bg := CLR_WHITE; Fg := CLR_BLACK;
  End;
  FBar(X + 2, Y + 2, X + 29, Y + 29, CLR_BLACK);
  FBar(X + 1, Y, X + 26, Y + 27, Bg);
  FBar(X, Y + 1, X + 27, Y + 26, Bg);
  Edge(X, Y + 1, X + 27, Y + 26, Bg, CLR_DARKGRAY);
  C := 14;
  If (V = 1) Or (V = 3) Or (V = 5) Then Disc(X + C, Y + C, 2, Fg);
  If V >= 2 Then
  Begin
    Disc(X + C - 7, Y + C - 7, 2, Fg); Disc(X + C + 7, Y + C + 7, 2, Fg);
  End;
  If V >= 4 Then
  Begin
    Disc(X + C + 7, Y + C - 7, 2, Fg); Disc(X + C - 7, Y + C + 7, 2, Fg);
  End;
  If V = 6 Then
  Begin
    Disc(X + C - 7, Y + C, 2, Fg); Disc(X + C + 7, Y + C, 2, Fg);
  End;
End;

Function DiceSig(Half : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := Half * 7 + Turn * 3 + Phase + Over * 5;
  V := V * 8 + Roll1; V := V * 8 + Roll2; V := V * 8 + Dc[4];
  For K := 0 To Dc[4] - 1 Do V := V * 8 + Dc[K];
  DiceSig := V;
End;

{ des au milieu de la moitie Half (0 gauche : ordinateur ; 1 droite : vous) }
Procedure DrawDice(Half : LongInt);
Var X0, N, K, X, Y : LongInt; Used : Boolean; S : String;
Begin
  If Half = 0 Then X0 := FL Else X0 := FR;
  FBar(X0, MidY - 17, X0 + 6 * PtW - 1, MidY + 18, CLR_DARKGREEN);
  Y := MidY - 14;
  If (Over <> 0) Or (Turn = 0) Then Exit;
  If (Half = 1) <> (Turn = SH) Then Exit;
  If Phase = 0 Then
  Begin
    If (Turn = SH) And (Demo = 0) Then
    Begin
      S := 'Lancez les d' + Chr(130) + 's';
      OutTxt(X0 + (6 * PtW - Length(S) * 8) Div 2, MidY - 8, S, CLR_YELLOW, CLR_DARKGREEN);
    End;
    Exit;
  End;
  If Roll1 = Roll2 Then N := 4 Else N := 2;
  X := X0 + (6 * PtW - N * 36 + 6) Div 2;
  For K := 0 To N - 1 Do
  Begin
    If N = 4 Then Used := K < 4 - Dc[4]
    Else If K = 0 Then Used := DieIx(Dc, Roll1) < 0
    Else Used := DieIx(Dc, Roll2) < 0;
    If (N = 2) And (K = 1) Then Die(X + K * 36, Y, Roll2, Used) Else Die(X + K * 36, Y, Roll1, Used);
  End;
End;

{ cadre en bois avec les numeros des cases (vus des blancs) }
Procedure DrawFrame;
Var P, X : LongInt; S : String;
Begin
  FBar(BdL, BdT, BdR, BdB, CLR_BROWN);
  Edge(BdL, BdT, BdR, BdB, CLR_YELLOW, CLR_BLACK);
  Edge(FL - 1, FT - 1, FL + 6 * PtW, FB + 1, CLR_BLACK, CLR_YELLOW);
  Edge(FR - 1, FT - 1, FR + 6 * PtW, FB + 1, CLR_BLACK, CLR_YELLOW);
  Edge(TrayX - 1, FT - 1, TrayX + 34, FB + 1, CLR_BLACK, CLR_YELLOW);
  For P := 1 To 24 Do
  Begin
    S := IStr(P);
    X := PtX(P) + (PtW - Length(S) * 8) Div 2;
    If P >= 13 Then OutTxt(X, BdT + 1, S, CLR_YELLOW, CLR_BROWN)
    Else OutTxt(X, FB + 1, S, CLR_YELLOW, CLR_BROWN);
  End;
End;

{ ==================================================================== }
{ Panneau                                                               }
{ ==================================================================== }

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Function CanRoll : Boolean;
Begin
  CanRoll := (Over = 0) And (Turn = SH) And (Phase = 0) And (Demo = 0);
End;

Function BoxSig(S : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := Pips(Bd, S) * 64 + Bd[OffIx(S)] * 4 + Demo * 2;
  If (Turn = S) And (Over = 0) Then Inc(V);
  BoxSig := V;
End;

Procedure PlayerBox(Y, S : LongInt);
Begin
  FBar(PnX, Y, PnX + PW - 1, Y + 54, CLR_WHITE);
  Edge(PnX, Y, PnX + PW - 1, Y + 54, CLR_DARKGRAY, CLR_WHITE);
  If (Turn = S) And (Over = 0) Then
  Begin
    Edge(PnX + 1, Y + 1, PnX + PW - 2, Y + 53, CLR_BLUE, CLR_BLUE);
    Edge(PnX + 2, Y + 2, PnX + PW - 3, Y + 52, CLR_BLUE, CLR_BLUE);
  End;
  Checker(PnX + 20, Y + 27, S, False);
  If (Demo <> 0) And (S = SH) Then OutTxt(PnX + 40, Y + 4, 'Blancs', CLR_BLACK, CLR_WHITE)
  Else If Demo <> 0 Then OutTxt(PnX + 40, Y + 4, 'Noirs', CLR_BLACK, CLR_WHITE)
  Else If S = SH Then OutTxt(PnX + 40, Y + 4, 'Vous', CLR_BLACK, CLR_WHITE)
  Else If NetWas <> 0 Then OutTxt(PnX + 40, Y + 4, Copy(OppName, 1, 12), CLR_BLACK, CLR_WHITE)
  Else OutTxt(PnX + 40, Y + 4, 'Ordinateur', CLR_BLACK, CLR_WHITE);
  OutTxt(PnX + 40, Y + 20, 'Course : ' + IStr(Pips(Bd, S)), CLR_DARKBLUE, CLR_WHITE);
  OutTxt(PnX + 40, Y + 36, 'Sortis : ' + IStr(Bd[OffIx(S)]), CLR_DARKBLUE, CLR_WHITE);
End;

Function MiscSig : LongInt;
Var V : LongInt;
Begin
  V := WinsH * 1000 + WinsC * 10 + Level * 2 + NetWas * 100000 + Online * 200000 + Demo * 400000;
  If CanRoll Then Inc(V);
  MiscSig := V;
End;

Procedure DrawMisc;
Var S : String;
Begin
  FBar(PnX, 156, PnX + PW - 1, 211, CLR_PALEGRAY);
  OutTxt(PnX, 156, 'Parties gagn' + Chr(130) + 'es', CLR_BLACK, CLR_PALEGRAY);
  S := 'Vous ' + IStr(WinsH) + ' - Ordi ' + IStr(WinsC);
  If NetWas <> 0 Then S := 'Vous ' + IStr(WinsH) + ' - ' + Copy(OppName, 1, 6) + ' ' + IStr(WinsC);
  OutTxt(PnX, 174, S, CLR_DARKBLUE, CLR_PALEGRAY);
  If Level = 0 Then S := 'Niveau : Facile' Else S := 'Niveau : Normal';
  If Demo <> 0 Then S := 'D' + Chr(130) + 'monstration'
  Else If Online <> 0 Then S := 'En ligne'
  Else If NetWas <> 0 Then S := 'En ligne (fini)';
  OutTxt(PnX, 194, S, CLR_BLACK, CLR_PALEGRAY);
  Button(PnX, 222, PW, 30, 'Lancer les d' + Chr(130) + 's', CanRoll);
End;

{ etat de la manette (seulement avec GAMEPAD.DLL) }
Function PadSig : LongInt;
Begin
  PadSig := PadOk + PadUse * 2 + PadConn * 4 + PadIdx * 8;
End;

Procedure DrawPadState;
Begin
  FBar(PnX, 334, PnX + PW - 1, 350, CLR_PALEGRAY);
  If GpMod = 0 Then Exit;
  If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, 334, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
  Else If PadConn <> 0 Then OutTxt(PnX, 334, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te', CLR_DARKGREEN,
                                   CLR_PALEGRAY)
  Else OutTxt(PnX, 334, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, Msg, CLR_BLACK, CLR_PALEGRAY);
  LMsg := Msg;
End;

{ redessine tout ce dont l'etat a change }
Procedure SyncAll;
Var P, V : LongInt;
Begin
  For P := 1 To 24 Do
  Begin
    V := PtSig(P);
    If V <> ShownSig[P] Then
    Begin
      DrawPoint(P);
      ShownSig[P] := V;
    End;
  End;
  V := BarSig;
  If V <> ShownSig[25] Then Begin DrawBar; ShownSig[25] := V; End;
  V := TraySig;
  If V <> ShownSig[26] Then Begin DrawTray; ShownSig[26] := V; End;
  V := DiceSig(0);
  If V <> ShownSig[27] Then Begin DrawDice(0); ShownSig[27] := V; End;
  V := DiceSig(1);
  If V <> ShownSig[28] Then Begin DrawDice(1); ShownSig[28] := V; End;
  V := BoxSig(SH);
  If V <> ShownSig[29] Then Begin PlayerBox(32, SH); ShownSig[29] := V; End;
  V := BoxSig(SC);
  If V <> ShownSig[30] Then Begin PlayerBox(94, SC); ShownSig[30] := V; End;
  V := MiscSig;
  If V <> ShownSig[31] Then Begin DrawMisc; ShownSig[31] := V; End;
  V := PadSig;
  If V <> ShownSig[32] Then Begin DrawPadState; ShownSig[32] := V; End;
  If Msg <> LMsg Then DrawStatus;
End;

Procedure Sync;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  SyncAll;
  Dummy := WinReleasePS(Hps);
End;

Procedure PaintAll(H : LongInt);
Var K : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  FBar(0, 0, CW - 1, CH - 1, CLR_PALEGRAY);
  DrawFrame;
  FBar(FL, MidY - 17, FL + 6 * PtW - 1, MidY + 18, CLR_DARKGREEN);
  FBar(FR, MidY - 17, FR + 6 * PtW - 1, MidY + 18, CLR_DARKGREEN);
  OutTxt(PnX + (PW - 80) Div 2, 10, 'BACKGAMMON', CLR_DARKBLUE, CLR_PALEGRAY);
  FBar(PnX + (PW - 80) Div 2, 26, PnX + (PW - 80) Div 2 + 79, 26, CLR_DARKBLUE);
  Button(PnX, 258, PW, 30, 'Annuler', True);
  Button(PnX, 294, PW, 30, 'Nouvelle partie', True);
  For K := 0 To 40 Do ShownSig[K] := -1;
  DrawStatus;
  SyncAll;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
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
  SetMark(CM_EASY, Level = 0); SetMark(CM_NORMAL, Level = 1);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Backgammon - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Backgammon'));
End;

Function HumanMoving : Boolean;
Begin
  HumanMoving := (Over = 0) And (Turn = SH) And (Phase = 1) And (Demo = 0);
End;

{ cases d'arrivee permises du pion choisi (le plus petit de qui y mene) }
Procedure CalcDest;
Var K, V, T : LongInt;
Begin
  For K := 0 To 25 Do DestA[K] := 0;
  If (Sel <= 0) Or Not HumanMoving Then Exit;
  For K := Dc[4] - 1 DownTo 0 Do
  Begin
    V := Dc[K];
    If Legal(Bd, SH, Dc, CurMax, Sel, V) Then
    Begin
      T := Sel - V;
      If T < 0 Then T := 0;
      If DestA[T] = 0 Then DestA[T] := V;
    End;
  End;
End;

Function HasMoves(R : LongInt) : Boolean;
Var K : LongInt;
Begin
  HasMoves := False;
  For K := 0 To Dc[4] - 1 Do
    If Legal(Bd, SH, Dc, CurMax, R, Dc[K]) Then HasMoves := True;
End;

Procedure SetDice(A, B : LongInt);
Begin
  If A >= B Then Begin Roll1 := A; Roll2 := B; End Else Begin Roll1 := B; Roll2 := A; End;
  If A = B Then
  Begin
    Dc[0] := A; Dc[1] := A; Dc[2] := A; Dc[3] := A; Dc[4] := 4;
  End
  Else
  Begin
    Dc[0] := Roll1; Dc[1] := Roll2; Dc[4] := 2;
  End;
  CurMax := MaxUse(Bd, Turn, Dc);
  TurnB := Bd; TurnDc := Dc;
  Phase := 1;
  NTm := 0;
End;

Function DiceText : String;
Begin
  If Roll1 = Roll2 Then DiceText := 'double ' + IStr(Roll1)
  Else DiceText := IStr(Roll1) + ' et ' + IStr(Roll2);
End;

Procedure StartTurn(S : LongInt);
Var K : LongInt;
Begin
  Turn := S; Phase := 0; Sel := 0;
  For K := 0 To 25 Do DestA[K] := 0;
  If (S = SC) And (Online <> 0) Then
  Begin
    Wait := 0;
    Msg := 'Au tour de ' + OppName + ' : il lance les d' + Chr(130) + 's...';
  End
  Else If (S = SC) Or (Demo <> 0) Then Wait := 2
  Else
  Begin
    If CurMax = 0 Then Msg := Rival + ' ne peut pas jouer (' + DiceText + ').'
    Else
    Begin
      Msg := Rival + ' a jou' + Chr(130) + ' ' + DiceText;
      If CpuHit Then Msg := Msg + ' et frapp' + Chr(130) + ' un pion';
      Msg := Msg + '.';
    End;
    If Online <> 0 Then Msg := Msg + ' A vous de jouer : lancez les d' + Chr(130) + 's.'
    Else Msg := Msg + ' A vous : lancez les d' + Chr(130) + 's.';
  End;
End;

Procedure NewGame;
Var K, A, B : LongInt;
Begin
  For K := 0 To 28 Do Bd[K] := 0;
  Bd[24] := 2; Bd[13] := 5; Bd[8] := 3; Bd[6] := 5;
  Bd[1] := -2; Bd[12] := -5; Bd[17] := -3; Bd[19] := -5;
  Over := 0; Sel := 0; NLast := 0; Wait := 0; NQ := 0; IQ := 0;
  For K := 0 To 25 Do DestA[K] := 0;
  { lancer d'ouverture : un de chacun, le plus fort commence avec les deux }
  Repeat
    A := 1 + Rnd(6); B := 1 + Rnd(6);
  Until A <> B;
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration - ouverture : blancs ' + IStr(A) + ', noirs ' + IStr(B) + '. '
  Else Msg := 'Ouverture : vous ' + IStr(A) + ', ordinateur ' + IStr(B) + '. ';
  If A > B Then
  Begin
    Turn := SH;
    SetDice(A, B);
    If Demo = 0 Then
    Begin
      Msg := Msg + 'Vous commencez : cliquez un pion blanc.';
      If Bd[IBarH] > 0 Then Sel := 25;
      CalcDest;
    End
    Else
    Begin
      Msg := Msg + 'Les blancs commencent.';
      Think(SH);
      Wait := 2;
    End;
  End
  Else
  Begin
    Turn := SC;
    SetDice(A, B);
    If Demo <> 0 Then Msg := Msg + 'Les noirs commencent.' Else Msg := Msg + 'L''ordinateur commence.';
    Think(SC);
    Wait := 3;
  End;
  PlaySnd(SN_DICE);
  Redraw;
End;

{ fin de mon tour en ligne : les des et les pions joues ('T') }
Procedure NetSendTurn;
Var K : LongInt;
Begin
  If Online = 0 Then Exit;
  NetBuf[0] := Ord('T'); NetBuf[1] := Roll1; NetBuf[2] := Roll2; NetBuf[3] := NTm;
  For K := 0 To NTm - 1 Do
  Begin
    NetBuf[4 + K * 2] := TmR[K]; NetBuf[5 + K * 2] := TmD[K];
  End;
  NetPut(4 + NTm * 2);
  NTm := 0;
End;

{ air de fin : victoire (ou demonstration), defaite contre l'adversaire }
Function EndSnd(S : LongInt) : LongInt;
Begin
  If (S = SH) Or (Demo <> 0) Then EndSnd := SN_WIN Else EndSnd := SN_LOSE;
End;

{ curseur sur la premiere case d'arrivee du pion choisi (la plus proche) }
Procedure CurToDest;
Var T : LongInt;
Begin
  If Sel <= 0 Then Exit;
  For T := Sel - 1 DownTo 0 Do
    If DestA[T] <> 0 Then
    Begin
      CurTo(T);
      Exit;
    End;
End;

Procedure GameOver(S : LongInt);
Var L, Pts, R : LongInt; T : String;
Begin
  Over := 1; Sel := 0;
  { le dernier pion sorti, puis l'air de fin }
  PlayPair(SN_OFF, EndSnd(S), 40);
  If (S = SH) And (Demo = 0) Then PadRumble(70, 70, 8);
  L := Opp(S);
  Pts := 1;
  If Bd[OffIx(L)] = 0 Then
  Begin
    Pts := 2;
    If Bd[BarIx(L)] > 0 Then Pts := 3;
    For R := 19 To 24 Do If Own(Bd, L, R) > 0 Then Pts := 3;
  End;
  If Demo = 0 Then
  Begin
    If S = SH Then WinsH := WinsH + Pts Else WinsC := WinsC + Pts;
  End;
  If Demo <> 0 Then
  Begin
    If S = SH Then T := 'Les blancs gagnent' Else T := 'Les noirs gagnent';
  End
  Else If S = SH Then T := 'Vous gagnez' Else T := Rival + ' gagne';
  If Pts = 2 Then T := T + ' par gammon (2 points)'
  Else If Pts = 3 Then T := T + ' par backgammon (3 points)'
  Else T := T + ' (1 point)';
  Msg := T + ' !  F2 : nouvelle partie.';
  Wait := 0;
  If Demo <> 0 Then
  Begin
    { demonstration : la partie suivante commence environ 4 s plus tard }
    Inc(DemoGames);
    Msg := 'D' + Chr(130) + 'monstration : ' + T + ' ! Une autre partie suit...';
    Sync;
    Exit;
  End;
  If (Online = 0) And (NetWas = 0) And (PadReady Or (TestMode <> 0)) Then
  Begin
    { manette : pas de boite de message, A ou Start pour rejouer }
    Msg := T + ' !  A, Start ou F2 : nouvelle partie.';
    Sync;
    Exit;
  End;
  Sync;
  If Online <> 0 Then
  Begin
    { resultat au serveur de jeux, puis fin de la partie en ligne }
    If S = SH Then NetClose(1, Pts) Else NetClose(0, 0);
    Dummy := WinStopTimer(Hab, Client, 2);
    Sync;
    Dummy := Ask(T + ' !' + Chr(10) + 'Partie en ligne contre ' + OppName + ' termin' + Chr(130) + 'e.',
                 'Backgammon en ligne', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If NetWas <> 0 Then Exit;
  If Demo = 0 Then
    If Ask(T + ' !' + Chr(10) + 'Parties : vous ' + IStr(WinsH) + ', l''ordinateur ' + IStr(WinsC) + '.' +
           Chr(10) + Chr(10) + 'Une nouvelle partie ?', 'Backgammon', MB_YESNO Or MB_QUERY) = MBID_YES Then
      NewGame;
End;

Procedure HumanRoll;
Begin
  If Not CanRoll Then
  Begin
    Deny;
    Exit;
  End;
  SetDice(1 + Rnd(6), 1 + Rnd(6));
  If CurMax = 0 Then
  Begin
    PlayPair(SN_DICE, SN_PASS, 60);
    Msg := 'Vous avez obtenu ' + DiceText + ' : aucun coup possible, vous passez votre tour.';
    Phase := 2; Wait := 5;
  End
  Else
  Begin
    PlaySnd(SN_DICE);
    Msg := 'Vous avez obtenu ' + DiceText + ' : cliquez un pion blanc, puis sa case d''arriv' + Chr(130) + 'e.';
    If Bd[IBarH] > 0 Then
    Begin
      Sel := 25;
      Msg := 'Vous avez obtenu ' + DiceText + ' : entrez d''abord votre pion de la barre.';
    End;
    CalcDest;
    If CurShow <> 0 Then CurToDest;
  End;
  Sync;
End;

Procedure HumanMove(R, V : LongInt);
Var I : LongInt;
Begin
  If Not Legal(Bd, SH, Dc, CurMax, R, V) Then
  Begin
    Deny;
    Exit;
  End;
  If NTm < 4 Then
  Begin
    TmR[NTm] := R; TmD[NTm] := V;
    Inc(NTm);
  End;
  BHit := DoMv(Bd, SH, R, V);
  I := DieIx(Dc, V);
  DropDie(Dc, Dc, I);
  Dec(CurMax);
  Sel := 0;
  If R = 25 Then Msg := 'Pion entr' + Chr(130) + ' en ' + IStr(R - V) + '.'
  Else If R - V <= 0 Then Msg := 'Pion sorti.'
  Else Msg := 'Pion jou' + Chr(130) + ' de ' + IStr(R) + ' ' + Chr(133) + ' ' + IStr(R - V) + '.';
  If BHit Then Msg := 'Pion noir frapp' + Chr(130) + ' en ' + IStr(R - V) + ' !';
  If Bd[IOffH] = 15 Then
  Begin
    NetSendTurn;
    GameOver(SH);
    Exit;
  End;
  If BHit Then PlaySnd(SN_HIT)
  Else If R - V <= 0 Then PlaySnd(SN_OFF)
  Else PlaySnd(SN_MOVE);
  If (Dc[4] = 0) Or (CurMax <= 0) Then
  Begin
    Phase := 2; Wait := 3;
    Msg := Msg + ' Fin de votre tour (Ctrl+Z : annuler).';
  End
  Else If Bd[IBarH] > 0 Then Sel := 25;
  CalcDest;
  If (CurShow <> 0) And (Sel > 0) Then CurToDest;
  Sync;
End;

Procedure Undo;
Begin
  If (Over <> 0) Or (Turn <> SH) Or (Phase = 0) Or (Demo <> 0) Then
  Begin
    Deny;
    Exit;
  End;
  Bd := TurnB; Dc := TurnDc;
  NTm := 0;
  CurMax := MaxUse(Bd, SH, Dc);
  Phase := 1; Wait := 0; Sel := 0;
  If Bd[IBarH] > 0 Then Sel := 25;
  CalcDest;
  PlaySnd(SN_MOVE);
  Msg := 'Pions du tour remis en place : rejouez ' + DiceText + '.';
  Sync;
End;

{ un pas de l'ordinateur (ou des deux couleurs en demonstration) }
Procedure CpuStep;
Var R, V, T : LongInt; Who : String;
Begin
  If Demo <> 0 Then
  Begin
    If Turn = SH Then Who := 'D' + Chr(130) + 'monstration : les blancs ont'
    Else Who := 'D' + Chr(130) + 'monstration : les noirs ont';
  End
  Else If Turn = SC Then Who := Rival + ' a' Else Who := 'Les blancs ont';
  If Phase = 0 Then
  Begin
    SetDice(1 + Rnd(6), 1 + Rnd(6));
    NLast := 0;
    If Turn = SC Then CpuHit := False;
    If CurMax = 0 Then
    Begin
      PlayPair(SN_DICE, SN_PASS, 60);
      Msg := Who + ' obtenu ' + DiceText + ' : aucun coup possible.';
      Phase := 2; Wait := 4;
    End
    Else
    Begin
      PlaySnd(SN_DICE);
      Msg := Who + ' obtenu ' + DiceText + '.';
      Think(Turn);
      Wait := 2;
    End;
    Exit;
  End;
  If Phase = 1 Then
  Begin
    If IQ < NQ Then
    Begin
      R := QR[IQ]; V := QD[IQ];
      Inc(IQ);
      If Not CanMv(Bd, Turn, R, V) Then Exit;
      BHit := DoMv(Bd, Turn, R, V);
      DropDie(Dc, Dc, DieIx(Dc, V));
      T := R - V;
      If ((Turn = SC) Or (Demo <> 0)) And (T >= 1) And (NLast < 4) Then
      Begin
        LastTo[NLast] := Act(Turn, T);
        Inc(NLast);
      End;
      If BHit Then
      Begin
        CpuHit := Turn = SC;
        If Demo <> 0 Then
        Begin
          If Turn = SC Then Msg := 'D' + Chr(130) + 'monstration : les noirs frappent un pion blanc !'
          Else Msg := 'D' + Chr(130) + 'monstration : les blancs frappent un pion noir !';
        End
        Else If Turn = SC Then Msg := Rival + ' frappe votre pion : il va sur la barre !'
        Else Msg := 'Les blancs frappent un pion noir !';
        If (Turn = SC) And (Demo = 0) Then PadRumble(60, 60, 4);
      End;
      If Bd[OffIx(Turn)] = 15 Then
      Begin
        GameOver(Turn);
        Exit;
      End;
      If BHit Then PlaySnd(SN_HIT)
      Else If T <= 0 Then PlaySnd(SN_OFF)
      Else PlaySnd(SN_MOVE);
      Wait := 1;
    End;
    If IQ >= NQ Then
    Begin
      Phase := 2; Wait := 2;
    End;
    Exit;
  End;
  StartTurn(Opp(Turn));
End;

{ un pas du jeu (tous les StepTicks tics de 50 ms, soit 450 ms) }
Procedure TimerTick;
Begin
  If Over <> 0 Then
  Begin
    If Demo <> 0 Then
    Begin
      Inc(Wait);
      If Wait > 8 Then NewGame;
    End;
    Exit;
  End;
  If Wait > 0 Then
  Begin
    Dec(Wait);
    Exit;
  End;
  If (Online <> 0) And (Turn = SC) And (Phase = 0) Then Exit;   { on attend le tour de l'adversaire }
  If (Turn = SC) Or (Demo <> 0) Then CpuStep
  Else If Phase = 2 Then
  Begin
    NetSendTurn;
    StartTurn(SC);
  End;
  Sync;
End;

{ --- jeu en ligne : debut, reception --- }

{ generateur de la graine commune (lancer d'ouverture identique sur les
  deux postes) }
Function NRnd(N : LongInt) : LongInt;
Begin
  NSeed := (NSeed * 1103515245 + 12345) And $7FFFFFFF;
  NRnd := (NSeed Shr 8) Mod N;
End;

Procedure NetNewGame;
Var K, A, B, Mine, Theirs : LongInt;
Begin
  For K := 0 To 28 Do Bd[K] := 0;
  Bd[24] := 2; Bd[13] := 5; Bd[8] := 3; Bd[6] := 5;
  Bd[1] := -2; Bd[12] := -5; Bd[17] := -3; Bd[19] := -5;
  Over := 0; Sel := 0; NLast := 0; Wait := 0; NQ := 0; IQ := 0; NTm := 0;
  For K := 0 To 25 Do DestA[K] := 0;
  NSeed := NetInf[5] And $7FFFFFFF;
  Repeat
    A := 1 + NRnd(6); B := 1 + NRnd(6);
  Until A <> B;
  If NetSlot = 0 Then Begin Mine := A; Theirs := B; End Else Begin Mine := B; Theirs := A; End;
  Msg := 'Ouverture : vous ' + IStr(Mine) + ', ' + OppName + ' ' + IStr(Theirs) + '. ';
  If Mine > Theirs Then
  Begin
    Turn := SH;
    SetDice(Mine, Theirs);
    Msg := Msg + 'A vous de jouer : cliquez un pion blanc.';
    If CurMax = 0 Then Phase := 2;
  End
  Else
  Begin
    Turn := SC;
    SetDice(Mine, Theirs);
    Phase := 0;
    Msg := Msg + 'Au tour de ' + OppName + '.';
  End;
  Redraw;
End;

Procedure NetStart;
Begin
  If Not NetOpen('BACKGAM', 'Backgammon') Then
  Begin
    If Online = 0 Then Msg := 'Partie en ligne annul' + Chr(130) + 'e.';
    Sync;
    Exit;
  End;
  NetWas := 1; Demo := 0;
  WinsH := 0; WinsC := 0;
  NetNewGame;
  Dummy := WinStartTimer(Hab, Client, 2, 100);
End;

{ fin forcee : abandon ou depart de l'adversaire, connexion perdue, tour
  incoherent }
Procedure NetStop(Why : String; Oc : LongInt);
Begin
  If Oc >= 0 Then NetClose(Oc, 0);
  Online := 0; NetH := 0;
  Dummy := WinStopTimer(Hab, Client, 2);
  If Over = 0 Then Over := 2;
  Sel := 0; Wait := 0;
  Msg := Why;
  Sync;
  Dummy := Ask(Why, 'Backgammon en ligne', MB_OK Or MB_INFORMATION);
End;

{ tour de l'adversaire ('T') : verifie pion par pion, puis rejoue }
Procedure NetTurn(Var B : TNetB; N : LongInt);
Var K, R, V, Mx, Cnt : LongInt; Tb : TBg; Td : TDc; Ok : Boolean;
Begin
  Cnt := B[3];
  Ok := (Turn = SC) And (Phase = 0) And (Over = 0) And (N >= 4 + Cnt * 2) And (Cnt <= 4) And
        (B[1] >= 1) And (B[1] <= 6) And (B[2] >= 1) And (B[2] <= 6);
  If Ok Then
  Begin
    SetDice(B[1], B[2]);
    Tb := Bd; Td := Dc; Mx := CurMax;
    For K := 0 To Cnt - 1 Do
      If Ok Then
      Begin
        R := B[4 + K * 2]; V := B[5 + K * 2];
        If Not Legal(Tb, SC, Td, Mx, R, V) Then Ok := False
        Else
        Begin
          BHit := DoMv(Tb, SC, R, V);
          DropDie(Td, Td, DieIx(Td, V));
          Dec(Mx);
        End;
      End;
    If Ok And (Mx > 0) And (Tb[IOffC] < 15) Then Ok := False;
  End;
  If Not Ok Then
  Begin
    NetStop('Tour incoh' + Chr(130) + 'rent re' + Chr(135) + 'u de ' + OppName + ' : partie arr' + Chr(136) + 't' +
            Chr(130) + 'e.', 2);
    Exit;
  End;
  NLast := 0; CpuHit := False;
  NQ := Cnt; IQ := 0;
  For K := 0 To Cnt - 1 Do
  Begin
    QR[K] := B[4 + K * 2]; QD[K] := B[5 + K * 2];
  End;
  If Cnt = 0 Then
  Begin
    PlayPair(SN_DICE, SN_PASS, 60);
    Msg := OppName + ' a obtenu ' + DiceText + ' et ne peut pas jouer.';
    Phase := 2; Wait := 4;
  End
  Else
  Begin
    PlaySnd(SN_DICE);
    Msg := OppName + ' a obtenu ' + DiceText + '.';
    Phase := 1; Wait := 2;
  End;
  Sync;
End;

{ trames recues (16 au plus par tic de 100 ms, jamais d'attente) }
Procedure NetPoll;
Var T, K, N : LongInt; B : TNetB;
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
      If B[0] = Ord('T') Then NetTurn(B, N)
      Else If B[0] = Ord('O') Then
      Begin
        NetStop(OppName + ' abandonne : vous gagnez la partie en ligne !', 1);
        Exit;
      End;
    End
    Else If (T = NET_PEERLEFT) And (Over = 0) Then
    Begin
      NetStop(OppName + ' a quitt' + Chr(130) + ' la partie : vous gagnez par forfait.', 1);
      Exit;
    End;
  End;
End;

{ une partie en ligne en cours : demander d'abandonner (partie perdue) }
Function LeaveOnline : Boolean;
Begin
  LeaveOnline := True;
  If (Online = 0) Or (Over <> 0) Then Exit;
  If Ask('Une partie en ligne contre ' + OppName + ' est en cours. L''abandonner (partie perdue) ?',
         'Backgammon en ligne', MB_YESNO Or MB_QUERY) = MBID_YES Then
  Begin
    NetBuf[0] := Ord('O');
    NetPut(1);
    NetClose(0, 0);
    Dummy := WinStopTimer(Hab, Client, 2);
  End
  Else LeaveOnline := False;
End;

{ ==================================================================== }
{ Reglages : BACKGAM.INI, a cote de BACKGAM.EXE (sinon C:\)             }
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
  IniPath := S + 'BACKGAM.INI';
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
  IniPut('[Backgammon]');
  IniPut('Niveau=' + IStr(Level));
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
  If Key = 'NIVEAU' Then Level := MaxL(0, MinL(V, 1))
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
  Sync;
End;

{ ==================================================================== }
{ Demonstration : l'ordinateur joue les deux couleurs                   }
{ ==================================================================== }

Var
  StepT : LongInt;                   { tics de 50 ms depuis le dernier pas du jeu }

Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1; PadRepD := 0; StepT := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie contre l'ordinateur }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0; StepT := 0;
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
  PadConn := 0; PadPrev := 0; PadRepD := 0; PadRepT := 0;
End;

{ Aide -> Commandes }
Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : bouton Lancer les d' + Chr(130) + 's (ou clic sur le plateau), puis un pion blanc et sa case ' +
       'd''arriv' + Chr(130) + 'e (point jaune) ou le plateau de sortie.' + Chr(10) + Chr(10));
  LAdd('Clavier : Espace ou Entr' + Chr(130) + 'e (lancer les d' + Chr(130) + 's, puis comme un clic sur la ' +
       'case du curseur), fl' + Chr(138) + 'ches (curseur, cadre bleu), Tab (pion ou case suivante), ' + Chr(144) +
       'chap (d' + Chr(130) + 'choisir), Ctrl+Z (annuler le tour), ');
  LAdd('D (d' + Chr(130) + 'monstration), F2 (nouvelle partie), F1 (r' + Chr(138) + 'gles).' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (curseur), A (lancer ' +
       'les d' + Chr(130) + 's, choisir un pion, le jouer sur la case du curseur), X (pion jouable ou case ' +
       'd''arriv' + Chr(130) + 'e suivante), ');
  LAdd('B (annuler le choix), Y (remettre les pions du tour), Start (nouvelle partie), Affichage (d' + Chr(130) +
       'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue les deux couleurs, un pas toutes les ' +
       '0,45 s ; une autre partie suit la fin. Un clic, une touche, un bouton de la manette ou le menu Partie ' +
       'l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Backgammon - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons et
    Quitter) ; Nouvelle partie, Lancer les des et Annuler s'arretent la }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then
  Begin
    StopDemo;
    If (Id = CM_NEW) Or (Id = CM_ROLL) Or (Id = CM_UNDO) Then Exit;
  End;
  If (NetWas <> 0) And ((Id = CM_NEW) Or (Id = CM_ONLINE) Or (Id = CM_DEMO)) Then
  Begin
    If Not LeaveOnline Then Exit;
    NetWas := 0; WinsH := 0; WinsC := 0;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_ONLINE : NetStart;
    CM_UNDO : Undo;
    CM_ROLL : HumanRoll;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_EASY : SetLevel(0);
    CM_NORMAL : SetLevel(1);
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
        Sync;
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
        Sync;
      End;
    CM_PADINFO : PadStatus;
    CM_KEYS : ShowKeys;
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Vous avez les pions blancs et les menez de la case 24 vers votre jan ' + 'int' + Chr(130) +
           'rieur (cases 1 ' + Chr(133) + ' 6, en bas ' + Chr(133) + ' droite), puis les sortez. Chaque d' +
           Chr(130) + ' fait avancer un pion ');
      LAdd('' + 'd''autant de cases (un double se joue quatre fois) ; il faut jouer le plus de ' + 'd' +
           Chr(130) + 's possible. On ne peut pas aller sur une case tenue par deux ' +
           'pions adverses ou plus ; un pion adverse seul est frapp' + Chr(130));
      LAdd('' + ' et va sur la barre, d''o' + Chr(151) + ' il doit rentrer avant tout autre coup. ' +
           'On sort ses pions quand ils sont tous dans le jan int' + Chr(130) + 'rieur. ' + 'Le premier ' +
           Chr(133) + ' tout sortir gagne (gammon, backgammon : 2 ou 3 points).' + Chr(10) + Chr(10));
      LAdd('' + 'Souris : Lancer les d' + Chr(130) + 's, puis un pion blanc et sa case ' + 'd''arriv' + Chr(130) +
           'e (point jaune). Clavier : Espace (lancer), ' + 'Ctrl+Z (annuler le tour), ' + Chr(144) +
           'chap, F2 (nouvelle partie).' + Chr(10));
      LAdd('Clavier et manette : fl' + Chr(138) + 'ches ou croix (curseur), Entr' + Chr(130) + 'e ou A (lancer, ' +
           'choisir, jouer) ; D' + Chr(130) + 'tails : Aide, Commandes.' + Chr(10) + Chr(10));
      LAdd('Sons : d' + Chr(130) + 's, pion d' + Chr(130) + 'plac' + Chr(130) + ', frapp' + Chr(130) + ', sorti, ' +
           'aucun coup, fin de partie (menu Partie, Sons).');
      Dummy := LMsgBox('Backgammon - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_ABOUT : Dummy := Ask('Backgammon pour OS/2-0 (Presentation Manager), port' + Chr(130) + ' du ' +
                            'prototype BACKGAM.PAS de 7iles, avec les r' + Chr(138) + 'gles compl' + Chr(138) +
                            'tes et un adversaire qui ' + Chr(130) + 'value toutes ses suites de coups ; ' +
                            'sons, manette de jeu et d' + Chr(130) + 'monstration.' +
                            Chr(10) + 'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) +
                            ' par OS2PC.', 'A propos de Backgammon', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

{ case visee : 1..24, 25 (barre), 0 (sortie), -1 (rien) }
Function Target(X, Y : LongInt) : LongInt;
Var C : LongInt;
Begin
  Target := -1;
  If (Y < FT) Or (Y > FB) Then Exit;
  If (X >= BarX) And (X < BarX + PtW) Then Begin Target := 25; Exit; End;
  If (X >= TrayX) And (X < TrayX + 34) Then Begin Target := 0; Exit; End;
  If (X >= FL) And (X < FL + 6 * PtW) Then
  Begin
    C := (X - FL) Div PtW;
    If Y < MidY Then Target := 13 + C Else Target := 12 - C;
  End;
  If (X >= FR) And (X < FR + 6 * PtW) Then
  Begin
    C := (X - FR) Div PtW;
    If Y < MidY Then Target := 19 + C Else Target := 6 - C;
  End;
End;

Procedure BoardClick(T : LongInt);
Begin
  If CanRoll Then
  Begin
    HumanRoll;
    Exit;
  End;
  If Not HumanMoving Then Exit;
  If T < 0 Then Exit;
  If (Sel > 0) And (T = Sel) Then
  Begin
    Sel := 0;
    CalcDest;
    Sync;
    Exit;
  End;
  If (Sel > 0) And (T <= 24) And (DestA[T] <> 0) Then
  Begin
    HumanMove(Sel, DestA[T]);
    Exit;
  End;
  If (T >= 1) And (Own(Bd, SH, T) > 0) Then
  Begin
    If (Bd[IBarH] > 0) And (T <> 25) Then
    Begin
      Deny;
      Msg := 'Entrez d''abord votre pion de la barre.';
      Sel := 25;
    End
    Else If HasMoves(T) Then
    Begin
      Sel := T;
      Msg := 'Cliquez la case d''arriv' + Chr(130) + 'e (point jaune) ou la sortie.';
    End
    Else
    Begin
      Deny;
      Msg := 'Ce pion ne peut pas jouer avec ces d' + Chr(130) + 's.';
    End;
    CalcDest;
    Sync;
    Exit;
  End;
  Deny;
End;

Procedure Click(Mx, My : LongInt);
Var X, Y : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  { la souris cache le curseur du clavier et de la manette }
  If CurShow <> 0 Then
  Begin
    CurShow := 0;
    Sync;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= BdL) And (X <= BdR) And (Y >= BdT) And (Y <= BdB) Then
  Begin
    BoardClick(Target(X, Y));
    Exit;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= 222) And (Y < 252) Then HumanRoll
    Else If (Y >= 258) And (Y < 288) Then Undo
    Else If (Y >= 294) And (Y < 324) Then Command(CM_NEW);
  End;
End;

{ ==================================================================== }
{ Curseur de case (clavier, manette)                                    }
{ ==================================================================== }

{ Dir = 1 gauche, 2 droite, 4 haut, 8 bas (cumulables) ; le premier appui
  ne fait que montrer le curseur }
Procedure MoveCur(Dir : LongInt);
Begin
  If CurShow = 0 Then
  Begin
    CurShow := 1;
    Sync;
    Exit;
  End;
  If ((Dir And 1) <> 0) And (CurC > 0) Then Dec(CurC);
  If ((Dir And 2) <> 0) And (CurC < 13) Then Inc(CurC);
  If (Dir And 4) <> 0 Then CurR := 0;
  If (Dir And 8) <> 0 Then CurR := 1;
  Sync;
End;

{ A, Entree : lancer les des, ou comme un clic sur la case du curseur ;
  un pion choisi : le curseur va a sa premiere case d'arrivee }
Procedure CurAct;
Var Old : LongInt;
Begin
  CurShow := 1;
  If Over <> 0 Then
  Begin
    Command(CM_NEW);
    Exit;
  End;
  If CanRoll Then
  Begin
    HumanRoll;
    Exit;
  End;
  If Not HumanMoving Then Exit;
  Old := Sel;
  BoardClick(CurTarget);
  If (Sel > 0) And (Sel <> Old) And HumanMoving Then CurToDest;
  Sync;
End;

{ X, Tab : le curseur va au pion jouable suivant (ou, un pion choisi, a
  la case d'arrivee suivante), de la barre vers la sortie }
Procedure NextPick;
Var T, K : LongInt; Ok : Boolean;
Begin
  If Not HumanMoving Then
  Begin
    Deny;
    Exit;
  End;
  CurShow := 1;
  T := CurTarget;
  For K := 1 To 26 Do
  Begin
    Dec(T);
    If T < 0 Then T := 25;
    If Sel > 0 Then Ok := (T <= 24) And (DestA[T] <> 0)
    Else Ok := (T >= 1) And (Own(Bd, SH, T) > 0) And HasMoves(T);
    If Ok Then
    Begin
      CurTo(T);
      Sync;
      Exit;
    End;
  End;
  Deny;
End;

{ B, Echap : le pion n'est plus choisi (sauf un pion de la barre) }
Procedure Deselect;
Begin
  If (Sel > 0) And (Bd[IBarH] = 0) Then Sel := 0;
  CalcDest;
  Sync;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> curseur et commandes ; appele a chaque tic par PadPoll
  (et par les essais /TEST avec des etats fabriques) }
Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir : LongInt;
Begin
  Nw := B And Not PadPrev;
  PadPrev := B;
  Dir := 0;
  If ((B And GB_LEFT) <> 0) Or ((Hat >= 5) And (Hat <= 7)) Or (LX < -PadStick) Then Dir := Dir Or 1;
  If ((B And GB_RIGHT) <> 0) Or ((Hat >= 1) And (Hat <= 3)) Or (LX > PadStick) Then Dir := Dir Or 2;
  If ((B And GB_UP) <> 0) Or (Hat = 7) Or (Hat = 0) Or (Hat = 1) Or (LY > PadStick) Then Dir := Dir Or 4;
  If ((B And GB_DOWN) <> 0) Or ((Hat >= 3) And (Hat <= 5)) Or (LY < -PadStick) Then Dir := Dir Or 8;
  { demonstration : un bouton ou une nouvelle direction l'arrete }
  If Demo <> 0 Then
  Begin
    If (Nw <> 0) Or ((Dir <> 0) And (Dir <> PadRepD)) Then
    Begin
      StopDemo;
      PadRepD := Dir; PadRepT := PadRep1;
    End;
    Exit;
  End;
  { curseur : tout de suite, puis repetition }
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    MoveCur(Dir);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      MoveCur(Dir);
    End;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then Command(CM_NEW)
  Else If (Nw And GB_VIEW) <> 0 Then Command(CM_DEMO)
  Else If (Nw And GB_A) <> 0 Then CurAct
  Else If (Nw And GB_B) <> 0 Then Deselect
  Else If (Nw And GB_X) <> 0 Then NextPick
  Else If (Nw And GB_Y) <> 0 Then Undo;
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
    PadConn := Cn; PadRepD := 0; RumbleT := 0;
    If Cn <> 0 Then
    Begin
      PadPrev := GpSt[1];
      Msg := 'Manette ' + IStr(PadIdx + 1) + ' branch' + Chr(130) + 'e' + PadName + '.';
    End
    Else Msg := 'Manette ' + IStr(PadIdx + 1) + ' d' + Chr(130) + 'branch' + Chr(130) + 'e.';
    Sync;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie (50 ms) : manette ; un pas du jeu tous les
  StepTicks tics ; rien tant qu'une boite de message est ouverte }
Procedure Tick;
Begin
  If InDlg > 0 Then Exit;
  PadPoll;
  If InDlg > 0 Then Exit;
  Inc(StepT);
  If StepT >= StepTicks Then
  Begin
    StepT := 0;
    TimerTick;
  End;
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
    If Vk = VK_LEFT Then Begin MoveCur(1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveCur(2); Exit; End;
    If Vk = VK_UP Then Begin MoveCur(4); Exit; End;
    If Vk = VK_DOWN Then Begin MoveCur(8); Exit; End;
    If Vk = VK_TAB Then Begin NextPick; Exit; End;
    If (Vk = VK_SPACE) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then
    Begin
      If CanRoll Or (Over <> 0) Or (CurShow <> 0) Then CurAct Else HumanRoll;
      Exit;
    End;
    If Vk = VK_ESC Then
    Begin
      Deselect;
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And KC_ALT) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If Ch = 32 Then
  Begin
    If CanRoll Or (Over <> 0) Or (CurShow <> 0) Then CurAct Else HumanRoll;
  End
  Else If (Ch = 68) Or (Ch = 100) Then Command(CM_DEMO)      { D : demonstration }
  Else KeyChar := False;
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
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then Tick Else If Lo16(Mp1) = 2 Then NetPoll;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : If LeaveOnline Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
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

{ energie moyenne du dernier assemblage entre A et B (echantillons) }
Function MixEnergy(A, B : LongInt) : LongInt;
Var K, S, Base : LongInt;
Begin
  S := 0; Base := MixCur * MixMax;
  If B > LastSndLen Then B := LastSndLen;
  For K := A To B - 1 Do S := S + Abs(MixOut[Base + K] - 128);
  If B > A Then MixEnergy := S Div (B - A) Else MixEnergy := 0;
End;

{ energie moyenne du son N entre A et B ms }
Function SndEnergy(N, A, B : LongInt) : LongInt;
Var K, S, I0, I1 : LongInt;
Begin
  S := 0;
  I0 := SndRate * A Div 1000; I1 := MinL(SndRate * B Div 1000, SndLen[N]);
  For K := I0 To I1 - 1 Do S := S + Abs(SndBuf[SndOfs[N] + K] - 128);
  If I1 > I0 Then SndEnergy := S Div (I1 - I0) Else SndEnergy := 0;
End;

Procedure Pad(B, Hat, LX, LY : LongInt);
Begin
  PadApply(B, Hat, LX, LY);
End;

Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

Procedure Key(Fl, Vk, Ch : LongInt);
Begin
  Dummy := Ord(KeyChar(Fl, (Vk Shl 16) Or Ch));
End;

{ position de depart, aux blancs de lancer les des }
Procedure StdPos;
Var K : LongInt;
Begin
  For K := 0 To 28 Do Bd[K] := 0;
  Bd[24] := 2; Bd[13] := 5; Bd[8] := 3; Bd[6] := 5;
  Bd[1] := -2; Bd[12] := -5; Bd[17] := -3; Bd[19] := -5;
  Over := 0; Sel := 0; NLast := 0; Wait := 0; NQ := 0; IQ := 0; NTm := 0;
  For K := 0 To 25 Do DestA[K] := 0;
  Turn := SH; Phase := 0; StepT := 0;
End;

{ pions de chaque couleur (sur le plateau, la barre, sortis) }
Function Total(S : LongInt) : LongInt;
Var R, N : LongInt;
Begin
  N := Bd[BarIx(S)] + Bd[OffIx(S)];
  For R := 1 To 24 Do N := N + OwnP(Bd, S, R);
  Total := N;
End;

{ partie de demonstration complete au niveau L ; rend le nombre de tics }
Function DemoGame(L : LongInt; Var Steps, Gap, Mute, Hits : LongInt) : LongInt;
Var T, Last, G0, S0, K, Sig, OldSig : LongInt;
Begin
  Level := L;
  Demo := 0; StartDemo;
  T := 0; Steps := 0; Gap := -1; Last := -1; Mute := 0; Hits := 0;
  G0 := DemoGames;
  OldSig := 0;
  For K := 0 To 28 Do OldSig := OldSig * 7 + Bd[K];
  While (DemoGames = G0) And (T < 200000) Do
  Begin
    S0 := SndCount;
    Tick; Inc(T);
    Sig := 0;
    For K := 0 To 28 Do Sig := Sig * 7 + Bd[K];
    If Sig <> OldSig Then
    Begin
      { un pion a bouge : ecart avec le pas precedent, son joue }
      If Last >= 0 Then
        If (Gap < 0) Or (T - Last < Gap) Then Gap := T - Last;
      Last := T;
      Inc(Steps);
      If SndCount = S0 Then Inc(Mute);
      If (LastSnd = SN_HIT) And (SndCount <> S0) Then Inc(Hits);
      OldSig := Sig;
    End;
    If (Total(SH) <> 15) Or (Total(SC) <> 15) Then
    Begin
      Bad('pions perdus : ' + IStr(Total(SH)) + ' blancs, ' + IStr(Total(SC)) + ' noirs');
      T := 200000;
    End;
  End;
  DemoGame := T;
End;

Procedure RunTests;
Var K, T, L, E, A, S0, D0, Steps, Gap, Mute, Hits, W0, W1 : LongInt; Ok : Boolean;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('BACKGAM /TEST : Backgammon (sons, manette, demonstration)');
  Frame := 0; Client := 0; InDlg := 0; Demo := 0; Level := 1; SoundOn := 1;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes des ' + IStr(SndPeak(SN_DICE)) + ', pion ' +
         IStr(SndPeak(SN_MOVE)) + ', frappe ' + IStr(SndPeak(SN_HIT)) + ', sortie ' + IStr(SndPeak(SN_OFF)) +
         ', refus ' + IStr(SndPeak(SN_DENY)) + ', passe ' + IStr(SndPeak(SN_PASS)) + ', victoire ' +
         IStr(SndPeak(SN_WIN)) + ', defaite ' + IStr(SndPeak(SN_LOSE)));
  { des : les chocs du cornet (0-260 ms) et ceux du plateau (300-470 ms) }
  E := SndEnergy(SN_DICE, 0, 260); A := SndEnergy(SN_DICE, 300, 470);
  ComLog('  des : energie du cornet ' + IStr(E) + ', du plateau ' + IStr(A) + ' ; duree ' +
         IStr(SndLen[SN_DICE] * 1000 Div SndRate) + ' ms');
  If (E < 2) Or (A < 4) Then Bad('son des des trop faible');
  If SndLen[SN_MOVE] * 1000 Div SndRate > 150 Then Bad('son du pion trop long');
  PlayPair(SN_OFF, SN_WIN, 40);
  L := LastSndLen;
  If L < SndLen[SN_OFF] + SndLen[SN_WIN] Then Bad('sortie + victoire trop court : ' + IStr(L));
  E := MixEnergy(L - SndLen[SN_WIN], L);
  If E < 5 Then Bad('air de victoire muet apres la sortie (' + IStr(E) + ')');
  If LastSnd <> SN_WIN Then Bad('dernier son');
  ComLog('  sortie + victoire : ' + IStr(L) + ' echantillons (' + IStr(L * 1000 Div SndRate) + ' ms), crete ' +
         IStr(LastSndPeak));
  Verdict('sons (' + IStr(NSnd) + ' sons : des, pion, frappe, sortie, refus, passe, victoire, defaite)');

  { TEST2 : curseur et clavier }
  For K := 0 To 25 Do
  Begin
    CurR := 0; CurC := 0;
    CurTo(K);
    If CurTarget <> K Then Bad('curseur : case ' + IStr(K) + ' -> ' + IStr(CurTarget));
  End;
  StdPos; CurShow := 0; S0 := SndCount;
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If Phase = 0 Then Bad('Entree n''a pas lance les des');
  If (SndCount <> S0 + 1) Or ((LastSnd <> SN_DICE) And (LastSnd <> SN_PASS)) Then Bad('son des des');
  StdPos; SetDice(3, 1); CalcDest; CurShow := 0;
  If CurMax <> 2 Then Bad('3-1 : deux des a jouer');
  Key(KC_VIRTUALKEY, VK_TAB, 0);
  T := CurTarget;
  If (CurShow = 0) Or (T < 1) Or (T > 24) Or (Own(Bd, SH, T) = 0) Or Not HasMoves(T) Then
    Bad('Tab : pas sur un pion jouable (' + IStr(T) + ')');
  CurTo(8);
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If Sel <> 8 Then Bad('Entree n''a pas choisi le pion de la case 8 (' + IStr(Sel) + ')');
  If CurTarget <> 7 Then Bad('curseur pas sur la premiere arrivee (7) : ' + IStr(CurTarget));
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If (Bd[8] <> 2) Or (Bd[7] <> 1) Or (Dc[4] <> 1) Or (Sel <> 0) Then Bad('8 -> 7 non joue');
  If LastSnd <> SN_MOVE Then Bad('son du pion');
  CurTo(7);
  Key(KC_VIRTUALKEY, VK_RIGHT, 0);
  If CurTarget <> 25 Then Bad('fleche droite vers la barre : ' + IStr(CurTarget));
  Key(KC_VIRTUALKEY, VK_RIGHT, 0);
  If CurTarget <> 6 Then Bad('fleche droite vers 6 : ' + IStr(CurTarget));
  Key(KC_VIRTUALKEY, VK_UP, 0);
  If CurTarget <> 19 Then Bad('fleche haut vers 19 : ' + IStr(CurTarget));
  Key(KC_VIRTUALKEY, VK_DOWN, 0);
  If CurTarget <> 6 Then Bad('fleche bas vers 6 : ' + IStr(CurTarget));
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If Sel <> 6 Then Bad('choix du pion 6');
  Key(KC_VIRTUALKEY, VK_ESC, 0);
  If Sel <> 0 Then Bad('Echap n''a pas annule le choix');
  Key(KC_CTRL Or KC_CHAR, 0, 26);
  If (Bd[8] <> 3) Or (Bd[7] <> 0) Or (Dc[4] <> 2) Then Bad('Ctrl+Z n''a pas remis le tour');
  D0 := DenyN;
  CurTo(1);
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If DenyN <> D0 + 1 Then Bad('clic sur un pion noir non refuse');
  Verdict('clavier (curseur des 26 cases, Entree, Tab, fleches, Echap, Ctrl+Z, refus)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0;
  StdPos; CurShow := 0;
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Phase = 0 Then Bad('A n''a pas lance les des');
  StdPos; SetDice(6, 5); CalcDest; CurShow := 1;
  CurTo(24);
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Sel <> 24 Then Bad('A n''a pas choisi le pion de la case 24');
  If CurTarget <> 18 Then Bad('curseur pas sur 18 : ' + IStr(CurTarget));
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Bd[24] <> 1) Or (Bd[18] <> 1) Then Bad('A n''a pas joue 24 -> 18');
  Pad(GB_RIGHT, -1, 0, 0);
  If CurTarget <> 25 Then Bad('croix droite : ' + IStr(CurTarget));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If CurTarget <> 25 Then Bad('repetition trop tot : ' + IStr(CurTarget));
  Pad(GB_RIGHT, -1, 0, 0);
  If CurTarget <> 19 Then Bad('premiere repetition (300 ms) : ' + IStr(CurTarget));
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If CurTarget <> 20 Then Bad('repetition (150 ms) : ' + IStr(CurTarget));
  Pad(0, -1, 0, 0);
  Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If CurTarget <> 19 Then Bad('chapeau gauche : ' + IStr(CurTarget));
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If CurTarget <> 18 Then Bad('stick gauche : ' + IStr(CurTarget));
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If CurTarget <> 7 Then Bad('stick bas : ' + IStr(CurTarget));
  Pad(0, -1, 5000, 5000); Pad(0, -1, 0, 0);
  If CurTarget <> 7 Then Bad('zone morte du stick : ' + IStr(CurTarget));
  Pad(0, 1, 0, 0); Pad(0, -1, 0, 0);
  If CurTarget <> 25 Then Bad('diagonale haut-droite : ' + IStr(CurTarget));
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  T := CurTarget;
  If (T < 1) Or (T > 24) Or (Own(Bd, SH, T) = 0) Or Not HasMoves(T) Then Bad('X : pas sur un pion jouable (' + IStr(T) + ')');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Sel <> T Then Bad('A apres X : pion non choisi');
  If DestA[CurTarget] = 0 Then Bad('curseur pas sur une case d''arrivee');
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Sel <> T) Or (DestA[CurTarget] = 0) Then Bad('X avec un pion choisi : arrivee suivante');
  Pad(GB_B, -1, 0, 0); Pad(0, -1, 0, 0);
  If Sel <> 0 Then Bad('B n''a pas annule le choix');
  Pad(GB_Y, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Bd[24] <> 2) Or (Bd[18] <> 0) Or (Dc[4] <> 2) Then Bad('Y n''a pas remis les pions du tour');
  Turn := SC; D0 := DenyN;
  Pad(GB_X, -1, 0, 0); Pad(0, -1, 0, 0);
  If DenyN <> D0 + 1 Then Bad('X pendant le tour de l''ordinateur non refuse');
  Pad(GB_MENU, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Over <> 0) Or (Bd[OffIx(SH)] <> 0) Or (Total(SH) <> 15) Then Bad('Start : nouvelle partie');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('A n''a pas arrete la demonstration');
  Pad(GB_VIEW, -1, 0, 0); Pad(0, -1, 0, 0);
  Pad(0, 4, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  { fin de partie a la manette : pas de boite, A rejoue }
  StdPos;
  For K := 1 To 24 Do If Bd[K] > 0 Then Bd[K] := 0;
  Bd[1] := 1; Bd[IOffH] := 14;
  SetDice(2, 1); CalcDest;
  HumanMove(1, 2);
  If Over <> 1 Then Bad('fin de partie non vue');
  Pad(GB_A, -1, 0, 0); Pad(0, -1, 0, 0);
  If (Over <> 0) Or (Total(SH) <> 15) Or (Bd[IOffH] <> 0) Then Bad('A en fin de partie : nouvelle partie');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, Y, Start, Affichage, fin de partie)');

  { TEST4 : demonstration (minuterie simulee, deux niveaux) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  W0 := WinsH; W1 := WinsC;
  For L := 0 To 1 Do
  Begin
    T := DemoGame(L, Steps, Gap, Mute, Hits);
    If Bd[IOffH] = 15 Then S0 := SH Else S0 := SC;
    ComLog('  niveau ' + IStr(L) + ' : ' + IStr(Steps) + ' pions joues, ' + IStr(Hits) + ' frappes, sortis ' +
           IStr(Bd[IOffH]) + '-' + IStr(Bd[IOffC]) + ', ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) +
           ' s), plus court ecart ' + IStr(Gap) + ' tics');
    If Over = 0 Then Bad('niveau ' + IStr(L) + ' : partie non finie');
    If (Bd[IOffH] <> 15) And (Bd[IOffC] <> 15) Then Bad('personne n''a tout sorti');
    If Steps < 15 Then Bad('trop peu de pions joues');
    If Gap < StepTicks Then Bad('ecart entre deux pas : ' + IStr(Gap) + ' tics');
    If Mute <> 0 Then Bad(IStr(Mute) + ' pas sans son');
    If LastSnd <> SN_WIN Then Bad('air de fin de la demonstration');
    Ticks(StepTicks * 10);
    If (Over <> 0) Or (Demo <> 1) Or (Total(SH) <> 15) Then Bad('la partie suivante n''a pas commence');
  End;
  If (WinsH <> W0) Or (WinsC <> W1) Then Bad('la demonstration a compte des parties gagnees');
  Key(KC_CHAR, 0, Ord('x'));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(StepTicks * 3);
  Click(100, 100);
  If Demo <> 0 Then Bad('un clic n''a pas arrete la demonstration');
  StartDemo;
  Command(CM_ROLL);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Key(KC_CHAR, 0, Ord('d'));
  If Demo <> 1 Then Bad('touche D');
  Command(CM_DEMO);
  Verdict('demonstration (2 parties completes, 0,45 s par pas, reprise, arret)');

  { TEST5 : reglages (BACKGAM.INI) et sons de fin de partie }
  IniLine('Son=0'); IniLine('Niveau=0'); IniLine('NumManette=3'); IniLine('Manette=0'); IniLine('Vibrations=0');
  If (SoundOn <> 0) Or (Level <> 0) Or (PadIdx <> 2) Or (PadUse <> 0) Or (PadVib <> 0) Then
    Bad('lecture des reglages');
  IniLine('niveau=9'); IniLine('Son=x');
  If (Level <> 1) Or (SoundOn <> 0) Then Bad('reglage invalide : niveau ' + IStr(Level));
  SoundOn := 1; Level := 1; PadIdx := 0;
  If (EndSnd(SH) <> SN_WIN) Or (EndSnd(SC) <> SN_LOSE) Then Bad('air de fin selon le gagnant');
  { les noirs sortent leur dernier pion : defaite }
  StdPos;
  For K := 1 To 24 Do If Bd[K] < 0 Then Bd[K] := 0;
  Bd[24] := -1; Bd[IOffC] := 14;
  Turn := SC; SetDice(2, 1);
  NQ := 1; IQ := 0; QR[0] := 1; QD[0] := 2;
  W1 := WinsC;
  CpuStep;
  If (Over <> 1) Or (Bd[IOffC] <> 15) Then Bad('sortie du dernier pion noir');
  If LastSnd <> SN_LOSE Then Bad('son de defaite');
  If WinsC <= W1 Then Bad('partie de l''ordinateur non comptee');
  If LastSndLen < SndLen[SN_OFF] + SndLen[SN_LOSE] Then Bad('air de fin absent');
  Verdict('reglages (BACKGAM.INI) et sons de fin de partie');

  ComLog('BACKGAM /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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

Var
  FcF, H0, H1, H2, H3, ScrW, ScrH, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LMsg := ''; Demo := 0; Level := 1; WinsH := 0; WinsC := 0; Turn := 0; Over := 0;
  InDlg := 0; Online := 0; NetH := 0; NetMod := 0; NetWas := 0; NTm := 0;
  Client := 0; Frame := 0;
  TestMode := 0; SoundOn := 1; MdmFn := 0; MixCur := 0; DenyN := 0; LastSnd := -1; SndCount := 0;
  LastSndLen := 0; LastSndPeak := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadRepD := 0; PadRepT := 0;
  CurR := 1; CurC := 7; CurShow := 0; StepT := 0; DemoGames := 0;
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
  Dummy := WinRegisterClass(Hab, Z('BACKGAM'), LongInt(@MainProc), 0, 0);
  FcF := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@FcF), Z('BACKGAM'), Z2('Backgammon'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_ROLL, '~Lancer les d' + Chr(130) + 's' + Chr(9) + 'Espace');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler le tour' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ONLINE, 'Jouer en ~ligne...');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_EASY, '~Facile');
  MItem(MIS_TEXT, 0, CM_NORMAL, 'N~ormal');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 13);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Backgammon');
  MenuClose(H2, 3);
  MenuClose(H0, 3);
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScrW - Fw) Div 2; Y := (ScrH - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScrH - Fh;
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
