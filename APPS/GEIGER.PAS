{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GEIGER - Compteur Geiger : debit de dose mesure par un
                compteur GQ GMC (300E, 320, 500+, 600 PRO, 800...) relie
                par USB ou par un port serie, echelle des dangers
                (dossier Urgence).
}

Program GEIGER;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\GEIGER.PAS   (produit GEIGER.EXE)

  Application de Presentation Manager qui lit un compteur Geiger de la
  famille GQ GMC (GQ Electronics : GMC-300, 300E, 300E+, 300S, 320, 320+,
  320S, 500, 500+, 510, 600, 600+, 600 PRO, 800, SE...) et montre le debit
  de dose sur un grand cadran a aiguille gradue en ECHELLE DES DANGERS,
  avec l'afficheur numerique, les moyennes, la dose cumulee, l'historique,
  les alarmes et l'enregistrement des mesures. Le tableau de gauche situe
  la mesure parmi des reperes concrets (fond naturel, avion, seuils
  d'intervention de l'AIEA, limites annuelles, irradiation aigue).

  Fenetre (632 x 420 points, apparence d'OS/2 Warp 3) :
    en haut, l'appareil et sa liaison (modele, micrologiciel, port, vitesse),
      le temoin d'enregistrement et le temoin d'alarme (clignotant) ;
    a gauche, l'echelle des dangers : 11 reperes de 0,1 uSv/h a 10 Sv/h,
      chacun avec un petit dessin (pixel art des tableaux Ico), sa valeur,
      son texte et la couleur de sa zone ; la ligne du niveau atteint est
      mise en evidence et un triangle donne la position exacte ;
    au centre, le cadran : echelle logarithmique de 0,01 uSv/h a 10 Sv/h
      (9 decades sur 240 degres), anneau colore des 7 zones de danger,
      graduations, aiguille amortie, repere rouge du maximum, valeur et
      niveau en clair sous l'axe ;
    a droite, l'afficheur noir a chiffres a sept segments (debit dans
      l'unite choisie, CPM et CPS), le niveau de danger sur sa couleur avec
      le conseil correspondant, et les mesures : moyennes glissantes 1 min,
      10 min et 1 h, maximum, dose cumulee de la session, duree ;
    en bas, l'historique (5 min, 1 h ou 24 h ; echelle logarithmique ou
      lineaire ; bandes des zones de danger en fond, seuil d'alarme en
      tirets) ; une ligne d'etat (liaison, dernier echange, enregistrement).
  Le dessin se fait dans une image 8 bits en memoire (police 8 x 16 du VGA
  par VioGetFont ; petite police 5 x 7 des etiquettes, tableau Sm57)
  recopiee par GpiDrawBits ; a la minuterie (100 ms) seules les zones qui
  changent sont recopiees, et rien n'est dessine hors de WM_PAINT quand un
  menu ou une boite est ouvert (PM ne decoupe pas le dessin).

  Echelle des dangers (debit de dose ambiant, en uSv/h ; valeurs prudentes) :
    zone 0  moins de 0,3       Normal : fond naturel (vert)
    zone 1  0,3 a 1            Legerement eleve (fond naturel eleve :
                               granite, altitude ; verifier la source)
    zone 2  1 a 10             Eleve : limiter le temps de sejour
    zone 3  10 a 100           Tres eleve : quitter les lieux
    zone 4  100 a 1 000        Dangereux : s'eloigner, se mettre a l'abri
                               (AIEA OIL2 : 100 uSv/h, relogement)
    zone 5  1 a 100 mSv/h      Tres dangereux : evacuer
                               (AIEA OIL1 : 1 000 uSv/h, evacuation)
    zone 6  100 mSv/h et plus  Danger de mort : 1 Sv en moins de 10 h
  Reperes et sources (verifies ; arrondis prudents) :
    - fond naturel : UNSCEAR 2008, rayonnement gamma exterieur moyen
      0,059 uGy/h (0,01 a 0,2 selon le sol) ; dose annuelle moyenne de
      toutes les sources naturelles 2,4 mSv/an ;
    - limites annuelles : CIPR 103 (2007), public 1 mSv/an (0,11 uSv/h en
      continu), travailleurs 20 mSv/an (moyenne sur 5 ans) ;
    - avion de ligne en croisiere : environ 2 a 5 uSv/h (CIPR 132, 2016) ;
    - criteres operationnels d'intervention de l'AIEA (EPR-NPP-OILs, 2017)
      a 1 m du sol : OIL1 1 000 uSv/h evacuation, OIL2 100 uSv/h
      relogement, OIL3 1 uSv/h restriction des aliments locaux ;
    - critere d'evacuation retenu a Fukushima : 20 mSv/an (3,8 uSv/h) ;
    - irradiation aigue (AIEA/OMS) : syndrome d'irradiation aigue a partir
      d'environ 1 Gy (1 Sv) au corps entier ; DL50/60 de 3 a 5 Gy sans
      soins (4 Sv retenus) ; intervenants d'urgence : 100 mSv (biens),
      500 mSv (sauver des vies), AIEA GSR Part 7 ;
    - doses ponctuelles (Aide -> Echelle des dangers) : radiographie du
      thorax 0,02 a 0,1 mSv, scanner 2 a 10 mSv, vol Paris-Montreal
      environ 0,03 a 0,05 mSv.
  Un compteur Geiger mesure des impulsions (CPM : coups par minute) ; le
  debit en uSv/h est une estimation pour le rayonnement gamma, par le
  facteur de conversion du tube (CPM par uSv/h). Le Sv et le Gy sont egaux
  pour les photons (uGy/h = uSv/h) ; 1 mR/h = 10 uSv/h (approximation
  courante : 1 R ~ 0,01 Sv).

  Facteurs de conversion par defaut (CPM par uSv/h), d'apres GeigerLog
  1.5 (gdev_gmc.py, sourceforge.net/projects/geigerlog) et le micrologiciel
  des appareils :
    GMC-300, 300E, 300E+, 320, 320+, 500, 500+ (tube M4011)  154
    GMC-300S, 320S                                          161,54
    GMC-600, 600+, 600 PRO (tube LND 7317 ; GQ : 379)       348
    GMC-800                                                 153,8
    deuxieme tube du 500+ (tube SI-3BG, sensibilite faible)  21,4
  Le facteur reste reglable (Outils -> Facteur de conversion) ; la boite
  propose aussi le point d'etalonnage lu dans la configuration de
  l'appareil (GETCFG : CPM sur 2 octets gros-boutiste a l'octet 8, uSv/h en
  reel simple a l'octet 10, petit-boutiste sur les 300/320, gros-boutiste
  sur les 500/600).

  Protocole des compteurs GQ (GQ-RFC1201 pour les 300/320, GQ-RFC1801 pour
  les 500/600/800 ; sources : GeigerLog 1.5 et pygmc 0.16, sur PyPI) :
  commandes ASCII entre < et >>, reponses binaires :
    <GETVER>>         modele et micrologiciel en ASCII, 14 octets ou plus
                      ("GMC-300Re 4.54", "GMC-500+Re 2.42" ; le 320+V5
                      contient un octet nul : "GMC-320+V5"#0"RRe 5.73") :
                      lu jusqu'au silence ;
    <GETCPM>>         CPM, 2 octets (300/320) ou 4 octets (500/600/800),
                      gros-boutiste ;
    <GETCPS>>         CPS, idem ; sur 2 octets seuls les 14 bits bas
                      comptent (les deux bits hauts sont reserves) ;
    <HEARTBEAT1>>     l'appareil envoie le CPS chaque seconde (2 ou 4
                      octets) ; <HEARTBEAT0>> l'arrete (sans reponse :
                      attendre 0,5 s puis vider la reception) ;
    <GETSERIAL>>      numero de serie, 7 octets (montre en hexadecimal) ;
    <GETVOLT>>        pile : 1 octet en dixiemes de volt (300/320) ou 5
                      octets ASCII "4.1v"#0 (500/600) ;
    <GETDATETIME>>    7 octets AA MM JJ HH MM SS AAh ;
    <SETDATETIME[AA MM JJ HH MM SS]>>  six octets binaires, reponse AAh ;
    <GETTEMP>>        4 octets : entier, decimale, signe (0 positif), AAh
                      (320 et suivants ; souvent sans valeur sur les 500) ;
    <GETGYRO>>        7 octets : X, Y, Z signes sur 16 bits, AAh ;
    <GETCFG>>         configuration, 256 octets (300/320) ou 512 (500/600) ;
    <SPIR[A2 A1 A0 L1 L0]>>  lecture de la memoire de l'historique a
                      l'adresse A (24 bits), L octets ; les 300E+ et 320
                      rendent L + 1 octets (on demande L - 1) ;
    <POWERON>>, <POWEROFF>>, <REBOOT>>, <KEYn>>  (non utilises ici).
  Historique (SPIR) : suite d'octets ; 55h AAh 00h AA MM JJ HH MM SS 55h AAh
  m (m : 0 arret, 1 CPS chaque seconde, 2 CPM chaque minute, 3 CPM chaque
  heure, 4 et 5 au-dessus d'un seuil) commence une periode ; 55h AAh 01h H L
  est une valeur sur 2 octets ; 55h AAh 02h n texte : une note de n octets ;
  55h AAh 03h et 04h : valeurs sur 3 et 4 octets ; 55h AAh 05h t : tube
  choisi ; tout autre octet est une valeur (CPS ou CPM) ; FFh : memoire
  vide. Le 500+ 1.18 et 1.21 echangent les codes 02h/03h/04h (defaut connu,
  corrige ici d'apres GeigerLog).
  Vitesses : 57 600 bauds (GMC-300, 300E, 300E+ anciens) ou 115 200
  (320, 500, 600, 800, 300E+ recents), 8 bits, sans parite, 1 bit d'arret ;
  la detection essaie 115 200 puis 57 600 (ou la vitesse choisie).

  Liaisons (Appareil -> Connexion ; Appareil -> Detecter : USB puis COM2,
  COM3, COM4) :
    1. USB direct : la prise USB des GMC est un convertisseur USB-serie.
       L'application porte son propre pilote et parle au peripherique par
       la couche USB generique de GAMEPAD.DLL (chargee par DosLoadModule :
       UsbDevCount, UsbDevInfo, UsbCtl, UsbStrOpen/Read/Write/Close ; les
       flux en bloc n'existent que sur EHCI et xHCI) :
         WCH CH340/CH341 (1A86:7523, 1A86:5523, 1A86:7522), puce des GMC :
           sequence du pilote ch341 de Linux : lecture de la version (5Fh),
           initialisation (A1h), vitesse par le registre 1312h (facteur et
           diviseur : 115 200 -> CC83h, 57 600 -> 9883h), format 8N1 par
           le registre 2518h (C3h), lignes DTR et RTS (A4h, inverse) ;
           points en bloc 02h et 82h ;
         FTDI FT232 (0403:6001, 6015) : remise a zero (00h), vitesse (03h,
           diviseur de 3 MHz en huitiemes : 115 200 -> 26, 57 600 ->
           C034h), format (04h), controle de flux (02h), DTR/RTS (01h),
           latence 2 ms (09h) ; chaque paquet recu commence par 2 octets
           d'etat du modem, retires ici ;
         Silicon Labs CP210x (10C4:EA60) : IFC_ENABLE (00h), vitesse en
           4 octets (1Eh), format (03h), DTR/RTS (07h).
       Seul le FTDI peut etre essaye dans QEMU (-device usb-serial).
       La pile de GAMEPAD.DLL enumere les ports apres son ouverture : la
       premiere recherche attend jusqu'a 2,5 s qu'un convertisseur
       apparaisse. Si aucun n'est trouve, le journal des evenements
       liste les controleurs (GpHostInfo) et les ports occupes
       (GpPortInfo) avec leur VID:PID, pour voir ce qui manque.
    2. Port serie COM2, COM3 ou COM4 (UART 16550 a 2F8h, 3E8h, 2E8h, scrute
       sans interruption ; les programmes d'OS2-Zero s'executent en anneau
       0 et lisent les ports par IN/OUT). COM1 (3F8h) est la console serie
       du noyau : propose avec un avertissement. C'est le chemin de
       VirtualBox et de QEMU (le port USB-serie de l'hote relie a un COM de
       la machine virtuelle). La FIFO de 16 octets ne suffit pas pour les
       longues reponses (GETCFG, SPIR) : elles sont lues d'un trait, les
       interruptions masquees, par blocs de 256 octets au plus (50 ms).
    3. Demonstration : appareil simule dans l'application (tirage de
       Poisson) : fond naturel (environ 20 CPM), source qui s'approche puis
       s'eloigne (jusqu'a environ 40 uSv/h), incident grave (jusqu'a
       environ 200 mSv/h ; detecteur ideal, sans saturation du tube).
  La communication se fait dans un fil d'execution (DosCreateThread) : il
  ouvre la liaison, detecte l'appareil (HEARTBEAT0, GETVER), lit ses
  informations, puis chaque seconde GETCPM et GETCPS (mode interrogation)
  ou recoit le battement (HEARTBEAT1) ; il depose les echantillons dans une
  file que la minuterie de la fenetre traite (statistiques, historique,
  alarmes, journal CSV). Les demandes de la fenetre (informations, mise a
  l'heure, lecture de l'historique, deconnexion) passent par des drapeaux.

  Mesures : le CPM affiche est celui de l'appareil (GETCPM) ou, en mode
  battement et en demonstration, la somme glissante des CPS avec une
  estimation rapide : quand les 5 dernieres secondes s'ecartent de plus de
  3 ecarts types (loi de Poisson) de la moyenne d'une minute, la fenetre
  de calcul repart de 5 s puis s'allonge jusqu'a 60 s. Moyennes 1 min,
  10 min, 1 h (sommes glissantes des CPS) ; dose cumulee = somme du debit
  x duree ; historique : 3 600 points d'une seconde et 1 440 points d'une
  minute.

  Alarmes (Outils -> Alarmes) : seuil de debit (uSv/h) et seuil de dose
  cumulee (uSv) ; signal sonore (MDM.DLL : tonalite ; sinon DosBeep),
  clignotement du temoin, journal des evenements (Outils -> Journal).
  Echap acquitte l'alarme. Option : clics des impulsions (MDM).

  Enregistrement : Fichier -> Demarrer l'enregistrement : journal CSV
  (separateur ";" et virgule decimale) : date, heure, CPS, CPM, uSv/h, dose ;
  sur le CD, le fichier va sur D:. Exporter le graphe ou tout le tableau
  de bord en BMP ; Copier les mesures (presse-papiers). Reglages gardes
  dans GEIGER.INI (repertoire du programme, sinon D:\).

  Ligne de commande : GEIGER [/DEMO] [/COM2|/COM3|/COM4|/COM1] [/USB]
  [/TEST]. /TEST : essais sans fenetre, sortie sur COM1 (conversions,
  decodage des reponses, niveaux, statistiques, ligne CSV, pilotes USB).
  Clavier : F5 detecter, F1 aide, F3 quitter, Echap acquitter l'alarme,
  Ctrl+C copier les mesures. }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033; WM_MENUEND = $0035;
  WM_ERASEBACKGROUND = $004F; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  WS_VISIBLE = $80000000; WS_GROUP = $00010000; WS_TABSTOP = $00020000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192; FID_MENU = $8005;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_INFORMATION = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400; CBS_DROPDOWNLIST = 4;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  CLR_PALEGRAY = 15;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;

  { commandes des menus }
  CM_RECSTART = 101; CM_RECSTOP = 102; CM_EXPGRAPH = 103; CM_EXPPANEL = 104; CM_COPY = 105; CM_QUIT = 106;
  CM_CONNECT = 201; CM_DETECT = 202; CM_DISCONNECT = 203; CM_INFO = 204; CM_SETTIME = 205; CM_HIST = 206;
  CM_DEMO0 = 210;                  { 210 .. 212 : demonstration }
  CM_UNIT0 = 300;                  { 300 .. 303 : unites }
  CM_SCLOG = 310; CM_SCLIN = 311;
  CM_DUR0 = 320;                   { 320 .. 322 : 5 min, 1 h, 24 h }
  CM_CLICKS = 330;
  CM_ALARMS = 401; CM_FACTOR = 402; CM_RESETDOSE = 403; CM_RESETALL = 404; CM_EVENTS = 405; CM_ACK = 406;
  CM_HELP = 501; CM_SCALE = 502; CM_PROTO = 503; CM_ABOUT = 504;

  { image de la fenetre }
  IW = 632; IH = 420;
  { couleurs (index de la palette de l'image) }
  cGris = 0; cBlanc = 1; cNoir = 2; cGrisF = 3; cMarine = 4; cBleu = 5; cVert = 6; cJaune = 7; cOrange = 8;
  cRouge = 9; cRougeC = 10; cVertC = 11; cLcd = 12; cLcdDim = 13; cCyan = 14; cBrun = 15; cViolet = 16;
  cRose = 17; cVertF = 18; cBleuM = 19; cGrisC = 20; cRougeF = 21; cGrisL = 22; cGrisLcd = 23; cLime = 24;
  cJauneF = 25; cBordeaux = 26;
  cPale0 = 27;                     { 27 .. 33 : teintes pales des 7 zones }
  cCreme = 34; cAmbre = 35; cPeau = 36; cBleuF = 37; cGrisM = 38;
  NPAL = 39;

  NZONE = 7;
  NREF = 11;                       { reperes de l'echelle de gauche }
  HSEC = 3600;                     { historique : secondes }
  HMIN = 1440;                     { historique : minutes }
  NMODEL = 9;
  EVMAX = 200;                     { journal des evenements }
  HISTMAXB = 1048576;              { historique de l'appareil : 1 Mo au plus }

  { liaison }
  TR_NONE = 0; TR_COM = 1; TR_USB = 2; TR_DEMO = 3;
  { choix de connexion : 0 automatique, 1 USB, 2 COM2, 3 COM3, 4 COM4, 5 COM1, 6 demonstration }
  CX_AUTO = 0; CX_USB = 1; CX_COM2 = 2; CX_COM3 = 3; CX_COM4 = 4; CX_COM1 = 5; CX_DEMO = 6;
  { etat du fil de communication }
  ST_OFF = 0; ST_SEARCH = 1; ST_ON = 2; ST_FAIL = 3; ST_LOST = 4;
  { demandes au fil }
  RQ_CONNECT = 1; RQ_DISC = 2; RQ_INFO = 4; RQ_SETTIME = 8; RQ_HIST = 16; RQ_QUIT = 32;
  { puces USB-serie }
  CH_FTDI = 1; CH_CH34X = 2; CH_CP210X = 3;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  TDlgStr = String[80];

Var
  Dummy, Hab, Hmq, FrameW, Client, MenuW : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  TestMode : Boolean;
  ExeDir, DefDir : String;

{ --- PMWIN.DLL, PMGPI.DLL, VIOCALLS.DLL, DOSCALLS.DLL --- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(HPar, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HDesk, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function GetTickCount : LongInt; External 'DOSCALLS';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  RdB := P^[0];
End;

Procedure WrB(A, V : LongInt);
Var P : PBytes;
Begin
  P := Pointer(A);
  P^[0] := V And 255;
End;

Function RdL(A : LongInt) : LongInt;
Begin
  RdL := RdB(A) Or (RdB(A + 1) Shl 8) Or (RdB(A + 2) Shl 16) Or (RdB(A + 3) Shl 24);
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
  WrB(A, V And 255); WrB(A + 1, (V Shr 8) And 255); WrB(A + 2, (V Shr 16) And 255); WrB(A + 3, (V Shr 24) And 255);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < 255) And (RdB(A + K) <> 0) Do
  Begin
    S := S + Chr(RdB(A + K));
    Inc(K);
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

{ entier avec separateur des milliers (espace) : 115 200 }
Function IStrK(V : LongInt) : String;
Var S, R : String; K, N : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And ((N Mod 3) = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If Neg Then R := '-' + R;
  IStrK := R;
End;

Function IStr2(V : LongInt) : String;
Begin
  IStr2 := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Function HexN(V, N : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := Hx[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexN := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or ((B And $FFFF) Shl 16);
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function MaxR(A, B : Double) : Double;
Begin
  If A > B Then MaxR := A Else MaxR := B;
End;

Function MinR(A, B : Double) : Double;
Begin
  If A < B Then MinR := A Else MinR := B;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then Cut := Copy(S, 1, N) Else Cut := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

{ masque les exceptions du x87 (le runtime d'OS2PC charge 1332h) : une
  reponse aberrante d'un appareil ne doit jamais arreter le programme ; les
  calculs restent proteges par des bornes }
Procedure FpuQuiet;
Var W : Word;
Begin
  W := 0;
  asm
    fnstcw W
  end;
  W := W Or $3F;
  asm
    fldcw W
  end;
End;

Function Log10P(X : Double) : Double;
Begin
  { NaN : la comparaison est fausse, la valeur devient le plancher }
  If Not (X > 1.0E-30) Then X := 1.0E-30;
  If X > 1.0E300 Then X := 1.0E300;
  Log10P := Ln(X) * 0.43429448190325182765;
End;

{ 10^X, borne }
Function Pow10(X : Double) : Double;
Begin
  If Not (X < 300.0) Then X := 300.0;
  If Not (X > -300.0) Then X := -300.0;
  Pow10 := Exp(X * 2.30258509299404568402);
End;

{ arrondi protege }
Function RoundS(V : Double) : LongInt;
Begin
  If Not (V < 2.0E9) Then RoundS := 2000000000
  Else If Not (V > -2.0E9) Then RoundS := -2000000000
  Else RoundS := Round(V);
End;

Function TruncS(V : Double) : LongInt;
Begin
  If Not (V < 2.0E9) Then TruncS := 2000000000
  Else If Not (V > -2.0E9) Then TruncS := -2000000000
  Else TruncS := Trunc(V);
End;

{ reel avec D decimales et la virgule decimale : -12,04 }
Function FmtR(V : Double; D : LongInt) : String;
Var M, N : LongInt; Neg : Boolean; S, F : String; K : LongInt;
Begin
  If Not ((V < 1.0E12) And (V > -1.0E12)) Then
  Begin
    FmtR := '---';
    Exit;
  End;
  Neg := V < 0;
  If Neg Then V := -V;
  While (D > 0) And (V * 10.0 > 2.0E8) Do Dec(D);
  If V > 2.0E9 Then
  Begin
    K := 0;
    While V >= 10.0 Do
    Begin
      V := V / 10.0;
      Inc(K);
    End;
    S := FmtR(V, 2) + 'E' + IStr(K);
    If Neg Then S := '-' + S;
    FmtR := S;
    Exit;
  End;
  M := 1;
  For K := 1 To D Do M := M * 10;
  N := Round(V * M);
  S := IStrK(N Div M);
  If D > 0 Then
  Begin
    F := IStr(N Mod M);
    While Length(F) < D Do F := '0' + F;
    S := S + ',' + F;
  End;
  If Neg And (N <> 0) Then S := '-' + S;
  FmtR := S;
End;

{ reel en 3 ou 4 chiffres significatifs : 0,0123  0,123  1,23  12,3  123  1 234 }
Function FmtSig(V : Double) : String;
Var A : Double;
Begin
  A := V;
  If A < 0 Then A := -A;
  If Not (A < 1.0E12) Then FmtSig := '---'
  Else If A < 0.0005 Then FmtSig := '0'
  Else If A < 0.01 Then FmtSig := FmtR(V, 4)
  Else If A < 0.1 Then FmtSig := FmtR(V, 4)
  Else If A < 1.0 Then FmtSig := FmtR(V, 3)
  Else If A < 10.0 Then FmtSig := FmtR(V, 2)
  Else If A < 100.0 Then FmtSig := FmtR(V, 1)
  Else FmtSig := FmtR(V, 0);
End;

{ duree en secondes -> "3 min 25 s", "1 h 02 min" }
Function FmtDur(Sec : LongInt) : String;
Begin
  If Sec < 0 Then Sec := 0;
  If Sec < 60 Then FmtDur := IStr(Sec) + ' s'
  Else If Sec < 3600 Then FmtDur := IStr(Sec Div 60) + ' min ' + IStr2(Sec Mod 60) + ' s'
  Else If Sec < 86400 * 4 Then FmtDur := IStr(Sec Div 3600) + ' h ' + IStr2((Sec Div 60) Mod 60) + ' min'
  Else FmtDur := IStr(Sec Div 86400) + ' j ' + IStr2((Sec Div 3600) Mod 24) + ' h';
End;

{ lecture d'un nombre : virgule ou point decimal, espaces, exposant }
Function ParseNum(S : String; Var V : Double) : Boolean;
Var K, E, Es : LongInt; Neg, Dig, Ok : Boolean; F : Double;
Begin
  ParseNum := False;
  V := 0;
  K := 1;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  Neg := False;
  If (K <= Length(S)) And ((S[K] = '-') Or (S[K] = '+')) Then
  Begin
    Neg := S[K] = '-';
    Inc(K);
  End;
  Dig := False;
  While (K <= Length(S)) And (((S[K] >= '0') And (S[K] <= '9')) Or (S[K] = ' ')) Do
  Begin
    If S[K] <> ' ' Then
    Begin
      If V < 1.0E15 Then V := V * 10.0 + (Ord(S[K]) - 48);
      Dig := True;
    End;
    Inc(K);
  End;
  If (K <= Length(S)) And ((S[K] = ',') Or (S[K] = '.')) Then
  Begin
    Inc(K);
    F := 0.1;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      V := V + (Ord(S[K]) - 48) * F;
      F := F / 10.0;
      Dig := True;
      Inc(K);
    End;
  End;
  If Not Dig Then Exit;
  If (K <= Length(S)) And ((S[K] = 'e') Or (S[K] = 'E')) Then
  Begin
    Inc(K);
    Es := 1;
    If (K <= Length(S)) And ((S[K] = '-') Or (S[K] = '+')) Then
    Begin
      If S[K] = '-' Then Es := -1;
      Inc(K);
    End;
    E := 0;
    Ok := False;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
    Begin
      If E < 1000 Then E := E * 10 + Ord(S[K]) - 48;
      Ok := True;
      Inc(K);
    End;
    If Not Ok Then Exit;
    If E > 300 Then E := 300;
    While E > 0 Do
    Begin
      If Es > 0 Then V := V * 10.0 Else V := V / 10.0;
      Dec(E);
    End;
  End;
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  If K <= Length(S) Then Exit;
  If Neg Then V := -V;
  ParseNum := True;
End;

{ date et heure du PC : AAAA-MM-JJ et HH:MM:SS }
Var
  NowY, NowMo, NowD, NowH, NowMi, NowS : LongInt;

Procedure GetNow;
Var B : Array[0..11] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  NowH := B[0]; NowMi := B[1]; NowS := B[2]; NowD := B[4]; NowMo := B[5]; NowY := B[6] Or (B[7] Shl 8);
End;

Function DateStr(Y, Mo, D : LongInt) : String;
Begin
  DateStr := IStr(Y) + '-' + IStr2(Mo) + '-' + IStr2(D);
End;

Function TimeStr(H, Mi, S : LongInt) : String;
Begin
  TimeStr := IStr2(H) + ':' + IStr2(Mi) + ':' + IStr2(S);
End;

Function NowHms : String;
Begin
  GetNow;
  NowHms := TimeStr(NowH, NowMi, NowS);
End;

{ jours depuis le 1er janvier 2000 (pour l'ecart entre deux horloges) }
Function DayNum(Y, Mo, D : LongInt) : LongInt;
Const Cum : Array[1..12] Of LongInt = (0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334);
Var N : LongInt;
Begin
  If (Mo < 1) Or (Mo > 12) Then Mo := 1;
  Y := Y - 2000;
  If Y < 0 Then Y := 0;
  N := Y * 365 + (Y + 3) Div 4 + Cum[Mo] + D - 1;
  If ((Y Mod 4) = 0) And (Mo > 2) Then Inc(N);
  DayNum := N;
End;

{ ==================================================================== }
{ Journal sur COM1 (mode /TEST) et ports d'entree-sortie                }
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

Procedure CliOff;
Begin
  asm
    cli
  end;
End;

Procedure CliOn;
Begin
  asm
    sti
  end;
End;

Procedure ComChar(C : LongInt);
Var N : LongInt;
Begin
  N := 0;
  While ((PortIn($3FD) And $20) = 0) And (N < 100000) Do Inc(N);
  PortOut($3F8, C);
End;

{ journal en ASCII : les lettres accentuees (page de code 850) perdent leur accent }
Function AscC(C : LongInt) : LongInt;
Begin
  Case C Of
    130, 136, 137, 138 : AscC := Ord('e');
    131, 132, 133, 134, 160 : AscC := Ord('a');
    135 : AscC := Ord('c');
    139, 140, 141, 161 : AscC := Ord('i');
    147, 148, 149, 162 : AscC := Ord('o');
    129, 150, 151, 163, 230 : AscC := Ord('u');
    144 : AscC := Ord('E');
    248 : AscC := Ord('o');
  Else
    If C < 128 Then AscC := C Else AscC := Ord('?');
  End;
End;

Procedure ComLog(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ComChar(AscC(Ord(S[K])));
  ComChar(13); ComChar(10);
End;

{ ==================================================================== }
{ Appareils GQ GMC : modeles, conversion, decodage des reponses         }
{ (rien ici n'accede au materiel : verifie par /TEST)                   }
{ ==================================================================== }

Const
  ModName : Array[0..NMODEL - 1] Of String[24] = (
    'Automatique (GETVER)', 'GMC-300 / 300E', 'GMC-300E+', 'GMC-320 / 320+', 'GMC-300S / 320S',
    'GMC-500 / 500+ / 510', 'GMC-600 / 600+ / PRO', 'GMC-800', 'Autre GMC (RFC1801)');
  { octets des reponses CPM/CPS }
  ModBytes : Array[0..NMODEL - 1] Of LongInt = (4, 2, 2, 2, 2, 4, 4, 4, 4);
  { vitesse habituelle }
  ModBaud : Array[0..NMODEL - 1] Of LongInt = (115200, 57600, 57600, 115200, 115200, 115200, 115200, 115200, 115200);
  { facteur CPM par uSv/h }
  ModFactor : Array[0..NMODEL - 1] Of Double = (154.0, 154.0, 154.0, 154.0, 161.54, 154.0, 348.0, 153.8, 154.0);
  { GETVOLT : 0 absent, 1 octet, 5 octets ASCII }
  ModVolt : Array[0..NMODEL - 1] Of LongInt = (5, 1, 1, 1, 1, 5, 5, 0, 5);
  { taille de GETCFG }
  ModCfg : Array[0..NMODEL - 1] Of LongInt = (512, 256, 256, 256, 256, 512, 512, 512, 512);
  { SPIR : l'appareil rend L + 1 octets }
  ModFix : Array[0..NMODEL - 1] Of LongInt = (0, 0, 1, 1, 0, 0, 0, 0, 0);
  { GETTEMP / GETGYRO connus }
  ModTemp : Array[0..NMODEL - 1] Of LongInt = (0, 0, 0, 1, 1, 1, 1, 0, 1);
  { reels de GETCFG gros-boutistes }
  ModCfgBE : Array[0..NMODEL - 1] Of LongInt = (1, 0, 0, 0, 0, 1, 1, 1, 1);
  { memoire de l'historique }
  ModMem : Array[0..NMODEL - 1] Of LongInt = (1048576, 65536, 65536, 65536, 1048576, 1048576, 1048576, 1048576,
    1048576);
  { tube }
  ModTube : Array[0..NMODEL - 1] Of String[22] = ('?', 'M4011', 'M4011', 'M4011', 'M4011', 'M4011 + SI-3BG',
    'LND 7317 (mica)', 'M4011', '?');

  { zones de danger : limites basses en uSv/h }
  ZLim : Array[1..NZONE - 1] Of Double = (0.3, 1.0, 10.0, 100.0, 1000.0, 100000.0);
  ZNameM : Array[0..NZONE - 1] Of String[20] = (
    'Normal', 'L'#130'g'#138'rement '#130'lev'#130, #144'lev'#130, 'Tr'#138's '#130'lev'#130, 'Dangereux',
    'Tr'#138's dangereux', 'Danger de mort');
  ZAdv1 : Array[0..NZONE - 1] Of String[24] = (
    'Fond naturel normal.', 'Fond '#130'lev'#130' ou source', 'Limiter le temps de', 'Quitter les lieux.',
    'S'''#130'loigner, s''abriter.', #144'VACUER la zone.', 'DANGER : fuir la zone');
  ZAdv2 : Array[0..NZONE - 1] Of String[24] = (
    'Aucune pr'#130'caution.', 'proche : surveiller.', 's'#130'jour, s'''#130'loigner.', 'Pas de s'#130'jour.',
    'Pr'#130'venir les secours.', 'Suivre les autorit'#130's.', 'imm'#130'diatement.');
  ZRange : Array[0..NZONE - 1] Of String[24] = (
    'moins de 0,3 '#230'Sv/h', '0,3 '#133' 1 '#230'Sv/h', '1 '#133' 10 '#230'Sv/h', '10 '#133' 100 '#230'Sv/h',
    '100 '#133' 1 000 '#230'Sv/h', '1 '#133' 100 mSv/h', '100 mSv/h et plus');

  { reperes de l'echelle de gauche (du haut vers le bas) }
  RefV : Array[0..NREF - 1] Of Double = (1.0E7, 1.0E6, 1.0E5, 1.0E4, 1000.0, 100.0, 10.0, 3.0, 1.0, 0.3, 0.1);
  RefVal : Array[0..NREF - 1] Of String[12] = (
    '10 Sv/h', '1 Sv/h', '100 mSv/h', '10 mSv/h', '1 mSv/h', '100 '#230'Sv/h', '10 '#230'Sv/h', '3 '#230'Sv/h',
    '1 '#230'Sv/h', '0,3 '#230'Sv/h', '0,1 '#230'Sv/h');
  RefTxt : Array[0..NREF - 1] Of String[20] = (
    'DL50 (4 Sv) : 25 min', 'Mal des rayons : 1 h', '1 Sv en 10 heures', 'Travailleur/an : 2 h',
    'AIEA : '#130'vacuer OIL1', 'AIEA : reloger OIL2', 'Public/an en 100 h', 'Avion en croisi'#138're',
    'AIEA OIL3 : aliments', 'Fond naturel '#130'lev'#130, 'Fond naturel courant');
  RefIco : Array[0..NREF - 1] Of LongInt = (0, 0, 0, 1, 2, 2, 3, 4, 5, 6, 7);

  UnitName : Array[0..3] Of String[8] = (#230'Sv/h', #230'Gy/h', 'mR/h', 'CPM');

Function ZoneOf(U : Double) : LongInt;
Var Z : LongInt;
Begin
  Z := 0;
  While (Z < NZONE - 1) And Not (U < ZLim[Z + 1]) Do Inc(Z);
  ZoneOf := Z;
End;

{ position de la version dans la reponse de GETVER : apres le dernier "Re" }
Function VerPos(S : String) : LongInt;
Var K : LongInt;
Begin
  VerPos := 0;
  For K := Length(S) - 1 DownTo 1 Do
    If (S[K] = 'R') And (S[K + 1] = 'e') Then
    Begin
      VerPos := K;
      Exit;
    End;
End;

{ micrologiciel : "GMC-500+Re 2.42" -> 2,42 (0 si inconnu) }
Function FwOf(S : String) : Double;
Var K : LongInt; V : Double; T : String;
Begin
  FwOf := 0;
  K := VerPos(S);
  If K = 0 Then Exit;
  T := TrimS(Copy(S, K + 2, 10));
  K := 1;
  While (K <= Length(T)) And (((T[K] >= '0') And (T[K] <= '9')) Or (T[K] = '.')) Do Inc(K);
  T := Copy(T, 1, K - 1);
  If ParseNum(T, V) Then FwOf := V;
End;

{ nom du modele : partie avant "Re", sans les octets nuls }
Function ModelOfVer(S : String) : String;
Var K : LongInt; T : String;
Begin
  K := VerPos(S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  T := '';
  For K := 1 To Length(S) Do
    If (S[K] >= ' ') And (S[K] < #127) Then T := T + S[K];
  ModelOfVer := TrimS(T);
End;

{ reponse de GETVER -> index du modele (0 : pas un GMC) et octets des CPM/CPS }
Function ModelFromVer(S : String; Var Bytes : LongInt) : LongInt;
Var M : LongInt; Fw : Double; U : String;
Begin
  U := UpStr(S);
  Fw := FwOf(S);
  M := 0;
  If (Pos('GMC-300S', U) = 1) Or (Pos('GMC-320S', U) = 1) Then M := 4
  Else If Pos('GMC-300', U) = 1 Then
  Begin
    If Fw >= 4.0 Then M := 2 Else M := 1;
  End
  Else If (Pos('GMC-320', U) = 1) Or (Pos('GMC-SE', U) = 1) Or (Pos('GMC-280', U) = 1) Then M := 3
  Else If (Pos('GMC-500', U) = 1) Or (Pos('GMC-510', U) = 1) Then M := 5
  Else If Pos('GMC-600', U) = 1 Then M := 6
  Else If Pos('GMC-800', U) = 1 Then M := 7
  Else If Pos('GMC', U) = 1 Then M := 8;
  If M > 0 Then Bytes := ModBytes[M] Else Bytes := 2;
  { GMC-500 sans "+" (1.x) et GMC-600 avant 2.40 : 2 octets (GeigerLog) }
  If (M = 5) And (Pos('GMC-500RE', U) = 1) Then Bytes := 2;
  If (M = 6) And (Fw > 0) And (Fw < 2.4) Then Bytes := 2;
  ModelFromVer := M;
End;

{ valeur gros-boutiste sur N octets ; Cps : 2 octets -> 14 bits }
Function DecCount(P : PBytes; N : LongInt; Cps : Boolean) : LongInt;
Var V, K : LongInt;
Begin
  V := 0;
  For K := 0 To N - 1 Do V := (V Shl 8) Or P^[K];
  If (N = 2) And Cps Then V := V And $3FFF;
  If V < 0 Then V := V And $7FFFFFFF;
  DecCount := V;
End;

{ GETVOLT : 1 octet (dixiemes de volt) ou "4.1v"#0 ; -1 si illisible }
Function DecVolt(P : PBytes; N : LongInt) : Double;
Var S : String; K : LongInt; V : Double;
Begin
  DecVolt := -1;
  If N <= 0 Then Exit;
  If N = 1 Then
  Begin
    DecVolt := P^[0] / 10.0;
    Exit;
  End;
  S := '';
  For K := 0 To N - 1 Do
    If ((P^[K] >= Ord('0')) And (P^[K] <= Ord('9'))) Or (P^[K] = Ord('.')) Then S := S + Chr(P^[K])
    Else If S <> '' Then Break;
  If ParseNum(S, V) And (V >= 0) And (V < 100) Then DecVolt := V;
End;

{ GETDATETIME : 7 octets -> texte (vide si invalide) }
Function DecDateTime(P : PBytes; N : LongInt) : String;
Begin
  DecDateTime := '';
  If N < 6 Then Exit;
  If (P^[1] < 1) Or (P^[1] > 12) Or (P^[2] < 1) Or (P^[2] > 31) Or (P^[3] > 23) Or (P^[4] > 59) Or (P^[5] > 59) Then
    Exit;
  DecDateTime := DateStr(2000 + P^[0], P^[1], P^[2]) + ' ' + TimeStr(P^[3], P^[4], P^[5]);
End;

{ GETTEMP : entier, decimale, signe, AAh }
Function DecTemp(P : PBytes; N : LongInt; Var T : Double) : Boolean;
Begin
  DecTemp := False;
  If (N < 3) Or ((N >= 4) And (P^[3] <> $AA)) Then Exit;
  If P^[1] < 10 Then T := P^[0] + P^[1] / 10.0 Else T := P^[0] + P^[1] / 100.0;
  If P^[2] <> 0 Then T := -T;
  DecTemp := (T > -60.0) And (T < 120.0);
End;

{ GETGYRO : X, Y, Z signes, AAh }
Function S16B(Hb, Lb : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := ((Hb And 255) Shl 8) Or (Lb And 255);
  If V >= $8000 Then V := V - $10000;
  S16B := V;
End;

Function DecGyro(P : PBytes; N : LongInt) : String;
Begin
  DecGyro := '';
  If N < 6 Then Exit;
  DecGyro := 'X ' + IStr(S16B(P^[0], P^[1])) + '  Y ' + IStr(S16B(P^[2], P^[3])) + '  Z ' + IStr(S16B(P^[4], P^[5]));
End;

{ GETSERIAL : 7 octets en hexadecimal }
Function DecSerial(P : PBytes; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do S := S + HexN(P^[K], 2);
  DecSerial := S;
End;

{ reel simple IEEE 754 sur 4 octets (BE : gros-boutiste) ; -1 si invalide }
Function DecFloat(P : PBytes; Ofs0 : LongInt; BE : Boolean) : Double;
Var B0, B1, B2, B3, E, M : LongInt; V : Double;
Begin
  If BE Then
  Begin
    B0 := P^[Ofs0]; B1 := P^[Ofs0 + 1]; B2 := P^[Ofs0 + 2]; B3 := P^[Ofs0 + 3];
  End
  Else
  Begin
    B0 := P^[Ofs0 + 3]; B1 := P^[Ofs0 + 2]; B2 := P^[Ofs0 + 1]; B3 := P^[Ofs0];
  End;
  E := ((B0 And $7F) Shl 1) Or (B1 Shr 7);
  M := ((B1 And $7F) Shl 16) Or (B2 Shl 8) Or B3;
  If E = 255 Then
  Begin
    DecFloat := -1;
    Exit;
  End;
  If E = 0 Then
  Begin
    DecFloat := 0;
    Exit;
  End;
  V := (1.0 + M / 8388608.0) * Exp((E - 127) * 0.69314718055994530942);
  If (B0 And $80) <> 0 Then V := -V;
  DecFloat := V;
End;

{ points d'etalonnage de GETCFG : CPM (2 octets BE a 8, 14, 20) et uSv/h
  (reel a 10, 16, 22) ; rend le facteur CPM/(uSv/h) du point K ou 0 }
Function CfgFactor(P : PBytes; N, K : LongInt; BE : Boolean; Var Cpm, Usv : Double) : Double;
Var O : LongInt;
Begin
  CfgFactor := 0;
  Cpm := 0; Usv := 0;
  O := 8 + K * 6;
  If N < O + 6 Then Exit;
  Cpm := (P^[O] Shl 8) Or P^[O + 1];
  Usv := DecFloat(P, O + 2, BE);
  If (Cpm > 0) And (Usv > 0.0001) And (Usv < 100000.0) Then CfgFactor := Cpm / Usv;
End;

{ ==================================================================== }
{ Pilotes USB-serie : valeurs des registres (verifiees par /TEST)       }
{ ==================================================================== }

{ CH340/CH341 : registre 1312h (pilote ch341 de Linux) }
Function Ch341Reg(Baud : LongInt) : LongInt;
Var F, D : LongInt;
Begin
  If Baud < 50 Then Baud := 50;
  F := 1532620800 Div Baud;
  D := 3;
  While (F > $FFF0) And (D > 0) Do
  Begin
    F := F Shr 3;
    Dec(D);
  End;
  F := $10000 - F;
  Ch341Reg := (F And $FF00) Or D Or $80;
End;

{ FTDI FT232BM/R : diviseur de 48 MHz / 2 en huitiemes ; bits 16.. -> wIndex }
Function FtdiDiv(Baud : LongInt) : LongInt;
Const FrT : Array[0..7] Of LongInt = (0, 3, 2, 4, 1, 5, 6, 7);
Var D3, D : LongInt;
Begin
  If Baud < 300 Then Baud := 300;
  D3 := (48000000 + Baud) Div (2 * Baud);
  D := (D3 Shr 3) Or (FrT[D3 And 7] Shl 14);
  If D = 1 Then D := 0
  Else If D = $4001 Then D := 1;
  FtdiDiv := D;
End;

{ ==================================================================== }
{ Unites et format des debits                                           }
{ ==================================================================== }

Var
  Factor : Double;                 { CPM par uSv/h en usage }
  UnitSel : LongInt;               { 0 uSv/h, 1 uGy/h, 2 mR/h, 3 CPM }

Function UsvOf(Cpm : Double) : Double;
Begin
  If Factor > 0.001 Then UsvOf := Cpm / Factor Else UsvOf := 0;
End;

{ valeur dans l'unite choisie (CPM -> unite) }
Function UnitOf(Cpm : Double) : Double;
Begin
  Case UnitSel Of
    2 : UnitOf := UsvOf(Cpm) / 10.0;
    3 : UnitOf := Cpm;
  Else
    UnitOf := UsvOf(Cpm);
  End;
End;

{ debit en uSv/h avec prefixe automatique : "0,123 uSv/h", "12,3 mSv/h" }
Procedure SplitRate(U : Double; Var V : Double; Var Un : String);
Begin
  Case UnitSel Of
    2 :
      Begin
        V := U / 10.0;
        If V >= 1000.0 Then
        Begin
          V := V / 1000.0; Un := 'R/h';
        End
        Else Un := 'mR/h';
      End;
    3 :
      Begin
        V := U * Factor; Un := 'CPM';
      End;
  Else
    Begin
      V := U;
      If U >= 1.0E6 Then
      Begin
        V := U / 1.0E6;
        If UnitSel = 1 Then Un := 'Gy/h' Else Un := 'Sv/h';
      End
      Else If U >= 1000.0 Then
      Begin
        V := U / 1000.0;
        If UnitSel = 1 Then Un := 'mGy/h' Else Un := 'mSv/h';
      End
      Else Un := UnitName[UnitSel];
    End;
  End;
End;

Function FmtRate(U : Double) : String;
Var V : Double; Un : String;
Begin
  SplitRate(U, V, Un);
  If UnitSel = 3 Then FmtRate := IStrK(RoundS(V)) + ' ' + Un Else FmtRate := FmtSig(V) + ' ' + Un;
End;

{ dose en uSv avec prefixe : "12,3 uSv", "1,20 mSv", "2,00 Sv" }
Function FmtDose(D : Double) : String;
Begin
  If D >= 1.0E6 Then FmtDose := FmtSig(D / 1.0E6) + ' Sv'
  Else If D >= 1000.0 Then FmtDose := FmtSig(D / 1000.0) + ' mSv'
  Else FmtDose := FmtSig(D) + ' '#230'Sv';
End;

{ reel pour le CSV : sans separateur de milliers, virgule decimale }
Function FmtCsv(V : Double; D : LongInt) : String;
Var M, N, K : LongInt; S, F : String; Neg : Boolean;
Begin
  If Not ((V < 1.0E9) And (V > -1.0E9)) Then
  Begin
    FmtCsv := '';
    Exit;
  End;
  Neg := V < 0;
  If Neg Then V := -V;
  While (D > 0) And (V * 10.0 > 1.0E8) Do Dec(D);
  M := 1;
  For K := 1 To D Do M := M * 10;
  N := Round(V * M);
  S := IStr(N Div M);
  If D > 0 Then
  Begin
    F := IStr(N Mod M);
    While Length(F) < D Do F := '0' + F;
    S := S + ',' + F;
  End;
  If Neg And (N <> 0) Then S := '-' + S;
  FmtCsv := S;
End;

Function CsvLine(Dt, Tm : String; Cps, Cpm : LongInt; Usv, Dose : Double) : String;
Begin
  CsvLine := Dt + ';' + Tm + ';' + IStr(Cps) + ';' + IStr(Cpm) + ';' + FmtCsv(Usv, 4) + ';' + FmtCsv(Dose, 4);
End;

{ ==================================================================== }
{ Statistiques : sommes glissantes, estimation rapide, dose, historique }
{ ==================================================================== }

Var
  CpsR : Array[0..HSEC - 1] Of LongInt;      { CPS brut, une case par seconde }
  SecCpm : Array[0..HSEC - 1] Of Single;     { CPM affiche, par seconde }
  MinCpm : Array[0..HMIN - 1] Of Single;     { CPM moyen, par minute }
  MinMx : Array[0..HMIN - 1] Of Single;      { CPM maximal, par minute }
  SecHead, SecN, MinHead, MinN, MinCnt : LongInt;
  MinAcc, MinMxAcc : Double;
  Sum60, Sum600, Sum3600 : Double;
  Elapsed, FastW, LastCps : LongInt;
  CurCpm, MaxCpm, DoseUsv, DoseBase : Double;
  StatT0 : String[20];

Procedure StatReset;
Var K : LongInt;
Begin
  For K := 0 To HSEC - 1 Do
  Begin
    CpsR[K] := 0; SecCpm[K] := 0;
  End;
  For K := 0 To HMIN - 1 Do
  Begin
    MinCpm[K] := 0; MinMx[K] := 0;
  End;
  SecHead := 0; SecN := 0; MinHead := 0; MinN := 0; MinCnt := 0; MinAcc := 0; MinMxAcc := 0;
  Sum60 := 0; Sum600 := 0; Sum3600 := 0;
  Elapsed := 0; FastW := 60; LastCps := 0;
  CurCpm := 0; MaxCpm := 0; DoseUsv := 0; DoseBase := 0;
  GetNow;
  StatT0 := DateStr(NowY, NowMo, NowD) + ' ' + TimeStr(NowH, NowMi, NowS);
End;

{ CPS de la seconde I avant la derniere (0 : la derniere) }
Function CpsAgo(I : LongInt) : LongInt;
Begin
  CpsAgo := CpsR[(SecHead - 1 - I + 2 * HSEC) Mod HSEC];
End;

{ moyenne glissante sur W secondes, en CPM }
Function AvgCpm(W : LongInt) : Double;
Var N : LongInt; S : Double;
Begin
  N := MinI(W, Elapsed);
  If N <= 0 Then
  Begin
    AvgCpm := 0;
    Exit;
  End;
  If W = 60 Then S := Sum60
  Else If W = 600 Then S := Sum600
  Else S := Sum3600;
  AvgCpm := S * 60.0 / N;
End;

{ une seconde de mesure : Cps de la seconde, DevCpm le CPM de l'appareil (HasCpm) }
Procedure StatAdd(Cps, DevCpm : LongInt; HasCpm : Boolean);
Var I, N5, W, K : LongInt; S5, Ex, SW, Est, U : Double;
Begin
  If Cps < 0 Then Cps := 0;
  I := SecHead;
  If Elapsed >= 60 Then Sum60 := Sum60 - CpsR[(I - 60 + HSEC) Mod HSEC];
  If Elapsed >= 600 Then Sum600 := Sum600 - CpsR[(I - 600 + HSEC) Mod HSEC];
  If Elapsed >= HSEC Then Sum3600 := Sum3600 - CpsR[I];
  CpsR[I] := Cps;
  Sum60 := Sum60 + Cps; Sum600 := Sum600 + Cps; Sum3600 := Sum3600 + Cps;
  Inc(Elapsed);
  SecHead := (I + 1) Mod HSEC;
  LastCps := Cps;
  { estimation rapide : ecart des 5 dernieres secondes a la minute }
  N5 := MinI(5, Elapsed);
  S5 := 0;
  For K := 0 To N5 - 1 Do S5 := S5 + CpsAgo(K);
  Ex := AvgCpm(60) * N5 / 60.0;
  If (Elapsed > 8) And (Abs(S5 - Ex) > 3.0 * Sqrt(Ex + 1.0)) And (Abs(S5 - Ex) > 0.3 * Ex + 2.0) Then FastW := N5
  Else If FastW < 60 Then Inc(FastW);
  W := MinI(FastW, Elapsed);
  If W < 1 Then W := 1;
  SW := 0;
  For K := 0 To W - 1 Do SW := SW + CpsAgo(K);
  Est := SW * 60.0 / W;
  If HasCpm Then CurCpm := DevCpm Else CurCpm := Est;
  If Not (CurCpm < 1.0E9) Then CurCpm := 1.0E9;
  SecCpm[I] := CurCpm;
  If SecN < HSEC Then Inc(SecN);
  MinAcc := MinAcc + CurCpm;
  If CurCpm > MinMxAcc Then MinMxAcc := CurCpm;
  Inc(MinCnt);
  If MinCnt >= 60 Then
  Begin
    MinCpm[MinHead] := MinAcc / MinCnt;
    MinMx[MinHead] := MinMxAcc;
    MinHead := (MinHead + 1) Mod HMIN;
    If MinN < HMIN Then Inc(MinN);
    MinAcc := 0; MinMxAcc := 0; MinCnt := 0;
  End;
  U := UsvOf(CurCpm);
  DoseUsv := DoseUsv + U / 3600.0;
  { maximum : l'estimation des premieres secondes est trop bruitee }
  If (HasCpm Or (Elapsed >= 20)) And (CurCpm > MaxCpm) Then MaxCpm := CurCpm;
End;

{ ==================================================================== }
{ Demonstration : appareil simule (loi de Poisson)                      }
{ ==================================================================== }

Var
  RndS : LongInt;
  DemoSc, DemoT : LongInt;          { scenario (0 fond, 1 source, 2 incident) et seconde }

Function Rand01 : Double;
Begin
  RndS := RndS Xor (RndS Shl 13);
  RndS := RndS Xor ((RndS Shr 17) And $7FFF);
  RndS := RndS Xor (RndS Shl 5);
  Rand01 := ((RndS Shr 1) And $3FFFFFFF) / 1073741824.0 + 1.0E-10;
End;

Function Gauss : Double;
Var U1, U2 : Double;
Begin
  U1 := Rand01; U2 := Rand01;
  Gauss := Sqrt(-2.0 * Ln(U1)) * Cos(6.28318530717958647692 * U2);
End;

Function Poisson(L : Double) : LongInt;
Var K : LongInt; P, E : Double;
Begin
  If Not (L > 0) Then
  Begin
    Poisson := 0;
    Exit;
  End;
  If L < 30.0 Then
  Begin
    E := Exp(-L); K := 0; P := 1.0;
    Repeat
      Inc(K);
      P := P * Rand01;
    Until (P < E) Or (K > 200);
    Poisson := K - 1;
  End
  Else Poisson := MaxI(0, RoundS(L + Sqrt(L) * Gauss));
End;

{ debit simule (uSv/h) a la seconde T du scenario }
Function DemoRate(Sc, T : LongInt) : Double;
Var Bg, D, X : Double;
Begin
  Bg := 0.14;
  Case Sc Of
    1 :
      Begin
        { source ponctuelle de 10 uSv/h a 1 m : la personne s'approche
          de 10 m a 0,5 m puis s'eloigne (inverse du carre), periode 270 s }
        T := T Mod 270;
        If T < 30 Then DemoRate := Bg
        Else
        Begin
          X := (T - 30) / 120.0;
          D := 0.5 + 9.5 * Abs(1.0 - X);
          DemoRate := Bg + 10.0 / (D * D);
        End;
      End;
    2 :
      Begin
        { incident grave : passage d'un panache, de 0,15 uSv/h a 200 mSv/h }
        T := T Mod 420;
        If T < 20 Then DemoRate := Bg
        Else If T < 200 Then DemoRate := Pow10(Log10P(Bg) + (T - 20) * (Log10P(200000.0) - Log10P(Bg)) / 180.0)
        Else If T < 240 Then DemoRate := 200000.0
        Else If T < 380 Then DemoRate := Pow10(Log10P(200000.0) - (T - 240) * 2.3 / 140.0)
        Else DemoRate := 1000.0;
      End;
  Else
    DemoRate := Bg;
  End;
End;

{ ==================================================================== }
{ Historique de l'appareil (SPIR) : analyse                             }
{ ==================================================================== }

Var
  HistBuf : PBytes;                { donnees lues (1 Mo au plus) }
  HistLen : LongInt;
  HistModelV : String[40];         { GETVER de l'appareil lu }
  HrN, HrMax, HrMin, HrStamps, HrNotes : LongInt;
  HrFirst, HrLast : String[20];
  HrLines : Array[0..299] Of String[60];
  HrLineN : LongInt;
  HrOut : LongInt;                 { fichier CSV en cours d'ecriture (0 aucun) }

Procedure WLineH(H : LongInt; S : String); Forward;

{ secondes depuis 2000 -> texte }
Function StampStr(T : LongInt) : String;
Var D, Y, Mo, Dm, K : LongInt;
Const Ml : Array[1..12] Of LongInt = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
Begin
  If T < 0 Then T := 0;
  D := T Div 86400;
  Y := 2000;
  While True Do
  Begin
    If (Y Mod 4) = 0 Then K := 366 Else K := 365;
    If D < K Then Break;
    D := D - K;
    Inc(Y);
  End;
  Mo := 1;
  While Mo < 12 Do
  Begin
    Dm := Ml[Mo];
    If (Mo = 2) And ((Y Mod 4) = 0) Then Dm := 29;
    If D < Dm Then Break;
    D := D - Dm;
    Inc(Mo);
  End;
  T := T Mod 86400;
  StampStr := DateStr(Y, Mo, D + 1) + ' ' + TimeStr(T Div 3600, (T Div 60) Mod 60, T Mod 60);
End;

Procedure HrValue(Stamp, Iv, Idx, V, Mode : LongInt);
Var S, U : String;
Begin
  Inc(HrN);
  If V > HrMax Then HrMax := V;
  If (HrMin < 0) Or (V < HrMin) Then HrMin := V;
  S := StampStr(Stamp + Idx * Iv);
  If HrN = 1 Then HrFirst := S;
  HrLast := S;
  If (Mode = 1) Or (Mode = 4) Then U := 'CPS' Else U := 'CPM';
  If HrLineN < 300 Then
  Begin
    HrLines[HrLineN] := S + '   ' + PadL(IStr(V), 7) + ' ' + U;
    Inc(HrLineN);
  End;
  If HrOut <> 0 Then WLineH(HrOut, S + ';' + U + ';' + IStr(V));
End;

{ parcourt l'historique ; Quirk : codes 02h/03h/04h permutes (500+ 1.18, 1.21) }
Procedure HistParse(P : PBytes; N : LongInt; Quirk : Boolean);
Var I, Stamp, Iv, Idx, Mode, C, V, CAsc, CTri, CQuad : LongInt;
Begin
  HrN := 0; HrMax := 0; HrMin := -1; HrStamps := 0; HrNotes := 0; HrLineN := 0;
  HrFirst := ''; HrLast := '';
  If Quirk Then
  Begin
    CAsc := 4; CTri := 2; CQuad := 3;
  End
  Else
  Begin
    CAsc := 2; CTri := 3; CQuad := 4;
  End;
  { memoire vide en fin : retirer les FFh }
  While (N > 0) And (P^[N - 1] = $FF) Do Dec(N);
  I := 0; Stamp := 0; Iv := 60; Idx := 0; Mode := 2;
  { avant la premiere date : on attend un repere }
  While (I + 11 < N) And Not ((P^[I] = $55) And (P^[I + 1] = $AA) And (P^[I + 2] = 0)) Do Inc(I);
  While I < N Do
  Begin
    C := P^[I];
    If (C = $55) And (I + 2 < N) And (P^[I + 1] = $AA) Then
    Begin
      Case P^[I + 2] Of
        0 :
          Begin
            If I + 11 >= N Then Break;
            Stamp := DayNum(2000 + P^[I + 3], P^[I + 4], P^[I + 5]) * 86400 + P^[I + 6] * 3600 + P^[I + 7] * 60 +
                     P^[I + 8];
            Mode := P^[I + 11];
            Case Mode Of
              1, 4 : Iv := 1;
              2, 5 : Iv := 60;
              3 : Iv := 3600;
            Else
              Iv := 0;
            End;
            Idx := 0;
            Inc(HrStamps);
            I := I + 12;
          End;
        1 :
          Begin
            If I + 4 >= N Then Break;
            V := (P^[I + 3] Shl 8) Or P^[I + 4];
            If (Mode = 1) Or (Mode = 4) Then V := V And $3FFF;
            HrValue(Stamp, Iv, Idx, V, Mode);
            Inc(Idx);
            I := I + 5;
          End;
        5 : I := I + 4;
      Else
        If P^[I + 2] = CAsc Then
        Begin
          If I + 3 >= N Then Break;
          Inc(HrNotes);
          I := I + 4 + P^[I + 3];
        End
        Else If P^[I + 2] = CTri Then
        Begin
          If I + 5 >= N Then Break;
          V := (P^[I + 3] Shl 16) Or (P^[I + 4] Shl 8) Or P^[I + 5];
          HrValue(Stamp, Iv, Idx, V, Mode);
          Inc(Idx);
          I := I + 6;
        End
        Else If P^[I + 2] = CQuad Then
        Begin
          If I + 6 >= N Then Break;
          V := (P^[I + 3] Shl 16) Or (P^[I + 4] Shl 8) Or P^[I + 5];
          V := (V Shl 8) Or P^[I + 6];
          HrValue(Stamp, Iv, Idx, V And $7FFFFFFF, Mode);
          Inc(Idx);
          I := I + 7;
        End
        Else
        Begin
          { 55h suivi de AAh sans code connu : une valeur 55h }
          HrValue(Stamp, Iv, Idx, C, Mode);
          Inc(Idx);
          Inc(I);
        End;
      End;
    End
    Else
    Begin
      If C <> $FF Then
      Begin
        HrValue(Stamp, Iv, Idx, C, Mode);
      End;
      Inc(Idx);
      Inc(I);
    End;
  End;
End;

{ ==================================================================== }
{ Communication : variables partagees entre la fenetre et le fil        }
{ ==================================================================== }

Var
  { reglages de la connexion (ecrits par la fenetre avant RqConnect) }
  CxSel, BaudSel, ModelSel, ReadMode, BytesSel : LongInt;
  { demandes au fil (la fenetre met 1, le fil remet 0) }
  RqConnect, RqDisc, RqInfo, RqSetTime, RqHist, RqQuit, HistCancel : LongInt;
  ThrAlive : LongInt;
  { etat }
  CmState, CmFails : LongInt;
  CmMsg : String[90];
  { appareil }
  DvVer : String[40];
  DvModel, DvBytes, DvBaud, DvTr, DvInfoSeq, DvCfgN, DvTempOk, DvSetOk : LongInt;
  DvSerial, DvDT, DvDTPc : String[24];
  DvPort : String[40];
  DvChip : String[48];
  DvGyro : String[40];
  DvVolt, DvTemp : Double;
  DvDiff : LongInt;                { ecart horloge appareil - PC, en secondes }
  DvCalCpm, DvCalUsv, DvCalF : Array[0..2] Of Double;
  CfgB : Array[0..511] Of Byte;
  { echanges }
  LastX : String[70];
  XchN, XchErr : LongInt;
  { file des echantillons (une entree par seconde) }
  SqCps, SqCpm, SqHas : Array[0..127] Of LongInt;
  SqWr, SqRd : LongInt;
  { evenements du fil }
  TvTx : Array[0..31] Of String[78];
  TvW, TvR : LongInt;
  { lecture de l'historique }
  HistState, HistPos, HistTot : LongInt;

Procedure TEv(S : String);
Begin
  TvTx[TvW And 31] := Cut(NowHms + ' ' + S, 78);
  Inc(TvW);
End;

Procedure SqPush(Cps, Cpm, Has : LongInt);
Begin
  SqCps[SqWr And 127] := Cps; SqCpm[SqWr And 127] := Cpm; SqHas[SqWr And 127] := Has;
  Inc(SqWr);
End;

{ ==================================================================== }
{ Reception : anneau commun aux deux liaisons                           }
{ ==================================================================== }

Const
  RXMASK = 16383;

Var
  RxB : Array[0..RXMASK] Of Byte;
  RxH, RxT : LongInt;
  RespB : Array[0..4095] Of Byte;
  TxB : Array[0..63] Of Byte;
  Tr, ComBase, ComPortN : LongInt;

Procedure RxPut(B : LongInt);
Begin
  RxB[RxH] := B;
  RxH := (RxH + 1) And RXMASK;
  If RxH = RxT Then RxT := (RxT + 1) And RXMASK;
End;

Function RxCount : LongInt;
Begin
  RxCount := (RxH - RxT) And RXMASK;
End;

Function RxGet : LongInt;
Begin
  RxGet := RxB[RxT];
  RxT := (RxT + 1) And RXMASK;
End;

{ ==================================================================== }
{ UART 16550 (COM1 a COM4), scrute                                      }
{ ==================================================================== }

Const
  ComBases : Array[1..4] Of LongInt = ($3F8, $2F8, $3E8, $2E8);

Function UartProbe(B : LongInt) : Boolean;
Var R1, R2 : Boolean;
Begin
  PortOut(B + 7, $5A); R1 := PortIn(B + 7) = $5A;
  PortOut(B + 7, $A5); R2 := PortIn(B + 7) = $A5;
  UartProbe := R1 And R2 And (PortIn(B + 5) <> $FF);
End;

Procedure UartSetup(B, Baud : LongInt);
Var D, N : LongInt;
Begin
  If Baud < 50 Then Baud := 115200;
  D := 115200 Div Baud;
  If D < 1 Then D := 1;
  PortOut(B + 1, 0);
  PortOut(B + 3, $80);
  PortOut(B, D And 255);
  PortOut(B + 1, (D Shr 8) And 255);
  PortOut(B + 3, 3);               { 8 bits, sans parite, 1 arret }
  PortOut(B + 2, $C7);             { FIFO, videes, seuil 14 }
  PortOut(B + 4, 3);               { DTR, RTS }
  N := 0;
  While ((PortIn(B + 5) And 1) <> 0) And (N < 4096) Do
  Begin
    Dummy := PortIn(B);
    Inc(N);
  End;
End;

Procedure UartRx;
Var N : LongInt;
Begin
  N := 0;
  While ((PortIn(ComBase + 5) And 1) <> 0) And (N < 4096) Do
  Begin
    RxPut(PortIn(ComBase));
    Inc(N);
  End;
End;

Procedure UartTx(V : LongInt);
Var N : LongInt;
Begin
  N := 0;
  While ((PortIn(ComBase + 5) And $20) = 0) And (N < 2000000) Do
  Begin
    { la reception continue pendant l'attente }
    If (PortIn(ComBase + 5) And 1) <> 0 Then RxPut(PortIn(ComBase));
    Inc(N);
  End;
  PortOut(ComBase, V);
End;

{ ==================================================================== }
{ USB : couche generique de GAMEPAD.DLL (chargee a la demande)          }
{ ==================================================================== }

Var
  GpMod, FGpOpen, FGpClose, FDevCount, FDevInfo, FUCtl, FStrOpen, FStrRead, FStrWrite, FStrClose, FUPoll : LongInt;
  FHostCount, FHostInfo, FPortInfo : LongInt;
  UsbWaited : Boolean;             { attente de l'enumeration deja faite }
  UsbState : LongInt;              { 0 pas essaye, 1 sans GAMEPAD.DLL, 2 trop ancienne, 3 prete }
  UsbOpened : Boolean;
  UsbHdl, UsbChip, UsbVid, UsbPid, UsbIf, EpIn, EpOut, MpsIn, MpsOut, StIn, StOut, UsbHost : LongInt;
  UsbRd : PBytes;                  { 64 Ko : lecture du flux en entree }
  DevInfoB : Array[0..79] Of LongInt;
  UsbCfg : Array[0..511] Of Byte;
  UsbNDev : LongInt;
  UsbList : String[200];           { peripheriques vus (pour le journal) }

Function CC7(F, P1, P2, P3, P4, P5, P6, P7 : LongInt) : LongInt;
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
  CC7 := R;
End;

Function CC(F, P1, P2, P3 : LongInt) : LongInt;
Begin
  CC := CC7(F, P1, P2, P3, 0, 0, 0, 0);
End;

{ nom en ASCIIZ dans un tampon propre au fil de communication }
Var
  NameT : Array[0..63] Of Byte;

Function ZT(S : String) : LongInt;
Var K : LongInt;
Begin
  If Length(S) > 62 Then S := Copy(S, 1, 62);
  For K := 1 To Length(S) Do NameT[K - 1] := Ord(S[K]);
  NameT[Length(S)] := 0;
  ZT := LongInt(@NameT);
End;

Function GetFn(S : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(GpMod, 0, ZT(S), LongInt(@F)) <> 0 Then F := 0;
  GetFn := F;
End;

Function UErr(R : LongInt) : String;
Begin
  Case R Of
    -1 : UErr := 'd'#130'lai d'#130'pass'#130;
    -2 : UErr := 'point arr'#136't'#130' (STALL)';
    -3 : UErr := 'erreur de transaction';
    -4 : UErr := 'pas de r'#130'ponse';
    -5 : UErr := 'contr'#147'leur sans flux en bloc (UHCI/OHCI)';
    -6 : UErr := 'p'#130'riph'#130'rique d'#130'branch'#130;
    -7 : UErr := 'm'#130'moire insuffisante';
    -8 : UErr := 'argument refus'#130;
    -9 : UErr := 'pile USB occup'#130'e';
  Else
    UErr := 'erreur ' + IStr(R);
  End;
End;

Function UsbLoad : Boolean;
Var Fail : Array[0..63] Of Byte; R : LongInt;
Begin
  UsbLoad := False;
  If UsbState = 0 Then
  Begin
    UsbState := 1;
    GpMod := 0;
    If DosLoadModule(LongInt(@Fail), 64, ZT('GAMEPAD'), LongInt(@GpMod)) = 0 Then
    Begin
      FGpOpen := GetFn('GPOPEN'); FGpClose := GetFn('GPCLOSE');
      FDevCount := GetFn('USBDEVCOUNT'); FDevInfo := GetFn('USBDEVINFO');
      FUCtl := GetFn('USBCTL'); FStrOpen := GetFn('USBSTROPEN'); FStrRead := GetFn('USBSTRREAD');
      FStrWrite := GetFn('USBSTRWRITE'); FStrClose := GetFn('USBSTRCLOSE'); FUPoll := GetFn('USBPOLL');
      FHostCount := GetFn('GPHOSTCOUNT'); FHostInfo := GetFn('GPHOSTINFO'); FPortInfo := GetFn('GPPORTINFO');
      UsbState := 2;
      If (FGpOpen <> 0) And (FDevCount <> 0) And (FDevInfo <> 0) And (FUCtl <> 0) And (FStrOpen <> 0) And
         (FStrRead <> 0) And (FStrWrite <> 0) And (FStrClose <> 0) Then UsbState := 3;
      If UsbRd = Nil Then
        If DosAllocMem(LongInt(@UsbRd), 65536, $13) <> 0 Then UsbRd := Nil;
      If UsbRd = Nil Then UsbState := 2;
    End;
  End;
  If UsbState <> 3 Then Exit;
  If Not UsbOpened Then
  Begin
    R := CC(FGpOpen, 0, 0, 0);
    If R < 0 Then
    Begin
      TEv('USB : GpOpen ' + UErr(R));
      Exit;
    End;
    UsbOpened := True;
  End;
  UsbLoad := True;
End;

Function ChipName(C : LongInt) : String;
Begin
  Case C Of
    CH_FTDI : ChipName := 'FTDI FT232';
    CH_CH34X : ChipName := 'WCH CH340/CH341';
    CH_CP210X : ChipName := 'Silicon Labs CP210x';
  Else
    ChipName := '?';
  End;
End;

Function ChipOf(Vid, Pid : LongInt) : LongInt;
Begin
  ChipOf := 0;
  If (Vid = $1A86) And ((Pid = $7523) Or (Pid = $5523) Or (Pid = $7522)) Then ChipOf := CH_CH34X
  Else If (Vid = $0403) And ((Pid = $6001) Or (Pid = $6015) Or (Pid = $6010)) Then ChipOf := CH_FTDI
  Else If (Vid = $10C4) And ((Pid = $EA60) Or (Pid = $EA70)) Then ChipOf := CH_CP210X;
End;

Procedure UsbScanList;
Var N, K : LongInt;
Begin
  UsbHdl := 0; UsbChip := 0; UsbNDev := 0; UsbList := '';
  If FUPoll <> 0 Then Dummy := CC(FUPoll, 0, 0, 0);
  N := CC(FDevCount, 0, 0, 0);
  If N > 64 Then N := 64;
  If N < 0 Then N := 0;
  For K := 0 To N - 1 Do
  Begin
    FillChar(DevInfoB, SizeOf(DevInfoB), 0);
    If CC(FDevInfo, K, LongInt(@DevInfoB), 0) <> 0 Then
    Begin
      Inc(UsbNDev);
      If Length(UsbList) < 180 Then UsbList := UsbList + ' ' + HexN(DevInfoB[5], 4) + ':' + HexN(DevInfoB[6], 4);
      If (UsbHdl = 0) And (ChipOf(DevInfoB[5], DevInfoB[6]) <> 0) Then
      Begin
        UsbHdl := DevInfoB[0]; UsbVid := DevInfoB[5]; UsbPid := DevInfoB[6]; UsbHost := DevInfoB[14];
        UsbChip := ChipOf(UsbVid, UsbPid);
      End;
    End;
  End;
End;

{ etat des controleurs et des ports (GPHOSTINFO, GPPORTINFO) dans le
  journal : dit pourquoi un convertisseur branche n'est pas vu }
Procedure UsbDiag;
Const HtN : Array[0..4] Of String[5] = ('?', 'UHCI', 'OHCI', 'EHCI', 'xHCI');
Var NH, H, P, NP, T : LongInt; S : String;
Begin
  If (FHostCount = 0) Or (FHostInfo = 0) Or (FPortInfo = 0) Then Exit;
  NH := CC(FHostCount, 0, 0, 0);
  If NH = 0 Then TEv('USB : aucun contr'#147'leur USB sur le bus PCI');
  If NH > 8 Then NH := 8;
  For H := 0 To NH - 1 Do
  Begin
    FillChar(DevInfoB, SizeOf(DevInfoB), 0);
    If CC(FHostInfo, H, LongInt(@DevInfoB), 0) = 0 Then
    Begin
      T := DevInfoB[0];
      If (T < 0) Or (T > 4) Then T := 0;
      NP := DevInfoB[5];
      S := 'USB : contr'#147'leur ' + HtN[T] + ', ' + IStr(NP) + ' ports';
      If DevInfoB[7] <> 0 Then S := S + ', inactif (' + IStr(DevInfoB[7]) + ')';
      TEv(S);
      If NP > 16 Then NP := 16;
      For P := 1 To NP Do
      Begin
        FillChar(DevInfoB, SizeOf(DevInfoB), 0);
        If (CC(FPortInfo, H, P, LongInt(@DevInfoB)) = 0) And (DevInfoB[0] <> 0) Then
        Begin
          S := 'USB : port ' + IStr(P) + ' branch'#130', vitesse ' + IStr(DevInfoB[2]);
          If DevInfoB[4] <> 0 Then S := S + ', ' + HexN(DevInfoB[4], 4) + ':' + HexN(DevInfoB[5], 4);
          S := S + ' ' + GetZ(LongInt(@DevInfoB) + 64);
          TEv(Cut(S, 66));
        End;
      End;
    End;
  End;
End;

{ cherche un convertisseur USB-serie connu ; la premiere fois, laisse a
  la pile le temps d'enumerer (2,5 s au plus) }
Function UsbFind : Boolean;
Var K : LongInt;
Begin
  UsbFind := False;
  UsbHdl := 0; UsbChip := 0; UsbNDev := 0; UsbList := '';
  If Not UsbLoad Then Exit;
  UsbScanList;
  If (UsbHdl = 0) And Not UsbWaited Then
  Begin
    UsbWaited := True;
    K := 0;
    While (UsbHdl = 0) And (K < 25) And (RqQuit = 0) Do
    Begin
      Dummy := DosSleep(100);
      UsbScanList;
      Inc(K);
    End;
  End;
  UsbFind := UsbHdl <> 0;
End;

{ points en bloc de la premiere interface qui en a }
Function UsbEndpoints : Boolean;
Var N, P, L, Ep, IfN : LongInt;
Begin
  UsbEndpoints := False;
  EpIn := 0; EpOut := 0; MpsIn := 64; MpsOut := 64; UsbIf := 0; IfN := 0;
  FillChar(UsbCfg, SizeOf(UsbCfg), 0);
  N := CC7(FUCtl, UsbHdl, $80, 6, $0200, 0, 9, LongInt(@UsbCfg));
  If N < 4 Then
  Begin
    TEv('USB : descripteur de configuration ' + UErr(N));
    Exit;
  End;
  L := UsbCfg[2] + UsbCfg[3] * 256;
  If L > 512 Then L := 512;
  N := CC7(FUCtl, UsbHdl, $80, 6, $0200, 0, L, LongInt(@UsbCfg));
  If N < 9 Then Exit;
  P := 0;
  While P + 2 <= N Do
  Begin
    L := UsbCfg[P];
    If L < 2 Then Break;
    If (UsbCfg[P + 1] = 4) And (L >= 9) Then IfN := UsbCfg[P + 2];
    If (UsbCfg[P + 1] = 5) And (L >= 7) And ((UsbCfg[P + 3] And 3) = 2) Then
    Begin
      Ep := UsbCfg[P + 2];
      If ((Ep And $80) <> 0) And (EpIn = 0) Then
      Begin
        EpIn := Ep; MpsIn := UsbCfg[P + 4] + UsbCfg[P + 5] * 256; UsbIf := IfN;
      End
      Else If ((Ep And $80) = 0) And (EpOut = 0) Then
      Begin
        EpOut := Ep; MpsOut := UsbCfg[P + 4] + UsbCfg[P + 5] * 256;
      End;
    End;
    P := P + L;
  End;
  If MpsIn < 8 Then MpsIn := 64;
  UsbEndpoints := (EpIn <> 0) And (EpOut <> 0);
End;

Function UOut(Rq, Vl, Idx : LongInt) : LongInt;
Begin
  UOut := CC7(FUCtl, UsbHdl, $40, Rq, Vl And $FFFF, Idx And $FFFF, 0, 0);
End;

{ vitesse et format de la puce ; rend False si une requete echoue }
Function UsbSetup(Baud : LongInt) : Boolean;
Var D, R : LongInt; B : Array[0..7] Of Byte;
Begin
  R := 0;
  Case UsbChip Of
    CH_FTDI :
      Begin
        D := FtdiDiv(Baud);
        R := UOut(0, 0, 0);                              { remise a zero }
        If R >= 0 Then R := UOut(3, D And $FFFF, D Shr 16);  { vitesse }
        If R >= 0 Then R := UOut(4, 8, 0);               { 8 bits, sans parite, 1 arret }
        If R >= 0 Then R := UOut(2, 0, 0);               { sans controle de flux }
        If R >= 0 Then R := UOut(1, $0303, 0);           { DTR et RTS actifs }
        If R >= 0 Then R := UOut(9, 2, 0);               { latence 2 ms }
      End;
    CH_CH34X :
      Begin
        FillChar(B, SizeOf(B), 0);
        R := CC7(FUCtl, UsbHdl, $C0, $5F, 0, 0, 2, LongInt(@B));   { version }
        If R >= 0 Then R := UOut($A1, 0, 0);                        { initialisation }
        If R >= 0 Then R := UOut($9A, $1312, Ch341Reg(Baud));       { vitesse }
        If R >= 0 Then R := UOut($9A, $2518, $C3);                  { 8N1, emission et reception }
        If R >= 0 Then R := UOut($A4, $FF9F, 0);                    { DTR et RTS (logique inverse) }
      End;
    CH_CP210X :
      Begin
        R := CC7(FUCtl, UsbHdl, $41, $00, 1, UsbIf, 0, 0);         { IFC_ENABLE }
        WrL(LongInt(@B), Baud);
        If R >= 0 Then R := CC7(FUCtl, UsbHdl, $41, $1E, 0, UsbIf, 4, LongInt(@B));  { vitesse }
        If R >= 0 Then R := CC7(FUCtl, UsbHdl, $41, $03, $0800, UsbIf, 0, 0);      { 8N1 }
        If R >= 0 Then R := CC7(FUCtl, UsbHdl, $41, $07, $0303, UsbIf, 0, 0);      { DTR, RTS }
      End;
  End;
  If R < 0 Then TEv('USB : r'#130'glage de la puce ' + UErr(R));
  UsbSetup := R >= 0;
End;

Procedure UsbCloseStreams;
Begin
  If StIn > 0 Then Dummy := CC(FStrClose, StIn, 0, 0);
  If StOut > 0 Then Dummy := CC(FStrClose, StOut, 0, 0);
  StIn := 0; StOut := 0;
End;

Function UsbOpenStreams : Boolean;
Begin
  UsbOpenStreams := False;
  UsbCloseStreams;
  StOut := CC7(FStrOpen, UsbHdl, EpOut, 2, MpsOut, 0, 16384, 0);
  StIn := CC7(FStrOpen, UsbHdl, EpIn, 2, MpsIn, 0, 16384, 0);
  If (StOut <= 0) Or (StIn <= 0) Then
  Begin
    If StOut <= 0 Then TEv('USB : flux de sortie ' + UErr(StOut)) Else TEv('USB : flux d''entr'#130'e ' + UErr(StIn));
    If StOut < 0 Then StOut := 0;
    If StIn < 0 Then StIn := 0;
    UsbCloseStreams;
    Exit;
  End;
  UsbOpenStreams := True;
End;

{ lit le flux en entree : en-tete de 4 octets par transfert (longueur,
  etat), donnees completees a 4 ; le FTDI met 2 octets d'etat au debut de
  chaque paquet ; rend False si le peripherique est parti }
Function UsbRx : Boolean;
Var N, P, H, L, St, J : LongInt;
Begin
  UsbRx := True;
  If (StIn <= 0) Or (UsbRd = Nil) Then Exit;
  N := CC(FStrRead, StIn, LongInt(UsbRd), 65536);
  If N < 0 Then
  Begin
    If N = -6 Then UsbRx := False;
    Exit;
  End;
  P := 0;
  While P + 4 <= N Do
  Begin
    H := RdL(LongInt(UsbRd) + P);
    L := H And $FFFF;
    St := (H Shr 16) And $FF;
    P := P + 4;
    If (St = 0) And (L > 0) And (P + L <= N) Then
    Begin
      For J := 0 To L - 1 Do
        If (UsbChip <> CH_FTDI) Or ((J Mod MpsIn) >= 2) Then RxPut(UsbRd^[P + J]);
    End;
    P := P + ((L + 3) And Not 3);
  End;
End;

Function UsbTx(PB, N : LongInt) : Boolean;
Var R : LongInt;
Begin
  R := CC(FStrWrite, StOut, PB, N);
  UsbTx := R = N;
  If R <> N Then TEv('USB : envoi ' + UErr(R));
End;

{ ==================================================================== }
{ Liaison commune                                                       }
{ ==================================================================== }

Var
  XGone : Boolean;

Procedure XRx;
Begin
  If Tr = TR_COM Then UartRx
  Else If Tr = TR_USB Then
  Begin
    If Not UsbRx Then XGone := True;
  End;
End;

Procedure XSendB(N : LongInt);
Var K : LongInt;
Begin
  If Tr = TR_COM Then
  Begin
    For K := 0 To N - 1 Do UartTx(TxB[K]);
  End
  Else If Tr = TR_USB Then
  Begin
    If Not UsbTx(LongInt(@TxB), N) Then XGone := True;
  End;
End;

Procedure XSend(S : String);
Var K : LongInt;
Begin
  If Length(S) > 64 Then S := Copy(S, 1, 64);
  For K := 1 To Length(S) Do TxB[K - 1] := Ord(S[K]);
  XSendB(Length(S));
End;

Procedure XFlush;
Begin
  XRx;
  RxT := RxH;
End;

Procedure XClose;
Begin
  If Tr = TR_USB Then UsbCloseStreams;
  Tr := TR_NONE;
  RxH := 0; RxT := 0;
End;

{ attend N octets (Tmo ms) ; rend le nombre d'octets copies dans RespB }
Function XWait(N, Tmo : LongInt) : LongInt;
Var T0, K : LongInt;
Begin
  T0 := GetTickCount;
  XRx;
  While (RxCount < N) And (GetTickCount - T0 < Tmo) And Not XGone Do
  Begin
    Dummy := DosSleep(2);
    XRx;
  End;
  K := 0;
  While (RxCount > 0) And (K < N) And (K < 4096) Do
  Begin
    RespB[K] := RxGet;
    Inc(K);
  End;
  XWait := K;
End;

{ reponse longue sur un port COM : lue d'un trait, interruptions masquees
  (la FIFO de 16 octets deborderait pendant une tranche d'un autre fil) ;
  les delais se comptent en lectures du registre d'etat }
Function XBurstCom(N : LongInt) : LongInt;
Var K, Idle, Lim : LongInt;
Begin
  K := 0; Idle := 0; Lim := 3000000;
  While (RxCount > 0) And (K < N) Do
  Begin
    RespB[K] := RxGet;
    Inc(K);
  End;
  CliOff;
  While (K < N) And (Idle < Lim) Do
  Begin
    If (PortIn(ComBase + 5) And 1) <> 0 Then
    Begin
      RespB[K] := PortIn(ComBase);
      Inc(K);
      Idle := 0;
      Lim := 400000;
    End
    Else Inc(Idle);
  End;
  CliOn;
  XBurstCom := K;
End;

Procedure NoteX(Cmd : String; Got, Want : LongInt);
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To Length(Cmd) Do
    If (Cmd[K] >= ' ') And (Cmd[K] < #127) Then S := S + Cmd[K] Else S := S + '.';
  Inc(XchN);
  If Got < Want Then Inc(XchErr);
  LastX := NowHms + ' ' + Cut(S, 22) + ' ' + IStr(Got) + '/' + IStr(Want) + ' oct.';
End;

{ commande a reponse de N octets }
Function GmcCmd(Cmd : String; N, Tmo : LongInt) : LongInt;
Var R : LongInt;
Begin
  XFlush;
  XSend(Cmd);
  If N <= 0 Then R := 0 Else R := XWait(N, Tmo);
  NoteX(Cmd, R, N);
  GmcCmd := R;
End;

{ commande a longue reponse (GETCFG, SPIR) }
Function GmcCmdBig(Cmd : String; N, Tmo : LongInt) : LongInt;
Var R : LongInt;
Begin
  XFlush;
  XSend(Cmd);
  If Tr = TR_COM Then R := XBurstCom(N) Else R := XWait(N, Tmo);
  NoteX(Cmd, R, N);
  GmcCmdBig := R;
End;

{ reponse de longueur variable : jusqu'au silence (Gap ms) }
Function GmcCmdVar(Cmd : String; Max, Tmo, Gap : LongInt) : LongInt;
Var T0, TL, Last : LongInt;
Begin
  XFlush;
  XSend(Cmd);
  T0 := GetTickCount; TL := T0; Last := 0;
  Repeat
    Dummy := DosSleep(2);
    XRx;
    If RxCount <> Last Then
    Begin
      Last := RxCount;
      TL := GetTickCount;
    End;
  Until XGone Or (RxCount >= Max) Or ((Last = 0) And (GetTickCount - T0 > Tmo)) Or
        ((Last > 0) And (GetTickCount - TL > Gap));
  GmcCmdVar := XWait(MinI(Last, Max), 0);
  NoteX(Cmd, Last, 1);
End;

{ ==================================================================== }
{ Le fil de communication                                               }
{ ==================================================================== }

Var
  NextPoll, LastHb, HbSent : LongInt;
  HbBuf : Array[0..7] Of Byte;
  HbN : LongInt;

Procedure DvClear;
Var K : LongInt;
Begin
  DvVer := ''; DvModel := 0; DvBytes := 2; DvBaud := 0; DvTr := TR_NONE; DvCfgN := 0; DvTempOk := 0;
  DvSerial := ''; DvDT := ''; DvDTPc := ''; DvPort := ''; DvChip := ''; DvGyro := ''; DvVolt := -1; DvTemp := 0;
  DvDiff := 0;
  For K := 0 To 2 Do
  Begin
    DvCalCpm[K] := 0; DvCalUsv[K] := 0; DvCalF[K] := 0;
  End;
End;

Function RespStr(N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do
    If RespB[K] = 0 Then S := S + '?'
    Else If (RespB[K] >= 32) And (RespB[K] < 127) Then S := S + Chr(RespB[K]);
  RespStr := S;
End;

{ arrete le battement eventuel puis demande GETVER }
Function TryVer : String;
Var N, K, Try : LongInt; S : String;
Begin
  TryVer := '';
  For Try := 1 To 2 Do
  Begin
    XSend('<HEARTBEAT0>>');
    Dummy := DosSleep(350);
    XFlush;
    N := GmcCmdVar('<GETVER>>', 40, 700, 120);
    S := RespStr(N);
    K := Pos('GMC', S);
    If K > 1 Then S := Copy(S, K, 40);
    If (K > 0) Or ((VerPos(S) > 0) And (Length(S) >= 8)) Then
    Begin
      TryVer := S;
      Exit;
    End;
    If XGone Then Exit;
  End;
End;

Procedure ReadDateTime;
Var N : LongInt; T : Double;
Begin
  N := GmcCmd('<GETDATETIME>>', 7, 700);
  DvDT := DecDateTime(PBytes(@RespB), N);
  GetNow;
  DvDTPc := DateStr(NowY, NowMo, NowD) + ' ' + TimeStr(NowH, NowMi, NowS);
  If DvDT <> '' Then
  Begin
    T := (DayNum(2000 + RespB[0], RespB[1], RespB[2]) - DayNum(NowY, NowMo, NowD)) * 86400.0 +
         (RespB[3] - NowH) * 3600.0 + (RespB[4] - NowMi) * 60.0 + (RespB[5] - NowS);
    If T > 1.0E9 Then T := 1.0E9;
    If T < -1.0E9 Then T := -1.0E9;
    DvDiff := RoundS(T);
  End;
End;

Procedure ReadInfo;
Var N, K, M : LongInt; T : Double; BE : Boolean;
Begin
  M := DvModel;
  N := GmcCmd('<GETSERIAL>>', 7, 700);
  If N = 7 Then DvSerial := DecSerial(PBytes(@RespB), 7) Else DvSerial := '';
  DvVolt := -1;
  If ModVolt[M] > 0 Then
  Begin
    N := GmcCmd('<GETVOLT>>', ModVolt[M], 700);
    DvVolt := DecVolt(PBytes(@RespB), N);
  End;
  ReadDateTime;
  DvTempOk := 0; DvGyro := '';
  If ModTemp[M] <> 0 Then
  Begin
    N := GmcCmd('<GETTEMP>>', 4, 600);
    If DecTemp(PBytes(@RespB), N, T) Then
    Begin
      DvTemp := T; DvTempOk := 1;
    End;
    N := GmcCmd('<GETGYRO>>', 7, 600);
    If N >= 6 Then DvGyro := DecGyro(PBytes(@RespB), N);
  End;
  { configuration : points d'etalonnage }
  N := GmcCmdBig('<GETCFG>>', ModCfg[M], 1500);
  DvCfgN := N;
  FillChar(CfgB, SizeOf(CfgB), 0);
  For K := 0 To MinI(N, 512) - 1 Do CfgB[K] := RespB[K];
  BE := ModCfgBE[M] <> 0;
  For K := 0 To 2 Do DvCalF[K] := CfgFactor(PBytes(@CfgB), N, K, BE, DvCalCpm[K], DvCalUsv[K]);
  Inc(DvInfoSeq);
End;

Procedure HbOn;
Begin
  XFlush;
  XSend('<HEARTBEAT1>>');
  NoteX('<HEARTBEAT1>>', 0, 0);
  LastHb := GetTickCount; HbSent := LastHb; HbN := 0;
End;

Procedure HbOff;
Begin
  XSend('<HEARTBEAT0>>');
  Dummy := DosSleep(500);
  XFlush;
End;

{ ouvre une liaison : rend False si le port ou le peripherique manque }
Function OpenCom(N : LongInt) : Boolean;
Begin
  OpenCom := False;
  XClose;
  If (N < 1) Or (N > 4) Then Exit;
  If Not UartProbe(ComBases[N]) Then Exit;
  ComBase := ComBases[N]; ComPortN := N;
  Tr := TR_COM;
  OpenCom := True;
End;

Function OpenUsb : Boolean;
Begin
  OpenUsb := False;
  XClose;
  If Not UsbFind Then Exit;
  If Not UsbEndpoints Then Exit;
  If Not UsbOpenStreams Then Exit;
  Tr := TR_USB;
  OpenUsb := True;
End;

{ essaie les vitesses sur la liaison ouverte }
Function ProbeBauds(Var Ver : String) : Boolean;
Var Bd : Array[0..3] Of LongInt; NB, K : LongInt;
Begin
  ProbeBauds := False;
  NB := 0;
  If BaudSel > 0 Then
  Begin
    Bd[0] := BaudSel; NB := 1;
  End
  Else
  Begin
    If ModelSel > 0 Then
    Begin
      Bd[0] := ModBaud[ModelSel];
      If Bd[0] = 115200 Then Bd[1] := 57600 Else Bd[1] := 115200;
    End
    Else
    Begin
      Bd[0] := 115200; Bd[1] := 57600;
    End;
    NB := 2;
  End;
  For K := 0 To NB - 1 Do
  Begin
    If Tr = TR_COM Then UartSetup(ComBase, Bd[K])
    Else If Not UsbSetup(Bd[K]) Then Exit;
    Ver := TryVer;
    If Ver <> '' Then
    Begin
      DvBaud := Bd[K];
      ProbeBauds := True;
      Exit;
    End;
    If XGone Then Exit;
  End;
End;

Procedure DoConnect;
Var Cand : Array[0..4] Of LongInt; NC, K, B : LongInt; Ver : String; Ok : Boolean;
Begin
  CmState := ST_SEARCH; CmFails := 0;
  DvClear;
  XClose;
  XGone := False;
  NC := 0;
  Case CxSel Of
    CX_USB : Begin Cand[0] := 0; NC := 1; End;
    CX_COM2 : Begin Cand[0] := 2; NC := 1; End;
    CX_COM3 : Begin Cand[0] := 3; NC := 1; End;
    CX_COM4 : Begin Cand[0] := 4; NC := 1; End;
    CX_COM1 : Begin Cand[0] := 1; NC := 1; End;
  Else
    Begin
      Cand[0] := 0; Cand[1] := 2; Cand[2] := 3; Cand[3] := 4; NC := 4;
    End;
  End;
  Ok := False; Ver := '';
  For K := 0 To NC - 1 Do
  Begin
    If (RqQuit <> 0) Or (RqDisc <> 0) Then Break;
    XGone := False;
    If Cand[K] = 0 Then
    Begin
      CmMsg := 'Recherche d''un compteur sur USB...';
      If OpenUsb Then
      Begin
        DvPort := 'USB ' + ChipName(UsbChip);
        DvChip := ChipName(UsbChip) + ' ' + HexN(UsbVid, 4) + ':' + HexN(UsbPid, 4) + ' (points ' + HexN(EpOut, 2) + 'h/' +
                  HexN(EpIn, 2) + 'h)';
        TEv('USB : ' + ChipName(UsbChip) + ' ' + HexN(UsbVid, 4) + ':' + HexN(UsbPid, 4) + ' trouv'#130);
        Ok := ProbeBauds(Ver);
      End
      Else If UsbState = 3 Then
      Begin
        TEv('USB : aucun convertisseur connu (' + IStr(UsbNDev) + ' p'#130'riph.' + UsbList + ')');
        UsbDiag;
      End
      Else If UsbState = 1 Then TEv('USB : GAMEPAD.DLL absente')
      Else If UsbState = 2 Then TEv('USB : GAMEPAD.DLL sans la couche USB g'#130'n'#130'rique');
    End
    Else
    Begin
      CmMsg := 'Recherche d''un compteur sur COM' + IStr(Cand[K]) + '...';
      If OpenCom(Cand[K]) Then
      Begin
        DvPort := 'COM' + IStr(Cand[K]) + ' (' + HexN(ComBase, 3) + 'h)';
        DvChip := 'UART 16550 scrut'#130;
        Ok := ProbeBauds(Ver);
      End;
    End;
    If Ok Then Break;
    XClose;
  End;
  If Not Ok Then
  Begin
    XClose;
    DvPort := '';
    CmState := ST_FAIL;
    Case CxSel Of
      CX_USB : CmMsg := 'Aucun compteur GQ GMC sur USB (CH340, FTDI, CP210x).';
      CX_COM2, CX_COM3, CX_COM4, CX_COM1 : CmMsg := 'Aucun compteur GQ GMC sur ce port COM.';
    Else
      CmMsg := 'Aucun compteur GQ GMC trouv'#130' (USB, COM2, COM3, COM4).';
    End;
    TEv(CmMsg);
    Exit;
  End;
  DvVer := Cut(Ver, 40);
  DvTr := Tr;
  DvModel := ModelFromVer(Ver, B);
  If ModelSel > 0 Then DvModel := ModelSel;
  If DvModel = 0 Then DvModel := 8;
  DvBytes := B;
  If BytesSel > 0 Then DvBytes := BytesSel;
  TEv('Connect'#130' : ' + DvVer + ', ' + DvPort + ', ' + IStrK(DvBaud) + ' bauds');
  CmMsg := 'Lecture des informations de l''appareil...';
  ReadInfo;
  If ReadMode = 1 Then HbOn;
  NextPoll := GetTickCount;
  CmState := ST_ON;
  CmMsg := 'Connect'#130'.';
End;

Procedure SetTime;
Var N : LongInt; S : String;
Begin
  GetNow;
  S := '<SETDATETIME' + Chr(NowY Mod 100) + Chr(NowMo) + Chr(NowD) + Chr(NowH) + Chr(NowMi) + Chr(NowS) + '>>';
  N := GmcCmd(S, 1, 1500);
  If (N = 1) And (RespB[0] = $AA) Then
  Begin
    DvSetOk := 1;
    TEv('Appareil mis '#133' l''heure : ' + DateStr(NowY, NowMo, NowD) + ' ' + TimeStr(NowH, NowMi, NowS));
  End
  Else
  Begin
    DvSetOk := 2;
    TEv('Mise '#133' l''heure refus'#130'e (r'#130'ponse ' + IStr(N) + ' octet(s))');
  End;
  ReadDateTime;
  Inc(DvInfoSeq);
End;

{ lecture de la memoire de l'historique par blocs (SPIR) }
Procedure ReadHist;
Var A, Ch, L, N, K, Try : LongInt; S : String; AllFF : Boolean;
Begin
  HistState := 1; HistPos := 0;
  If HistBuf = Nil Then
    If DosAllocMem(LongInt(@HistBuf), HISTMAXB, $13) <> 0 Then HistBuf := Nil;
  If HistBuf = Nil Then
  Begin
    HistState := 3;
    Exit;
  End;
  If HistTot > ModMem[DvModel] Then HistTot := ModMem[DvModel];
  If HistTot > HISTMAXB Then HistTot := HISTMAXB;
  If Tr = TR_COM Then Ch := 256 Else Ch := 2048;
  HistModelV := DvVer;
  A := 0;
  TEv('Lecture de l''historique (SPIR, ' + IStrK(HistTot) + ' octets au plus)');
  While (A < HistTot) And (HistCancel = 0) And (RqQuit = 0) And (RqDisc = 0) Do
  Begin
    L := Ch;
    If ModFix[DvModel] <> 0 Then L := Ch - 1;
    S := '<SPIR' + Chr((A Shr 16) And 255) + Chr((A Shr 8) And 255) + Chr(A And 255) + Chr((L Shr 8) And 255) +
         Chr(L And 255) + '>>';
    N := 0;
    For Try := 1 To 3 Do
    Begin
      N := GmcCmdBig(S, Ch, 2500);
      If N = Ch Then Break;
      Dummy := DosSleep(200);
    End;
    If N <> Ch Then
    Begin
      TEv('Historique : bloc '#133' ' + IStrK(A) + ' incomplet (' + IStr(N) + ' octets)');
      HistLen := A;
      HistState := 3;
      Exit;
    End;
    AllFF := True;
    For K := 0 To Ch - 1 Do
    Begin
      HistBuf^[A + K] := RespB[K];
      If RespB[K] <> $FF Then AllFF := False;
    End;
    A := A + Ch;
    HistPos := A;
    If AllFF Then Break;
    Dummy := DosSleep(10);
  End;
  HistLen := A;
  If HistCancel <> 0 Then HistState := 4 Else HistState := 2;
  TEv('Historique lu : ' + IStrK(A) + ' octets');
End;

{ une seconde d'acquisition }
Procedure Acquire;
Var N, Cpm, Cps, Now, K, V : LongInt;
Begin
  Now := GetTickCount;
  If ReadMode = 1 Then
  Begin
    XRx;
    While RxCount > 0 Do
    Begin
      HbBuf[HbN] := RxGet;
      Inc(HbN);
      If HbN >= DvBytes Then
      Begin
        V := DecCount(PBytes(@HbBuf), DvBytes, True);
        { 4 octets desynchronises : valeur absurde -> glisser d'un octet }
        If (DvBytes = 4) And (V > 1000000) Then
        Begin
          For K := 0 To 2 Do HbBuf[K] := HbBuf[K + 1];
          HbN := 3;
        End
        Else
        Begin
          SqPush(V, 0, 0);
          HbN := 0;
          LastHb := Now;
          If CmState = ST_LOST Then
          Begin
            CmState := ST_ON;
            TEv('Liaison r'#130'tablie');
          End;
          CmFails := 0;
        End;
      End;
    End;
    If (Now - LastHb > 3500) And (CmState = ST_ON) Then
    Begin
      CmState := ST_LOST;
      TEv('Battement absent depuis 3 s');
    End;
    If (Now - LastHb > 10000) And (Now - HbSent > 10000) Then HbOn;
  End
  Else If Now - NextPoll >= 0 Then
  Begin
    NextPoll := NextPoll + 1000;
    If Now - NextPoll > 2000 Then NextPoll := Now + 1000;
    N := GmcCmd('<GETCPM>>', DvBytes, 600);
    If N = DvBytes Then
    Begin
      Cpm := DecCount(PBytes(@RespB), DvBytes, False);
      N := GmcCmd('<GETCPS>>', DvBytes, 600);
    End;
    If N = DvBytes Then
    Begin
      Cps := DecCount(PBytes(@RespB), DvBytes, True);
      SqPush(Cps, Cpm, 1);
      CmFails := 0;
      If CmState = ST_LOST Then
      Begin
        CmState := ST_ON;
        TEv('Liaison r'#130'tablie');
      End;
    End
    Else
    Begin
      Inc(CmFails);
      If (CmFails >= 4) And (CmState = ST_ON) Then
      Begin
        CmState := ST_LOST;
        TEv('L''appareil ne r'#130'pond plus');
      End;
    End;
  End;
  If XGone And (CmState <> ST_OFF) Then
  Begin
    TEv('USB : convertisseur d'#130'branch'#130);
    XClose;
    CmState := ST_LOST;
    CmMsg := 'Convertisseur USB d'#130'branch'#130'.';
  End;
End;

Procedure DoDisconnect;
Begin
  If (Tr <> TR_NONE) And (ReadMode = 1) And (CmState = ST_ON) Then
  Begin
    XSend('<HEARTBEAT0>>');
    Dummy := DosSleep(100);
  End;
  XClose;
  If CmState <> ST_OFF Then TEv('D'#130'connect'#130);
  CmState := ST_OFF;
  CmMsg := 'D'#130'connect'#130'.';
End;

Function CommThread(Arg : LongInt) : LongInt;
Begin
  CommThread := 0;
  FpuQuiet;
  ThrAlive := 1;
  While RqQuit = 0 Do
  Begin
    If RqDisc <> 0 Then
    Begin
      RqDisc := 0;
      DoDisconnect;
    End;
    If RqConnect <> 0 Then
    Begin
      RqConnect := 0;
      DoDisconnect;
      DoConnect;
    End;
    If (CmState = ST_ON) Or (CmState = ST_LOST) Then
    Begin
      If (RqInfo <> 0) Or (RqSetTime <> 0) Or (RqHist <> 0) Then
      Begin
        If ReadMode = 1 Then HbOff;
        If RqInfo <> 0 Then
        Begin
          RqInfo := 0;
          ReadInfo;
        End;
        If RqSetTime <> 0 Then
        Begin
          RqSetTime := 0;
          SetTime;
        End;
        If RqHist <> 0 Then
        Begin
          RqHist := 0;
          ReadHist;
        End;
        If ReadMode = 1 Then HbOn;
        NextPoll := GetTickCount;
      End;
      If Tr <> TR_NONE Then Acquire;
    End;
    Dummy := DosSleep(20);
  End;
  DoDisconnect;
  If UsbOpened And (FGpClose <> 0) Then Dummy := CC(FGpClose, 0, 0, 0);
  ThrAlive := 0;
End;

{ ==================================================================== }
{ Etat de la fenetre (lu par le dessin)                                 }
{ ==================================================================== }

Var
  DemoOn : Boolean;                { demonstration en cours }
  HaveData : Boolean;              { au moins une seconde mesuree }
  ScaleLin, DurSel : LongInt;      { graphe : 0 log, 1 lineaire ; 0 5 min, 1 1 h, 2 24 h }
  AlarmRate, AlarmDose : Double;   { seuils (uSv/h, uSv) }
  AlarmSound, AlarmBlink, Clicks : Boolean;
  AlarmOn, AlarmAck : Boolean;     { alarme active, acquittee }
  AlarmWhy : String[60];
  Blink : LongInt;                 { phase du clignotement }
  RecOn : Boolean;                 { enregistrement CSV }
  RecPath : String;
  RecLines : LongInt;
  StatusS : String;
  NeedleL, NeedleT : Double;       { aiguille : log10 du debit affiche et cible }
  FactorAuto : Boolean;            { facteur du modele (sinon reglage manuel) }

{ ==================================================================== }
{ Image en memoire et primitives de dessin                              }
{ ==================================================================== }

Const
  { petite police 5 x 7 (majuscules, chiffres, signes) : codes 32 a 95 }
  Sm57 : Array[0..64 * 7 - 1] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00, $04,$04,$04,$04,$04,$00,$04, $0A,$0A,$00,$00,$00,$00,$00, $0A,$1F,$0A,$0A,$1F,$0A,$00,
    $04,$0F,$14,$0E,$05,$1E,$04, $18,$19,$02,$04,$08,$13,$03, $0C,$12,$14,$08,$15,$12,$0D, $04,$04,$08,$00,$00,$00,$00,
    $02,$04,$08,$08,$08,$04,$02, $08,$04,$02,$02,$02,$04,$08, $00,$04,$15,$0E,$15,$04,$00, $00,$04,$04,$1F,$04,$04,$00,
    $00,$00,$00,$00,$0C,$04,$08, $00,$00,$00,$1F,$00,$00,$00, $00,$00,$00,$00,$00,$0C,$0C, $00,$01,$02,$04,$08,$10,$00,
    $0E,$11,$13,$15,$19,$11,$0E, $04,$0C,$04,$04,$04,$04,$0E, $0E,$11,$01,$02,$04,$08,$1F, $1F,$02,$04,$02,$01,$11,$0E,
    $02,$06,$0A,$12,$1F,$02,$02, $1F,$10,$1E,$01,$01,$11,$0E, $06,$08,$10,$1E,$11,$11,$0E, $1F,$01,$02,$04,$08,$08,$08,
    $0E,$11,$11,$0E,$11,$11,$0E, $0E,$11,$11,$0F,$01,$02,$0C, $00,$0C,$0C,$00,$0C,$0C,$00, $00,$0C,$0C,$00,$0C,$04,$08,
    $02,$04,$08,$10,$08,$04,$02, $00,$00,$1F,$00,$1F,$00,$00, $08,$04,$02,$01,$02,$04,$08, $0E,$11,$01,$02,$04,$00,$04,
    $0E,$11,$17,$15,$17,$10,$0E, $0E,$11,$11,$11,$1F,$11,$11, $1E,$11,$11,$1E,$11,$11,$1E, $0E,$11,$10,$10,$10,$11,$0E,
    $1C,$12,$11,$11,$11,$12,$1C, $1F,$10,$10,$1E,$10,$10,$1F, $1F,$10,$10,$1E,$10,$10,$10, $0E,$11,$10,$17,$11,$11,$0F,
    $11,$11,$11,$1F,$11,$11,$11, $0E,$04,$04,$04,$04,$04,$0E, $07,$02,$02,$02,$02,$12,$0C, $11,$12,$14,$18,$14,$12,$11,
    $10,$10,$10,$10,$10,$10,$1F, $11,$1B,$15,$15,$11,$11,$11, $11,$11,$19,$15,$13,$11,$11, $0E,$11,$11,$11,$11,$11,$0E,
    $1E,$11,$11,$1E,$10,$10,$10, $0E,$11,$11,$11,$15,$12,$0D, $1E,$11,$11,$1E,$14,$12,$11, $0F,$10,$10,$0E,$01,$01,$1E,
    $1F,$04,$04,$04,$04,$04,$04, $11,$11,$11,$11,$11,$11,$0E, $11,$11,$11,$11,$11,$0A,$04, $11,$11,$11,$15,$15,$15,$0A,
    $11,$11,$0A,$04,$0A,$11,$11, $11,$11,$11,$0A,$04,$04,$04, $1F,$01,$02,$04,$08,$10,$1F, $0E,$08,$08,$08,$08,$08,$0E,
    $00,$10,$08,$04,$02,$01,$00, $0E,$02,$02,$02,$02,$02,$0E, $04,$0A,$11,$00,$00,$00,$00, $00,$00,$00,$00,$00,$00,$1F);

  { dessins 16 x 16 de l'echelle : 0 tete de mort, 1 travailleur, 2 trefle,
    3 maison, 4 avion, 5 pomme, 6 montagne, 7 arbre }
  NICO = 8;
  Ico : Array[0..NICO * 16 - 1] Of String[16] = (
    '....kkkkkkkk....', '...kwwwwwwwwk...', '..kwwwwwwwwwwk..', '.kwwwwwwwwwwwwk.',
    '.kwwkkkwwkkkwwk.', '.kwkkkkwwkkkkwk.', '.kwkkkkwwkkkkwk.', '.kwwkkwwwwkkwwk.',
    '.kwwwwwkkwwwwwk.', '..kwwwkwwkwwwk..', '...kwwwwwwwwk...', '...kwkwkwkwkk...',
    '...kwkwkwkwk....', '....kkkkkkkk....', '................', '................',

    '................', '.....yyyyyy.....', '....yyyyyyyy....', '...yyyyyyyyyy...',
    '..kkkkkkkkkkkk..', '....pppppppp....', '....pkppppkp....', '....pppppppp....',
    '....ppprrppp....', '.....pppppp.....', '...oooooooooo...', '..oooowwwwoooo..',
    '..oooooooooooo..', '..oo.oooooo.oo..', '..pp.oooooo.pp..', '.....BBB.BBB....',

    '.....kkkkkk.....', '...kkyyyyyykk...', '..kyyyyyyyyyyk..', '.kykkyyyyyykkyk.',
    '.kykkkyyyykkkyk.', 'kykkkkyyyykkkkyk', 'kykkkkykkykkkkyk', 'kyyyyyykkyyyyyyk',
    'kyyyyyyyyyyyyyyk', 'kyyyyykkkkyyyyyk', '.kyyykkkkkkyyyk.', '.kyyyykkkkyyyyk.',
    '..kyyyykkyyyyk..', '...kkyyyyyykk...', '.....kkkkkk.....', '................',

    '................', '.......RR.......', '......RrrR......', '.....RrrrrR.....',
    '....RrrrrrrR....', '...RrrrrrrrrR...', '..RrrrrrrrrrrR..', '...wwwwwwwwww...',
    '...wbbwwwwbbw...', '...wbbwwwwbbw...', '...wwwwnnwwww...', '...wwwwnnwwww...',
    '...wwwwnnwwww...', '...wwwwnnwwww...', '..VVVVVVVVVVVV..', '................',

    '................', '.......BB.......', '......BbbB......', '......BccB......',
    '......BbbB......', '......BbbB......', '..BBBBBbbBBBBB..', '.BbbbbbbbbbbbbB.',
    '..BBBBBbbBBBBB..', '......BbbB......', '......BbbB......', '.......bb.......',
    '.....BBbbBB.....', '....BbbbbbbB....', '.....BBBBBB.....', '................',

    '................', '........n.......', '.......n..vv....', '.......nvvv.....',
    '...RRRRnRRRR....', '..RrrrrrrrrrR...', '..RwwrrrrrrrR...', '.RrwrrrrrrrrrR..',
    '.RrrrrrrrrrrrR..', '.RrrrrrrrrrrrR..', '.RrrrrrrrrrrrR..', '..RrrrrrrrrrR...',
    '..RrrrrrrrrrR...', '...RrrrrrrrR....', '....RRR..RRR....', '................',

    '................', '................', '.......w........', '......www.......',
    '.....wwdw.......', '....dwdddd..w...', '...ddddddd.www..', '...dddddddwwddd.',
    '..ddddddddddddd.', '..dddgddddddddd.', '.ddddddddgddddd.', '.dddgdddddddddd.',
    'dddddddddddgdddd', 'vvvvvvvvvvvvvvvv', 'VVVVVVVVVVVVVVVV', '................',

    '................', '......vvvv......', '....vvvvvvvv....', '...vvvvvvVvvv...',
    '..vvvVvvvvvvvv..', '..vvvvvvvvVvvv..', '..vvvvvVvvvvvv..', '...vvvvvvvvvv...',
    '....vvvvvvvv....', '......nnnn......', '......nnnn......', '......nnnn......',
    '......nnnn......', '...VVVVVVVVVV...', '................', '................');

  ZCol : Array[0..NZONE - 1] Of LongInt = (cVert, cLime, cJaune, cOrange, cRouge, cBordeaux, cViolet);
  ZFg : Array[0..NZONE - 1] Of LongInt = (cBlanc, cNoir, cNoir, cNoir, cBlanc, cBlanc, cBlanc);

  { cadran (coordonnees locales) }
  DX0 = 200; DY0 = 24; DWW = 238; DHH = 238; DCX = 119; DCY = 122;
  DRF = 112;                       { rayon de la face }
  DRO = 98; DRI = 84;              { anneau colore }
  DLMIN = -2.0; DLMAX = 7.0;       { log10 des bornes (uSv/h) }
  DAMAX = 120.0;                   { demi-angle (degres) }

  { fenetre de l'echelle des dangers (Aide) }
  SWW = 616; SHH = 412;

Var
  Fb : Array[0..IW * IH - 1] Of Byte;
  Sb : Array[0..SWW * SHH - 1] Of Byte;
  DialBg : Array[0..DWW * DHH - 1] Of Byte;
  Bmi, BmiS : Array[0..16 + 256 * 4 - 1] Of Byte;
  PalRgb : Array[0..255] Of LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  CliH : LongInt;
  CurP : PBytes;                   { image cible }
  CW, CHh : LongInt;

Procedure Target(P : PBytes; W, H : LongInt);
Begin
  CurP := P; CW := W; CHh := H;
End;

Procedure SetPal(I, Rgb : LongInt);
Begin
  PalRgb[I] := Rgb;
  Bmi[16 + I * 4] := Rgb And 255;
  Bmi[17 + I * 4] := (Rgb Shr 8) And 255;
  Bmi[18 + I * 4] := (Rgb Shr 16) And 255;
End;

Procedure InitImage;
Var K, J : LongInt; Inf : Array[0..15] Of Byte; P : PBytes;
Begin
  FillChar(Bmi, SizeOf(Bmi), 0);
  WrL(LongInt(@Bmi), 16); WrL(LongInt(@Bmi) + 4, IW); WrL(LongInt(@Bmi) + 8, IH);
  WrW(LongInt(@Bmi) + 12, 1); WrW(LongInt(@Bmi) + 14, 8);
  SetPal(cGris, $CCCCCC); SetPal(cBlanc, $FFFFFF); SetPal(cNoir, $000000); SetPal(cGrisF, $7C7C7C);
  SetPal(cMarine, $000080); SetPal(cBleu, $2060FF); SetPal(cVert, $00A000); SetPal(cJaune, $FFE800);
  SetPal(cOrange, $FF8000); SetPal(cRouge, $E00000); SetPal(cRougeC, $FF4040); SetPal(cVertC, $40FF40);
  SetPal(cLcd, $50FF50); SetPal(cLcdDim, $002400); SetPal(cCyan, $60E0FF); SetPal(cBrun, $804000);
  SetPal(cViolet, $7000A0); SetPal(cRose, $FF60FF); SetPal(cVertF, $006000); SetPal(cBleuM, $A0C8FF);
  SetPal(cGrisC, $E8E8E8); SetPal(cRougeF, $900000); SetPal(cGrisL, $B8B8B8); SetPal(cGrisLcd, $303030);
  SetPal(cLime, $A8E000); SetPal(cJauneF, $C8A000); SetPal(cBordeaux, $B0004C);
  SetPal(cPale0, $D8F2D8); SetPal(cPale0 + 1, $EAF6C8); SetPal(cPale0 + 2, $FFF8C0); SetPal(cPale0 + 3, $FFE4C4);
  SetPal(cPale0 + 4, $FFCCCC); SetPal(cPale0 + 5, $F4C4DC); SetPal(cPale0 + 6, $E4CCF4);
  SetPal(cCreme, $FAF6EA); SetPal(cAmbre, $FFB000); SetPal(cPeau, $FFC8A0); SetPal(cBleuF, $1840A0);
  SetPal(cGrisM, $A0A0A0);
  Move(Bmi, BmiS, SizeOf(Bmi));
  WrL(LongInt(@BmiS) + 4, SWW); WrL(LongInt(@BmiS) + 8, SHH);
  FillChar(Fb, SizeOf(Fb), cGris);
  FillChar(Sb, SizeOf(Sb), cGris);
  Target(PBytes(@Fb), IW, IH);
  { police 8 x 16 du VGA (VIOCALLS) }
  FontH := 0;
  FillChar(Font, SizeOf(Font), 0);
  For K := 0 To 15 Do Inf[K] := 0;
  WrW(LongInt(@Inf), 14); WrW(LongInt(@Inf) + 2, 1);
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  P := Pointer(RdL(LongInt(@Inf) + 8));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  FontH := K;
  For J := 0 To 256 * FontH - 1 Do Font[J] := P^[J];
End;

{ rectangle plein, X2 et Y2 exclus, Y vers le bas }
Procedure Fill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > CW Then X2 := CW;
  If Y2 > CHh Then Y2 := CHh;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(CurP^[(CHh - 1 - Y) * CW + X1], X2 - X1, C);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < CW) And (Y >= 0) And (Y < CHh) Then CurP^[(CHh - 1 - Y) * CW + X] := C;
End;

Function GetPix(X, Y : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < CW) And (Y >= 0) And (Y < CHh) Then GetPix := CurP^[(CHh - 1 - Y) * CW + X]
  Else GetPix := 0;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Fill(X1, Y, X2 + 1, Y + 1, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Fill(X, Y1, X + 1, Y2 + 1, C);
End;

{ segment (Bresenham) }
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
    If (X1 = X2) And (Y1 = Y2) Then Break;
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

Procedure Disc(Cx, Cy, R, C : LongInt);
Var Y, X : LongInt;
Begin
  For Y := -R To R Do
  Begin
    X := 0;
    While (X + 1) * (X + 1) + Y * Y <= R * R + R Do Inc(X);
    HLine(Cx - X, Cx + X, Cy + Y, C);
  End;
End;

{ relief : enfonce (Sunken) ou en saillie ; bornes incluses }
Procedure Bevel(X1, Y1, X2, Y2 : LongInt; Sunken : Boolean);
Var A, B : LongInt;
Begin
  If Sunken Then
  Begin
    A := cGrisF; B := cBlanc;
  End
  Else
  Begin
    A := cBlanc; B := cGrisF;
  End;
  HLine(X1, X2, Y1, A); VLine(X1, Y1, Y2, A);
  HLine(X1, X2, Y2, B); VLine(X2, Y1, Y2, B);
End;

{ un caractere de la police 8 x 16 ; Bg < 0 : fond transparent }
Procedure DrawCh(X, Y, Ch, Fg, Bg : LongInt);
Var R, Cc, Bits, Ad : LongInt;
Begin
  If FontH = 0 Then Exit;
  For R := 0 To FontH - 1 Do
  Begin
    Bits := Font[Ch * FontH + R];
    For Cc := 0 To 7 Do
    Begin
      If (Bits And ($80 Shr Cc)) <> 0 Then Ad := Fg Else Ad := Bg;
      If Ad >= 0 Then Pix(X + Cc, Y + R, Ad);
    End;
  End;
End;

{ police 8 x 16 en double (16 x 32) }
Procedure DrawCh2(X, Y, Ch, Fg : LongInt);
Var R, Cc, Bits : LongInt;
Begin
  If FontH = 0 Then Exit;
  For R := 0 To FontH - 1 Do
  Begin
    Bits := Font[Ch * FontH + R];
    For Cc := 0 To 7 Do
      If (Bits And ($80 Shr Cc)) <> 0 Then Fill(X + Cc * 2, Y + R * 2, X + Cc * 2 + 2, Y + R * 2 + 2, Fg);
  End;
End;

{ petite police 5 x 7 (cellule 6 x 8) : minuscules ramenees aux majuscules }
Procedure DrawSm(X, Y, Ch, Fg, Bg : LongInt);
{ minuscules des prefixes SI (le jeu 5 x 7 n'a que des majuscules) :
  #230 micro, #1 m (milli), #2 n (nano), #3 k (kilo) }
Const MuGl : Array[0..27] Of Byte = (0, $11, $11, $11, $13, $1D, $10,
                                     0, 0, $1A, $15, $15, $15, $15,
                                     0, 0, $16, $19, $11, $11, $11,
                                     $10, $10, $12, $14, $18, $14, $12);
Var R, Cc, Bits, Ad, Mu : LongInt;
Begin
  Mu := -1;
  If Ch = 230 Then Mu := 0
  Else If (Ch >= 1) And (Ch <= 3) Then Mu := Ch;
  Ch := AscC(Ch);
  If (Ch >= 97) And (Ch <= 122) Then Ch := Ch - 32;
  If (Ch < 32) Or (Ch > 95) Then Ch := 32;
  For R := 0 To 7 Do
  Begin
    If R < 7 Then Bits := Sm57[(Ch - 32) * 7 + R] Else Bits := 0;
    If (Mu >= 0) And (R < 7) Then Bits := MuGl[Mu * 7 + R];
    For Cc := 0 To 5 Do
    Begin
      If (Cc < 5) And ((Bits And ($10 Shr Cc)) <> 0) Then Ad := Fg Else Ad := Bg;
      If Ad >= 0 Then Pix(X + Cc, Y + R, Ad);
    End;
  End;
End;

Procedure Txt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do DrawCh(X + (K - 1) * 8, Y, Ord(S[K]), Fg, Bg);
End;

Procedure TxtR(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  Txt(X - Length(S) * 8, Y, S, Fg, Bg);
End;

Procedure TxtC(Xc, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  Txt(Xc - Length(S) * 4, Y, S, Fg, Bg);
End;

Procedure Txt2C(Xc, Y : LongInt; S : String; Fg : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do DrawCh2(Xc - Length(S) * 8 + (K - 1) * 16, Y, Ord(S[K]), Fg);
End;

Procedure TxtS(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do DrawSm(X + (K - 1) * 6, Y, Ord(S[K]), Fg, Bg);
End;

Procedure TxtSR(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtS(X - Length(S) * 6, Y, S, Fg, Bg);
End;

Procedure TxtSC(Xc, Y : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TxtS(Xc - Length(S) * 3, Y, S, Fg, Bg);
End;

{ cadre de groupe grave (OS/2) avec son titre }
Procedure Group(X1, Y1, X2, Y2 : LongInt; T : String);
Begin
  HLine(X1, X2 - 1, Y1, cGrisF); VLine(X1, Y1, Y2 - 1, cGrisF);
  HLine(X1, X2 - 1, Y2 - 1, cGrisF); VLine(X2 - 1, Y1, Y2 - 1, cGrisF);
  HLine(X1 + 1, X2, Y1 + 1, cBlanc); VLine(X1 + 1, Y1 + 1, Y2, cBlanc);
  HLine(X1, X2, Y2, cBlanc); VLine(X2, Y1, Y2, cBlanc);
  If T <> '' Then
  Begin
    Fill(X1 + 6, Y1 - 8, X1 + 10 + Length(T) * 8, Y1 + 8, cGris);
    Txt(X1 + 8, Y1 - 8, T, cMarine, -1);
  End;
End;

{ chiffre a sept segments (bits 0 a 6 : a b c d e f g) }
Const
  SegMask : Array[0..11] Of LongInt = (63, 6, 91, 79, 102, 109, 125, 7, 127, 111, 64, 0);

Procedure Seg7(X, Y, W, H, T, M, COn, COff : LongInt);
Var Hm, C : LongInt;
Begin
  Hm := Y + H Div 2;
  If (M And 1) <> 0 Then C := COn Else C := COff;
  Fill(X + T + 1, Y, X + W - T - 1, Y + T, C);
  If (M And 2) <> 0 Then C := COn Else C := COff;
  Fill(X + W - T, Y + T + 1, X + W, Hm - 1, C);
  If (M And 4) <> 0 Then C := COn Else C := COff;
  Fill(X + W - T, Hm + 1, X + W, Y + H - T - 1, C);
  If (M And 8) <> 0 Then C := COn Else C := COff;
  Fill(X + T + 1, Y + H - T, X + W - T - 1, Y + H, C);
  If (M And 16) <> 0 Then C := COn Else C := COff;
  Fill(X, Hm + 1, X + T, Y + H - T - 1, C);
  If (M And 32) <> 0 Then C := COn Else C := COff;
  Fill(X, Y + T + 1, X + T, Hm - 1, C);
  If (M And 64) <> 0 Then C := COn Else C := COff;
  Fill(X + T + 1, Hm - T Div 2, X + W - T - 1, Hm - T Div 2 + T, C);
End;

{ nombre a sept segments aligne a droite sur Xr ; rend la largeur }
Function SegNum(Xr, Y : LongInt; S : String; W, H, T, COn, COff : LongInt) : LongInt;
Var K, X, M : LongInt;
Begin
  X := Xr;
  For K := Length(S) DownTo 1 Do
  Begin
    If S[K] = ',' Then
    Begin
      X := X - 8;
      Fill(X + 1, Y + H - T, X + 1 + T, Y + H, COn);
    End
    Else If S[K] = ' ' Then X := X - W Div 2
    Else
    Begin
      X := X - W - 4;
      If (S[K] >= '0') And (S[K] <= '9') Then M := SegMask[Ord(S[K]) - 48]
      Else If S[K] = '-' Then M := SegMask[10]
      Else M := 0;
      Seg7(X, Y, W, H, T, M, COn, COff);
    End;
  End;
  SegNum := Xr - X;
End;

{ dessin 16 x 16 N en (X, Y) }
Procedure DrawIcon(N, X, Y : LongInt);
Var R, Cc, C : LongInt; S : String[16];
Begin
  For R := 0 To 15 Do
  Begin
    S := Ico[N * 16 + R];
    For Cc := 1 To Length(S) Do
    Begin
      Case S[Cc] Of
        'k' : C := cNoir;
        'w' : C := cBlanc;
        'g' : C := cGrisL;
        'd' : C := cGrisF;
        'y' : C := cJaune;
        'r' : C := cRougeC;
        'R' : C := cRougeF;
        'o' : C := cOrange;
        'v' : C := cVert;
        'V' : C := cVertF;
        'b' : C := cBleu;
        'B' : C := cMarine;
        'n' : C := cBrun;
        'p' : C := cPeau;
        'c' : C := cCyan;
      Else
        C := -1;
      End;
      If C >= 0 Then Pix(X + Cc - 1, Y + R, C);
    End;
  End;
End;

{ ==================================================================== }
{ Cadran                                                                }
{ ==================================================================== }

Function Atan2D(Y, X : Double) : Double;
Var A : Double;
Begin
  If Abs(X) < 1.0E-9 Then
  Begin
    If Y > 0 Then A := 90.0 Else A := -90.0;
  End
  Else
  Begin
    A := ArcTan(Y / X) * 57.29577951308232;
    If X < 0 Then
    Begin
      If Y >= 0 Then A := A + 180.0 Else A := A - 180.0;
    End;
  End;
  Atan2D := A;
End;

{ angle (degres, 0 en haut, sens horaire) d'un log10 de debit }
Function AngOf(L : Double) : Double;
Begin
  If L < DLMIN Then L := DLMIN;
  If L > DLMAX Then L := DLMAX;
  AngOf := -DAMAX + (L - DLMIN) * 2.0 * DAMAX / (DLMAX - DLMIN);
End;

Procedure PolarPt(A, R : Double; Var X, Y : LongInt);
Var Rd : Double;
Begin
  Rd := A * 0.017453292519943295;
  X := DX0 + DCX + RoundS(R * Sin(Rd));
  Y := DY0 + DCY - RoundS(R * Cos(Rd));
End;

Procedure ThickLine(X1, Y1, X2, Y2, C : LongInt);
Begin
  Line(X1, Y1, X2, Y2, C);
  Line(X1 + 1, Y1, X2 + 1, Y2, C);
  Line(X1, Y1 + 1, X2, Y2 + 1, C);
End;

{ fond du cadran, calcule une fois : face, anneau des zones, graduations }
Procedure BuildDial;
Const
  Lab : Array[0..9] Of String[5] = ('0,01', '0,1', '1', '10', '100', '1', '10', '100', '1', '10');
Var X, Y, R2, C, K, J, Px, Py, Qx, Qy, Zn : LongInt; A, L : Double;
Begin
  Target(PBytes(@Fb), IW, IH);
  Fill(DX0, DY0, DX0 + DWW, DY0 + DHH, cGris);
  { face : disque creme, bord en relief }
  For Y := -DRF - 3 To DRF + 3 Do
    For X := -DRF - 3 To DRF + 3 Do
    Begin
      R2 := X * X + Y * Y;
      If R2 <= (DRF + 3) * (DRF + 3) Then
      Begin
        If R2 <= DRF * DRF Then C := cCreme
        Else If R2 <= (DRF + 1) * (DRF + 1) Then C := cNoir
        Else If (X + Y) < 0 Then C := cBlanc
        Else C := cGrisF;
        If (R2 > DRF * DRF) And (R2 <= (DRF + 1) * (DRF + 1)) Then C := cGrisLcd;
        If R2 <= DRF * DRF Then
        Begin
          { anneau colore des zones }
          If (R2 >= DRI * DRI) And (R2 <= DRO * DRO) Then
          Begin
            A := Atan2D(X, -Y);
            If (A >= -DAMAX) And (A <= DAMAX) Then
            Begin
              L := DLMIN + (A + DAMAX) * (DLMAX - DLMIN) / (2.0 * DAMAX);
              C := ZCol[ZoneOf(Pow10(L))];
            End;
          End;
        End;
        Pix(DX0 + DCX + X, DY0 + DCY + Y, C);
      End;
    End;
  { bords de l'anneau }
  For K := 0 To 360 Do
  Begin
    A := -DAMAX + K * 2.0 * DAMAX / 360.0;
    PolarPt(A, DRO + 0.5, Px, Py); Pix(Px, Py, cNoir);
    PolarPt(A, DRI - 0.5, Px, Py); Pix(Px, Py, cNoir);
  End;
  { graduations : decades (traits longs et etiquettes), 2 et 5 (courts) }
  For K := 0 To 9 Do
  Begin
    A := AngOf(DLMIN + K);
    PolarPt(A, DRO, Px, Py); PolarPt(A, DRI - 9, Qx, Qy);
    ThickLine(Px, Py, Qx, Qy, cNoir);
    PolarPt(A, DRI - 20, Px, Py);
    If K <= 4 Then C := cNoir Else If K <= 7 Then C := cRougeF Else C := cViolet;
    TxtSC(Px + 1, Py - 3, Lab[K], C, -1);
    If K < 9 Then
      For J := 1 To 2 Do
      Begin
        If J = 1 Then L := DLMIN + K + 0.30103 Else L := DLMIN + K + 0.69897;
        A := AngOf(L);
        PolarPt(A, DRI, Px, Py); PolarPt(A, DRI - 5, Qx, Qy);
        Line(Px, Py, Qx, Qy, cNoir);
      End;
  End;
  { unites des secteurs }
  PolarPt(AngOf(0.5), 44, Px, Py); TxtC(Px, Py - 8, #230'Sv/h', cNoir, -1);
  PolarPt(AngOf(4.0), 42, Px, Py); TxtC(Px, Py - 8, 'mSv/h', cRougeF, -1);
  PolarPt(AngOf(6.4), 52, Px, Py); TxtC(Px, Py - 8, 'Sv/h', cViolet, -1);
  Zn := 0;
  For Y := 0 To DHH - 1 Do
    For X := 0 To DWW - 1 Do
    Begin
      DialBg[Zn] := GetPix(DX0 + X, DY0 + Y);
      Inc(Zn);
    End;
End;

Procedure DrawDial;
Var Y, Px, Py, Qx, Qy, Zn, C, K : LongInt; A, U : Double; S, Un : String; V : Double;
Begin
  { fond calcule }
  For Y := 0 To DHH - 1 Do Move(DialBg[Y * DWW], Fb[(IH - 1 - (DY0 + Y)) * IW + DX0], DWW);
  { seuil d'alarme (trait bleu) et maximum (triangle rouge) }
  If AlarmRate > 0 Then
  Begin
    A := AngOf(Log10P(AlarmRate));
    PolarPt(A, DRO + 1, Px, Py); PolarPt(A, DRO + 9, Qx, Qy);
    ThickLine(Px, Py, Qx, Qy, cBleuF);
  End;
  If HaveData And (MaxCpm > 0) Then
  Begin
    A := AngOf(Log10P(UsvOf(MaxCpm)));
    For K := 0 To 6 Do
    Begin
      PolarPt(A - K * 0.5, DRO + 1 + K, Px, Py); PolarPt(A + K * 0.5, DRO + 1 + K, Qx, Qy);
      Line(Px, Py, Qx, Qy, cRouge);
    End;
  End;
  { valeur et niveau sous l'axe }
  If HaveData Then
  Begin
    U := UsvOf(CurCpm);
    Zn := ZoneOf(U);
    SplitRate(U, V, Un);
    If UnitSel = 3 Then S := IStrK(RoundS(V)) Else S := FmtSig(V);
    TxtC(DX0 + DCX, DY0 + DCY + 38, S + ' ' + Un, cNoir, -1);
    S := ZNameM[Zn];
    Fill(DX0 + DCX - Length(S) * 4 - 6, DY0 + DCY + 58, DX0 + DCX + Length(S) * 4 + 6, DY0 + DCY + 76, ZCol[Zn]);
    Bevel(DX0 + DCX - Length(S) * 4 - 6, DY0 + DCY + 58, DX0 + DCX + Length(S) * 4 + 5, DY0 + DCY + 75, False);
    TxtC(DX0 + DCX, DY0 + DCY + 59, S, ZFg[Zn], -1);
  End
  Else TxtC(DX0 + DCX, DY0 + DCY + 38, 'aucune mesure', cGrisF, -1);
  { aiguille }
  A := AngOf(NeedleL);
  PolarPt(A, DRO - 4, Px, Py); PolarPt(A + 180.0, 16, Qx, Qy);
  If HaveData Then C := cRougeF Else C := cGrisF;
  ThickLine(Qx, Qy, Px, Py, C);
  Line(Qx + 1, Qy + 1, Px + 1, Py + 1, cNoir);
  Disc(DX0 + DCX, DY0 + DCY, 8, cGrisLcd);
  Disc(DX0 + DCX, DY0 + DCY, 5, cGrisF);
  Disc(DX0 + DCX - 1, DY0 + DCY - 1, 2, cGrisL);
End;

{ ==================================================================== }
{ Panneaux de la fenetre principale                                     }
{ ==================================================================== }

Function SrcTag : String;
Begin
  If DemoOn Then SrcTag := 'D'#144'MO'
  Else If (CmState = ST_ON) Or (CmState = ST_LOST) Then
  Begin
    If DvTr = TR_USB Then SrcTag := 'USB' Else SrcTag := Copy(DvPort, 1, 4);
  End
  Else SrcTag := '';
End;

Function DemoName : String;
Begin
  Case DemoSc Of
    1 : DemoName := 'source qui s''approche';
    2 : DemoName := 'incident grave';
  Else
    DemoName := 'fond naturel';
  End;
End;

Procedure DrawHeader;
Var S : String; X : LongInt;
Begin
  Fill(0, 0, IW, 23, cGris);
  Bevel(2, 2, 629, 21, True);
  Fill(3, 3, 629, 21, cBlanc);
  If DemoOn Then S := 'D'#130'monstration : ' + DemoName + ' (appareil simul'#130', facteur ' + FmtR(Factor, 1) + ')'
  Else If (CmState = ST_ON) Or (CmState = ST_LOST) Then
  Begin
    S := DvVer + ' - ' + DvPort + ', ' + IStrK(DvBaud) + ' bauds';
    If DvSerial <> '' Then S := S + ' - n'#248' ' + DvSerial;
  End
  Else If CmState = ST_SEARCH Then S := CmMsg
  Else S := 'Aucun appareil : Appareil -> Connexion ou D'#130'tecter (F5)';
  X := 616;
  If AlarmOn Then X := 520;
  If RecOn Then X := X - 52;
  Txt(8, 4, Cut(S, (X - 12) Div 8), cMarine, -1);
  X := 626;
  If AlarmOn Then
  Begin
    If (Blink And 1 = 0) Or Not AlarmBlink Or AlarmAck Then
    Begin
      Fill(X - 92, 4, X, 20, cRouge);
      TxtC(X - 46, 4, 'ALARME', cJaune, -1);
    End
    Else
    Begin
      Fill(X - 92, 4, X, 20, cJaune);
      TxtC(X - 46, 4, 'ALARME', cRouge, -1);
    End;
    X := X - 98;
  End;
  If RecOn Then
  Begin
    Disc(X - 40, 12, 5, cRouge);
    Txt(X - 32, 4, 'ENR', cRouge, -1);
  End;
End;

{ ligne de l'echelle de gauche : debit le plus proche par en dessous }
Function RefRow(U : Double) : LongInt;
Var I : LongInt;
Begin
  RefRow := NREF - 1;
  For I := 0 To NREF - 1 Do
    If Not (U < RefV[I]) Then
    Begin
      RefRow := I;
      Exit;
    End;
End;

Function RefY(I : LongInt) : LongInt;
Begin
  RefY := 42 + I * 32;
End;

Procedure DrawLadder;
Var I, Y, Bg, Cur, M : LongInt; U, L, F : Double;
Begin
  Fill(0, 23, 199, 401, cGris);
  Group(2, 32, 196, 398, #144'chelle des dangers');
  If HaveData Then Cur := RefRow(UsvOf(CurCpm)) Else Cur := -1;
  For I := 0 To NREF - 1 Do
  Begin
    Y := RefY(I);
    If I = Cur Then Bg := cJaune Else Bg := cBlanc;
    Fill(8, Y, 194, Y + 32, Bg);
    Fill(8, Y, 13, Y + 32, ZCol[ZoneOf(RefV[I])]);
    HLine(8, 193, Y + 31, cGrisL);
    DrawIcon(RefIco[I], 15, Y + 8);
    Txt(34, Y, RefVal[I], cNoir, -1);
    Txt(34, Y + 15, Cut(RefTxt[I], 20), cMarine, -1);
  End;
  { repere : position exacte entre deux lignes (log) }
  If HaveData Then
  Begin
    U := UsvOf(CurCpm);
    L := Log10P(U);
    If L >= Log10P(RefV[0]) Then M := RefY(0) + 4
    Else If L <= Log10P(RefV[NREF - 1]) Then M := RefY(NREF - 1) + 16 + MinI(14, RoundS((Log10P(RefV[NREF - 1]) - L) * 14.0))
    Else
    Begin
      I := RefRow(U);
      If I < 1 Then I := 1;
      F := (L - Log10P(RefV[I])) / (Log10P(RefV[I - 1]) - Log10P(RefV[I]));
      M := RefY(I) + 16 - RoundS(F * 32.0);
    End;
    For I := 0 To 5 Do VLine(2 + I, M - 5 + I, M + 5 - I, cNoir);
  End;
End;

{ compte court pour l'afficheur : 12 345, 123 k, 14,1 M }
Function CntStr(V : Double) : String;
Begin
  If V >= 99.95E6 Then CntStr := IStrK(RoundS(V / 1.0E6)) + ' M'
  Else If V >= 9.995E6 Then CntStr := FmtR(V / 1.0E6, 1) + ' M'
  Else If V >= 999500.0 Then CntStr := FmtR(V / 1.0E6, 2) + ' M'
  Else If V >= 99950.0 Then CntStr := IStrK(RoundS(V / 1000.0)) + ' k'
  Else CntStr := IStrK(RoundS(V));
End;

Procedure DrawLcd;
Var S, Un, T : String; V, U : Double; W, Zn : LongInt;
Begin
  Fill(440, 23, IW, 99, cGris);
  Bevel(442, 26, 629, 97, True);
  Fill(443, 27, 629, 97, cNoir);
  TxtS(448, 31, 'DEBIT DE DOSE', cVertF, -1);
  T := SrcTag;
  If T <> '' Then
  Begin
    If DemoOn Then TxtSR(624, 31, T, cAmbre, -1) Else TxtSR(624, 31, T, cLcd, -1);
  End;
  If CmState = ST_LOST Then TxtSR(624, 41, 'SANS REPONSE', cRougeC, -1);
  If HaveData Then
  Begin
    U := UsvOf(CurCpm);
    SplitRate(U, V, Un);
    If UnitSel = 3 Then S := IStr(RoundS(V)) Else S := FmtSig(V);
    If Length(S) > 7 Then S := Copy(S, 1, 7);
    Zn := ZoneOf(U);
    W := SegNum(578, 42, S, 18, 32, 4, cLcd, cLcdDim);
    Txt(582, 58, Cut(Un, 6), cLcd, -1);
    Txt(448, 79, 'CPM ' + CntStr(CurCpm), cLcd, -1);
    TxtR(626, 79, 'CPS ' + CntStr(LastCps), cLcd, -1);
  End
  Else
  Begin
    W := SegNum(578, 42, '----', 18, 32, 4, cVertF, cLcdDim);
    Txt(582, 58, UnitName[UnitSel], cLcdDim, -1);
    Txt(448, 79, 'CPM -', cLcdDim, -1);
    TxtR(626, 79, 'CPS -', cLcdDim, -1);
  End;
End;

Procedure DrawLevel;
Var Zn, C, F : LongInt;
Begin
  Fill(440, 99, IW, 157, cGris);
  If Not HaveData Then
  Begin
    Bevel(442, 101, 629, 154, True);
    Fill(443, 102, 629, 154, cGrisC);
    TxtC(536, 112, 'Niveau de danger', cGrisF, -1);
    TxtC(536, 130, 'en attente de mesure', cGrisF, -1);
    Exit;
  End;
  Zn := ZoneOf(UsvOf(CurCpm));
  C := ZCol[Zn]; F := ZFg[Zn];
  Fill(442, 101, 630, 155, C);
  Bevel(442, 101, 629, 154, False);
  If AlarmOn And AlarmBlink And Not AlarmAck And ((Blink And 1) = 1) Then
  Begin
    Fill(442, 101, 630, 104, cJaune); Fill(442, 152, 630, 155, cJaune);
    Fill(442, 101, 445, 155, cJaune); Fill(627, 101, 630, 155, cJaune);
  End;
  TxtC(536, 103, ZNameM[Zn], F, -1);
  HLine(470, 602, 120, F);
  TxtC(536, 122, ZAdv1[Zn], F, -1);
  TxtC(536, 137, ZAdv2[Zn], F, -1);
End;

Procedure MRow(R : LongInt; L, V : String);
Var Y : LongInt;
Begin
  Y := 170 + R * 15;
  TxtS(449, Y + 5, L, cGrisLcd, -1);
  TxtR(626, Y, V, cMarine, -1);
End;

Procedure DrawMeasures;
Var S : String;
Begin
  Fill(440, 157, IW, 266, cGris);
  Group(442, 164, 629, 262, 'Mesures');
  If Not HaveData Then
  Begin
    MRow(0, 'MOY. 1 MIN', '-'); MRow(1, 'MOY. 10 MIN', '-'); MRow(2, 'MOY. 1 H', '-');
    MRow(3, 'MAXIMUM', '-'); MRow(4, 'DOSE', '-'); MRow(5, 'DUREE', '-');
    Exit;
  End;
  MRow(0, 'MOY. 1 MIN', FmtRate(UsvOf(AvgCpm(60))));
  MRow(1, 'MOY. 10 MIN', FmtRate(UsvOf(AvgCpm(600))));
  MRow(2, 'MOY. 1 H', FmtRate(UsvOf(AvgCpm(3600))));
  If MaxCpm > 0 Then MRow(3, 'MAXIMUM', FmtRate(UsvOf(MaxCpm))) Else MRow(3, 'MAXIMUM', '-');
  S := FmtDose(DoseUsv);
  MRow(4, 'DOSE', S);
  MRow(5, 'DUREE', FmtDur(Elapsed));
End;

{ ==================================================================== }
{ Historique (graphe)                                                   }
{ ==================================================================== }

Const
  GX1 = 238; GX2 = 626; GY1 = 282; GY2 = 386;

Var
  GTop, GBot : Double;             { bornes du graphe (log10 ou valeurs), en uSv/h }
  GCol : Array[0..GX2 - GX1] Of Single;   { valeur moyenne par colonne (CPM) }
  GMax : Array[0..GX2 - GX1] Of Single;
  GHas : Array[0..GX2 - GX1] Of Byte;

Function DurSecs : LongInt;
Begin
  Case DurSel Of
    1 : DurSecs := 3600;
    2 : DurSecs := 86400;
  Else
    DurSecs := 300;
  End;
End;

Function DurName : String;
Begin
  Case DurSel Of
    1 : DurName := '1 h';
    2 : DurName := '24 h';
  Else
    DurName := '5 min';
  End;
End;

{ valeurs par colonne : la colonne de droite est la derniere seconde }
Procedure GraphData;
Var W, C, S0, S1, I, N, Idx, Avail : LongInt; T, Mx, V : Double;
Begin
  W := GX2 - GX1 + 1;
  For C := 0 To W - 1 Do
  Begin
    GCol[C] := 0; GMax[C] := 0; GHas[C] := 0;
  End;
  If DurSel = 2 Then Avail := MinN Else Avail := SecN;
  For C := 0 To W - 1 Do
  Begin
    { intervalle de la colonne en unites (secondes, ou minutes pour 24 h) }
    If DurSel = 2 Then
    Begin
      S0 := (1440 * (W - 1 - C)) Div W; S1 := (1440 * (W - C)) Div W;
    End
    Else
    Begin
      S0 := (DurSecs * (W - 1 - C)) Div W; S1 := (DurSecs * (W - C)) Div W;
    End;
    If S1 <= S0 Then S1 := S0 + 1;
    T := 0; Mx := 0; N := 0;
    For I := S0 To S1 - 1 Do
      If I < Avail Then
      Begin
        If DurSel = 2 Then
        Begin
          Idx := (MinHead - 1 - I + 2 * HMIN) Mod HMIN;
          V := MinCpm[Idx];
          If MinMx[Idx] > Mx Then Mx := MinMx[Idx];
        End
        Else
        Begin
          Idx := (SecHead - 1 - I + 2 * HSEC) Mod HSEC;
          V := SecCpm[Idx];
          If V > Mx Then Mx := V;
        End;
        T := T + V;
        Inc(N);
      End;
    If N > 0 Then
    Begin
      GCol[C] := T / N; GMax[C] := Mx; GHas[C] := 1;
    End;
  End;
End;

{ ordonnee d'une valeur en uSv/h }
Function GYOf(U : Double) : LongInt;
Var F : Double;
Begin
  If ScaleLin = 1 Then
  Begin
    If GTop > 0 Then F := U / GTop Else F := 0;
  End
  Else F := (Log10P(U) - GBot) / (GTop - GBot);
  If F < 0 Then F := 0;
  If F > 1 Then F := 1;
  GYOf := GY2 - RoundS(F * (GY2 - GY1));
End;

{ valeur (uSv/h) d'une ordonnee }
Function GValOf(Y : LongInt) : Double;
Var F : Double;
Begin
  F := (GY2 - Y) / (GY2 - GY1);
  If ScaleLin = 1 Then GValOf := F * GTop Else GValOf := Pow10(GBot + F * (GTop - GBot));
End;

{ pas "rond" pour l'echelle lineaire }
Function NiceStep(V : Double) : Double;
Var P, M : Double;
Begin
  P := Pow10(Int(Log10P(V)));
  M := V / P;
  If M <= 1.0 Then NiceStep := P
  Else If M <= 2.0 Then NiceStep := 2.0 * P
  Else If M <= 5.0 Then NiceStep := 5.0 * P
  Else NiceStep := 10.0 * P;
End;

{ zeros inutiles apres la virgule : 0,0100 -> 0,01 ; 1,00 -> 1 }
Function TrimZ(S : String) : String;
Begin
  If Pos(',', S) > 0 Then
  Begin
    While (Length(S) > 1) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
    If S[Length(S)] = ',' Then Delete(S, Length(S), 1);
  End;
  TrimZ := S;
End;

Var
  AxDiv : Double;                  { diviseur de l'axe (uSv/h -> unite affichee) }
  AxUnit : String[8];
  AxShift : LongInt;               { decades retirees par l'unite (3 : milli, 6 : unite) }

{ unite de l'axe choisie d'apres le haut du graphe }
Procedure AxisSetup(Top : Double);
Begin
  AxShift := 0; AxDiv := 1.0;
  Case UnitSel Of
    2 :
      Begin
        AxDiv := 10.0; AxUnit := 'mR/h'; AxShift := 1;
        If Top > 10000.0 Then
        Begin
          AxDiv := 10000.0; AxUnit := 'R/h'; AxShift := 4;
        End;
      End;
    3 :
      Begin
        AxDiv := 1.0 / Factor; AxUnit := 'CPM';
      End;
  Else
    Begin
      AxUnit := UnitName[UnitSel];
      If Top > 1.0E6 Then
      Begin
        AxDiv := 1.0E6; AxShift := 6;
        If UnitSel = 1 Then AxUnit := 'Gy/h' Else AxUnit := 'Sv/h';
      End
      Else If Top > 1000.0 Then
      Begin
        AxDiv := 1000.0; AxShift := 3;
        If UnitSel = 1 Then AxUnit := 'mGy/h' Else AxUnit := 'mSv/h';
      End;
    End;
  End;
End;

{ 10^E ecrit exactement : 0,001  0,1  1  100  10K  1M }
Function DecStr(E : LongInt) : String;
Var S : String; K : LongInt;
Begin
  If E < 0 Then
  Begin
    S := '0,';
    For K := 1 To -E - 1 Do S := S + '0';
    DecStr := S + '1';
  End
  Else If E >= 6 Then DecStr := DecStr(E - 6) + 'M'
  Else If E >= 4 Then DecStr := DecStr(E - 3) + 'K'
  Else
  Begin
    S := '1';
    For K := 1 To E Do S := S + '0';
    DecStr := S;
  End;
End;

{ 10^E avec un prefixe SI : 100n 1u (micro) 10m 1 10k 1M }
Function SiLab(E : LongInt) : String;
Var P, R, K : LongInt; S : String;
Begin
  P := (E + 30) Div 3 - 10;
  R := E - 3 * P;
  S := '1';
  For K := 1 To R Do S := S + '0';
  Case P Of
    -3 : S := S + #2;
    -2 : S := S + #230;
    -1 : S := S + #1;
    0 : ;
    1 : S := S + #3;
    2 : S := S + 'M';
  Else
    S := '1E' + IStr(E);
  End;
  SiLab := S;
End;

Function AxisLab(U : Double) : String;
Var V : Double;
Begin
  V := U / AxDiv;
  If V >= 1.0E6 Then AxisLab := TrimZ(FmtSig(V / 1.0E6)) + 'M'
  Else If V >= 10000.0 Then AxisLab := TrimZ(FmtSig(V / 1000.0)) + 'K'
  Else AxisLab := TrimZ(FmtSig(V));
End;

Procedure DrawGraph;
Var X, Y, C, W, K, Yv, Ym, Zn, N : LongInt; GLo, GHi, U, St, V : Double; T : String; LongLab : Boolean;
Begin
  Fill(199, 266, IW, 401, cGris);
  T := 'Historique (' + DurName;
  If ScaleLin = 1 Then T := T + ', lin'#130'aire)' Else T := T + ', logarithmique)';
  Group(202, 274, 629, 398, T);
  GraphData;
  W := GX2 - GX1 + 1;
  { bornes }
  GLo := 1.0E30; GHi := 0;
  For C := 0 To W - 1 Do
    If GHas[C] <> 0 Then
    Begin
      U := UsvOf(GCol[C]);
      If (U > 0.001) And (U < GLo) Then GLo := U;
      U := UsvOf(GMax[C]);
      If U > GHi Then GHi := U;
    End;
  If GHi <= 0 Then
  Begin
    GLo := 0.05; GHi := 0.5;
  End;
  If ScaleLin = 1 Then
  Begin
    St := NiceStep(MaxR(GHi * 1.15, 0.5) / 4.0);
    GTop := St * 4.0;
    While GTop < GHi * 1.05 Do GTop := GTop + St;
    GBot := 0;
  End
  Else
  Begin
    GBot := Int(Log10P(MinR(GLo, 0.05)) - 0.999);
    If GBot < -2 Then GBot := -2;
    GTop := Int(Log10P(MaxR(GHi * 1.5, 1.0)) + 0.999);
    If GTop - GBot < 2 Then GTop := GBot + 2;
    If GTop - GBot > 9 Then GBot := GTop - 9;
  End;
  If ScaleLin = 1 Then AxisSetup(GTop) Else AxisSetup(Pow10(GTop));
  { bandes des zones en fond }
  For Y := GY1 To GY2 Do
  Begin
    Zn := ZoneOf(GValOf(Y));
    HLine(GX1, GX2, Y, cPale0 + Zn);
  End;
  Bevel(GX1 - 1, GY1 - 1, GX2 + 1, GY2 + 1, True);
  { graduations }
  If ScaleLin = 1 Then
  Begin
    V := 0;
    K := 0;
    While (V <= GTop + St * 0.01) And (K < 12) Do
    Begin
      Y := GYOf(V);
      For X := GX1 To GX2 Do If (X And 3) = 0 Then Pix(X, Y, cGrisL);
      TxtSR(GX1 - 3, Y - 3, AxisLab(V), cNoir, -1);
      V := V + St;
      Inc(K);
    End;
  End
  Else
  Begin
    { libelles decimaux s'ils tiennent en 4 caracteres, sinon prefixes SI
      sur l'unite de base (Sv/h, Gy/h, R/h) }
    LongLab := False;
    If UnitSel <> 3 Then
      For K := RoundS(GBot) To RoundS(GTop) Do
        If Length(DecStr(K - AxShift)) > 4 Then LongLab := True;
    If LongLab Then
    Begin
      If UnitSel = 2 Then
      Begin
        AxShift := 4; AxUnit := 'R/h';
      End
      Else
      Begin
        AxShift := 6;
        If UnitSel = 1 Then AxUnit := 'Gy/h' Else AxUnit := 'Sv/h';
      End;
    End;
    For K := RoundS(GBot) To RoundS(GTop) Do
    Begin
      Y := GYOf(Pow10(K));
      For X := GX1 To GX2 Do If (X And 3) = 0 Then Pix(X, Y, cGrisM);
      If (RoundS(GTop - GBot) <= 6) Or (((RoundS(GTop) - K) Mod 2) = 0) Then
      Begin
        If UnitSel = 3 Then TxtSR(GX1 - 3, Y - 3, AxisLab(Pow10(K)), cNoir, -1)
        Else If LongLab Then TxtSR(GX1 - 3, Y - 3, SiLab(K - AxShift), cNoir, -1)
        Else TxtSR(GX1 - 3, Y - 3, DecStr(K - AxShift), cNoir, -1);
      End;
    End;
  End;
  { reperes de temps }
  For K := 0 To 5 Do
  Begin
    X := GX1 + RoundS(K * (W - 1) / 5.0);
    For Y := GY1 To GY2 Do If (Y And 3) = 0 Then Pix(X, Y, cGrisL);
    Case DurSel Of
      1 : T := '-' + IStr(60 - K * 12) + ' MIN';
      2 : T := '-' + IStr(24 - K * 24 Div 5) + ' H';
    Else
      T := '-' + IStr(300 - K * 60) + ' S';
    End;
    If K = 5 Then T := 'MAINTENANT';
    If K = 0 Then TxtS(X, GY2 + 3, T, cNoir, -1)
    Else If K = 5 Then TxtSR(X + 1, GY2 + 3, T, cNoir, -1)
    Else TxtSC(X, GY2 + 3, T, cNoir, -1);
  End;
  { donnees : colonnes dans la couleur de leur zone, trait du maximum }
  N := 0;
  For C := 0 To W - 1 Do
    If GHas[C] <> 0 Then
    Begin
      Inc(N);
      X := GX1 + C;
      U := UsvOf(GCol[C]);
      Yv := GYOf(U);
      Zn := ZoneOf(U);
      VLine(X, Yv, GY2, ZCol[Zn]);
      Pix(X, Yv, cNoir);
      Ym := GYOf(UsvOf(GMax[C]));
      If Ym < Yv Then Pix(X, Ym, cGrisLcd);
    End;
  If N = 0 Then TxtC((GX1 + GX2) Div 2, (GY1 + GY2) Div 2 - 8, 'pas encore de mesure', cGrisF, -1);
  { seuil d'alarme en tirets }
  If AlarmRate > 0 Then
  Begin
    Y := GYOf(AlarmRate);
    If (Y > GY1) And (Y < GY2) Then
      For X := GX1 To GX2 Do If ((X Div 4) And 1) = 0 Then Pix(X, Y, cRouge);
  End;
  { unite en haut a gauche }
  TxtS(GX1 + 3, GY1 + 2, AxUnit, cGrisLcd, -1);
End;

Procedure DrawStatus;
Var S : String;
Begin
  Fill(0, 401, IW, IH, cGris);
  Bevel(1, 402, 630, 419, True);
  S := StatusS;
  Txt(6, 403, Cut(S, 77), cNoir, -1);
End;

Procedure RenderAll;
Begin
  Target(PBytes(@Fb), IW, IH);
  DrawHeader;
  DrawLadder;
  Fill(199, 23, 440, 266, cGris);
  DrawDial;
  DrawLcd;
  DrawLevel;
  DrawMeasures;
  DrawGraph;
  DrawStatus;
End;

{ recopie d'une partie de l'image (X2, Y2 exclus) dans la fenetre }
Procedure Blit(H, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  P[0] := X1; P[1] := CliH - Y2; P[2] := X2; P[3] := CliH - Y1;
  P[4] := X1; P[5] := IH - Y2; P[6] := X2; P[7] := IH - Y1;
  Dummy := GpiDrawBits(H, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ ==================================================================== }
{ Fenetre de l'echelle des dangers (Aide)                               }
{ ==================================================================== }

Const
  ZEx1 : Array[0..NZONE - 1] Of String[30] = (
    'Fond naturel 0,05 '#133' 0,3', 'Granite, montagne, vieux', 'Avion en croisi'#138're 2 '#133' 5',
    '1 mSv (limite du public)', 'AIEA OIL2 : 100 '#230'Sv/h', 'AIEA OIL1 : 1 mSv/h', '1 Sv (mal des rayons)');
  ZEx2 : Array[0..NZONE - 1] Of String[30] = (
    'selon le sol (UNSCEAR)', 'cadrans au radium', 'AIEA OIL3 : 1 '#230'Sv/h', 'en 10 '#133' 100 heures',
    '(relogement)', '('#130'vacuation)', 'en moins de 10 heures');

Procedure RenderScale;
Var Zn, Y : LongInt;
Begin
  Target(PBytes(@Sb), SWW, SHH);
  Fill(0, 0, SWW, SHH, cGris);
  Txt(10, 5, 'Zones du d'#130'bit de dose ambiant (rayonnement gamma, '#133' 1 m du sol)', cMarine, -1);
  Fill(8, 26, SWW - 8, 44, cMarine);
  Txt(14, 27, 'D'#130'bit', cBlanc, -1);
  Txt(172, 27, 'Niveau et conduite', cBlanc, -1);
  Txt(374, 27, 'Rep'#138'res', cBlanc, -1);
  For Zn := 0 To NZONE - 1 Do
  Begin
    Y := 46 + Zn * 46;
    Fill(8, Y, SWW - 8, Y + 45, cBlanc);
    Fill(8, Y, 166, Y + 45, ZCol[Zn]);
    Txt(12, Y + 14, ZRange[Zn], ZFg[Zn], -1);
    Txt(172, Y, ZNameM[Zn], cNoir, -1);
    Txt(172, Y + 14, ZAdv1[Zn], cMarine, -1);
    Txt(172, Y + 28, ZAdv2[Zn], cMarine, -1);
    Txt(374, Y + 6, ZEx1[Zn], cNoir, -1);
    Txt(374, Y + 22, ZEx2[Zn], cNoir, -1);
    HLine(8, SWW - 9, Y + 45, cGrisL);
  End;
  Bevel(7, 25, SWW - 8, 46 + NZONE * 46, True);
  Y := 46 + NZONE * 46 + 6;
  Txt(10, Y, 'Doses (CIPR 103) : public 1 mSv/an, travailleur 20 mSv/an ; DL50 3 '#133' 5 Sv.', cGrisLcd, -1);
  Txt(10, Y + 16, '1 mR/h = 10 '#230'Sv/h ; '#230'Gy/h = '#230'Sv/h (gamma) ; facteur : CPM par '#230'Sv/h.', cGrisLcd, -1);
  Target(PBytes(@Fb), IW, IH);
End;

{ ==================================================================== }
{ Fichiers : lignes, reglages, enregistrement CSV, export BMP           }
{ ==================================================================== }

Procedure WLine(H : LongInt; S : String);
Var B : Array[0..259] Of Byte; K, N : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 13; B[Length(S) + 1] := 10;
  N := 0;
  Dummy := DosWrite(H, LongInt(@B), Length(S) + 2, LongInt(@N));
End;

Procedure WLineH(H : LongInt; S : String);
Begin
  WLine(H, S);
End;

Function OpenWrite(P : String) : LongInt;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then H := 0;
  OpenWrite := H;
End;

Function OpenRead(P : String) : LongInt;
Var H, Act : LongInt;
Begin
  H := 0; Act := 0;
  If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then H := 0;
  OpenRead := H;
End;

{ taille d'un fichier, -1 s'il n'existe pas, -2 pour un repertoire }
Function PathSize(Name : String) : LongInt;
Var B : Array[0..63] Of Byte;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  FillChar(B, SizeOf(B), 0);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Var
  IniPath : String;
  AlarmRateV, AlarmDoseV : Double;     { seuils retenus, meme desactives }
  AlarmRateOn, AlarmDoseOn : Boolean;
  FactorMode : LongInt;                { 0 automatique, 1 modele, 2 manuel }
  FactorMan : Double;
  LastDir : String;

Procedure SaveIni;
Var H : LongInt;
Begin
  IniPath := ExeDir + 'GEIGER.INI';
  H := OpenWrite(IniPath);
  If H = 0 Then
  Begin
    IniPath := DefDir + 'GEIGER.INI';
    H := OpenWrite(IniPath);
  End;
  If H = 0 Then Exit;
  WLine(H, '[GEIGER]');
  WLine(H, 'CONNEXION=' + IStr(CxSel));
  WLine(H, 'VITESSE=' + IStr(BaudSel));
  WLine(H, 'MODELE=' + IStr(ModelSel));
  WLine(H, 'LECTURE=' + IStr(ReadMode));
  WLine(H, 'OCTETS=' + IStr(BytesSel));
  WLine(H, 'FACTEUR=' + IStr(FactorMode));
  WLine(H, 'FACTEURMANUEL=' + FmtCsv(FactorMan, 2));
  WLine(H, 'UNITE=' + IStr(UnitSel));
  WLine(H, 'ECHELLE=' + IStr(ScaleLin));
  WLine(H, 'DUREE=' + IStr(DurSel));
  WLine(H, 'SEUIL=' + FmtCsv(AlarmRateV, 3));
  WLine(H, 'SEUILACTIF=' + IStr(Ord(AlarmRateOn)));
  WLine(H, 'DOSE=' + FmtCsv(AlarmDoseV, 3));
  WLine(H, 'DOSEACTIVE=' + IStr(Ord(AlarmDoseOn)));
  WLine(H, 'SON=' + IStr(Ord(AlarmSound)));
  WLine(H, 'CLIGNOTE=' + IStr(Ord(AlarmBlink)));
  WLine(H, 'CLICS=' + IStr(Ord(Clicks)));
  WLine(H, 'SCENARIO=' + IStr(DemoSc));
  WLine(H, 'JOURNAL=' + RecPath);
  WLine(H, 'DOSSIER=' + LastDir);
  Dummy := DosClose(H);
End;

Procedure IniSet(K, V : String);
Var D : Double; N : LongInt;
Begin
  If K = 'JOURNAL' Then
  Begin
    If Length(V) > 3 Then RecPath := V;
    Exit;
  End;
  If K = 'DOSSIER' Then
  Begin
    If Length(V) >= 3 Then LastDir := V;
    Exit;
  End;
  If Not ParseNum(V, D) Then Exit;
  If (D > 1.0E9) Or (D < -1.0E9) Then Exit;
  N := RoundS(D);
  If K = 'CONNEXION' Then CxSel := MaxI(0, MinI(6, N))
  Else If K = 'VITESSE' Then
  Begin
    If (N = 0) Or (N = 9600) Or (N = 19200) Or (N = 38400) Or (N = 57600) Or (N = 115200) Then BaudSel := N;
  End
  Else If K = 'MODELE' Then ModelSel := MaxI(0, MinI(NMODEL - 1, N))
  Else If K = 'LECTURE' Then ReadMode := MaxI(0, MinI(1, N))
  Else If K = 'OCTETS' Then
  Begin
    If (N = 0) Or (N = 2) Or (N = 4) Then BytesSel := N;
  End
  Else If K = 'FACTEUR' Then FactorMode := MaxI(0, MinI(2, N))
  Else If K = 'FACTEURMANUEL' Then
  Begin
    If (D >= 1.0) And (D <= 100000.0) Then FactorMan := D;
  End
  Else If K = 'UNITE' Then UnitSel := MaxI(0, MinI(3, N))
  Else If K = 'ECHELLE' Then ScaleLin := MaxI(0, MinI(1, N))
  Else If K = 'DUREE' Then DurSel := MaxI(0, MinI(2, N))
  Else If K = 'SEUIL' Then
  Begin
    If (D > 0) And (D < 1.0E8) Then AlarmRateV := D;
  End
  Else If K = 'SEUILACTIF' Then AlarmRateOn := N <> 0
  Else If K = 'DOSE' Then
  Begin
    If (D > 0) And (D < 1.0E9) Then AlarmDoseV := D;
  End
  Else If K = 'DOSEACTIVE' Then AlarmDoseOn := N <> 0
  Else If K = 'SON' Then AlarmSound := N <> 0
  Else If K = 'CLIGNOTE' Then AlarmBlink := N <> 0
  Else If K = 'CLICS' Then Clicks := N <> 0
  Else If K = 'SCENARIO' Then DemoSc := MaxI(0, MinI(2, N));
End;

Procedure LoadIni;
Var H, N, K, P : LongInt; B : Array[0..4095] Of Byte; S : String;
Begin
  H := OpenRead(ExeDir + 'GEIGER.INI');
  If H = 0 Then H := OpenRead(DefDir + 'GEIGER.INI');
  If H = 0 Then Exit;
  N := 0;
  Dummy := DosRead(H, LongInt(@B), SizeOf(B) - 1, LongInt(@N));
  Dummy := DosClose(H);
  If (N < 0) Or (N > SizeOf(B) - 1) Then N := 0;
  B[N] := 10;
  S := '';
  For K := 0 To N Do
  Begin
    If (B[K] = 10) Or (B[K] = 13) Then
    Begin
      P := Pos('=', S);
      If P > 1 Then IniSet(UpStr(TrimS(Copy(S, 1, P - 1))), TrimS(Copy(S, P + 1, 255)));
      S := '';
    End
    Else If Length(S) < 250 Then S := S + Chr(B[K]);
  End;
End;

{ facteur en usage selon le reglage et l'appareil }
Function AutoFactor : Double;
Begin
  If DemoOn Then AutoFactor := 154.0
  Else If (DvModel > 0) And (DvCalF[0] > 30.0) And (DvCalF[0] < 5000.0) Then AutoFactor := DvCalF[0]
  Else If DvModel > 0 Then AutoFactor := ModFactor[DvModel]
  Else AutoFactor := 154.0;
End;

Procedure ApplyFactor;
Begin
  Case FactorMode Of
    1 :
      If (DvModel > 0) And Not DemoOn Then Factor := ModFactor[DvModel] Else Factor := 154.0;
    2 : Factor := FactorMan;
  Else
    Factor := AutoFactor;
  End;
  If Factor < 1.0 Then Factor := 154.0;
End;

{ --- journal CSV --- }

Var
  RecH : LongInt;

Function RecOpen(P : String) : Boolean;
Var H, Act, N, Sz : LongInt;
Begin
  RecOpen := False;
  Sz := PathSize(P);
  H := 0; Act := 0;
  If Sz >= 0 Then
  Begin
    If DosOpen(Z(P), LongInt(@H), LongInt(@Act), 0, 0, 1, $41, 0) <> 0 Then H := 0;
    If H <> 0 Then Dummy := DosSetFilePtr(H, 0, 2, LongInt(@N));
  End
  Else H := OpenWrite(P);
  If H = 0 Then Exit;
  If Sz <= 0 Then WLine(H, 'date;heure;CPS;CPM;uSv/h;dose uSv');
  RecH := H;
  RecOn := True;
  RecPath := P;
  RecLines := 0;
  RecOpen := True;
End;

Procedure RecClose;
Begin
  If RecH <> 0 Then Dummy := DosClose(RecH);
  RecH := 0;
  RecOn := False;
End;

Procedure RecWrite;
Begin
  If Not RecOn Or (RecH = 0) Then Exit;
  GetNow;
  WLine(RecH, CsvLine(DateStr(NowY, NowMo, NowD), TimeStr(NowH, NowMi, NowS), LastCps, RoundS(CurCpm),
                      UsvOf(CurCpm), DoseUsv));
  Inc(RecLines);
End;

{ --- image BMP d'une partie de l'image de la fenetre --- }

Function SaveBmp(P : String; X1, Y1, X2, Y2 : LongInt) : Boolean;
Var H, W, Hh, RowB, K, Y, N : LongInt; Hd : Array[0..53] Of Byte; Row : Array[0..639] Of Byte;
Begin
  SaveBmp := False;
  H := OpenWrite(P);
  If H = 0 Then Exit;
  W := X2 - X1; Hh := Y2 - Y1;
  RowB := (W + 3) And Not 3;
  FillChar(Hd, SizeOf(Hd), 0);
  Hd[0] := Ord('B'); Hd[1] := Ord('M');
  WrL(LongInt(@Hd) + 2, 54 + 1024 + RowB * Hh);
  WrL(LongInt(@Hd) + 10, 54 + 1024);
  WrL(LongInt(@Hd) + 14, 40);
  WrL(LongInt(@Hd) + 18, W);
  WrL(LongInt(@Hd) + 22, Hh);
  WrW(LongInt(@Hd) + 26, 1);
  WrW(LongInt(@Hd) + 28, 8);
  WrL(LongInt(@Hd) + 34, RowB * Hh);
  WrL(LongInt(@Hd) + 38, 2835);
  WrL(LongInt(@Hd) + 42, 2835);
  WrL(LongInt(@Hd) + 46, 256);
  N := 0;
  Dummy := DosWrite(H, LongInt(@Hd), 54, LongInt(@N));
  Dummy := DosWrite(H, LongInt(@Bmi) + 16, 1024, LongInt(@N));
  For K := 0 To Hh - 1 Do
  Begin
    Y := Y2 - 1 - K;
    FillChar(Row, SizeOf(Row), 0);
    Move(Fb[(IH - 1 - Y) * IW + X1], Row, W);
    Dummy := DosWrite(H, LongInt(@Row), RowB, LongInt(@N));
  End;
  Dummy := DosClose(H);
  SaveBmp := N = RowB;
End;

{ ==================================================================== }
{ Journal des evenements, son, alarmes                                  }
{ ==================================================================== }

Var
  EvTx : Array[0..EVMAX - 1] Of String[80];
  EvN : LongInt;
  StatusMsg : String;
  StatusT : LongInt;

Procedure AddEv(S : String);
Begin
  EvTx[EvN Mod EVMAX] := Cut(S, 80);
  Inc(EvN);
End;

Procedure AddEvNow(S : String);
Begin
  AddEv(NowHms + ' ' + S);
End;

Procedure Note(S : String);
Begin
  StatusMsg := S;
  StatusT := GetTickCount;
End;

Const
  SRATE = 11025;

Var
  MdmFn : LongInt;
  AlarmWave : Array[0..SRATE - 1] Of Byte;
  ClickBuf : Array[0..SRATE - 1] Of Byte;
  SndAlarm, SndClick, SndAlive, SndQuit : LongInt;
  NextAlarmSnd : LongInt;

Procedure MdmInit;
Var H : LongInt; Fail : Array[0..63] Of Byte;
Begin
  MdmFn := 0; H := 0;
  If DosLoadModule(LongInt(@Fail), 64, Z('MDM'), LongInt(@H)) <> 0 Then Exit;
  If DosQueryProcAddr(H, 0, Z('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt;
Var F, R : LongInt;
Begin
  F := MdmFn; R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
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
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  MdmPlay := R;
End;

{ signal d'alarme : deux tons alternes (0,6 s), 8 bits non signes }
Procedure MakeAlarm;
Var K, N, F, Ph, V : LongInt;
Begin
  FillChar(AlarmWave, SizeOf(AlarmWave), 128);
  N := SRATE * 6 Div 10;
  Ph := 0;
  For K := 0 To N - 1 Do
  Begin
    If ((K * 20 Div SRATE) And 1) = 0 Then F := 1800 Else F := 1200;
    Ph := Ph + F;
    If (Ph Mod SRATE) < SRATE Div 2 Then V := 128 + 40 Else V := 128 - 40;
    AlarmWave[K] := V;
  End;
End;

{ une seconde de clics : N impulsions placees au hasard }
Procedure MakeClicks(N : LongInt);
Var K, J, P, V : LongInt;
Begin
  FillChar(ClickBuf, SizeOf(ClickBuf), 128);
  If N > 400 Then N := 400;
  For K := 1 To N Do
  Begin
    P := TruncS(Rand01 * (SRATE - 60));
    For J := 0 To 23 Do
    Begin
      If (J And 1) = 0 Then V := 128 + 90 - J * 3 Else V := 128 - 90 + J * 3;
      ClickBuf[P + J] := V;
    End;
  End;
End;

{ fil du son : MDM joue sans bloquer ; sinon le haut-parleur (DosBeep
  attend la fin du son, d'ou ce fil a part) }
Function SndThread(Arg : LongInt) : LongInt;
Begin
  SndThread := 0;
  FpuQuiet;
  SndAlive := 1;
  While SndQuit = 0 Do
  Begin
    If SndAlarm <> 0 Then
    Begin
      SndAlarm := 0;
      SndClick := 0;
      If MdmPlay(LongInt(@AlarmWave), SRATE * 6 Div 10, SRATE, 8, 1) <> 0 Then
      Begin
        Dummy := DosBeep(1800, 150);
        Dummy := DosBeep(1200, 150);
        Dummy := DosBeep(1800, 150);
      End;
    End
    Else If SndClick <> 0 Then
    Begin
      SndClick := 0;
      Dummy := MdmPlay(LongInt(@ClickBuf), SRATE, SRATE, 8, 1);
    End;
    Dummy := DosSleep(40);
  End;
  SndAlive := 0;
End;

Procedure UpdateAlarmLimits;
Begin
  If AlarmRateOn Then AlarmRate := AlarmRateV Else AlarmRate := 0;
  If AlarmDoseOn Then AlarmDose := AlarmDoseV Else AlarmDose := 0;
End;

Procedure CheckAlarm;
Var U : Double; R, D : Boolean; W : String;
Begin
  U := UsvOf(CurCpm);
  R := (AlarmRate > 0) And Not (U < AlarmRate);
  If AlarmOn And (AlarmRate > 0) And Not (U < AlarmRate * 0.8) Then R := True;
  D := (AlarmDose > 0) And Not (DoseUsv < AlarmDose);
  If R Or D Then
  Begin
    If R Then W := 'd'#130'bit ' + FmtRate(U) + ' (seuil ' + FmtRate(AlarmRate) + ')'
    Else W := 'dose ' + FmtDose(DoseUsv) + ' (seuil ' + FmtDose(AlarmDose) + ')';
    If Not AlarmOn Then
    Begin
      AlarmOn := True;
      AlarmAck := False;
      NextAlarmSnd := GetTickCount;
      AddEvNow('ALARME : ' + W);
    End;
    AlarmWhy := Cut(W, 60);
  End
  Else If AlarmOn Then
  Begin
    AlarmOn := False;
    AddEvNow('Fin de l''alarme : ' + FmtRate(U));
  End;
End;

{ ==================================================================== }
{ Echantillons, demonstration, connexion                                }
{ ==================================================================== }

Var
  DemoNext, LastSt, LastSeq, TitleSeq : LongInt;
  NeedFull : Boolean;
  InfoWait, InfoWaitT, InfoKind : LongInt;
  HistShown : Boolean;
  Ticks, ModalDepth, MenuUp, MenuStale, WasActive : LongInt;
  TimerRun : Boolean;
  CommTid, SndTid : LongInt;
  LastTitle : String;

Procedure SetTitle;
Var S : String;
Begin
  S := 'Compteur Geiger';
  If DemoOn Then S := S + ' - D'#130'monstration'
  Else If (CmState = ST_ON) Or (CmState = ST_LOST) Then S := S + ' - ' + ModelOfVer(DvVer) + ' (' + SrcTag + ')';
  If (S <> LastTitle) And (FrameW <> 0) Then
  Begin
    LastTitle := S;
    Dummy := WinSetWindowText(FrameW, Z(S));
  End;
End;

Procedure OnSample(Cps, Cpm : LongInt; Has : Boolean);
Begin
  StatAdd(Cps, Cpm, Has);
  HaveData := True;
  CheckAlarm;
  RecWrite;
  If Clicks And (MdmFn <> 0) And (SndAlarm = 0) Then
  Begin
    MakeClicks(Cps);
    SndClick := 1;
  End;
  NeedFull := True;
End;

Procedure ResetMeasures;
Begin
  StatReset;
  HaveData := False;
  AlarmOn := False;
  NeedleL := DLMIN; NeedleT := DLMIN;
  NeedFull := True;
End;

Procedure StartDemo(Sc : LongInt);
Begin
  RqDisc := 1;
  DemoOn := True;
  DemoSc := Sc;
  DemoT := 0;
  ResetMeasures;
  ApplyFactor;
  DemoNext := GetTickCount + 1000;
  AddEvNow('D'#130'monstration : ' + DemoName);
  SetTitle;
End;

Procedure StartConnect(Cx : LongInt);
Begin
  If DemoOn Then AddEvNow('Fin de la d'#130'monstration');
  DemoOn := False;
  CxSel := Cx;
  ResetMeasures;
  SqRd := SqWr;
  CmState := ST_SEARCH;
  CmMsg := 'Recherche du compteur...';
  RqConnect := 1;
  SetTitle;
End;

Procedure Disconnect;
Begin
  If DemoOn Then
  Begin
    DemoOn := False;
    AddEvNow('Fin de la d'#130'monstration');
  End;
  RqDisc := 1;
  SetTitle;
End;

Procedure DemoTick;
Var L : Double; Cps : LongInt;
Begin
  If GetTickCount - DemoNext < 0 Then Exit;
  DemoNext := DemoNext + 1000;
  If GetTickCount - DemoNext > 3000 Then DemoNext := GetTickCount + 1000;
  L := DemoRate(DemoSc, DemoT) * Factor / 60.0;
  Cps := Poisson(L);
  Inc(DemoT);
  OnSample(Cps, 0, False);
End;

{ ==================================================================== }
{ Boites de dialogue (controles de PM)                                  }
{ ==================================================================== }

Const
  MaxD = 24;

Var
  DlgFrm, DlgWnd, DlgW, DlgH, DlgRes, DFirst : LongInt;
  DlgDone : Boolean;
  DCtl, DKind, DSel : Array[0..MaxD - 1] Of LongInt;
  DVal : Array[0..MaxD - 1] Of TDlgStr;
  DChk : Array[0..MaxD - 1] Of Boolean;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  FillChar(TxtBuf, 260, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Function ShowMsg(T, Cap : String; Fl : LongInt) : LongInt;
Begin
  ShowMsg := WinMessageBox(HWND_DESKTOP, FrameW, Z(T), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H; DFirst := -1;
  For K := 0 To MaxD - 1 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DKind[K] := 0; DSel[K] := 0;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'GeiDlg');
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP,
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Procedure DLabel(T : String; X, Y, W : LongInt);
Begin
  Gray(DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0));
End;

Procedure DEdit(Ix : LongInt; T : String; X, Y, W, Lim : LongInt);
Begin
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, 100 + Ix);
  Dummy := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, Lim, 0);
  Dummy := WinSetWindowText(DCtl[Ix], Z(T));
  DKind[Ix] := 1;
  If DFirst < 0 Then DFirst := Ix;
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DKind[Ix] := 2;
End;

{ les controles crees avec HWND_TOP sont empiles a l'envers : c'est le
  DERNIER bouton radio du groupe qui porte WS_GROUP }
Procedure DRadio(Ix : LongInt; T : String; X, Y, W : LongInt; On, Grp : Boolean);
Var St : LongInt;
Begin
  St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
  If Grp Then St := St Or WS_GROUP;
  DCtl[Ix] := DMake(WC_BUTTON, T, St, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DKind[Ix] := 2;
  If (DFirst < 0) And On Then DFirst := Ix;
End;

{ liste deroulante : Items separes par '|' }
{ (OS2-Zero : hauteur de la zone fermee, la liste s'ouvre d'elle-meme) }
Procedure DCombo(Ix : LongInt; Items : String; Sel, X, Y, W, H : LongInt);
Var S : String; K : LongInt;
Begin
  DCtl[Ix] := DMake(WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP Or WS_GROUP, X, Y, W, 22, 100 + Ix);
  S := '';
  Items := Items + '|';
  For K := 1 To Length(Items) Do
    If Items[K] = '|' Then
    Begin
      Dummy := WinSendMsg(DCtl[Ix], LM_INSERTITEM, -1, Z(S));
      S := '';
    End
    Else S := S + Items[K];
  Dummy := WinSendMsg(DCtl[Ix], LM_SELECTITEM, Sel, 1);
  DKind[Ix] := 3;
End;

Procedure DButton(Id : LongInt; T : String; X, W : LongInt; Def : Boolean);
Var St : LongInt;
Begin
  St := BS_PUSHBUTTON Or WS_TABSTOP;
  If Def Then St := St Or BS_DEFAULT;
  Dummy := DMake(WC_BUTTON, T, St, X, DlgH - 38, W, 28, Id);
End;

{ boutons au bas de la boite, a gauche (comme dans OS/2) }
Procedure DButtons(OkText : String; Cancel : Boolean);
Var W : LongInt;
Begin
  W := MaxI(90, Length(OkText) * 8 + 24);
  DButton(1, OkText, 10, W, True);
  If Cancel Then DButton(2, 'Annuler', 18 + W, 90, False);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To MaxD - 1 Do
    If DCtl[K] <> 0 Then
    Begin
      If DKind[K] = 1 Then DVal[K] := Cut(CtlText(DCtl[K]), 80)
      Else If DKind[K] = 2 Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0
      Else If DKind[K] = 3 Then DSel[K] := WinSendMsg(DCtl[K], LM_QUERYSELECTION, -1, 0);
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
  Dummy := WinEnableWindow(FrameW, 0);
  Q := False;
  If (DFirst >= 0) And (DCtl[DFirst] <> 0) Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[DFirst]);
    If DKind[DFirst] = 1 Then Dummy := WinSendMsg(DCtl[DFirst], EM_SETSEL, Mk2(0, 255), 0);
  End;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(FrameW, 1);
  If DlgFrm <> 0 Then Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FrameW);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dec(ModalDepth);
  NeedFull := True;
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk, Id : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
          Dummy := WinEndPaint(Hps);
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_COMMAND :
      Begin
        Id := Lo16(Mp1);
        If Id = 2 Then DlgRes := 2
        Else
        Begin
          DlgCollect;
          DlgRes := Id;
        End;
        DlgDone := True;
      End;
    WM_CONTROL :
      If Hi16(Mp1) = LN_ENTER Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0);
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = VK_NEWLINE) Or (Vk = VK_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = VK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ --- aide et listes : texte dans une liste --- }

Var
  HlN : LongInt;
  HlLines : Array[0..179] Of String[74];

{ ligne d'aide ; coupee aux espaces au-dela de 63 caracteres (limite d'un
  element de liste de PMWIN), la suite garde le retrait plus deux espaces }
Procedure HL(S : String);
Var K, Ind : LongInt; Pre : String;
Begin
  Ind := 0;
  While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
  Pre := Copy('                    ', 1, MinI(Ind + 2, 20));
  While (Length(S) > 63) And (HlN < 180) Do
  Begin
    K := 63;
    While (K > Ind + 8) And (S[K] <> ' ') Do Dec(K);
    If K <= Ind + 8 Then K := 63;
    HlLines[HlN] := Copy(S, 1, K);
    Inc(HlN);
    S := Pre + Copy(S, K + 1, 255);
  End;
  If HlN > 179 Then Exit;
  HlLines[HlN] := S;
  Inc(HlN);
End;

Procedure ShowList(Title : String);
Var K, L : LongInt;
Begin
  If Not DlgCreate(Title, 600, 400) Then Exit;
  L := DMake(WC_LISTBOX, '', WS_TABSTOP, 10, 10, 580, 340, 100);
  For K := 0 To HlN - 1 Do Dummy := WinSendMsg(L, LM_INSERTITEM, -1, Z(HlLines[K]));
  DCtl[0] := L; DKind[0] := 0; DFirst := 0;
  DButtons('OK', False);
  ModalLoop;
End;

{ --- choix d'un fichier (WinFileDlg ne rend que DID_CANCEL dans OS2-Zero ;
  reprise de la boite du Carnet d'adresses) --- }

Const
  FbW = 460; FbH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH, FbDirL : LongInt;
  FbDone, FbOk, FbFilt, FbSave : Boolean;
  FbDir, FbMask, FbExt, FbRes : String;
  FbN : LongInt;
  FbItem : Array[0..399] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt; R, Done : Boolean;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0; R := True; Done := False;
  While (I <= Length(N)) And Not Done Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      R := False; Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
    R := J > Length(M);
  End;
  FbMatch := R;
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbFilt Then FbShow := FbMatch(N, '*.' + FbExt)
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 399 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
  If FbDirL <> 0 Then Dummy := WinSetWindowText(FbDirL, Z('Dossier : ' + Cut(FbDir, 44)));
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt; R : Boolean;
Begin
  R := False;
  S := TrimS(S);
  If S = '' Then
  Else If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
  End
  Else If (S[1] = '[') And (S[Length(S)] = ']') Then FbEnter(Copy(S, 2, Length(S) - 2))
  Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
  End
  Else
  Begin
    If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
    If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
    Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
    If S[Length(S)] = '\' Then
    Begin
      FbDir := S; FbFill;
    End
    Else
    Begin
      Sz := PathSize(S);
      If Sz = -2 Then
      Begin
        FbDir := S + '\'; FbFill;
      End
      Else If (Not FbSave) And (Sz < 0) Then
        Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2('Compteur Geiger'), 0,
                               MB_OK Or MB_ICONWARNING Or MB_MOVEABLE)
      Else
      Begin
        If FbSave And (Pos('.', Copy(S, Length(S) - 4, 5)) = 0) Then S := S + '.' + FbExt;
        FbRes := S;
        R := True;
      End;
    End;
  End;
  FbChoose := R;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Dummy := WinFillRect(P, LongInt(@Rc), CLR_PALEGRAY);
          Dummy := WinEndPaint(P);
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then Dummy := WinSetWindowText(FbName, Z(FbItem[I]));
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) = 1;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If TrimS(CtlText(FbName)) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; FbDone := True;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
          End;
      Else
        FbDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then FbDone := True
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : FbDone := True;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Save : enregistrer (sinon ouvrir) ; Ext : CSV ou BMP ; Path : nom
  propose, puis choisi }
Function FileBox(Title, Ext : String; Save : Boolean; Var Path : String) : Boolean;
Var Fl, I, Fw, Fh, Sw, Sh : LongInt; S : String; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  FileBox := False;
  FbSave := Save; FbExt := Ext;
  Path := TrimS(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := LastDir;
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := DefDir;
  If PathSize(Copy(FbDir, 1, MaxI(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  FbMask := '*.*';
  FbFilt := True;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  FbClient := 0;
  FbFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GeiFDlg'), Z2(Title), 0, 0, 0, LongInt(@FbClient));
  If FbFrame = 0 Then Exit;
  Gray(WinCreateWindow(FbClient, WC_STATIC, Z('Nom du fichier :'), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
                       10, FbH - 26, FbW - 20, 20, FbClient, HWND_TOP, 0, 0, 0));
  FbDirL := WinCreateWindow(FbClient, WC_STATIC, Z(''), WS_VISIBLE Or SS_TEXT Or DT_VCENTER,
                            10, FbH - 80, FbW - 20, 20, FbClient, HWND_TOP, 0, 0, 0);
  Gray(FbDirL);
  FbName := WinCreateWindow(FbClient, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            10, FbH - 52, FbW - 20, 22, FbClient, HWND_TOP, 101, 0, 0);
  Dummy := WinSendMsg(FbName, EM_SETTEXTLIMIT, 250, 0);
  FbList := WinCreateWindow(FbClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 10, 76, FbW - 20, FbH - 162,
                            FbClient, HWND_TOP, 102, 0, 0);
  FbChkH := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement les fichiers *.' + Ext),
                            WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 46, FbW - 20, 20, FbClient, HWND_TOP,
                            103, 0, 0);
  Gray(FbChkH);
  Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           10, 10, 110, 28, FbClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           128, 10, 90, 28, FbClient, HWND_TOP, 2, 0, 0);
  FbFill;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
  Dummy := WinCalcFrameRect(FbFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(FbFrame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FbFrame);
  If Save Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, FbName);
    Dummy := WinSendMsg(FbName, EM_SETSEL, Mk2(0, 255), 0);
  End
  Else Dummy := WinSetFocus(HWND_DESKTOP, FbList);
  Dummy := WinEnableWindow(FrameW, 0);
  Inc(ModalDepth);
  FbDone := False; FbOk := False; FbRes := '';
  While Not FbDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      FbDone := True;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(ModalDepth);
  Dummy := WinEnableWindow(FrameW, 1);
  Dummy := WinDestroyWindow(FbFrame);
  FbFrame := 0; FbClient := 0; FbDirL := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FrameW);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  NeedFull := True;
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    I := Length(FbRes);
    While (I > 0) And (FbRes[I] <> '\') Do Dec(I);
    LastDir := Copy(FbRes, 1, I);
    FileBox := True;
  End;
End;

{ ==================================================================== }
{ Les boites du programme                                               }
{ ==================================================================== }

Const
  AppName = 'Compteur Geiger';

Function BaudIx(B : LongInt) : LongInt;
Begin
  Case B Of
    115200 : BaudIx := 1;
    57600 : BaudIx := 2;
    38400 : BaudIx := 3;
    19200 : BaudIx := 4;
    9600 : BaudIx := 5;
  Else
    BaudIx := 0;
  End;
End;

Function IxBaud(I : LongInt) : LongInt;
Begin
  Case I Of
    1 : IxBaud := 115200;
    2 : IxBaud := 57600;
    3 : IxBaud := 38400;
    4 : IxBaud := 19200;
    5 : IxBaud := 9600;
  Else
    IxBaud := 0;
  End;
End;

Procedure ConnectDialog;
Const
  RN : Array[0..6] Of String[44] = (
    'Automatique (USB, puis COM2 '#133' COM4)', 'USB (CH340/CH341, FTDI, CP210x)', 'COM2 (2F8h)', 'COM3 (3E8h)',
    'COM4 (2E8h)', 'COM1 (3F8h, console : d'#130'conseill'#130')', 'D'#130'monstration (appareil simul'#130')');
Var K, Cur, Bi, Ox, NewCx : LongInt; Items : String;
Begin
  If DemoOn Then Cur := CX_DEMO Else Cur := CxSel;
  If Not DlgCreate('Connexion au compteur', 590, 330) Then Exit;
  DLabel('Liaison avec le compteur :', 12, 8, 290);
  For K := 0 To 6 Do DRadio(K, RN[K], 16, 32 + K * 24, 360, K = Cur, K = 6);
  DLabel('Vitesse (bauds) :', 390, 32, 180);
  DCombo(7, 'Automatique|115 200|57 600|38 400|19 200|9 600', BaudIx(BaudSel), 390, 54, 184, 130);
  DLabel('Mod'#138'le :', 390, 86, 180);
  Items := '';
  For K := 0 To NMODEL - 1 Do
  Begin
    If K > 0 Then Items := Items + '|';
    Items := Items + ModName[K];
  End;
  DCombo(8, Items, ModelSel, 390, 108, 184, 180);
  DLabel('Octets CPM/CPS :', 390, 140, 180);
  If BytesSel = 2 Then Ox := 1 Else If BytesSel = 4 Then Ox := 2 Else Ox := 0;
  DCombo(9, 'Automatique|2 octets (RFC1201)|4 octets (RFC1801)', Ox, 390, 162, 184, 100);
  DLabel('Lecture des mesures :', 12, 208, 300);
  DRadio(10, 'Interrogation chaque seconde (GETCPM et GETCPS)', 16, 230, 560, ReadMode = 0, False);
  DRadio(11, 'Battement : l''appareil envoie ses CPS (HEARTBEAT1)', 16, 254, 560, ReadMode = 1, True);
  DButtons('Connecter', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  NewCx := Cur;
  For K := 0 To 6 Do
    If DChk[K] Then NewCx := K;
  Bi := DSel[7];
  If Bi >= 0 Then BaudSel := IxBaud(Bi);
  If (DSel[8] >= 0) And (DSel[8] < NMODEL) Then ModelSel := DSel[8];
  Case DSel[9] Of
    1 : BytesSel := 2;
    2 : BytesSel := 4;
  Else
    BytesSel := 0;
  End;
  If DChk[11] Then ReadMode := 1 Else ReadMode := 0;
  If NewCx = CX_COM1 Then
    If ShowMsg('COM1 sert de console au noyau d''OS2-Zero : les messages du syst'#138'me peuvent '#136'tre ' +
               'envoy'#130's au compteur et troubler la liaison. Utiliser quand m'#136'me COM1 ?', AppName,
               MB_YESNO Or MB_ICONWARNING) <> MBID_YES Then Exit;
  If NewCx = CX_DEMO Then StartDemo(DemoSc)
  Else
  Begin
    StartConnect(NewCx);
  End;
  SaveIni;
End;

Procedure AlarmDialog;
Var D : Double;
Begin
  If Not DlgCreate('Alarmes', 570, 290) Then Exit;
  DCheck(0, 'Alarme si le d'#130'bit d'#130'passe ('#230'Sv/h) :', 12, 12, 410, AlarmRateOn);
  DEdit(1, FmtCsv(AlarmRateV, 3), 430, 11, 120, 16);
  DCheck(2, 'Alarme si la dose de la session d'#130'passe ('#230'Sv) :', 12, 44, 410, AlarmDoseOn);
  DEdit(3, FmtCsv(AlarmDoseV, 3), 430, 43, 120, 16);
  DCheck(4, 'Signal sonore (carte son, sinon haut-parleur)', 12, 82, 540, AlarmSound);
  DCheck(5, 'Clignotement du voyant et du niveau', 12, 106, 540, AlarmBlink);
  DLabel('Rep'#138'res en '#230'Sv/h : 0,3 fond '#130'lev'#130' ; 1 AIEA OIL3 (aliments) ;', 12, 140, 550);
  DLabel('100 AIEA OIL2 (relogement) ; 1 000 AIEA OIL1 ('#130'vacuation).', 12, 160, 550);
  DLabel('Dose : 1 000 '#230'Sv = 1 mSv, limite annuelle du public.', 12, 180, 550);
  DLabel('Echap ou Outils -> Acquitter arr'#136'te le son ; le journal garde tout.', 12, 200, 550);
  DButtons('OK', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  AlarmRateOn := DChk[0];
  If ParseNum(DVal[1], D) And (D > 0) And (D < 1.0E8) Then AlarmRateV := D;
  AlarmDoseOn := DChk[2];
  If ParseNum(DVal[3], D) And (D > 0) And (D < 1.0E9) Then AlarmDoseV := D;
  AlarmSound := DChk[4];
  AlarmBlink := DChk[5];
  UpdateAlarmLimits;
  If HaveData Then CheckAlarm;
  AddEvNow('Alarmes : d'#130'bit ' + FmtRate(AlarmRateV) + Copy(' (inactive)', 1, 11 * Ord(Not AlarmRateOn)) +
           ', dose ' + FmtDose(AlarmDoseV) + Copy(' (inactive)', 1, 11 * Ord(Not AlarmDoseOn)));
  SaveIni;
End;

Procedure FactorDialog;
Var D : Double; M : LongInt; S : String;
Begin
  M := DvModel;
  If DemoOn Or (M <= 0) Then M := 5;
  If Not DlgCreate('Facteur de conversion', 580, 268) Then Exit;
  DLabel('Le facteur convertit les impulsions (CPM) en d'#130'bit de dose ('#230'Sv/h).', 12, 8, 560);
  If (DvCalF[0] > 30.0) And Not DemoOn Then S := ' : '#130'talonnage de l''appareil (' + FmtR(DvCalF[0], 1) + ')'
  Else S := ' : mod'#138'le (' + FmtR(ModFactor[M], 1) + ')';
  DRadio(0, 'Automatique' + S, 16, 36, 550, FactorMode = 0, False);
  DRadio(1, 'Facteur du mod'#138'le ' + ModName[M] + ' : ' + FmtR(ModFactor[M], 2), 16, 60, 550, FactorMode = 1,
         False);
  DRadio(2, 'Facteur manuel (CPM par '#230'Sv/h) :', 16, 84, 300, FactorMode = 2, True);
  DEdit(3, FmtCsv(FactorMan, 2), 330, 83, 110, 12);
  If DemoOn Or (DvModel <= 0) Then S := 'Aucun appareil : la d'#130'monstration simule un tube M4011.'
  Else If DvCfgN > 0 Then
    S := #144'talonnage (GETCFG) : ' + FmtR(DvCalCpm[0], 0) + ' CPM = ' + FmtSig(DvCalUsv[0]) + ' '#230'Sv/h, ' +
         FmtR(DvCalCpm[1], 0) + ' = ' + FmtSig(DvCalUsv[1]) + ', ' + FmtR(DvCalCpm[2], 0) + ' = ' + FmtSig(DvCalUsv[2])
  Else S := 'Configuration de l''appareil non lue.';
  DLabel(Cut(S, 69), 12, 120, 560);
  DLabel('Tubes : M4011 154 ; SBM-20 175 ; LND 7317 348 (GQ : 379) ;', 12, 146, 560);
  DLabel('SI-3BG (2e tube du GMC-500+) 21,4. Facteur en usage : ' + FmtR(Factor, 2), 12, 168, 560);
  DLabel('Les doses d'#130'j'#133' cumul'#130'es ne sont pas recalcul'#130'es.', 12, 190, 560);
  DButtons('OK', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  If DChk[0] Then FactorMode := 0
  Else If DChk[1] Then FactorMode := 1
  Else If DChk[2] Then FactorMode := 2;
  If ParseNum(DVal[3], D) And (D >= 1.0) And (D <= 100000.0) Then FactorMan := D;
  ApplyFactor;
  AddEvNow('Facteur de conversion : ' + FmtR(Factor, 2) + ' CPM par '#230'Sv/h');
  SaveIni;
End;

Function Plur(N : LongInt; W : String) : String;
Begin
  If (N > 1) Or (N < -1) Then Plur := IStrK(N) + ' ' + W + 's' Else Plur := IStr(N) + ' ' + W;
End;

Procedure InfoRow(R : LongInt; K, V : String);
Begin
  DLabel(K, 12, 10 + R * 21, 180);
  DLabel(Cut(V, 40), 196, 10 + R * 21, 330);
End;

Procedure InfoDialog;
Var S, T : String; R : LongInt;
Begin
  If DemoOn Then
  Begin
    Dummy := ShowMsg('D'#130'monstration : aucun appareil r'#130'el n''est branch'#130'. Les mesures sont simul'#130'es ' +
                     '(loi de Poisson, tube M4011, facteur 154). Sc'#130'nario : ' + DemoName + '.', AppName,
                     MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If (CmState <> ST_ON) And (CmState <> ST_LOST) Then
  Begin
    Dummy := ShowMsg('Aucun compteur connect'#130'. Appareil -> Connexion... ou D'#130'tecter (F5).', AppName,
                     MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Not DlgCreate('Informations sur l''appareil', 540, 382) Then Exit;
  R := 0;
  InfoRow(R, 'Mod'#138'le :', ModelOfVer(DvVer) + ' (' + ModName[DvModel] + ')'); Inc(R);
  InfoRow(R, 'Version (GETVER) :', DvVer); Inc(R);
  If DvSerial <> '' Then S := DvSerial Else S := 'non lu';
  InfoRow(R, 'Num'#130'ro de s'#130'rie :', S); Inc(R);
  InfoRow(R, 'Liaison :', DvPort + ', ' + IStrK(DvBaud) + ' bauds, 8N1'); Inc(R);
  InfoRow(R, 'Interface :', DvChip); Inc(R);
  If ReadMode = 1 Then S := 'battement (HEARTBEAT), ' Else S := 'interrogation 1 s, ';
  InfoRow(R, 'Lecture :', S + IStr(DvBytes) + ' octets par valeur'); Inc(R);
  InfoRow(R, 'Tube et facteur :', ModTube[DvModel] + ', ' + FmtR(Factor, 2) + ' CPM/'#230'Sv/h'); Inc(R);
  If DvVolt >= 0 Then S := FmtR(DvVolt, 1) + ' V' Else If ModVolt[DvModel] = 0 Then S := 'sans objet' Else S := 'non lue';
  InfoRow(R, 'Tension de la pile :', S); Inc(R);
  If DvDT <> '' Then S := DvDT Else S := 'non lue';
  InfoRow(R, 'Horloge de l''appareil :', S); Inc(R);
  T := 'synchrone';
  If DvDT <> '' Then
  Begin
    If Abs(DvDiff) > 2 Then
    Begin
      If DvDiff > 0 Then T := 'avance de ' + FmtDur(DvDiff) Else T := 'retard de ' + FmtDur(-DvDiff);
    End;
  End
  Else T := '-';
  InfoRow(R, 'Horloge du PC :', DvDTPc); Inc(R);
  InfoRow(R, #144'cart :', T); Inc(R);
  If DvTempOk <> 0 Then S := FmtR(DvTemp, 1) + ' '#248'C' Else S := 'non disponible';
  InfoRow(R, 'Temp'#130'rature :', S); Inc(R);
  If DvGyro <> '' Then S := DvGyro Else S := 'non disponible';
  InfoRow(R, 'Gyroscope :', S); Inc(R);
  If DvCfgN > 0 Then S := IStr(DvCfgN) + ' octets ; ' + FmtR(DvCalCpm[0], 0) + ' CPM = ' + FmtSig(DvCalUsv[0]) + ' '#230'Sv/h'
  Else S := 'non lue';
  InfoRow(R, 'Configuration :', S); Inc(R);
  InfoRow(R, #144'changes :', IStrK(XchN) + ' (' + Plur(XchErr, 'incomplet') + ')'); Inc(R);
  DButton(1, 'Fermer', 10, 90, True);
  DButton(3, 'Actualiser', 108, 110, False);
  DButton(4, 'Mettre '#133' l''heure', 226, 150, False);
  ModalLoop;
  If DlgRes = 3 Then
  Begin
    InfoWait := DvInfoSeq; InfoWaitT := GetTickCount; InfoKind := 1;
    RqInfo := 1;
    Note('Lecture des informations de l''appareil...');
  End
  Else If DlgRes = 4 Then
  Begin
    InfoWait := DvInfoSeq; InfoWaitT := GetTickCount; InfoKind := 1;
    RqSetTime := 1;
    Note('Mise '#133' l''heure de l''appareil...');
  End;
End;

Procedure SetTimeCmd;
Begin
  If (CmState <> ST_ON) Or DemoOn Then
  Begin
    Dummy := ShowMsg('Aucun compteur connect'#130' : rien '#133' mettre '#133' l''heure.', AppName, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  InfoWait := DvInfoSeq; InfoWaitT := GetTickCount; InfoKind := 2;
  RqSetTime := 1;
  Note('Mise '#133' l''heure de l''appareil...');
End;

Procedure HistDialog;
Var K : LongInt;
Begin
  If DemoOn Or (CmState <> ST_ON) Then
  Begin
    Dummy := ShowMsg('L''historique se lit dans la m'#130'moire d''un compteur connect'#130' (commande SPIR).', AppName,
                     MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If HistState = 1 Then Exit;
  If Not DlgCreate('Lire l''historique de l''appareil', 540, 220) Then Exit;
  DLabel('Le compteur garde ses mesures dans une m'#130'moire de ' + IStrK(ModMem[DvModel] Div 1024) + ' Ko.', 12, 8, 520);
  DLabel('La lecture s''arr'#136'te au premier bloc vide ; Echap l''interrompt.', 12, 30, 520);
  DLabel('Quantit'#130' '#133' lire :', 12, 64, 160);
  DCombo(0, '64 Ko (rapide)|256 Ko|1 Mo (toute la m'#130'moire)', 0, 180, 62, 260, 90);
  DLabel('Port s'#130'rie '#133' 115 200 bauds : environ 6 s pour 64 Ko.', 12, 102, 520);
  DLabel('Le r'#130'sultat peut s''enregistrer en CSV (date, unit'#130', valeur).', 12, 124, 520);
  DButtons('Lire', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  K := DSel[0];
  If K = 1 Then HistTot := 262144 Else If K = 2 Then HistTot := 1048576 Else HistTot := 65536;
  HistCancel := 0; HistPos := 0; HistLen := 0;
  HistState := 1;
  HistShown := False;
  RqHist := 1;
  AddEvNow('Lecture de l''historique demand'#130'e');
End;

Procedure HistResult;
Var K, L : LongInt; P : String; Quirk : Boolean; S : String;
Begin
  HistShown := True;
  If HistLen <= 0 Then
  Begin
    Dummy := ShowMsg('Historique : aucune donn'#130'e lue.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  Quirk := (Pos('GMC-500+RE 1.18', UpStr(HistModelV)) > 0) Or (Pos('GMC-500+RE 1.21', UpStr(HistModelV)) > 0);
  HrOut := 0;
  HistParse(HistBuf, HistLen, Quirk);
  Repeat
    If Not DlgCreate('Historique de l''appareil', 600, 400) Then Exit;
    S := IStrK(HistLen) + ' octets lus';
    If HistState = 3 Then S := S + ' (lecture incompl'#138'te)'
    Else If HistState = 4 Then S := S + ' (lecture interrompue)';
    DLabel(S + ' ; ' + Plur(HrN, 'valeur') + ', ' + Plur(HrStamps, 'date') + ', ' + Plur(HrNotes, 'note') + '.',
           12, 6, 580);
    If HrN > 0 Then
    Begin
      DLabel('Du ' + HrFirst + ' au ' + HrLast, 12, 28, 580);
      DLabel('Minimum ' + IStr(HrMin) + ', maximum ' + IStr(HrMax) + ' (unit'#130' du mode d''enregistrement)', 12, 50, 580);
    End
    Else DLabel('Aucune valeur : l''enregistrement de l''appareil est peut-'#136'tre d'#130'sactiv'#130'.', 12, 28, 580);
    L := DMake(WC_LISTBOX, '', WS_TABSTOP, 10, 76, 580, 270, 100);
    For K := 0 To HrLineN - 1 Do Dummy := WinSendMsg(L, LM_INSERTITEM, -1, Z(HrLines[K]));
    If HrN > HrLineN Then Dummy := WinSendMsg(L, LM_INSERTITEM, -1, Z('... (' + IStr(HrN - HrLineN) +
                                             ' valeurs de plus dans le fichier CSV)'));
    DCtl[0] := L; DKind[0] := 0; DFirst := 0;
    DButton(1, 'Fermer', 10, 90, True);
    DButton(3, 'Enregistrer en CSV...', 108, 190, False);
    ModalLoop;
    If DlgRes = 3 Then
    Begin
      P := DefDir + 'GMCHIST.CSV';
      If LastDir <> '' Then P := LastDir + 'GMCHIST.CSV';
      If FileBox('Enregistrer l''historique', 'CSV', True, P) Then
      Begin
        HrOut := OpenWrite(P);
        If HrOut = 0 Then Dummy := ShowMsg('Impossible d'''#130'crire ' + P + '.', AppName, MB_OK Or MB_ICONERROR)
        Else
        Begin
          WLine(HrOut, 'date heure;unite;valeur');
          HistParse(HistBuf, HistLen, Quirk);
          Dummy := DosClose(HrOut);
          HrOut := 0;
          AddEvNow('Historique enregistr'#130' : ' + P);
          Note('Historique enregistr'#130' : ' + P + ' (' + IStr(HrN) + ' valeurs)');
        End;
      End;
    End;
  Until DlgRes <> 3;
End;

{ --- fenetre de l'echelle des dangers --- }

Function ScaleProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt;
Begin
  ScaleProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[0] := 0; Rc[1] := 0; Rc[2] := SWW; Rc[3] := 38;
          Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
          P[0] := 0; P[1] := 38; P[2] := SWW; P[3] := 38 + SHH;
          P[4] := 0; P[5] := 0; P[6] := SWW; P[7] := SHH;
          Dummy := GpiDrawBits(Hps, LongInt(@Sb), LongInt(@BmiS), 4, LongInt(@P), $CC, 0);
          Dummy := WinEndPaint(Hps);
        End;
      End;
    WM_ERASEBACKGROUND : ScaleProc := 0;
    WM_COMMAND : DlgDone := True;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Vk = VK_ESC) Or (Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then DlgDone := True
        Else ScaleProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgDone := True;
  Else
    ScaleProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ScaleWindow;
Var Fl, Fw, Fh, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  RenderScale;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0; DlgDone := False; DFirst := -1;
  For K := 0 To MaxD - 1 Do DCtl[K] := 0;
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GeiScale'), Z2(#144'chelle des dangers'), 0, 0, 0,
                               LongInt(@DlgWnd));
  If DlgFrm = 0 Then Exit;
  DlgH := SHH + 38; DlgW := SWW;
  Dummy := DMake(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 10, SHH + 5, 90, 28, 1);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := SWW; Rc[3] := SHH + 38;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP, MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgWnd);
  ModalLoop;
End;

{ --- aide --- }

Procedure HelpUse;
Begin
  HlN := 0;
  HL('Le Compteur Geiger affiche le d'#130'bit de dose mesur'#130' par un');
  HL('compteur GQ Electronics GMC (300E, 320, 500+, 600+, 800...) et');
  HL('le situe sur une '#130'chelle des dangers.');
  HL('');
  HL('LIAISON (Appareil -> Connexion...)');
  HL('  USB : le c'#131'ble du compteur contient un convertisseur');
  HL('  USB-s'#130'rie (CH340 ou CH341 le plus souvent, parfois FTDI ou');
  HL('  CP210x) ; le programme le pilote lui-m'#136'me par la couche USB');
  HL('  de GAMEPAD.DLL. Les flux en bloc exigent un contr'#147'leur EHCI');
  HL('  ou xHCI.');
  HL('  COM2, COM3, COM4 : port s'#130'rie 16550 (2F8h, 3E8h, 2E8h),');
  HL('  scrut'#130'. COM1 (3F8h) sert de console au noyau : '#133' '#130'viter.');
  HL('  Automatique : USB, puis COM2, COM3 et COM4, '#133' 115 200 puis');
  HL('  57 600 bauds ; le mod'#138'le est reconnu par GETVER.');
  HL('  D'#130'tecter (F5) relance la recherche ; D'#130'connecter la ferme.');
  HL('');
  HL('LECTURE');
  HL('  Interrogation : GETCPM et GETCPS chaque seconde (d'#130'faut).');
  HL('  Battement : l''appareil envoie ses CPS chaque seconde');
  HL('  (HEARTBEAT1).');
  HL('');
  HL('AFFICHAGE');
  HL('  Cadran : '#130'chelle logarithmique de 0,01 '#230'Sv/h '#133' 10 Sv/h,');
  HL('  anneau aux couleurs des zones, trait bleu = seuil d''alarme,');
  HL('  triangle rouge = maximum de la session.');
  HL('  A gauche : rep'#138'res concrets (fond naturel, avion, AIEA...).');
  HL('  A droite : d'#130'bit, CPM, CPS, niveau et conseil, moyennes');
  HL('  sur 1 min, 10 min et 1 h, maximum, dose et dur'#130'e.');
  HL('  Historique : 5 min, 1 h ou 24 h, '#130'chelle log ou lin'#130'aire,');
  HL('  fond aux couleurs des zones, seuil d''alarme en tirets.');
  HL('  Unit'#130's : '#230'Sv/h, '#230'Gy/h, mR/h (1 mR/h = 10 '#230'Sv/h) ou CPM.');
  HL('');
  HL('ALARMES (Outils -> Alarmes...)');
  HL('  Seuil de d'#130'bit et seuil de dose ; voyant ALARME clignotant,');
  HL('  son (carte son par MDM, sinon haut-parleur) et journal des');
  HL('  '#130'v'#130'nements. Echap acquitte (le voyant reste allum'#130').');
  HL('');
  HL('ENREGISTREMENT (Fichier)');
  HL('  Journal CSV : date;heure;CPS;CPM;uSv/h;dose, une ligne par');
  HL('  seconde (virgule d'#130'cimale). Sur le CD, les fichiers vont');
  HL('  sur D:. Exporter : image BMP du tableau de bord.');
  HL('  Copier (Ctrl+C) : les mesures en texte (presse-papiers).');
  HL('');
  HL('APPAREIL');
  HL('  Informations : version, num'#130'ro de s'#130'rie, pile, horloge,');
  HL('  temp'#130'rature, gyroscope, '#130'talonnage (GETCFG).');
  HL('  Mettre '#133' l''heure : SETDATETIME avec l''heure du PC.');
  HL('  Lire l''historique : m'#130'moire de l''appareil (SPIR), en CSV.');
  HL('');
  HL('D'#144'MONSTRATION : appareil simul'#130' (loi de Poisson) : fond');
  HL('  naturel, source qui s''approche, ou incident grave (jusqu'''#133);
  HL('  200 mSv/h).');
  HL('');
  HL('LIGNE DE COMMANDE :');
  HL('  GEIGER [/DEMO] [/COM2|/COM3|/COM4] [/USB] [/TEST]');
  HL('  /TEST : essais sans fen'#136'tre, r'#130'sultats sur COM1.');
  HL('');
  HL('TOUCHES : F1 aide, F5 d'#130'tecter, F3 quitter, Echap acquitter,');
  HL('  Ctrl+C copier les mesures.');
  HL('');
  HL('Un compteur Geiger grand public mesure surtout les gamma ; il');
  HL('ne remplace pas un dosim'#138'tre '#130'talonn'#130' ni les consignes');
  HL('des autorit'#130's. Un tube satur'#130' (tr'#138's fort d'#130'bit) peut');
  HL('afficher MOINS que la r'#130'alit'#130'.');
  ShowList('Utilisation du Compteur Geiger');
End;

Procedure HelpProto;
Begin
  HlN := 0;
  HL('PROTOCOLE DES COMPTEURS GQ GMC (RFC1201 et RFC1801)');
  HL('Commandes ASCII <NOM>>, 8 bits, sans parit'#130', 1 bit d''arr'#136't.');
  HL('');
  HL('<GETVER>>      mod'#138'le et version, ex. "GMC-500+Re 2.42"');
  HL('<GETCPM>>      CPM : 2 octets (300, 320) ou 4 (500+, 600+)');
  HL('<GETCPS>>      CPS : idem ; sur 2 octets, 14 bits utiles');
  HL('<HEARTBEAT1>>  l''appareil envoie ses CPS chaque seconde');
  HL('<HEARTBEAT0>>  arr'#136't du battement (sans r'#130'ponse)');
  HL('<GETSERIAL>>   num'#130'ro de s'#130'rie, 7 octets');
  HL('<GETVOLT>>     pile : 1 octet en 1/10 V, ou "4.1v" (500, 600)');
  HL('<GETDATETIME>> AA MM JJ HH MM SS + AAh');
  HL('<SETDATETIME>> + 6 octets ; r'#130'ponse AAh');
  HL('<GETTEMP>>     entier, d'#130'cimale, signe, AAh');
  HL('<GETGYRO>>     X, Y, Z sur 16 bits sign'#130's, AAh');
  HL('<GETCFG>>      configuration (256 ou 512 octets) : points');
  HL('               d'''#130'talonnage CPM / '#230'Sv/h (octets 8 '#133' 25)');
  HL('<SPIR a2a1a0 l1l0>> lecture de la m'#130'moire de l''historique');
  HL('');
  HL('HISTORIQUE : 55 AA 00 + date + 55 AA + mode (1 CPS/s,');
  HL('  2 CPM/min, 3 CPM/h) ; puis un octet par valeur ; 55 AA 01');
  HL('  + 2 octets pour une valeur > 255 ; 55 AA 02 + longueur +');
  HL('  note ; FFh = vide. Les 300E+, 320 et 320+ rendent un octet');
  HL('  de trop par bloc : le programme demande la longueur moins');
  HL('  un (comme GeigerLog).');
  HL('');
  HL('VITESSES : 57 600 bauds (GMC-300, 300E, 300E+) ; 115 200');
  HL('  (320, 500, 600, 800). Essai des deux en mode automatique.');
  HL('');
  HL('CONVERTISSEURS USB-S'#144'RIE PILOT'#144'S PAR LE PROGRAMME');
  HL('  CH340/CH341 (1A86:7523, 5523) : requ'#136'tes 5Fh, A1h, 9Ah');
  HL('    (registres 1312h vitesse, 2518h format), A4h (DTR, RTS).');
  HL('  FTDI FT232 (0403:6001) : requ'#136'tes 0 (reset), 3 (diviseur),');
  HL('    4 (8N1), 2 (flux), 1 (DTR, RTS), 9 (latence) ; 2 octets');
  HL('    d'''#130'tat en t'#136'te de chaque paquet re'#135'u.');
  HL('  CP210x (10C4:EA60) : IFC_ENABLE, SET_BAUDRATE,');
  HL('    SET_LINE_CTL, SET_MHS (requ'#136'tes d''interface, type 41h).');
  HL('  Transferts en bloc par les flux USBSTR* de GAMEPAD.DLL.');
  HL('');
  HL('FACTEURS (CPM par '#230'Sv/h) : M4011 154 (300, 320, 500),');
  HL('  300S/320S 161,5, LND 7317 348 (600+), GMC-800 153,8 ;');
  HL('  GETCFG donne celui de l''appareil.');
  HL('Sources : documents RFC1201/RFC1801 de GQ Electronics,');
  HL('  GeigerLog, pygmc, pilotes ch341 et ftdi_sio de Linux.');
  ShowList('Protocole et liaisons');
End;

Procedure ShowEvents;
Var K, F : LongInt;
Begin
  HlN := 0;
  F := 0;
  If EvN > EVMAX Then F := EvN - EVMAX;
  If EvN - F > 170 Then F := EvN - 170;
  For K := F To EvN - 1 Do HL(EvTx[K Mod EVMAX]);
  If HlN = 0 Then HL('(aucun '#130'v'#130'nement)');
  ShowList('Journal des '#130'v'#130'nements');
End;

{ ==================================================================== }
{ Presse-papiers                                                        }
{ ==================================================================== }

Var
  ClipBuf : Array[0..2047] Of Byte;
  ClipLen : LongInt;

Procedure ClipAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If ClipLen < 2040 Then
    Begin
      ClipBuf[ClipLen] := Ord(S[K]);
      Inc(ClipLen);
    End;
  If ClipLen < 2040 Then
  Begin
    ClipBuf[ClipLen] := 13; ClipBuf[ClipLen + 1] := 10;
    ClipLen := ClipLen + 2;
  End;
End;

Procedure CopyMeasures;
Var U : Double;
Begin
  ClipLen := 0;
  GetNow;
  ClipAdd('Compteur Geiger - ' + DateStr(NowY, NowMo, NowD) + ' ' + TimeStr(NowH, NowMi, NowS));
  If DemoOn Then ClipAdd('Source : d'#130'monstration (' + DemoName + ')')
  Else ClipAdd('Appareil : ' + DvVer + ' sur ' + DvPort);
  If HaveData Then
  Begin
    U := UsvOf(CurCpm);
    ClipAdd('D'#130'bit : ' + FmtRate(U) + ' (' + ZNameM[ZoneOf(U)] + ')');
    ClipAdd('CPM : ' + IStr(RoundS(CurCpm)) + '  CPS : ' + IStr(LastCps) + '  facteur : ' + FmtR(Factor, 2));
    ClipAdd('Moyennes : 1 min ' + FmtRate(UsvOf(AvgCpm(60))) + ', 10 min ' + FmtRate(UsvOf(AvgCpm(600))) +
            ', 1 h ' + FmtRate(UsvOf(AvgCpm(3600))));
    ClipAdd('Maximum : ' + FmtRate(UsvOf(MaxCpm)));
    ClipAdd('Dose de la session : ' + FmtDose(DoseUsv) + ' en ' + FmtDur(Elapsed));
  End
  Else ClipAdd('Aucune mesure.');
  ClipBuf[ClipLen] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
    Note('Mesures copi'#130'es dans le presse-papiers.');
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MSubBegin : LongInt;
Begin
  MSubBegin := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MSubEnd(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := 0;
End;

Procedure MAdd(Style, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(0); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MSubBegin;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 90, '~Fichier');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_RECSTART, '~D'#130'marrer l''enregistrement...');
  MAdd(MIS_TEXT, CM_RECSTOP, '~Arr'#136'ter l''enregistrement');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_EXPGRAPH, 'Exporter le ~graphe (BMP)...');
  MAdd(MIS_TEXT, CM_EXPPANEL, 'Exporter le ~tableau de bord (BMP)...');
  MAdd(MIS_TEXT, CM_COPY, '~Copier les mesures' + Chr(9) + 'Ctrl+C');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_QUIT, '~Quitter' + Chr(9) + 'F3');
  MSubEnd(H1, 8);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 91, '~Appareil');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_CONNECT, '~Connexion...');
  MAdd(MIS_TEXT, CM_DETECT, '~D'#130'tecter' + Chr(9) + 'F5');
  MAdd(MIS_TEXT, CM_DISCONNECT, 'D'#130'co~nnecter');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_INFO, '~Informations...');
  MAdd(MIS_TEXT, CM_SETTIME, '~Mettre '#133' l''heure');
  MAdd(MIS_TEXT, CM_HIST, 'Lire l''~historique...');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_DEMO0, 'D'#130'monstration : ~fond naturel');
  MAdd(MIS_TEXT, CM_DEMO0 + 1, 'D'#130'monstration : ~source');
  MAdd(MIS_TEXT, CM_DEMO0 + 2, 'D'#130'monstration : incident ~grave');
  MSubEnd(H1, 11);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 92, 'Afficha~ge');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_UNIT0, '~'#230'Sv/h');
  MAdd(MIS_TEXT, CM_UNIT0 + 1, #230'~Gy/h');
  MAdd(MIS_TEXT, CM_UNIT0 + 2, 'm~R/h');
  MAdd(MIS_TEXT, CM_UNIT0 + 3, '~CPM');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_SCLOG, 'Graphe ~logarithmique');
  MAdd(MIS_TEXT, CM_SCLIN, 'Graphe lin'#130'~aire');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_DUR0, 'Dur'#130'e : ~5 minutes');
  MAdd(MIS_TEXT, CM_DUR0 + 1, 'Dur'#130'e : 1 ~heure');
  MAdd(MIS_TEXT, CM_DUR0 + 2, 'Dur'#130'e : 2~4 heures');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_CLICKS, 'C~lics du compteur (carte son)');
  MSubEnd(H1, 13);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 93, '~Outils');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_ALARMS, '~Alarmes...');
  MAdd(MIS_TEXT, CM_ACK, 'A~cquitter l''alarme' + Chr(9) + 'Echap');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_FACTOR, '~Facteur de conversion...');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_RESETDOSE, 'Remettre la ~dose '#133' z'#130'ro');
  MAdd(MIS_TEXT, CM_RESETALL, 'Remettre ~toutes les mesures '#133' z'#130'ro');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_EVENTS, '~Journal des '#130'v'#130'nements...');
  MSubEnd(H1, 9);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 94, 'A~ide');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_HELP, '~Utilisation' + Chr(9) + 'F1');
  MAdd(MIS_TEXT, CM_SCALE, #144'~chelle des dangers');
  MAdd(MIS_TEXT, CM_PROTO, '~Protocole et liaisons');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_ABOUT, '~A propos du Compteur Geiger');
  MSubEnd(H1, 5);
  MSubEnd(H0, 5);
  MenuW := WinCreateMenu(FrameW, LongInt(@MenuT));
End;

Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If MenuW = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy := WinSendMsg(MenuW, MM_SETITEMATTR, Mk2(Id, 1), Mk2(Mask, V));
End;

Procedure CheckAll;
Var K : LongInt; Con : Boolean;
Begin
  For K := 0 To 3 Do MAttr(CM_UNIT0 + K, MIA_CHECKED, UnitSel = K);
  MAttr(CM_SCLOG, MIA_CHECKED, ScaleLin = 0);
  MAttr(CM_SCLIN, MIA_CHECKED, ScaleLin = 1);
  For K := 0 To 2 Do MAttr(CM_DUR0 + K, MIA_CHECKED, DurSel = K);
  For K := 0 To 2 Do MAttr(CM_DEMO0 + K, MIA_CHECKED, DemoOn And (DemoSc = K));
  MAttr(CM_CLICKS, MIA_CHECKED, Clicks);
  MAttr(CM_CLICKS, MIA_DISABLED, MdmFn = 0);
  MAttr(CM_RECSTART, MIA_DISABLED, RecOn);
  MAttr(CM_RECSTOP, MIA_DISABLED, Not RecOn);
  Con := (CmState = ST_ON) And Not DemoOn;
  MAttr(CM_INFO, MIA_DISABLED, Not Con And Not DemoOn);
  MAttr(CM_SETTIME, MIA_DISABLED, Not Con);
  MAttr(CM_HIST, MIA_DISABLED, Not Con);
  MAttr(CM_DISCONNECT, MIA_DISABLED, (CmState = ST_OFF) And Not DemoOn);
  MAttr(CM_ACK, MIA_DISABLED, Not AlarmOn Or AlarmAck);
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure About;
Begin
  { le message tient dans une chaine courte (255 caracteres au plus) }
  Dummy := ShowMsg('Compteur Geiger pour OS2-Zero' + #10 +
                   'Compteurs GQ GMC-300E, 320, 500+, 600+, 800... par USB (CH340, FTDI, CP210x) ou port s'#130'rie ; ' +
                   'd'#130'monstration int'#130'gr'#130'e.' + #10 +
                   #144'chelle des dangers : UNSCEAR, CIPR 103, AIEA.' + #10 +
                   'Sylvain Maltais - www.gladir.com/os2-0', AppName, MB_OK Or MB_INFORMATION);
End;

Procedure Command(C : LongInt);
Var P : String; Ok : Boolean;
Begin
  Case C Of
    CM_RECSTART :
      If Not RecOn Then
      Begin
        P := RecPath;
        If FileBox('Enregistrer les mesures (CSV)', 'CSV', True, P) Then
        Begin
          If RecOpen(P) Then
          Begin
            AddEvNow('Enregistrement : ' + P);
            Note('Enregistrement dans ' + P);
          End
          Else Dummy := ShowMsg('Impossible d'''#130'crire ' + P + '.', AppName, MB_OK Or MB_ICONERROR);
          SaveIni;
        End;
      End;
    CM_RECSTOP :
      If RecOn Then
      Begin
        AddEvNow('Fin de l''enregistrement : ' + IStr(RecLines) + ' lignes');
        Note('Enregistrement termin'#130' : ' + IStr(RecLines) + ' lignes dans ' + RecPath);
        RecClose;
      End;
    CM_EXPGRAPH, CM_EXPPANEL :
      Begin
        If C = CM_EXPGRAPH Then P := 'GEIGRAPH.BMP' Else P := 'GEIGER.BMP';
        If LastDir <> '' Then P := LastDir + P Else P := DefDir + P;
        If FileBox('Exporter une image (BMP)', 'BMP', True, P) Then
        Begin
          RenderAll;
          If C = CM_EXPGRAPH Then Ok := SaveBmp(P, 200, 266, IW, 400) Else Ok := SaveBmp(P, 0, 0, IW, IH);
          If Ok Then
          Begin
            Note('Image enregistr'#130'e : ' + P);
            AddEvNow('Image enregistr'#130'e : ' + P);
          End
          Else Dummy := ShowMsg('Impossible d'''#130'crire ' + P + '.', AppName, MB_OK Or MB_ICONERROR);
          SaveIni;
        End;
      End;
    CM_COPY : CopyMeasures;
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_CONNECT : ConnectDialog;
    CM_DETECT :
      Begin
        If CxSel = CX_DEMO Then CxSel := CX_AUTO;
        StartConnect(CxSel);
      End;
    CM_DISCONNECT : Disconnect;
    CM_INFO : InfoDialog;
    CM_SETTIME : SetTimeCmd;
    CM_HIST : HistDialog;
    CM_DEMO0, CM_DEMO0 + 1, CM_DEMO0 + 2 :
      Begin
        StartDemo(C - CM_DEMO0);
        CxSel := CX_DEMO;
        SaveIni;
      End;
    CM_UNIT0, CM_UNIT0 + 1, CM_UNIT0 + 2, CM_UNIT0 + 3 :
      Begin
        UnitSel := C - CM_UNIT0; SaveIni;
      End;
    CM_SCLOG : Begin ScaleLin := 0; SaveIni; End;
    CM_SCLIN : Begin ScaleLin := 1; SaveIni; End;
    CM_DUR0, CM_DUR0 + 1, CM_DUR0 + 2 :
      Begin
        DurSel := C - CM_DUR0; SaveIni;
      End;
    CM_CLICKS :
      Begin
        Clicks := Not Clicks; SaveIni;
      End;
    CM_ALARMS : AlarmDialog;
    CM_ACK :
      If AlarmOn And Not AlarmAck Then
      Begin
        AlarmAck := True;
        AddEvNow('Alarme acquitt'#130'e');
      End;
    CM_FACTOR : FactorDialog;
    CM_RESETDOSE :
      Begin
        AddEvNow('Dose remise '#133' z'#130'ro (' + FmtDose(DoseUsv) + ')');
        DoseUsv := 0;
        If HaveData Then CheckAlarm;
      End;
    CM_RESETALL :
      Begin
        AddEvNow('Mesures remises '#133' z'#130'ro');
        ResetMeasures;
      End;
    CM_EVENTS : ShowEvents;
    CM_HELP : HelpUse;
    CM_SCALE : ScaleWindow;
    CM_PROTO : HelpProto;
    CM_ABOUT : About;
  End;
  CheckAll;
  NeedFull := True;
End;

{ ==================================================================== }
{ Minuterie (100 ms) : mesures, aiguille, clignotement, dessin          }
{ ==================================================================== }

Function CanDraw : Boolean;
Var Cap : LongInt;
Begin
  CanDraw := False;
  If ModalDepth > 0 Then Exit;
  Cap := WinQueryCapture(HWND_DESKTOP);
  { un menu ouvert a la capture de la souris ; WM_MENUEND peut manquer }
  If (MenuUp <> 0) And (Cap = 0) Then
  Begin
    Inc(MenuStale);
    If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> Client)) Then Exit;
  CanDraw := True;
End;

Procedure BuildStatus;
Var S, R : String;
Begin
  If (StatusMsg <> '') And (GetTickCount - StatusT < 6000) Then
  Begin
    StatusS := StatusMsg;
    Exit;
  End;
  StatusMsg := '';
  If RecOn Then R := ' | ENR ' + IStr(RecLines) Else R := '';
  If HistState = 1 Then
    S := 'Lecture de l''historique : ' + IStr(HistPos Div 1024) + ' / ' + IStr(HistTot Div 1024) + ' Ko (Echap : arr'#136'ter)'
  Else If DemoOn Then S := 'D'#130'monstration : ' + DemoName + ' (simulation, aucun appareil)' + R
  Else
    Case CmState Of
      ST_ON :
        Begin
          S := SrcTag + ' ' + IStrK(DvBaud);
          If ReadMode = 1 Then S := S + ' | battement' Else S := S + ' | 1 s';
          S := S + ' | ' + LastX + R;
        End;
      ST_SEARCH : S := CmMsg;
      ST_FAIL : S := CmMsg + ' F5 : r'#130'essayer';
      ST_LOST : S := 'Liaison perdue (' + SrcTag + ') : ' + LastX + R;
    Else
      S := 'D'#130'connect'#130'. Appareil -> Connexion... ou D'#130'tecter (F5).' + R;
    End;
  StatusS := S;
End;

Procedure Tick;
Var Hp, K, N, Ob : LongInt; Moved : Boolean; T : Double;
Begin
  Inc(Ticks);
  { evenements du fil de communication }
  While TvR <> TvW Do
  Begin
    AddEv(TvTx[TvR And 31]);
    Inc(TvR);
  End;
  { mesures }
  If DemoOn Then DemoTick
  Else
  Begin
    N := 0;
    While (SqRd <> SqWr) And (N < 128) Do
    Begin
      K := SqRd And 127;
      If (SqCps[K] >= 0) And (SqCps[K] < 10000000) Then OnSample(SqCps[K], SqCpm[K], SqHas[K] <> 0);
      Inc(SqRd);
      Inc(N);
    End;
  End;
  { changement d'etat de la liaison }
  If (CmState <> LastSt) Or (DvInfoSeq <> LastSeq) Then
  Begin
    If (CmState = ST_ON) And (LastSt <> ST_ON) And (LastSt <> ST_LOST) Then ApplyFactor;
    If DvInfoSeq <> LastSeq Then ApplyFactor;
    LastSt := CmState; LastSeq := DvInfoSeq;
    SetTitle;
    CheckAll;
    NeedFull := True;
  End;
  { informations demandees : la boite revient quand le fil a repondu }
  If (InfoKind <> 0) And ((DvInfoSeq <> InfoWait) Or (GetTickCount - InfoWaitT > 8000)) And (ModalDepth = 0) Then
  Begin
    K := InfoKind;
    InfoKind := 0;
    If K = 1 Then Dummy := WinPostMsg(Client, WM_COMMAND, CM_INFO, 0)
    Else If DvSetOk = 1 Then Note('Appareil mis '#133' l''heure.')
    Else Note('La mise '#133' l''heure a '#130'chou'#130'.');
  End;
  If (HistState >= 2) And Not HistShown And (ModalDepth = 0) Then HistResult;
  { son de l'alarme }
  If AlarmOn And AlarmSound And Not AlarmAck And (GetTickCount - NextAlarmSnd >= 0) Then
  Begin
    SndAlarm := 1;
    NextAlarmSnd := GetTickCount + 2000;
  End;
  { aiguille amortie }
  Moved := False;
  If HaveData Then NeedleT := Log10P(UsvOf(CurCpm)) Else NeedleT := DLMIN;
  If NeedleT < DLMIN Then NeedleT := DLMIN;
  If NeedleT > DLMAX Then NeedleT := DLMAX;
  T := NeedleT - NeedleL;
  If Abs(T) > 0.004 Then
  Begin
    NeedleL := NeedleL + T * 0.35;
    If Abs(NeedleT - NeedleL) < 0.004 Then NeedleL := NeedleT;
    Moved := True;
  End;
  Ob := Blink;
  Blink := Ticks Div 5;
  If (Ticks Mod 10) = 0 Then BuildStatus;
  If Not CanDraw Then Exit;
  Hp := WinGetPS(Client);
  If Hp = 0 Then Exit;
  If NeedFull Or ((Ticks Mod 10) = 0) Then
  Begin
    NeedFull := False;
    BuildStatus;
    RenderAll;
    Blit(Hp, 0, 0, IW, IH);
  End
  Else
  Begin
    If Moved Then
    Begin
      DrawDial;
      Blit(Hp, DX0, DY0, DX0 + DWW, DY0 + DHH);
    End;
    If (Ob <> Blink) And AlarmOn Then
    Begin
      DrawHeader;
      DrawLevel;
      Blit(Hp, 0, 0, IW, 23);
      Blit(Hp, 440, 99, IW, 157);
    End;
  End;
  Dummy := WinReleasePS(Hp);
End;

Procedure TimerOn;
Begin
  If Not TimerRun Then Dummy := WinStartTimer(Hab, Client, 1, 100);
  TimerRun := True;
End;

Procedure TimerOff;
Begin
  If TimerRun Then Dummy := WinStopTimer(Hab, Client, 1);
  TimerRun := False;
End;

Procedure PaintAll(H : LongInt);
Var Hp : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hp := WinBeginPaint(H, 0, 0);
  If Hp = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  If (Rc[2] > IW) Or (Rc[3] > IH) Then Dummy := WinFillRect(Hp, LongInt(@Rc), CLR_PALEGRAY);
  If ModalDepth = 0 Then RenderAll;
  Blit(Hp, 0, 0, IW, IH);
  Dummy := WinEndPaint(Hp);
End;

Procedure Shutdown;
Var K : LongInt;
Begin
  TimerOff;
  RecClose;
  SaveIni;
  RqQuit := 1;
  SndQuit := 1;
  K := 0;
  While ((ThrAlive <> 0) Or (SndAlive <> 0)) And (K < 150) Do
  Begin
    Dummy := DosSleep(20);
    Inc(K);
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, K, C : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Rc[3] := 0;
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CliH := Rc[3];
        If CliH < 1 Then CliH := IH;
      End;
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_TIMER : Tick;
    WM_INITMENU :
      Begin
        MenuUp := 1; MenuStale := 0;
        CheckAll;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_MENUEND :
      Begin
        MenuUp := 0;
        NeedFull := True;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_COMMAND :
      Begin
        MenuUp := 0;
        Command(Lo16(Mp1));
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        MainProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1);
        MainProc := 1;
        If (Fl And KC_KEYUP) = 0 Then
        Begin
          K := Hi16(Mp2); C := Lo16(Mp2);
          If ((Fl And KC_CTRL) <> 0) And ((Fl And KC_VIRTUALKEY) = 0) And
             ((C = 3) Or (C = Ord('c')) Or (C = Ord('C'))) Then Command(CM_COPY)
          Else If (Fl And KC_VIRTUALKEY) <> 0 Then
          Begin
            Case K Of
              VK_F1 : Command(CM_HELP);
              VK_F3 : Command(CM_QUIT);
              VK_F5 : Command(CM_DETECT);
              VK_ESC :
                If HistState = 1 Then HistCancel := 1
                Else Command(CM_ACK);
            Else
              MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
            End;
          End
          Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        End;
      End;
    WM_CLOSE :
      Begin
        Shutdown;
        Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ /TEST : essais sans fenetre, resultats sur COM1                       }
{ ==================================================================== }

Var
  TOk, TFail : LongInt;

Procedure Chk(Name : String; Ok : Boolean; Got : String);
Begin
  If Ok Then
  Begin
    Inc(TOk);
    ComLog('OK     ' + Name + ' : ' + Got);
  End
  Else
  Begin
    Inc(TFail);
    ComLog('ECHEC  ' + Name + ' : ' + Got);
  End;
End;

Function Near(A, B, Tol : Double) : Boolean;
Begin
  Near := Abs(A - B) <= Tol;
End;

Procedure SetB(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
End;

Procedure RunTests;
Var B : Array[0..255] Of Byte; M, N, K, Sum : LongInt; V, C, U, T : Double; S : String;
Begin
  TOk := 0; TFail := 0;
  ComLog('');
  ComLog('GEIGER /TEST : Compteur Geiger, essais du moteur');
  ComLog('--- Conversion CPM -> uSv/h selon le modele ---');
  For M := 1 To NMODEL - 1 Do
  Begin
    Factor := ModFactor[M];
    ComLog('  ' + PadR(ModName[M], 22) + ' facteur ' + PadL(FmtR(Factor, 2), 7) + ' : 100 CPM = ' +
           FmtR(UsvOf(100), 4) + ' uSv/h ; 1 000 CPM = ' + FmtR(UsvOf(1000), 3) + ' uSv/h');
  End;
  Factor := 154.0;
  Chk('M4011 : 154 CPM = 1 uSv/h', Near(UsvOf(154), 1.0, 1.0E-9), FmtR(UsvOf(154), 4));
  Factor := 348.0;
  Chk('LND 7317 : 348 CPM = 1 uSv/h', Near(UsvOf(348), 1.0, 1.0E-9), FmtR(UsvOf(348), 4));
  Factor := 154.0;
  UnitSel := 2;
  Chk('mR/h : 1 540 CPM = 1 mR/h', Near(UnitOf(1540), 1.0, 1.0E-9), FmtRate(UsvOf(1540)));
  UnitSel := 0;
  Chk('Prefixe mSv/h', FmtRate(1500.0) = '1,50 mSv/h', FmtRate(1500.0));
  Chk('Prefixe Sv/h', FmtRate(2.0E6) = '2,00 Sv/h', FmtRate(2.0E6));
  Chk('Dose en mSv', FmtDose(1234.0) = '1,23 mSv', FmtDose(1234.0));

  ComLog('--- Decodage des reponses ---');
  B[0] := $00; B[1] := $1C;
  Chk('GETCPM 2 octets 00 1C', DecCount(PBytes(@B), 2, False) = 28, IStr(DecCount(PBytes(@B), 2, False)));
  B[0] := $80; B[1] := $1C;
  Chk('GETCPS 2 octets 80 1C (14 bits)', DecCount(PBytes(@B), 2, True) = 28, IStr(DecCount(PBytes(@B), 2, True)));
  B[0] := $00; B[1] := $01; B[2] := $E2; B[3] := $40;
  Chk('GETCPM 4 octets 00 01 E2 40', DecCount(PBytes(@B), 4, False) = 123456, IStr(DecCount(PBytes(@B), 4, False)));
  M := ModelFromVer('GMC-500+Re 2.42', N);
  Chk('GETVER GMC-500+Re 2.42', (M = 5) And (N = 4) And Near(FwOf('GMC-500+Re 2.42'), 2.42, 0.001),
      ModName[M] + ', ' + IStr(N) + ' octets, version ' + FmtR(FwOf('GMC-500+Re 2.42'), 2));
  M := ModelFromVer('GMC-300Re 4.54', N);
  Chk('GETVER GMC-300Re 4.54', (M = 2) And (N = 2), ModName[M] + ', ' + IStr(N) + ' octets');
  M := ModelFromVer('GMC-300Re 3.20', N);
  Chk('GETVER GMC-300Re 3.20', (M = 1) And (N = 2), ModName[M] + ', ' + IStr(N) + ' octets');
  M := ModelFromVer('GMC-320+V5?RRe 5.73', N);
  Chk('GETVER GMC-320+V5 (octet nul)', (M = 3) And (N = 2), ModName[M] + ', ' + ModelOfVer('GMC-320+V5?RRe 5.73'));
  M := ModelFromVer('GMC-600+Re 2.52', N);
  Chk('GETVER GMC-600+Re 2.52', (M = 6) And (N = 4), ModName[M] + ', ' + IStr(N) + ' octets');
  M := ModelFromVer('GMC-600Re 1.10', N);
  Chk('GETVER GMC-600Re 1.10', (M = 6) And (N = 2), ModName[M] + ', ' + IStr(N) + ' octets');
  M := ModelFromVer('GMC-500Re 1.08', N);
  Chk('GETVER GMC-500Re 1.08', (M = 5) And (N = 2), ModName[M] + ', ' + IStr(N) + ' octets');
  M := ModelFromVer('GMC-800Re1.08', N);
  Chk('GETVER GMC-800Re1.08', (M = 7) And (N = 4), ModName[M] + ', ' + IStr(N) + ' octets');
  M := ModelFromVer('XYZ', N);
  Chk('GETVER inconnu', M = 0, IStr(M));
  B[0] := 18; B[1] := 4; B[2] := 19; B[3] := 12; B[4] := 57; B[5] := 59; B[6] := $AA;
  S := DecDateTime(PBytes(@B), 7);
  Chk('GETDATETIME 12 04 13 0C 39 3B AA', S = '2018-04-19 12:57:59', S);
  B[1] := 13;
  Chk('GETDATETIME invalide (mois 13)', DecDateTime(PBytes(@B), 7) = '', '(vide)');
  B[0] := $62;
  Chk('GETVOLT 1 octet 62h', Near(DecVolt(PBytes(@B), 1), 9.8, 0.001), FmtR(DecVolt(PBytes(@B), 1), 1) + ' V');
  SetB(LongInt(@B), '4.1v'#0);
  Chk('GETVOLT "4.1v"', Near(DecVolt(PBytes(@B), 5), 4.1, 0.001), FmtR(DecVolt(PBytes(@B), 5), 1) + ' V');
  B[0] := 25; B[1] := 3; B[2] := 0; B[3] := $AA;
  Chk('GETTEMP 19 03 00 AA', DecTemp(PBytes(@B), 4, T) And Near(T, 25.3, 0.001), FmtR(T, 1));
  B[0] := 5; B[1] := 0; B[2] := 1; B[3] := $AA;
  Chk('GETTEMP 05 00 01 AA (negatif)', DecTemp(PBytes(@B), 4, T) And Near(T, -5.0, 0.001), FmtR(T, 1));
  B[0] := $FF; B[1] := $F6; B[2] := $00; B[3] := $64; B[4] := $01; B[5] := $00; B[6] := $AA;
  S := DecGyro(PBytes(@B), 7);
  Chk('GETGYRO', S = 'X -10  Y 100  Z 256', S);
  B[0] := $F4; B[1] := $88; B[2] := $00; B[3] := $1A; B[4] := $2B; B[5] := $3C; B[6] := $4D;
  S := DecSerial(PBytes(@B), 7);
  Chk('GETSERIAL', S = 'F488001A2B3C4D', S);
  FillChar(B, SizeOf(B), 0);
  B[8] := 0; B[9] := 100; B[10] := $3F; B[11] := $26; B[12] := $66; B[13] := $66;
  V := CfgFactor(PBytes(@B), 256, 0, True, C, U);
  Chk('GETCFG 100 CPM = 0,65 uSv/h (BE)', Near(U, 0.65, 0.0001) And Near(V, 153.846, 0.01),
      FmtR(C, 0) + ' CPM = ' + FmtR(U, 4) + ' -> ' + FmtR(V, 2));
  B[10] := $66; B[11] := $66; B[12] := $26; B[13] := $3F;
  V := CfgFactor(PBytes(@B), 256, 0, False, C, U);
  Chk('GETCFG reel petit-boutiste (300)', Near(U, 0.65, 0.0001), FmtR(U, 4));

  ComLog('--- Pilotes USB-serie ---');
  Chk('CH341 115 200 bauds', Ch341Reg(115200) = $CC83, HexN(Ch341Reg(115200), 4));
  Chk('CH341 57 600 bauds', Ch341Reg(57600) = $9883, HexN(Ch341Reg(57600), 4));
  Chk('CH341 9 600 bauds', Ch341Reg(9600) = $B282, HexN(Ch341Reg(9600), 4));
  Chk('FTDI 115 200 bauds', FtdiDiv(115200) = 26, HexN(FtdiDiv(115200), 4));
  Chk('FTDI 57 600 bauds', FtdiDiv(57600) = $C034, HexN(FtdiDiv(57600), 4));
  Chk('FTDI 9 600 bauds', FtdiDiv(9600) = $4138, HexN(FtdiDiv(9600), 4));
  Chk('Puces reconnues', (ChipOf($1A86, $7523) = CH_CH34X) And (ChipOf($0403, $6001) = CH_FTDI) And
      (ChipOf($10C4, $EA60) = CH_CP210X) And (ChipOf($046D, $C077) = 0), '1A86:7523 0403:6001 10C4:EA60');

  ComLog('--- Echelle des dangers ---');
  Chk('0,1 uSv/h -> Normal', ZoneOf(0.1) = 0, ZNameM[ZoneOf(0.1)]);
  Chk('0,5 uSv/h -> Legerement eleve', ZoneOf(0.5) = 1, ZNameM[ZoneOf(0.5)]);
  Chk('5 uSv/h -> Eleve', ZoneOf(5.0) = 2, ZNameM[ZoneOf(5.0)]);
  Chk('50 uSv/h -> Tres eleve', ZoneOf(50.0) = 3, ZNameM[ZoneOf(50.0)]);
  Chk('500 uSv/h -> Dangereux', ZoneOf(500.0) = 4, ZNameM[ZoneOf(500.0)]);
  Chk('5 mSv/h -> Tres dangereux', ZoneOf(5000.0) = 5, ZNameM[ZoneOf(5000.0)]);
  Chk('200 mSv/h -> Danger de mort', ZoneOf(2.0E5) = 6, ZNameM[ZoneOf(2.0E5)]);
  Chk('Limite 1 uSv/h -> Eleve', ZoneOf(1.0) = 2, ZNameM[ZoneOf(1.0)]);
  Chk('Repere 2,5 uSv/h -> ligne 1 uSv/h', RefRow(2.5) = 8, RefTxt[RefRow(2.5)]);
  Chk('Repere 4 uSv/h -> ligne 3 uSv/h (avion)', RefRow(4.0) = 7, RefTxt[RefRow(4.0)]);

  ComLog('--- Statistiques ---');
  Factor := 154.0;
  StatReset;
  For K := 1 To 120 Do StatAdd(1, 0, False);
  Chk('120 s a 1 CPS : moyenne 1 min', Near(AvgCpm(60), 60.0, 0.001), FmtR(AvgCpm(60), 2) + ' CPM');
  Chk('120 s a 1 CPS : moyenne 10 min', Near(AvgCpm(600), 60.0, 0.001), FmtR(AvgCpm(600), 2) + ' CPM');
  Chk('Estimation rapide stable', Near(CurCpm, 60.0, 0.001), FmtR(CurCpm, 2) + ' CPM');
  For K := 1 To 10 Do StatAdd(50, 0, False);
  Chk('Saut 1 -> 50 CPS : estimation rapide', CurCpm > 2000.0, FmtR(CurCpm, 0) + ' CPM (moy. 1 min ' +
      FmtR(AvgCpm(60), 0) + ')');
  StatReset;
  For K := 1 To 3600 Do StatAdd(2 + (K Mod 3), 154, True);
  Chk('1 h a 154 CPM (facteur 154) : dose 1 uSv', Near(DoseUsv, 1.0, 0.0001), FmtR(DoseUsv, 5) + ' uSv');
  Chk('Maximum', Near(MaxCpm, 154.0, 0.001), FmtR(MaxCpm, 1));
  Chk('Moyenne 1 h (CPS)', Near(AvgCpm(3600), 180.0, 0.1), FmtR(AvgCpm(3600), 2) + ' CPM');
  Chk('Historique par minute', (MinN = 60) And Near(MinCpm[(MinHead + HMIN - 1) Mod HMIN], 154.0, 0.001),
      IStr(MinN) + ' minutes');
  S := CsvLine('2026-12-21', '10:00:00', 3, 154, 1.0, 0.5);
  Chk('Ligne CSV', S = '2026-12-21;10:00:00;3;154;1,0000;0,5000', S);

  ComLog('--- Historique (SPIR) ---');
  FillChar(B, SizeOf(B), $FF);
  B[0] := $55; B[1] := $AA; B[2] := 0; B[3] := 18; B[4] := 4; B[5] := 19; B[6] := 12; B[7] := 0; B[8] := 0;
  B[9] := $55; B[10] := $AA; B[11] := 2;
  B[12] := 20; B[13] := 25; B[14] := $55; B[15] := $AA; B[16] := 1; B[17] := $01; B[18] := $2C; B[19] := 30;
  B[20] := $55; B[21] := $AA; B[22] := 2; B[23] := 3; B[24] := Ord('a'); B[25] := Ord('b'); B[26] := Ord('c');
  B[27] := 40;
  HrOut := 0;
  HistParse(PBytes(@B), 256, False);
  Chk('SPIR : valeurs', (HrN = 5) And (HrMax = 300) And (HrMin = 20) And (HrNotes = 1),
      IStr(HrN) + ' valeurs, min ' + IStr(HrMin) + ', max ' + IStr(HrMax) + ', ' + IStr(HrNotes) + ' note');
  Chk('SPIR : dates', (HrFirst = '2018-04-19 12:00:00') And (HrLast = '2018-04-19 12:04:00'), HrFirst + ' .. ' + HrLast);

  ComLog('--- Demonstration ---');
  Chk('Fond naturel', Near(DemoRate(0, 100), 0.14, 0.0001), FmtRate(DemoRate(0, 100)));
  Chk('Source au plus pres', DemoRate(1, 150) > 30.0, FmtRate(DemoRate(1, 150)));
  Chk('Incident grave au maximum', Near(DemoRate(2, 220), 200000.0, 1.0), FmtRate(DemoRate(2, 220)));
  RndS := 12345;
  Sum := 0;
  For K := 1 To 4000 Do Sum := Sum + Poisson(5.0);
  Chk('Poisson lambda 5 (moyenne)', Near(Sum / 4000.0, 5.0, 0.2), FmtR(Sum / 4000.0, 3));
  Sum := 0;
  For K := 1 To 4000 Do Sum := Sum + Poisson(400.0);
  Chk('Poisson lambda 400 (moyenne)', Near(Sum / 4000.0, 400.0, 2.0), FmtR(Sum / 4000.0, 2));
  { affichage : comptes abreges et graduations a prefixe SI }
  Chk('Afficheur 12 345 CPM', CntStr(12345) = '12 345', CntStr(12345));
  Chk('Afficheur 655 k CPM', CntStr(655000) = '655 k', CntStr(655000));
  Chk('Afficheur 2,31 M CPM', CntStr(2310000) = '2,31 M', CntStr(2310000));
  Chk('Afficheur 14,1 M CPM', CntStr(14120556) = '14,1 M', CntStr(14120556));
  Chk('Graduation 100 milli', SiLab(-1) = '100'#1, SiLab(-1));
  Chk('Graduation 1 micro', SiLab(-6) = '1'#230, SiLab(-6));
  Chk('Graduation 10 nano', SiLab(-8) = '10'#2, SiLab(-8));
  Chk('Graduation 1 et 10 kilo', (SiLab(0) = '1') And (SiLab(4) = '10'#3), SiLab(0) + ' ' + SiLab(4));

  ComLog('');
  ComLog('GEIGER /TEST : ' + IStr(TOk + TFail) + ' essais, ' + IStr(TOk) + ' reussis, ' + IStr(TFail) + ' echecs');
  If TFail = 0 Then ComLog('GEIGER /TEST : OK') Else ComLog('GEIGER /TEST : ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K, D, Mp, Scw, Sch, E, Cmd : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, Arg : String;
  Help : Boolean;

BEGIN
  FpuQuiet;
  Dummy := 0; Hab := 0; Hmq := 0; FrameW := 0; Client := 0; MenuW := 0;
  TestMode := False; Help := False; Cmd := -1;
  CxSel := CX_AUTO; BaudSel := 0; ModelSel := 0; ReadMode := 0; BytesSel := 0;
  RqConnect := 0; RqDisc := 0; RqInfo := 0; RqSetTime := 0; RqHist := 0; RqQuit := 0; HistCancel := 0;
  ThrAlive := 0; CmState := ST_OFF; CmFails := 0; CmMsg := '';
  DvClear; DvInfoSeq := 0; DvSetOk := 0; LastX := '-'; XchN := 0; XchErr := 0;
  SqWr := 0; SqRd := 0; TvW := 0; TvR := 0; HistState := 0; HistPos := 0; HistTot := 65536; HistLen := 0;
  HistBuf := Nil; RxH := 0; RxT := 0; Tr := TR_NONE; ComBase := 0; ComPortN := 0;
  GpMod := 0; UsbState := 0; UsbWaited := False; FHostCount := 0; FHostInfo := 0; FPortInfo := 0; UsbOpened := False; UsbRd := Nil; StIn := 0; StOut := 0; UsbHdl := 0; XGone := False;
  DemoOn := False; HaveData := False; ScaleLin := 0; DurSel := 0; UnitSel := 0;
  AlarmRateV := 10.0; AlarmDoseV := 1000.0; AlarmRateOn := True; AlarmDoseOn := False;
  AlarmSound := True; AlarmBlink := True; Clicks := False; AlarmOn := False; AlarmAck := False; AlarmWhy := '';
  Blink := 0; RecOn := False; RecH := 0; RecLines := 0; StatusS := ''; StatusMsg := ''; StatusT := 0;
  FactorMode := 0; FactorMan := 154.0; Factor := 154.0;
  DemoSc := 0; DemoT := 0; RndS := 2463534; EvN := 0;
  MdmFn := 0; SndAlarm := 0; SndClick := 0; SndAlive := 0; SndQuit := 0; NextAlarmSnd := 0;
  LastSt := -1; LastSeq := -1; NeedFull := True; InfoKind := 0; HistShown := True;
  Ticks := 0; ModalDepth := 0; MenuUp := 0; MenuStale := 0; WasActive := 0; TimerRun := False;
  LastTitle := ''; LastDir := ''; FbDirL := 0; FbFrame := 0; FbClient := 0; CliH := IH; HrOut := 0; HlN := 0;
  StatReset;
  NeedleL := DLMIN; NeedleT := DLMIN;
  { repertoire du programme : GEIGER.INI }
  ExeDir := ParamStr(0);
  K := Length(ExeDir);
  While (K > 0) And (ExeDir[K] <> '\') Do Dec(K);
  ExeDir := Copy(ExeDir, 1, K);
  If ExeDir = '' Then ExeDir := 'C:\';
  { fichiers ecrits : C: si ce n'est pas le CD-ROM, sinon D: }
  DefDir := 'C:\';
  D := 0; Mp := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Mp));
  If (KDisk(12, 0, 0) = 2) And (((Mp Shr 3) And 1) <> 0) Then DefDir := 'D:\';
  For K := 1 To ParamCount Do
  Begin
    Arg := UpStr(ParamStr(K));
    If Arg = '/TEST' Then TestMode := True
    Else If Arg = '/DEMO' Then Cmd := CX_DEMO
    Else If Arg = '/USB' Then Cmd := CX_USB
    Else If Arg = '/COM1' Then Cmd := CX_COM1
    Else If Arg = '/COM2' Then Cmd := CX_COM2
    Else If Arg = '/COM3' Then Cmd := CX_COM3
    Else If Arg = '/COM4' Then Cmd := CX_COM4
    Else If (Arg = '/?') Or (Arg = '-?') Or (Arg = '/H') Then Help := True;
  End;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  RecPath := DefDir + 'GEIGER.CSV';
  LoadIni;
  UpdateAlarmLimits;
  ApplyFactor;
  InitImage;
  BuildDial;
  MakeAlarm;
  MdmInit;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  If Help Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP,
                           Z('GEIGER [/DEMO] [/COM2|/COM3|/COM4] [/USB] [/TEST]' + #10 +
                             '/DEMO : d'#130'monstration ; /COMn, /USB : liaison avec le compteur ; ' +
                             '/TEST : essais sans fen'#136'tre, r'#130'sultats sur COM1.'),
                           Z2(AppName), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
    Halt(0);
  End;
  Dummy := WinRegisterClass(Hab, Z('GEIGER'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GeiDlg'), LongInt(@DlgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GeiFDlg'), LongInt(@FbProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GeiScale'), LongInt(@ScaleProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  FrameW := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GEIGER'), Z2(AppName), 0, 0, 0, LongInt(@Client));
  If FrameW = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := IW; Rc[3] := IH;
  Dummy := WinCalcFrameRect(FrameW, LongInt(@Rc), 0);
  Scw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sch := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  E := Scw - (Rc[2] - Rc[0]);
  If E < 0 Then E := 0;
  K := Sch - (Rc[3] - Rc[1]);
  If K < 0 Then K := 0;
  Dummy := WinSetWindowPos(FrameW, HWND_TOP, E Div 2, K Div 2, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  { fils de communication et du son }
  CommTid := 0; SndTid := 0;
  If DosCreateThread(LongInt(@CommTid), LongInt(@CommThread), 0, 0, 65536) <> 0 Then
    AddEvNow('Fil de communication impossible '#133' cr'#130'er');
  If DosCreateThread(LongInt(@SndTid), LongInt(@SndThread), 0, 0, 32768) <> 0 Then
    AddEvNow('Fil du son impossible '#133' cr'#130'er');
  AddEvNow('Compteur Geiger d'#130'marr'#130' ; facteur ' + FmtR(Factor, 2));
  { liaison de depart : ligne de commande, sinon le dernier choix }
  If Cmd < 0 Then Cmd := CxSel;
  If Cmd = CX_DEMO Then StartDemo(DemoSc)
  Else StartConnect(Cmd);
  CheckAll;
  TimerOn;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  TimerOff;
  Dummy := WinDestroyWindow(FrameW);
END.
