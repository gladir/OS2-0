{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: UPS - surveillance des alimentations sans interruption
                (onduleurs) : detection des UPS USB de la classe HID Power
                Device (CyberPower, APC, Eaton, Tripp Lite...) et des UPS
                sur port serie (Megatec Q1, APC smart), etat, jauges,
                graphique, journal des evenements, arret propre du systeme
                quand la batterie est faible (dossier Systeme OS2-Zero).
}

{ UPS [/DEMO] [/TEST [/CON] [/PORT:n]]

  Application de Presentation Manager (apparence d'OS/2 Warp 3) qui
  cherche les UPS (alimentations sans interruption, ou onduleurs) relies
  a l'ordinateur et montre leur etat : sur secteur, sur batterie ou en
  charge, charge de la batterie, autonomie restante, tensions d'entree et
  de sortie, frequence, charge de l'UPS, temperature et tension de la
  batterie quand l'UPS les donne. Quand le courant est coupe et que la
  batterie devient faible, elle previent et peut arreter proprement le
  systeme (seulement si l'utilisateur l'a demande).

  Fenetre (632 x 420 points) : cinq onglets en haut (menu Affichage), le
  bouton Detecter, une barre d'etat en bas.
    - Etat : la liste des UPS trouves (fabricant, modele, numero de serie,
      bus), le panneau d'etat (dessin d'une prise ou d'une batterie, etat
      en clair, temoins : secteur, batterie faible, surcharge, batterie a
      remplacer, essai, alarme sonore), deux jauges verticales a l'OS/2
      (charge de la batterie et charge de l'UPS) avec l'autonomie, et les
      mesures. Pendant une alerte, un bandeau rouge remplace la liste et
      donne le compte a rebours de l'arret, avec le bouton Annuler ;
    - Graphique : charge de la batterie, charge de l'UPS et tension
      d'entree dans le temps (10 minutes ou 1 heure, un echantillon toutes
      les 2 s), les periodes sur batterie en jaune ;
    - Journal : les evenements avec leur date et leur heure (detection,
      coupure de courant, retour du secteur, batterie faible, surcharge,
      batterie a remplacer, liaison perdue ou retrouvee, essais, arret) ;
      Fichier -> Enregistrer le journal l'ajoute a C:\UPS.LOG ;
    - Details : tout ce qu'on sait de l'UPS choisi (identifiants USB,
      chaines, champs HID retenus avec leur rapport, leur taille, leur
      valeur brute et leur sens, corrections appliquees), les controleurs
      USB et les ports serie examines ;
    - Options : seuil de batterie faible (charge en % et autonomie en
      minutes, signal de batterie faible de l'UPS), action (message a
      l'ecran ; arret propre du systeme, case a cocher, avec un compte a
      rebours annulable), bip du PC, fenetre au premier plan, ports
      examines (USB, COM1 a COM4), intervalle de lecture. Les reglages
      sont gardes dans C:\UPS.INI des qu'ils changent.

  1. UPS USB : classe HID (03h), "Power Device" (Usage Tables for HID Power
     Devices 1.0 : page 84h Power Device et page 85h Battery System).
     La pile USB est celle de GAMEPAD.DLL (UHCI, OHCI, EHCI, xHCI ; ports
     racine seulement), chargee a la demande par DosLoadModule :
       UsbDevInfo  liste des peripheriques (genre 14 "Onduleur USB" de
                   GAMEPAD.DLL, ou interface HID d'un vendeur connu) ;
       UsbCtl      descripteur de configuration (interface HID, longueur du
                   descripteur de rapport), descripteur de rapport
                   (GET_DESCRIPTOR 22h), rapports de caracteristique
                   (GET_REPORT, type 3) lus a chaque intervalle, ecriture
                   d'une caracteristique (SET_REPORT) pour les commandes,
                   chaines (iManufacturer, iProduct, iSerialNumber) ;
       UsbIntOpen / UsbIntRead
                   rapports d'entree du point d'interruption, s'il y en a
                   (les changements d'etat arrivent plus vite ; les
                   rapports sont decoupes d'apres leur numero et la
                   longueur que donne le descripteur).
     Le descripteur de rapport est analyse ici (articles principaux,
     globaux et locaux, collections, Push/Pop, usages etendus) : pour
     chaque champ, le type de rapport, le numero, la position et la taille
     en bits, les bornes logiques, l'exposant de l'unite et la collection
     qui le contient (PowerSummary, Input, Output, Battery...). Les usages
     retenus suivent ceux de NUT (Network UPS Tools, pilote usbhid-ups) :
       85h:66h RemainingCapacity -> charge (%), 85h:68h RunTimeToEmpty ->
       autonomie (s), 85h:29h RemainingCapacityLimit, 85h:2Ah
       RemainingTimeLimit, 85h:D0h ACPresent, 85h:44h Charging, 85h:45h
       Discharging, 85h:42h BelowRemainingCapacityLimit, 85h:4Bh
       NeedReplacement, 85h:46h FullyCharged, 84h:65h Overload, 84h:69h
       ShutdownImminent, 84h:6Eh Boost, 84h:6Fh Buck, 84h:62h
       InternalFailure ; 84h:30h Voltage (entree, sortie ou batterie selon
       la collection), 84h:40h ConfigVoltage (tension nominale), 84h:32h
       Frequency, 84h:35h PercentLoad, 84h:36h Temperature (kelvins),
       84h:34h ActivePower, 84h:44h ConfigActivePower, 84h:43h
       ConfigApparentPower ; 84h:58h Test et 84h:5Ah AudibleAlarmControl
       (commandes) ; 84h:FDh, FEh, FFh et 85h:89h (chaines).
     Valeurs : sans signe quand le minimum logique est positif ou nul, et
     sans etre bornees par le maximum logique (certains descripteurs de
     CyberPower annoncent un maximum trop petit pour les tensions ; NUT,
     sous-pilote cps-hid, corrige pour cela le descripteur de certains
     modeles : la lecture sans borne revient au meme ici). L'exposant de
     l'unite est applique (tensions et puissances en unites SI, exposant
     7 pour 1 V) ; si le resultat n'est pas vraisemblable (tension
     d'entree hors de 30 a 400 V, batterie hors de 2 a 400 V, frequence
     hors de 40 a 70 Hz ou 360 a 440 Hz, temperature hors de -20 a 90 C),
     la valeur brute, puis le dixieme et le centieme sont essayes, et
     l'echelle trouvee est gardee pour ce champ (page Details).
     Correction propre a CyberPower (vendeur 0764h), d'apres NUT : sur
     certains modeles la tension de la batterie est donnee 1,5 fois trop
     grande ; si elle depasse 1,4 fois la tension nominale, elle est
     multipliee par 2/3 (et la page Details le dit). Sur secteur
     (ACPresent), l'indicateur Discharging est ignore pour l'etat affiche
     (certains modeles le laissent leve).
     Vendeurs connus (nom quand l'UPS n'en donne pas ; la detection se
     fait par le descripteur de rapport, application UPS 84h:04h ou
     Power Supply 84h:05h, ou page 85h) : CyberPower 0764h en premier,
     APC 051Dh, Eaton/MGE 0463h, Tripp Lite 09AEh, Liebert 10AFh,
     Powerware 0592h, Phoenixtec 06DAh, Powercom 0D9Fh, Belkin 050Dh,
     Delta 05DDh.
     Commandes (menu UPS, apres confirmation, seulement si le descripteur
     les donne) : essai rapide de la batterie (84h:58h Test <- 1) et
     alarme sonore coupee (84h:5Ah AudibleAlarmControl <- 3) : le rapport
     est relu, le champ change, puis renvoye par SET_REPORT.
     Attention : GpOpen (GAMEPAD.DLL) prend les controleurs USB au BIOS ;
     un clavier ou une souris USB que le BIOS emulait (PS/2) ne repond
     plus tant qu'aucun pilote du systeme ne s'en charge (comme pour
     Manette de jeu et Bluetooth). Sans GAMEPAD.DLL, ou si l'option USB
     est decochee, rien n'est touche.
  2. UPS serie (UART 16550 a 3F8h, 2F8h, 3E8h, 2E8h, 2400 bauds 8N1, scrute
     sans interruption ; les programmes d'OS2-Zero s'executent en anneau 0
     et lisent les ports par IN/OUT). COM1 est la console serie du noyau :
     il n'est examine que si l'option est cochee (jamais en mode /TEST).
     Pour chaque port present (registre de travail), deux essais courts,
     sans bloquer le bureau (minuterie de 100 ms, 700 ms au plus par
     essai) :
       Megatec Q1 : "Q1"<CR> -> "(227.0 227.0 227.0 018 59.9 13.6 25.0
         00001001"<CR> : tension d'entree, tension de defaut, tension de
         sortie, charge (%), frequence, tension de la batterie (par
         element si elle est inferieure a 3 V), temperature, et les bits
         b7 secteur coupe, b6 batterie faible, b5 regulation (AVR), b4 UPS
         en panne, b3 UPS de type attente, b2 essai en cours, b1 arret en
         cours, b0 alarme sonore active. "F" donne les valeurs nominales,
         "I" le fabricant, le modele et la version. Q1 ne donne ni la
         charge de la batterie ni l'autonomie : la charge est estimee
         d'apres la tension par element (1,83 V -> 0 %, 2,25 V -> 100 %,
         affichee "estimee") et l'autonomie reste "non fournie".
         Commandes : "T" (essai de 10 s), "Q" (alarme sonore : bascule) ;
       APC smart : "Y" -> "SM", puis une lettre par valeur : ^A modele,
         n numero de serie, b micrologiciel, f charge de la batterie (%),
         j autonomie (min), L tension d'entree, O tension de sortie, P
         charge (%), F frequence, B tension de la batterie, C temperature,
         g tension nominale de la batterie, Q etat (08h secteur, 10h sur
         batterie, 40h batterie faible, 80h batterie a remplacer, 20h
         surcharge, 04h SmartBoost, 02h SmartTrim). Commande : "W" (essai
         de la batterie). Une reponse "NA" veut dire "non fourni".
     Un port qui ne repond pas trois fois de suite passe a "liaison
     perdue" (evenement), et revient des qu'il repond.
  3. Etat et alerte. Sur secteur : ACPresent (HID), bit b7 a 0 (Megatec),
     bit 08h (APC). Batterie faible : sur batterie et (charge <= seuil, ou
     autonomie <= seuil, ou signal de batterie faible de l'UPS si l'option
     est cochee, ou arret imminent annonce par l'UPS). L'alerte met la
     fenetre au premier plan (option), fait biper le PC (option) et
     affiche le bandeau ; aucune boite modale (la surveillance continue).
     Si "Arreter le systeme" est coche, le compte a rebours (60 s par
     defaut) commence ; Annuler (bouton du bandeau, Echap, menu Options)
     l'arrete jusqu'a la prochaine coupure ; le retour du secteur l'arrete
     aussi. A zero : le journal est ajoute a C:\UPS.LOG, puis l'arret
     propre du systeme se fait par l'API du noyau qu'utilise l'objet Arret
     du bureau : DosShutdown (fichiers ecrits), puis KrnDiskCtl 16 (mise
     hors tension ACPI) ; si l'ordinateur ne s'eteint pas, un message dit
     qu'on peut l'eteindre.
  4. Mode demonstration (UPS -> Mode demonstration, ou UPS /DEMO) : un UPS
     SIMULE, ainsi nomme partout (titre de la fenetre, barre d'etat, liste,
     journal : "donnees simulees") ; UPS -> Simuler une coupure de courant
     montre la decharge, la batterie faible et le compte a rebours, mais
     l'arret du systeme n'est jamais execute en demonstration.
  5. Programme cooperatif : Presentation Manager n'est pas preempte. Rien
     ne boucle : une minuterie de 100 ms fait avancer la detection, les
     echanges serie (un octet n'attend jamais) et la lecture des rapports
     HID (quatre rapports au plus par tour) ; une minuterie d'une seconde
     prend les echantillons, verifie les alertes et le compte a rebours.
     Le dessin se fait dans une image de 632 x 420 points (16 couleurs du
     VGA, police 8 x 16 lue par VioGetFont) recopiee par GpiDrawBits (seule
     la partie changee). Pendant une boite de message (A propos...) la
     surveillance continue mais rien n'est redessine.
  6. UPS /TEST ecrit sur COM1 (ou la sortie standard avec /CON) l'etat de
     GAMEPAD.DLL, les controleurs et peripheriques USB, les ports serie
     examines (COM2 a COM4 ; /PORT:n n'examine que COMn, jamais COM1), les
     UPS trouves avec leurs champs, puis trois lectures en 6 s (essais
     automatiques). Avec /DEMO : l'UPS simule, une coupure simulee. }

Program Ups;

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
  { liste des UPS (onglet Etat) }
  LX1 = 4; LY1 = 28; LX2 = 627; LY2 = 128;
  LRow0 = 62;
  { panneaux de l'onglet Etat }
  SX1 = 4; SX2 = 206; JX1 = 210; JX2 = 392; MX1 = 396; MX2 = 627; PY1 = 132; PY2 = 396;
  { graphique }
  GPX1 = 58; GPX2 = 604;
  { vues de texte }
  TxtRows = 22; TxtY0 = 34; MaxLines = 700;

  MaxUps = 4;
  MaxFld = 320;                   { champs HID retenus (tous les UPS) }
  HistN = 1800;                   { echantillons : 1 h a 2 s }
  MaxUsb = 64;
  MaxLog = 300;
  DescMax = 6144;                 { descripteur de rapport }
  NA = -999999999;                { valeur inconnue }

  { bus }
  BUS_USB = 1; BUS_MEGATEC = 2; BUS_APC = 3; BUS_DEMO = 4;

  { valeurs (dixiemes, sauf l'autonomie en secondes) }
  V_CHARGE = 0; V_RUNTIME = 1; V_VIN = 2; V_VOUT = 3; V_FIN = 4; V_FOUT = 5; V_LOAD = 6;
  V_TEMP = 7; V_VBAT = 8; V_VBATN = 9; V_VNOM = 10; V_POWER = 11; V_PNOM = 12; V_VANOM = 13;
  V_LOWLIM = 14; V_LOWRUN = 15; V_BEEP = 16; V_TEST = 17;
  NVal = 18;
  { indicateurs (-1 inconnu, 0 non, 1 oui) }
  F_AC = 0; F_CHG = 1; F_DIS = 2; F_LOW = 3; F_REPL = 4; F_OVER = 5; F_SHUT = 6; F_FULL = 7;
  F_BOOST = 8; F_BUCK = 9; F_FAULT = 10; F_TESTING = 11;
  NFlag = 12;
  { cibles des champs HID : 0..NVal-1 valeurs, 100 + indicateur, 200 + chaine }
  T_NONE = -1; T_FLAG = 100; T_STR = 200;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_RESTORE = $1000;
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
  cmSaveLog = 100; cmQuit = 101; cmSaveRep = 102;
  cmDetect = 110; cmNext = 111; cmTest = 112; cmMute = 113; cmOutage = 114; cmDemo = 115;
  cmView0 = 120; cmSpan10 = 126; cmSpan60 = 127; cmClearLog = 128;
  cmSettings = 140; cmOptShut = 141; cmOptBeep = 142; cmOptCom1 = 143; cmCancel = 144; cmOptFront = 145;
  cmHelp = 150; cmProto = 151; cmAbout = 152;

  { minuteries }
  TM_TICK = 1; TM_SEC = 2; TM_START = 3;

  { vues }
  VW_STATE = 0; VW_GRAPH = 1; VW_LOG = 2; VW_DETAIL = 3; VW_OPT = 4; NView = 5;

  { couleurs : les 16 du VGA }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);

  ViewName : Array[0..NView - 1] Of String[12] = (#144'tat', 'Graphique', 'Journal', 'D'#130'tails', 'Options');

  { vendeurs d'UPS connus (USB) }
  NVen = 10;
  VenId : Array[0..NVen - 1] Of LongInt = (
    $0764, $051D, $0463, $09AE, $10AF, $0592, $06DA, $0D9F, $050D, $05DD);
  VenName : Array[0..NVen - 1] Of String[24] = (
    'CyberPower', 'APC', 'Eaton (MGE)', 'Tripp Lite', 'Liebert', 'Powerware', 'Phoenixtec',
    'Powercom', 'Belkin', 'Delta');

  ComBases : Array[1..4] Of LongInt = ($3F8, $2F8, $3E8, $2E8);

Type
  TFld = Record
    Typ, Rid, Pos, Size, LMin, LMax, Use, Area, Exp, Flags, Target : LongInt;
    Raw, Got, Scale : LongInt;    { Scale : -99 pas encore choisie, sinon puissance de 10 }
  End;

  TUps = Record
    Bus, Com, Hdl, IfNum, Vid, Pid, UsbI, EpIn : LongInt;
    Manu, Model, Serial, Firm, Chem : String[40];
    Val : Array[0..NVal - 1] Of LongInt;
    Flg : Array[0..NFlag - 1] Of LongInt;
    Comm, Fails, LastOk, Reads, Errs : LongInt;   { Comm : 0 attente, 1 liaison, 2 perdue }
    CanTest, CanMute, ChargeEst : Boolean;
    BatFix : LongInt;
    { HID }
    F0, NF, NRid, RidPos, IntQ, IntBytes, StrDone : LongInt;
    Rids : Array[0..31] Of LongInt;
    RLen : Array[1..3, 0..63] Of LongInt;   { longueur des rapports (octets, sans le numero) }
    HasRid : Boolean;
    DescLen : LongInt;
    { serie }
    SStep, SNext, SBusy, ST0, SLen, SMiss : LongInt;
    SBuf : String[80];
    SCmd : String[8];
    { historique }
    HCh, HLd, HFl : Array[0..HistN - 1] Of Byte;    { 255 : rien }
    HVi : Array[0..HistN - 1] Of Word;              { V x 10 + 1 ; 0 : rien }
    HPos, NSamp : LongInt;
    { etat precedent (evenements) }
    PAc, PLow, PRepl, POver, PComm, PTest : LongInt;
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
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function DosShutdown(Reserved : LongInt) : LongInt; External 'DOSCALLS';
Function KDiskCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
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
  NUsb : LongInt;
  UHdl, UHost, UPort, USpeed, UVid, UPid, UCls, UKind, UICls, UISub, UIProto : Array[0..MaxUsb - 1] Of LongInt;
  UProd, UManu, USer, UKName : Array[0..MaxUsb - 1] Of String[48];

  { ports serie : 0 non examine, 1 absent, 2 present sans UPS, 3 Megatec, 4 APC, 5 COM1 laisse au noyau }
  ComState : Array[1..4] Of LongInt;

  { UPS }
  Ups : Array[0..MaxUps - 1] Of TUps;
  NUps, Sel : LongInt;
  Fld : Array[0..MaxFld - 1] Of TFld;
  NFldAll : LongInt;
  Desc : Array[0..DescMax - 1] Of Byte;
  RBuf : Array[0..1023] Of Byte;
  IBuf : Array[0..2047] Of Byte;
  IPend : Array[0..255] Of Byte;
  IPendN : LongInt;

  { detection }
  DetState, DetT0, DetCom, DetStep, DetUsbPass : LongInt;
  DetMsg : String[60];
  LastUsbScan : LongInt;

  { options (C:\UPS.INI) }
  OptLowPct, OptLowMin, OptDelay, OptPoll : LongInt;
  OptUseUpsLow, OptShut, OptBeep, OptFront, OptUsb : Boolean;
  OptCom : Array[1..4] Of Boolean;
  OptMsg : String[60];
  OptMsgT : LongInt;

  { alerte }
  AlertOn, LowOn, CountOn, Cancelled, ShutDone : Boolean;
  CountLeft, AlertUps : LongInt;

  { mode demonstration }
  DemoOn, DemoOut : Boolean;
  DemoT, Seed : LongInt;

  { journal des evenements }
  LogL : Array[0..MaxLog - 1] Of String[120];
  LogN, LogHead, LogSaved : LongInt;

  { vues et fenetre }
  View, TopLine, NLines, Span : LongInt;
  Lines : Array[0..MaxLines - 1] Of String[90];
  TimersOn : Boolean;
  InDlg : LongInt;
  LastDraw, LastSample, AnimT : LongInt;
  TestMode, ToCon : Boolean;
  TestPort : LongInt;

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

{ valeur en dixiemes -> texte avec une virgule ("227,0") }
Function D10(V : LongInt) : String;
Var S : String; A : LongInt;
Begin
  A := Abs(V);
  S := IStr(A Div 10) + ',' + IStr(A Mod 10);
  If V < 0 Then S := '-' + S;
  D10 := S;
End;

{ valeur en dixiemes -> texte arrondi a l'unite }
Function D10i(V : LongInt) : String;
Begin
  If V >= 0 Then D10i := IStr((V + 5) Div 10) Else D10i := '-' + IStr((-V + 5) Div 10);
End;

{ duree en secondes -> texte }
Function DurS(S : LongInt) : String;
Begin
  If S < 0 Then S := 0;
  If S < 60 Then DurS := IStr(S) + ' s'
  Else If S < 3600 Then DurS := IStr(S Div 60) + ' min ' + IStr(S Mod 60) + ' s'
  Else DurS := IStr(S Div 3600) + ' h ' + IStr((S Div 60) Mod 60) + ' min';
End;

{ nombre sur deux chiffres }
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
{ Journal des evenements                                                }
{ ==================================================================== }

Procedure LogAdd(S : String);
Var K : LongInt;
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
    If LogSaved > 0 Then Dec(LogSaved);
  End;
  LogL[K] := Stamp + '  ' + Copy(S, 1, 98);
  If TestMode Then Out('  [journal] ' + S);
  Dirty := True;
End;

{ ==================================================================== }
{ Ports d'entree-sortie et UART 16550 (COM1 a COM4), scrute               }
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

{ un UART est present : registre de travail (7) lu comme ecrit }
Function UartProbe(B : LongInt) : Boolean;
Var R1, R2 : Boolean;
Begin
  PortOut(B + 7, $5A); R1 := PortIn(B + 7) = $5A;
  PortOut(B + 7, $A5); R2 := PortIn(B + 7) = $A5;
  UartProbe := R1 And R2 And (PortIn(B + 5) <> $FF);
End;

{ 2400 bauds, 8 bits, sans parite, 1 arret, FIFO, DTR et RTS, pas d'IRQ }
Procedure UartSetup(B : LongInt);
Var N : LongInt;
Begin
  PortOut(B + 1, 0);
  PortOut(B + 3, $80);
  PortOut(B, 48);                  { 115200 / 2400 }
  PortOut(B + 1, 0);
  PortOut(B + 3, 3);
  PortOut(B + 2, $C7);
  PortOut(B + 4, 3);
  N := 0;
  While ((PortIn(B + 5) And 1) <> 0) And (N < 4096) Do
  Begin
    Dummy := PortIn(B);
    Inc(N);
  End;
End;

Procedure UartFlush(B : LongInt);
Var N : LongInt;
Begin
  N := 0;
  While ((PortIn(B + 5) And 1) <> 0) And (N < 4096) Do
  Begin
    Dummy := PortIn(B);
    Inc(N);
  End;
End;

{ envoi d'une chaine (FIFO de 16 octets : quelques octets seulement) }
Procedure UartSend(B : LongInt; S : String);
Var K, N : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    N := 0;
    While ((PortIn(B + 5) And $20) = 0) And (N < 200000) Do Inc(N);
    PortOut(B, Ord(S[K]));
  End;
End;

{ lit ce qui est arrive ; rend vrai quand la ligne est complete (CR) }
Function UartRecv(B : LongInt; Var S : String) : Boolean;
Var N, C : LongInt; Done : Boolean;
Begin
  Done := False;
  N := 0;
  While (Not Done) And ((PortIn(B + 5) And 1) <> 0) And (N < 512) Do
  Begin
    C := PortIn(B);
    Inc(N);
    If C = 13 Then Done := True
    Else If (C >= 32) And (C < 127) And (Length(S) < 78) Then S := S + Chr(C);
  End;
  UartRecv := Done;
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

Function UsbCtl(H, RT, Rq, Val, Idx, Len, PBuf : LongInt) : LongInt;
Begin
  If Not DllReady Then UsbCtl := -8
  Else UsbCtl := DCall(FnCtl, H, RT, Rq, Val, Idx, Len, PBuf);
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
    0 : SpeedName := 'basse vitesse';
    1 : SpeedName := 'pleine vitesse';
    2 : SpeedName := 'haute vitesse';
    3 : SpeedName := 'super vitesse';
  Else
    SpeedName := 'vitesse ' + IStr(V);
  End;
End;

Function VenIdx(V : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := 0 To NVen - 1 Do
    If VenId[K] = V Then R := K;
  VenIdx := R;
End;

{ poignees USB deja examinees (pas d'UPS ou UPS deja retenu) }
Var
  TriedH : Array[0..MaxUsb - 1] Of LongInt;
  NTried : LongInt;

Function WasTried(H : LongInt) : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := False;
  For K := 0 To NTried - 1 Do
    If TriedH[K] = H Then R := True;
  WasTried := R;
End;

Procedure SetTried(H : LongInt);
Begin
  If WasTried(H) Then Exit;
  If NTried < MaxUsb Then
  Begin
    TriedH[NTried] := H;
    Inc(NTried);
  End;
End;

{ relit les controleurs et les peripheriques USB }
Procedure ReadUsb;
Var K, N, H, D : LongInt; Inf : Array[0..79] Of LongInt; Hd : Array[0..31] Of LongInt;
Begin
  NHost := 0; NUsb := 0;
  If Not DllReady Then Exit;
  N := DCall(FnHostCount, 0, 0, 0, 0, 0, 0, 0);
  If (N < 0) Or (N > 8) Then N := 0;
  For H := 0 To N - 1 Do
    If DCall(FnHostInfo, H, LongInt(@Hd), 0, 0, 0, 0, 0) = 0 Then
    Begin
      HostTyp[NHost] := Hd[0]; HostVen[NHost] := Hd[1]; HostDev[NHost] := Hd[2];
      HostPorts[NHost] := Hd[5]; HostState[NHost] := Hd[7];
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
      USer[K] := ZStr(LongInt(@Inf) + 192, 48);
      UKName[K] := ZStr(LongInt(@Inf) + 256, 48);
      Inc(NUsb);
    End;
End;

Function HostOf(K : LongInt) : String;
Begin
  If (UHost[K] >= 0) And (UHost[K] < NHost) Then
    HostOf := HostTypeName(HostTyp[UHost[K]]) + ' n'#248' ' + IStr(UHost[K] + 1) + ', port ' + IStr(UPort[K])
  Else HostOf := 'contr'#147'leur ' + IStr(UHost[K] + 1) + ', port ' + IStr(UPort[K]);
End;

{ ==================================================================== }
{ UPS : etat, noms                                                      }
{ ==================================================================== }

Procedure ResetVals(U : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NVal - 1 Do Ups[U].Val[K] := NA;
  For K := 0 To NFlag - 1 Do Ups[U].Flg[K] := -1;
End;

Procedure ResetUps(U : LongInt);
Begin
  FillChar(Ups[U], SizeOf(TUps), 0);
  ResetVals(U);
  Ups[U].Manu := ''; Ups[U].Model := ''; Ups[U].Serial := ''; Ups[U].Firm := ''; Ups[U].Chem := '';
  Ups[U].SBuf := ''; Ups[U].SCmd := '';
  Ups[U].UsbI := -1; Ups[U].Comm := 0;
  Ups[U].PAc := -1; Ups[U].PLow := 0; Ups[U].PRepl := 0; Ups[U].POver := 0; Ups[U].PComm := 0; Ups[U].PTest := 0;
  FillChar(Ups[U].HCh, HistN, 255);
  FillChar(Ups[U].HLd, HistN, 255);
  FillChar(Ups[U].HFl, HistN, 0);
  FillChar(Ups[U].HVi, HistN * 2, 0);
End;

Function UpsName(U : LongInt) : String;
Var S : String;
Begin
  S := Ups[U].Model;
  If S = '' Then S := Ups[U].Manu;
  If S = '' Then
    Case Ups[U].Bus Of
      BUS_USB : S := 'UPS USB ' + Hex4(Ups[U].Vid) + ':' + Hex4(Ups[U].Pid);
      BUS_MEGATEC : S := 'UPS Megatec (COM' + IStr(Ups[U].Com) + ')';
      BUS_APC : S := 'UPS APC (COM' + IStr(Ups[U].Com) + ')';
    Else
      S := 'UPS';
    End;
  UpsName := S;
End;

Function BusName(U : LongInt) : String;
Begin
  Case Ups[U].Bus Of
    BUS_USB : BusName := 'USB HID (' + Hex4(Ups[U].Vid) + ':' + Hex4(Ups[U].Pid) + ')';
    BUS_MEGATEC : BusName := 'COM' + IStr(Ups[U].Com) + ', Megatec Q1';
    BUS_APC : BusName := 'COM' + IStr(Ups[U].Com) + ', APC smart';
    BUS_DEMO : BusName := 'Donn'#130'es simul'#130'es';
  Else
    BusName := '?';
  End;
End;

{ sur batterie : 1, sur secteur : 0, inconnu : -1 }
Function OnBat(U : LongInt) : LongInt;
Begin
  If Ups[U].Flg[F_AC] = 1 Then OnBat := 0
  Else If Ups[U].Flg[F_AC] = 0 Then OnBat := 1
  Else If Ups[U].Flg[F_DIS] = 1 Then OnBat := 1
  Else If Ups[U].Flg[F_CHG] = 1 Then OnBat := 0
  Else OnBat := -1;
End;

{ batterie faible (pour l'alerte) : sur batterie et seuil atteint }
Function IsLow(U : LongInt) : Boolean;
Var L : Boolean;
Begin
  L := False;
  If (Ups[U].Comm = 1) And (OnBat(U) = 1) Then
  Begin
    If (Ups[U].Val[V_CHARGE] <> NA) And (Ups[U].Val[V_CHARGE] <= OptLowPct * 10) Then L := True;
    If (Ups[U].Val[V_RUNTIME] <> NA) And (Ups[U].Val[V_RUNTIME] <= OptLowMin * 60) Then L := True;
    If OptUseUpsLow And (Ups[U].Flg[F_LOW] = 1) Then L := True;
    If Ups[U].Flg[F_SHUT] = 1 Then L := True;
  End;
  IsLow := L;
End;

Function StateText(U : LongInt) : String;
Var B : LongInt;
Begin
  If Ups[U].Comm = 0 Then
  Begin
    StateText := 'Lecture en cours...';
    Exit;
  End;
  If Ups[U].Comm = 2 Then
  Begin
    StateText := 'Liaison perdue';
    Exit;
  End;
  B := OnBat(U);
  If B = 1 Then StateText := 'Sur batterie'
  Else If B = 0 Then
  Begin
    If Ups[U].Flg[F_CHG] = 1 Then StateText := 'Sur secteur, en charge'
    Else StateText := 'Sur secteur';
  End
  Else StateText := #144'tat inconnu';
End;

{ ==================================================================== }
{ HID : noms des usages                                                 }
{ ==================================================================== }

Function UsageName(U : LongInt) : String;
Var P, I : LongInt; S : String;
Begin
  P := (U Shr 16) And $FFFF; I := U And $FFFF;
  S := '';
  If P = $84 Then
    Case I Of
      $01 : S := 'iName';
      $02 : S := 'PresentStatus';
      $03 : S := 'ChangedStatus';
      $04 : S := 'UPS';
      $05 : S := 'PowerSupply';
      $10 : S := 'BatterySystem';
      $12 : S := 'Battery';
      $14 : S := 'Charger';
      $16 : S := 'PowerConverter';
      $1A : S := 'Input';
      $1C : S := 'Output';
      $1E : S := 'Flow';
      $20 : S := 'Outlet';
      $24 : S := 'PowerSummary';
      $30 : S := 'Voltage';
      $31 : S := 'Current';
      $32 : S := 'Frequency';
      $33 : S := 'ApparentPower';
      $34 : S := 'ActivePower';
      $35 : S := 'PercentLoad';
      $36 : S := 'Temperature';
      $37 : S := 'Humidity';
      $40 : S := 'ConfigVoltage';
      $41 : S := 'ConfigCurrent';
      $42 : S := 'ConfigFrequency';
      $43 : S := 'ConfigApparentPower';
      $44 : S := 'ConfigActivePower';
      $45 : S := 'ConfigPercentLoad';
      $53 : S := 'LowVoltageTransfer';
      $54 : S := 'HighVoltageTransfer';
      $55 : S := 'DelayBeforeReboot';
      $56 : S := 'DelayBeforeStartup';
      $57 : S := 'DelayBeforeShutdown';
      $58 : S := 'Test';
      $5A : S := 'AudibleAlarmControl';
      $61 : S := 'Good';
      $62 : S := 'InternalFailure';
      $63 : S := 'VoltageOutOfRange';
      $64 : S := 'FrequencyOutOfRange';
      $65 : S := 'Overload';
      $66 : S := 'OverCharged';
      $67 : S := 'OverTemperature';
      $68 : S := 'ShutdownRequested';
      $69 : S := 'ShutdownImminent';
      $6B : S := 'SwitchOn/Off';
      $6E : S := 'Boost';
      $6F : S := 'Buck';
      $73 : S := 'CommunicationLost';
      $FD : S := 'iManufacturer';
      $FE : S := 'iProduct';
      $FF : S := 'iSerialNumber';
    End
  Else If P = $85 Then
    Case I Of
      $29 : S := 'RemainingCapacityLimit';
      $2A : S := 'RemainingTimeLimit';
      $2C : S := 'CapacityMode';
      $42 : S := 'BelowRemainingCapacityLimit';
      $43 : S := 'RemainingTimeLimitExpired';
      $44 : S := 'Charging';
      $45 : S := 'Discharging';
      $46 : S := 'FullyCharged';
      $47 : S := 'FullyDischarged';
      $4B : S := 'NeedReplacement';
      $64 : S := 'RelativeStateOfCharge';
      $65 : S := 'AbsoluteStateOfCharge';
      $66 : S := 'RemainingCapacity';
      $67 : S := 'FullChargeCapacity';
      $68 : S := 'RunTimeToEmpty';
      $69 : S := 'AverageTimeToEmpty';
      $6A : S := 'AverageTimeToFull';
      $6B : S := 'CycleCount';
      $83 : S := 'DesignCapacity';
      $85 : S := 'ManufacturerDate';
      $89 : S := 'iDeviceChemistry';
      $8B : S := 'Rechargeable';
      $8C : S := 'WarningCapacityLimit';
      $8F : S := 'iOEMInformation';
      $D0 : S := 'ACPresent';
      $D1 : S := 'BatteryPresent';
      $D2 : S := 'PowerFail';
      $D3 : S := 'AlarmInhibited';
    End;
  If S = '' Then S := Hex2(P) + 'h:' + Hex2(I) + 'h';
  UsageName := S;
End;

{ sens d'une cible, en clair }
Function TargetName(T : LongInt) : String;
Begin
  Case T Of
    V_CHARGE : TargetName := 'charge de la batterie';
    V_RUNTIME : TargetName := 'autonomie';
    V_VIN : TargetName := 'tension d''entr'#130'e';
    V_VOUT : TargetName := 'tension de sortie';
    V_FIN : TargetName := 'fr'#130'quence d''entr'#130'e';
    V_FOUT : TargetName := 'fr'#130'quence de sortie';
    V_LOAD : TargetName := 'charge de l''UPS';
    V_TEMP : TargetName := 'temp'#130'rature';
    V_VBAT : TargetName := 'tension de la batterie';
    V_VBATN : TargetName := 'tension nominale batterie';
    V_VNOM : TargetName := 'tension nominale';
    V_POWER : TargetName := 'puissance active';
    V_PNOM : TargetName := 'puissance nominale';
    V_VANOM : TargetName := 'puissance apparente nom.';
    V_LOWLIM : TargetName := 'seuil de l''UPS (%)';
    V_LOWRUN : TargetName := 'seuil de l''UPS (s)';
    V_BEEP : TargetName := 'alarme sonore (commande)';
    V_TEST : TargetName := 'essai (commande)';
    T_FLAG + F_AC : TargetName := 'secteur pr'#130'sent';
    T_FLAG + F_CHG : TargetName := 'en charge';
    T_FLAG + F_DIS : TargetName := 'en d'#130'charge';
    T_FLAG + F_LOW : TargetName := 'batterie faible';
    T_FLAG + F_REPL : TargetName := 'batterie '#133' remplacer';
    T_FLAG + F_OVER : TargetName := 'surcharge';
    T_FLAG + F_SHUT : TargetName := 'arr'#136't imminent';
    T_FLAG + F_FULL : TargetName := 'batterie pleine';
    T_FLAG + F_BOOST : TargetName := 'r'#130'gulation (Boost)';
    T_FLAG + F_BUCK : TargetName := 'r'#130'gulation (Buck)';
    T_FLAG + F_FAULT : TargetName := 'panne interne';
    T_STR : TargetName := 'cha'#140'ne : fabricant';
    T_STR + 1 : TargetName := 'cha'#140'ne : mod'#138'le';
    T_STR + 2 : TargetName := 'cha'#140'ne : num'#130'ro de s'#130'rie';
    T_STR + 3 : TargetName := 'cha'#140'ne : chimie';
  Else
    TargetName := '';
  End;
End;

{ ==================================================================== }
{ HID : analyse du descripteur de rapport                               }
{ ==================================================================== }

{ cible d'un champ d'apres son usage et la collection qui le contient }
Function MapTarget(Use, Area, Fl : LongInt) : LongInt;
Var P, I, T : LongInt;
Begin
  T := T_NONE;
  P := (Use Shr 16) And $FFFF; I := Use And $FFFF;
  If (Fl And $100) <> 0 Then
  Begin
    { dans ChangedStatus : changements, pas l'etat }
    MapTarget := T_NONE;
    Exit;
  End;
  If P = $85 Then
    Case I Of
      $66, $64 : T := V_CHARGE;
      $68 : T := V_RUNTIME;
      $29 : T := V_LOWLIM;
      $2A : T := V_LOWRUN;
      $D0 : T := T_FLAG + F_AC;
      $44 : T := T_FLAG + F_CHG;
      $45 : T := T_FLAG + F_DIS;
      $42 : T := T_FLAG + F_LOW;
      $4B : T := T_FLAG + F_REPL;
      $46 : T := T_FLAG + F_FULL;
      $89 : T := T_STR + 3;
    End
  Else If P = $84 Then
    Case I Of
      $30 :
        If Area = $1A Then T := V_VIN
        Else If Area = $1C Then T := V_VOUT
        Else If (Area = $12) Or (Area = $24) Or (Area = $10) Then T := V_VBAT;
      $40 :
        If (Area = $1A) Or (Area = $1C) Or (Area = $1E) Then T := V_VNOM
        Else If (Area = $12) Or (Area = $24) Or (Area = $10) Then T := V_VBATN;
      $32 :
        If Area = $1A Then T := V_FIN
        Else If Area = $1C Then T := V_FOUT;
      $35 : T := V_LOAD;
      $36 : T := V_TEMP;
      $34 : If (Area = $1C) Or (Area = $24) Or (Area = $04) Then T := V_POWER;
      $44 : T := V_PNOM;
      $43 : T := V_VANOM;
      $65 : T := T_FLAG + F_OVER;
      $69 : T := T_FLAG + F_SHUT;
      $6E : T := T_FLAG + F_BOOST;
      $6F : T := T_FLAG + F_BUCK;
      $62 : T := T_FLAG + F_FAULT;
      $58 : T := V_TEST;
      $5A : T := V_BEEP;
      $FD : T := T_STR;
      $FE : T := T_STR + 1;
      $FF : T := T_STR + 2;
    End;
  MapTarget := T;
End;

{ collection "utile" (Input, Output, Battery...) : sinon 0 }
Function IsArea(U : LongInt) : Boolean;
Var I : LongInt;
Begin
  IsArea := False;
  If ((U Shr 16) And $FFFF) <> $84 Then Exit;
  I := U And $FFFF;
  IsArea := (I = $1A) Or (I = $1C) Or (I = $12) Or (I = $10) Or (I = $24) Or (I = $1E) Or
            (I = $16) Or (I = $14) Or (I = $20) Or (I = $04) Or (I = $05);
End;

{ application d'un UPS : 84h:04h UPS, 84h:05h PowerSupply, ou page 85h }
Function IsPowerApp(U : LongInt) : Boolean;
Begin
  IsPowerApp := (U = $00840004) Or (U = $00840005) Or (((U Shr 16) And $FFFF) = $85);
End;

{ analyse Desc[0..N-1] ; les champs vont dans Fld a partir de NFldAll ;
  rend l'usage de la premiere collection d'application }
Function HidParse(U, N : LongInt) : LongInt;
Const MaxU = 64;
Var
  P, B, Sz, Tag, Typ, V, SV, K, I, Use : LongInt;
  UPage, LMin, LMax, RSize, RCount, RId, UExp : LongInt;
  GPage, GMin, GMax, GSize, GCount, GId, GExp : Array[0..3] Of LongInt;
  Gs : LongInt;
  Usages : Array[0..MaxU - 1] Of LongInt;
  NU, UMin, UMax, HasRange : LongInt;
  CStk : Array[0..15] Of LongInt;
  Depth, App, Area, InChg, Fl : LongInt;
  Bits : Array[1..3, 0..63] Of LongInt;
Begin
  App := 0;
  UPage := 0; LMin := 0; LMax := 0; RSize := 0; RCount := 0; RId := 0; UExp := 0; Gs := 0;
  NU := 0; UMin := 0; UMax := 0; HasRange := 0; Depth := 0;
  For K := 1 To 3 Do
    For I := 0 To 63 Do Bits[K, I] := 0;
  Ups[U].F0 := NFldAll; Ups[U].NF := 0; Ups[U].HasRid := False;
  P := 0;
  While P < N Do
  Begin
    B := Desc[P];
    If B = $FE Then
    Begin
      If P + 1 < N Then P := P + 3 + Desc[P + 1] Else P := N;
      Continue;
    End;
    Sz := B And 3;
    If Sz = 3 Then Sz := 4;
    Tag := B And $FC;
    Typ := (B Shr 2) And 3;
    V := 0;
    For K := Sz - 1 DownTo 0 Do
      If P + 1 + K < N Then V := (V Shl 8) Or Desc[P + 1 + K];
    SV := V;
    If (Sz = 1) And (V >= $80) Then SV := V - $100;
    If (Sz = 2) And (V >= $8000) Then SV := V - $10000;
    P := P + 1 + Sz;
    Case Typ Of
      0 :
        Begin
          If (Tag = $80) Or (Tag = $90) Or (Tag = $B0) Then
          Begin
            If Tag = $80 Then K := 1 Else If Tag = $90 Then K := 2 Else K := 3;
            { collection utile la plus proche ; ChangedStatus ? }
            Area := 0; InChg := 0;
            For I := Depth - 1 DownTo 0 Do
            Begin
              If (Area = 0) And IsArea(CStk[I]) Then Area := CStk[I] And $FFFF;
              If CStk[I] = $00840003 Then InChg := 1;
            End;
            For I := 0 To RCount - 1 Do
            Begin
              Use := 0;
              If HasRange <> 0 Then
              Begin
                Use := UMin + I;
                If Use > UMax Then Use := UMax;
              End
              Else If NU > 0 Then
              Begin
                If I < NU Then Use := Usages[I] Else Use := Usages[NU - 1];
              End;
              Fl := V And $FF;
              If InChg <> 0 Then Fl := Fl Or $100;
              If (Use <> 0) And (RId <= 63) And (NFldAll < MaxFld) And
                 ((((Use Shr 16) And $FFFF) = $84) Or (((Use Shr 16) And $FFFF) = $85)) And
                 (RSize >= 1) And (RSize <= 32) Then
              Begin
                Fld[NFldAll].Typ := K;
                Fld[NFldAll].Rid := RId;
                Fld[NFldAll].Pos := Bits[K, RId And 63];
                Fld[NFldAll].Size := RSize;
                Fld[NFldAll].LMin := LMin;
                Fld[NFldAll].LMax := LMax;
                Fld[NFldAll].Use := Use;
                Fld[NFldAll].Area := Area;
                Fld[NFldAll].Exp := UExp;
                Fld[NFldAll].Flags := Fl;
                Fld[NFldAll].Target := MapTarget(Use, Area, Fl);
                Fld[NFldAll].Raw := 0;
                Fld[NFldAll].Got := 0;
                Fld[NFldAll].Scale := -99;
                Inc(NFldAll);
                Inc(Ups[U].NF);
              End;
              Bits[K, RId And 63] := Bits[K, RId And 63] + RSize;
            End;
            NU := 0; HasRange := 0;
          End
          Else If Tag = $A0 Then
          Begin
            If NU > 0 Then Use := Usages[0] Else Use := 0;
            If (App = 0) And (V = 1) And (Depth = 0) Then App := Use;
            If Depth < 16 Then CStk[Depth] := Use;
            Inc(Depth);
            NU := 0; HasRange := 0;
          End
          Else If Tag = $C0 Then
          Begin
            If Depth > 0 Then Dec(Depth);
            NU := 0; HasRange := 0;
          End;
        End;
      1 :
        Case Tag Of
          $04 : UPage := V;
          $14 : LMin := SV;
          $24 : LMax := SV;
          $54 : Begin UExp := V And 15; If UExp >= 8 Then UExp := UExp - 16; End;
          $74 : RSize := V;
          $84 : Begin RId := V; Ups[U].HasRid := True; End;
          $94 : RCount := V;
          $A4 :
            If Gs < 4 Then
            Begin
              GPage[Gs] := UPage; GMin[Gs] := LMin; GMax[Gs] := LMax; GSize[Gs] := RSize;
              GCount[Gs] := RCount; GId[Gs] := RId; GExp[Gs] := UExp;
              Inc(Gs);
            End;
          $B4 :
            If Gs > 0 Then
            Begin
              Dec(Gs);
              UPage := GPage[Gs]; LMin := GMin[Gs]; LMax := GMax[Gs]; RSize := GSize[Gs];
              RCount := GCount[Gs]; RId := GId[Gs]; UExp := GExp[Gs];
            End;
        End;
      2 :
        Begin
          If Sz = 4 Then Use := V Else Use := (UPage Shl 16) Or V;
          Case Tag Of
            $08 :
              If NU < MaxU Then
              Begin
                Usages[NU] := Use;
                Inc(NU);
              End;
            $18 : Begin UMin := Use; HasRange := 1; End;
            $28 : Begin UMax := Use; HasRange := 1; End;
          End;
        End;
    End;
  End;
  { longueur des rapports en octets }
  For K := 1 To 3 Do
    For I := 0 To 63 Do Ups[U].RLen[K, I] := (Bits[K, I] + 7) Div 8;
  HidParse := App;
End;

{ liste des rapports a lire : caracteristiques (type 3) puis entrees
  (type 1) qui portent un champ retenu }
Procedure BuildRids(U : LongInt);
Var K, I, E, T : LongInt; Found : Boolean;
Begin
  Ups[U].NRid := 0;
  Ups[U].CanTest := False; Ups[U].CanMute := False;
  For T := 3 DownTo 1 Do
  Begin
    If T = 2 Then Continue;
    For K := Ups[U].F0 To Ups[U].F0 + Ups[U].NF - 1 Do
      If (Fld[K].Typ = T) And (Fld[K].Target <> T_NONE) Then
      Begin
        E := (T Shl 8) Or Fld[K].Rid;
        Found := False;
        For I := 0 To Ups[U].NRid - 1 Do
          If Ups[U].Rids[I] = E Then Found := True;
        If Not Found And (Ups[U].NRid < 32) Then
        Begin
          Ups[U].Rids[Ups[U].NRid] := E;
          Inc(Ups[U].NRid);
        End;
      End;
  End;
  For K := Ups[U].F0 To Ups[U].F0 + Ups[U].NF - 1 Do
    If (Fld[K].Typ = 3) And ((Fld[K].Flags And 1) = 0) Then
    Begin
      If Fld[K].Target = V_TEST Then Ups[U].CanTest := True;
      If Fld[K].Target = V_BEEP Then Ups[U].CanMute := True;
    End;
End;

{ ==================================================================== }
{ HID : valeurs                                                         }
{ ==================================================================== }

Function GetBits(PB : PBytes; Len, Pos, Size : LongInt) : LongInt;
Var R, K, By, Bi : LongInt;
Begin
  R := 0;
  For K := Size - 1 DownTo 0 Do
  Begin
    By := (Pos + K) Shr 3; Bi := (Pos + K) And 7;
    R := R Shl 1;
    If (By < Len) And (((PB^[By] Shr Bi) And 1) <> 0) Then R := R Or 1;
  End;
  GetBits := R;
End;

Procedure PutBits(PB : PBytes; Pos, Size, V : LongInt);
Var K, By, Bi : LongInt;
Begin
  For K := 0 To Size - 1 Do
  Begin
    By := (Pos + K) Shr 3; Bi := (Pos + K) And 7;
    If ((V Shr K) And 1) <> 0 Then PB^[By] := PB^[By] Or (1 Shl Bi)
    Else PB^[By] := PB^[By] And Not (1 Shl Bi);
  End;
End;

{ V x 10^E (E negatif : division arrondie) }
Function Pow10Mul(V, E : LongInt) : LongInt;
Var K : LongInt;
Begin
  If E > 0 Then
    For K := 1 To E Do
    Begin
      If Abs(V) > 200000000 Then
      Begin
        Pow10Mul := NA;
        Exit;
      End;
      V := V * 10;
    End
  Else If E < 0 Then
    For K := 1 To -E Do
      If V >= 0 Then V := (V + 5) Div 10 Else V := -((-V + 5) Div 10);
  Pow10Mul := V;
End;

{ valeur vraisemblable pour la cible (en dixiemes) }
Function Plaus(T, V : LongInt) : Boolean;
Begin
  Case T Of
    V_VIN, V_VOUT, V_VNOM : Plaus := (V >= 300) And (V <= 4000);
    V_VBAT, V_VBATN : Plaus := (V >= 20) And (V <= 4000);
    V_FIN, V_FOUT : Plaus := ((V >= 400) And (V <= 700)) Or ((V >= 3600) And (V <= 4400));
    V_POWER, V_PNOM, V_VANOM : Plaus := (V >= 10) And (V <= 1000000);
  Else
    Plaus := True;
  End;
End;

{ valeur physique du champ I (sa valeur brute vient d'etre lue) }
Procedure FldStore(U, I : LongInt);
Var T, R, V, K, E, Base, Cand : LongInt; Ok : Boolean;
Begin
  T := Fld[I].Target;
  R := Fld[I].Raw;
  If T >= T_STR Then Exit;
  If T >= T_FLAG Then
  Begin
    If R <> 0 Then Ups[U].Flg[T - T_FLAG] := 1 Else Ups[U].Flg[T - T_FLAG] := 0;
    Exit;
  End;
  If (T < 0) Or (T >= NVal) Then Exit;
  Case T Of
    V_CHARGE, V_LOAD, V_LOWLIM :
      Begin
        V := R * 10;
        If (T = V_CHARGE) And (V > 1000) Then V := 1000;
      End;
    V_RUNTIME, V_LOWRUN :
      Begin
        V := R;
        If (Fld[I].Exp > 0) And (Fld[I].Exp < 4) Then V := Pow10Mul(R, Fld[I].Exp);
      End;
    V_BEEP, V_TEST : V := R;
    V_TEMP :
      Begin
        { kelvins (exposant de l'unite), sinon degres Celsius }
        V := NA;
        For K := 0 To 3 Do
          If V = NA Then
          Begin
            Case K Of
              0 : E := Fld[I].Exp;
              1 : E := 0;
              2 : E := -1;
            Else
              E := -2;
            End;
            Cand := Pow10Mul(R * 10, E);
            If (Cand <> NA) And (Cand >= 2530) And (Cand <= 3630) Then V := Cand - 2732
            Else If (Cand <> NA) And (K > 0) And (Cand >= -200) And (Cand <= 900) Then V := Cand;
          End;
      End;
  Else
    Begin
      { tensions, puissances (unites SI : exposant 7 pour 1 V ou 1 W),
        frequences ; echelle choisie a la premiere valeur non nulle }
      If (T = V_FIN) Or (T = V_FOUT) Then Base := 0 Else Base := 7;
      If R = 0 Then V := 0
      Else If Fld[I].Scale <> -99 Then V := Pow10Mul(R * 10, Fld[I].Scale)
      Else
      Begin
        V := NA; Ok := False;
        For K := 0 To 4 Do
          If Not Ok Then
          Begin
            Case K Of
              0 : E := Fld[I].Exp - Base;
              1 : E := 0;
              2 : E := -1;
              3 : E := -2;
            Else
              E := 1;
            End;
            Cand := Pow10Mul(R * 10, E);
            If (Cand <> NA) And Plaus(T, Cand) Then
            Begin
              V := Cand; Ok := True;
              Fld[I].Scale := E;
            End;
          End;
        If Not Ok Then V := Pow10Mul(R * 10, Fld[I].Exp - Base);
      End;
      { CyberPower : tension de la batterie 1,5 fois trop grande (NUT) }
      If (T = V_VBAT) And (V <> NA) And (Ups[U].Vid = $0764) And (Ups[U].Val[V_VBATN] <> NA) And
         (Ups[U].Val[V_VBATN] > 0) And (V * 10 > Ups[U].Val[V_VBATN] * 14) Then
      Begin
        V := (V * 2) Div 3;
        Ups[U].BatFix := 1;
      End;
    End;
  End;
  Ups[U].Val[T] := V;
  { essai de la batterie (HID) : 5 = en cours ; 1 a 4 = termine (reussi,
    avertissement, erreur, interrompu) ; 6 = aucun essai demande }
  If (T = V_TEST) And (V >= 1) And (V <= 6) Then Ups[U].Flg[F_TESTING] := Ord(V = 5);
End;

{ rapport recu : type Typ, numero Rid, donnees PB (sans le numero) }
Procedure ApplyReport(U, Typ, Rid : LongInt; PB : PBytes; Len : LongInt);
Var K, R : LongInt;
Begin
  For K := Ups[U].F0 To Ups[U].F0 + Ups[U].NF - 1 Do
    If (Fld[K].Typ = Typ) And (Fld[K].Rid = Rid) And (Fld[K].Target <> T_NONE) Then
    Begin
      If ((Fld[K].Pos + Fld[K].Size + 7) Div 8) > Len Then Continue;
      R := GetBits(PB, Len, Fld[K].Pos, Fld[K].Size);
      If (Fld[K].LMin < 0) And (Fld[K].Size < 32) And ((R Shr (Fld[K].Size - 1)) And 1 <> 0) Then
        R := R - (1 Shl Fld[K].Size);
      Fld[K].Raw := R;
      Fld[K].Got := 1;
      FldStore(U, K);
    End;
End;

{ chaine USB (UTF-16LE -> page 850 approchee) }
Function UsbString(U, Idx : LongInt) : String;
Var R, K, C : LongInt; S : String;
Begin
  UsbString := '';
  If (Idx <= 0) Or (Idx > 255) Then Exit;
  R := UsbCtl(Ups[U].Hdl, $80, 6, $0300 Or Idx, $0409, 255, LongInt(@RBuf));
  If R < 4 Then Exit;
  S := '';
  K := 2;
  While (K + 1 < R) And (K + 1 < RBuf[0]) And (Length(S) < 40) Do
  Begin
    C := RBuf[K] Or (RBuf[K + 1] Shl 8);
    If (C >= 32) And (C < 127) Then S := S + Chr(C)
    Else If C = $E9 Then S := S + #130
    Else If C = $E8 Then S := S + #138
    Else If C <> 0 Then S := S + '?';
    K := K + 2;
  End;
  UsbString := Trim0(S);
End;

{ chaines designees par les champs iManufacturer, iProduct... }
Procedure ReadHidStrings(U : LongInt);
Var K, T : LongInt; S : String;
Begin
  For K := Ups[U].F0 To Ups[U].F0 + Ups[U].NF - 1 Do
    If (Fld[K].Got <> 0) And (Fld[K].Target >= T_STR) And (Fld[K].Raw > 0) Then
    Begin
      T := Fld[K].Target - T_STR;
      S := UsbString(U, Fld[K].Raw);
      If S <> '' Then
        Case T Of
          0 : If Ups[U].Manu = '' Then Ups[U].Manu := S;
          1 : If Ups[U].Model = '' Then Ups[U].Model := S;
          2 : If Ups[U].Serial = '' Then Ups[U].Serial := S;
          3 : Ups[U].Chem := S;
        End;
    End;
End;

{ lit le rapport E (type Shl 8 + numero) ; rend le nombre d'octets ou une erreur }
Function HidGet(U, E : LongInt) : LongInt;
Var T, Rid, L, R : LongInt;
Begin
  T := E Shr 8; Rid := E And 255;
  L := Ups[U].RLen[T, Rid And 63];
  If Ups[U].HasRid Then L := L + 1;
  If L > 512 Then L := 512;
  If L < 1 Then L := 1;
  R := UsbCtl(Ups[U].Hdl, $A1, 1, (T Shl 8) Or Rid, Ups[U].IfNum, L, LongInt(@RBuf));
  If R > 0 Then
  Begin
    Inc(Ups[U].Reads);
    If Ups[U].HasRid Then
    Begin
      { le numero est le premier octet ; certains UPS l'omettent }
      If RBuf[0] = Rid Then ApplyReport(U, T, Rid, @RBuf[1], R - 1)
      Else ApplyReport(U, T, Rid, @RBuf[0], R);
    End
    Else ApplyReport(U, T, Rid, @RBuf[0], R);
  End;
  HidGet := R;
End;

{ rapports d'entree recus par le point d'interruption }
Procedure HidIntPoll(U : LongInt);
Var N, K, Rid, L, P : LongInt;
Begin
  If (Ups[U].IntQ <= 0) Or (FnIntRead = 0) Then Exit;
  N := DCall(FnIntRead, Ups[U].Hdl, LongInt(@IBuf), SizeOf(IBuf), 0, 0, 0, 0);
  If N <= 0 Then Exit;
  Ups[U].IntBytes := Ups[U].IntBytes + N;
  { bout de rapport en attente + nouveaux octets }
  For K := 0 To N - 1 Do
    If IPendN < SizeOf(IPend) Then
    Begin
      IPend[IPendN] := IBuf[K];
      Inc(IPendN);
    End;
  P := 0;
  While P < IPendN Do
  Begin
    If Ups[U].HasRid Then
    Begin
      Rid := IPend[P];
      If Rid > 63 Then L := 0 Else L := Ups[U].RLen[1, Rid];
      If L = 0 Then
      Begin
        P := IPendN;        { inconnu : tout jeter }
        Break;
      End;
      If P + 1 + L > IPendN Then Break;
      ApplyReport(U, 1, Rid, @IPend[P + 1], L);
      P := P + 1 + L;
    End
    Else
    Begin
      L := Ups[U].RLen[1, 0];
      If (L = 0) Or (P + L > IPendN) Then Break;
      ApplyReport(U, 1, 0, @IPend[P], L);
      P := P + L;
    End;
  End;
  If P >= IPendN Then IPendN := 0
  Else
  Begin
    For K := P To IPendN - 1 Do IPend[K - P] := IPend[K];
    IPendN := IPendN - P;
  End;
  Ups[U].LastOk := MsNow;
  Dirty := True;
End;

{ commande : ecrit V dans le champ de caracteristique de cible T ; rend 0
  ou une erreur }
Function HidSet(U, T, V : LongInt) : LongInt;
Var K, F, L, R, Rid : LongInt;
Begin
  F := -1;
  For K := Ups[U].F0 To Ups[U].F0 + Ups[U].NF - 1 Do
    If (F < 0) And (Fld[K].Typ = 3) And (Fld[K].Target = T) And ((Fld[K].Flags And 1) = 0) Then F := K;
  If F < 0 Then
  Begin
    HidSet := -8;
    Exit;
  End;
  Rid := Fld[F].Rid;
  L := Ups[U].RLen[3, Rid];
  { relire le rapport, changer le champ, le renvoyer }
  R := HidGet(U, (3 Shl 8) Or Rid);
  If R < 0 Then
  Begin
    HidSet := R;
    Exit;
  End;
  If Ups[U].HasRid Then
  Begin
    If RBuf[0] <> Rid Then
    Begin
      For K := L DownTo 1 Do RBuf[K] := RBuf[K - 1];
    End;
    RBuf[0] := Rid;
    PutBits(@RBuf[1], Fld[F].Pos, Fld[F].Size, V);
    L := L + 1;
  End
  Else PutBits(@RBuf[0], Fld[F].Pos, Fld[F].Size, V);
  R := UsbCtl(Ups[U].Hdl, $21, 9, $0300 Or Rid, Ups[U].IfNum, L, LongInt(@RBuf));
  If R >= 0 Then HidSet := 0 Else HidSet := R;
End;

{ un tour de lecture USB : quatre rapports au plus }
Procedure HidTick(U : LongInt);
Var K, R, T : LongInt;
Begin
  If Ups[U].Hdl = 0 Then Exit;
  HidIntPoll(U);
  T := MsNow;
  If Ups[U].RidPos >= Ups[U].NRid Then
  Begin
    If T - Ups[U].ST0 < OptPoll * 1000 Then Exit;
    Ups[U].ST0 := T;
    Ups[U].RidPos := 0;
  End;
  For K := 1 To 4 Do
  Begin
    If Ups[U].RidPos >= Ups[U].NRid Then Break;
    R := HidGet(U, Ups[U].Rids[Ups[U].RidPos]);
    Inc(Ups[U].RidPos);
    If R = -6 Then
    Begin
      { debranche }
      Ups[U].Hdl := 0; Ups[U].IntQ := 0;
      Ups[U].Comm := 2;
      Ups[U].Fails := 3;
      Dirty := True;
      Exit;
    End;
    If R > 0 Then
    Begin
      Ups[U].Fails := 0;
      Ups[U].LastOk := T;
      If Ups[U].Comm <> 1 Then Ups[U].Comm := 1;
    End
    Else
    Begin
      Inc(Ups[U].Errs);
      { un rapport d'entree refuse par GET_REPORT n'est pas une panne }
      If (Ups[U].Rids[Ups[U].RidPos - 1] Shr 8) = 3 Then
      Begin
        Inc(Ups[U].Fails);
        If Ups[U].Fails >= 3 * Ups[U].NRid Then Ups[U].Comm := 2;
      End;
    End;
  End;
  If (Ups[U].RidPos >= Ups[U].NRid) And (Ups[U].StrDone = 0) And (Ups[U].Comm = 1) Then
  Begin
    Ups[U].StrDone := 1;
    ReadHidStrings(U);
  End;
  Dirty := True;
End;

{ ==================================================================== }
{ Detection USB                                                         }
{ ==================================================================== }

{ le peripherique K de la liste USB est-il un UPS HID ? Si oui, il est
  ajoute ; rend vrai si un UPS a ete ajoute }
Function ProbeUsb(K : LongInt) : Boolean;
Var R, Tot, P, L, T, IfN, ICls, RepLen, U, J, App, H : LongInt;
    Cfg : Array[0..511] Of Byte; Found : Boolean;
Begin
  ProbeUsb := False;
  H := UHdl[K];
  If WasTried(H) Then Exit;
  SetTried(H);
  { manettes, concentrateurs, stockage, cameras, Bluetooth : non }
  If (UKind[K] >= 1) And (UKind[K] <= 4) Then Exit;
  If (UKind[K] = 7) Or (UKind[K] = 8) Or (UKind[K] = 10) Or (UKind[K] = 12) Or (UKind[K] = 13) Then Exit;
  If (UKind[K] <> 14) And (UICls[K] <> 3) And (UCls[K] <> 3) And (VenIdx(UVid[K]) < 0) Then Exit;
  { configuration : interface HID et longueur du descripteur de rapport }
  R := UsbCtl(H, $80, 6, $0200, 0, 9, LongInt(@Cfg));
  If R < 9 Then Exit;
  Tot := Cfg[2] Or (Cfg[3] Shl 8);
  If Tot > SizeOf(Cfg) Then Tot := SizeOf(Cfg);
  R := UsbCtl(H, $80, 6, $0200, 0, Tot, LongInt(@Cfg));
  If R < 9 Then Exit;
  Tot := R;
  P := 0; IfN := -1; ICls := 0; RepLen := 0; Found := False;
  While (P + 1 < Tot) And Not Found Do
  Begin
    L := Cfg[P]; T := Cfg[P + 1];
    If L < 2 Then Break;
    If (T = 4) And (P + 8 < Tot) Then
    Begin
      IfN := Cfg[P + 2]; ICls := Cfg[P + 5];
    End
    Else If (T = $21) And (ICls = 3) And (P + 8 < Tot) And (Cfg[P + 6] = $22) Then
    Begin
      RepLen := Cfg[P + 7] Or (Cfg[P + 8] Shl 8);
      { premiere interface HID dont le descripteur est un UPS }
      If (RepLen > 0) And (RepLen <= DescMax) Then
      Begin
        R := UsbCtl(H, $81, 6, $2200, IfN, RepLen, LongInt(@Desc));
        If R > 0 Then
        Begin
          { application : premiere collection de niveau 0 }
          J := 0; App := 0;
          While (J + 2 < R) And (App = 0) Do
          Begin
            If (Desc[J] = $05) And (Desc[J + 2] = $09) And (J + 4 < R) And (Desc[J + 4] = $A1) Then
              App := (Desc[J + 1] Shl 16) Or Desc[J + 3];
            If (Desc[J] = $06) And (J + 3 < R) Then
              If (Desc[J + 3] = $09) And (J + 5 < R) And (Desc[J + 5] = $A1) Then
                App := ((Desc[J + 1] Or (Desc[J + 2] Shl 8)) Shl 16) Or Desc[J + 4];
            Inc(J);
          End;
          If IsPowerApp(App) Then
          Begin
            Found := True;
            RepLen := R;
          End;
        End;
      End;
    End;
    P := P + L;
  End;
  If Not Found Then Exit;
  If NUps >= MaxUps Then Exit;
  { un UPS perdu qui revient (meme VID, PID, numero de serie) garde sa place }
  U := -1;
  For J := 0 To NUps - 1 Do
    If (U < 0) And (Ups[J].Bus = BUS_USB) And (Ups[J].Hdl = 0) And (Ups[J].Vid = UVid[K]) And
       (Ups[J].Pid = UPid[K]) And (Ups[J].Serial = USer[K]) Then U := J;
  If U < 0 Then
  Begin
    U := NUps;
    Inc(NUps);
    ResetUps(U);
    Ups[U].PComm := 1;
    LogAdd('UPS USB d'#130'tect'#130' : ' + Hex4(UVid[K]) + ':' + Hex4(UPid[K]) + ' ' + UManu[K] + ' ' + UProd[K]);
  End
  Else LogAdd('UPS USB rebranch'#130' : ' + Hex4(UVid[K]) + ':' + Hex4(UPid[K]));
  Ups[U].Bus := BUS_USB;
  Ups[U].Hdl := H; Ups[U].IfNum := IfN; Ups[U].Vid := UVid[K]; Ups[U].Pid := UPid[K]; Ups[U].UsbI := K;
  Ups[U].Manu := UManu[K]; Ups[U].Model := UProd[K]; Ups[U].Serial := USer[K];
  If (Ups[U].Manu = '') And (VenIdx(UVid[K]) >= 0) Then Ups[U].Manu := VenName[VenIdx(UVid[K])];
  Ups[U].DescLen := RepLen;
  Ups[U].Comm := 0; Ups[U].Fails := 0; Ups[U].StrDone := 0;
  { champs : on reprend la table depuis la fin (un rebranchement ajoute) }
  App := HidParse(U, RepLen);
  BuildRids(U);
  Ups[U].RidPos := Ups[U].NRid;
  Ups[U].ST0 := MsNow - 100000;
  { point d'interruption (rapports d'entree), s'il existe }
  Ups[U].IntQ := 0; IPendN := 0;
  { une seule file d'attente des rapports d'entree (IPend) : un UPS }
  For J := 0 To NUps - 1 Do
    If (J <> U) And (Ups[J].IntQ > 0) Then IPendN := -1;
  If IPendN < 0 Then IPendN := 0
  Else If (FnIntOpen <> 0) And (FnIntRead <> 0) Then
  Begin
    Ups[U].IntQ := DCall(FnIntOpen, H, 0, 0, 0, 0, 0, 0);
    If Ups[U].IntQ < 0 Then Ups[U].IntQ := 0;
  End;
  ProbeUsb := True;
  Dirty := True;
End;

Procedure ProbeUsbAll;
Var K : LongInt;
Begin
  For K := 0 To NUsb - 1 Do
    If ProbeUsb(K) Then;
End;

{ ouvre la pile USB (GpOpen : prend les controleurs au BIOS) }
Procedure OpenUsb;
Begin
  If DllState = 0 Then LoadDll;
  If DllState <> 2 Then Exit;
  If Not UsbOpened Then
  Begin
    OpenRc := DCall(FnOpen, 0, 0, 0, 0, 0, 0, 0);
    UsbOpened := True;
    If OpenRc < 0 Then LogAdd('GAMEPAD.DLL : GpOpen = ' + IStr(OpenRc));
  End;
End;

Procedure UsbRescan;
Begin
  If Not DllReady Then Exit;
  If FnPoll <> 0 Then Dummy := DCall(FnPoll, 0, 0, 0, 0, 0, 0, 0);
  ReadUsb;
  ProbeUsbAll;
End;

{ ==================================================================== }
{ UPS serie : Megatec Q1 et APC smart                                    }
{ ==================================================================== }

{ nombre decimal ("227.0", "018", "0045:") -> centiemes ; NA si rien }
Function Dec100(S : String) : LongInt;
Var K, V, F, NF, Sg : LongInt; Any, Dot : Boolean;
Begin
  V := 0; F := 0; NF := 0; Any := False; Dot := False; Sg := 1;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = '-') And Not Any Then Sg := -1
    Else If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      Any := True;
      If Dot Then
      Begin
        If NF < 2 Then
        Begin
          F := F * 10 + Ord(S[K]) - 48;
          Inc(NF);
        End;
      End
      Else If V < 10000000 Then V := V * 10 + Ord(S[K]) - 48;
    End
    Else If (S[K] = '.') Or (S[K] = ',') Then Dot := True
    Else If Any Then Break;
  End;
  If Not Any Then
  Begin
    Dec100 := NA;
    Exit;
  End;
  While NF < 2 Do
  Begin
    F := F * 10;
    Inc(NF);
  End;
  Dec100 := Sg * (V * 100 + F);
End;

Function C2D(V : LongInt) : LongInt;
Begin
  If V = NA Then C2D := NA
  Else If V >= 0 Then C2D := (V + 5) Div 10
  Else C2D := -((-V + 5) Div 10);
End;

{ mot N (1..) d'une ligne separee par des espaces }
Function Word0(S : String; N : LongInt) : String;
Var K, C : LongInt; W : String;
Begin
  W := ''; C := 0;
  K := 1;
  While K <= Length(S) Do
  Begin
    While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
    If K > Length(S) Then Break;
    Inc(C);
    W := '';
    While (K <= Length(S)) And (S[K] <> ' ') Do
    Begin
      W := W + S[K];
      Inc(K);
    End;
    If C = N Then
    Begin
      Word0 := W;
      Exit;
    End;
  End;
  Word0 := '';
End;

{ charge estimee d'apres la tension de la batterie (plomb : 1,83 V par
  element vide, 2,25 V plein) }
Procedure EstCharge(U : LongInt);
Var Cells, Vc, C : LongInt;
Begin
  If (Ups[U].Val[V_VBAT] = NA) Or (Ups[U].Val[V_VBAT] <= 0) Then Exit;
  If (Ups[U].Val[V_VBATN] <> NA) And (Ups[U].Val[V_VBATN] >= 20) Then Cells := (Ups[U].Val[V_VBATN] + 10) Div 20
  Else If Ups[U].Val[V_VBAT] < 180 Then Cells := 6
  Else If Ups[U].Val[V_VBAT] < 350 Then Cells := 12
  Else Cells := 24;
  If Cells < 1 Then Cells := 1;
  Vc := (Ups[U].Val[V_VBAT] * 10) Div Cells;    { centiemes de volt par element }
  C := ((Vc - 183) * 1000) Div (225 - 183);
  If C < 0 Then C := 0;
  If C > 1000 Then C := 1000;
  Ups[U].Val[V_CHARGE] := C;
  Ups[U].ChargeEst := True;
End;

{ ligne Q1 : "(227.0 227.0 227.0 018 59.9 13.6 25.0 00001001" }
Function ParseQ1(U : LongInt; S : String) : Boolean;
Var B : String; V, K, Cells : LongInt;
Begin
  ParseQ1 := False;
  If (Length(S) < 30) Or (S[1] <> '(') Then Exit;
  S := Copy(S, 2, 255);
  B := Word0(S, 8);
  If Length(B) < 8 Then Exit;
  For K := 1 To 8 Do
    If (B[K] <> '0') And (B[K] <> '1') Then Exit;
  Ups[U].Val[V_VIN] := C2D(Dec100(Word0(S, 1)));
  Ups[U].Val[V_VOUT] := C2D(Dec100(Word0(S, 3)));
  V := Dec100(Word0(S, 4));
  If V <> NA Then Ups[U].Val[V_LOAD] := V Div 10;
  Ups[U].Val[V_FIN] := C2D(Dec100(Word0(S, 5)));
  V := Dec100(Word0(S, 6));
  If V <> NA Then
  Begin
    { par element si moins de 3 V }
    If V < 300 Then
    Begin
      If (Ups[U].Val[V_VBATN] <> NA) And (Ups[U].Val[V_VBATN] >= 20) Then Cells := (Ups[U].Val[V_VBATN] + 10) Div 20
      Else Cells := 6;
      V := V * Cells;
    End;
    Ups[U].Val[V_VBAT] := C2D(V);
  End;
  V := Dec100(Word0(S, 7));
  If V <> NA Then Ups[U].Val[V_TEMP] := C2D(V);
  { b7 secteur coupe ... b0 alarme sonore }
  If B[1] = '1' Then Ups[U].Flg[F_AC] := 0 Else Ups[U].Flg[F_AC] := 1;
  Ups[U].Flg[F_LOW] := Ord(B[2] = '1');
  Ups[U].Flg[F_BOOST] := Ord(B[3] = '1');
  Ups[U].Flg[F_FAULT] := Ord(B[4] = '1');
  Ups[U].Flg[F_TESTING] := Ord(B[6] = '1');
  Ups[U].Flg[F_SHUT] := Ord(B[7] = '1');
  If B[8] = '1' Then Ups[U].Val[V_BEEP] := 2 Else Ups[U].Val[V_BEEP] := 1;
  Ups[U].Flg[F_DIS] := Ord(B[1] = '1');
  EstCharge(U);
  ParseQ1 := True;
End;

{ reponse d'une commande serie }
Procedure SerGot(U : LongInt; C, S : String);
Var V, F : LongInt;
Begin
  If Ups[U].Bus = BUS_MEGATEC Then
  Begin
    If C = 'Q1' Then
    Begin
      If ParseQ1(U, S) Then
      Begin
        Ups[U].SMiss := 0; Ups[U].LastOk := MsNow; Ups[U].Comm := 1; Inc(Ups[U].Reads);
      End
      Else Inc(Ups[U].Errs);
    End
    Else If (C = 'F') And (Length(S) > 10) And (S[1] = '#') Then
    Begin
      { "#220.0 000 024.0 50.0" : tension, courant, batterie, frequence nominales }
      S := Copy(S, 2, 255);
      Ups[U].Val[V_VNOM] := C2D(Dec100(Word0(S, 1)));
      Ups[U].Val[V_VBATN] := C2D(Dec100(Word0(S, 3)));
      Inc(Ups[U].Reads);
    End
    Else If (C = 'I') And (Length(S) > 10) And (S[1] = '#') Then
    Begin
      { "#Societe(15) Modele(10) Version(10)" }
      Ups[U].Manu := Trim0(Copy(S, 2, 15));
      Ups[U].Model := Trim0(Copy(S, 18, 10));
      Ups[U].Firm := Trim0(Copy(S, 29, 10));
      Inc(Ups[U].Reads);
    End;
  End
  Else If Ups[U].Bus = BUS_APC Then
  Begin
    If (S = 'NA') Or (S = '') Then Exit;
    Ups[U].SMiss := 0; Ups[U].LastOk := MsNow; Ups[U].Comm := 1; Inc(Ups[U].Reads);
    If C = #1 Then Ups[U].Model := Copy(S, 1, 40)
    Else If C = 'n' Then Ups[U].Serial := Copy(S, 1, 40)
    Else If C = 'b' Then Ups[U].Firm := Copy(S, 1, 40)
    Else If C = 'f' Then Ups[U].Val[V_CHARGE] := C2D(Dec100(S))
    Else If C = 'j' Then
    Begin
      V := Dec100(S);
      If V <> NA Then Ups[U].Val[V_RUNTIME] := (V Div 100) * 60;
    End
    Else If C = 'L' Then Ups[U].Val[V_VIN] := C2D(Dec100(S))
    Else If C = 'O' Then Ups[U].Val[V_VOUT] := C2D(Dec100(S))
    Else If C = 'P' Then Ups[U].Val[V_LOAD] := C2D(Dec100(S))
    Else If C = 'F' Then Ups[U].Val[V_FIN] := C2D(Dec100(S))
    Else If C = 'B' Then Ups[U].Val[V_VBAT] := C2D(Dec100(S))
    Else If C = 'C' Then Ups[U].Val[V_TEMP] := C2D(Dec100(S))
    Else If C = 'g' Then Ups[U].Val[V_VBATN] := C2D(Dec100(S))
    Else If C = 'Q' Then
    Begin
      F := 0;
      For V := 1 To Length(S) Do
        If S[V] In ['0'..'9'] Then F := F * 16 + Ord(S[V]) - 48
        Else If UpCase(S[V]) In ['A'..'F'] Then F := F * 16 + Ord(UpCase(S[V])) - 55;
      Ups[U].Flg[F_AC] := Ord((F And $08) <> 0);
      If (F And $10) <> 0 Then Ups[U].Flg[F_AC] := 0;
      Ups[U].Flg[F_DIS] := Ord((F And $10) <> 0);
      Ups[U].Flg[F_LOW] := Ord((F And $40) <> 0);
      Ups[U].Flg[F_REPL] := Ord((F And $80) <> 0);
      Ups[U].Flg[F_OVER] := Ord((F And $20) <> 0);
      Ups[U].Flg[F_BOOST] := Ord((F And $04) <> 0);
      Ups[U].Flg[F_BUCK] := Ord((F And $02) <> 0);
    End;
  End;
  Dirty := True;
End;

{ commande N du cycle de lecture ('' : fin du cycle) }
Function SerCmdAt(U, N : LongInt) : String;
Const ApcCyc : String[9] = 'QfjLOPFBC';
Begin
  SerCmdAt := '';
  If Ups[U].Bus = BUS_MEGATEC Then
  Begin
    If Ups[U].StrDone = 0 Then
    Begin
      Case N Of
        0 : SerCmdAt := 'F';
        1 : SerCmdAt := 'I';
        2 : SerCmdAt := 'Q1';
      End;
    End
    Else If N = 0 Then SerCmdAt := 'Q1';
  End
  Else If Ups[U].Bus = BUS_APC Then
  Begin
    If Ups[U].StrDone = 0 Then
    Begin
      Case N Of
        0 : SerCmdAt := #1;
        1 : SerCmdAt := 'n';
        2 : SerCmdAt := 'b';
        3 : SerCmdAt := 'g';
      Else
        If N - 4 < 9 Then SerCmdAt := ApcCyc[N - 4 + 1];
      End;
    End
    Else If N < 9 Then SerCmdAt := ApcCyc[N + 1];
  End;
End;

{ commande demandee par l'utilisateur (essai, alarme), envoyee au tour suivant }
Var SerUser : Array[0..MaxUps - 1] Of String[8];

Procedure SerTick(U : LongInt);
Var B, T : LongInt; C : String;
Begin
  B := ComBases[Ups[U].Com];
  T := MsNow;
  If Ups[U].SBusy <> 0 Then
  Begin
    If UartRecv(B, Ups[U].SBuf) Then
    Begin
      Ups[U].SBusy := 0;
      SerGot(U, Ups[U].SCmd, Ups[U].SBuf);
    End
    Else If T - Ups[U].ST0 > 1000 Then
    Begin
      Ups[U].SBusy := 0;
      { les commandes T, Q (Megatec) et W (APC) peuvent ne rien rendre }
      If (Ups[U].SCmd = 'Q1') Or ((Ups[U].Bus = BUS_APC) And (Ups[U].SCmd = 'Q')) Then
      Begin
        Inc(Ups[U].SMiss);
        Inc(Ups[U].Errs);
        If Ups[U].SMiss >= 3 Then Ups[U].Comm := 2;
        Dirty := True;
      End;
    End;
    Exit;
  End;
  If SerUser[U] <> '' Then
  Begin
    C := SerUser[U];
    SerUser[U] := '';
  End
  Else
  Begin
    C := SerCmdAt(U, Ups[U].SNext);
    If C = '' Then
    Begin
      If Ups[U].StrDone = 0 Then Ups[U].StrDone := 1;
      If T - Ups[U].SStep < OptPoll * 1000 Then Exit;
      Ups[U].SStep := T;
      Ups[U].SNext := 0;
      C := SerCmdAt(U, 0);
      If C = '' Then Exit;
    End;
    Inc(Ups[U].SNext);
  End;
  UartFlush(B);
  If Ups[U].Bus = BUS_MEGATEC Then UartSend(B, C + #13) Else UartSend(B, C);
  Ups[U].SCmd := C;
  Ups[U].SBuf := '';
  Ups[U].SBusy := 1;
  Ups[U].ST0 := T;
End;

Procedure AddSerial(Com, Bus : LongInt; Line : String);
Var U : LongInt;
Begin
  If NUps >= MaxUps Then Exit;
  U := NUps;
  Inc(NUps);
  ResetUps(U);
  Ups[U].Bus := Bus; Ups[U].Com := Com;
  Ups[U].SNext := 0; Ups[U].SStep := MsNow; Ups[U].PComm := 1;
  SerUser[U] := '';
  If Bus = BUS_MEGATEC Then
  Begin
    Ups[U].CanTest := True; Ups[U].CanMute := True;
    If ParseQ1(U, Line) Then
    Begin
      Ups[U].Comm := 1; Ups[U].LastOk := MsNow; Inc(Ups[U].Reads);
    End;
    LogAdd('UPS d'#130'tect'#130' sur COM' + IStr(Com) + ' (protocole Megatec Q1)');
  End
  Else
  Begin
    Ups[U].CanTest := True; Ups[U].CanMute := False;
    Ups[U].Manu := 'APC';
    LogAdd('UPS d'#130'tect'#130' sur COM' + IStr(Com) + ' (protocole APC smart)');
  End;
  Dirty := True;
End;

{ ==================================================================== }
{ Detection                                                             }
{ ==================================================================== }

Function ComWanted(C : LongInt) : Boolean;
Var K : LongInt; R : Boolean;
Begin
  R := OptCom[C];
  If TestMode Then R := (C <> 1) And ((TestPort = 0) Or (TestPort = C));
  If (TestPort <> 0) And (C <> TestPort) Then R := False;
  If TestMode And (C = 1) Then R := False;
  For K := 0 To NUps - 1 Do
    If ((Ups[K].Bus = BUS_MEGATEC) Or (Ups[K].Bus = BUS_APC)) And (Ups[K].Com = C) Then R := False;
  ComWanted := R;
End;

Procedure CloseAll;
Var K : LongInt;
Begin
  For K := 0 To NUps - 1 Do
    If (Ups[K].Bus = BUS_USB) And (Ups[K].Hdl <> 0) And (Ups[K].IntQ > 0) And (FnIntClose <> 0) Then
      Dummy := DCall(FnIntClose, Ups[K].Hdl, 0, 0, 0, 0, 0, 0);
  For K := 0 To NUps - 1 Do
  Begin
    Ups[K].Hdl := 0; Ups[K].IntQ := 0;
  End;
End;

Procedure StartDetect;
Var K : LongInt;
Begin
  If DemoOn Then Exit;
  CloseAll;
  NUps := 0; Sel := 0; NTried := 0; NFldAll := 0;
  For K := 1 To 4 Do ComState[K] := 0;
  DetState := 1; DetT0 := MsNow; DetUsbPass := 0; DetCom := 1; DetStep := 0;
  DetMsg := 'D'#130'tection des UPS...';
  LogAdd('D'#130'tection des UPS');
  Dirty := True;
End;

Var DetBuf : String[80];

{ un pas de la detection (minuterie de 100 ms, ou boucle de /TEST) }
Procedure DetTick;
Var T, B, K : LongInt; S : String;
Begin
  T := MsNow;
  If DetState = 1 Then
  Begin
    If Not OptUsb Then
    Begin
      DetState := 2;
      Exit;
    End;
    OpenUsb;
    If Not DllReady Then
    Begin
      DetState := 2;
      Exit;
    End;
    { l'enumeration de GAMEPAD.DLL suit son ouverture : quatre passages
      (0 ; 0,8 ; 1,6 et 2,5 s) }
    If ((DetUsbPass = 0) Or ((DetUsbPass = 1) And (T - DetT0 >= 800)) Or
        ((DetUsbPass = 2) And (T - DetT0 >= 1600)) Or ((DetUsbPass = 3) And (T - DetT0 >= 2500))) Then
    Begin
      DetMsg := 'D'#130'tection : bus USB (HID Power Device)...';
      UsbRescan;
      Inc(DetUsbPass);
      Dirty := True;
    End;
    If DetUsbPass >= 4 Then
    Begin
      DetState := 2; DetCom := 1; DetStep := 0;
    End;
    Exit;
  End;
  If DetState = 2 Then
  Begin
    If DetCom > 4 Then
    Begin
      DetState := 0;
      LastUsbScan := T;
      If NUps = 0 Then LogAdd('D'#130'tection termin'#130'e : aucun UPS trouv'#130)
      Else LogAdd('D'#130'tection termin'#130'e : ' + IStr(NUps) + ' UPS trouv'#130'(s)');
      DetMsg := '';
      Dirty := True;
      Exit;
    End;
    B := ComBases[DetCom];
    Case DetStep Of
      0 :
        Begin
          If Not ComWanted(DetCom) Then
          Begin
            If (DetCom = 1) And (ComState[1] = 0) Then ComState[1] := 5;
            Inc(DetCom);
            Exit;
          End;
          If Not UartProbe(B) Then
          Begin
            ComState[DetCom] := 1;
            Inc(DetCom);
            Exit;
          End;
          UartSetup(B);
          UartSend(B, 'Q1'#13);
          DetMsg := 'D'#130'tection : COM' + IStr(DetCom) + ' (Megatec Q1)...';
          DetBuf := ''; DetT0 := T; DetStep := 1;
          Dirty := True;
        End;
      1, 2 :
        Begin
          S := DetBuf;
          If UartRecv(B, S) Then
          Begin
            If (DetStep = 1) And (Length(S) >= 30) And (S[1] = '(') Then
            Begin
              ComState[DetCom] := 3;
              AddSerial(DetCom, BUS_MEGATEC, S);
              Inc(DetCom); DetStep := 0;
              Exit;
            End;
            If (DetStep = 2) And (Pos('SM', S) > 0) Then
            Begin
              ComState[DetCom] := 4;
              AddSerial(DetCom, BUS_APC, S);
              Inc(DetCom); DetStep := 0;
              Exit;
            End;
            S := '';
          End;
          DetBuf := S;
          If T - DetT0 > 700 Then
          Begin
            If DetStep = 1 Then
            Begin
              UartFlush(B);
              UartSend(B, 'Y');
              DetMsg := 'D'#130'tection : COM' + IStr(DetCom) + ' (APC smart)...';
              DetBuf := ''; DetT0 := T; DetStep := 2;
              Dirty := True;
            End
            Else
            Begin
              ComState[DetCom] := 2;
              Inc(DetCom); DetStep := 0;
            End;
          End;
        End;
    End;
  End;
End;

{ ==================================================================== }
{ Mode demonstration (donnees simulees)                                 }
{ ==================================================================== }

Procedure DemoSetup;
Begin
  NUps := 1; Sel := 0; NFldAll := 0;
  ResetUps(0);
  Ups[0].Bus := BUS_DEMO;
  Ups[0].Manu := 'D'#130'monstration';
  Ups[0].Model := 'UPS simul'#130' 1500 VA';
  Ups[0].Serial := 'DEMO-0001';
  Ups[0].Firm := 'simul'#130;
  Ups[0].Chem := 'PbAc (simul'#130')';
  Ups[0].CanTest := True; Ups[0].CanMute := True;
  Ups[0].Comm := 1; Ups[0].PComm := 1; Ups[0].LastOk := MsNow;
  Ups[0].Val[V_CHARGE] := 1000;
  Ups[0].Val[V_VBATN] := 240; Ups[0].Val[V_VNOM] := 1200;
  Ups[0].Val[V_PNOM] := 9000; Ups[0].Val[V_VANOM] := 15000;
  Ups[0].Val[V_LOWLIM] := 100; Ups[0].Val[V_LOWRUN] := 300;
  Ups[0].Val[V_BEEP] := 2;
  DemoT := 0; DemoOut := False;
  LogAdd('Mode d'#130'monstration : UPS simul'#130' (donn'#130'es simul'#130'es)');
End;

Procedure DemoTick;
Var C, L : LongInt;
Begin
  Inc(DemoT);
  C := Ups[0].Val[V_CHARGE];
  L := 230 + ((DemoT * 7) Mod 23) - 11 + Rnd(9) - 4;
  If DemoOut Then
  Begin
    C := C - 10;
    If C < 0 Then C := 0;
    Ups[0].Val[V_VIN] := 0;
    Ups[0].Val[V_FIN] := 0;
    Ups[0].Val[V_VBAT] := 228 + (C * 22) Div 1000 - Rnd(3);
    L := L + 20;
  End
  Else
  Begin
    If C < 1000 Then C := C + 3;
    If C > 1000 Then C := 1000;
    Ups[0].Val[V_VIN] := 1196 + ((DemoT * 3) Mod 17) - 8 + Rnd(5) - 2;
    Ups[0].Val[V_FIN] := 599 + Rnd(3);
    If C < 1000 Then Ups[0].Val[V_VBAT] := 274 + Rnd(3) Else Ups[0].Val[V_VBAT] := 272 + Rnd(2);
  End;
  Ups[0].Val[V_CHARGE] := C;
  Ups[0].Val[V_LOAD] := L;
  Ups[0].Val[V_VOUT] := 1200 + Rnd(5) - 2;
  Ups[0].Val[V_FOUT] := 600;
  Ups[0].Val[V_POWER] := (9000 * L) Div 1000;
  Ups[0].Val[V_TEMP] := 268 + ((DemoT Div 20) Mod 6) + Rnd(2);
  { autonomie : 40 min a 23 % de charge, batterie pleine }
  Ups[0].Val[V_RUNTIME] := (C * 2400 * 230) Div (1000 * L);
  If DemoOut Then Ups[0].Flg[F_AC] := 0 Else Ups[0].Flg[F_AC] := 1;
  Ups[0].Flg[F_DIS] := Ord(DemoOut);
  Ups[0].Flg[F_CHG] := Ord(Not DemoOut And (C < 1000));
  Ups[0].Flg[F_FULL] := Ord(C >= 1000);
  Ups[0].Flg[F_LOW] := Ord(DemoOut And ((C <= 100) Or (Ups[0].Val[V_RUNTIME] <= 300)));
  Ups[0].Flg[F_REPL] := 0;
  Ups[0].Flg[F_OVER] := 0;
  If Ups[0].Flg[F_TESTING] = 1 Then
  Begin
    Inc(Ups[0].SMiss);
    If Ups[0].SMiss >= 8 Then Ups[0].Flg[F_TESTING] := 0;
  End
  Else Ups[0].Flg[F_TESTING] := 0;
  Ups[0].LastOk := MsNow;
  Inc(Ups[0].Reads);
  Dirty := True;
End;

{ ==================================================================== }
{ Reglages (C:\UPS.INI)                                                 }
{ ==================================================================== }

Procedure DefaultOpts;
Begin
  OptLowPct := 30; OptLowMin := 5; OptDelay := 60; OptPoll := 2;
  OptUseUpsLow := True; OptShut := False; OptBeep := True; OptFront := True; OptUsb := True;
  OptCom[1] := False; OptCom[2] := True; OptCom[3] := True; OptCom[4] := True;
End;

Function B01(B : Boolean) : String;
Begin
  If B Then B01 := '1' Else B01 := '0';
End;

Procedure SaveOpts;
Var F : Text; K : LongInt;
Begin
  If TestMode Then Exit;
  Assign(F, 'C:\UPS.INI');
  Rewrite(F);
  If IOResult <> 0 Then
  Begin
    OptMsg := 'Impossible d'''#130'crire C:\UPS.INI';
    OptMsgT := MsNow;
    Exit;
  End;
  WriteLn(F, '; UPS - reglages (OS2-Zero)');
  WriteLn(F, '[UPS]');
  WriteLn(F, 'SeuilCharge=' + IStr(OptLowPct));
  WriteLn(F, 'SeuilAutonomie=' + IStr(OptLowMin));
  WriteLn(F, 'SignalUPS=' + B01(OptUseUpsLow));
  WriteLn(F, 'Arret=' + B01(OptShut));
  WriteLn(F, 'Delai=' + IStr(OptDelay));
  WriteLn(F, 'Bip=' + B01(OptBeep));
  WriteLn(F, 'PremierPlan=' + B01(OptFront));
  WriteLn(F, 'USB=' + B01(OptUsb));
  For K := 1 To 4 Do WriteLn(F, 'COM' + IStr(K) + '=' + B01(OptCom[K]));
  WriteLn(F, 'Lecture=' + IStr(OptPoll));
  Close(F);
  If IOResult = 0 Then OptMsg := 'R'#130'glages enregistr'#130's dans C:\UPS.INI'
  Else OptMsg := 'Impossible d'''#130'crire C:\UPS.INI';
  OptMsgT := MsNow;
End;

Function Clip(V, A, B : LongInt) : LongInt;
Begin
  If V < A Then V := A;
  If V > B Then V := B;
  Clip := V;
End;

Procedure LoadOpts;
Var F : Text; S, K, V : String; P, N, E : LongInt;
Begin
  DefaultOpts;
  Assign(F, 'C:\UPS.INI');
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    P := Pos('=', S);
    If (P < 2) Or (S[1] = ';') Then Continue;
    K := UpStr(Trim0(Copy(S, 1, P - 1)));
    V := Trim0(Copy(S, P + 1, 255));
    Val(V, N, E);
    If E <> 0 Then Continue;
    If K = 'SEUILCHARGE' Then OptLowPct := Clip(N, 5, 95)
    Else If K = 'SEUILAUTONOMIE' Then OptLowMin := Clip(N, 1, 60)
    Else If K = 'SIGNALUPS' Then OptUseUpsLow := N <> 0
    Else If K = 'ARRET' Then OptShut := N <> 0
    Else If K = 'DELAI' Then OptDelay := Clip(N, 10, 600)
    Else If K = 'BIP' Then OptBeep := N <> 0
    Else If K = 'PREMIERPLAN' Then OptFront := N <> 0
    Else If K = 'USB' Then OptUsb := N <> 0
    Else If K = 'COM1' Then OptCom[1] := N <> 0
    Else If K = 'COM2' Then OptCom[2] := N <> 0
    Else If K = 'COM3' Then OptCom[3] := N <> 0
    Else If K = 'COM4' Then OptCom[4] := N <> 0
    Else If K = 'LECTURE' Then OptPoll := Clip(N, 1, 30);
  End;
  Close(F);
  N := IOResult;
End;

{ ==================================================================== }
{ Journal : enregistrement                                              }
{ ==================================================================== }

{ ajoute a C:\UPS.LOG les lignes pas encore enregistrees ; rend l'erreur }
Function SaveLog : LongInt;
Var F : Text; K, E : LongInt;
Begin
  Assign(F, 'C:\UPS.LOG');
  Append(F);
  E := IOResult;
  If E <> 0 Then
  Begin
    Rewrite(F);
    E := IOResult;
  End;
  If E <> 0 Then
  Begin
    SaveLog := E;
    Exit;
  End;
  If DemoOn Then WriteLn(F, '--- UPS (OS2-Zero) : MODE DEMONSTRATION, donnees simulees ---')
  Else WriteLn(F, '--- UPS (OS2-Zero) ---');
  For K := LogSaved To LogN - 1 Do WriteLn(F, LogL[(LogHead + K) Mod MaxLog]);
  Close(F);
  E := IOResult;
  If E = 0 Then LogSaved := LogN;
  SaveLog := E;
End;

{ ==================================================================== }
{ Echantillons, evenements, alerte                                      }
{ ==================================================================== }

Procedure Sample;
Var U, P, V : LongInt;
Begin
  For U := 0 To NUps - 1 Do
  Begin
    P := Ups[U].HPos;
    If Ups[U].Comm = 1 Then
    Begin
      V := Ups[U].Val[V_CHARGE];
      If V = NA Then Ups[U].HCh[P] := 255 Else Ups[U].HCh[P] := Clip((V + 5) Div 10, 0, 100);
      V := Ups[U].Val[V_LOAD];
      If V = NA Then Ups[U].HLd[P] := 255 Else Ups[U].HLd[P] := Clip((V + 5) Div 10, 0, 200);
      V := Ups[U].Val[V_VIN];
      If V = NA Then Ups[U].HVi[P] := 0 Else Ups[U].HVi[P] := Clip(V, 0, 6000) + 1;
      Ups[U].HFl[P] := Ord(OnBat(U) = 1);
    End
    Else
    Begin
      Ups[U].HCh[P] := 255; Ups[U].HLd[P] := 255; Ups[U].HVi[P] := 0; Ups[U].HFl[P] := 0;
    End;
    Ups[U].HPos := (P + 1) Mod HistN;
    If Ups[U].NSamp < HistN Then Inc(Ups[U].NSamp);
  End;
End;

Procedure Beep(N : LongInt);
Var K : LongInt;
Begin
  If Not OptBeep Or TestMode Then Exit;
  For K := 1 To N Do
  Begin
    Dummy := DosBeep(880, 120);
    If K < N Then Dummy := DosSleep(60);
  End;
End;

Procedure ToFront;
Begin
  If OptFront And (MainFr <> 0) Then
    Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE Or SWP_RESTORE);
End;

Procedure Update; Forward;
Procedure Quit; Forward;

{ arret propre du systeme : l'API du noyau de l'objet Arret du bureau }
Procedure SystemShutdown;
Var E : LongInt;
Begin
  If DemoOn Then
  Begin
    LogAdd('D'#130'monstration : l''arr'#136't du syst'#138'me n''est pas ex'#130'cut'#130);
    CountOn := False; Cancelled := True;
    Dirty := True;
    Exit;
  End;
  LogAdd('Arr'#136't du syst'#138'me (batterie faible)');
  E := SaveLog;
  CountOn := False;
  ShutDone := True;
  Update;
  If TimersOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_TICK);
    Dummy := WinStopTimer(Hab, MainCl, TM_SEC);
    TimersOn := False;
  End;
  Dummy := DosShutdown(0);
  Dummy := DosSleep(700);
  { mise hors tension (ACPI, etat S5) ; si elle est impossible, on le dit }
  Dummy := KDiskCtl(16, 0, 0);
  BigLen := 0;
  BigAdd('L''arr'#136't du syst'#138'me est termin'#130' (batterie faible).'#10#10);
  BigAdd('Vous pouvez maintenant mettre l''ordinateur hors tension,'#10);
  BigAdd('ou appuyer sur Ctrl+Alt+Suppr pour red'#130'marrer.');
  Inc(InDlg);
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z('UPS'), 0, MB_OK Or MB_ICONEXCLAMATION Or MB_MOVEABLE);
  Dec(InDlg);
  Quit;
End;

Procedure CancelShutdown;
Begin
  If Not CountOn Then Exit;
  CountOn := False; Cancelled := True;
  LogAdd('Arr'#136't du syst'#138'me annul'#130' par l''utilisateur');
  Dirty := True;
End;

{ une fois par seconde : evenements de chaque UPS, alerte, compte a rebours }
Procedure CheckAlerts;
Var U, B, Any, AnyLow, LowU, BatU, V : LongInt; N, S : String; WasAlert, WasLow : Boolean;
Begin
  Any := 0; AnyLow := 0; LowU := -1; BatU := -1;
  For U := 0 To NUps - 1 Do
  Begin
    If NUps > 1 Then N := ' (' + UpsName(U) + ')' Else N := '';
    If (Ups[U].Comm <> Ups[U].PComm) And (Ups[U].Comm <> 0) Then
    Begin
      If Ups[U].Comm = 2 Then LogAdd('Liaison perdue avec l''UPS' + N)
      Else If Ups[U].PComm = 2 Then LogAdd('Liaison retrouv'#130'e avec l''UPS' + N);
      Ups[U].PComm := Ups[U].Comm;
    End;
    If Ups[U].Comm <> 1 Then Continue;
    B := OnBat(U);
    If (B >= 0) And (B <> Ups[U].PAc) Then
    Begin
      If B = 1 Then LogAdd('Coupure de courant : l''UPS fonctionne sur batterie' + N)
      Else If Ups[U].PAc = 1 Then LogAdd('Retour du secteur' + N)
      Else LogAdd('UPS sur secteur' + N);
      Ups[U].PAc := B;
    End;
    If B = 1 Then
    Begin
      Any := 1;
      If BatU < 0 Then BatU := U;
    End;
    V := Ord(IsLow(U));
    If V <> Ups[U].PLow Then
    Begin
      If V = 1 Then
      Begin
        S := 'Batterie faible';
        If Ups[U].Val[V_CHARGE] <> NA Then S := S + ' : charge ' + D10i(Ups[U].Val[V_CHARGE]) + ' %';
        If Ups[U].Val[V_RUNTIME] <> NA Then S := S + ', autonomie ' + DurS(Ups[U].Val[V_RUNTIME]);
        LogAdd(S + N);
      End
      Else If OnBat(U) = 1 Then LogAdd('Batterie de nouveau au-dessus du seuil' + N);
      Ups[U].PLow := V;
    End;
    If V = 1 Then
    Begin
      AnyLow := 1;
      If LowU < 0 Then LowU := U;
    End;
    V := Ups[U].Flg[F_REPL];
    If (V >= 0) And (V <> Ups[U].PRepl) Then
    Begin
      If V = 1 Then LogAdd('La batterie est '#133' remplacer' + N);
      Ups[U].PRepl := V;
    End;
    V := Ups[U].Flg[F_OVER];
    If (V >= 0) And (V <> Ups[U].POver) Then
    Begin
      If V = 1 Then LogAdd('Surcharge de la sortie de l''UPS' + N) Else LogAdd('Fin de la surcharge' + N);
      Ups[U].POver := V;
    End;
    V := Ups[U].Flg[F_TESTING];
    If (V >= 0) And (V <> Ups[U].PTest) Then
    Begin
      If V = 1 Then LogAdd('Essai de la batterie en cours' + N)
      Else If Ups[U].PTest = 1 Then
      Begin
        S := '';
        If Ups[U].Bus = BUS_USB Then
          Case Ups[U].Val[V_TEST] Of
            1 : S := ' : r'#130'ussi';
            2 : S := ' : avertissement';
            3 : S := ' : erreur';
            4 : S := ' : interrompu';
          End;
        LogAdd('Essai de la batterie termin'#130 + S + N);
      End;
      Ups[U].PTest := V;
    End;
  End;
  WasAlert := AlertOn; WasLow := LowOn;
  AlertOn := Any <> 0;
  LowOn := AnyLow <> 0;
  { UPS montre dans le bandeau : celui dont la batterie est faible,
    sinon le premier qui fonctionne sur batterie }
  If LowOn Then AlertUps := LowU
  Else If AlertOn Then AlertUps := BatU;
  If AlertOn And Not WasAlert Then
  Begin
    If (AlertUps >= 0) And (AlertUps < NUps) Then Sel := AlertUps;
    ToFront;
    Beep(1);
  End;
  If LowOn And Not WasLow Then
  Begin
    ToFront;
    Beep(2);
    If OptShut And Not Cancelled Then
    Begin
      CountOn := True;
      CountLeft := OptDelay;
      LogAdd('Arr'#136't du syst'#138'me dans ' + IStr(OptDelay) + ' s (Annuler : bouton ou '#144'chap)');
    End
    Else If Not OptShut Then LogAdd('Action : message seulement (l''arr'#136't automatique n''est pas coch'#130')');
  End;
  If Not AlertOn Then
  Begin
    If CountOn Then LogAdd('Retour du secteur : arr'#136't du syst'#138'me annul'#130);
    CountOn := False; Cancelled := False;
  End;
  If CountOn Then
  Begin
    Dec(CountLeft);
    If (CountLeft > 0) And (CountLeft Mod 10 = 0) Then Beep(1);
    If CountLeft <= 0 Then SystemShutdown;
  End;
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

{ texte en gras (deux passes) }
Procedure TxtB(X, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(X, Y, S, C);
  Txt(X + 1, Y, S, C);
End;

{ texte deux fois plus grand (chiffres des jauges) }
Procedure Txt2(X, Y : LongInt; S : String; C : LongInt);
Var I, R, K, B, Y0 : LongInt;
Begin
  If FontH = 0 Then Exit;
  Y0 := Y + (16 - FontH);
  For I := 1 To Length(S) Do
    If S[I] <> ' ' Then
      For R := 0 To FontH - 1 Do
      Begin
        B := Font[Ord(S[I]) * FontH + R];
        If B <> 0 Then
          For K := 0 To 7 Do
            If (B And ($80 Shr K)) <> 0 Then
              Box(X + (I - 1) * 16 + K * 2, Y0 + R * 2, X + (I - 1) * 16 + K * 2 + 1, Y0 + R * 2 + 1, C);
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

{ case a cocher d'OS/2 (carre creux, coche) }
Procedure CheckBox(X, Y : LongInt; On : Boolean; S : String);
Begin
  Box(X, Y + 2, X + 11, Y + 13, cWhite);
  Edge(X, Y + 2, X + 11, Y + 13, cDGray, cWhite);
  Edge(X + 1, Y + 3, X + 10, Y + 12, cBlack, cGray);
  If On Then
  Begin
    Line(X + 3, Y + 7, X + 5, Y + 10, cBlack);
    Line(X + 3, Y + 8, X + 5, Y + 11, cBlack);
    Line(X + 5, Y + 10, X + 9, Y + 4, cBlack);
    Line(X + 5, Y + 11, X + 9, Y + 5, cBlack);
  End;
  Txt(X + 18, Y, S, cBlack);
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

{ temoin rond (DEL) }
Procedure Led(X, Y, C : LongInt);
Begin
  Box(X + 2, Y, X + 7, Y + 9, C);
  Box(X, Y + 2, X + 9, Y + 7, C);
  Box(X + 1, Y + 1, X + 8, Y + 8, C);
  Pix(X + 3, Y + 2, cWhite); Pix(X + 2, Y + 3, cWhite);
  HLine(X + 2, X + 7, Y - 1, cDGray); HLine(X + 2, X + 7, Y + 10, cWhite);
  VLine(X - 1, Y + 2, Y + 7, cDGray); VLine(X + 10, Y + 2, Y + 7, cWhite);
End;

{ petit boitier d'UPS (logo des onglets) : X, Y coin haut gauche, 22 x 20 }
Procedure UpsLogo(X, Y : LongInt; Lit : Boolean);
Var C : LongInt;
Begin
  Box(X, Y + 2, X + 17, Y + 19, cDGray);
  Box(X + 1, Y + 3, X + 16, Y + 18, cGray);
  HLine(X, X + 17, Y + 2, cWhite); VLine(X, Y + 2, Y + 19, cWhite);
  If Lit Then C := cGreen Else C := cDGreen;
  Box(X + 3, Y + 5, X + 6, Y + 7, C);
  Box(X + 3, Y + 15, X + 14, Y + 16, cDGray);
  { eclair jaune }
  Line(X + 12, Y + 4, X + 9, Y + 9, cYellow);
  Line(X + 9, Y + 9, X + 12, Y + 9, cYellow);
  Line(X + 12, Y + 9, X + 9, Y + 14, cYellow);
  Line(X + 13, Y + 4, X + 10, Y + 9, cYellow);
  Line(X + 13, Y + 9, X + 10, Y + 14, cYellow);
  { cordon et prise }
  HLine(X + 18, X + 20, Y + 12, cBlack);
  Box(X + 20, Y + 9, X + 22, Y + 15, cBlack);
End;

{ grande prise (sur secteur) dans un carre de 64 x 56 }
Procedure DrawPlug(X, Y : LongInt);
Var K : LongInt;
Begin
  { cordon }
  For K := 0 To 2 Do Line(X + 4, Y + 46 + K, X + 22, Y + 40 + K, cBlack);
  { corps de la fiche }
  Box(X + 22, Y + 26, X + 44, Y + 50, cDGray);
  Box(X + 23, Y + 27, X + 43, Y + 49, cGray);
  HLine(X + 22, X + 44, Y + 26, cWhite); VLine(X + 22, Y + 26, Y + 50, cWhite);
  Box(X + 18, Y + 20, X + 48, Y + 26, cDGray);
  { broches }
  Box(X + 26, Y + 4, X + 29, Y + 20, cBrown);
  Box(X + 37, Y + 4, X + 40, Y + 20, cBrown);
  Pix(X + 27, Y + 5, cYellow); Pix(X + 38, Y + 5, cYellow);
  { eclair vert : courant present }
  Line(X + 56, Y + 10, X + 50, Y + 24, cDGreen);
  Line(X + 50, Y + 24, X + 57, Y + 24, cDGreen);
  Line(X + 57, Y + 24, X + 51, Y + 40, cDGreen);
  Line(X + 57, Y + 10, X + 51, Y + 24, cDGreen);
  Line(X + 58, Y + 24, X + 52, Y + 40, cDGreen);
End;

{ grande batterie (sur batterie) ; Pct : charge (-1 inconnue) }
Procedure DrawBatt(X, Y, Pct, C : LongInt);
Var H : LongInt;
Begin
  Box(X + 22, Y + 2, X + 34, Y + 7, cDGray);
  Box(X + 10, Y + 7, X + 46, Y + 54, cBlack);
  Box(X + 12, Y + 9, X + 44, Y + 52, cWhite);
  If Pct >= 0 Then
  Begin
    H := (42 * Pct) Div 100;
    If H > 0 Then Box(X + 13, Y + 52 - H, X + 43, Y + 51, C);
  End;
  { signes + et - }
  HLine(X + 25, X + 31, Y + 16, cBlack); VLine(X + 28, Y + 13, Y + 19, cBlack);
  HLine(X + 25, X + 31, Y + 44, cBlack);
End;

{ jauge verticale a l'OS/2 : cadre creux, graduations, colonne de couleur }
Procedure VGauge(X1, Y1, X2, Y2, Pct, C : LongInt; Lbl : String);
Var K, Y, H : LongInt;
Begin
  Box(X1, Y1, X2, Y2, cWhite);
  Sunken(X1 - 1, Y1 - 1, X2 + 1, Y2 + 1);
  Edge(X1 - 2, Y1 - 2, X2 + 2, Y2 + 2, cDGray, cWhite);
  For K := 0 To 10 Do
  Begin
    Y := Y2 - ((Y2 - Y1) * K) Div 10;
    If K Mod 5 = 0 Then
    Begin
      HLine(X2 + 4, X2 + 10, Y, cBlack);
      Txt(X2 + 13, Y - 8, IStr(K * 10), cBlack);
    End
    Else HLine(X2 + 4, X2 + 7, Y, cBlack);
  End;
  If Pct >= 0 Then
  Begin
    If Pct > 100 Then Pct := 100;
    H := ((Y2 - Y1 - 2) * Pct) Div 100;
    If H > 0 Then
    Begin
      Box(X1 + 2, Y2 - 1 - H, X2 - 2, Y2 - 1, C);
      VLine(X1 + 3, Y2 - 1 - H, Y2 - 1, cWhite);
    End;
  End
  Else TxtC((X1 + X2) Div 2, (Y1 + Y2) Div 2 - 8, '?', cDGray);
  TxtC((X1 + X2) Div 2 + 8, Y2 + 6, Lbl, cBlack);
End;

{ ==================================================================== }
{ Onglet Etat                                                           }
{ ==================================================================== }

Function ValStr(U, T : LongInt) : String;
Var V : LongInt;
Begin
  V := Ups[U].Val[T];
  If V = NA Then
  Begin
    ValStr := 'non fourni';
    Exit;
  End;
  Case T Of
    V_VIN, V_VOUT, V_VBAT, V_VBATN, V_VNOM : ValStr := D10(V) + ' V';
    V_FIN, V_FOUT : ValStr := D10(V) + ' Hz';
    V_LOAD, V_CHARGE, V_LOWLIM : ValStr := D10i(V) + ' %';
    V_TEMP : ValStr := D10(V) + ' '#248'C';
    V_POWER, V_PNOM : ValStr := D10i(V) + ' W';
    V_VANOM : ValStr := D10i(V) + ' VA';
    V_RUNTIME, V_LOWRUN : ValStr := DurS(V);
  Else
    ValStr := IStr(V);
  End;
End;

Procedure DrawList;
Var K, Y, Fg : LongInt; S : String;
Begin
  If DemoOn Then S := 'UPS simul'#130' (donn'#130'es simul'#130'es)'
  Else S := 'UPS d'#130'tect'#130's (' + IStr(NUps) + ')';
  Group(LX1, LY1, LX2, LY2, S);
  Box(LX1 + 6, 44, LX2 - 6, LY2 - 6, cWhite);
  Sunken(LX1 + 5, 43, LX2 - 5, LY2 - 5);
  Box(LX1 + 7, 45, LX2 - 7, 60, cGray);
  HLine(LX1 + 7, LX2 - 7, 61, cDGray);
  Txt(14, 45, 'Fabricant', cBlack);
  Txt(134, 45, 'Mod'#138'le', cBlack);
  Txt(318, 45, 'N'#248' de s'#130'rie', cBlack);
  Txt(446, 45, 'Bus', cBlack);
  If NUps = 0 Then
  Begin
    If DetState <> 0 Then S := DetMsg
    Else S := 'Aucun UPS : UPS -> D'#130'tecter les UPS (F5), ou Mode d'#130'monstration.';
    TxtC((LX1 + LX2) Div 2, 80, Cut(S, 74), cDGray);
    Exit;
  End;
  For K := 0 To NUps - 1 Do
  Begin
    Y := LRow0 + K * 16;
    Fg := cBlack;
    If K = Sel Then
    Begin
      Box(LX1 + 7, Y, LX2 - 7, Y + 15, cDBlue);
      Fg := cWhite;
    End
    Else If Ups[K].Comm = 2 Then Fg := cDGray;
    S := Ups[K].Manu;
    If S = '' Then S := '?';
    Txt(14, Y, Cut(S, 14), Fg);
    S := Ups[K].Model;
    If S = '' Then S := UpsName(K);
    Txt(134, Y, Cut(S, 22), Fg);
    S := Ups[K].Serial;
    If S = '' Then S := '-';
    Txt(318, Y, Cut(S, 15), Fg);
    Txt(446, Y, Cut(BusName(K), 21), Fg);
  End;
End;

{ bandeau d'alerte (a la place de la liste) }
{ charge et autonomie de l'UPS U, pour le bandeau d'alerte }
Function AlertVals(U : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (U >= 0) And (U < NUps) Then
  Begin
    If Ups[U].Val[V_RUNTIME] <> NA Then S := 'Autonomie restante : ' + DurS(Ups[U].Val[V_RUNTIME]);
    If Ups[U].Val[V_CHARGE] <> NA Then
    Begin
      If S <> '' Then S := S + '   ';
      S := S + 'Batterie : ' + D10i(Ups[U].Val[V_CHARGE]) + ' %';
    End;
  End;
  AlertVals := S;
End;

Procedure DrawAlert;
Var S : String; C, AU : LongInt;
Begin
  AU := AlertUps;
  If (AU < 0) Or (AU >= NUps) Then AU := Sel;
  If LowOn Then C := cRed Else C := cYellow;
  Box(LX1, LY1 + 2, LX2, LY2, C);
  Edge(LX1, LY1 + 2, LX2, LY2, cWhite, cBlack);
  Edge(LX1 + 1, LY1 + 3, LX2 - 1, LY2 - 1, cWhite, cDGray);
  If LowOn Then
  Begin
    TxtB(16, 38, 'BATTERIE FAIBLE', cWhite);
    S := 'L''UPS fonctionne sur batterie et la batterie est presque vide.';
    Txt(16, 58, S, cWhite);
  End
  Else
  Begin
    TxtB(16, 38, 'COUPURE DE COURANT', cBlack);
    Txt(16, 58, 'L''UPS fonctionne sur batterie. Enregistrez votre travail.', cBlack);
  End;
  If DemoOn Then Txt(400, 38, '(d'#130'monstration)', cDBlue)
  Else If (NUps > 1) And (AU >= 0) And (AU < NUps) Then
  Begin
    S := Cut(UpsName(AU), 30);
    If LowOn Then TxtB(LX2 - 10 - Length(S) * 8, 38, S, cWhite) Else TxtB(LX2 - 10 - Length(S) * 8, 38, S, cBlack);
  End;
  If CountOn Then
  Begin
    S := 'Arr'#136't du syst'#138'me dans ' + IStr(CountLeft) + ' s';
    If (AnimT Div 5) Mod 2 = 0 Then TxtB(16, 82, S, cYellow) Else TxtB(16, 82, S, cWhite);
    Button(LX2 - 170, 84, LX2 - 14, 112, 'Annuler l''arr'#136't', False, False);
    Txt(16, 104, AlertVals(AU), cWhite);
  End
  Else If ShutDone Then
  Begin
    TxtB(16, 82, 'Arr'#136't du syst'#138'me en cours...', cYellow);
    Txt(16, 104, AlertVals(AU), cWhite);
  End
  Else If LowOn Then
  Begin
    If Cancelled And DemoOn Then Txt(16, 82, 'D'#130'monstration : l''arr'#136't du syst'#138'me n''est pas ex'#130'cut'#130'.', cWhite)
    Else If Cancelled Then Txt(16, 82, 'Arr'#136't annul'#130' : il reprendra '#133' la prochaine coupure.', cWhite)
    Else Txt(16, 82, 'Arr'#136't automatique non coch'#130' (onglet Options).', cWhite);
    Txt(16, 104, AlertVals(AU), cWhite);
  End
  Else Txt(16, 82, AlertVals(AU), cBlack);
End;

Procedure StatusLine(Var Y : LongInt; X : LongInt; C : LongInt; S : String; V : LongInt);
Var Col : LongInt;
Begin
  If V = 1 Then Col := C Else If V = 0 Then Col := cGray Else Col := cWhite;
  Led(X, Y + 3, Col);
  If V < 0 Then Txt(X + 16, Y, S, cDGray) Else Txt(X + 16, Y, S, cBlack);
  Y := Y + 17;
End;

Procedure DrawState;
Var U, B, Y, Pct, C, V, X : LongInt; S : String;
Begin
  Group(SX1, PY1, SX2, PY2, #144'tat');
  U := Sel;
  If (U < 0) Or (U >= NUps) Then
  Begin
    TxtC((SX1 + SX2) Div 2, PY1 + 30, 'Aucun UPS', cDGray);
    If DetState <> 0 Then Exit;
    { resume de la derniere recherche }
    Y := PY1 + 62;
    Txt(SX1 + 10, Y, 'Ports examin'#130's :', cBlack);
    Y := Y + 20;
    If Not OptUsb Then S := 'non examin'#130
    Else If DllState = 0 Then S := 'GAMEPAD.DLL absente'
    Else If (DllState = 1) Or (OpenRc < 0) Then S := 'pile USB indisponible'
    Else If NHost = 0 Then S := 'aucun contr'#147'leur'
    Else S := IStr(NUsb) + ' p'#130'riph., aucun UPS';
    Txt(SX1 + 10, Y, 'USB  : ' + Cut(S, 17), cDBlue);
    Y := Y + 18;
    For X := 1 To 4 Do
    Begin
      Case ComState[X] Of
        0 : If OptCom[X] Then S := 'pas encore examin'#130 Else S := 'non examin'#130;
        1 : S := 'absent';
        2 : S := 'pas de r'#130'ponse';
        5 : S := 'console du noyau';
      Else
        S := 'UPS';
      End;
      Txt(SX1 + 10, Y, 'COM' + IStr(X) + ' : ' + S, cDBlue);
      Y := Y + 18;
    End;
    Exit;
  End;
  B := OnBat(U);
  Pct := -1;
  If Ups[U].Val[V_CHARGE] <> NA Then Pct := (Ups[U].Val[V_CHARGE] + 5) Div 10;
  If Pct > 30 Then C := cGreen Else If Pct > 15 Then C := cYellow Else C := cRed;
  X := SX1 + 10;
  If Ups[U].Comm = 2 Then
  Begin
    DrawBatt(X, PY1 + 22, -1, cGray);
    Line(X + 6, PY1 + 30, X + 50, PY1 + 74, cRed);
    Line(X + 7, PY1 + 30, X + 51, PY1 + 74, cRed);
  End
  Else If B = 1 Then DrawBatt(X, PY1 + 22, Pct, C)
  Else DrawPlug(X, PY1 + 22);
  S := StateText(U);
  If B = 1 Then C := cRed Else If B = 0 Then C := cDGreen Else C := cBlack;
  If Ups[U].Comm = 2 Then C := cRed;
  If Length(S) > 10 Then
  Begin
    TxtB(SX1 + 80, PY1 + 30, Copy(S, 1, Pos(',', S + ',') - 1), C);
    If Pos(',', S) > 0 Then Txt(SX1 + 80, PY1 + 48, Trim0(Copy(S, Pos(',', S) + 1, 40)), C);
  End
  Else TxtB(SX1 + 80, PY1 + 38, S, C);
  If Ups[U].Comm = 1 Then
  Begin
    If Ups[U].LastOk > 0 Then
      Txt(SX1 + 80, PY1 + 66, 'il y a ' + IStr((MsNow - Ups[U].LastOk) Div 1000) + ' s', cDGray);
  End;
  Y := PY1 + 92;
  StatusLine(Y, SX1 + 12, cGreen, 'Secteur pr'#130'sent', Ups[U].Flg[F_AC]);
  StatusLine(Y, SX1 + 12, cYellow, 'En charge', Ups[U].Flg[F_CHG]);
  V := Ups[U].Flg[F_LOW];
  If IsLow(U) Then V := 1;
  StatusLine(Y, SX1 + 12, cRed, 'Batterie faible', V);
  StatusLine(Y, SX1 + 12, cRed, 'Surcharge', Ups[U].Flg[F_OVER]);
  StatusLine(Y, SX1 + 12, cRed, 'Batterie '#133' remplacer', Ups[U].Flg[F_REPL]);
  V := Ups[U].Flg[F_BOOST];
  If Ups[U].Flg[F_BUCK] = 1 Then V := 1;
  StatusLine(Y, SX1 + 12, cYellow, 'R'#130'gulation (AVR)', V);
  StatusLine(Y, SX1 + 12, cYellow, 'Essai en cours', Ups[U].Flg[F_TESTING]);
  If Ups[U].Val[V_BEEP] = NA Then V := -1 Else V := Ord(Ups[U].Val[V_BEEP] = 2);
  StatusLine(Y, SX1 + 12, cGreen, 'Alarme sonore active', V);
  If Ups[U].Flg[F_FAULT] = 1 Then StatusLine(Y, SX1 + 12, cRed, 'Panne interne', 1);
End;

Procedure DrawGauges;
Var U, Pct, Ld, C, X : LongInt; S : String;
Begin
  Group(JX1, PY1, JX2, PY2, 'Jauges');
  U := Sel;
  If (U < 0) Or (U >= NUps) Then Exit;
  Pct := -1; Ld := -1;
  If Ups[U].Val[V_CHARGE] <> NA Then Pct := (Ups[U].Val[V_CHARGE] + 5) Div 10;
  If Ups[U].Val[V_LOAD] <> NA Then Ld := (Ups[U].Val[V_LOAD] + 5) Div 10;
  If Ups[U].Comm <> 1 Then
  Begin
    Pct := -1; Ld := -1;
  End;
  If Pct > OptLowPct Then C := cGreen Else If Pct > OptLowPct Div 2 Then C := cYellow Else C := cRed;
  X := JX1 + 16;
  VGauge(X, PY1 + 52, X + 26, PY2 - 80, Pct, C, 'Batterie');
  If Ld < 70 Then C := cDGreen Else If Ld < 90 Then C := cBrown Else C := cRed;
  VGauge(X + 92, PY1 + 52, X + 118, PY2 - 80, Ld, C, 'Charge');
  { valeurs en grand au-dessus }
  If Pct >= 0 Then S := IStr(Pct) + '%' Else S := '--';
  If Ups[U].ChargeEst Then Txt2(X - 8, PY1 + 16, S, cDBlue) Else Txt2(X - 8, PY1 + 16, S, cBlack);
  If Ld >= 0 Then S := IStr(Ld) + '%' Else S := '--';
  Txt2(X + 84, PY1 + 16, S, cBlack);
  { autonomie }
  HLine(JX1 + 8, JX2 - 8, PY2 - 40, cDGray);
  HLine(JX1 + 8, JX2 - 8, PY2 - 39, cWhite);
  Txt(JX1 + 10, PY2 - 34, 'Autonomie :', cBlack);
  If (Ups[U].Comm = 1) And (Ups[U].Val[V_RUNTIME] <> NA) Then S := DurS(Ups[U].Val[V_RUNTIME])
  Else S := 'non fournie';
  TxtB(JX1 + 10, PY2 - 18, S, cDBlue);
  If Ups[U].ChargeEst Then TxtC(X + 21, PY2 - 58, '(estim'#130'e)', cDBlue);
End;


Var MeY : LongInt;

Procedure MeKV(K, V : String);
Begin
  If MeY > PY2 - 18 Then Exit;
  Txt(MX1 + 10, MeY, K, cBlack);
  Txt(MX1 + 10 + 13 * 8, MeY, Cut(V, 14), cDBlue);
  MeY := MeY + 16;
End;

Procedure DrawMeasures;
Var U : LongInt; S : String;
Begin
  Group(MX1, PY1, MX2, PY2, 'Mesures');
  U := Sel;
  If (U < 0) Or (U >= NUps) Then Exit;
  MeY := PY1 + 18;
  MeKV('Entr'#130'e', ValStr(U, V_VIN));
  MeKV('Sortie', ValStr(U, V_VOUT));
  S := ValStr(U, V_FIN);
  If (Ups[U].Val[V_FIN] = NA) And (Ups[U].Val[V_FOUT] <> NA) Then S := ValStr(U, V_FOUT) + ' (s.)';
  MeKV('Fr'#130'quence', S);
  MeKV('Charge UPS', ValStr(U, V_LOAD));
  If Ups[U].Val[V_POWER] <> NA Then MeKV('Puissance', ValStr(U, V_POWER));
  MeKV('Batterie', ValStr(U, V_VBAT));
  If Ups[U].Val[V_VBATN] <> NA Then MeKV('  nominale', ValStr(U, V_VBATN));
  MeKV('Temp'#130'rature', ValStr(U, V_TEMP));
  If Ups[U].Val[V_VNOM] <> NA Then MeKV('Tension nom.', ValStr(U, V_VNOM));
  If (Ups[U].Val[V_VANOM] <> NA) Or (Ups[U].Val[V_PNOM] <> NA) Then
  Begin
    S := '';
    If Ups[U].Val[V_VANOM] <> NA Then S := ValStr(U, V_VANOM);
    If Ups[U].Val[V_PNOM] <> NA Then
    Begin
      If S <> '' Then S := S + ' ';
      S := S + ValStr(U, V_PNOM);
    End;
    MeKV('Puiss. nom.', S);
  End;
  If Ups[U].Val[V_LOWLIM] <> NA Then MeKV('Seuil UPS', ValStr(U, V_LOWLIM));
  MeKV('Lectures', IStr(Ups[U].Reads) + ' (err. ' + IStr(Ups[U].Errs) + ')');
  S := '';
  If Ups[U].CanTest Then S := 'essai';
  If Ups[U].CanMute Then
  Begin
    If S <> '' Then S := S + ', ';
    S := S + 'alarme';
  End;
  If S = '' Then S := 'aucune';
  MeKV('Commandes', S);
End;

{ ==================================================================== }
{ Onglet Graphique                                                      }
{ ==================================================================== }

Procedure DrawPanel(K : LongInt; T : String; Kind, MaxV, Col : LongInt);
Var Y1, Y2, A, D, V, X, Y, PX, PY, NX, U, L : LongInt;
Begin
  Y1 := 30 + K * 118;
  Group(4, Y1, 627, Y1 + 112, T);
  Y1 := Y1 + 20; Y2 := Y1 + 82;
  Box(GPX1, Y1, GPX2, Y2, cWhite);
  Sunken(GPX1 - 1, Y1 - 1, GPX2 + 1, Y2 + 1);
  U := Sel;
  { echelle }
  For A := 0 To 4 Do
  Begin
    Y := Y2 - ((Y2 - Y1) * A) Div 4;
    If (A > 0) And (A < 4) Then
    Begin
      X := GPX1;
      While X <= GPX2 Do
      Begin
        Pix(X, Y, cGray);
        X := X + 3;
      End;
    End;
    If A Mod 2 = 0 Then Txt(10, Y - 8, LPad(IStr((MaxV * A) Div 4), 5), cBlack);
  End;
  For A := 1 To 4 Do
  Begin
    X := GPX1 + ((GPX2 - GPX1) * A) Div 5;
    Y := Y1;
    While Y <= Y2 Do
    Begin
      Pix(X, Y, cGray);
      Y := Y + 3;
    End;
  End;
  If (U < 0) Or (U >= NUps) Then Exit;
  If Ups[U].NSamp = 0 Then
  Begin
    TxtC((GPX1 + GPX2) Div 2, (Y1 + Y2) Div 2 - 8, 'Pas encore de mesure', cDGray);
    Exit;
  End;
  { periodes sur batterie (jaune) }
  For A := Span - 1 DownTo 0 Do
  Begin
    If A >= Ups[U].NSamp Then Continue;
    D := (Ups[U].HPos - 1 - A + 2 * HistN) Mod HistN;
    If Ups[U].HFl[D] = 0 Then Continue;
    X := GPX2 - (A * (GPX2 - GPX1)) Div (Span - 1);
    NX := GPX2 - ((A - 1) * (GPX2 - GPX1)) Div (Span - 1);
    If NX > GPX2 Then NX := GPX2;
    Box(X, Y1 + 1, NX, Y2 - 1, cYellow);
  End;
  PX := -1; PY := 0;
  For A := Span - 1 DownTo 0 Do
  Begin
    If A >= Ups[U].NSamp Then Continue;
    D := (Ups[U].HPos - 1 - A + 2 * HistN) Mod HistN;
    Case Kind Of
      0 : If Ups[U].HCh[D] = 255 Then V := -1 Else V := Ups[U].HCh[D] * 10;
      1 : If Ups[U].HLd[D] = 255 Then V := -1 Else V := Ups[U].HLd[D] * 10;
    Else
      If Ups[U].HVi[D] = 0 Then V := -1 Else V := Ups[U].HVi[D] - 1;
    End;
    X := GPX2 - (A * (GPX2 - GPX1)) Div (Span - 1);
    If V < 0 Then
    Begin
      PX := -1;
      Continue;
    End;
    L := MaxV * 10;
    If V > L Then V := L;
    Y := Y2 - 1 - (V * (Y2 - Y1 - 2)) Div L;
    If PX >= 0 Then
    Begin
      Line(PX, PY, X, Y, Col);
      Line(PX, PY - 1, X, Y - 1, Col);
    End
    Else
    Begin
      Pix(X, Y, Col); Pix(X, Y - 1, Col);
    End;
    PX := X; PY := Y;
  End;
End;

Procedure DrawGraph;
Var U, MaxV, K, M : LongInt; S : String;
Begin
  U := Sel;
  MaxV := 300;
  If (U >= 0) And (U < NUps) Then
  Begin
    If (Ups[U].Val[V_VNOM] <> NA) And (Ups[U].Val[V_VNOM] > 0) Then
    Begin
      If Ups[U].Val[V_VNOM] <= 1500 Then MaxV := 150;
    End
    Else
    Begin
      M := 0;
      For K := 0 To HistN - 1 Do
        If Ups[U].HVi[K] > M Then M := Ups[U].HVi[K];
      If (M > 0) And (M <= 1400) Then MaxV := 150;
    End;
  End;
  If Span = 300 Then S := ' (10 min)' Else S := ' (1 h)';
  DrawPanel(0, 'Charge de la batterie (%)' + S, 0, 100, cDBlue);
  DrawPanel(1, 'Charge de l''UPS (%)' + S, 1, 100, cDGreen);
  DrawPanel(2, 'Tension d''entr'#130'e (V)' + S, 2, MaxV, cRed);
  If Span = 300 Then Txt(GPX1, 378, '-10 min', cBlack) Else Txt(GPX1, 378, '-1 h', cBlack);
  Txt(GPX2 - 8 * 10 + 1, 378, 'maintenant', cBlack);
  Box(250, 382, 262, 392, cYellow);
  Frame(250, 382, 262, 392, cDGray);
  Txt(268, 378, 'sur batterie', cBlack);
End;

{ ==================================================================== }
{ Vues de texte : Journal et Details                                    }
{ ==================================================================== }

Procedure AddL(S : String);
Var K, Ind, C : LongInt; Pre : String;
Begin
  Ind := Pos(': ', S);
  { ligne du journal : la suite s'aligne apres la date et l'heure }
  If (Length(S) > 21) And (S[3] = '/') And (S[14] = ':') Then Ind := 21
  Else If (Ind = 0) Or (Ind > 40) Then
  Begin
    Ind := 0;
    While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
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
  AddL('  ' + RPad(K, 26) + ': ' + V);
End;

Function FlagStr(V : LongInt) : String;
Begin
  If V = 1 Then FlagStr := 'oui' Else If V = 0 Then FlagStr := 'non' Else FlagStr := 'non fourni';
End;

Function TypName(T : LongInt) : String;
Begin
  Case T Of
    1 : TypName := 'entr'#130'e';
    2 : TypName := 'sortie';
  Else
    TypName := 'caract.';
  End;
End;

Procedure AddDetails(U : LongInt);
Var K, V : LongInt; S : String;
Begin
  AddT(UpsName(U));
  If Ups[U].Bus = BUS_DEMO Then AddL('  (UPS SIMUL'#144' du mode d'#130'monstration : donn'#130'es simul'#130'es)');
  AddKV('Fabricant', Ups[U].Manu);
  AddKV('Mod'#138'le', Ups[U].Model);
  If Ups[U].Serial <> '' Then AddKV('Num'#130'ro de s'#130'rie', Ups[U].Serial);
  If Ups[U].Firm <> '' Then AddKV('Micrologiciel', Ups[U].Firm);
  If Ups[U].Chem <> '' Then AddKV('Chimie de la batterie', Ups[U].Chem);
  AddKV('Bus', BusName(U));
  If Ups[U].Bus = BUS_USB Then
  Begin
    If (Ups[U].UsbI >= 0) And (Ups[U].UsbI < NUsb) Then AddKV('Port USB', HostOf(Ups[U].UsbI) + ', ' + SpeedName(USpeed[Ups[U].UsbI]));
    If VenIdx(Ups[U].Vid) >= 0 Then AddKV('Vendeur connu', VenName[VenIdx(Ups[U].Vid)] + ' (' + Hex4(Ups[U].Vid) + 'h)');
    AddKV('Interface HID', IStr(Ups[U].IfNum) + ', descripteur de rapport de ' + IStr(Ups[U].DescLen) + ' octets');
    S := IStr(Ups[U].NF) + ' champs des pages 84h et 85h, ' + IStr(Ups[U].NRid) + ' rapports lus';
    AddKV('Champs', S);
    If Ups[U].IntQ > 0 Then AddKV('Point d''interruption', 'ouvert (file ' + IStr(Ups[U].IntQ) + '), ' + IStr(Ups[U].IntBytes) + ' octets re'#135'us')
    Else AddKV('Point d''interruption', 'non utilis'#130' (rapports lus par GET_REPORT)');
    If Ups[U].Hdl = 0 Then AddKV('Liaison', 'perdue (d'#130'branch'#130' ?)');
  End
  Else If (Ups[U].Bus = BUS_MEGATEC) Or (Ups[U].Bus = BUS_APC) Then
    AddKV('Port s'#130'rie', 'COM' + IStr(Ups[U].Com) + ' (' + Hex4(ComBases[Ups[U].Com]) + 'h), 2400 bauds 8N1');
  AddKV(#144'tat', StateText(U));
  AddKV('Lectures, erreurs', IStr(Ups[U].Reads) + ', ' + IStr(Ups[U].Errs));
  AddT('Valeurs');
  AddKV('Charge de la batterie', ValStr(U, V_CHARGE));
  If Ups[U].ChargeEst Then AddL('    (estim'#130'e d''apr'#138's la tension de la batterie : le protocole ne la donne pas)');
  AddKV('Autonomie', ValStr(U, V_RUNTIME));
  AddKV('Tension d''entr'#130'e', ValStr(U, V_VIN));
  AddKV('Tension de sortie', ValStr(U, V_VOUT));
  AddKV('Fr'#130'quence d''entr'#130'e', ValStr(U, V_FIN));
  AddKV('Fr'#130'quence de sortie', ValStr(U, V_FOUT));
  AddKV('Charge de l''UPS', ValStr(U, V_LOAD));
  AddKV('Puissance active', ValStr(U, V_POWER));
  AddKV('Temp'#130'rature', ValStr(U, V_TEMP));
  AddKV('Tension de la batterie', ValStr(U, V_VBAT));
  If Ups[U].BatFix <> 0 Then AddL('    (corrig'#130'e : x 2/3, tension CyberPower donn'#130'e 1,5 fois trop grande)');
  AddKV('Tension nominale batterie', ValStr(U, V_VBATN));
  AddKV('Tension nominale', ValStr(U, V_VNOM));
  AddKV('Puissance nominale', ValStr(U, V_PNOM));
  AddKV('Puissance apparente nom.', ValStr(U, V_VANOM));
  AddKV('Seuil de l''UPS', ValStr(U, V_LOWLIM) + ', ' + ValStr(U, V_LOWRUN));
  V := Ups[U].Val[V_BEEP];
  Case V Of
    1 : S := 'd'#130'sactiv'#130'e';
    2 : S := 'activ'#130'e';
    3 : S := 'coup'#130'e';
  Else
    S := 'non fourni';
  End;
  AddKV('Alarme sonore', S);
  AddKV('Secteur pr'#130'sent', FlagStr(Ups[U].Flg[F_AC]));
  AddKV('En charge, en d'#130'charge', FlagStr(Ups[U].Flg[F_CHG]) + ', ' + FlagStr(Ups[U].Flg[F_DIS]));
  AddKV('Batterie faible (UPS)', FlagStr(Ups[U].Flg[F_LOW]));
  AddKV('Batterie '#133' remplacer', FlagStr(Ups[U].Flg[F_REPL]));
  AddKV('Surcharge', FlagStr(Ups[U].Flg[F_OVER]));
  AddKV('Arr'#136't imminent', FlagStr(Ups[U].Flg[F_SHUT]));
  If Ups[U].Bus = BUS_USB Then
  Begin
    AddT('Champs HID retenus');
    AddL(' Rap Type   Bits Usage (collection)            Brut  Sens');
    For K := Ups[U].F0 To Ups[U].F0 + Ups[U].NF - 1 Do
    Begin
      If Fld[K].Target = T_NONE Then Continue;
      If Fld[K].Area <> 0 Then S := UsageName($00840000 Or Fld[K].Area) + '.' + UsageName(Fld[K].Use)
      Else S := UsageName(Fld[K].Use);
      S := ' ' + Hex2(Fld[K].Rid) + '  ' + RPad(TypName(Fld[K].Typ), 7) + LPad(IStr(Fld[K].Size), 3) + '  ' + RPad(Cut(S, 28), 29);
      If Fld[K].Got <> 0 Then S := S + LPad(IStr(Fld[K].Raw), 5) Else S := S + '    -';
      AddL(S + '  ' + Cut(TargetName(Fld[K].Target), 20));
      If (Fld[K].Scale <> -99) And (Fld[K].Scale <> Fld[K].Exp - 7) And (Fld[K].Target < T_FLAG) And
         (Fld[K].Target <> V_FIN) And (Fld[K].Target <> V_FOUT) Then
        AddL('        (exposant de l''unit'#130' ' + IStr(Fld[K].Exp) + ' invraisemblable : 10^' + IStr(Fld[K].Scale) +
             ' retenu)');
    End;
  End;
End;

Procedure AddUsbInfo;
Var K : LongInt; S : String;
Begin
  AddT('Pile USB (GAMEPAD.DLL)');
  If Not OptUsb Then AddL('  Bus USB non examin'#130' (onglet Options).')
  Else If DllState = 0 Then AddL('  GAMEPAD.DLL absente : les UPS USB ne peuvent pas '#136'tre lus.')
  Else If DllState = 1 Then AddL('  GAMEPAD.DLL incompl'#138'te (' + DllMissing + ' manque).')
  Else If Not UsbOpened Then AddL('  Pas encore ouverte.')
  Else If OpenRc < 0 Then AddL('  GpOpen a '#130'chou'#130' (' + IStr(OpenRc) + ').')
  Else
  Begin
    AddKV('Contr'#147'leurs USB', IStr(NHost));
    For K := 0 To NHost - 1 Do
      AddL('    ' + HostTypeName(HostTyp[K]) + ' ' + Hex4(HostVen[K]) + ':' + Hex4(HostDev[K]) + ', ' +
           IStr(HostPorts[K]) + ' ports');
    AddKV('P'#130'riph'#130'riques USB', IStr(NUsb));
    For K := 0 To NUsb - 1 Do
    Begin
      S := '    ' + Hex4(UVid[K]) + ':' + Hex4(UPid[K]) + ' ' + UKName[K];
      If UProd[K] <> '' Then S := S + ', ' + UProd[K];
      AddL(S);
    End;
    If FnIntOpen = 0 Then AddL('  (UsbIntOpen absente : rapports lus seulement par GET_REPORT)');
  End;
End;

Procedure AddComInfo;
Var K : LongInt; S : String;
Begin
  AddT('Ports s'#130'rie');
  For K := 1 To 4 Do
  Begin
    Case ComState[K] Of
      0 : If OptCom[K] Then S := 'pas encore examin'#130 Else S := 'non examin'#130' (onglet Options)';
      1 : S := 'absent';
      2 : S := 'pr'#130'sent, aucun UPS n''a r'#130'pondu (Megatec Q1, APC smart)';
      3 : S := 'UPS Megatec Q1';
      4 : S := 'UPS APC smart';
      5 : S := 'console du noyau : non examin'#130;
    End;
    AddKV('COM' + IStr(K) + ' (' + Hex4(ComBases[K]) + 'h)', S);
  End;
End;

Procedure AddLog;
Var K : LongInt;
Begin
  If DemoOn Then AddT('Journal des '#130'v'#130'nements (MODE D'#144'MONSTRATION : donn'#130'es simul'#130'es)')
  Else AddT('Journal des '#130'v'#130'nements (' + IStr(LogN) + ' lignes)');
  If LogN = 0 Then AddL('  (vide)');
  For K := 0 To LogN - 1 Do AddL(LogL[(LogHead + K) Mod MaxLog]);
End;

Var LogShown : LongInt;

Procedure BuildLines;
Var K : LongInt;
Begin
  NLines := 0;
  If View = VW_LOG Then
  Begin
    AddLog;
    { nouvelles lignes : aller a la fin }
    If LogN <> LogShown Then
    Begin
      LogShown := LogN;
      TopLine := NLines;
    End;
  End
  Else
  Begin
    If NUps = 0 Then
    Begin
      AddT('Aucun UPS');
      AddL('  Aucun UPS n''a '#130't'#130' trouv'#130' : UPS -> D'#130'tecter les UPS (F5).');
    End
    Else
      For K := 0 To NUps - 1 Do
        If K = Sel Then AddDetails(K);
    AddUsbInfo;
    AddComInfo;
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

{ ==================================================================== }
{ Onglet Options                                                        }
{ ==================================================================== }

Const MaxCtl = 32;
Var
  NCtl : LongInt;
  CtlX1, CtlY1, CtlX2, CtlY2, CtlId : Array[0..MaxCtl - 1] Of LongInt;

Procedure AddCtl(X1, Y1, X2, Y2, Id : LongInt);
Begin
  If NCtl >= MaxCtl Then Exit;
  CtlX1[NCtl] := X1; CtlY1[NCtl] := Y1; CtlX2[NCtl] := X2; CtlY2[NCtl] := Y2; CtlId[NCtl] := Id;
  Inc(NCtl);
End;

{ valeur avec boutons - et + (Id : -, Id + 1 : +) }
Procedure Spin(X, Y : LongInt; Lbl, V : String; Id : LongInt);
Begin
  Txt(X, Y, Lbl, cBlack);
  X := X + Length(Lbl) * 8 + 8;
  Button(X, Y, X + 17, Y + 16, '-', False, False);
  AddCtl(X, Y, X + 17, Y + 16, Id);
  Box(X + 20, Y, X + 76, Y + 16, cWhite);
  Sunken(X + 19, Y - 1, X + 77, Y + 17);
  TxtC(X + 48, Y, V, cBlack);
  Button(X + 80, Y, X + 97, Y + 16, '+', False, False);
  AddCtl(X + 80, Y, X + 97, Y + 16, Id + 1);
End;

Procedure Check(X, Y : LongInt; On : Boolean; S : String; Id : LongInt);
Begin
  CheckBox(X, Y, On, S);
  AddCtl(X, Y, X + 18 + Length(S) * 8, Y + 15, Id);
End;

Procedure DrawOptions;
Var K : LongInt; S : String;
Begin
  NCtl := 0;
  Group(4, 30, 312, 170, 'Batterie faible');
  Spin(14, 52, 'Seuil de charge   ', IStr(OptLowPct) + ' %', 1);
  Spin(14, 78, 'Autonomie minimale', IStr(OptLowMin) + ' min', 3);
  Check(14, 104, OptUseUpsLow, 'Signal de batterie faible', 5);
  Txt(32, 120, 'donn'#130' par l''UPS', cBlack);
  Txt(14, 144, '(sur batterie seulement)', cDGray);
  Group(316, 30, 627, 170, 'Action');
  Txt(326, 52, 'Message '#133' l'''#130'cran : toujours', cBlack);
  Check(326, 74, OptShut, 'Arr'#136'ter le syst'#138'me', 6);
  Txt(344, 90, '(arr'#136't propre, annulable)', cDGray);
  Spin(326, 110, 'D'#130'lai', IStr(OptDelay) + ' s', 7);
  Check(326, 132, OptFront, 'Fen'#136'tre au premier plan', 9);
  Check(326, 150, OptBeep, 'Bip du PC', 10);
  Group(4, 176, 312, 334, 'Ports examin'#130's');
  Check(14, 196, OptUsb, 'USB (HID Power Device)', 11);
  Check(14, 216, OptCom[1], 'COM1 (console du noyau)', 12);
  For K := 2 To 4 Do Check(14, 196 + K * 20, OptCom[K], 'COM' + IStr(K) + ' (' + Hex4(ComBases[K]) + 'h)', 11 + K);
  Spin(14, 300, 'Lecture toutes les', IStr(OptPoll) + ' s', 16);
  Group(316, 176, 627, 334, 'Fichiers');
  Txt(326, 196, 'R'#130'glages : C:\UPS.INI', cBlack);
  Txt(326, 214, 'Journal  : C:\UPS.LOG', cBlack);
  Button(326, 240, 520, 264, 'Enregistrer le journal', False, False);
  AddCtl(326, 240, 520, 264, 18);
  Button(326, 276, 520, 300, 'D'#130'tecter de nouveau', False, DemoOn);
  AddCtl(326, 276, 520, 300, 19);
  Txt(10, 344, 'Les r'#130'glages sont enregistr'#130's d'#138's qu''ils changent. La d'#130'tection', cBlack);
  Txt(10, 360, 'tient compte des ports coch'#130's '#133' la prochaine recherche (F5).', cBlack);
  If (OptMsg <> '') And (MsNow - OptMsgT < 5000) Then Txt(10, 378, OptMsg, cDBlue);
End;

{ ==================================================================== }
{ Dessin complet                                                        }
{ ==================================================================== }

Procedure RenderAll;
Var K, X, W : LongInt; S : String;
Begin
  If Sel >= NUps Then Sel := NUps - 1;
  If Sel < 0 Then Sel := 0;
  Box(0, 0, BW - 1, BH - 1, cGray);
  X := 4;
  For K := 0 To NView - 1 Do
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
  Button(476, 2, 576, 23, 'D'#130'tecter', DetState <> 0, DemoOn Or (DetState <> 0));
  UpsLogo(598, 3, (NUps > 0) And (Not AlertOn Or ((AnimT Div 5) Mod 2 = 0)));
  HLine(0, BW - 1, TopH, cWhite);
  Case View Of
    VW_STATE :
      Begin
        If AlertOn Then DrawAlert Else DrawList;
        DrawState;
        DrawGauges;
        DrawMeasures;
      End;
    VW_GRAPH : DrawGraph;
    VW_OPT : DrawOptions;
  Else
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
    If DemoOut Then Txt(300, StatY + 2, 'Coupure simul'#130'e', cRed)
    Else Txt(300, StatY + 2, 'Secteur simul'#130, cBlack);
  End
  Else
  Begin
    If DetState <> 0 Then S := DetMsg
    Else If ShutDone Then S := 'Arr'#136't du syst'#138'me...'
    Else If CountOn Then S := 'Arr'#136't dans ' + IStr(CountLeft) + ' s (Echap : annuler)'
    Else If NUps = 0 Then S := 'Aucun UPS trouv'#130
    Else S := UpsName(Sel) + ' : ' + StateText(Sel);
    Txt(8, StatY + 2, Cut(S, 50), cBlack);
  End;
  If (View = VW_LOG) Or (View = VW_DETAIL) Then
  Begin
    If NLines > 0 Then S := 'Ligne ' + IStr(TopLine + 1) + '/' + IStr(NLines) Else S := '';
    Txt(BW - 8 - 8 * 15, StatY + 2, S, cBlack);
  End
  Else Txt(BW - 8 - 8 * 15, StatY + 2, LPad(IStr(NUps) + ' UPS', 15), cDBlue);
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
  If (MainCl = 0) Or (InDlg > 0) Then Exit;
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

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

Procedure SyncMenu;
Var K : LongInt;
Begin
  For K := 0 To NView - 1 Do MenuCheck(cmView0 + K, K = View);
  MenuCheck(cmDemo, DemoOn);
  MenuCheck(cmOutage, DemoOn And DemoOut);
  MenuEnable(cmOutage, DemoOn);
  MenuEnable(cmDetect, Not DemoOn);
  MenuCheck(cmSpan10, Span = 300);
  MenuCheck(cmSpan60, Span = HistN);
  MenuCheck(cmOptShut, OptShut);
  MenuCheck(cmOptBeep, OptBeep);
  MenuCheck(cmOptFront, OptFront);
  MenuCheck(cmOptCom1, OptCom[1]);
  MenuEnable(cmCancel, CountOn);
  If (Sel >= 0) And (Sel < NUps) Then
  Begin
    MenuEnable(cmTest, Ups[Sel].CanTest And (Ups[Sel].Comm = 1));
    MenuEnable(cmMute, Ups[Sel].CanMute And (Ups[Sel].Comm = 1));
  End
  Else
  Begin
    MenuEnable(cmTest, False);
    MenuEnable(cmMute, False);
  End;
  MenuEnable(cmNext, NUps > 1);
End;

Procedure StartTimers;
Begin
  If Not TimersOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_TICK, 100);
    Dummy := WinStartTimer(Hab, MainCl, TM_SEC, 1000);
    TimersOn := True;
  End;
End;

Procedure StopTimers;
Begin
  If TimersOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_TICK);
    Dummy := WinStopTimer(Hab, MainCl, TM_SEC);
    TimersOn := False;
  End;
End;

{ boite de message : la surveillance continue (minuteries), mais rien
  n'est redessine tant qu'elle est ouverte }
Function Box2(Cap : String; Fl : LongInt) : LongInt;
Begin
  Inc(InDlg);
  Box2 := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@BigBuf), Z(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InDlg);
  Dirty := True;
End;

Procedure MsgBox(S1, S2, S3 : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S1); BigAdd(S2); BigAdd(S3);
  Dummy := Box2('UPS', MB_OK Or Ico);
End;

Procedure SetTitle;
Begin
  If MainFr = 0 Then Exit;
  If DemoOn Then Dummy := WinSetWindowText(MainFr, Z('UPS - D'#130'monstration (donn'#130'es simul'#130'es)'))
  Else Dummy := WinSetWindowText(MainFr, Z('UPS'));
End;

Procedure SetDemo(On : Boolean);
Begin
  If On = DemoOn Then Exit;
  CountOn := False; Cancelled := False; AlertOn := False; LowOn := False;
  If On Then
  Begin
    CloseAll;
    DetState := 0;
    DemoOn := True;
    DemoSetup;
  End
  Else
  Begin
    DemoOn := False; DemoOut := False;
    LogAdd('Fin du mode d'#130'monstration');
    NUps := 0;
    StartDetect;
  End;
  SetTitle;
  SyncMenu;
  Update;
End;

Procedure DoDetect;
Begin
  If DemoOn Then
  Begin
    MsgBox('Mode d'#130'monstration : la d'#130'tection est arr'#136't'#130'e.'#10#10,
           'UPS -> Mode d'#130'monstration pour revenir aux UPS r'#130'els.', '', MB_ICONINFO);
    Exit;
  End;
  If DetState <> 0 Then Exit;
  CountOn := False; AlertOn := False; LowOn := False;
  StartDetect;
  SyncMenu;
  Update;
End;

Procedure DoTest;
Var U, R : LongInt;
Begin
  U := Sel;
  If (U < 0) Or (U >= NUps) Then Exit;
  If Not Ups[U].CanTest Then
  Begin
    MsgBox('Cet UPS ne donne pas de commande d''essai de la batterie.', '', '', MB_ICONINFO);
    Exit;
  End;
  BigLen := 0;
  BigAdd('Lancer un essai rapide de la batterie de'#10 + UpsName(U) + ' ?'#10#10);
  BigAdd('L''UPS passe quelques secondes sur batterie ; si la'#10);
  BigAdd('batterie est us'#130'e, la sortie peut s''interrompre.');
  If DemoOn Then BigAdd(#10#10'(D'#130'monstration : essai simul'#130'.)');
  If Box2('Essai de la batterie', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  R := 0;
  Case Ups[U].Bus Of
    BUS_USB : R := HidSet(U, V_TEST, 1);
    BUS_MEGATEC : SerUser[U] := 'T';
    BUS_APC : SerUser[U] := 'W';
    BUS_DEMO :
      Begin
        Ups[U].Flg[F_TESTING] := 1; Ups[U].SMiss := 0;
      End;
  End;
  If R < 0 Then
  Begin
    LogAdd('Essai de la batterie : commande refus'#130'e (' + IStr(R) + ')');
    MsgBox('L''UPS a refus'#130' la commande d''essai (erreur ' + IStr(R) + ').', '', '', MB_ICONEXCLAMATION);
  End
  Else LogAdd('Essai de la batterie demand'#130' (' + UpsName(U) + ')');
End;

Procedure DoMute;
Var U, R : LongInt;
Begin
  U := Sel;
  If (U < 0) Or (U >= NUps) Then Exit;
  If Not Ups[U].CanMute Then
  Begin
    MsgBox('Cet UPS ne donne pas de commande de l''alarme sonore.', '', '', MB_ICONINFO);
    Exit;
  End;
  BigLen := 0;
  If Ups[U].Bus = BUS_MEGATEC Then
  Begin
    BigAdd('Basculer l''alarme sonore de ' + UpsName(U) + ' ?'#10#10);
    BigAdd('Le protocole Megatec n''a qu''une commande qui active'#10);
    BigAdd('ou coupe l''alarme tour '#133' tour.');
  End
  Else
  Begin
    BigAdd('Couper l''alarme sonore de ' + UpsName(U) + ' ?'#10#10);
    BigAdd('Elle reste coup'#130'e jusqu'''#133' la fin de l''alerte en cours.');
  End;
  If DemoOn Then BigAdd(#10#10'(D'#130'monstration : commande simul'#130'e.)');
  If Box2('Alarme sonore', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  R := 0;
  Case Ups[U].Bus Of
    BUS_USB : R := HidSet(U, V_BEEP, 3);
    BUS_MEGATEC : SerUser[U] := 'Q';
    BUS_DEMO : Ups[U].Val[V_BEEP] := 3;
  End;
  If R < 0 Then
  Begin
    LogAdd('Alarme sonore : commande refus'#130'e (' + IStr(R) + ')');
    MsgBox('L''UPS a refus'#130' la commande (erreur ' + IStr(R) + ').', '', '', MB_ICONEXCLAMATION);
  End
  Else LogAdd('Alarme sonore : commande envoy'#130'e (' + UpsName(U) + ')');
End;

Procedure DoOutage;
Begin
  If Not DemoOn Then Exit;
  DemoOut := Not DemoOut;
  If DemoOut Then LogAdd('D'#130'monstration : coupure de courant simul'#130'e')
  Else LogAdd('D'#130'monstration : retour du secteur simul'#130);
  SyncMenu;
  Update;
End;

Procedure DoSaveLog;
Var E : LongInt;
Begin
  E := SaveLog;
  If E = 0 Then MsgBox('Journal ajout'#130' '#133' C:\UPS.LOG.', '', '', MB_ICONINFO)
  Else MsgBox('SYS' + IStr(E) + ': Impossible d'''#130'crire C:\UPS.LOG.', '', '', MB_ICONEXCLAMATION);
End;

Procedure SetView(V : LongInt);
Begin
  If (V < 0) Or (V >= NView) Then Exit;
  If V <> View Then
  Begin
    TopLine := 0;
    LogShown := -1;
  End;
  View := V;
  SyncMenu;
  Update;
End;

Procedure Scroll(N : LongInt);
Begin
  If (View = VW_STATE) Then
  Begin
    If NUps > 0 Then
    Begin
      Sel := Sel + N;
      If Sel < 0 Then Sel := 0;
      If Sel > NUps - 1 Then Sel := NUps - 1;
      SyncMenu;
      Update;
    End;
    Exit;
  End;
  If (View <> VW_LOG) And (View <> VW_DETAIL) Then Exit;
  TopLine := TopLine + N;
  If TopLine > NLines - TxtRows Then TopLine := NLines - TxtRows;
  If TopLine < 0 Then TopLine := 0;
  Update;
End;

{ confirmation avant de cocher l'arret automatique }
Procedure ToggleShut;
Begin
  If Not OptShut Then
  Begin
    BigLen := 0;
    BigAdd('Arr'#136'ter le syst'#138'me automatiquement quand l''UPS est'#10);
    BigAdd('sur batterie et que la batterie devient faible ?'#10#10);
    BigAdd('Un compte '#133' rebours de ' + IStr(OptDelay) + ' s pr'#130'c'#138'de l''arr'#136't ; il peut'#10);
    BigAdd(#136'tre annul'#130' (bouton Annuler l''arr'#136't ou '#144'chap).');
    If Box2('Arr'#136't automatique', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
    OptShut := True;
  End
  Else
  Begin
    OptShut := False;
    If CountOn Then CancelShutdown;
  End;
  SaveOpts;
  SyncMenu;
End;

Procedure OptClick(Id : LongInt);
Begin
  Case Id Of
    1 : OptLowPct := Clip(OptLowPct - 5, 5, 95);
    2 : OptLowPct := Clip(OptLowPct + 5, 5, 95);
    3 : OptLowMin := Clip(OptLowMin - 1, 1, 60);
    4 : OptLowMin := Clip(OptLowMin + 1, 1, 60);
    5 : OptUseUpsLow := Not OptUseUpsLow;
    6 : ToggleShut;
    7 : OptDelay := Clip(OptDelay - 10, 10, 600);
    8 : OptDelay := Clip(OptDelay + 10, 10, 600);
    9 : OptFront := Not OptFront;
    10 : OptBeep := Not OptBeep;
    11 : OptUsb := Not OptUsb;
    12..15 : OptCom[Id - 11] := Not OptCom[Id - 11];
    16 : OptPoll := Clip(OptPoll - 1, 1, 30);
    17 : OptPoll := Clip(OptPoll + 1, 1, 30);
    18 : Begin DoSaveLog; Exit; End;
    19 : Begin DoDetect; Exit; End;
  End;
  If Id <> 6 Then SaveOpts;
  SyncMenu;
  Update;
End;

Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('UPS surveille les alimentations sans interruption.'#10#10);
  BigAdd('D'#130'tecter (F5) : UPS USB (classe HID Power Device :'#10);
  BigAdd('CyberPower, APC, Eaton...) et UPS s'#130'rie (Megatec Q1,'#10);
  BigAdd('APC smart) sur COM2 '#133' COM4 (COM1 : option).'#10#10);
  BigAdd('Onglets (Tab) : '#144'tat, Graphique, Journal, D'#130'tails,'#10);
  BigAdd('Options. Fl'#138'ches : UPS suivant ou d'#130'filement.'#10#10);
  BigAdd('Batterie faible : sur batterie et sous le seuil de'#10);
  BigAdd('charge ou d''autonomie. L''arr'#136't automatique du syst'#138'me'#10);
  BigAdd('ne se fait que s''il est coch'#130', apr'#138's un compte '#133#10);
  BigAdd('rebours que '#144'chap annule.'#10#10);
  BigAdd('Sans UPS : UPS -> Mode d'#130'monstration.');
  Dummy := Box2('Utilisation', MB_OK Or MB_ICONINFO);
End;

Procedure ShowProto;
Begin
  BigLen := 0;
  BigAdd('USB, classe HID Power Device (pages 84h et 85h) :'#10);
  BigAdd('rapports de caract'#130'ristique (GET_REPORT) et d''entr'#130'e.'#10);
  BigAdd('Vendeurs connus : CyberPower (0764h), APC (051Dh),'#10);
  BigAdd('Eaton/MGE (0463h), Tripp Lite (09AEh), Liebert (10AFh),'#10);
  BigAdd('Powerware, Phoenixtec, Powercom, Belkin, Delta.'#10#10);
  BigAdd('S'#130'rie (2400 bauds) : Megatec Q1 (nombreux UPS'#10);
  BigAdd('d''entr'#130'e de gamme) et APC smart (Smart-UPS).'#10#10);
  BigAdd('Les UPS USB-s'#130'rie ou "USB Megatec" (convertisseur'#10);
  BigAdd('Cypress, protocole propre) ne sont pas lus.');
  Dummy := Box2('Protocoles et UPS reconnus', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  BigLen := 0;
  BigAdd('UPS - OS2-Zero'#10#10'Surveillance des alimentations sans interruption :'#10);
  BigAdd('UPS USB HID Power Device (CyberPower, APC, Eaton...)'#10'et UPS s'#130'rie (Megatec Q1, APC smart), graphique,'#10);
  BigAdd('journal, arr'#136't propre du syst'#138'me.'#10#10'Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := Box2('A propos de UPS', MB_OK Or MB_ICONINFO);
End;

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var K, XX, W : LongInt;
Begin
  If Y < TopH Then
  Begin
    XX := 4;
    For K := 0 To NView - 1 Do
    Begin
      W := Length(ViewName[K]) * 8 + 20;
      If (X >= XX) And (X <= XX + W) Then SetView(K);
      XX := XX + W + 2;
    End;
    If (X >= 476) And (X <= 576) Then DoDetect;
    Exit;
  End;
  Case View Of
    VW_STATE :
      Begin
        If AlertOn Then
        Begin
          If CountOn And (X >= LX2 - 170) And (X <= LX2 - 14) And (Y >= 84) And (Y <= 112) Then
          Begin
            CancelShutdown;
            SyncMenu;
            Update;
          End;
        End
        Else If (Y >= LRow0) And (Y < LRow0 + MaxUps * 16) And (X > LX1) And (X < LX2) Then
        Begin
          K := (Y - LRow0) Div 16;
          If K < NUps Then
          Begin
            Sel := K;
            If Dbl Then SetView(VW_DETAIL) Else Begin SyncMenu; Update; End;
          End;
        End;
      End;
    VW_OPT :
      For K := 0 To NCtl - 1 Do
        If (X >= CtlX1[K]) And (X <= CtlX2[K]) And (Y >= CtlY1[K]) And (Y <= CtlY2[K]) Then
        Begin
          OptClick(CtlId[K]);
          Exit;
        End;
    VW_LOG, VW_DETAIL :
      If (X >= 611) And (X <= 627) Then
      Begin
        If Y <= 45 Then Scroll(-1)
        Else If Y >= 381 Then Scroll(1)
        Else If Y < 212 Then Scroll(-(TxtRows - 1))
        Else Scroll(TxtRows - 1);
      End;
  End;
End;

Procedure Quit;
Begin
  Dummy := WinPostMsg(MainFr, WM_QUIT, 0, 0);
End;

Procedure TickAll;
Var U, T : LongInt;
Begin
  If DemoOn Then Exit;
  If DetState <> 0 Then DetTick;
  For U := 0 To NUps - 1 Do
    Case Ups[U].Bus Of
      BUS_USB : HidTick(U);
      BUS_MEGATEC, BUS_APC : SerTick(U);
    End;
  { branchements : le bus USB est relu toutes les 5 s }
  T := MsNow;
  If (DetState = 0) And OptUsb And DllReady And (T - LastUsbScan >= 5000) Then
  Begin
    LastUsbScan := T;
    UsbRescan;
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk, T : LongInt;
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
          If Not DemoOn Then StartDetect;
          Update;
        End
        Else If Id = TM_TICK Then
        Begin
          If Not ShutDone Then TickAll;
          Inc(AnimT);
          T := MsNow;
          If (InDlg = 0) And (Dirty Or CountOn Or AlertOn) And (T - LastDraw >= 250) Then Update;
        End
        Else If Id = TM_SEC Then
        Begin
          If ShutDone Then Exit;
          If DemoOn Then DemoTick;
          CheckAlerts;
          T := MsNow;
          If T - LastSample >= 2000 Then
          Begin
            LastSample := T;
            Sample;
          End;
          SyncMenu;
          If InDlg = 0 Then Update;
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
          cmSaveLog : DoSaveLog;
          cmQuit : Quit;
          cmDetect : DoDetect;
          cmNext : If NUps > 1 Then Begin Sel := (Sel + 1) Mod NUps; SyncMenu; Update; End;
          cmTest : DoTest;
          cmMute : DoMute;
          cmOutage : DoOutage;
          cmDemo : SetDemo(Not DemoOn);
          cmView0..cmView0 + NView - 1 : SetView(Id - cmView0);
          cmSpan10 : Begin Span := 300; SyncMenu; Update; End;
          cmSpan60 : Begin Span := HistN; SyncMenu; Update; End;
          cmClearLog : Begin LogN := 0; LogHead := 0; LogSaved := 0; LogShown := -1; Update; End;
          cmSettings : SetView(VW_OPT);
          cmOptShut : Begin ToggleShut; Update; End;
          cmOptBeep : OptClick(10);
          cmOptFront : OptClick(9);
          cmOptCom1 : OptClick(12);
          cmCancel : Begin CancelShutdown; SyncMenu; Update; End;
          cmHelp : ShowHelp;
          cmProto : ShowProto;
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
            VK_F5 : DoDetect;
            VK_ESC : Begin CancelShutdown; SyncMenu; Update; End;
            VK_TAB : SetView((View + 1) Mod NView);
            VK_BACKTAB : SetView((View + NView - 1) Mod NView);
            VK_UP : Scroll(-1);
            VK_DOWN : Scroll(1);
            VK_PAGEUP : Scroll(-(TxtRows - 1));
            VK_PAGEDOWN : Scroll(TxtRows - 1);
            VK_HOME : If View <> VW_STATE Then Scroll(-MaxLines);
            VK_END : If View <> VW_STATE Then Scroll(MaxLines);
            VK_ENTER, VK_NEWLINE : If View = VW_STATE Then SetView(VW_DETAIL);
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
  MAdd(cmSaveLog, '~Enregistrer le journal (C:\UPS.LOG)');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~UPS');
  MAdd(cmDetect, '~D'#130'tecter les UPS'#9'F5');
  MAdd(cmNext, 'UPS ~suivant');
  MAdd(0, '');
  MAdd(cmTest, '~Essai de la batterie...');
  MAdd(cmMute, 'Couper l''~alarme sonore...');
  MAdd(0, '');
  MAdd(cmOutage, 'Simuler une ~coupure de courant');
  MAdd(cmDemo, 'Mode d'#130'~monstration');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmView0, #144'~tat');
  MAdd(cmView0 + 1, '~Graphique');
  MAdd(cmView0 + 2, '~Journal des '#130'v'#130'nements');
  MAdd(cmView0 + 3, '~D'#130'tails de l''UPS'#9'Entr'#130'e');
  MAdd(cmView0 + 4, '~Options');
  MAdd(0, '');
  MAdd(cmSpan10, 'Graphique sur ~10 minutes');
  MAdd(cmSpan60, 'Graphique sur une ~heure');
  MAdd(0, '');
  MAdd(cmClearLog, '~Effacer le journal');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmSettings, '~R'#130'glages...');
  MAdd(0, '');
  MAdd(cmOptShut, '~Arr'#136'ter le syst'#138'me si la batterie est faible');
  MAdd(cmCancel, 'A~nnuler l''arr'#136't programm'#130#9'Echap');
  MAdd(0, '');
  MAdd(cmOptFront, '~Fen'#136'tre au premier plan lors d''une alerte');
  MAdd(cmOptBeep, '~Bip du PC aux '#130'v'#130'nements');
  MAdd(cmOptCom1, 'Examiner ~COM1 (console du noyau)');
  MSubEnd;
  MSubBegin(304, 'A~ide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmProto, '~Protocoles et UPS reconnus');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de UPS...');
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

Procedure OutState(U : LongInt);
Var S : String;
Begin
  S := '  ' + UpsName(U) + ' : ' + StateText(U) + ', batterie ' + ValStr(U, V_CHARGE) + ', autonomie ' +
       ValStr(U, V_RUNTIME);
  Out(S);
  Out('    entree ' + ValStr(U, V_VIN) + ', sortie ' + ValStr(U, V_VOUT) + ', frequence ' + ValStr(U, V_FIN) +
      ', charge ' + ValStr(U, V_LOAD) + ', batterie ' + ValStr(U, V_VBAT) + ', temperature ' + ValStr(U, V_TEMP));
End;

Procedure RunTest;
Var K, U, T0, R : LongInt;
Begin
  Out('UPS /TEST');
  DefaultOpts;
  If DemoOn Then
  Begin
    Out('Mode demonstration : donnees SIMULEES');
    DemoSetup;
    For K := 1 To 5 Do
    Begin
      DemoTick;
      CheckAlerts;
      Sample;
    End;
    OutState(0);
    Out('Coupure simulee :');
    DemoOut := True;
    For K := 1 To 90 Do
    Begin
      DemoTick;
      CheckAlerts;
      Sample;
    End;
    OutState(0);
    Out('Alerte : ' + IStr(Ord(AlertOn)) + ', batterie faible : ' + IStr(Ord(LowOn)));
    DemoOut := False;
    For K := 1 To 5 Do
    Begin
      DemoTick;
      CheckAlerts;
      Sample;
    End;
    OutState(0);
  End
  Else
  Begin
    OpenUsb;
    Case DllState Of
      0 : Out('GAMEPAD.DLL : absente');
      1 : Out('GAMEPAD.DLL : incomplete (' + DllMissing + ' manque)');
    Else
      Out('GAMEPAD.DLL : chargee, GpOpen = ' + IStr(OpenRc) + ', UsbIntOpen : ' + IStr(Ord(FnIntOpen <> 0)));
    End;
    StartDetect;
    T0 := MsNow;
    While (DetState <> 0) And (MsNow - T0 < 20000) Do
    Begin
      DetTick;
      Dummy := DosSleep(20);
    End;
    Out('Controleurs USB : ' + IStr(NHost) + ', peripheriques USB : ' + IStr(NUsb) + ', UPS : ' + IStr(NUps));
    For K := 0 To NUsb - 1 Do
      Out('  USB ' + Hex4(UVid[K]) + ':' + Hex4(UPid[K]) + ' genre ' + IStr(UKind[K]) + ' (' + UKName[K] + ') ' +
          UManu[K] + ' ' + UProd[K]);
    For K := 1 To 4 Do Out('  COM' + IStr(K) + ' : etat ' + IStr(ComState[K]));
    For R := 1 To 3 Do
    Begin
      T0 := MsNow;
      While MsNow - T0 < 2200 Do
      Begin
        For U := 0 To NUps - 1 Do
          Case Ups[U].Bus Of
            BUS_USB : HidTick(U);
            BUS_MEGATEC, BUS_APC : SerTick(U);
          End;
        Dummy := DosSleep(30);
      End;
      CheckAlerts;
      Sample;
      Out('Lecture ' + IStr(R) + ' :');
      For U := 0 To NUps - 1 Do OutState(U);
    End;
    For U := 0 To NUps - 1 Do
    Begin
      NLines := 0;
      AddDetails(U);
      OutLines;
    End;
  End;
  NLines := 0;
  AddLog;
  OutLines;
  LoadFont;
  InitBmi;
  T0 := MsNow;
  For K := 0 To NView - 1 Do
  Begin
    View := K;
    RenderAll;
  End;
  Out('Police : 8 x ' + IStr(FontH) + ', dessin des 5 onglets : ' + IStr(MsNow - T0) + ' ms');
  CloseAll;
  If UsbOpened And (DllState = 2) And (OpenRc >= 0) Then Dummy := DCall(FnClose, 0, 0, 0, 0, 0, 0, 0);
  Out('UPS /TEST : fin');
End;

Var
  Fl, CX, CY, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

Begin
  TestMode := False; ToCon := False; DemoOn := False; TestPort := 0;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn('UPS : surveillance des alimentations sans interruption (onduleurs).');
      WriteLn;
      WriteLn('Syntaxe : UPS [/DEMO] [/TEST [/CON] [/PORT:n]]');
      WriteLn;
      WriteLn('  /DEMO    mode d'#130'monstration (UPS simul'#130')');
      WriteLn('  /TEST    d'#130'tection et trois lectures, r'#130'sultats sur COM1 (sans fen'#136'tre)');
      WriteLn('  /CON     avec /TEST : sur la sortie standard au lieu de COM1');
      WriteLn('  /PORT:n  n''examiner que le port s'#130'rie COMn (2 '#133' 4)');
      Halt(0);
    End;
    If (S = '/TEST') Or (S = '-TEST') Then TestMode := True;
    If S = '/CON' Then ToCon := True;
    If S = '/DEMO' Then DemoOn := True;
    If Copy(S, 1, 6) = '/PORT:' Then
    Begin
      Val(Copy(S, 7, 2), TestPort, E);
      If (E <> 0) Or (TestPort < 2) Or (TestPort > 4) Then TestPort := 0;
    End;
  End;
  View := VW_STATE; TopLine := 0; NLines := 0; InDlg := 0; NUps := 0; Sel := 0;
  Span := 300; LogShown := -1;
  TimersOn := False; Dirty := True; PrevOk := False;
  MainCl := 0; MainFr := 0; MenuH := 0;
  LogN := 0; LogHead := 0; LogSaved := 0; AnimT := 0; LastDraw := 0; LastSample := 0; LastUsbScan := 0;
  UsbOpened := False; DllState := 0; NHost := 0; NUsb := 0; NTried := 0; NFldAll := 0;
  DetState := 0; DetMsg := ''; IPendN := 0;
  AlertOn := False; LowOn := False; CountOn := False; Cancelled := False; ShutDone := False; AlertUps := -1;
  OptMsg := ''; OptMsgT := 0;
  For K := 1 To 4 Do ComState[K] := 0;
  For K := 0 To MaxUps - 1 Do SerUser[K] := '';
  Seed := MsNow Or 1;
  DefaultOpts;
  If TestMode Then
  Begin
    RunTest;
    Halt(0);
  End;
  LoadOpts;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadFont;
  InitBmi;
  Dummy := WinRegisterClass(Hab, Z('UpsMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  If DemoOn Then S := 'UPS - D'#130'monstration (donn'#130'es simul'#130'es)' Else S := 'UPS';
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('UpsMain'), Z2(S), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Halt(1);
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
  If DemoOn Then DemoSetup
  Else Dummy := WinStartTimer(Hab, MainCl, TM_START, 150);
  SyncMenu;
  StartTimers;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopTimers;
  CloseAll;
  If UsbOpened And (DllState = 2) And (OpenRc >= 0) Then Dummy := DCall(FnClose, 0, 0, 0, 0, 0, 0, 0);
  Dummy := WinDestroyWindow(MainFr);
End.
