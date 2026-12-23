{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote GAMEPAD.DLL de OS2-Zero : manettes de jeu USB (Xbox One
                et Series par le protocole GIP, Xbox 360 XInput, manettes et
                joysticks HID) sur les controleurs USB UHCI, OHCI, EHCI et xHCI,
                et couche USB generique (transferts de controle, flux
                isochrones et en bloc) pour le pilote des cameras CAMERA.DLL.
}

Library GAMEPAD;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC GAMEPAD.PAS   (produit GAMEPAD.DLL)

  Premiere pile USB d'OS2-Zero, reduite a ce qu'il faut pour les manettes
  de jeu (ASUS ROG Raikiri Pro et autres manettes Xbox, manettes HID).
  Le noyau n'a pas de pilote USB : sans cette DLL, seul le BIOS lit les
  cles USB (INT 13h) et emule un clavier PS/2.

  Interface (exportee par nom, parametres et resultats LongInt) :
    GpOpen, GpClose, GpCount, GpPoll(Index, PState), GpInfo(Index, PInfo),
    GpRumble(Index, Gauche, Droite), GpRaw(Index, PBuf, Taille),
    GpDesc(Index, PBuf, Taille), GpHostCount, GpHostInfo(Index, PInfo),
    GpPortInfo(Hote, Port, PInfo)
  Structures (voir plus bas, constantes ST_*, IN_*, HO_*, PO_*) :
    TGpState 64 octets, TGpInfo 512 octets, TGpHost 128 et TGpPort 128.

  Architecture
  ------------
  1. Rien n'est touche avant le premier GpOpen. GpOpen parcourt le bus PCI
     (CF8h/CFCh, bus 0 a 31, toutes les fonctions) et retient les
     controleurs de classe 0Ch, sous-classe 03h : UHCI (00h), OHCI (10h),
     EHCI (20h) et xHCI (30h), 8 au plus.
  2. Securite : si le systeme utilise un disque que seul le BIOS sait lire
     (cle USB d'amorcage, KrnDiskCtl 1 : base >= 20000h, modele "Cle USB"
     ou "Disque du BIOS"), le BIOS doit garder ses controleurs USB : aucun
     n'est touche, leur etat devient 2 ("laisse au BIOS").
  3. Prise en main (BIOS -> systeme), dans l'ordre xHCI, EHCI, puis OHCI
     et UHCI (les controleurs compagnons de l'EHCI) :
       OHCI : bit InterruptRouting de HcControl -> OwnershipChangeRequest ;
       EHCI : capacite USBLEGSUP (pointeur EECP de HCCPARAMS) : bit "OS
              Owned", attente de la fin de "BIOS Owned", SMI coupees ;
       xHCI : capacite etendue 1 (USB Legacy Support), meme principe ;
       UHCI : registre LEGSUP (C0h de l'espace PCI) : SMI coupees.
     Puis remise a zero du controleur, mise en route, alimentation des
     ports racine.
  4. Les registres sont lus et ecrits la ou ils sont : ports d'E/S pour
     l'UHCI, memoire (BAR0) pour les autres, a l'adresse physique, car le
     noyau projette les 4 Go a l'identique (pages de 4 Mo, Partie 8 du
     noyau) : les adresses au-dela de 3 Go (E0000000h-FEBFFFFFh) sont donc
     accessibles. Une BAR 64 bits placee au-dela de 4 Go ne l'est pas : le
     controleur est alors marque en erreur.
  5. Memoire des echanges (descripteurs, anneaux, tampons) : tas du noyau
     (HeapAlloc de DOSCALLS, tas 2), ou adresse lineaire = adresse
     physique. Chaque controleur a sa zone ; chaque peripherique (8 par
     controleur au plus, adresse USB = rang + 1) a la sienne, gardee et
     reutilisee apres un debranchement.
  6. Pas d'interruption (pilote scrute, comme le reseau) : GpPoll sert les
     controleurs. Les ports racine sont relus toutes les 50 ms ; un
     branchement attend 100 ms (stabilisation), puis le port est remis a
     zero et le peripherique enumere : descripteur de peripherique,
     SET_ADDRESS, descripteur complet, configuration, chaines (fabricant,
     produit, numero de serie), SET_CONFIGURATION. Les transferts de
     controle sont synchrones (attente active bornee) ; les transferts
     d'interruption en entree restent en file (jusqu'a 4 tampons armes)
     et sont relus a chaque GpPoll ; les envois (vibrations, paquets
     d'initialisation GIP) sont synchrones.
  7. Controleurs :
       UHCI : liste de trames de 1024 entrees -> QH tete des interruptions
              -> QH des points d'acces -> QH de controle (TD en profondeur) ;
       OHCI : HCCA (32 entrees -> ED tete saute -> ED des points d'acces),
              ED de controle unique (modifie seulement saute, apres un SOF),
              TD factice en queue (methode de la norme) ;
       EHCI : file asynchrone (QH tete = adresse 0, puis un QH de controle
              par adresse, jamais retire), liste periodique de 1024 trames
              -> QH tete arrete -> QH d'interruption (S-mask 01h : chaque
              trame). qTD factice en fin de file (comme Linux). Un port
              pleine ou basse vitesse est rendu au controleur compagnon
              (PORT_OWNER) ;
       xHCI : DCBAA, anneau de commandes, anneau d'evenements (ERST d'un
              segment), Enable Slot / Address Device / Evaluate Context /
              Configure Endpoint / Reset Endpoint / Disable Slot, anneaux de
              transfert de 16 TRB (TRB de lien). Contextes de 32 ou 64
              octets (CSZ). Tampons d'amorce (scratchpad) si demandes. Sur
              les chipsets Intel (7 series et suivants), les ports partages
              sont diriges vers le xHCI (XUSB2PR, USB3_PSSEN).
     Les concentrateurs (hubs) externes ne sont pas geres : seul ce qui
     est branche sur un port racine est vu.
  8. Classes reconnues (par l'interface, pas par l'identifiant) :
       Xbox One / Series (GIP) : classe FFh/47h/D0h, interface 0. Paquets
              d'initialisation de xpad.c (Linux) : mise sous tension (05h),
              DEL (0Ah), fin d'authentification (06h), et ceux propres a
              certains modeles ; interface audio 1 remise au reglage 0 ;
              rapport 20h (boutons, gachettes 10 bits, sticks), touche
              Xbox (07h) acquittee (01h) quand la manette le demande ;
              vibrations par la commande 09h ;
       Xbox 360 (XInput) : classe FFh/5Dh/01h. Rapport 00h 14h, commande
              de DEL 01h 03h (numero de manette), vibrations 00h 08h ;
       HID (classe 03h) : descripteur de rapport analyse (pages Generic
              Desktop, Simulation, Button) ; collection d'application
              joystick (04h), manette (05h) ou multi-axes (08h). Le premier
              identifiant de rapport d'entree de cette collection est garde.
              Axes : X, Y -> stick gauche ; Z et Rz -> stick droit s'ils
              existent tous deux (sinon Rx, Ry) ; la paire restante (ou
              Frein / Accelerateur) -> gachettes ; Y et l'axe vertical
              droit sont inverses (haut > 0). Chapeau -> Hat et croix
              (bits 11 a 14). Boutons 1 a 11 -> bits 0 a 10, 12 a 27 ->
              bits 16 a 31. Pas de vibreur ;
       mode d'essai (SET GAMEPAD=TEST) : une souris ou une tablette HID
              (usb-mouse, usb-tablet de QEMU) devient aussi une manette.
  9. Les routines de protocole (analyse des rapports, paquets GIP et
     XInput, descripteur HID) sont entre les reperes "PROTOCOLE : debut" et
     "PROTOCOLE : fin" : elles n'accedent pas au materiel et peuvent etre
     essayees hors d'OS2-Zero (Free Pascal) avec des octets connus.
 10. Plusieurs programmes peuvent appeler la DLL (donnees partagees) : un
     indicateur "occupe" evite qu'un appel en serve un autre pendant une
     attente (Sleep cede le processeur).
 11. Couche USB generique (pour CAMERA.DLL, le pilote des cameras UVC, et
     le Gestionnaire de peripheriques), exportee par nom :
       UsbDevCount, UsbDevInfo(Index, PInfo) : fiche de 320 octets
              (+0 poignee, +4 hote, +8 port, +12 adresse, +16 vitesse,
              +20 VID, +24 PID, +28 bcdUSB, +32 bcdDevice, +36 classe,
              +40 genre, +44/48/52 classe, sous-classe et protocole de
              l'interface, +56 type d'hote, +60 erreurs, +64 fabricant,
              +128 produit, +192 numero de serie, +256 genre en clair) ;
       UsbCtl(Poignee, bmRequestType, bRequest, wValue, wIndex, Longueur,
              PTampon) : transfert de controle de 16 Ko au plus, par un
              grand tampon pris hors du tas (KrnTaskCtl 19) ;
       UsbStrOpen(Poignee, Point, Type, wMaxPacketSize, bInterval, Taille),
       UsbStrRead(Flux, PTampon, Taille), UsbStrInfo(Flux, PInfo),
       UsbStrClose(Flux) : flux isochrone (Type 1) ou en bloc (Type 2) en
              entree, sur EHCI (haute vitesse) et xHCI ; l'OHCI et l'UHCI
              n'en ont pas (E_NOTSUP). Chaque flux a un bloc permanent de
              2 Mo (KrnTaskCtl 19) : descripteurs et 1,5 Mo de donnees.
              EHCI : 64 iTD (une par trame) lues d'apres FRINDEX, ou un QH
              en bloc et 32 qTD de 16 Ko en anneau ; xHCI : Configure
              Endpoint, anneau de 384 a 512 TRB isochrones (SIA) ou de 64
              TRB normaux, anneau d'evenements agrandi a 1024 TRB ;
       UsbStrOpen en Type 2 sur un point de sortie (bit 7 de Point a 0)
              ouvre un flux en bloc en SORTIE ; UsbStrWrite(Flux, PTampon,
              Longueur) y envoie un transfert (16 Ko au plus) et attend
              qu'il soit fait (1 s au plus) : rend la longueur ou une
              erreur. EHCI : un QH et deux qTD alternes (le basculement
              DATA0/DATA1 reste dans le QH) ; xHCI : Configure Endpoint
              (type 2, Bulk OUT) et un anneau de 16 TRB normaux. Sert au
              pilote du syntoniseur TV Mygica A681B de TV.EXE (pont DVBSky :
              commandes en bloc sur les points 01h et 81h) ;
       UsbPoll : sert le pilote (branchements, evenements).
     Une poignee de peripherique porte un numero de branchement : apres un
     debranchement, elle ne vaut plus rien (E_GONE) ; ses flux s'arretent.
     Genres : une interface video (classe 0Eh) donne "Camera USB (UVC)"
     (K_VIDEO), une interface audio (01h) "Audio USB" (K_AUDIO) ; les
     syntoniseurs Geniatech/Mygica a MxL69x (VID 1F4Dh, PID 692Fh A681B,
     E691h PT682C, 692Ah) donnent "Syntoniseur TV USB" (K_TVTUNER, pilote
     dans TV.EXE).
 12. Adaptateurs Bluetooth (HCI sur USB, pour BLUETOOT.EXE) : une interface
     de classe E0h/01h/01h (sans fil, radiofrequence, Bluetooth), ou
     FFh/01h/01h chez Broadcom (VID 0A5Ch) et Apple (05ACh), donne le genre
     "Adaptateur Bluetooth (HCI)" (K_BLUETOOTH = 13). Les cartes Wi-Fi et
     Bluetooth combinees (PCIe ou M.2 : Intel, Realtek, MediaTek...) ont
     leur partie Bluetooth sur un port USB interne : elles sont vues de la
     meme facon. Les commandes HCI passent par UsbCtl (requete de classe
     20h, bRequest 0) ; les evenements arrivent par le point d'interruption
     IN de l'interface 0, ouvert par trois exportations generiques :
       UsbIntOpen(Poignee) : met en service le point d'interruption IN de
              l'interface retenue (point, wMaxPacketSize, bInterval du
              descripteur), arme les tampons ; rend un numero de file
              (> 0) ou une erreur. Refuse pour une manette (E_BADARG : son
              point est lu par GpPoll) ;
       UsbIntRead(Poignee, PTampon, Taille) : sert le peripherique (jusqu'a
              8 tours d'environ 1 ms tant que des paquets pleins arrivent :
              un paquet par transfert, comme btusb de Linux) et rend les
              octets recus, paquets mis bout a bout (l'appelant decoupe les
              evenements d'apres leur en-tete). File de 4 Ko par
              peripherique ouvert (2 au plus) ; ce qui deborde est perdu et
              compte ;
       UsbIntClose(Poignee) : arrete la lecture (les tampons restent armes
              et sont vides a la reouverture).
 13. Onduleurs (UPS) USB, pour UPS.EXE : une interface HID dont le
     descripteur de rapport commence par une collection d'application de
     la classe Power Device (84h:04h UPS, 84h:05h Power Supply, ou page
     85h Battery System) donne le genre "Onduleur USB (HID Power Device)"
     (K_UPS = 14) au lieu d'"autre" : ce n'est ni une manette, ni une
     souris. CyberPower (0764h), APC (051Dh), Eaton/MGE (0463h), Tripp
     Lite (09AEh)... Rien n'est lu ici : UPS.EXE relit le descripteur de
     rapport et les rapports de caracteristique par UsbCtl (GET_REPORT),
     et les rapports d'entree par UsbIntOpen / UsbIntRead (le point
     d'interruption IN de cette interface est retenu). }

{ ==================================================================== }
{ PROTOCOLE : debut                                                     }
{ ==================================================================== }

Const
  MaxHost = 8;          { controleurs USB }
  MaxPort = 32;         { ports racine par controleur }
  DevPerHost = 8;       { peripheriques par controleur }
  MaxDev = 64;          { MaxHost * DevPerHost }
  MaxPad = 4;           { manettes }
  MaxFld = 48;          { champs HID retenus par peripherique }
  NSlot = 5;            { tampons de la file d'entree (4 armes + 1 factice) }
  SlotSz = 192;         { taille d'un tampon d'entree }

  HT_UHCI = 1; HT_OHCI = 2; HT_EHCI = 3; HT_XHCI = 4;

  { genre d'un peripherique }
  K_NONE = 0; K_X360 = 1; K_GIP = 2; K_HIDPAD = 3; K_HIDTEST = 4;
  K_KBD = 5; K_MOUSE = 6; K_HUB = 7; K_STORAGE = 8; K_OTHER = 9;
  K_VIDEO = 10;         { camera USB (classe video 0Eh, pilotee par CAMERA.DLL) }
  K_AUDIO = 11;         { peripherique audio USB (classe 01h) }
  K_TVTUNER = 12;       { syntoniseur TV Mygica A681B / PT682C (pilote dans TV.EXE) }
  K_BLUETOOTH = 13;     { adaptateur Bluetooth, HCI sur USB (BLUETOOT.EXE) }
  K_UPS = 14;           { onduleur (UPS), HID Power Device (UPS.EXE) }

  { TGpState : LongInt d'indice }
  ST_CONN = 0; ST_BTN = 1; ST_LX = 2; ST_LY = 3; ST_RX = 4; ST_RY = 5;
  ST_LT = 6; ST_RT = 7; ST_REPORTS = 8; ST_TICK = 9; ST_HAT = 10;

  { boutons }
  B_A = $1; B_B = $2; B_X = $4; B_Y = $8; B_LB = $10; B_RB = $20;
  B_VIEW = $40; B_MENU = $80; B_LS = $100; B_RS = $200; B_GUIDE = $400;
  B_UP = $800; B_DOWN = $1000; B_LEFT = $2000; B_RIGHT = $4000; B_SHARE = $8000;

  { cibles des champs HID }
  T_X = 1; T_Y = 2; T_Z = 3; T_RX = 4; T_RY = 5; T_RZ = 6; T_HAT = 7;
  T_BRAKE = 9; T_ACCEL = 10; T_WHEEL = 11;
  T_BTN = 100;          { 100 + numero du bouton (1..) }
  T_DPAD = 200;         { 200 + bit de la croix (11..14) }

  { indicateurs d'une manette connue (table des identifiants) }
  F_SHARE = 1;          { bouton Partager (MAP_SHARE_BUTTON de xpad) }
  F_SHAREOFS = 2;       { ... a 26 octets de la fin (MAP_SHARE_OFFSET) }

  { paquets GIP (xpad.c) : 0 hori_ack_id, 1 power_on, 2 s_init,
    3 extra_input, 4 led_on, 5 auth_done, 6 rumblebegin, 7 rumbleend }
  NGipInit = 14;
  GipInitVid : Array[0..NGipInit - 1] Of LongInt = ($0E6F, $0F0D, 0, $045E, $045E, $045E, 0, 0,
                                                   $24C6, $24C6, $24C6, $24C6, $24C6, $24C6);
  GipInitPid : Array[0..NGipInit - 1] Of LongInt = ($0165, $0067, 0, $02EA, $0B00, $0B00, 0, 0,
                                                   $541A, $542A, $543A, $541A, $542A, $543A);
  GipInitPkt : Array[0..NGipInit - 1] Of LongInt = (0, 0, 1, 2, 2, 3, 4, 5, 6, 6, 6, 7, 7, 7);
  GipPkLen : Array[0..7] Of LongInt = (13, 5, 5, 6, 7, 6, 13, 13);
  GipPk : Array[0..103] Of Byte = (
    $01, $20, $00, $09, $00, $04, $20, $3A, $00, $00, $00, $80, $00,
    $05, $20, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $05, $20, $00, $0F, $06, $00, $00, $00, $00, $00, $00, $00, $00,
    $4D, $10, $01, $02, $07, $00, $00, $00, $00, $00, $00, $00, $00,
    $0A, $20, $00, $03, $00, $01, $14, $00, $00, $00, $00, $00, $00,
    $06, $20, $00, $02, $01, $00, $00, $00, $00, $00, $00, $00, $00,
    $09, $00, $00, $09, $00, $0F, $00, $00, $1D, $1D, $FF, $00, $00,
    $09, $00, $00, $09, $00, $0F, $00, $00, $00, $00, $00, $00, $00);

  { manettes connues (nom si le peripherique n'en donne pas, indicateurs) ;
    la detection se fait par la classe de l'interface, pas par ici }
  NPadIds = 18;
  PadIdVP : Array[0..NPadIds - 1] Of LongInt = (
    $0B051A38, $0B051ABB, $0B051C91, $0B051C92, $0B051C96, $0B051D04,
    $045E028E, $045E02D1, $045E02DD, $045E02E3, $045E02EA, $045E0B00,
    $045E0B0A, $045E0B12, $0E6F0165, $0F0D0067, $24C6543A, $20D6200E);
  PadIdFlags : Array[0..NPadIds - 1] Of LongInt = (
    F_SHARE, 0, 0, 0, F_SHARE, F_SHARE,
    0, 0, 0, 0, 0, 0,
    0, F_SHARE + F_SHAREOFS, 0, 0, 0, 0);
  PadIdName : Array[0..NPadIds - 1] Of String[40] = (
    'ASUS ROG RAIKIRI', 'ASUS ROG RAIKIRI PRO', 'ASUS ROG RAIKIRI II',
    'ASUS ROG RAIKIRI II WIRELESS', 'ASUS ROG RAIKIRI II XBOX', 'ASUS ROG RAIKIRI II XBOX WIRELESS',
    'Microsoft X-Box 360 pad', 'Microsoft X-Box One pad', 'Microsoft X-Box One pad (Firmware 2015)',
    'Microsoft X-Box One Elite pad', 'Microsoft X-Box One S pad', 'Microsoft X-Box One Elite 2 pad',
    'Microsoft X-Box Adaptive Controller', 'Microsoft Xbox Series S|X Controller',
    'PDP Xbox One Controller (Titanfall 2)', 'Hori Fighting Commander ONE', 'PowerA Xbox One Mini Wired',
    'PowerA Enhanced Wired Controller');

Type
  TStateArr = Array[0..15] Of LongInt;

  TDev = Record
    Used, Host, Port, Addr, Speed, Mps0, Mem, Linked : LongInt;
    Vid, Pid, BcdUsb, BcdDev, Cls, Kind : LongInt;
    IfNum, ICls, ISub, IProto, CfgVal, NIntf : LongInt;
    EpIn, MpsIn, EpOut, MpsOut, Interval, InLen : LongInt;
    Pad, TogIn, TogOut, Errors, Reports : LongInt;
    InHead, InCnt, CDum, OutDum : LongInt;
    Slot, CtxSpeed : LongInt;
    R0Idx, R0Cyc, R1Idx, R1Cyc, R2Idx, R2Cyc : LongInt;
    CtlDone, CtlCC, CtlRem, CtlDataTrb, CtlStatTrb : LongInt;
    SlotTrb, SlotDone, SlotCC, SlotRem : Array[0..NSlot - 1] Of LongInt;
    OutDone, OutCC, OutTrb : LongInt;
    GipSeq, Guide, Flags, AckSeq, InitDone : LongInt;
    RepId, RepBits, NFld, AppUse, NBtn, NAxe, Absolute : LongInt;
    SrcX, SrcY, SrcRX, SrcRY, SrcLT, SrcRT, SrcHat : LongInt;
    DescLen : LongInt;
    Gen, XMaxDci : LongInt;   { numero de branchement ; xHCI : dernier DCI configure }
    Desc : Array[0..1041] Of Byte;
    Manu, Prod, Ser, Txt : String[63];
    RawLen : LongInt;
    Raw : Array[0..SlotSz - 1] Of Byte;
  End;

  TFld = Record
    Rid, Pos, Size, Mn, Mx, Tgt : LongInt;
  End;

Var
  Dv : Array[0..MaxDev - 1] Of TDev;
  Fl : Array[0..MaxDev * MaxFld - 1] Of TFld;
  TestMode : LongInt;

{ --- acces a la memoire par adresse (DLL : pas de Mem[]) --- }

Function RdB(A : LongInt) : LongInt;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

{ entier signe de 16 bits (petit-boutiste) }
Function RdS16(A : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := RdW(A);
  If V >= 32768 Then V := V - 65536;
  RdS16 := V;
End;

Procedure FillB(A, N, V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(A + K, V);
End;

Procedure CopyB(S, D, N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(D + K, RdB(S + K));
End;

{ copie rapide (flux video : des centaines de Ko par image) }
Procedure MoveB(S, D, N : LongInt);
Type PB = ^Byte;
Var PS, PD : PB;
Begin
  If (N <= 0) Or (S = 0) Or (D = 0) Then Exit;
  PS := Pointer(S);
  PD := Pointer(D);
  Move(PS^, PD^, N);
End;

{ --- mise a l'echelle --- }

{ valeur logique Mn..Mx -> -32768..32767 }
Function AxisScale(V, Mn, Mx : LongInt) : LongInt;
Var R, X : LongInt;
Begin
  AxisScale := 0;
  If Mx <= Mn Then Exit;
  If V < Mn Then V := Mn;
  If V > Mx Then V := Mx;
  { etendue de plus de 31 bits : reduire avant la soustraction }
  While (Mx > $3FFFFFFF) Or (Mn < -$3FFFFFFF) Do
  Begin
    Mx := Mx Div 2; Mn := Mn Div 2; V := V Div 2;
  End;
  R := Mx - Mn;
  X := V - Mn;
  If R < 0 Then Exit;
  While R > 32767 Do
  Begin
    R := R Shr 1;
    X := X Shr 1;
  End;
  If R = 0 Then Exit;
  AxisScale := (X * 65535) Div R - 32768;
End;

{ valeur logique Mn..Mx -> 0..255 }
Function TrigScale(V, Mn, Mx : LongInt) : LongInt;
Var R, X : LongInt;
Begin
  TrigScale := 0;
  If Mx <= Mn Then Exit;
  If V < Mn Then V := Mn;
  If V > Mx Then V := Mx;
  { etendue de plus de 31 bits : reduire avant la soustraction }
  While (Mx > $3FFFFFFF) Or (Mn < -$3FFFFFFF) Do
  Begin
    Mx := Mx Div 2; Mn := Mn Div 2; V := V Div 2;
  End;
  R := Mx - Mn;
  X := V - Mn;
  If R < 0 Then Exit;
  While R > 32767 Do
  Begin
    R := R Shr 1;
    X := X Shr 1;
  End;
  If R = 0 Then Exit;
  TrigScale := (X * 255) Div R;
End;

{ oppose borne a -32768..32767 (axe vertical : haut > 0) }
Function NegAxis(V : LongInt) : LongInt;
Begin
  If V <= -32767 Then NegAxis := 32767
  Else If V >= 32767 Then NegAxis := -32767
  Else NegAxis := -V;
End;

{ croix (bits 11 a 14) d'apres l'angle du chapeau (-1 : rien, 0 haut,
  2 droite, 4 bas, 6 gauche) }
Function HatBits(H : LongInt) : LongInt;
Var B : LongInt;
Begin
  B := 0;
  If H >= 0 Then
  Begin
    If (H = 7) Or (H = 0) Or (H = 1) Then B := B Or B_UP;
    If (H >= 1) And (H <= 3) Then B := B Or B_RIGHT;
    If (H >= 3) And (H <= 5) Then B := B Or B_DOWN;
    If (H >= 5) And (H <= 7) Then B := B Or B_LEFT;
  End;
  HatBits := B;
End;

{ angle du chapeau d'apres la croix }
Function DpadHat(B : LongInt) : LongInt;
Var U, D, L, R : Boolean;
Begin
  U := (B And B_UP) <> 0; D := (B And B_DOWN) <> 0;
  L := (B And B_LEFT) <> 0; R := (B And B_RIGHT) <> 0;
  If U And D Then Begin U := False; D := False; End;
  If L And R Then Begin L := False; R := False; End;
  If U And R Then DpadHat := 1
  Else If D And R Then DpadHat := 3
  Else If D And L Then DpadHat := 5
  Else If U And L Then DpadHat := 7
  Else If U Then DpadHat := 0
  Else If R Then DpadHat := 2
  Else If D Then DpadHat := 4
  Else If L Then DpadHat := 6
  Else DpadHat := -1;
End;

{ indice d'une manette connue (-1 : inconnue) }
Function PadIdFind(Vid, Pid : LongInt) : LongInt;
Var K, VP : LongInt;
Begin
  PadIdFind := -1;
  VP := ((Vid And $FFFF) Shl 16) Or (Pid And $FFFF);
  For K := 0 To NPadIds - 1 Do
    If PadIdVP[K] = VP Then
    Begin
      PadIdFind := K;
      Exit;
    End;
End;

{ --- Xbox One / Series : protocole GIP --- }

{ K-ieme paquet d'initialisation (table de xpad.c) qui s'applique a la
  manette D, a partir de l'entree Dv[D].InitDone ; rend sa longueur
  (0 : plus rien a envoyer) et l'ecrit en Dst avec le numero de sequence }
Function GipNextInit(D, Dst : LongInt) : LongInt;
Var K, P, N : LongInt;
Begin
  GipNextInit := 0;
  While Dv[D].InitDone < NGipInit Do
  Begin
    K := Dv[D].InitDone;
    Inc(Dv[D].InitDone);
    If (GipInitVid[K] <> 0) And (GipInitVid[K] <> Dv[D].Vid) Then Continue;
    If (GipInitPid[K] <> 0) And (GipInitPid[K] <> Dv[D].Pid) Then Continue;
    P := GipInitPkt[K];
    For N := 0 To GipPkLen[P] - 1 Do WrB(Dst + N, GipPk[P * 13 + N]);
    WrB(Dst + 2, Dv[D].GipSeq);
    Dv[D].GipSeq := (Dv[D].GipSeq + 1) And 255;
    GipNextInit := GipPkLen[P];
    Exit;
  End;
End;

{ acquittement de la touche Xbox (sequence Seq du paquet recu) }
Function GipAck(Seq, Dst : LongInt) : LongInt;
Begin
  WrB(Dst, $01); WrB(Dst + 1, $20); WrB(Dst + 2, Seq); WrB(Dst + 3, $09);
  WrB(Dst + 4, $00); WrB(Dst + 5, $07); WrB(Dst + 6, $20); WrB(Dst + 7, $02);
  FillB(Dst + 8, 5, 0);
  GipAck := 13;
End;

{ vibrations : gros moteur L, petit moteur R (0..255) ; intensite GIP en
  pourcentage (0..100) }
Function GipRumblePkt(D, L, R, Dst : LongInt) : LongInt;
Begin
  If L < 0 Then L := 0;
  If L > 255 Then L := 255;
  If R < 0 Then R := 0;
  If R > 255 Then R := 255;
  WrB(Dst, $09); WrB(Dst + 1, $00); WrB(Dst + 2, Dv[D].GipSeq); WrB(Dst + 3, $09);
  Dv[D].GipSeq := (Dv[D].GipSeq + 1) And 255;
  WrB(Dst + 4, $00); WrB(Dst + 5, $0F); WrB(Dst + 6, $00); WrB(Dst + 7, $00);
  WrB(Dst + 8, (L * 100) Div 255); WrB(Dst + 9, (R * 100) Div 255);
  WrB(Dst + 10, $FF); WrB(Dst + 11, $00); WrB(Dst + 12, $FF);
  GipRumblePkt := 13;
End;

{ rapport GIP recu ; Dv[D].AckSeq <- sequence a acquitter (-1 : aucune) }
Procedure GipParse(D, Src, Len : LongInt; Var St : TStateArr);
Var C, B4, B5, Bt, Ofs : LongInt;
Begin
  If Len < 4 Then Exit;
  C := RdB(Src);
  If C = $07 Then
  Begin
    { touche Xbox : rapport a part }
    If Len >= 5 Then
    Begin
      If (RdB(Src + 4) And 3) <> 0 Then Dv[D].Guide := 1 Else Dv[D].Guide := 0;
      If RdB(Src + 1) = $30 Then Dv[D].AckSeq := RdB(Src + 2);
      If Dv[D].Guide <> 0 Then St[ST_BTN] := St[ST_BTN] Or B_GUIDE
      Else St[ST_BTN] := St[ST_BTN] And Not B_GUIDE;
    End;
  End
  Else If (C = $20) And (Len >= 18) Then
  Begin
    B4 := RdB(Src + 4); B5 := RdB(Src + 5);
    Bt := 0;
    If (B4 And $04) <> 0 Then Bt := Bt Or B_MENU;
    If (B4 And $08) <> 0 Then Bt := Bt Or B_VIEW;
    If (B4 And $10) <> 0 Then Bt := Bt Or B_A;
    If (B4 And $20) <> 0 Then Bt := Bt Or B_B;
    If (B4 And $40) <> 0 Then Bt := Bt Or B_X;
    If (B4 And $80) <> 0 Then Bt := Bt Or B_Y;
    If (B5 And $01) <> 0 Then Bt := Bt Or B_UP;
    If (B5 And $02) <> 0 Then Bt := Bt Or B_DOWN;
    If (B5 And $04) <> 0 Then Bt := Bt Or B_LEFT;
    If (B5 And $08) <> 0 Then Bt := Bt Or B_RIGHT;
    If (B5 And $10) <> 0 Then Bt := Bt Or B_LB;
    If (B5 And $20) <> 0 Then Bt := Bt Or B_RB;
    If (B5 And $40) <> 0 Then Bt := Bt Or B_LS;
    If (B5 And $80) <> 0 Then Bt := Bt Or B_RS;
    If (Dv[D].Flags And F_SHARE) <> 0 Then
    Begin
      If (Dv[D].Flags And F_SHAREOFS) <> 0 Then Ofs := 26 Else Ofs := 18;
      If Len >= Ofs Then
        If (RdB(Src + Len - Ofs) And 1) <> 0 Then Bt := Bt Or B_SHARE;
    End;
    If Dv[D].Guide <> 0 Then Bt := Bt Or B_GUIDE;
    St[ST_BTN] := Bt;
    { gachettes sur 10 bits (0..1023) }
    St[ST_LT] := (RdW(Src + 6) And 1023) Shr 2;
    St[ST_RT] := (RdW(Src + 8) And 1023) Shr 2;
    { sticks : haut > 0 dans le rapport (convention XInput) }
    St[ST_LX] := RdS16(Src + 10);
    St[ST_LY] := RdS16(Src + 12);
    St[ST_RX] := RdS16(Src + 14);
    St[ST_RY] := RdS16(Src + 16);
    St[ST_HAT] := DpadHat(Bt);
  End;
End;

{ --- Xbox 360 : XInput --- }

Function X360LedPkt(N, Dst : LongInt) : LongInt;
Begin
  WrB(Dst, $01); WrB(Dst + 1, $03); WrB(Dst + 2, N);
  X360LedPkt := 3;
End;

Function X360RumblePkt(L, R, Dst : LongInt) : LongInt;
Begin
  If L < 0 Then L := 0;
  If L > 255 Then L := 255;
  If R < 0 Then R := 0;
  If R > 255 Then R := 255;
  WrB(Dst, $00); WrB(Dst + 1, $08); WrB(Dst + 2, $00); WrB(Dst + 3, L);
  WrB(Dst + 4, R); WrB(Dst + 5, 0); WrB(Dst + 6, 0); WrB(Dst + 7, 0);
  X360RumblePkt := 8;
End;

Procedure X360Parse(D, Src, Len : LongInt; Var St : TStateArr);
Var B2, B3, Bt : LongInt;
Begin
  If (Len < 14) Or (RdB(Src) <> 0) Then Exit;
  B2 := RdB(Src + 2); B3 := RdB(Src + 3);
  Bt := 0;
  If (B2 And $01) <> 0 Then Bt := Bt Or B_UP;
  If (B2 And $02) <> 0 Then Bt := Bt Or B_DOWN;
  If (B2 And $04) <> 0 Then Bt := Bt Or B_LEFT;
  If (B2 And $08) <> 0 Then Bt := Bt Or B_RIGHT;
  If (B2 And $10) <> 0 Then Bt := Bt Or B_MENU;
  If (B2 And $20) <> 0 Then Bt := Bt Or B_VIEW;
  If (B2 And $40) <> 0 Then Bt := Bt Or B_LS;
  If (B2 And $80) <> 0 Then Bt := Bt Or B_RS;
  If (B3 And $01) <> 0 Then Bt := Bt Or B_LB;
  If (B3 And $02) <> 0 Then Bt := Bt Or B_RB;
  If (B3 And $04) <> 0 Then Bt := Bt Or B_GUIDE;
  If (B3 And $10) <> 0 Then Bt := Bt Or B_A;
  If (B3 And $20) <> 0 Then Bt := Bt Or B_B;
  If (B3 And $40) <> 0 Then Bt := Bt Or B_X;
  If (B3 And $80) <> 0 Then Bt := Bt Or B_Y;
  St[ST_BTN] := Bt;
  St[ST_LT] := RdB(Src + 4);
  St[ST_RT] := RdB(Src + 5);
  St[ST_LX] := RdS16(Src + 6);
  St[ST_LY] := RdS16(Src + 8);
  St[ST_RX] := RdS16(Src + 10);
  St[ST_RY] := RdS16(Src + 12);
  St[ST_HAT] := DpadHat(Bt);
End;

{ --- HID : descripteur de rapport --- }

{ Size bits a partir du bit Pos (bit 0 = bit de poids faible de l'octet 0) }
Function GetBits(Src, Len, Pos, Size : LongInt) : LongInt;
Var V, K, B : LongInt;
Begin
  V := 0;
  For K := Size - 1 DownTo 0 Do
  Begin
    B := Pos + K;
    V := V Shl 1;
    If (B Shr 3) < Len Then
      If (RdB(Src + (B Shr 3)) And (1 Shl (B And 7))) <> 0 Then V := V Or 1;
  End;
  GetBits := V;
End;

{ cible d'un usage (page Pg, usage U) }
Function HidTarget(Pg, U : LongInt) : LongInt;
Begin
  HidTarget := 0;
  If Pg = 1 Then
    Case U Of
      $30 : HidTarget := T_X;
      $31 : HidTarget := T_Y;
      $32 : HidTarget := T_Z;
      $33 : HidTarget := T_RX;
      $34 : HidTarget := T_RY;
      $35 : HidTarget := T_RZ;
      $38 : HidTarget := T_WHEEL;
      $39 : HidTarget := T_HAT;
      $90 : HidTarget := T_DPAD + 11;
      $91 : HidTarget := T_DPAD + 12;
      $92 : HidTarget := T_DPAD + 14;
      $93 : HidTarget := T_DPAD + 13;
    End
  Else If Pg = 2 Then
  Begin
    If U = $C4 Then HidTarget := T_ACCEL
    Else If U = $C5 Then HidTarget := T_BRAKE;
  End
  Else If (Pg = 9) And (U >= 1) And (U <= 27) Then HidTarget := T_BTN + U;
End;

{ collection d'application acceptee : 1 manette, 2 souris ou tablette
  (mode d'essai seulement), 0 non }
Function HidAppOk(AppUse : LongInt) : LongInt;
Begin
  HidAppOk := 0;
  If (AppUse = $00010004) Or (AppUse = $00010005) Or (AppUse = $00010008) Then HidAppOk := 1
  Else If (TestMode <> 0) And ((AppUse = $00010002) Or (AppUse = $00010001)) Then HidAppOk := 2;
End;

{ Analyse du descripteur de rapport (Src, Len) du peripherique D : champs
  d'entree de la premiere collection d'application acceptee et du premier
  identifiant de rapport qui y apparait. Rend 1 (manette), 2 (souris ou
  tablette en mode d'essai) ou 0. }
Function HidParse(D, Src, Len : LongInt) : LongInt;
Const MaxU = 32; MaxRid = 16;
Var
  P, B, Sz, Tag, Typ, V, SV, K, I, U, Pg, Cnt, Res : LongInt;
  UPage, LMin, LMax, RSize, RCount, RId : LongInt;
  StkPage, StkMin, StkMax, StkSize, StkCount, StkId : Array[0..3] Of LongInt;
  Sp : LongInt;
  Usages : Array[0..MaxU - 1] Of LongInt;
  NU, UMin, UMax, HasMin, HasMax : LongInt;
  Depth, AppUse, AppState, AppDone : LongInt;
  RidTab, RidPos : Array[0..MaxRid - 1] Of LongInt;
  NRid, Ri, Base : LongInt;
Begin
  HidParse := 0;
  Res := 0;
  Dv[D].NFld := 0; Dv[D].RepId := -1; Dv[D].RepBits := 0; Dv[D].AppUse := 0;
  Dv[D].NBtn := 0; Dv[D].NAxe := 0; Dv[D].Absolute := 0;
  UPage := 0; LMin := 0; LMax := 0; RSize := 0; RCount := 0; RId := 0; Sp := 0;
  NU := 0; HasMin := 0; HasMax := 0; UMin := 0; UMax := 0;
  Depth := 0; AppUse := 0; AppState := 0; AppDone := 0;
  NRid := 0;
  Base := D * MaxFld;
  P := 0;
  While P < Len Do
  Begin
    B := RdB(Src + P);
    If B = $FE Then
    Begin
      { article long : ignore }
      If P + 1 < Len Then P := P + 3 + RdB(Src + P + 1) Else P := Len;
      Continue;
    End;
    Sz := B And 3;
    If Sz = 3 Then Sz := 4;
    Tag := B And $FC;
    Typ := (B Shr 2) And 3;
    V := 0;
    For K := Sz - 1 DownTo 0 Do
      If P + 1 + K < Len Then V := (V Shl 8) Or RdB(Src + P + 1 + K);
    { valeur signee }
    SV := V;
    If (Sz = 1) And (V >= $80) Then SV := V - $100;
    If (Sz = 2) And (V >= $8000) Then SV := V - $10000;
    P := P + 1 + Sz;
    Case Typ Of
      0 :   { article principal }
        Begin
          If Tag = $A0 Then
          Begin
            { collection : d'application (1) au premier niveau }
            If (Depth = 0) And (V = 1) Then
            Begin
              If NU > 0 Then U := Usages[0] Else U := 0;
              If (U Shr 16) = 0 Then U := (UPage Shl 16) Or U;
              AppUse := U;
              If (AppDone = 0) And (HidAppOk(AppUse) <> 0) Then AppState := 1 Else AppState := 0;
            End;
            Inc(Depth);
          End
          Else If Tag = $C0 Then
          Begin
            If Depth > 0 Then Dec(Depth);
            If (Depth = 0) And (AppState = 1) Then
            Begin
              { premiere collection acceptee terminee }
              If Dv[D].NFld > 0 Then AppDone := 1;
              AppState := 0;
            End;
          End
          Else If Tag = $80 Then
          Begin
            { Input : position dans le rapport de cet identifiant }
            Ri := -1;
            For I := 0 To NRid - 1 Do
              If RidTab[I] = RId Then Ri := I;
            If (Ri < 0) And (NRid < MaxRid) Then
            Begin
              Ri := NRid; RidTab[Ri] := RId; RidPos[Ri] := 0; Inc(NRid);
            End;
            If (Ri >= 0) And (AppState = 1) And ((V And 1) = 0) And ((V And 2) <> 0) Then
            Begin
              If Dv[D].RepId < 0 Then
              Begin
                Dv[D].RepId := RId;
                Dv[D].AppUse := AppUse;
                Res := HidAppOk(AppUse);
              End;
              If RId = Dv[D].RepId Then
                For I := 0 To RCount - 1 Do
                Begin
                  U := 0;
                  If NU > 0 Then
                  Begin
                    If I < NU Then U := Usages[I] Else U := Usages[NU - 1];
                  End
                  Else If (HasMin <> 0) And (UMin + I <= UMax) Then U := UMin + I;
                  If (U Shr 16) <> 0 Then Pg := (U Shr 16) And $FFFF Else Pg := UPage;
                  U := U And $FFFF;
                  K := HidTarget(Pg, U);
                  If (K <> 0) And (Dv[D].NFld < MaxFld) And (RSize > 0) And (RSize <= 32) Then
                  Begin
                    Fl[Base + Dv[D].NFld].Rid := RId;
                    Fl[Base + Dv[D].NFld].Pos := RidPos[Ri] + I * RSize;
                    Fl[Base + Dv[D].NFld].Size := RSize;
                    Fl[Base + Dv[D].NFld].Mn := LMin;
                    { maximum lu comme non signe si le minimum est positif }
                    If (LMin >= 0) And (LMax < 0) Then
                    Begin
                      If RSize < 32 Then Fl[Base + Dv[D].NFld].Mx := LMax And ((1 Shl RSize) - 1)
                      Else Fl[Base + Dv[D].NFld].Mx := $7FFFFFFF;
                    End
                    Else Fl[Base + Dv[D].NFld].Mx := LMax;
                    Fl[Base + Dv[D].NFld].Tgt := K;
                    If K >= T_BTN Then
                    Begin
                      If K < T_DPAD Then Inc(Dv[D].NBtn);
                    End
                    Else If K <> T_HAT Then Inc(Dv[D].NAxe);
                    If ((K = T_X) Or (K = T_Y)) And ((V And 4) = 0) Then Dv[D].Absolute := 1;
                    Inc(Dv[D].NFld);
                  End;
                End;
            End;
            If Ri >= 0 Then
            Begin
              RidPos[Ri] := RidPos[Ri] + RSize * RCount;
              If RId = Dv[D].RepId Then Dv[D].RepBits := RidPos[Ri];
            End;
          End;
          { les usages locaux s'arretent a chaque article principal }
          NU := 0; HasMin := 0; HasMax := 0;
        End;
      1 :   { article global }
        Case Tag Of
          $04 : UPage := V;
          $14 : LMin := SV;
          $24 : LMax := SV;
          $74 : RSize := V;
          $84 : RId := V;
          $94 : RCount := V;
          $A4 : If Sp < 4 Then
                Begin
                  StkPage[Sp] := UPage; StkMin[Sp] := LMin; StkMax[Sp] := LMax;
                  StkSize[Sp] := RSize; StkCount[Sp] := RCount; StkId[Sp] := RId;
                  Inc(Sp);
                End;
          $B4 : If Sp > 0 Then
                Begin
                  Dec(Sp);
                  UPage := StkPage[Sp]; LMin := StkMin[Sp]; LMax := StkMax[Sp];
                  RSize := StkSize[Sp]; RCount := StkCount[Sp]; RId := StkId[Sp];
                End;
        End;
      2 :   { article local }
        Case Tag Of
          $08 : If NU < MaxU Then
                Begin
                  If Sz = 4 Then Usages[NU] := V Else Usages[NU] := V;
                  Inc(NU);
                End;
          $18 : Begin UMin := V And $FFFF; HasMin := 1; End;
          $28 : Begin UMax := V And $FFFF; HasMax := 1; End;
        End;
    End;
  End;
  If Dv[D].NFld = 0 Then Res := 0;
  HidParse := Res;
End;

{ Choix des champs : sticks, gachettes, chapeau (indices dans Fl, -1) }
Procedure HidMap(D : LongInt);
Var I, Base, FX, FY, FZ, FRX, FRY, FRZ, FBr, FAc, FHat : LongInt;
Begin
  Base := D * MaxFld;
  FX := -1; FY := -1; FZ := -1; FRX := -1; FRY := -1; FRZ := -1; FBr := -1; FAc := -1; FHat := -1;
  For I := Dv[D].NFld - 1 DownTo 0 Do
    Case Fl[Base + I].Tgt Of
      T_X : FX := Base + I;
      T_Y : FY := Base + I;
      T_Z : FZ := Base + I;
      T_RX : FRX := Base + I;
      T_RY : FRY := Base + I;
      T_RZ : FRZ := Base + I;
      T_BRAKE : FBr := Base + I;
      T_ACCEL : FAc := Base + I;
      T_HAT : FHat := Base + I;
    End;
  Dv[D].SrcX := FX; Dv[D].SrcY := FY; Dv[D].SrcHat := FHat;
  If (FZ >= 0) And (FRZ >= 0) Then
  Begin
    { Z / Rz : stick droit ; Rx / Ry (ou frein / accelerateur) : gachettes }
    Dv[D].SrcRX := FZ; Dv[D].SrcRY := FRZ;
    If (FRX >= 0) And (FRY >= 0) Then
    Begin
      Dv[D].SrcLT := FRX; Dv[D].SrcRT := FRY;
    End
    Else
    Begin
      Dv[D].SrcLT := FBr; Dv[D].SrcRT := FAc;
    End;
  End
  Else
  Begin
    Dv[D].SrcRX := FRX; Dv[D].SrcRY := FRY;
    If (FRX < 0) And (FZ >= 0) Then
    Begin
      { un seul axe Z : stick droit horizontal }
      Dv[D].SrcRX := FZ; FZ := -1;
    End;
    If FZ >= 0 Then Dv[D].SrcLT := FZ Else Dv[D].SrcLT := FBr;
    If FRZ >= 0 Then Dv[D].SrcRT := FRZ Else Dv[D].SrcRT := FAc;
  End;
End;

{ valeur d'un champ (signee si le minimum logique est negatif) }
Function FldVal(F, Src, Len : LongInt) : LongInt;
Var V, Sz : LongInt;
Begin
  Sz := Fl[F].Size;
  V := GetBits(Src, Len, Fl[F].Pos, Sz);
  If (Fl[F].Mn < 0) And (Sz < 32) Then
    If (V And (1 Shl (Sz - 1))) <> 0 Then V := V - (1 Shl Sz);
  FldVal := V;
End;

{ rapport HID recu (avec son identifiant s'il y en a) }
Procedure HidReport(D, Src, Len : LongInt; Var St : TStateArr);
Var I, F, Base, V, Bt, H, Tg : LongInt;
Begin
  If Dv[D].RepId > 0 Then
  Begin
    If (Len < 1) Or (RdB(Src) <> Dv[D].RepId) Then Exit;
    Src := Src + 1;
    Len := Len - 1;
  End;
  Base := D * MaxFld;
  Bt := 0;
  For I := 0 To Dv[D].NFld - 1 Do
  Begin
    F := Base + I;
    Tg := Fl[F].Tgt;
    If (Tg > T_BTN) And (Tg < T_DPAD) Then
    Begin
      If FldVal(F, Src, Len) <> 0 Then
      Begin
        V := Tg - T_BTN;
        If V <= 11 Then Bt := Bt Or (1 Shl (V - 1))
        Else If V <= 27 Then Bt := Bt Or (1 Shl (V + 4));
      End;
    End
    Else If Tg > T_DPAD Then
    Begin
      If FldVal(F, Src, Len) <> 0 Then Bt := Bt Or (1 Shl (Tg - T_DPAD));
    End;
  End;
  If Dv[D].SrcX >= 0 Then
  Begin
    F := Dv[D].SrcX;
    St[ST_LX] := AxisScale(FldVal(F, Src, Len), Fl[F].Mn, Fl[F].Mx);
  End;
  If Dv[D].SrcY >= 0 Then
  Begin
    F := Dv[D].SrcY;
    St[ST_LY] := NegAxis(AxisScale(FldVal(F, Src, Len), Fl[F].Mn, Fl[F].Mx));
  End;
  If Dv[D].SrcRX >= 0 Then
  Begin
    F := Dv[D].SrcRX;
    St[ST_RX] := AxisScale(FldVal(F, Src, Len), Fl[F].Mn, Fl[F].Mx);
  End;
  If Dv[D].SrcRY >= 0 Then
  Begin
    F := Dv[D].SrcRY;
    St[ST_RY] := NegAxis(AxisScale(FldVal(F, Src, Len), Fl[F].Mn, Fl[F].Mx));
  End;
  If Dv[D].SrcLT >= 0 Then
  Begin
    F := Dv[D].SrcLT;
    St[ST_LT] := TrigScale(FldVal(F, Src, Len), Fl[F].Mn, Fl[F].Mx);
  End;
  If Dv[D].SrcRT >= 0 Then
  Begin
    F := Dv[D].SrcRT;
    St[ST_RT] := TrigScale(FldVal(F, Src, Len), Fl[F].Mn, Fl[F].Mx);
  End;
  H := -1;
  If Dv[D].SrcHat >= 0 Then
  Begin
    F := Dv[D].SrcHat;
    V := FldVal(F, Src, Len);
    If (V >= Fl[F].Mn) And (V <= Fl[F].Mx) Then
    Begin
      I := Fl[F].Mx - Fl[F].Mn + 1;
      If I = 8 Then H := V - Fl[F].Mn
      Else If I = 4 Then H := (V - Fl[F].Mn) * 2
      Else If I > 0 Then H := ((V - Fl[F].Mn) * 8) Div I;
    End;
    Bt := Bt Or HatBits(H);
  End
  Else H := DpadHat(Bt);
  St[ST_HAT] := H;
  St[ST_BTN] := Bt;
End;

{ rapport recu d'un peripherique D (selon son genre) }
Procedure ParseReport(D, Src, Len : LongInt; Var St : TStateArr);
Begin
  Case Dv[D].Kind Of
    K_GIP : GipParse(D, Src, Len, St);
    K_X360 : X360Parse(D, Src, Len, St);
    K_HIDPAD, K_HIDTEST : HidReport(D, Src, Len, St);
  End;
End;

{ ==================================================================== }
{ PROTOCOLE : fin                                                       }
{ ==================================================================== }

{ ==================================================================== }
{ Controleurs, ports et manettes                                        }
{ ==================================================================== }

Type
  THost = Record
    Typ, PciA, Ven, Dvc, Bdf, Base, Op, NPorts, Irq, State : LongInt;
    Mem, Bit64, NCC, CtxSz, Slots, Db, Ir0, H0Dum : LongInt;
    CmdIdx, CmdCyc, EvIdx, EvCyc, CmdDone, CmdCC, CmdSlot : LongInt;
    EvR, NEv : LongInt;   { xHCI : anneau d'evenements (adresse, nombre de TRB) }
    Name : String[63];
  End;

  TPort = Record
    Conn, En, Speed, Dev, Pend, Tick, Comp, Fails : LongInt;
    Desc : String[63];
  End;

  TPad = Record
    Dev, Used, Vid, Pid, Host, Port : LongInt;
    St : TStateArr;
    Info : Array[0..511] Of Byte;
  End;

Const
  { zone d'un peripherique (alignee sur 1 Ko) }
  DM_CBUF = $0000;      { donnees des transferts de controle (1 Ko) }
  DM_IN = $0400;        { NSlot tampons d'entree de SlotSz octets }
  DM_OUT = $0800;       { tampon de sortie (64 octets) }
  DM_SETUP = $0880;     { paquet SETUP (8 octets) }
  DM_HC = $0900;        { structures propres au controleur }
  DM_OCTX = $1000;      { xHCI : contexte du peripherique (sortie) }
  DM_ICTX = $1800;      { xHCI : contexte d'entree }
  DM_SIZE = $2100;
  CBufSz = 1024;

  { erreurs des transferts }
  E_TIMEOUT = -1; E_STALL = -2; E_XACT = -3; E_NODEV = -4;

Var
  Hs : Array[0..MaxHost - 1] Of THost;
  NHost : LongInt;
  Ps : Array[0..MaxHost * MaxPort - 1] Of TPort;
  Pads : Array[0..MaxPad - 1] Of TPad;
  NPads : LongInt;
  OpenCnt, Busy, Opened, LastScan, BiosOwns : LongInt;
  Dummy0 : LongInt;
  TmpBuf : Array[0..1023] Of Byte;

Function KHeapAlloc(Heap, Flags, Size : LongInt) : LongInt; External 'DOSCALLS' Name 'HeapAlloc';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Procedure KSleep(Ms : LongInt); External 'DOSCALLS' Name 'Sleep';
Function KDiskCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function KGetEnv(PName, Buf, Size : LongInt) : LongInt; External 'DOSCALLS' Name 'GetEnvironmentVariableA';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';

{ ==================================================================== }
{ Utilitaires materiels                                                 }
{ ==================================================================== }

Procedure OutB(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

Procedure OutW(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,ax
  end;
End;

Procedure OutL(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,eax
  end;
End;

Function InB(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    xor eax,eax
    in al,dx
    mov R,eax
  end;
  InB := R;
End;

Function InW(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    xor eax,eax
    in ax,dx
    mov R,eax
  end;
  InW := R;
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

{ memoire et registres en memoire (32 bits) }
Function RdL(A : LongInt) : LongInt;
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrL(A, V : LongInt);
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure FillL(A, N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    WrL(A + K, 0);
    K := K + 4;
  End;
End;

Function PciRead(A, R : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (R And $FC));
  PciRead := InL($CFC);
End;

Procedure PciWrite(A, R, V : LongInt);
Begin
  OutL($CF8, A Or (R And $FC));
  OutL($CFC, V);
End;

Function Ticks : LongInt;
Begin
  Ticks := KGetTickCount;
End;

{ attente d'au moins Ms millisecondes (cede le processeur) }
Procedure WaitMs(Ms : LongInt);
Begin
  KSleep(Ms + 10);
End;

{ courte attente active (lectures du port 80h, environ 1 us chacune) }
Procedure WaitIo(N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do Dummy0 := InB($80);
End;

{ vrai quand le delai commence en T0 (ms) est depasse }
Function TimeOut(T0, Ms : LongInt) : Boolean;
Begin
  TimeOut := Ticks - T0 > Ms + 10;
End;

{ memoire des echanges : tas du noyau (adresse lineaire = physique) }
Function DmaAlloc(Size, Align : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := KHeapAlloc(2, 8, Size + Align);
  If A = 0 Then DmaAlloc := 0
  Else DmaAlloc := (A + Align - 1) And Not (Align - 1);
End;

{ grand tampon de controle (16 Ko, aligne sur une page, sans traverser de
  limite de 64 Ko) pris hors du tas par KrnTaskCtl 19 : sert a UsbCtl
  (descripteurs de configuration des cameras, requetes de classe). Quand
  CBufOvr <> 0, les transferts de controle l'utilisent a la place de la
  zone DM_CBUF du peripherique. }
Var BigBuf, CBufOvr : LongInt;

Function CBuf(D : LongInt) : LongInt;
Begin
  If CBufOvr <> 0 Then CBuf := CBufOvr Else CBuf := Dv[D].Mem + DM_CBUF;
End;

Function BigBufGet : LongInt;
Var A : LongInt;
Begin
  If BigBuf = 0 Then
  Begin
    A := KTaskCtl(19, 32768, 0, 0);
    If A <> 0 Then
    Begin
      A := (A + $FFF) And Not $FFF;
      If (A And $FFFF) > $C000 Then A := (A + $FFFF) And Not $FFFF;
      BigBuf := A;
    End;
  End;
  BigBufGet := BigBuf;
End;

{ flux isochrones et en bloc (cameras USB, pour CAMERA.DLL) : un bloc de
  memoire permanent par flux (KrnTaskCtl 19), aligne sur 64 Ko :
    +0       suivi des TD xHCI (16 octets par TD : fait, code, reste)
    +4000h   descripteurs (iTD EHCI, QH et qTD EHCI, anneau de TRB xHCI)
    +10000h  donnees (1,5 Mo) }
Const
  MaxStr = 4;           { 2 pour une camera, 3 pour le syntoniseur TV }
  NBulkO = 16;          { flux en bloc en sortie : qTD (EHCI, 2 servent) ou TRB (xHCI) }
  STR_BLK = $210000;
  STR_DESC = $4000;
  STR_DATA = $10000;
  STR_DSZ = $180000;
  NIso = 64;            { EHCI : iTD (une par trame, 64 ms de reserve) }
  ITDSZ = 128;          { place d'une iTD }
  ISZ = $6000;          { donnees d'une iTD (8 x 3072 au plus) }
  NBulkE = 32;          { EHCI : qTD de la file en bloc }
  NBulkX = 64;          { xHCI : TRB normaux en bloc }
  BulkSz = 16384;       { taille d'une qTD ou d'un TRB normal }
  E_NOTSUP = -5; E_GONE = -6; E_NOMEM = -7; E_BADARG = -8; E_BUSY = -9;

Type
  TStream = Record
    Used : LongInt;     { 0 libre, 1 ouvert, 2 peripherique debranche }
    Dev, Gen, Typ, Ep, Dci, Mps, Mult, Burst, PktSz, IvUf, XSz : LongInt;
    Blk, Desc, Data, NT, SlotSz, Qh : LongInt;
    Last, Head, RIdx, RCyc, Kick, GapPend : LongInt;
    Pkts, Bytes, Errs, Lost, Shorts, Gaps, Reads, Resets : LongInt;
  End;

Var
  Sx : Array[0..MaxStr - 1] Of TStream;
  GenCtr : LongInt;

{ points d'interruption generiques (adaptateurs Bluetooth : evenements HCI) :
  IntOn[D] = numero de file + 1 quand la lecture est ouverte ; IntGen[D] =
  numero de branchement pour lequel le point a ete mis en service (-1 :
  jamais) ; IntBInt[D] = bInterval du descripteur. Une file de 4 Ko par
  peripherique ouvert. }
Const
  MaxIntQ = 2;
  IntQSz = 4096;
Var
  IntOn, IntGen, IntBInt : Array[0..MaxDev - 1] Of LongInt;
  IqDev, IqHead, IqCnt, IqLost : Array[0..MaxIntQ - 1] Of LongInt;
  IqBuf : Array[0..MaxIntQ - 1, 0..IntQSz - 1] Of Byte;

Procedure PutStr(A : LongInt; S : String; Max : LongInt);
Var K : LongInt;
Begin
  If Length(S) > Max - 1 Then S := Copy(S, 1, Max - 1);
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function HexN(V, N : LongInt) : String;
Var S : String; K, D : LongInt;
Begin
  S := '';
  For K := N - 1 DownTo 0 Do
  Begin
    D := (V Shr (K * 4)) And 15;
    If D < 10 Then S := S + Chr(48 + D) Else S := S + Chr(55 + D);
  End;
  HexN := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function PI(H, P : LongInt) : LongInt;
Begin
  PI := H * MaxPort + P;
End;

{ ==================================================================== }
{ UHCI (ports d'E/S)                                                    }
{ ==================================================================== }
{ zone du controleur : liste de trames (4 Ko), QH tete des interruptions
  (+1000h), QH de controle (+1010h), TD du controle (+1020h, 136 x 16) }

Const
  U_IQH = $1000; U_CQH = $1010; U_CTD = $1020; U_NTD = 136; U_SIZE = $18A0;
  U_ERR = $760000;      { bloque, tampon, babillage, CRC/delai, bourrage }

Function UhciInit(H : LongInt) : Boolean;
Var B, K, V, T0 : LongInt;
Begin
  UhciInit := False;
  B := Hs[H].Base;
  { SMI du BIOS coupees (LEGSUP, C0h) : emulation du clavier arretee }
  V := PciRead(Hs[H].PciA, $C0);
  PciWrite(Hs[H].PciA, $C0, (V And $FFFF0000) Or $8F00);
  OutW(B + 4, 0);
  OutW(B, 4);                          { GRESET }
  WaitMs(50);
  OutW(B, 0);
  WaitMs(10);
  OutW(B, 2);                          { HCRESET }
  T0 := Ticks;
  While ((InW(B) And 2) <> 0) And Not TimeOut(T0, 100) Do;
  If (InW(B) And 2) <> 0 Then Exit;
  OutW(B + 4, 0);
  OutW(B + 2, $3F);
  If Hs[H].Mem = 0 Then Hs[H].Mem := DmaAlloc(U_SIZE, 4096);
  If Hs[H].Mem = 0 Then Exit;
  FillL(Hs[H].Mem, U_SIZE);
  WrL(Hs[H].Mem + U_IQH, (Hs[H].Mem + U_CQH) Or 2);
  WrL(Hs[H].Mem + U_IQH + 4, 1);
  WrL(Hs[H].Mem + U_CQH, 1);
  WrL(Hs[H].Mem + U_CQH + 4, 1);
  For K := 0 To 1023 Do WrL(Hs[H].Mem + K * 4, (Hs[H].Mem + U_IQH) Or 2);
  OutL(B + 8, Hs[H].Mem);
  OutW(B + 6, 0);
  OutB(B + $0C, $40);
  OutW(B, $C1);                        { RS, CF, MAXP 64 }
  { ports : le bit 7 se lit a 1 }
  Hs[H].NPorts := 0;
  For K := 0 To 7 Do
  Begin
    V := InW(B + $10 + K * 2);
    If (V = $FFFF) Or ((V And $80) = 0) Then Break;
    Inc(Hs[H].NPorts);
  End;
  UhciInit := True;
End;

{ etat normalise d'un port : 1 branche, 2 actif, 4 changement, vitesse
  en bits 8 a 11 }
Function UhciPortStat(H, P : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  V := InW(Hs[H].Base + $10 + P * 2);
  R := 0;
  If (V And 1) <> 0 Then R := R Or 1;
  If (V And 4) <> 0 Then R := R Or 2;
  If (V And 2) <> 0 Then R := R Or 4;
  If (V And $100) <> 0 Then R := R Or (0 Shl 8) Else R := R Or (1 Shl 8);
  UhciPortStat := R;
End;

Procedure UhciPortClear(H, P : LongInt);
Var A, V : LongInt;
Begin
  A := Hs[H].Base + $10 + P * 2;
  V := InW(A);
  OutW(A, (V And $1244) Or $0A);
End;

Function UhciPortReset(H, P : LongInt) : LongInt;
Var A, V, T0 : LongInt;
Begin
  UhciPortReset := -1;
  A := Hs[H].Base + $10 + P * 2;
  V := InW(A);
  OutW(A, (V And $1244) Or $200);
  WaitMs(50);
  OutW(A, InW(A) And $1044);
  WaitIo(20);
  T0 := Ticks;
  Repeat
    V := InW(A);
    OutW(A, (V And $1044) Or $0E);   { PE, effacer CSC et PEC }
    WaitIo(100);
  Until ((InW(A) And 4) <> 0) Or TimeOut(T0, 100);
  V := InW(A);
  If ((V And 4) = 0) Or ((V And 1) = 0) Then Exit;
  If (V And $100) <> 0 Then UhciPortReset := 0 Else UhciPortReset := 1;
End;

Procedure UhciPortOff(H, P : LongInt);
Var A : LongInt;
Begin
  A := Hs[H].Base + $10 + P * 2;
  OutW(A, InW(A) And $1240);
End;

{ mot de controle et jeton d'un TD }
Function UCtl(D : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := (3 Shl 27) Or $800000;
  If Dv[D].Speed = 0 Then V := V Or (1 Shl 26);
  UCtl := V;
End;

Function UTok(D, Pid, Ep, Tog, Len : LongInt) : LongInt;
Var L : LongInt;
Begin
  If Len <= 0 Then L := $7FF Else L := Len - 1;
  UTok := (L Shl 21) Or (Tog Shl 19) Or ((Ep And 15) Shl 15) Or ((Dv[D].Addr And 127) Shl 8) Or Pid;
End;

Function UhciCtl(D, Len : LongInt; DirIn : Boolean) : LongInt;
Var
  H, T, N, K, J, Rem, L, Tog, Buf, St, Act, Pid, First, Stat, T0, Q, ShortAt : LongInt;
Begin
  H := Dv[D].Host;
  T := Hs[H].Mem + U_CTD;
  Q := Hs[H].Mem + U_CQH;
  N := 0;
  { SETUP }
  WrL(T, 1); WrL(T + 4, UCtl(D)); WrL(T + 8, UTok(D, $2D, 0, 0, 8)); WrL(T + 12, Dv[D].Mem + DM_SETUP);
  N := 1;
  Rem := Len; Buf := CBuf(D); Tog := 1;
  If DirIn Then Pid := $69 Else Pid := $E1;
  While (Rem > 0) And (N < U_NTD - 1) Do
  Begin
    L := Rem;
    If L > Dv[D].Mps0 Then L := Dv[D].Mps0;
    WrL(T + N * 16, 1);
    If DirIn Then WrL(T + N * 16 + 4, UCtl(D) Or (1 Shl 29)) Else WrL(T + N * 16 + 4, UCtl(D));
    WrL(T + N * 16 + 8, UTok(D, Pid, 0, Tog, L));
    WrL(T + N * 16 + 12, Buf);
    Buf := Buf + L; Rem := Rem - L; Tog := 1 - Tog;
    Inc(N);
  End;
  { STATUS }
  If DirIn And (Len > 0) Then Pid := $E1 Else Pid := $69;
  Stat := N;
  WrL(T + N * 16, 1); WrL(T + N * 16 + 4, UCtl(D)); WrL(T + N * 16 + 8, UTok(D, Pid, 0, 1, 0)); WrL(T + N * 16 + 12, 0);
  Inc(N);
  For K := 0 To N - 2 Do WrL(T + K * 16, (T + (K + 1) * 16) Or 4);
  WrL(Q + 4, T);
  ShortAt := -1;
  T0 := Ticks;
  UhciCtl := E_TIMEOUT;
  Repeat
    First := -1;
    For K := 0 To N - 1 Do
    Begin
      St := RdL(T + K * 16 + 4);
      If (St And U_ERR) <> 0 Then
      Begin
        WrL(Q + 4, 1);
        { STALL seul : refus du peripherique ; avec CRC, babillage... :
          erreur de transmission }
        If ((St And $400000) <> 0) And ((St And $360000) = 0) Then UhciCtl := E_STALL
        Else UhciCtl := E_XACT;
        Exit;
      End;
      If (St And $800000) <> 0 Then
      Begin
        If First < 0 Then First := K;
      End
      Else If (K > 0) And (K < Stat) And DirIn And (ShortAt < 0) And (First < 0) Then
      Begin
        Act := (St + 1) And $7FF;
        L := ((RdL(T + K * 16 + 8) Shr 21) + 1) And $7FF;
        If Act < L Then
        Begin
          { paquet court : passer a l'etape d'etat, abandonner le reste }
          ShortAt := K;
          WrL(Q + 4, T + Stat * 16);
          For J := K + 1 To Stat - 1 Do WrL(T + J * 16 + 4, RdL(T + J * 16 + 4) And Not $800000);
        End;
      End;
    End;
    If First < 0 Then Break;
  Until TimeOut(T0, 1000);
  If First >= 0 Then
  Begin
    WrL(Q + 4, 1);
    Exit;
  End;
  Act := 0;
  If ShortAt > 0 Then J := ShortAt Else J := Stat - 1;
  For K := 1 To J Do
  Begin
    St := RdL(T + K * 16 + 4);
    Act := Act + ((St + 1) And $7FF);
  End;
  WrL(Q + 4, 1);
  UhciCtl := Act;
End;

{ canaux d'interruption : QH d'entree (+900h), de sortie (+910h), TD
  d'entree (+920h + 16 x i), TD de sortie (+980h) }
Procedure UhciPipeSetup(D : LongInt);
Var H, IQ, OQ, M : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  IQ := M + DM_HC; OQ := M + DM_HC + $10;
  WrL(IQ + 4, 1); WrL(OQ + 4, 1);
  If Dv[D].Linked = 0 Then
  Begin
    WrL(IQ, (OQ Or 2));
    WrL(OQ, RdL(Hs[H].Mem + U_IQH));
    WrL(Hs[H].Mem + U_IQH, IQ Or 2);
    Dv[D].Linked := 1;
  End;
  Dv[D].InHead := 0; Dv[D].InCnt := 0; Dv[D].TogIn := 0; Dv[D].TogOut := 0;
End;

Procedure UhciArm(D : LongInt);
Var S, T, M, IQ, Pv : LongInt;
Begin
  M := Dv[D].Mem; IQ := M + DM_HC;
  S := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
  T := M + DM_HC + $20 + S * 16;
  WrL(T, 1);
  WrL(T + 4, UCtl(D));
  WrL(T + 8, UTok(D, $69, Dv[D].EpIn, Dv[D].TogIn, Dv[D].InLen));
  WrL(T + 12, M + DM_IN + S * SlotSz);
  Dv[D].TogIn := 1 - Dv[D].TogIn;
  If Dv[D].InCnt > 0 Then
  Begin
    Pv := M + DM_HC + $20 + ((S + NSlot - 1) Mod NSlot) * 16;
    WrL(Pv, T);
  End;
  Inc(Dv[D].InCnt);
  If (RdL(IQ + 4) And 1) <> 0 Then
    WrL(IQ + 4, M + DM_HC + $20 + Dv[D].InHead * 16);
End;

{ rend la longueur du plus ancien tampon rempli (-1 rien, < -1 erreur) }
Function UhciCheck(D : LongInt) : LongInt;
Var S, T, St, M, IQ : LongInt;
Begin
  UhciCheck := -1;
  If Dv[D].InCnt = 0 Then Exit;
  M := Dv[D].Mem; IQ := M + DM_HC;
  S := Dv[D].InHead;
  T := M + DM_HC + $20 + S * 16;
  St := RdL(T + 4);
  If (St And $800000) <> 0 Then
  Begin
    { QH arrete par la course decrite plus haut : relancer }
    If (RdL(IQ + 4) And 1) <> 0 Then WrL(IQ + 4, T);
    Exit;
  End;
  Dv[D].InHead := (S + 1) Mod NSlot;
  Dec(Dv[D].InCnt);
  If (St And U_ERR) <> 0 Then
  Begin
    WrL(IQ + 4, 1);
    Dv[D].InCnt := 0;
    UhciCheck := E_XACT;
    Exit;
  End;
  UhciCheck := (St + 1) And $7FF;
End;

Function UhciOut(D, Len : LongInt) : LongInt;
Var T, M, OQ, St, T0 : LongInt;
Begin
  M := Dv[D].Mem; OQ := M + DM_HC + $10;
  T := M + DM_HC + $80;
  WrL(T, 1);
  WrL(T + 4, UCtl(D));
  WrL(T + 8, UTok(D, $E1, Dv[D].EpOut, Dv[D].TogOut, Len));
  WrL(T + 12, M + DM_OUT);
  WrL(OQ + 4, T);
  T0 := Ticks;
  Repeat
    St := RdL(T + 4);
  Until ((St And $800000) = 0) Or TimeOut(T0, 100);
  WrL(OQ + 4, 1);
  If (St And $800000) <> 0 Then UhciOut := E_TIMEOUT
  Else If (St And U_ERR) <> 0 Then UhciOut := E_XACT
  Else
  Begin
    Dv[D].TogOut := 1 - Dv[D].TogOut;
    UhciOut := Len;
  End;
End;

Procedure UhciDevStop(D : LongInt);
Begin
  If Dv[D].Linked <> 0 Then
  Begin
    WrL(Dv[D].Mem + DM_HC + 4, 1);
    WrL(Dv[D].Mem + DM_HC + $14, 1);
  End;
  Dv[D].InCnt := 0;
End;

{ ==================================================================== }
{ OHCI (registres en memoire)                                           }
{ ==================================================================== }
{ zone du controleur : HCCA (256 octets), ED de controle (+100h), ED tete
  des interruptions (+110h, saute), TD du controle (+120h a +150h) }

Const
  O_CED = $100; O_IED = $110; O_CTD = $120; O_SIZE = $200;

Function OR32(H, R : LongInt) : LongInt;
Begin
  OR32 := RdL(Hs[H].Base + R);
End;

Procedure OW32(H, R, V : LongInt);
Begin
  WrL(Hs[H].Base + R, V);
End;

{ attendre un debut de trame (SOF) : l'ED saute n'est plus lu }
Procedure OhciSof(H : LongInt);
Var T0 : LongInt;
Begin
  OW32(H, $0C, 4);
  T0 := Ticks;
  While ((OR32(H, $0C) And 4) = 0) And Not TimeOut(T0, 5) Do;
End;

Function OhciInit(H : LongInt) : Boolean;
Var Ctl, Fi, T0, K, RhA, N : LongInt;
Begin
  OhciInit := False;
  If Hs[H].Mem = 0 Then Hs[H].Mem := DmaAlloc(O_SIZE, 256);
  If Hs[H].Mem = 0 Then Exit;
  FillL(Hs[H].Mem, O_SIZE);
  Ctl := OR32(H, 4);
  If (Ctl And $100) <> 0 Then
  Begin
    { InterruptRouting : le BIOS (SMM) a la main -> OwnershipChangeRequest }
    OW32(H, 8, 8);
    T0 := Ticks;
    While ((OR32(H, 4) And $100) <> 0) And Not TimeOut(T0, 1000) Do KSleep(1);
    If (OR32(H, 4) And $100) <> 0 Then OW32(H, 4, OR32(H, 4) And Not $100);
  End;
  OW32(H, $14, $C000007F);             { interruptions coupees }
  Fi := OR32(H, $34) And $3FFF;
  If (Fi < $2000) Or (Fi > $3000) Then Fi := $2EDF;
  OW32(H, 4, 0);                       { UsbReset }
  WaitMs(50);
  OW32(H, 8, 1);                       { HostControllerReset }
  K := 0;
  While ((OR32(H, 8) And 1) <> 0) And (K < 100000) Do Inc(K);
  If (OR32(H, 8) And 1) <> 0 Then Exit;
  { moins de 2 ms pour passer a l'etat operationnel }
  OW32(H, $18, Hs[H].Mem);
  OW32(H, $20, Hs[H].Mem + O_CED);
  OW32(H, $24, 0);
  OW32(H, $28, 0);
  OW32(H, $2C, 0);
  OW32(H, $34, ((((OR32(H, $34) And $80000000) Xor $80000000)) Or ((((Fi - 210) * 6) Div 7) Shl 16) Or Fi));
  OW32(H, $40, (Fi * 9) Div 10);
  OW32(H, $44, $628);
  { ED : controle (saute tant qu'il ne sert pas), tete des interruptions }
  WrL(Hs[H].Mem + O_CED, 1 Shl 14);
  WrL(Hs[H].Mem + O_IED, 1 Shl 14);
  For K := 0 To 31 Do WrL(Hs[H].Mem + K * 4, Hs[H].Mem + O_IED);
  OW32(H, $0C, $7F);
  OW32(H, 4, $80 Or 3 Or 4 Or $10);    { operationnel, CBSR 4:1, PLE, CLE }
  WaitIo(100);
  RhA := OR32(H, $48);
  N := RhA And $FF;
  If N > MaxPort Then N := MaxPort;
  Hs[H].NPorts := N;
  { alimentation : globale et par port }
  OW32(H, $50, $10000);
  For K := 0 To N - 1 Do OW32(H, $54 + K * 4, $100);
  OhciInit := True;
End;

Function OhciPortStat(H, P : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  V := OR32(H, $54 + P * 4);
  R := 0;
  If (V And 1) <> 0 Then R := R Or 1;
  If (V And 2) <> 0 Then R := R Or 2;
  If (V And $10000) <> 0 Then R := R Or 4;
  If (V And $200) <> 0 Then R := R Or (0 Shl 8) Else R := R Or (1 Shl 8);
  OhciPortStat := R;
End;

Procedure OhciPortClear(H, P : LongInt);
Begin
  OW32(H, $54 + P * 4, $1F0000);
End;

Function OhciPortReset(H, P : LongInt) : LongInt;
Var V, T0 : LongInt;
Begin
  OhciPortReset := -1;
  OW32(H, $54 + P * 4, $10);
  T0 := Ticks;
  While ((OR32(H, $54 + P * 4) And $100000) = 0) And Not TimeOut(T0, 200) Do;
  OW32(H, $54 + P * 4, $100000);
  WaitMs(10);
  V := OR32(H, $54 + P * 4);
  If ((V And 1) = 0) Or ((V And 2) = 0) Then Exit;
  If (V And $200) <> 0 Then OhciPortReset := 0 Else OhciPortReset := 1;
End;

Procedure OhciPortOff(H, P : LongInt);
Begin
  OW32(H, $54 + P * 4, 1);
End;

{ mot 0 d'un ED : adresse, point d'acces, direction (0 TD, 1 OUT, 2 IN),
  basse vitesse, saute, taille de paquet }
Function OEd(D, Ep, Dir, Mps, Skip : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := (Dv[D].Addr And 127) Or ((Ep And 15) Shl 7) Or (Dir Shl 11) Or (Skip Shl 14) Or ((Mps And $7FF) Shl 16);
  If Dv[D].Speed = 0 Then V := V Or (1 Shl 13);
  OEd := V;
End;

{ TD general : DP 0 SETUP, 1 OUT, 2 IN ; Tog 0 (de l'ED), 2 DATA0, 3 DATA1 }
Procedure OTd(T, Dp, Tog, Buf, Len, Next : LongInt);
Begin
  WrL(T, (1 Shl 18) Or (Dp Shl 19) Or (7 Shl 21) Or (Tog Shl 24) Or ($F Shl 28));
  If Len > 0 Then
  Begin
    WrL(T + 4, Buf);
    WrL(T + 12, Buf + Len - 1);
  End
  Else
  Begin
    WrL(T + 4, 0);
    WrL(T + 12, 0);
  End;
  WrL(T + 8, Next);
End;

Function OhciCtl(D, Len : LongInt; DirIn : Boolean) : LongInt;
Var H, Ed, T0, T1, T2, T3, Hd, Tm, Cbp, Cc, K, Buf : LongInt;
Begin
  H := Dv[D].Host;
  Ed := Hs[H].Mem + O_CED;
  T0 := Hs[H].Mem + O_CTD; T1 := T0 + 16; T2 := T0 + 32; T3 := T0 + 48;
  Buf := CBuf(D);
  WrL(Ed, RdL(Ed) Or (1 Shl 14));
  OhciSof(H);
  WrL(Ed, OEd(D, 0, 0, Dv[D].Mps0, 1));
  If Len > 0 Then OTd(T0, 0, 2, Dv[D].Mem + DM_SETUP, 8, T1)
  Else OTd(T0, 0, 2, Dv[D].Mem + DM_SETUP, 8, T2);
  If Len > 0 Then
  Begin
    If DirIn Then OTd(T1, 2, 3, Buf, Len, T2) Else OTd(T1, 1, 3, Buf, Len, T2);
  End;
  If DirIn And (Len > 0) Then OTd(T2, 1, 3, 0, 0, T3) Else OTd(T2, 2, 3, 0, 0, T3);
  FillL(T3, 16);
  WrL(Ed + 4, T3);
  WrL(Ed + 8, T0);
  WrL(Ed, OEd(D, 0, 0, Dv[D].Mps0, 0));
  OW32(H, 8, 2);                       { ControlListFilled }
  Tm := Ticks;
  Repeat
    Hd := RdL(Ed + 8);
  Until ((Hd And $FFFFFFF0) = T3) Or ((Hd And 1) <> 0) Or TimeOut(Tm, 1000);
  WrL(Ed, RdL(Ed) Or (1 Shl 14));
  OW32(H, $0C, 2);
  If (Hd And 1) <> 0 Then
  Begin
    { arrete : code d'etat du TD fautif }
    OhciCtl := E_XACT;
    For K := 0 To 2 Do
    Begin
      Cc := (RdL(T0 + K * 16) Shr 28) And 15;
      If Cc = 4 Then OhciCtl := E_STALL;
    End;
    WrL(Ed + 8, T3);
    Exit;
  End;
  If (Hd And $FFFFFFF0) <> T3 Then
  Begin
    OhciSof(H);
    WrL(Ed + 8, T3);
    OhciCtl := E_TIMEOUT;
    Exit;
  End;
  If Len > 0 Then
  Begin
    Cbp := RdL(T1 + 4);
    If Cbp = 0 Then OhciCtl := Len Else OhciCtl := Cbp - Buf;
  End
  Else OhciCtl := 0;
End;

{ canaux d'interruption : ED d'entree (+900h) et de sortie (+910h), TD
  d'entree (+920h + 16 x i, file avec TD factice en queue), TD de sortie
  (+970h et +980h) }
Procedure OhciPipeSetup(D : LongInt);
Var H, M, IE, OE : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  IE := M + DM_HC; OE := M + DM_HC + $10;
  If Dv[D].Linked <> 0 Then
  Begin
    WrL(IE, RdL(IE) Or (1 Shl 14));
    WrL(OE, RdL(OE) Or (1 Shl 14));
    OhciSof(H);
  End;
  FillL(M + DM_HC + $20, NSlot * 16 + 32);
  WrL(IE, OEd(D, Dv[D].EpIn, 2, Dv[D].MpsIn, 1));
  WrL(IE + 4, M + DM_HC + $20);
  WrL(IE + 8, M + DM_HC + $20);
  WrL(OE, OEd(D, Dv[D].EpOut, 1, Dv[D].MpsOut, 1));
  WrL(OE + 4, M + DM_HC + $70);
  WrL(OE + 8, M + DM_HC + $70);
  If Dv[D].Linked = 0 Then
  Begin
    WrL(OE + 12, RdL(Hs[H].Mem + O_IED + 12));
    WrL(IE + 12, OE);
    WrL(Hs[H].Mem + O_IED + 12, IE);
    Dv[D].Linked := 1;
  End;
  Dv[D].InHead := 0; Dv[D].InCnt := 0; Dv[D].OutDum := 0;
  If Dv[D].EpIn <> 0 Then WrL(IE, RdL(IE) And Not (1 Shl 14));
  If Dv[D].EpOut <> 0 Then WrL(OE, RdL(OE) And Not (1 Shl 14));
End;

Procedure OhciArm(D : LongInt);
Var S, N, M, T, Tn : LongInt;
Begin
  M := Dv[D].Mem;
  S := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
  N := (S + 1) Mod NSlot;
  T := M + DM_HC + $20 + S * 16;
  Tn := M + DM_HC + $20 + N * 16;
  FillL(Tn, 16);
  OTd(T, 2, 0, M + DM_IN + S * SlotSz, Dv[D].InLen, Tn);
  WrL(M + DM_HC + 4, Tn);              { nouvelle queue }
  Inc(Dv[D].InCnt);
End;

Function OhciCheck(D : LongInt) : LongInt;
Var S, T, M, Cc, Cbp, IE : LongInt;
Begin
  OhciCheck := -1;
  If Dv[D].InCnt = 0 Then Exit;
  M := Dv[D].Mem; IE := M + DM_HC;
  S := Dv[D].InHead;
  T := M + DM_HC + $20 + S * 16;
  Cc := (RdL(T) Shr 28) And 15;
  If Cc >= 14 Then
  Begin
    If (RdL(IE + 8) And 1) <> 0 Then
    Begin
      { ED arrete sans que ce TD soit retire : tout relancer }
      WrL(IE, RdL(IE) Or (1 Shl 14));
      OhciSof(Dv[D].Host);
      WrL(IE + 8, RdL(IE + 4));
      Dv[D].InHead := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
      Dv[D].InCnt := 0;
      WrL(IE, RdL(IE) And Not (1 Shl 14));
      OhciCheck := E_XACT;
    End;
    Exit;
  End;
  Dv[D].InHead := (S + 1) Mod NSlot;
  Dec(Dv[D].InCnt);
  If (Cc <> 0) And (Cc <> 9) Then
  Begin
    WrL(IE, RdL(IE) Or (1 Shl 14));
    OhciSof(Dv[D].Host);
    WrL(IE + 8, RdL(IE + 4));
    Dv[D].InHead := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
    Dv[D].InCnt := 0;
    WrL(IE, RdL(IE) And Not (1 Shl 14));
    OhciCheck := E_XACT;
    Exit;
  End;
  Cbp := RdL(T + 4);
  If Cbp = 0 Then OhciCheck := Dv[D].InLen
  Else OhciCheck := Cbp - (M + DM_IN + S * SlotSz);
End;

Function OhciOut(D, Len : LongInt) : LongInt;
Var M, OE, T, Tn, Cc, T0 : LongInt;
Begin
  M := Dv[D].Mem; OE := M + DM_HC + $10;
  T := M + DM_HC + $70 + Dv[D].OutDum * 16;
  Tn := M + DM_HC + $70 + (1 - Dv[D].OutDum) * 16;
  FillL(Tn, 16);
  OTd(T, 1, 0, M + DM_OUT, Len, Tn);
  WrL(OE + 4, Tn);
  Dv[D].OutDum := 1 - Dv[D].OutDum;
  T0 := Ticks;
  Repeat
    Cc := (RdL(T) Shr 28) And 15;
  Until (Cc < 14) Or ((RdL(OE + 8) And 1) <> 0) Or TimeOut(T0, 100);
  If Cc = 0 Then
  Begin
    OhciOut := Len;
    Exit;
  End;
  { erreur ou delai : vider la file }
  WrL(OE, RdL(OE) Or (1 Shl 14));
  OhciSof(Dv[D].Host);
  WrL(OE + 8, Tn);
  WrL(OE, RdL(OE) And Not (1 Shl 14));
  If Cc >= 14 Then OhciOut := E_TIMEOUT Else OhciOut := E_XACT;
End;

Procedure OhciDevStop(D : LongInt);
Var M : LongInt;
Begin
  M := Dv[D].Mem;
  If Dv[D].Linked <> 0 Then
  Begin
    WrL(M + DM_HC, RdL(M + DM_HC) Or (1 Shl 14));
    WrL(M + DM_HC + $10, RdL(M + DM_HC + $10) Or (1 Shl 14));
  End;
  Dv[D].InCnt := 0;
End;

{ ==================================================================== }
{ EHCI (registres en memoire, haute vitesse)                            }
{ ==================================================================== }
{ zone du controleur : liste periodique (1024 x 4), QH adresse 0 = tete
  de la file asynchrone (+1000h), QH tete periodique (+1060h, arrete),
  qTD du QH adresse 0 (+1100h, 8 x 64). Zone d'un peripherique : QH de
  controle (+900h), d'entree (+960h), de sortie (+9C0h) ; qTD : controle
  +A40h (8), entree +C40h (5), sortie +D80h (2). }

Const
  E_A0Q = $1000; E_IHQ = $1060; E_A0T = $1100; E_SIZE = $1300;
  EQ_CTL = $000; EQ_IN = $060; EQ_OUT = $0C0; ET_CTL = $140; ET_IN = $340; ET_OUT = $480;

Function ER32(H, R : LongInt) : LongInt;
Begin
  ER32 := RdL(Hs[H].Op + R);
End;

Procedure EW32(H, R, V : LongInt);
Begin
  WrL(Hs[H].Op + R, V);
End;

{ QH : adresse, point d'acces, taille, tete (H), basculement par qTD
  (DTC), masque S, premier qTD (factice) }
Procedure EQhInit(Q, Addr, Ep, Mps, Hd, Dtc, SMask, Td : LongInt);
Begin
  FillL(Q, 96);
  WrL(Q, 1);
  WrL(Q + 4, (Addr And 127) Or ((Ep And 15) Shl 8) Or (2 Shl 12) Or (Dtc Shl 14) Or (Hd Shl 15) Or ((Mps And $7FF) Shl 16));
  WrL(Q + 8, SMask Or (1 Shl 30));
  WrL(Q + 16, Td);
  WrL(Q + 20, 1);
  WrL(Q + 24, 0);
  { qTD factice }
  FillL(Td, 64);
  WrL(Td, 1); WrL(Td + 4, 1); WrL(Td + 8, $40);
End;

{ qTD : suivant, suivant alternatif, PID (0 OUT, 1 IN, 2 SETUP), bascule,
  tampon, longueur ; Act : actif tout de suite }
Procedure ETd(T, Next, Alt, Pid, Tog, Buf, Len : LongInt; Act : Boolean);
Var K, V : LongInt;
Begin
  WrL(T, Next);
  WrL(T + 4, Alt);
  WrL(T + 12, Buf);
  For K := 1 To 4 Do WrL(T + 12 + K * 4, (Buf And Not $FFF) + K * $1000);
  For K := 0 To 4 Do WrL(T + 32 + K * 4, 0);
  V := (Len Shl 16) Or (3 Shl 10) Or (Pid Shl 8) Or (Tog Shl 31);
  If Act Then V := V Or $80;
  WrL(T + 8, V);
End;

Function EhciInit(H : LongInt) : Boolean;
Var B, CapL, Hcs, Hcc, Eecp, V, T0, K, A, Q : LongInt;
Begin
  EhciInit := False;
  B := Hs[H].Base;
  A := Hs[H].PciA;
  CapL := RdL(B) And $FF;
  Hs[H].Op := B + CapL;
  Hcs := RdL(B + 4);
  Hs[H].NPorts := Hcs And 15;
  Hs[H].NCC := (Hcs Shr 12) And 15;
  Hcc := RdL(B + 8);
  Hs[H].Bit64 := Hcc And 1;
  Eecp := (Hcc Shr 8) And $FF;
  { USBLEGSUP : le systeme demande le controleur, le BIOS le rend }
  K := 0;
  While (Eecp >= $40) And (K < 8) Do
  Begin
    V := PciRead(A, Eecp);
    If (V And $FF) = 1 Then
    Begin
      If (V And $10000) <> 0 Then
      Begin
        PciWrite(A, Eecp, V Or $1000000);
        T0 := Ticks;
        While ((PciRead(A, Eecp) And $10000) <> 0) And Not TimeOut(T0, 1000) Do KSleep(1);
        If (PciRead(A, Eecp) And $10000) <> 0 Then
          PciWrite(A, Eecp, (PciRead(A, Eecp) And Not $10000) Or $1000000);
      End
      Else PciWrite(A, Eecp, V Or $1000000);
      { USBLEGCTLSTS : SMI coupees, etats effaces }
      PciWrite(A, Eecp + 4, $E0000000);
    End;
    Eecp := (V Shr 8) And $FF;
    Inc(K);
  End;
  { arret puis remise a zero }
  EW32(H, 0, ER32(H, 0) And Not 1);
  T0 := Ticks;
  While ((ER32(H, 4) And $1000) = 0) And Not TimeOut(T0, 50) Do;
  EW32(H, 0, 2);
  T0 := Ticks;
  While ((ER32(H, 0) And 2) <> 0) And Not TimeOut(T0, 500) Do;
  If (ER32(H, 0) And 2) <> 0 Then Exit;
  EW32(H, 8, 0);
  If Hs[H].Bit64 <> 0 Then EW32(H, $10, 0);
  If Hs[H].Mem = 0 Then Hs[H].Mem := DmaAlloc(E_SIZE, 4096);
  If Hs[H].Mem = 0 Then Exit;
  FillL(Hs[H].Mem, E_SIZE);
  Q := Hs[H].Mem + E_A0Q;
  EQhInit(Q, 0, 0, 64, 1, 1, 0, Hs[H].Mem + E_A0T);
  WrL(Q, Q Or 2);                      { file asynchrone : boucle sur elle-meme }
  Hs[H].H0Dum := 0;
  EQhInit(Hs[H].Mem + E_IHQ, 0, 0, 64, 0, 0, 0, Hs[H].Mem + E_IHQ + $60);
  { QH tete periodique : arrete, jamais execute }
  WrL(Hs[H].Mem + E_IHQ + 8, 1 Or (1 Shl 30));
  WrL(Hs[H].Mem + E_IHQ + 16, 1);
  WrL(Hs[H].Mem + E_IHQ + 24, $40);
  For K := 0 To 1023 Do WrL(Hs[H].Mem + K * 4, (Hs[H].Mem + E_IHQ) Or 2);
  EW32(H, $14, Hs[H].Mem);
  EW32(H, $18, Q);
  EW32(H, $0C, 0);
  EW32(H, 0, $00080031);               { ITC 8, ASE, PSE, RS }
  T0 := Ticks;
  While ((ER32(H, 4) And $1000) <> 0) And Not TimeOut(T0, 50) Do;
  EW32(H, $40, 1);                     { CONFIGFLAG : ports a l'EHCI }
  WaitMs(10);
  If (Hcs And $10) <> 0 Then
    For K := 0 To Hs[H].NPorts - 1 Do
    Begin
      V := ER32(H, $44 + K * 4);
      EW32(H, $44 + K * 4, (V And Not $2A) Or $1000);
    End;
  If Hs[H].NPorts > MaxPort Then Hs[H].NPorts := MaxPort;
  EhciInit := True;
End;

Function EhciPortStat(H, P : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  V := ER32(H, $44 + P * 4);
  R := 0;
  If (V And 1) <> 0 Then R := R Or 1;
  If (V And 4) <> 0 Then R := R Or 2;
  If (V And 2) <> 0 Then R := R Or 4;
  If (V And $2000) <> 0 Then R := R Or 8;   { rendu au compagnon }
  R := R Or (2 Shl 8);
  EhciPortStat := R;
End;

Procedure EhciPortClear(H, P : LongInt);
Var V : LongInt;
Begin
  V := ER32(H, $44 + P * 4);
  EW32(H, $44 + P * 4, (V And Not $2A) Or $2A);
End;

{ remise a zero : 2 (haute vitesse), -2 (rendu au compagnon), -1 }
Function EhciPortReset(H, P : LongInt) : LongInt;
Var V, T0, R : LongInt;
Begin
  EhciPortReset := -1;
  R := $44 + P * 4;
  V := ER32(H, R);
  If (V And 1) = 0 Then Exit;
  If ((V Shr 10) And 3) = 1 Then
  Begin
    { etat K : basse vitesse -> compagnon }
    If Hs[H].NCC > 0 Then
    Begin
      EW32(H, R, (V And Not $2A) Or $2000);
      EhciPortReset := -2;
    End;
    Exit;
  End;
  EW32(H, R, (V And Not ($2A Or 4)) Or $100);
  WaitMs(50);
  EW32(H, R, ER32(H, R) And Not ($2A Or $100));
  T0 := Ticks;
  While ((ER32(H, R) And $100) <> 0) And Not TimeOut(T0, 20) Do;
  WaitMs(5);
  V := ER32(H, R);
  If (V And 4) <> 0 Then
  Begin
    EhciPortReset := 2;
    Exit;
  End;
  If ((V And 1) <> 0) And (Hs[H].NCC > 0) Then
  Begin
    { pleine vitesse : compagnon }
    EW32(H, R, (V And Not $2A) Or $2000);
    EhciPortReset := -2;
  End;
End;

Procedure EhciPortOff(H, P : LongInt);
Var V : LongInt;
Begin
  V := ER32(H, $44 + P * 4);
  EW32(H, $44 + P * 4, V And Not ($2A Or 4));
End;

{ QH et anneau de qTD du controle du peripherique D (adresse 0 : ceux du
  controleur) }
Procedure EhciCtlQh(D : LongInt; Var Q, Ring : LongInt);
Var H, M : LongInt;
Begin
  H := Dv[D].Host;
  If Dv[D].Addr = 0 Then
  Begin
    Q := Hs[H].Mem + E_A0Q;
    Ring := Hs[H].Mem + E_A0T;
  End
  Else
  Begin
    M := Dv[D].Mem;
    Q := M + DM_HC + EQ_CTL;
    Ring := M + DM_HC + ET_CTL;
    If (Dv[D].Linked And 2) = 0 Then
    Begin
      { QH de controle de cette adresse : cree une fois, garde }
      EQhInit(Q, Dv[D].Addr, 0, 64, 0, 1, 0, Ring);
      Dv[D].CDum := 0;
      WrL(Q, RdL(Hs[H].Mem + E_A0Q));
      WrL(Hs[H].Mem + E_A0Q, Q Or 2);
      Dv[D].Linked := Dv[D].Linked Or 2;
    End;
  End;
End;

Function EhciCtl(D, Len : LongInt; DirIn : Boolean) : LongInt;
Var
  H, Q, Ring, Dum, I0, I1, I2, I3, St, T0, Last, Tok, Pid, Buf, K, Bad : LongInt;
  NewDum, NS : LongInt;
Begin
  H := Dv[D].Host;
  EhciCtlQh(D, Q, Ring);
  If Dv[D].Addr = 0 Then Dum := Hs[H].H0Dum Else Dum := Dv[D].CDum;
  Buf := CBuf(D);
  I0 := Dum; I1 := (Dum + 1) Mod 8; I2 := (Dum + 2) Mod 8; I3 := (Dum + 3) Mod 8;
  If Len > 0 Then NewDum := I3 Else NewDum := I2;
  If Len > 0 Then NS := 3 Else NS := 2;
  FillL(Ring + NewDum * 64, 64);
  WrL(Ring + NewDum * 64, 1); WrL(Ring + NewDum * 64 + 4, 1); WrL(Ring + NewDum * 64 + 8, $40);
  If DirIn And (Len > 0) Then Pid := 0 Else Pid := 1;
  If Len > 0 Then
  Begin
    { etat, donnees (un paquet court saute a l'etat), puis SETUP }
    ETd(Ring + I2 * 64, Ring + NewDum * 64, 1, Pid, 1, 0, 0, True);
    WrL(Ring + I2 * 64 + 8, RdL(Ring + I2 * 64 + 8) Or $8000);
    If DirIn Then ETd(Ring + I1 * 64, Ring + I2 * 64, Ring + I2 * 64, 1, 1, Buf, Len, True)
    Else ETd(Ring + I1 * 64, Ring + I2 * 64, 1, 0, 1, Buf, Len, True);
    ETd(Ring + I0 * 64, Ring + I1 * 64, 1, 2, 0, Dv[D].Mem + DM_SETUP, 8, False);
    Last := Ring + I2 * 64;
  End
  Else
  Begin
    ETd(Ring + I1 * 64, Ring + NewDum * 64, 1, Pid, 1, 0, 0, True);
    WrL(Ring + I1 * 64 + 8, RdL(Ring + I1 * 64 + 8) Or $8000);
    ETd(Ring + I0 * 64, Ring + I1 * 64, 1, 2, 0, Dv[D].Mem + DM_SETUP, 8, False);
    Last := Ring + I1 * 64;
  End;
  WrL(Ring + I0 * 64 + 8, RdL(Ring + I0 * 64 + 8) Or $80);
  If Dv[D].Addr = 0 Then Hs[H].H0Dum := NewDum Else Dv[D].CDum := NewDum;
  T0 := Ticks;
  Bad := 0;
  Repeat
    St := RdL(Last + 8);
    For K := 0 To NS - 1 Do
      If (RdL(Ring + ((Dum + K) Mod 8) * 64 + 8) And $40) <> 0 Then Bad := RdL(Ring + ((Dum + K) Mod 8) * 64 + 8);
  Until ((St And $80) = 0) Or (Bad <> 0) Or TimeOut(T0, 1000);
  If (Bad <> 0) Or ((St And $80) <> 0) Then
  Begin
    { QH arrete (ou delai) : desactiver les qTD, repartir du factice }
    For K := 0 To NS - 1 Do
      WrL(Ring + ((Dum + K) Mod 8) * 64 + 8, RdL(Ring + ((Dum + K) Mod 8) * 64 + 8) And Not $80);
    WaitIo(200);
    WrL(Q + 16, Ring + NewDum * 64);
    WrL(Q + 20, 1);
    WrL(Q + 24, 0);
    If Bad = 0 Then EhciCtl := E_TIMEOUT
    Else If (Bad And $38) = 0 Then EhciCtl := E_STALL
    Else EhciCtl := E_XACT;
    Exit;
  End;
  If Len > 0 Then
  Begin
    Tok := RdL(Ring + I1 * 64 + 8);
    EhciCtl := Len - ((Tok Shr 16) And $7FFF);
  End
  Else EhciCtl := 0;
End;

{ retirer un QH de la liste periodique (puis attendre deux trames) }
Procedure EhciUnlink(H, Q : LongInt);
Var P, N, K : LongInt;
Begin
  P := Hs[H].Mem + E_IHQ;
  K := 0;
  While K < 64 Do
  Begin
    N := RdL(P);
    If (N And 1) <> 0 Then Exit;
    If (N And $FFFFFFE0) = Q Then
    Begin
      WrL(P, RdL(Q));
      WaitMs(2);
      Exit;
    End;
    P := N And $FFFFFFE0;
    Inc(K);
  End;
End;

Procedure EhciPipeSetup(D : LongInt);
Var H, M, IQ, OQ : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  IQ := M + DM_HC + EQ_IN; OQ := M + DM_HC + EQ_OUT;
  If (Dv[D].Linked And 4) <> 0 Then EhciUnlink(H, IQ);
  If (Dv[D].Linked And 8) <> 0 Then EhciUnlink(H, OQ);
  Dv[D].Linked := Dv[D].Linked And Not 12;
  Dv[D].InHead := 0; Dv[D].InCnt := 0; Dv[D].OutDum := 0;
  If Dv[D].EpIn <> 0 Then
  Begin
    EQhInit(IQ, Dv[D].Addr, Dv[D].EpIn, Dv[D].MpsIn, 0, 0, 1, M + DM_HC + ET_IN);
    WrL(IQ, RdL(Hs[H].Mem + E_IHQ));
    WrL(Hs[H].Mem + E_IHQ, IQ Or 2);
    Dv[D].Linked := Dv[D].Linked Or 4;
  End;
  If Dv[D].EpOut <> 0 Then
  Begin
    EQhInit(OQ, Dv[D].Addr, Dv[D].EpOut, Dv[D].MpsOut, 0, 0, 1, M + DM_HC + ET_OUT);
    WrL(OQ, RdL(Hs[H].Mem + E_IHQ));
    WrL(Hs[H].Mem + E_IHQ, OQ Or 2);
    Dv[D].Linked := Dv[D].Linked Or 8;
  End;
End;

Procedure EhciArm(D : LongInt);
Var S, N, M, T, Tn : LongInt;
Begin
  M := Dv[D].Mem;
  S := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
  N := (S + 1) Mod NSlot;
  T := M + DM_HC + ET_IN + S * 64;
  Tn := M + DM_HC + ET_IN + N * 64;
  FillL(Tn, 64);
  WrL(Tn, 1); WrL(Tn + 4, 1); WrL(Tn + 8, $40);
  ETd(T, Tn, 1, 1, 0, M + DM_IN + S * SlotSz, Dv[D].InLen, False);
  WrL(T + 8, RdL(T + 8) Or $80);
  Inc(Dv[D].InCnt);
End;

Function EhciCheck(D : LongInt) : LongInt;
Var S, T, M, Tok, IQ : LongInt;
Begin
  EhciCheck := -1;
  If Dv[D].InCnt = 0 Then Exit;
  M := Dv[D].Mem; IQ := M + DM_HC + EQ_IN;
  S := Dv[D].InHead;
  T := M + DM_HC + ET_IN + S * 64;
  Tok := RdL(T + 8);
  If (Tok And $80) <> 0 Then Exit;
  Dv[D].InHead := (S + 1) Mod NSlot;
  Dec(Dv[D].InCnt);
  If (Tok And $40) <> 0 Then
  Begin
    { QH arrete : desarmer, repartir du factice }
    Dv[D].InHead := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
    Dv[D].InCnt := 0;
    WrL(IQ + 16, M + DM_HC + ET_IN + Dv[D].InHead * 64);
    WrL(IQ + 20, 1);
    WrL(IQ + 24, 0);
    EhciCheck := E_XACT;
    Exit;
  End;
  EhciCheck := Dv[D].InLen - ((Tok Shr 16) And $7FFF);
End;

Function EhciOut(D, Len : LongInt) : LongInt;
Var M, OQ, T, Tn, Tok, T0 : LongInt;
Begin
  M := Dv[D].Mem; OQ := M + DM_HC + EQ_OUT;
  T := M + DM_HC + ET_OUT + Dv[D].OutDum * 64;
  Tn := M + DM_HC + ET_OUT + (1 - Dv[D].OutDum) * 64;
  FillL(Tn, 64);
  WrL(Tn, 1); WrL(Tn + 4, 1); WrL(Tn + 8, $40);
  ETd(T, Tn, 1, 0, 0, M + DM_OUT, Len, False);
  WrL(T + 8, RdL(T + 8) Or $80);
  Dv[D].OutDum := 1 - Dv[D].OutDum;
  T0 := Ticks;
  Repeat
    Tok := RdL(T + 8);
  Until ((Tok And $80) = 0) Or TimeOut(T0, 100);
  If (Tok And $C0) = 0 Then
  Begin
    EhciOut := Len;
    Exit;
  End;
  WrL(T + 8, Tok And Not $80);
  WaitIo(200);
  WrL(OQ + 16, Tn);
  WrL(OQ + 20, 1);
  WrL(OQ + 24, 0);
  If (Tok And $80) <> 0 Then EhciOut := E_TIMEOUT Else EhciOut := E_XACT;
End;

Procedure EhciDevStop(D : LongInt);
Var H, M : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  If (Dv[D].Linked And 4) <> 0 Then EhciUnlink(H, M + DM_HC + EQ_IN);
  If (Dv[D].Linked And 8) <> 0 Then EhciUnlink(H, M + DM_HC + EQ_OUT);
  Dv[D].Linked := Dv[D].Linked And Not 12;
  Dv[D].InCnt := 0;
End;

{ ==================================================================== }
{ xHCI (registres en memoire, USB 3)                                    }
{ ==================================================================== }
{ zone du controleur : DCBAA (+0), anneau de commandes (+100h, 32 TRB),
  anneau d'evenements (+400h, 64 TRB), ERST (+800h), tableau des tampons
  d'amorce (+840h, 64 au plus). Zone d'un peripherique : anneaux de
  transfert du point 0 (+900h), d'entree (+A00h) et de sortie (+B00h),
  16 TRB chacun (le dernier est un TRB de lien), contexte du peripherique
  (+1000h) et contexte d'entree (+1800h). }

Const
  X_CMD = $100; X_EV = $400; X_ERST = $800; X_SPA = $840; X_SIZE = $A40;
  XR_0 = $000; XR_IN = $100; XR_OUT = $200;
  NCmdTrb = 32; NEvTrb = 64; NXfrTrb = 16; NEvBig = 1024;

Function XR32(H, R : LongInt) : LongInt;
Begin
  XR32 := RdL(Hs[H].Op + R);
End;

Procedure XW32(H, R, V : LongInt);
Begin
  WrL(Hs[H].Op + R, V);
End;

Function XPortReg(H, P : LongInt) : LongInt;
Begin
  XPortReg := Hs[H].Op + $400 + P * $10;
End;

Procedure XRingInit(R, N : LongInt);
Begin
  FillL(R, N * 16);
  WrL(R + (N - 1) * 16, R);
  WrL(R + (N - 1) * 16 + 12, (6 Shl 10) Or 2);   { lien, Toggle Cycle }
End;

{ ecrire un TRB a l'indice Idx de l'anneau R (N TRB) ; rend son adresse }
Function XPut(R, N : LongInt; Var Idx, Cyc : LongInt; P0, P1, P2, Ctl : LongInt) : LongInt;
Var T : LongInt;
Begin
  T := R + Idx * 16;
  WrL(T, P0);
  WrL(T + 4, P1);
  WrL(T + 8, P2);
  WrL(T + 12, (Ctl And Not 1) Or Cyc);
  XPut := T;
  Inc(Idx);
  If Idx >= N - 1 Then
  Begin
    WrL(R + (N - 1) * 16 + 12, (6 Shl 10) Or 2 Or Cyc);
    Idx := 0;
    Cyc := 1 - Cyc;
  End;
End;

Function XFindSlot(H, Slot : LongInt) : LongInt;
Var D : LongInt;
Begin
  XFindSlot := -1;
  For D := H * DevPerHost To H * DevPerHost + DevPerHost - 1 Do
    If (Dv[D].Used <> 0) And (Dv[D].Slot = Slot) Then
    Begin
      XFindSlot := D;
      Exit;
    End;
End;

{ anneau d'evenements : achever les transferts et les commandes }
{ evenement de transfert d'un flux xHCI : noter l'etat du TD (le suivi est
  dans le bloc du flux) ; rend True si l'evenement est a un flux }
Function XStrEvent(D, Ep, Ptr, Cc, Rem : LongInt) : Boolean;
Var S, K, R : LongInt;
Begin
  XStrEvent := False;
  For S := 0 To MaxStr - 1 Do
    If (Sx[S].Used = 1) And (Sx[S].Dev = D) And (Sx[S].Dci = Ep) Then
    Begin
      XStrEvent := True;
      R := Sx[S].Desc;
      If (Ptr >= R) And (Ptr < R + Sx[S].NT * 16) Then
      Begin
        K := (Ptr - R) Div 16;
        WrL(Sx[S].Blk + K * 16, 1);
        WrL(Sx[S].Blk + K * 16 + 4, Cc);
        WrL(Sx[S].Blk + K * 16 + 8, Rem);
      End
      Else If (Cc = 14) Or (Cc = 15) Then Sx[S].Kick := 1;   { anneau vide }
      Exit;
    End;
End;

Procedure XEvents(H : LongInt);
Var T, C, Typ, Slot, Ep, Cc, Rem, Ptr, D, S, N : LongInt;
Begin
  N := 0;
  While N < Hs[H].NEv Do
  Begin
    T := Hs[H].EvR + Hs[H].EvIdx * 16;
    C := RdL(T + 12);
    If (C And 1) <> Hs[H].EvCyc Then Break;
    Typ := (C Shr 10) And $3F;
    Cc := (RdL(T + 8) Shr 24) And $FF;
    If Typ = 32 Then
    Begin
      Slot := (C Shr 24) And $FF;
      Ep := (C Shr 16) And $1F;
      Rem := RdL(T + 8) And $FFFFFF;
      Ptr := RdL(T);
      D := XFindSlot(H, Slot);
      If (D >= 0) And Not XStrEvent(D, Ep, Ptr, Cc, Rem) Then
      Begin
        If Ep = 1 Then
        Begin
          If (Ptr = Dv[D].CtlDataTrb) And (Ptr <> 0) Then
          Begin
            Dv[D].CtlRem := Rem;
            If (Cc <> 1) And (Cc <> 13) Then
            Begin
              Dv[D].CtlDone := 1; Dv[D].CtlCC := Cc;
            End;
          End
          Else
          Begin
            Dv[D].CtlDone := 1; Dv[D].CtlCC := Cc;
          End;
        End
        Else If (Dv[D].EpIn <> 0) And (Ep = Dv[D].EpIn * 2 + 1) Then
        Begin
          For S := 0 To NSlot - 1 Do
            If Dv[D].SlotTrb[S] = Ptr Then
            Begin
              Dv[D].SlotDone[S] := 1; Dv[D].SlotCC[S] := Cc; Dv[D].SlotRem[S] := Rem;
            End;
        End
        Else If (Dv[D].EpOut <> 0) And (Ep = Dv[D].EpOut * 2) Then
        Begin
          Dv[D].OutDone := 1; Dv[D].OutCC := Cc;
        End;
      End;
    End
    Else If Typ = 33 Then
    Begin
      Hs[H].CmdDone := 1;
      Hs[H].CmdCC := Cc;
      Hs[H].CmdSlot := (C Shr 24) And $FF;
    End;
    Inc(Hs[H].EvIdx);
    If Hs[H].EvIdx >= Hs[H].NEv Then
    Begin
      Hs[H].EvIdx := 0;
      Hs[H].EvCyc := 1 - Hs[H].EvCyc;
    End;
    Inc(N);
  End;
  If N > 0 Then
  Begin
    WrL(Hs[H].Ir0 + $18, (Hs[H].EvR + Hs[H].EvIdx * 16) Or 8);
    WrL(Hs[H].Ir0 + $1C, 0);
  End;
End;

{ commande : rend le code d'achevement (1 : succes), -1 : delai }
Function XCmd(H, P0, P1, P2, Ctl : LongInt) : LongInt;
Var T0, Dmy : LongInt;
Begin
  Hs[H].CmdDone := 0;
  Dmy := XPut(Hs[H].Mem + X_CMD, NCmdTrb, Hs[H].CmdIdx, Hs[H].CmdCyc, P0, P1, P2, Ctl);
  WrL(Hs[H].Db, 0);
  T0 := Ticks;
  Repeat
    XEvents(H);
  Until (Hs[H].CmdDone <> 0) Or TimeOut(T0, 500);
  If Hs[H].CmdDone = 0 Then XCmd := -1 Else XCmd := Hs[H].CmdCC;
End;

Function XhciInit(H : LongInt) : Boolean;
Var B, A, CapL, Hcs1, Hcs2, Hcc1, Xecp, P, V, C, K, T0, Scr, PgSz, Pages, Dv2 : LongInt;
Begin
  XhciInit := False;
  B := Hs[H].Base;
  A := Hs[H].PciA;
  CapL := RdL(B) And $FF;
  Hs[H].Op := B + CapL;
  Hcs1 := RdL(B + 4);
  Hcs2 := RdL(B + 8);
  Hcc1 := RdL(B + $10);
  Hs[H].NPorts := (Hcs1 Shr 24) And $FF;
  If Hs[H].NPorts > MaxPort Then Hs[H].NPorts := MaxPort;
  Hs[H].Slots := Hcs1 And $FF;
  If Hs[H].Slots > DevPerHost Then Hs[H].Slots := DevPerHost;
  If (Hcc1 And 4) <> 0 Then Hs[H].CtxSz := 64 Else Hs[H].CtxSz := 32;
  Hs[H].Bit64 := Hcc1 And 1;
  Hs[H].Db := B + (RdL(B + $14) And Not 3);
  Hs[H].Ir0 := B + (RdL(B + $18) And Not $1F) + $20;
  Scr := (((Hcs2 Shr 21) And $1F) Shl 5) Or ((Hcs2 Shr 27) And $1F);
  { capacite USB Legacy Support : le systeme demande le controleur }
  Xecp := (Hcc1 Shr 16) And $FFFF;
  P := B + Xecp * 4;
  K := 0;
  While (Xecp <> 0) And (K < 32) Do
  Begin
    V := RdL(P);
    If (V And $FF) = 1 Then
    Begin
      WrL(P, V Or $1000000);
      If (V And $10000) <> 0 Then
      Begin
        T0 := Ticks;
        While ((RdL(P) And $10000) <> 0) And Not TimeOut(T0, 1000) Do KSleep(1);
        If (RdL(P) And $10000) <> 0 Then WrL(P, (RdL(P) And Not $10000) Or $1000000);
      End;
      C := RdL(P + 4);
      WrL(P + 4, (C And $000E1FEE) Or $E0000000);
    End;
    C := (V Shr 8) And $FF;
    If C = 0 Then Break;
    P := P + C * 4;
    Inc(K);
  End;
  { chipsets Intel : ports partages diriges vers le xHCI (comme Linux) }
  Dv2 := Hs[H].Dvc;
  If (Hs[H].Ven = $8086) And ((Dv2 = $1E31) Or (Dv2 = $8C31) Or (Dv2 = $9C31) Or (Dv2 = $9CB1) Or (Dv2 = $8CB1)) Then
  Begin
    PciWrite(A, $D8, PciRead(A, $DC));
    PciWrite(A, $D0, PciRead(A, $D4));
  End;
  { arret puis remise a zero }
  XW32(H, 0, XR32(H, 0) And Not 1);
  T0 := Ticks;
  While ((XR32(H, 4) And 1) = 0) And Not TimeOut(T0, 50) Do;
  XW32(H, 0, 2);
  WaitMs(1);
  T0 := Ticks;
  While (((XR32(H, 0) And 2) <> 0) Or ((XR32(H, 4) And $800) <> 0)) And Not TimeOut(T0, 1000) Do;
  If ((XR32(H, 0) And 2) <> 0) Or ((XR32(H, 4) And $800) <> 0) Then Exit;
  If Hs[H].Mem = 0 Then Hs[H].Mem := DmaAlloc(X_SIZE, 4096);
  If Hs[H].Mem = 0 Then Exit;
  FillL(Hs[H].Mem, X_SIZE);
  XW32(H, $38, Hs[H].Slots);
  { tampons d'amorce demandes par le controleur }
  If Scr > 0 Then
  Begin
    If Scr > 64 Then Exit;
    PgSz := 4096;
    V := XR32(H, 8) And $FFFF;
    K := 0;
    While (K < 16) And ((V And (1 Shl K)) = 0) Do Inc(K);
    If K < 16 Then PgSz := 4096 Shl K;
    Pages := DmaAlloc(Scr * PgSz, PgSz);
    If Pages = 0 Then Exit;
    For K := 0 To Scr - 1 Do WrL(Hs[H].Mem + X_SPA + K * 8, Pages + K * PgSz);
    WrL(Hs[H].Mem, Hs[H].Mem + X_SPA);
  End;
  XW32(H, $30, Hs[H].Mem);
  XW32(H, $34, 0);
  XRingInit(Hs[H].Mem + X_CMD, NCmdTrb);
  Hs[H].CmdIdx := 0; Hs[H].CmdCyc := 1;
  XW32(H, $18, (Hs[H].Mem + X_CMD) Or 1);
  XW32(H, $1C, 0);
  { anneau d'evenements : 1024 TRB hors du tas (flux isochrones : un
    evenement par micro-trame), sinon les 64 de la zone du controleur }
  If Hs[H].EvR = 0 Then
  Begin
    V := KTaskCtl(19, 65536 + 16384, 0, 0);
    If V <> 0 Then
    Begin
      { 16 Ko qui ne traversent pas une limite de 64 Ko }
      If (V And $FFFF) > $C000 Then V := (V + $FFFF) And Not $FFFF;
      Hs[H].EvR := V; Hs[H].NEv := NEvBig;
    End
    Else
    Begin
      Hs[H].EvR := Hs[H].Mem + X_EV; Hs[H].NEv := NEvTrb;
    End;
  End;
  FillL(Hs[H].EvR, Hs[H].NEv * 16);
  WrL(Hs[H].Mem + X_ERST, Hs[H].EvR);
  WrL(Hs[H].Mem + X_ERST + 4, 0);
  WrL(Hs[H].Mem + X_ERST + 8, Hs[H].NEv);
  WrL(Hs[H].Mem + X_ERST + 12, 0);
  Hs[H].EvIdx := 0; Hs[H].EvCyc := 1;
  WrL(Hs[H].Ir0 + 8, 1);
  WrL(Hs[H].Ir0 + $18, Hs[H].EvR);
  WrL(Hs[H].Ir0 + $1C, 0);
  WrL(Hs[H].Ir0 + $10, Hs[H].Mem + X_ERST);
  WrL(Hs[H].Ir0 + $14, 0);
  WrL(Hs[H].Ir0, 1);                   { IP efface, IE = 0 }
  XW32(H, 0, 1);                       { Run/Stop, sans interruption }
  T0 := Ticks;
  While ((XR32(H, 4) And 1) <> 0) And Not TimeOut(T0, 100) Do;
  If (XR32(H, 4) And 1) <> 0 Then Exit;
  For K := 0 To Hs[H].NPorts - 1 Do
  Begin
    V := RdL(XPortReg(H, K));
    If (V And $200) = 0 Then WrL(XPortReg(H, K), (V And $0E000200) Or $200);
  End;
  XhciInit := True;
End;

{ vitesse du xHCI (1 pleine, 2 basse, 3 haute, 4+ super) -> 0..3 }
Function XSpeed(S : LongInt) : LongInt;
Begin
  Case S Of
    1 : XSpeed := 1;
    2 : XSpeed := 0;
    3 : XSpeed := 2;
  Else
    XSpeed := 3;
  End;
End;

Function XhciPortStat(H, P : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  V := RdL(XPortReg(H, P));
  R := 0;
  If (V And 1) <> 0 Then R := R Or 1;
  If (V And 2) <> 0 Then R := R Or 2;
  If (V And $20000) <> 0 Then R := R Or 4;
  R := R Or (XSpeed((V Shr 10) And 15) Shl 8);
  XhciPortStat := R;
End;

Procedure XhciPortClear(H, P : LongInt);
Var V : LongInt;
Begin
  V := RdL(XPortReg(H, P));
  WrL(XPortReg(H, P), (V And $0E000200) Or $FE0000);
End;

Function XhciPortReset(H, P : LongInt) : LongInt;
Var R, V, T0 : LongInt;
Begin
  XhciPortReset := -1;
  R := XPortReg(H, P);
  V := RdL(R);
  If (V And 1) = 0 Then Exit;
  If (V And 2) = 0 Then
  Begin
    { port USB 2 : remise a zero ; un port USB 3 s'active seul }
    WrL(R, (V And $0E000200) Or $10);
    T0 := Ticks;
    While ((RdL(R) And $200000) = 0) And Not TimeOut(T0, 500) Do;
    WrL(R, (RdL(R) And $0E000200) Or $200000);
    WaitMs(10);
    V := RdL(R);
  End;
  If ((V And 1) = 0) Or ((V And 2) = 0) Then Exit;
  XhciPortReset := XSpeed((V Shr 10) And 15);
End;

Procedure XhciPortOff(H, P : LongInt);
Var V : LongInt;
Begin
  V := RdL(XPortReg(H, P));
  WrL(XPortReg(H, P), (V And $0E000200) Or 2);
End;

{ contexte d'entree : contexte de controle, du slot et des points d'acces }
Function XInCtx(D, Dci : LongInt) : LongInt;
Begin
  XInCtx := Dv[D].Mem + DM_ICTX + (Dci + 1) * Hs[Dv[D].Host].CtxSz;
End;

{ Enable Slot puis Address Device (le controleur envoie SET_ADDRESS) }
Function XhciAddress(D : LongInt) : Boolean;
Var H, M, Cc, Slot, Sc, E0, Sid : LongInt;
Begin
  XhciAddress := False;
  H := Dv[D].Host; M := Dv[D].Mem;
  Cc := XCmd(H, 0, 0, 0, 9 Shl 10);
  If Cc <> 1 Then Exit;
  Slot := Hs[H].CmdSlot;
  If (Slot < 1) Or (Slot > Hs[H].Slots) Then Exit;
  Dv[D].Slot := Slot;
  FillL(M + DM_OCTX, 32 * 64);
  FillL(M + DM_ICTX, 33 * 64);
  XRingInit(M + DM_HC + XR_0, NXfrTrb);
  Dv[D].R0Idx := 0; Dv[D].R0Cyc := 1;
  Case Dv[D].Speed Of
    0 : Sid := 2;
    1 : Sid := 1;
    2 : Sid := 3;
  Else
    Sid := 4;
  End;
  Dv[D].CtxSpeed := Sid;
  WrL(M + DM_ICTX + 4, 3);             { A0 (slot) et A1 (point 0) }
  Sc := XInCtx(D, 0);
  WrL(Sc, (Sid Shl 20) Or (1 Shl 27));
  WrL(Sc + 4, (Dv[D].Port + 1) Shl 16);
  E0 := XInCtx(D, 1);
  WrL(E0 + 4, (3 Shl 1) Or (4 Shl 3) Or (Dv[D].Mps0 Shl 16));
  WrL(E0 + 8, (M + DM_HC + XR_0) Or 1);
  WrL(E0 + 12, 0);
  WrL(E0 + 16, 8);
  WrL(Hs[H].Mem + Slot * 8, M + DM_OCTX);
  WrL(Hs[H].Mem + Slot * 8 + 4, 0);
  Cc := XCmd(H, M + DM_ICTX, 0, 0, (11 Shl 10) Or (Slot Shl 24));
  If Cc <> 1 Then Exit;
  Dv[D].Addr := RdL(M + DM_OCTX + 12) And $FF;
  XhciAddress := True;
End;

{ Evaluate Context : nouvelle taille de paquet du point 0 }
Function XhciMps0(D : LongInt) : Boolean;
Var H, M, E0 : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  FillL(M + DM_ICTX, 33 * 64);
  WrL(M + DM_ICTX + 4, 2);
  E0 := XInCtx(D, 1);
  WrL(E0 + 4, (3 Shl 1) Or (4 Shl 3) Or (Dv[D].Mps0 Shl 16));
  WrL(E0 + 8, (M + DM_HC + XR_0 + Dv[D].R0Idx * 16) Or Dv[D].R0Cyc);
  WrL(E0 + 16, 8);
  XhciMps0 := XCmd(H, M + DM_ICTX, 0, 0, (13 Shl 10) Or (Dv[D].Slot Shl 24)) = 1;
End;

{ point d'acces arrete : Reset Endpoint puis Set TR Dequeue Pointer sur la
  position d'ecriture }
Procedure XhciEpReset(D, Dci, Ring, Idx, Cyc : LongInt);
Var H, Cc : LongInt;
Begin
  H := Dv[D].Host;
  Cc := XCmd(H, 0, 0, 0, (14 Shl 10) Or (Dci Shl 16) Or (Dv[D].Slot Shl 24));
  Cc := XCmd(H, (Ring + Idx * 16) Or Cyc, 0, 0, (16 Shl 10) Or (Dci Shl 16) Or (Dv[D].Slot Shl 24));
End;

Function XhciCtl(D, Len : LongInt; DirIn : Boolean) : LongInt;
Var H, M, R, Trt, Sd, T0, Dmy : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  R := M + DM_HC + XR_0;
  If Len = 0 Then Trt := 0 Else If DirIn Then Trt := 3 Else Trt := 2;
  Dv[D].CtlDone := 0; Dv[D].CtlRem := 0; Dv[D].CtlCC := 0; Dv[D].CtlDataTrb := 0;
  Dmy := XPut(R, NXfrTrb, Dv[D].R0Idx, Dv[D].R0Cyc, RdL(M + DM_SETUP), RdL(M + DM_SETUP + 4), 8,
              (2 Shl 10) Or (1 Shl 6) Or (Trt Shl 16));
  If Len > 0 Then
  Begin
    If DirIn Then
      Dv[D].CtlDataTrb := XPut(R, NXfrTrb, Dv[D].R0Idx, Dv[D].R0Cyc, CBuf(D), 0, Len,
                               (3 Shl 10) Or (1 Shl 16) Or (1 Shl 2))
    Else
      Dv[D].CtlDataTrb := XPut(R, NXfrTrb, Dv[D].R0Idx, Dv[D].R0Cyc, CBuf(D), 0, Len, 3 Shl 10);
  End;
  If (Len = 0) Or Not DirIn Then Sd := 1 Else Sd := 0;
  Dv[D].CtlStatTrb := XPut(R, NXfrTrb, Dv[D].R0Idx, Dv[D].R0Cyc, 0, 0, 0, (4 Shl 10) Or (1 Shl 5) Or (Sd Shl 16));
  WrL(Hs[H].Db + Dv[D].Slot * 4, 1);
  T0 := Ticks;
  Repeat
    XEvents(H);
  Until (Dv[D].CtlDone <> 0) Or TimeOut(T0, 1000);
  If Dv[D].CtlDone = 0 Then
  Begin
    { arreter le point 0 (Stop Endpoint) puis repartir }
    Dmy := XCmd(H, 0, 0, 0, (15 Shl 10) Or (1 Shl 16) Or (Dv[D].Slot Shl 24));
    Dmy := XCmd(H, (R + Dv[D].R0Idx * 16) Or Dv[D].R0Cyc, 0, 0, (16 Shl 10) Or (1 Shl 16) Or (Dv[D].Slot Shl 24));
    XhciCtl := E_TIMEOUT;
    Exit;
  End;
  If (Dv[D].CtlCC = 1) Or (Dv[D].CtlCC = 13) Then
  Begin
    If Len > 0 Then XhciCtl := Len - Dv[D].CtlRem Else XhciCtl := 0;
    Exit;
  End;
  XhciEpReset(D, 1, R, Dv[D].R0Idx, Dv[D].R0Cyc);
  If Dv[D].CtlCC = 6 Then XhciCtl := E_STALL Else XhciCtl := E_XACT;
End;

{ intervalle du contexte (2^n x 125 us) }
Function XInterval(D, BInt : LongInt) : LongInt;
Var E : LongInt;
Begin
  If BInt < 1 Then BInt := 1;
  If Dv[D].Speed >= 2 Then
  Begin
    E := BInt - 1;
    If E > 15 Then E := 15;
  End
  Else
  Begin
    E := 3;
    While (E < 10) And ((1 Shl (E + 1)) <= BInt * 8) Do Inc(E);
  End;
  XInterval := E;
End;

Function XhciPipeSetup(D, BInt : LongInt) : Boolean;
Var H, M, Add, MaxDci, Dci, E, Sc, Cc : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  FillL(M + DM_ICTX, 33 * 64);
  Add := 1; MaxDci := 1;
  Dv[D].InHead := 0; Dv[D].InCnt := 0;
  If Dv[D].EpIn <> 0 Then
  Begin
    Dci := Dv[D].EpIn * 2 + 1;
    Add := Add Or (1 Shl Dci);
    If Dci > MaxDci Then MaxDci := Dci;
    XRingInit(M + DM_HC + XR_IN, NXfrTrb);
    Dv[D].R1Idx := 0; Dv[D].R1Cyc := 1;
    E := XInCtx(D, Dci);
    WrL(E, XInterval(D, BInt) Shl 16);
    WrL(E + 4, (3 Shl 1) Or (7 Shl 3) Or (Dv[D].MpsIn Shl 16));
    WrL(E + 8, (M + DM_HC + XR_IN) Or 1);
    WrL(E + 12, 0);
    WrL(E + 16, (Dv[D].MpsIn Shl 16) Or Dv[D].MpsIn);
  End;
  If Dv[D].EpOut <> 0 Then
  Begin
    Dci := Dv[D].EpOut * 2;
    Add := Add Or (1 Shl Dci);
    If Dci > MaxDci Then MaxDci := Dci;
    XRingInit(M + DM_HC + XR_OUT, NXfrTrb);
    Dv[D].R2Idx := 0; Dv[D].R2Cyc := 1;
    E := XInCtx(D, Dci);
    WrL(E, XInterval(D, BInt) Shl 16);
    WrL(E + 4, (3 Shl 1) Or (3 Shl 3) Or (Dv[D].MpsOut Shl 16));
    WrL(E + 8, (M + DM_HC + XR_OUT) Or 1);
    WrL(E + 12, 0);
    WrL(E + 16, (Dv[D].MpsOut Shl 16) Or Dv[D].MpsOut);
  End;
  WrL(M + DM_ICTX + 4, Add);
  Sc := XInCtx(D, 0);
  WrL(Sc, (Dv[D].CtxSpeed Shl 20) Or (MaxDci Shl 27));
  WrL(Sc + 4, (Dv[D].Port + 1) Shl 16);
  Cc := XCmd(H, M + DM_ICTX, 0, 0, (12 Shl 10) Or (Dv[D].Slot Shl 24));
  XhciPipeSetup := Cc = 1;
  If Cc = 1 Then Dv[D].XMaxDci := MaxDci;
End;

Procedure XhciArm(D : LongInt);
Var S, M : LongInt;
Begin
  M := Dv[D].Mem;
  S := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
  Dv[D].SlotDone[S] := 0;
  Dv[D].SlotTrb[S] := XPut(M + DM_HC + XR_IN, NXfrTrb, Dv[D].R1Idx, Dv[D].R1Cyc, M + DM_IN + S * SlotSz, 0,
                          Dv[D].InLen, (1 Shl 10) Or (1 Shl 5) Or (1 Shl 2));
  Inc(Dv[D].InCnt);
  WrL(Hs[Dv[D].Host].Db + Dv[D].Slot * 4, Dv[D].EpIn * 2 + 1);
End;

Function XhciCheck(D : LongInt) : LongInt;
Var S, Cc : LongInt;
Begin
  XhciCheck := -1;
  If Dv[D].InCnt = 0 Then Exit;
  S := Dv[D].InHead;
  If Dv[D].SlotDone[S] = 0 Then Exit;
  Dv[D].InHead := (S + 1) Mod NSlot;
  Dec(Dv[D].InCnt);
  Cc := Dv[D].SlotCC[S];
  If (Cc = 1) Or (Cc = 13) Then
  Begin
    XhciCheck := Dv[D].InLen - Dv[D].SlotRem[S];
    Exit;
  End;
  { point d'acces arrete : abandonner la file et repartir }
  XhciEpReset(D, Dv[D].EpIn * 2 + 1, Dv[D].Mem + DM_HC + XR_IN, Dv[D].R1Idx, Dv[D].R1Cyc);
  Dv[D].InHead := (Dv[D].InHead + Dv[D].InCnt) Mod NSlot;
  Dv[D].InCnt := 0;
  XhciCheck := E_XACT;
End;

Function XhciOut(D, Len : LongInt) : LongInt;
Var H, M, T0 : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  Dv[D].OutDone := 0;
  Dv[D].OutTrb := XPut(M + DM_HC + XR_OUT, NXfrTrb, Dv[D].R2Idx, Dv[D].R2Cyc, M + DM_OUT, 0, Len, (1 Shl 10) Or (1 Shl 5));
  WrL(Hs[H].Db + Dv[D].Slot * 4, Dv[D].EpOut * 2);
  T0 := Ticks;
  Repeat
    XEvents(H);
  Until (Dv[D].OutDone <> 0) Or TimeOut(T0, 100);
  If (Dv[D].OutDone <> 0) And (Dv[D].OutCC = 1) Then
  Begin
    XhciOut := Len;
    Exit;
  End;
  If Dv[D].OutDone = 0 Then
  Begin
    T0 := XCmd(H, 0, 0, 0, (15 Shl 10) Or ((Dv[D].EpOut * 2) Shl 16) Or (Dv[D].Slot Shl 24));
    T0 := XCmd(H, (M + DM_HC + XR_OUT + Dv[D].R2Idx * 16) Or Dv[D].R2Cyc, 0, 0,
               (16 Shl 10) Or ((Dv[D].EpOut * 2) Shl 16) Or (Dv[D].Slot Shl 24));
    XhciOut := E_TIMEOUT;
  End
  Else
  Begin
    XhciEpReset(D, Dv[D].EpOut * 2, M + DM_HC + XR_OUT, Dv[D].R2Idx, Dv[D].R2Cyc);
    XhciOut := E_XACT;
  End;
End;

Procedure XhciDevStop(D : LongInt);
Var H, Cc : LongInt;
Begin
  H := Dv[D].Host;
  If Dv[D].Slot > 0 Then
  Begin
    Cc := XCmd(H, 0, 0, 0, (10 Shl 10) Or (Dv[D].Slot Shl 24));
    WrL(Hs[H].Mem + Dv[D].Slot * 8, 0);
    WrL(Hs[H].Mem + Dv[D].Slot * 8 + 4, 0);
  End;
  Dv[D].Slot := 0;
  Dv[D].InCnt := 0;
End;

{ ==================================================================== }
{ Couche commune aux controleurs                                        }
{ ==================================================================== }

Function HcPortStat(H, P : LongInt) : LongInt;
Begin
  Case Hs[H].Typ Of
    HT_UHCI : HcPortStat := UhciPortStat(H, P);
    HT_OHCI : HcPortStat := OhciPortStat(H, P);
    HT_EHCI : HcPortStat := EhciPortStat(H, P);
  Else
    HcPortStat := XhciPortStat(H, P);
  End;
End;

Procedure HcPortClear(H, P : LongInt);
Begin
  Case Hs[H].Typ Of
    HT_UHCI : UhciPortClear(H, P);
    HT_OHCI : OhciPortClear(H, P);
    HT_EHCI : EhciPortClear(H, P);
  Else
    XhciPortClear(H, P);
  End;
End;

Function HcPortReset(H, P : LongInt) : LongInt;
Begin
  Case Hs[H].Typ Of
    HT_UHCI : HcPortReset := UhciPortReset(H, P);
    HT_OHCI : HcPortReset := OhciPortReset(H, P);
    HT_EHCI : HcPortReset := EhciPortReset(H, P);
  Else
    HcPortReset := XhciPortReset(H, P);
  End;
End;

Procedure HcPortOff(H, P : LongInt);
Begin
  Case Hs[H].Typ Of
    HT_UHCI : UhciPortOff(H, P);
    HT_OHCI : OhciPortOff(H, P);
    HT_EHCI : EhciPortOff(H, P);
  Else
    XhciPortOff(H, P);
  End;
End;

{ transfert de controle : paquet SETUP, donnees dans la zone DM_CBUF ;
  rend la longueur transferee ou une erreur (< 0) }
Function Ctl(D, RT, Rq, Val, Idx, Len : LongInt) : LongInt;
Var M, R : LongInt; DirIn : Boolean;
Begin
  M := Dv[D].Mem;
  If CBufOvr = 0 Then R := CBufSz
  Else
    Case Hs[Dv[D].Host].Typ Of
      HT_UHCI : R := (U_NTD - 2) * Dv[D].Mps0;
      HT_OHCI : R := 8192;
    Else
      R := 16384;
    End;
  If Len > R Then Len := R;
  If Len < 0 Then Len := 0;
  WrB(M + DM_SETUP, RT); WrB(M + DM_SETUP + 1, Rq);
  WrB(M + DM_SETUP + 2, Val And 255); WrB(M + DM_SETUP + 3, (Val Shr 8) And 255);
  WrB(M + DM_SETUP + 4, Idx And 255); WrB(M + DM_SETUP + 5, (Idx Shr 8) And 255);
  WrB(M + DM_SETUP + 6, Len And 255); WrB(M + DM_SETUP + 7, (Len Shr 8) And 255);
  DirIn := (RT And $80) <> 0;
  Case Hs[Dv[D].Host].Typ Of
    HT_UHCI : R := UhciCtl(D, Len, DirIn);
    HT_OHCI : R := OhciCtl(D, Len, DirIn);
    HT_EHCI : R := EhciCtl(D, Len, DirIn);
  Else
    R := XhciCtl(D, Len, DirIn);
  End;
  If R < 0 Then Inc(Dv[D].Errors);
  Ctl := R;
End;

Function HcPipeSetup(D, BInt : LongInt) : Boolean;
Begin
  HcPipeSetup := True;
  Case Hs[Dv[D].Host].Typ Of
    HT_UHCI : UhciPipeSetup(D);
    HT_OHCI : OhciPipeSetup(D);
    HT_EHCI : EhciPipeSetup(D);
  Else
    HcPipeSetup := XhciPipeSetup(D, BInt);
  End;
End;

Procedure HcArm(D : LongInt);
Begin
  Case Hs[Dv[D].Host].Typ Of
    HT_UHCI : UhciArm(D);
    HT_OHCI : OhciArm(D);
    HT_EHCI : EhciArm(D);
  Else
    XhciArm(D);
  End;
End;

Function HcCheck(D : LongInt) : LongInt;
Begin
  Case Hs[Dv[D].Host].Typ Of
    HT_UHCI : HcCheck := UhciCheck(D);
    HT_OHCI : HcCheck := OhciCheck(D);
    HT_EHCI : HcCheck := EhciCheck(D);
  Else
    HcCheck := XhciCheck(D);
  End;
End;

{ envoi sur le point d'acces de sortie (donnees deja en DM_OUT) }
Function HcOut(D, Len : LongInt) : LongInt;
Var R : LongInt;
Begin
  If (Dv[D].EpOut = 0) Or (Len <= 0) Or (Len > 64) Then
  Begin
    HcOut := E_NODEV;
    Exit;
  End;
  Case Hs[Dv[D].Host].Typ Of
    HT_UHCI : R := UhciOut(D, Len);
    HT_OHCI : R := OhciOut(D, Len);
    HT_EHCI : R := EhciOut(D, Len);
  Else
    R := XhciOut(D, Len);
  End;
  If R < 0 Then Inc(Dv[D].Errors);
  HcOut := R;
End;

Procedure HcDevStop(D : LongInt);
Begin
  Case Hs[Dv[D].Host].Typ Of
    HT_UHCI : UhciDevStop(D);
    HT_OHCI : OhciDevStop(D);
    HT_EHCI : EhciDevStop(D);
  Else
    XhciDevStop(D);
  End;
End;

{ ==================================================================== }
{ Flux isochrones et en bloc (cameras USB : CAMERA.DLL)                 }
{ ==================================================================== }
{ Un flux lit un point d'acces IN d'un peripherique a haute vitesse sans
  arret : les tampons sont armes d'avance et UsbStrRead recueille ceux qui
  sont faits, les recopie dans le tampon de l'appelant (un en-tete de 4
  octets par paquet : longueur, etat, paquet court) et les rearme.
  - EHCI isochrone : 64 iTD, une par trame ; l'entree f de la liste des
    trames pointe l'iTD f mod 64, dont le lien suivant est l'ancienne
    entree. Les trames passees sont lues d'apres FRINDEX.
  - EHCI en bloc : un QH dans la file asynchrone et un anneau de 32 qTD de
    16 Ko (une qTD inactive arrete le QH jusqu'a ce qu'elle soit rearmee).
  - xHCI : Configure Endpoint (isochrone IN ou en bloc IN), anneau de TRB
    isochrones (SIA) ou normaux ; les evenements notent chaque TD. }

Function DevOf(Hdl : LongInt) : LongInt;
Var D : LongInt;
Begin
  DevOf := -1;
  D := (Hdl And 255) - 1;
  If (D < 0) Or (D >= MaxDev) Then Exit;
  If (Dv[D].Used = 0) Or (Dv[D].Gen <> ((Hdl Shr 8) And $FFFF)) Then Exit;
  DevOf := D;
End;

Function DevHdl(D : LongInt) : LongInt;
Begin
  DevHdl := ((Dv[D].Gen And $FFFF) Shl 8) Or (D + 1);
End;

Function StrBlock(S : LongInt) : Boolean;
Var A : LongInt;
Begin
  If Sx[S].Blk = 0 Then
  Begin
    A := KTaskCtl(19, STR_BLK, 0, 0);
    If A <> 0 Then Sx[S].Blk := (A + $FFFF) And Not $FFFF;
  End;
  StrBlock := Sx[S].Blk <> 0;
End;

{ ecrire un paquet dans le tampon de l'appelant }
Procedure SEmit(S : LongInt; Var P : LongInt; St, Len, Src, Fl : LongInt);
Begin
  If Sx[S].GapPend <> 0 Then
  Begin
    WrL(P, 2 Shl 16);
    P := P + 4;
    Sx[S].GapPend := 0;
    Inc(Sx[S].Gaps);
  End;
  WrL(P, (Len And $FFFF) Or (St Shl 16) Or Fl);
  P := P + 4;
  If Len > 0 Then MoveB(Src, P, Len);
  P := P + ((Len + 3) And Not 3);
  Sx[S].Bytes := Sx[S].Bytes + Len;
End;

{ --- EHCI isochrone --- }

Function EIsoUsed(S, I, J : LongInt) : Boolean;
Begin
  If Sx[S].IvUf <= 8 Then EIsoUsed := (J Mod Sx[S].IvUf) = 0
  Else EIsoUsed := (J = 0) And ((I Mod (Sx[S].IvUf Div 8)) = 0);
End;

Procedure EIsoArm(S, I : LongInt);
Var T, J, Ofs : LongInt;
Begin
  T := Sx[S].Desc + I * ITDSZ;
  For J := 0 To 7 Do
  Begin
    Ofs := J * Sx[S].PktSz;
    If EIsoUsed(S, I, J) Then
      WrL(T + 4 + J * 4, $80000000 Or (Sx[S].PktSz Shl 16) Or ((Ofs Shr 12) Shl 12) Or (Ofs And $FFF))
    Else WrL(T + 4 + J * 4, 0);
  End;
End;

Function EIsoOpen(S, D : LongInt) : LongInt;
Var H, I, T, B, F, FL, K : LongInt;
Begin
  H := Dv[D].Host;
  Sx[S].NT := NIso;
  FillL(Sx[S].Desc, NIso * ITDSZ);
  For I := 0 To NIso - 1 Do
  Begin
    T := Sx[S].Desc + I * ITDSZ;
    B := Sx[S].Data + I * ISZ;
    WrL(T, 1);
    WrL(T + 36, B Or ((Sx[S].Ep And 15) Shl 8) Or (Dv[D].Addr And 127));
    WrL(T + 40, (B + $1000) Or $800 Or Sx[S].Mps);
    WrL(T + 44, (B + $2000) Or Sx[S].Mult);
    For K := 3 To 6 Do WrL(T + 36 + K * 4, B + K * $1000);
    EIsoArm(S, I);
  End;
  FL := Hs[H].Mem;
  For F := 0 To 1023 Do
  Begin
    T := Sx[S].Desc + (F Mod NIso) * ITDSZ;
    WrL(T, RdL(FL + F * 4));
    WrL(FL + F * 4, T);
  End;
  Sx[S].Last := ((ER32(H, $0C) Shr 3) + 2) And 1023;
  EIsoOpen := 0;
End;

Procedure EIsoUnlink(S, H : LongInt);
Var F, P, L, A, K, Lo, Hi : LongInt;
Begin
  Lo := Sx[S].Desc; Hi := Lo + NIso * ITDSZ;
  For F := 0 To 1023 Do
  Begin
    P := Hs[H].Mem + F * 4;
    K := 0;
    While K < 8 Do
    Begin
      L := RdL(P);
      If ((L And 1) <> 0) Or ((L And 6) <> 0) Then Break;
      A := L And $FFFFFFE0;
      If (A >= Lo) And (A < Hi) Then WrL(P, RdL(A))
      Else P := A;
      Inc(K);
    End;
  End;
  WaitMs(3);
End;

Procedure EIsoRead(S : LongInt; Var P : LongInt; PEnd : LongInt);
Var H, Cur, N, I, J, T, St, L, Room : LongInt;
Begin
  H := Dv[Sx[S].Dev].Host;
  Cur := (ER32(H, $0C) Shr 3) And 1023;
  N := (Cur - Sx[S].Last) And 1023;
  If N >= 1000 Then Exit;   { premiere trame pas encore passee }
  If N > NIso - 4 Then
  Begin
    { lu trop tard : les trames les plus anciennes sont perdues }
    Sx[S].Lost := Sx[S].Lost + N - (NIso - 4);
    Sx[S].GapPend := 1;
    Sx[S].Last := (Cur - (NIso - 4)) And 1023;
    N := NIso - 4;
  End;
  Room := 8 + 8 * (8 + Sx[S].PktSz);
  While N > 0 Do
  Begin
    If PEnd - P < Room Then Break;
    I := Sx[S].Last Mod NIso;
    T := Sx[S].Desc + I * ITDSZ;
    For J := 0 To 7 Do
      If EIsoUsed(S, I, J) Then
      Begin
        St := RdL(T + 4 + J * 4);
        If (St And $80000000) <> 0 Then
        Begin
          Inc(Sx[S].Lost);
          Sx[S].GapPend := 1;
        End
        Else If (St And $70000000) <> 0 Then
        Begin
          Inc(Sx[S].Errs);
          SEmit(S, P, 1, 0, 0, 0);
        End
        Else
        Begin
          L := (St Shr 16) And $FFF;
          Inc(Sx[S].Pkts);
          If L > 0 Then
          Begin
            If L < Sx[S].PktSz Then Inc(Sx[S].Shorts);
            SEmit(S, P, 0, L, Sx[S].Data + I * ISZ + J * Sx[S].PktSz, 0);
          End;
        End;
      End;
    EIsoArm(S, I);
    Sx[S].Last := (Sx[S].Last + 1) And 1023;
    Dec(N);
  End;
End;

{ --- EHCI en bloc --- }

Function EBlkTd(S, I : LongInt) : LongInt;
Begin
  EBlkTd := Sx[S].Desc + $100 + I * 64;
End;

Procedure EBlkRing(S : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Sx[S].NT - 1 Do
    ETd(EBlkTd(S, I), EBlkTd(S, (I + 1) Mod Sx[S].NT), 1, 1, 0, Sx[S].Data + I * BulkSz, BulkSz, True);
  Sx[S].Head := 0;
End;

Procedure EAsyncUnlink(H, Q : LongInt);
Var P, N, K, T0 : LongInt;
Begin
  P := Hs[H].Mem + E_A0Q;
  For K := 0 To 80 Do
  Begin
    N := RdL(P) And $FFFFFFE0;
    If N = Q Then
    Begin
      WrL(P, RdL(Q));
      { attendre que le controleur ait quitte ce QH (Async Advance) }
      EW32(H, 4, $20);
      EW32(H, 0, ER32(H, 0) Or $40);
      T0 := Ticks;
      While ((ER32(H, 4) And $20) = 0) And Not TimeOut(T0, 20) Do;
      EW32(H, 4, $20);
      Exit;
    End;
    If N = Hs[H].Mem + E_A0Q Then Exit;
    P := N;
  End;
End;

Function EBlkOpen(S, D : LongInt) : LongInt;
Var H, Q : LongInt;
Begin
  H := Dv[D].Host;
  Sx[S].NT := NBulkE;
  Q := Sx[S].Desc;
  Sx[S].Qh := Q;
  EQhInit(Q, Dv[D].Addr, Sx[S].Ep And 15, Sx[S].Mps, 0, 0, 0, EBlkTd(S, 0));
  If (Sx[S].Ep And $80) = 0 Then
  Begin
    { sortie : le qTD factice 0 (inactif) attend le premier envoi }
    Sx[S].NT := 2; Sx[S].Head := 0;
  End
  Else EBlkRing(S);
  WrL(Q, RdL(Hs[H].Mem + E_A0Q));
  WrL(Hs[H].Mem + E_A0Q, Q Or 2);
  EBlkOpen := 0;
End;

Procedure EBlkRead(S : LongInt; Var P : LongInt; PEnd : LongInt);
Var N, T, Tok, L, Q : LongInt;
Begin
  N := 0;
  While N < Sx[S].NT Do
  Begin
    T := EBlkTd(S, Sx[S].Head);
    Tok := RdL(T + 8);
    If (Tok And $80) <> 0 Then Break;
    If PEnd - P < BulkSz + 16 Then Break;
    If (Tok And $40) <> 0 Then
    Begin
      { arret (STALL, erreurs repetees) : repartir du debut de l'anneau }
      Inc(Sx[S].Errs); Inc(Sx[S].Resets);
      SEmit(S, P, 1, 0, 0, 0);
      EBlkRing(S);
      Q := Sx[S].Qh;
      WrL(Q + 16, EBlkTd(S, 0));
      WrL(Q + 20, 1);
      WrL(Q + 24, 0);
      Break;
    End;
    L := BulkSz - ((Tok Shr 16) And $7FFF);
    Inc(Sx[S].Pkts);
    If L < BulkSz Then
    Begin
      Inc(Sx[S].Shorts);
      SEmit(S, P, 0, L, Sx[S].Data + Sx[S].Head * BulkSz, 1 Shl 24);
    End
    Else SEmit(S, P, 0, L, Sx[S].Data + Sx[S].Head * BulkSz, 0);
    ETd(T, EBlkTd(S, (Sx[S].Head + 1) Mod Sx[S].NT), 1, 1, 0, Sx[S].Data + Sx[S].Head * BulkSz, BulkSz, True);
    Sx[S].Head := (Sx[S].Head + 1) Mod Sx[S].NT;
    Inc(N);
  End;
End;

{ --- xHCI --- }

Procedure XStrPut(S, K : LongInt);
Var Ctl, NPk, Bs, Tbc, Tl : LongInt;
Begin
  WrL(Sx[S].Blk + K * 16, 0);
  If Sx[S].Typ = 1 Then
  Begin
    NPk := (Sx[S].PktSz + Sx[S].Mps - 1) Div Sx[S].Mps;
    If NPk < 1 Then NPk := 1;
    Bs := Sx[S].Burst + 1;
    Tbc := (NPk + Bs - 1) Div Bs - 1;
    Tl := (NPk - 1) Mod Bs;
    Ctl := (5 Shl 10) Or (1 Shl 2) Or (1 Shl 5) Or ((Tbc And 3) Shl 7) Or ((Tl And 15) Shl 16) Or $80000000;
    Tl := XPut(Sx[S].Desc, Sx[S].NT + 1, Sx[S].RIdx, Sx[S].RCyc, Sx[S].Data + K * Sx[S].SlotSz, 0, Sx[S].PktSz, Ctl);
  End
  Else
    Tl := XPut(Sx[S].Desc, Sx[S].NT + 1, Sx[S].RIdx, Sx[S].RCyc, Sx[S].Data + K * BulkSz, 0, BulkSz,
               (1 Shl 10) Or (1 Shl 2) Or (1 Shl 5));
End;

Procedure XStrRing(S : LongInt);
Var K : LongInt;
Begin
  XRingInit(Sx[S].Desc, Sx[S].NT + 1);
  FillL(Sx[S].Blk, Sx[S].NT * 16);
  Sx[S].RIdx := 0; Sx[S].RCyc := 1; Sx[S].Head := 0;
  For K := 0 To Sx[S].NT - 1 Do XStrPut(S, K);
End;

Function XStrOpen(S, D, BInt : LongInt) : LongInt;
Var H, M, E, Sc, Cc, Iv, MaxDci, SMult : LongInt;
Begin
  H := Dv[D].Host; M := Dv[D].Mem;
  If (Sx[S].Ep And $80) = 0 Then Sx[S].Dci := (Sx[S].Ep And 15) * 2
  Else Sx[S].Dci := (Sx[S].Ep And 15) * 2 + 1;
  If Sx[S].Typ = 1 Then
  Begin
    Sx[S].SlotSz := 1024;
    While Sx[S].SlotSz < Sx[S].PktSz Do Sx[S].SlotSz := Sx[S].SlotSz * 2;
    Sx[S].NT := STR_DSZ Div Sx[S].SlotSz;
    If Sx[S].NT > 512 Then Sx[S].NT := 512;
  End
  Else If (Sx[S].Ep And $80) = 0 Then Sx[S].NT := NBulkO
  Else Sx[S].NT := NBulkX;
  If (Sx[S].Ep And $80) = 0 Then
  Begin
    { sortie : anneau vide, les TRB sont poses par UsbStrWrite }
    XRingInit(Sx[S].Desc, Sx[S].NT + 1);
    FillL(Sx[S].Blk, Sx[S].NT * 16);
    Sx[S].RIdx := 0; Sx[S].RCyc := 1; Sx[S].Head := 0;
  End
  Else XStrRing(S);
  FillL(M + DM_ICTX, 33 * 64);
  WrL(M + DM_ICTX + 4, 1 Or (1 Shl Sx[S].Dci));
  E := XInCtx(D, Sx[S].Dci);
  If Sx[S].Typ = 1 Then
  Begin
    If BInt < 1 Then BInt := 1;
    If BInt > 16 Then BInt := 16;
    If Dv[D].Speed >= 2 Then Iv := BInt - 1 Else Iv := BInt + 2;
    SMult := 0;
    If Dv[D].Speed >= 3 Then SMult := Sx[S].Mult - 1;
    WrL(E, (Iv Shl 16) Or ((SMult And 3) Shl 8));
    WrL(E + 4, (5 Shl 3) Or (Sx[S].Burst Shl 8) Or (Sx[S].Mps Shl 16));
    WrL(E + 16, (Sx[S].PktSz And $FFFF) Or ((Sx[S].PktSz And $FFFF) Shl 16));
  End
  Else If (Sx[S].Ep And $80) = 0 Then
  Begin
    WrL(E, 0);
    WrL(E + 4, (3 Shl 1) Or (2 Shl 3) Or (Sx[S].Burst Shl 8) Or (Sx[S].Mps Shl 16));
    WrL(E + 16, 1024);
  End
  Else
  Begin
    WrL(E, 0);
    WrL(E + 4, (3 Shl 1) Or (6 Shl 3) Or (Sx[S].Burst Shl 8) Or (Sx[S].Mps Shl 16));
    WrL(E + 16, BulkSz);
  End;
  WrL(E + 8, Sx[S].Desc Or 1);
  WrL(E + 12, 0);
  MaxDci := Dv[D].XMaxDci;
  If MaxDci < Sx[S].Dci Then MaxDci := Sx[S].Dci;
  If MaxDci < 1 Then MaxDci := 1;
  Sc := XInCtx(D, 0);
  WrL(Sc, (Dv[D].CtxSpeed Shl 20) Or (MaxDci Shl 27));
  WrL(Sc + 4, (Dv[D].Port + 1) Shl 16);
  Cc := XCmd(H, M + DM_ICTX, 0, 0, (12 Shl 10) Or (Dv[D].Slot Shl 24));
  If Cc <> 1 Then
  Begin
    XStrOpen := E_XACT;
    Exit;
  End;
  Dv[D].XMaxDci := MaxDci;
  If (Sx[S].Ep And $80) <> 0 Then WrL(Hs[H].Db + Dv[D].Slot * 4, Sx[S].Dci);
  XStrOpen := 0;
End;

Procedure XStrStop(S : LongInt);
Var D, H, M, Cc : LongInt;
Begin
  D := Sx[S].Dev; H := Dv[D].Host; M := Dv[D].Mem;
  If Dv[D].Slot <= 0 Then Exit;
  Cc := XCmd(H, 0, 0, 0, (15 Shl 10) Or (Sx[S].Dci Shl 16) Or (Dv[D].Slot Shl 24));
  FillL(M + DM_ICTX, 33 * 64);
  WrL(M + DM_ICTX, 1 Shl Sx[S].Dci);
  WrL(M + DM_ICTX + 4, 1);
  WrL(XInCtx(D, 0), (Dv[D].CtxSpeed Shl 20) Or (Dv[D].XMaxDci Shl 27));
  WrL(XInCtx(D, 0) + 4, (Dv[D].Port + 1) Shl 16);
  Cc := XCmd(H, M + DM_ICTX, 0, 0, (12 Shl 10) Or (Dv[D].Slot Shl 24));
End;

Procedure XStrRead(S : LongInt; Var P : LongInt; PEnd : LongInt);
Var D, H, K, J, N, Cc, L, Rem, Need, Any : LongInt; Found : Boolean;
Begin
  D := Sx[S].Dev; H := Dv[D].Host;
  XEvents(H);
  If Sx[S].Typ = 1 Then Need := Sx[S].PktSz + 16 Else Need := BulkSz + 16;
  N := 0; Any := Sx[S].Kick;
  Sx[S].Kick := 0;
  While N < Sx[S].NT Do
  Begin
    K := Sx[S].Head;
    If PEnd - P < Need Then Break;
    If RdL(Sx[S].Blk + K * 16) = 0 Then
    Begin
      If Sx[S].Typ <> 1 Then Break;
      { isochrone : un TD saute (service manque) se voit a un TD suivant fait }
      Found := False;
      For J := 1 To Sx[S].NT - 1 Do
        If RdL(Sx[S].Blk + ((K + J) Mod Sx[S].NT) * 16) <> 0 Then
        Begin
          Found := True;
          Break;
        End;
      If Not Found Then Break;
      Inc(Sx[S].Lost);
      Sx[S].GapPend := 1;
    End
    Else
    Begin
      Cc := RdL(Sx[S].Blk + K * 16 + 4);
      Rem := RdL(Sx[S].Blk + K * 16 + 8);
      If Sx[S].Typ = 1 Then L := Sx[S].PktSz - Rem Else L := BulkSz - Rem;
      If (Cc = 1) Or (Cc = 13) Then
      Begin
        Inc(Sx[S].Pkts);
        If (Cc = 13) Or (L < Sx[S].PktSz) Then Inc(Sx[S].Shorts);
        If Sx[S].Typ = 1 Then
        Begin
          If L > 0 Then SEmit(S, P, 0, L, Sx[S].Data + K * Sx[S].SlotSz, 0);
        End
        Else If L < BulkSz Then SEmit(S, P, 0, L, Sx[S].Data + K * BulkSz, 1 Shl 24)
        Else SEmit(S, P, 0, L, Sx[S].Data + K * BulkSz, 0);
      End
      Else If (Cc = 23) Or (Cc = 18) Then
      Begin
        { service manque ou TD saute }
        Inc(Sx[S].Lost);
        Sx[S].GapPend := 1;
      End
      Else
      Begin
        Inc(Sx[S].Errs);
        SEmit(S, P, 1, 0, 0, 0);
        If Sx[S].Typ <> 1 Then
        Begin
          { en bloc : point d'acces arrete, repartir du debut de l'anneau }
          Inc(Sx[S].Resets);
          Cc := XCmd(H, 0, 0, 0, (14 Shl 10) Or (Sx[S].Dci Shl 16) Or (Dv[D].Slot Shl 24));
          XStrRing(S);
          Cc := XCmd(H, Sx[S].Desc Or 1, 0, 0, (16 Shl 10) Or (Sx[S].Dci Shl 16) Or (Dv[D].Slot Shl 24));
          WrL(Hs[H].Db + Dv[D].Slot * 4, Sx[S].Dci);
          Exit;
        End;
      End;
    End;
    XStrPut(S, K);
    Any := 1;
    Sx[S].Head := (K + 1) Mod Sx[S].NT;
    Inc(N);
  End;
  If Any <> 0 Then WrL(Hs[H].Db + Dv[D].Slot * 4, Sx[S].Dci);
End;

{ arreter un flux ; Alive : le peripherique est encore branche }
Procedure StrStop(S : LongInt; Alive : Boolean);
Var D, H : LongInt;
Begin
  If Sx[S].Used <> 1 Then Exit;
  D := Sx[S].Dev; H := Dv[D].Host;
  If Hs[H].Typ = HT_EHCI Then
  Begin
    If Sx[S].Typ = 1 Then EIsoUnlink(S, H)
    Else EAsyncUnlink(H, Sx[S].Qh);
  End
  Else If Alive Then XStrStop(S);
  Sx[S].Used := 2;
End;

{ peripherique debranche : ses flux s'arretent }
Procedure StrKillDev(D : LongInt);
Var S : LongInt;
Begin
  For S := 0 To MaxStr - 1 Do
    If (Sx[S].Used = 1) And (Sx[S].Dev = D) Then StrStop(S, False);
End;

{ ==================================================================== }
{ Manettes                                                              }
{ ==================================================================== }

Function KindName(D : LongInt) : String;
Begin
  Case Dv[D].Kind Of
    K_GIP : KindName := 'Manette Xbox One (GIP)';
    K_X360 : KindName := 'Manette Xbox 360 (XInput)';
    K_HIDPAD :
      If Dv[D].AppUse = $00010004 Then KindName := 'Joystick HID'
      Else KindName := 'Manette HID';
    K_HIDTEST :
      If Dv[D].Absolute <> 0 Then KindName := 'Tablette HID (manette d''essai)'
      Else KindName := 'Souris HID (manette d''essai)';
    K_KBD : KindName := 'Clavier HID';
    K_MOUSE :
      If Dv[D].Absolute <> 0 Then KindName := 'Tablette HID'
      Else KindName := 'Souris HID';
    K_HUB : KindName := 'Concentrateur USB (non g'#130'r'#130')';
    K_STORAGE : KindName := 'Stockage de masse USB';
    K_VIDEO : KindName := 'Cam'#130'ra USB (UVC)';
    K_AUDIO : KindName := 'Audio USB';
    K_TVTUNER : KindName := 'Syntoniseur TV USB (Mygica A681B)';
    K_BLUETOOTH : KindName := 'Adaptateur Bluetooth (HCI)';
    K_UPS : KindName := 'Onduleur USB (HID Power Device)';
  Else
    KindName := 'P'#130'riph'#130'rique USB (classe ' + HexN(Dv[D].Cls, 2) + 'h)';
  End;
End;

Function ProtoName(D : LongInt) : String;
Begin
  Case Dv[D].Kind Of
    K_GIP : ProtoName := 'Xbox One (GIP)';
    K_X360 : ProtoName := 'Xbox 360 (XInput)';
    K_HIDPAD :
      If Dv[D].AppUse = $00010004 Then ProtoName := 'HID joystick'
      Else If Dv[D].AppUse = $00010008 Then ProtoName := 'HID multi-axes'
      Else ProtoName := 'HID manette';
    K_HIDTEST :
      If Dv[D].Absolute <> 0 Then ProtoName := 'HID tablette (mode d''essai)'
      Else ProtoName := 'HID souris (mode d''essai)';
  Else
    ProtoName := '';
  End;
End;

Function HostTypeName(T : LongInt) : String;
Begin
  Case T Of
    HT_UHCI : HostTypeName := 'UHCI';
    HT_OHCI : HostTypeName := 'OHCI';
    HT_EHCI : HostTypeName := 'EHCI';
  Else
    HostTypeName := 'xHCI';
  End;
End;

{ TGpInfo de la manette P (d'apres son peripherique) }
Procedure FillInfo(P : LongInt);
Var D, A, V, K : LongInt; S : String;
Begin
  D := Pads[P].Dev;
  If D < 0 Then Exit;
  A := LongInt(@Pads[P].Info);
  FillB(A, 512, 0);
  WrL(A, Dv[D].Vid); WrL(A + 4, Dv[D].Pid);
  Case Dv[D].Kind Of
    K_X360 : V := 1;
    K_GIP : V := 2;
    K_HIDPAD, K_HIDTEST : V := 3;
  Else
    V := 0;
  End;
  WrL(A + 8, V);
  WrL(A + 12, Hs[Dv[D].Host].Typ);
  WrL(A + 16, Dv[D].Host);
  WrL(A + 20, Dv[D].Port + 1);
  WrL(A + 24, Dv[D].Speed);
  WrL(A + 28, Dv[D].BcdUsb);
  WrL(A + 32, Dv[D].BcdDev);
  WrL(A + 36, Dv[D].Mps0);
  WrL(A + 40, Dv[D].Addr);
  If Dv[D].EpIn <> 0 Then WrL(A + 44, Dv[D].EpIn Or $80);
  WrL(A + 48, Dv[D].EpOut);
  WrL(A + 52, Dv[D].Interval);
  Case Dv[D].Kind Of
    K_GIP :
      Begin
        If (Dv[D].Flags And F_SHARE) <> 0 Then WrL(A + 56, 16) Else WrL(A + 56, 15);
        WrL(A + 60, 6); WrL(A + 64, 1); WrL(A + 68, 18);
      End;
    K_X360 :
      Begin
        WrL(A + 56, 15); WrL(A + 60, 6); WrL(A + 64, 1); WrL(A + 68, 20);
      End;
  Else
    Begin
      WrL(A + 56, Dv[D].NBtn); WrL(A + 60, Dv[D].NAxe); WrL(A + 64, 0);
      K := (Dv[D].RepBits + 7) Div 8;
      If Dv[D].RepId > 0 Then Inc(K);
      WrL(A + 68, K);
    End;
  End;
  WrB(A + 72, Dv[D].ICls); WrB(A + 73, Dv[D].ISub); WrB(A + 74, Dv[D].IProto);
  WrL(A + 76, Dv[D].Errors);
  WrL(A + 80, Dv[D].IfNum);
  PutStr(A + 128, Dv[D].Manu, 64);
  S := Dv[D].Prod;
  If S = '' Then
  Begin
    K := PadIdFind(Dv[D].Vid, Dv[D].Pid);
    If K >= 0 Then S := PadIdName[K];
  End;
  PutStr(A + 192, S, 64);
  PutStr(A + 256, Dv[D].Ser, 64);
  PutStr(A + 320, ProtoName(D), 64);
  PutStr(A + 384, Hs[Dv[D].Host].Name, 64);
End;

Procedure ZeroState(P : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 15 Do Pads[P].St[K] := 0;
  Pads[P].St[ST_HAT] := -1;
End;

{ une manette pour le peripherique D : la meme qu'avant (debranchee puis
  rebranchee au meme endroit), sinon une debranchee du meme modele (VID/PID,
  rebranchee sur un autre port), sinon la premiere debranchee, sinon une
  libre. Une manette rebranchee reprend ainsi son numero : un joueur seul
  reste la manette 1 et le jeu, regle sur la manette 1, reprend sans passer
  par son menu Manette. }
Function AssignPad(D : LongInt) : LongInt;
Var P, R : LongInt;
Begin
  R := -1;
  For P := 0 To MaxPad - 1 Do
    If (R < 0) And (Pads[P].Used <> 0) And (Pads[P].Dev < 0) And (Pads[P].Vid = Dv[D].Vid) And
       (Pads[P].Pid = Dv[D].Pid) And (Pads[P].Host = Dv[D].Host) And (Pads[P].Port = Dv[D].Port) Then R := P;
  For P := 0 To MaxPad - 1 Do
    If (R < 0) And (Pads[P].Used <> 0) And (Pads[P].Dev < 0) And (Pads[P].Vid = Dv[D].Vid) And
       (Pads[P].Pid = Dv[D].Pid) Then R := P;
  For P := 0 To MaxPad - 1 Do
    If (R < 0) And (Pads[P].Used <> 0) And (Pads[P].Dev < 0) Then R := P;
  For P := 0 To MaxPad - 1 Do
    If (R < 0) And (Pads[P].Used = 0) Then R := P;
  AssignPad := R;
  If R < 0 Then Exit;
  Pads[R].Used := 1;
  Pads[R].Dev := D;
  Pads[R].Vid := Dv[D].Vid; Pads[R].Pid := Dv[D].Pid;
  Pads[R].Host := Dv[D].Host; Pads[R].Port := Dv[D].Port;
  ZeroState(R);
  Pads[R].St[ST_CONN] := 1;
  Dv[D].Pad := R;
  NPads := 0;
  For P := 0 To MaxPad - 1 Do
    If Pads[P].Used <> 0 Then Inc(NPads);
  FillInfo(R);
End;

Function SendOut(D, Len : LongInt) : LongInt;
Begin
  SendOut := HcOut(D, Len);
End;

{ ==================================================================== }
{ Enumeration                                                           }
{ ==================================================================== }

{ chaine USB (UTF-16LE) -> ASCII (? hors de l'ASCII) }
Function GetString(D, Idx, Lang : LongInt) : String;
Var R, K, C, M : LongInt; S : String;
Begin
  GetString := '';
  If Idx = 0 Then Exit;
  R := Ctl(D, $80, 6, $0300 Or Idx, Lang, 255);
  If R < 4 Then Exit;
  M := Dv[D].Mem + DM_CBUF;
  If RdB(M) < R Then R := RdB(M);
  S := '';
  K := 2;
  While (K + 1 < R) And (Length(S) < 63) Do
  Begin
    C := RdB(M + K) Or (RdB(M + K + 1) Shl 8);
    If (C >= 32) And (C < 127) Then S := S + Chr(C)
    Else If C <> 0 Then S := S + '?';
    K := K + 2;
  End;
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  GetString := S;
End;

{ interfaces relevees dans le descripteur de configuration }
Const MaxIf = 8;
Var
  IfN, IfCls, IfSub, IfProto, IfEpIn, IfMpsIn, IfIvIn, IfEpOut, IfMpsOut, IfRepLen : Array[0..MaxIf - 1] Of LongInt;
  NIf : LongInt;

Procedure ParseConfig(D : LongInt);
Var A, Len, P, L, T, Cur, Ep, Attr : LongInt;
Begin
  NIf := 0;
  A := LongInt(@Dv[D].Desc) + 18;
  Len := Dv[D].DescLen - 18;
  P := 0; Cur := -1;
  While P + 1 < Len Do
  Begin
    L := RdB(A + P); T := RdB(A + P + 1);
    If L < 2 Then Break;
    If T = 2 Then Dv[D].CfgVal := RdB(A + P + 5)
    Else If T = 4 Then
    Begin
      Cur := -1;
      If (RdB(A + P + 3) = 0) And (NIf < MaxIf) Then
      Begin
        Cur := NIf;
        IfN[Cur] := RdB(A + P + 2);
        IfCls[Cur] := RdB(A + P + 5); IfSub[Cur] := RdB(A + P + 6); IfProto[Cur] := RdB(A + P + 7);
        IfEpIn[Cur] := 0; IfMpsIn[Cur] := 0; IfIvIn[Cur] := 0; IfEpOut[Cur] := 0; IfMpsOut[Cur] := 0;
        IfRepLen[Cur] := 0;
        Inc(NIf);
      End;
    End
    Else If (T = $21) And (Cur >= 0) And (L >= 9) Then
    Begin
      If RdB(A + P + 6) = $22 Then IfRepLen[Cur] := RdB(A + P + 7) Or (RdB(A + P + 8) Shl 8);
    End
    Else If (T = 5) And (Cur >= 0) And (L >= 7) Then
    Begin
      Ep := RdB(A + P + 2); Attr := RdB(A + P + 3) And 3;
      If Attr = 3 Then
      Begin
        If ((Ep And $80) <> 0) And (IfEpIn[Cur] = 0) Then
        Begin
          IfEpIn[Cur] := Ep And 15;
          IfMpsIn[Cur] := (RdB(A + P + 4) Or (RdB(A + P + 5) Shl 8)) And $7FF;
          IfIvIn[Cur] := RdB(A + P + 6);
        End
        Else If ((Ep And $80) = 0) And (IfEpOut[Cur] = 0) Then
        Begin
          IfEpOut[Cur] := Ep And 15;
          IfMpsOut[Cur] := (RdB(A + P + 4) Or (RdB(A + P + 5) Shl 8)) And $7FF;
        End;
      End;
    End;
    P := P + L;
  End;
End;

Procedure UseIf(D, I : LongInt);
Begin
  Dv[D].IfNum := IfN[I];
  Dv[D].ICls := IfCls[I]; Dv[D].ISub := IfSub[I]; Dv[D].IProto := IfProto[I];
  Dv[D].EpIn := IfEpIn[I]; Dv[D].MpsIn := IfMpsIn[I];
  Dv[D].EpOut := IfEpOut[I]; Dv[D].MpsOut := IfMpsOut[I];
  If Dv[D].MpsOut > 64 Then Dv[D].MpsOut := 64;
  Dv[D].InLen := Dv[D].MpsIn;
  If Dv[D].InLen > SlotSz Then Dv[D].InLen := SlotSz;
  { intervalle en ms }
  If Dv[D].Speed >= 2 Then
  Begin
    If (IfIvIn[I] >= 1) And (IfIvIn[I] <= 16) Then Dv[D].Interval := (1 Shl (IfIvIn[I] - 1)) Div 8
    Else Dv[D].Interval := 1;
    If Dv[D].Interval < 1 Then Dv[D].Interval := 1;
  End
  Else Dv[D].Interval := IfIvIn[I];
End;

{ descripteur de rapport d'un onduleur (HID Power Device) : la premiere
  collection d'application (A1h 01h) suit l'usage 84h:04h (UPS), 84h:05h
  (Power Supply) ou un usage de la page 85h (Battery System) }
Function HidIsPower(Src, Len : LongInt) : Boolean;
Var P, B, Sz, V, K, Pg, U : LongInt;
Begin
  HidIsPower := False;
  P := 0; Pg := 0; U := -1;
  While P < Len Do
  Begin
    B := RdB(Src + P);
    If B = $FE Then Exit;
    Sz := B And 3;
    If Sz = 3 Then Sz := 4;
    V := 0;
    For K := Sz - 1 DownTo 0 Do
      If P + 1 + K < Len Then V := (V Shl 8) Or RdB(Src + P + 1 + K);
    P := P + 1 + Sz;
    If (B And $FC) = $04 Then Pg := V
    Else If (B And $FC) = $08 Then
    Begin
      If Sz = 4 Then U := V Else U := (Pg Shl 16) Or V;
    End
    Else If (B And $FC) = $A0 Then
    Begin
      HidIsPower := (V = 1) And ((U = $00840004) Or (U = $00840005) Or (((U Shr 16) And $FFFF) = $85));
      Exit;
    End;
  End;
End;

{ HID : descripteur de rapport de l'interface I -> resultat de HidParse
  (avec le mode d'essai force, pour reconnaitre aussi souris et tablettes) ;
  3 : onduleur (HID Power Device, pour UPS.EXE) }
Function HidProbe(D, I : LongInt) : LongInt;
Var R, L, Sv : LongInt;
Begin
  HidProbe := 0;
  L := IfRepLen[I];
  If (L <= 0) Or (L > CBufSz) Then L := CBufSz;
  { SET_IDLE (0 : rapport seulement quand l'etat change) ; SET_PROTOCOL
    (rapport) pour une interface d'amorcage ; erreurs ignorees }
  R := Ctl(D, $21, $0A, 0, IfN[I], 0);
  If IfSub[I] = 1 Then R := Ctl(D, $21, $0B, 1, IfN[I], 0);
  R := Ctl(D, $81, 6, $2200, IfN[I], L);
  If R <= 0 Then Exit;
  If HidIsPower(Dv[D].Mem + DM_CBUF, R) Then
  Begin
    HidProbe := 3;
    Exit;
  End;
  Sv := TestMode;
  TestMode := 1;
  HidProbe := HidParse(D, Dv[D].Mem + DM_CBUF, R);
  TestMode := Sv;
End;

{ Enumerer le peripherique du port P du controleur H }
Function EnumPort(H, P : LongInt) : Boolean;
Var
  X, Sp, D, K, R, M, Lang, Tot, IM, IP, IS, Best, BKind, Hr, BInt, UpsI : LongInt;
  Ok : Boolean;
Begin
  EnumPort := False;
  UpsI := -1;
  X := PI(H, P);
  Sp := HcPortReset(H, P);
  If Sp = -2 Then
  Begin
    Ps[X].Comp := 1;
    Ps[X].Desc := 'Rendu au contr'#147'leur compagnon (OHCI/UHCI)';
    EnumPort := True;
    Exit;
  End;
  If Sp < 0 Then
  Begin
    If (Hs[H].Typ = HT_EHCI) Then Ps[X].Desc := 'Pleine ou basse vitesse (sans compagnon)'
    Else Ps[X].Desc := 'Erreur de remise '#133' z'#130'ro du port';
    Exit;
  End;
  { peripherique libre de ce controleur (adresse = rang + 1) }
  D := -1;
  For K := H * DevPerHost To H * DevPerHost + DevPerHost - 1 Do
    If (D < 0) And (Dv[K].Used = 0) Then D := K;
  If D < 0 Then
  Begin
    Ps[X].Desc := 'Trop de p'#130'riph'#130'riques';
    Exit;
  End;
  If Dv[D].Mem = 0 Then Dv[D].Mem := DmaAlloc(DM_SIZE, 1024);
  If Dv[D].Mem = 0 Then
  Begin
    Ps[X].Desc := 'M'#130'moire insuffisante';
    Exit;
  End;
  M := Dv[D].Mem;
  Dv[D].Used := 1; Dv[D].Host := H; Dv[D].Port := P; Dv[D].Speed := Sp; Dv[D].Addr := 0;
  Dv[D].Slot := 0; Dv[D].Pad := -1; Dv[D].Kind := K_NONE; Dv[D].Errors := 0; Dv[D].Reports := 0;
  Dv[D].EpIn := 0; Dv[D].EpOut := 0; Dv[D].InCnt := 0; Dv[D].InHead := 0; Dv[D].NFld := 0;
  Dv[D].Manu := ''; Dv[D].Prod := ''; Dv[D].Ser := ''; Dv[D].DescLen := 0; Dv[D].RawLen := 0;
  Dv[D].GipSeq := 0; Dv[D].Guide := 0; Dv[D].AckSeq := -1; Dv[D].InitDone := 0; Dv[D].Flags := 0;
  Dv[D].RepId := -1; Dv[D].AppUse := 0; Dv[D].Absolute := 0; Dv[D].Cls := 0;
  Dv[D].ICls := 0; Dv[D].ISub := 0; Dv[D].IProto := 0; Dv[D].IfNum := 0; Dv[D].Interval := 0;
  Dv[D].Gen := GenCtr And $FFFF; Inc(GenCtr); Dv[D].XMaxDci := 1;
  IntOn[D] := 0; IntGen[D] := -1; IntBInt[D] := 0;
  For K := 0 To MaxIntQ - 1 Do
    If IqDev[K] = D + 1 Then IqDev[K] := 0;
  Case Sp Of
    0, 1 : Dv[D].Mps0 := 8;
    2 : Dv[D].Mps0 := 64;
  Else
    Dv[D].Mps0 := 512;
  End;
  Ps[X].Dev := D;
  Ok := False;
  If Hs[H].Typ = HT_XHCI Then
  Begin
    If XhciAddress(D) Then
    Begin
      R := Ctl(D, $80, 6, $0100, 0, 8);
      If R >= 8 Then
      Begin
        K := RdB(M + DM_CBUF + 7);
        If Sp >= 3 Then K := 1 Shl K;
        If (K >= 8) And (K <> Dv[D].Mps0) Then
        Begin
          Dv[D].Mps0 := K;
          Ok := XhciMps0(D);
        End
        Else Ok := True;
      End;
    End;
  End
  Else
  Begin
    R := Ctl(D, $80, 6, $0100, 0, 8);
    If R < 8 Then
    Begin
      { nouvel essai apres une autre remise a zero }
      If HcPortReset(H, P) >= 0 Then R := Ctl(D, $80, 6, $0100, 0, 8);
    End;
    If R >= 8 Then
    Begin
      K := RdB(M + DM_CBUF + 7);
      If (K = 8) Or (K = 16) Or (K = 32) Or (K = 64) Then Dv[D].Mps0 := K;
      R := Ctl(D, 0, 5, (D Mod DevPerHost) + 1, 0, 0);
      If R >= 0 Then
      Begin
        WaitMs(10);
        Dv[D].Addr := (D Mod DevPerHost) + 1;
        Ok := True;
      End;
    End;
  End;
  If Ok Then
  Begin
    R := Ctl(D, $80, 6, $0100, 0, 18);
    Ok := R >= 18;
  End;
  If Not Ok Then
  Begin
    Ps[X].Desc := 'Erreur d''' + #130'num'#130'ration';
    HcDevStop(D);
    Dv[D].Used := 0;
    Ps[X].Dev := -1;
    HcPortOff(H, P);
    Exit;
  End;
  CopyB(M + DM_CBUF, LongInt(@Dv[D].Desc), 18);
  Dv[D].BcdUsb := RdW(M + DM_CBUF + 2);
  Dv[D].Cls := RdB(M + DM_CBUF + 4);
  Dv[D].Vid := RdW(M + DM_CBUF + 8);
  Dv[D].Pid := RdW(M + DM_CBUF + 10);
  Dv[D].BcdDev := RdW(M + DM_CBUF + 12);
  IM := RdB(M + DM_CBUF + 14); IP := RdB(M + DM_CBUF + 15); IS := RdB(M + DM_CBUF + 16);
  Dv[D].DescLen := 18;
  { configuration : 9 octets, puis en entier }
  R := Ctl(D, $80, 6, $0200, 0, 9);
  If R >= 9 Then
  Begin
    Tot := RdW(M + DM_CBUF + 2);
    If Tot > CBufSz Then Tot := CBufSz;
    If Tot < 9 Then Tot := 9;
    R := Ctl(D, $80, 6, $0200, 0, Tot);
    If R > 0 Then
    Begin
      CopyB(M + DM_CBUF, LongInt(@Dv[D].Desc) + 18, R);
      Dv[D].DescLen := 18 + R;
    End;
  End;
  { chaines }
  Lang := $0409;
  If (IM <> 0) Or (IP <> 0) Or (IS <> 0) Then
  Begin
    R := Ctl(D, $80, 6, $0300, 0, 255);
    If R >= 4 Then Lang := RdW(M + DM_CBUF + 2);
    Dv[D].Manu := GetString(D, IM, Lang);
    Dv[D].Prod := GetString(D, IP, Lang);
    Dv[D].Ser := GetString(D, IS, Lang);
  End;
  ParseConfig(D);
  If Dv[D].CfgVal <> 0 Then R := Ctl(D, 0, 9, Dv[D].CfgVal, 0, 0);
  { choix de l'interface : GIP, XInput, puis HID }
  Best := -1; BKind := K_NONE;
  For K := 0 To NIf - 1 Do
    If (Best < 0) And (IfCls[K] = $FF) And (IfSub[K] = $47) And (IfProto[K] = $D0) And (IfN[K] = 0) And (IfEpIn[K] <> 0) Then
    Begin
      Best := K; BKind := K_GIP;
    End;
  For K := 0 To NIf - 1 Do
    If (Best < 0) And (IfCls[K] = $FF) And (IfSub[K] = $5D) And (IfProto[K] = $01) And (IfEpIn[K] <> 0) Then
    Begin
      Best := K; BKind := K_X360;
    End;
  For K := 0 To NIf - 1 Do
    If (Best < 0) And (IfCls[K] = 3) And (IfEpIn[K] <> 0) Then
    Begin
      If (IfSub[K] = 1) And (IfProto[K] = 1) Then
      Begin
        If BKind = K_NONE Then
        Begin
          BKind := K_KBD;
          UseIf(D, K);
        End;
      End
      Else
      Begin
        UseIf(D, K);
        Hr := HidProbe(D, K);
        If Hr = 1 Then
        Begin
          Best := K; BKind := K_HIDPAD;
        End
        Else If Hr = 2 Then
        Begin
          If TestMode <> 0 Then
          Begin
            Best := K; BKind := K_HIDTEST;
          End
          Else If (BKind = K_NONE) Or (BKind = K_KBD) Then BKind := K_MOUSE;
        End
        Else If Hr = 3 Then
        Begin
          { onduleur : son point d'interruption est lu par UPS.EXE
            (UsbIntOpen), pas par GpPoll }
          If (BKind = K_NONE) Or (BKind = K_KBD) Or (BKind = K_MOUSE) Then
          Begin
            BKind := K_UPS;
            IntBInt[D] := IfIvIn[K];
            UpsI := K;
          End;
        End
        Else If (BKind = K_NONE) And (IfProto[K] = 2) Then BKind := K_MOUSE;
      End;
    End;
  { onduleur : l'interface HID du descripteur Power Device }
  If (BKind = K_UPS) And (UpsI >= 0) Then UseIf(D, UpsI);
  { adaptateur Bluetooth (HCI sur USB) : interface E0h/01h/01h (sans fil,
    radiofrequence, Bluetooth), ou FFh/01h/01h chez Broadcom et Apple ; il
    l'emporte sur une interface HID (clavier ou souris du mode HID proxy).
    Le point d'interruption des evenements n'est pas ouvert ici :
    BLUETOOT.EXE l'ouvre par UsbIntOpen }
  If Best < 0 Then
    For K := 0 To NIf - 1 Do
      If (BKind <> K_BLUETOOTH) And (IfEpIn[K] <> 0) And (IfSub[K] = 1) And (IfProto[K] = 1) And
         ((IfCls[K] = $E0) Or ((IfCls[K] = $FF) And ((Dv[D].Vid = $0A5C) Or (Dv[D].Vid = $05AC)))) Then
      Begin
        BKind := K_BLUETOOTH;
        UseIf(D, K);
        IntBInt[D] := IfIvIn[K];
      End;
  { camera : une interface video (0Eh) l'emporte sur l'interface HID des
    boutons ; le canal n'est pas ouvert ici, CAMERA.DLL s'en charge }
  For K := NIf - 1 DownTo 0 Do
    If (Best < 0) And (IfCls[K] = $0E) And (IfSub[K] = 1) Then
    Begin
      BKind := K_VIDEO;
      UseIf(D, K);
    End;
  If (Best < 0) And (BKind = K_NONE) Then
    For K := NIf - 1 DownTo 0 Do
      If IfCls[K] = 1 Then
      Begin
        BKind := K_AUDIO;
        UseIf(D, K);
      End;
  If (BKind = K_NONE) And (NIf > 0) Then
  Begin
    UseIf(D, 0);
    If (IfCls[0] = 9) Or (Dv[D].Cls = 9) Then BKind := K_HUB
    Else If IfCls[0] = 8 Then BKind := K_STORAGE
    Else BKind := K_OTHER;
  End;
  If BKind = K_NONE Then BKind := K_OTHER;
  { syntoniseurs TV Geniatech/Mygica (MxL69x, pont DVBSky) : classe FFh }
  If (Best < 0) And (Dv[D].Vid = $1F4D) And
     ((Dv[D].Pid = $692F) Or (Dv[D].Pid = $E691) Or (Dv[D].Pid = $692A)) Then BKind := K_TVTUNER;
  Dv[D].Kind := BKind;
  If Best >= 0 Then
  Begin
    UseIf(D, Best);
    BInt := IfIvIn[Best];
    K := PadIdFind(Dv[D].Vid, Dv[D].Pid);
    If K >= 0 Then Dv[D].Flags := PadIdFlags[K];
    If (BKind = K_HIDPAD) Or (BKind = K_HIDTEST) Then
    Begin
      { la sonde a pu lire une autre interface : relire celle-ci }
      Hr := HidProbe(D, Best);
      HidMap(D);
    End;
    If BKind = K_GIP Then
    Begin
      { interface audio (1) au reglage 0 (xpad.c) }
      For K := 0 To NIf - 1 Do
        If IfN[K] = 1 Then R := Ctl(D, $01, $0B, 0, 1, 0);
    End;
    If HcPipeSetup(D, BInt) Then
    Begin
      K := AssignPad(D);
      While Dv[D].InCnt < NSlot - 1 Do HcArm(D);
      If BKind = K_GIP Then
      Begin
        Dv[D].InitDone := 0;
        Repeat
          R := GipNextInit(D, M + DM_OUT);
          If R > 0 Then
          Begin
            CopyB(M + DM_OUT, LongInt(@Dv[D].Raw), 0);
            If SendOut(D, R) < 0 Then;
          End;
        Until R = 0;
      End
      Else If (BKind = K_X360) And (K >= 0) Then
      Begin
        R := X360LedPkt(2 + (K Mod 4), M + DM_OUT);
        If SendOut(D, R) < 0 Then;
      End;
    End
    Else
    Begin
      Dv[D].EpIn := 0;
      Ps[X].Desc := 'Erreur de configuration des points d''acc'#138's';
    End;
  End;
  Ps[X].Speed := Sp;
  If Ps[X].Desc = '' Then Ps[X].Desc := KindName(D);
  EnumPort := True;
End;

{ debranchement : la manette garde sa place (Connected = 0) }
Procedure Detach(H, P : LongInt);
Var X, D, Pd : LongInt;
Begin
  X := PI(H, P);
  D := Ps[X].Dev;
  If D >= 0 Then
  Begin
    Pd := Dv[D].Pad;
    If (Pd >= 0) And (Pads[Pd].Dev = D) Then
    Begin
      FillInfo(Pd);
      Pads[Pd].Dev := -1;
      ZeroState(Pd);
    End;
    StrKillDev(D);
    HcDevStop(D);
    Dv[D].Used := 0;
    Dv[D].Pad := -1;
  End;
  Ps[X].Dev := -1;
  Ps[X].En := 0;
  Ps[X].Speed := 0;
  Ps[X].Desc := '';
End;

{ relire les ports racine ; Now : branchement sans attente (GpOpen) }
Procedure ScanPorts(H : LongInt; Now : Boolean);
Var P, S, X, T : LongInt;
Begin
  T := Ticks;
  For P := 0 To Hs[H].NPorts - 1 Do
  Begin
    X := PI(H, P);
    S := HcPortStat(H, P);
    If (S And 8) <> 0 Then
    Begin
      { port rendu au compagnon (EHCI) }
      If Ps[X].Dev >= 0 Then Detach(H, P);
      Ps[X].Comp := 1;
      Ps[X].Conn := S And 1;
      Ps[X].Desc := 'Rendu au contr'#147'leur compagnon (OHCI/UHCI)';
      If (S And 4) <> 0 Then HcPortClear(H, P);
      Continue;
    End;
    If (S And 4) <> 0 Then
    Begin
      HcPortClear(H, P);
      If Ps[X].Dev >= 0 Then Detach(H, P);
      Ps[X].Pend := 0;
      Ps[X].Fails := 0;
      Ps[X].Comp := 0;
      Ps[X].Desc := '';
    End;
    If (S And 1) = 0 Then
    Begin
      If Ps[X].Dev >= 0 Then Detach(H, P);
      Ps[X].Conn := 0; Ps[X].En := 0; Ps[X].Pend := 0; Ps[X].Comp := 0; Ps[X].Fails := 0;
      Ps[X].Speed := 0; Ps[X].Desc := '';
      Continue;
    End;
    Ps[X].Conn := 1;
    If (Ps[X].Dev < 0) And (Ps[X].Comp = 0) And (Ps[X].Fails < 3) Then
    Begin
      If Ps[X].Pend = 0 Then
      Begin
        Ps[X].Pend := 1;
        Ps[X].Tick := T;
      End;
      If Now Or (T - Ps[X].Tick >= 100) Then
      Begin
        Ps[X].Pend := 0;
        Ps[X].Desc := '';
        If Not EnumPort(H, P) Then Inc(Ps[X].Fails);
        S := HcPortStat(H, P);
        If (S And 4) <> 0 Then HcPortClear(H, P);
      End;
    End;
    If (S And 2) <> 0 Then Ps[X].En := 1 Else Ps[X].En := 0;
    If Ps[X].Dev >= 0 Then Ps[X].Speed := Dv[Ps[X].Dev].Speed;
  End;
End;

{ rapport recu par le peripherique D (tampon A, N octets) }
Procedure GotReport(D, A, N : LongInt);
Var P, K : LongInt;
Begin
  If N > SlotSz Then N := SlotSz;
  CopyB(A, LongInt(@Dv[D].Raw), N);
  Dv[D].RawLen := N;
  Inc(Dv[D].Reports);
  If IntOn[D] <> 0 Then
  Begin
    { point d'interruption generique : file de l'appelant }
    P := IntOn[D] - 1;
    For K := 0 To N - 1 Do
      If IqCnt[P] < IntQSz Then
      Begin
        IqBuf[P, (IqHead[P] + IqCnt[P]) Mod IntQSz] := RdB(A + K);
        Inc(IqCnt[P]);
      End
      Else Inc(IqLost[P]);
    Exit;
  End;
  P := Dv[D].Pad;
  If (P < 0) Or (Pads[P].Dev <> D) Then Exit;
  ParseReport(D, A, N, Pads[P].St);
  Pads[P].St[ST_CONN] := 1;
  Pads[P].St[ST_REPORTS] := Dv[D].Reports;
  Pads[P].St[ST_TICK] := Ticks;
  If ((Dv[D].Kind = K_GIP) And (RdB(A) = $20)) Or ((Dv[D].Kind = K_X360) And (RdB(A) = 0)) Then
    WrL(LongInt(@Pads[P].Info) + 68, N);
  K := Dv[D].Errors;
  WrL(LongInt(@Pads[P].Info) + 76, K);
End;

{ servir les controleurs : ports (toutes les 50 ms), evenements, files
  d'entree, acquittements GIP }
Procedure Service;
Var H, D, R, K, T, N : LongInt;
Begin
  If (Busy <> 0) Or (Opened = 0) Then Exit;
  Busy := 1;
  T := Ticks;
  If (T - LastScan >= 50) Or (T < LastScan) Then
  Begin
    LastScan := T;
    For H := 0 To NHost - 1 Do
      If Hs[H].State = 0 Then ScanPorts(H, False);
  End;
  For H := 0 To NHost - 1 Do
    If (Hs[H].State = 0) And (Hs[H].Typ = HT_XHCI) Then XEvents(H);
  For D := 0 To MaxDev - 1 Do
    If (Dv[D].Used <> 0) And (Dv[D].EpIn <> 0) And
       (((Dv[D].Kind >= K_X360) And (Dv[D].Kind <= K_HIDTEST)) Or (IntOn[D] <> 0)) Then
    Begin
      N := 0;
      Repeat
        K := Dv[D].InHead;
        R := HcCheck(D);
        If R >= 0 Then GotReport(D, Dv[D].Mem + DM_IN + K * SlotSz, R);
        Inc(N);
      Until (R = -1) Or (N > NSlot);
      While Dv[D].InCnt < NSlot - 1 Do HcArm(D);
      If (Dv[D].Kind = K_GIP) And (Dv[D].AckSeq >= 0) Then
      Begin
        R := GipAck(Dv[D].AckSeq, Dv[D].Mem + DM_OUT);
        Dv[D].AckSeq := -1;
        If SendOut(D, R) < 0 Then;
      End;
    End;
  Busy := 0;
End;

{ ==================================================================== }
{ Bus PCI et prise en main                                              }
{ ==================================================================== }

Function HostName(H : LongInt) : String;
Var V, S : String; Sub : LongInt;
Begin
  V := HexN(Hs[H].Ven, 4) + ':' + HexN(Hs[H].Dvc, 4);
  Sub := (PciRead(Hs[H].PciA, $2C) And $FFFF);
  S := '';
  If V = '106B:003F' Then
  Begin
    If Sub = $1AF4 Then S := 'OHCI Apple (QEMU pci-ohci)' Else S := 'OHCI Apple (VirtualBox)';
  End
  Else If V = '8086:265C' Then S := 'EHCI Intel ICH6 (VirtualBox)'
  Else If V = '8086:24CD' Then S := 'EHCI Intel ICH4 (QEMU usb-ehci)'
  Else If (V = '8086:293A') Or (V = '8086:293C') Then S := 'EHCI Intel ICH9'
  Else If (Hs[H].Ven = $8086) And (Hs[H].Dvc >= $2934) And (Hs[H].Dvc <= $2939) Then S := 'UHCI Intel ICH9'
  Else If V = '8086:7020' Then S := 'UHCI Intel PIIX3 (QEMU)'
  Else If V = '8086:7112' Then S := 'UHCI Intel PIIX4'
  Else If V = '8086:1E31' Then S := 'xHCI Intel 7 Series (VirtualBox)'
  Else If V = '1B36:000D' Then S := 'xHCI QEMU (qemu-xhci)'
  Else If V = '1033:0194' Then S := 'xHCI NEC uPD720200'
  Else If V = '15AD:0774' Then S := 'UHCI VMware'
  Else If V = '15AD:0770' Then S := 'EHCI VMware'
  Else If (V = '15AD:0778') Or (V = '15AD:0779') Then S := 'xHCI VMware'
  Else S := HostTypeName(Hs[H].Typ) + ' ' + V;
  HostName := S;
End;

Procedure ScanPci;
Var Bus, Dev, Fn, A, Id, Cc, Prog, NF, B0 : LongInt;
Begin
  NHost := 0;
  For Bus := 0 To 63 Do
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
        Cc := PciRead(A, 8);
        Prog := (Cc Shr 8) And $FF;
        If (((Cc Shr 16) And $FFFF) = $0C03) And ((Prog = 0) Or (Prog = $10) Or (Prog = $20) Or (Prog = $30)) And
           (NHost < MaxHost) Then
        Begin
          FillB(LongInt(@Hs[NHost]), SizeOf(THost), 0);
          Hs[NHost].Typ := (Prog Shr 4) + 1;
          Hs[NHost].PciA := A;
          Hs[NHost].Ven := Id And $FFFF;
          Hs[NHost].Dvc := (Id Shr 16) And $FFFF;
          Hs[NHost].Bdf := (Bus Shl 8) Or (Dev Shl 3) Or Fn;
          Hs[NHost].Irq := PciRead(A, $3C) And $FF;
          Hs[NHost].State := 1;
          If Prog = 0 Then Hs[NHost].Base := PciRead(A, $20) And $FFE0
          Else
          Begin
            B0 := PciRead(A, $10);
            Hs[NHost].Base := B0 And $FFFFFFF0;
            { BAR 64 bits au-dela de 4 Go : hors de portee }
            If (B0 And 6) = 4 Then
              If PciRead(A, $14) <> 0 Then Hs[NHost].Base := 0;
          End;
          Hs[NHost].Name := HostName(NHost);
          Inc(NHost);
        End;
      End;
    End;
End;

{ le systeme lit-il un disque par le BIOS (cle USB) ? Alors le BIOS garde
  ses controleurs USB }
Function BiosUsbDisk : Boolean;
Var N, I, B : LongInt; M : String;
Begin
  BiosUsbDisk := False;
  N := KDiskCtl(0, 0, 0);
  If (N < 0) Or (N > 32) Then N := 0;
  For I := 0 To N - 1 Do
  Begin
    FillB(LongInt(@TmpBuf), 64, 0);
    If KDiskCtl(1, I, LongInt(@TmpBuf)) = 1 Then
    Begin
      B := RdL(LongInt(@TmpBuf) + 4);
      If (B >= $20000) And (B < $20100) Then
      Begin
        M := '';
        For B := 12 To 52 Do
          If (TmpBuf[B] <> 0) And (Length(M) = B - 12) Then M := M + Chr(TmpBuf[B]);
        If (Pos('USB', M) > 0) Or (Pos('du BIOS', M) > 0) Then BiosUsbDisk := True;
      End;
    End;
  End;
End;

Procedure ReadEnv;
Var K : LongInt; S : String; Nm : Array[0..15] Of Byte;
Begin
  TestMode := 0;
  PutStr(LongInt(@Nm), 'GAMEPAD', 16);
  FillB(LongInt(@TmpBuf), 128, 0);
  If KGetEnv(LongInt(@Nm), LongInt(@TmpBuf), 120) > 0 Then
  Begin
    S := '';
    K := 0;
    While (K < 120) And (TmpBuf[K] <> 0) Do
    Begin
      S := S + UpCase(Chr(TmpBuf[K]));
      Inc(K);
    End;
    If Pos('TEST', S) > 0 Then TestMode := 1;
  End;
End;

Procedure InitHost(H : LongInt);
Var Ok : Boolean; C : LongInt;
Begin
  If Hs[H].Base = 0 Then
  Begin
    Hs[H].State := 1;
    Exit;
  End;
  { E/S ou memoire, bus maitre, INTx coupee (pilote scrute) }
  C := PciRead(Hs[H].PciA, 4) And $FFFF;
  If Hs[H].Typ = HT_UHCI Then C := C Or 1 Or 4 Or $400 Else C := C Or 2 Or 4 Or $400;
  PciWrite(Hs[H].PciA, 4, C);
  Case Hs[H].Typ Of
    HT_UHCI : Ok := UhciInit(H);
    HT_OHCI : Ok := OhciInit(H);
    HT_EHCI : Ok := EhciInit(H);
  Else
    Ok := XhciInit(H);
  End;
  If Ok Then Hs[H].State := 0 Else Hs[H].State := 1;
End;

Function ConnectedPads : LongInt;
Var P, N : LongInt;
Begin
  N := 0;
  For P := 0 To MaxPad - 1 Do
    If (Pads[P].Used <> 0) And (Pads[P].Dev >= 0) Then Inc(N);
  ConnectedPads := N;
End;

{ ==================================================================== }
{ Interface                                                             }
{ ==================================================================== }

Function GpOpen : LongInt;
Var H, T, K : LongInt; Any : Boolean;
Begin
  If Opened <> 0 Then
  Begin
    Inc(OpenCnt);
    Service;
    GpOpen := ConnectedPads;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    GpOpen := -1;
    Exit;
  End;
  Busy := 1;
  ReadEnv;
  ScanPci;
  BiosOwns := 0;
  If BiosUsbDisk Then BiosOwns := 1;
  Any := False;
  If BiosOwns <> 0 Then
  Begin
    For H := 0 To NHost - 1 Do Hs[H].State := 2;
  End
  Else
    { xHCI, EHCI, puis les compagnons OHCI et UHCI }
    For T := HT_XHCI DownTo HT_UHCI Do
      For H := 0 To NHost - 1 Do
        If Hs[H].Typ = T Then
        Begin
          InitHost(H);
          If Hs[H].State = 0 Then Any := True;
        End;
  For K := 0 To MaxHost * MaxPort - 1 Do
  Begin
    Ps[K].Dev := -1; Ps[K].Conn := 0; Ps[K].Pend := 0; Ps[K].Comp := 0; Ps[K].Fails := 0; Ps[K].Desc := '';
  End;
  Opened := 1;
  OpenCnt := 1;
  If Any Then
  Begin
    { alimentation des ports et stabilisation des branchements }
    WaitMs(150);
    For T := HT_XHCI DownTo HT_EHCI Do
      For H := 0 To NHost - 1 Do
        If (Hs[H].Typ = T) And (Hs[H].State = 0) Then ScanPorts(H, True);
    { ports rendus par l'EHCI : le compagnon les voit un peu plus tard }
    WaitMs(100);
    For T := HT_OHCI DownTo HT_UHCI Do
      For H := 0 To NHost - 1 Do
        If (Hs[H].Typ = T) And (Hs[H].State = 0) Then ScanPorts(H, True);
  End;
  LastScan := Ticks;
  Busy := 0;
  Service;
  GpOpen := ConnectedPads;
End;

Function GpClose : LongInt;
Var P, D, R : LongInt;
Begin
  GpClose := 0;
  If OpenCnt <= 0 Then Exit;
  Dec(OpenCnt);
  If (OpenCnt = 0) And (Busy = 0) Then
  Begin
    Busy := 1;
    { arreter les vibrations }
    For P := 0 To MaxPad - 1 Do
    Begin
      D := Pads[P].Dev;
      If (Pads[P].Used <> 0) And (D >= 0) And (Dv[D].EpOut <> 0) Then
      Begin
        R := 0;
        If Dv[D].Kind = K_GIP Then R := GipRumblePkt(D, 0, 0, Dv[D].Mem + DM_OUT)
        Else If Dv[D].Kind = K_X360 Then R := X360RumblePkt(0, 0, Dv[D].Mem + DM_OUT);
        If R > 0 Then
          If SendOut(D, R) < 0 Then;
      End;
    End;
    Busy := 0;
  End;
End;

Function GpCount : LongInt;
Begin
  GpCount := NPads;
End;

Function GpPoll(Index, PState : LongInt) : LongInt;
Var K : LongInt;
Begin
  If (Index < 0) Or (Index >= MaxPad) Then
  Begin
    GpPoll := 87;
    Exit;
  End;
  Service;
  If (Pads[Index].Used = 0) Or (Pads[Index].Dev < 0) Then
  Begin
    If PState <> 0 Then
    Begin
      FillB(PState, 64, 0);
      WrL(PState + 40, -1);
    End;
    GpPoll := 1;
    Exit;
  End;
  If PState <> 0 Then
    For K := 0 To 15 Do WrL(PState + K * 4, Pads[Index].St[K]);
  GpPoll := 0;
End;

Function GpInfo(Index, PInfo : LongInt) : LongInt;
Var D : LongInt;
Begin
  If (Index < 0) Or (Index >= MaxPad) Or (Pads[Index].Used = 0) Then
  Begin
    GpInfo := 87;
    Exit;
  End;
  D := Pads[Index].Dev;
  If D >= 0 Then WrL(LongInt(@Pads[Index].Info) + 76, Dv[D].Errors);
  If PInfo <> 0 Then CopyB(LongInt(@Pads[Index].Info), PInfo, 512);
  GpInfo := 0;
End;

Function GpRumble(Index, Left, Right : LongInt) : LongInt;
Var D, R : LongInt;
Begin
  If (Index < 0) Or (Index >= MaxPad) Then
  Begin
    GpRumble := 87;
    Exit;
  End;
  GpRumble := 50;
  D := Pads[Index].Dev;
  If (Pads[Index].Used = 0) Or (D < 0) Then Exit;
  If (Dv[D].EpOut = 0) Or ((Dv[D].Kind <> K_GIP) And (Dv[D].Kind <> K_X360)) Then Exit;
  If Busy <> 0 Then
  Begin
    GpRumble := 0;
    Exit;
  End;
  Busy := 1;
  If Dv[D].Kind = K_GIP Then R := GipRumblePkt(D, Left, Right, Dv[D].Mem + DM_OUT)
  Else R := X360RumblePkt(Left, Right, Dv[D].Mem + DM_OUT);
  If SendOut(D, R) < 0 Then;
  Busy := 0;
  GpRumble := 0;
End;

Function GpRaw(Index, PBuf, Size : LongInt) : LongInt;
Var D, N : LongInt;
Begin
  GpRaw := 0;
  If (Index < 0) Or (Index >= MaxPad) Then Exit;
  D := Pads[Index].Dev;
  If (Pads[Index].Used = 0) Or (D < 0) Or (PBuf = 0) Then Exit;
  N := Dv[D].RawLen;
  If N > Size Then N := Size;
  If N < 0 Then N := 0;
  CopyB(LongInt(@Dv[D].Raw), PBuf, N);
  GpRaw := N;
End;

Function GpDesc(Index, PBuf, Size : LongInt) : LongInt;
Var D, N : LongInt;
Begin
  GpDesc := 0;
  If (Index < 0) Or (Index >= MaxPad) Then Exit;
  D := Pads[Index].Dev;
  If (Pads[Index].Used = 0) Or (D < 0) Or (PBuf = 0) Then Exit;
  N := Dv[D].DescLen;
  If N > Size Then N := Size;
  If N < 0 Then N := 0;
  CopyB(LongInt(@Dv[D].Desc), PBuf, N);
  GpDesc := N;
End;

Function GpHostCount : LongInt;
Begin
  GpHostCount := NHost;
End;

Function GpHostInfo(Index, PInfo : LongInt) : LongInt;
Begin
  If (Index < 0) Or (Index >= NHost) Or (PInfo = 0) Then
  Begin
    GpHostInfo := 87;
    Exit;
  End;
  FillB(PInfo, 128, 0);
  WrL(PInfo, Hs[Index].Typ);
  WrL(PInfo + 4, Hs[Index].Ven);
  WrL(PInfo + 8, Hs[Index].Dvc);
  WrL(PInfo + 12, Hs[Index].Bdf);
  WrL(PInfo + 16, Hs[Index].Base);
  WrL(PInfo + 20, Hs[Index].NPorts);
  WrL(PInfo + 24, Hs[Index].Irq);
  WrL(PInfo + 28, Hs[Index].State);
  WrL(PInfo + 32, Hs[Index].NCC);
  PutStr(PInfo + 64, Hs[Index].Name, 64);
  GpHostInfo := 0;
End;

Function GpPortInfo(Host, Port, PInfo : LongInt) : LongInt;
Var X, D : LongInt;
Begin
  If (Host < 0) Or (Host >= NHost) Or (Port < 1) Or (Port > Hs[Host].NPorts) Or (PInfo = 0) Then
  Begin
    GpPortInfo := 87;
    Exit;
  End;
  Service;
  X := PI(Host, Port - 1);
  FillB(PInfo, 128, 0);
  D := Ps[X].Dev;
  WrL(PInfo, Ps[X].Conn);
  WrL(PInfo + 4, Ps[X].En);
  WrL(PInfo + 8, Ps[X].Speed);
  WrL(PInfo + 28, -1);
  If D >= 0 Then
  Begin
    WrL(PInfo + 12, Dv[D].Addr);
    WrL(PInfo + 16, Dv[D].Vid);
    WrL(PInfo + 20, Dv[D].Pid);
    If Dv[D].Cls <> 0 Then WrL(PInfo + 24, Dv[D].Cls) Else WrL(PInfo + 24, Dv[D].ICls);
    If (Dv[D].Pad >= 0) And (Pads[Dv[D].Pad].Dev = D) Then WrL(PInfo + 28, Dv[D].Pad);
  End;
  WrL(PInfo + 32, Ps[X].Comp);
  PutStr(PInfo + 64, Ps[X].Desc, 64);
  GpPortInfo := 0;
End;

{ ==================================================================== }
{ Exportations USB generiques (CAMERA.DLL, Gestionnaire de peripheriques) }
{ ==================================================================== }

{ nombre d'entrees de la table des peripheriques }
Function UsbDevCount : LongInt;
Begin
  UsbDevCount := MaxDev;
End;

{ fiche d'un peripherique (320 octets) ; rend sa poignee ou 0 }
Function UsbDevInfo(Index, PInfo : LongInt) : LongInt;
Var D : LongInt;
Begin
  UsbDevInfo := 0;
  If PInfo = 0 Then Exit;
  FillB(PInfo, 320, 0);
  If Opened = 0 Then Exit;
  Service;
  D := Index;
  If (D < 0) Or (D >= MaxDev) Then Exit;
  If (Dv[D].Used = 0) Or (Dv[D].Addr = 0) Then Exit;
  WrL(PInfo, DevHdl(D));
  WrL(PInfo + 4, Dv[D].Host);
  WrL(PInfo + 8, Dv[D].Port + 1);
  WrL(PInfo + 12, Dv[D].Addr);
  WrL(PInfo + 16, Dv[D].Speed);
  WrL(PInfo + 20, Dv[D].Vid);
  WrL(PInfo + 24, Dv[D].Pid);
  WrL(PInfo + 28, Dv[D].BcdUsb);
  WrL(PInfo + 32, Dv[D].BcdDev);
  WrL(PInfo + 36, Dv[D].Cls);
  WrL(PInfo + 40, Dv[D].Kind);
  WrL(PInfo + 44, Dv[D].ICls);
  WrL(PInfo + 48, Dv[D].ISub);
  WrL(PInfo + 52, Dv[D].IProto);
  WrL(PInfo + 56, Hs[Dv[D].Host].Typ);
  WrL(PInfo + 60, Dv[D].Errors);
  PutStr(PInfo + 64, Dv[D].Manu, 64);
  PutStr(PInfo + 128, Dv[D].Prod, 64);
  PutStr(PInfo + 192, Dv[D].Ser, 64);
  PutStr(PInfo + 256, KindName(D), 64);
  UsbDevInfo := DevHdl(D);
End;

{ transfert de controle (16 Ko au plus) ; rend la longueur ou une erreur }
Function UsbCtl(Hdl, RT, Rq, Val, Idx, Len, PBuf : LongInt) : LongInt;
Var D, B, R : LongInt;
Begin
  D := DevOf(Hdl);
  If D < 0 Then
  Begin
    UsbCtl := E_GONE;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    UsbCtl := E_BUSY;
    Exit;
  End;
  B := BigBufGet;
  If B = 0 Then
  Begin
    UsbCtl := E_NOMEM;
    Exit;
  End;
  If Len > 16384 Then Len := 16384;
  If Len < 0 Then Len := 0;
  If (Len > 0) And (PBuf = 0) Then Len := 0;
  Busy := 1;
  If ((RT And $80) = 0) And (Len > 0) Then MoveB(PBuf, B, Len);
  CBufOvr := B;
  R := Ctl(D, RT, Rq, Val, Idx, Len);
  CBufOvr := 0;
  If (R > 0) And ((RT And $80) <> 0) Then MoveB(B, PBuf, R);
  Busy := 0;
  UsbCtl := R;
End;

{ ouvrir un flux IN : Typ 1 isochrone, 2 en bloc ; WMax : wMaxPacketSize
  du descripteur (bits 12:11 = transactions de plus a haute vitesse) et,
  pour un peripherique SuperSpeed, bMaxBurst en bits 23:16 et le Mult du
  compagnon en bits 25:24 ; BInt : bInterval. Rend la poignee du flux (> 0). }
Function UsbStrOpen(Hdl, EpAddr, Typ, WMax, BInt, XferSize : LongInt) : LongInt;
Var D, H, S, K, R : LongInt;
Begin
  D := DevOf(Hdl);
  If D < 0 Then
  Begin
    UsbStrOpen := E_GONE;
    Exit;
  End;
  H := Dv[D].Host;
  If (((EpAddr And $80) = 0) And (Typ <> 2)) Or ((Typ <> 1) And (Typ <> 2)) Or ((WMax And $7FF) = 0) Then
  Begin
    UsbStrOpen := E_BADARG;
    Exit;
  End;
  If (Hs[H].Typ <> HT_EHCI) And (Hs[H].Typ <> HT_XHCI) Then
  Begin
    UsbStrOpen := E_NOTSUP;
    Exit;
  End;
  If (Hs[H].Typ = HT_EHCI) And (Dv[D].Speed <> 2) Then
  Begin
    UsbStrOpen := E_NOTSUP;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    UsbStrOpen := E_BUSY;
    Exit;
  End;
  S := -1;
  For K := MaxStr - 1 DownTo 0 Do
  Begin
    If Sx[K].Used = 0 Then S := K;
    If (Sx[K].Used = 1) And (Sx[K].Dev = D) And (Sx[K].Ep = EpAddr) Then
    Begin
      UsbStrOpen := E_BADARG;
      Exit;
    End;
  End;
  If S < 0 Then
  Begin
    UsbStrOpen := E_BUSY;
    Exit;
  End;
  If Not StrBlock(S) Then
  Begin
    UsbStrOpen := E_NOMEM;
    Exit;
  End;
  Busy := 1;
  Sx[S].Dev := D; Sx[S].Gen := Dv[D].Gen; Sx[S].Typ := Typ; Sx[S].Ep := EpAddr And $8F;
  Sx[S].Dci := -1; Sx[S].Mps := WMax And $7FF;
  Sx[S].Desc := Sx[S].Blk + STR_DESC; Sx[S].Data := Sx[S].Blk + STR_DATA;
  If Dv[D].Speed >= 3 Then
  Begin
    Sx[S].Burst := (WMax Shr 16) And 15;
    Sx[S].Mult := ((WMax Shr 24) And 3) + 1;
    Sx[S].PktSz := Sx[S].Mps * (Sx[S].Burst + 1) * Sx[S].Mult;
  End
  Else
  Begin
    Sx[S].Mult := ((WMax Shr 11) And 3) + 1;
    If Typ = 1 Then Sx[S].Burst := Sx[S].Mult - 1 Else Sx[S].Burst := 0;
    If Typ = 1 Then Sx[S].PktSz := Sx[S].Mps * Sx[S].Mult Else Sx[S].PktSz := Sx[S].Mps;
  End;
  If Sx[S].PktSz > 65536 Then Sx[S].PktSz := 65536;
  If BInt < 1 Then BInt := 1;
  If BInt > 10 Then BInt := 10;
  If Dv[D].Speed >= 2 Then Sx[S].IvUf := 1 Shl (BInt - 1) Else Sx[S].IvUf := 8 Shl (BInt - 1);
  If Sx[S].IvUf > 512 Then Sx[S].IvUf := 512;
  Sx[S].XSz := XferSize;
  Sx[S].Pkts := 0; Sx[S].Bytes := 0; Sx[S].Errs := 0; Sx[S].Lost := 0; Sx[S].Shorts := 0;
  Sx[S].Gaps := 0; Sx[S].Reads := 0; Sx[S].Resets := 0; Sx[S].Kick := 0; Sx[S].GapPend := 0;
  If Hs[H].Typ = HT_EHCI Then
  Begin
    If (Typ = 1) And (Sx[S].PktSz > 3072) Then R := E_BADARG
    Else If Typ = 1 Then R := EIsoOpen(S, D)
    Else R := EBlkOpen(S, D);
  End
  Else
  Begin
    Sx[S].Used := 1;          { les evenements du flux sont notes des l'ouverture }
    R := XStrOpen(S, D, BInt);
  End;
  If R < 0 Then
  Begin
    Sx[S].Used := 0;
    Busy := 0;
    UsbStrOpen := R;
    Exit;
  End;
  Sx[S].Used := 1;
  Busy := 0;
  UsbStrOpen := S + 1;
End;

{ lire les paquets recus : en-tete de 4 octets par paquet (bits 15:0
  longueur, 23:16 etat : 0 bon, 1 erreur, 2 paquets perdus avant celui-ci ;
  bit 24 paquet court), puis les donnees, completees a 4 octets. Rend le
  nombre d'octets ecrits, ou une erreur (E_GONE : camera debranchee). }
Function UsbStrRead(Sh, PBuf, Size : LongInt) : LongInt;
Var S, D, P : LongInt;
Begin
  UsbStrRead := E_BADARG;
  S := Sh - 1;
  If (S < 0) Or (S >= MaxStr) Then Exit;
  If Sx[S].Used = 0 Then Exit;
  If (Ticks - LastScan >= 250) Or (Ticks < LastScan) Then Service;
  If Sx[S].Used = 2 Then
  Begin
    UsbStrRead := E_GONE;
    Exit;
  End;
  D := Sx[S].Dev;
  If (Dv[D].Used = 0) Or (Dv[D].Gen <> Sx[S].Gen) Then
  Begin
    UsbStrRead := E_GONE;
    Exit;
  End;
  UsbStrRead := 0;
  If (Busy <> 0) Or (PBuf = 0) Or ((Sx[S].Ep And $80) = 0) Then Exit;
  Busy := 1;
  P := PBuf;
  Inc(Sx[S].Reads);
  If Hs[Dv[D].Host].Typ = HT_EHCI Then
  Begin
    If Sx[S].Typ = 1 Then EIsoRead(S, P, PBuf + Size) Else EBlkRead(S, P, PBuf + Size);
  End
  Else XStrRead(S, P, PBuf + Size);
  Busy := 0;
  UsbStrRead := P - PBuf;
End;

{ flux en bloc en sortie : un transfert de Len octets (16 Ko au plus), attendu
  1 s au plus ; rend Len, ou une erreur (E_GONE debranche, E_TIMEOUT, E_XACT) }
Function UsbStrWrite(Sh, PBuf, Len : LongInt) : LongInt;
Var S, D, H, T, Tn, Tok, T0, K, Q, Cc : LongInt;
Begin
  UsbStrWrite := E_BADARG;
  S := Sh - 1;
  If (S < 0) Or (S >= MaxStr) Then Exit;
  If Sx[S].Used = 0 Then Exit;
  If ((Sx[S].Ep And $80) <> 0) Or (Len < 0) Or (Len > BulkSz) Or ((Len > 0) And (PBuf = 0)) Then Exit;
  If Sx[S].Used = 2 Then
  Begin
    UsbStrWrite := E_GONE;
    Exit;
  End;
  D := Sx[S].Dev;
  If (Dv[D].Used = 0) Or (Dv[D].Gen <> Sx[S].Gen) Then
  Begin
    UsbStrWrite := E_GONE;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    UsbStrWrite := E_BUSY;
    Exit;
  End;
  Busy := 1;
  H := Dv[D].Host;
  If Len > 0 Then MoveB(PBuf, Sx[S].Data, Len);
  Inc(Sx[S].Reads);
  If Hs[H].Typ = HT_EHCI Then
  Begin
    { qTD courant (factice inactif) rempli et active ; l'autre devient le factice }
    T := EBlkTd(S, Sx[S].Head);
    Tn := EBlkTd(S, 1 - Sx[S].Head);
    FillL(Tn, 64);
    WrL(Tn, 1); WrL(Tn + 4, 1); WrL(Tn + 8, $40);
    ETd(T, Tn, 1, 0, 0, Sx[S].Data, Len, False);
    WrL(T + 8, RdL(T + 8) Or $80);
    Sx[S].Head := 1 - Sx[S].Head;
    T0 := Ticks;
    Repeat
      Tok := RdL(T + 8);
    Until ((Tok And $80) = 0) Or TimeOut(T0, 1000);
    If (Tok And $C0) = 0 Then
    Begin
      Inc(Sx[S].Pkts); Sx[S].Bytes := Sx[S].Bytes + Len;
      UsbStrWrite := Len;
    End
    Else
    Begin
      { arret ou delai : le QH repart sur le nouveau factice }
      Inc(Sx[S].Errs); Inc(Sx[S].Resets);
      WrL(T + 8, Tok And Not $80);
      WaitIo(200);
      Q := Sx[S].Qh;
      WrL(Q + 16, Tn);
      WrL(Q + 20, 1);
      WrL(Q + 24, 0);
      If (Tok And $80) <> 0 Then UsbStrWrite := E_TIMEOUT Else UsbStrWrite := E_XACT;
    End;
  End
  Else
  Begin
    K := Sx[S].RIdx;
    WrL(Sx[S].Blk + K * 16, 0);
    T := XPut(Sx[S].Desc, Sx[S].NT + 1, Sx[S].RIdx, Sx[S].RCyc, Sx[S].Data, 0, Len,
              (1 Shl 10) Or (1 Shl 5));
    WrL(Hs[H].Db + Dv[D].Slot * 4, Sx[S].Dci);
    T0 := Ticks;
    Repeat
      XEvents(H);
    Until (RdL(Sx[S].Blk + K * 16) <> 0) Or TimeOut(T0, 1000);
    Cc := RdL(Sx[S].Blk + K * 16 + 4);
    If (RdL(Sx[S].Blk + K * 16) <> 0) And ((Cc = 1) Or (Cc = 13)) Then
    Begin
      Inc(Sx[S].Pkts); Sx[S].Bytes := Sx[S].Bytes + Len;
      UsbStrWrite := Len;
    End
    Else
    Begin
      Inc(Sx[S].Errs); Inc(Sx[S].Resets);
      { arret (ou delai) : Stop Endpoint si besoin, Reset Endpoint, anneau vide }
      If RdL(Sx[S].Blk + K * 16) = 0 Then
        Cc := XCmd(H, 0, 0, 0, (15 Shl 10) Or (Sx[S].Dci Shl 16) Or (Dv[D].Slot Shl 24))
      Else
        Cc := XCmd(H, 0, 0, 0, (14 Shl 10) Or (Sx[S].Dci Shl 16) Or (Dv[D].Slot Shl 24));
      XRingInit(Sx[S].Desc, Sx[S].NT + 1);
      FillL(Sx[S].Blk, Sx[S].NT * 16);
      Sx[S].RIdx := 0; Sx[S].RCyc := 1;
      Cc := XCmd(H, Sx[S].Desc Or 1, 0, 0, (16 Shl 10) Or (Sx[S].Dci Shl 16) Or (Dv[D].Slot Shl 24));
      If RdL(Sx[S].Blk + K * 16) = 0 Then UsbStrWrite := E_TIMEOUT Else UsbStrWrite := E_XACT;
    End;
  End;
  Busy := 0;
End;

{ compteurs d'un flux (64 octets) }
Function UsbStrInfo(Sh, PInfo : LongInt) : LongInt;
Var S : LongInt;
Begin
  UsbStrInfo := E_BADARG;
  S := Sh - 1;
  If (S < 0) Or (S >= MaxStr) Or (PInfo = 0) Then Exit;
  If Sx[S].Used = 0 Then Exit;
  FillB(PInfo, 64, 0);
  WrL(PInfo, Sx[S].Typ);
  WrL(PInfo + 4, Sx[S].Used);
  WrL(PInfo + 8, Sx[S].Ep);
  WrL(PInfo + 12, Sx[S].PktSz);
  WrL(PInfo + 16, Sx[S].IvUf);
  WrL(PInfo + 20, Sx[S].Pkts);
  WrL(PInfo + 24, Sx[S].Bytes);
  WrL(PInfo + 28, Sx[S].Errs);
  WrL(PInfo + 32, Sx[S].Lost);
  WrL(PInfo + 36, Sx[S].Shorts);
  WrL(PInfo + 40, Sx[S].Gaps);
  WrL(PInfo + 44, Sx[S].Reads);
  WrL(PInfo + 48, Sx[S].NT);
  WrL(PInfo + 52, Hs[Dv[Sx[S].Dev].Host].Typ);
  WrL(PInfo + 56, Sx[S].Resets);
  UsbStrInfo := 0;
End;

Function UsbStrClose(Sh : LongInt) : LongInt;
Var S, D : LongInt;
Begin
  UsbStrClose := E_BADARG;
  S := Sh - 1;
  If (S < 0) Or (S >= MaxStr) Then Exit;
  If Sx[S].Used = 0 Then Exit;
  UsbStrClose := 0;
  If Sx[S].Used = 1 Then
  Begin
    If Busy <> 0 Then
    Begin
      UsbStrClose := E_BUSY;
      Exit;
    End;
    Busy := 1;
    D := Sx[S].Dev;
    StrStop(S, (Dv[D].Used <> 0) And (Dv[D].Gen = Sx[S].Gen));
    Busy := 0;
  End;
  Sx[S].Used := 0;
End;

{ service du pilote (ports, evenements) ; rend le nombre de peripheriques }
Function UsbPoll : LongInt;
Var D, N : LongInt;
Begin
  Service;
  N := 0;
  For D := 0 To MaxDev - 1 Do
    If (Dv[D].Used <> 0) And (Dv[D].Addr <> 0) Then Inc(N);
  UsbPoll := N;
End;

{ ==================================================================== }
{ Points d'interruption generiques (adaptateurs Bluetooth, BLUETOOT.EXE) }
{ ==================================================================== }

{ lit ce qui est arrive sur le point d'interruption du peripherique D (les
  paquets vont dans sa file par GotReport) et rearme ; rend vrai si un
  paquet plein est arrive (la suite suit probablement) }
Function IntDrain(D : LongInt; Keep : Boolean) : Boolean;
Var R, K, N : LongInt; Full : Boolean;
Begin
  Full := False;
  If Hs[Dv[D].Host].Typ = HT_XHCI Then XEvents(Dv[D].Host);
  N := 0;
  Repeat
    K := Dv[D].InHead;
    R := HcCheck(D);
    If (R >= 0) And Keep Then
    Begin
      GotReport(D, Dv[D].Mem + DM_IN + K * SlotSz, R);
      If R >= Dv[D].InLen Then Full := True;
    End;
    Inc(N);
  Until (R = -1) Or (N > NSlot);
  While Dv[D].InCnt < NSlot - 1 Do HcArm(D);
  IntDrain := Full;
End;

{ met en service le point d'interruption IN de l'interface retenue ;
  rend le numero de la file (> 0) ou une erreur }
Function UsbIntOpen(Hdl : LongInt) : LongInt;
Var D, Q, K : LongInt;
Begin
  D := DevOf(Hdl);
  If D < 0 Then
  Begin
    UsbIntOpen := E_GONE;
    Exit;
  End;
  If (Dv[D].EpIn = 0) Or ((Dv[D].Kind >= K_X360) And (Dv[D].Kind <= K_HIDTEST)) Then
  Begin
    UsbIntOpen := E_BADARG;
    Exit;
  End;
  If Busy <> 0 Then
  Begin
    UsbIntOpen := E_BUSY;
    Exit;
  End;
  Q := -1;
  For K := 0 To MaxIntQ - 1 Do
    If (Q < 0) And (IqDev[K] = D + 1) Then Q := K;
  For K := 0 To MaxIntQ - 1 Do
    If (Q < 0) And (IqDev[K] = 0) Then Q := K;
  If Q < 0 Then
  Begin
    UsbIntOpen := E_BUSY;
    Exit;
  End;
  Busy := 1;
  IntOn[D] := 0;
  If IntGen[D] <> Dv[D].Gen Then
  Begin
    If Not HcPipeSetup(D, IntBInt[D]) Then
    Begin
      Busy := 0;
      UsbIntOpen := E_XACT;
      Exit;
    End;
    IntGen[D] := Dv[D].Gen;
    While Dv[D].InCnt < NSlot - 1 Do HcArm(D);
  End
  Else
    { reouverture : jeter ce qui est arrive pendant la fermeture }
    If IntDrain(D, False) Then;
  IqDev[Q] := D + 1; IqHead[Q] := 0; IqCnt[Q] := 0; IqLost[Q] := 0;
  IntOn[D] := Q + 1;
  Busy := 0;
  UsbIntOpen := Q + 1;
End;

{ octets recus sur le point d'interruption (paquets bout a bout) }
Function UsbIntRead(Hdl, PBuf, Size : LongInt) : LongInt;
Var D, Q, N, K : LongInt;
Begin
  D := DevOf(Hdl);
  If D < 0 Then
  Begin
    UsbIntRead := E_GONE;
    Exit;
  End;
  If IntOn[D] = 0 Then
  Begin
    UsbIntRead := E_BADARG;
    Exit;
  End;
  Service;
  D := DevOf(Hdl);
  If D < 0 Then
  Begin
    UsbIntRead := E_GONE;
    Exit;
  End;
  Q := IntOn[D] - 1;
  If Busy = 0 Then
  Begin
    Busy := 1;
    { un paquet par transfert : tant que des paquets pleins arrivent, on
      rearme et on attend la trame suivante (8 tours au plus) }
    K := 0;
    While IntDrain(D, True) And (K < 8) And (IqCnt[Q] < IntQSz - 512) Do
    Begin
      WaitIo(1000);
      Inc(K);
    End;
    Busy := 0;
  End;
  N := 0;
  While (N < Size) And (IqCnt[Q] > 0) Do
  Begin
    WrB(PBuf + N, IqBuf[Q, IqHead[Q]]);
    IqHead[Q] := (IqHead[Q] + 1) Mod IntQSz;
    Dec(IqCnt[Q]);
    Inc(N);
  End;
  UsbIntRead := N;
End;

{ arrete la lecture du point d'interruption }
Function UsbIntClose(Hdl : LongInt) : LongInt;
Var D, Q : LongInt;
Begin
  D := DevOf(Hdl);
  If D < 0 Then
  Begin
    UsbIntClose := E_GONE;
    Exit;
  End;
  If IntOn[D] <> 0 Then
  Begin
    Q := IntOn[D] - 1;
    IqDev[Q] := 0;
    IntOn[D] := 0;
  End;
  UsbIntClose := 0;
End;

Exports
  GpOpen Index 1 Name 'GPOPEN',
  GpClose Index 2 Name 'GPCLOSE',
  GpCount Index 3 Name 'GPCOUNT',
  GpPoll Index 4 Name 'GPPOLL',
  GpInfo Index 5 Name 'GPINFO',
  GpRumble Index 6 Name 'GPRUMBLE',
  GpRaw Index 7 Name 'GPRAW',
  GpDesc Index 8 Name 'GPDESC',
  GpHostCount Index 9 Name 'GPHOSTCOUNT',
  GpHostInfo Index 10 Name 'GPHOSTINFO',
  GpPortInfo Index 11 Name 'GPPORTINFO',
  UsbDevCount Index 12 Name 'USBDEVCOUNT',
  UsbDevInfo Index 13 Name 'USBDEVINFO',
  UsbCtl Index 14 Name 'USBCTL',
  UsbStrOpen Index 15 Name 'USBSTROPEN',
  UsbStrRead Index 16 Name 'USBSTRREAD',
  UsbStrInfo Index 17 Name 'USBSTRINFO',
  UsbStrClose Index 18 Name 'USBSTRCLOSE',
  UsbPoll Index 19 Name 'USBPOLL',
  UsbStrWrite Index 20 Name 'USBSTRWRITE',
  UsbIntOpen Index 21 Name 'USBINTOPEN',
  UsbIntRead Index 22 Name 'USBINTREAD',
  UsbIntClose Index 23 Name 'USBINTCLOSE';

BEGIN
  NHost := 0; NPads := 0; OpenCnt := 0; Busy := 0; Opened := 0; BiosOwns := 0; TestMode := 0;
  BigBuf := 0; CBufOvr := 0; GenCtr := 1;
  For Dummy0 := 0 To MaxStr - 1 Do
  Begin
    Sx[Dummy0].Used := 0;
    Sx[Dummy0].Blk := 0;
  End;
  For Dummy0 := 0 To MaxPad - 1 Do
  Begin
    Pads[Dummy0].Used := 0;
    Pads[Dummy0].Dev := -1;
  End;
  For Dummy0 := 0 To MaxDev - 1 Do
  Begin
    Dv[Dummy0].Used := 0;
    Dv[Dummy0].Mem := 0;
    Dv[Dummy0].Linked := 0;
    Dv[Dummy0].Pad := -1;
  End;
END.
