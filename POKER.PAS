{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: POKER - poker a cinq cartes (draw) contre l'ordinateur pour
                le Presentation Manager d'OS/2-0 (dossier Jeux du bureau).
}

Program POKER;

{$R-,S-,I-}

{ Compilation : OS2PC POKER.PAS   (produit POKER.EXE)

  Portage vers OS/2-0 du prototype POKER.PAS du depot 7iles (Turbo Pascal
  et BGI) : fenetre de Presentation Manager avec menus, souris, tapis,
  cartes dessinees (comme le Solitaire - Klondike), panneau de l'argent,
  barre d'etat et apparence d'OS/2.

  Une donne : chacun mise (la mise choisie dans le menu, 50 $ comme le
  prototype) et recoit cinq cartes ; vous choisissez les cartes a echanger
  (clic ou touches 1 a 5) puis Echanger ; l'ordinateur echange les siennes.
  Ensuite : Abattre (montrer les mains), Relancer (doubler la mise :
  l'ordinateur suit ou se couche) ou Se coucher (vous perdez la mise).
  La meilleure main gagne le pot ; a combinaison egale, les hauteurs des
  cartes departagent (le prototype ne comparait que les combinaisons).
  Combinaisons : carte haute, paire, double paire, brelan, quinte (l'as
  compte aussi pour 1), couleur, full, carre, quinte flush, quinte flush
  royale. Vous commencez avec 1000 $.

  Clavier : Espace ou Entree (Distribuer, Echanger, Abattre, donne
  suivante), 1 a 5 (choisir les cartes a echanger), R (relancer), C (se
  coucher), F2 (nouvelle partie), F1 (regles) ; fleches gauche et droite
  (curseur de carte, cadre jaune), haut (la carte visee sera echangee),
  bas (la garder), D (demonstration).
  Parametres : /SEED:n (donnes reproductibles, pour les essais) ; /AUTO
  (demarre en mode Demonstration) ; /NOSOUND (sans les sons) ; /TEST
  (essais sans fenetre, resultat sur le port serie COM1).

  Sons (demande 192). MDM.DLL (composant Multimedia) est chargee a
  l'execution par DosLoadModule (point d'entree MDMPLAY), comme dans
  Othello : sans elle, ou sans carte son (MDMPLAY rend 5053, et le jeu
  cesse alors de l'appeler), le jeu reste muet et rien n'attend. Les sons
  sont fabriques en memoire au demarrage (8 bits, 11025 Hz, aucun
  fichier) : notes en onde triangulaire et bruit (percussif, filtre ou en
  souffle), additionnes dans un accumulateur puis ramenes sur 8 bits
  (AccTone, AccBake). Melange : SndAt place un son, a un moment donne
  (maintenant ou plus tard) et a un volume donne, dans une ligne de temps
  (Live) ; SndFlush la joue a partir de maintenant, avec la fin des sons
  deja partis (MDM ne joue qu'un son a la fois : rien n'est coupe net).
  Les deux tampons de sortie servent a tour de role (MDM lit le son la ou
  il est). Sons : cartes battues (une rafale de petits claquements),
  jetons mises (un "clic" de ceramique par jeton : 1 a 4 selon la mise,
  davantage pour une relance), carte distribuee (claquement filtre, au
  rythme de l'animation de la donne : une carte toutes les 0,1 s),
  carte levee ou rabaissee (deux petits clics, l'un montant, l'autre
  descendant), cartes echangees (un souffle et un claquement par carte,
  les votres puis celles de l'ordinateur), se coucher (cartes poussees et
  note sourde), coup refuse (deux notes douces), main gagnante (arpege
  montant, puis les jetons du pot), main perdante (arpege descendant),
  egalite (trois notes) et grosse main gagnante (full ou mieux : une
  fanfare plus longue). Partie -> Sons coupe ou remet les sons (sans
  sons, un coup refuse fait le bip de WinAlarm, comme avant).

  Manette de jeu (demande 192, menu Manette), comme Othello : GAMEPAD.DLL
  est chargee au demarrage par DosLoadModule et ses fonctions cherchees
  par nom (GpOpen, GpPoll, GpInfo, GpRumble...) ; sans elle, le menu
  Manette est grise (sauf "Etat de la manette..."). GpPoll est appele a
  chaque tic de la minuterie (50 ms) ; PadApply traduit l'etat lu. Croix,
  chapeau ou stick gauche : gauche et droite deplacent le curseur de
  carte (repetition apres 300 ms, puis toutes les 150 ms), haut marque la
  carte visee pour l'echange, bas la garde. A : choisir ou non la carte
  visee (pendant l'echange), sinon l'action principale (Distribuer,
  Abattre, Donne suivante) ; X : action principale (Echanger) ; Y :
  Relancer ; B : Se coucher (pendant l'echange : tout garder) ; LB et RB :
  mise plus petite ou plus grande ; Start (Menu) : nouvelle partie ;
  Affichage (View) : demonstration. Avec la manette, "plus assez
  d'argent" ne passe pas par une boite de message : A ou Start commence
  une nouvelle partie. Courte vibration pour un coup refuse ou une main
  perdue, plus forte pour une grosse main (option Vibrations).

  Demonstration (demande 192, Partie -> Demonstration, ou D) :
  l'ordinateur joue votre place, a un rythme lisible, par la minuterie
  (PM n'est jamais bloque) : il distribue, choisit les cartes a echanger
  comme le fait l'ordinateur adverse (CpuChoose : garder paires, brelans,
  tirages a la couleur et a la quinte ouverte, sinon sa figure), en
  promenant le curseur de carte sur chacune (0,3 a 0,4 s par geste), puis
  decide d'apres sa main : relancer avec une double paire ou mieux, ou
  une paire de valets ou mieux ; se coucher avec une simple hauteur
  inferieure au roi ; sinon abattre. Le resultat reste affiche 2,5 s,
  puis vient la donne suivante ; sans argent, une nouvelle partie
  commence. Le titre devient "Poker - Demonstration" et la barre d'etat
  le rappelle. Un clic, une touche, un bouton (ou la croix) de la
  manette, ou une commande du menu Partie l'arrete : une nouvelle partie
  commence pour le joueur.

  Reglages : POKER.INI, a cote de POKER.EXE (mise, sons, manette,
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
  VK_NEWLINE = $08; VK_SPACE = $10; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  CM_NEW = 101; CM_ACT = 102; CM_RAISE = 103; CM_FOLD = 104; CM_QUIT = 105;
  CM_BET10 = 111; CM_BET25 = 112; CM_BET50 = 113; CM_BET100 = 114;
  CM_RULES = 301; CM_HANDS = 302; CM_ABOUT = 303; CM_KEYS = 304;
  CM_DEMO = 106; CM_SOUND = 107;
  { menu Manette }
  CM_PADUSE = 401; CM_PADVIB = 402; CM_PAD1 = 421; CM_PAD2 = 422; CM_PAD3 = 423; CM_PAD4 = 424; CM_PADINFO = 431;
  { manette (GAMEPAD.DLL) : boutons de TGpState, stick (seuil d'une direction) }
  GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
  GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
  PadStick = 16000;
  PadRep1 = 6; PadRep2 = 3;      { repetition du curseur : 300 ms, puis 150 ms (tics de 50 ms) }
  { minuterie : 50 ms ; donne animee : 0,3 s (jetons, cartes battues), puis une carte toutes les 0,1 s }
  TickMs = 50; AnimLead = 6; AnimStep = 2; AnimEnd = 26;
  { demonstration (tics) : geste sur une carte, decision, resultat affiche }
  DemoMove = 6; DemoTog = 8; DemoThink = 20; DemoHand = 50;
  { sons (8 bits, 11025 Hz, MDM) }
  SndRate = 11025; MCIERR_NO_CARD = 5053;
  SN_CARD = 0; SN_SELU = 1; SN_SELD = 2; SN_SWISH = 3; SN_CHIP = 4; SN_CHIP2 = 5; SN_SHUF = 6; SN_FOLD = 7;
  SN_DENY = 8; SN_WIN = 9; SN_LOSE = 10; SN_TIE = 11; SN_BIG = 12; NSnd = 13;
  AccMax = 22000; LiveMax = 44100;
  { combinaisons }
  HIGH_CARD = 0; ONE_PAIR = 1; TWO_PAIR = 2; THREE_KIND = 3; STRAIGHT = 4; C_FLUSH = 5; FULL_HOUSE = 6;
  FOUR_KIND = 7; STRAIGHT_FLUSH = 8; ROYAL_FLUSH = 9;
  { disposition (zone client, Y vers le bas) }
  CardW = 70; CardH = 96;
  TX = 8; TY = 8; TW = 440; THt = 382;   { tapis }
  HX = 26; HStep = 84;                    { premiere carte, pas }
  CpuY = 36; PlyY = 258;                  { haut des cartes }
  PnX = 460; PW = 140;
  CWant = 608; CHWant = 420;
  StartMoney = 1000;

Type
  THand = Array[0..4] Of LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Deck : Array[0..51] Of LongInt;
  NDeck : LongInt;
  PH, CHd : THand;                       { mains : vous, l'ordinateur }
  PSel : THand;                          { cartes a echanger }
  Phase, Money, Bet, HandBet, Pot, Seed, CpuSwap, Result, Hands, Won, Folded, Raised : LongInt;
  { demande 192 : curseur de carte, animation de la donne, demonstration, essais }
  SelC, CurShow, AnimT, Demo, DemoT, DemoPlanned, Modal, TestMode, DenyN, LastEnd : LongInt;
  DemoPlan : THand;
  NRaise, NFold, NShow, NDeal : LongInt;  { compteurs (essais) }
  PName, CName, Msg, LMsg : String;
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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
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
{ Sons : fabriques en memoire (8 bits, 11025 Hz), melanges, joues par   }
{ MDM.DLL                                                               }
{ ==================================================================== }

Var
  SndBuf : Array[0..89999] Of Byte;     { les sons de base, a la suite }
  SndOfs, SndLen : Array[0..NSnd - 1] Of LongInt;
  NSndBuf, SoundOn, MdmFn, NoiseR, LpPrev : LongInt;
  Acc : Array[0..AccMax - 1] Of LongInt; { accumulateur d'un son en fabrication }
  AccLen : LongInt;
  { ligne de temps du melange : l'indice 0 est le dernier depart de MDM
    (LiveTicks tics plus tot) ; LiveEnd : fin des sons places }
  Live : Array[0..LiveMax - 1] Of LongInt;
  LiveOut : Array[0..2 * LiveMax - 1] Of Byte;  { deux tampons joues a tour de role }
  LiveEnd, LiveTicks, LivePend, LiveMin, LiveCur, LiveLen, LivePeak, LivePlays : LongInt;
  SndCount : Array[0..NSnd - 1] Of LongInt;    { sons places (essais) }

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
  AccLen := SndRate * Ms Div 1000;
  If AccLen > AccMax Then AccLen := AccMax;
  For K := 0 To AccLen - 1 Do Acc[K] := 0;
End;

{ ajoute une note (ou un bruit) a l'accumulateur, a AtMs, pendant Ms ;
  frequence de F1 a F2 ; Kind : 0 note percussive (decroissance rapide),
  1 note tenue (attaque, puis extinction sur le dernier tiers), 2 bruit
  percussif, 3 souffle (bruit filtre qui monte puis descend), 4 bruit
  filtre percussif (claquement d'une carte) }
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
      { souffle : enveloppe en cloche }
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
        { filtre passe-bas (moyenne glissante) : bruit plus doux }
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
Procedure ChipTone(At, F : LongInt);
Begin
  AccTone(At, 5, 0, 0, 30, 2);
  AccTone(At, 26, F, F - 150, 60, 0);
  AccTone(At, 18, F * 7 Div 5, F * 7 Div 5, 35, 0);
  AccTone(At, 45, F * 2 Div 3, F * 2 Div 3 - 60, 30, 0);
End;

Procedure MakeSounds;
Var K, T : LongInt;
Begin
  NSndBuf := 0; NoiseR := 9137; LpPrev := 0;
  { carte distribuee : claquement filtre et petite attaque }
  AccClear(55);
  AccTone(0, 48, 0, 0, 90, 4);
  AccTone(0, 12, 1800, 900, 25, 0);
  AccBake(SN_CARD);
  { carte levee (pour l'echange) : clic qui monte ; rabaissee : qui descend }
  AccClear(40);
  AccTone(0, 5, 0, 0, 25, 2);
  AccTone(0, 34, 1400, 1750, 60, 0);
  AccBake(SN_SELU);
  AccClear(40);
  AccTone(0, 5, 0, 0, 25, 2);
  AccTone(0, 34, 1150, 900, 60, 0);
  AccBake(SN_SELD);
  { carte echangee : souffle }
  AccClear(170);
  AccTone(0, 165, 0, 0, 110, 3);
  AccBake(SN_SWISH);
  { jetons : deux timbres voisins }
  AccClear(60);
  ChipTone(0, 3100);
  AccBake(SN_CHIP);
  AccClear(60);
  ChipTone(0, 2750);
  AccBake(SN_CHIP2);
  { cartes battues : rafale de petits claquements qui se resserrent }
  AccClear(340);
  T := 0;
  For K := 0 To 15 Do
  Begin
    AccTone(T, 10, 0, 0, 70, 4);
    T := T + 28 - K;
  End;
  AccBake(SN_SHUF);
  { se coucher : cartes poussees (souffle) et note sourde }
  AccClear(170);
  AccTone(0, 120, 0, 0, 80, 3);
  AccTone(20, 140, 170, 110, 75, 0);
  AccBake(SN_FOLD);
  { coup refuse : deux notes douces et graves }
  AccClear(270);
  AccTone(0, 115, 233, 233, 55, 1);
  AccTone(125, 140, 196, 196, 55, 1);
  AccBake(SN_DENY);
  { main gagnante : arpege montant (do mi sol do) et accord }
  AccClear(1050);
  AccTone(0, 120, 523, 523, 70, 1);
  AccTone(120, 120, 659, 659, 70, 1);
  AccTone(240, 120, 784, 784, 70, 1);
  AccTone(360, 650, 1047, 1047, 60, 1);
  AccTone(360, 650, 659, 659, 30, 1);
  AccTone(360, 650, 784, 784, 30, 1);
  AccBake(SN_WIN);
  { main perdante : arpege descendant, plus lent }
  AccClear(1250);
  AccTone(0, 210, 440, 440, 65, 1);
  AccTone(220, 210, 349, 349, 65, 1);
  AccTone(440, 210, 294, 294, 65, 1);
  AccTone(660, 560, 220, 220, 70, 1);
  AccBake(SN_LOSE);
  { egalite : do re do, avec un sol en dessous }
  AccClear(850);
  AccTone(0, 170, 523, 523, 65, 1);
  AccTone(175, 170, 587, 587, 65, 1);
  AccTone(350, 480, 523, 523, 65, 1);
  AccTone(350, 480, 392, 392, 40, 1);
  AccBake(SN_TIE);
  { grosse main (full ou mieux) : fanfare (sol do mi sol, puis do mi sol
    do tenus et un trille sur le do aigu) }
  AccClear(1900);
  AccTone(0, 95, 392, 392, 70, 1);
  AccTone(100, 95, 523, 523, 70, 1);
  AccTone(200, 95, 659, 659, 70, 1);
  AccTone(300, 190, 784, 784, 70, 1);
  AccTone(500, 95, 659, 659, 60, 1);
  AccTone(600, 1250, 1047, 1047, 38, 1);
  AccTone(600, 1250, 784, 784, 24, 1);
  AccTone(600, 1250, 523, 523, 24, 1);
  AccTone(600, 1250, 262, 262, 30, 1);
  For K := 0 To 5 Do AccTone(650 + K * 90, 45, 1175, 1175, 18, 0);
  AccBake(SN_BIG);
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

{ N jetons a la suite, a partir de AtMs }
Procedure ChipsAt(N, AtMs, Vol : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do SndAt(SN_CHIP + (K And 1), AtMs + K * 70, Vol);
End;

{ nombre de jetons d'une mise : 1 (10 $) a 4 (100 $) }
Function ChipN(B : LongInt) : LongInt;
Begin
  ChipN := 1 + Ord(B >= 25) + Ord(B >= 50) + Ord(B >= 100);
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
  If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or (Demo <> 0) Then Exit;
  Dummy := GpCall(FnRumble, PadIdx, L, R);
  RumbleT := T;
End;

Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  PadQuiet;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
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
Function CVal(C : LongInt) : LongInt;
Begin
  If Rank(C) = 0 Then CVal := 14 Else CVal := Rank(C) + 1;
End;

Var
  GV, GN : Array[0..4] Of LongInt;      { groupes de la derniere main analysee }
  NGroups, HType, HHigh : LongInt;

{ analyse : combinaison (HType), groupes (valeur, nombre) tries par nombre
  puis par valeur ; HHigh = carte haute d'une quinte }
Procedure Analyse(Var H : THand);
Var Cnt : Array[2..14] Of LongInt; I, J, V, N, T : LongInt; Fl, St : Boolean;
Begin
  For V := 2 To 14 Do Cnt[V] := 0;
  For I := 0 To 4 Do Inc(Cnt[CVal(H[I])]);
  NGroups := 0;
  For N := 4 DownTo 1 Do
    For V := 14 DownTo 2 Do
      If Cnt[V] = N Then
      Begin
        GV[NGroups] := V; GN[NGroups] := N;
        Inc(NGroups);
      End;
  Fl := True;
  For I := 1 To 4 Do If Suit(H[I]) <> Suit(H[0]) Then Fl := False;
  St := False; HHigh := 0;
  If NGroups = 5 Then
  Begin
    If GV[0] - GV[4] = 4 Then
    Begin
      St := True; HHigh := GV[0];
    End
    Else If (GV[0] = 14) And (GV[1] = 5) Then
    Begin
      { quinte blanche : A 2 3 4 5 (l'as compte pour 1) }
      St := True; HHigh := 5;
      For J := 0 To 3 Do GV[J] := GV[J + 1];
      GV[4] := 1;
    End;
  End;
  If St And Fl Then
  Begin
    If HHigh = 14 Then T := ROYAL_FLUSH Else T := STRAIGHT_FLUSH;
  End
  Else If GN[0] = 4 Then T := FOUR_KIND
  Else If (GN[0] = 3) And (GN[1] = 2) Then T := FULL_HOUSE
  Else If Fl Then T := C_FLUSH
  Else If St Then T := STRAIGHT
  Else If GN[0] = 3 Then T := THREE_KIND
  Else If (GN[0] = 2) And (GN[1] = 2) Then T := TWO_PAIR
  Else If GN[0] = 2 Then T := ONE_PAIR
  Else T := HIGH_CARD;
  HType := T;
End;

{ force de la main : combinaison puis hauteurs (pour departager) }
Function HandScore(Var H : THand) : LongInt;
Var S, I : LongInt;
Begin
  Analyse(H);
  S := HType;
  For I := 0 To 4 Do
    If I < NGroups Then S := S * 15 + GV[I] Else S := S * 15;
  HandScore := S;
End;

Function ValName(V : LongInt; Plural : Boolean) : String;
Begin
  Case V Of
    1, 14 : ValName := 'as';
    13 : If Plural Then ValName := 'rois' Else ValName := 'roi';
    12 : If Plural Then ValName := 'dames' Else ValName := 'dame';
    11 : If Plural Then ValName := 'valets' Else ValName := 'valet';
  Else
    ValName := IStr(V);
  End;
End;

{ << de rois >>, << d'as >> }
Function DeVal(V : LongInt) : String;
Begin
  If (V = 14) Or (V = 1) Then DeVal := 'd''as' Else DeVal := 'de ' + ValName(V, True);
End;

Function AuVal(V : LongInt) : String;
Begin
  If V = 14 Then AuVal := Chr(133) + ' l''as'
  Else If V >= 11 Then
  Begin
    If V = 12 Then AuVal := Chr(133) + ' la dame' Else AuVal := 'au ' + ValName(V, False);
  End
  Else AuVal := 'au ' + IStr(V);
End;

Function HandName(Var H : THand) : String;
Begin
  Analyse(H);
  Case HType Of
    HIGH_CARD : HandName := 'Hauteur ' + ValName(GV[0], False);
    ONE_PAIR : HandName := 'Paire ' + DeVal(GV[0]);
    TWO_PAIR : HandName := 'Double paire (' + ValName(GV[0], True) + ' et ' + ValName(GV[1], True) + ')';
    THREE_KIND : HandName := 'Brelan ' + DeVal(GV[0]);
    STRAIGHT : HandName := 'Quinte ' + AuVal(HHigh);
    C_FLUSH : HandName := 'Couleur ' + AuVal(GV[0]);
    FULL_HOUSE : HandName := 'Full aux ' + ValName(GV[0], True) + ' par les ' + ValName(GV[1], True);
    FOUR_KIND : HandName := 'Carr' + Chr(130) + ' ' + DeVal(GV[0]);
    STRAIGHT_FLUSH : HandName := 'Quinte flush ' + AuVal(HHigh);
  Else
    HandName := 'Quinte flush royale';
  End;
End;

{ ==================================================================== }
{ Donne                                                                 }
{ ==================================================================== }

Procedure Shuffle;
Var I, J, T : LongInt;
Begin
  For I := 0 To 51 Do Deck[I] := I;
  For I := 51 DownTo 1 Do
  Begin
    J := Rnd(I + 1);
    T := Deck[I]; Deck[I] := Deck[J]; Deck[J] := T;
  End;
  NDeck := 52;
End;

Function DrawCard : LongInt;
Begin
  Dec(NDeck);
  DrawCard := Deck[NDeck];
End;

{ cartes que l'ordinateur garde (Keep[i] = 1) }
Procedure CpuChoose(Var H : THand; Var Keep : THand);
Var I, J, N, S, V, Lo, Hi, Best : LongInt; Cnt : Array[0..3] Of LongInt;
Begin
  For I := 0 To 4 Do Keep[I] := 0;
  Analyse(H);
  If HType >= STRAIGHT Then
  Begin
    For I := 0 To 4 Do Keep[I] := 1;
    Exit;
  End;
  If HType >= ONE_PAIR Then
  Begin
    { garde les paires, brelans et carres }
    For I := 0 To 4 Do
      For J := 0 To NGroups - 1 Do
        If (GN[J] >= 2) And (CVal(H[I]) = GV[J]) Then Keep[I] := 1;
    Exit;
  End;
  { quatre cartes de la meme couleur : on tire a la couleur }
  For S := 0 To 3 Do Cnt[S] := 0;
  For I := 0 To 4 Do Inc(Cnt[Suit(H[I])]);
  For S := 0 To 3 Do
    If Cnt[S] = 4 Then
    Begin
      For I := 0 To 4 Do If Suit(H[I]) = S Then Keep[I] := 1;
      Exit;
    End;
  { quatre cartes qui se suivent (quinte ouverte) }
  For J := 0 To 4 Do
  Begin
    Lo := 15; Hi := 0;
    For I := 0 To 4 Do
      If I <> J Then
      Begin
        V := CVal(H[I]);
        If V < Lo Then Lo := V;
        If V > Hi Then Hi := V;
      End;
    If (Hi - Lo = 3) And (Hi < 14) Then
    Begin
      For I := 0 To 4 Do If I <> J Then Keep[I] := 1;
      Exit;
    End;
  End;
  { sinon : la plus haute carte si c'est une figure ou un as }
  Best := 0;
  For I := 1 To 4 Do If CVal(H[I]) > CVal(H[Best]) Then Best := I;
  If CVal(H[Best]) >= 11 Then Keep[Best] := 1;
  N := 0;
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
{ Dessin                                                                }
{ ==================================================================== }

{ carte dont le coin haut gauche est (X, Y) (Y vers le bas) }
Procedure CardAt(X, Y, C : LongInt; Face, Hilite : Boolean);
Var Yb : LongInt;
Begin
  Yb := CH - Y - CardH;
  If Face Then DrawFace(Hps, X, Yb, C, Hilite) Else DrawBack(Hps, X, Yb);
End;

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_BLACK, CLR_PALEGRAY)
  Else OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Function Label1 : String;
Begin
  Case Phase Of
    0 : Label1 := 'Distribuer';
    1 : Label1 := Chr(144) + 'changer';
    2 : Label1 := 'Abattre';
  Else
    Label1 := 'Donne suivante';
  End;
End;

Procedure CenterTxt(Y : LongInt; S : String; Fg : LongInt);
Begin
  OutTxt(TX + (TW - Length(S) * 8) Div 2, Y, S, Fg, CLR_DARKGREEN);
End;

{ prefixe des messages pendant la demonstration }
Function DemoTag : String;
Begin
  If Demo <> 0 Then DemoTag := 'D' + Chr(130) + 'monstration : ' Else DemoTag := '';
End;

{ cartes deja posees par l'animation de la donne (0 a 10 : vous, puis
  l'ordinateur, a tour de role) }
Function Shown : LongInt;
Begin
  If Phase = 0 Then Shown := 0
  Else If AnimT >= AnimEnd Then Shown := 10
  Else If AnimT < AnimLead Then Shown := 0
  Else Shown := MinI(10, (AnimT - AnimLead) Div AnimStep + 1);
End;

Procedure DrawTable;
Var I, X, Y, N : LongInt; S : String;
Begin
  FBar(TX, TY, TX + TW - 1, TY + THt - 1, CLR_DARKGREEN);
  Edge(TX - 2, TY - 2, TX + TW + 1, TY + THt + 1, CLR_DARKGRAY, CLR_WHITE);
  Edge(TX - 1, TY - 1, TX + TW, TY + THt, CLR_BLACK, CLR_PALEGRAY);
  S := 'Ordinateur';
  If (Phase >= 2) And (Folded <> 2) Then
  Begin
    If CpuSwap = 0 Then S := S + ' (servi)'
    Else S := S + ' (' + IStr(CpuSwap) + ' carte(s) ' + Chr(130) + 'chang' + Chr(130) + 'e(s))';
  End;
  If Folded = 2 Then S := S + ' : se couche';
  OutTxt(TX + HX, TY + 6, S, CLR_WHITE, CLR_DARKGREEN);
  If Phase = 0 Then
  Begin
    CenterTxt(TY + 170, 'Mise : ' + Dollars(Bet) + ' par donne', CLR_WHITE);
    CenterTxt(TY + 194, 'Cliquez Distribuer (ou Espace).', CLR_YELLOW);
    Exit;
  End;
  N := Shown;
  For I := 0 To 4 Do
    If N > 2 * I + 1 Then CardAt(TX + HX + I * HStep, CpuY, CHd[I], (Phase = 3) And (Folded = 0), False);
  { le paquet, pendant la donne }
  If N < 10 Then CardAt(TX + TW - CardW - 14, TY + 146, 0, False, False);
  If (Phase = 3) And (Folded = 0) Then CenterTxt(CpuY + CardH + 6, CName, CLR_YELLOW);
  CenterTxt(TY + 156, 'Pot : ' + Dollars(Pot), CLR_WHITE);
  If Phase = 3 Then
  Begin
    If Result = 1 Then S := 'GAGN' + Chr(144) + ' !' Else If Result = 2 Then S := 'PERDU'
    Else S := Chr(144) + 'GALIT' + Chr(144);
    If Result = 1 Then BigText(TX + (TW - Length(S) * 16) Div 2, TY + 178, S, CLR_YELLOW, CLR_DARKGREEN)
    Else BigText(TX + (TW - Length(S) * 16) Div 2, TY + 178, S, CLR_WHITE, CLR_DARKGREEN);
  End;
  { la main du joueur se nomme une fois ses cinq cartes donnees }
  If N = 10 Then CenterTxt(PlyY - 30, 'Vous : ' + PName, CLR_YELLOW);
  For I := 0 To 4 Do
  Begin
    X := TX + HX + I * HStep; Y := PlyY;
    If N <= 2 * I Then Continue;
    If PSel[I] <> 0 Then
    Begin
      Y := PlyY - 12;
      OutTxt(X + (CardW - 56) Div 2, PlyY + CardH + 4, Chr(144) + 'CHANGE', CLR_YELLOW, CLR_DARKGREEN);
    End;
    CardAt(X, Y, PH[I], (Folded <> 1) Or True, PSel[I] <> 0);
    If Phase = 1 Then OutTxt(X + CardW Div 2 - 4, PlyY + CardH + 20, IStr(I + 1), CLR_PALEGRAY, CLR_DARKGREEN);
    { curseur de carte (clavier, manette, demonstration) : cadre jaune }
    If (CurShow <> 0) And (Phase = 1) And (I = SelC) And (N = 10) Then
    Begin
      Edge(X - 4, Y - 4, X + CardW + 3, Y + CardH + 3, CLR_YELLOW, CLR_YELLOW);
      Edge(X - 3, Y - 3, X + CardW + 2, Y + CardH + 2, CLR_YELLOW, CLR_YELLOW);
    End;
  End;
End;

Procedure DrawPanel;
Var S : String;
Begin
  BigText(PnX + (PW - 5 * 16) Div 2, TY + 2, 'POKER', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(PnX, TY + 44, 'Votre argent', CLR_BLACK, CLR_PALEGRAY);
  Edge(PnX, TY + 62, PnX + PW - 1, TY + 102, CLR_DARKGRAY, CLR_WHITE);
  Edge(PnX + 1, TY + 63, PnX + PW - 2, TY + 101, CLR_BLACK, CLR_PALEGRAY);
  FBar(PnX + 2, TY + 64, PnX + PW - 3, TY + 100, CLR_WHITE);
  S := Dollars(Money);
  BigText(PnX + PW - 8 - Length(S) * 16, TY + 66, S, CLR_DARKGREEN, CLR_WHITE);
  OutTxt(PnX, TY + 112, 'Mise : ' + Dollars(Bet), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, TY + 130, 'Donnes : ' + IStr(Hands), CLR_BLACK, CLR_PALEGRAY);
  OutTxt(PnX, TY + 148, 'Gagn' + Chr(130) + 'es : ' + IStr(Won), CLR_BLACK, CLR_PALEGRAY);
  If Demo <> 0 Then OutTxt(PnX, TY + 170, 'D' + Chr(130) + 'monstration', CLR_DARKRED, CLR_PALEGRAY);
  { etat de la manette (seulement avec GAMEPAD.DLL) }
  If GpMod <> 0 Then
  Begin
    If (PadOk = 0) Or (PadUse = 0) Then OutTxt(PnX, TY + 190, 'Manette : inactive', CLR_DARKGRAY, CLR_PALEGRAY)
    Else If PadConn <> 0 Then OutTxt(PnX, TY + 190, 'Manette ' + IStr(PadIdx + 1) + ' : pr' + Chr(136) + 'te',
                                     CLR_DARKGREEN, CLR_PALEGRAY)
    Else OutTxt(PnX, TY + 190, 'Manette ' + IStr(PadIdx + 1) + ' : aucune', CLR_DARKRED, CLR_PALEGRAY);
  End;
  Button(PnX, TY + 214, PW, 30, Label1, True);
  Button(PnX, TY + 250, PW, 30, 'Relancer', Phase = 2);
  Button(PnX, TY + 286, PW, 30, 'Se coucher', Phase = 2);
  Button(PnX, TY + 340, PW, 30, 'Nouvelle partie', True);
End;

Procedure DrawStatus;
Begin
  FBar(0, CH - 22, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(2, CH - 21, CW - 3, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  OutTxt(8, CH - 19, DemoTag + Msg, CLR_BLACK, CLR_PALEGRAY);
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

{ animation de la donne : dessine seulement les cartes N0 a N1 - 1 qui
  viennent d'arriver (pas de scintillement) ; la fin redessine tout }
Procedure DrawDealt(N0, N1 : LongInt);
Var I : LongInt;
Begin
  If Client = 0 Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  For I := N0 To N1 - 1 Do
    If (I And 1) = 0 Then CardAt(TX + HX + (I Div 2) * HStep, PlyY, PH[I Div 2], True, False)
    Else CardAt(TX + HX + (I Div 2) * HStep, CpuY, CHd[I Div 2], False, False);
  Dummy := WinReleasePS(Hps);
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
  SetMark(CM_BET10, Bet = 10); SetMark(CM_BET25, Bet = 25);
  SetMark(CM_BET50, Bet = 50); SetMark(CM_BET100, Bet = 100);
  SetMark(CM_DEMO, Demo <> 0); SetMark(CM_SOUND, SoundOn <> 0);
  SetMark(CM_PADUSE, PadUse <> 0); SetMark(CM_PADVIB, PadVib <> 0);
  For K := 0 To 3 Do SetMark(CM_PAD1 + K, PadIdx = K);
End;

{ titre de la fenetre : rappelle le mode Demonstration }
Procedure SetTitle;
Begin
  If Frame = 0 Then Exit;
  If Demo <> 0 Then Dummy := WinSetWindowText(Frame, Z('Poker - D' + Chr(130) + 'monstration'))
  Else Dummy := WinSetWindowText(Frame, Z('Poker'));
End;

{ la donne est en cours d'animation }
Function Dealing : Boolean;
Begin
  Dealing := (Phase = 1) And (AnimT < AnimEnd);
End;

{ fin immediate de l'animation de la donne (une touche, un clic) }
Procedure FinishAnim;
Begin
  AnimT := AnimEnd;
  Redraw;
End;

Procedure NewGame;
Var I : LongInt;
Begin
  Money := StartMoney; Hands := 0; Won := 0; Phase := 0; Pot := 0; Folded := 0;
  For I := 0 To 4 Do PSel[I] := 0;
  AnimT := AnimEnd; SelC := 0; DemoT := DemoThink; DemoPlanned := 0;
  If Demo <> 0 Then Msg := 'l''ordinateur joue ' + Chr(133) + ' votre place (clic ou touche : arr' + Chr(136) + 't).'
  Else If PadReady Then Msg := 'Nouvelle partie : vous avez ' + Dollars(Money) + '. A : distribuer.'
  Else Msg := 'Nouvelle partie : vous avez ' + Dollars(Money) + '. Cliquez Distribuer (Espace).';
  Redraw;
End;

{ geste refuse : son doux (ou bip, sans les sons) et petite vibration }
Procedure Deny;
Begin
  Inc(DenyN);
  If TestMode <> 0 Then Exit;
  If (SoundOn <> 0) And (MdmFn <> 0) Then PlaySnd(SN_DENY) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
  PadRumble(0, 90, 3);
End;

Procedure Deal;
Var I, T : LongInt;
Begin
  If Money < Bet Then
  Begin
    If Demo <> 0 Then
    Begin
      { demonstration : une nouvelle partie, la donne suit }
      NewGame;
      Exit;
    End;
    If PadReady Or (TestMode <> 0) Then
    Begin
      { manette : pas de boite de message }
      Deny;
      Msg := 'Plus assez d''argent pour miser ' + Dollars(Bet) + ' : A, Start ou F2 : nouvelle partie.';
      Redraw;
      Exit;
    End;
    If Ask('Vous n''avez plus assez d''argent pour miser ' + Dollars(Bet) + '.' + Chr(10) + Chr(10) +
           'Une nouvelle partie (' + Dollars(StartMoney) + ') ?', 'Poker', MB_YESNO Or MB_QUERY) = MBID_YES Then
      NewGame;
    Exit;
  End;
  HandBet := Bet;
  Money := Money - HandBet;
  Pot := 2 * HandBet;
  Shuffle;
  For I := 0 To 4 Do
  Begin
    PH[I] := DrawCard;
    CHd[I] := DrawCard;
    PSel[I] := 0;
  End;
  PName := HandName(PH);
  Phase := 1; Folded := 0; Raised := 0; CpuSwap := 0; Result := 0;
  AnimT := 0; SelC := 0; DemoPlanned := 0;
  Inc(NDeal);
  { sons : cartes battues, jetons mises (vous, puis l'ordinateur), puis
    une carte toutes les 0,1 s, au rythme de l'animation }
  SndAt(SN_SHUF, 0, 200);
  ChipsAt(ChipN(HandBet), 40, 190);
  ChipsAt(ChipN(HandBet), 150, 150);
  T := AnimLead * TickMs;
  For I := 0 To 9 Do SndAt(SN_CARD, T + I * AnimStep * TickMs, 230);
  SndFlush;
  If Demo <> 0 Then Msg := 'donne de ' + Dollars(HandBet) + '.'
  Else If PadReady Then Msg := 'Cartes ' + Chr(133) + ' ' + Chr(130) + 'changer : croix et A (ou haut), puis X : ' +
                               Chr(144) + 'changer.'
  Else Msg := 'Choisissez les cartes ' + Chr(133) + ' ' + Chr(130) + 'changer (clic ou 1 ' + Chr(133) +
              ' 5), puis ' + Chr(144) + 'changer.';
  Redraw;
End;

Procedure Exchange;
Var I, N, T : LongInt; Keep : THand;
Begin
  N := 0; T := 0;
  For I := 0 To 4 Do
    If PSel[I] <> 0 Then
    Begin
      PH[I] := DrawCard;
      PSel[I] := 0;
      Inc(N);
      { une carte jetee (souffle), une carte recue (claquement) }
      SndAt(SN_SWISH, T, 200);
      SndAt(SN_CARD, T + 110, 230);
      T := T + 130;
    End;
  CpuChoose(CHd, Keep);
  CpuSwap := 0;
  T := T + 150;
  For I := 0 To 4 Do
    If Keep[I] = 0 Then
    Begin
      CHd[I] := DrawCard;
      Inc(CpuSwap);
      SndAt(SN_SWISH, T, 150);
      SndAt(SN_CARD, T + 110, 180);
      T := T + 130;
    End;
  { personne n'echange : deux petits coups sur le tapis }
  If N + CpuSwap = 0 Then
  Begin
    SndAt(SN_CARD, 0, 140);
    SndAt(SN_CARD, 160, 140);
  End;
  SndFlush;
  PName := HandName(PH);
  Phase := 2;
  If N = 0 Then Msg := 'Vous ' + Chr(136) + 'tes servi. ' Else Msg := IStr(N) + ' carte(s) ' + Chr(130) + 'chang' +
    Chr(130) + 'e(s). ';
  If PadReady Then Msg := Msg + 'A : abattre, Y : relancer, B : se coucher.'
  Else Msg := Msg + 'Abattre, Relancer (+' + Dollars(HandBet) + ') ou Se coucher ?';
  Redraw;
End;

{ abattage ; le son du resultat part D ms plus tard (apres les jetons
  d'une relance) }
Procedure Showdown(D : LongInt);
Var Ps, Cs : LongInt;
Begin
  Ps := HandScore(PH); Cs := HandScore(CHd);
  PName := HandName(PH); CName := HandName(CHd);
  Inc(Hands); Inc(NShow);
  If Ps > Cs Then
  Begin
    Result := 1; Money := Money + Pot; Inc(Won);
    Msg := 'Vous gagnez ' + Dollars(Pot) + ' : ' + PName + ' contre ' + CName + '.';
    { grosse main (full ou mieux) : fanfare ; puis les jetons du pot }
    Analyse(PH);
    If HType >= FULL_HOUSE Then
    Begin
      LastEnd := SN_BIG;
      PadRumble(200, 200, 8);
    End
    Else LastEnd := SN_WIN;
    SndAt(LastEnd, D, 256);
    ChipsAt(ChipN(Pot Div 2) + 2, D + 300, 130);
  End
  Else If Cs > Ps Then
  Begin
    Result := 2;
    Msg := 'L''ordinateur gagne le pot avec : ' + CName + '.';
    LastEnd := SN_LOSE;
    SndAt(SN_LOSE, D, 256);
    PadRumble(0, 70, 4);
  End
  Else
  Begin
    Result := 0; Money := Money + Pot Div 2;
    Msg := Chr(144) + 'galit' + Chr(130) + ' : le pot est partag' + Chr(130) + '.';
    LastEnd := SN_TIE;
    SndAt(SN_TIE, D, 256);
  End;
  SndFlush;
  Phase := 3;
  Redraw;
End;

Procedure DoRaise;
Var Call : Boolean; T, N : LongInt;
Begin
  If Dealing Then FinishAnim;
  If Phase <> 2 Then
  Begin
    Deny;
    Exit;
  End;
  If Money < HandBet Then
  Begin
    Deny;
    Msg := 'Pas assez d''argent pour relancer.';
    Redraw;
    Exit;
  End;
  Money := Money - HandBet;
  Raised := 1;
  Inc(NRaise);
  N := ChipN(HandBet) + 1;
  ChipsAt(N, 0, 220);
  T := N * 70 + 150;
  { l'ordinateur suit avec une double paire ou mieux, une paire de 9 ou
    mieux, ou parfois pour voir }
  Analyse(CHd);
  Call := (HType >= TWO_PAIR) Or ((HType = ONE_PAIR) And (GV[0] >= 9)) Or (Rnd(4) = 0);
  If Call Then
  Begin
    ChipsAt(N, T, 170);
    Pot := Pot + 2 * HandBet;
    Showdown(T + N * 70 + 200);
    Msg := 'L''ordinateur suit. ' + Msg;
    Redraw;
  End
  Else
  Begin
    Folded := 2; Result := 1; Inc(Hands); Inc(Won);
    Money := Money + Pot + HandBet;
    Msg := 'L''ordinateur se couche : vous gagnez le pot (' + Dollars(Pot) + ').';
    LastEnd := SN_WIN;
    SndAt(SN_FOLD, T, 220);
    SndAt(SN_WIN, T + 250, 256);
    ChipsAt(4, T + 550, 130);
    SndFlush;
    Phase := 3;
    Redraw;
  End;
End;

Procedure Fold;
Begin
  If Dealing Then FinishAnim;
  If Phase <> 2 Then
  Begin
    Deny;
    Exit;
  End;
  Folded := 1; Result := 2; Inc(Hands); Inc(NFold);
  Msg := 'Vous vous couchez : l''ordinateur ramasse le pot (' + Dollars(Pot) + ').';
  LastEnd := SN_FOLD;
  SndAt(SN_FOLD, 0, 256);
  ChipsAt(3, 250, 110);
  SndFlush;
  PadRumble(0, 70, 4);
  Phase := 3;
  Redraw;
End;

Procedure MainAction;
Begin
  If Dealing Then
  Begin
    FinishAnim;
    Exit;
  End;
  Case Phase Of
    1 : Exchange;
    2 : Showdown(0);
  Else
    Deal;
  End;
End;

Procedure ToggleCard(I : LongInt);
Begin
  If Dealing Then FinishAnim;
  If Phase <> 1 Then
  Begin
    Deny;
    Exit;
  End;
  PSel[I] := 1 - PSel[I];
  If PSel[I] <> 0 Then PlaySnd(SN_SELU) Else PlaySnd(SN_SELD);
  Redraw;
End;

{ ==================================================================== }
{ Reglages : POKER.INI, a cote de POKER.EXE (sinon C:\)                 }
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
  IniPath := S + 'POKER.INI';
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
  IniPut('[Poker]');
  IniPut('Mise=' + IStr(Bet));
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
    If (V = 10) Or (V = 25) Or (V = 50) Or (V = 100) Then Bet := V;
  End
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

Procedure SetBet(B : LongInt);
Begin
  Bet := B;
  SetMarks;
  SaveIni;
  PlaySnd(SN_CHIP);
  If (Phase = 1) Or (Phase = 2) Then Msg := 'La nouvelle mise (' + Dollars(B) + ') vaudra pour la prochaine donne.'
  Else Msg := 'Mise : ' + Dollars(B) + ' par donne.';
  Redraw;
End;

{ mise suivante (D = 1) ou precedente (D = -1) : 10, 25, 50, 100 $ }
Procedure BetStep(D : LongInt);
Const Bets : Array[0..3] Of LongInt = (10, 25, 50, 100);
Var K, I : LongInt;
Begin
  I := 0;
  For K := 0 To 3 Do If Bets[K] = Bet Then I := K;
  I := I + D;
  If (I < 0) Or (I > 3) Then
  Begin
    Deny;
    Exit;
  End;
  SetBet(Bets[I]);
End;

{ ==================================================================== }
{ Demonstration, curseur de carte                                       }
{ ==================================================================== }

{ Partie -> Demonstration : l'ordinateur joue a votre place }
Procedure StartDemo;
Begin
  If Demo <> 0 Then Exit;
  Demo := 1; CurShow := 1;
  PadQuiet;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ un clic, une touche, la manette ou le menu : fin de la demonstration,
  nouvelle partie pour le joueur }
Procedure StopDemo;
Begin
  If Demo = 0 Then Exit;
  Demo := 0; CurShow := 0;
  SetMarks;
  SetTitle;
  NewGame;
End;

{ curseur de carte : Dir = 1 gauche, 2 droite }
Procedure MoveSel(Dir : LongInt);
Begin
  CurShow := 1;
  If ((Dir And 1) <> 0) And (SelC > 0) Then Dec(SelC);
  If ((Dir And 2) <> 0) And (SelC < 4) Then Inc(SelC);
  Redraw;
End;

{ la carte visee sera echangee (V = 1) ou gardee (V = 0) }
Procedure MarkSel(V : LongInt);
Begin
  CurShow := 1;
  If Dealing Then FinishAnim;
  If Phase <> 1 Then
  Begin
    Deny;
    Exit;
  End;
  If PSel[SelC] <> V Then ToggleCard(SelC) Else Redraw;
End;

{ pendant l'echange : tout garder }
Procedure KeepAll;
Var K, N : LongInt;
Begin
  If Dealing Then FinishAnim;
  N := 0;
  For K := 0 To 4 Do
    If PSel[K] <> 0 Then
    Begin
      PSel[K] := 0;
      Inc(N);
    End;
  If N > 0 Then PlaySnd(SN_SELD) Else Deny;
  Redraw;
End;

{ un pas de la demonstration (minuterie) : distribuer ; promener le
  curseur sur les cartes a echanger (choisies comme le fait l'ordinateur
  adverse) et les lever ; echanger ; puis relancer, se coucher ou abattre
  selon la main }
Procedure DemoTick;
Var I, J : LongInt; Keep : THand;
Begin
  If Dealing Then Exit;
  If DemoT > 0 Then
  Begin
    Dec(DemoT);
    If DemoT > 0 Then Exit;
  End;
  Case Phase Of
    1 :
      Begin
        If DemoPlanned = 0 Then
        Begin
          CpuChoose(PH, Keep);
          For I := 0 To 4 Do DemoPlan[I] := 1 - Keep[I];
          DemoPlanned := 1;
        End;
        J := -1;
        For I := 4 DownTo 0 Do If PSel[I] <> DemoPlan[I] Then J := I;
        If J < 0 Then
        Begin
          Exchange;
          DemoT := DemoThink;
        End
        Else If SelC <> J Then
        Begin
          { le curseur avance d'une carte a la fois }
          If SelC < J Then Inc(SelC) Else Dec(SelC);
          Redraw;
          DemoT := DemoMove;
        End
        Else
        Begin
          ToggleCard(J);
          DemoT := DemoTog;
        End;
      End;
    2 :
      Begin
        Analyse(PH);
        If ((HType >= TWO_PAIR) Or ((HType = ONE_PAIR) And (GV[0] >= 11))) And (Money >= HandBet) Then DoRaise
        Else If (HType = HIGH_CARD) And (GV[0] < 13) Then Fold
        Else Showdown(0);
        DemoT := DemoHand;
      End;
  Else
    Begin
      Deal;
      DemoT := 12;
    End;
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
  LAdd('Souris : cliquer une carte pour la lever (elle sera ' + Chr(130) + 'chang' + Chr(130) + 'e) ou la rabaisser ; ' +
       'boutons du panneau (Distribuer, ' + Chr(144) + 'changer, Abattre, Relancer, Se coucher, Nouvelle ' +
       'partie).' + Chr(10) + Chr(10));
  LAdd('Clavier : Espace ou Entr' + Chr(130) + 'e (action principale), 1 ' + Chr(133) + ' 5 (choisir une carte), ' +
       'fl' + Chr(138) + 'ches gauche et droite (curseur de carte, cadre jaune), haut (' + Chr(130) + 'changer la ' +
       'carte vis' + Chr(130) + 'e), bas (la garder), R (relancer), C (se coucher), F2 (nouvelle partie), ');
  LAdd('D (d' + Chr(130) + 'monstration), F1 (r' + Chr(138) + 'gles).' + Chr(10) + Chr(10));
  LAdd('Manette de jeu (menu Manette, avec GAMEPAD.DLL) : croix ou stick (gauche, droite : curseur ; haut : ' +
       Chr(130) + 'changer ; bas : garder), A (choisir la carte, ou action principale), X (' + Chr(144) +
       'changer, action principale), Y (relancer), B (se coucher ; ');
  LAdd('pendant l''' + Chr(130) + 'change : tout garder), LB et RB (mise), Start (nouvelle partie), Affichage ' +
       '(d' + Chr(130) + 'monstration).' + Chr(10) + Chr(10));
  LAdd('D' + Chr(130) + 'monstration (menu Partie) : l''ordinateur joue ' + Chr(133) + ' votre place, ' + Chr(133) +
       ' un rythme lisible ; un clic, une touche, un bouton de la manette ou le menu Partie l''arr' + Chr(136) + 'te.');
  Dummy := LMsgBox('Poker - Commandes', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt);
Begin
  { une commande du menu Partie arrete la demonstration (sauf Sons) }
  If (Demo <> 0) And (Id < 300) And (Id <> CM_DEMO) And (Id <> CM_SOUND) And (Id <> CM_QUIT) Then StopDemo;
  Case Id Of
    CM_NEW : NewGame;
    CM_ACT : MainAction;
    CM_RAISE : DoRaise;
    CM_FOLD : Fold;
    CM_DEMO : If Demo <> 0 Then StopDemo Else StartDemo;
    CM_SOUND :
      Begin
        SoundOn := 1 - SoundOn;
        SetMarks;
        SaveIni;
      End;
    CM_BET10 : SetBet(10);
    CM_BET25 : SetBet(25);
    CM_BET50 : SetBet(50);
    CM_BET100 : SetBet(100);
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
    CM_RULES : Begin
      LClr;
      LAdd('' + 'Poker ' + Chr(133) + ' cinq cartes contre l''ordinateur. Chacun mise et re' + Chr(135) +
           'oit cinq cartes. Choisissez les cartes ' + Chr(133) + ' ' + Chr(130) + 'changer ' +
           '(clic ou touches 1 ' + Chr(133) + ' 5) puis ' + Chr(144) + 'changer ; l''ordinateur ' + Chr(130));
      LAdd('' + 'change les siennes. Ensuite : Abattre (comparer les mains), Relancer ' +
           '(doubler la mise ; l''ordinateur suit ou se couche) ou Se coucher (perdre la mise). ' +
           'La meilleure main ramasse le pot ; ' + Chr(133));
      LAdd('' + ' combinaison ' + Chr(130) + 'gale, ' + 'les hauteurs des cartes d' + Chr(130) + 'partagent.' +
           Chr(10) + Chr(10) + 'Clavier : Espace ou Entr' + Chr(130) +
           'e (action principale), R (relancer), C (se ' + 'coucher), F2 (nouvelle partie), D (d' + Chr(130) +
           'monstration).' + Chr(10));
      LAdd('Manette : croix (curseur, haut : ' + Chr(130) + 'changer), A, X (action), Y (relancer), B (se ' +
           'coucher). D' + Chr(130) + 'tails : Aide, Commandes.' + Chr(10) + Chr(10));
      LAdd('Sons : cartes battues et distribu' + Chr(130) + 'es, jetons, ' + Chr(130) + 'change, main gagnante, ' +
           'perdue ou grosse main (menu Partie, Sons).');
      Dummy := LMsgBox('Poker - R' + Chr(138) + 'gles', MB_OK Or MB_INFORMATION);
    End;
    CM_HANDS : Begin
      LClr;
      LAdd('' + 'Du plus faible au plus fort :' + Chr(10) + 'Carte haute' + Chr(10) + 'Paire (deux cartes de m' +
           Chr(136) + 'me valeur)' + Chr(10) + 'Double paire' + Chr(10) + 'Brelan (trois cartes de m' + Chr(136) +
           'me valeur)' + Chr(10) + 'Quinte (cinq cartes qui se suivent ; l''as compte aussi pour 1)' + Chr(10));
      LAdd('' + 'Couleur (cinq cartes de la m' + Chr(136) + 'me couleur)' + Chr(10) +
           'Full (un brelan et une paire)' + Chr(10) + 'Carr' + Chr(130) + ' (quatre cartes de ' + 'm' +
           Chr(136) + 'me valeur)' + Chr(10) + 'Quinte flush (quinte dans une couleur)' + Chr(10) +
           'Quinte flush royale (du 10 ' + Chr(133) + ' l''as)');
      Dummy := LMsgBox('Poker - Combinaisons', MB_OK Or MB_INFORMATION);
    End;
    CM_ABOUT : Dummy := Ask('Poker pour OS2-Zero (Presentation Manager), port' + Chr(130) + ' du prototype ' +
                            'POKER.PAS de 7iles ; sons, manette de jeu et d' + Chr(130) + 'monstration.' + Chr(10) +
                            'Programme ' + Chr(130) + 'crit en Pascal et ' +
                            'compil' + Chr(130) + ' par OS2PC.', 'A propos du Poker', MB_OK Or MB_INFORMATION);
  End;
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
  { gauche, droite : curseur de carte, tout de suite puis repetition }
  H := Dir And 3;
  If H = 0 Then PadRepD := 0
  Else If H <> PadRepD Then
  Begin
    PadRepD := H; PadRepT := PadRep1;
    MoveSel(H);
  End
  Else
  Begin
    Dec(PadRepT);
    If PadRepT <= 0 Then
    Begin
      PadRepT := PadRep2;
      MoveSel(H);
    End;
  End;
  { haut : echanger la carte visee ; bas : la garder (a l'appui) }
  If (Nd And 4) <> 0 Then MarkSel(1)
  Else If (Nd And 8) <> 0 Then MarkSel(0);
  { boutons, a l'appui }
  If (Nw And GB_MENU) <> 0 Then NewGame
  Else If (Nw And GB_VIEW) <> 0 Then StartDemo
  Else If (Nw And GB_A) <> 0 Then
  Begin
    If Dealing Then FinishAnim
    Else If Phase = 1 Then
    Begin
      CurShow := 1;
      ToggleCard(SelC);
    End
    Else If ((Phase = 0) Or (Phase = 3)) And (Money < Bet) Then NewGame
    Else MainAction;
  End
  Else If (Nw And GB_X) <> 0 Then
  Begin
    If ((Phase = 0) Or (Phase = 3)) And (Money < Bet) Then NewGame Else MainAction;
  End
  Else If (Nw And GB_Y) <> 0 Then DoRaise
  Else If (Nw And GB_B) <> 0 Then
  Begin
    If Phase = 1 Then KeepAll Else Fold;
  End
  Else If (Nw And GB_LB) <> 0 Then BetStep(-1)
  Else If (Nw And GB_RB) <> 0 Then BetStep(1);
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

{ tic de la minuterie (50 ms) : sons, manette, animation de la donne,
  demonstration ; rien tant qu'une boite de message est ouverte }
Procedure Tick;
Var N : LongInt;
Begin
  If LiveTicks < 1000000 Then Inc(LiveTicks);
  If Modal <> 0 Then Exit;
  PadPoll;
  If Modal <> 0 Then Exit;
  If Dealing Then
  Begin
    N := Shown;
    Inc(AnimT);
    If (Shown = 10) And (N <> 10) Then Redraw
    Else If Shown <> N Then DrawDealt(N, Shown);
  End;
  If Demo <> 0 Then DemoTick;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Click(Mx, My : LongInt);
Var X, Y, I, Cx : LongInt;
Begin
  { un clic arrete la demonstration (sans jouer) }
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  X := Mx; Y := CH - 1 - My;
  If (Y >= PlyY - 12) And (Y < PlyY + CardH) Then
    For I := 0 To 4 Do
    Begin
      Cx := TX + HX + I * HStep;
      If (X >= Cx) And (X < Cx + CardW) Then
      Begin
        CurShow := 0; SelC := I;
        ToggleCard(I);
        Exit;
      End;
    End;
  If (X >= PnX) And (X < PnX + PW) Then
  Begin
    If (Y >= TY + 214) And (Y < TY + 244) Then MainAction
    Else If (Y >= TY + 250) And (Y < TY + 280) Then DoRaise
    Else If (Y >= TY + 286) And (Y < TY + 316) Then Fold
    Else If (Y >= TY + 340) And (Y < TY + 370) Then NewGame;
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
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_RULES); Exit; End;
    If Vk = VK_F2 Then Begin Command(CM_NEW); Exit; End;
    If Vk = VK_LEFT Then Begin MoveSel(1); Exit; End;
    If Vk = VK_RIGHT Then Begin MoveSel(2); Exit; End;
    If Vk = VK_UP Then Begin MarkSel(1); Exit; End;
    If Vk = VK_DOWN Then Begin MarkSel(0); Exit; End;
    If (Vk = VK_SPACE) Or (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Begin MainAction; Exit; End;
  End;
  If ((Fl And KC_CHAR) = 0) Or ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Ch >= 49) And (Ch <= 53) Then
  Begin
    SelC := Ch - 49;
    ToggleCard(Ch - 49);
  End
  Else If Ch = 32 Then MainAction
  Else If (Ch = 82) Or (Ch = 114) Then DoRaise
  Else If (Ch = 67) Or (Ch = 99) Then Fold
  Else If (Ch = 78) Or (Ch = 110) Then MainAction
  Else If (Ch = 68) Or (Ch = 100) Then StartDemo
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
    WM_TIMER :
      If Lo16(Mp1) = 1 Then Tick;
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

{ carte de valeur V (2 a 14) et de couleur S (0 a 3) }
Function Cd(V, S : LongInt) : LongInt;
Begin
  Cd := S * 13 + (V - 1) Mod 13;
End;

Procedure SetHand(Var H : THand; A, B, C, D, E : LongInt);
Begin
  H[0] := A; H[1] := B; H[2] := C; H[3] := D; H[4] := E;
End;

Procedure RunTests;
Var K, N, A, E, T, Old, D0, Gap, Last, P0, S0, Bad1, Bad2, Bad3, H0, M0, M2 : LongInt; Sel0 : THand;
Begin
  TOk := 0; TBad := 0; TN := 0;
  ComLog('POKER /TEST : Poker (sons, manette, demonstration)');
  Frame := 0; Client := 0; Modal := 0; Demo := 0; SoundOn := 1; Bet := 50;
  MakeSounds;

  { TEST1 : sons fabriques, aucun muet ; melange de la donne ; fin des
    sons deja partis gardee }
  For K := 0 To NSnd - 1 Do
  Begin
    If SndLen[K] = 0 Then Bad('son ' + IStr(K) + ' vide')
    Else If SndPeak(K) < 20 Then Bad('son ' + IStr(K) + ' presque muet (crete ' + IStr(SndPeak(K)) + ')');
  End;
  ComLog('  sons : ' + IStr(NSndBuf) + ' octets ; cretes carte ' + IStr(SndPeak(SN_CARD)) + ', jeton ' +
         IStr(SndPeak(SN_CHIP)) + ', battre ' + IStr(SndPeak(SN_SHUF)) + ', echange ' + IStr(SndPeak(SN_SWISH)) +
         ', coucher ' + IStr(SndPeak(SN_FOLD)) + ', gagne ' + IStr(SndPeak(SN_WIN)) + ', perdu ' +
         IStr(SndPeak(SN_LOSE)) + ', egalite ' + IStr(SndPeak(SN_TIE)) + ', grosse main ' + IStr(SndPeak(SN_BIG)));
  If SndLen[SN_BIG] <= SndLen[SN_WIN] Then Bad('la fanfare de la grosse main n''est pas plus longue');
  LiveReset; PadOk := 0; NewGame;
  Deal;
  If LiveLen < (AnimLead * TickMs + 900) * SndRate Div 1000 + SndLen[SN_CARD] - 10 Then
    Bad('donne trop courte : ' + IStr(LiveLen));
  For K := 0 To 9 Do
  Begin
    A := AnimLead * TickMs + K * AnimStep * TickMs;
    E := MixEnergy(A, A + 35);
    If E < 3 Then Bad('carte ' + IStr(K + 1) + ' de la donne muette (' + IStr(E) + ')');
  End;
  ComLog('  donne : ' + IStr(LiveLen) + ' echantillons (' + IStr(LiveLen * 1000 Div SndRate) + ' ms), crete ' +
         IStr(LivePeak));
  { un son long, 200 ms plus tard un jeton : la fin du premier reste }
  LiveReset;
  PlaySnd(SN_WIN);
  LiveTicks := 4;
  PlaySnd(SN_CHIP);
  E := SndLen[SN_WIN] - 4 * TickMs * SndRate Div 1000;
  If Abs(LiveLen - E) > 2 Then Bad('fin du son precedent perdue : ' + IStr(LiveLen) + ' au lieu de ' + IStr(E));
  If MixEnergy(300, 600) < 3 Then Bad('fin de l''air gagnant muette apres le jeton');
  { plus rien ne joue : la ligne de temps repart de zero }
  LiveTicks := 1000;
  PlaySnd(SN_CHIP);
  If LiveLen <> SndLen[SN_CHIP] Then Bad('nouveau depart : ' + IStr(LiveLen));
  Verdict('sons (' + IStr(NSnd) + ' sons, donne au rythme des cartes, melange)');

  { TEST2 : clavier (donne animee, curseur, echange, relance, coucher) }
  PadOk := 0; NewGame; NDeal := 0; S0 := DenyN;
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_SPACE Shl 16));
  If (Phase <> 1) Or (Money <> 950) Or (Pot <> 100) Then Bad('Espace : donne (' + IStr(Phase) + ', ' + IStr(Money) + ')');
  If Not Dealing Then Bad('donne non animee');
  If Shown <> 0 Then Bad('cartes montrees trop tot');
  Ticks(AnimLead);
  If Shown <> 1 Then Bad('premiere carte : ' + IStr(Shown));
  Ticks(AnimStep);
  If Shown <> 2 Then Bad('deuxieme carte : ' + IStr(Shown));
  Ticks(AnimEnd);
  If Dealing Or (Shown <> 10) Then Bad('fin de la donne animee');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_RIGHT Shl 16));
  If (SelC <> 2) Or (CurShow = 0) Then Bad('fleche droite : ' + IStr(SelC));
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_UP Shl 16));
  If PSel[2] <> 1 Then Bad('fleche haut');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_UP Shl 16));
  If PSel[2] <> 1 Then Bad('fleche haut deux fois');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_DOWN Shl 16));
  If PSel[2] <> 0 Then Bad('fleche bas');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('5')));
  If (PSel[4] <> 1) Or (SelC <> 4) Then Bad('touche 5');
  Old := PH[4];
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  If (Phase <> 2) Or (PSel[4] <> 0) Or (PH[4] = Old) Then Bad('Entree : echange');
  If SndCount[SN_SWISH] = 0 Then Bad('echange sans son');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('r')));
  If (Phase <> 3) Or (NRaise <> 1) Then Bad('R : relance');
  Dummy := Ord(KeyChar(KC_CHAR, Ord(' ')));
  If (Phase <> 1) Or (NDeal <> 2) Then Bad('Espace : donne suivante');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('c')));
  If (Phase <> 1) Or (DenyN <> S0 + 1) Then Bad('C pendant l''echange accepte');
  Dummy := Ord(KeyChar(KC_VIRTUALKEY, VK_ENTER Shl 16));
  M0 := Money;
  Dummy := Ord(KeyChar(KC_CHAR, Ord('c')));
  If (Phase <> 3) Or (NFold <> 1) Or (LastEnd <> SN_FOLD) Or (Money <> M0) Then Bad('C : se coucher');
  Verdict('clavier (donne animee, fleches, 1 a 5, Entree, R, C)');

  { TEST3 : manette (etats fabriques passes a PadApply) }
  PadOk := 1; PadUse := 1; PadConn := 1; PadVib := 0; PadPrev := 0; PadDir := 0; PadRepD := 0;
  Bet := 50; NewGame; NRaise := 0; NFold := 0; S0 := DenyN;
  Press(GB_A);
  If (Phase <> 1) Or Not Dealing Then Bad('A : donne');
  Press(GB_A);
  If Dealing Then Bad('A n''a pas fini l''animation');
  For K := 0 To 4 Do If PSel[K] <> 0 Then Bad('A pendant l''animation a choisi une carte');
  Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 1 Then Bad('croix droite : ' + IStr(SelC));
  For K := 1 To PadRep1 - 1 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 1 Then Bad('repetition trop tot : ' + IStr(SelC));
  Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 2 Then Bad('premiere repetition (300 ms) : ' + IStr(SelC));
  For K := 1 To PadRep2 Do Pad(GB_RIGHT, -1, 0, 0);
  If SelC <> 3 Then Bad('repetition (150 ms) : ' + IStr(SelC));
  Pad(0, -1, 0, 0);
  Pad(0, -1, 30000, 0); Pad(0, -1, 0, 0);
  If SelC <> 4 Then Bad('stick droite : ' + IStr(SelC));
  Pad(0, -1, 30000, 0); Pad(0, -1, 0, 0);
  If SelC <> 4 Then Bad('curseur au-dela de la 5e carte');
  Pad(0, 6, 0, 0); Pad(0, -1, 0, 0);
  If SelC <> 3 Then Bad('chapeau gauche : ' + IStr(SelC));
  Pad(0, -1, 5000, -5000); Pad(0, -1, 0, 0);
  If (SelC <> 3) Or (PSel[3] <> 0) Then Bad('zone morte du stick');
  Press(GB_UP);
  If PSel[3] <> 1 Then Bad('croix haut : echanger');
  Pad(0, -1, 0, 30000); Pad(0, -1, 0, 0);
  If PSel[3] <> 1 Then Bad('stick haut : la carte est restee choisie');
  Press(GB_DOWN);
  If PSel[3] <> 0 Then Bad('croix bas : garder');
  Press(GB_A);
  If PSel[3] <> 1 Then Bad('A : choisir la carte');
  Press(GB_B);
  If PSel[3] <> 0 Then Bad('B pendant l''echange : tout garder');
  Press(GB_A);
  Old := PH[3];
  Press(GB_X);
  If (Phase <> 2) Or (PH[3] = Old) Then Bad('X : echanger');
  Press(GB_Y);
  If (Phase <> 3) Or (NRaise <> 1) Then Bad('Y : relancer');
  Press(GB_LB);
  If Bet <> 25 Then Bad('LB : mise ' + IStr(Bet));
  Press(GB_RB); Press(GB_RB);
  If Bet <> 100 Then Bad('RB : mise ' + IStr(Bet));
  S0 := DenyN;
  Press(GB_RB);
  If (Bet <> 100) Or (DenyN <> S0 + 1) Then Bad('RB au-dela de 100 $');
  Bet := 50;
  Press(GB_X);
  If Phase <> 1 Then Bad('X : donne suivante');
  Ticks(AnimEnd);
  Press(GB_X);
  Press(GB_B);
  If (Phase <> 3) Or (NFold <> 1) Then Bad('B : se coucher');
  { plus assez d'argent : pas de boite, A commence une nouvelle partie }
  Money := 20; S0 := DenyN;
  MainAction;
  If (Phase <> 3) Or (DenyN <> S0 + 1) Then Bad('donne sans argent acceptee');
  Press(GB_A);
  If (Phase <> 0) Or (Money <> StartMoney) Then Bad('A sans argent : nouvelle partie');
  Press(GB_A);
  Press(GB_MENU);
  If (Phase <> 0) Or (Money <> StartMoney) Then Bad('Start : nouvelle partie');
  Press(GB_VIEW);
  If Demo <> 1 Then Bad('Affichage : demonstration');
  Press(GB_A);
  If (Demo <> 0) Or (Phase <> 0) Then Bad('A n''a pas arrete la demonstration (ou a joue)');
  Press(GB_VIEW);
  Pad(0, 2, 0, 0); Pad(0, -1, 0, 0);
  If Demo <> 0 Then Bad('la croix n''a pas arrete la demonstration');
  Verdict('manette (croix, chapeau, stick, repetition, A, B, X, Y, LB, RB, Start, Affichage)');

  { TEST4 : demonstration (minuterie simulee) }
  PadOk := 0; PadUse := 0; PadConn := 0; Seed := 4242;
  StartDemo;
  NDeal := 0; NRaise := 0; NFold := 0; NShow := 0;
  T := 0; M2 := Money; Gap := 1000; Last := 0; P0 := Phase; Bad1 := 0; Bad2 := 0; Bad3 := 0; H0 := 0;
  For K := 0 To 4 Do Sel0[K] := PSel[K];
  D0 := SelC;
  While (NDeal < 40) And (T < 60000) Do
  Begin
    Tick; Inc(T);
    N := 0;
    For K := 0 To 4 Do If PSel[K] <> Sel0[K] Then N := 1;
    If (Phase <> P0) Or (N <> 0) Or (SelC <> D0) Then
    Begin
      { un geste visible : ecart avec le precedent }
      If (T - Last < Gap) And Not ((P0 = 3) And (Phase = 0)) And Not ((P0 = 0) And (Phase = 1)) Then
        Gap := T - Last;
      Last := T;
      If (P0 = 2) And (Phase = 3) Then
      Begin
        { decision de la demonstration selon la main }
        Analyse(PH);
        If Raised <> 0 Then
        Begin
          If Not ((HType >= TWO_PAIR) Or ((HType = ONE_PAIR) And (GV[0] >= 11))) Then Inc(Bad1);
        End
        Else If Folded = 1 Then
        Begin
          If Not ((HType = HIGH_CARD) And (GV[0] < 13)) Then Inc(Bad2);
        End
        Else If (HType >= TWO_PAIR) Or ((HType = ONE_PAIR) And (GV[0] >= 11)) Then
        Begin
          { abattre une bonne main : seulement faute d'argent pour relancer }
          If M2 >= HandBet Then Inc(Bad3);
        End;
        Inc(H0);
      End;
      If (Phase = 2) And (P0 <> 2) Then M2 := Money;
      P0 := Phase; D0 := SelC;
      For K := 0 To 4 Do Sel0[K] := PSel[K];
    End;
  End;
  ComLog('  demonstration : ' + IStr(NDeal) + ' donnes en ' + IStr(T) + ' tics (' + IStr(T * TickMs Div 1000) +
         ' s), ' + IStr(NRaise) + ' relances, ' + IStr(NFold) + ' couches, ' + IStr(NShow) + ' abattages, ' +
         'argent ' + IStr(Money) + ' $, plus court ecart entre deux gestes ' + IStr(Gap) + ' tics');
  If NDeal < 40 Then Bad('la demonstration n''a pas donne 40 fois');
  If (NRaise = 0) Or (NFold = 0) Or (NShow = 0) Then Bad('decisions trop peu variees');
  If Bad1 + Bad2 + Bad3 <> 0 Then Bad('decisions contraires a la main : ' + IStr(Bad1) + ' ' + IStr(Bad2) + ' ' +
                                     IStr(Bad3));
  If H0 < 35 Then Bad('mains jouees jusqu''au bout : ' + IStr(H0));
  If Gap < DemoMove Then Bad('gestes trop rapproches : ' + IStr(Gap) + ' tics');
  { sans argent : nouvelle partie, puis la donne }
  Phase := 3; Money := 10; Bet := 50; DemoT := 1;
  Tick;
  If (Money <> StartMoney) Or (Demo <> 1) Then Bad('sans argent, la demonstration n''a pas repris');
  Dummy := Ord(KeyChar(KC_CHAR, Ord('x')));
  If Demo <> 0 Then Bad('une touche n''a pas arrete la demonstration');
  StartDemo; Ticks(3);
  Click(100, 100);
  If (Demo <> 0) Or (Phase <> 0) Then Bad('un clic n''a pas arrete la demonstration (ou a joue)');
  StartDemo; Command(CM_SOUND);
  If (Demo <> 1) Or (SoundOn <> 0) Then Bad('Sons pendant la demonstration');
  Command(CM_SOUND);
  Command(CM_ACT);
  If (Demo <> 0) Or (Phase <> 1) Then Bad('le menu Partie n''a pas arrete la demonstration (ou n''a pas suivi)');
  Verdict('demonstration (40 donnes, decisions selon la main, rythme, arret)');

  { TEST5 : reglages (POKER.INI) et sons de fin de donne }
  IniLine('Mise=25'); IniLine('Son=0'); IniLine('NumManette=3'); IniLine('Manette=0'); IniLine('Vibrations=0');
  If (Bet <> 25) Or (SoundOn <> 0) Or (PadIdx <> 2) Or (PadUse <> 0) Or (PadVib <> 0) Then Bad('lecture des reglages');
  IniLine('Mise=30'); IniLine('Son=x'); IniLine('mise=100');
  If (Bet <> 100) Or (SoundOn <> 0) Then Bad('reglage invalide accepte (ou minuscules refusees)');
  SoundOn := 1; Bet := 50; PadIdx := 0;
  NewGame;
  { full aux rois contre une paire : fanfare }
  Phase := 2; Pot := 100;
  SetHand(PH, Cd(13, 0), Cd(13, 1), Cd(13, 2), Cd(5, 0), Cd(5, 3));
  SetHand(CHd, Cd(9, 0), Cd(9, 1), Cd(2, 2), Cd(7, 0), Cd(11, 3));
  M0 := Money; S0 := SndCount[SN_BIG];
  Showdown(0);
  If (Result <> 1) Or (LastEnd <> SN_BIG) Or (SndCount[SN_BIG] <> S0 + 1) Or (Money <> M0 + 100) Then
    Bad('grosse main : fanfare');
  If LiveLen < SndLen[SN_BIG] Then Bad('fanfare absente du melange');
  { double paire contre une paire : air gagnant }
  Phase := 2;
  SetHand(PH, Cd(4, 0), Cd(4, 1), Cd(8, 2), Cd(8, 0), Cd(12, 3));
  Showdown(0);
  If LastEnd <> SN_WIN Then Bad('main gagnante');
  { paire de 2 contre une couleur : air perdant }
  Phase := 2;
  SetHand(PH, Cd(2, 0), Cd(2, 1), Cd(8, 2), Cd(10, 0), Cd(12, 3));
  SetHand(CHd, Cd(3, 2), Cd(6, 2), Cd(9, 2), Cd(11, 2), Cd(13, 2));
  Showdown(0);
  If (Result <> 2) Or (LastEnd <> SN_LOSE) Then Bad('main perdante');
  { memes hauteurs : egalite }
  Phase := 2;
  SetHand(PH, Cd(14, 0), Cd(13, 1), Cd(11, 2), Cd(9, 0), Cd(4, 3));
  SetHand(CHd, Cd(14, 1), Cd(13, 2), Cd(11, 3), Cd(9, 1), Cd(4, 0));
  Showdown(0);
  If (Result <> 0) Or (LastEnd <> SN_TIE) Then Bad('egalite');
  Verdict('reglages (POKER.INI) et sons de fin de donne (fanfare, gagne, perdu, egalite)');

  ComLog('POKER /TEST : ' + IStr(TOk) + '/' + IStr(TN) + ' essais reussis');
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
  Fl, H0, H1, H2, H3, Sw, Sh, Fw, Fh, M, K, E, X, Y, Dis : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LMsg := ''; Bet := 50; Phase := 0;
  Frame := 0; Client := 0;
  SelC := 0; CurShow := 0; AnimT := AnimEnd; Demo := 0; DemoT := 0; DemoPlanned := 0; Modal := 0; TestMode := 0;
  DenyN := 0; LastEnd := -1; NRaise := 0; NFold := 0; NShow := 0; NDeal := 0;
  SoundOn := 1; MdmFn := 0; LiveEnd := 0; LiveTicks := 0; LivePend := 0; LiveMin := 0; LiveCur := 0;
  LiveLen := 0; LivePeak := 0; LivePlays := 0;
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
  If Demo <> 0 Then CurShow := 1;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  LoadFont;
  Dummy := WinRegisterClass(Hab, Z('POKER'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('POKER'), Z2('Poker'), 0, 0, 0, LongInt(@Client));
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Partie');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouvelle partie' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_ACT, '~Distribuer / action' + Chr(9) + 'Espace');
  MItem(MIS_TEXT, 0, CM_RAISE, '~Relancer' + Chr(9) + 'R');
  MItem(MIS_TEXT, 0, CM_FOLD, 'Se ~coucher' + Chr(9) + 'C');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_BET10, 'Mise de 10 $');
  MItem(MIS_TEXT, 0, CM_BET25, 'Mise de 25 $');
  MItem(MIS_TEXT, MIA_CHECKED, CM_BET50, 'Mise de 50 $');
  MItem(MIS_TEXT, 0, CM_BET100, 'Mise de 100 $');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + Chr(130) + 'm~onstration' + Chr(9) + 'D');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Sons');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose(H1, 14);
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
  MItem(MIS_TEXT, 0, CM_HANDS, 'C~ombinaisons');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Commandes');
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos du Poker');
  MenuClose(H2, 4);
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
