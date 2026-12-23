{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: WEBCAM - Camera : apercu, formats, reglages, informations
                et essai des cameras USB (classe video UVC : Anker
                PowerConf C200 et autres webcams) par le pilote CAMERA.DLL
                (dossier Multimedia du bureau).
}

{ WEBCAM [/TEST [/CON]]

  Camera sert a voir l'image de la camera USB en service, a choisir son
  format, a regler l'image et a savoir ce qu'est la camera. La fenetre
  (Presentation Manager, apparence d'OS/2 Warp 3) a cinq vues, choisies
  par les onglets du haut, le menu Affichage ou la touche Tab :

  - Apercu : l'image de la camera (ajustee a 480 x 360 en gardant ses
    proportions) et, a droite, la camera, l'etat du flux, la cadence
    demandee, les images recues et affichees par seconde, le debit, les
    images jetees, la duree du decodage ; boutons Demarrer / Arreter,
    Photo et Rechercher ;
  - Formats : tous les formats de la camera (MJPEG, YUY2, NV12, H.264...)
    avec leur taille d'image, leurs cadences et la taille maximale d'une
    image ; Haut / Bas choisit, Gauche / Droite choisit la cadence,
    Entree ou un double clic demarre le format choisi ;
  - Reglages : les commandes de l'image que la camera annonce
    (luminosite, contraste, teinte, saturation, nettete, gamma, balance
    des blancs, contre-jour, gain, frequence du secteur, exposition, mise
    au point, zoom) : glissiere, boutons -, + et valeur par defaut ;
    chaque changement est envoye a la camera (SET_CUR) puis relu ;
  - Informations : fabricant, produit, numero de serie, VID/PID, vitesse
    USB, controleur, port, version UVC, horloge, interfaces, terminal
    camera et unite de traitement, reglages de bande passante, flux en
    cours (structure PROBE/COMMIT), compteurs du pilote et du flux USB,
    decodage, puis le descripteur de configuration decode et en
    hexadecimal ;
  - Test : un essai complet (pilote, detection, descripteurs, commandes,
    puis quelques secondes de flux dans chaque genre de format) avec un
    compte rendu ligne par ligne et l'image en petit.

  Menus : Fichier (Enregistrer la photo BMP, l'image JPEG, le rapport
  C:\CAMERA.TXT, Quitter), Camera (camera 1 a 4, Demarrer/Arreter, format
  suivant et precedent, valeurs par defaut des reglages, rechercher les
  cameras), Affichage (les cinq vues), Aide.

  Fonctionnement
  --------------
  - CAMERA.DLL est chargee a la demande (DosLoadModule) : sans elle, la
    fenetre s'ouvre et dit ce qui manque. La DLL ne touche pas le
    materiel : la pile USB est dans GAMEPAD.DLL.
  - Un fil de calcul (DosCreateThread) recueille le flux (CamPoll), copie
    la derniere image complete (CamGetFrame) et la decode en BGR 24 bits
    dans l'un de deux tampons (le fil de la fenetre affiche l'autre) :
    MJPEG par le decodeur JPEG ci-dessous (entier, sans virgule
    flottante, reduit 1/2, 1/4 ou 1/8 pour ne pas depasser 640 points de
    large), YUY2 et NV12 par conversion directe. Les fils de PM ne sont
    pas preemptes : le decodeur appelle JpgYield a chaque rangee de MCU ;
    toutes les 12 ms environ, JpgYield vide le flux USB (CamPoll) et cede
    le processeur (DosSleep 0). Le fil de la fenetre affiche la nouvelle
    image a sa minuterie (40 ms) par GpiDrawBits avec mise a l'echelle.
  - Le reste de la fenetre est dessine dans une image en memoire (16
    couleurs) dont seules les parties changees sont recopiees.
  - Photo : le fil de calcul decode l'image en taille reelle et l'ecrit
    en BMP 24 bits (C:\PHOTOnnn.BMP) ; en MJPEG, l'image JPEG brute peut
    aussi etre ecrite (C:\PHOTOnnn.JPG), avec les tables de Huffman de la
    norme ajoutees si la camera les omet (format "AVI1").
  - Les cameras sont recherchees toutes les 2 secondes (CamScan) : une
    camera branchee apparait, une camera debranchee arrete le flux.

  /TEST : sans fenetre, l'essai complet est fait et ecrit sur COM1 avec
  la fiche de la camera ; /TEST /CON : sur la sortie standard. }

Program Webcam;

{$R-,S-,I-}
{ Optimiseur d OS2PC : variables locales et parametres de 32 bits dans
  ESI, EDI ou EBX, optimisations a lucarne (voir OS2PC.PAS, RvFlush) }
{$OPTIMIZATION REGVAR,PEEPHOLE}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PLong = ^LongInt;

Const
  { zone cliente et image en memoire }
  CW = 632; CH = 420;
  BW = 632; BH = 420;
  TopH = 26;
  StatY = 400;
  MaxLines = 900;
  MaxTL = 120;

  { video : apercu (vue 0) et petite image de la vue Test }
  AVX = 6; AVY = 32; AVW = 480; AVH = 360;
  TVX = 426; TVY = 62; TVW = 200; TVH = 150;
  PrvMaxW = 640; PrvMaxH = 720;
  BgrSz = 640 * 720 * 3;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_QUERY = $10; MB_ICONEXCLAMATION = $20; MB_ICONINFO = $30;
  MB_MOVEABLE = $4000; MBID_OK = 1;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;

  { commandes }
  cmPhoto = 100; cmPhotoJpg = 101; cmSave = 102; cmQuit = 103;
  cmCam0 = 110; cmScan = 115; cmRun = 116; cmNextFmt = 117; cmPrevFmt = 118; cmDefaults = 119;
  cmView0 = 120;
  cmHelp = 130; cmCompat = 131; cmAbout = 132;

  TM_UI = 1;
  UiMs = 40;

  { genres de format (CAMERA.DLL) }
  FT_MJPEG = 1; FT_YUY2 = 2; FT_NV12 = 3; FT_RAW = 4; FT_FRAME = 5;

  { couleurs : les 16 du VGA (indices de la palette de l'image) }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);

  NViews = 5;
  ViewName : Array[0..4] Of String[14] = ('Aper'#135'u', 'Formats', 'R'#130'glages', 'Informations', 'Test');

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Lvl, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  BigBuf : Array[0..3071] Of Byte;
  BigLen : LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;

  { image en memoire (8 bits par point, palette des 16 couleurs du VGA) }
  Fb, Prev : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  VBmi : Array[0..15] Of Byte;
  PrevOk : Boolean;

  { CAMERA.DLL }
  DllH, DllState, OpenRc : LongInt;      { DllState : 0 absente, 1 incomplete, 2 prete }
  DllMissing : String[40];
  FOpen, FClose, FScan, FCount, FInfo, FModeCount, FMode, FAltCount, FAlt : LongInt;
  FStart, FStop, FPoll, FGetFrame, FStats, FCtlCount, FCtlInfo, FCtlSet, FDesc : LongInt;

  { cameras }
  NCams, CurCam, CurHdl, ScanSig : LongInt;
  CInfo : Array[0..127] Of LongInt;      { fiche de CamInfo (512 octets) }
  CInfoRc : LongInt;
  NModes, NAlts : LongInt;
  ModeI : Array[0..63, 0..15] Of LongInt;
  AltI : Array[0..15, 0..7] Of LongInt;
  DescBuf : Array[0..16383] Of Byte;
  DescLen : LongInt;
  CStat : Array[0..31] Of LongInt;
  CtlI : Array[0..15, 0..15] Of LongInt;
  CtlLoaded : Boolean;
  SelMode, SelIv : LongInt;

  { flux }
  Running : Boolean;
  RunMode, RunIv, RunErr, StartT : LongInt;

  { fil de calcul : variables partagees (les fils de PM ne sont pas
    preemptes : rien ne change entre deux appels a DosSleep) }
  WkTid, WkQuit, WkDone, WkCam, WkRun, WkGen, WkErr, WkDecode : LongInt;
  ThreadOk : Boolean;
  RawBuf, RawCap, RawLen, RawFmt, RawW, RawH, RawFour, RawNum, RawFrames : LongInt;
  FrI : Array[0..7] Of LongInt;
  BgrBuf, BgrW, BgrH : Array[0..1] Of LongInt;
  Front, FrameSeq, ShownSeq : LongInt;
  DecOk, DecPart, DecErr, DecSkip, DecMs, DecFps10, DecN0, DecT0, YieldT : LongInt;
  PhotoReq, PhotoRc, PhotoDone : LongInt;
  PhotoName : String[20];
  LastVX, LastVY, LastVW, LastVH : LongInt;

  { fenetre }
  View, TopLine, NLines, SelLine, ModeL0 : LongInt;
  TAX1, TAY1, TAX2, TAY2, TARows, TACols : LongInt;
  Lines : Array[0..MaxLines - 1] Of String[90];
  Dirty, TimerOn : Boolean;
  InDlg, LastStatT, LastScanT, LastInfoT : LongInt;

  { essai }
  TestStep, TestIdx, TestN, TestT0, TestD0, TestE0, TestF0, TestFail, TestWasMode : LongInt;
  TestModes : Array[0..3] Of LongInt;
  TestWasRun, TestMode, ToCon : Boolean;
  TLines : Array[0..MaxTL - 1] Of String[90];
  NTL : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@ZBuf), S);
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Begin
  PutZ(LongInt(@ZBuf2), S);
  Z2 := LongInt(@ZBuf2);
End;

{ chaine ASCIIZ a l'adresse A (au plus N caracteres) }
Function ZStr(A, N : LongInt) : String;
Var S : String; P : PBytes; K : LongInt;
Begin
  S := '';
  P := Pointer(A);
  K := 0;
  While (K < N) And (K < 250) And (P^[K] <> 0) Do
  Begin
    If P^[K] >= 32 Then S := S + Chr(P^[K]) Else S := S + '.';
    Inc(K);
  End;
  ZStr := S;
End;

Procedure BigAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BigLen < SizeOf(BigBuf) - 2 Then
    Begin
      BigBuf[BigLen] := Ord(S[K]);
      Inc(BigLen);
    End;
  BigBuf[BigLen] := 0;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure WrL(A, V : LongInt); Register;
Begin
  PLong(A)^ := V;
End;

Function RdL(A : LongInt) : LongInt; Register;
Begin
  RdL := PLong(A)^;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function LPad(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  LPad := S;
End;

Function RPad(S : String; N : Integer) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  RPad := S;
End;

Function HexN(V, N : LongInt) : String;
Const Dg : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do S := S + Dg[((V Shr (K * 4)) And 15) + 1];
  HexN := S;
End;

Function Hex2(V : LongInt) : String;
Begin
  Hex2 := HexN(V, 2);
End;

Function Hex4(V : LongInt) : String;
Begin
  Hex4 := HexN(V, 4);
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexN(V, 8);
End;

{ version BCD (0150h -> 1.50) }
Function Bcd(V : LongInt) : String;
Var S : String;
Begin
  S := HexN((V Shr 8) And 255, 2);
  If S[1] = '0' Then S := Copy(S, 2, 1);
  Bcd := S + '.' + HexN(V And 255, 2);
End;

{ valeur x 10 -> "29,9" }
Function Dec10(V : LongInt) : String;
Begin
  If V < 0 Then V := 0;
  Dec10 := IStr(V Div 10) + ',' + IStr(V Mod 10);
End;

{ intervalle (unites de 100 ns) -> images par seconde x 10 }
Function IvFps10(Iv : LongInt) : LongInt;
Begin
  If Iv <= 0 Then IvFps10 := 0 Else IvFps10 := (100000000 + Iv Div 2) Div Iv;
End;

{ cadence en texte : "30" ou "7,5" }
Function IvTxt(Iv : LongInt) : String;
Var F : LongInt;
Begin
  F := IvFps10(Iv);
  If F Mod 10 = 0 Then IvTxt := IStr(F Div 10) Else IvTxt := Dec10(F);
End;

Function MsNow : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsNow := T;
End;

Function OuiNon(B : Boolean) : String;
Begin
  If B Then OuiNon := 'oui' Else OuiNon := 'non';
End;

Function FileExists(S : String) : Boolean;
Var Info : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@Info), 64) = 0;
End;

{ COM1 (mode /TEST) }
Procedure ComOut(S : String);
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

Function FourStr(V : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  For K := 0 To 3 Do
  Begin
    C := (V Shr (K * 8)) And 255;
    If (C > 32) And (C < 127) Then S := S + Chr(C);
  End;
  If S = '' Then S := '?';
  FourStr := S;
End;

Function FmtName(F, Four : LongInt) : String;
Begin
  Case F Of
    FT_MJPEG : FmtName := 'MJPEG';
    FT_YUY2 : FmtName := 'YUY2';
    FT_NV12 : FmtName := 'NV12';
  Else
    FmtName := FourStr(Four);
  End;
End;

Function Decodable(F : LongInt) : Boolean;
Begin
  Decodable := (F = FT_MJPEG) Or (F = FT_YUY2) Or (F = FT_NV12);
End;

Function HostTypeName(T : LongInt) : String;
Begin
  Case T Of
    1 : HostTypeName := 'UHCI';
    2 : HostTypeName := 'OHCI';
    3 : HostTypeName := 'EHCI';
    4 : HostTypeName := 'xHCI';
  Else
    HostTypeName := 'type ' + IStr(T);
  End;
End;

Function SpeedName(V : LongInt) : String;
Begin
  Case V Of
    0 : SpeedName := 'basse vitesse (1,5 Mb/s)';
    1 : SpeedName := 'pleine vitesse (12 Mb/s)';
    2 : SpeedName := 'haute vitesse (480 Mb/s)';
    3 : SpeedName := 'super vitesse (5 Gb/s)';
  Else
    SpeedName := 'vitesse ' + IStr(V);
  End;
End;

Function SpeedShort(V : LongInt) : String;
Begin
  Case V Of
    0 : SpeedShort := 'basse';
    1 : SpeedShort := 'pleine';
    2 : SpeedShort := 'haute';
    3 : SpeedShort := 'super';
  Else
    SpeedShort := '?';
  End;
End;

Function ErrName(R : LongInt) : String;
Begin
  Case R Of
    -5 : ErrName := 'transfert non pris en charge par le contr'#147'leur USB';
    -6 : ErrName := 'cam'#130'ra d'#130'branch'#130'e';
    -7 : ErrName := 'm'#130'moire insuffisante';
    -8 : ErrName := 'param'#138'tre invalide';
    -9 : ErrName := 'pilote occup'#130;
    -20 : ErrName := 'cam'#130'ra introuvable';
    -21 : ErrName := 'la cam'#130'ra refuse ce format (PROBE/COMMIT)';
    -22 : ErrName := 'bande passante USB insuffisante';
    -23 : ErrName := 'ouverture du flux USB impossible';
    -24 : ErrName := 'flux arr'#136't'#130;
  Else
    ErrName := 'erreur ' + IStr(R);
  End;
End;

{ ==================================================================== }
{ CAMERA.DLL (chargee a la demande)                                      }
{ ==================================================================== }

{ appel d'une exportation de la DLL : 4 parametres au plus (les
  parametres en trop ne sont pas lus ; la pile est remise par ESP) }
Function CC(F, P1, P2, P3, P4 : LongInt) : LongInt;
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
  CC := R;
End;

Function GetFn(N : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(DllH, 0, Z(N), LongInt(@F)) <> 0 Then F := 0;
  If (F = 0) And (DllMissing = '') Then DllMissing := N;
  GetFn := F;
End;

Procedure LoadDll;
Var Fail : Array[0..63] Of Byte;
Begin
  DllState := 0; DllH := 0; DllMissing := ''; OpenRc := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('CAMERA'), LongInt(@DllH)) <> 0 Then
  Begin
    DllH := 0;
    Exit;
  End;
  FOpen := GetFn('CAMOPEN');
  FClose := GetFn('CAMCLOSE');
  FScan := GetFn('CAMSCAN');
  FCount := GetFn('CAMCOUNT');
  FInfo := GetFn('CAMINFO');
  FModeCount := GetFn('CAMMODECOUNT');
  FMode := GetFn('CAMMODE');
  FAltCount := GetFn('CAMALTCOUNT');
  FAlt := GetFn('CAMALT');
  FStart := GetFn('CAMSTART');
  FStop := GetFn('CAMSTOP');
  FPoll := GetFn('CAMPOLL');
  FGetFrame := GetFn('CAMGETFRAME');
  FStats := GetFn('CAMSTATS');
  FCtlCount := GetFn('CAMCTLCOUNT');
  FCtlInfo := GetFn('CAMCTLINFO');
  FCtlSet := GetFn('CAMCTLSET');
  FDesc := GetFn('CAMDESC');
  If DllMissing <> '' Then DllState := 1 Else DllState := 2;
End;

Function CamReady : Boolean;
Begin
  CamReady := (DllState = 2) And (OpenRc >= 0);
End;

Procedure CamStartup;
Begin
  OpenRc := 0;
  If DllState = 2 Then OpenRc := CC(FOpen, 0, 0, 0, 0);
End;

{ cede le processeur pendant un long decodage (appele par le decodeur a
  chaque rangee de MCU) et vide le flux USB pour ne pas perdre de paquets }
Procedure JpgYield;
Var T : LongInt;
Begin
  T := MsNow;
  If (T - YieldT < 12) And (T >= YieldT) Then Exit;
  If (WkRun <> 0) And (WkCam >= 0) Then Dummy := CC(FPoll, WkCam, 0, 0, 0);
  Dummy := DosSleep(0);
  YieldT := MsNow;
End;

{ ==== JPEG : debut ==== }

{ ------------------------------------------------------------------------
  Decodeur JPEG de base (ISO 10918-1, processus sequentiel DCT, Huffman,
  8 bits) pour les trames MJPEG des cameras USB (UVC).

  Interface (tous les parametres sont des LongInt ; les adresses aussi) :

    Procedure JpgInitTables;
      Calcule les tables (saturation, YCbCr -> RGB, Huffman par defaut a la
      premiere trame). A appeler une fois au chargement de la DLL ; les
      fonctions ci-dessous l'appellent elles-memes si on l'a oubliee.

    Function JpgInfo(Src, Len : LongInt; Var W, H, Comp, Samp : LongInt)
      : LongInt;
      Lit les en-tetes jusqu'au SOF. W, H : dimensions ; Comp : 1 (gris)
      ou 3 (YCbCr) ; Samp : facteurs de la luminance (H shl 4) Or V, soit
      $11 = 4:4:4 (ou gris), $21 = 4:2:2, $22 = 4:2:0, $12 = 4:4:0.
      Resultat 0 ou un code d'erreur JPG_ERR_* (<0). Pour un JPEG
      progressif ou arithmetique, W, H, Comp sont remplis et le resultat
      est JPG_ERR_UNSUP.

    Function JpgDecode(Src, Len, Dst, Stride, MaxW, MaxH, Scale, Flags
      : LongInt) : LongInt;
      Decode la trame Src (Len octets) dans Dst en BGR 24 bits (octets B,
      G, R ; Stride octets par ligne). Scale = 1, 2, 4 ou 8 : image reduite
      d'autant (IDCT 8x8, 4x4, 2x2 ou DC seul) ; l'image produite fait
      ((W+Scale-1) div Scale) x ((H+Scale-1) div Scale) points, coupee a
      MaxW x MaxH et a Stride div 3 points par ligne : rien n'est jamais
      ecrit hors de ce rectangle. Flags bit 0 (JPG_FL_BOTTOMUP) : lignes de
      bas en haut (la premiere ligne de l'image va dans la derniere ligne
      du rectangle, comme les bitmaps de GpiDrawBits).
      Resultat : 0 = image complete ; >0 = image partielle (trame tronquee
      ou corrompue), nombre de MCU decodes et dessines ; <0 = erreur
      JPG_ERR_*, rien d'utile n'a ete dessine.

    Procedure Yuy2ToBgr(Src, W, H, SrcStride, Dst, DstStride, Scale,
      Flags : LongInt);
      Trame YUYV 4:2:2 (Y0 U Y1 V) -> BGR 24 bits ; W est arrondi au pair.
    Procedure Nv12ToBgr(Src, W, H, Dst, DstStride, Scale, Flags : LongInt);
      Trame NV12 (plan Y de W x H octets puis plan UV entrelace de
      W x H/2 octets) -> BGR 24 bits ; W et H sont arrondis au pair.
      Ces deux formats viennent de la video (BT.601, Y de 16 a 235) ;
      Scale et Flags comme pour JpgDecode (sous-echantillonnage simple),
      l'appelant fournit un Dst de ((H+Scale-1) div Scale) lignes.

  Fonctionnement :

  - En-tetes : SOI, puis segments jusqu'au SOS. SOF0 et SOF1 (8 bits, 1 ou
    3 composantes, facteurs 1 ou 2) sont acceptes ; SOF2 (progressif),
    SOF3 (sans perte), les SOF arithmetiques et DAC renvoient
    JPG_ERR_UNSUP. DQT (8 ou 16 bits), DHT, DRI ; APPn et COM sont sautes.
    Chaque lecture est bornee par la longueur du segment, elle-meme bornee
    par Len.
  - Huffman : 8 tables (DC 0..3, AC 0..3). Une table dont le segment DHT
    manque dans la trame (format "AVI1" des webcams) est remplacee par la
    table par defaut de la norme (annexe K.3). Une DHT identique a celle de
    la trame precedente n'est pas reconstruite (comparaison des octets).
    Decodage par table de 9 bits (longueur + symbole), puis recherche par
    longueur (codes de 10 a 16 bits). Pour les AC, une seconde table de 9
    bits donne directement saut + valeur + nombre de bits pour les codes
    courts suivis de leur valeur (cas le plus frequent).
  - Lecture des bits : tampon de 32 bits cadre a gauche (JpgBB) rempli par
    octets ; FF00 donne FF ; un marqueur (FF suivi d'autre chose que 00)
    ou la fin des donnees arretent la lecture et fournissent des zeros
    "fictifs" (JpgBF les compte) : apres chaque MCU, si des bits fictifs
    ont ete consommes, les donnees etaient tronquees ou corrompues et le
    MCU n'est pas dessine.
  - Redemarrage (DRI / RSTn) : a la fin de chaque intervalle, on cherche le
    marqueur RSTn suivant (en sautant les octets parasites). Si son numero
    ne suit pas, des intervalles ont ete perdus (paquets USB manquants) :
    on les saute et on reprend au bon MCU. Une erreur dans un intervalle
    fait de meme. Sans DRI, une erreur arrete le decodage (image
    partielle).
  - IDCT : entiere, celle de la bibliotheque de l'IJG ("jidctint", LLM,
    13 bits de constantes, 2 bits de plus au premier passage), sans
    multiplication pour les colonnes et lignes nulles ; les blocs reduits
    a leur seul coefficient DC (tres frequents) sont remplis directement.
    Reductions : 4x4 et 2x2 de "jidctred" (IJG), DC seul pour 1/8.
    Le decalage arithmetique vers la droite (shr est logique) se fait en
    ajoutant un biais de 2^30 avant shr ; le resultat final est masque sur
    10 bits puis sature par une table : meme des coefficients absurdes ne
    peuvent pas faire sortir un index de sa table.
  - Couleur : formules JFIF de l'IJG en entiers (tables de 256 entrees
    precalculees, saturation par table JpgClip de 2048 entrees centree sur
    1024). Chrominance sous-echantillonnee : repetition du point (pas de
    lissage). Sortie directe dans Dst, MCU par MCU.
  - Limites : 1 ou 3 composantes, une seule passe entrelacee, facteurs
    d'echantillonnage 1 ou 2, precision 8 bits, valeurs de quantification
    ramenees a 2047 au plus, DNL non gere (hauteur 0 refusee).
  ------------------------------------------------------------------------ }

Const
  JPG_OK          =  0;
  JPG_ERR_PARAM   = -1;  { parametre invalide }
  JPG_ERR_NOJPEG  = -2;  { pas de SOI : pas un JPEG }
  JPG_ERR_TRUNC   = -3;  { en-tetes tronques }
  JPG_ERR_UNSUP   = -4;  { progressif, arithmetique, 12 bits, CMYK... }
  JPG_ERR_FORMAT  = -5;  { en-tete incoherent }
  JPG_ERR_TABLE   = -6;  { table de Huffman ou de quantification invalide }
  JPG_ERR_DATA    = -7;  { donnees corrompues des le premier MCU }

  JPG_FL_BOTTOMUP = 1;

  { constantes de l'IDCT (FIX(x) = x * 8192 arrondi) }
  JPG_F0298 = 2446;   JPG_F0390 = 3196;   JPG_F0541 = 4433;
  JPG_F0765 = 6270;   JPG_F0899 = 7373;   JPG_F1175 = 9633;
  JPG_F1501 = 12299;  JPG_F1847 = 15137;  JPG_F1961 = 16069;
  JPG_F2053 = 16819;  JPG_F2562 = 20995;  JPG_F3072 = 25172;
  JPG_F0211 = 1730;   JPG_F0509 = 4176;   JPG_F0601 = 4926;
  JPG_F0720 = 5906;   JPG_F0850 = 6967;   JPG_F1061 = 8697;
  JPG_F1272 = 10426;  JPG_F1451 = 11893;  JPG_F2172 = 17799;
  JPG_F3624 = 29692;
  { biais du decalage arithmetique : 2^30 + arrondi ; a soustraire apres }
  JPG_B11  = 1073742848;  JPG_B11S = 524288;   { 1er passage 8x8 : 11 bits }
  JPG_B12  = 1073743872;  JPG_B12S = 262144;   { 1er passage 4x4 : 12 bits }
  JPG_B13  = 1073745920;  JPG_B13S = 131072;   { 1er passage 2x2 : 13 bits }
  { arrondi + 128 (centrage) du second passage, avant shr puis And 1023 }
  JPG_R18  = 33685504;    { 2^17 + 128 * 2^18 }
  JPG_R19  = 67371008;    { 2^18 + 128 * 2^19 }
  JPG_R20  = 134742016;   { 2^19 + 128 * 2^20 }
  JPG_R5   = 4112;        { 2^4  + 128 * 2^5  (ligne reduite au DC) }
  JPG_R3   = 1028;        { 2^2  + 128 * 2^3  (bloc reduit au DC)   }

  { ordre zigzag -> ordre naturel ; 64..79 : garde pour un saut trop long }
  JpgZz : Array[0..79] of Byte = (
     0, 1, 8,16, 9, 2, 3,10,17,24,32,25,18,11, 4, 5,
    12,19,26,33,40,48,41,34,27,20,13, 6, 7,14,21,28,
    35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,
    58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63,
    63,63,63,63,63,63,63,63,63,63,63,63,63,63,63,63);

  { tables de Huffman par defaut (norme, annexe K.3) }
  JpgDcLBits : Array[0..15] of Byte = (
    $00,$01,$05,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00);
  JpgDcCBits : Array[0..15] of Byte = (
    $00,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00);
  JpgAcLBits : Array[0..15] of Byte = (
    $00,$02,$01,$03,$03,$02,$04,$03,$05,$05,$04,$04,$00,$00,$01,$7D);
  JpgAcLVal : Array[0..161] of Byte = (
    $01,$02,$03,$00,$04,$11,$05,$12,$21,$31,$41,$06,$13,$51,$61,$07,
    $22,$71,$14,$32,$81,$91,$A1,$08,$23,$42,$B1,$C1,$15,$52,$D1,$F0,
    $24,$33,$62,$72,$82,$09,$0A,$16,$17,$18,$19,$1A,$25,$26,$27,$28,
    $29,$2A,$34,$35,$36,$37,$38,$39,$3A,$43,$44,$45,$46,$47,$48,$49,
    $4A,$53,$54,$55,$56,$57,$58,$59,$5A,$63,$64,$65,$66,$67,$68,$69,
    $6A,$73,$74,$75,$76,$77,$78,$79,$7A,$83,$84,$85,$86,$87,$88,$89,
    $8A,$92,$93,$94,$95,$96,$97,$98,$99,$9A,$A2,$A3,$A4,$A5,$A6,$A7,
    $A8,$A9,$AA,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$C2,$C3,$C4,$C5,
    $C6,$C7,$C8,$C9,$CA,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$D9,$DA,$E1,$E2,
    $E3,$E4,$E5,$E6,$E7,$E8,$E9,$EA,$F1,$F2,$F3,$F4,$F5,$F6,$F7,$F8,
    $F9,$FA);
  JpgAcCBits : Array[0..15] of Byte = (
    $00,$02,$01,$02,$04,$04,$03,$04,$07,$05,$04,$04,$00,$01,$02,$77);
  JpgAcCVal : Array[0..161] of Byte = (
    $00,$01,$02,$03,$11,$04,$05,$21,$31,$06,$12,$41,$51,$07,$61,$71,
    $13,$22,$32,$81,$08,$14,$42,$91,$A1,$B1,$C1,$09,$23,$33,$52,$F0,
    $15,$62,$72,$D1,$0A,$16,$24,$34,$E1,$25,$F1,$17,$18,$19,$1A,$26,
    $27,$28,$29,$2A,$35,$36,$37,$38,$39,$3A,$43,$44,$45,$46,$47,$48,
    $49,$4A,$53,$54,$55,$56,$57,$58,$59,$5A,$63,$64,$65,$66,$67,$68,
    $69,$6A,$73,$74,$75,$76,$77,$78,$79,$7A,$82,$83,$84,$85,$86,$87,
    $88,$89,$8A,$92,$93,$94,$95,$96,$97,$98,$99,$9A,$A2,$A3,$A4,$A5,
    $A6,$A7,$A8,$A9,$AA,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$C2,$C3,
    $C4,$C5,$C6,$C7,$C8,$C9,$CA,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$D9,$DA,
    $E2,$E3,$E4,$E5,$E6,$E7,$E8,$E9,$EA,$F2,$F3,$F4,$F5,$F6,$F7,$F8,
    $F9,$FA);

Type
  JpgPB = ^Byte;
  JpgPL = ^LongInt;

Var
  JpgInitOk : LongInt;
  JpgClip   : Array[0..2047] of Byte;    { JpgClip[I] = sature(I - 1024) }
  JpgRl     : Array[0..1023] of Byte;    { sortie IDCT (+128) masquee }
  JpgRl4    : Array[0..1023] of LongInt; { idem, 4 octets identiques }
  JpgZm     : Array[0..63] of LongInt;   { masques colonne / lignes   }
  JpgACf, JpgAWs, JpgASm, JpgAClip, JpgANz : LongInt;  { adresses }
  JpgCrR, JpgCbB, JpgCbG, JpgCrG : Array[0..255] of LongInt;   { JFIF }
  JpgVY, JpgVRv, JpgVGu, JpgVGv, JpgVBu : Array[0..255] of LongInt; { video }
  JpgExtT, JpgExtO : Array[0..16] of LongInt;  { extension de signe }
  { quantification : 4 tables de 64 valeurs, ordre zigzag }
  JpgQt     : Array[0..255] of LongInt;
  JpgQOk    : Array[0..3] of LongInt;
  { Huffman : tables 0..3 = DC, 4..7 = AC }
  JpgHLk    : Array[0..4095] of LongInt;  { 8 x 512 : (long shl 8) Or symb }
  JpgHFa    : Array[0..2047] of LongInt;  { 4 x 512 : AC rapide }
  JpgHMx    : Array[0..143] of LongInt;   { 8 x 18 : plus grand code }
  JpgHVo    : Array[0..143] of LongInt;   { 8 x 18 : decalage des valeurs }
  JpgHVl    : Array[0..2047] of Byte;     { 8 x 256 : symboles }
  JpgHSt    : Array[0..7] of LongInt;     { 0 rien, 1 defaut, 2 DHT, 3 DHT ancienne }
  JpgHRw    : Array[0..2175] of Byte;     { 8 x 272 : DHT brute (cache) }
  JpgHRn    : Array[0..7] of LongInt;
  JpgHBt    : Array[0..16] of LongInt;
  { trame }
  JpgW, JpgH, JpgNc, JpgPrec, JpgHmax, JpgVmax, JpgDri, JpgSof : LongInt;
  JpgCId, JpgCH, JpgCV, JpgCTq, JpgCTd, JpgCTa, JpgPred : Array[0..3] of LongInt;
  JpgSNs    : LongInt;
  JpgSC     : Array[0..3] of LongInt;
  JpgEnt    : LongInt;
  { lecteur de bits }
  JpgBP, JpgBE, JpgBB, JpgBN, JpgBF, JpgBM, JpgBErr : LongInt;
  { MCU : au plus 12 blocs }
  JpgNb     : LongInt;
  JpgPlC, JpgPlO, JpgPlD, JpgPlA, JpgPlQ, JpgPlS, JpgPlZ : Array[0..11] of LongInt;
  JpgCf     : Array[0..767] of LongInt;   { coefficients (ordre naturel) }
  JpgNz     : Array[0..767] of Byte;      { positions non nulles par bloc }
  JpgNzN    : Array[0..11] of LongInt;
  JpgBMk, JpgBSa : Array[0..11] of LongInt;   { masques, somme des |coef| }
  JpgWs     : Array[0..63] of LongInt;
  JpgSm     : Array[0..767] of Byte;      { echantillons : 3 x 16 x 16 }
  { sortie }
  JpgODst, JpgOStr, JpgOEh, JpgOFl, JpgCvM, JpgShY : LongInt;
  JpgSx, JpgSy, JpgCz : Array[0..3] of LongInt;

Procedure JpgInitTables;
Var I, X : LongInt;
Begin
  For I := 0 To 2047 Do
    If I < 1024 Then JpgClip[I] := 0
    Else If I > 1279 Then JpgClip[I] := 255
    Else JpgClip[I] := I - 1024;
  For I := 0 To 1023 Do
    If I < 256 Then JpgRl[I] := I
    Else If I < 512 Then JpgRl[I] := 255
    Else JpgRl[I] := 0;
  JpgACf := LongInt(@JpgCf[0]);
  JpgAWs := LongInt(@JpgWs[0]);
  JpgASm := LongInt(@JpgSm[0]);
  JpgANz := LongInt(@JpgNz[0]);
  JpgAClip := LongInt(@JpgClip[0]);
  For I := 0 To 1023 Do
  Begin
    X := LongInt(@JpgRl4[I]);
    JpgPB(X)^ := JpgRl[I];
    JpgPB(X + 1)^ := JpgRl[I];
    JpgPB(X + 2)^ := JpgRl[I];
    JpgPB(X + 3)^ := JpgRl[I];
  End;
  { JpgZm[z] : bit de la colonne de z dans l'octet 0 ; et, selon la ligne
    de z, dans l'octet 1 (ligne >= 1), 2 (ligne >= 2), 3 (ligne >= 4) }
  For I := 0 To 63 Do
  Begin
    X := 1 shl (I And 7);
    JpgZm[I] := X;
    If I >= 8 Then JpgZm[I] := JpgZm[I] Or (X shl 8);
    If I >= 16 Then JpgZm[I] := JpgZm[I] Or (X shl 16);
    If I >= 32 Then JpgZm[I] := JpgZm[I] Or (X shl 24);
  End;
  For I := 0 To 255 Do
  Begin
    X := I - 128;
    { (1024 shl 16) : biais qui rend la somme positive avant shr 16 ;
      JpgCrR et JpgCbB donnent directement l'adresse dans JpgClip }
    JpgCrR[I] := JpgAClip + ((91881 * X + 32768 + 67108864) shr 16);
    JpgCbB[I] := JpgAClip + ((116130 * X + 32768 + 67108864) shr 16);
    JpgCbG[I] := 67108864 - 22554 * X;
    JpgCrG[I] := 32768 - 46802 * X;
    JpgVY[I]  := 298 * (I - 16) + 128 + 262144;
    JpgVRv[I] := 409 * X;
    JpgVGu[I] := -100 * X;
    JpgVGv[I] := -208 * X;
    JpgVBu[I] := 516 * X;
  End;
  JpgExtT[0] := 0;
  JpgExtO[0] := 0;
  For I := 1 To 16 Do
  Begin
    JpgExtT[I] := 1 shl (I - 1);
    JpgExtO[I] := 1 - (1 shl I);
  End;
  For I := 0 To 7 Do
  Begin
    JpgHSt[I] := 0;
    JpgHRn[I] := 0;
  End;
  For I := 0 To 3 Do JpgQOk[I] := 0;
  For I := 0 To 767 Do JpgCf[I] := 0;
  For I := 0 To 11 Do JpgNzN[I] := 0;
  JpgInitOk := 1;
End;

{ ---- tables de Huffman ---- }

{ construit la table T a partir de JpgHBt[1..16] et de JpgHVl[T*256..] }
Function JpgHBuild(T : LongInt) : LongInt;
Var L, I, J, Cd, K, N, Lb, Mb, E, F, R, S, V : LongInt;
Begin
  JpgHBuild := JPG_ERR_TABLE;
  JpgHSt[T] := 0;
  Lb := T shl 9;
  Mb := T * 18;
  For I := 0 To 511 Do JpgHLk[Lb + I] := 0;
  Cd := 0;
  K := 0;
  For L := 1 To 16 Do
  Begin
    N := JpgHBt[L];
    JpgHVo[Mb + L] := K - Cd;
    If N > 0 Then
    Begin
      If Cd + N > (1 shl L) Then Exit;
      For I := 0 To N - 1 Do
      Begin
        If L <= 9 Then
        Begin
          F := Lb + (Cd shl (9 - L));
          E := (L shl 8) Or JpgHVl[(T shl 8) + K];
          For J := 0 To (1 shl (9 - L)) - 1 Do JpgHLk[F + J] := E;
        End;
        Cd := Cd + 1;
        K := K + 1;
      End;
      JpgHMx[Mb + L] := Cd - 1;
    End
    Else JpgHMx[Mb + L] := -1;
    Cd := Cd shl 1;
  End;
  JpgHMx[Mb + 17] := -1;
  If T >= 4 Then
  Begin
    F := (T - 4) shl 9;
    For I := 0 To 511 Do
    Begin
      E := JpgHLk[Lb + I];
      V := 0;
      If E <> 0 Then
      Begin
        L := E shr 8;
        R := (E shr 4) And 15;
        S := E And 15;
        If (S > 0) And (L + S <= 9) Then
        Begin
          V := (I shr (9 - L - S)) And ((1 shl S) - 1);
          If V < JpgExtT[S] Then V := V + JpgExtO[S];
          V := ((V + 256) shl 8) Or (R shl 4) Or (L + S);
        End;
      End;
      JpgHFa[F + I] := V;
    End;
  End;
  JpgHBuild := JPG_OK;
End;

{ table par defaut (annexe K.3) dans l'emplacement T }
Function JpgHDefault(T : LongInt) : LongInt;
Var I, B, R : LongInt;
Begin
  B := T shl 8;
  If T < 4 Then
  Begin
    For I := 1 To 16 Do
      If (T And 1) = 0 Then JpgHBt[I] := JpgDcLBits[I - 1]
      Else JpgHBt[I] := JpgDcCBits[I - 1];
    For I := 0 To 11 Do JpgHVl[B + I] := I;
  End
  Else
  Begin
    For I := 1 To 16 Do
      If (T And 1) = 0 Then JpgHBt[I] := JpgAcLBits[I - 1]
      Else JpgHBt[I] := JpgAcCBits[I - 1];
    For I := 0 To 161 Do
      If (T And 1) = 0 Then JpgHVl[B + I] := JpgAcLVal[I]
      Else JpgHVl[B + I] := JpgAcCVal[I];
  End;
  R := JpgHBuild(T);
  JpgHRn[T] := 0;
  If R = JPG_OK Then JpgHSt[T] := 1;
  JpgHDefault := R;
End;

{ ---- segments ---- }

Function JpgSofSeg(Q, Se : LongInt) : LongInt;
Var I, C, V : LongInt;
Begin
  JpgSofSeg := JPG_ERR_FORMAT;
  If Q + 6 > Se Then Exit;
  JpgPrec := JpgPB(Q)^;
  JpgH := (JpgPB(Q + 1)^ shl 8) Or JpgPB(Q + 2)^;
  JpgW := (JpgPB(Q + 3)^ shl 8) Or JpgPB(Q + 4)^;
  JpgNc := JpgPB(Q + 5)^;
  JpgSof := 1;
  If JpgNc < 1 Then Exit;
  If (JpgNc <> 1) And (JpgNc <> 3) Then
  Begin
    JpgSofSeg := JPG_ERR_UNSUP;
    Exit;
  End;
  If Q + 6 + 3 * JpgNc > Se Then Exit;
  JpgHmax := 1;
  JpgVmax := 1;
  For I := 0 To JpgNc - 1 Do
  Begin
    C := Q + 6 + I * 3;
    JpgCId[I] := JpgPB(C)^;
    V := JpgPB(C + 1)^;
    JpgCH[I] := V shr 4;
    JpgCV[I] := V And 15;
    JpgCTq[I] := JpgPB(C + 2)^;
    If (JpgCH[I] < 1) Or (JpgCV[I] < 1) Or (JpgCTq[I] > 3) Then Exit;
    If JpgCH[I] > JpgHmax Then JpgHmax := JpgCH[I];
    If JpgCV[I] > JpgVmax Then JpgVmax := JpgCV[I];
  End;
  If JpgNc = 1 Then
  Begin
    JpgCH[0] := 1;
    JpgCV[0] := 1;
    JpgHmax := 1;
    JpgVmax := 1;
  End;
  JpgSofSeg := JPG_ERR_UNSUP;
  If (JpgPrec <> 8) Or (JpgW = 0) Or (JpgH = 0) Then Exit;
  If (JpgHmax > 2) Or (JpgVmax > 2) Then Exit;
  JpgSofSeg := JPG_OK;
End;

Function JpgDqtSeg(Q, Se : LongInt) : LongInt;
Var V, T, K, B : LongInt;
Begin
  JpgDqtSeg := JPG_ERR_TABLE;
  While Q < Se Do
  Begin
    V := JpgPB(Q)^;
    T := V And 15;
    If T > 3 Then Exit;
    B := T shl 6;
    If (V shr 4) = 0 Then
    Begin
      If Q + 65 > Se Then Exit;
      For K := 0 To 63 Do JpgQt[B + K] := JpgPB(Q + 1 + K)^;
      Q := Q + 65;
    End
    Else If (V shr 4) = 1 Then
    Begin
      If Q + 129 > Se Then Exit;
      For K := 0 To 63 Do
      Begin
        V := (JpgPB(Q + 1 + K * 2)^ shl 8) Or JpgPB(Q + 2 + K * 2)^;
        If V > 2047 Then V := 2047;
        JpgQt[B + K] := V;
      End;
      Q := Q + 129;
    End
    Else Exit;
    JpgQOk[T] := 1;
  End;
  JpgDqtSeg := JPG_OK;
End;

Function JpgDhtSeg(Q, Se : LongInt) : LongInt;
Var V, T, K, Cnt, Rb, Same : LongInt;
Begin
  JpgDhtSeg := JPG_ERR_TABLE;
  While Q < Se Do
  Begin
    If Q + 17 > Se Then Exit;
    V := JpgPB(Q)^;
    If ((V shr 4) > 1) Or ((V And 15) > 3) Then Exit;
    T := ((V shr 4) shl 2) + (V And 15);
    Cnt := 0;
    For K := 1 To 16 Do
    Begin
      JpgHBt[K] := JpgPB(Q + K)^;
      Cnt := Cnt + JpgHBt[K];
    End;
    If (Cnt > 256) Or (Q + 17 + Cnt > Se) Then Exit;
    { meme table que dans une trame precedente : rien a reconstruire }
    Rb := T * 272;
    Same := 0;
    If (JpgHSt[T] >= 2) And (JpgHRn[T] = 16 + Cnt) Then
    Begin
      Same := 1;
      K := 0;
      While K < 16 + Cnt Do
      Begin
        If JpgHRw[Rb + K] <> JpgPB(Q + 1 + K)^ Then
        Begin
          Same := 0;
          Break;
        End;
        K := K + 1;
      End;
    End;
    If Same = 0 Then
    Begin
      For K := 0 To Cnt - 1 Do JpgHVl[(T shl 8) + K] := JpgPB(Q + 17 + K)^;
      If JpgHBuild(T) <> JPG_OK Then Exit;
      For K := 0 To 15 + Cnt Do JpgHRw[Rb + K] := JpgPB(Q + 1 + K)^;
      JpgHRn[T] := 16 + Cnt;
    End;
    JpgHSt[T] := 2;
    Q := Q + 17 + Cnt;
  End;
  JpgDhtSeg := JPG_OK;
End;

{ verifie (ou charge par defaut) la table de Huffman T avant le decodage }
Function JpgHReady(T : LongInt) : LongInt;
Begin
  JpgHReady := JPG_OK;
  If (JpgHSt[T] = 2) Or (JpgHSt[T] = 1) Then Exit;
  If (T And 3) <= 1 Then
  Begin
    JpgHReady := JpgHDefault(T);
    Exit;
  End;
  If JpgHSt[T] = 3 Then Exit;
  JpgHReady := JPG_ERR_TABLE;
End;

Function JpgSosSeg(Q, Se : LongInt) : LongInt;
Var Ns, I, J, C, Cs, V, Used, R : LongInt;
Begin
  JpgSosSeg := JPG_ERR_FORMAT;
  If JpgSof = 0 Then Exit;
  If Q + 1 > Se Then Exit;
  Ns := JpgPB(Q)^;
  If (Ns < 1) Or (Ns > 4) Or (Q + 4 + 2 * Ns > Se) Then Exit;
  If Ns <> JpgNc Then
  Begin
    JpgSosSeg := JPG_ERR_UNSUP;
    Exit;
  End;
  Used := 0;
  For I := 0 To Ns - 1 Do
  Begin
    Cs := JpgPB(Q + 1 + 2 * I)^;
    V := JpgPB(Q + 2 + 2 * I)^;
    C := -1;
    For J := 0 To JpgNc - 1 Do
      If (C < 0) And (JpgCId[J] = Cs) And ((Used And (1 shl J)) = 0) Then C := J;
    If C < 0 Then
      If (Used And (1 shl I)) = 0 Then C := I Else Exit;
    Used := Used Or (1 shl C);
    JpgSC[I] := C;
    JpgCTd[C] := V shr 4;
    JpgCTa[C] := V And 15;
    If (JpgCTd[C] > 3) Or (JpgCTa[C] > 3) Then Exit;
  End;
  JpgSNs := Ns;
  { Ss doit valoir 0 pour un JPEG sequentiel }
  If JpgPB(Q + 1 + 2 * Ns)^ <> 0 Then
  Begin
    JpgSosSeg := JPG_ERR_UNSUP;
    Exit;
  End;
  For I := 0 To JpgNc - 1 Do
  Begin
    If JpgQOk[JpgCTq[I]] = 0 Then
    Begin
      JpgSosSeg := JPG_ERR_TABLE;
      Exit;
    End;
    R := JpgHReady(JpgCTd[I]);
    If R = JPG_OK Then R := JpgHReady(4 + JpgCTa[I]);
    If R <> JPG_OK Then
    Begin
      JpgSosSeg := R;
      Exit;
    End;
  End;
  JpgSosSeg := JPG_OK;
End;

{ lit les en-tetes ; Mode 0 : s'arrete au SOF ; Mode 1 : jusqu'au SOS }
Function JpgParse(Src, Len, Mode : LongInt) : LongInt;
Var P, E, M, L, Q, Se, I, R : LongInt;
Begin
  JpgParse := JPG_ERR_NOJPEG;
  JpgSof := 0;
  JpgDri := 0;
  JpgW := 0;
  JpgH := 0;
  JpgNc := 0;
  JpgSNs := 0;
  If (Src = 0) Or (Len < 4) Then Exit;
  E := Src + Len;
  { SOI, eventuellement apres quelques octets parasites }
  P := Src;
  Q := Src + 256;
  If Q > E - 1 Then Q := E - 1;
  R := 0;
  While P < Q Do
  Begin
    If JpgPB(P)^ = $FF Then
      If JpgPB(P + 1)^ = $D8 Then
      Begin
        R := 1;
        Break;
      End;
    P := P + 1;
  End;
  If R = 0 Then Exit;
  P := P + 2;
  For I := 0 To 7 Do If JpgHSt[I] = 2 Then JpgHSt[I] := 3;
  JpgParse := JPG_ERR_TRUNC;
  While P < E Do
  Begin
    If JpgPB(P)^ <> $FF Then
    Begin
      P := P + 1;
      Continue;
    End;
    If P + 1 >= E Then Exit;
    M := JpgPB(P + 1)^;
    If M = $FF Then
    Begin
      P := P + 1;
      Continue;
    End;
    P := P + 2;
    If (M = 0) Or (M = 1) Or (M = $D8) Or ((M >= $D0) And (M <= $D7)) Then Continue;
    If M = $D9 Then
    Begin
      JpgParse := JPG_ERR_FORMAT;
      Exit;
    End;
    If P + 2 > E Then Exit;
    L := (JpgPB(P)^ shl 8) Or JpgPB(P + 1)^;
    If L < 2 Then
    Begin
      JpgParse := JPG_ERR_FORMAT;
      Exit;
    End;
    If P + L > E Then Exit;
    Q := P + 2;
    Se := P + L;
    R := JPG_OK;
    Case M Of
      $C0, $C1 :
        Begin
          R := JpgSofSeg(Q, Se);
          If (R = JPG_OK) And (Mode = 0) Then
          Begin
            JpgParse := JPG_OK;
            Exit;
          End;
        End;
      $C2, $C3, $C5, $C6, $C7, $C9, $CA, $CB, $CD, $CE, $CF :
        Begin
          R := JpgSofSeg(Q, Se);
          R := JPG_ERR_UNSUP;
        End;
      $C4 : R := JpgDhtSeg(Q, Se);
      $CC : R := JPG_ERR_UNSUP;
      $DB : R := JpgDqtSeg(Q, Se);
      $DD : If L >= 4 Then JpgDri := (JpgPB(Q)^ shl 8) Or JpgPB(Q + 1)^;
      $DA :
        Begin
          If Mode = 0 Then R := JPG_ERR_FORMAT
          Else
          Begin
            R := JpgSosSeg(Q, Se);
            If R = JPG_OK Then
            Begin
              JpgEnt := Se;
              JpgParse := JPG_OK;
              Exit;
            End;
          End;
        End;
    End;
    If R <> JPG_OK Then
    Begin
      JpgParse := R;
      Exit;
    End;
    P := Se;
  End;
End;

Function JpgInfo(Src, Len : LongInt; Var W, H, Comp, Samp : LongInt) : LongInt;
Var R : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  W := 0;
  H := 0;
  Comp := 0;
  Samp := 0;
  R := JpgParse(Src, Len, 0);
  If JpgSof <> 0 Then
  Begin
    W := JpgW;
    H := JpgH;
    Comp := JpgNc;
    If JpgNc = 3 Then Samp := (JpgCH[0] shl 4) Or JpgCV[0] Else Samp := $11;
  End;
  JpgInfo := R;
End;

{ ---- lecture des bits ---- }

{ complete JpgBB a plus de 24 bits ; apres un marqueur ou la fin : zeros }
Procedure JpgFill;
Var B : LongInt;
Begin
  While JpgBN <= 24 Do
  Begin
    B := 0;
    If JpgBM = 0 Then
    Begin
      If JpgBP < JpgBE Then
      Begin
        B := JpgPB(JpgBP)^;
        If B <> $FF Then JpgBP := JpgBP + 1
        Else If JpgBP + 1 >= JpgBE Then
        Begin
          B := 0;
          JpgBM := 1;
        End
        Else If JpgPB(JpgBP + 1)^ = 0 Then JpgBP := JpgBP + 2
        Else
        Begin
          B := 0;
          JpgBM := 1;
        End;
      End
      Else JpgBM := 1;
    End;
    If JpgBM <> 0 Then JpgBF := JpgBF + 8;
    JpgBB := JpgBB Or (B shl (24 - JpgBN));
    JpgBN := JpgBN + 8;
  End;
End;

{ code de Huffman de 10 a 16 bits (JpgBN >= 16) }
Function JpgHSlow(T : LongInt) : LongInt;
Var L, C, B : LongInt;
Begin
  B := T * 18;
  For L := 10 To 16 Do
  Begin
    C := JpgBB shr (32 - L);
    If C <= JpgHMx[B + L] Then
    Begin
      JpgBB := JpgBB shl L;
      JpgBN := JpgBN - L;
      JpgHSlow := JpgHVl[(T shl 8) + ((C + JpgHVo[B + L]) And 255)];
      Exit;
    End;
  End;
  JpgBErr := 1;
  JpgBB := JpgBB shl 16;
  JpgBN := JpgBN - 16;
  JpgHSlow := 0;
End;

{ decode un bloc : coefficients dequantifies dans JpgCf[Bk*64..] ;
  Dt, At : tables DC (0..3) et AC (4..7) ; Qb : base de quantification ;
  C : composante (predicteur DC) ; DcO <> 0 : AC lus mais pas ranges.
  Note aussi les positions non nulles (JpgNz), les masques de colonnes et
  de lignes (JpgBMk) et la somme des valeurs absolues (JpgBSa). Une
  categorie de plus de 11 bits (DC) ou 10 bits (AC) n'existe pas en 8 bits :
  donnees corrompues. }
Procedure JpgDecBlk(Bk, Dt, At, Qb, C, DcO : LongInt);
Var Cf, Pc, E, S, K, V, N, Ab, Lb, Z, Mk, Sa : LongInt;
Begin
  Cf := Bk shl 6;
  Pc := JpgACf + (Cf shl 2);
  If JpgBN < 16 Then JpgFill;
  E := JpgHLk[(Dt shl 9) + (JpgBB shr 23)];
  If E <> 0 Then
  Begin
    S := E shr 8;
    JpgBB := JpgBB shl S;
    JpgBN := JpgBN - S;
    S := E And 15;
  End
  Else S := JpgHSlow(Dt) And 15;
  V := 0;
  If S <> 0 Then
  Begin
    If S > 11 Then
    Begin
      JpgBErr := 1;
      S := 11;
    End;
    If JpgBN < S Then JpgFill;
    V := JpgBB shr (32 - S);
    JpgBB := JpgBB shl S;
    JpgBN := JpgBN - S;
    If V < JpgExtT[S] Then V := V + JpgExtO[S];
  End;
  V := V + JpgPred[C];
  If V > 2047 Then V := 2047
  Else If V < -2048 Then V := -2048;
  JpgPred[C] := V;
  V := V * JpgQt[Qb];
  JpgPL(Pc)^ := V;
  If V < 0 Then Sa := -V Else Sa := V;
  Mk := 1;
  N := 0;
  Ab := (At - 4) shl 9;
  Lb := At shl 9;
  K := 1;
  While K < 64 Do
  Begin
    If JpgBN < 16 Then JpgFill;
    Z := JpgBB shr 23;
    E := JpgHFa[Ab + Z];
    If E <> 0 Then
    Begin
      { code court + valeur : tout est dans la table rapide }
      S := E And 15;
      JpgBB := JpgBB shl S;
      JpgBN := JpgBN - S;
      K := K + ((E shr 4) And 15);
      If K > 63 Then
      Begin
        JpgBErr := 1;
        Break;
      End;
      If DcO = 0 Then
      Begin
        Z := JpgZz[K];
        V := ((E shr 8) - 256) * JpgQt[Qb + K];
        JpgPL(Pc + (Z shl 2))^ := V;
        JpgNz[Cf + N] := Z;
        N := N + 1;
        Mk := Mk Or JpgZm[Z];
        If V < 0 Then Sa := Sa - V Else Sa := Sa + V;
      End;
      K := K + 1;
    End
    Else
    Begin
      E := JpgHLk[Lb + Z];
      If E <> 0 Then
      Begin
        S := E shr 8;
        JpgBB := JpgBB shl S;
        JpgBN := JpgBN - S;
        E := E And 255;
      End
      Else E := JpgHSlow(At);
      S := E And 15;
      If S = 0 Then
      Begin
        If E <> $F0 Then Break;    { EOB }
        K := K + 16;               { ZRL : 16 zeros }
      End
      Else
      Begin
        K := K + (E shr 4);
        If (K > 63) Or (S > 10) Then
        Begin
          JpgBErr := 1;
          Break;
        End;
        If JpgBN < S Then JpgFill;
        V := JpgBB shr (32 - S);
        JpgBB := JpgBB shl S;
        JpgBN := JpgBN - S;
        If DcO = 0 Then
        Begin
          If V < JpgExtT[S] Then V := V + JpgExtO[S];
          Z := JpgZz[K];
          V := V * JpgQt[Qb + K];
          JpgPL(Pc + (Z shl 2))^ := V;
          JpgNz[Cf + N] := Z;
          N := N + 1;
          Mk := Mk Or JpgZm[Z];
          If V < 0 Then Sa := Sa - V Else Sa := Sa + V;
        End;
        K := K + 1;
      End;
    End;
  End;
  JpgNzN[Bk] := N;
  JpgBMk[Bk] := Mk;
  JpgBSa[Bk] := Sa;
End;

{ remet a zero les coefficients du bloc Bk }
Procedure JpgClrBlk(Bk : LongInt);
Var I, Cf : LongInt;
Begin
  Cf := Bk shl 6;
  JpgCf[Cf] := 0;
  For I := 0 To JpgNzN[Bk] - 1 Do JpgCf[Cf + JpgNz[Cf + I]] := 0;
  JpgNzN[Bk] := 0;
End;

{ garde contre les debordements : si la somme des valeurs absolues des
  coefficients d'un bloc (JpgBSa) depasse 11000, un calcul des IDCT
  pourrait deborder de 32 bits (pire cas calcule pour 8x8, 4x4 et 2x2) ;
  ce bloc (tres contraste, ou corrompu) passe alors par JpgBig et
  JpgWsClamp, qui bornent coefficients et resultats intermediaires a des
  valeurs qu'un JPEG valide ne depasse jamais. }

{ voie sure : coefficients bornes a +-2047 }
Procedure JpgBig(Bk : LongInt);
Var I, Cf, Z : LongInt;
Begin
  Cf := Bk shl 6;
  If JpgCf[Cf] > 2047 Then JpgCf[Cf] := 2047
  Else If JpgCf[Cf] < -2047 Then JpgCf[Cf] := -2047;
  For I := 0 To JpgNzN[Bk] - 1 Do
  Begin
    Z := Cf + JpgNz[Cf + I];
    If JpgCf[Z] > 2047 Then JpgCf[Z] := 2047
    Else If JpgCf[Z] < -2047 Then JpgCf[Z] := -2047;
  End;
End;

{ voie sure : resultats du premier passage bornes a +-16383 }
Procedure JpgWsClamp;
Var I : LongInt;
Begin
  For I := 0 To 63 Do
    If JpgWs[I] > 16383 Then JpgWs[I] := 16383
    Else If JpgWs[I] < -16383 Then JpgWs[I] := -16383;
End;

{ IDCT 8x8 entiere (IJG jidctint) du bloc Bk vers JpgSm[O..] (pas 16).
  Les calculs avant chaque decalage sont exacts (entiers) : on peut donc
  regrouper les termes quand des entrees sont nulles sans changer un seul
  bit du resultat. Colonnes : seulement le DC, lignes 0-1, lignes 0-3, ou
  complete ; lignes : selon les colonnes non nulles (1, 2, 4 ou 8). }
Procedure JpgIdct8(Bk, O : LongInt);
Var P, Q, W, I, M, Ma, Mc, M2, M4, Bt, V, Kc, Big : LongInt;
    X0, X1, X2, X3, T0, T1, T2, T3, T10, T11, T12, T13, Z1, Z2, Z3, Z4, Z5 : LongInt;
Begin
  P := JpgACf + (Bk shl 8);
  Q := JpgASm + O;
  If JpgNzN[Bk] = 0 Then
  Begin
    V := JpgRl4[((JpgPL(P)^ + JPG_R3) shr 3) And 1023];
    For I := 1 To 8 Do
    Begin
      JpgPL(Q)^ := V;
      JpgPL(Q + 4)^ := V;
      Q := Q + 16;
    End;
    Exit;
  End;
  M := JpgBMk[Bk];
  Big := 0;
  If JpgBSa[Bk] > 11000 Then
  Begin
    Big := 1;
    JpgBig(Bk);
  End;
  Ma := M And 255;
  Mc := (M shr 8) And 255;
  M2 := (M shr 16) And 255;
  M4 := (M shr 24) And 255;
  If Ma = 1 Then Kc := 1
  Else If (Ma And $FC) = 0 Then Kc := 2
  Else If (Ma And $F0) = 0 Then Kc := 4
  Else Kc := 8;
  { passage 1 : colonnes (les Kc premieres, seules lues au passage 2) }
  W := JpgAWs;
  Bt := 1;
  For I := 1 To Kc Do
  Begin
    If (Ma And Bt) = 0 Then
    Begin
      JpgPL(W)^ := 0;       JpgPL(W + 32)^ := 0;  JpgPL(W + 64)^ := 0;  JpgPL(W + 96)^ := 0;
      JpgPL(W + 128)^ := 0; JpgPL(W + 160)^ := 0; JpgPL(W + 192)^ := 0; JpgPL(W + 224)^ := 0;
    End
    Else If (Mc And Bt) = 0 Then
    Begin
      V := JpgPL(P)^ shl 2;
      JpgPL(W)^ := V;       JpgPL(W + 32)^ := V;  JpgPL(W + 64)^ := V;  JpgPL(W + 96)^ := V;
      JpgPL(W + 128)^ := V; JpgPL(W + 160)^ := V; JpgPL(W + 192)^ := V; JpgPL(W + 224)^ := V;
    End
    Else If (M2 And Bt) = 0 Then
    Begin
      { lignes 0 et 1 seulement }
      T0 := (JpgPL(P)^ shl 13) + JPG_B11;
      X1 := JpgPL(P + 32)^;
      T3 := X1 * 11363;
      T2 := X1 * JPG_F1175;
      T1 := X1 * 6437;
      X0 := X1 * 2260;
      JpgPL(W)^       := ((T0 + T3) shr 11) - JPG_B11S;
      JpgPL(W + 224)^ := ((T0 - T3) shr 11) - JPG_B11S;
      JpgPL(W + 32)^  := ((T0 + T2) shr 11) - JPG_B11S;
      JpgPL(W + 192)^ := ((T0 - T2) shr 11) - JPG_B11S;
      JpgPL(W + 64)^  := ((T0 + T1) shr 11) - JPG_B11S;
      JpgPL(W + 160)^ := ((T0 - T1) shr 11) - JPG_B11S;
      JpgPL(W + 96)^  := ((T0 + X0) shr 11) - JPG_B11S;
      JpgPL(W + 128)^ := ((T0 - X0) shr 11) - JPG_B11S;
    End
    Else If (M4 And Bt) = 0 Then
    Begin
      { lignes 0 a 3 seulement }
      T0 := (JpgPL(P)^ shl 13) + JPG_B11;
      X1 := JpgPL(P + 32)^;
      X2 := JpgPL(P + 64)^;
      X3 := JpgPL(P + 96)^;
      Z1 := X2 * JPG_F0541;
      Z2 := X2 * 10703;
      T10 := T0 + Z2;
      T13 := T0 - Z2;
      T11 := T0 + Z1;
      T12 := T0 - Z1;
      Z5 := (X1 + X3) * JPG_F1175;
      T3 := Z5 + X1 * JPG_F0211;
      T2 := Z5 - X3 * 11892;
      T1 := Z5 - X1 * JPG_F0390 - X3 * JPG_F2562;
      T0 := Z5 - X1 * JPG_F0899 - X3 * JPG_F1961;
      JpgPL(W)^       := ((T10 + T3) shr 11) - JPG_B11S;
      JpgPL(W + 224)^ := ((T10 - T3) shr 11) - JPG_B11S;
      JpgPL(W + 32)^  := ((T11 + T2) shr 11) - JPG_B11S;
      JpgPL(W + 192)^ := ((T11 - T2) shr 11) - JPG_B11S;
      JpgPL(W + 64)^  := ((T12 + T1) shr 11) - JPG_B11S;
      JpgPL(W + 160)^ := ((T12 - T1) shr 11) - JPG_B11S;
      JpgPL(W + 96)^  := ((T13 + T0) shr 11) - JPG_B11S;
      JpgPL(W + 128)^ := ((T13 - T0) shr 11) - JPG_B11S;
    End
    Else
    Begin
      Z2 := JpgPL(P + 64)^;
      Z3 := JpgPL(P + 192)^;
      Z1 := (Z2 + Z3) * JPG_F0541;
      T2 := Z1 - Z3 * JPG_F1847;
      T3 := Z1 + Z2 * JPG_F0765;
      Z2 := JpgPL(P)^;
      Z3 := JpgPL(P + 128)^;
      T0 := ((Z2 + Z3) shl 13) + JPG_B11;
      T1 := ((Z2 - Z3) shl 13) + JPG_B11;
      T10 := T0 + T3;
      T13 := T0 - T3;
      T11 := T1 + T2;
      T12 := T1 - T2;
      T0 := JpgPL(P + 224)^;
      T1 := JpgPL(P + 160)^;
      T2 := JpgPL(P + 96)^;
      T3 := JpgPL(P + 32)^;
      Z1 := T0 + T3;
      Z2 := T1 + T2;
      Z3 := T0 + T2;
      Z4 := T1 + T3;
      Z5 := (Z3 + Z4) * JPG_F1175;
      T0 := T0 * JPG_F0298;
      T1 := T1 * JPG_F2053;
      T2 := T2 * JPG_F3072;
      T3 := T3 * JPG_F1501;
      Z1 := -Z1 * JPG_F0899;
      Z2 := -Z2 * JPG_F2562;
      Z3 := Z5 - Z3 * JPG_F1961;
      Z4 := Z5 - Z4 * JPG_F0390;
      T0 := T0 + Z1 + Z3;
      T1 := T1 + Z2 + Z4;
      T2 := T2 + Z2 + Z3;
      T3 := T3 + Z1 + Z4;
      JpgPL(W)^       := ((T10 + T3) shr 11) - JPG_B11S;
      JpgPL(W + 224)^ := ((T10 - T3) shr 11) - JPG_B11S;
      JpgPL(W + 32)^  := ((T11 + T2) shr 11) - JPG_B11S;
      JpgPL(W + 192)^ := ((T11 - T2) shr 11) - JPG_B11S;
      JpgPL(W + 64)^  := ((T12 + T1) shr 11) - JPG_B11S;
      JpgPL(W + 160)^ := ((T12 - T1) shr 11) - JPG_B11S;
      JpgPL(W + 96)^  := ((T13 + T0) shr 11) - JPG_B11S;
      JpgPL(W + 128)^ := ((T13 - T0) shr 11) - JPG_B11S;
    End;
    P := P + 4;
    W := W + 4;
    Bt := Bt shl 1;
  End;
  If Big <> 0 Then JpgWsClamp;
  { passage 2 : lignes }
  W := JpgAWs;
  Case Kc Of
    1 :
      For I := 1 To 8 Do
      Begin
        V := JpgRl4[((JpgPL(W)^ + JPG_R5) shr 5) And 1023];
        JpgPL(Q)^ := V;
        JpgPL(Q + 4)^ := V;
        W := W + 32;
        Q := Q + 16;
      End;
    2 :
      For I := 1 To 8 Do
      Begin
        T0 := (JpgPL(W)^ shl 13) + JPG_R18;
        X1 := JpgPL(W + 4)^;
        T3 := X1 * 11363;
        T2 := X1 * JPG_F1175;
        T1 := X1 * 6437;
        X0 := X1 * 2260;
        JpgPB(Q)^     := JpgRl[((T0 + T3) shr 18) And 1023];
        JpgPB(Q + 7)^ := JpgRl[((T0 - T3) shr 18) And 1023];
        JpgPB(Q + 1)^ := JpgRl[((T0 + T2) shr 18) And 1023];
        JpgPB(Q + 6)^ := JpgRl[((T0 - T2) shr 18) And 1023];
        JpgPB(Q + 2)^ := JpgRl[((T0 + T1) shr 18) And 1023];
        JpgPB(Q + 5)^ := JpgRl[((T0 - T1) shr 18) And 1023];
        JpgPB(Q + 3)^ := JpgRl[((T0 + X0) shr 18) And 1023];
        JpgPB(Q + 4)^ := JpgRl[((T0 - X0) shr 18) And 1023];
        W := W + 32;
        Q := Q + 16;
      End;
    4 :
      For I := 1 To 8 Do
      Begin
        T0 := (JpgPL(W)^ shl 13) + JPG_R18;
        X1 := JpgPL(W + 4)^;
        X2 := JpgPL(W + 8)^;
        X3 := JpgPL(W + 12)^;
        Z1 := X2 * JPG_F0541;
        Z2 := X2 * 10703;
        T10 := T0 + Z2;
        T13 := T0 - Z2;
        T11 := T0 + Z1;
        T12 := T0 - Z1;
        Z5 := (X1 + X3) * JPG_F1175;
        T3 := Z5 + X1 * JPG_F0211;
        T2 := Z5 - X3 * 11892;
        T1 := Z5 - X1 * JPG_F0390 - X3 * JPG_F2562;
        T0 := Z5 - X1 * JPG_F0899 - X3 * JPG_F1961;
        JpgPB(Q)^     := JpgRl[((T10 + T3) shr 18) And 1023];
        JpgPB(Q + 7)^ := JpgRl[((T10 - T3) shr 18) And 1023];
        JpgPB(Q + 1)^ := JpgRl[((T11 + T2) shr 18) And 1023];
        JpgPB(Q + 6)^ := JpgRl[((T11 - T2) shr 18) And 1023];
        JpgPB(Q + 2)^ := JpgRl[((T12 + T1) shr 18) And 1023];
        JpgPB(Q + 5)^ := JpgRl[((T12 - T1) shr 18) And 1023];
        JpgPB(Q + 3)^ := JpgRl[((T13 + T0) shr 18) And 1023];
        JpgPB(Q + 4)^ := JpgRl[((T13 - T0) shr 18) And 1023];
        W := W + 32;
        Q := Q + 16;
      End;
  Else
    For I := 1 To 8 Do
    Begin
      Z2 := JpgPL(W + 8)^;
      Z3 := JpgPL(W + 24)^;
      Z1 := (Z2 + Z3) * JPG_F0541;
      T2 := Z1 - Z3 * JPG_F1847;
      T3 := Z1 + Z2 * JPG_F0765;
      Z2 := JpgPL(W)^;
      Z3 := JpgPL(W + 16)^;
      T0 := ((Z2 + Z3) shl 13) + JPG_R18;
      T1 := ((Z2 - Z3) shl 13) + JPG_R18;
      T10 := T0 + T3;
      T13 := T0 - T3;
      T11 := T1 + T2;
      T12 := T1 - T2;
      T0 := JpgPL(W + 28)^;
      T1 := JpgPL(W + 20)^;
      T2 := JpgPL(W + 12)^;
      T3 := JpgPL(W + 4)^;
      Z1 := T0 + T3;
      Z2 := T1 + T2;
      Z3 := T0 + T2;
      Z4 := T1 + T3;
      Z5 := (Z3 + Z4) * JPG_F1175;
      T0 := T0 * JPG_F0298;
      T1 := T1 * JPG_F2053;
      T2 := T2 * JPG_F3072;
      T3 := T3 * JPG_F1501;
      Z1 := -Z1 * JPG_F0899;
      Z2 := -Z2 * JPG_F2562;
      Z3 := Z5 - Z3 * JPG_F1961;
      Z4 := Z5 - Z4 * JPG_F0390;
      T0 := T0 + Z1 + Z3;
      T1 := T1 + Z2 + Z4;
      T2 := T2 + Z2 + Z3;
      T3 := T3 + Z1 + Z4;
      JpgPB(Q)^     := JpgRl[((T10 + T3) shr 18) And 1023];
      JpgPB(Q + 7)^ := JpgRl[((T10 - T3) shr 18) And 1023];
      JpgPB(Q + 1)^ := JpgRl[((T11 + T2) shr 18) And 1023];
      JpgPB(Q + 6)^ := JpgRl[((T11 - T2) shr 18) And 1023];
      JpgPB(Q + 2)^ := JpgRl[((T12 + T1) shr 18) And 1023];
      JpgPB(Q + 5)^ := JpgRl[((T12 - T1) shr 18) And 1023];
      JpgPB(Q + 3)^ := JpgRl[((T13 + T0) shr 18) And 1023];
      JpgPB(Q + 4)^ := JpgRl[((T13 - T0) shr 18) And 1023];
      W := W + 32;
      Q := Q + 16;
    End;
  End;
End;

{ IDCT reduite 4x4 (IJG jidctred) : image au 1/2. Comme pour JpgIdct8,
  les cas ou des entrees sont nulles sont regroupes sans changer le
  resultat. La colonne 4 n'est jamais lue. }
Procedure JpgIdct4(Bk, O : LongInt);
Var P, Q, W, I, M, Ma, Mc, M2, M4, Bt, V, Kc, Big : LongInt;
    X1, X2, X3, T0, T2, T10, T12, Z1, Z2, Z3, Z4 : LongInt;
Begin
  P := JpgACf + (Bk shl 8);
  Q := JpgASm + O;
  If JpgNzN[Bk] = 0 Then
  Begin
    V := JpgRl4[((JpgPL(P)^ + JPG_R3) shr 3) And 1023];
    JpgPL(Q)^ := V;
    JpgPL(Q + 16)^ := V;
    JpgPL(Q + 32)^ := V;
    JpgPL(Q + 48)^ := V;
    Exit;
  End;
  M := JpgBMk[Bk];
  Big := 0;
  If JpgBSa[Bk] > 11000 Then
  Begin
    Big := 1;
    JpgBig(Bk);
  End;
  Ma := M And $EF;          { colonne 4 ignoree }
  Mc := (M shr 8) And 255;
  M2 := (M shr 16) And 255;
  M4 := (M shr 24) And 255;
  If Ma = 1 Then Kc := 1
  Else If (Ma And $FC) = 0 Then Kc := 2
  Else If (Ma And $F0) = 0 Then Kc := 4
  Else Kc := 8;
  W := JpgAWs;
  Bt := 1;
  For I := 1 To Kc Do
  Begin
    If Bt = 16 Then
    Else If (Ma And Bt) = 0 Then
    Begin
      JpgPL(W)^ := 0; JpgPL(W + 32)^ := 0; JpgPL(W + 64)^ := 0; JpgPL(W + 96)^ := 0;
    End
    Else If (Mc And Bt) = 0 Then
    Begin
      V := JpgPL(P)^ shl 2;
      JpgPL(W)^ := V; JpgPL(W + 32)^ := V; JpgPL(W + 64)^ := V; JpgPL(W + 96)^ := V;
    End
    Else If (M2 And Bt) = 0 Then
    Begin
      T0 := (JpgPL(P)^ shl 14) + JPG_B12;
      X1 := JpgPL(P + 32)^;
      Z1 := X1 * JPG_F2562;
      Z2 := X1 * JPG_F1061;
      JpgPL(W)^      := ((T0 + Z1) shr 12) - JPG_B12S;
      JpgPL(W + 96)^ := ((T0 - Z1) shr 12) - JPG_B12S;
      JpgPL(W + 32)^ := ((T0 + Z2) shr 12) - JPG_B12S;
      JpgPL(W + 64)^ := ((T0 - Z2) shr 12) - JPG_B12S;
    End
    Else If (M4 And Bt) = 0 Then
    Begin
      T0 := (JpgPL(P)^ shl 14) + JPG_B12;
      X1 := JpgPL(P + 32)^;
      X2 := JpgPL(P + 64)^;
      X3 := JpgPL(P + 96)^;
      T2 := X2 * JPG_F1847;
      T10 := T0 + T2;
      T12 := T0 - T2;
      T0 := X1 * JPG_F1061 - X3 * JPG_F2172;
      T2 := X3 * JPG_F0899 + X1 * JPG_F2562;
      JpgPL(W)^      := ((T10 + T2) shr 12) - JPG_B12S;
      JpgPL(W + 96)^ := ((T10 - T2) shr 12) - JPG_B12S;
      JpgPL(W + 32)^ := ((T12 + T0) shr 12) - JPG_B12S;
      JpgPL(W + 64)^ := ((T12 - T0) shr 12) - JPG_B12S;
    End
    Else
    Begin
      T0 := (JpgPL(P)^ shl 14) + JPG_B12;
      T2 := JpgPL(P + 64)^ * JPG_F1847 - JpgPL(P + 192)^ * JPG_F0765;
      T10 := T0 + T2;
      T12 := T0 - T2;
      Z1 := JpgPL(P + 224)^;
      Z2 := JpgPL(P + 160)^;
      Z3 := JpgPL(P + 96)^;
      Z4 := JpgPL(P + 32)^;
      T0 := Z2 * JPG_F1451 + Z4 * JPG_F1061 - Z1 * JPG_F0211 - Z3 * JPG_F2172;
      T2 := Z3 * JPG_F0899 + Z4 * JPG_F2562 - Z1 * JPG_F0509 - Z2 * JPG_F0601;
      JpgPL(W)^      := ((T10 + T2) shr 12) - JPG_B12S;
      JpgPL(W + 96)^ := ((T10 - T2) shr 12) - JPG_B12S;
      JpgPL(W + 32)^ := ((T12 + T0) shr 12) - JPG_B12S;
      JpgPL(W + 64)^ := ((T12 - T0) shr 12) - JPG_B12S;
    End;
    P := P + 4;
    W := W + 4;
    Bt := Bt shl 1;
  End;
  If Big <> 0 Then JpgWsClamp;
  W := JpgAWs;
  For I := 1 To 4 Do
  Begin
    Case Kc Of
      1 :
        JpgPL(Q)^ := JpgRl4[((JpgPL(W)^ + JPG_R5) shr 5) And 1023];
      2 :
        Begin
          T0 := (JpgPL(W)^ shl 14) + JPG_R19;
          X1 := JpgPL(W + 4)^;
          Z1 := X1 * JPG_F2562;
          Z2 := X1 * JPG_F1061;
          JpgPB(Q)^     := JpgRl[((T0 + Z1) shr 19) And 1023];
          JpgPB(Q + 3)^ := JpgRl[((T0 - Z1) shr 19) And 1023];
          JpgPB(Q + 1)^ := JpgRl[((T0 + Z2) shr 19) And 1023];
          JpgPB(Q + 2)^ := JpgRl[((T0 - Z2) shr 19) And 1023];
        End;
      4 :
        Begin
          T0 := (JpgPL(W)^ shl 14) + JPG_R19;
          X1 := JpgPL(W + 4)^;
          X3 := JpgPL(W + 12)^;
          T2 := JpgPL(W + 8)^ * JPG_F1847;
          T10 := T0 + T2;
          T12 := T0 - T2;
          T0 := X1 * JPG_F1061 - X3 * JPG_F2172;
          T2 := X3 * JPG_F0899 + X1 * JPG_F2562;
          JpgPB(Q)^     := JpgRl[((T10 + T2) shr 19) And 1023];
          JpgPB(Q + 3)^ := JpgRl[((T10 - T2) shr 19) And 1023];
          JpgPB(Q + 1)^ := JpgRl[((T12 + T0) shr 19) And 1023];
          JpgPB(Q + 2)^ := JpgRl[((T12 - T0) shr 19) And 1023];
        End;
    Else
      Begin
        T0 := (JpgPL(W)^ shl 14) + JPG_R19;
        T2 := JpgPL(W + 8)^ * JPG_F1847 - JpgPL(W + 24)^ * JPG_F0765;
        T10 := T0 + T2;
        T12 := T0 - T2;
        Z1 := JpgPL(W + 28)^;
        Z2 := JpgPL(W + 20)^;
        Z3 := JpgPL(W + 12)^;
        Z4 := JpgPL(W + 4)^;
        T0 := Z2 * JPG_F1451 + Z4 * JPG_F1061 - Z1 * JPG_F0211 - Z3 * JPG_F2172;
        T2 := Z3 * JPG_F0899 + Z4 * JPG_F2562 - Z1 * JPG_F0509 - Z2 * JPG_F0601;
        JpgPB(Q)^     := JpgRl[((T10 + T2) shr 19) And 1023];
        JpgPB(Q + 3)^ := JpgRl[((T10 - T2) shr 19) And 1023];
        JpgPB(Q + 1)^ := JpgRl[((T12 + T0) shr 19) And 1023];
        JpgPB(Q + 2)^ := JpgRl[((T12 - T0) shr 19) And 1023];
      End;
    End;
    W := W + 32;
    Q := Q + 16;
  End;
End;

{ IDCT reduite 2x2 (IJG jidctred) : image au 1/4 }
Procedure JpgIdct2(Bk, O : LongInt);
Var Cf, I, P, W, Ma, Mc, V, T0, T10, Big : LongInt;
Begin
  Cf := Bk shl 6;
  If JpgNzN[Bk] = 0 Then
  Begin
    V := JpgRl[((JpgCf[Cf] + JPG_R3) shr 3) And 1023];
    JpgSm[O] := V; JpgSm[O + 1] := V; JpgSm[O + 16] := V; JpgSm[O + 17] := V;
    Exit;
  End;
  Ma := JpgBMk[Bk] And 255;
  Mc := (JpgBMk[Bk] shr 8) And 255;
  Big := 0;
  If JpgBSa[Bk] > 11000 Then
  Begin
    Big := 1;
    JpgBig(Bk);
  End;
  For I := 0 To 7 Do
  Begin
    If (I = 2) Or (I = 4) Or (I = 6) Then Continue;
    P := Cf + I;
    If (Ma And (1 shl I)) = 0 Then
    Begin
      JpgWs[I] := 0;
      JpgWs[I + 8] := 0;
    End
    Else If (Mc And (1 shl I)) = 0 Then
    Begin
      V := JpgCf[P] shl 2;
      JpgWs[I] := V;
      JpgWs[I + 8] := V;
    End
    Else
    Begin
      T10 := JpgCf[P] shl 15;
      T0 := JpgCf[P + 56] * (-JPG_F0720) + JpgCf[P + 40] * JPG_F0850
          - JpgCf[P + 24] * JPG_F1272 + JpgCf[P + 8] * JPG_F3624;
      JpgWs[I]     := ((T10 + T0 + JPG_B13) shr 13) - JPG_B13S;
      JpgWs[I + 8] := ((T10 - T0 + JPG_B13) shr 13) - JPG_B13S;
    End;
  End;
  If Big <> 0 Then JpgWsClamp;
  W := 0;
  For I := 0 To 1 Do
  Begin
    T10 := JpgWs[W] shl 15;
    T0 := JpgWs[W + 7] * (-JPG_F0720) + JpgWs[W + 5] * JPG_F0850
        - JpgWs[W + 3] * JPG_F1272 + JpgWs[W + 1] * JPG_F3624;
    JpgSm[O]     := JpgRl[((T10 + T0 + JPG_R20) shr 20) And 1023];
    JpgSm[O + 1] := JpgRl[((T10 - T0 + JPG_R20) shr 20) And 1023];
    W := W + 8;
    O := O + 16;
  End;
End;

{ ecrit le MCU (JpgSm) en BGR : X0, Y0 en points de sortie, Wd x Ht.
  JpgCbB[Cb] et JpgCrR[Cr] sont des adresses dans JpgClip : le point vaut
  JpgPB(adresse + Y)^, sans autre calcul. }
Procedure JpgPutMcu(X0, Y0, Wd, Ht : LongInt);
Var J, I, D, Ys, Cs, Y, Cb, Cr, Pr, Pg, Pb, Np, Ac : LongInt;
Begin
  Ac := JpgAClip;
  Np := Wd shr 1;
  For J := 0 To Ht - 1 Do
  Begin
    If (JpgOFl And JPG_FL_BOTTOMUP) <> 0 Then
      D := JpgODst + (JpgOEh - 1 - Y0 - J) * JpgOStr + X0 * 3
    Else
      D := JpgODst + (Y0 + J) * JpgOStr + X0 * 3;
    Ys := JpgASm + (J shl 4);
    Case JpgCvM Of
      0 : { gris }
        For I := 1 To Wd Do
        Begin
          Y := JpgPB(Ys)^;
          JpgPB(D)^ := Y;
          JpgPB(D + 1)^ := Y;
          JpgPB(D + 2)^ := Y;
          D := D + 3;
          Ys := Ys + 1;
        End;
      1 : { chrominance a demi-largeur (4:2:2, 4:2:0) : par paires }
        Begin
          Cs := JpgASm + 256 + ((J shr JpgShY) shl 4);
          For I := 1 To Np Do
          Begin
            Cb := JpgPB(Cs)^;
            Cr := JpgPB(Cs + 256)^;
            Pb := JpgCbB[Cb];
            Pg := ((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac;
            Pr := JpgCrR[Cr];
            Y := JpgPB(Ys)^;
            JpgPB(D)^ := JpgPB(Pb + Y)^;
            JpgPB(D + 1)^ := JpgPB(Pg + Y)^;
            JpgPB(D + 2)^ := JpgPB(Pr + Y)^;
            Y := JpgPB(Ys + 1)^;
            JpgPB(D + 3)^ := JpgPB(Pb + Y)^;
            JpgPB(D + 4)^ := JpgPB(Pg + Y)^;
            JpgPB(D + 5)^ := JpgPB(Pr + Y)^;
            D := D + 6;
            Ys := Ys + 2;
            Cs := Cs + 1;
          End;
          If (Wd And 1) <> 0 Then
          Begin
            Cb := JpgPB(Cs)^;
            Cr := JpgPB(Cs + 256)^;
            Y := JpgPB(Ys)^;
            JpgPB(D)^ := JpgPB(JpgCbB[Cb] + Y)^;
            JpgPB(D + 1)^ := JpgPB(((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac + Y)^;
            JpgPB(D + 2)^ := JpgPB(JpgCrR[Cr] + Y)^;
          End;
        End;
      2 : { chrominance pleine largeur (4:4:4, 4:4:0) }
        Begin
          Cs := JpgASm + 256 + ((J shr JpgShY) shl 4);
          For I := 1 To Wd Do
          Begin
            Cb := JpgPB(Cs)^;
            Cr := JpgPB(Cs + 256)^;
            Y := JpgPB(Ys)^;
            JpgPB(D)^ := JpgPB(JpgCbB[Cb] + Y)^;
            JpgPB(D + 1)^ := JpgPB(((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac + Y)^;
            JpgPB(D + 2)^ := JpgPB(JpgCrR[Cr] + Y)^;
            D := D + 3;
            Ys := Ys + 1;
            Cs := Cs + 1;
          End;
        End;
    Else
      { cas general : chaque composante a ses facteurs }
      For I := 0 To Wd - 1 Do
      Begin
        Y := JpgSm[((J shr JpgSy[0]) shl 4) + (I shr JpgSx[0])];
        Cb := JpgSm[256 + ((J shr JpgSy[1]) shl 4) + (I shr JpgSx[1])];
        Cr := JpgSm[512 + ((J shr JpgSy[2]) shl 4) + (I shr JpgSx[2])];
        JpgPB(D)^ := JpgPB(JpgCbB[Cb] + Y)^;
        JpgPB(D + 1)^ := JpgPB(((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac + Y)^;
        JpgPB(D + 2)^ := JpgPB(JpgCrR[Cr] + Y)^;
        D := D + 3;
      End;
    End;
  End;
End;

{ fin d'intervalle : cherche le RSTn suivant ; resultat n ou -1 }
Function JpgNextRst : LongInt;
Var P, M : LongInt;
Begin
  JpgBB := 0;
  JpgBN := 0;
  JpgBF := 0;
  JpgBM := 0;
  JpgBErr := 0;
  JpgPred[0] := 0;
  JpgPred[1] := 0;
  JpgPred[2] := 0;
  JpgPred[3] := 0;
  JpgNextRst := -1;
  P := JpgBP;
  While P + 1 < JpgBE Do
  Begin
    If JpgPB(P)^ = $FF Then
    Begin
      M := JpgPB(P + 1)^;
      If (M >= $D0) And (M <= $D7) Then
      Begin
        JpgBP := P + 2;
        JpgNextRst := M - $D0;
        Exit;
      End;
      If M = $D9 Then Break;
    End;
    P := P + 1;
  End;
  JpgBP := P;
End;

Function JpgDecode(Src, Len, Dst, Stride, MaxW, MaxH, Scale, Flags : LongInt) : LongInt;
Var R, Bs, Mw, Mh, Mx, My, Ew, Eh, Need, N, Mxx, Myy, Good, Bad : LongInt;
    Ri, RCnt, Intv, J, B, C, S, Bx, By, X0, Y0, Wd, Ht : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  JpgDecode := JPG_ERR_PARAM;
  If (Src = 0) Or (Len < 4) Or (Dst = 0) Or (Stride < 3) Or (MaxW < 1) Or (MaxH < 1) Then Exit;
  Case Scale Of
    1 : Bs := 8;
    2 : Bs := 4;
    4 : Bs := 2;
    8 : Bs := 1;
  Else
    Exit;
  End;
  R := JpgParse(Src, Len, 1);
  If R <> JPG_OK Then
  Begin
    JpgDecode := R;
    Exit;
  End;
  { disposition du MCU }
  Mw := JpgHmax * Bs;
  Mh := JpgVmax * Bs;
  Mx := (JpgW + JpgHmax * 8 - 1) Div (JpgHmax * 8);
  My := (JpgH + JpgVmax * 8 - 1) Div (JpgVmax * 8);
  Ew := (JpgW + Scale - 1) Div Scale;
  Eh := (JpgH + Scale - 1) Div Scale;
  If Ew > MaxW Then Ew := MaxW;
  If Ew > Stride Div 3 Then Ew := Stride Div 3;
  If Eh > MaxH Then Eh := MaxH;
  Need := (Eh + Mh - 1) Div Mh;
  If Need > My Then Need := My;
  Need := Need * Mx;
  { facteurs de repetition de chaque composante ; en image reduite, une
    chrominance sous-echantillonnee dans les deux sens (4:2:0) passe par
    une IDCT deux fois plus grande au lieu d'etre repetee (comme l'IJG) }
  For C := 0 To 3 Do
  Begin
    JpgSx[C] := 0;
    JpgSy[C] := 0;
    JpgCz[C] := Bs;
  End;
  For C := 0 To JpgNc - 1 Do
  Begin
    If JpgCH[C] < JpgHmax Then JpgSx[C] := 1;
    If JpgCV[C] < JpgVmax Then JpgSy[C] := 1;
    If (Bs < 8) And (JpgSx[C] = 1) And (JpgSy[C] = 1) Then
    Begin
      JpgSx[C] := 0;
      JpgSy[C] := 0;
      JpgCz[C] := Bs * 2;
    End;
  End;
  B := 0;
  For S := 0 To JpgSNs - 1 Do
  Begin
    C := JpgSC[S];
    For By := 0 To JpgCV[C] - 1 Do
      For Bx := 0 To JpgCH[C] - 1 Do
        If B < 12 Then
        Begin
          JpgPlC[B] := C;
          JpgPlS[B] := JpgCz[C];
          If JpgCz[C] = 1 Then JpgPlZ[B] := 1 Else JpgPlZ[B] := 0;
          JpgPlO[B] := (C shl 8) + ((By * JpgCz[C]) shl 4) + Bx * JpgCz[C];
          JpgPlD[B] := JpgCTd[C];
          JpgPlA[B] := 4 + JpgCTa[C];
          JpgPlQ[B] := JpgCTq[C] shl 6;
          B := B + 1;
        End;
  End;
  JpgNb := B;
  { conversion des couleurs }
  If JpgNc = 1 Then JpgCvM := 0
  Else If (JpgSx[0] = 0) And (JpgSy[0] = 0) And (JpgSx[1] = JpgSx[2]) And (JpgSy[1] = JpgSy[2]) Then
  Begin
    JpgCvM := 2 - JpgSx[1];
    JpgShY := JpgSy[1];
  End
  Else JpgCvM := 3;
  JpgODst := Dst;
  JpgOStr := Stride;
  JpgOEh := Eh;
  JpgOFl := Flags;
  { donnees compressees }
  JpgBP := JpgEnt;
  JpgBE := Src + Len;
  JpgBB := 0;
  JpgBN := 0;
  JpgBF := 0;
  JpgBM := 0;
  JpgBErr := 0;
  For C := 0 To 3 Do JpgPred[C] := 0;
  Ri := JpgDri;
  RCnt := Ri;
  Intv := 0;
  N := 0;
  Mxx := 0;
  Myy := 0;
  Good := 0;
  Bad := 0;
  While N < Need Do
  Begin
    For B := 0 To JpgNb - 1 Do
      JpgDecBlk(B, JpgPlD[B], JpgPlA[B], JpgPlQ[B], JpgPlC[B], JpgPlZ[B]);
    If (JpgBErr = 0) And (JpgBN >= JpgBF) Then
    Begin
      X0 := Mxx * Mw;
      If X0 < Ew Then
      Begin
        For B := 0 To JpgNb - 1 Do
        Begin
          Case JpgPlS[B] Of
            8 : JpgIdct8(B, JpgPlO[B]);
            4 : JpgIdct4(B, JpgPlO[B]);
            2 : JpgIdct2(B, JpgPlO[B]);
          Else
            JpgSm[JpgPlO[B]] := JpgRl[((JpgCf[B shl 6] + JPG_R3) shr 3) And 1023];
          End;
          JpgClrBlk(B);
        End;
        Wd := Ew - X0;
        If Wd > Mw Then Wd := Mw;
        Y0 := Myy * Mh;
        Ht := Eh - Y0;
        If Ht > Mh Then Ht := Mh;
        JpgPutMcu(X0, Y0, Wd, Ht);
      End
      Else
        For B := 0 To JpgNb - 1 Do JpgClrBlk(B);
      Good := Good + 1;
    End
    Else
    Begin
      For B := 0 To JpgNb - 1 Do JpgClrBlk(B);
      Bad := 1;
      If Ri = 0 Then Break;
      { on abandonne la fin de l'intervalle courant }
      N := (Intv + 1) * Ri - 1;
      RCnt := 1;
    End;
    N := N + 1;
    Mxx := Mxx + 1;
    If Mxx >= Mx Then
    Begin
      Mxx := 0;
      Myy := Myy + 1;
      JpgYield;
    End;
    If Ri > 0 Then
    Begin
      RCnt := RCnt - 1;
      If (RCnt <= 0) And (N < Need) Then
      Begin
        J := JpgNextRst;
        If J < 0 Then
        Begin
          Bad := 1;
          Break;
        End;
        { RSTn suit l'intervalle n (modulo 8) : intervalles perdus ? }
        J := Intv + 1 + ((J - Intv) And 7);
        If J <> Intv + 1 Then Bad := 1;
        Intv := J;
        N := J * Ri;
        RCnt := Ri;
        Mxx := N Mod Mx;
        Myy := N Div Mx;
      End;
    End;
  End;
  If Bad = 0 Then JpgDecode := JPG_OK
  Else If Good > 0 Then JpgDecode := Good
  Else JpgDecode := JPG_ERR_DATA;
End;

{ ---- trames non compressees (video BT.601, Y de 16 a 235) ---- }

Procedure Yuy2ToBgr(Src, W, H, SrcStride, Dst, DstStride, Scale, Flags : LongInt);
Var Ow, Oh, X, Y, S, D, Yy, U, V, Rr, Gg, Bb, St : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  W := W And (Not 1);
  If (Src = 0) Or (Dst = 0) Or (W < 2) Or (H < 1) Or (SrcStride < 2 * W) Or (DstStride < 3) Then Exit;
  If (Scale <> 2) And (Scale <> 4) And (Scale <> 8) Then Scale := 1;
  Ow := (W + Scale - 1) Div Scale;
  Oh := (H + Scale - 1) Div Scale;
  If Ow > DstStride Div 3 Then Ow := DstStride Div 3;
  St := Scale * 2;
  For Y := 0 To Oh - 1 Do
  Begin
    If (Y And 15) = 15 Then JpgYield;
    S := Src + Y * Scale * SrcStride;
    If (Flags And JPG_FL_BOTTOMUP) <> 0 Then D := Dst + (Oh - 1 - Y) * DstStride
    Else D := Dst + Y * DstStride;
    If Scale = 1 Then
    Begin
      X := 0;
      While X < Ow Do
      Begin
        U := JpgPB(S + 1)^;
        V := JpgPB(S + 3)^;
        Rr := JpgVRv[V];
        Gg := JpgVGu[U] + JpgVGv[V];
        Bb := JpgVBu[U];
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + Bb) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + Gg) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + Rr) shr 8];
        If X + 1 < Ow Then
        Begin
          Yy := JpgVY[JpgPB(S + 2)^];
          JpgPB(D + 3)^ := JpgClip[(Yy + Bb) shr 8];
          JpgPB(D + 4)^ := JpgClip[(Yy + Gg) shr 8];
          JpgPB(D + 5)^ := JpgClip[(Yy + Rr) shr 8];
        End;
        S := S + 4;
        D := D + 6;
        X := X + 2;
      End;
    End
    Else
      For X := 0 To Ow - 1 Do
      Begin
        U := JpgPB(S + 1)^;
        V := JpgPB(S + 3)^;
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + JpgVBu[U]) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + JpgVGu[U] + JpgVGv[V]) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + JpgVRv[V]) shr 8];
        S := S + St;
        D := D + 3;
      End;
  End;
End;

Procedure Nv12ToBgr(Src, W, H, Dst, DstStride, Scale, Flags : LongInt);
Var Ow, Oh, X, Y, Sy, S, C, D, Yy, U, V, Rr, Gg, Bb : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  W := W And (Not 1);
  H := H And (Not 1);
  If (Src = 0) Or (Dst = 0) Or (W < 2) Or (H < 2) Or (DstStride < 3) Then Exit;
  If (Scale <> 2) And (Scale <> 4) And (Scale <> 8) Then Scale := 1;
  Ow := (W + Scale - 1) Div Scale;
  Oh := (H + Scale - 1) Div Scale;
  If Ow > DstStride Div 3 Then Ow := DstStride Div 3;
  For Y := 0 To Oh - 1 Do
  Begin
    If (Y And 15) = 15 Then JpgYield;
    Sy := Y * Scale;
    S := Src + Sy * W;
    C := Src + W * H + (Sy shr 1) * W;
    If (Flags And JPG_FL_BOTTOMUP) <> 0 Then D := Dst + (Oh - 1 - Y) * DstStride
    Else D := Dst + Y * DstStride;
    If Scale = 1 Then
    Begin
      X := 0;
      While X < Ow Do
      Begin
        U := JpgPB(C)^;
        V := JpgPB(C + 1)^;
        Rr := JpgVRv[V];
        Gg := JpgVGu[U] + JpgVGv[V];
        Bb := JpgVBu[U];
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + Bb) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + Gg) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + Rr) shr 8];
        If X + 1 < Ow Then
        Begin
          Yy := JpgVY[JpgPB(S + 1)^];
          JpgPB(D + 3)^ := JpgClip[(Yy + Bb) shr 8];
          JpgPB(D + 4)^ := JpgClip[(Yy + Gg) shr 8];
          JpgPB(D + 5)^ := JpgClip[(Yy + Rr) shr 8];
        End;
        S := S + 2;
        C := C + 2;
        D := D + 6;
        X := X + 2;
      End;
    End
    Else
      For X := 0 To Ow - 1 Do
      Begin
        U := JpgPB(C)^;
        V := JpgPB(C + 1)^;
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + JpgVBu[U]) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + JpgVGu[U] + JpgVGv[V]) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + JpgVRv[V]) shr 8];
        S := S + Scale;
        C := C + Scale;
        D := D + 3;
      End;
  End;
End;

{ ==== JPEG : fin ==== }

{ ==================================================================== }
{ Cameras                                                               }
{ ==================================================================== }

Var
  AutoStart : Boolean;
  StatMsg : String[80];
  StatMsgT : LongInt;

Function CamTitle : String;
Var S : String;
Begin
  S := ZStr(LongInt(@CInfo) + 192, 63);
  If S = '' Then S := 'Cam'#130'ra USB';
  CamTitle := S;
End;

Function NIvOf(M : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := ModeI[M][6];
  If N > 4 Then N := 4;
  If N < 0 Then N := 0;
  NIvOf := N;
End;

{ intervalle choisi (0 : celui du mode par defaut) }
Function IvOf(M, K : LongInt) : LongInt;
Begin
  If (K >= 0) And (K < NIvOf(M)) Then IvOf := ModeI[M][12 + K] Else IvOf := 0;
End;

Function ModeDesc(M : LongInt) : String;
Begin
  ModeDesc := FmtName(ModeI[M][0], ModeI[M][11]) + ' ' + IStr(ModeI[M][3]) + ' x ' + IStr(ModeI[M][4]);
End;

{ format prefere : MJPEG 640 x 480, sinon le plus grand MJPEG d'au plus
  640 points de large, sinon le premier format affichable }
Function PrefMode : LongInt;
Var K, B : LongInt;
Begin
  B := -1;
  For K := 0 To NModes - 1 Do
    If (ModeI[K][0] = FT_MJPEG) And (ModeI[K][3] = 640) And (ModeI[K][4] = 480) Then
      If B < 0 Then B := K;
  If B < 0 Then
    For K := 0 To NModes - 1 Do
      If (ModeI[K][0] = FT_MJPEG) And (ModeI[K][3] <= 640) Then
        If (B < 0) Or (ModeI[K][3] * ModeI[K][4] > ModeI[B][3] * ModeI[B][4]) Then B := K;
  If B < 0 Then
    For K := 0 To NModes - 1 Do
      If Decodable(ModeI[K][0]) And (B < 0) Then B := K;
  If B < 0 Then B := 0;
  PrefMode := B;
End;

Procedure ClearImage;
Begin
  BgrW[0] := 0; BgrW[1] := 0; BgrH[0] := 0; BgrH[1] := 0;
  Inc(FrameSeq);
  RawLen := 0;
End;

{ fiche, modes, reglages de bande et descripteur de la camera choisie }
Procedure LoadCamData;
Var K : LongInt;
Begin
  FillChar(CInfo, SizeOf(CInfo), 0);
  NModes := 0; NAlts := 0; DescLen := 0; CInfoRc := -20;
  If CamReady And (CurCam < NCams) Then
  Begin
    CInfoRc := CC(FInfo, CurCam, LongInt(@CInfo), 0, 0);
    NModes := CC(FModeCount, CurCam, 0, 0, 0);
    If NModes > 64 Then NModes := 64;
    If NModes < 0 Then NModes := 0;
    For K := 0 To NModes - 1 Do Dummy := CC(FMode, CurCam, K, LongInt(@ModeI[K]), 0);
    NAlts := CC(FAltCount, CurCam, 0, 0, 0);
    If NAlts > 16 Then NAlts := 16;
    If NAlts < 0 Then NAlts := 0;
    For K := 0 To NAlts - 1 Do Dummy := CC(FAlt, CurCam, K, LongInt(@AltI[K]), 0);
    DescLen := CC(FDesc, CurCam, LongInt(@DescBuf), SizeOf(DescBuf), 0);
    If DescLen < 0 Then DescLen := 0;
  End;
  If CInfo[0] <> CurHdl Then
  Begin
    { autre camera : reglages a relire, format prefere, image effacee }
    CurHdl := CInfo[0];
    CtlLoaded := False;
    SelMode := PrefMode;
    SelIv := 0;
    ClearImage;
  End;
  If SelMode >= NModes Then SelMode := 0;
End;

Function CamSig(N : LongInt) : LongInt;
Var K, S : LongInt; T : Array[0..127] Of LongInt;
Begin
  S := 0;
  For K := 0 To N - 1 Do
  Begin
    Dummy := CC(FInfo, K, LongInt(@T), 0, 0);
    S := S + T[0] * (K + 1) + T[30] * 7;
  End;
  CamSig := S;
End;

{ apres une recherche : retrouver la camera choisie (par sa poignee) }
Procedure Resync;
Var K, Found : LongInt; T : Array[0..127] Of LongInt;
Begin
  Found := -1;
  If CurHdl <> 0 Then
    For K := 0 To NCams - 1 Do
    Begin
      Dummy := CC(FInfo, K, LongInt(@T), 0, 0);
      If T[0] = CurHdl Then Found := K;
    End;
  If Found >= 0 Then CurCam := Found
  Else If CurCam >= NCams Then CurCam := 0;
  If Running Then WkCam := CurCam;
  LoadCamData;
End;

Procedure Rescan;
Begin
  If DllState = 0 Then
  Begin
    LoadDll;
    CamStartup;
  End
  Else If (DllState = 2) And (OpenRc < 0) Then CamStartup;
  NCams := 0;
  If CamReady Then
  Begin
    NCams := CC(FScan, 0, 0, 0, 0);
    If NCams < 0 Then NCams := 0;
    ScanSig := CamSig(NCams);
  End;
  Resync;
End;

{ ==================================================================== }
{ Flux                                                                  }
{ ==================================================================== }

Procedure RefreshStats;
Var T, N : LongInt;
Begin
  If CamReady And (CurCam < NCams) Then
  Begin
    Dummy := CC(FInfo, CurCam, LongInt(@CInfo), 0, 0);
    If Running Then Dummy := CC(FStats, CurCam, LongInt(@CStat), 0, 0);
  End;
  T := MsNow;
  If T - DecT0 >= 1000 Then
  Begin
    N := DecOk + DecPart;
    DecFps10 := (N - DecN0) * 10000 Div (T - DecT0);
    DecN0 := N; DecT0 := T;
  End;
End;

Procedure StopStream;
Begin
  If Not Running Then Exit;
  WkRun := 0; WkCam := -1; Inc(WkGen);
  Dummy := CC(FStop, CurCam, 0, 0, 0);
  Running := False;
  RefreshStats;
End;

{ demarre le mode M avec la cadence K (indice dans la liste) ; rend 0 ou
  le code d'erreur de CamStart }
Function StartStream(M, K : LongInt) : LongInt;
Var R : LongInt;
Begin
  StartStream := -20;
  If (Not CamReady) Or (NCams = 0) Or (M < 0) Or (M >= NModes) Then Exit;
  StopStream;
  R := CC(FStart, CurCam, M, IvOf(M, K), 0);
  RunErr := R;
  If R < 0 Then
  Begin
    StartStream := R;
    RefreshStats;
    Exit;
  End;
  Running := True;
  RunMode := M; RunIv := IvOf(M, K);
  StartT := MsNow;
  DecOk := 0; DecPart := 0; DecErr := 0; DecSkip := 0; DecMs := 0; DecFps10 := 0;
  DecN0 := 0; DecT0 := StartT; RawFrames := 0;
  FillChar(CStat, SizeOf(CStat), 0);
  ClearImage;
  Inc(WkGen); WkErr := 0; WkCam := CurCam; WkRun := 1;
  Dummy := CC(FInfo, CurCam, LongInt(@CInfo), 0, 0);
  If RunIv = 0 Then RunIv := CInfo[19];
  StartStream := 0;
End;

{ ==================================================================== }
{ Fil de calcul : flux, decodage, photo                                 }
{ ==================================================================== }

Function GrowRaw(N : LongInt) : Boolean;
Var A : LongInt;
Begin
  GrowRaw := False;
  N := (N + 65535) And Not 65535;
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  If A = 0 Then Exit;
  If RawBuf <> 0 Then Dummy := DosFreeMem(RawBuf);
  RawBuf := A; RawCap := N; RawLen := 0;
  GrowRaw := True;
End;

{ taille reelle de l'image : celle de l'en-tete JPEG s'il y en a une }
Procedure RealSize(Var W, H : LongInt);
Var JW, JH, Cp, Sp : LongInt;
Begin
  W := RawW; H := RawH;
  If RawFmt = FT_MJPEG Then
    If JpgInfo(RawBuf, RawLen, JW, JH, Cp, Sp) = 0 Then
      If (JW > 0) And (JH > 0) Then
      Begin
        W := JW; H := JH;
      End;
End;

{ convertit l'image brute en BGR 24 bits (lignes de bas en haut) dans
  Dst ; Sc : reduction 1, 2, 4 ou 8 ; rend < 0 en cas d'erreur }
Function Convert(Dst, W, H, Sc, MaxW, MaxH : LongInt) : LongInt;
Var Str, Hc, R : LongInt;
Begin
  Str := (MaxW * 3 + 3) And Not 3;
  R := -100;
  Case RawFmt Of
    FT_MJPEG : R := JpgDecode(RawBuf, RawLen, Dst, Str, MaxW, MaxH, Sc, JPG_FL_BOTTOMUP);
    FT_YUY2 :
      Begin
        Hc := MaxH * Sc;
        If Hc > H Then Hc := H;
        If RawLen >= W * Hc * 2 Then
        Begin
          Yuy2ToBgr(RawBuf, W, Hc, W * 2, Dst, Str, Sc, JPG_FL_BOTTOMUP);
          R := 0;
        End
        Else R := -7;
      End;
    FT_NV12 :
      If ((H + Sc - 1) Div Sc <= MaxH) And (RawLen >= W * H + W * H Div 2) Then
      Begin
        Nv12ToBgr(RawBuf, W, H, Dst, Str, Sc, JPG_FL_BOTTOMUP);
        R := 0;
      End
      Else R := -7;
  End;
  Convert := R;
End;

Procedure DecodeFrame;
Var B, Sc, W, H, W2, H2, R, T0 : LongInt;
Begin
  If Not Decodable(RawFmt) Then
  Begin
    Inc(DecSkip);
    Exit;
  End;
  B := 1 - Front;
  If BgrBuf[B] = 0 Then Exit;
  RealSize(W, H);
  Sc := 1;
  While ((W + Sc - 1) Div Sc > PrvMaxW) And (Sc < 8) Do Sc := Sc * 2;
  W2 := (W + Sc - 1) Div Sc;
  H2 := (H + Sc - 1) Div Sc;
  If W2 > PrvMaxW Then W2 := PrvMaxW;
  If H2 > PrvMaxH Then H2 := PrvMaxH;
  If (W2 < 1) Or (H2 < 1) Then Exit;
  T0 := MsNow;
  R := Convert(BgrBuf[B], W, H, Sc, W2, H2);
  If R >= 0 Then
  Begin
    BgrW[B] := W2; BgrH[B] := H2;
    Front := B;
    Inc(FrameSeq);
    If R > 0 Then Inc(DecPart) Else Inc(DecOk);
    DecMs := MsNow - T0;
  End
  Else Inc(DecErr);
End;

Function NewName(Ext : String) : String;
Var N : LongInt; S : String;
Begin
  S := 'C:\PHOTO999' + Ext;
  For N := 1 To 999 Do
  Begin
    S := 'C:\PHOTO' + Chr(48 + N Div 100) + Chr(48 + (N Div 10) Mod 10) + Chr(48 + N Mod 10) + Ext;
    If Not FileExists(S) Then
    Begin
      NewName := S;
      Exit;
    End;
  End;
  NewName := S;
End;

Procedure PutL(Var B : Array Of Byte; O, V : LongInt);
Begin
  B[O] := V And 255; B[O + 1] := (V Shr 8) And 255;
  B[O + 2] := (V Shr 16) And 255; B[O + 3] := (V Shr 24) And 255;
End;

{ photo en BMP 24 bits, taille reelle }
Function WriteBmp : LongInt;
Var W, H, St, Sz, A, R, Got, E : LongInt; F : File; Hd : Array[0..53] Of Byte;
Begin
  WriteBmp := -3;
  If Not Decodable(RawFmt) Then Exit;
  RealSize(W, H);
  If (W <= 0) Or (H <= 0) Or (W > 4096) Or (H > 4096) Then Exit;
  St := (W * 3 + 3) And Not 3;
  Sz := St * H;
  A := 0;
  If DosAllocMem(LongInt(@A), Sz, $13) <> 0 Then A := 0;
  If A = 0 Then
  Begin
    WriteBmp := -7;
    Exit;
  End;
  FillChar(PBytes(A)^, Sz, 0);
  R := Convert(A, W, H, 1, W, H);
  If R < 0 Then
  Begin
    Dummy := DosFreeMem(A);
    WriteBmp := -4;
    Exit;
  End;
  FillChar(Hd, SizeOf(Hd), 0);
  Hd[0] := Ord('B'); Hd[1] := Ord('M');
  PutL(Hd, 2, 54 + Sz);
  PutL(Hd, 10, 54);
  PutL(Hd, 14, 40);
  PutL(Hd, 18, W);
  PutL(Hd, 22, H);
  Hd[26] := 1; Hd[28] := 24;
  PutL(Hd, 34, Sz);
  PutL(Hd, 38, 2835); PutL(Hd, 42, 2835);
  PhotoName := NewName('.BMP');
  Assign(F, PhotoName);
  Rewrite(F, 1);
  E := IOResult;
  If E = 0 Then
  Begin
    BlockWrite(F, Hd, 54, Got);
    BlockWrite(F, PBytes(A)^, Sz, Got);
    E := IOResult;
    Close(F);
    If IOResult <> 0 Then;
  End;
  Dummy := DosFreeMem(A);
  If E <> 0 Then WriteBmp := E Else WriteBmp := 0;
End;

{ segment DHT des tables de Huffman de la norme (annexe K.3) }
Procedure BuildDht(Var B : Array Of Byte; Var N : LongInt);
Var K : LongInt;
Begin
  N := 0;
  B[0] := $FF; B[1] := $C4; B[2] := $01; B[3] := $A2;
  N := 4;
  B[N] := $00; Inc(N);
  For K := 0 To 15 Do Begin B[N] := JpgDcLBits[K]; Inc(N); End;
  For K := 0 To 11 Do Begin B[N] := K; Inc(N); End;
  B[N] := $10; Inc(N);
  For K := 0 To 15 Do Begin B[N] := JpgAcLBits[K]; Inc(N); End;
  For K := 0 To 161 Do Begin B[N] := JpgAcLVal[K]; Inc(N); End;
  B[N] := $01; Inc(N);
  For K := 0 To 15 Do Begin B[N] := JpgDcCBits[K]; Inc(N); End;
  For K := 0 To 11 Do Begin B[N] := K; Inc(N); End;
  B[N] := $11; Inc(N);
  For K := 0 To 15 Do Begin B[N] := JpgAcCBits[K]; Inc(N); End;
  For K := 0 To 161 Do Begin B[N] := JpgAcCVal[K]; Inc(N); End;
End;

{ image JPEG brute (les cameras "AVI1" omettent les tables de Huffman :
  celles de la norme sont ajoutees apres SOI) }
Function WriteJpg : LongInt;
Var P, M, L, N, Got, E : LongInt; Has : Boolean; Q : PBytes; F : File;
    Dht : Array[0..431] Of Byte;
Begin
  WriteJpg := -2;
  If RawFmt <> FT_MJPEG Then Exit;
  Q := PBytes(RawBuf);
  If (RawLen < 4) Or (Q^[0] <> $FF) Or (Q^[1] <> $D8) Then
  Begin
    WriteJpg := -4;
    Exit;
  End;
  Has := False;
  P := 2;
  While P + 4 <= RawLen Do
  Begin
    If Q^[P] <> $FF Then Break;
    M := Q^[P + 1];
    If M = $FF Then Inc(P)
    Else
    Begin
      If M = $C4 Then Has := True;
      If (M = $DA) Or (M = $D9) Then Break;
      L := (Q^[P + 2] Shl 8) Or Q^[P + 3];
      P := P + 2 + L;
    End;
  End;
  PhotoName := NewName('.JPG');
  Assign(F, PhotoName);
  Rewrite(F, 1);
  E := IOResult;
  If E = 0 Then
  Begin
    If Has Then BlockWrite(F, Q^, RawLen, Got)
    Else
    Begin
      BuildDht(Dht, N);
      BlockWrite(F, Q^, 2, Got);
      BlockWrite(F, Dht, N, Got);
      BlockWrite(F, Q^[2], RawLen - 2, Got);
    End;
    E := IOResult;
    Close(F);
    If IOResult <> 0 Then;
  End;
  If E <> 0 Then WriteJpg := E Else WriteJpg := 0;
End;

Procedure DoPhoto;
Begin
  PhotoRc := 0; PhotoName := '';
  If (RawLen <= 0) Or (RawBuf = 0) Then PhotoRc := -1
  Else If PhotoReq = 2 Then PhotoRc := WriteJpg
  Else PhotoRc := WriteBmp;
  PhotoReq := 0;
  PhotoDone := 1;
End;

{ une passe du fil de calcul }
Procedure WkStep;
Var C, G, R, N : LongInt;
Begin
  If PhotoReq <> 0 Then DoPhoto;
  If (WkRun = 0) Or (WkCam < 0) Then Exit;
  C := WkCam; G := WkGen;
  R := CC(FPoll, C, 0, 0, 0);
  If R < 0 Then
  Begin
    { erreur vraie seulement si le flux n'a pas ete arrete entre-temps }
    If (WkRun <> 0) And (WkGen = G) And (WkCam = C) Then
    Begin
      WkErr := R;
      WkRun := 0;
    End;
    Exit;
  End;
  If R = 0 Then Exit;
  N := CC(FGetFrame, C, RawBuf, RawCap, LongInt(@FrI));
  If N < 0 Then
  Begin
    If Not GrowRaw(-N + 65536) Then Exit;
    N := CC(FGetFrame, C, RawBuf, RawCap, LongInt(@FrI));
  End;
  If N <= 0 Then Exit;
  RawLen := N; RawFmt := FrI[1]; RawW := FrI[2]; RawH := FrI[3]; RawNum := FrI[4]; RawFour := FrI[6];
  Inc(RawFrames);
  If WkDecode <> 0 Then DecodeFrame;
End;

Function WkThread(Arg : LongInt) : LongInt;
Begin
  WkThread := 0;
  While WkQuit = 0 Do
  Begin
    WkStep;
    If WkRun <> 0 Then Dummy := DosSleep(4) Else Dummy := DosSleep(40);
  End;
  WkDone := 1;
End;

{ ==================================================================== }
{ Lignes de texte des vues                                              }
{ ==================================================================== }

{ une ligne ; coupee a TACols colonnes, la suite en retrait }
Procedure AddL(S : String);
Var K, Ind, Cut, W : LongInt; Pre : String;
Begin
  W := TACols;
  If W < 20 Then W := 20;
  Ind := 0;
  While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
  If Ind > 12 Then Ind := 12;
  Pre := '';
  For K := 1 To Ind + 4 Do Pre := Pre + ' ';
  While (Length(S) > W) And (NLines < MaxLines) Do
  Begin
    Cut := W;
    While (Cut > Ind + 8) And (S[Cut] <> ' ') Do Dec(Cut);
    If Cut <= Ind + 8 Then Cut := W;
    Lines[NLines] := Copy(S, 1, Cut);
    Inc(NLines);
    S := Pre + Copy(S, Cut + 1, 255);
  End;
  If NLines < MaxLines Then
  Begin
    Lines[NLines] := S;
    Inc(NLines);
  End;
End;

{ titre de section (marque #1 : dessine en bleu et souligne) }
Procedure AddT(S : String);
Begin
  If NLines > 0 Then AddL('');
  AddL(#1 + S);
End;

Procedure AddKV(K, V : String);
Begin
  AddL('  ' + RPad(K, 26) + ': ' + V);
End;

Procedure AddDllState;
Begin
  If DllState = 0 Then
  Begin
    AddT('CAMERA.DLL est introuvable');
    AddL('  Le pilote des cam'#130'ras USB n''est pas install'#130' (C:\CAMERA.DLL).');
  End
  Else If DllState = 1 Then
  Begin
    AddT('CAMERA.DLL est incompl'#138'te');
    AddL('  La fonction ' + DllMissing + ' manque : la DLL n''est pas la bonne version.');
  End
  Else If OpenRc < 0 Then
  Begin
    AddT('CamOpen a '#130'chou'#130);
    AddL('  Erreur ' + IStr(OpenRc) + ' : pile USB (GAMEPAD.DLL) absente ou occup'#130'e, ou aucun contr'#147'leur USB.');
  End
  Else If NCams = 0 Then
  Begin
    AddT('Aucune cam'#130'ra USB');
    AddL('  Branchez une cam'#130'ra USB de la classe vid'#130'o (UVC). Sous VirtualBox :');
    AddL('  P'#130'riph'#130'riques -> USB -> la cam'#130'ra ; elle est trouv'#130'e d''elle-m'#136'me.');
  End;
End;

Procedure AddHexDump(P : PBytes; N, Org : LongInt);
Var K, J : LongInt; S : String;
Begin
  K := 0;
  While (K < N) And (NLines < MaxLines - 2) Do
  Begin
    S := '      ';
    For J := 0 To 15 Do
      If K + J < N Then S := S + Hex2(P^[K + J]) + ' ';
    AddL(S);
    K := K + 16;
  End;
End;

Function DW16(O : LongInt) : LongInt;
Begin
  DW16 := DescBuf[O] Or (DescBuf[O + 1] Shl 8);
End;

Function DL32(O : LongInt) : LongInt;
Begin
  DL32 := DescBuf[O] Or (DescBuf[O + 1] Shl 8) Or (DescBuf[O + 2] Shl 16) Or (DescBuf[O + 3] Shl 24);
End;

Function ClassTxt(C, S : LongInt) : String;
Begin
  Case C Of
    1 : If S = 1 Then ClassTxt := 'audio (contr'#147'le)' Else ClassTxt := 'audio (flux)';
    3 : ClassTxt := 'HID';
    $0E : If S = 1 Then ClassTxt := 'vid'#130'o (contr'#147'le VC)'
          Else If S = 2 Then ClassTxt := 'vid'#130'o (flux VS)'
          Else ClassTxt := 'vid'#130'o';
    $FF : ClassTxt := 'propre au fabricant';
  Else
    ClassTxt := 'classe ' + Hex2(C) + 'h';
  End;
End;

{ nom d'un descripteur propre a la classe (24h) }
Function CsName(C, S, P : LongInt) : String;
Var T : LongInt;
Begin
  T := DescBuf[P + 2];
  CsName := 'Descripteur de classe (sous-type ' + Hex2(T) + 'h)';
  If (C = $0E) And (S = 1) Then
    Case T Of
      1 : CsName := 'En-t'#136'te VC : UVC ' + Bcd(DW16(P + 3)) + ', horloge ' + IStr(DL32(P + 7)) + ' Hz';
      2 : CsName := 'Terminal d''entr'#130'e ' + IStr(DescBuf[P + 3]) + ' (type ' + Hex4(DW16(P + 4)) + 'h)';
      3 : CsName := 'Terminal de sortie ' + IStr(DescBuf[P + 3]) + ' (type ' + Hex4(DW16(P + 4)) + 'h)';
      4 : CsName := 'Unit'#130' de s'#130'lection ' + IStr(DescBuf[P + 3]);
      5 : CsName := 'Unit'#130' de traitement ' + IStr(DescBuf[P + 3]) + ' (source ' + IStr(DescBuf[P + 4]) + ')';
      6 : CsName := 'Unit'#130' d''extension ' + IStr(DescBuf[P + 3]);
      7 : CsName := 'Unit'#130' d''encodage ' + IStr(DescBuf[P + 3]);
    End
  Else If (C = $0E) And (S = 2) Then
    Case T Of
      1 : CsName := 'En-t'#136'te d''entr'#130'e VS : ' + IStr(DescBuf[P + 3]) + ' format(s), point ' + Hex2(DescBuf[P + 6]) + 'h';
      2 : CsName := 'En-t'#136'te de sortie VS';
      3 : CsName := 'Images fixes';
      4 : CsName := 'Format non compress'#130' ' + IStr(DescBuf[P + 3]) + ' (' + FourStr(DL32(P + 5)) + ', ' +
                    IStr(DescBuf[P + 21]) + ' bits/point)';
      5 : CsName := '  Image non compress'#130'e ' + IStr(DescBuf[P + 3]) + ' : ' + IStr(DW16(P + 5)) + ' x ' + IStr(DW16(P + 7));
      6 : CsName := 'Format MJPEG ' + IStr(DescBuf[P + 3]) + ' (' + IStr(DescBuf[P + 4]) + ' tailles)';
      7 : CsName := '  Image MJPEG ' + IStr(DescBuf[P + 3]) + ' : ' + IStr(DW16(P + 5)) + ' x ' + IStr(DW16(P + 7));
      $0D : CsName := 'Couleurs (primaires ' + IStr(DescBuf[P + 3]) + ', matrice ' + IStr(DescBuf[P + 5]) + ')';
      $10 : CsName := 'Format '#133' trames ' + IStr(DescBuf[P + 3]) + ' (' + FourStr(DL32(P + 5)) + ')';
      $11 : CsName := '  Image '#133' trames ' + IStr(DescBuf[P + 3]) + ' : ' + IStr(DW16(P + 5)) + ' x ' + IStr(DW16(P + 7));
    End
  Else If C = 1 Then CsName := 'Descripteur audio (sous-type ' + Hex2(T) + 'h)';
End;

Procedure AddDescs;
Var P, L, T, C, S, A : LongInt; X : String;
Begin
  AddT('Descripteur de configuration (' + IStr(DescLen) + ' octets)');
  P := 0; C := 0; S := 0;
  While (P + 2 <= DescLen) And (NLines < MaxLines - 8) Do
  Begin
    L := DescBuf[P]; T := DescBuf[P + 1];
    If L < 2 Then Break;
    If P + L > DescLen Then L := DescLen - P;
    Case T Of
      2 : X := 'Configuration ' + IStr(DescBuf[P + 5]) + ' : ' + IStr(DW16(P + 2)) + ' octets, ' +
               IStr(DescBuf[P + 4]) + ' interface(s), ' + IStr(DescBuf[P + 8] * 2) + ' mA';
      4 : Begin
            C := DescBuf[P + 5]; S := DescBuf[P + 6];
            X := 'Interface ' + IStr(DescBuf[P + 2]) + ' r'#130'glage ' + IStr(DescBuf[P + 3]) + ' : ' +
                 ClassTxt(C, S) + ', ' + IStr(DescBuf[P + 4]) + ' point(s)';
          End;
      5 : Begin
            A := DescBuf[P + 3] And 3;
            Case A Of
              0 : X := 'contr'#147'le';
              1 : X := 'isochrone';
              2 : X := 'en bloc';
            Else
              X := 'interruption';
            End;
            X := '  Point d''acc'#138's ' + Hex2(DescBuf[P + 2]) + 'h ' + X + ', wMaxPacketSize ' +
                 Hex4(DW16(P + 4)) + 'h, bInterval ' + IStr(DescBuf[P + 6]);
          End;
      11 : X := 'Association d''interfaces ' + IStr(DescBuf[P + 2]) + ' '#133' ' +
                IStr(DescBuf[P + 2] + DescBuf[P + 3] - 1) + ' (' + ClassTxt(DescBuf[P + 4], DescBuf[P + 5]) + ')';
      $24 : X := CsName(C, S, P);
      $25 : X := '  Point d''acc'#138's : descripteur de la classe';
      $30 : X := '  Compagnon SuperSpeed : bMaxBurst ' + IStr(DescBuf[P + 2]) + ', attributs ' + Hex2(DescBuf[P + 3]) + 'h';
    Else
      X := 'Descripteur ' + Hex2(T) + 'h';
    End;
    AddL('  ' + Hex4(P) + ' ' + X);
    AddHexDump(PBytes(LongInt(@DescBuf) + P), L, P);
    P := P + L;
  End;
End;

Procedure BuildInfo;
Var K : LongInt; S : String;
Begin
  If (Not CamReady) Or (NCams = 0) Then AddDllState;
  If CamReady And (NCams > 0) Then
  Begin
    AddT('Cam'#130'ra ' + IStr(CurCam + 1) + ' sur ' + IStr(NCams) + ' : ' + CamTitle);
    AddKV('Fabricant', ZStr(LongInt(@CInfo) + 128, 63));
    AddKV('Produit', ZStr(LongInt(@CInfo) + 192, 63));
    AddKV('Num'#130'ro de s'#130'rie', ZStr(LongInt(@CInfo) + 256, 63));
    AddKV('VID:PID', Hex4(CInfo[1]) + ':' + Hex4(CInfo[2]));
    AddKV('Version de l''appareil', Bcd(CInfo[27]));
    AddKV('Vitesse USB', SpeedName(CInfo[3]));
    AddKV('Contr'#147'leur', HostTypeName(CInfo[4]) + ' n'#248' ' + IStr(CInfo[24] + 1) + ', port racine ' +
          IStr(CInfo[25]) + ', adresse ' + IStr(CInfo[26]));
    If CInfo[30] <> 0 Then AddKV('Etat', 'd'#130'branch'#130'e');

    AddT('Classe vid'#130'o (UVC)');
    AddKV('Version UVC', Bcd(CInfo[5]));
    AddKV('Horloge', IStr(CInfo[6]) + ' Hz');
    AddKV('Interface de contr'#147'le', IStr(CInfo[7]) + ' (VC)');
    AddKV('Interface de flux', IStr(CInfo[8]) + ' (VS)');
    If CInfo[13] <> 0 Then AddKV('Terminal cam'#130'ra', 'ID ' + IStr(CInfo[13]) + ', commandes ' + Hex8(CInfo[15]) + 'h')
    Else AddKV('Terminal cam'#130'ra', 'aucun');
    If CInfo[14] <> 0 Then AddKV('Unit'#130' de traitement', 'ID ' + IStr(CInfo[14]) + ', commandes ' + Hex8(CInfo[16]) + 'h')
    Else AddKV('Unit'#130' de traitement', 'aucune');
    AddKV('Unit'#130's d''extension', IStr(CInfo[28]));
    If CInfo[11] <> 0 Then AddKV('Transfert', 'en bloc, point d''acc'#138's ' + Hex2(CInfo[12]) + 'h')
    Else AddKV('Transfert', 'isochrone, point d''acc'#138's ' + Hex2(CInfo[12]) + 'h');
    AddKV('Formats et tailles', IStr(NModes) + ' (vue Formats)');

    If NAlts > 0 Then
    Begin
      AddT('R'#130'glages de bande passante (interface ' + IStr(CInfo[8]) + ')');
      For K := 0 To NAlts - 1 Do
      Begin
        S := '  R'#130'glage ' + IStr(AltI[K][0]) + ' : point ' + Hex2(AltI[K][1]) + 'h, wMaxPacketSize ' +
             Hex4(AltI[K][2]) + 'h = ' + IStr(AltI[K][3]) + ' octets/intervalle, bInterval ' + IStr(AltI[K][4]);
        If AltI[K][5] <> 0 Then S := S + ', rafale ' + IStr(AltI[K][5]);
        If (CInfo[17] <> 0) And (AltI[K][0] = CInfo[20]) Then S := S + '  <- en service';
        AddL(S);
      End;
    End;

    AddT('Flux');
    If Running Then
    Begin
      AddKV('Etat', 'en marche depuis ' + IStr((MsNow - StartT) Div 1000) + ' s');
      AddKV('Format', ModeDesc(RunMode) + ', ' + IvTxt(CInfo[19]) + ' images/s');
      If CInfo[11] = 0 Then AddKV('R'#130'glage de bande', IStr(CInfo[20]));
      AddKV('Charge utile maximale', IStr(CInfo[21]) + ' octets (dwMaxPayloadTransferSize)');
      AddKV('Image maximale', IStr(CInfo[22]) + ' octets (dwMaxVideoFrameSize)');
      S := '';
      For K := 0 To CInfo[29] - 1 Do
        If K < 48 Then S := S + Hex2(PBytes(LongInt(@CInfo) + 320)^[K]) + ' ';
      AddKV('PROBE/COMMIT', IStr(CInfo[29]) + ' octets');
      AddL('      ' + S);
    End
    Else
    Begin
      AddKV('Etat', 'arr'#136't'#130);
      If RunErr < 0 Then AddKV('Dernier d'#130'marrage', ErrName(RunErr));
    End;
    AddKV('Images re'#135'ues', IStr(CStat[0]) + ' (' + Dec10(CStat[8]) + ' i/s, ' + IStr(CStat[9]) + ' Ko/s)');
    AddKV('Images jet'#130'es', IStr(CStat[1]));
    AddKV('Charges utiles', IStr(CStat[2]) + ' (' + IStr(CStat[3]) + ' Ko)');
    AddKV('Trous / erreurs / en-t'#136'tes', IStr(CStat[4]) + ' / ' + IStr(CStat[5]) + ' / ' + IStr(CStat[6]));
    AddKV('Derni'#138're image', IStr(CStat[7]) + ' octets');

    AddT('Flux USB (GAMEPAD.DLL)');
    If CStat[16] = 2 Then S := 'en bloc' Else S := 'isochrone';
    AddKV('Transfert', S + ', point ' + Hex2(CStat[18]) + 'h, ' + IStr(CStat[19]) + ' octets/intervalle');
    AddKV('Intervalle', IStr(CStat[20]) + ' micro-trame(s), ' + IStr(CStat[28]) + ' descripteurs');
    AddKV('Paquets / octets', IStr(CStat[21]) + ' / ' + IStr(CStat[22]));
    AddKV('Erreurs / perdus', IStr(CStat[23]) + ' / ' + IStr(CStat[24]));
    AddKV('Courts / trous', IStr(CStat[25]) + ' / ' + IStr(CStat[26]));
    AddKV('Lectures / remises '#133' z'#130'ro', IStr(CStat[27]) + ' / ' + IStr(CStat[30]));

    AddT('D'#130'codage (Cam'#130'ra)');
    AddKV('Images d'#130'cod'#130'es', IStr(DecOk) + ' compl'#138'tes, ' + IStr(DecPart) + ' partielles');
    AddKV('Erreurs / non affichables', IStr(DecErr) + ' / ' + IStr(DecSkip));
    AddKV('Dur'#130'e du d'#130'codage', IStr(DecMs) + ' ms (' + Dec10(DecFps10) + ' images/s affich'#130'es)');
    If ThreadOk Then S := 'oui' Else S := 'non (minuterie)';
    AddKV('Fil de calcul', S);
    AddDescs;
  End;
End;

Procedure BuildFormats;
Var K, J, N : LongInt; S, T : String;
Begin
  ModeL0 := -1;
  If (Not CamReady) Or (NCams = 0) Then
  Begin
    AddDllState;
    Exit;
  End;
  AddT('Formats de la cam'#130'ra ' + IStr(CurCam + 1) + ' : ' + CamTitle + ' (' + IStr(NModes) + ')');
  AddL('    N'#248' Format  Taille        Images par seconde          Image max.');
  ModeL0 := NLines;
  For K := 0 To NModes - 1 Do
  Begin
    If Running And (K = RunMode) Then S := ' >' Else S := '  ';
    S := S + LPad(IStr(K + 1), 3) + ' ' + RPad(FmtName(ModeI[K][0], ModeI[K][11]), 7) +
         RPad(IStr(ModeI[K][3]) + ' x ' + IStr(ModeI[K][4]), 14);
    N := NIvOf(K);
    T := '';
    If N = 0 Then T := IvTxt(ModeI[K][8]) + ' '#133' ' + IvTxt(ModeI[K][7]) + ' (continu)'
    Else
      For J := 0 To N - 1 Do
        If (K = SelMode) And (J = SelIv) Then T := T + '[' + IvTxt(ModeI[K][12 + J]) + '] '
        Else T := T + IvTxt(ModeI[K][12 + J]) + ' ';
    If ModeI[K][6] > 4 Then T := T + '...';
    S := S + RPad(T, 28) + LPad(IStr((ModeI[K][9] + 1023) Div 1024) + ' Ko', 9);
    If NLines < MaxLines Then
    Begin
      Lines[NLines] := Copy(S, 1, 74);
      Inc(NLines);
    End;
  End;
  AddL('');
  AddL('  Haut/Bas : choisir ; Gauche/Droite : cadence ; Entr'#130'e ou double clic :');
  AddL('  d'#130'marrer ce format ; > : format en service.');
  If Not Running Then AddL('  Le flux est arr'#136't'#130'.')
  Else AddL('  En service : ' + ModeDesc(RunMode) + ', ' + IvTxt(CInfo[19]) + ' images/s.');
End;

Procedure BuildTestLines;
Var K : LongInt;
Begin
  If NTL = 0 Then
  Begin
    AddT('Essai de la cam'#130'ra');
    AddL('Le bouton Lancer l''essai v'#130'rifie le pilote, la d'#130'tection, les descripteurs, les commandes de l''image, puis fait tourner le flux quelques secondes dans chaque genre de format.');
  End;
  For K := 0 To NTL - 1 Do AddL(TLines[K]);
End;

{ zone de texte de la vue }
Procedure SetTA;
Begin
  If View = 4 Then
  Begin
    TAX1 := 4; TAY1 := 58; TAX2 := 419; TAY2 := 395;
  End
  Else
  Begin
    TAX1 := 4; TAY1 := 29; TAX2 := 627; TAY2 := 395;
  End;
  TARows := (TAY2 - TAY1 - 4) Div 16;
  TACols := (TAX2 - 17 - TAX1 - 8) Div 8;
End;

Procedure BuildLines;
Begin
  SetTA;
  NLines := 0;
  SelLine := -1;
  Case View Of
    1 : Begin
          BuildFormats;
          If ModeL0 >= 0 Then SelLine := ModeL0 + SelMode;
        End;
    3 : BuildInfo;
    4 : BuildTestLines;
  End;
  If TopLine > NLines - TARows Then TopLine := NLines - TARows;
  If TopLine < 0 Then TopLine := 0;
End;

{ ==================================================================== }
{ Image en memoire                                                      }
{ ==================================================================== }

Procedure InitBmi;
Var I, A : LongInt;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16);
  WrL(LongInt(@Bmi) + 4, BW);
  WrL(LongInt(@Bmi) + 8, BH);
  Bmi[12] := 1; Bmi[13] := 0;
  Bmi[14] := 8; Bmi[15] := 0;
  For I := 0 To 15 Do
  Begin
    A := 16 + I * 4;
    Bmi[A] := VgaRgb[I] And 255;
    Bmi[A + 1] := (VgaRgb[I] Shr 8) And 255;
    Bmi[A + 2] := (VgaRgb[I] Shr 16) And 255;
  End;
End;

Procedure LoadFont;
Var P, K : LongInt; Inf : Array[0..15] Of Byte;
Begin
  FontH := 0;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := RdL(LongInt(@Inf) + 8);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = 0) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For K := 0 To 256 * FontH - 1 Do Font[K] := PBytes(P)^[K];
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < BW) And (Y >= 0) And (Y < BH) Then Fb[(BH - 1 - Y) * BW + X] := C;
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Var Y, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If X2 < X1 Then Exit;
  For Y := Y1 To Y2 Do
  Begin
    B := (BH - 1 - Y) * BW;
    FillChar(Fb[B + X1], X2 - X1 + 1, C);
  End;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Box(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Box(X, Y1, X, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, CL, CD : LongInt);
Begin
  HLine(X1, X2, Y1, CL); VLine(X1, Y1, Y2, CL);
  HLine(X1, X2, Y2, CD); VLine(X2, Y1, Y2, CD);
End;

Procedure Frame(X1, Y1, X2, Y2, C : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, C, C);
End;

Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, cWhite, cBlack);
  Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cGray, cDGray);
End;

Procedure Sunken(X1, Y1, X2, Y2 : LongInt);
Begin
  Edge(X1, Y1, X2, Y2, cDGray, cWhite);
End;

Procedure Txt(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Y0 : LongInt;
Begin
  If FontH = 0 Then Exit;
  Y0 := Y + (16 - FontH) Div 2;
  For I := 1 To Length(S) Do
  Begin
    If X + (I - 1) * 8 >= BW Then Exit;
    If S[I] <> ' ' Then
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then Pix(X + (I - 1) * 8 + K, Y0 + R, C);
      End;
  End;
End;

Procedure TxtC(CX, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(CX - Length(S) * 4, Y, S, C);
End;

Procedure TxtR(XR, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(XR - Length(S) * 8, Y, S, C);
End;

Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  Frame(X1, Y1 + 8, X2 - 1, Y2 - 1, cDGray);
  Frame(X1 + 1, Y1 + 9, X2, Y2, cWhite);
  If T <> '' Then
  Begin
    Box(X1 + 6, Y1, X1 + 10 + Length(T) * 8, Y1 + 15, cGray);
    Txt(X1 + 8, Y1, T, cDBlue);
  End;
End;

Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String; On : Boolean);
Begin
  Box(X1, Y1, X2, Y2, cGray);
  If On Then
  Begin
    Edge(X1, Y1, X2, Y2, cBlack, cWhite);
    Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cDGray, cGray);
    TxtC((X1 + X2) Div 2 + 1, (Y1 + Y2) Div 2 - 7, S, cBlack);
  End
  Else
  Begin
    Raised(X1, Y1, X2, Y2);
    TxtC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 8, S, cBlack);
  End;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then Cut := Copy(S, 1, N) Else Cut := S;
End;

{ ==================================================================== }
{ Vues                                                                  }
{ ==================================================================== }

Procedure DrawTextArea;
Var K, L, Y, TH, TY, X2, C, SY1, SY2, SH : LongInt; S : String;
Begin
  X2 := TAX2 - 17;
  Box(TAX1 + 1, TAY1 + 1, X2 - 1, TAY2 - 1, cWhite);
  Sunken(TAX1, TAY1, X2, TAY2);
  For K := 0 To TARows - 1 Do
  Begin
    L := TopLine + K;
    If L >= NLines Then Break;
    Y := TAY1 + 3 + K * 16;
    S := Lines[L];
    If L = SelLine Then
    Begin
      Box(TAX1 + 2, Y, X2 - 2, Y + 15, cDBlue);
      Txt(TAX1 + 6, Y, Cut(S, TACols), cWhite);
    End
    Else If (Length(S) > 0) And (S[1] = #1) Then
    Begin
      S := Cut(Copy(S, 2, 90), TACols);
      Txt(TAX1 + 6, Y, S, cDBlue);
      HLine(TAX1 + 6, TAX1 + 6 + Length(S) * 8, Y + 15, cDBlue);
    End
    Else
    Begin
      C := cBlack;
      If Copy(S, 1, 6) = '[ OK ]' Then C := cDGreen
      Else If Copy(S, 1, 4) = '[ERR' Then C := cDRed;
      Txt(TAX1 + 6, Y, Cut(S, TACols), C);
    End;
  End;
  { barre de defilement }
  SY1 := TAY1 + 17; SY2 := TAY2 - 17; SH := SY2 - SY1;
  Box(TAX2 - 16, TAY1, TAX2, TAY2, cGray);
  Button(TAX2 - 16, TAY1, TAX2, TAY1 + 16, #24, False);
  Button(TAX2 - 16, TAY2 - 16, TAX2, TAY2, #25, False);
  Box(TAX2 - 15, SY1, TAX2 - 1, SY2, cDGray);
  If NLines > TARows Then
  Begin
    TH := SH * TARows Div NLines;
    If TH < 12 Then TH := 12;
    TY := SY1 + (SH - TH) * TopLine Div (NLines - TARows);
    Box(TAX2 - 15, TY, TAX2 - 1, TY + TH, cGray);
    Raised(TAX2 - 15, TY, TAX2 - 1, TY + TH);
  End
  Else
  Begin
    Box(TAX2 - 15, SY1, TAX2 - 1, SY2, cGray);
    Raised(TAX2 - 15, SY1, TAX2 - 1, SY2);
  End;
End;

Function HaveFrame : Boolean;
Begin
  HaveFrame := (BgrW[Front] > 0) And (BgrH[Front] > 0);
End;

{ fond noir de la video ; message s'il n'y a pas d'image }
Procedure VideoBack(X, Y, W, H : LongInt; Big : Boolean);
Var S, S2 : String;
Begin
  Sunken(X - 1, Y - 1, X + W, Y + H);
  Box(X, Y, X + W - 1, Y + H - 1, cBlack);
  If HaveFrame Then Exit;
  S := ''; S2 := '';
  If Not CamReady Then S := 'Pilote absent'
  Else If NCams = 0 Then
  Begin
    S := 'Aucune cam'#130'ra';
    S2 := 'Branchez une cam'#130'ra USB';
  End
  Else If Not Running Then
  Begin
    S := 'Cam'#130'ra arr'#136't'#130'e';
    S2 := 'Espace ou D'#130'marrer';
  End
  Else If Not Decodable(ModeI[RunMode][0]) Then
  Begin
    S := 'Format ' + FmtName(ModeI[RunMode][0], ModeI[RunMode][11]);
    S2 := 'pas d''aper'#135'u';
  End
  Else S := 'Attente des images...';
  If Not Big Then
  Begin
    S := Cut(S, 24); S2 := Cut(S2, 24);
  End;
  TxtC(X + W Div 2, Y + H Div 2 - 16, S, cWhite);
  TxtC(X + W Div 2, Y + H Div 2 + 2, S2, cGray);
End;

Procedure KVLine(Y : LongInt; K, V : String);
Begin
  Txt(498, Y, K, cDGray);
  TxtR(621, Y, Cut(V, 15 - Length(K)), cBlack);
End;

Procedure DrawApercu;
Var Y : LongInt; S : String;
Begin
  VideoBack(AVX, AVY, AVW, AVH, True);
  Group(490, 28, 627, 104, 'Cam'#130'ra');
  If CamReady And (NCams > 0) Then
  Begin
    Txt(498, 44, Cut(CamTitle, 15), cBlack);
    Txt(498, 62, Hex4(CInfo[1]) + ':' + Hex4(CInfo[2]), cBlack);
    Txt(498, 80, Cut(SpeedShort(CInfo[3]) + ' / ' + HostTypeName(CInfo[4]), 15), cBlack);
  End
  Else Txt(498, 44, 'Aucune', cDGray);
  Group(490, 108, 627, 292, 'Flux');
  Y := 125;
  If Running Then KVLine(Y, 'Etat', 'Marche') Else KVLine(Y, 'Etat', 'Arr'#136't'#130);
  Inc(Y, 16);
  If Running Then S := FmtName(ModeI[RunMode][0], ModeI[RunMode][11])
  Else If NModes > 0 Then S := FmtName(ModeI[SelMode][0], ModeI[SelMode][11]) Else S := '-';
  KVLine(Y, 'Format', S); Inc(Y, 16);
  If Running Then S := IStr(ModeI[RunMode][3]) + 'x' + IStr(ModeI[RunMode][4])
  Else If NModes > 0 Then S := IStr(ModeI[SelMode][3]) + 'x' + IStr(ModeI[SelMode][4]) Else S := '-';
  KVLine(Y, 'Taille', S); Inc(Y, 16);
  If Running Then KVLine(Y, 'Cadence', IvTxt(CInfo[19]) + ' i/s') Else KVLine(Y, 'Cadence', '-');
  Inc(Y, 16);
  KVLine(Y, 'Re'#135'ues', Dec10(CStat[8]) + ' i/s'); Inc(Y, 16);
  KVLine(Y, 'Vues', Dec10(DecFps10) + ' i/s'); Inc(Y, 16);
  KVLine(Y, 'D'#130'bit', IStr(CStat[9]) + ' Ko/s'); Inc(Y, 16);
  KVLine(Y, 'Images', IStr(CStat[0])); Inc(Y, 16);
  KVLine(Y, 'Jet'#130'es', IStr(CStat[1])); Inc(Y, 16);
  KVLine(Y, 'D'#130'codage', IStr(DecMs) + ' ms');
  If Running Then Button(490, 298, 627, 322, 'Arr'#136'ter', False)
  Else Button(490, 298, 627, 322, 'D'#130'marrer', False);
  Button(490, 328, 627, 352, 'Photo', False);
  Button(490, 358, 627, 382, 'Rechercher', False);
End;

{ --- reglages --- }

Function CtlKind(I : LongInt) : LongInt;
Begin
  Case I Of
    6, 13 : CtlKind := 1;    { case a cocher }
    10 : CtlKind := 2;       { liste : frequence du secteur }
    11 : CtlKind := 3;       { mode d'exposition (bits) }
  Else
    CtlKind := 0;            { glissiere }
  End;
End;

Function AeName(V : LongInt) : String;
Begin
  Case V Of
    1 : AeName := 'Manuel';
    2 : AeName := 'Automatique';
    4 : AeName := 'Priorit'#130' temps';
    8 : AeName := 'Priorit'#130' ouvert.';
  Else
    AeName := IStr(V);
  End;
End;

Function PlfName(V : LongInt) : String;
Begin
  Case V Of
    0 : PlfName := 'D'#130'sactiv'#130'e';
    1 : PlfName := '50 Hz';
    2 : PlfName := '60 Hz';
    3 : PlfName := 'Auto';
  Else
    PlfName := IStr(V);
  End;
End;

Function CtlVal(I, V : LongInt) : String;
Begin
  Case CtlKind(I) Of
    1 : If V <> 0 Then CtlVal := 'activ'#130'e' Else CtlVal := 'd'#130'sactiv'#130'e';
    2 : CtlVal := PlfName(V);
    3 : CtlVal := AeName(V);
  Else
    CtlVal := IStr(V);
  End;
End;

Procedure LoadCtls;
Var K : LongInt;
Begin
  FillChar(CtlI, SizeOf(CtlI), 0);
  If CamReady And (NCams > 0) Then
    For K := 0 To 15 Do Dummy := CC(FCtlInfo, CurCam, K, LongInt(@CtlI[K]), 0);
  CtlLoaded := True;
End;

Function CtlCanSet(I : LongInt) : Boolean;
Begin
  CtlCanSet := (CtlI[I][0] <> 0) And ((CtlI[I][6] And 2) <> 0) And ((CtlI[I][6] And 4) = 0);
End;

Function SliderX(I : LongInt) : LongInt;
Var Mn, Mx, V : LongInt;
Begin
  Mn := CtlI[I][1]; Mx := CtlI[I][2]; V := CtlI[I][5];
  If Mx <= Mn Then SliderX := 258
  Else
  Begin
    If V < Mn Then V := Mn;
    If V > Mx Then V := Mx;
    If Mx - Mn > 1000000 Then SliderX := 258 + (V - Mn) Div ((Mx - Mn) Div 192 + 1)
    Else SliderX := 258 + (V - Mn) * 192 Div (Mx - Mn);
  End;
End;

Procedure DrawReglages;
Var I, Y, C, X : LongInt; Nm : String; Can : Boolean;
Begin
  If (Not CamReady) Or (NCams = 0) Then
  Begin
    TxtC(BW Div 2, 200, 'Aucune cam'#130'ra : rien '#133' r'#130'gler.', cDGray);
    Exit;
  End;
  If Not CtlLoaded Then LoadCtls;
  For I := 0 To 15 Do
  Begin
    Y := 32 + I * 22;
    Nm := ZStr(LongInt(@CtlI[I][8]), 31);
    If CtlI[I][0] = 0 Then
    Begin
      Txt(10, Y + 2, Nm, cDGray);
      Txt(258, Y + 2, 'non disponible', cDGray);
      Continue;
    End;
    Can := CtlCanSet(I);
    If Can Then C := cBlack Else C := cDGray;
    Txt(10, Y + 2, Nm, C);
    Case CtlKind(I) Of
      1 : Begin
            Box(258, Y + 3, 271, Y + 16, cWhite);
            Sunken(258, Y + 3, 271, Y + 16);
            If CtlI[I][5] <> 0 Then
            Begin
              For X := 0 To 3 Do
              Begin
                Pix(261 + X, Y + 9 + X, cBlack); Pix(261 + X, Y + 10 + X, cBlack);
              End;
              For X := 0 To 5 Do
              Begin
                Pix(265 + X, Y + 12 - X, cBlack); Pix(265 + X, Y + 11 - X, cBlack);
              End;
            End;
            Txt(278, Y + 2, CtlVal(I, CtlI[I][5]), C);
          End;
      3 : Begin
            Button(258, Y, 456, Y + 19, AeName(CtlI[I][5]), False);
          End;
    Else
      Box(259, Y + 8, 457, Y + 11, cWhite);
      Sunken(258, Y + 7, 458, Y + 12);
      X := SliderX(I);
      Box(X, Y, X + 8, Y + 19, cGray);
      Raised(X, Y, X + 8, Y + 19);
      { reglage en automatique : '(auto)' a la place de la valeur }
      If (CtlI[I][6] And 4) <> 0 Then Txt(466, Y + 2, '(auto)', cDGray)
      Else Txt(466, Y + 2, Cut(CtlVal(I, CtlI[I][5]), 8), C);
    End;
    If ((CtlI[I][6] And 4) <> 0) And ((CtlKind(I) = 1) Or (CtlKind(I) = 3)) Then Txt(466, Y + 2, '(auto)', cDGray);
    If Can Then
    Begin
      Button(534, Y, 554, Y + 19, '-', False);
      Button(558, Y, 578, Y + 19, '+', False);
      Button(582, Y, 626, Y + 19, 'D'#130'f.', False);
    End;
  End;
  Txt(10, 383, 'Clic sur la glissi'#138're, - / + ou D'#130'f. : la valeur va '#133' la cam'#130'ra.', cDGray);
End;

Procedure DrawTest;
Var P, Y : LongInt;
Begin
  Button(8, 30, 160, 54, 'Lancer l''essai', TestStep >= 0);
  Sunken(170, 34, 418, 50);
  Box(171, 35, 417, 49, cWhite);
  If TestStep >= 0 Then
  Begin
    P := 0;
    If TestN > 0 Then P := 246 * TestIdx Div (TestN + 1);
    If P > 0 Then Box(171, 35, 171 + P, 49, cDBlue);
  End
  Else If NTL > 0 Then
  Begin
    If TestFail = 0 Then Box(171, 35, 417, 49, cDGreen) Else Box(171, 35, 417, 49, cDRed);
  End;
  DrawTextArea;
  VideoBack(TVX, TVY, TVW, TVH, False);
  Y := 222;
  Txt(426, Y, 'Re'#135'ues  : ' + Dec10(CStat[8]) + ' i/s', cBlack); Inc(Y, 18);
  Txt(426, Y, 'Vues    : ' + Dec10(DecFps10) + ' i/s', cBlack); Inc(Y, 18);
  Txt(426, Y, 'D'#130'bit   : ' + IStr(CStat[9]) + ' Ko/s', cBlack); Inc(Y, 18);
  Txt(426, Y, 'Images  : ' + IStr(CStat[0]), cBlack); Inc(Y, 18);
  Txt(426, Y, 'Jet'#130'es  : ' + IStr(CStat[1]), cBlack); Inc(Y, 18);
  Txt(426, Y, 'D'#130'cod.  : ' + IStr(DecOk + DecPart), cBlack); Inc(Y, 18);
  Txt(426, Y, 'Erreurs : ' + IStr(DecErr), cBlack);
End;

Procedure RenderAll;
Var K, X, W, C : LongInt; S : String;
Begin
  Box(0, 0, BW - 1, BH - 1, cGray);
  { onglets des vues }
  X := 4;
  For K := 0 To NViews - 1 Do
  Begin
    W := Length(ViewName[K]) * 8 + 20;
    If K = View Then
    Begin
      Box(X, 2, X + W, TopH, cGray);
      HLine(X, X + W, 2, cWhite);
      VLine(X, 2, TopH, cWhite);
      VLine(X + W, 2, TopH, cBlack);
      VLine(X + W - 1, 3, TopH, cDGray);
      Txt(X + 10, 6, ViewName[K], cBlack);
    End
    Else
    Begin
      Box(X, 5, X + W, TopH - 1, cGray);
      HLine(X, X + W, 5, cWhite);
      VLine(X, 5, TopH - 1, cWhite);
      VLine(X + W, 5, TopH - 1, cDGray);
      Txt(X + 10, 8, ViewName[K], cDGray);
    End;
    X := X + W + 2;
  End;
  { choix de la camera : boutons 1..4 avec voyant }
  Txt(456, 6, 'Cam'#130'ra :', cBlack);
  For K := 0 To 3 Do
  Begin
    X := 536 + K * 23;
    Button(X, 2, X + 21, 23, IStr(K + 1), K = CurCam);
    If K < NCams Then
    Begin
      If Running And (K = CurCam) Then C := cGreen Else C := cYellow;
      Box(X + 14, 5, X + 18, 9, cBlack);
      Box(X + 15, 6, X + 17, 8, C);
    End;
  End;
  HLine(0, BW - 1, TopH, cWhite);
  { corps }
  Case View Of
    0 : DrawApercu;
    2 : DrawReglages;
    4 : DrawTest;
  Else
    DrawTextArea;
  End;
  { barre d'etat }
  Box(2, StatY, BW - 3, BH - 2, cGray);
  Sunken(2, StatY, BW - 3, BH - 2);
  If (StatMsg <> '') And (MsNow - StatMsgT < 5000) Then
    Txt(8, StatY + 2, Cut(StatMsg, 62), cDRed)
  Else
  Begin
    If DllState = 0 Then S := 'CAMERA.DLL absente'
    Else If DllState = 1 Then S := 'CAMERA.DLL incompl'#138'te'
    Else If OpenRc < 0 Then S := 'Pilote : erreur ' + IStr(OpenRc)
    Else If NCams = 0 Then S := 'Aucune cam'#130'ra USB'
    Else S := IStr(NCams) + ' cam'#130'ra(s) - ' + IStr(CurCam + 1) + ' : ' + CamTitle;
    If (View = 1) Or (View = 3) Or (View = 4) Then
      If NLines > TARows Then S := Cut(S, 44) + '  (ligne ' + IStr(TopLine + 1) + '/' + IStr(NLines) + ')';
    Txt(8, StatY + 2, Cut(S, 62), cBlack);
  End;
  If TestStep >= 0 Then Txt(BW - 8 - 8 * 10, StatY + 2, 'Essai...', cDBlue)
  Else If Running Then Txt(BW - 8 - 8 * 10, StatY + 2, 'En marche', cDGreen)
  Else Txt(BW - 8 - 8 * 10, StatY + 2, 'Arr'#136't'#130'e', cDRed);
End;

{ recopie d'un rectangle de l'image (coordonnees depuis le haut) }
Procedure BlitRect(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > BW - 1 Then X2 := BW - 1;
  If Y2 > BH - 1 Then Y2 := BH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CH - 1 - Y2; P[2] := X2 + 1; P[3] := CH - Y1;
  P[4] := X1; P[5] := BH - 1 - Y2; P[6] := X2 + 1; P[7] := BH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ recopie ce qui a change depuis l'image precedente (bandes de 16 lignes) }
Procedure Present;
Var A, B : PLongs; R, K, Base, Band, BX1, BX2, X1, X2, Y1, Y2, Hps, L4 : LongInt; Any : Boolean;
Begin
  If Not PrevOk Then
  Begin
    Hps := WinGetPS(MainCl);
    If Hps = 0 Then Exit;
    BlitRect(Hps, 0, 0, BW - 1, BH - 1);
    Dummy := WinReleasePS(Hps);
    Move(Fb, Prev, SizeOf(Fb));
    PrevOk := True;
    LastVW := 0;
    Exit;
  End;
  A := @Fb; B := @Prev;
  L4 := BW Div 4;
  Hps := 0;
  Any := False;
  X1 := 0; X2 := -1; Y1 := 0; Y2 := -1;
  For Band := 0 To (BH + 15) Div 16 - 1 Do
  Begin
    BX1 := BW; BX2 := -1;
    For R := Band * 16 To Band * 16 + 15 Do
      If R < BH Then
      Begin
        Base := (BH - 1 - R) * L4;
        For K := 0 To L4 - 1 Do
          If A^[Base + K] <> B^[Base + K] Then
          Begin
            If K * 4 < BX1 Then BX1 := K * 4;
            If K * 4 + 3 > BX2 Then BX2 := K * 4 + 3;
          End;
      End;
    If BX2 >= 0 Then
    Begin
      If Any Then
      Begin
        If BX1 < X1 Then X1 := BX1;
        If BX2 > X2 Then X2 := BX2;
        Y2 := Band * 16 + 15;
      End
      Else
      Begin
        X1 := BX1; X2 := BX2; Y1 := Band * 16; Y2 := Band * 16 + 15;
        Any := True;
      End;
    End
    Else If Any Then
    Begin
      If Hps = 0 Then Hps := WinGetPS(MainCl);
      If Hps <> 0 Then BlitRect(Hps, X1, Y1, X2, Y2);
      Any := False;
    End;
  End;
  If Any Then
  Begin
    If Hps = 0 Then Hps := WinGetPS(MainCl);
    If Hps <> 0 Then BlitRect(Hps, X1, Y1, X2, Y2);
  End;
  If Hps <> 0 Then Dummy := WinReleasePS(Hps);
  Move(Fb, Prev, SizeOf(Fb));
End;

{ image de la camera, ajustee dans le cadre de la vue (proportions
  gardees), par GpiDrawBits avec mise a l'echelle ; H = 0 : PS pris ici }
Procedure DrawVideo(H : LongInt);
Var B, W, Hh, X, Y, VW, VH, DW, DH, Own : LongInt; P : Array[0..7] Of LongInt;
Begin
  If MainCl = 0 Then Exit;
  If View = 0 Then
  Begin
    X := AVX; Y := AVY; VW := AVW; VH := AVH;
  End
  Else If View = 4 Then
  Begin
    X := TVX; Y := TVY; VW := TVW; VH := TVH;
  End
  Else Exit;
  B := Front;
  W := BgrW[B]; Hh := BgrH[B];
  If (W <= 0) Or (Hh <= 0) Or (BgrBuf[B] = 0) Then Exit;
  DW := VW; DH := VW * Hh Div W;
  If DH > VH Then
  Begin
    DH := VH; DW := VH * W Div Hh;
  End;
  If DW < 1 Then DW := 1;
  If DH < 1 Then DH := 1;
  X := X + (VW - DW) Div 2; Y := Y + (VH - DH) Div 2;
  Own := 0;
  If H = 0 Then
  Begin
    H := WinGetPS(MainCl);
    If H = 0 Then Exit;
    Own := 1;
  End;
  { cadre different de la fois precedente : fond noir d'abord }
  If (LastVW > 0) And ((LastVX <> X) Or (LastVY <> Y) Or (LastVW <> DW) Or (LastVH <> DH)) Then
    BlitRect(H, LastVX, LastVY, LastVX + LastVW - 1, LastVY + LastVH - 1);
  LastVX := X; LastVY := Y; LastVW := DW; LastVH := DH;
  WrL(LongInt(@VBmi), 16);
  WrL(LongInt(@VBmi) + 4, W);
  WrL(LongInt(@VBmi) + 8, Hh);
  WrL(LongInt(@VBmi) + 12, 1 Or (24 Shl 16));
  P[0] := X; P[1] := CH - (Y + DH); P[2] := X + DW; P[3] := CH - Y;
  P[4] := 0; P[5] := 0; P[6] := W; P[7] := Hh;
  Dummy := GpiDrawBits(H, BgrBuf[B], LongInt(@VBmi), 4, LongInt(@P), $CC, 2);
  If Own <> 0 Then Dummy := WinReleasePS(H);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  If Dirty Then
  Begin
    BuildLines;
    RenderAll;
    Dirty := False;
  End;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  Move(Fb, Prev, SizeOf(Fb));
  PrevOk := True;
  LastVW := 0;
  DrawVideo(Hps);
  ShownSeq := FrameSeq;
  Dummy := WinEndPaint(Hps);
End;

Procedure Update;
Begin
  If MainCl = 0 Then Exit;
  BuildLines;
  RenderAll;
  Dirty := False;
  Present;
  DrawVideo(0);
  ShownSeq := FrameSeq;
End;

{ ==================================================================== }
{ Essai                                                                 }
{ ==================================================================== }

Procedure TL(S : String);
Begin
  If NTL < MaxTL Then
  Begin
    TLines[NTL] := S;
    Inc(NTL);
  End;
End;

Procedure TOk(B : Boolean; S : String);
Begin
  If B Then TL('[ OK ] ' + S)
  Else
  Begin
    TL('[ERR.] ' + S);
    Inc(TestFail);
  End;
End;

Procedure TInfo(S : String);
Begin
  TL('[ -- ] ' + S);
End;

Procedure TestFinish;
Begin
  If TestFail = 0 Then TL(#1 + 'R'#130'sultat : la cam'#130'ra fonctionne')
  Else TL(#1 + 'R'#130'sultat : ' + IStr(TestFail) + ' '#130'chec(s)');
  If TestWasRun And (TestWasMode < NModes) Then
    If StartStream(TestWasMode, SelIv) < 0 Then;
  TestStep := -1;
End;

{ modes essayes : pour chaque genre affichable, la taille la plus proche
  de 320 x 240 ; en MJPEG, aussi la plus grande }
Procedure PickTestModes;
Var F, K, B, Big, D, DB : LongInt;
Begin
  TestN := 0;
  For F := FT_MJPEG To FT_NV12 Do
  Begin
    B := -1; Big := -1; DB := 0;
    For K := 0 To NModes - 1 Do
      If ModeI[K][0] = F Then
      Begin
        D := ModeI[K][3] * ModeI[K][4] - 76800;
        If D < 0 Then D := -D;
        If (B < 0) Or (D < DB) Then
        Begin
          B := K; DB := D;
        End;
        If (Big < 0) Or (ModeI[K][3] * ModeI[K][4] > ModeI[Big][3] * ModeI[Big][4]) Then Big := K;
      End;
    If (B >= 0) And (TestN < 4) Then
    Begin
      TestModes[TestN] := B; Inc(TestN);
    End;
    If (F = FT_MJPEG) And (Big >= 0) And (Big <> B) And (TestN < 4) Then
    Begin
      TestModes[TestN] := Big; Inc(TestN);
    End;
  End;
  For K := 0 To NModes - 1 Do
    If Not Decodable(ModeI[K][0]) Then
    Begin
      TInfo('Format ' + ModeDesc(K) + ' : pas d''aper'#135'u, non essay'#130);
      Break;
    End;
End;

Procedure TestBegin;
Var K, N, R : LongInt; S : String;
Begin
  NTL := 0; TestFail := 0; TestIdx := 0; TestN := 0;
  TestWasRun := Running; TestWasMode := RunMode;
  TL(#1 + 'Essai de la cam'#130'ra');
  TOk(DllState = 2, 'Pilote CAMERA.DLL charg'#130);
  If DllState <> 2 Then
  Begin
    TestFinish;
    Exit;
  End;
  StopStream;
  Rescan;
  TOk(OpenRc >= 0, 'Pile USB (GAMEPAD.DLL) ouverte');
  TOk(NCams > 0, IStr(NCams) + ' cam'#130'ra(s) USB vid'#130'o d'#130'tect'#130'e(s)');
  If (OpenRc < 0) Or (NCams = 0) Then
  Begin
    TestFinish;
    Exit;
  End;
  TOk(CInfoRc = 0, 'Cam'#130'ra ' + IStr(CurCam + 1) + ' : ' + CamTitle + ' (' + Hex4(CInfo[1]) + ':' + Hex4(CInfo[2]) + ', ' +
      SpeedShort(CInfo[3]) + ' vitesse, ' + HostTypeName(CInfo[4]) + ')');
  TOk((DescLen > 0) And (CInfo[5] > 0), 'Descripteurs : ' + IStr(DescLen) + ' octets, UVC ' + Bcd(CInfo[5]));
  TOk(NModes > 0, IStr(NModes) + ' format(s) et taille(s) d''image');
  If CInfo[11] <> 0 Then TOk(True, 'Transfert en bloc (point ' + Hex2(CInfo[12]) + 'h)')
  Else TOk(NAlts > 0, 'Transfert isochrone : ' + IStr(NAlts) + ' r'#130'glage(s) de bande');
  LoadCtls;
  N := 0; S := '';
  For K := 0 To 15 Do
    If CtlI[K][0] <> 0 Then Inc(N);
  TInfo(IStr(N) + ' commande(s) de l''image');
  If (CtlI[0][0] <> 0) And CtlCanSet(0) Then
  Begin
    R := CC(FCtlSet, CurCam, 0, CtlI[0][5], 0);
    TOk(R = 0, 'Luminosit'#130' : SET_CUR '#133' ' + IStr(CtlI[0][5]) + ' (' + IStr(CtlI[0][1]) + ' '#133' ' + IStr(CtlI[0][2]) + ')');
  End;
  PickTestModes;
  If TestN = 0 Then TOk(False, 'Aucun format affichable (MJPEG, YUY2, NV12)');
  TestStep := 1;
End;

Procedure TestTick;
Var M, R, F, Dd, De, Fps : LongInt; Ok : Boolean; S : String;
Begin
  Case TestStep Of
    1 : If TestIdx >= TestN Then TestFinish
        Else
        Begin
          M := TestModes[TestIdx];
          R := StartStream(M, 0);
          If R < 0 Then
          Begin
            TOk(False, ModeDesc(M) + ' : ' + ErrName(R));
            Inc(TestIdx);
          End
          Else
          Begin
            TestT0 := MsNow; TestD0 := 0; TestE0 := 0;
            TInfo(ModeDesc(M) + ' '#133' ' + IvTxt(CInfo[19]) + ' i/s, r'#130'glage ' + IStr(CInfo[20]) + ' : 4 s...');
            TestStep := 2;
          End;
        End;
    2 : If (Not Running) Or (MsNow - TestT0 >= 4000) Then
        Begin
          M := TestModes[TestIdx];
          If NTL > 0 Then Dec(NTL);
          RefreshStats;
          F := CStat[0]; Fps := CStat[8];
          Dd := DecOk + DecPart; De := DecErr;
          Ok := Running And (F > 0) And (Dd > 0);
          S := ModeDesc(M) + ' : ' + IStr(F) + ' images, ' + Dec10(Fps) + ' i/s, ' + IStr(CStat[1]) + ' jet'#130'e(s), ' +
               IStr(Dd) + ' d'#130'cod'#130'e(s)';
          If De > 0 Then S := S + ', ' + IStr(De) + ' erreur(s)';
          If Not Running Then S := S + ' - flux interrompu';
          TOk(Ok, S);
          If (Not Ok) And (CStat[2] > 0) Then
            TInfo('  ' + IStr(CStat[2]) + ' charges utiles, ' + IStr(CStat[21]) + ' paquets USB, ' + IStr(CStat[24]) +
                  ' perdus, ' + IStr(CStat[6]) + ' en-t'#136'tes invalides');
          StopStream;
          Inc(TestIdx);
          TestStep := 1;
        End;
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SyncMenu;
Var K : LongInt;
Begin
  For K := 0 To 3 Do MenuCheck(cmCam0 + K, K = CurCam);
  For K := 0 To NViews - 1 Do MenuCheck(cmView0 + K, K = View);
  MenuCheck(cmRun, Running);
End;

Procedure StartUi;
Begin
  If (InDlg = 0) And Not TimerOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_UI, UiMs);
    TimerOn := True;
  End;
End;

Procedure StopUi;
Begin
  If TimerOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_UI);
    TimerOn := False;
  End;
End;

Function Box2(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  StopUi;
  Box2 := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
  StartUi;
End;

Procedure MsgBox(S1, S2, S3 : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S1); BigAdd(S2); BigAdd(S3);
  Dummy := Box2('Cam'#130'ra', MB_OK Or Ico);
End;

Procedure Note(S : String);
Begin
  StatMsg := S;
  StatMsgT := MsNow;
End;

Procedure DoStart(M, K : LongInt);
Var R : LongInt;
Begin
  If TestStep >= 0 Then Exit;
  R := StartStream(M, K);
  AutoStart := R = 0;
  SyncMenu;
  Update;
  If R < 0 Then MsgBox('Impossible de d'#130'marrer ' + ModeDesc(M) + ' :'#10, ErrName(R) + '.', '', MB_ICONEXCLAMATION);
End;

Procedure ToggleRun;
Begin
  If TestStep >= 0 Then Exit;
  If Running Then
  Begin
    StopStream;
    AutoStart := False;
    SyncMenu;
    Update;
  End
  Else If CamReady And (NCams > 0) Then DoStart(SelMode, SelIv)
  Else MsgBox('Aucune cam'#130'ra USB.'#10#10, 'Branchez une cam'#130'ra de la classe vid'#130'o (UVC), puis F5.', '', MB_ICONINFO);
End;

Procedure SetCam(K : LongInt);
Var Was : Boolean;
Begin
  If (K < 0) Or (K > 3) Or (TestStep >= 0) Then Exit;
  If K >= NCams Then
  Begin
    Note('Pas de cam'#130'ra ' + IStr(K + 1) + ' (' + IStr(NCams) + ' branch'#130'e(s))');
    Update;
    Exit;
  End;
  If K = CurCam Then Exit;
  Was := Running;
  StopStream;
  CurCam := K;
  CurHdl := 0;
  LoadCamData;
  TopLine := 0;
  If Was Then
    If StartStream(SelMode, 0) < 0 Then;
  SyncMenu;
  Dirty := True;
  Update;
End;

Procedure SetView(V : LongInt);
Begin
  If (V < 0) Or (V >= NViews) Then Exit;
  If V <> View Then TopLine := 0;
  View := V;
  LastVW := 0;
  If (View = 2) And Not CtlLoaded Then LoadCtls;
  SyncMenu;
  Dirty := True;
  Update;
End;

Procedure Scroll(N : LongInt);
Begin
  If (View <> 1) And (View <> 3) And (View <> 4) Then Exit;
  TopLine := TopLine + N;
  If TopLine > NLines - TARows Then TopLine := NLines - TARows;
  If TopLine < 0 Then TopLine := 0;
  Update;
End;

Procedure SelectMode(M : LongInt);
Var L : LongInt;
Begin
  If NModes = 0 Then Exit;
  If M < 0 Then M := 0;
  If M >= NModes Then M := NModes - 1;
  If M <> SelMode Then SelIv := 0;
  SelMode := M;
  BuildLines;
  L := ModeL0 + SelMode;
  If L < TopLine Then TopLine := L;
  If L >= TopLine + TARows Then TopLine := L - TARows + 1;
  Update;
End;

Procedure NextFmt(D : LongInt);
Begin
  If NModes = 0 Then Exit;
  SelMode := (SelMode + D + NModes) Mod NModes;
  SelIv := 0;
  If Running Then DoStart(SelMode, 0) Else Update;
  Note('Format ' + IStr(SelMode + 1) + ' : ' + ModeDesc(SelMode));
  Update;
End;

Procedure SetIv(D : LongInt);
Var N : LongInt;
Begin
  N := NIvOf(SelMode);
  If N = 0 Then Exit;
  SelIv := (SelIv + D + N) Mod N;
  Update;
End;

{ reglages : envoyer une valeur, puis tout relire (un mode automatique
  change l'etat des autres commandes) }
Procedure SetCtl(I, V : LongInt);
Var R, Mn, Mx : LongInt;
Begin
  If Not CtlCanSet(I) Then Exit;
  Mn := CtlI[I][1]; Mx := CtlI[I][2];
  If (CtlKind(I) <> 3) And (Mx > Mn) Then
  Begin
    If V < Mn Then V := Mn;
    If V > Mx Then V := Mx;
  End;
  R := CC(FCtlSet, CurCam, I, V, 0);
  If R < 0 Then Note(ZStr(LongInt(@CtlI[I][8]), 31) + ' : ' + ErrName(R));
  LoadCtls;
  Update;
End;

Procedure CtlDefaults;
Var K, R : LongInt;
Begin
  If (Not CamReady) Or (NCams = 0) Then Exit;
  If Not CtlLoaded Then LoadCtls;
  For K := 0 To 15 Do
    If CtlCanSet(K) Then R := CC(FCtlSet, CurCam, K, CtlI[K][4], 0);
  LoadCtls;
  Note('Valeurs par d'#130'faut envoy'#130'es '#133' la cam'#130'ra');
  Update;
End;

Procedure ClickCtl(X, Y : LongInt);
Var I, V, Mn, Mx, Rs, B : LongInt;
Begin
  If (Y < 32) Or (Y > 32 + 16 * 22) Then Exit;
  I := (Y - 32) Div 22;
  If (I < 0) Or (I > 15) Or ((Y - 32) Mod 22 > 19) Then Exit;
  If Not CtlCanSet(I) Then Exit;
  Mn := CtlI[I][1]; Mx := CtlI[I][2]; Rs := CtlI[I][3]; V := CtlI[I][5];
  If Rs < 1 Then Rs := 1;
  If (X >= 534) And (X <= 554) Then
  Begin
    If CtlKind(I) = 1 Then SetCtl(I, 0) Else SetCtl(I, V - Rs);
  End
  Else If (X >= 558) And (X <= 578) Then
  Begin
    If CtlKind(I) = 1 Then SetCtl(I, 1) Else SetCtl(I, V + Rs);
  End
  Else If (X >= 582) And (X <= 626) Then SetCtl(I, CtlI[I][4])
  Else If (X >= 258) And (X <= 458) Then
    Case CtlKind(I) Of
      1 : If V <> 0 Then SetCtl(I, 0) Else SetCtl(I, 1);
      3 : Begin
            { mode suivant parmi ceux permis (masque GET_RES) }
            B := V;
            Repeat
              B := B Shl 1;
              If B > 8 Then B := 1;
            Until ((Rs And B) <> 0) Or (B = V);
            SetCtl(I, B);
          End;
    Else
      If Mx > Mn Then
      Begin
        If Mx - Mn > 1000000 Then V := Mn + (X - 258) * ((Mx - Mn) Div 200)
        Else V := Mn + (X - 258) * (Mx - Mn) Div 200;
        V := Mn + ((V - Mn + Rs Div 2) Div Rs) * Rs;
        SetCtl(I, V);
      End;
    End;
End;

Procedure ReqPhoto(Kind : LongInt);
Begin
  If (RawLen <= 0) Or (RawBuf = 0) Then
  Begin
    MsgBox('Aucune image re'#135'ue : d'#130'marrez la cam'#130'ra.', '', '', MB_ICONINFO);
    Exit;
  End;
  If (Kind = 2) And (RawFmt <> FT_MJPEG) Then
  Begin
    MsgBox('L''image en service n''est pas en MJPEG (format ' + FmtName(RawFmt, RawFour) + ') :'#10,
           'enregistrez-la en BMP (Fichier -> Enregistrer la photo).', '', MB_ICONINFO);
    Exit;
  End;
  PhotoDone := 0;
  PhotoReq := Kind;
  If Not ThreadOk Then DoPhoto;
  Note('Photo en cours...');
End;

Procedure PhotoResult;
Var R : LongInt;
Begin
  PhotoDone := 0;
  R := PhotoRc;
  If R = 0 Then
  Begin
    Note('Photo : ' + PhotoName);
    Update;
    MsgBox('Photo enregistr'#130'e dans ' + PhotoName, ' (' + IStr(RawW) + ' x ' + IStr(RawH) + ', ' +
           FmtName(RawFmt, RawFour) + ').', '', MB_ICONINFO);
  End
  Else
  Begin
    Update;
    If R = -1 Then MsgBox('Aucune image re'#135'ue.', '', '', MB_ICONEXCLAMATION)
    Else If R = -7 Then MsgBox('M'#130'moire insuffisante pour la photo.', '', '', MB_ICONEXCLAMATION)
    Else If (R < 0) And (R > -10) Then MsgBox('L''image n''a pas pu '#136'tre d'#130'cod'#130'e (code ' + IStr(R) + ').', '', '', MB_ICONEXCLAMATION)
    Else MsgBox('SYS' + IStr(R) + ': '#130'criture de ' + PhotoName + ' impossible.', '', '', MB_ICONEXCLAMATION);
  End;
End;

Procedure StreamError;
Var R : LongInt;
Begin
  R := WkErr;
  WkErr := 0;
  If Running Then
  Begin
    StopStream;
    AutoStart := R = -6;
    Note('Flux interrompu : ' + ErrName(R));
  End;
  Rescan;
  SyncMenu;
  Dirty := True;
End;

{ recherche discrete (toutes les 2 s) ; demarrage automatique }
Procedure ScanQuiet;
Var N, Sg : LongInt;
Begin
  If Not CamReady Then Exit;
  N := CC(FScan, 0, 0, 0, 0);
  If N < 0 Then N := 0;
  Sg := CamSig(N);
  If (N <> NCams) Or (Sg <> ScanSig) Then
  Begin
    If N > NCams Then Note('Cam'#130'ra branch'#130'e')
    Else If N < NCams Then Note('Cam'#130'ra d'#130'branch'#130'e');
    NCams := N; ScanSig := Sg;
    Resync;
    SyncMenu;
    Dirty := True;
  End;
  If AutoStart And (Not Running) And (NCams > 0) And (TestStep < 0) And (InDlg = 0) Then
  Begin
    AutoStart := False;
    If StartStream(SelMode, SelIv) = 0 Then
    Begin
      AutoStart := True;
      SyncMenu;
    End
    Else Note('D'#130'marrage : ' + ErrName(RunErr));
    Dirty := True;
  End;
End;

Procedure Tick;
Var T : LongInt;
Begin
  If (View = 0) Or (View = 4) Or (TestStep >= 0) Then WkDecode := 1 Else WkDecode := 0;
  If Not ThreadOk Then WkStep;
  If WkErr <> 0 Then StreamError;
  If TestStep >= 0 Then
  Begin
    T := TestStep;
    TestTick;
    If (T <> TestStep) Or (TestStep < 0) Then
    Begin
      If View = 4 Then
      Begin
        BuildLines;
        TopLine := NLines - TARows;
      End;
      SyncMenu;
      Dirty := True;
    End;
  End;
  T := MsNow;
  If T - LastScanT >= 2000 Then
  Begin
    LastScanT := T;
    If TestStep < 0 Then ScanQuiet;
  End;
  If (T - LastStatT >= 500) Or Dirty Then
  Begin
    LastStatT := T;
    RefreshStats;
    If (View <> 1) And (View <> 2) Then Dirty := True;
  End;
  If Dirty Then Update
  Else If FrameSeq <> ShownSeq Then
  Begin
    DrawVideo(0);
    ShownSeq := FrameSeq;
  End;
  If PhotoDone <> 0 Then PhotoResult;
End;

{ ==================================================================== }
{ Rapport                                                               }
{ ==================================================================== }

Function SaveReport(Name : String) : LongInt;
Var F : Text; K, I, E, SvV, SvC : LongInt; S : String;
Begin
  Assign(F, Name);
  Rewrite(F);
  E := IOResult;
  If E <> 0 Then
  Begin
    SaveReport := E;
    Exit;
  End;
  WriteLn(F, 'Camera - rapport - OS2-Zero');
  WriteLn(F, '===========================');
  RefreshStats;
  SvV := View; SvC := TACols;
  TACols := 74;
  NLines := 0;
  BuildInfo;
  BuildFormats;
  If CamReady And (NCams > 0) Then
  Begin
    If Not CtlLoaded Then LoadCtls;
    AddT('Commandes de l''image');
    For I := 0 To 15 Do
    Begin
      S := '  ' + RPad(ZStr(LongInt(@CtlI[I][8]), 31), 32);
      If CtlI[I][0] = 0 Then S := S + 'non disponible'
      Else S := S + CtlVal(I, CtlI[I][5]) + ' (min ' + IStr(CtlI[I][1]) + ', max ' + IStr(CtlI[I][2]) +
                ', pas ' + IStr(CtlI[I][3]) + ', d'#130'faut ' + IStr(CtlI[I][4]) + ')';
      AddL(S);
    End;
  End;
  If NTL > 0 Then
  Begin
    AddL('');
    For K := 0 To NTL - 1 Do AddL(TLines[K]);
  End;
  For K := 0 To NLines - 1 Do
  Begin
    S := Lines[K];
    If (Length(S) > 0) And (S[1] = #1) Then
    Begin
      S := Copy(S, 2, 90);
      WriteLn(F, S);
      For I := 1 To Length(S) Do Write(F, '-');
      WriteLn(F);
    End
    Else WriteLn(F, S);
  End;
  E := IOResult;
  Close(F);
  If IOResult <> 0 Then;
  View := SvV; TACols := SvC;
  Dirty := True;
  SaveReport := E;
End;

Procedure DoSave;
Var E : LongInt;
Begin
  BigLen := 0;
  BigAdd('Enregistrer le rapport dans C:\CAMERA.TXT ?'#10#10);
  BigAdd('Il contient la fiche de la cam'#130'ra, ses formats, ses'#10);
  BigAdd('commandes, les compteurs du flux, le descripteur'#10);
  BigAdd('de configuration et le dernier essai.');
  If Box2('Enregistrer le rapport', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  E := SaveReport('C:\CAMERA.TXT');
  If E = 0 Then MsgBox('Rapport enregistr'#130' dans C:\CAMERA.TXT.', '', '', MB_ICONINFO)
  Else MsgBox('SYS' + IStr(E) + ': Impossible d'''#130'crire C:\CAMERA.TXT.', '', '', MB_ICONEXCLAMATION);
  Update;
End;

Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('Cam'#130'ra montre et essaie la cam'#130'ra USB en service.'#10#10);
  BigAdd('Onglets (menu Affichage, touche Tab) :'#10);
  BigAdd('- Aper'#135'u : l''image et les compteurs du flux ;'#10);
  BigAdd('- Formats : tailles et cadences (Entr'#130'e d'#130'marre) ;'#10);
  BigAdd('- R'#130'glages : luminosit'#130', contraste, exposition... ;'#10);
  BigAdd('- Informations : USB, UVC, descripteurs ;'#10);
  BigAdd('- Test : essai complet de la cam'#130'ra.'#10#10);
  BigAdd('Espace : d'#130'marrer/arr'#136'ter ; P : photo (C:\PHOTOnnn) ;'#10);
  BigAdd('+ et - : format suivant/pr'#130'c'#130'dent ; 1 '#133' 4 : cam'#130'ra ;'#10);
  BigAdd('F5 : rechercher les cam'#130'ras.');
  Dummy := Box2('Utilisation', MB_OK Or MB_ICONINFO);
End;

Procedure ShowCompat;
Begin
  BigLen := 0;
  BigAdd('Cam'#130'ras USB de la classe vid'#130'o (UVC 1.0, 1.1, 1.5) :'#10);
  BigAdd('Anker PowerConf C200, Logitech C270/C920, '#10);
  BigAdd('Microsoft LifeCam et la plupart des webcams.'#10#10);
  BigAdd('Formats affich'#130's : MJPEG, YUY2, NV12 (H.264 : liste).'#10);
  BigAdd('Contr'#147'leurs : EHCI (USB 2.0, haute vitesse) et'#10);
  BigAdd('xHCI (USB 3) ; pas de flux vid'#130'o par OHCI ou UHCI.'#10#10);
  BigAdd('VirtualBox : contr'#147'leur USB 2.0 ou 3.0 et un filtre'#10);
  BigAdd('pour la cam'#130'ra (P'#130'riph'#130'riques -> USB).');
  Dummy := Box2('Cam'#130'ras compatibles', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  MsgBox('Cam'#130'ra - OS2-Zero'#10#10'Aper'#135'u, r'#130'glages, informations et essai des',
         ' cam'#130'ras USB (UVC) par le pilote CAMERA.DLL.'#10#10,
         'Sylvain Maltais - www.gladir.com/os2-0', MB_ICONINFO);
End;

Procedure StartTest;
Begin
  If TestStep >= 0 Then Exit;
  If View <> 4 Then SetView(4);
  TestBegin;
  BuildLines;
  TopLine := NLines - TARows;
  Dirty := True;
  Update;
End;

Procedure ClickText(X, Y : LongInt; Dbl : Boolean);
Var L : LongInt;
Begin
  If (X >= TAX2 - 16) And (X <= TAX2) And (Y >= TAY1) And (Y <= TAY2) Then
  Begin
    If Y <= TAY1 + 16 Then Scroll(-1)
    Else If Y >= TAY2 - 16 Then Scroll(1)
    Else If Y < (TAY1 + TAY2) Div 2 Then Scroll(-(TARows - 1))
    Else Scroll(TARows - 1);
    Exit;
  End;
  If (View = 1) And (Y > TAY1 + 2) And (Y < TAY2) And (X > TAX1) And (X < TAX2 - 17) Then
  Begin
    L := TopLine + (Y - TAY1 - 3) Div 16;
    If (ModeL0 >= 0) And (L >= ModeL0) And (L < ModeL0 + NModes) Then
    Begin
      SelectMode(L - ModeL0);
      If Dbl Then
      Begin
        DoStart(SelMode, SelIv);
        If Running Then SetView(0);
      End;
    End;
  End;
End;

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var K, XX, W : LongInt;
Begin
  If Y < TopH Then
  Begin
    XX := 4;
    For K := 0 To NViews - 1 Do
    Begin
      W := Length(ViewName[K]) * 8 + 20;
      If (X >= XX) And (X <= XX + W) Then SetView(K);
      XX := XX + W + 2;
    End;
    For K := 0 To 3 Do
      If (X >= 536 + K * 23) And (X <= 557 + K * 23) Then SetCam(K);
    Exit;
  End;
  Case View Of
    0 : If (X >= 490) And (X <= 627) Then
        Begin
          If (Y >= 298) And (Y <= 322) Then ToggleRun
          Else If (Y >= 328) And (Y <= 352) Then ReqPhoto(1)
          Else If (Y >= 358) And (Y <= 382) Then
          Begin
            Rescan;
            Dirty := True;
            Update;
          End;
        End;
    1, 3 : ClickText(X, Y, Dbl);
    2 : ClickCtl(X, Y);
    4 : If (X >= 8) And (X <= 160) And (Y >= 30) And (Y <= 54) Then StartTest
        Else ClickText(X, Y, Dbl);
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk, Cc0 : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : If ((Mp1 And $FFFF) = TM_UI) And (InDlg = 0) Then Tick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(Mp1 And $FFFF, CH - 1 - ((Mp1 Shr 16) And $FFFF), Msg = WM_BUTTON1DBLCLK);
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        Case Id Of
          cmPhoto : ReqPhoto(1);
          cmPhotoJpg : ReqPhoto(2);
          cmSave : DoSave;
          cmQuit : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
          cmCam0..cmCam0 + 3 : SetCam(Id - cmCam0);
          cmScan : Begin
                     Rescan;
                     SyncMenu;
                     Dirty := True;
                     Update;
                   End;
          cmRun : ToggleRun;
          cmNextFmt : NextFmt(1);
          cmPrevFmt : NextFmt(-1);
          cmDefaults : CtlDefaults;
          cmView0..cmView0 + 4 : SetView(Id - cmView0);
          cmHelp : ShowHelp;
          cmCompat : ShowCompat;
          cmAbout : About;
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF; Cc0 := Mp2 And $FFFF;
        MainProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_F1 : ShowHelp;
            VK_F3 : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
            VK_F5 : Begin
                      Rescan;
                      SyncMenu;
                      Dirty := True;
                      Update;
                    End;
            VK_TAB : SetView((View + 1) Mod NViews);
            VK_BACKTAB : SetView((View + NViews - 1) Mod NViews);
            VK_SPACE : ToggleRun;
            VK_UP : If View = 1 Then SelectMode(SelMode - 1) Else Scroll(-1);
            VK_DOWN : If View = 1 Then SelectMode(SelMode + 1) Else Scroll(1);
            VK_LEFT : If View = 1 Then SetIv(-1);
            VK_RIGHT : If View = 1 Then SetIv(1);
            VK_ENTER, VK_NEWLINE : If View = 1 Then
                                   Begin
                                     DoStart(SelMode, SelIv);
                                     If Running Then SetView(0);
                                   End;
            VK_PAGEUP : If View = 1 Then SelectMode(SelMode - 10) Else Scroll(-(TARows - 1));
            VK_PAGEDOWN : If View = 1 Then SelectMode(SelMode + 10) Else Scroll(TARows - 1);
            VK_HOME : If View = 1 Then SelectMode(0) Else Scroll(-MaxLines);
            VK_END : If View = 1 Then SelectMode(NModes - 1) Else Scroll(MaxLines);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else If (Fl And KC_CHAR) <> 0 Then
          Case Cc0 Of
            Ord('1')..Ord('4') : SetCam(Cc0 - Ord('1'));
            Ord(' ') : ToggleRun;
            Ord('p'), Ord('P') : ReqPhoto(1);
            Ord('+') : NextFmt(1);
            Ord('-') : NextFmt(-1);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ --- menus (gabarit de PM) --- }

Procedure MAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then S16(@MnTpl, MnLen, MIS_SEPARATOR) Else S16(@MnTpl, MnLen, MIS_TEXT);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  S16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16(@MnTpl, MnSubHdr + 2, 0);
  S16(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmPhoto, 'Enregistrer la ~photo (BMP)'#9'P');
  MAdd(cmPhotoJpg, 'Enregistrer l''image ~JPEG');
  MAdd(cmSave, 'Enregistrer le ~rapport...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Cam'#130'ra');
  MAdd(cmCam0, 'Cam'#130'ra ~1'#9'1');
  MAdd(cmCam0 + 1, 'Cam'#130'ra ~2'#9'2');
  MAdd(cmCam0 + 2, 'Cam'#130'ra ~3'#9'3');
  MAdd(cmCam0 + 3, 'Cam'#130'ra ~4'#9'4');
  MAdd(0, '');
  MAdd(cmRun, '~En marche'#9'Espace');
  MAdd(cmNextFmt, 'Format ~suivant'#9'+');
  MAdd(cmPrevFmt, 'Format ~pr'#130'c'#130'dent'#9'-');
  MAdd(cmDefaults, '~Valeurs par d'#130'faut des r'#130'glages');
  MAdd(0, '');
  MAdd(cmScan, '~Rechercher les cam'#130'ras'#9'F5');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmView0, '~Aper'#135'u');
  MAdd(cmView0 + 1, '~Formats');
  MAdd(cmView0 + 2, '~R'#130'glages');
  MAdd(cmView0 + 3, '~Informations');
  MAdd(cmView0 + 4, '~Test');
  MSubEnd;
  MSubBegin(303, 'A~ide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmCompat, '~Cam'#130'ras compatibles');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de Cam'#130'ra...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

{ ==================================================================== }
{ Mode /TEST                                                            }
{ ==================================================================== }

Procedure Out(S : String);
Begin
  If ToCon Then WriteLn(S) Else ComOut(S);
End;

Procedure OutLines;
Var K : LongInt; S : String;
Begin
  For K := 0 To NLines - 1 Do
  Begin
    S := Lines[K];
    If (Length(S) > 0) And (S[1] = #1) Then S := '== ' + Copy(S, 2, 90);
    Out(S);
  End;
End;

Procedure RunTestCli;
Var K, T : LongInt;
Begin
  Out('WEBCAM /TEST');
  Case DllState Of
    0 : Out('CAMERA.DLL : absente');
    1 : Out('CAMERA.DLL : incomplete (' + DllMissing + ' manque)');
  Else
    Out('CAMERA.DLL : chargee, CamOpen = ' + IStr(OpenRc));
  End;
  WkDecode := 1;
  TestBegin;
  T := MsNow;
  While (TestStep >= 0) And (MsNow - T < 120000) Do
  Begin
    WkStep;
    If WkErr <> 0 Then
    Begin
      Out('flux : ' + ErrName(WkErr));
      WkErr := 0;
      StopStream;
    End;
    TestTick;
    Dummy := DosSleep(5);
  End;
  For K := 0 To NTL - 1 Do
    If (Length(TLines[K]) > 0) And (TLines[K][1] = #1) Then Out('== ' + Copy(TLines[K], 2, 90))
    Else Out(TLines[K]);
  Out('Decodage : ' + IStr(DecOk) + ' completes, ' + IStr(DecPart) + ' partielles, ' + IStr(DecErr) +
      ' erreurs, derniere en ' + IStr(DecMs) + ' ms');
  TACols := 74;
  NLines := 0;
  View := 3;
  BuildInfo;
  OutLines;
  StopStream;
  Out('WEBCAM /TEST : fin');
End;

Var
  Fl, CX, CY, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

Begin
  TestMode := False; ToCon := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn('WEBCAM : Cam'#130'ra - aper'#135'u, r'#130'glages, informations et essai des cam'#130'ras USB.');
      WriteLn;
      WriteLn('Syntaxe : WEBCAM [/TEST [/CON]]');
      WriteLn;
      WriteLn('  /TEST  essai complet '#130'crit sur COM1 (sans fen'#136'tre)');
      WriteLn('  /CON   avec /TEST : sur la sortie standard au lieu de COM1');
      Halt(0);
    End;
    If (S = '/TEST') Or (S = '/test') Or (S = '-TEST') Then TestMode := True;
    If (S = '/CON') Or (S = '/con') Then ToCon := True;
  End;
  View := 0; TopLine := 0; NLines := 0; NCams := 0; CurCam := 0; CurHdl := -1; InDlg := 0;
  Dirty := True; TimerOn := False; PrevOk := False; MainCl := 0; MainFr := 0; MenuH := 0;
  Running := False; RunMode := 0; RunIv := 0; RunErr := 0; SelMode := 0; SelIv := 0;
  WkQuit := 0; WkDone := 0; WkCam := -1; WkRun := 0; WkGen := 0; WkErr := 0; WkDecode := 1; ThreadOk := False;
  RawBuf := 0; RawCap := 0; RawLen := 0; RawFrames := 0; Front := 0; FrameSeq := 0; ShownSeq := 0;
  PhotoReq := 0; PhotoDone := 0; PhotoRc := 0;
  TestStep := -1; NTL := 0; TestFail := 0; StatMsg := ''; StatMsgT := 0;
  LastVW := 0; CtlLoaded := False; AutoStart := True;
  FillChar(CStat, SizeOf(CStat), 0);
  FillChar(CInfo, SizeOf(CInfo), 0);
  TACols := 74; TARows := 22;
  JpgInitTables;
  For K := 0 To 1 Do
  Begin
    BgrBuf[K] := 0; BgrW[K] := 0; BgrH[K] := 0;
    E := 0;
    If DosAllocMem(LongInt(@E), BgrSz, $13) = 0 Then BgrBuf[K] := E;
  End;
  If Not GrowRaw(2097152) Then Dummy := 0;
  YieldT := MsNow; DecT0 := YieldT;
  LoadDll;
  CamStartup;
  Rescan;
  If TestMode Then
  Begin
    RunTestCli;
    If CamReady Then Dummy := CC(FClose, 0, 0, 0, 0);
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadFont;
  InitBmi;
  Dummy := WinRegisterClass(Hab, Z('WebcamMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WebcamMain'), Z2('Cam'#130'ra'),
                               0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then
  Begin
    If CamReady Then Dummy := CC(FClose, 0, 0, 0, 0);
    Halt(1);
  End;
  BuildMenu;
  { fil de calcul (flux et decodage) ; sans lui, la minuterie le remplace }
  WkTid := 0;
  ThreadOk := DosCreateThread(LongInt(@WkTid), LongInt(@WkThread), 0, 0, 131072) = 0;
  { demarrage du format prefere }
  If CamReady And (NCams > 0) Then
    If StartStream(SelMode, SelIv) < 0 Then
    Begin
      AutoStart := False;
      Note('D'#130'marrage : ' + ErrName(RunErr));
    End;
  SyncMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := CX - (Rc[2] - Rc[0]);
  If E < 0 Then E := 0;
  K := CY - (Rc[3] - Rc[1]);
  If K < 0 Then K := 0;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  LastStatT := 0; LastScanT := MsNow;
  StartUi;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopUi;
  StopStream;
  { fin du fil de calcul (une seconde au plus) }
  WkQuit := 1;
  If ThreadOk Then
  Begin
    K := 0;
    While (WkDone = 0) And (K < 50) Do
    Begin
      Dummy := DosSleep(20);
      Inc(K);
    End;
  End;
  If CamReady Then Dummy := CC(FClose, 0, 0, 0, 0);
  Dummy := WinDestroyWindow(MainFr);
End.
