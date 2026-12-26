{ CALC.PAS - Calculatrice d'OS/2-0 (Presentation Manager).

  Compilation : OS2PC CALC.PAS CALC.EXE

  Portage de la Calculatrice de Pasdows 95 (APPS/CALC.PAS, Win32) vers
  l'API d'OS/2 (PMWIN, PMGPI) et l'apparence de Warp 3 : fenetre standard
  a bordure de dialogue (titre, menu systeme, reduction, liste des
  fenetres), barre de menus PM (mnemoniques ~), boutons poussoirs en
  relief comme ceux de PMWIN (blanc, noir, gris fonce), affichage en creux
  comme une zone de saisie, boite A propos WinMessageBox et presse-papiers
  de PM (CF_TEXT). OS/2 Warp 3 n'avait pas de calculatrice : celle-ci est
  dans le dossier Productivite du dossier Systeme OS2-Zero.

  Comme la Calculatrice de Pasdows 95 en mode Standard : affichage,
  indicateur de memoire, touches Retour arriere, CE et C, memoire (MC,
  MR, MS, M+), chiffres, virgule, +/-, les quatre operations, racine
  carree, pourcentage, inverse (1/x) et egal (repete la derniere
  operation). Chiffres et fonctions en bleu, operations et memoire en
  rouge (teintes foncees : lisibles sur le gris, meme en VGA 16 couleurs).

  Clavier : chiffres, virgule ou point, + - * /, Entree ou = (egal), @
  (racine carree), % , R (1/x), F9 (+/-), Retour arriere, Suppr (CE),
  Echap (C), Ctrl+L (MC), Ctrl+R (MR), Ctrl+M (MS), Ctrl+P (M+),
  Ctrl+C (Copier), Ctrl+V (Coller : le texte est tape touche par touche).

  Le separateur decimal suit le carnet Pays (OS2.INI, PM_National,
  sDecimal ; sinon DosQueryCtryInfo) et l'interface la variable LANGUAGE
  de CONFIG.SYS (FR, EN, GR, IT, SP). Calcul en double precision,
  affichage sur 15 chiffres significatifs (notation scientifique au-dela) ;
  les exceptions du coprocesseur sont masquees (un depassement donne un
  message, jamais une TRAP 0010).

  Cinq modes, choisis par le menu Affichage (coche sur le mode courant) ;
  chacun a sa disposition de boutons et la fenetre change de taille (elle
  tient toujours dans un ecran de 640 x 480). Le mode choisi, l'unite des
  angles, la base et la taille du mode Programmeur, les periodes par an,
  le mode Debut et les taux des taxes du mode Financier sont retenus dans
  OS2.INI (application OS2CALC). Le mode Standard est celui de Pasdows 95,
  inchange.

  Mode Scientifique : priorite des operateurs (x^y et x^1/y, puis * / Mod,
  puis + -) et parentheses, evaluees par deux piles (valeurs et
  operateurs, comme l'algorithme de la gare de triage) ; l'expression en
  cours est affichee au-dessus du nombre ("2 + 3 * sin(30)"), le nombre de
  parentheses ouvertes a gauche. Fonctions : sin, cos, tan et leurs
  inverses (Inv) et hyperboliques (Hyp), en degres, radians ou grades
  (les multiples exacts de 90 degres donnent des valeurs exactes), x^2,
  x^3, x^y, x^1/y (racine y-ieme, aussi d'un nombre negatif si y est un
  entier impair), racine carree, 10^x, e^x, log, ln, n!, 1/x, |x|, Int,
  Frac, dms (degres decimaux -> degres.minutes secondes ; Inv : l'inverse),
  pi, e, Exp (saisie d'un exposant), F-E (notation scientifique forcee),
  Mod, pourcentage et memoire (MC, MR, MS, M+, M-). Les puissances entieres
  sont calculees par multiplications (2^10 = 1024 exactement).

  Mode Financier : valeur temporelle de l'argent (touches N, I/an, PV, PMT,
  FV, P/an et Debut). Un nombre tape (ou calcule) puis une de ces touches
  le memorise ; la touche pressee juste apres une autre touche financiere
  calcule la valeur manquante (PV, PMT, FV directement, N par logarithme,
  I/an par la methode de Newton). Convention des signes : l'argent recu
  est positif, l'argent verse negatif. Amortissement (Int, Cap, Solde de
  la periode affichee), variation en pourcentage (a Var% b), marge (cout
  Marge % = prix de vente) et majoration (cout Major. % = prix), taxes
  (+Taxes, -Taxes : deux taux configurables, TPS 5 % et TVQ 9,975 % par
  defaut ; 0 au second pour une seule taxe comme la TVA), conversion de
  taux nominal et effectif (Nom>Eff, Eff>Nom, selon P/an). Les registres
  et le resultat de la derniere operation financiere sont affiches sous
  le nombre.

  Mode Programmeur : entiers signes de 64, 32, 16 ou 8 bits (Qword, Dword,
  Word, Byte) en hexadecimal, decimal, octal ou binaire ; la valeur est
  affichee dans les quatre bases a la fois et bit par bit (un clic sur un
  bit l'inverse, un clic sur une ligne HEX, DEC, OCT ou BIN choisit la
  base). Operations de gauche a droite : + - * / (division entiere),
  Mod, And, Or, Xor, Nand, Nor, Lsh, Rsh (decalage qui garde le signe),
  et Not, RoL, RoR (rotation d'un bit dans la taille choisie), +/-,
  memoire. Les chiffres A a F (et 8, 9, 2 a 7) ne sont actifs que dans
  les bases qui les ont. Calcul en Int64 : le resultat est ramene a la
  taille choisie (comme un registre du processeur), la saisie refuse un
  chiffre qui deborderait ; la division par zero donne un message.

  Mode Romain (demande 232) : calcul en chiffres romains. Touches I V X
  L C D M (et les lettres i v x l c d m au clavier), + - * / =, Retour
  arriere, CE, C, memoire (MC, MR, MS, M+, M-) et Barre (x1000, touche _
  ou F2). L'afficheur montre le nombre romain ; dessous, son equivalent
  decimal ("VIII = 8") et, apres une division, le reste ; au-dessus,
  l'operation en cours ("III + V =").

  Regles de saisie : seule la forme canonique (soustractive) est acceptee,
  celle des nombres de 1 a 3999 ecrits par milliers, centaines, dizaines
  et unites (M, CM, D, CD, C, XC, L, XL, X, IX, V, IV, I). Une lettre qui
  rendrait le nombre non canonique (IIII, VX, IL, IIV, IXI, VV, MMMM...)
  est refusee : bip et message dans l'afficheur. Toute forme canonique se
  tape lettre par lettre, car tous ses debuts sont aussi canoniques.

  Limites : pas de zero ni de negatif en romain. Un resultat nul s'affiche
  "nulla" (le mot des Romains ; il sert aussi d'operande, nulla + V = V),
  un resultat negatif donne "Negatif impossible", un resultat trop grand
  "Hors limites". La division est entiere : quotient affiche et reste
  montre dessous ("C / VII = XIV, reste II"). Grands nombres (menu
  Affichage, coche par defaut, retenu dans OS2.INI) : au-dela de 3999, la
  partie des milliers est ecrite avec un vinculum (barre au-dessus = fois
  1000), jusqu'a 3 999 999 (MMMCMXCIX barre suivi de CMXCIX) ; sans cette
  option, la limite est 3999. Pour taper un nombre barre : Barre, les
  lettres des milliers, Barre, puis le reste. En texte (presse-papiers),
  la partie barree s'ecrit entre parentheses : (XII)CCXXXIV = 12234.

  Presse-papiers : Copier donne le nombre romain ("nulla" pour 0) ; Coller
  accepte un nombre romain, avec ou sans partie entre parentheses, un
  nombre decimal (converti) ou une operation ("III + V ="). Un nombre colle
  qui n'est pas canonique est lu a la facon classique (une lettre plus
  petite que la suivante se soustrait) puis recrit en forme canonique, avec
  un message ("IIII corrige en IV"). Passer a un autre mode garde la valeur
  (entier decimal) ; passer au mode Romain garde un entier de 0 a la
  limite, sinon la valeur devient nulla avec un message.

  /TEST : essais des cinq modes sans fenetre (resultats sur le port
  serie COM1, puis fin du programme). }

Program Calc;

{$R-,S-,I-}

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_NEWLINE = $08; VK_ESC = $0F; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F7 = $26; VK_F8 = $27;
  VK_F9 = $28; VK_F12 = $2B;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_PALEGRAY = 15;
  DT_LEFT = 0; DT_CENTER = $100; DT_RIGHT = $200; DT_VCENTER = $400;
  { touches : fonctions (identifiants des boutons et du clavier) ; 0 a 15 :
    chiffres (A a F en mode Programmeur) }
  kBack = 20; kCE = 21; kC = 22; kMC = 23; kMR = 24; kMS = 25; kMP = 26;
  kDiv = 27; kMul = 28; kSub = 29; kAdd = 30; kEq = 31; kSqrt = 32;
  kPct = 33; kInv = 34; kNeg = 35; kDot = 36; kMM = 37;
  { mode Scientifique }
  kSin = 40; kCos = 41; kTan = 42; kSq = 43; kCube = 44; kPow = 45; kRoot = 46;
  kTenX = 47; kExpX = 48; kLog = 49; kLn = 50; kFact = 51; kAbs = 52; kInt = 53;
  kFrac = 54; kPi = 55; kE = 56; kExp = 57; kMod = 58; kLPar = 59; kRPar = 60;
  kDeg = 61; kRad = 62; kGrad = 63; kInvT = 64; kHyp = 65; kFE = 66; kDms = 67;
  { mode Financier }
  kN = 70; kIY = 71; kPV = 72; kPMT = 73; kFV = 74; kPY = 75; kBeg = 76; kRAZ = 77;
  kAmInt = 78; kAmCap = 79; kAmBal = 80; kVarP = 81; kMarg = 82; kMaj = 83;
  kTaxP = 84; kTaxM = 85; kTx1 = 86; kTx2 = 87; kNomEff = 88; kEffNom = 89;
  { mode Programmeur }
  kAnd = 90; kOr = 91; kXor = 92; kNot = 93; kNand = 94; kNor = 95; kLsh = 96;
  kRsh = 97; kRol = 98; kRor = 99; kHex = 100; kDec = 101; kOct = 102; kBin = 103;
  kQw = 104; kDw = 105; kWd = 106; kBy = 107;
  { mode Romain : chiffres I V X L C D M et barre (vinculum, x1000) }
  kRI = 110; kRV = 111; kRX = 112; kRL = 113; kRC = 114; kRD = 115; kRM = 116; kBar = 117;
  { menus }
  idEdit = 100; idCopy = 101; idPaste = 102;
  idView = 110; idStd = 111; idSci = 112; idFin = 113; idPrg = 114;
  idRom = 115; idBig = 116;
  idHelpM = 120; idHelp = 121; idAbout = 122;
  MaxBtn = 64;
  { mode Programmeur : panneau des bits (2 lignes de 32 bits en deux
    moities de 16, cases de 12 points, groupes de 4 separes de 8 points) }
  BitPitch = 12; HalfW = 240;
  HexCh : String[16] = '0123456789ABCDEF';

Type
  PByte = ^Byte;
  PLong = ^LongInt;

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
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCtryInfo(Cb, Pcc, Pci, PcbActual : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuHw, Lang, Dummy : LongInt;
  DecSep : Char;
  NameZ, NameZ2, NameZ3, TxtBuf : Array[0..511] Of Byte;
  HelpBuf : Array[0..2047] Of Byte;
  HelpLen : LongInt;
  MenuT : Array[0..1023] Of Byte;
  MenuLen : LongInt;
  { boutons (disposition : origine en haut a gauche) }
  BX, BY, BW, BH, BK, BC : Array[0..MaxBtn - 1] Of LongInt;
  BT : Array[0..MaxBtn - 1] Of String[15];
  NBtn : LongInt;
  Pressed, Hot : LongInt;
  { mode : 0 Standard, 1 Scientifique, 2 Financier, 3 Programmeur ; taille
    de la zone client du mode, ecarts cadre - client ; 4 Romain }
  Mode, CliW, CliH, FrDW, FrDH : LongInt;
  TestMode : Boolean;
  { etat du calcul }
  Acc, Cur, MemV, LastVal : Double;
  Op, LastOp : LongInt;
  Entering, HaveLast, IsErr : Boolean;
  Disp : String;               { nombre en cours de saisie (sans le
                                 separateur final) }
  ErrMsg : String;
  CpuCw : Word;
  { mode Scientifique : piles des valeurs et des operateurs (kLPar :
    parenthese ouverte), expression affichee }
  AngU : LongInt;              { 0 degres, 1 radians, 2 grades }
  InvOn, HypOn, FEOn : Boolean;
  VStk : Array[0..47] Of Double;
  OStk, PStart : Array[0..47] Of LongInt;
  VN, ON, Depth, LastOpPos : LongInt;
  ExprS, OperTxt, EqTxt : String;
  LastWasOp, ShowEq : Boolean;
  { mode Financier : registres }
  TN, TI, TPV, TPMT, TFV, TPY, Tx1, Tx2 : Double;
  TBeg, FinLast : Boolean;
  FinInfo : String;
  { mode Programmeur }
  PCur, PAcc, PMem, PLastVal, One, MinusOne : Int64;
  POp, PLastOp, PBase, PWs : LongInt;
  PEnt, PHasOpd, PHaveLast : Boolean;
  { mode Romain : saisie (partie barree RHi, partie normale RLo), barre
    active, operation affichee, message, reste de la division (-1 :
    aucun), grands nombres (vinculum) permis }
  RHi, RLo, RExpr, RInfo : String;
  RBar, RomBig : Boolean;
  RRem : Double;

{ ------------------------------------------------------- utilitaires }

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

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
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

Function Z3(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ3), S);
  Z3 := LongInt(@NameZ3);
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

{ langue (LANGUAGE de CONFIG.SYS) et separateur decimal (carnet Pays) }
Procedure LangInit;
Var S : String; Cc : Array[0..1] Of LongInt; Ci : Array[0..15] Of LongInt; N : LongInt;
    B : Array[0..63] Of Byte;
Begin
  S := UpStr(GetEnvS('LANGUAGE'));
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  S := Copy(S, 1, 2);
  If (S = '') Or (S = 'FR') Then Lang := 0
  Else If (S = 'GR') Or (S = 'DE') Then Lang := 2
  Else If S = 'IT' Then Lang := 3
  Else If (S = 'SP') Or (S = 'ES') Then Lang := 4
  Else Lang := 1;
  DecSep := ',';
  { carnet Pays - Parametres : OS2.INI, PM_National, sDecimal }
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z('PM_National'), Z2('sDecimal'), 0, LongInt(@B), 8);
  If (B[0] > 32) And (B[0] < 127) Then DecSep := Chr(B[0])
  Else
  Begin
    { pays du systeme (COUNTRY= de CONFIG.SYS) : COUNTRYINFO.szDecimal }
    Cc[0] := 0; Cc[1] := 0;
    FillChar(Ci, SizeOf(Ci), 0);
    N := 0;
    If DosQueryCtryInfo(44, LongInt(@Cc), LongInt(@Ci), LongInt(@N)) = 0 Then
      If (RdB(LongInt(@Ci) + 19) > 32) And (RdB(LongInt(@Ci) + 19) < 127) Then
        DecSep := Chr(RdB(LongInt(@Ci) + 19));
  End;
End;

{ Texte dans la langue courante (page de codes 850) }
Function L(Fr, En, De, It, Es : String) : String;
Begin
  Case Lang Of
    1 : L := En;
    2 : L := De;
    3 : L := It;
    4 : L := Es;
  Else
    L := Fr;
  End;
End;

{ Texte en francais ou en anglais (autres langues : anglais) }
Function LF(Fr, En : String) : String;
Begin
  If Lang = 0 Then LF := Fr Else LF := En;
End;

Procedure Beep;
Begin
  If Client <> 0 Then Dummy := WinAlarm(HWND_DESKTOP, 2);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ ------------------------------------------------- nombres et texte }

{ Les N derniers chiffres de l'entier V (V >= 0, exact en double) }
Function Digits(V : Double; N : LongInt) : String;
Var S : String; Q, D : Double; I : LongInt;
Begin
  S := '';
  For I := 1 To N Do
  Begin
    Q := Int(V / 10);
    D := V - Q * 10;
    If D < 0 Then D := 0;
    If D > 9 Then D := 9;
    S := Chr(48 + Trunc(D + 0.5)) + S;
    V := Q;
  End;
  Digits := S;
End;

Function Pow10(N : LongInt) : Double;
Var R : Double; I : LongInt;
Begin
  R := 1;
  If N > 400 Then N := 400;
  If N < -400 Then N := -400;
  If N >= 0 Then
    For I := 1 To N Do R := R * 10
  Else
    For I := 1 To -N Do R := R / 10;
  Pow10 := R;
End;

Function StripZeros(S : String) : String;
Begin
  While (Length(S) > 0) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
  StripZeros := S;
End;

{ valeur hors des limites (depassement, infini, NaN) }
Function BadNum(X : Double) : Boolean;
Begin
  BadNum := Not ((X <= 1E300) And (X >= -1E300));
End;

{ Nombre affiche comme la Calculatrice de Pasdows 95 : Nd chiffres
  significatifs (15 a l'affichage), separateur decimal toujours present
  ("12,"), notation scientifique "1,5e+020" (au-dela de Nd chiffres, ou
  toujours si ForceE : touche F-E du mode Scientifique) }
Function FmtNumG(X : Double; Nd : LongInt; ForceE : Boolean) : String;
Var Neg : Boolean; E, Dc, N : LongInt; M, V : Double; S, IP, FP, R : String;
Begin
  If X = 0 Then
  Begin
    FmtNumG := '0' + DecSep;
    Exit;
  End;
  If BadNum(X) Then
  Begin
    FmtNumG := '0' + DecSep;
    Exit;
  End;
  Neg := X < 0;
  X := Abs(X);
  { exposant decimal : 1 <= X / 10^E < 10 }
  M := X; E := 0;
  While M >= 10 Do
  Begin
    M := M / 10; Inc(E);
  End;
  While (M < 1) And (E > -400) Do
  Begin
    M := M * 10; Dec(E);
  End;
  If (E >= Nd) Or (E < -Nd) Or ForceE Then
  Begin
    V := Int(M * Pow10(Nd - 1) + 0.5);
    If V >= Pow10(Nd) Then
    Begin
      V := Int(V / 10 + 0.5); Inc(E);
    End;
    S := Digits(V, Nd);
    R := S[1] + DecSep + StripZeros(Copy(S, 2, Nd - 1)) + 'e';
    If E < 0 Then R := R + '-' Else R := R + '+';
    S := Digits(Abs(E), 3);
    R := R + S;
  End
  Else
  Begin
    Dc := Nd - 1 - E;
    V := Int(X * Pow10(Dc) + 0.5);
    If V >= Pow10(Nd) Then
    Begin
      Dec(Dc);
      V := Int(X * Pow10(Dc) + 0.5);
    End;
    If Dc < 0 Then Dc := 0;
    N := Dc + 1;
    If N < Nd Then N := Nd;
    S := Digits(V, N);
    IP := Copy(S, 1, N - Dc);
    FP := StripZeros(Copy(S, N - Dc + 1, Dc));
    While (Length(IP) > 1) And (IP[1] = '0') Do Delete(IP, 1, 1);
    R := IP + DecSep + FP;
  End;
  If Neg Then R := '-' + R;
  FmtNumG := R;
End;

Function FmtNum(X : Double) : String;
Begin
  FmtNum := FmtNumG(X, 15, (Mode = 1) And FEOn);
End;

{ nombre sans le separateur decimal final ("12," -> "12") }
Function NoSep(S : String) : String;
Begin
  If (Length(S) > 0) And (S[Length(S)] = DecSep) Then Delete(S, Length(S), 1);
  NoSep := S;
End;

Function NumTxt(X : Double) : String;
Begin
  NumTxt := NoSep(FmtNum(X));
End;

{ nombre court (10 chiffres : registres du mode Financier) }
Function ShortNum(X : Double) : String;
Begin
  ShortNum := NoSep(FmtNumG(X, 10, False));
End;

{ somme d'argent : arrondie au centieme, toujours deux decimales }
Function Money(X : Double) : String;
Var S : String; P : LongInt; Neg : Boolean;
Begin
  If BadNum(X) Or (Abs(X) >= 1E13) Then
  Begin
    Money := ShortNum(X);
    Exit;
  End;
  Neg := X < 0;
  X := Int(Abs(X) * 100 + 0.5) / 100;
  S := NoSep(FmtNumG(X, 15, False));
  P := Pos(DecSep, S);
  If P = 0 Then S := S + DecSep + '00'
  Else If Length(S) - P = 1 Then S := S + '0'
  Else If Length(S) - P > 2 Then S := Copy(S, 1, P + 2);
  If Neg And (X <> 0) Then S := '-' + S;
  Money := S;
End;

{ Valeur d'un texte de nombre (separateur '.' ou ',', exposant 'e') }
Function ParseNum(S : String) : Double;
Var I, E, ES : LongInt; V, F : Double; Neg, InFrac, Done : Boolean; C : Char;
Begin
  V := 0; F := 1; Neg := False; InFrac := False; E := 0; ES := 1; Done := False;
  I := 1;
  If (Length(S) > 0) And (S[1] = '-') Then
  Begin
    Neg := True; I := 2;
  End;
  While (I <= Length(S)) And Not Done Do
  Begin
    C := S[I];
    If (C >= '0') And (C <= '9') Then
    Begin
      If InFrac Then
      Begin
        F := F / 10;
        V := V + (Ord(C) - 48) * F;
      End
      Else V := V * 10 + (Ord(C) - 48);
    End
    Else If (C = '.') Or (C = ',') Then InFrac := True
    Else If (C = 'e') Or (C = 'E') Then
    Begin
      Inc(I);
      If (I <= Length(S)) And (S[I] = '-') Then ES := -1;
      If (I <= Length(S)) And ((S[I] = '-') Or (S[I] = '+')) Then Inc(I);
      While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
      Begin
        If E < 1000 Then E := E * 10 + Ord(S[I]) - 48;
        Inc(I);
      End;
      V := V * Pow10(E * ES);
      Done := True;
    End;
    Inc(I);
  End;
  If Neg Then V := -V;
  ParseNum := V;
End;

{ ------------------------------------------------- chiffres romains }

{ nombre romain canonique de N (1 a 3999 ; 0 : chaine vide) }
Function ToRoman(N : LongInt) : String;
Const
  RV : Array[0..12] Of LongInt = (1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1);
  RS : Array[0..12] Of String[2] = ('M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I');
Var S : String; I : LongInt;
Begin
  S := '';
  If (N > 0) And (N <= 3999) Then
    For I := 0 To 12 Do
      While N >= RV[I] Do
      Begin
        S := S + RS[I];
        N := N - RV[I];
      End;
  ToRoman := S;
End;

{ valeur d'une lettre romaine (majuscule ou minuscule ; 0 : aucune) }
Function RomDigit(C : Char) : LongInt;
Begin
  Case UpCase(C) Of
    'I' : RomDigit := 1;
    'V' : RomDigit := 5;
    'X' : RomDigit := 10;
    'L' : RomDigit := 50;
    'C' : RomDigit := 100;
    'D' : RomDigit := 500;
    'M' : RomDigit := 1000;
  Else
    RomDigit := 0;
  End;
End;

{ lecture classique (tolerante) : une lettre plus petite que la suivante
  se soustrait, sinon elle s'ajoute ; -1 : texte vide ou autre caractere }
Function RomLoose(S : String) : LongInt;
Var I, V, Nx, R : LongInt; Bad : Boolean;
Begin
  R := 0;
  Bad := (S = '') Or (Length(S) > 60);
  I := 1;
  { R peut etre negatif en cours de route (IV : -1 puis +5) }
  While Not Bad And (I <= Length(S)) Do
  Begin
    V := RomDigit(S[I]);
    If V = 0 Then Bad := True
    Else
    Begin
      If I < Length(S) Then Nx := RomDigit(S[I + 1]) Else Nx := 0;
      If V < Nx Then R := R - V Else R := R + V;
      Inc(I);
    End;
  End;
  If Bad Or (R <= 0) Then R := -1;
  RomLoose := R;
End;

{ valeur d'un nombre romain canonique (majuscules) de 1 a 3999 ; texte
  vide : 0 ; autre texte (non canonique) : -1 }
Function RomStrict(S : String) : LongInt;
Var V : LongInt;
Begin
  If S = '' Then
  Begin
    RomStrict := 0;
    Exit;
  End;
  V := RomLoose(S);
  If (V >= 1) And (V <= 3999) And (ToRoman(V) = S) Then RomStrict := V
  Else RomStrict := -1;
End;

{ plus grand nombre permis : 3999, ou 3 999 999 avec le vinculum }
Function RomLimit : Double;
Begin
  If RomBig Then RomLimit := 3999999.0 Else RomLimit := 3999.0;
End;

{ parties d'un entier de 0 a 3 999 999 : barree (milliers, au-dela de
  3999 seulement) et normale }
Procedure RomParts(V : Double; Var Hi, Lo : String);
Var N : LongInt;
Begin
  Hi := ''; Lo := '';
  If (V < 1) Or (V > 3999999.0) Then Exit;
  N := Trunc(V);
  If N < 4000 Then Lo := ToRoman(N)
  Else
  Begin
    Hi := ToRoman(N Div 1000);
    Lo := ToRoman(N Mod 1000);
  End;
End;

{ texte d'un nombre romain ("nulla" pour 0 ; partie barree entre
  parentheses : (XII)CCXXXIV) }
Function RomTxt(V : Double) : String;
Var Hi, Lo : String;
Begin
  RomParts(V, Hi, Lo);
  If (Hi = '') And (Lo = '') Then RomTxt := 'nulla'
  Else If Hi <> '' Then RomTxt := '(' + Hi + ')' + Lo
  Else RomTxt := Lo;
End;

{ valeur du nombre en cours de saisie }
Function RomEntVal : Double;
Var H, Lw : LongInt;
Begin
  H := RomStrict(RHi); Lw := RomStrict(RLo);
  If H < 0 Then H := 0;
  If Lw < 0 Then Lw := 0;
  RomEntVal := H * 1000.0 + Lw;
End;

{ texte du nombre en cours de saisie }
Function RomEntTxt : String;
Begin
  If (RHi = '') And (RLo = '') Then RomEntTxt := 'nulla'
  Else If RHi <> '' Then RomEntTxt := '(' + RHi + ')' + RLo
  Else RomEntTxt := RLo;
End;

{ Texte de l'affichage }
Function DispText : String;
Var P : LongInt; S : String;
Begin
  If IsErr Then DispText := ErrMsg
  Else If Entering Then
  Begin
    If Pos(DecSep, Disp) > 0 Then DispText := Disp
    Else
    Begin
      P := Pos('e', Disp);
      If P > 0 Then
      Begin
        { exposant en cours de saisie (mode Scientifique) : "1,e+5" }
        S := Disp;
        Insert(DecSep, S, P);
        DispText := S;
      End
      Else DispText := Disp + DecSep;
    End;
  End
  Else DispText := FmtNum(Cur);
End;

Function CurVal : Double;
Begin
  If Entering Then
  Begin
    If Mode = 4 Then CurVal := RomEntVal Else CurVal := ParseNum(Disp);
  End
  Else CurVal := Cur;
End;

{ ----------------------------------------------- entiers 64 bits }

{ masque de la taille choisie (Qword : tous les bits) }
Function PMask : Int64;
Begin
  If PWs >= 64 Then PMask := MinusOne Else PMask := (One Shl PWs) - One;
End;

{ valeur ramenee a la taille choisie, signe etendu sur 64 bits }
Function PNorm(V : Int64) : Int64;
Var M : Int64;
Begin
  If PWs < 64 Then
  Begin
    M := PMask;
    V := V And M;
    If ((V Shr (PWs - 1)) And One) <> 0 Then V := V - (One Shl PWs);
  End;
  PNorm := V;
End;

{ texte non signe de V dans la base B (chiffres 0-9, A-F) }
Function UStr(V : Int64; B : LongInt) : String;
Var U, BB, Q : QWord; S : String; D : LongInt;
Begin
  U := V; BB := B; S := '';
  Repeat
    Q := U Div BB;
    D := LongInt(U - Q * BB);
    S := HexCh[D + 1] + S;
    U := Q;
  Until U = 0;
  UStr := S;
End;

{ texte de la valeur dans la base B : decimal signe, autres bases : les
  bits de la taille choisie }
Function PStr(V : Int64; B : LongInt) : String;
Var Z0 : Int64;
Begin
  Z0 := 0;
  If B = 10 Then
  Begin
    If V < Z0 Then PStr := '-' + UStr(Z0 - V, 10) Else PStr := UStr(V, 10);
  End
  Else PStr := UStr(V And PMask, B);
End;

{ entier 64 bits -> double (par morceaux de 16 bits) }
Function I64ToDbl(V : Int64) : Double;
Var Neg : Boolean; U : QWord; W0, W1, W2, W3 : LongInt; D : Double; Z0 : Int64;
Begin
  Z0 := 0;
  Neg := V < Z0;
  U := V;
  If Neg Then U := Z0 - V;
  W0 := LongInt(U And 65535);
  W1 := LongInt((U Shr 16) And 65535);
  W2 := LongInt((U Shr 32) And 65535);
  W3 := LongInt((U Shr 48) And 65535);
  D := ((W3 * 65536.0 + W2) * 65536.0 + W1) * 65536.0 + W0;
  If Neg Then D := -D;
  I64ToDbl := D;
End;

{ double -> entier 64 bits (partie entiere ; hors de +-9,2e18 : 0) ; Trunc
  d'OS2PC ne rend que 32 bits : conversion par morceaux de 16 bits }
Function DblToI64(X : Double) : Int64;
Var Neg : Boolean; W0, W1, W2, W3 : LongInt; T, V : Int64;
Begin
  V := 0;
  If Not BadNum(X) And (Abs(X) < 9.2233720368547E18) Then
  Begin
    Neg := X < 0;
    X := Int(Abs(X));
    W3 := Trunc(Int(X / 281474976710656.0));
    X := X - W3 * 281474976710656.0;
    W2 := Trunc(Int(X / 4294967296.0));
    X := X - W2 * 4294967296.0;
    W1 := Trunc(Int(X / 65536.0));
    W0 := Trunc(X - W1 * 65536.0);
    T := W3; V := T Shl 48;
    T := W2; V := V Or (T Shl 32);
    T := W1; V := V Or (T Shl 16);
    T := W0; V := V Or T;
    If Neg Then V := 0 - V;
  End;
  DblToI64 := V;
End;

{ ------------------------------------------------------------- calcul }

Procedure SetErr(M : String);
Begin
  IsErr := True; ErrMsg := M;
  Entering := False; Op := 0; HaveLast := False;
  { mode Scientifique : expression abandonnee ; mode Programmeur }
  VN := 0; ON := 0; Depth := 0; ExprS := ''; OperTxt := ''; ShowEq := False; LastWasOp := False;
  POp := 0; PEnt := False; PHaveLast := False;
  { mode Romain : l'operation reste affichee, la saisie est abandonnee }
  RRem := -1; RBar := False; RInfo := '';
End;

Function DivZero : String;
Begin
  DivZero := L('Impossible de diviser par z'#130'ro.', 'Cannot divide by zero.',
               'Division durch Null nicht m'#148'glich.', 'Impossibile dividere per zero.',
               'No se puede dividir por cero.');
End;

Function OverMsg : String;
Begin
  OverMsg := L('D'#130'passement de capacit'#130'.', 'Overflow.', #154'berlauf.', 'Overflow.',
               'Desbordamiento.');
End;

Function InvMsg : String;
Begin
  InvMsg := L('Entr'#130'e non valide pour la fonction.',
              'Invalid input for function.',
              'Ung'#129'ltige Eingabe f'#129'r die Funktion.',
              'Input non valido per la funzione.',
              'Entrada no v'#160'lida para la funci'#162'n.');
End;

Function NoSolMsg : String;
Begin
  NoSolMsg := L('Aucune solution.', 'No solution.', 'Keine L'#148'sung.', 'Nessuna soluzione.',
                'Sin soluci'#162'n.');
End;

Function IsIntD(X : Double) : Boolean;
Begin
  IsIntD := (Abs(X) < 1E15) And (Int(X) = X);
End;

{ x^y : puissances entieres par multiplications (exactes), sinon
  exp(y ln x) ; x < 0 et y non entier : entree non valide }
Function PowXY(X, Y : Double) : Double;
Var R, B, T : Double; N : LongInt; Neg, Over : Boolean;
Begin
  PowXY := 0;
  If Y = 0 Then
  Begin
    PowXY := 1;
    Exit;
  End;
  If X = 0 Then
  Begin
    If Y < 0 Then SetErr(DivZero);
    Exit;
  End;
  If IsIntD(Y) And (Abs(Y) < 2147483647.0) Then
  Begin
    N := Trunc(Abs(Y));
    R := 1; B := X; Over := False;
    While (N > 0) And Not Over Do
    Begin
      If (N And 1) <> 0 Then R := R * B;
      If BadNum(R) Then Over := True;
      N := N Shr 1;
      If N > 0 Then
      Begin
        If Abs(B) > 1E154 Then Over := True Else B := B * B;
      End;
    End;
    If Over Then
    Begin
      If Y > 0 Then SetErr(OverMsg)
      Else PowXY := 0;
      Exit;
    End;
    If Y < 0 Then R := 1 / R;
    PowXY := R;
    Exit;
  End;
  Neg := False;
  If X < 0 Then
  Begin
    If IsIntD(Y) Then
    Begin
      Neg := Frac(Y / 2) <> 0;
      X := -X;
    End
    Else
    Begin
      SetErr(InvMsg);
      Exit;
    End;
  End;
  T := Y * Ln(X);
  If T > 709 Then
  Begin
    SetErr(OverMsg);
    Exit;
  End;
  If T < -745 Then R := 0 Else R := Exp(T);
  If Neg Then R := -R;
  PowXY := R;
End;

{ racine y-ieme de x (x < 0 : y entier impair) }
Function RootXY(X, Y : Double) : Double;
Begin
  RootXY := 0;
  If Y = 0 Then
  Begin
    SetErr(InvMsg);
    Exit;
  End;
  If X < 0 Then
  Begin
    If IsIntD(Y) And (Frac(Y / 2) <> 0) Then RootXY := -PowXY(-X, 1 / Y)
    Else SetErr(InvMsg);
  End
  Else RootXY := PowXY(X, 1 / Y);
End;

Function Calc2(A : Double; O : LongInt; B : Double) : Double;
Var R : Double;
Begin
  R := 0;
  Case O Of
    kAdd : R := A + B;
    kSub : R := A - B;
    kMul : R := A * B;
    kDiv :
      If B = 0 Then SetErr(DivZero)
      Else R := A / B;
    kMod :
      If B = 0 Then SetErr(DivZero)
      Else If BadNum(A / B) Or (Abs(A / B) >= 1E18) Then R := 0
      Else R := A - B * Int(A / B);
    kPow : R := PowXY(A, B);
    kRoot : R := RootXY(A, B);
    { mode Financier : variation de A a B en %, marge, majoration }
    kVarP :
      If A = 0 Then SetErr(DivZero)
      Else R := (B - A) / A * 100;
    kMarg :
      If B = 100 Then SetErr(DivZero)
      Else R := A / (1 - B / 100);
    kMaj : R := A * (1 + B / 100);
  End;
  If Not IsErr And BadNum(R) Then
  Begin
    SetErr(OverMsg);
    R := 0;
  End;
  Calc2 := R;
End;

Procedure Key(K : LongInt);
Var V : Double; P : LongInt;
Begin
  If IsErr And (K <> kC) And (K <> kCE) Then
  Begin
    Beep;
    Exit;
  End;
  Case K Of
    0..9 :
    If Entering And (Pos('e', Disp) > 0) Then
    Begin
      { chiffres de l'exposant (mode Scientifique, touche Exp) : 3 au plus }
      If Length(Disp) - Pos('e', Disp) - 1 >= 3 Then Beep
      Else Disp := Disp + Chr(48 + K);
    End
    Else
    Begin
      If Not Entering Then
      Begin
        Disp := ''; Entering := True;
      End;
      If (Disp = '0') Or (Disp = '-0') Then Delete(Disp, Length(Disp), 1);
      If Length(Disp) < 32 Then Disp := Disp + Chr(48 + K)
      Else Beep;
      If Disp = '' Then Disp := '0';
    End;
    kDot :
    If Entering And (Pos('e', Disp) > 0) Then Beep
    Else
    Begin
      If Not Entering Then
      Begin
        Disp := '0'; Entering := True;
      End;
      If Pos(DecSep, Disp) = 0 Then Disp := Disp + DecSep;
    End;
    kBack :
      If Entering Then
      Begin
        Delete(Disp, Length(Disp), 1);
        If (Length(Disp) >= 2) And ((Disp[Length(Disp)] = '+') Or (Disp[Length(Disp)] = '-')) And
           (Disp[Length(Disp) - 1] = 'e') Then Delete(Disp, Length(Disp) - 1, 2);
        If (Disp = '') Or (Disp = '-') Then Disp := '0';
      End;
    kCE :
    Begin
      IsErr := False; Entering := False; Cur := 0;
    End;
    kC :
    Begin
      IsErr := False; Entering := False; Cur := 0; Acc := 0; Op := 0;
      HaveLast := False;
    End;
    kNeg :
      If Entering Then
      Begin
        P := Pos('e', Disp);
        If P > 0 Then
        Begin
          { signe de l'exposant }
          If (P < Length(Disp)) And (Disp[P + 1] = '-') Then Disp[P + 1] := '+'
          Else If P < Length(Disp) Then Disp[P + 1] := '-';
        End
        Else If (Length(Disp) > 0) And (Disp[1] = '-') Then Delete(Disp, 1, 1)
        Else Disp := '-' + Disp;
      End
      Else Cur := -Cur;
    kAdd, kSub, kMul, kDiv, kVarP, kMarg, kMaj :
    Begin
      V := CurVal;
      If (Op <> 0) And Entering Then Acc := Calc2(Acc, Op, V)
      Else If Op = 0 Then Acc := V;
      If Not IsErr Then
      Begin
        Cur := Acc; Op := K; Entering := False; HaveLast := False;
      End;
    End;
    kEq :
    Begin
      If Op <> 0 Then
      Begin
        V := CurVal;
        Cur := Calc2(Acc, Op, V);
        LastOp := Op; LastVal := V; HaveLast := True; Op := 0;
        Acc := Cur;
      End
      Else If HaveLast Then
      Begin
        Cur := Calc2(CurVal, LastOp, LastVal);
        Acc := Cur;
      End
      Else Cur := CurVal;
      Entering := False;
    End;
    kSqrt :
    Begin
      V := CurVal;
      If V < 0 Then SetErr(InvMsg)
      Else
      Begin
        Cur := Sqrt(V); Entering := False;
      End;
    End;
    kPct :
    Begin
      Cur := Acc * CurVal / 100; Entering := False;
    End;
    kInv :
    Begin
      V := CurVal;
      If V = 0 Then SetErr(DivZero)
      Else
      Begin
        Cur := 1 / V; Entering := False;
      End;
    End;
    kMC : MemV := 0;
    kMR :
    Begin
      Cur := MemV; Entering := False;
    End;
    kMS : MemV := CurVal;
    kMP : MemV := MemV + CurVal;
    kMM : MemV := MemV - CurVal;
  End;
  { depassement (1/x d'un tres petit nombre, %, M+, valeur collee...) }
  If Not IsErr And (BadNum(Cur) Or BadNum(Acc) Or BadNum(CurVal)) Then
  Begin
    SetErr(OverMsg);
    Cur := 0; Acc := 0;
  End;
  If BadNum(MemV) Then MemV := 0;
  Redraw;
End;

{ Caractere tape (clavier ou Coller) -> touche ; -1 si aucune }
Function CharKey(C : LongInt) : LongInt;
Begin
  Case C Of
    48..57 : CharKey := C - 48;
    46, 44 : CharKey := kDot;          { . , }
    43 : CharKey := kAdd;              { + }
    45 : CharKey := kSub;              { - }
    42 : CharKey := kMul;              { * }
    47 : CharKey := kDiv;              { / }
    61, 13 : CharKey := kEq;           { = Entree }
    64 : CharKey := kSqrt;             { @ }
    37 : CharKey := kPct;              { % }
    82, 114 : CharKey := kInv;         { R r }
    8 : CharKey := kBack;
    27 : CharKey := kC;
    12 : CharKey := kMC;               { Ctrl+L }
    18 : CharKey := kMR;               { Ctrl+R }
    16 : CharKey := kMP;               { Ctrl+P }
  Else
    CharKey := -1;
  End;
End;

{ ------------------------------------------------ mode Scientifique }

{ angle de l'unite courante -> radians, et l'inverse }
Function ToRad(X : Double) : Double;
Begin
  Case AngU Of
    0 : ToRad := X * Pi / 180;
    2 : ToRad := X * Pi / 200;
  Else
    ToRad := X;
  End;
End;

Function FromRad(X : Double) : Double;
Begin
  Case AngU Of
    0 : FromRad := X * 180 / Pi;
    2 : FromRad := X * 200 / Pi;
  Else
    FromRad := X;
  End;
End;

{ sinus (C = False) ou cosinus (C = True) dans l'unite courante ; en
  degres et en grades, les multiples d'un quart de tour sont exacts ;
  Ok = False : angle trop grand }
Function SinCosU(X : Double; C : Boolean; Var Ok : Boolean) : Double;
Var Q, R, Qt, S : Double; K : LongInt;
Begin
  SinCosU := 0;
  Ok := Abs(X) < 1E15;
  If Not Ok Then Exit;
  If AngU <> 1 Then
  Begin
    If AngU = 0 Then Q := 360 Else Q := 400;
    R := X - Q * Int(X / Q);
    If R < 0 Then R := R + Q;
    Qt := Q / 4;
    If Frac(R / Qt) = 0 Then
    Begin
      K := Trunc(R / Qt);
      If C Then K := K + 1;
      Case K Mod 4 Of
        0 : S := 0;
        1 : S := 1;
        2 : S := 0;
      Else
        S := -1;
      End;
      SinCosU := S;
      Exit;
    End;
    X := R;
  End;
  If C Then S := Cos(ToRad(X)) Else S := Sin(ToRad(X));
  If Abs(S) < 1E-15 * Abs(ToRad(X)) Then S := 0;
  SinCosU := S;
End;

{ arc sinus en radians (|x| <= 1) }
Function ASinR(X : Double) : Double;
Begin
  If X >= 1 Then ASinR := Pi / 2
  Else If X <= -1 Then ASinR := -Pi / 2
  Else ASinR := ArcTan(X / Sqrt(1 - X * X));
End;

{ logarithme naturel d'un nombre > 0 tres grand ou non }
Function LnBig(X : Double) : Double;
Begin
  LnBig := Ln(X);
End;

Function SinhX(X : Double) : Double;
Var E : Double;
Begin
  If Abs(X) < 1E-5 Then SinhX := X + X * X * X / 6
  Else
  Begin
    E := Exp(X);
    SinhX := (E - 1 / E) / 2;
  End;
End;

{ nom de la fonction d'une touche (texte de l'expression) }
Function FuncName(K : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case K Of
    kSin : S := 'sin';
    kCos : S := 'cos';
    kTan : S := 'tan';
    kSq : S := 'sqr';
    kCube : S := 'cube';
    kSqrt : S := 'sqrt';
    kInv : S := '1/';
    kTenX : S := '10^';
    kExpX : S := 'e^';
    kLog : S := 'log';
    kLn : S := 'ln';
    kFact : S := 'fact';
    kAbs : S := 'abs';
    kInt : S := 'int';
    kFrac : S := 'frac';
    kDms : If InvOn Then S := 'deg' Else S := 'dms';
  End;
  If (K = kSin) Or (K = kCos) Or (K = kTan) Then
  Begin
    If InvOn Then S := 'a' + S;
    If HypOn Then S := S + 'h';
  End;
  FuncName := S;
End;

{ symbole d'un operateur binaire }
Function OpSym(O : LongInt) : String;
Begin
  Case O Of
    kAdd : OpSym := '+';
    kSub : OpSym := '-';
    kMul : OpSym := '*';
    kDiv : OpSym := '/';
    kMod : OpSym := 'mod';
    kPow : OpSym := '^';
    kRoot : OpSym := 'yroot';
  Else
    OpSym := '?';
  End;
End;

{ priorite : + - 1, * / Mod 2, x^y x^1/y 3 (associatifs a droite) }
Function Prec(O : LongInt) : LongInt;
Begin
  Case O Of
    kAdd, kSub : Prec := 1;
    kMul, kDiv, kMod : Prec := 2;
    kPow, kRoot : Prec := 3;
  Else
    Prec := 0;
  End;
End;

{ texte de l'operande courant (nombre, ou fonction appliquee) }
Function OperandText : String;
Begin
  If OperTxt <> '' Then OperandText := OperTxt
  Else If Entering Then OperandText := NoSep(DispText)
  Else OperandText := NumTxt(Cur);
End;

Procedure PushV(V : Double);
Begin
  If VN < 47 Then
  Begin
    VStk[VN] := V; Inc(VN);
  End;
End;

{ applique l'operateur du sommet aux deux valeurs du sommet }
Procedure SciApply;
Var A, B : Double;
Begin
  If VN < 2 Then
  Begin
    If ON > 0 Then Dec(ON);
    Exit;
  End;
  B := VStk[VN - 1]; A := VStk[VN - 2];
  VN := VN - 2;
  A := Calc2(A, OStk[ON - 1], B);
  Dec(ON);
  If Not IsErr Then PushV(A);
End;

Procedure SciBinary(K : LongInt);
Var V : Double;
Begin
  ShowEq := False;
  If LastWasOp And (ON > 0) And (OStk[ON - 1] <> kLPar) Then
  Begin
    { operateur remplace (deux operateurs de suite) }
    OStk[ON - 1] := K;
    ExprS := Copy(ExprS, 1, LastOpPos - 1) + ' ' + OpSym(K) + ' ';
    Exit;
  End;
  If ON >= 46 Then
  Begin
    Beep;
    Exit;
  End;
  V := CurVal;
  ExprS := ExprS + OperandText;
  PushV(V);
  While (ON > 0) And (OStk[ON - 1] <> kLPar) And Not IsErr And
        ((Prec(OStk[ON - 1]) > Prec(K)) Or ((Prec(OStk[ON - 1]) = Prec(K)) And (Prec(K) < 3))) Do
    SciApply;
  If IsErr Then Exit;
  LastOpPos := Length(ExprS) + 1;
  ExprS := ExprS + ' ' + OpSym(K) + ' ';
  OStk[ON] := K; Inc(ON);
  If VN > 0 Then Cur := VStk[VN - 1];
  Entering := False; OperTxt := ''; LastWasOp := True;
End;

Procedure SciLPar;
Begin
  If Depth >= 40 Then
  Begin
    Beep;
    Exit;
  End;
  { "2(" ou "sin(30)(" : multiplication implicite }
  If (Entering Or (OperTxt <> '')) And Not LastWasOp And Not ShowEq Then SciBinary(kMul);
  If IsErr Then Exit;
  ShowEq := False;
  PStart[Depth] := Length(ExprS) + 1;
  ExprS := ExprS + '(';
  OStk[ON] := kLPar; Inc(ON);
  Inc(Depth);
  Entering := False; OperTxt := ''; LastWasOp := True;
End;

Procedure SciRPar;
Var V : Double;
Begin
  If Depth = 0 Then
  Begin
    Beep;
    Exit;
  End;
  V := CurVal;
  ExprS := ExprS + OperandText + ')';
  PushV(V);
  While (ON > 0) And (OStk[ON - 1] <> kLPar) And Not IsErr Do SciApply;
  If IsErr Then Exit;
  If ON > 0 Then Dec(ON);
  Dec(Depth);
  If VN > 0 Then
  Begin
    Cur := VStk[VN - 1]; Dec(VN);
  End;
  { "(2 + 3)" devient l'operande courant }
  OperTxt := Copy(ExprS, PStart[Depth], 255);
  ExprS := Copy(ExprS, 1, PStart[Depth] - 1);
  Entering := False; LastWasOp := False;
End;

Procedure SciEq;
Var V, R : Double; I : LongInt;
Begin
  If ShowEq Or ((ON = 0) And (VN = 0)) Then
  Begin
    V := CurVal;
    If ShowEq And HaveLast Then
    Begin
      { = repete : reprend la derniere operation }
      R := Calc2(V, LastOp, LastVal);
      If IsErr Then Exit;
      EqTxt := NumTxt(V) + ' ' + OpSym(LastOp) + ' ' + NumTxt(LastVal) + ' =';
      Cur := R;
    End
    Else
    Begin
      EqTxt := OperandText + ' =';
      Cur := V;
    End;
    ShowEq := True; Entering := False; OperTxt := ''; LastWasOp := False;
    Exit;
  End;
  V := CurVal;
  ExprS := ExprS + OperandText;
  While Depth > 0 Do
  Begin
    ExprS := ExprS + ')';
    Dec(Depth);
  End;
  { derniere operation (pour = repete) }
  HaveLast := False;
  I := ON - 1;
  While (I >= 0) And (OStk[I] = kLPar) Do Dec(I);
  If I >= 0 Then
  Begin
    LastOp := OStk[I]; LastVal := V; HaveLast := True;
  End;
  PushV(V);
  While (ON > 0) And Not IsErr Do
    If OStk[ON - 1] = kLPar Then Dec(ON) Else SciApply;
  If IsErr Then Exit;
  If VN > 0 Then Cur := VStk[VN - 1];
  VN := 0;
  EqTxt := ExprS + ' =';
  ExprS := ''; OperTxt := '';
  ShowEq := True; Entering := False; LastWasOp := False;
End;

{ fonction a un argument (sin, x^2, n!...) }
Procedure SciFunc(K : LongInt);
Var V, R, S, C, M, D : Double; T : String; Ok : Boolean; I, N : LongInt;
Begin
  V := CurVal;
  T := OperandText;
  R := 0;
  Case K Of
    kSin, kCos, kTan :
      If HypOn Then
      Begin
        If InvOn Then
        Begin
          Case K Of
            kSin :
              If Abs(V) > 1E150 Then
              Begin
                R := Ln(Abs(V)) + Ln(2);
                If V < 0 Then R := -R;
              End
              Else
              Begin
                R := Ln(Abs(V) + Sqrt(V * V + 1));
                If V < 0 Then R := -R;
              End;
            kCos :
              If V < 1 Then SetErr(InvMsg)
              Else If V > 1E150 Then R := Ln(V) + Ln(2)
              Else R := Ln(V + Sqrt(V * V - 1));
            kTan :
              If Abs(V) >= 1 Then SetErr(InvMsg)
              Else R := 0.5 * Ln((1 + V) / (1 - V));
          End;
        End
        Else
        Begin
          Case K Of
            kSin :
              If Abs(V) > 710 Then SetErr(OverMsg) Else R := SinhX(V);
            kCos :
              If Abs(V) > 710 Then SetErr(OverMsg)
              Else
              Begin
                S := Exp(V);
                R := (S + 1 / S) / 2;
              End;
            kTan :
              If V > 22 Then R := 1
              Else If V < -22 Then R := -1
              Else If Abs(V) < 1E-5 Then R := V - V * V * V / 3
              Else
              Begin
                S := Exp(2 * V);
                R := (S - 1) / (S + 1);
              End;
          End;
        End;
      End
      Else If InvOn Then
      Begin
        Case K Of
          kSin :
            If Abs(V) > 1 Then SetErr(InvMsg) Else R := FromRad(ASinR(V));
          kCos :
            If Abs(V) > 1 Then SetErr(InvMsg) Else R := FromRad(Pi / 2 - ASinR(V));
          kTan : R := FromRad(ArcTan(V));
        End;
      End
      Else
      Begin
        S := SinCosU(V, False, Ok);
        C := SinCosU(V, True, Ok);
        If Not Ok Then SetErr(InvMsg)
        Else
          Case K Of
            kSin : R := S;
            kCos : R := C;
            kTan :
              If C = 0 Then SetErr(InvMsg) Else R := S / C;
          End;
      End;
    kSq : R := V * V;
    kCube : R := V * V * V;
    kSqrt :
      If V < 0 Then SetErr(InvMsg) Else R := Sqrt(V);
    kInv :
      If V = 0 Then SetErr(DivZero) Else R := 1 / V;
    kTenX :
      If IsIntD(V) And (Abs(V) <= 308) Then R := Pow10(Trunc(V))
      Else If V > 308.25 Then SetErr(OverMsg)
      Else If V < -330 Then R := 0
      Else R := Exp(V * Ln(10));
    kExpX :
      If V > 709.7 Then SetErr(OverMsg)
      Else If V < -745 Then R := 0
      Else R := Exp(V);
    kLog, kLn :
      If V <= 0 Then SetErr(InvMsg)
      Else If K = kLn Then R := Ln(V)
      Else
      Begin
        R := Ln(V) / Ln(10);
        { puissances exactes de 10 : resultat entier exact }
        If Abs(R) < 320 Then
        Begin
          N := Trunc(Abs(R) + 0.5);
          If R < 0 Then N := -N;
          If (Abs(R - N) < 1E-12) And (Pow10(N) = V) Then R := N;
        End;
      End;
    kFact :
      If (V < 0) Or Not IsIntD(V) Then SetErr(InvMsg)
      Else If V > 170 Then SetErr(OverMsg)
      Else
      Begin
        R := 1;
        For I := 2 To Trunc(V) Do R := R * I;
      End;
    kAbs : R := Abs(V);
    kInt : R := Int(V);
    kFrac : R := V - Int(V);
    kDms :
    Begin
      S := Abs(V);
      If S >= 1E15 Then SetErr(InvMsg)
      Else If Not InvOn Then
      Begin
        { degres decimaux -> d.mmss }
        D := Int(S);
        M := (S - D) * 60;
        C := Int(M + 1E-9);
        If C > M Then M := C;
        R := D + C / 100 + (M - C) * 60 / 10000;
      End
      Else
      Begin
        { d.mmss -> degres decimaux }
        D := Int(S);
        M := (S - D) * 100;
        C := Int(M + 1E-9);
        R := D + C / 60 + (M - C) * 100 / 3600;
      End;
      If V < 0 Then R := -R;
    End;
  End;
  If IsErr Then Exit;
  If BadNum(R) Then
  Begin
    SetErr(OverMsg);
    Exit;
  End;
  If K = kInv Then OperTxt := '1/(' + T + ')'
  Else OperTxt := FuncName(K) + '(' + T + ')';
  If (K = kSin) Or (K = kCos) Or (K = kTan) Or (K = kDms) Then
  Begin
    InvOn := False; HypOn := False;
  End;
  Cur := R; Entering := False; LastWasOp := False; ShowEq := False;
End;

Procedure SciKey(K : LongInt);
Var V : Double;
Begin
  If IsErr And (K <> kC) And (K <> kCE) Then
  Begin
    Beep;
    Exit;
  End;
  Case K Of
    0..9, kDot :
    Begin
      If ShowEq Then ShowEq := False;
      If Not Entering Then OperTxt := '';
      LastWasOp := False;
      Key(K);
    End;
    kExp :
    Begin
      { saisie d'un exposant : 1,5 Exp 3 = 1500 }
      ShowEq := False;
      If Not Entering Then
      Begin
        Disp := '1'; Entering := True;
      End;
      If Pos('e', Disp) > 0 Then Beep Else Disp := Disp + 'e+';
      OperTxt := ''; LastWasOp := False;
    End;
    kBack : Key(K);
    kCE :
    Begin
      Key(K);
      OperTxt := '';
    End;
    kC :
    Begin
      Key(K);
      VN := 0; ON := 0; Depth := 0; ExprS := ''; OperTxt := ''; EqTxt := '';
      ShowEq := False; LastWasOp := False; InvOn := False; HypOn := False;
    End;
    kNeg :
      If Entering Then Key(K)
      Else
      Begin
        OperTxt := 'negate(' + OperandText + ')';
        Cur := -Cur; LastWasOp := False; ShowEq := False;
      End;
    kAdd, kSub, kMul, kDiv, kMod, kPow, kRoot : SciBinary(K);
    kLPar : SciLPar;
    kRPar : SciRPar;
    kEq : SciEq;
    kPct :
    Begin
      V := CurVal;
      If VN > 0 Then Cur := VStk[VN - 1] * V / 100 Else Cur := V / 100;
      OperTxt := NumTxt(Cur); Entering := False; LastWasOp := False; ShowEq := False;
    End;
    kPi, kE :
    Begin
      If K = kPi Then
      Begin
        Cur := Pi; OperTxt := 'pi';
      End
      Else
      Begin
        Cur := Exp(1); OperTxt := 'e';
      End;
      Entering := False; LastWasOp := False; ShowEq := False;
    End;
    kMR :
    Begin
      Key(K);
      OperTxt := ''; LastWasOp := False; ShowEq := False;
    End;
    kMC, kMS, kMP, kMM : Key(K);
    kDeg : AngU := 0;
    kRad : AngU := 1;
    kGrad : AngU := 2;
    kInvT : InvOn := Not InvOn;
    kHyp : HypOn := Not HypOn;
    kFE :
    Begin
      { le nombre en cours de saisie est valide (affiche en notation
        scientifique) }
      If Entering Then
      Begin
        Cur := CurVal; Entering := False;
      End;
      FEOn := Not FEOn;
    End;
  Else
    SciFunc(K);
  End;
  If Not IsErr And (BadNum(Cur) Or BadNum(CurVal)) Then SetErr(OverMsg);
  Redraw;
End;

{ ---------------------------------------------------- mode Financier }

Function RegName(K : LongInt) : String;
Begin
  Case K Of
    kN : RegName := 'N';
    kIY : RegName := L('I/an', 'I/YR', 'I/Jahr', 'I/anno', 'I/a'#164'o');
    kPV : RegName := 'PV';
    kPMT : RegName := 'PMT';
    kFV : RegName := 'FV';
    kPY : RegName := L('P/an', 'P/YR', 'P/Jahr', 'P/anno', 'P/a'#164'o');
  Else
    RegName := '';
  End;
End;

{ (1 + i)^n ; Ok = False : depassement }
Function GrowF(I, N : Double; Var Ok : Boolean) : Double;
Var T : Double;
Begin
  GrowF := 1;
  Ok := I > -1;
  If Not Ok Then Exit;
  T := N * Ln(1 + I);
  Ok := Abs(T) < 700;
  If Ok Then GrowF := Exp(T);
End;

{ PV (1+i)^n + PMT (1+ib) ((1+i)^n - 1) / i + FV pour le taux i par periode }
Function TvmF(I : Double; Var Ok : Boolean) : Double;
Var G, B : Double;
Begin
  TvmF := 0;
  If TBeg Then B := 1 Else B := 0;
  If Abs(I) < 1E-12 Then
  Begin
    Ok := True;
    TvmF := TPV + TPMT * TN + TFV;
    Exit;
  End;
  G := GrowF(I, TN, Ok);
  If Ok Then TvmF := TPV * G + TPMT * (1 + I * B) * (G - 1) / I + TFV;
End;

{ taux par periode : methode de Newton (derivee numerique), plusieurs
  points de depart }
Function SolveRate(Var Ok : Boolean) : Double;
Const St : Array[0..5] Of Double = (0.01, 0.1, 0.001, 0.3, 0.0001, 1.0);
Var I, F, F2, Dl, Di : Double; K, S : LongInt; Ok2 : Boolean;
Begin
  SolveRate := 0;
  For S := 0 To 5 Do
  Begin
    I := St[S];
    K := 0; Ok := True;
    Repeat
      F := TvmF(I, Ok);
      If Not Ok Then K := 999
      Else
      Begin
        Dl := Abs(I) * 1E-6 + 1E-9;
        F2 := TvmF(I + Dl, Ok2);
        If (Not Ok2) Or (F2 = F) Then K := 999
        Else
        Begin
          Di := F * Dl / (F2 - F);
          If I - Di <= -0.999999 Then Di := (I + 0.999999) / 2;
          I := I - Di;
          Inc(K);
          If Abs(Di) < 1E-14 * (1 + Abs(I)) Then
          Begin
            F := TvmF(I, Ok);
            If Ok And (Abs(F) <= 1E-6 * (1 + Abs(TPV) + Abs(TPMT) + Abs(TFV))) Then
            Begin
              SolveRate := I;
              Exit;
            End;
            K := 999;
          End;
        End;
      End;
    Until K >= 200;
  End;
  Ok := False;
End;

{ calcul de la valeur manquante du registre K }
Function TvmSolve(K : LongInt) : Double;
Var I, G, B, A, R, Q : Double; Ok : Boolean;
Begin
  TvmSolve := 0;
  R := 0;
  If TPY <= 0 Then TPY := 1;
  I := TI / 100 / TPY;
  If TBeg Then B := 1 Else B := 0;
  Ok := True;
  Case K Of
    kFV :
      If I = 0 Then R := -(TPV + TPMT * TN)
      Else
      Begin
        G := GrowF(I, TN, Ok);
        If Ok Then R := -(TPV * G + TPMT * (1 + I * B) * (G - 1) / I);
      End;
    kPV :
      If I = 0 Then R := -(TFV + TPMT * TN)
      Else
      Begin
        G := GrowF(I, TN, Ok);
        If Ok Then R := -(TFV + TPMT * (1 + I * B) * (G - 1) / I) / G;
      End;
    kPMT :
      If I = 0 Then
      Begin
        If TN = 0 Then Ok := False Else R := -(TPV + TFV) / TN;
      End
      Else
      Begin
        G := GrowF(I, TN, Ok);
        If Ok And (G = 1) Then Ok := False;
        If Ok Then R := -(TPV * G + TFV) * I / ((1 + I * B) * (G - 1));
      End;
    kN :
      If I = 0 Then
      Begin
        If TPMT = 0 Then Ok := False Else R := -(TPV + TFV) / TPMT;
      End
      Else
      Begin
        A := TPMT * (1 + I * B) / I;
        If (A + TPV = 0) Or (I <= -1) Then Ok := False
        Else
        Begin
          Q := (A - TFV) / (A + TPV);
          If Q <= 0 Then Ok := False Else R := Ln(Q) / Ln(1 + I);
        End;
      End;
    kIY :
    Begin
      If TN <= 0 Then Ok := False
      Else
      Begin
        R := SolveRate(Ok);
        If Ok Then R := R * TPY * 100;
      End;
    End;
  End;
  If Not Ok Or BadNum(R) Then
  Begin
    SetErr(NoSolMsg);
    Exit;
  End;
  { reste d'arrondi (FV = -1,8e-11 au lieu de 0) }
  If ((K = kPV) Or (K = kPMT) Or (K = kFV)) And
     (Abs(R) < 1E-10 * (Abs(TPV) + Abs(TPMT) + Abs(TFV) + 1)) Then R := 0;
  TvmSolve := R;
End;

{ amortissement : interet (Wh = 0), capital (1) ou solde (2) apres la
  periode P (convention des signes de PV et PMT) ; le texte de FinInfo
  donne les trois }
Function Amort(P, Wh : LongInt) : Double;
Var I, Bal, A, IntP, PrP : Double; K : LongInt;
Begin
  Amort := 0;
  If TPY <= 0 Then TPY := 1;
  I := TI / 100 / TPY;
  Bal := TPV; IntP := 0; PrP := 0;
  For K := 1 To P Do
  Begin
    If TBeg And (K = 1) Then A := 0 Else A := Bal * I;
    IntP := -A;
    PrP := TPMT + A;
    Bal := Bal + A + TPMT;
    If Abs(Bal) < 1E-9 * (Abs(TPV) + Abs(TPMT) + 1) Then Bal := 0;
    If BadNum(Bal) Then
    Begin
      SetErr(OverMsg);
      Exit;
    End;
  End;
  FinInfo := L('P'#130'riode ', 'Period ', 'Periode ', 'Periodo ', 'Periodo ') + ShortNum(P) + ' : ' +
             L('int'#130'r'#136't ', 'interest ', 'Zins ', 'interesse ', 'inter'#130's ') + Money(IntP) + '  ' +
             L('capital ', 'principal ', 'Tilgung ', 'capitale ', 'capital ') + Money(PrP) + '  ' +
             L('solde ', 'balance ', 'Saldo ', 'saldo ', 'saldo ') + Money(Bal);
  Case Wh Of
    0 : Amort := IntP;
    1 : Amort := PrP;
  Else
    Amort := Bal;
  End;
End;

Function TaxName(N : LongInt) : String;
Begin
  TaxName := L('Taxe ', 'Tax ', 'Steuer ', 'Tassa ', 'Impuesto ') + Chr(48 + N);
End;

Procedure FinKey(K : LongInt);
Var V, R, T1, T2 : Double; WasTvm : Boolean;
Begin
  If IsErr And (K <> kC) And (K <> kCE) Then
  Begin
    Beep;
    Exit;
  End;
  WasTvm := FinLast;
  FinLast := False;
  Case K Of
    kN, kIY, kPV, kPMT, kFV :
    Begin
      If WasTvm Then
      Begin
        { touche pressee juste apres une autre touche financiere : calcul }
        R := TvmSolve(K);
        If Not IsErr Then
        Begin
          Case K Of
            kN : TN := R;
            kIY : TI := R;
            kPV : TPV := R;
            kPMT : TPMT := R;
            kFV : TFV := R;
          End;
          Cur := R;
          FinInfo := RegName(K) + ' = ' + ShortNum(R) + L(' (calcul'#130')', ' (computed)', ' (berechnet)',
                     ' (calcolato)', ' (calculado)');
        End;
      End
      Else
      Begin
        { memorisation du nombre affiche }
        V := CurVal;
        Case K Of
          kN : TN := V;
          kIY : TI := V;
          kPV : TPV := V;
          kPMT : TPMT := V;
          kFV : TFV := V;
        End;
        Cur := V;
        FinInfo := RegName(K) + ' = ' + ShortNum(V) + L(' (m'#130'moris'#130')', ' (stored)', ' (gespeichert)',
                   ' (memorizzato)', ' (guardado)');
      End;
      Entering := False; Op := 0;
      If Not IsErr Then FinLast := True;
    End;
    kPY :
    Begin
      If Entering Then
      Begin
        V := CurVal;
        If (V < 1) Or (V > 100000) Then SetErr(InvMsg)
        Else
        Begin
          TPY := V; Cur := V;
          FinInfo := RegName(K) + ' = ' + ShortNum(V);
        End;
      End
      Else Cur := TPY;
      Entering := False;
      FinLast := Not IsErr;
    End;
    kBeg :
    Begin
      TBeg := Not TBeg;
      FinLast := True;
    End;
    kRAZ :
    Begin
      TN := 0; TI := 0; TPV := 0; TPMT := 0; TFV := 0;
      FinInfo := L('Registres N, I/an, PV, PMT et FV remis '#133' z'#130'ro.',
                   'N, I/YR, PV, PMT and FV cleared.', 'N, I/Jahr, PV, PMT, FV gel'#148'scht.',
                   'N, I/anno, PV, PMT, FV azzerati.', 'N, I/a'#164'o, PV, PMT, FV borrados.');
    End;
    kAmInt, kAmCap, kAmBal :
    Begin
      V := CurVal;
      If (V < 1) Or (V > 100000) Or Not IsIntD(V) Then SetErr(InvMsg)
      Else
      Begin
        R := Amort(Trunc(V), K - kAmInt);
        If Not IsErr Then Cur := R;
      End;
      Entering := False;
    End;
    kTaxP, kTaxM :
    Begin
      V := CurVal;
      If K = kTaxM Then
      Begin
        { montant taxes comprises -> montant avant taxes }
        R := 1 + (Tx1 + Tx2) / 100;
        If R = 0 Then
        Begin
          SetErr(DivZero);
          Exit;
        End;
        V := V / R;
      End;
      T1 := V * Tx1 / 100; T2 := V * Tx2 / 100;
      If K = kTaxP Then Cur := V + T1 + T2 Else Cur := V;
      FinInfo := Money(V) + ' + ' + TaxName(1) + ' (' + ShortNum(Tx1) + ' %) ' + Money(T1) + ' + ' +
                 TaxName(2) + ' (' + ShortNum(Tx2) + ' %) ' + Money(T2) + ' = ' + Money(V + T1 + T2);
      Entering := False;
    End;
    kTx1, kTx2 :
    Begin
      If Entering Then
      Begin
        V := CurVal;
        If (V < 0) Or (V > 1000) Then SetErr(InvMsg)
        Else
        Begin
          If K = kTx1 Then Tx1 := V Else Tx2 := V;
          Cur := V;
          FinInfo := TaxName(K - kTx1 + 1) + ' = ' + ShortNum(V) + ' %';
        End;
      End
      Else If K = kTx1 Then Cur := Tx1 Else Cur := Tx2;
      Entering := False;
    End;
    kNomEff, kEffNom :
    Begin
      V := CurVal;
      If TPY <= 0 Then TPY := 1;
      If K = kNomEff Then
      Begin
        { taux nominal annuel -> taux effectif annuel }
        If V / 100 / TPY <= -1 Then SetErr(InvMsg)
        Else Cur := (PowXY(1 + V / 100 / TPY, TPY) - 1) * 100;
      End
      Else
      Begin
        If V <= -100 Then SetErr(InvMsg)
        Else Cur := TPY * (PowXY(1 + V / 100, 1 / TPY) - 1) * 100;
      End;
      If Not IsErr Then
        FinInfo := L('Taux ', 'Rate ', 'Zins ', 'Tasso ', 'Tasa ') + ShortNum(V) + ' % ' +
                   L('nominal', 'nominal', 'nominal', 'nominale', 'nominal') + ' / ' +
                   L('effectif', 'effective', 'effektiv', 'effettivo', 'efectivo') + ', ' +
                   RegName(kPY) + ' = ' + ShortNum(TPY) + ' : ' + NumTxt(Cur) + ' %';
      Entering := False;
    End;
    kC :
    Begin
      Key(K);
      FinInfo := '';
    End;
  Else
    Key(K);
  End;
  If Not IsErr And (BadNum(Cur) Or BadNum(CurVal)) Then SetErr(OverMsg);
  Redraw;
End;

{ -------------------------------------------------- mode Programmeur }

Function PCalc(A : Int64; O : LongInt; B : Int64) : Int64;
Var R, Z0, Big : Int64; N : LongInt;
Begin
  R := 0; Z0 := 0; Big := 64;
  Case O Of
    kAdd : R := A + B;
    kSub : R := A - B;
    kMul : R := A * B;
    kDiv :
      If B = Z0 Then SetErr(DivZero) Else R := A Div B;
    kMod :
      If B = Z0 Then SetErr(DivZero) Else R := A Mod B;
    kAnd : R := A And B;
    kOr : R := A Or B;
    kXor : R := A Xor B;
    kNand : R := (A And B) Xor MinusOne;
    kNor : R := (A Or B) Xor MinusOne;
    kLsh :
      If (B < Z0) Or (B >= Big) Then R := 0
      Else
      Begin
        N := LongInt(B);
        R := A Shl N;
      End;
    kRsh :
    Begin
      { decalage arithmetique : le signe est garde }
      If (B < Z0) Or (B >= Big) Then N := 63 Else N := LongInt(B);
      If A >= Z0 Then R := A Shr N
      Else R := ((A Xor MinusOne) Shr N) Xor MinusOne;
    End;
  End;
  PCalc := PNorm(R);
End;

{ chiffre tape dans la base courante ; refuse s'il deborderait }
Procedure PDigit(D : LongInt);
Var U, Lim, BB, DD : QWord; Neg : Boolean; V, Z0 : Int64;
Begin
  If D >= PBase Then
  Begin
    Beep;
    Exit;
  End;
  If Not PEnt Then
  Begin
    PCur := 0; PEnt := True;
  End;
  Z0 := 0;
  Neg := (PBase = 10) And (PCur < Z0);
  If Neg Then U := Z0 - PCur
  Else If PBase = 10 Then U := PCur
  Else U := PCur And PMask;
  { decimal : valeur signee ; autres bases : tous les bits }
  If PBase = 10 Then Lim := PMask Shr 1 Else Lim := PMask;
  BB := PBase; DD := D;
  If U > (Lim - DD) Div BB Then
  Begin
    Beep;
    Exit;
  End;
  U := U * BB + DD;
  V := U;
  If Neg Then V := Z0 - V;
  PCur := PNorm(V);
  PHasOpd := True;
End;

Procedure PrgKey(K : LongInt);
Var U, T, Z0 : Int64; V : Int64; UQ, BQ : QWord; Neg : Boolean;
Begin
  If IsErr And (K <> kC) And (K <> kCE) And Not ((K >= kHex) And (K <= kBy)) Then
  Begin
    Beep;
    Exit;
  End;
  Z0 := 0;
  Case K Of
    0..15 : PDigit(K);
    kBack :
      If PEnt Then
      Begin
        Neg := (PBase = 10) And (PCur < Z0);
        If Neg Then UQ := Z0 - PCur
        Else If PBase = 10 Then UQ := PCur
        Else UQ := PCur And PMask;
        BQ := PBase;
        UQ := UQ Div BQ;
        V := UQ;
        If Neg Then V := Z0 - V;
        PCur := PNorm(V);
      End;
    kCE :
    Begin
      IsErr := False; PCur := 0; PEnt := False; PHasOpd := True;
    End;
    kC :
    Begin
      IsErr := False; PCur := 0; PAcc := 0; POp := 0; PEnt := False; PHaveLast := False;
      PHasOpd := False;
    End;
    kNeg :
    Begin
      PCur := PNorm(Z0 - PCur); PHasOpd := True;
    End;
    kNot :
    Begin
      PCur := PNorm(PCur Xor MinusOne); PEnt := False; PHasOpd := True;
    End;
    kRol, kRor :
    Begin
      U := PCur And PMask;
      If K = kRol Then
      Begin
        T := (U Shr (PWs - 1)) And One;
        U := ((U Shl 1) And PMask) Or T;
      End
      Else
      Begin
        T := U And One;
        U := (U Shr 1) Or (T Shl (PWs - 1));
      End;
      PCur := PNorm(U); PEnt := False; PHasOpd := True;
    End;
    kAdd, kSub, kMul, kDiv, kMod, kAnd, kOr, kXor, kNand, kNor, kLsh, kRsh :
    Begin
      V := PCur;
      If (POp <> 0) And PHasOpd Then PAcc := PCalc(PAcc, POp, V)
      Else If POp = 0 Then PAcc := V;
      If Not IsErr Then
      Begin
        PCur := PAcc; POp := K; PEnt := False; PHaveLast := False; PHasOpd := False;
      End;
    End;
    kEq :
    Begin
      If POp <> 0 Then
      Begin
        V := PCur;
        PCur := PCalc(PAcc, POp, V);
        If Not IsErr Then
        Begin
          PLastOp := POp; PLastVal := V; PHaveLast := True; POp := 0;
          PAcc := PCur;
        End;
      End
      Else If PHaveLast Then
      Begin
        PCur := PCalc(PCur, PLastOp, PLastVal);
        PAcc := PCur;
      End;
      PEnt := False; PHasOpd := False;
    End;
    kHex : Begin PBase := 16; PEnt := False; End;
    kDec : Begin PBase := 10; PEnt := False; End;
    kOct : Begin PBase := 8; PEnt := False; End;
    kBin : Begin PBase := 2; PEnt := False; End;
    kQw, kDw, kWd, kBy :
    Begin
      Case K Of
        kQw : PWs := 64;
        kDw : PWs := 32;
        kWd : PWs := 16;
      Else
        PWs := 8;
      End;
      PCur := PNorm(PCur); PAcc := PNorm(PAcc); PMem := PNorm(PMem); PLastVal := PNorm(PLastVal);
      PEnt := False;
    End;
    kMC : PMem := 0;
    kMR :
    Begin
      PCur := PMem; PEnt := False; PHasOpd := True;
    End;
    kMS : PMem := PCur;
    kMP : PMem := PNorm(PMem + PCur);
    kMM : PMem := PNorm(PMem - PCur);
  End;
  Redraw;
End;

{ bit B de la valeur : inverse (clic dans le panneau des bits) }
Procedure PToggleBit(B : LongInt);
Var T : Int64;
Begin
  If IsErr Or (B >= PWs) Then
  Begin
    Beep;
    Exit;
  End;
  T := One Shl B;
  PCur := PNorm(PCur Xor T);
  PEnt := False; PHasOpd := True;
  Redraw;
End;

{ ------------------------------------------------------- mode Romain }

Function NegMsg : String;
Begin
  NegMsg := L('N'#130'gatif impossible', 'Negative impossible', 'Negativ unm'#148'glich',
              'Negativo impossibile', 'Negativo imposible');
End;

Function RangeMsg : String;
Begin
  If RomBig Then
    RangeMsg := L('Hors limites (max. 3 999 999)', 'Out of range (max. 3,999,999)',
                  'Au'#225'erhalb (max. 3.999.999)', 'Fuori limite (max. 3.999.999)',
                  'Fuera de rango (m'#160'x. 3.999.999)')
  Else
    RangeMsg := L('Hors limites (max. MMMCMXCIX = 3999)', 'Out of range (max. MMMCMXCIX = 3999)',
                  'Au'#225'erhalb (max. MMMCMXCIX = 3999)', 'Fuori limite (max. MMMCMXCIX = 3999)',
                  'Fuera de rango (m'#160'x. MMMCMXCIX = 3999)');
End;

Function RomDivMsg : String;
Begin
  RomDivMsg := L('Division par nulla impossible', 'Cannot divide by nulla',
                 'Division durch nulla unm'#148'glich', 'Impossibile dividere per nulla',
                 'No se puede dividir por nulla');
End;

{ entier representable en chiffres romains (0 : nulla) }
Function RomOk(V : Double) : Boolean;
Begin
  RomOk := (V >= 0) And (V <= RomLimit) And IsIntD(V);
End;

Function RomOpSym(O : LongInt) : String;
Begin
  Case O Of
    kAdd : RomOpSym := '+';
    kSub : RomOpSym := '-';
    kMul : RomOpSym := '*';
    kDiv : RomOpSym := '/';
  Else
    RomOpSym := '';
  End;
End;

{ operation entiere ; la division garde le reste dans RRem }
Function RCalc(A : Double; O : LongInt; B : Double) : Double;
Var R, Q : Double;
Begin
  R := 0;
  RRem := -1;
  Case O Of
    kAdd : R := A + B;
    kSub : R := A - B;
    kMul : R := A * B;
    kDiv :
      If B = 0 Then SetErr(RomDivMsg)
      Else
      Begin
        Q := Int(A / B);
        R := Q;
        RRem := A - Q * B;
      End;
  End;
  If Not IsErr Then
  Begin
    If R < 0 Then SetErr(NegMsg)
    Else If R > RomLimit Then SetErr(RangeMsg);
  End;
  If IsErr Then R := 0;
  RCalc := R;
End;

{ lettre tapee (D : 0 I, 1 V, 2 X, 3 L, 4 C, 5 D, 6 M) : refusee si le
  nombre ne serait plus canonique }
Procedure RomLetter(D : LongInt);
Const Lt : String[7] = 'IVXLCDM';
Var T, H, Lw : String; V : LongInt; Ok : Boolean;
Begin
  If Entering Then
  Begin
    H := RHi; Lw := RLo;
  End
  Else
  Begin
    H := ''; Lw := '';
  End;
  If RBar Then
  Begin
    T := H + Lt[D + 1];
    V := RomStrict(T);
    Ok := V > 0;
    If Ok Then H := T;
  End
  Else
  Begin
    T := Lw + Lt[D + 1];
    V := RomStrict(T);
    Ok := V > 0;
    If Ok And (H <> '') And (V >= 1000) Then
    Begin
      { apres une partie barree, la partie normale reste sous 1000 }
      Beep;
      RInfo := L('Apr'#138's un nombre barr'#130' : moins de M', 'After a barred number: less than M',
                 'Nach einer Zahl mit Strich: unter M', 'Dopo un numero barrato: meno di M',
                 'Tras un n'#163'mero barrado: menos de M');
      Exit;
    End;
    If Ok Then Lw := T;
  End;
  If Not Ok Then
  Begin
    Beep;
    RInfo := T + L(' refus'#130' : non canonique', ' refused: not canonical', ' abgelehnt: nicht kanonisch',
                   ' rifiutato: non canonico', ' rechazado: no can'#162'nico');
    Exit;
  End;
  If Not Entering Then
  Begin
    Entering := True;
    If Op = 0 Then RExpr := '';
    RRem := -1;
  End;
  RHi := H; RLo := Lw;
End;

{ valeur entree (Coller) : devient le nombre en cours de saisie }
Procedure RomSetVal(V : Double);
Begin
  If Not Entering Then
  Begin
    If Op = 0 Then RExpr := '';
    RRem := -1;
  End;
  RomParts(V, RHi, RLo);
  Entering := True; RBar := False;
End;

Procedure RomKey(K : LongInt);
Var V, A0, T : Double;
Begin
  If IsErr And (K <> kC) And (K <> kCE) Then
  Begin
    Beep;
    Exit;
  End;
  RInfo := '';
  Case K Of
    kRI..kRM : RomLetter(K - kRI);
    kBar :
      If Not RomBig Then
      Begin
        Beep;
        RInfo := L('Grands nombres d'#130'sactiv'#130's (Affichage)', 'Large numbers off (View menu)',
                   'Gro'#225'e Zahlen aus (Ansicht)', 'Grandi numeri spenti (Visualizza)',
                   'N'#163'meros grandes apagados (Ver)');
      End
      Else If RBar Then RBar := False
      Else If Entering And (RLo <> '') Then
      Begin
        Beep;
        RInfo := L('Barre : avant les autres lettres', 'Bar: before the other letters',
                   'Strich: vor den anderen Buchstaben', 'Barra: prima delle altre lettere',
                   'Barra: antes de las otras letras');
      End
      Else RBar := True;
    kBack :
      If Entering Then
      Begin
        If RLo <> '' Then Delete(RLo, Length(RLo), 1)
        Else If RHi <> '' Then
        Begin
          Delete(RHi, Length(RHi), 1);
          RBar := True;
        End;
      End;
    kCE :
    Begin
      IsErr := False; Entering := False; Cur := 0; RBar := False; RRem := -1;
    End;
    kC :
    Begin
      IsErr := False; Entering := False; Cur := 0; Acc := 0; Op := 0; HaveLast := False;
      RBar := False; RRem := -1; RExpr := '';
    End;
    kAdd, kSub, kMul, kDiv :
    Begin
      V := CurVal; A0 := Acc;
      RRem := -1;
      If (Op <> 0) And Entering Then Acc := RCalc(Acc, Op, V)
      Else If Op = 0 Then Acc := V;
      If Not IsErr Then
      Begin
        Cur := Acc; Op := K; Entering := False; HaveLast := False; RBar := False;
        RExpr := RomTxt(Acc) + ' ' + RomOpSym(K);
      End
      Else RExpr := RomTxt(A0) + ' ' + RomOpSym(Op) + ' ' + RomTxt(V);
    End;
    kEq :
    Begin
      RRem := -1;
      If Op <> 0 Then
      Begin
        V := CurVal;
        RExpr := RomTxt(Acc) + ' ' + RomOpSym(Op) + ' ' + RomTxt(V) + ' =';
        Cur := RCalc(Acc, Op, V);
        If Not IsErr Then
        Begin
          LastOp := Op; LastVal := V; HaveLast := True; Op := 0;
          Acc := Cur;
        End;
      End
      Else If HaveLast Then
      Begin
        V := CurVal;
        RExpr := RomTxt(V) + ' ' + RomOpSym(LastOp) + ' ' + RomTxt(LastVal) + ' =';
        Cur := RCalc(V, LastOp, LastVal);
        If Not IsErr Then Acc := Cur;
      End
      Else
      Begin
        Cur := CurVal; RExpr := '';
      End;
      Entering := False; RBar := False;
    End;
    kMC : MemV := 0;
    kMR :
      If RomOk(MemV) Then
      Begin
        Cur := MemV; Entering := False; RBar := False;
      End
      Else
      Begin
        Beep;
        RInfo := L('M'#130'moire : pas un nombre romain', 'Memory: not a Roman number',
                   'Speicher: keine r'#148'mische Zahl', 'Memoria: non '#138' un numero romano',
                   'Memoria: no es un n'#163'mero romano');
      End;
    kMS : MemV := CurVal;
    kMP, kMM :
    Begin
      If K = kMP Then T := MemV + CurVal Else T := MemV - CurVal;
      If RomOk(T) Then MemV := T
      Else
      Begin
        Beep;
        If T < 0 Then RInfo := L('M'#130'moire : ', 'Memory: ', 'Speicher: ', 'Memoria: ', 'Memoria: ') + NegMsg
        Else RInfo := L('M'#130'moire : hors limites', 'Memory: out of range', 'Speicher: au'#225'erhalb',
                        'Memoria: fuori limite', 'Memoria: fuera de rango');
      End;
    End;
  Else
    Beep;
  End;
  Redraw;
End;

{ un mot colle : nombre decimal, nombre romain (partie barree entre
  parentheses), nulla ; une forme non canonique est recrite }
Procedure RomPasteTok(T : String);
Var U, Hi, Lo : String; I, P, VH, VL : LongInt; V : Double; Dg, Ok : Boolean;
Begin
  U := UpStr(T);
  Dg := True;
  For I := 1 To Length(U) Do
    If (U[I] < '0') Or (U[I] > '9') Then Dg := False;
  Ok := True; V := 0;
  If Dg Then
  Begin
    If Length(U) > 9 Then V := 1E10 Else V := ParseNum(U);
  End
  Else If (U = 'NULLA') Or (U = 'N') Then V := 0
  Else
  Begin
    P := Pos(')', U);
    If (U[1] = '(') And (P > 2) Then
    Begin
      Hi := Copy(U, 2, P - 2); Lo := Copy(U, P + 1, 255);
      VH := RomLoose(Hi);
      If Lo = '' Then VL := 0 Else VL := RomLoose(Lo);
      If (VH < 0) Or (VL < 0) Then Ok := False
      Else V := VH * 1000.0 + VL;
    End
    Else
    Begin
      VL := RomLoose(U);
      If VL < 0 Then Ok := False Else V := VL;
    End;
  End;
  If Not Ok Then
  Begin
    Beep;
    RInfo := T + L(' : nombre non reconnu', ': unknown number', ': unbekannte Zahl', ': numero sconosciuto',
                   ': n'#163'mero desconocido');
    Exit;
  End;
  If V > RomLimit Then
  Begin
    SetErr(RangeMsg);
    Exit;
  End;
  RomSetVal(V);
  If Not Dg And (U <> 'NULLA') And (U <> 'N') And (RomTxt(V) <> U) Then
    RInfo := U + L(' corrig'#130' en ', ' corrected to ', ' korrigiert zu ', ' corretto in ', ' corregido a ') + RomTxt(V);
End;

{ texte colle : nombres et operations ("III + V =", "1994", "iiii") }
Procedure RomPaste(S : String);
Var I, K : LongInt; C : Char; T, Info : String;
Begin
  T := ''; Info := '';
  For I := 1 To Length(S) + 1 Do
  Begin
    If I <= Length(S) Then C := S[I] Else C := ' ';
    If ((C >= '0') And (C <= '9')) Or ((UpCase(C) >= 'A') And (UpCase(C) <= 'Z')) Or (C = '(') Or (C = ')') Or
       (C = ',') Or (C = '.') Then
      T := T + C
    Else
    Begin
      If (T <> '') And Not IsErr Then
      Begin
        RomPasteTok(T);
        If RInfo <> '' Then Info := RInfo;
      End;
      T := '';
      K := -1;
      Case C Of
        '+' : K := kAdd;
        '-' : K := kSub;
        '*' : K := kMul;
        '/', #246 : K := kDiv;
        '=', #13 : K := kEq;
      End;
      If (K >= 0) And Not IsErr Then RomKey(K);
    End;
  End;
  If Not IsErr Then RInfo := Info;
  Redraw;
End;

{ --------------------------------------------------- touches et modes }

Procedure ModeKey(K : LongInt);
Begin
  Case Mode Of
    1 : SciKey(K);
    2 : FinKey(K);
    3 : PrgKey(K);
    4 : RomKey(K);
  Else
    Key(K);
  End;
End;

{ caractere tape -> touche selon le mode ; -1 si aucune }
Function ModeCharKey(C : LongInt) : LongInt;
Var K, Lc : LongInt;
Begin
  K := -1;
  Lc := C;
  If (Lc >= 65) And (Lc <= 90) Then Lc := Lc + 32;
  Case Mode Of
    1 :
      Case Lc Of
        115 : K := kSin;     { s }
        111 : K := kCos;     { o }
        116 : K := kTan;     { t }
        105 : K := kInvT;    { i }
        104 : K := kHyp;     { h }
        110 : K := kLn;      { n }
        108 : K := kLog;     { l }
        33 : K := kFact;     { ! }
        113 : K := kSq;      { q }
        35 : K := kCube;     { # }
        94, 121 : K := kPow; { ^ y }
        117 : K := kRoot;    { u }
        103 : K := kTenX;    { g }
        107 : K := kExpX;    { k }
        112 : K := kPi;      { p }
        101 : K := kE;       { e }
        120 : K := kExp;     { x }
        118 : K := kFE;      { v }
        109 : K := kMod;     { m }
        97 : K := kAbs;      { a }
        59 : K := kInt;      { ; }
        58 : K := kFrac;     { : }
        100 : K := kDms;     { d }
        40 : K := kLPar;     { ( }
        41 : K := kRPar;     { ) }
        17 : K := kMM;       { Ctrl+Q }
      End;
    2 :
      Case Lc Of
        110 : K := kN;       { n }
        105 : K := kIY;      { i }
        118 : K := kPV;      { v }
        112 : K := kPMT;     { p }
        102 : K := kFV;      { f }
        121 : K := kPY;      { y }
        98 : K := kBeg;      { b }
        122 : K := kRAZ;     { z }
        107 : K := kAmInt;   { k }
        108 : K := kAmCap;   { l }
        111 : K := kAmBal;   { o }
        103 : K := kVarP;    { g }
        104 : K := kMarg;    { h }
        106 : K := kMaj;     { j }
        116 : K := kTaxP;    { t }
        117 : K := kTaxM;    { u }
        120 : K := kNomEff;  { x }
        119 : K := kEffNom;  { w }
        91 : K := kTx1;      { [ }
        93 : K := kTx2;      { ] }
      End;
    3 :
    Begin
      Case Lc Of
        48..57 : K := Lc - 48;
        97..102 : K := Lc - 87;  { a-f }
        37 : K := kMod;      { % }
        38 : K := kAnd;      { & }
        124 : K := kOr;      { | }
        94 : K := kXor;      { ^ }
        126 : K := kNot;     { ~ }
        110 : K := kNand;    { n }
        111 : K := kNor;     { o }
        60 : K := kLsh;      { < }
        62 : K := kRsh;      { > }
        106 : K := kRol;     { j }
        107 : K := kRor;     { k }
        43, 45, 42, 47, 61, 13, 8, 27, 12, 18, 16 : K := CharKey(C);
      End;
      ModeCharKey := K;
      Exit;
    End;
    4 :
    Begin
      { lettres romaines (majuscules ou minuscules), _ : barre }
      Case Lc Of
        105 : K := kRI;      { i }
        118 : K := kRV;      { v }
        120 : K := kRX;      { x }
        108 : K := kRL;      { l }
        99 : K := kRC;       { c }
        100 : K := kRD;      { d }
        109 : K := kRM;      { m }
        95 : K := kBar;      { _ }
        43, 45, 42, 47, 61, 13, 8, 27, 12, 18, 16 : K := CharKey(C);
      End;
      ModeCharKey := K;
      Exit;
    End;
  End;
  If K < 0 Then K := CharKey(C);
  ModeCharKey := K;
End;

{ ------------------------------------------------------ presse-papiers }

{ texte affiche (sans le separateur decimal final) }
Function ShownText : String;
Var S : String;
Begin
  If IsErr Then S := ErrMsg
  Else If Mode = 3 Then S := PStr(PCur, PBase)
  Else If Mode = 4 Then
  Begin
    If Entering Then S := RomEntTxt Else S := RomTxt(Cur);
  End
  Else S := NoSep(DispText);
  ShownText := S;
End;

Procedure CopyText;
Var S : String;
Begin
  S := ShownText;
  PutZ(LongInt(@TxtBuf), S);
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    { CF_TEXT, CFI_POINTER : PM copie le texte }
    Dummy := WinSetClipbrdData(Hab, LongInt(@TxtBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ texte tape touche par touche ; mode Scientifique : "1,5e+020" donne
  1,5 Exp 20 }
Procedure TypeText(S : String);
Var I, K, C, Pc : LongInt; InE : Boolean;
Begin
  If Mode = 4 Then
  Begin
    RomPaste(S);
    Exit;
  End;
  InE := False; Pc := 0;
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    K := ModeCharKey(C);
    If (Mode = 1) And ((C = 101) Or (C = 69)) And (((Pc >= 48) And (Pc <= 57)) Or (Pc = 44) Or (Pc = 46)) Then
    Begin
      K := kExp; InE := True;
    End
    Else If InE And ((C = 43) Or (C = 45)) And ((Pc = 101) Or (Pc = 69)) Then
    Begin
      If C = 45 Then K := kNeg Else K := -1;
    End
    Else If (C < 48) Or (C > 57) Then InE := False;
    If (K >= 0) And (K <> kC) Then ModeKey(K);
    Pc := C;
  End;
End;

Procedure PasteText;
Var S : String; A : LongInt;
Begin
  S := '';
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then S := GetZ(A);
  Dummy := WinCloseClipbrd(Hab);
  TypeText(S);
End;

{ ------------------------------------------------------------ dessin }

Procedure AddBtn(I, X, Y, W, K, C : LongInt; T : String);
Begin
  BX[I] := X; BY[I] := Y; BW[I] := W; BH[I] := 30; BK[I] := K;
  BC[I] := C; BT[I] := T;
End;

Procedure Btn(X, Y, W, K, C : LongInt; T : String);
Begin
  If NBtn < MaxBtn Then
  Begin
    AddBtn(NBtn, X, Y, W, K, C, T);
    Inc(NBtn);
  End;
End;

{ etiquette d'une touche }
Function KeyLabel(K : LongInt) : String;
Var T : String;
Begin
  T := '';
  Case K Of
    0..15 : T := HexCh[K + 1];
    kDiv : T := '/';
    kMul : T := '*';
    kSub : T := '-';
    kAdd : T := '+';
    kEq : T := '=';
    kSqrt : T := 'sqrt';
    kPct : T := '%';
    kInv : T := '1/x';
    kNeg : T := '+/-';
    kDot : T := DecSep;
    kBack : T := L('Retour', 'Back', 'R'#129'ck', 'Canc', 'Retr');
    kCE : T := 'CE';
    kC : T := 'C';
    kMC : T := 'MC';
    kMR : T := 'MR';
    kMS : T := 'MS';
    kMP : T := 'M+';
    kMM : T := 'M-';
    kSin : T := 'sin';
    kCos : T := 'cos';
    kTan : T := 'tan';
    kSq : T := 'x^2';
    kCube : T := 'x^3';
    kPow : T := 'x^y';
    kRoot : T := 'x^1/y';
    kTenX : T := '10^x';
    kExpX : T := 'e^x';
    kLog : T := 'log';
    kLn : T := 'ln';
    kFact : T := 'n!';
    kAbs : T := '|x|';
    kInt : T := 'Int';
    kFrac : T := 'Frac';
    kPi : T := 'pi';
    kE : T := 'e';
    kExp : T := 'Exp';
    kMod : T := 'Mod';
    kLPar : T := '(';
    kRPar : T := ')';
    kDeg : T := 'Deg';
    kRad : T := 'Rad';
    kGrad : T := 'Grad';
    kInvT : T := 'Inv';
    kHyp : T := 'Hyp';
    kFE : T := 'F-E';
    kDms : T := 'dms';
    kN, kIY, kPV, kPMT, kFV, kPY : T := RegName(K);
    kBeg : T := L('D'#130'but', 'Begin', 'Anfang', 'Inizio', 'Inicio');
    kRAZ : T := L('RAZ', 'Clear', 'L'#148'schen', 'Azzera', 'Borrar');
    kAmInt : T := L('Int', 'Int', 'Zins', 'Int', 'Int');
    kAmCap : T := L('Cap', 'Prin', 'Tilg', 'Cap', 'Cap');
    kAmBal : T := L('Solde', 'Bal', 'Saldo', 'Saldo', 'Saldo');
    kVarP : T := L('Var%', '%Chg', 'Ver%', 'Var%', 'Var%');
    kMarg : T := L('Marge', 'Margin', 'Marge', 'Margine', 'Margen');
    kMaj : T := L('Major.', 'Markup', 'Aufschl', 'Ricar.', 'Recargo');
    kTaxP : T := L('+Taxes', '+Tax', '+Steuer', '+Tasse', '+Impto');
    kTaxM : T := L('-Taxes', '-Tax', '-Steuer', '-Tasse', '-Impto');
    kTx1 : T := L('Taxe 1', 'Tax 1', 'Steuer1', 'Tassa 1', 'Impto 1');
    kTx2 : T := L('Taxe 2', 'Tax 2', 'Steuer2', 'Tassa 2', 'Impto 2');
    kNomEff : T := 'Nom>Eff';
    kEffNom : T := 'Eff>Nom';
    kAnd : T := 'And';
    kOr : T := 'Or';
    kXor : T := 'Xor';
    kNot : T := 'Not';
    kNand : T := 'Nand';
    kNor : T := 'Nor';
    kLsh : T := 'Lsh';
    kRsh : T := 'Rsh';
    kRol : T := 'RoL';
    kRor : T := 'RoR';
    kHex : T := 'Hex';
    kDec : T := 'Dec';
    kOct : T := 'Oct';
    kBin : T := 'Bin';
    kQw : T := 'Qword';
    kDw : T := 'Dword';
    kWd : T := 'Word';
    kBy : T := 'Byte';
    kRI : T := 'I';
    kRV : T := 'V';
    kRX : T := 'X';
    kRL : T := 'L';
    kRC : T := 'C';
    kRD : T := 'D';
    kRM : T := 'M';
    kBar : T := L('Barre (x1000)', 'Bar (x1000)', 'Strich (x1000)', 'Barra (x1000)', 'Barra (x1000)');
  End;
  KeyLabel := T;
End;

{ couleur d'une touche du pave : chiffres et fonctions en bleu,
  operations et memoire en rouge }
Function PadColor(K : LongInt) : LongInt;
Begin
  If (K = kDiv) Or (K = kMul) Or (K = kSub) Or (K = kAdd) Or (K = kEq) Or (K = kMod) Or
     ((K >= kBack) And (K <= kMP)) Or (K = kMM) Then PadColor := CLR_DARKRED
  Else PadColor := CLR_DARKBLUE;
End;

{ Disposition de la Calculatrice de Pasdows 95 (mode Standard), un peu
  plus large pour la police du systeme de PM (8 x 16) }
Procedure LayStd;
Const
  Pad : Array[0..19] Of LongInt = (
    7, 8, 9, kDiv, kSqrt, 4, 5, 6, kMul, kPct,
    1, 2, 3, kSub, kInv, 0, kNeg, kDot, kAdd, kEq);
Var R, C, I, K, Col : LongInt; T : String;
Begin
  CliW := 300; CliH := 228;
  AddBtn(0, 62, 44, 71, kBack, CLR_DARKRED, L('Retour', 'Back', 'R'#129'ck', 'Canc', 'Retr'));
  AddBtn(1, 139, 44, 71, kCE, CLR_DARKRED, 'CE');
  AddBtn(2, 216, 44, 72, kC, CLR_DARKRED, 'C');
  AddBtn(3, 12, 82, 40, kMC, CLR_DARKRED, 'MC');
  AddBtn(4, 12, 118, 40, kMR, CLR_DARKRED, 'MR');
  AddBtn(5, 12, 154, 40, kMS, CLR_DARKRED, 'MS');
  AddBtn(6, 12, 190, 40, kMP, CLR_DARKRED, 'M+');
  I := 7;
  For R := 0 To 3 Do
    For C := 0 To 4 Do
    Begin
      K := Pad[R * 5 + C];
      Col := CLR_DARKBLUE;
      T := '';
      Case K Of
        0..9 : T := Chr(48 + K);
        kDiv : T := '/';
        kMul : T := '*';
        kSub : T := '-';
        kAdd : T := '+';
        kEq : T := '=';
        kSqrt : T := 'sqrt';
        kPct : T := '%';
        kInv : T := '1/x';
        kNeg : T := '+/-';
        kDot : T := DecSep;
      End;
      If (K = kDiv) Or (K = kMul) Or (K = kSub) Or (K = kAdd) Or (K = kEq) Then Col := CLR_DARKRED;
      AddBtn(I, 62 + C * 46, 82 + R * 36, 42, K, Col, T);
      Inc(I);
    End;
  NBtn := 27;
End;

{ mode Scientifique : bascules (unite des angles, Inv, Hyp, F-E), 25
  fonctions, colonne de la memoire, pave numerique }
Procedure LaySci;
Const
  SF : Array[0..24] Of LongInt = (
    kSin, kCos, kTan, kSq, kCube,
    kLn, kLog, kExpX, kTenX, kPow,
    kFact, kSqrt, kRoot, kInv, kAbs,
    kInt, kFrac, kPi, kE, kExp,
    kLPar, kRPar, kMod, kPct, kDms);
  TG : Array[0..5] Of LongInt = (kDeg, kRad, kGrad, kInvT, kHyp, kFE);
  MM : Array[0..4] Of LongInt = (kMC, kMR, kMS, kMP, kMM);
  SP : Array[0..15] Of LongInt = (7, 8, 9, kDiv, 4, 5, 6, kMul, 1, 2, 3, kSub, 0, kNeg, kDot, kAdd);
Var R, C, K, Col : LongInt;
Begin
  CliW := 552; CliH := 276;
  For C := 0 To 5 Do Btn(10 + C * 56, 56, 52, TG[C], CLR_DARKGREEN, KeyLabel(TG[C]));
  Btn(354, 56, 92, kBack, CLR_DARKRED, KeyLabel(kBack));
  Btn(450, 56, 44, kCE, CLR_DARKRED, 'CE');
  Btn(498, 56, 44, kC, CLR_DARKRED, 'C');
  For R := 0 To 4 Do
    For C := 0 To 4 Do
    Begin
      K := SF[R * 5 + C];
      If (K = kPow) Or (K = kRoot) Or (K = kMod) Or (K = kLPar) Or (K = kRPar) Then Col := CLR_DARKRED
      Else Col := CLR_DARKPINK;
      Btn(10 + C * 56, 92 + R * 36, 52, K, Col, KeyLabel(K));
    End;
  For R := 0 To 4 Do Btn(300, 92 + R * 36, 44, MM[R], CLR_DARKRED, KeyLabel(MM[R]));
  For R := 0 To 3 Do
    For C := 0 To 3 Do
    Begin
      K := SP[R * 4 + C];
      Btn(354 + C * 48, 92 + R * 36, 44, K, PadColor(K), KeyLabel(K));
    End;
  Btn(354, 92 + 4 * 36, 188, kEq, CLR_DARKRED, '=');
End;

{ mode Financier : 20 touches financieres, memoire, pave du mode
  Standard }
Procedure LayFin;
Const
  FK : Array[0..19] Of LongInt = (
    kN, kIY, kPV, kPMT,
    kFV, kPY, kBeg, kRAZ,
    kAmInt, kAmCap, kAmBal, kVarP,
    kMarg, kMaj, kNomEff, kEffNom,
    kTaxP, kTaxM, kTx1, kTx2);
  Pad : Array[0..19] Of LongInt = (
    7, 8, 9, kDiv, kSqrt, 4, 5, 6, kMul, kPct,
    1, 2, 3, kSub, kInv, 0, kNeg, kDot, kAdd, kEq);
  MM : Array[0..3] Of LongInt = (kMC, kMR, kMS, kMP);
Var R, C, K, Col : LongInt;
Begin
  CliW := 580; CliH := 286;
  For R := 0 To 4 Do
    For C := 0 To 3 Do
    Begin
      K := FK[R * 4 + C];
      Case K Of
        kN, kIY, kPV, kPMT, kFV, kPY : Col := CLR_DARKPINK;
        kBeg : Col := CLR_DARKGREEN;
        kRAZ, kVarP, kMarg, kMaj : Col := CLR_DARKRED;
      Else
        Col := CLR_DARKBLUE;
      End;
      Btn(10 + C * 66, 102 + R * 36, 62, K, Col, KeyLabel(K));
    End;
  Btn(334, 102, 76, kBack, CLR_DARKRED, KeyLabel(kBack));
  Btn(414, 102, 76, kCE, CLR_DARKRED, 'CE');
  Btn(494, 102, 76, kC, CLR_DARKRED, 'C');
  For R := 0 To 3 Do Btn(280, 138 + R * 36, 44, MM[R], CLR_DARKRED, KeyLabel(MM[R]));
  For R := 0 To 3 Do
    For C := 0 To 4 Do
    Begin
      K := Pad[R * 5 + C];
      Btn(334 + C * 48, 138 + R * 36, 44, K, PadColor(K), KeyLabel(K));
    End;
End;

{ mode Programmeur : operations logiques, chiffres A a F, bases et
  tailles, memoire, pave numerique }
Procedure LayPrg;
Const
  PG : Array[0..49] Of LongInt = (
    kAnd, kOr, kXor, kNot, kRol, kRor, kBack, kCE, kC, kMod,
    kNand, kNor, kLsh, kRsh, 10, 11, 7, 8, 9, kDiv,
    kHex, kDec, kOct, kBin, 12, 13, 4, 5, 6, kMul,
    kQw, kDw, kWd, kBy, 14, 15, 1, 2, 3, kSub,
    kMC, kMR, kMS, kMP, -1, -1, 0, kNeg, kEq, kAdd);
Var R, C, K, Col : LongInt;
Begin
  CliW := 596; CliH := 372;
  For R := 0 To 4 Do
    For C := 0 To 9 Do
    Begin
      K := PG[R * 10 + C];
      If K >= 0 Then
      Begin
        If (K >= kAnd) And (K <= kRor) Then Col := CLR_DARKPINK
        Else If (K >= kHex) And (K <= kBy) Then Col := CLR_DARKGREEN
        Else Col := PadColor(K);
        Btn(10 + C * 58, 188 + R * 36, 54, K, Col, KeyLabel(K));
      End;
    End;
End;

{ mode Romain : colonne de la memoire, Retour CE C, lettres de M a I,
  Barre (vinculum), operations }
Procedure LayRom;
Const MM : Array[0..4] Of LongInt = (kMC, kMR, kMS, kMP, kMM);
Var R : LongInt;
Begin
  CliW := 342; CliH := 266;
  For R := 0 To 4 Do Btn(10, 82 + R * 36, 44, MM[R], CLR_DARKRED, KeyLabel(MM[R]));
  Btn(64, 82, 132, kBack, CLR_DARKRED, KeyLabel(kBack));
  Btn(200, 82, 64, kCE, CLR_DARKRED, 'CE');
  Btn(268, 82, 64, kC, CLR_DARKRED, 'C');
  Btn(64, 118, 64, kRM, CLR_DARKBLUE, 'M');
  Btn(132, 118, 64, kRD, CLR_DARKBLUE, 'D');
  Btn(200, 118, 64, kRC, CLR_DARKBLUE, 'C');
  Btn(268, 118, 64, kDiv, CLR_DARKRED, '/');
  Btn(64, 154, 64, kRL, CLR_DARKBLUE, 'L');
  Btn(132, 154, 64, kRX, CLR_DARKBLUE, 'X');
  Btn(200, 154, 64, kRV, CLR_DARKBLUE, 'V');
  Btn(268, 154, 64, kMul, CLR_DARKRED, '*');
  Btn(64, 190, 64, kRI, CLR_DARKBLUE, 'I');
  Btn(132, 190, 132, kBar, CLR_DARKGREEN, KeyLabel(kBar));
  Btn(268, 190, 64, kSub, CLR_DARKRED, '-');
  Btn(64, 226, 200, kEq, CLR_DARKRED, '=');
  Btn(268, 226, 64, kAdd, CLR_DARKRED, '+');
End;

Procedure Layout;
Begin
  NBtn := 0;
  Case Mode Of
    1 : LaySci;
    2 : LayFin;
    3 : LayPrg;
    4 : LayRom;
  Else
    LayStd;
  End;
End;

{ ligne (coordonnees de la disposition : Y vers le bas) }
Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CliH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CliH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ rectangle plein : X1..X2-1, Y1..Y2-1 (Y vers le bas) }
Procedure Fill(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CliH - Y2; Rc[2] := X2; Rc[3] := CliH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ cadre d'un pixel : haut et gauche Lt, bas et droite Dk (bornes incluses) }
Procedure Bevel(Hps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  GLine(Hps, X1, Y2, X1, Y1, Lt); GLine(Hps, X1, Y1, X2, Y1, Lt);
  GLine(Hps, X1 + 1, Y2, X2, Y2, Dk); GLine(Hps, X2, Y2, X2, Y1 + 1, Dk);
End;

{ champ en creux de PM (zone de saisie) }
Procedure Sunken(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  Bevel(Hps, X1, Y1, X2, Y2, CLR_DARKGRAY, CLR_WHITE);
  Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawText(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg, Fl : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X1; Rc[1] := CliH - Y2; Rc[2] := X2; Rc[3] := CliH - Y1;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, Fl);
End;

{ touche enfoncee en permanence : bascule active (unite des angles, Inv,
  Hyp, F-E, Debut, base et taille du mode Programmeur) }
Function BtnOn(I : LongInt) : Boolean;
Begin
  Case BK[I] Of
    kDeg : BtnOn := AngU = 0;
    kRad : BtnOn := AngU = 1;
    kGrad : BtnOn := AngU = 2;
    kInvT : BtnOn := InvOn;
    kHyp : BtnOn := HypOn;
    kFE : BtnOn := FEOn;
    kBeg : BtnOn := TBeg;
    kHex : BtnOn := PBase = 16;
    kDec : BtnOn := PBase = 10;
    kOct : BtnOn := PBase = 8;
    kBin : BtnOn := PBase = 2;
    kQw : BtnOn := PWs = 64;
    kDw : BtnOn := PWs = 32;
    kWd : BtnOn := PWs = 16;
    kBy : BtnOn := PWs = 8;
    kBar : BtnOn := RBar;
  Else
    BtnOn := False;
  End;
End;

{ touche inactive : chiffre absent de la base (mode Programmeur) }
Function BtnDis(I : LongInt) : Boolean;
Begin
  BtnDis := ((Mode = 3) And (BK[I] >= 0) And (BK[I] <= 15) And (BK[I] >= PBase)) Or
            ((BK[I] = kBar) And Not RomBig);
End;

Function BtnLabel(I : LongInt) : String;
Var K : LongInt;
Begin
  K := BK[I];
  If (Mode = 1) And ((K = kSin) Or (K = kCos) Or (K = kTan) Or (K = kDms)) Then BtnLabel := FuncName(K)
  Else BtnLabel := BT[I];
End;

{ bouton poussoir de PM (comme ceux de PMWIN : blanc et noir a
  l'exterieur, gris fonce a l'interieur ; enfonce : inverse) }
Procedure DrawBtn(Hps, I : LongInt);
Var Dn : Boolean; D, X1, Y1, X2, Y2, Fg : LongInt;
Begin
  Dn := ((Pressed = I) And (Hot = I)) Or BtnOn(I);
  X1 := BX[I]; Y1 := BY[I]; X2 := BX[I] + BW[I] - 1; Y2 := BY[I] + BH[I] - 1;
  Fill(Hps, X1, Y1, X2 + 1, Y2 + 1, CLR_PALEGRAY);
  If Dn Then
  Begin
    Bevel(Hps, X1, Y1, X2, Y2, CLR_BLACK, CLR_WHITE);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_DARKGRAY, CLR_PALEGRAY);
  End
  Else
  Begin
    Bevel(Hps, X1, Y1, X2, Y2, CLR_WHITE, CLR_BLACK);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_PALEGRAY, CLR_DARKGRAY);
  End;
  D := Ord(Dn);
  If BtnDis(I) Then Fg := CLR_DARKGRAY Else Fg := BC[I];
  DrawText(Hps, X1 + 2 + D, Y1 + 2 + D, X2 - 1 + D, Y2 - 1 + D, BtnLabel(I), Fg, CLR_PALEGRAY,
           DT_CENTER Or DT_VCENTER);
End;

{ fin d'un texte trop long (N caracteres au plus) }
Function Tail(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := '...' + Copy(S, Length(S) - N + 4, N - 3);
  Tail := S;
End;

{ zone d'affichage en creux (fond blanc) }
Procedure DispBox(Hps, Y1, Y2 : LongInt);
Begin
  Fill(Hps, 12, Y1 + 2, CliW - 12, Y2 - 1, CLR_WHITE);
  Sunken(Hps, 10, Y1, CliW - 11, Y2);
End;

{ indicateur de memoire (case en creux, comme le mode Standard) }
Procedure MemBox(Hps, X, Y : LongInt; On : Boolean);
Begin
  Fill(Hps, X + 2, Y + 2, X + 38, Y + 28, CLR_PALEGRAY);
  Sunken(Hps, X, Y, X + 39, Y + 29);
  If On Then DrawText(Hps, X + 2, Y + 2, X + 38, Y + 28, 'M', CLR_BLACK, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
End;

Procedure PaintSci(Hps : LongInt);
Var S : String; N : LongInt;
Begin
  DispBox(Hps, 8, 49);
  { expression en cours (gris fonce) au-dessus du nombre }
  If ShowEq Then S := EqTxt Else S := ExprS + OperTxt;
  N := (CliW - 32) Div 8;
  If S <> '' Then DrawText(Hps, 14, 11, CliW - 14, 27, Tail(S, N), CLR_DARKGRAY, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
  S := DispText;
  DrawText(Hps, 14, 30, CliW - 14, 46, Tail(S, N - 8), CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
  If MemV <> 0 Then DrawText(Hps, 16, 30, 32, 46, 'M', CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  If Depth > 0 Then
    DrawText(Hps, 32, 30, 80, 46, '(=' + Chr(48 + Depth Mod 10), CLR_DARKRED, CLR_WHITE, DT_LEFT Or DT_VCENTER);
End;

Procedure PaintFin(Hps : LongInt);
Var S : String; N : LongInt;
Begin
  DispBox(Hps, 8, 35);
  N := (CliW - 32) Div 8;
  DrawText(Hps, 14, 10, CliW - 16, 34, Tail(DispText, N), CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
  { registres et resultat de la derniere operation financiere }
  DispBox(Hps, 40, 96);
  DrawText(Hps, 16, 43, 156, 59, 'N = ' + ShortNum(TN), CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  DrawText(Hps, 160, 43, 336, 59, RegName(kIY) + ' = ' + ShortNum(TI) + ' %', CLR_BLACK, CLR_WHITE,
           DT_LEFT Or DT_VCENTER);
  DrawText(Hps, 340, 43, 466, 59, RegName(kPY) + ' = ' + ShortNum(TPY), CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  If TBeg Then S := L('D'#130'but', 'Begin', 'Anfang', 'Inizio', 'Inicio')
  Else S := L('Fin', 'End', 'Ende', 'Fine', 'Fin');
  DrawText(Hps, 470, 43, CliW - 14, 59, S, CLR_DARKGREEN, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  DrawText(Hps, 16, 59, 196, 75, 'PV = ' + ShortNum(TPV), CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  DrawText(Hps, 200, 59, 386, 75, 'PMT = ' + ShortNum(TPMT), CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  DrawText(Hps, 390, 59, CliW - 14, 75, 'FV = ' + ShortNum(TFV), CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  If FinInfo <> '' Then
    DrawText(Hps, 16, 76, CliW - 14, 92, Copy(FinInfo, 1, N), CLR_DARKBLUE, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  MemBox(Hps, 280, 102, MemV <> 0);
End;

{ mode Romain : operation en cours (ou message), nombre romain (partie
  barree : vinculum, trait au-dessus des lettres), equivalent decimal et
  reste de la division }
Procedure PaintRom(Hps : LongInt);
Var S, Hi, Lo, Rs : String; N, X2, XH1, XH2 : LongInt; V : Double;
Begin
  DispBox(Hps, 8, 74);
  N := (CliW - 32) Div 8;
  If RInfo <> '' Then
    DrawText(Hps, 16, 11, CliW - 16, 27, Copy(RInfo, 1, N), CLR_DARKRED, CLR_WHITE, DT_LEFT Or DT_VCENTER)
  Else If RExpr <> '' Then
    DrawText(Hps, 16, 11, CliW - 16, 27, Tail(RExpr, N), CLR_DARKGRAY, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
  If MemV <> 0 Then DrawText(Hps, 16, 33, 32, 49, 'M', CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  X2 := CliW - 16;
  If IsErr Then
  Begin
    DrawText(Hps, 34, 33, X2, 49, Copy(ErrMsg, 1, N - 2), CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
    Exit;
  End;
  If Entering Then
  Begin
    Hi := RHi; Lo := RLo; V := RomEntVal; S := RomEntTxt;
  End
  Else
  Begin
    RomParts(Cur, Hi, Lo); V := Cur; S := RomTxt(Cur);
  End;
  If (Hi = '') And (Lo = '') Then
    DrawText(Hps, 34, 33, X2, 49, 'nulla', CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER)
  Else
  Begin
    If Lo <> '' Then
      DrawText(Hps, X2 - 8 * Length(Lo), 33, X2, 49, Lo, CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
    If Hi <> '' Then
    Begin
      XH2 := X2 - 8 * Length(Lo);
      If Lo <> '' Then XH2 := XH2 - 4;
      XH1 := XH2 - 8 * Length(Hi);
      DrawText(Hps, XH1, 33, XH2, 49, Hi, CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
      { vinculum : trait de deux points au-dessus de la partie barree }
      GLine(Hps, XH1 + 1, 30, XH2 - 1, 30, CLR_BLACK);
      GLine(Hps, XH1 + 1, 31, XH2 - 1, 31, CLR_BLACK);
    End;
  End;
  { equivalent decimal et reste }
  S := S + ' = ' + NumTxt(V);
  Rs := '';
  If RRem > 0 Then
  Begin
    Rs := L('reste ', 'remainder ', 'Rest ', 'resto ', 'resto ') + RomTxt(RRem) + ' = ' + NumTxt(RRem);
    If Length(S) + Length(Rs) + 2 > N Then Rs := L('reste ', 'rem. ', 'Rest ', 'resto ', 'resto ') + RomTxt(RRem);
    If Length(S) + Length(Rs) + 2 > N Then S := '= ' + NumTxt(V);
  End;
  DrawText(Hps, 16, 54, CliW - 16, 70, S, CLR_DARKBLUE, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  If Rs <> '' Then DrawText(Hps, 16, 54, CliW - 16, 70, Rs, CLR_DARKRED, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
End;

{ abscisse de la case du bit (moitie H, rang J de 0 a 15 dans la moitie) }
Function BitX(H, J : LongInt) : LongInt;
Begin
  BitX := (CliW - (HalfW + 216)) Div 2 + H * HalfW + J * BitPitch + (J Div 4) * 8;
End;

Procedure PaintPrg(Hps : LongInt);
Const BName : Array[0..3] Of String[3] = ('HEX', 'DEC', 'OCT', 'BIN');
      BVal : Array[0..3] Of LongInt = (16, 10, 8, 2);
Var S : String; I, R, H, J, B, X, Y, Fg : LongInt; U : Int64;
Begin
  DispBox(Hps, 8, 35);
  If IsErr Then S := ErrMsg Else S := PStr(PCur, PBase);
  DrawText(Hps, 14, 10, CliW - 16, 34, S, CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
  For I := 0 To 3 Do
    If BVal[I] = PBase Then DrawText(Hps, 16, 10, 48, 34, BName[I], CLR_DARKGRAY, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  If PMem <> 0 Then DrawText(Hps, 52, 10, 64, 34, 'M', CLR_BLACK, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  { la valeur dans les quatre bases (clic : choix de la base) }
  DispBox(Hps, 40, 108);
  For I := 0 To 3 Do
  Begin
    Y := 43 + I * 16;
    If BVal[I] = PBase Then
    Begin
      Fg := CLR_DARKRED;
      DrawText(Hps, 16, Y, 26, Y + 16, '>', Fg, CLR_WHITE, DT_LEFT Or DT_VCENTER);
    End
    Else Fg := CLR_BLACK;
    DrawText(Hps, 26, Y, 60, Y + 16, BName[I], Fg, CLR_WHITE, DT_LEFT Or DT_VCENTER);
    If IsErr Then S := '' Else S := PStr(PCur, BVal[I]);
    DrawText(Hps, 64, Y, CliW - 14, Y + 16, S, Fg, CLR_WHITE, DT_LEFT Or DT_VCENTER);
  End;
  { les 64 bits (clic : inverse le bit ; au-dela de la taille : gris) }
  DispBox(Hps, 112, 180);
  If IsErr Then U := 0 Else U := PCur;
  For R := 0 To 1 Do
    For H := 0 To 1 Do
      For J := 0 To 15 Do
      Begin
        B := 63 - (R * 32 + H * 16 + J);
        X := BitX(H, J);
        Y := 115 + R * 32;
        If ((U Shr B) And One) <> 0 Then S := '1' Else S := '0';
        If B >= PWs Then Fg := CLR_DARKGRAY
        Else If S = '1' Then Fg := CLR_DARKBLUE
        Else Fg := CLR_BLACK;
        DrawText(Hps, X, Y, X + BitPitch, Y + 16, S, Fg, CLR_WHITE, DT_CENTER Or DT_VCENTER);
        If (J Mod 4) = 0 Then
        Begin
          S := Chr(48 + B Div 10) + Chr(48 + B Mod 10);
          If B < 10 Then S := Chr(48 + B);
          DrawText(Hps, X, Y + 16, X + 40, Y + 32, S, CLR_DARKGRAY, CLR_WHITE, DT_LEFT Or DT_VCENTER);
        End;
      End;
End;

{ bit sous la souris (-1 : aucun) }
Function HitBit(X, Y : LongInt) : LongInt;
Var R, H, J, Bx0 : LongInt;
Begin
  HitBit := -1;
  If (Y >= 115) And (Y < 131) Then R := 0
  Else If (Y >= 147) And (Y < 163) Then R := 1
  Else Exit;
  For H := 0 To 1 Do
    For J := 0 To 15 Do
    Begin
      Bx0 := BitX(H, J);
      If (X >= Bx0) And (X < Bx0 + BitPitch) Then HitBit := 63 - (R * 32 + H * 16 + J);
    End;
End;

{ ligne des bases sous la souris (-1 : aucune) }
Function HitBase(X, Y : LongInt) : LongInt;
Begin
  If (X >= 12) And (X < CliW - 12) And (Y >= 43) And (Y < 107) Then HitBase := (Y - 43) Div 16
  Else HitBase := -1;
End;

Procedure Paint(H : LongInt);
Var Hps, I : LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Fill(Hps, 0, 0, CliW, CliH, CLR_PALEGRAY);
  Case Mode Of
    1 : PaintSci(Hps);
    2 : PaintFin(Hps);
    3 : PaintPrg(Hps);
    4 : PaintRom(Hps);
  Else
    Begin
      { affichage : zone de saisie en creux, texte aligne a droite }
      Fill(Hps, 12, 10, 288, 34, CLR_WHITE);
      Sunken(Hps, 10, 8, 289, 35);
      S := DispText;
      If Length(S) > 33 Then S := Copy(S, 1, 33);
      DrawText(Hps, 14, 10, 284, 34, S, CLR_BLACK, CLR_WHITE, DT_RIGHT Or DT_VCENTER);
      { indicateur de memoire }
      Fill(Hps, 14, 46, 50, 72, CLR_PALEGRAY);
      Sunken(Hps, 12, 44, 51, 73);
      If MemV <> 0 Then DrawText(Hps, 14, 46, 50, 72, 'M', CLR_BLACK, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
    End;
  End;
  For I := 0 To NBtn - 1 Do DrawBtn(Hps, I);
  Dummy := WinEndPaint(Hps);
End;

Function HitBtn(X, Y : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To NBtn - 1 Do
    If (X >= BX[I]) And (X < BX[I] + BW[I]) And (Y >= BY[I]) And (Y < BY[I] + BH[I]) Then R := I;
  HitBtn := R;
End;

{ ------------------------------------------------------------- menus }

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

Function Chk(B : Boolean) : LongInt;
Begin
  If B Then Chk := MIA_CHECKED Else Chk := 0;
End;

{ barre de menus de PM : Edition, Affichage, Aide }
Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEdit, L('~Edition', '~Edit', '~Bearbeiten', '~Modifica', '~Edici'#162'n'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idCopy, L('~Copier', '~Copy', '~Kopieren', '~Copia', '~Copiar') + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, idPaste, L('C~oller', '~Paste', '~Einf'#129'gen', '~Incolla', '~Pegar') + Chr(9) + 'Ctrl+V');
  MenuClose(H1, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idView, L('~Affichage', '~View', '~Ansicht', '~Visualizza', '~Ver'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, Chk(Mode = 0), idStd, L('S~tandard', 'S~tandard', 'S~tandard', 'S~tandard', '~Est'#160'ndar'));
  MItem(MIS_TEXT, Chk(Mode = 1), idSci, L('~Scientifique', '~Scientific', '~Wissenschaftlich', '~Scientifica',
        '~Cient'#161'fica'));
  MItem(MIS_TEXT, Chk(Mode = 2), idFin, L('~Financier', '~Financial', '~Finanzen', '~Finanziaria',
        '~Financiera'));
  MItem(MIS_TEXT, Chk(Mode = 3), idPrg, L('~Programmeur', '~Programmer', '~Programmierer', '~Programmatore',
        '~Programador'));
  MItem(MIS_TEXT, Chk(Mode = 4), idRom, L('~Romain', '~Roman', '~R'#148'misch', '~Romano', '~Romano'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, Chk(RomBig), idBig, L('~Grands nombres (vinculum)', '~Large numbers (vinculum)',
        '~Gro'#225'e Zahlen (Vinculum)', '~Grandi numeri (vinculum)', '~N'#163'meros grandes (vinculum)'));
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, L('A~ide', '~Help', '~Hilfe', '~Guida', '~Ayuda'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idHelp, L('~Index de l''aide', 'Help ~index', 'Hilfe~index', '~Indice della guida',
        #161'~ndice de ayuda'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, L('~A propos de la Calculatrice...', '~About Calculator...',
        #154'ber ~Rechner...', '~Informazioni su Calcolatrice...', '~Acerca de Calculadora...'));
  MenuClose(H1, 3);
  MenuClose(H0, 3);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

{ coche du mode courant dans le menu Affichage }
Procedure SetMarks;
Var I : LongInt;
Begin
  If MenuHw = 0 Then Exit;
  For I := 0 To 4 Do
    If I = Mode Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (idStd + I) Or $10000,
                                         MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (idStd + I) Or $10000, MIA_CHECKED);
  If RomBig Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, idBig Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, idBig Or $10000, MIA_CHECKED);
End;

Function AppName : String;
Begin
  AppName := L('Calculatrice', 'Calculator', 'Rechner', 'Calcolatrice', 'Calculadora');
End;

Procedure About;
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame,
                         Z(AppName + Chr(10) + 'OS/2-0 (Presentation Manager)' + Chr(10) +
                           L('Port'#130'e de Pasdows 95', 'Ported from Pasdows 95', 'Portiert von Pasdows 95',
                             'Portata da Pasdows 95', 'Portada de Pasdows 95') + Chr(10) +
                           'Copyright Gladir.com 2026'),
                         Z2(L('A propos de la Calculatrice', 'About Calculator', #154'ber Rechner',
                              'Informazioni su Calcolatrice', 'Acerca de Calculadora')),
                         0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

{ ------------------------------------------------------------- aide }

Procedure HAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < 2040 Then
    Begin
      HelpBuf[HelpLen] := Ord(S[K]);
      Inc(HelpLen);
    End;
  HelpBuf[HelpLen] := 0;
End;

{ touches et fonctionnement du mode courant (boite de message : 60
  caracteres par ligne, 22 lignes au plus) }
Procedure ShowHelp;
Var T : String;
Begin
  HelpLen := 0; HelpBuf[0] := 0;
  Case Mode Of
    0 :
    Begin
      T := LF('Standard', 'Standard');
      HAdd(LF('Op'#130'rations de gauche '#133' droite, racine carr'#130'e, pourcentage (a + b % = a + a*b/100), '
              + 'inverse, m'#130'moire (MC, MR, MS, M+).',
              'Left-to-right operations, square root, percent, reciprocal, memory (MC, MR, MS, M+).'));
      HAdd(Chr(10) + Chr(10));
      HAdd(LF('Clavier : chiffres, virgule ou point, + - * /, Entr'#130'e ou =, @ racine, %, R 1/x, F9 +/-, '
              + 'Retour arri'#138're, Suppr CE, Echap C, Ctrl+L MC, Ctrl+R MR, Ctrl+M MS, Ctrl+P M+.',
              'Keys: digits, comma or point, + - * /, Enter or =, @ sqrt, %, R 1/x, F9 +/-, Backspace, Del CE, '
              + 'Esc C, Ctrl+L MC, Ctrl+R MR, Ctrl+M MS, Ctrl+P M+.'));
    End;
    1 :
    Begin
      T := LF('Scientifique', 'Scientific');
      HAdd(LF('Priorit'#130' des op'#130'rateurs (x^y et x^1/y, puis * / Mod, puis + -) et parenth'#138'ses ; '
              + 'l''expression est affich'#130'e au-dessus du nombre. Inv : fonctions inverses ; Hyp : '
              + 'hyperboliques ; Deg, Rad, Grad : unit'#130' des angles.',
              'Operator precedence (x^y and x^1/y, then * / Mod, then + -) and parentheses; the expression is '
              + 'shown above the number. Inv: inverse functions; Hyp: hyperbolic; Deg, Rad, Grad: angle unit.'));
      HAdd(LF(' F-E : notation scientifique. Exp : exposant (1,5 Exp 3 = 1500). dms : degr'#130's en '
              + 'd.mmss (Inv : l''inverse).',
              ' F-E: scientific notation. Exp: exponent (1.5 Exp 3 = 1500). dms: degrees to d.mmss (Inv: back).'));
      HAdd(Chr(10) + Chr(10));
      HAdd(LF('Clavier : s sin, o cos, t tan, i Inv, h Hyp, n ln, l log, k e^x, g 10^x, q x^2, # x^3, '
              + 'y ou ^ x^y, u x^1/y, @ racine, ! n!, r 1/x, a |x|, ; Int, : Frac, p pi, e, x Exp, v F-E, ',
              'Keys: s sin, o cos, t tan, i Inv, h Hyp, n ln, l log, k e^x, g 10^x, q x^2, # x^3, '
              + 'y or ^ x^y, u x^1/y, @ sqrt, ! n!, r 1/x, a |x|, ; Int, : Frac, p pi, e, x Exp, v F-E, '));
      HAdd(LF('m Mod, d dms, ( ), F2 Deg, F3 Rad, F4 Grad, Ctrl+Q M-.',
              'm Mod, d dms, ( ), F2 Deg, F3 Rad, F4 Grad, Ctrl+Q M-.'));
    End;
    2 :
    Begin
      T := LF('Financier', 'Financial');
      HAdd(LF('Tapez un nombre puis N, I/an, PV, PMT ou FV pour le m'#130'moriser ; la touche press'#130'e '
              + 'juste apr'#138's une autre touche financi'#138're calcule la valeur manquante. Argent re'#135'u '
              + 'positif, vers'#130' n'#130'gatif. ',
              'Type a number then N, I/YR, PV, PMT or FV to store it; the key pressed right after another '
              + 'financial key computes the missing value. Money received is positive, paid negative. '));
      HAdd(LF('P/an : p'#130'riodes par an ; D'#130'but : paiements en d'#130'but de p'#130'riode.',
              'P/YR: periods per year; Begin: payments at start of period.'));
      HAdd(Chr(10));
      HAdd(LF('Int, Cap, Solde : amortissement de la p'#130'riode affich'#130'e. a Var% b : variation en %. '
              + 'Co'#150't Marge % et co'#150't Major. % : prix de vente. ',
              'Int, Prin, Bal: amortization of the period shown. a %Chg b: percent change. Cost Margin % and '
              + 'cost Markup %: selling price. '));
      HAdd(LF('+Taxes, -Taxes : Taxe 1 et Taxe 2 (TPS 5 % et TVQ 9,975 % par d'#130'faut ; un taux puis '
              + 'Taxe 1 ou Taxe 2 le change ; 0 : une seule taxe, comme la TVA). Nom>Eff, Eff>Nom : taux '
              + 'nominal et effectif selon P/an.',
              '+Tax, -Tax: Tax 1 and Tax 2 (5 % and 9.975 % by default; a rate then Tax 1 or Tax 2 changes '
              + 'it). Nom>Eff, Eff>Nom: nominal and effective rates for P/YR.'));
      HAdd(Chr(10));
      HAdd(LF('Clavier : n N, i I/an, v PV, p PMT, f FV, y P/an, b D'#130'but, z RAZ, k Int, l Cap, o Solde, '
              + 'g Var%, h Marge, j Major., t +Taxes, u -Taxes, [ Taxe 1, ] Taxe 2, x Nom>Eff, w Eff>Nom.',
              'Keys: n N, i I/YR, v PV, p PMT, f FV, y P/YR, b Begin, z Clear, k Int, l Prin, o Bal, g %Chg, '
              + 'h Margin, j Markup, t +Tax, u -Tax, [ Tax 1, ] Tax 2, x Nom>Eff, w Eff>Nom.'));
    End;
    3 :
    Begin
      T := LF('Programmeur', 'Programmer');
      HAdd(LF('Entiers sign'#130's de 64, 32, 16 ou 8 bits, en hexad'#130'cimal, d'#130'cimal, octal ou '
              + 'binaire. Cliquez sur un bit pour l''inverser, sur HEX, DEC, OCT ou BIN pour changer de base. ',
              'Signed 64, 32, 16 or 8-bit integers in hex, decimal, octal or binary. Click a bit to flip it, '
              + 'HEX, DEC, OCT or BIN to change base. '));
      HAdd(LF('Op'#130'rations de gauche '#133' droite, r'#130'sultat ramen'#130' '#133' la taille choisie ; '
              + 'Lsh, Rsh : d'#130'calages (Rsh garde le signe) ; RoL, RoR : rotation d''un bit.',
              'Left-to-right operations, result truncated to the word size; Lsh, Rsh: shifts (Rsh keeps the '
              + 'sign); RoL, RoR: rotate one bit.'));
      HAdd(Chr(10) + Chr(10));
      HAdd(LF('Clavier : 0-9 et A-F selon la base, + - * /, % Mod, & And, | Or, ^ Xor, ~ Not, n Nand, '
              + 'o Nor, < Lsh, > Rsh, j RoL, k RoR, F5 Hex, F6 Dec, F7 Oct, F8 Bin, F12 Qword, F2 Dword, '
              + 'F3 Word, F4 Byte.',
              'Keys: 0-9 and A-F by base, + - * /, % Mod, & And, | Or, ^ Xor, ~ Not, n Nand, o Nor, < Lsh, '
              + '> Rsh, j RoL, k RoR, F5 Hex, F6 Dec, F7 Oct, F8 Bin, F12 Qword, F2 Dword, F3 Word, F4 Byte.'));
    End;
    4 :
    Begin
      T := LF('Romain', 'Roman');
      HAdd(LF('Calcul entier en chiffres romains. Seule la forme canonique se tape : IV, IX, XL, XC, CD, CM, '
              + 'trois lettres identiques au plus (IIII, VX, IL sont refus'#130's). ',
              'Integer arithmetic in Roman numerals. Only the canonical form can be typed: IV, IX, XL, XC, CD, '
              + 'CM, at most three identical letters (IIII, VX, IL are refused). '));
      HAdd(LF('0 s''affiche nulla ; un r'#130'sultat n'#130'gatif ou trop grand donne un message. La division '
              + 'donne le quotient et montre le reste.',
              '0 is shown as nulla; a negative or too large result gives a message. Division gives the quotient '
              + 'and shows the remainder.'));
      HAdd(Chr(10));
      HAdd(LF('Grands nombres (menu Affichage) : au-del'#133' de 3999, les milliers sont barr'#130's (vinculum, '
              + 'x1000), jusqu'''#133' 3 999 999. Barre, lettres des milliers, Barre, puis le reste. En texte : '
              + '(XII)CCXXXIV = 12234.',
              'Large numbers (View menu): above 3999 the thousands are barred (vinculum, x1000), up to '
              + '3,999,999. Bar, thousands letters, Bar, then the rest. As text: (XII)CCXXXIV = 12234.'));
      HAdd(Chr(10));
      HAdd(LF('Clavier : I V X L C D M (ou minuscules), + - * /, Entr'#130'e ou =, _ ou F2 Barre, Retour '
              + 'arri'#138're, Suppr CE, Echap C, Ctrl+L MC, Ctrl+R MR, Ctrl+M MS, Ctrl+P M+, Ctrl+Q M-. '
              + 'Coller accepte un nombre romain ou d'#130'cimal.',
              'Keys: I V X L C D M (or lower case), + - * /, Enter or =, _ or F2 Bar, Backspace, Del CE, Esc C, '
              + 'Ctrl+L MC, Ctrl+R MR, Ctrl+M MS, Ctrl+P M+, Ctrl+Q M-. Paste accepts Roman or decimal.'));
    End;
  End;
  HAdd(Chr(10) + Chr(10));
  HAdd(LF('Affichage : Standard, Scientifique, Financier, Programmeur, Romain. Ctrl+C copie, Ctrl+V colle.',
          'View: Standard, Scientific, Financial, Programmer, Roman. Ctrl+C copies, Ctrl+V pastes.'));
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@HelpBuf),
                         Z2(LF('Aide - mode ', 'Help - ') + T), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

{ ------------------------------------------- reglages (OS2.INI) }

Function CfgGet(K : String) : String;
Var B : Array[0..63] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z('OS2CALC'), Z2(K), 0, LongInt(@B), 60);
  CfgGet := GetZ(LongInt(@B));
End;

Procedure CfgPut(K, V : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z('OS2CALC'), Z2(K), Z3(V));
End;

Function CfgNum(K : String; Df, Lo, Hi : Double) : Double;
Var S : String; V : Double;
Begin
  S := CfgGet(K);
  If S = '' Then V := Df Else V := ParseNum(S);
  If BadNum(V) Or (V < Lo) Or (V > Hi) Then V := Df;
  CfgNum := V;
End;

Procedure SaveCfg;
Begin
  If TestMode Then Exit;
  CfgPut('Mode', Chr(48 + Mode));
  CfgPut('Angle', Chr(48 + AngU));
  CfgPut('Base', NumTxt(PBase));
  CfgPut('Taille', NumTxt(PWs));
  CfgPut('PAn', NoSep(FmtNumG(TPY, 15, False)));
  CfgPut('Debut', Chr(48 + Ord(TBeg)));
  CfgPut('Taxe1', NoSep(FmtNumG(Tx1, 15, False)));
  CfgPut('Taxe2', NoSep(FmtNumG(Tx2, 15, False)));
  CfgPut('Vinculum', Chr(48 + Ord(RomBig)));
End;

Procedure LoadCfg;
Var B : LongInt;
Begin
  Mode := Trunc(CfgNum('Mode', 0, 0, 4));
  AngU := Trunc(CfgNum('Angle', 0, 0, 2));
  B := Trunc(CfgNum('Base', 10, 2, 16));
  If (B = 2) Or (B = 8) Or (B = 10) Or (B = 16) Then PBase := B;
  B := Trunc(CfgNum('Taille', 64, 8, 64));
  If (B = 8) Or (B = 16) Or (B = 32) Or (B = 64) Then PWs := B;
  TPY := CfgNum('PAn', 12, 1, 100000);
  TBeg := CfgNum('Debut', 0, 0, 1) = 1;
  Tx1 := CfgNum('Taxe1', 5, 0, 1000);
  Tx2 := CfgNum('Taxe2', 9.975, 0, 1000);
  RomBig := CfgNum('Vinculum', 1, 0, 1) = 1;
End;

{ ------------------------------------------------------ changement de mode }

{ etat du calcul remis a zero (pas la memoire ni les registres) }
Procedure ResetState;
Begin
  Entering := False; Op := 0; Acc := 0; HaveLast := False; IsErr := False;
  VN := 0; ON := 0; Depth := 0; ExprS := ''; OperTxt := ''; EqTxt := '';
  ShowEq := False; LastWasOp := False; InvOn := False; HypOn := False;
  POp := 0; PAcc := 0; PEnt := False; PHasOpd := True; PHaveLast := False;
  FinInfo := ''; FinLast := False;
  RHi := ''; RLo := ''; RExpr := ''; RInfo := ''; RBar := False; RRem := -1;
  Pressed := -1; Hot := -1;
End;

{ taille de la fenetre selon le mode (le haut de la fenetre reste en
  place ; elle reste dans l'ecran) }
Procedure FitWindow;
Var Swp : Array[0..8] Of LongInt; Fw, Fh, X, Y, Top, Sw, Sh : LongInt;
Begin
  If Frame = 0 Then Exit;
  Fw := CliW + FrDW; Fh := CliH + FrDH;
  FillChar(Swp, SizeOf(Swp), 0);
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := Swp[4]; Top := Swp[3] + Swp[1];
  Y := Top - Fh;
  If X + Fw > Sw Then X := Sw - Fw;
  If X < 0 Then X := 0;
  If Y + Fh > Sh Then Y := Sh - Fh;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Frame, 0, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE);
  Redraw;
End;

Procedure SetMode(M : LongInt);
Var V : Double;
Begin
  If (M < 0) Or (M > 4) Or (M = Mode) Then Exit;
  { la valeur affichee passe d'un mode a l'autre }
  If IsErr Then V := 0
  Else If Mode = 3 Then V := I64ToDbl(PCur)
  Else V := CurVal;
  ResetState;
  If M = 3 Then
  Begin
    PCur := PNorm(DblToI64(V));
    PEnt := False;
  End
  Else If M = 4 Then
  Begin
    { mode Romain : entier de 0 (nulla) a la limite, sinon nulla }
    If RomOk(V) Then Cur := V
    Else
    Begin
      Cur := 0;
      RInfo := NumTxt(V) + L(' : non repr'#130'sentable', ': not representable', ': nicht darstellbar',
                             ': non rappresentabile', ': no representable');
    End;
  End
  Else Cur := V;
  Mode := M;
  Layout;
  FitWindow;
  SetMarks;
  SaveCfg;
End;

{ menu Affichage - Grands nombres (vinculum) : limite 3999 ou 3 999 999 }
Procedure ToggleBig;
Var V : Double;
Begin
  RomBig := Not RomBig;
  If (Mode = 4) And Not IsErr Then
  Begin
    V := CurVal;
    Entering := False; RBar := False; RInfo := '';
    If V > RomLimit Then
    Begin
      Cur := 0;
      RInfo := NumTxt(V) + L(' : hors limites', ': out of range', ': au'#225'erhalb', ': fuori limite',
                             ': fuera de rango');
    End
    Else Cur := V;
  End;
  SetMarks;
  SaveCfg;
  Redraw;
End;

{ ------------------------------------------------- fenetre principale }

{ clavier : WM_CHAR de PM (mp1 : indicateurs KC_* ; mp2 : caractere et
  touche virtuelle) }
Function DoChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch, K : LongInt;
Begin
  DoChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    DoChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    K := -1;
    Case Vk Of
      VK_DELETE : K := kCE;
      VK_F9 : K := kNeg;
      VK_BACKSPACE : K := kBack;
      VK_ESC : K := kC;
      VK_ENTER, VK_NEWLINE : K := kEq;
    End;
    If Mode = 4 Then
      Case Vk Of
        VK_F2 : K := kBar;
        VK_F9 : K := -1;
      End;
    If Mode = 1 Then
      Case Vk Of
        VK_F2 : K := kDeg;
        VK_F3 : K := kRad;
        VK_F4 : K := kGrad;
      End;
    If Mode = 3 Then
      Case Vk Of
        VK_F5 : K := kHex;
        VK_F6 : K := kDec;
        VK_F7 : K := kOct;
        VK_F8 : K := kBin;
        VK_F12 : K := kQw;
        VK_F2 : K := kDw;
        VK_F3 : K := kWd;
        VK_F4 : K := kBy;
      End;
    If K >= 0 Then
    Begin
      ModeKey(K);
      Exit;
    End;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    DoChar := False;
    Exit;
  End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    { Ctrl+lettre : la lettre (PM) ou son code de controle }
    If (Ch >= 97) And (Ch <= 122) Then Ch := Ch - 96
    Else If (Ch >= 65) And (Ch <= 90) Then Ch := Ch - 64;
    Case Ch Of
      3 : CopyText;
      22 : PasteText;
      12 : ModeKey(kMC);
      18 : ModeKey(kMR);
      13 : ModeKey(kMS);
      16 : ModeKey(kMP);
      17 :
        If Mode <> 0 Then ModeKey(kMM) Else DoChar := False;
    Else
      DoChar := False;
    End;
    Exit;
  End;
  If (Fl And KC_CHAR) = 0 Then
  Begin
    DoChar := False;
    Exit;
  End;
  K := ModeCharKey(Ch);
  If K >= 0 Then ModeKey(K) Else DoChar := False;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, X, Y : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
      I := HitBtn(X, Y);
      If I >= 0 Then
      Begin
        If BtnDis(I) Then Beep
        Else
        Begin
          Pressed := I; Hot := I;
          Dummy := WinSetCapture(HWND_DESKTOP, H);
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
      End
      Else If Mode = 3 Then
      Begin
        { mode Programmeur : clic sur un bit ou sur une ligne de base }
        I := HitBit(X, Y);
        If I >= 0 Then PToggleBit(I)
        Else
        Begin
          I := HitBase(X, Y);
          If I >= 0 Then PrgKey(kHex + I);
        End;
      End;
      ClientProc := 1;
    End;
    WM_MOUSEMOVE :
    Begin
      If Pressed >= 0 Then
      Begin
        X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
        I := HitBtn(X, Y);
        If I <> Hot Then
        Begin
          Hot := I;
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
      End;
      ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_BUTTON1UP :
    Begin
      If Pressed >= 0 Then
      Begin
        X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
        I := Pressed;
        Pressed := -1; Hot := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If HitBtn(X, Y) = I Then ModeKey(BK[I])
        Else Dummy := WinInvalidateRect(H, 0, 0);
      End;
      ClientProc := 1;
    End;
    WM_CHAR :
      If DoChar(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND :
      Case Lo16(Mp1) Of
        idCopy : CopyText;
        idPaste : PasteText;
        idStd, idSci, idFin, idPrg, idRom : SetMode(Lo16(Mp1) - idStd);
        idBig : ToggleBig;
        idHelp : ShowHelp;
        idAbout : About;
      End;
    WM_CLOSE :
    Begin
      SaveCfg;
      Dummy := WinPostMsg(H, $002A, 0, 0);
    End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------------------ essais (/TEST) }

Var
  NOk, NFail : LongInt;

{ journal : port serie COM1 }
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

Procedure TMode(M : LongInt);
Begin
  ResetState;
  Mode := M;
  Layout;
  ModeKey(kC);
End;

{ touches tapees (comme au clavier) }
Procedure TT(S : String);
Var I, K : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    K := ModeCharKey(Ord(S[I]));
    If K >= 0 Then ModeKey(K);
  End;
End;

Procedure TRes(Name : String; Ok : Boolean);
Begin
  If Ok Then
  Begin
    Inc(NOk);
    Log('OK     ' + Name + ' -> ' + ShownText);
  End
  Else
  Begin
    Inc(NFail);
    Log('ECHEC  ' + Name + ' -> ' + ShownText);
  End;
End;

{ valeur affichee attendue a Tol pres }
Procedure ChkD(Name : String; Want, Tol : Double);
Var G : Double;
Begin
  If Mode = 3 Then G := I64ToDbl(PCur) Else G := CurVal;
  TRes(Name, (Not IsErr) And (Abs(G - Want) <= Tol));
End;

{ texte affiche attendu }
Procedure ChkS(Name, Want : String);
Begin
  TRes(Name + ' [' + Want + ']', (Not IsErr) And (ShownText = Want));
End;

Procedure ChkErr(Name : String);
Begin
  TRes(Name + ' (erreur attendue)', IsErr);
End;

Procedure RunTests;
Var X : Double; S : String;
Begin
  NOk := 0; NFail := 0;
  Log('CALC /TEST : debut');
  { --- Standard (gauche a droite, comme Pasdows 95) }
  TMode(0);
  TT('12+3*2='); ChkD('STD 12+3*2= (gauche a droite)', 30, 1E-12);
  TT('2/0='); ChkErr('STD 2/0=');
  TT(#27'9@'); ChkD('STD racine de 9', 3, 1E-12);
  TT(#27'50+10%='); ChkD('STD 50+10%=', 55, 1E-12);
  TT(#27'4r'); ChkD('STD 1/4', 0.25, 1E-15);
  TT(#27'7+=='); ChkD('STD 7+== (repete)', 21, 1E-12);
  { --- Scientifique (degres) }
  TMode(1); AngU := 0;
  TT('30s'); ChkD('SCI sin 30 deg', 0.5, 1E-15);
  TT(#27'5!'); ChkD('SCI 5!', 120, 0);
  TT(#27'2y10='); ChkD('SCI 2^10', 1024, 0);
  TT(#27'2+3*4='); ChkD('SCI 2+3*4= (priorite)', 14, 1E-12);
  S := EqTxt; TRes('SCI expression "2 + 3 * 4 =" : ' + S, S = '2 + 3 * 4 =');
  TT(#27'(2+3)*4='); ChkD('SCI (2+3)*4=', 20, 1E-12);
  TT(#27'2*(3+4)*5='); ChkD('SCI 2*(3+4)*5=', 70, 1E-12);
  TT(#27'2^3^2='); ChkD('SCI 2^3^2= (a droite)', 512, 0);
  TT(#27'10-2-3='); ChkD('SCI 10-2-3=', 5, 1E-12);
  TT(#27'2+3*4^2-6/3='); ChkD('SCI 2+3*4^2-6/3=', 48, 1E-12);
  TT(#27'2+3=='); ChkD('SCI 2+3== (repete)', 8, 1E-12);
  TT(#27'2*(3+4'); ModeKey(kEq); ChkD('SCI 2*(3+4= (parenthese fermee)', 14, 1E-12);
  TT(#27'100l'); ChkD('SCI log 100', 2, 0);
  TT(#27'1k'); ChkD('SCI e^1', 2.718281828459045, 1E-14);
  TT(#27'1n'); ChkD('SCI ln 1', 0, 1E-15);
  TT(#27'8u3='); ChkD('SCI 8 x^1/y 3', 2, 1E-14);
  TT(#27'8'); ModeKey(kNeg); TT('u3='); ChkD('SCI -8 x^1/y 3', -2, 1E-14);
  TT(#27'1,5x3+1='); ChkD('SCI 1,5 Exp 3 + 1', 1501, 1E-9);
  TT(#27'10m3='); ChkD('SCI 10 Mod 3', 1, 1E-12);
  TT(#27'0,5is'); ChkD('SCI asin 0,5', 30, 1E-12);
  TT(#27'1hs'); ChkD('SCI sinh 1', 1.1752011936438014, 1E-14);
  TT(#27'45t'); ChkD('SCI tan 45 deg', 1, 1E-14);
  TT(#27'90t'); ChkErr('SCI tan 90 deg');
  TT(#27'180s'); ChkD('SCI sin 180 deg (exact)', 0, 0);
  TT(#27'2q'); ChkD('SCI 2^2', 4, 0);
  TT(#27'3#'); ChkD('SCI 3^3', 27, 0);
  TT(#27'2g'); ChkD('SCI 10^2', 100, 0);
  TT(#27'3,75;'); ChkD('SCI Int 3,75', 3, 0);
  TT(#27'3,75:'); ChkD('SCI Frac 3,75', 0.75, 1E-15);
  TT(#27'30,5d'); ChkD('SCI dms 30,5', 30.3, 1E-12);
  TT(#27'30,3id'); ChkD('SCI Inv dms 30,3', 30.5, 1E-12);
  TT(#27'150!'); ChkD('SCI 150!', 5.713383956445855E262, 1E249);
  TT(#27'170!'); ChkErr('SCI 170! (au-dela de 1e300 : limite de l''affichage)');
  TT(#27'171!'); ChkErr('SCI 171!');
  TT(#27'2y0,5='); ChkD('SCI 2^0,5', 1.4142135623730951, 1E-14);
  TT(#27'1/0='); ChkErr('SCI 1/0');
  TT(#27'p'); ChkD('SCI pi', 3.141592653589793, 1E-15);
  AngU := 1;
  TT(#27'ps'); ChkD('SCI sin pi rad', 0, 0);
  TT(#27'po'); ChkD('SCI cos pi rad', -1, 1E-15);
  AngU := 2;
  TT(#27'100s'); ChkD('SCI sin 100 grades', 1, 0);
  AngU := 0;
  TT(#27'1500v'); S := DispText; TRes('SCI F-E 1500 : ' + S, S = '1' + DecSep + '5e+003');
  TT('v');
  TT(#27); TypeText('1,5e+3*2='); ChkD('SCI texte colle "1,5e+3*2="', 3000, 1E-9);
  TT(#27); TypeText('2,5e-2+1='); ChkD('SCI texte colle "2,5e-2+1="', 1.025, 1E-12);
  { --- Financier }
  TMode(2); TBeg := False; Tx1 := 5; Tx2 := 9.975;
  TT('z300n5i200000v0f12y');
  TT('p'); ChkD('FIN PMT 200000 a 5 %, 25 ans, mensuel', -1169.18, 0.005);
  TT('i'); ChkD('FIN I/an recalcule', 5, 1E-7);
  TT('n'); ChkD('FIN N recalcule', 300, 1E-6);
  TT('v'); ChkD('FIN PV recalcule', 200000, 1E-4);
  TT('f'); ChkD('FIN FV recalcule', 0, 0);
  TT('1k'); ChkD('FIN interet periode 1', -833.33, 0.005);
  TT('1l'); ChkD('FIN capital periode 1', -335.85, 0.005);
  TT('1o'); ChkD('FIN solde periode 1', 199664.15, 0.005);
  TT('300o'); ChkD('FIN solde periode 300', 0, 0);
  TT('b'); TT('p'); ChkD('FIN PMT en debut de periode', -1164.33, 0.005);
  TT('b');
  TT(#27'z10n6i1000'); ModeKey(kNeg); TT('v0p1yf'); ChkD('FIN FV 1000 a 6 % sur 10 ans', 1790.85, 0.005);
  TT('i'); ChkD('FIN I/an (sans PMT)', 6, 1E-7);
  TT(#27'100g120='); ChkD('FIN 100 Var% 120', 20, 1E-12);
  TT(#27'60h40='); ChkD('FIN cout 60 Marge 40 %', 100, 1E-12);
  TT(#27'100j25='); ChkD('FIN 100 Major. 25 %', 125, 1E-12);
  TT(#27'100t'); ChkD('FIN 100 +Taxes (5 % + 9,975 %)', 114.975, 1E-9);
  TT(#27'114,975u'); ChkD('FIN 114,975 -Taxes', 100, 1E-9);
  TT(#27'12y12x'); ChkD('FIN Nom>Eff 12 % mensuel', 12.682503013196972, 1E-9);
  TT(#27'12,682503013196972w'); ChkD('FIN Eff>Nom', 12, 1E-9);
  TT(#27'8[0]100t'); ChkD('FIN taxe unique 8 %', 108, 1E-9);
  Tx1 := 5; Tx2 := 9.975;
  TT(#27'1/0='); ChkErr('FIN 1/0');
  { --- Programmeur }
  TMode(3); PWs := 64; PBase := 16;
  TT('ff&f='); ChkS('PRG FF And F', 'F');
  PWs := 16; PBase := 10;
  TT(#27'1'); ModeKey(kNeg); PBase := 16; ChkS('PRG -1 en WORD (hex)', 'FFFF');
  PBase := 10; ChkS('PRG -1 en WORD (dec)', '-1');
  PWs := 64; PBase := 10;
  TT(#27'100000*100000='); ChkS('PRG 100000*100000', '10000000000');
  PWs := 8; PBase := 16;
  TT(#27'81j'); ChkS('PRG RoL 81 (byte)', '3');
  TT(#27'1k'); ChkS('PRG RoR 1 (byte)', '80');
  PBase := 10; ChkS('PRG 80h en byte signe', '-128');
  PWs := 64; PBase := 10;
  TT(#27'1<4='); ChkS('PRG 1 Lsh 4', '16');
  TT(#27'16'); ModeKey(kNeg); TT('>2='); ChkS('PRG -16 Rsh 2', '-4');
  TT(#27'7%3='); ChkS('PRG 7 Mod 3', '1');
  TT(#27'7/0='); ChkErr('PRG 7/0');
  TT(#27'7'); ModeKey(kNeg); TT('/2='); ChkS('PRG -7/2', '-3');
  PBase := 16;
  TT(#27'7fffffffffffffff+1='); PBase := 10; ChkS('PRG 7FFF...F + 1 (qword)', '-9223372036854775808');
  PBase := 16;
  TT(#27'ffffffffffffffff'); PBase := 10; ChkS('PRG FFFF...F (qword)', '-1');
  PBase := 10;
  TT(#27'255'); PBase := 8; ChkS('PRG 255 en octal', '377');
  PBase := 2; ChkS('PRG 255 en binaire', '11111111');
  PBase := 16; ChkS('PRG 255 en hex', 'FF');
  PWs := 8; PBase := 16;
  TT(#27'~'); ChkS('PRG Not 0 (byte)', 'FF');
  PWs := 64;
  TT(#27'cna='); ChkS('PRG C Nand A', 'FFFFFFFFFFFFFFF7');
  TT(#27'cOa='); ChkS('PRG C Nor A', 'FFFFFFFFFFFFFFF1');
  TT(#27'c^a='); ChkS('PRG C Xor A', '6');
  TT(#27'c|3='); ChkS('PRG C Or 3', 'F');
  PWs := 16;
  TT(#27'12345'); ChkS('PRG saisie WORD hex limitee', '1234');
  PWs := 8; PBase := 10;
  TT(#27'200'); ChkS('PRG saisie BYTE dec limitee', '20');
  PWs := 64;
  TT(#27); PToggleBit(63); ChkS('PRG bit 63', '-9223372036854775808');
  PBase := 16;
  TT(#27'100000000*100000000='); ChkS('PRG 2^32 * 2^32 (qword, tronque)', '0');
  PWs := 32;
  TT(#27'ffffffff+2='); ChkS('PRG FFFFFFFF + 2 (dword)', '1');
  PWs := 64; PBase := 10;
  TT(#27'123456789'); ModeKey(kBack); ChkS('PRG Retour', '12345678');
  { --- passage d'un mode a l'autre }
  TMode(0); TT('1234,7'); Mode := 0; SetMode(3); PBase := 10; ChkS('MODE Standard -> Programmeur', '1234');
  TT(#27'5'); ModeKey(kNeg); SetMode(0); ChkD('MODE Programmeur -> Standard', -5, 0);
  X := 9007199254740993.0;
  TMode(3); PCur := DblToI64(X); PBase := 10; ChkS('MODE double -> Int64 2^53', '9007199254740992');
  { --- Romain (demande 232) }
  TMode(4); RomBig := True; MemV := 0;
  ChkS('ROM depart', 'nulla');
  TT('III+V='); ChkS('ROM III+V=', 'VIII');
  ChkD('ROM III+V= (valeur)', 8, 0);
  S := RExpr; TRes('ROM expression "III + V =" : ' + S, S = 'III + V =');
  TT(#27'MCMXCIV'); ChkS('ROM saisie MCMXCIV', 'MCMXCIV'); ChkD('ROM MCMXCIV = 1994', 1994, 0);
  TT(#27'mmmcmxcix'); ChkD('ROM MMMCMXCIX = 3999 (minuscules)', 3999, 0);
  TT(#27'IV*IX='); ChkS('ROM IV*IX=', 'XXXVI');
  TT(#27'C/VII='); ChkS('ROM C/VII=', 'XIV');
  TRes('ROM C/VII reste II : ' + RomTxt(RRem), RRem = 2);
  TT(#27'II/V='); ChkS('ROM II/V= (quotient nul)', 'nulla');
  TRes('ROM II/V reste II : ' + RomTxt(RRem), RRem = 2);
  TT(#27'V-V='); ChkS('ROM V-V=', 'nulla');
  TT('+V='); ChkS('ROM nulla+V=', 'V');
  TT(#27'V-X='); ChkErr('ROM V-X= (negatif)');
  S := ErrMsg; TRes('ROM message negatif : ' + S, S = NegMsg);
  TT(#27'X/'); ModeKey(kCE); TT('='); ChkErr('ROM X/nulla');
  TT(#27'X+I=='); ChkS('ROM X+I== (repete)', 'XII');
  TT(#27'IIII'); ChkS('ROM IIII refuse', 'III');
  TRes('ROM message de refus : ' + RInfo, RInfo <> '');
  TT(#27'VX'); ChkS('ROM VX refuse', 'V');
  TT(#27'IL'); ChkS('ROM IL refuse', 'I');
  TT(#27'IIV'); ChkS('ROM IIV refuse', 'II');
  TT(#27'IXI'); ChkS('ROM IXI refuse', 'IX');
  TT(#27'VV'); ChkS('ROM VV refuse', 'V');
  TT(#27'XM'); ChkS('ROM XM refuse', 'X');
  TT(#27'MMMM'); ChkS('ROM MMMM refuse', 'MMM');
  TT(#27'XCIX'); ChkD('ROM XCIX = 99', 99, 0);
  TT(#27'XIV'); ModeKey(kBack); ChkS('ROM Retour', 'XI');
  TT(#27'MMMCMXCIX+I='); ChkS('ROM 3999+I (vinculum)', '(IV)');
  TT(#27'_xii_ccxxxiv'); ChkS('ROM saisie barree', '(XII)CCXXXIV'); ChkD('ROM (XII)CCXXXIV', 12234, 0);
  TT(#27'_iv_m'); ChkS('ROM M apres la barre refuse', '(IV)');
  TT(#27'_mmmcmxcix_cmxcix'); ChkD('ROM 3 999 999', 3999999, 0);
  TT('+I='); ChkErr('ROM 3 999 999 + I (hors limites)');
  TT(#27'MM*MM='); ChkErr('ROM MM*MM = 4 000 000 (hors limites)');
  RomBig := False;
  TT(#27'MMMCMXCIX+I='); ChkErr('ROM 3999+I sans vinculum (hors limites)');
  S := ErrMsg; TRes('ROM message hors limites : ' + S, S = RangeMsg);
  TT(#27'_'); TRes('ROM barre refusee sans vinculum', Not RBar);
  RomBig := True;
  TT(#27); TypeText('iiii'); ChkS('ROM coller iiii', 'IV');
  TRes('ROM correction : ' + RInfo, RInfo = 'IIII corrig'#130' en IV');
  TT(#27); TypeText('1994'); ChkS('ROM coller 1994', 'MCMXCIV');
  TT(#27); TypeText('III + V ='); ChkS('ROM coller "III + V ="', 'VIII');
  TT(#27); TypeText('(V)'); ChkS('ROM coller (V)', '(V)');
  TT(#27); TypeText('MMMM'); ChkS('ROM coller MMMM', '(IV)');
  TT(#27); TypeText('12,5'); ChkS('ROM coller 12,5 refuse', 'nulla');
  TT(#27); TypeText('nulla'); ChkS('ROM coller nulla', 'nulla');
  MemV := 0;
  TT(#27'X'); ModeKey(kMS); TT(#27'V'); ModeKey(kMP); TT(#27); ModeKey(kMR); ChkS('ROM memoire X MS, V M+', 'XV');
  TT('XX'); ModeKey(kMM); TRes('ROM M- negatif refuse', MemV = 15);
  ModeKey(kMC);
  { passage de mode avec le mode Romain }
  TMode(0); TT('1994'); SetMode(4); ChkS('MODE Standard -> Romain', 'MCMXCIV');
  TT('+VI='); SetMode(0); ChkD('MODE Romain -> Standard', 2000, 0);
  TT(#27'12,5'); SetMode(4); ChkS('MODE Standard 12,5 -> Romain', 'nulla');
  TRes('MODE message non representable : ' + RInfo, RInfo <> '');
  SetMode(3); PBase := 10; TT(#27'255'); SetMode(4); ChkS('MODE Programmeur 255 -> Romain', 'CCLV');
  Log('CALC /TEST : ' + NumTxt(NOk) + ' reussis, ' + NumTxt(NFail) + ' echecs');
  Log('CALC /TEST : fin');
End;

Var
  Fl, Sw, Sh, Fw, Fh, X, Y, K : LongInt;
  Rc, Rf : Array[0..3] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  S : String;

BEGIN
  { exceptions du coprocesseur masquees : un depassement donne l'infini
    (verifie par BadNum), jamais une TRAP 0010 (VirtualBox : CR0.NE) }
  CpuCw := $037F;
  asm
    fldcw CpuCw
  end;
  Client := 0; Frame := 0; MenuHw := 0;
  One := 1; MinusOne := 0; MinusOne := MinusOne - One;
  Mode := 0; AngU := 0; PBase := 10; PWs := 64; TPY := 12; TBeg := False; Tx1 := 5; Tx2 := 9.975;
  RomBig := True; MemV := 0;
  TN := 0; TI := 0; TPV := 0; TPMT := 0; TFV := 0; FEOn := False;
  PCur := 0; PMem := 0; PLastVal := 0; PLastOp := 0;
  LangInit;
  Pressed := -1; Hot := -1;
  Acc := 0; Cur := 0; MemV := 0; Op := 0; LastOp := 0; LastVal := 0;
  IsErr := False; Entering := False; HaveLast := False;
  Disp := '0'; ErrMsg := '';
  ResetState;
  TestMode := False;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := True;
  End;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  LoadCfg;
  Layout;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('OS2CALC'), LongInt(@ClientProc), 0, 0);
  { fenetre de taille fixe : titre, menu systeme, reduction, liste des
    fenetres, bordure de dialogue }
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2CALC'), Z2(AppName), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  { taille du cadre : zone client CliW x CliH + bordures, titre et menus }
  Dummy := WinSetWindowPos(Frame, 0, 0, 0, CliW + 40, CliH + 80, SWP_SIZE);
  Dummy := WinQueryWindowRect(Frame, LongInt(@Rf));
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  FrDW := (Rf[2] - Rf[0]) - (Rc[2] - Rc[0]);
  FrDH := (Rf[3] - Rf[1]) - (Rc[3] - Rc[1]);
  Fw := CliW + FrDW;
  Fh := CliH + FrDH;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; If X < 0 Then X := 0;
  Y := (Sh - Fh) Div 2; If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
