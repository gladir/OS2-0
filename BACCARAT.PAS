{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype), 2026 (OS/2-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BACCARAT - Baccarat (Punto Banco) pour le Presentation
                Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program BACCARAT;

{$R-,S-,I-}

{ Compilation : OS2PC BACCARAT.PAS   (produit BACCARAT.EXE)

  Portage vers OS/2-0 du prototype BACCARAT.PAS du depot 7iles (Turbo
  Pascal et BGI) : fenetre de Presentation Manager avec menus, souris,
  tapis vert, cartes dessinees (comme le Poker), cases de mise, jetons,
  panneau de l'argent, historique des coups, barre d'etat et apparence
  d'OS/2.

  Regles (Punto Banco) : vous misez sur le Joueur (paye 1 pour 1), le
  Banquier (paye 0,95 pour 1 : commission de 5 %) ou l'Egalite (paye 8
  pour 1 ; sur une egalite, les mises Joueur et Banquier sont rendues).
  Le Joueur et le Banquier recoivent deux cartes ; l'as vaut 1, les
  figures et le 10 valent 0, les autres leur valeur ; seul le chiffre des
  unites compte (15 = 5). Un 8 ou un 9 sur deux cartes est un naturel : le
  coup s'arrete. Sinon le Joueur tire une troisieme carte avec 0 a 5 ; le
  Banquier tire selon le tableau classique (comme le prototype). La main
  la plus proche de 9 gagne. Sabot de six jeux. Vous commencez avec
  1000 $ (comme le prototype).

  Differences avec le prototype : la regle du naturel (8 ou 9) est
  appliquee, et les gains rendent la mise en plus du gain (le prototype
  ne rendait que le gain, et 95 % de la mise pour le Banquier).

  Clavier : 1 (Joueur), 2 (Banquier), 3 (Egalite), + et - (mise),
  Espace ou Entree (distribuer), F2 ou N (nouvelle partie), F1 (regles) ;
  fleches gauche et droite (case de mise : la case verte sert de
  curseur), haut et bas (mise de 10 $ de plus ou de moins), Page haut et
  Page bas (100 $), D (demonstration).
  Souris : cliquer une case de mise, les boutons du panneau.
  Parametres : /SEED:n (sabot reproductible, pour les essais) ; /AUTO
  (demarre en mode Demonstration) ; /NOSOUND (sans les sons) ; /TEST
  (essais sans fenetre, resultat sur le port serie COM1).

  Sons (demande 198). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello : sans elle, ou sans carte son (MDMPLAY rend 5053, et le jeu
  cesse alors de l'appeler), le jeu reste muet et rien n'attend. Les sons
  sont fabriques en memoire au demarrage (8 bits, 11025 Hz, aucun
  fichier) : notes en onde triangulaire et bruit (percussif, filtre ou en
  souffle) additionnes dans un accumulateur puis ramenes sur 8 bits
  (AccTone, AccBake). Comme au Poker, SndAt place un son dans une ligne
  de temps (maintenant ou plus tard, a un volume donne) et SndFlush la
  fait jouer avec la fin des sons deja partis (MDM ne joue qu'un son a la
  fois : rien n'est coupe net) ; deux tampons de sortie servent a tour de
  role. Sons : cartes battues (nouveau sabot : deux rafales de
  claquements), jetons mises (un "clic" de ceramique par jeton, 1 a 6
  selon la mise ; un jeton ajoute ou retire quand la mise change), case
  de mise choisie (le jeton glisse sur le tapis), carte distribuee (un
  claquement filtre par carte, au rythme de la donne), troisieme carte
  (elle glisse lentement, puis deux notes graves de suspense), naturel
  (8 ou 9 sur deux cartes : deux coups de clochette), gagnant du coup
  (le Joueur : trois notes qui montent ; le Banquier : deux notes de
  cloche ; l'Egalite : trois fois la meme note puis la quinte), puis
  votre sort : gain (arpege et pluie de jetons, d'autant plus de jetons
  que le gain est gros), mise rendue (un jeton), perte (le rateau du
  croupier ramasse la mise, puis des notes qui descendent) ; coup refuse
  : deux notes douces. Partie -> Sons coupe ou remet les sons (sans eux,
  un coup refuse fait le bip de WinAlarm, comme avant).

  Donne : la minuterie bat a 50 ms ; une carte toutes les 0,45 s comme
  avant, et 0,7 s avant une troisieme carte ; le resultat vient 0,4 s
  apres la derniere carte. Donne rapide (menu) : tout est montre d'un
  coup, les sons des cartes se suivent en 0,3 s.

  Manette de jeu (demande 198, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage si elle est la (fonctions cherchees par nom :
  GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu Manette est
  grise (sauf "Etat de la manette..."). GpPoll est appele a chaque tic de
  la minuterie (50 ms) et PadApply traduit l'etat lu : croix, chapeau ou
  stick gauche : gauche et droite choisissent la case (Joueur, Banquier,
  Egalite), haut et bas changent la mise de 10 $ (repetition apres
  300 ms, puis toutes les 150 ms) ; LB et RB : 100 $ de moins ou de plus ;
  B : mise minimale (10 $) ; A : Distribuer (ou, la donne en cours,
  montrer tout de suite les cartes qui restent ; le coup fini, A distribue
  le suivant) ; X : donne rapide (oui ou non) ; Start (Menu) : nouvelle
  partie ; Affichage (View) : demonstration. Avec la manette, la ruine ne
  passe pas par une boite de message : A ou Start commence une nouvelle
  partie. Courte vibration pour un coup refuse ou une mise perdue, plus
  forte pour une Egalite gagnee (option Vibrations).

  Demonstration (demande 198, Partie -> Demonstration, ou D) :
  l'ordinateur mise a votre place, a un rythme lisible, par la minuterie
  (PM n'est jamais bloque) : une mise raisonnable (environ 5 % de
  l'argent, parfois 10 %, arrondie a 10 $, de 10 $ a 200 $), le plus
  souvent sur le Banquier (environ une fois sur deux) ou le Joueur, parfois
  sur le gagnant du coup precedent, rarement sur l'Egalite (une fois sur
  douze environ) ; il deplace la case verte une case a la fois (0,3 s),
  change la mise par crans de 50 $ puis de 10 $ (0,2 s), puis distribue ;
  les cartes
  arrivent au rythme normal (la donne rapide est suspendue). Le resultat
  reste affiche 2,5 s, puis vient le coup suivant ; ruine, une nouvelle
  partie commence 3 s plus tard. Le titre devient "Baccarat -
  Demonstration" et le tapis le rappelle. Un clic, une touche, un bouton
  (ou la croix) de la manette, ou une commande du menu Partie (sauf Sons)
  l'arrete : une nouvelle partie commence pour le joueur, avec sa mise,
  sa case et sa donne rapide d'avant.

  Changements (demande 198) : la mise et la case sont gardees d'une
  partie a l'autre (et dans BACCARAT.INI) ; une nouvelle partie ne remet
  la mise a 50 $ que si elle depasse l'argent. Une mise refusee (au
  minimum ou au maximum) fait les deux notes douces du refus.

  Reglages : BACCARAT.INI, a cote de BACCARAT.EXE (mise, case, donne
  rapide, sons, manette, vibrations, numero de la manette), lu au
  demarrage et ecrit a chaque changement ; sur le CD-ROM (lecture
  seule), l'ecriture echoue sans bruit. }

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
  VK_NEWLINE = $08; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E; VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  CM_NEW = 101; CM_DEAL = 102; CM_PLAYER = 103; CM_BANKER = 104; CM_TIE = 105; CM_MORE = 106; CM_LESS = 107;
  CM_QUIT = 108; CM_FAST = 109; CM_DEMO = 110; CM_SOUND = 111;
  CM_RULES = 301; CM_ABOUT = 302; CM_KEYS = 303;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; donne (tics) : jetons et cartes battues avant la
    premiere carte, une carte toutes les 0,45 s, 0,7 s avant une troisieme
    carte, le resultat 0,4 s apres la derniere }
  TickMs = 50; DealLead = 6; DealStep = 9; DealThird = 14; DealEnd = 8;
  { demonstration (tics) : reflexion, deplacement de la case, cran de la
    mise, avant de distribuer, resultat affiche, apres une ruine }
  DemoThink = 12; DemoMove = 6; DemoBet = 4; DemoGo = 8; DemoHand = 50; DemoRuin = 60;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_CARD = 0; SN_SHUF = 1; SN_CHIP = 2; SN_CHIP2 = 3; SN_THIRD = 4; SN_NAT = 5; SN_PWIN = 6; SN_BWIN = 7;
  SN_TIE = 8; SN_GAIN = 9; SN_LOSE = 10; SN_SWEEP = 11; SN_DENY = 12; SN_SLIDE = 13; NSnd = 14;
  AccMax = 16000; LiveMax = 66150;
  { disposition (zone client, Y vers le bas) }
  CardW = 70; CardH = 96;
  TX = 8; TY = 8; TW = 440; THt = 382;   { tapis }
  CStep = 46;                             { pas des cartes d'une main }
  HandY = 44;                             { haut des cartes }
  ZoneY = 262; ZoneH = 84; ZoneW = 130;   { cases de mise }
  PnX = 460; PW = 140;
  CWant = 608; CHWant = 420;
  StartMoney = 1000;
  NDecks = 6; ShoeN = 312;

Type
  THand3 = Array[0..2] Of LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Shoe : Array[0..ShoeN - 1] Of LongInt;
  ShoePos : LongInt;
  PC, BC : THand3;        { cartes du Joueur et du Banquier }
  NP, NB : LongInt;
  Order : Array[0..5] Of LongInt;         { ordre de la donne : 0..2 Joueur, 10..12 Banquier }
  NOrd, Shown : LongInt;
  Phase, Money, Bet, BetOn, Staked, Gain, Winner, Hands, Won, Seed, Fast : LongInt;
  { demande 198 : donne a la minuterie, demonstration, essais }
  DealT, Shuffled, Demo, DemoT, DemoStep, DemoSide, DemoAmt, DemoCoups, Modal : LongInt;
  SaveBet, SaveOn, SaveFast : LongInt;
  Hist : Array[0..17] Of LongInt;         { 0 Joueur, 1 Banquier, 2 Egalite }
  NHist : LongInt;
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

Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

Procedure PadQuiet; Forward;

{ boite de message : la minuterie ne fait rien tant qu'elle est ouverte }
Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(Modal);
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(Modal);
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
  Inc(Modal);
  PadQuiet;
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(Modal);
End;

Function Dollars(V : LongInt) : String;
Begin
  Dollars := IStr(V) + ' $';
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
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
  SndBuf : Array[0..99999] Of Byte;     { les sons de base, a la suite }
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
  LastSide, LastEnd, LastChips : LongInt;      { dernier coup (essais) }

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
  AccLen := MinI(SndRate * Ms Div 1000, AccMax);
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

{ un jeton : clic de ceramique (deux partiels aigus et un plus grave) }
Procedure ChipTone(At, F, Vol : LongInt);
Begin
  AccTone(At, 5, 0, 0, Vol Div 2, 2);
  AccTone(At, 26, F, F - 150, Vol, 0);
  AccTone(At, 18, F * 7 Div 5, F * 7 Div 5, Vol * 3 Div 5, 0);
  AccTone(At, 45, F * 2 Div 3, F * 2 Div 3 - 60, Vol Div 2, 0);
End;

Procedure MakeSounds;
Var K, T : LongInt;
Begin
  NSndBuf := 0; NoiseR := 7071; LpPrev := 0;
  { carte distribuee : claquement filtre et petite attaque }
  AccClear(60);
  AccTone(0, 50, 0, 0, 90, 4);
  AccTone(0, 12, 1800, 900, 25, 0);
  AccBake(SN_CARD);
  { cartes battues (nouveau sabot) : deux rafales de claquements qui se
    resserrent }
  AccClear(820);
  T := 0;
  For K := 0 To 31 Do
  Begin
    AccTone(T, 10, 0, 0, 70, 4);
    If K = 15 Then T := T + 120 Else T := T + 28 - (K Mod 16);
  End;
  AccBake(SN_SHUF);
  { jetons : deux timbres voisins }
  AccClear(60);
  ChipTone(0, 3100, 60);
  AccBake(SN_CHIP);
  AccClear(60);
  ChipTone(0, 2750, 60);
  AccBake(SN_CHIP2);
  { troisieme carte : la carte glisse lentement (souffle), puis deux
    notes graves de suspense }
  AccClear(520);
  AccTone(0, 220, 0, 0, 90, 3);
  AccTone(200, 50, 0, 0, 90, 4);
  AccTone(240, 130, 196, 196, 45, 1);
  AccTone(370, 150, 208, 208, 45, 1);
  AccBake(SN_THIRD);
  { naturel (8 ou 9 sur deux cartes) : deux coups de clochette aigus }
  AccClear(700);
  AccTone(0, 380, 1760, 1760, 45, 0);
  AccTone(0, 380, 3520, 3520, 15, 0);
  AccTone(140, 520, 2349, 2349, 45, 0);
  AccTone(140, 520, 4698, 4698, 12, 0);
  AccBake(SN_NAT);
  { le Joueur gagne : trois notes qui montent (sol si re) }
  AccClear(700);
  AccTone(0, 120, 392, 392, 60, 1);
  AccTone(125, 120, 494, 494, 60, 1);
  AccTone(250, 420, 587, 587, 60, 1);
  AccBake(SN_PWIN);
  { le Banquier gagne : deux notes graves, comme une cloche (do sol) }
  AccClear(750);
  AccTone(0, 300, 523, 523, 65, 0);
  AccTone(0, 300, 262, 262, 40, 0);
  AccTone(260, 480, 392, 392, 65, 0);
  AccTone(260, 480, 196, 196, 40, 0);
  AccBake(SN_BWIN);
  { egalite : trois fois la meme note, puis la quinte }
  AccClear(800);
  AccTone(0, 110, 659, 659, 60, 1);
  AccTone(130, 110, 659, 659, 60, 1);
  AccTone(260, 110, 659, 659, 60, 1);
  AccTone(390, 400, 659, 659, 50, 1);
  AccTone(390, 400, 988, 988, 35, 1);
  AccBake(SN_TIE);
  { gain : arpege montant (do mi sol do) et accord }
  AccClear(1000);
  AccTone(0, 110, 523, 523, 60, 1);
  AccTone(110, 110, 659, 659, 60, 1);
  AccTone(220, 110, 784, 784, 60, 1);
  AccTone(330, 650, 1047, 1047, 55, 1);
  AccTone(330, 650, 659, 659, 28, 1);
  AccBake(SN_GAIN);
  { perte : notes qui descendent, plus lentes }
  AccClear(1000);
  AccTone(0, 200, 392, 392, 60, 1);
  AccTone(210, 200, 330, 330, 60, 1);
  AccTone(420, 520, 262, 262, 65, 1);
  AccBake(SN_LOSE);
  { la mise est ramassee (le rateau du croupier) : long souffle et
    jetons etouffes }
  AccClear(480);
  AccTone(0, 420, 0, 0, 85, 3);
  For K := 0 To 4 Do ChipTone(80 + K * 60, 1900 - K * 80, 25);
  AccBake(SN_SWEEP);
  { coup refuse : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
  { case de mise choisie : le jeton glisse sur le tapis }
  AccClear(110);
  AccTone(0, 80, 0, 0, 45, 3);
  ChipTone(70, 2500, 40);
  AccBake(SN_SLIDE);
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

{ N jetons a la suite, a partir de AtMs, toutes les StepMs }
Procedure ChipsAt(N, AtMs, StepMs, Vol : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do SndAt(SN_CHIP + (K And 1), AtMs + K * StepMs, Vol);
End;

{ nombre de jetons d'une mise : 1 (10 $) a 6 (500 $ et plus) }
Function ChipN(B : LongInt) : LongInt;
Begin
  ChipN := 1 + Ord(B >= 25) + Ord(B >= 50) + Ord(B >= 100) + Ord(B >= 200) + Ord(B >= 500);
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


{ --- dessin --- }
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

{ texte : coin bas gauche (X, Y) }
Procedure TextXY(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * 8; Rc[3] := Y + 16;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ --- barre de menus : modele de PM (cb, version, nombre, articles) --- }
{ ==================================================================== }
{ Cartes                                                                }
{ ==================================================================== }
{ carte : couleur * 13 + rang (0 as ... 12 roi) ; couleurs : 0 coeur,
  1 carreau, 2 trefle, 3 pique }

Function Rank(C : LongInt) : LongInt;
Begin
  Rank := C Mod 13;
End;

Function Suit(C : LongInt) : LongInt;
Begin
  Suit := C Div 13;
End;

Function IsRed(C : LongInt) : Boolean;
Begin
  IsRed := Suit(C) < 2;
End;

Function RankName(R : LongInt) : String;
Begin
  Case R Of
    0 : RankName := 'A';
    10 : RankName := 'V';
    11 : RankName := 'D';
    12 : RankName := 'R';
  Else
    RankName := IStr(R + 1);
  End;
End;

{ symbole de la couleur (police : 3 coeur, 4 carreau, 5 trefle, 6 pique) }
Function SuitCh(C : LongInt) : String;
Begin
  SuitCh := Chr(3 + Suit(C));
End;

Procedure DrawBack(Hps, X, Y : LongInt);
Var K : LongInt;
Begin
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, CLR_WHITE, DRO_FILL, 10);
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, CLR_BLACK, DRO_OUTLINE, 10);
  GBox(Hps, X + 4, Y + 4, X + CardW - 5, Y + CardH - 5, CLR_DARKBLUE, DRO_FILL, 6);
  { treillis original : losanges bleus }
  K := 0;
  While K < CardW + CardH Do
  Begin
    GLn(Hps, X + 5 + MaxI(0, K - CardH + 10), Y + 5 + MinI(K, CardH - 10), X + 5 + MinI(K, CardW - 10),
        Y + 5 + MaxI(0, K - CardW + 10), CLR_BLUE);
    K := K + 8;
  End;
  GBox(Hps, X + CardW Div 2 - 14, Y + CardH Div 2 - 12, X + CardW Div 2 + 14, Y + CardH Div 2 + 12, CLR_YELLOW,
       DRO_FILL, 24);
  TextXY(Hps, X + CardW Div 2 - 8, Y + CardH Div 2 - 8, '2', CLR_DARKBLUE, CLR_YELLOW);
End;

{ disposition des symboles d'une carte numerotee : colonne (G, C, D) et
  ligne (0 a 6) de chaque symbole }
Function PipLayout(N : LongInt) : String;
Begin
  Case N Of
    1 : PipLayout := 'C3';
    2 : PipLayout := 'C0C6';
    3 : PipLayout := 'C0C3C6';
    4 : PipLayout := 'G0D0G6D6';
    5 : PipLayout := 'G0D0C3G6D6';
    6 : PipLayout := 'G0D0G3D3G6D6';
    7 : PipLayout := 'G0D0C1G3D3G6D6';
    8 : PipLayout := 'G0D0C1G3D3C5G6D6';
    9 : PipLayout := 'G0D0G2D2C3G4D4G6D6';
  Else
    PipLayout := 'G0D0C1G2D2G4D4C5G6D6';
  End;
End;

Procedure DrawPips(Hps, X, Y, C : LongInt; Fg : LongInt);
Var L, S : String; K, Px, Py, Cx : LongInt;
Begin
  L := PipLayout(Rank(C) + 1);
  S := SuitCh(C);
  Cx := X + CardW Div 2 - 4;
  K := 1;
  While K < Length(L) Do
  Begin
    Case L[K] Of
      'G' : Px := Cx - 14;
      'D' : Px := Cx + 14;
    Else
      Px := Cx;
    End;
    Py := Y + CardH - 34 - ((Ord(L[K + 1]) - 48) * (CardH - 50)) Div 6;
    TextXY(Hps, Px, Py, S, Fg, CLR_WHITE);
    K := K + 2;
  End;
End;

Procedure DrawFace(Hps, X, Y, C : LongInt; Hilite : Boolean);
Var Fg, Bg : LongInt; S : String;
Begin
  If Hilite Then Bg := CLR_YELLOW Else Bg := CLR_WHITE;
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, Bg, DRO_FILL, 10);
  GBox(Hps, X, Y, X + CardW - 1, Y + CardH - 1, CLR_BLACK, DRO_OUTLINE, 10);
  If IsRed(C) Then Fg := CLR_RED Else Fg := CLR_BLACK;
  S := RankName(Rank(C));
  TextXY(Hps, X + 4, Y + CardH - 20, S, Fg, Bg);
  TextXY(Hps, X + 4 + Length(S) * 8, Y + CardH - 20, SuitCh(C), Fg, Bg);
  If Rank(C) >= 10 Then
  Begin
    { figure : cadre colore, lettre et symbole }
    GBox(Hps, X + 16, Y + 22, X + CardW - 17, Y + CardH - 23, CLR_DARKBLUE, DRO_OUTLINE, 0);
    GBox(Hps, X + 17, Y + 23, X + CardW - 18, Y + CardH - 24, CLR_YELLOW, DRO_FILL, 0);
    GBox(Hps, X + 22, Y + CardH Div 2 - 2, X + CardW - 23, Y + CardH - 30, Fg, DRO_FILL, 8);
    TextXY(Hps, X + CardW Div 2 - 8, Y + CardH Div 2 - 18, S + SuitCh(C), Fg, CLR_YELLOW);
    GLn(Hps, X + 22, Y + CardH Div 2 - 2, X + CardW Div 2, Y + CardH - 30, CLR_YELLOW);
    GLn(Hps, X + CardW Div 2, Y + CardH - 30, X + CardW - 23, Y + CardH Div 2 - 2, CLR_YELLOW);
  End
  Else If Rank(C) = 0 Then
  Begin
    GBox(Hps, X + CardW Div 2 - 14, Y + CardH Div 2 - 14, X + CardW Div 2 + 14, Y + CardH Div 2 + 14, Fg,
         DRO_OUTLINE, 28);
    TextXY(Hps, X + CardW Div 2 - 4, Y + CardH Div 2 - 8, SuitCh(C), Fg, Bg);
  End
  Else DrawPips(Hps, X, Y, C, Fg);
  { indice du coin bas droit apres les symboles (leur fond ne le cache pas) }
  TextXY(Hps, X + CardW - 6 - (Length(S) + 1) * 8, Y + 4, S + SuitCh(C), Fg, Bg);
End;

{ valeur d'une carte pour le poker : 2 .. 14 (l'as est haut) }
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
{ Baccarat : valeurs, sabot, coup                                       }
{ ==================================================================== }

{ valeur au baccarat : as 1, 2 a 9, dix et figures 0 }
Function BVal(C : LongInt) : LongInt;
Begin
  If Rank(C) >= 9 Then BVal := 0 Else BVal := Rank(C) + 1;
End;

Procedure ShuffleShoe;
Var I, J, T : LongInt;
Begin
  For I := 0 To ShoeN - 1 Do Shoe[I] := I Mod 52;
  For I := ShoeN - 1 DownTo 1 Do
  Begin
    J := Rnd(I + 1);
    T := Shoe[I]; Shoe[I] := Shoe[J]; Shoe[J] := T;
  End;
  ShoePos := 0;
  Shuffled := 1;                                { les cartes battues s'entendent a la donne }
End;

Function NextCard : LongInt;
Begin
  If ShoePos >= ShoeN Then ShuffleShoe;
  NextCard := Shoe[ShoePos];
  Inc(ShoePos);
End;

{ total des N premieres cartes d'une main }
Function Total(Var H : THand3; N : LongInt) : LongInt;
Var I, T : LongInt;
Begin
  T := 0;
  For I := 0 To N - 1 Do T := T + BVal(H[I]);
  Total := T Mod 10;
End;

{ tableau du Banquier quand le Joueur a tire sa troisieme carte (valeur P3) }
Function BankerDraws(BT, P3 : LongInt) : Boolean;
Begin
  Case BT Of
    0, 1, 2 : BankerDraws := True;
    3 : BankerDraws := P3 <> 8;
    4 : BankerDraws := (P3 >= 2) And (P3 <= 7);
    5 : BankerDraws := (P3 >= 4) And (P3 <= 7);
    6 : BankerDraws := (P3 = 6) Or (P3 = 7);
  Else
    BankerDraws := False;
  End;
End;

{ nombre de cartes deja montrees de chaque main }
Function ShownP : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To Shown - 1 Do If Order[I] < 10 Then Inc(N);
  ShownP := N;
End;

Function ShownB : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To Shown - 1 Do If Order[I] >= 10 Then Inc(N);
  ShownB := N;
End;

{ le coup entier est tire d'avance ; les cartes sont montrees une a une }
Procedure PlayCoup;
Var PT, BT, P3 : LongInt;
Begin
  If ShoePos > ShoeN - 12 Then ShuffleShoe;
  PC[0] := NextCard; BC[0] := NextCard; PC[1] := NextCard; BC[1] := NextCard;
  NP := 2; NB := 2;
  Order[0] := 0; Order[1] := 10; Order[2] := 1; Order[3] := 11; NOrd := 4;
  PT := Total(PC, 2); BT := Total(BC, 2);
  If (PT < 8) And (BT < 8) Then
  Begin
    P3 := -1;
    If PT <= 5 Then
    Begin
      PC[2] := NextCard; NP := 3; P3 := BVal(PC[2]);
      Order[NOrd] := 2; Inc(NOrd);
    End;
    If ((P3 < 0) And (BT <= 5)) Or ((P3 >= 0) And BankerDraws(BT, P3)) Then
    Begin
      BC[2] := NextCard; NB := 3;
      Order[NOrd] := 12; Inc(NOrd);
    End;
  End;
  Shown := 0;
End;

Function SideName(W : LongInt) : String;
Begin
  Case W Of
    0 : SideName := 'Joueur';
    1 : SideName := 'Banquier';
  Else
    SideName := Chr(144) + 'galit' + Chr(130);
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

{ carte dont le coin haut gauche est (X, Y) (Y vers le bas) }
Procedure CardAt(X, Y, C : LongInt; Face : Boolean);
Var Yb : LongInt;
Begin
  Yb := CH - Y - CardH;
  If Face Then DrawFace(Hps, X, Yb, C, False) Else DrawBack(Hps, X, Yb);
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure CenterTxt(X0, W, Y : LongInt; S : String; Fg : LongInt);
Begin
  OutTxt(X0 + (W - Length(S) * 8) Div 2, Y, S, Fg, CLR_DARKGREEN);
End;

{ jeton de casino (Y vers le bas) }
Procedure Chip(Cx, Cy, V : LongInt);
Var C, K : LongInt;
Begin
  If V >= 500 Then C := CLR_PINK Else If V >= 100 Then C := CLR_BLACK Else If V >= 50 Then C := CLR_BLUE
  Else If V >= 25 Then C := CLR_DARKGREEN Else C := CLR_RED;
  Disc(Cx + 1, Cy + 2, 15, CLR_BLACK);
  Disc(Cx, Cy, 15, C);
  For K := 0 To 7 Do
    FBar(Cx - 2 + (13 * (K Mod 3 - 1)) * Ord(K < 6), Cy - 14 + (K Div 3) * 12, Cx + 1 + (13 * (K Mod 3 - 1)) * Ord(K < 6),
         Cy - 13 + (K Div 3) * 12, CLR_WHITE);
  Disc(Cx, Cy, 10, CLR_WHITE);
  Disc(Cx, Cy, 9, C);
  If C = CLR_BLACK Then OutTxt(Cx - Length(IStr(V)) * 4, Cy - 8, IStr(V), CLR_WHITE, C)
  Else OutTxt(Cx - Length(IStr(V)) * 4, Cy - 8, IStr(V), CLR_WHITE, C);
End;

Function ZoneX(Z : LongInt) : LongInt;
Begin
  ZoneX := TX + 15 + Z * (ZoneW + 10);
End;

Procedure DrawZone(Z : LongInt);
Var X, Fg, Bg : LongInt; S, Pay : String;
Begin
  X := ZoneX(Z);
  If BetOn = Z Then Bg := CLR_GREEN Else Bg := CLR_DARKGREEN;
  If BetOn = Z Then Fg := CLR_BLACK Else Fg := CLR_WHITE;
  If (Phase = 2) And (Winner = Z) Then Fg := CLR_YELLOW;
  FBar(X, ZoneY, X + ZoneW - 1, ZoneY + ZoneH - 1, Bg);
  Edge(X, ZoneY, X + ZoneW - 1, ZoneY + ZoneH - 1, CLR_YELLOW, CLR_YELLOW);
  Edge(X + 2, ZoneY + 2, X + ZoneW - 3, ZoneY + ZoneH - 3, CLR_YELLOW, CLR_YELLOW);
  Case Z Of
    0 : Begin S := 'JOUEUR'; Pay := '1 pour 1'; End;
    1 : Begin S := 'BANQUIER'; Pay := '0,95 pour 1'; End;
  Else
    Begin S := Chr(144) + 'GALIT' + Chr(144); Pay := '8 pour 1'; End;
  End;
  OutTxt(X + (ZoneW - Length(S) * 8) Div 2, ZoneY + 8, S, Fg, Bg);
  If BetOn = Z Then OutTxt(X + (ZoneW - Length(Pay) * 8) Div 2, ZoneY + 26, Pay, CLR_DARKGREEN, Bg)
  Else OutTxt(X + (ZoneW - Length(Pay) * 8) Div 2, ZoneY + 26, Pay, CLR_PALEGRAY, Bg);
  OutTxt(X + 6, ZoneY + ZoneH - 20, IStr(Z + 1), CLR_PALEGRAY, Bg);
  If BetOn = Z Then
  Begin
    If Phase = 0 Then Chip(X + ZoneW Div 2, ZoneY + 62, Bet) Else Chip(X + ZoneW Div 2, ZoneY + 62, Staked);
  End;
End;

{ une main : titre, cartes montrees, total }
Procedure DrawHand(X0 : LongInt; Var H : THand3; N : LongInt; S : String; Side : LongInt);
Var I, W, T, Fg : LongInt;
Begin
  W := TW Div 2;
  If (Phase = 2) And (Winner = Side) Then Fg := CLR_YELLOW Else Fg := CLR_WHITE;
  CenterTxt(X0, W, TY + 10, S, Fg);
  If N = 0 Then
  Begin
    For I := 0 To 1 Do
      Edge(X0 + 34 + I * CStep, HandY, X0 + 34 + I * CStep + CardW - 1, HandY + CardH - 1, CLR_GREEN, CLR_GREEN);
    Exit;
  End;
  For I := 0 To N - 1 Do CardAt(X0 + 34 + I * CStep, HandY, H[I], True);
  T := Total(H, N);
  { pastille du total }
  Disc(X0 + W Div 2, HandY + CardH + 26, 17, CLR_BLACK);
  Disc(X0 + W Div 2, HandY + CardH + 26, 15, CLR_WHITE);
  BigText(X0 + W Div 2 - 7, HandY + CardH + 10, IStr(T), CLR_DARKBLUE, CLR_WHITE);
  If (N = 2) And (T >= 8) Then CenterTxt(X0, W, HandY + CardH + 46, 'Naturel', CLR_YELLOW);
End;

Procedure DrawTable;
Var S : String; P, B : LongInt;
Begin
  FBar(TX, TY, TX + TW - 1, TY + THt - 1, CLR_DARKGREEN);
  Edge(TX - 2, TY - 2, TX + TW + 1, TY + THt + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(TX - 1, TY - 1, TX + TW, TY + THt, CLR_BLACK, CLR_PALEGRAY);
  FBar(TX + TW Div 2, TY + 8, TX + TW Div 2, TY + 200, CLR_GREEN);
  If Phase = 0 Then
  Begin
    P := 0; B := 0;
  End
  Else
  Begin
    P := ShownP; B := ShownB;
  End;
  DrawHand(TX, PC, P, 'JOUEUR', 0);
  DrawHand(TX + TW Div 2, BC, B, 'BANQUIER', 1);
  If Phase = 2 Then
  Begin
    If Winner = 2 Then S := Chr(144) + 'GALIT' + Chr(144) Else S := SideName(Winner) + ' gagne';
    FBar(TX + 20, TY + 206, TX + TW - 21, TY + 252, CLR_DARKGREEN);
    BigText(TX + (TW - Length(S) * 16) Div 2, TY + 206, S, CLR_YELLOW, CLR_DARKGREEN);
    If Gain > Staked Then S := 'Vous gagnez ' + Dollars(Gain - Staked)
    Else If Gain = Staked Then S := 'Mise rendue (' + Dollars(Staked) + ')'
    Else S := 'Vous perdez ' + Dollars(Staked);
    CenterTxt(TX, TW, TY + 240, S, CLR_WHITE);
  End
  Else If (Phase = 0) And (Demo <> 0) Then
  Begin
    CenterTxt(TX, TW, TY + 214, 'D' + Chr(130) + 'monstration : l''ordinateur mise.', CLR_YELLOW);
    CenterTxt(TX, TW, TY + 232, 'Clic, touche ou manette : arr' + Chr(136) + 't.', CLR_WHITE);
  End
  Else If Phase = 0 Then
  Begin
    If PadReady Then
    Begin
      CenterTxt(TX, TW, TY + 214, 'Croix : case (gauche, droite), mise (haut, bas),', CLR_WHITE);
      CenterTxt(TX, TW, TY + 232, 'puis A : Distribuer.', CLR_YELLOW);
    End
    Else
    Begin
      CenterTxt(TX, TW, TY + 214, 'Choisissez une case (1, 2, 3), la mise (+ -),', CLR_WHITE);
      CenterTxt(TX, TW, TY + 232, 'puis Distribuer (Espace).', CLR_YELLOW);
    End;
  End;
  DrawZone(0); DrawZone(1); DrawZone(2);
  CenterTxt(TX, TW, ZoneY + ZoneH + 6, 'Sabot de ' + IStr(NDecks) + ' jeux : ' + IStr(ShoeN - ShoePos) + ' cartes',
            CLR_PALEGRAY);
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then S := 'Manette : inactive'
    Else If PadConn <> 0 Then S := 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te'
    Else S := 'Manette ' + IStr(PadIdx + 1) + ' : aucune';
    CenterTxt(TX, TW, ZoneY + ZoneH + 22, S, CLR_PALEGRAY);
  End;
End;

Procedure DrawPanel;
Var S : String; I, C, X, Y : LongInt;
Begin
  BigText(PnX + (PW - 8 * 16) Div 2, TY + 2, 'BACCARAT', CLR_DARKRED, CLR_PALEGRAY);
  OutTxt(PnX, TY + 40, 'Votre argent', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, TY + 58, PnX + PW - 1, TY + 98, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, TY + 59, PnX + PW - 2, TY + 97, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, TY + 60, PnX + PW - 3, TY + 96, CLR_WHITE);
  S := Dollars(Money);
  BigText(PnX + PW - 8 - Length(S) * 16, TY + 62, S, CLR_DARKGREEN, CLR_WHITE);
  OutTxt(PnX, TY + 106, 'Mise : ' + Dollars(Bet), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, TY + 124, 'Sur : ' + SideName(BetOn), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, TY + 142, 'Coups : ' + IStr(Hands), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, TY + 160, 'Gagn' + Chr(130) + 's : ' + IStr(Won), CLR_BLACK, CLR_PALEGRAY);
  Button(PnX, TY + 184, 68, 28, 'Mise -', Phase <> 1);
  Button(PnX + 72, TY + 184, 68, 28, 'Mise +', Phase <> 1);
  Button(PnX, TY + 218, PW, 30, 'Distribuer', Phase <> 1);
  Button(PnX, TY + 254, PW, 30, 'Nouvelle partie', True);
  { historique des coups : J bleu, B rouge, E vert }
  OutTxt(PnX, TY + 292, 'Derniers coups', CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX, TY + 310, PnX + PW - 1, TY + 380, CLR_WHITE);
  Edge(PnX, TY + 310, PnX + PW - 1, TY + 380, CLR_DARKGRAY, CLR_WHITE);
  For I := 0 To NHist - 1 Do
  Begin
    X := PnX + 12 + (I Mod 6) * 23; Y := TY + 323 + (I Div 6) * 22;
    Case Hist[I] Of
      0 : C := CLR_BLUE;
      1 : C := CLR_RED;
    Else
      C := CLR_DARKGREEN;
    End;
    Disc(X, Y, 8, C);
    S := Copy('JBE', Hist[I] + 1, 1);
    OutTxt(X - 3, Y - 8, S, CLR_WHITE, C);
  End;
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
  SetMark(CM_PLAYER, BetOn = 0); SetMark(CM_BANKER, BetOn = 1); SetMark(CM_TIE, BetOn = 2);
  SetMark(CM_FAST, Fast <> 0);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Baccarat - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Baccarat'));
End;

Procedure NewGame;
Begin
  Money := StartMoney; Hands := 0; Won := 0; Phase := 0; NHist := 0; NP := 0; NB := 0; DealT := 0;
  If (Bet < 10) Or (Bet > Money) Then Bet := 50;
  ShuffleShoe;
  Msg := 'Nouvelle partie : vous avez ' + Dollars(Money) + '. Misez sur le Joueur, le Banquier ou l''' +
         Chr(130) + 'galit' + Chr(130) + '.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : nouvelle partie, ' + Dollars(Money) +
                           '. (Clic ou touche : arr' + Chr(136) + 't)';
  Redraw;
End;

Procedure SaveIni; Forward;

Procedure ChooseSide(Z : LongInt);
Begin
  If Phase = 1 Then Exit;
  If (Z <> BetOn) Or (Phase = 2) Then PlaySnd(SN_SLIDE);
  BetOn := Z;
  If Phase = 2 Then Phase := 0;
  SetMarks;
  If Demo = 0 Then SaveIni;                     { la demonstration ne change pas les reglages }
  Msg := 'Vous misez ' + Dollars(Bet) + ' sur : ' + SideName(Z) + '.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Dollars(Bet) + ' sur : ' + SideName(Z) + '...';
  Redraw;
End;

Procedure ChangeBet(D : LongInt);
Var Nb : LongInt;
Begin
  If Phase = 1 Then Exit;
  Nb := Bet + D;
  If Nb < 10 Then Nb := 10;
  If Nb > Money Then Nb := Money;
  If Nb < 10 Then Nb := 10;
  If Nb = Bet Then
  Begin
    Deny;
    Exit;
  End;
  { un jeton ajoute (plus aigu) ou retire }
  If Nb > Bet Then SndAt(SN_CHIP, 0, 200) Else SndAt(SN_CHIP2, 0, 170);
  SndFlush;
  Bet := Nb;
  If Phase = 2 Then Phase := 0;
  If Demo = 0 Then SaveIni;
  Msg := 'Mise : ' + Dollars(Bet) + ' sur : ' + SideName(BetOn) + '.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Dollars(Bet) + ' sur : ' + SideName(BetOn) + '...';
  Redraw;
End;

{ mise fixee d'un coup (B de la manette : 10 $) }
Procedure SetBet(V : LongInt);
Begin
  If Phase = 1 Then Exit;
  If V > Money Then V := Money;
  If V < 10 Then V := 10;
  If V = Bet Then
  Begin
    Deny;
    Exit;
  End;
  ChangeBet(V - Bet);
End;

Var
  SetAt : LongInt;                               { depart du son du resultat (ms ; donne rapide) }

{ son du resultat : le gagnant du coup, puis votre sort (gain et pluie
  de jetons, mise rendue, ou rateau et notes qui descendent) }
Procedure SettleSnd;
Var A, N : LongInt;
Begin
  Case Winner Of
    0 : LastSide := SN_PWIN;
    1 : LastSide := SN_BWIN;
  Else
    LastSide := SN_TIE;
  End;
  SndAt(LastSide, SetAt, 256);
  A := SetAt + SndLen[LastSide] * 1000 Div SndRate - 150;
  SetAt := 0;
  If Gain > Staked Then
  Begin
    LastEnd := SN_GAIN;
    N := MinI(12, 2 + (Gain - Staked) Div 25);
    LastChips := N;
    SndAt(SN_GAIN, A, 230);
    ChipsAt(N, A + 120, 55, 200);
  End
  Else If Gain = Staked Then
  Begin
    LastEnd := SN_CHIP; LastChips := 1;
    ChipsAt(1, A + 60, 55, 220);
  End
  Else
  Begin
    LastEnd := SN_LOSE; LastChips := 0;
    SndAt(SN_SWEEP, A, 220);
    SndAt(SN_LOSE, A + 380, 230);
  End;
  SndFlush;
End;

Procedure Settle;
Var PT, BT, K : LongInt;
Begin
  PT := Total(PC, NP); BT := Total(BC, NB);
  If PT > BT Then Winner := 0 Else If BT > PT Then Winner := 1 Else Winner := 2;
  Gain := 0;
  If BetOn = Winner Then
  Begin
    Case Winner Of
      0 : Gain := 2 * Staked;
      1 : Gain := Staked + (Staked * 95) Div 100;
    Else
      Gain := 9 * Staked;
    End;
  End
  Else If Winner = 2 Then Gain := Staked;        { egalite : mises Joueur et Banquier rendues }
  Money := Money + Gain;
  Inc(Hands);
  If Gain > Staked Then Inc(Won);
  If NHist = 18 Then
  Begin
    For K := 0 To 16 Do Hist[K] := Hist[K + 1];
    NHist := 17;
  End;
  Hist[NHist] := Winner; Inc(NHist);
  Phase := 2; DealT := 0;
  SettleSnd;
  { vibration : mise perdue (courte), egalite gagnee (forte) }
  If Gain < Staked Then PadRumble(50, 50, 3)
  Else If (Winner = 2) And (BetOn = 2) Then PadRumble(120, 120, 10);
  Msg := 'Joueur ' + IStr(PT) + ', Banquier ' + IStr(BT) + ' : ';
  If Winner = 2 Then Msg := Msg + Chr(130) + 'galit' + Chr(130) + '. ' Else Msg := Msg + SideName(Winner) + ' gagne. ';
  If Gain > Staked Then Msg := Msg + 'Vous gagnez ' + Dollars(Gain - Staked) + ' !'
  Else If Gain = Staked Then Msg := Msg + 'Votre mise est rendue.'
  Else Msg := Msg + 'Vous perdez ' + Dollars(Staked) + '.';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'mo : ' + Msg;
  If Bet > Money Then Bet := Money;
  If Bet < 10 Then Bet := 10;
  Redraw;
  If Money < 10 Then
  Begin
    If Demo <> 0 Then
    Begin
      Msg := 'D' + Chr(130) + 'monstration : ruin' + Chr(130) + ' apr' + Chr(138) + 's ' + IStr(Hands) +
             ' coups, une nouvelle partie suit...';
      Redraw;
      Exit;
    End;
    If PadReady Or (TestMode <> 0) Then
    Begin
      { manette : pas de boite de message, A ou Start pour recommencer }
      Msg := 'Vous ' + Chr(136) + 'tes ruin' + Chr(130) + ' apr' + Chr(138) + 's ' + IStr(Hands) +
             ' coups.  A, Start ou F2 : nouvelle partie.';
      Redraw;
      Exit;
    End;
    If Ask('Vous ' + Chr(136) + 'tes ruin' + Chr(130) + ' apr' + Chr(138) + 's ' + IStr(Hands) + ' coups.' + Chr(10) +
           Chr(10) + 'Nouvelle partie ?', 'Baccarat', MB_YESNO Or MB_QUERY) = MBID_YES Then NewGame;
  End;
End;

{ le coup est-il un naturel (8 ou 9 sur deux cartes) ? }
Function Natural : Boolean;
Begin
  Natural := (Total(PC, 2) >= 8) Or (Total(BC, 2) >= 8);
End;

{ son de la carte K de la donne (Order[K]) DelayMs apres maintenant :
  claquement, ou glissade et suspense pour une troisieme carte ; la
  quatrieme carte d'un naturel sonne la clochette }
Procedure CardSnd(K, DelayMs : LongInt);
Begin
  If (Order[K] = 2) Or (Order[K] = 12) Then SndAt(SN_THIRD, DelayMs, 230)
  Else SndAt(SN_CARD, DelayMs, 230);
  If (K = 3) And Natural Then SndAt(SN_NAT, DelayMs + 80, 220);
End;

Procedure Deal;
Var K, T : LongInt;
Begin
  If Phase = 1 Then Exit;
  If Bet > Money Then
  Begin
    Deny;
    Msg := 'Mise trop forte : vous avez ' + Dollars(Money) + '.';
    Redraw;
    Exit;
  End;
  Money := Money - Bet; Staked := Bet;
  Shuffled := 0;
  PlayCoup;
  Phase := 1;
  Msg := 'Distribution : ' + Dollars(Staked) + ' sur : ' + SideName(BetOn) + '...';
  If Demo <> 0 Then Msg := 'D' + Chr(130) + 'monstration : ' + Dollars(Staked) + ' sur : ' + SideName(BetOn) + '...';
  { sabot battu (nouveau ou fini), puis les jetons mises }
  T := 0;
  If Shuffled <> 0 Then
  Begin
    SndAt(SN_SHUF, 0, 200);
    T := 600;
  End;
  ChipsAt(ChipN(Staked), T, 70, 220);
  If Fast <> 0 Then
  Begin
    { donne rapide : tout est montre, les cartes sonnent en 0,3 s }
    For K := 0 To NOrd - 1 Do CardSnd(K, T + 200 + K * 60);
    SetAt := T + 300 + NOrd * 60;
    Shown := NOrd;
    Settle;
  End
  Else
  Begin
    SndFlush;
    DealT := DealLead + T Div TickMs;
    Redraw;
  End;
End;

{ un tic de la donne : la carte suivante quand l'attente est finie }
Procedure DealTick;
Begin
  If Phase <> 1 Then Exit;
  If DealT > 1 Then
  Begin
    Dec(DealT);
    Exit;
  End;
  If Shown < NOrd Then
  Begin
    CardSnd(Shown, 0);
    SndFlush;
    Inc(Shown);
    If Shown >= NOrd Then DealT := DealEnd
    Else If (Order[Shown] = 2) Or (Order[Shown] = 12) Then DealT := DealThird
    Else DealT := DealStep;
    Redraw;
  End
  Else Settle;
End;

{ A pendant la donne : le reste des cartes tout de suite }
Procedure FinishDeal;
Var K : LongInt;
Begin
  If Phase <> 1 Then Exit;
  For K := Shown To NOrd - 1 Do CardSnd(K, (K - Shown) * 60);
  SetAt := (NOrd - Shown) * 60 + 100;
  Shown := NOrd;
  Settle;
End;

{ ==================================================================== }
{ Reglages : BACCARAT.INI, a cote de BACCARAT.EXE (sinon C:\)           }
{ ==================================================================== }

{ Le fichier est lu et ecrit par DosOpen / DosRead / DosWrite : sur le
  CD-ROM (lecture seule) l'ecriture echoue sans bruit et la lecture d'un
  fichier absent rend une erreur franche (reglages par defaut). Pendant
  la demonstration, ce sont la mise, la case et la donne rapide du joueur
  (d'avant la demonstration) qui sont ecrites. }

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
  IniPath := S + 'BACCARAT.INI';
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
  IniPut('[Baccarat]');
  If Demo <> 0 Then
  Begin
    IniPut('Mise=' + IStr(SaveBet)); IniPut('Case=' + IStr(SaveOn + 1)); IniPut('Rapide=' + IStr(SaveFast));
  End
  Else
  Begin
    IniPut('Mise=' + IStr(Bet)); IniPut('Case=' + IStr(BetOn + 1)); IniPut('Rapide=' + IStr(Fast));
  End;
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
  If Key = 'MISE' Then
  Begin
    If (V >= 10) And (V <= StartMoney) Then Bet := (V Div 10) * 10;
  End
  Else If Key = 'CASE' Then
  Begin
    If (V >= 1) And (V <= 3) Then BetOn := V - 1;
  End
  Else If Key = 'RAPIDE' Then Fast := Ord(V <> 0)
  Else If Key = 'SON' Then SoundOn := Ord(V <> 0)
  Else If Key = 'MANETTE' Then PadUse := Ord(V <> 0)
  Else If Key = 'VIBRATIONS' Then PadVib := Ord(V <> 0)
  Else If Key = 'NUMMANETTE' Then PadIdx := MaxI(0, MinI(V - 1, 3));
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
{ Demonstration : l'ordinateur mise a votre place                       }
{ ==================================================================== }

Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  SaveBet := Bet; SaveOn := BetOn; SaveFast := Fast;
  Demo := 1; Fast := 0; DemoStep := 0; DemoT := DemoThink; DemoCoups := 0; PadRepD := 0;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration ;
  une nouvelle partie commence avec la mise, la case et la donne rapide
  d'avant }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0;
  Bet := SaveBet; BetOn := SaveOn; Fast := SaveFast;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ la mise et la case du prochain coup : environ 5 % de l'argent (une fois
  sur quatre 10 %), arrondi a 10 $, de 10 $ a 200 $ ; l'Egalite une fois
  sur douze, une fois sur quatre le gagnant du coup precedent, sinon le
  Banquier (55 %) ou le Joueur }
Procedure DemoPlan;
Var A : LongInt;
Begin
  If Rnd(12) = 0 Then DemoSide := 2
  Else If (Rnd(4) = 0) And (NHist > 0) And (Hist[NHist - 1] < 2) Then DemoSide := Hist[NHist - 1]
  Else If Rnd(100) < 55 Then DemoSide := 1
  Else DemoSide := 0;
  A := Money Div 20;
  If Rnd(4) = 0 Then A := Money Div 10;
  A := ((A + 5) Div 10) * 10;
  If A > 200 Then A := 200;
  If A > Money Then A := (Money Div 10) * 10;
  If A < 10 Then A := 10;
  DemoAmt := A;
End;

{ un tic de la demonstration : reflexion, case (une a la fois), mise
  (cran par cran), distribution, resultat affiche }
Procedure DemoTick;
Var D : LongInt;
Begin
  If DemoT > 0 Then
  Begin
    Dec(DemoT);
    If DemoT > 0 Then Exit;
  End;
  Case DemoStep Of
    0 :
      If Phase <> 1 Then
      Begin
        If Money < 10 Then
        Begin
          NewGame;
          DemoT := DemoThink;
          Exit;
        End;
        DemoPlan;
        DemoStep := 1; DemoT := DemoMove;
      End;
    1 :
      Begin
        If BetOn < DemoSide Then ChooseSide(BetOn + 1)
        Else If BetOn > DemoSide Then ChooseSide(BetOn - 1)
        Else If Phase = 2 Then ChooseSide(BetOn)
        Else
        Begin
          DemoStep := 2; DemoT := DemoBet;
          Exit;
        End;
        DemoT := DemoMove;
      End;
    2 :
      Begin
        D := DemoAmt - Bet;
        If D = 0 Then
        Begin
          DemoStep := 3; DemoT := DemoGo;
          Exit;
        End;
        If D >= 50 Then D := 50 Else If D <= -50 Then D := -50 Else If D > 0 Then D := 10 Else D := -10;
        ChangeBet(D);
        DemoT := DemoBet;
      End;
    3 :
      Begin
        Inc(DemoCoups);
        Deal;
        DemoStep := 4; DemoT := 1;
      End;
  Else
    If Phase = 2 Then
    Begin
      DemoStep := 0;
      If Money < 10 Then DemoT := DemoRuin Else DemoT := DemoHand;
    End
    Else DemoT := 1;
  End;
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
  LAdd('Souris : cliquer une case de mise (Joueur, Banquier, ' + Chr(144) + 'galit' + Chr(130) + ') ; boutons du ' +
       'panneau (Mise -, Mise +, Distribuer, Nouvelle partie).' + Chr(10) + Chr(10));
  LAdd('Clavier : 1, 2, 3 ou fl' + Chr(138) + 'ches gauche et droite (case de mise), + et -, fl' + Chr(138) +
       'ches haut et bas (10 $), Page haut et Page bas (100 $), Espace ou Entr' + Chr(130) + 'e (distribuer), ' +
       'N ou F2 (nouvelle partie), D (d' + Chr(130) + 'monstration), F1.' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix, chapeau ou stick gauche (gauche, droite : case ; ' +
       'haut, bas : mise de 10 $), LB et RB (100 $), B (mise de 10 $), A (distribuer ; pendant la donne : ');
  LAdd('les cartes tout de suite), X (donne rapide), Start (nouvelle partie), Affichage (d' + Chr(130) +
       'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur mise ' + Chr(133) + ' votre place, ' + Chr(133) +
       ' un rythme lisible ; un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Baccarat - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons et
    Quitter) ; Nouvelle partie s'arrete la }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then
  Begin
    StopDemo;
    If Id = CM_NEW Then Exit;
  End;
  Case Id Of
    CM_NEW : NewGame;
    CM_DEAL : Deal;
    CM_PLAYER : ChooseSide(0);
    CM_BANKER : ChooseSide(1);
    CM_TIE : ChooseSide(2);
    CM_MORE : ChangeBet(10);
    CM_LESS : ChangeBet(-10);
    CM_FAST :
      Begin
        Fast := 1 - Fast;
        SetMarks;
        SaveIni;
        If Fast <> 0 Then Msg := 'Donne rapide : les cartes sont montr' + Chr(130) + 'es d''un coup.'
        Else Msg := 'Donne normale : les cartes arrivent une ' + Chr(133) + ' une.';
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
    CM_KEYS : ShowKeys;
    CM_RULES :
      Begin
        LClr;
        LAdd('Misez sur le Joueur (paye 1 pour 1), le Banquier (paye 0,95 pour 1 : 5 % de commission) ou l''' +
             Chr(130) + 'galit' + Chr(130) + ' (paye 8 pour 1 ; sur une ' + Chr(130) + 'galit' + Chr(130) +
             ', les mises Joueur et Banquier sont rendues).' + Chr(10) + Chr(10));
        LAdd('Chaque main re' + Chr(135) + 'oit deux cartes. L''as vaut 1, le 10 et les figures 0, les autres ' +
             'cartes leur valeur ; seul le chiffre des unit' + Chr(130) + 's compte (15 = 5). ');
        LAdd('Un 8 ou un 9 sur deux cartes est un naturel : le coup s''arr' + Chr(136) + 'te. Sinon le Joueur ' +
             'tire une troisi' + Chr(138) + 'me carte avec 0 ' + Chr(133) + ' 5 ; le Banquier tire avec 0 ' + Chr(133) +
             ' 2, ou selon la troisi' + Chr(138) + 'me carte du Joueur ');
        LAdd('(3 : sauf un 8 ; 4 : 2 ' + Chr(133) + ' 7 ; 5 : 4 ' + Chr(133) + ' 7 ; 6 : 6 ou 7), ou avec 0 ' +
             Chr(133) + ' 5 si le Joueur n''a pas tir' + Chr(130) + '. La main la plus proche de 9 gagne.' +
             Chr(10) + Chr(10));
        LAdd('Clavier : 1, 2, 3 (case de mise), + et - (mise), Espace ou Entr' + Chr(130) + 'e (distribuer), ' +
             'F2 (nouvelle partie), D (d' + Chr(130) + 'monstration). Souris : les cases du tapis et les boutons.' +
             Chr(10));
        LAdd('Manette : croix (case, mise), A (distribuer), LB et RB (mise). D' + Chr(130) + 'tails : Aide, ' +
             'Commandes.' + Chr(10) + Chr(10));
        LAdd('Sons : cartes battues et distribu' + Chr(130) + 'es, troisi' + Chr(138) + 'me carte, jetons, naturel, ' +
             'gagnant du coup, gain ou perte (menu Partie, Sons).');
        Dummy := LMsgBox('Baccarat - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
      End;
    CM_ABOUT : Dummy := Ask('Baccarat pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'BACCARAT.PAS de 7iles (Turbo Pascal et BGI) ; sons, manette de jeu et d' + Chr(130) +
                            'monstration.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et compil' + Chr(130) + ' par OS2PC.',
                            'A propos de Baccarat', MB_OK Or MB_INFORMATION);
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y, Z : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  For Z := 0 To 2 Do
    If (X >= ZoneX(Z)) And (X < ZoneX(Z) + ZoneW) And (Y >= ZoneY) And (Y < ZoneY + ZoneH) Then
    Begin
      ChooseSide(Z);
      Exit;
    End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= TY + 184) And (Y < TY + 212) Then
    Begin
      If X < PnX + 70 Then ChangeBet(-10) Else ChangeBet(10);
    End
    Else If (Y >= TY + 218) And (Y < TY + 248) Then Deal
    Else If (Y >= TY + 254) And (Y < TY + 284) Then NewGame;
  End;
End;

{ case voisine (fleches, croix) : refusee au bord du tapis }
Procedure SideStep(D : LongInt);
Begin
  If Phase = 1 Then Exit;
  If (BetOn + D < 0) Or (BetOn + D > 2) Then
  Begin
    Deny;
    Exit;
  End;
  ChooseSide(BetOn + D);
End;

{ A, Entree : distribuer ; pendant la donne, les cartes tout de suite ;
  ruine : nouvelle partie }
Procedure PadAct;
Begin
  If Phase = 1 Then FinishDeal
  Else If Money < 10 Then NewGame
  Else Deal;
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
    If (Vk = VK_SPACE) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Begin Deal; Exit; End;
    If Vk = VK_LEFT Then Begin SideStep(-1); Exit; End;
    If Vk = VK_RIGHT Then Begin SideStep(1); Exit; End;
    If Vk = VK_UP Then Begin ChangeBet(10); Exit; End;
    If Vk = VK_DOWN Then Begin ChangeBet(-10); Exit; End;
    If Vk = VK_PAGEUP Then Begin ChangeBet(100); Exit; End;
    If Vk = VK_PAGEDOWN Then Begin ChangeBet(-100); Exit; End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case Chr(Ch) Of
      '1' : ChooseSide(0);
      '2' : ChooseSide(1);
      '3' : ChooseSide(2);
      '+', '=' : ChangeBet(10);
      '-', '_' : ChangeBet(-10);
      ' ' : Deal;
      'n', 'N' : NewGame;
      'd', 'D' : Command(CM_DEMO);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  KeyChar := False;
End;

{ ==================================================================== }
{ Manette : lecture et commandes                                        }
{ ==================================================================== }

{ etat de la manette (boutons B, chapeau Hat, stick gauche LX, LY ; LY > 0
  vers le haut) -> case, mise et commandes ; appele a chaque tic par
  PadPoll (et par les essais /TEST avec des etats fabriques) }
Procedure PadDo(Dir : LongInt);
Begin
  If (Dir And 1) <> 0 Then SideStep(-1)
  Else If (Dir And 2) <> 0 Then SideStep(1)
  Else If (Dir And 4) <> 0 Then ChangeBet(10)
  Else If (Dir And 8) <> 0 Then ChangeBet(-10);
End;

Procedure PadApply(B, Hat, LX, LY : LongInt);
Var Nw, Dir, Nd : LongInt;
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
      PadRepD := Dir; PadRepT := PadRep1;
    End;
    Exit;
  End;
  { direction : tout de suite, puis repetition (la case : une seule fois) }
  If Dir = 0 Then PadRepD := 0
  Else If Dir <> PadRepD Then
  Begin
    PadRepD := Dir; PadRepT := PadRep1;
    PadDo(Dir);
  End
  Else If (Dir And 3) = 0 Then
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      PadDo(Dir);
    End;
  End;
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then Command(CM_NEW)
  Else If (Nw And GB_VIEW) <> 0 Then Command(CM_DEMO)
  Else If (Nw And GB_A) <> 0 Then PadAct
  Else If (Nw And GB_X) <> 0 Then Command(CM_FAST)
  Else If (Nw And GB_B) <> 0 Then SetBet(10)
  Else If (Nw And GB_LB) <> 0 Then ChangeBet(-100)
  Else If (Nw And GB_RB) <> 0 Then ChangeBet(100);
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

{ tic de la minuterie (50 ms) : sons, manette, donne, demonstration ;
  rien tant qu'une boite de message est ouverte }
Procedure Tick;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  If Modal <> 0 Then Exit;
  PadPoll;
  If Modal <> 0 Then Exit;
  DealTick;
  If Modal <> 0 Then Exit;
  If Demo <> 0 Then DemoTick;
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
  For K := 1 To N Do Tick;
End;

Procedure Key(Fl, Vk, Ch : LongInt);
Begin
  Dummy := Ord(KeyChar(Fl, (Vk Shl 16) Or Ch));
End;

{ cartes entendues (claquements et troisiemes cartes) }
Function CardSnds : LongInt;
Begin
  CardSnds := SndCount[SN_CARD] + SndCount[SN_THIRD];
End;

{ carte de valeur V (0 a 9) au baccarat, couleur S }
Function Cv(V, S : LongInt) : LongInt;
Begin
  If V = 0 Then Cv := S * 13 + 9 Else Cv := S * 13 + V - 1;
End;

{ le prochain coup sera : Joueur P1 P2 (P3), Banquier B1 B2 (B3) ; ordre
  du sabot : P1 B1 P2 B2, puis les troisiemes cartes }
Procedure Force(P1, B1, P2, B2, X1, X2 : LongInt);
Begin
  ShoePos := 0;
  Shoe[0] := Cv(P1, 0); Shoe[1] := Cv(B1, 1); Shoe[2] := Cv(P2, 2); Shoe[3] := Cv(B2, 3);
  Shoe[4] := Cv(X1, 1); Shoe[5] := Cv(X2, 2);
End;

{ un coup joue a la minuterie jusqu'au resultat ; rend le nombre de tics }
Function RunCoup : LongInt;
Var T : LongInt;
Begin
  T := 0;
  While (Phase = 1) And (T < 400) Do
  Begin
    Tick;
    Inc(T);
  End;
  RunCoup := T;
End;

{ un coup force mise sur la case Z ; verifie le gagnant, le gain, les sons }
Procedure Check(Nm : String; Z, Mise, P1, B1, P2, B2, X1, X2, NCards, WantW, WantGain, WantEnd : LongInt);
Var M0, C0, N0 : LongInt;
Begin
  Phase := 0; Fast := 0; BetOn := Z; Bet := Mise;
  Force(P1, B1, P2, B2, X1, X2);
  M0 := Money; C0 := CardSnds; N0 := SndCount[SN_NAT];
  Deal;
  Dummy := RunCoup;
  If NOrd <> NCards Then Bad(Nm + ' : ' + IStr(NOrd) + ' cartes au lieu de ' + IStr(NCards));
  If Winner <> WantW Then Bad(Nm + ' : gagnant ' + IStr(Winner));
  If Gain <> WantGain Then Bad(Nm + ' : gain ' + IStr(Gain) + ' au lieu de ' + IStr(WantGain));
  If Money <> M0 - Mise + WantGain Then Bad(Nm + ' : argent ' + IStr(Money));
  If CardSnds <> C0 + NCards Then Bad(Nm + ' : ' + IStr(CardSnds - C0) + ' sons de carte');
  If LastEnd <> WantEnd Then Bad(Nm + ' : son de fin ' + IStr(LastEnd));
  If ((NCards = 4) And ((Total(PC, 2) >= 8) Or (Total(BC, 2) >= 8))) <> (SndCount[SN_NAT] = N0 + 1) Then
    Bad(Nm + ' : clochette du naturel');
  ComLog('  ' + Nm + ' : Joueur ' + IStr(Total(PC, NP)) + ', Banquier ' + IStr(Total(BC, NB)) + ', ' + IStr(NOrd) +
         ' cartes, gain ' + IStr(Gain) + ' pour ' + IStr(Mise) + ' sur ' + IStr(Z + 1));
End;

Procedure RunTests;
Var K, T, E, E1, E2, S0, D0, C0, N, Sides0, Sides1, Sides2, MinB, MaxB, Gap, Last, Shown0, Mute, Hold, H0 : LongInt;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('BACCARAT /TEST : Baccarat (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1; Seed := 1234;
  MakeSounds;
  NewGame;

  { TEST1 : sons fabriques, aucun muet ; resultat (gagnant puis gain,
    mise rendue ou perte) }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes carte ' + IStr(SndPeak(SN_CARD)) + ', battues ' +
         IStr(SndPeak(SN_SHUF)) + ', jeton ' + IStr(SndPeak(SN_CHIP)) + ', 3e carte ' + IStr(SndPeak(SN_THIRD)) +
         ', naturel ' + IStr(SndPeak(SN_NAT)) + ', Joueur ' + IStr(SndPeak(SN_PWIN)) + ', Banquier ' +
         IStr(SndPeak(SN_BWIN)) + ', egalite ' + IStr(SndPeak(SN_TIE)) + ', gain ' + IStr(SndPeak(SN_GAIN)) +
         ', perte ' + IStr(SndPeak(SN_LOSE)) + ', rateau ' + IStr(SndPeak(SN_SWEEP)));
  LiveReset;
  Winner := 1; Staked := 200; Gain := 390; BetOn := 1;
  SettleSnd;
  E := MixEnergy(0, 200); E1 := MixEnergy(650, 900); E2 := MixEnergy(1200, 1400);
  ComLog('  Banquier gagnant, gain de 190 $ : ' + IStr(LastChips) + ' jetons, ' + IStr(LiveLen * 1000 Div SndRate) +
         ' ms ; energie cloche ' + IStr(E) + ', arpege et jetons ' + IStr(E1) + ', accord ' + IStr(E2));
  If (LastSide <> SN_BWIN) Or (LastEnd <> SN_GAIN) Or (LastChips <> 9) Then Bad('sons du gain');
  If (E < 4) Or (E1 < 4) Or (E2 < 2) Then Bad('gain muet par endroits');
  LiveReset;
  Winner := 0; Staked := 50; Gain := 0; BetOn := 2;
  SettleSnd;
  E := MixEnergy(0, 200); E1 := MixEnergy(560, 900); E2 := MixEnergy(1000, 1400);
  ComLog('  Joueur gagnant, mise perdue : ' + IStr(LiveLen * 1000 Div SndRate) + ' ms ; energie notes ' + IStr(E) +
         ', rateau ' + IStr(E1) + ', notes qui descendent ' + IStr(E2));
  If (LastSide <> SN_PWIN) Or (LastEnd <> SN_LOSE) Then Bad('sons de la perte');
  If (E < 4) Or (E1 < 3) Or (E2 < 3) Then Bad('perte muette par endroits');
  LiveReset;
  Winner := 2; Staked := 50; Gain := 50; BetOn := 0;
  SettleSnd;
  If (LastSide <> SN_TIE) Or (LastChips <> 1) Then Bad('sons de la mise rendue');
  Verdict('sons (' + IStr(NSnd) + ' sons, gagnant puis gain, perte ou mise rendue)');

  { TEST2 : clavier, donne a la minuterie, regles et paiements }
  PadOk := 0; NewGame; Bet := 50; BetOn := 0;
  Key(KC_CHAR, 0, Ord('2'));
  If BetOn <> 1 Then Bad('touche 2');
  Key(KC_VIRTUALKEY, VK_RIGHT, 0);
  If BetOn <> 2 Then Bad('fleche droite');
  D0 := DenyN;
  Key(KC_VIRTUALKEY, VK_RIGHT, 0);
  If (BetOn <> 2) Or (DenyN <> D0 + 1) Then Bad('fleche droite au bord non refusee');
  Key(KC_VIRTUALKEY, VK_LEFT, 0);
  If BetOn <> 1 Then Bad('fleche gauche');
  Key(KC_VIRTUALKEY, VK_UP, 0);
  If Bet <> 60 Then Bad('fleche haut : ' + IStr(Bet));
  Key(KC_VIRTUALKEY, VK_DOWN, 0);
  If Bet <> 50 Then Bad('fleche bas : ' + IStr(Bet));
  S0 := SndCount[SN_CHIP] + SndCount[SN_CHIP2];
  Key(KC_VIRTUALKEY, VK_PAGEUP, 0);
  If Bet <> 150 Then Bad('Page haut : ' + IStr(Bet));
  Key(KC_VIRTUALKEY, VK_PAGEDOWN, 0);
  If Bet <> 50 Then Bad('Page bas : ' + IStr(Bet));
  If SndCount[SN_CHIP] + SndCount[SN_CHIP2] <> S0 + 2 Then Bad('jetons de la mise');
  Key(KC_CHAR, 0, Ord('+'));
  Key(KC_CHAR, 0, Ord('-'));
  If Bet <> 50 Then Bad('+ et -');
  { donne : jetons et cartes battues, puis une carte toutes les 9 tics,
    14 avant une troisieme carte, le resultat 8 tics apres }
  Force(2, 1, 3, 2, 8, 5);
  S0 := SndCount[SN_CHIP]; C0 := SndCount[SN_SHUF];
  Shuffled := 1;
  Key(KC_VIRTUALKEY, VK_ENTER, 0);
  If (Phase <> 1) Or (Money <> 950) Then Bad('Entree : pas de donne');
  If SndCount[SN_CHIP] < S0 + 1 Then Bad('jetons mises muets');
  ComLog('  donne : ' + IStr(NOrd) + ' cartes, attente ' + IStr(DealT) + ' tics avant la premiere (sabot neuf)');
  T := 0; Last := 0; Gap := 0;
  While (Phase = 1) And (T < 300) Do
  Begin
    Shown0 := Shown;
    Tick; Inc(T);
    If Shown <> Shown0 Then
    Begin
      If Shown = 5 Then Gap := T - Last;
      Last := T;
    End;
  End;
  If Gap <> DealThird Then Bad('attente de la troisieme carte : ' + IStr(Gap) + ' tics');
  If T - Last <> DealEnd Then Bad('resultat : ' + IStr(T - Last) + ' tics apres la derniere carte');
  If (Winner <> 2) Or (Gain <> 50) Or (Money <> 1000) Then Bad('egalite 3 a 3 : mise Banquier rendue');
  ComLog('  egalite 3 a 3 (le Banquier a 3 ne tire pas sur un 8) : ' + IStr(T) + ' tics, ' + Msg);
  { coups forces : naturel, troisieme carte, commission, egalite gagnee,
    perte, tableau du Banquier }
  Check('naturel 8 du Joueur', 0, 100, 4, 3, 4, 2, 0, 0, 4, 0, 200, SN_GAIN);
  Check('Banquier 6 contre 1 (commission)', 1, 100, 1, 2, 0, 4, 0, 0, 5, 1, 195, SN_GAIN);
  Check('egalite 7 a 7 gagnee', 2, 50, 7, 3, 0, 4, 0, 0, 4, 2, 450, SN_GAIN);
  Check('Joueur perd 5 contre 9', 0, 40, 2, 4, 3, 5, 0, 0, 4, 1, 0, SN_LOSE);
  Check('Banquier 5 tire sur un 4', 1, 60, 1, 2, 2, 3, 4, 3, 6, 1, 117, SN_GAIN);
  Check('Joueur et Banquier tirent', 1, 30, 1, 1, 0, 0, 5, 9, 6, 0, 0, SN_LOSE);
  D0 := DenyN; Bet := Money + 100;
  Key(KC_CHAR, 0, Ord(' '));
  If (DenyN <> D0 + 1) Or (Phase = 1) Then Bad('mise trop forte acceptee');
  Bet := 50;
  { donne rapide : tout d'un coup }
  Fast := 1; Phase := 0; BetOn := 0;
  Force(1, 2, 0, 0, 5, 9);
  C0 := CardSnds;
  Deal;
  If (Phase <> 2) Or (CardSnds <> C0 + 6) Then Bad('donne rapide (' + IStr(CardSnds - C0) + ' sons de carte)');
  Fast := 0;
  Key(KC_CHAR, 0, Ord('n'));
  If (Money <> 1000) Or (Hands <> 0) Or (Phase <> 0) Then Bad('touche N');
  Verdict('clavier (1-3, fleches, Page haut et bas, + -, Espace, N ; donne 9/14/8 tics ; 7 coups forces)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadRepD := 0; PadDir := 0;
  NewGame; Bet := 50; BetOn := 0;
  Pad(GB_RIGHT, -1, 0, 0);
  If BetOn <> 1 Then Bad('croix droite : ' + IStr(BetOn));
  For K := 1 To PadRep1 + 2 Do Pad(GB_RIGHT, -1, 0, 0);
  If BetOn <> 1 Then Bad('la case ne doit pas se repeter : ' + IStr(BetOn));
  Pad(0, -1, 0, 0);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If BetOn <> 2 Then Bad('chapeau droite : ' + IStr(BetOn));
  Pad(0, -1, -30000, 0); Pad(0, -1, 0, 0);
  If BetOn <> 1 Then Bad('stick gauche : ' + IStr(BetOn));
  Pad(GB_UP, -1, 0, 0);
  If Bet <> 60 Then Bad('croix haut : ' + IStr(Bet));
  For K := 1 To PadRep1 - 1 Do Pad(GB_UP, -1, 0, 0);
  If Bet <> 60 Then Bad('repetition trop tot : ' + IStr(Bet));
  Pad(GB_UP, -1, 0, 0);
  If Bet <> 70 Then Bad('premiere repetition (300 ms) : ' + IStr(Bet));
  For K := 1 To PadRep2 Do Pad(GB_UP, -1, 0, 0);
  If Bet <> 80 Then Bad('repetition (150 ms) : ' + IStr(Bet));
  Pad(0, -1, 0, 0);
  Pad(0, -1, 0, -30000); Pad(0, -1, 0, 0);
  If Bet <> 70 Then Bad('stick bas : ' + IStr(Bet));
  Pad(0, -1, 5000, -5000); Pad(0, -1, 0, 0);
  If (Bet <> 70) Or (BetOn <> 1) Then Bad('zone morte du stick');
  Press(GB_RB);
  If Bet <> 170 Then Bad('RB : ' + IStr(Bet));
  Press(GB_LB);
  If Bet <> 70 Then Bad('LB : ' + IStr(Bet));
  Press(GB_B);
  If Bet <> 10 Then Bad('B : ' + IStr(Bet));
  Press(GB_X);
  If Fast <> 1 Then Bad('X : donne rapide');
  Press(GB_X);
  If Fast <> 0 Then Bad('X : donne normale');
  Press(GB_A);
  If Phase <> 1 Then Bad('A : pas de donne');
  Ticks(DealLead + DealStep);
  If Shown <> 2 Then Bad('deux cartes attendues : ' + IStr(Shown));
  C0 := CardSnds;
  Press(GB_A);
  If (Phase <> 2) Or (Shown <> NOrd) Or (CardSnds <> C0 + NOrd - 2) Then Bad('A pendant la donne : le reste');
  Press(GB_A);
  If Phase <> 1 Then Bad('A apres le coup : coup suivant');
  Dummy := RunCoup;
  { ruine a la manette : pas de boite, A recommence }
  Money := 10; Bet := 10; BetOn := 0; Phase := 0;
  Force(1, 9, 0, 0, 0, 0);
  Press(GB_A); Dummy := RunCoup;
  If (Money <> 0) Or (Phase <> 2) Then Bad('ruine : argent ' + IStr(Money));
  Press(GB_A);
  If (Money <> StartMoney) Or (Phase <> 0) Then Bad('A apres la ruine : nouvelle partie');
  Press(GB_A); Ticks(3);
  Press(GB_MENU);
  If (Phase <> 0) Or (Money <> StartMoney) Then Bad('Start : nouvelle partie');
  Press(GB_VIEW);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  Press(GB_A);
  If (Demo <> 0) Or (Phase <> 0) Then Bad('A n''a pas arrete la demonstration (ou a distribue)');
  If (Bet <> 10) Or (BetOn <> 0) Then Bad('mise et case d''avant la demonstration');
  Press(GB_VIEW);
  Pad(0, 4, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, LB, RB, Start, Affichage, ruine)');

  { TEST4 : demonstration (minuterie simulee, 40 coups) }
  PadOk := 0; PadUse := 0; PadConn := 0;
  Bet := 30; BetOn := 2; Fast := 1;
  StartDemo;
  If (Fast <> 0) Or (Demo <> 1) Then Bad('donne rapide pendant la demonstration');
  T := 0; N := 0; Sides0 := 0; Sides1 := 0; Sides2 := 0; MinB := 100000; MaxB := 0; Gap := 100000; Last := -1;
  Mute := 0; Hold := 100000; H0 := -1;
  While (N < 40) And (T < 40000) Do
  Begin
    K := Phase; Shown0 := Shown; C0 := CardSnds; E := Money;
    Tick; Inc(T);
    If (K <> 1) And (Phase = 1) Then
    Begin
      { une donne : mise, case, ecart avec la precedente }
      Inc(N);
      If Staked < MinB Then MinB := Staked;
      If Staked > MaxB Then MaxB := Staked;
      If (Staked > E) Or (Staked < 10) Or (Staked > 200) Then Bad('mise de ' + IStr(Staked) + ' pour ' + IStr(E));
      Case BetOn Of
        0 : Inc(Sides0);
        1 : Inc(Sides1);
      Else
        Inc(Sides2);
      End;
      If Last >= 0 Then If T - Last < Gap Then Gap := T - Last;
      Last := T;
      If H0 >= 0 Then If T - H0 < Hold Then Hold := T - H0;
    End;
    If (K = 1) And (Phase = 2) Then H0 := T;
    If (Shown > Shown0) And (Phase = 1) And (CardSnds = C0) Then Inc(Mute);
  End;
  ComLog('  ' + IStr(N) + ' coups en ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) + ' s) : ' + IStr(Sides0) +
         ' Joueur, ' + IStr(Sides1) + ' Banquier, ' + IStr(Sides2) + ' Egalite ; mises de ' + IStr(MinB) + ' a ' +
         IStr(MaxB) + ' $ ; ' + IStr(Money) + ' $ ; plus court ecart ' + IStr(Gap) + ' tics, resultat affiche ' +
         IStr(Hold) + ' tics au moins');
  If N < 40 Then Bad('seulement ' + IStr(N) + ' coups');
  If Sides2 * 4 > N Then Bad('trop d''Egalites');
  If (Sides0 = 0) Or (Sides1 = 0) Then Bad('toujours la meme case');
  If Mute <> 0 Then Bad(IStr(Mute) + ' cartes sans son');
  If Hold < DemoHand Then Bad('resultat affiche ' + IStr(Hold) + ' tics');
  If Gap < 60 Then Bad('coups trop rapproches : ' + IStr(Gap) + ' tics');
  { ruine pendant la demonstration : nouvelle partie }
  While (Phase <> 2) And (T < 50000) Do Begin Tick; Inc(T); End;
  DemoStep := 0; DemoT := 2; Money := 5;
  Ticks(3);
  If (Money <> StartMoney) Or (Demo <> 1) Then Bad('ruine en demonstration : ' + IStr(Money));
  Key(KC_CHAR, 0, Ord('x'));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  If (Bet <> 30) Or (BetOn <> 2) Or (Fast <> 1) Then Bad('reglages du joueur non remis');
  StartDemo; Ticks(30);
  Click(100, 100);
  If (Demo <> 0) Or (Phase <> 0) Then Bad('un clic n''a pas arrete la demonstration');
  StartDemo;
  Command(CM_PLAYER);
  If (Demo <> 0) Or (BetOn <> 0) Then Bad('le menu Partie n''a pas arrete la demonstration (ou n''a pas suivi)');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND); Command(CM_DEMO);
  If Demo <> 0 Then Bad('Partie -> Demonstration (decocher)');
  Key(KC_CHAR, 0, Ord('d'));
  If Demo <> 1 Then Bad('touche D');
  Command(CM_DEMO);
  Fast := 0;
  Verdict('demonstration (40 coups, mises raisonnables, rythme, ruine, arret)');

  { TEST5 : reglages (BACCARAT.INI) }
  IniLine('Mise=120'); IniLine('Case=3'); IniLine('Rapide=1'); IniLine('Son=0'); IniLine('NumManette=2');
  IniLine('Manette=0'); IniLine('Vibrations=0');
  If (Bet <> 120) Or (BetOn <> 2) Or (Fast <> 1) Or (SoundOn <> 0) Or (PadIdx <> 1) Or (PadUse <> 0) Or (PadVib <> 0) Then
    Bad('lecture des reglages');
  IniLine('Mise=5'); IniLine('Mise=99999'); IniLine('Case=7'); IniLine('Son=x'); IniLine('mise=75');
  If (Bet <> 70) Or (BetOn <> 2) Or (SoundOn <> 0) Then Bad('reglage invalide accepte (mise ' + IStr(Bet) + ')');
  Verdict('reglages (BACCARAT.INI)');

  ComLog('BACCARAT /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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
  Fast := 0; BetOn := 0; Bet := 50; Money := StartMoney; Phase := 0;
  Client := 0; Frame := 0; Modal := 0; Demo := 0; DemoT := 0; DemoStep := 0; DemoCoups := 0; DealT := 0;
  SaveBet := 50; SaveOn := 0; SaveFast := 0; Shuffled := 0; SetAt := 0;
  TestMode := 0; SoundOn := 1; MdmFn := 0; DenyN := 0; LastSide := -1; LastEnd := -1; LastChips := 0;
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
  If Demo <> 0 Then
  Begin
    { /AUTO : comme Partie -> Demonstration (reglages du joueur gardes) }
    SaveBet := Bet; SaveOn := BetOn; SaveFast := Fast; Fast := 0; DemoT := DemoThink;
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
  Dummy := WinRegisterClass(Hab, Z('BACCARAT'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('BACCARAT'), Z2('Baccarat'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_DEAL, '~Distribuer' + Chr(9) + 'Espace');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, MIA_CHECKED, CM_PLAYER, 'Miser sur le ~Joueur' + Chr(9) + '1');
  MItem(MIS_TEXT, 0, CM_BANKER, 'Miser sur le ~Banquier' + Chr(9) + '2');
  MItem(MIS_TEXT, 0, CM_TIE, 'Miser sur l''' + Chr(144) + '~galit' + Chr(130) + Chr(9) + '3');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_MORE, '~Augmenter la mise' + Chr(9) + '+');
  MItem(MIS_TEXT, 0, CM_LESS, 'D~iminuer la mise' + Chr(9) + '-');
  MItem(MIS_TEXT, 0, CM_FAST, 'Donne ~rapide');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'mons~tration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 15);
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
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Baccarat');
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
