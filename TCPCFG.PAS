{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TCPCFG - Configuration TCP/IP d'OS2-Zero (dossier Outils
                reseau) : carnet des parametres du reseau (adresse fixe ou
                DHCP, routage, noms d'hotes, pilote, demarrage des
                serveurs, etat de l'interface).
}

Program TCPCFG;

{$R-,S-,I-}

{ Compilation : OS2PC TCPCFG.PAS   (produit TCPCFG.EXE)

  Le carnet "Configuration TCP/IP" d'OS/2 Warp (TCPCFG2) refait pour la
  pile TCP/IP d'OS2-Zero (TCPIP32.DLL). Sans lui, la pile se configure
  toute seule par DHCP au premier usage ; une adresse fixe demandait de
  modifier CONFIG.SYS a la main (SET IP_ADDRESS=...). Ce programme montre
  et change tous ces reglages, et les applique tout de suite.

  La fenetre
  ----------
  Un carnet a la facon d'OS/2 Warp : reliure a spirale a gauche, pages
  empilees, onglets a droite, titre de la page en bleu, boutons Appliquer,
  Annuler, Par defaut et Aide au bas de la page, fleches pour tourner les
  pages (aussi Alt+Pg.suiv. / Alt+Pg.prec.). Six pages :
  - Reseau : l'interface (lan0, la carte Ethernet ; lo, la boucle locale
    127.0.0.1, en lecture seule), "Activer l'interface", "Automatiquement,
    par DHCP" ou "Manuellement" avec l'adresse IP et le masque de
    sous-reseau (aussi /24 ou 24) ; la carte, son adresse physique et
    l'adresse en service ;
  - Routage : la passerelle par defaut (avec le DHCP, vide = celle du
    serveur DHCP) et la table de routage en vigueur (reseau local,
    route par defaut, diffusion, boucle locale) ;
  - Noms d'hotes : nom de l'ordinateur (HOSTNAME), domaine local
    (IP_DOMAIN, ajoute aux noms sans point), serveurs DNS principal et
    secondaire (avec le DHCP, vides = ceux du serveur DHCP), et le fichier
    HOSTS (noms locaux, lus avant le DNS) : ajouter, supprimer ;
  - General : le pilote de la carte (SET NETDRIVER : detection
    automatique, E1000, PCNET, ENA, XENNET ou NONE ; pris en compte au
    prochain demarrage), le fichier CONFIG.SYS utilise ;
  - Demarrage : les serveurs lances avec OS2-Zero par une ligne RUN= de
    CONFIG.SYS, aux formats des serveurs eux-memes (Serveur Web :
    RUN=C:\WEBSRV.EXE /SERVICE ; Serveur SSH : RUN=C:\SSHSRV.EXE /START
    /MIN ; Serveur Bureau a distance : RUN=C:\RDPSRV.EXE /START /MIN ;
    Serveur DNS : RUN=C:\DNSSRV.EXE /START /MIN) ;
  - Etat : ce que la pile utilise en ce moment (TCPIPINFO et TCPIPSTATS) :
    carte, lien, mode, adresse, masque, diffusion, passerelle, DNS,
    serveur DHCP et bail, trames et octets ; mis a jour chaque seconde ;
    bouton Renouveler (nouvelle demande DHCP).

  Appliquer
  ---------
  Les valeurs sont verifiees (adresses a.b.c.d, masque contigu, adresse
  ni reseau ni diffusion du sous-reseau, passerelle dans le sous-reseau,
  noms d'hote valides), puis :
  1. CONFIG.SYS (lecteur de demarrage, OS2_BOOTDRIVE) : les lignes SET
     IP_ADDRESS, IP_NETMASK, IP_GATEWAY, IP_DNS, IP_DNS2, IP_DOMAIN,
     HOSTNAME, IP_INTERFACE et NETDRIVER, et les lignes RUN= des serveurs,
     sont remplacees a leur place, ajoutees a la fin ou retirees (valeur
     vide) ; les autres lignes ne bougent pas. Sur le CD-ROM en direct,
     CONFIG.SYS est en lecture seule : les reglages valent alors pour la
     session seulement (le programme le dit) ;
  2. l'environnement du systeme (SetEnvironmentVariableA) : les programmes
     et TCPIP32.DLL voient les nouvelles valeurs tout de suite ;
  3. si l'adresse, le masque, la passerelle, les DNS, le domaine ou
     l'interface ont change : TCPIPRENEW refait la configuration de lan0
     sans redemarrer (DHCP ou adresse fixe), dans un fil a part ; la
     nouvelle adresse est annoncee a la fin ;
  4. le fichier HOSTS (%ETC%\HOSTS, sinon C:\HOSTS, ou D:\HOSTS si C: est
     en lecture seule). Demande 327 : %ETC%\HOSTS, sinon C:\MPTN\ETC\HOSTS
     (sa place sous OS/2 Warp), ou D:\MPTN\ETC\HOSTS si C: est en lecture
     seule (CD-ROM en direct) ; le repertoire est cree au besoin ; un
     ancien C:\HOSTS ou D:\HOSTS est encore lu s'il n'y a rien d'autre.

  TCPIP32.DLL n'est jamais appelee par le fil de la fenetre : TCPIPINFO
  peut attendre une configuration DHCP en cours (jusqu'a 45 s) ; un fil de
  travail (DosCreateThread) lit l'etat chaque seconde et fait les
  TCPIPRENEW, et la fenetre lit ses resultats (sans chaines : celles du
  runtime ne se partagent pas entre fils).

  Menus d'OS/2 : Fichier (Appliquer, Annuler les modifications, Valeurs
  par defaut de la page, Renouveler le bail DHCP, Quitter), Affichage (les
  six pages, page suivante et precedente, Actualiser l'etat), Aide (aide
  generale, aide sur la page, informations sur le produit).

  Parametres : /PAGE:n (page de depart, 1 a 6) ; /TEST (essais sans
  fenetre, resultats sur le port serie COM1 : analyse et verification des
  adresses et des masques, edition de CONFIG.SYS sur un fichier d'essai
  D:\TCPTEST.SYS, fichier HOSTS d'essai, etat de TCPIP32.DLL) ; /TEST
  /NET (en plus : adresse fixe 10.0.2.20 appliquee puis retour au DHCP,
  sur la carte de QEMU). }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1;

  { zone cliente (coordonnees de haut en bas) }
  CW = 620; CH = 420;
  PX1 = 30; PY1 = 6; PX2 = 470; PY2 = 384;      { page du carnet }
  TX1 = 478; TW = 128; TY0 = 12; THt = 30;     { onglets }
  BtnY = 346; StatY = 400;
  NPages = 6;
  ArX1 = 414; ArX2 = 438; ArY = 350; ArS = 20;  { fleches de page }

  { controles }
  ID_IFLIST = 100; ID_ENABLE = 101; ID_DHCP = 102; ID_MANUAL = 103; ID_IP = 104; ID_MASK = 105;
  ID_GW = 110;
  ID_HOST = 120; ID_DOMAIN = 121; ID_DNS1 = 122; ID_DNS2 = 123; ID_HLIST = 124; ID_HIP = 125;
  ID_HNAME = 126; ID_HADD = 127; ID_HDEL = 128;
  ID_DRV0 = 130;                                { 130..135 }
  ID_WEB = 140; ID_SSH = 141; ID_RDP = 142; ID_DNS = 143;
  ID_RENEW = 150;
  ID_APPLY = 160; ID_UNDO = 161; ID_DEFAULT = 162; ID_HELPB = 163;
  { commandes des menus }
  cmApply = 201; cmUndo = 202; cmDefault = 203; cmRenew = 204; cmQuit = 205;
  cmPage0 = 211;                                { 211..216 }
  cmNext = 221; cmPrev = 222; cmRefresh = 223;
  cmHelp = 231; cmPageHelp = 232; cmAbout = 233;

  NDrv = 6;
  MaxHosts = 64;
  CfgCap = 65536;
  NKeys = 13;

Type
  PBytes = ^TBytes;
  TBytes = Array[0..65535] Of Byte;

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
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Function DosOpen(PName, PH, PAct, Size, Attr, OFlag, OMode, Ea : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, P, N, PGot : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, P, N, PDone : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function KSetEnv(PName, PValue : LongInt) : LongInt; External 'DOSCALLS' Name 'SetEnvironmentVariableA';

Function TcpipInfo(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPINFO';
Function TcpipRenew : LongInt; External 'TCPIP32' Name 'TCPIPRENEW';
Function TcpipStats(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPSTATS';

Var
  Hab, Hmq, Frame, Client, MenuH, Dummy, Hps : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Page : LongInt;
  InModal : Boolean;
  { controles }
  HIfList, HEnable, HDhcp, HManual, HIp, HMask, HGw, HHost, HDomain, HDns1, HDns2 : LongInt;
  HHList, HHIp, HHName, HHAdd, HHDel, HRenewB, HApply, HUndo, HDefault, HHelpB : LongInt;
  HDrv : Array[0..NDrv - 1] Of LongInt;
  HWeb, HSsh, HRdp, HDnsS : LongInt;
  PgCtl : Array[0..NPages - 1, 0..15] Of LongInt;
  PgN : Array[0..NPages - 1] Of LongInt;
  { reglages (valeurs de la fenetre) }
  IfEnabled, UseDhcp : Boolean;
  EIp, EMask, EGw, EHost, EDomain, EDns1, EDns2 : String;
  Drv : LongInt;
  AWeb, ASsh, ARdp, ADnsS : Boolean;
  NH : LongInt;
  HsIp : Array[0..MaxHosts - 1] Of String[15];
  HsName : Array[0..MaxHosts - 1] Of String[63];
  SelIf : LongInt;                     { 0 lan0, 1 boucle locale }
  { reglages en vigueur (Annuler, modifications) }
  OEnabled, ODhcp : Boolean;
  OIp, OMask, OGw, OHost, ODomain, ODns1, ODns2 : String;
  ODrv : LongInt;
  OWeb, OSsh, ORdp, ODnsS : Boolean;
  ONH : LongInt;
  OHsIp : Array[0..MaxHosts - 1] Of String[15];
  OHsName : Array[0..MaxHosts - 1] Of String[63];
  HostsPath : String;
  { CONFIG.SYS }
  CfgIn, CfgOut : Array[0..CfgCap - 1] Of Byte;
  KeyName : Array[0..NKeys - 1] Of String[16];
  KeyLine : Array[0..NKeys - 1] Of String;
  { fil de travail : etat de TCPIP32.DLL (sans chaines) }
  WkRun, WkRenew, WkNow : Boolean;
  WkTid, WkGen, WkSt, WkRenDone, WkRenRes, WkBusy : LongInt;
  WInfoT, WInfo : Array[0..15] Of LongInt;
  WTxtT, WTxt : Array[0..255] Of Byte;
  WStatT, WStat : Array[0..3] Of LongInt;
  SeenGen, SeenRen : LongInt;
  Applying : Boolean;
  StatusMsg : String;
  TestMode, TestNet : Boolean;
  TestOk, TestFail : LongInt;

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

Function GetZ(A : LongInt) : String;
Var S : String; P : PBytes;
Begin
  S := '';
  P := Pointer(A);
  If A <> 0 Then
    While (P^[Length(S)] <> 0) And (Length(S) < 255) Do S := S + Chr(P^[Length(S)]);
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

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ a.b.c.d (a dans l'octet de poids fort) }
Function IpStr(V : LongInt) : String;
Begin
  IpStr := IStr((V Shr 24) And 255) + '.' + IStr((V Shr 16) And 255) + '.' + IStr((V Shr 8) And 255) + '.' +
           IStr(V And 255);
End;

{ analyse stricte : quatre nombres de 0 a 255 separes par des points }
Function ParseIp4(S : String; Var V : LongInt) : Boolean;
Var K, N, Part, Digits : LongInt;
Begin
  ParseIp4 := False;
  V := 0;
  S := Trim(S);
  If (S = '') Or (Length(S) > 15) Then Exit;
  N := 0; Part := 0; Digits := 0;
  S := S + '.';
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      Part := Part * 10 + Ord(S[K]) - 48;
      Inc(Digits);
      If (Part > 255) Or (Digits > 3) Then Exit;
    End
    Else If S[K] = '.' Then
    Begin
      If Digits = 0 Then Exit;
      V := (V Shl 8) Or Part;
      Inc(N);
      Part := 0; Digits := 0;
    End
    Else Exit;
  ParseIp4 := N = 4;
End;

{ masque contigu (des 1 puis des 0), non nul }
Function MaskOk(M : LongInt) : Boolean;
Var Inv : LongInt;
Begin
  Inv := Not M;
  MaskOk := (M <> 0) And ((Inv And (Inv + 1)) = 0);
End;

Function PrefixOf(M : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 31 DownTo 0 Do
    If ((M Shr K) And 1) <> 0 Then Inc(N);
  PrefixOf := N;
End;

Function MaskOfPrefix(N : LongInt) : LongInt;
Begin
  If N <= 0 Then MaskOfPrefix := 0
  Else If N >= 32 Then MaskOfPrefix := -1
  Else MaskOfPrefix := Not ((1 Shl (32 - N)) - 1);
End;

{ masque : a.b.c.d, /n ou n (longueur du prefixe) }
Function ParseMask(S : String; Var M : LongInt) : Boolean;
Var N, K : LongInt;
Begin
  ParseMask := False;
  S := Trim(S);
  If (S <> '') And (S[1] = '/') Then Delete(S, 1, 1);
  If (S <> '') And (Length(S) <= 2) Then
  Begin
    N := 0;
    For K := 1 To Length(S) Do
      If (S[K] >= '0') And (S[K] <= '9') Then N := N * 10 + Ord(S[K]) - 48 Else Exit;
    If (N < 1) Or (N > 32) Then Exit;
    M := MaskOfPrefix(N);
    ParseMask := True;
    Exit;
  End;
  If Not ParseIp4(S, M) Then Exit;
  ParseMask := MaskOk(M);
End;

{ adresse d'un hote : ni 0.x, ni 127.x, ni multidiffusion ou reservee }
Function UnicastOk(V : LongInt) : Boolean;
Var A : LongInt;
Begin
  A := (V Shr 24) And 255;
  UnicastOk := (A <> 0) And (A <> 127) And (A < 224);
End;

{ nom d'hote (une etiquette : lettres, chiffres, tirets) ou nom complet
  (etiquettes separees par des points) }
Function NameOk(S : String; Dots : Boolean) : Boolean;
Var K, L : LongInt; C : Char;
Begin
  NameOk := False;
  If (S = '') Or (Length(S) > 63) Then Exit;
  L := 0;
  For K := 1 To Length(S) Do
  Begin
    C := UpCase(S[K]);
    If C = '.' Then
    Begin
      If (Not Dots) Or (L = 0) Or (S[K - 1] = '-') Then Exit;
      L := 0;
    End
    Else If ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or (C = '_') Then Inc(L)
    Else If C = '-' Then
    Begin
      If L = 0 Then Exit;
      Inc(L);
    End
    Else Exit;
  End;
  NameOk := (L > 0) And (S[Length(S)] <> '-');
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Procedure SetEnvS(N, V : String);
Begin
  PutZ(LongInt(@NameZ2), V);
  If V = '' Then Dummy := KSetEnv(Z(N), 0) Else Dummy := KSetEnv(Z(N), LongInt(@NameZ2));
End;

Function FileExists(Path : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    FileExists := True;
  End
  Else FileExists := False;
End;

{ fichier entier dans CfgIn (rend la taille, -1 : absent) }
Function ReadAll(Path : String) : LongInt;
Var H, A, Got : LongInt;
Begin
  ReadAll := -1;
  H := 0; A := 0; Got := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Exit;
  If DosRead(H, LongInt(@CfgIn), CfgCap - 1, LongInt(@Got)) <> 0 Then Got := 0;
  Dummy := DosClose(H);
  If (Got < 0) Or (Got > CfgCap - 1) Then Got := 0;
  ReadAll := Got;
End;

{ CfgOut[0..N-1] -> fichier ; faux : impossible (lecture seule...) }
Function WriteAll(Path : String; N : LongInt) : Boolean;
Var H, A, Done : LongInt;
Begin
  WriteAll := False;
  H := 0; A := 0; Done := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  If DosWrite(H, LongInt(@CfgOut), N, LongInt(@Done)) = 0 Then WriteAll := Done = N;
  Dummy := DosClose(H);
End;

Function CfgSysPath : String;
Var S : String;
Begin
  S := GetEnvS('OS2_BOOTDRIVE');
  If (Length(S) < 2) Or (S[2] <> ':') Then S := 'C:';
  CfgSysPath := Copy(S, 1, 2) + '\CONFIG.SYS';
End;

{ port serie COM1 (/TEST) }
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

{ ==================================================================== }
{ Fil de travail : TCPIP32.DLL                                          }
{ ==================================================================== }

Function Worker(P : LongInt) : LongInt;
Var K, T : LongInt;
Begin
  T := 0;
  While WkRun Do
  Begin
    If WkRenew Then
    Begin
      WkBusy := 1;
      WkRenRes := TcpipRenew;
      WkRenew := False;
      WkNow := True;
      Inc(WkRenDone);
    End;
    If WkNow Or (T <= 0) Then
    Begin
      WkNow := False;
      WkBusy := 2;
      For K := 0 To 15 Do WInfoT[K] := 0;
      WTxtT[0] := 0;
      WInfoT[10] := LongInt(@WTxtT); WInfoT[11] := 255;
      WkSt := TcpipInfo(LongInt(@WInfoT));
      Dummy := TcpipStats(LongInt(@WStatT));
      For K := 0 To 15 Do WInfo[K] := WInfoT[K];
      For K := 0 To 255 Do WTxt[K] := WTxtT[K];
      For K := 0 To 3 Do WStat[K] := WStatT[K];
      Inc(WkGen);
      WkBusy := 0;
      T := 10;
    End;
    Dummy := DosSleep(100);
    Dec(T);
  End;
  Worker := 0;
End;

{ carte et adresse MAC (texte de TCPIPINFO : "carte (PILOTE.DLL), MAC ...") }
Function CardDesc : String;
Var S : String; K : LongInt;
Begin
  S := GetZ(LongInt(@WTxt));
  K := Pos(', MAC ', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  CardDesc := S;
End;

Function CardMac : String;
Var S : String; K : LongInt;
Begin
  S := GetZ(LongInt(@WTxt));
  K := Pos(', MAC ', S);
  If K > 0 Then CardMac := UpStr(Copy(S, K + 6, 17)) Else CardMac := '';
End;

Function CardDrv : String;
Var S : String; A, B : LongInt;
Begin
  { dernieres parentheses : "Intel PRO/1000 MT Desktop (82540EM) (E1000.DLL)" }
  S := CardDesc;
  A := Length(S);
  While (A > 0) And (S[A] <> '(') Do Dec(A);
  B := Pos(')', Copy(S, A + 1, 255)) + A;
  If (A > 0) And (B > A) Then CardDrv := Copy(S, A + 1, B - A - 1) Else CardDrv := '';
End;

{ ==================================================================== }
{ CONFIG.SYS                                                            }
{ ==================================================================== }

Const
  DrvCode : Array[0..NDrv - 1] Of String[8] = ('', 'E1000', 'PCNET', 'ENA', 'XENNET', 'NONE');
  KeyRunN : Array[9..12] Of String[8] = ('WEBSRV', 'SSHSRV', 'RDPSRV', 'DNSSRV');

{ lignes voulues d'apres les reglages (vide : ligne retiree) }
Procedure BuildKeys;
Var K : LongInt;
Begin
  KeyName[0] := 'IP_ADDRESS'; KeyName[1] := 'IP_NETMASK'; KeyName[2] := 'IP_GATEWAY'; KeyName[3] := 'IP_DNS';
  KeyName[4] := 'IP_DNS2'; KeyName[5] := 'IP_DOMAIN'; KeyName[6] := 'HOSTNAME'; KeyName[7] := 'IP_INTERFACE';
  KeyName[8] := 'NETDRIVER'; KeyName[9] := ''; KeyName[10] := ''; KeyName[11] := ''; KeyName[12] := '';
  For K := 0 To NKeys - 1 Do KeyLine[K] := '';
  If Not UseDhcp Then
  Begin
    KeyLine[0] := Trim(EIp);
    KeyLine[1] := Trim(EMask);
  End;
  KeyLine[2] := Trim(EGw);
  KeyLine[3] := Trim(EDns1);
  KeyLine[4] := Trim(EDns2);
  KeyLine[5] := Trim(EDomain);
  If UpStr(Trim(EHost)) <> 'OS2-0' Then KeyLine[6] := Trim(EHost);
  If Not IfEnabled Then KeyLine[7] := 'OFF';
  KeyLine[8] := DrvCode[Drv];
  If AWeb Then KeyLine[9] := 'RUN=C:\WEBSRV.EXE /SERVICE';
  If ASsh Then KeyLine[10] := 'RUN=C:\SSHSRV.EXE /START /MIN';
  If ARdp Then KeyLine[11] := 'RUN=C:\RDPSRV.EXE /START /MIN';
  If ADnsS Then KeyLine[12] := 'RUN=C:\DNSSRV.EXE /START /MIN';
  For K := 0 To 8 Do
    If KeyLine[K] <> '' Then KeyLine[K] := 'SET ' + KeyName[K] + '=' + KeyLine[K];
End;

{ cle geree par la ligne L : 0..12, -1 : aucune }
Function LineKey(L : String) : LongInt;
Var U, N : String; K, P : LongInt;
Begin
  LineKey := -1;
  U := UpStr(Trim(L));
  If Copy(U, 1, 4) = 'RUN=' Then
  Begin
    For K := 9 To 12 Do
      If Pos(KeyRunN[K], U) > 0 Then LineKey := K;
    Exit;
  End;
  If Copy(U, 1, 4) <> 'SET ' Then Exit;
  P := Pos('=', U);
  If P = 0 Then Exit;
  N := Trim(Copy(U, 5, P - 5));
  For K := 0 To 8 Do
    If N = KeyName[K] Then LineKey := K;
End;

Var
  CfgOutN : LongInt;

Procedure OutLine(L : String);
Var K : LongInt;
Begin
  For K := 1 To Length(L) Do
    If CfgOutN < CfgCap - 2 Then
    Begin
      CfgOut[CfgOutN] := Ord(L[K]);
      Inc(CfgOutN);
    End;
  If CfgOutN < CfgCap - 2 Then
  Begin
    CfgOut[CfgOutN] := 13; CfgOut[CfgOutN + 1] := 10;
    CfgOutN := CfgOutN + 2;
  End;
End;

{ remplace les lignes gerees de Path (a leur place ; les doubles sont
  retirees ; les manquantes ajoutees a la fin). 0 : bon, 1 : fichier
  introuvable, 2 : ecriture impossible }
Function EditCfg(Path : String) : LongInt;
Var N, K, St, Key : LongInt; L : String; Done : Array[0..NKeys - 1] Of Boolean; Long : Boolean;
Begin
  N := ReadAll(Path);
  If N < 0 Then
  Begin
    EditCfg := 1;
    Exit;
  End;
  For K := 0 To NKeys - 1 Do Done[K] := False;
  CfgOutN := 0;
  K := 0;
  While K < N Do
  Begin
    St := K;
    L := ''; Long := False;
    While (K < N) And (CfgIn[K] <> 10) Do
    Begin
      If (CfgIn[K] <> 13) And (CfgIn[K] <> 26) Then
      Begin
        If Length(L) < 250 Then L := L + Chr(CfgIn[K]) Else Long := True;
      End;
      Inc(K);
    End;
    If K < N Then Inc(K);
    If Long Then Key := -1 Else Key := LineKey(L);
    If Key < 0 Then
    Begin
      { ligne inchangee (copiee telle quelle, fin de ligne comprise) }
      While (St < K) And (CfgOutN < CfgCap - 2) Do
      Begin
        If CfgIn[St] <> 26 Then
        Begin
          CfgOut[CfgOutN] := CfgIn[St];
          Inc(CfgOutN);
        End;
        Inc(St);
      End;
      If (K >= N) And (CfgOutN > 0) And (CfgOut[CfgOutN - 1] <> 10) Then
      Begin
        CfgOut[CfgOutN] := 13; CfgOut[CfgOutN + 1] := 10;
        CfgOutN := CfgOutN + 2;
      End;
    End
    Else If Not Done[Key] Then
    Begin
      Done[Key] := True;
      If KeyLine[Key] <> '' Then OutLine(KeyLine[Key]);
    End;
  End;
  For K := 0 To NKeys - 1 Do
    If (Not Done[K]) And (KeyLine[K] <> '') Then OutLine(KeyLine[K]);
  If WriteAll(Path, CfgOutN) Then EditCfg := 0 Else EditCfg := 2;
End;

{ lignes RUN= presentes dans CONFIG.SYS }
Procedure ReadAutoStart(Path : String);
Var N, K, Key : LongInt; L : String;
Begin
  OWeb := False; OSsh := False; ORdp := False; ODnsS := False;
  N := ReadAll(Path);
  If N <= 0 Then Exit;
  L := '';
  For K := 0 To N Do
    If (K = N) Or (CfgIn[K] = 10) Or (CfgIn[K] = 13) Then
    Begin
      Key := LineKey(L);
      If Key = 9 Then OWeb := True;
      If Key = 10 Then OSsh := True;
      If Key = 11 Then ORdp := True;
      If Key = 12 Then ODnsS := True;
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(CfgIn[K]);
End;

{ ==================================================================== }
{ Fichier HOSTS                                                         }
{ ==================================================================== }

Function HostsCandidate : String;
Var S : String;
Begin
  S := GetEnvS('ETC');
  If S <> '' Then
  Begin
    If S[Length(S)] <> '\' Then S := S + '\';
    HostsCandidate := S + 'HOSTS';
  End
  Else HostsCandidate := 'C:\MPTN\ETC\HOSTS';
End;

{ lit les entrees d'un fichier HOSTS dans OHsIp/OHsName }
Function LoadHostsFrom(Path : String) : Boolean;
Var N, K, W, V : LongInt; L, Tok, Ip : String; C : Char;
Begin
  LoadHostsFrom := False;
  ONH := 0;
  N := ReadAll(Path);
  If N < 0 Then Exit;
  LoadHostsFrom := True;
  L := '';
  For K := 0 To N Do
  Begin
    If K = N Then C := #10 Else C := Chr(CfgIn[K]);
    If (C = #10) Or (C = #13) Then
    Begin
      If Pos('#', L) > 0 Then L := Copy(L, 1, Pos('#', L) - 1);
      L := L + ' ';
      W := 0; Tok := ''; Ip := '';
      For V := 1 To Length(L) Do
        If (L[V] = ' ') Or (L[V] = #9) Then
        Begin
          If Tok <> '' Then
          Begin
            If W = 0 Then Ip := Tok
            Else If (ONH < MaxHosts) And ParseIp4(Ip, W) Then
            Begin
              OHsIp[ONH] := Ip; OHsName[ONH] := Copy(Tok, 1, 63);
              Inc(ONH);
              W := 1;
            End;
            If W = 0 Then W := 1;
            Tok := '';
          End;
        End
        Else If Length(Tok) < 80 Then Tok := Tok + L[V];
      L := '';
    End
    Else If Length(L) < 250 Then L := L + C;
  End;
End;

Procedure LoadHosts;
Begin
  HostsPath := HostsCandidate;
  If LoadHostsFrom(HostsPath) Then Exit;
  If LoadHostsFrom('C:\MPTN\ETC\HOSTS') Then Begin HostsPath := 'C:\MPTN\ETC\HOSTS'; Exit; End;
  If LoadHostsFrom('D:\MPTN\ETC\HOSTS') Then Begin HostsPath := 'D:\MPTN\ETC\HOSTS'; Exit; End;
  If LoadHostsFrom('C:\HOSTS') Then Begin HostsPath := 'C:\HOSTS'; Exit; End;
  If LoadHostsFrom('D:\HOSTS') Then Begin HostsPath := 'D:\HOSTS'; Exit; End;
  ONH := 0;
End;

{ cree les repertoires de Path (C:\MPTN\ETC pour C:\MPTN\ETC\HOSTS) }
Procedure MkDirsOf(Path : String);
Var K : LongInt;
Begin
  For K := 4 To Length(Path) Do
    If Path[K] = '\' Then Dummy := DosCreateDir(Z(Copy(Path, 1, K - 1)), 0);
End;

{ ecrit les entrees NH dans Path ; faux : impossible }
Function SaveHostsTo(Path : String) : Boolean;
Var K : LongInt;
Begin
  MkDirsOf(Path);
  CfgOutN := 0;
  OutLine('# HOSTS d''OS2-Zero : noms locaux, lus par TCPIP32.DLL avant le DNS');
  OutLine('# (ecrit par Configuration TCP/IP, TCPCFG.EXE) ; format : adresse nom');
  OutLine('127.0.0.1' + #9 + 'localhost');
  For K := 0 To NH - 1 Do
    If UpStr(HsName[K]) <> 'LOCALHOST' Then OutLine(HsIp[K] + #9 + HsName[K]);
  SaveHostsTo := WriteAll(Path, CfgOutN);
End;

{ ==================================================================== }
{ Reglages : lecture, copie, verification                               }
{ ==================================================================== }

Procedure LoadSettings;
Var S : String; V, K : LongInt;
Begin
  OEnabled := UpStr(GetEnvS('IP_INTERFACE')) <> 'OFF';
  S := Trim(GetEnvS('IP_ADDRESS'));
  ODhcp := (S = '') Or (UpStr(S) = 'DHCP') Or Not ParseIp4(S, V);
  If ODhcp Then OIp := '' Else OIp := S;
  OMask := Trim(GetEnvS('IP_NETMASK'));
  If ODhcp Then OMask := '';
  OGw := Trim(GetEnvS('IP_GATEWAY'));
  ODns1 := Trim(GetEnvS('IP_DNS'));
  ODns2 := Trim(GetEnvS('IP_DNS2'));
  ODomain := Trim(GetEnvS('IP_DOMAIN'));
  OHost := Trim(GetEnvS('HOSTNAME'));
  If OHost = '' Then OHost := 'OS2-0';
  S := UpStr(Trim(GetEnvS('NETDRIVER')));
  If Pos('.', S) > 0 Then S := Copy(S, 1, Pos('.', S) - 1);
  ODrv := 0;
  For K := 1 To NDrv - 1 Do
    If S = DrvCode[K] Then ODrv := K;
  ReadAutoStart(CfgSysPath);
  LoadHosts;
End;

{ reglages en vigueur -> reglages de la fenetre }
Procedure CopyFromOrig;
Var K : LongInt;
Begin
  IfEnabled := OEnabled; UseDhcp := ODhcp;
  EIp := OIp; EMask := OMask; EGw := OGw; EHost := OHost; EDomain := ODomain; EDns1 := ODns1; EDns2 := ODns2;
  Drv := ODrv; AWeb := OWeb; ASsh := OSsh; ARdp := ORdp; ADnsS := ODnsS;
  NH := ONH;
  For K := 0 To NH - 1 Do
  Begin
    HsIp[K] := OHsIp[K]; HsName[K] := OHsName[K];
  End;
End;

Procedure CopyToOrig;
Var K : LongInt;
Begin
  OEnabled := IfEnabled; ODhcp := UseDhcp;
  OIp := EIp; OMask := EMask; OGw := EGw; OHost := EHost; ODomain := EDomain; ODns1 := EDns1; ODns2 := EDns2;
  ODrv := Drv; OWeb := AWeb; OSsh := ASsh; ORdp := ARdp; ODnsS := ADnsS;
  ONH := NH;
  For K := 0 To NH - 1 Do
  Begin
    OHsIp[K] := HsIp[K]; OHsName[K] := HsName[K];
  End;
End;

Function HostsChanged : Boolean;
Var K : LongInt;
Begin
  HostsChanged := True;
  If NH <> ONH Then Exit;
  For K := 0 To NH - 1 Do
    If (HsIp[K] <> OHsIp[K]) Or (UpStr(HsName[K]) <> UpStr(OHsName[K])) Then Exit;
  HostsChanged := False;
End;

Function NetChanged : Boolean;
Begin
  NetChanged := (IfEnabled <> OEnabled) Or (UseDhcp <> ODhcp) Or
    ((Not UseDhcp) And ((Trim(EIp) <> OIp) Or (Trim(EMask) <> OMask))) Or
    (Trim(EGw) <> OGw) Or (Trim(EDns1) <> ODns1) Or (Trim(EDns2) <> ODns2) Or (Trim(EDomain) <> ODomain);
End;

Function AnyChanged : Boolean;
Begin
  AnyChanged := NetChanged Or (Trim(EHost) <> OHost) Or (Drv <> ODrv) Or (AWeb <> OWeb) Or (ASsh <> OSsh) Or
                (ARdp <> ORdp) Or (ADnsS <> ODnsS) Or HostsChanged;
End;

{ verifie les reglages ; Pg : page de l'erreur ; '' : bons }
Function Validate(Var Pg : LongInt) : String;
Var Ip, M, G, D : LongInt;
Begin
  Validate := '';
  Ip := 0; M := 0;
  Pg := 0;
  If IfEnabled And Not UseDhcp Then
  Begin
    If Not ParseIp4(EIp, Ip) Then
    Begin
      Validate := 'L''adresse IP "' + EIp + '" n''est pas valable : il faut quatre nombres de 0 '#133' 255 s'#130'par'#130's ' +
                  'par des points (ex. 192.168.1.20).';
      Exit;
    End;
    If Not UnicastOk(Ip) Then
    Begin
      Validate := 'L''adresse IP ' + IpStr(Ip) + ' ne peut pas '#136'tre celle d''un ordinateur (0.x, 127.x : boucle ' +
                  'locale, 224 et plus : multidiffusion ou r'#130'serv'#130'e).';
      Exit;
    End;
    If Not ParseMask(EMask, M) Then
    Begin
      Validate := 'Le masque de sous-r'#130'seau "' + EMask + '" n''est pas valable (ex. 255.255.255.0, ou /24).';
      Exit;
    End;
    If PrefixOf(M) <= 30 Then
    Begin
      If (Ip And Not M) = 0 Then
      Begin
        Validate := IpStr(Ip) + ' est l''adresse du r'#130'seau ' + IpStr(Ip And M) + '/' + IStr(PrefixOf(M)) +
                    ', pas celle d''un ordinateur.';
        Exit;
      End;
      If (Ip And Not M) = Not M Then
      Begin
        Validate := IpStr(Ip) + ' est l''adresse de diffusion du r'#130'seau ' + IpStr(Ip And M) + '/' +
                    IStr(PrefixOf(M)) + ', pas celle d''un ordinateur.';
        Exit;
      End;
    End;
  End;
  Pg := 1;
  If Trim(EGw) <> '' Then
  Begin
    If (Not ParseIp4(EGw, G)) Or Not UnicastOk(G) Then
    Begin
      Validate := 'L''adresse de la passerelle "' + EGw + '" n''est pas valable.';
      Exit;
    End;
    If IfEnabled And (Not UseDhcp) And ((G And M) <> (Ip And M)) Then
    Begin
      Validate := 'La passerelle ' + IpStr(G) + ' n''est pas dans le sous-r'#130'seau ' + IpStr(Ip And M) + '/' +
                  IStr(PrefixOf(M)) + ' : l''ordinateur ne pourrait pas la joindre.';
      Exit;
    End;
    If IfEnabled And (Not UseDhcp) And (G = Ip) Then
    Begin
      Validate := 'La passerelle ne peut pas '#136'tre l''adresse de l''ordinateur lui-m'#136'me.';
      Exit;
    End;
  End;
  Pg := 2;
  If (Trim(EHost) = '') Or Not NameOk(Trim(EHost), False) Then
  Begin
    Validate := 'Le nom de l''ordinateur "' + EHost + '" n''est pas valable : lettres, chiffres et tirets, 63 ' +
                'caract'#138'res au plus, sans point.';
    Exit;
  End;
  If (Trim(EDomain) <> '') And Not NameOk(Trim(EDomain), True) Then
  Begin
    Validate := 'Le nom de domaine "' + EDomain + '" n''est pas valable (ex. maison.local).';
    Exit;
  End;
  If (Trim(EDns1) <> '') And ((Not ParseIp4(EDns1, D)) Or Not UnicastOk(D)) Then
  Begin
    Validate := 'L''adresse du serveur DNS principal "' + EDns1 + '" n''est pas valable.';
    Exit;
  End;
  If (Trim(EDns2) <> '') And ((Not ParseIp4(EDns2, D)) Or Not UnicastOk(D)) Then
  Begin
    Validate := 'L''adresse du serveur DNS secondaire "' + EDns2 + '" n''est pas valable.';
    Exit;
  End;
  If (Trim(EDns2) <> '') And (Trim(EDns1) = '') Then
  Begin
    Validate := 'Un serveur DNS secondaire demande aussi un serveur DNS principal.';
    Exit;
  End;
  Pg := 0;
End;

{ forme normale des valeurs (masque /24 -> 255.255.255.0...) }
Procedure Normalize;
Var V : LongInt;
Begin
  EIp := Trim(EIp); EGw := Trim(EGw); EDns1 := Trim(EDns1); EDns2 := Trim(EDns2);
  EHost := Trim(EHost); EDomain := Trim(EDomain);
  If ParseIp4(EIp, V) Then EIp := IpStr(V);
  If ParseMask(EMask, V) Then EMask := IpStr(V) Else EMask := Trim(EMask);
  If ParseIp4(EGw, V) Then EGw := IpStr(V);
  If ParseIp4(EDns1, V) Then EDns1 := IpStr(V);
  If ParseIp4(EDns2, V) Then EDns2 := IpStr(V);
  If UseDhcp Then
  Begin
    EIp := ''; EMask := '';
  End;
End;

{ ==================================================================== }
{ Messages                                                              }
{ ==================================================================== }

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  InModal := True;
  MShow := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  InModal := False;
End;

Function Ask(S, Cap : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(S);
  Ask := MShow(Cap, Fl);
End;

{ ==================================================================== }
{ Dessin (coordonnees de haut en bas)                                   }
{ ==================================================================== }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte coupe a Max caracteres }
Procedure OutCut(X, Y : LongInt; S : String; Max, Fg : LongInt);
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max - 1) + '>';
  OutTxt(X, Y, S, Fg, CLR_PALEGRAY);
End;

Procedure GroupBox(X, Y, W, H : LongInt; T : String);
Begin
  Edge(X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
  Edge(X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
  FBar(X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
  OutTxt(X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

Function PageName(P : LongInt) : String;
Begin
  Case P Of
    0 : PageName := 'R'#130'seau';
    1 : PageName := 'Routage';
    2 : PageName := 'Noms d''h'#147'tes';
    3 : PageName := 'G'#130'n'#130'ral';
    4 : PageName := 'D'#130'marrage';
  Else
    PageName := #144'tat';
  End;
End;

Function PageTitle(P : LongInt) : String;
Begin
  Case P Of
    0 : PageTitle := 'Param'#138'tres de l''interface r'#130'seau';
    1 : PageTitle := 'Passerelle et table de routage';
    2 : PageTitle := 'Noms d''h'#147'tes et serveurs DNS';
    3 : PageTitle := 'Pilote de la carte r'#130'seau';
    4 : PageTitle := 'Serveurs d'#130'marr'#130's avec OS2-Zero';
  Else
    PageTitle := #144'tat de l''interface lan0';
  End;
End;

{ reliure a spirale, pages empilees, onglets }
Procedure DrawNotebook;
Var Y, I, X : LongInt;
Begin
  FBar(0, 0, CW - 1, StatY - 1, CLR_PALEGRAY);
  { pages empilees (en bas et a droite) }
  For I := 3 DownTo 1 Do
  Begin
    FBar(PX1 + I * 3, PY2 + I * 3, PX2 + I * 3, PY2 + I * 3, CLR_DARKGRAY);
    FBar(PX2 + I * 3, PY1 + I * 3, PX2 + I * 3, PY2 + I * 3, CLR_DARKGRAY);
    FBar(PX1 + I * 3, PY2 + I * 3 - 1, PX2 + I * 3 - 1, PY2 + I * 3 - 1, CLR_WHITE);
    FBar(PX2 + I * 3 - 1, PY1 + I * 3, PX2 + I * 3 - 1, PY2 + I * 3 - 1, CLR_WHITE);
  End;
  { la page }
  FBar(PX1, PY1, PX2, PY2, CLR_PALEGRAY);
  Edge(PX1, PY1, PX2, PY2, CLR_WHITE, CLR_BLACK);
  Edge(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, CLR_WHITE, CLR_DARKGRAY);
  { reliure : anneaux }
  Y := PY1 + 12;
  While Y < PY2 - 10 Do
  Begin
    FBar(6, Y, PX1 + 8, Y + 3, CLR_DARKGRAY);
    FBar(6, Y, PX1 + 7, Y, CLR_WHITE);
    FBar(6, Y + 3, PX1 + 8, Y + 3, CLR_BLACK);
    FBar(4, Y - 1, 6, Y + 4, CLR_BLACK);
    Y := Y + 13;
  End;
  { onglets (a droite, decales comme des pages empilees) }
  For I := 0 To NPages - 1 Do
  Begin
    X := TX1 + I * 2;
    Y := TY0 + I * THt;
    If I = Page Then
    Begin
      FBar(PX2 - 1, Y + 1, X + TW, Y + THt - 3, CLR_PALEGRAY);
      FBar(PX2, Y, X + TW, Y, CLR_WHITE);
      FBar(X + TW, Y, X + TW, Y + THt - 2, CLR_BLACK);
      FBar(PX2, Y + THt - 2, X + TW, Y + THt - 2, CLR_BLACK);
      OutTxt(X + 10, Y + 6, PageName(I), CLR_BLACK, CLR_PALEGRAY);
      OutTxt(X + 11, Y + 6, PageName(I), CLR_BLACK, -255);
      { trait de selection a la facon d'OS/2 }
      FBar(X + 8, Y + 22, X + 10 + Length(PageName(I)) * 8, Y + 22, CLR_BLACK);
    End
    Else
    Begin
      FBar(X, Y + 2, X + TW - 2, Y + THt - 4, CLR_PALEGRAY);
      Edge(X, Y + 2, X + TW - 2, Y + THt - 4, CLR_WHITE, CLR_DARKGRAY);
      FBar(X + TW - 1, Y + 3, X + TW - 1, Y + THt - 3, CLR_BLACK);
      FBar(X + 1, Y + THt - 3, X + TW - 1, Y + THt - 3, CLR_BLACK);
      OutTxt(X + 10, Y + 6, PageName(I), CLR_BLACK, CLR_PALEGRAY);
    End;
  End;
  { titre de la page }
  X := (PX1 + PX2) Div 2 - Length(PageTitle(Page)) * 4;
  OutTxt(X, PY1 + 10, PageTitle(Page), CLR_BLUE, CLR_PALEGRAY);
  { fleches de page }
  For I := 0 To 1 Do
  Begin
    If I = 0 Then X := ArX1 Else X := ArX2;
    FBar(X, ArY, X + ArS - 1, ArY + ArS - 1, CLR_PALEGRAY);
    Edge(X, ArY, X + ArS - 1, ArY + ArS - 1, CLR_WHITE, CLR_BLACK);
    Edge(X + 1, ArY + 1, X + ArS - 2, ArY + ArS - 2, CLR_WHITE, CLR_DARKGRAY);
    For Y := 0 To 4 Do
      If I = 0 Then
      Begin
        If Page > 0 Then FBar(X + 6 + Y, ArY + 9 - Y, X + 6 + Y, ArY + 10 + Y, CLR_BLACK)
        Else FBar(X + 6 + Y, ArY + 9 - Y, X + 6 + Y, ArY + 10 + Y, CLR_DARKGRAY);
      End
      Else
      Begin
        If Page < NPages - 1 Then FBar(X + 13 - Y, ArY + 9 - Y, X + 13 - Y, ArY + 10 + Y, CLR_BLACK)
        Else FBar(X + 13 - Y, ArY + 9 - Y, X + 13 - Y, ArY + 10 + Y, CLR_DARKGRAY);
      End;
  End;
End;

Procedure Row(Y : LongInt; Lbl, V : String; Fg : LongInt);
Begin
  OutTxt(48, Y, Lbl, CLR_BLACK, CLR_PALEGRAY);
  OutCut(200, Y, V, 33, Fg);
End;

Function ModeText : String;
Begin
  If (WInfo[14] And 1) <> 0 Then ModeText := 'interface d'#130'sactiv'#130'e'
  Else If WkSt = 0 Then ModeText := 'aucune carte r'#130'seau'
  Else If WkSt = 1 Then ModeText := 'pas d''adresse (DHCP sans r'#130'ponse)'
  Else If WInfo[5] <> 0 Then ModeText := 'DHCP'
  Else ModeText := 'adresse fixe';
End;

Function AddrText(V : LongInt) : String;
Begin
  If V = 0 Then AddrText := '(aucune)' Else AddrText := IpStr(V);
End;

Procedure DrawPageNet;
Begin
  OutTxt(44, 40, 'Interface :', CLR_DARKBLUE, CLR_PALEGRAY);
  GroupBox(220, 40, 240, 196, 'Options de configuration');
  OutTxt(252, 136, 'Adresse IP :', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(252, 184, 'Masque de sous-r'#130'seau :', CLR_BLACK, CLR_PALEGRAY);
  GroupBox(44, 244, 416, 92, 'Carte r'#130'seau');
  If WkGen = 0 Then
  Begin
    OutTxt(56, 266, 'Lecture de l'''#130'tat de la carte...', CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  If SelIf = 1 Then
  Begin
    OutCut(56, 266, 'Boucle locale (logicielle) : 127.0.0.1', 50, CLR_BLACK);
    OutCut(56, 286, 'Toujours active ; elle ne se configure pas.', 50, CLR_DARKGRAY);
    Exit;
  End;
  If WkSt = 0 Then
  Begin
    OutCut(56, 266, 'Aucune carte r'#130'seau trouv'#130'e.', 50, CLR_DARKRED);
    OutCut(56, 286, 'Pilotes : E1000, PCNET, ENA, XENNET (page G'#130'n'#130'ral).', 50, CLR_DARKGRAY);
    Exit;
  End;
  OutCut(56, 264, CardDesc, 50, CLR_BLACK);
  OutCut(56, 282, 'Adresse physique : ' + CardMac, 50, CLR_BLACK);
  If WkSt = 2 Then
    OutCut(56, 300, 'En service : ' + IpStr(WInfo[1]) + '/' + IStr(PrefixOf(WInfo[2])) + ' (' + ModeText + ')', 50,
           CLR_DARKGREEN)
  Else OutCut(56, 300, 'En service : ' + ModeText, 50, CLR_DARKRED);
End;

Procedure DrawPageRoute;
Var Y, Net : LongInt;
Begin
  GroupBox(44, 40, 416, 92, 'Passerelle par d'#130'faut');
  OutTxt(56, 64, 'Adresse du routeur :', CLR_BLACK, CLR_PALEGRAY);
  If UseDhcp Then OutCut(56, 98, 'Vide : passerelle donn'#130'e par le serveur DHCP.', 50, CLR_DARKGRAY)
  Else OutCut(56, 98, 'Vide : pas de passerelle (r'#130'seau local seulement).', 50, CLR_DARKGRAY);
  GroupBox(44, 140, 416, 196, 'Table de routage (en vigueur)');
  OutTxt(56, 162, 'Destination', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(184, 162, 'Masque', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(312, 162, 'Passerelle', CLR_DARKBLUE, CLR_PALEGRAY);
  OutTxt(412, 162, 'If.', CLR_DARKBLUE, CLR_PALEGRAY);
  FBar(56, 179, 448, 179, CLR_DARKGRAY);
  Y := 184;
  If (WkGen > 0) And (WkSt = 2) Then
  Begin
    If WInfo[3] <> 0 Then
    Begin
      OutTxt(56, Y, 'par d'#130'faut', CLR_BLACK, CLR_PALEGRAY);
      OutTxt(184, Y, '0.0.0.0', CLR_BLACK, CLR_PALEGRAY);
      OutTxt(312, Y, IpStr(WInfo[3]), CLR_BLACK, CLR_PALEGRAY);
      OutTxt(412, Y, 'lan0', CLR_BLACK, CLR_PALEGRAY);
      Y := Y + 18;
    End;
    Net := WInfo[1] And WInfo[2];
    OutTxt(56, Y, IpStr(Net), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(184, Y, IpStr(WInfo[2]), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(312, Y, '(directe)', CLR_BLACK, CLR_PALEGRAY);
    OutTxt(412, Y, 'lan0', CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 18;
    OutTxt(56, Y, IpStr(WInfo[1] Or Not WInfo[2]), CLR_BLACK, CLR_PALEGRAY);
    OutTxt(184, Y, '255.255.255.255', CLR_BLACK, CLR_PALEGRAY);
    OutTxt(312, Y, '(diffusion)', CLR_BLACK, CLR_PALEGRAY);
    OutTxt(412, Y, 'lan0', CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 18;
  End;
  OutTxt(56, Y, '127.0.0.0', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(184, Y, '255.0.0.0', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(312, Y, '(directe)', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(412, Y, 'lo', CLR_BLACK, CLR_PALEGRAY);
  Y := Y + 18;
  If (WkGen > 0) And (WkSt <> 2) Then
    OutCut(56, Y + 6, 'lan0 n''a pas d''adresse : aucune route par la carte.', 50, CLR_DARKRED);
  OutCut(56, 290, 'Routes calcul'#130'es par TCPIP32.DLL d''apr'#138's', 50, CLR_DARKGRAY);
  OutCut(56, 306, 'l''adresse, le masque et la passerelle.', 50, CLR_DARKGRAY);
End;

Procedure DrawPageHosts;
Begin
  OutTxt(48, 44, 'Nom de l''ordinateur :', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(48, 70, 'Domaine local :', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(48, 96, 'Serveur DNS principal :', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(48, 122, 'Serveur DNS secondaire :', CLR_BLACK, CLR_PALEGRAY);
  If UseDhcp Then
    OutCut(48, 146, 'DNS vides : serveurs donn'#130's par le serveur DHCP.', 52, CLR_DARKGRAY)
  Else OutCut(48, 146, 'Domaine : ajout'#130' aux noms sans point.', 52, CLR_DARKGRAY);
  GroupBox(44, 166, 416, 172, 'Fichier HOSTS (noms locaux, lus avant le DNS)');
  OutTxt(312, 188, 'Adresse :', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(312, 232, 'Nom :', CLR_BLACK, CLR_PALEGRAY);
  OutCut(56, 318, HostsPath, 30, CLR_DARKGRAY);
End;

Procedure DrawPageGeneral;
Var S : String;
Begin
  GroupBox(44, 40, 416, 180, 'Pilote de la carte (SET NETDRIVER)');
  If WkGen = 0 Then S := '...'
  Else If WkSt = 0 Then S := 'aucun'
  Else S := CardDrv;
  OutCut(48, 230, 'Pilote en service : ' + S, 52, CLR_BLACK);
  OutCut(48, 248, 'Un nouveau pilote est charg'#130' au prochain', 52, CLR_DARKGRAY);
  OutCut(48, 264, 'd'#130'marrage d''OS2-Zero.', 52, CLR_DARKGRAY);
  OutCut(48, 290, 'Fichier : ' + CfgSysPath, 52, CLR_BLACK);
End;

Procedure DrawPageAuto;
Begin
  GroupBox(44, 40, 416, 200, 'Lignes RUN= de CONFIG.SYS');
  If FileExists('C:\WEBSRV.EXE') Then OutCut(74, 80, 'HTTP et HTTPS, PSP, ASP et PHP', 46, CLR_DARKGRAY)
  Else OutCut(74, 80, '(non install'#130')', 46, CLR_DARKRED);
  If FileExists('C:\SSHSRV.EXE') Then OutCut(74, 124, 'Port 22, interpr'#130'teur de commandes et SFTP', 46, CLR_DARKGRAY)
  Else OutCut(74, 124, '(non install'#130')', 46, CLR_DARKRED);
  If FileExists('C:\RDPSRV.EXE') Then OutCut(74, 168, 'Port 3389, TLS et NLA', 46, CLR_DARKGRAY)
  Else OutCut(74, 168, '(non install'#130')', 46, CLR_DARKRED);
  If FileExists('C:\DNSSRV.EXE') Then OutCut(74, 212, 'Port 53, zones locales, relais et cache', 46, CLR_DARKGRAY)
  Else OutCut(74, 212, '(non install'#130')', 46, CLR_DARKRED);
  OutCut(48, 252, 'Les serveurs coch'#130's d'#130'marrent avec OS2-Zero,', 52, CLR_BLACK);
  OutCut(48, 268, 'm'#136'me sans personne devant l'''#130'cran.', 52, CLR_BLACK);
  OutCut(48, 292, 'Effet au prochain d'#130'marrage.', 52, CLR_DARKGRAY);
End;

Procedure DrawPageState;
Var Y, C : LongInt;
Begin
  If WkGen = 0 Then
  Begin
    OutTxt(48, 48, 'Lecture de l'''#130'tat de la carte...', CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  Y := 38;
  If WkSt = 0 Then Row(Y, 'Carte', 'aucune', CLR_DARKRED) Else Row(Y, 'Carte', CardDesc, CLR_BLACK);
  Y := Y + 17;
  Row(Y, 'Adresse physique', CardMac, CLR_BLACK); Y := Y + 17;
  If WInfo[6] <> 0 Then Row(Y, 'Lien', 'actif (connect'#130')', CLR_DARKGREEN)
  Else Row(Y, 'Lien', 'inactif (d'#130'connect'#130')', CLR_DARKRED);
  Y := Y + 17;
  If WkSt = 2 Then C := CLR_DARKGREEN Else C := CLR_DARKRED;
  If WkBusy = 1 Then Row(Y, 'Configuration', 'en cours...', CLR_DARKBLUE) Else Row(Y, 'Configuration', ModeText, C);
  Y := Y + 17;
  If WkSt = 2 Then
  Begin
    Row(Y, 'Adresse IP', IpStr(WInfo[1]), CLR_BLACK); Y := Y + 17;
    Row(Y, 'Masque', IpStr(WInfo[2]) + ' (/' + IStr(PrefixOf(WInfo[2])) + ')', CLR_BLACK); Y := Y + 17;
    Row(Y, 'Diffusion', IpStr(WInfo[1] Or Not WInfo[2]), CLR_BLACK); Y := Y + 17;
    Row(Y, 'Passerelle', AddrText(WInfo[3]), CLR_BLACK); Y := Y + 17;
    Row(Y, 'DNS principal', AddrText(WInfo[4]), CLR_BLACK); Y := Y + 17;
    Row(Y, 'DNS secondaire', AddrText(WInfo[13]), CLR_BLACK); Y := Y + 17;
    If WInfo[5] <> 0 Then
    Begin
      Row(Y, 'Serveur DHCP', AddrText(WInfo[12]), CLR_BLACK); Y := Y + 17;
      Row(Y, 'Bail', IStr(WInfo[9]) + ' s', CLR_BLACK); Y := Y + 17;
    End;
  End
  Else Y := Y + 17;
  Row(Y, 'Trames re'#135'ues/env.', IStr(WStat[0]) + ' / ' + IStr(WStat[1]), CLR_BLACK); Y := Y + 17;
  Row(Y, 'Octets re'#135'us/env.', IStr(WStat[2]) + ' / ' + IStr(WStat[3]), CLR_BLACK);
End;

Procedure DrawStatus;
Var S : String;
Begin
  FBar(0, StatY, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(4, StatY + 1, CW - 5, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  S := StatusMsg;
  If S = '' Then
  Begin
    If AnyChanged Then S := 'Modifications non appliqu'#130'es (Appliquer).'
    Else S := 'Configuration TCP/IP de lan0 : ' + ModeText;
  End;
  OutCut(10, StatY + 2, S, 62, CLR_BLACK);
  OutTxt(CW - 100, StatY + 2, 'Page ' + IStr(Page + 1) + ' de ' + IStr(NPages), CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  DrawNotebook;
  Case Page Of
    0 : DrawPageNet;
    1 : DrawPageRoute;
    2 : DrawPageHosts;
    3 : DrawPageGeneral;
    4 : DrawPageAuto;
    5 : DrawPageState;
  End;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
End;

Procedure RedrawStatus;
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH - StatY;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

{ zone de la page sans les controles (Etat, carte) }
Procedure RedrawPageArea(Y1, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := PX1 + 2; Rc[1] := CH - Y2; Rc[2] := PX2 - 1; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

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
Var K : LongInt;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmApply, '~Appliquer');
  MAdd(cmUndo, 'A~nnuler les modifications');
  MAdd(cmDefault, 'Valeurs par ~d'#130'faut de la page');
  MAdd(0, '');
  MAdd(cmRenew, '~Renouveler le bail DHCP');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, 'A~ffichage');
  For K := 0 To NPages - 1 Do MAdd(cmPage0 + K, PageName(K));
  MAdd(0, '');
  MAdd(cmNext, 'Page ~suivante'#9'Alt+Pg.suiv');
  MAdd(cmPrev, 'Page ~pr'#130'c'#130'dente'#9'Alt+Pg.pr'#130'c');
  MAdd(0, '');
  MAdd(cmRefresh, 'A~ctualiser l'''#130'tat'#9'F5');
  MSubEnd;
  MSubBegin(302, '~Aide');
  MAdd(cmHelp, '~Aide g'#130'n'#130'rale'#9'F1');
  MAdd(cmPageHelp, 'Aide sur la ~page');
  MAdd(0, '');
  MAdd(cmAbout, '~Informations sur le produit');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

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

{ ==================================================================== }
{ Controles                                                             }
{ ==================================================================== }

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Client, Cls, Txt, Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Procedure AddPg(P, H : LongInt);
Begin
  PgCtl[P, PgN[P]] := H;
  Inc(PgN[P]);
End;

Function Entry(P, X, Y, W, Id, Lim : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := Ctl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(H, EM_SETTEXTLIMIT, Lim, 0);
  AddPg(P, H);
  Entry := H;
End;

Function Check(P, X, Y, W : LongInt; S : String; Id, Style : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or Style, X, Y, W, 20, Id);
  GrayBack(H);
  AddPg(P, H);
  Check := H;
End;

Procedure CreateControls;
Var K : LongInt;
Begin
  For K := 0 To NPages - 1 Do PgN[K] := 0;
  { Reseau }
  HIfList := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 44, 58, 166, 112, ID_IFLIST);
  AddPg(0, HIfList);
  HEnable := Check(0, 232, 60, 220, '~Activer l''interface', ID_ENABLE, BS_AUTOCHECKBOX);
  HDhcp := Check(0, 232, 88, 222, 'Automatiquement, par ~DHCP', ID_DHCP, BS_AUTORADIOBUTTON Or WS_GROUP);
  HManual := Check(0, 232, 112, 200, '~Manuellement :', ID_MANUAL, BS_AUTORADIOBUTTON);
  HIp := Entry(0, 252, 156, 150, ID_IP, 15);
  HMask := Entry(0, 252, 204, 150, ID_MASK, 15);
  { Routage }
  HGw := Entry(1, 228, 62, 150, ID_GW, 15);
  { Noms d'hotes }
  HHost := Entry(2, 248, 42, 200, ID_HOST, 63);
  HDomain := Entry(2, 248, 68, 200, ID_DOMAIN, 63);
  HDns1 := Entry(2, 248, 94, 150, ID_DNS1, 15);
  HDns2 := Entry(2, 248, 120, 150, ID_DNS2, 15);
  HHList := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 56, 188, 246, 124, ID_HLIST);
  AddPg(2, HHList);
  HHIp := Entry(2, 312, 206, 140, ID_HIP, 15);
  HHName := Entry(2, 312, 250, 140, ID_HNAME, 63);
  HHAdd := Ctl(WC_BUTTON, Z('A~jouter'), WS_TABSTOP Or BS_PUSHBUTTON, 312, 282, 66, 24, ID_HADD);
  AddPg(2, HHAdd);
  HHDel := Ctl(WC_BUTTON, Z('~Supprimer'), WS_TABSTOP Or BS_PUSHBUTTON, 382, 282, 74, 24, ID_HDEL);
  AddPg(2, HHDel);
  { General }
  HDrv[0] := Check(3, 60, 62, 380, 'D'#130'tection ~automatique (recommand'#130'e)', ID_DRV0, BS_AUTORADIOBUTTON Or WS_GROUP);
  HDrv[1] := Check(3, 60, 86, 380, 'Intel PRO/1000 (E~1000)', ID_DRV0 + 1, BS_AUTORADIOBUTTON);
  HDrv[2] := Check(3, 60, 110, 380, 'AMD PCnet (~PCNET)', ID_DRV0 + 2, BS_AUTORADIOBUTTON);
  HDrv[3] := Check(3, 60, 134, 380, 'Amazon ENA, instances Nitro (E~NA)', ID_DRV0 + 3, BS_AUTORADIOBUTTON);
  HDrv[4] := Check(3, 60, 158, 380, 'Xen netfront (~XENNET)', ID_DRV0 + 4, BS_AUTORADIOBUTTON);
  HDrv[5] := Check(3, 60, 182, 380, 'Aucune carte r'#130'seau (~NONE)', ID_DRV0 + 5, BS_AUTORADIOBUTTON);
  { Demarrage }
  HWeb := Check(4, 56, 60, 390, 'Serveur ~Web (WEBSRV.EXE /SERVICE)', ID_WEB, BS_AUTOCHECKBOX);
  HSsh := Check(4, 56, 104, 390, 'Serveur ~SSH (SSHSRV.EXE /START /MIN)', ID_SSH, BS_AUTOCHECKBOX);
  HRdp := Check(4, 56, 148, 390, '~Bureau '#133' distance (RDPSRV.EXE /START)', ID_RDP, BS_AUTOCHECKBOX);
  HDnsS := Check(4, 56, 192, 390, 'Serveur ~DNS (DNSSRV.EXE /START /MIN)', ID_DNS, BS_AUTOCHECKBOX);
  { Etat }
  HRenewB := Ctl(WC_BUTTON, Z('~Renouveler le bail'), WS_TABSTOP Or BS_PUSHBUTTON, 48, 312, 160, 26, ID_RENEW);
  AddPg(5, HRenewB);
  { boutons du bas de la page (toutes les pages) }
  HApply := Ctl(WC_BUTTON, Z('A~ppliquer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, 40, BtnY, 88, 26,
                ID_APPLY);
  HUndo := Ctl(WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 134, BtnY, 88, 26, ID_UNDO);
  HDefault := Ctl(WC_BUTTON, Z('Par d'#130'faut'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 228, BtnY, 88, 26,
                  ID_DEFAULT);
  HHelpB := Ctl(WC_BUTTON, Z('Aide'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 322, BtnY, 80, 26, ID_HELPB);
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function GetText(H : LongInt) : String;
Begin
  TxtBuf[0] := 0;
  Dummy := WinQueryWindowText(H, 100, LongInt(@TxtBuf));
  GetText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Function IsChecked(H : LongInt) : Boolean;
Begin
  IsChecked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure FillHostList;
Var K : LongInt;
Begin
  Dummy := WinSendMsg(HHList, LM_DELETEALL, 0, 0);
  For K := 0 To NH - 1 Do
  Begin
    PutZ(LongInt(@TxtBuf), Copy(HsIp[K] + '                ', 1, 16) + HsName[K]);
    Dummy := WinSendMsg(HHList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
  End;
End;

{ reglages -> controles (page Reseau selon l'interface choisie) }
Procedure SyncNet;
Var En, Man : Boolean; V : LongInt;
Begin
  If SelIf = 1 Then
  Begin
    SetCheck(HEnable, True);
    SetCheck(HDhcp, False); SetCheck(HManual, True);
    SetText(HIp, '127.0.0.1'); SetText(HMask, '255.0.0.0');
    Dummy := WinEnableWindow(HEnable, 0);
    Dummy := WinEnableWindow(HDhcp, 0); Dummy := WinEnableWindow(HManual, 0);
    Dummy := WinEnableWindow(HIp, 0); Dummy := WinEnableWindow(HMask, 0);
    Exit;
  End;
  SetCheck(HEnable, IfEnabled);
  SetCheck(HDhcp, UseDhcp); SetCheck(HManual, Not UseDhcp);
  En := IfEnabled;
  Man := En And Not UseDhcp;
  Dummy := WinEnableWindow(HEnable, 1);
  Dummy := WinEnableWindow(HDhcp, Ord(En)); Dummy := WinEnableWindow(HManual, Ord(En));
  Dummy := WinEnableWindow(HIp, Ord(Man)); Dummy := WinEnableWindow(HMask, Ord(Man));
  If UseDhcp Then
  Begin
    { adresse obtenue du serveur DHCP, grisee }
    If (WkGen > 0) And (WkSt = 2) And (WInfo[5] <> 0) Then
    Begin
      SetText(HIp, IpStr(WInfo[1])); SetText(HMask, IpStr(WInfo[2]));
    End
    Else
    Begin
      SetText(HIp, ''); SetText(HMask, '');
    End;
  End
  Else
  Begin
    SetText(HIp, EIp);
    If ParseMask(EMask, V) Then SetText(HMask, IpStr(V)) Else SetText(HMask, EMask);
  End;
End;

Procedure SyncAll;
Var K : LongInt;
Begin
  SyncNet;
  SetText(HGw, EGw);
  SetText(HHost, EHost); SetText(HDomain, EDomain); SetText(HDns1, EDns1); SetText(HDns2, EDns2);
  FillHostList;
  For K := 0 To NDrv - 1 Do SetCheck(HDrv[K], K = Drv);
  SetCheck(HWeb, AWeb); SetCheck(HSsh, ASsh); SetCheck(HRdp, ARdp); SetCheck(HDnsS, ADnsS);
  Dummy := WinEnableWindow(HWeb, Ord(FileExists('C:\WEBSRV.EXE') Or AWeb));
  Dummy := WinEnableWindow(HSsh, Ord(FileExists('C:\SSHSRV.EXE') Or ASsh));
  Dummy := WinEnableWindow(HRdp, Ord(FileExists('C:\RDPSRV.EXE') Or ARdp));
  Dummy := WinEnableWindow(HDnsS, Ord(FileExists('C:\DNSSRV.EXE') Or ADnsS));
End;

{ controles -> reglages }
Procedure ReadControls;
Var K : LongInt;
Begin
  If SelIf = 0 Then
  Begin
    IfEnabled := IsChecked(HEnable);
    UseDhcp := Not IsChecked(HManual);
    If Not UseDhcp Then
    Begin
      EIp := GetText(HIp); EMask := GetText(HMask);
    End;
  End;
  EGw := GetText(HGw);
  EHost := GetText(HHost); EDomain := GetText(HDomain); EDns1 := GetText(HDns1); EDns2 := GetText(HDns2);
  For K := 0 To NDrv - 1 Do
    If IsChecked(HDrv[K]) Then Drv := K;
  AWeb := IsChecked(HWeb); ASsh := IsChecked(HSsh); ARdp := IsChecked(HRdp); ADnsS := IsChecked(HDnsS);
End;

Procedure SyncMenu;
Var K : LongInt;
Begin
  For K := 0 To NPages - 1 Do MenuCheck(cmPage0 + K, K = Page);
  MenuEnable(cmNext, Page < NPages - 1);
  MenuEnable(cmPrev, Page > 0);
  MenuEnable(cmApply, Not Applying);
  MenuEnable(cmRenew, (Not Applying) And UseDhcp And IfEnabled);
  Dummy := WinEnableWindow(HApply, Ord(Not Applying));
  Dummy := WinEnableWindow(HRenewB, Ord((Not Applying) And UseDhcp And IfEnabled));
End;

Procedure ShowPage(P : LongInt);
Var K, I : LongInt;
Begin
  If (P < 0) Or (P >= NPages) Then Exit;
  ReadControls;
  Page := P;
  For K := 0 To NPages - 1 Do
    For I := 0 To PgN[K] - 1 Do Dummy := WinShowWindow(PgCtl[K, I], Ord(K = Page));
  If Page = 0 Then SyncNet;
  SyncMenu;
  If Page = 5 Then WkNow := True;
  Redraw;
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  MClr;
  MAddS('Configuration TCP/IP r'#138'gle la pile TCP/IP d''OS2-Zero (TCPIP32.DLL) : carte r'#130'seau lan0, ');
  MAddS('adresse, routage, noms et serveurs DNS, pilote, serveurs d'#130'marr'#130's avec le syst'#138'me.'#10#10);
  MAddS('Par d'#130'faut, lan0 obtient son adresse d''un serveur DHCP (box, routeur, VirtualBox, QEMU...). ');
  MAddS('Pour une adresse fixe : page R'#130'seau, Manuellement, puis l''adresse et le masque ; page Routage, ');
  MAddS('la passerelle ; page Noms d''h'#147'tes, les serveurs DNS.'#10#10);
  MAddS('Appliquer : les valeurs sont v'#130'rifi'#130'es, '#130'crites dans CONFIG.SYS (lignes SET IP_ADDRESS, ');
  MAddS('IP_NETMASK, IP_GATEWAY, IP_DNS, IP_DNS2, IP_DOMAIN, HOSTNAME, IP_INTERFACE, NETDRIVER, RUN=) et ');
  MAddS('mises en service tout de suite, sans red'#130'marrer (sauf le pilote et les serveurs).'#10#10);
  MAddS('Annuler : remet les valeurs en vigueur. Par d'#130'faut : valeurs par d'#130'faut de la page. ');
  MAddS('Onglets '#133' droite, fl'#138'ches ou Alt+Pg.suiv / Alt+Pg.pr'#130'c : changer de page. ');
  MAddS('F5 : actualiser l'''#130'tat. F3 : quitter.');
  Dummy := MShow('Configuration TCP/IP - Aide', MB_OK Or MB_INFORMATION);
End;

Procedure ShowPageHelp;
Begin
  MClr;
  Case Page Of
    0 :
      Begin
        MAddS('R'#130'seau : lan0 est la carte Ethernet, lo la boucle locale (127.0.0.1, toujours active).'#10#10);
        MAddS('Activer l''interface : d'#130'coch'#130', lan0 n''a plus d''adresse (SET IP_INTERFACE=OFF) ; ');
        MAddS('les programmes locaux gardent 127.0.0.1.'#10#10);
        MAddS('Automatiquement, par DHCP : adresse, masque, passerelle et DNS donn'#130's par le serveur DHCP du ');
        MAddS('r'#130'seau. Manuellement : adresse IP fixe (ex. 192.168.1.20) et masque de sous-r'#130'seau ');
        MAddS('(ex. 255.255.255.0, ou /24).');
      End;
    1 :
      Begin
        MAddS('Routage : la passerelle par d'#130'faut est le routeur qui relie le r'#130'seau local au reste ');
        MAddS('d''Internet ; elle doit '#136'tre dans le m'#136'me sous-r'#130'seau que l''adresse de l''ordinateur.'#10#10);
        MAddS('Avec le DHCP, laisser vide pour prendre celle du serveur DHCP ; une adresse ici la remplace.'#10#10);
        MAddS('La table montre les routes en vigueur dans TCPIP32.DLL.');
      End;
    2 :
      Begin
        MAddS('Noms d''h'#147'tes : nom de cet ordinateur (HOSTNAME, montr'#130' par IPCONFIG /ALL et r'#130'solu en ');
        MAddS('sa propre adresse), domaine local (ajout'#130' aux noms sans point : serveur -> serveur.domaine), ');
        MAddS('serveurs DNS principal et secondaire (le second est essay'#130' si le premier ne r'#130'pond pas).'#10#10);
        MAddS('Fichier HOSTS : noms locaux, lus avant le DNS (adresse, nom). Ajouter : remplir l''adresse et le ');
        MAddS('nom ; Supprimer : choisir une ligne de la liste.');
      End;
    3 :
      Begin
        MAddS('G'#130'n'#130'ral : pilote de la carte r'#130'seau (SET NETDRIVER). La d'#130'tection automatique essaie ');
        MAddS('E1000 (Intel PRO/1000 : VirtualBox, QEMU, VMware), PCNET (AMD PCnet), ENA (Amazon EC2 Nitro) puis ');
        MAddS('XENNET (Xen). NONE : pas de r'#130'seau. Le pilote est charg'#130' au d'#130'marrage : un changement ');
        MAddS('prend effet au prochain d'#130'marrage d''OS2-Zero.');
      End;
    4 :
      Begin
        MAddS('D'#130'marrage : serveurs lanc'#130's avec OS2-Zero par une ligne RUN= de CONFIG.SYS, comme le fait ');
        MAddS('l''option D'#130'marrer avec OS/2 de chaque serveur (Serveur Web, Serveur SSH, Serveur Bureau ');
        MAddS(#133' distance, Serveur DNS). Effet au prochain d'#130'marrage.');
      End;
  Else
    Begin
      MAddS(#144'tat : ce que la pile TCP/IP utilise en ce moment (mis '#133' jour chaque seconde). ');
      MAddS('Renouveler le bail : nouvelle demande au serveur DHCP (comme IPCONFIG /RENEW).');
    End;
  End;
  Dummy := MShow('Aide - ' + PageName(Page), MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS('Configuration TCP/IP pour OS2-Zero'#10#10);
  MAddS('Carnet des param'#138'tres de la pile TCP/IP (TCPIP32.DLL) : adresse fixe ou DHCP, routage, ');
  MAddS('noms d''h'#147'tes, DNS, fichier HOSTS, pilote de la carte, serveurs d'#130'marr'#130's avec le syst'#138'me.'#10#10);
  MAddS('Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := MShow('Informations sur le produit', MB_OK Or MB_INFORMATION);
End;

{ valeurs par defaut de la page courante }
Procedure PageDefaults;
Begin
  ReadControls;
  Case Page Of
    0 : If SelIf = 0 Then
        Begin
          IfEnabled := True; UseDhcp := True; EIp := ''; EMask := '';
        End;
    1 : EGw := '';
    2 : Begin
          EHost := 'OS2-0'; EDomain := ''; EDns1 := ''; EDns2 := '';
        End;
    3 : Drv := 0;
    4 : Begin
          AWeb := False; ASsh := False; ARdp := False; ADnsS := False;
        End;
  End;
  SyncAll;
  StatusMsg := 'Valeurs par d'#130'faut de la page ' + PageName(Page) + ' (Appliquer pour les garder).';
  Redraw;
End;

Procedure UndoAll;
Begin
  CopyFromOrig;
  SyncAll;
  StatusMsg := 'Valeurs en vigueur remises.';
  Redraw;
End;

Procedure StartRenew;
Begin
  If Applying Then Exit;
  Applying := True;
  SeenRen := WkRenDone;
  WkRenew := True;
  StatusMsg := 'Configuration de lan0 en cours (TCPIPRENEW)...';
  SyncMenu;
  Redraw;
End;

{ Appliquer : rend vrai si tout s'est bien passe }
Function ApplyAll : Boolean;
Var Err : String; Pg, R : LongInt; Net, CfgOk, HostsOk, DrvCh, AutoCh, HostsCh : Boolean; Cfg : String;
Begin
  ApplyAll := False;
  ReadControls;
  Err := Validate(Pg);
  If Err <> '' Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    If Pg <> Page Then ShowPage(Pg);
    Dummy := Ask(Err, 'Configuration TCP/IP', MB_OK Or MB_ERROR);
    Exit;
  End;
  Normalize;
  Net := NetChanged Or (EHost <> OHost);
  DrvCh := Drv <> ODrv;
  AutoCh := (AWeb <> OWeb) Or (ASsh <> OSsh) Or (ARdp <> ORdp) Or (ADnsS <> ODnsS);
  { 1. CONFIG.SYS }
  BuildKeys;
  Cfg := CfgSysPath;
  R := EditCfg(Cfg);
  CfgOk := R = 0;
  { 2. environnement du systeme }
  If UseDhcp Then SetEnvS('IP_ADDRESS', '') Else SetEnvS('IP_ADDRESS', EIp);
  If UseDhcp Then SetEnvS('IP_NETMASK', '') Else SetEnvS('IP_NETMASK', EMask);
  SetEnvS('IP_GATEWAY', EGw);
  SetEnvS('IP_DNS', EDns1);
  SetEnvS('IP_DNS2', EDns2);
  SetEnvS('IP_DOMAIN', EDomain);
  SetEnvS('HOSTNAME', EHost);
  If IfEnabled Then SetEnvS('IP_INTERFACE', '') Else SetEnvS('IP_INTERFACE', 'OFF');
  SetEnvS('NETDRIVER', DrvCode[Drv]);
  { 4. fichier HOSTS }
  HostsOk := True;
  HostsCh := HostsChanged;
  If HostsCh Then
  Begin
    HostsOk := SaveHostsTo(HostsPath);
    If (Not HostsOk) And (HostsPath <> 'D:\MPTN\ETC\HOSTS') Then
    Begin
      HostsPath := 'D:\MPTN\ETC\HOSTS';
      HostsOk := SaveHostsTo(HostsPath);
    End;
  End;
  CopyToOrig;
  SyncAll;
  { 3. nouvelle configuration de lan0 (Net : calcule avant CopyToOrig) }
  If Net Then StartRenew;
  MClr;
  If CfgOk Then MAddS('Les r'#130'glages sont enregistr'#130's dans ' + Cfg + '.'#10)
  Else If R = 1 Then MAddS(Cfg + ' est introuvable : les r'#130'glages valent pour cette session seulement.'#10)
  Else MAddS(Cfg + ' est en lecture seule (OS2-Zero d'#130'marr'#130' du CD-ROM ?) : les r'#130'glages valent pour ' +
             'cette session seulement.'#10);
  If Not HostsOk Then MAddS('Le fichier HOSTS n''a pas pu '#136'tre '#130'crit.'#10)
  Else If HostsCh Then MAddS('Fichier HOSTS enregistr'#130' : ' + HostsPath + '.'#10);
  If Net Then MAddS(#10'La nouvelle configuration de lan0 est mise en service (l'''#130'tat s''affiche dans la ' +
                    'barre du bas et '#133' la page '#144'tat).'#10);
  If DrvCh And (Drv = 0) Then MAddS(#10'Le pilote sera choisi automatiquement au prochain d'#130'marrage.'#10)
  Else If DrvCh Then MAddS(#10'Le pilote ' + DrvCode[Drv] + ' sera charg'#130' au prochain d'#130'marrage.'#10);
  If AutoCh And CfgOk Then
  Begin
    If AWeb Or ASsh Or ARdp Or ADnsS Then MAddS(#10'Les serveurs coch'#130's d'#130'marreront avec OS2-Zero (prochain d'#130'marrage).'#10)
    Else MAddS(#10'Aucun serveur ne d'#130'marrera plus avec OS2-Zero.'#10);
  End;
  Dummy := MShow('Configuration TCP/IP', MB_OK Or MB_INFORMATION);
  ApplyAll := True;
End;

{ fin de TCPIPRENEW (fil de travail) }
Procedure RenewFinished;
Begin
  Applying := False;
  If WkRenRes = 0 Then
  Begin
    If WInfo[5] <> 0 Then StatusMsg := 'lan0 : ' + IpStr(WInfo[1]) + ' obtenue par DHCP (serveur ' + IpStr(WInfo[12]) + ').'
    Else StatusMsg := 'lan0 : adresse fixe ' + IpStr(WInfo[1]) + '/' + IStr(PrefixOf(WInfo[2])) + ' en service.';
  End
  Else If (WInfo[14] And 1) <> 0 Then StatusMsg := 'lan0 d'#130'sactiv'#130'e (IP_INTERFACE=OFF).'
  Else If WkSt = 0 Then StatusMsg := 'Aucune carte r'#130'seau : rien '#133' configurer.'
  Else StatusMsg := 'lan0 n''a pas d''adresse : le serveur DHCP ne r'#130'pond pas.';
  SyncAll;
  SyncMenu;
  Redraw;
End;

Procedure TimerTick;
Begin
  If (WkRenDone <> SeenRen) And (WkGen <> SeenGen) And Applying And Not WkRenew Then
  Begin
    SeenRen := WkRenDone;
    SeenGen := WkGen;
    RenewFinished;
    Exit;
  End;
  If WkGen <> SeenGen Then
  Begin
    SeenGen := WkGen;
    If InModal Then Exit;
    If Page = 5 Then RedrawPageArea(PY1 + 30, 306)
    Else If Page = 0 Then
    Begin
      RedrawPageArea(254, 334);
      If UseDhcp And (SelIf = 0) Then SyncNet;
    End
    Else If Page = 1 Then RedrawPageArea(150, 334)
    Else If Page = 3 Then RedrawPageArea(226, 246);
    RedrawStatus;
  End;
End;

Procedure AddHost;
Var V : LongInt; Ip, Nm : String; K : LongInt;
Begin
  Ip := GetText(HHIp); Nm := GetText(HHName);
  If Not ParseIp4(Ip, V) Then
  Begin
    Dummy := Ask('Adresse "' + Ip + '" non valable (ex. 192.168.1.10).', 'Fichier HOSTS', MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not NameOk(Nm, True) Then
  Begin
    Dummy := Ask('Nom "' + Nm + '" non valable (lettres, chiffres, tirets et points).', 'Fichier HOSTS', MB_OK Or MB_ERROR);
    Exit;
  End;
  { meme nom : remplacer l'adresse }
  For K := 0 To NH - 1 Do
    If UpStr(HsName[K]) = UpStr(Nm) Then
    Begin
      HsIp[K] := IpStr(V);
      FillHostList;
      Redraw;
      Exit;
    End;
  If NH >= MaxHosts Then Exit;
  HsIp[NH] := IpStr(V); HsName[NH] := Nm;
  Inc(NH);
  FillHostList;
  SetText(HHIp, ''); SetText(HHName, '');
  StatusMsg := '';
  Redraw;
End;

Procedure DelHost;
Var K, I : LongInt;
Begin
  K := WinSendMsg(HHList, LM_QUERYSELECTION, -1, 0);
  If (K < 0) Or (K >= NH) Then
  Begin
    Dummy := Ask('Choisissez d''abord une ligne de la liste.', 'Fichier HOSTS', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  For I := K To NH - 2 Do
  Begin
    HsIp[I] := HsIp[I + 1]; HsName[I] := HsName[I + 1];
  End;
  Dec(NH);
  FillHostList;
  StatusMsg := '';
  Redraw;
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    ID_APPLY, cmApply : If Not Applying Then Dummy := Ord(ApplyAll);
    ID_UNDO, cmUndo : UndoAll;
    ID_DEFAULT, cmDefault : PageDefaults;
    ID_HELPB, cmPageHelp : ShowPageHelp;
    cmHelp : ShowHelp;
    cmAbout : ShowAbout;
    ID_RENEW, cmRenew :
      Begin
        ReadControls;
        If UseDhcp And IfEnabled Then StartRenew;
      End;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmNext : ShowPage(Page + 1);
    cmPrev : ShowPage(Page - 1);
    cmRefresh : WkNow := True;
    ID_HADD : AddHost;
    ID_HDEL : DelHost;
  Else
    If (Id >= cmPage0) And (Id < cmPage0 + NPages) Then ShowPage(Id - cmPage0);
  End;
End;

Procedure Control(Id, Code : LongInt);
Var K : LongInt;
Begin
  Case Id Of
    ID_IFLIST :
      If Code = LN_SELECT Then
      Begin
        K := WinSendMsg(HIfList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K <> SelIf) Then
        Begin
          ReadControls;
          SelIf := K;
          SyncNet;
          RedrawPageArea(254, 334);
        End;
      End;
    ID_ENABLE, ID_DHCP, ID_MANUAL :
      If (Code = BN_CLICKED) And (SelIf = 0) Then
      Begin
        If Id = ID_DHCP Then SetCheck(HManual, False);
        If Id = ID_MANUAL Then SetCheck(HDhcp, False);
        IfEnabled := IsChecked(HEnable);
        If (Id = ID_DHCP) And Not UseDhcp Then
        Begin
          { retour au DHCP : passerelle et DNS fixes gardes ou effaces }
          UseDhcp := True;
          EGw := GetText(HGw); EDns1 := GetText(HDns1); EDns2 := GetText(HDns2);
          If (EGw <> '') Or (EDns1 <> '') Or (EDns2 <> '') Then
            If Ask('Prendre aussi la passerelle et les serveurs DNS donn'#130's par le serveur DHCP ?'#10#10 +
                   'Oui : les champs Passerelle et DNS sont vid'#130's. Non : les adresses entr'#130'es restent ' +
                   'et remplacent celles du serveur DHCP.', 'Configuration TCP/IP', MB_YESNO Or MB_QUERY) = MBID_YES Then
            Begin
              EGw := ''; EDns1 := ''; EDns2 := '';
              SetText(HGw, ''); SetText(HDns1, ''); SetText(HDns2, '');
            End;
        End;
        If Id = ID_MANUAL Then
        Begin
          { passage au mode manuel : partir de l'adresse en service }
          If UseDhcp And (EIp = '') And (WkSt = 2) Then
          Begin
            EIp := IpStr(WInfo[1]); EMask := IpStr(WInfo[2]);
            If EGw = '' Then
            Begin
              If WInfo[3] <> 0 Then EGw := IpStr(WInfo[3]);
              SetText(HGw, EGw);
            End;
            If (EDns1 = '') And (WInfo[4] <> 0) Then
            Begin
              EDns1 := IpStr(WInfo[4]);
              SetText(HDns1, EDns1);
            End;
          End;
          UseDhcp := False;
        End;
        SyncNet;
        SyncMenu;
        StatusMsg := '';
        RedrawStatus;
      End;
    ID_HLIST :
      If Code = LN_SELECT Then
      Begin
        K := WinSendMsg(HHList, LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < NH) Then
        Begin
          SetText(HHIp, HsIp[K]); SetText(HHName, HsName[K]);
        End;
      End;
  Else
    If (Id >= ID_DRV0) And (Id < ID_DRV0 + NDrv) And (Code = BN_CLICKED) Then
    Begin
      { boutons radio dans la zone cliente : decocher les autres soi-meme }
      For K := 0 To NDrv - 1 Do
        If ID_DRV0 + K <> Id Then SetCheck(HDrv[K], False);
      Drv := Id - ID_DRV0;
      StatusMsg := '';
      RedrawStatus;
    End
    Else If ((Id = ID_WEB) Or (Id = ID_SSH) Or (Id = ID_RDP) Or (Id = ID_DNS)) And (Code = BN_CLICKED) Then
    Begin
      StatusMsg := '';
      RedrawStatus;
    End;
  End;
End;

{ clic dans la zone cliente : onglets et fleches }
Procedure Click(X, Y : LongInt);
Var K, Tx : LongInt;
Begin
  Y := CH - 1 - Y;
  For K := 0 To NPages - 1 Do
  Begin
    Tx := TX1 + K * 2;
    If (X >= Tx) And (X <= Tx + TW) And (Y >= TY0 + K * THt) And (Y < TY0 + (K + 1) * THt) Then
    Begin
      ShowPage(K);
      Exit;
    End;
  End;
  If (Y >= ArY) And (Y < ArY + ArS) Then
  Begin
    If (X >= ArX1) And (X < ArX1 + ArS) Then ShowPage(Page - 1)
    Else If (X >= ArX2) And (X < ArX2 + ArS) Then ShowPage(Page + 1);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin ShowHelp; Exit; End;
    If Vk = VK_F3 Then Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
    If Vk = VK_F5 Then Begin WkNow := True; Exit; End;
    If (Vk = VK_PAGEDOWN) And ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then Begin ShowPage(Page + 1); Exit; End;
    If (Vk = VK_PAGEUP) And ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then Begin ShowPage(Page - 1); Exit; End;
  End;
  KeyChar := False;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CONTROL : Control(Lo16(Mp1), Hi16(Mp1));
    WM_BUTTON1DOWN :
      Begin
        Click(Lo16(Mp1), Hi16(Mp1));
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        ReadControls;
        If AnyChanged And Not Applying Then
        Begin
          If Ask('Des modifications ne sont pas appliqu'#130'es. Les appliquer avant de quitter ?',
                 'Configuration TCP/IP', MB_YESNO Or MB_QUERY) = MBID_YES Then
            If Not ApplyAll Then Exit;
        End;
        WkRun := False;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST, sortie sur COM1)                                       }
{ ==================================================================== }

Procedure TCheck(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('OK   ' + S);
  End
  Else
  Begin
    Inc(TestFail);
    Log('ECHEC ' + S);
  End;
End;

{ fichier d'essai -> lignes (separees par |) }
Function FileLines(Path : String; Skip : LongInt) : String;
Var N, K : LongInt; S : String;
Begin
  S := '';
  N := ReadAll(Path);
  For K := Skip To N - 1 Do
    If CfgIn[K] = 10 Then S := S + '|'
    Else If CfgIn[K] <> 13 Then
      If Length(S) < 250 Then S := S + Chr(CfgIn[K]);
  FileLines := S;
End;

Procedure PutTestFile(Path, S : String);
Var K : LongInt;
Begin
  CfgOutN := 0;
  For K := 1 To Length(S) Do
    If S[K] = '|' Then
    Begin
      CfgOut[CfgOutN] := 13; CfgOut[CfgOutN + 1] := 10;
      CfgOutN := CfgOutN + 2;
    End
    Else
    Begin
      CfgOut[CfgOutN] := Ord(S[K]);
      Inc(CfgOutN);
    End;
  Dummy := Ord(WriteAll(Path, CfgOutN));
End;

Procedure ShowInfo(T : String);
Var K : LongInt;
Begin
  For K := 0 To 15 Do WInfo[K] := 0;
  WTxt[0] := 0;
  WInfo[10] := LongInt(@WTxt); WInfo[11] := 255;
  WkSt := TcpipInfo(LongInt(@WInfo));
  Log(T + ' etat ' + IStr(WkSt) + ' ' + ModeText + ' : ' + IpStr(WInfo[1]) + '/' + IpStr(WInfo[2]) + ' gw ' +
      IpStr(WInfo[3]) + ' dns ' + IpStr(WInfo[4]) + ' dns2 ' + IpStr(WInfo[13]) + ' dhcp ' + IStr(WInfo[5]));
End;

Procedure RunTests;
Var V, M, Pg : LongInt; S, Path : String;
Begin
  TestOk := 0; TestFail := 0;
  Log('TCPCFG /TEST : debut');
  { 1. adresses }
  TCheck(ParseIp4('192.168.1.20', V) And (V = $C0A80114), 'ParseIp4 192.168.1.20');
  TCheck(ParseIp4(' 10.0.2.15 ', V) And (IpStr(V) = '10.0.2.15'), 'ParseIp4 avec espaces, IpStr');
  TCheck(Not ParseIp4('256.1.1.1', V), 'refus 256.1.1.1');
  TCheck(Not ParseIp4('1.2.3', V), 'refus 1.2.3');
  TCheck(Not ParseIp4('1.2.3.4.5', V), 'refus 1.2.3.4.5');
  TCheck(Not ParseIp4('1..3.4', V), 'refus 1..3.4');
  TCheck(Not ParseIp4('a.b.c.d', V), 'refus a.b.c.d');
  TCheck(Not ParseIp4('', V), 'refus vide');
  TCheck(ParseMask('255.255.255.0', M) And (PrefixOf(M) = 24), 'masque 255.255.255.0 = /24');
  TCheck(ParseMask('/16', M) And (IpStr(M) = '255.255.0.0'), 'masque /16');
  TCheck(ParseMask('8', M) And (IpStr(M) = '255.0.0.0'), 'masque 8');
  TCheck(ParseMask('32', M) And (IpStr(M) = '255.255.255.255'), 'masque 32');
  TCheck(Not ParseMask('255.0.255.0', M), 'refus masque non contigu');
  TCheck(Not ParseMask('0.0.0.0', M), 'refus masque nul');
  TCheck(Not ParseMask('33', M), 'refus /33');
  TCheck(UnicastOk($0A00020F) And Not UnicastOk($7F000001) And Not UnicastOk($E0000001), 'UnicastOk');
  TCheck(NameOk('OS2-ZERO', False) And Not NameOk('-abc', False) And Not NameOk('a.b', False), 'NameOk sans point');
  TCheck(NameOk('maison.local', True) And Not NameOk('maison..local', True) And Not NameOk('a b', True),
         'NameOk avec points');
  { 2. verification des reglages }
  IfEnabled := True; UseDhcp := False; EIp := '10.0.2.20'; EMask := '/24'; EGw := '10.0.2.2';
  EDns1 := '10.0.2.3'; EDns2 := ''; EHost := 'OS2-0'; EDomain := ''; Drv := 0;
  AWeb := False; ASsh := False; ARdp := False;
  TCheck(Validate(Pg) = '', 'Validate adresse fixe correcte');
  EIp := '10.0.2.0'; S := Validate(Pg);
  TCheck((S <> '') And (Pg = 0), 'Validate refuse l''adresse du reseau : ' + Copy(S, 1, 40));
  EIp := '10.0.2.255'; S := Validate(Pg);
  TCheck((S <> '') And (Pg = 0), 'Validate refuse l''adresse de diffusion');
  EIp := '10.0.2.20'; EGw := '192.168.1.1'; S := Validate(Pg);
  TCheck((S <> '') And (Pg = 1), 'Validate refuse une passerelle hors du sous-reseau');
  EGw := '10.0.2.2'; EDns2 := '8.8.8.8'; EDns1 := ''; S := Validate(Pg);
  TCheck((S <> '') And (Pg = 2), 'Validate refuse DNS2 sans DNS1');
  EDns1 := '10.0.2.3'; EHost := 'mauvais nom'; S := Validate(Pg);
  TCheck((S <> '') And (Pg = 2), 'Validate refuse un nom d''hote avec espace');
  EHost := 'OS2-0';
  UseDhcp := True; EIp := ''; EMask := ''; EGw := '';
  TCheck(Validate(Pg) = '', 'Validate DHCP sans adresse');
  { 3. CONFIG.SYS d'essai }
  Path := 'D:\TCPTEST.SYS';
  PutTestFile(Path, 'REM essai|PROTSHELL=C:\PMSHELL.EXE|SET IP_ADDRESS=1.2.3.4|SET PATH=C:\;|set ip_dns = 9.9.9.9|' +
              'SET IP_ADDRESS=5.6.7.8|RUN=C:\SSHSRV.EXE /START /MIN|SET LANGUAGE=FR');
  UseDhcp := False; EIp := '10.0.2.20'; EMask := '255.255.255.0'; EGw := '10.0.2.2'; EDns1 := '10.0.2.3';
  EDns2 := '8.8.4.4'; EDomain := 'maison.local'; EHost := 'POSTE1'; IfEnabled := True; Drv := 1;
  AWeb := True; ASsh := False; ARdp := False;
  BuildKeys;
  TCheck(EditCfg(Path) = 0, 'EditCfg adresse fixe : ecriture');
  S := FileLines(Path, 0);
  Log('  -> ' + S);
  TCheck(Copy(S, 1, 183) = 'REM essai|PROTSHELL=C:\PMSHELL.EXE|SET IP_ADDRESS=10.0.2.20|SET PATH=C:\;|SET IP_DNS=10.0.2.3|' +
         'SET LANGUAGE=FR|SET IP_NETMASK=255.255.255.0|SET IP_GATEWAY=10.0.2.2|SET IP_DNS2=8.8.4.4|',
         'EditCfg : lignes remplacees a leur place, doubles retirees, RUN= SSHSRV retiree');
  S := FileLines(Path, 180);
  Log('  -> ...' + S);
  Pg := Length('SET IP_DOMAIN=maison.local|SET HOSTNAME=POSTE1|SET NETDRIVER=E1000|RUN=C:\WEBSRV.EXE /SERVICE|');
  TCheck(Copy(S, Length(S) - Pg + 1, Pg) = 'SET IP_DOMAIN=maison.local|SET HOSTNAME=POSTE1|SET NETDRIVER=E1000|' +
         'RUN=C:\WEBSRV.EXE /SERVICE|', 'EditCfg : nouvelles lignes ajoutees a la fin');
  ReadAutoStart(Path);
  TCheck(OWeb And Not OSsh And Not ORdp, 'ReadAutoStart lit RUN= WEBSRV');
  UseDhcp := True; EIp := ''; EMask := ''; EGw := ''; EDns1 := ''; EDns2 := ''; EDomain := ''; EHost := 'OS2-0';
  IfEnabled := False; Drv := 0; AWeb := False; ARdp := True;
  BuildKeys;
  TCheck(EditCfg(Path) = 0, 'EditCfg retour au DHCP : ecriture');
  S := FileLines(Path, 0);
  Log('  -> ' + S);
  TCheck(S = 'REM essai|PROTSHELL=C:\PMSHELL.EXE|SET PATH=C:\;|SET LANGUAGE=FR|SET IP_INTERFACE=OFF|' +
         'RUN=C:\RDPSRV.EXE /START /MIN|', 'EditCfg : lignes du reseau retirees, IP_INTERFACE=OFF, RUN= RDPSRV');
  TCheck(EditCfg('D:\ABSENT.SYS') = 1, 'EditCfg fichier absent : code 1');
  Dummy := DosDelete(Z(Path));
  { 4. fichier HOSTS d'essai }
  NH := 2;
  HsIp[0] := '10.0.2.2'; HsName[0] := 'routeur';
  HsIp[1] := '192.168.1.50'; HsName[1] := 'serveur.maison.local';
  TCheck(SaveHostsTo('D:\HOSTS.TST'), 'SaveHostsTo D:\HOSTS.TST');
  TCheck(LoadHostsFrom('D:\HOSTS.TST') And (ONH = 3) And (OHsName[1] = 'routeur') And (OHsIp[2] = '192.168.1.50'),
         'LoadHostsFrom relit 3 entrees (localhost compris)');
  Dummy := DosDelete(Z('D:\HOSTS.TST'));
  { 5. pile TCP/IP }
  ShowInfo('TCPIPINFO');
  TCheck(WkSt >= 0, 'TCPIPINFO repond');
  If TestNet Then
  Begin
    SetEnvS('IP_ADDRESS', '10.0.2.20'); SetEnvS('IP_NETMASK', '255.255.255.0'); SetEnvS('IP_GATEWAY', '10.0.2.2');
    SetEnvS('IP_DNS', '10.0.2.3'); SetEnvS('IP_DNS2', '10.0.2.4');
    TCheck(TcpipRenew = 0, 'TCPIPRENEW adresse fixe');
    ShowInfo('fixe');
    TCheck((WkSt = 2) And (IpStr(WInfo[1]) = '10.0.2.20') And (WInfo[5] = 0) And (IpStr(WInfo[13]) = '10.0.2.4'),
           'adresse fixe 10.0.2.20 en service, DNS2 10.0.2.4');
    SetEnvS('IP_INTERFACE', 'OFF');
    TCheck(TcpipRenew <> 0, 'TCPIPRENEW interface desactivee');
    ShowInfo('desactivee');
    TCheck((WkSt = 1) And ((WInfo[14] And 1) <> 0), 'interface desactivee (P[14] bit 0)');
    SetEnvS('IP_INTERFACE', '');
    SetEnvS('IP_ADDRESS', ''); SetEnvS('IP_NETMASK', ''); SetEnvS('IP_GATEWAY', ''); SetEnvS('IP_DNS', '');
    SetEnvS('IP_DNS2', '');
    TCheck(TcpipRenew = 0, 'TCPIPRENEW retour au DHCP');
    ShowInfo('DHCP');
    TCheck((WkSt = 2) And (WInfo[5] <> 0), 'adresse DHCP en service : ' + IpStr(WInfo[1]));
  End;
  Log('TCPCFG /TEST : ' + IStr(TestOk) + ' OK, ' + IStr(TestFail) + ' ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K, Sw, Sh, Fw, Fh, StartPage : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  TestMode := False; TestNet := False; StartPage := 0;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If S = '/TEST' Then TestMode := True
    Else If S = '/NET' Then TestNet := True
    Else If (Copy(S, 1, 6) = '/PAGE:') And (Length(S) = 7) And (S[7] >= '1') And (S[7] <= '6') Then
      StartPage := Ord(S[7]) - 49;
  End;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  Client := 0; MenuH := 0; Page := StartPage; SelIf := 0; InModal := False; Applying := False; StatusMsg := '';
  WkGen := 0; WkSt := 0; WkRenDone := 0; WkBusy := 0; SeenGen := 0; SeenRen := 0;
  For K := 0 To 15 Do WInfo[K] := 0;
  WTxt[0] := 0;
  For K := 0 To 3 Do WStat[K] := 0;
  LoadSettings;
  CopyFromOrig;
  { fil de travail : TCPIP32.DLL }
  WkRun := True; WkRenew := False; WkNow := True; WkTid := 0;
  Dummy := DosCreateThread(LongInt(@WkTid), LongInt(@Worker), 0, 0, 65536);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('TcpCfgMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TcpCfgMain'), Z2('Configuration TCP/IP'),
                              0, 0, 0, LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := (Sw - Fw) Div 2; Rc[1] := (Sh - Fh) Div 2;
  If Rc[0] < 0 Then Rc[0] := 0;
  If Rc[1] < 0 Then Rc[1] := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  CreateControls;
  PutZ(LongInt(@TxtBuf), 'lan0 - Ethernet');
  Dummy := WinSendMsg(HIfList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
  PutZ(LongInt(@TxtBuf), 'lo - boucle locale');
  Dummy := WinSendMsg(HIfList, LM_INSERTITEM, -1, LongInt(@TxtBuf));
  Dummy := WinSendMsg(HIfList, LM_SELECTITEM, 0, 1);
  SyncAll;
  ShowPage(StartPage);
  Dummy := WinStartTimer(Hab, Client, 1, 300);
  Dummy := WinSetFocus(HWND_DESKTOP, HApply);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  WkRun := False;
  Dummy := WinDestroyWindow(Frame);
END.
