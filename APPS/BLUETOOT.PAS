{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: BLUETOOT - Bluetooth : detection des peripheriques Bluetooth
                (classiques BR/EDR et basse consommation LE) par un
                adaptateur USB ou une carte PCI/PCIe combinee Wi-Fi et
                Bluetooth, noms, classes, force du signal en graphique
                (dossier Outils reseau).
}

{ BLUETOOT [/TEST [/CON]] [/DEMO]

  Application de Presentation Manager (apparence d'OS/2 Warp 3) qui
  cherche les peripheriques Bluetooth a portee et montre ce qu'ils sont :
  nom, adresse BD_ADDR, type (classique BR/EDR, basse consommation LE, ou
  les deux), classe de peripherique decodee en clair (telephone, casque,
  clavier, montre...), force du signal (RSSI en dBm) et son evolution dans
  le temps.

  Fenetre (632 x 420 points) : trois onglets en haut (menu Affichage) et
  les boutons Rechercher / Arreter ; une barre d'etat en bas.
    - Peripheriques : la liste des peripheriques trouves (un carre de
      couleur relie chaque ligne a sa courbe, barres de signal a droite),
      le graphique de la force du signal (courbes de -100 a -30 dBm sur les
      60 dernieres secondes, ou 5 minutes ; la courbe du peripherique
      choisi est epaisse) et le panneau de l'adaptateur ;
    - Details : tout ce qu'on sait du peripherique choisi (classe et
      services, RSSI actuel, minimum, maximum et moyenne, premiere et
      derniere reception, puissance d'emission, apparence et fabricant
      LE, UUID de services, donnees brutes EIR / publicite) ;
    - Adaptateur : l'adaptateur (USB VID:PID, controleur, adresse, version
      HCI et LMP, fabricant de la puce, fonctions), les controleurs USB et
      les peripheriques USB vus, les controleurs sans fil du bus PCI
      (classe 0Dh : 11h Bluetooth, 10h RF, 20h/21h 802.11 ; et les cartes
      reseau 02h/80h, souvent des cartes combinees Wi-Fi + Bluetooth) et le
      journal des commandes et evenements HCI.

  Materiel : un adaptateur Bluetooth est un peripherique USB de classe
  E0h/01h/01h (HCI sur USB) ; les cartes PCI/PCIe ou M.2 combinees Wi-Fi
  et Bluetooth (Intel AX200/AX210, Realtek, MediaTek...) ont leur partie
  Bluetooth sur un port USB interne et sont vues de la meme facon. La pile
  USB est celle de GAMEPAD.DLL (UHCI, OHCI, EHCI, xHCI ; ports racine
  seulement), chargee a la demande par DosLoadModule :
    UsbDevInfo     trouve l'adaptateur (genre 13 "Adaptateur Bluetooth",
                   ou interface E0h/01h/01h) ;
    UsbCtl         envoie les commandes HCI (requete de classe 20h,
                   bRequest 0, wIndex 0 : comme btusb de Linux) ;
    UsbIntOpen / UsbIntRead / UsbIntClose
                   lisent les evenements HCI sur le point d'interruption
                   IN (paquets de wMaxPacketSize mis bout a bout ; ce
                   programme decoupe les evenements d'apres leur en-tete :
                   code, longueur des parametres).
  Le bus ACL (point en bloc) et la voix (isochrone) ne servent pas : on ne
  se connecte a aucun peripherique, on ne fait que les decouvrir.
  Un controleur PCI de classe 0Dh/11h (Bluetooth par PCIe, transport propre
  au fabricant) est montre mais ne peut pas etre pilote ici.

  Commandes HCI (Bluetooth Core, volume 4, partie E) :
    a l'ouverture : HCI_Reset (0C03h), Read_Local_Version_Information
    (1001h), Read_BD_ADDR (1009h), Read_Local_Name (0C14h),
    Read_Local_Supported_Features (1003h), Set_Event_Mask (0C01h :
    masque de Linux, avec l'evenement LE Meta), Write_Inquiry_Mode (0C45h :
    2 = resultats etendus avec RSSI et EIR si la puce sait le faire, sinon
    1 = avec RSSI) ;
    recherche classique : HCI_Inquiry (0401h, LAP general 9E8B33h, 10,24 s)
    -> evenements Inquiry Result (02h), Inquiry Result with RSSI (22h),
    Extended Inquiry Result (2Fh : nom dans l'EIR), Inquiry Complete (01h) ;
    puis Remote_Name_Request (0419h) pour chaque peripherique classique
    sans nom -> Remote Name Request Complete (07h) ;
    recherche LE (si la puce la connait, bit 38 des fonctions) :
    LE_Set_Scan_Parameters (200Bh : balayage actif, 30 ms) et
    LE_Set_Scan_Enable (200Ch, doublons filtres) -> LE Meta (3Eh),
    LE Advertising Report (02h) avec RSSI, nom (AD 08h/09h), puissance
    (0Ah), apparence (19h), donnees du fabricant (FFh), UUID (02h a 07h) ;
    le balayage est arrete et relance toutes les 2 s pour que chaque
    peripherique soit redonne (et son RSSI mis a jour) sans inonder le
    point d'interruption ;
    Recherche continue : l'interrogation classique recommence des que les
    noms sont lus ; sinon la recherche s'arrete apres une interrogation.
  Une seule commande est en cours a la fois (file de 16 commandes ; on
  attend Command Complete 0Eh ou Command Status 0Fh, ou 3 s).

  Programme cooperatif : Presentation Manager n'est pas preempte. Rien ne
  boucle : une minuterie de 25 ms lit les evenements (UsbIntRead) et fait
  avancer la file des commandes ; une minuterie d'une seconde prend un
  echantillon du RSSI de chaque peripherique (moyenne des receptions de la
  seconde) pour le graphique (historique de 300 echantillons). Le dessin se
  fait dans une image de 632 x 420 points (16 couleurs du VGA, police 8 x 16
  lue par VioGetFont) recopiee par GpiDrawBits (seule la partie changee).
  Les minuteries sont arretees pendant qu'une boite de message est ouverte.

  Sans adaptateur (QEMU n'en emule pas), le programme le dit et montre les
  controleurs et les peripheriques USB qu'il voit. Le mode demonstration
  (Recherche -> Mode demonstration, ou BLUETOOT /DEMO) montre l'application
  avec des peripheriques SIMULES : le titre de la fenetre, la barre d'etat
  et le panneau de l'adaptateur le disent, et chaque nom porte "(demo)".

  Fichier -> Enregistrer la liste ecrit la liste et les details dans
  C:\BLUETOOT.TXT. BLUETOOT /TEST ecrit sur COM1 (ou la sortie standard avec
  /CON) l'etat du pilote, les controleurs, l'adaptateur, puis fait une
  recherche de 12 s et ecrit ce qui a ete trouve (essais automatiques). }

Program Bluetoot;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PLong = ^LongInt;

Const
  CW = 632; CH = 420;
  BW = 632; BH = 420;
  TopH = 26;
  StatY = 400;
  { liste }
  LX1 = 4; LY1 = 28; LX2 = 627; LY2 = 226;
  LRow0 = 64; LRows = 10;
  { graphique }
  GX1 = 4; GY1 = 230; GX2 = 436; GY2 = 397;
  PX1 = 44; PX2 = 428; PY1 = 252; PY2 = 374;
  RTop = -30; RBot = -100;
  { panneau de l'adaptateur }
  AX1 = 440; AY1 = 230; AX2 = 627; AY2 = 397;
  { vues de texte }
  TxtRows = 22; TxtY0 = 34; MaxLines = 700;

  MaxBt = 48;                     { peripheriques retenus }
  HistN = 300;                    { echantillons (1 par seconde) }
  MaxUsb = 64;
  MaxPciW = 16;
  MaxLog = 160;
  NCq = 16;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_QUERY = $10; MB_ICONEXCLAMATION = $20; MB_ICONINFO = $30;
  MB_MOVEABLE = $4000; MBID_OK = 1;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_UP = $16; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;

  { commandes }
  cmSave = 100; cmQuit = 101;
  cmScan = 110; cmStop = 111; cmCont = 112; cmBR = 113; cmLE = 114; cmNames = 115;
  cmClear = 116; cmDemo = 117; cmReopen = 118;
  cmView0 = 120; cmSortFound = 123; cmSortSig = 124; cmSortName = 125; cmSpan60 = 126; cmSpan300 = 127;
  cmHelp = 130; cmClasses = 131; cmAbout = 132;

  { minuteries }
  TM_HCI = 1; TM_SEC = 2; TM_START = 3;
  HciMs = 25;

  { couleurs : les 16 du VGA }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);
  DevCol : Array[0..9] Of LongInt = (cBlue, cRed, cDGreen, cMag, cDCyan, cBrown, cDRed, cDMag, cDBlue, cDGray);

  ViewName : Array[0..2] Of String[16] = ('P'#130'riph'#130'riques', 'D'#130'tails', 'Adaptateur');

  { Latin-1 (A0h..FFh) -> page de codes 850 (noms UTF-8 des peripheriques) }
  L1To850 : Array[0..95] Of Byte = (
    $FF, $AD, $BD, $9C, $CF, $BE, $DD, $F5, $F9, $B8, $A6, $AE, $AA, $F0, $A9, $EE,
    $F8, $F1, $FD, $FC, $EF, $E6, $F4, $FA, $F7, $FB, $A7, $AF, $AC, $AB, $F3, $A8,
    $B7, $B5, $B6, $C7, $8E, $8F, $92, $80, $D4, $90, $D2, $D3, $DE, $D6, $D7, $D8,
    $D1, $A5, $E3, $E0, $E2, $E5, $99, $9E, $9D, $EB, $E9, $EA, $9A, $ED, $E8, $E1,
    $85, $A0, $83, $C6, $84, $86, $91, $87, $8A, $82, $88, $89, $8D, $A1, $8C, $8B,
    $D0, $A4, $95, $A2, $93, $E4, $94, $F6, $9B, $97, $A3, $96, $81, $EC, $E7, $98);

  { fabricants (identifiants de la Bluetooth SIG, "Company Identifiers") }
  NComp = 41;
  CompId : Array[0..NComp - 1] Of LongInt = (
    0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 13, 15, 29, 37, 48, 54, 60, 69, 70, 71,
    72, 76, 85, 86, 87, 89, 92, 93, $75, $87, $9E, $E0, $12D, $171, $1DA, $2E5, $38F, 64, 49, 63, $FFFF);
  CompName : Array[0..NComp - 1] Of String[24] = (
    'Ericsson', 'Nokia', 'Intel', 'IBM', 'Toshiba', '3Com', 'Microsoft', 'Motorola', 'Infineon',
    'Qualcomm (CSR)', 'Texas Instruments', 'Broadcom', 'Qualcomm', 'NXP (Philips)', 'STMicroelectronics',
    'Renesas', 'BlackBerry (RIM)', 'Atheros', 'MediaTek', 'Bluegiga',
    'Marvell', 'Apple', 'Plantronics', 'Sony Ericsson', 'Harman', 'Nordic Semiconductor', 'Belkin',
    'Realtek', 'Samsung', 'Garmin', 'Bose', 'Google', 'Sony', 'Amazon', 'Logitech', 'Espressif',
    'Xiaomi', 'Seiko Epson', 'Synopsys', 'Bluetooth SIG', 'essais (FFFFh)');

  HciVer : Array[0..14] Of String[8] = (
    '1.0b', '1.1', '1.2', '2.0+EDR', '2.1+EDR', '3.0+HS', '4.0', '4.1', '4.2', '5.0', '5.1', '5.2',
    '5.3', '5.4', '6.0');

  { peripheriques simules du mode demonstration }
  NDemo = 7;
  DemoName : Array[0..NDemo - 1] Of String[32] = (
    'T'#130'l'#130'phone (d'#130'mo)', 'Casque audio (d'#130'mo)', 'Clavier (d'#130'mo)', 'Montre (d'#130'mo)',
    'Ordinateur portable (d'#130'mo)', 'Thermom'#138'tre (d'#130'mo)', 'Haut-parleur (d'#130'mo)');
  DemoBase : Array[0..NDemo - 1] Of LongInt = (-52, -64, -71, -79, -60, -88, -74);
  DemoBR : Array[0..NDemo - 1] Of LongInt = (1, 1, 0, 0, 1, 0, 1);
  DemoLE : Array[0..NDemo - 1] Of LongInt = (1, 0, 1, 1, 0, 1, 0);
  DemoCod : Array[0..NDemo - 1] Of LongInt = ($5A020C, $240404, 0, 0, $3E010C, 0, $240414);
  DemoApp : Array[0..NDemo - 1] Of LongInt = (-1, -1, $03C1, $00C1, -1, $0300, -1);
  DemoT0 : Array[0..NDemo - 1] Of LongInt = (0, 0, 2, 4, 1, 15, 3);

Type
  TBt = Record
    Used, IsBR, IsLE, Demo : Boolean;
    Addr : Array[0..5] Of Byte;
    AType : LongInt;              { LE : 0 publique, 1 aleatoire ; -1 classique }
    Name : String[48];
    NameSrc : LongInt;            { 0 aucun, 1 abrege, 2 complet ou lu (Remote Name) }
    Cod, Rssi, RMin, RMax, RSum, RCnt, Seen : LongInt;
    First, Last : LongInt;        { ms }
    Psrm, Clk, TxPow, Appear, Company, AdvType, NameTry, Flags : LongInt;
    AccSum, AccN : LongInt;       { receptions de la seconde en cours }
    Uuids : String[80];
    RawLen : LongInt;
    Raw : Array[0..63] Of Byte;   { debut des dernieres donnees EIR ou de publicite }
  End;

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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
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
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  BigBuf : Array[0..3071] Of Byte;
  BigLen : LongInt;
  MnTpl : Array[0..3071] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;

  { image en memoire }
  Fb, Prev : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  PrevOk, Dirty : Boolean;

  { GAMEPAD.DLL }
  DllH, DllState, OpenRc : LongInt;   { DllState : 0 absente, 1 incomplete, 2 prete }
  FnOpen, FnClose, FnHostCount, FnHostInfo, FnDevCount, FnDevInfo, FnCtl, FnPoll : LongInt;
  FnIntOpen, FnIntRead, FnIntClose : LongInt;
  DllMissing : String[40];
  UsbOpened : Boolean;

  { controleurs et peripheriques USB vus }
  NHost : LongInt;
  HostTyp, HostVen, HostDev, HostState, HostPorts : Array[0..7] Of LongInt;
  HostName : Array[0..7] Of String[48];
  NUsb : LongInt;
  UHdl, UHost, UPort, USpeed, UVid, UPid, UCls, UKind, UICls, UISub, UIProto : Array[0..MaxUsb - 1] Of LongInt;
  UProd, UManu, UKName : Array[0..MaxUsb - 1] Of String[48];

  { controleurs sans fil du bus PCI }
  NPciW : LongInt;
  PwBdf, PwVid, PwDid, PwCls : Array[0..MaxPciW - 1] Of LongInt;

  { adaptateur }
  NAdapt, AdIdx, AdHdl, IntQ : LongInt;
  AdState : LongInt;    { 0 rien, 1 ouverture HCI, 2 pret, 3 erreur }
  AdErr : String[80];
  HciOk, LeOk, EirOk, RssiOk : Boolean;
  AdAddr : Array[0..5] Of Byte;
  AdName : String[48];
  AdHciVer, AdHciRev, AdLmpVer, AdLmpSub, AdManu : LongInt;
  AdFeat : Array[0..7] Of Byte;
  InqMode : LongInt;

  { file des commandes HCI }
  CqOp, CqLen : Array[0..NCq - 1] Of LongInt;
  CqDat : Array[0..NCq - 1, 0..31] Of Byte;
  CqHead, CqN : LongInt;
  PendOp, PendT0, Credits, CtlFails : LongInt;
  CmdBuf : Array[0..63] Of Byte;

  { evenements }
  RxBuf : Array[0..1023] Of Byte;
  Ev : Array[0..263] Of Byte;
  EvLen, EvCount, EvLost : LongInt;

  { recherche }
  Scanning, Continuous, WantBR, WantLE, WantNames, StartWanted : Boolean;
  InqActive, InqQueued, LeScanOn, LeQueued : Boolean;
  InqCount, InqT0, LeT0, ScanT0, NameBusy, NameT0, InqFailT, LeFails : LongInt;

  { peripheriques }
  Bt : Array[0..MaxBt - 1] Of TBt;
  NBt : LongInt;
  Hist : Array[0..MaxBt - 1, 0..HistN - 1] Of Byte;   { RSSI + 128 ; 0 : rien }
  HPos, NSamples : LongInt;
  Order : Array[0..MaxBt - 1] Of LongInt;
  NOrd, Sel, ListTop : LongInt;
  SortMode : LongInt;       { 0 ordre de decouverte, 1 signal, 2 nom }
  Span : LongInt;

  { mode demonstration }
  DemoOn : Boolean;
  DemoT, Seed : LongInt;

  { journal HCI }
  LogL : Array[0..MaxLog - 1] Of String[76];
  LogN, LogHead : LongInt;

  { vues et fenetre }
  View, TopLine, NLines : LongInt;
  Lines : Array[0..MaxLines - 1] Of String[90];
  TimersOn : Boolean;
  InDlg : LongInt;
  LastDraw, AnimT : LongInt;
  TestMode, ToCon : Boolean;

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

Procedure WrL(A, V : LongInt);
Begin
  PLong(A)^ := V;
End;

Function RdL(A : LongInt) : LongInt;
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

Function Cut(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N - 1) + '>';
  Cut := S;
End;

Function Trim0(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim0 := S;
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

Function MsNow : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  MsNow := T;
End;

{ nombres pseudo-aleatoires (mode demonstration) }
Function Rnd(N : LongInt) : LongInt;
Begin
  Seed := Seed * 1103515245 + 12345;
  If N <= 0 Then Rnd := 0
  Else Rnd := ((Seed Shr 8) And $7FFFFF) Mod N;
End;

{ octet signe }
Function SByte(V : LongInt) : LongInt;
Begin
  V := V And 255;
  If V > 127 Then V := V - 256;
  SByte := V;
End;

Function Dur(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  If S < 60 Then Dur := IStr(S) + ' s'
  Else If S < 3600 Then Dur := IStr(S Div 60) + ' min ' + IStr(S Mod 60) + ' s'
  Else Dur := IStr(S Div 3600) + ' h ' + IStr((S Div 60) Mod 60) + ' min';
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

Procedure Out(S : String);
Begin
  If ToCon Then WriteLn(S) Else ComOut(S);
End;

{ ==================================================================== }
{ Journal HCI                                                           }
{ ==================================================================== }

Procedure LogAdd(S : String);
Var K, T : LongInt;
Begin
  If LogN < MaxLog Then
  Begin
    K := (LogHead + LogN) Mod MaxLog;
    Inc(LogN);
  End
  Else
  Begin
    K := LogHead;
    LogHead := (LogHead + 1) Mod MaxLog;
  End;
  T := (MsNow Div 100) Mod 1000000;
  LogL[K] := LPad(IStr(T Div 10), 5) + ',' + IStr(T Mod 10) + ' ' + Copy(S, 1, 68);
  If TestMode Then Out('  [HCI] ' + S);
End;

{ ==================================================================== }
{ GAMEPAD.DLL (chargee a la demande)                                     }
{ ==================================================================== }

{ appel d'une exportation de la DLL (7 parametres au plus ; les
  parametres en trop ne sont pas lus ; la pile est remise par ESP) }
Function DCall(F, P1, P2, P3, P4, P5, P6, P7 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P7
      push eax
      mov eax,P6
      push eax
      mov eax,P5
      push eax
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
  DCall := R;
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
  FnOpen := 0; FnClose := 0; FnHostCount := 0; FnHostInfo := 0; FnDevCount := 0; FnDevInfo := 0;
  FnCtl := 0; FnPoll := 0; FnIntOpen := 0; FnIntRead := 0; FnIntClose := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('GAMEPAD'), LongInt(@DllH)) <> 0 Then
  Begin
    DllH := 0;
    Exit;
  End;
  FnOpen := GetFn('GpOpen');
  FnClose := GetFn('GpClose');
  FnHostCount := GetFn('GpHostCount');
  FnHostInfo := GetFn('GpHostInfo');
  FnDevCount := GetFn('UsbDevCount');
  FnDevInfo := GetFn('UsbDevInfo');
  FnCtl := GetFn('UsbCtl');
  FnPoll := GetFn('UsbPoll');
  FnIntOpen := GetFn('UsbIntOpen');
  FnIntRead := GetFn('UsbIntRead');
  FnIntClose := GetFn('UsbIntClose');
  If (FnOpen = 0) Or (FnDevInfo = 0) Or (FnCtl = 0) Or (FnHostInfo = 0) Then DllState := 1
  Else DllState := 2;
End;

Function DllReady : Boolean;
Begin
  DllReady := (DllState = 2) And UsbOpened And (OpenRc >= 0);
End;

{ peut parler HCI : la DLL a les exportations du point d'interruption }
Function IntOk : Boolean;
Begin
  IntOk := (FnIntOpen <> 0) And (FnIntRead <> 0) And (FnIntClose <> 0);
End;

{ ==================================================================== }
{ Bus PCI : controleurs sans fil                                        }
{ ==================================================================== }

Procedure OutL(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,eax
  end;
End;

Function InL(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    in eax,dx
    mov R,eax
  end;
  InL := R;
End;

Function PciRead(A, R : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (R And $FC));
  PciRead := InL($CFC);
End;

{ classe 0Dh (sans fil : 11h Bluetooth, 10h RF, 20h/21h 802.11...) et
  cartes reseau 02h/80h (souvent des cartes combinees Wi-Fi + Bluetooth) }
Procedure ScanPci;
Var Bus, Dev, Fn, A, Id, Cc, NF : LongInt;
Begin
  NPciW := 0;
  For Bus := 0 To 31 Do
    For Dev := 0 To 31 Do
    Begin
      NF := 1;
      For Fn := 0 To 7 Do
      Begin
        If Fn >= NF Then Break;
        A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8);
        Id := PciRead(A, 0);
        If (Id And $FFFF) = $FFFF Then
        Begin
          If Fn = 0 Then Break;
          Continue;
        End;
        If (Fn = 0) And ((PciRead(A, $0C) And $800000) <> 0) Then NF := 8;
        Cc := (PciRead(A, 8) Shr 16) And $FFFF;
        If (((Cc Shr 8) = $0D) Or (Cc = $0280)) And (NPciW < MaxPciW) Then
        Begin
          PwBdf[NPciW] := (Bus Shl 8) Or (Dev Shl 3) Or Fn;
          PwVid[NPciW] := Id And $FFFF;
          PwDid[NPciW] := (Id Shr 16) And $FFFF;
          PwCls[NPciW] := Cc;
          Inc(NPciW);
        End;
      End;
    End;
End;

Function PciClassName(C : LongInt) : String;
Begin
  Case C Of
    $0D00 : PciClassName := 'IrDA';
    $0D01 : PciClassName := 'infrarouge grand public';
    $0D10 : PciClassName := 'radiofr'#130'quence';
    $0D11 : PciClassName := 'Bluetooth';
    $0D12 : PciClassName := 'large bande';
    $0D20 : PciClassName := 'Ethernet 802.11a';
    $0D21 : PciClassName := 'Ethernet 802.11b';
    $0D40 : PciClassName := 'cellulaire';
    $0280 : PciClassName := 'r'#130'seau (souvent Wi-Fi)';
  Else
    PciClassName := 'sans fil (' + Hex4(C) + 'h)';
  End;
End;

Function PciVenName(V : LongInt) : String;
Begin
  Case V Of
    $8086 : PciVenName := 'Intel';
    $10EC : PciVenName := 'Realtek';
    $14C3 : PciVenName := 'MediaTek';
    $168C : PciVenName := 'Qualcomm Atheros';
    $17CB : PciVenName := 'Qualcomm';
    $14E4 : PciVenName := 'Broadcom';
    $11AB : PciVenName := 'Marvell';
    $1B4B : PciVenName := 'Marvell';
  Else
    PciVenName := '';
  End;
End;

Function BdfStr(B : LongInt) : String;
Begin
  BdfStr := Hex2((B Shr 8) And 255) + ':' + Hex2((B Shr 3) And 31) + '.' + IStr(B And 7);
End;

{ ==================================================================== }
{ Controleurs et peripheriques USB                                      }
{ ==================================================================== }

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
    0 : SpeedName := 'basse vitesse';
    1 : SpeedName := 'pleine vitesse';
    2 : SpeedName := 'haute vitesse';
    3 : SpeedName := 'super vitesse';
  Else
    SpeedName := 'vitesse ' + IStr(V);
  End;
End;

Function UsbVenName(V : LongInt) : String;
Begin
  Case V Of
    $8087 : UsbVenName := 'Intel';
    $0BDA : UsbVenName := 'Realtek';
    $0A12 : UsbVenName := 'Cambridge Silicon Radio';
    $0A5C : UsbVenName := 'Broadcom';
    $0E8D : UsbVenName := 'MediaTek';
    $13D3 : UsbVenName := 'IMC Networks (AzureWave)';
    $0CF3 : UsbVenName := 'Qualcomm Atheros';
    $0489 : UsbVenName := 'Foxconn';
    $04CA : UsbVenName := 'Lite-On';
    $05AC : UsbVenName := 'Apple';
    $2357 : UsbVenName := 'TP-Link';
    $0B05 : UsbVenName := 'ASUS';
    $1131 : UsbVenName := 'ISSC';
    $1D6B : UsbVenName := 'Linux Foundation';
  Else
    UsbVenName := '';
  End;
End;

Function IsBtDev(K : LongInt) : Boolean;
Begin
  IsBtDev := (UKind[K] = 13) Or ((UICls[K] = $E0) And (UISub[K] = 1) And (UIProto[K] = 1));
End;

{ relit les controleurs et les peripheriques USB ; choisit l'adaptateur }
Procedure ReadUsb;
Var K, N, H, D : LongInt; Inf : Array[0..79] Of LongInt; Hd : Array[0..31] Of LongInt;
Begin
  NHost := 0; NUsb := 0; NAdapt := 0;
  If Not DllReady Then Exit;
  N := DCall(FnHostCount, 0, 0, 0, 0, 0, 0, 0);
  If (N < 0) Or (N > 8) Then N := 0;
  For H := 0 To N - 1 Do
    If DCall(FnHostInfo, H, LongInt(@Hd), 0, 0, 0, 0, 0) = 0 Then
    Begin
      HostTyp[NHost] := Hd[0]; HostVen[NHost] := Hd[1]; HostDev[NHost] := Hd[2];
      HostPorts[NHost] := Hd[5]; HostState[NHost] := Hd[7];
      HostName[NHost] := ZStr(LongInt(@Hd) + 64, 48);
      Inc(NHost);
    End;
  N := MaxUsb;
  If FnDevCount <> 0 Then N := DCall(FnDevCount, 0, 0, 0, 0, 0, 0, 0);
  If (N < 0) Or (N > MaxUsb) Then N := MaxUsb;
  For D := 0 To N - 1 Do
    If (DCall(FnDevInfo, D, LongInt(@Inf), 0, 0, 0, 0, 0) <> 0) And (NUsb < MaxUsb) Then
    Begin
      K := NUsb;
      UHdl[K] := Inf[0]; UHost[K] := Inf[1]; UPort[K] := Inf[2]; USpeed[K] := Inf[4];
      UVid[K] := Inf[5]; UPid[K] := Inf[6]; UCls[K] := Inf[9]; UKind[K] := Inf[10];
      UICls[K] := Inf[11]; UISub[K] := Inf[12]; UIProto[K] := Inf[13];
      UManu[K] := ZStr(LongInt(@Inf) + 64, 48);
      UProd[K] := ZStr(LongInt(@Inf) + 128, 48);
      UKName[K] := ZStr(LongInt(@Inf) + 256, 48);
      If IsBtDev(K) Then Inc(NAdapt);
      Inc(NUsb);
    End;
End;

Function FindAdapter : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To NUsb - 1 Do
    If (R < 0) And IsBtDev(K) Then R := K;
  FindAdapter := R;
End;

Function HostOf(K : LongInt) : String;
Begin
  If (UHost[K] >= 0) And (UHost[K] < NHost) Then
    HostOf := HostTypeName(HostTyp[UHost[K]]) + ' n'#248' ' + IStr(UHost[K] + 1) + ', port ' + IStr(UPort[K])
  Else HostOf := 'contr'#147'leur ' + IStr(UHost[K] + 1) + ', port ' + IStr(UPort[K]);
End;

{ ==================================================================== }
{ Textes : classes, fabricants, adresses                                 }
{ ==================================================================== }

Function CompanyName(C : LongInt) : String;
Var K : LongInt;
Begin
  CompanyName := 'fabricant ' + IStr(C) + ' (' + Hex4(C) + 'h)';
  For K := 0 To NComp - 1 Do
    If CompId[K] = C Then CompanyName := CompName[K];
End;

Function VerName(V : LongInt) : String;
Begin
  If (V >= 0) And (V <= 14) Then VerName := HciVer[V] Else VerName := 'version ' + IStr(V);
End;

Function AddrStr(A : PBytes) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 5 DownTo 0 Do
  Begin
    S := S + Hex2(A^[K]);
    If K > 0 Then S := S + ':';
  End;
  AddrStr := S;
End;

{ classe principale (bits 8 a 12 de la classe de peripherique) }
Function MajorName(Cod : LongInt) : String;
Begin
  Case (Cod Shr 8) And 31 Of
    0 : MajorName := 'Divers';
    1 : MajorName := 'Ordinateur';
    2 : MajorName := 'T'#130'l'#130'phone';
    3 : MajorName := 'Point d''acc'#138's r'#130'seau';
    4 : MajorName := 'Audio / vid'#130'o';
    5 : MajorName := 'P'#130'riph'#130'rique';
    6 : MajorName := 'Imagerie';
    7 : MajorName := 'Objet port'#130;
    8 : MajorName := 'Jouet';
    9 : MajorName := 'Sant'#130;
    31 : MajorName := 'Non class'#130;
  Else
    MajorName := 'Classe ' + IStr((Cod Shr 8) And 31);
  End;
End;

{ genre en clair (classe principale et secondaire) }
Function CodName(Cod : LongInt) : String;
Var Mi, Ma : LongInt; S : String;
Begin
  Ma := (Cod Shr 8) And 31;
  Mi := (Cod Shr 2) And 63;
  S := '';
  Case Ma Of
    1 :
      Case Mi Of
        1 : S := 'Ordinateur de bureau';
        2 : S := 'Serveur';
        3 : S := 'Ordinateur portable';
        4 : S := 'Ordinateur de poche';
        5 : S := 'Assistant personnel';
        6 : S := 'Ordinateur port'#130;
        7 : S := 'Tablette';
      Else
        S := 'Ordinateur';
      End;
    2 :
      Case Mi Of
        1 : S := 'T'#130'l'#130'phone cellulaire';
        2 : S := 'T'#130'l'#130'phone sans fil';
        3 : S := 'T'#130'l'#130'phone intelligent';
        4 : S := 'Modem';
        5 : S := 'Acc'#138's RNIS';
      Else
        S := 'T'#130'l'#130'phone';
      End;
    3 : S := 'Point d''acc'#138's r'#130'seau';
    4 :
      Case Mi Of
        1 : S := 'Casque-micro';
        2 : S := 'Mains libres';
        4 : S := 'Microphone';
        5 : S := 'Haut-parleur';
        6 : S := 'Casque d'''#130'coute';
        7 : S := 'Audio portable';
        8 : S := 'Autoradio';
        9 : S := 'D'#130'codeur';
        10 : S := 'Cha'#140'ne Hi-Fi';
        11 : S := 'Magn'#130'toscope';
        12 : S := 'Cam'#130'ra vid'#130'o';
        13 : S := 'Cam'#130'scope';
        14 : S := 'Moniteur vid'#130'o';
        15 : S := 'Moniteur et haut-parleurs';
        16 : S := 'Visioconf'#130'rence';
        18 : S := 'Jeu / jouet';
      Else
        S := 'Audio / vid'#130'o';
      End;
    5 :
      Begin
        Case (Mi Shr 4) And 3 Of
          1 : S := 'Clavier';
          2 : S := 'Souris';
          3 : S := 'Clavier et souris';
        End;
        Case Mi And 15 Of
          1 : If S = '' Then S := 'Manette (joystick)' Else S := S + ', manette';
          2 : If S = '' Then S := 'Manette de jeu' Else S := S + ', manette de jeu';
          3 : If S = '' Then S := 'T'#130'l'#130'commande' Else S := S + ', t'#130'l'#130'commande';
          4 : If S = '' Then S := 'Capteur' Else S := S + ', capteur';
          5 : If S = '' Then S := 'Tablette graphique' Else S := S + ', tablette';
          6 : If S = '' Then S := 'Lecteur de cartes' Else S := S + ', lecteur de cartes';
          7 : If S = '' Then S := 'Stylet num'#130'rique' Else S := S + ', stylet';
        End;
        If S = '' Then S := 'P'#130'riph'#130'rique d''entr'#130'e';
      End;
    6 :
      Begin
        If (Mi And $20) <> 0 Then S := 'Imprimante'
        Else If (Mi And $10) <> 0 Then S := 'Num'#130'riseur'
        Else If (Mi And 8) <> 0 Then S := 'Appareil photo'
        Else If (Mi And 4) <> 0 Then S := 'Afficheur'
        Else S := 'Imagerie';
      End;
    7 :
      Case Mi Of
        1 : S := 'Montre';
        2 : S := 'T'#130'l'#130'avertisseur';
        3 : S := 'Veste';
        4 : S := 'Casque';
        5 : S := 'Lunettes';
      Else
        S := 'Objet port'#130;
      End;
    8 :
      Case Mi Of
        1 : S := 'Robot';
        2 : S := 'V'#130'hicule';
        3 : S := 'Poup'#130'e';
        4 : S := 'Manette';
        5 : S := 'Jeu';
      Else
        S := 'Jouet';
      End;
    9 :
      Case Mi Of
        1 : S := 'Tensiom'#138'tre';
        2 : S := 'Thermom'#138'tre';
        3 : S := 'Balance';
        4 : S := 'Glucom'#138'tre';
        5 : S := 'Oxym'#138'tre de pouls';
        6 : S := 'Cardiofr'#130'quencem'#138'tre';
      Else
        S := 'Appareil de sant'#130;
      End;
  Else
    S := MajorName(Cod);
  End;
  CodName := S;
End;

{ services annonces (bits 13 a 23) }
Function SvAdd(S : String; Cod, B : LongInt; T : String) : String;
Begin
  If (Cod And (1 Shl B)) <> 0 Then
  Begin
    If S <> '' Then S := S + ', ';
    S := S + T;
  End;
  SvAdd := S;
End;

Function ServNames(Cod : LongInt) : String;
Var S : String;
Begin
  S := '';
  S := SvAdd(S, Cod, 13, 'd'#130'couvrable limit'#130);
  S := SvAdd(S, Cod, 14, 'LE audio');
  S := SvAdd(S, Cod, 16, 'positionnement');
  S := SvAdd(S, Cod, 17, 'r'#130'seau');
  S := SvAdd(S, Cod, 18, 'rendu');
  S := SvAdd(S, Cod, 19, 'capture');
  S := SvAdd(S, Cod, 20, 'transfert d''objets');
  S := SvAdd(S, Cod, 21, 'audio');
  S := SvAdd(S, Cod, 22, 't'#130'l'#130'phonie');
  S := SvAdd(S, Cod, 23, 'information');
  If S = '' Then S := 'aucun';
  ServNames := S;
End;

{ apparence LE (AD 19h) }
Function AppearName(V : LongInt) : String;
Var S : String;
Begin
  Case V Of
    $03C1 : S := 'Clavier';
    $03C2 : S := 'Souris';
    $03C3 : S := 'Manette (joystick)';
    $03C4 : S := 'Manette de jeu';
    $03C5 : S := 'Tablette graphique';
    $03C6 : S := 'Lecteur de cartes';
    $03C7 : S := 'Stylet num'#130'rique';
    $03C8 : S := 'Lecteur de codes-barres';
    $0941 : S := #144'couteur';
    $0942 : S := 'Casque-micro';
    $0943 : S := 'Casque d'''#130'coute';
    $0841 : S := 'Haut-parleur';
    $0842 : S := 'Barre de son';
  Else
    S := '';
  End;
  If S = '' Then
    Case V Shr 6 Of
      0 : S := 'Inconnu';
      1 : S := 'T'#130'l'#130'phone';
      2 : S := 'Ordinateur';
      3 : S := 'Montre';
      4 : S := 'Horloge';
      5 : S := 'Afficheur';
      6 : S := 'T'#130'l'#130'commande';
      7 : S := 'Lunettes';
      8 : S := 'Balise (tag)';
      9 : S := 'Porte-cl'#130's';
      10 : S := 'Lecteur multim'#130'dia';
      11 : S := 'Lecteur de codes-barres';
      12 : S := 'Thermom'#138'tre';
      13 : S := 'Cardiofr'#130'quencem'#138'tre';
      14 : S := 'Tensiom'#138'tre';
      15 : S := 'P'#130'riph'#130'rique HID';
      16 : S := 'Glucom'#138'tre';
      17 : S := 'Capteur de course';
      18 : S := 'Capteur de cyclisme';
      33 : S := 'Haut-parleur / audio';
      37 : S := 'Audio portable';
      49 : S := 'Oxym'#138'tre de pouls';
    Else
      S := 'Apparence ' + Hex4(V) + 'h';
    End;
  AppearName := S;
End;

{ genre affiche dans la liste }
Function KindOf(D : LongInt) : String;
Var S : String;
Begin
  S := '';
  If Bt[D].Cod <> 0 Then S := CodName(Bt[D].Cod)
  Else If Bt[D].Appear >= 0 Then S := AppearName(Bt[D].Appear)
  Else If Bt[D].Company >= 0 Then S := 'Balise ' + CompanyName(Bt[D].Company)
  Else If Bt[D].IsLE Then S := 'Appareil LE'
  Else S := 'Inconnu';
  KindOf := S;
End;

Function TypeOf(D : LongInt) : String;
Begin
  If Bt[D].IsBR And Bt[D].IsLE Then TypeOf := 'BR+LE'
  Else If Bt[D].IsLE Then TypeOf := 'LE'
  Else TypeOf := 'BR';
End;

Function DevName(D : LongInt) : String;
Begin
  If Bt[D].Name <> '' Then DevName := Bt[D].Name
  Else If Bt[D].NameTry > 0 Then DevName := '(sans nom)'
  Else DevName := '(nom inconnu)';
End;

Function RssiStr(D : LongInt) : String;
Begin
  If Bt[D].Rssi <= -127 Then RssiStr := '   ?'
  Else RssiStr := LPad(IStr(Bt[D].Rssi), 4) + ' dBm';
End;

{ qualite du signal en 0..5 barres }
Function Bars(R : LongInt) : LongInt;
Begin
  If R <= -127 Then Bars := 0
  Else If R >= -55 Then Bars := 5
  Else If R >= -65 Then Bars := 4
  Else If R >= -75 Then Bars := 3
  Else If R >= -85 Then Bars := 2
  Else Bars := 1;
End;

Function Quality(R : LongInt) : String;
Begin
  Case Bars(R) Of
    5 : Quality := 'excellent (tout pr'#138's)';
    4 : Quality := 'tr'#138's bon';
    3 : Quality := 'bon';
    2 : Quality := 'faible';
    1 : Quality := 'tr'#138's faible (limite de port'#130'e)';
  Else
    Quality := 'inconnu';
  End;
End;

Function HciStatus(St : LongInt) : String;
Var S : String;
Begin
  Case St Of
    $00 : S := 'succ'#138's';
    $01 : S := 'commande HCI inconnue';
    $02 : S := 'connexion inconnue';
    $03 : S := 'panne mat'#130'rielle';
    $04 : S := 'd'#130'lai de page d'#130'pass'#130;
    $07 : S := 'm'#130'moire insuffisante';
    $08 : S := 'd'#130'lai de connexion d'#130'pass'#130;
    $0C : S := 'commande refus'#130'e';
    $11 : S := 'non pris en charge';
    $12 : S := 'param'#138'tres invalides';
    $1F : S := 'erreur non pr'#130'cis'#130'e';
    $22 : S := 'd'#130'lai LL d'#130'pass'#130;
  Else
    S := 'erreur ' + Hex2(St) + 'h';
  End;
  HciStatus := S;
End;

Function OpName(Op : LongInt) : String;
Var S : String;
Begin
  Case Op Of
    $0C03 : S := 'HCI_Reset';
    $1001 : S := 'Read_Local_Version_Information';
    $1003 : S := 'Read_Local_Supported_Features';
    $1009 : S := 'Read_BD_ADDR';
    $0C14 : S := 'Read_Local_Name';
    $0C01 : S := 'Set_Event_Mask';
    $0C45 : S := 'Write_Inquiry_Mode';
    $0401 : S := 'Inquiry';
    $0402 : S := 'Inquiry_Cancel';
    $0419 : S := 'Remote_Name_Request';
    $041A : S := 'Remote_Name_Request_Cancel';
    $200B : S := 'LE_Set_Scan_Parameters';
    $200C : S := 'LE_Set_Scan_Enable';
  Else
    S := 'commande ' + Hex4(Op) + 'h';
  End;
  OpName := S;
End;

{ nom UTF-8 -> page de codes 850 }
Function Utf8(P : PBytes; N : LongInt) : String;
Var S : String; K, C, C2, U : LongInt;
Begin
  S := '';
  K := 0;
  While (K < N) And (Length(S) < 48) Do
  Begin
    C := P^[K];
    If C = 0 Then Break;
    If C < $80 Then
    Begin
      If C >= 32 Then S := S + Chr(C) Else S := S + ' ';
      Inc(K);
    End
    Else If ((C And $E0) = $C0) And (K + 1 < N) Then
    Begin
      C2 := P^[K + 1];
      U := ((C And $1F) Shl 6) Or (C2 And $3F);
      If (U >= $A0) And (U <= $FF) Then S := S + Chr(L1To850[U - $A0]) Else S := S + '?';
      K := K + 2;
    End
    Else If ((C And $F0) = $E0) And (K + 2 < N) Then
    Begin
      U := ((C And 15) Shl 12) Or ((P^[K + 1] And $3F) Shl 6) Or (P^[K + 2] And $3F);
      If (U = $2018) Or (U = $2019) Then S := S + ''''
      Else If (U = $2013) Or (U = $2014) Then S := S + '-'
      Else If (U = $201C) Or (U = $201D) Then S := S + '"'
      Else S := S + '?';
      K := K + 3;
    End
    Else If (C And $F8) = $F0 Then
    Begin
      S := S + '?';
      K := K + 4;
    End
    Else
    Begin
      S := S + '?';
      Inc(K);
    End;
  End;
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Utf8 := S;
End;

{ ==================================================================== }
{ Peripheriques trouves                                                 }
{ ==================================================================== }

Function FindBt(P : PBytes) : LongInt;
Var D, K : LongInt; Same : Boolean;
Begin
  FindBt := -1;
  For D := 0 To NBt - 1 Do
  Begin
    Same := True;
    For K := 0 To 5 Do
      If Bt[D].Addr[K] <> P^[K] Then Same := False;
    If Same Then
    Begin
      FindBt := D;
      Exit;
    End;
  End;
End;

{ trouve ou ajoute le peripherique d'adresse P^[0..5] ; -1 si la table est pleine }
Function GetBt(P : PBytes) : LongInt;
Var D, K : LongInt;
Begin
  D := FindBt(P);
  If D < 0 Then
  Begin
    If NBt >= MaxBt Then
    Begin
      GetBt := -1;
      Exit;
    End;
    D := NBt;
    Inc(NBt);
    FillChar(Bt[D], SizeOf(TBt), 0);
    Bt[D].Used := True;
    For K := 0 To 5 Do Bt[D].Addr[K] := P^[K];
    Bt[D].AType := -1; Bt[D].Rssi := -128; Bt[D].RMin := 0; Bt[D].RMax := -128;
    Bt[D].TxPow := -128; Bt[D].Appear := -1; Bt[D].Company := -1; Bt[D].Flags := -1;
    Bt[D].First := MsNow; Bt[D].Name := ''; Bt[D].Uuids := '';
    For K := 0 To HistN - 1 Do Hist[D, K] := 0;
    Dirty := True;
  End;
  GetBt := D;
End;

Procedure GotRssi(D, R : LongInt);
Begin
  Bt[D].Last := MsNow;
  Inc(Bt[D].Seen);
  If (R > -127) And (R < 21) Then
  Begin
    Bt[D].Rssi := R;
    If (Bt[D].RCnt = 0) Or (R < Bt[D].RMin) Then Bt[D].RMin := R;
    If (Bt[D].RCnt = 0) Or (R > Bt[D].RMax) Then Bt[D].RMax := R;
    Bt[D].RSum := Bt[D].RSum + R;
    Inc(Bt[D].RCnt);
    Bt[D].AccSum := Bt[D].AccSum + R;
    Inc(Bt[D].AccN);
  End;
  Dirty := True;
End;

Procedure SetName(D : LongInt; S : String; Src : LongInt);
Begin
  If S = '' Then Exit;
  If Src >= Bt[D].NameSrc Then
  Begin
    Bt[D].Name := S;
    Bt[D].NameSrc := Src;
    Dirty := True;
  End;
End;

{ donnees EIR ou de publicite (suite de champs longueur, type, valeur) }
Procedure ParseAd(D : LongInt; P : PBytes; N : LongInt);
Var K, L, T, J, U : LongInt;
Begin
  { longueur utile : jusqu'au premier champ vide }
  K := 0;
  While (K < N) And (P^[K] <> 0) Do K := K + P^[K] + 1;
  If K > N Then K := N;
  N := K;
  If N > 0 Then
  Begin
    J := N;
    If J > 64 Then J := 64;
    Move(P^[0], Bt[D].Raw, J);
    Bt[D].RawLen := J;
  End;
  K := 0;
  While K < N Do
  Begin
    L := P^[K];
    If (L = 0) Or (K + L >= N + 1) Then Break;
    T := P^[K + 1];
    Case T Of
      $01 : Bt[D].Flags := P^[K + 2];
      $08 : SetName(D, Utf8(@P^[K + 2], L - 1), 1);
      $09 : SetName(D, Utf8(@P^[K + 2], L - 1), 2);
      $0A : Bt[D].TxPow := SByte(P^[K + 2]);
      $19 : If L >= 3 Then Bt[D].Appear := P^[K + 2] Or (P^[K + 3] Shl 8);
      $FF : If L >= 3 Then Bt[D].Company := P^[K + 2] Or (P^[K + 3] Shl 8);
      $02, $03 :
        Begin
          Bt[D].Uuids := '';
          J := 0;
          While (J + 1 < L - 1) And (Length(Bt[D].Uuids) < 70) Do
          Begin
            U := P^[K + 2 + J] Or (P^[K + 3 + J] Shl 8);
            If Bt[D].Uuids <> '' Then Bt[D].Uuids := Bt[D].Uuids + ' ';
            Bt[D].Uuids := Bt[D].Uuids + Hex4(U);
            J := J + 2;
          End;
        End;
      $06, $07 :
        If Bt[D].Uuids = '' Then Bt[D].Uuids := '(UUID de 128 bits)';
    End;
    K := K + L + 1;
  End;
End;

{ ==================================================================== }
{ HCI : commandes                                                       }
{ ==================================================================== }

Procedure CqAdd(Op : LongInt; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  If CqN >= NCq Then Exit;
  K := (CqHead + CqN) Mod NCq;
  CqOp[K] := Op; CqLen[K] := N;
  If N > 0 Then Move(P^[0], CqDat[K, 0], N);
  Inc(CqN);
End;

Procedure Cq0(Op : LongInt);
Begin
  CqAdd(Op, Nil, 0);
End;

Procedure Cq1(Op, B : LongInt);
Var A : Array[0..3] Of Byte;
Begin
  A[0] := B;
  CqAdd(Op, @A, 1);
End;

Procedure Cq2(Op, B1, B2 : LongInt);
Var A : Array[0..3] Of Byte;
Begin
  A[0] := B1; A[1] := B2;
  CqAdd(Op, @A, 2);
End;

Function Queued(Op : LongInt) : Boolean;
Var K : LongInt;
Begin
  Queued := PendOp = Op;
  For K := 0 To CqN - 1 Do
    If CqOp[(CqHead + K) Mod NCq] = Op Then Queued := True;
End;

{ envoie la commande en tete de file (une a la fois) }
Procedure CqSend;
Var K, N, R : LongInt;
Begin
  If (PendOp <> 0) Or (CqN = 0) Or (AdHdl = 0) Or DemoOn Then Exit;
  K := CqHead;
  N := CqLen[K];
  CmdBuf[0] := CqOp[K] And 255; CmdBuf[1] := (CqOp[K] Shr 8) And 255; CmdBuf[2] := N;
  If N > 0 Then Move(CqDat[K, 0], CmdBuf[3], N);
  CqHead := (CqHead + 1) Mod NCq;
  Dec(CqN);
  R := DCall(FnCtl, AdHdl, $20, 0, 0, 0, N + 3, LongInt(@CmdBuf));
  If R < 0 Then
  Begin
    Inc(CtlFails);
    LogAdd('-> ' + OpName(CqOp[K]) + ' : transfert refus'#130' (USB ' + IStr(R) + ')');
    If CtlFails >= 4 Then
    Begin
      AdState := 3;
      AdErr := 'L''adaptateur ne re'#135'oit plus les commandes (USB ' + IStr(R) + ').';
      Scanning := False;
    End;
    Dirty := True;
    Exit;
  End;
  CtlFails := 0;
  PendOp := CqOp[K];
  PendT0 := MsNow;
  If CqOp[K] <> $200C Then LogAdd('-> ' + OpName(CqOp[K]));
End;

{ ==================================================================== }
{ Recherche                                                             }
{ ==================================================================== }

Procedure QueueLeEnable(On : Boolean);
Begin
  If On Then
  Begin
    Cq2($200C, 1, 1);
    LeQueued := True;
  End
  Else Cq2($200C, 0, 0);
End;

Procedure QueueLeStart;
Var A : Array[0..7] Of Byte;
Begin
  A[0] := 1;                       { balayage actif (reponses de balayage : noms) }
  A[1] := $30; A[2] := 0;          { intervalle : 48 x 0,625 = 30 ms }
  A[3] := $30; A[4] := 0;          { fenetre : 30 ms }
  A[5] := 0;                       { adresse propre publique }
  A[6] := 0;                       { pas de liste blanche }
  CqAdd($200B, @A, 7);
  QueueLeEnable(True);
  LeT0 := MsNow;
End;

Procedure QueueInquiry;
Var A : Array[0..7] Of Byte;
Begin
  A[0] := $33; A[1] := $8B; A[2] := $9E;   { LAP general (GIAC) 9E8B33h }
  A[3] := 8;                               { 8 x 1,28 s = 10,24 s }
  A[4] := 0;                               { reponses : sans limite }
  CqAdd($0401, @A, 5);
  InqQueued := True;
End;

Procedure QueueName(D : LongInt);
Var A : Array[0..15] Of Byte; K : LongInt;
Begin
  For K := 0 To 5 Do A[K] := Bt[D].Addr[K];
  A[6] := Bt[D].Psrm;
  A[7] := 0;
  A[8] := Bt[D].Clk And 255;
  A[9] := ((Bt[D].Clk Shr 8) And $7F) Or $80;
  CqAdd($0419, @A, 10);
  Inc(Bt[D].NameTry);
  NameBusy := D;
  NameT0 := MsNow;
End;

Procedure StartScan;
Begin
  If DemoOn Then
  Begin
    Scanning := True;
    ScanT0 := MsNow;
    Dirty := True;
    Exit;
  End;
  If AdState = 1 Then
  Begin
    StartWanted := True;
    Exit;
  End;
  If AdState <> 2 Then Exit;
  Scanning := True;
  ScanT0 := MsNow;
  InqCount := 0;
  InqFailT := 0;
  LeFails := 0;
  If WantLE And LeOk Then QueueLeStart;
  If WantBR Then QueueInquiry;
  LogAdd('Recherche commenc'#130'e');
  Dirty := True;
End;

Procedure StopScan;
Begin
  If Not Scanning Then Exit;
  Scanning := False;
  StartWanted := False;
  If DemoOn Then
  Begin
    Dirty := True;
    Exit;
  End;
  If InqActive Or InqQueued Then Cq0($0402);
  If LeScanOn Or LeQueued Then QueueLeEnable(False);
  If NameBusy >= 0 Then
  Begin
    CqAdd($041A, @Bt[NameBusy].Addr, 6);
    NameBusy := -1;
  End;
  LogAdd('Recherche arr'#136't'#130'e');
  Dirty := True;
End;

{ fait avancer la recherche (appelee toutes les 25 ms) }
Procedure ScanStep;
Var T, D, Best : LongInt;
Begin
  If Not Scanning Or (AdState <> 2) Then Exit;
  T := MsNow;
  { LE : arreter et relancer toutes les 2 s (doublons filtres par la puce) }
  If WantLE And LeOk And (LeFails < 3) Then
  Begin
    If Not LeScanOn And Not LeQueued Then QueueLeStart
    Else If LeScanOn And (T - LeT0 >= 2000) And Not Queued($200C) Then
    Begin
      QueueLeEnable(False);
      QueueLeEnable(True);
      LeT0 := T;
    End;
  End;
  { nom en attente trop longtemps : abandonner }
  If (NameBusy >= 0) And (T - NameT0 > 12000) Then
  Begin
    LogAdd('Nom de ' + AddrStr(@Bt[NameBusy].Addr) + ' : pas de r'#130'ponse');
    CqAdd($041A, @Bt[NameBusy].Addr, 6);
    NameBusy := -1;
  End;
  If Not WantBR Then Exit;
  If InqActive Or InqQueued Or (NameBusy >= 0) Or (CqN > 2) Then Exit;
  If (InqFailT <> 0) And (T - InqFailT < 3000) Then Exit;
  { noms des peripheriques classiques (le plus fort d'abord) }
  If WantNames Then
  Begin
    Best := -1;
    For D := 0 To NBt - 1 Do
      If Bt[D].IsBR And (Bt[D].NameSrc < 2) And (Bt[D].NameTry < 2) And (T - Bt[D].Last < 30000) Then
        If (Best < 0) Or (Bt[D].Rssi > Bt[Best].Rssi) Then Best := D;
    If Best >= 0 Then
    Begin
      QueueName(Best);
      Exit;
    End;
  End;
  If Continuous Or (InqCount = 0) Then QueueInquiry
  Else If T - ScanT0 > 10000 Then
  Begin
    StopScan;
    LogAdd('Recherche termin'#130'e (une interrogation)');
  End;
End;

{ ==================================================================== }
{ HCI : evenements                                                      }
{ ==================================================================== }

Procedure CmdDone(Op, St : LongInt; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  If Op = PendOp Then PendOp := 0;
  If Op = 0 Then Exit;
  If (St <> 0) Or (Op <> $200C) Then LogAdd('<- ' + OpName(Op) + ' : ' + HciStatus(St));
  Case Op Of
    $0C03 :
      Begin
        HciOk := St = 0;
        If St <> 0 Then
        Begin
          AdState := 3;
          AdErr := 'HCI_Reset a '#130'chou'#130' : ' + HciStatus(St) + '.';
        End;
      End;
    $1001 :
      If (St = 0) And (N >= 9) Then
      Begin
        AdHciVer := P^[1]; AdHciRev := P^[2] Or (P^[3] Shl 8); AdLmpVer := P^[4];
        AdManu := P^[5] Or (P^[6] Shl 8); AdLmpSub := P^[7] Or (P^[8] Shl 8);
      End;
    $1009 :
      If (St = 0) And (N >= 7) Then
        For K := 0 To 5 Do AdAddr[K] := P^[1 + K];
    $0C14 :
      If (St = 0) And (N >= 2) Then AdName := Utf8(@P^[1], N - 1);
    $1003 :
      If (St = 0) And (N >= 9) Then
      Begin
        For K := 0 To 7 Do AdFeat[K] := P^[1 + K];
        LeOk := (AdFeat[4] And $40) <> 0;
        RssiOk := (AdFeat[3] And $40) <> 0;
        EirOk := (AdFeat[6] And 1) <> 0;
        If EirOk Then InqMode := 2 Else If RssiOk Then InqMode := 1 Else InqMode := 0;
        Cq1($0C45, InqMode);
      End;
    $0C45 :
      If (St <> 0) And (InqMode = 2) Then
      Begin
        InqMode := 1;
        Cq1($0C45, 1);
      End;
    $0402 : Begin InqActive := False; InqQueued := False; End;
    $200B : If St <> 0 Then Begin Inc(LeFails); LeQueued := False; End;
    $200C :
      Begin
        If St = 0 Then LeScanOn := CmdBuf[3] <> 0
        Else If (CmdBuf[3] <> 0) Then Inc(LeFails);
        If CmdBuf[3] <> 0 Then LeQueued := False;
      End;
  End;
  Dirty := True;
End;

Procedure CmdStat(Op, St : LongInt);
Begin
  If Op = PendOp Then PendOp := 0;
  If Op = 0 Then Exit;
  Case Op Of
    $0401 :
      Begin
        InqQueued := False;
        If St = 0 Then
        Begin
          InqActive := True;
          InqT0 := MsNow;
        End
        Else
        Begin
          InqActive := False;
          InqFailT := MsNow;
          LogAdd('<- Inquiry : ' + HciStatus(St));
        End;
      End;
    $0419 :
      If St <> 0 Then
      Begin
        LogAdd('<- Remote_Name_Request : ' + HciStatus(St));
        NameBusy := -1;
      End;
  Else
    If St <> 0 Then LogAdd('<- ' + OpName(Op) + ' : ' + HciStatus(St));
  End;
  Dirty := True;
End;

{ resultat d'interrogation classique }
Procedure InqResult(PA : PBytes; Psrm, Cod, Clk, Rssi : LongInt);
Var D : LongInt;
Begin
  D := GetBt(PA);
  If D < 0 Then Exit;
  Bt[D].IsBR := True;
  Bt[D].Psrm := Psrm;
  Bt[D].Cod := Cod;
  Bt[D].Clk := Clk;
  GotRssi(D, Rssi);
End;

Procedure HandleEvent;
Var Code, N, K, I, P, L, D, R : LongInt;
Begin
  Code := Ev[0];
  N := Ev[1];
  Inc(EvCount);
  Case Code Of
    $0E : If N >= 3 Then
          Begin
            Credits := Ev[2];
            If N >= 4 Then CmdDone(Ev[3] Or (Ev[4] Shl 8), Ev[5], @Ev[5], N - 3)
            Else CmdDone(Ev[3] Or (Ev[4] Shl 8), 0, @Ev[5], 0);
          End;
    $0F : If N >= 4 Then
          Begin
            Credits := Ev[3];
            CmdStat(Ev[4] Or (Ev[5] Shl 8), Ev[2]);
          End;
    $01 :
      Begin
        InqActive := False;
        InqQueued := False;
        Inc(InqCount);
        LogAdd('<- Inquiry_Complete : ' + HciStatus(Ev[2]) + ', ' + IStr(NBt) + ' p'#130'riph'#130'rique(s)');
      End;
    $02 :
      Begin
        K := Ev[2];
        For I := 0 To K - 1 Do
          If 3 + 14 * K <= N + 2 Then
            InqResult(@Ev[3 + 6 * I], Ev[3 + 6 * K + I], Ev[3 + 9 * K + 3 * I] Or (Ev[4 + 9 * K + 3 * I] Shl 8) Or
                      (Ev[5 + 9 * K + 3 * I] Shl 16), Ev[3 + 12 * K + 2 * I] Or (Ev[4 + 12 * K + 2 * I] Shl 8), -128);
      End;
    $22 :
      Begin
        K := Ev[2];
        For I := 0 To K - 1 Do
          If 3 + 14 * K <= N + 2 Then
            InqResult(@Ev[3 + 6 * I], Ev[3 + 6 * K + I], Ev[3 + 8 * K + 3 * I] Or (Ev[4 + 8 * K + 3 * I] Shl 8) Or
                      (Ev[5 + 8 * K + 3 * I] Shl 16), Ev[3 + 11 * K + 2 * I] Or (Ev[4 + 11 * K + 2 * I] Shl 8),
                      SByte(Ev[3 + 13 * K + I]));
      End;
    $2F :
      If N >= 15 Then
      Begin
        InqResult(@Ev[3], Ev[9], Ev[11] Or (Ev[12] Shl 8) Or (Ev[13] Shl 16), Ev[14] Or (Ev[15] Shl 8), SByte(Ev[16]));
        D := FindBt(@Ev[3]);
        If (D >= 0) And (N > 15) Then ParseAd(D, @Ev[17], N - 15);
      End;
    $07 :
      If N >= 7 Then
      Begin
        D := FindBt(@Ev[3]);
        If D >= 0 Then
        Begin
          If Ev[2] = 0 Then
          Begin
            SetName(D, Utf8(@Ev[9], N - 7), 2);
            LogAdd('<- Nom de ' + AddrStr(@Bt[D].Addr) + ' : ' + Bt[D].Name);
          End
          Else LogAdd('<- Nom de ' + AddrStr(@Bt[D].Addr) + ' : ' + HciStatus(Ev[2]));
          If NameBusy = D Then NameBusy := -1;
        End
        Else NameBusy := -1;
      End;
    $3E :
      If Ev[2] = 2 Then
      Begin
        K := Ev[3];
        P := 4;
        For I := 1 To K Do
        Begin
          If P + 10 > N + 2 Then Break;
          L := Ev[P + 8];
          If P + 10 + L > N + 2 Then Break;
          D := GetBt(@Ev[P + 2]);
          If D >= 0 Then
          Begin
            Bt[D].IsLE := True;
            Bt[D].AType := Ev[P + 1];
            Bt[D].AdvType := Ev[P];
            ParseAd(D, @Ev[P + 9], L);
            R := SByte(Ev[P + 9 + L]);
            If R = 127 Then R := -128;
            GotRssi(D, R);
          End;
          P := P + 10 + L;
        End;
      End;
    $10 : LogAdd('<- Erreur mat'#130'rielle ' + Hex2(Ev[2]) + 'h');
    $1A : LogAdd('<- D'#130'bordement de tampon');
  End;
End;

{ lit les evenements arrives et les decoupe d'apres leur en-tete }
Procedure ReadEvents;
Var N, K, Tries : LongInt;
Begin
  If (AdHdl = 0) Or (IntQ <= 0) Or DemoOn Then Exit;
  Tries := 0;
  Repeat
    N := DCall(FnIntRead, AdHdl, LongInt(@RxBuf), SizeOf(RxBuf), 0, 0, 0, 0);
    If N < 0 Then
    Begin
      If N = -6 Then
      Begin
        AdState := 3;
        AdErr := 'L''adaptateur a '#130't'#130' d'#130'branch'#130'.';
        AdHdl := 0; IntQ := 0;
        Scanning := False;
        LogAdd('Adaptateur d'#130'branch'#130);
        Dirty := True;
      End;
      Exit;
    End;
    For K := 0 To N - 1 Do
    Begin
      If EvLen < SizeOf(Ev) Then Ev[EvLen] := RxBuf[K];
      Inc(EvLen);
      If (EvLen >= 2) And (EvLen = Ev[1] + 2) Then
      Begin
        HandleEvent;
        EvLen := 0;
      End;
    End;
    Inc(Tries);
  Until (N < SizeOf(RxBuf)) Or (Tries >= 4);
End;

{ ==================================================================== }
{ Ouverture de l'adaptateur                                             }
{ ==================================================================== }

Procedure ResetBtState;
Begin
  HciOk := False; LeOk := False; EirOk := False; RssiOk := False;
  FillChar(AdAddr, 6, 0); AdName := '';
  AdHciVer := -1; AdHciRev := 0; AdLmpVer := -1; AdLmpSub := 0; AdManu := -1;
  FillChar(AdFeat, 8, 0);
  InqMode := 0;
  CqHead := 0; CqN := 0; PendOp := 0; Credits := 1; CtlFails := 0;
  EvLen := 0;
  InqActive := False; InqQueued := False; LeScanOn := False; LeQueued := False;
  NameBusy := -1;
End;

Procedure CloseAdapter;
Begin
  If (AdHdl <> 0) And (IntQ > 0) Then Dummy := DCall(FnIntClose, AdHdl, 0, 0, 0, 0, 0, 0);
  AdHdl := 0; IntQ := 0;
End;

Procedure OpenAdapter;
Var K, N : LongInt; Ev8 : Array[0..7] Of Byte;
Begin
  CloseAdapter;
  ResetBtState;
  AdState := 0; AdErr := '';
  AdIdx := FindAdapter;
  If AdIdx < 0 Then Exit;
  If Not IntOk Then
  Begin
    AdState := 3;
    AdErr := 'GAMEPAD.DLL trop ancienne (UsbIntOpen manque).';
    Exit;
  End;
  AdHdl := UHdl[AdIdx];
  IntQ := DCall(FnIntOpen, AdHdl, 0, 0, 0, 0, 0, 0);
  If IntQ <= 0 Then
  Begin
    AdState := 3;
    AdErr := 'Point d''interruption des '#130'v'#130'nements : erreur ' + IStr(IntQ) + '.';
    LogAdd('UsbIntOpen : erreur ' + IStr(IntQ));
    AdHdl := 0; IntQ := 0;
    Exit;
  End;
  { jeter ce qui restait }
  For K := 1 To 4 Do
    N := DCall(FnIntRead, AdHdl, LongInt(@RxBuf), SizeOf(RxBuf), 0, 0, 0, 0);
  LogAdd('Adaptateur ' + Hex4(UVid[AdIdx]) + ':' + Hex4(UPid[AdIdx]) + ' ouvert (' + HostOf(AdIdx) + ')');
  AdState := 1;
  Cq0($0C03);
  Cq0($1001);
  Cq0($1009);
  Cq0($0C14);
  Ev8[0] := $FF; Ev8[1] := $FF; Ev8[2] := $FB; Ev8[3] := $FF;
  Ev8[4] := $07; Ev8[5] := $F8; Ev8[6] := $BF; Ev8[7] := $3D;
  CqAdd($0C01, @Ev8, 8);
  Cq0($1003);
  PendT0 := MsNow;
  Dirty := True;
End;

{ ouvre la pile USB (GpOpen : prend les controleurs au BIOS) et cherche
  l'adaptateur }
Procedure OpenUsb;
Begin
  If DemoOn Then Exit;
  If DllState = 0 Then LoadDll;
  If DllState <> 2 Then Exit;
  If Not UsbOpened Then
  Begin
    OpenRc := DCall(FnOpen, 0, 0, 0, 0, 0, 0, 0);
    UsbOpened := True;
  End;
  If OpenRc >= 0 Then
  Begin
    If FnPoll <> 0 Then Dummy := DCall(FnPoll, 0, 0, 0, 0, 0, 0, 0);
    ReadUsb;
  End;
  OpenAdapter;
End;

{ toutes les 25 ms : evenements, file des commandes, delais, recherche }
Procedure HciTick;
Var T : LongInt;
Begin
  If DemoOn Or (AdHdl = 0) Then Exit;
  ReadEvents;
  If AdHdl = 0 Then Exit;
  T := MsNow;
  If (PendOp <> 0) And (T - PendT0 > 3000) Then
  Begin
    LogAdd('<- ' + OpName(PendOp) + ' : pas de r'#130'ponse (3 s)');
    If PendOp = $0C03 Then
    Begin
      AdState := 3;
      AdErr := 'L''adaptateur ne r'#130'pond pas aux commandes HCI.';
      CqN := 0;
    End;
    If PendOp = $0401 Then InqQueued := False;
    If PendOp = $200C Then LeQueued := False;
    PendOp := 0;
    Dirty := True;
  End;
  CqSend;
  If (AdState = 1) And (CqN = 0) And (PendOp = 0) Then
  Begin
    If HciOk Then
    Begin
      AdState := 2;
      If LeOk Then LogAdd('Adaptateur pr'#136't (HCI ' + VerName(AdHciVer) + ', BR/EDR et LE)')
      Else LogAdd('Adaptateur pr'#136't (HCI ' + VerName(AdHciVer) + ', BR/EDR seulement)');
      If StartWanted Then
      Begin
        StartWanted := False;
        StartScan;
      End;
    End
    Else If AdState <> 3 Then
    Begin
      AdState := 3;
      AdErr := 'L''adaptateur n''a pas r'#130'pondu '#133' HCI_Reset.';
    End;
    Dirty := True;
  End;
  ScanStep;
End;

{ ==================================================================== }
{ Mode demonstration (donnees simulees)                                 }
{ ==================================================================== }

Procedure DemoTick;
Var K, D, R : LongInt; A : Array[0..5] Of Byte;
Begin
  Inc(DemoT);
  If Not Scanning Then Exit;
  For K := 0 To NDemo - 1 Do
  Begin
    { le thermometre arrive apres 15 s ; le haut-parleur part de 40 a 70 s }
    If DemoT < DemoT0[K] Then Continue;
    If (K = 6) And ((DemoT Mod 100) >= 40) And ((DemoT Mod 100) < 70) Then Continue;
    { les peripheriques classiques ne repondent qu'aux interrogations }
    If (DemoLE[K] = 0) And (((DemoT + K) Mod 3) <> 0) Then Continue;
    A[0] := $10 + K; A[1] := $00; A[2] := $DE; A[3] := $C0; A[4] := $5E; A[5] := $02;
    D := GetBt(@A);
    If D < 0 Then Continue;
    Bt[D].Demo := True;
    Bt[D].IsBR := DemoBR[K] <> 0;
    Bt[D].IsLE := DemoLE[K] <> 0;
    If Bt[D].IsLE And Not Bt[D].IsBR Then Bt[D].AType := 1;
    Bt[D].Cod := DemoCod[K];
    Bt[D].Appear := DemoApp[K];
    If Bt[D].IsLE Then Bt[D].TxPow := -4 - 4 * (K Mod 3);
    If (K = 0) Or (K = 3) Then Bt[D].Company := $0059;
    If (DemoT - DemoT0[K] >= 2) Or Bt[D].IsLE Then SetName(D, DemoName[K], 2);
    { RSSI : niveau de base, lente oscillation, bruit ; la montre s'approche }
    R := DemoBase[K] + ((DemoT * (K + 2)) Mod 17) Div 2 - 4 + Rnd(7) - 3;
    If K = 3 Then R := R + ((DemoT Mod 60) * 30) Div 60 - 10;
    If R > -30 Then R := -30;
    If R < -99 Then R := -99;
    GotRssi(D, R);
  End;
End;

Procedure SetDemo(On : Boolean);
Begin
  If On = DemoOn Then Exit;
  If On And Scanning Then StopScan;
  DemoOn := On;
  NBt := 0; Sel := -1; ListTop := 0; NSamples := 0; DemoT := 0;
  Scanning := False;
  If MainFr <> 0 Then
  Begin
    If DemoOn Then Dummy := WinSetWindowText(MainFr, Z('Bluetooth - D'#130'monstration (donn'#130'es simul'#130'es)'))
    Else Dummy := WinSetWindowText(MainFr, Z('Bluetooth'));
  End;
  If DemoOn Then StartScan;
  Dirty := True;
End;

{ ==================================================================== }
{ Echantillons (une fois par seconde)                                   }
{ ==================================================================== }

Procedure Sample;
Var D, V : LongInt;
Begin
  HPos := (HPos + 1) Mod HistN;
  Inc(NSamples);
  For D := 0 To NBt - 1 Do
  Begin
    V := 0;
    If Bt[D].AccN > 0 Then V := (Bt[D].AccSum Div Bt[D].AccN) + 128;
    If V < 0 Then V := 0;
    If V > 255 Then V := 255;
    Hist[D, HPos] := V;
    Bt[D].AccSum := 0;
    Bt[D].AccN := 0;
  End;
End;

{ ordre d'affichage : signal le plus fort d'abord, ou par nom }
Procedure SortList;
Var I, J, A, B : LongInt; Sw : Boolean;
Begin
  NOrd := NBt;
  For I := 0 To NBt - 1 Do Order[I] := I;
  For I := 1 To NOrd - 1 Do
  Begin
    J := I;
    While J > 0 Do
    Begin
      A := Order[J - 1]; B := Order[J];
      If SortMode = 2 Then Sw := DevName(A) > DevName(B)
      Else If SortMode = 1 Then Sw := Bt[A].Rssi < Bt[B].Rssi
      Else Sw := A > B;
      If Not Sw Then Break;
      Order[J - 1] := B; Order[J] := A;
      Dec(J);
    End;
  End;
End;

Function RowOf(D : LongInt) : LongInt;
Var K : LongInt;
Begin
  RowOf := -1;
  For K := 0 To NOrd - 1 Do
    If Order[K] = D Then RowOf := K;
End;

{ ==================================================================== }
{ Dessin dans l'image en memoire                                        }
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

Procedure Frame(X1, Y1, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1, C); HLine(X1, X2, Y2, C);
  VLine(X1, Y1, Y2, C); VLine(X2, Y1, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, CL, CD : LongInt);
Begin
  HLine(X1, X2, Y1, CL); VLine(X1, Y1, Y2, CL);
  HLine(X1, X2, Y2, CD); VLine(X2, Y1, Y2, CD);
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

Procedure Line(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    Pix(X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then
    Begin
      E := E + Dy;
      X1 := X1 + Sx;
    End;
    If E2 <= Dx Then
    Begin
      E := E + Dx;
      Y1 := Y1 + Sy;
    End;
  End;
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

Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String; On, Dis : Boolean);
Var C : LongInt;
Begin
  Box(X1, Y1, X2, Y2, cGray);
  If Dis Then C := cDGray Else C := cBlack;
  If On Then
  Begin
    Edge(X1, Y1, X2, Y2, cBlack, cWhite);
    Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cDGray, cGray);
    TxtC((X1 + X2) Div 2 + 1, (Y1 + Y2) Div 2 - 7, S, C);
  End
  Else
  Begin
    Raised(X1, Y1, X2, Y2);
    If Dis Then TxtC((X1 + X2) Div 2 + 1, (Y1 + Y2) Div 2 - 7, S, cWhite);
    TxtC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 8, S, C);
  End;
End;

{ logo Bluetooth stylise (rune) dans un ovale bleu ; X, Y : coin haut gauche }
Procedure BtLogo(X, Y : LongInt; Lit : Boolean);
Var C, K : LongInt;
Begin
  If Lit Then C := cBlue Else C := cDBlue;
  Box(X + 3, Y, X + 12, Y + 21, C);
  Box(X + 1, Y + 2, X + 14, Y + 19, C);
  Box(X, Y + 4, X + 15, Y + 17, C);
  For K := 0 To 1 Do
  Begin
    VLine(X + 7 + K, Y + 3, Y + 18, cWhite);
    Line(X + 7 + K, Y + 3, X + 11 + K, Y + 7, cWhite);
    Line(X + 11 + K, Y + 7, X + 4 + K, Y + 14, cWhite);
    Line(X + 7 + K, Y + 18, X + 11 + K, Y + 14, cWhite);
    Line(X + 11 + K, Y + 14, X + 4 + K, Y + 7, cWhite);
  End;
End;

{ barres de signal }
Procedure SigBars(X, Y, R : LongInt);
Var K, N, C : LongInt;
Begin
  N := Bars(R);
  If N >= 4 Then C := cDGreen Else If N = 3 Then C := cBrown Else C := cRed;
  For K := 1 To 5 Do
  Begin
    If K <= N Then Box(X + (K - 1) * 6, Y + 13 - K * 2 - 2, X + (K - 1) * 6 + 3, Y + 13, C)
    Else Frame(X + (K - 1) * 6, Y + 13 - K * 2 - 2, X + (K - 1) * 6 + 3, Y + 13, cGray);
  End;
End;

Procedure ScrollBar(X, Y1, Y2, Top, Vis, Tot : LongInt);
Var H, P, L : LongInt;
Begin
  Box(X, Y1, X + 15, Y2, cGray);
  Button(X, Y1, X + 15, Y1 + 15, #30, False, False);
  Button(X, Y2 - 15, X + 15, Y2, #31, False, False);
  L := Y2 - Y1 - 32;
  If Tot > Vis Then
  Begin
    H := (L * Vis) Div Tot;
    If H < 10 Then H := 10;
    P := ((L - H) * Top) Div (Tot - Vis);
    Raised(X, Y1 + 16 + P, X + 15, Y1 + 16 + P + H);
  End;
End;

Function RssiY(R : LongInt) : LongInt;
Begin
  If R > RTop Then R := RTop;
  If R < RBot Then R := RBot;
  RssiY := PY1 + ((RTop - R) * (PY2 - PY1)) Div (RTop - RBot);
End;

{ liste des peripheriques }
Procedure DrawList;
Var K, D, Y, C, Fg : LongInt; S : String;
Begin
  If DemoOn Then S := 'P'#130'riph'#130'riques simul'#130's (' + IStr(NBt) + ')'
  Else S := 'P'#130'riph'#130'riques trouv'#130's (' + IStr(NBt) + ')';
  Group(LX1, LY1, LX2, LY2, S);
  Box(LX1 + 6, 44, LX2 - 22, LY2 - 6, cWhite);
  Sunken(LX1 + 5, 43, LX2 - 21, LY2 - 5);
  Box(LX1 + 7, 45, LX2 - 23, 61, cGray);
  HLine(LX1 + 7, LX2 - 23, 61, cDGray);
  Txt(24, 45, 'Nom', cBlack);
  Txt(180, 45, 'Adresse', cBlack);
  Txt(324, 45, 'Type', cBlack);
  Txt(372, 45, 'Genre', cBlack);
  Txt(528, 45, 'Signal', cBlack);
  If NBt = 0 Then
  Begin
    If DemoOn Then S := 'Recherche (d'#130'monstration)...'
    Else If (AdState = 2) And Scanning Then S := 'Recherche en cours...'
    Else If AdState = 2 Then S := 'Aucun p'#130'riph'#130'rique : Recherche -> Rechercher (F5).'
    Else If AdState = 1 Then S := 'Ouverture de l''adaptateur...'
    Else S := 'Aucun adaptateur Bluetooth : voir l''onglet Adaptateur.';
    TxtC((LX1 + LX2 - 16) Div 2, 120, S, cDGray);
  End;
  For K := 0 To LRows - 1 Do
  Begin
    If ListTop + K >= NOrd Then Break;
    D := Order[ListTop + K];
    Y := LRow0 + K * 16;
    Fg := cBlack;
    If D = Sel Then
    Begin
      Box(LX1 + 7, Y, LX2 - 23, Y + 15, cDBlue);
      Fg := cWhite;
    End
    Else If MsNow - Bt[D].Last > 30000 Then Fg := cDGray;
    C := DevCol[D Mod 10];
    Box(13, Y + 4, 19, Y + 10, C);
    Frame(12, Y + 3, 20, Y + 11, Fg);
    Txt(24, Y, Cut(DevName(D), 19), Fg);
    Txt(180, Y, AddrStr(@Bt[D].Addr), Fg);
    Txt(324, Y, TypeOf(D), Fg);
    Txt(372, Y, Cut(KindOf(D), 19), Fg);
    If Bt[D].Rssi <= -127 Then Txt(528, Y, '   ?', Fg)
    Else Txt(528, Y, LPad(IStr(Bt[D].Rssi), 4), Fg);
    If D = Sel Then Box(563, Y + 1, 596, Y + 14, cWhite);
    SigBars(565, Y + 1, Bt[D].Rssi);
  End;
  ScrollBar(LX2 - 21, 43, LY2 - 5, ListTop, LRows, NOrd);
End;

{ graphique de la force du signal }
Procedure DrawGraph;
Var K, D, R, A, X, Y, PX, PY, Gap, C, Pass : LongInt; S : String;
Begin
  If Span = 60 Then S := 'Force du signal (dBm), 60 s' Else S := 'Force du signal (dBm), 5 min';
  Group(GX1, GY1, GX2, GY2, S);
  Box(PX1, PY1, PX2, PY2, cWhite);
  Sunken(PX1 - 1, PY1 - 1, PX2 + 1, PY2 + 1);
  { quadrillage et echelle }
  R := RTop;
  While R >= RBot Do
  Begin
    Y := RssiY(R);
    If (R <> RTop) And (R <> RBot) Then
    Begin
      X := PX1;
      While X <= PX2 Do
      Begin
        Pix(X, Y, cGray);
        X := X + 3;
      End;
    End;
    Txt(8, Y - 8, LPad(IStr(R), 4), cBlack);
    R := R - 10;
  End;
  For K := 1 To 5 Do
  Begin
    X := PX1 + ((PX2 - PX1) * K) Div 6;
    Y := PY1;
    While Y <= PY2 Do
    Begin
      Pix(X, Y, cGray);
      Y := Y + 3;
    End;
  End;
  If Span = 60 Then Txt(PX1, PY2 + 3, '-60 s', cBlack) Else Txt(PX1, PY2 + 3, '-5 min', cBlack);
  Txt(PX2 - 8 * 10 + 1, PY2 + 3, 'maintenant', cBlack);
  If (NSamples = 0) Or (NBt = 0) Then
  Begin
    TxtC((PX1 + PX2) Div 2, (PY1 + PY2) Div 2 - 8, 'Pas encore de mesure', cDGray);
    Exit;
  End;
  { courbes : les autres d'abord, celle du peripherique choisi par-dessus }
  For Pass := 0 To 1 Do
    For D := 0 To NBt - 1 Do
    Begin
      If (Pass = 0) = (D = Sel) Then Continue;
      C := DevCol[D Mod 10];
      PX := -1; PY := 0; Gap := 0;
      For A := Span - 1 DownTo 0 Do
      Begin
        If A >= NSamples Then Continue;
        R := Hist[D, (HPos - A + HistN) Mod HistN];
        X := PX2 - (A * (PX2 - PX1)) Div (Span - 1);
        If R = 0 Then
        Begin
          Inc(Gap);
          If Gap > 12 Then PX := -1;
          Continue;
        End;
        Y := RssiY(R - 128);
        If PX >= 0 Then
        Begin
          Line(PX, PY, X, Y, C);
          If D = Sel Then
          Begin
            Line(PX, PY + 1, X, Y + 1, C);
            Line(PX, PY - 1, X, Y - 1, C);
          End;
        End
        Else
        Begin
          Pix(X, Y, C); Pix(X + 1, Y, C); Pix(X, Y + 1, C); Pix(X + 1, Y + 1, C);
        End;
        PX := X; PY := Y; Gap := 0;
      End;
    End;
  If (Sel >= 0) And (Sel < NBt) Then
  Begin
    Box(PX1 + 2, PY1 + 2, PX1 + 6 + Length(Cut(DevName(Sel), 30)) * 8 + 12, PY1 + 18, cWhite);
    Box(PX1 + 4, PY1 + 6, PX1 + 12, PY1 + 14, DevCol[Sel Mod 10]);
    Txt(PX1 + 16, PY1 + 2, Cut(DevName(Sel), 30), cBlack);
  End;
End;

{ panneau de l'adaptateur }
Var AdY : LongInt;

Procedure L(T : String; C : LongInt);
Begin
  If AdY <= AY2 - 20 Then Txt(AX1 + 8, AdY, Cut(T, 22), C);
  AdY := AdY + 16;
End;

Procedure DrawAdapter;
Var Y, K : LongInt; S : String;
Begin
  Group(AX1, AY1, AX2, AY2, 'Adaptateur');
  AdY := AY1 + 16;
  If DemoOn Then
  Begin
    L('D'#144'MONSTRATION', cRed);
    L('Donn'#130'es simul'#130'es :', cRed);
    L('aucun adaptateur', cBlack);
    L('n''est utilis'#130'.', cBlack);
    L('', cBlack);
    L('Recherche ->', cDBlue);
    L('Mode d'#130'monstration', cDBlue);
    L('pour en sortir.', cDBlue);
    Exit;
  End;
  If DllState = 0 Then
  Begin
    L('GAMEPAD.DLL absente :', cRed);
    L('pas de pile USB.', cBlack);
    Exit;
  End;
  If DllState = 1 Then
  Begin
    L('GAMEPAD.DLL', cRed);
    L('incompl'#138'te (' + DllMissing + ')', cBlack);
    Exit;
  End;
  If Not UsbOpened Then
  Begin
    L('Ouverture de la', cBlack);
    L('pile USB...', cBlack);
    Exit;
  End;
  If OpenRc < 0 Then
  Begin
    L('Pile USB : erreur ' + IStr(OpenRc), cRed);
    Exit;
  End;
  If AdIdx < 0 Then
  Begin
    L('Aucun adaptateur', cRed);
    L('Bluetooth trouv'#130'.', cRed);
    L('Contr'#147'leurs USB : ' + IStr(NHost), cBlack);
    L('P'#130'riph. USB : ' + IStr(NUsb), cBlack);
    K := 0;
    For Y := 0 To NPciW - 1 Do
      If PwCls[Y] = $0D11 Then Inc(K);
    AdY := AY1 + 16 + 4 * 16;
    If K > 0 Then L('PCI Bluetooth : ' + IStr(K), cBrown)
    Else L('PCI Bluetooth : aucun', cBlack);
    L('Voir l''onglet', cDBlue);
    L('Adaptateur.', cDBlue);
    Exit;
  End;
  S := UsbVenName(UVid[AdIdx]);
  If S = '' Then S := 'USB';
  L(S + ' ' + Hex4(UVid[AdIdx]) + ':' + Hex4(UPid[AdIdx]), cBlack);
  Case AdState Of
    1 : L('Ouverture HCI...', cBrown);
    2 : If Scanning Then L('Recherche en cours', cDGreen) Else L('Pr'#136't', cDGreen);
    3 : L('Erreur', cRed);
  Else
    L('', cBlack);
  End;
  If AdState = 3 Then
  Begin
    L(Copy(AdErr, 1, 22), cRed);
    L(Copy(AdErr, 23, 22), cRed);
    L(Copy(AdErr, 45, 22), cRed);
  End;
  If AdName <> '' Then L(AdName, cDBlue);
  If AdHciVer >= 0 Then
  Begin
    L(AddrStr(@AdAddr), cBlack);
    L('HCI ' + VerName(AdHciVer) + ', LMP ' + VerName(AdLmpVer), cBlack);
    L(CompanyName(AdManu), cBlack);
  End;
  If AdState = 2 Then
  Begin
    S := 'BR/EDR';
    If LeOk Then S := S + ' + LE';
    L(S, cBlack);
  End;
  L(HostTypeName(HostTyp[UHost[AdIdx] Mod 8]) + ', ' + SpeedName(USpeed[AdIdx]), cDGray);
End;

{ vues de texte : Details et Adaptateur }
{ une ligne de texte ; coupee a 74 colonnes (largeur de la vue), la
  suite alignee apres le deux-points (ou en retrait) }
Procedure AddL(S : String);
Var K, Ind, C : LongInt; Pre : String;
Begin
  Ind := Pos(': ', S);
  If (Ind = 0) Or (Ind > 40) Then
  Begin
    Ind := 0;
    While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
    { paragraphe : la suite garde le retrait de la ligne }
  End
  Else Ind := Ind + 1;
  Pre := '';
  For K := 1 To Ind Do Pre := Pre + ' ';
  While (Length(S) > 74) And (NLines < MaxLines) Do
  Begin
    C := 74;
    While (C > Ind + 8) And (S[C] <> ' ') Do Dec(C);
    If C <= Ind + 8 Then C := 74;
    Lines[NLines] := Copy(S, 1, C);
    Inc(NLines);
    S := Pre + Copy(S, C + 1, 255);
  End;
  If NLines < MaxLines Then
  Begin
    Lines[NLines] := Copy(S, 1, 90);
    Inc(NLines);
  End;
End;

Procedure AddT(S : String);
Begin
  If NLines > 0 Then AddL('');
  AddL(#1 + S);
End;

Procedure AddKV(K, V : String);
Begin
  AddL('  ' + RPad(K, 24) + ': ' + V);
End;

Procedure AddDetails(D : LongInt);
Var S : String; K, N : LongInt;
Begin
  AddT(DevName(D));
  If Bt[D].Demo Then AddL('  (p'#130'riph'#130'rique SIMUL'#144' du mode d'#130'monstration)');
  AddKV('Adresse BD_ADDR', AddrStr(@Bt[D].Addr));
  S := TypeOf(D);
  If Bt[D].IsLE Then
  Begin
    If Bt[D].AType = 1 Then S := S + ' (adresse LE al'#130'atoire)'
    Else If Bt[D].AType = 0 Then S := S + ' (adresse LE publique)';
  End;
  AddKV('Type', S);
  AddKV('Genre', KindOf(D));
  If Bt[D].Cod <> 0 Then
  Begin
    AddKV('Classe de p'#130'riph'#130'rique', HexN(Bt[D].Cod, 6) + 'h : ' + MajorName(Bt[D].Cod) + ' / ' + CodName(Bt[D].Cod));
    AddKV('Services annonc'#130's', ServNames(Bt[D].Cod));
  End;
  If Bt[D].Appear >= 0 Then AddKV('Apparence LE', Hex4(Bt[D].Appear) + 'h : ' + AppearName(Bt[D].Appear));
  If Bt[D].Company >= 0 Then AddKV('Donn'#130'es du fabricant', CompanyName(Bt[D].Company));
  If Bt[D].Rssi > -127 Then AddKV('Signal (RSSI)', IStr(Bt[D].Rssi) + ' dBm, ' + Quality(Bt[D].Rssi))
  Else AddKV('Signal (RSSI)', 'non mesur'#130' (la puce ne le donne pas)');
  If Bt[D].RCnt > 0 Then
    AddKV('Min. / max. / moyenne', IStr(Bt[D].RMin) + ' / ' + IStr(Bt[D].RMax) + ' / ' +
          IStr(Bt[D].RSum Div Bt[D].RCnt) + ' dBm (' + IStr(Bt[D].RCnt) + ' mesures)');
  If Bt[D].TxPow > -127 Then
  Begin
    S := IStr(Bt[D].TxPow) + ' dBm';
    If Bt[D].Rssi > -127 Then S := S + ' (affaiblissement ' + IStr(Bt[D].TxPow - Bt[D].Rssi) + ' dB)';
    AddKV('Puissance d'''#130'mission', S);
  End;
  AddKV('Re'#135'u', IStr(Bt[D].Seen) + ' fois');
  AddKV('Vu depuis', Dur(MsNow - Bt[D].First));
  AddKV('Derni'#138're r'#130'ception', 'il y a ' + Dur(MsNow - Bt[D].Last));
  If Bt[D].IsBR Then
  Begin
    S := 'mode R' + IStr(Bt[D].Psrm) + ', d'#130'calage d''horloge ' + Hex4(Bt[D].Clk) + 'h';
    AddKV('Balayage des pages', S);
    Case Bt[D].NameSrc Of
      2 : S := 'complet';
      1 : S := 'abr'#130'g'#130' (EIR ou publicit'#130')';
    Else
      If Bt[D].NameTry > 0 Then S := 'demand'#130' ' + IStr(Bt[D].NameTry) + ' fois, sans r'#130'ponse'
      Else S := 'pas encore demand'#130;
    End;
    AddKV('Nom', S);
  End;
  If Bt[D].IsLE Then
  Begin
    Case Bt[D].AdvType Of
      0 : S := 'ADV_IND (connectable)';
      1 : S := 'ADV_DIRECT_IND';
      2 : S := 'ADV_SCAN_IND (non connectable)';
      3 : S := 'ADV_NONCONN_IND (balise)';
      4 : S := 'SCAN_RSP (r'#130'ponse de balayage)';
    Else
      S := IStr(Bt[D].AdvType);
    End;
    AddKV('Derni'#138're publicit'#130, S);
    If Bt[D].Flags >= 0 Then
    Begin
      S := Hex2(Bt[D].Flags) + 'h';
      If (Bt[D].Flags And 1) <> 0 Then S := S + ', d'#130'couvrable limit'#130;
      If (Bt[D].Flags And 2) <> 0 Then S := S + ', d'#130'couvrable';
      If (Bt[D].Flags And 4) <> 0 Then S := S + ', LE seulement';
      AddKV('Indicateurs', S);
    End;
  End;
  If Bt[D].Uuids <> '' Then AddKV('UUID de services', Bt[D].Uuids);
  If Bt[D].RawLen > 0 Then
  Begin
    AddL('  Donn'#130'es EIR / publicit'#130' (' + IStr(Bt[D].RawLen) + ' premiers octets) :');
    S := '    ';
    N := 0;
    For K := 0 To Bt[D].RawLen - 1 Do
    Begin
      S := S + Hex2(Bt[D].Raw[K]) + ' ';
      Inc(N);
      If N = 16 Then
      Begin
        AddL(S);
        S := '    ';
        N := 0;
      End;
    End;
    If N > 0 Then AddL(S);
  End;
End;

Procedure AddUsbInfo;
Var K, H : LongInt; S : String;
Begin
  AddT('Contr'#147'leurs USB (GAMEPAD.DLL) : ' + IStr(NHost));
  If NHost = 0 Then AddL('  aucun contr'#147'leur USB vu');
  For H := 0 To NHost - 1 Do
  Begin
    S := '  ' + IStr(H + 1) + '. ' + HostTypeName(HostTyp[H]) + ' ' + Hex4(HostVen[H]) + ':' + Hex4(HostDev[H]) +
         ', ' + IStr(HostPorts[H]) + ' ports';
    Case HostState[H] Of
      0 : S := S + ', en service';
      2 : S := S + ', laiss'#130' au BIOS';
    Else
      S := S + ', erreur ' + IStr(HostState[H]);
    End;
    AddL(S);
    If HostName[H] <> '' Then AddL('     ' + HostName[H]);
  End;
  AddT('P'#130'riph'#130'riques USB : ' + IStr(NUsb));
  If NUsb = 0 Then AddL('  aucun p'#130'riph'#130'rique USB sur les ports racine');
  For K := 0 To NUsb - 1 Do
  Begin
    S := '  ' + Hex4(UVid[K]) + ':' + Hex4(UPid[K]) + ' ' + HostOf(K) + ' - ' + UKName[K];
    If IsBtDev(K) Then S := S + ' [Bluetooth]';
    AddL(S);
    S := Trim0(UManu[K]);
    If UProd[K] <> '' Then
    Begin
      If S <> '' Then S := S + ' ';
      S := S + UProd[K];
    End;
    If S <> '' Then AddL('     ' + S + ' (interface ' + Hex2(UICls[K]) + '/' + Hex2(UISub[K]) + '/' + Hex2(UIProto[K]) + ')');
  End;
  AddT('Bus PCI : contr'#147'leurs sans fil');
  If NPciW = 0 Then AddL('  aucun (classe 0Dh, ou r'#130'seau 02h/80h)');
  For K := 0 To NPciW - 1 Do
  Begin
    S := '  ' + BdfStr(PwBdf[K]) + ' ' + Hex4(PwVid[K]) + ':' + Hex4(PwDid[K]) + ' ' + PciVenName(PwVid[K]) + ' - ' +
         PciClassName(PwCls[K]);
    AddL(S);
    If PwCls[K] = $0D11 Then
      AddL('     Bluetooth par PCIe (transport du fabricant) : non pilot'#130' ici')
    Else If PwCls[K] = $0280 Then
      AddL('     carte combin'#130'e possible : sa partie Bluetooth est un p'#130'riph'#130'rique USB interne');
  End;
End;

Procedure AddAdapterInfo;
Var K : LongInt; S : String;
Begin
  AddT('Adaptateur Bluetooth');
  If DemoOn Then
  Begin
    AddL('  MODE D'#144'MONSTRATION : les p'#130'riph'#130'riques sont SIMUL'#144'S, aucun adaptateur');
    AddL('  n''est utilis'#130'. Recherche -> Mode d'#130'monstration pour revenir au mat'#130'riel.');
  End;
  Case DllState Of
    0 : AddL('  GAMEPAD.DLL absente : pas de pile USB.');
    1 : AddL('  GAMEPAD.DLL incompl'#138'te : ' + DllMissing + ' manque.');
  End;
  If (DllState = 2) And Not IntOk Then
    AddL('  GAMEPAD.DLL ne sait pas lire un point d''interruption (UsbIntOpen) : mettez-la '#133' jour.');
  If (DllState = 2) And UsbOpened And (OpenRc < 0) Then AddL('  GpOpen a rendu ' + IStr(OpenRc) + '.');
  If AdIdx < 0 Then
  Begin
    AddL('  Aucun adaptateur Bluetooth trouv'#130' (USB, classe E0h/01h/01h).');
    AddL('  Branchez un adaptateur USB sur un port racine (les concentrateurs ne sont pas g'#130'r'#130's), puis Recherche -> Relire les adaptateurs.');
    AddL('  Les cartes PCI/PCIe ou M.2 combin'#130'es Wi-Fi + Bluetooth ont leur partie Bluetooth sur un port USB interne : elles sont vues ici comme un adaptateur USB.');
  End
  Else
  Begin
    AddKV('P'#130'riph'#130'rique USB', Hex4(UVid[AdIdx]) + ':' + Hex4(UPid[AdIdx]) + ' ' + UsbVenName(UVid[AdIdx]));
    S := Trim0(UManu[AdIdx] + ' ' + UProd[AdIdx]);
    If S <> '' Then AddKV('Nom USB', S);
    AddKV('Branchement', HostOf(AdIdx) + ', ' + SpeedName(USpeed[AdIdx]));
    Case AdState Of
      1 : S := 'ouverture (commandes HCI d''initialisation)';
      2 : If Scanning Then S := 'pr'#136't, recherche en cours' Else S := 'pr'#136't';
      3 : S := 'erreur : ' + AdErr;
    Else
      S := 'ferm'#130;
    End;
    AddKV('Etat', S);
    If AdName <> '' Then AddKV('Nom local', AdName);
    If AdHciVer >= 0 Then
    Begin
      AddKV('Adresse BD_ADDR', AddrStr(@AdAddr));
      AddKV('Version HCI', VerName(AdHciVer) + ' (r'#130'vision ' + Hex4(AdHciRev) + 'h)');
      AddKV('Version LMP', VerName(AdLmpVer) + ' (sous-version ' + Hex4(AdLmpSub) + 'h)');
      AddKV('Fabricant de la puce', CompanyName(AdManu));
      S := '';
      For K := 0 To 7 Do S := S + Hex2(AdFeat[K]) + ' ';
      AddKV('Fonctions LMP', S);
      S := 'BR/EDR';
      If RssiOk Then S := S + ', RSSI';
      If EirOk Then S := S + ', EIR';
      If LeOk Then S := S + ', basse consommation (LE)';
      AddKV('Pris en charge', S);
      AddKV('Mode d''interrogation', IStr(InqMode));
      If (AdManu = 2) Or (AdManu = 93) Or (AdManu = 70) Then
      Begin
        AddL('  Note : cette puce re'#135'oit d''ordinaire un micrologiciel du pilote du syst'#138'me');
        AddL('  (non fourni par OS2-Zero) ; sans lui, certaines commandes peuvent '#130'chouer.');
      End;
    End;
    AddKV('Ev'#130'nements re'#135'us', IStr(EvCount));
  End;
End;

Procedure AddLog;
Var K : LongInt;
Begin
  AddT('Journal HCI (' + IStr(LogN) + ' lignes)');
  If LogN = 0 Then AddL('  (vide)');
  For K := 0 To LogN - 1 Do AddL('  ' + LogL[(LogHead + K) Mod MaxLog]);
End;

Procedure BuildLines;
Begin
  NLines := 0;
  If View = 1 Then
  Begin
    If (Sel >= 0) And (Sel < NBt) Then AddDetails(Sel)
    Else
    Begin
      AddT('Aucun p'#130'riph'#130'rique choisi');
      AddL('  Choisissez un p'#130'riph'#130'rique dans la liste de l''onglet P'#130'riph'#130'riques');
      AddL('  (clic, ou fl'#138'ches haut et bas) ; un double-clic ouvre ses d'#130'tails.');
    End;
  End
  Else
  Begin
    AddAdapterInfo;
    AddUsbInfo;
    AddLog;
  End;
  If TopLine > NLines - TxtRows Then TopLine := NLines - TxtRows;
  If TopLine < 0 Then TopLine := 0;
End;

Procedure DrawText;
Var K, L, Y : LongInt; S : String;
Begin
  Box(4, 30, 609, 396, cWhite);
  Sunken(3, 29, 610, 397);
  For K := 0 To TxtRows - 1 Do
  Begin
    L := TopLine + K;
    If L >= NLines Then Break;
    Y := TxtY0 + K * 16;
    S := Lines[L];
    If (Length(S) > 0) And (S[1] = #1) Then
    Begin
      S := Copy(S, 2, 90);
      Txt(10, Y, S, cDBlue);
      HLine(10, 10 + Length(S) * 8, Y + 15, cDBlue);
    End
    Else Txt(10, Y, Copy(S, 1, 74), cBlack);
  End;
  ScrollBar(611, 29, 397, TopLine, TxtRows, NLines);
End;

Procedure RenderAll;
Var K, X, W : LongInt; S : String; Dis : Boolean;
Begin
  SortList;
  If (Sel >= NBt) Then Sel := -1;
  Box(0, 0, BW - 1, BH - 1, cGray);
  { onglets }
  X := 4;
  For K := 0 To 2 Do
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
  { boutons Rechercher / Arreter et logo }
  Dis := Not DemoOn And (AdState <> 2) And (AdState <> 1);
  Button(354, 2, 458, 23, 'Rechercher', Scanning, Dis Or Scanning);
  Button(462, 2, 546, 23, 'Arr'#136'ter', False, Not Scanning);
  If Scanning And ((AnimT Div 4) Mod 2 = 0) Then BtLogo(606, 2, True)
  Else BtLogo(606, 2, Scanning);
  If Scanning Then
  Begin
    K := (AnimT Div 2) Mod 4;
    For W := 0 To 2 Do
      If W <= K Then
      Begin
        VLine(594 - W * 5, 9 - W, 16 + W, cBlue);
      End;
  End;
  HLine(0, BW - 1, TopH, cWhite);
  If View = 0 Then
  Begin
    DrawList;
    DrawGraph;
    DrawAdapter;
  End
  Else
  Begin
    BuildLines;
    DrawText;
  End;
  { barre d'etat }
  Box(2, StatY, BW - 3, BH - 2, cGray);
  Sunken(2, StatY, BW - 3, BH - 2);
  If DemoOn Then
  Begin
    Box(3, StatY + 1, 8 + 8 * 34, BH - 3, cYellow);
    Txt(8, StatY + 2, 'D'#144'MONSTRATION : donn'#130'es simul'#130'es', cRed);
    S := IStr(NBt) + ' p'#130'riph'#130'rique(s)';
    Txt(300, StatY + 2, S, cBlack);
  End
  Else
  Begin
    If DllState <> 2 Then S := 'Pile USB absente (GAMEPAD.DLL)'
    Else If Not UsbOpened Then S := 'Ouverture de la pile USB...'
    Else If AdIdx < 0 Then S := 'Aucun adaptateur Bluetooth trouv'#130
    Else If AdState = 1 Then S := 'Ouverture de l''adaptateur...'
    Else If AdState = 3 Then S := 'Adaptateur en erreur'
    Else If Scanning Then
    Begin
      S := 'Recherche';
      If WantBR Then
      Begin
        If InqActive Then S := S + ' : interrogation'
        Else If NameBusy >= 0 Then S := S + ' : lecture d''un nom';
      End;
      If WantLE And LeOk Then S := S + ' + LE';
    End
    Else S := 'Pr'#136't';
    Txt(8, StatY + 2, Cut(S, 40), cBlack);
    S := IStr(NBt) + ' p'#130'riph'#130'rique(s)';
    Txt(340, StatY + 2, S, cBlack);
  End;
  If View > 0 Then
  Begin
    If NLines > 0 Then S := 'Ligne ' + IStr(TopLine + 1) + '/' + IStr(NLines) Else S := '';
    Txt(BW - 8 - 8 * 15, StatY + 2, S, cBlack);
  End
  Else If Continuous Then Txt(BW - 8 - 8 * 15, StatY + 2, 'Continue', cDBlue)
  Else Txt(BW - 8 - 8 * 15, StatY + 2, 'Une fois', cDBlue);
End;

{ ==================================================================== }
{ Recopie a l'ecran                                                     }
{ ==================================================================== }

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

Procedure Paint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  RenderAll;
  Dirty := False;
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  Move(Fb, Prev, SizeOf(Fb));
  PrevOk := True;
  Dummy := WinEndPaint(Hps);
End;

Procedure Update;
Begin
  If MainCl = 0 Then Exit;
  RenderAll;
  Dirty := False;
  LastDraw := MsNow;
  Present;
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
  For K := 0 To 2 Do MenuCheck(cmView0 + K, K = View);
  MenuCheck(cmCont, Continuous);
  MenuCheck(cmBR, WantBR);
  MenuCheck(cmLE, WantLE);
  MenuCheck(cmNames, WantNames);
  MenuCheck(cmDemo, DemoOn);
  MenuCheck(cmSortFound, SortMode = 0);
  MenuCheck(cmSortSig, SortMode = 1);
  MenuCheck(cmSortName, SortMode = 2);
  MenuCheck(cmSpan60, Span = 60);
  MenuCheck(cmSpan300, Span = 300);
End;

Procedure StartTimers;
Begin
  If (InDlg = 0) And Not TimersOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_HCI, HciMs);
    Dummy := WinStartTimer(Hab, MainCl, TM_SEC, 1000);
    TimersOn := True;
  End;
End;

Procedure StopTimers;
Begin
  If TimersOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_HCI);
    Dummy := WinStopTimer(Hab, MainCl, TM_SEC);
    TimersOn := False;
  End;
End;

Function Box2(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  StopTimers;
  Box2 := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
  StartTimers;
End;

Procedure MsgBox(S1, S2, S3 : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S1); BigAdd(S2); BigAdd(S3);
  Dummy := Box2('Bluetooth', MB_OK Or Ico);
End;

Procedure NoAdapterMsg;
Var K : LongInt;
Begin
  BigLen := 0;
  If DllState <> 2 Then
  Begin
    BigAdd('GAMEPAD.DLL (pile USB) est absente ou incompl'#138'te :'#10);
    BigAdd('la recherche Bluetooth est impossible.'#10#10);
  End
  Else
  Begin
    BigAdd('Aucun adaptateur Bluetooth trouv'#130'.'#10#10);
    BigAdd('Contr'#147'leurs USB vus : ' + IStr(NHost) + #10);
    For K := 0 To NHost - 1 Do
      If K < 6 Then BigAdd('  ' + HostTypeName(HostTyp[K]) + ' ' + Hex4(HostVen[K]) + ':' + Hex4(HostDev[K]) + #10);
    BigAdd('P'#130'riph'#130'riques USB : ' + IStr(NUsb) + #10#10);
    BigAdd('Branchez un adaptateur USB (classe E0h) sur un port'#10);
    BigAdd('racine, puis Recherche -> Relire les adaptateurs.'#10#10);
  End;
  BigAdd('Recherche -> Mode d'#130'monstration montre l''application'#10);
  BigAdd('avec des donn'#130'es simul'#130'es.');
  Dummy := Box2('Bluetooth', MB_OK Or MB_ICONEXCLAMATION);
End;

Procedure DoScan;
Begin
  If DemoOn Then
  Begin
    StartScan;
    Update;
    Exit;
  End;
  If (AdState = 0) Or (AdIdx < 0) Then
  Begin
    NoAdapterMsg;
    Update;
    Exit;
  End;
  If AdState = 3 Then
  Begin
    MsgBox('L''adaptateur est en erreur :'#10, AdErr + #10#10,
           'Recherche -> Relire les adaptateurs pour le rouvrir.', MB_ICONEXCLAMATION);
    Update;
    Exit;
  End;
  StartScan;
  Update;
End;

Procedure DoReopen;
Begin
  If DemoOn Then SetDemo(False);
  StopScan;
  If (DllState = 2) And UsbOpened And (OpenRc >= 0) Then
  Begin
    If FnPoll <> 0 Then Dummy := DCall(FnPoll, 0, 0, 0, 0, 0, 0, 0);
    ReadUsb;
  End;
  ScanPci;
  OpenAdapter;
  SyncMenu;
  Update;
End;

Procedure ClearList;
Begin
  NBt := 0; Sel := -1; ListTop := 0; NSamples := 0;
  Update;
End;

Procedure SetView(V : LongInt);
Begin
  If (V < 0) Or (V > 2) Then Exit;
  If V <> View Then TopLine := 0;
  View := V;
  SyncMenu;
  Update;
End;

Procedure MoveSel(N : LongInt);
Var R : LongInt;
Begin
  SortList;
  If NOrd = 0 Then Exit;
  R := RowOf(Sel);
  If R < 0 Then R := 0 Else R := R + N;
  If R < 0 Then R := 0;
  If R > NOrd - 1 Then R := NOrd - 1;
  Sel := Order[R];
  If R < ListTop Then ListTop := R;
  If R >= ListTop + LRows Then ListTop := R - LRows + 1;
  Update;
End;

Procedure Scroll(N : LongInt);
Begin
  If View = 0 Then
  Begin
    MoveSel(N);
    Exit;
  End;
  TopLine := TopLine + N;
  If TopLine > NLines - TxtRows Then TopLine := NLines - TxtRows;
  If TopLine < 0 Then TopLine := 0;
  Update;
End;

Procedure ListScroll(N : LongInt);
Begin
  ListTop := ListTop + N;
  If ListTop > NOrd - LRows Then ListTop := NOrd - LRows;
  If ListTop < 0 Then ListTop := 0;
  Update;
End;

{ liste et details dans un fichier texte ; rend le code d'erreur }
Function SaveList(Name : String) : LongInt;
Var F : Text; K, D, E : LongInt; S : String;
Begin
  Assign(F, Name);
  Rewrite(F);
  E := IOResult;
  If E <> 0 Then
  Begin
    SaveList := E;
    Exit;
  End;
  WriteLn(F, 'Bluetooth - p'#130'riph'#130'riques trouv'#130's - OS2-Zero');
  WriteLn(F, '==========================================');
  If DemoOn Then WriteLn(F, 'MODE DEMONSTRATION : donn'#130'es simul'#130'es, aucun adaptateur utilis'#130'.');
  WriteLn(F);
  SortList;
  WriteLn(F, RPad('Nom', 30) + RPad('Adresse', 19) + RPad('Type', 7) + RPad('Genre', 26) + 'RSSI');
  For K := 0 To NOrd - 1 Do
  Begin
    D := Order[K];
    WriteLn(F, RPad(Copy(DevName(D), 1, 29), 30) + RPad(AddrStr(@Bt[D].Addr), 19) + RPad(TypeOf(D), 7) +
               RPad(Copy(KindOf(D), 1, 25), 26) + RssiStr(D));
  End;
  For K := 0 To NOrd - 1 Do
  Begin
    NLines := 0;
    AddDetails(Order[K]);
    WriteLn(F);
    For D := 0 To NLines - 1 Do
    Begin
      S := Lines[D];
      If (Length(S) > 0) And (S[1] = #1) Then
      Begin
        S := Copy(S, 2, 90);
        WriteLn(F, S);
        E := Length(S);
        S := '';
        While Length(S) < E Do S := S + '-';
      End;
      WriteLn(F, S);
    End;
  End;
  NLines := 0;
  AddAdapterInfo;
  AddUsbInfo;
  WriteLn(F);
  For D := 0 To NLines - 1 Do
  Begin
    S := Lines[D];
    If (Length(S) > 0) And (S[1] = #1) Then S := Copy(S, 2, 90);
    WriteLn(F, S);
  End;
  Close(F);
  SaveList := IOResult;
  NLines := 0;
End;

Procedure DoSave;
Var E : LongInt;
Begin
  BigLen := 0;
  BigAdd('Enregistrer la liste dans C:\BLUETOOT.TXT ?'#10#10);
  BigAdd('Elle contient les p'#130'riph'#130'riques trouv'#130's, leurs d'#130'tails,'#10);
  BigAdd('l''adaptateur et les contr'#147'leurs USB.');
  If Box2('Enregistrer la liste', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  E := SaveList('C:\BLUETOOT.TXT');
  If E = 0 Then MsgBox('Liste enregistr'#130'e dans C:\BLUETOOT.TXT.', '', '', MB_ICONINFO)
  Else MsgBox('SYS' + IStr(E) + ': Impossible d'''#130'crire C:\BLUETOOT.TXT.', '', '', MB_ICONEXCLAMATION);
  Update;
End;

Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('Bluetooth trouve les p'#130'riph'#130'riques Bluetooth '#133' port'#130'e.'#10#10);
  BigAdd('Rechercher (F5) / Arr'#136'ter (Echap) : interrogation'#10);
  BigAdd('classique (BR/EDR, noms lus ensuite) et balayage LE.'#10);
  BigAdd('Recherche continue : la recherche recommence sans fin.'#10#10);
  BigAdd('Onglets (Tab) : P'#130'riph'#130'riques (liste, graphique de la'#10);
  BigAdd('force du signal, adaptateur), D'#130'tails (double-clic'#10);
  BigAdd('ou Entr'#130'e), Adaptateur (USB, PCI, journal HCI).'#10#10);
  BigAdd('Signal (RSSI) : -40 dBm tout pr'#138's, -90 dBm limite.'#10);
  BigAdd('Le carr'#130' de couleur d''une ligne est celui de sa courbe.'#10#10);
  BigAdd('Mat'#130'riel : adaptateur USB, ou carte PCIe combin'#130'e'#10);
  BigAdd('Wi-Fi + Bluetooth (partie Bluetooth sur USB interne).'#10);
  BigAdd('Sans adaptateur : Recherche -> Mode d'#130'monstration.');
  Dummy := Box2('Utilisation', MB_OK Or MB_ICONINFO);
End;

Procedure ShowClasses;
Begin
  BigLen := 0;
  BigAdd('Classes de p'#130'riph'#130'riques (Bluetooth classique) :'#10#10);
  BigAdd('1 Ordinateur (bureau, portable, tablette)'#10);
  BigAdd('2 T'#130'l'#130'phone (cellulaire, intelligent, modem)'#10);
  BigAdd('3 Point d''acc'#138's r'#130'seau'#10);
  BigAdd('4 Audio/vid'#130'o (casque, haut-parleur, autoradio)'#10);
  BigAdd('5 P'#130'riph'#130'rique (clavier, souris, manette)'#10);
  BigAdd('6 Imagerie (imprimante, num'#130'riseur, appareil photo)'#10);
  BigAdd('7 Objet port'#130' (montre, lunettes)'#10);
  BigAdd('8 Jouet   9 Sant'#130' (thermom'#138'tre, tensiom'#138'tre)'#10#10);
  BigAdd('Les p'#130'riph'#130'riques LE donnent plut'#147't leur apparence'#10);
  BigAdd('(t'#130'l'#130'phone, montre, clavier, capteur...) et, souvent,'#10);
  BigAdd('l''identifiant de leur fabricant.');
  Dummy := Box2('Classes de p'#130'riph'#130'riques', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  MsgBox('Bluetooth - OS2-Zero'#10#10'D'#130'tection des p'#130'riph'#130'riques Bluetooth (classiques',
         ' et LE) par HCI sur USB, force du signal en graphique.'#10'Pile USB : GAMEPAD.DLL.'#10#10,
         'Sylvain Maltais - www.gladir.com/os2-0', MB_ICONINFO);
End;

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var K, XX, W, R : LongInt;
Begin
  If Y < TopH Then
  Begin
    XX := 4;
    For K := 0 To 2 Do
    Begin
      W := Length(ViewName[K]) * 8 + 20;
      If (X >= XX) And (X <= XX + W) Then SetView(K);
      XX := XX + W + 2;
    End;
    If (X >= 354) And (X <= 458) And Not Scanning Then DoScan;
    If (X >= 462) And (X <= 546) And Scanning Then
    Begin
      StopScan;
      Update;
    End;
    Exit;
  End;
  If View = 0 Then
  Begin
    If (X >= LX2 - 21) And (X <= LX2 - 6) And (Y >= 43) And (Y <= LY2 - 5) Then
    Begin
      If Y <= 58 Then ListScroll(-1)
      Else If Y >= LY2 - 20 Then ListScroll(1)
      Else If Y < (43 + LY2) Div 2 Then ListScroll(-(LRows - 1))
      Else ListScroll(LRows - 1);
      Exit;
    End;
    If (X >= LX1 + 7) And (X < LX2 - 22) And (Y >= LRow0) And (Y < LRow0 + LRows * 16) Then
    Begin
      R := ListTop + (Y - LRow0) Div 16;
      If R < NOrd Then
      Begin
        Sel := Order[R];
        If Dbl Then SetView(1) Else Update;
      End;
    End;
  End
  Else If (X >= 611) And (X <= 627) Then
  Begin
    If Y <= 45 Then Scroll(-1)
    Else If Y >= 381 Then Scroll(1)
    Else If Y < 212 Then Scroll(-(TxtRows - 1))
    Else Scroll(TxtRows - 1);
  End;
End;

Procedure Quit;
Begin
  StopScan;
  Dummy := WinPostMsg(MainFr, WM_QUIT, 0, 0);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk, Cc, T : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER :
      Begin
        Id := Mp1 And $FFFF;
        If Id = TM_START Then
        Begin
          Dummy := WinStopTimer(Hab, H, TM_START);
          If Not UsbOpened And Not DemoOn Then
          Begin
            OpenUsb;
            ScanPci;
            Update;
          End;
        End
        Else If InDlg = 0 Then
        Begin
          If Id = TM_HCI Then
          Begin
            HciTick;
            Inc(AnimT);
            T := MsNow;
            If (Scanning And (T - LastDraw >= 250)) Or (Dirty And (T - LastDraw >= 150)) Then Update;
          End
          Else If Id = TM_SEC Then
          Begin
            If DemoOn Then DemoTick;
            Sample;
            Update;
          End;
        End;
      End;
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
          cmSave : DoSave;
          cmQuit : Quit;
          cmScan : DoScan;
          cmStop : Begin StopScan; Update; End;
          cmCont : Begin Continuous := Not Continuous; SyncMenu; Update; End;
          cmBR : Begin WantBR := Not WantBR; If Not WantBR And Not WantLE Then WantLE := True; SyncMenu; Update; End;
          cmLE : Begin WantLE := Not WantLE; If Not WantBR And Not WantLE Then WantBR := True; SyncMenu; Update; End;
          cmNames : Begin WantNames := Not WantNames; SyncMenu; End;
          cmClear : ClearList;
          cmDemo : Begin SetDemo(Not DemoOn); If Not DemoOn Then DoReopen; SyncMenu; Update; End;
          cmReopen : DoReopen;
          cmView0..cmView0 + 2 : SetView(Id - cmView0);
          cmSortFound : Begin SortMode := 0; SyncMenu; Update; End;
          cmSortSig : Begin SortMode := 1; SyncMenu; Update; End;
          cmSortName : Begin SortMode := 2; SyncMenu; Update; End;
          cmSpan60 : Begin Span := 60; SyncMenu; Update; End;
          cmSpan300 : Begin Span := 300; SyncMenu; Update; End;
          cmHelp : ShowHelp;
          cmClasses : ShowClasses;
          cmAbout : About;
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF; Cc := Mp2 And $FFFF;
        MainProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_F1 : ShowHelp;
            VK_F3 : Quit;
            VK_F5 : DoScan;
            VK_ESC : Begin StopScan; Update; End;
            VK_TAB : SetView((View + 1) Mod 3);
            VK_BACKTAB : SetView((View + 2) Mod 3);
            VK_UP : Scroll(-1);
            VK_DOWN : Scroll(1);
            VK_PAGEUP : Scroll(-(TxtRows - 1));
            VK_PAGEDOWN : Scroll(TxtRows - 1);
            VK_HOME : Scroll(-MaxLines);
            VK_END : Scroll(MaxLines);
            VK_ENTER, VK_NEWLINE : If (View = 0) And (Sel >= 0) Then SetView(1);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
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
  MAdd(cmSave, '~Enregistrer la liste...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Recherche');
  MAdd(cmScan, '~Rechercher'#9'F5');
  MAdd(cmStop, '~Arr'#136'ter la recherche'#9'Echap');
  MAdd(0, '');
  MAdd(cmCont, 'Recherche ~continue');
  MAdd(cmBR, 'Bluetooth ~classique (BR/EDR)');
  MAdd(cmLE, '~Basse consommation (LE)');
  MAdd(cmNames, 'Demander les ~noms');
  MAdd(0, '');
  MAdd(cmClear, '~Effacer la liste');
  MAdd(cmReopen, 'Re~lire les adaptateurs');
  MAdd(0, '');
  MAdd(cmDemo, 'Mode ~d'#130'monstration');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmView0, '~P'#130'riph'#130'riques');
  MAdd(cmView0 + 1, '~D'#130'tails du p'#130'riph'#130'rique'#9'Entr'#130'e');
  MAdd(cmView0 + 2, '~Adaptateur et contr'#147'leurs');
  MAdd(0, '');
  MAdd(cmSortFound, 'Trier par ordre de d'#130'~couverte');
  MAdd(cmSortSig, 'Trier par ~signal');
  MAdd(cmSortName, 'Trier par ~nom');
  MAdd(0, '');
  MAdd(cmSpan60, 'Graphique sur ~60 secondes');
  MAdd(cmSpan300, 'Graphique sur ~5 minutes');
  MSubEnd;
  MSubBegin(303, 'A~ide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmClasses, '~Classes de p'#130'riph'#130'riques');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de Bluetooth...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

{ ==================================================================== }
{ Mode /TEST                                                            }
{ ==================================================================== }

Procedure OutLines;
Var K : LongInt; S : String;
Begin
  For K := 0 To NLines - 1 Do
  Begin
    S := Lines[K];
    If (Length(S) > 0) And (S[1] = #1) Then S := '== ' + Copy(S, 2, 90);
    Out(S);
  End;
  NLines := 0;
End;

Procedure RunTest;
Var K, T0, T1, LastS, D : LongInt;
Begin
  Out('BLUETOOT /TEST');
  If DemoOn Then
  Begin
    Out('Mode demonstration : donnees SIMULEES');
    StartScan;
    For K := 1 To 30 Do
    Begin
      DemoTick;
      Sample;
    End;
  End
  Else
  Begin
    OpenUsb;
    ScanPci;
    Case DllState Of
      0 : Out('GAMEPAD.DLL : absente');
      1 : Out('GAMEPAD.DLL : incomplete (' + DllMissing + ' manque)');
    Else
      Out('GAMEPAD.DLL : chargee, GpOpen = ' + IStr(OpenRc) + ', UsbIntOpen : ' + IStr(Ord(IntOk)));
    End;
    Out('Controleurs USB : ' + IStr(NHost) + ', peripheriques USB : ' + IStr(NUsb) +
        ', adaptateurs Bluetooth : ' + IStr(NAdapt) + ', PCI sans fil : ' + IStr(NPciW));
    { ouverture HCI : 5 s au plus }
    T0 := MsNow;
    While (AdState = 1) And (MsNow - T0 < 5000) Do
    Begin
      HciTick;
      Dummy := DosSleep(10);
    End;
    NLines := 0;
    AddAdapterInfo;
    AddUsbInfo;
    OutLines;
    If AdState = 2 Then
    Begin
      Out('Recherche de 12 s...');
      StartScan;
      T0 := MsNow; LastS := T0;
      While MsNow - T0 < 12000 Do
      Begin
        HciTick;
        T1 := MsNow;
        If T1 - LastS >= 1000 Then
        Begin
          Sample;
          LastS := T1;
        End;
        Dummy := DosSleep(20);
      End;
      StopScan;
      T0 := MsNow;
      While ((CqN > 0) Or (PendOp <> 0)) And (MsNow - T0 < 3000) Do
      Begin
        HciTick;
        Dummy := DosSleep(10);
      End;
    End;
  End;
  SortList;
  Out('Peripheriques trouves : ' + IStr(NBt));
  For K := 0 To NOrd - 1 Do
  Begin
    D := Order[K];
    Out('  ' + RPad(Copy(DevName(D), 1, 28), 29) + AddrStr(@Bt[D].Addr) + ' ' + RPad(TypeOf(D), 6) +
        RPad(Copy(KindOf(D), 1, 24), 25) + RssiStr(D));
  End;
  If NOrd > 0 Then
  Begin
    NLines := 0;
    AddDetails(Order[0]);
    OutLines;
  End;
  NLines := 0;
  AddLog;
  OutLines;
  { duree du dessin d'une image complete }
  LoadFont;
  InitBmi;
  If NBt > 0 Then Sel := Order[0];
  T0 := MsNow;
  For K := 1 To 10 Do RenderAll;
  Out('Police : 8 x ' + IStr(FontH) + ', dessin : ' + IStr((MsNow - T0) Div 10) + ' ms par image');
  CloseAdapter;
  If UsbOpened And (DllState = 2) And (OpenRc >= 0) Then Dummy := DCall(FnClose, 0, 0, 0, 0, 0, 0, 0);
  Out('BLUETOOT /TEST : fin');
End;

Var
  Fl, CX, CY, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

Begin
  TestMode := False; ToCon := False; DemoOn := False;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn('BLUETOOT : Bluetooth - d'#130'tection des p'#130'riph'#130'riques Bluetooth.');
      WriteLn;
      WriteLn('Syntaxe : BLUETOOT [/DEMO] [/TEST [/CON]]');
      WriteLn;
      WriteLn('  /DEMO  mode d'#130'monstration (p'#130'riph'#130'riques simul'#130's)');
      WriteLn('  /TEST  '#130'crire l''adaptateur et une recherche de 12 s sur COM1 (sans fen'#136'tre)');
      WriteLn('  /CON   avec /TEST : sur la sortie standard au lieu de COM1');
      Halt(0);
    End;
    If (S = '/TEST') Or (S = '/test') Or (S = '-TEST') Then TestMode := True;
    If (S = '/CON') Or (S = '/con') Then ToCon := True;
    If (S = '/DEMO') Or (S = '/demo') Then DemoOn := True;
  End;
  View := 0; TopLine := 0; NLines := 0; InDlg := 0; NBt := 0; Sel := -1; ListTop := 0;
  HPos := 0; NSamples := 0; Span := 60; SortMode := 0;
  Continuous := True; WantBR := True; WantLE := True; WantNames := True;
  Scanning := False; StartWanted := False; TimersOn := False; Dirty := True; PrevOk := False;
  MainCl := 0; MainFr := 0; MenuH := 0; AdIdx := -1; AdHdl := 0; IntQ := 0; AdState := 0;
  LogN := 0; LogHead := 0; EvCount := 0; AnimT := 0; LastDraw := 0;
  UsbOpened := False; DllState := 0; NHost := 0; NUsb := 0; NPciW := 0; NAdapt := 0;
  Seed := MsNow Or 1;
  ResetBtState;
  If Not DemoOn Then LoadDll;
  If TestMode Then
  Begin
    RunTest;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadFont;
  InitBmi;
  Dummy := WinRegisterClass(Hab, Z('BluetoothMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  If DemoOn Then S := 'Bluetooth - D'#130'monstration (donn'#130'es simul'#130'es)' Else S := 'Bluetooth';
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('BluetoothMain'), Z2(S),
                               0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Halt(1);
  BuildMenu;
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
  { la pile USB s'ouvre apres le premier dessin (GpOpen prend un peu de temps) }
  If DemoOn Then StartScan
  Else Dummy := WinStartTimer(Hab, MainCl, TM_START, 150);
  StartTimers;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopTimers;
  { arret propre : fin de la recherche, puis fermeture }
  If (AdHdl <> 0) And Not DemoOn Then
  Begin
    K := MsNow;
    While ((CqN > 0) Or (PendOp <> 0)) And (MsNow - K < 1500) And (AdHdl <> 0) Do
    Begin
      HciTick;
      Dummy := DosSleep(10);
    End;
  End;
  CloseAdapter;
  If UsbOpened And (DllState = 2) And (OpenRc >= 0) Then Dummy := DCall(FnClose, 0, 0, 0, 0, 0, 0, 0);
  Dummy := WinDestroyWindow(MainFr);
End.
