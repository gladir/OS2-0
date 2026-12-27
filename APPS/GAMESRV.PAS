{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: GAMESRV - Serveur de jeux d'OS2-Zero (dossier Outils
                reseau) : comptes des joueurs (mot de passe ou clef
                d'acces), salons de jeu, relais en temps reel des paquets
                de deux joueurs (ou plus) a distance, statistiques et
                trophees cumules de plusieurs postes (GAMERS.DLL),
                classements ; fenetre de Presentation Manager a l'arbre.
}

Program GameSrv;

{$R-,S-,I-}

{ Compilation : OS2PC GAMESRV.PAS GAMESRV.EXE

  Serveur de jeux d'OS2-Zero (groupe Outils reseau du bureau). Tout le
  code est ici : le protocole GNP/1 (Game Network Protocol d'OS2-Zero),
  les comptes, les salons, le relais des paquets, les statistiques
  cumulees et la fenetre de PM. Les jeux s'y connectent par GAMENET.DLL
  (DLL/GAMENET.PAS : boite de connexion, envoi et reception des paquets).

    GAMESRV               fenetre du serveur (menus deroulants d'OS/2,
                          arbre a gauche, panneau a droite) ;
    GAMESRV /START        la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS2-Zero ; le programme attend alors le
                          bureau) ;
    GAMESRV /MIN          fenetre reduite (avec /START) ;
    GAMESRV /PORT:n       port d'ecoute (7700 par defaut), pour cette fois ;
    GAMESRV /ADDUSER:nom /PASSWORD:motdepasse
                          cree ou change un compte puis quitte ;
    GAMESRV /ADDKEY:nom [/KEYDIR:dossier]
                          cree un compte a clef d'acces et ecrit la clef
                          (nom.GSK) puis quitte ;
    GAMESRV /DELUSER:nom  supprime un compte puis quitte ;
    GAMESRV /SELFTEST     verifie SHA-256, HMAC, PBKDF2 et la preuve
                          d'authentification (resultat sur la sortie) ;
    GAMESRV /?            aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est une tache (fil d'execution) du programme et s'arrete avec lui ;
  fermer la fenetre arrete le serveur de jeux, il faut relancer
  l'application pour qu'il revienne.

  Fluidite : la tache du serveur attend le reseau dans bsdselect
  (TCPIP32 : scrutation puis DosSleep entre deux essais) avec un delai de
  50 ms ; tout est non bloquant (accept, recv, send) ; aucune boucle de
  calcul longue : un paquet de jeu est relaye tel quel, les preuves
  d'authentification ne coutent que trois HMAC-SHA-256 au serveur (le
  PBKDF2 est fait une fois, a la creation du compte) ; tampons fixes par
  connexion (2 Ko en reception, 8 Ko en emission) : la memoire du serveur
  ne grandit pas ; debit limite par joueur (paquets par seconde) ; un
  client trop lent perd des paquets de jeu au lieu de ralentir les
  autres ; la fenetre se redessine au plus une fois par seconde.

  Protocole GNP/1 (TCP, port 7700 par defaut) : trame = type (1 octet),
  longueur (2 octets, petit-boutiste), donnees (1024 octets au plus).
  Entiers petit-boutistes, chaines = longueur (1 octet) + caracteres.

    client -> serveur                     serveur -> client
    01 HELLO  'GNP1', version, compte,    81 CHALLENGE nonce, sel, tours,
              jeu, poste, nonce client                 sorte (0 mot de passe,
                                                       1 clef, 2 invite)
    02 AUTH   preuve (32 octets)          82 WELCOME  signature du serveur,
                                                      session, nom, message
                                          83 DENIED   code, raison
    05 PING   (renvoye tel quel)          85 PONG
    06 SPONG  (reponse a SPING)           86 SPING    (mesure du ping)
    10 LIST   jeu                         90 ROOMS    salons
    11 CREATE jeu, nom, joueurs max       91 JOINED   salon, place, max
    12 JOIN   salon                       92 ROOMSTATE joueurs du salon
    13 QUICK  jeu, joueurs max            93 PEERLEFT place
    14 LEAVE                              94 START    graine, place,
    15 GO     (l'hote demarre tot)                    nombre, noms
    20 DATA   destinataire (255 : tous),  A0 DATA     expediteur, donnees
              donnees (relayees)
    21 RESULT pointage, issue             9F ERROR    code, texte
    22 STATS  0 debut, 1 morceau, 2 fin   A2 STATSOK  lignes recues
    23 CHAT   texte                       A3 CHAT     expediteur, texte
    24 TOP    jeu                         A4 TOP      classement du jeu
    0F BYE                                8F BYE      raison

  Authentification (dans l'esprit de SCRAM-SHA-256, RFC 5802/7677) : le
  mot de passe ne passe jamais sur le reseau et n'est jamais enregistre.
    SaltedPassword = PBKDF2-HMAC-SHA-256(mot de passe, sel, tours)
                     (compte a clef d'acces : la clef de 32 octets)
    ClientKey = HMAC(SaltedPassword, 'Client Key')
    StoredKey = SHA-256(ClientKey)      (garde par le serveur)
    ServerKey = HMAC(SaltedPassword, 'Server Key')  (garde par le serveur)
    AuthMsg   = 'GNP1' compte #0 nonce client nonce serveur jeu
    preuve    = ClientKey XOR HMAC(StoredKey, AuthMsg)
    signature = HMAC(ServerKey, AuthMsg)  (le client verifie le serveur)
  Le serveur retrouve ClientKey et compare SHA-256(ClientKey) a StoredKey
  en temps constant. Un compte inconnu recoit un sel stable (HMAC du
  secret du serveur) : on ne devine pas quels comptes existent. Cinq
  echecs d'une adresse la verrouillent 5 minutes ; 20 s pour
  s'authentifier.

  Fichiers : C:\GAMESRV\GAMESRV.CFG (reglages), GAMESRV.USR (comptes),
  GAMESRV.KEY (secret du serveur, cree au premier demarrage, jamais
  affiche), GAMESRV.LOG (journal), MATCHES.TXT (parties en ligne),
  STATS\*.TXT (statistiques envoyees par les postes, exportees de
  GAMERS.DLL), CLEFS\*.GSK (clefs d'acces creees) ; D:\GAMESRV si C:
  n'est pas accessible en ecriture (CD-ROM d'OS2-Zero).

  Salons : de 2 a 8 places (8 depuis la demande 231, pour Lorenzo
  Kart) ; le serveur ne lit jamais les donnees d'un jeu : c'est le poste
  de l'hote du salon qui fait autorite (Hockey, ZeroSpace, Immopolis,
  Lorenzo Kart : l'hote simule, les autres envoient leurs commandes),
  le serveur relaie, compte et classe. La liste des salons ouverts
  (LIST -> ROOMS) est affichee par la boite "Jouer en ligne" de
  GAMENET.DLL (GnLobbyEx).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 7700;
  MaxConn = 32;
  MaxRooms = 32;
  MaxPl = 8;                 { places d'un salon (2 a 8 : Lorenzo Kart ; 6 : Immopolis) }
  MaxUsers = 64;
  MaxIpTrack = 32;
  MaxFrame = 1024;
  RxCap = 2048;
  TxCap = 8192;
  PwIter = 4096;
  Crlf = #13#10;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;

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
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosCopy(PSrc, PDst, Opt : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KSesCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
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

{ --- liste des fichiers d'un repertoire (noms seulement) --- }

Var
  {$IFDEF OS2PC}
  FindH : LongInt;
  FindBuf : Array[0..1023] Of Byte;
  {$ELSE}
  FindRec : SearchRec;
  {$ENDIF}

Function PFindFirst(Spec : String; Var Nm : String) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt;
Begin
  PFindFirst := False;
  FindH := -1; N := 1;
  If DosFindFirst(Z(Spec), LongInt(@FindH), 1, LongInt(@FindBuf), 1024, LongInt(@N), 1) <> 0 Then Exit;
  Nm := '';
  For N := 0 To FindBuf[28] - 1 Do Nm := Nm + Chr(FindBuf[29 + N]);
  PFindFirst := True;
End;
{$ELSE}
Var K : LongInt;
Begin
  For K := 1 To Length(Spec) Do If Spec[K] = '\' Then Spec[K] := '/';
  FindFirst(Spec, AnyFile And Not Directory, FindRec);
  PFindFirst := DosError = 0;
  Nm := FindRec.Name;
End;
{$ENDIF}

Function PFindNext(Var Nm : String) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt;
Begin
  PFindNext := False;
  N := 1;
  If DosFindNext(FindH, LongInt(@FindBuf), 1024, LongInt(@N)) <> 0 Then Exit;
  Nm := '';
  For N := 0 To FindBuf[28] - 1 Do Nm := Nm + Chr(FindBuf[29 + N]);
  PFindNext := True;
End;
{$ELSE}
Begin
  FindNext(FindRec);
  PFindNext := DosError = 0;
  Nm := FindRec.Name;
End;
{$ENDIF}

Procedure PFindClose;
Begin
  {$IFDEF OS2PC}
  If FindH <> -1 Then Dummy := DosFindClose(FindH);
  FindH := -1;
  {$ELSE}
  FindClose(FindRec);
  {$ENDIF}
End;

{ --- sockets --- }

Var
  MyIpAddr : LongInt;

Function PNetInit : Boolean;
Begin
  {$IFDEF OS2PC}
  PNetInit := Sock_Init = 0;
  { gethostid : ordre du reseau (premier octet en premier) }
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
{ Cryptographie : SHA-256, HMAC, PBKDF2 (reprises du Serveur SSH)       }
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

Type
  TSha = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TB32 = Array[0..31] Of Byte;
  TBlk = Array[0..15] Of Byte;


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

{ --- AES-128 (chiffrement seulement : mode compteur de GCM) --- }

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

Procedure HmacPre(K : PBytes; KN : LongInt; Var Ci, Co : TSha);
Var Kb : Array[0..63] Of Byte; I : LongInt; T : TB32;
Begin
  For I := 0 To 63 Do Kb[I] := 0;
  If KN > 64 Then
  Begin
    Sha256(K, KN, T);
    For I := 0 To 31 Do Kb[I] := T[I];
  End
  Else
    For I := 0 To KN - 1 Do Kb[I] := K^[I];
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36;
  ShaInit(Ci);
  ShaUpd(Ci, @Kb, 64);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;
  ShaInit(Co);
  ShaUpd(Co, @Kb, 64);
  For I := 0 To 63 Do Kb[I] := 0;
End;

Procedure HmacRun(Var Ci, Co : TSha; M : PBytes; MN : LongInt; Var Out_ : TB32);
Var C : TSha; T : TB32;
Begin
  C := Ci;
  ShaUpd(C, M, MN);
  ShaFinal(C, T);
  C := Co;
  ShaUpd(C, @T, 32);
  ShaFinal(C, Out_);
End;

{ PBKDF2-HMAC-SHA-256, un bloc de 32 octets (RFC 8018) }
Procedure Pbkdf2(Pw : String; Salt : PBytes; SaltN, Iter : LongInt; Var Out_ : TB32);
Var Ci, Co : TSha; U, T : TB32; B : Array[0..67] Of Byte; I, J : LongInt;
Begin
  HmacPre(@Pw[1], Length(Pw), Ci, Co);
  For I := 0 To SaltN - 1 Do B[I] := Salt^[I];
  B[SaltN] := 0; B[SaltN + 1] := 0; B[SaltN + 2] := 0; B[SaltN + 3] := 1;
  HmacRun(Ci, Co, @B, SaltN + 4, U);
  T := U;
  For I := 2 To Iter Do
  Begin
    HmacRun(Ci, Co, @U, 32, U);
    For J := 0 To 31 Do T[J] := T[J] Xor U[J];
  End;
  Out_ := T;
  For J := 0 To 31 Do
  Begin
    T[J] := 0; U[J] := 0;
  End;
End;

{ ==================================================================== }
{ Donnees du serveur                                                    }
{ ==================================================================== }

Const
  { trames du client }
  mHello = $01; mAuth = $02; mPing = $05; mSPong = $06; mBye = $0F;
  mList = $10; mCreate = $11; mJoin = $12; mQuick = $13; mLeave = $14; mGo = $15;
  mData = $20; mResult = $21; mStats = $22; mChat = $23; mTop = $24;
  { trames du serveur }
  rChallenge = $81; rWelcome = $82; rDenied = $83; rPong = $85; rSPing = $86; rBye = $8F;
  rRooms = $90; rJoined = $91; rRoomState = $92; rPeerLeft = $93; rStart = $94; rError = $9F;
  rData = $A0; rStatsOk = $A2; rChat = $A3; rTop = $A4;
  { etats d'une connexion }
  csFree = 0; csHello = 1; csAuth = 2; csReady = 3;
  { refus }
  dBadAuth = 1; dLocked = 2; dFull = 3; dVersion = 4; dDisabled = 5; dTimeout = 7; dBadName = 8;
  { commandes de la fenetre vers la tache du serveur }
  qKick = 1; qCloseRoom = 2; qBroadcast = 3; qKickUser = 4;
  MaxMatch = 64;
  MaxRate = 256;
  MaxAgg = 512;
  MaxTro = 512;
  HistN = 60;

Type
  TConn = Record
    State, Sock, Ip, T0, TLast, TPing, PingMs, PingSeq : LongInt;
    User : String[32];
    UIdx, Kind : LongInt;              { Kind : 0 mot de passe, 1 clef, 2 invite }
    Game : String[16];
    Station : String[32];
    Room, Slot, Ver : LongInt;
    CNonce, SNonce : TBlk;
    RxLen, TxLen : LongInt;
    BIn, BOut, PIn, POut, Drop : LongInt;
    RateN, Abuse : LongInt;
    StH, StN : LongInt;                { envoi des statistiques }
    StPath : String[200];
  End;
  TRoom = Record
    Used : Boolean;
    Id, MaxN, N, State, Seed, T0, TStart, Pkts, Bytes, Host, Games : LongInt;
    Game : String[16];
    Name : String[32];
    Conn : Array[0..MaxPl - 1] Of LongInt;
    PName : Array[0..MaxPl - 1] Of String[32];
    PKind, Score, Res, Ready : Array[0..MaxPl - 1] Of LongInt;
    SName : Array[0..MaxPl - 1] Of String[32];   { joueurs au depart de la partie }
    SKind : Array[0..MaxPl - 1] Of LongInt;
    SN : LongInt;
  End;

Var
  DataDir : String[200];
  { reglages }
  CfgPort, CfgMaxConn, CfgMaxRooms, CfgRate, CfgIdle, CfgMaxFail, CfgLockMin : LongInt;
  CfgGuests, CfgPwAuth, CfgLog : Boolean;
  CfgName : String[40];
  CfgMotd : String[100];
  { comptes }
  NUsers : LongInt;
  UName : Array[0..MaxUsers - 1] Of String[32];
  UKind, UIter, ULocked, UCreated, ULast, UGames, UWins : Array[0..MaxUsers - 1] Of LongInt;
  USalt : Array[0..MaxUsers - 1] Of TBlk;
  UStored, UServer : Array[0..MaxUsers - 1] Of TB32;
  UsersDirty : Boolean;
  SrvSecret : TB32;
  { verrouillage des adresses }
  FailIp, FailN, FailT : Array[0..MaxIpTrack - 1] Of LongInt;
  { connexions et salons }
  Conns : Array[0..MaxConn - 1] Of TConn;
  Rx : Array[0..MaxConn - 1, 0..RxCap - 1] Of Byte;
  Tx : Array[0..MaxConn - 1, 0..TxCap - 1] Of Byte;
  Rooms : Array[0..MaxRooms - 1] Of TRoom;
  NextRoomId, NextSess : LongInt;
  { parties en ligne (les plus recentes) et cotes }
  MatchN, MatchSeq : LongInt;
  MT, MDur, MNb : Array[0..MaxMatch - 1] Of LongInt;
  MGame : Array[0..MaxMatch - 1] Of String[16];
  MP1, MP2 : Array[0..MaxMatch - 1] Of String[32];
  MS1, MS2, MR1, MR2 : Array[0..MaxMatch - 1] Of LongInt;
  RN : LongInt;
  RName : Array[0..MaxRate - 1] Of String[32];
  RGame : Array[0..MaxRate - 1] Of String[16];
  RElo, RW, RL, RD : Array[0..MaxRate - 1] Of LongInt;
  { serveur }
  SrvRun, SrvStop, NetOk : Boolean;
  SrvMsg : String;
  SrvPort, SrvListen, SrvT0, LastHouse, SrvTid : LongInt;
  { compteurs }
  StConn, StAuthOk, StAuthFail, StRefused, StMatches, StPkt, StDropped, StStats : LongInt;
  StBytesIn, StBytesOut : LongInt;
  SecIn, SecOut, SecPkt, BusyMs : LongInt;
  HistIn, HistOut, HistPkt, HistConn, HistLoad : Array[0..HistN - 1] Of LongInt;
  HistPos : LongInt;
  StatsDirty : Boolean;
  { journal }
  LogRing : Array[0..199] Of String[110];
  LogSeq : LongInt;
  { commandes de la fenetre }
  QOp, QArg : Array[0..15] Of LongInt;
  QTxt : Array[0..15] Of String[100];
  QHead, QTail : LongInt;
  { trame en construction (tache du serveur seulement) }
  Ob : Array[0..MaxFrame + 15] Of Byte;
  OLen : LongInt;
  { trame recue }
  IBase : PBytes;
  ILen, IPos : LongInt;
  IBad : Boolean;

{ ==================================================================== }
{ Repertoire, journal, reglages                                         }
{ ==================================================================== }

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('GAMESRV_DIR');
  If T <> '' Then DataDir := T
  Else
  Begin
    {$IFDEF OS2PC}
    DataDir := 'C:\GAMESRV';
    If Not PIsDir(DataDir) Then PMkDir(DataDir);
    If POpenWrite(DataDir + '\GAMESRV.TMP', False, H) Then
    Begin
      PClose(H);
      Dummy := Ord(PDelete(DataDir + '\GAMESRV.TMP'));
    End
    Else DataDir := 'D:\GAMESRV';
    {$ELSE}
    DataDir := 'gamedata';
    H := 0;
    {$ENDIF}
  End;
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  If Not PIsDir(DataDir + '\STATS') Then PMkDir(DataDir + '\STATS');
  If Not PIsDir(DataDir + '\CLEFS') Then PMkDir(DataDir + '\CLEFS');
End;

{ texte venu du reseau, rendu inoffensif }
Function Clean(S : String) : String;
Var K : LongInt;
Begin
  If Length(S) > 60 Then S := Copy(S, 1, 60);
  For K := 1 To Length(S) Do
    If (Ord(S[K]) < 32) Or (Ord(S[K]) = 127) Then S[K] := '?';
  Clean := S;
End;

Procedure LogMsg(S : String);
Var H : LongInt; L : String;
Begin
  L := NowStr + ' ' + S;
  LogRing[LogSeq Mod 200] := Copy(L, 1, 110);
  Inc(LogSeq);
  {$IFNDEF OS2PC}
  WriteLn(L);
  Flush(Output);
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Then Exit;
  If POpenWrite(DataDir + '\GAMESRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgMaxConn := MaxConn; CfgMaxRooms := MaxRooms; CfgRate := 120; CfgIdle := 120;
  CfgMaxFail := 5; CfgLockMin := 5; CfgGuests := False; CfgPwAuth := True; CfgLog := True;
  CfgName := 'Serveur de jeux OS2-Zero';
  CfgMotd := 'Bienvenue ! Bonne partie.';
End;

Procedure CfgLoad;
Var B : TBuf; K, P : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\GAMESRV.CFG', B, 65536) Then Exit;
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
        Else If Key = 'MAXCONNECTIONS' Then CfgMaxConn := SVal(V, MaxConn)
        Else If Key = 'MAXROOMS' Then CfgMaxRooms := SVal(V, MaxRooms)
        Else If Key = 'PACKETSPERSECOND' Then CfgRate := SVal(V, 120)
        Else If Key = 'IDLESECONDS' Then CfgIdle := SVal(V, 120)
        Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
        Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 5)
        Else If Key = 'GUESTS' Then CfgGuests := V = '1'
        Else If Key = 'PASSWORDAUTH' Then CfgPwAuth := V <> '0'
        Else If Key = 'LOG' Then CfgLog := V <> '0'
        Else If Key = 'NAME' Then CfgName := Copy(Clean(V), 1, 40)
        Else If Key = 'MOTD' Then CfgMotd := Copy(V, 1, 100);
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgMaxConn < 1) Or (CfgMaxConn > MaxConn) Then CfgMaxConn := MaxConn;
  If (CfgMaxRooms < 1) Or (CfgMaxRooms > MaxRooms) Then CfgMaxRooms := MaxRooms;
  If (CfgRate < 10) Or (CfgRate > 1000) Then CfgRate := 120;
  If (CfgIdle < 15) Or (CfgIdle > 3600) Then CfgIdle := 120;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur de jeux d''OS2-Zero (GAMESRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'Name=' + CfgName + Crlf);
  BufAdd(B, 'Motd=' + CfgMotd + Crlf);
  BufAdd(B, 'MaxConnections=' + IStr(CfgMaxConn) + Crlf);
  BufAdd(B, 'MaxRooms=' + IStr(CfgMaxRooms) + Crlf);
  BufAdd(B, 'PacketsPerSecond=' + IStr(CfgRate) + Crlf);
  BufAdd(B, 'IdleSeconds=' + IStr(CfgIdle) + Crlf);
  BufAdd(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufAdd(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufAdd(B, 'Guests=' + IStr(Ord(CfgGuests)) + Crlf);
  BufAdd(B, 'PasswordAuth=' + IStr(Ord(CfgPwAuth)) + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := WriteFileBuf(DataDir + '\GAMESRV.CFG', B.P, B.Len);
  BufFree(B);
End;

{ ==================================================================== }
{ Hexadecimal, secret du serveur                                        }
{ ==================================================================== }

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (UpCase(C) >= 'A') And (UpCase(C) <= 'F') Then HexVal := Ord(UpCase(C)) - 55
  Else HexVal := -1;
End;

Function HexOf(P : PBytes; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do S := S + HexB(P^[K]);
  HexOf := UpStr(S);
End;

Function HexTo(S : String; I : LongInt; P : PBytes; N : LongInt) : Boolean;
Var J, A, C : LongInt;
Begin
  HexTo := False;
  If Length(S) < I + N * 2 - 1 Then Exit;
  For J := 0 To N - 1 Do
  Begin
    A := HexVal(S[I + J * 2]); C := HexVal(S[I + 1 + J * 2]);
    If (A < 0) Or (C < 0) Then Exit;
    P^[J] := A * 16 + C;
  End;
  HexTo := True;
End;

{ secret du serveur (sels des comptes inconnus) : cree au premier
  demarrage, jamais affiche ni journalise }
Procedure SecretLoad;
Var B : TBuf; S : String; K : LongInt; Ok : Boolean;
Begin
  Ok := False;
  If ReadFileBuf(DataDir + '\GAMESRV.KEY', B, 4096) Then
  Begin
    S := '';
    For K := 0 To B.Len - 1 Do
      If (Length(S) < 200) And (HexVal(Chr(B.P^[K])) >= 0) Then S := S + Chr(B.P^[K]);
    Ok := (Length(S) >= 64) And HexTo(S, 1, @SrvSecret, 32);
    BufFree(B);
  End;
  If Not Ok Then
  Begin
    RandFill(@SrvSecret, 32);
    S := HexOf(@SrvSecret, 32) + Crlf;
    Dummy := Ord(WriteFileBuf(DataDir + '\GAMESRV.KEY', @S[1], Length(S)));
    FillChar(S, SizeOf(S), 0);
  End;
End;

{ ==================================================================== }
{ Comptes (GAMESRV.USR)                                                 }
{ nom:sorte:tours:sel:StoredKey:ServerKey:bloque:cree:derniere:parties:  }
{ victoires                                                             }
{ ==================================================================== }

Function Field_(Var S : String) : String;
Var P : LongInt;
Begin
  P := Pos(':', S);
  If P = 0 Then
  Begin
    Field_ := S; S := '';
  End
  Else
  Begin
    Field_ := Copy(S, 1, P - 1);
    Delete(S, 1, P);
  End;
End;

Procedure UsersLoad;
Var B : TBuf; K, U : LongInt; L, R : String;
Begin
  NUsers := 0;
  If Not ReadFileBuf(DataDir + '\GAMESRV.USR', B, 262144) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      If (L <> '') And (L[1] <> ';') And (NUsers < MaxUsers) Then
      Begin
        R := L; U := NUsers;
        UName[U] := Copy(Field_(R), 1, 32);
        UKind[U] := SVal(Field_(R), -1);
        UIter[U] := SVal(Field_(R), -1);
        If HexTo(Field_(R), 1, @USalt[U], 16) Then
          If HexTo(Field_(R), 1, @UStored[U], 32) Then
            If HexTo(Field_(R), 1, @UServer[U], 32) Then
              If (UName[U] <> '') And ((UKind[U] = 0) Or (UKind[U] = 1)) And (UIter[U] >= 0) Then
              Begin
                ULocked[U] := SVal(Field_(R), 0);
                UCreated[U] := SVal(Field_(R), 0);
                ULast[U] := SVal(Field_(R), 0);
                UGames[U] := SVal(Field_(R), 0);
                UWins[U] := SVal(Field_(R), 0);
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
  BufAdd(B, '; comptes du Serveur de jeux : nom:sorte(0 mot de passe, 1 clef):tours:sel:StoredKey:ServerKey:' +
            'bloque:cree:derniere connexion:parties:victoires' + Crlf);
  For K := 0 To NUsers - 1 Do
  Begin
    BufAdd(B, UName[K] + ':' + IStr(UKind[K]) + ':' + IStr(UIter[K]) + ':' + HexOf(@USalt[K], 16) + ':');
    BufAdd(B, HexOf(@UStored[K], 32) + ':' + HexOf(@UServer[K], 32) + ':');
    BufAdd(B, IStr(ULocked[K]) + ':' + IStr(UCreated[K]) + ':' + IStr(ULast[K]) + ':' + IStr(UGames[K]) + ':' +
              IStr(UWins[K]) + Crlf);
  End;
  UsersSave := WriteFileBuf(DataDir + '\GAMESRV.USR', B.P, B.Len);
  BufFree(B);
  UsersDirty := False;
End;

Function UserFind(S : String) : LongInt;
Var K : LongInt;
Begin
  UserFind := -1;
  S := UpStr(S);
  For K := 0 To NUsers - 1 Do If UpStr(UName[K]) = S Then UserFind := K;
End;

{ nom : 1 a 32 caracteres, lettres sans accents, chiffres, . _ - ;
  commence par une lettre ou un chiffre }
Function UserNameOk(S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 32);
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-']) Then Ok := False;
  If Ok Then Ok := S[1] In ['A'..'Z', 'a'..'z', '0'..'9'];
  UserNameOk := Ok;
End;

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

{ StoredKey et ServerKey a partir de SaltedPassword }
Procedure DeriveKeys(Var Sp : TB32; Var Stored, Server : TB32);
Var S : String; Ck : TB32;
Begin
  S := 'Client Key';
  Hmac(@Sp, 32, @S[1], Length(S), Ck);
  Sha256(@Ck, 32, Stored);
  S := 'Server Key';
  Hmac(@Sp, 32, @S[1], Length(S), Server);
  FillChar(Ck, 32, 0);
End;

Function UserSlot(Nm : String; Var K : LongInt) : String;
Begin
  UserSlot := '';
  If Not UserNameOk(Nm) Then
  Begin
    UserSlot := 'Nom de joueur invalide : 1 '#133' 32 caract'#138'res, lettres sans accents, chiffres, . _ - ' +
                '(commence par une lettre ou un chiffre).';
    Exit;
  End;
  K := UserFind(Nm);
  If K < 0 Then
  Begin
    If NUsers >= MaxUsers Then
    Begin
      UserSlot := 'Trop de comptes (' + IStr(MaxUsers) + ' au plus).';
      Exit;
    End;
    K := NUsers;
    UCreated[K] := NowUnix; ULast[K] := 0; UGames[K] := 0; UWins[K] := 0; ULocked[K] := 0;
    Inc(NUsers);
  End;
  UName[K] := Nm;
End;

{ creer ou changer un compte a mot de passe ; rend '' ou la raison }
Function UserSetPw(Nm, Pw : String) : String;
Var K : LongInt; S : String; Sp : TB32;
Begin
  Nm := Trim(Nm);
  S := PasswordProblem(Pw);
  If S = '' Then S := UserSlot(Nm, K);
  UserSetPw := S;
  If S <> '' Then Exit;
  UKind[K] := 0; UIter[K] := PwIter;
  RandFill(@USalt[K], 16);
  Pbkdf2(Pw, @USalt[K], 16, PwIter, Sp);
  DeriveKeys(Sp, UStored[K], UServer[K]);
  FillChar(Sp, 32, 0);
  If Not UsersSave Then UserSetPw := 'Impossible d''enregistrer ' + DataDir + '\GAMESRV.USR.'
  Else LogMsg('Compte ' + Nm + ' enregistr'#130' (mot de passe).');
End;

{ creer un compte a clef d'acces (ou changer sa clef) ; Key recoit la
  clef (32 octets) a remettre au joueur ; rend '' ou la raison }
Function UserNewKey(Nm : String; Var Key : TB32) : String;
Var K : LongInt; S : String;
Begin
  Nm := Trim(Nm);
  S := UserSlot(Nm, K);
  UserNewKey := S;
  If S <> '' Then Exit;
  RandFill(@Key, 32);
  UKind[K] := 1; UIter[K] := 0;
  FillChar(USalt[K], 16, 0);
  DeriveKeys(Key, UStored[K], UServer[K]);
  If Not UsersSave Then UserNewKey := 'Impossible d''enregistrer ' + DataDir + '\GAMESRV.USR.'
  Else LogMsg('Compte ' + Nm + ' enregistr'#130' (clef d''acc'#138's).');
End;

Function UserDel(Nm : String) : Boolean;
Var K, J : LongInt;
Begin
  UserDel := False;
  K := UserFind(Trim(Nm));
  If K < 0 Then Exit;
  For J := K To NUsers - 2 Do
  Begin
    UName[J] := UName[J + 1]; UKind[J] := UKind[J + 1]; UIter[J] := UIter[J + 1]; USalt[J] := USalt[J + 1];
    UStored[J] := UStored[J + 1]; UServer[J] := UServer[J + 1]; ULocked[J] := ULocked[J + 1];
    UCreated[J] := UCreated[J + 1]; ULast[J] := ULast[J + 1]; UGames[J] := UGames[J + 1]; UWins[J] := UWins[J + 1];
  End;
  Dec(NUsers);
  UserDel := UsersSave;
  LogMsg('Compte ' + Trim(Nm) + ' supprim'#130'.');
End;

{ fichier de clef d'acces a copier sur le poste du joueur ; rend son
  chemin ('' : echec) }
Function KeyFileWrite(Nm : String; Var Key : TB32; Dir : String) : String;
Var B : TBuf; F : String; K : LongInt;
Begin
  KeyFileWrite := '';
  If Dir = '' Then Dir := DataDir + '\CLEFS';
  While (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Do Delete(Dir, Length(Dir), 1);
  F := '';
  For K := 1 To Length(Nm) Do
    If (Length(F) < 8) And (Nm[K] In ['A'..'Z', 'a'..'z', '0'..'9', '_', '-']) Then F := F + UpCase(Nm[K]);
  If F = '' Then F := 'JOUEUR';
  F := Dir + '\' + F + '.GSK';
  BufInit(B);
  BufAdd(B, '; Clef d''acces du Serveur de jeux d''OS2-Zero : gardez ce fichier secret.' + Crlf);
  BufAdd(B, '; Copiez-le sur le poste du joueur ; la boite "Jouer en ligne" des jeux' + Crlf);
  BufAdd(B, '; le lit (Fichier de clef). Quiconque a ce fichier peut jouer sous ce nom.' + Crlf);
  BufAdd(B, '[GAMENET 1]' + Crlf);
  If MyIpAddr <> 0 Then BufAdd(B, 'SERVEUR=' + IpStr(MyIpAddr) + Crlf);
  BufAdd(B, 'PORT=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'COMPTE=' + Nm + Crlf);
  BufAdd(B, 'CLEF=' + HexOf(@Key, 32) + Crlf);
  If WriteFileBuf(F, B.P, B.Len) Then KeyFileWrite := F;
  BufFree(B);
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

{ ==================================================================== }
{ Cotes (Elo, par jeu) et parties en ligne (MATCHES.TXT)                }
{ ==================================================================== }

Function RateIdx(Nm, Gm : String) : LongInt;
Var K : LongInt; U, G : String;
Begin
  RateIdx := -1;
  U := UpStr(Nm); G := UpStr(Gm);
  For K := 0 To RN - 1 Do
    If (UpStr(RName[K]) = U) And (UpStr(RGame[K]) = G) Then
    Begin
      RateIdx := K;
      Exit;
    End;
  If RN >= MaxRate Then Exit;
  RName[RN] := Nm; RGame[RN] := Gm; RElo[RN] := 1200; RW[RN] := 0; RL[RN] := 0; RD[RN] := 0;
  RateIdx := RN;
  Inc(RN);
End;

{ esperance de A contre B (sur 1000) }
Function Expect(Ra, Rb : LongInt) : LongInt;
Var D : LongInt; E : Real;
Begin
  D := Rb - Ra;
  If D > 800 Then D := 800;
  If D < -800 Then D := -800;
  E := 1.0 / (1.0 + Exp(Ln(10.0) * D / 400.0));
  Expect := Round(E * 1000.0);
End;

{ A contre B : R 1 A gagne, 0 B gagne, 2 nul }
Procedure RateGame(A, B, Gm : String; R : LongInt);
Var Ia, Ib, Ea, Sa, Da : LongInt;
Begin
  Ia := RateIdx(A, Gm); Ib := RateIdx(B, Gm);
  If (Ia < 0) Or (Ib < 0) Then Exit;
  Ea := Expect(RElo[Ia], RElo[Ib]);
  If R = 1 Then Sa := 1000 Else If R = 0 Then Sa := 0 Else Sa := 500;
  Da := (32 * (Sa - Ea)) Div 1000;
  RElo[Ia] := RElo[Ia] + Da; RElo[Ib] := RElo[Ib] - Da;
  If RElo[Ia] < 100 Then RElo[Ia] := 100;
  If RElo[Ib] < 100 Then RElo[Ib] := 100;
  If R = 1 Then
  Begin
    Inc(RW[Ia]); Inc(RL[Ib]);
  End
  Else If R = 0 Then
  Begin
    Inc(RL[Ia]); Inc(RW[Ib]);
  End
  Else
  Begin
    Inc(RD[Ia]); Inc(RD[Ib]);
  End;
End;

Procedure MatchRemember(T, Dur, Nb : LongInt; Gm, P1, P2 : String; S1, S2, R1, R2 : LongInt);
Var I : LongInt;
Begin
  I := MatchSeq Mod MaxMatch;
  MT[I] := T; MDur[I] := Dur; MNb[I] := Nb; MGame[I] := Gm; MP1[I] := P1; MP2[I] := P2;
  MS1[I] := S1; MS2[I] := S2; MR1[I] := R1; MR2[I] := R2;
  Inc(MatchSeq);
  If MatchN < MaxMatch Then Inc(MatchN);
End;

{ ligne de MATCHES.TXT : date unix|jeu|joueurs|duree|nom1|pointage1|issue1|
  nom2|pointage2|issue2 (issue : 1 gagne, 0 perdu, 2 nul ; joueur 2 vide
  pour une partie de plus de deux joueurs : seul le gagnant est note) }
Function MatchSplit(Var S : String) : String;
Var P : LongInt;
Begin
  P := Pos('|', S);
  If P = 0 Then
  Begin
    MatchSplit := S; S := '';
  End
  Else
  Begin
    MatchSplit := Copy(S, 1, P - 1);
    Delete(S, 1, P);
  End;
End;

Procedure MatchesLoad;
Var B : TBuf; K, T, Dur, Nb, S1, S2, R1, R2 : LongInt; L, R, Gm, P1, P2 : String;
Begin
  MatchN := 0; MatchSeq := 0; RN := 0;
  If Not ReadFileBuf(DataDir + '\MATCHES.TXT', B, 4194304) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      If (L <> '') And (L[1] <> ';') Then
      Begin
        R := L;
        T := SVal(MatchSplit(R), 0); Gm := Copy(MatchSplit(R), 1, 16); Nb := SVal(MatchSplit(R), 2);
        Dur := SVal(MatchSplit(R), 0);
        P1 := Copy(MatchSplit(R), 1, 32); S1 := SVal(MatchSplit(R), 0); R1 := SVal(MatchSplit(R), 0);
        P2 := Copy(MatchSplit(R), 1, 32); S2 := SVal(MatchSplit(R), 0); R2 := SVal(MatchSplit(R), 0);
        If (Gm <> '') And (P1 <> '') Then
        Begin
          MatchRemember(T, Dur, Nb, Gm, P1, P2, S1, S2, R1, R2);
          If (P2 <> '') And (P2[1] <> '*') And (P1[1] <> '*') Then RateGame(P1, P2, Gm, R1);
        End;
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
End;

Procedure MatchSave(T, Dur, Nb : LongInt; Gm, P1, P2 : String; S1, S2, R1, R2 : LongInt);
Var H : LongInt; L : String;
Begin
  L := IStr(T) + '|' + Gm + '|' + IStr(Nb) + '|' + IStr(Dur) + '|' + P1 + '|' + IStr(S1) + '|' + IStr(R1) + '|' +
       P2 + '|' + IStr(S2) + '|' + IStr(R2) + Crlf;
  If POpenWrite(DataDir + '\MATCHES.TXT', True, H) Then
  Begin
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

{ ==================================================================== }
{ Trames                                                                }
{ ==================================================================== }

Procedure OInit(T : LongInt);
Begin
  Ob[0] := T; Ob[1] := 0; Ob[2] := 0;
  OLen := 3;
End;

Procedure OB_(V : LongInt);
Begin
  If OLen < MaxFrame + 3 Then
  Begin
    Ob[OLen] := V And 255;
    Inc(OLen);
  End;
End;

Procedure O16(V : LongInt);
Begin
  OB_(V); OB_(V Shr 8);
End;

Procedure O32(V : LongInt);
Begin
  OB_(V); OB_(V Shr 8); OB_(V Shr 16); OB_(V Shr 24);
End;

Procedure OStr(S : String);
Var K : LongInt;
Begin
  OB_(Length(S));
  For K := 1 To Length(S) Do OB_(Ord(S[K]));
End;

Procedure OBytes(P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do OB_(P^[K]);
End;

Function IB : LongInt;
Begin
  If IPos < ILen Then
  Begin
    IB := IBase^[IPos];
    Inc(IPos);
  End
  Else
  Begin
    IB := 0;
    IBad := True;
  End;
End;

Function I16 : LongInt;
Var A : LongInt;
Begin
  A := IB;
  I16 := A Or (IB Shl 8);
End;

Function I32 : LongInt;
Var A, B, C : LongInt;
Begin
  A := IB; B := IB; C := IB;
  I32 := A Or (B Shl 8) Or (C Shl 16) Or (IB Shl 24);
End;

Function IStrG(Max : LongInt) : String;
Var N, K : LongInt; S : String;
Begin
  N := IB; S := '';
  For K := 1 To N Do
    If Length(S) < Max Then S := S + Chr(IB) Else Dummy := IB;
  IStrG := S;
End;

Procedure ConnClose(C : LongInt; Why : String); Forward;

{ vider le tampon d'emission (autant que la pile TCP en prend) }
Procedure Flush(C : LongInt);
Var N : LongInt;
Begin
  With Conns[C] Do
    While TxLen > 0 Do
    Begin
      N := PSend(Sock, @Tx[C, 0], TxLen);
      If N < 0 Then
      Begin
        ConnClose(C, 'connexion rompue');
        Exit;
      End;
      If N = 0 Then Exit;
      BOut := BOut + N; StBytesOut := StBytesOut + N; SecOut := SecOut + N;
      If N < TxLen Then Move(Tx[C, N], Tx[C, 0], TxLen - N);
      TxLen := TxLen - N;
    End;
End;

{ envoyer la trame construite ; Drop : un paquet de jeu qu'on peut perdre
  si le client ne suit pas (sinon le client trop lent est deconnecte) }
Function OSend(C : LongInt; Drop : Boolean) : Boolean;
Var L : LongInt;
Begin
  OSend := False;
  If (C < 0) Or (C >= MaxConn) Then Exit;
  If Conns[C].State = csFree Then Exit;
  L := OLen - 3;
  Ob[1] := L And 255; Ob[2] := (L Shr 8) And 255;
  If Conns[C].TxLen + OLen > TxCap Then Flush(C);
  If Conns[C].State = csFree Then Exit;
  If Conns[C].TxLen + OLen > TxCap Then
  Begin
    Inc(Conns[C].Drop); Inc(StDropped);
    If Not Drop Then ConnClose(C, 'client trop lent (tampon plein)');
    Exit;
  End;
  Move(Ob[0], Tx[C, Conns[C].TxLen], OLen);
  Conns[C].TxLen := Conns[C].TxLen + OLen;
  Inc(Conns[C].POut);
  Flush(C);
  OSend := Conns[C].State <> csFree;
End;

Procedure SendError(C, Code : LongInt; S : String);
Begin
  OInit(rError); OB_(Code); OStr(S);
  Dummy := Ord(OSend(C, False));
End;

Procedure Deny(C, Code : LongInt; S : String);
Begin
  OInit(rDenied); OB_(Code); OStr(S);
  Dummy := Ord(OSend(C, False));
  If Conns[C].State <> csFree Then ConnClose(C, '');
End;

{ ==================================================================== }
{ Salons                                                                }
{ ==================================================================== }

Function RoomOf(Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  RoomOf := -1;
  For R := 0 To MaxRooms - 1 Do
    If Rooms[R].Used And (Rooms[R].Id = Id) Then RoomOf := R;
End;

Function RoomCount : LongInt;
Var R, N : LongInt;
Begin
  N := 0;
  For R := 0 To MaxRooms - 1 Do If Rooms[R].Used Then Inc(N);
  RoomCount := N;
End;

Function RoomNew(Gm, Nm : String; Mx : LongInt) : LongInt;
Var R, K : LongInt;
Begin
  RoomNew := -1;
  If RoomCount >= CfgMaxRooms Then Exit;
  For R := 0 To MaxRooms - 1 Do
    If Not Rooms[R].Used Then
    Begin
      If Mx < 2 Then Mx := 2;
      If Mx > MaxPl Then Mx := MaxPl;
      Inc(NextRoomId);
      If NextRoomId > 9999 Then NextRoomId := 1;
      With Rooms[R] Do
      Begin
        Used := True; Id := NextRoomId; MaxN := Mx; N := 0; State := 0; Seed := 0; T0 := PTicks; TStart := 0;
        Pkts := 0; Bytes := 0; Host := 0; Games := 0; SN := 0;
        Game := Gm; Name := Nm;
        For K := 0 To MaxPl - 1 Do
        Begin
          Conn[K] := -1; PName[K] := ''; PKind[K] := 0; Score[K] := 0; Res[K] := -1; Ready[K] := 0;
          SName[K] := ''; SKind[K] := 0;
        End;
      End;
      RoomNew := R;
      Exit;
    End;
End;

Procedure RoomState(R : LongInt);
Var K : LongInt;
Begin
  With Rooms[R] Do
  Begin
    OInit(rRoomState); O16(Id); OB_(State); OB_(MaxN); OB_(Host);
    For K := 0 To MaxN - 1 Do
    Begin
      If Conn[K] >= 0 Then OB_(1) Else OB_(0);
      OStr(PName[K]);
    End;
    For K := 0 To MaxN - 1 Do If Conn[K] >= 0 Then Dummy := Ord(OSend(Conn[K], False));
  End;
End;

Procedure RoomStart(R : LongInt);
Var K, J : LongInt; S : String;
Begin
  With Rooms[R] Do
  Begin
    RandFill(@Seed, 4);
    Seed := Seed And $7FFFFFFF;
    State := 1; TStart := PTicks; Inc(Games);
    SN := 0; S := '';
    For K := 0 To MaxPl - 1 Do
    Begin
      Score[K] := 0; Res[K] := -1; Ready[K] := 0;
      SName[K] := PName[K]; SKind[K] := PKind[K];
      If Conn[K] >= 0 Then
      Begin
        Inc(SN);
        If S <> '' Then S := S + ', ';
        S := S + PName[K];
      End;
    End;
    For K := 0 To MaxN - 1 Do
      If Conn[K] >= 0 Then
      Begin
        OInit(rStart); O32(Seed); OB_(K); OB_(SN); OB_(MaxN);
        For J := 0 To MaxN - 1 Do
        Begin
          If Conn[J] >= 0 Then OB_(1) Else OB_(0);
          OStr(PName[J]);
        End;
        Dummy := Ord(OSend(Conn[K], False));
      End;
    LogMsg('Partie de ' + Game + ' (salon ' + IStr(Id) + ') : ' + S + '.');
  End;
End;

Function OutName(R : LongInt) : String;
Begin
  Case R Of
    1 : OutName := 'gagne';
    2 : OutName := 'nul';
  Else
    OutName := 'perdu';
  End;
End;

{ fin d'une partie : MATCHES.TXT, cotes, compteurs des comptes }
Procedure RoomFinish(R : LongInt);
Var K, A, B, Dur, U, Best, BestK, Ra, Rb : LongInt; Nm1, Nm2 : String;
Begin
  With Rooms[R] Do
  Begin
    If State <> 1 Then Exit;
    State := 0;
    Dur := (PTicks - TStart) Div 1000;
    For K := 0 To MaxPl - 1 Do Ready[K] := 0;
    If SN < 2 Then Exit;
    Inc(StMatches);
    { les deux premiers joueurs (partie a deux) }
    A := -1; B := -1;
    For K := 0 To MaxPl - 1 Do
      If SName[K] <> '' Then
      Begin
        If A < 0 Then A := K Else If B < 0 Then B := K;
      End;
    If (A < 0) Or (B < 0) Then Exit;
    For K := 0 To MaxPl - 1 Do
      If (SName[K] <> '') And (Res[K] < 0) Then Res[K] := 0;  { pas de resultat : abandon }
    If SN = 2 Then
    Begin
      Ra := Res[A]; Rb := Res[B];
      { resultats contradictoires : le pointage decide }
      If ((Ra = 1) And (Rb = 1)) Or ((Ra = 0) And (Rb = 0) And (Conn[A] >= 0) And (Conn[B] >= 0)) Or
         ((Ra = 2) <> (Rb = 2)) Then
      Begin
        If Score[A] > Score[B] Then Ra := 1 Else If Score[A] < Score[B] Then Ra := 0 Else Ra := 2;
        If Ra = 2 Then Rb := 2 Else Rb := 1 - Ra;
      End
      Else If (Ra = 0) And (Rb = 0) Then
      Begin
        If Conn[A] >= 0 Then Ra := 1 Else Rb := 1;
      End;
      Nm1 := SName[A]; Nm2 := SName[B];
      If SKind[A] = 2 Then Nm1 := '*' + Nm1;
      If SKind[B] = 2 Then Nm2 := '*' + Nm2;
      MatchSave(NowUnix, Dur, 2, Game, Nm1, Nm2, Score[A], Score[B], Ra, Rb);
      MatchRemember(NowUnix, Dur, 2, Game, Nm1, Nm2, Score[A], Score[B], Ra, Rb);
      If (SKind[A] <> 2) And (SKind[B] <> 2) Then RateGame(SName[A], SName[B], Game, Ra);
      U := UserFind(SName[A]);
      If (U >= 0) And (SKind[A] <> 2) Then
      Begin
        Inc(UGames[U]);
        If Ra = 1 Then Inc(UWins[U]);
      End;
      U := UserFind(SName[B]);
      If (U >= 0) And (SKind[B] <> 2) Then
      Begin
        Inc(UGames[U]);
        If Rb = 1 Then Inc(UWins[U]);
      End;
      UsersDirty := True;
      LogMsg('Fin de la partie de ' + Game + ' : ' + SName[A] + ' ' + OutName(Ra) + ' (' + IStr(Score[A]) + '), ' +
             SName[B] + ' ' + OutName(Rb) + ' (' + IStr(Score[B]) + '), ' + IStr(Dur) + ' s.');
    End
    Else
    Begin
      { plus de deux joueurs : le gagnant (ou le meilleur pointage ; a
        pointage egal, un joueur encore connecte passe avant un joueur
        parti, comme le forfait d'une partie a deux) }
      BestK := -1; Best := -2147483647; Ra := 0;
      For K := 0 To MaxPl - 1 Do
        If SName[K] <> '' Then
        Begin
          { un joueur qui a gagne passe avant un meilleur pointage }
          If BestK < 0 Then Rb := 1
          Else If (Res[K] = 1) And (Ra <> 1) Then Rb := 1
          Else If (Res[K] = 1) = (Ra = 1) Then
            Rb := Ord((Score[K] > Best) Or ((Score[K] = Best) And (Conn[K] >= 0) And (Conn[BestK] < 0)))
          Else Rb := 0;
          If Rb = 1 Then
          Begin
            BestK := K; Best := Score[K]; Ra := Res[K];
          End;
        End;
      For K := 0 To MaxPl - 1 Do
        If SName[K] <> '' Then
        Begin
          U := UserFind(SName[K]);
          If (U >= 0) And (SKind[K] <> 2) Then
          Begin
            Inc(UGames[U]);
            If K = BestK Then Inc(UWins[U]);
          End;
        End;
      UsersDirty := True;
      MatchSave(NowUnix, Dur, SN, Game, SName[BestK], '', Score[BestK], 0, 1, 0);
      MatchRemember(NowUnix, Dur, SN, Game, SName[BestK], '', Score[BestK], 0, 1, 0);
      LogMsg('Fin de la partie de ' + Game + ' (' + IStr(SN) + ' joueurs) : ' + SName[BestK] + ' gagne (' +
             IStr(Best) + '), ' + IStr(Dur) + ' s.');
    End;
  End;
End;

Procedure RoomAdd(R, C : LongInt);
Var K, S : LongInt;
Begin
  S := -1;
  With Rooms[R] Do
  Begin
    For K := MaxN - 1 DownTo 0 Do If Conn[K] < 0 Then S := K;
    If S < 0 Then
    Begin
      SendError(C, 3, 'Le salon est complet.');
      Exit;
    End;
    Conn[S] := C; PName[S] := Conns[C].User; PKind[S] := Conns[C].Kind; Ready[S] := 0;
    If N = 0 Then Host := S;
    Inc(N);
    Conns[C].Room := R; Conns[C].Slot := S;
    OInit(rJoined); O16(Id); OB_(S); OB_(MaxN); OB_(Host); OStr(Game); OStr(Name);
    Dummy := Ord(OSend(C, False));
  End;
  If Conns[C].State = csFree Then Exit;
  RoomState(R);
  With Rooms[R] Do
    If (N = MaxN) And (State = 0) Then RoomStart(R);
End;

Procedure RoomLeave(C : LongInt);
Var R, S, K : LongInt;
Begin
  R := Conns[C].Room; S := Conns[C].Slot;
  Conns[C].Room := -1; Conns[C].Slot := -1;
  If (R < 0) Or (R >= MaxRooms) Then Exit;
  With Rooms[R] Do
  Begin
    If Not Used Then Exit;
    If (S < 0) Or (S >= MaxPl) Or (Conn[S] <> C) Then Exit;
    Conn[S] := -1; PName[S] := ''; Ready[S] := 0;
    Dec(N);
    If (State = 1) And (Res[S] < 0) Then Res[S] := 0;
    For K := 0 To MaxN - 1 Do
      If Conn[K] >= 0 Then
      Begin
        OInit(rPeerLeft); OB_(S); OStr(Conns[C].User);
        Dummy := Ord(OSend(Conn[K], False));
      End;
    If State = 1 Then
      If N <= 1 Then RoomFinish(R);
    If N <= 0 Then
    Begin
      Used := False;
      Exit;
    End;
    If Host = S Then
      For K := MaxN - 1 DownTo 0 Do If Conn[K] >= 0 Then Host := K;
  End;
  RoomState(R);
End;

{ toutes les places prises ont dit GO (ou l'hote, s'il est seul pret
  avec au moins deux joueurs : depart anticipe) }
Procedure RoomGo(C : LongInt);
Var R, K, All : LongInt;
Begin
  R := Conns[C].Room;
  If R < 0 Then Exit;
  With Rooms[R] Do
  Begin
    If State <> 0 Then Exit;
    Ready[Conns[C].Slot] := 1;
    All := 1;
    For K := 0 To MaxN - 1 Do If (Conn[K] >= 0) And (Ready[K] = 0) Then All := 0;
    If (N >= 2) And ((All = 1) Or (Conns[C].Slot = Host)) Then RoomStart(R);
  End;
End;

Procedure SendRooms(C : LongInt; Gm : String);
Var R, Nb : LongInt;
Begin
  Gm := UpStr(Gm);
  OInit(rRooms);
  Nb := 0;
  For R := 0 To MaxRooms - 1 Do
    If Rooms[R].Used And ((Gm = '') Or (UpStr(Rooms[R].Game) = Gm)) Then Inc(Nb);
  If Nb > 24 Then Nb := 24;
  OB_(Nb);
  For R := 0 To MaxRooms - 1 Do
    If Rooms[R].Used And ((Gm = '') Or (UpStr(Rooms[R].Game) = Gm)) And (Nb > 0) Then
      With Rooms[R] Do
      Begin
        O16(Id); OStr(Game); OStr(Name); OB_(N); OB_(MaxN); OB_(State); OStr(PName[Host]);
        Dec(Nb);
      End;
  Dummy := Ord(OSend(C, False));
End;

Procedure SendTop(C : LongInt; Gm : String);
Var Idx : Array[0..MaxRate - 1] Of LongInt; N, K, J, T : LongInt;
Begin
  N := 0;
  For K := 0 To RN - 1 Do
    If UpStr(RGame[K]) = UpStr(Gm) Then
    Begin
      Idx[N] := K; Inc(N);
    End;
  For K := 0 To N - 2 Do
    For J := K + 1 To N - 1 Do
      If RElo[Idx[J]] > RElo[Idx[K]] Then
      Begin
        T := Idx[K]; Idx[K] := Idx[J]; Idx[J] := T;
      End;
  If N > 10 Then N := 10;
  OInit(rTop); OStr(Gm); OB_(N);
  For K := 0 To N - 1 Do
  Begin
    OStr(RName[Idx[K]]); O16(RElo[Idx[K]]); O16(RW[Idx[K]]); O16(RL[Idx[K]]); O16(RD[Idx[K]]);
  End;
  Dummy := Ord(OSend(C, False));
End;

{ ==================================================================== }
{ Statistiques envoyees par les postes (GAMERS.DLL)                     }
{ ==================================================================== }

Function StatsName(U, St : String) : String;
Var T : TB32; S : String;
Begin
  S := UpStr(U) + '|' + UpStr(St);
  Sha256(@S[1], Length(S), T);
  StatsName := DataDir + '\STATS\' + HexOf(@T, 4) + '.TXT';
End;

Procedure StatsAbort(C : LongInt);
Begin
  With Conns[C] Do
    If StH <> 0 Then
    Begin
      PClose(StH);
      StH := 0;
      Dummy := Ord(PDelete(StPath));
    End;
End;

Procedure OnStats(C : LongInt);
Var Sub, N, Lines, K : LongInt; S : String; B : TBuf;
Begin
  Sub := IB;
  With Conns[C] Do
  Begin
    If Kind = 2 Then
    Begin
      SendError(C, 6, 'Un invit'#130' ne peut pas envoyer de statistiques.');
      Exit;
    End;
    Case Sub Of
      0 :
        Begin
          StatsAbort(C);
          StPath := StatsName(User, Station);
          If Not POpenWrite(StPath, False, StH) Then
          Begin
            StH := 0;
            SendError(C, 7, 'Statistiques : impossible d'''#130'crire sur le serveur.');
            Exit;
          End;
          S := '; statistiques recues par le Serveur de jeux d''OS2-Zero' + Crlf + 'COMPTE=' + User + Crlf +
               'POSTE=' + Station + Crlf + 'RECU=' + NowStr + Crlf;
          Dummy := PWrite(StH, @S[1], Length(S));
          StN := 0;
        End;
      1 :
        If StH <> 0 Then
        Begin
          N := ILen - 1;
          { une ligne COMPTE= ou POSTE= envoyee par le poste ne remplace
            pas celles du serveur : seules les premieres sont lues }
          StN := StN + N;
          If StN > 131072 Then
          Begin
            StatsAbort(C);
            SendError(C, 8, 'Statistiques trop grandes (128 Ko au plus).');
            Exit;
          End;
          Dummy := PWrite(StH, @IBase^[1], N);
        End;
      2 :
        If StH <> 0 Then
        Begin
          PClose(StH);
          StH := 0;
          Lines := 0;
          If ReadFileBuf(StPath, B, 262144) Then
          Begin
            For K := 0 To B.Len - 4 Do
              If ((K = 0) Or (B.P^[K - 1] = 10)) And
                 (((B.P^[K] = Ord('J')) And (B.P^[K + 1] = Ord('E')) And (B.P^[K + 2] = Ord('U'))) Or
                  ((B.P^[K] = Ord('T')) And (B.P^[K + 1] = Ord('R')) And (B.P^[K + 2] = Ord('O')))) Then Inc(Lines);
            BufFree(B);
          End;
          OInit(rStatsOk); O32(Lines);
          Dummy := Ord(OSend(C, False));
          Inc(StStats);
          StatsDirty := True;
          LogMsg('Statistiques de ' + User + ' (poste ' + Station + ') : ' + IStr(Lines) + ' lignes, ' + IStr(StN) +
                 ' octets.');
        End;
    End;
  End;
End;

{ ==================================================================== }
{ Connexions                                                            }
{ ==================================================================== }

Function ConnCount : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  For C := 0 To MaxConn - 1 Do If Conns[C].State <> csFree Then Inc(N);
  ConnCount := N;
End;

Procedure ConnClose(C : LongInt; Why : String);
Begin
  If Conns[C].State = csFree Then Exit;
  If Conns[C].Room >= 0 Then RoomLeave(C);
  StatsAbort(C);
  If (Why <> '') And (Conns[C].State = csReady) Then
    LogMsg('D'#130'connexion de ' + Conns[C].User + ' (' + IpStr(Conns[C].Ip) + ') : ' + Why + '.');
  PSockClose(Conns[C].Sock);
  Conns[C].State := csFree;
  Conns[C].Sock := -1;
  Conns[C].TxLen := 0; Conns[C].RxLen := 0;
End;

{ refus avant d'avoir une place : une trame DENIED puis fermeture }
Procedure RawDeny(ASock, Code : LongInt; S : String);
Begin
  OInit(rDenied); OB_(Code); OStr(S);
  Ob[1] := (OLen - 3) And 255; Ob[2] := ((OLen - 3) Shr 8) And 255;
  Dummy := PSend(ASock, @Ob[0], OLen);
  PSockClose(ASock);
End;

Procedure OnAccept(ASock, AIp : LongInt);
Var C, K : LongInt;
Begin
  RandStir(AIp);
  Inc(StConn);
  If IpLocked(AIp) Then
  Begin
    Inc(StRefused);
    LogMsg('Refus de ' + IpStr(AIp) + ' : adresse verrouill'#130'e (trop d'''#130'checs).');
    RawDeny(ASock, dLocked, 'Trop d'''#130'checs : adresse verrouill'#130'e ' + IStr(CfgLockMin) + ' min.');
    Exit;
  End;
  C := -1;
  If ConnCount < CfgMaxConn Then
    For K := MaxConn - 1 DownTo 0 Do If Conns[K].State = csFree Then C := K;
  If C < 0 Then
  Begin
    Inc(StRefused);
    LogMsg('Refus de ' + IpStr(AIp) + ' : serveur complet (' + IStr(CfgMaxConn) + ' connexions).');
    RawDeny(ASock, dFull, 'Le serveur de jeux est complet.');
    Exit;
  End;
  FillChar(Conns[C], SizeOf(TConn), 0);
  With Conns[C] Do
  Begin
    State := csHello; Sock := ASock; Ip := AIp; T0 := PTicks; TLast := PTicks; TPing := 0; PingMs := -1;
    Room := -1; Slot := -1; UIdx := -1; StH := 0;
  End;
End;

Procedure AuthMsg(C : LongInt; Var B : TBuf);
Var S : String;
Begin
  BufInit(B);
  { l'octet nul est ajoute a part : OS2PC perd un #0 concatene en fin
    de chaine (S := X + #0) }
  S := 'GNP1' + Conns[C].User;
  BufAdd(B, S);
  BufAddC(B, 0);
  BufAddB(B, @Conns[C].CNonce, 16);
  BufAddB(B, @Conns[C].SNonce, 16);
  BufAdd(B, Conns[C].Game);
End;

Procedure OnHello(C : LongInt);
Var Mg : String; U : LongInt; Salt : TBlk; T : TB32;
Begin
  Mg := Chr(IB) + Chr(IB) + Chr(IB) + Chr(IB);
  With Conns[C] Do
  Begin
    Ver := I16;
    User := IStrG(32); Game := Clean(IStrG(16)); Station := Clean(IStrG(32));
    For U := 0 To 15 Do CNonce[U] := IB;
    If IBad Or (Mg <> 'GNP1') Then
    Begin
      Deny(C, dVersion, 'Protocole inconnu (GNP/1 attendu).');
      Exit;
    End;
    If Not UserNameOk(User) Then
    Begin
      Deny(C, dBadName, 'Nom de joueur invalide.');
      Exit;
    End;
    If Station = '' Then Station := IpStr(Ip);
    RandFill(@SNonce, 16);
    U := UserFind(User);
    UIdx := U;
    OInit(rChallenge);
    OBytes(@SNonce, 16);
    If U >= 0 Then
    Begin
      Kind := UKind[U];
      OBytes(@USalt[U], 16); O32(UIter[U]); OB_(UKind[U]);
    End
    Else If CfgGuests Then
    Begin
      Kind := 2;
      FillChar(Salt, 16, 0);
      OBytes(@Salt, 16); O32(0); OB_(2);
    End
    Else
    Begin
      { compte inconnu : sel stable tire du secret (on ne devine pas
        quels comptes existent) }
      Kind := 0;
      Mg := UpStr(User);
      Hmac(@SrvSecret, 32, @Mg[1], Length(Mg), T);
      OBytes(@T, 16); O32(PwIter); OB_(0);
    End;
    State := csAuth;
  End;
  Dummy := Ord(OSend(C, False));
End;

Procedure OnAuth(C : LongInt);
Var Proof, X, Ck, H, Sig : TB32; B : TBuf; K, U : LongInt; Ok : Boolean; Why : String;
Begin
  For K := 0 To 31 Do Proof[K] := IB;
  U := Conns[C].UIdx;
  AuthMsg(C, B);
  Ok := False;
  FillChar(Sig, 32, 0);
  If Conns[C].Kind = 2 Then Ok := (U < 0) And CfgGuests
  Else If U >= 0 Then
  Begin
    Hmac(@UStored[U], 32, B.P, B.Len, X);
    For K := 0 To 31 Do Ck[K] := Proof[K] Xor X[K];
    Sha256(@Ck, 32, H);
    Ok := SameBytes(@H, @UStored[U], 32);
    If Ok Then Hmac(@UServer[U], 32, B.P, B.Len, Sig);
  End
  Else
  Begin
    { meme travail pour un compte inconnu }
    Hmac(@SrvSecret, 32, B.P, B.Len, X);
    For K := 0 To 31 Do Ck[K] := Proof[K] Xor X[K];
    Sha256(@Ck, 32, H);
  End;
  BufFree(B);
  FillChar(Ck, 32, 0);
  With Conns[C] Do
  Begin
    If Not Ok Then
    Begin
      Inc(StAuthFail);
      IpFail(Ip);
      LogMsg('Authentification refus'#130'e pour ' + User + ' depuis ' + IpStr(Ip) + '.');
      Deny(C, dBadAuth, 'Nom de joueur, mot de passe ou clef invalide.');
      Exit;
    End;
    Why := '';
    If (U >= 0) And (ULocked[U] <> 0) Then Why := 'Ce compte est bloqu'#130' par l''administrateur du serveur.'
    Else If (U >= 0) And (UKind[U] = 0) And Not CfgPwAuth Then
      Why := 'Ce serveur n''accepte que les clefs d''acc'#138's.';
    If Why <> '' Then
    Begin
      Inc(StRefused);
      LogMsg('Refus de ' + User + ' (' + IpStr(Ip) + ') : ' + Why);
      Deny(C, dDisabled, Why);
      Exit;
    End;
    IpOk(Ip);
    Inc(StAuthOk);
    State := csReady; TLast := PTicks;
    If U >= 0 Then
    Begin
      ULast[U] := NowUnix;
      UsersDirty := True;
    End;
    Inc(NextSess);
    OInit(rWelcome); OBytes(@Sig, 32); O32(NextSess); OStr(CfgName); OStr(CfgMotd);
    If Kind = 2 Then OB_(1) Else OB_(0);
    If Kind = 2 Then Why := 'invit'#130 Else If Kind = 1 Then Why := 'clef d''acc'#138's' Else Why := 'mot de passe';
    LogMsg('Connexion de ' + User + ' depuis ' + IpStr(Ip) + ' (' + Why + ', jeu ' + Game + ', poste ' + Station + ').');
  End;
  Dummy := Ord(OSend(C, False));
End;

Procedure OnData(C : LongInt);
Var R, Dst, K, N : LongInt;
Begin
  R := Conns[C].Room;
  Dst := IB;
  N := ILen - 1;
  If (R < 0) Or (N < 0) Then
  Begin
    Inc(Conns[C].Drop);
    Exit;
  End;
  If Conns[C].RateN > CfgRate Then
  Begin
    { trop de paquets dans cette seconde : celui-ci est perdu }
    Inc(Conns[C].Drop); Inc(StDropped);
    Exit;
  End;
  OInit(rData); OB_(Conns[C].Slot); OBytes(@IBase^[1], N);
  With Rooms[R] Do
  Begin
    Inc(Pkts); Bytes := Bytes + N;
    For K := 0 To MaxN - 1 Do
      If (Conn[K] >= 0) And (K <> Conns[C].Slot) And ((Dst = 255) Or (Dst = K)) Then
      Begin
        Dummy := Ord(OSend(Conn[K], True));
        Inc(StPkt); Inc(SecPkt);
      End;
  End;
End;

Procedure OnChat(C : LongInt);
Var R, K : LongInt; S : String;
Begin
  S := Clean(IStrG(200));
  R := Conns[C].Room;
  If R < 0 Then Exit;
  OInit(rChat); OB_(Conns[C].Slot); OStr(Conns[C].User); OStr(S);
  With Rooms[R] Do
    For K := 0 To MaxN - 1 Do
      If Conn[K] >= 0 Then Dummy := Ord(OSend(Conn[K], True));
End;

Procedure OnResult(C : LongInt);
Var R, Sc, Rs, K, All : LongInt;
Begin
  Sc := I32; Rs := IB;
  R := Conns[C].Room;
  If (R < 0) Or IBad Then Exit;
  If (Rs < 0) Or (Rs > 2) Then Rs := 0;
  With Rooms[R] Do
  Begin
    If State <> 1 Then Exit;
    Score[Conns[C].Slot] := Sc; Res[Conns[C].Slot] := Rs;
    All := 1;
    For K := 0 To MaxN - 1 Do If (Conn[K] >= 0) And (SName[K] <> '') And (Res[K] < 0) Then All := 0;
  End;
  If All = 1 Then RoomFinish(R);
End;

{ une trame complete d'une connexion }
Procedure Handle(C, T : LongInt);
Var Gm, Nm : String; Mx, Id, R, K : LongInt;
Begin
  IBad := False;
  Case Conns[C].State Of
    csHello :
      If T = mHello Then OnHello(C) Else Deny(C, dVersion, 'HELLO attendu.');
    csAuth :
      If T = mAuth Then OnAuth(C) Else Deny(C, dVersion, 'AUTH attendu.');
    csReady :
      Case T Of
        mPing :
          Begin
            OInit(rPong); OBytes(IBase, MinI(ILen, 32));
            Dummy := Ord(OSend(C, True));
          End;
        mSPong :
          Begin
            Id := I32;
            If Id = Conns[C].PingSeq Then Conns[C].PingMs := PTicks - Conns[C].TPing;
          End;
        mList : SendRooms(C, IStrG(16));
        mTop : SendTop(C, IStrG(16));
        mCreate, mQuick :
          Begin
            Gm := Clean(IStrG(16));
            If T = mCreate Then Nm := Clean(IStrG(32)) Else Nm := '';
            Mx := IB;
            If Gm = '' Then Gm := Conns[C].Game;
            If Conns[C].Room >= 0 Then RoomLeave(C);
            R := -1;
            If T = mQuick Then
              For K := MaxRooms - 1 DownTo 0 Do
                If Rooms[K].Used And (Rooms[K].State = 0) And (UpStr(Rooms[K].Game) = UpStr(Gm)) And
                   (Rooms[K].N < Rooms[K].MaxN) And ((Mx = 0) Or (Rooms[K].MaxN = Mx)) Then R := K;
            If R < 0 Then
            Begin
              If Nm = '' Then Nm := 'Partie de ' + Conns[C].User;
              If Mx = 0 Then Mx := 2;
              R := RoomNew(Gm, Nm, Mx);
              If R >= 0 Then LogMsg('Salon ' + IStr(Rooms[R].Id) + ' cr'#130#130' par ' + Conns[C].User + ' (' + Gm + ', ' +
                                    IStr(Rooms[R].MaxN) + ' joueurs).');
            End;
            If R < 0 Then SendError(C, 2, 'Trop de salons ouverts sur le serveur.')
            Else RoomAdd(R, C);
          End;
        mJoin :
          Begin
            Id := I16;
            R := RoomOf(Id);
            If Conns[C].Room >= 0 Then RoomLeave(C);
            If R < 0 Then SendError(C, 1, 'Ce salon n''existe plus.')
            Else If Rooms[R].State <> 0 Then SendError(C, 4, 'La partie de ce salon est commenc'#130'e.')
            Else RoomAdd(R, C);
          End;
        mLeave : If Conns[C].Room >= 0 Then RoomLeave(C);
        mGo : RoomGo(C);
        mData : OnData(C);
        mResult : OnResult(C);
        mStats : OnStats(C);
        mChat : OnChat(C);
        mBye : ConnClose(C, 'fin de la session');
      End;
  End;
End;

Procedure OnRead(C : LongInt);
Var N, P, T, L : LongInt;
Begin
  With Conns[C] Do
  Begin
    N := PRecv(Sock, @Rx[C, RxLen], RxCap - RxLen);
    If N = -1 Then Exit;
    If N <= 0 Then
    Begin
      ConnClose(C, 'connexion ferm'#130'e par le client');
      Exit;
    End;
    RxLen := RxLen + N; BIn := BIn + N; StBytesIn := StBytesIn + N; SecIn := SecIn + N;
    TLast := PTicks;
  End;
  P := 0;
  While Conns[C].RxLen - P >= 3 Do
  Begin
    T := Rx[C, P]; L := Rx[C, P + 1] Or (Rx[C, P + 2] Shl 8);
    If L > MaxFrame Then
    Begin
      ConnClose(C, 'trame trop longue');
      Exit;
    End;
    If Conns[C].RxLen - P < 3 + L Then Break;
    IBase := @Rx[C, P + 3]; ILen := L; IPos := 0;
    Inc(Conns[C].PIn); Inc(Conns[C].RateN);
    Handle(C, T);
    If Conns[C].State = csFree Then Exit;
    P := P + 3 + L;
  End;
  With Conns[C] Do
    If P > 0 Then
    Begin
      If RxLen > P Then Move(Rx[C, P], Rx[C, 0], RxLen - P);
      RxLen := RxLen - P;
    End;
End;

{ ==================================================================== }
{ Boucle du serveur                                                     }
{ ==================================================================== }

Type
  TFdMask = Array[0..31] Of LongInt;

Procedure FdZero(Var M : TFdMask);
Var K : LongInt;
Begin
  For K := 0 To 31 Do M[K] := 0;
End;

Procedure FdSet(Var M : TFdMask; S : LongInt);
Begin
  If (S >= 0) And (S < 1024) Then M[S Shr 5] := M[S Shr 5] Or (1 Shl (S And 31));
End;

Function FdIsSet(Var M : TFdMask; S : LongInt) : Boolean;
Begin
  FdIsSet := (S >= 0) And (S < 1024) And (((M[S Shr 5] Shr (S And 31)) And 1) <> 0);
End;

Function PSelect(Var R, W : TFdMask; MaxFd, Ms : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Tv : Array[0..1] Of LongInt;
Begin
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  PSelect := SockSelect(MaxFd, LongInt(@R), LongInt(@W), 0, LongInt(@Tv));
End;
{$ELSE}
Var Tv : TTimeVal;
Begin
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  PSelect := fpSelect(MaxFd, @R, @W, Nil, @Tv);
End;
{$ENDIF}

{ commande de la fenetre (file lue par la tache du serveur) }
Procedure QPush(Op, Arg : LongInt; S : String);
Var N : LongInt;
Begin
  N := (QTail + 1) Mod 16;
  If N = QHead Then Exit;
  QOp[QTail] := Op; QArg[QTail] := Arg; QTxt[QTail] := S;
  QTail := N;
End;

Procedure DoCommands;
Var Op, Arg, C, K, R : LongInt; S : String;
Begin
  While QHead <> QTail Do
  Begin
    Op := QOp[QHead]; Arg := QArg[QHead]; S := QTxt[QHead];
    QHead := (QHead + 1) Mod 16;
    Case Op Of
      qKick :
        If (Arg >= 0) And (Arg < MaxConn) And (Conns[Arg].State <> csFree) Then
        Begin
          OInit(rBye); OStr('D'#130'connect'#130' par l''administrateur du serveur.');
          Dummy := Ord(OSend(Arg, False));
          ConnClose(Arg, 'd'#130'connect'#130' par l''administrateur');
        End;
      qKickUser :
        For C := 0 To MaxConn - 1 Do
          If (Conns[C].State = csReady) And (UpStr(Conns[C].User) = UpStr(S)) Then
          Begin
            OInit(rBye); OStr('Compte bloqu'#130' ou supprim'#130' par l''administrateur.');
            Dummy := Ord(OSend(C, False));
            ConnClose(C, 'compte bloqu'#130' ou supprim'#130);
          End;
      qCloseRoom :
        Begin
          R := RoomOf(Arg);
          If R >= 0 Then
          Begin
            LogMsg('Salon ' + IStr(Arg) + ' ferm'#130' par l''administrateur.');
            For K := 0 To MaxPl - 1 Do
            Begin
              C := Rooms[R].Conn[K];
              If C >= 0 Then
              Begin
                SendError(C, 5, 'Le salon a '#130't'#130' ferm'#130' par l''administrateur du serveur.');
                If Conns[C].State <> csFree Then RoomLeave(C);
              End;
            End;
            Rooms[R].Used := False;
          End;
        End;
      qBroadcast :
        Begin
          LogMsg('Message '#133' tous : ' + S);
          OInit(rChat); OB_(255); OStr('Serveur'); OStr(S);
          For C := 0 To MaxConn - 1 Do
            If Conns[C].State = csReady Then Dummy := Ord(OSend(C, True));
        End;
    End;
  End;
End;

{ toutes les secondes : delais, mesure du ping, debit, historique }
Procedure Housekeeping;
Var C, N, Now_ : LongInt;
Begin
  Now_ := PTicks;
  N := 0;
  For C := 0 To MaxConn - 1 Do
    If Conns[C].State <> csFree Then
      With Conns[C] Do
      Begin
        Inc(N);
        If (State <> csReady) And (Now_ - T0 > 20000) Then
        Begin
          Deny(C, dTimeout, 'D'#130'lai d''authentification d'#130'pass'#130'.');
        End
        Else If (State = csReady) And (Now_ - TLast > CfgIdle * 1000) Then
        Begin
          OInit(rBye); OStr('Inactivit'#130' trop longue.');
          Dummy := Ord(OSend(C, False));
          ConnClose(C, 'inactivit'#130);
        End
        Else
        Begin
          If RateN > CfgRate Then
          Begin
            Inc(Abuse);
            If Abuse >= 10 Then
            Begin
              OInit(rBye); OStr('Trop de paquets (limite : ' + IStr(CfgRate) + ' par seconde).');
              Dummy := Ord(OSend(C, False));
              ConnClose(C, 'd'#130'bit abusif');
            End;
          End
          Else Abuse := 0;
          RateN := 0;
          If (State = csReady) And (Now_ - TPing >= 5000) Then
          Begin
            Inc(PingSeq); TPing := Now_;
            OInit(rSPing); O32(PingSeq);
            Dummy := Ord(OSend(C, True));
          End;
        End;
      End;
  HistIn[HistPos] := SecIn; HistOut[HistPos] := SecOut; HistPkt[HistPos] := SecPkt; HistConn[HistPos] := N;
  If Now_ - LastHouse > 0 Then HistLoad[HistPos] := MinI(100, BusyMs * 100 Div (Now_ - LastHouse))
  Else HistLoad[HistPos] := 0;
  HistPos := (HistPos + 1) Mod HistN;
  SecIn := 0; SecOut := 0; SecPkt := 0; BusyMs := 0;
  If UsersDirty Then Dummy := Ord(UsersSave);
  LastHouse := Now_;
End;

Procedure ServerLoop;
Var L, S, Ip, C, N, MaxFd, T1, K : LongInt; R, W : TFdMask;
Begin
  SrvMsg := '';
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvMsg := 'TCP/IP indisponible (pas de carte r'#130'seau ?)';
    LogMsg(SrvMsg + '.');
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
  For C := 0 To MaxConn - 1 Do
  Begin
    Conns[C].State := csFree; Conns[C].Sock := -1;
  End;
  For C := 0 To MaxRooms - 1 Do Rooms[C].Used := False;
  For C := 0 To HistN - 1 Do
  Begin
    HistIn[C] := 0; HistOut[C] := 0; HistPkt[C] := 0; HistConn[C] := 0; HistLoad[C] := 0;
  End;
  SecIn := 0; SecOut := 0; SecPkt := 0; BusyMs := 0;
  SrvT0 := PTicks; LastHouse := PTicks;
  SrvRun := True;
  LogMsg('Serveur de jeux d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ' (' + IStr(NUsers) + ' compte(s)).');
  While Not SrvStop Do
  Begin
    FdZero(R); FdZero(W);
    FdSet(R, L); MaxFd := L + 1;
    For C := 0 To MaxConn - 1 Do
      If Conns[C].State <> csFree Then
      Begin
        FdSet(R, Conns[C].Sock);
        If Conns[C].TxLen > 0 Then FdSet(W, Conns[C].Sock);
        If Conns[C].Sock + 1 > MaxFd Then MaxFd := Conns[C].Sock + 1;
      End;
    N := PSelect(R, W, MaxFd, 50);
    T1 := PTicks;
    If N > 0 Then
    Begin
      If FdIsSet(R, L) Then
        For K := 1 To 8 Do
        Begin
          S := PAccept(L, Ip);
          If S < 0 Then Break;
          OnAccept(S, Ip);
        End;
      For C := 0 To MaxConn - 1 Do
        If Conns[C].State <> csFree Then
        Begin
          If FdIsSet(W, Conns[C].Sock) Then Flush(C);
          If (Conns[C].State <> csFree) And FdIsSet(R, Conns[C].Sock) Then OnRead(C);
        End;
    End;
    DoCommands;
    BusyMs := BusyMs + (PTicks - T1);
    If PTicks - LastHouse >= 1000 Then Housekeeping;
  End;
  For C := 0 To MaxConn - 1 Do
    If Conns[C].State <> csFree Then
    Begin
      OInit(rBye); OStr('Le serveur de jeux s''arr'#136'te.');
      Dummy := Ord(OSend(C, False));
      ConnClose(C, '');
    End;
  PSockClose(L);
  SrvListen := -1;
  If UsersDirty Then Dummy := Ord(UsersSave);
  SrvRun := False;
  LogMsg('Serveur de jeux arr'#136't'#130'.');
End;

{ ==================================================================== }
{ Statistiques cumulees : tous les fichiers STATS\*.TXT (un par compte  }
{ et par poste), additionnes par compte et par jeu                      }
{ ==================================================================== }

Var
  AgN : LongInt;
  AgAcct : Array[0..MaxAgg - 1] Of String[32];
  AgGame : Array[0..MaxAgg - 1] Of String[32];
  AgPlayed, AgWon, AgLost, AgBest, AgTotal, AgSecs, AgGold, AgSilver, AgBronze, AgPosts, AgLast :
    Array[0..MaxAgg - 1] Of LongInt;
  TrN : LongInt;
  TrAcct : Array[0..MaxTro - 1] Of String[32];
  TrGame : Array[0..MaxTro - 1] Of String[32];
  TrMedal, TrDate, TrTime, TrScore : Array[0..MaxTro - 1] Of LongInt;
  TrReason : Array[0..MaxTro - 1] Of String[48];
  AgFiles, AgStations : LongInt;
  AgStName : Array[0..63] Of String[32];
  AgStAcct : Array[0..63] Of String[32];
  AgStWhen : Array[0..63] Of String[20];
  AgStGames : Array[0..63] Of LongInt;

Function AgIdx(A, G : String) : LongInt;
Var K : LongInt; Ua, Ug : String;
Begin
  AgIdx := -1;
  Ua := UpStr(A); Ug := UpStr(G);
  For K := 0 To AgN - 1 Do
    If (UpStr(AgAcct[K]) = Ua) And (UpStr(AgGame[K]) = Ug) Then
    Begin
      AgIdx := K;
      Exit;
    End;
  If AgN >= MaxAgg Then Exit;
  K := AgN;
  AgAcct[K] := A; AgGame[K] := G;
  AgPlayed[K] := 0; AgWon[K] := 0; AgLost[K] := 0; AgBest[K] := 0; AgTotal[K] := 0; AgSecs[K] := 0;
  AgGold[K] := 0; AgSilver[K] := 0; AgBronze[K] := 0; AgPosts[K] := 0; AgLast[K] := 0;
  Inc(AgN);
  AgIdx := K;
End;

Function PipeField(Var S : String) : String;
Var P : LongInt;
Begin
  P := Pos('|', S);
  If P = 0 Then
  Begin
    PipeField := S; S := '';
  End
  Else
  Begin
    PipeField := Copy(S, 1, P - 1);
    Delete(S, 1, P);
  End;
End;

Procedure AggLine(Acct, L : String);
Var K, Md, D, T, Sc, J : LongInt; G, R : String; Dup : Boolean;
Begin
  If Copy(L, 1, 4) = 'JEU=' Then
  Begin
    Delete(L, 1, 4);
    G := Copy(PipeField(L), 1, 32);
    If G = '' Then Exit;
    K := AgIdx(Acct, G);
    If K < 0 Then Exit;
    Dummy := SVal(PipeField(L), 0);                    { lancements }
    AgPlayed[K] := AgPlayed[K] + SVal(PipeField(L), 0);
    AgWon[K] := AgWon[K] + SVal(PipeField(L), 0);
    AgLost[K] := AgLost[K] + SVal(PipeField(L), 0);
    J := SVal(PipeField(L), 0);
    If J > AgBest[K] Then AgBest[K] := J;
    Dummy := SVal(PipeField(L), 0);                    { dernier }
    AgTotal[K] := AgTotal[K] + SVal(PipeField(L), 0);
    AgSecs[K] := AgSecs[K] + SVal(PipeField(L), 0);
    AgGold[K] := AgGold[K] + SVal(PipeField(L), 0);
    AgSilver[K] := AgSilver[K] + SVal(PipeField(L), 0);
    AgBronze[K] := AgBronze[K] + SVal(PipeField(L), 0);
    Dummy := SVal(PipeField(L), 0);                    { premiere date }
    J := SVal(PipeField(L), 0);
    If J > AgLast[K] Then AgLast[K] := J;
    Inc(AgPosts[K]);
  End
  Else If Copy(L, 1, 8) = 'TROPHEE=' Then
  Begin
    Delete(L, 1, 8);
    G := Copy(PipeField(L), 1, 32);
    Md := SVal(PipeField(L), 0); D := SVal(PipeField(L), 0); T := SVal(PipeField(L), 0); Sc := SVal(PipeField(L), 0);
    R := Copy(L, 1, 48);
    If (G = '') Or (Md < 1) Or (Md > 3) Then Exit;
    Dup := False;
    For K := 0 To TrN - 1 Do
      If (UpStr(TrAcct[K]) = UpStr(Acct)) And (UpStr(TrGame[K]) = UpStr(G)) And (TrMedal[K] = Md) And
         (TrDate[K] = D) And (TrTime[K] = T) Then Dup := True;
    If Dup Or (TrN >= MaxTro) Then Exit;
    { du plus recent au plus ancien }
    K := TrN;
    While (K > 0) And ((TrDate[K - 1] < D) Or ((TrDate[K - 1] = D) And (TrTime[K - 1] < T))) Do
    Begin
      TrAcct[K] := TrAcct[K - 1]; TrGame[K] := TrGame[K - 1]; TrMedal[K] := TrMedal[K - 1]; TrDate[K] := TrDate[K - 1];
      TrTime[K] := TrTime[K - 1]; TrScore[K] := TrScore[K - 1]; TrReason[K] := TrReason[K - 1];
      Dec(K);
    End;
    TrAcct[K] := Acct; TrGame[K] := G; TrMedal[K] := Md; TrDate[K] := D; TrTime[K] := T; TrScore[K] := Sc;
    TrReason[K] := R;
    Inc(TrN);
  End;
End;

Procedure AggLoad;
Var Nm, L, Acct, Post, When : String; B : TBuf; K, Games : LongInt; Ok : Boolean;
Begin
  AgN := 0; TrN := 0; AgFiles := 0; AgStations := 0;
  StatsDirty := False;
  If Not PFindFirst(DataDir + '\STATS\*.TXT', Nm) Then Exit;
  Repeat
    If ReadFileBuf(DataDir + '\STATS\' + Nm, B, 262144) Then
    Begin
      Inc(AgFiles);
      Acct := ''; Post := ''; When := ''; Games := 0;
      L := '';
      For K := 0 To B.Len Do
        If (K = B.Len) Or (B.P^[K] = 10) Then
        Begin
          L := Trim(L);
          { les premieres lignes COMPTE= et POSTE= sont celles du serveur }
          If (Copy(L, 1, 7) = 'COMPTE=') And (Acct = '') Then Acct := Copy(L, 8, 32)
          Else If (Copy(L, 1, 6) = 'POSTE=') And (Post = '') Then Post := Copy(L, 7, 32)
          Else If (Copy(L, 1, 5) = 'RECU=') And (When = '') Then When := Copy(L, 6, 20)
          Else If Acct <> '' Then
          Begin
            If Copy(L, 1, 4) = 'JEU=' Then Inc(Games);
            AggLine(Acct, L);
          End;
          L := '';
        End
        Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
      BufFree(B);
      Ok := Acct <> '';
      If Ok And (AgStations < 64) Then
      Begin
        AgStAcct[AgStations] := Acct; AgStName[AgStations] := Post; AgStWhen[AgStations] := When;
        AgStGames[AgStations] := Games;
        Inc(AgStations);
      End;
    End;
  Until Not PFindNext(Nm);
  PFindClose;
End;

{ comptes differents qui ont envoye des statistiques }
Function AgPlayers : LongInt;
Var K, J, N : LongInt; Seen : Boolean;
Begin
  N := 0;
  For K := 0 To AgStations - 1 Do
  Begin
    Seen := False;
    For J := 0 To K - 1 Do If UpStr(AgStAcct[J]) = UpStr(AgStAcct[K]) Then Seen := True;
    If Not Seen Then Inc(N);
  End;
  AgPlayers := N;
End;

{ statistiques cumulees en texte (Fichier -> Exporter) }
Function AggExport(F : String) : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufAdd(B, '; Statistiques cumulees du Serveur de jeux d''OS2-Zero (' + NowStr + ')' + Crlf);
  BufAdd(B, '; compte|jeu|jouees|gagnees|perdues|meilleur|total|secondes|or|argent|bronze|postes' + Crlf);
  For K := 0 To AgN - 1 Do
    BufAdd(B, AgAcct[K] + '|' + AgGame[K] + '|' + IStr(AgPlayed[K]) + '|' + IStr(AgWon[K]) + '|' + IStr(AgLost[K]) + '|' +
              IStr(AgBest[K]) + '|' + IStr(AgTotal[K]) + '|' + IStr(AgSecs[K]) + '|' + IStr(AgGold[K]) + '|' +
              IStr(AgSilver[K]) + '|' + IStr(AgBronze[K]) + '|' + IStr(AgPosts[K]) + Crlf);
  BufAdd(B, '; trophees : compte|jeu|medaille|date|heure|pointage|raison' + Crlf);
  For K := 0 To TrN - 1 Do
    BufAdd(B, 'TROPHEE=' + TrAcct[K] + '|' + TrGame[K] + '|' + IStr(TrMedal[K]) + '|' + IStr(TrDate[K]) + '|' +
              IStr(TrTime[K]) + '|' + IStr(TrScore[K]) + '|' + TrReason[K] + Crlf);
  AggExport := WriteFileBuf(F, B.P, B.Len);
  BufFree(B);
End;

{ ==================================================================== }
{ Auto-test, ligne de commande                                          }
{ ==================================================================== }

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptPort : LongInt;

Procedure Check(Nm, Got, Want : String; Var Ok : LongInt);
Begin
  If UpStr(Got) = UpStr(Want) Then WriteLn('  ', Nm, ' : bon')
  Else
  Begin
    WriteLn('  ', Nm, ' : ERREUR (', Got, ')');
    Ok := 0;
  End;
End;

Procedure SelfTest;
Var Ok, K : LongInt; S, M : String; T, Sp, St, Sv, Ck, X, Pr, H : TB32; Salt : TBlk;
Begin
  Ok := 1;
  WriteLn('GAMESRV : verification de la cryptographie');
  S := 'abc';
  Sha256(@S[1], 3, T);
  Check('SHA-256 ("abc")', HexOf(@T, 32), 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD', Ok);
  S := 'Jefe'; M := 'what do ya want for nothing?';
  Hmac(@S[1], 4, @M[1], Length(M), T);
  Check('HMAC-SHA-256 (RFC 4231, cas 2)', HexOf(@T, 32),
        '5BDCC146BF60754E6A042426089575C75A003F089D2739839DEC58B964EC3843', Ok);
  S := 'salt';
  Pbkdf2('password', @S[1], 4, 1, T);
  Check('PBKDF2-HMAC-SHA-256 (1 tour)', HexOf(@T, 32),
        '120FB6CFFCF8B32C43E7225256C4F837A86548C92CCC35480805987CB70BE17B', Ok);
  Pbkdf2('password', @S[1], 4, 4096, T);
  Check('PBKDF2-HMAC-SHA-256 (4096 tours)', HexOf(@T, 32),
        'C5E478D59288C841AA530DB6845C4C8D962893A001CE4E11A4963873AA98134A', Ok);
  { preuve du client, verifiee comme le fait le serveur }
  For K := 0 To 15 Do Salt[K] := K * 7;
  Pbkdf2('motdepasse1', @Salt, 16, 1000, Sp);
  DeriveKeys(Sp, St, Sv);
  M := 'GNP1joueur'#0'0123456789ABCDEFfedcba9876543210BLOX';
  S := 'Client Key';
  Hmac(@Sp, 32, @S[1], Length(S), Ck);
  Hmac(@St, 32, @M[1], Length(M), X);
  For K := 0 To 31 Do Pr[K] := Ck[K] Xor X[K];
  For K := 0 To 31 Do Ck[K] := Pr[K] Xor X[K];
  Sha256(@Ck, 32, H);
  If SameBytes(@H, @St, 32) Then Check('preuve d''authentification', 'bon', 'bon', Ok)
  Else Check('preuve d''authentification', 'mauvaise', 'bon', Ok);
  Pr[5] := Pr[5] Xor 1;
  For K := 0 To 31 Do Ck[K] := Pr[K] Xor X[K];
  Sha256(@Ck, 32, H);
  If Not SameBytes(@H, @St, 32) Then Check('preuve falsifiee refusee', 'bon', 'bon', Ok)
  Else Check('preuve falsifiee refusee', 'acceptee', 'bon', Ok);
  Check('cote Elo (1200 contre 1200)', IStr(Expect(1200, 1200)), '500', Ok);
  If Ok = 1 Then WriteLn('GAMESRV : tout est bon.') Else WriteLn('GAMESRV : il y a des erreurs.');
End;

Procedure Usage;
Begin
  WriteLn('GAMESRV ', AppVer, ' - Serveur de jeux d''OS2-Zero (protocole GNP/1, port ', DefPort, ')');
  WriteLn;
  WriteLn('  GAMESRV                 fenetre du serveur');
  WriteLn('  GAMESRV /START          serveur demarre tout de suite (CONFIG.SYS : RUN=)');
  WriteLn('  GAMESRV /MIN            fenetre reduite (avec /START)');
  WriteLn('  GAMESRV /PORT:n         port d''ecoute pour cette fois');
  WriteLn('  GAMESRV /ADDUSER:nom /PASSWORD:motdepasse   cree ou change un compte');
  WriteLn('  GAMESRV /ADDKEY:nom [/KEYDIR:dossier]       compte a clef d''acces (nom.GSK)');
  WriteLn('  GAMESRV /DELUSER:nom    supprime un compte');
  WriteLn('  GAMESRV /CUMUL          statistiques cumulees des postes (sortie)');
  WriteLn('  GAMESRV /SELFTEST       verifie la cryptographie');
  WriteLn;
  WriteLn('Le serveur est une tache de ce programme : il s''arrete quand on le ferme.');
End;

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

Procedure PrintCumul;
Var K : LongInt;
Begin
  AggLoad;
  WriteLn('GAMESRV : ', AgFiles, ' fichier(s), ', AgPlayers, ' joueur(s), ', AgN, ' ligne(s), ', TrN, ' trophee(s)');
  For K := 0 To AgN - 1 Do
    WriteLn('  ', AgAcct[K], ' | ', AgGame[K], ' | jouees ', AgPlayed[K], ' gagnees ', AgWon[K], ' perdues ', AgLost[K],
            ' meilleur ', AgBest[K], ' or ', AgGold[K], ' argent ', AgSilver[K], ' bronze ', AgBronze[K], ' postes ',
            AgPosts[K]);
  For K := 0 To TrN - 1 Do
    WriteLn('  trophee ', TrAcct[K], ' | ', TrGame[K], ' | ', TrMedal[K], ' | ', TrDate[K], ' | ', TrReason[K]);
End;

Procedure ParseArgs;
Var K : LongInt; A, U, Nm, Pw, KDir : String; Act : LongInt; Key : TB32;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0;
  Act := 0; Nm := ''; Pw := ''; KDir := '';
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
        WriteLn('GAMESRV : port invalide (', Copy(A, 7, 10), ').');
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
    Else If Copy(U, 1, 8) = '/ADDKEY:' Then
    Begin
      Act := 3; Nm := ArgVal(A, 9, K);
    End
    Else If Copy(U, 1, 10) = '/PASSWORD:' Then Pw := ArgVal(A, 11, K)
    Else If Copy(U, 1, 8) = '/KEYDIR:' Then KDir := ArgVal(A, 9, K)
    Else If U = '/SELFTEST' Then
    Begin
      SelfTest;
      OptQuit := True;
      Exit;
    End
    Else If U = '/CUMUL' Then
    Begin
      PrintCumul;
      OptQuit := True;
      Exit;
    End
    Else
    Begin
      WriteLn('GAMESRV : parametre inconnu ', A, ' (GAMESRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  If Act = 1 Then
  Begin
    A := UserSetPw(Nm, Pw);
    FillChar(Pw, SizeOf(Pw), 0);
    If A = '' Then WriteLn('GAMESRV : compte ', Nm, ' enregistre.') Else WriteLn('GAMESRV : ', A);
    OptQuit := True;
  End
  Else If Act = 2 Then
  Begin
    If UserDel(Nm) Then WriteLn('GAMESRV : compte ', Nm, ' supprime.')
    Else WriteLn('GAMESRV : compte ', Nm, ' introuvable.');
    OptQuit := True;
  End
  Else If Act = 3 Then
  Begin
    A := UserNewKey(Nm, Key);
    If A = '' Then
    Begin
      If Not NetOk Then NetOk := PNetInit;
      U := KeyFileWrite(Nm, Key, KDir);
      If U <> '' Then WriteLn('GAMESRV : clef d''acces de ', Nm, ' ecrite dans ', U, '.')
      Else WriteLn('GAMESRV : impossible d''ecrire le fichier de clef.');
    End
    Else WriteLn('GAMESRV : ', A);
    FillChar(Key, 32, 0);
    OptQuit := True;
  End;
End;

Procedure CoreInit;
Begin
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  SrvListen := -1; SrvRun := False; SrvStop := False; NetOk := False; MyIpAddr := 0;
  QHead := 0; QTail := 0; LogSeq := 0; NextRoomId := 0; NextSess := 0; HistPos := 0;
  StatsDirty := True; UsersDirty := False;
  {$IFDEF OS2PC}
  FindH := -1;
  {$ELSE}
  { programme fini avant d'avoir tout lu : pas de SIGPIPE }
  fpSignal(SIGPIPE, SignalHandler(SIG_IGN));
  {$ENDIF}
  PickDir;
  CfgLoad;
  SecretLoad;
  UsersLoad;
  MatchesLoad;
End;
{$IFDEF OS2PC}
{ ==================================================================== }
{ Console du Serveur de jeux (Presentation Manager)                     }
{ Arbre a gauche (comme le Serveur Web), panneau a droite, barre        }
{ d'outils et barre d'etat. La tache du serveur tourne a cote ; la      }
{ fenetre ne fait que lire ses compteurs une fois par seconde et lui    }
{ passe des commandes par une file (QPush).                             }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CONTROL = $0030; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MINIMIZE = $400;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40; MB_QUERY = $10;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
  VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B;
  VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163;
  LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { couleurs de PM (index) }
  cBlue = 1; cRed = 2; cPink = 3; cGreen = 4; cCyan = 5; cYellow = 6; cDGray = 7; cGray = 8; cNavy = 9;
  cMaroon = 10; cPurple = 11; cDGreen = 12; cTeal = 13; cBrown = 14; cSilver = 15; cWhite = -2; cBlack = -1;
  { dimensions }
  TbH = 32; SbH = 22; HdrH = 44; RowH = 18;
  { noeuds de l'arbre }
  nkServer = 1; nkConn = 2; nkUsers = 3; nkRooms = 4; nkGames = 5; nkMatches = 6; nkStats = 7;
  nkTrophies = 8; nkRanking = 9; nkRes = 10; nkLog = 11; nkSettings = 12;
  MaxNode = 16;
  { commandes }
  cmQuit = 100; cmExport = 101; cmStart = 110; cmStop = 111; cmRestart = 112; cmBroadcast = 113;
  cmKick = 114; cmCloseRoom = 115; cmUserNew = 120; cmKeyNew = 121; cmUserPw = 122; cmUserLock = 123;
  cmUserDel = 124; cmRefresh = 130; cmExpand = 131; cmCollapse = 132; cmAuto = 140; cmGuests = 141;
  cmSettings = 142; cmApply = 143; cmHelp = 150; cmProto = 151; cmAbout = 152;
  cmNode0 = 160;  { cmNode0 + sorte : aller a un noeud (menu Affichage) }
  idOk = 200; idCancel = 201; idList = 205; idDlgList = 206; idCtl = 300; idAutoChk = 301;
  idE0 = 210;
  MaxCtl = 40; MaxLbl = 40; MaxLine = 200;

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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, Frame, Client, MenuHw, Hps, CW, CH, TreeW : LongInt;
  GQmsg : Array[0..7] Of LongInt;
  TxtBuf : Array[0..299] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  { arbre }
  NNode, NSel, NTop : LongInt;
  NKind, NLev : Array[0..MaxNode - 1] Of LongInt;
  NKids : Array[0..MaxNode - 1] Of Boolean;
  ExpServer, ExpStats : Boolean;
  SelKind : LongInt;
  { panneau }
  NCtl, NLbl, ListH, ListY, FieldN : LongInt;
  CtlH, CtlX, CtlY, CtlW, CtlHt, CtlFl, CtlId : Array[0..MaxCtl - 1] Of LongInt;
  LblX, LblY, LblC : Array[0..MaxLbl - 1] Of LongInt;
  LblS : Array[0..MaxLbl - 1] Of String[80];
  ListHdr : String[80];
  LCur : Array[0..MaxLine - 1] Of String[90];
  LNew : Array[0..MaxLine - 1] Of String[90];
  LKey : Array[0..MaxLine - 1] Of LongInt;   { connexion, compte, salon... de chaque ligne }
  NCur, NNew : LongInt;
  Detail : String;
  StatusMsg : String;
  LastLogSeq, LastStatsSeq, TickN : LongInt;
  WasRun : Boolean;
  { boites }
  DlgFr, DlgCl, DlgKind, DlgH, NDlgCtl : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  DlgUser : String[32];
  IcX, IcY, IcS : LongInt;

Procedure PutZ(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TxtBuf[K - 1] := Ord(S[K]);
  TxtBuf[Length(S)] := 0;
End;

Function WinText(H : LongInt) : String;
Var B : Array[0..299] Of Byte; N, K : LongInt; S : String;
Begin
  S := '';
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 255, LongInt(@B));
  If N > 255 Then N := 255;
  For K := 0 To N - 1 Do
  Begin
    If B[K] = 0 Then Break;
    S := S + Chr(B[K]);
  End;
  FillChar(B, SizeOf(B), 0);
  WinText := S;
End;

{ coordonnee signee sur 16 bits (message de la souris) }
Function SW16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= 32768 Then V := V - 65536;
  SW16 := V;
End;

Function Owner : LongInt;
Begin
  If DlgFr <> 0 Then Owner := DlgFr Else Owner := Frame;
End;

Procedure Msg(S : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Owner, Z(S), Z2('Serveur de jeux'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

Procedure MsgErr(S : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Owner, Z(S), Z2('Serveur de jeux'), 0, MB_OK Or MB_ERROR Or MB_MOVEABLE);
End;

Function Ask(S : String) : Boolean;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, Owner, Z(S), Z2('Serveur de jeux'), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) =
         MBID_YES;
End;

{ --- dessin (coordonnees de la zone client, Y vers le bas) --- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  FBar(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  FBar(X, Y1, X, Y2, C);
End;

Procedure DLine(X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1, C); HLine(X1, X2, Y2, C);
  VLine(X1, Y1, Y2, C); VLine(X2, Y1, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1, Lt); VLine(X1, Y1, Y2, Lt);
  HLine(X1, X2, Y2, Dk); VLine(X2, Y1, Y2, Dk);
End;

{ relief d'OS/2 Warp }
Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
  FBar(X1, Y1, X2, Y2, cSilver);
  Edge(X1, Y1, X2, Y2, cWhite, cGray);
End;

Procedure Sunken(X1, Y1, X2, Y2, F : LongInt);
Begin
  FBar(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, F);
  Edge(X1, Y1, X2, Y2, cGray, cWhite);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div 8;
  If N < 0 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 3) + '...' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) >= N Then PadR := Copy(S, 1, N - 1) + ' '
  Else
  Begin
    While Length(S) < N Do S := S + ' ';
    PadR := S;
  End;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N - 1 Do S := ' ' + S;
  PadL := S + ' ';
End;

Function Octets(N : LongInt) : String;
Begin
  If N < 0 Then N := 0;
  If N < 10240 Then Octets := IStr(N) + ' o'
  Else If N < 10485760 Then Octets := IStr(N Div 1024) + ' Ko'
  Else Octets := IStr(N Div 1048576) + ' Mo';
End;

Function Duree(S : LongInt) : String;
Begin
  If S < 0 Then S := 0;
  If S >= 86400 Then Duree := IStr(S Div 86400) + ' j ' + IStr((S Div 3600) Mod 24) + ' h'
  Else If S >= 3600 Then Duree := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60) + ' min'
  Else Duree := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s';
End;

{ date unix -> JJ/MM HH:MM }
Function DateCourte(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  If T <= 0 Then
  Begin
    DateCourte := '-';
    Exit;
  End;
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  DateCourte := Pad2(D) + '/' + Pad2(Mo) + ' ' + Pad2(H) + ':' + Pad2(Mi);
End;

{ --- petites icones 16 x 16 dessinees (echelle IcS) --- }

Procedure IR(X1, Y1, X2, Y2, C : LongInt);
Begin
  FBar(IcX + X1 * IcS, IcY + Y1 * IcS, IcX + (X2 + 1) * IcS - 1, IcY + (Y2 + 1) * IcS - 1, C);
End;

Procedure IBox(X1, Y1, X2, Y2, C : LongInt);
Begin
  IR(X1, Y1, X2, Y1, C); IR(X1, Y2, X2, Y2, C); IR(X1, Y1, X1, Y2, C); IR(X2, Y1, X2, Y2, C);
End;

Procedure Icon(K, X, Y, Sc : LongInt);
Var On_ : Boolean;
Begin
  IcX := X; IcY := Y; IcS := Sc;
  Case K Of
    nkServer :
      Begin
        { tour du serveur avec manette }
        IR(2, 1, 9, 14, cGray); IBox(2, 1, 9, 14, cBlack); IR(3, 3, 8, 3, cDGray); IR(3, 5, 8, 5, cDGray);
        On_ := SrvRun;
        If On_ Then IR(4, 11, 5, 12, cGreen) Else IR(4, 11, 5, 12, cRed);
        IR(9, 8, 15, 13, cDGray); IBox(9, 8, 15, 13, cBlack); IR(10, 10, 11, 10, cWhite); IR(13, 9, 13, 9, cRed);
        IR(14, 11, 14, 11, cBlue);
      End;
    nkConn :
      Begin
        IR(0, 2, 7, 8, cBlack); IR(1, 3, 6, 7, cCyan); IR(3, 9, 4, 10, cGray);
        IR(8, 6, 15, 12, cBlack); IR(9, 7, 14, 11, cCyan); IR(11, 13, 12, 14, cGray);
        IR(5, 12, 9, 12, cRed); IR(5, 10, 5, 12, cRed);
      End;
    nkUsers :
      Begin
        IR(5, 1, 10, 6, cYellow); IBox(5, 1, 10, 6, cBrown); IR(7, 3, 7, 3, cBlack); IR(9, 3, 9, 3, cBlack);
        IR(3, 8, 12, 14, cBlue); IBox(3, 8, 12, 14, cNavy);
      End;
    nkRooms :
      Begin
        IR(2, 6, 13, 8, cBrown); IR(3, 9, 3, 14, cBrown); IR(12, 9, 12, 14, cBrown);
        IR(0, 3, 1, 12, cGreen); IR(14, 3, 15, 12, cRed); IR(6, 3, 9, 5, cWhite); IBox(6, 3, 9, 5, cBlack);
      End;
    nkGames :
      Begin
        IR(1, 5, 14, 12, cDGray); IBox(1, 5, 14, 12, cBlack); IR(3, 8, 6, 8, cWhite); IR(4, 7, 4, 9, cWhite);
        IR(10, 7, 11, 8, cRed); IR(12, 9, 13, 10, cBlue);
      End;
    nkMatches :
      Begin
        IR(1, 1, 14, 14, cWhite); IBox(1, 1, 14, 14, cBlack);
        IR(2, 2, 4, 4, cBlack); IR(8, 2, 10, 4, cBlack); IR(5, 5, 7, 7, cBlack); IR(11, 5, 13, 7, cBlack);
        IR(2, 8, 4, 10, cBlack); IR(8, 8, 10, 10, cBlack); IR(5, 11, 7, 13, cBlack); IR(11, 11, 13, 13, cBlack);
      End;
    nkStats :
      Begin
        IR(1, 14, 14, 14, cBlack); IR(1, 1, 1, 14, cBlack);
        IR(3, 9, 5, 13, cBlue); IR(7, 5, 9, 13, cRed); IR(11, 2, 13, 13, cGreen);
      End;
    nkTrophies :
      Begin
        IR(4, 1, 11, 7, cYellow); IBox(4, 1, 11, 7, cBrown); IR(1, 2, 3, 2, cBrown); IR(1, 2, 1, 5, cBrown);
        IR(12, 2, 14, 2, cBrown); IR(14, 2, 14, 5, cBrown); IR(7, 8, 8, 11, cBrown); IR(4, 12, 11, 14, cBrown);
      End;
    nkRanking :
      Begin
        IR(5, 4, 10, 14, cYellow); IBox(5, 4, 10, 14, cBrown); IR(0, 8, 4, 14, cSilver); IBox(0, 8, 4, 14, cGray);
        IR(11, 10, 15, 14, cBrown); IBox(11, 10, 15, 14, cMaroon); IR(7, 6, 8, 9, cBrown);
      End;
    nkRes :
      Begin
        IR(0, 1, 15, 14, cBlack); IR(1, 2, 14, 13, cDGreen);
        IR(2, 10, 3, 10, cGreen); IR(4, 8, 5, 8, cGreen); IR(6, 9, 7, 9, cGreen); IR(8, 5, 9, 5, cGreen);
        IR(10, 6, 11, 6, cGreen); IR(12, 3, 13, 3, cGreen);
      End;
    nkLog :
      Begin
        IR(2, 0, 13, 15, cWhite); IBox(2, 0, 13, 15, cBlack);
        IR(4, 3, 11, 3, cBlue); IR(4, 6, 11, 6, cBlue); IR(4, 9, 11, 9, cBlue); IR(4, 12, 9, 12, cBlue);
      End;
    nkSettings :
      Begin
        IR(5, 1, 10, 14, cGray); IR(1, 5, 14, 10, cGray); IR(3, 3, 12, 12, cGray);
        IR(6, 6, 9, 9, cWhite); IBox(3, 3, 12, 12, cDGray);
      End;
  End;
End;

Function KindName(K : LongInt) : String;
Begin
  Case K Of
    nkServer : KindName := 'Serveur de jeux (local)';
    nkConn : KindName := 'Connexions';
    nkUsers : KindName := 'Utilisateurs';
    nkRooms : KindName := 'Salons';
    nkGames : KindName := 'Jeux';
    nkMatches : KindName := 'Parties en ligne';
    nkStats : KindName := 'Statistiques';
    nkTrophies : KindName := 'Troph'#130'es';
    nkRanking : KindName := 'Classements';
    nkRes : KindName := 'Ressources';
    nkLog : KindName := 'Journal';
    nkSettings : KindName := 'Param'#138'tres';
  Else
    KindName := '';
  End;
End;

Function KindHelp(K : LongInt) : String;
Begin
  Case K Of
    nkServer : KindHelp := 'Protocole GNP/1 sur TCP ' + IStr(SrvPort) + ', relais en temps r'#130'el.';
    nkConn : KindHelp := 'Joueurs connect'#130's au serveur (et ceux qui s''authentifient).';
    nkUsers : KindHelp := 'Comptes : mot de passe (jamais transmis) ou clef d''acc'#138's.';
    nkRooms : KindHelp := 'Salons de 2 '#133' 8 joueurs ; la partie commence quand il est plein.';
    nkGames : KindHelp := 'Ce que le serveur relaie pour chaque jeu (API GAMENET.DLL).';
    nkMatches : KindHelp := 'Parties jou'#130'es sur ce serveur (MATCHES.TXT).';
    nkStats : KindHelp := 'Cumul des statistiques envoy'#130'es par les postes (GAMERS.DLL).';
    nkTrophies : KindHelp := 'Troph'#130'es gagn'#130's sur tous les postes OS2-Zero.';
    nkRanking : KindHelp := 'Cote Elo de chaque joueur, par jeu (parties en ligne).';
    nkRes : KindHelp := 'Activit'#130' des 60 derni'#138'res secondes et m'#130'moire utilis'#130'e.';
    nkLog : KindHelp := 'Ev'#130'nements du serveur (' + DataDir + '\GAMESRV.LOG).';
    nkSettings : KindHelp := 'R'#130'glages du serveur (' + DataDir + '\GAMESRV.CFG).';
  Else
    KindHelp := '';
  End;
End;

{ --- CONFIG.SYS : RUN=...GAMESRV.EXE /START /MIN --- }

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
  If S = '' Then S := 'C:\GAMESRV.EXE';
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
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('GAMESRV', L) > 0) Then On_ := True;
        L := '';
      End
      Else If Length(L) < 250 Then L := L + Chr(B.P^[K]);
    BufFree(B);
  End;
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
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('GAMESRV', U) > 0) Then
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

{ --- tache du serveur --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  ServerLoop;
  SrvRun := False;
End;

Procedure StartServer;
Var T : LongInt;
Begin
  If SrvRun Then Exit;
  SrvStop := False;
  SrvMsg := '';
  SrvRun := True;
  If DosCreateThread(LongInt(@SrvTid), LongInt(@SrvThread), 0, 0, 262144) <> 0 Then
  Begin
    SrvRun := False;
    SrvMsg := 'impossible de cr'#130'er la t'#131'che du serveur';
    Exit;
  End;
  { la tache ouvre le port ; un echec la termine tout de suite }
  T := PTicks;
  While SrvRun And (SrvListen < 0) And (PTicks - T < 3000) Do PSleep(50);
End;

Procedure StopServer;
Var T : LongInt;
Begin
  If Not SrvRun Then Exit;
  SrvStop := True;
  T := PTicks;
  While SrvRun And (PTicks - T < 5000) Do PSleep(50);
End;

{ ==================================================================== }
{ Arbre                                                                 }
{ ==================================================================== }

Procedure AddNode(K, Lv : LongInt; Kids : Boolean);
Begin
  If NNode >= MaxNode Then Exit;
  NKind[NNode] := K; NLev[NNode] := Lv; NKids[NNode] := Kids;
  Inc(NNode);
End;

Procedure BuildTree;
Var I : LongInt;
Begin
  NNode := 0;
  AddNode(nkServer, 0, True);
  If ExpServer Then
  Begin
    AddNode(nkConn, 1, False);
    AddNode(nkUsers, 1, False);
    AddNode(nkRooms, 1, False);
    AddNode(nkGames, 1, False);
    AddNode(nkMatches, 1, False);
    AddNode(nkStats, 1, True);
    If ExpStats Then
    Begin
      AddNode(nkTrophies, 2, False);
      AddNode(nkRanking, 2, False);
    End;
    AddNode(nkRes, 1, False);
    AddNode(nkLog, 1, False);
    AddNode(nkSettings, 1, False);
  End;
  NSel := 0;
  For I := 0 To NNode - 1 Do If NKind[I] = SelKind Then NSel := I;
End;

Function NodeOpen(I : LongInt) : Boolean;
Begin
  Case NKind[I] Of
    nkServer : NodeOpen := ExpServer;
    nkStats : NodeOpen := ExpStats;
  Else
    NodeOpen := False;
  End;
End;

Procedure SetOpen(I : LongInt; V : Boolean);
Begin
  Case NKind[I] Of
    nkServer : ExpServer := V;
    nkStats : ExpStats := V;
  End;
End;

Function TreeRows : LongInt;
Begin
  TreeRows := MaxI(1, (CH - TbH - SbH - 8) Div RowH);
End;

Procedure PaintTree;
Var I, Y, X, Rows, Y0, D : LongInt; S : String;
Begin
  Y0 := TbH;
  Sunken(0, Y0, TreeW - 1, CH - SbH - 1, cWhite);
  Rows := TreeRows;
  If NSel < NTop Then NTop := NSel;
  If NSel >= NTop + Rows Then NTop := NSel - Rows + 1;
  If NTop > MaxI(0, NNode - Rows) Then NTop := MaxI(0, NNode - Rows);
  If NTop < 0 Then NTop := 0;
  For I := NTop To MinI(NNode - 1, NTop + Rows - 1) Do
  Begin
    Y := Y0 + 4 + (I - NTop) * RowH;
    X := 16 + NLev[I] * 16;
    { traits pointilles d'OS/2 }
    If NLev[I] > 0 Then
    Begin
      D := 0;
      While D < 8 Do
      Begin
        FBar(X - 10 + D, Y + 8, X - 10 + D, Y + 8, cGray);
        Inc(D, 2);
      End;
      D := 0;
      While D < RowH Do
      Begin
        FBar(X - 10, Y - 9 + D, X - 10, Y - 9 + D, cGray);
        Inc(D, 2);
      End;
    End;
    If NKids[I] Then
    Begin
      FBar(X - 14, Y + 4, X - 6, Y + 12, cWhite);
      Box(X - 14, Y + 4, X - 6, Y + 12, cGray);
      HLine(X - 12, X - 8, Y + 8, cBlack);
      If Not NodeOpen(I) Then VLine(X - 10, Y + 6, Y + 10, cBlack);
    End;
    Icon(NKind[I], X - 2, Y + 1, 1);
    Case NKind[I] Of
      nkServer : S := 'Serveur de jeux';
      nkMatches : S := 'Parties';
    Else
      S := KindName(NKind[I]);
    End;
    S := Fit(S, TreeW - X - 22);
    If I = NSel Then
    Begin
      FBar(X + 17, Y, X + 19 + Length(S) * 8, Y + 17, cNavy);
      OutTxt(X + 18, Y + 1, S, cWhite, cNavy);
    End
    Else OutTxt(X + 18, Y + 1, S, cBlack, cWhite);
  End;
End;

{ ==================================================================== }
{ Panneau de droite : controles, etiquettes, listes                     }
{ ==================================================================== }

Function PanX0 : LongInt;
Begin
  PanX0 := TreeW + 4;
End;

Function PanX1 : LongInt;
Begin
  PanX1 := CW - 1;
End;

Function PanY0 : LongInt;
Begin
  PanY0 := TbH + HdrH;
End;

Function PanY1 : LongInt;
Begin
  PanY1 := CH - SbH - 1;
End;

{ position reelle d'un controle (indicateurs : 1 largeur jusqu'au bord,
  2 hauteur jusqu'en bas, 4 colle en bas, 8 hauteur jusqu'en bas en
  laissant la ligne de details) }
Procedure PlaceCtl(I : LongInt);
Var X, Y, W, H : LongInt;
Begin
  X := PanX0 + CtlX[I]; Y := PanY0 + CtlY[I]; W := CtlW[I]; H := CtlHt[I];
  If (CtlFl[I] And 4) <> 0 Then Y := PanY1 - CtlY[I];
  If (CtlFl[I] And 1) <> 0 Then W := PanX1 - 8 - X;
  If (CtlFl[I] And 2) <> 0 Then H := PanY1 - 40 - Y;
  If (CtlFl[I] And 8) <> 0 Then H := PanY1 - 62 - Y;
  If X + W > PanX1 - 6 Then W := PanX1 - 6 - X;
  If W < 20 Then W := 20;
  If H < 18 Then H := 18;
  Dummy := WinSetWindowPos(CtlH[I], 0, X, CH - Y - H, W, H, SWP_MOVE Or SWP_SIZE);
End;

Function AddCtl(Cls, Style : LongInt; Txt : String; X, Y, W, H, Fl, Id : LongInt) : LongInt;
Var Hw : LongInt;
Begin
  AddCtl := 0;
  If NCtl >= MaxCtl Then Exit;
  Hw := WinCreateWindow(Client, Cls, Z(Txt), WS_VISIBLE Or WS_TABSTOP Or Style, 0, 0, W, H, Client, HWND_TOP, Id, 0, 0);
  If Hw = 0 Then Exit;
  CtlH[NCtl] := Hw; CtlX[NCtl] := X; CtlY[NCtl] := Y; CtlW[NCtl] := W; CtlHt[NCtl] := H; CtlFl[NCtl] := Fl;
  CtlId[NCtl] := Id;
  PlaceCtl(NCtl);
  Inc(NCtl);
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(Hw, EM_SETTEXTLIMIT, 100, 0);
  AddCtl := Hw;
End;

Function CtlById(Id : LongInt) : LongInt;
Var I : LongInt;
Begin
  CtlById := 0;
  For I := 0 To NCtl - 1 Do If CtlId[I] = Id Then CtlById := CtlH[I];
End;

Procedure AddLbl(X, Y : LongInt; S : String; C : LongInt);
Begin
  If NLbl >= MaxLbl Then Exit;
  LblX[NLbl] := X; LblY[NLbl] := Y; LblS[NLbl] := S; LblC[NLbl] := C;
  Inc(NLbl);
End;

Procedure GrayBg(H : LongInt);
Var C : LongInt;
Begin
  C := cSilver;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function Field(Lbl, Val : String; Y, W : LongInt; Pass : Boolean) : LongInt;
Var St : LongInt;
Begin
  AddLbl(10, Y + 2, Lbl, cBlack);
  St := ES_AUTOSCROLL Or ES_MARGIN;
  If Pass Then St := St Or ES_UNREADABLE;
  Field := AddCtl(WC_ENTRYFIELD, St, Val, 214, Y, W, 20, 0, idCtl + 10 + FieldN);
  Inc(FieldN);
End;

Function ChkBox(Lbl : String; On_ : Boolean; X, Y, Id : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := AddCtl(WC_BUTTON, BS_AUTOCHECKBOX, Lbl, X, Y, Length(Lbl) * 8 + 28, 20, 0, Id);
  GrayBg(H);
  If On_ Then Dummy := WinSendMsg(H, BM_SETCHECK, 1, 0);
  ChkBox := H;
End;

Function Checked(Id : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(CtlById(Id), BM_QUERYCHECK, 0, 0) = 1;
End;

Function FieldVal(N : LongInt) : String;
Begin
  FieldVal := Trim(WinText(CtlById(idCtl + 10 + N)));
End;

{ bouton en bas du panneau ; X en points depuis la gauche du panneau }
Var BtnX : LongInt;

Procedure Btn(S : String; Cmd : LongInt);
Var W : LongInt;
Begin
  W := Length(S) * 8 + 12;
  Dummy := AddCtl(WC_BUTTON, BS_PUSHBUTTON, S, BtnX, 32, W, 26, 4, Cmd);
  BtnX := BtnX + W + 6;
End;

{ liste du panneau (police a chasse fixe : colonnes alignees) ; Fl 2 :
  jusqu'aux boutons, 8 : en laissant une ligne de details }
Procedure MakeList(Hdr : String; Y, Fl : LongInt);
Begin
  ListHdr := Hdr; ListY := Y;
  ListH := AddCtl(WC_LISTBOX, 0, '', 6, Y + 20, 100, 100, 1 Or Fl, idList);
  NCur := 0;
End;

Function LSel : LongInt;
Var R : LongInt;
Begin
  If ListH = 0 Then R := -1 Else R := WinSendMsg(ListH, LM_QUERYSELECTION, -1, 0);
  If (R < 0) Or (R >= NCur) Then R := -1;
  LSel := R;
End;

{ ligne suivante de la liste a afficher }
Procedure LPut(S : String; Key : LongInt);
Begin
  If NNew >= MaxLine Then Exit;
  LNew[NNew] := Copy(S, 1, 90); LKey[NNew] := Key;
  Inc(NNew);
End;

{ mettre la liste a jour sans tout effacer (la selection et le defilement
  restent ou ils sont) }
Procedure LSync;
Var K : LongInt;
Begin
  If ListH = 0 Then Exit;
  For K := 0 To MinI(NCur, NNew) - 1 Do
    If LCur[K] <> LNew[K] Then
    Begin
      Dummy := WinSendMsg(ListH, LM_SETITEMTEXT, K, Z(LNew[K]));
      LCur[K] := LNew[K];
    End;
  While NCur > NNew Do
  Begin
    Dec(NCur);
    Dummy := WinSendMsg(ListH, LM_DELETEITEM, NCur, 0);
  End;
  While NCur < NNew Do
  Begin
    Dummy := WinSendMsg(ListH, LM_INSERTITEM, -1, Z(LNew[NCur]));
    LCur[NCur] := LNew[NCur];
    Inc(NCur);
  End;
End;

Procedure ClearPanel;
Var I : LongInt;
Begin
  For I := 0 To NCtl - 1 Do Dummy := WinDestroyWindow(CtlH[I]);
  NCtl := 0; NLbl := 0; ListH := 0; ListHdr := ''; FieldN := 0; NCur := 0; NNew := 0; Detail := '';
  BtnX := 6;
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure InvalBand(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

{ ==================================================================== }
{ Contenu des listes                                                    }
{ ==================================================================== }

Function ConnState(C : LongInt) : String;
Begin
  Case Conns[C].State Of
    csHello, csAuth : ConnState := 'connexion';
    csReady :
      If Conns[C].Room < 0 Then ConnState := 'hall'
      Else If Rooms[Conns[C].Room].State = 1 Then ConnState := 'en jeu'
      Else ConnState := 'salon';
  Else
    ConnState := '';
  End;
End;

Function KindTxt(K : LongInt) : String;
Begin
  Case K Of
    0 : KindTxt := 'mot de passe';
    1 : KindTxt := 'clef';
  Else
    KindTxt := 'invit'#130;
  End;
End;

{ jeux connus : ce que le serveur relaie (les donnees elles-memes restent
  propres a chaque jeu ; le serveur ne les lit pas) }
Const
  NKnown = 14;
  KnownId : Array[0..NKnown - 1] Of String[10] =
    ('BLOX', 'CHARS', 'BATTLE', 'CHESS', 'CHECKERS', 'POWER4', 'BILLARD', 'SOCCER', 'TTT', 'BACKGAM', 'IMMOPOLI', 'ZEROSPAC', 'HOCKEY',
     'LORENZOK');
  KnownNm : Array[0..NKnown - 1] Of String[20] =
    ('Blox', 'Bataille de chars', 'Bataille navale', 'Echecs', 'Dames', 'Puissance 4', 'Billard', 'Soccer',
     'Tic-Tac-Toe', 'Backgammon', 'Immopolis', 'ZeroSpace', 'Hockey', 'Lorenzo Kart');
  KnownHow : Array[0..NKnown - 1] Of String[90] =
    ('temps r'#130'el : m'#136'me suite de pi'#138'ces (graine commune), lignes envoy'#130'es, puits',
     'temps r'#130'el : position, direction et tirs des chars, briques d'#130'truites, pointage',
     'tour '#133' tour : tirs (case) et r'#130'ponses (eau, touch'#130', coul'#130'), flotte cach'#130'e',
     'tour '#133' tour : coups (case de d'#130'part, case d''arriv'#130'e, promotion), pendule',
     'tour '#133' tour : coups et prises multiples',
     'tour '#133' tour : colonne jou'#130'e',
     'tour '#133' tour : angle et force du coup, puis position des billes',
     'temps r'#130'el : joueurs, ballon et buts',
     'tour '#133' tour : case jou'#130'e',
     'tour '#133' tour : d'#130's (graine commune) et pions d'#130'plac'#130's',
     'de 2 '#133' 6 : l''h'#147'te tire les d'#130's, applique les r'#138'gles et diffuse l'''#130'tat ; choix des autres',
     'temps r'#130'el, 2 '#133' 6 : l''h'#147'te simule l''ar'#138'ne et diffuse l'''#130'tat ; commandes des autres',
     'temps r'#130'el : l''h'#147'te simule le match (joueurs, rondelle, arbitres) ; commandes de l''invit'#130,
     'course, 2 '#133' 8 : l''h'#147'te simule karts, objets et IA, diffuse l'''#130'tat ; commandes des autres');

Function GameTitle(G : String) : String;
Var K : LongInt;
Begin
  GameTitle := G;
  For K := 0 To NKnown - 1 Do If UpStr(G) = KnownId[K] Then GameTitle := KnownNm[K];
End;

Procedure FillList;
Var C, R, K, J, N, N2, Best, Bi : LongInt; S, G : String; Done : Array[0..MaxRate - 1] Of Boolean;
    Gm : Array[0..63] Of String[16]; NGm : LongInt;

  Procedure AddGame(X : String);
  Var I : LongInt;
  Begin
    If X = '' Then Exit;
    For I := 0 To NGm - 1 Do If UpStr(Gm[I]) = UpStr(X) Then Exit;
    If NGm < 64 Then
    Begin
      Gm[NGm] := UpStr(X); Inc(NGm);
    End;
  End;

Begin
  If ListH = 0 Then Exit;
  NNew := 0;
  Case SelKind Of
    nkConn :
      For C := 0 To MaxConn - 1 Do
        If Conns[C].State <> csFree Then
          With Conns[C] Do
          Begin
            If User = '' Then S := '?' Else S := User;
            If Kind = 2 Then S := '*' + S;
            S := PadR(S, 11) + PadR(IpStr(Ip), 15) + PadR(Game, 9);
            If Room >= 0 Then S := S + PadR(IStr(Rooms[Room].Id), 6) Else S := S + PadR('-', 6);
            If PingMs >= 0 Then S := S + PadR(IStr(PingMs) + ' ms', 8) Else S := S + PadR('-', 8);
            LPut(S + ConnState(C), C);
          End;
    nkUsers :
      For K := 0 To NUsers - 1 Do
      Begin
        S := PadR(UName[K], 13) + PadR(KindTxt(UKind[K]), 13) + PadL(IStr(UGames[K]), 7) + PadL(IStr(UWins[K]), 8) + ' ';
        If ULocked[K] <> 0 Then S := S + 'bloqu'#130 Else S := S + 'actif';
        LPut(S, K);
      End;
    nkRooms :
      For R := 0 To MaxRooms - 1 Do
        If Rooms[R].Used Then
          With Rooms[R] Do
          Begin
            S := PadR(IStr(Id), 4) + PadR(Game, 9) + PadR(Copy(Name, 1, 15), 16) + PadR(IStr(N) + '/' + IStr(MaxN), 8);
            If State = 1 Then S := S + PadR('en jeu', 8) Else S := S + PadR('attente', 8);
            LPut(S + IStr(Pkts), Id);
          End;
    nkGames :
      Begin
        NGm := 0;
        For K := 0 To NKnown - 1 Do AddGame(KnownId[K]);
        For R := 0 To MaxRooms - 1 Do If Rooms[R].Used Then AddGame(Rooms[R].Game);
        For K := 0 To MatchN - 1 Do AddGame(MGame[K]);
        For K := 0 To NGm - 1 Do
        Begin
          N := 0; N2 := 0;
          For R := 0 To MaxRooms - 1 Do
            If Rooms[R].Used And (UpStr(Rooms[R].Game) = Gm[K]) Then
            Begin
              Inc(N); N2 := N2 + Rooms[R].N;
            End;
          J := 0;
          For R := 0 To MatchN - 1 Do If UpStr(MGame[R]) = Gm[K] Then Inc(J);
          LPut(PadR(Gm[K], 9) + PadR(Copy(GameTitle(Gm[K]), 1, 18), 19) + PadL(IStr(N), 7) + PadL(IStr(N2), 8) + PadL(IStr(J), 8), K);
        End;
      End;
    nkMatches :
      For K := 0 To MatchN - 1 Do
      Begin
        J := (MatchSeq - 1 - K + MaxMatch * 4) Mod MaxMatch;
        S := PadR(DateCourte(MT[J]), 12) + PadR(MGame[J], 9);
        If MP2[J] = '' Then S := S + MP1[J] + ' (' + IStr(MS1[J]) + ') gagne ' + IStr(MNb[J]) + ' joueurs'
        Else
        Begin
          G := MP1[J] + ' ' + IStr(MS1[J]) + ' - ' + IStr(MS2[J]) + ' ' + MP2[J];
          If MR1[J] = 2 Then G := G + ' (nul)';
          S := S + G;
        End;
        LPut(S, J);
      End;
    nkStats :
      For K := 0 To AgN - 1 Do
        LPut(PadR(AgAcct[K], 11) + PadR(AgGame[K], 9) + PadL(IStr(AgPlayed[K]), 6) + PadL(IStr(AgWon[K]), 6) +
             PadL(IStr(AgBest[K]), 8) + PadL(IStr(AgGold[K]) + '/' + IStr(AgSilver[K]) + '/' + IStr(AgBronze[K]), 8) +
             PadL(IStr(AgPosts[K]), 5), K);
    nkTrophies :
      For K := 0 To TrN - 1 Do
      Begin
        Case TrMedal[K] Of
          1 : S := 'or';
          2 : S := 'argent';
        Else
          S := 'bronze';
        End;
        LPut(PadR(TrAcct[K], 11) + PadR(TrGame[K], 9) + PadR(S, 8) + PadR(IStr(TrDate[K] Mod 100) + '/' +
             Pad2((TrDate[K] Div 100) Mod 100) + '/' + IStr(TrDate[K] Div 10000), 12) + PadL(IStr(TrScore[K]), 8), K);
      End;
    nkRanking :
      Begin
        { par jeu, puis par cote decroissante }
        For K := 0 To RN - 1 Do Done[K] := False;
        G := ''; J := 0;
        For N := 0 To RN - 1 Do
        Begin
          Bi := -1; Best := 0;
          For K := 0 To RN - 1 Do
            If Not Done[K] Then
              If (Bi < 0) Or (UpStr(RGame[K]) < UpStr(RGame[Bi])) Or
                 ((UpStr(RGame[K]) = UpStr(RGame[Bi])) And (RElo[K] > Best)) Then
              Begin
                Bi := K; Best := RElo[K];
              End;
          If Bi < 0 Then Break;
          Done[Bi] := True;
          If UpStr(RGame[Bi]) <> G Then
          Begin
            G := UpStr(RGame[Bi]); J := 0;
          End;
          Inc(J);
          LPut(PadR(RGame[Bi], 10) + PadL(IStr(J), 4) + '  ' + PadR(RName[Bi], 15) + PadL(IStr(RElo[Bi]), 6) + '  ' +
               IStr(RW[Bi]) + '-' + IStr(RL[Bi]) + '-' + IStr(RD[Bi]), Bi);
        End;
      End;
    nkLog :
      Begin
        N := MinI(LogSeq, 200);
        For K := LogSeq - N To LogSeq - 1 Do LPut(LogRing[K Mod 200], K);
      End;
  End;
  LSync;
End;

{ details de la ligne choisie (sous la liste) }
Procedure FillDetail;
Var I, K, C, R : LongInt; S : String;
Begin
  I := LSel;
  S := '';
  If I >= 0 Then
  Begin
    K := LKey[I];
    Case SelKind Of
      nkConn :
        If (K >= 0) And (K < MaxConn) And (Conns[K].State <> csFree) Then
          With Conns[K] Do
            S := 'Poste ' + Station + ', ' + KindTxt(Kind) + ', depuis ' + Duree((PTicks - T0) Div 1000) + ', re'#135'u ' +
                 Octets(BIn) + ', envoy'#130' ' + Octets(BOut) + ', perdus ' + IStr(Drop) + '.';
      nkUsers :
        If K < NUsers Then
          S := 'Cr'#130#130' le ' + DateCourte(UCreated[K]) + ', derni'#138're connexion : ' + DateCourte(ULast[K]) + '.';
      nkRooms :
        Begin
          R := RoomOf(K);
          If R >= 0 Then
            With Rooms[R] Do
            Begin
              S := 'Joueurs : ';
              For C := 0 To MaxN - 1 Do
                If Conn[C] >= 0 Then
                Begin
                  S := S + PName[C];
                  If C = Host Then S := S + ' (h'#147'te)';
                  S := S + ' ';
                End;
              S := S + '- ' + IStr(Games) + ' partie(s), ' + Octets(Bytes) + ' relay'#130's.';
            End;
        End;
      nkGames :
        Begin
          S := 'Jeu sans description (donn'#130'es relay'#130'es telles quelles).';
          For C := 0 To NKnown - 1 Do
            If Copy(LCur[I], 1, Length(KnownId[C])) = KnownId[C] Then
              If LCur[I][Length(KnownId[C]) + 1] = ' ' Then S := KnownHow[C];
        End;
      nkMatches :
        If (K >= 0) And (K < MaxMatch) Then S := 'Dur'#130'e : ' + Duree(MDur[K]) + '.';
      nkTrophies :
        If K < TrN Then S := 'Raison : ' + TrReason[K];
      nkStats :
        If K < AgN Then S := 'Total ' + IStr(AgTotal[K]) + ' points, ' + Duree(AgSecs[K]) + ' de jeu, perdues ' +
                             IStr(AgLost[K]) + '.';
    End;
  End;
  If S <> Detail Then
  Begin
    Detail := S;
    InvalBand(PanX0, PanY1 - 60, PanX1 + 1, PanY1 - 38);
  End;
End;

{ ==================================================================== }
{ Construction du panneau                                               }
{ ==================================================================== }

Procedure BuildPanel;
Begin
  ClearPanel;
  Case SelKind Of
    nkServer :
      Begin
        Dummy := ChkBox('D'#130'marrer avec OS2-Zero (ligne RUN= de CONFIG.SYS)', AutoStartOn, 10, 214, idAutoChk);
        If SrvRun Then Btn('Arr'#136'ter', cmStop) Else Btn('D'#130'marrer', cmStart);
        Btn('Red'#130'marrer', cmRestart);
        Btn('Message '#133' tous...', cmBroadcast);
      End;
    nkConn :
      Begin
        MakeList('Joueur     Adresse        Jeu      Salon Ping    Etat', 4, 8);
        Btn('D'#130'connecter', cmKick);
        Btn('Message '#133' tous...', cmBroadcast);
      End;
    nkUsers :
      Begin
        MakeList('Compte       Sorte        Parties Gagn'#130'es Etat', 4, 8);
        Btn('Compte...', cmUserNew);
        Btn('Clef...', cmKeyNew);
        Btn('Passe...', cmUserPw);
        Btn('Bloquer', cmUserLock);
        Btn('Supprimer', cmUserDel);
      End;
    nkRooms :
      Begin
        MakeList('N'#248'  Jeu      Nom             Joueurs Etat    Paquets', 4, 8);
        Btn('Fermer le salon', cmCloseRoom);
        Btn('Message '#133' tous...', cmBroadcast);
      End;
    nkGames :
      Begin
        MakeList('Code     Jeu                 Salons Joueurs Parties', 4, 8);
        Btn('Protocole et API...', cmProto);
      End;
    nkMatches :
      Begin
        MakeList('Date        Jeu      R'#130'sultat', 4, 8);
        Btn('Actualiser', cmRefresh);
      End;
    nkStats :
      Begin
        AggLoad;
        LastStatsSeq := StStats;
        MakeList('Joueur     Jeu      Jou'#130'es Gagn.  Record   O/A/B Post.', 4, 8);
        Btn('Actualiser', cmRefresh);
        Btn('Exporter le cumul...', cmExport);
      End;
    nkTrophies :
      Begin
        AggLoad;
        LastStatsSeq := StStats;
        MakeList('Joueur     Jeu      M'#130'daille Date        Pointage', 4, 8);
        Btn('Actualiser', cmRefresh);
      End;
    nkRanking :
      Begin
        MakeList('Jeu       Rang Joueur           Cote  V-D-N', 4, 2);
        Btn('Actualiser', cmRefresh);
      End;
    nkRes : ;
    nkLog :
      Begin
        MakeList('', -18, 2);
        Btn('Actualiser', cmRefresh);
      End;
    nkSettings :
      Begin
        Dummy := Field('Port TCP :', IStr(CfgPort), 4, 80, False);
        Dummy := Field('Nom du serveur :', CfgName, 26, 210, False);
        Dummy := Field('Message du jour :', CfgMotd, 48, 210, False);
        Dummy := Field('Connexions (1 '#133' ' + IStr(MaxConn) + ') :', IStr(CfgMaxConn), 70, 60, False);
        Dummy := Field('Salons (1 '#133' ' + IStr(MaxRooms) + ') :', IStr(CfgMaxRooms), 92, 60, False);
        Dummy := Field('Paquets par seconde :', IStr(CfgRate), 114, 60, False);
        Dummy := Field('Inactivit'#130' (secondes) :', IStr(CfgIdle), 136, 60, False);
        Dummy := Field('Echecs avant verrou :', IStr(CfgMaxFail), 158, 60, False);
        Dummy := Field('Verrouillage (minutes) :', IStr(CfgLockMin), 180, 60, False);
        Dummy := ChkBox('Invit'#130's', CfgGuests, 10, 204, idCtl + 30);
        Dummy := ChkBox('Mots de passe', CfgPwAuth, 120, 204, idCtl + 31);
        Dummy := ChkBox('Journal', CfgLog, 270, 204, idCtl + 32);
        Btn('Appliquer', cmApply);
      End;
  End;
  FillList;
  Redraw;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure PaintToolbar;
Var X, J : LongInt;

  Procedure TBtn(Ic : LongInt; Dis : Boolean);
  Var C : LongInt;
  Begin
    Edge(X, 4, X + 25, TbH - 5, cWhite, cGray);
    IcX := X + 5; IcY := 8; IcS := 1;
    Case Ic Of
      1 : Begin
            If Dis Then C := cGray Else C := cGreen;
            For J := 0 To 6 Do VLine(IcX + 4 + J, IcY + 1 + J, IcY + 14 - J, C);
          End;
      2 : If Dis Then IR(3, 3, 12, 12, cGray) Else IR(3, 3, 12, 12, cRed);
      3 : Begin
            IR(2, 3, 4, 12, cNavy);
            For J := 0 To 5 Do VLine(IcX + 7 + J, IcY + 2 + J, IcY + 13 - J, cGreen);
          End;
      4 : Begin
            IBox(3, 3, 12, 12, cDGreen); IR(10, 1, 14, 5, cSilver); IR(11, 2, 13, 4, cDGreen); IR(8, 3, 9, 3, cDGreen);
          End;
      5 : Begin
            Icon(nkUsers, IcX, IcY, 1); IR(10, 0, 15, 5, cYellow); IBox(10, 0, 15, 5, cBrown);
          End;
      6 : Begin
            IR(1, 3, 14, 11, cWhite); IBox(1, 3, 14, 11, cBlack); IR(4, 12, 6, 14, cBlack); IR(3, 5, 12, 5, cBlue);
            IR(3, 8, 9, 8, cBlue);
          End;
    End;
    Inc(X, 28);
  End;

Begin
  FBar(0, 0, CW - 1, TbH - 1, cSilver);
  HLine(0, CW - 1, TbH - 1, cGray); HLine(0, CW - 1, 0, cWhite);
  X := 6;
  TBtn(1, SrvRun); TBtn(2, Not SrvRun); TBtn(3, False);
  Inc(X, 8); VLine(X - 5, 5, TbH - 6, cGray); VLine(X - 4, 5, TbH - 6, cWhite);
  TBtn(4, False);
  Inc(X, 8); VLine(X - 5, 5, TbH - 6, cGray); VLine(X - 4, 5, TbH - 6, cWhite);
  TBtn(5, False); TBtn(6, Not SrvRun);
  If SrvRun Then
  Begin
    FBar(CW - 120, 11, CW - 111, 20, cGreen); OutTxt(CW - 104, 7, 'En marche', cBlack, cSilver);
  End
  Else
  Begin
    FBar(CW - 120, 11, CW - 111, 20, cRed); OutTxt(CW - 104, 7, 'Arr'#136't'#130, cBlack, cSilver);
  End;
  Box(CW - 120, 11, CW - 111, 20, cBlack);
End;

Procedure PaintHeader;
Var X, Y : LongInt;
Begin
  X := PanX0; Y := TbH;
  FBar(X, Y, PanX1, Y + HdrH - 1, cWhite);
  HLine(X, PanX1, Y + HdrH - 1, cGray);
  Icon(SelKind, X + 6, Y + 6, 2);
  OutTxt(X + 46, Y + 4, Fit(KindName(SelKind), PanX1 - X - 50), cNavy, cWhite);
  OutTxt(X + 46, Y + 22, Fit(KindHelp(SelKind), PanX1 - X - 50), cGray, cWhite);
End;

Function NReady : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  For C := 0 To MaxConn - 1 Do If Conns[C].State = csReady Then Inc(N);
  NReady := N;
End;

Function NPlaying : LongInt;
Var R, N : LongInt;
Begin
  N := 0;
  For R := 0 To MaxRooms - 1 Do If Rooms[R].Used And (Rooms[R].State = 1) Then Inc(N);
  NPlaying := N;
End;

{ accueil : deux colonnes de valeurs }
Procedure PaintServer;
Var X, Y, X2 : LongInt; S : String;

  Procedure Row(L, V : String);
  Begin
    OutTxt(X, Y, L, cBlack, cSilver);
    OutTxt(X2, Y, Fit(V, PanX1 - X2 - 6), cNavy, cSilver);
    Inc(Y, 18);
  End;

Begin
  X := PanX0 + 10; X2 := PanX0 + 182; Y := PanY0 + 6;
  If SrvRun Then S := 'en marche depuis ' + Duree((PTicks - SrvT0) Div 1000)
  Else If SrvMsg <> '' Then S := 'arr'#136't'#130' : ' + SrvMsg
  Else S := 'arr'#136't'#130;
  Row('Etat :', S);
  If MyIpAddr <> 0 Then S := IpStr(MyIpAddr) + ', port ' + IStr(SrvPort) Else S := 'port ' + IStr(SrvPort);
  Row('Adresse :', S + ' (TCP, GNP/1)');
  Row('Nom :', CfgName);
  Row('Connexions :', IStr(ConnCount) + ' / ' + IStr(CfgMaxConn) + ' (' + IStr(NReady) + ' joueur(s))');
  Row('Salons :', IStr(RoomCount) + ' / ' + IStr(CfgMaxRooms) + ' (' + IStr(NPlaying) + ' partie(s) en cours)');
  If CfgGuests Then S := 'accept'#130's' Else S := 'refus'#130's';
  Row('Comptes :', IStr(NUsers) + ', invit'#130's ' + S);
  Row('Parties termin'#130'es :', IStr(StMatches) + ' (depuis le d'#130'marrage)');
  Row('Paquets relay'#130's :', IStr(StPkt) + ', perdus ' + IStr(StDropped));
  Row('Trafic :', 're'#135'u ' + Octets(StBytesIn) + ', envoy'#130' ' + Octets(StBytesOut));
  Row('Authentifications :', IStr(StAuthOk) + ' r'#130'ussies, ' + IStr(StAuthFail) + ' refus'#130'es, ' + IStr(StRefused) +
      ' rejets');
  Row('Statistiques re'#135'ues :', IStr(StStats) + ' envoi(s) de postes');
End;

{ ressources : quatre petits graphiques (60 dernieres secondes) }
Type
  THist = Array[0..HistN - 1] Of LongInt;
  PHist = ^THist;

Procedure PaintRes;
Var Gw, Gh, Gx, Gy, I : LongInt; S : String;

  Procedure Graph(X, Y : LongInt; Title : String; Pa, Div_, C : LongInt; Unite : String);
  Var K, Mx, V, P, Px, Py, Qx, Qy : LongInt; A : PHist;
  Begin
    A := Pointer(Pa);
    Mx := 1;
    For K := 0 To HistN - 1 Do If A^[K] Div Div_ > Mx Then Mx := A^[K] Div Div_;
    OutTxt(X, Y, Fit(Title + ' (max ' + IStr(Mx) + Unite + ')', Gw), cBlack, cSilver);
    Sunken(X, Y + 18, X + Gw - 1, Y + 18 + Gh, cBlack);
    For K := 1 To 3 Do HLine(X + 1, X + Gw - 2, Y + 18 + K * Gh Div 4, cDGray);
    Qx := 0; Qy := 0;
    For K := 0 To HistN - 1 Do
    Begin
      P := (HistPos + K) Mod HistN;
      V := A^[P] Div Div_;
      Px := X + 2 + K * (Gw - 5) Div (HistN - 1);
      Py := Y + 18 + Gh - 2 - V * (Gh - 4) Div Mx;
      If K > 0 Then DLine(Qx, Qy, Px, Py, C);
      Qx := Px; Qy := Py;
    End;
  End;

Begin
  Gw := (PanX1 - PanX0 - 30) Div 2; Gh := 60;
  Gx := PanX0 + 10; Gy := PanY0 + 4;
  Graph(Gx, Gy, 'Connexions', LongInt(@HistConn), 1, cGreen, '');
  Graph(Gx + Gw + 10, Gy, 'Paquets/s', LongInt(@HistPkt), 1, cYellow, '');
  Graph(Gx, Gy + Gh + 26, 'Re'#135'u Ko/s', LongInt(@HistIn), 1024, cCyan, '');
  Graph(Gx + Gw + 10, Gy + Gh + 26, 'Charge %', LongInt(@HistLoad), 1, cRed, '');
  I := Gy + 2 * Gh + 56;
  S := 'M'#130'moire fixe : ' + IStr((MaxConn * (RxCap + TxCap) + SizeOf(Rooms) + SizeOf(Conns)) Div 1024) +
       ' Ko (tampons de ' + IStr(MaxConn) + ' connexions, ' + IStr(MaxRooms) + ' salons)';
  OutTxt(Gx, I, Fit(S, PanX1 - Gx - 6), cBlack, cSilver);
  S := 'T'#131'che du serveur : pile de 256 Ko, attente de 50 ms entre deux tours ;';
  OutTxt(Gx, I + 18, Fit(S, PanX1 - Gx - 6), cBlack, cSilver);
  S := 'les paquets en trop (plus de ' + IStr(CfgRate) + '/s par joueur) sont perdus.';
  OutTxt(Gx, I + 36, Fit(S, PanX1 - Gx - 6), cBlack, cSilver);
End;

Procedure PaintStatus;
Var Y, X2 : LongInt; S : String;
Begin
  Y := CH - SbH;
  FBar(0, Y, CW - 1, CH - 1, cSilver);
  HLine(0, CW - 1, Y, cWhite);
  X2 := CW - 200;
  Sunken(2, Y + 2, X2 - 4, CH - 3, cSilver);
  OutTxt(6, Y + 3, Fit(StatusMsg, X2 - 14), cBlack, cSilver);
  Sunken(X2, Y + 2, CW - 3, CH - 3, cSilver);
  If SrvRun Then S := IStr(ConnCount) + ' conn., ' + IStr(RoomCount) + ' salon(s)'
  Else S := 'Serveur arr'#136't'#130;
  OutTxt(X2 + 4, Y + 3, Fit(S, CW - X2 - 10), cBlack, cSilver);
End;

Procedure PaintPanel;
Var K : LongInt;
Begin
  FBar(PanX0 - 3, TbH, PanX0 - 1, CH - SbH - 1, cSilver);
  FBar(PanX0, PanY0, PanX1, PanY1, cSilver);
  PaintHeader;
  Case SelKind Of
    nkServer : PaintServer;
    nkRes : PaintRes;
  End;
  For K := 0 To NLbl - 1 Do
    OutTxt(PanX0 + LblX[K], PanY0 + LblY[K], Fit(LblS[K], PanX1 - PanX0 - LblX[K] - 4), LblC[K], cSilver);
  If ListHdr <> '' Then
  Begin
    Raised(PanX0 + 6, PanY0 + ListY, PanX1 - 8, PanY0 + ListY + 19);
    OutTxt(PanX0 + 10, PanY0 + ListY + 2, Fit(ListHdr, PanX1 - PanX0 - 20), cBlack, cSilver);
  End;
  If Detail <> '' Then OutTxt(PanX0 + 8, PanY1 - 58, Fit(Detail, PanX1 - PanX0 - 14), cNavy, cSilver);
End;

Procedure Paint(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PaintToolbar;
  PaintTree;
  PaintPanel;
  PaintStatus;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Selection, geometrie                                                  }
{ ==================================================================== }

Procedure Layout;
Var I : LongInt;
Begin
  TreeW := MinI(230, MaxI(170, CW * 28 Div 100));
  For I := 0 To NCtl - 1 Do PlaceCtl(I);
End;

Procedure Select(N : LongInt);
Begin
  If (N < 0) Or (N >= NNode) Then Exit;
  NSel := N;
  SelKind := NKind[N];
  BuildPanel;
End;

Procedure GoNode(K : LongInt);
Var I : LongInt;
Begin
  ExpServer := True;
  If (K = nkTrophies) Or (K = nkRanking) Then ExpStats := True;
  SelKind := K;
  BuildTree;
  For I := 0 To NNode - 1 Do If NKind[I] = K Then NSel := I;
  Select(NSel);
End;

Procedure Toggle(I : LongInt);
Begin
  If Not NKids[I] Then Exit;
  SetOpen(I, Not NodeOpen(I));
  BuildTree;
  Redraw;
End;

{ ==================================================================== }
{ Boites (fenetres de dialogue faites a la main)                        }
{ ==================================================================== }

Function Ctl(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - YTop - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (NDlgCtl < 32) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
  Begin
    DlgCtl[NDlgCtl] := C;
    Inc(NDlgCtl);
  End;
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 100, 0);
  Ctl := C;
End;

Procedure Lbl(T : String; X, Y, W : LongInt);
Begin
  GrayBg(Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Function DText(Id : LongInt) : String;
Begin
  DText := WinText(WinWindowFromID(DlgCl, Id));
End;

Procedure DClear(Id : LongInt);
Begin
  Dummy := WinSetWindowText(WinWindowFromID(DlgCl, Id), Z(''));
End;

Procedure DlgOpen(Kind : LongInt; Title : String; W, H : LongInt);
Var Fl, CX, CY : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If DlgFr <> 0 Then Exit;
  DlgKind := Kind; NDlgCtl := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GameSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  If DlgFr = 0 Then Exit;
  DlgH := H;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinEnableWindow(Frame, 0);
End;

Procedure DlgClose;
Begin
  If DlgFr = 0 Then Exit;
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; NDlgCtl := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Redraw;
End;

Procedure Buttons(Y : LongInt; Ok : String);
Begin
  Dummy := Ctl(WC_BUTTON, Ok, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, Y, MaxI(90, Length(Ok) * 8 + 20), 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, MaxI(110, Length(Ok) * 8 + 40), Y, 90, 26, idCancel);
End;

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt; Fl : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or Fl, X, Y, W, 22, Id);
End;

Procedure DFocus(Id : LongInt);
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, Id));
End;

{ 1 : compte a mot de passe (nouveau, ou changer le mot de passe) }
Procedure OpenAccount(Nm : String);
Begin
  DlgUser := Nm;
  If Nm = '' Then DlgOpen(1, 'Nouveau compte (mot de passe)', 440, 196)
  Else DlgOpen(1, 'Mot de passe de ' + Nm, 440, 196);
  Lbl('Nom du joueur :', 12, 14, 170);
  If Nm = '' Then Dummy := Entry(idE0, '', 190, 14, 236, 0)
  Else Lbl(Nm, 190, 14, 236);
  Lbl('Mot de passe :', 12, 44, 170);
  Dummy := Entry(idE0 + 1, '', 190, 44, 236, ES_UNREADABLE);
  Lbl('Confirmation :', 12, 74, 170);
  Dummy := Entry(idE0 + 2, '', 190, 74, 236, ES_UNREADABLE);
  Lbl('8 caract'#138'res au moins, lettres et chiffres.', 12, 106, 416);
  Buttons(150, 'OK');
  If Nm = '' Then DFocus(idE0) Else DFocus(idE0 + 1);
End;

Procedure AccountOk;
Var Nm, P1, P2, R : String;
Begin
  If DlgUser = '' Then Nm := Trim(DText(idE0)) Else Nm := DlgUser;
  P1 := DText(idE0 + 1); P2 := DText(idE0 + 2);
  If P1 <> P2 Then
  Begin
    MsgErr('Les deux mots de passe sont diff'#130'rents.');
    FillChar(P1, SizeOf(P1), 0); FillChar(P2, SizeOf(P2), 0);
    Exit;
  End;
  If (DlgUser = '') And (UserFind(Nm) >= 0) Then
  Begin
    MsgErr('Le compte ' + Nm + ' existe d'#130'j'#133'.');
    Exit;
  End;
  R := UserSetPw(Nm, P1);
  FillChar(P1, SizeOf(P1), 0); FillChar(P2, SizeOf(P2), 0);
  DClear(idE0 + 1); DClear(idE0 + 2);
  If R <> '' Then
  Begin
    MsgErr(R);
    Exit;
  End;
  DlgClose;
  StatusMsg := 'Compte ' + Nm + ' enregistr'#130'.';
  GoNode(nkUsers);
End;

{ 2 : clef d'acces (fichier .GSK a remettre au joueur) }
Procedure OpenKeyNew(Nm : String);
Begin
  DlgOpen(2, 'Clef d''acc'#138's d''un joueur', 470, 196);
  Lbl('Nom du joueur :', 12, 14, 150);
  Dummy := Entry(idE0, Nm, 170, 14, 286, 0);
  Lbl('Dossier du fichier :', 12, 44, 150);
  Dummy := Entry(idE0 + 1, DataDir + '\CLEFS', 170, 44, 286, 0);
  Lbl('Le fichier NOM.GSK contient une clef de 256 bits ;', 12, 76, 446);
  Lbl('copiez-le sur le poste du joueur (A:\ pour une disquette).', 12, 98, 446);
  Buttons(150, 'Cr'#130'er la clef');
  DFocus(idE0);
End;

Procedure KeyNewOk;
Var Nm, Dir, R, F : String; Key : TB32;
Begin
  Nm := Trim(DText(idE0)); Dir := Trim(DText(idE0 + 1));
  If (UserFind(Nm) >= 0) Then
    If Not Ask('Le compte ' + Nm + ' existe : remplacer son mot de passe ou sa clef par une nouvelle clef ?') Then Exit;
  If (Dir <> '') And Not PIsDir(Dir) Then PMkDir(Dir);
  R := UserNewKey(Nm, Key);
  If R <> '' Then
  Begin
    FillChar(Key, 32, 0);
    MsgErr(R);
    Exit;
  End;
  F := KeyFileWrite(Nm, Key, Dir);
  FillChar(Key, 32, 0);
  DlgClose;
  QPush(qKickUser, 0, Nm);
  If F = '' Then MsgErr('Compte ' + Nm + ' cr'#130#130', mais impossible d'''#130'crire le fichier de clef dans ' + Dir + '.')
  Else Msg('Clef d''acc'#138's de ' + Nm + ' '#130'crite dans ' + F + '.'#10#10 +
           'Remettez ce fichier au joueur : il le choisit dans la bo'#140'te "Jouer en ligne" des jeux.');
  StatusMsg := 'Clef d''acc'#138's de ' + Nm + ' cr'#130#130'e.';
  GoNode(nkUsers);
End;

{ 3 : message a tous les joueurs }
Procedure OpenBroadcast;
Begin
  DlgOpen(3, 'Message '#133' tous les joueurs', 470, 120);
  Lbl('Message :', 12, 14, 90);
  Dummy := Entry(idE0, '', 100, 14, 356, 0);
  Buttons(70, 'Envoyer');
  DFocus(idE0);
End;

Procedure BroadcastOk;
Var S : String;
Begin
  S := Trim(DText(idE0));
  DlgClose;
  If S = '' Then Exit;
  QPush(qBroadcast, 0, Copy(S, 1, 100));
  StatusMsg := 'Message envoy'#130' '#133' ' + IStr(NReady) + ' joueur(s).';
End;

{ 4 : texte d'aide (liste) }
Const
  NProto = 41;
  ProtoTxt : Array[0..NProto - 1] Of String[72] = (
    'PROTOCOLE GNP/1 (TCP, port 7700 par d'#130'faut)',
    'Trame : sorte (1 octet), longueur (2 octets), donn'#130'es (1024 au plus).',
    'Entiers en petit-boutiste ; cha'#140'ne : longueur (1 octet) puis texte.',
    '',
    'Du jeu vers le serveur :',
    ' 01 HELLO  GNP1, version, joueur, jeu, poste, nonce (16)',
    ' 02 AUTH   preuve (32 octets) ; 05 PING ; 0F BYE',
    ' 10 LIST   salons d''un jeu ; 11 CREATE jeu, nom, places (2 '#133' 8)',
    ' 12 JOIN   n'#248' du salon ; 13 QUICK jeu, places ; 14 LEAVE',
    ' 15 GO     pr'#136't (l''h'#147'te peut lancer la partie)',
    ' 20 DATA   destinataire (255 : tous) + donn'#130'es du jeu',
    ' 21 RESULT pointage (4), issue (1 gagn'#130', 0 perdu, 2 nul)',
    ' 22 STATS  0 d'#130'but, 1 suite, 2 fin (texte de GAMERS.DLL)',
    ' 23 CHAT   texte ; 24 TOP classement d''un jeu',
    '',
    'Du serveur vers le jeu :',
    ' 81 CHALLENGE nonce, sel, tours, sorte ; 82 WELCOME',
    ' 83 DENIED raison ; 91 JOINED ; 92 ROOMSTATE ; 93 PEERLEFT',
    ' 94 START  graine (4), ma place, joueurs, noms',
    ' A0 DATA   place de l''exp'#130'diteur + donn'#130'es ; A3 CHAT ; A4 TOP',
    '',
    'AUTHENTIFICATION (le mot de passe ne circule jamais) :',
    ' SP = PBKDF2-HMAC-SHA-256(mot de passe, sel, 4096)',
    '      (compte a clef : SP = la clef de 256 bits du .GSK)',
    ' preuve = HMAC(SP,"Client Key") XOR HMAC(StoredKey, message)',
    ' le serveur prouve aussi qu''il conna'#140't le compte (WELCOME).',
    '',
    'API GAMENET.DLL (pour les jeux) :',
    ' GnLobby(fen'#136'tre, jeu, titre, places) : bo'#140'te Jouer en ligne',
    ' GnLobbyEx(..., nom du salon) : idem, liste des salons (LIST)',
    ' GnSend(h, '#133', donn'#130'es, taille) ; GnNext(h, tampon, ...)',
    ' GnResult(h, pointage, issue) ; GnSyncStats(h) ; GnClose(h)',
    ' GnPoll est appel'#130' par la minuterie du jeu : rien ne bloque.',
    '',
    'FLUIDITE : une t'#131'che, select() de 50 ms, tampons fixes,',
    ' paquets de jeu perdus plut'#147't que bloquer, limite de d'#130'bit',
    ' par joueur ; fermer la fen'#136'tre arr'#136'te le serveur.',
    '',
    'FICHIERS : GAMESRV.CFG, .USR, .KEY, .LOG, MATCHES.TXT,',
    ' STATS\*.TXT (un par compte et par poste), CLEFS\*.GSK',
    '');

Procedure OpenProto;
Var H, K : LongInt;
Begin
  DlgOpen(4, 'Protocole et API du Serveur de jeux', 600, 380);
  H := Ctl(WC_LISTBOX, '', WS_TABSTOP, 10, 10, 580, 316, idDlgList);
  For K := 0 To NProto - 1 Do Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(ProtoTxt[K]));
  Dummy := Ctl(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 10, 340, 90, 26, idOk);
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

Function DlgProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Ps : LongInt;
Begin
  DlgProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), cSilver);
        Dummy := WinEndPaint(Ps);
      End;
    WM_CHAR : DlgKey(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : AccountOk;
            2 : KeyNewOk;
            3 : BroadcastOk;
          Else
            DlgClose;
          End;
        idCancel : DlgClose;
      End;
    WM_CLOSE : DlgClose;
  Else
    DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Function SelUser : String;
Var I : LongInt;
Begin
  SelUser := '';
  If SelKind <> nkUsers Then Exit;
  I := LSel;
  If (I >= 0) And (LKey[I] < NUsers) Then SelUser := UName[LKey[I]];
End;

Procedure MenuState;
Var A : LongInt;
Begin
  If MenuHw = 0 Then Exit;
  If SrvRun Then A := MIA_DISABLED Else A := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmStart Or $10000, MIA_DISABLED Or (A Shl 16));
  If SrvRun Then A := 0 Else A := MIA_DISABLED;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmStop Or $10000, MIA_DISABLED Or (A Shl 16));
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmBroadcast Or $10000, MIA_DISABLED Or (A Shl 16));
  If AutoStartOn Then A := MIA_CHECKED Else A := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmAuto Or $10000, MIA_CHECKED Or (A Shl 16));
  If CfgGuests Then A := MIA_CHECKED Else A := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmGuests Or $10000, MIA_CHECKED Or (A Shl 16));
End;

Procedure DoStart;
Begin
  SrvPort := CfgPort;
  If OptPort > 0 Then SrvPort := OptPort;
  StartServer;
  If SrvRun Then StatusMsg := 'Serveur de jeux d'#130'marr'#130' sur le port ' + IStr(SrvPort) + '.'
  Else StatusMsg := 'Le serveur ne d'#130'marre pas : ' + SrvMsg + '.';
  WasRun := SrvRun;
End;

Procedure DoStop;
Begin
  If ConnCount > 0 Then
    If Not Ask(IStr(ConnCount) + ' joueur(s) connect'#130'(s). Arr'#136'ter le serveur de jeux ?') Then Exit;
  StopServer;
  StatusMsg := 'Serveur de jeux arr'#136't'#130'.';
  WasRun := False;
End;

Procedure ApplySettings;
Var P, OldPort : LongInt;
Begin
  OldPort := CfgPort;
  P := SVal(FieldVal(0), -1);
  If (P < 1) Or (P > 65535) Then
  Begin
    MsgErr('Port invalide (1 '#133' 65535).');
    Exit;
  End;
  CfgPort := P;
  CfgName := Copy(Clean(FieldVal(1)), 1, 40);
  If CfgName = '' Then CfgName := 'Serveur de jeux OS2-Zero';
  CfgMotd := Copy(FieldVal(2), 1, 100);
  CfgMaxConn := SVal(FieldVal(3), CfgMaxConn);
  CfgMaxRooms := SVal(FieldVal(4), CfgMaxRooms);
  CfgRate := SVal(FieldVal(5), CfgRate);
  CfgIdle := SVal(FieldVal(6), CfgIdle);
  CfgMaxFail := SVal(FieldVal(7), CfgMaxFail);
  CfgLockMin := SVal(FieldVal(8), CfgLockMin);
  CfgGuests := Checked(idCtl + 30);
  CfgPwAuth := Checked(idCtl + 31);
  CfgLog := Checked(idCtl + 32);
  If (CfgMaxConn < 1) Or (CfgMaxConn > MaxConn) Then CfgMaxConn := MaxConn;
  If (CfgMaxRooms < 1) Or (CfgMaxRooms > MaxRooms) Then CfgMaxRooms := MaxRooms;
  If (CfgRate < 10) Or (CfgRate > 1000) Then CfgRate := 120;
  If (CfgIdle < 15) Or (CfgIdle > 3600) Then CfgIdle := 120;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
  If Not CfgSave Then
  Begin
    MsgErr('Impossible d'''#130'crire ' + DataDir + '\GAMESRV.CFG.');
    Exit;
  End;
  LogMsg('Param'#138'tres modifi'#130's.');
  StatusMsg := 'Param'#138'tres enregistr'#130's.';
  If SrvRun And (CfgPort <> OldPort) And (OptPort = 0) Then
    If Ask('Le port a chang'#130'. Red'#130'marrer le serveur de jeux maintenant ?') Then
    Begin
      StopServer;
      DoStart;
    End;
  BuildPanel;
  MenuState;
End;

Procedure ExportCumul;
Var F : String;
Begin
  AggLoad;
  F := DataDir + '\CUMUL.TXT';
  If AggExport(F) Then Msg('Cumul des statistiques ('+ IStr(AgPlayers) + ' joueur(s), ' + IStr(AgN) + ' ligne(s), ' +
                           IStr(TrN) + ' troph'#130'e(s)) '#130'crit dans ' + F + '.')
  Else MsgErr('Impossible d'''#130'crire ' + F + '.');
End;

Procedure DoCmd(Cmd : LongInt);
Var I, K : LongInt; Nm : String;
Begin
  Case Cmd Of
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmExport : ExportCumul;
    cmStart : DoStart;
    cmStop : DoStop;
    cmRestart :
      Begin
        If SrvRun Then
        Begin
          If ConnCount > 0 Then
            If Not Ask('Red'#130'marrer le serveur d'#130'connecte ' + IStr(ConnCount) + ' joueur(s). Continuer ?') Then Exit;
          StopServer;
        End;
        DoStart;
      End;
    cmBroadcast : If SrvRun Then OpenBroadcast;
    cmKick :
      If SelKind = nkConn Then
      Begin
        I := LSel;
        If I < 0 Then Msg('Choisissez d''abord un joueur dans la liste.')
        Else
        Begin
          QPush(qKick, LKey[I], '');
          StatusMsg := 'Joueur d'#130'connect'#130'.';
        End;
      End;
    cmCloseRoom :
      If SelKind = nkRooms Then
      Begin
        I := LSel;
        If I < 0 Then Msg('Choisissez d''abord un salon dans la liste.')
        Else If Ask('Fermer le salon ' + IStr(LKey[I]) + ' (les joueurs retournent au hall) ?') Then
          QPush(qCloseRoom, LKey[I], '');
      End;
    cmUserNew : OpenAccount('');
    cmKeyNew : OpenKeyNew(SelUser);
    cmUserPw :
      Begin
        Nm := SelUser;
        If Nm = '' Then Msg('Choisissez d''abord un compte dans la liste.')
        Else OpenAccount(Nm);
      End;
    cmUserLock :
      Begin
        Nm := SelUser;
        K := UserFind(Nm);
        If K < 0 Then Msg('Choisissez d''abord un compte dans la liste.')
        Else
        Begin
          If ULocked[K] <> 0 Then ULocked[K] := 0
          Else
          Begin
            ULocked[K] := 1;
            QPush(qKickUser, 0, Nm);
          End;
          Dummy := Ord(UsersSave);
          If ULocked[K] <> 0 Then LogMsg('Compte ' + Nm + ' bloqu'#130'.') Else LogMsg('Compte ' + Nm + ' d'#130'bloqu'#130'.');
          FillList;
        End;
      End;
    cmUserDel :
      Begin
        Nm := SelUser;
        If Nm = '' Then Msg('Choisissez d''abord un compte dans la liste.')
        Else If Ask('Supprimer le compte ' + Nm + ' ? (ses parties restent dans MATCHES.TXT)') Then
        Begin
          QPush(qKickUser, 0, Nm);
          Dummy := Ord(UserDel(Nm));
          FillList;
        End;
      End;
    cmRefresh :
      Begin
        If (SelKind = nkStats) Or (SelKind = nkTrophies) Then BuildPanel Else FillList;
        Redraw;
      End;
    cmExpand :
      Begin
        ExpServer := True; ExpStats := True;
        BuildTree; Redraw;
      End;
    cmCollapse :
      Begin
        ExpStats := False;
        SelKind := nkServer;
        BuildTree; Select(0);
      End;
    cmAuto :
      Begin
        If Not SetAutoStart(Not AutoStartOn) Then MsgErr('Impossible de modifier ' + CfgSysPath + '.')
        Else If AutoStartOn Then StatusMsg := 'Le serveur de jeux d'#130'marrera avec OS2-Zero.'
        Else StatusMsg := 'Le serveur de jeux ne d'#130'marrera plus avec OS2-Zero.';
        If SelKind = nkServer Then BuildPanel;
      End;
    cmGuests :
      Begin
        CfgGuests := Not CfgGuests;
        Dummy := Ord(CfgSave);
        If SelKind = nkSettings Then BuildPanel;
      End;
    cmSettings : GoNode(nkSettings);
    cmApply : ApplySettings;
    cmHelp :
      Msg('Serveur de jeux : les jeux d''OS2-Zero s''y connectent (menu Partie -> Jouer en ligne) pour jouer '#133' ' +
          'deux ou plus sur le r'#130'seau. Cr'#130'ez les comptes (Utilisateurs), donnez le nom ou l''adresse de ce ' +
          'poste et le port ' + IStr(SrvPort) + ' aux joueurs. Fermer la fen'#136'tre arr'#136'te le serveur.');
    cmProto : OpenProto;
    cmAbout :
      Msg('Serveur de jeux d''OS2-Zero, version ' + AppVer + '.'#10 +
          'Protocole GNP/1 : comptes (PBKDF2, clefs de 256 bits), salons, relais en temps r'#130'el, cotes Elo, ' +
          'cumul des statistiques et troph'#130'es (GAMERS.DLL). Ecrit en Pascal (OS2PC).');
  Else
    If (Cmd > cmNode0) And (Cmd <= cmNode0 + nkSettings) Then GoNode(Cmd - cmNode0);
  End;
  If ((Cmd = cmStart) Or (Cmd = cmStop) Or (Cmd = cmRestart)) And (SelKind = nkServer) Then BuildPanel;
  MenuState;
  Redraw;
End;

{ ==================================================================== }
{ Souris, clavier, minuterie                                            }
{ ==================================================================== }

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var I, Lx : LongInt;
Begin
  { barre d'outils }
  If Y < TbH Then
  Begin
    If (Y >= 4) And (Y <= TbH - 5) Then
    Begin
      If (X >= 6) And (X < 32) Then DoCmd(cmStart)
      Else If (X >= 34) And (X < 60) Then DoCmd(cmStop)
      Else If (X >= 62) And (X < 88) Then DoCmd(cmRestart)
      Else If (X >= 98) And (X < 124) Then DoCmd(cmRefresh)
      Else If (X >= 134) And (X < 160) Then DoCmd(cmUserNew)
      Else If (X >= 162) And (X < 188) Then DoCmd(cmBroadcast);
    End;
    Exit;
  End;
  { arbre }
  If (X < TreeW) And (Y < CH - SbH) Then
  Begin
    I := NTop + (Y - TbH - 4) Div RowH;
    If (I < 0) Or (I >= NNode) Then Exit;
    Lx := 16 + NLev[I] * 16;
    If NKids[I] And (X >= Lx - 16) And (X <= Lx - 4) Then
    Begin
      Toggle(I);
      Exit;
    End;
    If Dbl And NKids[I] Then Toggle(I)
    Else If I <> NSel Then Select(I);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
End;

Function Key(Mp1, Mp2 : LongInt) : Boolean;
Var Fs, Vk : LongInt;
Begin
  Key := False;
  Fs := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
  If (Fs And KC_KEYUP) <> 0 Then Exit;
  If (Fs And KC_VIRTUALKEY) = 0 Then Exit;
  Key := True;
  Case Vk Of
    VK_UP : If NSel > 0 Then Select(NSel - 1);
    VK_DOWN : If NSel < NNode - 1 Then Select(NSel + 1);
    VK_HOME : Select(0);
    VK_END : Select(NNode - 1);
    VK_RIGHT : If NKids[NSel] And Not NodeOpen(NSel) Then Toggle(NSel);
    VK_LEFT : If NKids[NSel] And NodeOpen(NSel) Then Toggle(NSel);
    VK_F1 : DoCmd(cmHelp);
    VK_F3 : DoCmd(cmQuit);
    VK_F5 : DoCmd(cmRefresh);
  Else
    Key := False;
  End;
End;

{ une fois par seconde : rien de lourd (les listes ne changent que les
  lignes modifiees ; pas de rafraichissement sous une boite ouverte) }
Procedure Tick;
Begin
  Inc(TickN);
  If WasRun <> SrvRun Then
  Begin
    WasRun := SrvRun;
    If Not SrvRun Then StatusMsg := 'Serveur de jeux arr'#136't'#130' : ' + SrvMsg;
    MenuState;
    BuildPanel;
    Exit;
  End;
  If DlgFr <> 0 Then Exit;
  InvalBand(0, 0, CW, TbH);
  InvalBand(0, CH - SbH, CW, CH);
  Case SelKind Of
    nkServer : InvalBand(PanX0, PanY0, PanX1 + 1, PanY0 + 204);
    nkRes : InvalBand(PanX0, PanY0, PanX1 + 1, PanY1 + 1);
    nkConn, nkRooms, nkGames, nkMatches, nkRanking :
      Begin
        FillList; FillDetail;
      End;
    nkUsers : If TickN Mod 3 = 0 Then
      Begin
        FillList; FillDetail;
      End;
    nkLog :
      If LastLogSeq <> LogSeq Then
      Begin
        LastLogSeq := LogSeq;
        FillList;
        If NCur > 0 Then Dummy := WinSendMsg(ListH, LM_SETTOPINDEX, MaxI(0, NCur - 12), 0);
      End;
    nkStats, nkTrophies :
      If LastStatsSeq <> StStats Then BuildPanel;
  End;
End;

Function ClientProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        Layout;
      End;
    WM_PAINT : Paint(H);
    WM_BUTTON1DOWN :
      Begin
        Click(SW16(Mp1), CH - 1 - SW16(Mp1 Shr 16), False);
        ClientProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        Click(SW16(Mp1), CH - 1 - SW16(Mp1 Shr 16), True);
        ClientProc := 1;
      End;
    WM_CHAR :
      If Key(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
    WM_COMMAND :
      If (Mp1 And $FFFF) = idAutoChk Then
      Begin
        If AutoStartOn <> Checked(idAutoChk) Then DoCmd(cmAuto);
      End
      Else DoCmd(Mp1 And $FFFF);
    WM_CONTROL :
      If (Mp1 And $FFFF) = idList Then
      Begin
        If ((Mp1 Shr 16) And $FFFF) = LN_SELECT Then FillDetail
        Else If ((Mp1 Shr 16) And $FFFF) = LN_ENTER Then
          Case SelKind Of
            nkUsers : DoCmd(cmUserPw);
            nkGames : DoCmd(cmProto);
          End;
      End
      Else If ((Mp1 And $FFFF) = idAutoChk) And (((Mp1 Shr 16) And $FFFF) = 1) Then
      Begin
        If AutoStartOn <> Checked(idAutoChk) Then DoCmd(cmAuto);
      End;
    WM_TIMER : Tick;
    WM_CLOSE :
      Begin
        If SrvRun And (ConnCount > 0) Then
          If Not Ask(IStr(ConnCount) + ' joueur(s) connect'#130'(s). Fermer le Serveur de jeux (le serveur s''arr'#136'te) ?') Then
            Exit;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := (Count Shr 8) And 255;
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure Sep;
Begin
  MnItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 90, '~Fichier');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmExport, '~Exporter le cumul des statistiques...');
  Sep;
  MnItem(MIS_TEXT, 0, cmQuit, '~Quitter' + #9 + 'F3');
  MenuClose(H1, 3);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 91, '~Serveur');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmStart, '~D'#130'marrer');
  MnItem(MIS_TEXT, 0, cmStop, '~Arr'#136'ter');
  MnItem(MIS_TEXT, 0, cmRestart, '~Red'#130'marrer');
  Sep;
  MnItem(MIS_TEXT, 0, cmBroadcast, '~Message '#133' tous les joueurs...');
  Sep;
  MnItem(MIS_TEXT, 0, cmSettings, '~Param'#138'tres...');
  MenuClose(H1, 7);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 92, '~Utilisateurs');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmUserNew, '~Nouveau compte (mot de passe)...');
  MnItem(MIS_TEXT, 0, cmKeyNew, 'Nouvelle ~clef d''acc'#138's (.GSK)...');
  Sep;
  MnItem(MIS_TEXT, 0, cmNode0 + nkUsers, '~G'#130'rer les comptes');
  MnItem(MIS_TEXT, 0, cmNode0 + nkConn, 'Joueurs c~onnect'#130's');
  MenuClose(H1, 5);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 93, 'A~ffichage');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmNode0 + nkServer, '~Accueil');
  MnItem(MIS_TEXT, 0, cmNode0 + nkRooms, '~Salons');
  MnItem(MIS_TEXT, 0, cmNode0 + nkMatches, '~Parties en ligne');
  MnItem(MIS_TEXT, 0, cmNode0 + nkStats, 'S~tatistiques');
  MnItem(MIS_TEXT, 0, cmNode0 + nkRanking, '~Classements');
  MnItem(MIS_TEXT, 0, cmNode0 + nkRes, '~Ressources');
  MnItem(MIS_TEXT, 0, cmNode0 + nkLog, '~Journal');
  Sep;
  MnItem(MIS_TEXT, 0, cmExpand, '~D'#130'velopper tout');
  MnItem(MIS_TEXT, 0, cmCollapse, 'R'#130'~duire tout');
  Sep;
  MnItem(MIS_TEXT, 0, cmRefresh, 'A~ctualiser' + #9 + 'F5');
  MenuClose(H1, 12);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 94, '~Options');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmAuto, '~D'#130'marrer avec OS2-Zero (CONFIG.SYS)');
  MnItem(MIS_TEXT, 0, cmGuests, 'Accepter les ~invit'#130's');
  MenuClose(H1, 2);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 95, '~Aide');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmHelp, '~Utilisation' + #9 + 'F1');
  MnItem(MIS_TEXT, 0, cmProto, '~Protocole et API...');
  Sep;
  MnItem(MIS_TEXT, 0, cmAbout, '~A propos du Serveur de jeux');
  MenuClose(H1, 4);
  MenuClose(H0, 6);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure RunWindow;
Var Fl, Sw, Sh, Fw, Fh : LongInt;
Begin
  If Not NetOk Then NetOk := PNetInit;
  ExpServer := True; ExpStats := True;
  SelKind := nkServer;
  StatusMsg := 'Pr'#136't.';
  NCtl := 0; DlgFr := 0; TickN := 0; LastLogSeq := -1; LastStatsSeq := -1;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('GAMESRVCONSOLE'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GameSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GAMESRVCONSOLE'), Z2('Serveur de jeux'), 0, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Exit;
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 640); Fh := MinI(Sh - 24, 456);
  If Sw >= 800 Then
  Begin
    Fw := 720; Fh := MinI(Sh - 40, 520);
  End;
  CW := Fw - 8; CH := Fh - 48;
  TreeW := 180;
  { le serveur demarre avec la fenetre (et s'arrete avec elle) }
  DoStart;
  { /MIN (ligne RUN= de CONFIG.SYS) : placer d'abord la fenetre a sa vraie
    taille (PMWIN retient cette position pour Restaurer), puis la reduire ;
    reduite dans le meme appel, elle n'avait pas de taille et disparaissait
    a Restaurer }
  If OptMin Then Fl := SWP_SIZE Or SWP_MOVE
  Else Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh, Fl);
  If OptMin Then Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  BuildTree;
  Select(0);
  MenuState;
  Dummy := WinStartTimer(Hab, Client, 1, 1000);
  If Not OptMin Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  While WinGetMsg(Hab, LongInt(@GQmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@GQmsg));
  Dummy := WinStopTimer(Hab, Client, 1);
  StopServer;
  If UsersDirty Then Dummy := Ord(UsersSave);
  Dummy := WinDestroyWindow(Frame);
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
  If SrvMsg <> '' Then WriteLn('GAMESRV : ', SrvMsg);
  {$ENDIF}
END.
