{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/avionix)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SOUFFLE - Soufflerie, simulateur aerodynamique 2D de
                profils d'aile au format .PRO, pour le Presentation
                Manager d'OS2-Zero (dossier Technologie).

  Ligne de commande :
    SOUFFLE [fichier.PRO]
    SOUFFLE /TEST [fichier.PRO]   essais automatiques (resultat sur COM1)
    SOUFFLE /?                    aide

  Format .PRO supporte :
    $nom
    Nom du profil
    $coord
    x1   y1
    x2   y2
    ...
    $endcoord

  Fonctionnement :
    Le profil (contour ferme : extrados puis intrados) est lu dans le
    fichier .PRO ; sans fichier, un profil NACA 0012 simplifie est
    calcule. Le contour est tourne de l'angle d'attaque (AoA) autour du
    milieu de la corde, puis place au centre de la veine d'air, la corde
    faisant 300 points a l'ecran. 220 particules entrent par la gauche a
    des hauteurs reparties et avancent a la vitesse du vent. Pres du
    profil (moins de 18 points du contour), leur direction se melange
    avec la tangente au segment le plus proche ; tout pres (moins de
    2,5 points) ou a l'interieur, elles glissent le long de la tangente.
    Chaque particule garde une trainee de 10 positions (cyan clair, cyan
    puis bleu). Une particule qui sort de la veine est reemise a gauche.
    Ce n'est pas une resolution de Navier-Stokes : c'est une
    visualisation de l'ecoulement autour du profil. Options d'affichage :
    profil, corde (pointilles jaunes), grille de 40 points, particules,
    trainees et indicateur de pression (cercle rouge au bord d'attaque,
    bleu au bord de fuite).

  Touches (comme la version DOS) :
    F1 information, F2 reinitialiser les particules, F3 recharger le
    fichier, F5 demarrer, F6 arreter, Espace demarrer ou arreter,
    + et fleche droite : AoA +1 degre, - et fleche gauche : AoA -1
    degre, 0 : AoA nul, Pg.prec. / Pg.suiv. : vent plus fort / plus
    faible (0,5 a 8 points par pas), Ctrl+O ouvrir, Echap, Q et Alt+F4
    quitter, Alt+F, Alt+P, Alt+S, Alt+A, Alt+I : menus.

  Portage vers OS2-Zero de SOUFFLE.PAS du depot AVIONIX (Turbo Pascal 7,
  Free Pascal : unites Graph (BGI 640 x 480), Crt et souris INT 33h,
  menus deroulants dessines par le programme) : les calculs (lecture du
  .PRO, profil par defaut, rotation, particules, deviation par la
  tangente, trainees) et toutes les fonctions sont conserves. Pour OS/2 :
  fenetre de Presentation Manager ; barre de menus d'OS/2 (Fichier,
  Profil, Simulation, Affichage, Aide) a la place des menus dessines a la
  main, avec mnemoniques, coches des options d'affichage et choix grises
  (Recharger sans fichier, Demarrer pendant la simulation, Arreter
  pendant la pause, Vent + / Vent - aux limites, AoA = 0 deja nul) ;
  veine d'air dessinee dans une image en memoire de 640 x 412 recopiee
  par GpiDrawBits ; la simulation avance a la minuterie de PM (WM_TIMER,
  40 ms) au lieu d'une boucle avec Delay, et s'arrete pendant qu'un menu
  ou une boite de dialogue est ouvert (comme la version DOS) ; barre
  d'etat d'OS/2 en bas de la fenetre ; boites de dialogue grises d'OS/2 :
  Ouvrir un profil .PRO (champ du nom, listes de PM des repertoires et
  des fichiers avec leur taille, case Tous les fichiers (*.*), boutons
  Ouvrir et Annuler), Information sur le profil (nom, fichier, points,
  bornes, corde, hauteur, AoA, vent, particules), Touches et A propos ;
  messages d'erreur par WinMessageBox. Le profil est rempli en gris
  fonce (la version DOS le prevoyait sans le faire). Le profil par
  defaut a l'epaisseur d'un vrai NACA 0012 (12 % de la corde, bornes
  -6..6 annoncees par la version DOS, qui le dessinait dix fois trop
  mince). Un fichier .PRO qui
  ne se lit pas ne detruit plus le profil en cours (la version DOS le
  vidait). Les nombres du .PRO sont lus par un analyseur qui refuse les
  valeurs demesurees (le processeur arithmetique d'OS2-Zero ne masque
  pas les debordements). Un mode /TEST verifie la lecture des profils et
  la simulation sans ouvrir de fenetre.
}

Program SOUFFLE;

{$R-,S-,I-}

Const
 PROG_TITLE         = 'Soufflerie 1.00 - Avionix';

 MAX_PROFILE_POINTS = 256;
 MAX_PARTICLES      = 220;
 TRAIL_LEN          = 10;

 { Modes d'affichage }
 SHOW_PROFILE       = 1;
 SHOW_CHORD         = 2;
 SHOW_GRID          = 4;
 SHOW_PARTICLES     = 8;
 SHOW_TRAILS        = 16;
 SHOW_PRESSURE      = 32;

 { zone client : veine d'air (image) puis barre d'etat }
 CVW = 640; CVH = 412; STH = 24; CLW = 640; CLH = CVH + STH;

 { couleurs de l'image (palette du VGA) }
 C_BLACK = 0; C_BLUE = 1; C_CYAN = 3; C_LGRAY = 7; C_DGRAY = 8;
 C_LBLUE = 9; C_LCYAN = 11; C_LRED = 12; C_YELLOW = 14; C_WHITE = 15;

 { commandes des menus }
 CM_OPEN = 101; CM_DEFAULT = 102; CM_RELOAD = 103; CM_QUIT = 104;
 CM_INFO = 201; CM_AOAUP = 202; CM_AOADN = 203; CM_AOA0 = 204;
 CM_START = 301; CM_STOP = 302; CM_RESET = 303; CM_WINDUP = 304; CM_WINDDN = 305;
 CM_VPROFILE = 401; CM_VCHORD = 402; CM_VGRID = 403; CM_VPART = 404;
 CM_VTRAIL = 405; CM_VPRESS = 406;
 CM_KEYS = 501; CM_ABOUT = 502;

 { Presentation Manager }
 WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_CONTROL = $0030;
 WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
 WM_INITMENU = $0033; WM_MENUEND = $0035;
 WM_BUTTON1DOWN = $0071; WM_CHAR = $007A; WM_USER = $1000;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
 VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
 VK_LEFT = $15; VK_RIGHT = $17; VK_ENTER = $1E; VK_F1 = $20;
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
 WC_LISTBOX = $FFFF0007;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
 SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8;
 CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PEF = 20; ID_FDIRS = 30; ID_FFILES = 31;
 ID_FPATH = 32; ID_FALL = 33;
 PmChW = 8; PmChH = 16;
 TIMER_MS = 40;

Type
 TPoint2 = Record
  X, Y : Double;
 End;

 TProfile = Record
  Name        : String[40];
  Count       : LongInt;
  Pts         : Array[0..MAX_PROFILE_POINTS-1] Of TPoint2;
  { Bornes brutes (avant rotation/normalisation) }
  MinX, MaxX  : Double;
  MinY, MaxY  : Double;
  Loaded      : Boolean;
  FileName    : String;
 End;

 TParticle = Record
  Active : Boolean;
  X, Y   : Double;
  TX, TY : Array[0..TRAIL_LEN-1] Of LongInt;
  TLen   : LongInt;
 End;

Var
 { Etat de la veine (coordonnees de l'image) }
 ScreenWidth, CanvasTop, CanvasBottom : LongInt;

 { Profil charge, et profil lu (copie seulement si la lecture reussit) }
 Profile, TmpProf : TProfile;

 { Vue / placement de l'airfoil sur le canvas }
 ChordPixels : LongInt;       { longueur de corde a l'ecran }
 OriginX     : LongInt;       { centre X de l'airfoil }
 OriginY     : LongInt;       { centre Y de l'airfoil }

 { Parametres aerodynamiques }
 AoADeg      : Double;        { angle d'attaque, en degres }
 WindSpeed   : Double;        { vitesse d'avancement des particules (px/iter) }

 { Affichage }
 ViewFlags   : LongInt;
 SimRunning  : Boolean;

 { Particules }
 Parts       : Array[0..MAX_PARTICLES-1] Of TParticle;

 { Polygone airfoil pre-calcule (apres rotation+placement), en pixels,
   et sa boite englobante }
 PolyX, PolyY : Array[0..MAX_PROFILE_POINTS-1] Of LongInt;
 PolyN        : LongInt;
 PMinX, PMaxX, PMinY, PMaxY : LongInt;

 { Message du demarrage (fichier de la ligne de commande illisible) }
 StatusMsg    : String;

 { generateur pseudo-aleatoire (reproductible pour /TEST) }
 RndSeed : LongInt;
 TestMode : Boolean;
 StepCount : LongInt;

 { Presentation Manager }
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, Dummy : LongInt;
 InDlg, MenuUp, MenuStale, Pending, TimerOn : LongInt;
 LastTick, TickAcc : LongInt;            { pas de 40 ms rattrapes }
 Fb  : Array[0..CVW * CVH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;  { BITMAPINFO2 et palette }
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..4095] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 StF : Array[0..3] Of String[80];           { champs affiches de la barre d'etat }
 CurTitle : String;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN' Name 'WINSETPRESPARAM';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ --------------------------------------------------------------------- }
{ Helpers                                                               }
{ --------------------------------------------------------------------- }

Procedure WrB(A, V : LongInt);
Type PByte1 = ^Byte;
Var Q : PByte1;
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

Function OsZ(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ), S);
 OsZ := LongInt(@NameZ);
End;

Function OsZ2(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ2), S);
 OsZ2 := LongInt(@NameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
 Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
 Hi16 := (V Shr 16) And $FFFF;
End;

Function IntToStr(N: LongInt): String;
Var S: String;
Begin
 Str(N, S);
 IntToStr := S;
End;

Function RealToStr(R: Double; Decim: LongInt): String;
Var S: String;
Begin
 { garde : Str d'un nombre demesure deborderait }
 If R > 1.0E9 Then R := 1.0E9;
 If R < -1.0E9 Then R := -1.0E9;
 Str(R:0:Decim, S);
 RealToStr := S;
End;

Function UpStr(Const S: String): String;
Var I: LongInt; R: String;
Begin
 R := S;
 For I := 1 To Length(R) Do R[I] := UpCase(R[I]);
 UpStr := R;
End;

Function MinI(A, B: LongInt): LongInt;
Begin If A < B Then MinI := A Else MinI := B; End;

Function MaxI(A, B: LongInt): LongInt;
Begin If A > B Then MaxI := A Else MaxI := B; End;

{ arrondi borne : une conversion hors des entiers declencherait
  l'exception "operation invalide" du processeur arithmetique }
Function RoundC(R: Double): LongInt;
Begin
 If R > 30000.0 Then R := 30000.0;
 If R < -30000.0 Then R := -30000.0;
 RoundC := Round(R);
End;

{ generateur congruentiel : 0 <= Rnd(N) < N }
Function Rnd(N: LongInt): LongInt;
Begin
 RndSeed := (RndSeed * 1103515245 + 12345) And $7FFFFFFF;
 If N <= 0 Then Rnd := 0 Else Rnd := (RndSeed Shr 8) Mod N;
End;

{ journal du mode /TEST : port serie COM1 }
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

{ --------------------------------------------------------------------- }
{ Lecture d'un fichier .PRO                                             }
{ --------------------------------------------------------------------- }

Function TrimStr(Const S: String): String;
Var I, J: LongInt;
Begin
 I := 1; J := Length(S);
 While (I <= J) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
 While (J >= I) And ((S[J] = ' ') Or (S[J] = #9) Or (S[J] = #13) Or (S[J] = #26)) Do Dec(J);
 If J < I Then TrimStr := '' Else TrimStr := Copy(S, I, J - I + 1);
End;

{ Nombre decimal (signe, chiffres, point ou virgule, exposant e/E) ;
  refuse ce qui n'est pas un nombre ou qui depasse 1 000 000 en valeur
  absolue (aucun calcul ne peut deborder) }
Function ParseNum(Const S: String; Var R: Double): Boolean;
Var
 I, L, NDig, E, ESgn, Frac : LongInt;
 V, F : Double;
 Neg  : Boolean;
Begin
 ParseNum := False;
 L := Length(S);
 I := 1;
 Neg := False;
 If (I <= L) And ((S[I] = '+') Or (S[I] = '-')) Then Begin
  Neg := S[I] = '-'; Inc(I);
 End;
 V := 0.0; NDig := 0; Frac := 0;
 While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do Begin
  If V < 1.0E7 Then V := V * 10.0 + (Ord(S[I]) - 48)
  Else Exit;
  Inc(NDig); Inc(I);
 End;
 If (I <= L) And ((S[I] = '.') Or (S[I] = ',')) Then Begin
  Inc(I);
  F := 0.1;
  While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do Begin
   If Frac < 15 Then Begin
    V := V + (Ord(S[I]) - 48) * F;
    F := F * 0.1;
   End;
   Inc(Frac); Inc(NDig); Inc(I);
  End;
 End;
 If NDig = 0 Then Exit;
 If (I <= L) And ((S[I] = 'e') Or (S[I] = 'E')) Then Begin
  Inc(I);
  ESgn := 1;
  If (I <= L) And ((S[I] = '+') Or (S[I] = '-')) Then Begin
   If S[I] = '-' Then ESgn := -1;
   Inc(I);
  End;
  E := 0;
  If (I > L) Or (S[I] < '0') Or (S[I] > '9') Then Exit;
  While (I <= L) And (S[I] >= '0') And (S[I] <= '9') Do Begin
   If E < 100 Then E := E * 10 + (Ord(S[I]) - 48);
   Inc(I);
  End;
  If E > 20 Then Begin
   { tres petit : zero ; tres grand : refuse }
   If ESgn > 0 Then Exit;
   E := 0; V := 0.0;
  End;
  While E > 0 Do Begin
   If ESgn > 0 Then Begin
    If V > 1.0E7 Then Exit;
    V := V * 10.0;
   End
   Else V := V / 10.0;
   Dec(E);
  End;
 End;
 If I <= L Then Exit;
 If V > 1.0E6 Then Exit;
 If Neg Then V := -V;
 R := V;
 ParseNum := True;
End;

{ Lit deux reels dans une ligne separes par espaces/tabs.
  Retourne True si OK. }
Function ParseXY(Const S: String; Var X, Y: Double): Boolean;
Var
 I, L : LongInt;
 SX, SY : String;
Begin
 ParseXY := False;
 L := Length(S);
 I := 1;
 While (I <= L) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
 If I > L Then Exit;
 SX := '';
 While (I <= L) And (S[I] <> ' ') And (S[I] <> #9) Do Begin
  SX := SX + S[I]; Inc(I);
 End;
 While (I <= L) And ((S[I] = ' ') Or (S[I] = #9)) Do Inc(I);
 If I > L Then Exit;
 SY := '';
 While (I <= L) And (S[I] <> ' ') And (S[I] <> #9) And (S[I] <> #13) Do Begin
  SY := SY + S[I]; Inc(I);
 End;
 If Not ParseNum(SX, X) Then Exit;
 If Not ParseNum(SY, Y) Then Exit;
 ParseXY := True;
End;

Function LoadProfile(Const FileName: String; Var P: TProfile): Boolean;
Var
 F      : Text;
 Line   : String;
 Tag    : String;
 InCoord: Boolean;
 X, Y   : Double;
 First  : Boolean;
Begin
 LoadProfile := False;
 P.Loaded := False;
 P.Count := 0;
 P.Name := '';
 P.FileName := FileName;

 Assign(F, FileName);
 Reset(F);
 If IOResult <> 0 Then Exit;

 InCoord := False;
 First   := True;

 While Not Eof(F) Do Begin
  ReadLn(F, Line);
  Line := TrimStr(Line);
  If Line <> '' Then Begin
   Tag := UpStr(Line);
   If Tag = '$NOM' Then Begin
    If Not Eof(F) Then Begin
     ReadLn(F, Line);
     P.Name := TrimStr(Line);
    End;
   End
   Else If Tag = '$COORD' Then InCoord := True
   Else If Tag = '$ENDCOORD' Then InCoord := False
   Else If InCoord Then Begin
    If ParseXY(Line, X, Y) And (P.Count < MAX_PROFILE_POINTS) Then Begin
     P.Pts[P.Count].X := X;
     P.Pts[P.Count].Y := Y;
     If First Then Begin
      P.MinX := X; P.MaxX := X;
      P.MinY := Y; P.MaxY := Y;
      First := False;
     End
     Else Begin
      If X < P.MinX Then P.MinX := X;
      If X > P.MaxX Then P.MaxX := X;
      If Y < P.MinY Then P.MinY := Y;
      If Y > P.MaxY Then P.MaxY := Y;
     End;
     Inc(P.Count);
    End;
   End;
  End;
 End;

 Close(F);
 If IOResult <> 0 Then ;

 If P.Count < 3 Then Exit;
 If P.Name = '' Then P.Name := FileName;
 P.Loaded := True;
 LoadProfile := True;
End;

{ Profil "par defaut" (NACA 0012 simplifie) si aucun fichier charge. }
Procedure MakeDefaultProfile(Var P: TProfile);
Const
 Steps = 32;
Var
 I : LongInt;
 T, X, Yc : Double;
Begin
 P.Name := 'NACA 0012 (d'#130'faut)';
 P.FileName := '';
 P.Count := 0;
 { Extrados : x de 0 a 100 }
 For I := 0 To Steps Do Begin
  T := I / Steps;
  X := 100.0 * T;
  Yc := 500.0 * 0.12 * ( 0.2969*Sqrt(T)
                       - 0.1260*T
                       - 0.3516*T*T
                       + 0.2843*T*T*T
                       - 0.1015*T*T*T*T );
  P.Pts[P.Count].X := X;
  P.Pts[P.Count].Y := Yc;
  Inc(P.Count);
 End;
 { (demi-epaisseur 5 x 0,12 x corde : la version DOS multipliait par 50
   au lieu de 500, ce qui donnait 1,2 % d'epaisseur au lieu de 12 %) }
 { Intrados : x de 100 a 0 }
 For I := Steps - 1 DownTo 0 Do Begin
  T := I / Steps;
  X := 100.0 * T;
  Yc := -500.0 * 0.12 * ( 0.2969*Sqrt(T)
                        - 0.1260*T
                        - 0.3516*T*T
                        + 0.2843*T*T*T
                        - 0.1015*T*T*T*T );
  P.Pts[P.Count].X := X;
  P.Pts[P.Count].Y := Yc;
  Inc(P.Count);
 End;
 P.MinX := 0.0; P.MaxX := 100.0;
 P.MinY := -6.0; P.MaxY := 6.0;
 P.Loaded := True;
End;

{ --------------------------------------------------------------------- }
{ Geometrie : rotation AoA + projection en pixels                       }
{ --------------------------------------------------------------------- }

Procedure ComputePolygon;
Var
 I    : LongInt;
 Ca, Sa : Double;
 Cx, Cy : Double;
 X, Y, Xr, Yr : Double;
 Scale  : Double;
Begin
 PolyN := 0;
 PMinX := 0; PMaxX := -1; PMinY := 0; PMaxY := -1;
 If Not Profile.Loaded Then Exit;

 { Centre de la corde (sur axe x). On considere [MinX..MaxX] comme corde. }
 Cx := (Profile.MinX + Profile.MaxX) * 0.5;
 Cy := 0.0;

 If (Profile.MaxX - Profile.MinX) > 0.001 Then
  Scale := ChordPixels / (Profile.MaxX - Profile.MinX)
 Else
  Scale := 1.0;

 Ca := Cos(-AoADeg * Pi / 180.0);
 Sa := Sin(-AoADeg * Pi / 180.0);

 For I := 0 To Profile.Count - 1 Do Begin
  X := Profile.Pts[I].X - Cx;
  Y := Profile.Pts[I].Y - Cy;
  Xr := X * Ca - Y * Sa;
  Yr := X * Sa + Y * Ca;
  PolyX[I] := OriginX + RoundC(Xr * Scale);
  PolyY[I] := OriginY - RoundC(Yr * Scale); { Y a l'envers a l'ecran }
  If I = 0 Then Begin
   PMinX := PolyX[0]; PMaxX := PolyX[0]; PMinY := PolyY[0]; PMaxY := PolyY[0];
  End
  Else Begin
   If PolyX[I] < PMinX Then PMinX := PolyX[I];
   If PolyX[I] > PMaxX Then PMaxX := PolyX[I];
   If PolyY[I] < PMinY Then PMinY := PolyY[I];
   If PolyY[I] > PMaxY Then PMaxY := PolyY[I];
  End;
 End;
 PolyN := Profile.Count;
End;

{ Point dans polygone (algorithme du ray-casting) }
Function PointInPoly(PxF, PyF: Double): Boolean;
Var
 I, J : LongInt;
 Inside : Boolean;
 Xi, Yi, Xj, Yj : Double;
Begin
 Inside := False;
 If PolyN < 3 Then Begin PointInPoly := False; Exit; End;
 J := PolyN - 1;
 For I := 0 To PolyN - 1 Do Begin
  Xi := PolyX[I]; Yi := PolyY[I];
  Xj := PolyX[J]; Yj := PolyY[J];
  If ((Yi > PyF) <> (Yj > PyF)) Then
   If (PxF < (Xj - Xi) * (PyF - Yi) / (Yj - Yi + 0.0001) + Xi) Then
    Inside := Not Inside;
  J := I;
 End;
 PointInPoly := Inside;
End;

{ Distance au plus proche segment du polygone et tangente unitaire au segment.
  Retourne distance ; renvoie aussi (Tx,Ty) tangente normalisee dans le sens
  croissant de l'indice. (Comparaison des carres des distances : une
  seule racine carree a la fin ; meme resultat que la version DOS.) }
Function NearestEdge(PxF, PyF: Double; Var Tx, Ty: Double): Double;
Var
 I, NextI : LongInt;
 Ax, Ay, Bx, By : Double;
 Dx, Dy, T : Double;
 Cx, Cy, D2, L : Double;
 BestD2, BDx, BDy : Double;
 Found : Boolean;
Begin
 Tx := 1.0; Ty := 0.0;
 If PolyN < 3 Then Begin NearestEdge := 1.0E30; Exit; End;
 BestD2 := 1.0E30; BDx := 1.0; BDy := 0.0; Found := False;
 For I := 0 To PolyN - 1 Do Begin
  NextI := I + 1;
  If NextI >= PolyN Then NextI := 0;
  Ax := PolyX[I]; Ay := PolyY[I];
  Bx := PolyX[NextI]; By := PolyY[NextI];
  Dx := Bx - Ax; Dy := By - Ay;
  L := Dx*Dx + Dy*Dy;
  If L >= 0.0001 Then Begin
   T := ((PxF - Ax)*Dx + (PyF - Ay)*Dy) / L;
   If T < 0.0 Then T := 0.0;
   If T > 1.0 Then T := 1.0;
   Cx := Ax + T*Dx;
   Cy := Ay + T*Dy;
   D2 := (PxF-Cx)*(PxF-Cx) + (PyF-Cy)*(PyF-Cy);
   If D2 < BestD2 Then Begin
    BestD2 := D2; BDx := Dx; BDy := Dy; Found := True;
   End;
  End;
 End;
 If Not Found Then Begin NearestEdge := 1.0E30; Exit; End;
 L := Sqrt(BDx*BDx + BDy*BDy);
 Tx := BDx / L;
 Ty := BDy / L;
 NearestEdge := Sqrt(BestD2);
End;

{ --------------------------------------------------------------------- }
{ Particules / simulation                                               }
{ --------------------------------------------------------------------- }

Procedure ResetParticles;
Var I, J: LongInt;
Begin
 For I := 0 To MAX_PARTICLES - 1 Do Begin
  Parts[I].Active := False;
  Parts[I].TLen := 0;
  Parts[I].X := 0.0; Parts[I].Y := 0.0;
  For J := 0 To TRAIL_LEN - 1 Do Begin
   Parts[I].TX[J] := 0;
   Parts[I].TY[J] := 0;
  End;
 End;
End;

Procedure EmitParticle(I: LongInt);
Var
 H : LongInt;
 Y : LongInt;
Begin
 H := CanvasBottom - CanvasTop - 4;
 If H < 10 Then H := 10;
 { Repartition reguliere + petit jitter pour ne pas saturer }
 Y := CanvasTop + 2 + ((I * 7 + Rnd(H)) Mod H);
 Parts[I].X := 4;
 Parts[I].Y := Y;
 Parts[I].Active := True;
 Parts[I].TLen := 0;
End;

Procedure StepParticles;
Var
 I, K : LongInt;
 Vx, Vy : Double;
 Nx, Ny : Double;
 Tx, Ty : Double;
 Dist   : Double;
 Px, Py : LongInt;
Begin
 Inc(StepCount);
 Vx := WindSpeed;
 Vy := 0.0;
 For I := 0 To MAX_PARTICLES - 1 Do Begin
  If Not Parts[I].Active Then Begin
   { Reveille progressivement }
   If Rnd(8) = 0 Then EmitParticle(I);
  End
  Else Begin
   Nx := Parts[I].X + Vx;
   Ny := Parts[I].Y + Vy;

   { Si on est proche du polygone, on devie tangentiellement. Loin de la
     boite englobante (plus de 18 points), la distance au contour est
     forcement >= 18 : rien a calculer. }
   If (PolyN >= 3) And (Nx >= PMinX - 18) And (Nx <= PMaxX + 18) And
      (Ny >= PMinY - 18) And (Ny <= PMaxY + 18) Then Begin
    Dist := NearestEdge(Nx, Ny, Tx, Ty);
    If PointInPoly(Nx, Ny) Or (Dist < 2.5) Then Begin
     { On choisit le sens de la tangente le plus proche du flux. }
     If (Tx * Vx + Ty * Vy) < 0 Then Begin
      Tx := -Tx; Ty := -Ty;
     End;
     Nx := Parts[I].X + Tx * WindSpeed;
     Ny := Parts[I].Y + Ty * WindSpeed;
    End
    Else If Dist < 18.0 Then Begin
     { Influence douce : on melange un peu de tangente. }
     If (Tx * Vx + Ty * Vy) < 0 Then Begin
      Tx := -Tx; Ty := -Ty;
     End;
     Nx := Parts[I].X + (Vx*0.6 + Tx*WindSpeed*0.4);
     Ny := Parts[I].Y + (Vy*0.6 + Ty*WindSpeed*0.4);
    End;
   End;

   { Decale la trainee. }
   If Parts[I].TLen < TRAIL_LEN Then Inc(Parts[I].TLen);
   For K := TRAIL_LEN - 1 DownTo 1 Do Begin
    Parts[I].TX[K] := Parts[I].TX[K-1];
    Parts[I].TY[K] := Parts[I].TY[K-1];
   End;
   Parts[I].TX[0] := RoundC(Parts[I].X);
   Parts[I].TY[0] := RoundC(Parts[I].Y);

   Parts[I].X := Nx;
   Parts[I].Y := Ny;

   Px := RoundC(Nx);
   Py := RoundC(Ny);

   { Sortie du canvas -> re-emission ailleurs. }
   If (Px > ScreenWidth - 4) Or
      (Px < 0) Or
      (Py < CanvasTop + 1) Or
      (Py > CanvasBottom - 1) Then
    Parts[I].Active := False;
  End;
 End;
End;

Function ActiveCount: LongInt;
Var I, N: LongInt;
Begin
 N := 0;
 For I := 0 To MAX_PARTICLES - 1 Do If Parts[I].Active Then Inc(N);
 ActiveCount := N;
End;

{ --------------------------------------------------------------------- }
{ Image en memoire (couche graphique de la version DOS)                 }
{ --------------------------------------------------------------------- }

Procedure InitBmi;
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, CVW);
 WrL(LongInt(@Bmi) + 8, CVH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 15 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
End;

Procedure Pix(X, Y, C : LongInt);
Begin
 If (X >= 0) And (Y >= 0) And (X < CVW) And (Y < CVH) Then
  Fb[(CVH - 1 - Y) * CVW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < 0) Or (Y >= CVH) Then Exit;
 If X1 < 0 Then X1 := 0;
 If X2 > CVW - 1 Then X2 := CVW - 1;
 If X2 < X1 Then Exit;
 A := (CVH - 1 - Y) * CVW;
 For X := X1 To X2 Do Fb[A + X] := C;
End;

{ trait de Bresenham ; Pat : motif de 16 bits (DottedLn du BGI : $CCCC) }
Procedure FbLine(X1, Y1, X2, Y2, C, Pat : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  If (Pat And ($8000 Shr (N And 15))) <> 0 Then Pix(X1, Y1, C);
  Inc(N);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
  If N > 4000 Then Exit;
  E2 := 2 * E;
  If E2 >= Dy Then
  Begin
   E := E + Dy; X1 := X1 + Sx;
  End;
  If E2 <= Dx Then
  Begin
   E := E + Dx; Y1 := Y1 + Sy;
  End;
 End;
End;

{ cercle (algorithme du point milieu, entiers seulement) }
Procedure FbCircle(Cx, Cy, R, C : LongInt);
Var X, Y, D : LongInt;
Begin
 X := 0; Y := R; D := 1 - R;
 While X <= Y Do
 Begin
  Pix(Cx + X, Cy + Y, C); Pix(Cx - X, Cy + Y, C);
  Pix(Cx + X, Cy - Y, C); Pix(Cx - X, Cy - Y, C);
  Pix(Cx + Y, Cy + X, C); Pix(Cx - Y, Cy + X, C);
  Pix(Cx + Y, Cy - X, C); Pix(Cx - Y, Cy - X, C);
  If D < 0 Then D := D + 2 * X + 3
  Else
  Begin
   D := D + 2 * (X - Y) + 5;
   Dec(Y);
  End;
  Inc(X);
 End;
End;

{ remplissage du polygone du profil (regle pair-impair, par lignes) }
Procedure FillPolygon(C : LongInt);
Var
 Y, I, J, K, Cnt, T, Xa, Ya, Xb, Yb, Y1, Y2 : LongInt;
 Xs : Array[0..MAX_PROFILE_POINTS] Of LongInt;
Begin
 If PolyN < 3 Then Exit;
 Y1 := MaxI(PMinY, 0); Y2 := MinI(PMaxY, CVH - 1);
 For Y := Y1 To Y2 Do
 Begin
  Cnt := 0;
  For I := 0 To PolyN - 1 Do
  Begin
   J := I + 1;
   If J >= PolyN Then J := 0;
   Xa := PolyX[I]; Ya := PolyY[I]; Xb := PolyX[J]; Yb := PolyY[J];
   If ((Ya <= Y) And (Yb > Y)) Or ((Yb <= Y) And (Ya > Y)) Then
    If Cnt <= MAX_PROFILE_POINTS Then
    Begin
     Xs[Cnt] := Xa + ((Y - Ya) * (Xb - Xa)) Div (Yb - Ya);
     Inc(Cnt);
    End;
  End;
  For I := 1 To Cnt - 1 Do
  Begin
   T := Xs[I]; K := I - 1;
   While (K >= 0) And (Xs[K] > T) Do
   Begin
    Xs[K + 1] := Xs[K];
    Dec(K);
   End;
   Xs[K + 1] := T;
  End;
  I := 0;
  While I + 1 < Cnt Do
  Begin
   HSpan(Xs[I], Xs[I + 1], Y, C);
   I := I + 2;
  End;
 End;
End;

{ --------------------------------------------------------------------- }
{ Affichage                                                             }
{ --------------------------------------------------------------------- }

Procedure DrawAirfoil;
Var I, NextI: LongInt;
Begin
 If PolyN < 3 Then Exit;
 For I := 0 To PolyN - 1 Do Begin
  NextI := I + 1;
  If NextI >= PolyN Then NextI := 0;
  FbLine(PolyX[I], PolyY[I], PolyX[NextI], PolyY[NextI], C_WHITE, $FFFF);
 End;
End;

Procedure DrawChord;
Var
 Ca, Sa : Double;
 X1, Y1, X2, Y2 : LongInt;
 Half : Double;
Begin
 If Not Profile.Loaded Then Exit;
 Half := ChordPixels * 0.5;
 Ca := Cos(-AoADeg * Pi / 180.0);
 Sa := Sin(-AoADeg * Pi / 180.0);
 X1 := OriginX + RoundC(-Half * Ca);
 Y1 := OriginY - RoundC(-Half * Sa);
 X2 := OriginX + RoundC( Half * Ca);
 Y2 := OriginY - RoundC( Half * Sa);
 FbLine(X1, Y1, X2, Y2, C_YELLOW, $CCCC);
End;

Procedure DrawGrid;
Var
 X, Y, Step : LongInt;
Begin
 Step := 40;
 X := 0;
 While X < ScreenWidth Do Begin
  FbLine(X, CanvasTop + 1, X, CanvasBottom - 1, C_DGRAY, $FFFF);
  Inc(X, Step);
 End;
 Y := CanvasTop + 1;
 While Y < CanvasBottom Do Begin
  HSpan(0, ScreenWidth - 1, Y, C_DGRAY);
  Inc(Y, Step);
 End;
End;

Procedure DrawParticles;
Var
 I, K : LongInt;
 Col  : LongInt;
Begin
 For I := 0 To MAX_PARTICLES - 1 Do Begin
  If Parts[I].Active Then Begin
   If (ViewFlags And SHOW_TRAILS) <> 0 Then Begin
    For K := 0 To Parts[I].TLen - 2 Do Begin
     If K < 3 Then Col := C_LCYAN
     Else If K < 6 Then Col := C_CYAN
     Else Col := C_BLUE;
     FbLine(Parts[I].TX[K], Parts[I].TY[K],
            Parts[I].TX[K+1], Parts[I].TY[K+1], Col, $FFFF);
    End;
   End;
   If (ViewFlags And SHOW_PARTICLES) <> 0 Then Begin
    Pix(RoundC(Parts[I].X), RoundC(Parts[I].Y), C_WHITE);
    Pix(RoundC(Parts[I].X) + 1, RoundC(Parts[I].Y), C_LCYAN);
   End;
  End;
 End;
End;

Procedure DrawPressureHint;
{ Indication visuelle : marque le bord d'attaque (haute pression) en rouge
  et le bord de fuite (basse pression) en bleu. Purement decoratif :
  pas de resolution de Navier-Stokes ! }
Var
 Ca, Sa : Double;
 Half : Double;
 Xl, Yl, Xr, Yr : LongInt;
Begin
 If Not Profile.Loaded Then Exit;
 Half := ChordPixels * 0.5;
 Ca := Cos(-AoADeg * Pi / 180.0);
 Sa := Sin(-AoADeg * Pi / 180.0);
 Xl := OriginX + RoundC(-Half * Ca);
 Yl := OriginY - RoundC(-Half * Sa);
 Xr := OriginX + RoundC( Half * Ca);
 Yr := OriginY - RoundC( Half * Sa);
 FbCircle(Xl, Yl, 5, C_LRED);
 FbCircle(Xr, Yr, 5, C_LBLUE);
End;

Procedure DrawCanvas;
Begin
 { Fond du canvas }
 FillChar(Fb, SizeOf(Fb), C_BLACK);

 If (ViewFlags And SHOW_GRID) <> 0 Then DrawGrid;
 { profil rempli en gris fonce sous la corde ; contour blanc ensuite }
 If (ViewFlags And SHOW_PROFILE) <> 0 Then FillPolygon(C_DGRAY);
 If (ViewFlags And SHOW_CHORD) <> 0 Then DrawChord;
 If (ViewFlags And SHOW_PROFILE) <> 0 Then DrawAirfoil;
 { cercles de pression par-dessus le contour (sinon caches par lui) }
 If (ViewFlags And SHOW_PRESSURE) <> 0 Then DrawPressureHint;
 If ((ViewFlags And SHOW_PARTICLES) <> 0) Or
    ((ViewFlags And SHOW_TRAILS) <> 0) Then
  DrawParticles;
End;

{ --------------------------------------------------------------------- }
{ Fenetre de PM : recopie de l'image, barre d'etat                      }
{ --------------------------------------------------------------------- }

{ rectangle plein (Y compte depuis le haut de la zone client) }
Procedure FBar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 Rc[0] := X1; Rc[1] := CLH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CLH - Y1;
 Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ relief : Lt en haut et a gauche, Dk en bas et a droite }
Procedure Edge(Hps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
 FBar(Hps, X1, Y1, X2, Y1, Lt); FBar(Hps, X1, Y1, X1, Y2, Lt);
 FBar(Hps, X1, Y2, X2, Y2, Dk); FBar(Hps, X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := CLH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CLH - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure BlitCanvas(Hps : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 P[0] := 0; P[1] := CLH - CVH; P[2] := CVW; P[3] := CLH;
 P[4] := 0; P[5] := 0; P[6] := CVW; P[7] := CVH;
 Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ les quatre champs de la barre d'etat }
Procedure StatusTexts(Var S0, S1, S2, S3 : String);
Begin
 S0 := 'Profil : ' + Profile.Name;
 If Length(S0) > 34 Then S0 := Copy(S0, 1, 33) + '.';
 S1 := 'AoA : ' + RealToStr(AoADeg, 1) + #248;
 S2 := 'Vent : ' + RealToStr(WindSpeed, 1);
 If SimRunning Then S3 := 'Simulation : en marche'
 Else S3 := 'Simulation : arr'#136't'#130'e';
 If Length(S3) > 16 Then Begin
  If SimRunning Then S3 := 'En marche' Else S3 := 'Arr'#136't'#130'e';
 End;
End;

Const
 SfX1 : Array[0..3] Of LongInt = (2, 290, 412, 522);
 SfX2 : Array[0..3] Of LongInt = (287, 409, 519, 637);

Procedure DrawStatus(Hps : LongInt; Force : Boolean);
Var S : Array[0..3] Of String[80]; K : LongInt;
Begin
 StatusTexts(S[0], S[1], S[2], S[3]);
 If Force Then
 Begin
  FBar(Hps, 0, CVH, CLW - 1, CLH - 1, CLR_PALEGRAY);
  FBar(Hps, 0, CVH, CLW - 1, CVH, CLR_PMWHITE);
 End;
 For K := 0 To 3 Do
  If Force Or (S[K] <> StF[K]) Then
  Begin
   StF[K] := S[K];
   FBar(Hps, SfX1[K] + 1, CVH + 4, SfX2[K] - 1, CLH - 4, CLR_PALEGRAY);
   Edge(Hps, SfX1[K], CVH + 3, SfX2[K], CLH - 3, CLR_DARKGRAY, CLR_PMWHITE);
   OutTxt(Hps, SfX1[K] + 6, CVH + 4, S[K], CLR_PMBLACK, CLR_PALEGRAY);
  End;
End;

Function StatusChanged : Boolean;
Var S0, S1, S2, S3 : String;
Begin
 StatusTexts(S0, S1, S2, S3);
 StatusChanged := (S0 <> StF[0]) Or (S1 <> StF[1]) Or (S2 <> StF[2]) Or (S3 <> StF[3]);
End;

{ la fenetre peut-elle etre dessinee hors de WM_PAINT ? PM ne decoupe pas
  le dessin autour des menus et des boites qui la recouvrent : rien n'est
  montre quand un menu ou une boite est ouvert ou que la fenetre n'est
  pas active (tout est remontre ensuite) }
Function CanShow : Boolean;
Var Cap : LongInt;
Begin
 CanShow := False;
 If (OsClient = 0) Or TestMode Then Exit;
 If InDlg > 0 Then Exit;
 Cap := WinQueryCapture(HWND_DESKTOP);
 If MenuUp <> 0 Then
 Begin
  If Cap = 0 Then
  Begin
   Inc(MenuStale);
   If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If MenuUp <> 0 Then Exit;
 End;
 If (Cap <> 0) And (Cap <> OsClient) Then Exit;
 If WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame Then Exit;
 CanShow := True;
End;

{ montrer l'image (et la barre d'etat si elle a change) }
Procedure ShowFrame;
Var Hps : LongInt;
Begin
 If Not CanShow Then
 Begin
  Pending := 1;
  Exit;
 End;
 Hps := WinGetPS(OsClient);
 If Hps = 0 Then Exit;
 BlitCanvas(Hps);
 DrawStatus(Hps, Pending <> 0);
 Pending := 0;
 Dummy := WinReleasePS(Hps);
End;

Procedure Redraw;
Begin
 DrawCanvas;
 ShowFrame;
End;

Procedure SetTitle;
Var S : String;
Begin
 S := 'Soufflerie - ' + Profile.Name;
 If (S = CurTitle) Or (OsFrame = 0) Then Exit;
 CurTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

{ --------------------------------------------------------------------- }
{ Actions                                                               }
{ --------------------------------------------------------------------- }

Procedure ComputePlacement;
Var Avail: LongInt;
Begin
 Avail := ScreenWidth - 40;
 ChordPixels := Avail Div 2;
 If ChordPixels > 360 Then ChordPixels := 360;
 OriginX := ScreenWidth Div 2;
 OriginY := (CanvasTop + CanvasBottom) Div 2;
End;

Procedure ApplyLoaded;
Begin
 ComputePlacement;
 ComputePolygon;
 ResetParticles;
 SetTitle;
End;

{ nouvel angle d'attaque : la version DOS recalcule tout (ApplyLoaded),
  particules comprises }
Procedure SetAoA(A : Double);
Begin
 If A > 3600.0 Then A := 3600.0;
 If A < -3600.0 Then A := -3600.0;
 AoADeg := A;
 ApplyLoaded;
End;

Procedure WindUp;
Begin
 WindSpeed := WindSpeed + 0.5;
 If WindSpeed > 8.0 Then WindSpeed := 8.0;
End;

Procedure WindDown;
Begin
 WindSpeed := WindSpeed - 0.5;
 If WindSpeed < 0.5 Then WindSpeed := 0.5;
End;

{ ================================================================== }
{ Boites de dialogue d'OS/2                                           }
{ ================================================================== }
{ De vraies fenetres de PM (fond gris, controles de PM) : pendant une  }
{ boite, la fenetre principale est desactivee, la minuterie est        }
{ suspendue (la simulation s'arrete comme dans la version DOS) et les  }
{ messages sont distribues par une boucle WinGetMsg.                   }

Var
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee }
 PmTopFr : LongInt;

Procedure DlgEnter;
Begin
 Inc(InDlg);
 If (TimerOn <> 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStopTimer(OsHab, OsClient, 1);
  TimerOn := 0;
 End;
End;

Procedure DlgLeave;
Begin
 If InDlg > 0 Then Dec(InDlg);
 If (InDlg = 0) And (TimerOn = 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
  TimerOn := 1;
 End;
 Pending := 1;
End;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Begin
 DlgEnter;
 PutZ(LongInt(@TxtBuf), Txt);
 PmBox := WinMessageBox(HWND_DESKTOP, OsFrame, LongInt(@TxtBuf), OsZ2(Title), 0, Fl Or MB_MOVEABLE);
 DlgLeave;
End;

{ texte d'une ligne dans une zone de dessin (Y compte depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de boite de dialogue de zone client W x H, centre sur l'ecran }
Function PmOpenBox(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl := 0;
 Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls), OsZ2(Title), 0, 0, 0, LongInt(@Cl));
 If Fr <> 0 Then
 Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
 End;
 PmOpenBox := Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus : LongInt) : LongInt;
Var Prev, Lv : LongInt;
Begin
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   PmEnd[Lv] := 2;
   Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinDestroyWindow(Fr);
End;

Procedure PmDone(V : LongInt);
Begin
 If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
 Fl := Lo16(Mp1); Vk := Hi16(Mp2);
 PmDlgKey := 1;
 If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
    ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, K : LongInt; S : String;
Begin
 N := WinQueryWindowText(H, 250, LongInt(@Buf));
 S := ''; K := 0;
 While (K < N) And (K < 250) And (Buf[K] <> 0) Do Begin S := S + Chr(Buf[K]); Inc(K); End;
 CtlText := S;
End;

{ --- boite de texte (Information, Touches, A propos) --- }
{ une ligne qui commence par '#' est un titre (bleu fonce) }

Var
 TdL : Array[0..23] Of String[90];
 TdN : LongInt;
 TdClsDone : Boolean;

Function TdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 TdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For K := 0 To TdN - 1 Do
     If (Length(TdL[K]) > 0) And (TdL[K][1] = '#') Then
      PmText(Hps, Rc[3], 16, 12 + K * PmChH, Copy(TdL[K], 2, 89), CLR_DARKBLUE, CLR_PALEGRAY)
     Else
      PmText(Hps, Rc[3], 16, 12 + K * PmChH, TdL[K], CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : TdProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  TdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure TdClear;
Begin
 TdN := 0;
End;

Procedure TdAdd(S : String);
Begin
 If TdN > 23 Then Exit;
 TdL[TdN] := S;
 Inc(TdN);
End;

Procedure TdShow(Title : String);
Var W, H, K, L, Fr, Cl, Bt : LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not TdClsDone Then
 Begin
  TdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('SOUFTEXT'), LongInt(@TdProc), 0, 0);
 End;
 L := Length(Title) + 6;
 For K := 0 To TdN - 1 Do If Length(TdL[K]) > L Then L := Length(TdL[K]);
 W := L * PmChW + 32;
 If W < 320 Then W := 320;
 If W > 620 Then W := 620;
 H := TdN * PmChH + 24 + 44;
 DlgEnter;
 Fr := PmOpenBox('SOUFTEXT', Title, W, H, Cl);
 If Fr <> 0 Then
 Begin
  Bt := WinCreateWindow(Cl, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    (W - 88) Div 2, 10, 88, 26, Cl, HWND_TOP, ID_POK, 0, 0);
  Dummy := PmModal(Fr, Bt);
 End;
 DlgLeave;
End;

{ --- boite Ouvrir un profil .PRO --- }
{ Champ du nom, repertoire courant, liste des repertoires (a gauche),   }
{ liste des fichiers *.PRO avec leur taille (a droite), case Tous les   }
{ fichiers (*.*), boutons Ouvrir et Annuler. Double clic (ou Entree)    }
{ sur un repertoire : on y entre ; sur un fichier : il est choisi. Un   }
{ nom avec * ou ? change le masque.                                     }

Const
 FD_MAXENT = 256;

Var
 FdFr, FdCl, FdEf, FdLbD, FdLbF, FdPath, FdChk : LongInt;
 FdDir, FdMask, FdRes : String;
 FdShowAll, FdClsDone : Boolean;
 FdNDirs, FdNFiles : LongInt;
 FdDirs, FdFiles : Array[0..FD_MAXENT - 1] Of String[64];
 FdSizes : Array[0..FD_MAXENT - 1] Of LongInt;

{ le nom N correspond-il au masque M (* et ?) }
Function FdMatch(N, M: String): Boolean;
Var I, J, SI, SJ: LongInt;
Begin
 N := UpStr(N); M := UpStr(M);
 I := 1; J := 1; SI := 0; SJ := 0;
 While I <= Length(N) Do Begin
  If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
  Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
  Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
  Else Begin FdMatch := False; Exit; End;
 End;
 While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
 FdMatch := J > Length(M);
End;

Function FdMaskOk(N: String): Boolean;
Begin
 If FdShowAll Or (FdMask = '*.*') Or (FdMask = '*') Then FdMaskOk := True
 Else FdMaskOk := FdMatch(N, FdMask);
End;

{ tri par insertion (ordre alphabetique) : repertoires, puis fichiers
  avec leur taille }
Procedure FdSortLists;
Var I, J, Ts: LongInt; T: String[64];
Begin
 For I := 1 To FdNDirs - 1 Do Begin
  T := FdDirs[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdDirs[J]) > UpStr(T)) Do Begin
   FdDirs[J + 1] := FdDirs[J];
   Dec(J);
  End;
  FdDirs[J + 1] := T;
 End;
 For I := 1 To FdNFiles - 1 Do Begin
  T := FdFiles[I]; Ts := FdSizes[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdFiles[J]) > UpStr(T)) Do Begin
   FdFiles[J + 1] := FdFiles[J];
   FdSizes[J + 1] := FdSizes[J];
   Dec(J);
  End;
  FdFiles[J + 1] := T;
  FdSizes[J + 1] := Ts;
 End;
End;

Procedure FdFill;
Var SR: SearchRec; N, S, Z: String; K: LongInt;
Begin
 FdNDirs := 0; FdNFiles := 0;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then Begin
   If (SR.Attr And Directory) <> 0 Then Begin
    If FdNDirs < FD_MAXENT Then Begin FdDirs[FdNDirs] := N; Inc(FdNDirs); End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) Then Begin
    If FdNFiles < FD_MAXENT Then Begin
     FdFiles[FdNFiles] := N; FdSizes[FdNFiles] := SR.Size; Inc(FdNFiles);
    End;
   End;
  End;
  FindNext(SR);
 End;
 FdSortLists;
 Dummy := WinSendMsg(FdLbD, LM_DELETEALL, 0, 0);
 Dummy := WinSendMsg(FdLbF, LM_DELETEALL, 0, 0);
 If Length(FdDir) > 3 Then Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[..]'));
 For K := 0 To FdNDirs - 1 Do
  Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[' + FdDirs[K] + ']'));
 For K := 0 To FdNFiles - 1 Do Begin
  S := FdFiles[K];
  While Length(S) < 13 Do S := S + ' ';
  Str(FdSizes[K]:8, Z);
  Dummy := WinSendMsg(FdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
 End;
 If FdShowAll Then S := '*.*' Else S := FdMask;
 Dummy := WinSetWindowText(FdPath, OsZ(FdDir + S));
End;

Procedure FdEnter(D: String);
Var K: LongInt;
Begin
 If D = '..' Then Begin
  K := Length(FdDir) - 1;
  While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
  If K > 0 Then FdDir := Copy(FdDir, 1, K);
 End Else FdDir := FdDir + D + '\';
 FdFill;
End;

{ choix du nom S : True si la boite est finie (FdRes : nom complet) }
Function FdChoose(S: String): Boolean;
Var SR: SearchRec; K: LongInt;
Begin
 FdChoose := False;
 S := TrimStr(S);
 If S = '' Then Exit;
 If (S[1] = '[') And (S[Length(S)] = ']') Then Begin
  FdEnter(Copy(S, 2, Length(S) - 2)); Exit;
 End;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then Begin
  FdMask := S; FdShowAll := False;
  Dummy := WinSendMsg(FdChk, BM_SETCHECK, 0, 0);
  FdFill; Exit;
 End;
 For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then Begin FdDir := S; FdFill; Exit; End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then Begin
  FdDir := S + '\'; FdFill; Exit;
 End;
 FdRes := S;
 FdChoose := True;
End;

Function FdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT : Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, 'Nom du fichier :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 56, 'R'#130'pertoire :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 80, 'R'#130'pertoires', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 200, 80, 'Fichiers', CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   Begin
    If Lo16(Mp1) = ID_FDIRS Then Begin
     I := WinSendMsg(FdLbD, LM_QUERYSELECTION, -1, 0);
     If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then Begin
      If Length(FdDir) > 3 Then Begin
       If I = 0 Then FdEnter('..')
       Else If I - 1 < FdNDirs Then FdEnter(FdDirs[I - 1]);
      End
      Else If I < FdNDirs Then FdEnter(FdDirs[I]);
     End;
    End
    Else If Lo16(Mp1) = ID_FFILES Then Begin
     I := WinSendMsg(FdLbF, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNFiles) Then Begin
      If Hi16(Mp1) = LN_ENTER Then Begin
       If FdChoose(FdFiles[I]) Then PmDone(1);
      End
      Else If Hi16(Mp1) = LN_SELECT Then
       Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[I]));
     End;
    End
    Else If (Lo16(Mp1) = ID_FALL) And (Hi16(Mp1) = BN_CLICKED) Then Begin
     FdShowAll := WinSendMsg(FdChk, BM_QUERYCHECK, 0, 0) <> 0;
     FdFill;
    End;
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin
    If FdChoose(CtlText(FdEf)) Then PmDone(1);
   End Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
       ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then Begin
     If FdChoose(CtlText(FdEf)) Then PmDone(1);
     FdProc := 1;
    End Else FdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ boite Ouvrir : FN recoit le nom complet choisi }
Function FileOpenDialog(Const Title: String; Var FN: String): Boolean;
Var W, H, K, R: LongInt;
Begin
 FileOpenDialog := False;
 If OsClient = 0 Then Exit;
 If Not FdClsDone Then Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('SOUFOPEN'), LongInt(@FdProc), 0, 0);
 End;
 If FdDir = '' Then Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 If FdMask = '' Then FdMask := '*.PRO';
 W := 464; H := 318;
 DlgEnter;
 FdFr := PmOpenBox('SOUFOPEN', Title, W, H, FdCl);
 If FdFr = 0 Then Begin DlgLeave; Exit; End;
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10, H - 50, W - 20, 20, FdCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 FdPath := WinCreateWindow(FdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
   110, H - 72, W - 120, 16, FdCl, HWND_TOP, ID_FPATH, 0, 0);
 K := CLR_PALEGRAY;
 Dummy := WinSetPresParam(FdPath, 4, 4, LongInt(@K));
 FdLbD := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   10, 70, 180, H - 70 - 98, FdCl, HWND_TOP, ID_FDIRS, 0, 0);
 FdLbF := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   200, 70, W - 210, H - 70 - 98, FdCl, HWND_TOP, ID_FFILES, 0, 0);
 FdChk := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Tous les fichiers (*.*)'),
   WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
   10, 42, 220, 20, FdCl, HWND_TOP, ID_FALL, 0, 0);
 Dummy := WinSetPresParam(FdChk, 4, 4, LongInt(@K));
 If FdShowAll Then Dummy := WinSendMsg(FdChk, BM_SETCHECK, 1, 0);
 Dummy := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Ouvrir'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W - 208, 8, 96, 26, FdCl, HWND_TOP, ID_POK, 0, 0);
 Dummy := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W - 104, 8, 96, 26, FdCl, HWND_TOP, ID_PCANCEL, 0, 0);
 FdFill;
 If FdNFiles > 0 Then Begin
  Dummy := WinSendMsg(FdLbF, LM_SELECTITEM, 0, 1);
  Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[0]));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(FdFiles[0]) Shl 16, 0);
 End;
 FdRes := '';
 R := PmModal(FdFr, FdEf);
 DlgLeave;
 If (R = 1) And (FdRes <> '') Then Begin
  FN := FdRes;
  FileOpenDialog := True;
 End;
End;

{ --------------------------------------------------------------------- }
{ Commandes                                                             }
{ --------------------------------------------------------------------- }

Procedure ActOpenFile;
Var FN: String;
Begin
 FN := '';
 If FileOpenDialog('Ouvrir un profil .PRO', FN) Then Begin
  If FN <> '' Then Begin
   If LoadProfile(FN, TmpProf) Then Begin
    Profile := TmpProf;
    ApplyLoaded;
   End
   Else Dummy := PmBox('Erreur', #144'chec du chargement : ' + FN, MB_OK Or MB_ICONEXCLAMATION);
  End;
 End;
End;

Procedure ActReload;
Begin
 If Profile.FileName = '' Then Begin
  Dummy := PmBox('Recharger', 'Aucun fichier charg'#130'.', MB_OK Or MB_INFORMATION);
  Exit;
 End;
 If LoadProfile(Profile.FileName, TmpProf) Then Begin
  Profile := TmpProf;
  ApplyLoaded;
 End
 Else Dummy := PmBox('Erreur', #144'chec du rechargement : ' + Profile.FileName, MB_OK Or MB_ICONEXCLAMATION);
End;

Procedure ActDefault;
Begin
 MakeDefaultProfile(Profile);
 ApplyLoaded;
End;

Procedure ActShowInfo;
Var C: Double;
Begin
 TdClear;
 TdAdd('#' + Profile.Name);
 TdAdd('');
 If Profile.FileName <> '' Then TdAdd('Fichier : ' + Copy(Profile.FileName, 1, 60))
 Else TdAdd('Fichier : aucun (profil calcul'#130' par le programme)');
 TdAdd('Points du contour : ' + IntToStr(Profile.Count));
 TdAdd('X : de ' + RealToStr(Profile.MinX, 2) + ' ' + #133 + ' ' + RealToStr(Profile.MaxX, 2));
 TdAdd('Y : de ' + RealToStr(Profile.MinY, 2) + ' ' + #133 + ' ' + RealToStr(Profile.MaxY, 2));
 C := Profile.MaxX - Profile.MinX;
 If C > 0.001 Then
  Begin
   TdAdd('Corde : ' + RealToStr(C, 2));
   TdAdd('Hauteur du profil : ' + RealToStr((Profile.MaxY - Profile.MinY) * 100.0 / C, 1) +
         ' % de la corde');
  End
 Else TdAdd('Corde : nulle');
 TdAdd('');
 TdAdd('Angle d''attaque : ' + RealToStr(AoADeg, 1) + ' degr'#130's');
 TdAdd('Vent : ' + RealToStr(WindSpeed, 1) + ' points par pas');
 TdAdd('Particules actives : ' + IntToStr(ActiveCount) + ' sur ' + IntToStr(MAX_PARTICLES));
 TdShow('Information');
End;

{ ligne de la boite Touches : touche (colonne de 21) et description }
Procedure TdKey(K, D : String);
Begin
 While Length(K) < 21 Do K := K + ' ';
 TdAdd(K + D);
End;

Procedure ActKeys;
Begin
 TdClear;
 TdAdd('#Touches de la soufflerie');
 TdAdd('');
 TdKey('F1', 'Information sur le profil');
 TdKey('F2', 'R'#130'initialiser les particules');
 TdKey('F3', 'Recharger le fichier .PRO');
 TdKey('F5 / F6', 'D'#130'marrer / arr'#136'ter la simulation');
 TdKey('Espace', 'D'#130'marrer ou arr'#136'ter');
 TdKey('+ ou fl'#138'che droite', 'Angle d''attaque +1 degr'#130);
 TdKey('- ou fl'#138'che gauche', 'Angle d''attaque -1 degr'#130);
 TdKey('0', 'Angle d''attaque nul');
 TdKey('Pg.pr'#130'c. / Pg.suiv.', 'Vent plus fort / plus faible');
 TdKey('Ctrl+O', 'Ouvrir un profil .PRO');
 TdKey('Echap, Q, Alt+F4', 'Quitter');
 TdKey('F10, Alt+lettre', 'Barre de menus');
 TdShow('Touches');
End;

Procedure ActAbout;
Begin
 TdClear;
 TdAdd('#' + PROG_TITLE);
 TdAdd('');
 TdAdd('Soufflerie : simulation a'#130'rodynamique 2D');
 TdAdd('de profils d''aile au format .PRO.');
 TdAdd('');
 TdAdd('Particules d'#130'vi'#130'es le long du contour, tra'#140'n'#130'es,');
 TdAdd('angle d''attaque, vent, grille, corde et indicateur');
 TdAdd('de pression (visualisation, pas un calcul de');
 TdAdd('Navier-Stokes).');
 TdAdd('');
 TdAdd('Port'#130' du d'#130'p'#147't AVIONIX pour OS2-Zero');
 TdAdd('(Presentation Manager), compil'#130' par OS2PC.');
 TdAdd('https://www.gladir.com/avionix');
 TdShow('A propos de la Soufflerie');
End;

Procedure MenuInit; Forward;

Procedure ToggleView(Flag: LongInt);
Begin
 ViewFlags := ViewFlags Xor Flag;
End;

Procedure Command(Id : LongInt);
Begin
 Case Id Of
  CM_OPEN    : ActOpenFile;
  CM_DEFAULT : ActDefault;
  CM_RELOAD  : ActReload;
  CM_QUIT    : Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  CM_INFO    : ActShowInfo;
  CM_AOAUP   : SetAoA(AoADeg + 1.0);
  CM_AOADN   : SetAoA(AoADeg - 1.0);
  CM_AOA0    : SetAoA(0.0);
  CM_START   : SimRunning := True;
  CM_STOP    : SimRunning := False;
  CM_RESET   : ResetParticles;
  CM_WINDUP  : WindUp;
  CM_WINDDN  : WindDown;
  CM_VPROFILE: ToggleView(SHOW_PROFILE);
  CM_VCHORD  : ToggleView(SHOW_CHORD);
  CM_VGRID   : ToggleView(SHOW_GRID);
  CM_VPART   : ToggleView(SHOW_PARTICLES);
  CM_VTRAIL  : ToggleView(SHOW_TRAILS);
  CM_VPRESS  : ToggleView(SHOW_PRESSURE);
  CM_KEYS    : ActKeys;
  CM_ABOUT   : ActAbout;
 End;
 If OsClient <> 0 Then Begin
  { choix grises tenus a jour : PM choisit le premier article actif a
    l'ouverture d'un menu, avant WM_INITMENU }
  MenuInit;
  Redraw;
 End;
End;

{ --------------------------------------------------------------------- }
{ Barre de menus d'OS/2                                                 }
{ --------------------------------------------------------------------- }

Procedure MnB(V : LongInt);
Begin
 MenuT[MenuLen] := V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
 MnB(V And 255);
 MnB((V Shr 8) And 255);
End;

Function MnOpen : LongInt;
Begin
 MnOpen := MenuLen;
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose(H, Count : LongInt);
Begin
 WrW(LongInt(@MenuT) + H, MenuLen - H);
 WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For K := 1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

Procedure BuildMenuBar;
Var H0, H1 : LongInt;
Begin
 MenuLen := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Fichier');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir un profil .PRO...'#9'Ctrl+O');
 MnItem(MIS_TEXT, 0, CM_DEFAULT, 'Profil par ~d'#130'faut');
 MnItem(MIS_SEPARATOR, 0, 801, '');
 MnItem(MIS_TEXT, 0, CM_RELOAD, '~Recharger'#9'F3');
 MnItem(MIS_SEPARATOR, 0, 802, '');
 MnItem(MIS_TEXT, 0, CM_QUIT, '~Quitter'#9'Alt+F4');
 MnClose(H1, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, '~Profil');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_INFO, '~Information...'#9'F1');
 MnItem(MIS_SEPARATOR, 0, 803, '');
 MnItem(MIS_TEXT, 0, CM_AOAUP, 'AoA ~+1 degr'#130#9'+');
 MnItem(MIS_TEXT, 0, CM_AOADN, 'AoA ~-1 degr'#130#9'-');
 MnItem(MIS_TEXT, 0, CM_AOA0, 'AoA = ~0'#9'0');
 MnClose(H1, 5);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~Simulation');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_START, '~D'#130'marrer'#9'F5');
 MnItem(MIS_TEXT, 0, CM_STOP, '~Arr'#136'ter'#9'F6');
 MnItem(MIS_TEXT, 0, CM_RESET, '~R'#130'initialiser'#9'F2');
 MnItem(MIS_SEPARATOR, 0, 804, '');
 MnItem(MIS_TEXT, 0, CM_WINDUP, '~Vent +'#9'Pg.pr'#130'c.');
 MnItem(MIS_TEXT, 0, CM_WINDDN, 'V~ent -'#9'Pg.suiv.');
 MnClose(H1, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, '~Affichage');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_VPROFILE, '~Profil');
 MnItem(MIS_TEXT, 0, CM_VCHORD, '~Corde');
 MnItem(MIS_TEXT, 0, CM_VGRID, '~Grille');
 MnItem(MIS_TEXT, 0, CM_VPART, 'P~articules');
 MnItem(MIS_TEXT, 0, CM_VTRAIL, '~Tra'#140'n'#130'es');
 MnItem(MIS_TEXT, 0, CM_VPRESS, '~Indicateur de pression');
 MnClose(H1, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, 'A~ide');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_KEYS, '~Touches...');
 MnItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de la Soufflerie...');
 MnClose(H1, 2);
 MnClose(H0, 5);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If OsMenu = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ coches et choix grises, mis a jour a l'ouverture des menus }
Procedure MenuInit;
Begin
 MnAttr(CM_RELOAD, MIA_DISABLED, Profile.FileName = '');
 MnAttr(CM_AOA0, MIA_DISABLED, AoADeg = 0.0);
 MnAttr(CM_START, MIA_DISABLED, SimRunning);
 MnAttr(CM_STOP, MIA_DISABLED, Not SimRunning);
 MnAttr(CM_WINDUP, MIA_DISABLED, WindSpeed >= 8.0);
 MnAttr(CM_WINDDN, MIA_DISABLED, WindSpeed <= 0.5);
 MnAttr(CM_VPROFILE, MIA_CHECKED, (ViewFlags And SHOW_PROFILE) <> 0);
 MnAttr(CM_VCHORD, MIA_CHECKED, (ViewFlags And SHOW_CHORD) <> 0);
 MnAttr(CM_VGRID, MIA_CHECKED, (ViewFlags And SHOW_GRID) <> 0);
 MnAttr(CM_VPART, MIA_CHECKED, (ViewFlags And SHOW_PARTICLES) <> 0);
 MnAttr(CM_VTRAIL, MIA_CHECKED, (ViewFlags And SHOW_TRAILS) <> 0);
 MnAttr(CM_VPRESS, MIA_CHECKED, (ViewFlags And SHOW_PRESSURE) <> 0);
End;

{ --------------------------------------------------------------------- }
{ Clavier, minuterie, procedure de la fenetre                           }
{ --------------------------------------------------------------------- }

{ touches de la version DOS ; False : touche laissee a PM (Alt+lettre
  pour les menus, F10...) }
Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
 KeyChar := True;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Begin KeyChar := False; Exit; End;
 If (Fl And KC_ALT) <> 0 Then Begin KeyChar := False; Exit; End;
 If (Fl And KC_CTRL) <> 0 Then Begin
  If (Ch = 15) Or (Ch = Ord('o')) Or (Ch = Ord('O')) Then Command(CM_OPEN)
  Else KeyChar := False;
  Exit;
 End;
 If (Fl And KC_VIRTUALKEY) <> 0 Then Begin
  Case Vk Of
   VK_F1 :     Begin Command(CM_INFO); Exit; End;
   VK_F1 + 1 : Begin Command(CM_RESET); Exit; End;
   VK_F1 + 2 : Begin Command(CM_RELOAD); Exit; End;
   VK_F1 + 4 : Begin Command(CM_START); Exit; End;
   VK_F1 + 5 : Begin Command(CM_STOP); Exit; End;
   VK_PAGEUP : Begin Command(CM_WINDUP); Exit; End;
   VK_PAGEDOWN : Begin Command(CM_WINDDN); Exit; End;
   VK_LEFT :   Begin Command(CM_AOADN); Exit; End;
   VK_RIGHT :  Begin Command(CM_AOAUP); Exit; End;
   VK_ESC :    Begin Command(CM_QUIT); Exit; End;
   VK_SPACE :  Begin SimRunning := Not SimRunning; MenuInit; Redraw; Exit; End;
  End;
 End;
 If ((Fl And KC_CHAR) <> 0) And (Ch > 0) Then Begin
  Case Chr(Ch) Of
   '+', '=' : Command(CM_AOAUP);
   '-', '_' : Command(CM_AOADN);
   '0'      : Command(CM_AOA0);
   'q', 'Q' : Command(CM_QUIT);
   ' '      : Begin SimRunning := Not SimRunning; MenuInit; Redraw; End;
  Else
   KeyChar := False;
  End;
  Exit;
 End;
 KeyChar := False;
End;

{ nombre de pas de simulation a faire : un pas par 40 ms ecoulees (si
  PM livre les WM_TIMER en retard, jusqu'a 4 pas d'un coup), pour que le
  vent garde sa vitesse quelle que soit la duree du dessin }
Function DueSteps : LongInt;
Var T, N : LongInt;
Begin
 T := KTicks;
 If (LastTick = 0) Or (T < LastTick) Or (T - LastTick > 1000) Then TickAcc := TIMER_MS
 Else TickAcc := TickAcc + (T - LastTick);
 LastTick := T;
 N := TickAcc Div TIMER_MS;
 TickAcc := TickAcc Mod TIMER_MS;
 If N < 1 Then N := 0;
 If N > 4 Then N := 4;
 DueSteps := N;
End;

Procedure TimerTick;
Var N, K : LongInt;
Begin
 If InDlg > 0 Then Begin LastTick := 0; Exit; End;
 If CanShow Then Begin
  If SimRunning Then Begin
   N := DueSteps;
   If N > 0 Then Begin
    For K := 1 To N Do StepParticles;
    Redraw;
   End;
  End
  Else Begin
   LastTick := 0;
   If (Pending <> 0) Or StatusChanged Then ShowFrame;
  End;
 End
 Else If (MenuUp = 0) And SimRunning Then Begin
  { fenetre inactive : la simulation continue, l'image sera montree au
    retour ; menu ouvert : arret comme dans la version DOS }
  N := DueSteps;
  For K := 1 To N Do StepParticles;
  If N > 0 Then DrawCanvas;
  Pending := 1;
 End
 Else LastTick := 0;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    BlitCanvas(Hps);
    DrawStatus(Hps, True);
    Dummy := WinEndPaint(Hps);
   End;
  WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
  WM_CHAR :
   If KeyChar(Mp1, Mp2) Then ClientProc := 1
   Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  WM_COMMAND : Command(Lo16(Mp1));
  WM_INITMENU :
   Begin
    MenuUp := 1; MenuStale := 0;
    MenuInit;
   End;
  WM_MENUEND :
   Begin
    MenuUp := 0;
    Pending := 1;
   End;
  WM_BUTTON1DOWN :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    ClientProc := 1;
   End;
  WM_USER :
   If StatusMsg <> '' Then Begin
    Dummy := PmBox('Soufflerie', StatusMsg, MB_OK Or MB_ICONEXCLAMATION);
    StatusMsg := '';
   End;
  WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ --------------------------------------------------------------------- }
{ Essais (/TEST) : resultat sur COM1                                    }
{ --------------------------------------------------------------------- }

Function InCanvasAll : Boolean;
Var I : LongInt; Ok : Boolean;
Begin
 Ok := True;
 For I := 0 To MAX_PARTICLES - 1 Do
  If Parts[I].Active Then
   If (Parts[I].X < -1.0) Or (Parts[I].X > ScreenWidth) Or
      (Parts[I].Y < CanvasTop) Or (Parts[I].Y > CanvasBottom) Then Ok := False;
 InCanvasAll := Ok;
End;

{ --------------------------------------------------------------------- }
{ Repertoire des exemples (profils .PRO) : C:\SOUFFLE, sur le lecteur du programme.
  Les exemples ne sont plus a la racine du disque : lance sans fichier
  (bureau), le programme se place dans ce repertoire, et la boite Ouvrir
  montre directement ses fichiers ; en mode /TEST ou en ligne de
  commande, un nom de fichier relatif absent du repertoire courant est
  cherche dans ce repertoire (SmpFile).                                 }
{ --------------------------------------------------------------------- }
Function SmpDir : String;
Var S : String;
Begin
 S := ParamStr(0);
 If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
 SmpDir := S + '\SOUFFLE';
End;

Function SmpFile(N : String) : String;
Var F : File;
Begin
 SmpFile := N;
 If (N = '') Or (Pos('\', N) > 0) Or (Pos('/', N) > 0) Or (Pos(':', N) > 0) Then Exit;
 Assign(F, N);
 Reset(F, 1);
 If IOResult = 0 Then Close(F) Else SmpFile := SmpDir + '\' + N;
End;

Procedure SmpGo;
Begin
 ChDir(SmpDir);
 If IOResult <> 0 Then ;
End;

Procedure RunTests(FN : String);
Var
 Ok, Tot, K, N, Near, Inside, I : LongInt;
 Good : Boolean;
 X, Y : Double;
 Tx, Ty, D : Double;
Begin
 Ok := 0; Tot := 0;
 RndSeed := 2026;
 Log('SOUFFLE : essais de la soufflerie (' + PROG_TITLE + ')');

 { 1 : profil par defaut (NACA 0012) : 65 points, bornes 0..100 et -6..6 }
 Inc(Tot);
 MakeDefaultProfile(Profile);
 Log('SOUFFLE : TEST1 profil ' + Profile.Name + ' points ' + IntToStr(Profile.Count) +
     ' X ' + RealToStr(Profile.MinX, 2) + '..' + RealToStr(Profile.MaxX, 2) +
     ' Y ' + RealToStr(Profile.MinY, 2) + '..' + RealToStr(Profile.MaxY, 2) +
     ' ymax ' + RealToStr(Profile.Pts[9].Y, 3));
 If (Profile.Count = 65) And Profile.Loaded And (Abs(Profile.Pts[64].X) < 0.001) And
    (Profile.Pts[32].X = 100.0) And (Profile.Pts[9].Y > 5.0) And (Profile.Pts[9].Y < 6.1) Then Inc(Ok);

 { 2 : analyse des nombres }
 Inc(Tot);
 Good := ParseXY('  12.5'#9'-3,25 ', X, Y) And (Abs(X - 12.5) < 1.0E-9) And (Abs(Y + 3.25) < 1.0E-9);
 Good := Good And ParseXY('1.5e1 -2E-1', X, Y) And (Abs(X - 15.0) < 1.0E-9) And (Abs(Y + 0.2) < 1.0E-9);
 Good := Good And Not ParseXY('1e400 2', X, Y);
 Good := Good And Not ParseXY('abc 2', X, Y);
 Good := Good And Not ParseXY('5', X, Y);
 Good := Good And Not ParseXY('99999999999 1', X, Y);
 If Good Then Log('SOUFFLE : TEST2 analyse des nombres correcte')
 Else Log('SOUFFLE : TEST2 analyse des nombres FAUSSE');
 If Good Then Inc(Ok);

 { 3 : lecture d'un fichier .PRO }
 Inc(Tot);
 If FN = '' Then FN := 'EPP168.PRO';
 If LoadProfile(SmpFile(FN), TmpProf) Then Begin
  Log('SOUFFLE : TEST3 fichier ' + FN + ' nom "' + TmpProf.Name + '" points ' + IntToStr(TmpProf.Count) +
      ' X ' + RealToStr(TmpProf.MinX, 2) + '..' + RealToStr(TmpProf.MaxX, 2) +
      ' Y ' + RealToStr(TmpProf.MinY, 2) + '..' + RealToStr(TmpProf.MaxY, 2));
  Good := (TmpProf.Count >= 3) And (TmpProf.MaxX > TmpProf.MinX);
  { EPP168.PRO du depot AVIONIX : 61 points, Y de -6.22 a 6.22 }
  If UpStr(FN) = 'EPP168.PRO' Then
   Good := Good And (TmpProf.Count = 61) And (TmpProf.Name = 'EPPLER 168') And
           (Abs(TmpProf.MinY + 6.22) < 0.001) And (Abs(TmpProf.MaxY - 6.22) < 0.001);
  If Good Then Begin
   Inc(Ok);
   Profile := TmpProf;
  End;
 End
 Else Log('SOUFFLE : TEST3 fichier ' + FN + ' illisible');

 { 4 : fichier absent : refuse, le profil en cours reste }
 Inc(Tot);
 N := Profile.Count;
 Good := Not LoadProfile('ABSENT.PRO', TmpProf);
 Log('SOUFFLE : TEST4 fichier absent refuse ' + IntToStr(Ord(Good)) + ', profil garde ' + IntToStr(Profile.Count));
 If Good And (Profile.Count = N) Then Inc(Ok);

 { 5 : placement et rotation (AoA 4) : polygone dans la veine, corde de
   300 points }
 Inc(Tot);
 AoADeg := 4.0; WindSpeed := 2.5;
 ApplyLoaded;
 Log('SOUFFLE : TEST5 polygone ' + IntToStr(PolyN) + ' points, boite X ' + IntToStr(PMinX) + '..' +
     IntToStr(PMaxX) + ' Y ' + IntToStr(PMinY) + '..' + IntToStr(PMaxY) + ' corde ' + IntToStr(ChordPixels) +
     ' centre ' + IntToStr(OriginX) + ',' + IntToStr(OriginY));
 If (PolyN = Profile.Count) And (ChordPixels = 300) And (PMinX >= 160) And (PMaxX <= 480) And
    (PMaxX - PMinX >= 290) And (PMinY > 0) And (PMaxY < CVH) Then Inc(Ok);

 { 6 : point dans le polygone et distance au contour }
 Inc(Tot);
 D := NearestEdge(OriginX, OriginY - 100, Tx, Ty);
 Good := PointInPoly(OriginX, OriginY) And Not PointInPoly(OriginX, OriginY - 100) And
         Not PointInPoly(10, 10) And (D > 60.0) And (D < 100.0) And (Abs(Tx * Tx + Ty * Ty - 1.0) < 0.001);
 Log('SOUFFLE : TEST6 centre dedans ' + IntToStr(Ord(PointInPoly(OriginX, OriginY))) +
     ', distance a 100 points au-dessus ' + RealToStr(D, 1));
 If Good Then Inc(Ok);

 { 7 : 400 pas de simulation : particules actives, dans la veine, deviees }
 Inc(Tot);
 ResetParticles;
 For K := 1 To 400 Do StepParticles;
 Near := 0; Inside := 0;
 For I := 0 To MAX_PARTICLES - 1 Do
  If Parts[I].Active Then Begin
   If (Parts[I].X > PMinX) And (Parts[I].X < PMaxX) And
      (NearestEdge(Parts[I].X, Parts[I].Y, Tx, Ty) < 18.0) Then Inc(Near);
   If PointInPoly(Parts[I].X, Parts[I].Y) Then Inc(Inside);
  End;
 N := ActiveCount;
 Log('SOUFFLE : TEST7 pas ' + IntToStr(StepCount) + ', particules actives ' + IntToStr(N) + '/' +
     IntToStr(MAX_PARTICLES) + ', pres du profil ' + IntToStr(Near) + ', dans le profil ' + IntToStr(Inside) +
     ', dans la veine ' + IntToStr(Ord(InCanvasAll)));
 If (N >= 150) And InCanvasAll And (Near > 0) Then Inc(Ok);

 { 8 : dessin de l'image (profil rempli, trainees) }
 Inc(Tot);
 ViewFlags := SHOW_PROFILE Or SHOW_CHORD Or SHOW_PARTICLES Or SHOW_TRAILS Or SHOW_GRID Or SHOW_PRESSURE;
 DrawCanvas;
 N := 0;
 For I := 0 To CVW * CVH - 1 Do If Fb[I] <> C_BLACK Then Inc(N);
 K := Fb[(CVH - 1 - OriginY) * CVW + OriginX];
 Log('SOUFFLE : TEST8 points dessines ' + IntToStr(N) + ', couleur au centre du profil ' + IntToStr(K));
 If (N > 5000) And ((K = C_DGRAY) Or (K = C_YELLOW) Or (K = C_LCYAN) Or (K = C_CYAN) Or (K = C_BLUE) Or
    (K = C_WHITE)) Then Inc(Ok);

 { 9 : angle d'attaque et vent (bornes de la version DOS) }
 Inc(Tot);
 SetAoA(AoADeg + 1.0); SetAoA(AoADeg + 1.0); SetAoA(AoADeg - 1.0);
 X := AoADeg;
 SetAoA(0.0);
 For K := 1 To 30 Do WindUp;
 Y := WindSpeed;
 For K := 1 To 30 Do WindDown;
 Log('SOUFFLE : TEST9 AoA ' + RealToStr(X, 1) + ' puis ' + RealToStr(AoADeg, 1) + ', vent max ' +
     RealToStr(Y, 1) + ' min ' + RealToStr(WindSpeed, 1));
 If (Abs(X - 5.0) < 0.001) And (AoADeg = 0.0) And (Y = 8.0) And (WindSpeed = 0.5) Then Inc(Ok);

 { 10 : tous les angles de -90 a 90 et vent max : aucun debordement }
 Inc(Tot);
 WindSpeed := 8.0;
 K := -90;
 While K <= 90 Do Begin
  SetAoA(K);
  For N := 1 To 20 Do StepParticles;
  K := K + 15;
 End;
 Log('SOUFFLE : TEST10 angles -90..90, particules actives ' + IntToStr(ActiveCount) + ', dans la veine ' +
     IntToStr(Ord(InCanvasAll)));
 If InCanvasAll Then Inc(Ok);

 Log('SOUFFLE : ' + IntToStr(Ok) + '/' + IntToStr(Tot) + ' essais reussis');
End;

{ --------------------------------------------------------------------- }
{ Programme principal                                                   }
{ --------------------------------------------------------------------- }

Var
 Fl, Fw, Fh, Sw, Sh, X, Y, K : LongInt;
 Rc : Array[0..3] Of LongInt;
 Dt : Array[0..15] Of Byte;
 P1, FN, TestFN : String;

BEGIN
 P1 := UpStr(ParamStr(1));
 If (P1 = '/?') Or (P1 = '--HELP') Or (P1 = '-H') Or (P1 = '/H') Then Begin
  WriteLn('SOUFFLE - Cette commande permet de lancer un simulateur de ',
          'soufflerie en a'+#130+'rodynamique 2D.');
  WriteLn;
  WriteLn('Syntaxe : SOUFFLE [fichier.PRO]');
  WriteLn('          SOUFFLE /TEST [fichier.PRO]');
  WriteLn;
  WriteLn(' fichier.PRO  Fichier de profil de soufflerie (optionnel)');
  WriteLn(' /TEST        Essais automatiques, r'#130'sultat sur COM1');
  Halt;
 End;

 { valeurs initiales de la version DOS }
 ScreenWidth  := CVW;
 CanvasTop    := 0;
 CanvasBottom := CVH - 1;
 AoADeg     := 4.0;
 WindSpeed  := 2.5;
 ViewFlags  := SHOW_PROFILE Or SHOW_CHORD Or SHOW_PARTICLES Or SHOW_TRAILS;
 SimRunning := True;
 StatusMsg  := '';
 StepCount  := 0;
 OsHab := 0; OsFrame := 0; OsClient := 0; OsMenu := 0;
 InDlg := 0; MenuUp := 0; MenuStale := 0; Pending := 1; TimerOn := 0;
 LastTick := 0; TickAcc := 0;
 PmLevel := 0; PmTopFr := 0; TdClsDone := False; FdClsDone := False;
 FdDir := ''; FdMask := ''; FdShowAll := False; CurTitle := '';
 For K := 0 To 3 Do StF[K] := '';
 FillChar(Dt, SizeOf(Dt), 0);
 Dummy := DosGetDateTime(LongInt(@Dt));
 RndSeed := Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + Dt[3] * 7919 + 1;

 TestMode := False; FN := ''; TestFN := '';
 For K := 1 To ParamCount Do Begin
  If UpStr(ParamStr(K)) = '/TEST' Then TestMode := True
  Else If FN = '' Then FN := ParamStr(K);
 End;
 InitBmi;
 If TestMode Then Begin
  RunTests(FN);
  Halt(0);
 End;

 { Lance sans fichier : la boite Ouvrir montre C:\SOUFFLE. }
 If FN = '' Then SmpGo Else FN := SmpFile(FN);

 { Chargement initial : argument de ligne de commande s'il existe. }
 Profile.Loaded := False;
 Profile.FileName := '';
 If FN <> '' Then Begin
  If LoadProfile(FN, TmpProf) Then Profile := TmpProf
  Else Begin
   MakeDefaultProfile(Profile);
   StatusMsg := #144'chec : ' + FN;
  End;
 End
 Else
  MakeDefaultProfile(Profile);

 ComputePlacement;
 ComputePolygon;
 ResetParticles;
 DrawCanvas;

 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ('SOUFFLE'), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('SOUFFLE'),
   OsZ2('Soufflerie'), 0, 0, 0, LongInt(@OsClient));
 BuildMenuBar;
 MenuInit;
 SetTitle;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := CLW; Rc[3] := CLH;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
 If X < 0 Then X := 0;
 If Y < 0 Then Y := Sh - Fh;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, Fw, Fh,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
 TimerOn := 1;
 If StatusMsg <> '' Then Dummy := WinPostMsg(OsClient, WM_USER, 0, 0);
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 If TimerOn <> 0 Then Dummy := WinStopTimer(OsHab, OsClient, 1);
 Dummy := WinDestroyWindow(OsFrame);
END.
