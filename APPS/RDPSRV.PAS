{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: Serveur Bureau a distance (RDP, port 3389) d'OS/2-0 :
                le bureau d'OS/2-0 vu et commande depuis un client RDP
                (Connexion Bureau a distance de Windows, FreeRDP, Remmina,
                MSTSC d'OS/2-0), toujours chiffre (TLS) et authentifie
                (NLA : CredSSP et NTLMv2) avant toute ouverture de session.
}

Program RdpSrv;

{$R-,S-,I-}

{ Compilation : OS2PC RDPSRV.PAS RDPSRV.EXE

  Serveur Bureau a distance d'OS/2-0 (groupe Outils reseau du bureau).
  Tout le code est ici : TLS, CredSSP, NTLM, RDP et la fenetre de PM.

    RDPSRV                fenetre du serveur (menus deroulants d'OS/2) ;
    RDPSRV /START         la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS/2 ; le programme attend alors le bureau) ;
    RDPSRV /PORT:n        port d'ecoute (3389 par defaut), pour cette fois ;
    RDPSRV /ADDUSER:nom /PASSWORD:motdepasse
                          cree ou change un utilisateur (installation
                          automatisee) puis quitte ;
    RDPSRV /DELUSER:nom   supprime un utilisateur puis quitte ;
                          (nom avec espaces entre guillemets :
                          /ADDUSER:"Jean Tremblay", comme sous Windows) ;
    RDPSRV /SELFTEST      verifie MD4, MD5, HMAC-MD5, RC4, SHA-256, NTLMv2
                          et le codage RLE (resultat sur la sortie) ;
    RDPSRV /AUDIT         analyse de la securite (note sur 100, points
                          forts, points a surveiller, risques ; comme
                          Serveur -> Analyse de la securite) ;
    RDPSRV /?             aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est une tache du programme et s'arrete avec lui.

  Securite (le serveur peut servir en production) :
    - jamais de RDP en clair : seule la securite "hybride" est acceptee
      (PROTOCOL_HYBRID : TLS puis CredSSP) ; un client qui ne propose que
      la securite RDP d'origine (RC4 sans authentification du serveur) ou
      TLS sans NLA est refuse (HYBRID_REQUIRED_BY_SERVER) ;
    - TLS 1.3 (TLS_AES_128_GCM_SHA256) ou TLS 1.2
      (ECDHE-ECDSA-AES128-GCM-SHA256, extended master secret) avec
      echange de cles X25519 (confidentialite persistante) ; certificat
      ECDSA P-256 auto-signe cree au premier demarrage (empreintes SHA-1
      et SHA-256 affichees pour verification par le client) ;
    - authentification avant la session (NLA) : NTLMv2 seulement (pas de
      LM ni de NTLMv1), verification du MIC, liaison CredSSP a la cle
      publique du certificat (protection contre un intermediaire), nom
      et mot de passe des TSCredentials compares au compte ;
    - les mots de passe ne sont jamais enregistres : RDPSRV.USR garde le
      hachage NT (MD4, ce que NTLM exige, comme la base SAM de Windows) ;
    - verrouillage d'une adresse apres 5 echecs (5 minutes), une seconde
      d'attente apres chaque echec, delai de 30 s pour s'authentifier,
      deconnexion apres une inactivite reglable ;
    - toutes les longueurs recues sont verifiees avant usage ;
    - une seule session a la fois ; journal RDPSRV.LOG (connexions,
      echecs, deconnexions).

  RDP : X.224 (negociation), MCS et GCC (canaux), Client Info, licence
  (STATUS_VALID_CLIENT), Demand/Confirm Active, synchronisation ; ecran
  envoye en bitmaps de 16 bits (RLE entrelace de MS-RDPBCGR) par tuiles
  de 64 x 64 qui ont change, sur le chemin rapide (fast-path) ; clavier
  (codes de touches) et souris (position absolue, boutons, molette)
  rendus a OS/2-0 comme s'ils venaient du clavier et de la souris.
  Pointeur de la souris dessine par le client (demande 218) : sa forme
  part en Color Pointer Update (puis Cached Pointer Update) et il est
  retire de l'image envoyee (WINQUERYPTRSPRITE de PMWIN.DLL) ; il suit
  donc la souris du client sans attendre le reseau. ClientPointer=0 dans
  RDPSRV.CFG (case de Serveur -> Parametres) : pointeur dans l'image.
  Presse-papiers partage (demande 391) : canal virtuel statique
  "cliprdr" (MS-RDPECLIP) ; un texte copie chez le client devient le
  presse-papiers du systeme (KrnTaskCtl 140, page 850 : PM, Fenetre
  OS/2, plein ecran, bash), et un texte copie dans OS2-Zero est annonce
  au client (CF_UNICODETEXT) ; 32 Ko de texte au plus, pas d'images.
  Clipboard=0 dans RDPSRV.CFG (case de Serveur -> Parametres) : canal
  ignore.
  Corrige (demande 401, coller chez un client Windows) : les morceaux
  envoyes au client ne portent plus CHANNEL_FLAG_SHOW_PROTOCOL (aucun
  serveur ne le met : mstsc le demande pour cliprdr mais rejette alors
  le canal) ; capacites croisees avec celles du client, noms longs de
  formats (ou noms courts ASCII), texte annonce en CF_UNICODETEXT,
  CF_LOCALE, CF_TEXT et CF_OEMTEXT et servi dans les quatre, 4 octets
  de remplissage apres chaque PDU comme Windows et xrdp.
  Fichiers par le presse-papiers (demande 402) : Copier dans
  l'Explorateur d'OS2-Zero puis Coller chez le client (FileGroupDescriptorW,
  FILECONTENTS lus sur le disque par morceaux), et Copier chez le client
  puis Coller dans l'Explorateur (fichiers recus dans C:\RDPSRV\RECU, ou
  D:\RDPSRV\RECU sur le CD en direct, puis deplaces). Detail : section
  "Fichiers par le presse-papiers" plus bas.
  ClipboardFiles=0 : texte seulement.
  Lecteurs du client partages (demande 392) : canal virtuel statique
  "rdpdr" (MS-RDPEFS). Chaque lecteur que le client partage (case
  Lecteurs de Connexion Bureau a distance, /drive:nom,chemin de FreeRDP)
  devient une unite d'OS2-Zero (R: et suivantes, DriveLetter=), nommee
  comme le partage, le temps de la session : DosFSAttach vers le FSD
  RDPDR.IFS (DLL\RDPDR.PAS), dont les requetes passent par ce serveur
  (IRP CREATE, CLOSE, READ, WRITE, QUERY_INFORMATION, SET_INFORMATION,
  QUERY_VOLUME_INFORMATION, DIRECTORY_CONTROL). Ports, imprimantes et
  cartes a puce sont refuses. Drives=0 : canal ignore ;
  DrivesReadOnly=1 : lecture seule. Detail : section "Lecteurs du
  client partages" plus bas.

  Fichiers : C:\RDPSRV\RDPSRV.CFG (reglages), RDPSRV.USR (comptes),
  RDPSRV.PEM (certificat et cle), RDPSRV.LOG ; D:\RDPSRV si C: n'est pas
  accessible en ecriture (CD-ROM d'OS/2-0).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre : ecran d'essai, entrees ecrites sur la sortie). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 3389;
  TileSz = 64;
  MaxUsers = 32;
  MaxIpTrack = 32;
  PduCap = 70000;           { une PDU RDP (TPKT : 65535 au plus) }
  Crlf = #13#10;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TWords = Array[0..$1FFFFFFF] Of Word;
  PWords = ^TWords;

Var
  Dummy : LongInt;

{ ==================================================================== }
{ Couche du systeme : OS/2-0 (DOSCALLS, TCPIP32) ou Linux (essais)      }
{ ==================================================================== }

{$IFDEF OS2PC}
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KMonIo(Dev, Op, P : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnMonIo';
Function KSesCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{ lecteurs du client (demande 392) : unites attachees a RDPDR.IFS }
Function DosFSAttach(PDev, PFsd, PData, CbData, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PFail, CbFail, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(Hmod, Ordinal, PName, PAddr : LongInt) : LongInt; External 'DOSCALLS';
Function Sock_Init : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockBind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function SockListen(S, B : LongInt) : LongInt; External 'TCPIP32' Name 'listen';
Function SockAccept(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'accept';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockIoctl(S, C, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'ioctl';
Function SockSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function SockHostId : LongInt; External 'TCPIP32' Name 'gethostid';

Var
  ZBuf, ZBuf2 : Array[0..299] Of Byte;

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf[K - 1] := Ord(S[K]);
  ZBuf[Length(S)] := 0;
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf2[K - 1] := Ord(S[K]);
  ZBuf2[Length(S)] := 0;
  Z2 := LongInt(@ZBuf2);
End;

Function PeekB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekB := P^[0];
End;
{$ENDIF}

Function PTicks : LongInt;
{$IFDEF OS2PC}
Begin
  PTicks := KTicks;
End;
{$ELSE}
Var T : TTimeVal;
Begin
  fpGetTimeOfDay(@T, Nil);
  PTicks := LongInt((Int64(T.tv_sec) * 1000 + T.tv_usec Div 1000) And $7FFFFFFF);
End;
{$ENDIF}

Procedure PSleep(Ms : LongInt);
{$IFDEF OS2PC}
Begin
  Dummy := DosSleep(Ms);
End;
{$ELSE}
Var T : TTimeSpec;
Begin
  T.tv_sec := Ms Div 1000;
  T.tv_nsec := (Ms Mod 1000) * 1000000;
  fpNanoSleep(@T, Nil);
End;
{$ENDIF}

Function PEnv(Name : String) : String;
{$IFDEF OS2PC}
Var P, K : LongInt; S : String;
Begin
  P := 0; S := '';
  If DosScanEnv(Z(Name), LongInt(@P)) = 0 Then
  Begin
    K := 0;
    While (PeekB(P + K) <> 0) And (K < 255) Do
    Begin
      S := S + Chr(PeekB(P + K));
      Inc(K);
    End;
  End;
  PEnv := S;
End;
{$ELSE}
Begin
  PEnv := GetEnv(Name);
End;
{$ENDIF}

Procedure PNow(Var Y, Mo, D, H, Mi, S, Wd : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..11] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  H := B[0]; Mi := B[1]; S := B[2]; D := B[4]; Mo := B[5]; Y := B[6] + B[7] * 256; Wd := B[10];
End;
{$ELSE}
Var A, B, C, E : Word;
Begin
  GetDate(A, B, C, E);
  Y := A; Mo := B; D := C; Wd := E;
  GetTime(A, B, C, E);
  H := A; Mi := B; S := C;
End;
{$ENDIF}

{ --- fichiers --- }

Function POpenRead(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  H := 0; A := 0;
  POpenRead := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;
{$ELSE}
Var K : LongInt;
Begin
  For K := 1 To Length(Name) Do If Name[K] = '\' Then Name[K] := '/';
  H := fpOpen(Name, O_RDONLY);
  POpenRead := H >= 0;
End;
{$ENDIF}

Function POpenWrite(Name : String; Append : Boolean; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A, P : LongInt;
Begin
  H := 0; A := 0;
  If Append Then
  Begin
    If DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then
    Begin
      POpenWrite := False;
      Exit;
    End;
    P := 0;
    Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
    POpenWrite := True;
  End
  Else POpenWrite := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;
{$ELSE}
Var K : LongInt;
Begin
  For K := 1 To Length(Name) Do If Name[K] = '\' Then Name[K] := '/';
  If Append Then H := fpOpen(Name, O_WRONLY Or O_CREAT Or O_APPEND, 384)
  Else H := fpOpen(Name, O_WRONLY Or O_CREAT Or O_TRUNC, 384);
  POpenWrite := H >= 0;
End;
{$ENDIF}

Function PRead(H : LongInt; P : PBytes; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosRead(H, LongInt(P), N, LongInt(@A)) <> 0 Then PRead := -1 Else PRead := A;
End;
{$ELSE}
Begin
  PRead := fpRead(H, P^, N);
End;
{$ENDIF}

Function PWrite(H : LongInt; P : PBytes; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosWrite(H, LongInt(P), N, LongInt(@A)) <> 0 Then PWrite := -1 Else PWrite := A;
End;
{$ELSE}
Begin
  PWrite := fpWrite(H, P^, N);
End;
{$ENDIF}

Procedure PClose(H : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosClose(H);
  {$ELSE}
  fpClose(H);
  {$ENDIF}
End;

Function PIsDir(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  PIsDir := False;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then Exit;
  PIsDir := (B[20] And $10) <> 0;
End;
{$ELSE}
Var St : Stat; K : LongInt;
Begin
  For K := 1 To Length(Name) Do If Name[K] = '\' Then Name[K] := '/';
  PIsDir := (fpStat(Name, St) = 0) And fpS_ISDIR(St.st_mode);
End;
{$ENDIF}

Procedure PMkDir(Name : String);
{$IFDEF OS2PC}
Begin
  Dummy := DosCreateDir(Z(Name), 0);
End;
{$ELSE}
Var K : LongInt;
Begin
  For K := 1 To Length(Name) Do If Name[K] = '\' Then Name[K] := '/';
  fpMkDir(Name, 448);
End;
{$ENDIF}

Function PDelete(Name : String) : Boolean;
{$IFDEF OS2PC}
Begin
  PDelete := DosDelete(Z(Name)) = 0;
End;
{$ELSE}
Var K : LongInt;
Begin
  For K := 1 To Length(Name) Do If Name[K] = '\' Then Name[K] := '/';
  PDelete := fpUnlink(Name) = 0;
End;
{$ENDIF}

{ --- sockets --- }

Var
  MyIpAddr : LongInt;

Function PNetInit : Boolean;
Begin
  {$IFDEF OS2PC}
  PNetInit := Sock_Init = 0;
  { gethostid rend l'adresse dans l'ordre du reseau (premier octet en
    premier, comme le TCP/IP d'OS/2) : IpStr et les certificats veulent
    le premier octet dans les bits 24 a 31 }
  MyIpAddr := SockHostId;
  MyIpAddr := ((MyIpAddr And 255) Shl 24) Or (((MyIpAddr Shr 8) And 255) Shl 16) Or
              (((MyIpAddr Shr 16) And 255) Shl 8) Or ((MyIpAddr Shr 24) And 255);
  {$ELSE}
  PNetInit := True;
  MyIpAddr := $7F000001;
  {$ENDIF}
End;

{ socket d'ecoute sur Port (non bloquante) ; -1 : impossible }
Function PListen(Port : LongInt) : LongInt;
Var S, One : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K : LongInt;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  PListen := -1;
  {$IFDEF OS2PC}
  S := SockSocket(2, 1, 0);
  If S < 0 Then Exit;
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  If (SockBind(S, LongInt(@A), 16) <> 0) Or (SockListen(S, 4) <> 0) Then
  Begin
    Dummy := SockClose(S);
    Exit;
  End;
  One := 1;
  Dummy := SockIoctl(S, $8004667E, LongInt(@One), 4);
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Exit;
  One := 1;
  fpSetSockOpt(S, SOL_SOCKET, SO_REUSEADDR, @One, 4);
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET; A.sin_port := htons(Port); A.sin_addr.s_addr := 0;
  If (fpBind(S, @A, SizeOf(A)) <> 0) Or (fpListen(S, 4) <> 0) Then
  Begin
    fpClose(S);
    Exit;
  End;
  fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
  {$ENDIF}
  PListen := S;
End;

{ connexion en attente (non bloquante) ; -1 : aucune }
Function PAccept(L : LongInt; Var Ip : LongInt) : LongInt;
Var S, One, N : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte;
{$ELSE}
    A : TInetSockAddr; Len : TSockLen;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  N := 16;
  S := SockAccept(L, LongInt(@A), LongInt(@N));
  If S >= 0 Then
  Begin
    Ip := (A[4] Shl 24) Or (A[5] Shl 16) Or (A[6] Shl 8) Or A[7];
    One := 1;
    Dummy := SockIoctl(S, $8004667E, LongInt(@One), 4);
  End;
  {$ELSE}
  Len := SizeOf(A);
  S := fpAccept(L, @A, @Len);
  If S >= 0 Then
  Begin
    Ip := LongInt(ntohl(A.sin_addr.s_addr));
    fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
    One := 1;
    fpSetSockOpt(S, 6, 1, @One, 4);
  End;
  N := 0;
  {$ENDIF}
  PAccept := S;
End;

{ > 0 : octets ; 0 : fin de la connexion ; -1 : rien pour l'instant ;
  -2 : erreur }
Function PRecv(S : LongInt; P : PBytes; N : LongInt) : LongInt;
Var R : LongInt;
Begin
  {$IFDEF OS2PC}
  R := SockRecv(S, LongInt(P), N, 0);
  If R < 0 Then
  Begin
    If SockErrno = 10035 Then R := -1 Else R := -2;
  End;
  {$ELSE}
  R := fpRecv(S, P, N, 0);
  If R < 0 Then
  Begin
    If (SocketError = ESysEAGAIN) Or (SocketError = ESysEINTR) Then R := -1 Else R := -2;
  End;
  {$ENDIF}
  PRecv := R;
End;

{ >= 0 : octets partis ; -2 : erreur }
Function PSend(S : LongInt; P : PBytes; N : LongInt) : LongInt;
Var R : LongInt;
Begin
  {$IFDEF OS2PC}
  R := SockSend(S, LongInt(P), N, 0);
  If R < 0 Then
  Begin
    If SockErrno = 10035 Then R := 0 Else R := -2;
  End;
  {$ELSE}
  R := fpSend(S, P, N, MSG_NOSIGNAL);
  If R < 0 Then
  Begin
    If (SocketError = ESysEAGAIN) Or (SocketError = ESysEINTR) Then R := 0 Else R := -2;
  End;
  {$ENDIF}
  PSend := R;
End;

Procedure PSockClose(S : LongInt);
Begin
  If S < 0 Then Exit;
  {$IFDEF OS2PC}
  Dummy := SockClose(S);
  {$ELSE}
  fpShutdown(S, 2);
  fpClose(S);
  {$ENDIF}
End;

{ attendre qu'une socket soit lisible (Wr : inscriptible) ; Ms : delai ;
  rend Vrai si elle l'est }
Function PWait(S : LongInt; Wr : Boolean; Ms : LongInt) : Boolean;
Var M : Array[0..31] Of LongInt; K : LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt;
{$ELSE}
    Tv : TTimeVal;
{$ENDIF}
Begin
  PWait := False;
  If (S < 0) Or (S >= 1024) Then Exit;
  For K := 0 To 31 Do M[K] := 0;
  M[S Shr 5] := 1 Shl (S And 31);
  {$IFDEF OS2PC}
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  If Wr Then K := SockSelect(S + 1, 0, LongInt(@M), 0, LongInt(@Tv))
  Else K := SockSelect(S + 1, LongInt(@M), 0, 0, LongInt(@Tv));
  {$ELSE}
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  If Wr Then K := fpSelect(S + 1, Nil, @M, Nil, @Tv)
  Else K := fpSelect(S + 1, @M, Nil, Nil, @Tv);
  {$ENDIF}
  PWait := K > 0;
End;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Pad2(V : LongInt) : String;
Begin
  If V < 10 Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function SVal(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(Trim(S), V, E);
  If E <> 0 Then V := Def;
  SVal := V;
End;

Function IpStr(V : LongInt) : String;
Begin
  IpStr := IStr((V Shr 24) And 255) + '.' + IStr((V Shr 16) And 255) + '.' + IStr((V Shr 8) And 255) + '.' +
           IStr(V And 255);
End;

Function HexB(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  HexB := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexB(V Shr 24) + HexB(V Shr 16) + HexB(V Shr 8) + HexB(V);
End;

{ --- acces aux octets (petit-boutiste sauf mention) --- }

Function G16(P : PBytes; O : LongInt) : LongInt;
Begin
  G16 := P^[O] Or (P^[O + 1] Shl 8);
End;

Function G32(P : PBytes; O : LongInt) : LongInt;
Begin
  G32 := P^[O] Or (P^[O + 1] Shl 8) Or (P^[O + 2] Shl 16) Or (P^[O + 3] Shl 24);
End;

Function G16B(P : PBytes; O : LongInt) : LongInt;
Begin
  G16B := (P^[O] Shl 8) Or P^[O + 1];
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

Procedure S32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Procedure S16B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 8) And 255; P^[O + 1] := V And 255;
End;

Procedure Zero(P : PBytes; N : LongInt);
Begin
  If N > 0 Then FillChar(P^[0], N, 0);
End;

{ comparaison en temps constant }
Function SameBytes(A, B : PBytes; N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  D := 0;
  For K := 0 To N - 1 Do D := D Or (A^[K] Xor B^[K]);
  SameBytes := D = 0;
End;

{ --- dates --- }

Procedure UnixSplit(T : LongInt; Var Y, Mo, D, H, Mi, S, Wd : LongInt);
Var Days, Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  If T < 0 Then T := 0;
  Days := T Div 86400;
  T := T Mod 86400;
  H := T Div 3600; Mi := (T Div 60) Mod 60; S := T Mod 60;
  Wd := (Days + 4) Mod 7;
  Z_ := Days + 719468;
  Era := Z_ Div 146097;
  Doe := Z_ - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then Mo := Mp + 3 Else Mo := Mp - 9;
  If Mo <= 2 Then Inc(Y);
End;

Function UnixTime(Y, Mo, D, H, Mi, S : LongInt) : LongInt;
Var Days, A, Yy, M2 : LongInt;
Begin
  A := (14 - Mo) Div 12;
  Yy := Y + 4800 - A;
  M2 := Mo + 12 * A - 3;
  Days := D + (153 * M2 + 2) Div 5 + 365 * Yy + Yy Div 4 - Yy Div 100 + Yy Div 400 - 32045 - 2440588;
  UnixTime := Days * 86400 + H * 3600 + Mi * 60 + S;
End;

Function NowUnix : LongInt;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S, Wd);
  NowUnix := UnixTime(Y, Mo, D, H, Mi, S);
End;

Function NowStr : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S, Wd);
  NowStr := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

{ --- tampon d'octets qui grandit --- }
Type
  TBuf = Record
    P : PBytes;
    Len, Cap : LongInt;
  End;

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.Len := 0; B.Cap := 0;
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then
  Begin
    FillChar(B.P^[0], B.Cap, 0);
    FreeMem(B.P, B.Cap);
  End;
  B.P := Nil; B.Len := 0; B.Cap := 0;
End;

Function BufGrow(Var B : TBuf; Need : LongInt) : Boolean;
Var N : LongInt; Q : PBytes;
Begin
  BufGrow := True;
  If B.Len + Need <= B.Cap Then Exit;
  If (Need < 0) Or (B.Len + Need > 16777216) Then
  Begin
    BufGrow := False;
    Exit;
  End;
  N := B.Cap * 2;
  If N < 1024 Then N := 1024;
  While N < B.Len + Need Do N := N * 2;
  GetMem(Q, N);
  If Q = Nil Then
  Begin
    BufGrow := False;
    Exit;
  End;
  If B.Len > 0 Then Move(B.P^[0], Q^[0], B.Len);
  If B.P <> Nil Then
  Begin
    FillChar(B.P^[0], B.Cap, 0);
    FreeMem(B.P, B.Cap);
  End;
  B.P := Q; B.Cap := N;
End;

Procedure BufAdd(Var B : TBuf; Const S : String);
Begin
  If Length(S) = 0 Then Exit;
  If Not BufGrow(B, Length(S)) Then Exit;
  Move(S[1], B.P^[B.Len], Length(S));
  B.Len := B.Len + Length(S);
End;

Procedure BufAddB(Var B : TBuf; P : PBytes; N : LongInt);
Begin
  If N <= 0 Then Exit;
  If Not BufGrow(B, N) Then Exit;
  Move(P^[0], B.P^[B.Len], N);
  B.Len := B.Len + N;
End;

Procedure BufAddC(Var B : TBuf; V : LongInt);
Begin
  If Not BufGrow(B, 1) Then Exit;
  B.P^[B.Len] := V;
  Inc(B.Len);
End;

{ --- base64 --- }
Const
  B64 : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Procedure B64Enc(P : PBytes; N : LongInt; Var B : TBuf; LineLen : LongInt);
Var K, V, Col : LongInt;
Begin
  K := 0; Col := 0;
  While K < N Do
  Begin
    V := P^[K] Shl 16;
    If K + 1 < N Then V := V Or (P^[K + 1] Shl 8);
    If K + 2 < N Then V := V Or P^[K + 2];
    BufAddC(B, Ord(B64[((V Shr 18) And 63) + 1]));
    BufAddC(B, Ord(B64[((V Shr 12) And 63) + 1]));
    If K + 1 < N Then BufAddC(B, Ord(B64[((V Shr 6) And 63) + 1])) Else BufAddC(B, Ord('='));
    If K + 2 < N Then BufAddC(B, Ord(B64[(V And 63) + 1])) Else BufAddC(B, Ord('='));
    K := K + 3;
    Col := Col + 4;
    If (LineLen > 0) And (Col >= LineLen) And (K < N) Then
    Begin
      BufAddC(B, 10);
      Col := 0;
    End;
  End;
End;

Function B64Dec(Src : PBytes; N : LongInt; Dst : PBytes; Max : LongInt) : LongInt;
Var K, V, Bits, O, C, D : LongInt;
Begin
  V := 0; Bits := 0; O := 0;
  For K := 0 To N - 1 Do
  Begin
    C := Src^[K];
    If (C >= 65) And (C <= 90) Then D := C - 65
    Else If (C >= 97) And (C <= 122) Then D := C - 71
    Else If (C >= 48) And (C <= 57) Then D := C + 4
    Else If C = 43 Then D := 62
    Else If C = 47 Then D := 63
    Else D := -1;
    If D >= 0 Then
    Begin
      V := ((V Shl 6) Or D) And $FFFFFF;
      Bits := Bits + 6;
      If Bits >= 8 Then
      Begin
        Bits := Bits - 8;
        If O < Max Then Dst^[O] := (V Shr Bits) And 255;
        Inc(O);
      End;
    End;
  End;
  B64Dec := O;
End;

{ --- fichiers entiers --- }
Function ReadFileBuf(Name : String; Var B : TBuf; Max : LongInt) : Boolean;
Var H, N : LongInt;
Begin
  ReadFileBuf := False;
  BufInit(B);
  If Not POpenRead(Name, H) Then Exit;
  Repeat
    If Not BufGrow(B, 16384) Then Break;
    N := PRead(H, @B.P^[B.Len], 16384);
    If N > 0 Then B.Len := B.Len + N;
  Until (N <= 0) Or (B.Len >= Max);
  PClose(H);
  ReadFileBuf := True;
End;

Function WriteFileBuf(Name : String; P : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  WriteFileBuf := False;
  If Not POpenWrite(Name, False, H) Then Exit;
  WriteFileBuf := PWrite(H, P, N) = N;
  PClose(H);
End;

{ octets aleatoires (cles TLS, defi NTLM, numeros de serie) }
Var
  RndPool : Array[0..63] Of LongInt;
  RndCtr : LongInt;

Function PRdtsc : LongInt;
{$IFDEF OS2PC}
Var V : LongInt;
Begin
  asm
    db 0Fh, 31h
    mov V,eax
  end;
  PRdtsc := V;
End;
{$ELSE}
Var T : TTimeVal;
Begin
  fpGetTimeOfDay(@T, Nil);
  PRdtsc := LongInt(T.tv_usec * 7919 + T.tv_sec);
End;
{$ENDIF}

{ ==================================================================== }
{ Cryptographie : SHA-256, HMAC, HKDF, AES-128-GCM, X25519, P-256 et    }
{ ECDSA, certificats X.509 (repris du Serveur Web d'OS/2-0)             }
{ ==================================================================== }

Const
  ShK : Array[0..63] Of LongInt = (
    $428A2F98, $71374491, $B5C0FBCF, $E9B5DBA5, $3956C25B, $59F111F1, $923F82A4, $AB1C5ED5,
    $D807AA98, $12835B01, $243185BE, $550C7DC3, $72BE5D74, $80DEB1FE, $9BDC06A7, $C19BF174,
    $E49B69C1, $EFBE4786, $0FC19DC6, $240CA1CC, $2DE92C6F, $4A7484AA, $5CB0A9DC, $76F988DA,
    $983E5152, $A831C66D, $B00327C8, $BF597FC7, $C6E00BF3, $D5A79147, $06CA6351, $14292967,
    $27B70A85, $2E1B2138, $4D2C6DFC, $53380D13, $650A7354, $766A0ABB, $81C2C92E, $92722C85,
    $A2BFE8A1, $A81A664B, $C24B8B70, $C76C51A3, $D192E819, $D6990624, $F40E3585, $106AA070,
    $19A4C116, $1E376C08, $2748774C, $34B0BCB5, $391C0CB3, $4ED8AA4A, $5B9CCA4F, $682E6FF3,
    $748F82EE, $78A5636F, $84C87814, $8CC70208, $90BEFFFA, $A4506CEB, $BEF9A3F7, $C67178F2);
  ShIv : Array[0..7] Of LongInt = ($6A09E667, $BB67AE85, $3C6EF372, $A54FF53A, $510E527F, $9B05688C,
    $1F83D9AB, $5BE0CD19);
  SBox : Array[0..255] Of Byte = (
    $63, $7C, $77, $7B, $F2, $6B, $6F, $C5, $30, $01, $67, $2B, $FE, $D7, $AB, $76,
    $CA, $82, $C9, $7D, $FA, $59, $47, $F0, $AD, $D4, $A2, $AF, $9C, $A4, $72, $C0,
    $B7, $FD, $93, $26, $36, $3F, $F7, $CC, $34, $A5, $E5, $F1, $71, $D8, $31, $15,
    $04, $C7, $23, $C3, $18, $96, $05, $9A, $07, $12, $80, $E2, $EB, $27, $B2, $75,
    $09, $83, $2C, $1A, $1B, $6E, $5A, $A0, $52, $3B, $D6, $B3, $29, $E3, $2F, $84,
    $53, $D1, $00, $ED, $20, $FC, $B1, $5B, $6A, $CB, $BE, $39, $4A, $4C, $58, $CF,
    $D0, $EF, $AA, $FB, $43, $4D, $33, $85, $45, $F9, $02, $7F, $50, $3C, $9F, $A8,
    $51, $A3, $40, $8F, $92, $9D, $38, $F5, $BC, $B6, $DA, $21, $10, $FF, $F3, $D2,
    $CD, $0C, $13, $EC, $5F, $97, $44, $17, $C4, $A7, $7E, $3D, $64, $5D, $19, $73,
    $60, $81, $4F, $DC, $22, $2A, $90, $88, $46, $EE, $B8, $14, $DE, $5E, $0B, $DB,
    $E0, $32, $3A, $0A, $49, $06, $24, $5C, $C2, $D3, $AC, $62, $91, $95, $E4, $79,
    $E7, $C8, $37, $6D, $8D, $D5, $4E, $A9, $6C, $56, $F4, $EA, $65, $7A, $AE, $08,
    $BA, $78, $25, $2E, $1C, $A6, $B4, $C6, $E8, $DD, $74, $1F, $4B, $BD, $8B, $8A,
    $70, $3E, $B5, $66, $48, $03, $F6, $0E, $61, $35, $57, $B9, $86, $C1, $1D, $9E,
    $E1, $F8, $98, $11, $69, $D9, $8E, $94, $9B, $1E, $87, $E9, $CE, $55, $28, $DF,
    $8C, $A1, $89, $0D, $BF, $E6, $42, $68, $41, $99, $2D, $0F, $B0, $54, $BB, $16);

Type
  TSha = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TB32 = Array[0..31] Of Byte;
  TBlk = Array[0..15] Of Byte;
  TFe = Array[0..31] Of LongInt;
  TGx = Array[0..3] Of LongInt;
  TAes = Record
    Rk : Array[0..175] Of Byte;
    H : Array[0..3] Of LongInt;   { cle de GHASH }
    Iv : Array[0..11] Of Byte;
    Seq : LongInt;
  End;

Var
  Xt2 : Array[0..255] Of Byte;

{ decalage logique a droite (1 <= N <= 31) }
Function Sr(X, N : LongInt) : LongInt;
Begin
  Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));
End;

Function Ror(X, N : LongInt) : LongInt;
Begin
  Ror := Sr(X, N) Or (X Shl (32 - N));
End;

Procedure ShaInit(Var C : TSha);
Var I : LongInt;
Begin
  For I := 0 To 7 Do C.H[I] := ShIv[I];
  C.N := 0; C.T := 0;
End;

Procedure ShaBlock(Var C : TSha);
Var W : Array[0..63] Of LongInt;
    A, B, Cc, D, E, F, G, H, T1, T2, I, X : LongInt;
Begin
  For I := 0 To 15 Do
    W[I] := (C.B[I * 4] Shl 24) Or (C.B[I * 4 + 1] Shl 16) Or (C.B[I * 4 + 2] Shl 8) Or C.B[I * 4 + 3];
  For I := 16 To 63 Do
  Begin
    X := W[I - 15];
    T1 := Ror(X, 7) Xor Ror(X, 18) Xor Sr(X, 3);
    X := W[I - 2];
    T2 := Ror(X, 17) Xor Ror(X, 19) Xor Sr(X, 10);
    W[I] := W[I - 16] + T1 + W[I - 7] + T2;
  End;
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  E := C.H[4]; F := C.H[5]; G := C.H[6]; H := C.H[7];
  For I := 0 To 63 Do
  Begin
    T1 := H + (Ror(E, 6) Xor Ror(E, 11) Xor Ror(E, 25)) + ((E And F) Xor ((Not E) And G)) + ShK[I] + W[I];
    T2 := (Ror(A, 2) Xor Ror(A, 13) Xor Ror(A, 22)) + ((A And B) Xor (A And Cc) Xor (B And Cc));
    H := G; G := F; F := E; E := D + T1;
    D := Cc; Cc := B; B := A; A := T1 + T2;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
  C.H[4] := C.H[4] + E; C.H[5] := C.H[5] + F; C.H[6] := C.H[6] + G; C.H[7] := C.H[7] + H;
End;

Procedure ShaUpd(Var C : TSha; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K];
    Inc(C.N);
    If C.N = 64 Then
    Begin
      ShaBlock(C);
      C.N := 0;
    End;
  End;
  C.T := C.T + N;
End;

Procedure ShaStr(Var C : TSha; S : String);
Begin
  If Length(S) > 0 Then ShaUpd(C, @S[1], Length(S));
End;

Procedure ShaFinal(Var C0 : TSha; Var Out_ : TB32);
Var C : TSha; L, I, V : LongInt; Pd : Array[0..71] Of Byte;
Begin
  C := C0;
  L := C.T;
  I := 0;
  Pd[0] := $80;
  I := 1;
  While ((C.N + I) Mod 64) <> 56 Do
  Begin
    Pd[I] := 0;
    Inc(I);
  End;
  Pd[I] := 0; Pd[I + 1] := 0; Pd[I + 2] := 0; Pd[I + 3] := Sr(L, 29);
  V := L Shl 3;
  Pd[I + 4] := Sr(V, 24); Pd[I + 5] := Sr(V, 16) And 255; Pd[I + 6] := Sr(V, 8) And 255; Pd[I + 7] := V And 255;
  ShaUpd(C, @Pd, I + 8);
  For I := 0 To 7 Do
  Begin
    V := C.H[I];
    Out_[I * 4] := Sr(V, 24); Out_[I * 4 + 1] := Sr(V, 16) And 255;
    Out_[I * 4 + 2] := Sr(V, 8) And 255; Out_[I * 4 + 3] := V And 255;
  End;
End;

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha;
Begin
  ShaInit(C);
  ShaUpd(C, P, N);
  ShaFinal(C, Out_);
End;

Procedure Hmac(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; Var Out_ : TB32);
Var Kb : Array[0..63] Of Byte; I : LongInt; C : TSha; Inner : TB32;
Begin
  For I := 0 To 63 Do Kb[I] := 0;
  If KN > 64 Then
  Begin
    Sha256(K, KN, Inner);
    For I := 0 To 31 Do Kb[I] := Inner[I];
  End
  Else
    For I := 0 To KN - 1 Do Kb[I] := K^[I];
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36;
  ShaInit(C);
  ShaUpd(C, @Kb, 64);
  ShaUpd(C, M, MN);
  ShaFinal(C, Inner);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;
  ShaInit(C);
  ShaUpd(C, @Kb, 64);
  ShaUpd(C, @Inner, 32);
  ShaFinal(C, Out_);
End;

{ HKDF-Expand-Label(Secret, Label, Context, L) ; L <= 32 }
Procedure ExpandLabel(Var Sec : TB32; Lbl : String; Ctx : PBytes; CtxN, L : LongInt; Out_ : PBytes);
Var Info : Array[0..127] Of Byte; N, I : LongInt; S : String; T : TB32;
Begin
  S := 'tls13 ' + Lbl;
  Info[0] := L Shr 8; Info[1] := L And 255;
  Info[2] := Length(S);
  For I := 1 To Length(S) Do Info[2 + I] := Ord(S[I]);
  N := 3 + Length(S);
  Info[N] := CtxN; Inc(N);
  For I := 0 To CtxN - 1 Do Info[N + I] := Ctx^[I];
  N := N + CtxN;
  Info[N] := 1; Inc(N);
  Hmac(@Sec, 32, @Info, N, T);
  For I := 0 To L - 1 Do Out_^[I] := T[I];
End;

{ --- AES-128 (chiffrement seulement : mode compteur de GCM) --- }

Procedure AesInitTables;
Var I, V : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    V := I Shl 1;
    If V > 255 Then V := (V Xor $1B) And 255;
    Xt2[I] := V;
  End;
End;

Procedure AesEnc(Var A : TAes; Var S : TBlk);
Var T : TBlk; R, C, A0, A1, A2, A3, I : LongInt;
Begin
  For I := 0 To 15 Do S[I] := S[I] Xor A.Rk[I];
  For R := 1 To 10 Do
  Begin
    For C := 0 To 3 Do
    Begin
      T[C * 4] := SBox[S[C * 4]];
      T[C * 4 + 1] := SBox[S[((C + 1) And 3) * 4 + 1]];
      T[C * 4 + 2] := SBox[S[((C + 2) And 3) * 4 + 2]];
      T[C * 4 + 3] := SBox[S[((C + 3) And 3) * 4 + 3]];
    End;
    If R < 10 Then
    Begin
      For C := 0 To 3 Do
      Begin
        A0 := T[C * 4]; A1 := T[C * 4 + 1]; A2 := T[C * 4 + 2]; A3 := T[C * 4 + 3];
        S[C * 4] := Xt2[A0] Xor Xt2[A1] Xor A1 Xor A2 Xor A3;
        S[C * 4 + 1] := A0 Xor Xt2[A1] Xor Xt2[A2] Xor A2 Xor A3;
        S[C * 4 + 2] := A0 Xor A1 Xor Xt2[A2] Xor Xt2[A3] Xor A3;
        S[C * 4 + 3] := Xt2[A0] Xor A0 Xor A1 Xor A2 Xor Xt2[A3];
      End;
    End
    Else
      For I := 0 To 15 Do S[I] := T[I];
    For I := 0 To 15 Do S[I] := S[I] Xor A.Rk[R * 16 + I];
  End;
End;

{ cle (16 octets) et vecteur (12 octets) d'un sens de la connexion }
Procedure GcmInit(Var A : TAes; Key, Iv : PBytes);
Var I, J : LongInt; T : Array[0..3] Of Byte; Rc, X : LongInt; B : TBlk;
Begin
  For I := 0 To 15 Do A.Rk[I] := Key^[I];
  Rc := 1;
  I := 16;
  While I < 176 Do
  Begin
    For J := 0 To 3 Do T[J] := A.Rk[I - 4 + J];
    If (I Mod 16) = 0 Then
    Begin
      X := T[0];
      T[0] := SBox[T[1]] Xor Rc; T[1] := SBox[T[2]]; T[2] := SBox[T[3]]; T[3] := SBox[X];
      Rc := Xt2[Rc];
    End;
    For J := 0 To 3 Do A.Rk[I + J] := A.Rk[I - 16 + J] Xor T[J];
    I := I + 4;
  End;
  For I := 0 To 15 Do B[I] := 0;
  AesEnc(A, B);
  For I := 0 To 3 Do A.H[I] := (B[I * 4] Shl 24) Or (B[I * 4 + 1] Shl 16) Or (B[I * 4 + 2] Shl 8) Or B[I * 4 + 3];
  For I := 0 To 11 Do A.Iv[I] := Iv^[I];
  A.Seq := 0;
End;

Procedure GfMul(Var A : TAes; Var GX : TGx);
Var Z0, Z1, Z2, Z3, V0, V1, V2, V3, W, I, J, L : LongInt;
Begin
  Z0 := 0; Z1 := 0; Z2 := 0; Z3 := 0;
  V0 := A.H[0]; V1 := A.H[1]; V2 := A.H[2]; V3 := A.H[3];
  For I := 0 To 3 Do
  Begin
    W := GX[I];
    For J := 31 DownTo 0 Do
    Begin
      If ((W Shr J) And 1) <> 0 Then
      Begin
        Z0 := Z0 Xor V0; Z1 := Z1 Xor V1; Z2 := Z2 Xor V2; Z3 := Z3 Xor V3;
      End;
      L := V3 And 1;
      V3 := Sr(V3, 1) Or (V2 Shl 31);
      V2 := Sr(V2, 1) Or (V1 Shl 31);
      V1 := Sr(V1, 1) Or (V0 Shl 31);
      V0 := Sr(V0, 1);
      If L <> 0 Then V0 := V0 Xor LongInt($E1000000);
    End;
  End;
  GX[0] := Z0; GX[1] := Z1; GX[2] := Z2; GX[3] := Z3;
End;

Procedure GhashBlk(Var A : TAes; Var GX : TGx; P : PBytes; N : LongInt);
Var B : TBlk; I : LongInt;
Begin
  For I := 0 To 15 Do
    If I < N Then B[I] := P^[I] Else B[I] := 0;
  For I := 0 To 3 Do
    GX[I] := GX[I] Xor ((B[I * 4] Shl 24) Or (B[I * 4 + 1] Shl 16) Or (B[I * 4 + 2] Shl 8) Or B[I * 4 + 3]);
  GfMul(A, GX);
End;

{ chiffrer (Dec faux) ou dechiffrer N octets de Src vers Dst (Src = Dst
  permis) ; nombre a usage unique : Iv xor numero de sequence ; Tag :
  etiquette ecrite (chiffrement) ou verifiee (dechiffrement) }
Function GcmRun(Var A : TAes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt; Dst, Tag : PBytes;
                Dec : Boolean) : Boolean;
Var Ctr, E, Nonce : TBlk; K, I, M, C : LongInt; GX : TGx;
Begin
  For I := 0 To 11 Do Nonce[I] := A.Iv[I];
  Nonce[8] := Nonce[8] Xor (Sr(A.Seq, 24) And 255); Nonce[9] := Nonce[9] Xor (Sr(A.Seq, 16) And 255);
  Nonce[10] := Nonce[10] Xor (Sr(A.Seq, 8) And 255); Nonce[11] := Nonce[11] Xor (A.Seq And 255);
  GX[0] := 0; GX[1] := 0; GX[2] := 0; GX[3] := 0;
  K := 0;
  While K < AadN Do
  Begin
    M := AadN - K;
    If M > 16 Then M := 16;
    GhashBlk(A, GX, @Aad^[K], M);
    K := K + 16;
  End;
  C := 2;
  K := 0;
  While K < N Do
  Begin
    M := N - K;
    If M > 16 Then M := 16;
    If Dec Then GhashBlk(A, GX, @Src^[K], M);
    For I := 0 To 11 Do Ctr[I] := Nonce[I];
    Ctr[12] := Sr(C, 24); Ctr[13] := Sr(C, 16) And 255; Ctr[14] := Sr(C, 8) And 255; Ctr[15] := C And 255;
    AesEnc(A, Ctr);
    For I := 0 To M - 1 Do Dst^[K + I] := Src^[K + I] Xor Ctr[I];
    If Not Dec Then GhashBlk(A, GX, @Dst^[K], M);
    Inc(C);
    K := K + 16;
  End;
  GX[0] := GX[0] Xor Sr(AadN, 29); GX[1] := GX[1] Xor (AadN Shl 3);
  GX[2] := GX[2] Xor Sr(N, 29); GX[3] := GX[3] Xor (N Shl 3);
  GfMul(A, GX);
  For I := 0 To 11 Do E[I] := Nonce[I];
  E[12] := 0; E[13] := 0; E[14] := 0; E[15] := 1;
  AesEnc(A, E);
  For I := 0 To 3 Do
  Begin
    E[I * 4] := E[I * 4] Xor (Sr(GX[I], 24) And 255);
    E[I * 4 + 1] := E[I * 4 + 1] Xor (Sr(GX[I], 16) And 255);
    E[I * 4 + 2] := E[I * 4 + 2] Xor (Sr(GX[I], 8) And 255);
    E[I * 4 + 3] := E[I * 4 + 3] Xor (GX[I] And 255);
  End;
  Inc(A.Seq);
  GcmRun := True;
  If Dec Then
  Begin
    M := 0;
    For I := 0 To 15 Do M := M Or (E[I] Xor Tag^[I]);
    GcmRun := M = 0;
  End
  Else
    For I := 0 To 15 Do Tag^[I] := E[I];
End;

{ --- X25519 (base 2^8, 32 chiffres) --- }

Procedure FeAdd(Var O : TFe; Var A, B : TFe);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 30 Do
  Begin
    U := U + A[J] + B[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  O[31] := U + A[31] + B[31];
End;

Procedure FeSub(Var O : TFe; Var A, B : TFe);
Var J, U : LongInt;
Begin
  U := 218;
  For J := 0 To 30 Do
  Begin
    U := U + A[J] + 65280 - B[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  O[31] := U + A[31] - B[31];
End;

Procedure FeSqueeze(Var A : TFe);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 30 Do
  Begin
    U := U + A[J];
    A[J] := U And 255;
    U := Sr(U, 8);
  End;
  U := U + A[31];
  A[31] := U And 127;
  U := 19 * Sr(U, 7);
  For J := 0 To 30 Do
  Begin
    U := U + A[J];
    A[J] := U And 255;
    U := Sr(U, 8);
  End;
  A[31] := A[31] + U;
End;

Procedure FeFreeze(Var A : TFe);
Var Orig, M : TFe; J, Neg : LongInt;
Begin
  For J := 0 To 31 Do
  Begin
    Orig[J] := A[J]; M[J] := 0;
  End;
  M[0] := 19; M[31] := 128;
  FeAdd(A, Orig, M);
  Neg := Sr(A[31], 7) And 1;
  If Neg <> 0 Then
    For J := 0 To 31 Do A[J] := Orig[J];
End;

Procedure FeMul(Var O : TFe; Var A, B : TFe);
Var T : TFe; I, J, U : LongInt;
Begin
  For I := 0 To 31 Do
  Begin
    U := 0;
    For J := 0 To I Do U := U + A[J] * B[I - J];
    For J := I + 1 To 31 Do U := U + 38 * A[J] * B[I + 32 - J];
    T[I] := U;
  End;
  FeSqueeze(T);
  For I := 0 To 31 Do O[I] := T[I];
End;

Procedure FeMul121665(Var O : TFe; Var A : TFe);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 30 Do
  Begin
    U := U + 121665 * A[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  U := U + 121665 * A[31];
  O[31] := U And 127;
  U := 19 * Sr(U, 7);
  For J := 0 To 30 Do
  Begin
    U := U + O[J];
    O[J] := U And 255;
    U := Sr(U, 8);
  End;
  O[31] := O[31] + U;
End;

Procedure FeInv(Var O : TFe; Var Z : TFe);
Var Z2, Z9, Z11, Z50, Z100, Z200, Z250, T0, T1 : TFe; I : LongInt;
Begin
  FeMul(Z2, Z, Z);
  FeMul(T1, Z2, Z2);
  FeMul(T0, T1, T1);
  FeMul(Z9, T0, Z);
  FeMul(Z11, Z9, Z2);
  FeMul(T0, Z11, Z11);
  FeMul(Z50, T0, Z9);
  T0 := Z50;
  For I := 1 To 5 Do FeMul(T0, T0, T0);
  FeMul(Z100, T0, Z50);
  T0 := Z100;
  For I := 1 To 10 Do FeMul(T0, T0, T0);
  FeMul(Z200, T0, Z100);
  T0 := Z200;
  For I := 1 To 20 Do FeMul(T0, T0, T0);
  FeMul(T1, T0, Z200);
  For I := 1 To 10 Do FeMul(T1, T1, T1);
  FeMul(Z250, T1, Z100);
  T0 := Z250;
  For I := 1 To 50 Do FeMul(T0, T0, T0);
  FeMul(Z200, T0, Z250);
  T0 := Z200;
  For I := 1 To 100 Do FeMul(T0, T0, T0);
  FeMul(T1, T0, Z200);
  For I := 1 To 50 Do FeMul(T1, T1, T1);
  FeMul(T0, T1, Z250);
  For I := 1 To 5 Do FeMul(T0, T0, T0);
  FeMul(O, T0, Z11);
End;

Procedure X25519(Var Q : TB32; Var N : TB32; Var P : TB32);
Var E : TB32;
    U, Xm, Zm, Xm1, Zm1, Xb, Zb, Xb1, Zb1, A0x, A0z, A1x, A1z, B0x, B0z, B1x, B1z,
    C1x, C1z, R, S, T, Uu, Xn, Zn, Xn1, Zn1 : TFe;
    J, Pos_, Bit : LongInt;
Begin
  E := N;
  E[0] := E[0] And 248;
  E[31] := (E[31] And 127) Or 64;
  For J := 0 To 31 Do
  Begin
    U[J] := P[J];
    Xm1[J] := U[J]; Zm1[J] := 0; Xm[J] := 0; Zm[J] := 0;
  End;
  U[31] := U[31] And 127; Xm1[31] := U[31];
  Zm1[0] := 1; Xm[0] := 1;
  For Pos_ := 254 DownTo 0 Do
  Begin
    Bit := (E[Pos_ Div 8] Shr (Pos_ And 7)) And 1;
    If Bit = 0 Then
    Begin
      Xb := Xm; Zb := Zm; Xb1 := Xm1; Zb1 := Zm1;
    End
    Else
    Begin
      Xb := Xm1; Zb := Zm1; Xb1 := Xm; Zb1 := Zm;
    End;
    FeAdd(A0x, Xb, Zb);
    FeSub(A0z, Xb, Zb);
    FeAdd(A1x, Xb1, Zb1);
    FeSub(A1z, Xb1, Zb1);
    FeMul(B0x, A0x, A0x);
    FeMul(B0z, A0z, A0z);
    FeMul(B1x, A1x, A0z);
    FeMul(B1z, A1z, A0x);
    FeAdd(C1x, B1x, B1z);
    FeSub(C1z, B1x, B1z);
    FeMul(R, C1z, C1z);
    FeSub(S, B0x, B0z);
    FeMul121665(T, S);
    FeAdd(Uu, T, B0x);
    FeMul(Xn, B0x, B0z);
    FeMul(Zn, S, Uu);
    FeMul(Xn1, C1x, C1x);
    FeMul(Zn1, R, U);
    If Bit = 0 Then
    Begin
      Xm := Xn; Zm := Zn; Xm1 := Xn1; Zm1 := Zn1;
    End
    Else
    Begin
      Xm := Xn1; Zm := Zn1; Xm1 := Xn; Zm1 := Zn;
    End;
  End;
  FeInv(T, Zm);
  FeMul(R, Xm, T);
  FeFreeze(R);
  For J := 0 To 31 Do Q[J] := R[J];
End;

{ --- aleatoire : SHA-256 d'un reservoir brasse avec le compteur de
  cycles, l'heure et les evenements du reseau --- }
Procedure RandFill(P : PBytes; N : LongInt);
Var C : TSha; T : TB32; K, I, V : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    ShaInit(C);
    ShaUpd(C, @RndPool, SizeOf(RndPool));
    Inc(RndCtr);
    V := PRdtsc; ShaUpd(C, @V, 4);
    V := PTicks; ShaUpd(C, @V, 4);
    ShaUpd(C, @RndCtr, 4);
    ShaFinal(C, T);
    For I := 0 To 7 Do RndPool[(RndCtr + I) And 63] := RndPool[(RndCtr + I) And 63] Xor
      ((T[I * 4] Shl 24) Or (T[I * 4 + 1] Shl 16) Or (T[I * 4 + 2] Shl 8) Or T[I * 4 + 3]);
    T[0] := T[0] Xor $5A;
    Sha256(@T, 32, T);
    For I := 0 To 31 Do
      If K + I < N Then P^[K + I] := T[I];
    K := K + 32;
  End;
End;

Procedure RandStir(V : LongInt);
Begin
  Inc(RndCtr);
  RndPool[RndCtr And 63] := RndPool[RndCtr And 63] Xor V Xor PRdtsc;
End;

{ ==================================================================== }
{ P-256 : nombres de 270 bits en 18 chiffres de 15 bits (produits sur   }
{ 30 bits : pas de debordement des entiers de 32 bits), multiplication   }
{ de Montgomery generale (modules p et n)                                }
{ ==================================================================== }

Const
  NL = 18;
  LM = $7FFF;

Type
  TBig = Array[0..NL - 1] Of LongInt;
  TMod = Record
    M, R2, One : TBig;
    MInv : LongInt;
  End;
  TPt = Record
    X, Y, Z : TBig;     { jacobiennes, domaine de Montgomery ; Z = 0 : infini }
  End;

Var
  ModP, ModN : TMod;
  GxM, GyM : TBig;      { point de base (Montgomery) }
  BM : TBig;            { coefficient b (Montgomery) }
  EccReady : Boolean;

Procedure BigZero(Var A : TBig);
Var I : LongInt;
Begin
  For I := 0 To NL - 1 Do A[I] := 0;
End;

Function BigIsZero(Var A : TBig) : Boolean;
Var I, V : LongInt;
Begin
  V := 0;
  For I := 0 To NL - 1 Do V := V Or A[I];
  BigIsZero := V = 0;
End;

{ -1, 0, 1 }
Function BigCmp(Var A, B : TBig) : LongInt;
Var I : LongInt;
Begin
  BigCmp := 0;
  For I := NL - 1 DownTo 0 Do
    If A[I] <> B[I] Then
    Begin
      If A[I] > B[I] Then BigCmp := 1 Else BigCmp := -1;
      Exit;
    End;
End;

{ A := A - B (A >= B) }
Procedure BigSubIn(Var A, B : TBig);
Var I, C, V : LongInt;
Begin
  C := 0;
  For I := 0 To NL - 1 Do
  Begin
    V := A[I] - B[I] - C;
    If V < 0 Then
    Begin
      V := V + 32768; C := 1;
    End
    Else C := 0;
    A[I] := V;
  End;
End;

{ 32 octets gros-boutistes -> nombre }
Procedure BigFromBytes(Var A : TBig; P : PBytes);
Var I, Bit, B : LongInt;
Begin
  BigZero(A);
  For I := 0 To 255 Do
  Begin
    B := (P^[31 - (I Div 8)] Shr (I And 7)) And 1;
    If B <> 0 Then A[I Div 15] := A[I Div 15] Or (1 Shl (I Mod 15));
  End;
  Bit := 0;
End;

Procedure BigToBytes(Var A : TBig; P : PBytes);
Var I : LongInt;
Begin
  For I := 0 To 31 Do P^[I] := 0;
  For I := 0 To 255 Do
    If ((A[I Div 15] Shr (I Mod 15)) And 1) <> 0 Then
      P^[31 - (I Div 8)] := P^[31 - (I Div 8)] Or (1 Shl (I And 7));
End;

Procedure ModAdd(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var I, C, V : LongInt;
Begin
  C := 0;
  For I := 0 To NL - 1 Do
  Begin
    V := A[I] + B[I] + C;
    R[I] := V And LM;
    C := V Shr 15;
  End;
  If BigCmp(R, Md.M) >= 0 Then BigSubIn(R, Md.M);
End;

Procedure ModSub(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var I, C, V : LongInt; Neg : Boolean;
Begin
  C := 0;
  For I := 0 To NL - 1 Do
  Begin
    V := A[I] - B[I] - C;
    If V < 0 Then
    Begin
      V := V + 32768; C := 1;
    End
    Else C := 0;
    R[I] := V;
  End;
  Neg := C <> 0;
  If Neg Then
  Begin
    C := 0;
    For I := 0 To NL - 1 Do
    Begin
      V := R[I] + Md.M[I] + C;
      R[I] := V And LM;
      C := V Shr 15;
    End;
  End;
End;

{ R := A * B / 2^270 mod M }
Procedure MontMul(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var T : Array[0..NL + 1] Of LongInt; I, J, S, C, M : LongInt; Ok : Boolean; Q : TBig;
Begin
  For I := 0 To NL + 1 Do T[I] := 0;
  For I := 0 To NL - 1 Do
  Begin
    C := 0;
    For J := 0 To NL - 1 Do
    Begin
      S := T[J] + A[I] * B[J] + C;
      T[J] := S And LM;
      C := S Shr 15;
    End;
    S := T[NL] + C;
    T[NL] := S And LM;
    T[NL + 1] := S Shr 15;
    M := (T[0] * Md.MInv) And LM;
    S := T[0] + M * Md.M[0];
    C := S Shr 15;
    For J := 1 To NL - 1 Do
    Begin
      S := T[J] + M * Md.M[J] + C;
      T[J - 1] := S And LM;
      C := S Shr 15;
    End;
    S := T[NL] + C;
    T[NL - 1] := S And LM;
    C := S Shr 15;
    T[NL] := T[NL + 1] + C;
  End;
  For I := 0 To NL - 1 Do Q[I] := T[I];
  Ok := T[NL] <> 0;
  If Ok Or (BigCmp(Q, Md.M) >= 0) Then BigSubIn(Q, Md.M);
  R := Q;
End;

{ module : -M^-1 mod 2^15, R mod M, R^2 mod M (R = 2^270) }
Procedure ModSetup(Var Md : TMod; P : PBytes);
Var I, Inv : LongInt; T : TBig;
Begin
  BigFromBytes(Md.M, P);
  Inv := Md.M[0];
  For I := 1 To 5 Do Inv := (Inv * (2 - ((Md.M[0] * Inv) And LM))) And LM;
  Md.MInv := (32768 - Inv) And LM;
  { 1 * 2^540 mod M par doublements }
  BigZero(T);
  T[0] := 1;
  For I := 1 To 540 Do
  Begin
    ModAdd(T, T, T, Md);
    If I = 270 Then Md.One := T;
  End;
  Md.R2 := T;
End;

Procedure ToMont(Var R : TBig; Var A : TBig; Var Md : TMod);
Begin
  MontMul(R, A, Md.R2, Md);
End;

Procedure FromMont(Var R : TBig; Var A : TBig; Var Md : TMod);
Var One : TBig;
Begin
  BigZero(One);
  One[0] := 1;
  MontMul(R, A, One, Md);
End;

{ R := A^(M-2) (inverse, domaine de Montgomery) }
Procedure ModInv(Var R : TBig; Var A : TBig; Var Md : TMod);
Var E, Acc : TBig; I : LongInt;
Begin
  E := Md.M;
  { E := M - 2 }
  I := 0;
  E[0] := E[0] - 2;
  While E[I] < 0 Do
  Begin
    E[I] := E[I] + 32768;
    Inc(I);
    E[I] := E[I] - 1;
  End;
  Acc := Md.One;
  For I := 269 DownTo 0 Do
  Begin
    MontMul(Acc, Acc, Acc, Md);
    If ((E[I Div 15] Shr (I Mod 15)) And 1) <> 0 Then MontMul(Acc, Acc, A, Md);
  End;
  R := Acc;
End;

Const
  P256P : Array[0..31] Of Byte = ($FF, $FF, $FF, $FF, $00, $00, $00, $01, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF);
  P256N : Array[0..31] Of Byte = ($FF, $FF, $FF, $FF, $00, $00, $00, $00, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $BC, $E6, $FA, $AD, $A7, $17, $9E, $84, $F3, $B9, $CA, $C2, $FC, $63, $25, $51);
  P256B : Array[0..31] Of Byte = ($5A, $C6, $35, $D8, $AA, $3A, $93, $E7, $B3, $EB, $BD, $55, $76, $98, $86, $BC,
    $65, $1D, $06, $B0, $CC, $53, $B0, $F6, $3B, $CE, $3C, $3E, $27, $D2, $60, $4B);
  P256Gx : Array[0..31] Of Byte = ($6B, $17, $D1, $F2, $E1, $2C, $42, $47, $F8, $BC, $E6, $E5, $63, $A4, $40, $F2,
    $77, $03, $7D, $81, $2D, $EB, $33, $A0, $F4, $A1, $39, $45, $D8, $98, $C2, $96);
  P256Gy : Array[0..31] Of Byte = ($4F, $E3, $42, $E2, $FE, $1A, $7F, $9B, $8E, $E7, $EB, $4A, $7C, $0F, $9E, $16,
    $2B, $CE, $33, $57, $6B, $31, $5E, $CE, $CB, $B6, $40, $68, $37, $BF, $51, $F5);

Procedure EccInit;
Var T : TBig; B : Array[0..31] Of Byte; I : LongInt;
Begin
  If EccReady Then Exit;
  For I := 0 To 31 Do B[I] := P256P[I];
  ModSetup(ModP, @B);
  For I := 0 To 31 Do B[I] := P256N[I];
  ModSetup(ModN, @B);
  For I := 0 To 31 Do B[I] := P256Gx[I];
  BigFromBytes(T, @B); ToMont(GxM, T, ModP);
  For I := 0 To 31 Do B[I] := P256Gy[I];
  BigFromBytes(T, @B); ToMont(GyM, T, ModP);
  For I := 0 To 31 Do B[I] := P256B[I];
  BigFromBytes(T, @B); ToMont(BM, T, ModP);
  EccReady := True;
End;

{ doublement (a = -3) }
Procedure PtDbl(Var R : TPt; Var P : TPt);
Var Delta, Gamma, Beta, Alpha, T1, T2, T3 : TBig;
Begin
  If BigIsZero(P.Z) Then
  Begin
    R := P;
    Exit;
  End;
  MontMul(Delta, P.Z, P.Z, ModP);
  MontMul(Gamma, P.Y, P.Y, ModP);
  MontMul(Beta, P.X, Gamma, ModP);
  ModSub(T1, P.X, Delta, ModP);
  ModAdd(T2, P.X, Delta, ModP);
  MontMul(T3, T1, T2, ModP);
  ModAdd(Alpha, T3, T3, ModP);
  ModAdd(Alpha, Alpha, T3, ModP);
  { Z3 = (Y+Z)^2 - gamma - delta }
  ModAdd(T1, P.Y, P.Z, ModP);
  MontMul(T2, T1, T1, ModP);
  ModSub(T2, T2, Gamma, ModP);
  ModSub(R.Z, T2, Delta, ModP);
  { X3 = alpha^2 - 8 beta }
  ModAdd(Beta, Beta, Beta, ModP);
  ModAdd(Beta, Beta, Beta, ModP);         { 4 beta }
  MontMul(T1, Alpha, Alpha, ModP);
  ModAdd(T2, Beta, Beta, ModP);
  ModSub(R.X, T1, T2, ModP);
  { Y3 = alpha (4 beta - X3) - 8 gamma^2 }
  ModSub(T1, Beta, R.X, ModP);
  MontMul(T2, Alpha, T1, ModP);
  MontMul(T3, Gamma, Gamma, ModP);
  ModAdd(T3, T3, T3, ModP);
  ModAdd(T3, T3, T3, ModP);
  ModAdd(T3, T3, T3, ModP);
  ModSub(R.Y, T2, T3, ModP);
End;

{ R := P + Q, Q affine (Z = 1) : X2, Y2 }
Procedure PtAddAff(Var R : TPt; Var P : TPt; Var X2, Y2 : TBig);
Var Z1Z1, U2, S2, H, HH, I_, J, Rr, V, T1, T2 : TBig; Q : TPt;
Begin
  If BigIsZero(P.Z) Then
  Begin
    R.X := X2; R.Y := Y2; R.Z := ModP.One;
    Exit;
  End;
  MontMul(Z1Z1, P.Z, P.Z, ModP);
  MontMul(U2, X2, Z1Z1, ModP);
  MontMul(T1, P.Z, Z1Z1, ModP);
  MontMul(S2, Y2, T1, ModP);
  ModSub(H, U2, P.X, ModP);
  ModSub(T1, S2, P.Y, ModP);
  If BigIsZero(H) Then
  Begin
    If BigIsZero(T1) Then PtDbl(R, P)
    Else BigZero(R.Z);
    Exit;
  End;
  MontMul(HH, H, H, ModP);
  ModAdd(I_, HH, HH, ModP);
  ModAdd(I_, I_, I_, ModP);
  MontMul(J, H, I_, ModP);
  ModAdd(Rr, T1, T1, ModP);
  MontMul(V, P.X, I_, ModP);
  MontMul(T1, Rr, Rr, ModP);
  ModSub(T1, T1, J, ModP);
  ModSub(T1, T1, V, ModP);
  ModSub(Q.X, T1, V, ModP);
  ModSub(T1, V, Q.X, ModP);
  MontMul(T2, Rr, T1, ModP);
  MontMul(T1, P.Y, J, ModP);
  ModAdd(T1, T1, T1, ModP);
  ModSub(Q.Y, T2, T1, ModP);
  ModAdd(T1, P.Z, H, ModP);
  MontMul(T2, T1, T1, ModP);
  ModSub(T2, T2, Z1Z1, ModP);
  ModSub(Q.Z, T2, HH, ModP);
  R := Q;
End;

{ K * G -> X, Y affines (octets) }
Procedure EcMulG(K : PBytes; X, Y : PBytes);
Var P : TPt; I : LongInt; Zi, Z2, T, A : TBig;
Begin
  EccInit;
  BigZero(P.X); BigZero(P.Y); BigZero(P.Z);
  For I := 255 DownTo 0 Do
  Begin
    PtDbl(P, P);
    If ((K^[31 - (I Div 8)] Shr (I And 7)) And 1) <> 0 Then PtAddAff(P, P, GxM, GyM);
  End;
  ModInv(Zi, P.Z, ModP);
  MontMul(Z2, Zi, Zi, ModP);
  MontMul(T, P.X, Z2, ModP);
  FromMont(A, T, ModP);
  BigToBytes(A, X);
  MontMul(T, Z2, Zi, ModP);
  MontMul(T, P.Y, T, ModP);
  FromMont(A, T, ModP);
  BigToBytes(A, Y);
End;

{ cle privee aleatoire (1 <= d < n) }
Procedure EcKeyGen(D : PBytes);
Var T : TBig;
Begin
  EccInit;
  Repeat
    RandFill(D, 32);
    BigFromBytes(T, D);
  Until (Not BigIsZero(T)) And (BigCmp(T, ModN.M) < 0);
End;

{ signature ECDSA-SHA256 de Hash (32 octets) avec la cle D : R, S }
Procedure EcSign(D, Hash : PBytes; R, S : PBytes);
Var K : Array[0..31] Of Byte; X, Y : Array[0..31] Of Byte; Seed : Array[0..95] Of Byte;
    Kb, Rb, Eb, Db, Km, Rm, Em, Dm, Ki, T, Sb : TBig; I : LongInt; H : TB32;
Begin
  EccInit;
  Repeat
    { k derive de la cle, du condensat et d'aleatoire (jamais repete) }
    For I := 0 To 31 Do Seed[I] := D^[I];
    For I := 0 To 31 Do Seed[32 + I] := Hash^[I];
    RandFill(@Seed[64], 32);
    Hmac(D, 32, @Seed, 96, H);
    For I := 0 To 31 Do K[I] := H[I];
    BigFromBytes(Kb, @K);
    If BigCmp(Kb, ModN.M) >= 0 Then BigSubIn(Kb, ModN.M);
    If BigIsZero(Kb) Then Continue;
    EcMulG(@K, @X, @Y);
    BigFromBytes(Rb, @X);
    If BigCmp(Rb, ModN.M) >= 0 Then BigSubIn(Rb, ModN.M);
    If BigIsZero(Rb) Then Continue;
    BigFromBytes(Eb, Hash);
    If BigCmp(Eb, ModN.M) >= 0 Then BigSubIn(Eb, ModN.M);
    BigFromBytes(Db, D);
    { s = k^-1 (e + r d) mod n }
    ToMont(Km, Kb, ModN); ToMont(Rm, Rb, ModN); ToMont(Em, Eb, ModN); ToMont(Dm, Db, ModN);
    ModInv(Ki, Km, ModN);
    MontMul(T, Rm, Dm, ModN);
    ModAdd(T, T, Em, ModN);
    MontMul(T, Ki, T, ModN);
    FromMont(Sb, T, ModN);
    If BigIsZero(Sb) Then Continue;
    BigToBytes(Rb, R);
    BigToBytes(Sb, S);
    Exit;
  Until False;
End;

{ ==================================================================== }
{ DER (ASN.1) et certificats X.509 auto-signes                          }
{ ==================================================================== }

{ en-tete TLV : etiquette, longueur }
Procedure DerHdr(Var B : TBuf; Tag, Len : LongInt);
Begin
  BufAddC(B, Tag);
  If Len < 128 Then BufAddC(B, Len)
  Else If Len < 256 Then
  Begin
    BufAddC(B, $81); BufAddC(B, Len);
  End
  Else
  Begin
    BufAddC(B, $82); BufAddC(B, Len Shr 8); BufAddC(B, Len And 255);
  End;
End;

Procedure DerWrap(Var Dst : TBuf; Tag : LongInt; Var Src : TBuf);
Begin
  DerHdr(Dst, Tag, Src.Len);
  BufAddB(Dst, Src.P, Src.Len);
End;

{ entier positif (32 octets gros-boutistes, zeros de tete enleves) }
Procedure DerUInt(Var B : TBuf; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While (K < N - 1) And (P^[K] = 0) Do Inc(K);
  If P^[K] >= $80 Then
  Begin
    DerHdr(B, 2, N - K + 1);
    BufAddC(B, 0);
  End
  Else DerHdr(B, 2, N - K);
  BufAddB(B, @P^[K], N - K);
End;

Procedure DerBytes(Var B : TBuf; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do BufAddC(B, Ord(S[K]));
End;

{ signature DER : SEQUENCE (INTEGER r, INTEGER s) }
Procedure EcSigDer(R, S : PBytes; Var Out_ : TBuf);
Var B : TBuf;
Begin
  BufInit(B);
  DerUInt(B, R, 32);
  DerUInt(B, S, 32);
  DerWrap(Out_, $30, B);
  BufFree(B);
End;

{ nom : SEQUENCE (SET (SEQUENCE (OID CN, UTF8String))) }
Procedure DerName(Var Out_ : TBuf; Cn : String);
Var A, B, C : TBuf;
Begin
  BufInit(A); BufInit(B); BufInit(C);
  DerBytes(A, #$06#$03#$55#$04#$03);
  DerHdr(A, $0C, Length(Cn));
  DerBytes(A, Cn);
  DerWrap(B, $30, A);
  DerWrap(C, $31, B);
  DerWrap(Out_, $30, C);
  BufFree(A); BufFree(B); BufFree(C);
End;

Function UtcTime(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  UtcTime := Pad2(Y Mod 100) + Pad2(Mo) + Pad2(D) + Pad2(H) + Pad2(Mi) + Pad2(S) + 'Z';
End;

{ certificat auto-signe (DER) pour le nom Cn (et l'adresse Ip si non
  nulle), cle D ; rend Faux en cas d'echec }
Procedure MakeCert(Cn : String; Ip : LongInt; D : PBytes; Var Cert : TBuf);
Var Tbs, A, B, C, E : TBuf; X, Y, Sr_, Ss : Array[0..31] Of Byte; Serial : Array[0..7] Of Byte;
    H : TB32; Now_ : LongInt;
Begin
  BufInit(Tbs); BufInit(A); BufInit(B); BufInit(C); BufInit(E);
  EcMulG(D, @X, @Y);
  { version 3, numero de serie }
  DerBytes(Tbs, #$A0#$03#$02#$01#$02);
  RandFill(@Serial, 8);
  Serial[0] := Serial[0] And $7F;
  DerUInt(Tbs, @Serial, 8);
  DerBytes(Tbs, #$30#$0A#$06#$08#$2A#$86#$48#$CE#$3D#$04#$03#$02);
  DerName(Tbs, Cn);
  { validite : d'hier a dans 10 ans }
  Now_ := NowUnix;
  DerHdr(A, $17, 13); DerBytes(A, UtcTime(Now_ - 86400));
  DerHdr(A, $17, 13); DerBytes(A, UtcTime(Now_ + 3650 * 86400));
  DerWrap(Tbs, $30, A);
  A.Len := 0;
  DerName(Tbs, Cn);
  { cle publique }
  DerBytes(A, #$30#$13#$06#$07#$2A#$86#$48#$CE#$3D#$02#$01#$06#$08#$2A#$86#$48#$CE#$3D#$03#$01#$07);
  DerHdr(A, $03, 66);
  BufAddC(A, 0); BufAddC(A, 4);
  BufAddB(A, @X, 32); BufAddB(A, @Y, 32);
  DerWrap(Tbs, $30, A);
  A.Len := 0;
  { extension subjectAltName : DNS:Cn, IP }
  DerHdr(B, $82, Length(Cn)); DerBytes(B, Cn);
  If Ip <> 0 Then
  Begin
    DerHdr(B, $87, 4);
    BufAddC(B, (Ip Shr 24) And 255); BufAddC(B, (Ip Shr 16) And 255); BufAddC(B, (Ip Shr 8) And 255);
    BufAddC(B, Ip And 255);
  End;
  DerWrap(C, $30, B);
  DerBytes(A, #$06#$03#$55#$1D#$11);
  DerWrap(A, $04, C);
  B.Len := 0;
  DerWrap(B, $30, A);
  A.Len := 0;
  DerWrap(A, $30, B);
  DerWrap(Tbs, $A3, A);
  A.Len := 0;
  DerWrap(A, $30, Tbs);
  { signature }
  Sha256(A.P, A.Len, H);
  EcSign(D, @H, @Sr_, @Ss);
  B.Len := 0;
  EcSigDer(@Sr_, @Ss, B);
  DerBytes(A, #$30#$0A#$06#$08#$2A#$86#$48#$CE#$3D#$04#$03#$02);
  DerHdr(A, $03, B.Len + 1);
  BufAddC(A, 0);
  BufAddB(A, B.P, B.Len);
  DerWrap(Cert, $30, A);
  BufFree(Tbs); BufFree(A); BufFree(B); BufFree(C); BufFree(E);
End;

{ cle privee SEC1 (EC PRIVATE KEY) }
Procedure MakeKeyDer(D : PBytes; Var Out_ : TBuf);
Var A, B : TBuf; X, Y : Array[0..31] Of Byte;
Begin
  BufInit(A); BufInit(B);
  EcMulG(D, @X, @Y);
  DerBytes(A, #$02#$01#$01);
  DerHdr(A, $04, 32); BufAddB(A, D, 32);
  DerBytes(A, #$A0#$0A#$06#$08#$2A#$86#$48#$CE#$3D#$03#$01#$07);
  DerHdr(B, $03, 66); BufAddC(B, 0); BufAddC(B, 4); BufAddB(B, @X, 32); BufAddB(B, @Y, 32);
  DerWrap(A, $A1, B);
  DerWrap(Out_, $30, A);
  BufFree(A); BufFree(B);
End;

Procedure PemAdd(Var Out_ : TBuf; Lbl : String; P : PBytes; N : LongInt);
Begin
  BufAdd(Out_, '-----BEGIN ' + Lbl + '-----' + #10);
  B64Enc(P, N, Out_, 64);
  BufAdd(Out_, #10 + '-----END ' + Lbl + '-----' + #10);
End;

{ creer un fichier PEM (certificat puis cle) pour le nom Cn }
Function CreateCertFile(Name, Cn : String; Ip : LongInt) : Boolean;
Var D : Array[0..31] Of Byte; Cert, Key, Pem : TBuf;
Begin
  BufInit(Cert); BufInit(Key); BufInit(Pem);
  EcKeyGen(@D);
  MakeCert(Cn, Ip, @D, Cert);
  MakeKeyDer(@D, Key);
  PemAdd(Pem, 'CERTIFICATE', Cert.P, Cert.Len);
  PemAdd(Pem, 'EC PRIVATE KEY', Key.P, Key.Len);
  CreateCertFile := WriteFileBuf(Name, Pem.P, Pem.Len);
  BufFree(Cert); BufFree(Key); BufFree(Pem);
End;


Function Rol(X, N : LongInt) : LongInt;
Begin
  Rol := (X Shl N) Or Sr(X, 32 - N);
End;

{ --- MD4 et MD5 (RFC 1320 et 1321) pour NTLM --- }

Const
  Md5K : Array[0..63] Of LongInt = (
    LongInt($D76AA478), LongInt($E8C7B756), $242070DB, LongInt($C1BDCEEE), LongInt($F57C0FAF), $4787C62A,
    LongInt($A8304613), LongInt($FD469501), $698098D8, LongInt($8B44F7AF), LongInt($FFFF5BB1), LongInt($895CD7BE),
    $6B901122, LongInt($FD987193), LongInt($A679438E), $49B40821, LongInt($F61E2562), LongInt($C040B340),
    $265E5A51, LongInt($E9B6C7AA), LongInt($D62F105D), $02441453, LongInt($D8A1E681), LongInt($E7D3FBC8),
    $21E1CDE6, LongInt($C33707D6), LongInt($F4D50D87), $455A14ED, LongInt($A9E3E905), LongInt($FCEFA3F8),
    $676F02D9, LongInt($8D2A4C8A), LongInt($FFFA3942), LongInt($8771F681), $6D9D6122, LongInt($FDE5380C),
    LongInt($A4BEEA44), $4BDECFA9, LongInt($F6BB4B60), LongInt($BEBFBC70), $289B7EC6, LongInt($EAA127FA),
    LongInt($D4EF3085), $04881D05, LongInt($D9D4D039), LongInt($E6DB99E5), $1FA27CF8, LongInt($C4AC5665),
    LongInt($F4292244), $432AFF97, LongInt($AB9423A7), LongInt($FC93A039), $655B59C3, LongInt($8F0CCC92),
    LongInt($FFEFF47D), LongInt($85845DD1), $6FA87E4F, LongInt($FE2CE6E0), LongInt($A3014314), $4E0811A1,
    LongInt($F7537E82), LongInt($BD3AF235), $2AD7D2BB, LongInt($EB86D391));
  Md5S : Array[0..15] Of Byte = (7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21);
  Md4S : Array[0..11] Of Byte = (3, 7, 11, 19, 3, 5, 9, 13, 3, 9, 11, 15);
  Md4K2 : Array[0..15] Of Byte = (0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15);
  Md4K3 : Array[0..15] Of Byte = (0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15);

Type
  TMd = Record
    H : Array[0..3] Of LongInt;
    B : Array[0..63] Of Byte;
    N, Len : LongInt;
    Four : Boolean;
  End;
  TB16 = Array[0..15] Of Byte;

Procedure MdBlock(Var C : TMd);
Var M : Array[0..15] Of LongInt; X : Array[0..3] Of LongInt;
    I, T, A, B, Cc, D, F, G, S : LongInt;
Begin
  For I := 0 To 15 Do
    M[I] := C.B[I * 4] Or (C.B[I * 4 + 1] Shl 8) Or (C.B[I * 4 + 2] Shl 16) Or (C.B[I * 4 + 3] Shl 24);
  For I := 0 To 3 Do X[I] := C.H[I];
  If C.Four Then
    For I := 0 To 47 Do
    Begin
      T := (4 - (I And 3)) And 3;
      A := X[T]; B := X[(T + 1) And 3]; Cc := X[(T + 2) And 3]; D := X[(T + 3) And 3];
      If I < 16 Then
      Begin
        F := (B And Cc) Or ((Not B) And D); G := I; S := Md4S[I And 3];
      End
      Else If I < 32 Then
      Begin
        F := ((B And Cc) Or (B And D) Or (Cc And D)) + $5A827999; G := Md4K2[I - 16]; S := Md4S[4 + (I And 3)];
      End
      Else
      Begin
        F := (B Xor Cc Xor D) + $6ED9EBA1; G := Md4K3[I - 32]; S := Md4S[8 + (I And 3)];
      End;
      X[T] := Rol(A + F + M[G], S);
    End
  Else
    For I := 0 To 63 Do
    Begin
      T := (4 - (I And 3)) And 3;
      A := X[T]; B := X[(T + 1) And 3]; Cc := X[(T + 2) And 3]; D := X[(T + 3) And 3];
      If I < 16 Then
      Begin
        F := (B And Cc) Or ((Not B) And D); G := I;
      End
      Else If I < 32 Then
      Begin
        F := (D And B) Or ((Not D) And Cc); G := (5 * I + 1) And 15;
      End
      Else If I < 48 Then
      Begin
        F := B Xor Cc Xor D; G := (3 * I + 5) And 15;
      End
      Else
      Begin
        F := Cc Xor (B Or (Not D)); G := (7 * I) And 15;
      End;
      X[T] := B + Rol(A + F + Md5K[I] + M[G], Md5S[(I Shr 4) * 4 + (I And 3)]);
    End;
  For I := 0 To 3 Do C.H[I] := C.H[I] + X[I];
End;

Procedure MdInit(Var C : TMd; Four : Boolean);
Begin
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE); C.H[3] := $10325476;
  C.N := 0; C.Len := 0; C.Four := Four;
End;

Procedure MdAdd(Var C : TMd; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[I];
    Inc(C.N);
    If C.N = 64 Then
    Begin
      MdBlock(C);
      C.N := 0;
    End;
  End;
  C.Len := C.Len + N;
End;

Procedure MdDone(Var C : TMd; Var Out_ : TB16);
Var Zb : Array[0..7] Of Byte; L, I : LongInt;
Begin
  L := C.Len;
  Zb[0] := $80;
  MdAdd(C, @Zb, 1);
  Zb[0] := 0;
  While C.N <> 56 Do MdAdd(C, @Zb, 1);
  Zb[0] := (L Shl 3) And 255; Zb[1] := (L Shr 5) And 255; Zb[2] := (L Shr 13) And 255; Zb[3] := (L Shr 21) And 255;
  Zb[4] := (L Shr 29) And 7; Zb[5] := 0; Zb[6] := 0; Zb[7] := 0;
  MdAdd(C, @Zb, 8);
  For I := 0 To 3 Do
  Begin
    Out_[I * 4] := C.H[I] And 255; Out_[I * 4 + 1] := (C.H[I] Shr 8) And 255;
    Out_[I * 4 + 2] := (C.H[I] Shr 16) And 255; Out_[I * 4 + 3] := (C.H[I] Shr 24) And 255;
  End;
End;

Procedure Md5Of(P : PBytes; N : LongInt; Var Out_ : TB16);
Var C : TMd;
Begin
  MdInit(C, False);
  MdAdd(C, P, N);
  MdDone(C, Out_);
End;

{ HMAC-MD5 de M puis M2 (cle de 64 octets au plus) }
Procedure HmacMd5(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; M2 : PBytes; M2N : LongInt; Var Out_ : TB16);
Var C : TMd; Pd : Array[0..63] Of Byte; In0 : TB16; I : LongInt;
Begin
  For I := 0 To 63 Do
    If I < KN Then Pd[I] := K^[I] Xor $36 Else Pd[I] := $36;
  MdInit(C, False);
  MdAdd(C, @Pd, 64);
  If MN > 0 Then MdAdd(C, M, MN);
  If M2N > 0 Then MdAdd(C, M2, M2N);
  MdDone(C, In0);
  For I := 0 To 63 Do Pd[I] := Pd[I] Xor ($36 Xor $5C);
  MdInit(C, False);
  MdAdd(C, @Pd, 64);
  MdAdd(C, @In0, 16);
  MdDone(C, Out_);
End;

{ chaine (page 850 ou Latin-1 : accents convertis) en UTF-16LE ; octets }
Function Uni16(P : PBytes; O : LongInt; S : String) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S16(P, O + (I - 1) * 2, Ord(S[I]));
  Uni16 := Length(S) * 2;
End;

{ UTF-16LE -> chaine (caracteres > 255 : ?) }
Function UniStr(P : PBytes; O, N : LongInt) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  K := 0;
  While (K + 1 < N) And (Length(S) < 255) Do
  Begin
    C := G16(P, O + K);
    If C > 255 Then C := Ord('?');
    S := S + Chr(C);
    K := K + 2;
  End;
  UniStr := S;
End;

{ hachage NT : MD4 du mot de passe en UTF-16LE }
Procedure NtHash(Pw : String; Var Out_ : TB16);
Var C : TMd; B : Array[0..511] Of Byte; N : LongInt;
Begin
  N := Uni16(@B, 0, Pw);
  MdInit(C, True);
  MdAdd(C, @B, N);
  MdDone(C, Out_);
  FillChar(B, SizeOf(B), 0);
End;

{ --- RC4 (scellement NTLM) --- }
Type
  TRc4 = Record
    S : Array[0..255] Of Byte;
    I, J : LongInt;
  End;

Procedure Rc4Init(Var R : TRc4; K : PBytes; N : LongInt);
Var I, J, T : LongInt;
Begin
  For I := 0 To 255 Do R.S[I] := I;
  J := 0;
  For I := 0 To 255 Do
  Begin
    J := (J + R.S[I] + K^[I Mod N]) And 255;
    T := R.S[I]; R.S[I] := R.S[J]; R.S[J] := T;
  End;
  R.I := 0; R.J := 0;
End;

Procedure Rc4(Var R : TRc4; Src, Dst : PBytes; N : LongInt);
Var K, T : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    R.I := (R.I + 1) And 255;
    R.J := (R.J + R.S[R.I]) And 255;
    T := R.S[R.I]; R.S[R.I] := R.S[R.J]; R.S[R.J] := T;
    Dst^[K] := Src^[K] Xor R.S[(R.S[R.I] + R.S[R.J]) And 255];
  End;
End;

Function HexBytes(P : PBytes; N : LongInt; Sep : String) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do
  Begin
    If (K > 0) And (Sep <> '') Then S := S + Sep;
    S := S + HexB(P^[K]);
  End;
  HexBytes := S;
End;

{ ecrire un certificat et sa cle (PEM) : cle d'abord generee par
  CreateCertFile ; lecture du fichier PEM -> DER du certificat, cle }
Function PemBlock(Var B : TBuf; Lbl : String; Var Der : TBuf) : Boolean;
Var K, Bg, En, N : LongInt; S, Hd, Ft : String; Found : Boolean;
Begin
  PemBlock := False;
  BufInit(Der);
  Hd := '-----BEGIN ' + Lbl + '-----';
  Ft := '-----END ' + Lbl + '-----';
  Bg := -1; En := -1;
  K := 0;
  While (K + Length(Hd) <= B.Len) And (Bg < 0) Do
  Begin
    Found := True;
    For N := 1 To Length(Hd) Do If B.P^[K + N - 1] <> Ord(Hd[N]) Then Found := False;
    If Found Then Bg := K + Length(Hd);
    Inc(K);
  End;
  If Bg < 0 Then Exit;
  K := Bg;
  While (K + Length(Ft) <= B.Len) And (En < 0) Do
  Begin
    Found := True;
    For N := 1 To Length(Ft) Do If B.P^[K + N - 1] <> Ord(Ft[N]) Then Found := False;
    If Found Then En := K;
    Inc(K);
  End;
  If En < 0 Then Exit;
  If Not BufGrow(Der, En - Bg) Then Exit;
  Der.Len := B64Dec(@B.P^[Bg], En - Bg, Der.P, Der.Cap);
  S := '';
  PemBlock := Der.Len > 0;
End;

Type
  TB20 = Array[0..19] Of Byte;

Procedure Sha1(P : PBytes; N : LongInt; Var Out_ : TB20);
Var
  H : Array[0..4] Of LongInt; W : Array[0..79] Of LongInt; Blk : Array[0..63] Of Byte;
  A, B, C, D, E, F, K, I, Tot, Tmp, Kc : LongInt;
Begin
  H[0] := $67452301; H[1] := LongInt($EFCDAB89); H[2] := LongInt($98BADCFE); H[3] := $10325476;
  H[4] := LongInt($C3D2E1F0);
  Tot := ((N + 8) Div 64 + 1) * 64;
  K := 0;
  While K < Tot Do
  Begin
    For I := 0 To 63 Do
    Begin
      If K + I < N Then Blk[I] := P^[K + I]
      Else If K + I = N Then Blk[I] := $80
      Else Blk[I] := 0;
    End;
    If K + 64 = Tot Then
    Begin
      Blk[59] := Sr(N, 29); Blk[60] := (N Shr 21) And 255; Blk[61] := (N Shr 13) And 255;
      Blk[62] := (N Shr 5) And 255; Blk[63] := (N Shl 3) And 255;
    End;
    For I := 0 To 15 Do
      W[I] := (Blk[I * 4] Shl 24) Or (Blk[I * 4 + 1] Shl 16) Or (Blk[I * 4 + 2] Shl 8) Or Blk[I * 4 + 3];
    For I := 16 To 79 Do W[I] := Rol(W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16], 1);
    A := H[0]; B := H[1]; C := H[2]; D := H[3]; E := H[4];
    For I := 0 To 79 Do
    Begin
      If I < 20 Then
      Begin
        F := (B And C) Or ((Not B) And D); Kc := $5A827999;
      End
      Else If I < 40 Then
      Begin
        F := B Xor C Xor D; Kc := $6ED9EBA1;
      End
      Else If I < 60 Then
      Begin
        F := (B And C) Or (B And D) Or (C And D); Kc := LongInt($8F1BBCDC);
      End
      Else
      Begin
        F := B Xor C Xor D; Kc := LongInt($CA62C1D6);
      End;
      Tmp := Rol(A, 5) + F + E + Kc + W[I];
      E := D; D := C; C := Rol(B, 30); B := A; A := Tmp;
    End;
    H[0] := H[0] + A; H[1] := H[1] + B; H[2] := H[2] + C; H[3] := H[3] + D; H[4] := H[4] + E;
    K := K + 64;
  End;
  For I := 0 To 4 Do
  Begin
    Out_[I * 4] := Sr(H[I], 24); Out_[I * 4 + 1] := Sr(H[I], 16) And 255;
    Out_[I * 4 + 2] := Sr(H[I], 8) And 255; Out_[I * 4 + 3] := H[I] And 255;
  End;
End;

{ ==================================================================== }
{ TLS (serveur) : TLS 1.3 (TLS_AES_128_GCM_SHA256) et TLS 1.2           }
{ (ECDHE-ECDSA-AES128-GCM-SHA256, extended master secret), X25519 ;     }
{ une connexion a la fois, lectures bloquantes avec delai               }
{ ==================================================================== }

Const
  RawCap = 18944;
  HsCap = 32768;

Var
  TSock : LongInt;
  TRaw : Array[0..RawCap - 1] Of Byte;
  TRawLen : LongInt;
  TPl : Array[0..16895] Of Byte;
  TPlPos, TPlLen : LongInt;
  TOut : Array[0..17407] Of Byte;
  THs, TCh : Array[0..HsCap - 1] Of Byte;
  THsLen : LongInt;
  TVer : LongInt;                    { 0303h ou 0304h }
  TRd, TWr : TAes;
  TRdOn, TWrOn : Boolean;
  TRdSeq, TWrSeq : LongInt;          { numeros de sequence (TLS 1.2) }
  TEof, TFail : Boolean;
  TErr : String;
  TDeadline : LongInt;               { instant limite (0 : aucun) }
  TStop : ^Boolean;                  { arret demande (tache du serveur) }
  TBytesIn, TBytesOut : LongInt;
  TTr : TSha;                        { transcription de la poignee de main }
  TEmptyHash : TB32;
  { certificat du serveur }
  CertDer : TBuf;
  CertKey : TB32;
  CertPub : Array[0..64] Of Byte;    { point public 04 X Y }
  CertOk : Boolean;
  CertSha1 : String[60];
  CertSha256 : String[100];

Procedure TlsFail(S : String);
Begin
  If Not TFail Then TErr := S;
  TFail := True;
End;

{ temps restant avant le delai (ms) }
Function TLeft : LongInt;
Begin
  If TDeadline = 0 Then TLeft := 1000000000 Else TLeft := TDeadline - PTicks;
End;

Function StopAsked : Boolean;
Begin
  StopAsked := False;
  If TStop <> Nil Then StopAsked := TStop^;
End;

{ lire ce qui arrive sur la socket (au moins un octet) dans TRaw }
Function NetFill : Boolean;
Var R, W : LongInt;
Begin
  NetFill := False;
  If TFail Or TEof Then Exit;
  If TRawLen >= RawCap Then
  Begin
    TlsFail('enregistrement trop long');
    Exit;
  End;
  Repeat
    If StopAsked Then
    Begin
      TlsFail('arret du serveur');
      Exit;
    End;
    If TLeft <= 0 Then
    Begin
      TlsFail('delai depasse');
      Exit;
    End;
    W := MinI(TLeft, 250);
    If W < 1 Then W := 1;
    If PWait(TSock, False, W) Then
    Begin
      R := PRecv(TSock, @TRaw[TRawLen], RawCap - TRawLen);
      If R > 0 Then
      Begin
        TRawLen := TRawLen + R;
        TBytesIn := TBytesIn + R;
        NetFill := True;
        Exit;
      End;
      If R = 0 Then
      Begin
        TEof := True;
        Exit;
      End;
      If R = -2 Then
      Begin
        TlsFail('connexion interrompue');
        Exit;
      End;
    End;
  Until False;
End;

Function NetSendAll(P : PBytes; N : LongInt) : Boolean;
Var K, R, T0 : LongInt;
Begin
  NetSendAll := False;
  If TFail Then Exit;
  K := 0; T0 := PTicks;
  While K < N Do
  Begin
    R := PSend(TSock, @P^[K], N - K);
    If R < 0 Then
    Begin
      TlsFail('envoi impossible');
      Exit;
    End;
    If R = 0 Then
    Begin
      If (PTicks - T0 > 30000) Or StopAsked Then
      Begin
        TlsFail('le client ne lit plus');
        Exit;
      End;
      Dummy := Ord(PWait(TSock, True, 200));
    End
    Else
    Begin
      K := K + R; T0 := PTicks;
    End;
  End;
  TBytesOut := TBytesOut + N;
  NetSendAll := True;
End;

{ enregistrement complet en tete de TRaw : type, longueur du contenu }
Function RecPeek(Var Typ, L : LongInt) : Boolean;
Begin
  RecPeek := False;
  While TRawLen < 5 Do If Not NetFill Then Exit;
  Typ := TRaw[0];
  L := G16B(@TRaw, 3);
  If (L > 16384 + 2048) Or (TRaw[1] <> 3) Then
  Begin
    TlsFail('enregistrement TLS invalide');
    Exit;
  End;
  While TRawLen < 5 + L Do If Not NetFill Then Exit;
  RecPeek := True;
End;

Procedure RecDrop(L : LongInt);
Begin
  L := L + 5;
  If TRawLen > L Then Move(TRaw[L], TRaw[0], TRawLen - L);
  TRawLen := TRawLen - L;
End;

{ dechiffrer l'enregistrement en tete (L octets de contenu) vers TPl ;
  rend le type interieur et la longueur dans TPlLen ; -1 : echec }
Function RecOpen(Typ, L : LongInt) : LongInt;
Var Aad : Array[0..12] Of Byte; N, K : LongInt;
Begin
  RecOpen := -1;
  TPlPos := 0; TPlLen := 0;
  If (Not TRdOn) Or (Typ = 20) Then
  Begin
    If L > SizeOf(TPl) Then Exit;
    Move(TRaw[5], TPl[0], L);
    TPlLen := L;
    RecOpen := Typ;
    Exit;
  End;
  If TVer = $0304 Then
  Begin
    N := L - 16;
    If (N < 1) Or (N > SizeOf(TPl)) Then Exit;
    If Not GcmRun(TRd, @TRaw[0], 5, @TRaw[5], N, @TPl, @TRaw[5 + N], True) Then
    Begin
      TlsFail('enregistrement altere (GCM)');
      Exit;
    End;
    While (N > 0) And (TPl[N - 1] = 0) Do Dec(N);
    If N = 0 Then Exit;
    TPlLen := N - 1;
    RecOpen := TPl[N - 1];
  End
  Else
  Begin
    N := L - 8 - 16;
    If (N < 0) Or (N > SizeOf(TPl)) Then Exit;
    For K := 0 To 7 Do TRd.Iv[4 + K] := TRaw[5 + K];
    TRd.Seq := 0;
    For K := 0 To 3 Do Aad[K] := 0;
    Aad[4] := (TRdSeq Shr 24) And 255; Aad[5] := (TRdSeq Shr 16) And 255;
    Aad[6] := (TRdSeq Shr 8) And 255; Aad[7] := TRdSeq And 255;
    Aad[8] := Typ; Aad[9] := 3; Aad[10] := 3; Aad[11] := N Shr 8; Aad[12] := N And 255;
    If Not GcmRun(TRd, @Aad, 13, @TRaw[13], N, @TPl, @TRaw[13 + N], True) Then
    Begin
      TlsFail('enregistrement altere (GCM)');
      Exit;
    End;
    Inc(TRdSeq);
    TPlLen := N;
    RecOpen := Typ;
  End;
End;

{ envoyer un enregistrement (chiffre si la cle d'ecriture est en place) }
Function RecSend(Typ : LongInt; P : PBytes; N : LongInt) : Boolean;
Var Aad : Array[0..12] Of Byte; L, K : LongInt;
Begin
  RecSend := False;
  If (N < 0) Or (N > 16384) Then Exit;
  If Not TWrOn Then
  Begin
    TOut[0] := Typ; TOut[1] := 3; TOut[2] := 3; TOut[3] := N Shr 8; TOut[4] := N And 255;
    If N > 0 Then Move(P^[0], TOut[5], N);
    RecSend := NetSendAll(@TOut, N + 5);
    Exit;
  End;
  If TVer = $0304 Then
  Begin
    L := N + 1 + 16;
    TOut[0] := 23; TOut[1] := 3; TOut[2] := 3; TOut[3] := L Shr 8; TOut[4] := L And 255;
    If N > 0 Then Move(P^[0], TOut[5], N);
    TOut[5 + N] := Typ;
    Dummy := Ord(GcmRun(TWr, @TOut, 5, @TOut[5], N + 1, @TOut[5], @TOut[6 + N], False));
    RecSend := NetSendAll(@TOut, 5 + L);
  End
  Else
  Begin
    L := 8 + N + 16;
    TOut[0] := Typ; TOut[1] := 3; TOut[2] := 3; TOut[3] := L Shr 8; TOut[4] := L And 255;
    For K := 0 To 3 Do TOut[5 + K] := 0;
    TOut[9] := (TWrSeq Shr 24) And 255; TOut[10] := (TWrSeq Shr 16) And 255;
    TOut[11] := (TWrSeq Shr 8) And 255; TOut[12] := TWrSeq And 255;
    For K := 0 To 7 Do Aad[K] := TOut[5 + K];
    Aad[8] := Typ; Aad[9] := 3; Aad[10] := 3; Aad[11] := N Shr 8; Aad[12] := N And 255;
    If N > 0 Then Move(P^[0], TOut[13], N);
    TWr.Seq := TWrSeq;
    Dummy := Ord(GcmRun(TWr, @Aad, 13, @TOut[13], N, @TOut[13], @TOut[13 + N], False));
    Inc(TWrSeq);
    RecSend := NetSendAll(@TOut, 5 + L);
  End;
End;

Procedure TlsAlert(Code : LongInt);
Var A : Array[0..1] Of Byte;
Begin
  If Code = 0 Then A[0] := 1 Else A[0] := 2;
  A[1] := Code;
  If Not TFail Then Dummy := Ord(RecSend(21, @A, 2));
End;

{ message de poignee de main suivant (type, corps en THs[4..]) ; les
  enregistrements sont lus et dechiffres au besoin ; CcsOk : un
  ChangeCipherSpec du client est permis (rend 20) }
Function HsNext(Var Typ, L : LongInt; CcsOk : Boolean) : Boolean;
Var RT, RL, IT : LongInt;
Begin
  HsNext := False;
  Repeat
    If THsLen >= 4 Then
    Begin
      L := (THs[1] Shl 16) Or (THs[2] Shl 8) Or THs[3];
      If L > HsCap - 4 Then
      Begin
        TlsFail('message de poignee de main trop long');
        Exit;
      End;
      If THsLen >= 4 + L Then
      Begin
        Typ := THs[0];
        HsNext := True;
        Exit;
      End;
    End;
    If Not RecPeek(RT, RL) Then Exit;
    IT := RecOpen(RT, RL);
    RecDrop(RL);
    If IT < 0 Then
    Begin
      TlsFail('enregistrement illisible');
      Exit;
    End;
    If IT = 20 Then
    Begin
      If CcsOk And (THsLen = 0) Then
      Begin
        Typ := 20; L := 0;
        HsNext := True;
        Exit;
      End;
      { TLS 1.3 : ChangeCipherSpec de compatibilite, ignore }
      If TVer <> $0304 Then
      Begin
        TlsFail('ChangeCipherSpec inattendu');
        Exit;
      End;
    End
    Else If IT = 21 Then
    Begin
      If (TPlLen >= 2) Then TlsFail('alerte du client ' + IStr(TPl[1])) Else TlsFail('alerte du client');
      Exit;
    End
    Else If IT = 22 Then
    Begin
      If THsLen + TPlLen > HsCap Then
      Begin
        TlsFail('poignee de main trop longue');
        Exit;
      End;
      Move(TPl[0], THs[THsLen], TPlLen);
      THsLen := THsLen + TPlLen;
    End
    Else
    Begin
      TlsFail('donnees avant la fin de la poignee de main');
      Exit;
    End;
  Until False;
End;

Procedure HsDrop(L : LongInt);
Begin
  L := L + 4;
  If THsLen > L Then Move(THs[L], THs[0], THsLen - L);
  THsLen := THsLen - L;
End;

{ message de poignee de main (entete + corps) : transcription et envoi
  groupe dans Out_ }
Procedure HsMsg(Var Out_ : TBuf; Typ : LongInt; Var Body : TBuf);
Var H : Array[0..3] Of Byte;
Begin
  H[0] := Typ; H[1] := (Body.Len Shr 16) And 255; H[2] := (Body.Len Shr 8) And 255; H[3] := Body.Len And 255;
  ShaUpd(TTr, @H, 4);
  ShaUpd(TTr, Body.P, Body.Len);
  BufAddB(Out_, @H, 4);
  BufAddB(Out_, Body.P, Body.Len);
End;

Procedure Put16B(Var B : TBuf; V : LongInt);
Begin
  BufAddC(B, (V Shr 8) And 255);
  BufAddC(B, V And 255);
End;

Procedure Put24B(Var B : TBuf; V : LongInt);
Begin
  BufAddC(B, (V Shr 16) And 255);
  BufAddC(B, (V Shr 8) And 255);
  BufAddC(B, V And 255);
End;

{ envoyer Out_ en enregistrements de poignee de main (16 Ko au plus) }
Function HsFlush(Var Out_ : TBuf) : Boolean;
Var K, N : LongInt;
Begin
  HsFlush := False;
  K := 0;
  While K < Out_.Len Do
  Begin
    N := MinI(16384, Out_.Len - K);
    If Not RecSend(22, @Out_.P^[K], N) Then Exit;
    K := K + N;
  End;
  Out_.Len := 0;
  HsFlush := True;
End;

{ cles d'un sens (TLS 1.3) a partir d'un secret de trafic }
Procedure TlsKeys(Var A : TAes; Var Sec : TB32);
Var K : Array[0..15] Of Byte; Iv : Array[0..11] Of Byte;
Begin
  ExpandLabel(Sec, 'key', Nil, 0, 16, @K);
  ExpandLabel(Sec, 'iv', Nil, 0, 12, @Iv);
  GcmInit(A, @K, @Iv);
End;

{ PRF de TLS 1.2 (P_SHA256) : N octets de Secret, Lbl, Seed }
Procedure Prf12(Sec : PBytes; SecN : LongInt; Lbl : String; Seed : PBytes; SeedN : LongInt; Out_ : PBytes;
                N : LongInt);
Var Ls : Array[0..199] Of Byte; Ai, T : TB32; Buf : Array[0..231] Of Byte; LsN, K, I : LongInt;
Begin
  LsN := 0;
  For I := 1 To Length(Lbl) Do
  Begin
    Ls[LsN] := Ord(Lbl[I]); Inc(LsN);
  End;
  For I := 0 To SeedN - 1 Do
  Begin
    Ls[LsN] := Seed^[I]; Inc(LsN);
  End;
  Hmac(Sec, SecN, @Ls, LsN, Ai);
  K := 0;
  While K < N Do
  Begin
    For I := 0 To 31 Do Buf[I] := Ai[I];
    For I := 0 To LsN - 1 Do Buf[32 + I] := Ls[I];
    Hmac(Sec, SecN, @Buf, 32 + LsN, T);
    For I := 0 To 31 Do
      If K + I < N Then Out_^[K + I] := T[I];
    K := K + 32;
    Hmac(Sec, SecN, @Ai, 32, Ai);
  End;
End;

{ liste de certificats : TLS 1.3 (avec extensions vides) ou TLS 1.2 }
Procedure CertList(Var Body : TBuf; V13 : Boolean);
Begin
  If V13 Then
  Begin
    BufAddC(Body, 0);
    Put24B(Body, CertDer.Len + 5);
    Put24B(Body, CertDer.Len);
    BufAddB(Body, CertDer.P, CertDer.Len);
    Put16B(Body, 0);
  End
  Else
  Begin
    Put24B(Body, CertDer.Len + 3);
    Put24B(Body, CertDer.Len);
    BufAddB(Body, CertDer.P, CertDer.Len);
  End;
End;

{ poignee de main TLS 1.3 : ClientHello deja lu (M : message, N octets) }
Function Tls13(M : PBytes; N, SidL : LongInt; Sid : PBytes; Var Peer : TB32) : Boolean;
Var Priv, Pub, Shared, Early, Der, Hh, FinKey, Vd, HsSec, CHs, SHs, Ms, CAp, SAp, Zero, Sr_, Ss : TB32;
    Body, Out_, Sig : TBuf; Tbs : Array[0..129] Of Byte; K, Typ, L : LongInt; S : String;
Begin
  Tls13 := False;
  TVer := $0304;
  ShaInit(TTr);
  ShaUpd(TTr, M, N);
  BufInit(Body); BufInit(Out_); BufInit(Sig);
  RandFill(@Priv, 32);
  For K := 0 To 31 Do Zero[K] := 0;
  Zero[0] := 9;
  X25519(Pub, Priv, Zero);
  { ServerHello }
  Put16B(Body, $0303);
  BufGrow(Body, 32);
  RandFill(@Body.P^[Body.Len], 32);
  Body.Len := Body.Len + 32;
  BufAddC(Body, SidL);
  BufAddB(Body, Sid, SidL);
  Put16B(Body, $1301);
  BufAddC(Body, 0);
  Put16B(Body, 6 + 40);
  Put16B(Body, 43); Put16B(Body, 2); Put16B(Body, $0304);
  Put16B(Body, 51); Put16B(Body, 36); Put16B(Body, $001D); Put16B(Body, 32);
  BufAddB(Body, @Pub, 32);
  HsMsg(Out_, 2, Body);
  If Not HsFlush(Out_) Then Exit;
  K := 1;
  If Not RecSend(20, @K, 1) Then Exit;
  { secrets de la poignee de main }
  X25519(Shared, Priv, Peer);
  FillChar(Priv, 32, 0);
  For K := 0 To 31 Do Zero[K] := 0;
  Hmac(@Zero, 32, @Zero, 32, Early);
  ExpandLabel(Early, 'derived', @TEmptyHash, 32, 32, @Der);
  Hmac(@Der, 32, @Shared, 32, HsSec);
  FillChar(Shared, 32, 0);
  ShaFinal(TTr, Hh);
  ExpandLabel(HsSec, 'c hs traffic', @Hh, 32, 32, @CHs);
  ExpandLabel(HsSec, 's hs traffic', @Hh, 32, 32, @SHs);
  TlsKeys(TWr, SHs);
  TlsKeys(TRd, CHs);
  TWrOn := True; TRdOn := True;
  { EncryptedExtensions, Certificate, CertificateVerify, Finished }
  Body.Len := 0;
  Put16B(Body, 0);
  HsMsg(Out_, 8, Body);
  Body.Len := 0;
  CertList(Body, True);
  HsMsg(Out_, 11, Body);
  ShaFinal(TTr, Hh);
  For K := 0 To 63 Do Tbs[K] := 32;
  S := 'TLS 1.3, server CertificateVerify';
  For K := 1 To Length(S) Do Tbs[63 + K] := Ord(S[K]);
  Tbs[64 + Length(S)] := 0;
  For K := 0 To 31 Do Tbs[65 + Length(S) + K] := Hh[K];
  Sha256(@Tbs, 97 + Length(S), Hh);
  EcSign(@CertKey, @Hh, @Sr_, @Ss);
  EcSigDer(@Sr_, @Ss, Sig);
  Body.Len := 0;
  Put16B(Body, $0403);
  Put16B(Body, Sig.Len);
  BufAddB(Body, Sig.P, Sig.Len);
  HsMsg(Out_, 15, Body);
  ShaFinal(TTr, Hh);
  ExpandLabel(SHs, 'finished', Nil, 0, 32, @FinKey);
  Hmac(@FinKey, 32, @Hh, 32, Vd);
  Body.Len := 0;
  BufAddB(Body, @Vd, 32);
  HsMsg(Out_, 20, Body);
  If Not HsFlush(Out_) Then
  Begin
    BufFree(Body); BufFree(Out_); BufFree(Sig);
    Exit;
  End;
  { secrets de l'application }
  ShaFinal(TTr, Hh);
  ExpandLabel(HsSec, 'derived', @TEmptyHash, 32, 32, @Der);
  Hmac(@Der, 32, @Zero, 32, Ms);
  ExpandLabel(Ms, 'c ap traffic', @Hh, 32, 32, @CAp);
  ExpandLabel(Ms, 's ap traffic', @Hh, 32, 32, @SAp);
  TlsKeys(TWr, SAp);
  BufFree(Body); BufFree(Out_); BufFree(Sig);
  { Finished du client }
  If Not HsNext(Typ, L, False) Then Exit;
  If (Typ <> 20) Or (L <> 32) Then
  Begin
    TlsAlert(10);
    TlsFail('Finished du client attendu');
    Exit;
  End;
  ExpandLabel(CHs, 'finished', Nil, 0, 32, @FinKey);
  Hmac(@FinKey, 32, @Hh, 32, Vd);
  If Not SameBytes(@Vd, @THs[4], 32) Then
  Begin
    TlsAlert(51);
    TlsFail('Finished du client incorrect');
    Exit;
  End;
  HsDrop(L);
  TlsKeys(TRd, CAp);
  FillChar(HsSec, 32, 0); FillChar(Ms, 32, 0); FillChar(CAp, 32, 0); FillChar(SAp, 32, 0);
  Tls13 := True;
End;

{ poignee de main TLS 1.2 }
Function Tls12(M : PBytes; N, SidL : LongInt; Sid : PBytes; Ems, Reneg : Boolean; Var CRand : TB32) : Boolean;
Var Priv, Pub, Zero, Peer, SRand, Pms, Hh, Sr_, Ss : TB32; Ms : Array[0..47] Of Byte;
    Kb : Array[0..39] Of Byte; Seed : Array[0..63] Of Byte; Vd : Array[0..11] Of Byte;
    Body, Out_, Sig : TBuf; Prm : Array[0..99] Of Byte; K, Typ, L : LongInt;
Begin
  Tls12 := False;
  TVer := $0303;
  ShaInit(TTr);
  ShaUpd(TTr, M, N);
  BufInit(Body); BufInit(Out_); BufInit(Sig);
  RandFill(@SRand, 32);
  RandFill(@Priv, 32);
  For K := 0 To 31 Do Zero[K] := 0;
  Zero[0] := 9;
  X25519(Pub, Priv, Zero);
  { ServerHello }
  Put16B(Body, $0303);
  BufAddB(Body, @SRand, 32);
  BufAddC(Body, SidL);
  BufAddB(Body, Sid, SidL);
  Put16B(Body, $C02B);
  BufAddC(Body, 0);
  L := 6;
  If Ems Then L := L + 4;
  If Reneg Then L := L + 5;
  Put16B(Body, L);
  Put16B(Body, 11); Put16B(Body, 2); BufAddC(Body, 1); BufAddC(Body, 0);
  If Ems Then
  Begin
    Put16B(Body, 23); Put16B(Body, 0);
  End;
  If Reneg Then
  Begin
    Put16B(Body, $FF01); Put16B(Body, 1); BufAddC(Body, 0);
  End;
  HsMsg(Out_, 2, Body);
  { Certificate }
  Body.Len := 0;
  CertList(Body, False);
  HsMsg(Out_, 11, Body);
  { ServerKeyExchange : X25519, signe ECDSA-SHA256 }
  Prm[0] := 3; Prm[1] := 0; Prm[2] := $1D; Prm[3] := 32;
  For K := 0 To 31 Do Prm[4 + K] := Pub[K];
  Body.Len := 0;
  BufAddB(Body, @CRand, 32);
  BufAddB(Body, @SRand, 32);
  BufAddB(Body, @Prm, 36);
  Sha256(Body.P, Body.Len, Hh);
  EcSign(@CertKey, @Hh, @Sr_, @Ss);
  EcSigDer(@Sr_, @Ss, Sig);
  Body.Len := 0;
  BufAddB(Body, @Prm, 36);
  Put16B(Body, $0403);
  Put16B(Body, Sig.Len);
  BufAddB(Body, Sig.P, Sig.Len);
  HsMsg(Out_, 12, Body);
  { ServerHelloDone }
  Body.Len := 0;
  HsMsg(Out_, 14, Body);
  If Not HsFlush(Out_) Then
  Begin
    BufFree(Body); BufFree(Out_); BufFree(Sig);
    Exit;
  End;
  BufFree(Body); BufFree(Out_); BufFree(Sig);
  { ClientKeyExchange }
  If Not HsNext(Typ, L, False) Then Exit;
  If (Typ <> 16) Or (L <> 33) Or (THs[4] <> 32) Then
  Begin
    TlsAlert(10);
    TlsFail('ClientKeyExchange attendu');
    Exit;
  End;
  For K := 0 To 31 Do Peer[K] := THs[5 + K];
  ShaUpd(TTr, @THs, 4 + L);
  HsDrop(L);
  X25519(Pms, Priv, Peer);
  FillChar(Priv, 32, 0);
  K := 0;
  For L := 0 To 31 Do K := K Or Pms[L];
  If K = 0 Then
  Begin
    TlsAlert(47);
    TlsFail('cle X25519 du client invalide');
    Exit;
  End;
  If Ems Then
  Begin
    ShaFinal(TTr, Hh);
    Prf12(@Pms, 32, 'extended master secret', @Hh, 32, @Ms, 48);
  End
  Else
  Begin
    For K := 0 To 31 Do
    Begin
      Seed[K] := CRand[K]; Seed[32 + K] := SRand[K];
    End;
    Prf12(@Pms, 32, 'master secret', @Seed, 64, @Ms, 48);
  End;
  FillChar(Pms, 32, 0);
  For K := 0 To 31 Do
  Begin
    Seed[K] := SRand[K]; Seed[32 + K] := CRand[K];
  End;
  Prf12(@Ms, 48, 'key expansion', @Seed, 64, @Kb, 40);
  { cles : client 0..15, serveur 16..31, sel client 32..35, serveur 36..39 }
  For K := 0 To 11 Do Seed[K] := 0;
  For K := 0 To 3 Do Seed[K] := Kb[32 + K];
  GcmInit(TRd, @Kb[0], @Seed);
  For K := 0 To 3 Do Seed[K] := Kb[36 + K];
  GcmInit(TWr, @Kb[16], @Seed);
  FillChar(Kb, 40, 0);
  { ChangeCipherSpec puis Finished du client }
  If Not HsNext(Typ, L, True) Then Exit;
  If Typ <> 20 Then
  Begin
    TlsAlert(10);
    TlsFail('ChangeCipherSpec attendu');
    Exit;
  End;
  TRdOn := True; TRdSeq := 0;
  If Not HsNext(Typ, L, False) Then Exit;
  If (Typ <> 20) Or (L <> 12) Then
  Begin
    TlsAlert(10);
    TlsFail('Finished du client attendu');
    Exit;
  End;
  ShaFinal(TTr, Hh);
  Prf12(@Ms, 48, 'client finished', @Hh, 32, @Vd, 12);
  If Not SameBytes(@Vd, @THs[4], 12) Then
  Begin
    TlsAlert(51);
    TlsFail('Finished du client incorrect');
    Exit;
  End;
  ShaUpd(TTr, @THs, 16);
  HsDrop(L);
  { ChangeCipherSpec et Finished du serveur }
  K := 1;
  If Not RecSend(20, @K, 1) Then Exit;
  TWrOn := True; TWrSeq := 0;
  ShaFinal(TTr, Hh);
  Prf12(@Ms, 48, 'server finished', @Hh, 32, @Vd, 12);
  FillChar(Ms, 48, 0);
  Prm[0] := 20; Prm[1] := 0; Prm[2] := 0; Prm[3] := 12;
  For K := 0 To 11 Do Prm[4 + K] := Vd[K];
  If Not RecSend(22, @Prm, 16) Then Exit;
  Tls12 := True;
End;

{ poignee de main complete sur la socket S ; rend Faux (TErr) en cas
  d'echec }
Function TlsAccept(S : LongInt) : Boolean;
Var Typ, L, P, E, ET, EL, SidL, Ns, K, J, Q : LongInt; M : PBytes;
    Sid : Array[0..31] Of Byte; Peer, CRand : TB32;
    Has1301, HasC02B, HasV13, HasV12, HasKey, HasX25519, HasSig, Ems, Reneg : Boolean;
Begin
  TlsAccept := False;
  TSock := S;
  THsLen := 0; TPlPos := 0; TPlLen := 0;
  TRdOn := False; TWrOn := False; TEof := False; TFail := False; TErr := '';
  TVer := $0303;
  If Not HsNext(Typ, L, False) Then Exit;
  If (Typ <> 1) Or (L < 38) Then
  Begin
    TlsAlert(10);
    TlsFail('ClientHello attendu');
    Exit;
  End;
  M := @THs;
  P := 4;
  If G16B(M, P) < $0303 Then
  Begin
    TlsAlert(70);
    TlsFail('client trop ancien (SSL 3, TLS 1.0 ou 1.1 refuses)');
    Exit;
  End;
  For K := 0 To 31 Do CRand[K] := M^[P + 2 + K];
  P := P + 34;
  SidL := M^[P];
  If (SidL > 32) Or (P + 1 + SidL + 2 > 4 + L) Then
  Begin
    TlsAlert(50);
    TlsFail('ClientHello invalide');
    Exit;
  End;
  For K := 0 To SidL - 1 Do Sid[K] := M^[P + 1 + K];
  P := P + 1 + SidL;
  Ns := G16B(M, P);
  Has1301 := False; HasC02B := False; Reneg := False;
  If P + 2 + Ns > 4 + L Then
  Begin
    TlsAlert(50);
    TlsFail('ClientHello invalide');
    Exit;
  End;
  K := 0;
  While K + 1 < Ns Do
  Begin
    Q := G16B(M, P + 2 + K);
    If Q = $1301 Then Has1301 := True;
    If Q = $C02B Then HasC02B := True;
    If Q = $00FF Then Reneg := True;
    K := K + 2;
  End;
  P := P + 2 + Ns;
  If P >= 4 + L Then
  Begin
    TlsAlert(50);
    TlsFail('ClientHello invalide');
    Exit;
  End;
  P := P + 1 + M^[P];
  HasV13 := False; HasV12 := True; HasKey := False; HasX25519 := False; HasSig := False; Ems := False;
  If P + 2 <= 4 + L Then
  Begin
    E := P + 2;
    Q := MinI(P + 2 + G16B(M, P), 4 + L);
    While E + 4 <= Q Do
    Begin
      ET := G16B(M, E); EL := G16B(M, E + 2);
      If E + 4 + EL > Q Then Break;
      Case ET Of
        10 :
          Begin
            K := 2;
            While K + 1 < EL Do
            Begin
              If G16B(M, E + 4 + K) = $001D Then HasX25519 := True;
              K := K + 2;
            End;
          End;
        13 :
          Begin
            K := 2;
            While K + 1 < EL Do
            Begin
              If G16B(M, E + 4 + K) = $0403 Then HasSig := True;
              K := K + 2;
            End;
          End;
        23 : Ems := True;
        43 :
          Begin
            HasV12 := False;
            For K := 0 To (M^[E + 4] Div 2) - 1 Do
            Begin
              If G16B(M, E + 5 + K * 2) = $0304 Then HasV13 := True;
              If G16B(M, E + 5 + K * 2) = $0303 Then HasV12 := True;
            End;
          End;
        51 :
          Begin
            K := E + 6;
            While K + 4 <= E + 4 + EL Do
            Begin
              J := G16B(M, K + 2);
              If (G16B(M, K) = $001D) And (J = 32) And (K + 4 + 32 <= E + 4 + EL) Then
              Begin
                For J := 0 To 31 Do Peer[J] := M^[K + 4 + J];
                HasKey := True;
                J := 32;
              End;
              K := K + 4 + J;
            End;
          End;
        $FF01 : Reneg := True;
      End;
      E := E + 4 + EL;
    End;
  End;
  { ClientHello garde a part (transcription), retire du tampon }
  Move(THs[0], TCh[0], 4 + L);
  M := @TCh;
  HsDrop(L);
  If HasV13 And Has1301 And HasKey Then
  Begin
    TlsAccept := Tls13(M, 4 + L, SidL, @Sid, Peer);
    TPlPos := 0; TPlLen := 0; THsLen := 0;
    Exit;
  End;
  If HasV12 And HasC02B And HasX25519 And HasSig And Not HasV13 Then
  Begin
    TlsAccept := Tls12(M, 4 + L, SidL, @Sid, Ems, Reneg, CRand);
    TPlPos := 0; TPlLen := 0; THsLen := 0;
    Exit;
  End;
  If HasV12 And HasC02B And HasX25519 And HasSig And HasV13 And Not HasKey Then
  Begin
    { TLS 1.3 propose sans part X25519 (nouvel essai non gere) : TLS 1.2
      ne peut pas etre choisi (protection contre le declassement) }
    TlsAlert(40);
    TlsFail('client TLS 1.3 sans cle X25519');
    Exit;
  End;
  TlsAlert(40);
  TlsFail('aucune suite commune (TLS 1.2/1.3, AES-128-GCM, X25519, ECDSA)');
End;

{ donnees de l'application : lire au plus N octets (bloquant) ; 0 : fin }
Function TlsRead(P : PBytes; N : LongInt) : LongInt;
Var RT, RL, IT : LongInt;
Begin
  TlsRead := 0;
  While TPlPos >= TPlLen Do
  Begin
    If TFail Or TEof Then Exit;
    If Not RecPeek(RT, RL) Then Exit;
    IT := RecOpen(RT, RL);
    RecDrop(RL);
    If IT = 23 Then
    Begin
      TPlPos := 0;
    End
    Else If IT = 21 Then
    Begin
      TEof := True;
      TPlLen := 0;
      Exit;
    End
    Else If (IT = 22) And (TVer = $0304) Then
    Begin
      { messages d'apres la poignee de main (KeyUpdate non gere) }
      If (TPlLen > 0) And (TPl[0] = 24) Then
      Begin
        TlsFail('KeyUpdate non gere');
        Exit;
      End;
      TPlLen := 0;
    End
    Else
    Begin
      TlsFail('enregistrement inattendu');
      Exit;
    End;
  End;
  N := MinI(N, TPlLen - TPlPos);
  Move(TPl[TPlPos], P^[0], N);
  TPlPos := TPlPos + N;
  TlsRead := N;
End;

{ lire exactement N octets }
Function TlsReadAll(P : PBytes; N : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  TlsReadAll := False;
  K := 0;
  While K < N Do
  Begin
    R := TlsRead(@P^[K], N - K);
    If R <= 0 Then Exit;
    K := K + R;
  End;
  TlsReadAll := True;
End;

Function TlsWrite(P : PBytes; N : LongInt) : Boolean;
Var K, L : LongInt;
Begin
  TlsWrite := False;
  K := 0;
  While K < N Do
  Begin
    L := MinI(16000, N - K);
    If Not RecSend(23, @P^[K], L) Then Exit;
    K := K + L;
  End;
  TlsWrite := True;
End;

{ des donnees attendent-elles (dechiffrees, recues ou sur la socket) ? }
Function TlsPending(Ms : LongInt) : Boolean;
Begin
  If (TPlPos < TPlLen) Or (TRawLen > 0) Then TlsPending := True
  Else TlsPending := PWait(TSock, False, Ms);
End;

Procedure TlsClose;
Begin
  If Not TFail Then TlsAlert(0);
  FillChar(TRd, SizeOf(TRd), 0); FillChar(TWr, SizeOf(TWr), 0);
  FillChar(TPl, SizeOf(TPl), 0);
  TRdOn := False; TWrOn := False;
End;

{ ==================================================================== }
{ Dossier des donnees, reglages, comptes, journal, certificat           }
{ ==================================================================== }

Var
  DataDir : String[79];
  CfgPort, CfgIdleMin, CfgMaxFail, CfgLockMin, CfgScanMs : LongInt;
  CfgLog : Boolean;
  CfgPtrCli : Boolean;              { pointeur dessine par le client (demande 218) }
  CfgClip : Boolean;                { presse-papiers partage avec le client (demande 391) }
  CfgClipFiles : Boolean;           { ... et fichiers copies par le presse-papiers (demande 402) }
  CfgDrives : Boolean;              { lecteurs du client partages (demande 392) }
  CfgDrvRO : Boolean;               { ... en lecture seule }
  CfgDrvLet : LongInt;              { premiere lettre essayee (17 = R:) }
  NUsers : LongInt;
  UName : Array[0..MaxUsers - 1] Of String[20];
  UHash : Array[0..MaxUsers - 1] Of TB16;
  { journal recent (fenetre) }
  LogRing : Array[0..15] Of String[120];
  LogSeq : LongInt;
  { echecs par adresse }
  FailIp, FailN, FailT : Array[0..MaxIpTrack - 1] Of LongInt;

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('RDPSRV_DIR');
  If T <> '' Then
  Begin
    DataDir := T;
    If Not PIsDir(DataDir) Then PMkDir(DataDir);
    Exit;
  End;
  {$IFDEF OS2PC}
  DataDir := 'C:\RDPSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  If POpenWrite(DataDir + '\RDPSRV.TMP', False, H) Then
  Begin
    PClose(H);
    Dummy := Ord(PDelete(DataDir + '\RDPSRV.TMP'));
    Exit;
  End;
  DataDir := 'D:\RDPSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  {$ELSE}
  DataDir := 'rdpdata';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  H := 0;
  {$ENDIF}
End;

Procedure LogMsg(S : String);
Var H : LongInt; L : String;
Begin
  L := NowStr + ' ' + S;
  LogRing[LogSeq And 15] := Copy(L, 1, 120);
  Inc(LogSeq);
  {$IFNDEF OS2PC}
  WriteLn(L);
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Then Exit;
  If POpenWrite(DataDir + '\RDPSRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgIdleMin := 0; CfgMaxFail := 5; CfgLockMin := 5; CfgScanMs := 80;
  CfgLog := True;
  CfgPtrCli := True;
  CfgClip := True;
  CfgClipFiles := True;
  CfgDrives := True; CfgDrvRO := False; CfgDrvLet := 17;
End;

Procedure CfgLoad;
Var B : TBuf; K, P : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\RDPSRV.CFG', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos('=', L);
      If (P > 0) And (L[1] <> ';') Then
      Begin
        Key := UpStr(Trim(Copy(L, 1, P - 1))); V := Trim(Copy(L, P + 1, 255));
        If Key = 'PORT' Then CfgPort := SVal(V, DefPort)
        Else If Key = 'IDLEMINUTES' Then CfgIdleMin := SVal(V, 0)
        Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
        Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 5)
        Else If Key = 'SCANMS' Then CfgScanMs := SVal(V, 80)
        Else If Key = 'LOG' Then CfgLog := V <> '0'
        Else If Key = 'CLIENTPOINTER' Then CfgPtrCli := V <> '0'
        Else If Key = 'CLIPBOARD' Then CfgClip := V <> '0'
        Else If Key = 'CLIPBOARDFILES' Then CfgClipFiles := V <> '0'
        Else If Key = 'DRIVES' Then CfgDrives := V <> '0'
        Else If Key = 'DRIVESREADONLY' Then CfgDrvRO := V <> '0'
        Else If Key = 'DRIVELETTER' Then
        Begin
          If (Length(V) >= 1) And (UpCase(V[1]) >= 'D') And (UpCase(V[1]) <= 'Z') Then
            CfgDrvLet := Ord(UpCase(V[1])) - 65;
        End;
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgIdleMin < 0) Or (CfgIdleMin > 1440) Then CfgIdleMin := 0;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
  If (CfgScanMs < 30) Or (CfgScanMs > 2000) Then CfgScanMs := 80;
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur Bureau a distance d''OS/2-0 (RDPSRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'IdleMinutes=' + IStr(CfgIdleMin) + Crlf);
  BufAdd(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufAdd(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufAdd(B, 'ScanMs=' + IStr(CfgScanMs) + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  BufAdd(B, 'ClientPointer=' + IStr(Ord(CfgPtrCli)) + Crlf);
  BufAdd(B, 'Clipboard=' + IStr(Ord(CfgClip)) + Crlf);
  BufAdd(B, 'ClipboardFiles=' + IStr(Ord(CfgClipFiles)) + Crlf);
  BufAdd(B, 'Drives=' + IStr(Ord(CfgDrives)) + Crlf);
  BufAdd(B, 'DrivesReadOnly=' + IStr(Ord(CfgDrvRO)) + Crlf);
  BufAdd(B, 'DriveLetter=' + Chr(65 + CfgDrvLet) + Crlf);
  CfgSave := WriteFileBuf(DataDir + '\RDPSRV.CFG', B.P, B.Len);
  BufFree(B);
End;

{ --- comptes (RDPSRV.USR : nom:hachage NT en hexadecimal) --- }

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (UpCase(C) >= 'A') And (UpCase(C) <= 'F') Then HexVal := Ord(UpCase(C)) - 55
  Else HexVal := -1;
End;

Procedure UsersLoad;
Var B : TBuf; K, P, J, A, C : LongInt; L : String; Ok : Boolean;
Begin
  NUsers := 0;
  If Not ReadFileBuf(DataDir + '\RDPSRV.USR', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos(':', L);
      If (P > 1) And (P <= 21) And (Length(L) >= P + 32) And (NUsers < MaxUsers) Then
      Begin
        Ok := True;
        For J := 0 To 15 Do
        Begin
          A := HexVal(L[P + 1 + J * 2]); C := HexVal(L[P + 2 + J * 2]);
          If (A < 0) Or (C < 0) Then Ok := False Else UHash[NUsers][J] := A * 16 + C;
        End;
        If Ok Then
        Begin
          UName[NUsers] := Copy(L, 1, P - 1);
          Inc(NUsers);
        End;
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
End;

Function UsersSave : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufAdd(B, '; comptes du Serveur Bureau a distance : nom:hachage NT (MD4)' + Crlf);
  For K := 0 To NUsers - 1 Do BufAdd(B, UName[K] + ':' + HexBytes(@UHash[K], 16, '') + Crlf);
  UsersSave := WriteFileBuf(DataDir + '\RDPSRV.USR', B.P, B.Len);
  BufFree(B);
End;

Function UserFind(S : String) : LongInt;
Var K : LongInt;
Begin
  UserFind := -1;
  For K := 0 To NUsers - 1 Do If UpStr(UName[K]) = UpStr(S) Then UserFind := K;
End;

{ regle de Windows : 1 a 20 caracteres, espaces permis a l'interieur
  ("Jean Tremblay"), sans " / \ [ ] : ; | = , + * ? < > @ ni caracteres
  de controle ; pas seulement des points ou des espaces. Lettres
  accentuees refusees : le client les envoie en Unicode et le hachage
  NTLMv2 met le nom en majuscules (A..Z seulement ici). }
Function UserNameOk(S : String) : Boolean;
Var K : LongInt; Ok, Vis : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 20) And (S[1] <> ' ') And (S[Length(S)] <> ' ');
  Vis := False;
  For K := 1 To Length(S) Do
  Begin
    If (Ord(S[K]) < 32) Or (Ord(S[K]) > 126) Then Ok := False
    Else If S[K] In ['"', '/', '\', '[', ']', ':', ';', '|', '=', ',', '+', '*', '?', '<', '>', '@'] Then Ok := False;
    If (S[K] <> ' ') And (S[K] <> '.') Then Vis := True;
  End;
  UserNameOk := Ok And Vis;
End;

{ regle des mots de passe : 8 caracteres au moins, lettres et chiffres ;
  rend '' ou la raison du refus }
Function PasswordProblem(S : String) : String;
Var K : LongInt; L, D : Boolean;
Begin
  PasswordProblem := '';
  L := False; D := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] In ['A'..'Z', 'a'..'z'] Then L := True;
    If S[K] In ['0'..'9'] Then D := True;
  End;
  If Length(S) < 8 Then PasswordProblem := 'Le mot de passe doit avoir au moins 8 caract'#138'res.'
  Else If Length(S) > 64 Then PasswordProblem := 'Le mot de passe est trop long (64 caract'#138'res au plus).'
  Else If Not (L And D) Then PasswordProblem := 'Le mot de passe doit contenir des lettres et des chiffres.';
End;

{ creer ou changer un compte ; rend '' ou la raison du refus }
Function UserSet(Nm, Pw : String) : String;
Var K : LongInt; S : String;
Begin
  UserSet := '';
  Nm := Trim(Nm);
  If Not UserNameOk(Nm) Then
  Begin
    UserSet := 'Nom d''utilisateur invalide : 1 '#133' 20 caract'#138'res, espaces permis, sans accents ni ' +
               '" / \ [ ] : ; | = , + * ? < > @.';
    Exit;
  End;
  S := PasswordProblem(Pw);
  If S <> '' Then
  Begin
    UserSet := S;
    Exit;
  End;
  K := UserFind(Nm);
  If K < 0 Then
  Begin
    If NUsers >= MaxUsers Then
    Begin
      UserSet := 'Trop de comptes (' + IStr(MaxUsers) + ' au plus).';
      Exit;
    End;
    K := NUsers;
    Inc(NUsers);
  End;
  UName[K] := Nm;
  NtHash(Pw, UHash[K]);
  If Not UsersSave Then UserSet := 'Impossible d''enregistrer ' + DataDir + '\RDPSRV.USR.'
  Else LogMsg('Compte ' + Nm + ' enregistr'#130'.');
End;

Function UserDel(Nm : String) : Boolean;
Var K, J : LongInt;
Begin
  UserDel := False;
  Nm := Trim(Nm);
  K := UserFind(Nm);
  If K < 0 Then Exit;
  For J := K To NUsers - 2 Do
  Begin
    UName[J] := UName[J + 1]; UHash[J] := UHash[J + 1];
  End;
  Dec(NUsers);
  UserDel := UsersSave;
  LogMsg('Compte ' + Nm + ' supprim'#130'.');
End;

{ --- verrouillage des adresses apres des echecs --- }

Function IpLocked(Ip : LongInt) : Boolean;
Var K : LongInt;
Begin
  IpLocked := False;
  For K := 0 To MaxIpTrack - 1 Do
    If (FailIp[K] = Ip) And (FailN[K] >= CfgMaxFail) Then
    Begin
      If PTicks - FailT[K] < CfgLockMin * 60000 Then IpLocked := True
      Else FailN[K] := 0;
    End;
End;

Procedure IpFail(Ip : LongInt);
Var K, Best : LongInt;
Begin
  Best := -1;
  For K := 0 To MaxIpTrack - 1 Do If FailIp[K] = Ip Then Best := K;
  If Best < 0 Then
  Begin
    Best := 0;
    For K := 1 To MaxIpTrack - 1 Do If FailT[K] < FailT[Best] Then Best := K;
    FailIp[Best] := Ip; FailN[Best] := 0;
  End;
  Inc(FailN[Best]);
  FailT[Best] := PTicks;
  If FailN[Best] = CfgMaxFail Then
    LogMsg('Adresse ' + IpStr(Ip) + ' verrouill'#130'e ' + IStr(CfgLockMin) + ' min apr'#138's ' + IStr(CfgMaxFail) +
           ' '#130'checs.');
End;

Procedure IpOk(Ip : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxIpTrack - 1 Do If FailIp[K] = Ip Then FailN[K] := 0;
End;

{ --- certificat (RDPSRV.PEM : certificat puis cle EC) --- }

Procedure CertFinger;
Var H1 : TB20; H2 : TB32;
Begin
  Sha1(CertDer.P, CertDer.Len, H1);
  CertSha1 := HexBytes(@H1, 20, ':');
  Sha256(CertDer.P, CertDer.Len, H2);
  CertSha256 := HexBytes(@H2, 32, '');
End;

Function CertLoad : Boolean;
Var B, K : TBuf; P, I : LongInt; X, Y : Array[0..31] Of Byte; Nm : String;
Begin
  CertLoad := False;
  CertOk := False;
  Nm := DataDir + '\RDPSRV.PEM';
  If Not ReadFileBuf(Nm, B, 65536) Or (B.Len = 0) Then
  Begin
    BufFree(B);
    LogMsg('Cr'#130'ation du certificat auto-sign'#130' (ECDSA P-256)...');
    If Not CreateCertFile(Nm, 'OS2-ZERO', 0) Then
    Begin
      LogMsg('Impossible d'''#130'crire ' + Nm + '.');
      Exit;
    End;
    If Not ReadFileBuf(Nm, B, 65536) Then Exit;
  End;
  BufFree(CertDer);
  If Not PemBlock(B, 'CERTIFICATE', CertDer) Then
  Begin
    BufFree(B);
    Exit;
  End;
  If Not PemBlock(B, 'EC PRIVATE KEY', K) Then
  Begin
    BufFree(B);
    Exit;
  End;
  { SEQUENCE ( INTEGER 1, OCTET STRING (32) d, ... ) }
  P := -1;
  For I := 0 To K.Len - 37 Do
    If (P < 0) And (K.P^[I] = 2) And (K.P^[I + 1] = 1) And (K.P^[I + 2] = 1) And (K.P^[I + 3] = 4) And
       (K.P^[I + 4] = 32) Then P := I + 5;
  If P < 0 Then
  Begin
    BufFree(B); BufFree(K);
    Exit;
  End;
  For I := 0 To 31 Do CertKey[I] := K.P^[P + I];
  EcMulG(@CertKey, @X, @Y);
  CertPub[0] := 4;
  For I := 0 To 31 Do
  Begin
    CertPub[1 + I] := X[I]; CertPub[33 + I] := Y[I];
  End;
  BufFree(B); BufFree(K);
  CertFinger;
  CertOk := True;
  CertLoad := True;
End;

{ ==================================================================== }
{ NTLMv2 (serveur) et CredSSP (MS-CSSP)                                 }
{ ==================================================================== }

Const
  { UNICODE, REQUEST_TARGET, SIGN, SEAL, NTLM, ALWAYS_SIGN,
    EXTENDED_SESSIONSECURITY, VERSION, 128, KEY_EXCH, 56 }
  NtMask = LongInt($E2088235);
  NtName = 'OS2-ZERO';
  NtDns = 'os2-zero';

Var
  NtNeg, NtChal : Array[0..2047] Of Byte;
  NtNegLen, NtChalLen : LongInt;
  NtSrvCh : Array[0..7] Of Byte;
  NtFlags : LongInt;
  NtKeyX, NtCSign, NtSSign : TB16;
  NtCSeal, NtSSeal : TRc4;
  NtCSeq, NtSSeq : LongInt;
  NtUser, NtDom : String[64];
  NtUserIdx : LongInt;
  NtWhy : String;

Function IsNtlm(P : PBytes; O, N, Typ : LongInt) : Boolean;
Begin
  IsNtlm := (N >= 12) And (P^[O] = Ord('N')) And (P^[O + 1] = Ord('T')) And (P^[O + 2] = Ord('L')) And
            (P^[O + 3] = Ord('M')) And (P^[O + 4] = Ord('S')) And (P^[O + 5] = Ord('S')) And
            (P^[O + 6] = Ord('P')) And (P^[O + 7] = 0) And (G32(P, O + 8) = Typ);
End;

Procedure NtField(P : PBytes; F, Len, Ofs : LongInt);
Begin
  S16(P, F, Len); S16(P, F + 2, Len); S32(P, F + 4, Ofs);
End;

{ AV_PAIR }
Function AvPut(P : PBytes; O, Id : LongInt; S : String) : LongInt;
Begin
  S16(P, O, Id); S16(P, O + 2, Length(S) * 2);
  AvPut := 4 + Uni16(P, O + 4, S);
End;

{ heure FILETIME (100 ns depuis 1601) en 8 octets (petit-boutiste) }
Procedure FileTimeOf(U : LongInt; P : PBytes);
Var V : Array[0..7] Of LongInt; Acc : Array[0..10] Of LongInt; M : Array[0..2] Of LongInt;
    K, J, C, T : LongInt;
Begin
  { secondes depuis 1601 = secondes Unix + 11644473600 (2B6109100h) }
  V[0] := $00; V[1] := $91; V[2] := $10; V[3] := $B6; V[4] := $02; V[5] := 0; V[6] := 0; V[7] := 0;
  C := 0;
  For K := 0 To 7 Do
  Begin
    If K < 4 Then T := V[K] + ((U Shr (K * 8)) And 255) + C Else T := V[K] + C;
    V[K] := T And 255; C := T Shr 8;
  End;
  { fois 10 000 000 (989680h) }
  M[0] := $80; M[1] := $96; M[2] := $98;
  For K := 0 To 10 Do Acc[K] := 0;
  For K := 0 To 7 Do
    For J := 0 To 2 Do Acc[K + J] := Acc[K + J] + V[K] * M[J];
  C := 0;
  For K := 0 To 7 Do
  Begin
    T := Acc[K] + C;
    P^[K] := T And 255;
    C := T Shr 8;
  End;
End;

Procedure FileTime(P : PBytes);
Begin
  FileTimeOf(NowUnix, P);
End;

{ CHALLENGE (type 2) en reponse au NEGOTIATE (Neg, N) ; octets en Dst }
Function NtlmChallenge(Neg : PBytes; N : LongInt; Dst : PBytes) : LongInt;
Var P, TI, K : LongInt;
Begin
  NtNegLen := MinI(N, SizeOf(NtNeg));
  Move(Neg^[0], NtNeg, NtNegLen);
  NtFlags := (G32(Neg, 12) And NtMask) Or $00800000 Or $00020000 Or $200 Or 1;
  RandFill(@NtSrvCh, 8);
  Zero(Dst, 56);
  Dst^[0] := Ord('N'); Dst^[1] := Ord('T'); Dst^[2] := Ord('L'); Dst^[3] := Ord('M');
  Dst^[4] := Ord('S'); Dst^[5] := Ord('S'); Dst^[6] := Ord('P'); Dst^[7] := 0;
  S32(Dst, 8, 2);
  S32(Dst, 20, NtFlags);
  Move(NtSrvCh, Dst^[24], 8);
  { version : 6.1 (7601), revision 15 }
  Dst^[48] := 6; Dst^[49] := 1; S16(Dst, 50, 7601); Dst^[55] := 15;
  P := 56;
  K := Uni16(Dst, P, NtName);
  NtField(Dst, 12, K, P);
  P := P + K;
  TI := P;
  P := P + AvPut(Dst, P, 2, NtName);
  P := P + AvPut(Dst, P, 1, NtName);
  P := P + AvPut(Dst, P, 4, NtDns);
  P := P + AvPut(Dst, P, 3, NtDns);
  S16(Dst, P, 7); S16(Dst, P + 2, 8);
  FileTime(@Dst^[P + 4]);
  P := P + 12;
  S16(Dst, P, 0); S16(Dst, P + 2, 0);
  P := P + 4;
  NtField(Dst, 40, P - TI, TI);
  NtChalLen := P;
  Move(Dst^[0], NtChal, P);
  NtlmChallenge := P;
End;

{ cle derivee : MD5(cle exportee + constante + 0) }
Procedure NtKey(Magic : String; Var Out_ : TB16);
Var B : Array[0..99] Of Byte; K : LongInt;
Begin
  For K := 0 To 15 Do B[K] := NtKeyX[K];
  For K := 1 To Length(Magic) Do B[15 + K] := Ord(Magic[K]);
  B[16 + Length(Magic)] := 0;
  Md5Of(@B, 17 + Length(Magic), Out_);
End;

{ AUTHENTICATE (type 3) : verification NTLMv2 ; Vrai si le compte et
  le mot de passe sont bons (NtWhy : raison du refus) }
Function NtlmVerify(A : PBytes; N : LongInt) : Boolean;
Var NtL, NtO, DmL, DmO, UsL, UsO, KxL, KxO, P, Id, Ln, K, AvF : LongInt;
    NtV2, Proof, Base, Mic, Hash : TB16; U : Array[0..299] Of Byte; R : TRc4; Copy_ : PBytes;
    Known, HasMic : Boolean; Ck : TMd;
Begin
  NtlmVerify := False;
  NtWhy := 'message AUTHENTICATE invalide';
  If (N < 64) Or Not IsNtlm(A, 0, N, 3) Then Exit;
  NtL := G16(A, 20); NtO := G32(A, 24);
  DmL := G16(A, 28); DmO := G32(A, 32);
  UsL := G16(A, 36); UsO := G32(A, 40);
  KxL := G16(A, 52); KxO := G32(A, 56);
  If (NtO < 0) Or (NtO + NtL > N) Or (DmO < 0) Or (DmO + DmL > N) Or (UsO < 0) Or (UsO + UsL > N) Or
     (KxO < 0) Or (KxO + KxL > N) Or (UsL > 128) Or (DmL > 128) Then Exit;
  NtUser := UniStr(A, UsO, UsL);
  NtDom := UniStr(A, DmO, DmL);
  If NtL < 16 + 28 Then
  Begin
    NtWhy := 'NTLMv1 ou LM refus'#130' (NTLMv2 exig'#130')';
    Exit;
  End;
  If (NtFlags And $80000) = 0 Then
  Begin
    NtWhy := 'client sans s'#130'curit'#130' de session NTLM2';
    Exit;
  End;
  NtUserIdx := UserFind(NtUser);
  Known := NtUserIdx >= 0;
  If Known Then Hash := UHash[NtUserIdx] Else RandFill(@Hash, 16);
  K := Uni16(@U, 0, UpStr(NtUser));
  K := K + Uni16(@U, K, NtDom);
  HmacMd5(@Hash, 16, @U, K, Nil, 0, NtV2);
  HmacMd5(@NtV2, 16, @NtSrvCh, 8, @A^[NtO + 16], NtL - 16, Proof);
  If (Not Known) Or Not SameBytes(@Proof, @A^[NtO], 16) Then
  Begin
    NtWhy := 'nom d''utilisateur ou mot de passe incorrect';
    Exit;
  End;
  HmacMd5(@NtV2, 16, @Proof, 16, Nil, 0, Base);
  If ((NtFlags And $40000000) <> 0) And (KxL = 16) Then
  Begin
    Rc4Init(R, @Base, 16);
    Rc4(R, @A^[KxO], @NtKeyX, 16);
  End
  Else NtKeyX := Base;
  { MIC (MsvAvFlags bit 2) : integrite des trois messages }
  HasMic := False;
  P := NtO + 16 + 28;
  While P + 4 <= NtO + NtL Do
  Begin
    Id := G16(A, P); Ln := G16(A, P + 2);
    If Id = 0 Then Break;
    If (Id = 6) And (Ln = 4) And (P + 8 <= NtO + NtL) Then
    Begin
      AvF := G32(A, P + 4);
      If (AvF And 2) <> 0 Then HasMic := True;
    End;
    P := P + 4 + Ln;
  End;
  If HasMic Then
  Begin
    If N < 88 Then Exit;
    GetMem(Copy_, N);
    Move(A^[0], Copy_^[0], N);
    For K := 72 To 87 Do Copy_^[K] := 0;
    { HMAC-MD5 de trois messages : cle de 16 octets }
    For K := 0 To 15 Do U[K] := NtKeyX[K];
    MdInit(Ck, False);
    For K := 0 To 63 Do
      If K < 16 Then U[64 + K] := U[K] Xor $36 Else U[64 + K] := $36;
    MdAdd(Ck, @U[64], 64);
    MdAdd(Ck, @NtNeg, NtNegLen);
    MdAdd(Ck, @NtChal, NtChalLen);
    MdAdd(Ck, Copy_, N);
    MdDone(Ck, Mic);
    For K := 0 To 63 Do U[64 + K] := U[64 + K] Xor ($36 Xor $5C);
    MdInit(Ck, False);
    MdAdd(Ck, @U[64], 64);
    MdAdd(Ck, @Mic, 16);
    MdDone(Ck, Mic);
    FreeMem(Copy_, N);
    If Not SameBytes(@Mic, @A^[72], 16) Then
    Begin
      NtWhy := 'MIC NTLM incorrect (messages alt'#130'r'#130's)';
      Exit;
    End;
  End;
  NtKey('session key to client-to-server signing key magic constant', NtCSign);
  NtKey('session key to server-to-client signing key magic constant', NtSSign);
  NtKey('session key to client-to-server sealing key magic constant', Mic);
  Rc4Init(NtCSeal, @Mic, 16);
  NtKey('session key to server-to-client sealing key magic constant', Mic);
  Rc4Init(NtSSeal, @Mic, 16);
  NtCSeq := 0; NtSSeq := 0;
  FillChar(NtV2, 16, 0); FillChar(Base, 16, 0); FillChar(Hash, 16, 0);
  NtWhy := '';
  NtlmVerify := True;
End;

{ desceller un message du client (signature de 16 octets puis donnees) }
Function NtUnseal(Src : PBytes; N : LongInt; Dst : PBytes; Var DN : LongInt) : Boolean;
Var Chk : Array[0..7] Of Byte; Mac : TB16; Sq : Array[0..3] Of Byte;
Begin
  NtUnseal := False;
  DN := N - 16;
  If (DN < 0) Or (G32(Src, 0) <> 1) Then Exit;
  Rc4(NtCSeal, @Src^[16], Dst, DN);
  Rc4(NtCSeal, @Src^[4], @Chk, 8);
  S32(@Sq, 0, NtCSeq);
  HmacMd5(@NtCSign, 16, @Sq, 4, Dst, DN, Mac);
  If (G32(Src, 12) <> NtCSeq) Or Not SameBytes(@Mac, @Chk, 8) Then Exit;
  Inc(NtCSeq);
  NtUnseal := True;
End;

Function NtSeal(Src : PBytes; N : LongInt; Dst : PBytes) : LongInt;
Var Mac : TB16; Sq : Array[0..3] Of Byte;
Begin
  S32(@Sq, 0, NtSSeq);
  HmacMd5(@NtSSign, 16, @Sq, 4, Src, N, Mac);
  Rc4(NtSSeal, Src, @Dst^[16], N);
  S32(Dst, 0, 1);
  Rc4(NtSSeal, @Mac, @Dst^[4], 8);
  S32(Dst, 12, NtSSeq);
  Inc(NtSSeq);
  NtSeal := N + 16;
End;

{ --- DER : lecture d'un TLV en P[O] (fin E) --- }
Function DerAt(P : PBytes; O, E : LongInt; Var Tag, Len, Hl : LongInt) : Boolean;
Var L, K, I : LongInt;
Begin
  DerAt := False;
  If O + 2 > E Then Exit;
  Tag := P^[O];
  L := P^[O + 1];
  Hl := 2;
  If L >= $80 Then
  Begin
    K := L And $7F;
    If (K < 1) Or (K > 3) Or (O + 2 + K > E) Then Exit;
    L := 0;
    For I := 1 To K Do L := (L Shl 8) Or P^[O + 1 + I];
    Hl := 2 + K;
  End;
  If O + Hl + L > E Then Exit;
  Len := L;
  DerAt := True;
End;

{ contenu du champ [Tag] (A0..A5) d'un TSRequest (P, N) }
Function TsField(P : PBytes; N, Want : LongInt; Var Ofs, Len : LongInt) : Boolean;
Var O, E, T, L, H : LongInt;
Begin
  TsField := False;
  If Not DerAt(P, 0, N, T, L, H) Or (T <> $30) Then Exit;
  O := H; E := H + L;
  While O < E Do
  Begin
    If Not DerAt(P, O, E, T, L, H) Then Exit;
    If T = Want Then
    Begin
      Ofs := O + H; Len := L;
      TsField := True;
      Exit;
    End;
    O := O + H + L;
  End;
End;

{ contenu de l'OCTET STRING en P[O] (E : fin) }
Function OctetAt(P : PBytes; O, E : LongInt; Var Ofs, Len : LongInt) : Boolean;
Var T, H : LongInt;
Begin
  OctetAt := DerAt(P, O, E, T, Len, H) And (T = 4);
  Ofs := O + H;
End;

{ jeton NTLM d'un TSRequest (negoTokens [1] SEQUENCE OF SEQUENCE ([0] OCTET STRING)) }
Function TsToken(P : PBytes; N : LongInt; Var Ofs, Len : LongInt) : Boolean;
Var O, L, T, H, E : LongInt;
Begin
  TsToken := False;
  If Not TsField(P, N, $A1, O, L) Then Exit;
  E := O + L;
  If Not DerAt(P, O, E, T, L, H) Or (T <> $30) Then Exit;
  O := O + H;
  If Not DerAt(P, O, E, T, L, H) Or (T <> $30) Then Exit;
  O := O + H;
  If Not DerAt(P, O, E, T, L, H) Or (T <> $A0) Then Exit;
  O := O + H;
  TsToken := OctetAt(P, O, E, Ofs, Len);
End;

Function TsVersion(P : PBytes; N : LongInt) : LongInt;
Var O, L, T, Ln, H, V, K : LongInt;
Begin
  TsVersion := 2;
  If Not TsField(P, N, $A0, O, L) Then Exit;
  If Not DerAt(P, O, O + L, T, Ln, H) Or (T <> 2) Or (Ln < 1) Or (Ln > 4) Then Exit;
  V := 0;
  For K := 0 To Ln - 1 Do V := (V Shl 8) Or P^[O + H + K];
  TsVersion := V;
End;

{ TSRequest : version, jeton, pubKeyAuth, errorCode (0 : absent) }
Procedure TsBuild(Var Out_ : TBuf; Ver : LongInt; Tok : PBytes; TokN : LongInt; Pub : PBytes; PubN,
                  Err : LongInt);
Var A, B, C : TBuf;
Begin
  BufInit(A); BufInit(B); BufInit(C);
  B.Len := 0;
  BufAddC(B, 2); BufAddC(B, 1); BufAddC(B, Ver);
  DerWrap(A, $A0, B);
  If TokN > 0 Then
  Begin
    B.Len := 0; C.Len := 0;
    DerHdr(B, 4, TokN); BufAddB(B, Tok, TokN);
    DerWrap(C, $A0, B);
    B.Len := 0; DerWrap(B, $30, C);
    C.Len := 0; DerWrap(C, $30, B);
    DerWrap(A, $A1, C);
  End;
  If PubN > 0 Then
  Begin
    B.Len := 0;
    DerHdr(B, 4, PubN); BufAddB(B, Pub, PubN);
    DerWrap(A, $A3, B);
  End;
  If Err <> 0 Then
  Begin
    B.Len := 0;
    BufAddC(B, 2); BufAddC(B, 4);
    BufAddC(B, (Err Shr 24) And 255); BufAddC(B, (Err Shr 16) And 255);
    BufAddC(B, (Err Shr 8) And 255); BufAddC(B, Err And 255);
    DerWrap(A, $A4, B);
  End;
  Out_.Len := 0;
  DerWrap(Out_, $30, A);
  BufFree(A); BufFree(B); BufFree(C);
End;

{ lire un TSRequest (DER) sur TLS }
Function TsRecv(Var B : TBuf) : Boolean;
Var H : Array[0..5] Of Byte; L, K, I : LongInt;
Begin
  TsRecv := False;
  B.Len := 0;
  If Not TlsReadAll(@H, 2) Then Exit;
  If H[0] <> $30 Then Exit;
  L := H[1]; K := 0;
  If L >= $80 Then
  Begin
    K := L And $7F;
    If (K < 1) Or (K > 3) Then Exit;
    If Not TlsReadAll(@H[2], K) Then Exit;
    L := 0;
    For I := 0 To K - 1 Do L := (L Shl 8) Or H[2 + I];
  End;
  If L > 16384 Then Exit;
  If Not BufGrow(B, 2 + K + L) Then Exit;
  Move(H, B.P^[0], 2 + K);
  If Not TlsReadAll(@B.P^[2 + K], L) Then Exit;
  B.Len := 2 + K + L;
  TsRecv := True;
End;

Function TsSend(Var B : TBuf) : Boolean;
Begin
  TsSend := TlsWrite(B.P, B.Len);
End;

{ condensat de liaison de CredSSP (version 5 et plus) }
Procedure CredHash(Magic : String; Nonce : PBytes; Var Out_ : TB32);
Var C : TSha; Zb : Array[0..0] Of Byte;
Begin
  ShaInit(C);
  ShaStr(C, Magic);
  Zb[0] := 0;
  ShaUpd(C, @Zb, 1);
  ShaUpd(C, Nonce, 32);
  ShaUpd(C, @CertPub, 65);
  ShaFinal(C, Out_);
End;

Var
  NlaUser : String[64];

{ TSPasswordCreds dans l'OCTET STRING en P[O..E) : utilisateur, mot de passe }
Procedure CredsParse(P : PBytes; O, E : LongInt; Var User, Pw : String);
Var PO, PN, T, L, H, F, FE, NO, NN : LongInt;
Begin
  If Not OctetAt(P, O, E, PO, PN) Then Exit;
  If Not DerAt(P, PO, PO + PN, T, L, H) Or (T <> $30) Then Exit;
  F := PO + H; FE := PO + H + L;
  While F < FE Do
  Begin
    If Not DerAt(P, F, FE, T, L, H) Then Exit;
    If OctetAt(P, F + H, F + H + L, NO, NN) Then
    Begin
      If T = $A1 Then User := UniStr(P, NO, NN);
      If T = $A2 Then Pw := UniStr(P, NO, NN);
    End;
    F := F + H + L;
  End;
End;

{ CredSSP complet : NEGOTIATE, CHALLENGE, AUTHENTICATE + pubKeyAuth,
  pubKeyAuth du serveur, TSCredentials ; Vrai si le client est
  authentifie (NlaUser) ; NtWhy : raison du refus }
Function NlaAccept : Boolean;
Var B, O : TBuf; Ver, TokO, TokN, PO, PN, NO, NN, DN, K, T, L, H, E, Q : LongInt;
    Tmp : Array[0..2047] Of Byte; Hh : TB32; Nonce : Array[0..31] Of Byte; HasNonce : Boolean;
    User, Pw : String; PwH : TB16;
Begin
  NlaAccept := False;
  NtWhy := 'CredSSP interrompu';
  BufInit(B); BufInit(O);
  { NEGOTIATE }
  If Not TsRecv(B) Then
  Begin
    BufFree(B);
    Exit;
  End;
  Ver := TsVersion(B.P, B.Len);
  If Ver > 6 Then Ver := 6;
  If Ver < 2 Then Ver := 2;
  If Not TsToken(B.P, B.Len, TokO, TokN) Or Not IsNtlm(B.P, TokO, TokN, 1) Or (TokN > 1024) Then
  Begin
    NtWhy := 'jeton NTLM attendu (SPNEGO et Kerberos non g'#130'r'#130's)';
    BufFree(B);
    Exit;
  End;
  K := NtlmChallenge(@B.P^[TokO], TokN, @Tmp);
  TsBuild(O, Ver, @Tmp, K, Nil, 0, 0);
  If Not TsSend(O) Then
  Begin
    BufFree(B); BufFree(O);
    Exit;
  End;
  { AUTHENTICATE, pubKeyAuth, clientNonce }
  If Not TsRecv(B) Then
  Begin
    BufFree(B); BufFree(O);
    Exit;
  End;
  If Not TsToken(B.P, B.Len, TokO, TokN) Or Not NtlmVerify(@B.P^[TokO], TokN) Then
  Begin
    NlaUser := NtUser;
    If Ver >= 3 Then
    Begin
      TsBuild(O, Ver, Nil, 0, Nil, 0, LongInt($C000006D));
      Dummy := Ord(TsSend(O));
    End;
    BufFree(B); BufFree(O);
    Exit;
  End;
  NlaUser := UName[NtUserIdx];
  If Not TsField(B.P, B.Len, $A3, PO, PN) Or Not OctetAt(B.P, PO, PO + PN, PO, PN) Or (PN > 1024) Then
  Begin
    NtWhy := 'pubKeyAuth absent';
    BufFree(B); BufFree(O);
    Exit;
  End;
  HasNonce := False;
  If (Ver >= 5) And TsField(B.P, B.Len, $A5, NO, NN) And OctetAt(B.P, NO, NO + NN, NO, NN) And (NN = 32) Then
  Begin
    For K := 0 To 31 Do Nonce[K] := B.P^[NO + K];
    HasNonce := True;
  End;
  If Not NtUnseal(@B.P^[PO], PN, @Tmp, DN) Then
  Begin
    NtWhy := 'pubKeyAuth illisible';
    BufFree(B); BufFree(O);
    Exit;
  End;
  If HasNonce Then
  Begin
    CredHash('CredSSP Client-To-Server Binding Hash', @Nonce, Hh);
    If (DN <> 32) Or Not SameBytes(@Hh, @Tmp, 32) Then
    Begin
      NtWhy := 'cl'#130' publique du serveur diff'#130'rente (intermediaire ?)';
      BufFree(B); BufFree(O);
      Exit;
    End;
    CredHash('CredSSP Server-To-Client Binding Hash', @Nonce, Hh);
    K := NtSeal(@Hh, 32, @Tmp);
  End
  Else
  Begin
    If (DN <> 65) Or Not SameBytes(@CertPub, @Tmp, 65) Then
    Begin
      NtWhy := 'cl'#130' publique du serveur diff'#130'rente (intermediaire ?)';
      BufFree(B); BufFree(O);
      Exit;
    End;
    Tmp[1024] := CertPub[0] + 1;
    Move(CertPub[1], Tmp[1025], 64);
    K := NtSeal(@Tmp[1024], 65, @Tmp);
  End;
  TsBuild(O, Ver, Nil, 0, @Tmp, K, 0);
  If Not TsSend(O) Then
  Begin
    BufFree(B); BufFree(O);
    Exit;
  End;
  { TSCredentials }
  If Not TsRecv(B) Then
  Begin
    NtWhy := 'TSCredentials non recus';
    BufFree(B); BufFree(O);
    Exit;
  End;
  If Not TsField(B.P, B.Len, $A2, PO, PN) Or Not OctetAt(B.P, PO, PO + PN, PO, PN) Or (PN > 2048) Or
     Not NtUnseal(@B.P^[PO], PN, @Tmp, DN) Then
  Begin
    NtWhy := 'TSCredentials illisibles';
    BufFree(B); BufFree(O);
    Exit;
  End;
  BufFree(B); BufFree(O);
  { SEQUENCE ([0] credType, [1] OCTET STRING (TSPasswordCreds)) }
  User := ''; Pw := '';
  If DerAt(@Tmp, 0, DN, T, L, H) And (T = $30) Then
  Begin
    Q := H; E := H + L;
    K := -1;
    While Q < E Do
    Begin
      If Not DerAt(@Tmp, Q, E, T, NN, NO) Then Break;
      If T = $A0 Then
      Begin
        If (NN = 3) And (Tmp[Q + NO] = 2) Then K := Tmp[Q + NO + 2];
      End
      Else If (T = $A1) And (K = 1) Then CredsParse(@Tmp, Q + NO, Q + NO + NN, User, Pw);
      Q := Q + NO + NN;
    End;
  End;
  FillChar(Tmp, SizeOf(Tmp), 0);
  K := Pos('\', User);
  If K > 0 Then User := Copy(User, K + 1, 255);
  K := Pos('@', User);
  If K > 0 Then User := Copy(User, 1, K - 1);
  NtHash(Pw, PwH);
  FillChar(Pw, SizeOf(Pw), 0);
  If (UpStr(User) <> UpStr(NlaUser)) Or Not SameBytes(@PwH, @UHash[NtUserIdx], 16) Then
  Begin
    NtWhy := 'TSCredentials diff'#130'rents du compte authentifi'#130;
    Exit;
  End;
  NtWhy := '';
  NlaAccept := True;
End;

{ ==================================================================== }
{ Ecran et entrees : interface avec le systeme (partie suivante)        }
{ ==================================================================== }

Var
  ScrW, ScrH : LongInt;            { taille de l'ecran }
  ScrBits : LongInt;               { 4 (VGA, index), 8, 15, 16, 24, 32 }
  ScrBpp : LongInt;                { octets par pel dans la memoire }
  ScrPitch : LongInt;              { octets par ligne }
  ScrBase : PBytes;                { premiere ligne (en haut) }
  ScrSrc : PBytes;                 { image examinee : ScrBase, ou image d'une
                                     session plein ecran (demande 405) }
  ScrPal : Array[0..255] Of LongInt;   { RVB (4 et 8 bits) }

Function ScrOpen : Boolean; Forward;
Procedure ScrClose; Forward;
Procedure InjKey(Sc : LongInt; Ext, Up : Boolean); Forward;
Procedure InjMouse(X, Y, Btn, Wheel : LongInt); Forward;
Procedure InjSync(Toggle : LongInt); Forward;
Procedure InjReleaseAll; Forward;
Function ScrMoved : Boolean; Forward;
{ pointeur de la souris tel que PM le dessine (WINQUERYPTRSPRITE de
  PMWIN.DLL ; essai sous Linux : fleche fixe) : description en SprInfo,
  pels gardes sous le pointeur en SprE ; rend Faux sans pointeur }
Function SprQuery : Boolean; Forward;

Const
  SprMax = 7168;                   { 7 lutins de 32 x 32 (pointeur et trainee) }

Var
  SrvListen : LongInt;
  { demande 218 : pointeur dessine par le client RDP }
  SprInfo : Array[0..71] Of LongInt;
  SprE : Array[0..SprMax * 3 - 1] Of LongInt;      { x, ligne, valeur }
  SprNext : Array[0..SprMax - 1] Of LongInt;
  SprRow : Array[0..4095] Of LongInt;               { premiere entree de la ligne, -1 : aucune }
  SprCnt : LongInt;

{ ==================================================================== }
{ RDP (MS-RDPBCGR) : X.224, MCS et GCC, licence, activation, mises a    }
{ jour de l'ecran (bitmaps RLE de 16 bits), entrees                     }
{ ==================================================================== }

Const
  IoChan = 1003;
  SrvChan = 1002;
  ShareId = $000103EA;

Var
  Pdu : Array[0..PduCap - 1] Of Byte;
  Tx : Array[0..65599] Of Byte;
  Fp : Array[0..16383] Of Byte;    { mise a jour du chemin rapide en preparation }
  FpLen, FpRects, FpCnt : LongInt;
  ReqProto, CliW, CliH, CliLayout, CliBuild : LongInt;
  CliName : String[32];
  InfoUser, InfoDom : String[64];
  NChan : LongInt;
  ChanIds : Array[0..30] Of LongInt;
  { noms et options des canaux virtuels demandes (CS_NET) : le canal
    "cliprdr" porte le presse-papiers (demande 391), "rdpdr" les
    lecteurs du client (demande 392) }
  ChanNames : Array[0..30] Of String[8];
  ChanOpts : Array[0..30] Of LongInt;
  ClipChan, ClipOpt : LongInt;         { canal "cliprdr" (0 : absent) et ses options }
  DrChan, DrOpt : LongInt;             { canal "rdpdr" : lecteurs du client (demande 392) }
  UserChan : LongInt;
  FastOut, NoBmpHdr, Active, Suppress, InfoSeen : Boolean;
  MouBtn, MouX, MouY : LongInt;
  { pointeur du client (demande 218) : capacites du client (Pointer
    Capability Set), pointeur dessine par le client pendant la session,
    forme envoyee et cache des formes chez le client }
  CliColorPtr, CliPtrCache : LongInt;
  PtrCli, PtrSentVis : Boolean;
  PtrSentKey, PtrNSlot, PtrNext, PtrSent, PtrCached : LongInt;
  PtrKeys : Array[0..15] Of LongInt;
  { image precedente (meme format que l'ecran) }
  Prev : PBytes;
  PrevSize : LongInt;
  FullRefresh : Boolean;
  { tuile : pels de 16 bits (lignes de bas en haut), code RLE }
  TilePx : Array[0..TileSz * TileSz - 1] Of Word;
  TileRle : Array[0..TileSz * TileSz * 3 + 64] Of Byte;
  { etat de la session (fenetre) }
  SessOn : Boolean;
  SessIp, SessT0, SessLast : LongInt;
  SessUser : String[64];
  SessClient : String[40];
  SessTls : String[40];
  SessOut, SessIn, SessFrames : LongInt;
  StatConn, StatFail, StatRefused : LongInt;
  KickNow : Boolean;
  RdpWhy : String;

{ --- lecture d'une PDU : 1 TPKT (X.224), 2 chemin rapide, 0 fin --- }
Function ReadPdu(Var Len : LongInt) : LongInt;
Var L : LongInt;
Begin
  ReadPdu := 0; Len := 0;
  If Not TlsReadAll(@Pdu, 1) Then Exit;
  If Pdu[0] = 3 Then
  Begin
    If Not TlsReadAll(@Pdu[1], 3) Then Exit;
    L := G16B(@Pdu, 2);
    If (L < 7) Or (L > 65535) Then Exit;
    If Not TlsReadAll(@Pdu[4], L - 4) Then Exit;
    Len := L;
    ReadPdu := 1;
    Exit;
  End;
  If (Pdu[0] And 3) <> 0 Then Exit;
  If Not TlsReadAll(@Pdu[1], 1) Then Exit;
  L := Pdu[1];
  If (L And $80) <> 0 Then
  Begin
    If Not TlsReadAll(@Pdu[2], 1) Then Exit;
    L := ((L And $7F) Shl 8) Or Pdu[2];
    If (L < 3) Or Not TlsReadAll(@Pdu[3], L - 3) Then Exit;
  End
  Else If (L < 2) Or Not TlsReadAll(@Pdu[2], L - 2) Then Exit;
  Len := L;
  ReadPdu := 2;
End;

{ lecture sans TLS (X.224 Connection Request, avant la poignee de main) }
Function RawReadAll(P : PBytes; N : LongInt) : Boolean;
Var K : LongInt;
Begin
  RawReadAll := False;
  While TRawLen < N Do If Not NetFill Then Exit;
  Move(TRaw[0], P^[0], N);
  K := TRawLen - N;
  If K > 0 Then Move(TRaw[N], TRaw[0], K);
  TRawLen := K;
  RawReadAll := True;
End;

{ TPKT et X.224 (donnees) autour de N octets deja places en Tx + 7 }
Function SendTpkt(N : LongInt) : Boolean;
Begin
  Tx[0] := 3; Tx[1] := 0; S16B(@Tx, 2, N + 7);
  Tx[4] := 2; Tx[5] := $F0; Tx[6] := $80;
  SendTpkt := TlsWrite(@Tx, N + 7);
End;

{ MCS Send Data Indication sur Chan : contenu (N octets) en Tx + 15 }
Function SendMcs(Chan, N : LongInt) : Boolean;
Begin
  Tx[7] := $68;
  S16B(@Tx, 8, SrvChan - 1001);
  S16B(@Tx, 10, Chan);
  Tx[12] := $70;
  Tx[13] := $80 Or ((N Shr 8) And $7F); Tx[14] := N And 255;
  SendMcs := SendTpkt(N + 8);
End;

{ PDU de donnees (Share Data) de type Typ2 : contenu de N octets en Tx + 33 }
Function SendData(Typ2, N : LongInt) : Boolean;
Begin
  S16(@Tx, 15, N + 18); S16(@Tx, 17, $17); S16(@Tx, 19, SrvChan);
  S32(@Tx, 21, ShareId); Tx[25] := 0; Tx[26] := 1;
  S16(@Tx, 27, N + 4); Tx[29] := Typ2; Tx[30] := 0; S16(@Tx, 31, 0);
  SendData := SendMcs(IoChan, N + 18);
End;

{ --- X.224 : negociation de la securite --- }

Function X224Accept(Var Why : String) : Boolean;
Var L, P, E : LongInt;
Begin
  X224Accept := False;
  Why := 'pas de demande X.224';
  If Not RawReadAll(@Pdu, 4) Then Exit;
  If Pdu[0] <> 3 Then
  Begin
    Why := 'ce n''est pas un client RDP';
    Exit;
  End;
  L := G16B(@Pdu, 2);
  If (L < 11) Or (L > 2048) Then Exit;
  If Not RawReadAll(@Pdu[4], L - 4) Then Exit;
  If (Pdu[5] And $F0) <> $E0 Then Exit;
  ReqProto := 0;
  P := 11; E := L;
  { cookie (mstshash) ou jeton de routage : jusqu'a CR LF }
  If (P + 1 < E) And (Pdu[P] = Ord('C')) Then
  Begin
    While (P + 1 < E) And Not ((Pdu[P] = 13) And (Pdu[P + 1] = 10)) Do Inc(P);
    P := P + 2;
  End;
  If (P + 8 <= E) And (Pdu[P] = 1) Then ReqProto := G32(@Pdu, P + 4);
  { reponse : Connection Confirm }
  Tx[0] := 3; Tx[1] := 0; S16B(@Tx, 2, 19);
  Tx[4] := 14; Tx[5] := $D0; S16B(@Tx, 6, 0); S16B(@Tx, 8, $1234); Tx[10] := 0;
  If (ReqProto And 2) = 0 Then
  Begin
    { RDP_NEG_FAILURE : HYBRID_REQUIRED_BY_SERVER }
    Tx[11] := 3; Tx[12] := 0; S16(@Tx, 13, 8); S32(@Tx, 15, 5);
    Dummy := Ord(NetSendAll(@Tx, 19));
    If (ReqProto And 1) <> 0 Then Why := 'client sans NLA (TLS seul refus'#130')'
    Else Why := 'client sans TLS ni NLA (s'#130'curit'#130' RDP d''origine refus'#130'e)';
    Exit;
  End;
  { RDP_NEG_RSP : PROTOCOL_HYBRID ; EXTENDED_CLIENT_DATA_SUPPORTED }
  Tx[11] := 2; Tx[12] := 1; S16(@Tx, 13, 8); S32(@Tx, 15, 2);
  X224Accept := NetSendAll(@Tx, 19);
End;

{ --- MCS Connect Initial / Response (BER) et GCC (PER) --- }

{ lire un en-tete BER en P (etiquette sur 1 ou 2 octets) }
Function BerAt(P, E : LongInt; Var Tag, Len, Hl : LongInt) : Boolean;
Var L, K, I, H : LongInt;
Begin
  BerAt := False;
  If P + 2 > E Then Exit;
  Tag := Pdu[P]; H := 1;
  If (Tag And $1F) = $1F Then
  Begin
    Tag := (Tag Shl 8) Or Pdu[P + 1]; H := 2;
  End;
  If P + H + 1 > E Then Exit;
  L := Pdu[P + H];
  Inc(H);
  If L >= $80 Then
  Begin
    K := L And $7F;
    If (K < 1) Or (K > 3) Or (P + H + K > E) Then Exit;
    L := 0;
    For I := 0 To K - 1 Do L := (L Shl 8) Or Pdu[P + H + I];
    H := H + K;
  End;
  If P + H + L > E Then Exit;
  Len := L; Hl := H;
  BerAt := True;
End;

Function ConnectInitial(N : LongInt) : Boolean;
Var P, E, T, L, H, K, Bt, Bl, Q, C, I, Ch : LongInt;
Begin
  ConnectInitial := False;
  If Not BerAt(7, N, T, L, H) Or (T <> $7F65) Then Exit;
  P := 7 + H; E := P + L;
  { callingDomainSelector, calledDomainSelector, upwardFlag, 3 x DomainParameters, userData }
  For K := 1 To 6 Do
  Begin
    If Not BerAt(P, E, T, L, H) Then Exit;
    P := P + H + L;
  End;
  If Not BerAt(P, E, T, L, H) Or (T <> 4) Then Exit;
  P := P + H; E := P + L;
  { GCC Conference Create Request : cle "Duca" puis longueur PER }
  Q := -1;
  For K := P To E - 5 Do
    If (Q < 0) And (Pdu[K] = $44) And (Pdu[K + 1] = $75) And (Pdu[K + 2] = $63) And (Pdu[K + 3] = $61) Then Q := K + 4;
  If Q < 0 Then Exit;
  If (Pdu[Q] And $80) <> 0 Then Q := Q + 2 Else Q := Q + 1;
  CliW := 1024; CliH := 768; CliLayout := $409; CliName := ''; NChan := 0;
  While Q + 4 <= E Do
  Begin
    Bt := G16(@Pdu, Q); Bl := G16(@Pdu, Q + 2);
    If (Bl < 4) Or (Q + Bl > E) Then Break;
    If (Bt = $C001) And (Bl >= 56) Then
    Begin
      CliW := G16(@Pdu, Q + 8); CliH := G16(@Pdu, Q + 10);
      CliLayout := G32(@Pdu, Q + 16); CliBuild := G32(@Pdu, Q + 20);
      CliName := UniStr(@Pdu, Q + 24, 30);
      K := Pos(#0, CliName);
      If K > 0 Then CliName := Copy(CliName, 1, K - 1);
    End
    Else If (Bt = $C003) And (Bl >= 8) Then
    Begin
      C := G32(@Pdu, Q + 4);
      If C > 30 Then C := 30;
      If 8 + C * 12 <= Bl Then NChan := C;
      For K := 0 To NChan - 1 Do
      Begin
        ChanNames[K] := '';
        I := 0;
        While (I < 8) And (Pdu[Q + 8 + K * 12 + I] <> 0) Do
        Begin
          Ch := Pdu[Q + 8 + K * 12 + I];
          If (Ch >= 65) And (Ch <= 90) Then Ch := Ch + 32;
          ChanNames[K] := ChanNames[K] + Chr(Ch);
          Inc(I);
        End;
        ChanOpts[K] := G32(@Pdu, Q + 16 + K * 12);
      End;
    End;
    Q := Q + Bl;
  End;
  ConnectInitial := True;
End;

Procedure BerLen(Var B : TBuf; L : LongInt);
Begin
  If L < 128 Then BufAddC(B, L)
  Else If L < 256 Then
  Begin
    BufAddC(B, $81); BufAddC(B, L);
  End
  Else
  Begin
    BufAddC(B, $82); BufAddC(B, L Shr 8); BufAddC(B, L And 255);
  End;
End;

Procedure BerInt(Var B : TBuf; V : LongInt);
Begin
  BufAddC(B, 2);
  If V < $80 Then
  Begin
    BufAddC(B, 1); BufAddC(B, V);
  End
  Else If V < $8000 Then
  Begin
    BufAddC(B, 2); BufAddC(B, V Shr 8); BufAddC(B, V And 255);
  End
  Else
  Begin
    BufAddC(B, 3); BufAddC(B, (V Shr 16) And 255); BufAddC(B, (V Shr 8) And 255); BufAddC(B, V And 255);
  End;
End;

Function ConnectResponse : Boolean;
Var U, G, M, Dp : TBuf; K : LongInt;
Begin
  BufInit(U); BufInit(G); BufInit(M); BufInit(Dp);
  { SC_CORE : version 10, protocoles demandes, earlyCapabilityFlags }
  BufAddC(U, $01); BufAddC(U, $0C); BufAddC(U, 16); BufAddC(U, 0);
  BufAddC(U, $04); BufAddC(U, $00); BufAddC(U, $08); BufAddC(U, $00);
  BufAddC(U, ReqProto And 255); BufAddC(U, (ReqProto Shr 8) And 255); BufAddC(U, 0); BufAddC(U, 0);
  BufAddC(U, 0); BufAddC(U, 0); BufAddC(U, 0); BufAddC(U, 0);
  { SC_SECURITY : pas de chiffrement RDP (TLS) }
  BufAddC(U, $02); BufAddC(U, $0C); BufAddC(U, 12); BufAddC(U, 0);
  For K := 1 To 8 Do BufAddC(U, 0);
  { SC_NET : canal d'E/S et canaux virtuels }
  K := 8 + NChan * 2;
  If (NChan And 1) <> 0 Then K := K + 2;
  BufAddC(U, $03); BufAddC(U, $0C); BufAddC(U, K And 255); BufAddC(U, K Shr 8);
  BufAddC(U, IoChan And 255); BufAddC(U, IoChan Shr 8);
  BufAddC(U, NChan And 255); BufAddC(U, 0);
  For K := 0 To NChan - 1 Do
  Begin
    ChanIds[K] := IoChan + 1 + K;
    BufAddC(U, ChanIds[K] And 255); BufAddC(U, ChanIds[K] Shr 8);
  End;
  If (NChan And 1) <> 0 Then
  Begin
    BufAddC(U, 0); BufAddC(U, 0);
  End;
  UserChan := IoChan + 1 + NChan;
  { canal du presse-papiers (demande 391) }
  ClipChan := 0; ClipOpt := 0;
  If CfgClip Then
    For K := 0 To NChan - 1 Do
      If ChanNames[K] = 'cliprdr' Then
      Begin
        ClipChan := ChanIds[K]; ClipOpt := ChanOpts[K];
      End;
  { canal des lecteurs du client (demande 392) }
  DrChan := 0; DrOpt := 0;
  If CfgDrives Then
    For K := 0 To NChan - 1 Do
      If ChanNames[K] = 'rdpdr' Then
      Begin
        DrChan := ChanIds[K]; DrOpt := ChanOpts[K];
      End;
  If UserChan < 1007 Then UserChan := 1007;
  { GCC Conference Create Response (PER) }
  BufAddC(G, 0); BufAddC(G, 5); BufAddC(G, 0); BufAddC(G, $14); BufAddC(G, $7C); BufAddC(G, 0); BufAddC(G, 1);
  BufAddC(G, $2A); BufAddC(G, $14); BufAddC(G, $76); BufAddC(G, $0A); BufAddC(G, 1); BufAddC(G, 1);
  BufAddC(G, 0); BufAddC(G, 1); BufAddC(G, $C0); BufAddC(G, 0);
  BufAddC(G, $4D); BufAddC(G, $63); BufAddC(G, $44); BufAddC(G, $6E);
  BufAddC(G, $80 Or (U.Len Shr 8)); BufAddC(G, U.Len And 255);
  BufAddB(G, U.P, U.Len);
  { MCS Connect-Response (BER) }
  BufAddC(M, $0A); BufAddC(M, 1); BufAddC(M, 0);
  BufAddC(M, 2); BufAddC(M, 1); BufAddC(M, 0);
  BerInt(Dp, 34); BerInt(Dp, 3); BerInt(Dp, 0); BerInt(Dp, 1);
  BerInt(Dp, 0); BerInt(Dp, 1); BerInt(Dp, $FFF8); BerInt(Dp, 2);
  BufAddC(M, $30); BerLen(M, Dp.Len); BufAddB(M, Dp.P, Dp.Len);
  BufAddC(M, 4); BerLen(M, G.Len); BufAddB(M, G.P, G.Len);
  U.Len := 0;
  BufAddC(U, $7F); BufAddC(U, $66); BerLen(U, M.Len); BufAddB(U, M.P, M.Len);
  Move(U.P^[0], Tx[7], U.Len);
  ConnectResponse := SendTpkt(U.Len);
  BufFree(U); BufFree(G); BufFree(M); BufFree(Dp);
End;

{ --- licence, Demand Active, finalisation --- }

Function SendLicense : Boolean;
Var P : LongInt;
Begin
  P := 15;
  S16(@Tx, P, $0080); S16(@Tx, P + 2, 0);          { SEC_LICENSE_PKT }
  Tx[P + 4] := $FF; Tx[P + 5] := $03; S16(@Tx, P + 6, 16);
  S32(@Tx, P + 8, 7);                              { STATUS_VALID_CLIENT }
  S32(@Tx, P + 12, 2);                             { ST_NO_TRANSITION }
  S16(@Tx, P + 16, 4); S16(@Tx, P + 18, 0);
  SendLicense := SendMcs(IoChan, 20);
End;

Var
  CapP, CapN : LongInt;

Function Cap(Typ, Len : LongInt) : LongInt;
Begin
  S16(@Tx, CapP, Typ); S16(@Tx, CapP + 2, Len);
  Zero(@Tx[CapP + 4], Len - 4);
  Cap := CapP + 4;
  CapP := CapP + Len;
  Inc(CapN);
End;

Function SendDemandActive : Boolean;
Var P, C, Caps : LongInt;
Begin
  P := 15;
  S32(@Tx, P + 6, ShareId);
  S16(@Tx, P + 10, 4);
  Tx[P + 14] := Ord('R'); Tx[P + 15] := Ord('D'); Tx[P + 16] := Ord('P'); Tx[P + 17] := 0;
  Caps := P + 18;
  CapP := Caps + 4; CapN := 0;
  C := Cap(1, 24);                                  { General : OS/2 }
  S16(@Tx, C, 2); S16(@Tx, C + 2, 3); S16(@Tx, C + 4, $200);
  S16(@Tx, C + 10, $0001 Or $0004 Or $0400);
  Tx[C + 18] := 1; Tx[C + 19] := 1;
  C := Cap(2, 28);                                  { Bitmap }
  S16(@Tx, C, 16); S16(@Tx, C + 2, 1); S16(@Tx, C + 4, 1); S16(@Tx, C + 6, 1);
  S16(@Tx, C + 8, ScrW); S16(@Tx, C + 10, ScrH);
  S16(@Tx, C + 14, 1); S16(@Tx, C + 16, 1); S16(@Tx, C + 20, 1);
  C := Cap(3, 88);                                  { Order : aucun ordre }
  S16(@Tx, C + 20, 1); S16(@Tx, C + 22, 20); S16(@Tx, C + 26, 1); S16(@Tx, C + 30, $2A);
  S32(@Tx, C + 72, 230400);
  C := Cap(8, 10);                                  { Pointer }
  S16(@Tx, C, 1); S16(@Tx, C + 2, 25); S16(@Tx, C + 4, 25);
  C := Cap(13, 88);                                 { Input : codes de touches, souris, chemin rapide }
  S16(@Tx, C, $0001 Or $0004 Or $0008 Or $0020);
  S32(@Tx, C + 4, CliLayout); S32(@Tx, C + 8, 4); S32(@Tx, C + 16, 12);
  C := Cap(20, 12);                                 { VirtualChannel }
  S32(@Tx, C + 4, 1600);
  C := Cap(14, 8);                                  { Font }
  S16(@Tx, C, 1);
  C := Cap(9, 8);                                   { Share }
  S16(@Tx, C, SrvChan);
  C := Cap(10, 8);                                  { ColorCache }
  S16(@Tx, C, 6);
  C := Cap(26, 8);                                  { MultifragmentUpdate }
  S32(@Tx, C, 65536);
  S16(@Tx, Caps, CapN); S16(@Tx, Caps + 2, 0);
  S16(@Tx, P + 12, CapP - Caps);
  S32(@Tx, CapP, 0);                                { sessionId }
  CapP := CapP + 4;
  S16(@Tx, P, CapP - P); S16(@Tx, P + 2, $11); S16(@Tx, P + 4, SrvChan);
  SendDemandActive := SendMcs(IoChan, CapP - P);
End;

{ capacites du client (Confirm Active en A, N octets) }
Procedure ConfirmActive(A, N : LongInt);
Var P, E, Nc, I, T, L, Ls, Lc, F : LongInt;
Begin
  FastOut := False; NoBmpHdr := False;
  CliColorPtr := 0; CliPtrCache := 0;
  If A + 10 > N Then Exit;
  Ls := G16(@Pdu, A + 6); Lc := G16(@Pdu, A + 8);
  P := A + 10 + Ls;
  E := MinI(N, P + Lc);
  If P + 4 > E Then Exit;
  Nc := G16(@Pdu, P); P := P + 4;
  For I := 1 To Nc Do
  Begin
    If P + 4 > E Then Break;
    T := G16(@Pdu, P); L := G16(@Pdu, P + 2);
    If (L < 4) Or (P + L > E) Then Break;
    If (T = 1) And (L >= 16) Then
    Begin
      F := G16(@Pdu, P + 14);
      FastOut := (F And 1) <> 0;
      NoBmpHdr := (F And $0400) <> 0;
    End;
    { Pointer Capability Set : colorPointerFlag, colorPointerCacheSize,
      pointerCacheSize (facultatif : cache de la New Pointer Update ;
      FreeRDP s'en sert pour tous ses pointeurs : PtrReset prend le plus
      petit des deux ; -1 : absent) }
    If (T = 8) And (L >= 8) Then
    Begin
      CliColorPtr := G16(@Pdu, P + 6);
      If L >= 10 Then CliPtrCache := G16(@Pdu, P + 8) Else CliPtrCache := -1;
    End;
    P := P + L;
  End;
End;

{ --- mises a jour de l'ecran --- }

Function FpFlush : Boolean;
Var N : LongInt;
Begin
  FpFlush := True;
  If FpRects = 0 Then Exit;
  S16(@Fp, 4, FpLen - 6);         { taille de la mise a jour }
  S16(@Fp, 8, FpRects);
  If FastOut Then
  Begin
    Fp[0] := 0;
    Fp[1] := $80 Or ((FpLen Shr 8) And $7F); Fp[2] := FpLen And 255;
    FpFlush := TlsWrite(@Fp, FpLen);
  End
  Else
  Begin
    { chemin lent : PDU de donnees Update (TS_UPDATE_BITMAP) }
    N := FpLen - 6;
    Move(Fp[6], Tx[33], N);
    FpFlush := SendData(2, N);
  End;
  Inc(SessFrames);
  FpRects := 0; FpLen := 0;
End;

Procedure FpStart;
Begin
  { 0 : action ; 1-2 : longueur ; 3 : code ; 4-5 : taille ; 6-7 : updateType ;
    8-9 : nombre de rectangles ; 10.. : rectangles }
  FpLen := 10;
  Fp[3] := 1;
  S16(@Fp, 6, 1);
  FpRects := 0;
End;

{ codage RLE entrelace (16 bits) de TilePx (W x H, lignes de bas en haut) ;
  ordres : fond (copie de la ligne du dessous), couleur repetee, image ;
  jamais deux fonds de suite (le decodeur y inserait un pel) ; aucun
  ordre ne franchit la fin de la premiere ligne }
Function RleTile(W, H : LongInt) : LongInt;
Var N, I, O, Run, Bg, Lim, K, Img, ImgN : LongInt; LastBg : Boolean;

  Procedure PutPx(V : LongInt);
  Begin
    TileRle[O] := V And 255; TileRle[O + 1] := (V Shr 8) And 255;
    O := O + 2;
  End;

  Procedure Order(Code, Len : LongInt);
  Begin
    { codes 0 (fond), 3 (couleur), 4 (image) : courte (1..31), moyenne (32..287), longue }
    If Len < 32 Then
    Begin
      TileRle[O] := (Code Shl 5) Or Len; Inc(O);
    End
    Else If Len < 288 Then
    Begin
      TileRle[O] := Code Shl 5; TileRle[O + 1] := Len - 32; O := O + 2;
    End
    Else
    Begin
      TileRle[O] := $F0 Or Code; TileRle[O + 1] := Len And 255; TileRle[O + 2] := Len Shr 8; O := O + 3;
    End;
  End;

  Procedure FlushImg;
  Var J : LongInt;
  Begin
    If ImgN = 0 Then Exit;
    Order(4, ImgN);
    For J := Img To Img + ImgN - 1 Do PutPx(TilePx[J]);
    ImgN := 0;
    LastBg := False;
  End;

Begin
  N := W * H;
  O := 0; I := 0; ImgN := 0; Img := 0; LastBg := False;
  While I < N Do
  Begin
    If O > SizeOf(TileRle) - 300 Then
    Begin
      RleTile := -1;
      Exit;
    End;
    If I < W Then Lim := W Else Lim := N;
    { fond : pel egal a celui du dessous (premiere ligne : noir) }
    Bg := 0;
    If I < W Then
    Begin
      While (I + Bg < Lim) And (TilePx[I + Bg] = 0) Do Inc(Bg);
    End
    Else
      While (I + Bg < Lim) And (TilePx[I + Bg] = TilePx[I + Bg - W]) Do Inc(Bg);
    Run := 1;
    While (I + Run < Lim) And (TilePx[I + Run] = TilePx[I]) Do Inc(Run);
    If (Bg >= 4) And (Bg >= Run) And Not (LastBg And (ImgN = 0)) Then
    Begin
      FlushImg;
      If Bg > 65535 Then Bg := 65535;
      Order(0, Bg);
      LastBg := True;
      I := I + Bg;
    End
    Else If Run >= 4 Then
    Begin
      FlushImg;
      If Run > 65535 Then Run := 65535;
      Order(3, Run);
      PutPx(TilePx[I]);
      LastBg := False;
      I := I + Run;
    End
    Else
    Begin
      If ImgN = 0 Then Img := I;
      K := 1;
      Inc(ImgN);
      I := I + K;
      { l'image ne franchit pas la fin de la premiere ligne }
      If (I = W) Or (ImgN >= 65535) Then FlushImg;
    End;
  End;
  FlushImg;
  RleTile := O;
End;

{ pel de l'ecran (X, Y) en RGB565 }
Function Px565(Row : PBytes; X : LongInt) : LongInt;
Var V, R, G, B : LongInt;
Begin
  Case ScrBpp Of
    4 :
      Begin
        V := X * 4;
        Px565 := ((Row^[V + 2] Shr 3) Shl 11) Or ((Row^[V + 1] Shr 2) Shl 5) Or (Row^[V] Shr 3);
      End;
    3 :
      Begin
        V := X * 3;
        Px565 := ((Row^[V + 2] Shr 3) Shl 11) Or ((Row^[V + 1] Shr 2) Shl 5) Or (Row^[V] Shr 3);
      End;
    2 :
      Begin
        V := Row^[X * 2] Or (Row^[X * 2 + 1] Shl 8);
        If ScrBits = 15 Then V := ((V And $7FE0) Shl 1) Or ((V Shr 4) And $20) Or (V And $1F);
        Px565 := V;
      End;
  Else
    Begin
      V := ScrPal[Row^[X]];
      R := (V Shr 16) And 255; G := (V Shr 8) And 255; B := V And 255;
      Px565 := ((R Shr 3) Shl 11) Or ((G Shr 2) Shl 5) Or (B Shr 3);
    End;
  End;
End;

{ comparaison rapide de N octets }
Function SameMem(A, B : PBytes; N : LongInt) : Boolean;
{$IFDEF OS2PC}
Var R : LongInt;
Begin
  R := 0;
  asm
    push esi
    push edi
    mov esi,A
    mov edi,B
    mov ecx,N
    cld
    repe cmpsb
    je @same
    mov R,1
  @same:
    pop edi
    pop esi
  end;
  SameMem := R = 0;
End;
{$ELSE}
Begin
  SameMem := CompareByte(A^[0], B^[0], N) = 0;
End;
{$ENDIF}

{ --- pointeur retire de l'image (demande 218) ---
  Avec le pointeur dessine par le client, l'image envoyee est l'ecran
  SANS le pointeur de PM : les pels que PM a caches sous le pointeur (et
  sa trainee) sont remis a leur place dans chaque ligne comparee. Un
  mouvement de la souris ne change donc plus aucune tuile : seul le
  client deplace son pointeur, tout de suite, sans aller-retour. Les
  pels gardes sont ranges par ligne (SprRow, SprNext) a chaque examen. }

Var
  SprOn : Boolean;                 { pels a remettre dans cet examen }
  RowTmp : Array[0..TileSz * 4 - 1] Of Byte;

Procedure SprIndex;
Var K, Y : LongInt;
Begin
  SprOn := False;
  If SprCnt <= 0 Then Exit;
  { du dernier au premier : chaque liste garde l'ordre de SprE (le
    premier lutin, dessine sur l'ecran nu, l'emporte) }
  For K := SprCnt - 1 DownTo 0 Do
  Begin
    Y := SprE[K * 3 + 1];
    If (Y >= 0) And (Y < ScrH) And (Y <= 4095) Then
    Begin
      SprNext[K] := SprRow[Y];
      SprRow[Y] := K;
      SprOn := True;
    End;
  End;
End;

Procedure SprUnindex;
Var K, Y : LongInt;
Begin
  For K := 0 To SprCnt - 1 Do
  Begin
    Y := SprE[K * 3 + 1];
    If (Y >= 0) And (Y <= 4095) Then SprRow[Y] := -1;
  End;
  SprCnt := 0;
  SprOn := False;
End;

{ ligne Y (pels X0..X0+W-1) de l'ecran dans RowTmp, pointeur retire ;
  rend Faux si la ligne n'a aucun pel du pointeur (lire l'ecran) }
Function SprRowCopy(Y, X0, W : LongInt) : Boolean;
Var K, X, O, V, B : LongInt; Hit : Boolean;
Begin
  SprRowCopy := False;
  If (Not SprOn) Or (Y > 4095) Then Exit;
  K := SprRow[Y];
  Hit := False;
  While K >= 0 Do
  Begin
    X := SprE[K * 3];
    If (X >= X0) And (X < X0 + W) Then
    Begin
      If Not Hit Then
      Begin
        Move(ScrSrc^[Y * ScrPitch + X0 * ScrBpp], RowTmp[0], W * ScrBpp);
        Hit := True;
      End;
      O := (X - X0) * ScrBpp;
      V := SprE[K * 3 + 2];
      For B := 0 To ScrBpp - 1 Do RowTmp[O + B] := (V Shr (B * 8)) And 255;
    End;
    K := SprNext[K];
  End;
  SprRowCopy := Hit;
End;

{ la tuile a-t-elle change depuis l'image precedente ? (et la recopier ;
  Prev garde l'ecran sans le pointeur du client) }
Function TileChanged(X0, Y0, W, H : LongInt) : Boolean;
Var Y, O, N : LongInt; Ch : Boolean; Src : PBytes;
Begin
  Ch := FullRefresh;
  N := W * ScrBpp;
  For Y := Y0 To Y0 + H - 1 Do
  Begin
    O := Y * ScrPitch + X0 * ScrBpp;
    If SprRowCopy(Y, X0, W) Then Src := @RowTmp[0] Else Src := @ScrSrc^[O];
    If Ch Or Not SameMem(Src, @Prev^[O], N) Then
    Begin
      Ch := True;
      Move(Src^[0], Prev^[O], N);
    End;
  End;
  TileChanged := Ch;
End;

{ envoyer la tuile (X0, Y0) de Vw x Vh pels visibles }
Function SendTile(X0, Y0, Vw, Vh : LongInt) : Boolean;
Var W, R, X, K, L, Fl, Sz : LongInt; Row : PBytes;
Begin
  SendTile := True;
  W := (Vw + 3) And Not 3;
  { Prev : la tuile telle que TileChanged vient de la relever (sans le
    pointeur si le client le dessine) }
  For R := 0 To Vh - 1 Do
  Begin
    Row := @Prev^[(Y0 + Vh - 1 - R) * ScrPitch];
    K := R * W;
    For X := 0 To Vw - 1 Do TilePx[K + X] := Px565(Row, X0 + X);
    For X := Vw To W - 1 Do TilePx[K + X] := 0;
  End;
  L := RleTile(W, Vh);
  If (L < 0) Or (L >= W * Vh * 2) Then
  Begin
    { image brute (lignes de bas en haut) }
    Fl := 0;
    L := W * Vh * 2;
    Sz := 18 + L;
  End
  Else
  Begin
    Fl := 1;
    If NoBmpHdr Then
    Begin
      Fl := Fl Or $0400;
      Sz := 18 + L;
    End
    Else Sz := 26 + L;
  End;
  If FpLen + Sz > SizeOf(Fp) - 16 Then
    If Not FpFlush Then
    Begin
      SendTile := False;
      Exit;
    End;
  If FpRects = 0 Then FpStart;
  K := FpLen;
  S16(@Fp, K, X0); S16(@Fp, K + 2, Y0); S16(@Fp, K + 4, X0 + Vw - 1); S16(@Fp, K + 6, Y0 + Vh - 1);
  S16(@Fp, K + 8, W); S16(@Fp, K + 10, Vh); S16(@Fp, K + 12, 16); S16(@Fp, K + 14, Fl);
  S16(@Fp, K + 16, Sz - 18);
  K := K + 18;
  If (Fl And 1) = 0 Then
  Begin
    For X := 0 To W * Vh - 1 Do S16(@Fp, K + X * 2, TilePx[X]);
  End
  Else
  Begin
    If (Fl And $0400) = 0 Then
    Begin
      S16(@Fp, K, 0); S16(@Fp, K + 2, L); S16(@Fp, K + 4, W * 2); S16(@Fp, K + 6, W * Vh * 2);
      K := K + 8;
    End;
    Move(TileRle[0], Fp[K], L);
  End;
  FpLen := FpLen + Sz;
  Inc(FpRects);
End;

{ --- session plein ecran au premier plan (demande 405) ---
  L'image examinee (ScrSrc) est d'ordinaire la memoire d'image de PM.
  Quand une session plein ecran (OS/2, DOS, Bash...) passe au premier
  plan, la carte change de mode : cette memoire n'est plus ce que montre
  l'ecran (image figee du bureau, et en VESA le mode texte y laissait une
  bande de parasites en haut). A chaque examen, le noyau dit ce que la
  carte montre (KrnSesCtl 41, lu sur le materiel) :
    - texte (CMD.EXE, DOS, Bash plein ecran...) : les cellules (code et
      attribut), la taille (80 x 25, 43, 50...), la page et le curseur ;
      RDPSRV dessine lui-meme l'ecran de texte dans FsImg, au format de
      l'ecran de PM (police 8 x 16 du VGA donnee par VIOCALLS, 16
      couleurs, fond intense comme VIOCALLS, curseur clignotant de la
      forme du CRTC), centre dans l'image (agrandi si elle est assez
      grande ; 8 x 14 ou 8 x 8 pour 43 ou 50 lignes) ; seules les
      cellules changees sont redessinees, et seules les tuiles changees
      partent ensuite ;
    - graphique lisible : mode VESA a memoire lineaire (DISPI de QEMU,
      Bochs et VirtualBox, ou mode donne par KrnVideo 3), mode 13h et
      VGA a 4 plans (copies par le noyau) : converti a l'echelle (pels
      les plus proches, proportions gardees), palette relue chaque
      seconde ; seules les lignes changees sont reconverties ;
    - graphique non lisible : ecran gris et un message.
  Retour a PM (Ctrl+Echap, Alt+Echap, EXIT) : l'image de PM revient,
  entierement renvoyee. La souris du client est ramenee a la zone de la
  session (FsMouseMap) ; le clavier va toujours au noyau, donc a la
  session au premier plan (Ctrl+Echap et Alt+Echap compris).
  Sous Linux (essais) : RDPSRV_FSTEST=TEXTE, VGA13 ou GRAPHIQUE simule
  une session plein ecran. }

Const
  FsBufSz = 154384;               { texte, 13h ou 4 plans, DAC, attribut }
  { 16 couleurs du mode texte (VGA) }
  FsVga : Array[0..15] Of LongInt = ($000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);

Var
  FsInfo : Array[0..15] Of LongInt;
  FsBuf, FsPrv, FsImg : PBytes;
  FsPrvSz, FsImgSz, FsPrvRow : LongInt;
  FsLast, FsKey1, FsKey2, FsKey3 : LongInt;
  FsR, FsC, FsCh, FsCw, FsSc, FsOx, FsOy, FsOW, FsOH, FsHwCh : LongInt;
  FsGw, FsGh : LongInt;
  FsCell : Array[0..16383] Of LongInt;
  FsNat : Array[0..255] Of LongInt;       { pel natif de l'entree de la palette }
  FsQ : Array[0..255] Of LongInt;         { pel natif d'une couleur RVB 3-3-2 }
  FsCol : Array[0..15] Of LongInt;        { 16 couleurs du texte }
  FsFont : Array[0..4095] Of Byte;        { police 8 x 16 }
  FsGl : Array[0..4095] Of Byte;          { glyphes a la hauteur FsCh }
  FsFontOk, FsQOk : Boolean;
  FsPalT, FsPalSum : LongInt;
  FsXMap, FsYMap : Array[0..4095] Of LongInt;
  FsDirty : Array[0..2047] Of Boolean;
  FsTest : String[12];

{$IFDEF OS2PC}
Function VioGetFont(P, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
{$ENDIF}

{ police 8 x 16 du VGA (celle de VIOCALLS, comme PMGPI) }
Procedure FsFontLoad;
Var K, Cy, A : LongInt; Inf : Array[0..7] Of LongInt; P : PBytes;
Begin
  If FsFontOk Then Exit;
  FsFontOk := True;
  For K := 0 To 4095 Do FsFont[K] := 0;
  {$IFDEF OS2PC}
  For K := 0 To 7 Do Inf[K] := 0;
  S16(@Inf, 0, 14); S16(@Inf, 2, 1);
  If VioGetFont(LongInt(@Inf), 0) = 0 Then
  Begin
    A := G32(@Inf, 8); Cy := G16(@Inf, 6);
    If (A <> 0) And (Cy >= 8) And (Cy <= 16) Then
    Begin
      P := Pointer(A);
      For K := 0 To 4095 Do
        If (K Mod 16) < Cy Then FsFont[K] := P^[(K Div 16) * Cy + K Mod 16];
      Exit;
    End;
  End;
  {$ENDIF}
  { sans police (essais sous Linux) : un motif par caractere }
  For K := 33 To 255 Do
    For Cy := 3 To 12 Do FsFont[K * 16 + Cy] := (K Xor (Cy * 37)) Or $81;
End;

{ couleur RVB -> pel au format de l'ecran de PM }
Function FsRgbNat(Rgb : LongInt) : LongInt;
Var R, G, B, K, D, Best, Bd, Lim, V : LongInt;
Begin
  R := (Rgb Shr 16) And 255; G := (Rgb Shr 8) And 255; B := Rgb And 255;
  Case ScrBits Of
    15 : FsRgbNat := ((R Shr 3) Shl 10) Or ((G Shr 3) Shl 5) Or (B Shr 3);
    16 : FsRgbNat := ((R Shr 3) Shl 11) Or ((G Shr 2) Shl 5) Or (B Shr 3);
    24, 32 : FsRgbNat := Rgb And $FFFFFF;
  Else
    Begin
      { palette (VGA 16 couleurs ou 256 de PMWIN) : la plus proche }
      If ScrBits = 4 Then Lim := 15 Else Lim := 255;
      Best := 0; Bd := $7FFFFFFF;
      For K := 0 To Lim Do
      Begin
        V := ScrPal[K];
        D := Sqr(((V Shr 16) And 255) - R) * 3 + Sqr(((V Shr 8) And 255) - G) * 4 + Sqr((V And 255) - B) * 2;
        If D < Bd Then
        Begin
          Bd := D; Best := K;
        End;
      End;
      FsRgbNat := Best;
    End;
  End;
End;

Procedure FsPut(O, V : LongInt);
Begin
  Case ScrBpp Of
    1 : FsImg^[O] := V;
    2 : Begin FsImg^[O] := V And 255; FsImg^[O + 1] := (V Shr 8) And 255; End;
    3 : Begin FsImg^[O] := V And 255; FsImg^[O + 1] := (V Shr 8) And 255; FsImg^[O + 2] := (V Shr 16) And 255; End;
  Else
    Begin
      FsImg^[O] := V And 255; FsImg^[O + 1] := (V Shr 8) And 255; FsImg^[O + 2] := (V Shr 16) And 255;
      FsImg^[O + 3] := 0;
    End;
  End;
End;

Procedure FsFill(X, Y, W, H, V : LongInt);
Var I, J, O : LongInt;
Begin
  For J := MaxI(Y, 0) To MinI(Y + H, ScrH) - 1 Do
  Begin
    O := J * ScrPitch + MaxI(X, 0) * ScrBpp;
    For I := MaxI(X, 0) To MinI(X + W, ScrW) - 1 Do
    Begin
      FsPut(O, V);
      O := O + ScrBpp;
    End;
  End;
End;

{ texte a la police 8 x 16 (message de l'ecran gris) }
Procedure FsText(X, Y : LongInt; S : String; V : LongInt);
Var K, R, C, B : LongInt;
Begin
  For K := 1 To Length(S) Do
    For R := 0 To 15 Do
    Begin
      B := FsFont[Ord(S[K]) * 16 + R];
      For C := 0 To 7 Do
        If (B And ($80 Shr C)) <> 0 Then FsFill(X + (K - 1) * 8 + C, Y + R, 1, 1, V);
    End;
End;

{ glyphes a la hauteur Ch (16 : tels quels ; 14 : sans la premiere et la
  derniere ligne ; sinon lignes reunies) }
Procedure FsGlyphs(Ch : LongInt);
Var K, G, A, E, L, V : LongInt;
Begin
  For K := 0 To 255 Do
    For G := 0 To 15 Do
    Begin
      V := 0;
      If G < Ch Then
      Begin
        If Ch = 16 Then V := FsFont[K * 16 + G]
        Else If Ch = 14 Then V := FsFont[K * 16 + G + 1]
        Else
        Begin
          A := G * 16 Div Ch; E := (G + 1) * 16 Div Ch - 1;
          If E < A Then E := A;
          For L := A To E Do V := V Or FsFont[K * 16 + L];
        End;
      End;
      FsGl[K * 16 + G] := V;
    End;
End;

{ une cellule de texte (Cur : avec le curseur) }
Procedure FsDrawCell(R, C, Cell : LongInt; Cur : Boolean);
Var X0, Y0, G, X, Bits, Fg, Bg, V, Cs, Ce, Sy, Sx, O, Bit : LongInt;
Begin
  Fg := FsCol[(Cell Shr 8) And 15]; Bg := FsCol[(Cell Shr 12) And 15];
  X0 := FsOx + C * FsCw * FsSc; Y0 := FsOy + R * FsCh * FsSc;
  Cs := 99; Ce := -1;
  If Cur Then
  Begin
    Cs := ((FsInfo[7] Shr 8) And $1F) * FsCh Div FsHwCh;
    Ce := ((FsInfo[7] Shr 16) And $1F) * FsCh Div FsHwCh;
    If Ce >= FsCh Then Ce := FsCh - 1;
  End;
  For G := 0 To FsCh - 1 Do
  Begin
    Bits := FsGl[(Cell And 255) * 16 + G];
    If (G >= Cs) And (G <= Ce) Then Bits := $FF;
    For Sy := 0 To FsSc - 1 Do
    Begin
      If Y0 + G * FsSc + Sy >= ScrH Then Exit;
      O := (Y0 + G * FsSc + Sy) * ScrPitch + X0 * ScrBpp;
      For X := 0 To FsCw - 1 Do
      Begin
        Bit := $80 Shr (X * 8 Div FsCw);
        If (Bits And Bit) <> 0 Then V := Fg Else V := Bg;
        For Sx := 0 To FsSc - 1 Do
        Begin
          If X0 + X * FsSc + Sx < ScrW Then FsPut(O, V);
          O := O + ScrBpp;
        End;
      End;
    End;
  End;
End;

{ nouvelle disposition de l'ecran de texte (R lignes, C colonnes) }
Procedure FsTextLayout(R, C : LongInt);
Var K : LongInt;
Begin
  FsR := R; FsC := C;
  FsCw := 8;
  If C * 8 > ScrW Then FsCw := MaxI(4, ScrW Div C);
  FsCh := MinI(16, ScrH Div R);
  If (FsCh = 15) Then FsCh := 14
  Else If (FsCh < 14) And (FsCh > 8) Then FsCh := 8;
  If FsCh < 4 Then FsCh := 4;
  FsSc := MaxI(1, MinI(ScrW Div (C * FsCw), ScrH Div (R * FsCh)));
  FsOW := MinI(ScrW, C * FsCw * FsSc); FsOH := MinI(ScrH, R * FsCh * FsSc);
  FsOx := (ScrW - FsOW) Div 2; FsOy := (ScrH - FsOH) Div 2;
  FsGlyphs(FsCh);
  FsFill(0, 0, ScrW, ScrH, FsCol[0]);
  For K := 0 To 16383 Do FsCell[K] := -1;
End;

{ ecran de texte : cellules changees, curseur clignotant }
Procedure FsTextFrame;
Var R, C, I, Cell, CR, CC : LongInt; CurOn, Cur : Boolean;
Begin
  FsHwCh := MaxI(1, FsInfo[8]);
  CurOn := ((FsInfo[7] And 1) <> 0) And (((PTicks Div 300) And 1) = 0);
  CR := FsInfo[5]; CC := FsInfo[6];
  For R := 0 To FsR - 1 Do
    For C := 0 To FsC - 1 Do
    Begin
      I := R * FsC + C;
      If I > 16383 Then Exit;
      Cell := FsBuf^[I * 2] Or (FsBuf^[I * 2 + 1] Shl 8);
      Cur := CurOn And (R = CR) And (C = CC);
      If Cur Then Cell := Cell Or $10000;
      If FsCell[I] <> Cell Then
      Begin
        FsCell[I] := Cell;
        FsDrawCell(R, C, Cell And $FFFF, Cur);
      End;
    End;
End;

{ nouvelle disposition d'un ecran graphique de W x H pels }
Procedure FsGfxLayout(W, H : LongInt);
Var S, K : LongInt;
Begin
  FsGw := W; FsGh := H;
  S := MinI(ScrW Div W, ScrH Div H);
  If S >= 1 Then
  Begin
    FsOW := W * S; FsOH := H * S;
  End
  Else If W * ScrH <= H * ScrW Then
  Begin
    FsOH := ScrH; FsOW := MaxI(1, W * ScrH Div H);
  End
  Else
  Begin
    FsOW := ScrW; FsOH := MaxI(1, H * ScrW Div W);
  End;
  FsOx := (ScrW - FsOW) Div 2; FsOy := (ScrH - FsOH) Div 2;
  For K := 0 To ScrW - 1 Do
    If (K >= FsOx) And (K < FsOx + FsOW) Then FsXMap[K] := (K - FsOx) * W Div FsOW Else FsXMap[K] := -1;
  For K := 0 To ScrH - 1 Do
    If (K >= FsOy) And (K < FsOy + FsOH) Then FsYMap[K] := (K - FsOy) * H Div FsOH Else FsYMap[K] := -1;
  FsFill(0, 0, ScrW, ScrH, FsCol[0]);
  For K := 0 To 2047 Do FsDirty[K] := True;
  FsPalSum := -1;
End;

{ palette (DAC de 6 bits, et registres de l'attribut pour les 4 plans) }
Procedure FsPalette;
Var K, Sum, V, A : LongInt;
Begin
  If FsInfo[12] = 0 Then Exit;
  Sum := 0;
  For K := 0 To 767 + 16 Do Sum := Sum * 31 + FsBuf^[153600 + K];
  If Sum = FsPalSum Then Exit;
  FsPalSum := Sum;
  For K := 0 To 255 Do
  Begin
    A := K;
    If FsLast = 5 Then
    Begin
      If K > 15 Then A := 0 Else A := FsBuf^[154368 + K] And $3F;
    End;
    V := ((FsBuf^[153600 + A * 3] * 255 Div 63) Shl 16) Or ((FsBuf^[153601 + A * 3] * 255 Div 63) Shl 8) Or
         (FsBuf^[153602 + A * 3] * 255 Div 63);
    FsNat[K] := FsRgbNat(V);
  End;
  For K := 0 To 2047 Do FsDirty[K] := True;
End;

{ pel (X, Y) de la source graphique -> pel natif }
Function FsSrcPel(X, Y : LongInt) : LongInt;
Var V, O, M, P : LongInt; Src : PBytes;
Begin
  Case FsLast Of
    3 : FsSrcPel := FsNat[FsBuf^[Y * 320 + X]];
    5 :
      Begin
        O := Y * FsInfo[10] + (X Shr 3); M := $80 Shr (X And 7); P := FsInfo[10] * FsGh;
        V := 0;
        If (FsBuf^[O] And M) <> 0 Then V := 1;
        If (FsBuf^[O + P] And M) <> 0 Then V := V Or 2;
        If (FsBuf^[O + P * 2] And M) <> 0 Then V := V Or 4;
        If (FsBuf^[O + P * 3] And M) <> 0 Then V := V Or 8;
        FsSrcPel := FsNat[V];
      End;
  Else
    Begin
      Src := Pointer(FsInfo[9] + Y * FsInfo[10]);
      Case FsInfo[8] Of
        8 : V := FsNat[Src^[X]];
        15 :
          Begin
            V := Src^[X * 2] Or (Src^[X * 2 + 1] Shl 8);
            V := (((V Shr 10) And 31) Shl 19) Or (((V Shr 5) And 31) Shl 11) Or ((V And 31) Shl 3);
          End;
        16 :
          Begin
            V := Src^[X * 2] Or (Src^[X * 2 + 1] Shl 8);
            V := (((V Shr 11) And 31) Shl 19) Or (((V Shr 5) And 63) Shl 10) Or ((V And 31) Shl 3);
          End;
        24 : V := Src^[X * 3] Or (Src^[X * 3 + 1] Shl 8) Or (Src^[X * 3 + 2] Shl 16);
      Else
        V := Src^[X * 4] Or (Src^[X * 4 + 1] Shl 8) Or (Src^[X * 4 + 2] Shl 16);
      End;
      If FsInfo[8] > 8 Then
      Begin
        { couleurs directes -> format de l'ecran }
        Case ScrBits Of
          15 : V := (((V Shr 19) And 31) Shl 10) Or (((V Shr 11) And 31) Shl 5) Or ((V Shr 3) And 31);
          16 : V := (((V Shr 19) And 31) Shl 11) Or (((V Shr 10) And 63) Shl 5) Or ((V Shr 3) And 31);
          24, 32 : ;
        Else
          V := FsQ[((V Shr 16) And $E0) Or ((V Shr 11) And $1C) Or ((V Shr 6) And 3)];
        End;
      End;
      FsSrcPel := V;
    End;
  End;
End;

{ la ligne Y de la source a-t-elle change ? (copie gardee en FsPrv) }
Function FsRowChanged(Y : LongInt) : Boolean;
Var N, K : LongInt; Ch : Boolean; Src : PBytes;
Begin
  FsRowChanged := True;
  Case FsLast Of
    3 : Begin N := 320; Src := @FsBuf^[Y * 320]; End;
    5 : Begin N := FsInfo[10]; Src := @FsBuf^[Y * FsInfo[10]]; End;
  Else
    Begin
      N := FsGw * ((FsInfo[8] + 7) Div 8); Src := Pointer(FsInfo[9] + Y * FsInfo[10]);
    End;
  End;
  If (FsPrv = Nil) Or (FsPrvSz < FsPrvRow) Then Exit;
  Ch := False;
  If FsLast = 5 Then
  Begin
    For K := 0 To 3 Do
      If Not SameMem(@Src^[K * N * FsGh], @FsPrv^[(K * FsGh + Y) * N], N) Then
      Begin
        Ch := True;
        Move(Src^[K * N * FsGh], FsPrv^[(K * FsGh + Y) * N], N);
      End;
  End
  Else If Not SameMem(Src, @FsPrv^[Y * N], N) Then
  Begin
    Ch := True;
    Move(Src^[0], FsPrv^[Y * N], N);
  End;
  FsRowChanged := Ch;
End;

{ ecran graphique : lignes changees reconverties }
Procedure FsGfxFrame;
Var Y, X, Sy, O, Last : LongInt;
Begin
  For Y := 0 To MinI(FsGh, 2048) - 1 Do
    If FsRowChanged(Y) Then FsDirty[Y] := True;
  Last := -1;
  For Y := 0 To ScrH - 1 Do
  Begin
    Sy := FsYMap[Y];
    If (Sy >= 0) And (Sy < 2048) Then
      If FsDirty[Sy] Then
      Begin
        O := Y * ScrPitch + FsOx * ScrBpp;
        If (Last >= 0) And (FsYMap[Last] = Sy) Then
          Move(FsImg^[Last * ScrPitch + FsOx * ScrBpp], FsImg^[O], FsOW * ScrBpp)
        Else
          For X := FsOx To FsOx + FsOW - 1 Do
          Begin
            FsPut(O, FsSrcPel(FsXMap[X], Sy));
            O := O + ScrBpp;
          End;
        Last := Y;
      End;
  End;
  For Y := 0 To 2047 Do FsDirty[Y] := False;
End;

{ graphique non lisible : ecran gris et message }
Procedure FsMessage;
Var G, N, Y : LongInt; S1, S2 : String[80];
Begin
  G := FsRgbNat($CCCCCC); N := FsRgbNat(0);
  FsOx := 0; FsOy := 0; FsOW := ScrW; FsOH := ScrH;
  FsFill(0, 0, ScrW, ScrH, G);
  S1 := 'Session plein '#130'cran graphique : non transmise par le Bureau '#133' distance';
  S2 := 'Ctrl+'#144'chap ou Alt+'#144'chap : retour au bureau d''OS2-Zero';
  Y := ScrH Div 2 - 24;
  FsText(MaxI(0, (ScrW - Length(S1) * 8) Div 2), Y, S1, N);
  FsText(MaxI(0, (ScrW - Length(S2) * 8) Div 2), Y + 32, S2, N);
End;

{ nature de l'ecran au premier plan (noyau ; essais sous Linux : simulee) }
Function FsQuery : LongInt;
{$IFNDEF OS2PC}
Var K, R : LongInt; S : String;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  FsQuery := KSesCtl(41, LongInt(@FsInfo), LongInt(FsBuf));
  {$ELSE}
  For K := 0 To 15 Do FsInfo[K] := 0;
  FsQuery := 0;
  If FsTest = 'TEXTE' Then
  Begin
    FsInfo[0] := 1; FsInfo[3] := 25; FsInfo[4] := 80; FsInfo[8] := 16;
    FsInfo[5] := 4; FsInfo[6] := 5; FsInfo[7] := 1 Or (14 Shl 8) Or (15 Shl 16);
    For K := 0 To 1999 Do
    Begin
      FsBuf^[K * 2] := 32; FsBuf^[K * 2 + 1] := 7;
    End;
    For R := 0 To 3 Do
    Begin
      Case R Of
        0 : S := 'OS2-Zero - session plein '#130'cran (essai sous Linux)';
        1 : S := '';
        2 : S := 'C:\>dir';
      Else
        S := 'C:\>';
      End;
      For K := 1 To Length(S) Do FsBuf^[(R * 80 + K - 1) * 2] := Ord(S[K]);
    End;
    For K := 0 To 15 Do
    Begin
      FsBuf^[(10 * 80 + K * 4) * 2] := 219; FsBuf^[(10 * 80 + K * 4) * 2 + 1] := K Or ((15 - K) Shl 4);
    End;
    K := (PTicks Div 1000) Mod 10;
    FsBuf^[(12 * 80) * 2] := 48 + K;
    FsQuery := 1;
  End
  Else If FsTest = 'VGA13' Then
  Begin
    FsInfo[0] := 3; FsInfo[3] := 320; FsInfo[4] := 200; FsInfo[8] := 8; FsInfo[12] := 1;
    For K := 0 To 63999 Do FsBuf^[K] := ((K Mod 320) + (K Div 320) + PTicks Div 200) And 255;
    For K := 0 To 255 Do
    Begin
      FsBuf^[153600 + K * 3] := K Shr 2; FsBuf^[153601 + K * 3] := (255 - K) Shr 2; FsBuf^[153602 + K * 3] := 32;
    End;
    FsQuery := 3;
  End
  Else If FsTest = 'GRAPHIQUE' Then
  Begin
    FsInfo[0] := 4;
    FsQuery := 4;
  End;
  {$ENDIF}
End;

{ debut d'une session RDP }
Procedure FsReset;
Begin
  FsLast := 0; FsKey1 := -1; FsKey2 := -1; FsKey3 := -1;
  FsPalT := 0;
  {$IFNDEF OS2PC}
  FsTest := UpStr(PEnv('RDPSRV_FSTEST'));
  {$ENDIF}
End;

{ examen : choisir l'image examinee (ScrSrc) }
Procedure FsFrame;
Var K, Kd, K1, K2, K3 : LongInt;
Begin
  ScrSrc := ScrBase;
  If FsBuf = Nil Then
  Begin
    GetMem(FsBuf, FsBufSz);
    If FsBuf = Nil Then Exit;
    FillChar(FsBuf^, FsBufSz, 0);
  End;
  FsInfo[0] := 0;
  If PTicks - FsPalT >= 0 Then
  Begin
    FsInfo[0] := 1;
    FsPalT := PTicks + 1000;
  End;
  Kd := FsQuery;
  If (Kd < 1) Or (Kd > 5) Then
  Begin
    { Presentation Manager : son image, entierement renvoyee au retour }
    If FsLast <> 0 Then FullRefresh := True;
    FsLast := 0;
    Exit;
  End;
  If (FsImg = Nil) Or (FsImgSz <> ScrPitch * ScrH) Then
  Begin
    If FsImg <> Nil Then FreeMem(FsImg, FsImgSz);
    FsImgSz := ScrPitch * ScrH;
    GetMem(FsImg, FsImgSz);
    If FsImg = Nil Then Exit;
    FillChar(FsImg^, FsImgSz, 0);
    FsKey1 := -1;
  End;
  FsFontLoad;
  If Not FsQOk Then
  Begin
    For K := 0 To 15 Do FsCol[K] := FsRgbNat(FsVga[K]);
    For K := 0 To 255 Do
      FsQ[K] := FsRgbNat((((K Shr 5) * 255 Div 7) Shl 16) Or ((((K Shr 2) And 7) * 255 Div 7) Shl 8) Or
                         ((K And 3) * 255 Div 3));
    FsQOk := True;
  End;
  { nouvelle disposition : nature, session, taille ou format changes }
  K1 := Kd * 256 + (FsInfo[1] And 255);
  K2 := FsInfo[3] * 65536 + FsInfo[4];
  K3 := FsInfo[8] * 65536 + (FsInfo[10] And $FFFF);
  If (K1 <> FsKey1) Or (K2 <> FsKey2) Or (K3 <> FsKey3) Or (FsLast <> Kd) Then
  Begin
    If FsLast = 0 Then FullRefresh := True;
    FsKey1 := K1; FsKey2 := K2; FsKey3 := K3;
    FsLast := Kd;
    Case Kd Of
      1 : FsTextLayout(MaxI(1, FsInfo[3]), MaxI(1, FsInfo[4]));
      4 : FsMessage;
    Else
      Begin
        FsGfxLayout(MaxI(1, FsInfo[3]), MaxI(1, FsInfo[4]));
        { copie des lignes de la source (pour ne reconvertir que les changees) }
        Case Kd Of
          3 : K := 64000;
          5 : K := FsInfo[10] * FsInfo[4] * 4;
        Else
          K := FsInfo[3] * ((FsInfo[8] + 7) Div 8) * FsInfo[4];
        End;
        FsPrvRow := K;
        If K > FsPrvSz Then
        Begin
          If FsPrv <> Nil Then FreeMem(FsPrv, FsPrvSz);
          FsPrv := Nil; FsPrvSz := 0;
          If K <= 4194304 Then
          Begin
            GetMem(FsPrv, K);
            If FsPrv <> Nil Then FsPrvSz := K;
          End;
        End;
        If FsPrv <> Nil Then FillChar(FsPrv^, FsPrvSz, 0);
        If (Kd = 2) And (FsInfo[8] = 8) Or (Kd <> 2) Then FsPalT := 0;
      End;
    End;
  End;
  Case Kd Of
    1 : FsTextFrame;
    2, 3, 5 :
      Begin
        If (Kd = 3) Or (Kd = 5) Or (FsInfo[8] = 8) Then FsPalette;
        FsGfxFrame;
      End;
  End;
  ScrSrc := FsImg;
End;

{ souris du client pendant une session plein ecran : position ramenee
  a la zone de la session (texte centre, image a l'echelle) }
Procedure FsMouseMap(Var X, Y : LongInt);
Begin
  If (FsLast = 0) Or (FsOW <= 0) Or (FsOH <= 0) Then Exit;
  X := (X - FsOx) * ScrW Div FsOW;
  Y := (Y - FsOy) * ScrH Div FsOH;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  If X >= ScrW Then X := ScrW - 1;
  If Y >= ScrH Then Y := ScrH - 1;
End;

{ comparer l'ecran a l'image precedente et envoyer ce qui a change }
Function ScreenUpdate : Boolean;
Var X, Y, Vw, Vh : LongInt;
Begin
  ScreenUpdate := True;
  If (ScrBase = Nil) Or (Prev = Nil) Then Exit;
  FpRects := 0; FpLen := 0;
  { session plein ecran au premier plan (demande 405) : son image }
  FsFrame;
  { pointeur du client : pels caches sous le pointeur de PM }
  SprCnt := 0; SprOn := False;
  If PtrCli And (FsLast = 0) Then
    If SprQuery Then SprIndex;
  Y := 0;
  While Y < ScrH Do
  Begin
    Vh := MinI(TileSz, ScrH - Y);
    X := 0;
    While X < ScrW Do
    Begin
      Vw := MinI(TileSz, ScrW - X);
      If TileChanged(X, Y, Vw, Vh) Then
        If Not SendTile(X, Y, Vw, Vh) Then
        Begin
          SprUnindex;
          ScreenUpdate := False;
          Exit;
        End;
      X := X + TileSz;
    End;
    Y := Y + TileSz;
  End;
  SprUnindex;
  FullRefresh := False;
  ScreenUpdate := FpFlush;
End;

{ pointeur du client cache (le pointeur d'OS/2 est dans l'image) }
Function SendPointerNull : Boolean;
Begin
  If FastOut Then
  Begin
    { action 0, longueur 5, code 5 (PTR_NULL), taille 0 }
    Fp[0] := 0; Fp[1] := 5; Fp[2] := 5; Fp[3] := 0; Fp[4] := 0;
    SendPointerNull := TlsWrite(@Fp, 5);
  End
  Else
  Begin
    S16(@Tx, 33, 1); S16(@Tx, 35, 0); S32(@Tx, 37, 0);
    SendPointerNull := SendData(27, 8);
  End;
End;

{ --- pointeur dessine par le client (demande 218) ---
  Le pointeur de PM est un lutin dessine dans l'ecran. Sans ce qui suit,
  il partait au client comme le reste de l'image : chaque mouvement de
  la souris faisait l'aller-retour client -> serveur -> client, attendait
  l'examen suivant de l'ecran (80 ms) et renvoyait une ou deux tuiles ; le
  pointeur avancait par sauts, une douzaine de fois par seconde, en retard
  de la latence du reseau (nuage AWS : dizaines de ms). Comme Windows,
  le serveur envoie maintenant la FORME du pointeur (Color Pointer Update,
  TS_COLORPOINTERATTRIBUTE : 24 bits, masque ET de 1 bit, lignes de bas en
  haut) et le client le dessine lui-meme a la position de sa souris : le
  mouvement est local et fluide quelle que soit la latence. Le pointeur
  est retire de l'image envoyee (pels gardes par PMWIN). Formes deja
  envoyees : Cached Pointer Update (cache du client : colorPointerCacheSize
  et pointerCacheSize annonces). Pointeur cache par un programme
  (WinShowPointer) : PTR_NULL. ClientPointer=0 dans RDPSRV.CFG (ou un
  client sans cache de pointeurs) : comportement d'avant (pointeur dans
  l'image, pointeur du client cache). }

Procedure PtrReset;
Var K : LongInt;
Begin
  PtrNSlot := CliColorPtr;
  If (CliPtrCache > 0) And (CliPtrCache < PtrNSlot) Then PtrNSlot := CliPtrCache;
  If PtrNSlot > 16 Then PtrNSlot := 16;
  PtrCli := CfgPtrCli And (PtrNSlot > 0);
  For K := 0 To 15 Do PtrKeys[K] := -1;
  PtrNext := 0; PtrSentVis := False; PtrSentKey := -2;
End;

{ TS_COLORPOINTERATTRIBUTE de la forme SprInfo en B^[O] (cache Slot) ;
  rend la longueur }
Function PtrAttr(B : PBytes; O, Slot : LongInt) : LongInt;
Var Sz, R, C, Xr, Ar, Xo, Ao, Op, Wh, K, V : LongInt;
Begin
  Sz := SprInfo[2];
  If (Sz <> 16) And (Sz <> 32) Then Sz := 16;
  Xr := Sz * 3;                       { ligne du masque XOR (paire) }
  Ar := ((Sz + 15) Div 16) * 2;       { ligne du masque ET }
  S16(B, O, Slot);
  S16(B, O + 2, MaxI(0, MinI(SprInfo[3], Sz - 1))); S16(B, O + 4, MaxI(0, MinI(SprInfo[4], Sz - 1)));
  S16(B, O + 6, Sz); S16(B, O + 8, Sz);
  S16(B, O + 10, Ar * Sz); S16(B, O + 12, Xr * Sz);
  Xo := O + 14; Ao := Xo + Xr * Sz;
  Zero(@B^[Ao], Ar * Sz);
  For R := 0 To Sz - 1 Do
  Begin
    { rangee R (depuis le haut) rangee en Sz - 1 - R (de bas en haut) }
    K := Sz - 1 - R;
    Op := SprInfo[8 + R]; Wh := SprInfo[40 + R];
    For C := 0 To Sz - 1 Do
    Begin
      If ((Op Shr (31 - C)) And 1) <> 0 Then
      Begin
        If ((Wh Shr (31 - C)) And 1) <> 0 Then V := 255 Else V := 0;
      End
      Else
      Begin
        V := 0;
        B^[Ao + K * Ar + (C Shr 3)] := B^[Ao + K * Ar + (C Shr 3)] Or ($80 Shr (C And 7));
      End;
      B^[Xo + K * Xr + C * 3] := V; B^[Xo + K * Xr + C * 3 + 1] := V; B^[Xo + K * Xr + C * 3 + 2] := V;
    End;
  End;
  B^[Ao + Ar * Sz] := 0;               { octet de remplissage (facultatif) }
  PtrAttr := 14 + Xr * Sz + Ar * Sz + 1;
End;

{ forme SprInfo au client : Color Pointer (Cached = False) ou Cached Pointer }
Function PtrSend(Slot : LongInt; Cached : Boolean) : Boolean;
Var L : LongInt;
Begin
  If FastOut Then
  Begin
    { FASTPATH_UPDATETYPE_COLOR (9) ou FASTPATH_UPDATETYPE_CACHED (10) }
    If Cached Then
    Begin
      S16(@Fp, 6, Slot); L := 2; Fp[3] := 10;
    End
    Else
    Begin
      L := PtrAttr(@Fp, 6, Slot); Fp[3] := 9;
    End;
    Fp[0] := 0;
    Fp[1] := $80 Or (((L + 6) Shr 8) And $7F); Fp[2] := (L + 6) And 255;
    S16(@Fp, 4, L);
    PtrSend := TlsWrite(@Fp, L + 6);
  End
  Else
  Begin
    { PDU Pointer (27) : TS_PTRMSGTYPE_COLOR (6) ou TS_PTRMSGTYPE_CACHED (7) }
    S16(@Tx, 35, 0);
    If Cached Then
    Begin
      S16(@Tx, 33, 7); S16(@Tx, 37, Slot); L := 2;
    End
    Else
    Begin
      S16(@Tx, 33, 6); L := PtrAttr(@Tx, 37, Slot);
    End;
    PtrSend := SendData(27, 4 + L);
  End;
  If Cached Then Inc(PtrCached) Else Inc(PtrSent);
End;

{ apres chaque examen de l'ecran : forme, ou pointeur cache, si elle a change }
Function PtrUpdate : Boolean;
Var K, Key, Slot : LongInt;
Begin
  PtrUpdate := True;
  If Not PtrCli Then Exit;
  If (SprInfo[0] And 1) = 0 Then
  Begin
    { pas de pointeur (cache par un programme, ou PM en mode texte) }
    If PtrSentVis Or (PtrSentKey = -2) Then PtrUpdate := SendPointerNull;
    PtrSentVis := False; PtrSentKey := -1;
    Exit;
  End;
  Key := SprInfo[1];
  If PtrSentVis And (Key = PtrSentKey) Then Exit;
  Slot := -1;
  For K := 0 To PtrNSlot - 1 Do
    If PtrKeys[K] = Key Then Slot := K;
  If Slot >= 0 Then PtrUpdate := PtrSend(Slot, True)
  Else
  Begin
    Slot := PtrNext;
    PtrNext := (PtrNext + 1) Mod PtrNSlot;
    PtrKeys[Slot] := Key;
    PtrUpdate := PtrSend(Slot, False);
  End;
  PtrSentVis := True; PtrSentKey := Key;
End;

{ --- entrees du client --- }

Procedure MouseEvent(Fl, X, Y : LongInt);
Var W, B : LongInt;
Begin
  If (X >= 0) And (X < ScrW) Then MouX := X;
  If (Y >= 0) And (Y < ScrH) Then MouY := Y;
  W := 0;
  If (Fl And $0200) <> 0 Then
  Begin
    { molette : 120 par cran, positif vers le haut }
    B := Fl And $FF;
    If (Fl And $0100) <> 0 Then B := -(256 - B);
    If B > 0 Then W := -MaxI(1, B Div 120) Else If B < 0 Then W := MaxI(1, (-B) Div 120);
    InjMouse(MouX, MouY, MouBtn, W);
    Exit;
  End;
  B := 0;
  If (Fl And $1000) <> 0 Then B := 1;
  If (Fl And $2000) <> 0 Then B := 2;
  If (Fl And $4000) <> 0 Then B := 4;
  If B <> 0 Then
  Begin
    If (Fl And $8000) <> 0 Then MouBtn := MouBtn Or B Else MouBtn := MouBtn And Not B;
  End;
  InjMouse(MouX, MouY, MouBtn, 0);
End;

{ entrees du chemin rapide (PDU en Pdu, N octets) }
Procedure FastInput(N : LongInt);
Var P, Cnt, I, H, Code, Fl : LongInt;
Begin
  Cnt := (Pdu[0] Shr 2) And 15;
  If (Pdu[1] And $80) <> 0 Then P := 3 Else P := 2;
  If Cnt = 0 Then
  Begin
    If P >= N Then Exit;
    Cnt := Pdu[P]; Inc(P);
  End;
  For I := 1 To Cnt Do
  Begin
    If P >= N Then Exit;
    H := Pdu[P]; Inc(P);
    Code := H Shr 5; Fl := H And $1F;
    Case Code Of
      0 :
        Begin
          If P + 1 > N Then Exit;
          InjKey(Pdu[P], (Fl And 2) <> 0, (Fl And 1) <> 0);
          Inc(P);
        End;
      1 :
        Begin
          If P + 6 > N Then Exit;
          MouseEvent(G16(@Pdu, P), G16(@Pdu, P + 2), G16(@Pdu, P + 4));
          P := P + 6;
        End;
      2 : P := P + 6;
      3 : InjSync(Fl);
      4 : P := P + 2;
      5 : P := P + 6;
      6 : P := P + 4;
    Else
      Exit;
    End;
  End;
End;

{ entrees du chemin lent (TS_INPUT_PDU_DATA en A) }
Procedure SlowInput(A, N : LongInt);
Var Cnt, I, P, Typ, Fl : LongInt;
Begin
  If A + 4 > N Then Exit;
  Cnt := G16(@Pdu, A);
  P := A + 4;
  For I := 1 To Cnt Do
  Begin
    If P + 12 > N Then Exit;
    Typ := G16(@Pdu, P + 4);
    Fl := G16(@Pdu, P + 6);
    Case Typ Of
      0 : InjSync(G32(@Pdu, P + 8));
      4 : InjKey(G16(@Pdu, P + 8), (Fl And $0100) <> 0, (Fl And $8000) <> 0);
      $8001 : If P + 12 <= N Then MouseEvent(Fl, G16(@Pdu, P + 8), G16(@Pdu, P + 10));
    End;
    P := P + 12;
  End;
End;

{ PDU du canal d'E/S : partage (A : en-tete de controle) ; rend Faux si
  la session doit finir }
Function SharePdu(A, N : LongInt) : Boolean;
Var Typ, T2, D, K, L, T, R, B : LongInt; Why : String[40];
Begin
  SharePdu := True;
  If A + 6 > N Then Exit;
  Typ := G16(@Pdu, A + 2) And $0F;
  If Typ = 3 Then
  Begin
    ConfirmActive(A + 6, N);
    Exit;
  End;
  If (Typ <> 7) Or (A + 18 > N) Then Exit;
  T2 := Pdu[A + 14];
  D := A + 18;
  Case T2 Of
    31 :
      Begin
        S16(@Tx, 33, 1); S16(@Tx, 35, UserChan);
        SharePdu := SendData(31, 4);
      End;
    20 :
      If D + 2 <= N Then
      Begin
        K := G16(@Pdu, D);
        If K = 4 Then
        Begin
          S16(@Tx, 33, 4); S16(@Tx, 35, 0); S32(@Tx, 37, 0);
          SharePdu := SendData(20, 8);
        End
        Else If K = 1 Then
        Begin
          S16(@Tx, 33, 2); S16(@Tx, 35, UserChan); S32(@Tx, 37, SrvChan);
          SharePdu := SendData(20, 8);
        End;
      End;
    39 :
      Begin
        { Font List -> Font Map : la session est prete }
        S16(@Tx, 33, 0); S16(@Tx, 35, 0); S16(@Tx, 37, 3); S16(@Tx, 39, 4);
        If Not SendData(40, 8) Then
        Begin
          SharePdu := False;
          Exit;
        End;
        If Not Active Then
        Begin
          Active := True;
          PtrReset;
          If PtrCli Then Why := ', pointeur dessin'#130' par le client' Else Why := '';
          LogMsg('Session ouverte : ' + SessUser + ' depuis ' + IpStr(SessIp) + ' (' + SessClient + ', ' +
                 IStr(ScrW) + ' x ' + IStr(ScrH) + ', ' + SessTls + Why + ').');
        End;
        FullRefresh := True;
        { pointeur du client : sa forme part avec le premier examen de
          l'ecran (PtrUpdate) ; sinon le pointeur est dans l'image }
        If PtrCli Then PtrSentKey := -2
        Else SharePdu := SendPointerNull;
      End;
    28 : SlowInput(D, N);
    33 :
      Begin
        { Refresh Rect : tout l'ecran est renvoye }
        FullRefresh := True;
      End;
    35 :
      If D + 1 <= N Then
      Begin
        Suppress := Pdu[D] = 0;
        If Not Suppress Then FullRefresh := True;
      End;
    36 :
      Begin
        RdpWhy := 'fermeture demand'#130'e par le client';
        SharePdu := False;
      End;
  End;
  L := 0; T := 0; R := 0; B := 0;
End;

{ ==================================================================== }
{ Presse-papiers partage (demande 391) : canal virtuel statique         }
{ "cliprdr" (MS-RDPECLIP), texte seulement                              }
{ ==================================================================== }
{ Le client RDP (case Presse-papiers de Connexion Bureau a distance,
  /clipboard de FreeRDP) demande le canal "cliprdr" dans CS_NET ; le
  serveur lui donne un numero MCS (SC_NET) et le client s'y joint.
  Chaque message passe dans une ou plusieurs PDU MCS du canal, precedees
  de l'en-tete CHANNEL_PDU_HEADER (longueur totale, drapeaux FIRST 1,
  LAST 2, SHOW_PROTOCOL 10h) : les morceaux du client sont recolles dans
  VcBuf, ceux du serveur font au plus 1600 octets (VCChunkSize de la
  Virtual Channel Capability).

  Echanges (en-tete CLIPRDR_HEADER : msgType, msgFlags, dataLen) :
    - session active (Font Map envoye) : le serveur envoie CB_CLIP_CAPS
      (7, version 2, sans noms longs : liste de formats a noms courts de
      32 octets) puis CB_MONITOR_READY (1) ;
    - le client repond CB_CLIP_CAPS puis CB_FORMAT_LIST (2) avec les
      formats de son presse-papiers, et de meme a chaque copie : le
      serveur accuse (CB_FORMAT_LIST_RESPONSE 3, CB_RESPONSE_OK) et
      demande tout de suite le texte (CB_FORMAT_DATA_REQUEST 4) en
      CF_UNICODETEXT (13), sinon CF_TEXT (1, Windows-1252) ou CF_OEMTEXT
      (7, page 850) ; la reponse (CB_FORMAT_DATA_RESPONSE 5) est
      convertie en page 850 (comme VBOXGST : guillemets et tirets
      typographiques remplaces, caracteres absents de la page 850 : ?)
      et devient le presse-papiers texte du systeme (KrnTaskCtl 140) ;
      PMWIN.DLL le recopie en CF_TEXT dans Presentation Manager en
      300 ms au plus, et les sessions plein ecran le collent par Maj+Inser ;
    - texte copie dans OS2-Zero (Presentation Manager, Ctrl+Inser en
      plein ecran, bash...) : la version du presse-papiers du systeme
      (KrnTaskCtl 142) change ; le serveur l'examine toutes les 300 ms et
      annonce CF_UNICODETEXT au client (CB_FORMAT_LIST) ; quand
      l'utilisateur colle chez le client, celui-ci demande le texte
      (CB_FORMAT_DATA_REQUEST 13) et le serveur le lui rend en UTF-16
      (fins de ligne CR LF, 0 final) ; un autre format : CB_RESPONSE_FAIL ;
    - un texte venu du client n'est pas renvoye au client (ClipSeen = la
      version qu'il a produite) ;
    - textes de 32 Ko au plus (presse-papiers du systeme) ; fichiers,
      images et formats riches ne sont pas transmis (pas annonces).
  Clipboard=0 dans RDPSRV.CFG (case de Serveur -> Parametres) : le canal
  est ignore, rien n'est partage.
  Sous Linux (essais) : le presse-papiers du systeme est le fichier
  nomme par RDPSRV_CLIPIN (relu a chaque examen) ; le texte recu du
  client est ecrit dans RDPSRV_CLIPOUT. }

Const
  ClipCap = 32767;                     { presse-papiers du systeme : 32 Ko }
  VcCap = 320000;                      { message recolle (le reste est ignore) : liste de 540 fichiers }
  VcChunk = 1600;
  { formats enregistres annonces par le serveur (fichiers, demande 402) :
    numeros du serveur, le client les reconnait par leur nom }
  CfFgd = $C0BC;                       { FileGroupDescriptorW }
  CfFc = $C0BA;                        { FileContents }
  CfDe = $C0C1;                        { Preferred DropEffect }
  { Windows-1252 80h a 9Fh -> Unicode }
  W1252 : Array[0..31] Of LongInt = (
    $20AC, $003F, $201A, $0192, $201E, $2026, $2020, $2021, $02C6, $2030, $0160, $2039, $0152, $003F,
    $017D, $003F, $003F, $2018, $2019, $201C, $201D, $2022, $2013, $2014, $02DC, $2122, $0161, $203A,
    $0153, $003F, $017E, $0178);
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
  ClipOn : Boolean;                    { Monitor Ready envoye }
  ClipSeen, ClipNext, ClipAsk : LongInt;
  ClipRecv, ClipSent : LongInt;        { textes recus du client et envoyes au client }
  ClipTxt : Array[0..ClipCap + 1] Of Byte;
  VcBuf : Array[0..VcCap - 1] Of Byte;
  VcLen, VcTot : LongInt;
  VcOut : Array[0..ClipCap * 2 + 64] Of Byte;
  { capacites (demandes 401 et 402) : generalFlags du serveur et du client,
    intersection (noms longs, fichiers) }
  ClipSrvFl, ClipCliFl : LongInt;
  ClipLong, ClipFiles : Boolean;
  ClipAskK : LongInt;                  { 1 : texte demande ; 2 : liste de fichiers }
  ClipCliFgd : LongInt;                { numero de FileGroupDescriptorW chez le client (0 : aucun) }
  ClipCliTxt : LongInt;                { meilleur format de texte du client (repli si pas de fichiers) }
  ClipSrvKind : LongInt;               { annonce du serveur : 0 aucune, 1 texte, 2 fichiers }
{$IFNDEF OS2PC}
  TstClipSeq, TstClipLen : LongInt;
  TstClip : Array[0..ClipCap + 1] Of Byte;
  { essais (demande 402) : liste de fichiers "copies dans l'Explorateur" (RDPSRV_FILEIN) }
  TstFiLen : LongInt;
  TstFi : Array[0..ClipCap + 1] Of Byte;
  TstClp : Array[0..65535] Of Byte;    { \SHAREMEM\EXPLORER.CLP simule }
  TstDat : Array[0..1023] Of Byte;     { \SHAREMEM\RDPCLIP.DAT simule }
{$ENDIF}

{ fonctions du presse-papiers de fichiers (plus bas, demande 402) }
Function FcOffer : Boolean; Forward;
Procedure FcGen(Gen, Off, N : LongInt; Dst : PBytes); Forward;
Function FcSendList : Boolean; Forward;
Function FcContentsReq(Dl : LongInt) : Boolean; Forward;
Function FcContentsResp(Fl, Dl : LongInt) : Boolean; Forward;
Function FcListIn(Dl : LongInt) : Boolean; Forward;
Procedure FcListGone; Forward;
Function FcHaveList : Boolean; Forward;

{ --- presse-papiers texte du systeme (page 850) --- }
{$IFDEF OS2PC}
Function ClipSeqNow : LongInt;
Begin
  ClipSeqNow := KTaskCtl(142, 0, 0, 0);
End;

{ texte dans ClipTxt (0 final) ; rend sa longueur }
Function ClipGet : LongInt;
Var N : LongInt;
Begin
  N := KTaskCtl(141, LongInt(@ClipTxt), ClipCap + 1, 0);
  If N > ClipCap Then N := ClipCap;
  If N < 0 Then N := 0;
  ClipTxt[N] := 0;
  ClipGet := N;
End;

{ ClipTxt (N octets) devient le presse-papiers ; rend la nouvelle version }
Function ClipPut(N : LongInt) : LongInt;
Begin
  ClipTxt[N] := 0;
  ClipPut := KTaskCtl(140, LongInt(@ClipTxt), N, 0);
End;
{$ELSE}
{ essais sous Linux (demande 402) : RDPSRV_FILEIN nomme un fichier de
  chemins (un par ligne) ; quand il change, c'est comme si l'Explorateur
  d'OS2-Zero avait copie ces fichiers : EXPLORER.CLP simule (mode 1, la
  liste, le texte) et presse-papiers texte = les chemins }
Function TstFilesIn : Boolean;
Var H, N, K, Q, T, C : LongInt; B : Array[0..ClipCap] Of Byte; Same : Boolean; S : String;
Begin
  TstFilesIn := False;
  If PEnv('RDPSRV_FILEIN') = '' Then Exit;
  If Not POpenRead(PEnv('RDPSRV_FILEIN'), H) Then Exit;
  N := PRead(H, @B, ClipCap);
  PClose(H);
  If N < 0 Then N := 0;
  Same := N = TstFiLen;
  K := 0;
  While Same And (K < N) Do
  Begin
    If B[K] <> TstFi[K] Then Same := False;
    Inc(K);
  End;
  If Same Then Exit;
  Move(B, TstFi, N);
  TstFiLen := N;
  FillChar(TstClp, SizeOf(TstClp), 0);
  Q := 16; T := 32768; S := ''; C := 0;
  For K := 0 To N Do
    If (K = N) Or (B[K] = 10) Or (B[K] = 13) Then
    Begin
      If (S <> '') And (Q + Length(S) + 1 < 32000) And (T + Length(S) + 2 < 65000) Then
      Begin
        Move(S[1], TstClp[Q], Length(S)); Q := Q + Length(S) + 1;
        If C > 0 Then
        Begin
          TstClp[T] := 13; TstClp[T + 1] := 10; T := T + 2;
        End;
        Move(S[1], TstClp[T], Length(S)); T := T + Length(S);
        Inc(C);
      End;
      S := '';
    End
    Else If Length(S) < 255 Then S := S + Chr(B[K]);
  S32(@TstClp, 4, C);
  S32(@TstClp, 0, 1);
  TstClipLen := T - 32768;
  Move(TstClp[32768], TstClip, TstClipLen);
  TstClip[TstClipLen] := 0;
  Inc(TstClipSeq);
  TstFilesIn := True;
End;

Function ClipSeqNow : LongInt;
Var H, N, K : LongInt; B : Array[0..ClipCap] Of Byte; Same : Boolean;
Begin
  If TstFilesIn Then
  Begin
    ClipSeqNow := TstClipSeq;
    Exit;
  End;
  ClipSeqNow := TstClipSeq;
  If PEnv('RDPSRV_CLIPIN') = '' Then Exit;
  If Not POpenRead(PEnv('RDPSRV_CLIPIN'), H) Then Exit;
  N := PRead(H, @B, ClipCap);
  PClose(H);
  If N < 0 Then N := 0;
  Same := N = TstClipLen;
  K := 0;
  While Same And (K < N) Do
  Begin
    If B[K] <> TstClip[K] Then Same := False;
    Inc(K);
  End;
  If Same Then Exit;
  Move(B, TstClip, N);
  TstClipLen := N;
  Inc(TstClipSeq);
  ClipSeqNow := TstClipSeq;
End;

Function ClipGet : LongInt;
Begin
  Move(TstClip, ClipTxt, TstClipLen);
  ClipTxt[TstClipLen] := 0;
  ClipGet := TstClipLen;
End;

Function ClipPut(N : LongInt) : LongInt;
Var H : LongInt;
Begin
  ClipTxt[N] := 0;
  If PEnv('RDPSRV_CLIPOUT') <> '' Then
    If POpenWrite(PEnv('RDPSRV_CLIPOUT'), False, H) Then
    Begin
      Dummy := PWrite(H, @ClipTxt, N);
      PClose(H);
    End;
  { le fichier d'entree n'est pas change : la version suit le texte recu }
  Inc(TstClipSeq);
  ClipPut := TstClipSeq;
End;
{$ENDIF}

{ --- conversions --- }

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

{ texte du client (VcBuf[O..O+L), format Fmt) -> ClipTxt ; rend la longueur }
Function FromClient(O, L, Fmt : LongInt) : LongInt;
Var K, N, C, D : LongInt;
Begin
  N := 0; K := 0;
  While (K < L) And (N < ClipCap) Do
  Begin
    If Fmt = 13 Then
    Begin
      If K + 1 >= L Then Break;
      C := VcBuf[O + K] Or (VcBuf[O + K + 1] Shl 8);
      K := K + 2;
      If (C >= $D800) And (C <= $DBFF) Then
      Begin
        K := K + 2;                    { hors du plan de base (emoji...) }
        C := Ord('?');
      End;
    End
    Else
    Begin
      C := VcBuf[O + K];
      Inc(K);
      If Fmt = 7 Then
      Begin
        If C >= $80 Then C := Cp850[C - $80];
      End
      Else If (C >= $80) And (C <= $9F) Then C := W1252[C - $80];
    End;
    If C = 0 Then Break;
    D := UniTo850(C);
    If D >= 0 Then
    Begin
      If D = 0 Then D := Ord('?');
      ClipTxt[N] := D;
      Inc(N);
      If (C = $2026) And (N + 2 <= ClipCap) Then
      Begin
        ClipTxt[N] := 46; ClipTxt[N + 1] := 46;
        N := N + 2;
      End;
    End;
  End;
  ClipTxt[N] := 0;
  FromClient := N;
End;

{ ClipTxt (N octets, page 850) -> VcOut + 8 en UTF-16 (CR LF, 0 final) ;
  rend la taille en octets }
Function ToClient(N : LongInt) : LongInt;
Var K, M, C, P : LongInt;
Begin
  M := 8; P := 0;
  For K := 0 To N - 1 Do
  Begin
    C := ClipTxt[K];
    If M + 6 > SizeOf(VcOut) Then Break;
    If (C = 10) And (P <> 13) Then
    Begin
      VcOut[M] := 13; VcOut[M + 1] := 0;
      M := M + 2;
    End;
    If C >= $80 Then C := Cp850[C - $80];
    VcOut[M] := C And 255; VcOut[M + 1] := C Shr 8;
    M := M + 2;
    P := ClipTxt[K];
  End;
  VcOut[M] := 0; VcOut[M + 1] := 0;
  ToClient := M + 2 - 8;
End;

{ ClipTxt (N octets, page 850) -> VcOut + 8 en CF_TEXT (Windows-1252) ou
  CF_OEMTEXT (page 850, celle de CF_LOCALE 040Ch) : CR LF, 0 final ;
  rend la taille en octets (demande 401 : les quatre formats de texte
  annonces, comme xrdp, sont servis) }
Function ToClientA(N, Fmt : LongInt) : LongInt;
Var K, M, C, P, J : LongInt;
Begin
  M := 8; P := 0;
  For K := 0 To N - 1 Do
  Begin
    C := ClipTxt[K];
    If M + 7 > SizeOf(VcOut) Then Break;
    If (C = 10) And (P <> 13) Then
    Begin
      VcOut[M] := 13;
      Inc(M);
    End;
    If (Fmt = 1) And (C >= $80) Then
    Begin
      C := Cp850[C - $80];
      If C > $FF Then
      Begin
        J := 0;
        While (J < 32) And (W1252[J] <> C) Do Inc(J);
        If J < 32 Then C := $80 + J Else C := Ord('?');
      End
      Else If C < $A0 Then C := Ord('?');
    End;
    VcOut[M] := C;
    Inc(M);
    P := ClipTxt[K];
  End;
  VcOut[M] := 0;
  ToClientA := M + 1 - 8;
End;

{ --- envoi d'un message CLIPRDR ---
  En-tete (8 octets) et Pre octets de VcOut[8..], puis GLen octets
  produits par FcGen (Gen 1 : liste de fichiers, 2 : contenu d'un
  fichier), puis 4 octets nuls, comme Windows, xrdp et rdesktop (dataLen
  ne les compte pas). Morceaux de 1600 octets au plus ; drapeaux FIRST et
  LAST seulement : CHANNEL_FLAG_SHOW_PROTOCOL n'est jamais envoye par un
  serveur (Windows, xrdp, FreeRDP en mode serveur ; MS-RDPBCGR 2.2.1.3.4.1
  : l'option SHOW_PROTOCOL du client est ignoree par le serveur) : mstsc
  passerait alors l'en-tete du canal a son presse-papiers avec le message
  (demande 401). }
Function ClipSendG(Typ, Fl, Pre, GLen, Gen : LongInt) : Boolean;
Var Tot, O, C, F, K, A, N : LongInt;
Begin
  ClipSendG := True;
  If ClipChan = 0 Then Exit;
  S16(@VcOut, 0, Typ); S16(@VcOut, 2, Fl); S32(@VcOut, 4, Pre + GLen);
  Tot := 8 + Pre + GLen + 4;
  O := 0;
  Repeat
    C := Tot - O;
    If C > VcChunk Then C := VcChunk;
    F := 0;
    If O = 0 Then F := F Or 1;
    If O + C >= Tot Then F := F Or 2;
    S32(@Tx, 15, Tot); S32(@Tx, 19, F);
    K := 0;
    While K < C Do
    Begin
      A := O + K;
      If A < 8 + Pre Then
      Begin
        N := MinI(C - K, 8 + Pre - A);
        Move(VcOut[A], Tx[23 + K], N);
      End
      Else If A < 8 + Pre + GLen Then
      Begin
        N := MinI(C - K, 8 + Pre + GLen - A);
        FcGen(Gen, A - 8 - Pre, N, @Tx[23 + K]);
      End
      Else
      Begin
        N := C - K;
        FillChar(Tx[23 + K], N, 0);
      End;
      K := K + N;
    End;
    If Not SendMcs(ClipChan, C + 8) Then
    Begin
      ClipSendG := False;
      Exit;
    End;
    O := O + C;
  Until O >= Tot;
End;

Function ClipSend(Typ, Fl, Len : LongInt) : Boolean;
Begin
  ClipSend := ClipSendG(Typ, Fl, Len, 0, 0);
End;

{ un format de la Format List du serveur en VcOut[K..] : noms longs
  (CLIPRDR_LONG_FORMAT_NAME, UTF-16 termine par 0) si le client et le
  serveur les annoncent, sinon noms courts de 32 octets en ASCII
  (CB_ASCII_NAMES) ; rend la position suivante }
Function ClipFmt(K, Id : LongInt; Nm : String) : LongInt;
Var J : LongInt;
Begin
  S32(@VcOut, K, Id);
  K := K + 4;
  If ClipLong Then
  Begin
    For J := 1 To Length(Nm) Do
    Begin
      VcOut[K] := Ord(Nm[J]); VcOut[K + 1] := 0;
      K := K + 2;
    End;
    VcOut[K] := 0; VcOut[K + 1] := 0;
    K := K + 2;
  End
  Else
  Begin
    FillChar(VcOut[K], 32, 0);
    For J := 1 To MinI(Length(Nm), 31) Do VcOut[K + J - 1] := Ord(Nm[J]);
    K := K + 32;
  End;
  ClipFmt := K;
End;

Function ClipFmtFlags : LongInt;
Begin
  If ClipLong Then ClipFmtFlags := 0 Else ClipFmtFlags := 4;
End;

{ debut de la session active : capacites et Monitor Ready }
Function ClipStart : Boolean;
Begin
  ClipStart := True;
  If (ClipChan = 0) Or ClipOn Or Not CfgClip Then Exit;
  ClipOn := True;
  ClipSeen := ClipSeqNow;
  ClipNext := PTicks + 300;
  { generalFlags : CB_USE_LONG_FORMAT_NAMES (2) ; fichiers (demande 402) :
    CB_STREAM_FILECLIP_ENABLED (4) et CB_FILECLIP_NO_FILE_PATHS (8) ; ni
    verrouillage (CB_CAN_LOCK_CLIPDATA) ni fichiers de plus de 4 Go. Tant
    que le client n'a pas repondu par ses capacites : version 1, aucun
    drapeau (MS-RDPECLIP 3.1.5.1) }
  ClipSrvFl := 2;
  If CfgClipFiles Then ClipSrvFl := ClipSrvFl Or 4 Or 8;
  ClipCliFl := 0; ClipLong := False; ClipFiles := False;
  ClipCliFgd := 0; ClipSrvKind := 0; ClipAskK := 0;
  { CLIPRDR_CAPS : 1 jeu, CB_CAPSTYPE_GENERAL (12 octets), version 2 }
  S16(@VcOut, 8, 1); S16(@VcOut, 10, 0);
  S16(@VcOut, 12, 1); S16(@VcOut, 14, 12); S32(@VcOut, 16, 2); S32(@VcOut, 20, ClipSrvFl);
  If Not ClipSend(7, 0, 16) Then
  Begin
    ClipStart := False;
    Exit;
  End;
  ClipStart := ClipSend(1, 0, 0);
  LogMsg('Presse-papiers partag'#130' avec le client (canal cliprdr).');
End;

{ toutes les 300 ms : texte ou fichiers copies dans OS2-Zero -> annonce au client }
Function ClipPoll : Boolean;
Var S, K : LongInt;
Begin
  ClipPoll := True;
  If Not ClipOn Then Exit;
  If PTicks - ClipNext < 0 Then Exit;
  ClipNext := PTicks + 300;
  S := ClipSeqNow;
  If (S = 0) Or (S = ClipSeen) Then Exit;
  ClipSeen := S;
  K := 8;
  If ClipFiles And FcOffer Then
  Begin
    { fichiers copies dans l'Explorateur ou sur le bureau (demande 402) :
      formats enregistres, reconnus par leur nom chez le client }
    ClipSrvKind := 2;
    K := ClipFmt(K, CfFgd, 'FileGroupDescriptorW');
    K := ClipFmt(K, CfFc, 'FileContents');
    K := ClipFmt(K, CfDe, 'Preferred DropEffect');
  End
  Else
  Begin
    { texte (demande 401) : CF_UNICODETEXT, CF_LOCALE, CF_TEXT et
      CF_OEMTEXT, tous servis (comme xrdp) }
    ClipSrvKind := 1;
    K := ClipFmt(K, 13, '');
    K := ClipFmt(K, 16, '');
    K := ClipFmt(K, 1, '');
    K := ClipFmt(K, 7, '');
  End;
  ClipPoll := ClipSend(2, ClipFmtFlags, K - 8);
End;

{ nom d'un format du client (UTF-16 ou ASCII) en VcBuf[K..] : au plus Max
  octets, arret au 0 ; rend le nombre d'octets lus (0 compris) }
Function ClipName(K, Max : LongInt; Uni : Boolean; Var S : String) : LongInt;
Var J, C : LongInt;
Begin
  S := ''; J := 0;
  While J < Max Do
  Begin
    If Uni Then
    Begin
      If J + 1 >= Max Then
      Begin
        J := Max;
        Break;
      End;
      C := VcBuf[K + J] Or (VcBuf[K + J + 1] Shl 8);
      J := J + 2;
    End
    Else
    Begin
      C := VcBuf[K + J];
      Inc(J);
    End;
    If C = 0 Then Break;
    If (C < 32) Or (C > 126) Then C := Ord('?');
    If Length(S) < 64 Then S := S + Chr(C);
  End;
  ClipName := J;
End;

{ message CLIPRDR complet du client (VcBuf, L octets) }
Function ClipMsg(L : LongInt) : Boolean;
Var Typ, Fl, Dl, K, F, Best, N, T, Ln, E : LongInt; S : String;
Begin
  ClipMsg := True;
  If (L < 8) Or Not ClipOn Then Exit;
  Typ := G16(@VcBuf, 0); Fl := G16(@VcBuf, 2); Dl := G32(@VcBuf, 4);
  If (Dl < 0) Or (Dl > L - 8) Then Dl := L - 8;
  E := 8 + Dl;
  Case Typ Of
    7 :
      Begin
        { CB_CLIP_CAPS du client : on garde l'intersection des drapeaux }
        If Dl >= 4 Then
        Begin
          N := G16(@VcBuf, 8);
          K := 12;
          While (N > 0) And (K + 4 <= E) Do
          Begin
            T := G16(@VcBuf, K); Ln := G16(@VcBuf, K + 2);
            If Ln < 4 Then Break;
            If (T = 1) And (Ln >= 12) And (K + 12 <= E) Then ClipCliFl := G32(@VcBuf, K + 8);
            K := K + Ln;
            Dec(N);
          End;
        End;
        F := ClipSrvFl And ClipCliFl;
        ClipLong := (F And 2) <> 0;
        ClipFiles := CfgClipFiles And ((F And 4) <> 0);
        S := 'Presse-papiers : capacit'#130's du client ' + Hex8(ClipCliFl) + ' (noms longs ';
        If ClipLong Then S := S + 'oui' Else S := S + 'non';
        S := S + ', fichiers ';
        If ClipFiles Then S := S + 'oui).' Else S := S + 'non).';
        LogMsg(S);
      End;
    2 :
      Begin
        { CB_FORMAT_LIST : le client a le presse-papiers ; accuse, puis
          demande les fichiers (FileGroupDescriptorW) ou le texte }
        ClipSrvKind := 0;
        FcListGone;
        If Not ClipSend(3, 1, 0) Then
        Begin
          ClipMsg := False;
          Exit;
        End;
        Best := 0; ClipCliFgd := 0;
        K := 8;
        While K + 4 <= E Do
        Begin
          F := G32(@VcBuf, K);
          K := K + 4;
          If ClipLong Then K := K + ClipName(K, E - K, True, S)
          Else
          Begin
            If K + 32 > E Then Break;
            Dummy := ClipName(K, 32, (Fl And 4) = 0, S);
            K := K + 32;
          End;
          If F = 13 Then Best := 13
          Else If (F = 1) And (Best <> 13) Then Best := 1
          Else If (F = 7) And (Best = 0) Then Best := 7;
          { nom court en UTF-16 : 16 caracteres au plus ("FileGroupDescrip") }
          If (F >= $C000) And ((S = 'FileGroupDescriptorW') Or (S = 'FileGroupDescrip')) Then ClipCliFgd := F;
        End;
        ClipAsk := 0; ClipAskK := 0; ClipCliTxt := Best;
        { fichiers d'abord ; un client qui annonce aussi du texte (FreeRDP
          annonce tous ses formats) : le texte si la liste est refusee ou vide }
        If ClipFiles And (ClipCliFgd <> 0) Then
        Begin
          ClipAsk := ClipCliFgd; ClipAskK := 2;
        End
        Else If Best <> 0 Then
        Begin
          ClipAsk := Best; ClipAskK := 1;
        End;
        If ClipAsk <> 0 Then
        Begin
          S32(@VcOut, 8, ClipAsk);
          ClipMsg := ClipSend(4, 0, 4);
        End;
      End;
    4 :
      Begin
        { CB_FORMAT_DATA_REQUEST : ce que le serveur a annonce }
        F := 0;
        If Dl >= 4 Then F := G32(@VcBuf, 8);
        If (ClipSrvKind = 1) And (F = 13) Then
        Begin
          N := ToClient(ClipGet);
          Inc(ClipSent);
          ClipMsg := ClipSend(5, 1, N);
        End
        Else If (ClipSrvKind = 1) And ((F = 1) Or (F = 7)) Then
        Begin
          N := ToClientA(ClipGet, F);
          Inc(ClipSent);
          ClipMsg := ClipSend(5, 1, N);
        End
        Else If (ClipSrvKind = 1) And (F = 16) Then
        Begin
          { CF_LOCALE : francais (France), pages 1252 et 850 }
          S32(@VcOut, 8, $040C);
          ClipMsg := ClipSend(5, 1, 4);
        End
        Else If (ClipSrvKind = 2) And (F = CfFgd) Then ClipMsg := FcSendList
        Else If (ClipSrvKind = 2) And (F = CfDe) Then
        Begin
          { Preferred DropEffect : DROPEFFECT_COPY (Couper est une copie) }
          S32(@VcOut, 8, 1);
          ClipMsg := ClipSend(5, 1, 4);
        End
        Else ClipMsg := ClipSend(5, 2, 0);
      End;
    5 :
      Begin
        { CB_FORMAT_DATA_RESPONSE : texte ou liste de fichiers du client }
        If ClipAskK = 2 Then
        Begin
          ClipAsk := 0; ClipAskK := 0;
          If (Fl And 1) <> 0 Then ClipMsg := FcListIn(Dl);
          If (Not FcHaveList) And (ClipCliTxt <> 0) Then
          Begin
            { pas de fichiers : le texte }
            ClipAsk := ClipCliTxt; ClipAskK := 1;
            S32(@VcOut, 8, ClipAsk);
            ClipMsg := ClipSend(4, 0, 4);
          End;
          Exit;
        End;
        If ((Fl And 1) <> 0) And (ClipAskK = 1) And (ClipAsk <> 0) Then
        Begin
          N := FromClient(8, Dl, ClipAsk);
          ClipSeen := ClipPut(N);
          Inc(ClipRecv);
        End;
        ClipAsk := 0; ClipAskK := 0;
      End;
    8 : ClipMsg := FcContentsReq(Dl);      { CB_FILECONTENTS_REQUEST }
    9 : ClipMsg := FcContentsResp(Fl, Dl); { CB_FILECONTENTS_RESPONSE }
    { 3 (Format List Response), 6 (Temporary Directory), 10 et 11
      (Lock/Unlock Clipboard Data, jamais annonces) : rien a faire }
  End;
End;

{ PDU du canal "cliprdr" : morceau en Pdu[P..N) apres l'en-tete du canal }
Function ClipChunk(P, N : LongInt) : Boolean;
Var Tot, Fl, C : LongInt;
Begin
  ClipChunk := True;
  If P + 8 > N Then Exit;
  Tot := G32(@Pdu, P); Fl := G32(@Pdu, P + 4);
  P := P + 8;
  If (Fl And 1) <> 0 Then
  Begin
    VcLen := 0; VcTot := Tot;
  End;
  C := N - P;
  If VcLen + C > VcCap Then C := VcCap - VcLen;
  If C > 0 Then
  Begin
    Move(Pdu[P], VcBuf[VcLen], C);
    VcLen := VcLen + C;
  End;
  If (Fl And 2) <> 0 Then
  Begin
    ClipChunk := ClipMsg(VcLen);
    VcLen := 0;
  End;
End;

{ PDU MCS du client (Pdu, N) ; rend Faux si la session doit finir }
{ ==================================================================== }
{ Lecteurs du client partages (demande 392) : canal virtuel statique    }
{ "rdpdr" (MS-RDPEFS) et FSD RDPDR.IFS                                  }
{ ==================================================================== }
{ Le client RDP (case Lecteurs de l'onglet Ressources locales de
  Connexion Bureau a distance, /drive:nom,chemin de FreeRDP) demande le
  canal "rdpdr" dans CS_NET. Comme pour cliprdr (demande 391), chaque
  message est precede de CHANNEL_PDU_HEADER, les morceaux du client sont
  recolles (ici dans DrIn, propre a ce canal) et ceux du serveur font au
  plus 1600 octets. En-tete RDPDR_HEADER : Component (4472h, "rD") et
  PacketId.

  Initialisation (session active) :
    serveur  Server Announce Request (496Eh : version 1.12, ClientId)
    client   Client Announce Reply (4343h) puis Client Name Request (434Eh)
    serveur  Server Core Capability Request (5350h) : GENERAL (version 2,
             ioCode1 FFFFh, extendedPDU : DEVICE_REMOVE_PDUS,
             CLIENT_DISPLAY_NAME_PDU, USER_LOGGEDON_PDU) et DRIVE (2)
    client   Client Core Capability Response (4350h)
    serveur  Server Client ID Confirm (4343h) puis Server User Logged On
             (554Ch) : le client annonce alors ses lecteurs
    client   Client Device List Announce (4441h) : les lecteurs
             (RDPDR_DTYP_FILESYSTEM) sont acceptes (Device Announce
             Response 6472h, STATUS_SUCCESS), les ports, imprimantes et
             cartes a puce refuses (STATUS_NOT_SUPPORTED) ;
             Device List Remove (444Dh) : lecteur retire.

  Chaque lecteur accepte devient une unite d'OS2-Zero : DosFSAttach("R:",
  "RDPDR", "\\CLIENT\nom" 0 "DeviceId" 0 "R" 0) ; le noyau charge
  C:\RDPDR.IFS (DLL\RDPDR.PAS) ; premiere lettre libre a partir de
  DriveLetter= (R: par defaut) ; detachee au retrait du lecteur et a la
  fin de la session. Le FSD depose ses requetes elementaires dans sa
  boite aux lettres ; a chaque tour de la boucle de la session, le
  serveur prend la suivante (RDPDRNEXT, charge par DosLoadModule), la
  code en DR_DEVICE_IOREQUEST (4952h : DeviceId, FileId, CompletionId,
  MajorFunction, MinorFunction, puis le corps de l'IRP), l'envoie,
  attend DR_DEVICE_IOCOMPLETION (4943h : meme CompletionId, IoStatus) et
  rend la reponse verifiee et decodee au FSD (RDPDRDONE) :
    CREATE (0)        DesiredAccess, FileAttributes, SharedAccess,
                      CreateDisposition, CreateOptions, chemin UTF-16
                      -> FileId, Information
    CLOSE (2)         -> rien
    READ (3)          Length, Offset -> Length + donnees (60 Ko au plus)
    WRITE (4)         Length, Offset, donnees -> Length
    QUERY_INFORMATION (5)   FileBasicInformation (attributs, derniere
                      ecriture) ou FileStandardInformation (taille, dossier)
    SET_INFORMATION (6)     FileEndOfFileInformation, FileDisposition-
                      Information (suppression a la fermeture),
                      FileRenameInformation, FileBasicInformation
    QUERY_VOLUME_INFORMATION (0Ah)  FileFsFullSizeInformation, sinon
                      FileFsSizeInformation
    DIRECTORY_CONTROL (0Ch) / IRP_MN_QUERY_DIRECTORY (1)
                      FileDirectoryInformation (masque * a la premiere)
  Une requete a la fois ; client muet 30 s : echec rendu au FSD, une
  completion tardive (autre CompletionId) est ignoree. Toutes les
  longueurs du client sont verifiees (message recolle de 64 Ko au plus,
  longueurs de lecture, de noms, d'entrees de dossier, nombre de
  peripheriques). Noms : page 850 <-> UTF-16 ; heures : FILETIME <->
  date et heure DOS.
  Drives=0 dans RDPSRV.CFG (case de Serveur -> Parametres) : le canal est
  ignore ; DrivesReadOnly=1 : ecritures, creations, suppressions et
  renommages refuses (par le FSD et ici). Journal : lecteurs annonces et
  refuses, lettres attribuees, fichiers lus et ecrits (jamais leur
  contenu).
  Sous Linux (essais) : pas de FSD ; RDPSRV_DRTEST=1 fait parcourir le
  premier lecteur annonce par RDPSRV lui-meme (liste, espace, lecture et
  CRC-32 des fichiers, ecriture, relecture et comparaison de 300 000
  octets, dossier, renommage, taille, heure, suppressions ; resultats
  "DRTEST:" sur la sortie) ; RDPSRV_DRTEST=keep laisse en plus
  RDPKEEP.BIN (le motif d'essai) chez le client. }

Const
  DrMax = 61440;                       { donnees d'une lecture ou d'une ecriture }
  MbPath = 64;                         { boite aux lettres de RDPDR.IFS : chemin }
  MbData = 328;                        { ... donnees }
  MbCap = MbData + DrMax + 64;
  DrInCap = DrMax + 4096;              { message recolle du canal rdpdr }
  DrMaxDev = 8;
  DrMaxFid = 64;
  OP_CREATE = 1; OP_CLOSE = 2; OP_READ = 3; OP_WRITE = 4; OP_QINFO = 5; OP_SETINFO = 6;
  OP_QVOL = 7; OP_QDIR = 8;
  ST_NO_MORE_FILES = LongInt($80000006);
  ST_UNSUCCESSFUL = LongInt($C0000001);
  ST_NO_SUCH_DEVICE = LongInt($C000000E);
  ST_NO_SUCH_FILE = LongInt($C000000F);
  ST_END_OF_FILE = LongInt($C0000011);
  ST_WRITE_PROTECTED = LongInt($C00000A2);
  ST_NOT_SUPPORTED = LongInt($C00000BB);
  ST_TIMEOUT = LongInt($E0DD0002);

Var
  DrOn, DrReady : Boolean;             { Server Announce envoye ; Client ID confirme }
  DrCliId : LongInt;
  DrCliName : String[40];
  DrNDev : LongInt;
  DrDevId, DrDevLet : Array[0..DrMaxDev - 1] Of LongInt;   { lettre : 0 aucune, 3 = D: ... }
  DrDevName : Array[0..DrMaxDev - 1] Of String[40];
  DrIn : Array[0..DrInCap - 1] Of Byte;
  DrInLen : LongInt;
  DrInOver : Boolean;
  DrOut : Array[0..MbCap + 127] Of Byte;
  DrReq, DrRsp : Array[0..MbCap - 1] Of Byte;
  DrBusy, DrFromFsd : Boolean;
  DrCid, DrCurCid, DrCurOp, DrCurA1, DrCurA2, DrCurFid, DrCurDev, DrT0 : LongInt;
  DrRdFiles, DrWrFiles, DrRdKo, DrWrKo, DrRdB, DrWrB : LongInt;
  DrFids, DrFidFl : Array[0..DrMaxFid - 1] Of LongInt;
  DrLetters : String[80];              { pour le panneau Session }
  DrMod, DrFNext, DrFDone, DrFOnline, DrFDrives : LongInt;
  DrTestIdx : LongInt;
  DrLastIo : LongInt;                  { derniere requete envoyee (PTicks) }

{ appel d'un point d'entree de RDPDR.IFS (convention _System) }
{$IFDEF OS2PC}
Function DrCallF(F, A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If F <> 0 Then
  Begin
    asm
      push ebx
      push esi
      push edi
      mov eax,B
      push eax
      mov eax,A
      push eax
      mov eax,F
      call eax
      add esp,8
      mov R,eax
      pop edi
      pop esi
      pop ebx
    end;
  End;
  DrCallF := R;
End;
{$ENDIF}

{ --- conversions --- }

{ page 850 -> UTF-16 en P^[O..] (0 final si Nul) ; rend le nombre d'octets }
Function DrUni(P : PBytes; O : LongInt; S : String; Nul : Boolean) : LongInt;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If C >= $80 Then C := Cp850[C - $80];
    If C = Ord('/') Then C := Ord('\');
    S16(P, O + (K - 1) * 2, C);
  End;
  K := Length(S) * 2;
  If Nul Then
  Begin
    S16(P, O + K, 0);
    K := K + 2;
  End;
  DrUni := K;
End;

{ nom UTF-16 (N octets en P^[O..]) -> page 850 ; Ok faux s'il est vide ou
  trop long ; caracteres absents de la page 850 : _ }
Function DrName(P : PBytes; O, N : LongInt; Var Ok : Boolean) : String;
Var S : String; K, C, D : LongInt;
Begin
  S := '';
  Ok := (N >= 2) And (N <= 510);
  K := 0;
  While Ok And (K + 1 < N) Do
  Begin
    C := G16(P, O + K);
    K := K + 2;
    If C = 0 Then Break;
    If (C >= $D800) And (C <= $DBFF) Then
    Begin
      K := K + 2;
      C := Ord('_');
    End;
    If C < 32 Then D := Ord('_')
    Else If C < $80 Then D := C
    Else
    Begin
      D := UniTo850(C);
      If (D < 0) Or (D = Ord('?')) Then D := Ord('_');
    End;
    If Length(S) >= 255 Then Ok := False Else S := S + Chr(D);
  End;
  If S = '' Then Ok := False;
  DrName := S;
End;

{ FILETIME (100 ns depuis 1601) -> date et heure DOS }
Function DrFtDos(Lo, Hi : LongInt) : LongInt;
Var F, L : Double; T, Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  DrFtDos := (1 Shl 21) Or (1 Shl 16);
  If ((Lo = 0) And (Hi = 0)) Or (Hi < 0) Then Exit;
  L := Lo;
  If L < 0 Then L := L + 4294967296.0;
  F := Hi;                             { en Double (Hi * 4294967296.0 serait en simple precision sous FPC) }
  F := (F * 4294967296.0 + L) / 10000000.0 - 11644473600.0;
  If F < 315532800.0 Then F := 315532800.0;
  If F > 2147483000.0 Then F := 2147483000.0;
  T := Trunc(F);
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  DrFtDos := ((((Y - 1980) Shl 9) Or (Mo Shl 5) Or D) Shl 16) Or ((H Shl 11) Or (Mi Shl 5) Or (S Div 2));
End;

{ date et heure DOS -> FILETIME (Lo, Hi) ; 0 : inchangee }
Procedure DrDosFt(T : LongInt; Var Lo, Hi : LongInt);
Var Dt, Tm, Y, Mo, D, U : LongInt; F, H : Double;
Begin
  Lo := 0; Hi := 0;
  If T = 0 Then Exit;
  Dt := (T Shr 16) And $FFFF; Tm := T And $FFFF;
  Y := 1980 + (Dt Shr 9); Mo := (Dt Shr 5) And 15; D := Dt And 31;
  If (Mo < 1) Or (Mo > 12) Then Mo := 1;
  If D < 1 Then D := 1;
  If Y > 2037 Then Y := 2037;
  U := UnixTime(Y, Mo, D, (Tm Shr 11) And 31, (Tm Shr 5) And 63, (Tm And 31) * 2);
  F := (U + 11644473600.0) * 10000000.0;
  H := Int(F / 4294967296.0);
  Hi := Trunc(H);
  F := F - H * 4294967296.0;
  If F >= 2147483648.0 Then Lo := Trunc(F - 4294967296.0) Else Lo := Trunc(F);
End;

{ entier de 64 bits non signe -> LongInt (plafonne a 2 Go - 1) }
Function DrCap(Lo, Hi : LongInt) : LongInt;
Begin
  If (Hi <> 0) Or (Lo < 0) Then DrCap := $7FFFFFFF Else DrCap := Lo;
End;

{ --- envoi d'un message RDPDR (DrOut, Len octets) en morceaux --- }
Function DrSend(Len : LongInt) : Boolean;
Var O, C, F : LongInt;
Begin
  DrSend := True;
  If DrChan = 0 Then Exit;
  O := 0;
  Repeat
    C := Len - O;
    If C > VcChunk Then C := VcChunk;
    F := 0;
    If O = 0 Then F := F Or 1;
    If O + C >= Len Then F := F Or 2;
    { jamais CHANNEL_FLAG_SHOW_PROTOCOL cote serveur (demande 401, voir ClipSendG) }
    S32(@Tx, 15, Len); S32(@Tx, 19, F);
    Move(DrOut[O], Tx[23], C);
    If Not SendMcs(DrChan, C + 8) Then
    Begin
      DrSend := False;
      Exit;
    End;
    O := O + C;
  Until O >= Len;
End;

Procedure DrHdr(Pk : LongInt);
Begin
  S16(@DrOut, 0, $4472); S16(@DrOut, 2, Pk);
End;

{ debut de la session active : Server Announce Request }
Function DrStart : Boolean;
Begin
  DrStart := True;
  If (DrChan = 0) Or DrOn Or Not CfgDrives Then Exit;
  DrOn := True;
  DrCliId := (PRdtsc And $7FFF) + 1;
  DrHdr($496E);
  S16(@DrOut, 4, 1); S16(@DrOut, 6, $000C); S32(@DrOut, 8, DrCliId);
  DrStart := DrSend(12);
End;

Function DrDevIdx(Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  DrDevIdx := -1;
  For K := 0 To DrNDev - 1 Do
    If DrDevId[K] = Id Then DrDevIdx := K;
End;

Procedure DrLettersUpd;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To DrNDev - 1 Do
  Begin
    If S <> '' Then S := S + ', ';
    If DrDevLet[K] > 0 Then S := S + DrDevName[K] + ' -> ' + Chr(65 + DrDevLet[K]) + ':'
    Else S := S + DrDevName[K];
  End;
  If (S <> '') And CfgDrvRO Then S := S + ' (lecture seule)';
  DrLetters := Copy(S, 1, 80);
End;

{ RDPDR.IFS : module et points d'entree ; Faux s'il manque }
Function DrModule : Boolean;
{$IFDEF OS2PC}
Var Fail : Array[0..63] Of Byte; Nm : Array[0..31] Of Byte;

  Function Addr(S : String) : LongInt;
  Var K, A : LongInt;
  Begin
    For K := 1 To Length(S) Do Nm[K - 1] := Ord(S[K]);
    Nm[Length(S)] := 0;
    A := 0;
    If DosQueryProcAddr(DrMod, 0, LongInt(@Nm), LongInt(@A)) <> 0 Then A := 0;
    Addr := A;
  End;

Var K : LongInt; S : String;
Begin
  DrModule := DrFNext <> 0;
  If DrFNext <> 0 Then Exit;
  S := 'C:\RDPDR.IFS';
  For K := 1 To Length(S) Do Nm[K - 1] := Ord(S[K]);
  Nm[Length(S)] := 0;
  DrMod := 0;
  If DosLoadModule(LongInt(@Fail), 64, LongInt(@Nm), LongInt(@DrMod)) <> 0 Then Exit;
  DrFNext := Addr('RDPDRNEXT'); DrFDone := Addr('RDPDRDONE');
  DrFOnline := Addr('RDPDRONLINE'); DrFDrives := Addr('RDPDRDRIVES');
  If (DrFDone = 0) Or (DrFOnline = 0) Then DrFNext := 0;
  DrModule := DrFNext <> 0;
End;
{$ELSE}
Begin
  DrModule := True;
End;
{$ENDIF}

{$IFDEF OS2PC}
{ detacher l'unite L (3 = D:) }
Procedure DrDetach(L : LongInt);
Var Dev, Fsd : Array[0..7] Of Byte;
Begin
  Dev[0] := 65 + L; Dev[1] := Ord(':'); Dev[2] := 0;
  Fsd[0] := Ord('R'); Fsd[1] := Ord('D'); Fsd[2] := Ord('P'); Fsd[3] := Ord('D'); Fsd[4] := Ord('R'); Fsd[5] := 0;
  Dummy := DosFSAttach(LongInt(@Dev), LongInt(@Fsd), 0, 0, 1);
End;
{$ENDIF}

{ lecteur accepte : une lettre d'unite ; rend la lettre (0 : aucune) }
Function DrAttach(K : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Dev, Fsd : Array[0..7] Of Byte; Dat : Array[0..159] Of Byte; S : String; L, N, I, R, M : LongInt;
Begin
  DrAttach := 0;
  Fsd[0] := Ord('R'); Fsd[1] := Ord('D'); Fsd[2] := Ord('P'); Fsd[3] := Ord('D'); Fsd[4] := Ord('R'); Fsd[5] := 0;
  S := '\\' + DrCliName + '\' + DrDevName[K];
  N := 0;
  For I := 1 To Length(S) Do
  Begin
    Dat[N] := Ord(S[I]);
    Inc(N);
  End;
  Dat[N] := 0; Inc(N);
  S := IStr(DrDevId[K]);
  For I := 1 To Length(S) Do
  Begin
    Dat[N] := Ord(S[I]);
    Inc(N);
  End;
  Dat[N] := 0; Inc(N);
  If CfgDrvRO Then
  Begin
    Dat[N] := Ord('R');
    Inc(N);
  End;
  Dat[N] := 0; Inc(N);
  { premiere attache de la session : unites laissees par un RDPSRV arrete }
  If DrFNext = 0 Then
    If DrModule Then
    Begin
      M := DrCallF(DrFDrives, 0, 0);
      For L := 3 To 25 Do
        If (M And (1 Shl L)) <> 0 Then DrDetach(L);
    End;
  For L := CfgDrvLet To 25 Do
  Begin
    Dev[0] := 65 + L; Dev[1] := Ord(':'); Dev[2] := 0;
    R := DosFSAttach(LongInt(@Dev), LongInt(@Fsd), LongInt(@Dat), N, 0);
    If R = 0 Then
    Begin
      DrAttach := L;
      If DrModule Then Dummy := DrCallF(DrFOnline, 1, 0)
      Else
      Begin
        DrDetach(L);
        DrAttach := 0;
        LogMsg('RDPDR.IFS ne r'#130'pond pas : lecteur ' + DrDevName[K] + ' non attach'#130'.');
      End;
      Exit;
    End;
    If R <> 85 Then
    Begin
      LogMsg('Lecteur ' + DrDevName[K] + ' : DosFSAttach refus'#130' (erreur ' + IStr(R) + ', C:\RDPDR.IFS ?).');
      Exit;
    End;
  End;
  LogMsg('Lecteur ' + DrDevName[K] + ' : aucune lettre libre de ' + Chr(65 + CfgDrvLet) + ': ' + #133' Z:.');
End;
{$ELSE}
Var L, I : LongInt; Used : Boolean;
Begin
  { essai sous Linux : lettre attribuee sans FSD }
  DrAttach := 0;
  For L := CfgDrvLet To 25 Do
  Begin
    Used := False;
    For I := 0 To DrNDev - 1 Do If DrDevLet[I] = L Then Used := True;
    If Not Used Then
    Begin
      DrAttach := L;
      Exit;
    End;
  End;
End;
{$ENDIF}

{ lecteur K retire (par le client ou en fin de session) }
Procedure DrRemove(K : LongInt; Why : String);
Var I : LongInt;
Begin
  If (K < 0) Or (K >= DrNDev) Then Exit;
  {$IFDEF OS2PC}
  If DrDevLet[K] > 0 Then DrDetach(DrDevLet[K]);
  {$ENDIF}
  If DrDevLet[K] > 0 Then
    LogMsg('Lecteur ' + DrDevName[K] + ' de ' + DrCliName + ' : unit'#130' ' + Chr(65 + DrDevLet[K]) + ': d'#130'tach'#130'e (' +
           Why + ').');
  For I := K To DrNDev - 2 Do
  Begin
    DrDevId[I] := DrDevId[I + 1]; DrDevLet[I] := DrDevLet[I + 1]; DrDevName[I] := DrDevName[I + 1];
  End;
  Dec(DrNDev);
  DrLettersUpd;
End;

Function DrTypName(T : LongInt) : String;
Begin
  Case T Of
    1 : DrTypName := 'port s'#130'rie';
    2 : DrTypName := 'port parall'#138'le';
    4 : DrTypName := 'imprimante';
    8 : DrTypName := 'lecteur';
    $20 : DrTypName := 'carte '#133' puce';
  Else
    DrTypName := 'p'#130'riph'#130'rique de type ' + IStr(T);
  End;
End;

{ Client Device List Announce (DrIn, L octets) }
Function DrAnnounce(L : LongInt) : Boolean;
Var N, P, I, Typ, Id, DLen, K, C, Res : LongInt; S : String; Ok : Boolean;
Begin
  DrAnnounce := True;
  If L < 8 Then Exit;
  N := G32(@DrIn, 4);
  If (N < 0) Or (N > 32) Then N := 32;
  P := 8;
  For I := 1 To N Do
  Begin
    If P + 20 > L Then Break;
    Typ := G32(@DrIn, P); Id := G32(@DrIn, P + 4); DLen := G32(@DrIn, P + 16);
    If (DLen < 0) Or (DLen > L - P - 20) Then Break;
    { nom : DeviceData (UTF-16 ou ASCII), sinon PreferredDosName }
    S := '';
    If (DLen >= 4) And ((DLen And 1) = 0) And (DrIn[P + 21] = 0) And (DrIn[P + 20] <> 0) Then
      S := DrName(@DrIn, P + 20, MinI(DLen, 80), Ok)
    Else
    Begin
      K := 0;
      While (K < DLen) And (K < 40) And (DrIn[P + 20 + K] <> 0) Do
      Begin
        S := S + Chr(DrIn[P + 20 + K]);
        Inc(K);
      End;
    End;
    If S = '' Then
    Begin
      K := 0;
      While (K < 8) And (DrIn[P + 8 + K] <> 0) Do
      Begin
        S := S + Chr(DrIn[P + 8 + K]);
        Inc(K);
      End;
    End;
    For K := 1 To Length(S) Do
    Begin
      C := Ord(S[K]);
      If (C < 32) Or (C > 126) Or (Pos(S[K], '\/:*?"<>|') > 0) Then S[K] := '_';
    End;
    S := Copy(S, 1, 40);
    If S = '' Then S := 'DISQUE';
    Res := ST_NOT_SUPPORTED;
    If (Typ = 8) And CfgDrives And (DrDevIdx(Id) < 0) And (DrNDev < DrMaxDev) Then
    Begin
      K := DrNDev;
      DrDevId[K] := Id; DrDevName[K] := S; DrDevLet[K] := 0;
      Inc(DrNDev);
      DrDevLet[K] := DrAttach(K);
      If DrDevLet[K] > 0 Then
      Begin
        Res := 0;
        If CfgDrvRO Then S := ', lecture seule' Else S := '';
        LogMsg('Lecteur ' + DrDevName[K] + ' de ' + DrCliName + ' partag'#130' : unit'#130' ' + Chr(65 + DrDevLet[K]) + ':' +
               S + '.');
        {$IFNDEF OS2PC}
        If (PEnv('RDPSRV_DRTEST') <> '') And (DrTestIdx < 0) Then DrTestIdx := Id;
        {$ENDIF}
      End
      Else
      Begin
        Dec(DrNDev);
        Res := ST_UNSUCCESSFUL;
      End;
      DrLettersUpd;
    End
    Else If Typ = 8 Then LogMsg('Lecteur ' + S + ' du client refus'#130' (partage des lecteurs d'#130'sactiv'#130' ou trop de lecteurs).')
    Else LogMsg('P'#130'riph'#130'rique du client refus'#130' : ' + DrTypName(Typ) + ' ' + S + ' (seuls les lecteurs sont partag'#130's).');
    DrHdr($6472);
    S32(@DrOut, 4, Id); S32(@DrOut, 8, Res);
    If Not DrSend(12) Then
    Begin
      DrAnnounce := False;
      Exit;
    End;
    P := P + 20 + DLen;
  End;
End;

{ --- statistiques par fichier ouvert (FileId) --- }
Procedure DrNote(Fid, Fl, N : LongInt);
Var K, Free : LongInt;
Begin
  If N <= 0 Then Exit;
  If Fl = 1 Then
  Begin
    DrRdB := DrRdB + N;
    DrRdKo := DrRdKo + DrRdB Div 1024; DrRdB := DrRdB Mod 1024;
  End
  Else
  Begin
    DrWrB := DrWrB + N;
    DrWrKo := DrWrKo + DrWrB Div 1024; DrWrB := DrWrB Mod 1024;
  End;
  Free := -1;
  For K := 0 To DrMaxFid - 1 Do
  Begin
    If (DrFidFl[K] <> 0) And (DrFids[K] = Fid) Then
    Begin
      If (DrFidFl[K] And Fl) = 0 Then
      Begin
        DrFidFl[K] := DrFidFl[K] Or Fl;
        If Fl = 1 Then Inc(DrRdFiles) Else Inc(DrWrFiles);
      End;
      Exit;
    End;
    If (DrFidFl[K] = 0) And (Free < 0) Then Free := K;
  End;
  If Free < 0 Then Free := 0;
  DrFids[Free] := Fid; DrFidFl[Free] := Fl Or 4;
  If Fl = 1 Then Inc(DrRdFiles) Else Inc(DrWrFiles);
End;

Procedure DrForget(Fid : LongInt);
Var K : LongInt;
Begin
  For K := 0 To DrMaxFid - 1 Do
    If (DrFidFl[K] <> 0) And (DrFids[K] = Fid) Then DrFidFl[K] := 0;
End;

{ --- reponse au FSD (ou a l'essai) : DrRsp, en-tete deja rempli --- }
Procedure DrDeliver(DataLen : LongInt);
Begin
  S32(@DrRsp, 0, G32(@DrReq, 0));
  S32(@DrRsp, 36, DataLen);
  DrBusy := False;
  {$IFDEF OS2PC}
  If DrFromFsd And (DrFDone <> 0) Then Dummy := DrCallF(DrFDone, LongInt(@DrRsp), MbData + DataLen);
  {$ENDIF}
End;

Procedure DrFail(St : LongInt);
Begin
  Zero(@DrRsp, MbData);
  S32(@DrRsp, 4, St);
  DrDeliver(0);
End;

{ --- requete du FSD (DrReq) -> IRP ; Faux si la connexion est perdue --- }
Function DrSubmit : Boolean;
Var Op, Dev, Fid, A1, A2, A3, A4, A5, DLen, N, Maj, Mn, B, Lo, Hi : LongInt; Path : String;
Begin
  DrSubmit := True;
  Op := G32(@DrReq, 4); Dev := G32(@DrReq, 8); Fid := G32(@DrReq, 12);
  A1 := G32(@DrReq, 16); A2 := G32(@DrReq, 20); A3 := G32(@DrReq, 24); A4 := G32(@DrReq, 28);
  A5 := G32(@DrReq, 32); DLen := G32(@DrReq, 36);
  Path[0] := Chr(DrReq[MbPath]);
  Move(DrReq[MbPath + 1], Path[1], Length(Path));
  DrBusy := True;
  DrCurOp := Op; DrCurA1 := A1; DrCurA2 := A2; DrCurFid := Fid; DrCurDev := Dev;
  If DrDevIdx(Dev) < 0 Then
  Begin
    DrFail(ST_NO_SUCH_DEVICE);
    Exit;
  End;
  If (DLen < 0) Or (DLen > DrMax) Then DLen := 0;
  { lecture seule : verifie ici aussi }
  If CfgDrvRO Then
    If (Op = OP_WRITE) Or (Op = OP_SETINFO) Or
       ((Op = OP_CREATE) And ((A2 <> 1) Or ((A1 And $50010116) <> 0))) Then
    Begin
      DrFail(ST_WRITE_PROTECTED);
      Exit;
    End;
  B := 24;
  Mn := 0;
  Zero(@DrOut, 64);
  Case Op Of
    OP_CREATE :
      Begin
        Maj := 0;
        S32(@DrOut, B, A1);                         { DesiredAccess }
        S32(@DrOut, B + 12, A4);                    { FileAttributes }
        S32(@DrOut, B + 16, A5);                    { SharedAccess }
        S32(@DrOut, B + 20, A2);                    { CreateDisposition }
        S32(@DrOut, B + 24, A3);                    { CreateOptions }
        N := DrUni(@DrOut, B + 32, Path, True);
        S32(@DrOut, B + 28, N);
        N := B + 32 + N;
      End;
    OP_CLOSE :
      Begin
        Maj := 2;
        N := B + 32;
      End;
    OP_READ :
      Begin
        Maj := 3;
        If (A2 < 0) Or (A2 > DrMax) Then A2 := DrMax;
        DrCurA2 := A2;
        S32(@DrOut, B, A2); S32(@DrOut, B + 4, A1);
        N := B + 32;
      End;
    OP_WRITE :
      Begin
        Maj := 4;
        S32(@DrOut, B, DLen); S32(@DrOut, B + 4, A1);
        Move(DrReq[MbData], DrOut[B + 32], DLen);
        DrCurA2 := DLen;
        N := B + 32 + DLen;
      End;
    OP_QINFO, OP_QVOL :
      Begin
        If Op = OP_QINFO Then Maj := 5 Else Maj := $0A;
        S32(@DrOut, B, A1);
        N := B + 32;
      End;
    OP_SETINFO :
      Begin
        Maj := 6;
        S32(@DrOut, B, A1);
        Zero(@DrOut[B + 32], 64);
        Case A1 Of
          20 :
            Begin
              S32(@DrOut, B + 4, 8);
              S32(@DrOut, B + 32, A2);
              N := B + 40;
            End;
          13 :
            Begin
              S32(@DrOut, B + 4, 1);
              DrOut[B + 32] := 1;
              N := B + 33;
            End;
          10 :
            Begin
              DrOut[B + 32] := A2 And 1;
              N := DrUni(@DrOut, B + 38, Path, False);
              S32(@DrOut, B + 34, N);
              S32(@DrOut, B + 4, 6 + N);
              S16(@DrOut, B + 38 + N, 0);
              N := B + 38 + N + 2;
            End;
          4 :
            Begin
              S32(@DrOut, B + 4, 40);
              DrDosFt(A2, Lo, Hi);
              S32(@DrOut, B + 32 + 16, Lo); S32(@DrOut, B + 32 + 20, Hi);
              S32(@DrOut, B + 32 + 32, A3);
              N := B + 72;
            End;
        Else
          Begin
            DrFail(ST_NOT_SUPPORTED);
            Exit;
          End;
        End;
      End;
    OP_QDIR :
      Begin
        Maj := $0C; Mn := 1;
        S32(@DrOut, B, 1);                          { FileDirectoryInformation }
        DrOut[B + 4] := A1 And 1;                   { InitialQuery }
        If (A1 And 1) <> 0 Then N := DrUni(@DrOut, B + 32, Path, True) Else N := 0;
        S32(@DrOut, B + 5, N);
        N := B + 32 + N;
      End;
  Else
    Begin
      DrFail(ST_NOT_SUPPORTED);
      Exit;
    End;
  End;
  Inc(DrCid);
  If DrCid > $7FFFFFF0 Then DrCid := 1;
  DrCurCid := DrCid;
  DrHdr($4952);
  S32(@DrOut, 4, Dev); S32(@DrOut, 8, Fid); S32(@DrOut, 12, DrCurCid);
  S32(@DrOut, 16, Maj); S32(@DrOut, 20, Mn);
  DrT0 := PTicks;
  DrLastIo := DrT0;
  DrSubmit := DrSend(N);
End;

{ DR_DEVICE_IOCOMPLETION (DrIn, L octets) -> reponse decodee au FSD }
Procedure DrCompletion(L : LongInt);
Var St, B, BL, N, Q, O, NL, Nx, Cnt, A, Sz, T, G : LongInt; Nm : String; Ok : Boolean;
Begin
  If Not DrBusy Or (L < 16) Then Exit;
  If (G32(@DrIn, 8) <> DrCurCid) Or (G32(@DrIn, 4) <> DrCurDev) Then Exit;
  St := G32(@DrIn, 12);
  If DrInOver Then St := ST_UNSUCCESSFUL;
  B := 16; BL := L - 16;
  Zero(@DrRsp, MbData);
  N := 0;
  If St = 0 Then
    Case DrCurOp Of
      OP_CREATE :
        If BL >= 4 Then
        Begin
          S32(@DrRsp, 8, G32(@DrIn, B));
          If BL >= 5 Then S32(@DrRsp, 12, DrIn[B + 4]);
        End
        Else St := ST_UNSUCCESSFUL;
      OP_CLOSE : DrForget(DrCurFid);
      OP_READ :
        Begin
          If BL >= 4 Then Q := G32(@DrIn, B) Else Q := -1;
          If (Q < 0) Or (Q > BL - 4) Or (Q > DrCurA2) Then St := ST_UNSUCCESSFUL
          Else
          Begin
            Move(DrIn[B + 4], DrRsp[MbData], Q);
            S32(@DrRsp, 12, Q);
            N := Q;
            DrNote(DrCurFid, 1, Q);
          End;
        End;
      OP_WRITE :
        Begin
          If BL >= 4 Then Q := G32(@DrIn, B) Else Q := DrCurA2;
          If (Q < 0) Or (Q > DrCurA2) Then Q := 0;
          S32(@DrRsp, 12, Q);
          DrNote(DrCurFid, 2, Q);
        End;
      OP_QINFO :
        Begin
          If BL >= 4 Then Q := G32(@DrIn, B) Else Q := 0;
          If (Q < 0) Or (Q > BL - 4) Then Q := BL - 4;
          O := B + 4;
          If (DrCurA1 = 4) And (Q >= 36) Then
          Begin
            S32(@DrRsp, 16, G32(@DrIn, O + 32));
            S32(@DrRsp, 24, DrFtDos(G32(@DrIn, O + 16), G32(@DrIn, O + 20)));
          End
          Else If (DrCurA1 = 5) And (Q >= 22) Then
          Begin
            S32(@DrRsp, 20, DrCap(G32(@DrIn, O + 8), G32(@DrIn, O + 12)));
            S32(@DrRsp, 28, DrIn[O + 21]);
          End
          Else St := ST_UNSUCCESSFUL;
        End;
      OP_QVOL :
        Begin
          If BL >= 4 Then Q := G32(@DrIn, B) Else Q := 0;
          If (Q < 0) Or (Q > BL - 4) Then Q := BL - 4;
          O := B + 4;
          If (DrCurA1 = 7) And (Q >= 32) Then
          Begin
            S32(@DrRsp, 16, DrCap(G32(@DrIn, O), G32(@DrIn, O + 4)));
            S32(@DrRsp, 20, DrCap(G32(@DrIn, O + 8), G32(@DrIn, O + 12)));
            S32(@DrRsp, 24, G32(@DrIn, O + 24));
            S32(@DrRsp, 28, G32(@DrIn, O + 28));
          End
          Else If (DrCurA1 = 3) And (Q >= 24) Then
          Begin
            S32(@DrRsp, 16, DrCap(G32(@DrIn, O), G32(@DrIn, O + 4)));
            S32(@DrRsp, 20, DrCap(G32(@DrIn, O + 8), G32(@DrIn, O + 12)));
            S32(@DrRsp, 24, G32(@DrIn, O + 16));
            S32(@DrRsp, 28, G32(@DrIn, O + 20));
          End
          Else St := ST_UNSUCCESSFUL;
        End;
      OP_QDIR :
        Begin
          { entrees FILE_DIRECTORY_INFORMATION -> enregistrements : attributs,
            taille, heure DOS, longueur du nom, nom (page 850) }
          If BL >= 4 Then Q := G32(@DrIn, B) Else Q := 0;
          If (Q < 0) Or (Q > BL - 4) Then Q := BL - 4;
          O := 0; Cnt := 0; G := 0;
          While (O + 64 <= Q) And (G < 4096) Do
          Begin
            Inc(G);
            NL := G32(@DrIn, B + 4 + O + 60);
            If (NL < 0) Or (NL > Q - O - 64) Then Break;
            Nm := DrName(@DrIn, B + 4 + O + 64, NL, Ok);
            If Ok And (N + 13 + Length(Nm) <= DrMax) Then
            Begin
              A := G32(@DrIn, B + 4 + O + 56);
              Sz := DrCap(G32(@DrIn, B + 4 + O + 40), G32(@DrIn, B + 4 + O + 44));
              T := DrFtDos(G32(@DrIn, B + 4 + O + 24), G32(@DrIn, B + 4 + O + 28));
              S32(@DrRsp, MbData + N, A); S32(@DrRsp, MbData + N + 4, Sz); S32(@DrRsp, MbData + N + 8, T);
              DrRsp[MbData + N + 12] := Length(Nm);
              Move(Nm[1], DrRsp[MbData + N + 13], Length(Nm));
              N := N + 13 + Length(Nm);
              Inc(Cnt);
            End;
            Nx := G32(@DrIn, B + 4 + O);
            If (Nx < 64) Or (Nx > Q - O) Then Break;
            O := O + Nx;
          End;
          S32(@DrRsp, 12, Cnt);
        End;
    End;
  S32(@DrRsp, 4, St);
  DrDeliver(N);
End;

{ message RDPDR complet du client (DrIn, L octets) }
Function DrMsg(L : LongInt) : Boolean;
Var Pk, N, K : LongInt; Ok : Boolean;
Begin
  DrMsg := True;
  If (L < 4) Or Not DrOn Then Exit;
  If G16(@DrIn, 0) <> $4472 Then Exit;          { imprimantes (5052h) : ignore }
  Pk := G16(@DrIn, 2);
  Case Pk Of
    $434E :
      Begin
        { Client Name Request -> Server Core Capability Request }
        If L >= 16 Then
        Begin
          N := G32(@DrIn, 12);
          If (N > 0) And (N <= L - 16) And (N <= 512) Then
          Begin
            If G32(@DrIn, 4) <> 0 Then DrCliName := Copy(DrName(@DrIn, 16, N, Ok), 1, 40)
            Else
            Begin
              DrCliName := '';
              K := 0;
              While (K < N) And (K < 40) And (DrIn[16 + K] <> 0) Do
              Begin
                DrCliName := DrCliName + Chr(DrIn[16 + K]);
                Inc(K);
              End;
            End;
          End;
        End;
        For K := 1 To Length(DrCliName) Do
          If (Ord(DrCliName[K]) < 33) Or (Ord(DrCliName[K]) > 126) Or (Pos(DrCliName[K], '\/:*?"<>|') > 0) Then
            DrCliName[K] := '_';
        If DrCliName = '' Then DrCliName := 'CLIENT';
        DrHdr($5350);
        S16(@DrOut, 4, 2); S16(@DrOut, 6, 0);
        { GENERAL (44 octets, version 2) }
        S16(@DrOut, 8, 1); S16(@DrOut, 10, 44); S32(@DrOut, 12, 2);
        S32(@DrOut, 16, 0); S32(@DrOut, 20, 0);
        S16(@DrOut, 24, 1); S16(@DrOut, 26, $000C);
        S32(@DrOut, 28, $FFFF); S32(@DrOut, 32, 0);
        S32(@DrOut, 36, 7); S32(@DrOut, 40, 0); S32(@DrOut, 44, 0); S32(@DrOut, 48, 0);
        { DRIVE (8 octets, version 2) }
        S16(@DrOut, 52, 4); S16(@DrOut, 54, 8); S32(@DrOut, 56, 2);
        DrMsg := DrSend(60);
        LogMsg('Lecteurs du client : canal rdpdr ouvert avec ' + DrCliName + '.');
      End;
    $4350 :
      Begin
        { Client Core Capability Response -> Client ID Confirm, User Logged On }
        If DrReady Then Exit;
        DrReady := True;
        DrHdr($4343);
        S16(@DrOut, 4, 1); S16(@DrOut, 6, $000C); S32(@DrOut, 8, DrCliId);
        If Not DrSend(12) Then
        Begin
          DrMsg := False;
          Exit;
        End;
        DrHdr($554C);
        DrMsg := DrSend(4);
      End;
    $4441 : DrMsg := DrAnnounce(L);
    $444D :
      If L >= 8 Then
      Begin
        N := G32(@DrIn, 4);
        If (N < 0) Or (N > (L - 8) Div 4) Then N := (L - 8) Div 4;
        For K := 0 To N - 1 Do DrRemove(DrDevIdx(G32(@DrIn, 8 + K * 4)), 'retir'#130' par le client');
      End;
    $4943 : DrCompletion(L);
  End;
End;

{ PDU du canal "rdpdr" : morceau en Pdu[P..N) apres l'en-tete du canal }
Function DrChunk(P, N : LongInt) : Boolean;
Var Fl, C : LongInt;
Begin
  DrChunk := True;
  If P + 8 > N Then Exit;
  Fl := G32(@Pdu, P + 4);
  P := P + 8;
  If (Fl And 1) <> 0 Then
  Begin
    DrInLen := 0; DrInOver := False;
  End;
  C := N - P;
  If DrInLen + C > DrInCap Then
  Begin
    DrInOver := True;
    C := DrInCap - DrInLen;
  End;
  If C > 0 Then
  Begin
    Move(Pdu[P], DrIn[DrInLen], C);
    DrInLen := DrInLen + C;
  End;
  If (Fl And 2) <> 0 Then
  Begin
    DrChunk := DrMsg(DrInLen);
    DrInLen := 0; DrInOver := False;
  End;
End;

{ a chaque tour de la boucle : requete suivante du FSD, delai du client }
Function DrPoll : Boolean;
{$IFDEF OS2PC}
Var N : LongInt;
{$ENDIF}
Begin
  DrPoll := True;
  If Not DrReady Or (DrNDev = 0) Then Exit;
  If DrBusy Then
  Begin
    If PTicks - DrT0 > 30000 Then
    Begin
      LogMsg('Lecteurs du client : pas de r'#130'ponse du client en 30 s (requete abandonn'#130'e).');
      DrFail(ST_TIMEOUT);
    End;
    Exit;
  End;
  {$IFDEF OS2PC}
  If DrFNext = 0 Then Exit;
  N := DrCallF(DrFNext, LongInt(@DrReq), MbCap);
  If N >= MbData Then
  Begin
    DrFromFsd := True;
    DrPoll := DrSubmit;
  End;
  {$ENDIF}
End;

{ fin de session : unites detachees, FSD prevenu, bilan pour le journal }
Function DrEnd : String;
Begin
  DrEnd := '';
  If DrBusy Then DrFail(ST_TIMEOUT);
  {$IFDEF OS2PC}
  If DrFOnline <> 0 Then Dummy := DrCallF(DrFOnline, 0, 0);
  {$ENDIF}
  If DrOn And (DrNDev > 0) Or (DrRdFiles + DrWrFiles > 0) Then
    DrEnd := ', lecteurs : ' + IStr(DrRdFiles) + ' fichier(s) lu(s) (' + IStr(DrRdKo) + ' Ko), ' + IStr(DrWrFiles) +
             ' '#130'crit(s) (' + IStr(DrWrKo) + ' Ko)';
  While DrNDev > 0 Do DrRemove(DrNDev - 1, 'fin de la session');
  DrOn := False; DrReady := False; DrChan := 0;
  DrLetters := '';
End;

Procedure DrReset;
Var K : LongInt;
Begin
  DrChan := 0; DrOn := False; DrReady := False; DrNDev := 0; DrInLen := 0; DrInOver := False;
  DrBusy := False; DrFromFsd := False; DrCliName := 'CLIENT';
  DrRdFiles := 0; DrWrFiles := 0; DrRdKo := 0; DrWrKo := 0; DrRdB := 0; DrWrB := 0;
  For K := 0 To DrMaxFid - 1 Do DrFidFl[K] := 0;
  DrLetters := '';
  DrTestIdx := -1;
End;

Function McsPdu(N : LongInt) : Boolean;
Var Op, P, Ch, Fl : LongInt;
Begin
  McsPdu := True;
  If N < 8 Then Exit;
  Op := Pdu[7] And $FC;
  Case Op Of
    $04 : ;                                          { Erect Domain }
    $28 :
      Begin
        { Attach User Confirm }
        Tx[7] := $2E; Tx[8] := 0; S16B(@Tx, 9, UserChan - 1001);
        McsPdu := SendTpkt(4);
      End;
    $38 :
      If N >= 12 Then
      Begin
        { Channel Join Confirm (tous les canaux sont acceptes ; seuls
          cliprdr et rdpdr sont servis, les autres sont ignores) }
        Ch := G16B(@Pdu, 10);
        Tx[7] := $3E; Tx[8] := 0; S16B(@Tx, 9, UserChan - 1001); S16B(@Tx, 11, Ch); S16B(@Tx, 13, Ch);
        McsPdu := SendTpkt(8);
      End;
    $20 :
      Begin
        RdpWhy := 'd'#130'connexion par le client';
        McsPdu := False;
      End;
    $64 :
      Begin
        Ch := G16B(@Pdu, 10);
        If (Pdu[13] And $80) <> 0 Then P := 15 Else P := 14;
        If (Ch = ClipChan) And (ClipChan <> 0) Then
        Begin
          McsPdu := ClipChunk(P, N);
          Exit;
        End;
        If (Ch = DrChan) And (DrChan <> 0) Then
        Begin
          McsPdu := DrChunk(P, N);
          Exit;
        End;
        If Ch <> IoChan Then Exit;
        If P + 4 > N Then Exit;
        { en-tete de securite seulement pour Client Info (premiere PDU du
          canal d'E/S) : ensuite les 2 premiers octets sont la longueur
          de la PDU, dont le bit $0040 ne veut rien dire (la Confirm
          Active de mstsc a souvent ce bit : elle etait prise pour une
          Client Info et le serveur renvoyait licence et Demand Active
          -> "erreur de protocole" chez Windows) }
        Fl := G16(@Pdu, P);
        If Not InfoSeen Then
        Begin
          If (Fl And $0040) = 0 Then Exit;
          InfoSeen := True;
          { Client Info : utilisateur annonce (la session est celle du compte NLA) }
          P := P + 4;
          If P + 18 <= N Then
            If (G16(@Pdu, P + 10) <= 512) And (G16(@Pdu, P + 8) <= 512) And (P + 18 + G16(@Pdu, P + 8) + 2 +
               G16(@Pdu, P + 10) <= N) Then
            Begin
              InfoDom := UniStr(@Pdu, P + 18, G16(@Pdu, P + 8));
              InfoUser := UniStr(@Pdu, P + 18 + G16(@Pdu, P + 8) + 2, G16(@Pdu, P + 10));
            End;
          If Not SendLicense Then
          Begin
            McsPdu := False;
            Exit;
          End;
          McsPdu := SendDemandActive;
          Exit;
        End;
        McsPdu := SharePdu(P, N);
      End;
  End;
End;

{$IFNDEF OS2PC}
{ ==================================================================== }
{ Essai sous Linux (RDPSRV_DRTEST=1) : le serveur parcourt lui-meme le  }
{ premier lecteur annonce, avec les memes requetes que RDPDR.IFS        }
{ ==================================================================== }

Var
  TstOk, TstBad : LongInt;
  TstBuf : Array[0..DrMax - 1] Of Byte;

{ requete elementaire comme le FSD la depose ; attend la reponse (les
  autres PDU de la session sont traitees pendant l'attente) ; rend le
  NTSTATUS }
Function DrT(Op, Dev, Fid, A1, A2, A3, A4, A5 : LongInt; Path : String; PD : PBytes; NData : LongInt) : LongInt;
Var T0, K, L, I : LongInt;
Begin
  DrT := ST_TIMEOUT;
  Zero(@DrReq, MbData);
  S32(@DrReq, 0, PTicks And $FFFFFF); S32(@DrReq, 4, Op); S32(@DrReq, 8, Dev); S32(@DrReq, 12, Fid);
  S32(@DrReq, 16, A1); S32(@DrReq, 20, A2); S32(@DrReq, 24, A3); S32(@DrReq, 28, A4); S32(@DrReq, 32, A5);
  S32(@DrReq, 36, NData);
  DrReq[MbPath] := Length(Path);
  For I := 1 To Length(Path) Do DrReq[MbPath + I] := Ord(Path[I]);
  If NData > 0 Then Move(PD^[0], DrReq[MbData], NData);
  DrFromFsd := False;
  If Not DrSubmit Then Exit;
  T0 := PTicks;
  While DrBusy Do
  Begin
    If PTicks - T0 > 30000 Then
    Begin
      DrBusy := False;
      Exit;
    End;
    If TlsPending(50) Then
    Begin
      K := ReadPdu(L);
      If K = 0 Then
      Begin
        DrBusy := False;
        Exit;
      End;
      If K = 2 Then FastInput(L)
      Else If L >= 8 Then
        If Not McsPdu(L) Then
        Begin
          DrBusy := False;
          Exit;
        End;
    End;
  End;
  DrT := G32(@DrRsp, 4);
End;

Procedure TstRes(Nm : String; Good : Boolean; Info : String);
Begin
  If Good Then
  Begin
    Inc(TstOk);
    WriteLn('DRTEST: OK     ', Nm, ' ', Info);
  End
  Else
  Begin
    Inc(TstBad);
    WriteLn('DRTEST: ECHEC  ', Nm, ' ', Info);
  End;
End;

Function Crc32Upd(C : LongInt; P : PBytes; N : LongInt) : LongInt;
Var K, J : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C := C Xor P^[K];
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320) Else C := C Shr 1;
  End;
  Crc32Upd := C;
End;

{ motif d'essai : octet K du fichier }
Procedure TstPattern(P : PBytes; Pos0, N : LongInt);
Var K, V : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    V := Pos0 + K;
    P^[K] := ((V * 7) Xor (V Shr 8) Xor (V Shr 13)) And 255;
  End;
End;

Function StHex(S : LongInt) : String;
Begin
  StHex := Hex8(S) + 'h';
End;

{ ecrire Size octets du motif dans \Name ; Faux en cas d'echec }
Function TstWrite(Dev : LongInt; Name : String; Size : LongInt) : Boolean;
Var S, Fid, P, C : LongInt;
Begin
  TstWrite := False;
  S := DrT(OP_CREATE, Dev, 0, LongInt($C0100000), 5, $60, $20, 3, Name, Nil, 0);
  If S <> 0 Then
  Begin
    TstRes('creation ' + Name, False, StHex(S));
    Exit;
  End;
  Fid := G32(@DrRsp, 8);
  P := 0;
  While P < Size Do
  Begin
    C := MinI(Size - P, DrMax);
    TstPattern(@TstBuf, P, C);
    S := DrT(OP_WRITE, Dev, Fid, P, C, 0, 0, 0, '', @TstBuf, C);
    If (S <> 0) Or (G32(@DrRsp, 12) <> C) Then
    Begin
      TstRes('ecriture ' + Name, False, StHex(S) + ' a ' + IStr(P));
      Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
      Exit;
    End;
    P := P + C;
  End;
  S := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  TstWrite := S = 0;
End;

{ consulter \Name comme StatPath du FSD : attributs, taille, heure }
Function TstStat(Dev : LongInt; Name : String; Var A, Sz, T : LongInt) : LongInt;
Var S, Fid : LongInt;
Begin
  S := DrT(OP_CREATE, Dev, 0, $100080, 1, 0, 0, 3, Name, Nil, 0);
  TstStat := S;
  If S <> 0 Then Exit;
  Fid := G32(@DrRsp, 8);
  S := DrT(OP_QINFO, Dev, Fid, 4, 0, 0, 0, 0, '', Nil, 0);
  A := G32(@DrRsp, 16); T := G32(@DrRsp, 24); Sz := 0;
  If (S = 0) And ((A And $10) = 0) Then
  Begin
    S := DrT(OP_QINFO, Dev, Fid, 5, 0, 0, 0, 0, '', Nil, 0);
    Sz := G32(@DrRsp, 20);
  End;
  Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  TstStat := S;
End;

{ supprimer \Name (Opt : 1 dossier, 40h fichier) comme le FSD }
Function TstDelete(Dev : LongInt; Name : String; Opt : LongInt) : LongInt;
Var S, Fid : LongInt;
Begin
  S := DrT(OP_CREATE, Dev, 0, $110081, 1, Opt, 0, 7, Name, Nil, 0);
  TstDelete := S;
  If S <> 0 Then Exit;
  Fid := G32(@DrRsp, 8);
  S := DrT(OP_SETINFO, Dev, Fid, 13, 1, 0, 0, 0, '', Nil, 0);
  Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  TstDelete := S;
End;

{ liste de \Dir : noms dans Names (separes par |), fichiers et tailles }
Function TstList(Dev : LongInt; Dir : String; Var Names : String; Show : Boolean) : LongInt;
Var S, Fid, Q, K, L, G, N : LongInt; Nm, Mask : String;
Begin
  Names := '|';
  S := DrT(OP_CREATE, Dev, 0, $100081, 1, $21, 0, 3, '\' + Dir, Nil, 0);
  TstList := -1;
  If S <> 0 Then
  Begin
    TstRes('ouverture du dossier \' + Dir, False, StHex(S));
    Exit;
  End;
  Fid := G32(@DrRsp, 8);
  If Dir = '' Then Mask := '\*' Else Mask := '\' + Dir + '\*';
  N := 0; G := 0;
  Repeat
    If G = 0 Then S := DrT(OP_QDIR, Dev, Fid, 1, 0, 0, 0, 0, Mask, Nil, 0)
    Else S := DrT(OP_QDIR, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
    If S <> 0 Then Break;
    Q := 0;
    For K := 1 To G32(@DrRsp, 12) Do
    Begin
      L := DrRsp[MbData + Q + 12];
      Nm[0] := Chr(L);
      Move(DrRsp[MbData + Q + 13], Nm[1], L);
      If (Nm <> '.') And (Nm <> '..') Then
      Begin
        Inc(N);
        If Length(Names) + Length(Nm) < 250 Then Names := Names + Nm + '|';
        If Show Then
          WriteLn('DRTEST:        ', Nm, '  ', G32(@DrRsp, MbData + Q + 4), ' octets, attributs ',
                  HexB(G32(@DrRsp, MbData + Q)), 'h, heure DOS ', Hex8(G32(@DrRsp, MbData + Q + 8)), 'h');
      End;
      Q := Q + 13 + L;
    End;
    Inc(G);
  Until G > 5000;
  Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  TstRes('liste de \' + Dir, S = ST_NO_MORE_FILES, IStr(N) + ' entree(s), fin : ' + StHex(S));
  TstList := N;
End;

Procedure DrSelfTest(Dev : LongInt);
Var S, Fid, P, C, K, A, Sz, T, Crc, Sum, Bad : LongInt; Names, Nm, Rest : String; Same : Boolean;
Begin
  TstOk := 0; TstBad := 0;
  WriteLn('DRTEST: lecteur ', Dev, ' de ', DrCliName);
  { 1. racine }
  If TstList(Dev, '', Names, True) < 0 Then Exit;
  { 2. espace du volume }
  S := DrT(OP_CREATE, Dev, 0, $100081, 1, 1, 0, 3, '\', Nil, 0);
  If S = 0 Then
  Begin
    Fid := G32(@DrRsp, 8);
    S := DrT(OP_QVOL, Dev, Fid, 7, 0, 0, 0, 0, '', Nil, 0);
    TstRes('espace (FileFsFullSizeInformation)', S = 0, IStr(G32(@DrRsp, 16)) + ' unites, ' + IStr(G32(@DrRsp, 20)) +
           ' libres, ' + IStr(G32(@DrRsp, 24)) + ' secteurs de ' + IStr(G32(@DrRsp, 28)) + ' octets');
    Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  End
  Else TstRes('ouverture de la racine', False, StHex(S));
  { 3. lecture de chaque fichier de la racine (CRC-32) }
  Rest := Copy(Names, 2, 255);
  While Pos('|', Rest) > 0 Do
  Begin
    Nm := Copy(Rest, 1, Pos('|', Rest) - 1);
    Delete(Rest, 1, Pos('|', Rest));
    S := TstStat(Dev, '\' + Nm, A, Sz, T);
    If (S <> 0) Or ((A And $10) <> 0) Or (Sz > 8000000) Or (Copy(Nm, 1, 3) = 'RDP') Then Continue;
    S := DrT(OP_CREATE, Dev, 0, LongInt($80100000), 1, $60, 0, 3, '\' + Nm, Nil, 0);
    If S <> 0 Then
    Begin
      TstRes('ouverture ' + Nm, False, StHex(S));
      Continue;
    End;
    Fid := G32(@DrRsp, 8);
    Crc := -1; P := 0;
    Repeat
      S := DrT(OP_READ, Dev, Fid, P, DrMax, 0, 0, 0, '', Nil, 0);
      C := G32(@DrRsp, 12);
      If (S <> 0) Or (C <= 0) Then Break;
      Crc := Crc32Upd(Crc, @DrRsp[MbData], C);
      P := P + C;
    Until False;
    Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
    TstRes('lecture ' + Nm, (P = Sz) And ((S = 0) Or (S = ST_END_OF_FILE)), IStr(P) + ' octets, CRC-32 ' +
           Hex8(Not Crc) + ', heure DOS ' + Hex8(T) + 'h');
  End;
  { 4. ecriture, relecture, comparaison }
  If TstWrite(Dev, '\RDPTEST.BIN', 300000) Then TstRes('ecriture \RDPTEST.BIN', True, '300000 octets');
  S := TstStat(Dev, '\RDPTEST.BIN', A, Sz, T);
  TstRes('taille \RDPTEST.BIN', (S = 0) And (Sz = 300000), IStr(Sz) + ' octets, attributs ' + HexB(A) + 'h');
  S := DrT(OP_CREATE, Dev, 0, LongInt($80100000), 1, $60, 0, 3, '\RDPTEST.BIN', Nil, 0);
  If S = 0 Then
  Begin
    Fid := G32(@DrRsp, 8);
    P := 0; Bad := 0; Sum := 0;
    Repeat
      S := DrT(OP_READ, Dev, Fid, P, DrMax, 0, 0, 0, '', Nil, 0);
      C := G32(@DrRsp, 12);
      If (S <> 0) Or (C <= 0) Then Break;
      TstPattern(@TstBuf, P, C);
      For K := 0 To C - 1 Do If TstBuf[K] <> DrRsp[MbData + K] Then Inc(Bad);
      P := P + C; Inc(Sum);
    Until False;
    Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
    TstRes('relecture \RDPTEST.BIN', (P = 300000) And (Bad = 0), IStr(P) + ' octets en ' + IStr(Sum) +
           ' lectures, ' + IStr(Bad) + ' difference(s)');
  End
  Else TstRes('ouverture \RDPTEST.BIN', False, StHex(S));
  { 5. dossier, renommage, liste }
  S := DrT(OP_CREATE, Dev, 0, LongInt($C0100000), 2, $21, $10, 3, '\RDPTDIR', Nil, 0);
  If S = 0 Then Dummy := DrT(OP_CLOSE, Dev, G32(@DrRsp, 8), 0, 0, 0, 0, 0, '', Nil, 0);
  TstRes('creation du dossier \RDPTDIR', S = 0, StHex(S));
  S := DrT(OP_CREATE, Dev, 0, $110080, 1, 0, 0, 7, '\RDPTEST.BIN', Nil, 0);
  If S = 0 Then
  Begin
    Fid := G32(@DrRsp, 8);
    S := DrT(OP_SETINFO, Dev, Fid, 10, 0, 0, 0, 0, '\RDPTDIR\RDPTEST2.BIN', Nil, 0);
    Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  End;
  TstRes('renommage -> \RDPTDIR\RDPTEST2.BIN', S = 0, StHex(S));
  K := TstList(Dev, 'RDPTDIR', Names, True);
  TstRes('contenu de \RDPTDIR', (K = 1) And (Pos('|RDPTEST2.BIN|', Names) > 0), Names);
  { 6. taille et heure }
  S := DrT(OP_CREATE, Dev, 0, LongInt($C0100100), 1, $60, 0, 3, '\RDPTDIR\RDPTEST2.BIN', Nil, 0);
  If S = 0 Then
  Begin
    Fid := G32(@DrRsp, 8);
    S := DrT(OP_SETINFO, Dev, Fid, 20, 1000, 0, 0, 0, '', Nil, 0);
    TstRes('FileEndOfFileInformation 1000', S = 0, StHex(S));
    { 2 janvier 2020, 03:04:06 }
    T := (((2020 - 1980) Shl 9) Or (1 Shl 5) Or 2) Shl 16 Or ((3 Shl 11) Or (4 Shl 5) Or 3);
    S := DrT(OP_SETINFO, Dev, Fid, 4, T, $20, 0, 0, '', Nil, 0);
    TstRes('FileBasicInformation (heure)', S = 0, StHex(S));
    Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
    S := TstStat(Dev, '\RDPTDIR\RDPTEST2.BIN', A, Sz, C);
    TstRes('taille et heure relues', (S = 0) And (Sz = 1000) And (C = T), IStr(Sz) + ' octets, heure DOS ' + Hex8(C) +
           'h (attendu ' + Hex8(T) + 'h)');
  End
  Else TstRes('ouverture \RDPTDIR\RDPTEST2.BIN', False, StHex(S));
  { 7. suppressions (un dossier non vide n'est pas supprime par le FSD) }
  S := TstDelete(Dev, '\RDPTDIR\RDPTEST2.BIN', $40);
  TstRes('suppression du fichier', S = 0, StHex(S));
  S := TstStat(Dev, '\RDPTDIR\RDPTEST2.BIN', A, Sz, T);
  TstRes('fichier absent apres suppression', S <> 0, StHex(S));
  S := TstDelete(Dev, '\RDPTDIR', 1);
  TstRes('suppression du dossier', S = 0, StHex(S));
  S := TstStat(Dev, '\RDPTDIR', A, Sz, T);
  TstRes('dossier absent apres suppression', S <> 0, StHex(S));
  { 8. erreurs attendues }
  S := DrT(OP_CREATE, Dev, 0, LongInt($80100000), 1, $60, 0, 3, '\FICHIER_ABSENT.TXT', Nil, 0);
  TstRes('fichier absent', (S = ST_NO_SUCH_FILE) Or (S = LongInt($C0000034)), StHex(S));
  { 9. dossier vide supprime apres des requetes en mauvaise casse (suite
    des requetes de RDPDR.IFS pour RD avec un client sensible a la casse).
    FreeRDP 2 ouvre sans erreur un dossier ecrit dans une autre casse, mais
    ne le supprime pas : RDPDR.IFS refait alors le chemin (FixCase) }
  S := DrT(OP_CREATE, Dev, 0, LongInt($C0100000), 2, $21, $10, 3, '\Rdpcase', Nil, 0);
  If S = 0 Then Dummy := DrT(OP_CLOSE, Dev, G32(@DrRsp, 8), 0, 0, 0, 0, 0, '', Nil, 0);
  S := DrT(OP_CREATE, Dev, 0, $110081, 1, 1, 0, 7, '\RDPCASE', Nil, 0);
  If S = 0 Then Dummy := DrT(OP_CLOSE, Dev, G32(@DrRsp, 8), 0, 0, 0, 0, 0, '', Nil, 0);
  WriteLn('DRTEST:        dossier en mauvaise casse ouvert (FILE_DIRECTORY_FILE) : ', StHex(S));
  S := DrT(OP_CREATE, Dev, 0, $110081, 1, 0, 0, 7, '\RDPCASE', Nil, 0);
  If S = 0 Then Dummy := DrT(OP_CLOSE, Dev, G32(@DrRsp, 8), 0, 0, 0, 0, 0, '', Nil, 0);
  WriteLn('DRTEST:        dossier en mauvaise casse ouvert (options 0) : ', StHex(S));
  { FreeRDP 2 sous Linux : un dossier est trouve sans tenir compte de la
    casse (le chemin garde la mauvaise casse), pas un fichier }
  WriteLn('DRTEST:        consultation en mauvaise casse : dossier \RDPCASE ', StHex(TstStat(Dev, '\RDPCASE', A, Sz, T)),
          ', fichier \README.MD ', StHex(TstStat(Dev, '\README.MD', A, Sz, T)));
  S := DrT(OP_CREATE, Dev, 0, $110081, 1, 0, 0, 7, '\Rdpcase', Nil, 0);
  If S = 0 Then
  Begin
    Fid := G32(@DrRsp, 8);
    S := DrT(OP_QINFO, Dev, Fid, 4, 0, 0, 0, 0, '', Nil, 0);
    TstRes('dossier ouvert sans FILE_DIRECTORY_FILE', (S = 0) And ((G32(@DrRsp, 16) And $10) <> 0),
           'attributs ' + HexB(G32(@DrRsp, 16)) + 'h');
    S := DrT(OP_QDIR, Dev, Fid, 1, 0, 0, 0, 0, '\RDPCASE\*', Nil, 0);
    WriteLn('DRTEST:        liste en mauvaise casse : ', StHex(S));
    S := DrT(OP_QDIR, Dev, Fid, 1, 0, 0, 0, 0, '\Rdpcase\*', Nil, 0);
    K := 0;
    While (S = 0) And (K < 10) Do
    Begin
      S := DrT(OP_QDIR, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
      Inc(K);
    End;
    WriteLn('DRTEST:        liste : ', K, ' entree(s) de plus, fin ', StHex(S));
    S := DrT(OP_SETINFO, Dev, Fid, 13, 1, 0, 0, 0, '', Nil, 0);
    Dummy := DrT(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', Nil, 0);
  End;
  C := TstStat(Dev, '\Rdpcase', A, Sz, T);
  TstRes('dossier \Rdpcase supprime (casse)', (S = 0) And (C <> 0), StHex(S) + ', puis ' + StHex(C));
  { 10. fichier laisse pour la comparaison cote client }
  If PEnv('RDPSRV_DRTEST') = 'keep' Then
  Begin
    Same := TstWrite(Dev, '\RDPKEEP.BIN', 2500000);
    TstRes('ecriture \RDPKEEP.BIN', Same, '2500000 octets (motif)');
  End;
  WriteLn('DRTEST: RESULTAT ', TstOk, ' reussi(s), ', TstBad, ' echec(s)');
  WriteLn('DRTEST: bilan : ', DrRdFiles, ' fichier(s) lu(s) (', DrRdKo, ' Ko), ', DrWrFiles, ' ecrit(s) (', DrWrKo, ' Ko)');
End;
{$ENDIF}

{ ==================================================================== }
{ Fichiers par le presse-papiers (demande 402) : canal cliprdr          }
{ (MS-RDPECLIP 3.1.5.4) et Explorateur d'OS2-Zero                       }
{ ==================================================================== }
{ Copier des fichiers chez le client (Ctrl+C dans l'Explorateur de
  Windows) puis Coller dans l'Explorateur d'OS2-Zero, et l'inverse. Le
  client et le serveur annoncent CB_STREAM_FILECLIP_ENABLED et
  CB_FILECLIP_NO_FILE_PATHS, et les noms longs (le format
  FileGroupDescriptorW est reconnu par son nom).

  OS2-Zero -> client. L'Explorateur (et le bureau) garde les fichiers
  copies dans la memoire partagee \SHAREMEM\EXPLORER.CLP (mode 1 Copier,
  2 Couper, nombre, chemins a partir de l'octet 16, texte a partir de
  32768) et met ce texte (les chemins) dans le presse-papiers de PM, que
  PMWIN recopie au noyau (KrnTaskCtl 140). Quand la version du
  presse-papiers du systeme change (ClipPoll) et que son texte est celui
  d'EXPLORER.CLP, RDPSRV parcourt les elements (dossiers : toute
  l'arborescence, a plat, noms relatifs "Dossier\sous\f.txt", 512
  entrees au plus) et annonce au client FileGroupDescriptorW,
  FileContents et Preferred DropEffect. Coller chez le client :
    - Format Data Request (FileGroupDescriptorW) : CLIPRDR_FILELIST,
      FILEDESCRIPTORW de 592 octets (attributs, date de modification,
      taille, nom relatif en UTF-16) produits au fil de l'envoi ;
    - FILECONTENTS_REQUEST : FILECONTENTS_SIZE (taille sur 8 octets) ou
      FILECONTENTS_RANGE (position, cbRequested : 16 Mo au plus par
      demande) ; le fichier reste ouvert entre deux demandes et ses
      octets partent directement du disque par morceaux de 1600 octets ;
      un dossier, un index faux ou une position au-dela de 2 Go : refus
      (CB_RESPONSE_FAIL, streamId rendu).
  Couper est une copie (DROPEFFECT_COPY) : rien n'est supprime dans
  OS2-Zero.

  Client -> OS2-Zero. Quand le client annonce FileGroupDescriptorW, RDPSRV
  demande la liste tout de suite (elle est petite) mais pas le contenu :
  elle devient EXPLORER.CLP en mode 3 ("fichiers du client du Bureau a
  distance" : chemins dans le dossier de reception C:\RDPSRV\RECU, ou
  D:\RDPSRV\RECU sur le CD en direct (FcRecvDir), numero de liste a
  l'octet 8) et le texte (les noms) le presse-papiers du systeme. Coller dans l'Explorateur (Edition -> Coller, Ctrl+V) ecrit
  l'etat 1 dans la memoire partagee \SHAREMEM\RDPCLIP.DAT (1 Ko, creee par
  RDPSRV) ; a chaque tour de sa boucle, RDPSRV recoit alors les fichiers
  dans le dossier de reception (dossiers crees, FILECONTENTS_SIZE si le
  client n'a pas donne la taille, puis FILECONTENTS_RANGE de 64 Ko,
  une demande a la fois, la suivante des que la reponse est ecrite) ;
  l'ecran et le clavier continuent entre deux morceaux. L'Explorateur
  suit l'avancement par sa minuterie (barre d'etat, Echap : annuler) et,
  a l'etat 3, deplace les elements recus dans le dossier de destination
  avec son Coller habituel (remplacer ?, "Copie de"...). Une seconde
  copie reprend les fichiers chez le client.

  RDPCLIP.DAT : 0 'RDPC', 4 etat (0 pret, 1 demande par l'Explorateur,
  2 reception, 3 fini, 4 erreur, 5 annulation demandee, 6 annule),
  8 numero de liste, 12 fichiers, 16 fichiers recus, 20 Ko, 24 Ko recus,
  28 dossiers, 32 heure (ms) du dernier changement, 64 message d'erreur
  (0 final), 320 dossier de reception.

  Securite : noms recus ramenes a la page 850 (caracteres interdits et
  absents : _), jamais absolus, jamais "..", 200 caracteres au plus ;
  fichiers de 2 Go au plus ; longueurs verifiees ; client muet 30 s :
  echec. Le journal donne les nombres et les Ko, jamais les noms.
  ClipboardFiles=0 dans RDPSRV.CFG (case de Serveur -> Parametres) : ni
  CB_STREAM_FILECLIP_ENABLED, ni formats de fichiers : texte seulement.
  Sous Linux (essais) : EXPLORER.CLP et RDPCLIP.DAT sont des tableaux ;
  RDPSRV_FILEIN nomme un fichier de chemins (un par ligne) "copies dans
  l'Explorateur" ; le dossier de reception est RDPSRV_FILEOUT ;
  RDPSRV_FCTEST=1 fait coller tout de suite chaque liste recue et ecrit
  des lignes "FCTEST:" sur la sortie. }

{$IFDEF OS2PC}
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

Const
  FcMax = 512;                         { fichiers et dossiers d'une liste }
  FcNmCap = 65536;                     { noms d'une liste }
  FcRange = 65536;                     { morceau demande au client }
  FcMaxReq = 16777216;                 { plus grande demande du client servie }
  FcMagic = $43504452;                 { 'RDPC' }
  ClpTxtO = 32768;                     { texte dans EXPLORER.CLP }

Type
  TFcFind = Record
    {$IFDEF OS2PC}
    H : LongInt;
    B : Array[0..299] Of Byte;
    {$ELSE}
    Sr : SearchRec;
    {$ENDIF}
    Nm : String;
    IsDir : Boolean;
    Size, Attr, Dt : LongInt;
  End;

Var
  { fichiers offerts au client (copies dans OS2-Zero) }
  FoN, FoFiles, FoDirs, FoKb, FoNmLen : LongInt;
  FoOff, FoRel, FoSize, FoAttr, FoDt : Array[0..FcMax - 1] Of LongInt;
  FoEnd : Array[0..FcMax - 1] Of Byte;
  FoNm : Array[0..FcNmCap - 1] Of Byte;
  FoH, FoHIdx, FoPos, FoAsked, FoDoneN, FoSentB, FoSentKb, FoT0 : LongInt;
  FdBuf : Array[0..591] Of Byte;
  FdIdx : LongInt;
  { fichiers recus du client }
  FiN, FiFiles, FiDirs, FiKb, FiNmLen, FiListId : LongInt;
  FiOff, FiSize, FiAttr, FiDt : Array[0..FcMax - 1] Of LongInt;
  FiNm : Array[0..FcNmCap - 1] Of Byte;
  FiBusy, FiWait : Boolean;
  FiIdx, FiPos, FiH, FiStream, FiKind, FiDeadline, FiT0, FiLogT, FiDoneN, FiDoneB, FiDoneKb : LongInt;
  FiTotFiles, FiTotKb : LongInt;       { bilan de la session }
  FcIdGen : LongInt;
  FcRecv : String;                     { dossier de reception }
  ClpP, DatP : PBytes;

{ --- memoires partagees --- }

{$IFDEF OS2PC}
Function FcShm(Name : String; Size : LongInt) : PBytes;
Var P : LongInt; Q : PBytes;
Begin
  P := 0;
  If DosGetNamedSharedMem(LongInt(@P), Z(Name), 3) <> 0 Then
  Begin
    P := 0;
    If DosAllocSharedMem(LongInt(@P), Z(Name), Size, $13) <> 0 Then P := 0
    Else
    Begin
      Q := Pointer(P);
      FillChar(Q^[0], Size, 0);
    End;
  End;
  If P = 0 Then FcShm := Nil Else FcShm := Pointer(P);
End;
{$ENDIF}

{ EXPLORER.CLP (64 Ko, partagee avec l'Explorateur et le bureau) }
Function FcClp : PBytes;
Begin
  {$IFDEF OS2PC}
  If ClpP = Nil Then ClpP := FcShm('\SHAREMEM\EXPLORER.CLP', 65536);
  {$ELSE}
  ClpP := @TstClp;
  {$ENDIF}
  FcClp := ClpP;
End;

{ RDPCLIP.DAT (1 Ko : etat de la reception, lu par l'Explorateur) }
Function FcDat : PBytes;
Begin
  {$IFDEF OS2PC}
  If DatP = Nil Then DatP := FcShm('\SHAREMEM\RDPCLIP.DAT', 1024);
  {$ELSE}
  DatP := @TstDat;
  {$ENDIF}
  FcDat := DatP;
End;

Procedure FcPutZ(P : PBytes; O : LongInt; S : String; Max : LongInt);
Var K : LongInt;
Begin
  If Length(S) > Max - 1 Then S := Copy(S, 1, Max - 1);
  For K := 1 To Length(S) Do P^[O + K - 1] := Ord(S[K]);
  P^[O + Length(S)] := 0;
End;

Function FcGetZ(P : PBytes; O, Max : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  While (K < Max) And (K < 255) And (P^[O + K] <> 0) Do
  Begin
    S := S + Chr(P^[O + K]);
    Inc(K);
  End;
  FcGetZ := S;
End;

{ etat de RDPCLIP.DAT et heure du changement }
Procedure FcState(St : LongInt);
Var D : PBytes;
Begin
  D := FcDat;
  If D = Nil Then Exit;
  S32(D, 4, St);
  S32(D, 32, PTicks);
End;

Function FcStateNow : LongInt;
Var D : PBytes;
Begin
  D := FcDat;
  If (D = Nil) Or (G32(D, 0) <> FcMagic) Then FcStateNow := 0 Else FcStateNow := G32(D, 4);
End;

{ --- fichiers et dossiers (OS2-Zero ou Linux) --- }

Function FcSys(S : String) : String;
Var K : LongInt;
Begin
  {$IFNDEF OS2PC}
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  {$ELSE}
  K := 0;
  {$ENDIF}
  FcSys := S;
End;

Procedure FcFindGet(Var F : TFcFind);
{$IFDEF OS2PC}
Var N : LongInt;
Begin
  N := F.B[28];
  F.Nm[0] := Chr(N);
  If N > 0 Then Move(F.B[29], F.Nm[1], N);
  F.Attr := G32(@F.B, 24);
  F.IsDir := (F.Attr And $10) <> 0;
  F.Size := G32(@F.B, 16);
  F.Dt := (G16(@F.B, 12) Shl 16) Or G16(@F.B, 14);
End;
{$ELSE}
Begin
  F.Nm := F.Sr.Name;
  F.Attr := F.Sr.Attr;
  F.IsDir := (F.Attr And $10) <> 0;
  If F.Sr.Size > $7FFFFFFF Then F.Size := -1 Else F.Size := F.Sr.Size;
  F.Dt := F.Sr.Time;
End;
{$ENDIF}

{ element suivant (ni . ni ..) ; faux a la fin }
Function FcFindNext(Var F : TFcFind) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt;
Begin
  Repeat
    N := 1;
    If DosFindNext(F.H, LongInt(@F.B), 300, LongInt(@N)) <> 0 Then
    Begin
      FcFindNext := False;
      Exit;
    End;
    FcFindGet(F);
  Until (F.Nm <> '.') And (F.Nm <> '..') And (F.Nm <> '');
  FcFindNext := True;
End;
{$ELSE}
Begin
  Repeat
    FindNext(F.Sr);
    If DosError <> 0 Then
    Begin
      FcFindNext := False;
      Exit;
    End;
    FcFindGet(F);
  Until (F.Nm <> '.') And (F.Nm <> '..') And (F.Nm <> '');
  FcFindNext := True;
End;
{$ENDIF}

Function FcFindFirst(Dir : String; Var F : TFcFind) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt;
Begin
  F.H := -1; N := 1;
  FcFindFirst := False;
  If DosFindFirst(Z(Dir + '\*'), LongInt(@F.H), $37, LongInt(@F.B), 300, LongInt(@N), 1) <> 0 Then
  Begin
    F.H := -1;
    Exit;
  End;
  FcFindGet(F);
  If (F.Nm = '.') Or (F.Nm = '..') Or (F.Nm = '') Then FcFindFirst := FcFindNext(F)
  Else FcFindFirst := True;
End;
{$ELSE}
Begin
  FcFindFirst := False;
  FindFirst(FcSys(Dir) + '/*', AnyFile, F.Sr);
  If DosError <> 0 Then Exit;
  FcFindGet(F);
  If (F.Nm = '.') Or (F.Nm = '..') Or (F.Nm = '') Then FcFindFirst := FcFindNext(F)
  Else FcFindFirst := True;
End;
{$ENDIF}

Procedure FcFindClose(Var F : TFcFind);
Begin
  {$IFDEF OS2PC}
  If F.H <> -1 Then Dummy := DosFindClose(F.H);
  F.H := -1;
  {$ELSE}
  FindClose(F.Sr);
  {$ENDIF}
End;

{ renseignements sur un fichier ou un dossier }
Function FcStat(Name : String; Var IsDir : Boolean; Var Size, Attr, Dt : LongInt) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  FcStat := False;
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then Exit;
  Attr := G32(@B, 20);
  IsDir := (Attr And $10) <> 0;
  Size := G32(@B, 12);
  Dt := (G16(@B, 8) Shl 16) Or G16(@B, 10);
  FcStat := True;
End;
{$ELSE}
Var St : Stat; Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  FcStat := False;
  If fpStat(FcSys(Name), St) <> 0 Then Exit;
  IsDir := fpS_ISDIR(St.st_mode);
  If IsDir Then Attr := $10 Else Attr := $20;
  If St.st_size > $7FFFFFFF Then Size := -1 Else Size := St.st_size;
  UnixSplit(St.st_mtime, Y, Mo, D, H, Mi, S, Wd);
  If Y < 1980 Then Y := 1980;
  Dt := ((((Y - 1980) Shl 9) Or (Mo Shl 5) Or D) Shl 16) Or ((H Shl 11) Or (Mi Shl 5) Or (S Div 2));
  FcStat := True;
End;
{$ENDIF}

Function FcSeek(H, Pos : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  FcSeek := DosSetFilePtr(H, Pos, 0, LongInt(@A)) = 0;
End;
{$ELSE}
Begin
  FcSeek := fpLSeek(H, Pos, Seek_Set) = Pos;
End;
{$ENDIF}

Procedure FcRmDir(Name : String);
Begin
  {$IFDEF OS2PC}
  Dummy := DosDeleteDir(Z(Name));
  {$ELSE}
  fpRmDir(FcSys(Name));
  {$ENDIF}
End;

{ heure de modification d'un fichier recu (date et heure DOS) }
{ heure de modification du client (date et heure DOS) sur le fichier
  ouvert H : DosSetFileInfo (DosSetPathInfo ne change que les attributs) }
Procedure FcSetTime(H, Dt : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  If (Dt = 0) Or (H = -1) Then Exit;
  If DosQueryFileInfo(H, 1, LongInt(@B), 24) <> 0 Then Exit;
  S16(@B, 8, (Dt Shr 16) And $FFFF); S16(@B, 10, Dt And $FFFF);
  Dummy := DosSetFileInfo(H, 1, LongInt(@B), 24);
End;
{$ELSE}
Begin
  If (Dt = 0) Or (H = -1) Then Exit;
End;
{$ENDIF}

{ supprimer une arborescence (dossier de reception) }
Procedure FcDelTree(Dir : String; Depth : LongInt);
Var F : TFcFind; S : String;
Begin
  If (Depth > 20) Or (Length(Dir) > 240) Then Exit;
  If FcFindFirst(Dir, F) Then
  Begin
    Repeat
      S := Dir + '\' + F.Nm;
      If F.IsDir Then FcDelTree(S, Depth + 1) Else Dummy := Ord(PDelete(S));
    Until Not FcFindNext(F);
  End;
  FcFindClose(F);
  FcRmDir(Dir);
End;

{ creer un dossier et ses parents (sous le dossier de reception) }
Procedure FcMkDirs(Name : String);
Var K : LongInt;
Begin
  For K := Length(FcRecv) + 2 To Length(Name) Do
    If Name[K] = '\' Then
      If Not PIsDir(Copy(Name, 1, K - 1)) Then PMkDir(Copy(Name, 1, K - 1));
  If Not PIsDir(Name) Then PMkDir(Name);
End;

Function FcStr(Var B : Array Of Byte; O : LongInt) : String;
Var S : String;
Begin
  S[0] := Chr(B[O]);
  If B[O] > 0 Then Move(B[O + 1], S[1], B[O]);
  FcStr := S;
End;

Function FcKb(Size : LongInt) : LongInt;
Begin
  If Size <= 0 Then FcKb := 0 Else FcKb := (Size Shr 10) + Ord((Size And 1023) <> 0);
End;

{ ==== OS2-Zero -> client ==== }

Procedure FoClose;
Begin
  If FoH <> -1 Then PClose(FoH);
  FoH := -1; FoHIdx := -1;
End;

Procedure FoBilan;
Begin
  If FoAsked <> 0 Then
    LogMsg('Presse-papiers : ' + IStr(FoDoneN) + ' fichier(s) de la liste coll'#130'(s) chez le client (' +
           IStr(FoSentKb) + ' Ko envoy'#130's en ' + IStr((PTicks - FoT0) Div 1000) + ' s).');
  FoAsked := 0;
End;

Procedure FoClear;
Begin
  FoClose;
  FoBilan;
  FoN := 0; FoFiles := 0; FoDirs := 0; FoKb := 0; FoNmLen := 0;
  FoDoneN := 0; FoSentB := 0; FoSentKb := 0; FdIdx := -1;
End;

Procedure FoAdd(Full : String; Rel : LongInt; IsDir : Boolean; Size, Attr, Dt : LongInt);
Begin
  If (FoN >= FcMax) Or (FoNmLen + Length(Full) + 1 > FcNmCap) Then Exit;
  If (Size < 0) And Not IsDir Then Exit;           { 2 Go ou plus : omis }
  FoOff[FoN] := FoNmLen;
  FoNm[FoNmLen] := Length(Full);
  Move(Full[1], FoNm[FoNmLen + 1], Length(Full));
  FoNmLen := FoNmLen + Length(Full) + 1;
  FoRel[FoN] := Rel;
  If IsDir Then
  Begin
    FoAttr[FoN] := $10;
    FoSize[FoN] := 0;
    Inc(FoDirs);
  End
  Else
  Begin
    FoAttr[FoN] := Attr And $27;
    FoSize[FoN] := Size;
    FoKb := FoKb + FcKb(Size);
    Inc(FoFiles);
  End;
  FoDt[FoN] := Dt;
  FoEnd[FoN] := 0;
  Inc(FoN);
End;

{ contenu d'un dossier, a plat (le dossier lui-meme est deja ajoute) }
Procedure FoScan(Dir : String; Rel, Depth : LongInt);
Var F : TFcFind; S : String;
Begin
  If Depth > 16 Then Exit;
  If FcFindFirst(Dir, F) Then
  Begin
    Repeat
      If Length(Dir) + Length(F.Nm) < 250 Then
      Begin
        S := Dir + '\' + F.Nm;
        FoAdd(S, Rel, F.IsDir, F.Size, F.Attr, F.Dt);
        If F.IsDir Then FoScan(S, Rel, Depth + 1);
      End;
    Until (FoN >= FcMax) Or Not FcFindNext(F);
  End;
  FcFindClose(F);
End;

{ fichiers copies dans l'Explorateur (EXPLORER.CLP, mode 1 ou 2, texte
  egal a celui du presse-papiers du systeme) : liste a offrir au client }
Function FcOffer : Boolean;
Var P : PBytes; Mode, N, I, Q, M, K, Sz, At, Dt : LongInt; S : String; IsDir : Boolean;
Begin
  FcOffer := False;
  P := FcClp;
  If P = Nil Then Exit;
  Mode := G32(P, 0); N := G32(P, 4);
  If ((Mode <> 1) And (Mode <> 2)) Or (N <= 0) Or (N > FcMax) Then Exit;
  M := ClipGet;
  K := 0;
  While (K < M) And (P^[ClpTxtO + K] = ClipTxt[K]) Do Inc(K);
  If (K < M) Or (P^[ClpTxtO + M] <> 0) Then Exit;
  FoClear;
  Q := 16;
  For I := 1 To N Do
  Begin
    S := FcGetZ(P, Q, 255);
    Q := Q + Length(S) + 1;
    If Q >= ClpTxtO Then Break;
    While (Length(S) > 3) And ((S[Length(S)] = '\') Or (S[Length(S)] = '/')) Do Delete(S, Length(S), 1);
    K := Length(S);
    While (K > 0) And (S[K] <> '\') And (S[K] <> '/') Do Dec(K);
    If (S <> '') And (K < Length(S)) And FcStat(S, IsDir, Sz, At, Dt) Then
    Begin
      FoAdd(S, K + 1, IsDir, Sz, At, Dt);
      If IsDir Then FoScan(S, K + 1, 0);
    End;
  End;
  FcOffer := FoN > 0;
  If FoN > 0 Then
    LogMsg('Presse-papiers : ' + IStr(FoFiles) + ' fichier(s) et ' + IStr(FoDirs) + ' dossier(s) (' + IStr(FoKb) +
           ' Ko) copi'#130's dans OS2-Zero, annonc'#130's au client.');
End;

{ FILEDESCRIPTORW de l'element I dans FdBuf }
Procedure FdMake(I : LongInt);
Var S : String; Lo, Hi, K, C : LongInt;
Begin
  FillChar(FdBuf, SizeOf(FdBuf), 0);
  FdIdx := I;
  If (I < 0) Or (I >= FoN) Then Exit;
  { FD_ATTRIBUTES, FD_WRITESTIME, FD_FILESIZE, FD_PROGRESSUI }
  S32(@FdBuf, 0, $4064);
  If FoAttr[I] = 0 Then S32(@FdBuf, 36, $80) Else S32(@FdBuf, 36, FoAttr[I]);
  DrDosFt(FoDt[I], Lo, Hi);
  S32(@FdBuf, 56, Lo); S32(@FdBuf, 60, Hi);
  S32(@FdBuf, 64, 0); S32(@FdBuf, 68, FoSize[I]);
  S := FcStr(FoNm, FoOff[I]);
  S := Copy(S, FoRel[I], 255);
  For K := 1 To MinI(Length(S), 259) Do
  Begin
    C := Ord(S[K]);
    If C >= $80 Then C := Cp850[C - $80];
    If C = Ord('/') Then C := Ord('\');
    S16(@FdBuf, 72 + (K - 1) * 2, C);
  End;
End;

{ octets produits au fil d'un envoi (ClipSendG) }
Procedure FcGen(Gen, Off, N : LongInt; Dst : PBytes);
Var I, J, C, K : LongInt;
Begin
  If Gen = 1 Then
  Begin
    K := 0;
    While K < N Do
    Begin
      I := (Off + K) Div 592; J := (Off + K) Mod 592;
      If I <> FdIdx Then FdMake(I);
      C := MinI(N - K, 592 - J);
      Move(FdBuf[J], Dst^[K], C);
      K := K + C;
    End;
  End
  Else If Gen = 2 Then
  Begin
    K := 0;
    If FoH <> -1 Then K := PRead(FoH, Dst, N);
    If K < 0 Then K := 0;
    If K < N Then
    Begin
      FillChar(Dst^[K], N - K, 0);    { fichier raccourci entre-temps }
      FoPos := -1;                     { position a retrouver (FcSeek) }
    End;
  End
  Else FillChar(Dst^[0], N, 0);
End;

{ Format Data Response : CLIPRDR_FILELIST (cItems puis les descripteurs) }
Function FcSendList : Boolean;
Begin
  S32(@VcOut, 8, FoN);
  FdIdx := -1;
  If FoAsked = 0 Then
  Begin
    FoT0 := PTicks;
    LogMsg('Presse-papiers : le client colle ' + IStr(FoFiles) + ' fichier(s) et ' + IStr(FoDirs) + ' dossier(s) (' +
           IStr(FoKb) + ' Ko).');
  End;
  Inc(FoAsked);
  FcSendList := ClipSendG(5, 1, 4, FoN * 592, 1);
End;

{ FILECONTENTS_REQUEST du client : taille ou morceau d'un fichier offert }
Function FcContentsReq(Dl : LongInt) : Boolean;
Var Sid, Lx, Fl, PLo, PHi, Cb, N : LongInt;
Begin
  Sid := 0;
  If Dl >= 4 Then Sid := G32(@VcBuf, 8);
  S32(@VcOut, 8, Sid);
  FcContentsReq := True;
  If (Dl < 24) Or (ClipSrvKind <> 2) Or Not ClipFiles Then
  Begin
    FcContentsReq := ClipSend(9, 2, 4);
    Exit;
  End;
  Lx := G32(@VcBuf, 12); Fl := G32(@VcBuf, 16); PLo := G32(@VcBuf, 20); PHi := G32(@VcBuf, 24);
  Cb := G32(@VcBuf, 28);
  If (Lx < 0) Or (Lx >= FoN) Then
  Begin
    FcContentsReq := ClipSend(9, 2, 4);
    Exit;
  End;
  If (FoAttr[Lx] And $10) <> 0 Then
  Begin
    FcContentsReq := ClipSend(9, 2, 4);
    Exit;
  End;
  If (Fl And 1) <> 0 Then
  Begin
    { FILECONTENTS_SIZE : 8 octets ; un fichier vide n'a pas de RANGE :
      il est colle des que sa taille est demandee }
    S32(@VcOut, 12, FoSize[Lx]); S32(@VcOut, 16, 0);
    If (FoSize[Lx] = 0) And (FoEnd[Lx] = 0) Then
    Begin
      FoEnd[Lx] := 1;
      Inc(FoDoneN);
      If FoDoneN = FoFiles Then FoBilan;
    End;
    FcContentsReq := ClipSend(9, 1, 12);
    Exit;
  End;
  { FILECONTENTS_RANGE }
  If (PHi <> 0) Or (PLo < 0) Or (Cb < 0) Then
  Begin
    FcContentsReq := ClipSend(9, 2, 4);
    Exit;
  End;
  If FoHIdx <> Lx Then
  Begin
    FoClose;
    If Not POpenRead(FcStr(FoNm, FoOff[Lx]), FoH) Then
    Begin
      FoH := -1;
      FcContentsReq := ClipSend(9, 2, 4);
      Exit;
    End;
    FoHIdx := Lx; FoPos := 0;
  End;
  If FoPos <> PLo Then
    If Not FcSeek(FoH, PLo) Then
    Begin
      FoClose;
      FcContentsReq := ClipSend(9, 2, 4);
      Exit;
    End;
  If Cb > FcMaxReq Then Cb := FcMaxReq;
  If PLo >= FoSize[Lx] Then N := 0 Else N := MinI(Cb, FoSize[Lx] - PLo);
  FoPos := PLo + N;
  FoSentB := FoSentB + N;
  FoSentKb := FoSentKb + (FoSentB Shr 10);
  FoSentB := FoSentB And 1023;
  If (FoPos >= FoSize[Lx]) And (FoEnd[Lx] = 0) Then
  Begin
    FoEnd[Lx] := 1;
    Inc(FoDoneN);
    If FoDoneN = FoFiles Then FoBilan;
  End;
  FcContentsReq := ClipSendG(9, 1, 4, N, 2);
End;

{ ==== client -> OS2-Zero ==== }

Procedure FiClose(Del : Boolean);
Begin
  If FiH <> -1 Then
  Begin
    PClose(FiH);
    If Del And (FiIdx >= 0) And (FiIdx < FiN) Then Dummy := Ord(PDelete(FcRecv + '\' + FcStr(FiNm, FiOff[FiIdx])));
  End;
  FiH := -1;
End;

Procedure FiEnd(St : LongInt; Why : String);
Var D : PBytes;
Begin
  FiClose(St <> 3);
  FiBusy := False; FiWait := False;
  D := FcDat;
  If D <> Nil Then
  Begin
    S32(D, 16, FiDoneN); S32(D, 24, FiDoneKb);
    FcPutZ(D, 64, Why, 250);
  End;
  FcState(St);
  If St = 3 Then
  Begin
    FiTotFiles := FiTotFiles + FiDoneN; FiTotKb := FiTotKb + FiDoneKb;
    LogMsg('Presse-papiers : ' + IStr(FiDoneN) + ' fichier(s) et ' + IStr(FiDirs) + ' dossier(s) re'#135'us du client (' +
           IStr(FiDoneKb) + ' Ko en ' + IStr((PTicks - FiT0) Div 1000) + ' s).');
  End
  Else If St = 6 Then LogMsg('Presse-papiers : r'#130'ception des fichiers annul'#130'e (' + IStr(FiDoneN) + ' re'#135'u(s)).')
  Else LogMsg('Presse-papiers : r'#130'ception des fichiers impossible : ' + Why + '.');
  {$IFNDEF OS2PC}
  If PEnv('RDPSRV_FCTEST') <> '' Then
    WriteLn('FCTEST: FIN etat ', St, ' (', Why, ') ', FiDoneN, ' fichier(s), ', FiDoneKb, ' Ko');
  {$ENDIF}
End;

{ le presse-papiers du client a change (nouvelle Format List) ou la session finit }
Procedure FcListGone;
Var P : PBytes;
Begin
  If FiBusy Then FiEnd(4, 'le presse-papiers du client a chang'#130);
  If FiN > 0 Then
  Begin
    P := FcClp;
    If (P <> Nil) And (G32(P, 0) = 3) And (G32(P, 8) = FiListId) Then S32(P, 0, 0);
  End;
  FiN := 0;
End;

Function FcHaveList : Boolean;
Begin
  FcHaveList := FiN > 0;
End;

{ nom relatif recu (page 850) rendu sur : ni absolu, ni "..", caracteres
  interdits remplaces ; vide s'il faut l'ignorer }
Function FiSafe(S : String) : String;
Var K : LongInt; R, C : String;
Begin
  R := ''; C := '';
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = '\') Or (S[K] = '/') Then
    Begin
      While (C <> '') And ((C[Length(C)] = ' ') Or (C[Length(C)] = '.')) And (C <> '..') Do Delete(C, Length(C), 1);
      If C = '..' Then
      Begin
        FiSafe := '';
        Exit;
      End;
      If C <> '' Then
        If R = '' Then R := C Else R := R + '\' + C;
      C := '';
    End
    Else If S[K] In [':', '*', '?', '"', '<', '>', '|'] Then C := C + '_'
    Else If Ord(S[K]) >= 32 Then C := C + S[K];
  If Length(R) > 200 Then R := '';
  FiSafe := R;
End;

{ Format Data Response FileGroupDescriptorW : la liste des fichiers du
  client devient EXPLORER.CLP en mode 3 (les chemins dans le dossier de
  reception) et le texte (les noms) le presse-papiers du systeme }
Function FcListIn(Dl : LongInt) : Boolean;
Var N, I, O, Fl, At, K, Q, T, Top : LongInt; S, Nm : String; Ok, Seen : Boolean; P, D : PBytes;
Begin
  FcListIn := True;
  FcListGone;
  If Dl < 4 Then Exit;
  N := G32(@VcBuf, 8);
  If N <= 0 Then Exit;
  If N > (Dl - 4) Div 592 Then
  Begin
    LogMsg('Presse-papiers : liste de fichiers du client tronqu'#130'e (' + IStr(N) + ' '#130'l'#130'ments annonc'#130's).');
    N := (Dl - 4) Div 592;
  End;
  If N > FcMax Then N := FcMax;
  FiN := 0; FiFiles := 0; FiDirs := 0; FiKb := 0; FiNmLen := 0;
  For I := 0 To N - 1 Do
  Begin
    O := 12 + I * 592;
    Fl := G32(@VcBuf, O);
    At := G32(@VcBuf, O + 36);
    S := FiSafe(DrName(@VcBuf, O + 72, 510, Ok));
    If Ok And (S <> '') And (FiNmLen + Length(S) + 1 <= FcNmCap) Then
    Begin
      FiOff[FiN] := FiNmLen;
      FiNm[FiNmLen] := Length(S);
      Move(S[1], FiNm[FiNmLen + 1], Length(S));
      FiNmLen := FiNmLen + Length(S) + 1;
      FiAttr[FiN] := At;
      If (Fl And 4) = 0 Then FiAttr[FiN] := 0;
      If (FiAttr[FiN] And $10) <> 0 Then
      Begin
        FiSize[FiN] := 0;
        Inc(FiDirs);
      End
      Else
      Begin
        FiSize[FiN] := -1;                 { inconnue : FILECONTENTS_SIZE }
        If (Fl And $40) <> 0 Then
          If G32(@VcBuf, O + 64) <> 0 Then FiSize[FiN] := -2     { 4 Go ou plus }
          Else If G32(@VcBuf, O + 68) < 0 Then FiSize[FiN] := -2 { 2 Go ou plus }
          Else FiSize[FiN] := G32(@VcBuf, O + 68);
        FiKb := FiKb + FcKb(FiSize[FiN]);
        Inc(FiFiles);
      End;
      If (Fl And $20) <> 0 Then FiDt[FiN] := DrFtDos(G32(@VcBuf, O + 56), G32(@VcBuf, O + 60)) Else FiDt[FiN] := 0;
      Inc(FiN);
    End;
  End;
  If FiN = 0 Then Exit;
  Inc(FcIdGen);
  FiListId := FcIdGen;
  { EXPLORER.CLP : mode 3, premiers niveaux (sans doublon) }
  P := FcClp;
  If P = Nil Then Exit;
  S32(P, 0, 0);
  Q := 16; T := 0; Top := 0;
  For I := 0 To FiN - 1 Do
  Begin
    S := FcStr(FiNm, FiOff[I]);
    K := Pos('\', S);
    If K > 0 Then S := Copy(S, 1, K - 1);
    Seen := False;
    For K := 0 To I - 1 Do
    Begin
      Nm := FcStr(FiNm, FiOff[K]);
      If (UpStr(Nm) = UpStr(S)) Or (UpStr(Copy(Nm, 1, Length(S) + 1)) = UpStr(S) + '\') Then Seen := True;
    End;
    Nm := FcRecv + '\' + S;
    If (Not Seen) And (Q + Length(Nm) + 1 < ClpTxtO) And (T + Length(S) + 2 < ClipCap) Then
    Begin
      FcPutZ(P, Q, Nm, 255);
      Q := Q + Length(Nm) + 1;
      If T > 0 Then
      Begin
        ClipTxt[T] := 13; ClipTxt[T + 1] := 10;
        T := T + 2;
      End;
      Move(S[1], ClipTxt[T], Length(S));
      T := T + Length(S);
      Inc(Top);
    End;
  End;
  ClipTxt[T] := 0;
  Move(ClipTxt, P^[ClpTxtO], T + 1);
  S32(P, 4, Top); S32(P, 8, FiListId);
  S32(P, 0, 3);
  { RDPCLIP.DAT : liste prete, rien de recu }
  D := FcDat;
  If D <> Nil Then
  Begin
    FillChar(D^[0], 1024, 0);
    S32(D, 0, FcMagic); S32(D, 8, FiListId); S32(D, 12, FiFiles); S32(D, 20, FiKb); S32(D, 28, FiDirs);
    FcPutZ(D, 320, FcRecv, 250);
    FcState(0);
  End;
  ClipSeen := ClipPut(T);
  LogMsg('Presse-papiers : ' + IStr(FiFiles) + ' fichier(s) et ' + IStr(FiDirs) + ' dossier(s) (' + IStr(FiKb) +
         ' Ko) copi'#130's chez le client ; Coller dans l''Explorateur les re'#135'oit.');
  {$IFNDEF OS2PC}
  If PEnv('RDPSRV_FCTEST') <> '' Then
  Begin
    WriteLn('FCTEST: LISTE ', FiN, ' element(s), ', FiFiles, ' fichier(s), ', FiDirs, ' dossier(s), ', FiKb, ' Ko');
    For I := 0 To FiN - 1 Do
      WriteLn('FCTEST:   ', FcStr(FiNm, FiOff[I]), ' taille ', FiSize[I], ' attributs ', FiAttr[I], ' date ',
              Hex8(FiDt[I]));
    FcState(1);
  End;
  {$ENDIF}
End;

{ demande au client : FILECONTENTS_SIZE (Kind 1) ou RANGE (2) de l'element FiIdx }
Function FiAsk(Kind : LongInt) : Boolean;
Begin
  Inc(FiStream);
  FiKind := Kind;
  S32(@VcOut, 8, FiStream); S32(@VcOut, 12, FiIdx);
  If Kind = 1 Then
  Begin
    S32(@VcOut, 16, 1); S32(@VcOut, 20, 0); S32(@VcOut, 24, 0); S32(@VcOut, 28, 8);
  End
  Else
  Begin
    S32(@VcOut, 16, 2); S32(@VcOut, 20, FiPos); S32(@VcOut, 24, 0);
    S32(@VcOut, 28, MinI(FcRange, FiSize[FiIdx] - FiPos));
  End;
  S32(@VcOut, 32, 0);                  { clipDataId (sans verrouillage) }
  FiWait := True;
  FiDeadline := PTicks + 30000;
  FiAsk := ClipSend(8, 0, 28);
End;

Procedure FiProgress;
Var D : PBytes;
Begin
  D := FcDat;
  If D <> Nil Then
  Begin
    S32(D, 16, FiDoneN); S32(D, 24, FiDoneKb); S32(D, 32, PTicks);
  End;
  If (PTicks - FiLogT >= 5000) And (FiKb > 0) Then
  Begin
    FiLogT := PTicks;
    LogMsg('Presse-papiers : r'#130'ception ' + IStr(MinI(100, (FiDoneKb * 100) Div FiKb)) + ' % (' + IStr(FiDoneKb) +
           ' Ko sur ' + IStr(FiKb) + ').');
  End;
End;

{ element suivant de la reception (dossiers crees tout de suite, fichier
  ouvert puis demande au client) }
Function FiStep : Boolean;
Var S : String; Loop, K : LongInt;
Begin
  FiStep := True;
  Loop := 0;
  While FiBusy And Not FiWait Do
  Begin
    If FiH = -1 Then
    Begin
      Inc(FiIdx);
      Inc(Loop);
      If FiIdx >= FiN Then
      Begin
        FiEnd(3, '');
        Exit;
      End;
      S := FcRecv + '\' + FcStr(FiNm, FiOff[FiIdx]);
      If (FiAttr[FiIdx] And $10) <> 0 Then
      Begin
        FcMkDirs(S);
        If Loop > 64 Then Exit;        { la suite au tour suivant }
        Continue;
      End;
      If FiSize[FiIdx] = -2 Then
      Begin
        FiEnd(4, 'fichier de 2 Go ou plus');
        Exit;
      End;
      { dossiers parents (s'ils ne sont pas dans la liste) }
      If Pos('\', FcStr(FiNm, FiOff[FiIdx])) > 0 Then
      Begin
        K := Length(S);
        While (K > 0) And (S[K] <> '\') Do Dec(K);
        FcMkDirs(Copy(S, 1, K - 1));
      End;
      If Not POpenWrite(S, False, FiH) Then
      Begin
        FiH := -1;
        FiEnd(4, 'impossible d'''#130'crire dans ' + FcRecv);
        Exit;
      End;
      FiPos := 0;
      If FiSize[FiIdx] = -1 Then
      Begin
        FiStep := FiAsk(1);
        Exit;
      End;
    End;
    If FiPos >= FiSize[FiIdx] Then
    Begin
      FcSetTime(FiH, FiDt[FiIdx]);
      FiClose(False);
      Inc(FiDoneN);
      FiProgress;
      If Loop > 64 Then Exit;
    End
    Else
    Begin
      FiStep := FiAsk(2);
      Exit;
    End;
  End;
End;

{ FILECONTENTS_RESPONSE du client }
Function FcContentsResp(Fl, Dl : LongInt) : Boolean;
Var N, W : LongInt;
Begin
  FcContentsResp := True;
  If (Not FiBusy) Or (Not FiWait) Or (Dl < 4) Then Exit;
  If G32(@VcBuf, 8) <> FiStream Then Exit;
  FiWait := False;
  If (Fl And 1) = 0 Then
  Begin
    FiEnd(4, 'le client refuse de donner un fichier');
    Exit;
  End;
  If FiKind = 1 Then
  Begin
    If (Dl < 12) Or (G32(@VcBuf, 16) <> 0) Or (G32(@VcBuf, 12) < 0) Then
    Begin
      FiEnd(4, 'fichier de 2 Go ou plus');
      Exit;
    End;
    FiSize[FiIdx] := G32(@VcBuf, 12);
    FiKb := FiKb + FcKb(FiSize[FiIdx]);
  End
  Else
  Begin
    N := Dl - 4;
    If N > FiSize[FiIdx] - FiPos Then N := FiSize[FiIdx] - FiPos;
    If N > 0 Then
    Begin
      W := PWrite(FiH, @VcBuf[12], N);
      If W <> N Then
      Begin
        FiEnd(4, 'disque plein ou erreur d'''#130'criture');
        Exit;
      End;
    End;
    If N <= 0 Then FiSize[FiIdx] := FiPos      { fin prematuree : le fichier s'arrete la }
    Else FiPos := FiPos + N;
    FiDoneB := FiDoneB + N;
    FiDoneKb := FiDoneKb + (FiDoneB Shr 10);
    FiDoneB := FiDoneB And 1023;
  End;
  FiProgress;
  FcContentsResp := FiStep;
End;

{ a chaque tour de la session : demande de l'Explorateur, annulation, delai }
Function FcPoll : Boolean;
Var St, K : LongInt; D : PBytes;
Begin
  FcPoll := True;
  If Not ClipOn Then Exit;
  D := FcDat;
  If (D = Nil) Or (G32(D, 0) <> FcMagic) Then Exit;
  St := G32(D, 4);
  If (St = 1) And Not FiBusy Then
  Begin
    If (FiN = 0) Or (G32(D, 8) <> FiListId) Then
    Begin
      FcPutZ(D, 64, 'les fichiers du client ne sont plus disponibles', 250);
      FcState(4);
      Exit;
    End;
    { nouveau Coller : dossier de reception vide, puis les elements un a un }
    FcDelTree(FcRecv, 0);
    { D:\RDPSRV\RECU sur le CD en direct : D:\RDPSRV d'abord }
    If Not PIsDir(FcRecv) Then
    Begin
      K := Length(FcRecv);
      While (K > 3) And (FcRecv[K] <> '\') Do Dec(K);
      If (K > 3) And Not PIsDir(Copy(FcRecv, 1, K - 1)) Then PMkDir(Copy(FcRecv, 1, K - 1));
      PMkDir(FcRecv);
    End;
    FiBusy := True; FiWait := False; FiIdx := -1; FiH := -1;
    FiDoneN := 0; FiDoneB := 0; FiDoneKb := 0; FiT0 := PTicks; FiLogT := PTicks;
    FcPutZ(D, 64, '', 250);
    FcState(2);
    LogMsg('Presse-papiers : r'#130'ception de ' + IStr(FiFiles) + ' fichier(s) et ' + IStr(FiDirs) +
           ' dossier(s) du client (' + IStr(FiKb) + ' Ko).');
    FcPoll := FiStep;
    Exit;
  End;
  If Not FiBusy Then Exit;
  If St = 5 Then
  Begin
    FiEnd(6, 'annul'#130);
    Exit;
  End;
  If FiWait And (PTicks - FiDeadline >= 0) Then
  Begin
    FiEnd(4, 'le client ne r'#130'pond plus');
    Exit;
  End;
  If Not FiWait Then FcPoll := FiStep;
End;

{$IFDEF OS2PC}
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';

{ Ko libres de l'unite D (-1 : inconnue) }
Function FcFreeKb(D : Char) : Double;
Var B : Array[0..31] Of Byte; R : Double;
Begin
  FcFreeKb := -1;
  If Not (UpCase(D) In ['C'..'Z']) Then Exit;
  If DosQueryFSInfo(Ord(UpCase(D)) - 64, 1, LongInt(@B), 18) <> 0 Then Exit;
  R := G32(@B, 12) * 1.0 * G32(@B, 4);
  FcFreeKb := R * (G32(@B, 16) And $FFFF) / 1024;
End;

{ dossier de reception : DataDir\RECU ; sur le CD en direct (zone
  d'ecriture de C: d'environ 540 Ko, noms en majuscules), D:\RDPSRV\RECU si
  D: (disque virtuel) a plus de place }
Function FcRecvDir : String;
Var A, B : Double;
Begin
  FcRecvDir := DataDir + '\RECU';
  If Length(DataDir) < 2 Then Exit;
  A := FcFreeKb(DataDir[1]);
  If (A < 0) Or (A >= 16384) Then Exit;
  B := FcFreeKb('D');
  If (UpCase(DataDir[1]) <> 'D') And (B > A) Then FcRecvDir := 'D:\RDPSRV\RECU';
End;
{$ENDIF}

{ debut et fin de session }
Procedure FcReset;
Begin
  FoH := -1; FoHIdx := -1; FoAsked := 0;
  FoN := 0; FiN := 0; FiH := -1; FiBusy := False; FiWait := False;
  FiTotFiles := 0; FiTotKb := 0;
  If FcIdGen = 0 Then FcIdGen := PTicks And $FFFF;
  {$IFDEF OS2PC}
  FcRecv := FcRecvDir;
  {$ELSE}
  FcRecv := PEnv('RDPSRV_FILEOUT');
  If FcRecv = '' Then FcRecv := DataDir + '\RECU';
  {$ENDIF}
End;

Function FcEnd : String;
Var D : PBytes;
Begin
  FoClear;
  FcListGone;
  D := FcDat;
  If (D <> Nil) And (G32(D, 0) = FcMagic) Then
  Begin
    S32(D, 8, 0);
    FcPutZ(D, 64, 'session du Bureau '#133' distance termin'#130'e', 250);
    FcState(4);
  End;
  FcEnd := '';
  If FiTotFiles > 0 Then FcEnd := ', fichiers re'#135'us : ' + IStr(FiTotFiles) + ' (' + IStr(FiTotKb) + ' Ko)';
End;

{ --- session complete sur la socket S (adresse Ip) --- }
Procedure RdpSession(S, Ip : LongInt);
Var K, L, NextScan, Idle : LongInt; Ok : Boolean; Why : String;
Begin
  SessIp := Ip; SessUser := ''; SessClient := ''; SessTls := '';
  SessOut := 0; SessIn := 0; SessFrames := 0;
  TBytesIn := 0; TBytesOut := 0;
  Active := False; Suppress := False; KickNow := False; RdpWhy := ''; InfoSeen := False;
  MouBtn := 0; MouX := 0; MouY := 0;
  PtrCli := False; PtrSent := 0; PtrCached := 0; SprCnt := 0;
  CliColorPtr := 0; CliPtrCache := 0;
  For K := 0 To 4095 Do SprRow[K] := -1;
  ClipChan := 0; ClipOn := False; ClipAsk := 0; VcLen := 0; ClipRecv := 0; ClipSent := 0;
  FcReset;
  DrReset;
  InfoUser := ''; InfoDom := '';
  NlaUser := '';
  Inc(StatConn);
  TSock := S; TRawLen := 0; TFail := False; TEof := False; TErr := '';
  TRdOn := False; TWrOn := False;
  { 30 s pour negocier, chiffrer et s'authentifier }
  TDeadline := PTicks + 30000;
  If Not X224Accept(Why) Then
  Begin
    Inc(StatRefused);
    LogMsg('Refus de ' + IpStr(Ip) + ' : ' + Why + '.');
    Exit;
  End;
  If Not TlsAccept(S) Then
  Begin
    Inc(StatRefused);
    LogMsg('TLS refus'#130' avec ' + IpStr(Ip) + ' : ' + TErr + '.');
    Exit;
  End;
  If TVer = $0304 Then SessTls := 'TLS 1.3, AES-128-GCM' Else SessTls := 'TLS 1.2, AES-128-GCM';
  If Not NlaAccept Then
  Begin
    Inc(StatFail);
    IpFail(Ip);
    If TFail Then NtWhy := NtWhy + ' (' + TErr + ')';
    LogMsg(#144'chec de l''authentification de ' + IpStr(Ip) + ' (' + NlaUser + ') : ' + NtWhy + '.');
    PSleep(1000);
    Exit;
  End;
  IpOk(Ip);
  SessUser := NlaUser;
  LogMsg('Authentifi'#130' : ' + SessUser + ' depuis ' + IpStr(Ip) + ' (' + SessTls + ', NLA NTLMv2).');
  { activation : 60 s }
  TDeadline := PTicks + 60000;
  K := ReadPdu(L);
  If (K <> 1) Or Not ConnectInitial(L) Then
  Begin
    LogMsg('Connexion MCS invalide de ' + IpStr(Ip) + '.');
    Exit;
  End;
  SessClient := CliName;
  If Not ScrOpen Then
  Begin
    LogMsg('Ecran indisponible : session refus'#130'e.');
    Exit;
  End;
  PrevSize := ScrPitch * ScrH;
  GetMem(Prev, PrevSize);
  FillChar(Prev^, PrevSize, 0);
  FullRefresh := True;
  FsReset;
  SessOn := True; SessT0 := PTicks; SessLast := PTicks;
  If Not ConnectResponse Then
  Begin
    FreeMem(Prev, PrevSize); Prev := Nil;
    SessOn := False;
    ScrClose;
    Exit;
  End;
  NextScan := 0;
  Ok := True;
  Repeat
    If StopAsked Or KickNow Then
    Begin
      If KickNow Then RdpWhy := 'd'#130'connexion par l''administrateur' Else RdpWhy := 'arr'#136't du serveur';
      Break;
    End;
    If Active And Not Suppress Then
    Begin
      If PTicks - NextScan >= 0 Then
      Begin
        If Not ScreenUpdate Then
        Begin
          Ok := False;
          Break;
        End;
        If Not PtrUpdate Then
        Begin
          Ok := False;
          Break;
        End;
        NextScan := PTicks + CfgScanMs;
        { transfert en cours sur un lecteur du client : ecran examine 4 fois
          moins souvent (le chiffrement TLS est partage avec les fichiers) }
        If (DrNDev > 0) And (PTicks - DrLastIo < 500) Then NextScan := PTicks + 4 * CfgScanMs;
      End;
      { presse-papiers (demande 391) : Monitor Ready, puis copies d'OS2-Zero }
      If (ClipChan <> 0) And Not ClipOn Then
        If Not ClipStart Then
        Begin
          Ok := False;
          Break;
        End;
      If Not ClipPoll Then
      Begin
        Ok := False;
        Break;
      End;
      { fichiers du client demandes par l'Explorateur (demande 402) }
      If Not FcPoll Then
      Begin
        Ok := False;
        Break;
      End;
      { lecteurs du client (demande 392) : Server Announce, puis requetes de RDPDR.IFS }
      If (DrChan <> 0) And Not DrOn Then
        If Not DrStart Then
        Begin
          Ok := False;
          Break;
        End;
      If Not DrPoll Then
      Begin
        Ok := False;
        Break;
      End;
      {$IFNDEF OS2PC}
      If (DrTestIdx >= 0) And DrReady Then
      Begin
        K := DrTestIdx;
        DrTestIdx := -2;
        DrSelfTest(K);
      End;
      {$ENDIF}
      K := NextScan - PTicks;
      If K < 1 Then K := 1;
      If K > CfgScanMs Then K := CfgScanMs;
      { lecteurs attaches : la boucle tourne plus vite pour les requetes }
      If (DrNDev > 0) And (K > 5) Then K := 5;
    End
    Else K := 200;
    { autre client pendant la session : refuse tout de suite }
    If (SrvListen >= 0) And PWait(SrvListen, False, 0) Then
    Begin
      L := PAccept(SrvListen, Idle);
      If L >= 0 Then
      Begin
        Inc(StatRefused);
        LogMsg('Refus de ' + IpStr(Idle) + ' : une session est d'#130'j'#133' ouverte.');
        PSockClose(L);
      End;
    End;
    If Active And ScrMoved Then
    Begin
      RdpWhy := 'taille de l'''#130'cran chang'#130'e (reconnectez-vous)';
      Break;
    End;
    If TlsPending(K) Then
    Begin
      If Active Then TDeadline := 0;
      If Not Active Then TDeadline := PTicks + 60000;
      K := ReadPdu(L);
      If K = 0 Then
      Begin
        If RdpWhy = '' Then
        Begin
          If TFail Then RdpWhy := TErr Else RdpWhy := 'connexion ferm'#130'e par le client';
        End;
        Break;
      End;
      SessLast := PTicks;
      If K = 2 Then
      Begin
        If Active Then FastInput(L);
      End
      Else If L >= 8 Then
        If Not McsPdu(L) Then
        Begin
          If RdpWhy = '' Then
            If TFail Then RdpWhy := TErr Else RdpWhy := 'r'#130'ponse impossible';
          Break;
        End;
    End;
    { inactivite }
    If (CfgIdleMin > 0) And (PTicks - SessLast > CfgIdleMin * 60000) Then
    Begin
      RdpWhy := 'inactivit'#130' de ' + IStr(CfgIdleMin) + ' min';
      Break;
    End;
    SessIn := TBytesIn; SessOut := TBytesOut;
    Idle := 0;
  Until Not Ok;
  If (Not Ok) And (RdpWhy = '') Then RdpWhy := TErr;
  InjReleaseAll;
  { Disconnect Provider Ultimatum }
  If Not TFail Then
  Begin
    Tx[7] := $21; Tx[8] := $80;
    Dummy := Ord(SendTpkt(2));
  End;
  K := (PTicks - SessT0) Div 1000;
  If ClipOn Then Why := ', presse-papiers : ' + IStr(ClipRecv) + ' re'#135'u(s), ' + IStr(ClipSent) + ' envoy'#130'(s)'
  Else Why := '';
  Why := Why + FcEnd;
  Why := Why + DrEnd;
  LogMsg('Session termin'#130'e : ' + SessUser + ' (' + RdpWhy + ', ' + IStr(K Div 60) + ' min ' + IStr(K Mod 60) +
         ' s, ' + IStr(TBytesOut Div 1024) + ' Ko envoy'#130's' + Why + ').');
  ClipOn := False; ClipChan := 0;
  SessOn := False;
  FreeMem(Prev, PrevSize); Prev := Nil;
  ScrClose;
End;

{ ==================================================================== }
{ Ecran et entrees du systeme                                           }
{ ==================================================================== }

Const
  { palette des 16 couleurs du VGA (ecran fantome 640 x 480 x 16) }
  VgaPal : Array[0..15] Of LongInt = ($000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);

Var
  KeyDown : Array[0..511] Of Boolean;
  ScrFail : String;

{$IFDEF OS2PC}

Function WinQueryFramebuffer(P : LongInt) : LongInt; External 'PMWIN' Name 'WINQUERYFRAMEBUFFER';
Function WinQueryPtrSprite(P, PSave, Max : LongInt) : LongInt; External 'PMWIN' Name 'WINQUERYPTRSPRITE';

{ pointeur de PM (forme, pels caches dessous) : PMWIN le rend d'un coup,
  sans etre interrompu (code d'une DLL), donc coherent avec l'ecran }
Function SprQuery : Boolean;
Begin
  SprCnt := 0;
  SprQuery := WinQueryPtrSprite(LongInt(@SprInfo), LongInt(@SprE), SprMax) <> 0;
  SprCnt := SprInfo[5];
  If (SprCnt < 0) Or (SprCnt > SprMax) Then SprCnt := 0;
End;

Var
  FbInfo : Array[0..15] Of LongInt;

{ ecran de PM : adresse, pas, bits par pel, taille (PMWIN) }
Function ScrOpen : Boolean;
Var K, A : LongInt; Pl : PBytes;
Begin
  ScrOpen := False;
  ScrFail := 'Presentation Manager n''est pas en mode graphique';
  For K := 0 To 15 Do FbInfo[K] := 0;
  If WinQueryFramebuffer(LongInt(@FbInfo)) = 0 Then Exit;
  A := FbInfo[0];
  ScrPitch := FbInfo[1]; ScrBits := FbInfo[2]; ScrW := FbInfo[3]; ScrH := FbInfo[4];
  If (A = 0) Or (ScrW < 320) Or (ScrH < 200) Or (ScrW > 4096) Or (ScrH > 4096) Then Exit;
  ScrBase := Pointer(A);
  Case ScrBits Of
    4, 8 : ScrBpp := 1;
    15, 16 : ScrBpp := 2;
    24 : ScrBpp := 3;
    32 : ScrBpp := 4;
  Else
    Exit;
  End;
  For K := 0 To 15 Do ScrPal[K] := VgaPal[K];
  { 256 couleurs : VGA (0 a 15) puis cube 6 x 6 x 6 a partir de 32 (PMWIN) }
  For K := 16 To 255 Do ScrPal[K] := 0;
  If ScrBits = 8 Then
    For K := 0 To 215 Do
      ScrPal[32 + K] := (((K Div 36) * 51) Shl 16) Or ((((K Div 6) Mod 6) * 51) Shl 8) Or ((K Mod 6) * 51);
  Pl := Nil;
  ScrFail := '';
  ScrOpen := True;
End;

Procedure ScrClose;
Begin
  ScrBase := Nil;
End;

{ la taille ou le format de l'ecran a-t-il change ? }
Function ScrMoved : Boolean;
Var I : Array[0..15] Of LongInt; K : LongInt;
Begin
  For K := 0 To 15 Do I[K] := 0;
  Dummy := WinQueryFramebuffer(LongInt(@I));
  ScrMoved := (I[0] <> LongInt(ScrBase)) Or (I[2] <> ScrBits) Or (I[3] <> ScrW) Or (I[4] <> ScrH) Or
              (I[1] <> ScrPitch);
End;

{ code de touche du jeu 1 rendu au noyau comme s'il venait du clavier }
Procedure InjKey(Sc : LongInt; Ext, Up : Boolean);
Var K : LongInt;
Begin
  Sc := Sc And $7F;
  If Sc = 0 Then Exit;
  K := Sc + Ord(Ext) * 256;
  KeyDown[K] := Not Up;
  If Ext Then Dummy := KKbdCtl(5, $E0);
  If Up Then Dummy := KKbdCtl(5, Sc Or $80) Else Dummy := KKbdCtl(5, Sc);
End;

{ souris : position absolue (0..65535), boutons, molette (paquet du
  noyau marque absolu : MOUCALLS.DLL le place sans acceleration) }
Procedure InjMouse(X, Y, Btn, Wheel : LongInt);
Var Pk : Array[0..3] Of LongInt;
Begin
  FsMouseMap(X, Y);
  Pk[0] := (X * 65536 + ScrW Div 2) Div ScrW;
  Pk[1] := (Y * 65536 + ScrH Div 2) Div ScrH;
  If Pk[0] > 65535 Then Pk[0] := 65535;
  If Pk[1] > 65535 Then Pk[1] := 65535;
  Pk[2] := (Btn And 7) Or ((Wheel And 255) Shl 8) Or $10000;
  Pk[3] := KTicks;
  Dummy := KMonIo(1, 2, LongInt(@Pk));
End;

{ verrouillages : 1 Arret defil, 2 Verr num, 4 Verr maj }
Procedure InjSync(Toggle : LongInt);
Var V : LongInt;
Begin
  V := 0;
  If (Toggle And 1) <> 0 Then V := V Or $10;
  If (Toggle And 2) <> 0 Then V := V Or $20;
  If (Toggle And 4) <> 0 Then V := V Or $40;
  Dummy := KKbdCtl(1, V);
End;

{ fin de session : touches et boutons relaches }
Procedure InjReleaseAll;
Var K : LongInt;
Begin
  For K := 0 To 511 Do
    If KeyDown[K] Then InjKey(K And 255, K >= 256, True);
  If MouBtn <> 0 Then
  Begin
    MouBtn := 0;
    InjMouse(MouX, MouY, 0, 0);
  End;
End;

{$ELSE}

{ --- Linux (essais) : ecran d'essai de 1024 x 768 x 32, entrees ecrites --- }
Var
  TestFb : PBytes;
  TstSave : Array[0..255] Of LongInt;  { pointeur d'essai (plus bas) }
  TstSX, TstSY : LongInt;
  TstOn : Boolean;
  TestT : LongInt;

Procedure TestBox(X, Y, W, H, C : LongInt);
Var I, J, O : LongInt;
Begin
  For J := MaxI(Y, 0) To MinI(Y + H, ScrH) - 1 Do
    For I := MaxI(X, 0) To MinI(X + W, ScrW) - 1 Do
    Begin
      O := J * ScrPitch + I * 4;
      TestFb^[O] := C And 255; TestFb^[O + 1] := (C Shr 8) And 255; TestFb^[O + 2] := (C Shr 16) And 255;
      TestFb^[O + 3] := 0;
    End;
End;

Function ScrOpen : Boolean;
Var K : LongInt;
Begin
  ScrW := 1024; ScrH := 768; ScrBits := 32; ScrBpp := 4; ScrPitch := ScrW * 4;
  If TestFb = Nil Then GetMem(TestFb, ScrPitch * ScrH);
  ScrBase := TestFb;
  { bureau d'essai : fond turquoise d'OS/2, fenetre grise, barre de titre bleue, degrade }
  TestBox(0, 0, ScrW, ScrH, $00AAAA);
  TestBox(100, 100, 500, 300, $CCCCCC);
  TestBox(100, 100, 500, 24, $0000AA);
  For K := 0 To 255 Do TestBox(120 + K, 150, 1, 40, (K Shl 16) Or (255 - K));
  For K := 0 To 15 Do TestBox(120 + K * 24, 220, 20, 20, VgaPal[K]);
  TestT := 0;
  TstOn := False;
  ScrOpen := True;
End;

Procedure ScrClose;
Begin
End;

{ pointeur d'essai : fleche de PM (16 x 16) dessinee dans l'ecran
  d'essai comme un lutin (pels gardes), pour essayer le pointeur du
  client et son retrait de l'image }
Const
  TstPtrB : Array[0..15] Of LongInt = ($8000, $C000, $A000, $9000, $8800, $8400, $8200, $8100,
                                       $8080, $83C0, $9200, $A900, $C900, $8480, $0480, $0300);
  TstPtrW : Array[0..15] Of LongInt = ($0000, $0000, $4000, $6000, $7000, $7800, $7C00, $7E00,
                                       $7F00, $7C00, $6C00, $4600, $0600, $0300, $0300, $0000);
Procedure TstPtrHide;
Var R, C, X, Y : LongInt;
Begin
  If Not TstOn Then Exit;
  For R := 0 To 15 Do
    For C := 0 To 15 Do
      If TstSave[R * 16 + C] <> -1 Then
      Begin
        X := TstSX + C; Y := TstSY + R;
        Move(TstSave[R * 16 + C], TestFb^[Y * ScrPitch + X * 4], 4);
      End;
  TstOn := False;
End;

Procedure TstPtrDraw(X0, Y0 : LongInt);
Var R, C, X, Y, M : LongInt;
Begin
  TstPtrHide;
  TstSX := X0; TstSY := Y0;
  For R := 0 To 15 Do
    For C := 0 To 15 Do
    Begin
      TstSave[R * 16 + C] := -1;
      X := X0 + C; Y := Y0 + R;
      M := $8000 Shr C;
      If (X < ScrW) And (Y < ScrH) And (((TstPtrB[R] Or TstPtrW[R]) And M) <> 0) Then
      Begin
        Move(TestFb^[Y * ScrPitch + X * 4], TstSave[R * 16 + C], 4);
        TstSave[R * 16 + C] := TstSave[R * 16 + C] And $FFFFFF;
        If (TstPtrB[R] And M) <> 0 Then TestBox(X, Y, 1, 1, 0) Else TestBox(X, Y, 1, 1, $FFFFFF);
      End;
    End;
  TstOn := True;
End;

Function SprQuery : Boolean;
Var R, C, N : LongInt;
Begin
  For R := 0 To 71 Do SprInfo[R] := 0;
  SprInfo[0] := 1 Or (Ord(TstOn) * 2); SprInfo[1] := 16; SprInfo[2] := 16;
  SprInfo[6] := MouX; SprInfo[7] := MouY;
  For R := 0 To 15 Do
  Begin
    SprInfo[8 + R] := (TstPtrB[R] Or TstPtrW[R]) Shl 16;
    SprInfo[40 + R] := (TstPtrW[R] And Not TstPtrB[R]) Shl 16;
  End;
  N := 0;
  If TstOn Then
    For R := 0 To 15 Do
      For C := 0 To 15 Do
        If TstSave[R * 16 + C] <> -1 Then
        Begin
          SprE[N * 3] := TstSX + C; SprE[N * 3 + 1] := TstSY + R; SprE[N * 3 + 2] := TstSave[R * 16 + C];
          Inc(N);
        End;
  SprInfo[5] := N;
  SprCnt := N;
  SprQuery := True;
End;

Function ScrMoved : Boolean;
Var On_ : Boolean;
Begin
  { animation : un carre qui avance (mises a jour continues) }
  Inc(TestT);
  If (TestT Mod 5) = 0 Then
  Begin
    On_ := TstOn;
    TstPtrHide;
    TestBox(120 + ((TestT Div 5 - 1) Mod 40) * 10, 300, 10, 10, $CCCCCC);
    TestBox(120 + ((TestT Div 5) Mod 40) * 10, 300, 10, 10, $FF0000);
    If On_ Then TstPtrDraw(TstSX, TstSY);
  End;
  ScrMoved := False;
End;

Procedure InjKey(Sc : LongInt; Ext, Up : Boolean);
Begin
  KeyDown[(Sc And 255) + Ord(Ext) * 256] := Not Up;
  WriteLn('ENTREE touche ', Sc, ' etendue ', Ord(Ext), ' relachee ', Ord(Up));
End;

Procedure InjMouse(X, Y, Btn, Wheel : LongInt);
Begin
  TstPtrHide;
  If Btn <> 0 Then TestBox(X - 3, Y - 3, 7, 7, $FFFF00) Else TestBox(X - 1, Y - 1, 3, 3, $FFFFFF);
  TstPtrDraw(X, Y);
  If (Btn <> 0) Or (Wheel <> 0) Then WriteLn('ENTREE souris ', X, ' ', Y, ' boutons ', Btn, ' molette ', Wheel);
End;

Procedure InjSync(Toggle : LongInt);
Begin
  WriteLn('ENTREE verrouillages ', Toggle);
End;

Procedure InjReleaseAll;
Var K : LongInt;
Begin
  For K := 0 To 511 Do KeyDown[K] := False;
End;

{$ENDIF}

{ ==================================================================== }
{ Serveur : ecoute, une session a la fois                               }
{ ==================================================================== }

Var
  SrvRun, SrvStop, SrvBusy : Boolean;
  SrvPort : LongInt;
  SrvMsg : String;
  NetOk : Boolean;

Procedure ServerLoop;
Var L, S, Ip : LongInt;
Begin
  SrvMsg := '';
  TStop := @SrvStop;
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvMsg := 'TCP/IP indisponible (pas de carte r'#130'seau ?)';
    LogMsg(SrvMsg + '.');
    Exit;
  End;
  If Not CertOk Then
    If Not CertLoad Then
    Begin
      SrvMsg := 'certificat illisible (' + DataDir + '\RDPSRV.PEM)';
      LogMsg('Certificat illisible : ' + DataDir + '\RDPSRV.PEM.');
      Exit;
    End;
  L := PListen(SrvPort);
  If L < 0 Then
  Begin
    SrvMsg := 'le port ' + IStr(SrvPort) + ' est d'#130'j'#133' utilis'#130;
    LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SrvPort) + '.');
    Exit;
  End;
  SrvListen := L;
  SrvRun := True;
  LogMsg('Serveur d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ' (TLS + NLA obligatoires, ' + IStr(NUsers) +
         ' compte(s)).');
  While Not SrvStop Do
  Begin
    If PWait(L, False, 300) Then
    Begin
      S := PAccept(L, Ip);
      If S >= 0 Then
      Begin
        If IpLocked(Ip) Then
        Begin
          Inc(StatRefused);
          LogMsg('Refus de ' + IpStr(Ip) + ' : adresse verrouill'#130'e (trop d'''#130'checs).');
        End
        Else If NUsers = 0 Then
        Begin
          Inc(StatRefused);
          LogMsg('Refus de ' + IpStr(Ip) + ' : aucun compte (Utilisateurs -> Ajouter).');
        End
        Else
        Begin
          SrvBusy := True;
          RdpSession(S, Ip);
          SrvBusy := False;
        End;
        PSockClose(S);
        TSock := -1;
      End;
    End;
  End;
  PSockClose(L);
  SrvListen := -1;
  SrvRun := False;
  LogMsg('Serveur arr'#136't'#130'.');
End;

{ ==================================================================== }
{ Auto-test, ligne de commande, programme principal                     }
{ ==================================================================== }

Function HexOf(P : PBytes; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do S := S + HexB(P^[K]);
  HexOf := UpStr(S);
End;

Procedure Check(Nm, Got, Want : String; Var Ok : LongInt);
Begin
  If UpStr(Got) = UpStr(Want) Then
  Begin
    WriteLn('  ', Nm, ' : bon');
    Inc(Ok);
  End
  Else WriteLn('  ', Nm, ' : ECHEC (', Got, ' au lieu de ', Want, ')');
End;

Procedure SelfTest;
Var H : TB16; H2 : TB32; C : TMd; B : Array[0..299] Of Byte; S : String; K, Ok, N : LongInt; R : TRc4;
Begin
  Ok := 0; N := 0;
  WriteLn('RDPSRV : essais des algorithmes');
  S := 'abc';
  MdInit(C, True); MdAdd(C, @S[1], 3); MdDone(C, H); Inc(N);
  Check('MD4', HexOf(@H, 16), 'A448017AAF21D8525FC10AE87AA6729D', Ok);
  Md5Of(@S[1], 3, H); Inc(N);
  Check('MD5', HexOf(@H, 16), '900150983CD24FB0D6963F7D28E17F72', Ok);
  Sha256(@S[1], 3, H2); Inc(N);
  Check('SHA-256', HexOf(@H2, 32), 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD', Ok);
  For K := 0 To 15 Do B[K] := $0B;
  S := 'Hi There';
  HmacMd5(@B, 16, @S[1], 8, Nil, 0, H); Inc(N);
  Check('HMAC-MD5', HexOf(@H, 16), '9294727A3638BB1C13F48EF8158BFC9D', Ok);
  S := 'Key';
  Rc4Init(R, @S[1], 3);
  S := 'Plaintext';
  Rc4(R, @S[1], @B, 9); Inc(N);
  Check('RC4', HexOf(@B, 9), 'BBF316E8D940AF0AD3', Ok);
  NtHash('Password', H); Inc(N);
  Check('hachage NT', HexOf(@H, 16), 'A4F49C406510BDCAB6824EE7C30FD852', Ok);
  K := Uni16(@B, 0, 'USER');
  K := K + Uni16(@B, K, 'Domain');
  HmacMd5(@H, 16, @B, K, Nil, 0, H); Inc(N);
  Check('NTOWFv2 (MS-NLMP 4.2.4)', HexOf(@H, 16), '0C868A403BFD7A93A3001EF22EF02E3F', Ok);
  FileTimeOf(0, @B); Inc(N);
  Check('FILETIME', HexOf(@B, 8), '00803ED5DEB19D01', Ok);
  WriteLn('RDPSRV : ', Ok, '/', N, ' essais reussis');
End;

{ ==================================================================== }
{ Analyse de la securite (Serveur -> Analyse de la securite ; /AUDIT)  }
{ ==================================================================== }

{ Chaque point de controle a un domaine (1 chiffrement, 2 authentification,
  3 protection contre les attaques, 4 exposition, 5 surveillance), un poids
  et un etat : fort (tout le poids), a surveiller (la moitie), risque (rien)
  ou information (hors note). La note est le pourcentage obtenu ; un
  risque la limite a 89 (pas de verdict Bon), deux a 74, trois a 54. }

Const
  MaxSec = 20;
  SecOk = 0; SecWarn = 1; SecRisk = 2; SecInfo = 3;

Var
  SecN, SecScore, SecSel : LongInt;
  SecDom, SecW, SecSt : Array[0..MaxSec - 1] Of LongInt;
  SecTit : Array[0..MaxSec - 1] Of String[64];
  SecWhy : Array[0..MaxSec - 1] Of String[200];
  SecFix : Array[0..MaxSec - 1] Of String[100];
  SecPct : Array[1..5] Of LongInt;
  SecCnt : Array[0..3] Of LongInt;

Function SecDomName(D : LongInt) : String;
Begin
  Case D Of
    1 : SecDomName := 'Chiffrement';
    2 : SecDomName := 'Authentification';
    3 : SecDomName := 'Protection';
    4 : SecDomName := 'Exposition';
  Else
    SecDomName := 'Surveillance';
  End;
End;

Function SecStName(S : LongInt) : String;
Begin
  Case S Of
    SecOk : SecStName := 'Fort';
    SecWarn : SecStName := 'Attention';
    SecRisk : SecStName := 'Risque';
  Else
    SecStName := 'Information';
  End;
End;

Function SecVerdict(N : LongInt) : String;
Begin
  If N >= 90 Then SecVerdict := 'Bon'
  Else If N >= 75 Then SecVerdict := 'Correct'
  Else If N >= 55 Then SecVerdict := 'Moyen'
  Else SecVerdict := 'Insuffisant';
End;

{ 20000 -> 20 000 }
Function Mil(N : LongInt) : String;
Var S : String;
Begin
  S := IStr(N Mod 1000);
  If N >= 1000 Then
  Begin
    While Length(S) < 3 Do S := '0' + S;
    S := Mil(N Div 1000) + ' ' + S;
  End;
  Mil := S;
End;

Procedure SecAdd(Dom, W, St : LongInt; Tit, Why, Fix : String);
Begin
  If SecN >= MaxSec Then Exit;
  SecDom[SecN] := Dom; SecW[SecN] := W; SecSt[SecN] := St;
  SecTit[SecN] := Copy(Tit, 1, 64);
  SecWhy[SecN] := Copy(Why, 1, 200);
  SecFix[SecN] := Copy(Fix, 1, 100);
  Inc(SecN);
End;

{ noms essayes en premier par les robots qui balaient les ports SSH }
Function Guessable(Nm : String) : Boolean;
Begin
  Guessable := Pos(',' + UpStr(Nm) + ',', ',ADMIN,ADMINISTRATOR,ADMINISTRATEUR,ROOT,TEST,TESTER,USER,GUEST,' +
                   'UBUNTU,EC2-USER,OPC,ORACLE,PI,SUPPORT,DEMO,RDP,ADMIN1,USER1,REMOTE,') > 0;
End;

Function FileThere(Name : String) : Boolean;
Var B : TBuf;
Begin
  FileThere := ReadFileBuf(Name, B, 65536);
  BufFree(B);
End;

Procedure SecAnalyze(AutoKnown, AutoOn : Boolean);
Var K, Locked, T, E, D, St : LongInt; S, Nm : String;
    Tot, Got : Array[1..5] Of LongInt;
    HaveCert : Boolean;
Begin
  SecN := 0;
  { --- chiffrement --- }
  SecAdd(1, 3, SecOk, 'TLS 1.3 ou 1.2 seulement, AES-128-GCM et X25519',
    'Ni SSL, ni TLS 1.0 ou 1.1, ni RC4 ni CBC : TLS 1.3 (AES-128-GCM) ou TLS 1.2 (ECDHE-ECDSA-AES128-GCM-SHA256), ' +
    #130'change X25519 (confidentialit'#130' persistante).', 'Rien '#133' faire.');
  SecAdd(1, 3, SecOk, 'RDP jamais en clair : NLA (CredSSP) exig'#130'e',
    'La s'#130'curit'#130' RDP d''origine (RC4, sans authentification du serveur) et TLS sans NLA sont refus'#130'es : il faut ' +
    's''authentifier avant d''obtenir le moindre '#130'cran.', 'Rien '#133' faire ; laissez la NLA coch'#130'e dans le client.');
  HaveCert := CertOk Or FileThere(DataDir + '\RDPSRV.PEM');
  If HaveCert Then
  Begin
    If CertOk Then S := 'Empreinte SHA-1 : ' + CertSha1 + '.' Else S := 'Empreintes dans la fen'#136'tre du serveur.';
    SecAdd(1, 2, SecOk, 'Certificat ECDSA P-256 propre '#133' cet ordinateur',
      'Cr'#130#130' au premier d'#130'marrage (RDPSRV.PEM), jamais copi'#130' d''un autre serveur. ' + S,
      'Comparez l''empreinte montr'#130'e par le client '#133' celle de la fen'#136'tre.');
    SecAdd(1, 1, SecWarn, 'Certificat auto-sign'#130' : le client avertit',
      'Aucune autorit'#130' ne l''a sign'#130' : '#133' la 1re connexion le client demande de l''accepter ; accept'#130' sans v'#130'rifier, ' +
      'un interm'#130'diaire pourrait pr'#130'senter le sien.', 'V'#130'rifiez l''empreinte avant d''accepter, puis m'#130'morisez-la.');
  End
  Else
    SecAdd(1, 0, SecInfo, 'Certificat : cr'#130#130' au premier d'#130'marrage',
      'Il n''y a pas encore de certificat : il sera cr'#130#130' (ECDSA P-256) au premier d'#130'marrage du serveur.',
      'D'#130'marrez le serveur, puis notez ses empreintes.');
  { --- authentification --- }
  SecAdd(2, 3, SecOk, 'NTLMv2 seulement, MIC v'#130'rifi'#130', liaison au certificat',
    'Ni LM ni NTLMv1 ; le MIC et la liaison CredSSP '#133' la cl'#130' publique du certificat emp'#136'chent un interm'#130'diaire de ' +
    'relayer l''authentification.', 'Rien '#133' faire.');
  If NUsers = 0 Then
    SecAdd(2, 0, SecInfo, 'Aucun compte : aucune connexion possible',
      'Le serveur refuse tout le monde tant qu''aucun compte n''existe.', 'Utilisateurs -> Ajouter un utilisateur.')
  Else
  Begin
    SecAdd(2, 3, SecWarn, 'Mots de passe gard'#130's en hachage NT (MD4, sans sel)',
      'NTLM l''exige, comme la base SAM de Windows. Si RDPSRV.USR '#130'tait vol'#130', ce hachage suffirait pour se ' +
      'connecter (pass-the-hash) et se casse vite s''il est court.',
      'Prot'#130'gez C:\RDPSRV ; mots de passe de 12 caract'#138'res, uniques.');
    Nm := '';
    For K := 0 To NUsers - 1 Do If Guessable(UName[K]) Then Nm := UName[K];
    If Nm = '' Then
      SecAdd(2, 2, SecOk, 'Noms de comptes peu devinables',
        'Aucun compte ne porte un nom essay'#130' en premier par les robots (Administrator, admin, user, test...).',
        'Rien '#133' faire.')
    Else
      SecAdd(2, 2, SecWarn, 'Nom de compte courant : ' + Copy(Nm, 1, 24),
        'Les robots RDP essaient d''abord Administrator, admin, user, test... : avec ce nom, il ne leur reste qu'''#133' ' +
        'deviner le mot de passe.', 'Cr'#130'ez un compte au nom moins courant, puis supprimez ' + Copy(Nm, 1, 20) + '.');
  End;
  { --- protection contre les attaques --- }
  If (CfgMaxFail <= 5) And (CfgLockMin >= 5) Then St := SecOk
  Else If (CfgMaxFail <= 10) And (CfgLockMin >= 2) Then St := SecWarn
  Else St := SecRisk;
  SecAdd(3, 3, St, 'Verrouillage : ' + IStr(CfgMaxFail) + ' '#130'checs, ' + IStr(CfgLockMin) + ' min',
    'Une adresse qui '#130'choue ' + IStr(CfgMaxFail) + ' fois est refus'#130'e pendant ' + IStr(CfgLockMin) +
    ' min : une attaque par dictionnaire devient tr'#138's lente.', 'Param'#138'tres : 5 '#130'checs au plus, 5 minutes ou plus.');
  SecAdd(3, 2, SecOk, 'Un essai par connexion, 1 s d''attente apr'#138's un '#130'chec',
    'Chaque connexion n''a droit qu'''#133' une authentification NLA ; un '#130'chec co'#150'te une seconde et compte pour ' +
    'le verrouillage.', 'Rien '#133' faire.');
  SecAdd(3, 1, SecWarn, 'Une connexion '#133' la fois : 30 s pour s''authentifier',
    'Les connexions sont servies l''une apr'#138's l''autre : une connexion qui tra'#140'ne retarde les suivantes jusqu'''#133' ' +
    '30 secondes (d'#130'ni de service possible).', 'Pare-feu ou VPN : port ouvert '#133' vos adresses seules.');
  { --- exposition --- }
  If CfgPort = 3389 Then
    SecAdd(4, 2, SecWarn, 'Port 3389 : tr'#138's vis'#130' par les robots',
      'Le port RDP standard est balay'#130' sans cesse sur Internet (essais de mots de passe, failles connues des ' +
      'serveurs RDP) ; le verrouillage les freine, sans les arr'#136'ter.', 'Pare-feu, groupe de s'#130'curit'#130' AWS ou VPN : vos adresses seules.')
  Else
    SecAdd(4, 2, SecOk, 'Port non standard (' + IStr(CfgPort) + ') : moins de balayages',
      'Les robots visent surtout le port 3389 ; un autre port r'#130'duit le bruit, sans '#136'tre une protection en soi.',
      'Limitez aussi l''acc'#138's au port par un pare-feu.');
  If CfgIdleMin = 0 Then
    SecAdd(4, 2, SecWarn, 'Sessions jamais ferm'#130'es par inactivit'#130,
      'Une session oubli'#130'e reste ouverte sans limite : quiconque acc'#138'de au poste client commande le bureau d''OS/2.',
      'Param'#138'tres : inactivit'#130' de 30 minutes ou moins.')
  Else If CfgIdleMin > 60 Then
    SecAdd(4, 2, SecWarn, 'D'#130'connexion apr'#138's ' + IStr(CfgIdleMin) + ' min d''inactivit'#130,
      'Une session oubli'#130'e reste ouverte longtemps.', 'Param'#138'tres : inactivit'#130' de 30 minutes ou moins.')
  Else
    SecAdd(4, 2, SecOk, 'D'#130'connexion apr'#138's ' + IStr(CfgIdleMin) + ' min d''inactivit'#130,
      'Une session oubli'#130'e est ferm'#130'e rapidement.', 'Rien '#133' faire.');
  If CfgClip Then
    SecAdd(4, 0, SecInfo, 'Presse-papiers partag'#130' avec le client (texte)',
      'Un texte copi'#130' sur le poste client arrive dans OS2-Zero, et l''inverse ; imprimantes, ports et son ' +
      'ne sont pas reli'#130's.',
      'Param'#138'tres : d'#130'cochez Presse-papiers si les textes ne doivent pas sortir du poste.')
  Else If Not CfgDrives Then
    SecAdd(4, 2, SecOk, 'Canaux virtuels ignor'#130's : rien n''est partag'#130,
      'Presse-papiers, lecteurs, imprimantes et son du client ne sont pas reli'#130's '#133' OS/2-0 : pas de fichiers ' +
      'copi'#130's par la session.', 'Rien '#133' faire.');
  { fichiers copies par le presse-papiers (demande 402) }
  If CfgClip And CfgClipFiles Then
    SecAdd(4, 0, SecInfo, 'Fichiers copi'#130's par le presse-papiers',
      'Des fichiers copi'#130's chez le client sont re'#135'us (' + DataDir + '\RECU) quand on colle dans ' +
      'l''Explorateur ; ceux copi'#130's dans OS2-Zero peuvent '#136'tre coll'#130's chez le client.',
      'Param'#138'tres : d'#130'cochez Fichiers copi'#130's si aucun fichier ne doit passer.');
  { lecteurs du client (demande 392) }
  If CfgDrives And CfgDrvRO Then
    SecAdd(4, 1, SecOk, 'Lecteurs du client partag'#130's en lecture seule',
      'Les lecteurs que le client choisit de partager deviennent des unit'#130's (' + Chr(65 + CfgDrvLet) + ': et suivantes) ' +
      'le temps de la session ; rien n''y est '#130'crit ni supprim'#130'. Les disques d''OS2-Zero ne sont jamais montr'#130's.',
      'Rien '#133' faire.')
  Else If CfgDrives Then
    SecAdd(4, 0, SecInfo, 'Lecteurs du client partag'#130's (lecture et '#130'criture)',
      'Un lecteur partag'#130' par le client (case Lecteurs, /drive:) devient une unit'#130' (' + Chr(65 + CfgDrvLet) +
      ': et suivantes) : OS2-Zero peut y lire, '#130'crire et supprimer. Les disques d''OS2-Zero ne sont jamais montr'#130's.',
      'Param'#138'tres : cochez Lecture seule, ou d'#130'cochez Lecteurs du client.')
  Else If CfgClip And CfgClipFiles Then
    SecAdd(4, 1, SecOk, 'Lecteurs du client non partag'#130's',
      'Les lecteurs, imprimantes, ports et cartes '#133' puce du client sont refus'#130's : seuls les fichiers copi'#130's ' +
      'par le presse-papiers passent.', 'Rien '#133' faire.')
  Else If CfgClip Then
    SecAdd(4, 1, SecOk, 'Lecteurs du client non partag'#130's',
      'Les lecteurs, imprimantes, ports et cartes '#133' puce du client sont refus'#130's : aucun fichier ne passe par ' +
      'la session.', 'Rien '#133' faire.');
  If SrvRun Then S := 'Serveur en marche (port ' + IStr(SrvPort) + ')' Else S := 'Serveur arr'#136't'#130;
  If AutoKnown Then
    If AutoOn Then S := S + ', d'#130'marre avec OS/2' Else S := S + ', d'#130'marrage manuel';
  SecAdd(4, 0, SecInfo, S,
    'Une session donne tout le bureau d''OS/2-0 avec tous les droits. Avec la ligne RUN= de CONFIG.SYS, le serveur ' +
    #130'coute d'#138's le d'#130'marrage.', 'Ne cr'#130'ez des comptes que pour des personnes de confiance.');
  { --- surveillance --- }
  If CfgLog Then
    SecAdd(5, 2, SecOk, 'Journal RDPSRV.LOG activ'#130,
      'Connexions, '#130'checs, verrouillages et fins de session sont enregistr'#130's avec la date et l''adresse.',
      'Consultez-le r'#130'guli'#138'rement (Options -> Afficher le journal).')
  Else
    SecAdd(5, 2, SecRisk, 'Journal d'#130'sactiv'#130' : aucune trace',
      'Sans journal, une intrusion ou une attaque passe inaper'#135'ue.', 'Param'#138'tres : cochez Journal.');
  Locked := 0;
  For K := 0 To MaxIpTrack - 1 Do
    If (FailN[K] >= CfgMaxFail) And (PTicks - FailT[K] < CfgLockMin * 60000) Then Inc(Locked);
  If Locked > 0 Then
    SecAdd(5, 2, SecWarn, IStr(Locked) + ' adresse(s) verrouill'#130'e(s) en ce moment',
      'Des essais r'#130'p'#130't'#130's viennent d'''#136'tre bloqu'#130's : quelqu''un tente probablement d''entrer.',
      'Voyez le journal ; fermez le port '#133' ces adresses (pare-feu).')
  Else If StatFail >= 10 Then
    SecAdd(5, 2, SecWarn, IStr(StatFail) + ' authentifications refus'#130'es',
      'Depuis le d'#130'marrage du programme, de nombreux essais ont '#130'chou'#130' : le serveur est probablement vis'#130'.',
      'Voyez le journal ; fermez le port 3389 '#133' Internet.')
  Else If StatFail > 0 Then
    SecAdd(5, 2, SecOk, IStr(StatFail) + ' '#130'chec(s) d''authentification, aucun verrouillage',
      'Quelques '#130'checs depuis le d'#130'marrage du programme (erreur de frappe ou essai isol'#130').', 'Voyez le journal.')
  Else
    SecAdd(5, 2, SecOk, 'Aucun '#130'chec d''authentification',
      'Personne n''a essay'#130' de mauvais mot de passe depuis le d'#130'marrage du programme.', 'Rien '#133' faire.');
  { --- note --- }
  For D := 1 To 5 Do
  Begin
    Tot[D] := 0; Got[D] := 0;
  End;
  For K := 0 To 3 Do SecCnt[K] := 0;
  For K := 0 To SecN - 1 Do
  Begin
    Inc(SecCnt[SecSt[K]]);
    If SecSt[K] <> SecInfo Then
    Begin
      D := SecDom[K];
      Tot[D] := Tot[D] + 2 * SecW[K];
      If SecSt[K] = SecOk Then Got[D] := Got[D] + 2 * SecW[K]
      Else If SecSt[K] = SecWarn Then Got[D] := Got[D] + SecW[K];
    End;
  End;
  T := 0; E := 0;
  For D := 1 To 5 Do
  Begin
    If Tot[D] > 0 Then SecPct[D] := Got[D] * 100 Div Tot[D] Else SecPct[D] := -1;
    T := T + Tot[D]; E := E + Got[D];
  End;
  If T > 0 Then SecScore := E * 100 Div T Else SecScore := 0;
  { un risque interdit le verdict Bon, deux Correct, trois ou plus Moyen }
  If (SecCnt[SecRisk] >= 3) And (SecScore > 54) Then SecScore := 54
  Else If (SecCnt[SecRisk] = 2) And (SecScore > 74) Then SecScore := 74
  Else If (SecCnt[SecRisk] = 1) And (SecScore > 89) Then SecScore := 89;
  SecSel := -1;
End;

Function SecTag(S : LongInt) : String;
Begin
  Case S Of
    SecOk : SecTag := '[ OK ]';
    SecWarn : SecTag := '[ !! ]';
    SecRisk : SecTag := '[RISQ]';
  Else
    SecTag := '[info]';
  End;
End;

{ rapport en texte (SECURITE.TXT, SSHSRV /AUDIT) }
Procedure SecReport(Var B : TBuf);
Var K, D, J : LongInt; S : String;
Begin
  BufInit(B);
  BufAdd(B, 'Analyse de la s'#130'curit'#130' du Serveur Bureau '#133' distance d''OS/2-0' + Crlf);
  BufAdd(B, '============================================================' + Crlf);
  BufAdd(B, 'Date : ' + NowStr + '   port : ' + IStr(CfgPort) + '   comptes : ' + IStr(NUsers) + Crlf + Crlf);
  BufAdd(B, 'Note globale : ' + IStr(SecScore) + ' / 100 (' + SecVerdict(SecScore) + ')' + Crlf);
  BufAdd(B, IStr(SecCnt[SecOk]) + ' point(s) fort(s), ' + IStr(SecCnt[SecWarn]) + ' '#133' surveiller, ' +
         IStr(SecCnt[SecRisk]) + ' risque(s), ' + IStr(SecCnt[SecInfo]) + ' information(s)' + Crlf + Crlf);
  BufAdd(B, 'Par domaine :' + Crlf);
  For D := 1 To 5 Do
  Begin
    S := '  ' + SecDomName(D);
    While Length(S) < 22 Do S := S + ' ';
    If SecPct[D] >= 0 Then
    Begin
      S := S + '[';
      For J := 0 To 19 Do If J * 5 < SecPct[D] Then S := S + '#' Else S := S + '.';
      S := S + '] ' + IStr(SecPct[D]) + ' %';
    End
    Else S := S + '-';
    BufAdd(B, S + Crlf);
  End;
  BufAdd(B, Crlf + 'Points de contr'#147'le :' + Crlf);
  For K := 0 To SecN - 1 Do
  Begin
    BufAdd(B, Crlf + SecTag(SecSt[K]) + ' ' + SecTit[K] + ' (' + SecDomName(SecDom[K]) + ')' + Crlf);
    BufAdd(B, '       ' + SecWhy[K] + Crlf);
    BufAdd(B, '       Recommandation : ' + SecFix[K] + Crlf);
  End;
  BufAdd(B, Crlf + 'L'#130'gende : [ OK ] point fort, [ !! ] '#133' surveiller, [RISQ] risque, [info] information.' + Crlf);
End;

{ accents de la page 850 -> ASCII (sortie sous Linux) }
Function Plain850(C : LongInt) : LongInt;
Begin
  Case C Of
    130, 136, 137, 138 : Plain850 := Ord('e');
    131, 132, 133, 134 : Plain850 := Ord('a');
    135 : Plain850 := Ord('c');
    139, 140, 141 : Plain850 := Ord('i');
    147, 148, 149 : Plain850 := Ord('o');
    150, 151 : Plain850 := Ord('u');
    144 : Plain850 := Ord('E');
    183 : Plain850 := Ord('A');
    128 : Plain850 := Ord('C');
    174 : Plain850 := Ord('"');
    175 : Plain850 := Ord('"');
  Else
    Plain850 := C;
  End;
End;

Procedure SecPrint;
Var B : TBuf; K, C : LongInt;
Begin
  SecAnalyze(False, False);
  SecReport(B);
  For K := 0 To B.Len - 1 Do
  Begin
    C := B.P^[K];
    {$IFNDEF OS2PC}
    C := Plain850(C);
    If C <> 13 Then Write(Chr(C));
    {$ELSE}
    Write(Chr(C));
    {$ENDIF}
  End;
  BufFree(B);
End;

Procedure Usage;
Begin
  WriteLn('RDPSRV ', AppVer, ' - Serveur Bureau a distance d''OS/2-0 (RDP, TLS + NLA)');
  WriteLn;
  WriteLn('  RDPSRV                 fenetre du serveur');
  WriteLn('  RDPSRV /START          serveur demarre tout de suite (CONFIG.SYS : RUN=)');
  WriteLn('  RDPSRV /PORT:n         port d''ecoute (defaut 3389)');
  WriteLn('  RDPSRV /MIN            fenetre reduite (avec /START)');
  WriteLn('  RDPSRV /ADDUSER:nom /PASSWORD:motdepasse   creer ou changer un compte');
  WriteLn('  RDPSRV /DELUSER:nom    supprimer un compte');
  WriteLn('  (nom avec espaces entre guillemets : /ADDUSER:"Jean Tremblay")');
  WriteLn('  RDPSRV /SELFTEST       essais des algorithmes');
  WriteLn('  RDPSRV /AUDIT          analyse de la securite (note, points forts et risques)');
  WriteLn('  RDPSRV /?              cette aide');
  WriteLn;
  WriteLn('Toujours chiffre (TLS 1.2 ou 1.3) et authentifie (NLA : CredSSP, NTLMv2).');
  WriteLn('Mot de passe : 8 caracteres au moins, lettres et chiffres.');
  WriteLn('Presse-papiers (texte) et lecteurs du client partages : les lecteurs coches');
  WriteLn('dans le client deviennent les unites R:, S:... (RDPSRV.CFG : Drives=,');
  WriteLn('DrivesReadOnly=, DriveLetter=).');
End;

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptPort : LongInt;

{ valeur d'un parametre /XXX:valeur ; entre guillemets elle peut
  contenir des espaces : /ADDUSER:"Jean Tremblay" ou "/ADDUSER:Jean Tremblay"
  (les morceaux suivants de la ligne sont alors recolles) }
Function ArgVal(A : String; P : LongInt; Var K : LongInt) : String;
Var V : String;
Begin
  V := Copy(A, P, 255);
  If (V <> '') And (V[1] = '"') Then
  Begin
    Delete(V, 1, 1);
    While ((V = '') Or (V[Length(V)] <> '"')) And (K < ParamCount) Do
    Begin
      Inc(K);
      V := V + ' ' + ParamStr(K);
    End;
    If (V <> '') And (V[Length(V)] = '"') Then Delete(V, Length(V), 1);
  End;
  ArgVal := V;
End;

Procedure ParseArgs;
Var K : LongInt; A, U, Nm, Pw : String; Act : LongInt;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0;
  Act := 0; Nm := ''; Pw := '';
  K := 0;
  While K < ParamCount Do
  Begin
    Inc(K);
    A := ParamStr(K);
    If (Length(A) >= 2) And (A[1] = '"') And (A[Length(A)] = '"') Then A := Copy(A, 2, Length(A) - 2);
    U := UpStr(A);
    If (U = '/?') Or (U = '-?') Or (U = '/H') Or (U = '/HELP') Or (U = '--HELP') Then
    Begin
      Usage;
      OptQuit := True;
      Exit;
    End
    Else If U = '/START' Then OptStart := True
    Else If U = '/MIN' Then OptMin := True
    Else If Copy(U, 1, 6) = '/PORT:' Then
    Begin
      OptPort := SVal(Copy(A, 7, 10), 0);
      If (OptPort < 1) Or (OptPort > 65535) Then
      Begin
        WriteLn('RDPSRV : port invalide (', Copy(A, 7, 10), ').');
        OptQuit := True;
        Exit;
      End;
    End
    Else If Copy(U, 1, 9) = '/ADDUSER:' Then
    Begin
      Act := 1; Nm := ArgVal(A, 10, K);
    End
    Else If Copy(U, 1, 9) = '/DELUSER:' Then
    Begin
      Act := 2; Nm := ArgVal(A, 10, K);
    End
    Else If Copy(U, 1, 10) = '/PASSWORD:' Then Pw := ArgVal(A, 11, K)
    Else If U = '/AUDIT' Then
    Begin
      SecPrint;
      OptQuit := True;
      Exit;
    End
    Else If U = '/SELFTEST' Then
    Begin
      SelfTest;
      OptQuit := True;
      Exit;
    End
    Else
    Begin
      WriteLn('RDPSRV : parametre inconnu ', A, ' (RDPSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  If Act = 1 Then
  Begin
    A := UserSet(Nm, Pw);
    FillChar(Pw, SizeOf(Pw), 0);
    If A = '' Then WriteLn('RDPSRV : compte ', Nm, ' enregistre.') Else WriteLn('RDPSRV : ', A);
    OptQuit := True;
  End
  Else If Act = 2 Then
  Begin
    If UserDel(Nm) Then WriteLn('RDPSRV : compte ', Nm, ' supprime.')
    Else WriteLn('RDPSRV : compte ', Nm, ' introuvable.');
    OptQuit := True;
  End;
End;

Procedure CoreInit;
Begin
  AesInitTables;
  Sha256(Nil, 0, TEmptyHash);
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  BufInit(CertDer);
  TStop := Nil; TSock := -1; SrvListen := -1;
  PickDir;
  CfgLoad;
  UsersLoad;
End;
{$IFDEF OS2PC}
{ ==================================================================== }
{ Fenetre du serveur (Presentation Manager)                             }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MINIMIZE = $400;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40; ES_UNREADABLE = $80;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_QUERYITEMTEXT = $0168;
  LM_DELETEALL = $016E;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22;
  { commandes }
  cmQuit = 100; cmStart = 110; cmStop = 111; cmKick = 112; cmSettings = 113; cmSecurity = 114; cmArch = 115;
  cmUsers = 120; cmAddUser = 121; cmAuto = 130; cmLog = 131; cmHelp = 140; cmAbout = 141;
  idOk = 200; idCancel = 201; idAdd = 202; idPw = 203; idDel = 204; idList = 205;
  idE0 = 210; idChk0 = 230; idSecWhy = 250; idSecSave = 251; idSecCfg = 252;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrNavy = $000080; ClrWhite = $FFFFFF; ClrDark = $404040; ClrGreen = $008000;
  ClrRed = $C00000;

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
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Ms : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindow(H, Cmd : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, MainFr, MainCl, MenuH, DlgFr, DlgCl, DlgKind, DlgH : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  TxtBuf : Array[0..299] Of Byte;
  PaintH : LongInt;
  SrvTid : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  NDlgCtl : LongInt;
  DlgUser : String[20];

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function GetZ(A : LongInt) : String;
Var S : String; P : PBytes; K : LongInt;
Begin
  S := ''; K := 0;
  P := Pointer(A);
  While (P^[K] <> 0) And (K < 255) Do
  Begin
    S := S + Chr(P^[K]);
    Inc(K);
  End;
  GetZ := S;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Var Ow : LongInt;
Begin
  Ow := MainFr;
  If DlgFr <> 0 Then Ow := DlgFr;
  Ask := WinMessageBox(HWND_DESKTOP, Ow, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ --- dessin --- }

Procedure Bar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - Y2;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2 - 1; P[1] := PaintH - Y1 - 1;
  Dummy := GpiBox(Hps, 3, LongInt(@P), 0, 0);
End;

Procedure Txt(Hps, X, Y : LongInt; S : String; Fg : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, Fg);
  P[0] := X; P[1] := PaintH - Y - 13;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), Length(S), LongInt(@TxtBuf));
End;

{ cadre en relief grave (groupe) }
Procedure Groove(Hps, X1, Y1, X2, Y2 : LongInt; Title : String);
Begin
  Bar(Hps, X1, Y1, X2, Y1 + 1, $808080); Bar(Hps, X1, Y1 + 1, X2, Y1 + 2, ClrWhite);
  Bar(Hps, X1, Y2 - 2, X2, Y2 - 1, $808080); Bar(Hps, X1, Y2 - 1, X2, Y2, ClrWhite);
  Bar(Hps, X1, Y1, X1 + 1, Y2, $808080); Bar(Hps, X1 + 1, Y1, X1 + 2, Y2, ClrWhite);
  Bar(Hps, X2 - 2, Y1, X2 - 1, Y2, $808080); Bar(Hps, X2 - 1, Y1, X2, Y2, ClrWhite);
  If Title <> '' Then
  Begin
    Bar(Hps, X1 + 8, Y1 - 7, X1 + 16 + Length(Title) * 8, Y1 + 8, ClrFace);
    Txt(Hps, X1 + 12, Y1 - 7, Title, ClrNavy);
  End;
End;

Function Ago(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  If S >= 3600 Then Ago := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60) + ' min'
  Else Ago := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s';
End;

Function AutoStartOn : Boolean; Forward;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W, NL : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Serveur Bureau '#133' distance d''OS/2-0 (RDP)', ClrWhite);
  { etat }
  Groove(Hps, 8, 48, W - 8, 156, 'Serveur');
  If SrvRun Then
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrGreen);
    S := 'En marche sur le port ' + IStr(SrvPort);
    If SessOn Then S := S + ' - session ouverte' Else S := S + ' - en attente d''un client';
  End
  Else
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrRed);
    S := 'Arr'#136't'#130;
    If SrvMsg <> '' Then S := S + ' : ' + SrvMsg;
  End;
  Txt(Hps, 40, 62, S, 0);
  Txt(Hps, 20, 82, 'S'#130'curit'#130' : TLS 1.3 ou 1.2 (AES-128-GCM, X25519) + NLA (CredSSP, NTLMv2) exig'#130's', 0);
  If CertOk Then
  Begin
    Txt(Hps, 20, 100, 'Certificat SHA-1 : ' + CertSha1, ClrDark);
    Txt(Hps, 20, 118, 'SHA-256 : ' + Copy(CertSha256, 1, 64), ClrDark);
  End
  Else Txt(Hps, 20, 100, 'Certificat : cr'#130#130' au premier d'#130'marrage du serveur', ClrDark);
  S := 'Comptes : ' + IStr(NUsers);
  If NUsers = 0 Then S := S + ' (Utilisateurs -> Ajouter : aucune connexion possible sans compte)';
  If AutoStartOn Then S := S + '   D'#130'marrage avec OS/2 : oui' Else S := S + '   D'#130'marrage avec OS/2 : non';
  Txt(Hps, 20, 136, S, 0);
  { session }
  Groove(Hps, 8, 170, W - 8, 260, 'Session');
  If SessOn Then
  Begin
    Txt(Hps, 20, 186, SessUser + ' depuis ' + IpStr(SessIp) + ' (' + SessClient + ') - ' + SessTls, 0);
    Txt(Hps, 20, 204, 'Dur'#130'e : ' + Ago(PTicks - SessT0) + '   envoy'#130's : ' + IStr(SessOut Div 1024) +
        ' Ko   re'#135'us : ' + IStr(SessIn Div 1024) + ' Ko   images : ' + IStr(SessFrames), 0);
    If PtrCli Then
      Txt(Hps, 20, 222, 'Ecran : ' + IStr(ScrW) + ' x ' + IStr(ScrH) + ', 16 bits (RLE), pointeur dessin'#130' par le client', ClrDark)
    Else
      Txt(Hps, 20, 222, 'Ecran : ' + IStr(ScrW) + ' x ' + IStr(ScrH) + ', 16 bits (RLE)', ClrDark);
    { lecteurs du client (demande 392) }
    S := DrLetters;
    If S = '' Then
    Begin
      If DrChan <> 0 Then S := 'aucun lecteur annonc'#130
      Else If Not CfgDrives Then S := 'partage d'#130'sactiv'#130' (Serveur -> Param'#138'tres)'
      Else S := 'non demand'#130's par le client';
    End
    Else S := S + '   lus : ' + IStr(DrRdFiles) + '   '#130'crits : ' + IStr(DrWrFiles);
    Txt(Hps, 20, 240, Copy('Lecteurs : ' + S, 1, (W - 40) Div 8), ClrDark);
  End
  Else Txt(Hps, 20, 186, 'Aucune session.', ClrDark);
  { compteurs et journal }
  Groove(Hps, 8, 274, W - 8, PaintH - 8, 'Journal');
  Txt(Hps, 20, 290, 'Connexions : ' + IStr(StatConn) + '   authentifications refus'#130'es : ' + IStr(StatFail) +
      '   autres refus : ' + IStr(StatRefused), 0);
  Y := 310;
  { les lignes les plus recentes qui tiennent dans le cadre }
  NL := MaxI(1, MinI(12, (PaintH - 12 - Y) Div 16));
  For K := MaxI(0, LogSeq - NL) To LogSeq - 1 Do
  Begin
    If Y + 16 > PaintH - 12 Then Break;
    Txt(Hps, 20, Y, Copy(LogRing[K And 15], 1, (W - 40) Div 8), ClrDark);
    Y := Y + 16;
  End;
  Dummy := WinEndPaint(Hps);
End;

{ --- menus (gabarit de PM) --- }

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0;
End;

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

Function MDone(Frame : LongInt) : LongInt;
Begin
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MDone := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuState;
Var A : LongInt;
Begin
  If MenuH = 0 Then Exit;
  If SrvRun Then A := MIA_DISABLED Else A := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, cmStart Or $10000, MIA_DISABLED Or (A Shl 16));
  If SrvRun Then A := 0 Else A := MIA_DISABLED;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, cmStop Or $10000, MIA_DISABLED Or (A Shl 16));
  If SessOn Then A := 0 Else A := MIA_DISABLED;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, cmKick Or $10000, MIA_DISABLED Or (A Shl 16));
  If AutoStartOn Then A := MIA_CHECKED Else A := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, cmAuto Or $10000, MIA_CHECKED Or (A Shl 16));
End;

{ --- CONFIG.SYS : RUN=...RDPSRV.EXE /START --- }

Function CfgSysPath : String;
Var S : String;
Begin
  S := PEnv('OS2_BOOTDRIVE');
  If S = '' Then S := 'C:';
  CfgSysPath := Copy(S, 1, 2) + '\CONFIG.SYS';
End;

Function MyExe : String;
Var S : String;
Begin
  S := ParamStr(0);
  If S = '' Then S := 'C:\RDPSRV.EXE';
  MyExe := UpStr(S);
End;

Function AutoStartOn : Boolean;
Var B : TBuf; K : LongInt; L : String; On_ : Boolean;
Begin
  On_ := False;
  If ReadFileBuf(CfgSysPath, B, 262144) Then
  Begin
    L := '';
    For K := 0 To B.Len Do
      If (K = B.Len) Or (B.P^[K] = 10) Or (B.P^[K] = 13) Then
      Begin
        L := UpStr(Trim(L));
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('RDPSRV', L) > 0) Then On_ := True;
        L := '';
      End
      Else If Length(L) < 250 Then L := L + Chr(B.P^[K]);
  End;
  BufFree(B);
  AutoStartOn := On_;
End;

Function SetAutoStart(On_ : Boolean) : Boolean;
Var B, O : TBuf; K : LongInt; L, U : String; Done : Boolean;
Begin
  SetAutoStart := False;
  If Not ReadFileBuf(CfgSysPath, B, 262144) Then Exit;
  BufInit(O);
  L := ''; Done := False;
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      If (Length(L) > 0) And (L[Length(L)] = #13) Then Delete(L, Length(L), 1);
      U := UpStr(Trim(L));
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('RDPSRV', U) > 0) Then
      Begin
        If On_ And Not Done Then
        Begin
          BufAdd(O, 'RUN=' + MyExe + ' /START /MIN' + Crlf);
          Done := True;
        End;
      End
      Else If (K < B.Len) Or (L <> '') Then BufAdd(O, L + Crlf);
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(B.P^[K]);
  If On_ And Not Done Then BufAdd(O, 'RUN=' + MyExe + ' /START /MIN' + Crlf);
  SetAutoStart := WriteFileBuf(CfgSysPath, O.P, O.Len);
  BufFree(B); BufFree(O);
End;

{ --- serveur : tache --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  ServerLoop;
  Dummy := WinPostMsg(MainCl, WM_TIMER, 1, 0);
End;

Procedure StartServer;
Begin
  If SrvRun Then Exit;
  SrvStop := False;
  SrvMsg := '';
  SrvRun := True;
  If DosCreateThread(LongInt(@SrvTid), LongInt(@SrvThread), 0, 0, 262144) <> 0 Then
  Begin
    SrvRun := False;
    SrvMsg := 'impossible de cr'#130'er la t'#131'che du serveur';
  End;
  PSleep(100);
End;

Procedure StopServer;
Var T : LongInt;
Begin
  If Not SrvRun Then Exit;
  SrvStop := True;
  T := PTicks;
  While SrvRun And (PTicks - T < 5000) Do PSleep(50);
End;

{ --- boites (fenetres de dialogue faites a la main) --- }

Function Ctl(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - YTop - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (NDlgCtl < 32) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
  Begin
    DlgCtl[NDlgCtl] := C;
    Inc(NDlgCtl);
  End;
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 64, 0);
  Ctl := C;
End;

Procedure GrayBg(C : LongInt);
Var V : LongInt;
Begin
  V := 15;
  Dummy := WinSetPresParam(C, 4, 4, LongInt(@V));
End;

Procedure Lbl(T : String; X, Y, W : LongInt);
Begin
  GrayBg(Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Function CtlText(Id : LongInt) : String;
Var H : LongInt;
Begin
  H := WinWindowFromID(DlgCl, Id);
  FillChar(TxtBuf, SizeOf(TxtBuf), 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
  FillChar(TxtBuf, SizeOf(TxtBuf), 0);
End;

Procedure SetCtl(Id : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(WinWindowFromID(DlgCl, Id), Z(S));
End;

Function Checked(Id : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(WinWindowFromID(DlgCl, Id), BM_QUERYCHECK, 0, 0) = 1;
End;

Procedure DlgOpen(Kind : LongInt; Title : String; W, H : LongInt);
Var Fl, CX, CY : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If DlgFr <> 0 Then Exit;
  DlgKind := Kind; NDlgCtl := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('RdpSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  If DlgFr = 0 Then Exit;
  DlgH := H;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinEnableWindow(MainFr, 0);
End;

Procedure DlgClose;
Begin
  If DlgFr = 0 Then Exit;
  Dummy := WinEnableWindow(MainFr, 1);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; NDlgCtl := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MainFr);
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Procedure Buttons(Y : LongInt);
Begin
  Dummy := Ctl(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, Y, 90, 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 110, Y, 90, 26, idCancel);
End;

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt; Fl : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or Fl, X, Y, W, 22, Id);
End;

Function CheckBox(Id : LongInt; S : String; On_ : Boolean; X, Y : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, S, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, Length(S) * 8 + 28, 22, Id);
  GrayBg(C);
  If On_ Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  CheckBox := C;
End;

{ 1 : parametres }
Procedure OpenSettings;
Begin
  DlgOpen(1, 'Param'#138'tres du serveur', 560, 440);
  Lbl('Port d'''#130'coute (TCP) :', 12, 14, 340);
  Dummy := Entry(idE0, IStr(CfgPort), 360, 14, 90, 0);
  Lbl('D'#130'connexion apr'#138's inactivit'#130' (min, 0 : jamais) :', 12, 44, 340);
  Dummy := Entry(idE0 + 1, IStr(CfgIdleMin), 360, 44, 90, 0);
  Lbl(#144'checs avant verrouillage d''une adresse :', 12, 74, 340);
  Dummy := Entry(idE0 + 2, IStr(CfgMaxFail), 360, 74, 90, 0);
  Lbl('Dur'#130'e du verrouillage (min) :', 12, 104, 340);
  Dummy := Entry(idE0 + 3, IStr(CfgLockMin), 360, 104, 90, 0);
  Lbl('Examen de l'''#130'cran (ms entre deux) :', 12, 134, 340);
  Dummy := Entry(idE0 + 4, IStr(CfgScanMs), 360, 134, 90, 0);
  Dummy := CheckBox(idChk0, 'Journal des connexions (RDPSRV.LOG)', CfgLog, 12, 170);
  Dummy := CheckBox(idChk0 + 1, 'D'#130'marrer le serveur avec OS/2 (CONFIG.SYS)', AutoStartOn, 12, 198);
  Dummy := CheckBox(idChk0 + 2, 'Pointeur dessin'#130' par le client (souris fluide)', CfgPtrCli, 12, 226);
  Dummy := CheckBox(idChk0 + 3, 'Presse-papiers partag'#130' avec le client (texte)', CfgClip, 12, 254);
  { fichiers copies par le presse-papiers (demande 402) }
  Dummy := CheckBox(idChk0 + 6, 'Fichiers copi'#130's par le presse-papiers (Copier / Coller)', CfgClipFiles, 36, 282);
  { lecteurs du client (demande 392) }
  Dummy := CheckBox(idChk0 + 4, 'Lecteurs du client partag'#130's (unit'#130's de disque)', CfgDrives, 12, 310);
  Lbl('D'#130'but :', 420, 310, 60);
  Dummy := Entry(idE0 + 5, Chr(65 + CfgDrvLet) + ':', 484, 310, 40, 0);
  Dummy := CheckBox(idChk0 + 5, 'Lecteurs en lecture seule (rien n'''#130'crit chez le client)', CfgDrvRO, 36, 338);
  Lbl('TLS et NLA sont toujours exig'#130's (pas de RDP en clair).', 12, 366, 540);
  Buttons(402);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var P, I, F, L, Sc : LongInt; WasRun, Auto : Boolean; Lt : String;
Begin
  Lt := UpStr(Trim(CtlText(idE0 + 5)));
  If (Lt = '') Or (Lt[1] < 'D') Or (Lt[1] > 'Z') Or ((Length(Lt) > 1) And (Lt <> Lt[1] + ':')) Then
  Begin
    Dummy := Ask('Premi'#138're lettre des lecteurs du client : une lettre de D: '#133' Z:.', 'Param'#138'tres',
                 MB_OK Or MB_ICONERROR);
    Exit;
  End;
  P := SVal(CtlText(idE0), -1); I := SVal(CtlText(idE0 + 1), -1); F := SVal(CtlText(idE0 + 2), -1);
  L := SVal(CtlText(idE0 + 3), -1); Sc := SVal(CtlText(idE0 + 4), -1);
  If (P < 1) Or (P > 65535) Then
  Begin
    Dummy := Ask('Le port doit '#136'tre entre 1 et 65535.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (I < 0) Or (I > 1440) Or (F < 1) Or (F > 100) Or (L < 1) Or (L > 1440) Or (Sc < 30) Or (Sc > 2000) Then
  Begin
    Dummy := Ask('Valeurs permises : inactivit'#130' 0 '#133' 1440 min, '#130'checs 1 '#133' 100, verrouillage 1 '#133' 1440 min, ' +
                 'examen 30 '#133' 2000 ms.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  WasRun := SrvRun And (P <> SrvPort);
  CfgPort := P; CfgIdleMin := I; CfgMaxFail := F; CfgLockMin := L; CfgScanMs := Sc;
  CfgLog := Checked(idChk0);
  Auto := Checked(idChk0 + 1);
  CfgPtrCli := Checked(idChk0 + 2);
  CfgClip := Checked(idChk0 + 3);
  CfgClipFiles := Checked(idChk0 + 6);
  CfgDrives := Checked(idChk0 + 4);
  CfgDrvRO := Checked(idChk0 + 5);
  CfgDrvLet := Ord(Lt[1]) - 65;
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\RDPSRV.CFG.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
  If Auto <> AutoStartOn Then
    If Not SetAutoStart(Auto) Then
      Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
  DlgClose;
  If WasRun Then
  Begin
    StopServer;
    SrvPort := CfgPort;
    StartServer;
  End
  Else If Not SrvRun Then SrvPort := CfgPort;
  MenuState;
End;

{ 2 : utilisateurs }
Procedure FillUsers;
Var K, H : LongInt;
Begin
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To NUsers - 1 Do Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(UName[K]));
  If NUsers > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenUsers;
Begin
  DlgOpen(2, 'Utilisateurs du Bureau '#133' distance', 440, 260);
  Lbl('Comptes autoris'#130's '#133' se connecter :', 12, 10, 300);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 250, 170, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 274, 36, 150, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Mot de passe...', BS_PUSHBUTTON Or WS_TABSTOP, 274, 68, 150, 26, idPw);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 274, 100, 150, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 274, 180, 150, 26, idCancel);
  Lbl('Hachage NT seulement (pas de mot de passe en clair).', 12, 222, 420);
  FillUsers;
End;

Function SelUser : String;
Var H, I : LongInt;
Begin
  SelUser := '';
  H := WinWindowFromID(DlgCl, idList);
  I := WinSendMsg(H, LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I < NUsers) Then SelUser := UName[I];
End;

{ 3 : compte (ajout ou nouveau mot de passe) }
Procedure OpenAccount(Nm : String);
Begin
  DlgUser := Nm;
  If Nm = '' Then DlgOpen(3, 'Ajouter un utilisateur', 400, 190)
  Else DlgOpen(3, 'Mot de passe de ' + Nm, 400, 190);
  Lbl('Nom d''utilisateur :', 12, 14, 160);
  If Nm = '' Then Dummy := Entry(idE0, '', 180, 14, 200, 0) Else Dummy := Entry(idE0, Nm, 180, 14, 200, ES_READONLY);
  Lbl('Mot de passe :', 12, 46, 160);
  Dummy := Entry(idE0 + 1, '', 180, 46, 200, ES_UNREADABLE);
  Lbl('Confirmation :', 12, 78, 160);
  Dummy := Entry(idE0 + 2, '', 180, 78, 200, ES_UNREADABLE);
  Lbl('8 caract'#138'res au moins, lettres et chiffres.', 12, 110, 380);
  Buttons(150);
  If Nm = '' Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0))
  Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 1));
End;

Procedure AccountOk;
Var Nm, P1, P2, R : String;
Begin
  Nm := Trim(CtlText(idE0)); P1 := CtlText(idE0 + 1); P2 := CtlText(idE0 + 2);
  If P1 <> P2 Then
  Begin
    FillChar(P1, SizeOf(P1), 0); FillChar(P2, SizeOf(P2), 0);
    Dummy := Ask('La confirmation ne correspond pas au mot de passe.', 'Compte', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (DlgUser = '') And (UserFind(Nm) >= 0) Then
  Begin
    Dummy := Ask('Le compte ' + Nm + ' existe d'#130'j'#133' (Mot de passe... pour le changer).', 'Compte',
                 MB_OK Or MB_ICONERROR);
    Exit;
  End;
  R := UserSet(Nm, P1);
  FillChar(P1, SizeOf(P1), 0); FillChar(P2, SizeOf(P2), 0);
  If R <> '' Then
  Begin
    Dummy := Ask(R, 'Compte', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  SetCtl(idE0 + 1, ''); SetCtl(idE0 + 2, '');
  DlgClose;
  OpenUsers;
End;

{ Tab, Maj+Tab, Entree, Echap dans les boites }
{ 7 : analyse de la securite }
Const
  SecRow0 = 116;           { premiere ligne des points de controle }
  SecRowH = 15;

Var
  SecBack : Boolean;
  ExpBuf : Array[0..1279] Of Byte;

Function StColor(S : LongInt) : LongInt;
Begin
  Case S Of
    SecOk : StColor := ClrGreen;
    SecWarn : StColor := $D07000;
    SecRisk : StColor := ClrRed;
  Else
    StColor := $4060A0;
  End;
End;

Function PctColor(N : LongInt) : LongInt;
Begin
  If N >= 85 Then PctColor := ClrGreen
  Else If N >= 70 Then PctColor := $B09000
  Else If N >= 50 Then PctColor := $D07000
  Else PctColor := ClrRed;
End;

Procedure PaintSec(Hps, W : LongInt);
Var K, D, X, Y, C, F : LongInt; S : String;
Begin
  { note globale : chiffre, verdict, jauge de 10 segments, compteurs }
  Groove(Hps, 8, 8, 324, 96, 'Note de s'#130'curit'#130);
  Txt(Hps, 18, 18, 'Note globale : ' + IStr(SecScore) + ' / 100', 0);
  C := PctColor(SecScore);
  Bar(Hps, 210, 16, 314, 36, C);
  S := SecVerdict(SecScore);
  Txt(Hps, 262 - Length(S) * 4, 19, S, ClrWhite);
  For K := 0 To 9 Do
  Begin
    X := 18 + K * 30;
    Bar(Hps, X, 44, X + 27, 60, $808080);
    If K < 5 Then F := ClrRed Else If K < 7 Then F := $D07000 Else If K < 8 Then F := $B09000 Else F := ClrGreen;
    If SecScore < K * 10 + 5 Then F := ClrWhite;
    Bar(Hps, X + 1, 45, X + 26, 59, F);
  End;
  Bar(Hps, 18, 73, 28, 83, ClrGreen);
  Txt(Hps, 32, 70, IStr(SecCnt[SecOk]) + ' forts', 0);
  Bar(Hps, 100, 73, 110, 83, $D07000);
  Txt(Hps, 114, 70, IStr(SecCnt[SecWarn]) + ' '#133' surveiller', 0);
  Bar(Hps, 232, 73, 242, 83, ClrRed);
  If SecCnt[SecRisk] > 1 Then S := ' risques' Else S := ' risque';
  Txt(Hps, 246, 70, IStr(SecCnt[SecRisk]) + S, 0);
  { graphique par domaine }
  Groove(Hps, 332, 8, W - 8, 96, 'Par domaine');
  For D := 1 To 5 Do
  Begin
    Y := 18 + (D - 1) * 14;
    Txt(Hps, 342, Y, SecDomName(D), 0);
    Bar(Hps, 474, Y + 3, 566, Y + 14, $808080);
    Bar(Hps, 475, Y + 4, 565, Y + 13, ClrWhite);
    If SecPct[D] >= 0 Then
    Begin
      Bar(Hps, 475, Y + 4, 475 + SecPct[D] * 90 Div 100, Y + 13, PctColor(SecPct[D]));
      Txt(Hps, 572, Y, IStr(SecPct[D]) + '%', 0);
    End
    Else Txt(Hps, 572, Y, '-', ClrDark);
  End;
  { points de controle }
  Groove(Hps, 8, 106, W - 8, SecRow0 + SecN * SecRowH + 6, 'Points de contr'#147'le (cliquez une ligne)');
  For K := 0 To SecN - 1 Do
  Begin
    Y := SecRow0 + K * SecRowH;
    F := 0;
    If K = SecSel Then
    Begin
      Bar(Hps, 12, Y, W - 12, Y + SecRowH, ClrNavy);
      F := ClrWhite;
    End;
    C := StColor(SecSt[K]);
    Bar(Hps, 18, Y + 1, 44, Y + 14, C);
    Case SecSt[K] Of
      SecOk : Txt(Hps, 23, Y, 'OK', ClrWhite);
      SecWarn : Txt(Hps, 27, Y, '!', ClrWhite);
      SecRisk : Txt(Hps, 27, Y, 'X', ClrWhite);
    Else
      Txt(Hps, 27, Y, 'i', ClrWhite);
    End;
    Txt(Hps, 52, Y, Copy(SecTit[K], 1, (W - 172) Div 8), F);
    If K <> SecSel Then F := C;
    Txt(Hps, W - 114, Y, SecStName(SecSt[K]), F);
  End;
  { recommandation du point choisi }
  Y := SecRow0 + SecN * SecRowH + 12;
  If SecSel >= 0 Then Txt(Hps, 14, Y, Copy(#175' ' + SecFix[SecSel], 1, (W - 20) Div 8), ClrNavy)
  Else Txt(Hps, 14, Y, 'Cliquez un point de contr'#147'le : sa recommandation s''affiche ici.', ClrDark);
End;

Procedure OpenSecurity;
Var Y : LongInt;
Begin
  SecAnalyze(True, AutoStartOn);
  { hauteur selon le nombre de points de controle }
  Y := SecRow0 + SecN * SecRowH + 34;
  DlgOpen(7, 'Analyse de la s'#130'curit'#130' du Bureau '#133' distance', 620, Y + 34);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, Y, 96, 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Explication...', BS_PUSHBUTTON Or WS_TABSTOP, 116, Y, 128, 26, idSecWhy);
  Dummy := Ctl(WC_BUTTON, 'Enregistrer le rapport', BS_PUSHBUTTON Or WS_TABSTOP, 252, Y, 200, 26, idSecSave);
  Dummy := Ctl(WC_BUTTON, 'Param'#138'tres...', BS_PUSHBUTTON Or WS_TABSTOP, 460, Y, 148, 26, idSecCfg);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idOk));
End;

{ texte coupe en lignes de 58 caracteres au plus, dans ExpBuf }
Procedure ExpAdd(Var N : LongInt; S : String);
Var K, L, Sp : LongInt;
Begin
  L := 0; Sp := -1;
  For K := 1 To Length(S) Do
  Begin
    If N >= SizeOf(ExpBuf) - 2 Then Exit;
    ExpBuf[N] := Ord(S[K]);
    If S[K] = #10 Then L := -1
    Else If S[K] = ' ' Then Sp := N;
    Inc(N); Inc(L);
    If (L > 58) And (Sp >= 0) Then
    Begin
      ExpBuf[Sp] := 10;
      L := N - Sp - 1;
      Sp := -1;
    End;
  End;
End;

Procedure SecExplain;
Var N : LongInt;
Begin
  If (SecSel < 0) Or (SecSel >= SecN) Then
  Begin
    Dummy := Ask('Choisissez d''abord un point de contr'#147'le dans la liste.', 'Analyse de la s'#130'curit'#130,
                 MB_OK Or MB_ICONINFO);
    Exit;
  End;
  N := 0;
  ExpAdd(N, SecTit[SecSel]);
  ExpAdd(N, #10 + SecStName(SecSt[SecSel]) + ' - ' + SecDomName(SecDom[SecSel]) + #10#10);
  ExpAdd(N, SecWhy[SecSel]);
  ExpAdd(N, #10#10'Recommandation : ' + SecFix[SecSel]);
  ExpBuf[N] := 0;
  Dummy := WinMessageBox(HWND_DESKTOP, DlgFr, LongInt(@ExpBuf), Z2('Analyse de la s'#130'curit'#130), 0,
                         MB_OK Or MB_MOVEABLE Or MB_ICONINFO);
End;

Procedure SecSave;
Var B : TBuf; Ok : Boolean;
Begin
  SecReport(B);
  Ok := WriteFileBuf(DataDir + '\SECURITE.TXT', B.P, B.Len);
  BufFree(B);
  If Ok Then
  Begin
    LogMsg('Rapport de s'#130'curit'#130' enregistr'#130' (note ' + IStr(SecScore) + ' / 100).');
    Dummy := Ask('Rapport enregistr'#130' : ' + DataDir + '\SECURITE.TXT' + #10 + 'Note ' + IStr(SecScore) +
                 ' / 100 (' + SecVerdict(SecScore) + ').', 'Analyse de la s'#130'curit'#130, MB_OK Or MB_ICONINFO);
  End
  Else Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\SECURITE.TXT.', 'Analyse de la s'#130'curit'#130,
                    MB_OK Or MB_ICONERROR);
End;

{ clic dans la liste (coordonnees de PM : y depuis le bas) }
Procedure SecClick(Mp1 : LongInt; Dbl : Boolean);
Var X, Y, K : LongInt;
Begin
  X := Mp1 And $FFFF;
  Y := DlgH - 1 - ((Mp1 Shr 16) And $FFFF);
  If (X < 12) Or (X > 608) Or (Y < SecRow0) Then Exit;
  K := (Y - SecRow0) Div SecRowH;
  If K >= SecN Then Exit;
  SecSel := K;
  Dummy := WinInvalidateRect(DlgCl, 0, 1);
  If Dbl Then SecExplain;
End;

{ ==================================================================== }
{ Aide -> Architecture : schemas techniques en plusieurs pages           }
{ ==================================================================== }

{ Chaque page est une suite de commandes (ArCmd) separees par | :
    H|titre                      titre de la page
    Z|x|y|l|h|c|libelle          zone (cadre et libelle de couleur c)
    B|x|y|l|h|c|titre|lignes...  boite : bandeau de couleur, lignes en noir
    L|x|y|c|texte                texte
    N|x|y|n                      numero d'etape
    A|c|x1|y1|x2|y2|...          fleche (segments horizontaux ou verticaux)
    D|c|x1|y1|x2|y2              fleche dans les deux sens
    V|c|x|y1|y2                  ligne de vie (trait fin gris)
    T|c|x1|y1|x2|y2              marque (rectangle plein)
  Coordonnees : pixels, Y vers le bas, zone de dessin de 632 x 400 ; le
  texte de PM fait 8 x 16. Couleurs : N marine, B bleu, G vert, R rouge,
  O orange, P violet, T sarcelle, K gris, M bordeaux, Y olive. }

Const
  ArW = 632;
  ArClientH = 438;
  ArBtnY = 406;              { haut des boutons (Y vers le bas) }

Var
  ArFrame, ArClient, ArHps, ArH, ArCur, ArLastC : LongInt;
  ArDone : Boolean;
  ArZ : Array[0..299] Of Byte;
  ArF : Array[0..15] Of String[120];
  ArNF : LongInt;

Function ArRgb(C : String) : LongInt;
Begin
  ArRgb := 0;
  If C = '' Then Exit;
  Case C[1] Of
    'N' : ArRgb := $000080;
    'B' : ArRgb := $0050C0;
    'G' : ArRgb := $008000;
    'R' : ArRgb := $C00000;
    'O' : ArRgb := $C06000;
    'P' : ArRgb := $800080;
    'T' : ArRgb := $007070;
    'K' : ArRgb := $606060;
    'M' : ArRgb := $800000;
    'Y' : ArRgb := $808000;
  End;
End;

{ rectangle plein (X2, Y2 exclus), Y vers le bas }
Procedure ArFill(X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  If C <> ArLastC Then
  Begin
    Dummy := GpiSetColor(ArHps, C);
    ArLastC := C;
  End;
  P[0] := X1; P[1] := ArH - Y2;
  Dummy := GpiMove(ArHps, LongInt(@P));
  P[0] := X2 - 1; P[1] := ArH - Y1 - 1;
  Dummy := GpiBox(ArHps, 3, LongInt(@P), 0, 0);
End;

{ texte : Y est le haut de la cellule de 16 pixels }
Procedure ArText(X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt; K : LongInt;
Begin
  If S = '' Then Exit;
  For K := 1 To Length(S) Do ArZ[K - 1] := Ord(S[K]);
  ArZ[Length(S)] := 0;
  If C <> ArLastC Then
  Begin
    Dummy := GpiSetColor(ArHps, C);
    ArLastC := C;
  End;
  P[0] := X; P[1] := ArH - Y - 13;
  Dummy := GpiCharStringAt(ArHps, LongInt(@P), Length(S), LongInt(@ArZ));
End;

{ segment horizontal ou vertical de 2 pixels }
Procedure ArSeg(X1, Y1, X2, Y2, C : LongInt);
Var T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  If Y1 = Y2 Then ArFill(X1, Y1 - 1, X2 + 1, Y1 + 1, C)
  Else ArFill(X1 - 1, Y1, X1 + 1, Y2 + 1, C);
End;

{ pointe de fleche en (X, Y), venant de (Fx, Fy) : trois bandes de 2 pixels }
Procedure ArHead(Fx, Fy, X, Y, C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 2 Do
    If Fy = Y Then
    Begin
      If X > Fx Then ArFill(X - I * 2 - 2, Y - I * 2, X - I * 2, Y + I * 2 + 1, C)
      Else ArFill(X + I * 2, Y - I * 2, X + I * 2 + 2, Y + I * 2 + 1, C);
    End
    Else If Y > Fy Then ArFill(X - I * 2, Y - I * 2 - 2, X + I * 2 + 1, Y - I * 2, C)
    Else ArFill(X - I * 2, Y + I * 2, X + I * 2 + 1, Y + I * 2 + 2, C);
End;

Function ArI(K : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  V := 0;
  If K < ArNF Then Val(ArF[K], V, E);
  ArI := V;
End;

Procedure ArCmd(S : String);
Var K, X, Y, W, H, C, N : LongInt; T : String;
Begin
  { decoupage aux | }
  ArNF := 0; T := '';
  For K := 1 To Length(S) Do
    If S[K] = '|' Then
    Begin
      If ArNF < 16 Then ArF[ArNF] := T;
      Inc(ArNF); T := '';
    End
    Else T := T + S[K];
  If ArNF < 16 Then ArF[ArNF] := T;
  Inc(ArNF);
  If ArNF > 16 Then ArNF := 16;
  If ArF[0] = 'H' Then ArText(8, 2, ArF[1], $000080)
  Else If (ArF[0] = 'Z') Or (ArF[0] = 'B') Then
  Begin
    X := ArI(1); Y := ArI(2); W := ArI(3); H := ArI(4); C := ArRgb(ArF[5]);
    If ArF[0] = 'B' Then
    Begin
      ArFill(X, Y, X + W, Y + H, $FFFFFF);
      ArFill(X, Y, X + W, Y + 17, C);
      ArText(X + 4, Y, ArF[6], $FFFFFF);
      For K := 7 To ArNF - 1 Do ArText(X + 4, Y + 18 + (K - 7) * 15, ArF[K], 0);
    End
    Else ArText(X + 6, Y + 1, ArF[6], C);
    ArFill(X, Y, X + W, Y + 1, C); ArFill(X, Y + H - 1, X + W, Y + H, C);
    ArFill(X, Y, X + 1, Y + H, C); ArFill(X + W - 1, Y, X + W, Y + H, C);
  End
  Else If ArF[0] = 'L' Then ArText(ArI(1), ArI(2), ArF[4], ArRgb(ArF[3]))
  Else If ArF[0] = 'N' Then
  Begin
    X := ArI(1); Y := ArI(2);
    ArFill(X, Y, X + 20, Y + 16, $000080);
    ArText(X + 2, Y - 1, ArF[3], $FFFFFF);
  End
  Else If (ArF[0] = 'A') Or (ArF[0] = 'D') Then
  Begin
    C := ArRgb(ArF[1]);
    N := (ArNF - 2) Div 2;
    For K := 0 To N - 2 Do ArSeg(ArI(2 + K * 2), ArI(3 + K * 2), ArI(4 + K * 2), ArI(5 + K * 2), C);
    If N >= 2 Then
    Begin
      ArHead(ArI(2 + (N - 2) * 2), ArI(3 + (N - 2) * 2), ArI(2 + (N - 1) * 2), ArI(3 + (N - 1) * 2), C);
      If ArF[0] = 'D' Then ArHead(ArI(4), ArI(5), ArI(2), ArI(3), C);
    End;
  End
  Else If ArF[0] = 'V' Then
  Begin
    { ligne de vie : trait fin et clair }
    X := ArI(2);
    ArFill(X, ArI(3), X + 1, ArI(4), $808080);
  End
  Else If ArF[0] = 'T' Then ArFill(ArI(2), ArI(3), ArI(4) + 1, ArI(5) + 1, ArRgb(ArF[1]));
End;

Procedure ArPage1;
Begin
  ArCmd('H|RDPSRV : pile RDP (MS-RDPBCGR) et chemin de l''image et des entr'#130'es');
  ArCmd('B|6|24|180|82|B|Client RDP|mstsc (Windows),|FreeRDP, Remmina,|MSTSC d''OS/2-0|NLA obligatoi' +
    're');
  ArCmd('L|6|108|B|TCP, port 3389');
  ArCmd('B|6|128|180|98|K|Fichiers C:\RDPSRV|RDPSRV.CFG r'#130'glages|RDPSRV.USR hachage NT|RDPSRV.PEM c' +
    'ertificat|  ECDSA P-256 + cl'#130'|RDPSRV.LOG journal');
  ArCmd('B|6|236|180|68|P|PMWIN.DLL|'#130'cran (VGA, VESA|8 '#133' 32 bits) :|m'#130'moire d''image');
  ArCmd('B|6|314|180|82|O|Noyau OS2KRNL|KrnKbdCtl 5 : touches|MOUCALLS : souris|absolue ; t'#131'ches,|h' +
    'orloge, al'#130'a');
  ArCmd('Z|198|20|430|378|N|RDPSRV.EXE : t'#131'che serveur du programme');
  ArCmd('B|206|38|414|38|T|TCPIP32.DLL + pilote r'#130'seau|accept, recv/send ; une connexion '#133' la fois');
  ArCmd('B|206|84|414|38|K|X.224 (T.123) : n'#130'gociation|RDP_NEG_REQ : PROTOCOL_HYBRID seul (TLS + NL' +
    'A)');
  ArCmd('B|206|130|414|53|B|TLS 1.3 / 1.2 (serveur)|AES-128-GCM, X25519, certificat ECDSA P-256|TLS' +
    ' 1.2 : ECDHE-ECDSA-AES128-GCM-SHA256 + EMS');
  ArCmd('B|206|191|414|53|G|CredSSP (NLA) : SPNEGO + NTLMv2|MIC, liaison '#133' la cl'#130' publique du certi' +
    'ficat,|TSCredentials : nom + mot de passe -> hachage NT');
  ArCmd('B|206|252|414|53|M|MCS / GCC (T.125, T.124) puis RDP|canaux, Client Info, licence, capacit' +
    #130's,|Demand/Confirm Active, synchronisation');
  ArCmd('B|206|313|414|83|O|Chemin rapide (fast-path)|image : tuiles 64 x 64 qui changent -> 16 bit' +
    's|        -> RLE entrelac'#130' -> Bitmap Update|entr'#130'es : codes de touches, souris absolue,|  ' +
    '        molette, synchronisation des verrous');
  ArCmd('D|N|412|76|412|84');
  ArCmd('D|N|412|122|412|130');
  ArCmd('D|N|412|183|412|191');
  ArCmd('D|N|412|244|412|252');
  ArCmd('D|N|412|305|412|313');
  ArCmd('D|B|186|57|206|57');
  ArCmd('A|K|186|150|196|150|196|210|206|210');
  ArCmd('A|K|186|190|194|190|194|160|206|160');
  ArCmd('A|P|186|270|200|270|200|330|206|330');
  ArCmd('A|O|206|375|196|375|196|355|186|355');
End;

Procedure ArPage2;
Begin
  ArCmd('H|Connexion pas '#133' pas : s'#130'curit'#130' n'#130'goci'#130'e avant tout '#130'cran (NLA)');
  ArCmd('B|20|22|144|18|B|Client RDP');
  ArCmd('B|468|22|144|18|N|RDPSRV (serveur)');
  ArCmd('V|B|92|40|396');
  ArCmd('V|N|540|40|396');
  ArCmd('N|4|50|1');
  ArCmd('L|100|44|K|X.224 Connection Request + RDP_NEG_REQ');
  ArCmd('A|K|92|62|540|62');
  ArCmd('N|4|77|2');
  ArCmd('L|100|71|N|Connection Confirm : PROTOCOL_HYBRID (sinon refus)');
  ArCmd('A|N|540|89|92|89');
  ArCmd('N|4|104|3');
  ArCmd('L|100|98|B|poign'#130'e de main TLS 1.3 ou 1.2 ; certificat ECDSA');
  ArCmd('D|B|92|116|540|116');
  ArCmd('N|4|131|4');
  ArCmd('L|100|125|G|CredSSP : NTLM NEGOTIATE (dans TSRequest)');
  ArCmd('A|G|92|143|540|143');
  ArCmd('N|4|158|5');
  ArCmd('L|100|152|G|NTLM CHALLENGE : d'#130'fi 8 o, AV_PAIRS, horodatage');
  ArCmd('A|G|540|170|92|170');
  ArCmd('N|4|185|6');
  ArCmd('L|100|179|G|NTLM AUTHENTICATE (NTLMv2, MIC) + pubKeyAuth');
  ArCmd('A|G|92|197|540|197');
  ArCmd('N|4|212|7');
  ArCmd('L|100|210|R|v'#130'rifie NTLMv2 et MIC (hachage NT) ; '#130'chec : 1 s');
  ArCmd('T|R|534|216|546|218');
  ArCmd('N|4|239|8');
  ArCmd('L|100|233|G|pubKeyAuth (cl'#130' publique + 1) : pas d''interm'#130'diaire');
  ArCmd('A|G|540|251|92|251');
  ArCmd('N|4|266|9');
  ArCmd('L|100|260|G|TSCredentials chiffr'#130's : nom et mot de passe');
  ArCmd('A|G|92|278|540|278');
  ArCmd('N|4|293|10');
  ArCmd('L|100|287|M|MCS Connect Initial/Response (GCC), Erect, Attach');
  ArCmd('D|M|92|305|540|305');
  ArCmd('N|4|320|11');
  ArCmd('L|100|314|M|Channel Join (cliprdr, rdpdr) ; Client Info ; licence');
  ArCmd('D|M|92|332|540|332');
  ArCmd('N|4|347|12');
  ArCmd('L|100|341|M|Demand/Confirm Active ; Synchronize, Control, Font');
  ArCmd('D|M|92|359|540|359');
  ArCmd('N|4|374|13');
  ArCmd('L|100|368|O|chemin rapide : images (serveur), entr'#130'es (client)');
  ArCmd('D|O|92|386|540|386');
End;

Procedure ArPage3;
Begin
  ArCmd('H|Image de l'''#130'cran vers le client et entr'#130'es du client vers OS/2-0');
  ArCmd('Z|4|22|624|210|O|Image (toutes les 80 ms, r'#130'glable : examen de l'''#130'cran)');
  { demande 405 : une session plein ecran (texte ou graphique) est lue
    par le noyau (KrnSesCtl 41) et dessinee par RDPSRV }
  ArCmd('B|12|42|196|68|P|Image de l'''#130'cran|PM : PMWIN (VGA, VESA)|plein '#130'cran : noyau|(KrnSesCtl 41' +
    ', texte)');
  ArCmd('B|222|42|196|68|O|Tuiles 64 x 64|compar'#130'es '#133' la copie|envoy'#130'e ; seules les|tuiles chang'#130'es' +
    ' partent');
  ArCmd('B|432|42|188|68|O|Conversion|palette ou RVB ->|16 bits (5-6-5)|par pixel');
  ArCmd('B|12|126|196|68|O|RLE entrelac'#130'|codec de MS-RDPBCGR :|s'#130'ries, couleurs,|m'#130'langes, motifs');
  ArCmd('B|222|126|196|68|M|Fast-path Update|Bitmap Update (TS_|BITMAP_DATA), 16 Ko|au plus par PDU');
  ArCmd('B|432|126|188|68|B|TLS puis TCP|enregistrements AES-|128-GCM ; envoi non|bloquant');
  { demande 218 : le pointeur etait dans l'image (pointeur du client
    cache par PTR_NULL) ; il est maintenant dessine par le client }
  ArCmd('L|12|198|P|Pointeur dessin'#130' par le client : forme envoy'#130'e (Color/Cached Pointer),');
  ArCmd('L|12|214|P|retir'#130' de l''image (pels gard'#130's par PMWIN) : mouvement local, sans r'#130'seau.');
  ArCmd('A|O|208|76|222|76');
  ArCmd('A|O|418|76|432|76');
  ArCmd('A|O|526|110|526|118|110|118|110|126');
  ArCmd('A|M|208|160|222|160');
  ArCmd('A|B|418|160|432|160');
  ArCmd('Z|4|240|624|158|G|Entr'#130'es du client (chemin rapide)');
  ArCmd('B|12|260|196|68|B|TLS -> fast-path|TS_FP_INPUT_EVENT :|touche (code, rel'#131'ch'#130',|'#130'tendu), sou' +
    'ris');
  ArCmd('B|222|260|196|68|G|Clavier|KrnKbdCtl 5 : code de|touche inject'#130' comme|le clavier PS/2');
  ArCmd('B|432|260|188|68|G|Souris|MOUCALLS.DLL : paquet|absolu (x, y), boutons|molette');
  ArCmd('B|222|336|398|54|K|Fin de session|touches et boutons rel'#131'ch'#130's ; inactivit'#130' :|coupure (r'#130'gl' +
    'able) ; journal RDPSRV.LOG');
  ArCmd('A|B|208|294|222|294');
  ArCmd('A|G|418|294|432|294');
  ArCmd('L|12|340|K|Synchronize :');
  ArCmd('L|12|356|K|verrous (Maj,');
  ArCmd('L|12|372|K|Num, D'#130'fil).');
End;

{ demande 392 : lecteurs du client (canal rdpdr) et RDPDR.IFS }
Procedure ArPage4;
Begin
  ArCmd('H|Lecteurs du client : canal rdpdr (MS-RDPEFS) et RDPDR.IFS');
  ArCmd('B|12|42|190|68|B|Client RDP|case Lecteurs ou|/drive:nom,chemin|fichiers du poste');
  ArCmd('B|222|42|196|68|N|RDPSRV (session)|IRP : CREATE, READ,|WRITE, QUERY, SET,|DIRECTORY_CONTROL');
  ArCmd('B|432|42|188|68|P|RDPDR.IFS (FSD)|bo'#140'te aux lettres :|RDPDRNEXT, RDPDRDONE|une requ'#136'te '#133' la fois');
  ArCmd('D|B|202|76|222|76');
  ArCmd('D|P|418|76|432|76');
  ArCmd('B|432|130|188|68|G|Routeur IFS (noyau)|DosFSAttach : FSD|distant, unit'#130's R:,|S:... (volume = nom)');
  ArCmd('D|G|526|110|526|130');
  ArCmd('B|432|218|188|54|T|Programmes|CMD, Explorateur,|North Commander...');
  ArCmd('D|T|526|198|526|218');
  ArCmd('Z|4|122|416|180|N|Initialisation (session active)');
  ArCmd('L|12|142|N|1 Server Announce (version 1.12) ->');
  ArCmd('L|12|158|B|2 <- Client Announce Reply, Client Name');
  ArCmd('L|12|174|N|3 Server Core Capability (GENERAL, DRIVE) ->');
  ArCmd('L|12|190|B|4 <- Client Core Capability');
  ArCmd('L|12|206|N|5 Client ID Confirm, User Logged On ->');
  ArCmd('L|12|222|B|6 <- Device List Announce : lecteurs accept'#130's,');
  ArCmd('L|12|238|B|  ports, imprimantes, cartes refus'#130's');
  ArCmd('L|12|254|G|7 DosFSAttach R: "\\CLIENT\nom" -> RDPDR.IFS');
  ArCmd('L|12|270|R|8 lecteur retir'#130' ou fin de session : d'#130'tach'#130);
  ArCmd('Z|4|310|624|90|O|Une op'#130'ration (DIR, TYPE, COPY, MD, DEL, REN...)');
  ArCmd('L|12|328|K|FSD : requ'#136'tes '#130'l'#130'mentaires -> RDPSRV : IOREQUEST (CompletionId) -> client');
  ArCmd('L|12|344|K|IOCOMPLETION v'#130'rifi'#130'e (longueurs) -> FSD ; client muet 30 s : '#130'chec');
  ArCmd('L|12|360|K|Noms : page 850 <-> UTF-16 ; heures : FILETIME <-> DOS ; 60 Ko par lecture');
  ArCmd('L|12|376|K|Drives=0 : canal ignor'#130' ; DrivesReadOnly=1 : rien n'''#130'crit chez le client');
End;

{ demandes 401 et 402 : presse-papiers (canal cliprdr), texte et fichiers }
Procedure ArPage5;
Begin
  ArCmd('H|Presse-papiers : canal cliprdr (MS-RDPECLIP), texte et fichiers');
  ArCmd('B|6|24|150|68|B|Client RDP|mstsc, FreeRDP|Ctrl+C, Ctrl+V|texte, fichiers');
  ArCmd('B|170|24|196|68|N|RDPSRV (session)|canal statique cliprdr|morceaux de 1600 o|sans SHOW_PROTOCOL');
  ArCmd('B|380|24|118|68|P|Texte (noyau)|KrnTaskCtl|140, 141, 142|page 850');
  ArCmd('B|512|24|114|68|G|Explorateur|EXPLORER.CLP|RDPCLIP.DAT|Copier/Coller');
  ArCmd('D|B|156|58|170|58');
  ArCmd('D|P|366|58|380|58');
  ArCmd('D|G|498|58|512|58');
  ArCmd('Z|4|100|624|88|N|Ouverture du canal et annonce des formats');
  ArCmd('L|12|118|N|1 Capabilities (noms longs, STREAM_FILECLIP) + Monitor Ready ->');
  ArCmd('L|12|134|B|2 <- Client Capabilities : drapeaux crois'#130's ; Format List du client');
  ArCmd('L|12|150|N|3 Format List : texte (13, 16, 1, 7) ou FileGroupDescriptorW ->');
  ArCmd('L|12|166|B|4 <- Format List Response ; 4 octets de remplissage par PDU');
  ArCmd('Z|4|194|624|56|P|Texte (32 Ko au plus)');
  ArCmd('L|12|212|P|Format Data Request : CF_UNICODETEXT, CF_TEXT (1252), CF_OEMTEXT,');
  ArCmd('L|12|228|P|CF_LOCALE ; texte re'#135'u -> page 850 -> presse-papiers (PM, VIO, bash)');
  ArCmd('Z|4|256|624|56|G|Fichiers : OS2-Zero -> client (Copier dans l''Explorateur)');
  ArCmd('L|12|274|G|EXPLORER.CLP = texte du noyau : liste plate, dossiers, chemins relatifs');
  ArCmd('L|12|290|G|FILEDESCRIPTORW (592 o) ; FILECONTENTS SIZE et RANGE lus sur le disque');
  ArCmd('Z|4|318|624|80|R|Fichiers : client -> OS2-Zero (Coller dans l''Explorateur)');
  ArCmd('L|12|336|R|FILELIST -> EXPLORER.CLP (mode 3) ; Coller : RDPCLIP.DAT '#130'tat 1');
  ArCmd('L|12|352|R|-> RANGE de 64 Ko -> C:\RDPSRV\RECU ; '#130'tat 3 : l''Explorateur d'#130'place');
  ArCmd('L|12|368|R|progression : barre d'''#130'tat et RDPSRV.LOG ; Echap : annul'#130);
End;

Procedure ArPage(N : LongInt);
Begin
  Case N Of
    1 : ArPage1;
    2 : ArPage2;
    3 : ArPage3;
    4 : ArPage4;
    5 : ArPage5;
  End;
End;

Function ArTabName(N : LongInt) : String;
Begin
  ArTabName := '';
  Case N Of
    1 : ArTabName := '1. Couches';
    2 : ArTabName := '2. Connexion';
    3 : ArTabName := '3. '#144'cran';
    4 : ArTabName := '4. Lecteurs';
    5 : ArTabName := '5. Presse-papiers';
  End;
End;

Const
  ArPages = 5;

{ onglets : quatre de 100 points, le cinquieme de 144 (demande 402) }
Function ArTabX(K : LongInt) : LongInt;
Begin
  ArTabX := 6 + (K - 1) * 104;
End;

Function ArTabW(K : LongInt) : LongInt;
Begin
  If K = 5 Then ArTabW := 144 Else ArTabW := 100;
End;


Procedure ArPaint;
Var K, X : LongInt;
Begin
  ArFill(0, 0, ArW, ArClientH, $CCCCCC);
  ArPage(ArCur);
  { onglet courant : trait sous le bouton }
  For K := 1 To ArPages Do
  Begin
    X := ArTabX(K);
    If K = ArCur Then ArFill(X, ArBtnY - 4, X + ArTabW(K), ArBtnY - 1, $000080);
  End;
End;

Function ArProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, Id : LongInt;
Begin
  ArProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        ArHps := WinBeginPaint(H, 0, 0);
        Dummy := GpiCreateLogColorTable(ArHps, 0, 3, 0, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        ArH := Rc[3];
        ArLastC := -1;
        ArPaint;
        Dummy := WinEndPaint(ArHps);
      End;
    WM_COMMAND :
      Begin
        Id := Mp1 And $FFFF;
        If (Id >= 1) And (Id <= ArPages) Then
        Begin
          ArCur := Id;
          Dummy := WinInvalidateRect(H, 0, 1);
        End
        Else ArDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fl And $40) = 0) And ((Fl And 2) <> 0) Then
        Begin
          { Echap, Entree : fermer ; fleches : page precedente ou suivante }
          If (Vk = $0F) Or (Vk = $1E) Or (Vk = $08) Then ArDone := True
          Else If (Vk = $15) Or (Vk = $17) Then
          Begin
            If Vk = $15 Then Dec(ArCur) Else Inc(ArCur);
            If ArCur < 1 Then ArCur := ArPages;
            If ArCur > ArPages Then ArCur := 1;
            Dummy := WinInvalidateRect(H, 0, 1);
          End;
        End
        Else ArProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
      End;
    WM_CLOSE : ArDone := True;
  Else
    ArProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ fenetre modale des schemas ; Owner : cadre de la fenetre principale }
Procedure ArOpen(Title : String; Owner, OwnerCl : LongInt);
Var Fl, Fw, Fh, Sw, Sh, K : LongInt; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  ArCur := 1;
  Dummy := WinRegisterClass(Hab, Z('ARCHWIN'), LongInt(@ArProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  ArClient := 0;
  ArFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ARCHWIN'), Z2(Title), 0, 0, 0, LongInt(@ArClient));
  If ArFrame = 0 Then Exit;
  For K := 1 To ArPages Do
    Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z(ArTabName(K)), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                             ArTabX(K), ArClientH - ArBtnY - 26, ArTabW(K), 26, ArClient, HWND_TOP, K, 0, 0);
  Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z('Fermer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           ArW - 62, ArClientH - ArBtnY - 26, 56, 26, ArClient, HWND_TOP, 99, 0, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ArW; Rc[3] := ArClientH;
  Dummy := WinCalcFrameRect(ArFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  K := (Sh - Fh) Div 2;
  If K < 0 Then K := 0;
  Fl := (Sw - Fw) Div 2;
  If Fl < 0 Then Fl := 0;
  Dummy := WinSetWindowPos(ArFrame, HWND_TOP, Fl, K, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, ArFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, ArClient);
  Dummy := WinEnableWindow(Owner, 0);
  ArDone := False;
  While Not ArDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      ArDone := True;
      Dummy := WinPostMsg(OwnerCl, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dummy := WinEnableWindow(Owner, 1);
  Dummy := WinDestroyWindow(ArFrame);
  ArFrame := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Owner);
  Dummy := WinSetFocus(HWND_DESKTOP, OwnerCl);
End;

Procedure DlgKey(Fs, Vk : LongInt);
Var F, I, K : LongInt;
Begin
  If (Fs And KC_KEYUP) <> 0 Then Exit;
  If (Fs And KC_VIRTUALKEY) = 0 Then Exit;
  If (Vk = VK_TAB) Or (Vk = VK_BACKTAB) Then
  Begin
    F := WinQueryFocus(HWND_DESKTOP);
    K := -1;
    For I := 0 To NDlgCtl - 1 Do If DlgCtl[I] = F Then K := I;
    If NDlgCtl = 0 Then Exit;
    If K < 0 Then K := 0
    Else If (Vk = VK_BACKTAB) Or ((Fs And KC_SHIFT) <> 0) Then K := (K - 1 + NDlgCtl) Mod NDlgCtl
    Else K := (K + 1) Mod NDlgCtl;
    Dummy := WinSetFocus(HWND_DESKTOP, DlgCtl[K]);
    If WinSendMsg(DlgCtl[K], EM_SETSEL, 255 Shl 16, 0) = 0 Then I := 0;
  End
  Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idOk, 0)
  Else If Vk = VK_ESC Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idCancel, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt; Nm : String;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        PaintH := Rc[3];
        Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
        If DlgKind = 7 Then PaintSec(Hps, Rc[2]);
        Dummy := WinEndPaint(Hps);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        If DlgKind = 7 Then SecClick(Mp1, Msg = WM_BUTTON1DBLCLK);
        DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR : DlgKey(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : SettingsOk;
            2 : DlgClose;
            3 : AccountOk;
            7 : DlgClose;
          End;
        idSecWhy : SecExplain;
        idSecSave : SecSave;
        idSecCfg :
          Begin
            DlgClose;
            OpenSettings;
            SecBack := DlgFr <> 0;
          End;
        idCancel :
          Begin
            If DlgKind = 3 Then
            Begin
              DlgClose;
              OpenUsers;
            End
            Else DlgClose;
          End;
        idAdd :
          Begin
            DlgClose;
            OpenAccount('');
          End;
        idPw :
          Begin
            Nm := SelUser;
            If Nm <> '' Then
            Begin
              DlgClose;
              OpenAccount(Nm);
            End;
          End;
        idDel :
          Begin
            Nm := SelUser;
            If Nm <> '' Then
              If Ask('Supprimer le compte ' + Nm + ' ?', 'Utilisateurs', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              Begin
                Dummy := Ord(UserDel(Nm));
                FillUsers;
              End;
          End;
      End;
    WM_CLOSE :
      Begin
        If DlgKind <> 1 Then SecBack := False;
        If DlgKind = 3 Then
        Begin
          DlgClose;
          OpenUsers;
        End
        Else DlgClose;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
  { Parametres ouverts depuis l'analyse : y revenir, analyse refaite }
  If ((Msg = WM_COMMAND) Or (Msg = WM_CLOSE)) And (DlgFr = 0) And SecBack Then
  Begin
    SecBack := False;
    OpenSecurity;
  End;
End;

{ --- fenetre principale --- }

Procedure OpenLog;
Var Args : Array[0..299] Of Byte; Res : Array[0..1] Of LongInt; Fail : Array[0..259] Of Byte; S : String;
    K, P : LongInt;
Begin
  S := 'C:\NOTEPAD.EXE';
  P := 0;
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Inc(P);
  S := DataDir + '\RDPSRV.LOG';
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Dummy := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z('C:\NOTEPAD.EXE'));
End;

Procedure Help;
Begin
  Dummy := Ask('Le Serveur Bureau '#133' distance montre le bureau d''OS/2-0 '#133' un client RDP ' +
    '(Connexion Bureau '#133' distance de Windows, FreeRDP, Remmina...) sur le port ' + IStr(CfgPort) + '.'#10#10 +
    '1. Utilisateurs -> Ajouter un utilisateur (mot de passe de 8 caract'#138'res au moins).'#10 +
    '2. Serveur -> D'#130'marrer (ou RDPSRV /START ; Options -> D'#130'marrer avec OS/2).'#10 +
    '3. Sur le client : adresse de cet ordinateur, nom et mot de passe du compte.'#10#10 +
    'La connexion est toujours chiffr'#130'e (TLS 1.2 ou 1.3) et authentifi'#130'e avant la session (NLA). ' +
    'Le certificat est auto-sign'#130' : comparez son empreinte avec celle affich'#130'e ici.'#10 +
    'Param'#138'tres : RDPSRV /? ; journal : RDPSRV.LOG.', 'Aide', MB_OK Or MB_ICONINFO);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
      { fenetre Architecture ouverte : rien a rafraichir (sinon PM redessine
        aussi les schemas a chaque seconde) }
      If ArFrame = 0 Then
      Begin
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_SIZE : Dummy := WinInvalidateRect(H, 0, 0);
    WM_CHAR :
      Begin
        Fs := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) Then
        Begin
          If Vk = VK_F3 Then Dummy := WinPostMsg(H, WM_CLOSE, 0, 0);
          If Vk = VK_F1 Then Help;
        End;
      End;
    WM_COMMAND :
      Begin
        Case Mp1 And $FFFF Of
          cmQuit : Dummy := WinPostMsg(H, WM_CLOSE, 0, 0);
          cmStart :
            Begin
              SrvPort := CfgPort;
              If OptPort > 0 Then SrvPort := OptPort;
              StartServer;
            End;
          cmStop : StopServer;
          cmKick : If SessOn Then KickNow := True;
          cmSettings : OpenSettings;
          cmSecurity : OpenSecurity;
          cmUsers : OpenUsers;
          cmAddUser : OpenAccount('');
          cmAuto :
            If Not SetAutoStart(Not AutoStartOn) Then
              Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Options', MB_OK Or MB_ICONERROR);
          cmLog : OpenLog;
          cmHelp : Help;
          cmArch : ArOpen('Architecture du Serveur Bureau '#133' distance', MainFr, MainCl);
          cmAbout :
            Dummy := Ask('Serveur Bureau '#133' distance d''OS/2-0, version ' + AppVer + '.'#10 +
              'RDP sur TLS 1.3/1.2 et NLA (CredSSP, NTLMv2), '#130'crit en Pascal (OS2PC).', 'A propos',
              MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If SessOn Then
          If Ask('Une session est ouverte (' + SessUser + '). Arr'#136'ter le serveur et quitter ?',
                 'Serveur Bureau '#133' distance', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        StopServer;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure RunWindow;
Var Fl, CX, CY, W, H : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('RdpSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('RdpSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; SecBack := False;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('RdpSrvMain'),
                               Z2('Serveur Bureau '#133' distance'), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Serveur');
  MAdd(cmStart, '~D'#130'marrer');
  MAdd(cmStop, '~Arr'#136'ter');
  MAdd(cmKick, 'D'#130'~connecter la session');
  MAdd(0, '');
  MAdd(cmSettings, '~Param'#138'tres...');
  MAdd(cmSecurity, 'Analyse de la ~s'#130'curit'#130'...');
  MSubEnd;
  MSubBegin(302, '~Utilisateurs');
  MAdd(cmUsers, '~G'#130'rer les utilisateurs...');
  MAdd(cmAddUser, '~Ajouter un utilisateur...');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MAdd(cmLog, 'Afficher le ~journal');
  MSubEnd;
  MSubBegin(304, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur Bureau '#133' distance');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(640, CX); H := MinI(460, CY - 40);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  { /MIN (ligne RUN= de CONFIG.SYS) : placer d'abord la fenetre a sa vraie
    taille (PMWIN retient cette position pour Restaurer), puis la reduire ;
    reduite dans le meme appel, elle n'avait pas de taille et disparaissait
    a Restaurer }
  If OptMin Then Fl := SWP_SIZE Or SWP_MOVE
  Else Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], Fl);
  If OptMin Then Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
  If Not CertOk Then Dummy := Ord(CertLoad);
  If OptStart Then
  Begin
    SrvPort := CfgPort;
    If OptPort > 0 Then SrvPort := OptPort;
    StartServer;
  End;
  MenuState;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopServer;
End;

{ lance par CONFIG.SYS (RUN=) : attendre que Presentation Manager et le
  bureau soient la }
Procedure WaitDesktop;
Var T : LongInt;
Begin
  T := 0;
  While KSesCtl(10, 0, 0) < 0 Do
  Begin
    PSleep(1000);
    Inc(T);
  End;
  { le bureau finit de s'ouvrir }
  If T > 0 Then PSleep(8000);
End;
{$ENDIF}


BEGIN
  CoreInit;
  ParseArgs;
  If OptQuit Then Halt(0);
  SrvPort := CfgPort;
  If OptPort > 0 Then SrvPort := OptPort;
  SrvStop := False;
  {$IFDEF OS2PC}
  { lance par CONFIG.SYS avant le bureau : attendre Presentation Manager }
  If OptStart Then WaitDesktop;
  RunWindow;
  Dummy := 0;
  {$ELSE}
  ServerLoop;
  If SrvMsg <> '' Then WriteLn('RDPSRV : ', SrvMsg);
  {$ENDIF}
END.
