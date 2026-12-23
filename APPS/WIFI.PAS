{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: WIFI - WiFi : adaptateurs sans fil (802.11) du bus PCI et des
                cles USB reconnus avec le micrologiciel qu'ils exigeraient,
                etat reel de la connexion filaire (TCPIP32.DLL), et mode
                demonstration (reseaux simules : liste, signal, canaux,
                connexion) (dossier Outils reseau).
}

{ WIFI [/DEMO] [/USB] [/TEST [/CON]]

  Application de Presentation Manager (apparence d'OS/2 Warp 3 : menus
  Fichier, Reseaux, Affichage, Options et Aide avec mnemoniques, fenetre
  grise, onglets de carnet, boites de dialogue grises) pour le WiFi.

  Ce qui est reel et ce qui ne l'est pas
  --------------------------------------
  OS2-Zero n'a PAS ENCORE DE PILOTE 802.11 : le reseau passe par
  TCPIP32.DLL et les pilotes filaires scrutes (E1000, PCNET, ENA, XENNET).
  Le programme ne pretend donc jamais voir de reseau sans fil reel :
    - la DETECTION DES ADAPTATEURS est reelle : le bus PCI est lu (classe
      02h/80h "autre reseau", ou vivent presque toutes les cartes WiFi,
      classe 0Dh "sans fil", et une table d'identifiants connus : Intel
      8086h, Atheros/Qualcomm 168Ch/17CBh, Broadcom 14E4h, Realtek 10ECh,
      MediaTek 14C3h, Ralink 1814h, Marvell 11ABh/1B4Bh, Intersil 1260h) ;
      les cles USB sont reconnues par leur VID:PID (Realtek RTL8188/8192/
      8812/8811/8822, Atheros AR9271, Ralink et MediaTek RT2870/RT3070/
      RT5370/MT7601U/MT7610U/MT7612U, Broadcom, Marvell, modeles TP-Link,
      Netgear, ASUS, Edimax...). Pour chaque adaptateur : nom de la puce,
      bus et emplacement, identifiants, norme (802.11b/g a 802.11be), le
      pilote de reference (celui de Linux, pour situer la puce) et le
      MICROLOGICIEL qu'il exigerait ;
    - la CONNEXION ACTUELLE est reelle : l'etat de l'interface lan0 lu par
      TCPIPINFO (carte et pilote, adresse MAC, adresse IP, masque,
      passerelle, DNS, DHCP ou adresse fixe, bail, lien, trames) ;
    - le MODE DEMONSTRATION montre l'application avec des reseaux SIMULES
      (douze reseaux fictifs, un adaptateur fictif) : le titre de la
      fenetre, la barre d'etat (en jaune) et chaque panneau disent
      "demonstration" et "donnees simulees". Hors de ce mode, aucun reseau
      n'est jamais invente.

  Fenetre (632 x 420 points de surface utile, dans 640 x 480) : six
  onglets en haut (menu Affichage, Tab), le bouton Actualiser (F5) et le
  symbole WiFi ; une barre d'etat en bas.
    - Reseaux : la liste (SSID, BSSID, canal, bande 2,4/5 GHz, securite,
      signal en dBm et en barres ; un carre de couleur relie la ligne a sa
      courbe) ; un clic sur un titre de colonne trie par cette colonne, un
      second clic inverse l'ordre ; en bas, l'etat de la connexion (WiFi
      simulee et filaire reelle) et les boutons Se connecter, Deconnecter
      et Profils ;
    - Signal : la force du signal dans le temps (-100 a -30 dBm, 60 s ou
      5 min), une courbe par reseau, en couleur, avec la legende ; la
      courbe du reseau choisi est epaisse ;
    - Canaux : l'occupation des canaux 2,4 GHz (1 a 14, en MHz reels :
      chaque reseau est un trapeze de 20 ou 40 MHz) et 5 GHz (36 a 165,
      canaux de 20 MHz cote a cote, blocs de 40 et 80 MHz, zone DFS
      marquee) ; le canal le moins encombre est conseille (1, 6 ou 11 en
      2,4 GHz ; hors DFS d'abord en 5 GHz) ;
    - Details : tout sur le reseau choisi (frequence, largeur, norme,
      debit maximal, securite et chiffrement, signal actuel, minimum,
      maximum, moyenne, qualite, rapport signal/bruit, voisins de canal,
      profil enregistre) ;
    - Connexion : la connexion filaire reelle (TCPIP32.DLL) et, en mode
      demonstration, la connexion WiFi simulee et son journal ;
    - Adaptateurs : pilotes, adaptateurs WiFi trouves, cartes reseau et
      controleurs sans fil du bus PCI, controleurs USB vus sur le bus PCI
      (sans les toucher), cles USB (seulement apres la recherche USB).

  Cles USB : la recherche USB n'est faite QUE SUR DEMANDE (Options ->
  Chercher les cles USB WiFi, ou WIFI /USB), apres une confirmation. La
  pile USB d'OS2-Zero (GAMEPAD.DLL, chargee par DosLoadModule) prend les
  controleurs USB au BIOS (USBLEGSUP) : un clavier ou une souris USB que
  le BIOS emulait en PS/2 peut alors cesser de repondre jusqu'au
  redemarrage. Le bus PCI, lui, est seulement lu (espace de configuration
  par CF8h/CFCh) : c'est sans danger, et c'est ce qui montre deja les
  controleurs USB presents. GAMEPAD.DLL garde d'elle-meme les controleurs
  au BIOS quand le systeme demarre d'une cle USB lue par le BIOS.

  Se connecter (mode demonstration seulement) : une boite de dialogue a
  l'OS/2 (reseau, securite, signal, cle de securite dans un champ masque
  par des asterisques, case "Memoriser ce reseau") ; la longueur de la cle
  est verifiee (WEP : 5 ou 13 caracteres, 10 ou 26 chiffres hexadecimaux ;
  WPA2/WPA3-Personnel : 8 a 63 caracteres) puis la connexion est simulee
  (association, authentification : echange en 4 temps WPA2 ou SAE WPA3,
  adresse DHCP simulee). Aucune trame n'est emise. La cle n'est jamais
  copiee dans une chaine : seule sa longueur est gardee, le tampon et le
  champ sont effaces aussitot. Elle n'est ecrite NI dans C:\WIFI.INI, NI
  dans un journal, NI sur COM1. WPA2-Entreprise (802.1X) et les reseaux
  masques ne sont pas simules (message).

  C:\WIFI.INI : les profils (SSID, securite, bande, nombre de connexions,
  derniere connexion, demonstration) et les options ; JAMAIS de mot de
  passe : il est redemande a chaque connexion.

  Programme cooperatif : PM n'est pas preempte. Une minuterie de 250 ms
  fait avancer la connexion simulee et l'animation ; chaque seconde, le
  mode demonstration fait evoluer les signaux et un echantillon est pris
  pour le graphique (historique de 300 echantillons). TCPIP32.DLL n'est
  jamais appelee par le fil de la fenetre (TCPIPINFO peut attendre une
  configuration DHCP en cours) : un fil de travail (DosCreateThread) lit
  l'etat toutes les 2 s, sans chaines du runtime, et la fenetre le
  relit. Le dessin se fait dans une image de 632 x 420 points (16
  couleurs du VGA, police 8 x 16 lue par VioGetFont) recopiee par
  GpiDrawBits (seule la partie changee). Les minuteries sont arretees
  pendant qu'une boite est ouverte.

  Fichier -> Enregistrer la liste ecrit C:\WIFI.TXT (reseaux, details,
  adaptateurs, connexion). WIFI /TEST ecrit sur COM1 (ou la sortie
  standard avec /CON) : bus PCI, adaptateurs, etat TCPIP32, verification
  de la table des puces ; avec /USB la recherche USB ; avec /DEMO une
  demonstration de 30 s (liste, canaux, conseil) et une connexion simulee
  dont le profil (C:\WIFITEST.INI) est relu pour verifier qu'aucun mot de
  passe n'y est ecrit. }

Program Wifi;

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
  NViews = 6;
  { liste des reseaux }
  LX1 = 4; LY1 = 28; LX2 = 627; LY2 = 290;
  LHdr = 45; LRow0 = 64; LRows = 13;
  { colonnes (x du texte) }
  ColX : Array[0..5] Of LongInt = (24, 176, 316, 364, 428, 508);
  ColEnd : Array[0..5] Of LongInt = (172, 312, 360, 424, 504, 604);
  ColName : Array[0..5] Of String[10] = ('SSID', 'BSSID', 'Canal', 'Bande', 'S'#130'curit'#130, 'Signal');
  { bas de la page Reseaux }
  KX1 = 4; KY1 = 294; KX2 = 436; KY2 = 397;
  BX1 = 440; BY1 = 294; BX2 = 627; BY2 = 397;
  BtnX1 = 452; BtnX2 = 615;
  BtnY : Array[0..2] Of LongInt = (312, 340, 368);
  { graphique du signal }
  PX1 = 44; PX2 = 448; PY1 = 52; PY2 = 368;
  RTop = -30; RBot = -100;
  { graphiques des canaux }
  CX1 = 44; CX2 = 616;
  C24Y1 = 48; C24Y2 = 180;
  C5Y1 = 236; C5Y2 = 368;
  { vues de texte }
  TxtRows = 22; TxtY0 = 34; MaxLines = 700;

  MaxNet = 32;
  HistN = 300;
  MaxPd = 64;
  MaxUsb = 64;
  MaxAd = 24;
  MaxProf = 32;
  MaxCLog = 40;

  WM_PAINT = $0023; WM_COMMAND = $0020; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F; WM_CONTROL = $0030; WM_USER = $1000;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_QUERY = $10; MB_ICONEXCLAMATION = $20; MB_ICONINFO = $30;
  MB_MOVEABLE = $4000; MBID_OK = 1; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_UP = $16; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24; VK_F9 = $28;

  { controles de la boite Se connecter }
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  EM_SETTEXTLIMIT = $0143; BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  ID_OK = 1; ID_CANCEL = 2; ID_HELP = 3; ID_PASS = 10; ID_SAVE = 11;
  CLR_PALEGRAY = 15;
  DlgW = 448; DlgH = 236;

  { commandes }
  cmSave = 100; cmQuit = 101;
  cmRefresh = 110; cmConnect = 111; cmDisconnect = 112; cmForget = 113; cmProfiles = 114; cmDemo = 115;
  cmView0 = 120;
  cmSort0 = 130; cmSortRev = 136; cmSpan60 = 137; cmSpan300 = 138;
  cmUsb = 140; cmRePci = 141; cmShow24 = 142; cmShow5 = 143; cmShowHidden = 144; cmAskDemo = 145;
  cmHelp = 150; cmSecHelp = 151; cmChanHelp = 152; cmAbout = 153;

  { minuteries }
  TM_TICK = 1; TM_START = 3;

  { couleurs : les 16 du VGA }
  cBlack = 0; cDBlue = 1; cDGreen = 2; cDCyan = 3; cDRed = 4; cDMag = 5; cBrown = 6; cGray = 7;
  cDGray = 8; cBlue = 9; cGreen = 10; cCyan = 11; cRed = 12; cMag = 13; cYellow = 14; cWhite = 15;
  VgaRgb : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $C0C0C0,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);
  NetCol : Array[0..11] Of LongInt = (cBlue, cRed, cDGreen, cMag, cDCyan, cBrown, cDRed, cDMag, cDBlue,
                                      cDGray, cGreen, cBlack);

  ViewName : Array[0..NViews - 1] Of String[12] = ('R'#130'seaux', 'Signal', 'Canaux', 'D'#130'tails',
                                                    'Connexion', 'Adaptateurs');

  { securite }
  SecShort : Array[0..5] Of String[10] = ('Ouvert', 'WEP', 'WPA2', 'WPA3', 'WPA2/WPA3', 'WPA2-Ent.');
  SecLong : Array[0..5] Of String[40] = (
    'Ouvert (aucun chiffrement)', 'WEP (RC4, d'#130'pass'#130' et peu s'#150'r)',
    'WPA2-Personnel (cl'#130' partag'#130'e, AES-CCMP)', 'WPA3-Personnel (SAE, AES-CCMP)',
    'WPA2/WPA3-Personnel (transition)', 'WPA2-Entreprise (802.1X, EAP)');

  { normes }
  StdName : Array[0..7] Of String[22] = ('inconnue', '802.11b/g', '802.11a/b/g', '802.11n (Wi-Fi 4)',
    '802.11ac (Wi-Fi 5)', '802.11ax (Wi-Fi 6)', '802.11ax (Wi-Fi 6E)', '802.11be (Wi-Fi 7)');

  { canaux de 20 MHz de la bande 5 GHz, cote a cote dans le graphique }
  N5 = 25;
  Ch5 : Array[0..N5 - 1] Of LongInt = (36, 40, 44, 48, 52, 56, 60, 64, 100, 104, 108, 112, 116, 120, 124,
                                       128, 132, 136, 140, 144, 149, 153, 157, 161, 165);

  { reseaux simules du mode demonstration (fictifs) }
  NDemo = 12;
  DSsid : Array[0..NDemo - 1] Of String[24] = (
    'Maison-2.4G', 'Maison-5G', 'Biblioth'#138'que-Libre', 'Caf'#130'-du-Coin', 'Bureau-Invit'#130's',
    'Voisin_WEP', 'DIRECT-Imprimante', 'R'#130'seau-WPA3', 'Atelier', 'ZeroNet-5G', '', 'Campus-Entreprise');
  DChan : Array[0..NDemo - 1] Of LongInt = (6, 36, 1, 11, 6, 3, 11, 44, 1, 149, 11, 100);
  DWidth : Array[0..NDemo - 1] Of LongInt = (20, 80, 20, 20, 40, 20, 20, 80, 20, 80, 20, 40);
  DSec : Array[0..NDemo - 1] Of LongInt = (2, 2, 0, 0, 2, 1, 2, 3, 4, 3, 2, 5);
  DStd : Array[0..NDemo - 1] Of LongInt = (3, 4, 3, 1, 3, 1, 3, 5, 3, 5, 3, 4);
  DBase : Array[0..NDemo - 1] Of LongInt = (-48, -55, -71, -80, -62, -86, -58, -66, -74, -60, -83, -78);
  DT0 : Array[0..NDemo - 1] Of LongInt = (0, 0, 0, 2, 0, 5, 8, 1, 3, 0, 4, 6);

  { table des puces WiFi PCI : 'VVVV:DDDD|nom|norme|pilote de reference|micrologiciel' }
  NPciTab = 176;
  PciTab : Array[0..NPciTab - 1] Of String[96] = (
    '8086:1043|Intel PRO/Wireless 2200BG|1|ipw2200|ipw2200-bss.fw',
    '8086:4220|Intel PRO/Wireless 2915ABG|2|ipw2200|ipw2200-bss.fw',
    '8086:4222|Intel PRO/Wireless 3945ABG|2|iwl3945|iwlwifi-3945-2.ucode',
    '8086:4227|Intel PRO/Wireless 3945ABG|2|iwl3945|iwlwifi-3945-2.ucode',
    '8086:4229|Intel Wireless WiFi Link 4965AGN|3|iwl4965|iwlwifi-4965-2.ucode',
    '8086:4230|Intel Wireless WiFi Link 4965AGN|3|iwl4965|iwlwifi-4965-2.ucode',
    '8086:4232|Intel WiFi Link 5100|3|iwlwifi|iwlwifi-5000-5.ucode',
    '8086:4237|Intel WiFi Link 5100|3|iwlwifi|iwlwifi-5000-5.ucode',
    '8086:4235|Intel Ultimate N WiFi Link 5300|3|iwlwifi|iwlwifi-5000-5.ucode',
    '8086:4236|Intel Ultimate N WiFi Link 5300|3|iwlwifi|iwlwifi-5000-5.ucode',
    '8086:423C|Intel WiMAX/WiFi Link 5150|3|iwlwifi|iwlwifi-5150-2.ucode',
    '8086:423D|Intel WiMAX/WiFi Link 5150|3|iwlwifi|iwlwifi-5150-2.ucode',
    '8086:0083|Intel Centrino Wireless-N 1000|3|iwlwifi|iwlwifi-1000-5.ucode',
    '8086:0084|Intel Centrino Wireless-N 1000|3|iwlwifi|iwlwifi-1000-5.ucode',
    '8086:08AE|Intel Centrino Wireless-N 100|3|iwlwifi|iwlwifi-100-5.ucode',
    '8086:08AF|Intel Centrino Wireless-N 100|3|iwlwifi|iwlwifi-100-5.ucode',
    '8086:422B|Intel Centrino Ultimate-N 6300|3|iwlwifi|iwlwifi-6000-4.ucode',
    '8086:4238|Intel Centrino Ultimate-N 6300|3|iwlwifi|iwlwifi-6000-4.ucode',
    '8086:422C|Intel Centrino Advanced-N 6200|3|iwlwifi|iwlwifi-6000-4.ucode',
    '8086:4239|Intel Centrino Advanced-N 6200|3|iwlwifi|iwlwifi-6000-4.ucode',
    '8086:0087|Intel Centrino Advanced-N + WiMAX 6250|3|iwlwifi|iwlwifi-6050-5.ucode',
    '8086:0089|Intel Centrino Advanced-N + WiMAX 6250|3|iwlwifi|iwlwifi-6050-5.ucode',
    '8086:0082|Intel Centrino Advanced-N 6205|3|iwlwifi|iwlwifi-6000g2a-6.ucode',
    '8086:0085|Intel Centrino Advanced-N 6205|3|iwlwifi|iwlwifi-6000g2a-6.ucode',
    '8086:0090|Intel Centrino Advanced-N 6230|3|iwlwifi|iwlwifi-6000g2b-6.ucode',
    '8086:0091|Intel Centrino Advanced-N 6230|3|iwlwifi|iwlwifi-6000g2b-6.ucode',
    '8086:088E|Intel Centrino Advanced-N 6235|3|iwlwifi|iwlwifi-6000g2b-6.ucode',
    '8086:088F|Intel Centrino Advanced-N 6235|3|iwlwifi|iwlwifi-6000g2b-6.ucode',
    '8086:008A|Intel Centrino Wireless-N 1030|3|iwlwifi|iwlwifi-6000g2b-6.ucode',
    '8086:008B|Intel Centrino Wireless-N 1030|3|iwlwifi|iwlwifi-6000g2b-6.ucode',
    '8086:0887|Intel Centrino Wireless-N 2230|3|iwlwifi|iwlwifi-2030-6.ucode',
    '8086:0888|Intel Centrino Wireless-N 2230|3|iwlwifi|iwlwifi-2030-6.ucode',
    '8086:0890|Intel Centrino Wireless-N 2200|3|iwlwifi|iwlwifi-2000-6.ucode',
    '8086:0891|Intel Centrino Wireless-N 2200|3|iwlwifi|iwlwifi-2000-6.ucode',
    '8086:08B1|Intel Wireless 7260|4|iwlwifi|iwlwifi-7260-17.ucode',
    '8086:08B2|Intel Wireless 7260|4|iwlwifi|iwlwifi-7260-17.ucode',
    '8086:08B3|Intel Wireless 3160|4|iwlwifi|iwlwifi-3160-17.ucode',
    '8086:08B4|Intel Wireless 3160|4|iwlwifi|iwlwifi-3160-17.ucode',
    '8086:095A|Intel Wireless 7265|4|iwlwifi|iwlwifi-7265D-29.ucode',
    '8086:095B|Intel Wireless 7265|4|iwlwifi|iwlwifi-7265D-29.ucode',
    '8086:3165|Intel Wireless 3165|4|iwlwifi|iwlwifi-7265D-29.ucode',
    '8086:3166|Intel Wireless 3165|4|iwlwifi|iwlwifi-7265D-29.ucode',
    '8086:24F3|Intel Wireless 8260|4|iwlwifi|iwlwifi-8000C-36.ucode',
    '8086:24F4|Intel Wireless 8260|4|iwlwifi|iwlwifi-8000C-36.ucode',
    '8086:24FD|Intel Wireless 8265|4|iwlwifi|iwlwifi-8265-36.ucode',
    '8086:2526|Intel Wireless-AC 9260|4|iwlwifi|iwlwifi-9260-th-b0-jf-b0-46.ucode',
    '8086:9DF0|Intel Wireless-AC 9560 (CNVi)|4|iwlwifi|iwlwifi-9000-pu-b0-jf-b0-46.ucode',
    '8086:A370|Intel Wireless-AC 9560 (CNVi)|4|iwlwifi|iwlwifi-9000-pu-b0-jf-b0-46.ucode',
    '8086:31DC|Intel Wireless-AC 9560 (CNVi)|4|iwlwifi|iwlwifi-9000-pu-b0-jf-b0-46.ucode',
    '8086:30DC|Intel Wireless-AC 9560 (CNVi)|4|iwlwifi|iwlwifi-9000-pu-b0-jf-b0-46.ucode',
    '8086:2723|Intel Wi-Fi 6 AX200|5|iwlwifi|iwlwifi-cc-a0-*.ucode',
    '8086:02F0|Intel Wi-Fi 6 AX201 (CNVi)|5|iwlwifi|iwlwifi-QuZ-a0-hr-b0-*.ucode',
    '8086:06F0|Intel Wi-Fi 6 AX201 (CNVi)|5|iwlwifi|iwlwifi-QuZ-a0-hr-b0-*.ucode',
    '8086:34F0|Intel Wi-Fi 6 AX201 (CNVi)|5|iwlwifi|iwlwifi-QuZ-a0-hr-b0-*.ucode',
    '8086:A0F0|Intel Wi-Fi 6 AX201 (CNVi)|5|iwlwifi|iwlwifi-QuZ-a0-hr-b0-*.ucode',
    '8086:43F0|Intel Wi-Fi 6 AX201 (CNVi)|5|iwlwifi|iwlwifi-QuZ-a0-hr-b0-*.ucode',
    '8086:2725|Intel Wi-Fi 6E AX210|6|iwlwifi|iwlwifi-ty-a0-gf-a0-*.ucode',
    '8086:51F0|Intel Wi-Fi 6E AX211 (CNVi)|6|iwlwifi|iwlwifi-so-a0-gf-a0-*.ucode',
    '8086:54F0|Intel Wi-Fi 6E AX211 (CNVi)|6|iwlwifi|iwlwifi-so-a0-gf-a0-*.ucode',
    '8086:7AF0|Intel Wi-Fi 6E AX211 (CNVi)|6|iwlwifi|iwlwifi-so-a0-gf-a0-*.ucode',
    '8086:7E40|Intel Wi-Fi 6E AX211 (CNVi)|6|iwlwifi|iwlwifi-ma-b0-gf-a0-*.ucode',
    '8086:272B|Intel Wi-Fi 7 BE200|7|iwlwifi|iwlwifi-gl-c0-fm-c0-*.ucode',
    '168C:0013|Atheros AR5212/AR5213|2|ath5k|aucun (pilote seul)',
    '168C:001A|Atheros AR2413|1|ath5k|aucun (pilote seul)',
    '168C:001B|Atheros AR5413|2|ath5k|aucun (pilote seul)',
    '168C:001C|Atheros AR242x/AR542x|1|ath5k|aucun (pilote seul)',
    '168C:001D|Atheros AR2417|1|ath5k|aucun (pilote seul)',
    '168C:0023|Atheros AR5416|3|ath9k|aucun (pilote seul)',
    '168C:0024|Atheros AR5418|3|ath9k|aucun (pilote seul)',
    '168C:0027|Atheros AR9160|3|ath9k|aucun (pilote seul)',
    '168C:0029|Atheros AR922x|3|ath9k|aucun (pilote seul)',
    '168C:002A|Atheros AR928x|3|ath9k|aucun (pilote seul)',
    '168C:002B|Atheros AR9285|3|ath9k|aucun (pilote seul)',
    '168C:002C|Atheros AR2427|3|ath9k|aucun (pilote seul)',
    '168C:002D|Atheros AR9227|3|ath9k|aucun (pilote seul)',
    '168C:002E|Atheros AR9287|3|ath9k|aucun (pilote seul)',
    '168C:0030|Atheros AR93xx|3|ath9k|aucun (pilote seul)',
    '168C:0032|Atheros AR9485|3|ath9k|aucun (pilote seul)',
    '168C:0033|Atheros AR958x|3|ath9k|aucun (pilote seul)',
    '168C:0034|Atheros AR9462|3|ath9k|aucun (pilote seul)',
    '168C:0036|Qualcomm Atheros QCA9565/AR9565|3|ath9k|aucun (pilote seul)',
    '168C:003C|Qualcomm Atheros QCA986x/988x|4|ath10k|ath10k/QCA988X/hw2.0/firmware-5.bin',
    '168C:003E|Qualcomm Atheros QCA6174|4|ath10k|ath10k/QCA6174/hw3.0/firmware-6.bin',
    '168C:0040|Qualcomm Atheros QCA99x0|4|ath10k|ath10k/QCA99X0/hw2.0/firmware-5.bin',
    '168C:0041|Qualcomm Atheros QCA6164|4|ath10k|ath10k/QCA6174/hw2.1/firmware-5.bin',
    '168C:0042|Qualcomm Atheros QCA9377|4|ath10k|ath10k/QCA9377/hw1.0/firmware-6.bin',
    '168C:0046|Qualcomm Atheros QCA9984|4|ath10k|ath10k/QCA9984/hw1.0/firmware-5.bin',
    '168C:0050|Qualcomm Atheros QCA9887|4|ath10k|ath10k/QCA9887/hw1.0/firmware-5.bin',
    '168C:0056|Qualcomm Atheros QCA9888|4|ath10k|ath10k/QCA9888/hw2.0/firmware-5.bin',
    '17CB:1101|Qualcomm QCA6390|5|ath11k|ath11k/QCA6390/hw2.0/amss.bin',
    '17CB:1103|Qualcomm WCN6855 (FastConnect 6900)|6|ath11k|ath11k/WCN6855/hw2.0/amss.bin',
    '17CB:1104|Qualcomm QCN9074|5|ath11k|ath11k/QCN9074/hw1.0/amss.bin',
    '17CB:1107|Qualcomm WCN7850 (FastConnect 7800)|7|ath12k|ath12k/WCN7850/hw2.0/amss.bin',
    '14E4:4301|Broadcom BCM4301|1|b43legacy|b43legacy/ucode2.fw',
    '14E4:4320|Broadcom BCM4306|1|b43|b43/ucode5.fw',
    '14E4:4324|Broadcom BCM4309|2|b43|b43/ucode5.fw',
    '14E4:4311|Broadcom BCM4311|1|b43|b43/ucode13.fw',
    '14E4:4312|Broadcom BCM4311 (a/b/g)|2|b43|b43/ucode13.fw',
    '14E4:4315|Broadcom BCM4312|1|b43|b43/ucode15.fw',
    '14E4:4318|Broadcom BCM4318|1|b43|b43/ucode5.fw',
    '14E4:4319|Broadcom BCM4318 (a/b/g)|2|b43|b43/ucode5.fw',
    '14E4:4328|Broadcom BCM4321|3|b43|b43/ucode16_mimo.fw',
    '14E4:4329|Broadcom BCM4321|3|b43|b43/ucode16_mimo.fw',
    '14E4:432B|Broadcom BCM4322|3|b43|b43/ucode16_mimo.fw',
    '14E4:4331|Broadcom BCM4331|3|b43|b43/ucode29_mimo.fw',
    '14E4:4353|Broadcom BCM43224|3|brcmsmac|brcm/bcm43xx-0.fw',
    '14E4:4357|Broadcom BCM43225|3|brcmsmac|brcm/bcm43xx-0.fw',
    '14E4:4727|Broadcom BCM4313|3|brcmsmac|brcm/bcm43xx-0.fw',
    '14E4:43A0|Broadcom BCM4360|4|wl|pilote propri'#130'taire (wl)',
    '14E4:43B1|Broadcom BCM4352|4|wl|pilote propri'#130'taire (wl)',
    '14E4:43A3|Broadcom BCM4350|4|brcmfmac|brcm/brcmfmac4350-pcie.bin',
    '14E4:43BA|Broadcom BCM43602|4|brcmfmac|brcm/brcmfmac43602-pcie.bin',
    '14E4:43EC|Broadcom BCM4356|4|brcmfmac|brcm/brcmfmac4356-pcie.bin',
    '14E4:43DC|Broadcom BCM4355|4|brcmfmac|brcm/brcmfmac4355-pcie.bin',
    '14E4:4464|Broadcom BCM4364|4|brcmfmac|brcm/brcmfmac4364-pcie.bin',
    '14E4:4425|Broadcom BCM4378|5|brcmfmac|brcm/brcmfmac4378b1-pcie.bin',
    '14E4:4433|Broadcom BCM4387|6|brcmfmac|brcm/brcmfmac4387c2-pcie.bin',
    '10EC:8180|Realtek RTL8180|1|rtl8180|aucun (pilote seul)',
    '10EC:8185|Realtek RTL8185|1|rtl8180|aucun (pilote seul)',
    '10EC:8172|Realtek RTL8191SE|3|rtl8192se|rtlwifi/rtl8192sefw.bin',
    '10EC:8176|Realtek RTL8188CE|3|rtl8192ce|rtlwifi/rtl8192cfw.bin',
    '10EC:8177|Realtek RTL8191CE|3|rtl8192ce|rtlwifi/rtl8192cfw.bin',
    '10EC:8178|Realtek RTL8192CE|3|rtl8192ce|rtlwifi/rtl8192cfw.bin',
    '10EC:8179|Realtek RTL8188EE|3|rtl8188ee|rtlwifi/rtl8188efw.bin',
    '10EC:818B|Realtek RTL8192EE|3|rtl8192ee|rtlwifi/rtl8192eefw.bin',
    '10EC:8723|Realtek RTL8723AE|3|rtl8723ae|rtlwifi/rtl8723fw.bin',
    '10EC:B723|Realtek RTL8723BE|3|rtl8723be|rtlwifi/rtl8723befw.bin',
    '10EC:D723|Realtek RTL8723DE|3|rtw88|rtw88/rtw8723d_fw.bin',
    '10EC:8821|Realtek RTL8821AE|4|rtl8821ae|rtlwifi/rtl8821aefw.bin',
    '10EC:B822|Realtek RTL8822BE|4|rtw88|rtw88/rtw8822b_fw.bin',
    '10EC:C821|Realtek RTL8821CE|4|rtw88|rtw88/rtw8821c_fw.bin',
    '10EC:C822|Realtek RTL8822CE|4|rtw88|rtw88/rtw8822c_fw.bin',
    '10EC:8852|Realtek RTL8852AE|5|rtw89|rtw89/rtw8852a_fw.bin',
    '10EC:B852|Realtek RTL8852BE|5|rtw89|rtw89/rtw8852b_fw.bin',
    '10EC:C852|Realtek RTL8852CE|6|rtw89|rtw89/rtw8852c_fw.bin',
    '10EC:8922|Realtek RTL8922AE|7|rtw89|rtw89/rtw8922a_fw.bin',
    '14C3:7610|MediaTek MT7610E|4|mt76x0e|mediatek/mt7610e.bin',
    '14C3:7650|MediaTek MT7650E|4|mt76x0e|mediatek/mt7650e.bin',
    '14C3:7662|MediaTek MT7612E|4|mt76x2e|mt7662.bin + mt7662_rom_patch.bin',
    '14C3:7615|MediaTek MT7615|4|mt7615e|mediatek/mt7615_cr4.bin',
    '14C3:7663|MediaTek MT7663|4|mt7615e|mediatek/mt7663pr2h.bin',
    '14C3:7915|MediaTek MT7915|5|mt7915e|mediatek/mt7915_wa.bin',
    '14C3:7916|MediaTek MT7916|6|mt7915e|mediatek/mt7916_wa.bin',
    '14C3:7961|MediaTek MT7921|5|mt7921e|mediatek/WIFI_RAM_CODE_MT7961_1.bin',
    '14C3:0608|MediaTek MT7921K (RZ608)|6|mt7921e|mediatek/WIFI_RAM_CODE_MT7961_1.bin',
    '14C3:7922|MediaTek MT7922|6|mt7921e|mediatek/WIFI_RAM_CODE_MT7922_1.bin',
    '14C3:0616|MediaTek MT7922 (RZ616)|6|mt7921e|mediatek/WIFI_RAM_CODE_MT7922_1.bin',
    '14C3:7925|MediaTek MT7925|7|mt7925e|mediatek/mt7925/WIFI_RAM_CODE_MT7925_1_1.bin',
    '1814:0201|Ralink RT2560|1|rt2500pci|aucun (pilote seul)',
    '1814:0301|Ralink RT2561S|1|rt61pci|rt2561s.bin',
    '1814:0302|Ralink RT2561|1|rt61pci|rt2561.bin',
    '1814:0401|Ralink RT2661|1|rt61pci|rt2661.bin',
    '1814:0601|Ralink RT2860|3|rt2800pci|rt2860.bin',
    '1814:0681|Ralink RT2890|3|rt2800pci|rt2860.bin',
    '1814:0701|Ralink RT2760|3|rt2800pci|rt2860.bin',
    '1814:0781|Ralink RT2790|3|rt2800pci|rt2860.bin',
    '1814:3090|Ralink RT3090|3|rt2800pci|rt2860.bin',
    '1814:3091|Ralink RT3091|3|rt2800pci|rt2860.bin',
    '1814:3092|Ralink RT3092|3|rt2800pci|rt2860.bin',
    '1814:3290|Ralink RT3290|3|rt2800pci|rt3290.bin',
    '1814:3592|Ralink RT3592|3|rt2800pci|rt2860.bin',
    '1814:5360|Ralink RT5360|3|rt2800pci|rt2860.bin',
    '1814:5362|Ralink RT5362|3|rt2800pci|rt2860.bin',
    '1814:5390|Ralink RT5390|3|rt2800pci|rt2860.bin',
    '1814:5392|Ralink RT5392|3|rt2800pci|rt2860.bin',
    '11AB:2A0A|Marvell 88W8363|1|mwl8k|mwl8k/fmimage_8363.fw',
    '11AB:2A0C|Marvell 88W8363|1|mwl8k|mwl8k/fmimage_8363.fw',
    '11AB:2A24|Marvell 88W8363|1|mwl8k|mwl8k/fmimage_8363.fw',
    '11AB:2A2B|Marvell 88W8687|3|mwl8k|mwl8k/fmimage_8687.fw',
    '11AB:2A30|Marvell 88W8687|3|mwl8k|mwl8k/fmimage_8687.fw',
    '11AB:2A43|Marvell 88W8366|3|mwl8k|mwl8k/fmimage_8366.fw',
    '11AB:2A55|Marvell 88W8864|4|mwlwifi|mwlwifi/88W8864.bin',
    '1B4B:2B30|Marvell 88W8766|3|mwifiex|mrvl/pcie8766_uapsta.bin',
    '1B4B:2B38|Marvell 88W8897|4|mwifiex|mrvl/pcie8897_uapsta.bin',
    '1B4B:2B42|Marvell 88W8997|4|mwifiex|mrvl/pcieusb8997_combo_v4.bin',
    '1260:3890|Intersil ISL3890 (Prism GT)|1|p54pci|isl3886pci');

  { table des cles USB : 'VVVV:PPPP|nom|norme|pilote|micrologiciel[|genre]' ;
    genre : W (WiFi, par defaut), B (partie Bluetooth d'une carte combinee :
    le WiFi est sur le bus PCI), M (mode disque du pilote, a basculer) }
  NUsbTab = 88;
  UsbTab : Array[0..NUsbTab - 1] Of String[100] = (
    '0BDA:8187|Realtek RTL8187L|1|rtl8187|aucun (pilote seul)',
    '0BDA:8189|Realtek RTL8187B|1|rtl8187|aucun (pilote seul)',
    '0BDA:8171|Realtek RTL8188SU|3|r8712u|rtlwifi/rtl8712u.bin',
    '0BDA:8172|Realtek RTL8191SU|3|r8712u|rtlwifi/rtl8712u.bin',
    '0BDA:8176|Realtek RTL8188CUS|3|rtl8192cu|rtlwifi/rtl8192cufw.bin',
    '0BDA:8178|Realtek RTL8192CU|3|rtl8192cu|rtlwifi/rtl8192cufw_TMSC.bin',
    '0BDA:8179|Realtek RTL8188EUS|3|rtl8xxxu|rtlwifi/rtl8188eufw.bin',
    '0BDA:0179|Realtek RTL8188ETV|3|rtl8xxxu|rtlwifi/rtl8188eufw.bin',
    '0BDA:818B|Realtek RTL8192EU|3|rtl8xxxu|rtlwifi/rtl8192eu_nic.bin',
    '0BDA:F179|Realtek RTL8188FTV|3|rtl8xxxu|rtlwifi/rtl8188fufw.bin',
    '0BDA:8812|Realtek RTL8812AU|4|rtw88|rtw88/rtw8812a_fw.bin',
    '0BDA:881A|Realtek RTL8812AU|4|rtw88|rtw88/rtw8812a_fw.bin',
    '0BDA:0811|Realtek RTL8811AU|4|rtw88|rtw88/rtw8821a_fw.bin',
    '0BDA:0821|Realtek RTL8821AU|4|rtw88|rtw88/rtw8821a_fw.bin',
    '0BDA:A811|Realtek RTL8811AU|4|rtw88|rtw88/rtw8821a_fw.bin',
    '0BDA:B812|Realtek RTL8812BU|4|rtw88|rtw88/rtw8822b_fw.bin',
    '0BDA:B82C|Realtek RTL8822BU|4|rtw88|rtw88/rtw8822b_fw.bin',
    '0BDA:C811|Realtek RTL8811CU|4|rtw88|rtw88/rtw8821c_fw.bin',
    '0BDA:C82C|Realtek RTL8822CU|4|rtw88|rtw88/rtw8822c_fw.bin',
    '0BDA:1A2B|Cl'#130' WiFi Realtek en mode disque|0|usb_modeswitch|aucun : basculer en cl'#130' WiFi d''abord|M',
    '0CF3:9271|Atheros AR9271|3|ath9k_htc|ath9k_htc/htc_9271-1.4.0.fw',
    '0CF3:1006|Atheros AR9271|3|ath9k_htc|ath9k_htc/htc_9271-1.4.0.fw',
    '0CF3:7010|Atheros AR7010|3|ath9k_htc|ath9k_htc/htc_7010-1.4.0.fw',
    '0CF3:7015|Atheros AR7010 + AR9287|3|ath9k_htc|ath9k_htc/htc_7010-1.4.0.fw',
    '0846:9030|Netgear WNA1100 (Atheros AR9271)|3|ath9k_htc|ath9k_htc/htc_9271-1.4.0.fw',
    '0846:9041|Netgear WNA1000M (RTL8188CUS)|3|rtl8192cu|rtlwifi/rtl8192cufw.bin',
    '0846:9052|Netgear A6100 (RTL8811AU)|4|rtw88|rtw88/rtw8821a_fw.bin',
    '0846:9053|Netgear A6210 (MT7612U)|4|mt76x2u|mt7662u.bin + mt7662u_rom_patch.bin',
    '2357:010C|TP-Link TL-WN722N v2/v3 (RTL8188EUS)|3|rtl8xxxu|rtlwifi/rtl8188eufw.bin',
    '2357:0107|TP-Link TL-WN821N v5 (RTL8192EU)|3|rtl8xxxu|rtlwifi/rtl8192eu_nic.bin',
    '2357:0109|TP-Link TL-WN823N v2 (RTL8192EU)|3|rtl8xxxu|rtlwifi/rtl8192eu_nic.bin',
    '2357:0101|TP-Link Archer T4U (RTL8812AU)|4|rtw88|rtw88/rtw8812a_fw.bin',
    '2357:0103|TP-Link Archer T4UH (RTL8812AU)|4|rtw88|rtw88/rtw8812a_fw.bin',
    '2357:010D|TP-Link Archer T4U v2 (RTL8812AU)|4|rtw88|rtw88/rtw8812a_fw.bin',
    '2357:0115|TP-Link Archer T4U v3 (RTL8812BU)|4|rtw88|rtw88/rtw8822b_fw.bin',
    '2357:011E|TP-Link Archer T2U Nano (RTL8811AU)|4|rtw88|rtw88/rtw8821a_fw.bin',
    '2357:0120|TP-Link Archer T2U Plus (RTL8821AU)|4|rtw88|rtw88/rtw8821a_fw.bin',
    '2357:012D|TP-Link Archer T3U (RTL8812BU)|4|rtw88|rtw88/rtw8822b_fw.bin',
    '2357:0138|TP-Link Archer T3U Plus (RTL8812BU)|4|rtw88|rtw88/rtw8822b_fw.bin',
    '148F:2570|Ralink RT2570|1|rt2500usb|aucun (pilote seul)',
    '148F:2573|Ralink RT2501/RT2573|1|rt73usb|rt73.bin',
    '148F:2671|Ralink RT2601/RT2671|1|rt73usb|rt73.bin',
    '148F:2770|Ralink RT2770|3|rt2800usb|rt2870.bin',
    '148F:2870|Ralink RT2870|3|rt2800usb|rt2870.bin',
    '148F:3070|Ralink RT3070|3|rt2800usb|rt2870.bin',
    '148F:3071|Ralink RT3071|3|rt2800usb|rt2870.bin',
    '148F:3072|Ralink RT3072|3|rt2800usb|rt2870.bin',
    '148F:3370|Ralink RT3370|3|rt2800usb|rt2870.bin',
    '148F:3572|Ralink RT3572|3|rt2800usb|rt2870.bin',
    '148F:3573|Ralink RT3573|3|rt2800usb|rt2870.bin',
    '148F:5370|Ralink RT5370|3|rt2800usb|rt2870.bin',
    '148F:5372|Ralink RT5372|3|rt2800usb|rt2870.bin',
    '148F:5572|Ralink RT5572|3|rt2800usb|rt2870.bin',
    '148F:7601|MediaTek MT7601U|3|mt7601u|mt7601u.bin',
    '148F:761A|MediaTek MT7610U|4|mt76x0u|mediatek/mt7610u.bin',
    '0E8D:7610|MediaTek MT7610U|4|mt76x0u|mediatek/mt7610u.bin',
    '0E8D:7612|MediaTek MT7612U|4|mt76x2u|mt7662u.bin + mt7662u_rom_patch.bin',
    '0E8D:7961|MediaTek MT7921AU|5|mt7921u|mediatek/WIFI_RAM_CODE_MT7961_1.bin',
    '0B05:17BA|ASUS USB-N10 Nano (RTL8188CUS)|3|rtl8192cu|rtlwifi/rtl8192cufw.bin',
    '0B05:17AB|ASUS USB-N13 B1 (RTL8192CU)|3|rtl8192cu|rtlwifi/rtl8192cufw_TMSC.bin',
    '0B05:1784|ASUS USB-N13 (RT3072)|3|rt2800usb|rt2870.bin',
    '0B05:17D2|ASUS USB-AC56 (RTL8812AU)|4|rtw88|rtw88/rtw8812a_fw.bin',
    '7392:7811|Edimax EW-7811Un (RTL8188CUS)|3|rtl8192cu|rtlwifi/rtl8192cufw.bin',
    '7392:A811|Edimax EW-7811UTC (RTL8811AU)|4|rtw88|rtw88/rtw8821a_fw.bin',
    '0A5C:BD17|Broadcom BCM43236|3|brcmfmac|brcm/brcmfmac43236b.bin',
    '0A5C:BD1E|Broadcom BCM43143|3|brcmfmac|brcm/brcmfmac43143.bin',
    '0A5C:BD1F|Broadcom BCM43242|3|brcmfmac|brcm/brcmfmac43242a.bin',
    '0A5C:BD27|Broadcom BCM43569|4|brcmfmac|brcm/brcmfmac43569.bin',
    '0A5C:D11B|Broadcom BCM4320 (RNDIS)|1|rndis_wlan|aucun (RNDIS)',
    '1286:2046|Marvell 88W8766|3|mwifiex|mrvl/usb8766_uapsta.bin',
    '1286:2049|Marvell 88W8797|3|mwifiex|mrvl/usb8797_uapsta.bin',
    '1286:204E|Marvell 88W8801|3|mwifiex|mrvl/usb8801_uapsta.bin',
    '1286:2052|Marvell 88W8997|4|mwifiex|mrvl/usbusb8997_combo_v4.bin',
    '8087:07DC|Intel Wireless 7260 (partie Bluetooth)|4|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0A2A|Intel Wireless 7265/3165 (partie Bluetooth)|4|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0A2B|Intel Wireless 8260/8265 (partie Bluetooth)|4|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0AA7|Intel Wireless 3168 (partie Bluetooth)|4|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0AAA|Intel Wireless-AC 9560 (partie Bluetooth)|4|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0025|Intel Wireless-AC 9260 (partie Bluetooth)|4|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0026|Intel Wi-Fi 6 AX201 (partie Bluetooth)|5|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0029|Intel Wi-Fi 6 AX200 (partie Bluetooth)|5|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0032|Intel Wi-Fi 6E AX210 (partie Bluetooth)|6|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0033|Intel Wi-Fi 6E AX211 (partie Bluetooth)|6|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '8087:0036|Intel Wi-Fi 7 BE200 (partie Bluetooth)|7|btusb|carte combin'#130'e : WiFi sur le bus PCI|B',
    '2001:3C15|D-Link DWA-140 B3 (RT5372)|3|rt2800usb|rt2870.bin',
    '07D1:3C0A|D-Link DWA-140 A1 (RT2870)|3|rt2800usb|rt2870.bin',
    '2001:331B|D-Link DWA-121 (RTL8188EUS)|3|rtl8xxxu|rtlwifi/rtl8188eufw.bin',
    '0B05:1786|ASUS USB-N10 (RTL8188SU)|3|r8712u|rtlwifi/rtl8712u.bin');

  { cartes Ethernet connues (pour nommer les cartes filaires du bus PCI) }
  NEthTab = 14;
  EthTab : Array[0..NEthTab - 1] Of String[60] = (
    '8086:100E|Intel PRO/1000 MT (82540EM), pilote E1000.DLL',
    '8086:100F|Intel PRO/1000 MT (82545EM), pilote E1000.DLL',
    '8086:10D3|Intel 82574L, pilote E1000.DLL',
    '8086:153A|Intel I217-LM',
    '8086:15B8|Intel I219-V',
    '8086:1539|Intel I211',
    '1022:2000|AMD PCnet-PCI II (79C970A), pilote PCNET.DLL',
    '10EC:8139|Realtek RTL8139',
    '10EC:8168|Realtek RTL8111/8168',
    '10EC:8125|Realtek RTL8125 (2,5 Gbit/s)',
    '1AF4:1000|virtio-net (ancien)',
    '1AF4:1041|virtio-net',
    '1D0F:EC20|Amazon ENA, pilote ENA.DLL',
    '14E4:1677|Broadcom BCM5751');

Type
  TNet = Record
    Used, Present, Hidden : Boolean;
    Ssid : String[32];
    Bssid : Array[0..5] Of Byte;
    Chan, Width, Sec, Std, Base : LongInt;
    Rssi, RMin, RMax, RSum, RCnt : LongInt;
    First, Last, Seen : LongInt;      { ms }
  End;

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
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(IStart, ILast, PBuf, CbBuf : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function TcpipInfo(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPINFO';
Function TcpipStats(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPSTATS';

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

  { bus PCI : cartes reseau (02h), sans fil (0Dh), controleurs USB (0C03h) }
  NPciAll, NPd : LongInt;
  PdBdf, PdVid, PdDid, PdCls, PdRev, PdSub : Array[0..MaxPd - 1] Of LongInt;

  { GAMEPAD.DLL (pile USB, chargee seulement pour la recherche USB) }
  DllH, DllState, OpenRc : LongInt;
  FnOpen, FnClose, FnHostCount, FnHostInfo, FnDevCount, FnDevInfo, FnPoll : LongInt;
  DllMissing : String[40];
  UsbOpened, UsbScanned : Boolean;
  NHost : LongInt;
  HostTyp, HostVen, HostDev, HostState : Array[0..7] Of LongInt;
  NUsb : LongInt;
  UHost, UPort, USpeed, UVid, UPid, UCls, UICls, UISub, UIProto : Array[0..MaxUsb - 1] Of LongInt;
  UProd, UManu : Array[0..MaxUsb - 1] Of String[48];

  { adaptateurs reconnus }
  NAd : LongInt;
  AdBus, AdVid, AdDid, AdLoc, AdCls, AdTab : Array[0..MaxAd - 1] Of LongInt;
  AdKind : Array[0..MaxAd - 1] Of Char;          { W, B, M, R (RNDIS), ? (inconnue) }
  NWifiAd : LongInt;

  { fil de travail : TCPIP32.DLL }
  WkRun, WkNow : Boolean;
  WkGen, WkSt, WkTid, WkSeen : LongInt;
  WInfo, WInfoT : Array[0..15] Of LongInt;
  WStat, WStatT : Array[0..3] Of LongInt;
  WTxt, WTxtT : Array[0..255] Of Byte;

  { reseaux (mode demonstration) }
  Nets : Array[0..MaxNet - 1] Of TNet;
  NNet : LongInt;
  Hist : Array[0..MaxNet - 1, 0..HistN - 1] Of Byte;   { RSSI + 128 ; 0 : rien }
  HPos, NSamples : LongInt;
  Order : Array[0..MaxNet - 1] Of LongInt;
  NOrd, Sel, ListTop : LongInt;
  { etiquettes du graphique des canaux }
  NLbl : LongInt;
  LblS : Array[0..MaxNet - 1] Of String[24];
  LblCx, LblY, LblC : Array[0..MaxNet - 1] Of LongInt;
  SortCol : LongInt;
  SortDesc : Boolean;
  Span : LongInt;
  Show24, Show5, ShowHidden, AskDemo : Boolean;

  { mode demonstration et connexion simulee }
  DemoOn : Boolean;
  DemoT, DemoT0, Seed, ScanAnimT : LongInt;
  ConnNet, ConnState, ConnT, ConnIp, ConnPwLen : LongInt;
  ConnSave : Boolean;
  CLog : Array[0..MaxCLog - 1] Of String[72];
  CLogN : LongInt;

  { profils (C:\WIFI.INI) }
  NProf : LongInt;
  PrSsid : Array[0..MaxProf - 1] Of String[32];
  PrSec, PrBand, PrCount : Array[0..MaxProf - 1] Of LongInt;
  PrLast : Array[0..MaxProf - 1] Of String[16];
  PrDemo : Array[0..MaxProf - 1] Of Boolean;
  IniName : String[40];

  { boite Se connecter }
  DlgReg : Boolean;
  DlgFr, DlgCl, DlgEnd, DlgNet, PassH, SaveH : LongInt;
  PwBuf : Array[0..127] Of Byte;

  { vues et fenetre }
  View, TopLine, NLines : LongInt;
  Lines : Array[0..MaxLines - 1] Of String[90];
  TimersOn : Boolean;
  InDlg, TickN : LongInt;
  LastDraw, AnimT : LongInt;
  TestMode, ToCon, WantUsb, TestDemo, AskPending : Boolean;
  AskT0 : LongInt;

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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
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

Function Dur(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  If S < 60 Then Dur := IStr(S) + ' s'
  Else If S < 3600 Then Dur := IStr(S Div 60) + ' min ' + IStr(S Mod 60) + ' s'
  Else Dur := IStr(S Div 3600) + ' h ' + IStr((S Div 60) Mod 60) + ' min';
End;

Function IpStr(V : LongInt) : String;
Begin
  IpStr := IStr((V Shr 24) And 255) + '.' + IStr((V Shr 16) And 255) + '.' + IStr((V Shr 8) And 255) + '.' +
           IStr(V And 255);
End;

{ date et heure : AAAA-MM-JJ HH:MM }
Function NowStr : String;
Var Dt : Array[0..15] Of Byte; Y : LongInt; S : String;
Begin
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy := DosGetDateTime(LongInt(@Dt));
  Y := Dt[6] Or (Dt[7] Shl 8);
  S := IStr(Y) + '-';
  If Dt[5] < 10 Then S := S + '0';
  S := S + IStr(Dt[5]) + '-';
  If Dt[4] < 10 Then S := S + '0';
  S := S + IStr(Dt[4]) + ' ';
  If Dt[0] < 10 Then S := S + '0';
  S := S + IStr(Dt[0]) + ':';
  If Dt[1] < 10 Then S := S + '0';
  NowStr := S + IStr(Dt[1]);
End;

{ champ N (1, 2...) d'une ligne de table separee par des | }
Function Field(S : String; N : LongInt) : String;
Var K : LongInt;
Begin
  For K := 1 To N - 1 Do
  Begin
    If Pos('|', S) = 0 Then
    Begin
      Field := '';
      Exit;
    End;
    Delete(S, 1, Pos('|', S));
  End;
  If Pos('|', S) > 0 Then S := Copy(S, 1, Pos('|', S) - 1);
  Field := S;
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
{ Tables des puces                                                      }
{ ==================================================================== }

Function IdKey(V, D : LongInt) : String;
Begin
  IdKey := Hex4(V) + ':' + Hex4(D);
End;

Function FindPci(V, D : LongInt) : LongInt;
Var K : LongInt; Key : String;
Begin
  FindPci := -1;
  Key := IdKey(V, D);
  For K := 0 To NPciTab - 1 Do
    If Copy(PciTab[K], 1, 9) = Key Then
    Begin
      FindPci := K;
      Exit;
    End;
End;

Function FindUsbTab(V, D : LongInt) : LongInt;
Var K : LongInt; Key : String;
Begin
  FindUsbTab := -1;
  Key := IdKey(V, D);
  For K := 0 To NUsbTab - 1 Do
    If Copy(UsbTab[K], 1, 9) = Key Then
    Begin
      FindUsbTab := K;
      Exit;
    End;
End;

Function EthName(V, D : LongInt) : String;
Var K : LongInt; Key : String;
Begin
  EthName := '';
  Key := IdKey(V, D);
  For K := 0 To NEthTab - 1 Do
    If Copy(EthTab[K], 1, 9) = Key Then
    Begin
      EthName := Field(EthTab[K], 2);
      Exit;
    End;
End;

Function StdOf(S : String) : String;
Var V, E : LongInt;
Begin
  Val(Field(S, 3), V, E);
  If (E <> 0) Or (V < 0) Or (V > 7) Then V := 0;
  StdOf := StdName[V];
End;

Function VenName(V : LongInt) : String;
Begin
  Case V Of
    $8086, $8087 : VenName := 'Intel';
    $10EC, $0BDA : VenName := 'Realtek';
    $14C3, $0E8D : VenName := 'MediaTek';
    $168C, $0CF3 : VenName := 'Qualcomm Atheros';
    $17CB : VenName := 'Qualcomm';
    $14E4, $0A5C : VenName := 'Broadcom';
    $11AB, $1B4B, $1286 : VenName := 'Marvell';
    $1814, $148F : VenName := 'Ralink';
    $1260 : VenName := 'Intersil';
    $1022 : VenName := 'AMD';
    $1AF4 : VenName := 'Red Hat (virtio)';
    $1D0F : VenName := 'Amazon';
    $2357 : VenName := 'TP-Link';
    $0846 : VenName := 'Netgear';
    $0B05 : VenName := 'ASUS';
    $7392 : VenName := 'Edimax';
    $2001, $07D1 : VenName := 'D-Link';
    $1D6B : VenName := 'Linux Foundation';
    $80EE : VenName := 'VirtualBox';
    $1234 : VenName := 'QEMU';
    $15AD : VenName := 'VMware';
  Else
    VenName := '';
  End;
End;

{ ==================================================================== }
{ Bus PCI (lecture seule de l'espace de configuration)                  }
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

{ retient les cartes reseau (02h), les controleurs sans fil (0Dh) et les
  controleurs USB (0C03h) ; rien n'est ecrit dans les peripheriques }
Procedure ScanPci;
Var Bus, Dev, Fn, A, Id, Cc, NF : LongInt;
Begin
  NPd := 0; NPciAll := 0;
  For Bus := 0 To 255 Do
    For Dev := 0 To 31 Do
    Begin
      NF := 1;
      For Fn := 0 To 7 Do
      Begin
        If Fn >= NF Then Break;
        A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11) Or (Fn Shl 8);
        Id := PciRead(A, 0);
        If ((Id And $FFFF) = $FFFF) Or ((Id And $FFFF) = 0) Then
        Begin
          If Fn = 0 Then Break;
          Continue;
        End;
        Inc(NPciAll);
        If (Fn = 0) And ((PciRead(A, $0C) And $800000) <> 0) Then NF := 8;
        Cc := PciRead(A, 8);
        If ((((Cc Shr 24) And 255) = $02) Or (((Cc Shr 24) And 255) = $0D) Or (((Cc Shr 16) And $FFFF) = $0C03)) And
           (NPd < MaxPd) Then
        Begin
          PdBdf[NPd] := (Bus Shl 8) Or (Dev Shl 3) Or Fn;
          PdVid[NPd] := Id And $FFFF;
          PdDid[NPd] := (Id Shr 16) And $FFFF;
          PdCls[NPd] := (Cc Shr 8) And $FFFFFF;
          PdRev[NPd] := Cc And 255;
          PdSub[NPd] := PciRead(A, $2C);
          Inc(NPd);
        End;
      End;
    End;
End;

Function BdfStr(B : LongInt) : String;
Begin
  BdfStr := Hex2((B Shr 8) And 255) + ':' + Hex2((B Shr 3) And 31) + '.' + IStr(B And 7);
End;

Function PciClassName(C : LongInt) : String;
Begin
  Case C Shr 8 Of
    $0200 : PciClassName := 'Ethernet';
    $0280 : PciClassName := 'autre r'#130'seau (souvent WiFi)';
    $0D00 : PciClassName := 'IrDA';
    $0D10 : PciClassName := 'radiofr'#130'quence';
    $0D11 : PciClassName := 'Bluetooth';
    $0D12 : PciClassName := 'large bande';
    $0D20 : PciClassName := 'Ethernet 802.11a';
    $0D21 : PciClassName := 'Ethernet 802.11b';
    $0D40 : PciClassName := 'cellulaire';
    $0D80 : PciClassName := 'autre sans fil';
    $0C03 :
      Case C And 255 Of
        $00 : PciClassName := 'USB UHCI';
        $10 : PciClassName := 'USB OHCI';
        $20 : PciClassName := 'USB EHCI';
        $30 : PciClassName := 'USB xHCI';
      Else
        PciClassName := 'USB';
      End;
  Else
    PciClassName := 'classe ' + Hex4(C Shr 8) + 'h';
  End;
End;

{ ==================================================================== }
{ GAMEPAD.DLL : pile USB, chargee pour la recherche USB seulement        }
{ ==================================================================== }

{ appel d'une exportation de la DLL (7 parametres au plus) }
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
  FnOpen := 0; FnClose := 0; FnHostCount := 0; FnHostInfo := 0; FnDevCount := 0; FnDevInfo := 0; FnPoll := 0;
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
  FnPoll := GetFn('UsbPoll');
  If (FnOpen = 0) Or (FnDevInfo = 0) Or (FnHostInfo = 0) Then DllState := 1
  Else DllState := 2;
End;

Procedure ReadUsb;
Var K, N, H, D : LongInt; Inf : Array[0..79] Of LongInt; Hd : Array[0..31] Of LongInt;
Begin
  NHost := 0; NUsb := 0;
  If (DllState <> 2) Or Not UsbOpened Or (OpenRc < 0) Then Exit;
  N := DCall(FnHostCount, 0, 0, 0, 0, 0, 0, 0);
  If (N < 0) Or (N > 8) Then N := 0;
  For H := 0 To N - 1 Do
    If DCall(FnHostInfo, H, LongInt(@Hd), 0, 0, 0, 0, 0) = 0 Then
    Begin
      HostTyp[NHost] := Hd[0]; HostVen[NHost] := Hd[1]; HostDev[NHost] := Hd[2]; HostState[NHost] := Hd[7];
      Inc(NHost);
    End;
  N := MaxUsb;
  If FnDevCount <> 0 Then N := DCall(FnDevCount, 0, 0, 0, 0, 0, 0, 0);
  If (N < 0) Or (N > MaxUsb) Then N := MaxUsb;
  For D := 0 To N - 1 Do
    If (DCall(FnDevInfo, D, LongInt(@Inf), 0, 0, 0, 0, 0) <> 0) And (NUsb < MaxUsb) Then
    Begin
      K := NUsb;
      UHost[K] := Inf[1]; UPort[K] := Inf[2]; USpeed[K] := Inf[4];
      UVid[K] := Inf[5]; UPid[K] := Inf[6]; UCls[K] := Inf[9];
      UICls[K] := Inf[11]; UISub[K] := Inf[12]; UIProto[K] := Inf[13];
      UManu[K] := ZStr(LongInt(@Inf) + 64, 48);
      UProd[K] := ZStr(LongInt(@Inf) + 128, 48);
      Inc(NUsb);
    End;
End;

{ recherche USB (sur demande) : ouvre la pile USB et lit les peripheriques }
Procedure ScanUsb;
Begin
  If DllState = 0 Then LoadDll;
  UsbScanned := True;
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

{ ==================================================================== }
{ Adaptateurs reconnus                                                  }
{ ==================================================================== }

Procedure AddAd(Bus, V, D, Loc, Cls, T : LongInt; Kind : Char);
Begin
  If NAd >= MaxAd Then Exit;
  AdBus[NAd] := Bus; AdVid[NAd] := V; AdDid[NAd] := D; AdLoc[NAd] := Loc; AdCls[NAd] := Cls;
  AdTab[NAd] := T; AdKind[NAd] := Kind;
  If (Kind = 'W') Or (Kind = '?') Then Inc(NWifiAd);
  Inc(NAd);
End;

Procedure BuildAdapters;
Var K, T : LongInt; S : String;
Begin
  NAd := 0; NWifiAd := 0;
  For K := 0 To NPd - 1 Do
  Begin
    If (PdCls[K] Shr 8) = $0C03 Then Continue;
    T := FindPci(PdVid[K], PdDid[K]);
    If T >= 0 Then AddAd(0, PdVid[K], PdDid[K], PdBdf[K], PdCls[K], T, 'W')
    Else If ((PdCls[K] Shr 8) = $0280) Or ((PdCls[K] Shr 8) = $0D20) Or ((PdCls[K] Shr 8) = $0D21) Or
            ((PdCls[K] Shr 8) = $0D80) Then
      AddAd(0, PdVid[K], PdDid[K], PdBdf[K], PdCls[K], -1, '?');
  End;
  If UsbScanned Then
    For K := 0 To NUsb - 1 Do
    Begin
      T := FindUsbTab(UVid[K], UPid[K]);
      If T >= 0 Then
      Begin
        S := Field(UsbTab[T], 6);
        If S = '' Then S := 'W';
        AddAd(1, UVid[K], UPid[K], (UHost[K] Shl 8) Or UPort[K], 0, T, S[1]);
      End
      Else If (UICls[K] = $E0) And (UISub[K] = 1) And (UIProto[K] = 3) Then
        AddAd(1, UVid[K], UPid[K], (UHost[K] Shl 8) Or UPort[K], 0, -1, 'R');
    End;
End;

Function AdName(K : LongInt) : String;
Var S : String;
Begin
  If AdTab[K] >= 0 Then
  Begin
    If AdBus[K] = 0 Then AdName := Field(PciTab[AdTab[K]], 2) Else AdName := Field(UsbTab[AdTab[K]], 2);
  End
  Else
  Begin
    S := VenName(AdVid[K]);
    If S = '' Then S := 'fabricant ' + Hex4(AdVid[K]) + 'h';
    If AdKind[K] = 'R' Then AdName := 'Adaptateur RNDIS sans fil possible (' + S + ')'
    Else AdName := 'Carte sans fil inconnue (' + S + ')';
  End;
End;

Function AdLine(K : LongInt) : String;
Begin
  If AdBus[K] = 0 Then AdLine := 'PCI ' + BdfStr(AdLoc[K])
  Else AdLine := 'USB, contr'#147'leur ' + IStr((AdLoc[K] Shr 8) + 1) + ', port ' + IStr(AdLoc[K] And 255);
End;

Function AdStd(K : LongInt) : String;
Begin
  If AdTab[K] < 0 Then AdStd := 'inconnue'
  Else If AdBus[K] = 0 Then AdStd := StdOf(PciTab[AdTab[K]])
  Else AdStd := StdOf(UsbTab[AdTab[K]]);
End;

Function AdDrv(K : LongInt) : String;
Begin
  If AdTab[K] < 0 Then AdDrv := 'inconnu'
  Else If AdBus[K] = 0 Then AdDrv := Field(PciTab[AdTab[K]], 4)
  Else AdDrv := Field(UsbTab[AdTab[K]], 4);
End;

Function AdFw(K : LongInt) : String;
Begin
  If AdTab[K] < 0 Then AdFw := 'inconnu (puce absente de la table)'
  Else If AdBus[K] = 0 Then AdFw := Field(PciTab[AdTab[K]], 5)
  Else AdFw := Field(UsbTab[AdTab[K]], 5);
End;

{ ==================================================================== }
{ Fil de travail : TCPIP32.DLL (jamais appelee par le fil de la fenetre) }
{ ==================================================================== }

Function Worker(P : LongInt) : LongInt;
Var K, T : LongInt;
Begin
  T := 0;
  While WkRun Do
  Begin
    If WkNow Or (T <= 0) Then
    Begin
      WkNow := False;
      For K := 0 To 15 Do WInfoT[K] := 0;
      WTxtT[0] := 0;
      WInfoT[10] := LongInt(@WTxtT); WInfoT[11] := 255;
      WkSt := TcpipInfo(LongInt(@WInfoT));
      Dummy := TcpipStats(LongInt(@WStatT));
      For K := 0 To 15 Do WInfo[K] := WInfoT[K];
      For K := 0 To 255 Do WTxt[K] := WTxtT[K];
      For K := 0 To 3 Do WStat[K] := WStatT[K];
      Inc(WkGen);
      T := 20;
    End;
    Dummy := DosSleep(100);
    Dec(T);
  End;
  Worker := 0;
End;

Function CardDesc : String;
Var S : String; K : LongInt;
Begin
  S := ZStr(LongInt(@WTxt), 250);
  K := Pos(', MAC ', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  CardDesc := S;
End;

Function CardMac : String;
Var S : String; K : LongInt;
Begin
  S := ZStr(LongInt(@WTxt), 250);
  K := Pos(', MAC ', S);
  If K > 0 Then CardMac := UpStr(Copy(S, K + 6, 17)) Else CardMac := '';
End;

{ pilote de la carte : dernieres parentheses du texte de TCPIPINFO,
  "Intel PRO/1000 MT Desktop (82540EM) (E1000.DLL)" }
Function CardDrv : String;
Var S : String; A, B : LongInt;
Begin
  S := CardDesc;
  A := Length(S);
  While (A > 0) And (S[A] <> '(') Do Dec(A);
  B := Pos(')', Copy(S, A + 1, 255)) + A;
  If (A > 0) And (B > A) Then CardDrv := Copy(S, A + 1, B - A - 1) Else CardDrv := '';
End;

{ etat filaire en une ligne }
Function WiredLine : String;
Var S : String;
Begin
  If WkGen = 0 Then WiredLine := 'lecture de l'''#130'tat (TCPIP32)...'
  Else If WInfo[0] = 0 Then WiredLine := 'aucune carte r'#130'seau'
  Else
  Begin
    If WInfo[0] = 1 Then S := 'carte sans adresse' Else S := IpStr(WInfo[1]);
    If CardDrv <> '' Then S := S + ', ' + CardDrv;
    If WInfo[6] <> 0 Then S := S + ', lien actif' Else S := S + ', lien coup'#130;
    WiredLine := S;
  End;
End;

{ ==================================================================== }
{ Reseaux (mode demonstration)                                          }
{ ==================================================================== }

Function Freq(N : LongInt) : LongInt;
Begin
  If Nets[N].Chan <= 14 Then
  Begin
    If Nets[N].Chan = 14 Then Freq := 2484 Else Freq := 2407 + 5 * Nets[N].Chan;
  End
  Else Freq := 5000 + 5 * Nets[N].Chan;
End;

Function Is5(N : LongInt) : Boolean;
Begin
  Is5 := Nets[N].Chan > 14;
End;

Function BandStr(N : LongInt) : String;
Begin
  If Is5(N) Then BandStr := '5 GHz' Else BandStr := '2,4 GHz';
End;

Function SsidOf(N : LongInt) : String;
Begin
  If Nets[N].Hidden Or (Nets[N].Ssid = '') Then SsidOf := '(r'#130'seau masqu'#130')' Else SsidOf := Nets[N].Ssid;
End;

Function MacStr(P : PBytes) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To 5 Do
  Begin
    S := S + Hex2(P^[K]);
    If K < 5 Then S := S + ':';
  End;
  MacStr := S;
End;

Function Bars(R : LongInt) : LongInt;
Begin
  If R <= -127 Then Bars := 0
  Else If R >= -55 Then Bars := 5
  Else If R >= -63 Then Bars := 4
  Else If R >= -70 Then Bars := 3
  Else If R >= -78 Then Bars := 2
  Else Bars := 1;
End;

Function Quality(R : LongInt) : String;
Begin
  If R >= -55 Then Quality := 'excellent'
  Else If R >= -63 Then Quality := 'tr'#138's bon'
  Else If R >= -70 Then Quality := 'bon'
  Else If R >= -78 Then Quality := 'moyen'
  Else If R >= -88 Then Quality := 'faible'
  Else Quality := 'tr'#138's faible';
End;

Function QualPct(R : LongInt) : LongInt;
Var Q : LongInt;
Begin
  Q := 2 * (R + 100);
  If Q < 0 Then Q := 0;
  If Q > 100 Then Q := 100;
  QualPct := Q;
End;

{ debit maximal theorique (2 flux spatiaux) en Mbit/s }
Function MaxRate(N : LongInt) : LongInt;
Begin
  Case Nets[N].Std Of
    1, 2 : MaxRate := 54;
    3 : If Nets[N].Width >= 40 Then MaxRate := 300 Else MaxRate := 144;
    4 : If Nets[N].Width >= 80 Then MaxRate := 867 Else If Nets[N].Width >= 40 Then MaxRate := 400 Else MaxRate := 173;
    5, 6 : If Nets[N].Width >= 80 Then MaxRate := 1201 Else If Nets[N].Width >= 40 Then MaxRate := 574
           Else MaxRate := 287;
  Else
    MaxRate := 54;
  End;
End;

Function ProfOf(S : String) : LongInt;
Var K : LongInt;
Begin
  ProfOf := -1;
  If S = '' Then Exit;
  For K := 0 To NProf - 1 Do
    If PrSsid[K] = S Then
    Begin
      ProfOf := K;
      Exit;
    End;
End;

Procedure ClearNets;
Var K : LongInt;
Begin
  NNet := 0; Sel := -1; ListTop := 0; NSamples := 0; HPos := 0;
  For K := 0 To MaxNet - 1 Do Nets[K].Used := False;
  FillChar(Hist, SizeOf(Hist), 0);
End;

Procedure CLogAdd(S : String);
Var K : LongInt;
Begin
  If CLogN >= MaxCLog Then
  Begin
    For K := 1 To MaxCLog - 1 Do CLog[K - 1] := CLog[K];
    CLogN := MaxCLog - 1;
  End;
  CLog[CLogN] := LPad(IStr((MsNow - DemoT0) Div 1000), 4) + ' s  ' + Copy(S, 1, 62);
  Inc(CLogN);
  If TestMode Then Out('  [connexion simulee] ' + S);
End;

{ cree les reseaux simules (ils apparaissent au temps DT0) }
Procedure DemoInit;
Var K, J : LongInt;
Begin
  ClearNets;
  DemoT := 0; DemoT0 := MsNow;
  For K := 0 To NDemo - 1 Do
  Begin
    Nets[K].Used := True; Nets[K].Present := False;
    Nets[K].Ssid := DSsid[K];
    Nets[K].Hidden := DSsid[K] = '';
    Nets[K].Chan := DChan[K]; Nets[K].Width := DWidth[K]; Nets[K].Sec := DSec[K]; Nets[K].Std := DStd[K];
    Nets[K].Base := DBase[K];
    Nets[K].Rssi := -128; Nets[K].RMin := 0; Nets[K].RMax := -128; Nets[K].RSum := 0; Nets[K].RCnt := 0;
    Nets[K].First := 0; Nets[K].Last := 0; Nets[K].Seen := 0;
    { BSSID fictifs : bit "administree localement" (02h) ; les deux
      reseaux "Maison" viennent du meme routeur }
    Nets[K].Bssid[0] := $02; Nets[K].Bssid[1] := $5A; Nets[K].Bssid[2] := $D0 + K;
    For J := 3 To 5 Do Nets[K].Bssid[J] := (K * 37 + J * 71 + 19) And 255;
  End;
  For J := 0 To 5 Do Nets[1].Bssid[J] := Nets[0].Bssid[J];
  Nets[1].Bssid[5] := (Nets[0].Bssid[5] + 1) And 255;
  NNet := NDemo;
End;

{ une seconde de demonstration : signaux qui varient, apparitions }
Procedure DemoTick;
Var K, R, T : LongInt;
Begin
  Inc(DemoT);
  T := MsNow;
  For K := 0 To NNet - 1 Do
  Begin
    If Not Nets[K].Used Then Continue;
    { le partage de connexion d'un telephone (Atelier) disparait un moment }
    If (K = 8) And ((DemoT Mod 90) >= 60) Then
    Begin
      Nets[K].Present := False;
      Continue;
    End;
    If DemoT < DT0[K] Then Continue;
    If Not Nets[K].Present Then
    Begin
      Nets[K].Present := True;
      If Nets[K].First = 0 Then Nets[K].First := T;
    End;
    { marche aleatoire autour de la valeur de base, plus calme pour le
      reseau auquel on est connecte }
    If Nets[K].Rssi <= -127 Then R := Nets[K].Base
    Else
    Begin
      If (K = ConnNet) And (ConnState = 4) Then R := Nets[K].Rssi + Rnd(3) - 1
      Else R := Nets[K].Rssi + Rnd(7) - 3;
      If R > Nets[K].Base + 6 Then R := Nets[K].Base + 6;
      If R < Nets[K].Base - 8 Then R := Nets[K].Base - 8;
    End;
    { un pic d'interference de temps en temps }
    If Rnd(40) = 0 Then R := R - 6;
    If R > -30 Then R := -30;
    If R < -98 Then R := -98;
    Nets[K].Rssi := R;
    If Nets[K].RCnt = 0 Then
    Begin
      Nets[K].RMin := R; Nets[K].RMax := R;
    End;
    If R < Nets[K].RMin Then Nets[K].RMin := R;
    If R > Nets[K].RMax Then Nets[K].RMax := R;
    Nets[K].RSum := Nets[K].RSum + R; Inc(Nets[K].RCnt);
    Nets[K].Last := T; Inc(Nets[K].Seen);
  End;
  Dirty := True;
End;

{ un echantillon par seconde pour le graphique }
Procedure Sample;
Var K : LongInt;
Begin
  If NNet = 0 Then Exit;
  HPos := (HPos + 1) Mod HistN;
  For K := 0 To MaxNet - 1 Do
    If (K < NNet) And Nets[K].Used And Nets[K].Present And (Nets[K].Rssi > -127) Then
      Hist[K, HPos] := Nets[K].Rssi + 128
    Else Hist[K, HPos] := 0;
  If NSamples < HistN Then Inc(NSamples);
End;

Function Visible(K : LongInt) : Boolean;
Begin
  Visible := Nets[K].Used And Nets[K].Present And (Show24 Or Is5(K)) And (Show5 Or Not Is5(K)) And
             (ShowHidden Or Not Nets[K].Hidden);
End;

{ comparaison pour le tri : < 0 si A vient avant B }
Function Cmp(A, B : LongInt) : LongInt;
Var R : LongInt; SA, SB : String;
Begin
  R := 0;
  Case SortCol Of
    0 :
      Begin
        SA := UpStr(SsidOf(A)); SB := UpStr(SsidOf(B));
        If SA < SB Then R := -1 Else If SA > SB Then R := 1;
      End;
    1 :
      Begin
        SA := MacStr(@Nets[A].Bssid); SB := MacStr(@Nets[B].Bssid);
        If SA < SB Then R := -1 Else If SA > SB Then R := 1;
      End;
    2 : R := Nets[A].Chan - Nets[B].Chan;
    3 : R := Ord(Is5(A)) - Ord(Is5(B));
    4 : R := Nets[A].Sec - Nets[B].Sec;
    5 : R := Nets[B].Rssi - Nets[A].Rssi;       { le plus fort d'abord }
  End;
  If SortDesc Then R := -R;
  If R = 0 Then R := A - B;
  Cmp := R;
End;

Procedure SortList;
Var K, J, T : LongInt;
Begin
  NOrd := 0;
  For K := 0 To NNet - 1 Do
    If Visible(K) Then
    Begin
      Order[NOrd] := K;
      Inc(NOrd);
    End;
  For K := 1 To NOrd - 1 Do
  Begin
    T := Order[K];
    J := K - 1;
    While (J >= 0) And (Cmp(Order[J], T) > 0) Do
    Begin
      Order[J + 1] := Order[J];
      Dec(J);
    End;
    Order[J + 1] := T;
  End;
  If (Sel >= 0) And Not Visible(Sel) Then Sel := -1;
  If ListTop > NOrd - LRows Then ListTop := NOrd - LRows;
  If ListTop < 0 Then ListTop := 0;
End;

Function RowOf(D : LongInt) : LongInt;
Var K : LongInt;
Begin
  RowOf := -1;
  For K := 0 To NOrd - 1 Do
    If Order[K] = D Then RowOf := K;
End;

{ ==================================================================== }
{ Canaux : occupation et conseil                                         }
{ ==================================================================== }

{ bornes en MHz d'un reseau 2,4 GHz (40 MHz : canal secondaire au-dessus
  jusqu'au canal 7, au-dessous ensuite) }
Procedure Span24(N : LongInt; Var Lo, Hi : LongInt);
Var F : LongInt;
Begin
  F := Freq(N);
  Lo := F - 10; Hi := F + 10;
  If Nets[N].Width >= 40 Then
  Begin
    If Nets[N].Chan <= 7 Then Hi := F + 30 Else Lo := F - 30;
  End;
End;

Function Slot5(Ch : LongInt) : LongInt;
Var K : LongInt;
Begin
  Slot5 := -1;
  For K := 0 To N5 - 1 Do
    If Ch5[K] = Ch Then Slot5 := K;
End;

{ bloc de canaux de 20 MHz (indices) d'un reseau 5 GHz }
Procedure Span5(N : LongInt; Var S1, S2 : LongInt);
Var S, W : LongInt;
Begin
  S := Slot5(Nets[N].Chan);
  If S < 0 Then S := 0;
  W := Nets[N].Width Div 20;
  If W < 1 Then W := 1;
  If S = 24 Then W := 1;
  S1 := S - (S Mod W);
  S2 := S1 + W - 1;
End;

Function DfsSlot(S : LongInt) : Boolean;
Begin
  DfsSlot := (Ch5[S] >= 52) And (Ch5[S] <= 144);
End;

{ encombrement d'un canal 2,4 GHz : somme des (RSSI + 100) des reseaux qui le chevauchent }
Function Load24(Ch : LongInt) : LongInt;
Var K, F, Lo, Hi, S : LongInt;
Begin
  S := 0;
  F := 2407 + 5 * Ch;
  For K := 0 To NNet - 1 Do
    If Nets[K].Used And Nets[K].Present And Not Is5(K) Then
    Begin
      Span24(K, Lo, Hi);
      If (F + 10 > Lo) And (F - 10 < Hi) Then S := S + Nets[K].Rssi + 100;
    End;
  Load24 := S;
End;

Function Load5(Sl : LongInt) : LongInt;
Var K, S1, S2, S : LongInt;
Begin
  S := 0;
  For K := 0 To NNet - 1 Do
    If Nets[K].Used And Nets[K].Present And Is5(K) Then
    Begin
      Span5(K, S1, S2);
      If (Sl >= S1) And (Sl <= S2) Then S := S + Nets[K].Rssi + 100;
    End;
  Load5 := S;
End;

Function Best24 : LongInt;
Var B, C : LongInt;
Begin
  B := 1;
  C := 6;
  While C <= 11 Do
  Begin
    If Load24(C) < Load24(B) Then B := C;
    C := C + 5;
  End;
  Best24 := B;
End;

{ 5 GHz : hors DFS d'abord (36 a 48, 149 a 165) }
Function Best5 : LongInt;
Var B, S : LongInt;
Begin
  B := -1;
  For S := 0 To N5 - 1 Do
    If Not DfsSlot(S) Then
      If (B < 0) Or (Load5(S) < Load5(B)) Then B := S;
  If Load5(B) > 0 Then
    For S := 0 To N5 - 1 Do
      If DfsSlot(S) And (Load5(S) < Load5(B)) Then B := S;
  Best5 := Ch5[B];
End;

{ nombre de reseaux dont les canaux chevauchent ceux du reseau N }
Function Overlaps(N : LongInt) : LongInt;
Var K, C, Lo, Hi, L2, H2 : LongInt;
Begin
  C := 0;
  For K := 0 To NNet - 1 Do
    If (K <> N) And Nets[K].Used And Nets[K].Present And (Is5(K) = Is5(N)) Then
    Begin
      If Is5(N) Then
      Begin
        Span5(N, Lo, Hi); Span5(K, L2, H2);
        If (L2 <= Hi) And (H2 >= Lo) Then Inc(C);
      End
      Else
      Begin
        Span24(N, Lo, Hi); Span24(K, L2, H2);
        If (L2 < Hi) And (H2 > Lo) Then Inc(C);
      End;
    End;
  Overlaps := C;
End;

{ ==================================================================== }
{ Connexion simulee (mode demonstration)                                 }
{ ==================================================================== }

Procedure SimStart(N, PwLen : LongInt; Save : Boolean);
Begin
  ConnNet := N; ConnState := 1; ConnT := MsNow; ConnPwLen := PwLen; ConnSave := Save;
  ConnIp := 0;
  CLogAdd('Association avec ' + SsidOf(N) + ' (' + MacStr(@Nets[N].Bssid) + '), canal ' + IStr(Nets[N].Chan));
  Dirty := True;
End;

Procedure SimDisconnect(Why : String);
Begin
  If ConnState = 0 Then Exit;
  If (ConnNet >= 0) And (ConnNet < NNet) Then CLogAdd(Why + ' : ' + SsidOf(ConnNet));
  ConnState := 0; ConnNet := -1; ConnIp := 0; ConnPwLen := 0;
  Dirty := True;
End;

Procedure WriteIni(Name : String); Forward;

Procedure ProfileUse(N : LongInt);
Var P : LongInt;
Begin
  P := ProfOf(Nets[N].Ssid);
  If P < 0 Then
  Begin
    If NProf >= MaxProf Then Exit;
    P := NProf;
    Inc(NProf);
    PrSsid[P] := Nets[N].Ssid; PrCount[P] := 0;
  End;
  PrSec[P] := Nets[N].Sec;
  PrBand[P] := Ord(Is5(N));
  PrDemo[P] := Nets[N].Bssid[0] = $02;
  Inc(PrCount[P]);
  PrLast[P] := NowStr;
End;

{ toutes les 250 ms }
Procedure SimStep;
Var T, N : LongInt;
Begin
  If ConnState = 0 Then Exit;
  N := ConnNet;
  If (N < 0) Or (N >= NNet) Or Not Nets[N].Present Then
  Begin
    SimDisconnect('Connexion perdue (r'#130'seau hors de port'#130'e)');
    Exit;
  End;
  T := MsNow - ConnT;
  Case ConnState Of
    1 :
      If T >= 900 Then
      Begin
        CLogAdd('Associ'#130' (AID ' + IStr(1 + Rnd(30)) + ')');
        If Nets[N].Sec = 0 Then
        Begin
          ConnState := 3;
          CLogAdd('R'#130'seau ouvert : aucune authentification, trafic non chiffr'#130);
          CLogAdd('Demande DHCP (DISCOVER)');
        End
        Else
        Begin
          ConnState := 2;
          If Nets[N].Sec = 1 Then CLogAdd('Authentification WEP (cl'#130' de ' + IStr(ConnPwLen) + ' caract'#138'res)')
          Else If Nets[N].Sec = 3 Then CLogAdd('Authentification SAE (WPA3, '#130'change Dragonfly)')
          Else CLogAdd(''#144'change en 4 temps (EAPOL, WPA2)');
        End;
        ConnT := MsNow;
        Dirty := True;
      End;
    2 :
      If T >= 1400 Then
      Begin
        If Nets[N].Sec = 1 Then CLogAdd('Cl'#130' WEP accept'#130'e')
        Else CLogAdd('Cl'#130's PTK et GTK install'#130'es (AES-CCMP)');
        CLogAdd('Demande DHCP (DISCOVER)');
        ConnState := 3; ConnT := MsNow;
        Dirty := True;
      End;
    3 :
      If T >= 1000 Then
      Begin
        ConnIp := (192 Shl 24) Or (168 Shl 16) Or (1 Shl 8) Or (100 + N);
        CLogAdd('Adresse ' + IpStr(ConnIp) + ' (bail de 24 h, simul'#130')');
        CLogAdd('Connect'#130' '#133' ' + SsidOf(N));
        ConnState := 4; ConnT := MsNow;
        ConnPwLen := 0;
        If ConnSave Then
        Begin
          ProfileUse(N);
          WriteIni(IniName);
          CLogAdd('Profil enregistr'#130' dans ' + IniName + ' (sans mot de passe)');
        End;
        Dirty := True;
      End;
  End;
End;

Function ConnStateStr : String;
Begin
  Case ConnState Of
    0 : ConnStateStr := 'non connect'#130;
    1 : ConnStateStr := 'association...';
    2 : ConnStateStr := 'authentification...';
    3 : ConnStateStr := 'adresse DHCP...';
    4 : ConnStateStr := 'connect'#130;
  Else
    ConnStateStr := '?';
  End;
End;

{ ==================================================================== }
{ C:\WIFI.INI : profils SANS mot de passe, et options                    }
{ ==================================================================== }

Procedure WriteIni(Name : String);
Var F : Text; K : LongInt;
Begin
  Assign(F, Name);
  Rewrite(F);
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; ' + Name + ' - profils WiFi d''OS2-Zero (WIFI.EXE)');
  WriteLn(F, '; Les mots de passe ne sont JAMAIS enregistres : ils sont redemandes a');
  WriteLn(F, '; chaque connexion.');
  WriteLn(F);
  WriteLn(F, '[Options]');
  WriteLn(F, 'ProposerDemo=' + IStr(Ord(AskDemo)));
  WriteLn(F, 'Bande24=' + IStr(Ord(Show24)));
  WriteLn(F, 'Bande5=' + IStr(Ord(Show5)));
  WriteLn(F, 'Masques=' + IStr(Ord(ShowHidden)));
  WriteLn(F, 'Tri=' + IStr(SortCol));
  WriteLn(F, 'TriInverse=' + IStr(Ord(SortDesc)));
  For K := 0 To NProf - 1 Do
  Begin
    WriteLn(F);
    WriteLn(F, '[Profil]');
    WriteLn(F, 'SSID=' + PrSsid[K]);
    WriteLn(F, 'Securite=' + SecShort[PrSec[K] Mod 6]);
    If PrBand[K] <> 0 Then WriteLn(F, 'Bande=5 GHz') Else WriteLn(F, 'Bande=2,4 GHz');
    WriteLn(F, 'Connexions=' + IStr(PrCount[K]));
    WriteLn(F, 'Derniere=' + PrLast[K]);
    WriteLn(F, 'Demonstration=' + IStr(Ord(PrDemo[K])));
  End;
  Close(F);
  K := IOResult;
End;

Procedure ReadIni(Name : String);
Var F : Text; S, Key, V : String; K, N, E, P : LongInt;
Begin
  NProf := 0;
  Assign(F, Name);
  Reset(F);
  If IOResult <> 0 Then Exit;
  P := -1;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    If IOResult <> 0 Then Break;
    S := Trim0(S);
    If (S = '') Or (S[1] = ';') Then Continue;
    If UpStr(S) = '[PROFIL]' Then
    Begin
      If NProf < MaxProf Then
      Begin
        P := NProf;
        Inc(NProf);
        PrSsid[P] := ''; PrSec[P] := 2; PrBand[P] := 0; PrCount[P] := 0; PrLast[P] := ''; PrDemo[P] := False;
      End
      Else P := -1;
      Continue;
    End;
    If S[1] = '[' Then
    Begin
      P := -1;
      Continue;
    End;
    K := Pos('=', S);
    If K = 0 Then Continue;
    Key := UpStr(Trim0(Copy(S, 1, K - 1)));
    V := Trim0(Copy(S, K + 1, 255));
    Val(V, N, E);
    If E <> 0 Then N := -1;
    If P >= 0 Then
    Begin
      If Key = 'SSID' Then PrSsid[P] := Copy(V, 1, 32)
      Else If Key = 'SECURITE' Then
      Begin
        For E := 0 To 5 Do
          If UpStr(V) = UpStr(SecShort[E]) Then PrSec[P] := E;
      End
      Else If Key = 'BANDE' Then PrBand[P] := Ord(Pos('5', V) = 1)
      Else If Key = 'CONNEXIONS' Then
      Begin
        If N >= 0 Then PrCount[P] := N;
      End
      Else If Key = 'DERNIERE' Then PrLast[P] := Copy(V, 1, 16)
      Else If Key = 'DEMONSTRATION' Then PrDemo[P] := N = 1;
    End
    Else
    Begin
      If Key = 'PROPOSERDEMO' Then AskDemo := N <> 0
      Else If Key = 'BANDE24' Then Show24 := N <> 0
      Else If Key = 'BANDE5' Then Show5 := N <> 0
      Else If Key = 'MASQUES' Then ShowHidden := N <> 0
      Else If Key = 'TRI' Then
      Begin
        If (N >= 0) And (N <= 5) Then SortCol := N;
      End
      Else If Key = 'TRIINVERSE' Then SortDesc := N = 1;
    End;
  End;
  Close(F);
  K := IOResult;
  { un profil sans nom ne sert a rien }
  K := 0;
  While K < NProf Do
    If PrSsid[K] = '' Then
    Begin
      For N := K + 1 To NProf - 1 Do
      Begin
        PrSsid[N - 1] := PrSsid[N]; PrSec[N - 1] := PrSec[N]; PrBand[N - 1] := PrBand[N];
        PrCount[N - 1] := PrCount[N]; PrLast[N - 1] := PrLast[N]; PrDemo[N - 1] := PrDemo[N];
      End;
      Dec(NProf);
    End
    Else Inc(K);
  If Not Show24 And Not Show5 Then
  Begin
    Show24 := True; Show5 := True;
  End;
End;

Procedure DelProfile(P : LongInt);
Var N : LongInt;
Begin
  If (P < 0) Or (P >= NProf) Then Exit;
  For N := P + 1 To NProf - 1 Do
  Begin
    PrSsid[N - 1] := PrSsid[N]; PrSec[N - 1] := PrSec[N]; PrBand[N - 1] := PrBand[N];
    PrCount[N - 1] := PrCount[N]; PrLast[N - 1] := PrLast[N]; PrDemo[N - 1] := PrDemo[N];
  End;
  Dec(NProf);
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

{ symbole WiFi : point et trois arcs en eventail (90 degres) ; X, Y :
  coin haut gauche d'un carre de 22 points ; N : arcs allumes (0 a 3) }
Procedure WifiLogo(X, Y, N, C, COff : LongInt);
Var Px, Py, Dx, Dy, D2, K, Col : LongInt;
Begin
  For Py := 0 To 21 Do
    For Px := 0 To 21 Do
    Begin
      Dx := Px - 11; Dy := 20 - Py;
      D2 := Dx * Dx + Dy * Dy;
      Col := -1;
      If D2 <= 3 Then Col := C
      Else If (Dy > 0) And (Abs(Dx) <= Dy) Then
        For K := 1 To 3 Do
          If (D2 >= (K * 5 - 2) * (K * 5 - 2)) And (D2 <= K * 5 * K * 5) Then
          Begin
            If K <= N Then Col := C Else Col := COff;
          End;
      If Col >= 0 Then Pix(X + Px, Y + Py, Col);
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

Function DemoTag : String;
Begin
  If DemoOn Then DemoTag := ' - d'#130'monstration, donn'#130'es simul'#130'es' Else DemoTag := '';
End;

{ message au centre d'une zone vide (lignes separees par |) }
Procedure CenterMsg(CX, Y : LongInt; S : String; C : LongInt);
Var K : LongInt;
Begin
  While S <> '' Do
  Begin
    K := Pos('|', S);
    If K = 0 Then K := Length(S) + 1;
    TxtC(CX, Y, Copy(S, 1, K - 1), C);
    Delete(S, 1, K);
    Y := Y + 16;
  End;
End;

Function NoDriverText : String;
Var S : String;
Begin
  S := 'OS2-Zero n''a pas encore de pilote WiFi (802.11) :|la recherche des r'#130'seaux sans fil est impossible.|';
  If NWifiAd = 0 Then S := S + 'Aucun adaptateur WiFi vu (PCI'
  Else S := S + IStr(NWifiAd) + ' adaptateur(s) WiFi reconnu(s) (PCI';
  If UsbScanned Then S := S + ' et USB).|' Else S := S + ' ; USB : pas cherch'#130').|';
  NoDriverText := S + 'Voir l''onglet Adaptateurs ; R'#130'seaux -> Mode|d'#130'monstration (F9) montre des donn'#130'es simul'#130'es.';
End;

{ --- page Reseaux --- }

Procedure DrawList;
Var K, D, Y, C, Fg, X : LongInt; S : String;
Begin
  If DemoOn Then S := 'R'#130'seaux simul'#130's (' + IStr(NOrd) + ') - d'#130'monstration'
  Else S := 'R'#130'seaux sans fil (aucun pilote WiFi)';
  Group(LX1, LY1, LX2, LY2, S);
  Box(LX1 + 6, 44, LX2 - 22, LY2 - 6, cWhite);
  Sunken(LX1 + 5, 43, LX2 - 21, LY2 - 5);
  Box(LX1 + 7, LHdr, LX2 - 23, 61, cGray);
  HLine(LX1 + 7, LX2 - 23, 61, cDGray);
  For K := 0 To 5 Do
  Begin
    S := ColName[K];
    If K = SortCol Then
    Begin
      If SortDesc Then S := S + ' ' + #31 Else S := S + ' ' + #30;
      Txt(ColX[K], LHdr, S, cDBlue);
    End
    Else Txt(ColX[K], LHdr, S, cBlack);
    If K > 0 Then VLine(ColX[K] - 5, LHdr, 60, cDGray);
  End;
  If NOrd = 0 Then
  Begin
    If DemoOn Then CenterMsg((LX1 + LX2 - 16) Div 2, 120, 'Recherche (d'#130'monstration)...', cDGray)
    Else CenterMsg((LX1 + LX2 - 16) Div 2, 104, NoDriverText, cDGray);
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
    End;
    C := NetCol[D Mod 12];
    Box(13, Y + 4, 19, Y + 10, C);
    If (D = ConnNet) And (ConnState > 0) Then
    Begin
      Frame(11, Y + 2, 21, Y + 12, cGreen);
      Frame(12, Y + 3, 20, Y + 11, cDGreen);
    End
    Else Frame(12, Y + 3, 20, Y + 11, Fg);
    S := SsidOf(D);
    If Nets[D].Hidden And (D <> Sel) Then Txt(ColX[0], Y, Cut(S, 18), cDGray)
    Else Txt(ColX[0], Y, Cut(S, 18), Fg);
    Txt(ColX[1], Y, MacStr(@Nets[D].Bssid), Fg);
    Txt(ColX[2], Y, LPad(IStr(Nets[D].Chan), 3), Fg);
    Txt(ColX[3], Y, BandStr(D), Fg);
    X := Fg;
    If (Nets[D].Sec <= 1) And (D <> Sel) Then X := cDRed;
    Txt(ColX[4], Y, SecShort[Nets[D].Sec], X);
    Txt(ColX[5], Y, LPad(IStr(Nets[D].Rssi), 4), Fg);
    If D = Sel Then Box(ColX[5] + 37, Y + 1, ColX[5] + 70, Y + 14, cWhite);
    SigBars(ColX[5] + 39, Y + 1, Nets[D].Rssi);
  End;
  ScrollBar(LX2 - 21, 43, LY2 - 5, ListTop, LRows, NOrd);
End;

Procedure DrawConnBox;
Var Y : LongInt; S : String; Dis : Boolean;
Begin
  If DemoOn Then Group(KX1, KY1, KX2, KY2, 'Connexion (WiFi simul'#130'e)') Else Group(KX1, KY1, KX2, KY2, 'Connexion');
  Y := KY1 + 18;
  If DemoOn Then
  Begin
    If ConnState = 0 Then S := 'WiFi (d'#130'mo) : non connect'#130
    Else S := 'WiFi (d'#130'mo) : ' + ConnStateStr + ' ' + Cut(SsidOf(ConnNet), 20);
    If ConnState = 4 Then Txt(KX1 + 10, Y, Cut(S, 52), cDGreen) Else Txt(KX1 + 10, Y, Cut(S, 52), cBlack);
    Y := Y + 16;
    If ConnState = 4 Then
      Txt(KX1 + 10, Y, Cut('  ' + IpStr(ConnIp) + ' (simul'#130'e), ' + IStr(MaxRate(ConnNet)) + ' Mbit/s, ' +
          IStr(Nets[ConnNet].Rssi) + ' dBm', 52), cBlack)
    Else If ConnState > 0 Then
    Begin
      Box(KX1 + 26, Y + 3, KX1 + 26 + 200, Y + 12, cWhite);
      Sunken(KX1 + 25, Y + 2, KX1 + 27 + 200, Y + 13);
      Box(KX1 + 27, Y + 4, KX1 + 26 + ConnState * 50, Y + 11, cDBlue);
    End
    Else Txt(KX1 + 10, Y, '  Choisissez un r'#130'seau, puis Se connecter.', cDGray);
  End
  Else
  Begin
    Txt(KX1 + 10, Y, 'WiFi : aucun pilote 802.11 dans OS2-Zero', cDRed);
    Y := Y + 16;
    If NWifiAd = 0 Then S := '  Adaptateurs WiFi vus : aucun' Else S := '  Adaptateurs WiFi vus : ' + IStr(NWifiAd);
    If Not UsbScanned Then S := S + ' (USB non cherch'#130')';
    Txt(KX1 + 10, Y, Cut(S, 52), cBlack);
  End;
  Y := Y + 20;
  Txt(KX1 + 10, Y, 'Filaire (TCPIP32, r'#130'el) :', cDBlue);
  Y := Y + 16;
  If (WkGen > 0) And (WInfo[0] = 2) Then Txt(KX1 + 10, Y, Cut('  ' + WiredLine, 52), cDGreen)
  Else Txt(KX1 + 10, Y, Cut('  ' + WiredLine, 52), cBlack);
  { actions }
  Group(BX1, BY1, BX2, BY2, 'Actions');
  Dis := Not DemoOn Or (Sel < 0);
  Button(BtnX1, BtnY[0], BtnX2, BtnY[0] + 23, 'Se connecter...', False, Dis);
  Button(BtnX1, BtnY[1], BtnX2, BtnY[1] + 23, 'D'#130'connecter', False, ConnState = 0);
  Button(BtnX1, BtnY[2], BtnX2, BtnY[2] + 23, 'Profils...', False, False);
End;

{ --- page Signal --- }

Function RssiY(R, Y1, Y2 : LongInt) : LongInt;
Begin
  If R > RTop Then R := RTop;
  If R < RBot Then R := RBot;
  RssiY := Y1 + ((RTop - R) * (Y2 - Y1)) Div (RTop - RBot);
End;

Procedure DrawSignal;
Var K, D, R, A, X, Y, PX, PY, Gap, C, Pass, N : LongInt; S : String;
Begin
  If Span = 60 Then S := 'Force du signal (dBm), 60 s' Else S := 'Force du signal (dBm), 5 min';
  Group(4, 28, 627, 397, S + DemoTag);
  Box(PX1, PY1, PX2, PY2, cWhite);
  Sunken(PX1 - 1, PY1 - 1, PX2 + 1, PY2 + 1);
  R := RTop;
  While R >= RBot Do
  Begin
    Y := RssiY(R, PY1, PY2);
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
  If Span = 60 Then Txt(PX1, PY2 + 4, '-60 s', cBlack) Else Txt(PX1, PY2 + 4, '-5 min', cBlack);
  Txt(PX2 - 8 * 10 + 1, PY2 + 4, 'maintenant', cBlack);
  { legende }
  Txt(PX2 + 12, PY1 - 2, 'R'#130'seau', cDBlue);
  Txt(PX2 + 12 + 8 * 15, PY1 - 2, 'dBm', cDBlue);
  N := 0;
  For K := 0 To NOrd - 1 Do
  Begin
    D := Order[K];
    If N >= 18 Then Break;
    Y := PY1 + 16 + N * 16;
    If D = Sel Then Box(PX2 + 8, Y, 622, Y + 15, cDBlue);
    Box(PX2 + 12, Y + 4, PX2 + 18, Y + 10, NetCol[D Mod 12]);
    If D = Sel Then C := cWhite Else C := cBlack;
    Txt(PX2 + 24, Y, Cut(SsidOf(D), 13), C);
    Txt(PX2 + 12 + 8 * 15, Y, LPad(IStr(Nets[D].Rssi), 4), C);
    Inc(N);
  End;
  If (NSamples = 0) Or (NOrd = 0) Then
  Begin
    If DemoOn Then CenterMsg((PX1 + PX2) Div 2, (PY1 + PY2) Div 2 - 8, 'Pas encore de mesure', cDGray)
    Else CenterMsg((PX1 + PX2) Div 2, (PY1 + PY2) Div 2 - 40, 'Aucun pilote WiFi : pas de mesure.|' +
                   'R'#130'seaux -> Mode d'#130'monstration (F9)|montre des signaux simul'#130's.', cDGray);
    Exit;
  End;
  For Pass := 0 To 1 Do
    For K := 0 To NOrd - 1 Do
    Begin
      D := Order[K];
      If (Pass = 0) = (D = Sel) Then Continue;
      C := NetCol[D Mod 12];
      PX := -1; PY := 0; Gap := 0;
      For A := Span - 1 DownTo 0 Do
      Begin
        If A >= NSamples Then Continue;
        R := Hist[D, (HPos - A + HistN) Mod HistN];
        X := PX2 - (A * (PX2 - PX1)) Div (Span - 1);
        If R = 0 Then
        Begin
          Inc(Gap);
          If Gap > 3 Then PX := -1;
          Continue;
        End;
        Y := RssiY(R - 128, PY1, PY2);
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
End;

{ --- page Canaux --- }

Procedure Trapeze(XL, XR, Y0, YT, C : LongInt; Thick : Boolean; Lbl : String);
Var M : LongInt;
Begin
  M := (XR - XL) Div 8;
  If M < 2 Then M := 2;
  Line(XL, Y0, XL + M, YT, C);
  Line(XL + M, YT, XR - M, YT, C);
  Line(XR - M, YT, XR, Y0, C);
  If Thick Then
  Begin
    Line(XL + 1, Y0, XL + M + 1, YT + 1, C);
    Line(XL + M, YT + 1, XR - M, YT + 1, C);
    Line(XR - M - 1, YT + 1, XR - 1, Y0, C);
  End;
  { l'etiquette est posee plus tard (PlaceLabels) pour eviter qu'elles se
    recouvrent }
  If (Lbl <> '') And (NLbl < MaxNet) Then
  Begin
    M := (XR - XL) Div 8;
    If M < 10 Then M := 10;
    LblS[NLbl] := Copy(Lbl, 1, M);
    LblCx[NLbl] := (XL + XR) Div 2;
    LblY[NLbl] := YT - 16;
    LblC[NLbl] := C;
    Inc(NLbl);
  End;
End;

{ pose les etiquettes des trapezes : une etiquette qui en recouvre une
  autre deja posee monte de 16 points (ou descend sous le sommet s'il n'y
  a plus de place) ; Y1 : haut du graphique }
Procedure PlaceLabels(Y1 : LongInt);
Var K, J, X1, X2, Y, Tries : LongInt; Hit : Boolean;
Begin
  For K := 0 To NLbl - 1 Do
  Begin
    X1 := LblCx[K] - Length(LblS[K]) * 4;
    X2 := X1 + Length(LblS[K]) * 8;
    Y := LblY[K];
    If Y < Y1 Then Y := Y1;
    Tries := 0;
    Repeat
      Hit := False;
      For J := 0 To K - 1 Do
        If (X1 < LblCx[J] + Length(LblS[J]) * 4 + 4) And (X2 + 4 > LblCx[J] - Length(LblS[J]) * 4) And
           (Abs(Y - LblY[J]) < 16) Then Hit := True;
      If Hit Then
      Begin
        Y := Y - 16;
        If Y < Y1 Then Y := LblY[K] + 32 + Tries * 16;
        Inc(Tries);
      End;
    Until Not Hit Or (Tries > 6);
    LblY[K] := Y;
    TxtC(LblCx[K], Y, LblS[K], LblC[K]);
  End;
  NLbl := 0;
End;

Procedure ChanAxis(Y1, Y2 : LongInt);
Var R, Y, X : LongInt;
Begin
  Box(CX1, Y1, CX2, Y2, cWhite);
  Sunken(CX1 - 1, Y1 - 1, CX2 + 1, Y2 + 1);
  R := RTop;
  While R >= RBot Do
  Begin
    Y := RssiY(R, Y1, Y2);
    If (R <> RTop) And (R <> RBot) Then
    Begin
      X := CX1;
      While X <= CX2 Do
      Begin
        Pix(X, Y, cGray);
        X := X + 3;
      End;
    End;
    If (R Mod 20) = 0 Then Txt(8, Y - 8, LPad(IStr(R), 4), cBlack);
    R := R - 10;
  End;
End;

Function F24X(F : LongInt) : LongInt;
Begin
  F24X := CX1 + ((F - 2400) * (CX2 - CX1)) Div 96;
End;

Function S5X(S : LongInt) : LongInt;
Begin
  S5X := CX1 + (S * (CX2 - CX1)) Div N5;
End;

Procedure DrawChannels;
Var K, D, C, Lo, Hi, X, Y, S1, S2 : LongInt; S : String;
Begin
  { 2,4 GHz }
  S := 'Canaux 2,4 GHz' + DemoTag;
  Group(4, 28, 627, 210, S);
  ChanAxis(C24Y1, C24Y2);
  For C := 1 To 14 Do
  Begin
    If C = 14 Then X := F24X(2484) Else X := F24X(2407 + 5 * C);
    VLine(X, C24Y2 - 3, C24Y2, cDGray);
    If C < 10 Then Txt(X - 4, C24Y2 + 3, IStr(C), cBlack) Else Txt(X - 8, C24Y2 + 3, IStr(C), cBlack);
  End;
  { 5 GHz }
  S := 'Canaux 5 GHz' + DemoTag;
  Group(4, 214, 627, 397, S);
  { zone DFS : fond pointille }
  X := S5X(4);
  While X < S5X(20) Do
  Begin
    Y := C5Y1 + 2 + (X Mod 2);
    While Y < C5Y2 Do
    Begin
      Pix(X, Y, cGray);
      Y := Y + 6;
    End;
    X := X + 2;
  End;
  ChanAxis(C5Y1, C5Y2);
  X := S5X(4);
  While X < S5X(20) Do
  Begin
    Y := C5Y1 + 2 + ((X Div 2) Mod 2) * 3;
    While Y < C5Y2 Do
    Begin
      Pix(X, Y, cGray);
      Y := Y + 6;
    End;
    X := X + 2;
  End;
  TxtC((S5X(4) + S5X(20)) Div 2, C5Y1 + 2, 'DFS (radar) : canaux 52 '#133' 144', cDGray);
  For K := 0 To N5 - 1 Do
  Begin
    X := (S5X(K) + S5X(K + 1)) Div 2;
    VLine(X, C5Y2 - 3, C5Y2, cDGray);
    If (K Mod 2) = 0 Then TxtC(X, C5Y2 + 3, IStr(Ch5[K]), cBlack);
    If (K = 8) Or (K = 20) Then VLine(S5X(K), C5Y1, C5Y2, cDGray);
  End;
  If NOrd = 0 Then
  Begin
    If Not DemoOn Then
    Begin
      CenterMsg((CX1 + CX2) Div 2, 90, 'Aucun pilote WiFi : occupation des canaux inconnue.', cDGray);
      CenterMsg((CX1 + CX2) Div 2, 280, 'R'#130'seaux -> Mode d'#130'monstration (F9) : donn'#130'es simul'#130'es.', cDGray);
    End;
    Exit;
  End;
  { reseaux : les autres, puis le reseau choisi par-dessus ; 2,4 GHz puis
    5 GHz (les etiquettes de chaque bande sont posees ensemble) }
  NLbl := 0;
  For C := 0 To 1 Do
    For K := 0 To NOrd - 1 Do
    Begin
      D := Order[K];
      If ((C = 0) = (D = Sel)) Or Is5(D) Then Continue;
      Span24(D, Lo, Hi);
      Trapeze(F24X(Lo), F24X(Hi), C24Y2, RssiY(Nets[D].Rssi, C24Y1, C24Y2), NetCol[D Mod 12], D = Sel, SsidOf(D));
    End;
  PlaceLabels(C24Y1);
  For C := 0 To 1 Do
    For K := 0 To NOrd - 1 Do
    Begin
      D := Order[K];
      If ((C = 0) = (D = Sel)) Or Not Is5(D) Then Continue;
      Span5(D, S1, S2);
      Trapeze(S5X(S1) + 1, S5X(S2 + 1) - 1, C5Y2, RssiY(Nets[D].Rssi, C5Y1, C5Y2), NetCol[D Mod 12], D = Sel,
              SsidOf(D));
    End;
  PlaceLabels(C5Y1 + 18);
  { conseils }
  S := 'Conseil : canal ' + IStr(Best24);
  Box(627 - 12 - Length(S) * 8, 28, 619, 43, cGray);
  Txt(627 - 10 - Length(S) * 8, 28, S, cDGreen);
  S := 'Conseil : canal ' + IStr(Best5);
  Box(627 - 12 - Length(S) * 8, 214, 619, 229, cGray);
  Txt(627 - 10 - Length(S) * 8, 214, S, cDGreen);
End;

{ --- vues de texte --- }

{ une ligne de texte ; coupee a 74 colonnes, la suite alignee apres le
  deux-points (ou en retrait) }
Procedure AddL(S : String);
Var K, Ind, C : LongInt; Pre : String;
Begin
  Ind := Pos(': ', S);
  If (Ind = 0) Or (Ind > 40) Then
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
  AddL('  ' + RPad(K, 24) + ': ' + V);
End;

Procedure AddDetails(D : LongInt);
Var S : String; P : LongInt;
Begin
  AddT(SsidOf(D));
  If DemoOn Then AddL('  (r'#130'seau SIMUL'#144' du mode d'#130'monstration : rien n''a '#130't'#130' capt'#130')');
  AddKV('SSID', SsidOf(D));
  If Nets[D].Hidden Then AddKV('Diffusion du nom', 'non (r'#130'seau masqu'#130')');
  AddKV('BSSID (point d''acc'#138's)', MacStr(@Nets[D].Bssid) + ' (adresse fictive)');
  AddKV('Canal', IStr(Nets[D].Chan) + ' (' + IStr(Freq(D)) + ' MHz), bande ' + BandStr(D));
  S := IStr(Nets[D].Width) + ' MHz';
  If (Nets[D].Width = 40) And Not Is5(D) Then
  Begin
    If Nets[D].Chan <= 7 Then S := S + ' (canal secondaire au-dessus)' Else S := S + ' (canal secondaire au-dessous)';
  End;
  AddKV('Largeur du canal', S);
  If Is5(D) And (Nets[D].Chan >= 52) And (Nets[D].Chan <= 144) Then
    AddKV('DFS', 'oui : le point d''acc'#138's doit '#130'couter les radars');
  AddKV('Norme', StdName[Nets[D].Std]);
  AddKV('D'#130'bit maximal', IStr(MaxRate(D)) + ' Mbit/s (2 flux spatiaux)');
  AddKV('S'#130'curit'#130, SecLong[Nets[D].Sec]);
  Case Nets[D].Sec Of
    0 : AddKV('Attention', 'trafic non chiffr'#130' : utilisez HTTPS, SSH ou un RPV');
    1 : AddKV('Attention', 'WEP se casse en quelques minutes : '#133' '#130'viter');
    5 : AddKV('Authentification', 'EAP (nom d''utilisateur et certificat du serveur)');
  End;
  If Nets[D].Rssi > -127 Then
  Begin
    AddKV('Signal', IStr(Nets[D].Rssi) + ' dBm (' + Quality(Nets[D].Rssi) + ', ' + IStr(QualPct(Nets[D].Rssi)) +
          ' %)');
    AddKV('Bruit, rapport S/B', '-92 dBm, ' + IStr(Nets[D].Rssi + 92) + ' dB');
  End;
  If Nets[D].RCnt > 0 Then
  Begin
    AddKV('Signal minimum', IStr(Nets[D].RMin) + ' dBm');
    AddKV('Signal maximum', IStr(Nets[D].RMax) + ' dBm');
    AddKV('Signal moyen', IStr(Nets[D].RSum Div Nets[D].RCnt) + ' dBm (' + IStr(Nets[D].RCnt) + ' mesures)');
  End;
  If Nets[D].First <> 0 Then
  Begin
    AddKV('Premi'#138're d'#130'tection', 'il y a ' + Dur(MsNow - Nets[D].First));
    AddKV('Derni'#138're d'#130'tection', 'il y a ' + Dur(MsNow - Nets[D].Last));
  End;
  AddKV('Voisins de canal', IStr(Overlaps(D)) + ' r'#130'seau(x) sur des canaux qui se chevauchent');
  P := ProfOf(Nets[D].Ssid);
  If P >= 0 Then
    AddKV('Profil enregistr'#130, 'oui (' + IStr(PrCount[P]) + ' connexion(s), derni'#138're : ' + PrLast[P] + ')')
  Else AddKV('Profil enregistr'#130, 'non');
  If (D = ConnNet) And (ConnState > 0) Then AddKV('Connexion (simul'#130'e)', ConnStateStr);
End;

Procedure AddConnInfo;
Var K : LongInt; S : String;
Begin
  AddT('Connexion filaire actuelle (r'#130'elle, TCPIP32.DLL)');
  If WkGen = 0 Then AddL('  Lecture de l'''#130'tat de TCPIP32.DLL...')
  Else
  Begin
    Case WInfo[0] Of
      0 : S := 'aucune carte r'#130'seau reconnue';
      1 : S := 'carte pr'#130'sente, sans adresse IP';
    Else
      S := 'configur'#130'e';
    End;
    If (WInfo[14] And 1) <> 0 Then S := S + ' (interface d'#130'sactiv'#130'e : IP_INTERFACE=OFF)';
    AddKV('Interface lan0', S);
    If WInfo[0] <> 0 Then
    Begin
      AddKV('Carte (pilote)', CardDesc);
      If CardMac <> '' Then AddKV('Adresse MAC', CardMac);
      If WInfo[6] <> 0 Then AddKV('Lien', 'connect'#130) Else AddKV('Lien', 'd'#130'connect'#130' ou inconnu');
    End
    Else AddL('  ' + ZStr(LongInt(@WTxt), 250));
    If WInfo[1] <> 0 Then
    Begin
      AddKV('Adresse IP', IpStr(WInfo[1]));
      AddKV('Masque', IpStr(WInfo[2]));
      If WInfo[3] <> 0 Then AddKV('Passerelle', IpStr(WInfo[3])) Else AddKV('Passerelle', 'aucune');
      If WInfo[4] <> 0 Then AddKV('DNS', IpStr(WInfo[4])) Else AddKV('DNS', 'aucun');
      If WInfo[13] <> 0 Then AddKV('DNS secondaire', IpStr(WInfo[13]));
      If WInfo[5] = 1 Then
      Begin
        S := 'DHCP';
        If WInfo[12] <> 0 Then S := S + ' (serveur ' + IpStr(WInfo[12]) + ')';
        AddKV('Configuration', S);
        If WInfo[9] > 0 Then AddKV('Bail', Dur(WInfo[9] * 1000));
      End
      Else AddKV('Configuration', 'adresse fixe (IP_ADDRESS de CONFIG.SYS)');
    End;
    AddKV('Trames re'#135'ues', IStr(WInfo[7]) + ' (' + IStr(WStat[2]) + ' octets)');
    AddKV('Trames envoy'#130'es', IStr(WInfo[8]) + ' (' + IStr(WStat[3]) + ' octets)');
  End;
  AddL('  Relu toutes les 2 s ; l''objet TCP/IP (TCPCFG) change la configuration.');
  AddT('Connexion WiFi');
  If Not DemoOn Then
  Begin
    AddL('  Aucune. OS2-Zero n''a pas encore de pilote WiFi (802.11) ; le r'#130'seau');
    AddL('  passe par la carte filaire ci-dessus.');
  End
  Else
  Begin
    AddL('  D'#144'MONSTRATION : connexion SIMUL'#144'E, aucune trame n''est '#130'mise.');
    AddKV(''#144'tat', ConnStateStr);
    If ConnState > 0 Then
    Begin
      AddKV('R'#130'seau', SsidOf(ConnNet) + ' (' + MacStr(@Nets[ConnNet].Bssid) + ')');
      AddKV('Canal', IStr(Nets[ConnNet].Chan) + ' (' + BandStr(ConnNet) + ', ' + IStr(Nets[ConnNet].Width) + ' MHz)');
      AddKV('S'#130'curit'#130, SecLong[Nets[ConnNet].Sec]);
      AddKV('Signal', IStr(Nets[ConnNet].Rssi) + ' dBm (' + Quality(Nets[ConnNet].Rssi) + ')');
      If ConnState = 4 Then
      Begin
        AddKV('Adresse IP (simul'#130'e)', IpStr(ConnIp));
        AddKV('Masque, passerelle', '255.255.255.0, 192.168.1.1 (simul'#130's)');
        AddKV('D'#130'bit du lien', IStr(MaxRate(ConnNet)) + ' Mbit/s');
        AddKV('Connect'#130' depuis', Dur(MsNow - ConnT));
      End;
    End;
    If CLogN > 0 Then
    Begin
      AddT('Journal de la connexion simul'#130'e (aucun mot de passe n''y figure)');
      For K := 0 To CLogN - 1 Do AddL('  ' + CLog[K]);
    End;
  End;
End;

Procedure AddAdapterInfo;
Var K, N : LongInt; S : String;
Begin
  AddT('Pilotes WiFi');
  AddL('  OS2-Zero n''a pas encore de pilote 802.11 (WiFi) : les adaptateurs sont');
  AddL('  reconnus, mais la recherche des r'#130'seaux et la connexion sans fil sont');
  AddL('  impossibles. Le r'#130'seau passe par la carte filaire (TCPIP32.DLL et');
  AddL('  E1000, PCNET, ENA ou XENNET). Le pilote de r'#130'f'#130'rence et le micrologiciel');
  AddL('  indiqu'#130's ci-dessous sont ceux qu''un pilote devrait charger.');
  If DemoOn Then
  Begin
    AddT('Adaptateur SIMUL'#144' (mode d'#130'monstration)');
    AddKV('Nom', 'Intel Wi-Fi 6 AX200 (fictif, d'#130'monstration)');
    AddKV('Micrologiciel', 'iwlwifi-cc-a0-*.ucode (non charg'#130' : simulation)');
  End;
  AddT('Adaptateurs WiFi trouv'#130's (' + IStr(NWifiAd) + ')');
  N := 0;
  For K := 0 To NAd - 1 Do
  Begin
    If (AdKind[K] <> 'W') And (AdKind[K] <> '?') Then Continue;
    Inc(N);
    AddL('  ' + AdName(K));
    AddKV('  Bus', AdLine(K));
    AddKV('  Identifiants', IdKey(AdVid[K], AdDid[K]) + ' (' + VenName(AdVid[K]) + ')');
    If AdBus[K] = 0 Then AddKV('  Classe PCI', Hex4(AdCls[K] Shr 8) + 'h (' + PciClassName(AdCls[K]) + ')');
    AddKV('  Norme', AdStd(K));
    AddKV('  Pilote de r'#130'f'#130'rence', AdDrv(K) + ' (Linux)');
    AddKV('  Micrologiciel exig'#130, AdFw(K));
    AddKV('  '#144'tat', 'aucun pilote dans OS2-Zero');
  End;
  If N = 0 Then
  Begin
    AddL('  Aucun adaptateur WiFi sur le bus PCI (classes 02h/80h et 0Dh, table de');
    AddL('  ' + IStr(NPciTab) + ' puces)' + ' ni parmi les cl'#130's USB connues (' + IStr(NUsbTab) + ' mod'#138'les).');
    If Not UsbScanned Then AddL('  Les cl'#130's USB n''ont pas '#130't'#130' cherch'#130'es (voir plus bas).');
  End;
  For K := 0 To NAd - 1 Do
    If (AdKind[K] = 'B') Or (AdKind[K] = 'M') Or (AdKind[K] = 'R') Then
    Begin
      If AdKind[K] = 'B' Then AddT('Indice : carte combin'#130'e')
      Else If AdKind[K] = 'M' Then AddT('Cl'#130' WiFi en mode disque')
      Else AddT('Adaptateur RNDIS');
      AddL('  ' + AdName(K) + ' (' + IdKey(AdVid[K], AdDid[K]) + ', ' + AdLine(K) + ')');
      AddL('  ' + AdFw(K));
    End;
  AddT('Bus PCI (' + IStr(NPciAll) + ' fonctions lues, rien n''est '#130'crit)');
  N := 0;
  For K := 0 To NPd - 1 Do
  Begin
    AddL(Cut('  ' + BdfStr(PdBdf[K]) + '  ' + IdKey(PdVid[K], PdDid[K]) + '  ' + PciClassName(PdCls[K]) + ', r'#130'vision ' +
             Hex2(PdRev[K]), 74));
    If FindPci(PdVid[K], PdDid[K]) >= 0 Then S := Field(PciTab[FindPci(PdVid[K], PdDid[K])], 2)
    Else If EthName(PdVid[K], PdDid[K]) <> '' Then S := EthName(PdVid[K], PdDid[K])
    Else S := VenName(PdVid[K]);
    If S <> '' Then AddL(Cut('             ' + S, 74));
    Inc(N);
  End;
  If N = 0 Then AddL('  Aucune carte r'#130'seau, aucun contr'#147'leur sans fil ni USB.');
  AddT('Cl'#130's USB');
  If Not UsbScanned Then
  Begin
    AddL('  Pas encore cherch'#130'es : Options -> Chercher les cl'#130's USB WiFi.');
    AddL('  La pile USB (GAMEPAD.DLL) prend alors les contr'#147'leurs USB au BIOS : un');
    AddL('  clavier ou une souris USB '#130'mul'#130's par le BIOS peuvent cesser de r'#130'pondre');
    AddL('  jusqu''au red'#130'marrage. Les contr'#147'leurs USB du bus PCI (lus sans les');
    AddL('  toucher) sont list'#130's plus haut.');
  End
  Else If DllState <> 2 Then
  Begin
    If DllState = 0 Then AddL('  GAMEPAD.DLL (pile USB) est absente : recherche impossible.')
    Else AddL('  GAMEPAD.DLL est incompl'#138'te (' + DllMissing + ' manque).');
  End
  Else
  Begin
    AddKV('Contr'#147'leurs USB', IStr(NHost));
    For K := 0 To NHost - 1 Do
    Begin
      S := HostTypeName(HostTyp[K]) + ' ' + IdKey(HostVen[K], HostDev[K]);
      If HostState[K] = 2 Then S := S + ' (laiss'#130' au BIOS)'
      Else If HostState[K] <> 0 Then S := S + ' (erreur)';
      AddL('    ' + S);
    End;
    AddKV('P'#130'riph'#130'riques USB', IStr(NUsb) + ' (ports racine seulement)');
    For K := 0 To NUsb - 1 Do
    Begin
      S := IdKey(UVid[K], UPid[K]) + ' ';
      If FindUsbTab(UVid[K], UPid[K]) >= 0 Then S := S + Field(UsbTab[FindUsbTab(UVid[K], UPid[K])], 2)
      Else If UProd[K] <> '' Then S := S + UProd[K]
      Else S := S + 'classe ' + Hex2(UICls[K]) + 'h/' + Hex2(UISub[K]) + 'h/' + Hex2(UIProto[K]) + 'h';
      AddL('    ' + Cut(S, 50) + ', ' + SpeedName(USpeed[K]));
    End;
  End;
End;

Procedure BuildLines;
Begin
  NLines := 0;
  If View = 3 Then
  Begin
    If (Sel >= 0) And (Sel < NNet) Then AddDetails(Sel)
    Else
    Begin
      AddT('Aucun r'#130'seau choisi');
      If DemoOn Then
      Begin
        AddL('  Choisissez un r'#130'seau dans la liste de l''onglet R'#130'seaux (clic, ou');
        AddL('  fl'#138'ches haut et bas).');
      End
      Else
      Begin
        AddL('  OS2-Zero n''a pas encore de pilote WiFi : aucun r'#130'seau sans fil ne peut');
        AddL('  '#136'tre vu. R'#130'seaux -> Mode d'#130'monstration (F9) montre des r'#130'seaux simul'#130's.');
      End;
    End;
  End
  Else If View = 4 Then AddConnInfo
  Else AddAdapterInfo;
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

Function TabW(K : LongInt) : LongInt;
Begin
  TabW := Length(ViewName[K]) * 8 + 16;
End;

Procedure RenderAll;
Var K, X, W, N : LongInt; S : String;
Begin
  SortList;
  Box(0, 0, BW - 1, BH - 1, cGray);
  { onglets du carnet }
  X := 4;
  For K := 0 To NViews - 1 Do
  Begin
    W := TabW(K);
    If K = View Then
    Begin
      Box(X, 2, X + W, TopH, cGray);
      HLine(X, X + W, 2, cWhite);
      VLine(X, 2, TopH, cWhite);
      VLine(X + W, 2, TopH, cBlack);
      VLine(X + W - 1, 3, TopH, cDGray);
      Txt(X + 8, 6, ViewName[K], cBlack);
    End
    Else
    Begin
      Box(X, 5, X + W, TopH - 1, cGray);
      HLine(X, X + W, 5, cWhite);
      VLine(X, 5, TopH - 1, cWhite);
      VLine(X + W, 5, TopH - 1, cDGray);
      Txt(X + 8, 8, ViewName[K], cDGray);
    End;
    X := X + W + 2;
  End;
  Button(486, 2, 584, 23, 'Actualiser', ScanAnimT > 0, False);
  { symbole WiFi : anime pendant une actualisation de demonstration }
  If ScanAnimT > 0 Then N := (AnimT Mod 4)
  Else If DemoOn Then N := 3
  Else N := 0;
  If DemoOn Then WifiLogo(600, 2, N, cDBlue, cWhite)
  Else WifiLogo(600, 2, 0, cDBlue, cDGray);
  HLine(0, BW - 1, TopH, cWhite);
  Case View Of
    0 :
      Begin
        DrawList;
        DrawConnBox;
      End;
    1 : DrawSignal;
    2 : DrawChannels;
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
    S := IStr(NOrd) + ' r'#130'seau(x)';
    If ConnState = 4 Then S := S + ', connect'#130' (simul'#130')';
    If View >= 3 Then S := Cut(S, 24);
    Txt(300, StatY + 2, Cut(S, 40), cBlack);
  End
  Else
  Begin
    If NWifiAd = 0 Then S := 'Aucun pilote WiFi ; aucun adaptateur vu'
    Else S := 'Aucun pilote WiFi ; ' + IStr(NWifiAd) + ' adaptateur(s) reconnu(s)';
    Txt(8, StatY + 2, Cut(S, 46), cBlack);
    If (WkGen > 0) And (WInfo[0] = 2) And (View < 3) Then Txt(388, StatY + 2, 'Filaire : ' + IpStr(WInfo[1]), cDBlue);
  End;
  If View >= 3 Then
  Begin
    If NLines > 0 Then S := 'Ligne ' + IStr(TopLine + 1) + '/' + IStr(NLines) Else S := '';
    Box(BW - 10 - 8 * 15, StatY + 1, BW - 4, BH - 3, cGray);
    Txt(BW - 8 - 8 * 15, StatY + 2, S, cBlack);
  End;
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
  For K := 0 To NViews - 1 Do MenuCheck(cmView0 + K, K = View);
  For K := 0 To 5 Do MenuCheck(cmSort0 + K, K = SortCol);
  MenuCheck(cmSortRev, SortDesc);
  MenuCheck(cmSpan60, Span = 60);
  MenuCheck(cmSpan300, Span = 300);
  MenuCheck(cmDemo, DemoOn);
  MenuCheck(cmShow24, Show24);
  MenuCheck(cmShow5, Show5);
  MenuCheck(cmShowHidden, ShowHidden);
  MenuCheck(cmAskDemo, AskDemo);
  MenuCheck(cmUsb, UsbScanned);
End;

Procedure SetTitle;
Begin
  If MainFr = 0 Then Exit;
  If DemoOn Then Dummy := WinSetWindowText(MainFr, Z('WiFi - D'#130'monstration (donn'#130'es simul'#130'es)'))
  Else Dummy := WinSetWindowText(MainFr, Z('WiFi'));
End;

Procedure StartTimers;
Begin
  If (InDlg = 0) And Not TimersOn And (MainCl <> 0) Then
  Begin
    Dummy := WinStartTimer(Hab, MainCl, TM_TICK, 250);
    TimersOn := True;
  End;
End;

Procedure StopTimers;
Begin
  If TimersOn Then
  Begin
    Dummy := WinStopTimer(Hab, MainCl, TM_TICK);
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
  Dummy := Box2('WiFi', MB_OK Or Ico);
End;

Procedure SetDemo(On : Boolean);
Begin
  If On = DemoOn Then Exit;
  DemoOn := On;
  ConnState := 0; ConnNet := -1; CLogN := 0;
  If On Then
  Begin
    DemoInit;
    DemoTick;
    Sample;
    Sel := -1;
  End
  Else ClearNets;
  SetTitle;
  SyncMenu;
End;

Procedure NoDriverMsg;
Var K, N : LongInt;
Begin
  BigLen := 0;
  BigAdd('OS2-Zero n''a pas encore de pilote WiFi (802.11) :'#10);
  BigAdd('la recherche des r'#130'seaux sans fil est impossible.'#10#10);
  If NWifiAd = 0 Then BigAdd('Aucun adaptateur WiFi vu sur le bus PCI.'#10)
  Else
  Begin
    BigAdd('Adaptateur(s) reconnu(s) :'#10);
    N := 0;
    For K := 0 To NAd - 1 Do
      If ((AdKind[K] = 'W') Or (AdKind[K] = '?')) And (N < 4) Then
      Begin
        BigAdd('  ' + Cut(AdName(K), 40) + #10);
        Inc(N);
      End;
  End;
  If Not UsbScanned Then BigAdd('Cl'#130's USB : pas encore cherch'#130'es (menu Options).'#10)
  Else BigAdd('Cl'#130's USB vues : ' + IStr(NUsb) + ' p'#130'riph'#130'rique(s).'#10);
  BigAdd(#10'Le r'#130'seau passe par la carte filaire :'#10'  ' + Cut(WiredLine, 44) + #10#10);
  BigAdd('Voulez-vous essayer le mode d'#130'monstration ?'#10);
  BigAdd('(r'#130'seaux SIMUL'#144'S, nomm'#130's comme tels)');
  If Box2('WiFi', MB_YESNO Or MB_QUERY) = MBID_YES Then
  Begin
    SetDemo(True);
    ScanAnimT := 8;
  End;
End;

Procedure DoRefresh;
Begin
  ScanPci;
  If UsbScanned And UsbOpened And (DllState = 2) And (OpenRc >= 0) Then
  Begin
    If FnPoll <> 0 Then Dummy := DCall(FnPoll, 0, 0, 0, 0, 0, 0, 0);
    ReadUsb;
  End;
  BuildAdapters;
  WkNow := True;
  If DemoOn Then ScanAnimT := 8
  Else If View = 0 Then
  Begin
    Update;
    NoDriverMsg;
  End;
  Update;
End;

Procedure DoUsb;
Begin
  If Not UsbScanned Then
  Begin
    BigLen := 0;
    BigAdd('Chercher les cl'#130's USB WiFi ?'#10#10);
    BigAdd('La pile USB d''OS2-Zero (GAMEPAD.DLL) va prendre les'#10);
    BigAdd('contr'#147'leurs USB au BIOS. Un clavier ou une souris USB'#10);
    BigAdd('que le BIOS '#130'mulait peuvent alors cesser de r'#130'pondre'#10);
    BigAdd('jusqu''au red'#130'marrage (claviers et souris PS/2 : aucun effet).'#10#10);
    BigAdd('Les contr'#147'leurs USB vus sur le bus PCI sont d'#130'j'#133' list'#130's'#10);
    BigAdd('dans l''onglet Adaptateurs, sans les toucher.');
    If Box2('Cl'#130's USB WiFi', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  End;
  ScanUsb;
  BuildAdapters;
  SyncMenu;
  View := 5; TopLine := 0;
  SyncMenu;
  Update;
End;

Procedure SetView(V : LongInt);
Begin
  If (V < 0) Or (V >= NViews) Then Exit;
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
  If View < 3 Then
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

Procedure SortBy(C : LongInt);
Begin
  If C = SortCol Then SortDesc := Not SortDesc
  Else
  Begin
    SortCol := C;
    SortDesc := False;
  End;
  SyncMenu;
  Update;
End;

{ --- boite Se connecter --- }

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
  DCtl := R;
End;

Procedure DLabel(S : String; X, Y, W : LongInt);
Begin
  Dummy := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER Or $2000, X, Y, W, 20, 0);
End;

{ efface le champ et le tampon du mot de passe }
Procedure WipePw;
Begin
  FillChar(PwBuf, SizeOf(PwBuf), 0);
  If PassH <> 0 Then
  Begin
    Dummy := WinSetWindowText(PassH, Z(''));
    FillChar(PwBuf, SizeOf(PwBuf), 0);
  End;
End;

Function IsHexBuf(N : LongInt) : Boolean;
Var K : LongInt; C : Char;
Begin
  IsHexBuf := False;
  For K := 0 To N - 1 Do
  Begin
    C := UpCase(Chr(PwBuf[K]));
    If Not (((C >= '0') And (C <= '9')) Or ((C >= 'A') And (C <= 'F'))) Then Exit;
  End;
  IsHexBuf := True;
End;

Procedure DlgMsg(S : String; Ico : LongInt);
Begin
  BigLen := 0;
  BigAdd(S);
  Dummy := WinMessageBox(HWND_DESKTOP, DlgFr, LongInt(@BigBuf), Z('Se connecter'), 0, MB_OK Or Ico Or MB_MOVEABLE);
End;

Procedure DlgCmd(Id : LongInt);
Var N : LongInt; Ok : Boolean;
Begin
  Case Id Of
    ID_OK :
      Begin
        N := 0;
        If PassH <> 0 Then
        Begin
          FillChar(PwBuf, SizeOf(PwBuf), 0);
          Dummy := WinQueryWindowText(PassH, 100, LongInt(@PwBuf));
          While (N < 100) And (PwBuf[N] <> 0) Do Inc(N);
          Ok := True;
          If Nets[DlgNet].Sec = 1 Then
            Ok := (N = 5) Or (N = 13) Or (((N = 10) Or (N = 26)) And IsHexBuf(N))
          Else If (N < 8) Or (N > 63) Then Ok := (N = 64) And IsHexBuf(N);
          FillChar(PwBuf, SizeOf(PwBuf), 0);
          If Not Ok Then
          Begin
            If Nets[DlgNet].Sec = 1 Then
              DlgMsg('Cl'#130' WEP non valide : 5 ou 13 caract'#138'res,'#10'ou 10 ou 26 chiffres hexad'#130'cimaux.',
                     MB_ICONEXCLAMATION)
            Else DlgMsg('Cl'#130' de s'#130'curit'#130' non valide :'#10'8 '#133' 63 caract'#138'res (ou 64 chiffres '+
                        'hexad'#130'cimaux).', MB_ICONEXCLAMATION);
            Dummy := WinSetFocus(HWND_DESKTOP, PassH);
            Exit;
          End;
        End;
        ConnPwLen := N;
        ConnSave := WinSendMsg(SaveH, BM_QUERYCHECK, 0, 0) <> 0;
        DlgEnd := ID_OK;
      End;
    ID_CANCEL : DlgEnd := ID_CANCEL;
    ID_HELP :
      DlgMsg('Tapez la cl'#130' de s'#130'curit'#130' du r'#130'seau (elle s''affiche en'#10'ast'#130'risques), puis '+
             'Se connecter.'#10#10'La cl'#130' n''est jamais enregistr'#130'e : le profil garde'#10'seulement le nom du '+
             'r'#130'seau et sa s'#130'curit'#130'.'#10#10'D'#130'monstration : la connexion est simul'#130'e.', MB_ICONINFO);
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : If H = DlgCl Then DlgCmd(Mp1 And $FFFF);
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgCmd(ID_OK)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgCmd(ID_CANCEL)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1) Then DlgCmd(ID_HELP)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgCmd(ID_CANCEL);
    WM_USER + 77 : Dummy := WinSetFocus(HWND_DESKTOP, Mp1);
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Se connecter ; rend True si la connexion est lancee }
Function ConnectDlg(N : LongInt) : Boolean;
Var Fl, X, Y, W, H, P, Foc : LongInt; Rc : Array[0..3] Of LongInt; Qm : Array[0..7] Of LongInt; S : String;
Begin
  ConnectDlg := False;
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('WifiDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgNet := N; DlgEnd := 0; PassH := 0; SaveH := 0; DlgCl := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WifiDlg'), Z2('Se connecter '#133' un r'#130'seau'),
                              0, 0, 0, LongInt(@DlgCl));
  If DlgFr = 0 Then Exit;
  Inc(InDlg);
  StopTimers;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := DlgW; Rc[3] := DlgH;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2;
  Y := (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  DLabel('R'#130'seau :', 12, 10, 96);
  DLabel(Cut(SsidOf(N), 38), 112, 10, 324);
  DLabel('S'#130'curit'#130' :', 12, 32, 96);
  DLabel(Cut(SecLong[Nets[N].Sec], 40), 112, 32, 328);
  DLabel('Signal :', 12, 54, 96);
  DLabel(IStr(Nets[N].Rssi) + ' dBm (' + Quality(Nets[N].Rssi) + '), canal ' + IStr(Nets[N].Chan) + ', ' + BandStr(N), 112, 54, 328);
  Y := 82;
  If Nets[N].Sec <> 0 Then
  Begin
    DLabel('Cl'#130' de s'#130'curit'#130' (mot de passe) :', 12, Y, 300);
    PassH := DCtl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN Or ES_UNREADABLE, 12, Y + 22, 424, 22,
                  ID_PASS);
    Dummy := WinSendMsg(PassH, EM_SETTEXTLIMIT, 64, 0);
    Y := Y + 52;
  End
  Else
  Begin
    DLabel('R'#130'seau ouvert : aucune cl'#130', trafic NON chiffr'#130'.', 12, Y, 424);
    Y := Y + 30;
  End;
  SaveH := DCtl(WC_BUTTON, Z('M'#130'moriser ce r'#130'seau (profil sans mot de passe)'), WS_TABSTOP Or BS_AUTOCHECKBOX, 12, Y,
                424, 20, ID_SAVE);
  Dummy := WinSendMsg(SaveH, BM_SETCHECK, 1, 0);
  P := ProfOf(Nets[N].Ssid);
  If P >= 0 Then S := 'Profil enregistr'#130' : la cl'#130' est redemand'#130'e.' Else S := 'D'#130'monstration : connexion simul'#130'e.';
  DLabel(S, 12, Y + 24, 424);
  Dummy := DCtl(WC_BUTTON, Z('Se connecter'), WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON Or BS_DEFAULT, 12, DlgH - 36, 120, 26,
                ID_OK);
  Dummy := DCtl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, 140, DlgH - 36, 96, 26, ID_CANCEL);
  Dummy := DCtl(WC_BUTTON, Z('Aide'), WS_TABSTOP Or BS_PUSHBUTTON, 244, DlgH - 36, 80, 26, ID_HELP);
  { boite modale : la fenetre principale est desactivee }
  Dummy := WinEnableWindow(MainFr, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If PassH <> 0 Then Foc := PassH Else Foc := DlgCl;
  Dummy := WinSetFocus(HWND_DESKTOP, Foc);
  Dummy := WinPostMsg(DlgCl, WM_USER + 77, Foc, 0);
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  WipePw;
  Dummy := WinEnableWindow(MainFr, 1);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; PassH := 0; SaveH := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MainFr);
  Dummy := WinSetFocus(HWND_DESKTOP, MainCl);
  Dec(InDlg);
  StartTimers;
  ConnectDlg := DlgEnd = ID_OK;
End;

Procedure DoConnect;
Begin
  If Not DemoOn Then
  Begin
    NoDriverMsg;
    Update;
    Exit;
  End;
  If (Sel < 0) Or (Sel >= NNet) Or Not Nets[Sel].Present Then
  Begin
    MsgBox('Choisissez d''abord un r'#130'seau dans la liste.', '', '', MB_ICONINFO);
    Exit;
  End;
  If Nets[Sel].Hidden Then
  Begin
    MsgBox('Ce r'#130'seau ne diffuse pas son nom (SSID) :'#10, 'il faut le conna'#140'tre pour s''y connecter.'#10#10,
           'La d'#130'monstration ne simule pas ce cas.', MB_ICONINFO);
    Exit;
  End;
  If Nets[Sel].Sec = 5 Then
  Begin
    MsgBox('WPA2-Entreprise (802.1X) demande un nom'#10, 'd''utilisateur, un mot de passe et le certificat'#10 +
           'du serveur RADIUS.'#10#10, 'La d'#130'monstration ne simule pas ce cas.', MB_ICONINFO);
    Exit;
  End;
  If (Sel = ConnNet) And (ConnState > 0) Then
  Begin
    MsgBox('D'#130'j'#133' connect'#130' (simul'#130') '#133' ' + SsidOf(Sel) + '.', '', '', MB_ICONINFO);
    Exit;
  End;
  If Nets[Sel].Sec = 1 Then
  Begin
    BigLen := 0;
    BigAdd('Ce r'#130'seau utilise WEP, un chiffrement d'#130'pass'#130#10);
    BigAdd('qui se casse en quelques minutes.'#10#10'Continuer quand m'#136'me ?');
    If Box2('S'#130'curit'#130' WEP', MB_OKCANCEL Or MB_ICONEXCLAMATION) <> MBID_OK Then Exit;
  End;
  If ConnectDlg(Sel) Then
  Begin
    If ConnState > 0 Then SimDisconnect('D'#130'connect'#130);
    SimStart(Sel, ConnPwLen, ConnSave);
  End;
  Update;
End;

Procedure DoDisconnect;
Begin
  If ConnState = 0 Then
  Begin
    MsgBox('Aucune connexion WiFi.', '', '', MB_ICONINFO);
    Exit;
  End;
  SimDisconnect('D'#130'connect'#130);
  Update;
End;

Procedure ShowProfiles;
Var K : LongInt; S : String;
Begin
  BigLen := 0;
  BigAdd('Profils de ' + IniName + ' : ' + IStr(NProf) + #10#10);
  For K := 0 To NProf - 1 Do
    If K < 12 Then
    Begin
      S := '  ' + Cut(PrSsid[K], 22) + ' - ' + SecShort[PrSec[K] Mod 6];
      If PrBand[K] <> 0 Then S := S + ', 5 GHz' Else S := S + ', 2,4 GHz';
      If PrDemo[K] Then S := S + ' (d'#130'mo)';
      BigAdd(S + #10);
    End;
  If NProf = 0 Then BigAdd('  (aucun profil)'#10);
  BigAdd(#10'Aucun mot de passe n''est enregistr'#130' : il est'#10'redemand'#130' '#133' chaque connexion.'#10);
  BigAdd('R'#130'seaux -> Oublier ce r'#130'seau retire le profil'#10'du r'#130'seau choisi.');
  Dummy := Box2('Profils WiFi', MB_OK Or MB_ICONINFO);
End;

Procedure DoForget;
Var P : LongInt;
Begin
  If (Sel < 0) Or (Sel >= NNet) Then
  Begin
    ShowProfiles;
    Exit;
  End;
  P := ProfOf(Nets[Sel].Ssid);
  If P < 0 Then
  Begin
    MsgBox('Aucun profil pour ' + SsidOf(Sel) + '.', '', '', MB_ICONINFO);
    Exit;
  End;
  BigLen := 0;
  BigAdd('Oublier le r'#130'seau ' + SsidOf(Sel) + ' ?'#10#10'Son profil est retir'#130' de ' + IniName + '.');
  If Box2('Oublier ce r'#130'seau', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  DelProfile(P);
  WriteIni(IniName);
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
  WriteLn(F, 'WiFi - r'#130'seaux et adaptateurs - OS2-Zero (' + NowStr + ')');
  WriteLn(F, '================================================');
  If DemoOn Then WriteLn(F, 'MODE DEMONSTRATION : r'#130'seaux SIMUL'#144'S, aucun n''a '#130't'#130' capt'#130'.')
  Else WriteLn(F, 'Aucun pilote WiFi dans OS2-Zero : aucun r'#130'seau sans fil ne peut '#136'tre vu.');
  WriteLn(F);
  SortList;
  If NOrd > 0 Then
  Begin
    WriteLn(F, RPad('SSID', 24) + RPad('BSSID', 19) + RPad('Canal', 6) + RPad('Bande', 9) + RPad('S'#130'curit'#130, 11) +
               'Signal');
    For K := 0 To NOrd - 1 Do
    Begin
      D := Order[K];
      WriteLn(F, RPad(Copy(SsidOf(D), 1, 23), 24) + RPad(MacStr(@Nets[D].Bssid), 19) + RPad(IStr(Nets[D].Chan), 6) +
                 RPad(BandStr(D), 9) + RPad(SecShort[Nets[D].Sec], 11) + IStr(Nets[D].Rssi) + ' dBm');
    End;
    WriteLn(F);
    WriteLn(F, 'Canal conseill'#130' : ' + IStr(Best24) + ' (2,4 GHz), ' + IStr(Best5) + ' (5 GHz)');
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
  AddConnInfo;
  AddAdapterInfo;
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
  BigAdd('Enregistrer la liste dans C:\WIFI.TXT ?'#10#10);
  BigAdd('Elle contient les r'#130'seaux, leurs d'#130'tails, la connexion'#10);
  BigAdd('et les adaptateurs (aucun mot de passe).');
  If Box2('Enregistrer la liste', MB_OKCANCEL Or MB_QUERY) <> MBID_OK Then Exit;
  E := SaveList('C:\WIFI.TXT');
  If E = 0 Then MsgBox('Liste enregistr'#130'e dans C:\WIFI.TXT.', '', '', MB_ICONINFO)
  Else MsgBox('SYS' + IStr(E) + ': Impossible d'''#130'crire C:\WIFI.TXT.', '', '', MB_ICONEXCLAMATION);
  Update;
End;

Procedure ShowHelp;
Begin
  BigLen := 0;
  BigAdd('WiFi montre les adaptateurs sans fil et la connexion.'#10#10);
  BigAdd('Onglets (Tab) : R'#130'seaux, Signal, Canaux, D'#130'tails,'#10);
  BigAdd('Connexion (filaire r'#130'elle, TCPIP32), Adaptateurs.'#10);
  BigAdd('Actualiser (F5) relit le bus PCI et l'''#130'tat du r'#130'seau.'#10);
  BigAdd('Un clic sur un titre de colonne trie la liste ;'#10);
  BigAdd('un second clic inverse l''ordre.'#10#10);
  BigAdd('OS2-Zero n''a pas encore de pilote WiFi : les'#10);
  BigAdd('adaptateurs sont reconnus (puce, micrologiciel), mais'#10);
  BigAdd('aucun r'#130'seau sans fil ne peut '#136'tre vu.'#10#10);
  BigAdd('Mode d'#130'monstration (F9) : r'#130'seaux SIMUL'#144'S ; Entr'#130'e ou'#10);
  BigAdd('Se connecter ouvre la boite de connexion (simul'#130'e).'#10);
  BigAdd('Les profils (C:\WIFI.INI) ne gardent aucun mot de passe.');
  Dummy := Box2('Index de l''aide', MB_OK Or MB_ICONINFO);
End;

Procedure ShowSecHelp;
Begin
  BigLen := 0;
  BigAdd('S'#130'curit'#130' des r'#130'seaux WiFi :'#10#10);
  BigAdd('Ouvert : aucun chiffrement ; tout le monde lit le trafic.'#10);
  BigAdd('WEP : RC4, cass'#130' en quelques minutes : '#133' '#130'viter.'#10);
  BigAdd('WPA2-Personnel : cl'#130' partag'#130'e (8 '#133' 63 caract'#138'res),'#10);
  BigAdd('  AES-CCMP, '#130'change en 4 temps.'#10);
  BigAdd('WPA3-Personnel : SAE, r'#130'siste aux attaques par'#10);
  BigAdd('  dictionnaire hors ligne.'#10);
  BigAdd('WPA2/WPA3 : mode de transition (les deux accept'#130's).'#10);
  BigAdd('WPA2-Entreprise : 802.1X, un compte par personne.');
  Dummy := Box2('S'#130'curit'#130' WiFi', MB_OK Or MB_ICONINFO);
End;

Procedure ShowChanHelp;
Begin
  BigLen := 0;
  BigAdd('Canaux WiFi :'#10#10);
  BigAdd('2,4 GHz : canaux 1 '#133' 13 (14 au Japon) espac'#130's de 5 MHz,'#10);
  BigAdd('larges de 20 MHz : seuls 1, 6 et 11 ne se chevauchent pas.'#10#10);
  BigAdd('5 GHz : canaux 36 '#133' 165 de 20 MHz, group'#130's en blocs de'#10);
  BigAdd('40, 80 ou 160 MHz. Les canaux 52 '#133' 144 (DFS) doivent'#10);
  BigAdd('laisser la place aux radars.'#10#10);
  BigAdd('L''onglet Canaux conseille le canal le moins encombr'#130#10);
  BigAdd('(somme des signaux des r'#130'seaux qui le chevauchent).');
  Dummy := Box2('Canaux WiFi', MB_OK Or MB_ICONINFO);
End;

Procedure About;
Begin
  MsgBox('WiFi - OS2-Zero'#10#10'Adaptateurs sans fil (PCI et USB), micrologiciel'#10,
         'exig'#130', connexion filaire actuelle (TCPIP32.DLL) et mode'#10'd'#130'monstration (r'#130'seaux simul'#130's).'#10#10,
         'Sylvain Maltais - www.gladir.com/os2-0', MB_ICONINFO);
End;

Procedure Quit;
Begin
  Dummy := WinPostMsg(MainFr, WM_QUIT, 0, 0);
End;

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var K, XX, W, R : LongInt;
Begin
  If Y < TopH Then
  Begin
    XX := 4;
    For K := 0 To NViews - 1 Do
    Begin
      W := TabW(K);
      If (X >= XX) And (X <= XX + W) Then SetView(K);
      XX := XX + W + 2;
    End;
    If (X >= 486) And (X <= 584) Then DoRefresh;
    Exit;
  End;
  If View = 0 Then
  Begin
    { titres des colonnes : tri }
    If (Y >= LHdr) And (Y <= 61) Then
    Begin
      For K := 0 To 5 Do
        If (X >= ColX[K] - 4) And (X <= ColEnd[K]) Then SortBy(K);
      Exit;
    End;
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
        Update;
        If Dbl Then DoConnect;
      End;
      Exit;
    End;
    If (X >= BtnX1) And (X <= BtnX2) Then
    Begin
      If (Y >= BtnY[0]) And (Y <= BtnY[0] + 23) Then DoConnect
      Else If (Y >= BtnY[1]) And (Y <= BtnY[1] + 23) Then DoDisconnect
      Else If (Y >= BtnY[2]) And (Y <= BtnY[2] + 23) Then ShowProfiles;
    End;
  End
  Else If (View = 1) And (X >= PX2 + 8) And (Y >= PY1 + 16) Then
  Begin
    R := (Y - PY1 - 16) Div 16;
    If (R >= 0) And (R < NOrd) And (R < 18) Then
    Begin
      Sel := Order[R];
      Update;
    End;
  End
  Else If (View >= 3) And (X >= 611) And (X <= 627) Then
  Begin
    If Y <= 45 Then Scroll(-1)
    Else If Y >= 381 Then Scroll(1)
    Else If Y < 212 Then Scroll(-(TxtRows - 1))
    Else Scroll(TxtRows - 1);
  End;
End;

Procedure Tick;
Var T : LongInt;
Begin
  Inc(TickN);
  Inc(AnimT);
  If AskPending And ((WkGen > 0) Or (MsNow - AskT0 > 4000)) Then
  Begin
    AskPending := False;
    If Not DemoOn Then
    Begin
      Update;
      NoDriverMsg;
      Update;
      Exit;
    End;
  End;
  If ScanAnimT > 0 Then
  Begin
    Dec(ScanAnimT);
    Dirty := True;
  End;
  If DemoOn Then SimStep;
  If (TickN Mod 4) = 0 Then
  Begin
    If DemoOn Then DemoTick;
    Sample;
    If (View <> 5) Or (WkGen <> WkSeen) Then Dirty := True;
  End;
  If WkGen <> WkSeen Then
  Begin
    WkSeen := WkGen;
    If (View = 0) Or (View = 4) Then Dirty := True;
    If Not DemoOn And (View = 0) Then Dirty := True;
  End;
  T := MsNow;
  If Dirty And (T - LastDraw >= 200) Then Update;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Id, Fl, Vk : LongInt;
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
          If WantUsb Then
          Begin
            ScanUsb;
            BuildAdapters;
            SyncMenu;
          End;
          Update;
          { la proposition attend l'etat de TCPIP32 (4 s au plus) }
          If Not DemoOn And AskDemo Then
          Begin
            AskPending := True;
            AskT0 := MsNow;
          End;
        End
        Else If (InDlg = 0) And (Id = TM_TICK) Then Tick;
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        If InDlg = 0 Then Click(Mp1 And $FFFF, CH - 1 - ((Mp1 Shr 16) And $FFFF), Msg = WM_BUTTON1DBLCLK);
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        Case Id Of
          cmSave : DoSave;
          cmQuit : Quit;
          cmRefresh : DoRefresh;
          cmConnect : DoConnect;
          cmDisconnect : DoDisconnect;
          cmForget : DoForget;
          cmProfiles : ShowProfiles;
          cmDemo : Begin SetDemo(Not DemoOn); If DemoOn Then ScanAnimT := 8; Update; End;
          cmView0..cmView0 + NViews - 1 : SetView(Id - cmView0);
          cmSort0..cmSort0 + 5 : Begin SortCol := Id - cmSort0; SyncMenu; Update; End;
          cmSortRev : Begin SortDesc := Not SortDesc; SyncMenu; Update; End;
          cmSpan60 : Begin Span := 60; SyncMenu; Update; End;
          cmSpan300 : Begin Span := 300; SyncMenu; Update; End;
          cmUsb : DoUsb;
          cmRePci : Begin ScanPci; BuildAdapters; Update; End;
          cmShow24 : Begin Show24 := Not Show24; If Not Show24 And Not Show5 Then Show5 := True; SyncMenu; Update; End;
          cmShow5 : Begin Show5 := Not Show5; If Not Show24 And Not Show5 Then Show24 := True; SyncMenu; Update; End;
          cmShowHidden : Begin ShowHidden := Not ShowHidden; SyncMenu; Update; End;
          cmAskDemo : Begin AskDemo := Not AskDemo; SyncMenu; WriteIni(IniName); End;
          cmHelp : ShowHelp;
          cmSecHelp : ShowSecHelp;
          cmChanHelp : ShowChanHelp;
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
            VK_F5 : DoRefresh;
            VK_F9 : Begin SetDemo(Not DemoOn); If DemoOn Then ScanAnimT := 8; Update; End;
            VK_TAB : SetView((View + 1) Mod NViews);
            VK_BACKTAB : SetView((View + NViews - 1) Mod NViews);
            VK_UP : Scroll(-1);
            VK_DOWN : Scroll(1);
            VK_PAGEUP : Scroll(-(TxtRows - 1));
            VK_PAGEDOWN : Scroll(TxtRows - 1);
            VK_HOME : Scroll(-MaxLines);
            VK_END : Scroll(MaxLines);
            VK_ENTER, VK_NEWLINE : If View = 0 Then DoConnect;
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
  MSubBegin(301, '~R'#130'seaux');
  MAdd(cmRefresh, '~Actualiser'#9'F5');
  MAdd(0, '');
  MAdd(cmConnect, '~Se connecter...'#9'Entr'#130'e');
  MAdd(cmDisconnect, '~D'#130'connecter');
  MAdd(cmForget, '~Oublier ce r'#130'seau...');
  MAdd(cmProfiles, '~Profils enregistr'#130's...');
  MAdd(0, '');
  MAdd(cmDemo, '~Mode d'#130'monstration'#9'F9');
  MSubEnd;
  MSubBegin(302, '~Affichage');
  MAdd(cmView0, '~R'#130'seaux');
  MAdd(cmView0 + 1, 'Force du ~signal');
  MAdd(cmView0 + 2, 'Occupation des ~canaux');
  MAdd(cmView0 + 3, '~D'#130'tails du r'#130'seau');
  MAdd(cmView0 + 4, 'C~onnexion actuelle');
  MAdd(cmView0 + 5, '~Adaptateurs');
  MAdd(0, '');
  MAdd(cmSort0, 'Tri~er par SSID');
  MAdd(cmSort0 + 1, 'Trier par ~BSSID');
  MAdd(cmSort0 + 2, 'Trier par ca~nal');
  MAdd(cmSort0 + 3, '~Trier par bande');
  MAdd(cmSort0 + 4, 'Trier par s'#130'c~urit'#130);
  MAdd(cmSort0 + 5, 'Trier par si~gnal');
  MAdd(cmSortRev, 'Ordre ~inverse');
  MAdd(0, '');
  MAdd(cmSpan60, 'Graphique sur ~60 secondes');
  MAdd(cmSpan300, 'Graphique sur ~5 minutes');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmUsb, 'Chercher les cl'#130's ~USB WiFi...');
  MAdd(cmRePci, 'Relire le bus ~PCI');
  MAdd(0, '');
  MAdd(cmShow24, 'Bande ~2,4 GHz');
  MAdd(cmShow5, 'Bande ~5 GHz');
  MAdd(cmShowHidden, 'R'#130'seaux ~masqu'#130's');
  MAdd(0, '');
  MAdd(cmAskDemo, 'Proposer la ~d'#130'monstration au d'#130'marrage');
  MSubEnd;
  MSubBegin(304, 'A~ide');
  MAdd(cmHelp, '~Index'#9'F1');
  MAdd(cmSecHelp, '~S'#130'curit'#130' WiFi');
  MAdd(cmChanHelp, '~Canaux WiFi');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de WiFi...');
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

{ verification de la table : identifiants bien formes et sans doublon,
  et quelques puces connues }
Procedure TestTables;
Var K, J, Bad, Dup : LongInt; S : String;
Begin
  Bad := 0; Dup := 0;
  For K := 0 To NPciTab - 1 Do
  Begin
    S := PciTab[K];
    If (Length(S) < 12) Or (S[5] <> ':') Or (S[10] <> '|') Or (Field(S, 5) = '') Then
    Begin
      Inc(Bad);
      Out('  table PCI mal formee : ' + S);
    End;
    For J := K + 1 To NPciTab - 1 Do
      If Copy(PciTab[J], 1, 9) = Copy(S, 1, 9) Then
      Begin
        Inc(Dup);
        Out('  doublon PCI : ' + Copy(S, 1, 9));
      End;
  End;
  For K := 0 To NUsbTab - 1 Do
  Begin
    S := UsbTab[K];
    If (Length(S) < 12) Or (S[5] <> ':') Or (S[10] <> '|') Or (Field(S, 5) = '') Then
    Begin
      Inc(Bad);
      Out('  table USB mal formee : ' + S);
    End;
    For J := K + 1 To NUsbTab - 1 Do
      If Copy(UsbTab[J], 1, 9) = Copy(S, 1, 9) Then
      Begin
        Inc(Dup);
        Out('  doublon USB : ' + Copy(S, 1, 9));
      End;
  End;
  Out('Tables : ' + IStr(NPciTab) + ' puces PCI, ' + IStr(NUsbTab) + ' modeles USB, ' + IStr(Bad) + ' mal formee(s), ' +
      IStr(Dup) + ' doublon(s)');
  Out('Identification (table seulement, pas du materiel) :');
  K := FindPci($8086, $2723); If K >= 0 Then Out('  PCI 8086:2723 -> ' + Field(PciTab[K], 2) + ', ' + Field(PciTab[K], 5));
  K := FindPci($168C, $003E); If K >= 0 Then Out('  PCI 168C:003E -> ' + Field(PciTab[K], 2) + ', ' + Field(PciTab[K], 5));
  K := FindPci($10EC, $C822); If K >= 0 Then Out('  PCI 10EC:C822 -> ' + Field(PciTab[K], 2) + ', ' + Field(PciTab[K], 5));
  K := FindPci($14C3, $7961); If K >= 0 Then Out('  PCI 14C3:7961 -> ' + Field(PciTab[K], 2) + ', ' + Field(PciTab[K], 5));
  K := FindPci($14E4, $43A0); If K >= 0 Then Out('  PCI 14E4:43A0 -> ' + Field(PciTab[K], 2) + ', ' + Field(PciTab[K], 5));
  K := FindUsbTab($0CF3, $9271); If K >= 0 Then Out('  USB 0CF3:9271 -> ' + Field(UsbTab[K], 2) + ', ' + Field(UsbTab[K], 5));
  K := FindUsbTab($0BDA, $8179); If K >= 0 Then Out('  USB 0BDA:8179 -> ' + Field(UsbTab[K], 2) + ', ' + Field(UsbTab[K], 5));
  K := FindUsbTab($148F, $7601); If K >= 0 Then Out('  USB 148F:7601 -> ' + Field(UsbTab[K], 2) + ', ' + Field(UsbTab[K], 5));
  K := FindUsbTab($0BDA, $1A2B); If K >= 0 Then Out('  USB 0BDA:1A2B -> ' + Field(UsbTab[K], 2) + ' [' + Field(UsbTab[K], 6) + ']');
  K := FindPci($8086, $100E); Out('  PCI 8086:100E (E1000 de QEMU) dans la table WiFi : ' + IStr(Ord(K >= 0)) + ' (attendu 0)');
End;

{ lit un fichier et dit s'il contient Pat }
Function FileHas(Name, Pat : String) : LongInt;
Var F : Text; S : String; R : LongInt;
Begin
  R := -1;
  Assign(F, Name);
  Reset(F);
  If IOResult = 0 Then
  Begin
    R := 0;
    While Not Eof(F) Do
    Begin
      ReadLn(F, S);
      If IOResult <> 0 Then Break;
      If Pos(UpStr(Pat), UpStr(S)) > 0 Then R := 1;
    End;
    Close(F);
  End;
  If IOResult <> 0 Then;
  FileHas := R;
End;

Procedure RunTest;
Var K, T0, D, N, E : LongInt; S : String;
Begin
  Out('WIFI /TEST');
  ScanPci;
  If WantUsb Then ScanUsb;
  BuildAdapters;
  Out('Bus PCI : ' + IStr(NPciAll) + ' fonctions, ' + IStr(NPd) + ' retenues (reseau, sans fil, USB) ; adaptateurs WiFi : ' +
      IStr(NWifiAd));
  TestTables;
  { TCPIP32 : appel direct (pas de fenetre en mode /TEST) }
  For K := 0 To 15 Do WInfo[K] := 0;
  WTxt[0] := 0;
  WInfo[10] := LongInt(@WTxt); WInfo[11] := 255;
  WkSt := TcpipInfo(LongInt(@WInfo));
  Dummy := TcpipStats(LongInt(@WStat));
  WkGen := 1;
  NLines := 0;
  AddAdapterInfo;
  AddConnInfo;
  OutLines;
  If TestDemo Then
  Begin
    Out('Mode demonstration : donnees SIMULEES');
    SetDemo(True);
    For K := 1 To 30 Do
    Begin
      DemoTick;
      Sample;
    End;
    SortCol := 5; SortDesc := False;
    SortList;
    Out('Reseaux simules : ' + IStr(NOrd));
    For K := 0 To NOrd - 1 Do
    Begin
      D := Order[K];
      Out('  ' + RPad(Copy(SsidOf(D), 1, 22), 23) + MacStr(@Nets[D].Bssid) + ' ' + LPad(IStr(Nets[D].Chan), 3) + ' ' +
          RPad(BandStr(D), 8) + RPad(SecShort[Nets[D].Sec], 10) + LPad(IStr(Nets[D].Rssi), 4) + ' dBm ' +
          IStr(Bars(Nets[D].Rssi)) + '/5');
    End;
    S := '';
    For K := 1 To 13 Do S := S + ' ' + IStr(K) + ':' + IStr(Load24(K));
    Out('Encombrement 2,4 GHz' + S);
    Out('Canal conseille : ' + IStr(Best24) + ' (2,4 GHz), ' + IStr(Best5) + ' (5 GHz)');
    SortCol := 0; SortList;
    S := '';
    For K := 0 To NOrd - 1 Do S := S + ' ' + Copy(SsidOf(Order[K]), 1, 6);
    Out('Tri par SSID :' + S);
    SortCol := 5;
    SortList;
    { connexion simulee a Maison-5G (WPA2), profil dans un fichier d'essai }
    IniName := 'C:\WIFITEST.INI';
    NProf := 0;
    N := 1;
    SimStart(N, Length('essai-secret-123'), True);
    T0 := MsNow;
    While (ConnState <> 4) And (ConnState <> 0) And (MsNow - T0 < 8000) Do
    Begin
      SimStep;
      Dummy := DosSleep(50);
    End;
    Out('Connexion simulee : ' + ConnStateStr + ', ' + IpStr(ConnIp));
    E := FileHas(IniName, 'essai-secret');
    K := FileHas(IniName, 'SSID=Maison-5G');
    Out('Profil ' + IniName + ' : SSID present ' + IStr(K) + ', mot de passe present ' + IStr(E) + ' (attendu 1 et 0)');
    NProf := 0;
    ReadIni(IniName);
    Out('Profil relu : ' + IStr(NProf) + ' profil(s), premier : ' + PrSsid[0] + ' ' + SecShort[PrSec[0]] +
        ' connexions=' + IStr(PrCount[0]));
    NLines := 0;
    Sel := N;
    AddDetails(N);
    OutLines;
    NLines := 0;
    AddConnInfo;
    OutLines;
  End;
  { duree du dessin d'une image complete, pour chaque onglet }
  LoadFont;
  InitBmi;
  For K := 0 To NViews - 1 Do
  Begin
    View := K;
    T0 := MsNow;
    For D := 1 To 5 Do RenderAll;
    Out('Onglet ' + ViewName[K] + ' : ' + IStr((MsNow - T0) Div 5) + ' ms par image');
  End;
  If UsbOpened And (DllState = 2) And (OpenRc >= 0) Then Dummy := DCall(FnClose, 0, 0, 0, 0, 0, 0, 0);
  Out('WIFI /TEST : fin');
End;

Var
  Fl, CX, CY, K, E : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

Begin
  TestMode := False; ToCon := False; DemoOn := False; WantUsb := False; TestDemo := False; AskPending := False;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S = '/?') Or (S = '-?') Then
    Begin
      WriteLn('WIFI : WiFi - adaptateurs sans fil, connexion actuelle, d'#130'monstration.');
      WriteLn;
      WriteLn('Syntaxe : WIFI [/DEMO] [/USB] [/TEST [/CON]]');
      WriteLn;
      WriteLn('  /DEMO  mode d'#130'monstration (r'#130'seaux simul'#130's)');
      WriteLn('  /USB   chercher aussi les cl'#130's USB (prend les contr'#147'leurs USB au BIOS)');
      WriteLn('  /TEST  '#130'crire les adaptateurs et l'''#130'tat du r'#130'seau sur COM1 (sans fen'#136'tre)');
      WriteLn('  /CON   avec /TEST : sur la sortie standard au lieu de COM1');
      Halt(0);
    End;
    If (S = '/TEST') Or (S = '-TEST') Then TestMode := True;
    If S = '/CON' Then ToCon := True;
    If S = '/DEMO' Then DemoOn := True;
    If S = '/USB' Then WantUsb := True;
  End;
  View := 0; TopLine := 0; NLines := 0; InDlg := 0; Sel := -1; ListTop := 0; TickN := 0;
  HPos := 0; NSamples := 0; Span := 60; SortCol := 5; SortDesc := False;
  Show24 := True; Show5 := True; ShowHidden := True; AskDemo := True;
  TimersOn := False; Dirty := True; PrevOk := False; DlgReg := False; DlgFr := 0; DlgCl := 0; PassH := 0; SaveH := 0;
  MainCl := 0; MainFr := 0; MenuH := 0; AnimT := 0; LastDraw := 0; ScanAnimT := 0;
  UsbOpened := False; UsbScanned := False; DllState := 0; NHost := 0; NUsb := 0; NPd := 0; NAd := 0; NWifiAd := 0;
  ConnNet := -1; ConnState := 0; ConnIp := 0; ConnPwLen := 0; ConnSave := False; CLogN := 0;
  WkGen := 0; WkSeen := 0; WkRun := True; WkNow := True; NProf := 0;
  FillChar(PwBuf, SizeOf(PwBuf), 0);
  Seed := MsNow Or 1;
  DemoT0 := MsNow;
  ClearNets;
  IniName := 'C:\WIFI.INI';
  ReadIni(IniName);
  If TestMode Then
  Begin
    { SetDemo(True) est appele par RunTest }
    TestDemo := DemoOn;
    DemoOn := False;
    RunTest;
    Halt(0);
  End;
  ScanPci;
  BuildAdapters;
  If DemoOn Then
  Begin
    DemoOn := False;
    SetDemo(True);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadFont;
  InitBmi;
  Dummy := DosCreateThread(LongInt(@WkTid), LongInt(@Worker), 0, 0, 65536);
  Dummy := WinRegisterClass(Hab, Z('WifiMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  If DemoOn Then S := 'WiFi - D'#130'monstration (donn'#130'es simul'#130'es)' Else S := 'WiFi';
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WifiMain'), Z2(S), 0, 0, 0, LongInt(@MainCl));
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
  { la proposition de demonstration (et la recherche USB demandee par
    /USB) viennent apres le premier dessin }
  Dummy := WinStartTimer(Hab, MainCl, TM_START, 300);
  StartTimers;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopTimers;
  WkRun := False;
  If UsbOpened And (DllState = 2) And (OpenRc >= 0) Then Dummy := DCall(FnClose, 0, 0, 0, 0, 0, 0, 0);
  Dummy := WinDestroyWindow(MainFr);
End.
