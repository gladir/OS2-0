{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: HORLOGE - Horloge de Presentation Manager (cadran a
                aiguilles, affichage numerique, alarme, chronometre et
                minuterie) du dossier Productivite.
}

{ Compilation : OS2PC HORLOGE.PAS   (produit HORLOGE.EXE)

  Horloge d'OS2-Zero, dans l'esprit de l'Horloge d'OS/2 Warp (PMCLOCK) :
  une fenetre standard de Presentation Manager (titre, menu systeme,
  reduction, agrandissement, bordure de taille, liste des fenetres) avec
  une barre de menus a l'OS/2 (Fichier, Affichage, Options, Aide,
  mnemoniques ~) et l'apparence de Warp 3 (gris pale, reliefs blancs et
  gris fonce, boites de dialogue grises). C'est une realisation propre :
  le cadran n'imite pas celui de PMCLOCK point par point.

  Quatre vues (menu Affichage, ou touches A, N, H et M) :

  - Analogique (par defaut) : cadran rond a lunette en relief, 60
    graduations des minutes, 12 graduations des heures (plus epaisses a
    12, 3, 6 et 9), chiffres arabes ou romains (facultatifs), aiguilles
    des heures et des minutes en forme de feuille avec leur ombre,
    trotteuse rouge a contrepoids (facultative), repere rouge de l'heure
    de l'alarme sur le bord du cadran. La date s'affiche sous le cadran
    (jour de la semaine, jour, mois et annee en francais) ou dans une
    petite fenetre a 3 heures, dans le cadran, comme sur une montre. Le
    cadran suit la taille de la fenetre (il reste rond et centre).
  - Numerique : grands chiffres a 7 segments (afficheur a cristaux
    liquides : les segments eteints restent visibles en pale), heures et
    minutes, secondes plus petites (facultatives), AM ou PM en format
    12 heures, la date et l'etat de l'alarme dessous.
  - Chronometre : h:mm:ss.d (dixiemes), boutons Demarrer / Arreter, Tour
    et Remise a zero ; liste des tours (temps cumule et duree du tour).
  - Minuterie : compte a rebours h:mm:ss, barre de progression, boutons
    Demarrer / Pause / Reprendre, Regler... et Remise a zero ; a zero,
    la sonnerie retentit et une boite l'annonce (Arreter ou Recommencer).

  Alarme (Options -> Alarme..., Ctrl+A) : heure (HH:MM, ou 7:30 PM),
  message, tous les jours ou une seule fois, son. A l'heure dite, la
  fenetre passe au premier plan, la sonnerie (DosBeep, deux notes par
  seconde pendant une minute au plus) retentit et une boite donne
  l'heure et le message, avec Arreter ou Rappel dans 5 minutes. Le
  passage de minuit est gere (une alarme a 00:00 sonne bien a minuit).
  Carillon facultatif a chaque heure juste. Format 12 ou 24 heures.

  Fichier -> Regler la date et l'heure... : DosSetDateTime (horloge du
  systeme).

  Dessin : chaque vue est dessinee dans une image en memoire de 8 bits
  par point (palette en vraies couleurs choisie pour rester lisible en 16
  couleurs VGA), recopiee d'un coup par GpiDrawBits : pas de
  scintillement. Le fond du cadran (lunette, graduations, chiffres) est
  prepare une seule fois dans une seconde image (refait seulement quand
  la taille ou un reglage change) ; a chaque seconde on recopie ce fond
  et on dessine les aiguilles (polygones remplis ligne par ligne). Le
  texte dans l'image utilise la police du VGA (VioGetFont).

  Minuterie de PM : 250 ms (100 ms quand le chronometre tourne a
  l'ecran) ; on ne redessine que si l'affichage change (seconde suivante,
  dixieme du chronometre). Le temps ecoule du chronometre et de la
  minuterie se compte en millisecondes a partir de DosGetDateTime (avec
  le passage de minuit). Pendant une boite modale, l'horloge ne se
  redessine pas (CLAUDE.md) ; seule la sonnerie continue.

  Clavier : A analogique, N numerique, H chronometre, M minuterie,
  Espace demarrer / arreter (chronometre, minuterie), T tour, R remise a
  zero, E regler la minuterie, Ctrl+A alarme, Echap arrete la sonnerie,
  F1 aide, F3 quitter. Souris : double clic sur le cadran : analogique
  <-> numerique ; boutons du chronometre et de la minuterie.

  Reglages : C:\HORLOGE.INI (fichier texte Cle=Valeur : vue, options
  d'affichage, alarme, minuterie, position et taille de la fenetre),
  ecrit a chaque changement et a la fermeture.

  /TEST : essais des calculs sans fenetre (resultats sur le port serie
  COM1) : angles des aiguilles, formats 12/24 heures, conversions
  secondes <-> h:mm:ss, lecture des heures tapees, declenchement de
  l'alarme (et passage de minuit), temps ecoule, jours de la semaine. }

Program Horloge;

{$R-,S-,I-}

Const
  WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITDLG = $003B;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_CHAR = $007A; WM_USER = $1000; WM_RING = $1001;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  FS_DLGBORDER = $80;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_WARNING = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_ESC = $0F; VK_SPACE = $10; VK_F1 = $20; VK_F3 = $22;
  CLR_PALEGRAY = 15;
  { controles et dialogues }
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_MNEMONIC = $2000; DT_WORDBREAK = $4000;
  ES_MARGIN = 8; ES_AUTOSCROLL = 4;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  DID_OK = 1; DID_CANCEL = 2;
  WCC_FRAME = 1; WCC_BUTTON = 3; WCC_STATIC = 5; WCC_ENTRY = 6;
  { commandes des menus }
  idFile = 100; idSetTime = 101; idQuit = 102;
  idView = 110; idAnalog = 111; idDigital = 112; idChrono = 113; idCount = 114;
  idSecHand = 120; idDate = 121; idDateIn = 122; idNums = 123; idRoman = 124; idSecs = 125;
  idOpt = 130; idAlarm = 131; idAlmOn = 132; idH12 = 133; idH24 = 134; idSound = 135;
  idChime = 136; idCountSet = 137;
  idHelpM = 140; idHelp = 141; idKeys = 142; idAbout = 143;
  { controles des boites }
  ID_AON = 200; ID_AHM = 201; ID_AMSG = 202; ID_ADAY = 203; ID_ASND = 204;
  ID_TDUR = 210; ID_TMSG = 211;
  ID_SDATE = 220; ID_STIME = 221;
  ID_SNOOZE = 230; ID_AGAIN = 231;
  DK_ALARM = 1; DK_COUNT = 2; DK_SETTIME = 3; DK_RING = 4;
  MaxDI = 24;
  { boutons dessines (chronometre, minuterie) }
  B_START = 1; B_LAP = 2; B_RESET = 3; B_SET = 4;
  { image en memoire }
  MaxBW = 1024; MaxBH = 768;
  { couleurs de la palette de l'image }
  C_BG = 0; C_WHITE = 1; C_BLACK = 2; C_DGRAY = 3; C_DBLUE = 4; C_DRED = 5; C_RED = 6;
  C_LCDBG = 7; C_LCDOFF = 8; C_LCDON = 9; C_FACE = 10; C_SHADOW = 11; C_MGRAY = 12;
  PiC = 3.14159265358979;
  IniName = 'C:\HORLOGE.INI';
  Day86 = 86400;
  { segments allumes des chiffres 0 a 9 (bit 0 : a ... bit 6 : g) }
  SegMask : Array[0..9] Of Byte = ($3F, $06, $5B, $4F, $66, $6D, $7D, $07, $7F, $6F);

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
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinCreateDlg(HPar, HOwn, Proc, P, PCr : LongInt) : LongInt; External 'PMWIN';
Function WinProcessDlg(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefDlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinDismissDlg(H, R : LongInt) : LongInt; External 'PMWIN';
Function WinSetDlgItemText(H, Id, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryDlgItemText(H, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSendDlgItemMsg(H, Id, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuHw, Dummy : LongInt;
  FrDW, FrDH : LongInt;
  TestMode : Boolean;
  CpuCw : Word;
  InDlg : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  HelpBuf : Array[0..2047] Of Byte;
  HelpLen : LongInt;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  { image : BW x BH (BW multiple de 4) ; partie utile LW x LH ; place dans
    la zone client : coin bas gauche (OxB, OyB) en coordonnees de PM }
  Fb, Back : Array[0..MaxBW * MaxBH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  BW, BH, LW, LH, CliW, CliH, OxB, OyB : LongInt;
  BackOk : Boolean;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  { polygone en cours }
  PX, PY : Array[0..15] Of Double;
  SlantK, SlantY : Double;
  { cadran : centre, rayon exterieur, rayon de la face, zone de la date }
  DCx, DCy, DR, DRf : Double;
  DateX1, DateY1, DateX2, DateY2 : LongInt;
  { reglages }
  View : LongInt;                  { 0 analogique, 1 numerique, 2 chronometre, 3 minuterie }
  ShowSecHand, ShowDate, DateIn, ShowNums, Roman, H24, ShowSecs, SoundOn, Chime : Boolean;
  AlmOn, AlmDaily, AlmSound : Boolean;
  AlmMin : LongInt;                { heure de l'alarme en minutes depuis minuit }
  AlmMsg : String;
  SnzOn : Boolean;
  SnzAt : LongInt;                 { rappel : secondes depuis minuit }
  { chronometre }
  ChrRun : Boolean;
  ChrMs, NLap : LongInt;
  Laps : Array[0..98] Of LongInt;
  { minuterie }
  CntRun : Boolean;
  CntDur, CntLeft : LongInt;       { millisecondes }
  CntMsg : String;
  { sonnerie et evenements en attente }
  RingLeft, RingAcc, PendKind, RingKind : LongInt;
  PendPosted : Boolean;
  { heure courante }
  NH, NM, NS, NHs, NDay, NMon, NYear : LongInt;
  NowMs, LastMs, LastSec, LastDrawKey, TimerRate : LongInt;
  { boutons dessines }
  BtX, BtY, BtW, BtH, BtId : Array[0..7] Of LongInt;
  BtT : Array[0..7] Of String[20];
  BtDis : Array[0..7] Of Boolean;
  NBt, BtPress, BtHot : LongInt;
  { position de la fenetre lue dans HORLOGE.INI }
  IniX, IniY, IniW, IniH : LongInt;
  { boites de dialogue }
  DtB : Array[0..8191] Of Byte;
  DN, DlgKind, DlgHw : LongInt;
  DCls, DSt, DX, DY, DW, DH, DId, DLim : Array[0..MaxDI - 1] Of LongInt;
  DTxt : Array[0..MaxDI - 1] Of String[80];
  TmpZ : Array[0..299] Of Byte;
  RingTitle, RingLine1, RingLine2 : String;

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

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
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

Function MinD(A, B : Double) : Double;
Begin
  If A < B Then MinD := A Else MinD := B;
End;

Function MaxD(A, B : Double) : Double;
Begin
  If A > B Then MaxD := A Else MaxD := B;
End;

Function IStr(V : LongInt) : String;
Var S : String; Neg : Boolean;
Begin
  If V = 0 Then
  Begin
    IStr := '0';
    Exit;
  End;
  Neg := V < 0;
  If Neg Then V := -V;
  S := '';
  While V > 0 Do
  Begin
    S := Chr(48 + V Mod 10) + S;
    V := V Div 10;
  End;
  If Neg Then S := '-' + S;
  IStr := S;
End;

{ nombre sur deux chiffres }
Function D2(V : LongInt) : String;
Begin
  D2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

{ partie entiere inferieure (bornee) }
Function IFloor(X : Double) : LongInt;
Var T : LongInt;
Begin
  If X > 1.0E8 Then X := 1.0E8;
  If X < -1.0E8 Then X := -1.0E8;
  T := Trunc(X);
  If T > X Then Dec(T);
  IFloor := T;
End;

Function ICeil(X : Double) : LongInt;
Begin
  ICeil := -IFloor(-X);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ entier positif d'un texte (-1 : pas un nombre) }
Function NumOf(S : String) : LongInt;
Var K, V : LongInt;
Begin
  S := Trim(S);
  NumOf := -1;
  If (S = '') Or (Length(S) > 9) Then Exit;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
  End;
  NumOf := V;
End;

{ ------------------------------------------------ calculs de l'heure }

{ angles des aiguilles, en degres, dans le sens des aiguilles d'une
  montre a partir de 12 heures }
Function HourAngle(H, M, S : LongInt) : Double;
Begin
  HourAngle := ((H Mod 12) * 3600 + M * 60 + S) / 120.0;
End;

Function MinAngle(M, S : LongInt) : Double;
Begin
  MinAngle := (M * 60 + S) / 10.0;
End;

Function SecAngle(S : LongInt) : Double;
Begin
  SecAngle := S * 6.0;
End;

{ heure en format 12 heures : 0:15 -> 12:15 AM, 13:05 -> 1:05 PM }
Function Fmt12(H, M : LongInt) : String;
Var A : String; G : LongInt;
Begin
  If H < 12 Then A := ' AM' Else A := ' PM';
  G := H Mod 12;
  If G = 0 Then G := 12;
  Fmt12 := IStr(G) + ':' + D2(M) + A;
End;

Function Fmt24(H, M : LongInt) : String;
Begin
  Fmt24 := D2(H) + ':' + D2(M);
End;

Function FmtHM(H, M : LongInt) : String;
Begin
  If H24 Then FmtHM := Fmt24(H, M) Else FmtHM := Fmt12(H, M);
End;

{ secondes -> h:mm:ss }
Function HmsStr(T : LongInt) : String;
Begin
  If T < 0 Then T := 0;
  HmsStr := IStr(T Div 3600) + ':' + D2((T Div 60) Mod 60) + ':' + D2(T Mod 60);
End;

{ millisecondes -> h:mm:ss.d (dixiemes) }
Function ChronoStr(Ms : LongInt) : String;
Begin
  If Ms < 0 Then Ms := 0;
  ChronoStr := HmsStr(Ms Div 1000) + '.' + Chr(48 + (Ms Div 100) Mod 10);
End;

{ duree tapee -> secondes (-1 : non valide) : "5" (minutes), "2:30"
  (minutes:secondes), "1:02:05" (heures:minutes:secondes) }
Function ParseHms(S : String) : LongInt;
Var P : Array[0..2] Of LongInt; N, K, V : LongInt; T : String;
Begin
  ParseHms := -1;
  S := Trim(S);
  If S = '' Then Exit;
  N := 0; T := '';
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = ':') Or (S[K] = 'h') Or (S[K] = 'H') Then
    Begin
      If N > 2 Then Exit;
      V := NumOf(T);
      If V < 0 Then Exit;
      P[N] := V; Inc(N); T := '';
    End
    Else T := T + S[K];
  Case N Of
    1 : V := P[0] * 60;
    2 :
      Begin
        If P[1] > 59 Then Exit;
        V := P[0] * 60 + P[1];
      End;
  Else
    Begin
      If (P[1] > 59) Or (P[2] > 59) Then Exit;
      V := P[0] * 3600 + P[1] * 60 + P[2];
    End;
  End;
  If V > 99 * 3600 + 59 * 60 + 59 Then Exit;
  ParseHms := V;
End;

{ heure tapee -> minutes depuis minuit (-1 : non valide) : "07:30",
  "7h30", "7:30 PM", "12:15 AM" }
Function ParseHM(S : String) : LongInt;
Var K, H, M, Ap : LongInt; A, B : String; Sep : Boolean;
Begin
  ParseHM := -1;
  S := UpStr(Trim(S));
  Ap := 0;
  If (Length(S) >= 2) And (Copy(S, Length(S) - 1, 2) = 'AM') Then Ap := 1
  Else If (Length(S) >= 2) And (Copy(S, Length(S) - 1, 2) = 'PM') Then Ap := 2;
  If Ap <> 0 Then S := Trim(Copy(S, 1, Length(S) - 2));
  A := ''; B := ''; Sep := False;
  For K := 1 To Length(S) Do
    If (S[K] = ':') Or (S[K] = 'H') Or (S[K] = '.') Then
    Begin
      If Sep Then Exit;
      Sep := True;
    End
    Else If Sep Then B := B + S[K] Else A := A + S[K];
  H := NumOf(A);
  If B = '' Then M := 0 Else M := NumOf(B);
  If (H < 0) Or (M < 0) Or (M > 59) Then Exit;
  If Ap <> 0 Then
  Begin
    If (H < 1) Or (H > 12) Then Exit;
    H := H Mod 12;
    If Ap = 2 Then H := H + 12;
  End
  Else If H > 23 Then Exit;
  ParseHM := H * 60 + M;
End;

{ l'alarme (T secondes depuis minuit) tombe-t-elle entre la seconde
  Prev (exclue) et la seconde Now (incluse) ? Now < Prev : minuit est
  passe entre les deux }
Function AlarmDue(Prev, Now, T : LongInt) : Boolean;
Begin
  T := ((T Mod Day86) + Day86) Mod Day86;
  If Prev = Now Then AlarmDue := False
  Else If Prev < Now Then AlarmDue := (T > Prev) And (T <= Now)
  Else AlarmDue := (T > Prev) Or (T <= Now);
End;

{ temps ecoule en millisecondes entre deux lectures de l'heure du jour }
Function DeltaMs(Prev, Now : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := Now - Prev;
  If D < 0 Then D := D + Day86 * 1000;
  DeltaMs := D;
End;

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);
End;

Function DaysIn(Y, M : LongInt) : LongInt;
Begin
  Case M Of
    2 : If IsLeap(Y) Then DaysIn := 29 Else DaysIn := 28;
    4, 6, 9, 11 : DaysIn := 30;
  Else
    DaysIn := 31;
  End;
End;

{ jour de la semaine : 0 dimanche ... 6 samedi }
Function WeekDay(Y, M, D : LongInt) : LongInt;
Const T : Array[1..12] Of Byte = (0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4);
Begin
  If M < 3 Then Dec(Y);
  WeekDay := (Y + Y Div 4 - Y Div 100 + Y Div 400 + T[M] + D) Mod 7;
End;

Function DayName(W : LongInt) : String;
Begin
  Case W Of
    0 : DayName := 'dimanche';
    1 : DayName := 'lundi';
    2 : DayName := 'mardi';
    3 : DayName := 'mercredi';
    4 : DayName := 'jeudi';
    5 : DayName := 'vendredi';
  Else
    DayName := 'samedi';
  End;
End;

Function MonthName(M : LongInt) : String;
Begin
  Case M Of
    1 : MonthName := 'janvier';
    2 : MonthName := 'f'#130'vrier';
    3 : MonthName := 'mars';
    4 : MonthName := 'avril';
    5 : MonthName := 'mai';
    6 : MonthName := 'juin';
    7 : MonthName := 'juillet';
    8 : MonthName := 'ao'#150't';
    9 : MonthName := 'septembre';
    10 : MonthName := 'octobre';
    11 : MonthName := 'novembre';
  Else
    MonthName := 'd'#130'cembre';
  End;
End;

{ "mardi 15 decembre 2026" (1er pour le premier du mois) }
Function DateLong(Y, M, D : LongInt) : String;
Var S : String;
Begin
  If D = 1 Then S := '1er' Else S := IStr(D);
  DateLong := DayName(WeekDay(Y, M, D)) + ' ' + S + ' ' + MonthName(M) + ' ' + IStr(Y);
End;

Function DateShort(Y, M, D : LongInt) : String;
Begin
  DateShort := D2(D) + '/' + D2(M) + '/' + IStr(Y);
End;

{ date tapee JJ/MM/AAAA -> Y, M, D (Faux : non valide) }
Function ParseDate(S : String; Var Y, M, D : LongInt) : Boolean;
Var P : Array[0..2] Of LongInt; N, K, V : LongInt; T : String;
Begin
  ParseDate := False;
  S := Trim(S);
  N := 0; T := '';
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = '/') Or (S[K] = '-') Or (S[K] = '.') Then
    Begin
      If N > 2 Then Exit;
      V := NumOf(T);
      If V < 0 Then Exit;
      P[N] := V; Inc(N); T := '';
    End
    Else T := T + S[K];
  If N <> 3 Then Exit;
  D := P[0]; M := P[1]; Y := P[2];
  If (Y < 1980) Or (Y > 2079) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > DaysIn(Y, M)) Then Exit;
  ParseDate := True;
End;

{ heure tapee HH:MM[:SS] -> secondes depuis minuit (-1 : non valide) }
Function ParseTime(S : String) : LongInt;
Var P : Array[0..2] Of LongInt; N, K, V : LongInt; T : String;
Begin
  ParseTime := -1;
  S := Trim(S);
  N := 0; T := '';
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = ':') Or (S[K] = 'h') Or (S[K] = 'H') Then
    Begin
      If N > 2 Then Exit;
      V := NumOf(T);
      If V < 0 Then Exit;
      P[N] := V; Inc(N); T := '';
    End
    Else T := T + S[K];
  If N < 2 Then Exit;
  If N = 2 Then P[2] := 0;
  If (P[0] > 23) Or (P[1] > 59) Or (P[2] > 59) Then Exit;
  ParseTime := P[0] * 3600 + P[1] * 60 + P[2];
End;

Procedure ReadNow;
Var T : Array[0..15] Of Byte;
Begin
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  NH := T[0]; NM := T[1]; NS := T[2]; NHs := T[3]; NDay := T[4]; NMon := T[5];
  NYear := T[6] Or (T[7] Shl 8);
  If (NMon < 1) Or (NMon > 12) Then NMon := 1;
  If (NDay < 1) Or (NDay > 31) Then NDay := 1;
  If NYear < 1980 Then NYear := 1980;
  NowMs := ((NH * 60 + NM) * 60 + NS) * 1000 + NHs * 10;
End;

Function NowSec : LongInt;
Begin
  NowSec := (NH * 60 + NM) * 60 + NS;
End;

{ ------------------------------------------- image en memoire (8 bits) }

Procedure SetPal(I, C : LongInt);
Var A : LongInt;
Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, C And 255); WrB(A + 1, (C Shr 8) And 255); WrB(A + 2, (C Shr 16) And 255);
End;

Procedure InitBmi;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, 4);
  WrL(LongInt(@Bmi) + 8, 4);
  WrW(LongInt(@Bmi) + 12, 1);
  WrW(LongInt(@Bmi) + 14, 8);
  { couleurs voisines de celles du VGA : lisibles en 16 couleurs }
  SetPal(C_BG, $CCCCCC); SetPal(C_WHITE, $FFFFFF); SetPal(C_BLACK, $000000);
  SetPal(C_DGRAY, $808080); SetPal(C_DBLUE, $000080); SetPal(C_DRED, $800000);
  SetPal(C_RED, $D81818); SetPal(C_LCDBG, $D4DCC8); SetPal(C_LCDOFF, $C0C8B4);
  SetPal(C_LCDON, $101C14); SetPal(C_FACE, $FFFFFF); SetPal(C_SHADOW, $C4C4C4);
  SetPal(C_MGRAY, $A0A0A0);
End;

{ taille de l'image d'apres la zone client }
Procedure SetSize(W, H : LongInt);
Begin
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  CliW := W; CliH := H;
  LW := MinI(W, MaxBW); LH := MinI(H, MaxBH);
  BW := (LW + 3) And Not 3;
  If BW > MaxBW Then BW := MaxBW;
  BH := LH;
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  OxB := (CliW - LW) Div 2;
  OyB := (CliH - LH) Div 2;
  BackOk := False;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < LW) And (Y >= 0) And (Y < LH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Var X, B : LongInt;
Begin
  If (Y < 0) Or (Y >= LH) Then Exit;
  If X1 < 0 Then X1 := 0;
  If X2 > LW - 1 Then X2 := LW - 1;
  If X2 < X1 Then Exit;
  B := (BH - 1 - Y) * BW;
  For X := X1 To X2 Do Fb[B + X] := C;
End;

{ rectangle plein, bornes incluses (Y vers le bas) }
Procedure Rect(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If Y1 < 0 Then Y1 := 0;
  If Y2 > LH - 1 Then Y2 := LH - 1;
  For Y := Y1 To Y2 Do HLine(X1, X2, Y, C);
End;

Procedure Clear(C : LongInt);
Begin
  FillChar(Fb, BW * BH, C);
End;

{ cadre d'un point : haut et gauche Lt, bas et droite Dk }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1, Lt); Rect(X1, Y1, X1, Y2, Lt);
  HLine(X1 + 1, X2, Y2, Dk); Rect(X2, Y1 + 1, X2, Y2, Dk);
End;

{ champ en creux de PM }
Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
  Bevel(X1, Y1, X2, Y2, C_DGRAY, C_WHITE);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_BLACK, C_BG);
End;

Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy; N := 0;
  While N < 4000 Do
  Begin
    Pix(X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Exit;
    E2 := 2 * E;
    If E2 >= Dy Then
    Begin
      E := E + Dy; X1 := X1 + Sx;
    End;
    If E2 <= Dx Then
    Begin
      E := E + Dx; Y1 := Y1 + Sy;
    End;
    Inc(N);
  End;
End;

{ polygone PX/PY (N sommets) rempli ligne par ligne ; les points dont le
  centre est dans le polygone sont allumes ; SlantK penche le dessin
  (chiffres a 7 segments) }
Procedure FillPoly(N, C : LongInt);
Var I, J, K, Y, Y1, Y2, NX : LongInt; MinY, MaxY, Yc, T : Double; XS : Array[0..15] Of Double;
Begin
  If N < 3 Then Exit;
  If SlantK <> 0 Then
    For I := 0 To N - 1 Do PX[I] := PX[I] + (SlantY - PY[I]) * SlantK;
  MinY := PY[0]; MaxY := PY[0];
  For I := 1 To N - 1 Do
  Begin
    If PY[I] < MinY Then MinY := PY[I];
    If PY[I] > MaxY Then MaxY := PY[I];
  End;
  Y1 := ICeil(MinY - 0.5); Y2 := ICeil(MaxY - 0.5) - 1;
  If Y1 < 0 Then Y1 := 0;
  If Y2 > LH - 1 Then Y2 := LH - 1;
  For Y := Y1 To Y2 Do
  Begin
    Yc := Y + 0.5; NX := 0;
    For I := 0 To N - 1 Do
    Begin
      J := I + 1;
      If J = N Then J := 0;
      If ((PY[I] <= Yc) And (PY[J] > Yc)) Or ((PY[J] <= Yc) And (PY[I] > Yc)) Then
      Begin
        XS[NX] := PX[I] + (Yc - PY[I]) * (PX[J] - PX[I]) / (PY[J] - PY[I]);
        Inc(NX);
      End;
    End;
    { tri des intersections }
    For I := 1 To NX - 1 Do
    Begin
      T := XS[I]; K := I - 1;
      While (K >= 0) And (XS[K] > T) Do
      Begin
        XS[K + 1] := XS[K]; Dec(K);
      End;
      XS[K + 1] := T;
    End;
    K := 0;
    While K + 1 < NX Do
    Begin
      HLine(ICeil(XS[K] - 0.5), ICeil(XS[K + 1] - 0.5) - 1, Y, C);
      K := K + 2;
    End;
  End;
End;

Procedure PtSet(I : LongInt; X, Y : Double);
Begin
  PX[I] := X; PY[I] := Y;
End;

{ disque plein }
Procedure Disc(Cx, Cy, R : Double; C : LongInt);
Var Y, Y1, Y2 : LongInt; Dy, Hw : Double;
Begin
  If R <= 0 Then Exit;
  Y1 := ICeil(Cy - R - 0.5); Y2 := ICeil(Cy + R - 0.5) - 1;
  If Y1 < 0 Then Y1 := 0;
  If Y2 > LH - 1 Then Y2 := LH - 1;
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y + 0.5 - Cy;
    If Abs(Dy) < R Then
    Begin
      Hw := Sqrt(R * R - Dy * Dy);
      HLine(ICeil(Cx - Hw - 0.5), ICeil(Cx + Hw - 0.5) - 1, Y, C);
    End;
  End;
End;

{ anneau R1..R2 ombre en relief (lumiere en haut a gauche) ou en creux }
Procedure Ring(Cx, Cy, R1, R2 : Double; Raised : Boolean);
Var X, Y, Y1, Y2, X1, X2, C : LongInt; Dx, Dy, D, V : Double;
Begin
  Y1 := IFloor(Cy - R2); Y2 := ICeil(Cy + R2);
  If Y1 < 0 Then Y1 := 0;
  If Y2 > LH - 1 Then Y2 := LH - 1;
  X1 := IFloor(Cx - R2); X2 := ICeil(Cx + R2);
  If X1 < 0 Then X1 := 0;
  If X2 > LW - 1 Then X2 := LW - 1;
  For Y := Y1 To Y2 Do
  Begin
    Dy := Y + 0.5 - Cy;
    If Abs(Dy) < R2 Then
      For X := X1 To X2 Do
      Begin
        Dx := X + 0.5 - Cx;
        D := Dx * Dx + Dy * Dy;
        If (D < R2 * R2) And (D >= R1 * R1) Then
        Begin
          D := Sqrt(D);
          If D < 0.001 Then D := 0.001;
          V := -(Dx + Dy) / (D * 1.41421356);
          If Not Raised Then V := -V;
          If V > 0.38 Then C := C_WHITE
          Else If V < -0.38 Then C := C_DGRAY
          Else C := C_BG;
          Fb[(BH - 1 - Y) * BW + X] := C;
        End;
      End;
  End;
End;

{ segment epais de (X1,Y1) a (X2,Y2), largeur W }
Procedure ThickLine(X1, Y1, X2, Y2, W : Double; C : LongInt);
Var Dx, Dy, L, Nx, Ny : Double;
Begin
  If W < 1.6 Then
  Begin
    Line(IFloor(X1), IFloor(Y1), IFloor(X2), IFloor(Y2), C);
    Exit;
  End;
  Dx := X2 - X1; Dy := Y2 - Y1;
  L := Sqrt(Dx * Dx + Dy * Dy);
  If L < 0.01 Then Exit;
  Nx := -Dy / L * W / 2; Ny := Dx / L * W / 2;
  PtSet(0, X1 + Nx, Y1 + Ny); PtSet(1, X2 + Nx, Y2 + Ny);
  PtSet(2, X2 - Nx, Y2 - Ny); PtSet(3, X1 - Nx, Y1 - Ny);
  FillPoly(4, C);
End;

{ ------------------------------------------------- texte dans l'image }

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

Function TxtW(S : String; Sc : LongInt) : LongInt;
Begin
  TxtW := Length(S) * 8 * Sc;
End;

Function TxtH(Sc : LongInt) : LongInt;
Begin
  If FontH = 0 Then TxtH := 16 * Sc Else TxtH := FontH * Sc;
End;

{ texte (police 8 x FontH du VGA ; Sc : 1 ou 2) }
Procedure FbText(X, Y : LongInt; S : String; C, Sc : LongInt);
Var I, R, K, B : LongInt;
Begin
  If FontH = 0 Then Exit;
  For I := 1 To Length(S) Do
    For R := 0 To FontH - 1 Do
    Begin
      B := Font[Ord(S[I]) * FontH + R];
      If B <> 0 Then
        For K := 0 To 7 Do
          If (B And ($80 Shr K)) <> 0 Then
          Begin
            If Sc = 1 Then Pix(X + (I - 1) * 8 + K, Y + R, C)
            Else Rect(X + ((I - 1) * 8 + K) * Sc, Y + R * Sc, X + ((I - 1) * 8 + K) * Sc + Sc - 1,
                      Y + R * Sc + Sc - 1, C);
          End;
    End;
End;

{ texte centre sur (Cx, Cy) }
Procedure CText(Cx, Cy : Double; S : String; C, Sc : LongInt);
Begin
  FbText(IFloor(Cx - TxtW(S, Sc) / 2 + 0.5), IFloor(Cy - TxtH(Sc) / 2 + 0.5), S, C, Sc);
End;

{ ------------------------------------------------ chiffres a 7 segments }

{ segment hexagonal horizontal (X0..X1 en Y) ou vertical (Y0..Y1 en X) }
Procedure SegH(X0, X1, Y, T : Double; C : LongInt);
Begin
  PtSet(0, X0, Y); PtSet(1, X0 + T / 2, Y - T / 2); PtSet(2, X1 - T / 2, Y - T / 2);
  PtSet(3, X1, Y); PtSet(4, X1 - T / 2, Y + T / 2); PtSet(5, X0 + T / 2, Y + T / 2);
  FillPoly(6, C);
End;

Procedure SegV(X, Y0, Y1, T : Double; C : LongInt);
Begin
  PtSet(0, X, Y0); PtSet(1, X + T / 2, Y0 + T / 2); PtSet(2, X + T / 2, Y1 - T / 2);
  PtSet(3, X, Y1); PtSet(4, X - T / 2, Y1 - T / 2); PtSet(5, X - T / 2, Y0 + T / 2);
  FillPoly(6, C);
End;

{ un chiffre dans la boite X, Y, W, H (Mask : segments allumes) }
Procedure SegDigit(X, Y, W, H : Double; Mask, COn, COff : LongInt);
Var T, G, Xl, Xr, Yt, Ym, Yb : Double; I, C : LongInt;
Begin
  T := H * 0.12;
  If T < 2 Then T := 2;
  G := T * 0.15 + 0.4;
  Xl := X + T / 2; Xr := X + W - T / 2; Yt := Y + T / 2; Yb := Y + H - T / 2; Ym := (Yt + Yb) / 2;
  For I := 0 To 6 Do
  Begin
    If (Mask And (1 Shl I)) <> 0 Then C := COn Else C := COff;
    If C >= 0 Then
      Case I Of
        0 : SegH(Xl + G, Xr - G, Yt, T, C);
        1 : SegV(Xr, Yt + G, Ym - G, T, C);
        2 : SegV(Xr, Ym + G, Yb - G, T, C);
        3 : SegH(Xl + G, Xr - G, Yb, T, C);
        4 : SegV(Xl, Ym + G, Yb - G, T, C);
        5 : SegV(Xl, Yt + G, Ym - G, T, C);
        6 : SegH(Xl + G, Xr - G, Ym, T, C);
      End;
  End;
End;

{ largeur d'un texte a 7 segments de hauteur H }
Function SegW(S : String; H : Double) : Double;
Var I : LongInt; W : Double;
Begin
  W := 0;
  For I := 1 To Length(S) Do
  Begin
    Case S[I] Of
      ':' : W := W + H * 0.30;
      '.' : W := W + H * 0.26;
    Else
      W := W + H * 0.56;
    End;
    If I < Length(S) Then W := W + H * 0.14;
  End;
  SegW := W;
End;

{ texte a 7 segments ('0'..'9', ' ' (chiffre eteint), ':' et '.') }
Procedure SegText(X, Y, H : Double; S : String; COn, COff : LongInt);
Var I, M : LongInt; T, Q : Double;
Begin
  SlantK := 0.07; SlantY := Y + H;
  T := H * 0.12;
  If T < 2 Then T := 2;
  For I := 1 To Length(S) Do
  Begin
    Case S[I] Of
      ':' :
        Begin
          Q := X + H * 0.15 - T / 2;
          PtSet(0, Q, Y + H * 0.30 - T / 2); PtSet(1, Q + T, Y + H * 0.30 - T / 2);
          PtSet(2, Q + T, Y + H * 0.30 + T / 2); PtSet(3, Q, Y + H * 0.30 + T / 2);
          FillPoly(4, COn);
          PtSet(0, Q, Y + H * 0.70 - T / 2); PtSet(1, Q + T, Y + H * 0.70 - T / 2);
          PtSet(2, Q + T, Y + H * 0.70 + T / 2); PtSet(3, Q, Y + H * 0.70 + T / 2);
          FillPoly(4, COn);
          X := X + H * 0.30;
        End;
      '.' :
        Begin
          Q := X + H * 0.13 - T / 2;
          PtSet(0, Q, Y + H - T); PtSet(1, Q + T, Y + H - T);
          PtSet(2, Q + T, Y + H); PtSet(3, Q, Y + H);
          FillPoly(4, COn);
          X := X + H * 0.26;
        End;
    Else
      Begin
        If (S[I] >= '0') And (S[I] <= '9') Then M := SegMask[Ord(S[I]) - 48] Else M := 0;
        SegDigit(X, Y, H * 0.56, H, M, COn, COff);
        X := X + H * 0.56;
      End;
    End;
    X := X + H * 0.14;
  End;
  SlantK := 0;
End;

{ ------------------------------------------------------ cadran analogique }

{ point a la distance T le long de l'aiguille d'angle A (degres) et a la
  distance S en travers }
Procedure HandPt(I : LongInt; A, T, S : Double);
Var Ux, Uy, R : Double;
Begin
  R := A * PiC / 180;
  Ux := Sin(R); Uy := -Cos(R);
  PtSet(I, DCx + T * Ux - S * Uy, DCy + T * Uy + S * Ux);
End;

{ aiguille en forme de feuille : queue Tl, largeur max W a Tw, pointe Tp }
Procedure LeafHand(A, Tl, Tw, Tp, W : Double; Dx, Dy : Double; C : LongInt);
Var I : LongInt;
Begin
  HandPt(0, A, -Tl, -W * 0.6);
  HandPt(1, A, Tw, -W);
  HandPt(2, A, Tp, 0);
  HandPt(3, A, Tw, W);
  HandPt(4, A, -Tl, W * 0.6);
  For I := 0 To 4 Do
  Begin
    PX[I] := PX[I] + Dx; PY[I] := PY[I] + Dy;
  End;
  FillPoly(5, C);
End;

Function RomanOf(N : LongInt) : String;
Begin
  Case N Of
    1 : RomanOf := 'I';
    2 : RomanOf := 'II';
    3 : RomanOf := 'III';
    4 : RomanOf := 'IV';
    5 : RomanOf := 'V';
    6 : RomanOf := 'VI';
    7 : RomanOf := 'VII';
    8 : RomanOf := 'VIII';
    9 : RomanOf := 'IX';
    10 : RomanOf := 'X';
    11 : RomanOf := 'XI';
  Else
    RomanOf := 'XII';
  End;
End;

{ la date va-t-elle dans le cadran (petite fenetre a 3 heures) ? }
Function DateInDial : Boolean;
Begin
  DateInDial := ShowDate And DateIn And (DRf >= 40);
End;

{ fond du cadran : lunette, face, graduations, chiffres (image Back) }
Procedure RenderDialBack;
Var I, Sc, DH0 : LongInt; A, Av, W, R1, R2, Bz : Double; S : String;
Begin
  Clear(C_BG);
  DateX1 := 0; DateY1 := 0; DateX2 := -1; DateY2 := -1;
  DH0 := 0;
  If ShowDate And Not DateIn And (LH >= 120) Then DH0 := TxtH(1) + 14;
  Av := LH - DH0;
  DR := MinD(LW, Av) / 2 - 6;
  DCx := LW / 2; DCy := Av / 2;
  If DR < 12 Then
  Begin
    DRf := 0;
    Move(Fb, Back, BW * BH);
    BackOk := True;
    Exit;
  End;
  { boite de la date sous le cadran }
  If DH0 > 0 Then
  Begin
    S := DateLong(NYear, NMon, NDay);
    If TxtW(S, 1) + 20 > LW Then S := DateShort(NYear, NMon, NDay);
    W := TxtW(S, 1) + 16;
    If W > LW - 8 Then W := LW - 8;
    DateX1 := IFloor(LW / 2 - W / 2); DateX2 := DateX1 + IFloor(W);
    DateY1 := LH - DH0 + 2; DateY2 := LH - 5;
    Rect(DateX1 + 2, DateY1 + 2, DateX2 - 2, DateY2 - 2, C_WHITE);
    Sunken(DateX1, DateY1, DateX2, DateY2);
  End;
  { ombre portee, lunette en relief, bord en creux, face }
  Bz := DR / 13;
  If Bz < 3 Then Bz := 3;
  Disc(DCx + 2, DCy + 2, DR, C_MGRAY);
  Disc(DCx, DCy, DR, C_BLACK);
  Ring(DCx, DCy, DR - Bz, DR - 1, True);
  Ring(DCx, DCy, DR - Bz - 2, DR - Bz, False);
  DRf := DR - Bz - 2;
  Disc(DCx, DCy, DRf, C_FACE);
  { graduations des minutes et des heures }
  For I := 0 To 59 Do
  Begin
    A := I * 6.0;
    If I Mod 5 = 0 Then
    Begin
      W := DRf / 28;
      If I Mod 15 = 0 Then W := W * 1.6;
      If W < 2 Then W := 2;
      R1 := DRf * 0.80; R2 := DRf * 0.95;
      HandPt(0, A, R1, -W / 2); HandPt(1, A, R2, -W / 2); HandPt(2, A, R2, W / 2); HandPt(3, A, R1, W / 2);
      FillPoly(4, C_BLACK);
    End
    Else If DRf >= 30 Then
    Begin
      W := DRf / 90;
      R1 := DRf * 0.89; R2 := DRf * 0.95;
      If W < 1.6 Then
      Begin
        HandPt(0, A, R1, 0); HandPt(1, A, R2, 0);
        Line(IFloor(PX[0]), IFloor(PY[0]), IFloor(PX[1]), IFloor(PY[1]), C_DGRAY);
      End
      Else
      Begin
        HandPt(0, A, R1, -W / 2); HandPt(1, A, R2, -W / 2); HandPt(2, A, R2, W / 2); HandPt(3, A, R1, W / 2);
        FillPoly(4, C_DGRAY);
      End;
    End;
  End;
  { chiffres }
  If ShowNums And (DRf >= 55) And (FontH > 0) Then
  Begin
    If DRf >= 190 Then Sc := 2 Else Sc := 1;
    For I := 1 To 12 Do
      If Not ((I = 3) And DateInDial) Then
      Begin
        If Roman Then S := RomanOf(I) Else S := IStr(I);
        R1 := DRf * 0.80 - TxtH(Sc) * 0.70 - TxtW(S, Sc) * 0.18 * Abs(Sin(I * 30 * PiC / 180));
        HandPt(0, I * 30.0, R1, 0);
        CText(PX[0], PY[0], S, C_BLACK, Sc);
      End;
  End;
  { marque sous 12 heures }
  If (DRf >= 110) And (FontH > 0) Then
  Begin
    S := 'OS2-Zero';
    CText(DCx, DCy - DRf * 0.36, S, C_DGRAY, 1);
  End;
  Move(Fb, Back, BW * BH);
  BackOk := True;
End;

Procedure RenderAnalog;
Var A, W, X1, X2, Y1, Y2, Sh, Tw : Double; S : String; Ix1, Iy1, Ix2, Iy2, Am : LongInt;
Begin
  If Not BackOk Then RenderDialBack;
  Move(Back, Fb, BW * BH);
  If DRf <= 0 Then Exit;
  { date sous le cadran }
  If DateX2 > DateX1 Then
  Begin
    S := DateLong(NYear, NMon, NDay);
    If TxtW(S, 1) + 20 > LW Then S := DateShort(NYear, NMon, NDay);
    CText((DateX1 + DateX2) / 2 + 0.5, (DateY1 + DateY2) / 2 + 0.5, S, C_BLACK, 1);
  End;
  { date dans le cadran, a 3 heures }
  If DateInDial Then
  Begin
    S := Copy(DayName(WeekDay(NYear, NMon, NDay)), 1, 3) + ' ' + IStr(NDay);
    Tw := TxtW(S, 1);
    If DRf * 0.42 < Tw + 10 Then
    Begin
      S := IStr(NDay);
      Tw := TxtW(S, 1);
    End;
    X2 := DCx + DRf * 0.76; X1 := X2 - Tw - 8;
    Y1 := DCy - TxtH(1) / 2 - 3; Y2 := DCy + TxtH(1) / 2 + 3;
    Ix1 := IFloor(X1); Iy1 := IFloor(Y1); Ix2 := IFloor(X2); Iy2 := IFloor(Y2);
    Rect(Ix1 + 2, Iy1 + 2, Ix2 - 2, Iy2 - 2, C_WHITE);
    Sunken(Ix1, Iy1, Ix2, Iy2);
    CText((Ix1 + Ix2) / 2 + 0.5, (Iy1 + Iy2) / 2 + 0.5, S, C_BLACK, 1);
  End;
  { repere de l'alarme sur le bord du cadran }
  If AlmOn Then
  Begin
    Am := AlmMin;
    A := HourAngle(Am Div 60, Am Mod 60, 0);
    W := MaxD(4, DRf / 14);
    HandPt(0, A, DRf * 0.97, -W / 2); HandPt(1, A, DRf * 0.97, W / 2); HandPt(2, A, DRf * 0.97 - W * 1.4, 0);
    FillPoly(3, C_RED);
  End;
  { ombres des aiguilles }
  Sh := MaxD(1, DRf / 60);
  W := MaxD(2.2, DRf * 0.05);
  LeafHand(HourAngle(NH, NM, NS), DRf * 0.12, DRf * 0.30, DRf * 0.55, W, Sh, Sh, C_SHADOW);
  W := MaxD(1.8, DRf * 0.038);
  LeafHand(MinAngle(NM, NS), DRf * 0.14, DRf * 0.50, DRf * 0.82, W, Sh, Sh, C_SHADOW);
  { aiguilles des heures et des minutes }
  W := MaxD(2.2, DRf * 0.05);
  LeafHand(HourAngle(NH, NM, NS), DRf * 0.12, DRf * 0.30, DRf * 0.55, W, 0, 0, C_BLACK);
  W := MaxD(1.8, DRf * 0.038);
  LeafHand(MinAngle(NM, NS), DRf * 0.14, DRf * 0.50, DRf * 0.82, W, 0, 0, C_BLACK);
  { trotteuse a contrepoids }
  If ShowSecHand Then
  Begin
    A := SecAngle(NS);
    W := MaxD(1, DRf / 80);
    HandPt(0, A, -DRf * 0.22, 0); HandPt(1, A, DRf * 0.90, 0);
    X1 := PX[0]; Y1 := PY[0]; X2 := PX[1]; Y2 := PY[1];
    ThickLine(X1, Y1, X2, Y2, W, C_RED);
    HandPt(0, A, -DRf * 0.16, 0);
    Disc(PX[0], PY[0], MaxD(2, DRf * 0.04), C_RED);
  End;
  { axe }
  Disc(DCx, DCy, MaxD(2.5, DRf * 0.055), C_BLACK);
  If ShowSecHand Then Disc(DCx, DCy, MaxD(1.5, DRf * 0.035), C_RED);
  Disc(DCx, DCy, MaxD(0.8, DRf * 0.012), C_DGRAY);
End;

{ ------------------------------------------------ boutons dessines }

Procedure AddBtn(X, Y, W, H, Id : LongInt; T : String; Dis : Boolean);
Begin
  If NBt > 7 Then Exit;
  BtX[NBt] := X; BtY[NBt] := Y; BtW[NBt] := W; BtH[NBt] := H; BtId[NBt] := Id;
  BtT[NBt] := T; BtDis[NBt] := Dis;
  Inc(NBt);
End;

Procedure DrawBtns;
Var I, X1, Y1, X2, Y2, D, C : LongInt; Dn : Boolean; S : String;
Begin
  For I := 0 To NBt - 1 Do
  Begin
    X1 := BtX[I]; Y1 := BtY[I]; X2 := X1 + BtW[I] - 1; Y2 := Y1 + BtH[I] - 1;
    Dn := (BtPress = I) And (BtHot = I);
    Rect(X1, Y1, X2, Y2, C_BG);
    If Dn Then
    Begin
      Bevel(X1, Y1, X2, Y2, C_BLACK, C_WHITE);
      Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_DGRAY, C_BG);
    End
    Else
    Begin
      Bevel(X1, Y1, X2, Y2, C_WHITE, C_BLACK);
      Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, C_BG, C_DGRAY);
    End;
    D := Ord(Dn);
    If BtDis[I] Then C := C_DGRAY Else C := C_BLACK;
    S := BtT[I];
    While (TxtW(S, 1) > BtW[I] - 6) And (Length(S) > 1) Do Delete(S, Length(S), 1);
    CText((X1 + X2) / 2 + 0.5 + D, (Y1 + Y2) / 2 + 0.5 + D, S, C, 1);
  End;
End;

{ trois boutons en ligne a la hauteur Y }
Procedure BtnRow(Y : LongInt; I1 : LongInt; T1 : String; D1 : Boolean; I2 : LongInt; T2 : String; D2b : Boolean;
                 I3 : LongInt; T3 : String; D3 : Boolean);
Var W, G, X : LongInt;
Begin
  G := 8;
  W := MinI(128, (LW - 16 - 2 * G) Div 3);
  If W < 30 Then Exit;
  X := (LW - (3 * W + 2 * G)) Div 2;
  AddBtn(X, Y, W, 26, I1, T1, D1);
  AddBtn(X + W + G, Y, W, 26, I2, T2, D2b);
  AddBtn(X + 2 * (W + G), Y, W, 26, I3, T3, D3);
End;

{ panneau a cristaux liquides (en creux) }
Procedure LcdPanel(X1, Y1, X2, Y2 : LongInt);
Begin
  Rect(X1 + 2, Y1 + 2, X2 - 2, Y2 - 2, C_LCDBG);
  Sunken(X1, Y1, X2, Y2);
End;

{ texte a 7 segments centre dans un panneau, le plus grand possible }
Procedure LcdFit(X1, Y1, X2, Y2 : LongInt; S : String; MaxH : Double);
Var H, W : Double;
Begin
  H := (Y2 - Y1) * 0.72;
  If H > MaxH Then H := MaxH;
  W := SegW(S, 1.0);
  If W * H > (X2 - X1) * 0.90 Then H := (X2 - X1) * 0.90 / W;
  If H < 8 Then Exit;
  SegText((X1 + X2) / 2 - SegW(S, H) / 2 - H * 0.035, (Y1 + Y2) / 2 - H / 2, H, S, C_LCDON, C_LCDOFF);
End;

{ --------------------------------------------------------- vue numerique }

Procedure RenderDigital;
Var Sc, TH, PY2, Ty, H12, G : LongInt; Hs, M, S, Ap : String; Dh, Ws, Wm, X0, Y0, Ph, Pw : Double;
Begin
  Clear(C_BG);
  NBt := 0;
  If (LW < 40) Or (LH < 30) Then Exit;
  If (LW >= 420) And (LH >= 300) Then Sc := 2 Else Sc := 1;
  TH := 0;
  If ShowDate Then TH := TH + TxtH(Sc) + 8;
  If AlmOn Or SnzOn Then TH := TH + TxtH(1) + 6;
  If LH - TH < 50 Then TH := 0;
  PY2 := LH - 9 - TH;
  LcdPanel(8, 8, LW - 9, PY2);
  { heures et minutes, secondes plus petites a droite }
  If H24 Then Hs := D2(NH)
  Else
  Begin
    H12 := NH Mod 12;
    If H12 = 0 Then H12 := 12;
    If H12 < 10 Then Hs := ' ' + IStr(H12) Else Hs := IStr(H12);
  End;
  M := Hs + ':' + D2(NM);
  S := D2(NS);
  If NH < 12 Then Ap := 'AM' Else Ap := 'PM';
  Wm := SegW(M, 1.0);
  If ShowSecs Then Ws := 0.14 + SegW(S, 0.5)
  Else If Not H24 Then Ws := 0.14 + 0.5
  Else Ws := 0;
  Ph := PY2 - 8 - 6; Pw := LW - 17 - 8;
  Dh := Ph * 0.66;
  If (Wm + Ws) * Dh > Pw * 0.90 Then Dh := Pw * 0.90 / (Wm + Ws);
  If Dh >= 8 Then
  Begin
    X0 := LW / 2 - (Wm + Ws) * Dh / 2;
    Y0 := 8 + (PY2 - 8) / 2 - Dh / 2;
    SegText(X0, Y0, Dh, M, C_LCDON, C_LCDOFF);
    If ShowSecs Then SegText(X0 + (Wm + 0.14) * Dh, Y0 + Dh * 0.5, Dh * 0.5, S, C_LCDON, C_LCDOFF);
    If Not H24 Then
    Begin
      If Dh >= 110 Then G := 2 Else G := 1;
      If Dh * 0.5 >= TxtH(G) + 2 Then
        FbText(IFloor(X0 + (Wm + 0.14) * Dh + 2), IFloor(Y0 + 1), Ap, C_LCDON, G)
      Else FbText(IFloor(X0 + (Wm + 0.14) * Dh + 2), IFloor(Y0 + Dh - TxtH(1)), Ap, C_LCDON, 1);
    End;
  End;
  { date et alarme }
  Ty := PY2 + 6;
  If (TH > 0) And ShowDate Then
  Begin
    S := DateLong(NYear, NMon, NDay);
    If TxtW(S, Sc) > LW - 8 Then
    Begin
      Sc := 1;
      If TxtW(S, 1) > LW - 8 Then S := DateShort(NYear, NMon, NDay);
    End;
    CText(LW / 2, Ty + TxtH(Sc) / 2, S, C_BLACK, Sc);
    Ty := Ty + TxtH(Sc) + 8;
  End;
  If (TH > 0) And (AlmOn Or SnzOn) Then
  Begin
    If AlmOn Then S := 'Alarme : ' + FmtHM(AlmMin Div 60, AlmMin Mod 60) Else S := '';
    If SnzOn Then
    Begin
      If S <> '' Then S := S + ' - ';
      S := S + 'rappel '#133' ' + FmtHM(SnzAt Div 3600, (SnzAt Div 60) Mod 60);
    End;
    CText(LW / 2, Ty + TxtH(1) / 2, S, C_DRED, 1);
  End;
End;

{ -------------------------------------------------------- chronometre }

Procedure RenderChrono;
Var PY2, By, Ly, I, K, Rows, Y : LongInt; S : String; T0 : String;
Begin
  Clear(C_BG);
  NBt := 0;
  If (LW < 60) Or (LH < 60) Then Exit;
  PY2 := 8 + MaxI(40, MinI(LH * 2 Div 5, (LH - 60)));
  If PY2 > LH - 44 Then PY2 := LH - 44;
  LcdPanel(8, 8, LW - 9, PY2);
  LcdFit(12, 12, LW - 13, PY2 - 4, ChronoStr(ChrMs), 200);
  If ChrRun Then S := 'Arr'#136'ter' Else If ChrMs > 0 Then S := 'Reprendre' Else S := 'D'#130'marrer';
  By := PY2 + 10;
  If LW >= 380 Then T0 := 'Remise '#133' z'#130'ro' Else T0 := 'RAZ';
  BtnRow(By, B_START, S, False, B_LAP, 'Tour', Not ChrRun, B_RESET, T0, (ChrMs = 0) And (NLap = 0));
  DrawBtns;
  { liste des tours }
  Ly := By + 36;
  If (LH - 8 - Ly >= TxtH(1) + 8) And (FontH > 0) Then
  Begin
    Rect(10, Ly + 2, LW - 11, LH - 11, C_WHITE);
    Sunken(8, Ly, LW - 9, LH - 9);
    Rows := (LH - 9 - Ly - 6) Div TxtH(1);
    If NLap = 0 Then FbText(14, Ly + 4, 'Aucun tour (touche T)', C_DGRAY, 1)
    Else
    Begin
      K := NLap - Rows;
      If K < 0 Then K := 0;
      Y := Ly + 4;
      For I := NLap - 1 DownTo K Do
      Begin
        S := 'Tour ' + IStr(I + 1);
        While Length(S) < 9 Do S := S + ' ';
        S := S + ChronoStr(Laps[I]);
        If I > 0 Then S := S + '   +' + ChronoStr(Laps[I] - Laps[I - 1])
        Else S := S + '   +' + ChronoStr(Laps[I]);
        If TxtW(S, 1) > LW - 24 Then S := Copy(S, 1, (LW - 24) Div 8);
        FbText(14, Y, S, C_BLACK, 1);
        Y := Y + TxtH(1);
      End;
    End;
  End;
End;

{ ---------------------------------------------------------- minuterie }

Procedure RenderCount;
Var PY2, By, Gy, Gx2, Fx : LongInt; S, T0 : String;
Begin
  Clear(C_BG);
  NBt := 0;
  If (LW < 60) Or (LH < 60) Then Exit;
  PY2 := 8 + MaxI(40, MinI(LH * 2 Div 5, (LH - 90)));
  If PY2 > LH - 70 Then PY2 := LH - 70;
  LcdPanel(8, 8, LW - 9, PY2);
  LcdFit(12, 12, LW - 13, PY2 - 4, HmsStr((CntLeft + 999) Div 1000), 200);
  { barre de progression }
  Gy := PY2 + 8; Gx2 := LW - 9;
  Rect(10, Gy + 2, Gx2 - 2, Gy + 13, C_WHITE);
  If CntDur > 0 Then
  Begin
    Fx := 10 + Round((Gx2 - 12) * ((CntDur - CntLeft) / CntDur));
    If Fx > 10 Then Rect(10, Gy + 2, MinI(Fx, Gx2 - 2), Gy + 13, C_DBLUE);
  End;
  Sunken(8, Gy, Gx2, Gy + 15);
  If CntRun Then S := 'Pause' Else If (CntLeft > 0) And (CntLeft < CntDur) Then S := 'Reprendre'
  Else S := 'D'#130'marrer';
  By := Gy + 24;
  If LW >= 380 Then T0 := 'Remise '#133' z'#130'ro' Else T0 := 'RAZ';
  BtnRow(By, B_START, S, CntDur = 0, B_SET, 'R'#130'gler...', False, B_RESET, T0, False);
  DrawBtns;
  If (LH - 8 - (By + 34) >= TxtH(1)) And (FontH > 0) Then
  Begin
    S := 'Dur'#130'e : ' + HmsStr(CntDur Div 1000);
    If CntMsg <> '' Then S := S + ' - ' + CntMsg;
    If TxtW(S, 1) > LW - 16 Then S := Copy(S, 1, (LW - 16) Div 8);
    CText(LW / 2, By + 34 + TxtH(1) / 2, S, C_BLACK, 1);
  End;
End;

Procedure Render;
Begin
  Case View Of
    1 : RenderDigital;
    2 : RenderChrono;
    3 : RenderCount;
  Else
    Begin
      NBt := 0;
      RenderAnalog;
    End;
  End;
End;

{ ------------------------------------------------- fenetre : dessin }

Procedure PFill(Hps, X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2; Rc[3] := Y2;
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  If (Rc[2] <> CliW) Or (Rc[3] <> CliH) Then SetSize(Rc[2], Rc[3]);
  Render;
  P[0] := OxB; P[1] := OyB; P[2] := OxB + LW; P[3] := OyB + LH;
  P[4] := 0; P[5] := 0; P[6] := LW; P[7] := LH;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
  { marges (zone client plus grande que l'image) }
  PFill(Hps, 0, 0, OxB, CliH);
  PFill(Hps, OxB + LW, 0, CliW, CliH);
  PFill(Hps, OxB, 0, OxB + LW, OyB);
  PFill(Hps, OxB, OyB + LH, OxB + LW, CliH);
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawAll;
Begin
  BackOk := False;
  Redraw;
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

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idSetTime, '~R'#130'gler la date et l''heure...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idQuit, '~Quitter' + Chr(9) + 'F3');
  MenuClose(H1, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idView, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, Chk(View = 0), idAnalog, '~Analogique' + Chr(9) + 'A');
  MItem(MIS_TEXT, Chk(View = 1), idDigital, '~Num'#130'rique' + Chr(9) + 'N');
  MItem(MIS_TEXT, Chk(View = 2), idChrono, 'C~hronom'#138'tre' + Chr(9) + 'H');
  MItem(MIS_TEXT, Chk(View = 3), idCount, '~Minuterie' + Chr(9) + 'M');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, Chk(ShowSecHand), idSecHand, 'Afficher la ~trotteuse');
  MItem(MIS_TEXT, Chk(ShowDate), idDate, 'Afficher la ~date');
  MItem(MIS_TEXT, Chk(DateIn), idDateIn, 'Date dans le ~cadran');
  MItem(MIS_TEXT, Chk(ShowNums), idNums, 'Afficher les chi~ffres');
  MItem(MIS_TEXT, Chk(Roman), idRoman, 'Chiffres ~romains');
  MItem(MIS_TEXT, Chk(ShowSecs), idSecs, 'Afficher les ~secondes (num'#130'rique)');
  MenuClose(H1, 11);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idAlarm, '~Alarme...' + Chr(9) + 'Ctrl+A');
  MItem(MIS_TEXT, Chk(AlmOn), idAlmOn, 'Alarme a~ctiv'#130'e');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, Chk(Not H24), idH12, 'Format ~12 heures');
  MItem(MIS_TEXT, Chk(H24), idH24, 'Format ~24 heures');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, Chk(SoundOn), idSound, '~Son');
  MItem(MIS_TEXT, Chk(Chime), idChime, 'Ca~rillon '#133' chaque heure');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idCountSet, '~Dur'#130'e de la minuterie...' + Chr(9) + 'E');
  MenuClose(H1, 10);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idHelp, '~Index de l''aide' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, idKeys, '~Touches');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de l''Horloge...');
  MenuClose(H1, 4);
  MenuClose(H0, 4);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure Mark(Id : LongInt; On : Boolean);
Begin
  If MenuHw = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Begin
  Mark(idAnalog, View = 0); Mark(idDigital, View = 1); Mark(idChrono, View = 2); Mark(idCount, View = 3);
  Mark(idSecHand, ShowSecHand); Mark(idDate, ShowDate); Mark(idDateIn, DateIn); Mark(idNums, ShowNums);
  Mark(idRoman, Roman); Mark(idSecs, ShowSecs);
  Mark(idAlmOn, AlmOn); Mark(idH12, Not H24); Mark(idH24, H24); Mark(idSound, SoundOn); Mark(idChime, Chime);
End;

{ --------------------------------------------- reglages (HORLOGE.INI) }

Function BStr(B : Boolean) : String;
Begin
  If B Then BStr := '1' Else BStr := '0';
End;

Procedure SaveCfg;
Var F : Text; Swp : Array[0..8] Of LongInt;
Begin
  If TestMode Then Exit;
  If Frame <> 0 Then
  Begin
    FillChar(Swp, SizeOf(Swp), 0);
    Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
    If (Swp[2] >= 120) And (Swp[1] >= 100) Then
    Begin
      IniX := Swp[4]; IniY := Swp[3]; IniW := Swp[2]; IniH := Swp[1];
    End;
  End;
  {$I-}
  Assign(F, IniName);
  Rewrite(F);
  {$I+}
  If IOResult <> 0 Then Exit;
  {$I-}
  WriteLn(F, '[Horloge]');
  WriteLn(F, 'Vue=' + IStr(View));
  WriteLn(F, 'Trotteuse=' + BStr(ShowSecHand));
  WriteLn(F, 'Date=' + BStr(ShowDate));
  WriteLn(F, 'DateCadran=' + BStr(DateIn));
  WriteLn(F, 'Chiffres=' + BStr(ShowNums));
  WriteLn(F, 'Romains=' + BStr(Roman));
  WriteLn(F, 'Format24=' + BStr(H24));
  WriteLn(F, 'Secondes=' + BStr(ShowSecs));
  WriteLn(F, 'Son=' + BStr(SoundOn));
  WriteLn(F, 'Carillon=' + BStr(Chime));
  WriteLn(F, 'AlarmeActive=' + BStr(AlmOn));
  WriteLn(F, 'AlarmeHeure=' + Fmt24(AlmMin Div 60, AlmMin Mod 60));
  WriteLn(F, 'AlarmeQuotidienne=' + BStr(AlmDaily));
  WriteLn(F, 'AlarmeSon=' + BStr(AlmSound));
  WriteLn(F, 'AlarmeMessage=' + AlmMsg);
  WriteLn(F, 'MinuterieDuree=' + IStr(CntDur Div 1000));
  WriteLn(F, 'MinuterieMessage=' + CntMsg);
  WriteLn(F, 'FenetreX=' + IStr(IniX));
  WriteLn(F, 'FenetreY=' + IStr(IniY));
  WriteLn(F, 'FenetreL=' + IStr(IniW));
  WriteLn(F, 'FenetreH=' + IStr(IniH));
  Close(F);
  {$I+}
  Dummy := IOResult;
End;

Procedure LoadCfg;
Var F : Text; S, K, V : String; P, N : LongInt;
Begin
  {$I-}
  Assign(F, IniName);
  Reset(F);
  {$I+}
  If IOResult <> 0 Then Exit;
  {$I-}
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    P := Pos('=', S);
    If P > 1 Then
    Begin
      K := UpStr(Trim(Copy(S, 1, P - 1)));
      V := Copy(S, P + 1, 255);
      N := NumOf(V);
      If K = 'VUE' Then
      Begin
        If (N >= 0) And (N <= 3) Then View := N;
      End
      Else If K = 'TROTTEUSE' Then ShowSecHand := N = 1
      Else If K = 'DATE' Then ShowDate := N = 1
      Else If K = 'DATECADRAN' Then DateIn := N = 1
      Else If K = 'CHIFFRES' Then ShowNums := N = 1
      Else If K = 'ROMAINS' Then Roman := N = 1
      Else If K = 'FORMAT24' Then H24 := N = 1
      Else If K = 'SECONDES' Then ShowSecs := N = 1
      Else If K = 'SON' Then SoundOn := N = 1
      Else If K = 'CARILLON' Then Chime := N = 1
      Else If K = 'ALARMEACTIVE' Then AlmOn := N = 1
      Else If K = 'ALARMEHEURE' Then
      Begin
        N := ParseHM(V);
        If N >= 0 Then AlmMin := N;
      End
      Else If K = 'ALARMEQUOTIDIENNE' Then AlmDaily := N = 1
      Else If K = 'ALARMESON' Then AlmSound := N = 1
      Else If K = 'ALARMEMESSAGE' Then AlmMsg := Copy(V, 1, 60)
      Else If K = 'MINUTERIEDUREE' Then
      Begin
        If (N > 0) And (N <= 359999) Then
        Begin
          CntDur := N * 1000; CntLeft := CntDur;
        End;
      End
      Else If K = 'MINUTERIEMESSAGE' Then CntMsg := Copy(V, 1, 60)
      Else If K = 'FENETREX' Then IniX := N
      Else If K = 'FENETREY' Then IniY := N
      Else If K = 'FENETREL' Then IniW := N
      Else If K = 'FENETREH' Then IniH := N;
    End;
  End;
  Close(F);
  {$I+}
  Dummy := IOResult;
End;

{ ---------------------------------------------------- boites de dialogue }

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure DlgNew(T : String; W, H : LongInt);
Begin
  DN := 1;
  DCls[0] := WCC_FRAME; DTxt[0] := T; DW[0] := W; DH[0] := H; DId[0] := 100;
  DSt[0] := WS_VISIBLE Or FS_DLGBORDER; DLim[0] := 0;
End;

Procedure DlgAdd(Cls : LongInt; T : String; St, X, Y, W, H, Id : LongInt);
Begin
  If DN >= MaxDI Then Exit;
  DCls[DN] := Cls; DTxt[DN] := T; DSt[DN] := St Or WS_VISIBLE;
  DX[DN] := X; DY[DN] := Y; DW[DN] := W; DH[DN] := H; DId[DN] := Id; DLim[DN] := 0;
  Inc(DN);
End;

Procedure DText(T : String; X, Y, W, H : LongInt);
Var St : LongInt;
Begin
  St := SS_TEXT Or DT_WORDBREAK;
  If Pos('~', T) > 0 Then St := St Or DT_MNEMONIC;
  DlgAdd(WCC_STATIC, T, St, X, Y, W, H, 99);
End;

Procedure DButton(T : String; X, Y, W, Id : LongInt; Def : Boolean);
Var St : LongInt;
Begin
  St := WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  DlgAdd(WCC_BUTTON, T, St, X, Y, W, 26, Id);
End;

Procedure DEntry(T : String; X, Y, W, Id, Lim : LongInt);
Begin
  DlgAdd(WCC_ENTRY, T, WS_TABSTOP Or ES_MARGIN Or ES_AUTOSCROLL, X, Y, W, 20, Id);
  DLim[DN - 1] := Lim;
End;

Procedure DCheck(T : String; X, Y, W, Id : LongInt);
Begin
  DlgAdd(WCC_BUTTON, T, WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, W, 20, Id);
End;

Procedure DGroup(T : String; X, Y, W, H : LongInt);
Begin
  DlgAdd(WCC_STATIC, T, SS_GROUPBOX, X, Y, W, H, 98);
End;

{ ecriture du modele (unites de 2 points), boite centree sur la fenetre }
Procedure DlgBuild;
Var A, K, Off, FcOff, L, Sx, Sy, Wt, Ht, Fx, Fy, Fw, Fh : LongInt; Swp : Array[0..8] Of LongInt; S : String;
  Procedure It(K, NCh, Cls, St, X, Y, Cx, Cy, Id, Ctl : LongInt);
  Begin
    A := LongInt(@DtB) + 14 + K * 30;
    WrW(A, 0); WrW(A + 2, NCh); WrW(A + 4, 0); WrW(A + 6, Cls); WrW(A + 8, 0); WrW(A + 10, 0);
    WrL(A + 12, St); WrW(A + 16, X); WrW(A + 18, Y); WrW(A + 20, Cx); WrW(A + 22, Cy); WrW(A + 24, Id);
    WrW(A + 26, $FFFF); WrW(A + 28, Ctl);
  End;
Begin
  FillChar(DtB, SizeOf(DtB), 0);
  Off := 14 + DN * 30;
  FcOff := Off;
  WrW(LongInt(@DtB) + Off, 10); WrL(LongInt(@DtB) + Off + 2, FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER);
  Off := Off + 10;
  Sx := WinQuerySysValue(HWND_DESKTOP, 20); Sy := WinQuerySysValue(HWND_DESKTOP, 21);
  Wt := DW[0] + 6; Ht := DH[0] + 26;
  For K := 0 To 8 Do Swp[K] := 0;
  Dummy := WinQueryWindowPos(Frame, LongInt(@Swp));
  Fx := Swp[4]; Fy := Swp[3]; Fw := Swp[2]; Fh := Swp[1];
  If Fw <= 0 Then
  Begin
    Fx := 0; Fy := 0; Fw := Sx; Fh := Sy;
  End;
  Fx := Fx + (Fw - Wt) Div 2;
  Fy := Fy + (Fh - Ht) Div 2;
  If Fx + Wt > Sx Then Fx := Sx - Wt;
  If Fy + Ht > Sy Then Fy := Sy - Ht;
  If Fx < 0 Then Fx := 0;
  If Fy < 0 Then Fy := 0;
  It(0, DN - 1, WCC_FRAME, DSt[0], Fx Div 2, Fy Div 2, Wt Div 2, Ht Div 2, DId[0], FcOff);
  For K := 1 To DN - 1 Do
  Begin
    L := $FFFF;
    If DCls[K] = WCC_ENTRY Then
    Begin
      L := Off;
      WrW(LongInt(@DtB) + Off, 8); WrW(LongInt(@DtB) + Off + 2, MaxI(DLim[K], 1));
      Off := Off + 8;
    End;
    It(K, 0, DCls[K], DSt[K], (3 + DX[K]) Div 2, (3 + DH[0] - DY[K] - DH[K]) Div 2, DW[K] Div 2, DH[K] Div 2,
       DId[K], L);
  End;
  For K := 0 To DN - 1 Do
  Begin
    S := DTxt[K];
    A := LongInt(@DtB) + 14 + K * 30;
    WrW(A + 8, Length(S)); WrW(A + 10, Off);
    PutZ(LongInt(@DtB) + Off, S);
    Off := Off + Length(S) + 1;
  End;
  WrW(LongInt(@DtB), Off); WrW(LongInt(@DtB) + 2, 0); WrW(LongInt(@DtB) + 4, 850); WrW(LongInt(@DtB) + 6, 14);
  L := $FFFF;
  For K := DN - 1 DownTo 1 Do
    If (DCls[K] = WCC_BUTTON) And ((DSt[K] And BS_DEFAULT) <> 0) Then L := K;
  WrW(LongInt(@DtB) + 8, 1); WrW(LongInt(@DtB) + 10, L); WrW(LongInt(@DtB) + 12, 0);
End;

Procedure SetTxt(Id : LongInt; S : String);
Begin
  PutZ(LongInt(@TmpZ), S);
  Dummy := WinSetDlgItemText(DlgHw, Id, LongInt(@TmpZ));
End;

Function GetTxt(Id : LongInt) : String;
Begin
  TmpZ[0] := 0;
  Dummy := WinQueryDlgItemText(DlgHw, Id, 255, LongInt(@TmpZ));
  GetTxt := GetZ(LongInt(@TmpZ));
End;

Function Checked(Id : LongInt) : Boolean;
Begin
  Checked := WinSendDlgItemMsg(DlgHw, Id, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(Id : LongInt; On : Boolean);
Begin
  Dummy := WinSendDlgItemMsg(DlgHw, Id, BM_SETCHECK, Ord(On), 0);
End;

Function DMsg(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  DMsg := WinMessageBox(HWND_DESKTOP, DlgHw, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Procedure FocusItem(Id : LongInt);
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgHw, Id));
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, V, Y, M, D, T : LongInt; S : String; Dt : Array[0..15] Of Byte;
Begin
  DlgProc := 0;
  DlgHw := H;
  Case Msg Of
    WM_INITDLG :
      Begin
        Case DlgKind Of
          DK_ALARM :
            Begin
              SetCheck(ID_AON, AlmOn);
              SetTxt(ID_AHM, FmtHM(AlmMin Div 60, AlmMin Mod 60));
              SetTxt(ID_AMSG, AlmMsg);
              SetCheck(ID_ADAY, AlmDaily);
              SetCheck(ID_ASND, AlmSound);
              FocusItem(ID_AHM);
              DlgProc := 1;
            End;
          DK_COUNT :
            Begin
              SetTxt(ID_TDUR, HmsStr(CntDur Div 1000));
              SetTxt(ID_TMSG, CntMsg);
              FocusItem(ID_TDUR);
              DlgProc := 1;
            End;
          DK_SETTIME :
            Begin
              ReadNow;
              SetTxt(ID_SDATE, DateShort(NYear, NMon, NDay));
              SetTxt(ID_STIME, D2(NH) + ':' + D2(NM) + ':' + D2(NS));
              FocusItem(ID_STIME);
              DlgProc := 1;
            End;
        End;
        Exit;
      End;
    WM_COMMAND :
      Begin
        Id := Lo16(Mp1);
        If Id = DID_OK Then
          Case DlgKind Of
            DK_ALARM :
              Begin
                V := ParseHM(GetTxt(ID_AHM));
                If V < 0 Then
                Begin
                  Dummy := DMsg('Heure non valide. Exemples : 07:30, 7h30, 7:30 PM.', 'Alarme', MB_OK Or MB_WARNING);
                  FocusItem(ID_AHM);
                  Exit;
                End;
                AlmMin := V;
                AlmOn := Checked(ID_AON);
                AlmMsg := Copy(GetTxt(ID_AMSG), 1, 60);
                AlmDaily := Checked(ID_ADAY);
                AlmSound := Checked(ID_ASND);
              End;
            DK_COUNT :
              Begin
                V := ParseHms(GetTxt(ID_TDUR));
                If V <= 0 Then
                Begin
                  Dummy := DMsg('Dur'#130'e non valide. Exemples : 5 (minutes), 2:30 (minutes:secondes), '
                                + '1:15:00 (heures:minutes:secondes).', 'Minuterie', MB_OK Or MB_WARNING);
                  FocusItem(ID_TDUR);
                  Exit;
                End;
                CntDur := V * 1000; CntLeft := CntDur; CntRun := False;
                CntMsg := Copy(GetTxt(ID_TMSG), 1, 60);
              End;
            DK_SETTIME :
              Begin
                If Not ParseDate(GetTxt(ID_SDATE), Y, M, D) Then
                Begin
                  Dummy := DMsg('Date non valide (JJ/MM/AAAA, de 1980 '#133' 2079).', 'Date et heure',
                                MB_OK Or MB_WARNING);
                  FocusItem(ID_SDATE);
                  Exit;
                End;
                T := ParseTime(GetTxt(ID_STIME));
                If T < 0 Then
                Begin
                  Dummy := DMsg('Heure non valide (HH:MM:SS, de 00:00:00 '#133' 23:59:59).', 'Date et heure',
                                MB_OK Or MB_WARNING);
                  FocusItem(ID_STIME);
                  Exit;
                End;
                FillChar(Dt, SizeOf(Dt), 0);
                Dt[0] := T Div 3600; Dt[1] := (T Div 60) Mod 60; Dt[2] := T Mod 60; Dt[3] := 0;
                Dt[4] := D; Dt[5] := M; Dt[6] := Y And 255; Dt[7] := Y Shr 8;
                Dt[8] := $D4; Dt[9] := $FE;               { -300 : heure de l'Est }
                Dt[10] := WeekDay(Y, M, D);
                If DosSetDateTime(LongInt(@Dt)) <> 0 Then
                Begin
                  Dummy := DMsg('Le syst'#138'me a refus'#130' cette date ou cette heure.', 'Date et heure',
                                MB_OK Or MB_WARNING);
                  Exit;
                End;
              End;
          End
        Else If (Id = ID_SNOOZE) Or (Id = ID_AGAIN) Then
        Begin
          Dummy := WinDismissDlg(H, Id);
          Exit;
        End;
      End;
  End;
  DlgProc := WinDefDlgProc(H, Msg, Mp1, Mp2);
End;

{ executer la boite construite ; rend le bouton qui l'a fermee }
Function DlgRun : LongInt;
Var H, R : LongInt;
Begin
  DlgBuild;
  Inc(InDlg);
  H := WinCreateDlg(HWND_DESKTOP, Frame, LongInt(@DlgProc), LongInt(@DtB), 0);
  If H = 0 Then
  Begin
    Dec(InDlg);
    DlgRun := DID_CANCEL;
    Exit;
  End;
  DlgHw := H;
  R := WinProcessDlg(H);
  Dummy := WinDestroyWindow(H);
  DlgHw := 0;
  Dec(InDlg);
  If Client <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
  DlgRun := R;
End;

Procedure AlarmDlg;
Begin
  DlgKind := DK_ALARM;
  DlgNew('Alarme', 340, 222);
  DCheck('~Alarme activ'#130'e', 14, 12, 300, ID_AON);
  DText('~Heure :', 14, 46, 100, 20);
  DEntry('', 120, 44, 96, ID_AHM, 10);
  DText('(07:30, 7h30, 7:30 PM)', 224, 46, 110, 32);
  DText('~Message :', 14, 78, 100, 20);
  DEntry('', 120, 76, 204, ID_AMSG, 60);
  DCheck('Tous les ~jours (sinon une fois)', 14, 112, 310, ID_ADAY);
  DCheck('~Son (sonnerie pendant une minute)', 14, 138, 310, ID_ASND);
  DButton('OK', 14, 180, 90, DID_OK, True);
  DButton('Annuler', 112, 180, 90, DID_CANCEL, False);
  If DlgRun = DID_OK Then
  Begin
    SnzOn := False;
    SetMarks;
    SaveCfg;
    Redraw;
  End;
End;

Procedure CountDlg;
Var Sv : Boolean;
Begin
  Sv := CntRun;
  DlgKind := DK_COUNT;
  DlgNew('Minuterie', 340, 184);
  DText('~Dur'#130'e :', 14, 14, 100, 20);
  DEntry('', 120, 12, 110, ID_TDUR, 12);
  DText('Exemples : 5 = minutes, 2:30 = min:s, 1:15:00 = h:min:s', 14, 42, 316, 36);
  DText('~Message :', 14, 92, 100, 20);
  DEntry('', 120, 90, 204, ID_TMSG, 60);
  DButton('OK', 14, 142, 90, DID_OK, True);
  DButton('Annuler', 112, 142, 90, DID_CANCEL, False);
  If DlgRun = DID_OK Then
  Begin
    SaveCfg;
    Redraw;
  End
  Else CntRun := Sv;
End;

Procedure SetTimeDlg;
Begin
  DlgKind := DK_SETTIME;
  DlgNew('Date et heure du syst'#138'me', 320, 150);
  DText('~Date (JJ/MM/AAAA) :', 14, 14, 170, 20);
  DEntry('', 190, 12, 110, ID_SDATE, 10);
  DText('~Heure (HH:MM:SS) :', 14, 48, 170, 20);
  DEntry('', 190, 46, 110, ID_STIME, 8);
  DButton('OK', 14, 108, 90, DID_OK, True);
  DButton('Annuler', 112, 108, 90, DID_CANCEL, False);
  If DlgRun = DID_OK Then
  Begin
    ReadNow;
    LastMs := NowMs; LastSec := NowSec;
    RedrawAll;
  End;
End;

{ ------------------------------------------------------------ sonnerie }

Procedure RingBeep;
Begin
  If RingKind = 3 Then
  Begin
    Dummy := DosBeep(1568, 90); Dummy := DosBeep(1568, 90);
  End
  Else
  Begin
    Dummy := DosBeep(1319, 110); Dummy := DosBeep(1760, 110);
  End;
End;

Procedure Fire(K : LongInt);
Begin
  If PendKind <> 0 Then Exit;
  PendKind := K; RingKind := K;
  RingLeft := 0;
  If SoundOn And ((K = 3) Or AlmSound) Then
  Begin
    If K = 3 Then RingLeft := 30000 Else RingLeft := 60000;
    RingAcc := 1000;
  End;
  If K = 3 Then
  Begin
    RingTitle := 'Minuterie';
    RingLine1 := 'La minuterie est termin'#130'e (' + HmsStr(CntDur Div 1000) + ').';
    RingLine2 := CntMsg;
  End
  Else
  Begin
    RingTitle := 'Alarme';
    RingLine1 := 'Il est ' + FmtHM(NH, NM) + '.';
    If K = 2 Then RingLine1 := RingLine1 + ' (rappel)';
    RingLine2 := AlmMsg;
  End;
  If Frame <> 0 Then
    Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  PendPosted := False;
End;

Procedure ShowRing;
Var K, R : LongInt;
Begin
  K := PendKind;
  If K = 0 Then Exit;
  DlgKind := DK_RING;
  DlgNew(RingTitle, 330, 134);
  DText(RingLine1, 14, 12, 302, 20);
  If RingLine2 <> '' Then DText(RingLine2, 14, 38, 302, 40);
  DButton('~Arr'#136'ter', 14, 92, 96, DID_OK, True);
  If K = 3 Then DButton('~Recommencer', 118, 92, 120, ID_AGAIN, False)
  Else DButton('Rappel dans ~5 min', 118, 92, 160, ID_SNOOZE, False);
  R := DlgRun;
  PendKind := 0; PendPosted := False; RingLeft := 0;
  ReadNow;
  If (R = ID_SNOOZE) And (K <> 3) Then
  Begin
    SnzOn := True;
    SnzAt := (NowSec + 300) Mod Day86;
  End;
  If (R = ID_AGAIN) And (K = 3) Then
  Begin
    CntLeft := CntDur; CntRun := True;
  End;
  Redraw;
End;

{ --------------------------------------------------------- minuterie PM }

Procedure SetRate;
Var R : LongInt;
Begin
  If ((View = 2) And ChrRun) Then R := 100 Else R := 250;
  If (R <> TimerRate) And (Client <> 0) Then
  Begin
    TimerRate := R;
    Dummy := WinStartTimer(Hab, Client, 1, R);
  End;
End;

Procedure Tick;
Var D, Sec, Gap, Key : LongInt;
Begin
  ReadNow;
  D := DeltaMs(LastMs, NowMs);
  LastMs := NowMs;
  If D > 600000 Then D := 0;               { horloge du systeme reglee }
  If ChrRun Then
  Begin
    ChrMs := ChrMs + D;
    If ChrMs > 359999900 Then ChrMs := 359999900;
  End;
  If CntRun Then
  Begin
    CntLeft := CntLeft - D;
    If CntLeft <= 0 Then
    Begin
      CntLeft := 0; CntRun := False;
      Fire(3);
    End;
  End;
  Sec := NowSec;
  If Sec <> LastSec Then
  Begin
    Gap := (Sec - LastSec + Day86) Mod Day86;
    If Gap <= 3600 Then
    Begin
      If AlmOn And AlarmDue(LastSec, Sec, AlmMin * 60) Then
      Begin
        If Not AlmDaily Then
        Begin
          AlmOn := False;
          SetMarks;
          SaveCfg;
        End;
        Fire(1);
      End;
      If SnzOn And AlarmDue(LastSec, Sec, SnzAt) Then
      Begin
        SnzOn := False;
        Fire(2);
      End;
      If Chime And SoundOn And (RingLeft = 0) And AlarmDue(LastSec, Sec, Sec - Sec Mod 3600) Then
      Begin
        Dummy := DosBeep(988, 120); Dummy := DosBeep(784, 200);
      End;
    End;
    LastSec := Sec;
  End;
  { sonnerie : deux notes par seconde }
  If RingLeft > 0 Then
  Begin
    RingLeft := RingLeft - D;
    RingAcc := RingAcc + D;
    If RingAcc >= 1000 Then
    Begin
      RingAcc := 0;
      RingBeep;
    End;
  End;
  If (PendKind <> 0) And (InDlg = 0) And Not PendPosted Then
  Begin
    PendPosted := True;
    Dummy := WinPostMsg(Client, WM_RING, 0, 0);
  End;
  { redessin seulement si l'affichage change }
  Case View Of
    2 : Key := ChrMs Div 100 + NLap * 7919;
    3 : Key := (CntLeft + 999) Div 1000 + Ord(CntRun) * 1000003;
  Else
    Key := Sec;
  End;
  If (Key <> LastDrawKey) And (InDlg = 0) Then
  Begin
    LastDrawKey := Key;
    { changement de date : la boite de la date est dans le fond }
    If (View = 0) And (Sec = 0) Then BackOk := False;
    Redraw;
  End;
  SetRate;
End;

{ ------------------------------------------------- commandes }

Procedure SetView(V : LongInt);
Begin
  View := V;
  BtPress := -1; BtHot := -1;
  BackOk := False;
  SetMarks;
  SaveCfg;
  SetRate;
  Redraw;
End;

Procedure ChronoCmd(B : LongInt);
Begin
  Case B Of
    B_START : ChrRun := Not ChrRun;
    B_LAP :
      If ChrRun And (NLap < 99) Then
      Begin
        Laps[NLap] := ChrMs; Inc(NLap);
      End;
    B_RESET :
      Begin
        ChrRun := False; ChrMs := 0; NLap := 0;
      End;
  End;
  SetRate;
  Redraw;
End;

Procedure CountCmd(B : LongInt);
Begin
  Case B Of
    B_START :
      If CntDur > 0 Then
      Begin
        If CntRun Then CntRun := False
        Else
        Begin
          If CntLeft <= 0 Then CntLeft := CntDur;
          CntRun := True;
        End;
      End;
    B_SET : CountDlg;
    B_RESET :
      Begin
        CntRun := False; CntLeft := CntDur;
      End;
  End;
  Redraw;
End;

Procedure BtnCmd(Id : LongInt);
Begin
  If View = 2 Then ChronoCmd(Id)
  Else If View = 3 Then CountCmd(Id);
End;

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

Procedure HelpBox(Cap : String);
Begin
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@HelpBuf), Z2(Cap), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(InDlg);
End;

Procedure ShowHelp;
Begin
  HelpLen := 0; HelpBuf[0] := 0;
  HAdd('L''Horloge affiche l''heure du syst'#138'me sur un cadran '#133' aiguilles (vue par d'#130'faut) ou en '
       + 'grands chiffres. La fen'#136'tre se redimensionne : le cadran suit sa taille.');
  HAdd(Chr(10) + Chr(10));
  HAdd('Affichage : Analogique, Num'#130'rique, Chronom'#138'tre ou Minuterie ; trotteuse, date (sous le '
       + 'cadran ou dans le cadran, '#133' 3 heures), chiffres arabes ou romains, secondes.');
  HAdd(Chr(10) + Chr(10));
  HAdd('Options -> Alarme : heure, message, tous les jours ou une seule fois, son. A l''heure dite, la '
       + 'sonnerie retentit et une bo'#140'te propose Arr'#136'ter ou Rappel dans 5 minutes. Le rep'#138're '
       + 'rouge du cadran montre l''heure de l''alarme.');
  HAdd(Chr(10) + Chr(10));
  HAdd('Chronom'#138'tre : D'#130'marrer, Arr'#136'ter, Tour, Remise '#133' z'#130'ro (dixi'#138'mes de seconde). '
       + 'Minuterie : compte '#133' rebours, R'#130'gler la dur'#130'e, sonnerie '#133' z'#130'ro.');
  HAdd(Chr(10) + Chr(10));
  HAdd('Fichier -> R'#130'gler la date et l''heure : horloge du syst'#138'me. Les r'#130'glages sont gard'#130's '
       + 'dans C:\HORLOGE.INI.');
  HelpBox('Aide de l''Horloge');
End;

Procedure ShowKeys;
Begin
  HelpLen := 0; HelpBuf[0] := 0;
  HAdd('A    cadran analogique' + Chr(10));
  HAdd('N    affichage num'#130'rique' + Chr(10));
  HAdd('H    chronom'#138'tre' + Chr(10));
  HAdd('M    minuterie' + Chr(10));
  HAdd('Espace   d'#130'marrer ou arr'#136'ter (chronom'#138'tre, minuterie)' + Chr(10));
  HAdd('T    tour (chronom'#138'tre)' + Chr(10));
  HAdd('R    remise '#133' z'#130'ro' + Chr(10));
  HAdd('E    dur'#130'e de la minuterie' + Chr(10));
  HAdd('Ctrl+A   alarme' + Chr(10));
  HAdd('Echap    arr'#136'ter la sonnerie' + Chr(10));
  HAdd('F1   aide         F3   quitter' + Chr(10) + Chr(10));
  HAdd('Souris : double clic sur le cadran pour passer de l''analogique au num'#130'rique.');
  HelpBox('Touches de l''Horloge');
End;

Procedure About;
Begin
  Dummy := Ask('Horloge' + Chr(10) + 'OS2-Zero (Presentation Manager)' + Chr(10) +
               'Cadran '#133' aiguilles, affichage num'#130'rique, alarme, chronom'#138'tre et minuterie' +
               Chr(10) + 'Copyright Gladir.com 2026', 'A propos de l''Horloge', MB_OK Or MB_INFORMATION);
End;

Procedure Toggle(Var B : Boolean);
Begin
  B := Not B;
  BackOk := False;
  SetMarks;
  SaveCfg;
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    idSetTime : SetTimeDlg;
    idQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idAnalog : SetView(0);
    idDigital : SetView(1);
    idChrono : SetView(2);
    idCount : SetView(3);
    idSecHand : Toggle(ShowSecHand);
    idDate : Toggle(ShowDate);
    idDateIn : Toggle(DateIn);
    idNums : Toggle(ShowNums);
    idRoman : Toggle(Roman);
    idSecs : Toggle(ShowSecs);
    idAlarm : AlarmDlg;
    idAlmOn :
      Begin
        SnzOn := False;
        Toggle(AlmOn);
      End;
    idH12 :
      Begin
        H24 := True;
        Toggle(H24);
      End;
    idH24 :
      Begin
        H24 := False;
        Toggle(H24);
      End;
    idSound : Toggle(SoundOn);
    idChime : Toggle(Chime);
    idCountSet :
      Begin
        If View <> 3 Then SetView(3);
        CountDlg;
      End;
    idHelp : ShowHelp;
    idKeys : ShowKeys;
    idAbout : About;
  End;
End;

Function DoChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch : LongInt;
Begin
  DoChar := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    DoChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_F1 :
        Begin
          ShowHelp;
          Exit;
        End;
      VK_F3 :
        Begin
          Command(idQuit);
          Exit;
        End;
      VK_ESC :
        Begin
          RingLeft := 0;
          Exit;
        End;
      VK_SPACE :
        Begin
          If (View = 2) Or (View = 3) Then BtnCmd(B_START);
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
    If (Ch = 1) Or (Ch = Ord('a')) Or (Ch = Ord('A')) Then AlarmDlg Else DoChar := False;
    Exit;
  End;
  If (Fl And KC_CHAR) = 0 Then
  Begin
    DoChar := False;
    Exit;
  End;
  Case Chr(Ch) Of
    'a', 'A' : SetView(0);
    'n', 'N' : SetView(1);
    'h', 'H' : SetView(2);
    'm', 'M' : SetView(3);
    ' ' : If (View = 2) Or (View = 3) Then BtnCmd(B_START);
    't', 'T' : If View = 2 Then ChronoCmd(B_LAP);
    'r', 'R' : BtnCmd(B_RESET);
    'e', 'E' : Command(idCountSet);
  Else
    DoChar := False;
  End;
End;

Function HitBtn(X, Y : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  For I := 0 To NBt - 1 Do
    If (X >= BtX[I]) And (X < BtX[I] + BtW[I]) And (Y >= BtY[I]) And (Y < BtY[I] + BtH[I]) Then R := I;
  HitBtn := R;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If (Rc[2] > 0) And (Rc[3] > 0) Then
        Begin
          SetSize(Rc[2], Rc[3]);
          Redraw;
        End;
      End;
    WM_TIMER : If Lo16(Mp1) = 1 Then Tick;
    WM_RING : If InDlg = 0 Then ShowRing Else PendPosted := False;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := S16(Mp1) - OxB; Y := OyB + LH - 1 - S16(Mp1 Shr 16);
        I := HitBtn(X, Y);
        If (I >= 0) And Not BtDis[I] Then
        Begin
          BtPress := I; BtHot := I;
          Dummy := WinSetCapture(HWND_DESKTOP, H);
          Redraw;
        End
        Else If (Msg = WM_BUTTON1DBLCLK) And ((View = 0) Or (View = 1)) Then SetView(1 - View);
        ClientProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If BtPress >= 0 Then
        Begin
          X := S16(Mp1) - OxB; Y := OyB + LH - 1 - S16(Mp1 Shr 16);
          I := HitBtn(X, Y);
          If I <> BtHot Then
          Begin
            BtHot := I;
            Redraw;
          End;
        End;
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        If BtPress >= 0 Then
        Begin
          X := S16(Mp1) - OxB; Y := OyB + LH - 1 - S16(Mp1 Shr 16);
          I := BtPress;
          BtPress := -1; BtHot := -1;
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
          If (HitBtn(X, Y) = I) And (I < NBt) Then BtnCmd(BtId[I]) Else Redraw;
        End;
        ClientProc := 1;
      End;
    WM_CHAR :
      If DoChar(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CLOSE :
      Begin
        SaveCfg;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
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

Procedure ChkS(Name, Got, Want : String);
Begin
  If Got = Want Then
  Begin
    Inc(NOk);
    Log('OK     ' + Name + ' -> ' + Got);
  End
  Else
  Begin
    Inc(NFail);
    Log('ECHEC  ' + Name + ' -> ' + Got + ' (attendu ' + Want + ')');
  End;
End;

Procedure ChkI(Name : String; Got, Want : LongInt);
Begin
  ChkS(Name, IStr(Got), IStr(Want));
End;

Procedure ChkB(Name : String; Got, Want : Boolean);
Begin
  ChkS(Name, BStr(Got), BStr(Want));
End;

{ angle en dixiemes de degre (arrondi) }
Function A10(A : Double) : LongInt;
Begin
  A10 := Round(A * 10);
End;

Procedure RunTests;
Var Y, M, D, K, Prev : LongInt; Ok : Boolean;
Begin
  NOk := 0; NFail := 0;
  Log('HORLOGE /TEST : debut');
  { --- angles des aiguilles (dixiemes de degre) }
  ChkI('3:00 aiguille des heures', A10(HourAngle(3, 0, 0)), 900);
  ChkI('3:00 aiguille des minutes', A10(MinAngle(0, 0)), 0);
  ChkI('6:30 aiguille des heures', A10(HourAngle(6, 30, 0)), 1950);
  ChkI('6:30 aiguille des minutes', A10(MinAngle(30, 0)), 1800);
  ChkI('12:00 aiguille des heures', A10(HourAngle(12, 0, 0)), 0);
  ChkI('0:00 aiguille des heures', A10(HourAngle(0, 0, 0)), 0);
  ChkI('9:45 aiguille des heures', A10(HourAngle(9, 45, 0)), 2925);
  ChkI('15:00 aiguille des heures (format 24 h)', A10(HourAngle(15, 0, 0)), 900);
  ChkI('23:59:59 aiguille des heures', A10(HourAngle(23, 59, 59)), 3600);
  ChkI('10:20:30 aiguille des minutes', A10(MinAngle(20, 30)), 1230);
  ChkI(':15 trotteuse', A10(SecAngle(15)), 900);
  ChkI(':45 trotteuse', A10(SecAngle(45)), 2700);
  { --- formats 12 / 24 heures }
  ChkS('00:15 en 12 h', Fmt12(0, 15), '12:15 AM');
  ChkS('13:05 en 12 h', Fmt12(13, 5), '1:05 PM');
  ChkS('12:00 en 12 h', Fmt12(12, 0), '12:00 PM');
  ChkS('11:59 en 12 h', Fmt12(11, 59), '11:59 AM');
  ChkS('23:45 en 12 h', Fmt12(23, 45), '11:45 PM');
  ChkS('07:05 en 24 h', Fmt24(7, 5), '07:05');
  ChkS('00:00 en 24 h', Fmt24(0, 0), '00:00');
  { --- chronometre et minuterie : secondes <-> h:mm:ss }
  ChkS('3725 s', HmsStr(3725), '1:02:05');
  ChkS('0 s', HmsStr(0), '0:00:00');
  ChkS('86399 s', HmsStr(86399), '23:59:59');
  ChkS('chrono 83456 ms', ChronoStr(83456), '0:01:23.4');
  ChkS('chrono 3600099 ms', ChronoStr(3600099), '1:00:00.0');
  ChkI('duree "1:02:05"', ParseHms('1:02:05'), 3725);
  ChkI('duree "5" (minutes)', ParseHms('5'), 300);
  ChkI('duree "2:30" (min:s)', ParseHms('2:30'), 150);
  ChkI('duree "0:00:45"', ParseHms('0:00:45'), 45);
  ChkI('duree "1:75" refusee', ParseHms('1:75'), -1);
  ChkI('duree "abc" refusee', ParseHms('abc'), -1);
  ChkI('aller-retour 45296 s', ParseHms(HmsStr(45296)), 45296);
  { --- heure de l'alarme tapee }
  ChkI('alarme "07:30"', ParseHM('07:30'), 450);
  ChkI('alarme "7h30"', ParseHM('7h30'), 450);
  ChkI('alarme "12:15 AM"', ParseHM('12:15 AM'), 15);
  ChkI('alarme "1:05 PM"', ParseHM('1:05 PM'), 785);
  ChkI('alarme "12:00 PM"', ParseHM('12:00 PM'), 720);
  ChkI('alarme "0:00"', ParseHM('0:00'), 0);
  ChkI('alarme "24:00" refusee', ParseHM('24:00'), -1);
  ChkI('alarme "13:00 PM" refusee', ParseHM('13:00 PM'), -1);
  ChkI('alarme "7:60" refusee', ParseHM('7:60'), -1);
  { --- declenchement de l'alarme }
  ChkB('alarme 07:00 a 06:59:59 -> 07:00:00', AlarmDue(25199, 25200, 25200), True);
  ChkB('alarme 07:00 a 07:00:00 -> 07:00:01', AlarmDue(25200, 25201, 25200), False);
  ChkB('alarme 07:00 a 06:59:58 -> 06:59:59', AlarmDue(25198, 25199, 25200), False);
  ChkB('alarme 07:00 seconde sautee 06:59:59 -> 07:00:02', AlarmDue(25199, 25202, 25200), True);
  ChkB('alarme 00:00 a 23:59:59 -> 00:00:00 (minuit)', AlarmDue(86399, 0, 0), True);
  ChkB('alarme 00:00 a 23:59:58 -> 00:00:01 (minuit)', AlarmDue(86398, 1, 0), True);
  ChkB('alarme 23:59:59 a 23:59:58 -> 00:00:01', AlarmDue(86398, 1, 86399), True);
  ChkB('alarme 00:00:01 a 23:59:59 -> 00:00:00', AlarmDue(86399, 0, 1), False);
  ChkB('alarme 12:00 pas apres minuit', AlarmDue(86399, 0, 43200), False);
  ChkB('alarme meme seconde', AlarmDue(25200, 25200, 25200), False);
  { une journee seconde par seconde : l'alarme sonne une seule fois }
  K := 0; Prev := 86399 - 30;
  For D := 0 To 86399 Do
  Begin
    M := (86399 - 30 + 1 + D) Mod Day86;
    If AlarmDue(Prev, M, 0) Then Inc(K);
    Prev := M;
  End;
  ChkI('alarme 00:00 sur une journee (une fois)', K, 1);
  { rappel dans 5 minutes passe minuit }
  ChkI('rappel 23:58 + 5 min', (86280 + 300) Mod Day86, 180);
  { --- temps ecoule (chronometre, minuterie) }
  ChkI('ecart 10:00:00.00 -> 10:00:01.50', DeltaMs(36000000, 36001500), 1500);
  ChkI('ecart passe minuit 23:59:59.50 -> 00:00:00.30', DeltaMs(86399500, 300), 800);
  { --- calendrier }
  ChkI('15/12/2026 jour de la semaine (2 = mardi)', WeekDay(2026, 12, 15), 2);
  ChkI('01/01/2000 jour de la semaine (6 = samedi)', WeekDay(2000, 1, 1), 6);
  ChkI('29/02/2024 jour de la semaine (4 = jeudi)', WeekDay(2024, 2, 29), 4);
  ChkB('2024 bissextile', IsLeap(2024), True);
  ChkB('1900 non bissextile', IsLeap(1900), False);
  ChkB('2000 bissextile', IsLeap(2000), True);
  ChkS('date en toutes lettres', DateLong(2026, 12, 15), 'mardi 15 d'#130'cembre 2026');
  ChkS('date en toutes lettres (1er)', DateLong(2026, 8, 1), 'samedi 1er ao'#150't 2026');
  Ok := ParseDate('29/02/2024', Y, M, D);
  ChkB('date "29/02/2024" valide', Ok And (Y = 2024) And (M = 2) And (D = 29), True);
  ChkB('date "29/02/2023" refusee', ParseDate('29/02/2023', Y, M, D), False);
  ChkI('heure "23:59:59"', ParseTime('23:59:59'), 86399);
  ChkI('heure "8:05"', ParseTime('8:05'), 29100);
  ChkI('heure "24:00:00" refusee', ParseTime('24:00:00'), -1);
  { --- l'heure du systeme }
  ReadNow;
  Ok := (NH < 24) And (NM < 60) And (NS < 60) And (NMon >= 1) And (NMon <= 12) And (NYear >= 1980);
  ChkB('DosGetDateTime (' + DateShort(NYear, NMon, NDay) + ' ' + Fmt24(NH, NM) + ':' + D2(NS) + ')', Ok, True);
  Log('HORLOGE /TEST : ' + IStr(NOk) + ' reussis, ' + IStr(NFail) + ' echoues');
  Log('HORLOGE /TEST : fin');
End;

Var
  Fl, Sw, Sh, Fw, Fh, X, Y, K, Cw0, Ch0 : LongInt;
  Rc, Rf : Array[0..3] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  S : String;

BEGIN
  { exceptions du coprocesseur masquees : jamais de TRAP 0010 }
  CpuCw := $037F;
  asm
    fldcw CpuCw
  end;
  Client := 0; Frame := 0; MenuHw := 0; InDlg := 0;
  SlantK := 0; SlantY := 0;
  View := 0; ShowSecHand := True; ShowDate := True; DateIn := False; ShowNums := True; Roman := False;
  H24 := True; ShowSecs := True; SoundOn := True; Chime := False;
  AlmOn := False; AlmDaily := True; AlmSound := True; AlmMin := 7 * 60; AlmMsg := '';
  SnzOn := False; SnzAt := 0;
  ChrRun := False; ChrMs := 0; NLap := 0;
  CntRun := False; CntDur := 300000; CntLeft := CntDur; CntMsg := '';
  RingLeft := 0; RingAcc := 0; PendKind := 0; RingKind := 0; PendPosted := False;
  NBt := 0; BtPress := -1; BtHot := -1;
  IniX := -1; IniY := -1; IniW := 0; IniH := 0;
  TimerRate := 0; LastDrawKey := -1;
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
  InitBmi;
  LoadFont;
  ReadNow;
  LastMs := NowMs; LastSec := NowSec;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('OS2CLOCK'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2CLOCK'), Z2('Horloge'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  { ecarts entre le cadre et la zone client (bordures, titre, menus) }
  Dummy := WinSetWindowPos(Frame, 0, 0, 0, 300, 360, SWP_SIZE);
  Dummy := WinQueryWindowRect(Frame, LongInt(@Rf));
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  FrDW := (Rf[2] - Rf[0]) - (Rc[2] - Rc[0]);
  FrDH := (Rf[3] - Rf[1]) - (Rc[3] - Rc[1]);
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Cw0 := 280; Ch0 := 310;
  Fw := Cw0 + FrDW; Fh := Ch0 + FrDH;
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  { position et taille gardees, si elles tiennent dans l'ecran }
  If (IniW >= 120) And (IniH >= 100) And (IniW <= Sw) And (IniH <= Sh) And (IniX >= 0) And (IniY >= 0) And
     (IniX + IniW <= Sw) And (IniY + IniH <= Sh) Then
  Begin
    X := IniX; Y := IniY; Fw := IniW; Fh := IniH;
  End;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  SetSize(Rc[2], Rc[3]);
  SetMarks;
  SetRate;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
