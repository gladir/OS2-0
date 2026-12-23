{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CAPTEURS - Temperature et voltage : temperatures du
                processeur et de la carte mere, tensions et ventilateurs
                lus directement sur le materiel (capteur numerique des
                processeurs Intel, AMD K10 et Zen ; puces Super I/O ITE,
                Winbond, Nuvoton et Fintek), dans une fenetre de
                Presentation Manager (dossier Configuration du systeme)
                ou en ligne de commande (session OS/2 plein ecran ou
                fenetre OS/2).
}

{ CAPTEURS [/F] [/BOUCLE | /W] [/DEMO] [/PM] [/MSR] [/TEST [/CON]] [/?]

  Un seul programme, deux facons de s'en servir :

  - Lance depuis le bureau (objet "Temperature et voltage" du dossier
    Configuration du systeme) : fenetre de Presentation Manager a
    l'apparence d'OS/2 Warp 3 (menus Fichier, Affichage, Aide). En haut,
    le processeur et la puce de surveillance trouvee ; au milieu, la
    liste des capteurs groupes (Processeur, Carte mere, Tensions,
    Ventilateurs) avec la valeur actuelle, le minimum, le maximum et une
    jauge coloree ; en bas, l'historique du capteur choisi (5 minutes,
    une lecture toutes les 2 s) et une barre d'etat. Fichier ->
    Enregistrer le rapport ecrit C:\CAPTEURS.TXT ; Affichage -> Celsius
    ou Fahrenheit (coche), Actualiser (F5), Remettre a zero les minimums
    et maximums, Demonstration, Journal de la detection ; Aide.

  - Tape dans une invite de commandes (CMD.EXE en session OS/2 plein
    ecran, ou fenetre OS/2) : le programme ecrit son rapport sur la
    console avec WriteLn et rend la main, sans fenetre. La session de
    l'appelant (KrnSesCtl 1) est comparee a celle de Presentation
    Manager (KrnSesCtl 10) : si elles different (ou si PM n'est pas
    demarre), c'est le mode texte. /PM force la fenetre. /BOUCLE (ou /W)
    rafraichit l'ecran toutes les secondes (rapport compact sur deux
    colonnes) jusqu'a ce qu'une touche soit enfoncee (KbdCharIn sans
    attente).

  Options :
    /F       temperatures en degres Fahrenheit (Celsius par defaut)
    /BOUCLE  (ou /W) rafraichir toutes les secondes jusqu'a une touche
    /DEMO    valeurs SIMULEES (marquees comme telles partout) : rien
             n'est lu sur le materiel
    /PM      ouvrir la fenetre meme depuis une invite de commandes
    /MSR     lire les MSR thermiques meme dans une machine virtuelle
    /TEST    rapport sur COM1 (essais automatiques), /CON : sur la
             sortie standard
    /?       aide

  Lecture du materiel. Les programmes d'OS2-Zero s'executent en anneau
  0 : IN/OUT, CLI et RDMSR sont permis (CPUID et RDMSR sont ecrits en
  octets, DB 0Fh,0A2h et DB 0Fh,32h). Une lecture de MSR absent provoque
  une faute generale (#GP) qui arrete le programme : aucun MSR n'est lu
  sans que CPUID dise qu'il existe.

  1. Processeur Intel (GenuineIntel) :
     - CPUID.06h:EAX bit 0 (capteur numerique, DTS) et CPUID.01h:EDX
       bit 22 (ACPI : MSR thermiques) -> IA32_THERM_STATUS (MSR 19Ch) :
       lecture valide si le bit 31 est mis, ecart a TjMax dans les bits
       22:16 ; temperature = TjMax - ecart ;
     - TjMax : MSR_TEMPERATURE_TARGET (1A2h), bits 23:16, lu seulement
       sur les modeles de la famille 6 qui l'ont surement (Nehalem et
       suivants, Core et Xeon, liste TjModels) ; sinon 100 C (dit
       "supposee") ;
     - CPUID.06h:EAX bit 6 -> IA32_PACKAGE_THERM_STATUS (1B1h) : le
       paquet (le coeur le plus chaud) ;
     - IA32_PERF_STATUS (198h), bits 47:32 : tension du coeur en
       1/8192 V sur les Core de Sandy Bridge et suivants (liste
       VcModels), gardee seulement si elle est vraisemblable (0,3 a 2 V).
     OS2-Zero ne fait tourner qu'un processeur logique : seul le coeur
     d'amorce est lu (le paquet donne le plus chaud de tous).
     Dans une machine virtuelle (CPUID.01h:ECX bit 31), les MSR
     thermiques ne sont pas lus (les hyperviseurs les refusent souvent
     par une #GP), sauf avec /MSR.
  2. Processeur AMD (AuthenticAMD, HygonGenuine) :
     - familles 10h a 16h (sauf 15h modeles 60h et plus) : registre PCI
       00:18.3 decalage A4h (fonction 3 du pont nord, identifiant 1022h
       verifie) : Tctl = bits 31:21 / 8 C, moins 49 C si le bit 19
       (plage) est mis (familles 15h et 16h) ;
     - familles 17h a 1Ah (Zen) : SMN 00059800h par le pont racine
       00:00.0 (registre d'index 60h, donnees 64h ; vendeur 1022h ou
       1D94h verifie) : meme formule ; Tdie = Tctl - decalage pour les
       Ryzen 1600X, 1700X, 1800X (20), 2700X (10) et Threadripper 1000
       et 2000 (27) ; temperature de chaque CCD (SMN 00059800h + 154h,
       300h ou 308h selon le modele, + 4 x n ; bit 11 : valide ;
       valeur x 0,125 - 49 C).
     Les acces au PCI (CF8h/CFCh) se font interruptions masquees.
  3. Carte mere : puce Super I/O de surveillance, cherchee aux ports 2Eh
     puis 4Eh (registre d'index ; donnees au port suivant) :
     - ITE IT87xx : entree 87h 01h 55h 55h (55h AAh au port 4Eh),
       identifiant (registres 20h-21h), LDN 4 (07h <- 04h), adresse de
       base (60h-61h), sortie (02h <- 02h). Registres du moniteur (base
       + 5 : index, base + 6 : donnees) : temperatures 29h a 2Bh (degres,
       signe), tensions 20h a 28h (16 mV par pas sur les IT8705 a
       IT8726, 10,9 mV sur les IT8732 et IT8613, 12 mV sur les autres,
       qui doublent in3, in7 et in8 a l'interieur de la puce),
       ventilateurs 0Dh a 0Fh (+ 18h a 1Ah, compte 16 bits : 1350000 /
       (compte x 2) tr/min ; compte 8 bits et diviseur 0Bh sur les
       anciennes) ;
     - Winbond et Nuvoton : entree 87h 87h, sortie AAh, LDN 0Bh. Le
       registre 4Eh du moniteur choisit la banque (remis a 0 apres
       chaque lecture). W83627EHF/DHG, W83667HG, NCT6775F et NCT6776F :
       tensions 20h a 26h et 550h a 552h (8 mV, AVCC, 3VCC, 3VSB et VBAT
       doubles), temperatures 27h (SYSTIN), 150h et 250h (CPUTIN et
       AUXTIN, demi-degre dans le registre suivant), ventilateurs 28h a
       2Ah (diviseurs 47h, 4Bh, 5Dh ; pas sur NCT6775F/NCT6776F) ;
       W83627HF/THF, W83697HF, W83637HF, W83687THF : memes registres a
       16 mV ; NCT6779D a NCT6799D : tensions 480h a 488h, temperatures
       490h a 495h (SYSTIN, CPUTIN, AUXTIN0 a 3), ventilateurs 4C0h a
       4C8h (mot de 16 bits = tr/min) ;
     - Fintek F718xx/F818xx (vendeur 1934h aux registres 23h-24h, meme
       entree que Winbond) : LDN 4, tensions 20h a 28h (8 mV, in0, in7
       et in8 doubles), temperatures 72h, 74h, 76h, ventilateurs A0h,
       B0h, C0h, D0h (1500000 / compte).
     Rien d'autre n'est ecrit que les registres d'index, le choix du
     peripherique logique (07h) et la banque des puces Winbond ; le
     moniteur n'est jamais active s'il est eteint. Une sonde absente
     (valeur hors de -55 a 126 C, 0, -128 ou 127) n'est pas montree, ni
     un ventilateur arrete au moment de la detection. Les tensions sont
     donnees a l'entree de la puce : les diviseurs propres a chaque
     carte mere (+5 V, +12 V sur les entrees "brutes") ne sont pas
     appliques.
  4. La temperature des disques (SMART) n'est pas lue : le noyau n'offre
     pas d'acces sur pour cela.
  5. Rien de trouve (QEMU, VirtualBox...) : "Aucun capteur de temperature
     accessible sur cette machine (machine virtuelle ?)", ce qui a ete
     examine, et la proposition de /DEMO (Affichage -> Demonstration) :
     valeurs simulees, ainsi nommees dans le titre, la barre d'etat, le
     rapport et la colonne Source. Jamais de fausse valeur presentee
     comme reelle.

  Presentation Manager n'est pas preempte : une minuterie de 2 s fait
  une lecture (quelques dizaines d'acces aux ports), puis le dessin dans
  une image de 624 x 404 points (16 couleurs du VGA, police 8 x 16 lue
  par VioGetFont) recopiee par GpiDrawBits (seules les bandes changees).
  Les minuteries sont arretees pendant les boites de message.
  Toutes les valeurs sont entieres (dixiemes de degre, millivolts,
  tours par minute) : aucun calcul en virgule flottante. }

Program Capteurs;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PLong = ^LongInt;

Const
  CW = 624; CH = 404;
  BW = 624; BH = 404;
  { zones de la fenetre }
  HdY1 = 2; HdY2 = 43;
  TbX1 = 4; TbX2 = 619; TbY1 = 47; TbY2 = 293;
  RowH = 16; RowY0 = 66; NVis = 14;
  SbX = 602;
  GrY1 = 296; GrY2 = 382;
  GpX1 = 64; GpX2 = 610; GpY1 = 316; GpY2 = 376;
  StY1 = 385; StY2 = 401;
  { colonnes }
  ColNm = 12; ColCur = 316; ColMin = 404; ColMax = 492; ColBar = 502; BarW = 92;

  NA = -999999999;
  MaxS = 48; HistN = 150; MaxLog = 40; MaxRep = 160; MaxRows = 64; MaxHw = 2;
  { groupes, genres }
  G_CPU = 0; G_MB = 1; G_VOLT = 2; G_FAN = 3; NGrp = 4;
  K_TEMP = 0; K_VOLT = 1; K_FAN = 2;
  { facons de lire un capteur }
  R_DEMO = 0; R_ITHERM = 1; R_IVCORE = 2; R_K10 = 3; R_ZEN = 4; R_ZCCD = 5;
  R_T8 = 6; R_T9 = 7; R_V8 = 8; R_F16 = 9; R_F8 = 10; R_FRPM = 11; R_FFIN = 12;
  { puces de surveillance }
  HK_ITE = 1; HK_WB = 2; HK_FIN = 3;
  C_HF = 1; C_EHF = 2; C_NCT = 3; C_NOFAN = 4;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_ICONEXCLAMATION = $20; MB_ICONINFO = $30; MB_MOVEABLE = $4000;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_UP = $16; VK_DOWN = $18; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;

  { commandes des menus }
  cmSave = 100; cmQuit = 101;
  cmCels = 110; cmFahr = 111; cmRefresh = 112; cmReset = 113; cmDemo = 114; cmLog = 115;
  cmHelp = 120; cmAbout = 121;
  TM_READ = 1;

  { couleurs : les 16 du VGA }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);

  GrpName : Array[0..NGrp - 1] Of String[16] = ('Processeur', 'Carte m'#138're', 'Tensions', 'Ventilateurs');

  { Intel famille 6 : modeles qui ont MSR_TEMPERATURE_TARGET (1A2h) :
    Nehalem, Westmere, Sandy Bridge et suivants (Core et Xeon) }
  NTj = 50;
  TjModels : Array[0..NTj - 1] Of LongInt = (
    $1A, $1E, $1F, $2E, $25, $2C, $2F, $2A, $2D, $3A, $3E, $3C, $3F, $45, $46, $3D, $47, $4F, $56, $4E,
    $5E, $55, $8E, $9E, $A5, $A6, $66, $6A, $6C, $7D, $7E, $8C, $8D, $A7, $97, $9A, $BE, $B7, $BA, $BF,
    $AA, $AC, $C5, $C6, $BD, $8F, $CF, $AD, $AE, $B5);
  { modeles ou IA32_PERF_STATUS donne la tension du coeur (1/8192 V) }
  NVc = 37;
  VcModels : Array[0..NVc - 1] Of LongInt = (
    $2A, $2D, $3A, $3E, $3C, $3F, $45, $46, $3D, $47, $4F, $56, $4E, $5E, $55, $8E, $9E, $A5, $A6, $66,
    $6A, $6C, $7D, $7E, $8C, $8D, $A7, $97, $9A, $B7, $BA, $BF, $AA, $AC, $C5, $C6, $BD);
  { AMD familles 10h a 16h : fonction 3 du pont nord (00:18.3) }
  NK10 = 8;
  K10Devs : Array[0..NK10 - 1] Of LongInt = ($1203, $1303, $1703, $1603, $1403, $141D, $1533, $1583);

Type
  TSens = Record
    Grp, Kind, Rd, Hw, P1, P2, P3, Nom : LongInt;  { Nom : tension nominale (mV) ; < 0 : echelle }
    Name : String[30];
    Src : String[16];
    Cur, Mn, Mx, HPos, HCnt : LongInt;
    Hist : Array[0..HistN - 1] Of LongInt;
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
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioScrollUp(Top, Left, Bot, Right, N, PCell, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function KbdCharIn(PKey, Wait, H : LongInt) : LongInt; External 'KBDCALLS';

Var
  Dummy, Hab, Hmq, MainFr, MainCl, MenuH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  BigBuf : Array[0..4095] Of Byte;
  BigLen : LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;

  { image en memoire }
  Fb, Prev : Array[0..BW * BH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  PrevOk, TimersOn : Boolean;

  { capteurs }
  Sn : Array[0..MaxS - 1] Of TSens;
  NS : LongInt;

  { puces de surveillance (Super I/O) }
  NHw : LongInt;
  HwKind, HwCls, HwBase, HwPort, HwBank, HwId : Array[0..MaxHw - 1] Of LongInt;
  HwName : Array[0..MaxHw - 1] Of String[24];
  HwShort : Array[0..MaxHw - 1] Of String[10];

  { processeur }
  HasId, IsIntel, IsAmd, Hyper, TjFound : Boolean;
  MaxStd, MaxExt, Fam, Mdl, Stp, Sig1, Ecx1, Edx1, Eax6, TjMax : LongInt;
  Vendor : String[12];
  Brand : String[48];
  HvSig : String[12];
  CA, CB, CC, CD : LongInt;

  { journal de la detection, rapport }
  LogL : Array[0..MaxLog - 1] Of String[90];
  NLog : LongInt;
  RepL : Array[0..MaxRep - 1] Of String[100];
  NRep : LongInt;

  { lignes de la liste : >= 0 capteur, < 0 groupe -(G + 1) }
  Rows : Array[0..MaxRows - 1] Of LongInt;
  NRows, TopRow, Sel : LongInt;

  { options et etat }
  Fahr, DemoOn, ForceMsr, TestMode, ToCon, LoopMode, ForcePm, InText : Boolean;
  Seed, NRead : LongInt;
  ReadTime : String[20];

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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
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

{ adresse d'un registre : "29h", "150h" }
Function RegH(V : LongInt) : String;
Begin
  If V > $FF Then RegH := HexN(V, 3) + 'h' Else RegH := Hex2(V) + 'h';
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

Function Two(N : LongInt) : String;
Begin
  If N < 10 Then Two := '0' + IStr(N) Else Two := IStr(N);
End;

{ date et heure : "23/12/2026 14:02:31" }
Function Stamp : String;
Var B : Array[0..11] Of Byte; Y : LongInt;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  Y := B[6] Or (B[7] Shl 8);
  Stamp := Two(B[4]) + '/' + Two(B[5]) + '/' + IStr(Y) + ' ' + Two(B[0]) + ':' + Two(B[1]) + ':' + Two(B[2]);
End;

{ texte de la page 850 -> ASCII (COM1, essais automatiques) }
Function Ascii(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    Case Ord(S[K]) Of
      130, 136, 137, 138 : R := R + 'e';
      133, 131, 132 : R := R + 'a';
      135 : R := R + 'c';
      147, 148 : R := R + 'o';
      139, 140 : R := R + 'i';
      150, 151 : R := R + 'u';
      144 : R := R + 'E';
      248 : ;
    Else
      If Ord(S[K]) < 128 Then R := R + S[K] Else R := R + '?';
    End;
  Ascii := R;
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
  If ToCon Then WriteLn(Ascii(S)) Else ComOut(Ascii(S));
End;

Procedure LogAdd(S : String);
Begin
  If NLog < MaxLog Then
  Begin
    LogL[NLog] := Copy(S, 1, 90);
    Inc(NLog);
  End;
End;

Function InList(V : LongInt; Var L : Array Of LongInt; N : LongInt) : Boolean;
Var K : LongInt;
Begin
  InList := False;
  For K := 0 To N - 1 Do
    If L[K] = V Then
    Begin
      InList := True;
      Exit;
    End;
End;

{ ==================================================================== }
{ Acces au materiel (anneau 0)                                          }
{ ==================================================================== }

Function PortIn(P : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 0;
  asm
    mov edx,P
    xor eax,eax
    in al,dx
    mov V,eax
  end;
  PortIn := V;
End;

Procedure PortOut(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

{ espace de configuration PCI (mecanisme 1), interruptions masquees }
Function PciRd(Bus, Dev, Fn, Reg : LongInt) : LongInt;
Var A, V : LongInt;
Begin
  A := LongInt($80000000) Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8) Or (Reg And $FC);
  V := 0;
  asm
    pushfd
    cli
    mov edx,0CF8h
    mov eax,A
    out dx,eax
    mov edx,0CFCh
    in eax,dx
    mov V,eax
    popfd
  end;
  PciRd := V;
End;

{ AMD Zen : registre SMN par le pont racine 00:00.0 (index 60h, donnees 64h) }
Function SmnRd(Adr : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := 0;
  asm
    pushfd
    cli
    mov edx,0CF8h
    mov eax,80000060h
    out dx,eax
    mov edx,0CFCh
    mov eax,Adr
    out dx,eax
    mov edx,0CF8h
    mov eax,80000064h
    out dx,eax
    mov edx,0CFCh
    in eax,dx
    mov V,eax
    popfd
  end;
  SmnRd := V;
End;

{ EFLAGS.ID modifiable : l'instruction CPUID existe }
Function HasCpuid : Boolean;
Var R : LongInt;
Begin
  R := 0;
  asm
    pushfd
    pop eax
    mov ecx,eax
    xor eax,200000h
    push eax
    popfd
    pushfd
    pop eax
    push ecx
    popfd
    xor eax,ecx
    mov R,eax
  end;
  HasCpuid := (R And $200000) <> 0;
End;

{ CPUID (DB 0Fh,0A2h) : feuille L, sous-feuille Sub -> CA, CB, CC, CD }
Procedure Cpuid(L, Sub : LongInt);
Var VA, VB, VC, VD : LongInt;
Begin
  VA := L; VC := Sub; VB := 0; VD := 0;
  asm
    push ebx
    push esi
    push edi
    mov eax,VA
    mov ecx,VC
    db 0Fh,0A2h
    mov VA,eax
    mov VB,ebx
    mov VC,ecx
    mov VD,edx
    pop edi
    pop esi
    pop ebx
  end;
  CA := VA; CB := VB; CC := VC; CD := VD;
End;

{ RDMSR (DB 0Fh,32h) : seulement pour un MSR dont CPUID dit qu'il existe }
Procedure RdMsr(M : LongInt; Var Lo, Hi : LongInt);
Var VL, VH : LongInt;
Begin
  VL := 0; VH := 0;
  asm
    mov ecx,M
    db 0Fh,32h
    mov VL,eax
    mov VH,edx
  end;
  Lo := VL; Hi := VH;
End;

Function RegStr(R : LongInt) : String;
Var S : String; I, C : LongInt;
Begin
  S := '';
  For I := 0 To 3 Do
  Begin
    C := (R Shr (I * 8)) And $FF;
    If (C >= 32) And (C < 127) Then S := S + Chr(C);
  End;
  RegStr := S;
End;

{ Super I/O : registre R de la puce au port d'index P }
Function SioIn(P, R : LongInt) : LongInt;
Begin
  PortOut(P, R);
  SioIn := PortIn(P + 1);
End;

Procedure SioOut(P, R, V : LongInt);
Begin
  PortOut(P, R);
  PortOut(P + 1, V);
End;

{ registre du moniteur materiel H (base + 5 : index, base + 6 : donnees) ;
  Winbond/Nuvoton : banque = octet haut du numero, choisie par 4Eh }
Function HwRd(H, Reg : LongInt) : LongInt;
Var B : LongInt;
Begin
  If HwKind[H] = HK_WB Then
  Begin
    B := (Reg Shr 8) And 15;
    If B <> HwBank[H] Then
    Begin
      PortOut(HwBase[H] + 5, $4E);
      PortOut(HwBase[H] + 6, B);
      HwBank[H] := B;
    End;
  End;
  PortOut(HwBase[H] + 5, Reg And $FF);
  HwRd := PortIn(HwBase[H] + 6);
End;

{ remettre la banque 0 (etat que laissent le BIOS et les autres systemes) }
Procedure HwBank0;
Var H : LongInt;
Begin
  For H := 0 To NHw - 1 Do
    If (HwKind[H] = HK_WB) And (HwBank[H] <> 0) Then
    Begin
      PortOut(HwBase[H] + 5, $4E);
      PortOut(HwBase[H] + 6, 0);
      HwBank[H] := 0;
    End;
End;

{ ==================================================================== }
{ Capteurs                                                              }
{ ==================================================================== }

Procedure AddSens(G, K, Rd, Hw, P1, P2, P3, Nom : LongInt; Nm, Src : String);
Begin
  If NS >= MaxS Then Exit;
  Sn[NS].Grp := G; Sn[NS].Kind := K; Sn[NS].Rd := Rd; Sn[NS].Hw := Hw;
  Sn[NS].P1 := P1; Sn[NS].P2 := P2; Sn[NS].P3 := P3; Sn[NS].Nom := Nom;
  Sn[NS].Name := Copy(Nm, 1, 30);
  Sn[NS].Src := Copy(Src, 1, 16);
  Sn[NS].Cur := NA; Sn[NS].Mn := NA; Sn[NS].Mx := NA;
  Sn[NS].HPos := 0; Sn[NS].HCnt := 0;
  Inc(NS);
End;

{ valeur simulee : marche au hasard autour de P1 (ecart P2), etat dans P3 }
Function DemoVal(I : LongInt) : LongInt;
Var St, V : LongInt;
Begin
  St := Sn[I].P2 Div 8;
  If St < 1 Then St := 1;
  V := Sn[I].P3 + Rnd(2 * St + 1) - St;
  If V > Sn[I].P1 + Sn[I].P2 Then V := Sn[I].P1 + Sn[I].P2;
  If V < Sn[I].P1 - Sn[I].P2 Then V := Sn[I].P1 - Sn[I].P2;
  Sn[I].P3 := V;
  DemoVal := V;
End;

{ une lecture : dixiemes de degre Celsius, millivolts ou tours par minute ;
  NA si la lecture n'est pas valide }
Function ReadOne(I : LongInt) : LongInt;
Var Lo, Hi, V, H, R : LongInt;
Begin
  R := NA;
  H := Sn[I].Hw;
  Case Sn[I].Rd Of
    R_DEMO : R := DemoVal(I);
    R_ITHERM :
      Begin
        RdMsr(Sn[I].P1, Lo, Hi);
        { bit 31 : lecture valide ; bits 22:16 : ecart a TjMax }
        If Lo < 0 Then R := (TjMax - ((Lo Shr 16) And $7F)) * 10;
      End;
    R_IVCORE :
      Begin
        RdMsr($198, Lo, Hi);
        V := ((Hi And $FFFF) * 1000) Div 8192;
        If (V >= 300) And (V <= 2000) Then R := V;
      End;
    R_K10 :
      Begin
        V := PciRd(0, 24, 3, $A4);
        R := (((V Shr 21) And $7FF) * 10) Div 8;
        If (Sn[I].P2 <> 0) And ((V And $80000) <> 0) Then R := R - 490;
      End;
    R_ZEN :
      Begin
        V := SmnRd($00059800);
        R := (((V Shr 21) And $7FF) * 10) Div 8;
        If ((V And $80000) <> 0) Or (((V Shr 16) And 3) = 3) Then R := R - 490;
        R := R - Sn[I].P3 * 10;
      End;
    R_ZCCD :
      Begin
        V := SmnRd(Sn[I].P1);
        If (V And $800) <> 0 Then R := ((V And $7FF) * 5) Div 4 - 490;
      End;
    R_T8 :
      Begin
        V := HwRd(H, Sn[I].P1);
        If V >= 128 Then V := V - 256;
        If (V > -55) And (V < 127) Then R := V * 10;
      End;
    R_T9 :
      Begin
        V := HwRd(H, Sn[I].P1);
        Lo := HwRd(H, Sn[I].P1 + 1);
        If V >= 128 Then V := V - 256;
        If (V > -55) And (V < 127) Then
        Begin
          R := V * 10;
          If (Lo And $80) <> 0 Then R := R + 5;
        End;
      End;
    R_V8 :
      Begin
        V := HwRd(H, Sn[I].P1);
        If (V > 0) And (V < 255) Then R := (V * Sn[I].P2) Div 100;
      End;
    R_F16 :
      Begin
        V := HwRd(H, Sn[I].P1) Or (HwRd(H, Sn[I].P2) Shl 8);
        If (V = 0) Or (V = $FFFF) Then R := 0 Else R := 1350000 Div (V * 2);
      End;
    R_F8 :
      Begin
        V := HwRd(H, Sn[I].P1);
        If (V = 0) Or (V = 255) Or (Sn[I].P2 <= 0) Then R := 0 Else R := 1350000 Div (V * Sn[I].P2);
      End;
    R_FRPM :
      Begin
        V := (HwRd(H, Sn[I].P1) Shl 8) Or HwRd(H, Sn[I].P1 + 1);
        If (V = $FFFF) Or (V > 30000) Then R := 0 Else R := V;
      End;
    R_FFIN :
      Begin
        V := (HwRd(H, Sn[I].P1) Shl 8) Or HwRd(H, Sn[I].P1 + 1);
        If (V = 0) Or (V >= $FFF) Then R := 0 Else R := 1500000 Div V;
      End;
  End;
  ReadOne := R;
End;

Procedure ReadAll;
Var I, V : LongInt;
Begin
  For I := 0 To NS - 1 Do
  Begin
    V := ReadOne(I);
    Sn[I].Cur := V;
    If V <> NA Then
    Begin
      If (Sn[I].Mn = NA) Or (V < Sn[I].Mn) Then Sn[I].Mn := V;
      If (Sn[I].Mx = NA) Or (V > Sn[I].Mx) Then Sn[I].Mx := V;
    End;
    Sn[I].Hist[Sn[I].HPos] := V;
    Sn[I].HPos := (Sn[I].HPos + 1) Mod HistN;
    If Sn[I].HCnt < HistN Then Inc(Sn[I].HCnt);
  End;
  HwBank0;
  Inc(NRead);
  ReadTime := Stamp;
End;

Procedure ResetMinMax;
Var I : LongInt;
Begin
  For I := 0 To NS - 1 Do
  Begin
    Sn[I].Mn := Sn[I].Cur;
    Sn[I].Mx := Sn[I].Cur;
  End;
End;

{ ajoute un capteur de puce s'il repond : temperature vraisemblable et non
  nulle, tension lue, ventilateur qui tourne }
Procedure TryAdd(G, K, Rd, Hw, P1, P2, P3, Nom : LongInt; Nm, Src : String);
Var N0, V : LongInt; Ok : Boolean;
Begin
  N0 := NS;
  AddSens(G, K, Rd, Hw, P1, P2, P3, Nom, Nm, Src);
  If NS = N0 Then Exit;
  V := ReadOne(NS - 1);
  Ok := V <> NA;
  If Ok And (K = K_TEMP) And (V = 0) Then Ok := False;
  If Ok And (K = K_FAN) And (V <= 0) Then Ok := False;
  If Not Ok Then Dec(NS);
End;

{ ==================================================================== }
{ Detection : processeur                                                }
{ ==================================================================== }

Function HvFriendly : String;
Begin
  If HvSig = 'TCGTCGTCGTCG' Then HvFriendly := 'QEMU (TCG)'
  Else If HvSig = 'KVMKVMKVM' Then HvFriendly := 'KVM'
  Else If HvSig = 'VBoxVBoxVBox' Then HvFriendly := 'VirtualBox'
  Else If HvSig = 'VMwareVMware' Then HvFriendly := 'VMware'
  Else If HvSig = 'Microsoft Hv' Then HvFriendly := 'Hyper-V'
  Else If HvSig = 'XenVMMXenVMM' Then HvFriendly := 'Xen'
  Else If HvSig = 'bhyve bhyve' Then HvFriendly := 'bhyve'
  Else If HvSig = 'lrpepyh  vr' Then HvFriendly := 'Parallels'
  Else If HvSig = '' Then HvFriendly := 'hyperviseur inconnu'
  Else HvFriendly := HvSig;
End;

{ decalage Tctl -> Tdie de quelques Ryzen (d'apres k10temp) }
Function TctlOffset : LongInt;
Begin
  TctlOffset := 0;
  If (Pos('1600X', Brand) > 0) Or (Pos('1700X', Brand) > 0) Or (Pos('1800X', Brand) > 0) Then TctlOffset := 20
  Else If Pos('2700X', Brand) > 0 Then TctlOffset := 10
  Else If (Pos('Threadripper 19', Brand) > 0) Or (Pos('Threadripper 29', Brand) > 0) Then TctlOffset := 27;
End;

Procedure DetIntel;
Var Lo, Hi, Tj, V : LongInt;
Begin
  Eax6 := 0;
  If MaxStd >= 6 Then
  Begin
    Cpuid(6, 0);
    Eax6 := CA;
  End;
  If (Eax6 And 1) = 0 Then
  Begin
    LogAdd('CPUID 06h : pas de capteur thermique num'#130'rique (DTS)');
    Exit;
  End;
  If (Edx1 And $400000) = 0 Then
  Begin
    LogAdd('CPUID 01h : MSR thermiques absents (bit ACPI '#133' 0)');
    Exit;
  End;
  If Hyper And Not ForceMsr Then
  Begin
    LogAdd('Machine virtuelle : MSR thermiques non lus (/MSR pour forcer)');
    Exit;
  End;
  TjMax := 100; TjFound := False;
  If (Fam = 6) And InList(Mdl, TjModels, NTj) Then
  Begin
    RdMsr($1A2, Lo, Hi);
    Tj := (Lo Shr 16) And $FF;
    If (Tj >= 60) And (Tj <= 130) Then
    Begin
      TjMax := Tj;
      TjFound := True;
    End;
  End;
  If TjFound Then LogAdd('TjMax : ' + IStr(TjMax) + ' '#248'C (MSR 1A2h)')
  Else LogAdd('TjMax : 100 '#248'C (suppos'#130'e : MSR 1A2h non lu sur ce mod'#138'le)');
  AddSens(G_CPU, K_TEMP, R_ITHERM, 0, $19C, 0, 0, 0, 'Coeur 0', 'MSR 19Ch');
  LogAdd('Intel : capteur du coeur d''amorce (MSR 19Ch)');
  If (Eax6 And $40) <> 0 Then
  Begin
    AddSens(G_CPU, K_TEMP, R_ITHERM, 0, $1B1, 0, 0, 0, 'Paquet (le plus chaud)', 'MSR 1B1h');
    LogAdd('Intel : capteur du paquet (MSR 1B1h)');
  End;
  If (Fam = 6) And InList(Mdl, VcModels, NVc) Then
  Begin
    RdMsr($198, Lo, Hi);
    V := ((Hi And $FFFF) * 1000) Div 8192;
    If (V >= 300) And (V <= 2000) Then
    Begin
      AddSens(G_VOLT, K_VOLT, R_IVCORE, 0, 0, 0, 0, -2000, 'Vcore (processeur)', 'MSR 198h');
      LogAdd('Intel : tension du coeur (MSR 198h, 1/8192 V)');
    End;
  End;
End;

Procedure DetAmd;
Var V, Dev, Off, Cco, NCcd, K, A : LongInt;
Begin
  If (Fam >= $10) And (Fam <= $16) Then
  Begin
    If (Fam = $15) And (Mdl >= $60) Then
    Begin
      LogAdd('AMD famille 15h mod'#138'le ' + Hex2(Mdl) + 'h : capteur par SMN non pris en charge');
      Exit;
    End;
    V := PciRd(0, 24, 3, 0);
    Dev := (V Shr 16) And $FFFF;
    If ((V And $FFFF) = $1022) And InList(Dev, K10Devs, NK10) Then
    Begin
      AddSens(G_CPU, K_TEMP, R_K10, 0, 0, Ord(Fam >= $15), 0, 0, 'Tctl (contr'#147'le)', 'PCI 00:18.3');
      LogAdd('AMD : Tctl par PCI 00:18.3 registre A4h (' + Hex4(V And $FFFF) + ':' + Hex4(Dev) + ')');
    End
    Else LogAdd('PCI 00:18.3 : ' + Hex4(V And $FFFF) + ':' + Hex4(Dev) + ' (fonction thermique AMD attendue)');
    Exit;
  End;
  If (Fam < $17) Or (Fam > $1A) Then
  Begin
    LogAdd('AMD famille ' + Hex2(Fam) + 'h : capteur non pris en charge');
    Exit;
  End;
  V := PciRd(0, 0, 0, 0);
  If ((V And $FFFF) <> $1022) And ((V And $FFFF) <> $1D94) Then
  Begin
    LogAdd('PCI 00:00.0 : ' + Hex4(V And $FFFF) + ':' + Hex4((V Shr 16) And $FFFF) +
           ' (pont racine AMD attendu) : SMN non lu');
    Exit;
  End;
  AddSens(G_CPU, K_TEMP, R_ZEN, 0, 0, 0, 0, 0, 'Tctl (contr'#147'le)', 'SMN 59800h');
  LogAdd('AMD Zen : Tctl par SMN 00059800h (pont ' + Hex4(V And $FFFF) + ':' + Hex4((V Shr 16) And $FFFF) + ')');
  Off := TctlOffset;
  If Off > 0 Then AddSens(G_CPU, K_TEMP, R_ZEN, 0, 0, 0, Off, 0, 'Tdie (Tctl - ' + IStr(Off) + ')', 'SMN 59800h');
  { temperature des CCD (k10temp) }
  Cco := 0; NCcd := 0;
  If Fam = $17 Then
  Begin
    If (Mdl = $31) Or (Mdl = $60) Or (Mdl = $68) Or (Mdl = $71) Then Begin Cco := $154; NCcd := 8; End;
  End
  Else If Fam = $19 Then
  Begin
    If (Mdl <= 1) Or (Mdl = 8) Or (Mdl = $21) Or ((Mdl >= $50) And (Mdl <= $5F)) Then
    Begin
      Cco := $154; NCcd := 8;
    End
    Else If (Mdl >= $40) And (Mdl <= $4F) Then Begin Cco := $300; NCcd := 8; End
    Else If (Mdl >= $60) And (Mdl <= $7F) Then Begin Cco := $308; NCcd := 8; End
    Else If ((Mdl >= $10) And (Mdl <= $1F)) Or ((Mdl >= $A0) And (Mdl <= $AF)) Then
    Begin
      Cco := $300; NCcd := 12;
    End;
  End
  Else If Fam = $1A Then
  Begin
    If (Mdl >= $40) And (Mdl <= $4F) Then Begin Cco := $308; NCcd := 8; End;
  End;
  For K := 0 To NCcd - 1 Do
  Begin
    A := $00059800 + Cco + K * 4;
    V := SmnRd(A);
    If (V And $800) <> 0 Then
      TryAdd(G_CPU, K_TEMP, R_ZCCD, 0, A, 0, 0, 0, 'CCD ' + IStr(K + 1), 'SMN ' + HexN(A, 5) + 'h');
  End;
End;

Procedure DetCpu;
Var K : LongInt;
Begin
  Vendor := ''; Brand := ''; HvSig := '';
  IsIntel := False; IsAmd := False; Hyper := False;
  Fam := 0; Mdl := 0; Stp := 0; MaxStd := 0; MaxExt := 0; Edx1 := 0; Ecx1 := 0;
  TjMax := 100; TjFound := False;
  HasId := HasCpuid;
  If Not HasId Then
  Begin
    LogAdd('Processeur : CPUID absent (80386 ou ancien 80486)');
    Exit;
  End;
  Cpuid(0, 0);
  MaxStd := CA;
  Vendor := RegStr(CB) + RegStr(CD) + RegStr(CC);
  If MaxStd >= 1 Then
  Begin
    Cpuid(1, 0);
    Sig1 := CA; Ecx1 := CC; Edx1 := CD;
    Fam := (Sig1 Shr 8) And $F;
    Mdl := (Sig1 Shr 4) And $F;
    Stp := Sig1 And $F;
    If Fam = $F Then Fam := Fam + ((Sig1 Shr 20) And $FF);
    If (Fam = 6) Or (Fam >= $F) Then Mdl := Mdl + ((Sig1 Shr 12) And $F0);
    Hyper := Ecx1 < 0;
  End;
  Cpuid(LongInt($80000000), 0);
  MaxExt := CA;
  If (MaxExt < 0) And ((MaxExt And $FFFF) >= 4) And ((MaxExt And $7FFF0000) = 0) Then
  Begin
    For K := 2 To 4 Do
    Begin
      Cpuid(LongInt($80000000) Or K, 0);
      Brand := Brand + RegStr(CA) + RegStr(CB) + RegStr(CC) + RegStr(CD);
    End;
    Brand := Trim0(Brand);
  End;
  If Hyper Then
  Begin
    Cpuid($40000000, 0);
    HvSig := RegStr(CB) + RegStr(CC) + RegStr(CD);
  End;
  IsIntel := Vendor = 'GenuineIntel';
  IsAmd := (Vendor = 'AuthenticAMD') Or (Vendor = 'HygonGenuine');
  LogAdd('Processeur : ' + Vendor + ', famille ' + Hex2(Fam) + 'h, mod'#138'le ' + Hex2(Mdl) + 'h, r'#130'vision ' +
         IStr(Stp));
  If Hyper Then LogAdd('Machine virtuelle : ' + HvFriendly);
  If IsIntel Then DetIntel
  Else If IsAmd Then DetAmd
  Else LogAdd('Processeur : fabricant sans capteur connu de ce programme');
End;

{ ==================================================================== }
{ Detection : puces Super I/O de la carte mere                          }
{ ==================================================================== }

Function WbName(Id : LongInt; Var Cls : LongInt) : String;
Var Hi, M0, M8 : LongInt;
Begin
  Hi := (Id Shr 8) And $FF;
  M0 := Id And $FFF0;
  M8 := Id And $FFF8;
  WbName := ''; Cls := 0;
  Case Hi Of
    $52 : Begin WbName := 'W83627HF'; Cls := C_HF; End;
    $82 : Begin WbName := 'W83627THF'; Cls := C_HF; End;
    $60 : Begin WbName := 'W83697HF'; Cls := C_HF; End;
    $70 : Begin WbName := 'W83637HF'; Cls := C_HF; End;
    $85 : Begin WbName := 'W83687THF'; Cls := C_HF; End;
  End;
  If Cls <> 0 Then Exit;
  Case M0 Of
    $8850 : Begin WbName := 'W83627EHF'; Cls := C_EHF; End;
    $8860 : Begin WbName := 'W83627EHG'; Cls := C_EHF; End;
    $A020 : Begin WbName := 'W83627DHG'; Cls := C_EHF; End;
    $B070 : Begin WbName := 'W83627DHG-P'; Cls := C_EHF; End;
    $A510 : Begin WbName := 'W83667HG'; Cls := C_EHF; End;
    $B350 : Begin WbName := 'W83667HG-B'; Cls := C_EHF; End;
    $B470 : Begin WbName := 'NCT6775F'; Cls := C_NOFAN; End;
    $C330 : Begin WbName := 'NCT6776F'; Cls := C_NOFAN; End;
  End;
  If Cls <> 0 Then Exit;
  Case M8 Of
    $C560 : Begin WbName := 'NCT6779D'; Cls := C_NCT; End;
    $C800 : Begin WbName := 'NCT6791D'; Cls := C_NCT; End;
    $C910 : Begin WbName := 'NCT6792D'; Cls := C_NCT; End;
    $D120 : Begin WbName := 'NCT6793D'; Cls := C_NCT; End;
    $D350 : Begin WbName := 'NCT6795D'; Cls := C_NCT; End;
    $D420 : Begin WbName := 'NCT6796D'; Cls := C_NCT; End;
    $D450 : Begin WbName := 'NCT6797D'; Cls := C_NCT; End;
    $D428 : Begin WbName := 'NCT6798D'; Cls := C_NCT; End;
    $D800 : Begin WbName := 'NCT6799D'; Cls := C_NCT; End;
    $C450 : WbName := 'NCT6106D';
    $D280 : WbName := 'NCT6116D';
    $A230 : WbName := 'W83627UHG';
  End;
End;

Procedure HwAdd(Kind, Cls, Id, Base, Port : LongInt; Nm, Sh : String);
Begin
  If NHw >= MaxHw Then Exit;
  HwKind[NHw] := Kind; HwCls[NHw] := Cls; HwId[NHw] := Id;
  HwBase[NHw] := Base; HwPort[NHw] := Port; HwBank[NHw] := -1;
  HwName[NHw] := Nm; HwShort[NHw] := Sh;
  Inc(NHw);
End;

Procedure AddIte(H : LongInt);
Var Id, K, Lsb, Sc, Nom, Dv, F16, Old : LongInt; Nm, Sh : String;
Begin
  Id := HwId[H]; Sh := HwShort[H];
  Old := Ord((Id = $8705) Or (Id = $8712) Or (Id = $8716) Or (Id = $8718) Or (Id = $8720) Or (Id = $8726));
  If Old <> 0 Then Lsb := 1600
  Else If (Id = $8732) Or (Id = $8613) Then Lsb := 1090
  Else Lsb := 1200;
  For K := 0 To 2 Do
    TryAdd(G_MB, K_TEMP, R_T8, H, $29 + K, 0, 0, 0, 'Sonde ' + IStr(K + 1) + ' (' + RegH($29 + K) + ')',
           Sh + ' ' + RegH($29 + K));
  For K := 0 To 8 Do
  Begin
    Sc := Lsb; Nom := -4100; Nm := 'Entr'#130'e in' + IStr(K) + ' (brute)';
    If K = 0 Then Begin Nm := 'Vcore (in0)'; Nom := -2000; End;
    If Old = 0 Then
    Begin
      If K = 3 Then Begin Sc := Lsb * 2; Nm := '+3,3 V (in3)'; Nom := 3300; End;
      If K = 7 Then Begin Sc := Lsb * 2; Nm := '+3,3 V de veille (in7)'; Nom := 3300; End;
      If K = 8 Then Begin Sc := Lsb * 2; Nm := 'VBAT pile (in8)'; Nom := 3000; End;
    End
    Else If K = 8 Then Begin Nm := 'VBAT pile (in8)'; Nom := 3000; End;
    TryAdd(G_VOLT, K_VOLT, R_V8, H, $20 + K, Sc, 0, Nom, Nm, Sh + ' ' + RegH($20 + K));
  End;
  { ventilateurs : compte 16 bits (toujours sur les puces recentes ; selon
    le registre 0Ch sur IT8712 a IT8726) ou 8 bits avec diviseur (0Bh) }
  F16 := HwRd(H, $0C);
  Dv := HwRd(H, $0B);
  For K := 0 To 2 Do
  Begin
    If (Id <> $8705) And ((Old = 0) Or (((F16 Shr K) And 1) <> 0)) Then
      TryAdd(G_FAN, K_FAN, R_F16, H, $0D + K, $18 + K, 0, 0, 'Ventilateur ' + IStr(K + 1), Sh + ' ' + RegH($0D + K))
    Else
    Begin
      Case K Of
        0 : Sc := 1 Shl (Dv And 7);
        1 : Sc := 1 Shl ((Dv Shr 3) And 7);
      Else
        If (Dv And $40) <> 0 Then Sc := 8 Else Sc := 2;
      End;
      TryAdd(G_FAN, K_FAN, R_F8, H, $0D + K, Sc, 0, 0, 'Ventilateur ' + IStr(K + 1), Sh + ' ' + RegH($0D + K));
    End;
  End;
End;

Procedure AddWb(H : LongInt);
Const
  NctT : Array[0..5] Of String[8] = ('SYSTIN', 'CPUTIN', 'AUXTIN0', 'AUXTIN1', 'AUXTIN2', 'AUXTIN3');
  NctF : Array[0..4] Of String[8] = ('SYSFAN', 'CPUFAN', 'AUXFAN0', 'AUXFAN1', 'AUXFAN2');
  OldR : Array[0..8] Of LongInt = ($20, $21, $22, $23, $24, $25, $26, $550, $551);
Var K, Reg, Sc, Nom, Lsb, D1, D2, D3, Dv : LongInt; Nm, Sh : String; Cls : LongInt;
Begin
  Cls := HwCls[H]; Sh := HwShort[H];
  If Cls = C_HF Then Lsb := 1600 Else Lsb := 800;
  { temperatures }
  If Cls = C_NCT Then
  Begin
    For K := 0 To 5 Do
      TryAdd(G_MB, K_TEMP, R_T8, H, $490 + K, 0, 0, 0, NctT[K], Sh + ' ' + RegH($490 + K));
  End
  Else
  Begin
    TryAdd(G_MB, K_TEMP, R_T8, H, $27, 0, 0, 0, 'SYSTIN (syst'#138'me)', Sh + ' 27h');
    TryAdd(G_MB, K_TEMP, R_T9, H, $150, 0, 0, 0, 'CPUTIN (processeur)', Sh + ' 150h');
    TryAdd(G_MB, K_TEMP, R_T9, H, $250, 0, 0, 0, 'AUXTIN (auxiliaire)', Sh + ' 250h');
  End;
  { tensions }
  For K := 0 To 8 Do
  Begin
    If Cls = C_NCT Then Reg := $480 + K Else Reg := OldR[K];
    Sc := Lsb; Nom := -4100; Nm := 'Entr'#130'e in' + IStr(K) + ' (brute)';
    If K = 0 Then Begin Nm := 'Vcore (in0)'; Nom := -2000; End;
    If Cls <> C_HF Then
      Case K Of
        2 : Begin Sc := Lsb * 2; Nm := 'AVCC +3,3 V (in2)'; Nom := 3300; End;
        3 : Begin Sc := Lsb * 2; Nm := '3VCC +3,3 V (in3)'; Nom := 3300; End;
        7 : Begin Sc := Lsb * 2; Nm := '3VSB de veille (in7)'; Nom := 3300; End;
        8 : Begin Sc := Lsb * 2; Nm := 'VBAT pile (in8)'; Nom := 3000; End;
      End
    Else If K = 8 Then Begin Nm := 'VBAT pile (in8)'; Nom := 3000; End;
    TryAdd(G_VOLT, K_VOLT, R_V8, H, Reg, Sc, 0, Nom, Nm, Sh + ' ' + RegH(Reg));
  End;
  { ventilateurs }
  If Cls = C_NCT Then
  Begin
    For K := 0 To 4 Do
      TryAdd(G_FAN, K_FAN, R_FRPM, H, $4C0 + K * 2, 0, 0, 0, NctF[K], Sh + ' ' + RegH($4C0 + K * 2));
  End
  Else If (Cls = C_HF) Or (Cls = C_EHF) Then
  Begin
    D1 := HwRd(H, $47); D2 := HwRd(H, $4B); D3 := HwRd(H, $5D);
    For K := 0 To 2 Do
    Begin
      Case K Of
        0 : Dv := ((D1 Shr 4) And 3) Or ((D3 Shr 3) And 4);
        1 : Dv := ((D1 Shr 6) And 3) Or ((D3 Shr 4) And 4);
      Else
        Dv := ((D2 Shr 6) And 3) Or ((D3 Shr 5) And 4);
      End;
      Case K Of
        0 : Nm := 'SYSFAN';
        1 : Nm := 'CPUFAN';
      Else
        Nm := 'AUXFAN';
      End;
      TryAdd(G_FAN, K_FAN, R_F8, H, $28 + K, 1 Shl Dv, 0, 0, Nm, Sh + ' ' + RegH($28 + K));
    End;
  End
  Else LogAdd(HwName[H] + ' : ventilateurs non lus (registres propres '#133' cette puce)');
End;

Procedure AddFin(H : LongInt);
Var K, Sc, Nom : LongInt; Nm, Sh : String;
Begin
  Sh := HwShort[H];
  For K := 0 To 2 Do
    TryAdd(G_MB, K_TEMP, R_T8, H, $72 + K * 2, 0, 0, 0, 'Sonde ' + IStr(K + 1) + ' (' + RegH($72 + K * 2) + ')',
           Sh + ' ' + RegH($72 + K * 2));
  For K := 0 To 8 Do
  Begin
    Sc := 800; Nom := -4100; Nm := 'Entr'#130'e in' + IStr(K) + ' (brute)';
    Case K Of
      0 : Begin Sc := 1600; Nm := '+3,3 V (in0)'; Nom := 3300; End;
      1 : Begin Nm := 'Vcore (in1)'; Nom := -2000; End;
      7 : Begin Sc := 1600; Nm := '+3,3 V de veille (in7)'; Nom := 3300; End;
      8 : Begin Sc := 1600; Nm := 'VBAT pile (in8)'; Nom := 3000; End;
    End;
    TryAdd(G_VOLT, K_VOLT, R_V8, H, $20 + K, Sc, 0, Nom, Nm, Sh + ' ' + RegH($20 + K));
  End;
  For K := 0 To 3 Do
    TryAdd(G_FAN, K_FAN, R_FFIN, H, $A0 + K * 16, 0, 0, 0, 'Ventilateur ' + IStr(K + 1), Sh + ' ' + RegH($A0 + K * 16));
End;

{ cherche une puce au port d'index P (2Eh ou 4Eh) }
Procedure DetSio(P : LongInt);
Var Id, Ven, Act, B, Cls, H : LongInt; Nm : String; Done : Boolean;
Begin
  Done := False;
  { 1. ITE : 87h 01h 55h 55h (55h AAh au port 4Eh) }
  PortOut(P, $87); PortOut(P, $01); PortOut(P, $55);
  If P = $4E Then PortOut(P, $AA) Else PortOut(P, $55);
  Id := (SioIn(P, $20) Shl 8) Or SioIn(P, $21);
  If (((Id Shr 8) = $87) Or ((Id Shr 8) = $86)) And (Id <> $8787) And (Id <> $8686) Then
  Begin
    SioOut(P, $07, $04);
    Act := SioIn(P, $30);
    B := ((SioIn(P, $60) Shl 8) Or SioIn(P, $61)) And $FFF8;
    SioOut(P, $02, $02);          { sortie du mode de configuration }
    Done := True;
    Nm := 'ITE IT' + Hex4(Id);
    If (Act And 1) = 0 Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', moniteur d'#130'sactiv'#130' (non touch'#130')')
    Else If (B = 0) Or (B = $FFF8) Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', adresse du moniteur invalide')
    Else
    Begin
      LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', moniteur '#133' ' + Hex4(B) + 'h');
      H := NHw;
      HwAdd(HK_ITE, 0, Id, B, P, Nm + ' (' + Hex4(B) + 'h)', 'IT' + Hex4(Id));
      If NHw > H Then AddIte(H);
    End;
  End
  Else PortOut(P, $AA);           { 55h a pu ouvrir une puce SMSC : la refermer }
  If Done Then Exit;
  { 2. Winbond, Nuvoton, Fintek : 87h 87h ... AAh }
  PortOut(P, $87); PortOut(P, $87);
  Id := (SioIn(P, $20) Shl 8) Or SioIn(P, $21);
  Ven := (SioIn(P, $23) Shl 8) Or SioIn(P, $24);
  If Ven = $1934 Then
  Begin
    SioOut(P, $07, $04);
    Act := SioIn(P, $30);
    B := ((SioIn(P, $60) Shl 8) Or SioIn(P, $61)) And $FFF8;
    PortOut(P, $AA);
    Nm := 'Fintek ' + Hex4(Id);
    If (Act And 1) = 0 Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', moniteur d'#130'sactiv'#130' (non touch'#130')')
    Else If (B = 0) Or (B = $FFF8) Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', adresse du moniteur invalide')
    Else
    Begin
      LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', moniteur '#133' ' + Hex4(B) + 'h');
      H := NHw;
      HwAdd(HK_FIN, 0, Id, B, P, Nm + ' (' + Hex4(B) + 'h)', 'F' + Hex4(Id));
      If NHw > H Then AddFin(H);
    End;
    Exit;
  End;
  Nm := WbName(Id, Cls);
  If Nm = '' Then
  Begin
    PortOut(P, $AA);
    If (Id = $FFFF) Or (Id = 0) Then LogAdd('Super I/O ' + Hex2(P) + 'h : rien')
    Else LogAdd('Super I/O ' + Hex2(P) + 'h : puce inconnue (identifiant ' + Hex4(Id) + 'h)');
    Exit;
  End;
  SioOut(P, $07, $0B);
  Act := SioIn(P, $30);
  B := ((SioIn(P, $60) Shl 8) Or SioIn(P, $61)) And $FFF8;
  PortOut(P, $AA);
  If Cls = 0 Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ' (registres non pris en charge)')
  Else If (Act And 1) = 0 Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', moniteur d'#130'sactiv'#130' (non touch'#130')')
  Else If (B = 0) Or (B = $FFF8) Then LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', adresse du moniteur invalide')
  Else
  Begin
    LogAdd('Super I/O ' + Hex2(P) + 'h : ' + Nm + ', moniteur '#133' ' + Hex4(B) + 'h');
    H := NHw;
    HwAdd(HK_WB, Cls, Id, B, P, Nm + ' (' + Hex4(B) + 'h)', Nm);
    If NHw > H Then AddWb(H);
  End;
End;

Procedure Detect;
Begin
  NS := 0; NHw := 0; NLog := 0; NRead := 0; ReadTime := '';
  DetCpu;
  DetSio($2E);
  DetSio($4E);
  HwBank0;
End;

{ valeurs simulees (mode demonstration) : Rd = R_DEMO, P1 = centre, P2 = ecart }
Procedure DemoAdd(G, K, Base, Amp, Nom : LongInt; Nm : String);
Begin
  AddSens(G, K, R_DEMO, 0, Base, Amp, Base, Nom, Nm, 'simul'#130);
End;

Procedure DemoSetup;
Begin
  NS := 0; NHw := 0; NLog := 0; NRead := 0; ReadTime := '';
  HasId := True; Hyper := False; IsIntel := False; IsAmd := False;
  Vendor := 'simul'#130; Brand := 'Processeur simul'#130' (d'#130'monstration)'; HvSig := '';
  Fam := 0; Mdl := 0; Stp := 0;
  LogAdd('D'#130'monstration : valeurs simul'#130'es, aucune lecture du mat'#130'riel');
  DemoAdd(G_CPU, K_TEMP, 450, 80, 0, 'Coeur 0');
  DemoAdd(G_CPU, K_TEMP, 470, 80, 0, 'Coeur 1');
  DemoAdd(G_CPU, K_TEMP, 440, 80, 0, 'Coeur 2');
  DemoAdd(G_CPU, K_TEMP, 460, 80, 0, 'Coeur 3');
  DemoAdd(G_CPU, K_TEMP, 490, 70, 0, 'Paquet (le plus chaud)');
  DemoAdd(G_MB, K_TEMP, 340, 20, 0, 'SYSTIN (syst'#138'me)');
  DemoAdd(G_MB, K_TEMP, 410, 40, 0, 'CPUTIN (processeur)');
  DemoAdd(G_MB, K_TEMP, 300, 15, 0, 'AUXTIN (auxiliaire)');
  DemoAdd(G_VOLT, K_VOLT, 1200, 40, -2000, 'Vcore (in0)');
  DemoAdd(G_VOLT, K_VOLT, 3312, 16, 3300, '+3,3 V');
  DemoAdd(G_VOLT, K_VOLT, 5026, 30, 5000, '+5 V');
  DemoAdd(G_VOLT, K_VOLT, 12096, 60, 12000, '+12 V');
  DemoAdd(G_VOLT, K_VOLT, 3296, 16, 3300, '+3,3 V de veille');
  DemoAdd(G_VOLT, K_VOLT, 3168, 4, 3000, 'VBAT pile');
  DemoAdd(G_FAN, K_FAN, 1250, 60, 0, 'Ventilateur du processeur');
  DemoAdd(G_FAN, K_FAN, 870, 40, 0, 'Ventilateur du bo'#140'tier');
End;

{ ==================================================================== }
{ Mise en forme                                                         }
{ ==================================================================== }

{ dixiemes -> "45,0" }
Function D10(V : LongInt) : String;
Var A : LongInt; S : String;
Begin
  A := Abs(V);
  S := IStr(A Div 10) + ',' + IStr(A Mod 10);
  If V < 0 Then S := '-' + S;
  D10 := S;
End;

{ dixiemes de degre Celsius -> unite choisie (dixiemes) }
Function TUnit(V : LongInt) : LongInt;
Begin
  If Fahr Then TUnit := (V * 9) Div 5 + 320 Else TUnit := V;
End;

Function TSuf : String;
Begin
  If Fahr Then TSuf := #248'F' Else TSuf := #248'C';
End;

Function FmtVal(I, V : LongInt) : String;
Var S : String;
Begin
  If V = NA Then
  Begin
    FmtVal := '---';
    Exit;
  End;
  Case Sn[I].Kind Of
    K_TEMP : FmtVal := D10(TUnit(V)) + ' ' + TSuf;
    K_VOLT :
      Begin
        S := IStr(V Mod 1000);
        While Length(S) < 3 Do S := '0' + S;
        FmtVal := IStr(V Div 1000) + ',' + S + ' V';
      End;
  Else
    FmtVal := IStr(V) + ' tr/min';
  End;
End;

{ valeur sans unite (axes du graphique) }
Function FmtAxis(I, V : LongInt) : String;
Var S : String;
Begin
  Case Sn[I].Kind Of
    K_TEMP : FmtAxis := D10(TUnit(V));
    K_VOLT :
      Begin
        S := IStr((V Mod 1000) Div 10);
        If Length(S) < 2 Then S := '0' + S;
        FmtAxis := IStr(V Div 1000) + ',' + S;
      End;
  Else
    FmtAxis := IStr(V);
  End;
End;

Function CpuLine : String;
Begin
  If DemoOn Then CpuLine := 'Processeur simul'#130' (d'#130'monstration)'
  Else If Brand <> '' Then CpuLine := Brand
  Else If Vendor <> '' Then CpuLine := Vendor + ', famille ' + Hex2(Fam) + 'h, mod'#138'le ' + Hex2(Mdl) + 'h'
  Else CpuLine := 'Processeur sans CPUID';
End;

Function HwLine : String;
Var S : String; H : LongInt;
Begin
  S := '';
  If DemoOn Then S := 'Puce de surveillance simul'#130'e'
  Else
  Begin
    For H := 0 To NHw - 1 Do
    Begin
      If S <> '' Then S := S + ', ';
      S := S + HwName[H];
    End;
    If S = '' Then S := 'Aucune puce de surveillance (Super I/O)'
    Else S := 'Puce : ' + S;
    If Hyper Then S := S + ' - machine virtuelle : ' + HvFriendly;
  End;
  HwLine := S;
End;

Procedure RepAdd(S : String);
Begin
  If NRep < MaxRep Then
  Begin
    RepL[NRep] := Copy(S, 1, 100);
    Inc(NRep);
  End;
End;

Function GrpCount(G : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To NS - 1 Do If Sn[I].Grp = G Then Inc(N);
  GrpCount := N;
End;

Function HasRaw : Boolean;
Var I : LongInt;
Begin
  HasRaw := False;
  For I := 0 To NS - 1 Do
    If (Sn[I].Kind = K_VOLT) And (Sn[I].Nom = -4100) Then HasRaw := True;
End;

{ rapport complet (fichier, /TEST) ; sans MinMax (une seule lecture, en
  ligne de commande) : colonnes Actuel et Source seulement }
Procedure BuildReport(MinMax : Boolean);
Var G, I, K : LongInt; S : String;
Begin
  NRep := 0;
  S := 'Temp'#130'rature et voltage - OS2-Zero';
  RepAdd(RPad(S, 60) + LPad(ReadTime, 19));
  If DemoOn Then RepAdd('*** D'#144'MONSTRATION : valeurs SIMUL'#144'ES, aucune lecture du mat'#130'riel ***');
  RepAdd('Processeur : ' + CpuLine);
  If (Not DemoOn) And (Vendor <> '') Then
  Begin
    S := '             ' + Vendor + ', famille ' + Hex2(Fam) + 'h, mod'#138'le ' + Hex2(Mdl) + 'h, r'#130'vision ' + IStr(Stp);
    If IsIntel And (GrpCount(G_CPU) > 0) Then
    Begin
      If TjFound Then S := S + ', TjMax ' + IStr(TjMax) + ' '#248'C'
      Else S := S + ', TjMax suppos'#130'e 100 '#248'C';
    End;
    RepAdd(S);
  End;
  If Hyper Then RepAdd('Machine virtuelle : ' + HvFriendly);
  For K := 0 To NHw - 1 Do
    RepAdd('Puce de surveillance : ' + HwName[K] + ', port de configuration ' + Hex2(HwPort[K]) + 'h');
  RepAdd('');
  If NS = 0 Then
  Begin
    RepAdd('Aucun capteur de temp'#130'rature accessible sur cette machine (machine virtuelle ?)');
    RepAdd('');
    RepAdd('Ce qui a '#130't'#130' examin'#130' :');
    For K := 0 To NLog - 1 Do RepAdd('  ' + LogL[K]);
    RepAdd('');
    RepAdd('CAPTEURS /DEMO montre des valeurs simul'#130'es (dans la fen'#136'tre :');
    RepAdd('Affichage -> D'#130'monstration).');
    Exit;
  End;
  If MinMax Then
    RepAdd('  ' + RPad('Capteur', 26) + LPad('Actuel', 12) + LPad('Minimum', 12) + LPad('Maximum', 12) + '  Source')
  Else RepAdd('  ' + RPad('Capteur', 30) + LPad('Actuel', 14) + '    Source');
  For G := 0 To NGrp - 1 Do
    If GrpCount(G) > 0 Then
    Begin
      RepAdd('[' + GrpName[G] + ']');
      For I := 0 To NS - 1 Do
        If Sn[I].Grp = G Then
        Begin
          If MinMax Then
            RepAdd('  ' + RPad(Cut(Sn[I].Name, 26), 26) + LPad(FmtVal(I, Sn[I].Cur), 12) + LPad(FmtVal(I, Sn[I].Mn), 12) +
                   LPad(FmtVal(I, Sn[I].Mx), 12) + '  ' + Cut(Sn[I].Src, 13))
          Else
            RepAdd('  ' + RPad(Cut(Sn[I].Name, 30), 30) + LPad(FmtVal(I, Sn[I].Cur), 14) + '    ' + Cut(Sn[I].Src, 29));
        End;
    End;
  If HasRaw Then
  Begin
    RepAdd('');
    RepAdd('Entr'#130'es "brutes" : tension mesur'#130'e '#133' la broche de la puce ; le diviseur propre '#133);
    RepAdd('la carte m'#138're (+5 V, +12 V...) n''est pas appliqu'#130'.');
  End;
End;

{ rapport compact sur deux colonnes (/BOUCLE) }
Procedure BuildCompact;
Var G, I, N : LongInt; S, T : String;
Begin
  NRep := 0;
  S := 'Temp'#130'rature et voltage';
  If DemoOn Then S := S + ' - D'#144'MONSTRATION (valeurs simul'#130'es)';
  RepAdd(RPad(S, 60) + LPad(ReadTime, 19));
  RepAdd(Cut(CpuLine, 79));
  If NS = 0 Then
  Begin
    RepAdd('');
    RepAdd('Aucun capteur de temp'#130'rature accessible sur cette machine (machine virtuelle ?)');
    Exit;
  End;
  For G := 0 To NGrp - 1 Do
    If GrpCount(G) > 0 Then
    Begin
      RepAdd('[' + GrpName[G] + ']');
      N := 0; S := '';
      For I := 0 To NS - 1 Do
        If Sn[I].Grp = G Then
        Begin
          T := '  ' + RPad(Cut(Sn[I].Name, 25), 25) + LPad(FmtVal(I, Sn[I].Cur), 12);
          If N = 0 Then S := T
          Else
          Begin
            RepAdd(RPad(S, 40) + T);
            S := '';
          End;
          N := 1 - N;
        End;
      If S <> '' Then RepAdd(S);
    End;
End;

{ C:\CAPTEURS.TXT }
Function SaveReport : LongInt;
Var F : Text; K, E : LongInt;
Begin
  BuildReport(True);
  Assign(F, 'C:\CAPTEURS.TXT');
  Rewrite(F);
  E := IOResult;
  If E <> 0 Then
  Begin
    SaveReport := E;
    Exit;
  End;
  For K := 0 To NRep - 1 Do WriteLn(F, RepL[K]);
  Close(F);
  SaveReport := IOResult;
End;

{ ==================================================================== }
{ Mode texte (invite de commandes)                                      }
{ ==================================================================== }

Function KeyHit : Boolean;
Var Key : Array[0..9] Of Byte;
Begin
  FillChar(Key, SizeOf(Key), 0);
  Dummy := KbdCharIn(LongInt(@Key), 1, 0);
  KeyHit := (Key[2] And $40) <> 0;
End;

Procedure TextMain;
Var K, T0, Last : LongInt; Cell : Array[0..1] Of Byte; Done : Boolean;
Begin
  If DemoOn Then DemoSetup Else Detect;
  ReadAll;
  If Not LoopMode Then
  Begin
    BuildReport(False);
    For K := 0 To NRep - 1 Do WriteLn(RepL[K]);
    Exit;
  End;
  Cell[0] := 32; Cell[1] := 7;
  Dummy := VioScrollUp(0, 0, $FFFF, $FFFF, $FFFF, LongInt(@Cell), 0);
  Done := False; Last := 0;
  While Not Done Do
  Begin
    BuildCompact;
    Dummy := VioSetCurPos(0, 0, 0);
    For K := 0 To NRep - 1 Do
      If K < 22 Then WriteLn(RPad(RepL[K], 79));
    WriteLn(RPad('', 79));
    { WriteLn : une ligne sans fin resterait dans le tampon de la sortie
      et s'ecrirait apres le retour du curseur en haut de l'ecran }
    WriteLn(RPad('Lecture ' + IStr(NRead) + ' - une touche pour terminer', 79));
    If NRep > Last Then Last := NRep;
    T0 := MsNow;
    While (Not Done) And (MsNow - T0 < 1000) Do
    Begin
      If KeyHit Then Done := True
      Else Dummy := DosSleep(50);
    End;
    If Not Done Then ReadAll;
  End;
  WriteLn;
End;

{ ==================================================================== }
{ Dessin (image en memoire)                                             }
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

Procedure TxtB(X, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(X, Y, S, C);
  Txt(X + 1, Y, S, C);
End;

{ texte aligne a droite sur la colonne XR }
Procedure TxtR(XR, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(XR - Length(S) * 8, Y, S, C);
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

Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String);
Begin
  Box(X1, Y1, X2, Y2, cGray);
  Raised(X1, Y1, X2, Y2);
  TxtC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 8, S, cBlack);
End;

Procedure ScrollBar(X, Y1, Y2, Top, Vis, Tot : LongInt);
Var H, P, L : LongInt;
Begin
  Box(X, Y1, X + 15, Y2, cGray);
  Button(X, Y1, X + 15, Y1 + 15, #30);
  Button(X, Y2 - 15, X + 15, Y2, #31);
  L := Y2 - Y1 - 32;
  If Tot > Vis Then
  Begin
    H := (L * Vis) Div Tot;
    If H < 10 Then H := 10;
    P := ((L - H) * Top) Div (Tot - Vis);
    Raised(X, Y1 + 16 + P, X + 15, Y1 + 16 + P + H);
  End;
End;

{ petit thermometre (en-tete) : X, Y coin haut gauche, 14 x 34 }
Procedure Thermo(X, Y : LongInt);
Begin
  Box(X + 4, Y, X + 9, Y + 24, cWhite);
  Frame(X + 3, Y, X + 10, Y + 25, cBlack);
  Box(X + 6, Y + 9, X + 7, Y + 26, cRed);
  Box(X + 2, Y + 25, X + 11, Y + 32, cRed);
  Box(X + 3, Y + 24, X + 10, Y + 33, cRed);
  Box(X + 1, Y + 26, X + 12, Y + 31, cRed);
  HLine(X + 3, X + 10, Y + 34, cBlack);
  VLine(X, Y + 26, Y + 31, cBlack);
  VLine(X + 13, Y + 26, Y + 31, cBlack);
  Pix(X + 4, Y + 27, cWhite); Pix(X + 4, Y + 28, cWhite);
  HLine(X + 11, X + 12, Y + 6, cBlack); HLine(X + 11, X + 12, Y + 12, cBlack);
  HLine(X + 11, X + 12, Y + 18, cBlack);
End;

{ ==================================================================== }
{ Fenetre : liste, graphique, barre d'etat                              }
{ ==================================================================== }

Procedure BuildRows;
Var G, I : LongInt;
Begin
  NRows := 0;
  For G := 0 To NGrp - 1 Do
    If GrpCount(G) > 0 Then
    Begin
      If NRows < MaxRows Then Begin Rows[NRows] := -(G + 1); Inc(NRows); End;
      For I := 0 To NS - 1 Do
        If (Sn[I].Grp = G) And (NRows < MaxRows) Then
        Begin
          Rows[NRows] := I;
          Inc(NRows);
        End;
    End;
  If (Sel < 0) Or (Sel >= NS) Then
  Begin
    Sel := -1;
    If NS > 0 Then Sel := Rows[1];
  End;
  If TopRow > NRows - NVis Then TopRow := NRows - NVis;
  If TopRow < 0 Then TopRow := 0;
End;

Function RowOf(I : LongInt) : LongInt;
Var R : LongInt;
Begin
  RowOf := -1;
  For R := 0 To NRows - 1 Do
    If Rows[R] = I Then
    Begin
      RowOf := R;
      Exit;
    End;
End;

Procedure EnsureVisible;
Var R : LongInt;
Begin
  R := RowOf(Sel);
  If R < 0 Then Exit;
  If (R = 1) Or ((R > 0) And (Rows[R - 1] < 0) And (R - 1 < TopRow)) Then R := R - 1;
  If R < TopRow Then TopRow := R;
  If RowOf(Sel) >= TopRow + NVis Then TopRow := RowOf(Sel) - NVis + 1;
  If TopRow < 0 Then TopRow := 0;
End;

{ jauge : proportion (sur 1000) et couleur }
Procedure GaugeOf(I, V : LongInt; Var P, C : LongInt);
Var D, Nm : LongInt;
Begin
  P := 0; C := cGreen;
  Case Sn[I].Kind Of
    K_TEMP :
      Begin
        P := (V * 1000) Div 1100;
        If V < 600 Then C := cGreen Else If V < 800 Then C := cYellow Else C := cRed;
      End;
    K_VOLT :
      Begin
        Nm := Sn[I].Nom;
        If Nm > 0 Then
        Begin
          P := (V * 800) Div Nm;
          D := (Abs(V - Nm) * 1000) Div Nm;
          If D <= 50 Then C := cGreen Else If D <= 100 Then C := cYellow Else C := cRed;
        End
        Else
        Begin
          If Nm = 0 Then Nm := -4100;
          P := (V * 1000) Div (-Nm);
          C := cCyan;
        End;
      End;
  Else
    Begin
      P := (V * 1000) Div 3000;
      C := cCyan;
    End;
  End;
  If P < 0 Then P := 0;
  If P > 1000 Then P := 1000;
End;

Procedure DrawHeader;
Var S : String;
Begin
  Box(TbX1, HdY1, TbX2, HdY2, cGray);
  Sunken(TbX1, HdY1, TbX2, HdY2);
  Thermo(TbX1 + 8, HdY1 + 4);
  TxtB(TbX1 + 34, HdY1 + 4, Cut(CpuLine, 70), cBlack);
  S := HwLine;
  If DemoOn Then Txt(TbX1 + 34, HdY1 + 22, Cut(S, 72), cRed)
  Else Txt(TbX1 + 34, HdY1 + 22, Cut(S, 72), cDBlue);
End;

Procedure DrawEmpty;
Var Y, K : LongInt;
Begin
  Y := TbY1 + 12;
  TxtB(TbX1 + 16, Y, 'Aucun capteur de temp'#130'rature accessible sur cette machine', cDRed);
  TxtB(TbX1 + 16, Y + 16, '(machine virtuelle ?).', cDRed);
  Y := Y + 42;
  Txt(TbX1 + 16, Y, 'Ce qui a '#130't'#130' examin'#130' :', cBlack);
  Y := Y + 18;
  K := 0;
  While (K < NLog) And (Y < TbY2 - 40) Do
  Begin
    Txt(TbX1 + 28, Y, Cut(LogL[K], 70), cDBlue);
    Y := Y + 16;
    Inc(K);
  End;
  Txt(TbX1 + 16, TbY2 - 26, 'Affichage -> D'#130'monstration montre des valeurs simul'#130'es.', cBlack);
End;

Procedure DrawTable;
Var R, Y, I, Fg, P, C, W, G : LongInt;
Begin
  Box(TbX1, TbY1, TbX2, TbY2, cWhite);
  Sunken(TbX1, TbY1, TbX2, TbY2);
  Edge(TbX1 + 1, TbY1 + 1, TbX2 - 1, TbY2 - 1, cBlack, cGray);
  If NS = 0 Then
  Begin
    DrawEmpty;
    Exit;
  End;
  { en-tetes des colonnes }
  Box(TbX1 + 2, TbY1 + 2, TbX2 - 2, TbY1 + 17, cGray);
  Raised(TbX1 + 2, TbY1 + 2, ColCur - 80, TbY1 + 17);
  Raised(ColCur - 79, TbY1 + 2, ColMin - 80, TbY1 + 17);
  Raised(ColMin - 79, TbY1 + 2, ColMax - 80, TbY1 + 17);
  Raised(ColMax - 79, TbY1 + 2, ColBar - 4, TbY1 + 17);
  Raised(ColBar - 3, TbY1 + 2, TbX2 - 2, TbY1 + 17);
  Txt(ColNm, TbY1 + 2, 'Capteur', cBlack);
  TxtR(ColCur, TbY1 + 2, 'Actuel', cBlack);
  TxtR(ColMin, TbY1 + 2, 'Minimum', cBlack);
  TxtR(ColMax, TbY1 + 2, 'Maximum', cBlack);
  Txt(ColBar + 2, TbY1 + 2, 'Niveau', cBlack);
  For R := TopRow To TopRow + NVis - 1 Do
    If R < NRows Then
    Begin
      Y := RowY0 + (R - TopRow) * RowH;
      I := Rows[R];
      If I < 0 Then
      Begin
        G := -I - 1;
        TxtB(ColNm - 4, Y, GrpName[G], cDBlue);
        HLine(ColNm - 4 + Length(GrpName[G]) * 8 + 8, SbX - 6, Y + 8, cGray);
      End
      Else
      Begin
        Fg := cBlack;
        If I = Sel Then
        Begin
          Box(TbX1 + 3, Y, SbX - 3, Y + RowH - 1, cDBlue);
          Fg := cWhite;
        End;
        Txt(ColNm + 12, Y, Cut(Sn[I].Name, 28), Fg);
        TxtR(ColCur, Y, FmtVal(I, Sn[I].Cur), Fg);
        TxtR(ColMin, Y, FmtVal(I, Sn[I].Mn), Fg);
        TxtR(ColMax, Y, FmtVal(I, Sn[I].Mx), Fg);
        Box(ColBar, Y + 3, ColBar + BarW, Y + 12, cWhite);
        Sunken(ColBar, Y + 3, ColBar + BarW, Y + 12);
        If Sn[I].Cur <> NA Then
        Begin
          GaugeOf(I, Sn[I].Cur, P, C);
          W := ((BarW - 2) * P) Div 1000;
          If W > 0 Then Box(ColBar + 1, Y + 4, ColBar + W, Y + 11, C);
        End;
      End;
    End;
  If NRows > NVis Then ScrollBar(SbX, RowY0, TbY2 - 3, TopRow, NVis, NRows);
End;

Procedure DrawGraph;
Var K, N, V, Mn, Mx, X, Y, Px, Py, C, Span : LongInt; Ok : Boolean;
Begin
  If (Sel < 0) Or (Sel >= NS) Then
  Begin
    Group(TbX1, GrY1, TbX2, GrY2, 'Historique');
    TxtC((TbX1 + TbX2) Div 2, GrY1 + 36, 'Rien '#133' tracer', cDGray);
    Exit;
  End;
  Group(TbX1, GrY1, TbX2, GrY2, 'Historique : ' + Cut(Sn[Sel].Name, 30) + ' (5 derni'#138'res minutes)');
  Box(GpX1, GpY1, GpX2, GpY2, cWhite);
  Sunken(GpX1 - 1, GpY1 - 1, GpX2 + 1, GpY2 + 1);
  N := Sn[Sel].HCnt;
  { bornes (unite d'affichage) }
  Mn := 0; Mx := 0; Ok := False;
  For K := 0 To N - 1 Do
  Begin
    V := Sn[Sel].Hist[(Sn[Sel].HPos - 1 - K + HistN * 2) Mod HistN];
    If V <> NA Then
    Begin
      If Sn[Sel].Kind = K_TEMP Then V := TUnit(V);
      If Not Ok Then Begin Mn := V; Mx := V; Ok := True; End;
      If V < Mn Then Mn := V;
      If V > Mx Then Mx := V;
    End;
  End;
  If Not Ok Then
  Begin
    TxtC((GpX1 + GpX2) Div 2, (GpY1 + GpY2) Div 2 - 8, 'Pas encore de lecture valide', cDGray);
    Exit;
  End;
  { marge : au moins 2 degres, 20 mV ou 50 tr/min }
  Case Sn[Sel].Kind Of
    K_TEMP : Span := 20;
    K_VOLT : Span := 20;
  Else
    Span := 50;
  End;
  If Mx - Mn < Span Then
  Begin
    Mn := Mn - (Span - (Mx - Mn)) Div 2;
    Mx := Mn + Span;
  End;
  Mn := Mn - (Mx - Mn) Div 10;
  Mx := Mx + (Mx - Mn) Div 10;
  If Mx = Mn Then Mx := Mn + 1;
  { grille et echelle }
  For K := 0 To 2 Do
  Begin
    Y := GpY2 - ((GpY2 - GpY1) * K) Div 2;
    If K = 1 Then HLine(GpX1, GpX2, Y, cGray);
    V := Mn + ((Mx - Mn) * K) Div 2;
    If Sn[Sel].Kind = K_TEMP Then TxtR(GpX1 - 4, Y - 8, D10(V), cBlack)
    Else If Sn[Sel].Kind = K_VOLT Then TxtR(GpX1 - 4, Y - 8, FmtAxis(Sel, V), cBlack)
    Else TxtR(GpX1 - 4, Y - 8, IStr(V), cBlack);
  End;
  For K := 1 To 4 Do VLine(GpX1 + ((GpX2 - GpX1) * K) Div 5, GpY1, GpY2, cGray);
  Case Sn[Sel].Kind Of
    K_TEMP : C := cRed;
    K_VOLT : C := cDBlue;
  Else
    C := cDGreen;
  End;
  { courbe : la lecture la plus recente a droite }
  Px := -1; Py := 0;
  For K := N - 1 DownTo 0 Do
  Begin
    V := Sn[Sel].Hist[(Sn[Sel].HPos - 1 - K + HistN * 2) Mod HistN];
    X := GpX2 - ((GpX2 - GpX1) * K) Div (HistN - 1);
    If V = NA Then Px := -1
    Else
    Begin
      If Sn[Sel].Kind = K_TEMP Then V := TUnit(V);
      Y := GpY2 - ((GpY2 - GpY1) * (V - Mn)) Div (Mx - Mn);
      If Px >= 0 Then
      Begin
        Line(Px, Py, X, Y, C);
        Line(Px, Py - 1, X, Y - 1, C);
      End
      Else Pix(X, Y, C);
      Px := X; Py := Y;
    End;
  End;
End;

Procedure DrawStatus;
Var S : String;
Begin
  Box(TbX1, StY1, TbX2, StY2, cGray);
  Sunken(TbX1, StY1, TbX2, StY2);
  If DemoOn Then
  Begin
    TxtB(TbX1 + 6, StY1 + 1, 'D'#144'MONSTRATION : valeurs simul'#130'es', cRed);
    S := ' - lecture ' + IStr(NRead) + ', toutes les 2 s - ' + TSuf;
    Txt(TbX1 + 6 + 34 * 8, StY1 + 1, S, cBlack);
  End
  Else If NS = 0 Then Txt(TbX1 + 6, StY1 + 1, 'Aucun capteur - ' + IStr(NLog) + ' ligne(s) au journal de la d'#130'tection', cBlack)
  Else
  Begin
    S := IStr(NS) + ' capteur(s) - lecture ' + IStr(NRead) + ' (' + Copy(ReadTime, 12, 8) + '), toutes les 2 s - ' + TSuf;
    Txt(TbX1 + 6, StY1 + 1, S, cBlack);
  End;
End;

Procedure RenderAll;
Begin
  Box(0, 0, BW - 1, BH - 1, cGray);
  BuildRows;
  DrawHeader;
  DrawTable;
  If NS > 0 Then DrawGraph
  Else
  Begin
    Group(TbX1, GrY1, TbX2, GrY2, 'Historique');
    TxtC((TbX1 + TbX2) Div 2, GrY1 + 36, 'Rien '#133' tracer', cDGray);
  End;
  DrawStatus;
End;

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

{ recopie des seules bandes de 16 lignes qui ont change }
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
  BlitRect(Hps, 0, 0, BW - 1, BH - 1);
  Move(Fb, Prev, SizeOf(Fb));
  PrevOk := True;
  Dummy := WinEndPaint(Hps);
End;

Procedure Update;
Begin
  If MainCl = 0 Then Exit;
  RenderAll;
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
Begin
  MenuCheck(cmCels, Not Fahr);
  MenuCheck(cmFahr, Fahr);
  MenuCheck(cmDemo, DemoOn);
End;

Procedure StartTimers;
Begin
  If Not TimersOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_READ, 2000);
    TimersOn := True;
  End;
End;

Procedure StopTimers;
Begin
  If TimersOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_READ);
    TimersOn := False;
  End;
End;

{ boite de message : la minuterie est arretee tant qu'elle est ouverte }
Procedure ShowBox(Cap : String; Fl : LongInt);
Var Was : Boolean;
Begin
  Was := TimersOn;
  StopTimers;
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z(Cap), 0, Fl Or MB_MOVEABLE);
  If Was Then StartTimers;
End;

Procedure SetTitle;
Begin
  If MainFr = 0 Then Exit;
  If DemoOn Then Dummy := WinSetWindowText(MainFr, Z('Temp'#130'rature et voltage - D'#130'monstration (valeurs simul'#130'es)'))
  Else Dummy := WinSetWindowText(MainFr, Z('Temp'#130'rature et voltage'));
End;

Procedure SetDemo(On : Boolean);
Begin
  DemoOn := On;
  Sel := -1; TopRow := 0;
  If On Then DemoSetup Else Detect;
  ReadAll;
  SetTitle;
  SyncMenu;
  Update;
End;

Procedure DoSave;
Var E : LongInt;
Begin
  E := SaveReport;
  BigLen := 0;
  If E = 0 Then
  Begin
    BigAdd('Le rapport a '#130't'#130' enregistr'#130' dans C:\CAPTEURS.TXT');
    BigAdd(#10'(' + IStr(NRep) + ' lignes).');
    ShowBox('Enregistrer le rapport', MB_OK Or MB_ICONINFO);
  End
  Else
  Begin
    BigAdd('Impossible d'''#130'crire C:\CAPTEURS.TXT (erreur ' + IStr(E) + ').');
    ShowBox('Enregistrer le rapport', MB_OK Or MB_ICONEXCLAMATION);
  End;
End;

Procedure ShowLog;
Var K : LongInt;
Begin
  BigLen := 0;
  BigAdd('D'#130'tection des capteurs :'#10#10);
  For K := 0 To NLog - 1 Do BigAdd(LogL[K] + #10);
  If NS > 0 Then BigAdd(#10 + IStr(NS) + ' capteur(s) retenu(s).');
  ShowBox('Journal de la d'#130'tection', MB_OK Or MB_ICONINFO);
End;

Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('Temp'#130'rature et voltage lit les capteurs du mat'#130'riel :'#10#10);
  BigAdd('- Intel : capteur num'#130'rique du coeur et du paquet'#10);
  BigAdd('  (MSR 19Ch et 1B1h, TjMax du MSR 1A2h), tension'#10'  du coeur (MSR 198h) ;'#10);
  BigAdd('- AMD : Tctl (K10 : PCI 00:18.3, Zen : SMN) et CCD ;'#10);
  BigAdd('- carte m'#138're : puces Super I/O ITE IT87xx, Winbond,'#10);
  BigAdd('  Nuvoton NCT67xx et Fintek (temp'#130'ratures, tensions,'#10'  ventilateurs).'#10#10);
  BigAdd('Fl'#138'ches : choisir un capteur (historique en bas).'#10);
  BigAdd('F5 : actualiser. Lecture toutes les 2 secondes.'#10#10);
  BigAdd('En ligne de commande : CAPTEURS [/F] [/BOUCLE]'#10);
  BigAdd('[/DEMO] (CAPTEURS /? pour l''aide).'#10#10);
  BigAdd('Dans une machine virtuelle, il n''y a en g'#130'n'#130'ral'#10);
  BigAdd('aucun capteur : Affichage -> D'#130'monstration montre'#10'des valeurs simul'#130'es.');
  ShowBox('Utilisation', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  BigLen := 0;
  BigAdd('Temp'#130'rature et voltage - OS2-Zero'#10#10);
  BigAdd('Temp'#130'ratures du processeur et de la carte m'#138're,'#10);
  BigAdd('tensions et ventilateurs, en fen'#136'tre ou en ligne'#10'de commande (CAPTEURS).'#10#10);
  BigAdd('Sylvain Maltais - www.gladir.com/os2-0');
  ShowBox('A propos de Temp'#130'rature et voltage', MB_OK Or MB_ICONINFO);
End;

Procedure Quit;
Begin
  Dummy := WinPostMsg(MainFr, WM_QUIT, 0, 0);
End;

{ capteur precedent ou suivant (les lignes de groupe sont sautees) }
Procedure MoveSel(D : LongInt);
Var R : LongInt;
Begin
  If NRows = 0 Then Exit;
  R := RowOf(Sel);
  If R < 0 Then R := 0;
  Repeat
    R := R + D;
  Until (R < 0) Or (R >= NRows) Or (Rows[R] >= 0);
  If (R >= 0) And (R < NRows) Then Sel := Rows[R];
  EnsureVisible;
  Update;
End;

Procedure Click(X, Y : LongInt);
Var R : LongInt;
Begin
  If (NS = 0) Or (Y < RowY0) Or (Y > TbY2 - 3) Or (X < TbX1) Or (X > TbX2) Then Exit;
  If (NRows > NVis) And (X >= SbX) Then
  Begin
    If Y < RowY0 + 16 Then TopRow := TopRow - 1
    Else If Y > TbY2 - 19 Then TopRow := TopRow + 1
    Else If Y < (RowY0 + TbY2) Div 2 Then TopRow := TopRow - NVis + 1
    Else TopRow := TopRow + NVis - 1;
    If TopRow > NRows - NVis Then TopRow := NRows - NVis;
    If TopRow < 0 Then TopRow := 0;
    Update;
    Exit;
  End;
  R := TopRow + (Y - RowY0) Div RowH;
  If (R < NRows) And (Rows[R] >= 0) Then
  Begin
    Sel := Rows[R];
    Update;
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER :
      If (Mp1 And $FFFF) = TM_READ Then
      Begin
        ReadAll;
        Update;
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Click(Mp1 And $FFFF, CH - 1 - ((Mp1 Shr 16) And $FFFF));
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        Case Id Of
          cmSave : DoSave;
          cmQuit : Quit;
          cmCels : Begin Fahr := False; SyncMenu; Update; End;
          cmFahr : Begin Fahr := True; SyncMenu; Update; End;
          cmRefresh : Begin ReadAll; Update; End;
          cmReset : Begin ResetMinMax; Update; End;
          cmDemo : SetDemo(Not DemoOn);
          cmLog : ShowLog;
          cmHelp : ShowHelp;
          cmAbout : About;
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        MainProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_F1 : ShowHelp;
            VK_F3 : Quit;
            VK_F5 : Begin ReadAll; Update; End;
            VK_UP : MoveSel(-1);
            VK_DOWN : MoveSel(1);
            VK_PAGEUP : MoveSel(-(NVis - 1));
            VK_PAGEDOWN : MoveSel(NVis - 1);
            VK_HOME : If NS > 0 Then Begin Sel := Rows[1]; TopRow := 0; Update; End;
            VK_END : If NRows > 0 Then Begin Sel := Rows[NRows - 1]; EnsureVisible; Update; End;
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
  MAdd(cmSave, '~Enregistrer le rapport (C:\CAPTEURS.TXT)');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Affichage');
  MAdd(cmCels, 'Degr'#130's ~Celsius');
  MAdd(cmFahr, 'Degr'#130's ~Fahrenheit');
  MAdd(0, '');
  MAdd(cmRefresh, 'A~ctualiser'#9'F5');
  MAdd(cmReset, '~Remettre '#133' z'#130'ro les minimums et maximums');
  MAdd(0, '');
  MAdd(cmDemo, '~D'#130'monstration (valeurs simul'#130'es)');
  MAdd(cmLog, '~Journal de la d'#130'tection...');
  MSubEnd;
  MSubBegin(302, 'A~ide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de Temp'#130'rature et voltage...');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(MainFr, LongInt(@MnTpl));
End;

{ ==================================================================== }
{ Mode /TEST (COM1, ou sortie standard avec /CON)                       }
{ ==================================================================== }

Procedure RunTest;
Var K, T0 : LongInt;
Begin
  Out('CAPTEURS /TEST');
  If DemoOn Then DemoSetup Else Detect;
  For K := 0 To NLog - 1 Do Out('  [detection] ' + LogL[K]);
  ReadAll;
  Dummy := DosSleep(1000);
  ReadAll;
  BuildReport(True);
  For K := 0 To NRep - 1 Do Out(RepL[K]);
  Fahr := True;
  BuildCompact;
  Out('-- rapport compact (/BOUCLE), en Fahrenheit --');
  For K := 0 To NRep - 1 Do Out(RepL[K]);
  Fahr := False;
  LoadFont;
  InitBmi;
  T0 := MsNow;
  Sel := -1; TopRow := 0;
  RenderAll;
  Out('Police : 8 x ' + IStr(FontH) + ', dessin de la fenetre : ' + IStr(MsNow - T0) + ' ms, ' + IStr(NRows) +
      ' lignes dans la liste');
  Out('CAPTEURS /TEST : fin');
End;

Procedure Help;
Begin
  WriteLn('CAPTEURS : temp'#130'ratures du processeur et de la carte m'#138're, tensions et');
  WriteLn('ventilateurs (Temp'#130'rature et voltage, dossier Configuration du syst'#138'me).');
  WriteLn;
  WriteLn('Syntaxe : CAPTEURS [/F] [/BOUCLE | /W] [/DEMO] [/PM] [/MSR] [/TEST [/CON]]');
  WriteLn;
  WriteLn('  /F       temp'#130'ratures en degr'#130's Fahrenheit (Celsius par d'#130'faut)');
  WriteLn('  /BOUCLE  rafra'#140'chir toutes les secondes jusqu'#39#133' une touche (aussi /W)');
  WriteLn('  /DEMO    valeurs simul'#130'es (aucune lecture du mat'#130'riel)');
  WriteLn('  /PM      ouvrir la fen'#136'tre de Presentation Manager');
  WriteLn('  /MSR     lire les MSR thermiques m'#136'me dans une machine virtuelle');
  WriteLn('  /TEST    rapport sur COM1 (essais automatiques) ; /CON : sur l'#39#130'cran');
  WriteLn;
  WriteLn('Depuis une invite de commandes, le rapport est '#130'crit sur la console ;');
  WriteLn('depuis le bureau, la fen'#136'tre s'#39'ouvre.');
End;

Var
  Fl, CX, CY, K, E, PmS : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

Begin
  Fahr := False; DemoOn := False; ForceMsr := False; TestMode := False; ToCon := False;
  LoopMode := False; ForcePm := False;
  NS := 0; NHw := 0; NLog := 0; NRead := 0; NRows := 0; TopRow := 0; Sel := -1;
  MainCl := 0; MainFr := 0; MenuH := 0; TimersOn := False; PrevOk := False;
  ReadTime := ''; Vendor := ''; Brand := ''; HvSig := '';
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S = '/?') Or (S = '-?') Or (S = '/H') Or (S = '/AIDE') Then
    Begin
      Help;
      Halt(0);
    End
    Else If (S = '/F') Or (S = '-F') Then Fahr := True
    Else If (S = '/C') Or (S = '-C') Then Fahr := False
    Else If (S = '/BOUCLE') Or (S = '/W') Or (S = '-W') Then LoopMode := True
    Else If (S = '/DEMO') Or (S = '-DEMO') Then DemoOn := True
    Else If S = '/PM' Then ForcePm := True
    Else If S = '/MSR' Then ForceMsr := True
    Else If (S = '/TEST') Or (S = '-TEST') Then TestMode := True
    Else If S = '/CON' Then ToCon := True
    Else
    Begin
      WriteLn('CAPTEURS : option inconnue "' + ParamStr(K) + '" (CAPTEURS /? pour l'#39'aide).');
      Halt(1);
    End;
  End;
  Seed := MsNow Or 1;
  If TestMode Then
  Begin
    RunTest;
    Halt(0);
  End;
  { mode texte : lance depuis une autre session que celle de PM }
  PmS := KSes(10, 0, 0);
  InText := (PmS < 0) Or (KSes(1, 0, 0) <> PmS);
  If ForcePm Then InText := False;
  If InText Then
  Begin
    TextMain;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadFont;
  InitBmi;
  If DemoOn Then DemoSetup Else Detect;
  ReadAll;
  Dummy := WinRegisterClass(Hab, Z('CapteursMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  If DemoOn Then S := 'Temp'#130'rature et voltage - D'#130'monstration (valeurs simul'#130'es)'
  Else S := 'Temp'#130'rature et voltage';
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CapteursMain'), Z2(S), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then
  Begin
    { pas de Presentation Manager : le rapport sur la console }
    BuildReport(False);
    For K := 0 To NRep - 1 Do WriteLn(RepL[K]);
    Halt(1);
  End;
  BuildMenu;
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
  SyncMenu;
  StartTimers;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopTimers;
  HwBank0;
  Dummy := WinDestroyWindow(MainFr);
End.
