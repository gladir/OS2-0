{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype), 2026 (OS/2-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: 421 - jeu de des traditionnel francais pour le
                Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program Game421;

{$R-,S-,I-}
{$OPTIMIZATION REGVAR,PEEPHOLE}

{ Compilation : OS2PC 421.PAS   (produit 421.EXE)

  Portage vers OS/2-0 du prototype 421.PAS du depot 7iles (Turbo Pascal
  et BGI) : fenetre de Presentation Manager avec menus, piste de 421 en
  bois et feutre vert, des en relief qui roulent, jetons, panneau des
  joueurs, barre d'etat et apparence d'OS/2.

  Regles (comme le prototype) : chaque joueur a 21 jetons et trois des ;
  a chaque manche, il lance les trois des jusqu'a trois fois, en gardant
  ceux qu'il veut entre les lancers. Combinaisons : 421 (10 points, la
  meilleure), brelans 111 a 666 (8 points), suites 654, 543, 432, 321
  (6 points) ; sinon chaque as compte 1 point. La meilleure main gagne la
  manche : sur un 421, chaque autre joueur lui donne 2 jetons ; sur un
  brelan ou une suite, 1 jeton. Apres 11 manches (ou quand un joueur n'a
  plus de jetons), celui qui a le plus de jetons gagne la partie.

  Differences avec le prototype : le gagnant d'une manche recoit les
  jetons payes ; les suites font payer un jeton (comme l'annoncait le
  prototype) ; une egalite ne fait payer personne ; l'ordinateur s'arrete
  sur une combinaison ; une partie se joue contre 1, 2 ou 3 adversaires.

  Clavier : Espace (lancer les des non gardes), 1 2 3 (garder ou
  relancer un de), fleches gauche et droite (curseur de de), G (garder
  ou relancer le de du curseur), Entree (garder la main et passer), F2
  ou N (nouvelle partie), D (demonstration), F1 (regles). Souris :
  cliquer un de pour le garder, les boutons du panneau.
  Parametres : /SEED:n (parties reproductibles) ; /AUTO (demarre en mode
  Demonstration ; avant la demande 200 : l'ordinateur jouait votre main,
  ce que fait toujours Options -> L'ordinateur joue pour moi) ; /OPP:n
  (1 a 3 adversaires) ; /NOSOUND (sans les sons) ; /TEST (essais sans
  fenetre, resultat sur le port serie COM1) ; /BENCH (demande 341 :
  mesure, sans fenetre, des sons, de la table du meneur, de 1400 manches
  et de 4 parties de demonstration, trois tours ; temps et empreintes sur
  COM1).

  Ordinateur (demande 200) : il compte en jetons. Au demarrage, une
  table des 56 mains (trois des tries) est calculee, quatre mains par
  tic de la minuterie (140 ms en tout dans QEMU) : pour chaque main T,
  la meilleure facon de jouer d'un adversaire qui joue ensuite (ses
  trois lancers, moyenne exacte de chaque decision), d'ou ce que gagne en
  moyenne le joueur qui s'est arrete sur T (LeadV) et la probabilite que
  T tienne (LeadP). A chaque decision, la valeur d'une main finale
  depend de la meilleure main deja jouee dans la manche et des joueurs
  qui restent (le dernier compte exactement les jetons qu'il gagne ou
  paie) ; il compare alors s'arreter et les sept facons de garder des
  des par la moyenne exacte sur tous les resultats des des relances (et,
  a deux lancers restants, de la meilleure decision au lancer suivant).
  Une main sans combinaison ne rapporte aucun jeton a qui gagne la
  manche avec elle : l'ordinateur relance donc vers le 421 ou un brelan
  plutot que de garder deux as, et le dernier joueur relance une main
  battue mais garde une suite qui suffit. Le meme ordinateur joue les
  adversaires, "L'ordinateur joue pour moi" et la demonstration ; dans
  l'essai /TEST il gagne des jetons contre l'ancienne strategie
  (s'arreter sur une combinaison, sinon garder 1, 2 et 4), a deux comme
  a quatre.

  Sons (demande 200). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello et le Yahtzee : sans elle, ou sans carte son (MDMPLAY rend
  5053, et le jeu cesse alors de l'appeler), le jeu reste muet et rien
  n'attend. Les sons sont fabriques en memoire au demarrage (8 bits,
  11025 Hz, aucun fichier : ondes triangulaires et bruit, AccTone,
  AccBake). Lancer : le cornet secoue (des chocs serres) puis les des
  qui tombent sur le feutre et rebondissent, d'autant plus de chocs
  qu'on lance de des (un, deux ou trois) ; de garde : un clic qui monte
  (qui descend quand on le relance) ; garder la main : un petit choc de
  bois ; 421 obtenu : une fanfare ; brelan : un arpege ; suite : trois
  notes qui montent ; fin de manche : un clic de jeton par jeton paye
  (huit au plus), puis deux notes qui montent (manche gagnee), qui
  descendent (perdue) ou deux notes pareilles (egalite) ; fin de partie :
  une cadence (victoire) ou trois notes qui descendent ; geste refuse :
  deux notes douces. Les sons sont places dans une ligne de temps (Live)
  et rejoues avec la fin des sons deja partis, comme dans le Billard
  (MDM ne joue qu'un son a la fois : rien n'est coupe net). Partie ->
  Sons coupe ou remet les sons.

  Manette de jeu (demande 200, menu Manette), comme le Yahtzee :
  GAMEPAD.DLL est chargee au demarrage par DosLoadModule et ses
  fonctions cherchees par nom ; sans elle, le menu Manette est grise
  (sauf "Etat de la manette..."). GpPoll est appele a chaque tic
  (50 ms) ; PadApply traduit l'etat lu : croix, chapeau ou stick gauche,
  gauche et droite, deplacent le curseur de de (barre bleue au-dessus du
  de) ; repetition apres 300 ms, puis toutes les 150 ms. A lance les des
  non gardes (en fin de manche : manche suivante, en fin de partie :
  nouvelle partie), X garde ou relance le de du curseur, Y garde la main
  (passe), B relance tous les des gardes, Start (Menu) commence une
  nouvelle partie, Affichage (View) lance la demonstration. Vibrations
  (option) : geste refuse, 421, partie finie.

  Demonstration (demande 200, Partie -> Demonstration, ou D) :
  l'ordinateur joue tous les joueurs ("Ordi 1" a "Ordi 4") avec la
  strategie ci-dessus, a un rythme lisible (0,7 s avant chaque decision,
  les des gardes montres 0,6 s avant le lancer, le roulement 0,6 s), avec
  les sons ; une manche finie, la suivante commence 2,5 s plus tard, une
  partie finie, la suivante 4 s plus tard. Un clic, une touche, un
  bouton (ou la croix) de la manette, ou une commande du menu Partie ou
  Options arrete la demonstration : une nouvelle partie commence. Le
  titre de la fenetre devient "421 - Demonstration".

  Reglages : 421.INI, a cote de 421.EXE (adversaires, sons, manette,
  vibrations, numero de la manette), lu au demarrage et ecrit a chaque
  changement ; sur le CD-ROM (lecture seule), l'ecriture echoue sans
  bruit. }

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
  VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_LEFT = $15; VK_RIGHT = $17; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  CM_NEW = 101; CM_ROLL = 102; CM_KEEP = 103; CM_QUIT = 104; CM_AUTO = 105; CM_DEMO = 106; CM_SOUND = 107;
  CM_OPP1 = 111;                    { CM_OPP1 .. CM_OPP1 + 2 : 1 a 3 adversaires }
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; roulement : 12 tics ; attentes de l'ordinateur
    (en tics) ; attentes de la demonstration entre les manches et les
    parties }
  TickMs = 50; AnimTics = 12; WThink = 14; WHold = 12; DemoRound = 50; DemoGame = 80;
  MaxPl = 4; MaxRounds = 11; StartTokens = 21;
  S421 = 10; SBrelan = 8; SSuite = 6;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_ROLL = 0;                   { 0 a 2 : un a trois des lances }
  SN_HOLD = 3; SN_FREE = 4; SN_PASS = 5; SN_421 = 6; SN_BRELAN = 7; SN_SUITE = 8; SN_TOKEN = 9;
  SN_WIN = 10; SN_LOSE = 11; SN_TIE = 12; SN_GWIN = 13; SN_GLOSE = 14; SN_DENY = 15; NSnd = 16;
  AccMax = 20000; LiveMax = 44100;
  { disposition (zone client, Y vers le bas) }
  TX = 8; TY = 8; TW = 440; THt = 382;   { piste }
  Ds = 48; DGap = 8;                      { des }
  PnX = 460; PW = 140;
  CWant = 608; CHWant = 420;
  { hauteur des chocs des des (pseudo-hasard fixe) }
  RollHz : Array[0..15] Of LongInt = (2300, 1700, 2600, 1900, 2100, 1500, 2450, 1800, 2000, 2700, 1650, 2200,
                                      1950, 2400, 1750, 2050);

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  NPl, Cur, RoundNo, Phase, Winner, Seed, Anim, AutoMe, NOpp, Paid : LongInt;
  { Phase : 0 on joue, 1 fin de manche (resultat), 2 fin de partie }
  Demo, DemoWait, Modal, TestMode, DenyN, DieSel, CurOn, CpuStep, Wait, NRolls, NGames, NRoundsP : LongInt;
  PName : Array[0..MaxPl - 1] Of String[16];
  Tokens, RollsLeft, PScore, Played : Array[0..MaxPl - 1] Of LongInt;
  Dice, Hold : Array[0..MaxPl - 1, 1..3] Of LongInt;
  Msg, ResMsg : String;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..1023] Of Byte;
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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Type
  PByte = ^Byte;
  PLong = ^LongInt;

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

{ mot de 4 octets lu d'un coup (meme valeur que les quatre octets un par un) }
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
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

Function Rnd(N : LongInt) : LongInt; Register;
Begin
  Seed := (Seed * 1103515245 + 12345) And $7FFFFFFF;
  Rnd := (Seed Shr 8) Mod N;
End;

Function MinL(A, B : LongInt) : LongInt; Register;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt; Register;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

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

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';

{ ==================================================================== }
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL                                                               }
{ ==================================================================== }

Var
  SndBuf : Array[0..119999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen, SndCnt : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, NoiseR, LastSnd : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays : LongInt;
  SeqAt : Array[0..2] Of LongInt;        { debut des morceaux de la derniere fin de manche }

{ onde triangulaire : phase sur 16 bits, amplitude Vol }
Function Tri(Ph, Vol : LongInt) : LongInt; Register;
Begin
  Ph := Ph And $FFFF;
  If Ph < 32768 Then Tri := Ph * Vol Div 16384 - Vol
  Else Tri := Vol - (Ph - 32768) * Vol Div 16384;
End;

Procedure AccClear(Ms : LongInt); Register;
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
Procedure AccBake(N : LongInt); Register;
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

{ un choc de de : petit bruit et note breve (Hz F, force Vol) }
Procedure Knock(AtMs, F, Vol : LongInt); Register;
Begin
  AccTone(AtMs, 6, 0, 0, Vol * 3 Div 5, 2);
  AccTone(AtMs, 20, F, F - 350, Vol, 0);
End;

Procedure MakeSounds;
Var N, I, T, K : LongInt;
Begin
  NSndBuf := 0; NoiseR := 4211;
  { lancer de N des (560 ms au plus, le roulement en dure 600) : le
    cornet secoue (2 + 2 N chocs serres, sourds), puis les des tombent
    sur le feutre (un choc sourd chacun) et rebondissent (deux ou trois
    chocs de plus en plus faibles et rapproches par de) }
  For N := 1 To 3 Do
  Begin
    AccClear(560);
    K := 2 + 2 * N;
    For I := 0 To K - 1 Do
    Begin
      T := I * 150 Div K;
      AccTone(T, 10, 0, 0, 28, 2);
      AccTone(T, 16, 900 + RollHz[(I + N) Mod 16] Div 4, 700, 34, 0);
    End;
    T := 190;
    For I := 0 To N - 1 Do
    Begin
      { chute : choc sourd sur le feutre, puis le de claque }
      AccTone(T + I * 45, 60, 170, 110, 60, 0);
      Knock(T + I * 45, RollHz[(I * 5 + N) Mod 16], 60);
      { rebonds }
      For K := 1 To 3 Do
        If (K < 3) Or (I = N - 1) Then
          Knock(T + I * 45 + K * (75 - K * 12), RollHz[(I * 3 + K + N * 2) Mod 16], 52 - K * 12);
    End;
    AccBake(SN_ROLL + N - 1);
  End;
  { de garde : clic qui monte ; relance : clic qui descend }
  AccClear(70);
  AccTone(0, 6, 0, 0, 25, 2);
  AccTone(0, 60, 900, 1400, 60, 0);
  AccBake(SN_HOLD);
  AccClear(70);
  AccTone(0, 6, 0, 0, 25, 2);
  AccTone(0, 60, 1300, 850, 55, 0);
  AccBake(SN_FREE);
  { garder la main : petit choc de bois (les des poses sur la piste) }
  AccClear(110);
  AccTone(0, 8, 0, 0, 35, 2);
  AccTone(0, 90, 420, 300, 70, 0);
  AccTone(0, 25, 1250, 1150, 25, 0);
  AccBake(SN_PASS);
  { 421 : fanfare (sol do mi sol, trille, accord tenu) }
  AccClear(1350);
  AccTone(0, 105, 392, 392, 65, 1);
  AccTone(110, 105, 523, 523, 65, 1);
  AccTone(220, 105, 659, 659, 65, 1);
  AccTone(330, 210, 784, 784, 65, 1);
  For I := 0 To 5 Do AccTone(550 + I * 55, 50, 1047 + (I And 1) * 128, 1047 + (I And 1) * 128, 45, 1);
  AccTone(880, 460, 1047, 1047, 55, 1);
  AccTone(880, 460, 784, 784, 30, 1);
  AccTone(880, 460, 523, 523, 30, 1);
  AccBake(SN_421);
  { brelan : arpege (do mi sol do) }
  AccClear(560);
  AccTone(0, 100, 523, 523, 60, 1);
  AccTone(100, 100, 659, 659, 60, 1);
  AccTone(200, 100, 784, 784, 60, 1);
  AccTone(300, 250, 1047, 1047, 60, 1);
  AccBake(SN_BRELAN);
  { suite : trois notes qui montent (re mi fa#) }
  AccClear(430);
  AccTone(0, 95, 587, 587, 58, 1);
  AccTone(100, 95, 659, 659, 58, 1);
  AccTone(200, 220, 740, 740, 58, 1);
  AccBake(SN_SUITE);
  { jeton : deux petits claquements de plastique }
  AccClear(60);
  AccTone(0, 3, 0, 0, 40, 2);
  AccTone(0, 22, 2900, 2700, 55, 0);
  AccTone(14, 20, 2000, 1900, 40, 0);
  AccBake(SN_TOKEN);
  { manche gagnee : deux notes qui montent (sol do) }
  AccClear(360);
  AccTone(0, 110, 784, 784, 60, 1);
  AccTone(115, 230, 1047, 1047, 60, 1);
  AccBake(SN_WIN);
  { manche perdue : deux notes qui descendent (mi do) }
  AccClear(420);
  AccTone(0, 150, 330, 330, 60, 1);
  AccTone(160, 250, 262, 262, 60, 1);
  AccBake(SN_LOSE);
  { egalite : deux notes pareilles }
  AccClear(340);
  AccTone(0, 130, 523, 523, 50, 1);
  AccTone(150, 180, 523, 523, 50, 1);
  AccBake(SN_TIE);
  { partie gagnee : cadence (fa sol do, accord) }
  AccClear(1350);
  AccTone(0, 220, 698, 698, 60, 1);
  AccTone(230, 220, 784, 784, 60, 1);
  AccTone(460, 850, 1047, 1047, 60, 1);
  AccTone(460, 850, 659, 659, 30, 1);
  AccTone(460, 850, 523, 523, 30, 1);
  AccBake(SN_GWIN);
  { partie perdue : trois notes qui descendent }
  AccClear(1150);
  AccTone(0, 240, 392, 392, 65, 1);
  AccTone(250, 240, 330, 330, 65, 1);
  AccTone(500, 620, 262, 262, 70, 1);
  AccBake(SN_GLOSE);
  { geste refuse : deux notes douces }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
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
Procedure SndAt(N, DelayMs, Vol : LongInt); Register;
Var K, At, I : LongInt;
Begin
  If (N < 0) Or (N >= NSnd) Then Exit;
  Inc(SndCnt[N]);
  LastSnd := N;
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
Procedure PlaySnd(N : LongInt); Register;
Begin
  SndAt(N, 0, 256);
  SndFlush;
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
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Demo <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
End;

{ ==================================================================== }
{ Combinaisons (celles du prototype)                                    }
{ ==================================================================== }

Procedure SortV(Var D1, D2, D3 : LongInt); Register;
Var T : LongInt;
Begin
  If D1 > D2 Then Begin T := D1; D1 := D2; D2 := T; End;
  If D2 > D3 Then Begin T := D2; D2 := D3; D3 := T; End;
  If D1 > D2 Then Begin T := D1; D1 := D2; D2 := T; End;
End;

Procedure Sort3(P : LongInt; Var D1, D2, D3 : LongInt);
Begin
  D1 := Dice[P, 1]; D2 := Dice[P, 2]; D3 := Dice[P, 3];
  SortV(D1, D2, D3);
End;

{ points de trois des tries }
Function ScoreS(D1, D2, D3 : LongInt) : LongInt; Register;
Var S : LongInt;
Begin
  If (D1 = 1) And (D2 = 2) And (D3 = 4) Then S := S421
  Else If (D1 = D2) And (D2 = D3) Then S := SBrelan
  Else If (D2 = D1 + 1) And (D3 = D2 + 1) Then S := SSuite
  Else
  Begin
    S := 0;
    If D1 = 1 Then Inc(S);
    If D2 = 1 Then Inc(S);
    If D3 = 1 Then Inc(S);
  End;
  ScoreS := S;
End;

Function CalcScore(P : LongInt) : LongInt; Register;
Var D1, D2, D3 : LongInt;
Begin
  Sort3(P, D1, D2, D3);
  CalcScore := ScoreS(D1, D2, D3);
End;

{ force pour departager : combinaison puis valeur (111 avant 666, etc.) ;
  trois des dans n'importe quel ordre }
Function StrengthV(D1, D2, D3 : LongInt) : LongInt; Register;
Var S : LongInt;
Begin
  SortV(D1, D2, D3);
  S := ScoreS(D1, D2, D3) * 1000;
  If (S Div 1000 = SBrelan) And (D1 = 1) Then S := S + 700
  Else If S Div 1000 = SBrelan Then S := S + D1 * 100
  Else If S Div 1000 = SSuite Then S := S + D3 * 100
  Else If S Div 1000 < SSuite Then S := S + D3 * 100 + D2 * 10 + D1;
  StrengthV := S;
End;

Function Strength(P : LongInt) : LongInt; Register;
Begin
  Strength := StrengthV(Dice[P, 1], Dice[P, 2], Dice[P, 3]);
End;

Function ScoreDesc(P : LongInt) : String;
Var D1, D2, D3, S : LongInt;
Begin
  Sort3(P, D1, D2, D3);
  S := CalcScore(P);
  If S = S421 Then ScoreDesc := '421 !'
  Else If S = SBrelan Then
  Begin
    If D1 = 1 Then ScoreDesc := 'Brelan d''as' Else ScoreDesc := 'Brelan de ' + IStr(D1);
  End
  Else If S = SSuite Then ScoreDesc := 'Suite ' + IStr(D3) + IStr(D2) + IStr(D1)
  Else If S = 1 Then ScoreDesc := 'Un as'
  Else If S = 2 Then ScoreDesc := 'Deux as'
  Else ScoreDesc := 'Rien';
End;

{ ==================================================================== }
{ Ordinateur (demande 200) : moyennes exactes, en jetons                }
{ ==================================================================== }

{ Les 56 mains (trois des tries) sont numerotees ; HandOf donne le
  numero d'une main a partir de ses des dans n'importe quel ordre. Les
  valeurs sont en milliemes de jeton.

  Table du meneur (TableStep, faite au demarrage, quelques mains par tic
  de la minuterie) : pour chaque main T, un adversaire qui joue ensuite
  avec ses trois lancers cherche a gagner le plus de jetons possible
  (battre T avec une combinaison qui paie, ou du moins ne pas perdre) ;
  on calcule exactement sa meilleure facon de jouer, puis LeadV[T] : ce
  que gagne en moyenne le joueur qui s'est arrete sur T (Pay de T si T
  tient, moins ce que paie l'adversaire s'il le bat), et LeadP[T] : la
  probabilite (pour mille) que T tienne. Un meneur avec une main sans
  combinaison ne gagne rien (le gagnant d'une manche sans combinaison
  ne recoit pas de jeton) : toutes ces mains se valent pour lui.

  Decision (CpuPlan) : la valeur d'une main finale (UT) depend de la
  meilleure main deja jouee dans la manche (CT) et des joueurs qui
  restent : le dernier joueur compte exactement les jetons (battre CT :
  Pay de sa main par adversaire ; egalite : 0 ; perdre : payer CT) ; un
  autre joueur prend LeadV de sa main s'il mene, et s'il ne mene pas, ce
  que paie en moyenne un spectateur quand CT mene (LeadV[CT] - 2 Pay(CT)
  x LeadP[CT]). Puis, pour s'arreter ou chacune des sept facons de
  garder des des : moyenne exacte sur tous les resultats des des
  relances (et, avec deux lancers restants, de la meilleure decision au
  lancer suivant : table V1 des 56 mains). La force de la main departage
  a peine les choix de meme valeur. }

Var
  HandOf : Array[0..215] Of LongInt;     { (a-1)*36+(b-1)*6+c-1 -> numero de main }
  HD1, HD2, HD3, HStr, HPay, HMul : Array[0..55] Of LongInt;
  UT : Array[0..55] Of LongInt;          { valeur d'une main finale (x 1) }
  V1v, Pol1, Pb1 : Array[0..55] Of LongInt;
  LeadV, LeadP : Array[0..55] Of LongInt;
  CT : LongInt;                          { meilleure force deja jouee dans la manche (-1 : aucune) }
  TabN : LongInt;                        { mains de la table du meneur deja faites (56 : finie) }
  NEval : LongInt;                       { mains examinees (essais) }
  { MaskAvg (demande 341) : pour chaque (D1, D2, D3, Mask), les mains
    obtenues en relancant les des hors de Mask, chacune avec son nombre de
    tirages (au plus 56 au lieu de 216 tirages a parcourir) ; fait au
    premier usage, defait par HandsInit. MaOfs : debut dans MaH / MaC
    plus 1 (0 : pas encore fait), MaN : nombre de mains distinctes }
  MaOfs, MaN : Array[0..1727] Of LongInt;
  MaH, MaC : Array[0..29807] Of Byte;
  MaTop : LongInt;

Function HKey(A, B, C : LongInt) : LongInt; Register;
Begin
  HKey := HandOf[(A - 1) * 36 + (B - 1) * 6 + C - 1];
End;

Procedure HandsInit;
Var A, B, C, D1, D2, D3, N, K : LongInt;
Begin
  N := 0;
  For A := 1 To 6 Do
    For B := A To 6 Do
      For C := B To 6 Do
      Begin
        HD1[N] := A; HD2[N] := B; HD3[N] := C;
        HStr[N] := StrengthV(A, B, C);
        K := ScoreS(A, B, C);
        If K = S421 Then HPay[N] := 2 Else If K >= SSuite Then HPay[N] := 1 Else HPay[N] := 0;
        HMul[N] := 0;
        Inc(N);
      End;
  For A := 1 To 6 Do
    For B := 1 To 6 Do
      For C := 1 To 6 Do
      Begin
        D1 := A; D2 := B; D3 := C;
        SortV(D1, D2, D3);
        For K := 0 To 55 Do
          If (HD1[K] = D1) And (HD2[K] = D2) And (HD3[K] = D3) Then
          Begin
            HandOf[(A - 1) * 36 + (B - 1) * 6 + C - 1] := K;
            Inc(HMul[K]);
          End;
      End;
  TabN := 0;
  For K := 0 To 1727 Do MaOfs[K] := 0;     { (FillChar prendrait EDI : plus de variables en registre ici) }
  MaTop := 0;
End;

{ moyenne (x 216 pour Lvl 0) des valeurs apres avoir relance les des
  hors de Mask (bit K-1 : de K garde) ; Lvl 0 : UT (main finale) ;
  Lvl 1 : V1v (il restera un lancer) ; Lvl 2 : Pb1 ; Lvl 3 : la main
  bat CT (pour mille) }
{ mains distinctes (et leur nombre de tirages) apres la relance des des
  hors de Mask : entree K = ((D1 - 1) * 36 + (D2 - 1) * 6 + D3 - 1) * 8 + Mask }
Procedure MaBuild(K, A1, B1, A2, B2, A3, B3 : LongInt);
Var X1, X2, X3, H, N : LongInt; Cnt : Array[0..55] Of LongInt;
Begin
  For H := 0 To 55 Do Cnt[H] := 0;
  For X1 := A1 To B1 Do
    For X2 := A2 To B2 Do
      For X3 := A3 To B3 Do Inc(Cnt[HandOf[(X1 - 1) * 36 + (X2 - 1) * 6 + X3 - 1]]);
  N := 0;
  MaOfs[K] := MaTop + 1;
  For H := 0 To 55 Do
    If (Cnt[H] > 0) And (MaTop < 29808) Then
    Begin
      MaH[MaTop] := H; MaC[MaTop] := Cnt[H];
      Inc(MaTop); Inc(N);
    End;
  MaN[K] := N;
End;

{ le choix de la table (Case Lvl) se fait une fois, hors des boucles :
  Src est l'adresse de UT, V1v ou Pb1. Chaque main distincte compte pour
  son nombre de tirages : la somme est la meme que sur les tirages un par
  un (meme en arithmetique 32 bits) ; pour Lvl 0, elle est multipliee par
  216 a la fin }
Function MaskAvg(D1, D2, D3, Mask, Lvl : LongInt) : LongInt;
Var A1, B1, A2, B2, A3, B3, Sum, N, J, J0, J1, K, Src, Thr : LongInt; Q : PLong;
Begin
  If (Mask And 1) <> 0 Then Begin A1 := D1; B1 := D1; End Else Begin A1 := 1; B1 := 6; End;
  If (Mask And 2) <> 0 Then Begin A2 := D2; B2 := D2; End Else Begin A2 := 1; B2 := 6; End;
  If (Mask And 4) <> 0 Then Begin A3 := D3; B3 := D3; End Else Begin A3 := 1; B3 := 6; End;
  Sum := 0;
  N := (B1 - A1 + 1) * (B2 - A2 + 1) * (B3 - A3 + 1);
  K := ((D1 - 1) * 36 + (D2 - 1) * 6 + D3 - 1) * 8 + (Mask And 7);
  If MaOfs[K] = 0 Then MaBuild(K, A1, B1, A2, B2, A3, B3);
  J0 := MaOfs[K] - 1; J1 := J0 + MaN[K] - 1;
  If (Lvl >= 0) And (Lvl <= 2) Then
  Begin
    If Lvl = 0 Then Src := LongInt(@UT) Else If Lvl = 1 Then Src := LongInt(@V1v) Else Src := LongInt(@Pb1);
    For J := J0 To J1 Do
    Begin
      Q := Pointer(Src + MaH[J] * 4);
      Sum := Sum + Q^ * MaC[J];
    End;
    If Lvl = 0 Then Sum := Sum * 216;
  End
  Else
  Begin
    Thr := CT;
    For J := J0 To J1 Do
      If HStr[MaH[J]] > Thr Then Sum := Sum + 1000 * MaC[J];
  End;
  NEval := NEval + N;
  MaskAvg := Sum Div N;
End;

{ table V1 (un lancer restant) des 56 mains pour les valeurs UT ;
  Pol1 : facon de garder choisie (7 : s'arreter) }
Procedure BuildV1;
Var H, M, V, B, Bm : LongInt;
Begin
  For H := 0 To 55 Do
  Begin
    B := UT[H] * 216; Bm := 7;
    For M := 6 DownTo 0 Do
    Begin
      V := MaskAvg(HD1[H], HD2[H], HD3[H], M, 0);
      If V > B Then
      Begin
        B := V; Bm := M;
      End;
    End;
    V1v[H] := B; Pol1[H] := Bm;
  End;
End;

{ une main T de la table du meneur }
Procedure TableHand(T : LongInt); Register;
Var H, M, V, B, Bm, Pt, Sv, Sp, Pb : LongInt;
Begin
  CT := HStr[T]; Pt := HPay[T];
  For H := 0 To 55 Do
    If HStr[H] > CT Then UT[H] := HPay[H] * 1000
    Else If HStr[H] = CT Then UT[H] := 0
    Else UT[H] := -Pt * 1000;
  BuildV1;
  For H := 0 To 55 Do
    If Pol1[H] = 7 Then
    Begin
      If HStr[H] > CT Then Pb1[H] := 1000 Else Pb1[H] := 0;
    End
    Else Pb1[H] := MaskAvg(HD1[H], HD2[H], HD3[H], Pol1[H], 3);
  { premier lancer de l'adversaire : les 216 tirages (56 mains comptees
    HMul fois), puis sa meilleure decision a deux lancers }
  Sv := 0; Sp := 0;
  For H := 0 To 55 Do
  Begin
    B := UT[H] * 216; Bm := 7;
    For M := 6 DownTo 0 Do
    Begin
      V := MaskAvg(HD1[H], HD2[H], HD3[H], M, 1);
      If V > B Then
      Begin
        B := V; Bm := M;
      End;
    End;
    If Bm = 7 Then
    Begin
      If HStr[H] > CT Then Pb := 1000 Else Pb := 0;
    End
    Else Pb := MaskAvg(HD1[H], HD2[H], HD3[H], Bm, 2);
    Sv := Sv + B Div 216 * HMul[H];
    Sp := Sp + Pb * HMul[H];
  End;
  LeadV[T] := -(Sv Div 216);
  LeadP[T] := 1000 - Sp Div 216;
End;

{ N mains de plus de la table du meneur (appele a chaque tic jusqu'a la
  fin, et par CpuPlan pour finir la table si besoin) }
Procedure TableStep(N : LongInt); Register;
Begin
  While (N > 0) And (TabN < 56) Do
  Begin
    TableHand(TabN);
    Inc(TabN); Dec(N);
  End;
End;

{ choix de l'ordinateur pour le joueur P : des a garder (bits 0 a 2) ;
  7 : garder la main }
Function CpuPlan(P : LongInt) : LongInt; Register;
Var Q, M, V, B, Best, Lvl, Th, R, PayT, Sp : LongInt;
Begin
  CpuPlan := 7;
  If RollsLeft[P] <= 0 Then Exit;
  TableStep(56);
  CT := -1; Th := -1;
  For Q := 0 To P - 1 Do
    If Strength(Q) > CT Then
    Begin
      CT := Strength(Q); Th := HKey(Dice[Q, 1], Dice[Q, 2], Dice[Q, 3]);
    End;
  If Th >= 0 Then PayT := HPay[Th] Else PayT := 0;
  R := NPl - 1 - P;
  { spectateur : ce que paie en moyenne un joueur qui ne mene pas }
  If Th >= 0 Then Sp := LeadV[Th] - 2 * PayT * LeadP[Th] Else Sp := 0;
  For Q := 0 To 55 Do
  Begin
    If R = 0 Then
    Begin
      If HStr[Q] > CT Then UT[Q] := HPay[Q] * (NPl - 1) * 1000
      Else If HStr[Q] = CT Then UT[Q] := 0
      Else UT[Q] := -PayT * 1000;
    End
    Else If HStr[Q] > CT Then UT[Q] := LeadV[Q]
    Else UT[Q] := Sp;
    UT[Q] := UT[Q] + HStr[Q] Div 1000;
  End;
  If RollsLeft[P] >= 2 Then
  Begin
    BuildV1;
    Lvl := 1;
  End
  Else Lvl := 0;
  Best := 7;
  B := UT[HKey(Dice[P, 1], Dice[P, 2], Dice[P, 3])] * 216;
  For M := 6 DownTo 0 Do
  Begin
    V := MaskAvg(Dice[P, 1], Dice[P, 2], Dice[P, 3], M, Lvl);
    If V > B Then
    Begin
      B := V; Best := M;
    End;
  End;
  CpuPlan := Best;
End;

{ ancienne strategie (avant la demande 200), gardee pour l'essai de
  comparaison : s'arreter sur une combinaison, sinon garder 1, 2 et 4 }
Function OldPlan(P : LongInt) : LongInt; Register;
Var K, V, Ones, M : LongInt; Seen2, Seen4 : Boolean;
Begin
  OldPlan := 7;
  If (RollsLeft[P] <= 0) Or (PScore[P] >= SSuite) Then Exit;
  Ones := 0;
  For K := 1 To 3 Do If Dice[P, K] = 1 Then Inc(Ones);
  Seen2 := False; Seen4 := False; M := 0;
  For K := 1 To 3 Do
  Begin
    V := Dice[P, K];
    If V = 1 Then
    Begin
      If (Ones >= 2) Or Not ((Seen2) And (Seen4)) Then M := M Or (1 Shl (K - 1));
    End
    Else If (V = 2) And Not Seen2 And (Ones <= 1) Then
    Begin
      M := M Or (1 Shl (K - 1)); Seen2 := True;
    End
    Else If (V = 4) And Not Seen4 And (Ones <= 1) Then
    Begin
      M := M Or (1 Shl (K - 1)); Seen4 := True;
    End;
  End;
  OldPlan := M;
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
  Modal := 1;
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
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
{ Dessin (Y vers le bas)                                                }
{ ==================================================================== }

{ position des des du joueur P : 0 en bas (vous), 1 en haut, 2 a droite, 3 a gauche }
Procedure Seat(P : LongInt; Var X, Y : LongInt);
Begin
  Case P Of
    0 : Begin X := TX + (TW - 3 * Ds - 2 * DGap) Div 2; Y := TY + 276; End;
    1 : Begin X := TX + (TW - 3 * Ds - 2 * DGap) Div 2; Y := TY + 46; End;
    2 : Begin X := TX + TW - 3 * Ds - 2 * DGap - 18; Y := TY + 162; End;
  Else
    Begin X := TX + 18; Y := TY + 162; End;
  End;
End;

Procedure Pip(X, Y : LongInt);
Begin
  Disc(X, Y, 5, CLR_BLACK);
  FBar(X - 2, Y - 3, X - 1, Y - 2, CLR_DARKGRAY);
End;

{ de en relief ; Kept : garde (fond jaune, cadre rouge) }
Procedure DrawDie(X, Y, V : LongInt; Kept : Boolean);
Var Bg, L, M, R, T, B : LongInt;
Begin
  If Kept Then Bg := CLR_YELLOW Else Bg := CLR_WHITE;
  FBar(X + 3, Y + 3, X + Ds + 2, Y + Ds + 2, CLR_BLACK);            { ombre }
  FBar(X + 2, Y, X + Ds - 3, Y + Ds - 1, Bg);
  FBar(X, Y + 2, X + Ds - 1, Y + Ds - 3, Bg);
  FBar(X + 1, Y + 1, X + Ds - 2, Y + Ds - 2, Bg);
  FBar(X + 2, Y + Ds - 2, X + Ds - 3, Y + Ds - 2, CLR_PALEGRAY);
  FBar(X + Ds - 2, Y + 2, X + Ds - 2, Y + Ds - 3, CLR_PALEGRAY);
  If Kept Then
  Begin
    Edge(X, Y, X + Ds - 1, Y + Ds - 1, CLR_RED, CLR_RED);
    Edge(X + 1, Y + 1, X + Ds - 2, Y + Ds - 2, CLR_RED, CLR_RED);
  End;
  L := X + 12; M := X + Ds Div 2; R := X + Ds - 13;
  T := Y + 12; B := Y + Ds - 13;
  If V In [1, 3, 5] Then
  Begin
    If V = 1 Then
    Begin
      Disc(M, Y + Ds Div 2, 7, CLR_RED);
      FBar(M - 3, Y + Ds Div 2 - 4, M - 2, Y + Ds Div 2 - 3, CLR_PINK);
    End
    Else Pip(M, Y + Ds Div 2);
  End;
  If V >= 2 Then
  Begin
    Pip(R, T); Pip(L, B);
  End;
  If V >= 4 Then
  Begin
    Pip(L, T); Pip(R, B);
  End;
  If V = 6 Then
  Begin
    Pip(L, Y + Ds Div 2); Pip(R, Y + Ds Div 2);
  End;
End;

Procedure Token(X, Y : LongInt);
Begin
  Disc(X, Y, 6, CLR_BLACK);
  Disc(X, Y, 5, CLR_RED);
  Disc(X, Y, 2, CLR_PINK);
End;

Function HumanTurn : Boolean;
Begin
  HumanTurn := (Phase = 0) And (Cur = 0) And (AutoMe = 0) And (Anim = 0) And (Demo = 0);
End;

{ curseur de de (clavier, manette) : montre seulement quand on s'en sert }
Function CursorShown : Boolean;
Begin
  CursorShown := (Demo = 0) And (Phase = 0) And ((CurOn <> 0) Or PadReady);
End;

{ barre bleue au-dessus du de du curseur (joueur 0) }
Procedure DrawCursor;
Var X, Y, K, C : LongInt;
Begin
  Seat(0, X, Y);
  For K := 1 To 3 Do
  Begin
    If CursorShown And (K = DieSel) Then C := CLR_BLUE Else C := CLR_DARKGREEN;
    FBar(X + (K - 1) * (Ds + DGap) + 4, Y - 5, X + (K - 1) * (Ds + DGap) + Ds - 5, Y - 3, C);
  End;
End;

Procedure DrawPlayer(P : LongInt);
Var X, Y, K, Fg, Ty, Dy : LongInt; S : String;
Begin
  Seat(P, X, Y);
  If (Phase = 0) And (P = Cur) Then Fg := CLR_YELLOW Else Fg := CLR_WHITE;
  If (Phase >= 1) And (P = Winner) Then Fg := CLR_YELLOW;
  S := PName[P] + ' - ' + IStr(Tokens[P]) + ' jetons';
  Ty := Y - 22;
  If (Phase = 0) And (P = Cur) Then
  Begin
    FBar(X - 14, Ty + 4, X - 6, Ty + 11, CLR_YELLOW);
    FBar(X - 6, Ty + 2, X - 5, Ty + 13, CLR_YELLOW);
  End;
  OutTxt(X, Ty, S, Fg, CLR_DARKGREEN);
  For K := 1 To 3 Do DrawDie(X + (K - 1) * (Ds + DGap), Y, Dice[P, K], (Hold[P, K] <> 0) And (Phase = 0));
  If P = 0 Then DrawCursor;
  Dy := Y + Ds + 6;
  If Played[P] <> 0 Then
  Begin
    S := ScoreDesc(P);
    If (Phase = 0) And (P = Cur) Then S := S + ' (' + IStr(RollsLeft[P]) + ' lancer(s))';
    OutTxt(X, Dy, S, CLR_PALEGRAY, CLR_DARKGREEN);
  End;
End;

Procedure DrawTable;
Var P, X, W : LongInt; S : String;
Begin
  { piste : rebord de bois et feutre vert }
  FBar(TX, TY, TX + TW - 1, TY + THt - 1, CLR_BROWN);
  Edge(TX, TY, TX + TW - 1, TY + THt - 1, CLR_YELLOW, CLR_DARKRED);
  Edge(TX + 1, TY + 1, TX + TW - 2, TY + THt - 2, CLR_YELLOW, CLR_DARKRED);
  FBar(TX + 10, TY + 10, TX + TW - 11, TY + THt - 11, CLR_DARKGREEN);
  Edge(TX + 9, TY + 9, TX + TW - 10, TY + THt - 10, CLR_DARKRED, CLR_YELLOW);
  For P := 0 To NPl - 1 Do DrawPlayer(P);
  If (NPl = 2) And (Phase = 0) Then
  Begin
    S := 'Manche ' + IStr(RoundNo) + ' / ' + IStr(MaxRounds);
    OutTxt(TX + (TW - Length(S) * 8) Div 2, TY + 154, S, CLR_PALEGRAY, CLR_DARKGREEN);
  End;
  If Phase >= 1 Then
  Begin
    { resultat de la manche : boite au milieu de la piste }
    W := 300; X := TX + (TW - W) Div 2;
    FBar(X, TY + 172, X + W - 1, TY + 244, CLR_PALEGRAY);
    Edge(X, TY + 172, X + W - 1, TY + 244, CLR_WHITE, CLR_BLACK);
    FBar(X + 2, TY + 174, X + W - 3, TY + 191, CLR_DARKBLUE);
    If Phase = 2 Then S := 'Fin de la partie' Else S := 'Fin de la manche ' + IStr(RoundNo);
    OutTxt(X + (W - Length(S) * 8) Div 2, TY + 175, S, CLR_WHITE, CLR_DARKBLUE);
    If Winner >= 0 Then S := PName[Winner] + ' gagne' Else S := Chr(144) + 'galit' + Chr(130);
    If Length(S) * 16 <= W - 8 Then BigText(X + (W - Length(S) * 16) Div 2, TY + 194, S, CLR_DARKRED, CLR_PALEGRAY)
    Else OutTxt(X + (W - Length(S) * 8) Div 2, TY + 202, S, CLR_DARKRED, CLR_PALEGRAY);
    OutTxt(X + (W - Length(ResMsg) * 8) Div 2, TY + 226, ResMsg, CLR_BLACK, CLR_PALEGRAY);
  End;
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure DrawPanel;
Var P, Y : LongInt; S : String;
Begin
  BigText(PnX + (PW - 3 * 16) Div 2, TY + 2, '421', CLR_DARKRED, CLR_PALEGRAY);
  OutTxt(PnX, TY + 40, 'Manche ' + IStr(RoundNo) + ' / ' + IStr(MaxRounds), CLR_DARKBLUE, CLR_PALEGRAY);
  FBar(PnX, TY + 62, PnX + PW - 1, TY + 64 + NPl * 22, CLR_WHITE);
  Edge(PnX, TY + 62, PnX + PW - 1, TY + 64 + NPl * 22, CLR_DARKGRAY, CLR_WHITE);
  For P := 0 To NPl - 1 Do
  Begin
    Y := TY + 66 + P * 22;
    Token(PnX + 12, Y + 8);
    S := PName[P];
    If P = Cur Then OutTxt(PnX + 24, Y, S, CLR_DARKRED, CLR_WHITE) Else OutTxt(PnX + 24, Y, S, CLR_BLACK, CLR_WHITE);
    S := IStr(Tokens[P]);
    OutTxt(PnX + PW - 8 - Length(S) * 8, Y, S, CLR_BLACK, CLR_WHITE);
  End;
  Y := TY + 160;
  If RollsLeft[0] > 0 Then S := 'Lancer (' + IStr(RollsLeft[0]) + ')' Else S := 'Lancer';
  Button(PnX, Y, PW, 30, S, HumanTurn And (RollsLeft[0] > 0));
  Button(PnX, Y + 36, PW, 30, 'Garder la main', HumanTurn);
  If Phase = 0 Then Button(PnX, Y + 72, PW, 30, 'Manche suivante', False)
  Else If Phase = 1 Then Button(PnX, Y + 72, PW, 30, 'Manche suivante', Demo = 0)
  Else Button(PnX, Y + 72, PW, 30, 'Nouvelle partie', Demo = 0);
  If Demo <> 0 Then
  Begin
    OutTxt(PnX, Y + 116, 'D' + Chr(130) + 'monstration', CLR_DARKRED, CLR_PALEGRAY);
    OutTxt(PnX, Y + 132, 'Clic ou touche :', CLR_DARKGRAY, CLR_PALEGRAY);
    OutTxt(PnX, Y + 148, 'arr' + Chr(136) + 't', CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  OutTxt(PnX, Y + 116, 'Espace : lancer', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, Y + 132, '1 2 3 : garder', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, Y + 148, 'Entr' + Chr(130) + 'e : passer', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, Y + 164, 'F1 : r' + Chr(138) + 'gles', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, Y + 180, Chr(27) + ' ' + Chr(26) + ' G : curseur', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(PnX, Y + 196, 'D : d' + Chr(130) + 'monstration', CLR_DARKGRAY, CLR_PALEGRAY);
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
  DrawTable;
  DrawPanel;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client = 0 Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ne redessine que les des du joueur P (pendant le roulement) }
Procedure DrawDiceNow(P : LongInt);
Var X, Y, K : LongInt;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  Seat(P, X, Y);
  FBar(X, Y, X + 3 * Ds + 2 * DGap + 3, Y + Ds + 3, CLR_DARKGREEN);
  For K := 1 To 3 Do DrawDie(X + (K - 1) * (Ds + DGap), Y, Dice[P, K], Hold[P, K] <> 0);
  If P = 0 Then DrawCursor;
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
  For K := 1 To 3 Do SetMark(CM_OPP1 + K - 1, K = NOpp);
  SetMark(CM_AUTO, AutoMe <> 0);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('421 - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('421'));
End;

{ geste refuse : son doux (ou bip, sans les sons) }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

{ le joueur P est joue par l'ordinateur }
Function IsCpu(P : LongInt) : Boolean; Register;
Begin
  IsCpu := (P <> 0) Or (AutoMe <> 0) Or (Demo <> 0);
End;

{ prefixe des messages de la demonstration }
Function DemoTag : String;
Begin
  If Demo <> 0 Then DemoTag := 'D' + Chr(130) + 'monstration : ' Else DemoTag := '';
End;

{ lance les des non gardes de P : le roulement dure AnimTics tics }
Procedure StartRoll(P : LongInt);
Var K, N : LongInt;
Begin
  If RollsLeft[P] <= 0 Then Exit;
  N := 0;
  For K := 1 To 3 Do If Hold[P, K] = 0 Then Inc(N);
  If N = 0 Then Exit;
  Anim := AnimTics;
  Inc(NRolls);
  PlaySnd(SN_ROLL + N - 1);
End;

{ fin du roulement : valeurs definitives }
Procedure FinishRoll(P : LongInt);
Var K : LongInt;
Begin
  For K := 1 To 3 Do If Hold[P, K] = 0 Then Dice[P, K] := Rnd(6) + 1;
  Dec(RollsLeft[P]);
  Played[P] := 1;
  PScore[P] := CalcScore(P);
End;

{ son de la combinaison obtenue par P }
Procedure ComboSound(P : LongInt);
Begin
  Case PScore[P] Of
    S421 :
      Begin
        PlaySnd(SN_421);
        PadRumble(220, 220, 8);
      End;
    SBrelan : PlaySnd(SN_BRELAN);
    SSuite : PlaySnd(SN_SUITE);
  End;
End;

{ debut du tour du joueur Cur }
Procedure StartTurn;
Begin
  CpuStep := 0; Wait := WThink;
  If DieSel < 1 Then DieSel := 1;
  If DieSel > 3 Then DieSel := 3;
End;

Procedure NewRound;
Var P, K : LongInt;
Begin
  Phase := 0; Cur := 0; Winner := -1; Anim := 0; DemoWait := 0;
  For P := 0 To NPl - 1 Do
  Begin
    RollsLeft[P] := 3; Played[P] := 0; PScore[P] := 0;
    For K := 1 To 3 Do
    Begin
      Dice[P, K] := Rnd(6) + 1; Hold[P, K] := 0;
    End;
  End;
  { premier lancer de chacun, comme le prototype }
  For P := 0 To NPl - 1 Do FinishRoll(P);
  If Demo <> 0 Then Msg := DemoTag + 'manche ' + IStr(RoundNo) + ' (clic ou touche : arr' + Chr(136) + 't).'
  Else If AutoMe <> 0 Then Msg := 'Manche ' + IStr(RoundNo) + ' : ' + ScoreDesc(0) + '. L''ordinateur joue pour vous.'
  Else If PadReady Then Msg := 'Manche ' + IStr(RoundNo) + ' : ' + ScoreDesc(0) + '. Manette : X garde, A lance, ' +
                               'Y garde la main.'
  Else Msg := 'Manche ' + IStr(RoundNo) + ' : ' + ScoreDesc(0) + '. Cliquez les d' + Chr(130) + 's ' + Chr(133) +
              ' garder, puis Lancer (Espace) ou Garder la main (Entr' + Chr(130) + 'e).';
  StartTurn;
  Redraw;
End;

Procedure NewGame;
Var P : LongInt;
Begin
  NPl := NOpp + 1;
  If Demo <> 0 Then
  Begin
    For P := 0 To NPl - 1 Do PName[P] := 'Ordi ' + IStr(P + 1);
  End
  Else
  Begin
    PName[0] := 'Vous';
    If NOpp = 1 Then PName[1] := 'Ordinateur'
    Else For P := 1 To NOpp Do PName[P] := 'Ordi ' + IStr(P);
  End;
  For P := 0 To NPl - 1 Do Tokens[P] := StartTokens;
  RoundNo := 1;
  NewRound;
End;

{ son de fin de manche : un clic par jeton paye (huit au plus), puis
  l'air de la manche, et celui de la fin de partie (Phase = 2) }
Procedure EndSounds;
Var K, T, N, J : LongInt;
Begin
  SeqAt[0] := -1; SeqAt[1] := -1; SeqAt[2] := -1;
  N := MinL(Paid, 8); T := 0;
  If N > 0 Then SeqAt[0] := 0;
  For K := 1 To N Do
  Begin
    SndAt(SN_TOKEN, T, 210);
    T := T + 75;
  End;
  If N > 0 Then T := T + 60;
  If Winner < 0 Then J := SN_TIE
  Else If (Winner = 0) Or (Demo <> 0) Then J := SN_WIN
  Else J := SN_LOSE;
  SeqAt[1] := T * SndRate Div 1000;
  SndAt(J, T, 256);
  T := T + SndLen[J] * 1000 Div SndRate + 60;
  If Phase = 2 Then
  Begin
    If (Winner = 0) Or ((Demo <> 0) And (Winner >= 0)) Then J := SN_GWIN
    Else If Winner < 0 Then J := SN_TIE
    Else J := SN_GLOSE;
    SeqAt[2] := T * SndRate Div 1000;
    SndAt(J, T, 256);
    If J = SN_GWIN Then PadRumble(200, 200, 10) Else PadRumble(120, 120, 6);
  End;
  SndFlush;
End;

Procedure EndRound;
Var P, Best, BestS, N, Pay, Gain : LongInt;
Begin
  Best := -1; BestS := -1; N := 0;
  For P := 0 To NPl - 1 Do
    If Strength(P) > BestS Then
    Begin
      BestS := Strength(P); Best := P; N := 1;
    End
    Else If Strength(P) = BestS Then Inc(N);
  If N > 1 Then Best := -1;
  Winner := Best; Gain := 0;
  If Best >= 0 Then
  Begin
    If PScore[Best] = S421 Then Pay := 2 Else If PScore[Best] >= SSuite Then Pay := 1 Else Pay := 0;
    For P := 0 To NPl - 1 Do
      If (P <> Best) And (Pay > 0) Then
      Begin
        If Tokens[P] < Pay Then
        Begin
          Gain := Gain + Tokens[P]; Tokens[P] := 0;
        End
        Else
        Begin
          Tokens[P] := Tokens[P] - Pay; Gain := Gain + Pay;
        End;
      End;
    Tokens[Best] := Tokens[Best] + Gain;
    If Gain > 0 Then ResMsg := ScoreDesc(Best) + ' : ' + IStr(Gain) + ' jeton(s) gagn' + Chr(130) + '(s)'
    Else ResMsg := ScoreDesc(Best) + ' : aucun jeton';
    Msg := PName[Best] + ' gagne la manche ' + IStr(RoundNo) + ' (' + ScoreDesc(Best) + ').';
  End
  Else
  Begin
    ResMsg := 'Mains de m' + Chr(136) + 'me force : aucun jeton';
    Msg := Chr(144) + 'galit' + Chr(130) + ' ' + Chr(133) + ' la manche ' + IStr(RoundNo) + '.';
  End;
  Paid := Gain;
  Phase := 1;
  Inc(NRoundsP);
  N := 0;
  For P := 0 To NPl - 1 Do If Tokens[P] = 0 Then Inc(N);
  If (RoundNo >= MaxRounds) Or (N > 0) Then
  Begin
    Phase := 2;
    Inc(NGames);
    Best := 0;
    For P := 1 To NPl - 1 Do If Tokens[P] > Tokens[Best] Then Best := P;
    N := 0;
    For P := 0 To NPl - 1 Do If Tokens[P] = Tokens[Best] Then Inc(N);
    If N > 1 Then Winner := -1 Else Winner := Best;
    If (Winner = 0) And (Demo = 0) Then ResMsg := 'Vous gagnez avec ' + IStr(Tokens[0]) + ' jetons !'
    Else If Winner >= 0 Then ResMsg := PName[Winner] + ' : ' + IStr(Tokens[Winner]) + ' jetons'
    Else ResMsg := 'Plusieurs joueurs ' + Chr(133) + ' ' + IStr(Tokens[Best]) + ' jetons';
    If Demo <> 0 Then Msg := DemoTag + 'partie termin' + Chr(130) + 'e : ' + ResMsg + '. Une autre suit.'
    Else Msg := 'Partie termin' + Chr(130) + 'e : ' + ResMsg + ' Espace ou F2 : nouvelle partie.';
    DemoWait := DemoGame;
  End
  Else
  Begin
    If Demo <> 0 Then Msg := DemoTag + Msg
    Else Msg := Msg + ' Espace ou Entr' + Chr(130) + 'e : manche suivante.';
    DemoWait := DemoRound;
  End;
  EndSounds;
  Redraw;
End;

Procedure NextPlayer;
Begin
  Inc(Cur);
  If Cur >= NPl Then
  Begin
    Cur := 0;
    EndRound;
    Exit;
  End;
  StartTurn;
  Msg := DemoTag + PName[Cur] + ' joue...';
  Redraw;
End;

{ un pas de l'ordinateur pour le joueur Cur : decider (garder des des,
  ou garder la main), puis lancer apres avoir montre les des gardes }
Procedure CpuMove;
Var P, M, K, N, Ch : LongInt; S : String;
Begin
  P := Cur;
  If CpuStep = 1 Then
  Begin
    CpuStep := 0;
    StartRoll(P);
    If Anim = 0 Then NextPlayer;
    Exit;
  End;
  M := CpuPlan(P);
  If M = 7 Then
  Begin
    PlaySnd(SN_PASS);
    NextPlayer;
    If Phase = 0 Then Msg := DemoTag + PName[P] + ' garde ' + ScoreDesc(P) + '. ' + PName[Cur] + ' joue...';
    Exit;
  End;
  N := 0; Ch := 0; S := '';
  For K := 1 To 3 Do
  Begin
    If Hold[P, K] <> ((M Shr (K - 1)) And 1) Then Ch := 1;
    Hold[P, K] := (M Shr (K - 1)) And 1;
    If Hold[P, K] <> 0 Then
    Begin
      Inc(N);
      S := S + ' ' + IStr(Dice[P, K]);
    End;
  End;
  If N > 0 Then Msg := DemoTag + PName[P] + ' garde' + S + ' et relance.'
  Else Msg := DemoTag + PName[P] + ' relance les trois d' + Chr(130) + 's.';
  If (Ch <> 0) And (N > 0) Then PlaySnd(SN_HOLD);
  CpuStep := 1; Wait := WHold;
  Redraw;
End;

Procedure HumanRoll;
Begin
  If Not HumanTurn Then
  Begin
    If Phase <> 0 Then Exit;
    Deny;
    Exit;
  End;
  If RollsLeft[0] <= 0 Then
  Begin
    Deny;
    Msg := 'Plus de lancer : Entr' + Chr(130) + 'e pour passer.';
    Redraw;
    Exit;
  End;
  If Hold[0, 1] + Hold[0, 2] + Hold[0, 3] = 3 Then
  Begin
    Deny;
    Msg := 'Les trois d' + Chr(130) + 's sont gard' + Chr(130) + 's : Entr' + Chr(130) + 'e pour passer.';
    Redraw;
    Exit;
  End;
  StartRoll(0);
  Redraw;
End;

Procedure HumanKeep;
Begin
  If Not HumanTurn Then
  Begin
    If Phase = 0 Then Deny;
    Exit;
  End;
  PlaySnd(SN_PASS);
  NextPlayer;
End;

Procedure ToggleKeep(K : LongInt);
Begin
  If Not HumanTurn Then
  Begin
    If Phase = 0 Then Deny;
    Exit;
  End;
  Hold[0, K] := 1 - Hold[0, K];
  If Hold[0, K] <> 0 Then PlaySnd(SN_HOLD) Else PlaySnd(SN_FREE);
  DrawDiceNow(0);
End;

{ relance tous les des gardes (manette, bouton B) }
Procedure FreeAll;
Var K, N : LongInt;
Begin
  If Not HumanTurn Then
  Begin
    If Phase = 0 Then Deny;
    Exit;
  End;
  N := 0;
  For K := 1 To 3 Do
  Begin
    N := N + Hold[0, K];
    Hold[0, K] := 0;
  End;
  If N > 0 Then PlaySnd(SN_FREE) Else Deny;
  DrawDiceNow(0);
End;

{ curseur de de : D = -1 (gauche) ou 1 (droite) }
Procedure MoveDie(D : LongInt);
Begin
  CurOn := 1;
  DieSel := DieSel + D;
  If DieSel < 1 Then DieSel := 1;
  If DieSel > 3 Then DieSel := 3;
  DrawDiceNow(0);
End;

Procedure Continue_;
Begin
  If Phase = 1 Then
  Begin
    Inc(RoundNo);
    NewRound;
  End
  Else If Phase = 2 Then NewGame;
End;

{ un tic (50 ms) : roulement des des, attentes de la demonstration,
  coups de l'ordinateur }
Procedure CpuTick;
Var K : LongInt;
Begin
  If Anim > 0 Then
  Begin
    Dec(Anim);
    If Anim > 0 Then
    Begin
      For K := 1 To 3 Do If Hold[Cur, K] = 0 Then Dice[Cur, K] := Rnd(6) + 1;
      DrawDiceNow(Cur);
    End
    Else
    Begin
      FinishRoll(Cur);
      ComboSound(Cur);
      If Not IsCpu(Cur) Then
      Begin
        Msg := ScoreDesc(0) + '.';
        If RollsLeft[0] > 0 Then Msg := Msg + ' Encore ' + IStr(RollsLeft[0]) + ' lancer(s), ou Entr' + Chr(130) +
                                        'e pour garder.'
        Else Msg := Msg + ' Plus de lancer.';
      End
      Else Msg := DemoTag + PName[Cur] + ' : ' + ScoreDesc(Cur) + '.';
      Redraw;
      Wait := WThink;
      If (Not IsCpu(Cur)) And (RollsLeft[0] = 0) Then NextPlayer;
    End;
    Exit;
  End;
  If Phase <> 0 Then
  Begin
    If (Demo <> 0) And (DemoWait > 0) Then
    Begin
      Dec(DemoWait);
      If DemoWait = 0 Then Continue_;
    End;
    Exit;
  End;
  If Not IsCpu(Cur) Then Exit;
  If Wait > 0 Then
  Begin
    Dec(Wait);
    Exit;
  End;
  CpuMove;
End;

{ ==================================================================== }
{ Reglages : 421.INI, a cote de 421.EXE (sinon C:\)                     }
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
  IniPath := S + '421.INI';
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
  IniPut('[421]');
  IniPut('Adversaires=' + IStr(NOpp));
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
Var Key : String; P, X, E, K : LongInt;
Begin
  P := Pos('=', S);
  If P < 2 Then Exit;
  Key := Copy(S, 1, P - 1);
  For K := 1 To Length(Key) Do Key[K] := UpCase(Key[K]);
  Val(Copy(S, P + 1, 10), X, E);
  If E <> 0 Then Exit;
  If Key = 'ADVERSAIRES' Then
  Begin
    If (X >= 1) And (X <= 3) Then NOpp := X;
  End
  Else If Key = 'SON' Then SoundOn := Ord(X <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(X <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(X <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxL(0, MinL(X - 1, 3));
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

{ ==================================================================== }
{ Demonstration                                                         }
{ ==================================================================== }

{ Partie -> Demonstration : l'ordinateur joue tous les joueurs }
Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1; PadRepD := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0;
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

Function Hex4(X : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do S := S + Copy('0123456789ABCDEF', ((X Shr (K * 4)) And 15) + 1, 1);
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
  LAdd('Souris : cliquer un d' + Chr(130) + ' pour le garder (ou le relancer), les boutons Lancer, Garder la ' +
       'main et Manche suivante du panneau ; un clic sur la piste en fin de manche : manche suivante.' +
       Chr(10) + Chr(10));
  LAdd('Clavier : Espace (lancer), 1 2 3 (garder un d' + Chr(130) + '), fl' + Chr(138) + 'ches gauche et droite ' +
       '(curseur de d' + Chr(130) + '), G (garder le d' + Chr(130) + ' du curseur), Entr' + Chr(130) + 'e (garder ' +
       'la main ; en fin de manche : manche suivante), ');
  LAdd('F2 ou N (nouvelle partie), D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10) +
       Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche, gauche et droite ' +
       '(curseur de d' + Chr(130) + ') ; A (lancer ; en fin de manche : manche suivante), X (garder ou ' +
       'relancer le d' + Chr(130) + ' du curseur), Y (garder la main), ');
  LAdd('B (relancer tous les d' + Chr(130) + 's), Start (nouvelle partie), Affichage (d' + Chr(130) +
       'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue tous les joueurs ; les manches et ' +
       'les parties s''encha' + Chr(140) + 'nent. Un clic, une touche, la manette ou le menu l''arr' + Chr(136) +
       'te.');
  Dummy := LMsgBox('421 - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande des menus Partie et Options arrete la demonstration
    (sauf Sons) }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  If (Id >= CM_OPP1) And (Id <= CM_OPP1 + 2) Then
  Begin
    NOpp := Id - CM_OPP1 + 1;
    SetMarks;
    SaveIni;
    NewGame;
    Exit;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_ROLL : If Phase = 0 Then HumanRoll Else Continue_;
    CM_KEEP : If Phase = 0 Then HumanKeep Else Continue_;
    CM_AUTO :
      Begin
        AutoMe := 1 - AutoMe;
        SetMarks;
        Redraw;
      End;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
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
    CM_RULES :
      Begin
        LClr;
        LAdd('Chaque joueur a 21 jetons et trois d' + Chr(130) + 's. ' + Chr(128) + ' chaque manche, il lance ' +
             'les d' + Chr(130) + 's jusqu''' + Chr(133) + ' trois fois et peut garder des d' + Chr(130) +
             's entre les lancers.' + Chr(10) + Chr(10));
        LAdd('Combinaisons, de la meilleure ' + Chr(133) + ' la moins bonne : 421 (10 points) ; brelans 111, 666 ' +
             Chr(133) + ' 222 (8 points) ; suites 654, 543, 432, 321 (6 points) ; sinon chaque as vaut 1 point.' +
             Chr(10) + Chr(10));
        LAdd('Le meilleur de la manche re' + Chr(135) + 'oit 2 jetons de chaque autre joueur sur un 421, 1 jeton ' +
             'sur un brelan ou une suite. Apr' + Chr(138) + 's 11 manches, ou quand un joueur n''a plus de ' +
             'jetons, le plus riche gagne.' + Chr(10) + Chr(10));
        LAdd('Clavier : Espace (lancer), 1 2 3 (garder un d' + Chr(130) + '), Entr' + Chr(130) + 'e (garder la ' +
             'main), F2 (nouvelle partie). Souris : cliquez un d' + Chr(130) + ' pour le garder (fond jaune).' +
             Chr(10) + 'Manette, sons et d' + Chr(130) + 'monstration : Aide, Commandes.');
        Dummy := LMsgBox('421 - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_KEYS : ShowKeys;
    CM_ABOUT : Dummy := Ask('421 pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype 421.PAS ' +
                            'de 7iles (Turbo Pascal et BGI) : contre 1 ' + Chr(133) + ' 3 ordinateurs ou en ' +
                            'd' + Chr(130) + 'monstration ; sons et manette de jeu.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos de 421', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> curseur et commandes ; appele a chaque tic par
  PadPoll (et par les essais /TEST avec des etats fabriques) }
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
  { curseur (gauche et droite) : tout de suite, puis repetition }
  Dir := Dir And 3;
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    If (Dir And 1) <> 0 Then MoveDie(-1) Else MoveDie(1);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      If (Dir And 1) <> 0 Then MoveDie(-1) Else MoveDie(1);
    End;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then NewGame
  Else If (Nw And GB_VIEW) <> 0 Then StartDemo
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If Phase <> 0 Then Continue_ Else HumanRoll;
  End
  Else If (Nw And GB_X) <> 0 Then
  Begin
    CurOn := 1;
    ToggleKeep(DieSel);
  End
  Else If (Nw And GB_Y) <> 0 Then
  Begin
    If Phase <> 0 Then Continue_ Else HumanKeep;
  End
  Else If (Nw And GB_B) <> 0 Then FreeAll;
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
    Redraw;
  End;
  If PadConn = 0 Then Exit;
  PadApply(GpSt[1], GpSt[10], GpSt[2], GpSt[3]);
End;

{ tic de la minuterie (50 ms) ; rien tant qu'une boite de message est
  ouverte }
Procedure Tick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  If Modal <> 0 Then Exit;
  { table du meneur : quatre mains par tic jusqu'a la fin }
  If TabN < 56 Then TableStep(4);
  PadPoll;
  If Modal <> 0 Then Exit;
  CpuTick;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y, K, DX, DY : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (X >= TX) And (X < TX + TW) And (Y >= TY) And (Y < TY + THt) Then
  Begin
    If Phase <> 0 Then
    Begin
      Continue_;
      Exit;
    End;
    Seat(0, DX, DY);
    For K := 1 To 3 Do
      If (X >= DX + (K - 1) * (Ds + DGap)) And (X < DX + (K - 1) * (Ds + DGap) + Ds) And (Y >= DY) And
         (Y < DY + Ds) Then
      Begin
        DieSel := K;
        ToggleKeep(K);
      End;
    Exit;
  End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= TY + 160) And (Y < TY + 190) Then HumanRoll
    Else If (Y >= TY + 196) And (Y < TY + 226) Then HumanKeep
    Else If (Y >= TY + 232) And (Y < TY + 262) Then Continue_;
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
  If (Fl And (KC_CTRL Or KC_ALT)) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_SPACE Then Begin Command(CM_ROLL); Exit; End;
    If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Begin Command(CM_KEEP); Exit; End;
    If Vk = VK_LEFT Then Begin MoveDie(-1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveDie(1); Exit; End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case Chr(Ch) Of
      '1' : Begin DieSel := 1; ToggleKeep(1); End;
      '2' : Begin DieSel := 2; ToggleKeep(2); End;
      '3' : Begin DieSel := 3; ToggleKeep(3); End;
      ' ' : Command(CM_ROLL);
      'g', 'G' :
        Begin
          CurOn := 1;
          ToggleKeep(DieSel);
        End;
      'd', 'D' : StartDemo;
      'n', 'N' : NewGame;
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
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
    WM_TIMER : If Lo16(Mp1) = 1 Then Tick;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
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
Function SndPeak(N : LongInt) : LongInt; Register;
Var K, Pk, X : LongInt;
Begin
  Pk := 0;
  For K := 0 To SndLen[N] - 1 Do
  Begin
    X := Abs(SndBuf[SndOfs[N] + K] - 128);
    If X > Pk Then Pk := X;
  End;
  SndPeak := Pk;
End;

{ nombre de chocs d'un son (montees au-dessus de 20 apres 8 ms calmes) }
Function SndHits(N : LongInt) : LongInt; Register;
Var K, H, Calm : LongInt;
Begin
  H := 0; Calm := 1000;
  For K := 0 To SndLen[N] - 1 Do
    If Abs(SndBuf[SndOfs[N] + K] - 128) > 20 Then
    Begin
      If Calm > SndRate * 8 Div 1000 Then Inc(H);
      Calm := 0;
    End
    Else Inc(Calm);
  SndHits := H;
End;

{ energie moyenne du dernier melange joue entre A et B (echantillons) }
Function MixEnergy(A, B : LongInt) : LongInt; Register;
Var K, S, Base : LongInt;
Begin
  If B > LiveLen Then B := LiveLen;
  Base := (1 - LiveCur) * LiveMax;
  If TestMode <> 0 Then Base := LiveCur * LiveMax;
  S := 0;
  For K := A To B - 1 Do S := S + Abs(LiveOut[Base + K] - 128);
  If B > A Then MixEnergy := S Div (B - A) Else MixEnergy := 0;
End;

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

{ appui puis repos }
Procedure PadPress(B : LongInt);
Begin
  Pad(B, -1, 0, 0); Pad(0, -1, 0, 0);
End;

{ des tics de minuterie sans fenetre }
Procedure Ticks(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Tick;
End;

Procedure SetDice(P, A, B, C : LongInt);
Begin
  Dice[P, 1] := A; Dice[P, 2] := B; Dice[P, 3] := C;
  PScore[P] := CalcScore(P); Played[P] := 1;
End;

Function HeldMask(P : LongInt) : LongInt; Register;
Begin
  HeldMask := Hold[P, 1] Or (Hold[P, 2] Shl 1) Or (Hold[P, 3] Shl 2);
End;

Function TokSum : LongInt;
Var P, S : LongInt;
Begin
  S := 0;
  For P := 0 To NPl - 1 Do S := S + Tokens[P];
  TokSum := S;
End;

{ manche simulee sans affichage, N joueurs : NewP joue avec CpuPlan, les
  autres avec OldPlan ; rend les jetons gagnes par NewP (negatif :
  perdus) et Win := 1 si NewP gagne la manche }
Function SimRound(NewP, N : LongInt; Var Win : LongInt) : LongInt;
Var P, K, M, Best, BestS, Nb, Pay : LongInt;
Begin
  NPl := N;
  For P := 0 To N - 1 Do
  Begin
    RollsLeft[P] := 3;
    For K := 1 To 3 Do Hold[P, K] := 0;
    FinishRoll(P);
  End;
  For P := 0 To N - 1 Do
    While RollsLeft[P] > 0 Do
    Begin
      If P = NewP Then M := CpuPlan(P) Else M := OldPlan(P);
      If M = 7 Then Break;
      For K := 1 To 3 Do Hold[P, K] := (M Shr (K - 1)) And 1;
      FinishRoll(P);
    End;
  Best := -1; BestS := -1; Nb := 0;
  For P := 0 To N - 1 Do
    If Strength(P) > BestS Then
    Begin
      BestS := Strength(P); Best := P; Nb := 1;
    End
    Else If Strength(P) = BestS Then Inc(Nb);
  Win := 0; SimRound := 0;
  If Nb > 1 Then Exit;
  If PScore[Best] = S421 Then Pay := 2 Else If PScore[Best] >= SSuite Then Pay := 1 Else Pay := 0;
  If Best = NewP Then
  Begin
    Win := 1;
    SimRound := Pay * (N - 1);
  End
  Else SimRound := -Pay;
End;

{ partie de demonstration complete ; rend le nombre de tics }
Function PlayDemoGame(Var Rl, Gap : LongInt) : LongInt;
Var T, R0, Last, G0 : LongInt;
Begin
  T := 0; Rl := 0; Gap := -1; Last := 0; G0 := NGames;
  While (NGames = G0) And (T < 60000) Do
  Begin
    R0 := NRolls;
    Tick; Inc(T);
    If NRolls <> R0 Then
    Begin
      If (Rl > 0) And ((Gap < 0) Or (T - Last < Gap)) Then Gap := T - Last;
      Last := T;
      Inc(Rl);
    End;
  End;
  PlayDemoGame := T;
End;

{ heure en centiemes de seconde (mesures des essais) }
Function NowCs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  NowCs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 100 + T[3];
End;

Procedure RunTests;
Var K, L, E, T, Rl, Gap, S0, R0, A, B, W, Wins, Net, Sum, M0 : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('421 /TEST : 421 (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1; AutoMe := 0; NOpp := 1;
  MakeSounds;
  HandsInit;
  T := NowCs; TableStep(56); T := NowCs - T;
  ComLog('  table du meneur : ' + IStr(NEval) + ' mains examinees en ' + IStr(T * 10) + ' ms (' +
         IStr(T * 10 * 4 Div 56) + ' ms par tic pour 4 mains)');

  { TEST1 : sons fabriques, aucun muet ; lancer selon le nombre de des ;
    melange de la fin de manche }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; chocs du lancer (1 a 3 des) : ' + IStr(SndHits(SN_ROLL)) + ' ' +
         IStr(SndHits(SN_ROLL + 1)) + ' ' + IStr(SndHits(SN_ROLL + 2)) + ' ; cretes 421 ' + IStr(SndPeak(SN_421)) +
         ', brelan ' + IStr(SndPeak(SN_BRELAN)) + ', suite ' + IStr(SndPeak(SN_SUITE)) + ', jeton ' +
         IStr(SndPeak(SN_TOKEN)));
  For K := 1 To 2 Do
    If SndHits(SN_ROLL + K) <= SndHits(SN_ROLL + K - 1) Then Bad('lancer de ' + IStr(K + 1) + ' des pas plus riche');
  For K := 0 To 2 Do
    If SndLen[SN_ROLL + K] * 1000 Div SndRate > AnimTics * TickMs Then Bad('lancer plus long que le roulement');
  { fin de partie : 5 jetons, manche gagnee, partie gagnee }
  LiveReset;
  Paid := 5; Winner := 0; Phase := 2;
  EndSounds;
  L := SndLen[SN_TOKEN] + SndLen[SN_WIN] + SndLen[SN_GWIN];
  If LiveLen < L Then Bad('fin de partie trop courte : ' + IStr(LiveLen));
  For K := 0 To 2 Do
  Begin
    E := MixEnergy(SeqAt[K], SeqAt[K] + SndRate * 50 Div 1000);
    If (SeqAt[K] < 0) Or (E < 3) Then Bad('morceau ' + IStr(K) + ' de la fin de partie muet (' + IStr(E) + ')');
  End;
  ComLog('  fin de partie (5 jetons, manche, partie) : ' + IStr(LiveLen) + ' echantillons (' +
         IStr(LiveLen * 1000 Div SndRate) + ' ms), jetons a ' + IStr(SeqAt[0]) + ', manche a ' + IStr(SeqAt[1]) +
         ', partie a ' + IStr(SeqAt[2]));
  { la fin d'un son reste sous le suivant }
  LiveReset; SndAt(SN_421, 0, 256); SndFlush;
  LiveTicks := 4; SndAt(SN_HOLD, 0, 256); SndFlush;
  E := SndLen[SN_421] - 4 * TickMs * SndRate Div 1000;
  If Abs(LiveLen - E) > 2 Then Bad('fin du son precedent perdue : ' + IStr(LiveLen) + ' au lieu de ' + IStr(E));
  Verdict('sons (' + IStr(NSnd) + ' sons, lancer de 1 a 3 des, jetons-manche-partie, melange)');

  { TEST2 : combinaisons et choix de l'ordinateur }
  Seed := 4242; NOpp := 1; NewGame;
  SetDice(0, 4, 1, 2);
  If (PScore[0] <> S421) Or (Strength(0) <> 10000) Then Bad('421');
  SetDice(0, 1, 1, 1);
  If (PScore[0] <> SBrelan) Or (Strength(0) <> 8700) Then Bad('brelan d''as');
  SetDice(0, 5, 6, 4);
  If (PScore[0] <> SSuite) Or (Strength(0) <> 6600) Then Bad('suite 654');
  SetDice(0, 1, 6, 1);
  If PScore[0] <> 2 Then Bad('deux as');
  { premier joueur, deux lancers : s'arreter sur 421 et brelan d'as ;
    garder 4 et 2 ; garder un as (ou les deux), pas le 5 }
  Cur := 0; RollsLeft[0] := 2;
  SetDice(0, 4, 2, 1);
  If CpuPlan(0) <> 7 Then Bad('421 relance');
  SetDice(0, 1, 1, 1);
  If CpuPlan(0) <> 7 Then Bad('brelan d''as relance');
  SetDice(0, 4, 6, 2);
  M0 := CpuPlan(0);
  If (M0 And 5) <> 5 Then Bad('4 6 2 : garde ' + IStr(M0) + ' (4 et 2 attendus)');
  SetDice(0, 1, 5, 1);
  M0 := CpuPlan(0);
  If ((M0 And 5) = 0) Or ((M0 And 2) <> 0) Then Bad('1 5 1 : garde ' + IStr(M0) + ' (un as au moins, pas le 5)');
  { dernier joueur battu : il relance sa suite ; non battu : il s'arrete }
  SetDice(0, 6, 6, 6);
  RollsLeft[1] := 2; SetDice(1, 6, 5, 4);
  If CpuPlan(1) = 7 Then Bad('suite battue par un brelan de 6 : pas relancee');
  SetDice(0, 5, 3, 2);
  If CpuPlan(1) <> 7 Then Bad('suite gagnante relancee');
  { cout d'une decision a deux lancers }
  NEval := 0; SetDice(1, 3, 5, 6); RollsLeft[1] := 2;
  T := NowCs;
  For K := 1 To 10 Do Dummy := CpuPlan(1);
  T := NowCs - T; NEval := NEval Div 10;
  ComLog('  decision a deux lancers : ' + IStr(NEval) + ' mains examinees (' + IStr(T) + ' ms) ; table du meneur : 421 ' +
         IStr(LeadV[HKey(4, 2, 1)]) + ' (tient ' + IStr(LeadP[HKey(4, 2, 1)]) + '/1000), brelan d''as ' +
         IStr(LeadV[HKey(1, 1, 1)]) + ', suite 654 ' + IStr(LeadV[HKey(6, 5, 4)]) + ', rien ' +
         IStr(LeadV[HKey(6, 5, 2)]) + ' (milliemes de jeton)');
  If NEval > 40000 Then Bad('decision trop couteuse');
  If (LeadV[HKey(4, 2, 1)] <= LeadV[HKey(1, 1, 1)]) Or (LeadV[HKey(1, 1, 1)] <= LeadV[HKey(6, 5, 4)]) Or
     (LeadV[HKey(6, 5, 4)] <= LeadV[HKey(6, 5, 2)]) Or (LeadP[HKey(4, 2, 1)] <> 1000) Then Bad('table du meneur');
  { comparaison avec l'ancienne strategie : 1000 manches a deux (chacun
    a la premiere place une fois sur deux), 400 a quatre (une place sur
    quatre) }
  Seed := 777; Wins := 0; Net := 0;
  For K := 1 To 1000 Do
  Begin
    Net := Net + SimRound(K And 1, 2, W);
    Wins := Wins + W;
  End;
  ComLog('  a deux contre l''ancienne strategie : ' + IStr(Wins) + ' manches gagnees sur 1000, ' + IStr(Net) +
         ' jetons gagnes au total');
  If Net <= 0 Then Bad('pas meilleure que l''ancienne strategie (a deux)');
  Wins := 0; A := 0;
  For K := 1 To 400 Do
  Begin
    A := A + SimRound(K And 3, 4, W);
    Wins := Wins + W;
  End;
  ComLog('  a quatre contre trois fois l''ancienne strategie : ' + IStr(Wins) + ' manches gagnees sur 400, ' +
         IStr(A) + ' jetons gagnes au total');
  If A <= 0 Then Bad('pas meilleure que l''ancienne strategie (a quatre)');
  NPl := 2;
  Verdict('combinaisons et choix de l''ordinateur');

  { TEST3 : clavier et souris contre un ordinateur }
  Seed := 99; NOpp := 1; Demo := 0; NewGame;
  NRolls := 0; S0 := DenyN;
  Dummy := Ord(KeyChar(KC_CHAR, Ord('2')));
  If (Hold[0, 2] <> 1) Or (LastSnd <> SN_HOLD) Then Bad('2 : garder le de 2');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('2')));
  If (Hold[0, 2] <> 0) Or (LastSnd <> SN_FREE) Then Bad('2 : relancer le de 2');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  Dummy := Ord(KeyChar(KC_CHAR, Ord('g')));
  If (DieSel <> 3) Or (Hold[0, 3] <> 1) Then Bad('fleche droite et G : de ' + IStr(DieSel));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_LEFT Shl 16));
  If DieSel <> 2 Then Bad('fleche gauche');
  R0 := Dice[0, 3];
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Anim <> AnimTics) Or (LastSnd <> SN_ROLL + 1) Then Bad('Espace : lancer deux des (son ' + IStr(LastSnd) + ')');
  Ticks(AnimTics);
  If (Anim <> 0) Or (RollsLeft[0] <> 1) Or (Dice[0, 3] <> R0) Then Bad('roulement : de garde change');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('1')));
  Dummy := Ord(KeyChar(KC_CHAR, Ord('2')));
  If HeldMask(0) <> 7 Then Bad('trois des gardes');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Anim <> 0) Or (DenyN <> S0 + 1) Then Bad('lancer sans de libre accepte');
  { Entree : garder la main ; l'ordinateur joue son tour }
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (Cur <> 1) Or (LastSnd <> SN_PASS) Then Bad('Entree : garder la main');
  T := 0;
  While (Phase = 0) And (T < 2000) Do
  Begin
    Tick; Inc(T);
  End;
  If Phase <> 1 Then Bad('l''ordinateur n''a pas fini la manche');
  ComLog('  tour de l''ordinateur : ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) + ' s), ' +
         IStr(NRolls - 1) + ' lancer(s) ; jetons ' + IStr(Tokens[0]) + ' et ' + IStr(Tokens[1]));
  If TokSum <> 2 * StartTokens Then Bad('jetons perdus');
  If (Winner < 0) And (LastSnd <> SN_TIE) Then Bad('son d''egalite');
  If (Winner = 0) And (LastSnd <> SN_WIN) Then Bad('son de manche gagnee');
  If (Winner = 1) And (LastSnd <> SN_LOSE) Then Bad('son de manche perdue');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (Phase <> 0) Or (RoundNo <> 2) Then Bad('Entree : manche suivante');
  { souris : un de, puis Lancer, puis Garder la main }
  CW := CWant; CH := CHWant;
  Seat(0, A, B);
  Click(A + Ds Div 2, CH - 1 - (B + Ds Div 2));
  If Hold[0, 1] <> 1 Then Bad('clic sur le de 1');
  Click(PnX + 10, CH - 1 - (TY + 170));
  If Anim <> AnimTics Then Bad('bouton Lancer');
  Ticks(AnimTics);
  Click(PnX + 10, CH - 1 - (TY + 206));
  If Cur <> 1 Then Bad('bouton Garder la main');
  Verdict('clavier et souris (garder, curseur, lancer, refus, passer, manche de l''ordinateur)');

  { TEST4 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0;
  NewGame; DieSel := 1;
  If Not CursorShown Then Bad('curseur cache avec la manette');
  Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 2 Then Bad('croix droite : de ' + IStr(DieSel));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 2 Then Bad('repetition trop tot');
  Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 3 Then Bad('premiere repetition (300 ms)');
  For K := 1 To 20 Do Pad(GB_RIGHT, -1, 0, 0);
  If DieSel <> 3 Then Bad('curseur hors des des');
  Pad(0, -1, 0, 0);
  Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If DieSel <> 2 Then Bad('chapeau gauche');
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If DieSel <> 1 Then Bad('stick gauche');
  Pad(0, -1, 5000, 0); Pad(0, -1, 0, 0);
  If DieSel <> 1 Then Bad('zone morte du stick');
  PadPress(GB_X);
  If Hold[0, 1] <> 1 Then Bad('X : garder');
  PadPress(GB_X);
  If Hold[0, 1] <> 0 Then Bad('X : relancer');
  PadPress(GB_X); Pad(0, 2, 0, 0); Pad(0, -1, 0, 0); PadPress(GB_X);
  If HeldMask(0) <> 3 Then Bad('X sur deux des : ' + IStr(HeldMask(0)));
  PadPress(GB_B);
  If HeldMask(0) <> 0 Then Bad('B : relancer tout');
  PadPress(GB_X);
  R0 := Dice[0, 2];
  PadPress(GB_A);
  If Anim <> AnimTics Then Bad('A : lancer');
  Ticks(AnimTics);
  If (RollsLeft[0] <> 1) Or (Dice[0, 2] <> R0) Then Bad('A : de garde change');
  PadPress(GB_Y);
  If Cur <> 1 Then Bad('Y : garder la main');
  S0 := DenyN;
  PadPress(GB_A);
  If DenyN <> S0 + 1 Then Bad('A pendant le tour de l''ordinateur accepte');
  T := 0;
  While (Phase = 0) And (T < 2000) Do
  Begin
    Tick; Inc(T);
  End;
  PadPress(GB_A);
  If (Phase <> 0) Or (RoundNo <> 2) Then Bad('A en fin de manche : manche suivante');
  PadPress(GB_MENU);
  If RoundNo <> 1 Then Bad('Start : nouvelle partie');
  PadPress(GB_VIEW);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  PadPress(GB_A);
  If (Demo <> 0) Or (Anim <> 0) Then Bad('A n''a pas arrete la demonstration (ou a lance)');
  PadPress(GB_VIEW);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (curseur, repetition, A, X, Y, B, Start, Affichage)');

  { TEST5 : demonstration (minuterie simulee) : 3 parties a deux, 2 a
    quatre }
  PadOk := 0; PadUse := 0; PadConn := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  Sum := 0;
  For K := 1 To 5 Do
  Begin
    Seed := 300 + K * 17;
    If K <= 3 Then NOpp := 1 Else NOpp := 3;
    Demo := 0; StartDemo;
    R0 := NRoundsP;
    T := PlayDemoGame(Rl, Gap);
    If Phase <> 2 Then Bad('partie ' + IStr(K) + ' non finie');
    If TokSum <> NPl * StartTokens Then Bad('partie ' + IStr(K) + ' : jetons perdus (' + IStr(TokSum) + ')');
    If (Gap >= 0) And (Gap < AnimTics + WHold) Then Bad('lancers trop rapproches : ' + IStr(Gap) + ' tics');
    If DemoWait <> DemoGame Then Bad('attente avant la partie suivante');
    ComLog('  partie ' + IStr(K) + ' (' + IStr(NPl) + ' joueurs) : ' + IStr(NRoundsP - R0) + ' manches, ' + IStr(Rl) +
           ' lancers, ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) + ' s), plus court ecart ' + IStr(Gap) +
           ' tics ; ' + ResMsg);
    Sum := Sum + Rl;
  End;
  ComLog('  sons joues : ' + IStr(SndCnt[0] + SndCnt[1] + SndCnt[2]) + ' lancers, ' + IStr(SndCnt[SN_HOLD]) +
         ' des gardes, ' + IStr(SndCnt[SN_PASS]) + ' mains gardees, ' + IStr(SndCnt[SN_421]) + ' 421, ' +
         IStr(SndCnt[SN_BRELAN]) + ' brelans, ' + IStr(SndCnt[SN_SUITE]) + ' suites, ' + IStr(SndCnt[SN_TOKEN]) +
         ' jetons, ' + IStr(SndCnt[SN_GWIN] + SndCnt[SN_TIE]) + ' fins');
  If SndCnt[0] + SndCnt[1] + SndCnt[2] <> Sum Then Bad('lancers sans son');
  If SndCnt[SN_GWIN] + SndCnt[SN_TIE] < 5 Then Bad('fins de partie sans son');
  { la partie suivante commence seule }
  Ticks(DemoGame);
  If (Phase <> 0) Or (RoundNo <> 1) Or (Demo <> 1) Then Bad('la partie suivante n''a pas commence');
  R0 := NRolls;
  Ticks(WThink + WHold + 4);
  If (NRolls = R0) And (Cur = 0) Then Bad('le premier joueur n''a pas joue');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If (Demo <> 0) Or (PName[0] <> 'Vous') Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (Anim <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo;
  Command(CM_NEW);
  If Demo <> 0 Then Bad('le menu Partie n''a pas arrete la demonstration');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('d')));
  If Demo <> 1 Then Bad('D : demonstration');
  StopDemo;
  Verdict('demonstration (5 parties completes, rythme, sons, reprise, arret)');

  { TEST6 : fin de partie (sons, gagnant) et reglages }
  NOpp := 1; Demo := 0; NewGame;
  RoundNo := MaxRounds; Tokens[0] := 30; Tokens[1] := 12;
  SetDice(0, 4, 2, 1); RollsLeft[0] := 0;
  SetDice(1, 3, 3, 5); RollsLeft[1] := 0;
  Cur := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If Cur <> 1 Then Bad('passer au dernier tour');
  Ticks(WThink + 1);
  If (Phase <> 2) Or (Winner <> 0) Or (Tokens[0] <> 32) Then Bad('fin de partie : ' + IStr(Phase) + ' ' +
                                                               IStr(Winner) + ' ' + IStr(Tokens[0]));
  If (SndCnt[SN_TOKEN] <> 2) Or (SndCnt[SN_WIN] <> 1) Or (SndCnt[SN_GWIN] <> 1) Then Bad('sons de la fin de partie');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Phase <> 0) Or (RoundNo <> 1) Or (Tokens[0] <> StartTokens) Then Bad('Espace : nouvelle partie');
  { partie perdue : son de defaite }
  RoundNo := MaxRounds; Tokens[0] := 5; Tokens[1] := 37;
  SetDice(0, 3, 3, 5); RollsLeft[0] := 0;
  SetDice(1, 6, 6, 6); RollsLeft[1] := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  HumanKeep; Ticks(WThink + 1);
  If (Phase <> 2) Or (Winner <> 1) Or (SndCnt[SN_LOSE] <> 1) Or (SndCnt[SN_GLOSE] <> 1) Then Bad('son de defaite');
  IniLine('Adversaires=3'); IniLine('Son=0'); IniLine('Manette=0'); IniLine('NumManette=2');
  If (NOpp <> 3) Or (SoundOn <> 0) Or (PadUse <> 0) Or (PadIdx <> 1) Then Bad('lecture des reglages');
  IniLine('Adversaires=7'); IniLine('Son=x');
  If (NOpp <> 3) Or (SoundOn <> 0) Then Bad('reglage hors bornes ou invalide');
  Verdict('fin de partie (gagnee, perdue, sons) et reglages (421.INI)');

  ComLog('421 /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
End;

{ ==================================================================== }
{ Mesure (/BENCH) : sans fenetre, resultats sur COM1                    }
{ ==================================================================== }

{ Trois tours ; dans chaque tour : fabrication des sons (MakeSounds,
  5 fois) ; table du meneur (HandsInit et les 56 mains, 10 fois) ;
  1 400 manches simulees (CpuPlan contre l'ancienne strategie, 1 000 a
  deux et 400 a quatre, comme l'essai 4) ; quatre parties de
  demonstration (minuterie simulee, sons melanges dans la ligne de
  temps comme avec une carte son). Le dessin passe par WinFillRect et
  WinDrawText (PMWIN) et n'est pas mesure ici. Les empreintes doivent
  etre les memes d'une version du programme a l'autre. }

Var
  BenchH : LongInt;

Procedure BenchBuf(A, N : LongInt);
Var I, H : LongInt; P : PByte;
Begin
  H := BenchH;
  For I := 0 To N - 1 Do
  Begin
    P := Pointer(A + I);
    H := H * 31 + P^;
  End;
  BenchH := H;
End;

Procedure BenchLog(Tour : LongInt; S : String; T : LongInt);
Begin
  ComLog('421 /BENCH : tour ' + IStr(Tour) + ' : ' + S + ' ' + IStr(T) + ' ms, empreinte ' + IStr(BenchH));
End;

Procedure RunBench;
Var Tour, K, T, Tot, W, Wins, Net, Rl, Gap, Tk, Rd : LongInt;
Begin
  ComLog('421 /BENCH : debut');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1; AutoMe := 0;
  PadOk := 0; PadUse := 0; PadConn := 0;
  For Tour := 1 To 3 Do
  Begin
    Tot := 0;
    { sons }
    T := KTicks;
    For K := 1 To 5 Do MakeSounds;
    T := KTicks - T;
    BenchH := 0;
    BenchBuf(LongInt(@SndBuf), NSndBuf);
    BenchLog(Tour, 'sons (x5)', T); Tot := Tot + T;
    { table du meneur }
    NEval := 0;
    T := KTicks;
    For K := 1 To 10 Do
    Begin
      HandsInit;
      TableStep(56);
    End;
    T := KTicks - T;
    BenchH := NEval;
    BenchBuf(LongInt(@LeadV), SizeOf(LeadV));
    BenchBuf(LongInt(@LeadP), SizeOf(LeadP));
    BenchBuf(LongInt(@HandOf), SizeOf(HandOf));
    BenchLog(Tour, 'table du meneur (x10, ' + IStr(NEval) + ' mains)', T); Tot := Tot + T;
    { manches simulees }
    Seed := 777; Wins := 0; Net := 0; NEval := 0;
    T := KTicks;
    For K := 1 To 1000 Do
    Begin
      Net := Net + SimRound(K And 1, 2, W);
      Wins := Wins + W;
    End;
    For K := 1 To 400 Do
    Begin
      Net := Net + SimRound(K And 3, 4, W);
      Wins := Wins + W;
    End;
    T := KTicks - T;
    BenchH := (Net * 31 + Wins) * 31 + NEval;
    BenchLog(Tour, '1400 manches (' + IStr(Wins) + ' gagnees, ' + IStr(Net) + ' jetons, ' + IStr(NEval) + ' mains)', T);
    Tot := Tot + T;
    { parties de demonstration }
    LiveReset;
    { le melange joue (deux tampons) repart du meme etat a chaque tour }
    FillChar(LiveOut, SizeOf(LiveOut), 0);
    LiveCur := 0; LiveMin := 0; LivePlays := 0;
    For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
    Tk := 0; Rd := NRoundsP; BenchH := 0;
    T := KTicks;
    For K := 1 To 4 Do
    Begin
      Seed := 300 + K * 17;
      If K <= 2 Then NOpp := 1 Else NOpp := 3;
      Demo := 0; StartDemo;
      Tk := Tk + PlayDemoGame(Rl, Gap);
      BenchH := (BenchH * 31 + Rl) * 31 + Gap;
      BenchBuf(LongInt(@Tokens), SizeOf(Tokens));
    End;
    T := KTicks - T;
    BenchBuf(LongInt(@SndCnt), SizeOf(SndCnt));
    BenchBuf(LongInt(@LiveOut), SizeOf(LiveOut));
    BenchLog(Tour, '4 parties de demonstration (' + IStr(Tk) + ' tics, ' + IStr(NRoundsP - Rd) + ' manches)', T);
    Tot := Tot + T;
    Demo := 0;
    ComLog('421 /BENCH : tour ' + IStr(Tour) + ' : total ' + IStr(Tot) + ' ms');
  End;
  ComLog('421 /BENCH : fin');
End;

Var
  Fl, H0, H1, H2, H3, H4, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  NOpp := 1; AutoMe := 0; Frame := 0;
  Client := 0; Phase := 0; Anim := 0; Cur := 0; NPl := 2; RoundNo := 1;
  Demo := 0; DemoWait := 0; Modal := 0; TestMode := 0; DenyN := 0; DieSel := 1; CurOn := 0; CpuStep := 0; Wait := 0;
  NRolls := 0; NGames := 0; NRoundsP := 0; Paid := 0; Winner := -1;
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0; LiveLen := 0;
  LivePeak := 0; LivePlays := 0; LastSnd := -1; NEval := 0;
  For K := 0 To NSnd - 1 Do SndCnt[K] := 0;
  { manette : rien tant que GAMEPAD.DLL n'est pas chargee (pas en /TEST) }
  GpMod := 0; PadOk := 0; PadErr := 0; PadUse := 1; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0;
  RumbleT := 0; PadRepD := 0; PadRepT := 0;
  IniPathSet;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If S = '/TEST' Then TestMode := 1;
    If S = '/BENCH' Then TestMode := 2;
  End;
  If TestMode = 0 Then LoadIni;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then Demo := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If (Length(S) = 6) And (Copy(S, 1, 5) = '/OPP:') And (S[6] >= '1') And (S[6] <= '3') Then NOpp := Ord(S[6]) - 48;
  End;
  If TestMode = 2 Then
  Begin
    RunBench;
    Halt(0);
  End;
  If TestMode <> 0 Then
  Begin
    RunTests;
    Halt(0);
  End;
  MakeSounds;
  HandsInit;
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
  Dummy := WinRegisterClass(Hab, Z('GAME421'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GAME421'), Z2('421'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_ROLL, '~Lancer les d' + Chr(130) + 's' + Chr(9) + 'Espace');
  MItem(MIS_TEXT, 0, CM_KEEP, '~Garder la main' + Chr(9) + 'Entr' + Chr(130) + 'e');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + '~monstration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SOUND, 'S~ons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Options');
  H3 := MenuOpen;
  For K := 1 To 3 Do
  Begin
    If K = 1 Then S := '~1 adversaire' Else S := '~' + IStr(K) + ' adversaires';
    If K = NOpp Then MItem(MIS_TEXT, MIA_CHECKED, CM_OPP1 + K - 1, S) Else MItem(MIS_TEXT, 0, CM_OPP1 + K - 1, S);
  End;
  MItem(MIS_SEPARATOR, 0, 0, '');
  If AutoMe <> 0 Then MItem(MIS_TEXT, MIA_CHECKED, CM_AUTO, 'L''ordinateur joue ~pour moi')
  Else MItem(MIS_TEXT, 0, CM_AUTO, 'L''ordinateur joue ~pour moi');
  MenuClose(H3, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, '~Manette');
  H4 := MenuOpen;
  If PadOk <> 0 Then Dis := 0 Else Dis := MIA_DISABLED;
  MItem(MIS_TEXT, Dis, CM_PADUSE, '~Utiliser la manette de jeu');
  MItem(MIS_TEXT, Dis, CM_PADVIB, '~Vibrations');
  MItem(MIS_SEPARATOR, 0, 0, '');
  For K := 0 To 3 Do MItem(MIS_TEXT, Dis, CM_PAD1 + K, 'Manette ~' + IStr(K + 1));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_PADINFO, Chr(144) + 'tat de la ~manette...');
  MenuClose(H4, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, 'A~ide');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + Chr(138) + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de 421');
  MenuClose(H2, 3);
  MenuClose(H0, 4);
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
