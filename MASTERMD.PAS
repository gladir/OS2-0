{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025 (prototype), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MASTERMD - Maitre du code, jeu de code secret de couleurs
                (genre Mastermind) pour le Presentation Manager d'OS2-Zero
                (dossier Jeux du bureau), d'apres le prototype MASTERMD.PAS
                du depot 7iles.
}

Program MASTERMD;

{$R-,S-,I-}

{ Compilation : OS2PC MASTERMD.PAS   (produit MASTERMD.EXE)

  Porte du prototype MASTERMD.PAS du depot 7iles (Turbo Pascal et BGI en
  640 x 480, clavier seulement, ecran de titre) vers Presentation Manager :
  fenetre avec les menus et l'apparence d'OS/2 Warp 3, plateau en bois
  avec les rangees d'essais, pions de couleur en relief, fiches de reponse
  noires et blanches, code cache sous un cache qui glisse a la fin, palette
  des couleurs, panneaux gris en relief, boutons et barre d'etat. L'image
  est faite en memoire et recopiee par GpiDrawBits (seul ce qui change est
  recopie : rien ne scintille).

  Regles (celles du prototype) : l'ordinateur cache un code de 4 pions
  parmi 6 couleurs (les couleurs peuvent se repeter). On propose des
  essais ; chaque essai recoit une fiche : une fiche noire par pion de la
  bonne couleur a la bonne place, une fiche blanche par pion de la bonne
  couleur mais mal place (chaque pion du code ne compte qu'une fois : avec
  les repetitions, les blanches sont le nombre de couleurs communes moins
  les noires). On gagne en trouvant le code avant la fin des essais (10).
  Le prototype calculait deja les fiches correctement (marquage des pions
  utilises) : /TEST compare son calcul au calcul par comptage du jeu sur
  des centaines de milliers de paires de codes.

  Ce qui est corrige du prototype : la rangee gagnante disparaissait de
  l'ecran a la victoire (elle n'etait dessinee que pendant la partie) ;
  les numeros de rangee etaient faits par Chr(Ord('1') + n), si bien que
  la 10e rangee s'affichait ":" ; Retour arriere sur le dernier trou rempli
  effacait le pion precedent et laissait le dernier ; les accents etaient
  en Latin-1 (illisibles avec la police du BGI et sous OS/2) ; Randomize a
  chaque partie, aucune graine pour rejouer un code ; la boucle principale
  tournait sans fin avec Delay ; Echap a l'ecran de titre quittait sans
  fermer le mode graphique ; le nom "MASTERMIND" (une marque de jeu de
  societe) est remplace par "Maitre du code".

  Ce qui s'ajoute :
  - options : 4 ou 5 trous, 6 ou 8 couleurs, repetitions permises ou non,
    trous vides permis (le vide compte alors comme une couleur de plus),
    8, 10 ou 12 essais ; chiffres sur les pions (pour les daltoniens) ;
  - saisie a la souris : clic sur une couleur de la palette puis sur un
    trou, ou glisser une couleur de la palette (ou un pion de la rangee)
    vers un trou ; un pion glisse hors de la rangee est enleve ; bouton 2
    sur un trou : l'enlever ; au clavier : 1 a 8 (0 : vide), fleches
    gauche et droite (trou), haut et bas (changer la couleur du trou),
    Espace (poser la couleur choisie), Retour arriere, Suppr, Entree ;
  - mode inverse : l'ordinateur devine VOTRE code. Vous composez le code
    (ou H : au hasard) ; les fiches sont calculees par le jeu, ou donnees
    par vous (menu Jeu -> Fiches donnees par vous : N ajoute une noire,
    B une blanche, ou les boutons + et -) et verifiees contre votre code ;
    Entree sans code : code garde en tete (fiches non verifiees ; si plus
    aucun code ne correspond, l'ordinateur le dit et Ctrl+Z corrige la
    derniere fiche) ;
  - indice (I) : un code encore possible d'apres les fiches, et le nombre
    de codes possibles (l'indice retire le trophee d'or et divise le
    pointage) ; annulation (Ctrl+Z) de la saisie de la rangee, et en mode
    inverse des fiches donnees ; chronometre (arrete pendant les menus et
    les boites de message) ; abandon (le code est montre) ;
  - statistiques de la seance (F3) ; pointage, record et trophees par
    GAMERS.DLL (or : trouve en peu d'essais sans indice ; argent ; bronze) ;
  - bruitages (MDM.DLL ; le jeu est muet sans elle), barre d'etat.

  Methode de l'ordinateur : un code est un nombre ecrit en base A (A =
  couleurs, plus le vide s'il est permis), de 1296 (4 trous, 6 couleurs)
  a 59 049 codes (5 trous, 8 couleurs et le vide) ; les chiffres et les
  comptes de couleurs de chaque code sont precalcules. Les codes encore
  possibles sont ceux qui donnent les memes fiches que tous les essais
  deja joues. L'essai suivant est choisi comme dans la methode de Knuth
  (1977) : pour chaque essai candidat, on partage les codes possibles
  selon la fiche qu'il recevrait, et on garde l'essai dont la plus grosse
  part est la plus petite (a egalite, un essai encore possible, puis le
  plus petit). Premier essai : 1122 (11223 a 5 trous ; 1234 sans
  repetition). Avec 4 trous et 6 couleurs, tous les codes sont essayes
  comme candidats : c'est exactement l'algorithme de Knuth, qui trouve
  toujours en 5 essais au plus (4,476 en moyenne). Pour les grands jeux,
  le travail est borne (600 000 fiches par coup) : les candidats sont un
  echantillon des codes possibles et des autres codes. Le calcul est
  decoupe en tranches a la minuterie (le bureau n'est jamais bloque) et
  le deuxieme essai, qui ne depend que de la premiere fiche, est garde.

  Commandes : souris (ci-dessus), boutons Valider, Effacer, Annuler,
  Indice ; Entree (valider), I (indice), H (code au hasard, mode
  inverse), N et B (fiche, mode inverse), Ctrl+Z (annuler), F2 (nouvelle
  partie), F3 (statistiques), F1 (regles).
  Parametres : /SEED:n ; /AUTO (demonstration : l'ordinateur cherche un
  code au hasard, partie apres partie) ; /NOSOUND ; /TEST (essais sans
  fenetre, resultats sur le port serie COM1 : fiches de cas choisis avec
  repetitions et vides, comparaison au calcul du prototype, nombre de
  codes, tirage du code, solveur sur des echantillons de chaque reglage,
  deroulement des parties normales et inverses, GAMERS.DLL). }

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_HOME = $14; VK_END = $13;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  { commandes }
  CM_NEW = 101; CM_VALID = 102; CM_CLEAR = 103; CM_UNDO = 104; CM_HINT = 105; CM_GIVEUP = 106; CM_STATS = 107;
  CM_QUIT = 108; CM_RANDCODE = 109;
  CM_NORMAL = 201; CM_REVERSE = 202; CM_FBAUTO = 203; CM_FBMAN = 204; CM_DEMO = 205;
  CM_H4 = 301; CM_H5 = 302; CM_C6 = 303; CM_C8 = 304; CM_REP = 305; CM_BLK = 306; CM_T8 = 307; CM_T10 = 308;
  CM_T12 = 309; CM_DIGITS = 310; CM_SOUND = 311;
  CM_RULES = 401; CM_KEYS = 402; CM_METHOD = 403; CM_ABOUT = 404;
  { image : BW x BH recopiee en (OX, OY) dans la fenetre }
  BW = 608; BH = 372; OX = 8; OY = 8;
  CWant = 624; CHWant = 436;
  BtnY = 386; BtnW = 148; BtnH = 24;
  { plateau }
  BdX1 = 4; BdY1 = 4; BdX2 = 252; BdY2 = 367; CodeY = 30;
  { panneaux de droite }
  PnX1 = 260; PnX2 = 603;
  PalY1 = 6; PalY2 = 84; PalPegY = 44;
  InY1 = 90; InY2 = 222;
  LgY1 = 228; LgY2 = 268;
  BnY1 = 274; BnY2 = 366;
  { boutons de la fiche (mode inverse) dans le panneau du bas }
  FbBY1 = 300; FbBY2 = 322; FbBMx = 276; FbBPx = 452; FbBSz = 20;
  { etats }
  S_EDIT = 0; S_SETCODE = 1; S_THINK = 2; S_PLACE = 3; S_FICHE = 4; S_PINS = 5; S_OVER = 6;
  TF_PLAY = 0; TF_HINT = 1;
  R_NONE = 0; R_FOUND = 1; R_FAILED = 2; R_GIVEUP = 3; R_LIAR = 4;
  { solveur }
  MaxCodes = 59049; MaxRows = 12; TkBudget = 600000; TickWork = 25000;
  { couleurs de l'image : 0..15 bois }
  C_WHITE = 16; C_BLACK = 17; C_GRAY = 18; C_DKGRAY = 19; C_LTGRAY = 20; C_BLUE = 21; C_RED = 22; C_GREEN = 23;
  C_HOLE = 24; C_HOLE2 = 25; C_CURSOR = 26; C_SEL = 27; C_CACHE = 28; C_CACHE2 = 29; C_CACHE3 = 30; C_GOLD = 31;
  C_GOLD2 = 32; C_SHADOW = 33; C_LABEL = 34; C_DIM = 35; C_SILVER = 36; C_BRONZE = 37; C_BAR = 38; C_FIELD = 39;
  C_PEG = 48;                     { 48 + groupe * 8 + nuance : groupes 0..7 couleurs, 8 fiche noire, 9 fiche blanche }
  SndRate = 11025;
  PegRgb : Array[0..9] Of LongInt = ($E02828, $28B43C, $2850E6, $F5DC1E, $B43CC8, $1EC8D2, $F0F0F0, $3A3A3A,
                                     $242424, $F8F8F8);
  { chiffre sur le pion : sombre sur les couleurs claires }
  DigDark : Array[0..7] Of LongInt = (0, 1, 0, 1, 0, 1, 1, 0);
  GameName = 'Ma'#140'tre du code';

Type
  PByte = ^Byte;
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps : LongInt;
  Fb, Prv, Back : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  { espace des codes }
  NH, NC, Rep, Blk, Al, Lo, Total : LongInt;
  Dig : Array[0..MaxCodes * 5 + 4] Of Byte;
  Cnt : Array[0..MaxCodes * 9 + 8] Of Byte;
  Valid, InS : Array[0..MaxCodes - 1] Of Byte;
  SL, Pool : Array[0..MaxCodes - 1] Of LongInt;
  SN, NPool, NRows : LongInt;
  RowCode, RowFb : Array[0..MaxRows - 1] Of LongInt;
  Cache2 : Array[0..63] Of LongInt;
  Hist : Array[0..63] Of LongInt;
  TkPhase, TkI, TkCons, TkFull, TkBest, TkBestMax, TkBestIn, TkResult, TkEvals : LongInt;
  { options }
  Mode, Demo, ManFb, OptH, OptC, OptRep, OptBlk, OptT, Digits, SoundOn, SpaceDirty : LongInt;
  { partie }
  State, StT, GameRes, ThinkFor, Hints, Started, GameMs, LastMs, LastSec : LongInt;
  Secret : Array[0..4] Of LongInt;
  SecKnown : LongInt;
  RowSym : Array[0..MaxRows - 1, 0..4] Of LongInt;
  RowB, RowW : Array[0..MaxRows - 1] Of LongInt;
  Cur : Array[0..4] Of LongInt;
  CurPos, GivB, GivW, PlaceN, PinN, PendIdx, CacheOff, SelSym, LastScore, LastMedal : LongInt;
  UnCur : Array[0..63, 0..4] Of LongInt;
  UnPos : Array[0..63] Of LongInt;
  UnN : LongInt;
  DragOn, DragSym, DragFrom, DragX, DragY, DownX, DownY, Moved : LongInt;
  { fenetre }
  TestMode, Seed, Modal, MenuUp, MenuStale, WasActive, Dirty, BackDirty, LastBtn : LongInt;
  Msg, LastMsg : String;
  { statistiques de la seance }
  StGames, StWins, StLoss, StTries, StBestT, StBestMs, StRGames, StRFound, StRTries, StRBeat, StHints : LongInt;
  StDist : Array[0..MaxRows] Of LongInt;
  { GAMERS.DLL }
  GmMod, FnGmStart, FnGmEnd, FnGmAward, FnGmBest, FnGmPlayer, GmId, Best, Reported : LongInt;
  PlayerNm : String;
  FailBuf : Array[0..63] Of Byte;
  { pions precalcules : nuance de chaque point (255 : hors du pion) }
  ShAll : Array[0..4 * 33 * 33 - 1] Of Byte;   { rayons 10, 13, 4 et 12 }
  { bruitages }
  SndBuf : Array[0..29999] Of Byte;
  SndOfs, SndLen, SndPri : Array[0..15] Of LongInt;
  NSndBuf, SndPrio, SndCur, SndEnd, MdmFn : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  LBuf : Array[0..4095] Of Byte;
  LLen : LongInt;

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
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Two(V : LongInt) : String;
Begin
  If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
End;

{ duree en minutes et secondes : 1:05 }
Function TimeStr(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  TimeStr := IStr(S Div 60) + ':' + Two(S Mod 60);
End;

{ nombre avec espaces entre les milliers }
Function NStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(Abs(V)); R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If V < 0 Then R := '-' + R;
  NStr := R;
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

{ millisecondes du jour (horloge du systeme) }
Function NowMs : LongInt;
Var T : Array[0..15] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@T));
  NowMs := ((T[0] * 60 + T[1]) * 60 + T[2]) * 1000 + T[3] * 10;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Modal := 1;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Modal := 0;
  LastMs := 0;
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
  LastMs := 0;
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
{ Espace des codes et fiches                                            }
{ ==================================================================== }

{ un code est un nombre en base Al (Al = couleurs + vide) ; Dig : les
  symboles de chaque trou (0 : vide, 1..NC : couleurs) ; Cnt : le nombre
  de pions de chaque symbole ; Valid : le code respecte la regle des
  repetitions }
Procedure BuildSpace;
Var I, P, V, S, K, Ok : LongInt;
Begin
  NH := OptH; NC := OptC; Rep := OptRep; Blk := OptBlk;
  Al := NC + Blk; Lo := 1 - Blk;
  Total := 1;
  For P := 1 To NH Do Total := Total * Al;
  For I := 0 To Total - 1 Do
  Begin
    V := I;
    For K := 0 To 8 Do Cnt[I * 9 + K] := 0;
    For P := 4 DownTo NH Do Dig[I * 5 + P] := 0;
    For P := NH - 1 DownTo 0 Do
    Begin
      S := V Mod Al + Lo; V := V Div Al;
      Dig[I * 5 + P] := S;
      Cnt[I * 9 + S] := Cnt[I * 9 + S] + 1;
    End;
    Ok := 1;
    If Rep = 0 Then
      For K := 0 To 8 Do
        If Cnt[I * 9 + K] > 1 Then Ok := 0;
    Valid[I] := Ok;
  End;
  For K := 0 To 63 Do Cache2[K] := -1;
  SpaceDirty := 0;
End;

{ fiche de l'essai G pour le code S : noires * 8 + blanches.
  Noires : memes symboles aux memes places ; blanches : symboles communs
  (somme des minimums des comptes) moins les noires }
Function Fbk(G, S : LongInt) : LongInt;
Var P, B, T, K, Gb, Sb : LongInt;
Begin
  B := 0; Gb := G * 5; Sb := S * 5;
  For P := 0 To NH - 1 Do
    If Dig[Gb + P] = Dig[Sb + P] Then Inc(B);
  T := 0; Gb := G * 9; Sb := S * 9;
  For K := 0 To 8 Do
    If Cnt[Gb + K] < Cnt[Sb + K] Then T := T + Cnt[Gb + K] Else T := T + Cnt[Sb + K];
  Fbk := B * 8 + T - B;
End;

{ calcul du prototype (pions marques comme utilises), pour /TEST }
Function RefFbk(G, S : LongInt) : LongInt;
Var I, J, B, W : LongInt; SU, GU : Array[0..4] Of LongInt;
Begin
  B := 0; W := 0;
  For I := 0 To NH - 1 Do
  Begin
    SU[I] := 0; GU[I] := 0;
  End;
  For I := 0 To NH - 1 Do
    If Dig[G * 5 + I] = Dig[S * 5 + I] Then
    Begin
      Inc(B); SU[I] := 1; GU[I] := 1;
    End;
  For I := 0 To NH - 1 Do
    If GU[I] = 0 Then
      For J := 0 To NH - 1 Do
        If (SU[J] = 0) And (Dig[G * 5 + I] = Dig[S * 5 + J]) Then
        Begin
          Inc(W); SU[J] := 1;
          Break;
        End;
  RefFbk := B * 8 + W;
End;

{ numero du code forme des symboles des trous (vide : 0) }
Function CodeOf(S0, S1, S2, S3, S4 : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := S0 - Lo;
  I := I * Al + S1 - Lo;
  I := I * Al + S2 - Lo;
  I := I * Al + S3 - Lo;
  If NH = 5 Then I := I * Al + S4 - Lo;
  CodeOf := I;
End;

Function SymFix(S : LongInt) : LongInt;
Begin
  If S < 0 Then SymFix := 0 Else SymFix := S;
End;

Function CodeOfCur : LongInt;
Begin
  CodeOfCur := CodeOf(SymFix(Cur[0]), SymFix(Cur[1]), SymFix(Cur[2]), SymFix(Cur[3]), SymFix(Cur[4]));
End;

{ code ecrit en chiffres : 1122 (0 : vide) }
Function CodeStr(I : LongInt) : String;
Var S : String; P : LongInt;
Begin
  S := '';
  For P := 0 To NH - 1 Do S := S + Chr(48 + Dig[I * 5 + P]);
  CodeStr := S;
End;

{ code donne en chiffres ('1122'), pour /TEST }
Function CodeOfStr(S : String) : LongInt;
Var I, P : LongInt;
Begin
  I := 0;
  For P := 1 To NH Do I := I * Al + Ord(S[P]) - 48 - Lo;
  CodeOfStr := I;
End;

{ premier essai : 1122 (11223 a 5 trous), 1234 sans repetition }
Function FirstGuess : LongInt;
Var P, I, S : LongInt;
Begin
  I := 0;
  For P := 0 To NH - 1 Do
  Begin
    If Rep <> 0 Then S := 1 + P Div 2 Else S := 1 + P;
    I := I * Al + S - Lo;
  End;
  FirstGuess := I;
End;

Function RandomCode : LongInt;
Var I : LongInt;
Begin
  Repeat
    I := Rnd(Total);
  Until Valid[I] <> 0;
  RandomCode := I;
End;

{ ==================================================================== }
{ Solveur (methode de Knuth, travail decoupe en tranches)               }
{ ==================================================================== }

Procedure ThinkStart(Cons : LongInt);
Begin
  TkPhase := 1; TkI := 0; SN := 0; TkCons := Cons; TkResult := -1; TkEvals := 0;
End;

Procedure ThinkDecide;
Var P, K, Q : LongInt;
Begin
  TkPhase := 3;
  If SN = 0 Then
  Begin
    TkResult := -1;
    Exit;
  End;
  If SN = 1 Then
  Begin
    TkResult := SL[0];
    Exit;
  End;
  If TkCons = 0 Then
  Begin
    If NRows = 0 Then
    Begin
      TkResult := FirstGuess;
      Exit;
    End;
    If (NRows = 1) And (RowCode[0] = FirstGuess) And (Cache2[RowFb[0]] >= 0) Then
    Begin
      TkResult := Cache2[RowFb[0]];
      Exit;
    End;
  End;
  P := TkBudget Div SN;
  If P < 2 Then P := 2;
  TkFull := 0; NPool := 0;
  If (TkCons = 0) And (P >= Total) Then TkFull := 1
  Else If TkCons <> 0 Then
  Begin
    If SN <= P Then
      For K := 0 To SN - 1 Do
      Begin
        Pool[NPool] := SL[K]; Inc(NPool);
      End
    Else
      For K := 0 To P - 1 Do
      Begin
        Pool[NPool] := SL[Rnd(SN)]; Inc(NPool);
      End;
  End
  Else
  Begin
    Q := P Div 2;
    If SN <= Q Then
      For K := 0 To SN - 1 Do
      Begin
        Pool[NPool] := SL[K]; Inc(NPool);
      End
    Else
      For K := 0 To Q - 1 Do
      Begin
        Pool[NPool] := SL[Rnd(SN)]; Inc(NPool);
      End;
    While NPool < P Do
    Begin
      Pool[NPool] := Rnd(Total); Inc(NPool);
    End;
  End;
  TkPhase := 2; TkI := 0; TkBest := -1; TkBestMax := 2147483647; TkBestIn := 0;
End;

{ plus grosse part des codes possibles selon la fiche que recevrait G ;
  le calcul s'arrete des qu'elle depasse Lim }
Function MaxPart(G, Lim : LongInt) : LongInt;
Var Gd, Gc, Gn : Array[0..4] Of LongInt;
    NG, P, K, S, B, T, Sb, F, M, C, J : LongInt;
Begin
  For K := 0 To 47 Do Hist[K] := 0;
  NG := 0;
  For P := 0 To 4 Do Gd[P] := Dig[G * 5 + P];
  For K := 0 To 8 Do
    If Cnt[G * 9 + K] > 0 Then
    Begin
      Gc[NG] := K; Gn[NG] := Cnt[G * 9 + K]; Inc(NG);
    End;
  M := 0;
  For J := 0 To SN - 1 Do
  Begin
    S := SL[J];
    Sb := S * 5; B := 0;
    For P := 0 To NH - 1 Do
      If Dig[Sb + P] = Gd[P] Then Inc(B);
    Sb := S * 9; T := 0;
    For K := 0 To NG - 1 Do
    Begin
      C := Cnt[Sb + Gc[K]];
      If C < Gn[K] Then T := T + C Else T := T + Gn[K];
    End;
    F := B * 8 + T - B;
    Inc(Hist[F]);
    If Hist[F] > M Then
    Begin
      M := Hist[F];
      If M > Lim Then
      Begin
        MaxPart := M;
        Exit;
      End;
    End;
  End;
  MaxPart := M;
End;

{ avance la reflexion d'environ Work fiches calculees }
Procedure ThinkStep(Work : LongInt);
Var R, Ok, G, M, InG : LongInt;
Begin
  While (Work > 0) And (TkPhase = 1) Do
  Begin
    If Valid[TkI] <> 0 Then
    Begin
      Ok := 1; R := 0;
      While (Ok <> 0) And (R < NRows) Do
      Begin
        If Fbk(RowCode[R], TkI) <> RowFb[R] Then Ok := 0;
        Inc(R);
      End;
      Work := Work - R - 1;
      If Ok <> 0 Then
      Begin
        SL[SN] := TkI; Inc(SN);
      End;
      InS[TkI] := Ok;
    End
    Else
    Begin
      InS[TkI] := 0;
      Dec(Work);
    End;
    Inc(TkI);
    If TkI >= Total Then ThinkDecide;
  End;
  While (Work > 0) And (TkPhase = 2) Do
  Begin
    If TkFull <> 0 Then G := TkI Else G := Pool[TkI];
    InG := InS[G];
    M := MaxPart(G, TkBestMax);
    Work := Work - SN; TkEvals := TkEvals + SN;
    If (M < TkBestMax) Or ((M = TkBestMax) And (InG > TkBestIn)) Then
    Begin
      TkBest := G; TkBestMax := M; TkBestIn := InG;
    End;
    Inc(TkI);
    If ((TkFull <> 0) And (TkI >= Total)) Or ((TkFull = 0) And (TkI >= NPool)) Then
    Begin
      TkResult := TkBest; TkPhase := 3;
      If (TkCons = 0) And (NRows = 1) And (RowCode[0] = FirstGuess) Then Cache2[RowFb[0]] := TkBest;
    End;
  End;
End;

{ avancement de la reflexion, en millemes }
Function ThinkProgress : LongInt;
Begin
  If TkPhase = 1 Then ThinkProgress := TkI * 300 Div MaxI(1, Total)
  Else If TkPhase = 2 Then
  Begin
    If TkFull <> 0 Then ThinkProgress := 300 + TkI * 700 Div MaxI(1, Total)
    Else ThinkProgress := 300 + TkI * 700 Div MaxI(1, NPool);
  End
  Else ThinkProgress := 1000;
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

Function Mix(C1, C2, N, D : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  R := ((C1 Shr 16) And 255) + (((C2 Shr 16) And 255) - ((C1 Shr 16) And 255)) * N Div D;
  G := ((C1 Shr 8) And 255) + (((C2 Shr 8) And 255) - ((C1 Shr 8) And 255)) * N Div D;
  B := (C1 And 255) + ((C2 And 255) - (C1 And 255)) * N Div D;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

{ nuances d'un pion de rayon R eclaire en haut a gauche (0 sombre .. 7 reflet) }
Procedure MakeShade(Base, R : LongInt);
Var X, Y, D2, Hx, Hy, S, Dh : LongInt;
Begin
  For Y := 0 To 32 Do
    For X := 0 To 32 Do ShAll[Base + Y * 33 + X] := 255;
  Hx := -R Div 3; Hy := -R Div 3;
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D2 := X * X + Y * Y;
      If D2 <= R * R + R Then
      Begin
        Dh := ISqrt(((X - Hx) * (X - Hx) + (Y - Hy) * (Y - Hy)) * 64) * 8 Div (R * 12);
        S := 7 - Dh;
        If S < 0 Then S := 0;
        If S > 7 Then S := 7;
        If D2 > (R - 1) * (R - 1) Then S := MaxI(0, S - 2);
        ShAll[Base + (Y + 16) * 33 + X + 16] := S;
      End;
    End;
End;

Procedure InitPal;
Var I, K, C : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  { bois : du plus sombre au plus clair }
  For I := 0 To 15 Do SetPal(I, Mix($3C1E0A, $D29A5A, I, 15));
  SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $000000); SetPal(C_GRAY, $CCCCCC); SetPal(C_DKGRAY, $808080);
  SetPal(C_LTGRAY, $E4E4E4); SetPal(C_BLUE, $000080); SetPal(C_RED, $C00000); SetPal(C_GREEN, $007800);
  SetPal(C_HOLE, $1E0E04); SetPal(C_HOLE2, $3A200C); SetPal(C_CURSOR, $FFFF00); SetPal(C_SEL, $0000C0);
  SetPal(C_CACHE, $282C30); SetPal(C_CACHE2, $50585E); SetPal(C_CACHE3, $8C969E); SetPal(C_GOLD, $F0C030);
  SetPal(C_GOLD2, $9C7418); SetPal(C_SHADOW, $24120A); SetPal(C_LABEL, $FFF0C8); SetPal(C_DIM, $5A5A5A);
  SetPal(C_SILVER, $B8C0C8); SetPal(C_BRONZE, $C07838); SetPal(C_BAR, $0050C8); SetPal(C_FIELD, $F4F4F4);
  For K := 0 To 9 Do
  Begin
    C := PegRgb[K];
    For I := 0 To 7 Do
      If I <= 5 Then SetPal(C_PEG + K * 8 + I, Mix(Mix(C, $000000, 6, 10), C, I, 5))
      Else SetPal(C_PEG + K * 8 + I, Mix(C, $FFFFFF, (I - 5) * 3, 10));
  End;
  MakeShade(0, 10); MakeShade(1089, 13); MakeShade(2178, 4); MakeShade(3267, 12);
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

{ cadre en relief : clair en haut a gauche, sombre en bas a droite }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  Rect(X1, Y1, X2, Y1, Lt); Rect(X1, Y1, X1, Y2, Lt);
  Rect(X1, Y2, X2, Y2, Dk); Rect(X2, Y1, X2, Y2, Dk);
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

Procedure Ring(Cx, Cy, R, T, C : LongInt);
Var X, Y, D2 : LongInt;
Begin
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      D2 := X * X + Y * Y;
      If (D2 <= R * R + R) And (D2 > (R - T) * (R - T) + (R - T)) Then Pix(Cx + X, Cy + Y, C);
    End;
End;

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

{ texte centre en Cx, avec ombre (Sh >= 0) }
Procedure FbMid(Cx, Y : LongInt; S : String; C, Sh, Sc : LongInt);
Var X : LongInt;
Begin
  X := Cx - Length(S) * 4 * Sc;
  If Sh >= 0 Then FbText(X + Sc, Y + Sc, S, Sh, Sc);
  FbText(X, Y, S, C, Sc);
End;

{ panneau gris en relief, avec un titre }
Procedure Panel(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  Rect(X1, Y1, X2, Y2, C_GRAY);
  Bevel(X1, Y1, X2, Y2, C_WHITE, C_DKGRAY);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_LTGRAY, C_DIM);
  If T <> '' Then FbText(X1 + 8, Y1 + 4, T, C_BLUE, 1);
End;

{ ==================================================================== }
{ Plateau : bois, trous, pions et fiches                                }
{ ==================================================================== }

Function HoleX(P : LongInt) : LongInt;
Begin
  HoleX := 60 + (5 - OptH) * 15 + P * 30;
End;

Function Pitch : LongInt;
Begin
  Pitch := MinI(36, 300 Div OptT);
End;

Function RowY(R : LongInt) : LongInt;
Begin
  RowY := 356 - Pitch Div 2 - R * Pitch;
End;

{ position de la fiche K d'une rangee centree en Y }
Procedure PinPos(K, Y : LongInt; Var Px, Py : LongInt);
Begin
  If OptH = 4 Then
  Begin
    Px := 216 + (K Mod 2) * 16; Py := Y - 7 + (K Div 2) * 14;
  End
  Else If K < 3 Then
  Begin
    Px := 209 + K * 15; Py := Y - 7;
  End
  Else
  Begin
    Px := 216 + (K - 3) * 15; Py := Y + 7;
  End;
End;

Function Tri(V, P : LongInt) : LongInt;
Begin
  V := V Mod (2 * P);
  If V < P Then Tri := V Else Tri := 2 * P - V;
End;

{ veinure du bois : fil vertical ondule }
Function WoodShade(X, Y : LongInt) : LongInt;
Var U, D, S : LongInt;
Begin
  U := X * 4 + Tri(Y + 1000, 157) Div 5 + Tri(Y + X Div 3 + 1040, 61) Div 10;
  D := U Mod 41;
  If D < 3 Then S := 5 Else If D < 6 Then S := 7 Else If D < 20 Then S := 9 Else S := 10;
  S := S + ((X * 7 + Y * 13 + (X * Y) Mod 7) Mod 3) - 1;
  WoodShade := S;
End;

{ trou grave dans le bois }
Procedure Hole(Cx, Cy, R : LongInt);
Var X, Y, D2, S : LongInt;
Begin
  For Y := -R - 1 To R + 1 Do
    For X := -R - 1 To R + 1 Do
    Begin
      D2 := X * X + Y * Y;
      If D2 <= R * R + R Then
      Begin
        If X + Y < -R Then S := C_HOLE2 Else S := C_HOLE;
        Pix(Cx + X, Cy + Y, S);
      End
      Else If D2 <= (R + 1) * (R + 1) + R + 1 Then
      Begin
        If X + Y > 0 Then Pix(Cx + X, Cy + Y, 14) Else Pix(Cx + X, Cy + Y, 2);
      End;
    End;
End;

{ pion de rayon R (10, 13, 4 ou 12) du groupe G, ombre de couleur Shc }
Procedure PaintShaded(Cx, Cy, R, G, Shc : LongInt);
Var X, Y, S, Off, Base, D : LongInt;
Begin
  If R = 10 Then Off := 0 Else If R = 13 Then Off := 1089 Else If R = 4 Then Off := 2178 Else Off := 3267;
  Base := C_PEG + G * 8;
  If R >= 12 Then D := 3 Else If R >= 10 Then D := 2 Else D := 1;
  If Shc >= 0 Then Disc(Cx + D, Cy + D, R, Shc);
  For Y := -R To R Do
    For X := -R To R Do
    Begin
      S := ShAll[Off + (Y + 16) * 33 + X + 16];
      If S <> 255 Then Pix(Cx + X, Cy + Y, Base + S);
    End;
End;

{ pion de couleur Sym (1..8) ; 0 : vide (rien), avec le chiffre si demande }
Procedure PaintPeg(Cx, Cy, R, Sym, Shc : LongInt);
Var C : LongInt;
Begin
  If (Sym < 1) Or (Sym > 8) Then Exit;
  PaintShaded(Cx, Cy, R, Sym - 1, Shc);
  If Digits <> 0 Then
  Begin
    If DigDark[Sym - 1] <> 0 Then C := C_BLACK Else C := C_WHITE;
    FbMid(Cx, Cy - 8, IStr(Sym), C, -1, 1);
  End;
End;

{ fiches d'une rangee : B noires puis W blanches (N au plus montrees) }
Procedure PaintPins(Y, B, W, N : LongInt);
Var K, Px, Py : LongInt;
Begin
  For K := 0 To MinI(B + W, N) - 1 Do
  Begin
    PinPos(K, Y, Px, Py);
    If K < B Then PaintShaded(Px, Py, 4, 8, C_SHADOW) Else PaintShaded(Px, Py, 4, 9, C_SHADOW);
  End;
End;

{ elements de la palette : couleurs 1..NC, puis le vide s'il est permis }
Function PalCount : LongInt;
Begin
  PalCount := OptC + OptBlk;
End;

Function PalSym(K : LongInt) : LongInt;
Begin
  If K < OptC Then PalSym := K + 1 Else PalSym := 0;
End;

Function PalX(K : LongInt) : LongInt;
Begin
  PalX := 284 + K * 36;
End;

Function PalIndex(Sym : LongInt) : LongInt;
Begin
  If Sym = 0 Then PalIndex := OptC Else PalIndex := Sym - 1;
End;

{ fond fixe : plateau en bois avec ses trous, panneaux, palette, legende }
Procedure RenderBack;
Var X, Y, R, P, K, Px, Py, S, Cx : LongInt; T : String;
Begin
  FillChar(Fb, SizeOf(Fb), C_GRAY);
  { ombre et bois du plateau }
  Rect(BdX1 + 4, BdY1 + 4, BdX2 + 3, BdY2 + 3, C_DKGRAY);
  For Y := BdY1 To BdY2 Do
    For X := BdX1 To BdX2 Do
    Begin
      S := WoodShade(X, Y);
      If (X - BdX1 < 3) Or (Y - BdY1 < 3) Then S := S + 3
      Else If (BdX2 - X < 3) Or (BdY2 - Y < 3) Then S := S - 4;
      If S < 0 Then S := 0;
      If S > 15 Then S := 15;
      Fb[(BH - 1 - Y) * BW + X] := S;
    End;
  Frame2(BdX1, BdY1, BdX2, BdY2, 1);
  { rainure sous la rangee du code }
  Rect(BdX1 + 6, 52, BdX2 - 6, 52, 2); Rect(BdX1 + 6, 53, BdX2 - 6, 53, 13);
  { trous du code }
  For P := 0 To OptH - 1 Do Hole(HoleX(P), CodeY, 7);
  { rangees d'essais }
  For R := 0 To OptT - 1 Do
  Begin
    Y := RowY(R);
    For P := 0 To OptH - 1 Do Hole(HoleX(P), Y, 6);
    For K := 0 To OptH - 1 Do
    Begin
      PinPos(K, Y, Px, Py);
      Hole(Px, Py, 2);
    End;
    T := IStr(R + 1);
    FbText(31 - Length(T) * 8 + 1, Y - 7, T, C_SHADOW, 1);
    FbText(31 - Length(T) * 8, Y - 8, T, C_LABEL, 1);
    If R > 0 Then Rect(BdX1 + 10, Y + Pitch Div 2, BdX2 - 10, Y + Pitch Div 2, 7);
  End;
  { palette }
  Panel(PnX1, PalY1, PnX2, PalY2, 'Couleurs');
  For K := 0 To PalCount - 1 Do
  Begin
    Cx := PalX(K);
    If PalSym(K) = 0 Then
    Begin
      Disc(Cx + 1, PalPegY + 1, 11, C_DKGRAY);
      Disc(Cx, PalPegY, 11, C_HOLE);
      Ring(Cx, PalPegY, 12, 1, C_DIM);
      FbMid(Cx, PalPegY + 17, '0', C_BLACK, -1, 1);
    End
    Else
    Begin
      PaintPeg(Cx, PalPegY, 13, PalSym(K), C_DKGRAY);
      FbMid(Cx, PalPegY + 17, IStr(K + 1), C_BLACK, -1, 1);
    End;
  End;
  { panneaux }
  Panel(PnX1, InY1, PnX2, InY2, '');
  Panel(PnX1, LgY1, PnX2, LgY2, '');
  PaintShaded(PnX1 + 16, LgY1 + 12, 4, 8, C_DKGRAY);
  FbText(PnX1 + 28, LgY1 + 4, 'Noire : bonne couleur, bien plac' + #130 + 'e', C_BLACK, 1);
  PaintShaded(PnX1 + 16, LgY1 + 29, 4, 9, C_DKGRAY);
  FbText(PnX1 + 28, LgY1 + 21, 'Blanche : bonne couleur, mal plac' + #130 + 'e', C_BLACK, 1);
  Panel(PnX1, BnY1, PnX2, BnY2, '');
  Move(Fb, Back, SizeOf(Fb));
  BackDirty := 0;
End;

{ ==================================================================== }
{ Scene                                                                 }
{ ==================================================================== }

Function Human : Boolean;
Begin
  Human := (Demo = 0) And ((State = S_EDIT) Or (State = S_SETCODE));
End;

Function CompGuesses : Boolean;
Begin
  CompGuesses := (Demo <> 0) Or (Mode = 1);
End;

{ la rangee qu'on compose : -1 pour la rangee du code }
Function EditRow : LongInt;
Begin
  If State = S_SETCODE Then EditRow := -1 Else EditRow := NRows;
End;

Function EditY : LongInt;
Begin
  If State = S_SETCODE Then EditY := CodeY Else EditY := RowY(NRows);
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

{ trophee d'or, d'argent, de bronze }
Function MedalOf(M : LongInt) : String;
Begin
  If M = 3 Then MedalOf := 'de bronze' Else MedalOf := 'd''' + MedalName(M);
End;

Function Plural(N : LongInt; S : String) : String;
Begin
  If N > 1 Then Plural := IStr(N) + ' ' + S + 's' Else Plural := IStr(N) + ' ' + S;
End;

{ petit bouton dessine dans l'image (fiche du mode inverse) }
Procedure ImgButton(X, Y : LongInt; S : String);
Begin
  Rect(X, Y, X + FbBSz - 1, Y + FbBSz - 1, C_GRAY);
  Bevel(X, Y, X + FbBSz - 1, Y + FbBSz - 1, C_WHITE, C_BLACK);
  Bevel(X + 1, Y + 1, X + FbBSz - 2, Y + FbBSz - 2, C_LTGRAY, C_DKGRAY);
  FbMid(X + FbBSz Div 2, Y + 2, S, C_BLACK, -1, 1);
End;

Procedure DrawInfo;
Var X, Y : LongInt; S : String;
Begin
  X := PnX1 + 10; Y := InY1 + 6;
  If Demo <> 0 Then S := 'D' + #130 + 'monstration : l''ordinateur cherche'
  Else If Mode = 1 Then S := 'Mode inverse : l''ordinateur cherche'
  Else S := 'Vous cherchez le code secret';
  FbText(X, Y, S, C_BLUE, 1);
  S := IStr(OptH) + ' trous, ' + IStr(OptC) + ' couleurs';
  If OptBlk <> 0 Then S := S + ' et le vide';
  FbText(X, Y + 18, S, C_BLACK, 1);
  If OptRep <> 0 Then S := 'R' + #130 + 'p' + #130 + 'titions permises' Else S := 'Sans r' + #130 + 'p' + #130 + 'tition';
  S := S + ' (' + NStr(Total) + ' codes)';
  FbText(X, Y + 36, S, C_BLACK, 1);
  S := 'Essai : ' + IStr(MinI(NRows + 1, OptT)) + ' sur ' + IStr(OptT);
  If (State = S_OVER) Then S := 'Essais jou' + #130 + 's : ' + IStr(NRows) + ' sur ' + IStr(OptT);
  FbText(X, Y + 54, S, C_BLACK, 1);
  S := 'Temps : ' + TimeStr(GameMs);
  If (Mode = 0) And (Demo = 0) Then S := S + '    Indices : ' + IStr(Hints);
  FbText(X, Y + 72, S, C_BLACK, 1);
  If (GmMod <> 0) And (FnGmBest <> 0) Then S := 'Record : ' + NStr(Best) + ' points'
  Else If StBestT > 0 Then S := 'Meilleur : ' + Plural(StBestT, 'essai') + ' en ' + TimeStr(StBestMs)
  Else S := 'Meilleur : -';
  If (Mode = 1) And (Demo = 0) Then
    S := 'Ordinateur : ' + IStr(StRFound) + ' trouv' + #130 + '(s), ' + IStr(StRBeat) + ' battu(s)';
  FbText(X, Y + 90, S, C_DIM, 1);
  If (PlayerNm <> '') And (Mode = 0) And (Demo = 0) Then FbText(X, Y + 108, 'Joueur : ' + Copy(PlayerNm, 1, 30), C_DIM, 1);
End;

Procedure DrawBanner;
Var X, Y, K, P, Cx : LongInt; S : String;
Begin
  X := PnX1 + 10; Y := BnY1 + 5; Cx := (PnX1 + PnX2) Div 2;
  Case State Of
    S_EDIT :
      Begin
        FbText(X, Y, 'Composez votre essai :', C_BLUE, 1);
        FbText(X, Y + 17, 'cliquez une couleur puis un trou, ou', C_BLACK, 1);
        FbText(X, Y + 34, 'glissez-la ; touches 1 ' + #133 + ' ' + IStr(OptC) + ' et fl' + #138 + 'ches.', C_BLACK, 1);
        If OptBlk <> 0 Then S := 'Entr' + #130 + 'e : valider (trou vide permis)'
        Else S := 'Entr' + #130 + 'e : valider l''essai';
        FbText(X, Y + 51, S, C_BLACK, 1);
        FbText(X, Y + 68, 'I : indice    Ctrl+Z : annuler', C_DIM, 1);
      End;
    S_SETCODE :
      Begin
        FbText(X, Y, 'Composez votre code secret', C_BLUE, 1);
        FbText(X, Y + 17, '(rang' + #130 + 'e du haut), puis Entr' + #130 + 'e.', C_BLACK, 1);
        FbText(X, Y + 34, 'H : un code au hasard.', C_BLACK, 1);
        If ManFb <> 0 Then
        Begin
          FbText(X, Y + 51, 'Entr' + #130 + 'e sans code : code gard' + #130, C_BLACK, 1);
          FbText(X, Y + 68, 'en t' + #136 + 'te (fiches non v' + #130 + 'rifi' + #130 + 'es).', C_BLACK, 1);
        End
        Else FbText(X, Y + 51, 'Les fiches seront calcul' + #130 + 'es.', C_BLACK, 1);
      End;
    S_THINK, S_PLACE :
      Begin
        If ThinkFor = TF_HINT Then S := 'Recherche d''un indice...' Else S := 'L''ordinateur r' + #130 + 'fl' + #130 + 'chit...';
        FbText(X, Y, S, C_BLUE, 1);
        If (State = S_THINK) And (TkPhase >= 2) Then
          FbText(X, Y + 17, 'Codes encore possibles : ' + NStr(SN), C_BLACK, 1)
        Else If State = S_PLACE Then
          FbText(X, Y + 17, 'Codes encore possibles : ' + NStr(SN), C_BLACK, 1)
        Else FbText(X, Y + 17, 'Tri des codes possibles...', C_BLACK, 1);
        Rect(X, Y + 42, PnX2 - 12, Y + 56, C_FIELD);
        Bevel(X - 1, Y + 41, PnX2 - 11, Y + 57, C_DKGRAY, C_WHITE);
        If State = S_PLACE Then K := 1000 Else K := ThinkProgress;
        If K > 0 Then Rect(X + 1, Y + 43, X + 1 + (PnX2 - 14 - X) * K Div 1000, Y + 55, C_BAR);
        If State = S_PLACE Then FbText(X, Y + 64, 'Essai ' + IStr(NRows + 1) + ' : ' + CodeStr(PendIdx), C_BLACK, 1);
      End;
    S_FICHE :
      Begin
        FbText(X, Y, 'Votre fiche pour l''essai ' + IStr(NRows + 1) + ' :', C_BLUE, 1);
        ImgButton(FbBMx, FbBY1, '-'); ImgButton(FbBPx, FbBY1, '+');
        ImgButton(FbBMx, FbBY2, '-'); ImgButton(FbBPx, FbBY2, '+');
        PaintShaded(FbBMx + 36, FbBY1 + 10, 4, 8, C_DKGRAY);
        FbText(FbBMx + 50, FbBY1 + 2, Plural(GivB, 'noire') + ' (N)', C_BLACK, 1);
        PaintShaded(FbBMx + 36, FbBY2 + 10, 4, 9, C_DKGRAY);
        FbText(FbBMx + 50, FbBY2 + 2, Plural(GivW, 'blanche') + ' (B)', C_BLACK, 1);
        FbText(X, Y + 68, 'Entr' + #130 + 'e : donner la fiche', C_DIM, 1);
      End;
    S_PINS :
      FbText(X, Y, 'Fiche de l''essai ' + IStr(NRows) + '...', C_BLUE, 1);
    S_OVER :
      Begin
        If Demo <> 0 Then
        Begin
          If GameRes = R_FOUND Then S := 'TROUV' + #144 + ' !' Else S := 'RAT' + #144;
          FbMid(Cx, Y, S, C_GREEN, C_WHITE, 2);
          FbMid(Cx, Y + 40, 'L''ordinateur a trouv' + #130 + ' en ' + Plural(NRows, 'essai') + '.', C_BLACK, -1, 1);
          FbMid(Cx, Y + 60, 'Une touche ou un clic : jouer.', C_DIM, -1, 1);
        End
        Else If Mode = 0 Then
        Begin
          If GameRes = R_FOUND Then
          Begin
            FbMid(Cx, Y, 'BRAVO !', C_GREEN, C_WHITE, 2);
            FbMid(Cx, Y + 34, 'Trouv' + #130 + ' en ' + Plural(NRows, 'essai') + ', ' + TimeStr(GameMs), C_BLACK, -1, 1);
            If LastMedal = 1 Then K := C_GOLD2 Else If LastMedal = 2 Then K := C_DIM Else K := C_BRONZE;
            FbMid(Cx, Y + 51, 'Troph' + #130 + 'e ' + MedalOf(LastMedal) + ' - ' + NStr(LastScore) + ' points', K, -1, 1);
          End
          Else
          Begin
            FbMid(Cx, Y, 'PERDU', C_RED, C_WHITE, 2);
            If GameRes = R_GIVEUP Then S := 'Abandon : le code est montr' + #130 + '.'
            Else S := 'Plus d''essai : le code est montr' + #130 + '.';
            FbMid(Cx, Y + 34, S, C_BLACK, -1, 1);
          End;
          FbMid(Cx, Y + 68, 'F2 : nouvelle partie', C_DIM, -1, 1);
        End
        Else
        Begin
          If GameRes = R_FOUND Then
          Begin
            FbMid(Cx, Y, 'TROUV' + #144 + ' !', C_RED, C_WHITE, 2);
            FbMid(Cx, Y + 34, 'L''ordinateur a trouv' + #130 + ' votre code', C_BLACK, -1, 1);
            FbMid(Cx, Y + 51, 'en ' + Plural(NRows, 'essai') + '.', C_BLACK, -1, 1);
          End
          Else If GameRes = R_FAILED Then
          Begin
            FbMid(Cx, Y, 'GAGN' + #144 + ' !', C_GREEN, C_WHITE, 2);
            FbMid(Cx, Y + 34, 'L''ordinateur n''a pas trouv' + #130, C_BLACK, -1, 1);
            FbMid(Cx, Y + 51, 'en ' + Plural(OptT, 'essai') + '.', C_BLACK, -1, 1);
          End
          Else
          Begin
            FbMid(Cx, Y, 'FICHE FAUSSE', C_RED, C_WHITE, 2);
            FbMid(Cx, Y + 34, 'Aucun code ne donne ces fiches.', C_BLACK, -1, 1);
            FbMid(Cx, Y + 51, 'Ctrl+Z : corriger la derni' + #138 + 're.', C_BLACK, -1, 1);
          End;
          FbMid(Cx, Y + 68, 'F2 : nouvelle partie', C_DIM, -1, 1);
        End;
      End;
  End;
End;

{ le cache du code : plaque sombre qui glisse vers la droite a la fin }
Procedure DrawCache;
Var X1, X2, Y, X, K, Cx : LongInt;
Begin
  X1 := HoleX(0) - 18 + CacheOff; X2 := HoleX(OptH - 1) + 18 + CacheOff;
  If X1 > BdX2 - 4 Then Exit;
  If X2 > BdX2 - 4 Then X2 := BdX2 - 4;
  RRect(X1 + 3, 15, X2 + 3, 50, 5, C_SHADOW);
  RRect(X1, 12, X2, 47, 5, C_CACHE);
  For Y := 14 To 22 Do
    For X := X1 + 3 To X2 - 3 Do
      If (Y < 18) Or ((X + Y) Mod 3 <> 0) Then Pix(X, Y, C_CACHE2);
  Rect(X1 + 4, 13, X2 - 4, 13, C_CACHE3);
  For K := 0 To OptH - 1 Do
  Begin
    Cx := HoleX(K) + CacheOff;
    If Cx + 4 < X2 Then FbText(Cx - 4, CodeY - 7, '?', C_CACHE3, 1);
  End;
End;

Procedure RenderScene;
Var R, P, Y, K, Px, Py, N, Ey, Cx : LongInt;
Begin
  If BackDirty <> 0 Then RenderBack;
  Move(Back, Fb, SizeOf(Fb));
  { essais joues }
  For R := 0 To NRows - 1 Do
  Begin
    Y := RowY(R);
    For P := 0 To OptH - 1 Do PaintPeg(HoleX(P), Y, 10, RowSym[R, P], C_SHADOW);
    N := OptH;
    If (State = S_PINS) And (R = NRows - 1) Then N := PinN;
    PaintPins(Y, RowB[R], RowW[R], N);
  End;
  { rangee en cours }
  If (NRows < OptT) And (State <> S_OVER) And (State <> S_SETCODE) Then
  Begin
    Y := RowY(NRows);
    If State <> S_PINS Then
    Begin
      Frame2(BdX1 + 6, Y - Pitch Div 2 + 1, BdX2 - 6, Y + Pitch Div 2 - 1, C_GOLD);
      Frame2(BdX1 + 7, Y - Pitch Div 2 + 2, BdX2 - 7, Y + Pitch Div 2 - 2, C_GOLD2);
      FbText(31 - Length(IStr(NRows + 1)) * 8, Y - 8, IStr(NRows + 1), C_CURSOR, 1);
      If (State = S_EDIT) Or (State = S_PLACE) Or (State = S_FICHE) Or (State = S_THINK) Then
        For P := 0 To OptH - 1 Do PaintPeg(HoleX(P), Y, 10, Cur[P], C_SHADOW);
      If State = S_FICHE Then PaintPins(Y, GivB, GivW, OptH);
    End;
  End;
  { rangee du code }
  If State = S_SETCODE Then
  Begin
    For P := 0 To OptH - 1 Do PaintPeg(HoleX(P), CodeY, 10, Cur[P], C_SHADOW);
    Frame2(BdX1 + 6, 9, BdX2 - 6, 50, C_GOLD);
    Frame2(BdX1 + 7, 10, BdX2 - 7, 49, C_GOLD2);
  End
  Else If (Mode = 1) And (Demo = 0) Then
  Begin
    If SecKnown <> 0 Then
      For P := 0 To OptH - 1 Do PaintPeg(HoleX(P), CodeY, 10, Secret[P], C_SHADOW)
    Else FbText(HoleX(0) - 8, CodeY - 8, 'code en t' + #136 + 'te', C_LABEL, 1);
  End
  Else
  Begin
    For P := 0 To OptH - 1 Do PaintPeg(HoleX(P), CodeY, 10, Secret[P], C_SHADOW);
    DrawCache;
  End;
  { curseur de saisie }
  If Human And (DragOn = 0) Then
  Begin
    Ey := EditY;
    Ring(HoleX(CurPos), Ey, 14, 2, C_CURSOR);
  End;
  { couleur choisie dans la palette }
  If (Demo = 0) And (SelSym >= 0) And (PalIndex(SelSym) < PalCount) Then
  Begin
    Cx := PalX(PalIndex(SelSym));
    Frame2(Cx - 17, PalPegY - 17, Cx + 17, PalPegY + 15, C_SEL);
    Frame2(Cx - 16, PalPegY - 16, Cx + 16, PalPegY + 14, C_SEL);
  End;
  DrawInfo;
  DrawBanner;
  { pion tenu par la souris }
  If (DragOn <> 0) And (Moved <> 0) Then
  Begin
    If DragSym = 0 Then
    Begin
      Disc(DragX + 3, DragY + 3, 9, C_DKGRAY);
      Disc(DragX, DragY, 9, C_HOLE);
    End
    Else PaintPeg(DragX, DragY, 12, DragSym, C_SHADOW);
  End;
End;

{ ==================================================================== }
{ Bruitages (MDM.DLL)                                                   }
{ ==================================================================== }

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

{ suite de notes : F1 pendant la moitie, puis F2 }
Procedure MakeTwo(N, F1, F2, Ms, Vol : LongInt);
Var K, Len, F, Ph, V, Env : LongInt;
Begin
  Len := SndRate * Ms Div 1000;
  If NSndBuf + Len > SizeOf(SndBuf) Then Exit;
  SndOfs[N] := NSndBuf; SndLen[N] := Len; SndPri[N] := SndPrio;
  Ph := 0;
  For K := 0 To Len - 1 Do
  Begin
    If K < Len Div 3 Then F := F1 Else If K < 2 * Len Div 3 Then F := (F1 + F2) Div 2 Else F := F2;
    Ph := (Ph + F * 65536 Div SndRate) And $FFFF;
    If K < 40 Then Env := K * 255 Div 40 Else Env := 255 * (Len - K) Div (Len - 40 + 1);
    If Ph < 32768 Then V := Vol Else V := -Vol;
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
    If K < 30 Then Env := K * 255 Div 30 Else Env := 255 * (Len - K) Div (Len - 30 + 1);
    SndBuf[NSndBuf + K] := 128 + V * Vol Div 128 * Env Div 255;
  End;
  NSndBuf := NSndBuf + Len;
End;

Procedure PlaySnd(N : LongInt);
Var T : LongInt;
Begin
  If (SoundOn = 0) Or (TestMode <> 0) Or (SndLen[N] = 0) Or (MdmFn = 0) Then Exit;
  T := NowMs;
  If (SndPri[N] < SndCur) And (T < SndEnd) And (T >= SndEnd - 60000) Then Exit;
  SndCur := SndPri[N];
  SndEnd := T + SndLen[N] * 1000 Div SndRate;
  Dummy := MdmPlay(LongInt(@SndBuf[SndOfs[N]]), SndLen[N], SndRate, 8, 1);
End;

Const
  SN_PEG = 0; SN_PIN = 1; SN_OK = 2; SN_WIN = 3; SN_LOSE = 4; SN_ERR = 5; SN_SLIDE = 6; SN_PICK = 7;

Procedure MakeSounds;
Begin
  NSndBuf := 0;
  SndPrio := 0; MakeTone(SN_PEG, 900, 600, 45, 45);      { pion pose }
  SndPrio := 0; MakeTone(SN_PIN, 2200, 2000, 22, 30);    { fiche }
  SndPrio := 1; MakeTwo(SN_OK, 500, 750, 120, 40);       { essai valide }
  SndPrio := 3; MakeTwo(SN_WIN, 523, 1046, 700, 45);     { code trouve }
  SndPrio := 3; MakeTone(SN_LOSE, 500, 180, 600, 45);    { perdu }
  SndPrio := 2; MakeTone(SN_ERR, 180, 160, 160, 45);     { refus }
  SndPrio := 2; MakeNoise(SN_SLIDE, 320, 36, 3);         { le cache glisse }
  SndPrio := 0; MakeTone(SN_PICK, 1500, 1500, 18, 25);   { couleur choisie }
  SndPrio := 0;
End;

{ ==================================================================== }
{ Fenetre : PM (boutons, barre d'etat), recopie de l'image              }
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

Procedure Button(X, Y, W, H : LongInt; S : String; On : Boolean);
Var Fg : LongInt;
Begin
  FBar(X, Y, X + W - 1, Y + H - 1, CLR_PALEGRAY);
  Edge(X, Y, X + W - 1, Y + H - 1, CLR_WHITE, CLR_BLACK);
  Edge(X + 1, Y + 1, X + W - 2, Y + H - 2, CLR_PALEGRAY, CLR_DARKGRAY);
  If On Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
  OutTxt(X + (W - Length(S) * 8) Div 2, Y + (H - 16) Div 2, S, Fg, CLR_PALEGRAY);
End;

Function BtnX(I : LongInt) : LongInt;
Begin
  BtnX := 8 + I * 152;
End;

Function CanUndo : Boolean;
Begin
  CanUndo := (Demo = 0) And ((Human And (UnN > 0)) Or ((Mode = 1) And (ManFb <> 0) And (NRows > 0) And
             ((State = S_FICHE) Or (State = S_THINK) Or (State = S_PLACE) Or ((State = S_OVER) And
             (GameRes = R_LIAR)))));
End;

Function BtnSig : LongInt;
Begin
  BtnSig := State * 64 + Mode * 8 + Demo * 16 + ManFb * 32 + Ord(CanUndo) * 1024 + GivB * 2048 + GivW * 16384;
End;

Procedure DrawButtons;
Var S : String;
Begin
  If State = S_SETCODE Then S := 'Valider le code'
  Else If State = S_FICHE Then S := 'Donner la fiche'
  Else If State = S_OVER Then S := 'Nouvelle partie'
  Else S := 'Valider (Entr' + #130 + 'e)';
  Button(BtnX(0), BtnY, BtnW, BtnH, S, Human Or (State = S_FICHE) Or (State = S_OVER));
  If State = S_FICHE Then S := 'Effacer la fiche' Else S := 'Effacer';
  Button(BtnX(1), BtnY, BtnW, BtnH, S, Human Or (State = S_FICHE));
  Button(BtnX(2), BtnY, BtnW, BtnH, 'Annuler (Ctrl+Z)', CanUndo);
  If (Mode = 1) And (Demo = 0) Then Button(BtnX(3), BtnY, BtnW, BtnH, 'Au hasard (H)', State = S_SETCODE)
  Else Button(BtnX(3), BtnY, BtnW, BtnH, 'Indice (I)', (State = S_EDIT) And (Demo = 0));
  LastBtn := BtnSig;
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
  DrawButtons;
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
  If (Dirty = 0) And (Msg = LastMsg) And (BtnSig = LastBtn) Then Exit;
  Hps := WinGetPS(Client);
  If Hps = 0 Then Exit;
  If Dirty <> 0 Then
  Begin
    RenderScene;
    BlitChanged(Hps);
    Dirty := 0;
  End;
  If BtnSig <> LastBtn Then DrawButtons;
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

Function GmBest : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If FnGmBest <> 0 Then R := DllCall(FnGmBest, Z(GameName), 0, 0, 0);
  If R < 0 Then R := 0;
  GmBest := R;
End;

{ fin de partie pour GAMERS.DLL (Res : 1 gagnee, 0 perdue) }
Procedure Report(Score, Res : LongInt);
Begin
  If (Reported <> 0) Or (GmId < 0) Then Exit;
  Reported := 1;
  Dummy := DllCall(FnGmEnd, GmId, Score, Res, GameMs Div 1000);
End;

{ ==================================================================== }
{ Deroulement d'une partie                                              }
{ ==================================================================== }

Procedure SetMsg(S : String);
Begin
  Msg := S;
End;

{ nombre d'essais pour l'or : 4 (4 trous, 6 couleurs), un de plus a 5
  trous, un de plus a 8 couleurs }
Function GoldTries : LongInt;
Var G : LongInt;
Begin
  G := 4;
  If OptH = 5 Then Inc(G);
  If OptC = 8 Then Inc(G);
  GoldTries := G;
End;

Function ScoreOf : LongInt;
Var Wt, S : LongInt;
Begin
  Wt := OptH * OptC Div 2 + 2 * OptRep + 3 * OptBlk;
  S := Wt * (13 - NRows) * 50 + MaxI(0, 600 - GameMs Div 1000) * Wt Div 6;
  If Hints > 0 Then S := S Div (1 + Hints);
  ScoreOf := MaxI(1, S);
End;

Procedure ClearCur;
Var P : LongInt;
Begin
  For P := 0 To 4 Do Cur[P] := -1;
  CurPos := 0; UnN := 0;
End;

{ debut effectif de la partie du joueur : premier pion pose }
Procedure StartPlay;
Begin
  If Started <> 0 Then Exit;
  Started := 1;
  GameMs := 0;
  If (Mode = 0) And (Demo = 0) And (TestMode = 0) And (FnGmStart <> 0) Then
  Begin
    GmId := DllCall(FnGmStart, Z(GameName), 0, 0, 0);
    Reported := 0;
  End;
End;

{ partie commencee et pas finie (pour demander avant d'en changer) }
Function InProgress : Boolean;
Begin
  InProgress := (Demo = 0) And (Started <> 0) And (State <> S_OVER);
End;

Procedure GuessMsg;
Begin
  If OptBlk <> 0 Then
    SetMsg('Essai ' + IStr(NRows + 1) + ' sur ' + IStr(OptT) + ' : choisissez les couleurs (1 ' + #133 + ' ' +
           IStr(OptC) + ', 0 : vide), puis Entr' + #130 + 'e.')
  Else
    SetMsg('Essai ' + IStr(NRows + 1) + ' sur ' + IStr(OptT) + ' : choisissez les couleurs (1 ' + #133 + ' ' +
           IStr(OptC) + '), puis Entr' + #130 + 'e.');
End;

Procedure BeginThink(F : LongInt);
Var P : LongInt;
Begin
  ThinkFor := F;
  If F = TF_PLAY Then
    For P := 0 To 4 Do Cur[P] := -1;
  ThinkStart(Ord(F = TF_HINT));
  State := S_THINK; StT := 0;
  Touch;
End;

Procedure NewGame;
Var P, I : LongInt;
Begin
  If (Started <> 0) And (State <> S_OVER) And (Demo = 0) Then
  Begin
    Report(0, 0);
    If Mode = 0 Then
    Begin
      Inc(StGames); Inc(StLoss);
    End;
  End;
  If SpaceDirty <> 0 Then
  Begin
    BuildSpace;
    BackDirty := 1;
  End;
  NRows := 0; GameRes := R_NONE; Hints := 0; Started := 0; GameMs := 0; LastMs := 0; CacheOff := 0;
  DragOn := 0; GivB := 0; GivW := 0; GmId := -1; Reported := 1; StT := 0; PinN := 0; PlaceN := 0;
  LastScore := 0; LastMedal := 0;
  ClearCur;
  If SelSym > OptC Then SelSym := 1;
  If (SelSym = 0) And (OptBlk = 0) Then SelSym := 1;
  If (Mode = 0) Or (Demo <> 0) Then
  Begin
    I := RandomCode;
    For P := 0 To 4 Do Secret[P] := Dig[I * 5 + P];
    SecKnown := 1;
    If Demo <> 0 Then
    Begin
      Started := 1;
      SetMsg('D' + #130 + 'monstration : l''ordinateur cherche un code au hasard (une touche : jouer).');
      BeginThink(TF_PLAY);
    End
    Else
    Begin
      State := S_EDIT;
      GuessMsg;
    End;
  End
  Else
  Begin
    For P := 0 To 4 Do Secret[P] := 0;
    SecKnown := 0;
    State := S_SETCODE;
    SetMsg('Mode inverse : composez votre code secret (H : au hasard), puis Entr' + #130 + 'e.');
  End;
  If (GmMod <> 0) And (FnGmBest <> 0) Then Best := GmBest;
  LastSec := -1;
  Touch;
End;

Procedure PushUndo;
Var P, K : LongInt;
Begin
  If UnN >= 64 Then
  Begin
    For K := 0 To 62 Do
    Begin
      For P := 0 To 4 Do UnCur[K, P] := UnCur[K + 1, P];
      UnPos[K] := UnPos[K + 1];
    End;
    UnN := 63;
  End;
  For P := 0 To 4 Do UnCur[UnN, P] := Cur[P];
  UnPos[UnN] := CurPos;
  Inc(UnN);
End;

{ le symbole Sym peut-il aller au trou P ? (code sans repetition) }
Function SymOk(P, Sym : LongInt) : Boolean;
Var K : LongInt;
Begin
  SymOk := False;
  If (Sym < 0) Or (Sym > OptC) Then Exit;
  If (Sym = 0) And (OptBlk = 0) Then
  Begin
    SetMsg('Les trous vides ne sont pas permis (menu Options).');
    Exit;
  End;
  If (State = S_SETCODE) And (OptRep = 0) Then
    For K := 0 To OptH - 1 Do
      If (K <> P) And (Cur[K] = Sym) Then
      Begin
        SetMsg('Sans r' + #130 + 'p' + #130 + 'tition : cette couleur est d' + #130 + 'j' + #133 +
               ' dans votre code.');
        Exit;
      End;
  SymOk := True;
End;

{ pose Sym au trou P de la rangee en cours }
Procedure PutAt(P, Sym : LongInt);
Begin
  If Not Human Then Exit;
  If (P < 0) Or (P >= OptH) Then Exit;
  If Not SymOk(P, Sym) Then
  Begin
    PlaySnd(SN_ERR);
    Touch;
    Exit;
  End;
  PushUndo;
  Cur[P] := Sym;
  If P < OptH - 1 Then CurPos := P + 1 Else CurPos := P;
  If State = S_EDIT Then StartPlay;
  PlaySnd(SN_PEG);
  If State = S_EDIT Then GuessMsg;
  Touch;
End;

Procedure ClearAt(P : LongInt);
Begin
  If Not Human Then Exit;
  If (P < 0) Or (P >= OptH) Or (Cur[P] < 0) Then Exit;
  PushUndo;
  Cur[P] := -1;
  Touch;
End;

{ Retour arriere : efface le trou du curseur s'il est rempli, sinon le
  precedent (le prototype laissait le dernier pion en place) }
Procedure BackDel;
Begin
  If Not Human Then Exit;
  If Cur[CurPos] >= 0 Then ClearAt(CurPos)
  Else If CurPos > 0 Then
  Begin
    Dec(CurPos);
    ClearAt(CurPos);
  End;
  Touch;
End;

Procedure ClearRow;
Var P, Any : LongInt;
Begin
  If Not Human Then Exit;
  Any := 0;
  For P := 0 To OptH - 1 Do
    If Cur[P] >= 0 Then Any := 1;
  If Any = 0 Then Exit;
  PushUndo;
  For P := 0 To 4 Do Cur[P] := -1;
  CurPos := 0;
  Touch;
End;

{ couleur suivante (D = 1) ou precedente (D = -1) au trou du curseur }
Procedure CycleAt(D : LongInt);
Var S, N, K : LongInt; Ok : Boolean;
Begin
  If Not Human Then Exit;
  S := Cur[CurPos];
  For K := 1 To 10 Do
  Begin
    If S < 0 Then
    Begin
      If D > 0 Then S := 1 - OptBlk Else S := OptC;
    End
    Else
    Begin
      S := S + D;
      If S > OptC Then S := 1 - OptBlk;
      If S < 1 - OptBlk Then S := OptC;
    End;
    Ok := True;
    If (State = S_SETCODE) And (OptRep = 0) Then
      For N := 0 To OptH - 1 Do
        If (N <> CurPos) And (Cur[N] = S) Then Ok := False;
    If Ok Then
    Begin
      PushUndo;
      Cur[CurPos] := S;
      SelSym := S;
      If State = S_EDIT Then StartPlay;
      PlaySnd(SN_PICK);
      Touch;
      Exit;
    End;
  End;
End;

Procedure MoveCursor(D : LongInt);
Begin
  If Not Human Then Exit;
  CurPos := (CurPos + D + OptH) Mod OptH;
  Touch;
End;

{ fin de partie }
Procedure Finish(R : LongInt);
Var Medal : LongInt; S : String;
Begin
  State := S_OVER; GameRes := R; StT := 0;
  If (Mode = 0) Or (Demo <> 0) Then PlaySnd(SN_SLIDE);
  If Demo <> 0 Then
  Begin
    SetMsg('D' + #130 + 'monstration : code ' + CodeStr(CodeOf(Secret[0], Secret[1], Secret[2], Secret[3], Secret[4])) +
           ' trouv' + #130 + ' en ' + Plural(NRows, 'essai') + '. Une touche : jouer.');
    Touch;
    Exit;
  End;
  If Mode = 0 Then
  Begin
    Inc(StGames);
    StHints := StHints + Hints;
    If R = R_FOUND Then
    Begin
      Inc(StWins); StTries := StTries + NRows; Inc(StDist[NRows]);
      If (StBestT = 0) Or (NRows < StBestT) Or ((NRows = StBestT) And (GameMs < StBestMs)) Then
      Begin
        StBestT := NRows; StBestMs := GameMs;
      End;
      LastScore := ScoreOf;
      If (NRows <= GoldTries) And (Hints = 0) Then Medal := 1
      Else If NRows <= GoldTries + 2 Then Medal := 2
      Else Medal := 3;
      LastMedal := Medal;
      If (GmId >= 0) And (Reported = 0) Then
      Begin
        S := 'Code trouv' + #130 + ' en ' + Plural(NRows, 'essai') + ' (' + IStr(OptH) + ' trous, ' + IStr(OptC) +
             ' couleurs)';
        If Hints > 0 Then S := S + ', ' + Plural(Hints, 'indice');
        Dummy := DllCall(FnGmAward, GmId, Medal, Z(S), LastScore);
      End;
      Report(LastScore, 1);
      If LastScore > Best Then Best := LastScore;
      SetMsg('Bravo : trouv' + #130 + ' en ' + Plural(NRows, 'essai') + ' et ' + TimeStr(GameMs) + ' ; troph' +
             #130 + 'e ' + MedalOf(Medal) + ', ' + NStr(LastScore) + ' points.');
      PlaySnd(SN_WIN);
    End
    Else
    Begin
      Inc(StLoss);
      Report(0, 0);
      If R = R_GIVEUP Then SetMsg('Abandon : voici le code secret. F2 : nouvelle partie.')
      Else SetMsg('Perdu : ' + IStr(OptT) + ' essais jou' + #130 + 's ; le code est montr' + #130 + '. F2 : nouvelle partie.');
      PlaySnd(SN_LOSE);
    End;
  End
  Else
  Begin
    If R = R_FOUND Then
    Begin
      Inc(StRGames); Inc(StRFound); StRTries := StRTries + NRows;
      SetMsg('L''ordinateur a trouv' + #130 + ' votre code en ' + Plural(NRows, 'essai') + '. F2 : nouvelle partie.');
      PlaySnd(SN_LOSE);
    End
    Else If R = R_FAILED Then
    Begin
      Inc(StRGames); Inc(StRBeat);
      SetMsg('L''ordinateur n''a pas trouv' + #130 + ' votre code en ' + Plural(OptT, 'essai') + ' : gagn' + #130 + ' !');
      PlaySnd(SN_WIN);
    End
    Else
    Begin
      SetMsg('Aucun code ne donne ces fiches : une est fausse (Ctrl+Z : la corriger).');
      PlaySnd(SN_ERR);
    End;
  End;
  Touch;
End;

{ la rangee qui vient d'etre jouee : suite de la partie }
Procedure EndRow;
Begin
  If RowB[NRows - 1] = OptH Then Finish(R_FOUND)
  Else If NRows >= OptT Then Finish(R_FAILED)
  Else If CompGuesses Then BeginThink(TF_PLAY)
  Else
  Begin
    State := S_EDIT;
    ClearCur;
    GuessMsg;
    Touch;
  End;
End;

{ enregistre la rangee NRows (symboles de Cur, fiche B, W) }
Procedure StoreRow(B, W : LongInt);
Var P : LongInt;
Begin
  For P := 0 To 4 Do RowSym[NRows, P] := SymFix(Cur[P]);
  RowB[NRows] := B; RowW[NRows] := W;
  RowCode[NRows] := CodeOfCur; RowFb[NRows] := B * 8 + W;
  Inc(NRows);
End;

Function SecretIdx : LongInt;
Begin
  SecretIdx := CodeOf(Secret[0], Secret[1], Secret[2], Secret[3], Secret[4]);
End;

{ valide l'essai du joueur }
Procedure ValidateGuess;
Var P, F : LongInt;
Begin
  If State <> S_EDIT Then Exit;
  If OptBlk = 0 Then
    For P := 0 To OptH - 1 Do
      If Cur[P] < 0 Then
      Begin
        SetMsg('Remplissez les ' + IStr(OptH) + ' trous (ou permettez les trous vides, menu Options).');
        PlaySnd(SN_ERR);
        CurPos := P;
        Touch;
        Exit;
      End;
  StartPlay;
  F := Fbk(CodeOfCur, SecretIdx);
  StoreRow(F Div 8, F Mod 8);
  State := S_PINS; PinN := 0; StT := 0; UnN := 0;
  PlaySnd(SN_OK);
  Touch;
End;

{ mode inverse : valide le code du joueur }
Procedure ValidateCode;
Var P, Any, Full : LongInt;
Begin
  If State <> S_SETCODE Then Exit;
  Any := 0; Full := 1;
  For P := 0 To OptH - 1 Do
    If Cur[P] >= 0 Then Any := 1 Else Full := 0;
  If (Any = 0) And (ManFb <> 0) Then
  Begin
    SecKnown := 0;
    SetMsg('Code gard' + #130 + ' en t' + #136 + 'te : donnez vous-m' + #136 + 'me les fiches de chaque essai.');
  End
  Else If (Any = 0) Or ((Full = 0) And (OptBlk = 0)) Then
  Begin
    If ManFb <> 0 Then
      SetMsg('Remplissez les ' + IStr(OptH) + ' trous du code (H : au hasard ; sans code : code en t' + #136 +
             'te).')
    Else SetMsg('Remplissez les ' + IStr(OptH) + ' trous du code (H : au hasard).');
    PlaySnd(SN_ERR);
    Touch;
    Exit;
  End
  Else
  Begin
    For P := 0 To 4 Do Secret[P] := SymFix(Cur[P]);
    SecKnown := 1;
    SetMsg('Votre code est ' + CodeStr(SecretIdx) + '. L''ordinateur cherche...');
  End;
  StartPlay;
  ClearCur;
  PlaySnd(SN_OK);
  BeginThink(TF_PLAY);
End;

{ mode inverse : code au hasard }
Procedure RandomSecret;
Var I, P : LongInt;
Begin
  If (State <> S_SETCODE) Or (Demo <> 0) Then Exit;
  PushUndo;
  I := RandomCode;
  For P := 0 To OptH - 1 Do Cur[P] := Dig[I * 5 + P];
  CurPos := OptH - 1;
  PlaySnd(SN_PEG);
  SetMsg('Code au hasard : ' + CodeStr(I) + '. Entr' + #130 + 'e : le garder.');
  Touch;
End;

{ mode inverse : le joueur donne la fiche de l'essai de l'ordinateur }
Procedure GiveFiche;
Var F : LongInt;
Begin
  If State <> S_FICHE Then Exit;
  If (GivB = OptH - 1) And (GivW = 1) Then
  Begin
    SetMsg('Impossible : ' + IStr(OptH - 1) + ' noires et une blanche ne peuvent pas aller ensemble.');
    PlaySnd(SN_ERR);
    Touch;
    Exit;
  End;
  If SecKnown <> 0 Then
  Begin
    F := Fbk(PendIdx, SecretIdx);
    If (F Div 8 <> GivB) Or (F Mod 8 <> GivW) Then
    Begin
      SetMsg('Fiche inexacte pour votre code ' + CodeStr(SecretIdx) + ' : il y a ' + Plural(F Div 8, 'noire') +
             ' et ' + Plural(F Mod 8, 'blanche') + '.');
      PlaySnd(SN_ERR);
      Touch;
      Exit;
    End;
  End;
  StoreRow(GivB, GivW);
  State := S_PINS; PinN := OptH; StT := 0;
  PlaySnd(SN_OK);
  Touch;
End;

Procedure FicheAdd(DB, DW : LongInt);
Begin
  If State <> S_FICHE Then Exit;
  If (GivB + DB < 0) Or (GivW + DW < 0) Or (GivB + DB + GivW + DW > OptH) Then
  Begin
    PlaySnd(SN_ERR);
    Exit;
  End;
  GivB := GivB + DB; GivW := GivW + DW;
  PlaySnd(SN_PIN);
  Touch;
End;

{ clic sur la fiche K de la rangee : vide -> noire -> blanche -> vide }
Procedure FicheCycle(K : LongInt);
Begin
  If State <> S_FICHE Then Exit;
  If K < GivB Then
  Begin
    Dec(GivB); Inc(GivW);
  End
  Else If K < GivB + GivW Then Dec(GivW)
  Else If GivB + GivW < OptH Then Inc(GivB);
  PlaySnd(SN_PIN);
  Touch;
End;

Procedure Undo;
Var P : LongInt;
Begin
  If Demo <> 0 Then Exit;
  If Human Then
  Begin
    If UnN > 0 Then
    Begin
      Dec(UnN);
      For P := 0 To 4 Do Cur[P] := UnCur[UnN, P];
      CurPos := UnPos[UnN];
      PlaySnd(SN_PICK);
      Touch;
    End
    Else If (State = S_EDIT) And (NRows > 0) Then
      SetMsg('Un essai valid' + #130 + ' ne peut pas ' + #136 + 'tre annul' + #130 + ' (vous avez vu sa fiche).');
    Exit;
  End;
  If CanUndo Then
  Begin
    { mode inverse, fiches donnees : reprendre la derniere fiche }
    Dec(NRows);
    For P := 0 To 4 Do Cur[P] := RowSym[NRows, P];
    GivB := RowB[NRows]; GivW := RowW[NRows]; PendIdx := RowCode[NRows];
    GameRes := R_NONE;
    State := S_FICHE;
    SetMsg('Fiche de l''essai ' + IStr(NRows + 1) + ' reprise : corrigez-la, puis Entr' + #130 + 'e.');
    PlaySnd(SN_PICK);
    Touch;
  End;
End;

{ indice : un code encore possible }
Procedure Hint;
Begin
  If (State <> S_EDIT) Or (Demo <> 0) Or (Mode <> 0) Then Exit;
  StartPlay;
  BeginThink(TF_HINT);
End;

{ une tranche de la partie (minuterie, 40 ms) }
Procedure GameStep(Work : LongInt);
Var P, F : LongInt;
Begin
  Inc(StT);
  Case State Of
    S_THINK :
      Begin
        ThinkStep(Work);
        If TkPhase = 3 Then
        Begin
          If ThinkFor = TF_HINT Then
          Begin
            State := S_EDIT;
            If TkResult >= 0 Then
            Begin
              PushUndo;
              For P := 0 To 4 Do Cur[P] := Dig[TkResult * 5 + P];
              CurPos := 0;
              Inc(Hints);
              If SN = 1 Then SetMsg('Indice : il ne reste qu''un code possible, le voici. Entr' + #130 + 'e : le jouer.')
              Else SetMsg('Indice : ' + NStr(SN) + ' codes encore possibles ; en voici un (Ctrl+Z : le retirer).');
              PlaySnd(SN_PICK);
            End;
            Touch;
          End
          Else If TkResult < 0 Then Finish(R_LIAR)
          Else
          Begin
            PendIdx := TkResult;
            For P := 0 To 4 Do Cur[P] := -1;
            State := S_PLACE; PlaceN := 0; StT := 0;
            Touch;
          End;
        End
        Else If StT Mod 3 = 0 Then Touch;
      End;
    S_PLACE :
      If StT >= 5 Then
      Begin
        StT := 0;
        If PlaceN < OptH Then
        Begin
          Cur[PlaceN] := Dig[PendIdx * 5 + PlaceN];
          Inc(PlaceN);
          PlaySnd(SN_PEG);
          Touch;
        End
        Else If (Demo <> 0) Or (ManFb = 0) Or (Mode = 0) Then
        Begin
          F := Fbk(PendIdx, SecretIdx);
          StoreRow(F Div 8, F Mod 8);
          State := S_PINS; PinN := 0; StT := 0;
          Touch;
        End
        Else
        Begin
          GivB := 0; GivW := 0;
          State := S_FICHE;
          SetMsg('Essai ' + IStr(NRows + 1) + ' de l''ordinateur : ' + CodeStr(PendIdx) + '. Sa fiche : N noire, ' +
                 'B blanche, Entr' + #130 + 'e.');
          Touch;
        End;
      End;
    S_PINS :
      If StT >= 3 Then
      Begin
        StT := 0;
        If PinN < RowB[NRows - 1] + RowW[NRows - 1] Then
        Begin
          Inc(PinN);
          PlaySnd(SN_PIN);
          Touch;
        End
        Else
        Begin
          PinN := OptH;
          EndRow;
        End;
      End;
    S_OVER :
      Begin
        If ((Mode = 0) Or (Demo <> 0)) And (CacheOff < 260) Then
        Begin
          CacheOff := CacheOff + 12;
          Touch;
        End;
        If (Demo <> 0) And (StT > 110) Then NewGame;
      End;
  End;
End;

{ ==================================================================== }
{ Minuterie, commandes, clavier, souris                                 }
{ ==================================================================== }

Procedure TimerTick;
Var Cap, T, Dt : LongInt;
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
    WasActive := 0; LastMs := 0;
    Exit;
  End;
  If WasActive = 0 Then
  Begin
    WasActive := 1;
    Redraw;
    Exit;
  End;
  { chronometre }
  T := NowMs;
  If (LastMs > 0) And (T >= LastMs) And (T - LastMs < 1000) Then Dt := T - LastMs Else Dt := 40;
  LastMs := T;
  If (Started <> 0) And (State <> S_OVER) Then
  Begin
    GameMs := GameMs + Dt;
    If GameMs Div 1000 <> LastSec Then
    Begin
      LastSec := GameMs Div 1000;
      Touch;
    End;
  End;
  GameStep(TickWork);
  Frame1;
End;

Procedure SetMark(Id : LongInt; On : Boolean);
Var M : LongInt;
Begin
  M := WinWindowFromID(Frame, $8005);
  If M = 0 Then Exit;
  If On Then Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(M, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Begin
  SetMark(CM_NORMAL, Mode = 0); SetMark(CM_REVERSE, Mode = 1);
  SetMark(CM_FBAUTO, ManFb = 0); SetMark(CM_FBMAN, ManFb <> 0); SetMark(CM_DEMO, Demo <> 0);
  SetMark(CM_H4, OptH = 4); SetMark(CM_H5, OptH = 5); SetMark(CM_C6, OptC = 6); SetMark(CM_C8, OptC = 8);
  SetMark(CM_REP, OptRep <> 0); SetMark(CM_BLK, OptBlk <> 0);
  SetMark(CM_T8, OptT = 8); SetMark(CM_T10, OptT = 10); SetMark(CM_T12, OptT = 12);
  SetMark(CM_DIGITS, Digits <> 0); SetMark(CM_SOUND, SoundOn <> 0);
End;

Procedure ShowRules;
Begin
  LClr;
  LAdd('L''ordinateur cache un code de ' + IStr(OptH) + ' pions parmi ' + IStr(OptC) + ' couleurs sous le cache, en ' +
       'haut du plateau. Trouvez-le en ' + IStr(OptT) + ' essais au plus.' + Chr(10) + Chr(10));
  LAdd('Chaque essai re' + #135 + 'oit une fiche : une fiche NOIRE par pion de la bonne couleur ' + #133 +
       ' la bonne place, une fiche BLANCHE par pion de la bonne couleur mais mal plac' + #130 + '. ');
  LAdd('La place des fiches ne dit pas quel pion elles concernent. Chaque pion du code ne compte qu''une fois : ' +
       'avec le code 1123, l''essai 1111 re' + #135 + 'oit deux noires et aucune blanche.' + Chr(10) + Chr(10));
  LAdd('Options : 4 ou 5 trous, 6 ou 8 couleurs, r' + #130 + 'p' + #130 + 'titions permises ou non dans le code, trous ' +
       'vides permis (le vide compte alors comme une couleur), 8, 10 ou 12 essais.' + Chr(10) + Chr(10));
  LAdd('Mode inverse (menu Jeu) : l''ordinateur devine VOTRE code ; ses fiches sont calcul' + #130 + 'es, ou ' +
       'donn' + #130 + 'es par vous et v' + #130 + 'rifi' + #130 + 'es.' + Chr(10) + Chr(10));
  LAdd('Troph' + #130 + 'e d''or : code trouv' + #130 + ' en ' + IStr(GoldTries) + ' essais au plus sans indice ; ' +
       'argent : ' + IStr(GoldTries + 2) + ' essais au plus ; bronze : au-del' + #133 + '. Pointage : moins ' +
       'd''essais et moins de temps, plus de points ; chaque indice le divise.');
  Dummy := LMsgBox('Ma' + #140 + 'tre du code - R' + #138 + 'gles du jeu', MB_OK Or MB_INFORMATION);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd('Souris : cliquez une couleur de la palette, puis un trou de la rang' + #130 + 'e en cours (cadre dor' +
       #130 + ') ; ou glissez la couleur jusqu''au trou. Glisser un pion de la rang' + #130 + 'e le d' + #130 +
       'place ; le l' + #131 + 'cher hors de la rang' + #130 + 'e l''enl' + #138 + 've. Bouton 2 sur un trou : ' +
       'l''enlever.' + Chr(10) + Chr(10));
  LAdd('Clavier : 1 ' + #133 + ' ' + IStr(OptC) + ' (0 : vide) pose la couleur au trou du curseur ; fl' + #138 +
       'ches gauche et droite : trou ; haut et bas : changer la couleur ; Espace : poser la couleur choisie ; ' +
       'Retour arri' + #138 + 're et Suppr : effacer ; Entr' + #130 + 'e : valider.' + Chr(10) + Chr(10));
  LAdd('I : indice ; Ctrl+Z : annuler ; F2 : nouvelle partie ; F3 : statistiques ; F1 : r' + #138 + 'gles.' + Chr(10) +
       Chr(10));
  LAdd('Mode inverse : H : code au hasard ; N : une fiche noire de plus, B : une blanche (ou les boutons + et -, ou ' +
       'un clic sur les fiches de la rang' + #130 + 'e) ; Retour arri' + #138 + 're : en retirer une ; Entr' +
       #130 + 'e : donner la fiche ; Ctrl+Z : reprendre la fiche pr' + #130 + 'c' + #130 + 'dente.');
  Dummy := LMsgBox('Ma' + #140 + 'tre du code - Touches et souris', MB_OK Or MB_INFORMATION);
End;

Procedure ShowMethod;
Var K, N : LongInt;
Begin
  LClr;
  LAdd('Avec ' + IStr(OptH) + ' trous et ' + IStr(OptC) + ' couleurs');
  If OptBlk <> 0 Then LAdd(' plus le vide');
  If OptRep = 0 Then LAdd(', sans r' + #130 + 'p' + #130 + 'tition');
  N := 0;
  For K := 0 To Total - 1 Do N := N + Valid[K];
  LAdd(', il y a ' + NStr(N) + ' codes possibles au d' + #130 + 'part.' + Chr(10) + Chr(10));
  LAdd('Les codes encore possibles sont ceux qui donnent les m' + #136 + 'mes fiches que tous les essais d' + #130 +
       'j' + #133 + ' jou' + #130 + 's. Pour choisir l''essai suivant, l''ordinateur suit la m' + #130 + 'thode de ' +
       'Knuth (1977) : ');
  LAdd('chaque essai candidat partage les codes possibles selon la fiche qu''il recevrait ; il garde celui dont ' +
       'la plus grosse part est la plus petite (' + #133 + ' ' + #130 + 'galit' + #130 + ', un essai encore ' +
       'possible).' + Chr(10) + Chr(10));
  LAdd('Premier essai : 1122 (11223 avec 5 trous, 1234 sans r' + #130 + 'p' + #130 + 'tition). Avec 4 trous et ' +
       '6 couleurs, tous les codes sont essay' + #130 + 's : l''ordinateur trouve toujours en 5 essais au plus ' +
       '(4,48 en moyenne). ');
  LAdd('Pour les grands jeux, le calcul est born' + #130 + ' ' + #133 + ' 600 000 fiches par essai : les candidats ' +
       'sont alors un ' + #130 + 'chantillon. L''indice propose un code encore possible.');
  Dummy := LMsgBox('Ma' + #140 + 'tre du code - M' + #130 + 'thode de l''ordinateur', MB_OK Or MB_INFORMATION);
End;

Procedure ShowStats;
Var K : LongInt; S : String;
Begin
  LClr;
  LAdd('Parties : ' + IStr(StGames) + ' ; gagn' + #130 + 'es : ' + IStr(StWins) + ' ; perdues ou abandonn' + #130 +
       'es : ' + IStr(StLoss) + Chr(10));
  If StWins > 0 Then
  Begin
    LAdd('Essais en moyenne : ' + IStr(StTries Div StWins) + ',' + IStr((StTries * 10 Div StWins) Mod 10) +
         ' ; meilleur : ' + Plural(StBestT, 'essai') + ' en ' + TimeStr(StBestMs) + Chr(10));
    S := '';
    For K := 1 To MaxRows Do
      If StDist[K] > 0 Then S := S + IStr(K) + ' : ' + IStr(StDist[K]) + '   ';
    LAdd('Parties gagn' + #130 + 'es selon le nombre d''essais : ' + S + Chr(10));
  End;
  LAdd('Indices demand' + #130 + 's : ' + IStr(StHints) + Chr(10) + Chr(10));
  LAdd('Mode inverse : ' + IStr(StRGames) + ' partie(s) ; l''ordinateur a trouv' + #130 + ' ' + IStr(StRFound) +
       ' fois');
  If StRFound > 0 Then LAdd(' (' + IStr(StRTries Div StRFound) + ',' + IStr((StRTries * 10 Div StRFound) Mod 10) +
                            ' essais en moyenne)');
  LAdd(' et a ' + #130 + 't' + #130 + ' battu ' + IStr(StRBeat) + ' fois.' + Chr(10));
  If (GmMod <> 0) And (FnGmBest <> 0) Then
    LAdd(Chr(10) + 'Record (GAMERS.DLL) : ' + NStr(GmBest) + ' points' + ' ; joueur : ' + PlayerNm + '.');
  Dummy := LMsgBox('Ma' + #140 + 'tre du code - Statistiques de la s' + #130 + 'ance', MB_OK Or MB_INFORMATION);
End;

{ change un reglage : nouvelle partie (on demande si une partie est en cours) }
Function MayRestart : Boolean;
Begin
  MayRestart := True;
  If InProgress Then
    MayRestart := Ask('Ce changement commence une nouvelle partie. Continuer ?', 'Ma' + #140 + 'tre du code',
                      MB_YESNO Or MB_QUERY) = MBID_YES;
End;

Procedure SetOpt(Id : LongInt);
Var NH_, NC_, Rp, Bk, T : LongInt;
Begin
  NH_ := OptH; NC_ := OptC; Rp := OptRep; Bk := OptBlk; T := OptT;
  Case Id Of
    CM_H4 : NH_ := 4;
    CM_H5 : NH_ := 5;
    CM_C6 : NC_ := 6;
    CM_C8 : NC_ := 8;
    CM_REP : Rp := 1 - Rp;
    CM_BLK : Bk := 1 - Bk;
    CM_T8 : T := 8;
    CM_T10 : T := 10;
    CM_T12 : T := 12;
  End;
  If (NH_ = OptH) And (NC_ = OptC) And (Rp = OptRep) And (Bk = OptBlk) And (T = OptT) Then Exit;
  If Not MayRestart Then Exit;
  OptH := NH_; OptC := NC_; OptRep := Rp; OptBlk := Bk; OptT := T;
  SpaceDirty := 1;
  NewGame;
  BackDirty := 1;
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_NEW :
      If MayRestart Then
      Begin
        NewGame;
        Redraw;
      End;
    CM_VALID :
      If State = S_EDIT Then ValidateGuess
      Else If State = S_SETCODE Then ValidateCode
      Else If State = S_FICHE Then GiveFiche
      Else If (State = S_OVER) And (StT > 25) Then
      Begin
        NewGame;
        Redraw;
      End;
    CM_CLEAR :
      If State = S_FICHE Then
      Begin
        GivB := 0; GivW := 0;
        Touch;
      End
      Else ClearRow;
    CM_UNDO : Undo;
    CM_HINT : Hint;
    CM_RANDCODE : RandomSecret;
    CM_GIVEUP :
      If (Mode = 0) And (Demo = 0) And (State <> S_OVER) Then
        If Ask('Abandonner la partie et montrer le code secret ?', 'Ma' + #140 + 'tre du code',
               MB_YESNO Or MB_QUERY) = MBID_YES Then
        Begin
          StartPlay;
          Finish(R_GIVEUP);
        End;
    CM_STATS : ShowStats;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_NORMAL, CM_REVERSE :
      If (Ord(Id = CM_REVERSE) <> Mode) Or (Demo <> 0) Then
        If MayRestart Then
        Begin
          Mode := Ord(Id = CM_REVERSE); Demo := 0;
          NewGame;
          Redraw;
        End;
    CM_FBAUTO, CM_FBMAN :
      If Ord(Id = CM_FBMAN) <> ManFb Then
      Begin
        If (Mode = 1) And (Demo = 0) And (State <> S_SETCODE) Then
        Begin
          If MayRestart Then
          Begin
            ManFb := Ord(Id = CM_FBMAN);
            NewGame;
            Redraw;
          End;
        End
        Else
        Begin
          ManFb := Ord(Id = CM_FBMAN);
          Touch;
        End;
      End;
    CM_DEMO :
      If (Demo <> 0) Or MayRestart Then
      Begin
        Demo := 1 - Demo;
        NewGame;
        Redraw;
      End;
    CM_H4, CM_H5, CM_C6, CM_C8, CM_REP, CM_BLK, CM_T8, CM_T10, CM_T12 : SetOpt(Id);
    CM_DIGITS :
      Begin
        Digits := 1 - Digits;
        BackDirty := 1;
        Touch;
      End;
    CM_SOUND : SoundOn := 1 - SoundOn;
    CM_RULES : ShowRules;
    CM_KEYS : ShowKeys;
    CM_METHOD : ShowMethod;
    CM_ABOUT :
      Dummy := Ask('Ma' + #140 + 'tre du code pour OS2-Zero (Presentation Manager) : jeu de code secret de ' +
                   'couleurs, avec un mode inverse o' + #151 + ' l''ordinateur devine votre code (m' + #130 +
                   'thode de Knuth).' + Chr(10) + 'Port' + #130 + ' du prototype MASTERMD.PAS du d' + #130 + 'p' +
                   #147 + 't 7iles ; programme en Pascal compil' + #130 + ' par OS2PC.',
                   'A propos de Ma' + #140 + 'tre du code', MB_OK Or MB_INFORMATION);
  End;
  SetMarks;
  Frame1;
End;

{ arrete la demonstration : partie du joueur }
Procedure StopDemo;
Begin
  Demo := 0;
  NewGame;
  SetMarks;
  Redraw;
End;

{ symbole d'une touche chiffre ; -2 si la touche ne convient pas }
Function DigitSym(Ch : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := Ch - 48;
  If (S >= 1) And (S <= OptC) Then DigitSym := S
  Else If S = 0 Then DigitSym := 0
  Else DigitSym := -2;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk, S : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If Demo <> 0 Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_F1) Or (Vk = VK_F3)) Then
    Begin
      If Vk = VK_F1 Then Command(CM_RULES) Else Command(CM_STATS);
      Exit;
    End;
    If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) <> 0) Then StopDemo Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 26) Or (Ch = Ord('z')) Or (Ch = Ord('Z')) Then Command(CM_UNDO) Else KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_RULES); Exit; End;
      VK_F2 : Begin Command(CM_NEW); Exit; End;
      VK_F3 : Begin Command(CM_STATS); Exit; End;
      VK_LEFT : Begin MoveCursor(-1); Frame1; Exit; End;
      VK_RIGHT : Begin MoveCursor(1); Frame1; Exit; End;
      VK_HOME : Begin If Human Then CurPos := 0; Touch; Frame1; Exit; End;
      VK_END : Begin If Human Then CurPos := OptH - 1; Touch; Frame1; Exit; End;
      VK_UP : Begin CycleAt(1); Frame1; Exit; End;
      VK_DOWN : Begin CycleAt(-1); Frame1; Exit; End;
      VK_NEWLINE, VK_ENTER : Begin Command(CM_VALID); Exit; End;
      VK_BACKSPACE :
        Begin
          If State = S_FICHE Then
          Begin
            If GivW > 0 Then FicheAdd(0, -1) Else FicheAdd(-1, 0);
          End
          Else BackDel;
          Frame1;
          Exit;
        End;
      VK_DELETE : Begin If State = S_FICHE Then Command(CM_CLEAR) Else ClearAt(CurPos); Frame1; Exit; End;
      VK_ESC :
        Begin
          If DragOn <> 0 Then
          Begin
            DragOn := 0;
            Dummy := WinSetCapture(HWND_DESKTOP, 0);
            Touch;
          End;
          Frame1;
          Exit;
        End;
      VK_SPACE :
        Begin
          If Human And (SelSym >= 0) Then PutAt(CurPos, SelSym);
          Frame1;
          Exit;
        End;
    End;
  End;
  If (Fl And KC_CHAR) <> 0 Then
  Begin
    Case Chr(Ch) Of
      '0'..'9' :
        Begin
          S := DigitSym(Ch);
          If Human And (S >= 0) Then
          Begin
            If (S > 0) Or (OptBlk <> 0) Then SelSym := S;
            PutAt(CurPos, S);
          End
          Else If Human Then
          Begin
            SetMsg('Couleurs de 1 ' + #133 + ' ' + IStr(OptC) + ' seulement.');
            PlaySnd(SN_ERR);
          End;
        End;
      'i', 'I' : Command(CM_HINT);
      'h', 'H' : Command(CM_RANDCODE);
      'n', 'N' :
        If State = S_FICHE Then FicheAdd(1, 0)
        Else If State = S_OVER Then Command(CM_NEW);
      'b', 'B' : FicheAdd(0, 1);
      '+' : FicheAdd(1, 0);
      '-' : FicheAdd(-1, 0);
    Else
      KeyChar := False;
    End;
    Frame1;
    Exit;
  End;
  KeyChar := False;
End;

{ trou de la rangee en cours sous le point (X, Y) de l'image ; -1 : aucun }
Function HoleAt(X, Y : LongInt) : LongInt;
Var P, Ey : LongInt;
Begin
  HoleAt := -1;
  If Not Human Then Exit;
  Ey := EditY;
  If Abs(Y - Ey) > 14 Then Exit;
  For P := 0 To OptH - 1 Do
    If Abs(X - HoleX(P)) <= 14 Then HoleAt := P;
End;

Function PalAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  PalAt := -1;
  If Abs(Y - PalPegY) > 15 Then Exit;
  For K := 0 To PalCount - 1 Do
    If Abs(X - PalX(K)) <= 15 Then PalAt := K;
End;

Procedure ImgClick(X, Y, Btn : LongInt);
Var K, P, Py, Px, Ry : LongInt;
Begin
  If Btn = 2 Then
  Begin
    P := HoleAt(X, Y);
    If P >= 0 Then
    Begin
      CurPos := P;
      ClearAt(P);
    End;
    Exit;
  End;
  If Human Then
  Begin
    K := PalAt(X, Y);
    If K >= 0 Then
    Begin
      SelSym := PalSym(K);
      PlaySnd(SN_PICK);
      DragOn := 1; DragSym := SelSym; DragFrom := -1; DragX := X; DragY := Y; DownX := X; DownY := Y; Moved := 0;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
      Touch;
      Exit;
    End;
    P := HoleAt(X, Y);
    If P >= 0 Then
    Begin
      CurPos := P;
      If Cur[P] >= 0 Then
      Begin
        DragOn := 1; DragSym := Cur[P]; DragFrom := P; DragX := X; DragY := Y; DownX := X; DownY := Y; Moved := 0;
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End
      Else If SelSym >= 0 Then PutAt(P, SelSym);
      Touch;
    End;
    Exit;
  End;
  If State = S_FICHE Then
  Begin
    If (X >= FbBMx) And (X < FbBMx + FbBSz) And (Y >= FbBY1) And (Y < FbBY1 + FbBSz) Then FicheAdd(-1, 0)
    Else If (X >= FbBPx) And (X < FbBPx + FbBSz) And (Y >= FbBY1) And (Y < FbBY1 + FbBSz) Then FicheAdd(1, 0)
    Else If (X >= FbBMx) And (X < FbBMx + FbBSz) And (Y >= FbBY2) And (Y < FbBY2 + FbBSz) Then FicheAdd(0, -1)
    Else If (X >= FbBPx) And (X < FbBPx + FbBSz) And (Y >= FbBY2) And (Y < FbBY2 + FbBSz) Then FicheAdd(0, 1)
    Else
    Begin
      Ry := RowY(NRows);
      For K := 0 To OptH - 1 Do
      Begin
        PinPos(K, Ry, Px, Py);
        If (Abs(X - Px) <= 6) And (Abs(Y - Py) <= 6) Then FicheCycle(K);
      End;
    End;
  End;
End;

{ fin d'un glisser : pose, deplacement ou retrait du pion }
Procedure DropAt(X, Y : LongInt);
Var P, Old : LongInt;
Begin
  DragOn := 0;
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If Not Human Then Exit;
  P := HoleAt(X, Y);
  If Moved = 0 Then
  Begin
    { simple clic sur un trou rempli : la couleur choisie le remplace }
    If (DragFrom >= 0) And (SelSym >= 0) And (SelSym <> Cur[DragFrom]) Then PutAt(DragFrom, SelSym);
    Touch;
    Exit;
  End;
  If DragFrom < 0 Then
  Begin
    If P >= 0 Then PutAt(P, DragSym);
  End
  Else If P < 0 Then
  Begin
    PushUndo;
    Cur[DragFrom] := -1;
    PlaySnd(SN_PICK);
  End
  Else If P <> DragFrom Then
  Begin
    PushUndo;
    Old := Cur[P];
    Cur[P] := DragSym; Cur[DragFrom] := Old;
    CurPos := P;
    PlaySnd(SN_PEG);
  End;
  Touch;
End;

Procedure Click(Mx, My, Btn : LongInt);
Var X, Y : LongInt;
Begin
  X := Mx; Y := CH - 1 - My;
  If Demo <> 0 Then
  Begin
    StopDemo;
    Exit;
  End;
  If (Btn = 1) And (Y >= BtnY) And (Y < BtnY + BtnH) Then
  Begin
    If (X >= BtnX(0)) And (X < BtnX(0) + BtnW) Then Command(CM_VALID)
    Else If (X >= BtnX(1)) And (X < BtnX(1) + BtnW) Then Command(CM_CLEAR)
    Else If (X >= BtnX(2)) And (X < BtnX(2) + BtnW) Then Command(CM_UNDO)
    Else If (X >= BtnX(3)) And (X < BtnX(3) + BtnW) Then
    Begin
      If (Mode = 1) Then Command(CM_RANDCODE) Else Command(CM_HINT);
    End;
    Exit;
  End;
  ImgClick(X - OX, Y - OY, Btn);
  Frame1;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; X, Y : LongInt;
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
    WM_MOUSEMOVE :
      Begin
        If DragOn <> 0 Then
        Begin
          X := S16(Mp1) - OX; Y := CH - 1 - S16(Mp1 Shr 16) - OY;
          If (Abs(X - DownX) > 3) Or (Abs(Y - DownY) > 3) Then Moved := 1;
          DragX := X; DragY := Y;
          Touch;
          Frame1;
        End;
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16), 1);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If DragOn <> 0 Then
        Begin
          DropAt(S16(Mp1) - OX, CH - 1 - S16(Mp1 Shr 16) - OY);
          Frame1;
        End;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(S16(Mp1), S16(Mp1 Shr 16), 2);
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : MenuUp := 1;
    WM_MENUEND : MenuUp := 0;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        If InProgress Then Report(0, 0);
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
  TOk, TBad : LongInt;

Procedure Verdict(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    Log('  OK      ' + S);
  End
  Else
  Begin
    Inc(TBad);
    Log('  ECHEC   ' + S);
  End;
End;

Procedure SetCfg(H, C, R, B, T : LongInt);
Begin
  OptH := H; OptC := C; OptRep := R; OptBlk := B; OptT := T;
  BuildSpace;
End;

Function FbStr(F : LongInt) : String;
Begin
  FbStr := IStr(F Div 8) + 'N' + IStr(F Mod 8) + 'B';
End;

{ fiche d'un essai pour un code, ecrits en chiffres }
Function CaseOk(Sec, Gue : String; B, W : LongInt) : Boolean;
Var F, R : LongInt;
Begin
  F := Fbk(CodeOfStr(Gue), CodeOfStr(Sec));
  R := RefFbk(CodeOfStr(Gue), CodeOfStr(Sec));
  CaseOk := (F = B * 8 + W) And (R = F);
  If (F <> B * 8 + W) Or (R <> F) Then Log('    code ' + Sec + ' essai ' + Gue + ' : ' + FbStr(F) + ' (prototype ' +
                                          FbStr(R) + ', attendu ' + IStr(B) + 'N' + IStr(W) + 'B)');
End;

{ l'ordinateur cherche le code Sec : nombre d'essais (99 : impossible) }
Function SolveOne(Sec : LongInt) : LongInt;
Var F, P : LongInt;
Begin
  NRows := 0;
  Repeat
    ThinkStart(0);
    While TkPhase <> 3 Do ThinkStep(1000000000);
    If TkResult < 0 Then
    Begin
      SolveOne := 99;
      Exit;
    End;
    For P := 0 To 4 Do Cur[P] := Dig[TkResult * 5 + P];
    F := Fbk(TkResult, Sec);
    StoreRow(F Div 8, F Mod 8);
    If F = NH * 8 Then
    Begin
      SolveOne := NRows;
      Exit;
    End;
  Until NRows >= MaxRows;
  SolveOne := 98;
End;

{ solveur sur N codes au hasard (tous si N >= nombre de codes) : pire cas }
Procedure SolverTest(H, C, R, B, N, Lim : LongInt);
Var J, I, K, Mx, Sm, Cn, T0 : LongInt; S : String; Dist : Array[0..99] Of LongInt;
Begin
  SetCfg(H, C, R, B, 12);
  For K := 0 To 99 Do Dist[K] := 0;
  Mx := 0; Sm := 0; Cn := 0;
  T0 := NowMs;
  For J := 0 To N - 1 Do
  Begin
    If N >= Total Then
    Begin
      I := J;
      If I >= Total Then Break;
    End
    Else I := RandomCode;
    If Valid[I] <> 0 Then
    Begin
      K := SolveOne(I);
      Inc(Dist[MinI(K, 99)]);
      If K > Mx Then Mx := K;
      Sm := Sm + K; Inc(Cn);
    End;
  End;
  S := '';
  For K := 1 To 12 Do
    If Dist[K] > 0 Then S := S + IStr(K) + ':' + IStr(Dist[K]) + ' ';
  If Cn = 0 Then Cn := 1;
  Verdict(Mx <= Lim, 'solveur ' + IStr(H) + ' trous ' + IStr(C) + ' couleurs rep=' + IStr(R) + ' vide=' + IStr(B) + ' : ' +
          IStr(Cn) + ' codes, au plus ' + IStr(Mx) + ' essais (borne ' + IStr(Lim) + '), moyenne ' +
          IStr(Sm Div Cn) + ',' + Two((Sm * 100 Div Cn) Mod 100) + ' [' + S + '] ' + IStr((NowMs - T0) Div 100) + ' ds');
End;

{ fait avancer la partie jusqu'a un etat qui attend le joueur }
Procedure RunSteps;
Var K : LongInt;
Begin
  K := 0;
  While (K < 100000) And (State <> S_EDIT) And (State <> S_SETCODE) And (State <> S_FICHE) And (State <> S_OVER) Do
  Begin
    GameStep(1000000000);
    Inc(K);
  End;
End;

Procedure PutStr(S : String);
Var P : LongInt;
Begin
  For P := 1 To Length(S) Do PutAt(P - 1, Ord(S[P]) - 48);
End;

Procedure RunTests;
Var K, J, A, B, Bad, Sym_, N, T0, Tr0, Gm0, Fn : LongInt; S : String;
Begin
  TOk := 0; TBad := 0;
  T0 := NowMs;
  Log('MASTERMD /TEST : debut (graine ' + IStr(Seed) + ')');
  { 1 : fiches de cas choisis (repetitions, vides) }
  Log('1. Fiches de cas choisis');
  SetCfg(4, 6, 1, 0, 10);
  Bad := 0;
  If Not CaseOk('1122', '2211', 0, 4) Then Inc(Bad);
  If Not CaseOk('1123', '1111', 2, 0) Then Inc(Bad);
  If Not CaseOk('1234', '4321', 0, 4) Then Inc(Bad);
  If Not CaseOk('1122', '1212', 2, 2) Then Inc(Bad);
  If Not CaseOk('6655', '5566', 0, 4) Then Inc(Bad);
  If Not CaseOk('1112', '2111', 2, 2) Then Inc(Bad);
  If Not CaseOk('1234', '1155', 1, 0) Then Inc(Bad);
  If Not CaseOk('1123', '3311', 0, 3) Then Inc(Bad);
  If Not CaseOk('1234', '1234', 4, 0) Then Inc(Bad);
  If Not CaseOk('1111', '1222', 1, 0) Then Inc(Bad);
  If Not CaseOk('2221', '1112', 0, 2) Then Inc(Bad);
  If Not CaseOk('1213', '3112', 1, 3) Then Inc(Bad);
  If Not CaseOk('3456', '6543', 0, 4) Then Inc(Bad);
  If Not CaseOk('5555', '5555', 4, 0) Then Inc(Bad);
  If Not CaseOk('1234', '5656', 0, 0) Then Inc(Bad);
  Verdict(Bad = 0, '15 fiches a 4 trous et 6 couleurs (repetitions comprises)');
  SetCfg(5, 8, 1, 1, 10);
  Bad := 0;
  If Not CaseOk('01023', '00113', 2, 2) Then Inc(Bad);
  If Not CaseOk('00000', '00011', 3, 0) Then Inc(Bad);
  If Not CaseOk('87878', '78787', 0, 4) Then Inc(Bad);
  If Not CaseOk('10203', '30201', 3, 2) Then Inc(Bad);
  If Not CaseOk('12345', '54321', 1, 4) Then Inc(Bad);
  If Not CaseOk('88001', '10088', 1, 4) Then Inc(Bad);
  Verdict(Bad = 0, '6 fiches a 5 trous, 8 couleurs et le vide');
  { 2 : calcul du jeu (comptage) = calcul du prototype (marquage), symetrie, parts du solveur }
  Log('2. Comparaison au calcul du prototype');
  For J := 0 To 3 Do
  Begin
    Case J Of
      0 : SetCfg(4, 6, 1, 0, 10);
      1 : SetCfg(5, 8, 1, 1, 10);
      2 : SetCfg(4, 8, 1, 1, 10);
    Else
      SetCfg(5, 6, 1, 0, 10);
    End;
    Bad := 0;
    For K := 1 To 50000 Do
    Begin
      A := Rnd(Total); B := Rnd(Total);
      If K Mod 4 = 0 Then B := (A + Rnd(3)) Mod Total;
      If Fbk(A, B) <> RefFbk(A, B) Then Inc(Bad);
      If Fbk(A, B) <> Fbk(B, A) Then Inc(Bad);
    End;
    Verdict(Bad = 0, IStr(OptH) + ' trous, ' + IStr(OptC) + ' couleurs, vide=' + IStr(OptBlk) +
            ' : 50 000 paires, calcul du prototype identique, fiche symetrique');
  End;
  SetCfg(4, 6, 1, 0, 10);
  NRows := 0; SN := 0;
  For K := 0 To Total - 1 Do
  Begin
    SL[SN] := K; Inc(SN);
  End;
  Bad := 0;
  For J := 1 To 200 Do
  Begin
    A := Rnd(Total);
    N := MaxPart(A, 2147483647);
    For K := 0 To 47 Do Pool[K] := 0;
    For K := 0 To Total - 1 Do Inc(Pool[Fbk(A, K)]);
    B := 0;
    For K := 0 To 47 Do
    Begin
      If Pool[K] <> Hist[K] Then Inc(Bad);
      If Pool[K] > B Then B := Pool[K];
    End;
    If B <> N Then Inc(Bad);
  End;
  SetCfg(4, 6, 1, 0, 10);
  NRows := 0; SN := 0;
  For K := 0 To Total - 1 Do
  Begin
    SL[SN] := K; Inc(SN);
  End;
  Verdict((Bad = 0) And (MaxPart(FirstGuess, 2147483647) = 256),
          'parts du solveur = fiches une a une (200 essais) ; 1122 : plus grosse part 256 (Knuth)');
  { 3 : nombre de codes, tirage du code secret }
  Log('3. Codes et tirage');
  Bad := 0; S := '';
  For J := 0 To 7 Do
  Begin
    Case J Of
      0 : Begin SetCfg(4, 6, 1, 0, 10); A := 1296; End;
      1 : Begin SetCfg(4, 6, 0, 0, 10); A := 360; End;
      2 : Begin SetCfg(4, 8, 1, 0, 10); A := 4096; End;
      3 : Begin SetCfg(5, 6, 0, 0, 10); A := 720; End;
      4 : Begin SetCfg(5, 8, 1, 0, 10); A := 32768; End;
      5 : Begin SetCfg(5, 8, 0, 0, 10); A := 6720; End;
      6 : Begin SetCfg(4, 6, 1, 1, 10); A := 2401; End;
    Else
      Begin SetCfg(5, 8, 0, 1, 10); A := 15120; End;
    End;
    N := 0;
    For K := 0 To Total - 1 Do N := N + Valid[K];
    If N <> A Then Inc(Bad);
    S := S + IStr(N) + ' ';
  End;
  Verdict(Bad = 0, 'nombre de codes : ' + S + '(1296 360 4096 720 32768 6720 2401 15120 attendus)');
  SetCfg(4, 6, 0, 1, 10);
  Bad := 0;
  For K := 0 To 6 Do Pool[K] := 0;
  For J := 1 To 7000 Do
  Begin
    A := RandomCode;
    If Valid[A] = 0 Then Inc(Bad);
    For K := 0 To 3 Do Inc(Pool[Dig[A * 5 + K]]);
  End;
  S := '';
  For K := 0 To 6 Do
  Begin
    S := S + IStr(Pool[K]) + ' ';
    If Abs(Pool[K] - 4000) > 400 Then Inc(Bad);
  End;
  Verdict(Bad = 0, '7000 codes au hasard sans repetition avec le vide : symboles 0..6 ' + S + '(~4000)');
  { 4 : solveur }
  Log('4. Solveur (methode de Knuth)');
  SetCfg(4, 6, 1, 0, 10);
  Verdict(CodeStr(FirstGuess) = '1122', 'premier essai ' + CodeStr(FirstGuess));
  SolverTest(4, 6, 1, 0, 1296, 5);
  SolverTest(4, 6, 0, 0, 120, 5);
  SolverTest(4, 6, 1, 1, 40, 6);
  SolverTest(4, 8, 1, 0, 25, 7);
  SolverTest(5, 6, 1, 0, 25, 7);
  SolverTest(5, 8, 0, 0, 10, 7);
  SolverTest(5, 8, 1, 0, 10, 8);
  SolverTest(5, 8, 1, 1, 6, 8);
  { 5 : partie normale par les procedures de l'interface }
  Log('5. Partie normale');
  Mode := 0; Demo := 0; ManFb := 0;
  SetCfg(4, 6, 1, 0, 8);
  NewGame;
  Verdict((State = S_EDIT) And (NRows = 0), 'nouvelle partie : saisie du premier essai');
  For K := 0 To 4 Do Secret[K] := 0;
  Secret[0] := 1; Secret[1] := 1; Secret[2] := 2; Secret[3] := 3;
  PutAt(0, 1); PutAt(1, 2); PutAt(2, 3);
  Undo; Undo;
  Verdict((Cur[0] = 1) And (Cur[1] = -1) And (Cur[2] = -1) And (CurPos = 1), 'annulation de deux pions');
  ValidateGuess;
  Verdict((State = S_EDIT) And (NRows = 0), 'essai incomplet refuse (trous vides non permis)');
  CurPos := 0; PutStr('1111');
  Verdict(CurPos = 3, 'curseur sur le dernier trou');
  BackDel;
  Verdict((Cur[3] = -1) And (Cur[2] = 1), 'Retour arriere sur le dernier trou : il est efface (defaut du prototype)');
  PutAt(3, 1);
  ValidateGuess; RunSteps;
  Verdict((NRows = 1) And (RowB[0] = 2) And (RowW[0] = 0) And (State = S_EDIT), 'essai 1111 pour 1123 : 2 noires');
  Hint; RunSteps;
  A := CodeOfCur;
  Verdict((Hints = 1) And (Fbk(CodeOfStr('1111'), A) = 2 * 8) And (State = S_EDIT),
          'indice ' + CodeStr(A) + ' compatible avec la fiche (' + NStr(SN) + ' codes possibles)');
  For J := 2 To 8 Do
  Begin
    ClearCur; PutStr('4455'); ValidateGuess; RunSteps;
  End;
  Verdict((State = S_OVER) And (GameRes = R_FAILED) And (NRows = 8), 'perdu apres 8 essais');
  B := 0;
  For K := 1 To 30 Do GameStep(0);
  Verdict(CacheOff >= 260, 'le cache glisse et montre le code');
  NewGame;
  For K := 0 To 4 Do Secret[K] := 0;
  Secret[0] := 6; Secret[1] := 5; Secret[2] := 4; Secret[3] := 6;
  PutStr('6546'); ValidateGuess; RunSteps;
  Verdict((State = S_OVER) And (GameRes = R_FOUND) And (NRows = 1) And (LastMedal = 1),
          'trouve au premier essai : gagne, trophee d''or, ' + NStr(LastScore) + ' points');
  SetCfg(4, 6, 1, 1, 10);
  NewGame;
  For K := 0 To 4 Do Secret[K] := 0;
  Secret[0] := 3; Secret[1] := 0; Secret[2] := 0; Secret[3] := 3;
  PutAt(0, 3); PutAt(3, 3); ValidateGuess; RunSteps;
  Verdict((GameRes = R_FOUND) And (RowB[0] = 4), 'trous vides permis : 3--3 trouve (vides comptes comme une couleur)');
  { 6 : mode inverse }
  Log('6. Mode inverse');
  Mode := 1; ManFb := 0;
  SetCfg(4, 6, 1, 0, 10);
  Bad := 0; N := 0;
  For J := 1 To 12 Do
  Begin
    NewGame;
    A := RandomCode;
    For K := 0 To 3 Do PutAt(K, Dig[A * 5 + K]);
    ValidateCode; RunSteps;
    If (State <> S_OVER) Or (GameRes <> R_FOUND) Or (NRows > 5) Or (SecretIdx <> A) Then Inc(Bad);
    N := MaxI(N, NRows);
  End;
  Verdict(Bad = 0, '12 codes du joueur, fiches calculees : trouves en ' + IStr(N) + ' essais au plus');
  ManFb := 1;
  NewGame;
  PutStr('2316'); ValidateCode; RunSteps;
  Verdict(State = S_FICHE, 'fiches donnees : l''ordinateur attend la fiche de ' + CodeStr(PendIdx));
  A := Fbk(PendIdx, SecretIdx);
  GivB := (A Div 8 + 1) Mod (OptH + 1); GivW := 0;
  GiveFiche;
  Verdict((State = S_FICHE) And (NRows = 0), 'fiche fausse refusee (verifiee contre le code 2316)');
  J := 0;
  While (State = S_FICHE) And (J < 12) Do
  Begin
    A := Fbk(PendIdx, SecretIdx);
    GivB := A Div 8; GivW := A Mod 8;
    GiveFiche; RunSteps;
    Inc(J);
  End;
  Verdict((State = S_OVER) And (GameRes = R_FOUND), 'fiches exactes : code 2316 trouve en ' + IStr(NRows) + ' essais');
  NewGame;
  ValidateCode; RunSteps;
  Verdict((SecKnown = 0) And (State = S_FICHE), 'code garde en tete : fiches non verifiees');
  GivB := 0; GivW := 0; GiveFiche; RunSteps;
  { aucune couleur de chaque essai n'est dans le code : les couleurs s'epuisent }
  K := 0;
  While (State = S_FICHE) And (K < 10) Do
  Begin
    GivB := 0; GivW := 0; GiveFiche; RunSteps;
    Inc(K);
  End;
  Verdict((State = S_OVER) And (GameRes = R_LIAR), 'fiches incoherentes detectees apres ' + IStr(NRows) + ' essais');
  Undo;
  Verdict((State = S_FICHE) And (GameRes = R_NONE), 'Ctrl+Z reprend la derniere fiche (essai ' + IStr(NRows + 1) + ')');
  { 7 : demonstration }
  Log('7. Demonstration');
  Mode := 0; Demo := 1;
  SetCfg(4, 6, 1, 0, 10);
  NewGame; RunSteps;
  Verdict((State = S_OVER) And (GameRes = R_FOUND) And (NRows <= 5), '/AUTO : code ' + CodeStr(SecretIdx) +
          ' trouve en ' + IStr(NRows) + ' essais');
  Demo := 0;
  { 8 : GAMERS.DLL }
  Log('8. GAMERS.DLL');
  GmLoad;
  If GmMod = 0 Then Log('  (GAMERS.DLL absente : essais de la DLL sautes)')
  Else
  Begin
    TestMode := 0;
    Fn := ProcOf(GmMod, 'GmTrophies');
    Tr0 := DllCall(Fn, 1, 0, 0, 0);
    Gm0 := GmBest;
    Mode := 0;
    SetCfg(5, 8, 1, 1, 12);
    NewGame;
    For K := 0 To 4 Do Secret[K] := 0;
    Secret[0] := 8; Secret[1] := 7; Secret[2] := 0; Secret[3] := 1; Secret[4] := 2;
    PutStr('87012');
    Verdict(GmId >= 0, 'GmGameStart au premier pion : identifiant ' + IStr(GmId) + ' (joueur ' + PlayerNm + ')');
    ValidateGuess; RunSteps;
    Verdict(DllCall(Fn, 1, 0, 0, 0) = Tr0 + 1, 'GmAward : un trophee d''or de plus');
    Verdict((LastScore > 0) And (GmBest >= LastScore), 'GmBestScore : record ' + NStr(GmBest) + ' (partie : ' + NStr(LastScore) + ')');
    TestMode := 1;
  End;
  Log('MASTERMD /TEST : ' + IStr(TOk) + ' essais reussis, ' + IStr(TBad) + ' echecs, ' + IStr((NowMs - T0) Div 1000) +
      ' s');
  Log('MASTERMD /TEST : fin');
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
  MSep;
  MItem(MIS_TEXT, 0, CM_VALID, '~Valider' + Chr(9) + 'Entr' + #130 + 'e');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Effacer la rang' + #130 + 'e');
  MItem(MIS_TEXT, 0, CM_UNDO, '~Annuler' + Chr(9) + 'Ctrl+Z');
  MItem(MIS_TEXT, 0, CM_HINT, '~Indice' + Chr(9) + 'I');
  MItem(MIS_TEXT, 0, CM_RANDCODE, '~Code au hasard (mode inverse)' + Chr(9) + 'H');
  MItem(MIS_TEXT, 0, CM_GIVEUP, 'A~bandonner (montrer le code)');
  MSep;
  MItem(MIS_TEXT, 0, CM_STATS, '~Statistiques' + Chr(9) + 'F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_QUIT, '~Quitter');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Jeu');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_NORMAL, '~Vous cherchez le code');
  MItem(MIS_TEXT, 0, CM_REVERSE, 'L''~ordinateur cherche votre code');
  MSep;
  MItem(MIS_TEXT, 0, CM_FBAUTO, 'Fiches ~calcul' + #130 + 'es');
  MItem(MIS_TEXT, 0, CM_FBMAN, 'Fiches ~donn' + #130 + 'es par vous (v' + #130 + 'rifi' + #130 + 'es)');
  MSep;
  MItem(MIS_TEXT, 0, CM_DEMO, 'D' + #130 + '~monstration');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Options');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_H4, '~4 trous');
  MItem(MIS_TEXT, 0, CM_H5, '~5 trous');
  MSep;
  MItem(MIS_TEXT, 0, CM_C6, '~6 couleurs');
  MItem(MIS_TEXT, 0, CM_C8, '~8 couleurs');
  MSep;
  MItem(MIS_TEXT, 0, CM_REP, '~R' + #130 + 'p' + #130 + 'titions permises');
  MItem(MIS_TEXT, 0, CM_BLK, 'Trous ~vides permis');
  MSep;
  MItem(MIS_TEXT, 0, CM_T8, '8 ~essais');
  MItem(MIS_TEXT, 0, CM_T10, '1~0 essais');
  MItem(MIS_TEXT, 0, CM_T12, '1~2 essais');
  MSep;
  MItem(MIS_TEXT, 0, CM_DIGITS, '~Chiffres sur les pions (daltoniens)');
  MItem(MIS_TEXT, 0, CM_SOUND, '~Son');
  MenuClose;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, 'A~ide');
  MenuOpen;
  MItem(MIS_TEXT, 0, CM_RULES, '~R' + #138 + 'gles du jeu' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches et souris');
  MItem(MIS_TEXT, 0, CM_METHOD, '~M' + #130 + 'thode de l''ordinateur');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Ma' + #140 + 'tre du code');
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
  Flg, Sw, Sh, FrW, FrH, M, K, E, X, Y : LongInt;
  Dt : Array[0..15] Of Byte;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Seed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919;
  Msg := ''; LastMsg := '-'; Client := 0; Frame := 0; Demo := 0; Mode := 0; ManFb := 0;
  OptH := 4; OptC := 6; OptRep := 1; OptBlk := 0; OptT := 10; Digits := 0; SpaceDirty := 1;
  SoundOn := 1; SndCur := 0; SndEnd := 0; TestMode := 0; Dirty := 1; BackDirty := 1; LastBtn := -1; Modal := 0;
  MenuUp := 0; MenuStale := 0; WasActive := 1; CW := CWant; CH := CHWant; SelSym := 1; DragOn := 0;
  MdmFn := 0; FontH := 0; GmMod := 0; FnGmStart := 0; FnGmEnd := 0; FnGmAward := 0; FnGmBest := 0; FnGmPlayer := 0;
  GmId := -1; Reported := 1; Best := 0; PlayerNm := ''; Started := 0; State := S_OVER;
  StGames := 0; StWins := 0; StLoss := 0; StTries := 0; StBestT := 0; StBestMs := 0; StRGames := 0; StRFound := 0;
  StRTries := 0; StRBeat := 0; StHints := 0;
  For K := 0 To MaxRows Do StDist[K] := 0;
  For K := 0 To 15 Do SndLen[K] := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    For E := 1 To Length(S) Do S[E] := UpCase(S[E]);
    If (Length(S) > 6) And (Copy(S, 1, 6) = '/SEED:') Then Val(Copy(S, 7, 20), Seed, E);
    If S = '/AUTO' Then Demo := 1;
    If S = '/NOSOUND' Then SoundOn := 0;
    If S = '/TEST' Then TestMode := 1;
  End;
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
  Dummy := WinRegisterClass(Hab, Z('MASTERMD'), LongInt(@MainProc), 0, 0);
  Flg := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Flg), Z('MASTERMD'), Z2('Ma' + #140 + 'tre du code'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  M := WinCreateMenu(Frame, LongInt(@MenuT));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CWant; Rc[3] := CHWant;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  FrW := Rc[2] - Rc[0]; FrH := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - FrW) Div 2; Y := (Sh - FrH) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := Sh - FrH;
  NewGame;
  SetMarks;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, FrW, FrH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If InProgress Then Report(0, 0);
  Dummy := WinDestroyWindow(Frame);
END.
