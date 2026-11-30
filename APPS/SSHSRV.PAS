{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: Serveur SSH (SSH-2, port 22) d'OS/2-0 : une ligne de
                commande CMD.EXE d'OS/2-0 depuis un client SSH (OpenSSH,
                PuTTY, Client SSH d'OS/2-0...), toujours chiffree et
                authentifiee par un nom d'utilisateur et un mot de passe.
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
    SSHSRV /PORT:n        port d'ecoute (22 par defaut), pour cette fois ;
    SSHSRV /MIN           fenetre reduite (avec /START) ;
    SSHSRV /ADDUSER:nom /PASSWORD:motdepasse
                          cree ou change un utilisateur puis quitte ;
    SSHSRV /DELUSER:nom   supprime un utilisateur puis quitte ;
    SSHSRV /SELFTEST      verifie SHA-256, HMAC, PBKDF2, AES, GCM, X25519
                          et P-256 (resultat sur la sortie) ;
    SSHSRV /?             aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est une tache du programme et s'arrete avec lui.

  Session : le programme CMD.EXE (CMD.PAS) d'OS/2-0 dans un
  pseudo-terminal du noyau (KrnSesCtl 25 a 29 : ecran traduit en
  sequences ANSI et UTF-8, touches du client rendues au clavier de la
  session) ; "ssh hote commande" lance CMD.EXE /C commande.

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
    - 3 essais par connexion, une seconde d'attente apres un echec,
      verrouillage d'une adresse apres 5 echecs (5 minutes), 60 s pour
      s'authentifier, deconnexion apres 30 minutes d'inactivite
      (reglables) ;
    - pas de redirection de ports, d'agent ni de X11 (refuses) ;
    - toutes les longueurs recues sont verifiees avant usage ; une seule
      session a la fois ; journal SSHSRV.LOG.

  Fichiers : C:\SSHSRV\SSHSRV.CFG (reglages), SSHSRV.USR (comptes),
  SSHSRV.KEY (cle d'hote), SSHSRV.LOG ; D:\SSHSRV si C: n'est pas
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
  MyIpAddr := SockHostId;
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

{ ==================================================================== }
{ Reglages, comptes, journal                                            }
{ ==================================================================== }

Const
  PwIter = 20000;           { tours de PBKDF2 des nouveaux mots de passe }

Var
  DataDir : String[79];
  CfgPort, CfgIdleMin, CfgMaxFail, CfgLockMin, CfgTries, CfgGrace : LongInt;
  CfgLog : Boolean;
  CfgShell : String[79];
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
  CfgLog := True; CfgShell := '';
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
  HaveSid, Strict, KexSent, KexSkip : Boolean;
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
  InQ : Array[0..LocWinSz + 1023] Of Byte;
  InLen : LongInt;
  OutB : Array[0..16383] Of Byte;
  { etat pour la fenetre }
  SessOn, KickNow : Boolean;
  SessUser : String[32];
  SessClient, SessCipher, SessProg, SessWhy : String[80];
  SessIp, SessT0, SessIn, SessOut, SessStart : LongInt;
  PendSock, PendIp : LongInt;
  StatConn, StatFail, StatRefused : LongInt;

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
    If Not HaveSid Then Strict := Choose(O, N, 'kex-strict-c-v00@openssh.com') <> '';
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
  OStrS('password,keyboard-interactive');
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
  If PBad Or GLong Or (N <> 1) Then AuthResult(KbdUser, False, 'clavier interactif')
  Else AuthResult(KbdUser, UserCheck(KbdUser, Pw), 'clavier interactif');
  FillChar(Pw, SizeOf(Pw), 0);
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

Function StartProg(Cmd : String) : Boolean;
Var L, Sh : String;
Begin
  StartProg := False;
  If PtyOn Then Exit;
  Sh := CfgShell;
  {$IFDEF OS2PC}
  If Cmd = '' Then L := Sh
  Else
  Begin
    If Sh = '' Then Sh := 'CMD.EXE';
    If Length(Cmd) > 230 Then Exit;
    L := Sh + ' /C ' + Cmd;
  End;
  {$ELSE}
  L := Cmd;
  {$ENDIF}
  PtyOn := PtyStart(L, 'SSH ' + SessUser + ' (' + IpStr(SessIp) + ')');
  If Cmd = '' Then
  Begin
    {$IFNDEF OS2PC}
    If Sh = '' Then Sh := '/bin/sh';
    {$ENDIF}
    If Sh = '' Then SessProg := 'CMD.EXE' Else SessProg := Sh;
  End
  Else SessProg := Clean(Cmd);
  If PtyOn Then
  Begin
    If Cmd = '' Then LogMsg('Session de ' + SessUser + ' : ' + SessProg + '.')
    Else LogMsg('Commande de ' + SessUser + ' : ' + SessProg);
  End
  Else LogMsg('Impossible de lancer ' + SessProg + ' pour ' + SessUser + '.');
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
    Ok := True;
  End;
  { env, subsystem (sftp), x11-req, auth-agent-req, signal... : refuses }
  If WantR <> 0 Then
  Begin
    If Ok Then OInit(99) Else OInit(100);
    OU32(ChPeer);
    Dummy := Ord(OSend);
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

{ entrees vers le programme, sorties vers le client }
Procedure Pump;
Var K, N : LongInt;
Begin
  If (Not ChOpen) Or ChCloseOut Or Not PtyOn Then Exit;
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
  Inc(StatRefused);
  B := 'SSH-2.0-OS2Zero_SSHSRV busy' + Crlf;
  Dummy := PSend(S, @B[1], Length(B));
  PSockClose(S);
  LogMsg('Refus de ' + IpStr(Ip) + ' : une session est d'#130'j'#133' ouverte.');
End;

Procedure RefuseExtra;
Var S, Ip : LongInt;
Begin
  If SrvListen < 0 Then Exit;
  If Authed And (PendSock >= 0) Then
  Begin
    Busy(PendSock, PendIp);
    PendSock := -1;
  End;
  If PWait(SrvListen, False, 0) Then
  Begin
    S := PAccept(SrvListen, Ip);
    If S >= 0 Then
    Begin
      If Authed Or (PendSock >= 0) Then Busy(S, Ip)
      Else
      Begin
        PendSock := S; PendIp := Ip;
      End;
    End;
  End;
  If (PendSock >= 0) And (Not Authed) And (Not Quit) And (PTicks - SessStart > 10000) Then
  Begin
    LogMsg('Connexion de ' + IpStr(SessIp) + ' non authentifi'#130'e remplac'#130'e par ' + IpStr(PendIp) + '.');
    SshDisconnect(2, 'Connexion remplacee');
  End;
End;

Procedure SshSession(S, Ip : LongInt);
Var W : LongInt; B : String;
Begin
  SSock := S; SessIp := Ip;
  RxLen := 0; TFail := False; TEof := False; TErr := '';
  RdSeq := 0; WrSeq := 0; RdMode := 0; WrMode := 0;
  HaveSid := False; Strict := False; KexSent := False; KexSkip := False; NKex := 0;
  Authed := False; SvcOk := False; KbdWait := False; Quit := False; AuthTries := 0;
  ChOpen := False; ChWas := False; ChCloseOut := False; PtyOn := False; PtyH := -1;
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
      SessClient := Clean(Copy(VC, 9, 50));
      SendKexInit;
      { premier paquet du client : son KEXINIT (echange strict) }
      If PktRecv Then
      Begin
        If Pk[0] <> 20 Then SshFail('KEXINIT attendu')
        Else If Not DoKex Then SshFail(TErr);
      End;
    End;
  If TFail Then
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
      If PtyOn Then W := 15 Else W := 200;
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
  If Not HostOk Then
    If Not HostKeyLoad Then
    Begin
      SrvMsg := 'cl'#130' d''h'#147'te illisible (' + DataDir + '\SSHSRV.KEY)';
      LogMsg('Cl'#130' d''h'#147'te illisible : ' + DataDir + '\SSHSRV.KEY.');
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
  LogMsg('Serveur d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ' (SSH-2 chiffr'#130', ' + IStr(NUsers) +
         ' compte(s), cl'#130' ' + HostFp + ').');
  PendSock := -1;
  While Not SrvStop Do
  Begin
    If (PendSock >= 0) Or PWait(L, False, 300) Then
    Begin
      If PendSock >= 0 Then
      Begin
        S := PendSock; Ip := PendIp;
        PendSock := -1;
      End
      Else S := PAccept(L, Ip);
      If S >= 0 Then
      Begin
        RandStir(Ip);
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
          SshSession(S, Ip);
          SrvBusy := False;
        End;
        PSockClose(S);
        SSock := -1;
      End;
    End;
  End;
  If PendSock >= 0 Then PSockClose(PendSock);
  PendSock := -1;
  PSockClose(L);
  SrvListen := -1;
  SrvRun := False;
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
    X, Y : TB32;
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
  WriteLn('SSHSRV : ', Ok, '/', N, ' essais reussis');
End;

Procedure Usage;
Begin
  WriteLn('SSHSRV ', AppVer, ' - Serveur SSH d''OS/2-0 (SSH-2, toujours chiffre)');
  WriteLn;
  WriteLn('  SSHSRV                 fenetre du serveur');
  WriteLn('  SSHSRV /START          serveur demarre tout de suite (CONFIG.SYS : RUN=)');
  WriteLn('  SSHSRV /PORT:n         port d''ecoute (defaut 22)');
  WriteLn('  SSHSRV /MIN            fenetre reduite (avec /START)');
  WriteLn('  SSHSRV /ADDUSER:nom /PASSWORD:motdepasse   creer ou changer un compte');
  WriteLn('  SSHSRV /DELUSER:nom    supprimer un compte');
  WriteLn('  SSHSRV /SELFTEST       essais des algorithmes');
  WriteLn('  SSHSRV /?              cette aide');
  WriteLn;
  WriteLn('Chiffrement : curve25519-sha256, aes128-gcm ou aes128-ctr + hmac-sha2-256,');
  WriteLn('cle d''hote ecdsa-sha2-nistp256. Mot de passe : 8 caracteres au moins,');
  WriteLn('lettres et chiffres. Session : CMD.EXE (ssh hote commande : CMD.EXE /C).');
End;

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptPort : LongInt;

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
  If Act = 1 Then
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
  cmQuit = 100; cmStart = 110; cmStop = 111; cmKick = 112; cmSettings = 113;
  cmUsers = 120; cmAddUser = 121; cmAuto = 130; cmLog = 131; cmNewKey = 132; cmHelp = 140; cmAbout = 141;
  idOk = 200; idCancel = 201; idAdd = 202; idPw = 203; idDel = 204; idList = 205;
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
  Txt(Hps, 20, 82, 'SSH-2 chiffr'#130' (curve25519, AES-128, HMAC-SHA-256), mot de passe exig'#130, 0);
  If HostOk Then
  Begin
    Txt(Hps, 20, 100, 'Cl'#130' d''h'#147'te ECDSA P-256 (empreinte, comme OpenSSH) :', ClrDark);
    Txt(Hps, 20, 118, HostFp, ClrDark);
  End
  Else Txt(Hps, 20, 100, 'Cl'#130' d''h'#147'te : cr'#130#130'e au premier d'#130'marrage du serveur', ClrDark);
  S := 'Comptes : ' + IStr(NUsers);
  If NUsers = 0 Then S := S + ' (Utilisateurs -> Ajouter : aucune connexion possible sans compte)';
  If AutoStartOn Then S := S + '   D'#130'marrage avec OS/2 : oui' Else S := S + '   D'#130'marrage avec OS/2 : non';
  Txt(Hps, 20, 136, S, 0);
  { session }
  Groove(Hps, 8, 170, W - 8, 242, 'Session');
  If SessOn Then
  Begin
    Txt(Hps, 20, 186, SessUser + ' depuis ' + IpStr(SessIp) + ' (' + Copy(SessClient, 1, 24) + ') : ' +
        Copy(SessProg, 1, 20), 0);
    Txt(Hps, 20, 204, 'Dur'#130'e : ' + Ago(PTicks - SessT0) + '   envoy'#130's : ' + Octets(SessOut) + '   re'#135'us : ' +
        Octets(SessIn), 0);
    Txt(Hps, 20, 222, 'Chiffrement : ' + SessCipher, ClrDark);
  End
  Else Txt(Hps, 20, 186, 'Aucune session.', ClrDark);
  { compteurs et journal }
  Groove(Hps, 8, 256, W - 8, PaintH - 8, 'Journal');
  Txt(Hps, 20, 272, 'Connexions : ' + IStr(StatConn) + '   authentifications refus'#130'es : ' + IStr(StatFail) +
      '   autres refus : ' + IStr(StatRefused), 0);
  Y := 292;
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
  DlgOpen(1, 'Param'#138'tres du serveur SSH', 560, 380);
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
  Lbl('Programme de la session (vide : CMD.EXE) :', 12, 194, 340);
  Dummy := Entry(idE0 + 6, CfgShell, 360, 194, 186, 0);
  Dummy := CheckBox(idChk0, 'Journal des connexions (SSHSRV.LOG)', CfgLog, 12, 228);
  Dummy := CheckBox(idChk0 + 1, 'D'#130'marrer le serveur avec OS/2 (CONFIG.SYS)', AutoStartOn, 12, 256);
  Lbl('Chiffrement toujours actif : SSH-2 seulement, jamais en clair.', 12, 286, 540);
  Lbl('Un changement de port red'#130'marre le serveur.', 12, 308, 540);
  Buttons(342);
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
  For K := 0 To NUsers - 1 Do Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(UName[K]));
  If NUsers > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenUsers;
Begin
  DlgOpen(2, 'Utilisateurs du Serveur SSH', 440, 260);
  Lbl('Comptes autoris'#130's '#133' se connecter :', 12, 10, 300);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 250, 170, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 274, 36, 150, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Mot de passe...', BS_PUSHBUTTON Or WS_TABSTOP, 274, 68, 150, 26, idPw);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 274, 100, 150, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 274, 180, 150, 26, idCancel);
  Lbl('PBKDF2-SHA-256 sal'#130' (pas de mot de passe en clair).', 12, 222, 420);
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
        Dummy := WinEndPaint(Hps);
      End;
    WM_CHAR : DlgKey(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : SettingsOk;
            2 : DlgClose;
            3 : AccountOk;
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

Procedure Help;
Begin
  Dummy := Ask('Le Serveur SSH donne la ligne de commande CMD.EXE d''OS/2-0 '#133' un client SSH ' +
    '(OpenSSH, PuTTY, Client SSH d''OS/2-0...) sur le port ' + IStr(CfgPort) + '.'#10#10 +
    '1. Utilisateurs -> Ajouter un utilisateur (mot de passe de 8 caract'#138'res au moins).'#10 +
    '2. Serveur -> D'#130'marrer (ou SSHSRV /START ; Options -> D'#130'marrer avec OS/2).'#10 +
    '3. Sur le client : ssh nom@adresse (ssh nom@adresse commande : CMD.EXE /C).'#10#10 +
    'Tout est chiffr'#130' (SSH-2 seulement). A la premi'#138're connexion, comparez l''empreinte de la cl'#130 +
    ' d''h'#147'te avec celle affich'#130'e ici. Param'#138'tres : SSHSRV /? ; journal : SSHSRV.LOG.', 'Aide',
    MB_OK Or MB_ICONINFO);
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
          cmUsers : OpenUsers;
          cmAddUser : OpenAccount('');
          cmAuto :
            If Not SetAutoStart(Not AutoStartOn) Then
              Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Options', MB_OK Or MB_ICONERROR);
          cmLog : OpenLog;
          cmNewKey : NewHostKey;
          cmHelp : Help;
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
  MainCl := 0; DlgFr := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SshSrvMain'),
                               Z2('Serveur SSH'), 0, 0, 0, LongInt(@MainCl));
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
  MSubEnd;
  MSubBegin(302, '~Utilisateurs');
  MAdd(cmUsers, '~G'#130'rer les utilisateurs...');
  MAdd(cmAddUser, '~Ajouter un utilisateur...');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MAdd(cmLog, 'Afficher le ~journal');
  MAdd(0, '');
  MAdd(cmNewKey, '~Nouvelle cl'#130' d''h'#147'te...');
  MSubEnd;
  MSubBegin(304, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur SSH');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(640, CX); H := MinI(460, CY - 40);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  If OptMin Then Fl := Fl Or SWP_MINIMIZE;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], Fl);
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
  If SrvMsg <> '' Then WriteLn('SSHSRV : ', SrvMsg);
  {$ENDIF}
END.
