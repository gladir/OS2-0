{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: Serveur SSH (SSH-2, port 22) d'OS/2-0 : une ligne de
                commande d'OS/2-0 (CMD.EXE, BASH.EXE ou ZPSHELL.EXE : Options ->
                Interpreteur de commandes) depuis un client SSH (OpenSSH,
                PuTTY, Client SSH d'OS/2-0...), toujours chiffree et
                authentifiee par un nom d'utilisateur et un mot de passe
                ou une cle d'acces (exportee ou importee : .pem, .ppk).
}

Program SshSrv;

{$R-,S-,I-}

{ Compilation : OS2PC SSHSRV.PAS SSHSRV.EXE

  Serveur SSH d'OS/2-0 (groupe Outils reseau du bureau). Tout le code
  est ici : SSH-2 (transport, authentification, connexion), la
  cryptographie et la fenetre de PM.

    SSHSRV                fenetre du serveur (menus deroulants d'OS/2) ;
    SSHSRV /START         la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS/2 ; le programme attend alors le bureau) ;
                          tape a une invite de commandes (plein ecran,
                          fenetre OS/2, console serie, CMD /C), le serveur
                          est lance en arriere-plan et l'invite revient
                          (voir "SSHSRV /START a une invite" plus bas) ;
    SSHSRV /PORT:n        port d'ecoute (22 par defaut), pour cette fois ;
    SSHSRV /MIN           fenetre reduite (avec /START) ;
    SSHSRV /ADDUSER:nom /PASSWORD:motdepasse
                          cree ou change un utilisateur puis quitte ;
    SSHSRV /DELUSER:nom   supprime un utilisateur puis quitte ;
    SSHSRV /NEWKEY:nom [/KEYDIR:dossier]
                          exporte une nouvelle cle d'acces ECDSA P-256 :
                          nom.pem (OpenSSH, MobaXterm), nom.ppk (PuTTY),
                          nom.pub, nom.txt (la connexion exacte) ;
    SSHSRV /ADDKEY:nom /KEY:fichier
                          importe une cle d'acces (.pub, .ppk 2 ou 3, cle
                          privee OpenSSH, .pem RSA/EC/PKCS #8, cle publique
                          PEM ; Ed25519, ECDSA P-256, RSA 2048 a 4096 bits) :
                          seule la cle publique est gardee (SSHSRV.AUT) ;
    SSHSRV /DELKEYS:nom   retire les cles d'acces du compte ;
    SSHSRV /SELFTEST      verifie SHA-256, HMAC, PBKDF2, AES, GCM, X25519
                          et P-256 (resultat sur la sortie) ;
    SSHSRV /AUDIT         analyse de la securite (note sur 100, points
                          forts, points a surveiller, risques ; comme
                          Serveur -> Analyse de la securite) ;
    SSHSRV /STATUS        (ou -STATUS, --status) : un SSHSRV est-il deja
                          en cours, et fournit-il le service SSH ? Texte
                          sur la sortie (PID, port, depuis quand,
                          sessions, interpreteur, empreinte de la cle
                          d'hote, version) et code de sortie : 0 en
                          service, 1 en cours sans service SSH, 2 pas en
                          cours (voir "SSHSRV /STATUS" plus bas) ;
    SSHSRV /?             aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est une tache du programme et s'arrete avec lui.

  SSHSRV /START a une invite (demande 279) : SSHSRV est un programme de
  Presentation Manager ; CMD.EXE attend la fin d'un programme qu'il lance,
  donc "CMD /C SSHSRV /START" (ou SSHSRV /START tape a l'invite) bloquait
  la console (serie, plein ecran ou fenetre OS/2) tant que le serveur
  tournait. Maintenant, comme WEBSRV /START, SSHSRV /START relance
  SSHSRV.EXE detache (DosExecPgm EXEC_BACKGROUND) avec les memes
  parametres et /DETACHED (interne), attend au plus 20 secondes que ce
  processus ecoute (bloc d'etat de SSHSRV /STATUS), ecrit son PID et son
  port, puis rend la main (code 0 ; 1 s'il n'ecoute pas encore). Un
  serveur deja en marche est signale sans en lancer un second. Lance
  avant le bureau (ligne RUN= de CONFIG.SYS, deja detachee par le noyau),
  SSHSRV /START garde l'ancien chemin : il attend le bureau puis ouvre sa
  fenetre dans le meme processus.

  Session : le programme CMD.EXE (CMD.PAS) d'OS/2-0, ou l'interpreteur
  choisi (voir ci-dessous), dans un pseudo-terminal du noyau (KrnSesCtl
  25 a 29 : ecran traduit en sequences ANSI et UTF-8, touches du client
  rendues au clavier de la session) ; "ssh hote commande" lance CMD.EXE
  /C commande (ou BASH.EXE -c "commande", ZPSHELL.EXE -Command).
  Taille de la fenetre (demande 258) : les colonnes et lignes de pty-req
  sont donnees au noyau avant la creation de la session (KrnSesCtl 33,
  -1), celles de window-change pendant (KrnSesCtl 33, pseudo-terminal) ;
  l'ecran de la session prend cette taille (80 x 25 a 160 x 64 ; un
  terminal plus petit reste en 80 x 25, un changement pendant un
  programme plein ecran vaut a la fin de ce programme). BP, TURBO, TC,
  QP, TD, CV et EDIT occupent ainsi toute la fenetre du client, et la
  souris du client (suivi xterm, active par MOUCALLS) leur parvient.

  Interpreteur de commandes (Options -> Interpreteur de commandes...) :
  une boite grise a boutons radio choisit le programme lance pour toute
  nouvelle session, parmi la table ShTab : "OS/2 Plein ecran (CMD.EXE)"
  (par defaut ; ssh hote commande : CMD.EXE /C commande) ou "Bash
  (BASH.EXE)" (BASH.EXE -l, interpreteur de connexion ; ssh hote
  commande : BASH.EXE -c "commande", ou BASH.EXE C:\SSHSRV\SSHEXEC.SH
  quand la commande contient un guillemet ou est longue) ou "Zero
  PowerSheller plein ecran (ZPSHELL.EXE)" (session : ZPSHELL, invite
  PS C:\> ; ssh hote commande : ZPSHELL.EXE -NoLogo -Command commande,
  ou ZPSHELL.EXE -File C:\SSHSRV\SSHEXEC.PS1). Un interpreteur
  dont le programme manque a la racine du disque d'OS/2 est grise. Le
  choix est garde dans SSHSRV.CFG (Interpreter=CMD, BASH ou ZPSHELL) et montre
  dans le cadre Serveur de la fenetre. Le champ "Programme libre"
  (Parametres, Shell=) garde la priorite s'il est rempli (ancien
  comportement : programme, et programme /C commande) ; la boite le dit
  et propose de le vider. Ajouter un interpreteur (AmigaDOS, OS-9...) =
  une ligne de plus dans ShTab.

  Securite (le serveur peut servir en production) :
    - jamais de transmission en clair : SSH-2 seulement (pas de SSH-1),
      aucun chiffrement "none" ; tout ce qui suit l'echange de cles est
      chiffre et authentifie ;
    - echange de cles curve25519-sha256 (X25519, confidentialite
      persistante), cle d'hote ECDSA P-256 (ecdsa-sha2-nistp256) creee
      au premier demarrage (empreinte SHA256 affichee, comme OpenSSH) ;
    - chiffrement aes128-gcm@openssh.com ou aes128-ctr avec
      hmac-sha2-256-etm@openssh.com ou hmac-sha2-256 ;
    - echange de cles strict (kex-strict-s-v00@openssh.com : protection
      contre l'attaque Terrapin) ; renouvellement des cles a la demande
      du client ;
    - authentification par mot de passe (password ou
      keyboard-interactive) : les mots de passe ne sont jamais
      enregistres, SSHSRV.USR garde un PBKDF2-HMAC-SHA-256 sale
      (20000 tours) compare en temps constant ; un nom inconnu coute le
      meme temps qu'un nom connu ;
    - authentification par cle d'acces (publickey) : ssh-ed25519,
      ecdsa-sha2-nistp256, rsa-sha2-256 et rsa-sha2-512 (ssh-rsa SHA-1
      refuse), annonces par server-sig-algs (EXT_INFO, RFC 8308) ; une
      cle ne vaut que pour son compte ; PasswordAuth=0 : cles seulement ;
    - 3 essais par connexion, une seconde d'attente apres un echec,
      verrouillage d'une adresse apres 5 echecs (5 minutes), 60 s pour
      s'authentifier, deconnexion apres 30 minutes d'inactivite
      (reglables) ;
    - pas de redirection de ports, d'agent ni de X11 (refuses) ;
    - sous-systeme SFTP v3 (demande 393 ; sftp, scp d'OpenSSH 9, WinSCP,
      FileZilla) : les fichiers d'OS/2 en chemins a la Unix (/C/OS2/...,
      / = liste des unites) ; Sftp=0 le refuse, SftpReadOnly=1 le met en
      lecture seule, SftpHome= donne le dossier de depart ; les fichiers
      secrets du serveur ne passent jamais par SFTP (voir "Sous-systeme
      SFTP" plus bas) ; les autres sous-systemes sont refuses ;
    - toutes les longueurs recues sont verifiees avant usage ; une seule
      session a la fois ; journal SSHSRV.LOG.

  Fichiers : C:\SSHSRV\SSHSRV.CFG (reglages), SSHSRV.USR (comptes),
  SSHSRV.AUT (cles publiques des comptes), SSHSRV.KEY (cle d'hote), SSHSRV.LOG ; D:\SSHSRV si C: n'est pas
  accessible en ecriture (CD-ROM d'OS/2-0).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre ; /bin/sh au lieu de CMD.EXE). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 22;
  MaxUsers = 32;
  MaxIpTrack = 32;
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
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KGetPid : LongInt; External 'DOSCALLS' Name 'GetCurrentProcessId';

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

{ connexion TCP a Ip:Port (SSHSRV /STATUS : 127.0.0.1) ; rend la socket
  (non bloquante une fois connectee) ou -1 (Refus : connexion refusee,
  sinon delai depasse ou erreur) }
Function PConnect(Ip, Port : LongInt; Var Refus : Boolean) : LongInt;
Var S, One : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K : LongInt;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  PConnect := -1;
  Refus := False;
  {$IFDEF OS2PC}
  S := SockSocket(2, 1, 0);
  If S < 0 Then Exit;
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := (Ip Shr 24) And 255; A[5] := (Ip Shr 16) And 255; A[6] := (Ip Shr 8) And 255; A[7] := Ip And 255;
  If SockConnect(S, LongInt(@A), 16) <> 0 Then
  Begin
    Refus := SockErrno = 10061;
    Dummy := SockClose(S);
    Exit;
  End;
  One := 1;
  Dummy := SockIoctl(S, $8004667E, LongInt(@One), 4);
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Exit;
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET; A.sin_port := htons(Port); A.sin_addr.s_addr := htonl(LongWord(Ip));
  If fpConnect(S, @A, SizeOf(A)) <> 0 Then
  Begin
    Refus := SocketError = ESysECONNREFUSED;
    fpClose(S);
    Exit;
  End;
  fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
  One := 0;
  {$ENDIF}
  PConnect := S;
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
{ Cryptographie : SHA-256, HMAC, AES-128-GCM, X25519, P-256 et ECDSA    }
{ (reprises du Serveur Bureau a distance d'OS/2-0)                      }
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
{ HMAC-SHA-256 a etats precalcules, PBKDF2, AES-CTR, nombres de GCM    }
{ ==================================================================== }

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

{ AES-128 en mode compteur (compteur de 128 bits gros-boutiste) ; N est
  un multiple de 16 (paquets SSH) }
Procedure CtrRun(Var A : TAes; Var Ctr : TBlk; P : PBytes; N : LongInt);
Var K, I : LongInt; E : TBlk;
Begin
  K := 0;
  While K < N Do
  Begin
    E := Ctr;
    AesEnc(A, E);
    For I := 0 To 15 Do
      If K + I < N Then P^[K + I] := P^[K + I] Xor E[I];
    I := 15;
    Repeat
      Ctr[I] := (Ctr[I] + 1) And 255;
      If Ctr[I] <> 0 Then I := 0;
      Dec(I);
    Until I < 0;
    K := K + 16;
  End;
End;

{ nombre a usage unique de aes128-gcm@openssh.com (RFC 5647) : les 8
  derniers octets forment un compteur incremente apres chaque paquet }
Procedure GcmNext(Var A : TAes);
Var I : LongInt;
Begin
  I := 11;
  Repeat
    A.Iv[I] := (A.Iv[I] + 1) And 255;
    If A.Iv[I] <> 0 Then I := 4;
    Dec(I);
  Until I < 4;
End;

Function GB32(P : PBytes; O : LongInt) : LongInt;
Begin
  GB32 := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

Procedure SB32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := Sr(V, 24) And 255; P^[O + 1] := Sr(V, 16) And 255; P^[O + 2] := Sr(V, 8) And 255; P^[O + 3] := V And 255;
End;

{ chaine SSH (longueur sur 4 octets puis contenu) a la position D ; rend
  la position suivante }
Function PutStrB(Dst : PBytes; D : LongInt; P : PBytes; N : LongInt) : LongInt;
Begin
  SB32(Dst, D, N);
  If N > 0 Then Move(P^[0], Dst^[D + 4], N);
  PutStrB := D + 4 + N;
End;

{ entier positif gros-boutiste en mpint SSH (RFC 4251) }
Function PutMp(Dst : PBytes; D : LongInt; P : PBytes; N : LongInt) : LongInt;
Var I, Z, L : LongInt;
Begin
  I := 0;
  While (I < N) And (P^[I] = 0) Do Inc(I);
  L := N - I;
  If (L > 0) And (P^[I] >= 128) Then Z := 1 Else Z := 0;
  SB32(Dst, D, L + Z);
  D := D + 4;
  If Z = 1 Then
  Begin
    Dst^[D] := 0;
    Inc(D);
  End;
  If L > 0 Then Move(P^[I], Dst^[D], L);
  PutMp := D + L;
End;

{ --- SHA-1 et HMAC-SHA-1 (fichier .ppk de PuTTY, version 2) --- }

Type
  TB20 = Array[0..19] Of Byte;

Function Rol(X, N : LongInt) : LongInt;
Begin
  Rol := Ror(X, 32 - N);
End;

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

{ HMAC-SHA-1 (cle de 64 octets au plus, message de 4000 octets au plus) }
Procedure HmacSha1(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; Var Out_ : TB20);
Var B : Array[0..4095] Of Byte; I : LongInt; T : TB20;
Begin
  If MN > 4000 Then MN := 4000;
  For I := 0 To 63 Do
    If I < KN Then B[I] := K^[I] Xor $36 Else B[I] := $36;
  For I := 0 To MN - 1 Do B[64 + I] := M^[I];
  Sha1(@B, 64 + MN, T);
  For I := 0 To 63 Do
    If I < KN Then B[I] := K^[I] Xor $5C Else B[I] := $5C;
  For I := 0 To 19 Do B[64 + I] := T[I];
  Sha1(@B, 84, Out_);
  For I := 0 To 4095 Do B[I] := 0;
End;

{ --- verification ECDSA P-256 (cles des utilisateurs) --- }

{ point affine (octets gros-boutistes) sur la courbe y^2 = x^3 - 3x + b ? }
Function EcOnCurve(X, Y : PBytes) : Boolean;
Var Xb, Yb, Xm, Ym, T1, T2, T3 : TBig;
Begin
  EcOnCurve := False;
  EccInit;
  BigFromBytes(Xb, X); BigFromBytes(Yb, Y);
  If (BigCmp(Xb, ModP.M) >= 0) Or (BigCmp(Yb, ModP.M) >= 0) Then Exit;
  ToMont(Xm, Xb, ModP); ToMont(Ym, Yb, ModP);
  MontMul(T1, Ym, Ym, ModP);
  MontMul(T2, Xm, Xm, ModP);
  MontMul(T3, T2, Xm, ModP);
  ModSub(T3, T3, Xm, ModP); ModSub(T3, T3, Xm, ModP); ModSub(T3, T3, Xm, ModP);
  ModAdd(T3, T3, BM, ModP);
  ModSub(T2, T1, T3, ModP);
  EcOnCurve := BigIsZero(T2);
End;

{ signature (R, S) de Hash par la cle publique (Qx, Qy) : u1 G + u2 Q }
Function EcVerify(Qx, Qy, Hash, R, S : PBytes) : Boolean;
Var Rb, Sb, Eb, Sm, Wm, Em, Rm, U1m, U2m, U1, U2, QxM, QyM, Qb, Zi, Z2, T, A : TBig;
    U1b, U2b : TB32; P : TPt; I : LongInt;
Begin
  EcVerify := False;
  EccInit;
  If Not EcOnCurve(Qx, Qy) Then Exit;
  BigFromBytes(Rb, R); BigFromBytes(Sb, S);
  If BigIsZero(Rb) Or BigIsZero(Sb) Or (BigCmp(Rb, ModN.M) >= 0) Or (BigCmp(Sb, ModN.M) >= 0) Then Exit;
  BigFromBytes(Eb, Hash);
  If BigCmp(Eb, ModN.M) >= 0 Then BigSubIn(Eb, ModN.M);
  { w = s^-1 ; u1 = e w ; u2 = r w (mod n) }
  ToMont(Sm, Sb, ModN);
  ModInv(Wm, Sm, ModN);
  ToMont(Em, Eb, ModN); ToMont(Rm, Rb, ModN);
  MontMul(U1m, Em, Wm, ModN); MontMul(U2m, Rm, Wm, ModN);
  FromMont(U1, U1m, ModN); FromMont(U2, U2m, ModN);
  BigToBytes(U1, @U1b); BigToBytes(U2, @U2b);
  BigFromBytes(Qb, Qx); ToMont(QxM, Qb, ModP);
  BigFromBytes(Qb, Qy); ToMont(QyM, Qb, ModP);
  BigZero(P.X); BigZero(P.Y); BigZero(P.Z);
  For I := 255 DownTo 0 Do
  Begin
    PtDbl(P, P);
    If ((U1b[31 - (I Div 8)] Shr (I And 7)) And 1) <> 0 Then PtAddAff(P, P, GxM, GyM);
    If ((U2b[31 - (I Div 8)] Shr (I And 7)) And 1) <> 0 Then PtAddAff(P, P, QxM, QyM);
  End;
  If BigIsZero(P.Z) Then Exit;
  ModInv(Zi, P.Z, ModP);
  MontMul(Z2, Zi, Zi, ModP);
  MontMul(T, P.X, Z2, ModP);
  FromMont(A, T, ModP);
  If BigCmp(A, ModN.M) >= 0 Then BigSubIn(A, ModN.M);
  EcVerify := BigCmp(A, Rb) = 0;
End;

Function G32B(P : PBytes; O : LongInt) : LongInt;
Begin
  G32B := GB32(P, O);
End;

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  SB32(P, O, V);
End;

{ ==================================================================== }
{ RSA (cles ssh-rsa : rsa-sha2-256, rsa-sha2-512) et SHA-512, repris de }
{ l'Outil de migration                                                  }
{ ==================================================================== }

{ --- SHA-512 et SHA-384 (FIPS 180-4) sur des moities de 32 bits --- }

Type
  TB64 = Array[0..63] Of Byte;
  TSha5 = Record
    H : Array[0..15] Of LongInt;    { Hi, Lo }
    B : Array[0..127] Of Byte;
    N, T : LongInt;
  End;

Const
  Sha5K : Array[0..159] Of LongInt = (
    $428A2F98, $D728AE22, $71374491, $23EF65CD, $B5C0FBCF, $EC4D3B2F, $E9B5DBA5, $8189DBBC, $3956C25B, $F348B538,
    $59F111F1, $B605D019, $923F82A4, $AF194F9B, $AB1C5ED5, $DA6D8118, $D807AA98, $A3030242, $12835B01, $45706FBE,
    $243185BE, $4EE4B28C, $550C7DC3, $D5FFB4E2, $72BE5D74, $F27B896F, $80DEB1FE, $3B1696B1, $9BDC06A7, $25C71235,
    $C19BF174, $CF692694, $E49B69C1, $9EF14AD2, $EFBE4786, $384F25E3, $0FC19DC6, $8B8CD5B5, $240CA1CC, $77AC9C65,
    $2DE92C6F, $592B0275, $4A7484AA, $6EA6E483, $5CB0A9DC, $BD41FBD4, $76F988DA, $831153B5, $983E5152, $EE66DFAB,
    $A831C66D, $2DB43210, $B00327C8, $98FB213F, $BF597FC7, $BEEF0EE4, $C6E00BF3, $3DA88FC2, $D5A79147, $930AA725,
    $06CA6351, $E003826F, $14292967, $0A0E6E70, $27B70A85, $46D22FFC, $2E1B2138, $5C26C926, $4D2C6DFC, $5AC42AED,
    $53380D13, $9D95B3DF, $650A7354, $8BAF63DE, $766A0ABB, $3C77B2A8, $81C2C92E, $47EDAEE6, $92722C85, $1482353B,
    $A2BFE8A1, $4CF10364, $A81A664B, $BC423001, $C24B8B70, $D0F89791, $C76C51A3, $0654BE30, $D192E819, $D6EF5218,
    $D6990624, $5565A910, $F40E3585, $5771202A, $106AA070, $32BBD1B8, $19A4C116, $B8D2D0C8, $1E376C08, $5141AB53,
    $2748774C, $DF8EEB99, $34B0BCB5, $E19B48A8, $391C0CB3, $C5C95A63, $4ED8AA4A, $E3418ACB, $5B9CCA4F, $7763E373,
    $682E6FF3, $D6B2B8A3, $748F82EE, $5DEFB2FC, $78A5636F, $43172F60, $84C87814, $A1F0AB72, $8CC70208, $1A6439EC,
    $90BEFFFA, $23631E28, $A4506CEB, $DE82BDE9, $BEF9A3F7, $B2C67915, $C67178F2, $E372532B, $CA273ECE, $EA26619C,
    $D186B8C7, $21C0C207, $EADA7DD6, $CDE0EB1E, $F57D4F7F, $EE6ED178, $06F067AA, $72176FBA, $0A637DC5, $A2C898A6,
    $113F9804, $BEF90DAE, $1B710B35, $131C471B, $28DB77F5, $23047D84, $32CAAB7B, $40C72493, $3C9EBE0A, $15C9BEBC,
    $431D67C4, $9C100D4C, $4CC5D4BE, $CB3E42B6, $597F299C, $FC657E2A, $5FCB6FAB, $3AD6FAEC, $6C44198C, $4A475817);
  Sha512Iv : Array[0..15] Of LongInt = ($6A09E667, $F3BCC908, $BB67AE85, $84CAA73B, $3C6EF372, $FE94F82B,
    $A54FF53A, $5F1D36F1, $510E527F, $ADE682D1, $9B05688C, $2B3E6C1F, $1F83D9AB, $FB41BD6B, $5BE0CD19, $137E2179);
  Sha384Iv : Array[0..15] Of LongInt = ($CBBB9D5D, $C1059ED8, $629A292A, $367CD507, $9159015A, $3070DD17,
    $152FECD8, $F70E5939, $67332667, $FFC00B31, $8EB44A87, $68581511, $DB0C2E0D, $64F98FA7, $47B5481D, $BEFA4FA4);

{ addition de 64 bits : (Ah, Al) += (Bh, Bl) }
Procedure Add64(Var Ah, Al : LongInt; Bh, Bl : LongInt);
Var L : LongInt;
Begin
  L := Al + Bl;
  { retenue : bit de poids fort de (a ET b) OU ((a OU b) ET NON somme) }
  Ah := Ah + Bh + Sr((Al And Bl) Or ((Al Or Bl) And (Not L)), 31);
  Al := L;
End;

{ rotation a droite de 64 bits }
Procedure Ror64(H, L, N : LongInt; Var Rh, Rl : LongInt);
Var T : LongInt;
Begin
  If N >= 32 Then
  Begin
    T := H; H := L; L := T; N := N - 32;
  End;
  If N = 0 Then
  Begin
    Rh := H; Rl := L;
  End
  Else
  Begin
    Rh := Sr(H, N) Or (L Shl (32 - N));
    Rl := Sr(L, N) Or (H Shl (32 - N));
  End;
End;

Procedure Sha5Block(Var C : TSha5);
Var W : Array[0..159] Of LongInt; I, Ah, Al, Bh, Bl, Th, Tl, T2h, T2l, Xh, Xl, Yh, Yl : LongInt;
    V : Array[0..15] Of LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    W[I * 2] := G32B(@C.B, I * 8); W[I * 2 + 1] := G32B(@C.B, I * 8 + 4);
  End;
  For I := 16 To 79 Do
  Begin
    { s0 = ror1 ^ ror8 ^ shr7 de W[i-15] ; s1 = ror19 ^ ror61 ^ shr6 de W[i-2] }
    Ror64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 1, Ah, Al);
    Ror64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 8, Bh, Bl);
    Xh := Ah Xor Bh Xor Sr(W[(I - 15) * 2], 7);
    Xl := Al Xor Bl Xor (Sr(W[(I - 15) * 2 + 1], 7) Or (W[(I - 15) * 2] Shl 25));
    Ror64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 19, Ah, Al);
    Ror64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 61, Bh, Bl);
    Yh := Ah Xor Bh Xor Sr(W[(I - 2) * 2], 6);
    Yl := Al Xor Bl Xor (Sr(W[(I - 2) * 2 + 1], 6) Or (W[(I - 2) * 2] Shl 26));
    Th := W[(I - 16) * 2]; Tl := W[(I - 16) * 2 + 1];
    Add64(Th, Tl, Xh, Xl);
    Add64(Th, Tl, W[(I - 7) * 2], W[(I - 7) * 2 + 1]);
    Add64(Th, Tl, Yh, Yl);
    W[I * 2] := Th; W[I * 2 + 1] := Tl;
  End;
  For I := 0 To 15 Do V[I] := C.H[I];
  For I := 0 To 79 Do
  Begin
    { T1 = h + S1(e) + Ch(e,f,g) + K + W }
    Ror64(V[8], V[9], 14, Ah, Al);
    Ror64(V[8], V[9], 18, Bh, Bl);
    Xh := Ah Xor Bh; Xl := Al Xor Bl;
    Ror64(V[8], V[9], 41, Ah, Al);
    Xh := Xh Xor Ah; Xl := Xl Xor Al;
    Th := V[14]; Tl := V[15];
    Add64(Th, Tl, Xh, Xl);
    Add64(Th, Tl, (V[8] And V[10]) Xor ((Not V[8]) And V[12]), (V[9] And V[11]) Xor ((Not V[9]) And V[13]));
    Add64(Th, Tl, Sha5K[I * 2], Sha5K[I * 2 + 1]);
    Add64(Th, Tl, W[I * 2], W[I * 2 + 1]);
    { T2 = S0(a) + Maj(a,b,c) }
    Ror64(V[0], V[1], 28, Ah, Al);
    Ror64(V[0], V[1], 34, Bh, Bl);
    T2h := Ah Xor Bh; T2l := Al Xor Bl;
    Ror64(V[0], V[1], 39, Ah, Al);
    T2h := T2h Xor Ah; T2l := T2l Xor Al;
    Add64(T2h, T2l, (V[0] And V[2]) Xor (V[0] And V[4]) Xor (V[2] And V[4]),
                    (V[1] And V[3]) Xor (V[1] And V[5]) Xor (V[3] And V[5]));
    V[14] := V[12]; V[15] := V[13];
    V[12] := V[10]; V[13] := V[11];
    V[10] := V[8]; V[11] := V[9];
    V[8] := V[6]; V[9] := V[7];
    Add64(V[8], V[9], Th, Tl);
    V[6] := V[4]; V[7] := V[5];
    V[4] := V[2]; V[5] := V[3];
    V[2] := V[0]; V[3] := V[1];
    V[0] := Th; V[1] := Tl;
    Add64(V[0], V[1], T2h, T2l);
  End;
  For I := 0 To 7 Do Add64(C.H[I * 2], C.H[I * 2 + 1], V[I * 2], V[I * 2 + 1]);
End;

{ Bits : 512 ou 384 }
Procedure Sha5(P : PBytes; N, Bits : LongInt; Var Out_ : TB64);
Var C : TSha5; K, L : LongInt;
Begin
  For K := 0 To 15 Do
    If Bits = 384 Then C.H[K] := Sha384Iv[K] Else C.H[K] := Sha512Iv[K];
  C.N := 0; C.T := N;
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K]; Inc(C.N);
    If C.N = 128 Then
    Begin
      Sha5Block(C); C.N := 0;
    End;
  End;
  C.B[C.N] := $80; Inc(C.N);
  If C.N > 112 Then
  Begin
    While C.N < 128 Do Begin C.B[C.N] := 0; Inc(C.N); End;
    Sha5Block(C); C.N := 0;
  End;
  While C.N < 128 Do Begin C.B[C.N] := 0; Inc(C.N); End;
  L := C.T;
  S32B(@C.B, 120, Sr(L, 29)); S32B(@C.B, 124, L Shl 3);
  Sha5Block(C);
  For K := 0 To 15 Do S32B(@Out_, K * 4, C.H[K]);
End;

{ empreinte selon l'algorithme : 1 SHA-256, 2 SHA-384, 3 SHA-512 ; rend
  la longueur }
Function HashOf(Alg : LongInt; P : PBytes; N : LongInt; Var Out_ : TB64) : LongInt;
Var H : TB32; K : LongInt;
Begin
  If Alg = 1 Then
  Begin
    Sha256(P, N, H);
    For K := 0 To 31 Do Out_[K] := H[K];
    HashOf := 32;
  End
  Else If Alg = 2 Then
  Begin
    Sha5(P, N, 384, Out_);
    HashOf := 48;
  End
  Else
  Begin
    Sha5(P, N, 512, Out_);
    HashOf := 64;
  End;
End;

{ --- grands nombres : chiffres de 15 bits, petit-boutistes ; produits sur
  30 bits sans debordement des entiers de 32 bits --- }

Const
  NBL = 600;                    { 9 000 bits : produits de modules de 4 096 bits }
  NBM = $7FFF;

Type
  TNum = Record
    N : LongInt;
    D : Array[0..NBL - 1] Of LongInt;
  End;
  TMont = Record
    M, R2 : TNum;
    Ninv : LongInt;
  End;

Var
  NMW : Array[0..NBL + 1] Of LongInt;
  NumA, NumB, NumC, NumX : TNum;      { travail (pas sur la pile) }

Procedure NumZero(Var A : TNum; N : LongInt);
Var K : LongInt;
Begin
  A.N := N;
  For K := 0 To N - 1 Do A.D[K] := 0;
End;

{ octets gros-boutistes -> nombre de N chiffres (0 : juste assez) }
Procedure NumFromBE(Var A : TNum; P : PBytes; L, N : LongInt);
Var K, Bit, I : LongInt;
Begin
  If N = 0 Then N := (L * 8 + 14) Div 15;
  If N < 1 Then N := 1;
  NumZero(A, N);
  For K := 0 To L - 1 Do
    For Bit := 0 To 7 Do
      If ((P^[L - 1 - K] Shr Bit) And 1) <> 0 Then
      Begin
        I := K * 8 + Bit;
        If I Div 15 < N Then A.D[I Div 15] := A.D[I Div 15] Or (1 Shl (I Mod 15));
      End;
End;

Procedure NumToBE(Var A : TNum; P : PBytes; L : LongInt);
Var K, I : LongInt;
Begin
  For K := 0 To L - 1 Do P^[K] := 0;
  For I := 0 To A.N * 15 - 1 Do
    If (I Div 8 < L) And (((A.D[I Div 15] Shr (I Mod 15)) And 1) <> 0) Then
      P^[L - 1 - I Div 8] := P^[L - 1 - I Div 8] Or (1 Shl (I Mod 8));
End;

Function NumBits(Var A : TNum) : LongInt;
Var K, B : LongInt;
Begin
  NumBits := 0;
  For K := A.N - 1 DownTo 0 Do
    If A.D[K] <> 0 Then
    Begin
      B := 15;
      While ((A.D[K] Shr (B - 1)) And 1) = 0 Do Dec(B);
      NumBits := K * 15 + B;
      Exit;
    End;
End;

Function NumDig(Var A : TNum; K : LongInt) : LongInt;
Begin
  If K < A.N Then NumDig := A.D[K] Else NumDig := 0;
End;

Function NumCmp(Var A, B : TNum) : LongInt;
Var K, X, Y : LongInt;
Begin
  NumCmp := 0;
  For K := MaxI(A.N, B.N) - 1 DownTo 0 Do
  Begin
    X := NumDig(A, K); Y := NumDig(B, K);
    If X <> Y Then
    Begin
      If X > Y Then NumCmp := 1 Else NumCmp := -1;
      Exit;
    End;
  End;
End;

{ A := A - B (A >= B) }
Procedure NumSubIn(Var A, B : TNum);
Var K, C, V : LongInt;
Begin
  C := 0;
  For K := 0 To A.N - 1 Do
  Begin
    V := A.D[K] - NumDig(B, K) - C;
    If V < 0 Then
    Begin
      V := V + 32768; C := 1;
    End
    Else C := 0;
    A.D[K] := V;
  End;
End;

{ A := A + B (A a assez de chiffres) }
Procedure NumAddIn(Var A, B : TNum);
Var K, C, V : LongInt;
Begin
  C := 0;
  For K := 0 To A.N - 1 Do
  Begin
    V := A.D[K] + NumDig(B, K) + C;
    A.D[K] := V And NBM; C := V Shr 15;
  End;
End;

{ R := X mod M (decalages et soustractions, R a M.N chiffres) }
Procedure NumMod(Var R, X, M : TNum);
Var I, K, C, V : LongInt;
Begin
  NumZero(R, M.N + 1);
  For I := X.N * 15 - 1 DownTo 0 Do
  Begin
    { R := 2 R + bit }
    C := (X.D[I Div 15] Shr (I Mod 15)) And 1;
    For K := 0 To R.N - 1 Do
    Begin
      V := (R.D[K] Shl 1) Or C;
      R.D[K] := V And NBM; C := V Shr 15;
    End;
    If NumCmp(R, M) >= 0 Then NumSubIn(R, M);
  End;
  R.N := M.N;
End;

{ R := A * B (produit ordinaire) }
Procedure NumMul(Var R, A, B : TNum);
Var I, J, C, V : LongInt;
Begin
  NumZero(R, MinI(NBL, A.N + B.N + 1));
  For I := 0 To A.N - 1 Do
  Begin
    C := 0;
    For J := 0 To B.N - 1 Do
      If I + J < R.N Then
      Begin
        V := R.D[I + J] + A.D[I] * B.D[J] + C;
        R.D[I + J] := V And NBM; C := V Shr 15;
      End;
    J := I + B.N;
    While (C <> 0) And (J < R.N) Do
    Begin
      V := R.D[J] + C;
      R.D[J] := V And NBM; C := V Shr 15;
      Inc(J);
    End;
  End;
End;

Procedure MontInit(Var Mt : TMont; Var M : TNum);
Var X, K, I, C, V : LongInt;
Begin
  Mt.M := M;
  { -1/M mod 2^15 }
  X := 1;
  For K := 1 To 5 Do X := (X * (2 - M.D[0] * X)) And NBM;
  Mt.Ninv := (32768 - X) And NBM;
  { R2 = 2^(30 N) mod M }
  NumZero(Mt.R2, M.N + 1);
  Mt.R2.D[0] := 1;
  For I := 1 To 30 * M.N Do
  Begin
    C := 0;
    For K := 0 To Mt.R2.N - 1 Do
    Begin
      V := (Mt.R2.D[K] Shl 1) Or C;
      Mt.R2.D[K] := V And NBM; C := V Shr 15;
    End;
    If NumCmp(Mt.R2, M) >= 0 Then NumSubIn(Mt.R2, M);
  End;
  Mt.R2.N := M.N;
End;

{ R := A B / 2^(15 N) mod M }
Procedure NMontMul(Var R, A, B : TNum; Var Mt : TMont);
Var I, J, N, C, V, M, Ai : LongInt; Ge : Boolean;
Begin
  N := Mt.M.N;
  For I := 0 To N + 1 Do NMW[I] := 0;
  For I := 0 To N - 1 Do
  Begin
    Ai := NumDig(A, I);
    C := 0;
    For J := 0 To N - 1 Do
    Begin
      V := NMW[J] + Ai * NumDig(B, J) + C;
      NMW[J] := V And NBM; C := V Shr 15;
    End;
    V := NMW[N] + C;
    NMW[N] := V And NBM; NMW[N + 1] := NMW[N + 1] + (V Shr 15);
    M := (NMW[0] * Mt.Ninv) And NBM;
    V := NMW[0] + M * Mt.M.D[0];
    C := V Shr 15;
    For J := 1 To N - 1 Do
    Begin
      V := NMW[J] + M * Mt.M.D[J] + C;
      NMW[J - 1] := V And NBM; C := V Shr 15;
    End;
    V := NMW[N] + C;
    NMW[N - 1] := V And NBM; C := V Shr 15;
    NMW[N] := NMW[N + 1] + C;
    NMW[N + 1] := 0;
  End;
  { NMW[0..N] < 2M : soustraire M si besoin }
  Ge := NMW[N] <> 0;
  If Not Ge Then
  Begin
    Ge := True;
    For I := N - 1 DownTo 0 Do
      If NMW[I] <> Mt.M.D[I] Then
      Begin
        Ge := NMW[I] > Mt.M.D[I];
        Break;
      End;
  End;
  If Ge Then
  Begin
    C := 0;
    For I := 0 To N - 1 Do
    Begin
      V := NMW[I] - Mt.M.D[I] - C;
      If V < 0 Then
      Begin
        V := V + 32768; C := 1;
      End
      Else C := 0;
      NMW[I] := V;
    End;
  End;
  R.N := N;
  For I := 0 To N - 1 Do R.D[I] := NMW[I];
End;

{ R := Base^E mod M (Base < M ; E gros-boutiste) }
Procedure ModExp(Var R, Base : TNum; E : PBytes; EL : LongInt; Var Mt : TMont);
Var I, Bit : LongInt; Started : Boolean;
Begin
  NMontMul(NumX, Base, Mt.R2, Mt);           { Base en Montgomery }
  Started := False;
  NumZero(R, Mt.M.N);
  For I := 0 To EL - 1 Do
    For Bit := 7 DownTo 0 Do
    Begin
      If Started Then NMontMul(R, R, R, Mt);
      If ((E^[I] Shr Bit) And 1) <> 0 Then
      Begin
        If Started Then NMontMul(R, R, NumX, Mt)
        Else
        Begin
          R := NumX; Started := True;
        End;
      End;
    End;
  If Not Started Then
  Begin
    NumZero(R, Mt.M.N); R.D[0] := 1;
    Exit;
  End;
  NumZero(NumA, Mt.M.N); NumA.D[0] := 1;
  NMontMul(R, R, NumA, Mt);                  { sortie de Montgomery }
End;

{ --- RSA --- }

Var
  RsMt : TMont;
  RsErr : String;

{ S^E mod N ; N, E, S gros-boutistes ; resultat de K octets (taille de N) }
Function RsaPublic(NP : PBytes; NL : LongInt; EP : PBytes; EL : LongInt; SP : PBytes; SL : LongInt;
                   Out_ : PBytes; Var K : LongInt) : Boolean;
Begin
  RsaPublic := False;
  While (NL > 0) And (NP^[0] = 0) Do
  Begin
    NP := @NP^[1]; Dec(NL);
  End;
  If (NL < 128) Or (NL > 1024) Or ((NP^[NL - 1] And 1) = 0) Then Exit;     { 1 024 a 8 192 bits }
  K := NL;
  If SL > NL Then Exit;
  NumFromBE(NumB, NP, NL, 0);
  NumFromBE(NumC, SP, SL, NumB.N);
  If NumCmp(NumC, NumB) >= 0 Then Exit;
  MontInit(RsMt, NumB);
  ModExp(NumC, NumC, EP, EL, RsMt);
  NumToBE(NumC, Out_, K);
  RsaPublic := True;
End;

{ DigestInfo de PKCS #1 (avec ou sans NULL) }
Function DigestPrefix(Alg : LongInt; WithNull : Boolean; Var P : Array Of Byte) : LongInt;
Const
  A : Array[0..18] Of Byte = ($30, $31, $30, $0D, $06, $09, $60, $86, $48, $01, $65, $03, $04, $02, $01, $05, $00,
    $04, $20);
Var K, HL : LongInt;
Begin
  For K := 0 To 18 Do P[K] := A[K];
  Case Alg Of
    2 : Begin HL := 48; P[14] := 2; End;
    3 : Begin HL := 64; P[14] := 3; End;
  Else
    HL := 32;
  End;
  P[1] := HL + 17; P[18] := HL;
  If WithNull Then DigestPrefix := 19
  Else
  Begin
    { 30 2f 30 0b 06 09 ... 04 20 }
    P[1] := HL + 15; P[3] := $0B; P[15] := $04; P[16] := HL;
    DigestPrefix := 17;
  End;
End;

{ signature PKCS #1 v1.5 de l'empreinte H (HL octets, algorithme Alg) }
Function RsaVerifyPkcs1(NP : PBytes; NL : LongInt; EP : PBytes; EL : LongInt; SP : PBytes; SL : LongInt;
                        Alg : LongInt; H : PBytes; HL : LongInt) : Boolean;
Var Em : Array[0..1023] Of Byte; Pre : Array[0..18] Of Byte; K, P, I, Nn, Pass : LongInt; Ok : Boolean;
Begin
  RsaVerifyPkcs1 := False;
  If Not RsaPublic(NP, NL, EP, EL, SP, SL, @Em, K) Then Exit;
  For Pass := 0 To 1 Do
  Begin
    Nn := DigestPrefix(Alg, Pass = 0, Pre);
    P := K - HL - Nn;
    If P < 11 Then Exit;
    Ok := (Em[0] = 0) And (Em[1] = 1) And (Em[P - 1] = 0);
    For I := 2 To P - 2 Do
      If Em[I] <> $FF Then Ok := False;
    For I := 0 To Nn - 1 Do
      If Em[P + I] <> Pre[I] Then Ok := False;
    For I := 0 To HL - 1 Do
      If Em[P + Nn + I] <> H^[I] Then Ok := False;
    If Ok Then
    Begin
      RsaVerifyPkcs1 := True;
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Ed25519 (RFC 8032) : verification des signatures ssh-ed25519, sur les }
{ operations du corps de X25519 (p = 2^255 - 19)                        }
{ ==================================================================== }

Type
  TEd = Record
    X, Y, Z, T : TFe;
  End;

Const
  { L = 2^252 + 27742317777372353535851937790883648493 (petit-boutiste) }
  EdL : Array[0..31] Of Byte = ($ED, $D3, $F5, $5C, $1A, $63, $12, $58, $D6, $9C, $F7, $A2, $DE, $F9, $DE, $14,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $10);

Var
  EdReady : Boolean;
  EdD, EdD2, EdSqrtM1 : TFe;
  EdB : TEd;

Procedure FeSetI(Var O : TFe; V : LongInt);
Var J : LongInt;
Begin
  For J := 0 To 31 Do O[J] := 0;
  O[0] := V And 255; O[1] := (V Shr 8) And 255; O[2] := (V Shr 16) And 255;
End;

Procedure FeCanon(Var A : TFe);
Begin
  FeSqueeze(A); FeSqueeze(A);
  FeFreeze(A);
  FeSqueeze(A);
  FeFreeze(A);
End;

Function FeEq(Var A, B : TFe) : Boolean;
Var X, Y : TFe; J, D : LongInt;
Begin
  X := A; Y := B;
  FeCanon(X); FeCanon(Y);
  D := 0;
  For J := 0 To 31 Do D := D Or (X[J] Xor Y[J]);
  FeEq := D = 0;
End;

Procedure FeAddS(Var O : TFe; Var A, B : TFe);
Begin
  FeAdd(O, A, B);
  FeSqueeze(O);
End;

Procedure FeSubS(Var O : TFe; Var A, B : TFe);
Begin
  FeSub(O, A, B);
  FeSqueeze(O);
End;

Procedure FeNeg(Var O : TFe; Var A : TFe);
Var Z : TFe;
Begin
  FeSetI(Z, 0);
  FeSubS(O, Z, A);
End;

{ A ^ E, E de 32 octets petit-boutistes }
Procedure FePowB(Var O : TFe; Var A : TFe; E : PBytes);
Var R, B : TFe; I : LongInt;
Begin
  FeSetI(R, 1);
  B := A;
  For I := 255 DownTo 0 Do
  Begin
    FeMul(R, R, R);
    If ((E^[I Div 8] Shr (I And 7)) And 1) <> 0 Then FeMul(R, R, B);
  End;
  O := R;
End;

Procedure EdAdd(Var R : TEd; Var P, Q : TEd);
Var A, B, C, D, E, F, G, H, T1, T2 : TFe;
Begin
  FeSubS(T1, P.Y, P.X); FeSubS(T2, Q.Y, Q.X); FeMul(A, T1, T2);
  FeAddS(T1, P.Y, P.X); FeAddS(T2, Q.Y, Q.X); FeMul(B, T1, T2);
  FeMul(T1, P.T, EdD2); FeMul(C, T1, Q.T);
  FeMul(T1, P.Z, Q.Z); FeAddS(D, T1, T1);
  FeSubS(E, B, A); FeSubS(F, D, C); FeAddS(G, D, C); FeAddS(H, B, A);
  FeMul(R.X, E, F); FeMul(R.Y, G, H); FeMul(R.T, E, H); FeMul(R.Z, F, G);
End;

{ point code (32 octets) -> point ; Faux si invalide (RFC 8032, 5.1.3) }
Function EdDecode(Var P : TEd; Enc : PBytes) : Boolean;
Var Y, Y2, U, V, V3, V7, T, X, Vx2, One, Mu : TFe; E : Array[0..31] Of Byte; J, K, X0 : LongInt;
Begin
  EdDecode := False;
  X0 := (Enc^[31] Shr 7) And 1;
  For J := 0 To 31 Do Y[J] := Enc^[J];
  Y[31] := Y[31] And 127;
  { y < p (codage canonique) }
  T := Y;
  FeCanon(T);
  For J := 0 To 31 Do If T[J] <> Y[J] Then Exit;
  FeSetI(One, 1);
  FeMul(Y2, Y, Y);
  FeSubS(U, Y2, One);
  FeMul(T, EdD, Y2); FeAddS(V, T, One);
  FeMul(T, V, V); FeMul(V3, T, V);
  FeMul(T, V3, V3); FeMul(V7, T, V);
  FeMul(T, U, V7);
  { (p - 5) / 8 = 2^252 - 3 }
  E[0] := $FD;
  For J := 1 To 30 Do E[J] := $FF;
  E[31] := $0F;
  FePowB(T, T, @E);
  FeMul(X, U, V3);
  FeMul(X, X, T);
  FeMul(T, X, X); FeMul(Vx2, V, T);
  If Not FeEq(Vx2, U) Then
  Begin
    FeNeg(Mu, U);
    If Not FeEq(Vx2, Mu) Then Exit;
    FeMul(X, X, EdSqrtM1);
  End;
  FeCanon(X);
  T := X;
  J := 0;
  For K := 0 To 31 Do J := J Or X[K];
  If (J = 0) And (X0 = 1) Then Exit;
  If (X[0] And 1) <> X0 Then
  Begin
    FeNeg(X, T);
    FeCanon(X);
  End;
  P.X := X; P.Y := Y;
  FeSetI(P.Z, 1);
  FeMul(P.T, X, Y);
  EdDecode := True;
End;

Procedure EdEncode(Var P : TEd; Out_ : PBytes);
Var Zi, X, Y : TFe; J : LongInt;
Begin
  FeInv(Zi, P.Z);
  FeMul(X, P.X, Zi); FeMul(Y, P.Y, Zi);
  FeCanon(X); FeCanon(Y);
  For J := 0 To 31 Do Out_^[J] := Y[J];
  Out_^[31] := Out_^[31] Or ((X[0] And 1) Shl 7);
End;

{ K P, K de 32 octets petit-boutistes }
Procedure EdMul(Var R : TEd; Var P : TEd; K : PBytes);
Var Q : TEd; I : LongInt;
Begin
  FeSetI(Q.X, 0); FeSetI(Q.Y, 1); FeSetI(Q.Z, 1); FeSetI(Q.T, 0);
  For I := 255 DownTo 0 Do
  Begin
    EdAdd(Q, Q, Q);
    If ((K^[I Div 8] Shr (I And 7)) And 1) <> 0 Then EdAdd(Q, Q, P);
  End;
  R := Q;
End;

Procedure EdInit;
Var A, B, Bi, Two : TFe; E : Array[0..31] Of Byte; J : LongInt; Ok : Boolean;
Begin
  If EdReady Then Exit;
  { d = -121665 / 121666 }
  FeSetI(A, 121665); FeSetI(B, 121666);
  FeInv(Bi, B);
  FeMul(B, A, Bi);
  FeNeg(EdD, B);
  FeCanon(EdD);
  FeAddS(EdD2, EdD, EdD);
  { sqrt(-1) = 2^((p - 1) / 4), (p - 1) / 4 = 2^253 - 5 }
  FeSetI(Two, 2);
  E[0] := $FB;
  For J := 1 To 30 Do E[J] := $FF;
  E[31] := $1F;
  FePowB(EdSqrtM1, Two, @E);
  { point de base : y = 4/5 (code 58 66 66 ... 66) }
  E[0] := $58;
  For J := 1 To 31 Do E[J] := $66;
  EdReady := True;
  Ok := EdDecode(EdB, @E);
  If Not Ok Then EdReady := False;
End;

{ r := r * 2 + bit ; puis r - L si r >= L (33 octets petit-boutistes) }
Procedure ScRed512(H : PBytes; Out_ : PBytes);
Var R : Array[0..32] Of Byte; I, J, C, Bit, V : LongInt; Ge : Boolean;
Begin
  For J := 0 To 32 Do R[J] := 0;
  For I := 511 DownTo 0 Do
  Begin
    Bit := (H^[I Div 8] Shr (I And 7)) And 1;
    C := Bit;
    For J := 0 To 32 Do
    Begin
      V := R[J] * 2 + C;
      R[J] := V And 255;
      C := V Shr 8;
    End;
    { r >= L ? }
    Ge := R[32] <> 0;
    If Not Ge Then
    Begin
      Ge := True;
      For J := 31 DownTo 0 Do
        If R[J] <> EdL[J] Then
        Begin
          Ge := R[J] > EdL[J];
          Break;
        End;
    End;
    If Ge Then
    Begin
      C := 0;
      For J := 0 To 32 Do
      Begin
        If J < 32 Then V := R[J] - EdL[J] - C Else V := R[J] - C;
        If V < 0 Then
        Begin
          V := V + 256; C := 1;
        End
        Else C := 0;
        R[J] := V;
      End;
    End;
  End;
  For J := 0 To 31 Do Out_^[J] := R[J];
End;

Function ScLtL(S : PBytes) : Boolean;
Var J : LongInt;
Begin
  ScLtL := False;
  For J := 31 DownTo 0 Do
    If S^[J] <> EdL[J] Then
    Begin
      ScLtL := S^[J] < EdL[J];
      Exit;
    End;
End;

{ signature Ed25519 Sig (64 octets) du message M par la cle publique A }
Function EdVerify(A, Sig, M : PBytes; MN : LongInt) : Boolean;
Var Pa, P1, P2 : TEd; B : TBuf; H : TB64; Hr, Enc : Array[0..31] Of Byte; J, D : LongInt;
Begin
  EdVerify := False;
  EdInit;
  If Not EdReady Then Exit;
  If Not ScLtL(@Sig^[32]) Then Exit;
  If Not EdDecode(Pa, A) Then Exit;
  BufInit(B);
  BufAddB(B, Sig, 32);
  BufAddB(B, A, 32);
  BufAddB(B, M, MN);
  Sha5(B.P, B.Len, 512, H);
  BufFree(B);
  ScRed512(@H, @Hr);
  { [S]B - [h]A = R ? }
  FeNeg(Pa.X, Pa.X); FeNeg(Pa.T, Pa.T);
  EdMul(P1, EdB, @Sig^[32]);
  EdMul(P2, Pa, @Hr);
  EdAdd(P1, P1, P2);
  EdEncode(P1, @Enc);
  D := 0;
  For J := 0 To 31 Do D := D Or (Enc[J] Xor Sig^[J]);
  EdVerify := D = 0;
End;

{ cle publique Ed25519 d'une graine (cle privee OpenSSH, PKCS #8) }
Procedure EdPublic(Seed : PBytes; Out_ : PBytes);
Var H : TB64; P : TEd; J : LongInt;
Begin
  EdInit;
  Sha5(Seed, 32, 512, H);
  H[0] := H[0] And 248; H[31] := (H[31] And 127) Or 64;
  EdMul(P, EdB, @H);
  EdEncode(P, Out_);
  For J := 0 To 63 Do H[J] := 0;
End;

{ ==================================================================== }
{ Reglages, comptes, journal                                            }
{ ==================================================================== }

Const
  PwIter = 20000;           { tours de PBKDF2 des nouveaux mots de passe }

{ --- interpreteurs de commandes des sessions (Options -> Interpreteur de
  commandes) ---
  Une ligne par interpreteur : Key (SSHSRV.CFG, Interpreter=), Name (nom
  visible), Exe (programme, cherche a la racine du disque d'OS/2), Args
  (arguments de la session interactive, "ssh hote"), Exec (arguments
  d'une commande unique, "ssh hote commande" ; % : la commande), ExecF
  (si non vide : quand la commande contient un guillemet ou est longue,
  elle est ecrite dans SSHEXEC.SH du dossier des reglages et % devient le
  nom de ce fichier ; la ligne de commande d'OS2PC ne connait pas \"),
  ExecN (nom de ce fichier : SSHEXEC.SH pour Bash, SSHEXEC.PS1 pour
  Zero PowerSheller), Desc1..Desc3 (description montree par la boite). Ajouter un jour un
  interpreteur AmigaDOS, OS-9... = augmenter NShells et ajouter une
  ligne ici ; le reste (boite, reglages, sessions) suit tout seul. }
Type
  TShellDef = Record
    Key : String[8];
    Name : String[48];
    Exe : String[12];
    Args : String[16];
    Exec : String[24];
    ExecF : String[8];
    ExecN : String[12];
    Desc1, Desc2, Desc3 : String[64];
  End;

Const
  NShells = 3;
  ShTab : Array[0..NShells - 1] Of TShellDef = (
    (Key: 'CMD'; Name: 'OS/2 Plein '#130'cran (CMD.EXE)'; Exe: 'CMD.EXE'; Args: ''; Exec: '/C %'; ExecF: ''; ExecN: '';
     Desc1: 'L''interpr'#130'teur de commandes d''OS/2 (CMD.PAS) : DIR, COPY,';
     Desc2: 'SET, fichiers .CMD, invite [C:\], comme une session OS/2';
     Desc3: 'plein '#130'cran. Choix par d'#130'faut.'),
    (Key: 'BASH'; Name: 'Bash (BASH.EXE)'; Exe: 'BASH.EXE'; Args: '-l'; Exec: '-c "%"'; ExecF: '%'; ExecN: 'SSHEXEC.SH';
     Desc1: 'L''interpr'#130'teur bash d''OS2-Zero (BASH.PAS, venu de LINUX-0) :';
     Desc2: 'variables, tubes, if/for/while, fonctions, scripts .SH ;';
     Desc3: 'interpr'#130'teur de connexion (-l : lit C:\PROFILE.SH).'),
    (Key: 'ZPSHELL'; Name: 'Zero PowerSheller plein '#130'cran (ZPSHELL.EXE)'; Exe: 'ZPSHELL.EXE'; Args: '';
     Exec: '-NoLogo -Command %'; ExecF: '-File %'; ExecN: 'SSHEXEC.PS1';
     Desc1: 'Zero PowerSheller (ZPSHELL.PAS) : cmdlets Get-ChildItem,';
     Desc2: 'Where-Object, objets, tubes, scripts .PS1, invite PS C:\> ;';
     Desc3: 'lit le profil C:\ZPROFILE.PS1 au d'#130'marrage.')
  );

Var
  DataDir : String[79];
  CfgPort, CfgIdleMin, CfgMaxFail, CfgLockMin, CfgTries, CfgGrace : LongInt;
  CfgLog, CfgPwAuth : Boolean;
  CfgShell : String[79];      { programme libre (Parametres) : l'emporte s'il est rempli }
  CfgShIx : LongInt;          { interpreteur choisi (ShTab) }
  CfgSftp, CfgSftpRO : Boolean;   { sous-systeme SFTP permis ; en lecture seule }
  CfgSftpHome : String[79];   { dossier de depart des sessions SFTP (vide : racine) }
  NUsers : LongInt;
  UName : Array[0..MaxUsers - 1] Of String[32];
  UIter : Array[0..MaxUsers - 1] Of LongInt;
  USalt : Array[0..MaxUsers - 1] Of TBlk;
  UHash : Array[0..MaxUsers - 1] Of TB32;
  { journal recent (fenetre) }
  LogRing : Array[0..15] Of String[120];
  LogSeq : LongInt;
  { echecs par adresse }
  FailIp, FailN, FailT : Array[0..MaxIpTrack - 1] Of LongInt;

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('SSHSRV_DIR');
  If T <> '' Then
  Begin
    DataDir := T;
    If Not PIsDir(DataDir) Then PMkDir(DataDir);
    Exit;
  End;
  {$IFDEF OS2PC}
  DataDir := 'C:\SSHSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  If POpenWrite(DataDir + '\SSHSRV.TMP', False, H) Then
  Begin
    PClose(H);
    Dummy := Ord(PDelete(DataDir + '\SSHSRV.TMP'));
    Exit;
  End;
  DataDir := 'D:\SSHSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  {$ELSE}
  DataDir := 'sshdata';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  H := 0;
  {$ENDIF}
End;

{ texte venu du reseau, rendu inoffensif pour le journal }
Function Clean(S : String) : String;
Var K : LongInt;
Begin
  If Length(S) > 60 Then S := Copy(S, 1, 60);
  For K := 1 To Length(S) Do
    If (Ord(S[K]) < 32) Or (Ord(S[K]) > 126) Then S[K] := '?';
  Clean := S;
End;

Procedure LogMsg(S : String);
Var H : LongInt; L : String;
Begin
  L := NowStr + ' ' + S;
  LogRing[LogSeq And 15] := Copy(L, 1, 120);
  Inc(LogSeq);
  {$IFNDEF OS2PC}
  WriteLn(L);
  Flush(Output);
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Then Exit;
  If POpenWrite(DataDir + '\SSHSRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgIdleMin := 30; CfgMaxFail := 5; CfgLockMin := 5; CfgTries := 3; CfgGrace := 60;
  CfgLog := True; CfgShell := ''; CfgPwAuth := True; CfgShIx := 0;
  CfgSftp := True; CfgSftpRO := False; CfgSftpHome := '';
End;

{ rang d'un interpreteur d'apres sa cle (Interpreter= de SSHSRV.CFG) }
Function ShellByKey(K : String) : LongInt;
Var I : LongInt;
Begin
  ShellByKey := 0;
  K := UpStr(Trim(K));
  For I := 0 To NShells - 1 Do If ShTab[I].Key = K Then ShellByKey := I;
End;

{ disque d'OS/2 (OS2_BOOTDRIVE, sinon C:) : les interpreteurs sont a sa racine }
Function ShellDrive : String;
Var S : String;
Begin
  S := PEnv('OS2_BOOTDRIVE');
  If S = '' Then S := 'C:';
  ShellDrive := Copy(S, 1, 2);
End;

{ le programme de l'interpreteur I est-il present ? }
Function ShellThere(I : LongInt) : Boolean;
Var H : LongInt; Ok : Boolean;
Begin
  {$IFDEF OS2PC}
  Ok := POpenRead(ShellDrive + '\' + ShTab[I].Exe, H);
  If Ok Then PClose(H);
  ShellThere := Ok;
  {$ELSE}
  H := I;
  ShellThere := H >= 0;
  {$ENDIF}
End;

{ arguments d'une commande unique : % remplace par la commande }
Function ShellSubst(T, Cmd : String) : String;
Var P : LongInt;
Begin
  P := Pos('%', T);
  If P > 0 Then ShellSubst := Copy(T, 1, P - 1) + Cmd + Copy(T, P + 1, 255)
  Else ShellSubst := T + ' ' + Cmd;
End;

{ ligne de commande de la session interactive de l'interpreteur I }
Function ShellLine(I : LongInt) : String;
Begin
  If ShTab[I].Args = '' Then ShellLine := ShTab[I].Exe Else ShellLine := ShTab[I].Exe + ' ' + ShTab[I].Args;
End;

Procedure CfgLoad;
Var B : TBuf; K, P : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\SSHSRV.CFG', B, 65536) Then Exit;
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
        Else If Key = 'IDLEMINUTES' Then CfgIdleMin := SVal(V, 30)
        Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
        Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 5)
        Else If Key = 'AUTHTRIES' Then CfgTries := SVal(V, 3)
        Else If Key = 'LOGINGRACE' Then CfgGrace := SVal(V, 60)
        Else If Key = 'SHELL' Then CfgShell := Copy(V, 1, 79)
        Else If Key = 'INTERPRETER' Then CfgShIx := ShellByKey(V)
        Else If Key = 'PASSWORDAUTH' Then CfgPwAuth := V <> '0'
        Else If Key = 'SFTP' Then CfgSftp := V <> '0'
        Else If Key = 'SFTPREADONLY' Then CfgSftpRO := V = '1'
        Else If Key = 'SFTPHOME' Then CfgSftpHome := Copy(V, 1, 79)
        Else If Key = 'LOG' Then CfgLog := V <> '0';
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgIdleMin < 0) Or (CfgIdleMin > 1440) Then CfgIdleMin := 30;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
  If (CfgTries < 1) Or (CfgTries > 10) Then CfgTries := 3;
  If (CfgGrace < 10) Or (CfgGrace > 600) Then CfgGrace := 60;
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur SSH d''OS/2-0 (SSHSRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'IdleMinutes=' + IStr(CfgIdleMin) + Crlf);
  BufAdd(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufAdd(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufAdd(B, 'AuthTries=' + IStr(CfgTries) + Crlf);
  BufAdd(B, 'LoginGrace=' + IStr(CfgGrace) + Crlf);
  BufAdd(B, 'Shell=' + CfgShell + Crlf);
  BufAdd(B, 'Interpreter=' + ShTab[CfgShIx].Key + Crlf);
  BufAdd(B, 'PasswordAuth=' + IStr(Ord(CfgPwAuth)) + Crlf);
  BufAdd(B, 'Sftp=' + IStr(Ord(CfgSftp)) + Crlf);
  BufAdd(B, 'SftpReadOnly=' + IStr(Ord(CfgSftpRO)) + Crlf);
  BufAdd(B, 'SftpHome=' + CfgSftpHome + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := WriteFileBuf(DataDir + '\SSHSRV.CFG', B.P, B.Len);
  BufFree(B);
End;

{ --- comptes (SSHSRV.USR : nom:tours:sel:PBKDF2, en hexadecimal) --- }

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

{ N octets en hexadecimal de S a partir de la position I }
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

Procedure UsersLoad;
Var B : TBuf; K, P, P2, P3, It : LongInt; L, R : String;
Begin
  NUsers := 0;
  If Not ReadFileBuf(DataDir + '\SSHSRV.USR', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos(':', L);
      If (P > 1) And (P <= 33) And (L[1] <> ';') And (NUsers < MaxUsers) Then
      Begin
        R := Copy(L, P + 1, 255);
        P2 := Pos(':', R);
        It := SVal(Copy(R, 1, P2 - 1), 0);
        R := Copy(R, P2 + 1, 255);
        P3 := Pos(':', R);
        If (P2 > 1) And (It >= 1000) And (It <= 10000000) And (P3 = 33) And (Length(R) = 33 + 64) Then
          If HexTo(R, 1, @USalt[NUsers], 16) And HexTo(R, 34, @UHash[NUsers], 32) Then
          Begin
            UName[NUsers] := Copy(L, 1, P - 1);
            UIter[NUsers] := It;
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
  BufAdd(B, '; comptes du Serveur SSH : nom:tours:sel:PBKDF2-HMAC-SHA-256' + Crlf);
  For K := 0 To NUsers - 1 Do
    BufAdd(B, UName[K] + ':' + IStr(UIter[K]) + ':' + HexOf(@USalt[K], 16) + ':' + HexOf(@UHash[K], 32) + Crlf);
  UsersSave := WriteFileBuf(DataDir + '\SSHSRV.USR', B.P, B.Len);
  BufFree(B);
End;

Function UserFind(S : String) : LongInt;
Var K : LongInt;
Begin
  UserFind := -1;
  For K := 0 To NUsers - 1 Do If UpStr(UName[K]) = UpStr(S) Then UserFind := K;
End;

{ nom : 1 a 32 caracteres, lettres non accentuees, chiffres, . _ - ;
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
    UserSet := 'Nom d''utilisateur invalide : 1 '#133' 32 caract'#138'res, lettres sans accents, chiffres, . _ - ' +
               '(commence par une lettre ou un chiffre).';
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
  UIter[K] := PwIter;
  RandFill(@USalt[K], 16);
  Pbkdf2(Pw, @USalt[K], 16, PwIter, UHash[K]);
  If Not UsersSave Then UserSet := 'Impossible d''enregistrer ' + DataDir + '\SSHSRV.USR.'
  Else LogMsg('Compte ' + Nm + ' enregistr'#130'.');
End;

Procedure KeysDropUser(Nm : String); Forward;

Function UserDel(Nm : String) : Boolean;
Var K, J : LongInt;
Begin
  UserDel := False;
  Nm := Trim(Nm);
  K := UserFind(Nm);
  If K < 0 Then Exit;
  For J := K To NUsers - 2 Do
  Begin
    UName[J] := UName[J + 1]; UIter[J] := UIter[J + 1]; USalt[J] := USalt[J + 1]; UHash[J] := UHash[J + 1];
  End;
  Dec(NUsers);
  UserDel := UsersSave;
  KeysDropUser(Nm);
  LogMsg('Compte ' + Nm + ' supprim'#130'.');
End;

{ verifier un mot de passe ; un nom inconnu coute le meme calcul }
Function UserCheck(Nm, Pw : String) : Boolean;
Var K : LongInt; T : TB32; Salt : TBlk;
Begin
  UserCheck := False;
  K := UserFind(Nm);
  If (K >= 0) And (Length(Pw) <= 64) Then
  Begin
    Pbkdf2(Pw, @USalt[K], 16, UIter[K], T);
    UserCheck := SameBytes(@T, @UHash[K], 32);
  End
  Else
  Begin
    For K := 0 To 15 Do Salt[K] := K;
    Pbkdf2(Pw, @Salt, 16, PwIter, T);
  End;
  For K := 0 To 31 Do T[K] := 0;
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
{ Cle d'hote (SSHSRV.KEY) : ECDSA P-256                                 }
{ ==================================================================== }

Var
  HostD, HostX, HostY : TB32;
  HostOk : Boolean;
  HostFp : String[80];
  HostBlob : Array[0..127] Of Byte;
  HostBlobLen : LongInt;

Procedure HostBlobMake;
Var D, K : LongInt; Q : Array[0..64] Of Byte; S : String; T : TB32; B : TBuf;
Begin
  Q[0] := 4;
  For K := 0 To 31 Do
  Begin
    Q[1 + K] := HostX[K]; Q[33 + K] := HostY[K];
  End;
  S := 'ecdsa-sha2-nistp256';
  D := PutStrB(@HostBlob, 0, @S[1], Length(S));
  S := 'nistp256';
  D := PutStrB(@HostBlob, D, @S[1], Length(S));
  D := PutStrB(@HostBlob, D, @Q, 65);
  HostBlobLen := D;
  { empreinte comme OpenSSH : SHA256: puis base64 sans = }
  Sha256(@HostBlob, HostBlobLen, T);
  BufInit(B);
  B64Enc(@T, 32, B, 0);
  S := 'SHA256:';
  For K := 0 To B.Len - 1 Do If B.P^[K] <> Ord('=') Then S := S + Chr(B.P^[K]);
  BufFree(B);
  HostFp := S;
End;

Function HostKeyValid : Boolean;
Var T : TBig;
Begin
  EccInit;
  BigFromBytes(T, @HostD);
  HostKeyValid := (Not BigIsZero(T)) And (BigCmp(T, ModN.M) < 0);
End;

{ lire la cle d'hote, ou la creer au premier demarrage }
Function HostKeyLoad : Boolean;
Var B : TBuf; K : LongInt; L : String; Found : Boolean;
Begin
  HostKeyLoad := False;
  HostOk := False;
  Found := False;
  If ReadFileBuf(DataDir + '\SSHSRV.KEY', B, 4096) Then
  Begin
    L := '';
    For K := 0 To B.Len Do
      If (K = B.Len) Or (B.P^[K] = 10) Then
      Begin
        L := Trim(L);
        If (Copy(UpStr(L), 1, 2) = 'D=') And (Length(L) = 66) Then
          If HexTo(L, 3, @HostD, 32) Then Found := HostKeyValid;
        L := '';
      End
      Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
    BufFree(B);
    If Not Found Then Exit;
  End;
  If Not Found Then
  Begin
    EcKeyGen(@HostD);
    BufInit(B);
    BufAdd(B, '; cle d''hote du Serveur SSH d''OS/2-0 (ecdsa-sha2-nistp256) : a garder secrete' + Crlf);
    BufAdd(B, 'D=' + HexOf(@HostD, 32) + Crlf);
    K := Ord(WriteFileBuf(DataDir + '\SSHSRV.KEY', B.P, B.Len));
    BufFree(B);
    If K = 0 Then Exit;
  End;
  EcMulG(@HostD, @HostX, @HostY);
  HostBlobMake;
  HostOk := True;
  HostKeyLoad := True;
  If Not Found Then LogMsg('Cl'#130' d''h'#147'te ECDSA P-256 cr'#130#130'e : ' + HostFp + '.');
End;

{ ==================================================================== }
{ Cles d'acces des utilisateurs (SSHSRV.AUT) : ECDSA P-256, RSA, Ed25519 }
{ ==================================================================== }

Const
  MaxKeys = 64;
  KeyAlg = 'ecdsa-sha2-nistp256';
  { ECPrivateKey (RFC 5915) : SEQUENCE, version 1, OCTET STRING de 32 octets ;
    puis [0] prime256v1 (1.2.840.10045.3.1.7), [1] BIT STRING 04 X Y }
  PemHd : Array[0..6] Of Byte = (48, 119, 2, 1, 1, 4, 32);
  PemMid : Array[0..17] Of Byte = (160, 10, 6, 8, 42, 134, 72, 206, 61, 3, 1, 7, 161, 68, 3, 66, 0, 4);

  KBMax = 600;              { cle publique SSH : RSA de 4 096 bits au plus }

Var
  NKeys : LongInt;
  KUser : Array[0..MaxKeys - 1] Of String[32];
  KType : Array[0..MaxKeys - 1] Of LongInt;               { 1 ECDSA P-256, 2 RSA, 3 Ed25519 }
  KBLen : Array[0..MaxKeys - 1] Of LongInt;
  KBlob : Array[0..MaxKeys - 1] Of Array[0..KBMax - 1] Of Byte;
  KNote : Array[0..MaxKeys - 1] Of String[48];
  MyIp : LongInt;                                          { adresse de cet ordinateur (fenetre) }

{ cle publique au format SSH (chaine type, "nistp256", point 04 X Y) }
Function KeyBlob(Q : PBytes; Dst : PBytes) : LongInt;
Var D, K : LongInt; Pt : Array[0..64] Of Byte; S : String;
Begin
  Pt[0] := 4;
  For K := 0 To 63 Do Pt[1 + K] := Q^[K];
  S := KeyAlg;
  D := PutStrB(Dst, 0, @S[1], Length(S));
  S := 'nistp256';
  D := PutStrB(Dst, D, @S[1], Length(S));
  KeyBlob := PutStrB(Dst, D, @Pt, 65);
End;

{ point d'une cle publique SSH ; Faux si type autre ou point invalide }
Function BlobToKey(P : PBytes; N : LongInt; Q : PBytes) : Boolean;
Var Ref : Array[0..127] Of Byte; K, M : LongInt;
Begin
  BlobToKey := False;
  If N <> 104 Then Exit;
  For K := 0 To 63 Do Q^[K] := P^[40 + K];
  M := KeyBlob(Q, @Ref);
  If M <> N Then Exit;
  For K := 0 To N - 1 Do If Ref[K] <> P^[K] Then Exit;
  BlobToKey := EcOnCurve(@Q^[0], @Q^[32]);
End;

{ chaine SSH a la position O de P (N octets en tout) : position et longueur }
Function SStr(P : PBytes; N : LongInt; Var O, DO_, DL : LongInt) : Boolean;
Begin
  SStr := False;
  If O + 4 > N Then Exit;
  DL := GB32(P, O);
  If (DL < 0) Or (DL > N - O - 4) Then Exit;
  DO_ := O + 4;
  O := DO_ + DL;
  SStr := True;
End;

Function SName(P : PBytes; N : LongInt; Var O : LongInt) : String;
Var D, L, K : LongInt; S : String;
Begin
  S := '';
  If SStr(P, N, O, D, L) And (L <= 40) Then
    For K := 0 To L - 1 Do S := S + Chr(P^[D + K]);
  SName := S;
End;

{ ssh-rsa : exposant et module (sans zeros de tete) }
Function RsaParts(P : PBytes; N : LongInt; Var EO, EL, NO, NL : LongInt) : Boolean;
Var O : LongInt;
Begin
  RsaParts := False;
  O := 0;
  If SName(P, N, O) <> 'ssh-rsa' Then Exit;
  If Not SStr(P, N, O, EO, EL) Then Exit;
  If Not SStr(P, N, O, NO, NL) Then Exit;
  If O <> N Then Exit;
  While (EL > 0) And (P^[EO] = 0) Do
  Begin
    Inc(EO); Dec(EL);
  End;
  While (NL > 0) And (P^[NO] = 0) Do
  Begin
    Inc(NO); Dec(NL);
  End;
  { 2 048 a 4 096 bits, module et exposant impairs }
  If (EL < 1) Or (EL > 8) Or (NL < 256) Or (NL > 512) Then Exit;
  If ((P^[EO + EL - 1] And 1) = 0) Or ((P^[NO + NL - 1] And 1) = 0) Then Exit;
  RsaParts := True;
End;

{ type d'une cle publique SSH : 1 ECDSA P-256, 2 RSA, 3 Ed25519, 0 refusee }
Function KeyTypeOf(P : PBytes; N : LongInt) : LongInt;
Var O, D, L, A, B, C, E : LongInt; T : String; Q : Array[0..63] Of Byte; Pt : TEd;
Begin
  KeyTypeOf := 0;
  If (N < 20) Or (N > KBMax) Then Exit;
  O := 0;
  T := SName(P, N, O);
  If T = KeyAlg Then
  Begin
    If BlobToKey(P, N, @Q) Then KeyTypeOf := 1;
  End
  Else If T = 'ssh-rsa' Then
  Begin
    If RsaParts(P, N, A, B, C, E) Then KeyTypeOf := 2;
  End
  Else If T = 'ssh-ed25519' Then
  Begin
    EdInit;
    If SStr(P, N, O, D, L) And (L = 32) And (O = N) Then
      If EdDecode(Pt, @P^[D]) Then KeyTypeOf := 3;
  End;
End;

Function KTypeName(T : LongInt) : String;
Begin
  Case T Of
    1 : KTypeName := KeyAlg;
    2 : KTypeName := 'ssh-rsa';
    3 : KTypeName := 'ssh-ed25519';
  Else
    KTypeName := '?';
  End;
End;

{ ligne OpenSSH de la cle K (type base64 commentaire) ajoutee a O }
Procedure KeyLineB(Var O : TBuf; K : LongInt);
Begin
  BufAdd(O, KTypeName(KType[K]) + ' ');
  B64Enc(@KBlob[K], KBLen[K], O, 0);
  BufAdd(O, ' ' + KNote[K]);
End;

Procedure KeysLoad;
Var B : TBuf; K, S, E, P, Q, N, T, L : LongInt; Nm, Al, Nt : String; Bl : Array[0..1023] Of Byte;
Begin
  NKeys := 0;
  If Not ReadFileBuf(DataDir + '\SSHSRV.AUT', B, 262144) Then Exit;
  S := 0;
  While S < B.Len Do
  Begin
    E := S;
    While (E < B.Len) And (B.P^[E] <> 10) Do Inc(E);
    L := E;
    If (L > S) And (B.P^[L - 1] = 13) Then Dec(L);
    If (L > S) And (B.P^[S] <> Ord(';')) And (NKeys < MaxKeys) Then
    Begin
      { nom, type, base64, commentaire }
      P := S; Nm := '';
      While (P < L) And (B.P^[P] <> 32) Do
      Begin
        If Length(Nm) < 40 Then Nm := Nm + Chr(B.P^[P]);
        Inc(P);
      End;
      While (P < L) And (B.P^[P] = 32) Do Inc(P);
      Al := '';
      While (P < L) And (B.P^[P] <> 32) Do
      Begin
        If Length(Al) < 40 Then Al := Al + Chr(B.P^[P]);
        Inc(P);
      End;
      While (P < L) And (B.P^[P] = 32) Do Inc(P);
      Q := P;
      While (Q < L) And (B.P^[Q] <> 32) Do Inc(Q);
      N := B64Dec(@B.P^[P], Q - P, @Bl, SizeOf(Bl));
      Nt := '';
      P := Q;
      While (P < L) And (B.P^[P] = 32) Do Inc(P);
      While (P < L) And (Length(Nt) < 48) Do
      Begin
        Nt := Nt + Chr(B.P^[P]);
        Inc(P);
      End;
      T := 0;
      If (N > 0) And (N <= KBMax) Then T := KeyTypeOf(@Bl, N);
      If (Nm <> '') And (Nm[1] <> ';') And (T > 0) And (KTypeName(T) = Al) Then
      Begin
        KUser[NKeys] := Copy(Nm, 1, 32);
        KType[NKeys] := T;
        KBLen[NKeys] := N;
        For Q := 0 To N - 1 Do KBlob[NKeys][Q] := Bl[Q];
        KNote[NKeys] := Nt;
        Inc(NKeys);
      End;
    End;
    S := E + 1;
  End;
  BufFree(B);
End;

Function KeysSave : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufAdd(B, '; cles publiques des utilisateurs du Serveur SSH : nom type cle commentaire' + Crlf);
  For K := 0 To NKeys - 1 Do
  Begin
    BufAdd(B, KUser[K] + ' ');
    KeyLineB(B, K);
    BufAdd(B, Crlf);
  End;
  KeysSave := WriteFileBuf(DataDir + '\SSHSRV.AUT', B.P, B.Len);
  BufFree(B);
End;

Function KeysOf(Nm : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NKeys - 1 Do If UpStr(KUser[K]) = UpStr(Nm) Then Inc(N);
  KeysOf := N;
End;

Procedure KeysDropUser(Nm : String);
Var K, J, I : LongInt;
Begin
  If KeysOf(Nm) = 0 Then Exit;
  J := 0;
  For K := 0 To NKeys - 1 Do
    If UpStr(KUser[K]) <> UpStr(Nm) Then
    Begin
      KUser[J] := KUser[K]; KType[J] := KType[K]; KBLen[J] := KBLen[K]; KNote[J] := KNote[K];
      For I := 0 To KBLen[K] - 1 Do KBlob[J][I] := KBlob[K][I];
      Inc(J);
    End;
  NKeys := J;
  Dummy := Ord(KeysSave);
  LogMsg('Cl'#130's d''acc'#138's de ' + Nm + ' retir'#130'es.');
End;

{ cle autorisee pour ce compte (blob SSH) : son rang, ou -1 }
Function KeyFind(Nm : String; P : PBytes; N : LongInt) : LongInt;
Var K, J, D : LongInt;
Begin
  KeyFind := -1;
  If UserFind(Nm) < 0 Then Exit;
  For K := 0 To NKeys - 1 Do
    If (UpStr(KUser[K]) = UpStr(Nm)) And (KBLen[K] = N) Then
    Begin
      D := 0;
      For J := 0 To N - 1 Do D := D Or (KBlob[K][J] Xor P^[J]);
      If D = 0 Then KeyFind := K;
    End;
End;

Procedure KeyAddBlob(Nm : String; P : PBytes; N : LongInt; Note : String; Var Err : String);
Var K, T : LongInt;
Begin
  Err := '';
  K := UserFind(Nm);
  If K < 0 Then
  Begin
    Err := 'Compte ' + Nm + ' inconnu (Utilisateurs -> Ajouter d''abord).';
    Exit;
  End;
  T := KeyTypeOf(P, N);
  If T = 0 Then
  Begin
    Err := 'Cl'#130' refus'#130'e : ECDSA P-256, RSA de 2 048 '#133' 4 096 bits ou Ed25519 seulement.';
    Exit;
  End;
  If KeyFind(Nm, P, N) >= 0 Then
  Begin
    Err := 'Cette cl'#130' est d'#130'j'#133' autoris'#130'e pour ' + UName[K] + '.';
    Exit;
  End;
  If NKeys >= MaxKeys Then
  Begin
    Err := 'Trop de cl'#130's (' + IStr(MaxKeys) + ' au plus).';
    Exit;
  End;
  KUser[NKeys] := UName[K];
  KType[NKeys] := T;
  KBLen[NKeys] := N;
  For K := 0 To N - 1 Do KBlob[NKeys][K] := P^[K];
  KNote[NKeys] := Copy(Note, 1, 48);
  Inc(NKeys);
  If Not KeysSave Then Err := 'Impossible d''enregistrer ' + DataDir + '\SSHSRV.AUT.';
End;

{ fichier en lignes de 64 caracteres de base64 }
Procedure AddB64(Var O : TBuf; P : PBytes; N : LongInt; Eol : String);
Var B : TBuf; K, C : LongInt;
Begin
  BufInit(B);
  B64Enc(P, N, B, 0);
  C := 0;
  For K := 0 To B.Len - 1 Do
  Begin
    BufAddC(O, B.P^[K]);
    Inc(C);
    If (C = 64) And (K < B.Len - 1) Then
    Begin
      BufAdd(O, Eol);
      C := 0;
    End;
  End;
  BufAdd(O, Eol);
  BufFree(B);
End;

Function B64Lines(N : LongInt) : LongInt;
Begin
  B64Lines := (((N + 2) Div 3) * 4 + 63) Div 64;
End;

Function OurAddr : String;
Begin
  If MyIp <> 0 Then OurAddr := IpStr(MyIp) Else OurAddr := 'adresse-du-serveur';
End;

{ nouvelle paire de cles pour Nm : la cle publique reste ici (SSHSRV.AUT),
  la cle privee est ecrite dans Dir : Nm.pem (OpenSSH, MobaXterm), Nm.ppk
  (PuTTY), Nm.pub et Nm.txt (connexion) ; rend '' ou la raison du refus }
Procedure KeyNew(Nm, Dir : String; Var Files, Err : String);
Var D, X, Y : TB32; Q : Array[0..63] Of Byte; Der : Array[0..127] Of Byte; Pub, Prv : Array[0..127] Of Byte;
    Mac : Array[0..511] Of Byte; MacK, Tag : TB20; O : TBuf; K, Pl, Vl, Ml, Ul : LongInt; S, Note, Base, Nk : String;
    Y_, Mo, Dd, H, Mi, Se, Wd : LongInt;
Begin
  Err := '';
  Files := '';
  K := UserFind(Nm);
  If K < 0 Then
  Begin
    Err := 'Compte ' + Nm + ' inconnu (Utilisateurs -> Ajouter d''abord).';
    Exit;
  End;
  Nm := UName[K];
  Dir := Trim(Dir);
  While (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Do Delete(Dir, Length(Dir), 1);
  If Dir = '' Then Dir := DataDir + '\CLES';
  If Not PIsDir(Dir) Then PMkDir(Dir);
  If Not PIsDir(Dir) Then
  Begin
    Err := 'Dossier ' + Dir + ' impossible '#133' cr'#130'er.';
    Exit;
  End;
  If Dir[Length(Dir)] = '\' Then Base := Dir + Nm Else Base := Dir + '\' + Nm;
  PNow(Y_, Mo, Dd, H, Mi, Se, Wd);
  Note := Nm + '@OS2-0-' + IStr(Y_) + Pad2(Mo) + Pad2(Dd);
  EcKeyGen(@D);
  EcMulG(@D, @X, @Y);
  For K := 0 To 31 Do
  Begin
    Q[K] := X[K]; Q[32 + K] := Y[K];
  End;
  { .pem : cle privee EC (RFC 5915, SEC 1) : OpenSSH, MobaXterm, PuTTYgen }
  For K := 0 To 6 Do Der[K] := PemHd[K];
  For K := 0 To 31 Do Der[7 + K] := D[K];
  For K := 0 To 17 Do Der[39 + K] := PemMid[K];
  For K := 0 To 63 Do Der[57 + K] := Q[K];
  BufInit(O);
  BufAdd(O, '-----BEGIN EC PRIVATE KEY-----' + #10);
  AddB64(O, @Der, 121, #10);
  BufAdd(O, '-----END EC PRIVATE KEY-----' + #10);
  If Not WriteFileBuf(Base + '.pem', O.P, O.Len) Then
  Begin
    BufFree(O);
    Err := 'Impossible d'''#130'crire ' + Base + '.pem.';
    Exit;
  End;
  BufFree(O);
  { .ppk : PuTTY, version 2 sans chiffrement (MAC HMAC-SHA-1) }
  Pl := KeyBlob(@Q, @Pub);
  Vl := PutMp(@Prv, 0, @D, 32);
  Ml := 0;
  S := KeyAlg; Ml := PutStrB(@Mac, Ml, @S[1], Length(S));
  S := 'none'; Ml := PutStrB(@Mac, Ml, @S[1], Length(S));
  Ml := PutStrB(@Mac, Ml, @Note[1], Length(Note));
  Ml := PutStrB(@Mac, Ml, @Pub, Pl);
  Ml := PutStrB(@Mac, Ml, @Prv, Vl);
  S := 'putty-private-key-file-mac-key';
  Sha1(@S[1], Length(S), MacK);
  HmacSha1(@MacK, 20, @Mac, Ml, Tag);
  BufInit(O);
  BufAdd(O, 'PuTTY-User-Key-File-2: ' + KeyAlg + Crlf + 'Encryption: none' + Crlf + 'Comment: ' + Note + Crlf);
  BufAdd(O, 'Public-Lines: ' + IStr(B64Lines(Pl)) + Crlf);
  AddB64(O, @Pub, Pl, Crlf);
  BufAdd(O, 'Private-Lines: ' + IStr(B64Lines(Vl)) + Crlf);
  AddB64(O, @Prv, Vl, Crlf);
  S := '';
  For K := 0 To 19 Do S := S + HexB(Tag[K]);
  For K := 1 To Length(S) Do If (S[K] >= 'A') And (S[K] <= 'F') Then S[K] := Chr(Ord(S[K]) + 32);
  BufAdd(O, 'Private-MAC: ' + S + Crlf);
  Ul := Ord(WriteFileBuf(Base + '.ppk', O.P, O.Len));
  BufFree(O);
  { effacer la cle privee de la memoire }
  For K := 0 To 127 Do
  Begin
    Der[K] := 0; Prv[K] := 0;
  End;
  For K := 0 To 511 Do Mac[K] := 0;
  For K := 0 To 31 Do D[K] := 0;
  If Ul = 0 Then
  Begin
    Err := 'Impossible d'''#130'crire ' + Base + '.ppk.';
    Exit;
  End;
  KeyAddBlob(Nm, @Pub, Pl, Note, S);
  If S <> '' Then
  Begin
    Err := S;
    Exit;
  End;
  { .pub (OpenSSH) et .txt (comment se connecter) }
  BufInit(O);
  KeyLineB(O, NKeys - 1);
  BufAdd(O, #10);
  Dummy := Ord(WriteFileBuf(Base + '.pub', O.P, O.Len));
  BufFree(O);
  Nk := Copy(Base, Length(Dir) + 2, 40);
  BufInit(O);
  BufAdd(O, 'Connexion au Serveur SSH d''OS/2-0' + Crlf + Crlf);
  BufAdd(O, 'Utilisateur : ' + Nm + Crlf);
  BufAdd(O, 'Adresse     : ' + OurAddr + ' (sur AWS : l''adresse IP publique de l''instance)' + Crlf);
  BufAdd(O, 'Port        : ' + IStr(CfgPort) + Crlf);
  BufAdd(O, 'Cle d''hote  : ' + KeyAlg + ' ' + HostFp + Crlf + Crlf);
  BufAdd(O, 'OpenSSH (Linux, macOS, Windows 10/11) :' + Crlf);
  BufAdd(O, '  ssh -i ' + Nk + '.pem -p ' + IStr(CfgPort) + ' ' + Nm + '@' + OurAddr + Crlf);
  BufAdd(O, '  (Linux, macOS : chmod 600 ' + Nk + '.pem ; Windows : le fichier ne doit etre lisible' + Crlf);
  BufAdd(O, '  que par vous : icacls ' + Nk + '.pem /inheritance:r /grant:r "%USERNAME%":R)' + Crlf + Crlf);
  BufAdd(O, 'PuTTY :' + Crlf);
  BufAdd(O, '  Session : Host Name ' + OurAddr + ', Port ' + IStr(CfgPort) + ', Connection type SSH' + Crlf);
  BufAdd(O, '  Connection > Data : Auto-login username ' + Nm + Crlf);
  BufAdd(O, '  Connection > SSH > Auth > Credentials : Private key file ' + Nk + '.ppk' + Crlf + Crlf);
  BufAdd(O, 'MobaXterm :' + Crlf);
  BufAdd(O, '  Session > SSH : Remote host ' + OurAddr + ', Specify username ' + Nm + ', Port ' + IStr(CfgPort) +
            Crlf);
  BufAdd(O, '  Advanced SSH settings : Use private key ' + Nk + '.pem (ou ' + Nk + '.ppk)' + Crlf + Crlf);
  BufAdd(O, 'A la premiere connexion, comparez l''empreinte de la cle d''hote avec celle-ci.' + Crlf);
  BufAdd(O, 'La cle privee (.pem, .ppk) donne acces au serveur : gardez-la secrete et effacez-la' + Crlf);
  BufAdd(O, 'de ce dossier une fois copiee. Le serveur ne garde que la cle publique (SSHSRV.AUT).' + Crlf);
  Dummy := Ord(WriteFileBuf(Base + '.txt', O.P, O.Len));
  BufFree(O);
  Files := Base + '.pem, .ppk, .pub, .txt';
  LogMsg('Cl'#130' d''acc'#138's cr'#130#130'e pour ' + Nm + ' (' + Note + ') : ' + Base + '.pem et .ppk.');
End;

{ --- import d'une cle : seule la cle publique est extraite et gardee --- }

{ position de Pat dans B a partir de Fr, ou -1 }
Function BufFind(Var B : TBuf; Pat : String; Fr : LongInt) : LongInt;
Var K, J : LongInt; Ok : Boolean;
Begin
  BufFind := -1;
  For K := Fr To B.Len - Length(Pat) Do
  Begin
    Ok := True;
    J := 1;
    While Ok And (J <= Length(Pat)) Do
    Begin
      If B.P^[K + J - 1] <> Ord(Pat[J]) Then Ok := False;
      Inc(J);
    End;
    If Ok Then
    Begin
      BufFind := K;
      Exit;
    End;
  End;
End;

{ contenu (base64 decode) d'un bloc PEM -----BEGIN Lbl----- }
Function PemBody(Var B : TBuf; Lbl : String; Var D : TBuf) : Boolean;
Var Bg, En : LongInt;
Begin
  PemBody := False;
  Bg := BufFind(B, '-----BEGIN ' + Lbl + '-----', 0);
  If Bg < 0 Then Exit;
  Bg := Bg + 16 + Length(Lbl);
  En := BufFind(B, '-----END ' + Lbl + '-----', Bg);
  If En < 0 Then Exit;
  BufInit(D);
  If Not BufGrow(D, En - Bg + 4) Then Exit;
  D.Len := B64Dec(@B.P^[Bg], En - Bg, D.P, D.Cap);
  PemBody := D.Len > 0;
End;

{ en-tete DER (etiquette, longueur) a Pos ; Pos passe au contenu }
Function DerHdr(P : PBytes; Var Pos : LongInt; Lim : LongInt; Var Tag, Len : LongInt) : Boolean;
Var L, Nb : LongInt;
Begin
  DerHdr := False;
  If Pos + 2 > Lim Then Exit;
  Tag := P^[Pos]; L := P^[Pos + 1];
  Pos := Pos + 2;
  If L < 128 Then Len := L
  Else
  Begin
    Nb := L And 127;
    If (Nb < 1) Or (Nb > 3) Or (Pos + Nb > Lim) Then Exit;
    Len := 0;
    While Nb > 0 Do
    Begin
      Len := Len * 256 + P^[Pos];
      Inc(Pos); Dec(Nb);
    End;
  End;
  If (Len < 0) Or (Pos + Len > Lim) Then Exit;
  DerHdr := True;
End;

{ RSAPrivateKey ou RSAPublicKey (PKCS #1) -> cle ssh-rsa }
Function RsaDerBlob(P : PBytes; Pos, Lim : LongInt; Priv : Boolean; Bl : PBytes; Var BN : LongInt) : Boolean;
Var Tg, L, NO, NL, EO, EL : LongInt; S : String;
Begin
  RsaDerBlob := False;
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> $30) Then Exit;
  Lim := Pos + L;
  If Priv Then
  Begin
    If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> 2) Then Exit;
    Pos := Pos + L;
  End;
  If (Not DerHdr(P, Pos, Lim, Tg, NL)) Or (Tg <> 2) Then Exit;
  NO := Pos; Pos := Pos + NL;
  If (Not DerHdr(P, Pos, Lim, Tg, EL)) Or (Tg <> 2) Then Exit;
  EO := Pos;
  If NL > 520 Then Exit;
  S := 'ssh-rsa';
  BN := PutStrB(Bl, 0, @S[1], Length(S));
  BN := PutMp(Bl, BN, @P^[EO], EL);
  BN := PutMp(Bl, BN, @P^[NO], NL);
  RsaDerBlob := True;
End;

{ ECPrivateKey (SEC 1) -> cle ecdsa-sha2-nistp256 }
Function EcDerBlob(P : PBytes; Pos, Lim : LongInt; Bl : PBytes; Var BN : LongInt) : Boolean;
Var Tg, L, K, DO_, E2 : LongInt; Q : Array[0..63] Of Byte; Got : Boolean; X, Y : TB32;
Begin
  EcDerBlob := False;
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> $30) Then Exit;
  Lim := Pos + L;
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> 2) Then Exit;
  Pos := Pos + L;
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> 4) Or (L <> 32) Then Exit;
  DO_ := Pos; Pos := Pos + L;
  Got := False;
  While Pos < Lim Do
  Begin
    If Not DerHdr(P, Pos, Lim, Tg, L) Then Exit;
    E2 := Pos + L;
    If Tg = $A0 Then
    Begin
      { courbe : prime256v1 seulement }
      If (L <> 10) Or (P^[Pos] <> 6) Or (P^[Pos + 1] <> 8) Then Exit;
      For K := 0 To 7 Do If P^[Pos + 2 + K] <> PemMid[4 + K] Then Exit;
    End
    Else If (Tg = $A1) And (L = 68) And (P^[Pos] = 3) And (P^[Pos + 2] = 0) And (P^[Pos + 3] = 4) Then
    Begin
      For K := 0 To 63 Do Q[K] := P^[Pos + 4 + K];
      Got := True;
    End;
    Pos := E2;
  End;
  If Not Got Then
  Begin
    EcMulG(@P^[DO_], @X, @Y);
    For K := 0 To 31 Do
    Begin
      Q[K] := X[K]; Q[32 + K] := Y[K];
    End;
  End;
  BN := KeyBlob(@Q, Bl);
  EcDerBlob := True;
End;

Function Ed25519Blob(Pk32 : PBytes; Bl : PBytes) : LongInt;
Var S : String; N : LongInt;
Begin
  S := 'ssh-ed25519';
  N := PutStrB(Bl, 0, @S[1], Length(S));
  Ed25519Blob := PutStrB(Bl, N, Pk32, 32);
End;

{ PKCS #8 (PrivateKeyInfo) ou SubjectPublicKeyInfo -> cle SSH }
Function Pkcs8Blob(P : PBytes; Pos, Lim : LongInt; Pub : Boolean; Bl : PBytes; Var BN : LongInt) : Boolean;
Const
  OidRsa : Array[0..8] Of Byte = ($2A, $86, $48, $86, $F7, $0D, $01, $01, $01);
  OidEc : Array[0..6] Of Byte = ($2A, $86, $48, $CE, $3D, $02, $01);
Var Tg, L, AO, AL, E2, K, Alg : LongInt; Pk : Array[0..31] Of Byte;
Begin
  Pkcs8Blob := False;
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> $30) Then Exit;
  Lim := Pos + L;
  If Not Pub Then
  Begin
    If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> 2) Then Exit;
    Pos := Pos + L;
  End;
  { AlgorithmIdentifier }
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> $30) Then Exit;
  E2 := Pos + L;
  If (Not DerHdr(P, Pos, E2, Tg, AL)) Or (Tg <> 6) Then Exit;
  AO := Pos;
  Alg := 0;
  If AL = 9 Then
  Begin
    Alg := 2;
    For K := 0 To 8 Do If P^[AO + K] <> OidRsa[K] Then Alg := 0;
  End
  Else If AL = 7 Then
  Begin
    Alg := 1;
    For K := 0 To 6 Do If P^[AO + K] <> OidEc[K] Then Alg := 0;
    { courbe dans les parametres : prime256v1 }
    Pos := AO + AL;
    If (Alg = 1) And DerHdr(P, Pos, E2, Tg, L) And (Tg = 6) And (L = 8) Then
    Begin
      For K := 0 To 7 Do If P^[Pos + K] <> PemMid[4 + K] Then Alg := 0;
    End
    Else Alg := 0;
  End
  Else If (AL = 3) And (P^[AO] = $2B) And (P^[AO + 1] = $65) And (P^[AO + 2] = $70) Then Alg := 3;
  Pos := E2;
  If Alg = 0 Then Exit;
  If Pub Then
  Begin
    { BIT STRING (premier octet : bits inutilises = 0) }
    If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> 3) Or (L < 2) Or (P^[Pos] <> 0) Then Exit;
    Inc(Pos); Dec(L);
    Case Alg Of
      2 : Pkcs8Blob := RsaDerBlob(P, Pos, Pos + L, False, Bl, BN);
      1 :
        If (L = 65) And (P^[Pos] = 4) Then
        Begin
          BN := KeyBlob(@P^[Pos + 1], Bl);
          Pkcs8Blob := True;
        End;
      3 :
        If L = 32 Then
        Begin
          BN := Ed25519Blob(@P^[Pos], Bl);
          Pkcs8Blob := True;
        End;
    End;
    Exit;
  End;
  If (Not DerHdr(P, Pos, Lim, Tg, L)) Or (Tg <> 4) Then Exit;
  Case Alg Of
    2 : Pkcs8Blob := RsaDerBlob(P, Pos, Pos + L, True, Bl, BN);
    1 : Pkcs8Blob := EcDerBlob(P, Pos, Pos + L, Bl, BN);
    3 :
      { OCTET STRING (graine de 32 octets) dans l'OCTET STRING }
      If (L = 34) And (P^[Pos] = 4) And (P^[Pos + 1] = 32) Then
      Begin
        EdPublic(@P^[Pos + 2], @Pk);
        BN := Ed25519Blob(@Pk, Bl);
        Pkcs8Blob := True;
      End;
  End;
End;

{ cle d'acces pour Nm : .pub (OpenSSH), .ppk (PuTTY 2 ou 3), cle privee
  OpenSSH, PEM RSA, EC, PKCS #8 ou cle publique PEM ; la cle privee n'est
  ni gardee ni recopiee : seule la cle publique va dans SSHSRV.AUT }
Procedure KeyImport(Nm, Src : String; Var Err : String);
Var B, D : TBuf; Bl : Array[0..1023] Of Byte; BN, K, P, Q, N, O, Do_, Dl : LongInt; Note, T : String;
    Ok : Boolean;
Begin
  Err := '';
  BN := 0; Note := ''; Ok := False;
  Src := Trim(Src);
  BufInit(B); BufInit(D);
  If (Copy(Src, 1, 4) = 'ssh-') Or (Copy(Src, 1, 6) = 'ecdsa-') Then BufAdd(B, Src)
  Else If Not ReadFileBuf(Src, B, 262144) Then
  Begin
    Err := 'Fichier ' + Src + ' illisible.';
    Exit;
  End;
  If BufFind(B, 'PuTTY-User-Key-File-', 0) = 0 Then
  Begin
    { .ppk : la partie publique est en clair (meme si le fichier est chiffre) }
    P := BufFind(B, 'Comment: ', 0);
    If P >= 0 Then
    Begin
      P := P + 9;
      While (P < B.Len) And (B.P^[P] <> 13) And (B.P^[P] <> 10) And (Length(Note) < 48) Do
      Begin
        Note := Note + Chr(B.P^[P]);
        Inc(P);
      End;
    End;
    P := BufFind(B, 'Public-Lines: ', 0);
    Q := BufFind(B, 'Private-Lines: ', 0);
    If (P >= 0) And (Q > P) Then
    Begin
      P := P + 14;
      While (P < Q) And (B.P^[P] <> 10) Do Inc(P);
      BN := B64Dec(@B.P^[P], Q - P, @Bl, SizeOf(Bl));
      Ok := True;
    End;
  End
  Else If PemBody(B, 'OPENSSH PRIVATE KEY', D) Then
  Begin
    { openssh-key-v1 : la cle publique est en clair (meme chiffree) }
    T := '';
    For K := 0 To 13 Do If K < D.Len Then T := T + Chr(D.P^[K]);
    If (T = 'openssh-key-v1') And (D.Len > 15) And (D.P^[14] = 0) Then
    Begin
      O := 15;
      Ok := SStr(D.P, D.Len, O, Do_, Dl) And SStr(D.P, D.Len, O, Do_, Dl) And SStr(D.P, D.Len, O, Do_, Dl);
      If Ok And (O + 4 <= D.Len) Then
      Begin
        O := O + 4;
        Ok := SStr(D.P, D.Len, O, Do_, Dl) And (Dl <= SizeOf(Bl));
        If Ok Then
        Begin
          For K := 0 To Dl - 1 Do Bl[K] := D.P^[Do_ + K];
          BN := Dl;
        End;
      End
      Else Ok := False;
    End;
  End
  Else If BufFind(B, 'ENCRYPTED', 0) >= 0 Then
    Err := 'Cl'#130' priv'#130'e chiffr'#130'e (mot de passe) : importez plut'#147't sa cl'#130' publique (.pub), ou ' +
           'son .ppk.'
  Else If PemBody(B, 'RSA PRIVATE KEY', D) Then Ok := RsaDerBlob(D.P, 0, D.Len, True, @Bl, BN)
  Else If PemBody(B, 'EC PRIVATE KEY', D) Then Ok := EcDerBlob(D.P, 0, D.Len, @Bl, BN)
  Else If PemBody(B, 'PRIVATE KEY', D) Then Ok := Pkcs8Blob(D.P, 0, D.Len, False, @Bl, BN)
  Else If PemBody(B, 'PUBLIC KEY', D) Then Ok := Pkcs8Blob(D.P, 0, D.Len, True, @Bl, BN)
  Else
  Begin
    { ligne OpenSSH : type base64 commentaire }
    P := 0;
    While (P < B.Len) And (B.P^[P] <> 32) And (B.P^[P] <> 10) Do Inc(P);
    T := '';
    For K := 0 To P - 1 Do If Length(T) < 40 Then T := T + Chr(B.P^[K]);
    If (T = 'ssh-rsa') Or (T = KeyAlg) Or (T = 'ssh-ed25519') Then
    Begin
      Inc(P);
      Q := P;
      While (Q < B.Len) And (B.P^[Q] > 32) Do Inc(Q);
      BN := B64Dec(@B.P^[P], Q - P, @Bl, SizeOf(Bl));
      P := Q;
      While (P < B.Len) And (B.P^[P] = 32) Do Inc(P);
      While (P < B.Len) And (B.P^[P] >= 32) And (Length(Note) < 48) Do
      Begin
        Note := Note + Chr(B.P^[P]);
        Inc(P);
      End;
      Ok := True;
    End
    Else If T <> '' Then
      Err := 'Type de cl'#130' ' + Clean(Copy(T, 1, 30)) + ' refus'#130' : ECDSA P-256, RSA ou Ed25519 seulement.';
  End;
  { effacer ce qui a ete lu (cle privee) }
  BufFree(B); BufFree(D);
  If Err <> '' Then Exit;
  If (Not Ok) Or (BN <= 0) Then
  Begin
    Err := 'Format de cl'#130' non reconnu (.pub, .ppk, .pem RSA/EC/PKCS #8, cl'#130' priv'#130'e OpenSSH).';
    Exit;
  End;
  If Note = '' Then Note := 'cle importee (' + KTypeName(KeyTypeOf(@Bl, BN)) + ')';
  KeyAddBlob(Nm, @Bl, BN, Clean(Note), Err);
  For K := 0 To 1023 Do Bl[K] := 0;
  If Err = '' Then LogMsg('Cl'#130' ' + KTypeName(KType[NKeys - 1]) + ' import'#130'e pour ' + Nm + ' (' + Clean(Note) + ').');
End;

{ ==================================================================== }
{ Programme de la session : pseudo-terminal du noyau (OS/2-0) ou        }
{ /bin/sh par des tubes (Linux, essais)                                 }
{ ==================================================================== }

Var
  PtyH : LongInt;
  PtyCode : LongInt;

{$IFDEF OS2PC}
Function PtyStart(Cmd, Title : String) : Boolean;
Begin
  If Cmd = '' Then PtyH := KSesCtl(25, 0, Z2(Title)) Else PtyH := KSesCtl(25, Z(Cmd), Z2(Title));
  PtyCode := 0;
  PtyStart := PtyH >= 0;
End;

{ >= 0 : octets lus ; -1 : le programme est fini (et tout est lu) }
Function PtyRead(P : PBytes; N : LongInt) : LongInt;
Var A : Array[0..1] Of LongInt;
Begin
  A[0] := LongInt(P); A[1] := N;
  PtyRead := KSesCtl(26, PtyH, LongInt(@A));
End;

{ octets acceptes par le clavier de la session }
Function PtyWrite(P : PBytes; N : LongInt) : LongInt;
Var A : Array[0..1] Of LongInt; R : LongInt;
Begin
  A[0] := LongInt(P); A[1] := N;
  R := KSesCtl(27, PtyH, LongInt(@A));
  If R < 0 Then R := N;
  PtyWrite := R;
End;

Procedure PtyStop;
Begin
  If PtyH >= 0 Then Dummy := KSesCtl(28, PtyH, 0);
  PtyH := -1;
End;

{ fin des entrees du client (EOF) : le clavier de la session reste ouvert }
Procedure PtyEof;
Begin
End;
{$ELSE}
Var
  LPid, LIn, LOut : LongInt;
  LDone : Boolean;

Function PtyStart(Cmd, Title : String) : Boolean;
Var Pi, Po : TFilDes; Pid, K : LongInt; Av : Array[0..3] Of PChar; Cz : Array[0..259] Of Char;
Begin
  PtyStart := False;
  PtyCode := 0;
  If fpPipe(Pi) <> 0 Then Exit;
  If fpPipe(Po) <> 0 Then
  Begin
    fpClose(Pi[0]); fpClose(Pi[1]);
    Exit;
  End;
  For K := 1 To Length(Cmd) Do Cz[K - 1] := Cmd[K];
  Cz[Length(Cmd)] := #0;
  Av[0] := '/bin/sh';
  If Cmd = '' Then
  Begin
    Av[1] := '-i'; Av[2] := Nil;
  End
  Else
  Begin
    Av[1] := '-c'; Av[2] := @Cz[0];
  End;
  Av[3] := Nil;
  Pid := fpFork;
  If Pid = 0 Then
  Begin
    fpDup2(Pi[0], 0); fpDup2(Po[1], 1); fpDup2(Po[1], 2);
    For K := 3 To 255 Do fpClose(K);
    fpExecv('/bin/sh', @Av);
    fpExit(127);
  End;
  fpClose(Pi[0]); fpClose(Po[1]);
  If Pid < 0 Then
  Begin
    fpClose(Pi[1]); fpClose(Po[0]);
    Exit;
  End;
  LPid := Pid; LIn := Pi[1]; LOut := Po[0]; LDone := False;
  fpFcntl(LOut, F_SETFL, fpFcntl(LOut, F_GETFL) Or O_NONBLOCK);
  fpFcntl(LIn, F_SETFL, fpFcntl(LIn, F_GETFL) Or O_NONBLOCK);
  PtyH := 0;
  If Title = '' Then K := 0;
  PtyStart := True;
End;

Function PtyRead(P : PBytes; N : LongInt) : LongInt;
Var R : LongInt; St : cint;
Begin
  R := fpRead(LOut, P^, N);
  If R > 0 Then PtyRead := R
  Else If (R < 0) And (fpGetErrno = ESysEAGAIN) Then PtyRead := 0
  Else
  Begin
    If Not LDone Then
    Begin
      St := 0;
      If fpWaitPid(LPid, @St, 0) = LPid Then PtyCode := WEXITSTATUS(St);
      LDone := True;
    End;
    PtyRead := -1;
  End;
End;

Function PtyWrite(P : PBytes; N : LongInt) : LongInt;
Var R, K : LongInt; T : Array[0..32767] Of Byte;
Begin
  { Entree du terminal (CR) : fin de ligne de /bin/sh (LF) }
  If N > SizeOf(T) Then N := SizeOf(T);
  For K := 0 To N - 1 Do
    If P^[K] = 13 Then T[K] := 10 Else T[K] := P^[K];
  If LIn < 0 Then
  Begin
    PtyWrite := N;
    Exit;
  End;
  R := fpWrite(LIn, T, N);
  If R < 0 Then
  Begin
    If fpGetErrno = ESysEAGAIN Then R := 0 Else R := N;
  End;
  PtyWrite := R;
End;

Procedure PtyStop;
Begin
  If PtyH < 0 Then Exit;
  If Not LDone Then
  Begin
    fpKill(LPid, SIGKILL);
    fpWaitPid(LPid, Nil, 0);
    LDone := True;
  End;
  If LIn >= 0 Then fpClose(LIn);
  fpClose(LOut);
  LIn := -1;
  PtyH := -1;
End;

{ fin des entrees du client (EOF) : fin de l'entree standard du programme }
Procedure PtyEof;
Begin
  If LIn >= 0 Then fpClose(LIn);
  LIn := -1;
End;
{$ENDIF}

{ ==================================================================== }
{ SSH-2 : transport (RFC 4253), authentification (RFC 4252) et          }
{ connexion (RFC 4254) ; une connexion a la fois, lectures avec delai   }
{ ==================================================================== }

Const
  SshMaxPkt = 36000;        { charge utile d'un paquet (RFC 4253 : 32768 au moins) }
  SshRxCap = 65600;
  LocWinSz = 32768;         { fenetre accordee au client }
  SfWinSz = 262144;         { fenetre accordee au client en SFTP (demande 393) }
  SrvKex = 'curve25519-sha256,curve25519-sha256@libssh.org';
  SrvHost = 'ecdsa-sha2-nistp256';
  SrvEnc = 'aes128-gcm@openssh.com,aes128-ctr';
  SrvMac = 'hmac-sha2-256-etm@openssh.com,hmac-sha2-256';
  GcmName = 'aes128-gcm@openssh.com';

Var
  SSock, SrvListen : LongInt;
  RxB : Array[0..SshRxCap - 1] Of Byte;
  RxLen : LongInt;
  Pk : Array[0..SshMaxPkt + 15] Of Byte;     { paquet recu : Pk[0] = numero du message }
  PkLen, Rp : LongInt;
  PBad, GLong : Boolean;
  Op : Array[0..SshMaxPkt + 15] Of Byte;     { paquet a envoyer }
  OpLen : LongInt;
  TxB : Array[0..SshMaxPkt + 127] Of Byte;
  RdSeq, WrSeq, RdMode, WrMode : LongInt;    { 0 clair, 1 ctr + hmac, 2 ctr + etm, 3 gcm }
  RdAes, WrAes : TAes;
  RdCtr, WrCtr : TBlk;
  RdMi, RdMo, WrMi, WrMo : TSha;
  TEof, TFail : Boolean;
  TErr : String;
  TDeadline : LongInt;
  TStop : ^Boolean;
  TBytesIn, TBytesOut : LongInt;
  { echange de cles }
  VC, VS : String;
  IC : Array[0..16383] Of Byte;
  ICLen : LongInt;
  IS_ : Array[0..1023] Of Byte;
  ISLen : LongInt;
  SessId, KH : TB32;
  KK : Array[0..47] Of Byte;
  KKLen : LongInt;
  HaveSid, Strict, KexSent, KexSkip, ExtInfo : Boolean;
  KexAlg, HostAlg, EncCS, EncSC, MacCS, MacSC : String[40];
  NKex : LongInt;
  { authentification et canal }
  Authed, SvcOk, KbdWait, Quit : Boolean;
  AuthTries : LongInt;
  KbdUser : String[64];
  ChOpen, ChWas, ChEofIn, ChCloseOut : Boolean;
  ChPeer, RemWin, RemMax, LocWin, LocUsed, ClosedT, LastAct, GraceEnd : LongInt;
  PtyOn, PtyReq, EofSent : Boolean;
  TermCols, TermRows : LongInt;
  InQ : Array[0..SfWinSz + 36000] Of Byte;
  InLen : LongInt;
  OutB : Array[0..16383] Of Byte;
  { etat pour la fenetre }
  SessOn, KickNow : Boolean;
  SessUser : String[32];
  SessClient, SessCipher, SessProg, SessWhy : String[80];
  SessIp, SessT0, SessIn, SessOut, SessStart : LongInt;
  PendSock, PendIp : LongInt;
  StatConn, StatFail, StatRefused : LongInt;
  { premiers octets deja lus d'une connexion en attente (rendus a la
    session qui la servira) }
  PreBuf : Array[0..255] Of Byte;
  PreLen : LongInt;

Const
  { ligne de version de la sonde de SSHSRV /STATUS : le serveur lui
    repond par sa banniere puis ferme, sans session ni journal }
  StaProbe = 'SSH-2.0-OS2Zero_STATUS';

Function IsProbeBuf(P : PBytes; N : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsProbeBuf := False;
  If N < Length(StaProbe) Then Exit;
  For K := 1 To Length(StaProbe) Do
    If P^[K - 1] <> Ord(StaProbe[K]) Then Exit;
  IsProbeBuf := True;
End;

{ connexion qui va etre refusee (session ouverte, aucun compte, adresse
  verrouillee) : si c'est la sonde de SSHSRV /STATUS (sa ligne de version
  arrive dans les Ms millisecondes), lui donner la banniere avec la raison
  (busy, nouser, locked) et rendre Vrai : pas de refus au journal }
Function ProbeReply(S : LongInt; Note : String; Ms : LongInt) : Boolean;
Var B : Array[0..63] Of Byte; R, N, T0 : LongInt; L : String;
Begin
  ProbeReply := False;
  N := 0; T0 := PTicks;
  Repeat
    If PWait(S, False, MaxI(1, Ms - (PTicks - T0))) Then
    Begin
      R := PRecv(S, @B[N], 64 - N);
      If R <= 0 Then
      Begin
        If R <> -1 Then Break;
      End
      Else N := N + R;
    End;
  Until (N >= Length(StaProbe)) Or (PTicks - T0 >= Ms);
  If Not IsProbeBuf(@B, N) Then Exit;
  L := 'SSH-2.0-OS2Zero_SSHSRV_' + AppVer + ' ' + Note + Crlf;
  Dummy := PSend(S, @L[1], Length(L));
  ProbeReply := True;
End;

Procedure SshFail(S : String);
Begin
  If Not TFail Then TErr := S;
  TFail := True;
End;

Function TLeft : LongInt;
Begin
  If TDeadline = 0 Then TLeft := 1000000000 Else TLeft := TDeadline - PTicks;
End;

Function StopAsked : Boolean;
Begin
  StopAsked := False;
  If TStop <> Nil Then StopAsked := TStop^;
End;

Procedure RefuseExtra; Forward;
Procedure StaSync(Force : Boolean); Forward;

{ lire ce qui arrive (au moins un octet) dans RxB }
Function NetFill : Boolean;
Var R, W : LongInt;
Begin
  NetFill := False;
  If TFail Or TEof Then Exit;
  If RxLen >= SshRxCap Then
  Begin
    SshFail('paquet trop long');
    Exit;
  End;
  Repeat
    If StopAsked Then
    Begin
      SshFail('arr'#136't du serveur');
      Exit;
    End;
    If TLeft <= 0 Then
    Begin
      SshFail('d'#130'lai d'#130'pass'#130);
      Exit;
    End;
    { avant l'authentification : les autres connexions (remplacement) }
    If Not Authed Then
    Begin
      RefuseExtra;
      If Quit Or TFail Then
      Begin
        SshFail('connexion remplac'#130'e');
        Exit;
      End;
    End;
    StaSync(False);
    W := MinI(TLeft, 250);
    If W < 1 Then W := 1;
    If PWait(SSock, False, W) Then
    Begin
      R := PRecv(SSock, @RxB[RxLen], SshRxCap - RxLen);
      If R > 0 Then
      Begin
        RxLen := RxLen + R;
        TBytesIn := TBytesIn + R;
        RandStir(R);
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
        SshFail('connexion interrompue');
        Exit;
      End;
    End;
  Until False;
End;

Function NetNeed(N : LongInt) : Boolean;
Begin
  NetNeed := False;
  While RxLen < N Do
    If Not NetFill Then Exit;
  NetNeed := True;
End;

Function NetSendAll(P : PBytes; N : LongInt) : Boolean;
Var K, R, T0 : LongInt;
Begin
  NetSendAll := False;
  If TFail Then Exit;
  K := 0; T0 := PTicks;
  While K < N Do
  Begin
    R := PSend(SSock, @P^[K], N - K);
    If R < 0 Then
    Begin
      SshFail('envoi impossible');
      Exit;
    End;
    If R = 0 Then
    Begin
      If (PTicks - T0 > 30000) Or StopAsked Then
      Begin
        SshFail('le client ne lit plus');
        Exit;
      End;
      Dummy := Ord(PWait(SSock, True, 200));
    End
    Else
    Begin
      K := K + R; T0 := PTicks;
    End;
  End;
  TBytesOut := TBytesOut + N;
  NetSendAll := True;
End;

{ code d'authentification : HMAC-SHA-256(cle, sequence || paquet) }
Procedure MacSeq(Var Mi, Mo : TSha; Seq : LongInt; P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha; T : TB32; Sb : Array[0..3] Of Byte;
Begin
  SB32(@Sb, 0, Seq);
  C := Mi;
  ShaUpd(C, @Sb, 4);
  ShaUpd(C, P, N);
  ShaFinal(C, T);
  C := Mo;
  ShaUpd(C, @T, 32);
  ShaFinal(C, Out_);
End;

{ paquet complet dans Pk (dechiffre, authentifie) }
Function PktRecv : Boolean;
Var L, Tot, Pad, N, Ml : LongInt; Mac : TB32;
Begin
  PktRecv := False;
  If TFail Then Exit;
  If RdMode = 1 Then
  Begin
    { la longueur est chiffree : premier bloc d'abord }
    If Not NetNeed(16) Then Exit;
    CtrRun(RdAes, RdCtr, @RxB, 16);
    L := GB32(@RxB, 0);
    If (L < 12) Or (L > SshMaxPkt + 64) Or (((L + 4) And 15) <> 0) Then
    Begin
      SshFail('longueur de paquet invalide');
      Exit;
    End;
    Tot := 4 + L;
    Ml := 32;
    If Not NetNeed(Tot + Ml) Then Exit;
    If Tot > 16 Then CtrRun(RdAes, RdCtr, @RxB[16], Tot - 16);
    MacSeq(RdMi, RdMo, RdSeq, @RxB, Tot, Mac);
    If Not SameBytes(@Mac, @RxB[Tot], 32) Then
    Begin
      SshFail('code d''authentification (MAC) invalide');
      Exit;
    End;
  End
  Else
  Begin
    If Not NetNeed(4) Then Exit;
    L := GB32(@RxB, 0);
    If RdMode = 0 Then Ml := 0 Else If RdMode = 2 Then Ml := 32 Else Ml := 16;
    If (L < 8) Or (L > SshMaxPkt + 64) Or ((RdMode = 0) And (((L + 4) And 7) <> 0)) Or
       ((RdMode <> 0) And ((L And 15) <> 0)) Then
    Begin
      SshFail('longueur de paquet invalide');
      Exit;
    End;
    Tot := 4 + L;
    If Not NetNeed(Tot + Ml) Then Exit;
    If RdMode = 2 Then
    Begin
      MacSeq(RdMi, RdMo, RdSeq, @RxB, Tot, Mac);
      If Not SameBytes(@Mac, @RxB[Tot], 32) Then
      Begin
        SshFail('code d''authentification (MAC) invalide');
        Exit;
      End;
      CtrRun(RdAes, RdCtr, @RxB[4], L);
    End
    Else If RdMode = 3 Then
    Begin
      RdAes.Seq := 0;
      If Not GcmRun(RdAes, @RxB, 4, @RxB[4], L, @RxB[4], @RxB[Tot], True) Then
      Begin
        SshFail('etiquette AES-GCM invalide');
        Exit;
      End;
      GcmNext(RdAes);
    End;
  End;
  Pad := RxB[4];
  N := L - Pad - 1;
  If (Pad < 4) Or (N < 1) Or (N > SshMaxPkt) Then
  Begin
    SshFail('remplissage de paquet invalide');
    Exit;
  End;
  Move(RxB[5], Pk[0], N);
  PkLen := N; Rp := 1; PBad := False; GLong := False;
  Tot := Tot + Ml;
  FillChar(RxB[0], Tot, 0);
  If RxLen > Tot Then Move(RxB[Tot], RxB[0], RxLen - Tot);
  RxLen := RxLen - Tot;
  RdSeq := RdSeq + 1;
  PktRecv := True;
End;

{ envoyer une charge utile (chiffree et authentifiee apres NEWKEYS) }
Function PktSend(P : PBytes; N : LongInt) : Boolean;
Var Bs, Base, Pad, L, Tot : LongInt; Mac : TB32;
Begin
  PktSend := False;
  If TFail Or (N < 1) Or (N > SshMaxPkt) Then Exit;
  If WrMode = 0 Then Bs := 8 Else Bs := 16;
  If WrMode >= 2 Then Base := 1 + N Else Base := 5 + N;
  Pad := Bs - (Base Mod Bs);
  If Pad < 4 Then Pad := Pad + Bs;
  L := 1 + N + Pad;
  Tot := 4 + L;
  SB32(@TxB, 0, L);
  TxB[4] := Pad;
  Move(P^[0], TxB[5], N);
  RandFill(@TxB[5 + N], Pad);
  Case WrMode Of
    1 :
      Begin
        MacSeq(WrMi, WrMo, WrSeq, @TxB, Tot, Mac);
        CtrRun(WrAes, WrCtr, @TxB, Tot);
        Move(Mac, TxB[Tot], 32);
        Tot := Tot + 32;
      End;
    2 :
      Begin
        CtrRun(WrAes, WrCtr, @TxB[4], L);
        MacSeq(WrMi, WrMo, WrSeq, @TxB, Tot, Mac);
        Move(Mac, TxB[Tot], 32);
        Tot := Tot + 32;
      End;
    3 :
      Begin
        WrAes.Seq := 0;
        Dummy := Ord(GcmRun(WrAes, @TxB, 4, @TxB[4], L, @TxB[4], @TxB[Tot], False));
        GcmNext(WrAes);
        Tot := Tot + 16;
      End;
  End;
  WrSeq := WrSeq + 1;
  PktSend := NetSendAll(@TxB, Tot);
End;

{ --- construction des messages --- }

Procedure OInit(T : LongInt);
Begin
  Op[0] := T;
  OpLen := 1;
End;

Procedure OB(V : LongInt);
Begin
  If OpLen >= SshMaxPkt Then Exit;
  Op[OpLen] := V And 255;
  Inc(OpLen);
End;

Procedure OU32(V : LongInt);
Begin
  If OpLen + 4 > SshMaxPkt Then Exit;
  SB32(@Op, OpLen, V);
  OpLen := OpLen + 4;
End;

Procedure OStr(P : PBytes; N : LongInt);
Begin
  If OpLen + 4 + N > SshMaxPkt Then Exit;
  OpLen := PutStrB(@Op, OpLen, P, N);
End;

Procedure OStrS(S : String);
Begin
  OStr(@S[1], Length(S));
End;

Function OSend : Boolean;
Begin
  OSend := PktSend(@Op, OpLen);
End;

{ --- lecture des messages (Rp : position dans Pk) --- }

Function GB : LongInt;
Begin
  If Rp < PkLen Then
  Begin
    GB := Pk[Rp];
    Inc(Rp);
  End
  Else
  Begin
    GB := 0;
    PBad := True;
  End;
End;

Function GU32 : LongInt;
Begin
  If Rp + 4 <= PkLen Then
  Begin
    GU32 := GB32(@Pk, Rp);
    Rp := Rp + 4;
  End
  Else
  Begin
    GU32 := 0;
    PBad := True;
    Rp := PkLen;
  End;
End;

{ chaine : position et longueur dans Pk }
Function GStr(Var O, N : LongInt) : Boolean;
Var L : LongInt;
Begin
  GStr := False;
  O := Rp; N := 0;
  L := GU32;
  If PBad Then Exit;
  If (L < 0) Or (L > PkLen - Rp) Then
  Begin
    PBad := True;
    Rp := PkLen;
    Exit;
  End;
  O := Rp; N := L;
  Rp := Rp + L;
  GStr := True;
End;

{ chaine courte (plus de 255 octets : GLong, texte tronque) }
Function GS : String;
Var O, N, K : LongInt; S : String;
Begin
  S := '';
  If GStr(O, N) Then
  Begin
    If N > 255 Then
    Begin
      GLong := True;
      N := 255;
    End;
    For K := 0 To N - 1 Do S := S + Chr(Pk[O + K]);
  End;
  GS := S;
End;

{ --- listes de noms (separes par des virgules) --- }

Function ListNext(Var O, N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Pk[O] <> 44) Do
  Begin
    If Length(S) < 80 Then S := S + Chr(Pk[O]);
    Inc(O); Dec(N);
  End;
  If N > 0 Then
  Begin
    Inc(O); Dec(N);
  End;
  ListNext := S;
End;

Function InList(Nm, L : String) : Boolean;
Begin
  InList := (Nm <> '') And (Pos(',' + Nm + ',', ',' + L + ',') > 0);
End;

{ premier nom de la liste du client que le serveur connait }
Function Choose(O, N : LongInt; Srv : String) : String;
Var S : String;
Begin
  Choose := '';
  While N > 0 Do
  Begin
    S := ListNext(O, N);
    If InList(S, Srv) Then
    Begin
      Choose := S;
      Exit;
    End;
  End;
End;

Function FirstName(O, N : LongInt) : String;
Begin
  FirstName := ListNext(O, N);
End;

{ --- echange de cles : curve25519-sha256 (RFC 8731), ecdsa-sha2-nistp256 --- }

Procedure SendKexInit;
Begin
  OInit(20);
  RandFill(@Op[1], 16);
  OpLen := 17;
  OStrS(SrvKex + ',kex-strict-s-v00@openssh.com');
  OStrS(SrvHost);
  OStrS(SrvEnc); OStrS(SrvEnc);
  OStrS(SrvMac); OStrS(SrvMac);
  OStrS('none'); OStrS('none');
  OStrS(''); OStrS('');
  OB(0);
  OU32(0);
  Move(Op, IS_, OpLen);
  ISLen := OpLen;
  KexSent := OSend;
End;

{ KEXINIT du client (dans Pk) : choix des algorithmes }
Function KexParse : Boolean;
Var O, N : LongInt; FKex, FHost, CmpCS, CmpSC : String; Follows : Boolean;
Begin
  KexParse := False;
  If PkLen > SizeOf(IC) Then
  Begin
    SshFail('KEXINIT trop long');
    Exit;
  End;
  Move(Pk, IC, PkLen);
  ICLen := PkLen;
  Rp := 17;
  If PkLen < 17 Then PBad := True;
  FKex := ''; FHost := '';
  If GStr(O, N) Then
  Begin
    FKex := FirstName(O, N);
    KexAlg := Choose(O, N, SrvKex);
    { echange strict : seulement annonce dans le premier KEXINIT }
    If Not HaveSid Then
    Begin
      Strict := Choose(O, N, 'kex-strict-c-v00@openssh.com') <> '';
      { RFC 8308 : le client accepte SSH_MSG_EXT_INFO }
      ExtInfo := Choose(O, N, 'ext-info-c') <> '';
    End;
  End;
  If GStr(O, N) Then
  Begin
    FHost := FirstName(O, N);
    HostAlg := Choose(O, N, SrvHost);
  End;
  If GStr(O, N) Then EncCS := Choose(O, N, SrvEnc);
  If GStr(O, N) Then EncSC := Choose(O, N, SrvEnc);
  If GStr(O, N) Then MacCS := Choose(O, N, SrvMac);
  If GStr(O, N) Then MacSC := Choose(O, N, SrvMac);
  CmpCS := ''; CmpSC := '';
  If GStr(O, N) Then CmpCS := Choose(O, N, 'none');
  If GStr(O, N) Then CmpSC := Choose(O, N, 'none');
  Dummy := Ord(GStr(O, N));
  Dummy := Ord(GStr(O, N));
  Follows := GB <> 0;
  Dummy := GU32;
  If PBad Then
  Begin
    SshFail('KEXINIT invalide');
    Exit;
  End;
  If KexAlg = '' Then SshFail('aucun '#130'change de cl'#130's commun (curve25519-sha256 exig'#130')')
  Else If HostAlg = '' Then SshFail('aucun type de cl'#130' d''h'#147'te commun (ecdsa-sha2-nistp256 exig'#130')')
  Else If (EncCS = '') Or (EncSC = '') Then SshFail('aucun chiffrement commun (aes128-gcm ou aes128-ctr exig'#130')')
  Else If ((MacCS = '') And (EncCS <> GcmName)) Or ((MacSC = '') And (EncSC <> GcmName)) Then
    SshFail('aucun code d''authentification commun (hmac-sha2-256 exig'#130')')
  Else If (CmpCS = '') Or (CmpSC = '') Then SshFail('compression exig'#130'e par le client (non prise en charge)');
  If TFail Then Exit;
  KexSkip := Follows And ((FKex <> KexAlg) Or (FHost <> HostAlg));
  KexParse := True;
End;

Procedure HStr(Var C : TSha; P : PBytes; N : LongInt);
Var B : Array[0..3] Of Byte;
Begin
  SB32(@B, 0, N);
  ShaUpd(C, @B, 4);
  If N > 0 Then ShaUpd(C, P, N);
End;

{ KEX_ECDH_INIT (dans Pk) -> KEX_ECDH_REPLY }
Function KexEcdh : Boolean;
Var O, N, K, Allz, Il, Sl : LongInt; QC, QS, Priv, Base, Shr_, H, Hh, R, S : TB32; C : TSha;
    Ib : Array[0..79] Of Byte; Sb : Array[0..127] Of Byte; Nm : String;
Begin
  KexEcdh := False;
  Rp := 1;
  If (Not GStr(O, N)) Or (N <> 32) Then
  Begin
    SshFail('cl'#130' publique X25519 du client invalide');
    Exit;
  End;
  For K := 0 To 31 Do QC[K] := Pk[O + K];
  RandFill(@Priv, 32);
  For K := 0 To 31 Do Base[K] := 0;
  Base[0] := 9;
  X25519(QS, Priv, Base);
  X25519(Shr_, Priv, QC);
  Allz := 0;
  For K := 0 To 31 Do Allz := Allz Or Shr_[K];
  If Allz = 0 Then
  Begin
    SshFail('secret partag'#130' nul (cl'#130' du client invalide)');
    Exit;
  End;
  { K : les 32 octets du secret, entier gros-boutiste en mpint }
  KKLen := PutMp(@KK, 0, @Shr_, 32);
  { H = SHA-256(V_C, V_S, I_C, I_S, K_S, Q_C, Q_S, K) }
  ShaInit(C);
  HStr(C, @VC[1], Length(VC));
  HStr(C, @VS[1], Length(VS));
  HStr(C, @IC, ICLen);
  HStr(C, @IS_, ISLen);
  HStr(C, @HostBlob, HostBlobLen);
  HStr(C, @QC, 32);
  HStr(C, @QS, 32);
  ShaUpd(C, @KK, KKLen);
  ShaFinal(C, H);
  If Not HaveSid Then
  Begin
    SessId := H;
    HaveSid := True;
  End;
  KH := H;
  { signature ECDSA de SHA-256(H) }
  Sha256(@H, 32, Hh);
  EcSign(@HostD, @Hh, @R, @S);
  Il := PutMp(@Ib, 0, @R, 32);
  Il := PutMp(@Ib, Il, @S, 32);
  Nm := 'ecdsa-sha2-nistp256';
  Sl := PutStrB(@Sb, 0, @Nm[1], Length(Nm));
  Sl := PutStrB(@Sb, Sl, @Ib, Il);
  OInit(31);
  OStr(@HostBlob, HostBlobLen);
  OStr(@QS, 32);
  OStr(@Sb, Sl);
  For K := 0 To 31 Do
  Begin
    Priv[K] := 0; Shr_[K] := 0;
  End;
  KexEcdh := OSend;
End;

{ cle derivee : SHA-256(K || H || lettre || identifiant de session) }
Procedure KexKey(Ch : Char; Var Out_ : TB32);
Var C : TSha; B : Array[0..0] Of Byte;
Begin
  ShaInit(C);
  ShaUpd(C, @KK, KKLen);
  ShaUpd(C, @KH, 32);
  B[0] := Ord(Ch);
  ShaUpd(C, @B, 1);
  ShaUpd(C, @SessId, 32);
  ShaFinal(C, Out_);
End;

Procedure KeysSet(Var A : TAes; Var Ctr : TBlk; Var Mi, Mo : TSha; Var Mode : LongInt; Enc, Mac : String;
                  CIv, CKey, CMac : Char);
Var Iv, Ky, Mk : TB32; K : LongInt;
Begin
  KexKey(CIv, Iv); KexKey(CKey, Ky); KexKey(CMac, Mk);
  GcmInit(A, @Ky, @Iv);
  If Enc = GcmName Then Mode := 3
  Else
  Begin
    For K := 0 To 15 Do Ctr[K] := Iv[K];
    HmacPre(@Mk, 32, Mi, Mo);
    If Mac = 'hmac-sha2-256-etm@openssh.com' Then Mode := 2 Else Mode := 1;
  End;
  For K := 0 To 31 Do
  Begin
    Iv[K] := 0; Ky[K] := 0; Mk[K] := 0;
  End;
End;

{ paquet suivant de l'echange de cles (Want : numero attendu) }
Function KexWait(Want : LongInt; First : Boolean) : Boolean;
Var T : LongInt;
Begin
  KexWait := False;
  Repeat
    If Not PktRecv Then Exit;
    T := Pk[0];
    If KexSkip And (T = 30) Then KexSkip := False
    Else If T = Want Then
    Begin
      KexWait := True;
      Exit;
    End
    Else If T = 1 Then
    Begin
      SshFail('d'#130'connexion par le client');
      Exit;
    End
    Else If ((T = 2) Or (T = 3) Or (T = 4)) And Not (First And Strict) Then
    Else
    Begin
      SshFail('message ' + IStr(T) + ' inattendu pendant l'''#130'change de cl'#130's');
      Exit;
    End;
  Until False;
End;

{ echange de cles complet ; Pk : KEXINIT du client }
Function DoKex : Boolean;
Var First : Boolean;
Begin
  DoKex := False;
  First := Not HaveSid;
  If Not KexSent Then SendKexInit;
  If Not KexParse Then Exit;
  If Not KexWait(30, First) Then Exit;
  If Not KexEcdh Then Exit;
  OInit(21);
  If Not OSend Then Exit;
  KeysSet(WrAes, WrCtr, WrMi, WrMo, WrMode, EncSC, MacSC, 'B', 'D', 'F');
  If Strict Then WrSeq := 0;
  If Not KexWait(21, First) Then Exit;
  KeysSet(RdAes, RdCtr, RdMi, RdMo, RdMode, EncCS, MacCS, 'A', 'C', 'E');
  If Strict Then RdSeq := 0;
  KexSent := False;
  If First And ExtInfo Then
  Begin
    { algorithmes de signature des cles des utilisateurs (RFC 8308, 3.1) }
    OInit(7);
    OU32(1);
    OStrS('server-sig-algs');
    OStrS('ssh-ed25519,ecdsa-sha2-nistp256,rsa-sha2-512,rsa-sha2-256');
    If Not OSend Then Exit;
  End;
  Inc(NKex);
  SessCipher := 'curve25519, ' + Copy(EncSC, 1, 10);
  If EncSC <> GcmName Then SessCipher := SessCipher + ', ' + MacSC;
  If Strict Then SessCipher := SessCipher + ', strict';
  If Not First Then LogMsg('Cl'#130's renouvel'#130'es (' + Clean(SessUser) + ').');
  DoKex := True;
End;

{ ligne de version du client : SSH-2.0-... (lignes precedentes ignorees) }
Function ReadVersion : Boolean;
Var L : String; K, N, E : LongInt;
Begin
  ReadVersion := False;
  N := 0;
  Repeat
    E := -1;
    Repeat
      For K := 0 To RxLen - 1 Do
        If (E < 0) And (RxB[K] = 10) Then E := K;
      If E < 0 Then
      Begin
        If RxLen > 255 Then
        Begin
          SshFail('ligne de version trop longue');
          Exit;
        End;
        If Not NetFill Then Exit;
      End;
    Until E >= 0;
    L := '';
    For K := 0 To E - 1 Do
      If Length(L) < 255 Then L := L + Chr(RxB[K]);
    If (L <> '') And (L[Length(L)] = #13) Then Delete(L, Length(L), 1);
    Move(RxB[E + 1], RxB[0], RxLen - E - 1);
    RxLen := RxLen - E - 1;
    If Copy(L, 1, 4) = 'SSH-' Then Break;
    Inc(N);
    If N > 20 Then
    Begin
      SshFail('pas de ligne de version SSH');
      Exit;
    End;
  Until False;
  VC := L;
  If (Copy(L, 1, 8) <> 'SSH-2.0-') And (Copy(L, 1, 9) <> 'SSH-1.99-') Then
  Begin
    SshFail('protocole ' + Clean(Copy(L, 1, 12)) + ' refus'#130' (SSH-2 seulement)');
    Exit;
  End;
  ReadVersion := True;
End;

{ --- messages de la session --- }

Procedure SshDisconnect(Code : LongInt; Msg : String);
Begin
  If Quit Then Exit;
  Quit := True;
  If SessWhy = '' Then SessWhy := Msg;
  If TFail Then Exit;
  OInit(1);
  OU32(Code);
  OStrS(Msg);
  OStrS('');
  Dummy := Ord(OSend);
End;

Procedure AuthFailure;
Begin
  OInit(51);
  If CfgPwAuth Then OStrS('publickey,password,keyboard-interactive') Else OStrS('publickey');
  OB(0);
  Dummy := Ord(OSend);
End;

Procedure AuthResult(Nm : String; Ok : Boolean; How : String);
Begin
  If Ok Then
  Begin
    Authed := True; KbdWait := False;
    IpOk(SessIp);
    SessUser := UName[UserFind(Nm)];
    SessT0 := PTicks;
    SessOn := True;
    TDeadline := 0;
    OInit(52);
    Dummy := Ord(OSend);
    LogMsg('Connexion de ' + SessUser + ' depuis ' + IpStr(SessIp) + ' (' + How + ', ' + SessCipher + ').');
  End
  Else
  Begin
    Inc(AuthTries);
    Inc(StatFail);
    IpFail(SessIp);
    LogMsg(#144'chec de l''authentification de ' + Clean(Nm) + ' depuis ' + IpStr(SessIp) + ' (' + How + ').');
    PSleep(1000);
    If (AuthTries >= CfgTries) Or IpLocked(SessIp) Then
      SshDisconnect(14, 'Trop d''echecs d''authentification')
    Else AuthFailure;
  End;
End;

Procedure OnService;
Var Nm : String;
Begin
  Nm := GS;
  If (Nm = 'ssh-userauth') And Not Authed And Not PBad Then
  Begin
    SvcOk := True;
    OInit(6);
    OStrS(Nm);
    Dummy := Ord(OSend);
  End
  Else SshDisconnect(7, 'Service non disponible');
End;

{ signature ECDSA (contenu : mpint r, mpint s ; O, N dans Pk) -> R, S }
Function SigParse(O, N : LongInt; R, S : PBytes) : Boolean;
Var Sv, L, K, I, J, Z : LongInt;
Begin
  SigParse := False;
  Sv := Rp;
  Rp := O;
  For I := 0 To 1 Do
  Begin
    L := GU32;
    If PBad Or (L < 1) Or (L > 33) Or (Rp + L > O + N) Then
    Begin
      Rp := Sv;
      Exit;
    End;
    Z := 0;
    While (Z < L) And (Pk[Rp + Z] = 0) Do Inc(Z);
    If L - Z > 32 Then
    Begin
      Rp := Sv;
      Exit;
    End;
    For J := 0 To 31 Do
    Begin
      K := J - (32 - (L - Z));
      If I = 0 Then
      Begin
        If K >= 0 Then R^[J] := Pk[Rp + Z + K] Else R^[J] := 0;
      End
      Else If K >= 0 Then S^[J] := Pk[Rp + Z + K] Else S^[J] := 0;
    End;
    Rp := Rp + L;
  End;
  SigParse := Rp = O + N;
  Rp := Sv;
End;

{ algorithme de signature -> type de cle (1 ECDSA, 2 RSA, 3 Ed25519) ;
  ssh-rsa (SHA-1) refuse }
Function AlgType(Alg : String) : LongInt;
Begin
  If Alg = KeyAlg Then AlgType := 1
  Else If (Alg = 'rsa-sha2-256') Or (Alg = 'rsa-sha2-512') Then AlgType := 2
  Else If Alg = 'ssh-ed25519' Then AlgType := 3
  Else AlgType := 0;
End;

{ authentification par cle (RFC 4252, 7 ; RFC 8332 ; RFC 8709) }
Procedure OnPublicKey(Nm, Svc : String);
Var HasSig, Ok : Boolean; Alg, SAlg : String; BO, BN, SO, SN, K, D, T, EO, EL, NO, NL, IO, IL : LongInt;
    Q : Array[0..63] Of Byte; R, S, H : TB32; H5 : TB64; B : TBuf; Tx : String; Kb : PBytes;
Begin
  HasSig := GB <> 0;
  Alg := GS;
  If Not GStr(BO, BN) Then
  Begin
    SshDisconnect(2, 'Paquet invalide');
    Exit;
  End;
  K := -1;
  T := AlgType(Alg);
  If T > 0 Then K := KeyFind(Nm, @Pk[BO], BN);
  If (K >= 0) And (KType[K] <> T) Then K := -1;
  If K < 0 Then
  Begin
    { cle inconnue ou d'un autre type : on essaie la suivante (pas un echec) }
    AuthFailure;
    Exit;
  End;
  If Not HasSig Then
  Begin
    OInit(60);
    OStrS(Alg);
    OStr(@Pk[BO], BN);
    Dummy := Ord(OSend);
    Exit;
  End;
  { signature : chaine de l'algorithme puis chaine des donnees }
  Ok := GStr(SO, SN);
  If Ok Then
  Begin
    D := Rp;
    Rp := SO;
    SAlg := GS;
    Ok := (Not PBad) And GStr(IO, IL) And (Rp = SO + SN) And (SAlg = Alg);
    Rp := D;
  End;
  If Not Ok Then
  Begin
    AuthResult(Nm, False, 'cl'#130' ' + KNote[K] + ', signature invalide');
    Exit;
  End;
  { donnees signees : identifiant de session, requete }
  BufInit(B);
  D := 32;
  BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, D);
  BufAddB(B, @SessId, 32);
  BufAddC(B, 50);
  Tx := Nm; BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, Length(Tx)); BufAdd(B, Tx);
  Tx := Svc; BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, Length(Tx)); BufAdd(B, Tx);
  Tx := 'publickey'; BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, Length(Tx)); BufAdd(B, Tx);
  BufAddC(B, 1);
  Tx := Alg; BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, Length(Tx)); BufAdd(B, Tx);
  BufAddC(B, 0); BufAddC(B, 0); BufAddC(B, Sr(BN, 8) And 255); BufAddC(B, BN And 255);
  BufAddB(B, @Pk[BO], BN);
  Kb := @KBlob[K];
  Ok := False;
  Case T Of
    1 :
      If SigParse(IO, IL, @R, @S) And BlobToKey(Kb, KBLen[K], @Q) Then
      Begin
        Sha256(B.P, B.Len, H);
        Ok := EcVerify(@Q[0], @Q[32], @H, @R, @S);
      End;
    2 :
      If RsaParts(Kb, KBLen[K], EO, EL, NO, NL) And (IL >= NL - 1) And (IL <= NL) Then
      Begin
        If Alg = 'rsa-sha2-512' Then
        Begin
          Sha5(B.P, B.Len, 512, H5);
          Ok := RsaVerifyPkcs1(@Kb^[NO], NL, @Kb^[EO], EL, @Pk[IO], IL, 3, @H5, 64);
        End
        Else
        Begin
          Sha256(B.P, B.Len, H);
          Ok := RsaVerifyPkcs1(@Kb^[NO], NL, @Kb^[EO], EL, @Pk[IO], IL, 1, @H, 32);
        End;
      End;
    3 :
      If IL = 64 Then Ok := EdVerify(@Kb^[KBLen[K] - 32], @Pk[IO], B.P, B.Len);
  End;
  BufFree(B);
  AuthResult(Nm, Ok, 'cl'#130' ' + KNote[K]);
End;

Procedure OnAuthReq;
Var Nm, Svc, Meth, Pw : String; Chg : Boolean;
Begin
  If Not SvcOk Then
  Begin
    SshDisconnect(2, 'Service ssh-userauth non demande');
    Exit;
  End;
  Nm := GS; Svc := GS; Meth := GS;
  If PBad Then
  Begin
    SshDisconnect(2, 'Paquet invalide');
    Exit;
  End;
  If Svc <> 'ssh-connection' Then
  Begin
    SshDisconnect(7, 'Service non disponible');
    Exit;
  End;
  KbdWait := False;
  If GLong Then AuthResult(Clean(Nm), False, 'nom trop long')
  Else If Meth = 'publickey' Then OnPublicKey(Nm, Svc)
  Else If Not CfgPwAuth Then AuthFailure
  Else If Meth = 'password' Then
  Begin
    Chg := GB <> 0;
    Pw := GS;
    If PBad Then SshDisconnect(2, 'Paquet invalide')
    Else If Chg Or GLong Then AuthResult(Nm, False, 'mot de passe')
    Else AuthResult(Nm, UserCheck(Nm, Pw), 'mot de passe');
    FillChar(Pw, SizeOf(Pw), 0);
  End
  Else If Meth = 'keyboard-interactive' Then
  Begin
    KbdUser := Copy(Nm, 1, 64);
    KbdWait := True;
    OInit(60);
    OStrS(''); OStrS(''); OStrS('');
    OU32(1);
    OStrS('Password: ');
    OB(0);
    Dummy := Ord(OSend);
  End
  Else AuthFailure;
End;

Procedure OnInfoResp;
Var N : LongInt; Pw : String;
Begin
  If Not KbdWait Then
  Begin
    SshDisconnect(2, 'Reponse inattendue');
    Exit;
  End;
  KbdWait := False;
  N := GU32;
  Pw := GS;
  If PBad Or GLong Or (N <> 1) Or Not CfgPwAuth Then AuthResult(KbdUser, False, 'clavier interactif')
  Else AuthResult(KbdUser, UserCheck(KbdUser, Pw), 'clavier interactif');
  FillChar(Pw, SizeOf(Pw), 0);
End;

{ ==================================================================== }
{ Sous-systeme SFTP (demande 393) : version 3 du protocole de           }
{ transfert de fichiers (draft-ietf-secsh-filexfer-02, celle d'OpenSSH) }
{ ==================================================================== }

{ Le client demande le sous-systeme "sftp" (requete de canal subsystem,
  RFC 4254 6.5) ; les autres sous-systemes sont refuses. Les octets du
  canal (InQ) sont alors des paquets SFTP (longueur sur 4 octets, type,
  identifiant de la requete...) traites ici, sans fil ni tache de plus :
  la boucle de la session (Pump) traite les requetes completes tant que
  leur reponse tient dans SfOut, puis envoie SfOut au client en
  CHANNEL_DATA de 16 Ko au plus, dans la fenetre accordee par le client.
  La fenetre accordee au client passe a SfWinSz (256 Ko) : plusieurs
  requetes peuvent etre en vol (OpenSSH en envoie jusqu'a 64). Un READ
  rend 32 Ko au plus (le client redemande la suite) ; un WRITE peut
  porter 128 Ko (sftp -B 131072) ; limits@openssh.com annonce 32 Ko,
  la taille par defaut d'OpenSSH. Un paquet plus long ferme le canal.

  Chemins vus par le client (a la Unix, en UTF-8) :
    /                    liste des unites (C, D, E...) ;
    /C                   C:\ ; /C/OS2/INI.TXT : C:\OS2\INI.TXT ;
    /C:/OS2, C:/OS2      acceptes aussi (clients a la Windows) ;
    nom relatif          a partir du dossier de depart : SftpHome= de
                         SSHSRV.CFG (C:\, D:\TRAVAIL ou /D/TRAVAIL ; vide :
                         racine du disque d'OS/2) ;
    .. ne remonte jamais au-dessus de / ; * ? < > | " : et les noms de
    peripheriques (CON, NUL, COM1...) sont refuses. Sur le disque, les
    noms sont en page 850 (convertis depuis et vers l'UTF-8 du client) ;
    8.3 ou longs selon le systeme de fichiers de l'unite.

  Droits : un compte du serveur a deja tout le systeme par CMD.EXE ; SFTP
  donne le meme acces, sauf :
    - SftpReadOnly=1 (Parametres : SFTP en lecture seule) : toute
      ecriture (OPEN en ecriture, WRITE, SETSTAT, REMOVE, MKDIR, RMDIR,
      RENAME) rend PERMISSION_DENIED ;
    - les fichiers secrets du serveur (SSHSRV.KEY, SSHSRV.USR,
      SSHSRV.AUT, SSHSRV.CFG du dossier des reglages) ne se lisent ni ne
      s'ecrivent par SFTP, et ce dossier ne se renomme ni ne s'efface ;
    - Sftp=0 (Parametres : case SFTP) : le sous-systeme est refuse.
  Le journal (SSHSRV.LOG) dit l'ouverture et la fin de la session SFTP,
  avec le nombre de fichiers lus et ecrits et les octets ; jamais le
  contenu d'un fichier.

  Pris en charge : INIT/VERSION (le client peut annoncer plus que 3 : on
  repond 3), OPEN (lecture, ecriture, creation, troncature, ajout,
  exclusif), CLOSE, READ, WRITE, STAT, LSTAT, FSTAT, SETSTAT, FSETSTAT
  (taille, droits : lecture seule d'OS/2, date de modification), OPENDIR,
  READDIR (longname a la ls -l), REMOVE, MKDIR, RMDIR, REALPATH, RENAME ;
  extensions posix-rename@openssh.com, statvfs@openssh.com,
  fsync@openssh.com, limits@openssh.com. READLINK, SYMLINK,
  hardlink@openssh.com et les autres : OP_UNSUPPORTED (OS/2 n'a pas de
  liens). Fichiers de 2 Go au plus (decalages sur 32 bits). }

Const
  SfMaxPkt = 132096;        { paquet SFTP le plus long accepte (WRITE de 128 Ko) }
  SfMaxLen = 32768;         { READ, WRITE : octets au plus }
  SfOutCap = 72000;         { reponses en attente d'envoi }
  SfRoom = 34000;           { place gardee pour la plus longue reponse }
  SfMaxH = 16;              { descripteurs ouverts a la fois }
  SfDirMax = 30000;         { READDIR : octets au plus par reponse }
  FxOk = 0; FxEof = 1; FxNoFile = 2; FxPerm = 3; FxFail = 4; FxBad = 5; FxUnsup = 8;

Type
  TSfAttr = Record
    Size, Perm, ATime, MTime : LongInt;
    IsDir : Boolean;
  End;
  TSfH = Record
    Kind : LongInt;           { 0 libre, 1 fichier, 2 dossier, 3 liste des unites }
    Gen : LongInt;
    Fh : LongInt;             { fichier ou recherche d'OS/2 }
    Wr, App, Rd, Wrote, Pend, First, Open : Boolean;
    NBytes : LongInt;
    Path : String;            { chemin d'OS/2 (X:\...) }
    PendNm : String;          { entree lue mais pas encore rendue (READDIR) }
    PendA : TSfAttr;
    Drv : LongInt;            { liste des unites : lettre suivante }
    {$IFDEF OS2PC}
    FB : Array[0..319] Of Byte;
    {$ELSE}
    D : PDir;
    {$ENDIF}
  End;

Var
  SftpOn, SfDead, SfBad, SfBig : Boolean;
  SfIn, SfP, SfE : LongInt;            { requete courante dans InQ }
  SfOut : Array[0..SfOutCap - 1] Of Byte;
  SfOutLen, SfOutPos, SfMark : LongInt;
  SfH : Array[0..SfMaxH - 1] Of TSfH;
  SfGen, SfVer : LongInt;
  SfHome : String;                     { dossier de depart (chemin virtuel) }
  SfNRd, SfNWr, SfBRd, SfBWr, SfNReq : LongInt;

{$IFDEF OS2PC}
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosForceDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetPathInfo(PName, Level, PInfo, Cb, Flags : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosResetBuffer(H : LongInt) : LongInt; External 'DOSCALLS';
{$ENDIF}

{ --- noms : page 850 (disque d'OS/2) <-> UTF-8 (client) ; sous Linux
  (essais) les noms restent en UTF-8 --- }
{$IFDEF OS2PC}
Const
  Cp850U : Array[128..255] Of Word = (
    $C7, $FC, $E9, $E2, $E4, $E0, $E5, $E7, $EA, $EB, $E8, $EF, $EE, $EC, $C4, $C5,
    $C9, $E6, $C6, $F4, $F6, $F2, $FB, $F9, $FF, $D6, $DC, $F8, $A3, $D8, $D7, $192,
    $E1, $ED, $F3, $FA, $F1, $D1, $AA, $BA, $BF, $AE, $AC, $BD, $BC, $A1, $AB, $BB,
    $2591, $2592, $2593, $2502, $2524, $C1, $C2, $C0, $A9, $2563, $2551, $2557, $255D, $A2, $A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $E3, $C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $A4,
    $F0, $D0, $CA, $CB, $C8, $131, $CD, $CE, $CF, $2518, $250C, $2588, $2584, $A6, $CC, $2580,
    $D3, $DF, $D4, $D2, $F5, $D5, $B5, $FE, $DE, $DA, $DB, $D9, $FD, $DD, $AF, $B4,
    $AD, $B1, $2017, $BE, $B6, $A7, $F7, $B8, $B0, $A8, $B7, $B9, $B3, $B2, $25A0, $A0);
{$ENDIF}

{ nom du disque -> UTF-8 (rendu au client) }
Function NOut(S : String) : String;
{$IFDEF OS2PC}
Var R : String; K, U : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If Ord(S[K]) < 128 Then
    Begin
      If Length(R) < 255 Then R := R + S[K];
    End
    Else
    Begin
      U := Cp850U[Ord(S[K])];
      If Length(R) > 252 Then
      Else If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  NOut := R;
End;
{$ELSE}
Begin
  NOut := S;
End;
{$ENDIF}

{ nom du client (UTF-8) -> nom du disque ; un caractere sans equivalent
  dans la page 850 devient ? (nom refuse ensuite) ; un texte qui n'est
  pas de l'UTF-8 valide est garde tel quel }
Function NIn(S : String) : String;
{$IFDEF OS2PC}
Var R : String; K, C, U, N, J : LongInt; Ok : Boolean;
Begin
  R := ''; K := 1; Ok := True;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then
    Begin
      R := R + S[K];
      Inc(K);
    End
    Else
    Begin
      If (C And $E0) = $C0 Then N := 1
      Else If (C And $F0) = $E0 Then N := 2
      Else If (C And $F8) = $F0 Then N := 3
      Else
      Begin
        Ok := False;
        Break;
      End;
      If K + N > Length(S) Then
      Begin
        Ok := False;
        Break;
      End;
      U := C And ($3F Shr N);
      For J := 1 To N Do
      Begin
        If (Ord(S[K + J]) And $C0) <> $80 Then Ok := False;
        U := (U Shl 6) Or (Ord(S[K + J]) And $3F);
      End;
      If Not Ok Then Break;
      C := 0;
      For J := 128 To 255 Do If Cp850U[J] = U Then C := J;
      If C = 0 Then R := R + '?' Else R := R + Chr(C);
      K := K + N + 1;
    End;
  End;
  If Ok Then NIn := R Else NIn := S;
End;
{$ELSE}
Begin
  NIn := S;
End;
{$ENDIF}

{ nom de peripherique d'OS/2 (avec ou sans extension) }
Function SfDevName(N : String) : Boolean;
Var B : String; P : LongInt;
Begin
  B := UpStr(N);
  P := Pos('.', B);
  If P > 0 Then B := Copy(B, 1, P - 1);
  B := Trim(B);
  SfDevName := (B = 'CON') Or (B = 'PRN') Or (B = 'AUX') Or (B = 'NUL') Or (B = 'CLOCK$') Or (B = 'KBD$') Or
    (B = 'SCREEN$') Or (B = 'POINTER$') Or (B = 'MOUSE$') Or
    ((Length(B) = 4) And ((Copy(B, 1, 3) = 'COM') Or (Copy(B, 1, 3) = 'LPT')) And (B[4] In ['0'..'9']));
End;

{ un element de chemin est-il permis ? }
Function SfNameOk(N : String) : Boolean;
Var K : LongInt; AllDots : Boolean;
Begin
  SfNameOk := False;
  If (N = '') Or (Length(N) > 254) Then Exit;
  AllDots := True;
  For K := 1 To Length(N) Do
  Begin
    If (Ord(N[K]) < 32) Or (N[K] In [':', '<', '>', '|', '"', '*', '?', '\', '/']) Then Exit;
    If N[K] <> '.' Then AllDots := False;
  End;
  If AllDots Then Exit;
  If (N[Length(N)] = '.') Or (N[Length(N)] = ' ') Then Exit;
  If SfDevName(N) Then Exit;
  SfNameOk := True;
End;

{ chemin du client (deja en page 850) -> chemin virtuel normalise : "/"
  ou "/C/dossier/nom" ; Cwd : dossier de depart (virtuel). Rend FxOk,
  FxNoFile (unite inconnue) ou FxFail (nom refuse, chemin trop long) }
Function SfNorm(Cwd, Arg : String; Var V : String) : LongInt;
Var K, D : LongInt; P, Seg : String; Parts : Array[0..63] Of String[254];
Begin
  SfNorm := FxFail;
  V := '/';
  For K := 1 To Length(Arg) Do If Arg[K] = '\' Then Arg[K] := '/';
  { C:/... ou C: (clients a la Windows) : chemin absolu }
  If (Length(Arg) >= 2) And (Arg[2] = ':') And (UpCase(Arg[1]) In ['A'..'Z']) Then Arg := '/' + Arg;
  If (Arg <> '') And (Arg[1] = '/') Then P := Arg
  Else If Length(Cwd) + Length(Arg) + 1 > 255 Then Exit
  Else P := Cwd + '/' + Arg;
  If Length(P) < 255 Then P := P + '/';
  D := 0; Seg := '';
  For K := 1 To Length(P) Do
    If P[K] = '/' Then
    Begin
      If (Seg = '') Or (Seg = '.') Then
      Else If Seg = '..' Then
      Begin
        If D > 0 Then Dec(D);      { jamais au-dessus de / }
      End
      Else
      Begin
        If D = 0 Then
        Begin
          { premier element : une lettre d'unite (C ou C:) }
          If (Length(Seg) = 2) And (Seg[2] = ':') Then Seg := Copy(Seg, 1, 1);
          If (Length(Seg) <> 1) Or Not (UpCase(Seg[1]) In ['A'..'Z']) Then
          Begin
            SfNorm := FxNoFile;
            Exit;
          End;
          Seg := UpCase(Seg[1]);
        End
        Else If Not SfNameOk(Seg) Then Exit;
        If D >= 64 Then Exit;
        Parts[D] := Seg;
        Inc(D);
      End;
      Seg := '';
    End
    Else If Length(Seg) < 254 Then Seg := Seg + P[K];
  P := '';
  For K := 0 To D - 1 Do
  Begin
    If Length(P) + Length(Parts[K]) + 1 > 240 Then Exit;
    P := P + '/' + Parts[K];
  End;
  If P = '' Then P := '/';
  V := P;
  SfNorm := FxOk;
End;

{ chemin virtuel -> chemin d'OS/2 ('' : la liste des unites) }
Function SfNative(V : String) : String;
Var K : LongInt;
Begin
  If V = '/' Then
  Begin
    SfNative := '';
    Exit;
  End;
  For K := 1 To Length(V) Do If V[K] = '/' Then V[K] := '\';
  { "\C\dossier" -> "C:\dossier" ; "\C" -> "C:\" }
  If Length(V) = 2 Then SfNative := V[2] + ':\'
  Else SfNative := V[2] + ':' + Copy(V, 3, 255);
End;

{ fichiers du serveur que SFTP ne doit jamais lire ni ecrire }
Function SfGuarded(N : String) : Boolean;
Var U, Dd, F : String;
Begin
  SfGuarded := False;
  U := UpStr(N); Dd := UpStr(DataDir);
  If Dd = '' Then Exit;
  If Copy(U, 1, Length(Dd) + 1) <> Dd + '\' Then Exit;
  F := Copy(U, Length(Dd) + 2, 255);
  SfGuarded := (F = 'SSHSRV.KEY') Or (F = 'SSHSRV.USR') Or (F = 'SSHSRV.AUT') Or (F = 'SSHSRV.CFG');
End;

{ le dossier des reglages lui-meme : ni renomme ni efface (il se lit) }
Function SfGuardDir(N : String) : Boolean;
Begin
  SfGuardDir := (DataDir <> '') And (UpStr(N) = UpStr(DataDir));
End;

{ date et heure d'OS/2 (FDATE, FTIME) <-> secondes depuis 1970 }
Function DosToUnix(Dt, Tm : LongInt) : LongInt;
Var Y, Mo, D : LongInt;
Begin
  If Dt = 0 Then
  Begin
    DosToUnix := UnixTime(1980, 1, 1, 0, 0, 0);
    Exit;
  End;
  Y := 1980 + ((Dt Shr 9) And 127); Mo := (Dt Shr 5) And 15; D := Dt And 31;
  If (Mo < 1) Or (Mo > 12) Then Mo := 1;
  If D < 1 Then D := 1;
  DosToUnix := UnixTime(Y, Mo, D, (Tm Shr 11) And 31, (Tm Shr 5) And 63, (Tm And 31) * 2);
End;

Procedure UnixToDos(T : LongInt; Var Dt, Tm : LongInt);
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  If Y < 1980 Then
  Begin
    Y := 1980; Mo := 1; D := 1; H := 0; Mi := 0; S := 0;
  End;
  If Y > 2107 Then Y := 2107;
  Dt := ((Y - 1980) Shl 9) Or (Mo Shl 5) Or D;
  Tm := (H Shl 11) Or (Mi Shl 5) Or (S Div 2);
End;

{ --- couche des fichiers : OS/2 (DOSCALLS) ou Linux (essais). Les
  fonctions rendent 0 ou le code d'erreur du systeme. Sous Linux, l'unite
  X: est le dossier de la variable SFTP_X (C: : le dossier courant si
  aucune n'est definie). --- }

{$IFDEF OS2PC}
{ FILESTATUS3 (P : fdateCreation) -> attributs SFTP }
Procedure OsAttr(P : PBytes; Nm : String; Var A : TSfAttr);
Var At : LongInt; E : String;
Begin
  At := P^[20];
  A.IsDir := (At And $10) <> 0;
  A.Size := G32(P, 12);
  A.MTime := DosToUnix(G16(P, 8), G16(P, 10));
  If G16(P, 4) <> 0 Then A.ATime := DosToUnix(G16(P, 4), G16(P, 6)) Else A.ATime := A.MTime;
  If A.IsDir Then
  Begin
    A.Perm := $41ED;                          { drwxr-xr-x }
    A.Size := 0;
  End
  Else
  Begin
    If (At And 1) <> 0 Then A.Perm := $8124 Else A.Perm := $81A4;   { -r--r--r-- / -rw-r--r-- }
    E := UpStr(Copy(Nm, Length(Nm) - 3, 4));
    If (E = '.EXE') Or (E = '.COM') Or (E = '.CMD') Or (E = '.BAT') Then A.Perm := A.Perm Or $49;
  End;
End;
{$ELSE}
Function LxPath(N : String) : String;
Var B : String; K : LongInt;
Begin
  LxPath := '';
  If (Length(N) < 2) Or (N[2] <> ':') Then Exit;
  B := PEnv('SFTP_' + UpCase(N[1]));
  If (B = '') And (UpCase(N[1]) = 'C') And (PEnv('SFTP_D') = '') Then B := '.';
  If B = '' Then Exit;
  N := Copy(N, 3, 255);
  For K := 1 To Length(N) Do If N[K] = '\' Then N[K] := '/';
  If (N <> '') And (B[Length(B)] = '/') Then Delete(B, Length(B), 1);
  LxPath := B + N;
End;

Procedure LxAttr(Var St : Stat; Var A : TSfAttr);
Begin
  A.IsDir := fpS_ISDIR(St.st_mode);
  If St.st_size > $7FFFFFFF Then A.Size := $7FFFFFFF Else A.Size := St.st_size;
  A.Perm := St.st_mode;
  A.MTime := St.st_mtime; A.ATime := St.st_atime;
End;

Var
  LxZBuf : Array[0..511] Of Char;

{ chemin de Linux pour les fonctions qui veulent un PChar }
Function LxZ(N : String) : PChar;
Var S : String; K : LongInt;
Begin
  S := LxPath(N);
  For K := 1 To Length(S) Do LxZBuf[K - 1] := S[K];
  LxZBuf[Length(S)] := #0;
  LxZ := @LxZBuf[0];
End;

Function LxErr : LongInt;
Begin
  LxErr := fpGetErrno;
  If fpGetErrno = 0 Then LxErr := ESysEIO;
End;
{$ENDIF}

{ unites presentes : bit 0 = A: ... bit 25 = Z: }
Function NDrives : LongInt;
{$IFDEF OS2PC}
Var Cur, Map : LongInt;
Begin
  Cur := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Cur), LongInt(@Map)) <> 0 Then Map := 4;
  NDrives := Map;
End;
{$ELSE}
Var K, M : LongInt;
Begin
  M := 0;
  For K := 0 To 25 Do
    If LxPath(Chr(65 + K) + ':\') <> '' Then M := M Or (1 Shl K);
  NDrives := M;
End;
{$ENDIF}

Function NStat(N : String; Var A : TSfAttr) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..319] Of Byte; R, Fh, C : LongInt;
Begin
  While (Length(N) > 3) And (N[Length(N)] = '\') Do Delete(N, Length(N), 1);
  R := DosQueryPathInfo(Z(N), 1, LongInt(@B), 24);
  If R = 0 Then OsAttr(@B, N, A)
  Else If Length(N) > 3 Then
  Begin
    { dossier cree en memoire sur le CD (C:\SSHSRV du systeme en direct) :
      la recherche du dossier lui-meme echoue, celle de son contenu non }
    Fh := -1; C := 1;
    If (DosFindFirst(Z(N + '\*'), LongInt(@Fh), $37, LongInt(@B), 320, LongInt(@C), 1) = 0) And (C > 0) Then
    Begin
      DosFindClose(Fh);
      FillChar(A, SizeOf(A), 0);
      A.IsDir := True;
      A.Perm := $41ED;
      A.MTime := UnixTime(1980, 1, 1, 0, 0, 0);
      A.ATime := A.MTime;
      R := 0;
    End;
  End;
  NStat := R;
End;
{$ELSE}
Var St : Stat;
Begin
  If fpStat(LxPath(N), St) <> 0 Then
  Begin
    NStat := LxErr;
    Exit;
  End;
  LxAttr(St, A);
  NStat := 0;
End;
{$ENDIF}

{ Acc : 0 lecture, 1 ecriture, 2 les deux ; Disp : 0 ouvrir s'il existe,
  1 ouvrir ou creer, 2 creer ou tronquer, 3 tronquer s'il existe,
  4 creer s'il n'existe pas (exclusif) }
Function NOpen(N : String; Acc, Disp : LongInt; Var H : LongInt) : LongInt;
{$IFDEF OS2PC}
Const Fl : Array[0..4] Of LongInt = ($01, $11, $12, $02, $10);
Var A : LongInt;
Begin
  H := 0; A := 0;
  NOpen := DosOpen(Z(N), LongInt(@H), LongInt(@A), 0, 0, Fl[Disp], $40 Or Acc, 0);
End;
{$ELSE}
Var F : LongInt;
Begin
  Case Acc Of
    1 : F := O_WRONLY;
    2 : F := O_RDWR;
  Else
    F := O_RDONLY;
  End;
  Case Disp Of
    1 : F := F Or O_CREAT;
    2 : F := F Or O_CREAT Or O_TRUNC;
    3 : F := F Or O_TRUNC;
    4 : F := F Or O_CREAT Or O_EXCL;
  End;
  H := fpOpen(LxPath(N), F, 420);
  If H < 0 Then NOpen := LxErr Else NOpen := 0;
End;
{$ENDIF}

Procedure NClose(H : LongInt);
Begin
  PClose(H);
End;

Function NSeek(H, Off : LongInt; FromEnd : Boolean) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If FromEnd Then NSeek := DosSetFilePtr(H, 0, 2, LongInt(@A))
  Else NSeek := DosSetFilePtr(H, Off, 0, LongInt(@A));
End;
{$ELSE}
Var R : Int64;
Begin
  If FromEnd Then R := fpLSeek(H, 0, Seek_End) Else R := fpLSeek(H, Off, Seek_Set);
  If R < 0 Then NSeek := LxErr Else NSeek := 0;
End;
{$ENDIF}

{ lire au plus N octets a Off ; Got : octets lus (0 : fin du fichier) }
Function NRead(H, Off : LongInt; P : PBytes; N : LongInt; Var Got : LongInt) : LongInt;
Var R : LongInt;
Begin
  Got := 0;
  R := NSeek(H, Off, False);
  If R = 0 Then
  Begin
    {$IFDEF OS2PC}
    R := DosRead(H, LongInt(P), N, LongInt(@Got));
    {$ELSE}
    Got := fpRead(H, P^, N);
    If Got < 0 Then
    Begin
      Got := 0;
      R := LxErr;
    End;
    {$ENDIF}
  End;
  NRead := R;
End;

{ ecrire N octets a Off (App : a la fin) ; une ecriture incomplete
  (disque plein) rend une erreur }
Function NWrite(H, Off : LongInt; P : PBytes; N : LongInt; App : Boolean) : LongInt;
Var R, Got : LongInt;
Begin
  R := NSeek(H, Off, App);
  If (R = 0) And (N > 0) Then
  Begin
    Got := 0;
    {$IFDEF OS2PC}
    R := DosWrite(H, LongInt(P), N, LongInt(@Got));
    If (R = 0) And (Got <> N) Then R := 112;
    {$ELSE}
    Got := fpWrite(H, P^, N);
    If Got < 0 Then R := LxErr
    Else If Got <> N Then R := ESysENOSPC;
    {$ENDIF}
  End;
  NWrite := R;
End;

Function NFStat(H : LongInt; N : String; Var A : TSfAttr) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; R : LongInt;
Begin
  R := DosQueryFileInfo(H, 1, LongInt(@B), 24);
  If R = 0 Then OsAttr(@B, N, A);
  NFStat := R;
End;
{$ELSE}
Var St : Stat;
Begin
  If fpFStat(H, St) <> 0 Then
  Begin
    NFStat := LxErr;
    Exit;
  End;
  LxAttr(St, A);
  NFStat := 0;
End;
{$ENDIF}

Function NTrunc(H, Size : LongInt) : LongInt;
Begin
  {$IFDEF OS2PC}
  NTrunc := DosSetFileSize(H, Size);
  {$ELSE}
  If fpFTruncate(H, Size) <> 0 Then NTrunc := LxErr Else NTrunc := 0;
  {$ENDIF}
End;

{ date de modification (et du dernier acces) ; H : fichier ouvert ou -1 }
Function NSetTime(N : String; H, MT, AT : LongInt) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; R, H2, Dt, Tm : LongInt; A : TSfAttr;
Begin
  H2 := H;
  If H2 < 0 Then
  Begin
    R := NStat(N, A);
    If R <> 0 Then
    Begin
      NSetTime := R;
      Exit;
    End;
    { dossier : OS/2 ne garde pas sa date ici, rien a faire }
    If A.IsDir Then
    Begin
      NSetTime := 0;
      Exit;
    End;
    { ouvert en ecriture : le noyau ne change la date que par un
      fichier ouvert en ecriture ; lecture seule a defaut }
    R := NOpen(N, 1, 0, H2);
    If R <> 0 Then R := NOpen(N, 0, 0, H2);
    If R <> 0 Then
    Begin
      NSetTime := R;
      Exit;
    End;
  End;
  R := DosQueryFileInfo(H2, 1, LongInt(@B), 24);
  If R = 0 Then
  Begin
    UnixToDos(MT, Dt, Tm);
    S16(@B, 8, Dt); S16(@B, 10, Tm);
    UnixToDos(AT, Dt, Tm);
    S16(@B, 4, Dt); S16(@B, 6, Tm);
    R := DosSetFileInfo(H2, 1, LongInt(@B), 24);
  End;
  If H < 0 Then NClose(H2);
  NSetTime := R;
End;
{$ELSE}
Var U : TUtimBuf;
Begin
  If H = 0 Then H := 0;
  U.actime := AT; U.modtime := MT;
  If fpUtime(LxZ(N), @U) <> 0 Then NSetTime := LxErr Else NSetTime := 0;
End;
{$ENDIF}

{ droits : sous OS/2, seul l'attribut lecture seule (pas de droit
  d'ecriture pour le proprietaire) ; un dossier garde les siens }
Function NChmod(N : String; Perm : LongInt) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; R : LongInt;
Begin
  R := DosQueryPathInfo(Z(N), 1, LongInt(@B), 24);
  If (R = 0) And ((B[20] And $10) = 0) Then
  Begin
    If (Perm And $80) = 0 Then B[20] := B[20] Or 1 Else B[20] := B[20] And $FE;
    R := DosSetPathInfo(Z(N), 1, LongInt(@B), 24, 0);
  End;
  NChmod := R;
End;
{$ELSE}
Begin
  If fpChmod(LxPath(N), Perm And $FFF) <> 0 Then NChmod := LxErr Else NChmod := 0;
End;
{$ENDIF}

Function NMkDir(N : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  NMkDir := DosCreateDir(Z(N), 0);
  {$ELSE}
  If fpMkDir(LxPath(N), 493) <> 0 Then NMkDir := LxErr Else NMkDir := 0;
  {$ENDIF}
End;

Function NRmDir(N : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  NRmDir := DosDeleteDir(Z(N));
  {$ELSE}
  If fpRmDir(LxPath(N)) <> 0 Then NRmDir := LxErr Else NRmDir := 0;
  {$ENDIF}
End;

{ supprimer pour de bon (pas de corbeille DELDIR, comme rm) }
Function NRemove(N : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  NRemove := DosForceDelete(Z(N));
  {$ELSE}
  If fpUnlink(LxPath(N)) <> 0 Then NRemove := LxErr Else NRemove := 0;
  {$ENDIF}
End;

Function NRename(A, B : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  NRename := DosMove(Z(A), Z2(B));
  {$ELSE}
  If fpRename(LxPath(A), LxPath(B)) <> 0 Then NRename := LxErr Else NRename := 0;
  {$ENDIF}
End;

Function NFsync(H : LongInt) : LongInt;
Begin
  {$IFDEF OS2PC}
  NFsync := DosResetBuffer(H);
  {$ELSE}
  If fpFsync(H) <> 0 Then NFsync := LxErr Else NFsync := 0;
  {$ENDIF}
End;

{ espace de l'unite : taille d'un bloc, blocs, blocs libres }
Function NFree(N : String; Var Bs, Total, Free : LongInt) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..31] Of Byte; R : LongInt;
Begin
  Bs := 512; Total := 0; Free := 0;
  R := DosQueryFSInfo(Ord(UpCase(N[1])) - 64, 1, LongInt(@B), 18);
  If R = 0 Then
  Begin
    Bs := G32(@B, 4) * G16(@B, 16);
    Total := G32(@B, 8); Free := G32(@B, 12);
    If Bs <= 0 Then Bs := 512;
  End;
  NFree := R;
End;
{$ELSE}
Var F : TStatFs;
Begin
  Bs := 4096; Total := 0; Free := 0;
  If fpStatFS(LxZ(N), @F) <> 0 Then
  Begin
    NFree := LxErr;
    Exit;
  End;
  Bs := F.bsize;
  If F.blocks > $7FFFFFFF Then Total := $7FFFFFFF Else Total := F.blocks;
  If F.bavail > $7FFFFFFF Then Free := $7FFFFFFF Else Free := F.bavail;
  NFree := 0;
End;
{$ENDIF}

{ parcours d'un dossier : entree suivante (. et .. sautees) }
Function NDirOpen(Var Hd : TSfH) : LongInt;
{$IFDEF OS2PC}
Var N, R : LongInt; D : String;
Begin
  D := Hd.Path;
  If D[Length(D)] <> '\' Then D := D + '\';
  Hd.Fh := -1; N := 1;
  R := DosFindFirst(Z(D + '*'), LongInt(@Hd.Fh), $37, LongInt(@Hd.FB), 320, LongInt(@N), 1);
  { dossier vide : pas d'erreur }
  Hd.Open := (R = 0) And (N > 0);
  Hd.First := True;
  NDirOpen := 0;
End;
{$ELSE}
Begin
  Hd.D := fpOpenDir(LxPath(Hd.Path));
  Hd.Open := Hd.D <> Nil;
  If Hd.Open Then NDirOpen := 0 Else NDirOpen := LxErr;
End;
{$ENDIF}

Function NDirNext(Var Hd : TSfH; Var Nm : String; Var A : TSfAttr) : Boolean;
{$IFDEF OS2PC}
Var N, K : LongInt;
Begin
  NDirNext := False;
  While Hd.Open Do
  Begin
    If Not Hd.First Then
    Begin
      N := 1;
      If (DosFindNext(Hd.Fh, LongInt(@Hd.FB), 320, LongInt(@N)) <> 0) Or (N = 0) Then
      Begin
        Dummy := DosFindClose(Hd.Fh);
        Hd.Open := False;
        Exit;
      End;
    End;
    Hd.First := False;
    Nm := '';
    For K := 0 To Hd.FB[28] - 1 Do Nm := Nm + Chr(Hd.FB[29 + K]);
    If (Nm <> '.') And (Nm <> '..') And (Nm <> '') Then
    Begin
      OsAttr(@Hd.FB[4], Nm, A);
      NDirNext := True;
      Exit;
    End;
  End;
End;
{$ELSE}
Var E : PDirent; St : Stat; B : String;
Begin
  NDirNext := False;
  B := LxPath(Hd.Path);
  If (B <> '') And (B[Length(B)] <> '/') Then B := B + '/';
  While Hd.Open Do
  Begin
    E := fpReadDir(Hd.D^);
    If E = Nil Then
    Begin
      fpCloseDir(Hd.D^);
      Hd.Open := False;
      Exit;
    End;
    Nm := StrPas(@E^.d_name[0]);
    If (Nm <> '.') And (Nm <> '..') And (fpStat(B + Nm, St) = 0) Then
    Begin
      LxAttr(St, A);
      NDirNext := True;
      Exit;
    End;
  End;
End;
{$ENDIF}

Procedure NDirClose(Var Hd : TSfH);
Begin
  If Not Hd.Open Then Exit;
  {$IFDEF OS2PC}
  Dummy := DosFindClose(Hd.Fh);
  {$ELSE}
  fpCloseDir(Hd.D^);
  {$ENDIF}
  Hd.Open := False;
End;

{ code d'erreur du systeme -> code d'etat SFTP }
Function SfErr(E : LongInt) : LongInt;
Begin
  {$IFDEF OS2PC}
  Case E Of
    0 : SfErr := FxOk;
    2, 3, 15, 18, 110 : SfErr := FxNoFile;
    5, 19, 32, 33, 65, 108 : SfErr := FxPerm;
  Else
    SfErr := FxFail;
  End;
  {$ELSE}
  If E = 0 Then SfErr := FxOk
  Else If (E = ESysENOENT) Or (E = ESysENOTDIR) Then SfErr := FxNoFile
  Else If (E = ESysEACCES) Or (E = ESysEPERM) Or (E = ESysEROFS) Then SfErr := FxPerm
  Else SfErr := FxFail;
  {$ENDIF}
End;

{ --- lecture de la requete (InQ[SfP..SfE[) --- }

Function QU8 : LongInt;
Begin
  QU8 := 0;
  If SfP + 1 > SfE Then
  Begin
    SfBad := True;
    Exit;
  End;
  QU8 := InQ[SfP];
  Inc(SfP);
End;

Function QU32 : LongInt;
Begin
  QU32 := 0;
  If SfP + 4 > SfE Then
  Begin
    SfBad := True;
    Exit;
  End;
  QU32 := GB32(@InQ, SfP);
  SfP := SfP + 4;
End;

{ entier de 64 bits : au-dela de 2 Go, SfBig et $7FFFFFFF }
Function QU64 : LongInt;
Var Hi, Lo : LongInt;
Begin
  Hi := QU32; Lo := QU32;
  If (Hi <> 0) Or (Lo < 0) Then
  Begin
    SfBig := True;
    Lo := $7FFFFFFF;
  End;
  QU64 := Lo;
End;

Function QStr(Var O, N : LongInt) : Boolean;
Var L : LongInt;
Begin
  QStr := False;
  O := SfP; N := 0;
  L := QU32;
  If SfBad Then Exit;
  If (L < 0) Or (L > SfE - SfP) Then
  Begin
    SfBad := True;
    Exit;
  End;
  O := SfP; N := L;
  SfP := SfP + L;
  QStr := True;
End;

{ chaine courte ; plus de 255 octets : SfBig }
Function QStrS : String;
Var O, N, K : LongInt; S : String;
Begin
  S := '';
  If QStr(O, N) Then
  Begin
    If N > 255 Then
    Begin
      SfBig := True;
      N := 255;
    End;
    For K := 0 To N - 1 Do S := S + Chr(InQ[O + K]);
  End;
  QStrS := S;
End;

Procedure QAttr(Var F, Size, Perm, ATime, MTime : LongInt);
Var N, K, O, L : LongInt;
Begin
  F := QU32;
  If (F And 1) <> 0 Then Size := QU64;
  If (F And 2) <> 0 Then
  Begin
    Dummy := QU32; Dummy := QU32;
  End;
  If (F And 4) <> 0 Then Perm := QU32;
  If (F And 8) <> 0 Then
  Begin
    ATime := QU32; MTime := QU32;
  End;
  { attributs etendus (bit 31) : sautes }
  If F < 0 Then
  Begin
    N := QU32;
    K := 0;
    While (K < N) And Not SfBad Do
    Begin
      Dummy := Ord(QStr(O, L)); Dummy := Ord(QStr(O, L));
      Inc(K);
    End;
  End;
End;

{ --- ecriture de la reponse (SfOut) --- }

Procedure WB(V : LongInt);
Begin
  If SfOutLen >= SfOutCap Then Exit;
  SfOut[SfOutLen] := V And 255;
  Inc(SfOutLen);
End;

Procedure WU32(V : LongInt);
Begin
  If SfOutLen + 4 > SfOutCap Then Exit;
  SB32(@SfOut, SfOutLen, V);
  SfOutLen := SfOutLen + 4;
End;

Procedure WU64(V : LongInt);
Begin
  WU32(0); WU32(V);
End;

Procedure WStr(P : PBytes; N : LongInt);
Begin
  If SfOutLen + 4 + N > SfOutCap Then Exit;
  WU32(N);
  If N > 0 Then Move(P^[0], SfOut[SfOutLen], N);
  SfOutLen := SfOutLen + N;
End;

Procedure WStrS(S : String);
Begin
  WStr(@S[1], Length(S));
End;

Procedure WBegin(T : LongInt);
Begin
  SfMark := SfOutLen;
  WU32(0); WB(T);
End;

Procedure WEnd;
Begin
  SB32(@SfOut, SfMark, SfOutLen - SfMark - 4);
End;

Procedure WAttr(Var A : TSfAttr);
Begin
  WU32(15);                                   { taille, uid/gid, droits, dates }
  WU64(A.Size); WU32(0); WU32(0); WU32(A.Perm); WU32(A.ATime); WU32(A.MTime);
End;

{ STATUS : code, message (UTF-8), langue }
Procedure SfStatusM(Id, Code : LongInt; M : String);
Begin
  If M = '' Then
    Case Code Of
      FxOk : M := 'Succ'#195#168's';
      FxEof : M := 'Fin du fichier';
      FxNoFile : M := 'Fichier ou dossier introuvable';
      FxPerm : M := 'Permission refus'#195#169'e';
      FxBad : M := 'Message invalide';
      FxUnsup : M := 'Op'#195#169'ration non prise en charge';
    Else
      M := #195#137'chec';
    End;
  WBegin(101);
  WU32(Id); WU32(Code); WStrS(M); WStrS('fr');
  WEnd;
End;

Procedure SfStatus(Id, Code : LongInt);
Begin
  SfStatusM(Id, Code, '');
End;

{ date de ls -l : "Dec 31 14:32" (moins de six mois) ou "Dec 31  2025" }
Function LsDate(T, Now_ : LongInt) : String;
Const Mn : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
  'Nov', 'Dec');
Var Y, Mo, D, H, Mi, S, Wd : LongInt; R : String;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  R := Mn[Mo] + ' ';
  If D < 10 Then R := R + ' ';
  R := R + IStr(D) + ' ';
  If (Now_ - T < 15552000) And (T - Now_ < 86400) Then R := R + Pad2(H) + ':' + Pad2(Mi)
  Else R := R + ' ' + IStr(Y);
  LsDate := R;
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

{ ligne de ls -l d'une entree (nom deja en UTF-8) }
Function SfLong(Nm : String; Var A : TSfAttr) : String;
Const Rwx : String[9] = 'rwxrwxrwx';
Var S : String; K : LongInt;
Begin
  If A.IsDir Then S := 'd' Else S := '-';
  For K := 0 To 8 Do
    If (A.Perm And (1 Shl (8 - K))) <> 0 Then S := S + Rwx[K + 1] Else S := S + '-';
  S := S + '   1 ' + PadR(Copy(SessUser, 1, 8), 8) + ' os2      ' + PadL(IStr(A.Size), 8) + ' ' +
       LsDate(A.MTime, NowUnix) + ' ';
  SfLong := Copy(S + Nm, 1, 255);
End;

{ --- descripteurs --- }

Function SfNewH(Kind : LongInt) : LongInt;
Var K : LongInt;
Begin
  SfNewH := -1;
  For K := 0 To SfMaxH - 1 Do
    If SfH[K].Kind = 0 Then
    Begin
      Inc(SfGen);
      If SfGen > $7FFFFF Then SfGen := 1;
      FillChar(SfH[K], SizeOf(TSfH), 0);
      SfH[K].Kind := Kind; SfH[K].Gen := SfGen; SfH[K].Fh := -1;
      SfNewH := K;
      Exit;
    End;
End;

Procedure WHandle(Id, K : LongInt);
Var B : Array[0..3] Of Byte;
Begin
  SB32(@B, 0, (SfH[K].Gen Shl 8) Or K);
  WBegin(102);
  WU32(Id); WStr(@B, 4);
  WEnd;
End;

{ descripteur de la requete (-1 : inconnu) }
Function QHandle : LongInt;
Var O, N, V, K : LongInt;
Begin
  QHandle := -1;
  If Not QStr(O, N) Then Exit;
  If N <> 4 Then Exit;
  V := GB32(@InQ, O);
  K := V And 255;
  If (K < SfMaxH) And (SfH[K].Kind <> 0) And (SfH[K].Gen = (V Shr 8) And $FFFFFF) Then QHandle := K;
End;

Procedure SfCloseH(K : LongInt);
Begin
  Case SfH[K].Kind Of
    1 :
      Begin
        NClose(SfH[K].Fh);
        If SfH[K].Wrote Then
        Begin
          Inc(SfNWr); SfBWr := SfBWr + SfH[K].NBytes;
        End
        Else If SfH[K].Rd Then
        Begin
          Inc(SfNRd); SfBRd := SfBRd + SfH[K].NBytes;
        End;
      End;
    2 : NDirClose(SfH[K]);
  End;
  SfH[K].Kind := 0;
End;

{ chemin de la requete -> chemin d'OS/2 ; R : code d'etat (FxOk...) ;
  N = '' : la liste des unites (/) }
Function QPath(Var V, N : String) : LongInt;
Var S : String; R : LongInt;
Begin
  S := QStrS;
  V := '/'; N := '';
  If SfBad Then
  Begin
    QPath := FxBad;
    Exit;
  End;
  If SfBig Then
  Begin
    QPath := FxFail;
    Exit;
  End;
  R := SfNorm(SfHome, NIn(S), V);
  If R = FxOk Then N := SfNative(V);
  QPath := R;
End;

{ --- requetes --- }

Procedure SfInit;
Begin
  SfVer := QU32;
  WBegin(2);
  WU32(3);
  WStrS('posix-rename@openssh.com'); WStrS('1');
  WStrS('statvfs@openssh.com'); WStrS('2');
  WStrS('fsync@openssh.com'); WStrS('1');
  WStrS('limits@openssh.com'); WStrS('1');
  WEnd;
End;

Procedure SfOpen(Id : LongInt);
Var V, N : String; Pf, F, Sz, Pm, At, Mt, R, Acc, Disp, K, H : LongInt; A : TSfAttr; Ex, Wr : Boolean;
Begin
  R := QPath(V, N);
  Pf := QU32;
  QAttr(F, Sz, Pm, At, Mt);
  If SfBad Then R := FxBad;
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  If N = '' Then
  Begin
    SfStatusM(Id, FxFail, 'Liste des unit'#195#169's : pas un fichier');
    Exit;
  End;
  Wr := (Pf And $3E) <> 0;
  If SfGuarded(N) Or (Wr And CfgSftpRO) Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  Ex := NStat(N, A) = 0;
  If Ex And A.IsDir Then
  Begin
    SfStatusM(Id, FxFail, 'C''est un dossier');
    Exit;
  End;
  If ((Pf And 1) <> 0) And Wr Then Acc := 2
  Else If Wr Then Acc := 1
  Else Acc := 0;
  If (Pf And 8) <> 0 Then
  Begin
    If (Pf And $20) <> 0 Then
    Begin
      If Ex Then
      Begin
        SfStatusM(Id, FxFail, 'Le fichier existe d'#195#169'j'#195#160);
        Exit;
      End;
      Disp := 4;
    End
    Else If (Pf And $10) <> 0 Then Disp := 2
    Else Disp := 1;
  End
  Else
  Begin
    If Not Ex Then
    Begin
      SfStatus(Id, FxNoFile);
      Exit;
    End;
    If (Pf And $10) <> 0 Then Disp := 3 Else Disp := 0;
  End;
  K := SfNewH(1);
  If K < 0 Then
  Begin
    SfStatusM(Id, FxFail, 'Trop de fichiers ouverts');
    Exit;
  End;
  R := NOpen(N, Acc, Disp, H);
  If R <> 0 Then
  Begin
    SfH[K].Kind := 0;
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  SfH[K].Fh := H; SfH[K].Path := N;
  SfH[K].Wr := Acc <> 0; SfH[K].App := (Pf And 4) <> 0;
  { troncature ou creation : le fichier compte comme ecrit }
  If (Disp >= 2) Or ((Disp = 1) And Not Ex) Then SfH[K].Wrote := True;
  WHandle(Id, K);
End;

Procedure SfReadReq(Id : LongInt);
Var K, Off, Len, R, Got, M : LongInt;
Begin
  K := QHandle;
  Off := QU64; Len := QU32;
  If SfBad Then
  Begin
    SfStatus(Id, FxBad);
    Exit;
  End;
  If (K < 0) Or (SfH[K].Kind <> 1) Then
  Begin
    SfStatusM(Id, FxFail, 'Descripteur invalide');
    Exit;
  End;
  If SfBig Then
  Begin
    SfStatus(Id, FxEof);
    Exit;
  End;
  If (Len < 0) Or (Len > SfMaxLen) Then Len := SfMaxLen;
  { DATA : l'en-tete, puis les octets lus directement dans SfOut }
  M := SfOutLen;
  WBegin(103);
  WU32(Id); WU32(0);
  Got := 0;
  R := NRead(SfH[K].Fh, Off, @SfOut[SfOutLen], Len, Got);
  If (R <> 0) Or (Got <= 0) Then
  Begin
    SfOutLen := M;
    If R <> 0 Then SfStatus(Id, SfErr(R)) Else SfStatus(Id, FxEof);
    Exit;
  End;
  SB32(@SfOut, SfOutLen - 4, Got);
  SfOutLen := SfOutLen + Got;
  WEnd;
  SfH[K].Rd := True;
  SfH[K].NBytes := SfH[K].NBytes + Got;
End;

Procedure SfWriteReq(Id : LongInt);
Var K, Off, O, N, R : LongInt;
Begin
  K := QHandle;
  Off := QU64;
  Dummy := Ord(QStr(O, N));
  If SfBad Then
  Begin
    SfStatus(Id, FxBad);
    Exit;
  End;
  If (K < 0) Or (SfH[K].Kind <> 1) Then
  Begin
    SfStatusM(Id, FxFail, 'Descripteur invalide');
    Exit;
  End;
  If CfgSftpRO Or Not SfH[K].Wr Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  If SfBig Then
  Begin
    SfStatusM(Id, FxFail, 'Fichier de plus de 2 Go');
    Exit;
  End;
  R := NWrite(SfH[K].Fh, Off, @InQ[O], N, SfH[K].App);
  If R <> 0 Then
  Begin
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  SfH[K].Wrote := True;
  SfH[K].NBytes := SfH[K].NBytes + N;
  SfStatus(Id, FxOk);
End;

Procedure SfAttrsOf(Id : LongInt; ByHandle : Boolean);
Var V, N : String; K, R : LongInt; A : TSfAttr;
Begin
  If ByHandle Then
  Begin
    K := QHandle;
    If SfBad Then
    Begin
      SfStatus(Id, FxBad);
      Exit;
    End;
    If K < 0 Then
    Begin
      SfStatusM(Id, FxFail, 'Descripteur invalide');
      Exit;
    End;
    N := SfH[K].Path;
    If SfH[K].Kind = 1 Then R := NFStat(SfH[K].Fh, N, A)
    Else If SfH[K].Kind = 2 Then R := NStat(N, A)
    Else
    Begin
      N := ''; R := 0;
    End;
  End
  Else
  Begin
    R := QPath(V, N);
    If R <> FxOk Then
    Begin
      SfStatus(Id, R);
      Exit;
    End;
    If N = '' Then R := 0
    Else If SfGuarded(N) Then
    Begin
      SfStatus(Id, FxPerm);
      Exit;
    End
    Else R := NStat(N, A);
  End;
  If N = '' Then
  Begin
    { / : la liste des unites }
    A.IsDir := True; A.Size := 0; A.Perm := $416D; A.MTime := NowUnix; A.ATime := A.MTime;
  End;
  If R <> 0 Then
  Begin
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  WBegin(105);
  WU32(Id); WAttr(A);
  WEnd;
End;

Procedure SfSetStat(Id : LongInt; ByHandle : Boolean);
Var V, N : String; K, R, F, Sz, Pm, At, Mt, H : LongInt; A : TSfAttr;
Begin
  K := -1;
  If ByHandle Then K := QHandle Else R := QPath(V, N);
  F := 0; Sz := 0; Pm := 0; At := 0; Mt := 0;
  QAttr(F, Sz, Pm, At, Mt);
  If SfBad Then
  Begin
    SfStatus(Id, FxBad);
    Exit;
  End;
  If SfBig Then
  Begin
    SfStatusM(Id, FxFail, 'Fichier de plus de 2 Go');
    Exit;
  End;
  If ByHandle Then
  Begin
    If (K < 0) Or (SfH[K].Kind = 3) Then
    Begin
      SfStatusM(Id, FxFail, 'Descripteur invalide');
      Exit;
    End;
    N := SfH[K].Path; R := FxOk;
  End;
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  If (N = '') Or SfGuarded(N) Or CfgSftpRO Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  R := NStat(N, A);
  { taille }
  If (R = 0) And ((F And 1) <> 0) Then
  Begin
    If A.IsDir Then R := -1
    Else If (K >= 0) And SfH[K].Wr Then R := NTrunc(SfH[K].Fh, Sz)
    Else
    Begin
      R := NOpen(N, 1, 0, H);
      If R = 0 Then
      Begin
        R := NTrunc(H, Sz);
        NClose(H);
      End;
    End;
  End;
  { droits (OS/2 : lecture seule) }
  If (R = 0) And ((F And 4) <> 0) Then R := NChmod(N, Pm);
  { dates }
  If (R = 0) And ((F And 8) <> 0) Then
  Begin
    If (K >= 0) And (SfH[K].Kind = 1) Then R := NSetTime(N, SfH[K].Fh, Mt, At)
    Else R := NSetTime(N, -1, Mt, At);
  End;
  If R = -1 Then SfStatusM(Id, FxFail, 'C''est un dossier') Else SfStatus(Id, SfErr(R));
End;

Procedure SfOpenDir(Id : LongInt);
Var V, N : String; R, K : LongInt; A : TSfAttr;
Begin
  R := QPath(V, N);
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  If N = '' Then
  Begin
    K := SfNewH(3);
    If K < 0 Then
    Begin
      SfStatusM(Id, FxFail, 'Trop de fichiers ouverts');
      Exit;
    End;
    WHandle(Id, K);
    Exit;
  End;
  If SfGuarded(N) Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  R := NStat(N, A);
  If R <> 0 Then
  Begin
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  If Not A.IsDir Then
  Begin
    SfStatusM(Id, FxFail, 'Ce n''est pas un dossier');
    Exit;
  End;
  K := SfNewH(2);
  If K < 0 Then
  Begin
    SfStatusM(Id, FxFail, 'Trop de fichiers ouverts');
    Exit;
  End;
  SfH[K].Path := N;
  R := NDirOpen(SfH[K]);
  If R <> 0 Then
  Begin
    SfH[K].Kind := 0;
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  WHandle(Id, K);
End;

Procedure SfReadDir(Id : LongInt);
Var K, Cnt, M, CntPos, L, Dm : LongInt; Nm, U, Ln : String; A : TSfAttr; Got : Boolean;
Begin
  K := QHandle;
  If SfBad Then
  Begin
    SfStatus(Id, FxBad);
    Exit;
  End;
  If (K < 0) Or (SfH[K].Kind < 2) Then
  Begin
    SfStatusM(Id, FxFail, 'Descripteur invalide');
    Exit;
  End;
  M := SfOutLen;
  WBegin(104);
  WU32(Id);
  CntPos := SfOutLen;
  WU32(0);
  Cnt := 0;
  Repeat
    Got := False;
    If SfH[K].Pend Then
    Begin
      Nm := SfH[K].PendNm; A := SfH[K].PendA;
      SfH[K].Pend := False;
      Got := True;
    End
    Else If SfH[K].Kind = 3 Then
    Begin
      { / : une entree par unite (sauf A: et B:, les disquettes) }
      Dm := NDrives;
      While (Not Got) And (SfH[K].Drv < 26) Do
      Begin
        If (SfH[K].Drv >= 2) And (((Dm Shr SfH[K].Drv) And 1) <> 0) Then
        Begin
          Nm := Chr(65 + SfH[K].Drv);
          A.IsDir := True; A.Size := 0; A.Perm := $41ED; A.MTime := NowUnix; A.ATime := A.MTime;
          Got := True;
        End;
        Inc(SfH[K].Drv);
      End;
    End
    Else Got := NDirNext(SfH[K], Nm, A);
    If Not Got Then Break;
    U := NOut(Nm);
    Ln := SfLong(U, A);
    L := 4 + Length(U) + 4 + Length(Ln) + 32;
    If (SfOutLen + L - M > SfDirMax) Or (Cnt >= 200) Then
    Begin
      SfH[K].Pend := True; SfH[K].PendNm := Nm; SfH[K].PendA := A;
      Break;
    End;
    WStrS(U); WStrS(Ln); WAttr(A);
    Inc(Cnt);
  Until False;
  If Cnt = 0 Then
  Begin
    SfOutLen := M;
    SfStatus(Id, FxEof);
    Exit;
  End;
  SB32(@SfOut, CntPos, Cnt);
  WEnd;
End;

{ REMOVE (Kind 13), RMDIR (15) }
Procedure SfRemove(Id : LongInt; IsDir : Boolean);
Var V, N : String; R : LongInt; A : TSfAttr;
Begin
  R := QPath(V, N);
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  If (N = '') Or (Length(N) <= 3) Or SfGuarded(N) Or SfGuardDir(N) Or CfgSftpRO Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  R := NStat(N, A);
  If R <> 0 Then
  Begin
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  If A.IsDir <> IsDir Then
  Begin
    If IsDir Then SfStatusM(Id, FxFail, 'Ce n''est pas un dossier')
    Else SfStatusM(Id, FxFail, 'C''est un dossier');
    Exit;
  End;
  If IsDir Then R := NRmDir(N) Else R := NRemove(N);
  If (R <> 0) And IsDir And (SfErr(R) = FxFail) Then SfStatusM(Id, FxFail, 'Dossier non vide ou occup'#195#169)
  Else SfStatus(Id, SfErr(R));
End;

Procedure SfMkDir(Id : LongInt);
Var V, N : String; R, F, Sz, Pm, At, Mt : LongInt; A : TSfAttr;
Begin
  R := QPath(V, N);
  QAttr(F, Sz, Pm, At, Mt);
  If SfBad Then R := FxBad;
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  If (N = '') Or (Length(N) <= 3) Or SfGuarded(N) Or CfgSftpRO Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  If NStat(N, A) = 0 Then
  Begin
    SfStatusM(Id, FxFail, 'Existe d'#195#169'j'#195#160);
    Exit;
  End;
  SfStatus(Id, SfErr(NMkDir(N)));
End;

Procedure SfRealPath(Id : LongInt);
Var V, N : String; R : LongInt;
Begin
  R := QPath(V, N);
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  WBegin(104);
  WU32(Id); WU32(1);
  WStrS(NOut(V)); WStrS(NOut(V)); WU32(0);
  WEnd;
End;

{ RENAME (Posix : posix-rename@openssh.com, remplace la cible) }
Procedure SfRename(Id : LongInt; Posix : Boolean);
Var V1, N1, V2, N2 : String; R, R2 : LongInt; A, B : TSfAttr;
Begin
  R := QPath(V1, N1);
  R2 := QPath(V2, N2);
  If R = FxOk Then R := R2;
  If R <> FxOk Then
  Begin
    SfStatus(Id, R);
    Exit;
  End;
  If (N1 = '') Or (N2 = '') Or (Length(N1) <= 3) Or (Length(N2) <= 3) Or SfGuarded(N1) Or SfGuarded(N2) Or
     SfGuardDir(N1) Or CfgSftpRO Then
  Begin
    SfStatus(Id, FxPerm);
    Exit;
  End;
  R := NStat(N1, A);
  If R <> 0 Then
  Begin
    SfStatus(Id, SfErr(R));
    Exit;
  End;
  If NStat(N2, B) = 0 Then
  Begin
    If UpStr(N1) = UpStr(N2) Then
    Else If (Not Posix) Or B.IsDir Then
    Begin
      SfStatusM(Id, FxFail, 'La cible existe d'#195#169'j'#195#160);
      Exit;
    End
    Else
    Begin
      R := NRemove(N2);
      If R <> 0 Then
      Begin
        SfStatus(Id, SfErr(R));
        Exit;
      End;
    End;
  End;
  SfStatus(Id, SfErr(NRename(N1, N2)));
End;

Procedure SfExtended(Id : LongInt);
Var Nm, V, N : String; K, R, Bs, Tot, Fr : LongInt;
Begin
  Nm := QStrS;
  If SfBad Then
  Begin
    SfStatus(Id, FxBad);
    Exit;
  End;
  If Nm = 'posix-rename@openssh.com' Then SfRename(Id, True)
  Else If Nm = 'limits@openssh.com' Then
  Begin
    WBegin(201);
    WU32(Id); WU64(SfMaxPkt); WU64(SfMaxLen); WU64(SfMaxLen); WU64(SfMaxH);
    WEnd;
  End
  Else If Nm = 'fsync@openssh.com' Then
  Begin
    K := QHandle;
    If (K < 0) Or (SfH[K].Kind <> 1) Then SfStatusM(Id, FxFail, 'Descripteur invalide')
    Else SfStatus(Id, SfErr(NFsync(SfH[K].Fh)));
  End
  Else If Nm = 'statvfs@openssh.com' Then
  Begin
    R := QPath(V, N);
    If (R = FxOk) And (N = '') Then N := SfNative(SfHome);
    If (R = FxOk) And (N = '') Then N := 'C:\';
    If R = FxOk Then R := SfErr(NFree(N, Bs, Tot, Fr));
    If R <> FxOk Then
    Begin
      SfStatus(Id, R);
      Exit;
    End;
    WBegin(201);
    WU32(Id);
    WU64(Bs); WU64(Bs); WU64(Tot); WU64(Fr); WU64(Fr);
    WU64(0); WU64(0); WU64(0);
    WU64(Ord(UpCase(N[1])));
    If CfgSftpRO Then WU64(1) Else WU64(0);
    WU64(255);
    WEnd;
  End
  Else SfStatus(Id, FxUnsup);              { hardlink@openssh.com... }
End;

{ une requete complete : InQ[SfIn..SfIn + 4 + longueur[ }
Procedure SfOne;
Var L, T, Id, K : LongInt;
Begin
  L := GB32(@InQ, SfIn);
  SfP := SfIn + 4; SfE := SfIn + 4 + L;
  SfBad := False; SfBig := False;
  T := QU8;
  Inc(SfNReq);
  If T = 1 Then SfInit
  Else
  Begin
    Id := QU32;
    If SfBad Then SfStatus(0, FxBad)
    Else
      Case T Of
        3 : SfOpen(Id);
        4 :
          Begin
            K := QHandle;
            If K < 0 Then SfStatusM(Id, FxFail, 'Descripteur invalide')
            Else
            Begin
              SfCloseH(K);
              SfStatus(Id, FxOk);
            End;
          End;
        5 : SfReadReq(Id);
        6 : SfWriteReq(Id);
        7, 17 : SfAttrsOf(Id, False);
        8 : SfAttrsOf(Id, True);
        9 : SfSetStat(Id, False);
        10 : SfSetStat(Id, True);
        11 : SfOpenDir(Id);
        12 : SfReadDir(Id);
        13 : SfRemove(Id, False);
        14 : SfMkDir(Id);
        15 : SfRemove(Id, True);
        16 : SfRealPath(Id);
        18 : SfRename(Id, False);
        200 : SfExtended(Id);
      Else
        SfStatus(Id, FxUnsup);             { READLINK (19), SYMLINK (20)... }
      End;
  End;
  SfIn := SfIn + 4 + L;
  LocUsed := LocUsed + 4 + L;
End;

{ une requete complete attend-elle, et sa reponse a-t-elle la place ? }
Function SfReady : Boolean;
Var L : LongInt;
Begin
  SfReady := False;
  If InLen - SfIn < 4 Then Exit;
  L := GB32(@InQ, SfIn);
  If (L < 1) Or (L > SfMaxPkt) Then
  Begin
    SfDead := True;
    Exit;
  End;
  If InLen - SfIn < 4 + L Then Exit;
  If SfOutLen + SfRoom > SfOutCap Then Exit;
  SfReady := True;
End;

Function SfWork : Boolean;
Begin
  SfWork := SftpOn And (((SfOutLen > SfOutPos) And (RemWin > 0)) Or SfReady);
End;

{ debut de la session SFTP (requete subsystem "sftp" acceptee) }
Function SftpStart : Boolean;
Var V, N : String; A : TSfAttr; Ok : Boolean;
Begin
  SftpOn := True; SfDead := False;
  SfIn := 0; SfOutLen := 0; SfOutPos := 0; SfVer := 0;
  SfNRd := 0; SfNWr := 0; SfBRd := 0; SfBWr := 0; SfNReq := 0;
  FillChar(SfH, SizeOf(SfH), 0);
  { dossier de depart : SftpHome=, sinon la racine du disque d'OS/2 }
  Ok := False;
  If CfgSftpHome <> '' Then
    If SfNorm('/', NIn(CfgSftpHome), V) = FxOk Then
    Begin
      N := SfNative(V);
      Ok := (N <> '') And (NStat(N, A) = 0) And A.IsDir;
    End;
  If Not Ok Then
  Begin
    {$IFDEF OS2PC}
    V := '/' + Copy(ShellDrive, 1, 1);
    {$ELSE}
    V := '/C';
    {$ENDIF}
  End;
  SfHome := V;
  SessProg := 'SFTP v3';
  PtyCode := 0;
  If CfgSftpRO Then
    LogMsg('Session SFTP de ' + SessUser + ' ouverte (lecture seule, d'#130'part : ' + Clean(SfNative(V)) + ').')
  Else LogMsg('Session SFTP de ' + SessUser + ' ouverte (d'#130'part : ' + Clean(SfNative(V)) + ').');
  SftpStart := True;
End;

{ fin de la session SFTP : descripteurs fermes, bilan au journal }
Procedure SftpStop;
Var K : LongInt;
Begin
  If Not SftpOn Then Exit;
  For K := 0 To SfMaxH - 1 Do
    If SfH[K].Kind <> 0 Then SfCloseH(K);
  SftpOn := False;
  LogMsg('Fin de la session SFTP de ' + SessUser + ' : ' + IStr(SfNRd) + ' fichier(s) lu(s) (' + IStr(SfBRd) +
         ' octets), ' + IStr(SfNWr) + ' '#130'crit(s) (' + IStr(SfBWr) + ' octets), ' + IStr(SfNReq) + ' requ'#136'tes.');
  SfOutLen := 0; SfOutPos := 0; SfIn := 0;
End;

Procedure OpenFail(Peer, Code : LongInt; Msg : String);
Begin
  OInit(92);
  OU32(Peer); OU32(Code);
  OStrS(Msg); OStrS('');
  Dummy := Ord(OSend);
End;

Procedure OnChannelOpen;
Var Typ : String; Snd, Win, Mx : LongInt;
Begin
  Typ := GS; Snd := GU32; Win := GU32; Mx := GU32;
  If PBad Then
  Begin
    SshDisconnect(2, 'Paquet invalide');
    Exit;
  End;
  If Typ <> 'session' Then
  Begin
    LogMsg('Canal ' + Clean(Typ) + ' refus'#130' (' + SessUser + ').');
    OpenFail(Snd, 1, 'Canal refuse par le serveur');
    Exit;
  End;
  If ChOpen Then
  Begin
    OpenFail(Snd, 4, 'Une seule session par connexion');
    Exit;
  End;
  ChOpen := True; ChWas := True; ChEofIn := False; ChCloseOut := False;
  ChPeer := Snd;
  If Win < 0 Then Win := $7FFFFFFF;
  RemWin := Win;
  If (Mx <= 0) Or (Mx > SizeOf(OutB)) Then Mx := SizeOf(OutB);
  RemMax := Mx;
  LocWin := LocWinSz; LocUsed := 0; InLen := 0;
  PtyOn := False; PtyReq := False; EofSent := False;
  OInit(91);
  OU32(Snd); OU32(0); OU32(LocWinSz); OU32(16384);
  Dummy := Ord(OSend);
End;

{ programme de la session : le champ "Programme libre" (Parametres,
  Shell= de SSHSRV.CFG) l'emporte s'il est rempli ; sinon
  l'interpreteur choisi (Options -> Interpreteur de commandes, ShTab) }
{ taille annoncee par le client (lignes ou colonnes), 0 a 1000 }
Function TermSz(N : LongInt) : LongInt;
Begin
  If (N < 0) Or (N > 1000) Then N := 0;
  TermSz := N;
End;

Function StartProg(Cmd : String) : Boolean;
Var L, Sh, F : String; I : LongInt;
Begin
  StartProg := False;
  If PtyOn Then Exit;
  Sh := CfgShell;
  I := CfgShIx;
  If (I < 0) Or (I >= NShells) Then I := 0;
  {$IFDEF OS2PC}
  If Cmd = '' Then
  Begin
    If Sh <> '' Then L := Sh Else L := ShellLine(I);
  End
  Else
  Begin
    If Length(Cmd) > 230 Then Exit;
    If Sh <> '' Then L := Sh + ' /C ' + Cmd
    Else If (ShTab[I].ExecF <> '') And ((Pos('"', Cmd) > 0) Or (Length(Cmd) > 200)) Then
    Begin
      { commande ecrite dans un fichier (guillemets, ligne trop longue) }
      F := DataDir + '\' + ShTab[I].ExecN;
      L := Cmd + Crlf;
      If Not WriteFileBuf(F, @L[1], Length(L)) Then Exit;
      L := ShTab[I].Exe + ' ' + ShellSubst(ShTab[I].ExecF, F);
    End
    Else L := ShTab[I].Exe + ' ' + ShellSubst(ShTab[I].Exec, Cmd);
  End;
  { taille de la fenetre du client (pty-req) pour l'ecran de la session :
    les programmes plein ecran (BP, TURBO, EDIT...) l'occupent toute
    (KrnSesCtl 33, demande 258) }
  If PtyReq Then Dummy := KSesCtl(33, -1, (TermSz(TermRows) Shl 16) Or TermSz(TermCols));
  {$ELSE}
  L := Cmd;
  {$ENDIF}
  PtyOn := PtyStart(L, 'SSH ' + SessUser + ' (' + IpStr(SessIp) + ')');
  If Cmd = '' Then
  Begin
    {$IFNDEF OS2PC}
    If Sh = '' Then Sh := '/bin/sh';
    {$ENDIF}
    If Sh = '' Then SessProg := ShTab[I].Exe Else SessProg := Sh;
  End
  Else SessProg := Clean(Cmd);
  If PtyOn Then
  Begin
    If Cmd = '' Then LogMsg('Session de ' + SessUser + ' : ' + SessProg + '.')
    Else LogMsg('Commande de ' + SessUser + ' (' + Copy(L, 1, Pos(' ', L + ' ') - 1) + ') : ' + SessProg);
  End
  Else If Cmd = '' Then LogMsg('Impossible de lancer ' + SessProg + ' pour ' + SessUser + '.')
  Else LogMsg('Impossible de lancer ' + Copy(L, 1, Pos(' ', L + ' ') - 1) + ' pour ' + SessUser + '.');
  StartProg := PtyOn;
End;

Procedure OnChannelReq;
Var Rc, WantR : LongInt; Typ, Cmd : String; Ok : Boolean;
Begin
  Rc := GU32; Typ := GS; WantR := GB;
  If PBad Then
  Begin
    SshDisconnect(2, 'Paquet invalide');
    Exit;
  End;
  If (Not ChOpen) Or (Rc <> 0) Then Exit;
  Ok := False;
  If Typ = 'pty-req' Then
  Begin
    Cmd := GS;
    TermCols := GU32; TermRows := GU32;
    PtyReq := True;
    Ok := Not PtyOn;
  End
  Else If Typ = 'shell' Then Ok := StartProg('')
  Else If Typ = 'exec' Then
  Begin
    Cmd := GS;
    If (Not GLong) And (Not PBad) And (Cmd <> '') Then Ok := StartProg(Cmd);
  End
  Else If Typ = 'window-change' Then
  Begin
    TermCols := GU32; TermRows := GU32;
    {$IFDEF OS2PC}
    { nouvelle taille de la fenetre du client : ecran de la session (des
      la fin du programme plein ecran en cours ; demande 258) }
    If PtyOn And (PtyH >= 0) Then Dummy := KSesCtl(33, PtyH, (TermSz(TermRows) Shl 16) Or TermSz(TermCols));
    {$ENDIF}
    Ok := True;
  End
  Else If Typ = 'subsystem' Then
  Begin
    { sous-systeme : seul sftp est pris en charge (demande 393) }
    Cmd := GS;
    If PBad Or GLong Then
    Else If (Cmd = 'sftp') And CfgSftp And (Not PtyOn) And (Not SftpOn) Then Ok := SftpStart
    Else If Cmd = 'sftp' Then LogMsg('Sous-syst'#138'me sftp refus'#130' (' + SessUser + ', SFTP d'#130'sactiv'#130').')
    Else LogMsg('Sous-syst'#138'me ' + Clean(Cmd) + ' refus'#130' (' + SessUser + ').');
  End;
  { env, x11-req, auth-agent-req, signal... : refuses }
  If WantR <> 0 Then
  Begin
    If Ok Then OInit(99) Else OInit(100);
    OU32(ChPeer);
    Dummy := Ord(OSend);
  End;
  { SFTP : fenetre agrandie a SfWinSz (un WRITE de 32 Ko et plusieurs
    requetes en vol) }
  If Ok And SftpOn And (Typ = 'subsystem') Then
  Begin
    OInit(93);
    OU32(ChPeer); OU32(SfWinSz - LocWinSz);
    Dummy := Ord(OSend);
    LocWin := LocWin + SfWinSz - LocWinSz;
  End;
End;

Procedure ChanEnd(SendStatus : Boolean);
Begin
  If ChCloseOut Then Exit;
  If SendStatus Then
  Begin
    OInit(98);
    OU32(ChPeer); OStrS('exit-status'); OB(0); OU32(PtyCode);
    Dummy := Ord(OSend);
    OInit(96);
    OU32(ChPeer);
    Dummy := Ord(OSend);
  End;
  OInit(97);
  OU32(ChPeer);
  Dummy := Ord(OSend);
  ChCloseOut := True;
End;

Procedure OnChannelData;
Var Rc, O, N : LongInt;
Begin
  Rc := GU32;
  If Not GStr(O, N) Then
  Begin
    SshDisconnect(2, 'Paquet invalide');
    Exit;
  End;
  If (Not ChOpen) Or (Rc <> 0) Or ChEofIn Or ChCloseOut Then Exit;
  LocWin := LocWin - N;
  SessIn := SessIn + N;
  { au-dela de la fenetre accordee : excedent perdu }
  If N > SizeOf(InQ) - InLen Then N := SizeOf(InQ) - InLen;
  If N > 0 Then Move(Pk[O], InQ[InLen], N);
  InLen := InLen + N;
End;

Procedure OnChannelClose;
Begin
  If Not ChOpen Then Exit;
  If SftpOn Then SftpStop;
  If PtyOn Then
  Begin
    PtyStop;
    PtyOn := False;
  End;
  ChanEnd(False);
  ChOpen := False;
  ClosedT := PTicks;
  InLen := 0;
End;

Procedure Dispatch;
Var T, Rc, N : LongInt;
Begin
  T := Pk[0];
  Rp := 1; PBad := False; GLong := False;
  Case T Of
    1 :
      Begin
        Quit := True;
        If SessWhy = '' Then SessWhy := 'd'#130'connexion par le client';
      End;
    2, 3, 4 : ;
    20 : If Not DoKex Then Quit := True;
    5 : OnService;
    50 : If Not Authed Then OnAuthReq;
    61 : If Not Authed Then OnInfoResp;
    80..100 :
      If Not Authed Then SshDisconnect(2, 'Authentification requise')
      Else
        Case T Of
          80 :
            Begin
              Dummy := Ord(GStr(Rc, N));
              If GB <> 0 Then
              Begin
                OInit(82);
                Dummy := Ord(OSend);
              End;
            End;
          90 : OnChannelOpen;
          93 :
            Begin
              Rc := GU32; N := GU32;
              If ChOpen And (Rc = 0) And Not PBad Then
                If (N < 0) Or (RemWin > $7FFFFFFF - N) Then RemWin := $7FFFFFFF Else RemWin := RemWin + N;
            End;
          94 : OnChannelData;
          96 : If GU32 = 0 Then ChEofIn := True;
          97 : If GU32 = 0 Then OnChannelClose;
          98 : OnChannelReq;
        End;
  Else
    Begin
      OInit(3);
      OU32(RdSeq - 1);
      Dummy := Ord(OSend);
    End;
  End;
  { effacer les mots de passe recus }
  If (T = 50) Or (T = 61) Then FillChar(Pk, PkLen, 0);
End;

{ SFTP : requetes completes traitees, reponses envoyees dans la fenetre
  du client (plusieurs paquets par tour) }
Procedure SftpPump;
Var N, Rounds : LongInt; Did : Boolean;
Begin
  Rounds := 0;
  Repeat
    Did := False;
    { reponses deja envoyees : place reprise au debut de SfOut }
    If SfOutPos > 0 Then
    Begin
      If SfOutLen > SfOutPos Then Move(SfOut[SfOutPos], SfOut[0], SfOutLen - SfOutPos);
      SfOutLen := SfOutLen - SfOutPos;
      SfOutPos := 0;
    End;
    While (Not SfDead) And SfReady Do
    Begin
      SfOne;
      Did := True;
      LastAct := PTicks;
    End;
    If LocUsed >= SfWinSz Div 4 Then
    Begin
      OInit(93);
      OU32(ChPeer); OU32(LocUsed);
      Dummy := Ord(OSend);
      LocWin := LocWin + LocUsed;
      LocUsed := 0;
    End;
    N := MinI(RemWin, RemMax);
    N := MinI(N, 16384);
    N := MinI(N, SfOutLen - SfOutPos);
    If N > 0 Then
    Begin
      OInit(94);
      OU32(ChPeer);
      OStr(@SfOut[SfOutPos], N);
      Dummy := Ord(OSend);
      RemWin := RemWin - N;
      SfOutPos := SfOutPos + N;
      SessOut := SessOut + N;
      LastAct := PTicks;
      Did := True;
    End;
    Inc(Rounds);
  Until (Not Did) Or (Rounds >= 8) Or TFail;
  { requetes traitees : le reste de InQ ramene au debut }
  If SfIn > 0 Then
  Begin
    If InLen > SfIn Then Move(InQ[SfIn], InQ[0], InLen - SfIn);
    InLen := InLen - SfIn;
    SfIn := 0;
  End;
  If SfDead Then
  Begin
    LogMsg('Session SFTP de ' + SessUser + ' : paquet invalide ou trop long (128 Ko au plus), canal ferm'#130'.');
    SftpStop;
    ChanEnd(True);
    Exit;
  End;
  { fin des entrees du client et tout est repondu : fin du canal }
  If ChEofIn And (SfOutLen <= SfOutPos) And Not SfReady Then
  Begin
    SftpStop;
    ChanEnd(True);
  End;
End;

{ entrees vers le programme, sorties vers le client }
Procedure Pump;
Var K, N : LongInt;
Begin
  If (Not ChOpen) Or ChCloseOut Then Exit;
  If SftpOn Then
  Begin
    SftpPump;
    Exit;
  End;
  If Not PtyOn Then Exit;
  If ChEofIn And (InLen = 0) And Not EofSent Then
  Begin
    PtyEof;
    EofSent := True;
  End;
  If InLen > 0 Then
  Begin
    K := PtyWrite(@InQ, InLen);
    If K > 0 Then
    Begin
      If K < InLen Then Move(InQ[K], InQ[0], InLen - K);
      InLen := InLen - K;
      LocUsed := LocUsed + K;
      LastAct := PTicks;
    End;
  End;
  If LocUsed >= LocWinSz Div 4 Then
  Begin
    OInit(93);
    OU32(ChPeer); OU32(LocUsed);
    Dummy := Ord(OSend);
    LocWin := LocWin + LocUsed;
    LocUsed := 0;
  End;
  N := MinI(RemWin, RemMax);
  N := MinI(N, SizeOf(OutB));
  If N <= 0 Then Exit;
  K := PtyRead(@OutB, N);
  If K > 0 Then
  Begin
    OInit(94);
    OU32(ChPeer);
    OStr(@OutB, K);
    Dummy := Ord(OSend);
    RemWin := RemWin - K;
    SessOut := SessOut + K;
    LastAct := PTicks;
  End
  Else If K < 0 Then
  Begin
    { programme termine : code de sortie, fin, fermeture }
    PtyStop;
    PtyOn := False;
    ChanEnd(True);
    LogMsg('Fin de ' + SessProg + ' (' + SessUser + ').');
  End;
End;

{ une autre connexion pendant la session : refusee si la session est
  authentifiee ; sinon mise en attente (une seule) et servie ensuite. Si la
  connexion en cours n'est toujours pas authentifiee 10 s apres son debut,
  celle qui attend prend sa place (pas de blocage du serveur par des
  connexions qui ne s'authentifient jamais). }
Procedure Busy(S, Ip : LongInt);
Var B : String;
Begin
  If ProbeReply(S, 'busy', 150) Then
  Begin
    PSockClose(S);
    Exit;
  End;
  Inc(StatRefused);
  B := 'SSH-2.0-OS2Zero_SSHSRV busy' + Crlf;
  Dummy := PSend(S, @B[1], Length(B));
  PSockClose(S);
  LogMsg('Refus de ' + IpStr(Ip) + ' : une session est d'#130'j'#133' ouverte.');
End;

{ connexion en attente : lire ses premiers octets (gardes dans PreBuf
  pour la session qui la servira) ; la fermer si le client est parti, ou
  si c'est la sonde de SSHSRV /STATUS (qui recoit la banniere tout de
  suite) : une connexion en attente abandonnee ne remplace plus la
  connexion en cours d'authentification }
Procedure PendCheck;
Var R : LongInt; B : String;
Begin
  If (PendSock < 0) Or (PreLen >= 255) Then Exit;
  If Not PWait(PendSock, False, 0) Then Exit;
  R := PRecv(PendSock, @PreBuf[PreLen], 255 - PreLen);
  If R > 0 Then
  Begin
    PreLen := PreLen + R;
    If IsProbeBuf(@PreBuf, PreLen) Then
    Begin
      B := 'SSH-2.0-OS2Zero_SSHSRV_' + AppVer + ' busy' + Crlf;
      Dummy := PSend(PendSock, @B[1], Length(B));
      PSockClose(PendSock);
      PendSock := -1; PreLen := 0;
    End;
  End
  Else If R <> -1 Then
  Begin
    PSockClose(PendSock);
    PendSock := -1; PreLen := 0;
  End;
End;

Procedure RefuseExtra;
Var S, Ip : LongInt;
Begin
  If SrvListen < 0 Then Exit;
  If Authed And (PendSock >= 0) Then
  Begin
    Busy(PendSock, PendIp);
    PendSock := -1; PreLen := 0;
  End;
  If PWait(SrvListen, False, 0) Then
  Begin
    S := PAccept(SrvListen, Ip);
    If S >= 0 Then
    Begin
      If Authed Or (PendSock >= 0) Then Busy(S, Ip)
      Else
      Begin
        PendSock := S; PendIp := Ip; PreLen := 0;
      End;
    End;
  End;
  PendCheck;
  If (PendSock >= 0) And (Not Authed) And (Not Quit) And (PTicks - SessStart > 10000) Then
  Begin
    LogMsg('Connexion de ' + IpStr(SessIp) + ' non authentifi'#130'e remplac'#130'e par ' + IpStr(PendIp) + '.');
    SshDisconnect(2, 'Connexion remplacee');
  End;
End;

Procedure SshSession(S, Ip : LongInt);
Var W : LongInt; B : String; Probe : Boolean;
Begin
  SSock := S; SessIp := Ip;
  RxLen := 0; TFail := False; TEof := False; TErr := '';
  { connexion qui attendait : ce qu'elle avait deja envoye }
  If PreLen > 0 Then Move(PreBuf[0], RxB[0], PreLen);
  RxLen := PreLen; PreLen := 0;
  Probe := False;
  RdSeq := 0; WrSeq := 0; RdMode := 0; WrMode := 0;
  HaveSid := False; Strict := False; KexSent := False; KexSkip := False; ExtInfo := False; NKex := 0;
  Authed := False; SvcOk := False; KbdWait := False; Quit := False; AuthTries := 0;
  ChOpen := False; ChWas := False; ChCloseOut := False; PtyOn := False; PtyH := -1; SftpOn := False;
  SessOn := False; KickNow := False; SessUser := ''; SessClient := ''; SessCipher := ''; SessProg := '';
  SessWhy := ''; SessIn := 0; SessOut := 0; TBytesIn := 0; TBytesOut := 0; TermCols := 80; TermRows := 25;
  Inc(StatConn);
  SessStart := PTicks;
  GraceEnd := PTicks + CfgGrace * 1000;
  TDeadline := GraceEnd;
  VS := 'SSH-2.0-OS2Zero_SSHSRV_' + AppVer;
  B := VS + Crlf;
  If NetSendAll(@B[1], Length(B)) Then
    If ReadVersion Then
    Begin
     { sonde de SSHSRV /STATUS : elle a la banniere, c'est fini }
     If Copy(VC, 1, Length(StaProbe)) = StaProbe Then
     Begin
       Probe := True;
       Dec(StatConn);
     End
     Else
     Begin
      SessClient := Clean(Copy(VC, 9, 50));
      SendKexInit;
      { premier paquet du client : son KEXINIT (echange strict) }
      If PktRecv Then
      Begin
        If Pk[0] <> 20 Then SshFail('KEXINIT attendu')
        Else If Not DoKex Then SshFail(TErr);
      End;
     End;
    End;
  If Probe Then
  Else If TFail Then
    LogMsg('Connexion de ' + IpStr(Ip) + ' refus'#130'e : ' + TErr + '.')
  Else
  Begin
    LastAct := PTicks;
    While (Not Quit) And (Not TFail) Do
    Begin
      If StopAsked Then
      Begin
        SshDisconnect(11, 'Arret du serveur');
        Break;
      End;
      If KickNow Then
      Begin
        SshDisconnect(11, 'Deconnexion par l''administrateur');
        Break;
      End;
      If (Not Authed) And (PTicks - GraceEnd > 0) Then
      Begin
        SshDisconnect(2, 'Delai d''authentification depasse');
        Break;
      End;
      If Authed And (CfgIdleMin > 0) And (PTicks - LastAct > CfgIdleMin * 60000) Then
      Begin
        SshDisconnect(11, 'Inactivite');
        Break;
      End;
      If ChWas And (Not ChOpen) And (PTicks - ClosedT > 3000) Then
      Begin
        SshDisconnect(11, 'Session terminee');
        Break;
      End;
      Pump;
      RefuseExtra;
      StaSync(False);
      If PtyOn Then W := 15 Else W := 200;
      { SFTP : requetes ou reponses en attente : pas d'attente }
      If SfWork Then W := 0;
      If (RxLen > 0) Or PWait(SSock, False, W) Then
      Begin
        If Authed Then TDeadline := PTicks + 120000 Else TDeadline := GraceEnd;
        If Not PktRecv Then Break;
        LastAct := PTicks;
        Dispatch;
      End;
    End;
    If TFail And (SessWhy = '') Then SessWhy := TErr;
    If TEof And (SessWhy = '') Then SessWhy := 'connexion ferm'#130'e par le client';
    If Authed Then
      LogMsg('D'#130'connexion de ' + SessUser + ' (' + SessWhy + ', ' + IStr(SessIn) + ' octets re'#135'us, ' +
             IStr(SessOut) + ' envoy'#130's).')
    Else If SessWhy <> '' Then
      LogMsg('Connexion de ' + IpStr(Ip) + ' termin'#130'e sans authentification (' + SessWhy + ').');
  End;
  If PtyOn Then PtyStop;
  If SftpOn Then SftpStop;
  PtyOn := False; ChOpen := False; SessOn := False;
  { effacer les cles }
  FillChar(RdAes, SizeOf(RdAes), 0); FillChar(WrAes, SizeOf(WrAes), 0);
  FillChar(RdCtr, SizeOf(RdCtr), 0); FillChar(WrCtr, SizeOf(WrCtr), 0);
  FillChar(KK, SizeOf(KK), 0); FillChar(KH, SizeOf(KH), 0); FillChar(SessId, SizeOf(SessId), 0);
  FillChar(RxB, SizeOf(RxB), 0); FillChar(Pk, SizeOf(Pk), 0); FillChar(InQ, SizeOf(InQ), 0);
  RxLen := 0;
End;

{ ==================================================================== }
{ Serveur : ecoute, une session a la fois                               }
{ ==================================================================== }

Var
  SrvRun, SrvStop, SrvBusy : Boolean;
  SrvPort : LongInt;
  SrvMsg : String;
  NetOk : Boolean;

{ ==================================================================== }
{ Etat publie pour SSHSRV /STATUS                                       }
{ ==================================================================== }

{ Chaque SSHSRV qui ouvre sa fenetre (ou, sous Linux, qui sert) prend
  une case du bloc d'etat et la tient a jour une fois par seconde
  (minuterie de la fenetre et boucle du serveur) : numero de processus,
  etat, port, heures de lancement et de demarrage, battement de coeur,
  connexion en cours, compteurs, interpreteur, empreinte de la cle
  d'hote (jamais la cle privee), version. Sous OS2-Zero le bloc est la
  memoire partagee nommee \SHAREMEM\SSHSRV.STA (4096 octets, quatre
  cases) ; sous Linux, le fichier SSHSRV.STA du dossier des donnees. En
  quittant, le programme libere sa case ; une case dont le processus
  n'existe plus (programme arrete brutalement) est reprise par le
  suivant, et SSHSRV /STATUS la signale sans la croire. }

Const
  StaMagic = $53485353;       { 'SSHS' }
  StaVer = 1;
  StaSlots = 4;
  StaName = '\SHAREMEM\SSHSRV.STA';
  { etats d'une case }
  StFree = 0; StStopped = 1; StListen = 2;

Type
  TStaSlot = Record
    Pid, State, Port, Ip : LongInt;
    ProcT0, SrvT0 : LongInt;        { heures (Unix, heure locale) du lancement, du demarrage du serveur }
    Beat, BeatT : LongInt;          { dernier battement : heure Unix, tops (ms) }
    IsBusy, IsAuth, SessT0, CliIp : LongInt;
    NConn, NFail, NRefused, NUsr, NKey : LongInt;
    User : String[32];
    Prog : String[40];
    Shell : String[48];
    Fp : String[80];
    Msg : String[80];
    Ver : String[8];
  End;
  TStaBlock = Record
    Magic, Version, Rsv1, Rsv2 : LongInt;   { Rsv1 : taille du bloc (SizeOf) }
    Slot : Array[0..StaSlots - 1] Of TStaSlot;
  End;
  PStaBlock = ^TStaBlock;

Var
  Sta : PStaBlock;            { bloc d'etat (Nil : pas publie) }
  StaIx, StaLast, StaProcT0, StaSrvT0, StaSessT0 : LongInt;
  StaSessOld : Boolean;
  {$IFNDEF OS2PC}
  StaLocal : TStaBlock;
  {$ENDIF}

Function MyPid : LongInt;
Begin
  {$IFDEF OS2PC}
  MyPid := KGetPid;
  {$ELSE}
  MyPid := fpGetPid;
  {$ENDIF}
End;

{ le processus Pid existe-t-il encore ? (OS2-Zero : liste des processus
  du noyau, KrnTaskCtl 35 ; Nm : son nom) }
Function PidAlive(Pid : LongInt; Var Nm : String) : Boolean;
{$IFDEF OS2PC}
Var PB : Array[0..63] Of LongInt; K, J : LongInt; P : PBytes;
Begin
  PidAlive := False; Nm := '';
  If Pid <= 0 Then Exit;
  For K := 0 To 63 Do
    If KTaskCtl(35, K, LongInt(@PB), 0) = 1 Then
      If PB[0] = Pid Then
      Begin
        P := @PB[8];
        J := 0;
        While (J < 40) And (P^[J] <> 0) Do
        Begin
          Nm := Nm + Chr(P^[J]);
          Inc(J);
        End;
        PidAlive := True;
        Exit;
      End;
End;
{$ELSE}
Var H, N, K : LongInt; B : Array[0..255] Of Byte;
Begin
  Nm := '';
  PidAlive := (Pid > 0) And ((fpKill(Pid, 0) = 0) Or (fpGetErrno = ESysEPERM));
  { processus termine que son parent n'a pas encore attendu (etat Z) }
  If POpenRead('/proc/' + IStr(Pid) + '/stat', H) Then
  Begin
    N := PRead(H, @B, 256);
    PClose(H);
    For K := N - 3 DownTo 0 Do
      If (B[K] = Ord(')')) And (B[K + 1] = 32) Then
      Begin
        If B[K + 2] = Ord('Z') Then PidAlive := False;
        Break;
      End;
  End;
End;
{$ENDIF}

{$IFNDEF OS2PC}
Function StaFile : String;
Begin
  StaFile := DataDir + '\SSHSRV.STA';
End;

{ Linux : le bloc est relu du fichier (autres instances) }
Procedure StaLoad(Var B : TStaBlock);
Var H, N : LongInt;
Begin
  FillChar(B, SizeOf(B), 0);
  If POpenRead(StaFile, H) Then
  Begin
    N := PRead(H, @B, SizeOf(B));
    PClose(H);
    If (N <> SizeOf(B)) Or (B.Magic <> StaMagic) Or (B.Version <> StaVer) Or (B.Rsv1 <> SizeOf(B)) Then
      FillChar(B, SizeOf(B), 0);
  End;
End;

Procedure StaSave(Var B : TStaBlock);
Var H : LongInt;
Begin
  B.Magic := StaMagic; B.Version := StaVer; B.Rsv1 := SizeOf(B);
  If POpenWrite(StaFile, False, H) Then
  Begin
    Dummy := PWrite(H, @B, SizeOf(B));
    PClose(H);
  End;
End;
{$ENDIF}

{ prendre une case : la sienne, une libre, ou celle d'un processus qui
  n'existe plus }
Procedure StaClaim;
Var K : LongInt; Nm : String;
Begin
  StaIx := -1;
  If Sta = Nil Then Exit;
  For K := 0 To StaSlots - 1 Do
    If Sta^.Slot[K].Pid = MyPid Then StaIx := K;
  If StaIx < 0 Then
    For K := 0 To StaSlots - 1 Do
      If StaIx < 0 Then
        If (Sta^.Slot[K].Pid = 0) Or Not PidAlive(Sta^.Slot[K].Pid, Nm) Then StaIx := K;
  If StaIx >= 0 Then
  Begin
    FillChar(Sta^.Slot[StaIx], SizeOf(TStaSlot), 0);
    Sta^.Slot[StaIx].Pid := MyPid;
  End;
End;

{ ouvrir le bloc d'etat (programme qui va servir) }
Procedure StaOpen;
Begin
  Sta := Nil; StaIx := -1; StaLast := PTicks - 100000;
  StaProcT0 := NowUnix; StaSrvT0 := 0; StaSessT0 := 0; StaSessOld := False;
  {$IFDEF OS2PC}
  { taille du bloc : celle du record (OS2PC peut donner a un String[n]
    plus de n + 1 octets), arrondie a la page ; un bloc deja cree d'une
    autre taille (Rsv1) n'est pas touche : ecrire au-dela de sa fin
    abimerait le tas du noyau }
  If DosAllocSharedMem(LongInt(@Sta), Z(StaName), (SizeOf(TStaBlock) + 4095) And Not 4095, $13) = 0 Then
  Begin
    FillChar(Sta^, SizeOf(TStaBlock), 0);
    Sta^.Rsv1 := SizeOf(TStaBlock);
  End
  Else If DosGetNamedSharedMem(LongInt(@Sta), Z(StaName), 3) <> 0 Then Sta := Nil;
  If Sta = Nil Then Exit;
  If Sta^.Rsv1 <> SizeOf(TStaBlock) Then
  Begin
    Sta := Nil;
    Exit;
  End;
  If (Sta^.Magic <> StaMagic) Or (Sta^.Version <> StaVer) Then FillChar(Sta^, SizeOf(TStaBlock), 0);
  Sta^.Magic := StaMagic; Sta^.Version := StaVer; Sta^.Rsv1 := SizeOf(TStaBlock);
  {$ELSE}
  Sta := @StaLocal;
  StaLoad(StaLocal);
  {$ENDIF}
  StaClaim;
End;

{ mettre la case a jour (au plus une fois par seconde sauf Force) }
Procedure StaSync(Force : Boolean);
Begin
  If Sta = Nil Then Exit;
  If (Not Force) And (PTicks - StaLast < 1000) And (PTicks - StaLast >= 0) Then Exit;
  StaLast := PTicks;
  {$IFNDEF OS2PC}
  StaLoad(StaLocal);
  {$ENDIF}
  If (StaIx < 0) Or (Sta^.Slot[StaIx].Pid <> MyPid) Then StaClaim;
  If StaIx < 0 Then Exit;
  { heures de demarrage du serveur et de la session }
  If SrvRun And (SrvListen >= 0) Then
  Begin
    If StaSrvT0 = 0 Then StaSrvT0 := NowUnix;
  End
  Else StaSrvT0 := 0;
  If SrvBusy And Not StaSessOld Then StaSessT0 := NowUnix;
  StaSessOld := SrvBusy;
  With Sta^.Slot[StaIx] Do
  Begin
    Pid := MyPid;
    If SrvRun And (SrvListen >= 0) Then State := StListen Else State := StStopped;
    Port := SrvPort; Ip := MyIp;
    ProcT0 := StaProcT0; SrvT0 := StaSrvT0;
    Beat := NowUnix; BeatT := PTicks;
    IsBusy := Ord(SrvBusy); IsAuth := Ord(SrvBusy And SessOn);
    SessT0 := StaSessT0;
    If SrvBusy Then CliIp := SessIp Else CliIp := 0;
    NConn := StatConn; NFail := StatFail; NRefused := StatRefused; NUsr := NUsers; NKey := NKeys;
    If SrvBusy And SessOn Then
    Begin
      User := Copy(SessUser, 1, 32); Prog := Copy(SessProg, 1, 40);
    End
    Else
    Begin
      User := ''; Prog := '';
    End;
    If CfgShell <> '' Then Shell := Copy(CfgShell, 1, 48) Else Shell := ShTab[CfgShIx].Name;
    If HostOk Then Fp := HostFp Else Fp := '';
    Msg := Copy(SrvMsg, 1, 80);
    Ver := AppVer;
  End;
  {$IFNDEF OS2PC}
  StaSave(StaLocal);
  {$ENDIF}
End;

{ fin du programme : liberer la case }
Procedure StaDone;
Begin
  If Sta = Nil Then Exit;
  {$IFNDEF OS2PC}
  StaLoad(StaLocal);
  {$ENDIF}
  If (StaIx >= 0) And (Sta^.Slot[StaIx].Pid = MyPid) Then
    FillChar(Sta^.Slot[StaIx], SizeOf(TStaSlot), 0);
  {$IFNDEF OS2PC}
  StaSave(StaLocal);
  {$ENDIF}
  Sta := Nil;
End;

Procedure ServerLoop;
Var L, S, Ip : LongInt;
Begin
  SrvMsg := '';
  TStop := @SrvStop;
  If Not NetOk Then NetOk := PNetInit;
  If NetOk Then MyIp := MyIpAddr;
  If Not NetOk Then
  Begin
    SrvMsg := 'TCP/IP indisponible (pas de carte r'#130'seau ?)';
    LogMsg(SrvMsg + '.');
    SrvRun := False;
    Exit;
  End;
  If Not HostOk Then
    If Not HostKeyLoad Then
    Begin
      SrvMsg := 'cl'#130' d''h'#147'te illisible (' + DataDir + '\SSHSRV.KEY)';
      LogMsg('Cl'#130' d''h'#147'te illisible : ' + DataDir + '\SSHSRV.KEY.');
      SrvRun := False;
      Exit;
    End;
  L := PListen(SrvPort);
  If L < 0 Then
  Begin
    SrvMsg := 'le port ' + IStr(SrvPort) + ' est d'#130'j'#133' utilis'#130;
    LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SrvPort) + '.');
    SrvRun := False;
    Exit;
  End;
  SrvListen := L;
  SrvRun := True;
  StaSync(True);
  LogMsg('Serveur d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ' (SSH-2 chiffr'#130', ' + IStr(NUsers) +
         ' compte(s), cl'#130' ' + HostFp + ').');
  PendSock := -1;
  While Not SrvStop Do
  Begin
    StaSync(False);
    If (PendSock >= 0) Or PWait(L, False, 300) Then
    Begin
      If PendSock >= 0 Then
      Begin
        S := PendSock; Ip := PendIp;
        PendSock := -1;
      End
      Else
      Begin
        S := PAccept(L, Ip);
        PreLen := 0;
      End;
      If S >= 0 Then
      Begin
        RandStir(Ip);
        If IpLocked(Ip) Then
        Begin
          If Not ProbeReply(S, 'locked', 300) Then
          Begin
            Inc(StatRefused);
            LogMsg('Refus de ' + IpStr(Ip) + ' : adresse verrouill'#130'e (trop d'''#130'checs).');
          End;
        End
        Else If NUsers = 0 Then
        Begin
          If Not ProbeReply(S, 'nouser', 300) Then
          Begin
            Inc(StatRefused);
            LogMsg('Refus de ' + IpStr(Ip) + ' : aucun compte (Utilisateurs -> Ajouter).');
          End;
        End
        Else
        Begin
          SrvBusy := True;
          SshSession(S, Ip);
          SrvBusy := False;
        End;
        PSockClose(S);
        SSock := -1;
        PreLen := 0;
      End;
    End;
  End;
  If PendSock >= 0 Then PSockClose(PendSock);
  PendSock := -1;
  PSockClose(L);
  SrvListen := -1;
  SrvRun := False;
  StaSync(True);
  LogMsg('Serveur arr'#136't'#130'.');
End;

{ ==================================================================== }
{ Auto-test, ligne de commande                                          }
{ ==================================================================== }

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
Var H, K32, U : TB32; B : Array[0..63] Of Byte; S : String; K, Ok, N : LongInt; A : TAes; Bl, Tg : TBlk;
    X, Y, Sg : TB32; H20 : TB20; H64 : TB64;
Begin
  Ok := 0; N := 0;
  WriteLn('SSHSRV : essais des algorithmes');
  S := 'abc';
  Sha256(@S[1], 3, H); Inc(N);
  Check('SHA-256', HexOf(@H, 32), 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD', Ok);
  S := 'Jefe';
  For K := 1 To 4 Do B[K - 1] := Ord(S[K]);
  S := 'what do ya want for nothing?';
  Hmac(@B, 4, @S[1], Length(S), H); Inc(N);
  Check('HMAC-SHA-256 (RFC 4231)', HexOf(@H, 32), '5BDCC146BF60754E6A042426089575C75A003F089D2739839DEC58B964EC3843', Ok);
  S := 'salt';
  Pbkdf2('password', @S[1], 4, 1, H); Inc(N);
  Check('PBKDF2 c=1', HexOf(@H, 32), '120FB6CFFCF8B32C43E7225256C4F837A86548C92CCC35480805987CB70BE17B', Ok);
  Pbkdf2('password', @S[1], 4, 4096, H); Inc(N);
  Check('PBKDF2 c=4096', HexOf(@H, 32), 'C5E478D59288C841AA530DB6845C4C8D962893A001CE4E11A4963873AA98134A', Ok);
  For K := 0 To 15 Do
  Begin
    B[K] := K; Bl[K] := K * 17;
  End;
  GcmInit(A, @B, @B);
  AesEnc(A, Bl); Inc(N);
  Check('AES-128 (FIPS-197)', HexOf(@Bl, 16), '69C4E0D86A7B0430D8CDB78070B4C55A', Ok);
  For K := 0 To 15 Do
  Begin
    B[K] := 0; Bl[K] := 0;
  End;
  GcmInit(A, @B, @B);
  A.Seq := 0;
  Dummy := Ord(GcmRun(A, Nil, 0, @Bl, 16, @Bl, @Tg, False)); Inc(N);
  Check('AES-GCM (cas 2)', HexOf(@Bl, 16) + HexOf(@Tg, 16),
        '0388DACE60B6A392F328C2B971B2FE78AB6E47D42CEC13BDF53A67B21257BDDF', Ok);
  S := 'A546E36BF0527C9D3B16154B82465EDD62144C0AC1FC5A18506A2244BA449AC4';
  Dummy := Ord(HexTo(S, 1, @K32, 32));
  S := 'E6DB6867583030DB3594C1A424B15F7C726624EC26B3353B10A903A6D0AB1C4C';
  Dummy := Ord(HexTo(S, 1, @U, 32));
  X25519(H, K32, U); Inc(N);
  Check('X25519 (RFC 7748)', HexOf(@H, 32), 'C3DA55379DE9C6908E94EA4DF28D084F32ECCF03491C71F754B4075577A28552', Ok);
  For K := 0 To 31 Do K32[K] := 0;
  K32[31] := 1;
  EcMulG(@K32, @X, @Y); Inc(N);
  Check('P-256 (1 x G)', HexOf(@X, 32), '6B17D1F2E12C4247F8BCE6E563A440F277037D812DEB33A0F4A13945D898C296', Ok);
  S := 'abc';
  Sha1(@S[1], 3, H20); Inc(N);
  Check('SHA-1', HexOf(@H20, 20), 'A9993E364706816ABA3E25717850C26C9CD0D89D', Ok);
  For K := 0 To 19 Do B[K] := $0B;
  S := 'Hi There';
  HmacSha1(@B, 20, @S[1], 8, H20); Inc(N);
  Check('HMAC-SHA-1 (RFC 2202)', HexOf(@H20, 20), 'B617318655057264E28BC0B6FB378C8EF146BE00', Ok);
  { signature puis verification ECDSA ; une signature changee est refusee }
  EcKeyGen(@K32);
  EcMulG(@K32, @X, @Y);
  S := 'OS2-0';
  Sha256(@S[1], Length(S), H);
  EcSign(@K32, @H, @U, @Sg);
  Inc(N);
  If EcVerify(@X, @Y, @H, @U, @Sg) Then
  Begin
    U[5] := U[5] Xor 1;
    If Not EcVerify(@X, @Y, @H, @U, @Sg) Then S := 'bon' Else S := 'signature changee acceptee';
  End
  Else S := 'signature refusee';
  Check('ECDSA P-256 (verification)', S, 'bon', Ok);
  { RFC 8032, 7.1, essai 1 (message vide) }
  S := 'D75A980182B10AB7D54BFED3C964073A0EE172F3DAA62325AF021A68F707511A';
  Dummy := Ord(HexTo(S, 1, @K32, 32));
  S := 'E5564300C360AC729086E2CC806E828A84877F1EB8E5D974D873E065224901555FB8821590A33BACC61E39701CF9B46BD25BF5F0595BBE24655141438E7A100B';
  Dummy := Ord(HexTo(S, 1, @B, 64));
  Inc(N);
  If EdVerify(@K32, @B, @S[1], 0) Then
  Begin
    B[3] := B[3] Xor 4;
    If Not EdVerify(@K32, @B, @S[1], 0) Then S := 'bon' Else S := 'signature changee acceptee';
  End
  Else S := 'signature refusee';
  Check('Ed25519 (RFC 8032)', S, 'bon', Ok);
  { graine de l'essai 1 -> cle publique }
  S := '9D61B19DEFFD5A60BA844AF492EC2CC44449C5697B326919703BAC031CAE7F60';
  Dummy := Ord(HexTo(S, 1, @H, 32));
  EdPublic(@H, @U); Inc(N);
  Check('Ed25519 (cle publique)', HexOf(@U, 32), 'D75A980182B10AB7D54BFED3C964073A0EE172F3DAA62325AF021A68F707511A', Ok);
  S := 'abc';
  Sha5(@S[1], 3, 512, H64); Inc(N);
  Check('SHA-512', Copy(HexOf(@H64, 64), 1, 32), 'DDAF35A193617ABACC417349AE204131', Ok);
  WriteLn('SSHSRV : ', Ok, '/', N, ' essais reussis');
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
                   'UBUNTU,EC2-USER,OPC,ORACLE,PI,SUPPORT,DEMO,SSH,') > 0;
End;

Function FileThere(Name : String) : Boolean;
Var B : TBuf;
Begin
  FileThere := ReadFileBuf(Name, B, 65536);
  BufFree(B);
End;

Procedure SecAnalyze(AutoKnown, AutoOn : Boolean);
Var K, N, MinIt, Locked, T, E, D, St : LongInt; S, Nm : String;
    Tot, Got : Array[1..5] Of LongInt;
Begin
  SecN := 0;
  { --- chiffrement --- }
  SecAdd(1, 3, SecOk, 'Protocole SSH-2 seul, aucun algorithme faible',
    'SSH-1, CBC, RC4, SHA-1, DSA et '#174' none '#175' ne sont jamais propos'#130's : seulement curve25519, AES-128 (GCM ou CTR) ' +
    'et HMAC-SHA-256.', 'Rien '#133' faire.');
  SecAdd(1, 2, SecOk, #144'change de cl'#130's strict (attaque Terrapin)',
    'kex-strict : num'#130'ros de s'#130'quence remis '#133' z'#130'ro '#133' chaque NEWKEYS ; un message inattendu pendant l'''#130'change ' +
    'coupe la connexion (CVE-2023-48795).', 'Rien '#133' faire : OpenSSH 9.6 et PuTTY 0.80 ou plus r'#130'cents l''utilisent.');
  If HostOk Then
    SecAdd(1, 2, SecOk, 'Cl'#130' d''h'#147'te ECDSA P-256 propre '#133' cet ordinateur',
      'Le client reconna'#140't le serveur '#133' son empreinte ' + HostFp + ' (refus si elle change).',
      'Comparez l''empreinte '#133' la 1re connexion ; nouvelle cl'#130' si elle a fuit'#130'.')
  Else If FileThere(DataDir + '\SSHSRV.KEY') Then
    SecAdd(1, 2, SecOk, 'Cl'#130' d''h'#147'te ECDSA P-256 propre '#133' cet ordinateur',
      'La cl'#130' d''h'#147'te (SSHSRV.KEY) a '#130't'#130' cr'#130#130'e sur cet ordinateur ; le client reconna'#140't le serveur '#133' son empreinte.',
      'Comparez l''empreinte '#133' la 1re connexion ; nouvelle cl'#130' si elle a fuit'#130'.')
  Else
    SecAdd(1, 0, SecInfo, 'Cl'#130' d''h'#147'te : cr'#130#130'e au premier d'#130'marrage',
      'Il n''y a pas encore de cl'#130' d''h'#147'te : elle sera cr'#130#130'e (ECDSA P-256) au premier d'#130'marrage du serveur.',
      'D'#130'marrez le serveur, puis notez son empreinte SHA256.');
  { --- authentification --- }
  If Not CfgPwAuth Then
    SecAdd(2, 4, SecOk, 'Cl'#130's d''acc'#138's seulement : mots de passe refus'#130's',
      'Aucun mot de passe ne peut '#136'tre devin'#130' ni vol'#130' par le r'#130'seau : il faut poss'#130'der une cl'#130' priv'#130'e autoris'#130'e.',
      'Rien '#133' faire ; gardez les cl'#130's priv'#130'es en lieu s'#150'r.')
  Else If NKeys = 0 Then
    SecAdd(2, 4, SecWarn, 'Mots de passe seulement : aucune cl'#130' d''acc'#138's',
      'Un mot de passe peut '#136'tre devin'#130', r'#130'utilis'#130' ailleurs ou vol'#130' ; une cl'#130' d''acc'#138's priv'#130'e ne passe jamais ' +
      'sur le r'#130'seau.', 'Fichier : exportez ou importez une cl'#130', puis refusez les mots de passe.')
  Else
    SecAdd(2, 4, SecWarn, 'Mots de passe encore permis malgr'#130' les cl'#130's',
      'Des cl'#130's d''acc'#138's existent, mais on peut toujours essayer des mots de passe sur le port SSH.',
      'Param'#138'tres : d'#130'cochez '#174' Mots de passe permis '#175' (cl'#130's seulement).');
  If NUsers = 0 Then
    SecAdd(2, 0, SecInfo, 'Aucun compte : aucune connexion possible',
      'Le serveur refuse tout le monde tant qu''aucun compte n''existe.', 'Utilisateurs -> Ajouter un utilisateur.')
  Else
  Begin
    N := 0;
    For K := 0 To NUsers - 1 Do If KeysOf(UName[K]) = 0 Then Inc(N);
    If N = 0 Then
      SecAdd(2, 1, SecOk, 'Chaque compte a sa cl'#130' d''acc'#138's',
        'Les ' + IStr(NUsers) + ' compte(s) peuvent se connecter par cl'#130', sans mot de passe.', 'Rien '#133' faire.')
    Else If Not CfgPwAuth Then
      SecAdd(2, 0, SecInfo, IStr(N) + ' compte(s) sans cl'#130' : connexion impossible',
        'Les mots de passe '#130'tant refus'#130's, ces comptes ne peuvent pas ouvrir de session.',
        'Utilisateurs : donnez-leur une cl'#130' ou supprimez-les.')
    Else
      SecAdd(2, 0, SecInfo, IStr(N) + ' compte(s) sur ' + IStr(NUsers) + ' sans cl'#130' d''acc'#138's',
        'Ces comptes ne peuvent se connecter que par mot de passe.',
        'Utilisateurs -> Cl'#130' d''acc'#138's... pour chacun de ces comptes.');
    { noms devinables }
    Nm := '';
    For K := 0 To NUsers - 1 Do If Guessable(UName[K]) Then Nm := UName[K];
    If Nm = '' Then
      SecAdd(2, 2, SecOk, 'Noms de comptes peu devinables',
        'Aucun compte ne porte un nom essay'#130' en premier par les robots (admin, root, test, ec2-user...).', 'Rien '#133' faire.')
    Else If CfgPwAuth Then
      SecAdd(2, 2, SecWarn, 'Nom de compte courant : ' + Copy(Nm, 1, 24),
        'Les robots essaient d''abord admin, root, test, ec2-user... : avec ce nom, il ne leur reste qu'''#133' deviner ' +
        'le mot de passe.', 'Cr'#130'ez un compte au nom moins courant, puis supprimez ' + Copy(Nm, 1, 20) + '.')
    Else
      SecAdd(2, 2, SecOk, 'Nom courant (' + Copy(Nm, 1, 20) + '), mais cl'#130's seulement',
        'Un nom devinable ne suffit pas : sans la cl'#130' priv'#130'e, la connexion est refus'#130'e.', 'Rien '#133' faire.');
    { stockage des mots de passe }
    MinIt := 0;
    For K := 0 To NUsers - 1 Do If (MinIt = 0) Or (UIter[K] < MinIt) Then MinIt := UIter[K];
    If CfgPwAuth Then
    Begin
      If MinIt >= 100000 Then
        SecAdd(2, 2, SecOk, 'Mots de passe : PBKDF2-SHA-256 sal'#130', ' + Mil(MinIt) + ' tours',
          'Jamais enregistr'#130's en clair : SSHSRV.USR ne garde qu''une empreinte lente '#133' calculer.', 'Rien '#133' faire.')
      Else
        SecAdd(2, 2, SecWarn, 'Mots de passe : PBKDF2-SHA-256 sal'#130', ' + Mil(MinIt) + ' tours',
          'Jamais enregistr'#130's en clair. Mais si SSHSRV.USR '#130'tait vol'#130', ' + Mil(MinIt) + ' tours freinent moins ' +
          'une attaque hors ligne que les 600 000 conseill'#130's (OWASP).',
          'Prot'#130'gez C:\SSHSRV ; mots de passe de 12 caract'#138'res ou plus.');
    End;
  End;
  { --- protection contre les attaques --- }
  If CfgTries <= 3 Then St := SecOk Else If CfgTries <= 6 Then St := SecWarn Else St := SecRisk;
  SecAdd(3, 2, St, 'Essais par connexion : ' + IStr(CfgTries),
    'Apr'#138's ' + IStr(CfgTries) + ' '#130'chec(s), la connexion est coup'#130'e ; une seconde d''attente suit chaque '#130'chec.',
    'Param'#138'tres : 3 essais ou moins.');
  If (CfgMaxFail <= 5) And (CfgLockMin >= 5) Then St := SecOk
  Else If (CfgMaxFail <= 10) And (CfgLockMin >= 2) Then St := SecWarn
  Else St := SecRisk;
  SecAdd(3, 3, St, 'Verrouillage : ' + IStr(CfgMaxFail) + ' '#130'checs, ' + IStr(CfgLockMin) + ' min',
    'Une adresse qui '#130'choue ' + IStr(CfgMaxFail) + ' fois est refus'#130'e pendant ' + IStr(CfgLockMin) +
    ' min : une attaque par dictionnaire devient tr'#138's lente.', 'Param'#138'tres : 5 '#130'checs au plus, 5 minutes ou plus.');
  If CfgGrace <= 60 Then St := SecOk Else If CfgGrace <= 180 Then St := SecWarn Else St := SecRisk;
  SecAdd(3, 1, St, 'D'#130'lai pour s''authentifier : ' + IStr(CfgGrace) + ' s',
    'Une connexion qui ne s''authentifie pas dans ce d'#130'lai est coup'#130'e.', 'Param'#138'tres : 60 secondes ou moins.');
  SecAdd(3, 2, SecOk, 'Une session '#133' la fois, connexions lentes remplac'#130'es',
    'Une connexion non authentifi'#130'e c'#138'de sa place apr'#138's 10 s : impossible de bloquer le serveur avec des ' +
    'connexions inachev'#130'es.', 'Rien '#133' faire.');
  { --- exposition --- }
  { relais refuses ; SFTP (demande 393) : meme acces aux fichiers que
    l'interpreteur, sauf les fichiers du serveur }
  If Not CfgSftp Then
    SecAdd(4, 2, SecOk, 'Aucun relais : redirections, agent, X11, SFTP refus'#130's',
      'direct-tcpip et tcpip-forward sont refus'#130's : le serveur ne peut pas servir de passerelle vers votre r'#130'seau ' +
      'interne. Le sous-syst'#138'me SFTP est d'#130'sactiv'#130'.', 'Rien '#133' faire.')
  Else If CfgSftpRO Then
    SecAdd(4, 2, SecOk, 'Aucun relais ; SFTP en lecture seule',
      'Redirections, agent et X11 refus'#130's. SFTP lit les fichiers (pas ceux du serveur : cl'#130's, comptes) ' +
      'sans rien pouvoir '#130'crire, renommer ni effacer.', 'Rien '#133' faire.')
  Else
    SecAdd(4, 2, SecOk, 'Aucun relais ; SFTP : m'#136'me acc'#138's que la session',
      'Redirections, agent et X11 refus'#130's. SFTP donne aux comptes les fichiers d''OS/2, comme CMD.EXE, sauf ' +
      'ceux du serveur (cl'#130's, comptes, r'#130'glages), jamais lus ni '#130'crits par SFTP.',
      'Param'#138'tres : SFTP en lecture seule, ou d'#130'cochez SFTP s''il ne sert pas.');
  If CfgPort = 22 Then
    SecAdd(4, 1, SecWarn, 'Port 22 : vis'#130' par les balayages automatiques',
      'Le port standard re'#135'oit sans cesse des essais de robots ; le verrouillage les freine, mais le journal ' +
      'se remplit.', 'Pare-feu (groupe de s'#130'curit'#130' AWS) : port ouvert '#133' vos adresses seules.')
  Else
    SecAdd(4, 1, SecOk, 'Port non standard (' + IStr(CfgPort) + ') : moins de balayages',
      'Les robots visent surtout le port 22 ; un autre port r'#130'duit le bruit, sans '#136'tre une protection en soi.',
      'Limitez aussi l''acc'#138's au port par un pare-feu.');
  If CfgIdleMin = 0 Then
    SecAdd(4, 2, SecRisk, 'Sessions jamais ferm'#130'es par inactivit'#130,
      'Une session oubli'#130'e reste ouverte sans limite : quiconque acc'#138'de au poste client peut s''en servir.',
      'Param'#138'tres : inactivit'#130' de 30 minutes ou moins.')
  Else If CfgIdleMin > 60 Then
    SecAdd(4, 2, SecWarn, 'D'#130'connexion apr'#138's ' + IStr(CfgIdleMin) + ' min d''inactivit'#130,
      'Une session oubli'#130'e reste ouverte longtemps.', 'Param'#138'tres : inactivit'#130' de 30 minutes ou moins.')
  Else
    SecAdd(4, 2, SecOk, 'D'#130'connexion apr'#138's ' + IStr(CfgIdleMin) + ' min d''inactivit'#130,
      'Une session oubli'#130'e est ferm'#130'e rapidement.', 'Rien '#133' faire.');
  If SrvRun Then S := 'Serveur en marche (port ' + IStr(SrvPort) + ')' Else S := 'Serveur arr'#136't'#130;
  If AutoKnown Then
    If AutoOn Then S := S + ', d'#130'marre avec OS/2' Else S := S + ', d'#130'marrage manuel';
  SecAdd(4, 0, SecInfo, S,
    'Avec la ligne RUN= de CONFIG.SYS, le serveur '#130'coute d'#138's le d'#130'marrage d''OS/2, m'#136'me sans personne devant l'''#130'cran.',
    'Normal pour un serveur ; sinon Options -> D'#130'marrer avec OS/2.');
  If CfgShell <> '' Then
    SecAdd(4, 0, SecInfo, 'Programme de session : ' + Copy(CfgShell, 1, 30),
      'Les comptes obtiennent ce programme au lieu de l''interpr'#130'teur choisi ; il tourne avec tous les droits d''OS/2.',
      'V'#130'rifiez qu''il ne permet pas de lancer d''autres programmes.');
  { --- surveillance --- }
  If CfgLog Then
    SecAdd(5, 2, SecOk, 'Journal SSHSRV.LOG activ'#130,
      'Connexions, '#130'checs, verrouillages et commandes sont enregistr'#130's avec la date et l''adresse.',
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
      'Voyez le journal ; pr'#130'f'#130'rez les cl'#130's d''acc'#138's seulement.')
  Else If StatFail > 0 Then
    SecAdd(5, 2, SecOk, IStr(StatFail) + ' '#130'chec(s) d''authentification, aucun verrouillage',
      'Quelques '#130'checs depuis le d'#130'marrage du programme (erreur de frappe ou essai isol'#130').', 'Voyez le journal.')
  Else
    SecAdd(5, 2, SecOk, 'Aucun '#130'chec d''authentification',
      'Personne n''a essay'#130' de mauvais mot de passe ni de mauvaise cl'#130' depuis le d'#130'marrage du programme.',
      'Rien '#133' faire.');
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
  BufAdd(B, 'Analyse de la s'#130'curit'#130' du Serveur SSH d''OS/2-0' + Crlf);
  BufAdd(B, '===============================================' + Crlf);
  BufAdd(B, 'Date : ' + NowStr + '   port : ' + IStr(CfgPort) + '   comptes : ' + IStr(NUsers) + '   cl'#130's : ' +
         IStr(NKeys) + Crlf + Crlf);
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

{ ==================================================================== }
{ SSHSRV /STATUS : un SSHSRV tourne-t-il, et sert-il SSH ?              }
{ ==================================================================== }

{ SSHSRV /STATUS n'ouvre ni fenetre ni serveur. Il lit le bloc d'etat
  (\SHAREMEM\SSHSRV.STA ; Linux : SSHSRV.STA du dossier des donnees),
  verifie que chaque processus inscrit existe encore (OS2-Zero : liste
  des processus du noyau, KrnTaskCtl 35 ; un SSHSRV sans case, d'une
  version plus ancienne, est trouve aussi par cette liste), puis sonde le
  service : connexion TCP a 127.0.0.1 sur le port d'ecoute, envoi de la
  ligne de version de la sonde (SSH-2.0-OS2Zero_STATUS) et lecture de la
  banniere "SSH-2.0-..." du serveur (5 s ; une seconde tentative si rien
  n'est arrive). Le serveur reconnait la sonde : il repond et ferme, sans
  session ni ligne au journal ; occupe par une session, il repond
  "busy" ; sans compte, "nouser" ; adresse 127.0.0.1 verrouillee,
  "locked".

  Code de sortie (IF ERRORLEVEL dans un .CMD) :
    0  en service : un SSHSRV tourne et son port repond par une
       banniere SSH ;
    1  SSHSRV tourne mais ne fournit pas le service : serveur arrete
       (Serveur -> Demarrer), port deja pris, TCP/IP absent, ou le port
       ne repond pas ;
    2  aucun SSHSRV en cours d'execution (une case orpheline, laissee par
       un programme arrete brutalement, est signalee). }

Var
  StaCode : LongInt;          { code de sortie de /STATUS }

Procedure SOut(S : String);
Var K : LongInt;
Begin
  {$IFNDEF OS2PC}
  For K := 1 To Length(S) Do S[K] := Chr(Plain850(Ord(S[K])));
  {$ELSE}
  K := 0;
  {$ENDIF}
  WriteLn(S);
End;

Function StaDate(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  If T <= 0 Then
  Begin
    StaDate := '?';
    Exit;
  End;
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  StaDate := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

Function StaDur(S : LongInt) : String;
Begin
  If S < 0 Then S := 0;
  If S < 60 Then StaDur := IStr(S) + ' s'
  Else If S < 3600 Then StaDur := IStr(S Div 60) + ' min ' + IStr(S Mod 60) + ' s'
  Else If S < 86400 Then StaDur := IStr(S Div 3600) + ' h ' + IStr((S Div 60) Mod 60) + ' min'
  Else StaDur := IStr(S Div 86400) + ' j ' + IStr((S Div 3600) Mod 24) + ' h';
End;

{ sonde du port (127.0.0.1) : 0 banniere SSH recue (Ban), 1 connexion
  refusee, 2 connexion acceptee mais rien recu, 3 fermee sans banniere,
  4 TCP/IP indisponible, 5 pas de reponse a la connexion, 6 reponse qui
  n'est pas du SSH ; Ms : duree ; Tries : tentatives }
Function StaProbePort(Port : LongInt; Var Ban : String; Var Ms, Tries : LongInt) : LongInt;
Var S, T0, T1, R, K, E, N : LongInt; Refus : Boolean; B : Array[0..255] Of Byte; L : String;
Begin
  Ban := ''; Ms := 0; Tries := 0;
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    StaProbePort := 4;
    Exit;
  End;
  T0 := PTicks;
  Repeat
    Inc(Tries);
    S := PConnect($7F000001, Port, Refus);
    If S < 0 Then
    Begin
      If Refus Then R := 1 Else R := 5;
      Break;
    End;
    L := StaProbe + Crlf;
    Dummy := PSend(S, @L[1], Length(L));
    N := 0; E := -1; R := 2; T1 := PTicks;
    Repeat
      If PWait(S, False, 250) Then
      Begin
        K := PRecv(S, @B[N], 255 - N);
        If K > 0 Then N := N + K
        Else If K <> -1 Then R := 3;
      End;
      For K := 0 To N - 1 Do
        If (E < 0) And (B[K] = 10) Then E := K;
      If (E < 0) And ((N >= 255) Or ((R = 3) And (N > 0))) Then E := N;
    Until (E >= 0) Or (R = 3) Or (PTicks - T1 > 5000);
    PSockClose(S);
    If E >= 0 Then
    Begin
      L := '';
      For K := 0 To E - 1 Do
        If (B[K] <> 13) And (Length(L) < 200) Then L := L + Chr(B[K]);
      Ban := Clean(L);
      If Copy(L, 1, 4) = 'SSH-' Then R := 0 Else R := 6;
    End;
    { rien recu : une seconde tentative (premier envoi d'un serveur perdu ?) }
    If ((R = 2) Or (R = 3)) And (Tries < 2) Then PSleep(500);
  Until ((R <> 2) And (R <> 3)) Or (Tries >= 2);
  Ms := PTicks - T0;
  StaProbePort := R;
End;

Function StaProbeText(R, Port : LongInt; Ban : String; Ms, Tries : LongInt) : String;
Var S : String;
Begin
  Case R Of
    0 : S := 'r'#130'pond : ' + Ban;
    1 : S := 'connexion refus'#130'e sur le port ' + IStr(Port) + ' (personne n'''#130'coute)';
    2 : S := 'connexion accept'#130'e, mais aucune banni'#138're SSH en 5 s';
    3 : S := 'connexion ferm'#130'e sans banni'#138're SSH';
    4 : S := 'TCP/IP indisponible : sonde impossible';
    5 : S := 'pas de r'#130'ponse '#133' la connexion (port ' + IStr(Port) + ')';
    6 : S := 'r'#130'ponse qui n''est pas du SSH : ' + Copy(Ban, 1, 30);
  Else
    S := '?';
  End;
  If Tries > 1 Then S := S + ' (' + IStr(Tries) + ' tentatives)';
  If R = 0 Then S := S + ', ' + IStr(Ms) + ' ms';
  StaProbeText := S;
End;

Procedure StatusCmd;
Var K, J, R, Ms, Tries, NAlive, NOk, NOther, Now_ : LongInt;
    Nm, Ban, S : String; B : PStaBlock;
    Alive : Array[0..StaSlots - 1] Of Boolean;
    {$IFDEF OS2PC}
    PB : Array[0..63] Of LongInt; P : PBytes; Known : Boolean;
    {$ENDIF}
Begin
  SOut('SSHSRV ' + AppVer + ' /STATUS - Serveur SSH d''OS2-Zero');
  SOut('');
  Now_ := NowUnix;
  NAlive := 0; NOk := 0; NOther := 0;
  { bloc d'etat }
  B := Nil;
  {$IFDEF OS2PC}
  If DosGetNamedSharedMem(LongInt(@B), Z(StaName), 1) <> 0 Then B := Nil;
  {$ELSE}
  StaLoad(StaLocal);
  B := @StaLocal;
  {$ENDIF}
  If B <> Nil Then
    If (B^.Magic <> StaMagic) Or (B^.Version <> StaVer) Or (B^.Rsv1 <> SizeOf(TStaBlock)) Then B := Nil;
  For K := 0 To StaSlots - 1 Do
  Begin
    Alive[K] := False;
    If B <> Nil Then
      If (B^.Slot[K].Pid <> 0) And (B^.Slot[K].Pid <> MyPid) Then
        If PidAlive(B^.Slot[K].Pid, Nm) Then
          { numero repris par un autre programme : pas SSHSRV }
          Alive[K] := (Nm = '') Or (Pos('SSHSRV', UpStr(Nm)) > 0);
  End;
  { instances inscrites }
  If B <> Nil Then
    For K := 0 To StaSlots - 1 Do
      If Alive[K] Then
      With B^.Slot[K] Do
      Begin
        Inc(NAlive);
        SOut('Instance ' + IStr(NAlive) + ' : processus SSHSRV.EXE, PID ' + IStr(Pid) + ', lanc'#130' le ' +
             StaDate(ProcT0));
        If State = StListen Then
        Begin
          R := StaProbePort(Port, Ban, Ms, Tries);
          If R = 0 Then
          Begin
            Inc(NOk);
            SOut('  '#144'tat         : EN SERVICE (le service SSH r'#130'pond)');
          End
          Else SOut('  '#144'tat         : en '#130'coute, mais LE SERVICE NE R'#144'POND PAS');
          SOut('  Sonde        : ' + StaProbeText(R, Port, Ban, Ms, Tries));
          S := '  '#144'coute       : port ' + IStr(Port) + ', toutes les adresses';
          If Ip <> 0 Then S := S + ' (cet ordinateur : ' + IpStr(Ip) + ')';
          SOut(S);
          If SrvT0 > 0 Then
            SOut('  Depuis       : ' + StaDate(SrvT0) + ' (' + StaDur(Now_ - SrvT0) + ')');
          If IsAuth <> 0 Then
          Begin
            SOut('  Sessions     : 1 ouverte (une '#133' la fois), depuis ' + StaDur(Now_ - SessT0));
            SOut('  Client       : ' + User + ' depuis ' + IpStr(CliIp));
            If Prog <> '' Then SOut('  Programme    : ' + Prog);
          End
          Else If IsBusy <> 0 Then
            SOut('  Sessions     : 0 ouverte ; connexion de ' + IpStr(CliIp) + ' en cours d''authentification')
          Else SOut('  Sessions     : 0 ouverte (en attente d''un client)');
          SOut('  Connexions   : ' + IStr(NConn) + ' ; refus : ' + IStr(NFail) + ' authentification(s), ' +
               IStr(NRefused) + ' autre(s)');
        End
        Else
        Begin
          SOut('  '#144'tat         : SERVEUR ARR'#210'T'#144' (fen'#136'tre ouverte : Serveur -> D'#130'marrer)');
          If Msg <> '' Then SOut('  Raison       : ' + Msg);
          SOut('  Port pr'#130'vu   : ' + IStr(Port));
        End;
        S := '  Comptes      : ' + IStr(NUsr) + ' ; cl'#130's d''acc'#138's : ' + IStr(NKey);
        If NUsr = 0 Then S := S + ' (aucun compte : toute connexion est refus'#130'e)';
        SOut(S);
        SOut('  Interpr'#130'teur : ' + Shell);
        If Fp <> '' Then SOut('  Cl'#130' d''h'#147'te   : ECDSA P-256 ' + Fp)
        Else SOut('  Cl'#130' d''h'#147'te   : pas encore cr'#130#130'e');
        S := '  Version      : ' + Ver + ' ; dernier signe de vie il y a ' + StaDur(Now_ - Beat);
        SOut(S);
        If (PTicks - BeatT > 15000) And (PTicks - BeatT >= 0) Then
          SOut('  Attention    : aucun battement depuis ' + StaDur((PTicks - BeatT) Div 1000) +
               ' (programme bloqu'#130' ?)');
        SOut('');
      End;
  {$IFDEF OS2PC}
  { SSHSRV sans case (version plus ancienne, ou bloc d'etat absent) }
  For K := 0 To 63 Do
    If KTaskCtl(35, K, LongInt(@PB), 0) = 1 Then
      If PB[0] <> MyPid Then
      Begin
        P := @PB[8];
        Nm := '';
        J := 0;
        While (J < 40) And (P^[J] <> 0) Do
        Begin
          Nm := Nm + Chr(P^[J]);
          Inc(J);
        End;
        If Pos('SSHSRV', UpStr(Nm)) > 0 Then
        Begin
          Known := False;
          If B <> Nil Then
            For J := 0 To StaSlots - 1 Do
              If Alive[J] And (B^.Slot[J].Pid = PB[0]) Then Known := True;
          If Not Known Then
          Begin
            Inc(NOther);
            SOut('Processus ' + Nm + ', PID ' + IStr(PB[0]) + ' : SSHSRV sans bloc d'''#130'tat (version');
            SOut('  plus ancienne ?) ; sonde du port ' + IStr(CfgPort) + ' (SSHSRV.CFG) :');
            R := StaProbePort(CfgPort, Ban, Ms, Tries);
            If R = 0 Then Inc(NOk);
            SOut('  ' + StaProbeText(R, CfgPort, Ban, Ms, Tries));
            SOut('');
          End;
        End;
      End;
  {$ELSE}
  J := 0;
  {$ENDIF}
  { cases orphelines (programme arrete sans liberer sa case) }
  If B <> Nil Then
    For K := 0 To StaSlots - 1 Do
      If (B^.Slot[K].Pid <> 0) And (B^.Slot[K].Pid <> MyPid) And Not Alive[K] Then
      Begin
        SOut('Note : SSHSRV (PID ' + IStr(B^.Slot[K].Pid) + ') s''est arr'#136't'#130' sans se fermer (case orpheline) ;');
        SOut('  dernier signe de vie le ' + StaDate(B^.Slot[K].Beat) + '.');
      End;
  If NAlive + NOther = 0 Then
  Begin
    SOut('SSHSRV n''est pas en cours d''ex'#130'cution : aucun service SSH d''OS2-Zero.');
    SOut('  (SSHSRV /START le d'#130'marre ; Options -> D'#130'marrer avec OS/2 : ligne RUN= de CONFIG.SYS)');
    { autre programme sur le port configure ? }
    R := StaProbePort(CfgPort, Ban, Ms, Tries);
    If (R = 0) Or (R = 6) Then
      SOut('  Le port ' + IStr(CfgPort) + ' r'#130'pond pourtant (autre programme) : ' + Copy(Ban, 1, 40));
    StaCode := 2;
    SOut('');
  End
  Else If NOk > 0 Then StaCode := 0
  Else StaCode := 1;
  Case StaCode Of
    0 : SOut('R'#130'sultat : EN SERVICE (code de sortie 0)');
    1 : SOut('R'#130'sultat : SSHSRV EN COURS, SANS SERVICE SSH (code de sortie 1)');
  Else
    SOut('R'#130'sultat : PAS EN COURS (code de sortie 2)');
  End;
End;

Procedure Usage;
Begin
  WriteLn('SSHSRV ', AppVer, ' - Serveur SSH d''OS/2-0 (SSH-2, toujours chiffre)');
  WriteLn;
  WriteLn('  SSHSRV                 fenetre du serveur');
  WriteLn('  SSHSRV /START          serveur demarre tout de suite (CONFIG.SYS : RUN=) ;');
  WriteLn('                         a une invite : lance en arriere-plan, l''invite revient');
  WriteLn('  SSHSRV /PORT:n         port d''ecoute (defaut 22)');
  WriteLn('  SSHSRV /MIN            fenetre reduite (avec /START)');
  WriteLn('  SSHSRV /ADDUSER:nom /PASSWORD:motdepasse   creer ou changer un compte');
  WriteLn('  SSHSRV /DELUSER:nom    supprimer un compte');
  WriteLn('  SSHSRV /NEWKEY:nom [/KEYDIR:dossier]   nouvelle cle d''acces : nom.pem (OpenSSH,');
  WriteLn('                         MobaXterm), nom.ppk (PuTTY), nom.pub, nom.txt (connexion)');
  WriteLn('  SSHSRV /ADDKEY:nom /KEY:fichier       importer une cle d''acces pour le compte :');
  WriteLn('                         .pub, .ppk (PuTTY), .pem RSA/EC/PKCS#8, cle privee OpenSSH ;');
  WriteLn('                         Ed25519, ECDSA P-256, RSA ; seule la cle publique est gardee');
  WriteLn('  SSHSRV /DELKEYS:nom    retirer les cles du compte');
  WriteLn('  SSHSRV /SELFTEST       essais des algorithmes');
  WriteLn('  SSHSRV /AUDIT          analyse de la securite (note, points forts et risques)');
  WriteLn('  SSHSRV /STATUS         un SSHSRV tourne-t-il et sert-il SSH ? (PID, port, depuis');
  WriteLn('                         quand, sessions, interpreteur, empreinte de la cle d''hote) ;');
  WriteLn('                         code de sortie 0 en service, 1 en cours sans service SSH,');
  WriteLn('                         2 pas en cours (aussi -STATUS, --status)');
  WriteLn('  SSHSRV /?              cette aide');
  WriteLn;
  WriteLn('Chiffrement : curve25519-sha256, aes128-gcm ou aes128-ctr + hmac-sha2-256,');
  WriteLn('cle d''hote ecdsa-sha2-nistp256. Mot de passe : 8 caracteres au moins,');
  WriteLn('lettres et chiffres. Session : CMD.EXE (ssh hote commande : CMD.EXE /C)');
  WriteLn('ou Bash (BASH.EXE -l ; ssh hote commande : BASH.EXE -c) ou Zero PowerSheller');
  WriteLn('(ZPSHELL.EXE ; ssh hote commande : ZPSHELL.EXE -NoLogo -Command) : fenetre,');
  WriteLn('Options -> Interpreteur de commandes (SSHSRV.CFG : Interpreter=CMD, BASH ou ZPSHELL).');
  WriteLn('Fichiers : sous-systeme SFTP v3 (sftp, scp, WinSCP, FileZilla) ; chemins /C/OS2/...,');
  WriteLn('/ = liste des unites ; SSHSRV.CFG : Sftp=0 (refuse), SftpReadOnly=1, SftpHome=D:\TRAVAIL.');
End;

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptDetached : Boolean;      { /DETACHED (interne) : instance lancee par SSHSRV /START }
  OptPort, OptExit : LongInt;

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
Var K : LongInt; A, U, Nm, Pw, KDir : String; Act : LongInt;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0; OptExit := 0;
  OptDetached := False;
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
    Else If U = '/DETACHED' Then OptDetached := True
    Else If U = '/MIN' Then OptMin := True
    Else If Copy(U, 1, 6) = '/PORT:' Then
    Begin
      OptPort := SVal(Copy(A, 7, 10), 0);
      If (OptPort < 1) Or (OptPort > 65535) Then
      Begin
        WriteLn('SSHSRV : port invalide (', Copy(A, 7, 10), ').');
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
    Else If Copy(U, 1, 8) = '/NEWKEY:' Then
    Begin
      Act := 3; Nm := ArgVal(A, 9, K);
    End
    Else If Copy(U, 1, 8) = '/ADDKEY:' Then
    Begin
      Act := 4; Nm := ArgVal(A, 9, K);
    End
    Else If Copy(U, 1, 9) = '/DELKEYS:' Then
    Begin
      Act := 5; Nm := ArgVal(A, 10, K);
    End
    Else If Copy(U, 1, 8) = '/KEYDIR:' Then KDir := ArgVal(A, 9, K)
    Else If (Copy(U, 1, 5) = '/PUB:') Or (Copy(U, 1, 5) = '/KEY:') Then KDir := ArgVal(A, 6, K)
    Else If (U = '/STATUS') Or (U = '-STATUS') Or (U = '--STATUS') Then
    Begin
      StatusCmd;
      OptExit := StaCode;
      OptQuit := True;
      Exit;
    End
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
      WriteLn('SSHSRV : parametre inconnu ', A, ' (SSHSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  If Act = 3 Then
  Begin
    KeyNew(Nm, KDir, U, A);
    If A = '' Then WriteLn('SSHSRV : cle d''acces de ', Nm, ' : ', U) Else WriteLn('SSHSRV : ', A);
    OptQuit := True;
  End
  Else If Act = 4 Then
  Begin
    KeyImport(Nm, KDir, A);
    If A = '' Then WriteLn('SSHSRV : cle ', KTypeName(KType[NKeys - 1]), ' importee pour ', Nm, '.')
    Else WriteLn('SSHSRV : ', A);
    OptQuit := True;
  End
  Else If Act = 5 Then
  Begin
    WriteLn('SSHSRV : ', KeysOf(Nm), ' cle(s) de ', Nm, ' retiree(s).');
    KeysDropUser(Nm);
    OptQuit := True;
  End
  Else If Act = 1 Then
  Begin
    A := UserSet(Nm, Pw);
    FillChar(Pw, SizeOf(Pw), 0);
    If A = '' Then WriteLn('SSHSRV : compte ', Nm, ' enregistre.') Else WriteLn('SSHSRV : ', A);
    OptQuit := True;
  End
  Else If Act = 2 Then
  Begin
    If UserDel(Nm) Then WriteLn('SSHSRV : compte ', Nm, ' supprime.')
    Else WriteLn('SSHSRV : compte ', Nm, ' introuvable.');
    OptQuit := True;
  End;
End;

Procedure CoreInit;
Begin
  AesInitTables;
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  TStop := Nil; SSock := -1; SrvListen := -1; PtyH := -1; PendSock := -1;
  HostOk := False;
  {$IFNDEF OS2PC}
  { programme fini avant d'avoir tout lu : pas de SIGPIPE }
  fpSignal(SIGPIPE, SignalHandler(SIG_IGN));
  {$ENDIF}
  PickDir;
  CfgLoad;
  UsersLoad;
  KeysLoad;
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
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000; WS_DISABLED = $40000000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400; BN_CLICKED = 1;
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
  cmQuit = 100; cmKeyNew = 101; cmInfo = 102; cmKeyImp = 103; cmStart = 110; cmStop = 111; cmKick = 112; cmSettings = 113; cmSecurity = 114; cmArch = 115;
  cmUsers = 120; cmAddUser = 121; cmAuto = 130; cmLog = 131; cmNewKey = 132; cmShell = 133; cmHelp = 140; cmAbout = 141;
  idOk = 200; idCancel = 201; idAdd = 202; idPw = 203; idDel = 204; idList = 205;
  idKey = 206; idKeyImp = 207; idKeyDel = 208; idSecWhy = 209; idSecSave = 210; idSecCfg = 211;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  idE0 = 210; idChk0 = 230;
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

Function Octets(N : LongInt) : String;
Begin
  If N < 10240 Then Octets := IStr(N) + ' octets'
  Else If N < 10485760 Then Octets := IStr(N Div 1024) + ' Ko'
  Else Octets := IStr(N Div 1048576) + ' Mo';
End;

Function AutoStartOn : Boolean; Forward;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Serveur SSH d''OS/2-0 (SSH-2, port ' + IStr(CfgPort) + ')', ClrWhite);
  { etat }
  Groove(Hps, 8, 48, W - 8, 174, 'Serveur');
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
  Txt(Hps, 20, 82, 'SSH-2 chiffr'#130' (curve25519, AES-128, HMAC-SHA-256), mot de passe exig'#130, 0);
  If HostOk Then
  Begin
    Txt(Hps, 20, 100, 'Cl'#130' d''h'#147'te ECDSA P-256 (empreinte, comme OpenSSH) :', ClrDark);
    Txt(Hps, 20, 118, HostFp, ClrDark);
  End
  Else Txt(Hps, 20, 100, 'Cl'#130' d''h'#147'te : cr'#130#130'e au premier d'#130'marrage du serveur', ClrDark);
  S := 'Comptes : ' + IStr(NUsers) + ', cl'#130's : ' + IStr(NKeys);
  If NUsers = 0 Then S := S + ' (Utilisateurs -> Ajouter : aucune connexion possible sans compte)';
  If AutoStartOn Then S := S + '   D'#130'marrage avec OS/2 : oui' Else S := S + '   D'#130'marrage avec OS/2 : non';
  Txt(Hps, 20, 136, S, 0);
  If CfgShell <> '' Then S := 'Programme des sessions : ' + Copy(CfgShell, 1, 30) + ' (Param'#138'tres)'
  Else S := 'Interpr'#130'teur des sessions : ' + ShTab[CfgShIx].Name + ' (Options)';
  { ligne trop longue pour le cadre (Zero PowerSheller) : sans "(Options)" }
  If Length(S) > 76 Then S := 'Interpr'#130'teur des sessions : ' + ShTab[CfgShIx].Name;
  Txt(Hps, 20, 154, S, 0);
  { session }
  Groove(Hps, 8, 188, W - 8, 260, 'Session');
  If SessOn Then
  Begin
    Txt(Hps, 20, 204, SessUser + ' depuis ' + IpStr(SessIp) + ' (' + Copy(SessClient, 1, 24) + ') : ' +
        Copy(SessProg, 1, 20), 0);
    Txt(Hps, 20, 222, 'Dur'#130'e : ' + Ago(PTicks - SessT0) + '   envoy'#130's : ' + Octets(SessOut) + '   re'#135'us : ' +
        Octets(SessIn), 0);
    If SftpOn Then
      Txt(Hps, 20, 240, 'SFTP : ' + IStr(SfNRd) + ' fichier(s) lu(s), ' + IStr(SfNWr) + ' '#130'crit(s), ' +
          IStr(SfNReq) + ' requ'#136'tes   ' + Copy(SessCipher, 1, 22), ClrDark)
    Else Txt(Hps, 20, 240, 'Chiffrement : ' + SessCipher, ClrDark);
  End
  Else Txt(Hps, 20, 204, 'Aucune session.', ClrDark);
  { compteurs et journal }
  Groove(Hps, 8, 274, W - 8, PaintH - 8, 'Journal');
  Txt(Hps, 20, 290, 'Connexions : ' + IStr(StatConn) + '   authentifications refus'#130'es : ' + IStr(StatFail) +
      '   autres refus : ' + IStr(StatRefused), 0);
  Y := 310;
  For K := MaxI(0, LogSeq - 12) To LogSeq - 1 Do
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

{ --- CONFIG.SYS : RUN=...SSHSRV.EXE /START --- }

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
  If S = '' Then S := 'C:\SSHSRV.EXE';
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
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('SSHSRV', L) > 0) Then On_ := True;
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
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('SSHSRV', U) > 0) Then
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SshSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  DlgOpen(1, 'Param'#138'tres du serveur SSH', 560, 420);
  Lbl('Port d'''#130'coute (TCP) :', 12, 14, 340);
  Dummy := Entry(idE0, IStr(CfgPort), 360, 14, 90, 0);
  Lbl('Inactivit'#130' avant d'#130'connexion (min) :', 12, 44, 340);
  Dummy := Entry(idE0 + 1, IStr(CfgIdleMin), 360, 44, 90, 0);
  Lbl('0 : jamais', 458, 44, 96);
  Lbl('Essais de mot de passe par connexion :', 12, 74, 340);
  Dummy := Entry(idE0 + 2, IStr(CfgTries), 360, 74, 90, 0);
  Lbl(#144'checs avant verrouillage d''une adresse :', 12, 104, 340);
  Dummy := Entry(idE0 + 3, IStr(CfgMaxFail), 360, 104, 90, 0);
  Lbl('Dur'#130'e du verrouillage (min) :', 12, 134, 340);
  Dummy := Entry(idE0 + 4, IStr(CfgLockMin), 360, 134, 90, 0);
  Lbl('D'#130'lai pour s''authentifier (s) :', 12, 164, 340);
  Dummy := Entry(idE0 + 5, IStr(CfgGrace), 360, 164, 90, 0);
  Lbl('Programme libre (vide : interpr'#130'teur) :', 12, 194, 340);
  Dummy := Entry(idE0 + 6, CfgShell, 360, 194, 186, 0);
  Dummy := CheckBox(idChk0, 'Journal des connexions (SSHSRV.LOG)', CfgLog, 12, 226);
  Dummy := CheckBox(idChk0 + 1, 'D'#130'marrer le serveur avec OS/2 (CONFIG.SYS)', AutoStartOn, 12, 252);
  Dummy := CheckBox(idChk0 + 2, 'Mots de passe permis (sinon : cl'#130's d''acc'#138's seulement)', CfgPwAuth, 12, 278);
  { sous-systeme SFTP (demande 393) : permis, lecture seule, dossier de depart }
  Dummy := CheckBox(idChk0 + 3, 'SFTP activ'#130, CfgSftp, 12, 304);
  Dummy := CheckBox(idChk0 + 4, 'Lecture seule', CfgSftpRO, 150, 304);
  Lbl('D'#130'part :', 290, 304, 70);
  Dummy := Entry(idE0 + 7, CfgSftpHome, 360, 304, 186, 0);
  Lbl('Chiffrement toujours actif : SSH-2 seulement, jamais en clair.', 12, 334, 540);
  Lbl('Un changement de port red'#130'marre le serveur. D'#130'part vide : C:\.', 12, 356, 540);
  Buttons(386);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var P, I, T, F, L, G : LongInt; Sh : String; WasRun, Auto : Boolean;
Begin
  P := SVal(CtlText(idE0), -1); I := SVal(CtlText(idE0 + 1), -1); T := SVal(CtlText(idE0 + 2), -1);
  F := SVal(CtlText(idE0 + 3), -1); L := SVal(CtlText(idE0 + 4), -1); G := SVal(CtlText(idE0 + 5), -1);
  Sh := Trim(CtlText(idE0 + 6));
  If (P < 1) Or (P > 65535) Then
  Begin
    Dummy := Ask('Le port doit '#136'tre entre 1 et 65535.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (I < 0) Or (I > 1440) Or (T < 1) Or (T > 10) Or (F < 1) Or (F > 100) Or (L < 1) Or (L > 1440) Or
     (G < 10) Or (G > 600) Then
  Begin
    Dummy := Ask('Valeurs permises : inactivit'#130' 0 '#133' 1440 min, essais 1 '#133' 10, '#130'checs 1 '#133' 100, ' +
                 'verrouillage 1 '#133' 1440 min, d'#130'lai 10 '#133' 600 s.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  WasRun := SrvRun And (P <> SrvPort);
  CfgPort := P; CfgIdleMin := I; CfgTries := T; CfgMaxFail := F; CfgLockMin := L; CfgGrace := G;
  CfgShell := Copy(Sh, 1, 79);
  CfgLog := Checked(idChk0);
  Auto := Checked(idChk0 + 1);
  If (Not Checked(idChk0 + 2)) And (NKeys = 0) Then
  Begin
    Dummy := Ask('Aucune cl'#130' d''acc'#138's : sans mot de passe, personne ne pourrait se connecter. Cr'#130'ez d''abord une cl'#130 +
                 ' (Fichier -> Exporter une cl'#130' d''acc'#138's).', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  CfgPwAuth := Checked(idChk0 + 2);
  CfgSftp := Checked(idChk0 + 3);
  CfgSftpRO := Checked(idChk0 + 4);
  CfgSftpHome := Copy(Trim(CtlText(idE0 + 7)), 1, 79);
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\SSHSRV.CFG.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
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
  For K := 0 To NUsers - 1 Do
    If KeysOf(UName[K]) > 0 Then
      Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(UName[K] + '  (' + IStr(KeysOf(UName[K])) + ' cl'#130')'))
    Else Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(UName[K]));
  If NUsers > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenUsers;
Begin
  DlgOpen(2, 'Utilisateurs du Serveur SSH', 470, 310);
  Lbl('Comptes autoris'#130's '#133' se connecter :', 12, 10, 300);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 270, 206, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 294, 36, 164, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Mot de passe...', BS_PUSHBUTTON Or WS_TABSTOP, 294, 68, 164, 26, idPw);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 294, 100, 164, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Cl'#130' d''acc'#138's...', BS_PUSHBUTTON Or WS_TABSTOP, 294, 132, 164, 26, idKey);
  Dummy := Ctl(WC_BUTTON, 'Importer une cl'#130'...', BS_PUSHBUTTON Or WS_TABSTOP, 294, 164, 164, 26, idKeyImp);
  Dummy := Ctl(WC_BUTTON, 'Retirer les cl'#130's', BS_PUSHBUTTON Or WS_TABSTOP, 294, 196, 164, 26, idKeyDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 294, 236, 164, 26, idCancel);
  Lbl('Mots de passe : PBKDF2 sal'#130' ; cl'#130's : publiques seulement.', 12, 272, 450);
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

Var
  DlgBack : Boolean;     { boite ouverte depuis Utilisateurs : y revenir }

Function FirstUser : String;
Begin
  If NUsers > 0 Then FirstUser := UName[0] Else FirstUser := '';
End;

{ 4 : nouvelle cle d'acces (.pem, .ppk) }
Procedure OpenKeyNew(Nm : String);
Begin
  DlgOpen(4, 'Exporter une cl'#130' d''acc'#138's (.pem, .ppk)', 600, 300);
  Lbl('Utilisateur :', 12, 14, 170);
  Dummy := Entry(idE0, Nm, 190, 14, 200, 0);
  Lbl('Dossier des fichiers :', 12, 46, 170);
  Dummy := Entry(idE0 + 1, DataDir + '\CLES', 190, 46, 396, 0);
  Lbl('Une nouvelle paire de cl'#130's ECDSA P-256 est cr'#130#130'e. Le serveur ne garde que', 12, 82, 580);
  Lbl('la cl'#130' publique (SSHSRV.AUT) ; la cl'#130' priv'#130'e est '#130'crite dans le dossier :', 12, 100, 580);
  Lbl('  nom.pem : OpenSSH (ssh -i), MobaXterm     nom.ppk : PuTTY', 12, 122, 580);
  Lbl('  nom.pub : cl'#130' publique                  nom.txt : comment se connecter', 12, 140, 580);
  Lbl('Gardez la cl'#130' priv'#130'e secr'#138'te et effacez-la du dossier une fois copi'#130'e', 12, 166, 580);
  Lbl('(dossier partag'#130' de VirtualBox, cl'#130' USB...). Chaque export ajoute une cl'#130' ;', 12, 184, 580);
  Lbl('Utilisateurs -> Retirer les cl'#130's les r'#130'voque toutes.', 12, 202, 580);
  Buttons(260);
  If Nm = '' Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0))
  Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 1));
End;

Procedure KeyNewOk;
Var Nm, Dir, R, Files : String;
Begin
  Nm := Trim(CtlText(idE0)); Dir := Trim(CtlText(idE0 + 1));
  KeyNew(Nm, Dir, Files, R);
  If R <> '' Then
  Begin
    Dummy := Ask(R, 'Cl'#130' d''acc'#138's', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Dummy := Ask('Cl'#130' d''acc'#138's de ' + Nm + ' : ' + Files + #10#10 + 'OpenSSH : ssh -i ' + Nm + '.pem ' + Nm + '@' +
               OurAddr + #10'PuTTY : ' + Nm + '.ppk ; MobaXterm : ' + Nm + '.pem (voir ' + Nm + '.txt).',
               'Cl'#130' d''acc'#138's', MB_OK Or MB_ICONINFO);
  DlgClose;
  If DlgBack Then OpenUsers;
End;

{ 6 : importer une cle d'acces (.pem, .ppk, .pub...) }
Procedure OpenKeyImport(Nm : String);
Begin
  DlgOpen(6, 'Importer une cl'#130' d''acc'#138's (.pem, .ppk, .pub)', 600, 268);
  Lbl('Utilisateur :', 12, 14, 170);
  Dummy := Entry(idE0, Nm, 190, 14, 200, 0);
  Lbl('Fichier de la cl'#130' :', 12, 46, 170);
  Dummy := Entry(idE0 + 1, DataDir + '\CLES\' + Nm + '.pub', 190, 46, 396, 0);
  Lbl('Formats : .pub et cl'#130' priv'#130'e d''OpenSSH (id_ed25519, id_rsa...),', 12, 82, 580);
  Lbl('  .ppk de PuTTY / MobaXterm (versions 2 et 3, m'#136'me prot'#130'g'#130's),', 12, 100, 580);
  Lbl('  .pem RSA, EC ou PKCS #8, ou une ligne "ssh-... AAAA..." coll'#130'e ici.', 12, 118, 580);
  Lbl('Types : Ed25519, ECDSA P-256, RSA de 2 048 '#133' 4 096 bits.', 12, 142, 580);
  Lbl('Seule la cl'#130' publique est gard'#130'e (SSHSRV.AUT) : la cl'#130' priv'#130'e', 12, 166, 580);
  Lbl('  n''est ni copi'#130'e ni enregistr'#130'e sur ce serveur.', 12, 184, 580);
  Buttons(228);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 1));
End;

Procedure KeyImportOk;
Var Nm, R : String;
Begin
  Nm := Trim(CtlText(idE0));
  KeyImport(Nm, CtlText(idE0 + 1), R);
  If R <> '' Then
  Begin
    Dummy := Ask(R, 'Importer une cl'#130' d''acc'#138's', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Dummy := Ask('Cl'#130' ' + KTypeName(KType[NKeys - 1]) + ' import'#130'e pour le compte ' + Nm + '.'#10 +
               'Connexion : ssh -i <cl'#130' priv'#130'e> ' + Nm + '@' + OurAddr + #10 +
               '(PuTTY / MobaXterm : la m'#136'me cl'#130' priv'#130'e, .ppk ou .pem).',
               'Importer une cl'#130' d''acc'#138's', MB_OK Or MB_ICONINFO);
  DlgClose;
  If DlgBack Then OpenUsers;
End;

{ 5 : informations de connexion }
Procedure OpenInfo;
Var Nm, Ad, S : String;
Begin
  If Not NetOk Then NetOk := PNetInit;
  If NetOk Then MyIp := MyIpAddr;
  Nm := FirstUser;
  If Nm = '' Then Nm := 'nom';
  Ad := OurAddr;
  DlgOpen(5, 'Informations de connexion', 600, 330);
  Lbl('Adresse de cet ordinateur : ' + Ad + '   (sur AWS : son IP publique)', 12, 12, 580);
  If CfgPwAuth Then S := 'permis' Else S := 'interdits (cl'#130's seulement)';
  Lbl('Port : ' + IStr(CfgPort) + '   comptes : ' + IStr(NUsers) + '   cl'#130's : ' + IStr(NKeys) + '   mots de passe : ' +
      S, 12, 30, 580);
  Lbl('Cl'#130' d''h'#147'te ecdsa-sha2-nistp256 (comparez-la '#133' la premi'#138're connexion) :', 12, 54, 580);
  If HostOk Then Lbl('  ' + HostFp, 12, 72, 580) Else Lbl('  cr'#130#130'e au premier d'#130'marrage du serveur', 12, 72, 580);
  Lbl('OpenSSH :   ssh -i ' + Nm + '.pem -p ' + IStr(CfgPort) + ' ' + Nm + '@' + Ad, 12, 100, 580);
  Lbl('PuTTY :     Host Name ' + Ad + ', Port ' + IStr(CfgPort) + ', Connection type SSH ;', 12, 124, 580);
  Lbl('            Connection > SSH > Auth > Credentials : ' + Nm + '.ppk', 12, 142, 580);
  Lbl('MobaXterm : Session > SSH, Remote host ' + Ad + ', username ' + Nm + ' ;', 12, 166, 580);
  Lbl('            Advanced SSH settings > Use private key : ' + Nm + '.pem', 12, 184, 580);
  Lbl('Fichier -> Exporter une cl'#130' d''acc'#138's cr'#130'e ' + Nm + '.pem, .ppk, .pub et .txt', 12, 212, 580);
  Lbl('(le fichier .txt reprend ces informations).', 12, 230, 580);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, 280, 110, 26, idCancel);
End;

{ 8 : interpreteur de commandes des sessions (table ShTab) }
Const
  idSh0 = 250;             { boutons radio : idSh0 + rang dans ShTab }
  idShD0 = 280;            { lignes de la description }
  idShClr = 290;           { case : vider "Programme libre" }

Var
  DlgSh : LongInt;

Function LblId(Id : LongInt; T : String; X, Y, W : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 18, Id);
  GrayBg(C);
  LblId := C;
End;

{ description de l'interpreteur I dans la boite ; un seul bouton radio
  coche (fait ici : PMWIN ne decoche pas toujours les autres boutons du
  groupe) }
Procedure ShellShow(I : LongInt);
Var K : LongInt;
Begin
  DlgSh := I;
  For K := 0 To NShells - 1 Do
    Dummy := WinSendMsg(WinWindowFromID(DlgCl, idSh0 + K), BM_SETCHECK, Ord(K = I), 0);
  SetCtl(idShD0, ShTab[I].Desc1);
  SetCtl(idShD0 + 1, ShTab[I].Desc2);
  SetCtl(idShD0 + 2, ShTab[I].Desc3);
  If ShellThere(I) Then
    SetCtl(idShD0 + 3, 'Session (ssh h'#147'te) : ' + ShellDrive + '\' + ShellLine(I))
  Else SetCtl(idShD0 + 3, 'Absent : ' + ShellDrive + '\' + ShTab[I].Exe + ' introuvable.');
  SetCtl(idShD0 + 4, 'ssh h'#147'te commande : ' + ShTab[I].Exe + ' ' + ShellSubst(ShTab[I].Exec, 'commande'));
End;

Procedure OpenShell;
Var K, Y, Gh, St, C : LongInt; S : String;
Begin
  Gh := NShells * 26 + 34;
  If CfgShell <> '' Then K := 34 Else K := 0;
  DlgOpen(8, 'Interpr'#130'teur de commandes', 520, Gh + 250 + K);
  Lbl('Programme lanc'#130' pour chaque nouvelle session SSH :', 12, 10, 496);
  GrayBg(Ctl(WC_STATIC, 'Interpr'#130'teurs', SS_GROUPBOX, 12, 36, 496, Gh, 0));
  For K := 0 To NShells - 1 Do
  Begin
    S := ShTab[K].Name;
    St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
    If K = 0 Then St := St Or WS_GROUP;
    If Not ShellThere(K) Then
    Begin
      S := S + '   (absent de ' + ShellDrive + '\)';
      St := (St And Not WS_TABSTOP) Or WS_DISABLED;
    End;
    C := Ctl(WC_BUTTON, S, St, 28, 58 + K * 26, 464, 22, idSh0 + K);
    GrayBg(C);
  End;
  Y := 36 + Gh + 10;
  GrayBg(Ctl(WC_STATIC, 'Description', SS_GROUPBOX, 12, Y, 496, 124, 0));
  For K := 0 To 4 Do
    If K < 3 Then Dummy := LblId(idShD0 + K, '', 24, Y + 20 + K * 18, 476)
    Else Dummy := LblId(idShD0 + K, '', 24, Y + 30 + K * 18, 476);
  ShellShow(CfgShIx);
  Y := Y + 132;
  If CfgShell <> '' Then
  Begin
    Lbl('Param'#138'tres -> Programme libre (' + Copy(CfgShell, 1, 24) + ') l''emporte.', 12, Y, 496);
    Dummy := CheckBox(idShClr, 'Le vider : utiliser l''interpr'#130'teur choisi', True, 12, Y + 26);
    Y := Y + 56;
  End
  Else
  Begin
    Lbl('Les sessions d'#130'j'#133' ouvertes gardent leur interpr'#130'teur.', 12, Y, 496);
    Y := Y + 22;
  End;
  Buttons(Y + 12);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idSh0 + CfgShIx));
End;

Procedure ShellOk;
Var I : LongInt;
Begin
  I := DlgSh;             { suit les clics (ShellShow) }
  If Not ShellThere(I) Then
  Begin
    Dummy := Ask(ShellDrive + '\' + ShTab[I].Exe + ' est introuvable : les sessions ne pourraient pas d'#130'marrer.',
                 'Interpr'#130'teur de commandes', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  CfgShIx := I;
  If CfgShell <> '' Then
    If Checked(idShClr) Then CfgShell := '';
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\SSHSRV.CFG.', 'Interpr'#130'teur de commandes', MB_OK Or MB_ICONERROR);
  LogMsg('Interpr'#130'teur des sessions : ' + ShTab[I].Name + '.');
  DlgClose;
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
  If N >= 90 Then PctColor := ClrGreen
  Else If N >= 75 Then PctColor := $B09000
  Else If N >= 55 Then PctColor := $D07000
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
  DlgOpen(7, 'Analyse de la s'#130'curit'#130' du Serveur SSH', 620, Y + 34);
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
  ArCmd('H|SSHSRV : couches SSH-2 (RFC 4251 '#133' 4254) et chemin d''une frappe au clavier');
  ArCmd('B|6|24|180|82|B|Client SSH|OpenSSH, PuTTY,|MobaXterm, Client|SSH d''OS/2-0|ssh nom@adresse');
  ArCmd('L|6|108|B|TCP, port 22 (r'#130'glable)');
  ArCmd('B|6|128|180|98|K|Fichiers C:\SSHSRV|SSHSRV.CFG r'#130'glages|SSHSRV.USR comptes|SSHSRV.AUT cl'#130's' +
    ' pub.|SSHSRV.KEY cl'#130' h'#147'te|SSHSRV.LOG journal');
  ArCmd('B|6|236|180|68|P|Fen'#136'tre PM|menus, panneau,|Param'#138'tres, comptes,|analyse s'#130'curit'#130);
  ArCmd('B|6|314|180|82|O|Noyau OS2KRNL|t'#131'ches, sessions,|KrnSesCtl 25 '#133' 29,|m'#130'moire, horloge,|al'#130'a' +
    ' (RDTSC)');
  ArCmd('Z|198|20|430|378|N|SSHSRV.EXE : t'#131'che serveur du programme');
  ArCmd('B|206|38|414|38|T|TCPIP32.DLL + pilote (E1000, PCNET, ENA, XENNET)|socket, listen, accept ' +
    '; recv/send non bloquants');
  ArCmd('B|206|84|414|68|B|Transport (RFC 4253)|SSH-2.0 seul ; paquet : longueur, remplissage, MAC|' +
    'curve25519-sha256 + kex-strict ; h'#147'te ECDSA P-256|aes128-gcm@openssh.com, aes128-ctr+hmac-' +
    'sha2-256');
  ArCmd('B|206|160|414|68|G|Authentification (RFC 4252)|password, keyboard-interactive : PBKDF2-SHA' +
    '-256|publickey : Ed25519, ECDSA P-256, RSA-SHA2-256/512|3 essais, 1 s d''attente, verrouill' +
    'age par adresse');
  ArCmd('B|206|236|414|53|M|Connexion (RFC 4254)|1 canal : pty-req, shell, exec, sftp, fen'#136'tres|r' +
    'efus'#130's : direct-tcpip, X11, agent ; SFTP : page 4');
  ArCmd('B|206|297|414|53|O|Pseudo-terminal du noyau (KrnSesCtl 25 '#133' 29)|'#130'cran de la session -> ANS' +
    'I + UTF-8 vers le canal|octets re'#135'us du canal -> touches de la session');
  ArCmd('B|206|358|414|38|K|CMD, BASH ou ZPSHELL (Options) dans sa session|ssh h'#147'te : interpr'#130'teur ; ' +
    'cmd : /C, -c ou -Command');
  ArCmd('D|N|412|76|412|84');
  ArCmd('D|N|412|152|412|160');
  ArCmd('D|N|412|228|412|236');
  ArCmd('D|N|412|289|412|297');
  ArCmd('D|N|412|350|412|358');
  ArCmd('D|B|186|57|206|57');
  ArCmd('A|K|186|176|196|176|196|194|206|194');
  ArCmd('A|K|186|150|194|150|194|120|206|120');
  ArCmd('D|P|186|270|198|270');
  ArCmd('A|O|186|340|202|340|202|323|206|323');
End;

Procedure ArPage2;
Begin
  ArCmd('H|'#144'change de cl'#130's curve25519-sha256 et chiffrement (RFC 4253, 5656, 8731)');
  ArCmd('B|20|22|144|18|B|Client SSH');
  ArCmd('B|468|22|144|18|N|SSHSRV (serveur)');
  ArCmd('V|B|92|40|396');
  ArCmd('V|N|540|40|396');
  ArCmd('N|4|50|1');
  ArCmd('L|100|44|K|SSH-2.0-OpenSSH_9.6 (version du client)');
  ArCmd('A|K|92|62|540|62');
  ArCmd('N|4|77|2');
  ArCmd('L|100|71|K|SSH-2.0-OS2Zero_SSHSRV_1.0 (SSH-1 refus'#130')');
  ArCmd('A|K|540|89|92|89');
  ArCmd('N|4|104|3');
  ArCmd('L|100|98|B|KEXINIT : listes, kex-strict-c, ext-info-c');
  ArCmd('A|B|92|116|540|116');
  ArCmd('N|4|131|4');
  ArCmd('L|100|125|N|KEXINIT : curve25519, ecdsa-p256, aes128-gcm/ctr');
  ArCmd('A|N|540|143|92|143');
  ArCmd('N|4|158|5');
  ArCmd('L|100|152|B|KEX_ECDH_INIT : Q_C (X25519, 32 octets)');
  ArCmd('A|B|92|170|540|170');
  ArCmd('N|4|185|6');
  ArCmd('L|100|183|G|K = X25519(d_S, Q_C) ; H = SHA-256(V,I,K_S,Q,K)');
  ArCmd('T|G|534|189|546|191');
  ArCmd('N|4|212|7');
  ArCmd('L|100|206|N|KEX_ECDH_REPLY : K_S, Q_S, signature ECDSA de H');
  ArCmd('A|N|540|224|92|224');
  ArCmd('N|4|239|8');
  ArCmd('L|100|237|B|client : v'#130'rifie la signature et l''empreinte SHA256');
  ArCmd('T|B|86|243|98|245');
  ArCmd('N|4|266|9');
  ArCmd('L|100|260|R|NEWKEYS ; s'#130'quences remises '#133' 0 (anti-Terrapin)');
  ArCmd('D|R|92|278|540|278');
  ArCmd('N|4|293|10');
  ArCmd('L|100|291|G|cl'#130's = SHA-256(K, H, "A".."F", id) : IV, AES, MAC');
  ArCmd('T|G|534|297|546|299');
  ArCmd('N|4|320|11');
  ArCmd('L|100|314|N|EXT_INFO server-sig-algs (Ed25519, ECDSA, RSA)');
  ArCmd('A|N|540|332|92|332');
  ArCmd('N|4|347|12');
  ArCmd('L|100|341|P|paquets AES-128-GCM ('#130'tiquette 16 o) ou CTR+HMAC');
  ArCmd('D|P|92|359|540|359');
  ArCmd('N|4|374|13');
  ArCmd('L|100|368|K|KEXINIT du client : nouvel '#130'change, nouvelles cl'#130's');
  ArCmd('D|K|92|386|540|386');
End;

Procedure ArPage3;
Begin
  ArCmd('H|Authentification (RFC 4252), canal de session (RFC 4254) et pseudo-terminal');
  ArCmd('B|6|24|200|52|B|USERAUTH_REQUEST|nom, ssh-connection,|m'#130'thode');
  ArCmd('B|222|24|196|52|R|Adresse verrouill'#130'e ?|oui : refus, coupure|(5 '#130'checs = 5 min)');
  ArCmd('B|434|24|192|52|K|Nom inconnu ?|m'#136'me calcul que pour|un nom connu');
  ArCmd('B|6|92|300|68|G|password / keyboard-interactive|PBKDF2-HMAC-SHA-256, sel 16 o,|20 000 tour' +
    's (SSHSRV.USR) ;|comparaison en temps constant');
  ArCmd('B|322|92|304|68|G|publickey|cl'#130' dans SSHSRV.AUT pour ce compte ?|sans signature : PK_OK ; ' +
    'puis v'#130'rifie|signature (id de session + requ'#136'te)');
  ArCmd('B|6|176|300|38|G|USERAUTH_SUCCESS|compteurs remis '#133' z'#130'ro, session');
  ArCmd('B|322|176|304|38|R|USERAUTH_FAILURE|1 s d''attente ; 3 essais puis coupure');
  ArCmd('A|B|104|76|104|92');
  ArCmd('A|B|206|50|222|50');
  ArCmd('A|K|418|50|434|50');
  ArCmd('A|B|104|76|104|84|474|84|474|92');
  ArCmd('A|G|156|160|156|176');
  ArCmd('A|R|474|160|474|176');
  ArCmd('Z|4|224|624|174|O|Canal de session');
  ArCmd('B|12|244|196|68|M|CHANNEL_OPEN|"session", fen'#136'tre|et paquet maximal ;|pty-req (TERM, cols)');
  ArCmd('B|222|244|196|68|M|shell ou exec|KrnSesCtl 25 : session|CMD, BASH ou ZPSHELL|(/C, -c ou -Command)');
  ArCmd('B|432|244|188|68|K|Fin|exit-status, EOF,|CLOSE ; KrnSesCtl 28 ;|inactivit'#130' : coupure');
  ArCmd('B|12|326|296|68|O|Sortie (serveur -> client)|KrnSesCtl 26 : '#130'cran de la session|-> diff'#130're' +
    'nces -> ANSI + UTF-8|-> CHANNEL_DATA (dans la fen'#136'tre)');
  ArCmd('B|324|326|296|68|O|Entr'#130'e (client -> serveur)|CHANNEL_DATA -> s'#130'quences ANSI,|fl'#138'ches, F1-' +
    'F12, UTF-8 -> touches|-> KrnSesCtl 27 ; window-change|-> KrnSesCtl 33 (taille)');
  ArCmd('A|M|208|278|222|278');
  ArCmd('A|K|418|278|432|278');
  ArCmd('A|O|320|312|320|318|160|318|160|326');
  ArCmd('A|O|320|312|320|318|472|318|472|326');
End;

{ 4 : sous-systeme SFTP (demande 393) }
Procedure ArPage4;
Begin
  ArCmd('H|Sous-syst'#138'me SFTP v3 (draft-ietf-secsh-filexfer-02) : les fichiers d''OS/2');
  ArCmd('B|6|24|200|68|B|Client SFTP|sftp, scp (OpenSSH 9),|WinSCP, FileZilla,|paramiko...');
  ArCmd('B|222|24|404|68|M|Canal de session (RFC 4254 6.5)|subsystem "sftp" (les autres : refus'#130's) ;|fen'#136'tre 256 Ko, CHANNEL_DATA de 16 Ko ;|Sftp=0 (Param'#138'tres) : sftp refus'#130);
  ArCmd('B|6|108|300|111|G|Requ'#138'tes (InQ)|INIT -> VERSION 3 + extensions|OPEN, READ (32 Ko), WRITE (128 Ko),|CLOSE, STAT, LSTAT, FSTAT,|SETSTAT, FSETSTAT, OPENDIR, READDIR,|REMOVE, MKDIR, RMDIR, REALPATH,|RENAME, posix-rename, fsync');
  ArCmd('B|322|108|304|111|O|R'#130'ponses (SfOut, 72 Ko)|STATUS : OK, EOF, NO_SUCH_FILE,|PERMISSION_DENIED, FAILURE,|BAD_MESSAGE, OP_UNSUPPORTED|HANDLE, DATA, NAME (ls -l), ATTRS|EXTENDED_REPLY : statvfs, limits|READLINK, SYMLINK : OP_UNSUPPORTED');
  ArCmd('B|6|236|300|96|T|Chemins (UTF-8 <-> page 850)|/ : liste des unit'#130's (C, D...)|/C/OS2/X.TXT = C:\OS2\X.TXT|relatif : SftpHome= (d'#130'faut C:\)|.. jamais au-dessus de /');
  ArCmd('B|322|236|304|96|R|Droits|compte : m'#136'me acc'#138's que CMD.EXE|SftpReadOnly=1 : PERMISSION_DENIED|SSHSRV.KEY, USR, AUT, CFG : refus|journal : bilan, jamais les donn'#130'es');
  ArCmd('B|6|348|620|48|K|DOSCALLS : DosOpen, DosRead, DosWrite, DosFindFirst, DosMove...|IFS du noyau : HPFS, FAT32, NTFS, CD-ROM, D: en m'#130'moire (FSD de IFS=)');
  ArCmd('D|N|206|58|222|58');
  ArCmd('A|M|424|92|424|100|156|100|156|108');
  ArCmd('A|G|306|164|322|164');
  ArCmd('A|O|560|108|560|92');
  ArCmd('A|T|156|219|156|236');
  ArCmd('A|R|474|219|474|236');
  ArCmd('D|K|156|332|156|348');
  ArCmd('D|K|474|332|474|348');
End;

Procedure ArPage(N : LongInt);
Begin
  Case N Of
    1 : ArPage1;
    2 : ArPage2;
    3 : ArPage3;
    4 : ArPage4;
  End;
End;

Function ArTabName(N : LongInt) : String;
Begin
  ArTabName := '';
  Case N Of
    1 : ArTabName := '1. Couches';
    2 : ArTabName := '2. Cl'#130's';
    3 : ArTabName := '3. Session';
    4 : ArTabName := '4. SFTP';
  End;
End;

Const
  ArPages = 4;
  ArTabW = 120;             { largeur d'un onglet (4 onglets et Fermer) }
  ArTabDx = 126;


Procedure ArPaint;
Var K, X : LongInt;
Begin
  ArFill(0, 0, ArW, ArClientH, $CCCCCC);
  ArPage(ArCur);
  { onglet courant : trait sous le bouton }
  For K := 1 To ArPages Do
  Begin
    X := 6 + (K - 1) * ArTabDx;
    If K = ArCur Then ArFill(X, ArBtnY - 4, X + ArTabW, ArBtnY - 1, $000080);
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
                             6 + (K - 1) * ArTabDx, ArClientH - ArBtnY - 26, ArTabW, 26, ArClient, HWND_TOP, K, 0, 0);
  Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z('Fermer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           ArW - 104, ArClientH - ArBtnY - 26, 98, 26, ArClient, HWND_TOP, 99, 0, 0);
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
    WM_CONTROL :
      If (DlgKind = 8) And ((Mp1 And $FFFF) >= idSh0) And ((Mp1 And $FFFF) < idSh0 + NShells) And
         (((Mp1 Shr 16) And $FFFF) = BN_CLICKED) Then ShellShow((Mp1 And $FFFF) - idSh0)
      Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : SettingsOk;
            2 : DlgClose;
            3 : AccountOk;
            4 : KeyNewOk;
            5 : DlgClose;
            6 : KeyImportOk;
            7 : DlgClose;
            8 : ShellOk;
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
            If (DlgKind = 3) Or (((DlgKind = 4) Or (DlgKind = 6)) And DlgBack) Then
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
        idKey, idKeyImp :
          Begin
            Nm := SelUser;
            If Nm <> '' Then
            Begin
              DlgClose;
              DlgBack := True;
              If (Mp1 And $FFFF) = idKey Then OpenKeyNew(Nm) Else OpenKeyImport(Nm);
            End;
          End;
        idKeyDel :
          Begin
            Nm := SelUser;
            If (Nm <> '') And (KeysOf(Nm) > 0) Then
              If Ask('Retirer les ' + IStr(KeysOf(Nm)) + ' cl'#130'(s) d''acc'#138's de ' + Nm + ' ? Les fichiers .pem et .ppk ' +
                     'ne donneront plus acc'#138's.', 'Utilisateurs', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              Begin
                KeysDropUser(Nm);
                FillUsers;
              End;
          End;
      End;
    WM_CLOSE :
      Begin
        If DlgKind <> 1 Then SecBack := False;
        If (DlgKind = 3) Or (((DlgKind = 4) Or (DlgKind = 6)) And DlgBack) Then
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
  S := DataDir + '\SSHSRV.LOG';
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Dummy := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z('C:\NOTEPAD.EXE'));
End;

{ le texte de l'aide depasse 255 caracteres (taille d'une chaine) : il
  est assemble morceau par morceau dans HelpBuf }
Var
  HelpBuf : Array[0..1535] Of Byte;
  HelpLen : LongInt;

Procedure HelpAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < 1534 Then
    Begin
      HelpBuf[HelpLen] := Ord(S[K]);
      Inc(HelpLen);
    End;
  HelpBuf[HelpLen] := 0;
End;

Procedure Help;
Begin
  HelpLen := 0;
  HelpAdd('Le Serveur SSH donne la ligne de commande d''OS/2-0 (CMD.EXE, Bash ou Zero PowerSheller) '#133' un client SSH ');
  HelpAdd('(OpenSSH, PuTTY, Client SSH d''OS/2-0...) sur le port ' + IStr(CfgPort) + '.'#10#10);
  HelpAdd('1. Utilisateurs -> Ajouter un utilisateur (mot de passe de 8 caract'#138'res au moins).'#10);
  HelpAdd('2. Serveur -> D'#130'marrer (ou SSHSRV /START ; Options -> D'#130'marrer avec OS/2).'#10);
  HelpAdd('3. Sur le client : ssh nom@adresse (ssh nom@adresse commande : CMD.EXE /C).'#10);
  HelpAdd('4. Cl'#130's d''acc'#138's : Fichier -> Exporter (.pem, .ppk pour le client) ou Importer (.pem, .ppk, .pub).'#10);
  HelpAdd('5. Options -> Interpr'#130'teur de commandes : OS/2 Plein '#130'cran (CMD.EXE, par d'#130'faut) ou Bash ');
  HelpAdd('(BASH.EXE -l ; ssh nom@adresse commande : BASH.EXE -c) ou Zero PowerSheller plein '#130'cran ');
  HelpAdd('(ZPSHELL.EXE ; ssh nom@adresse commande : ZPSHELL.EXE -NoLogo -Command).'#10);
  HelpAdd('6. Fichiers : sftp nom@adresse (ou scp, WinSCP, FileZilla) : /C/OS2/... = C:\OS2\..., / = les unit'#130's ');
  HelpAdd('(Param'#138'tres : SFTP activ'#130', lecture seule, dossier de d'#130'part).'#10#10);
  HelpAdd('Tout est chiffr'#130' (SSH-2 seulement). A la premi'#138're connexion, comparez l''empreinte de la cl'#130);
  HelpAdd(' d''h'#147'te avec celle affich'#130'e ici. Param'#138'tres : SSHSRV /? ; journal : SSHSRV.LOG.'#10#10);
  HelpAdd('SSHSRV /STATUS (ligne de commande) dit si un Serveur SSH tourne et s''il r'#130'pond (code 0 en ');
  HelpAdd('service, 1 en cours sans service SSH, 2 pas en cours).');
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@HelpBuf), Z2('Aide'), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

{ remplacer la cle d'hote (cle compromise) : serveur arrete }
Procedure NewHostKey;
Begin
  If SrvRun Then
  Begin
    Dummy := Ask('Arr'#136'tez d''abord le serveur (Serveur -> Arr'#136'ter).', 'Cl'#130' d''h'#147'te', MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If Ask('Cr'#130'er une nouvelle cl'#130' d''h'#147'te ? Les clients verront une autre empreinte (OpenSSH : ' +
         'ssh-keygen -R adresse pour oublier l''ancienne).', 'Cl'#130' d''h'#147'te', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  Dummy := Ord(PDelete(DataDir + '\SSHSRV.KEY'));
  HostOk := False;
  If HostKeyLoad Then
    Dummy := Ask('Nouvelle empreinte : ' + HostFp, 'Cl'#130' d''h'#147'te', MB_OK Or MB_ICONINFO)
  Else Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\SSHSRV.KEY.', 'Cl'#130' d''h'#147'te', MB_OK Or MB_ICONERROR);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
     Begin
      { etat pour SSHSRV /STATUS (battement de coeur) }
      StaSync(False);
      { fenetre Architecture ouverte : rien a rafraichir (sinon PM redessine
        aussi les schemas a chaque seconde) }
      If ArFrame = 0 Then
      Begin
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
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
          cmKeyNew :
            Begin
              DlgBack := False;
              OpenKeyNew(FirstUser);
            End;
          cmKeyImp :
            Begin
              DlgBack := False;
              OpenKeyImport(FirstUser);
            End;
          cmInfo : OpenInfo;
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
          cmShell : OpenShell;
          cmNewKey : NewHostKey;
          cmHelp : Help;
          cmArch : ArOpen('Architecture du Serveur SSH', MainFr, MainCl);
          cmAbout :
            Dummy := Ask('Serveur SSH d''OS/2-0, version ' + AppVer + '.'#10 +
              'SSH-2 : curve25519-sha256, ecdsa-sha2-nistp256, aes128-gcm/ctr, hmac-sha2-256, ' +
              #130'crit en Pascal (OS2PC).', 'A propos',
              MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If SessOn Then
          If Ask('Une session est ouverte (' + SessUser + '). Arr'#136'ter le serveur et quitter ?',
                 'Serveur SSH', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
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
  Dummy := WinRegisterClass(Hab, Z('SshSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SshSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; SecBack := False;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SshSrvMain'),
                               Z2('Serveur SSH'), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmKeyNew, '~Exporter une cl'#130' d''acc'#138's (.pem, .ppk)...');
  MAdd(cmKeyImp, '~Importer une cl'#130' d''acc'#138's (.pem, .ppk, .pub)...');
  MAdd(0, '');
  MAdd(cmInfo, 'I~nformations de connexion...');
  MAdd(0, '');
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
  MAdd(cmShell, '~Interpr'#130'teur de commandes...');
  MAdd(0, '');
  MAdd(cmNewKey, '~Nouvelle cl'#130' d''h'#147'te...');
  MSubEnd;
  MSubBegin(304, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur SSH');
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
  If Not HostOk Then Dummy := Ord(HostKeyLoad);
  If OptStart Then
  Begin
    SrvPort := CfgPort;
    If OptPort > 0 Then SrvPort := OptPort;
    StartServer;
  End;
  MenuState;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopServer;
  StaDone;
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

{ instance de SSHSRV (autre que celle-ci) qui ecoute, d'apres le bloc
  d'etat de SSHSRV /STATUS ; Only <> 0 : seulement ce PID }
Function ListenPid(Only : LongInt; Var Port : LongInt) : LongInt;
Var B : PStaBlock; K : LongInt; Nm : String;
Begin
  ListenPid := 0; Port := 0;
  B := Nil;
  If DosGetNamedSharedMem(LongInt(@B), Z(StaName), 1) <> 0 Then Exit;
  If B = Nil Then Exit;
  If (B^.Magic <> StaMagic) Or (B^.Version <> StaVer) Or (B^.Rsv1 <> SizeOf(TStaBlock)) Then Exit;
  For K := 0 To StaSlots - 1 Do
    If (B^.Slot[K].Pid <> 0) And (B^.Slot[K].Pid <> MyPid) And (B^.Slot[K].State = StListen) And
       ((Only = 0) Or (B^.Slot[K].Pid = Only)) Then
      If PidAlive(B^.Slot[K].Pid, Nm) Then
        If (Nm = '') Or (Pos('SSHSRV', UpStr(Nm)) > 0) Then
        Begin
          ListenPid := B^.Slot[K].Pid;
          Port := B^.Slot[K].Port;
          Exit;
        End;
End;

{ SSHSRV /START tape a une invite (demande 279) : lancer le serveur
  detache et rendre la main (voir l'en-tete) ; rend False quand ce
  processus doit ouvrir lui-meme la fenetre (RUN= de CONFIG.SYS avant le
  bureau, instance deja detachee) }
Function DetachStart : Boolean;
Var Args : Array[0..599] Of Byte; Res : Array[0..1] Of LongInt; Fail : Array[0..259] Of Byte;
    P, K, R, Pid, Port, T0 : LongInt; Exe, Prm, A : String;
Begin
  DetachStart := False;
  If (Not OptStart) Or OptDetached Then Exit;
  { Presentation Manager pas encore la : RUN= de CONFIG.SYS }
  If KSesCtl(10, 0, 0) < 0 Then Exit;
  DetachStart := True;
  OptExit := 0;
  Pid := ListenPid(0, Port);
  If Pid <> 0 Then
  Begin
    WriteLn('Le serveur SSH d''OS2-Zero est d'#130'j'#133' en marche (PID ', Pid, ', port ', Port, ').');
    Exit;
  End;
  Exe := ParamStr(0);
  If Exe = '' Then Exe := 'SSHSRV.EXE';
  Prm := '';
  For K := 1 To ParamCount Do
  Begin
    A := ParamStr(K);
    If (Pos(' ', A) > 0) And (A[1] <> '"') Then A := '"' + A + '"';
    If Length(Prm) + Length(A) < 200 Then Prm := Prm + A + ' ';
  End;
  Prm := Prm + '/DETACHED';
  P := 0;
  For K := 1 To Length(Exe) Do
  Begin
    Args[P] := Ord(Exe[K]); Inc(P);
  End;
  Args[P] := 0; Inc(P);
  For K := 1 To Length(Prm) Do
  Begin
    Args[P] := Ord(Prm[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@Fail), 260, 4, LongInt(@Args), 0, LongInt(@Res), Z(Exe));
  If R <> 0 Then
  Begin
    WriteLn('SSHSRV : impossible de lancer le serveur en arri'#138're-plan (erreur ', R, ').');
    OptExit := 1;
    Exit;
  End;
  { attendre qu'il ecoute (reseau, cle d'hote creee au premier demarrage) }
  T0 := PTicks;
  Repeat
    PSleep(250);
    Pid := ListenPid(Res[0], Port);
  Until (Pid <> 0) Or (PTicks - T0 > 20000);
  If Pid <> 0 Then
    WriteLn('Serveur SSH d'#130'marr'#130' en arri'#138're-plan (PID ', Pid, ', port ', Port, ').')
  Else
  Begin
    WriteLn('Serveur SSH lanc'#130' (PID ', Res[0], ') ; il n'''#130'coute pas encore (SSHSRV /STATUS, SSHSRV.LOG).');
    OptExit := 1;
  End;
End;
{$ENDIF}


BEGIN
  CoreInit;
  ParseArgs;
  If OptQuit Then Halt(OptExit);
  SrvPort := CfgPort;
  If OptPort > 0 Then SrvPort := OptPort;
  SrvStop := False;
  {$IFDEF OS2PC}
  { tape a une invite : serveur detache, l'invite revient (demande 279) }
  If DetachStart Then Halt(OptExit);
  { lance par CONFIG.SYS avant le bureau : attendre Presentation Manager }
  If OptStart Then WaitDesktop;
  { bloc d'etat (SSHSRV /STATUS) : des l'ouverture de la fenetre }
  StaOpen;
  StaSync(True);
  RunWindow;
  StaDone;
  Dummy := 0;
  {$ELSE}
  StaOpen;
  ServerLoop;
  StaDone;
  If SrvMsg <> '' Then WriteLn('SSHSRV : ', SrvMsg);
  {$ENDIF}
END.
