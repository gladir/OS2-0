{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote VBOXGST.DLL de OS/2-0 : peripherique d'integration
                de VirtualBox (VMMDev) - souris integree, taille de l'ecran,
                presse-papiers partage (service HGCM VBoxSharedClipboard),
                mode integre (seamless : Host+L).
}

Library VBOXGST;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC VBOXGST.PAS   (produit VBOXGST.DLL)

  Le "VirtualBox Guest Service" (peripherique PCI 80EEh:CAFEh, VMMDev)
  est le lien entre une machine virtuelle de VirtualBox et l'hote.
  VBOXGST.DLL le programme pour OS/2-0, comme le pilote VBoxGuest des
  Additions invitee :
    - il se presente a l'hote (ReportGuestInfo, ReportGuestInfo2 avec la
      version de l'hote, ReportGuestStatus : pilote actif) et annonce
      qu'il sait changer la taille de l'ecran (SetGuestCapabilities :
      VMMDEV_GUEST_SUPPORTS_GRAPHICS) ;
    - souris integree : il annonce la souris absolue
      (VMMDEV_MOUSE_GUEST_CAN_ABSOLUTE) ; quand l'hote la veut, la
      position absolue (0 a 65535) est lue a chaque paquet de la souris
      PS/2 (MOUCALLS.DLL) et le pointeur de l'hote est cache au-dessus de
      la machine (SetPointerShape invisible) : un seul pointeur, celui
      d'OS/2-0, toujours sous la souris de l'hote ;
    - taille de l'ecran : les demandes de l'hote (redimensionnement de la
      fenetre, "Ajuster automatiquement la taille de l'ecran", menu Ecran
      virtuel) sont lues par GetDisplayChangeRequest2 ; PMWIN.DLL passe
      alors l'ecran a cette taille (adaptateur VBE DISPI de VirtualBox) ;
    - mode integre (menu Ecran, "Mode integre", Host+L) : le pilote
      annonce VMMDEV_GUEST_SUPPORTS_SEAMLESS (SetGuestCapabilities, et la
      facilite 1000 "Seamless" active par ReportGuestStatus) : l'hote
      rend le menu disponible. Quand l'utilisateur le choisit, l'hote
      envoie l'evenement SEAMLESS_MODE_CHANGE_REQUEST (8) ;
      GetSeamlessChangeRequest (requete 73) donne le mode (0 arret,
      1 region visible, 2 fenetres de l'hote, non gere). En mode 1, PMWIN
      envoie (commande 9) la liste des rectangles des fenetres de premier
      niveau visibles (sans le fond du bureau de PMSHELL) :
      VideoSetVisibleRegion (requete 71, en-tete + nombre + RTRECT
      xLeft, yTop, xRight, yBottom, origine en haut a gauche) ; l'hote
      n'affiche plus que ces rectangles, par-dessus son propre bureau.
  Les requetes sont des blocs en memoire (en-tete de 24 octets : taille,
  version 10001h, type, code de retour) dont l'adresse physique est
  ecrite dans le port d'entree-sortie du peripherique (BAR0) ; les
  evenements de l'hote sont lus par AcknowledgeEvents (sans
  interruption).

  Point d'entree unique VBOXGUESTREQUEST (ordinal 1), paquet de LongInt :
    +0 commande, +4.. resultats ; la fonction rend 1 (vrai) ou 0 :
    1 INITIALISER   : 1 si le peripherique est la (une seule fois)
    2 SOURIS        : 1 si la souris est absolue : +4 x, +8 y (0..65535)
    3 ECRAN         : 1 si l'hote demande une nouvelle taille : +4
                      largeur, +8 hauteur, +12 bits par pel (0 : garder)
    4 DESCRIPTION   : +4 tampon, +8 taille : texte (gestionnaire de
                      peripheriques) ; rend les possibilites
    5 VERSION       : +4 version de l'hote (majeure * 65536 + mineure),
                      +8 revision
    6 PRESSE-PAPIERS, LIRE : traite les messages du service du
                      presse-papiers ; 1 si l'hote a un nouveau texte : +4
                      adresse du texte (page de codes 850, termine par 0),
                      +8 longueur
    7 PRESSE-PAPIERS, ECRIRE : le presse-papiers de PM a change : +4
                      adresse du texte (850, termine par 0), +8 longueur
                      (-1 : plus de texte) ; l'hote en est averti
    8 MODE INTEGRE  : +4 mode demande par l'hote (0 arret, 1 region
                      visible, 2 fenetres de l'hote) ; rend 1 si le mode
                      a change depuis la derniere commande 8
    9 REGION VISIBLE : +4 nombre de rectangles (SeamMax au plus), +8
                      adresse d'un tableau de LongInt : x1, y1, x2, y2
                      par rectangle (pels, origine en haut a gauche, x2
                      et y2 exclus) ; rend 1 si l'hote l'a accepte

  Presse-papiers partage (Configuration de la machine, General, Avance,
  Presse-papier partage : Bidirectionnel, Hote vers invite ou Invite vers
  hote) : service HGCM "VBoxSharedClipboard" de l'hote, dans le protocole
  des Additions 6.0 (que VirtualBox 6.1 et 7.x acceptent toujours) :
    - Connect, puis MSG_OLD_GET_WAIT (fonction 1 : message de l'hote et
      formats) laisse en attente chez l'hote (reponse differee
      VINF_HGCM_ASYNC_EXECUTE) ; PMWIN.DLL appelle la commande 6 toutes
      les 300 ms : le drapeau VBOX_HGCM_REQ_DONE dit si l'hote a repondu,
      sans interruption et sans jamais bloquer la session de PM ;
    - FORMATS_REPORT (3) : l'hote a copie du texte (format UNICODETEXT,
      UTF-16) : DATA_READ (fonction 3) le lit tout de suite, converti en
      page de codes 850 (guillemets et tirets typographiques remplaces,
      autres caracteres absents : ?) ; PMWIN le met dans son
      presse-papiers (CF_TEXT) ;
    - texte copie dans OS2-Zero : REPORT_FORMATS (fonction 2,
      UNICODETEXT) ; quand l'hote le colle, il envoie READ_DATA (2) et
      DATA_WRITE (fonction 4) lui rend le texte en UTF-16 (fin de ligne
      CR LF) ;
    - textes de 32 Ko au plus (limite du presse-papiers de PMWIN).
  Une requete HGCM a part (ReqW) reste chez l'hote pendant l'attente ;
  les autres appels utilisent ReqC.

  Essai sans VirtualBox : QEMU n'a pas de VMMDev. Avec SET VBOXSIM=COM2
  dans CONFIG.SYS, et seulement sans VMMDev, les requetes HGCM du
  presse-papiers (et le contenu de leurs tampons) partent par le port
  serie COM2 vers un simulateur de l'hote ; une requete en attente est
  alors renvoyee a chaque verification au lieu de lire le drapeau. }

Const
  VMMDEV_VERSION = $00010004;
  HDR_VERSION = $10001;
  REQ_GETMOUSE = 1; REQ_SETMOUSE = 2; REQ_SETPOINTER = 3; REQ_HOSTVERSION = 4; REQ_ACKEVENTS = 41;
  REQ_FILTERMASK = 42; REQ_GUESTINFO = 50; REQ_DISPLAY = 51; REQ_DISPLAY2 = 54; REQ_REPORTCAPS = 55;
  REQ_SETCAPS = 56; REQ_GUESTINFO2 = 58; REQ_GUESTSTATUS = 59;
  REQ_VISREGION = 71; REQ_SEAMLESS = 73;
  EV_MOUSE_CAPS = $001; EV_DISPLAY = $004; EV_SEAMLESS = $008; EV_MOUSE_POS = $200;
  MOUSE_GUEST_CAN_ABSOLUTE = 1; MOUSE_HOST_WANTS_ABSOLUTE = 2;
  CAPS_SEAMLESS = 1; CAPS_GRAPHICS = 4;
  FAC_SEAMLESS = 1000;
  SeamMax = 128;                       { rectangles de la region visible }
  OSTYPE_OS2WARP3 = $41000;
  { HGCM (VMMDev.h) et service VBoxSharedClipboard (VBoxShClSvc.h) }
  REQ_HGCM_CONNECT = 60; REQ_HGCM_CALL32 = 62;
  VINF_HGCM_ASYNC_EXECUTE = 2903; VINF_BUFFER_OVERFLOW = 41;
  HGCM_REQ_DONE = 1;
  PT_32 = 1; PT_LIN_IN = 5; PT_LIN_OUT = 6;
  SHCL_FN_GET_WAIT = 1; SHCL_FN_REPORT = 2; SHCL_FN_READ = 3; SHCL_FN_WRITE = 4;
  SHCL_MSG_QUIT = 1; SHCL_MSG_READ = 2; SHCL_MSG_FORMATS = 3;
  SHCL_FMT_TEXT = 1;                   { VBOX_SHCL_FMT_UNICODETEXT }
  ClMax = 32767;                       { texte de PMWIN : 32 Ko }
  U16Max = 65536;                      { caracteres UTF-16 du tampon d'echange }
  COM2 = $2F8;
  { page de codes 850 -> Unicode (80h a FFh) }
  Cp850 : Array[0..127] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC,
    $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8,
    $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE,
    $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C,
    $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF,
    $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2,
    $25A0, $00A0);

Var
  State : LongInt;                     { -1 pas encore vu, 0 absent, 1 present }
  IoPort, MmioBase, PciAddr, PciIrq : LongInt;
  HostMajor, HostMinor, HostBuild, HostRev : LongInt;
  MouseAbs, HostHidden : LongInt;
  DispW, DispH, DispB, DispNew : LongInt;
  ReqMem : Array[0..1023] Of Byte;     { blocs des requetes (memoire basse) }
  Req : LongInt;
  Dummy0 : LongInt;
  { presse-papiers partage }
  ClState : LongInt;                   { 0 pas encore, 1 connecte, -1 absent, -2 hors service }
  ClClient, ClWait, ClSim, ClTries, ClNextTry : LongInt;
  ClHostNew, ClGuestLen, ClHostLen, ClToHost, ClFromHost : LongInt;
  { demande 152 : appel au presse-papiers encore chez l'hote (ReqC) ;
    ClKind : nature de l'appel en cours (1 connexion, 2 reponse a une
    lecture de l'hote, 3 lecture du texte de l'hote, 4 annonce des
    formats) ; ClRepPend : annonce a refaire quand le bloc sera libre }
  ClPend, ClPendT, ClPendK, ClKind, ClRepPend : LongInt;
  ReqCMem, ReqWMem : Array[0..255 + 15] Of Byte;
  ReqC, ReqW : LongInt;
  U16Mem : Array[0..U16Max * 2 + 15] Of Byte;     { texte UTF-16 echange avec l'hote }
  GuestTxt : Array[0..ClMax + 1] Of Byte;         { texte de PM (850) pour l'hote }
  HostTxt : Array[0..ClMax + 1] Of Byte;          { texte de l'hote (850) pour PM }
  U16 : LongInt;
  NameZ : Array[0..63] Of Byte;
  { mode integre }
  SeamMode, SeamNew, SeamSent, SeamBad, SeamLastN, SeamLastRc : LongInt;
  RegMem : Array[0..28 + SeamMax * 16 + 15] Of Byte;

{ ==================================================================== }
{ Ports et memoire                                                      }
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

Procedure WrB(A, V : LongInt);
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Function RdW(A : LongInt) : LongInt;
Type PB = ^Byte;
Var Q : PB; V : LongInt;
Begin
  Q := Pointer(A);
  V := Q^;
  Q := Pointer(A + 1);
  RdW := V Or (Q^ Shl 8);
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Function PciRead(A, Reg : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (Reg And $FC));
  PciRead := InL($CFC);
End;

Procedure PciWrite(A, Reg, V : LongInt);
Begin
  OutL($CF8, A Or (Reg And $FC));
  OutL($CFC, V);
End;

Procedure PutStr(A : LongInt; S : String; Max : LongInt);
Var K : LongInt;
Begin
  If Length(S) > Max - 1 Then S := Copy(S, 1, Max - 1);
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Hex4(V : LongInt) : String;
Var S : String; K, D : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do
  Begin
    D := (V Shr (K * 4)) And 15;
    If D < 10 Then S := S + Chr(48 + D) Else S := S + Chr(55 + D);
  End;
  Hex4 := S;
End;

{ ==================================================================== }
{ Requetes au VMMDev                                                    }
{ ==================================================================== }

{ preparer une requete de Size octets (en-tete compris) }
Procedure NewReq(Typ, Size : LongInt);
Var K : LongInt;
Begin
  For K := 0 To Size - 1 Do WrB(Req + K, 0);
  WrL(Req, Size); WrL(Req + 4, HDR_VERSION); WrL(Req + 8, Typ);
  WrL(Req + 12, -1);
End;

{ envoyer la requete preparee ; rend vrai si son code est un succes }
Function Send : Boolean;
Begin
  { essai par le simulateur (COM2) : pas de VMMDev }
  If IoPort = 0 Then
  Begin
    Send := False;
    Exit;
  End;
  OutL(IoPort, Req);
  Send := RdL(Req + 12) >= 0;
End;

Function FindDev : Boolean;
Var Bus, Dev, A, Bar : LongInt;
Begin
  FindDev := False;
  PciAddr := 0;
  For Bus := 0 To 3 Do
    For Dev := 0 To 31 Do
    Begin
      A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11);
      If (PciAddr = 0) And (PciRead(A, 0) = $CAFE80EE) Then PciAddr := A;
    End;
  If PciAddr = 0 Then Exit;
  Bar := PciRead(PciAddr, $10);
  If (Bar And 1) = 0 Then Exit;
  IoPort := Bar And $FFFC;
  MmioBase := PciRead(PciAddr, $14) And $FFFFFFF0;
  PciIrq := PciRead(PciAddr, $3C) And 255;
  { entrees-sorties, memoire et bus maitre }
  PciWrite(PciAddr, 4, PciRead(PciAddr, 4) Or 7);
  FindDev := IoPort <> 0;
End;

Procedure GuestInfo;
Begin
  { 1. qui est l'invite : interface du VMMDev, systeme OS/2 }
  NewReq(REQ_GUESTINFO, 32);
  WrL(Req + 24, VMMDEV_VERSION); WrL(Req + 28, OSTYPE_OS2WARP3);
  Dummy0 := Ord(Send);
  { 2. version de l'hote (les Additions se declarent de la meme version) }
  NewReq(REQ_HOSTVERSION, 40);
  If Send Then
  Begin
    HostMajor := RdW(Req + 24); HostMinor := RdW(Req + 26);
    HostBuild := RdL(Req + 28); HostRev := RdL(Req + 32);
  End;
  NewReq(REQ_GUESTINFO2, 168);
  WrW(Req + 24, HostMajor); WrW(Req + 26, HostMinor);
  WrL(Req + 28, HostBuild); WrL(Req + 32, HostRev);
  WrL(Req + 36, 0);
  PutStr(Req + 40, IStr(HostMajor) + '.' + IStr(HostMinor) + '.' + IStr(HostBuild) + '_OS2-0', 128);
  Dummy0 := Ord(Send);
  { 3. pilote actif (facilite 20 : VBoxGuestDriver, etat 50 : actif),
       et affichage (facilite 1100 : Graphics) }
  NewReq(REQ_GUESTSTATUS, 36);
  WrL(Req + 24, 20); WrL(Req + 28, 50); WrL(Req + 32, 0);
  Dummy0 := Ord(Send);
  NewReq(REQ_GUESTSTATUS, 36);
  WrL(Req + 24, 1100); WrL(Req + 28, 50); WrL(Req + 32, 0);
  Dummy0 := Ord(Send);
  { 4. mode integre (facilite 1000 : Seamless) : PMWIN sait envoyer la
       region visible }
  NewReq(REQ_GUESTSTATUS, 36);
  WrL(Req + 24, FAC_SEAMLESS); WrL(Req + 28, 50); WrL(Req + 32, 0);
  Dummy0 := Ord(Send);
End;

Procedure SetupEvents;
Begin
  { evenements voulus : souris, taille de l'ecran, mode integre }
  NewReq(REQ_FILTERMASK, 32);
  WrL(Req + 24, EV_MOUSE_CAPS Or EV_DISPLAY Or EV_SEAMLESS Or EV_MOUSE_POS); WrL(Req + 28, 0);
  Dummy0 := Ord(Send);
  { l'invite sait changer la taille de son ecran et n'afficher que ses
    fenetres (mode integre) }
  NewReq(REQ_SETCAPS, 32);
  WrL(Req + 24, CAPS_GRAPHICS Or CAPS_SEAMLESS); WrL(Req + 28, 0);
  If Not Send Then
  Begin
    NewReq(REQ_REPORTCAPS, 28);
    WrL(Req + 24, CAPS_GRAPHICS Or CAPS_SEAMLESS);
    Dummy0 := Ord(Send);
  End;
  { souris absolue }
  NewReq(REQ_SETMOUSE, 36);
  WrL(Req + 24, MOUSE_GUEST_CAN_ABSOLUTE);
  Dummy0 := Ord(Send);
End;

{ pointeur de l'hote cache : seul celui d'OS/2-0 se voit }
Procedure HideHostPointer;
Begin
  NewReq(REQ_SETPOINTER, 48);
  WrL(Req + 24, 0);                     { ni VISIBLE, ni forme }
  If Send Then HostHidden := 1;
End;

Procedure ReadMouse;
Begin
  NewReq(REQ_GETMOUSE, 36);
  If Send Then
  Begin
    If (RdL(Req + 24) And MOUSE_HOST_WANTS_ABSOLUTE) <> 0 Then
    Begin
      If (MouseAbs = 0) Or (HostHidden = 0) Then HideHostPointer;
      MouseAbs := 1;
    End
    Else MouseAbs := 0;
  End;
End;

{ demande de taille de l'ecran ; Ack : evenement a acquitter }
Procedure ReadDisplay(Ack : LongInt);
Var W, H, B : LongInt;
Begin
  NewReq(REQ_DISPLAY2, 44);
  WrL(Req + 36, Ack);
  If Not Send Then
  Begin
    NewReq(REQ_DISPLAY, 40);
    WrL(Req + 36, Ack);
    If Not Send Then Exit;
  End;
  W := RdL(Req + 24); H := RdL(Req + 28); B := RdL(Req + 32);
  { ecran 0 seulement ; 0 x 0 : aucune demande }
  If (W >= 320) And (H >= 200) And ((W <> DispW) Or (H <> DispH) Or ((B <> 0) And (B <> DispB))) Then
  Begin
    DispW := W; DispH := H; DispB := B;
    DispNew := 1;
  End;
End;

{ mode integre demande par l'hote ; Ack : evenement a acquitter }
Procedure ReadSeamless(Ack : LongInt);
Var M : LongInt;
Begin
  NewReq(REQ_SEAMLESS, 32);
  WrL(Req + 28, Ack);
  If Not Send Then Exit;
  M := RdL(Req + 24);
  If (M < 0) Or (M > 2) Then M := 0;
  If M <> SeamMode Then
  Begin
    SeamMode := M;
    SeamNew := 1;
  End;
End;

{ region visible : N rectangles (x1, y1, x2, y2 en haut a gauche) }
Function SendRegion(N, A : LongInt) : Boolean;
Var R, K, Sz : LongInt;
Begin
  SendRegion := False;
  If IoPort = 0 Then Exit;
  If N < 0 Then N := 0;
  If N > SeamMax Then N := SeamMax;
  R := (LongInt(@RegMem) + 15) And Not 15;
  Sz := 28 + N * 16;
  For K := 0 To Sz - 1 Do WrB(R + K, 0);
  WrL(R, Sz); WrL(R + 4, HDR_VERSION); WrL(R + 8, REQ_VISREGION);
  WrL(R + 12, -1);
  WrL(R + 24, N);
  For K := 0 To N * 4 - 1 Do WrL(R + 28 + K * 4, RdL(A + K * 4));
  OutL(IoPort, R);
  SendRegion := RdL(R + 12) >= 0;
  Inc(SeamSent);
  { diagnostic (gestionnaire de peripheriques) : regions refusees par
    l'hote, nombre de rectangles et code de la derniere }
  SeamLastN := N;
  SeamLastRc := RdL(R + 12);
  If SeamLastRc < 0 Then Inc(SeamBad);
End;

Function Init : Boolean;
Begin
  If State < 0 Then
  Begin
    State := 0;
    Req := (LongInt(@ReqMem) + 15) And Not 15;
    ReqC := (LongInt(@ReqCMem) + 15) And Not 15;
    ReqW := (LongInt(@ReqWMem) + 15) And Not 15;
    U16 := (LongInt(@U16Mem) + 15) And Not 15;
    If FindDev Then
    Begin
      GuestInfo;
      SetupEvents;
      ReadMouse;
      { taille demandee avant le demarrage (fenetre deja redimensionnee) }
      ReadDisplay(0);
      ReadSeamless(0);
      State := 1;
    End
    Else If SimWanted Then
    Begin
      { essai du presse-papiers sans VirtualBox (SET VBOXSIM=COM2) }
      IoPort := 0;
      ClSim := 1;
      SimInit;
      State := 1;
    End;
  End;
  Init := State = 1;
End;

{ evenements de l'hote (lus et acquittes) }
Procedure Poll;
Var Ev : LongInt;
Begin
  NewReq(REQ_ACKEVENTS, 28);
  If Not Send Then Exit;
  Ev := RdL(Req + 24);
  If (Ev And EV_MOUSE_CAPS) <> 0 Then ReadMouse;
  If (Ev And EV_DISPLAY) <> 0 Then ReadDisplay(EV_DISPLAY);
  If (Ev And EV_SEAMLESS) <> 0 Then ReadSeamless(EV_SEAMLESS);
End;

{ ==================================================================== }
{ Presse-papiers partage (service HGCM VBoxSharedClipboard)            }
{ ==================================================================== }

Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';

Function InB(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    in al,dx
    movzx eax,al
    mov R,eax
  end;
  InB := R;
End;

Procedure OutB(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,al
  end;
End;

Function RdB(A : LongInt) : LongInt;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure FillZ(A, N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do WrB(A + K, 0);
End;

{ ---- essai sans VirtualBox : SET VBOXSIM=COM2 (simulateur de l'hote) ---- }

Function SimWanted : Boolean;
Var P, K : LongInt; S : String;
Begin
  SimWanted := False;
  PutStr(LongInt(@NameZ), 'VBOXSIM', 64);
  P := 0;
  If DosScanEnv(LongInt(@NameZ), LongInt(@P)) <> 0 Then Exit;
  If P = 0 Then Exit;
  S := '';
  K := 0;
  While (RdB(P + K) <> 0) And (K < 16) Do
  Begin
    S := S + UpCase(Chr(RdB(P + K)));
    Inc(K);
  End;
  SimWanted := S = 'COM2';
End;

Procedure SimInit;
Begin
  OutB(COM2 + 1, 0);                    { pas d'interruption }
  OutB(COM2 + 3, $80);                  { diviseur : 115200 bauds }
  OutB(COM2, 1); OutB(COM2 + 1, 0);
  OutB(COM2 + 3, 3);                    { 8 bits, sans parite, 1 arret }
  OutB(COM2 + 2, $07);                  { FIFO videes }
  OutB(COM2 + 4, $03);
  While (InB(COM2 + 5) And 1) <> 0 Do Dummy0 := InB(COM2);
End;

Function SimPut(A, N : LongInt) : Boolean;
Var K, T : LongInt;
Begin
  SimPut := False;
  For K := 0 To N - 1 Do
  Begin
    T := KTicks;
    While (InB(COM2 + 5) And $20) = 0 Do
      If KTicks - T > 2000 Then Exit;
    OutB(COM2, RdB(A + K));
  End;
  SimPut := True;
End;

Function SimGet(A, N : LongInt) : Boolean;
Var K, T : LongInt;
Begin
  SimGet := False;
  For K := 0 To N - 1 Do
  Begin
    T := KTicks;
    While (InB(COM2 + 5) And 1) = 0 Do
      If KTicks - T > 3000 Then Exit;
    WrB(A + K, InB(COM2));
  End;
  SimGet := True;
End;

{ trame : taille, requete, tampons LinAddr ; reponse : la requete et les
  tampons (memes tailles) }
Function SimXmit(B : LongInt) : Boolean;
Var N, I, Cnt, P, Nb : LongInt; TA, TN : Array[0..7] Of LongInt;
Begin
  SimXmit := False;
  N := RdL(B);
  Nb := 0;
  If RdL(B + 8) = REQ_HGCM_CALL32 Then
  Begin
    Cnt := RdL(B + 40);
    For I := 0 To Cnt - 1 Do
    Begin
      P := B + 44 + I * 12;
      If ((RdL(P) = PT_LIN_IN) Or (RdL(P) = PT_LIN_OUT)) And (Nb < 8) Then
      Begin
        TA[Nb] := RdL(P + 8); TN[Nb] := RdL(P + 4);
        If TA[Nb] = 0 Then TN[Nb] := 0;
        Inc(Nb);
      End;
    End;
  End;
  If Not SimPut(LongInt(@N), 4) Then Exit;
  If Not SimPut(B, N) Then Exit;
  For I := 0 To Nb - 1 Do
    If Not SimPut(TA[I], TN[I]) Then Exit;
  If Not SimGet(B, N) Then Exit;
  For I := 0 To Nb - 1 Do
    If Not SimGet(TA[I], TN[I]) Then Exit;
  SimXmit := True;
End;

{ ---- requetes HGCM ---- }

Procedure HReq(B, Typ, Size : LongInt);
Begin
  FillZ(B, Size);
  WrL(B, Size); WrL(B + 4, HDR_VERSION); WrL(B + 8, Typ);
  WrL(B + 12, -1);
End;

Procedure HCall(B, Fn, N : LongInt);
Begin
  HReq(B, REQ_HGCM_CALL32, 44 + N * 12);
  WrL(B + 32, ClClient); WrL(B + 36, Fn); WrL(B + 40, N);
End;

Procedure HP32(B, I, V : LongInt);
Begin
  WrL(B + 44 + I * 12, PT_32); WrL(B + 48 + I * 12, V);
End;

Procedure HBuf(B, I, T, A, N : LongInt);
Begin
  WrL(B + 44 + I * 12, T); WrL(B + 48 + I * 12, N); WrL(B + 52 + I * 12, A);
End;

Function HVal(B, I : LongInt) : LongInt;
Begin
  HVal := RdL(B + 48 + I * 12);
End;

{ code d'une requete terminee : celui du VMMDev, puis celui du service }
Function HResult(B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := RdL(B + 12);
  If R = VINF_HGCM_ASYNC_EXECUTE Then R := 0;
  If R >= 0 Then R := RdL(B + 28);
  HResult := R;
End;

{ envoyer la requete B ; rend vrai si elle est terminee (sinon : en
  attente chez l'hote, drapeau VBOX_HGCM_REQ_DONE plus tard) }
Function HSubmit(B : LongInt) : Boolean;
Begin
  If ClSim <> 0 Then
  Begin
    If Not SimXmit(B) Then
    Begin
      WrL(B + 12, -2900);
      HSubmit := True;
      Exit;
    End;
  End
  Else OutL(IoPort, B);
  If RdL(B + 12) = VINF_HGCM_ASYNC_EXECUTE Then
    HSubmit := (RdL(B + 24) And HGCM_REQ_DONE) <> 0
  Else HSubmit := True;
End;

{ appel termine sur place ; rend le code du service.
  Demande 152 : ces appels sont faits depuis la boucle d'entree de
  Presentation Manager (VBoxCheck, toutes les 300 ms) : pendant l'attente,
  ni la souris ni le clavier ne sont lus. On attendait l'hote jusqu'a
  5 s (et cinq fois de suite si le service ne repondait pas au demarrage) :
  le bureau se figeait. On n'attend plus que 200 ms ; au-dela, l'appel
  reste chez l'hote et se termine plus tard (ClPend, verifie par ClFree a
  la verification suivante). Le simulateur (COM2) garde ses 5 s. }
Function HXmit(B : LongInt) : LongInt;
Var T0, Lim : LongInt;
Begin
  If ClSim <> 0 Then Lim := 5000 Else Lim := 200;
  If Not HSubmit(B) Then
  Begin
    T0 := KTicks;
    While (RdL(B + 24) And HGCM_REQ_DONE) = 0 Do
    Begin
      If ClSim <> 0 Then
      Begin
        DosSleep(20);
        If HSubmit(B) Then Break;
      End
      Else DosSleep(1);
      If KTicks - T0 > Lim Then
      Begin
        HXmit := -40;                     { VERR_TIMEOUT }
        If ClSim <> 0 Then
        Begin
          { le bloc reste a l'hote : ne plus s'en servir }
          ClState := -2;
          Exit;
        End;
        { l'hote finira plus tard : le bloc est reserve jusque-la }
        ClPend := 1; ClPendT := KTicks; ClPendK := ClKind;
        Exit;
      End;
    End;
  End;
  HXmit := HResult(B);
End;

Function ClConnect : Boolean;
Begin
  ClConnect := False;
  HReq(ReqC, REQ_HGCM_CONNECT, 168);
  WrL(ReqC + 32, 2);                       { VMMDevHGCMLoc_LocalHost_Existing }
  PutStr(ReqC + 36, 'VBoxSharedClipboard', 128);
  ClKind := 1;
  If HXmit(ReqC) < 0 Then Exit;
  ClClient := RdL(ReqC + 164);
  ClConnect := True;
End;

{ ---- conversions : page de codes 850 <-> UTF-16 ---- }

Function UniTo850(C : LongInt) : LongInt;
Var K : LongInt;
Begin
  If C < $80 Then
  Begin
    UniTo850 := C;
    Exit;
  End;
  UniTo850 := Ord('?');
  For K := 0 To 127 Do
    If Cp850[K] = C Then
    Begin
      UniTo850 := $80 + K;
      Exit;
    End;
  { ponctuation typographique des pages Web et des traitements de texte }
  Case C Of
    $2018, $2019, $201A, $2032 : UniTo850 := 39;
    $201C, $201D, $201E, $2033 : UniTo850 := 34;
    $2010, $2011, $2012, $2013, $2014, $2015, $2212 : UniTo850 := 45;
    $2022 : UniTo850 := $FA;
    $2026 : UniTo850 := 46;
    $2002, $2003, $2009, $200A, $202F : UniTo850 := 32;
    $200B, $200C, $200D, $FEFF : UniTo850 := -1;    { invisibles : omis }
  End;
End;

{ texte de l'hote (UTF-16, Cb octets) -> HostTxt (850) }
Procedure FromUtf16(Cb : LongInt);
Var K, N, C, D : LongInt;
Begin
  N := 0; K := 0;
  While (K + 1 < Cb) And (N < ClMax) Do
  Begin
    C := RdW(U16 + K);
    K := K + 2;
    If C = 0 Then Break;
    If (C >= $D800) And (C <= $DBFF) Then
    Begin
      { hors du plan de base (emoji...) : ? }
      K := K + 2;
      C := Ord('?');
    End;
    D := UniTo850(C);
    If D >= 0 Then
    Begin
      If D = 0 Then D := Ord('?');
      WrB(LongInt(@HostTxt) + N, D);
      Inc(N);
      { points de suspension : trois points }
      If (C = $2026) And (N + 2 <= ClMax) Then
      Begin
        WrB(LongInt(@HostTxt) + N, 46); WrB(LongInt(@HostTxt) + N + 1, 46);
        N := N + 2;
      End;
    End;
  End;
  WrB(LongInt(@HostTxt) + N, 0);
  ClHostLen := N;
End;

{ GuestTxt (850) -> U16 ; rend la taille en octets (0 final compris) ;
  fin de ligne : CR LF }
Function ToUtf16 : LongInt;
Var K, N, C, P : LongInt;
Begin
  N := 0;
  P := 0;
  For K := 0 To ClGuestLen - 1 Do
  Begin
    C := GuestTxt[K];
    If N >= U16Max - 3 Then Break;
    If (C = 10) And (P <> 13) Then
    Begin
      WrW(U16 + N * 2, 13);
      Inc(N);
    End;
    If C >= $80 Then WrW(U16 + N * 2, Cp850[C - $80]) Else WrW(U16 + N * 2, C);
    Inc(N);
    P := C;
  End;
  WrW(U16 + N * 2, 0);
  ToUtf16 := (N + 1) * 2;
End;

{ ---- messages de l'hote ---- }

{ l'hote veut le texte de l'invite (il le colle) }
Procedure ClAnswerRead(Fmt : LongInt);
Var N : LongInt;
Begin
  N := 0;
  If ((Fmt And SHCL_FMT_TEXT) <> 0) And (ClGuestLen >= 0) Then
  Begin
    N := ToUtf16;
    Fmt := SHCL_FMT_TEXT;
  End;
  HCall(ReqC, SHCL_FN_WRITE, 2);
  HP32(ReqC, 0, Fmt);
  HBuf(ReqC, 1, PT_LIN_IN, U16, N);
  ClKind := 2;
  If HXmit(ReqC) >= 0 Then Inc(ClToHost);
End;

{ l'hote a de nouveaux formats : son texte est lu tout de suite }
Procedure ClReadDone(R : LongInt);
Var N : LongInt;
Begin
  If R < 0 Then Exit;
  N := HVal(ReqC, 2);
  { trop long : la partie lue (le tampon est plein) }
  If (R = VINF_BUFFER_OVERFLOW) Or (N > U16Max * 2) Then N := U16Max * 2;
  FromUtf16(N);
  ClHostNew := 1;
  Inc(ClFromHost);
End;

Procedure ClReadHost(Fmt : LongInt);
Var R : LongInt;
Begin
  If (Fmt And SHCL_FMT_TEXT) = 0 Then Exit;
  HCall(ReqC, SHCL_FN_READ, 3);
  HP32(ReqC, 0, SHCL_FMT_TEXT);
  HBuf(ReqC, 1, PT_LIN_OUT, U16, U16Max * 2);
  HP32(ReqC, 2, 0);
  ClKind := 3;
  R := HXmit(ReqC);
  If ClPend <> 0 Then Exit;
  ClReadDone(R);
End;

Procedure ClMessage(Msg, Fmt : LongInt);
Begin
  Case Msg Of
    SHCL_MSG_QUIT : ClState := -1;
    SHCL_MSG_READ : ClAnswerRead(Fmt);
    SHCL_MSG_FORMATS : ClReadHost(Fmt);
  End;
End;

{ demande 152 : le bloc ReqC est-il libre ? Un appel reste chez l'hote
  apres l'attente courte de HXmit : s'il est termine, son resultat est
  traite maintenant ; sinon on reessaiera a la verification suivante
  (15 s sans reponse : service hors d'usage, comme avant) }
Function ClFree : Boolean;
Var R : LongInt;
Begin
  ClFree := True;
  If ClPend = 0 Then Exit;
  If (RdL(ReqC + 24) And HGCM_REQ_DONE) = 0 Then
  Begin
    ClFree := False;
    If KTicks - ClPendT > 15000 Then ClState := -2;
    Exit;
  End;
  ClPend := 0;
  R := HResult(ReqC);
  Case ClPendK Of
    1 : If R >= 0 Then
        Begin
          ClClient := RdL(ReqC + 164);
          ClState := 1;
        End;
    2 : If R >= 0 Then Inc(ClToHost);
    3 : ClReadDone(R);
  End;
End;

{ annonce a l'hote des formats du presse-papiers de PM }
Procedure ClReport;
Begin
  ClRepPend := 0;
  HCall(ReqC, SHCL_FN_REPORT, 1);
  If ClGuestLen >= 0 Then HP32(ReqC, 0, SHCL_FMT_TEXT) Else HP32(ReqC, 0, 0);
  ClKind := 4;
  Dummy0 := HXmit(ReqC);
End;

{ attente du message suivant (MSG_OLD_GET_WAIT, deux parametres 32 bits) }
Procedure ClArm;
Begin
  HCall(ReqW, SHCL_FN_GET_WAIT, 2);
  HP32(ReqW, 0, 0); HP32(ReqW, 1, 0);
  ClWait := 1;
End;

Procedure ClPoll;
Var K, R : LongInt; Done : Boolean;
Begin
  { appel precedent encore chez l'hote : rien d'autre ce tour-ci }
  If Not ClFree Then Exit;
  If ClState = 0 Then
  Begin
    { le service peut manquer au demarrage : nouvel essai toutes les 10 s,
      5 fois }
    If (ClNextTry <> 0) And (KTicks - ClNextTry < 0) Then Exit;
    If ClConnect Then ClState := 1
    Else
    Begin
      Inc(ClTries);
      ClNextTry := KTicks + 10000;
      If ClTries >= 5 Then ClState := -1;
      Exit;
    End;
  End;
  { annonce des formats retardee (bloc occupe a ce moment-la) }
  If (ClRepPend <> 0) And (ClState = 1) Then
  Begin
    ClReport;
    If ClPend <> 0 Then Exit;
  End;
  { quatre messages au plus par verification }
  For K := 1 To 4 Do
  Begin
    If ClState <> 1 Then Exit;
    If ClPend <> 0 Then Exit;
    If ClWait = 0 Then
    Begin
      ClArm;
      Done := HSubmit(ReqW);
    End
    Else If ClSim <> 0 Then Done := HSubmit(ReqW)
    Else Done := (RdL(ReqW + 24) And HGCM_REQ_DONE) <> 0;
    If Not Done Then Exit;
    ClWait := 0;
    R := HResult(ReqW);
    If R < 0 Then
    Begin
      { service arrete ou refus : on ne reessaie plus }
      ClState := -1;
      Exit;
    End;
    ClMessage(HVal(ReqW, 0), HVal(ReqW, 1));
  End;
End;

{ le presse-papiers de PM a change : l'hote est averti (REPORT_FORMATS) }
Procedure ClGuestChanged(A, N : LongInt);
Var K : LongInt;
Begin
  If (A = 0) Or (N < 0) Then ClGuestLen := -1
  Else
  Begin
    If N > ClMax Then N := ClMax;
    For K := 0 To N - 1 Do GuestTxt[K] := RdB(A + K);
    GuestTxt[N] := 0;
    ClGuestLen := N;
  End;
  If ClState = 0 Then ClPoll;
  If ClState <> 1 Then Exit;
  { bloc encore chez l'hote : l'annonce partira a la verification suivante }
  If Not ClFree Then
  Begin
    ClRepPend := 1;
    Exit;
  End;
  ClReport;
End;

Function VBoxGuestRequest(P : LongInt) : LongInt;
Var Cmd : LongInt; S : String;
Begin
  VBoxGuestRequest := 0;
  Cmd := RdL(P);
  If Not Init Then
  Begin
    If Cmd = 4 Then PutStr(RdL(P + 4), 'Absent (pas une machine virtuelle VirtualBox)', RdL(P + 8));
    Exit;
  End;
  Case Cmd Of
    1 : VBoxGuestRequest := 1;
    2 :
      Begin
        If MouseAbs = 0 Then
        Begin
          { l'hote a-t-il active l'integration depuis ? }
          Poll;
          If MouseAbs = 0 Then Exit;
        End;
        NewReq(REQ_GETMOUSE, 36);
        If Not Send Then Exit;
        If (RdL(Req + 24) And MOUSE_HOST_WANTS_ABSOLUTE) = 0 Then
        Begin
          MouseAbs := 0;
          Exit;
        End;
        WrL(P + 4, RdL(Req + 28) And $FFFF); WrL(P + 8, RdL(Req + 32) And $FFFF);
        VBoxGuestRequest := 1;
      End;
    3 :
      Begin
        Poll;
        If DispNew <> 0 Then
        Begin
          DispNew := 0;
          WrL(P + 4, DispW); WrL(P + 8, DispH); WrL(P + 12, DispB);
          VBoxGuestRequest := 1;
        End;
      End;
    4 :
      Begin
        S := 'VirtualBox Guest Service (VMMDev 80EE:CAFE), port ' + Hex4(IoPort) + 'h, IRQ ' + IStr(PciIrq) +
             ' ; hote VirtualBox ' + IStr(HostMajor) + '.' + IStr(HostMinor) + '.' + IStr(HostBuild) +
             ' ; souris ';
        If MouseAbs <> 0 Then S := S + 'integree (absolue)' Else S := S + 'relative';
        S := S + ' ; taille de l''ecran par l''hote ; mode integre : ';
        Case SeamMode Of
          1 :
            Begin
              { chaine courte (255) : texte bref }
              S := S + 'actif (' + IStr(SeamSent) + ' envoi(s), ' + IStr(SeamBad) + ' refus, ' + IStr(SeamLastN) +
                   ' rect.';
              If SeamLastRc < 0 Then S := S + ', rc ' + IStr(SeamLastRc);
              S := S + ')';
            End;
          2 : S := S + 'fenetres de l''hote (non gere)';
        Else
          S := S + 'disponible (Host+L)';
        End;
        S := S + ' ; presse-papiers partage : ';
        Case ClState Of
          1 : S := S + 'actif (' + IStr(ClFromHost) + ' recu(s), ' + IStr(ClToHost) + ' envoye(s))';
          0 : S := S + 'pas encore connecte';
          -2 : S := S + 'hors service (l''hote ne repond plus)';
        Else
          S := S + 'service absent';
        End;
        If ClSim <> 0 Then S := 'Simulateur de l''hote sur COM2 (SET VBOXSIM=COM2) ; presse-papiers ' + IStr(ClState);
        PutStr(RdL(P + 4), S, RdL(P + 8));
        VBoxGuestRequest := 1 Or (MouseAbs * 2);
      End;
    5 :
      Begin
        WrL(P + 4, HostMajor * 65536 + HostMinor); WrL(P + 8, HostRev);
        VBoxGuestRequest := 1;
      End;
    6 :
      Begin
        ClPoll;
        If ClHostNew <> 0 Then
        Begin
          ClHostNew := 0;
          WrL(P + 4, LongInt(@HostTxt)); WrL(P + 8, ClHostLen);
          VBoxGuestRequest := 1;
        End;
      End;
    7 :
      Begin
        ClGuestChanged(RdL(P + 4), RdL(P + 8));
        If ClState = 1 Then VBoxGuestRequest := 1;
      End;
    8 :
      Begin
        WrL(P + 4, SeamMode);
        If SeamNew <> 0 Then
        Begin
          SeamNew := 0;
          VBoxGuestRequest := 1;
        End;
      End;
    9 :
      If SendRegion(RdL(P + 4), RdL(P + 8)) Then VBoxGuestRequest := 1;
  End;
End;

Exports
  VBoxGuestRequest Index 1 Name 'VBOXGUESTREQUEST';

BEGIN
  State := -1; MouseAbs := 0; HostHidden := 0; DispW := 0; DispH := 0; DispB := 0; DispNew := 0;
  HostMajor := 0; HostMinor := 0; HostBuild := 0; HostRev := 0;
  ClState := 0; ClClient := 0; ClWait := 0; ClSim := 0; ClTries := 0; ClNextTry := 0;
  ClHostNew := 0; ClGuestLen := -1; ClHostLen := 0; ClToHost := 0; ClFromHost := 0;
  ClPend := 0; ClPendT := 0; ClPendK := 0; ClKind := 0; ClRepPend := 0;
  SeamMode := 0; SeamNew := 0; SeamSent := 0; SeamBad := 0; SeamLastN := 0; SeamLastRc := 0;
END.
