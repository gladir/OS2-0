{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: DNSSRV - Serveur DNS d'OS2-Zero (dossier Outils reseau) :
                repond aux requetes DNS du reseau (RFC 1035, UDP et TCP,
                port 53) pour ses zones locales (A, NS, CNAME, SOA, PTR,
                MX, TXT ; zone inverse in-addr.arpa construite d'apres
                les adresses), sert aussi les noms du fichier HOSTS et
                relaie les autres noms vers les serveurs DNS amont
                (IP_DNS, IP_DNS2) avec un cache ; fenetre de Presentation
                Manager (enregistrements, requetes, journal,
                statistiques).
}

Program DnsSrv;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\DNSSRV.PAS DNSSRV.EXE

  Serveur DNS d'OS2-Zero (groupe Outils reseau du bureau). Tout le code
  est ici : le protocole DNS, le fichier des zones, le relais, le cache
  et la fenetre de PM.

    DNSSRV               fenetre du serveur (menus deroulants d'OS/2) ; le
                         serveur demarre avec la fenetre ;
    DNSSRV /START        la meme fenetre, lancee par la ligne RUN= de
                         CONFIG.SYS (Options -> Demarrer avec OS/2) :
                         le programme attend que le bureau soit pret ;
    DNSSRV /MIN          fenetre reduite (avec /START) ;
    DNSSRV /PORT:n       port d'ecoute (53 par defaut), pour cette fois ;
    DNSSRV /TEST         essais sans fenetre (resultats sur le port serie
                         COM1) : reponses du serveur a des requetes
                         preparees, puis (/TEST /NET) requetes UDP et TCP
                         envoyees au serveur par la boucle locale ;
    DNSSRV /?            aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est un fil d'execution du programme et s'arrete avec lui ; fermer la
  fenetre arrete le service DNS. Pour qu'il soit la au demarrage, la
  ligne RUN=C:\DNSSRV.EXE /START /MIN est ecrite dans CONFIG.SYS (et
  enlevee) par Options -> Demarrer avec OS/2, ou par la page
  Demarrage de la Configuration TCP/IP (TCPCFG).

  Protocole (RFC 1035) : une requete est un message de 12 octets d'en-tete
  (identifiant, indicateurs, nombres de questions et d'enregistrements)
  suivi d'une question (nom en etiquettes, type, classe). Le serveur
  ecoute en UDP (message de 512 octets au plus, ou la taille annoncee
  par EDNS0, RFC 6891, jusqu'a 1232) et en TCP (message precede de sa
  longueur sur 16 bits, RFC 7766 ; 8 connexions a la fois). Les noms des
  reponses sont compresses (pointeurs vers un nom deja ecrit). Reponse
  trop longue pour l'UDP : section additionnelle retiree, puis indicateur
  TC (le client recommence en TCP).

  Reponses :
    - noms de ses zones (fichier des zones) : drapeau AA (reponse qui fait
      autorite) ; types A, NS, CNAME (la chaine est suivie dans les
      donnees locales), SOA (fabrique pour chaque zone : serveur, courriel
      de l'administrateur, numero de serie, delais), PTR, MX, TXT et ANY ;
      section additionnelle : adresses des serveurs de courrier (MX) et
      des serveurs de noms (NS) ; nom generique *.zone ;
    - zone inverse in-addr.arpa : construite d'apres les adresses A des
      zones et du fichier HOSTS (un PTR ecrit a la main passe avant) ;
    - noms du fichier HOSTS (Options -> Noms du fichier HOSTS) ;
    - nom inconnu d'une zone : NXDOMAIN (avec le SOA de la zone) ; nom
      connu sans enregistrement du type demande : NOERROR sans reponse
      (avec le SOA) ; autre code d'operation que QUERY : NOTIMP ; message
      mal forme : FORMERR ; classe autre que IN, transfert de zone (AXFR,
      IXFR) : REFUSED ; classe CH : version.bind rend la version ;
    - autres noms : relayes (Options -> Relais) vers les serveurs DNS amont
      si le client demande la recursion (RD) : serveurs des Parametres,
      sinon ceux de TCPIP32 (IP_DNS, IP_DNS2 ou DHCP), jamais la boucle
      locale ni ce serveur lui-meme ; reponse gardee dans un cache (64
      entrees, duree de vie des enregistrements, 1 h au plus ; les TTL
      rendus diminuent avec le temps) ; pas de reponse en 2 s : le second
      serveur, puis SERVFAIL ; le relais peut etre reserve au reseau local
      (Parametres) pour ne pas devenir un resolveur ouvert ; sans relais :
      REFUSED.

  Fichier des zones : DNSZONE.TXT dans le repertoire ETC (variable ETC,
  sinon C:\MPTN\ETC, sinon D:\MPTN\ETC, comme le fichier HOSTS de
  TCPIP32) ; une ligne par enregistrement, ecrite par la fenetre (on peut
  aussi l'editer dans le Bloc-notes puis Fichier -> Recharger ; un
  DNSZONE.TXT deja present sur D: alors que C:\MPTN\ETC n'en a pas reste
  celui du serveur) :
      ; commentaire
      SERIAL 2026122801            numero de serie des SOA
      ZONE os2zero.lan             zone dont le serveur fait autorite
      nom [ttl] TYPE donnees       A a.b.c.d ; NS, CNAME, PTR nom ;
                                   MX priorite nom ; TXT texte
  "@" designe la zone en cours ; un nom sans la zone y est complete. S'il
  n'existe pas, le serveur cree une zone os2zero.lan d'exemple (serveur,
  www, courrier, passerelle...) a l'adresse de l'ordinateur.

  Fluidite : le fil du serveur (preempte par la minuterie : KrnTaskCtl 37)
  attend le reseau dans bsdselect (50 ms) ; sockets non bloquants ; aucun
  GetMem dans le fil du serveur (tampons statiques) et pas d'AnsiString ;
  la fenetre lit les compteurs une fois par seconde et passe ses ordres
  au fil par une file (rechargement des zones, cache vide...). Le fil du
  serveur a sa propre copie des zones : la fenetre enregistre le fichier
  puis lui demande de le relire.

  Fichiers : C:\DNSSRV\DNSSRV.CFG (reglages), DNSSRV.LOG (journal, et
  requetes si Options -> Journal des requetes) ; D:\DNSSRV si C: n'est
  pas accessible en ecriture (CD-ROM d'OS2-Zero).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre) : fpc -Mtp -O1 -odnssrv APPS/DNSSRV.PAS ;
  ./dnssrv /PORT:5353 (reglages et zones dans ./dnsdata ou $DNSSRV_DIR ;
  ./dnssrv /TEST pour les essais). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 53;
  MaxRec = 400;
  MaxZone = 32;
  MaxHost = 200;
  MaxTcp = 8;
  MaxPend = 32;
  MaxCache = 64;
  CacheCap = 1232;
  QLogN = 64;
  Crlf = #13#10;
  { types d'enregistrement }
  tA = 1; tNS = 2; tCNAME = 5; tSOA = 6; tPTR = 12; tMX = 15; tTXT = 16; tAAAA = 28; tOPT = 41;
  tIXFR = 251; tAXFR = 252; tMAILB = 253; tMAILA = 254; tANY = 255;
  { resultats d'une requete (journal, statistiques) }
  rDrop = 0; rLocal = 1; rNoData = 2; rNx = 3; rRefused = 4; rFwd = 5; rCache = 6; rFormErr = 7; rNotImp = 8;
  rServFail = 9;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TZ = Array[0..299] Of Byte;
  TFileBuf = Array[0..65535] Of Byte;

Var
  Dummy : LongInt;

{ ==================================================================== }
{ Couche du systeme : OS2-Zero (DOSCALLS, TCPIP32) ou Linux (essais)    }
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
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KSesCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS';
Function Sock_Init : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockBind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function SockListen(S, B : LongInt) : LongInt; External 'TCPIP32' Name 'listen';
Function SockAccept(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'accept';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockSendTo(S, B, L, F, A, AL : LongInt) : LongInt; External 'TCPIP32' Name 'sendto';
Function SockRecvFrom(S, B, L, F, A, PAL : LongInt) : LongInt; External 'TCPIP32' Name 'recvfrom';
Function SockClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockIoctl(S, C, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'ioctl';
Function SockSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function SockHostId : LongInt; External 'TCPIP32' Name 'gethostid';
Function TcpipInfo(P : LongInt) : LongInt; External 'TCPIP32' Name 'TCPIPINFO';

Var
  ZBuf, ZBuf2 : TZ;

{ chaines a zero final de la fenetre (fil de l'interface seulement) }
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

{ nom de fichier a zero final dans un tampon de l'appelant (les deux
  fils s'en servent : chacun a le sien, sur sa pile) }
Function ZL(Const S : String; Var B : TZ) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
  ZL := LongInt(@B);
End;

{ port serie COM1 (/TEST) }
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
{$ELSE}
Function UnixName(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  UnixName := S;
End;

Procedure ComOut(S : String);
Begin
  WriteLn(S);
  Flush(Output);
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
Var P, K : LongInt; S : String; B : TZ;
Begin
  P := 0; S := '';
  If DosScanEnv(ZL(Name, B), LongInt(@P)) = 0 Then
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

Procedure PNow(Var Y, Mo, D, H, Mi, S : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..11] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  H := B[0]; Mi := B[1]; S := B[2]; D := B[4]; Mo := B[5]; Y := B[6] + B[7] * 256;
End;
{$ELSE}
Var A, B, C, E : Word;
Begin
  GetDate(A, B, C, E);
  Y := A; Mo := B; D := C;
  GetTime(A, B, C, E);
  H := A; Mi := B; S := C;
End;
{$ENDIF}

{ --- fichiers --- }

Function POpenRead(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt; B : TZ;
Begin
  H := 0; A := 0;
  POpenRead := DosOpen(ZL(Name, B), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;
{$ELSE}
Begin
  H := fpOpen(UnixName(Name), O_RDONLY);
  POpenRead := H >= 0;
End;
{$ENDIF}

Function POpenWrite(Name : String; Append : Boolean; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A, P : LongInt; B : TZ;
Begin
  H := 0; A := 0;
  If Append Then
  Begin
    If DosOpen(ZL(Name, B), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then
    Begin
      POpenWrite := False;
      Exit;
    End;
    P := 0;
    Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
    POpenWrite := True;
  End
  Else POpenWrite := DosOpen(ZL(Name, B), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;
{$ELSE}
Begin
  If Append Then H := fpOpen(UnixName(Name), O_WRONLY Or O_CREAT Or O_APPEND, 420)
  Else H := fpOpen(UnixName(Name), O_WRONLY Or O_CREAT Or O_TRUNC, 420);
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

{ 0 : n'existe pas ; 1 : fichier ; 2 : dossier }
Function PKind(Name : String) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; N : TZ;
Begin
  PKind := 0;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  If DosQueryPathInfo(ZL(Name, N), 1, LongInt(@B), 24) <> 0 Then Exit;
  If (B[20] And $10) <> 0 Then PKind := 2 Else PKind := 1;
End;
{$ELSE}
Var St : Stat;
Begin
  PKind := 0;
  If fpStat(UnixName(Name), St) <> 0 Then Exit;
  If fpS_ISDIR(St.st_mode) Then PKind := 2 Else PKind := 1;
End;
{$ENDIF}

{ empreinte d'un fichier (taille et date de la derniere ecriture) : un
  changement fait relire le fichier ; 0 : absent }
Function PStamp(Name : String) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; N : TZ;
Begin
  PStamp := 0;
  If DosQueryPathInfo(ZL(Name, N), 1, LongInt(@B), 24) <> 0 Then Exit;
  PStamp := ((B[8] Or (B[9] Shl 8) Or (B[10] Shl 16) Or (B[11] Shl 24)) Xor
             (B[12] Or (B[13] Shl 8) Or (B[14] Shl 16))) Or 1;
End;
{$ELSE}
Var St : Stat;
Begin
  PStamp := 0;
  If fpStat(UnixName(Name), St) <> 0 Then Exit;
  PStamp := LongInt((St.st_mtime Xor (St.st_size Shl 7)) And $7FFFFFFF) Or 1;
End;
{$ENDIF}

Function PIsDir(Name : String) : Boolean;
Begin
  PIsDir := PKind(Name) = 2;
End;

Function PMkDir(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : TZ;
Begin
  PMkDir := DosCreateDir(ZL(Name, B), 0) = 0;
End;
{$ELSE}
Begin
  PMkDir := fpMkDir(UnixName(Name), 493) = 0;
End;
{$ENDIF}

Function PDelete(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : TZ;
Begin
  PDelete := DosDelete(ZL(Name, B)) = 0;
End;
{$ELSE}
Begin
  PDelete := fpUnlink(UnixName(Name)) = 0;
End;
{$ENDIF}

Function MinLong(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinLong := A Else MinLong := B;
End;

{ lit un fichier dans un tampon de l'appelant ; -1 : absent }
Function ReadAll(Name : String; Var Buf : TFileBuf) : LongInt;
Var H, N, T : LongInt;
Begin
  ReadAll := -1;
  If Not POpenRead(Name, H) Then Exit;
  T := 0;
  Repeat
    N := PRead(H, @Buf[T], MinLong(16384, SizeOf(Buf) - 1 - T));
    If N > 0 Then T := T + N;
  Until (N <= 0) Or (T >= SizeOf(Buf) - 1);
  PClose(H);
  ReadAll := T;
End;

Function WriteAll(Name : String; P : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  WriteAll := False;
  If Not POpenWrite(Name, False, H) Then Exit;
  If N > 0 Then WriteAll := PWrite(H, P, N) = N Else WriteAll := True;
  PClose(H);
End;

{ dossier accessible en ecriture (essai avec un fichier temporaire) }
Function DirWritable(D : String) : Boolean;
Var H : LongInt;
Begin
  DirWritable := False;
  If Not PIsDir(D) Then Exit;
  If POpenWrite(D + '\DNSSRV.TMP', False, H) Then
  Begin
    PClose(H);
    Dummy := Ord(PDelete(D + '\DNSSRV.TMP'));
    DirWritable := True;
  End;
End;

{ --- sockets --- }

Var
  MyIpAddr, MyMask, MyGw : LongInt;

Function PNetInit : Boolean;
{$IFDEF OS2PC}
Var Inf : Array[0..15] Of LongInt; K : LongInt;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  PNetInit := Sock_Init = 0;
  { gethostid : ordre du reseau (premier octet en premier) }
  MyIpAddr := SockHostId;
  MyIpAddr := ((MyIpAddr And 255) Shl 24) Or (((MyIpAddr Shr 8) And 255) Shl 16) Or
              (((MyIpAddr Shr 16) And 255) Shl 8) Or ((MyIpAddr Shr 24) And 255);
  For K := 0 To 15 Do Inf[K] := 0;
  Dummy := TcpipInfo(LongInt(@Inf));
  MyMask := Inf[2]; MyGw := Inf[3];
  {$ELSE}
  PNetInit := True;
  MyIpAddr := $7F000001;
  MyMask := -16777216; MyGw := 0;
  {$ENDIF}
End;

{ serveurs DNS de la pile (IP_DNS, IP_DNS2 ou DHCP) }
Procedure PStackDns(Var D1, D2 : LongInt);
{$IFDEF OS2PC}
Var Inf : Array[0..15] Of LongInt; K : LongInt;
Begin
  For K := 0 To 15 Do Inf[K] := 0;
  Dummy := TcpipInfo(LongInt(@Inf));
  D1 := Inf[4]; D2 := Inf[13];
  If Inf[1] <> 0 Then
  Begin
    MyIpAddr := Inf[1]; MyMask := Inf[2];
  End;
End;
{$ELSE}
Begin
  D1 := 0; D2 := 0;
End;
{$ENDIF}

{ socket TCP d'ecoute sur Port (non bloquante) ; -1 : impossible }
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

{ socket UDP (non bloquante) liee a Port (0 : port quelconque) ; -1 :
  impossible (port deja pris) }
Function PUdpOpen(Port : LongInt) : LongInt;
Var S, One : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K : LongInt;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  PUdpOpen := -1;
  {$IFDEF OS2PC}
  S := SockSocket(2, 2, 0);
  If S < 0 Then Exit;
  If Port <> 0 Then
  Begin
    For K := 0 To 15 Do A[K] := 0;
    A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
    If SockBind(S, LongInt(@A), 16) <> 0 Then
    Begin
      Dummy := SockClose(S);
      Exit;
    End;
  End;
  One := 1;
  Dummy := SockIoctl(S, $8004667E, LongInt(@One), 4);
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_DGRAM, 0);
  If S < 0 Then Exit;
  One := 1;
  fpSetSockOpt(S, SOL_SOCKET, SO_REUSEADDR, @One, 4);
  If Port <> 0 Then
  Begin
    FillChar(A, SizeOf(A), 0);
    A.sin_family := AF_INET; A.sin_port := htons(Port); A.sin_addr.s_addr := 0;
    If fpBind(S, @A, SizeOf(A)) <> 0 Then
    Begin
      fpClose(S);
      Exit;
    End;
  End;
  fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
  {$ENDIF}
  PUdpOpen := S;
End;

{ datagramme recu : > 0 octets (adresse et port de l'expediteur) ; -1 :
  rien pour l'instant ; -2 : erreur }
Function PUdpRecv(S : LongInt; P : PBytes; Cap : LongInt; Var Ip, Port : LongInt) : LongInt;
Var R, N : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte;
{$ELSE}
    A : TInetSockAddr; Len : TSockLen;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  N := 16;
  For R := 0 To 15 Do A[R] := 0;
  R := SockRecvFrom(S, LongInt(P), Cap, 0, LongInt(@A), LongInt(@N));
  If R < 0 Then
  Begin
    If SockErrno = 10035 Then R := -1 Else R := -2;
  End
  Else
  Begin
    Ip := (A[4] Shl 24) Or (A[5] Shl 16) Or (A[6] Shl 8) Or A[7];
    Port := (A[2] Shl 8) Or A[3];
  End;
  {$ELSE}
  Len := SizeOf(A);
  R := fpRecvFrom(S, P, Cap, 0, @A, @Len);
  If R < 0 Then
  Begin
    If (SocketError = ESysEAGAIN) Or (SocketError = ESysEINTR) Then R := -1 Else R := -2;
  End
  Else
  Begin
    Ip := LongInt(ntohl(A.sin_addr.s_addr));
    Port := ntohs(A.sin_port);
  End;
  N := 0;
  {$ENDIF}
  PUdpRecv := R;
End;

Function PUdpSend(S : LongInt; P : PBytes; N, Ip, Port : LongInt) : Boolean;
Var R : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  For R := 0 To 15 Do A[R] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := (Ip Shr 24) And 255; A[5] := (Ip Shr 16) And 255; A[6] := (Ip Shr 8) And 255; A[7] := Ip And 255;
  R := SockSendTo(S, LongInt(P), N, 0, LongInt(@A), 16);
  {$ELSE}
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET; A.sin_port := htons(Port); A.sin_addr.s_addr := htonl(LongWord(Ip));
  R := fpSendTo(S, P, N, 0, @A, SizeOf(A));
  {$ENDIF}
  PUdpSend := R = N;
End;

{ connexion en attente (non bloquante) ; -1 : aucune }
Function PAccept(L : LongInt; Var Ip, Port : LongInt) : LongInt;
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
    Port := (A[2] Shl 8) Or A[3];
    One := 1;
    Dummy := SockIoctl(S, $8004667E, LongInt(@One), 4);
  End;
  {$ELSE}
  Len := SizeOf(A);
  S := fpAccept(L, @A, @Len);
  If S >= 0 Then
  Begin
    Ip := LongInt(ntohl(A.sin_addr.s_addr));
    Port := ntohs(A.sin_port);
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
  fpShutdown(S, 1);
  fpClose(S);
  {$ENDIF}
End;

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

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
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

{ a.b.c.d (quatre nombres de 0 a 255) }
Function ParseIp(S : String; Var V : LongInt) : Boolean;
Var K, N, Part, Dots : LongInt; Digits : Boolean;
Begin
  ParseIp := False;
  V := 0; Part := 0; Dots := 0; Digits := False;
  S := Trim(S);
  If (S = '') Or (Length(S) > 15) Then Exit;
  For K := 1 To Length(S) + 1 Do
    If (K > Length(S)) Or (S[K] = '.') Then
    Begin
      If (Not Digits) Or (Part > 255) Then Exit;
      V := (V Shl 8) Or Part;
      If K <= Length(S) Then Inc(Dots);
      Part := 0; Digits := False;
    End
    Else If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      N := Ord(S[K]) - 48;
      Part := Part * 10 + N;
      Digits := True;
      If Part > 999 Then Exit;
    End
    Else Exit;
  ParseIp := Dots = 3;
End;

Function NowStr : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S);
  NowStr := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

Function ClockStr : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S);
  ClockStr := Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

{ numero de serie de SOA du jour : AAAAMMJJ00 }
Function DaySerial : LongInt;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S);
  If (Y < 2000) Or (Y > 2100) Then Y := 2026;
  DaySerial := ((Y * 100 + Mo) * 100 + D) * 100;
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

Function Get16(P : PBytes; O : LongInt) : LongInt;
Begin
  Get16 := (P^[O] Shl 8) Or P^[O + 1];
End;

Function Get32(P : PBytes; O : LongInt) : LongInt;
Begin
  Get32 := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

Procedure Set16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 8) And 255; P^[O + 1] := V And 255;
End;

Procedure Set32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 24) And 255; P^[O + 1] := (V Shr 16) And 255; P^[O + 2] := (V Shr 8) And 255; P^[O + 3] := V And 255;
End;

{ ==================================================================== }
{ Etat du serveur, reglages, journal                                    }
{ ==================================================================== }

Type
  { un enregistrement : nom complet en minuscules, sans point final }
  TRec = Record
    Name : String[80];
    Typ, Pref, Ttl : LongInt;
    Data : String[120];
  End;
  TZoneSet = Record
    NZone, NRec, Serial : LongInt;
    Zone : Array[0..MaxZone - 1] Of String[80];
    Rec : Array[0..MaxRec - 1] Of TRec;
  End;

Var
  DataDir, EtcDir, ZonePath : String;
  CfgPort, CfgTtl, CfgCacheMax, CfgLastUp : LongInt;
  CfgForward, CfgLocalOnly, CfgHosts, CfgQLog, CfgLog : Boolean;
  CfgUp1, CfgUp2 : String[15];
  OptPort : LongInt;
  OptStart, OptMin, OptQuit, OptTest, OptNet : Boolean;
  { serveur en marche }
  SrvPort, SrvUdp, SrvTcp, SrvFwd, SrvTid, SrvT0 : LongInt;
  SrvRun, SrvStop, NetOk : Boolean;
  SrvMsg : String;
  { serveurs amont du relais }
  UpIp : Array[0..1] Of LongInt;
  UpN : LongInt;
  { journal (anneau lu par la fenetre) }
  LogRing : Array[0..199] Of String[110];
  LogSeq : LongInt;
  { requetes recentes }
  QlTime : Array[0..QLogN - 1] Of String[8];
  QlIp : Array[0..QLogN - 1] Of LongInt;
  QlName : Array[0..QLogN - 1] Of String[60];
  QlType : Array[0..QLogN - 1] Of String[6];
  QlRes : Array[0..QLogN - 1] Of String[28];
  QlProto : Array[0..QLogN - 1] Of Char;
  QlSeq : LongInt;
  { statistiques }
  StQ, StUdp, StTcp, StLocal, StNoData, StNx, StRefused, StFwd, StCache, StServFail, StFormErr, StNotImp : LongInt;
  StTypA, StTypAAAA, StTypPtr, StTypMx, StTypOther, StBytesIn, StBytesOut, StTcpConn, StUpAns : LongInt;
  { zones du fil du serveur et fichier HOSTS }
  SZ : TZoneSet;
  SBuf : TFileBuf;
  { zones de la fenetre (et des essais), tampon du fil de la fenetre }
  GZ : TZoneSet;
  GBuf : TFileBuf;
  HN : LongInt;
  HName : Array[0..MaxHost - 1] Of String[63];
  HIp : Array[0..MaxHost - 1] Of LongInt;
  HostsPath : String;
  HostsStamp, ZoneStamp : LongInt;
  { file des ordres de la fenetre vers le fil du serveur }
  QOp : Array[0..15] Of LongInt;
  QHead, QTail : LongInt;

Const
  qReload = 1; qFlush = 2; qStatReset = 3; qUpstream = 4;

Procedure PickDirs;
Var T : String; K : LongInt;
Begin
  T := PEnv('DNSSRV_DIR');
  If T <> '' Then DataDir := T
  Else
  Begin
    {$IFDEF OS2PC}
    DataDir := 'C:\DNSSRV';
    If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
    If Not DirWritable(DataDir) Then DataDir := 'D:\DNSSRV';
    {$ELSE}
    DataDir := 'dnsdata';
    {$ENDIF}
  End;
  If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
  { repertoire ETC (demande 327) : %ETC%, sinon C:\MPTN\ETC, sinon
    D:\MPTN\ETC (CD-ROM en direct) }
  EtcDir := PEnv('ETC');
  While (Length(EtcDir) > 3) And (EtcDir[Length(EtcDir)] = '\') Do Delete(EtcDir, Length(EtcDir), 1);
  {$IFDEF OS2PC}
  { %ETC% qui n'existe pas encore (CD en direct : ETC=D:\MPTN\ETC sur le
    disque virtuel, que TCPIP32 ne cree qu'au premier usage du reseau,
    souvent apres le demarrage de DNSSRV par RUN=) : le creer, niveau par
    niveau, plutot que de retomber sur C:\MPTN\ETC (avant, les zones
    allaient dans la petite zone d'ecriture du CD alors que ETC etait
    bien vue) }
  If (Length(EtcDir) > 3) And Not PIsDir(EtcDir) Then
    For K := 4 To Length(EtcDir) Do
      If (EtcDir[K] = '\') Or (K = Length(EtcDir)) Then
      Begin
        If EtcDir[K] = '\' Then Dummy := Ord(PMkDir(Copy(EtcDir, 1, K - 1)))
        Else Dummy := Ord(PMkDir(EtcDir));
      End;
  If (EtcDir = '') Or Not PIsDir(EtcDir) Then
  Begin
    If Not PIsDir('C:\MPTN\ETC') Then
    Begin
      Dummy := Ord(PMkDir('C:\MPTN'));
      Dummy := Ord(PMkDir('C:\MPTN\ETC'));
    End;
    { un fichier des zones deja ecrit sur D: (CD en direct, lance avec
      ETC=D:\MPTN\ETC) reste celui du serveur }
    If (PKind('D:\MPTN\ETC\DNSZONE.TXT') = 1) And (PKind('C:\MPTN\ETC\DNSZONE.TXT') = 0) Then EtcDir := 'D:\MPTN\ETC'
    Else If DirWritable('C:\MPTN\ETC') Then EtcDir := 'C:\MPTN\ETC'
    Else
    Begin
      If Not PIsDir('D:\MPTN\ETC') Then
      Begin
        Dummy := Ord(PMkDir('D:\MPTN'));
        Dummy := Ord(PMkDir('D:\MPTN\ETC'));
      End;
      EtcDir := 'D:\MPTN\ETC';
    End;
  End;
  {$ELSE}
  If (EtcDir = '') Or Not PIsDir(EtcDir) Then EtcDir := DataDir;
  {$ENDIF}
  ZonePath := EtcDir + '\DNSZONE.TXT';
End;

{ texte venu du reseau, rendu inoffensif pour le journal }
Function Clean(S : String) : String;
Var K : LongInt;
Begin
  If Length(S) > 80 Then S := Copy(S, 1, 80);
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
  If Not OptTest Then
  Begin
    WriteLn(L);
    Flush(Output);
  End;
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Or OptTest Then Exit;
  If POpenWrite(DataDir + '\DNSSRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgTtl := 3600; CfgCacheMax := 3600; CfgLastUp := 0;
  CfgForward := True; CfgLocalOnly := True; CfgHosts := True; CfgQLog := False; CfgLog := True;
  CfgUp1 := ''; CfgUp2 := '';
End;

Procedure CfgLoad;
Var N, K, P, V0 : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  N := ReadAll(DataDir + '\DNSSRV.CFG', GBuf);
  If N < 0 Then Exit;
  L := '';
  For K := 0 To N Do
    If (K = N) Or (GBuf[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos('=', L);
      If (P > 0) And (L[1] <> ';') Then
      Begin
        Key := UpStr(Trim(Copy(L, 1, P - 1))); V := Trim(Copy(L, P + 1, 255));
        If Key = 'PORT' Then CfgPort := SVal(V, DefPort)
        Else If Key = 'TTL' Then CfgTtl := SVal(V, 3600)
        Else If Key = 'CACHEMAX' Then CfgCacheMax := SVal(V, 3600)
        Else If Key = 'FORWARD' Then CfgForward := V <> '0'
        Else If Key = 'LOCALONLY' Then CfgLocalOnly := V <> '0'
        Else If Key = 'HOSTS' Then CfgHosts := V <> '0'
        Else If Key = 'QUERYLOG' Then CfgQLog := V <> '0'
        Else If Key = 'LOG' Then CfgLog := V <> '0'
        Else If Key = 'UPSTREAM1' Then CfgUp1 := Copy(V, 1, 15)
        Else If Key = 'UPSTREAM2' Then CfgUp2 := Copy(V, 1, 15)
        Else If Key = 'LASTUPSTREAM' Then
        Begin
          If ParseIp(V, V0) Then CfgLastUp := V0;
        End;
      End;
      L := '';
    End
    Else If (GBuf[K] <> 13) And (Length(L) < 250) Then L := L + Chr(GBuf[K]);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgTtl < 0) Or (CfgTtl > 604800) Then CfgTtl := 3600;
  If (CfgCacheMax < 0) Or (CfgCacheMax > 86400) Then CfgCacheMax := 3600;
  If Not ParseIp(CfgUp1, V0) Then CfgUp1 := '';
  If Not ParseIp(CfgUp2, V0) Then CfgUp2 := '';
End;

Function CfgSave : Boolean;
Var S : String; B : Array[0..1023] Of Byte; N, K : LongInt;
Begin
  N := 0;
  For K := 0 To 9 Do
  Begin
    Case K Of
      0 : S := '; Serveur DNS d''OS2-Zero (DNSSRV)';
      1 : S := 'Port=' + IStr(CfgPort);
      2 : S := 'Ttl=' + IStr(CfgTtl);
      3 : S := 'CacheMax=' + IStr(CfgCacheMax);
      4 : S := 'Forward=' + IStr(Ord(CfgForward)) + Crlf + 'LocalOnly=' + IStr(Ord(CfgLocalOnly));
      5 : S := 'Hosts=' + IStr(Ord(CfgHosts));
      6 : S := 'QueryLog=' + IStr(Ord(CfgQLog)) + Crlf + 'Log=' + IStr(Ord(CfgLog));
      7 : S := 'Upstream1=' + CfgUp1 + Crlf + 'Upstream2=' + CfgUp2;
      8 : If CfgLastUp <> 0 Then S := 'LastUpstream=' + IpStr(CfgLastUp) Else S := 'LastUpstream=';
    Else
      S := '';
    End;
    If S <> '' Then
    Begin
      S := S + Crlf;
      Move(S[1], B[N], Length(S));
      N := N + Length(S);
    End;
  End;
  CfgSave := WriteAll(DataDir + '\DNSSRV.CFG', @B, N);
End;

Procedure StatsReset;
Begin
  StQ := 0; StUdp := 0; StTcp := 0; StLocal := 0; StNoData := 0; StNx := 0; StRefused := 0; StFwd := 0; StCache := 0;
  StServFail := 0; StFormErr := 0; StNotImp := 0; StTypA := 0; StTypAAAA := 0; StTypPtr := 0; StTypMx := 0;
  StTypOther := 0; StBytesIn := 0; StBytesOut := 0; StTcpConn := 0; StUpAns := 0;
End;

{ ==================================================================== }
{ Zones : noms, types, fichier DNSZONE.TXT                              }
{ ==================================================================== }

Function TypeName(T : LongInt) : String;
Begin
  Case T Of
    tA : TypeName := 'A';
    tNS : TypeName := 'NS';
    tCNAME : TypeName := 'CNAME';
    tSOA : TypeName := 'SOA';
    tPTR : TypeName := 'PTR';
    tMX : TypeName := 'MX';
    tTXT : TypeName := 'TXT';
    tAAAA : TypeName := 'AAAA';
    tOPT : TypeName := 'OPT';
    tIXFR : TypeName := 'IXFR';
    tAXFR : TypeName := 'AXFR';
    tANY : TypeName := 'ANY';
    33 : TypeName := 'SRV';
    65 : TypeName := 'HTTPS';
  Else
    TypeName := 'T' + IStr(T);
  End;
End;

{ types qu'on peut ecrire dans le fichier des zones ; 0 : inconnu }
Function TypeCode(S : String) : LongInt;
Begin
  S := UpStr(S);
  If S = 'A' Then TypeCode := tA
  Else If S = 'NS' Then TypeCode := tNS
  Else If S = 'CNAME' Then TypeCode := tCNAME
  Else If S = 'PTR' Then TypeCode := tPTR
  Else If S = 'MX' Then TypeCode := tMX
  Else If S = 'TXT' Then TypeCode := tTXT
  Else TypeCode := 0;
End;

{ Nom finit par la zone Zn (ou lui est egal) }
Function InZoneName(Const Nm, Zn : String) : Boolean;
Var L, M : LongInt;
Begin
  L := Length(Nm); M := Length(Zn);
  If Nm = Zn Then InZoneName := True
  Else If (M = 0) Or (L <= M + 1) Then InZoneName := False
  Else InZoneName := (Nm[L - M] = '.') And (Copy(Nm, L - M + 1, M) = Zn);
End;

{ zone la plus precise qui contient Nm ; -1 : aucune }
Function ZoneOf(Var Z : TZoneSet; Const Nm : String) : LongInt;
Var K, Best : LongInt;
Begin
  Best := -1;
  For K := 0 To Z.NZone - 1 Do
    If InZoneName(Nm, Z.Zone[K]) Then
      If (Best < 0) Or (Length(Z.Zone[K]) > Length(Z.Zone[Best])) Then Best := K;
  ZoneOf := Best;
End;

{ nom d'hote valide (lettres, chiffres, - et _ ; * seul en tete) }
Function ValidName(S : String) : Boolean;
Var K, L : LongInt; C : Char;
Begin
  ValidName := False;
  If (S = '') Or (Length(S) > 80) Or (S[1] = '.') Or (S[Length(S)] = '.') Then Exit;
  L := 0;
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If C = '.' Then
    Begin
      If L = 0 Then Exit;
      L := 0;
    End
    Else
    Begin
      Inc(L);
      If L > 63 Then Exit;
      If C = '*' Then
      Begin
        If (K <> 1) Or ((Length(S) > 1) And (S[2] <> '.')) Then Exit;
      End
      Else If Not (((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or (C = '-') Or (C = '_')) Then Exit;
    End;
  End;
  ValidName := True;
End;

{ nom inverse de l'adresse V : d.c.b.a.in-addr.arpa }
Function RevName(V : LongInt) : String;
Begin
  RevName := IStr(V And 255) + '.' + IStr((V Shr 8) And 255) + '.' + IStr((V Shr 16) And 255) + '.' +
             IStr((V Shr 24) And 255) + '.in-addr.arpa';
End;

{ adresse d'un nom inverse complet (4 octets) ; faux sinon }
Function RevParse(Nm : String; Var V : LongInt) : Boolean;
Var S : String; K, N, P : LongInt; Part : Array[0..3] Of LongInt;
Begin
  RevParse := False;
  If (Length(Nm) < 21) Or (Copy(Nm, Length(Nm) - 12, 13) <> '.in-addr.arpa') Then Exit;
  S := Copy(Nm, 1, Length(Nm) - 13) + '.';
  N := 0; P := 0;
  For K := 1 To Length(S) Do
    If S[K] = '.' Then
    Begin
      If N > 3 Then Exit;
      If (P < 0) Or (P > 255) Then Exit;
      Part[N] := P;
      Inc(N); P := -1;
      If K < Length(S) Then P := 0;
    End
    Else If (S[K] >= '0') And (S[K] <= '9') And (P >= 0) And (P < 1000) Then P := P * 10 + Ord(S[K]) - 48
    Else Exit;
  If N <> 4 Then Exit;
  V := (Part[3] Shl 24) Or (Part[2] Shl 16) Or (Part[1] Shl 8) Or Part[0];
  RevParse := True;
End;

{ ordre d'affichage et d'enregistrement : par zone, puis par nom, puis
  par type }
Function RecLess(Var Z : TZoneSet; Var A, B : TRec) : Boolean;
Var Za, Zb : LongInt;
Begin
  Za := ZoneOf(Z, A.Name); Zb := ZoneOf(Z, B.Name);
  If Za < 0 Then Za := 9999;
  If Zb < 0 Then Zb := 9999;
  If Za <> Zb Then RecLess := Za < Zb
  Else If A.Name <> B.Name Then
  Begin
    { le sommet de la zone d'abord }
    If (Za < 9999) And (A.Name = Z.Zone[Za]) Then RecLess := True
    Else If (Zb < 9999) And (B.Name = Z.Zone[Zb]) Then RecLess := False
    Else RecLess := A.Name < B.Name;
  End
  Else RecLess := A.Typ < B.Typ;
End;

Procedure SortZones(Var Z : TZoneSet);
Var K, J : LongInt; T : TRec; S : String[80];
Begin
  For K := 1 To Z.NZone - 1 Do
  Begin
    S := Z.Zone[K]; J := K - 1;
    While (J >= 0) And (Z.Zone[J] > S) Do
    Begin
      Z.Zone[J + 1] := Z.Zone[J];
      Dec(J);
    End;
    Z.Zone[J + 1] := S;
  End;
  For K := 1 To Z.NRec - 1 Do
  Begin
    T := Z.Rec[K]; J := K - 1;
    While (J >= 0) And RecLess(Z, T, Z.Rec[J]) Do
    Begin
      Z.Rec[J + 1] := Z.Rec[J];
      Dec(J);
    End;
    Z.Rec[J + 1] := T;
  End;
End;

{ complete un nom du fichier : @ = zone en cours ; nom sans la zone en
  cours : complete ; point final retire }
Function FullName(S, Cur : String) : String;
Begin
  S := LowStr(Trim(S));
  If (S = '@') Or (S = '') Then S := Cur
  Else If S[Length(S)] = '.' Then Delete(S, Length(S), 1)
  Else If (Cur <> '') And Not InZoneName(S, Cur) Then S := S + '.' + Cur;
  FullName := S;
End;

{ jeton suivant d'une ligne (separe par des espaces) }
Function NextTok(Const L : String; Var K : LongInt) : String;
Var P : LongInt;
Begin
  While (K <= Length(L)) And (L[K] <= ' ') Do Inc(K);
  P := K;
  While (K <= Length(L)) And (L[K] > ' ') Do Inc(K);
  NextTok := Copy(L, P, K - P);
End;

Function AllDigits(Const S : String) : Boolean;
Var K : LongInt;
Begin
  AllDigits := S <> '';
  For K := 1 To Length(S) Do
    If (S[K] < '0') Or (S[K] > '9') Then AllDigits := False;
End;

{ analyse d'une ligne d'enregistrement ; texte d'erreur ('' : bonne) }
Function ParseRecLine(L, Cur : String; Var R : TRec) : String;
Var T0, T1 : String; K, P, V : LongInt; Rest : String;
Begin
  ParseRecLine := 'ligne illisible';
  K := 1;
  T0 := NextTok(L, K); T1 := NextTok(L, K);
  If AllDigits(T1) Then
  Begin
    R.Ttl := SVal(T1, 0);
    T1 := NextTok(L, K);
  End;
  If (T0 = '') Or (T1 = '') Then Exit;
  Rest := Trim(Copy(L, K, 255));
  R.Name := FullName(T0, Cur);
  R.Typ := TypeCode(T1);
  R.Pref := 0; R.Data := '';
  If R.Typ = 0 Then
  Begin
    ParseRecLine := 'type inconnu ' + T1;
    Exit;
  End;
  If Not ValidName(R.Name) Then
  Begin
    ParseRecLine := 'nom invalide ' + R.Name;
    Exit;
  End;
  Case R.Typ Of
    tA :
      Begin
        If Not ParseIp(Rest, V) Then
        Begin
          ParseRecLine := 'adresse invalide ' + Rest;
          Exit;
        End;
        R.Data := IpStr(V);
      End;
    tNS, tCNAME, tPTR :
      Begin
        R.Data := FullName(Rest, Cur);
        If Not ValidName(R.Data) Then
        Begin
          ParseRecLine := 'nom invalide ' + Rest;
          Exit;
        End;
      End;
    tMX :
      Begin
        P := Pos(' ', Rest);
        If P = 0 Then P := Pos(#9, Rest);
        If P = 0 Then Exit;
        R.Pref := SVal(Copy(Rest, 1, P - 1), -1);
        R.Data := FullName(Trim(Copy(Rest, P + 1, 255)), Cur);
        If (R.Pref < 0) Or (R.Pref > 65535) Or Not ValidName(R.Data) Then
        Begin
          ParseRecLine := 'MX : priorite et nom attendus';
          Exit;
        End;
      End;
    tTXT :
      Begin
        If (Length(Rest) >= 2) And (Rest[1] = '"') And (Rest[Length(Rest)] = '"') Then
          Rest := Copy(Rest, 2, Length(Rest) - 2);
        R.Data := Copy(Rest, 1, 120);
      End;
  End;
  If (R.Ttl < 0) Or (R.Ttl > 604800) Then R.Ttl := 0;
  ParseRecLine := '';
End;

{ lit le texte du fichier des zones (Buf, N octets) dans Z ; rend le
  nombre de lignes refusees (Err : la premiere) }
Function ParseZones(Var Z : TZoneSet; Var Buf : TFileBuf; N : LongInt; Var Err : String) : LongInt;
Var K, Bad, Ln, Q : LongInt; L, U, Cur, E : String; R : TRec; InQ : Boolean;
Begin
  Z.NZone := 0; Z.NRec := 0; Z.Serial := 0;
  Bad := 0; Ln := 0; Err := ''; Cur := '';
  L := '';
  For K := 0 To N Do
    If (K = N) Or (Buf[K] = 10) Then
    Begin
      Inc(Ln);
      { commentaire ; hors des guillemets }
      InQ := False;
      For Q := 1 To Length(L) Do
      Begin
        If L[Q] = '"' Then InQ := Not InQ;
        If (L[Q] = ';') And Not InQ Then
        Begin
          L := Copy(L, 1, Q - 1);
          Break;
        End;
      End;
      L := Trim(L);
      U := UpStr(L);
      If L = '' Then
      Else If Copy(U, 1, 7) = 'SERIAL ' Then Z.Serial := SVal(Copy(L, 8, 20), 0)
      Else If Copy(U, 1, 5) = 'ZONE ' Then
      Begin
        Cur := LowStr(Trim(Copy(L, 6, 100)));
        If (Cur <> '') And (Cur[Length(Cur)] = '.') Then Delete(Cur, Length(Cur), 1);
        If ValidName(Cur) And (Z.NZone < MaxZone) Then
        Begin
          Q := 0;
          While (Q < Z.NZone) And (Z.Zone[Q] <> Cur) Do Inc(Q);
          If Q = Z.NZone Then
          Begin
            Z.Zone[Z.NZone] := Cur;
            Inc(Z.NZone);
          End;
        End
        Else
        Begin
          Inc(Bad);
          If Err = '' Then Err := 'ligne ' + IStr(Ln) + ' : zone invalide ' + Cur;
        End;
      End
      Else If Z.NRec < MaxRec Then
      Begin
        R.Ttl := 0;
        E := ParseRecLine(L, Cur, R);
        If E = '' Then
        Begin
          Z.Rec[Z.NRec] := R;
          Inc(Z.NRec);
        End
        Else
        Begin
          Inc(Bad);
          If Err = '' Then Err := 'ligne ' + IStr(Ln) + ' : ' + E;
        End;
      End;
      L := '';
    End
    Else If (Buf[K] <> 13) And (Buf[K] <> 26) And (Length(L) < 250) Then
    Begin
      If Buf[K] = 9 Then L := L + ' ' Else L := L + Chr(Buf[K]);
    End;
  If Z.Serial <= 0 Then Z.Serial := DaySerial + 1;
  ParseZones := Bad;
End;

{ texte d'un enregistrement (ligne du fichier, sans le nom) }
Function RecText(Var R : TRec) : String;
Var S : String;
Begin
  S := '';
  If R.Ttl > 0 Then S := IStr(R.Ttl) + ' ';
  S := S + TypeName(R.Typ) + ' ';
  Case R.Typ Of
    tMX : S := S + IStr(R.Pref) + ' ' + R.Data;
    tTXT : S := S + '"' + R.Data + '"';
  Else
    S := S + R.Data;
  End;
  RecText := S;
End;

{ ecrit le fichier des zones (dans Buf) ; rend sa taille }
Function FormatZones(Var Z : TZoneSet; Var Buf : TFileBuf) : LongInt;
Var N, K, J : LongInt; S : String; Done : Array[0..MaxRec - 1] Of Boolean;

  Procedure Add(T : String);
  Begin
    T := T + Crlf;
    If N + Length(T) < SizeOf(Buf) Then
    Begin
      Move(T[1], Buf[N], Length(T));
      N := N + Length(T);
    End;
  End;

Begin
  N := 0;
  Add('; Zones du Serveur DNS d''OS2-Zero (DNSSRV) - ' + ZonePath);
  Add('; ZONE domaine : zone dont le serveur fait autorite (SOA fabrique)');
  Add('; nom [ttl] TYPE donnees : A adresse ; NS, CNAME, PTR nom ; MX priorite nom ; TXT "texte"');
  Add('SERIAL ' + IStr(Z.Serial));
  For K := 0 To Z.NRec - 1 Do Done[K] := False;
  For J := 0 To Z.NZone - 1 Do
  Begin
    Add('');
    Add('ZONE ' + Z.Zone[J]);
    For K := 0 To Z.NRec - 1 Do
      If (Not Done[K]) And (ZoneOf(Z, Z.Rec[K].Name) = J) Then
      Begin
        Done[K] := True;
        S := Z.Rec[K].Name;
        Add(PadR(S, MaxI(24, Length(S) + 1)) + RecText(Z.Rec[K]));
      End;
  End;
  S := '';
  For K := 0 To Z.NRec - 1 Do
    If Not Done[K] Then
    Begin
      If S = '' Then
      Begin
        Add('');
        Add('; hors des zones (repondus aussi)');
        Add('ZONE');
        S := 'x';
      End;
      Add(PadR(Z.Rec[K].Name + '.', MaxI(24, Length(Z.Rec[K].Name) + 2)) + RecText(Z.Rec[K]));
    End;
  FormatZones := N;
End;

{ zone d'exemple (premier lancement) : l'adresse Ip de l'ordinateur }
Procedure SampleZones(Var Z : TZoneSet; Ip, Gw : LongInt);

  Procedure R(Nm : String; T, P : LongInt; D : String);
  Begin
    If Z.NRec >= MaxRec Then Exit;
    Z.Rec[Z.NRec].Name := Nm; Z.Rec[Z.NRec].Typ := T; Z.Rec[Z.NRec].Pref := P; Z.Rec[Z.NRec].Data := D;
    Z.Rec[Z.NRec].Ttl := 0;
    Inc(Z.NRec);
  End;

Begin
  If Ip = 0 Then Ip := $7F000001;
  Z.NZone := 1; Z.NRec := 0; Z.Serial := DaySerial + 1;
  Z.Zone[0] := 'os2zero.lan';
  R('os2zero.lan', tNS, 0, 'ns.os2zero.lan');
  R('os2zero.lan', tMX, 10, 'courrier.os2zero.lan');
  R('os2zero.lan', tTXT, 0, 'Zone locale du Serveur DNS d''OS2-Zero');
  R('os2zero.lan', tA, 0, IpStr(Ip));
  R('ns.os2zero.lan', tA, 0, IpStr(Ip));
  R('serveur.os2zero.lan', tA, 0, IpStr(Ip));
  R('courrier.os2zero.lan', tA, 0, IpStr(Ip));
  R('www.os2zero.lan', tCNAME, 0, 'serveur.os2zero.lan');
  R('ftp.os2zero.lan', tCNAME, 0, 'serveur.os2zero.lan');
  If (Gw <> 0) And (Gw <> Ip) Then R('passerelle.os2zero.lan', tA, 0, IpStr(Gw));
  SortZones(Z);
End;

{ lit le fichier des zones dans Z (le cree s'il manque) ; faux : absent
  et impossible a creer }
Function LoadZones(Var Z : TZoneSet; Var Buf : TFileBuf; Var Err : String) : LongInt;
Var N : LongInt;
Begin
  N := ReadAll(ZonePath, Buf);
  If N < 0 Then
  Begin
    LoadZones := -1;
    Err := 'fichier ' + ZonePath + ' absent';
    Z.NZone := 0; Z.NRec := 0; Z.Serial := DaySerial + 1;
    Exit;
  End;
  LoadZones := ParseZones(Z, Buf, N, Err);
  SortZones(Z);
End;

{ --- fichier HOSTS (fil du serveur) --- }

Procedure LoadHosts;
Var N, K, W : LongInt; Tok, P : String; C : Char; Ip : LongInt;
Begin
  HN := 0;
  HostsPath := '';
  N := -1;
  P := PEnv('ETC');
  While (Length(P) > 3) And (P[Length(P)] = '\') Do Delete(P, Length(P), 1);
  {$IFDEF OS2PC}
  If P <> '' Then
  Begin
    HostsPath := P + '\HOSTS'; N := ReadAll(HostsPath, SBuf);
  End;
  If N < 0 Then
  Begin
    HostsPath := 'C:\MPTN\ETC\HOSTS'; N := ReadAll(HostsPath, SBuf);
  End;
  If N < 0 Then
  Begin
    HostsPath := 'D:\MPTN\ETC\HOSTS'; N := ReadAll(HostsPath, SBuf);
  End;
  If N < 0 Then
  Begin
    HostsPath := 'C:\HOSTS'; N := ReadAll(HostsPath, SBuf);
  End;
  If N < 0 Then
  Begin
    HostsPath := 'D:\HOSTS'; N := ReadAll(HostsPath, SBuf);
  End;
  {$ELSE}
  If P = '' Then P := DataDir;
  HostsPath := P + '\HOSTS'; N := ReadAll(HostsPath, SBuf);
  {$ENDIF}
  If N < 0 Then
  Begin
    HostsPath := '';
    HostsStamp := 0;
    Exit;
  End;
  HostsStamp := PStamp(HostsPath);
  Tok := ''; W := 0; Ip := 0;
  K := 0;
  While K <= N Do
  Begin
    If K = N Then C := #10 Else C := Chr(SBuf[K]);
    If C = '#' Then
    Begin
      While (K < N) And (SBuf[K] <> 10) Do Inc(K);
      C := #10;
    End;
    If (C = ' ') Or (C = #9) Or (C = #13) Or (C = #10) Then
    Begin
      If Tok <> '' Then
      Begin
        If W = 0 Then
        Begin
          If Not ParseIp(Tok, Ip) Then Ip := 0;
        End
        Else If (Ip <> 0) And (HN < MaxHost) And ValidName(LowStr(Tok)) Then
        Begin
          HName[HN] := LowStr(Tok); HIp[HN] := Ip;
          Inc(HN);
        End;
        Inc(W);
        Tok := '';
      End;
      If C = #10 Then
      Begin
        W := 0; Ip := 0;
      End;
    End
    Else If Length(Tok) < 63 Then Tok := Tok + C;
    Inc(K);
  End;
End;

{ ==================================================================== }
{ Messages DNS : lecture des noms, reponse avec compression             }
{ ==================================================================== }

Var
  RB : Array[0..4095] Of Byte;       { reponse en construction }
  RLen, RMax, RAn, RNs, RAr : LongInt;
  RTrunc, ROver : Boolean;
  CompN : LongInt;
  CompOff : Array[0..63] Of LongInt;
  CompKey : Array[0..63] Of String;

{ nom a l'adresse Off (pointeurs de compression suivis) ; Off passe
  apres le nom ; faux : nom mal forme }
Function GetName(P : PBytes; N : LongInt; Var Off : LongInt; Var S : String) : Boolean;
Var O, L, K, Jumps : LongInt; Jumped, Done : Boolean;
Begin
  GetName := False;
  S := ''; O := Off; Jumped := False; Jumps := 0; Done := False;
  Repeat
    If O >= N Then Exit;
    L := P^[O];
    If L = 0 Then
    Begin
      If Not Jumped Then Off := O + 1;
      Done := True;
    End
    Else If (L And $C0) = $C0 Then
    Begin
      If O + 1 >= N Then Exit;
      If Not Jumped Then Off := O + 2;
      Jumped := True;
      O := ((L And $3F) Shl 8) Or P^[O + 1];
      Inc(Jumps);
      If Jumps > 30 Then Exit;
    End
    Else If (L And $C0) <> 0 Then Exit
    Else
    Begin
      If O + 1 + L > N Then Exit;
      If Length(S) + L + 1 > 250 Then Exit;
      If S <> '' Then S := S + '.';
      For K := 1 To L Do S := S + Chr(P^[O + K]);
      O := O + 1 + L;
    End;
  Until Done;
  GetName := True;
End;

{ passe un nom sans le lire }
Function SkipName(P : PBytes; N : LongInt; Var Off : LongInt) : Boolean;
Var L : LongInt;
Begin
  SkipName := False;
  Repeat
    If Off >= N Then Exit;
    L := P^[Off];
    If L = 0 Then
    Begin
      Inc(Off);
      Break;
    End;
    If (L And $C0) = $C0 Then
    Begin
      Off := Off + 2;
      Break;
    End;
    If (L And $C0) <> 0 Then Exit;
    Off := Off + 1 + L;
  Until False;
  SkipName := Off <= N;
End;

{ fin de la question (12 si aucune) ; -1 : mal formee }
Function QuestionEnd(P : PBytes; N : LongInt) : LongInt;
Var Off : LongInt;
Begin
  Off := 12;
  If (N >= 12) And (Get16(P, 4) >= 1) Then
  Begin
    If Not SkipName(P, N, Off) Then Off := -5;
    Off := Off + 4;
    If Off > N Then Off := -1;
  End;
  QuestionEnd := Off;
End;

{ parcourt les enregistrements d'une reponse : plus petit TTL (MinT ; le
  SOA d'une reponse negative compte pour son champ minimum) et, si Sub >
  0, TTL diminues de Sub secondes (reponse servie par le cache) }
Function RRWalk(P : PBytes; N, Sub : LongInt; Var MinT : LongInt) : Boolean;
Var Off, QD, Cnt, K, T, Ttl, RdL, AnC, NsC : LongInt;
Begin
  RRWalk := False;
  MinT := $7FFFFFFF;
  If N < 12 Then Exit;
  QD := Get16(P, 4); AnC := Get16(P, 6); NsC := Get16(P, 8);
  Cnt := AnC + NsC + Get16(P, 10);
  Off := 12;
  For K := 1 To QD Do
  Begin
    If Not SkipName(P, N, Off) Then Exit;
    Off := Off + 4;
  End;
  For K := 0 To Cnt - 1 Do
  Begin
    If Not SkipName(P, N, Off) Then Exit;
    If Off + 10 > N Then Exit;
    T := Get16(P, Off); Ttl := Get32(P, Off + 4); RdL := Get16(P, Off + 8);
    If Off + 10 + RdL > N Then Exit;
    If T <> tOPT Then
    Begin
      If Ttl < 0 Then Ttl := 0;
      If (T = tSOA) And (AnC = 0) And (K < AnC + NsC) And (RdL >= 22) Then
        Ttl := MinI(Ttl, MaxI(0, Get32(P, Off + 10 + RdL - 4)));
      If Ttl < MinT Then MinT := Ttl;
      If Sub > 0 Then Set32(P, Off + 4, MaxI(0, Get32(P, Off + 4) - Sub));
    End;
    Off := Off + 10 + RdL;
  End;
  RRWalk := True;
End;

Procedure RPutB(V : LongInt);
Begin
  If RLen >= SizeOf(RB) Then
  Begin
    ROver := True;
    Exit;
  End;
  RB[RLen] := V And 255;
  Inc(RLen);
End;

Procedure RPut16(V : LongInt);
Begin
  RPutB(V Shr 8); RPutB(V);
End;

Procedure RPut32(V : LongInt);
Begin
  RPutB(V Shr 24); RPutB(V Shr 16); RPutB(V Shr 8); RPutB(V);
End;

{ nom en etiquettes ; un suffixe deja ecrit devient un pointeur }
Procedure RPutName(S : String);
Var Low, Suf : String; P, K, I, L : LongInt;
Begin
  Low := LowStr(S);
  P := 1;
  While P <= Length(S) Do
  Begin
    Suf := Copy(Low, P, 255);
    For I := 0 To CompN - 1 Do
      If CompKey[I] = Suf Then
      Begin
        RPut16($C000 Or CompOff[I]);
        Exit;
      End;
    If (CompN < 64) And (RLen < $3FFF) Then
    Begin
      CompKey[CompN] := Suf; CompOff[CompN] := RLen;
      Inc(CompN);
    End;
    K := P;
    While (K <= Length(S)) And (S[K] <> '.') Do Inc(K);
    L := K - P;
    If L > 63 Then L := 63;
    If L = 0 Then Break;
    RPutB(L);
    For I := 0 To L - 1 Do RPutB(Ord(S[P + I]));
    P := K + 1;
  End;
  RPutB(0);
End;

Function RecTtl(Var R : TRec) : LongInt;
Begin
  If R.Ttl > 0 Then RecTtl := R.Ttl Else RecTtl := CfgTtl;
End;

{ ajoute un enregistrement a la section Sec (1 reponse, 2 autorite, 3
  additionnelle) ; ce qui ne tient pas est retire (TC pour les sections
  1 et 2) }
Function AddRR(Sec : LongInt; Const Owner : String; Typ, Cls, Ttl : LongInt; Var R : TRec) : Boolean;
Var Save, SaveC, P0, V, K : LongInt;
Begin
  AddRR := False;
  If RTrunc And (Sec < 3) Then Exit;
  Save := RLen; SaveC := CompN;
  RPutName(Owner); RPut16(Typ); RPut16(Cls); RPut32(Ttl);
  P0 := RLen;
  RPut16(0);
  Case Typ Of
    tA :
      Begin
        If Not ParseIp(R.Data, V) Then V := 0;
        RPut32(V);
      End;
    tNS, tCNAME, tPTR : RPutName(R.Data);
    tMX :
      Begin
        RPut16(R.Pref);
        RPutName(R.Data);
      End;
    tTXT :
      Begin
        RPutB(Length(R.Data));
        For K := 1 To Length(R.Data) Do RPutB(Ord(R.Data[K]));
      End;
    tSOA :
      Begin
        { R.Name : la zone, R.Data : le serveur de noms principal }
        RPutName(R.Data);
        RPutName('hostmaster.' + R.Name);
        RPut32(SZ.Serial); RPut32(3600); RPut32(600); RPut32(604800); RPut32(300);
      End;
  End;
  If Not ROver Then Set16(@RB, P0, RLen - P0 - 2);
  If ROver Or (RLen > RMax) Then
  Begin
    RLen := Save; CompN := SaveC; ROver := False;
    If Sec < 3 Then RTrunc := True;
    Exit;
  End;
  Case Sec Of
    1 : Inc(RAn);
    2 : Inc(RNs);
  Else
    Inc(RAr);
  End;
  AddRR := True;
End;

{ ==================================================================== }
{ Reponses locales : zones, HOSTS, zone inverse                         }
{ ==================================================================== }

Function HasRecs(Const Nm : String) : Boolean;
Var K : LongInt;
Begin
  HasRecs := False;
  For K := 0 To SZ.NRec - 1 Do
    If SZ.Rec[K].Name = Nm Then
    Begin
      HasRecs := True;
      Exit;
    End;
End;

Function FindRec(Const Nm : String; T : LongInt) : LongInt;
Var K : LongInt;
Begin
  FindRec := -1;
  For K := 0 To SZ.NRec - 1 Do
    If (SZ.Rec[K].Typ = T) And (SZ.Rec[K].Name = Nm) Then
    Begin
      FindRec := K;
      Exit;
    End;
End;

Function HostFind(Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  HostFind := -1;
  If Not CfgHosts Then Exit;
  For K := 0 To HN - 1 Do
    If HName[K] = Nm Then
    Begin
      HostFind := K;
      Exit;
    End;
End;

{ adresse connue (A d'une zone, ou HOSTS) }
Function IpIsLocal(V : LongInt) : Boolean;
Var K : LongInt; S : String;
Begin
  IpIsLocal := True;
  S := IpStr(V);
  For K := 0 To SZ.NRec - 1 Do
    If (SZ.Rec[K].Typ = tA) And (SZ.Rec[K].Data = S) Then Exit;
  If CfgHosts Then
    For K := 0 To HN - 1 Do
      If HIp[K] = V Then Exit;
  IpIsLocal := False;
End;

{ le serveur repond lui-meme pour ce nom }
Function IsLocalName(Const Nm : String) : Boolean;
Var V : LongInt;
Begin
  IsLocalName := (ZoneOf(SZ, Nm) >= 0) Or HasRecs(Nm) Or (HostFind(Nm) >= 0) Or (RevParse(Nm, V) And IpIsLocal(V));
End;

{ le nom existe (des enregistrements a lui ou sous lui, sommet d'une
  zone, HOSTS, adresse inverse connue) }
Function NameExists(Const Nm : String) : Boolean;
Var K, V : LongInt;
Begin
  NameExists := True;
  For K := 0 To SZ.NRec - 1 Do
    If InZoneName(SZ.Rec[K].Name, Nm) Then Exit;
  For K := 0 To SZ.NZone - 1 Do
    If SZ.Zone[K] = Nm Then Exit;
  If HostFind(Nm) >= 0 Then Exit;
  If RevParse(Nm, V) And IpIsLocal(V) Then Exit;
  NameExists := False;
End;

{ SOA de la zone Zi (section Sec, nom Owner) }
Function AddSoa(Sec : LongInt; Const Owner : String; Zi, Ttl : LongInt) : Boolean;
Var R : TRec; K : LongInt;
Begin
  R.Name := SZ.Zone[Zi];
  K := FindRec(SZ.Zone[Zi], tNS);
  If K >= 0 Then R.Data := SZ.Rec[K].Data Else R.Data := 'ns.' + SZ.Zone[Zi];
  R.Typ := tSOA; R.Pref := 0; R.Ttl := 0;
  AddSoa := AddRR(Sec, Owner, tSOA, 1, Ttl, R);
End;

{ adresses (zones et HOSTS) d'un nom, section additionnelle }
Procedure AddGlue(Const Nm : String);
Var K : LongInt; R : TRec;
Begin
  For K := 0 To SZ.NRec - 1 Do
    If (SZ.Rec[K].Typ = tA) And (SZ.Rec[K].Name = Nm) Then
      Dummy := Ord(AddRR(3, Nm, tA, 1, RecTtl(SZ.Rec[K]), SZ.Rec[K]));
  If CfgHosts Then
    For K := 0 To HN - 1 Do
      If HName[K] = Nm Then
      Begin
        R.Data := IpStr(HIp[K]); R.Typ := tA; R.Pref := 0; R.Ttl := 0;
        Dummy := Ord(AddRR(3, Nm, tA, 1, CfgTtl, R));
      End;
End;

{ reponse locale a la question (QName, QType) : -1 le nom n'est pas a
  nous ; 0 NOERROR (avec ou sans reponse) ; 3 NXDOMAIN }
Function LocalAnswer(Const QName : String; QType : LongInt) : LongInt;
Var Nm, Owner, Look, W : String; Zi, K, J, Chain, NT, V, P : LongInt; Found, Again, Dup : Boolean;
    Targets : Array[0..7] Of String[80]; R : TRec;
Begin
  Nm := LowStr(QName);
  LocalAnswer := -1;
  If Not IsLocalName(Nm) Then Exit;
  Owner := QName; Chain := 0; NT := 0;
  Repeat
    Again := False; Found := False;
    Zi := ZoneOf(SZ, Nm);
    { nom generique *.zone si le nom n'existe pas }
    Look := Nm;
    If (Zi >= 0) And Not NameExists(Nm) Then
    Begin
      W := Nm;
      Repeat
        P := Pos('.', W);
        If P = 0 Then Break;
        W := Copy(W, P + 1, 255);
        If Not InZoneName(W, SZ.Zone[Zi]) Then Break;
        If HasRecs('*.' + W) Then
        Begin
          Look := '*.' + W;
          Break;
        End;
      Until False;
    End;
    { CNAME : la chaine est suivie dans les donnees locales }
    If (QType <> tCNAME) And (QType <> tANY) Then
    Begin
      K := FindRec(Look, tCNAME);
      If K >= 0 Then
      Begin
        Dummy := Ord(AddRR(1, Owner, tCNAME, 1, RecTtl(SZ.Rec[K]), SZ.Rec[K]));
        Owner := SZ.Rec[K].Data; Nm := LowStr(Owner);
        Inc(Chain);
        If (Chain < 8) And IsLocalName(Nm) Then Again := True
        Else
        Begin
          LocalAnswer := 0;
          Exit;
        End;
      End;
    End;
  Until Not Again;
  { enregistrements du nom }
  For K := 0 To SZ.NRec - 1 Do
    If (SZ.Rec[K].Name = Look) And ((QType = tANY) Or (SZ.Rec[K].Typ = QType)) Then
    Begin
      If AddRR(1, Owner, SZ.Rec[K].Typ, 1, RecTtl(SZ.Rec[K]), SZ.Rec[K]) Then
        If ((SZ.Rec[K].Typ = tMX) Or (SZ.Rec[K].Typ = tNS)) And (NT < 8) Then
        Begin
          Targets[NT] := SZ.Rec[K].Data;
          Inc(NT);
        End;
      Found := True;
    End;
  { HOSTS }
  If CfgHosts And ((QType = tA) Or (QType = tANY)) Then
    For K := 0 To HN - 1 Do
      If HName[K] = Nm Then
      Begin
        R.Data := IpStr(HIp[K]); R.Typ := tA; R.Pref := 0; R.Ttl := 0;
        Dup := False;
        For J := 0 To SZ.NRec - 1 Do
          If (SZ.Rec[J].Name = Nm) And (SZ.Rec[J].Typ = tA) And (SZ.Rec[J].Data = R.Data) Then Dup := True;
        If Not Dup Then Dummy := Ord(AddRR(1, Owner, tA, 1, CfgTtl, R));
        Found := True;
      End;
  { SOA du sommet de la zone }
  If (Zi >= 0) And (Nm = SZ.Zone[Zi]) And ((QType = tSOA) Or (QType = tANY)) Then
  Begin
    Dummy := Ord(AddSoa(1, Owner, Zi, CfgTtl));
    Found := True;
  End;
  { zone inverse construite d'apres les adresses (si aucun PTR ecrit) }
  If ((QType = tPTR) Or (QType = tANY)) And (FindRec(Nm, tPTR) < 0) And RevParse(Nm, V) Then
  Begin
    W := IpStr(V);
    For K := 0 To SZ.NRec - 1 Do
      If (SZ.Rec[K].Typ = tA) And (SZ.Rec[K].Data = W) And (Pos('*', SZ.Rec[K].Name) = 0) Then
      Begin
        R.Data := SZ.Rec[K].Name; R.Typ := tPTR; R.Pref := 0; R.Ttl := 0;
        Dummy := Ord(AddRR(1, Owner, tPTR, 1, RecTtl(SZ.Rec[K]), R));
        Found := True;
      End;
    If CfgHosts Then
      For K := 0 To HN - 1 Do
        If HIp[K] = V Then
        Begin
          Dup := False;
          For J := 0 To SZ.NRec - 1 Do
            If (SZ.Rec[J].Typ = tA) And (SZ.Rec[J].Data = W) And (SZ.Rec[J].Name = HName[K]) Then Dup := True;
          If Not Dup Then
          Begin
            R.Data := HName[K]; R.Typ := tPTR; R.Pref := 0; R.Ttl := 0;
            Dummy := Ord(AddRR(1, Owner, tPTR, 1, CfgTtl, R));
          End;
          Found := True;
        End;
  End;
  If Found Then
  Begin
    { adresses des serveurs de courrier et de noms }
    For K := 0 To NT - 1 Do
      If IsLocalName(Targets[K]) Then AddGlue(Targets[K]);
    LocalAnswer := 0;
    Exit;
  End;
  { pas d'enregistrement : NOERROR vide ou NXDOMAIN, avec le SOA }
  If Zi >= 0 Then Dummy := Ord(AddSoa(2, SZ.Zone[Zi], Zi, 300));
  If (Look <> Nm) Or NameExists(Nm) Then LocalAnswer := 0 Else LocalAnswer := 3;
End;

{ ==================================================================== }
{ Relais vers les serveurs amont et cache                               }
{ ==================================================================== }

Type
  TPend = Record
    Used, Tcp : Boolean;
    NewId, OldId, Ip, Src, Gen, Up, T0, Tries, CMax, QT, QLen : LongInt;
    Key : String[100];
    Q : Array[0..1023] Of Byte;
  End;
  TCache = Record
    Used : Boolean;
    Key : String[100];
    QT, T0, Ttl, Len : LongInt;
    D : Array[0..CacheCap - 1] Of Byte;
  End;
  TConn = Record
    Used, Waiting : Boolean;
    S, Ip, Port, T0, Gen, InLen, OutLen, OutPos : LongInt;
    InB : Array[0..1029] Of Byte;
    OutB : Array[0..4099] Of Byte;
  End;

Var
  Pend : Array[0..MaxPend - 1] Of TPend;
  Cache : Array[0..MaxCache - 1] Of TCache;
  Conn : Array[0..MaxTcp - 1] Of TConn;
  IdGen, ConnGen : LongInt;
  UBuf : Array[0..4095] Of Byte;     { datagramme recu (fil du serveur) }

Function ResName(Res : LongInt) : String;
Begin
  Case Res Of
    rLocal : ResName := 'NOERROR';
    rNoData : ResName := 'NOERROR (vide)';
    rNx : ResName := 'NXDOMAIN';
    rRefused : ResName := 'REFUSED';
    rFwd : ResName := 'relais';
    rCache : ResName := 'cache';
    rFormErr : ResName := 'FORMERR';
    rNotImp : ResName := 'NOTIMP';
    rServFail : ResName := 'SERVFAIL';
  Else
    ResName := '-';
  End;
End;

Function RcodeName(Rc : LongInt) : String;
Begin
  Case Rc Of
    0 : RcodeName := 'NOERROR';
    1 : RcodeName := 'FORMERR';
    2 : RcodeName := 'SERVFAIL';
    3 : RcodeName := 'NXDOMAIN';
    4 : RcodeName := 'NOTIMP';
    5 : RcodeName := 'REFUSED';
  Else
    RcodeName := 'RCODE ' + IStr(Rc);
  End;
End;

{ requete recente (vue Requetes recentes ; DNSSRV.LOG si demande) }
Procedure QLogAdd(Ip : LongInt; Tcp : Boolean; Const Nm : String; QT : LongInt; Const Res, More : String);
Var K : LongInt;
Begin
  K := QlSeq Mod QLogN;
  QlTime[K] := ClockStr; QlIp[K] := Ip; QlName[K] := Copy(Clean(Nm), 1, 60); QlType[K] := TypeName(QT);
  QlRes[K] := Copy(Res, 1, 28);
  If Tcp Then QlProto[K] := 'T' Else QlProto[K] := 'U';
  Inc(QlSeq);
  If CfgQLog Then LogMsg('Requete ' + IpStr(Ip) + ' ' + QlProto[K] + ' ' + Clean(Nm) + ' ' + TypeName(QT) + ' : ' + Res + More);
End;

Procedure CountQuery(QT : LongInt; Tcp : Boolean);
Begin
  Inc(StQ);
  If Tcp Then Inc(StTcp) Else Inc(StUdp);
  Case QT Of
    tA : Inc(StTypA);
    tAAAA : Inc(StTypAAAA);
    tPTR : Inc(StTypPtr);
    tMX : Inc(StTypMx);
  Else
    Inc(StTypOther);
  End;
End;

Procedure CountRes(Res : LongInt);
Begin
  Case Res Of
    rLocal : Inc(StLocal);
    rNoData : Inc(StNoData);
    rNx : Inc(StNx);
    rRefused : Inc(StRefused);
    rFwd : Inc(StFwd);
    rCache : Inc(StCache);
    rFormErr : Inc(StFormErr);
    rNotImp : Inc(StNotImp);
    rServFail : Inc(StServFail);
  End;
End;

{ relais permis pour ce client (Parametres : reseau local seulement) }
Function ClientAllowed(Ip : LongInt) : Boolean;
Var A, B : LongInt;
Begin
  A := (Ip Shr 24) And 255; B := (Ip Shr 16) And 255;
  ClientAllowed := (Not CfgLocalOnly) Or (A = 127) Or (Ip = MyIpAddr) Or
                   ((MyMask <> 0) And (MyIpAddr <> 0) And ((Ip And MyMask) = (MyIpAddr And MyMask))) Or
                   (A = 10) Or ((A = 172) And (B >= 16) And (B <= 31)) Or ((A = 192) And (B = 168)) Or
                   ((A = 169) And (B = 254));
End;

{ serveur amont acceptable : ni la boucle locale, ni ce serveur }
Function UpOk(V : LongInt) : Boolean;
Begin
  UpOk := (V <> 0) And (V <> -1) And (((V Shr 24) And 255) <> 127) And (V <> MyIpAddr);
End;

Procedure UpdateUpstream;
Var V, D1, D2 : LongInt;
Begin
  UpN := 0;
  PStackDns(D1, D2);
  If ParseIp(CfgUp1, V) And UpOk(V) Then
  Begin
    UpIp[UpN] := V; Inc(UpN);
  End;
  If ParseIp(CfgUp2, V) And UpOk(V) And ((UpN = 0) Or (UpIp[0] <> V)) Then
  Begin
    UpIp[UpN] := V; Inc(UpN);
  End;
  If UpN = 0 Then
  Begin
    If UpOk(D1) Then
    Begin
      UpIp[UpN] := D1; Inc(UpN);
    End;
    If UpOk(D2) And (D2 <> D1) Then
    Begin
      UpIp[UpN] := D2; Inc(UpN);
    End;
    { la pile peut etre dirigee vers ce serveur (SET IP_DNS=127.0.0.1) :
      le dernier serveur amont connu reste utilise }
    If (UpN > 0) And (UpIp[0] <> CfgLastUp) Then
    Begin
      CfgLastUp := UpIp[0];
      If Not OptTest Then Dummy := Ord(CfgSave);
    End;
    If (UpN = 0) And UpOk(CfgLastUp) Then
    Begin
      UpIp[0] := CfgLastUp; UpN := 1;
    End;
  End;
End;

Procedure CacheFlush;
Var K : LongInt;
Begin
  For K := 0 To MaxCache - 1 Do Cache[K].Used := False;
End;

Function CacheCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxCache - 1 Do
    If Cache[K].Used And (PTicks - Cache[K].T0 < Cache[K].Ttl * 1000) Then Inc(N);
  CacheCount := N;
End;

Function CacheFind(Const Key : String; QT : LongInt) : LongInt;
Var K : LongInt;
Begin
  CacheFind := -1;
  For K := 0 To MaxCache - 1 Do
    If Cache[K].Used And (Cache[K].QT = QT) And (Cache[K].Key = Key) Then
    Begin
      If PTicks - Cache[K].T0 < Cache[K].Ttl * 1000 Then CacheFind := K
      Else Cache[K].Used := False;
      Exit;
    End;
End;

Procedure CacheStore(Const Key : String; QT : LongInt; P : PBytes; N : LongInt);
Var K, Best, T : LongInt;
Begin
  If (N > CacheCap) Or (CfgCacheMax <= 0) Then Exit;
  If Not RRWalk(P, N, 0, T) Then Exit;
  If T = $7FFFFFFF Then Exit;
  T := MinI(T, CfgCacheMax);
  If T <= 0 Then Exit;
  Best := -1;
  For K := 0 To MaxCache - 1 Do
    If Cache[K].Used And (Cache[K].QT = QT) And (Cache[K].Key = Key) Then Best := K;
  If Best < 0 Then
    For K := 0 To MaxCache - 1 Do
      If (Best < 0) And ((Not Cache[K].Used) Or (PTicks - Cache[K].T0 >= Cache[K].Ttl * 1000)) Then Best := K;
  If Best < 0 Then
  Begin
    Best := 0;
    For K := 1 To MaxCache - 1 Do
      If Cache[K].T0 - Cache[Best].T0 < 0 Then Best := K;
  End;
  Cache[Best].Used := True; Cache[Best].Key := Key; Cache[Best].QT := QT; Cache[Best].T0 := PTicks;
  Cache[Best].Ttl := T; Cache[Best].Len := N;
  Move(P^[0], Cache[Best].D[0], N);
End;

{ reponse trop longue pour le client UDP : en-tete et question, TC }
Function Truncated(P : PBytes; N : LongInt) : LongInt;
Var E : LongInt;
Begin
  E := QuestionEnd(P, N);
  If E < 12 Then E := 12;
  P^[2] := P^[2] Or 2;
  Set16(P, 6, 0); Set16(P, 8, 0); Set16(P, 10, 0);
  If E = 12 Then Set16(P, 4, 0);
  Truncated := E;
End;

Function NewId : LongInt;
Var K, V : LongInt; Ok : Boolean;
Begin
  Repeat
    IdGen := (IdGen * 1103515245 + 12345 + PTicks) And $7FFFFFFF;
    V := (IdGen Shr 8) And $FFFF;
    Ok := True;
    For K := 0 To MaxPend - 1 Do
      If Pend[K].Used And (Pend[K].NewId = V) Then Ok := False;
  Until Ok;
  NewId := V;
End;

{ envoie la requete (copie, nouvel identifiant) au serveur amont ; faux :
  plus de place ou envoi impossible }
Function Forward(QP : PBytes; QN, Ip, Src : LongInt; Tcp : Boolean; CMax : LongInt; Const Key : String;
                 QT : LongInt) : Boolean;
Var K, P, Off, T, Cnt, AnNs : LongInt;
Begin
  Forward := False;
  If (SrvFwd < 0) Or (UpN = 0) Or (QN > 1024) Then Exit;
  P := -1;
  For K := 0 To MaxPend - 1 Do
    If (P < 0) And Not Pend[K].Used Then P := K;
  If P < 0 Then Exit;
  Move(QP^[0], Pend[P].Q[0], QN);
  Pend[P].QLen := QN;
  { taille EDNS0 annoncee au serveur amont : 1232 au plus (pas de
    fragments IP) }
  Off := QuestionEnd(@Pend[P].Q, QN);
  If Off > 0 Then
  Begin
    AnNs := Get16(@Pend[P].Q, 6) + Get16(@Pend[P].Q, 8);
    Cnt := AnNs + Get16(@Pend[P].Q, 10);
    T := 0;
    While (T < Cnt) And SkipName(@Pend[P].Q, QN, Off) And (Off + 10 <= QN) Do
    Begin
      If (T >= AnNs) And (Get16(@Pend[P].Q, Off) = tOPT) And (Get16(@Pend[P].Q, Off + 2) > 1232) Then
        Set16(@Pend[P].Q, Off + 2, 1232);
      Off := Off + 10 + Get16(@Pend[P].Q, Off + 8);
      Inc(T);
    End;
  End;
  Pend[P].OldId := Get16(QP, 0);
  Pend[P].NewId := NewId;
  Set16(@Pend[P].Q, 0, Pend[P].NewId);
  Pend[P].Ip := Ip; Pend[P].Src := Src; Pend[P].Tcp := Tcp; Pend[P].CMax := CMax;
  If Tcp Then Pend[P].Gen := Conn[Src].Gen Else Pend[P].Gen := 0;
  Pend[P].Key := Key; Pend[P].QT := QT;
  Pend[P].Up := 0; Pend[P].Tries := 1; Pend[P].T0 := PTicks;
  If Not PUdpSend(SrvFwd, @Pend[P].Q, QN, UpIp[0], 53) Then
  Begin
    { le second serveur tout de suite }
    If UpN < 2 Then Exit;
    Pend[P].Up := 1; Pend[P].Tries := 2;
    If Not PUdpSend(SrvFwd, @Pend[P].Q, QN, UpIp[1], 53) Then Exit;
  End;
  Pend[P].Used := True;
  Forward := True;
End;

{ remet une reponse au client (UDP, ou connexion TCP qui attend) }
Procedure Deliver(K : LongInt; P : PBytes; N : LongInt);
Var C : LongInt;
Begin
  If Pend[K].Tcp Then
  Begin
    C := Pend[K].Src;
    If (C < 0) Or (C >= MaxTcp) Then Exit;
    If (Not Conn[C].Used) Or (Conn[C].Gen <> Pend[K].Gen) Then Exit;
    Conn[C].Waiting := False;
    If N > SizeOf(Conn[C].OutB) - 2 Then N := Truncated(P, N);
    Set16(@Conn[C].OutB, 0, N);
    Move(P^[0], Conn[C].OutB[2], N);
    Conn[C].OutLen := N + 2; Conn[C].OutPos := 0;
    StBytesOut := StBytesOut + N + 2;
  End
  Else
  Begin
    If N > Pend[K].CMax Then N := Truncated(P, N);
    Dummy := Ord(PUdpSend(SrvUdp, P, N, Pend[K].Ip, Pend[K].Src));
    StBytesOut := StBytesOut + N;
  End;
End;

{ reponse d'un serveur amont }
Procedure OnUpstream(N, Ip, Port : LongInt);
Var K, F, Off, QT, Rc : LongInt; S : String; Ok : Boolean;
Begin
  If (N < 12) Or (Port <> 53) Then Exit;
  If (UBuf[2] And $80) = 0 Then Exit;
  F := -1;
  For K := 0 To MaxPend - 1 Do
    If Pend[K].Used And (Pend[K].NewId = Get16(@UBuf, 0)) Then F := K;
  If F < 0 Then Exit;
  Ok := False;
  For K := 0 To UpN - 1 Do If UpIp[K] = Ip Then Ok := True;
  If Not Ok Then Exit;
  { la question doit etre celle qui a ete posee }
  Off := 12;
  If (Get16(@UBuf, 4) <> 1) Or Not GetName(@UBuf, N, Off, S) Or (Off + 4 > N) Then Exit;
  QT := Get16(@UBuf, Off);
  If (LowStr(S) <> Pend[F].Key) Or (QT <> Pend[F].QT) Then Exit;
  Inc(StUpAns);
  Rc := UBuf[3] And 15;
  If ((UBuf[2] And 2) = 0) And ((Rc = 0) Or (Rc = 3)) Then CacheStore(Pend[F].Key, QT, @UBuf, N);
  Set16(@UBuf, 0, Pend[F].OldId);
  QLogAdd(Pend[F].Ip, Pend[F].Tcp, Pend[F].Key, QT, 'relais ' + RcodeName(Rc), ' (' + IStr(PTicks - Pend[F].T0) +
          ' ms, ' + IpStr(Ip) + ')');
  Deliver(F, @UBuf, N);
  Pend[F].Used := False;
End;

{ SERVFAIL d'une requete relayee restee sans reponse }
Procedure PendFail(K : LongInt);
Var E : LongInt;
Begin
  E := QuestionEnd(@Pend[K].Q, Pend[K].QLen);
  If E < 12 Then E := 12;
  Move(Pend[K].Q[0], RB[0], E);
  Set16(@RB, 0, Pend[K].OldId);
  RB[2] := $80 Or (RB[2] And $79);
  RB[3] := $80 Or 2;
  If E = 12 Then Set16(@RB, 4, 0);
  Set16(@RB, 6, 0); Set16(@RB, 8, 0); Set16(@RB, 10, 0);
  Inc(StServFail);
  QLogAdd(Pend[K].Ip, Pend[K].Tcp, Pend[K].Key, Pend[K].QT, 'SERVFAIL (amont)', ' : aucune r'#130'ponse des serveurs amont');
  Deliver(K, @RB, E);
  Pend[K].Used := False;
End;

{ ==================================================================== }
{ Traitement d'une requete                                              }
{ ==================================================================== }

{ reponse a la requete QP (QN octets) dans RB ; rend sa longueur, 0 :
  rien a envoyer maintenant (requete relayee ou ignoree) ; Res : rDrop,
  rLocal... ; Src : port du client UDP, ou connexion TCP }
Function Process(QP : PBytes; QN, Ip, Src : LongInt; Tcp : Boolean; Var Res : LongInt; Var QName : String;
                 Var QType : LongInt) : LongInt;
Var Id, Fl, Op, QD, AN, NS, AR, Off, QCls, K, T, Payload, Rc, V, CMax : LongInt;
    Rd, Edns, Aa, HasQ : Boolean; Ow : String; R : TRec;
Begin
  Process := 0; Res := rDrop; QName := ''; QType := 0;
  If QN < 12 Then Exit;
  Id := Get16(QP, 0); Fl := Get16(QP, 2);
  { une reponse (QR) n'est jamais traitee : pas de boucle }
  If (Fl And $8000) <> 0 Then Exit;
  Op := (Fl Shr 11) And 15; Rd := (Fl And $100) <> 0;
  QD := Get16(QP, 4); AN := Get16(QP, 6); NS := Get16(QP, 8); AR := Get16(QP, 10);
  RLen := 12; RAn := 0; RNs := 0; RAr := 0; RTrunc := False; ROver := False; CompN := 0; Aa := False;
  If Tcp Then RMax := SizeOf(RB) Else RMax := 512;
  Edns := False; Payload := 512; Rc := 0; HasQ := False; QCls := 0;
  Off := 12;
  If (QD = 1) And GetName(QP, QN, Off, QName) And (Off + 4 <= QN) Then
  Begin
    QType := Get16(QP, Off); QCls := Get16(QP, Off + 2);
    Off := Off + 4;
    { EDNS0 (RFC 6891) : enregistrement OPT de la section additionnelle }
    K := Off; T := 0;
    While (T < AN + NS + AR) And SkipName(QP, QN, K) And (K + 10 <= QN) Do
    Begin
      If (T >= AN + NS) And (Get16(QP, K) = tOPT) Then
      Begin
        Edns := True;
        Payload := Get16(QP, K + 2);
      End;
      K := K + 10 + Get16(QP, K + 8);
      Inc(T);
    End;
    If Edns And Not Tcp Then RMax := MaxI(512, MinI(Payload, 1232));
    CMax := RMax;
    If Tcp Then CMax := 65535;
    If Edns Then RMax := RMax - 11;
    RPutName(QName); RPut16(QType); RPut16(QCls);
    HasQ := True;
  End
  Else
  Begin
    CMax := 512;
    If Op = 0 Then Rc := 1;
  End;
  If Op <> 0 Then Rc := 4
  Else If Rc = 0 Then
  Begin
    If QCls = 3 Then
    Begin
      { classe CH : version du serveur }
      Ow := LowStr(QName);
      If ((Ow = 'version.bind') Or (Ow = 'version.server')) And ((QType = tTXT) Or (QType = tANY)) Then
      Begin
        R.Data := 'OS2-Zero DNSSRV ' + AppVer; R.Typ := tTXT; R.Pref := 0; R.Ttl := 0; R.Name := Ow;
        Dummy := Ord(AddRR(1, QName, tTXT, 3, 0, R));
        Aa := True;
      End
      Else Rc := 5;
    End
    Else If (QCls <> 1) And (QCls <> tANY) Then Rc := 5
    Else If (QType = tAXFR) Or (QType = tIXFR) Then Rc := 5
    Else If (QType = tMAILA) Or (QType = tMAILB) Or (QType = 0) Then Rc := 4
    Else
    Begin
      V := LocalAnswer(QName, QType);
      If V >= 0 Then
      Begin
        Rc := V;
        Aa := True;
      End
      Else If Rd And CfgForward And (UpN > 0) And ClientAllowed(Ip) Then
      Begin
        K := CacheFind(LowStr(QName), QType);
        If K >= 0 Then
        Begin
          { reponse du cache : identifiant de la requete, TTL diminues }
          Move(Cache[K].D[0], RB[0], Cache[K].Len);
          RLen := Cache[K].Len;
          Set16(@RB, 0, Id);
          Dummy := Ord(RRWalk(@RB, RLen, (PTicks - Cache[K].T0) Div 1000, T));
          If RLen > CMax Then RLen := Truncated(@RB, RLen);
          Res := rCache;
          Process := RLen;
          Exit;
        End;
        If Forward(QP, QN, Ip, Src, Tcp, CMax, LowStr(QName), QType) Then
        Begin
          Res := rFwd;
          Exit;
        End;
        Rc := 2;
      End
      Else Rc := 5;
    End;
  End;
  Fl := $8000 Or (Op Shl 11) Or (Fl And $0100) Or Rc;
  If Aa Then Fl := Fl Or $0400;
  If RTrunc Then Fl := Fl Or $0200;
  If CfgForward And (UpN > 0) Then Fl := Fl Or $0080;
  Set16(@RB, 0, Id); Set16(@RB, 2, Fl);
  Set16(@RB, 4, Ord(HasQ)); Set16(@RB, 6, RAn); Set16(@RB, 8, RNs);
  If Edns And HasQ Then
  Begin
    RMax := RMax + 11;
    RPutB(0); RPut16(tOPT); RPut16(1232); RPut32(0); RPut16(0);
    Inc(RAr);
  End;
  Set16(@RB, 10, RAr);
  Case Rc Of
    0 : If RAn > 0 Then Res := rLocal Else Res := rNoData;
    1 : Res := rFormErr;
    2 : Res := rServFail;
    3 : Res := rNx;
    4 : Res := rNotImp;
  Else
    Res := rRefused;
  End;
  Process := RLen;
End;

{ ==================================================================== }
{ Fil du serveur : UDP, TCP, relais                                     }
{ ==================================================================== }

Procedure OnUdp(N, Ip, Port : LongInt);
Var R, Res, QT : LongInt; Nm : String;
Begin
  StBytesIn := StBytesIn + N;
  R := Process(@UBuf, N, Ip, Port, False, Res, Nm, QT);
  If Res = rDrop Then Exit;
  CountQuery(QT, False);
  CountRes(Res);
  If R > 0 Then
  Begin
    Dummy := Ord(PUdpSend(SrvUdp, @RB, R, Ip, Port));
    StBytesOut := StBytesOut + R;
  End;
  If Res <> rFwd Then QLogAdd(Ip, False, Nm, QT, ResName(Res), '');
End;

Procedure ConnClose(C : LongInt);
Begin
  If Not Conn[C].Used Then Exit;
  PSockClose(Conn[C].S);
  Conn[C].Used := False; Conn[C].Waiting := False;
End;

Procedure OnAccept;
Var S, Ip, Port, C, K, J : LongInt;
Begin
  For K := 1 To 8 Do
  Begin
    S := PAccept(SrvTcp, Ip, Port);
    If S < 0 Then Exit;
    C := -1;
    For J := 0 To MaxTcp - 1 Do
      If (C < 0) And Not Conn[J].Used Then C := J;
    If C < 0 Then
    Begin
      PSockClose(S);
      LogMsg('Connexion TCP de ' + IpStr(Ip) + ' refus'#130'e : ' + IStr(MaxTcp) + ' connexions d'#130'j'#133'.');
      Exit;
    End;
    Inc(ConnGen); Inc(StTcpConn);
    Conn[C].Used := True; Conn[C].Waiting := False; Conn[C].S := S; Conn[C].Ip := Ip; Conn[C].Port := Port;
    Conn[C].T0 := PTicks; Conn[C].Gen := ConnGen; Conn[C].InLen := 0; Conn[C].OutLen := 0; Conn[C].OutPos := 0;
  End;
End;

{ requetes completes recues sur une connexion TCP (une a la fois) }
Procedure TcpTry(C : LongInt);
Var L, R, Res, QT : LongInt; Nm : String;
Begin
  While Conn[C].Used And (Not Conn[C].Waiting) And (Conn[C].OutLen = 0) And (Conn[C].InLen >= 2) Do
  Begin
    L := Get16(@Conn[C].InB, 0);
    If (L < 12) Or (L > SizeOf(Conn[C].InB) - 2) Then
    Begin
      ConnClose(C);
      Exit;
    End;
    If Conn[C].InLen < L + 2 Then Exit;
    StBytesIn := StBytesIn + L + 2;
    R := Process(@Conn[C].InB[2], L, Conn[C].Ip, C, True, Res, Nm, QT);
    Move(Conn[C].InB[L + 2], Conn[C].InB[0], Conn[C].InLen - L - 2);
    Conn[C].InLen := Conn[C].InLen - L - 2;
    If Res = rDrop Then
    Begin
      ConnClose(C);
      Exit;
    End;
    CountQuery(QT, True);
    CountRes(Res);
    If Res <> rFwd Then QLogAdd(Conn[C].Ip, True, Nm, QT, ResName(Res), '');
    If R > 0 Then
    Begin
      Set16(@Conn[C].OutB, 0, R);
      Move(RB[0], Conn[C].OutB[2], R);
      Conn[C].OutLen := R + 2; Conn[C].OutPos := 0;
      StBytesOut := StBytesOut + R + 2;
    End
    Else If Res = rFwd Then Conn[C].Waiting := True;
  End;
End;

Procedure TcpRead(C : LongInt);
Var N : LongInt;
Begin
  If Conn[C].InLen >= SizeOf(Conn[C].InB) Then
  Begin
    ConnClose(C);
    Exit;
  End;
  N := PRecv(Conn[C].S, @Conn[C].InB[Conn[C].InLen], SizeOf(Conn[C].InB) - Conn[C].InLen);
  If N = -1 Then Exit;
  If N <= 0 Then
  Begin
    { fin de la connexion : ce qui reste a envoyer est perdu }
    ConnClose(C);
    Exit;
  End;
  Conn[C].InLen := Conn[C].InLen + N;
  Conn[C].T0 := PTicks;
  TcpTry(C);
End;

Procedure TcpPump(C : LongInt);
Var N : LongInt;
Begin
  N := PSend(Conn[C].S, @Conn[C].OutB[Conn[C].OutPos], Conn[C].OutLen - Conn[C].OutPos);
  If N < 0 Then
  Begin
    ConnClose(C);
    Exit;
  End;
  Conn[C].OutPos := Conn[C].OutPos + N;
  If N > 0 Then Conn[C].T0 := PTicks;
  If Conn[C].OutPos >= Conn[C].OutLen Then
  Begin
    Conn[C].OutLen := 0; Conn[C].OutPos := 0;
    TcpTry(C);
  End;
End;

Procedure ReloadZones(Why : String);
Var Bad : LongInt; Err : String;
Begin
  Bad := LoadZones(SZ, SBuf, Err);
  ZoneStamp := PStamp(ZonePath);
  LoadHosts;
  If Bad < 0 Then LogMsg('Zones : ' + Err + '.')
  Else
  Begin
    LogMsg('Zones ' + Why + ' : ' + IStr(SZ.NZone) + ' zone(s), ' + IStr(SZ.NRec) + ' enregistrement(s) ; HOSTS : ' +
           IStr(HN) + ' nom(s).');
    If Bad > 0 Then LogMsg('Zones : ' + IStr(Bad) + ' ligne(s) ignor'#130'e(s), ' + Err + '.');
  End;
End;

Procedure QPush(Op : LongInt);
Var N : LongInt;
Begin
  N := (QTail + 1) Mod 16;
  If N = QHead Then Exit;
  QOp[QTail] := Op;
  QTail := N;
End;

Procedure DoCommands;
Var Op : LongInt;
Begin
  While QHead <> QTail Do
  Begin
    Op := QOp[QHead];
    QHead := (QHead + 1) Mod 16;
    Case Op Of
      qReload :
        Begin
          ReloadZones('recharg'#130'es');
          CacheFlush;
        End;
      qFlush :
        Begin
          CacheFlush;
          LogMsg('Cache vid'#130'.');
        End;
      qStatReset : StatsReset;
      qUpstream : UpdateUpstream;
    End;
  End;
End;

Var
  HkSlow, HkUp : LongInt;

Procedure Housekeeping;
Var K, Now_ : LongInt;
Begin
  Now_ := PTicks;
  { requetes relayees sans reponse : le second serveur, puis SERVFAIL }
  For K := 0 To MaxPend - 1 Do
    If Pend[K].Used And (Now_ - Pend[K].T0 > 2000 * Pend[K].Tries) Then
    Begin
      If (Pend[K].Tries = 1) And (UpN > 1) Then
      Begin
        Pend[K].Up := 1; Pend[K].Tries := 2;
        Dummy := Ord(PUdpSend(SrvFwd, @Pend[K].Q, Pend[K].QLen, UpIp[1], 53));
      End
      Else PendFail(K);
    End;
  { connexions TCP inactives (10 s) }
  For K := 0 To MaxTcp - 1 Do
    If Conn[K].Used And (Not Conn[K].Waiting) And (Now_ - Conn[K].T0 > 10000) Then ConnClose(K);
  { fichiers modifies a cote (Bloc-notes, Configuration TCP/IP) }
  If Now_ - HkSlow >= 5000 Then
  Begin
    HkSlow := Now_;
    If PStamp(ZonePath) <> ZoneStamp Then ReloadZones('relues (fichier modifi'#130')')
    Else If (HostsPath <> '') And (PStamp(HostsPath) <> HostsStamp) Then LoadHosts
    Else If (HostsPath = '') And CfgHosts Then LoadHosts;
  End;
  If Now_ - HkUp >= 30000 Then
  Begin
    HkUp := Now_;
    UpdateUpstream;
  End;
End;

Procedure ServerLoop;
Var R, W : TFdMask; MaxFd, N, K, L, Ip, Port, LastHk : LongInt; S : String;
Begin
  SrvUdp := -1; SrvTcp := -1; SrvFwd := -1;
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvMsg := 'r'#130'seau indisponible (TCPIP32)';
    LogMsg('Serveur DNS : ' + SrvMsg + '.');
    SrvRun := False;
    Exit;
  End;
  SrvUdp := PUdpOpen(SrvPort);
  If SrvUdp < 0 Then
  Begin
    SrvMsg := 'le port UDP ' + IStr(SrvPort) + ' est d'#130'j'#133' pris';
    LogMsg('Serveur DNS : ' + SrvMsg + '.');
    SrvRun := False;
    Exit;
  End;
  SrvTcp := PListen(SrvPort);
  SrvFwd := PUdpOpen(0);
  For K := 0 To MaxPend - 1 Do Pend[K].Used := False;
  For K := 0 To MaxTcp - 1 Do Conn[K].Used := False;
  CacheFlush;
  IdGen := PTicks;
  ReloadZones('charg'#130'es');
  UpdateUpstream;
  SrvT0 := PTicks; LastHk := 0; HkSlow := PTicks; HkUp := PTicks;
  S := 'Serveur DNS en marche : port ' + IStr(SrvPort) + ' UDP';
  If SrvTcp >= 0 Then S := S + ' et TCP' Else S := S + ' (TCP indisponible)';
  If CfgForward And (UpN > 0) Then
  Begin
    S := S + ', relais vers ' + IpStr(UpIp[0]);
    If UpN > 1 Then S := S + ' et ' + IpStr(UpIp[1]);
  End
  Else If CfgForward Then S := S + ', aucun serveur amont'
  Else S := S + ', sans relais';
  LogMsg(S + '.');
  While Not SrvStop Do
  Begin
    FdZero(R); FdZero(W);
    FdSet(R, SrvUdp); MaxFd := SrvUdp;
    If SrvFwd >= 0 Then
    Begin
      FdSet(R, SrvFwd); MaxFd := MaxI(MaxFd, SrvFwd);
    End;
    If SrvTcp >= 0 Then
    Begin
      FdSet(R, SrvTcp); MaxFd := MaxI(MaxFd, SrvTcp);
    End;
    For K := 0 To MaxTcp - 1 Do
      If Conn[K].Used Then
      Begin
        FdSet(R, Conn[K].S);
        If Conn[K].OutLen > Conn[K].OutPos Then FdSet(W, Conn[K].S);
        MaxFd := MaxI(MaxFd, Conn[K].S);
      End;
    N := PSelect(R, W, MaxFd + 1, 50);
    If N > 0 Then
    Begin
      If FdIsSet(R, SrvUdp) Then
        For K := 1 To 32 Do
        Begin
          L := PUdpRecv(SrvUdp, @UBuf, SizeOf(UBuf), Ip, Port);
          If L <= 0 Then Break;
          OnUdp(L, Ip, Port);
        End;
      If (SrvFwd >= 0) And FdIsSet(R, SrvFwd) Then
        For K := 1 To 32 Do
        Begin
          L := PUdpRecv(SrvFwd, @UBuf, SizeOf(UBuf), Ip, Port);
          If L <= 0 Then Break;
          OnUpstream(L, Ip, Port);
        End;
      If (SrvTcp >= 0) And FdIsSet(R, SrvTcp) Then OnAccept;
      For K := 0 To MaxTcp - 1 Do
        If Conn[K].Used Then
        Begin
          If FdIsSet(R, Conn[K].S) Then TcpRead(K);
          If Conn[K].Used And (Conn[K].OutLen > Conn[K].OutPos) Then TcpPump(K);
        End;
    End
    Else If N < 0 Then PSleep(20);
    DoCommands;
    If PTicks - LastHk >= 250 Then
    Begin
      LastHk := PTicks;
      Housekeeping;
    End;
  End;
  For K := 0 To MaxTcp - 1 Do ConnClose(K);
  PSockClose(SrvUdp); PSockClose(SrvTcp); PSockClose(SrvFwd);
  SrvUdp := -1; SrvTcp := -1; SrvFwd := -1;
  LogMsg('Serveur DNS arr'#136't'#130'.');
  SrvRun := False;
End;

{ ==================================================================== }
{ Essais (/TEST : resultats sur COM1, ou sur la sortie sous Linux)      }
{ ==================================================================== }

Var
  TestOk, TestFail : LongInt;
  TQ : Array[0..1023] Of Byte;
  TQLen : LongInt;
  TR : Array[0..4095] Of Byte;      { reponse recue par le reseau (/NET) }
  TRes : PBytes;                    { reponse examinee : RB ou TR }

Procedure TCheck(Cond : Boolean; S : String);
Begin
  If Cond Then
  Begin
    Inc(TestOk);
    ComOut('OK     ' + S);
  End
  Else
  Begin
    Inc(TestFail);
    ComOut('ECHEC  ' + S);
  End;
End;

{ requete d'essai : nom, type, classe ; Fl : indicateurs ; Edns : OPT }
Procedure MkQuery(Id, Fl : LongInt; Nm : String; QT, QC : LongInt; Edns : Boolean);
Var K, P, L : LongInt;
Begin
  For K := 0 To 11 Do TQ[K] := 0;
  Set16(@TQ, 0, Id); Set16(@TQ, 2, Fl); Set16(@TQ, 4, 1);
  TQLen := 12;
  Nm := Nm + '.';
  P := 1;
  For K := 1 To Length(Nm) Do
    If Nm[K] = '.' Then
    Begin
      L := K - P;
      If L > 0 Then
      Begin
        TQ[TQLen] := L; Inc(TQLen);
        Move(Nm[P], TQ[TQLen], L);
        TQLen := TQLen + L;
      End;
      P := K + 1;
    End;
  TQ[TQLen] := 0; Inc(TQLen);
  Set16(@TQ, TQLen, QT); Set16(@TQ, TQLen + 2, QC);
  TQLen := TQLen + 4;
  If Edns Then
  Begin
    TQ[TQLen] := 0; Set16(@TQ, TQLen + 1, tOPT); Set16(@TQ, TQLen + 3, 4096);
    Set32(@TQ, TQLen + 5, 0); Set16(@TQ, TQLen + 9, 0);
    TQLen := TQLen + 11;
    Set16(@TQ, 10, 1);
  End;
End;

{ pose la requete TQ au serveur (sans reseau) ; rend la longueur }
Function Ask_(Tcp : Boolean; Var Res : LongInt) : LongInt;
Var Nm : String; QT : LongInt;
Begin
  Ask_ := Process(@TQ, TQLen, $7F000001, 5000, Tcp, Res, Nm, QT);
End;

Function RCode : LongInt;
Begin
  RCode := TRes^[3] And 15;
End;

Function RCnt(I : LongInt) : LongInt;
Begin
  RCnt := Get16(TRes, 4 + I * 2);
End;

{ adresse des 4 derniers octets de la reponse }
Function LastIp(N : LongInt) : String;
Begin
  LastIp := IpStr(Get32(TRes, N - 4));
End;

Procedure AddTestRec(Nm : String; T, P : LongInt; D : String);
Begin
  If SZ.NRec >= MaxRec Then Exit;
  SZ.Rec[SZ.NRec].Name := Nm; SZ.Rec[SZ.NRec].Typ := T; SZ.Rec[SZ.NRec].Pref := P;
  SZ.Rec[SZ.NRec].Data := D; SZ.Rec[SZ.NRec].Ttl := 0;
  Inc(SZ.NRec);
End;

Procedure LocalTests;
Var N, Res, K, T, Bad : LongInt; Found : Boolean; R : TRec; S, Err : String;
Begin
  TRes := @RB;
  CfgTtl := 3600; CfgHosts := True; CfgForward := True; CfgLocalOnly := True; UpN := 0; CfgCacheMax := 3600;
  MyIpAddr := $0A00020F; MyMask := -256;
  SampleZones(SZ, $0A00020F, $0A000202);
  AddTestRec('*.essai.os2zero.lan', tA, 0, '10.0.2.99');
  S := '';
  For K := 1 To 110 Do S := S + Chr(65 + K Mod 26);
  For K := 1 To 10 Do AddTestRec('gros.os2zero.lan', tTXT, 0, S);
  SortZones(SZ);
  HN := 1; HName[0] := 'monpc'; HIp[0] := $0A000232;
  ComOut('DNSSRV /TEST : ' + IStr(SZ.NZone) + ' zone, ' + IStr(SZ.NRec) + ' enregistrements d''essai');
  { 1. A }
  MkQuery($1234, $0100, 'serveur.os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((N > 12) And (Get16(@RB, 0) = $1234) And (RCode = 0) And ((RB[2] And 4) <> 0) And (RCnt(1) = 1) And
         (LastIp(N) = '10.0.2.15'), 'A serveur.os2zero.lan -> 10.0.2.15, AA, ' + IStr(N) + ' octets');
  { 2. CNAME suivi }
  MkQuery(2, $0100, 'www.os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 2) And (LastIp(N) = '10.0.2.15'), 'A www.os2zero.lan : CNAME puis A');
  { 3. MX et adresse additionnelle }
  MkQuery(3, $0100, 'os2zero.lan', tMX, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1) And (RCnt(3) = 1) And (LastIp(N) = '10.0.2.15'),
         'MX os2zero.lan : 10 courrier, adresse en section additionnelle');
  { 4. compression : nom de la reponse = pointeur vers la question (C0 0C) }
  T := QuestionEnd(@RB, N);
  TCheck((T > 12) And (RB[T] = $C0) And (RB[T + 1] = 12), 'compression des noms (pointeur C0 0C)');
  { 5. NXDOMAIN }
  MkQuery(5, $0100, 'nexiste.os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 3) And (RCnt(1) = 0) And (RCnt(2) = 1) And ((RB[2] And 4) <> 0) And (Res = rNx),
         'NXDOMAIN nexiste.os2zero.lan avec le SOA');
  { 6. NOERROR sans reponse }
  MkQuery(6, $0100, 'serveur.os2zero.lan', tAAAA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 0) And (RCnt(2) = 1) And (Res = rNoData), 'AAAA serveur.os2zero.lan : NOERROR vide');
  { 7. PTR construit d'apres les A }
  MkQuery(7, $0100, '15.2.0.10.in-addr.arpa', tPTR, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) >= 4) And ((RB[2] And 4) <> 0), 'PTR 15.2.0.10.in-addr.arpa : ' + IStr(RCnt(1)) +
         ' noms');
  { 8. SOA, NS, TXT }
  MkQuery(8, $0100, 'os2zero.lan', tSOA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1), 'SOA os2zero.lan');
  MkQuery(9, $0100, 'os2zero.lan', tNS, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1) And (RCnt(3) = 1), 'NS os2zero.lan et adresse du serveur de noms');
  MkQuery(10, $0100, 'os2zero.lan', tTXT, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1), 'TXT os2zero.lan');
  MkQuery(11, $0100, 'os2zero.lan', tANY, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) >= 5), 'ANY os2zero.lan : ' + IStr(RCnt(1)) + ' enregistrements');
  { 9. nom generique }
  MkQuery(12, $0100, 'x.essai.os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1) And (LastIp(N) = '10.0.2.99'), 'nom generique *.essai.os2zero.lan');
  { 10. HOSTS et son inverse }
  MkQuery(13, $0100, 'monpc', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1) And (LastIp(N) = '10.0.2.50'), 'HOSTS : monpc -> 10.0.2.50');
  MkQuery(14, $0100, '50.2.0.10.in-addr.arpa', tPTR, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1), 'HOSTS : PTR 50.2.0.10.in-addr.arpa');
  { 11. majuscules : meme reponse, question rendue telle quelle }
  MkQuery(15, $0100, 'SERVEUR.Os2Zero.LAN', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1) And (RB[13] = Ord('S')) And (RB[21] = Ord('O')), 'SERVEUR.Os2Zero.LAN (casse gardee)');
  { 12. erreurs }
  MkQuery(16, $1100, 'os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((N >= 12) And (RCode = 4), 'code d''operation 2 (STATUS) : NOTIMP');
  MkQuery(17, $0100, 'os2zero.lan', tA, 1, False);
  Set16(@TQ, 4, 0);
  N := Ask_(False, Res);
  TCheck((N = 12) And (RCode = 1), 'aucune question : FORMERR');
  MkQuery(18, $0100, 'os2zero.lan', tAXFR, 1, False);
  N := Ask_(False, Res);
  TCheck(RCode = 5, 'AXFR : REFUSED');
  MkQuery(19, $0100, 'version.bind', tTXT, 3, False);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(1) = 1), 'CH TXT version.bind');
  MkQuery(20, $0100, 'www.exemple.com', tA, 1, False);
  N := Ask_(False, Res);
  TCheck(RCode = 5, 'nom hors zone sans serveur amont : REFUSED');
  MkQuery(21, $0000, 'www.exemple.com', tA, 1, False);
  N := Ask_(False, Res);
  TCheck(RCode = 5, 'nom hors zone sans recursion (RD=0) : REFUSED');
  MkQuery(22, $8100, 'serveur.os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  TCheck((N = 0) And (Res = rDrop), 'message deja reponse (QR) : ignore');
  { 13. EDNS0 }
  MkQuery(23, $0100, 'serveur.os2zero.lan', tA, 1, True);
  N := Ask_(False, Res);
  TCheck((RCode = 0) And (RCnt(3) = 1) And (Get16(@RB, N - 10) = tOPT), 'EDNS0 : OPT rendu');
  { 14. troncature UDP, TCP complet }
  MkQuery(24, $0100, 'gros.os2zero.lan', tTXT, 1, False);
  N := Ask_(False, Res);
  TCheck((N <= 512) And ((RB[2] And 2) <> 0), 'UDP 512 octets : TC (' + IStr(RCnt(1)) + ' TXT sur 10)');
  N := Ask_(True, Res);
  TCheck(((RB[2] And 2) = 0) And (RCnt(1) = 10), 'TCP : 10 TXT, ' + IStr(N) + ' octets');
  MkQuery(25, $0100, 'gros.os2zero.lan', tTXT, 1, True);
  N := Ask_(False, Res);
  TCheck((RCnt(1) > 3) And (N <= 1232), 'EDNS0 4096 -> 1232 octets : ' + IStr(RCnt(1)) + ' TXT, ' + IStr(N) + ' octets');
  { 15. cache }
  MkQuery(26, $0100, 'serveur.os2zero.lan', tA, 1, False);
  N := Ask_(False, Res);
  CacheFlush;
  CacheStore('serveur.os2zero.lan', tA, @RB, N);
  K := CacheFind('serveur.os2zero.lan', tA);
  TCheck((K >= 0) And (Cache[K].Ttl = 3600), 'cache : reponse gardee (TTL 3600 s)');
  { 16. fichier des zones : ecrit puis relu }
  N := FormatZones(SZ, GBuf);
  Bad := ParseZones(GZ, GBuf, N, Err);
  Found := (Bad = 0) And (GZ.NRec = SZ.NRec) And (GZ.NZone = SZ.NZone);
  TCheck(Found, 'DNSZONE.TXT ecrit (' + IStr(N) + ' octets) puis relu : ' + IStr(GZ.NRec) + ' enregistrements');
  R.Ttl := 0;
  S := ParseRecLine('mail 300 MX 5 courrier', 'os2zero.lan', R);
  TCheck((S = '') And (R.Name = 'mail.os2zero.lan') And (R.Ttl = 300) And (R.Pref = 5) And
         (R.Data = 'courrier.os2zero.lan'), 'ligne "mail 300 MX 5 courrier" de la zone os2zero.lan');
  R.Ttl := 0;
  S := ParseRecLine('@ TXT "a ; b"', 'os2zero.lan', R);
  TCheck((S = '') And (R.Name = 'os2zero.lan') And (R.Data = 'a ; b'), 'TXT entre guillemets');
  TCheck(RevParse('15.2.0.10.in-addr.arpa', K) And (K = $0A00020F) And Not RevParse('2.0.10.in-addr.arpa', K),
         'noms inverses');
  TCheck(ValidName('www.os2zero.lan') And ValidName('*.essai.lan') And Not ValidName('a..b') And
         Not ValidName('w w.lan') And Not ValidName('a.*.lan'), 'noms valides');
End;

{$IFDEF OS2PC}
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';

Function TSrvThread(P : LongInt) : LongInt;
Begin
  TSrvThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  ServerLoop;
End;

{ attend une reponse UDP (3 s au plus) }
Function TWaitUdp(S : LongInt) : LongInt;
Var T, N, Ip, Port : LongInt; R, W : TFdMask;
Begin
  TWaitUdp := -1;
  T := PTicks;
  Repeat
    FdZero(R); FdZero(W); FdSet(R, S);
    Dummy := PSelect(R, W, S + 1, 200);
    N := PUdpRecv(S, @TR, SizeOf(TR), Ip, Port);
    If N > 0 Then
    Begin
      TWaitUdp := N;
      Exit;
    End;
  Until PTicks - T > 3000;
End;

{ requetes envoyees au serveur par la boucle locale (/TEST /NET) }
Procedure NetTests;
Var S, N, T, K, Tid : LongInt; A : Array[0..15] Of Byte; Nm : String;
Begin
  SrvPort := CfgPort;
  If OptPort > 0 Then SrvPort := OptPort;
  SrvStop := False; SrvRun := True; SrvUdp := -1;
  NetOk := PNetInit;
  TCheck(NetOk, 'TCPIP32 : sock_init, adresse ' + IpStr(MyIpAddr));
  If Not NetOk Then Exit;
  If DosCreateThread(LongInt(@Tid), LongInt(@TSrvThread), 0, 0, 262144) <> 0 Then
  Begin
    TCheck(False, 'fil du serveur');
    Exit;
  End;
  T := PTicks;
  While SrvRun And (SrvUdp < 0) And (PTicks - T < 15000) Do PSleep(50);
  PSleep(300);
  TCheck(SrvUdp >= 0, 'serveur en marche sur le port ' + IStr(SrvPort) + ' (UDP et TCP : ' + IStr(Ord(SrvTcp >= 0)) + ')');
  If SrvUdp < 0 Then Exit;
  TRes := @TR;
  ComOut('Zones : ' + IStr(SZ.NZone) + ', enregistrements : ' + IStr(SZ.NRec) + ', HOSTS : ' + IStr(HN) +
         ', amont : ' + IStr(UpN));
  { UDP par la boucle locale }
  S := PUdpOpen(0);
  MkQuery($4242, $0100, 'version.bind', tTXT, 3, False);
  Dummy := Ord(PUdpSend(S, @TQ, TQLen, $7F000001, SrvPort));
  N := TWaitUdp(S);
  TCheck((N > 12) And (Get16(@TR, 0) = $4242) And (RCnt(1) = 1), 'UDP 127.0.0.1 : version.bind (' + IStr(N) + ' octets)');
  If SZ.NRec > 0 Then
  Begin
    Nm := SZ.Rec[0].Name;
    MkQuery($4343, $0100, Nm, SZ.Rec[0].Typ, 1, False);
    Dummy := Ord(PUdpSend(S, @TQ, TQLen, $7F000001, SrvPort));
    N := TWaitUdp(S);
    TCheck((N > 12) And (RCode = 0) And (RCnt(1) >= 1), 'UDP : ' + TypeName(SZ.Rec[0].Typ) + ' ' + Nm + ' : ' +
           IStr(RCnt(1)) + ' reponse(s)');
  End;
  MkQuery($4444, $0100, 'nexiste-pas.' + SZ.Zone[0], tA, 1, False);
  Dummy := Ord(PUdpSend(S, @TQ, TQLen, $7F000001, SrvPort));
  N := TWaitUdp(S);
  TCheck((N > 12) And (RCode = 3), 'UDP : NXDOMAIN nexiste-pas.' + SZ.Zone[0]);
  If UpN > 0 Then
  Begin
    MkQuery($4545, $0100, 'www.gladir.com', tA, 1, False);
    Dummy := Ord(PUdpSend(S, @TQ, TQLen, $7F000001, SrvPort));
    N := TWaitUdp(S);
    If N > 12 Then K := RCode Else K := -1;
    TCheck(N > 12, 'UDP : relais de www.gladir.com vers ' + IpStr(UpIp[0]) + ' : ' + RcodeName(K) + ', ' +
           IStr(RCnt(1)) + ' reponse(s)');
  End;
  PSockClose(S);
  { TCP par la boucle locale }
  S := SockSocket(2, 1, 0);
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2; A[2] := (SrvPort Shr 8) And 255; A[3] := SrvPort And 255; A[4] := 127; A[7] := 1;
  If SockConnect(S, LongInt(@A), 16) = 0 Then
  Begin
    MkQuery($4646, $0100, 'version.bind', tTXT, 3, False);
    Move(TQ[0], TQ[2], TQLen);
    Set16(@TQ, 0, TQLen);
    Dummy := SockSend(S, LongInt(@TQ), TQLen + 2, 0);
    N := 0; T := PTicks;
    Repeat
      K := SockRecv(S, LongInt(@TR) + N, 4000 - N, 0);
      If K > 0 Then N := N + K;
    Until (K <= 0) Or ((N >= 2) And (N >= Get16(@TR, 0) + 2)) Or (PTicks - T > 5000);
    TCheck((N > 14) And (Get16(@TR, 2) = $4646), 'TCP 127.0.0.1 : version.bind (' + IStr(N) + ' octets)');
  End
  Else TCheck(False, 'TCP : connexion a 127.0.0.1:' + IStr(SrvPort));
  Dummy := SockClose(S);
  SrvStop := True;
  T := PTicks;
  While SrvRun And (PTicks - T < 5000) Do PSleep(50);
End;
{$ENDIF}

Procedure SelfTest;
Begin
  TestOk := 0; TestFail := 0;
  ComOut('DNSSRV /TEST : debut (Serveur DNS d''OS2-Zero ' + AppVer + ')');
  LocalTests;
  {$IFDEF OS2PC}
  If OptNet Then
  Begin
    ComOut('DNSSRV /TEST /NET : zones de ' + ZonePath);
    NetTests;
  End;
  {$ENDIF}
  ComOut('DNSSRV /TEST : ' + IStr(TestOk) + ' OK, ' + IStr(TestFail) + ' ECHEC');
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Procedure Usage;
Begin
  WriteLn('DNSSRV - Serveur DNS d''OS2-Zero, version ', AppVer);
  WriteLn;
  WriteLn('  DNSSRV               fenetre du serveur (le serveur demarre avec elle)');
  WriteLn('  DNSSRV /START        lance par CONFIG.SYS (RUN=) : attend le bureau');
  WriteLn('  DNSSRV /MIN          fenetre reduite');
  WriteLn('  DNSSRV /PORT:n       port d''ecoute (53 par defaut), pour cette fois');
  WriteLn('  DNSSRV /TEST [/NET]  essais (resultats sur COM1)');
  WriteLn;
  WriteLn('Zones : ', ZonePath);
  WriteLn('Reglages : ', DataDir, '\DNSSRV.CFG ; journal : ', DataDir, '\DNSSRV.LOG');
End;

Procedure ParseArgs;
Var K : LongInt; A, U : String;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0; OptTest := False; OptNet := False;
  For K := 1 To ParamCount Do
  Begin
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
    Else If U = '/TEST' Then OptTest := True
    Else If U = '/NET' Then OptNet := True
    Else If Copy(U, 1, 6) = '/PORT:' Then
    Begin
      OptPort := SVal(Copy(A, 7, 10), 0);
      If (OptPort < 1) Or (OptPort > 65535) Then
      Begin
        WriteLn('DNSSRV : port invalide (', Copy(A, 7, 10), ').');
        OptQuit := True;
        Exit;
      End;
    End
    Else
    Begin
      WriteLn('DNSSRV : parametre inconnu ', A, ' (DNSSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
End;

{ fichier des zones absent : zone d'exemple a l'adresse de l'ordinateur }
Procedure EnsureZoneFile;
Var N : LongInt;
Begin
  If PKind(ZonePath) <> 0 Then Exit;
  If Not NetOk Then NetOk := PNetInit;
  SampleZones(GZ, MyIpAddr, MyGw);
  N := FormatZones(GZ, GBuf);
  If WriteAll(ZonePath, @GBuf, N) Then LogMsg('Fichier des zones cr'#130#130' : ' + ZonePath + ' (zone ' + GZ.Zone[0] + ').')
  Else LogMsg('Impossible de cr'#130'er ' + ZonePath + '.');
End;

Procedure CoreInit;
Begin
  SrvUdp := -1; SrvTcp := -1; SrvFwd := -1; SrvRun := False; SrvStop := False; NetOk := False;
  MyIpAddr := 0; MyMask := 0; MyGw := 0; UpN := 0; HN := 0; HostsPath := '';
  QHead := 0; QTail := 0; LogSeq := 0; QlSeq := 0; IdGen := 1; ConnGen := 0;
  SZ.NZone := 0; SZ.NRec := 0; SZ.Serial := 0; GZ.NZone := 0; GZ.NRec := 0; GZ.Serial := 0;
  OptTest := False;
  StatsReset;
  {$IFNDEF OS2PC}
  fpSignal(SIGPIPE, SignalHandler(SIG_IGN));
  {$ENDIF}
  PickDirs;
  CfgLoad;
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Fenetre du serveur (Presentation Manager)                             }
{ ==================================================================== }

Const
  WM_DESTROY = $0002; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MINIMIZE = $400;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000; WS_DISABLED = $40000000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400; BN_CLICKED = 1;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163; LM_SELECTITEM = $0164;
  LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_DELETE = $1B;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  { commandes }
  cmQuit = 100; cmLog = 101; cmReload = 102; cmEditZone = 103;
  cmStart = 110; cmStop = 111; cmRestart = 112; cmFlush = 113; cmStatReset = 114;
  cmRecAdd = 120; cmRecEdit = 121; cmRecDel = 122; cmZones = 123;
  cmView0 = 130;                 { 130 a 133 : Enregistrements, Requetes, Journal, Statistiques }
  cmSettings = 140; cmFwd = 141; cmHosts = 142; cmQLog = 143; cmAuto = 144;
  cmHelp = 150; cmProto = 151; cmAbout = 152;
  idOk = 200; idCancel = 201; idAdd = 202; idDel = 204; idList = 205; idRecList = 206;
  idE0 = 210; idChk0 = 230; idRad0 = 250;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrNavy = $000080; ClrWhite = $FFFFFF; ClrDark = $404040; ClrGreen = $008000;
  ClrRed = $C00000; ClrMaroon = $800000; ClrGray = $808080;
  { types proposes par la boite Enregistrement }
  NTyp = 6;
  TypTab : Array[0..NTyp - 1] Of LongInt = (tA, tCNAME, tMX, tNS, tPTR, tTXT);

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
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, MainFr, MainCl, MenuH, DlgFr, DlgCl, DlgKind, DlgH, DlgRec : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  TxtBuf : Array[0..299] Of Byte;
  PaintH, CW, CH : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  NDlgCtl : LongInt;
  ViewIx : LongInt;               { 0 enregistrements, 1 requetes, 2 journal, 3 statistiques }
  AutoOn, WasRun : Boolean;
  GStamp : LongInt;               { fichier des zones lu par la fenetre }
  TickN : LongInt;
  LastQl, LastLog, LastSt : LongInt;   { vue dessinee (Tick) }
  { controles de la vue Enregistrements }
  RecList : LongInt;
  VCtl : Array[0..7] Of LongInt;
  NVCtl : LongInt;
  LCur : Array[0..MaxRec - 1] Of String[72];
  NCur : LongInt;
  LMap : Array[0..MaxRec - 1] Of LongInt;   { ligne -> enregistrement de GZ }
  WBuf : TFileBuf;                { CONFIG.SYS recrit }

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
  Bar(Hps, X1, Y1, X2, Y1 + 1, ClrGray); Bar(Hps, X1, Y1 + 1, X2, Y1 + 2, ClrWhite);
  Bar(Hps, X1, Y2 - 2, X2, Y2 - 1, ClrGray); Bar(Hps, X1, Y2 - 1, X2, Y2, ClrWhite);
  Bar(Hps, X1, Y1, X1 + 1, Y2, ClrGray); Bar(Hps, X1 + 1, Y1, X1 + 2, Y2, ClrWhite);
  Bar(Hps, X2 - 2, Y1, X2 - 1, Y2, ClrGray); Bar(Hps, X2 - 1, Y1, X2, Y2, ClrWhite);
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
  If S >= 86400 Then Ago := IStr(S Div 86400) + ' j ' + IStr((S Div 3600) Mod 24) + ' h'
  Else If S >= 3600 Then Ago := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60) + ' min'
  Else If S >= 60 Then Ago := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s'
  Else Ago := IStr(S) + ' s';
End;

Function Octets(N : LongInt) : String;
Begin
  If N < 10240 Then Octets := IStr(N) + ' o'
  Else If N < 10485760 Then Octets := IStr(N Div 1024) + ' Ko'
  Else Octets := IStr(N Div 1048576) + ' Mo';
End;

Function ViewName(V : LongInt) : String;
Begin
  Case V Of
    0 : ViewName := 'Enregistrements des zones';
    1 : ViewName := 'Requ'#136'tes r'#130'centes';
    2 : ViewName := 'Journal';
  Else
    ViewName := 'Statistiques';
  End;
End;

Function Pct(A, B : LongInt) : String;
Begin
  If B <= 0 Then Pct := ''
  Else Pct := ' (' + IStr((A * 100 + B Div 2) Div B) + ' %)';
End;

Function UpText : String;
Var S : String;
Begin
  If Not CfgForward Then S := 'Relais : d'#130'sactiv'#130' (noms hors zone : REFUSED)'
  Else If UpN = 0 Then S := 'Relais : aucun serveur amont (Options -> Param'#138'tres)'
  Else
  Begin
    S := 'Relais vers ' + IpStr(UpIp[0]);
    If UpN > 1 Then S := S + ' et ' + IpStr(UpIp[1]);
    If SrvRun Then S := S + ' - cache : ' + IStr(CacheCount) + ' r'#130'ponse(s)';
    If CfgLocalOnly Then S := S + ' - r'#130'seau local';
  End;
  UpText := S;
End;

Procedure PaintMain(H : LongInt);
Var Hps, K, J, Y, W, Cols, Rows, N, LX : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Cols := (W - 40) Div 8;
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Serveur DNS d''OS2-Zero (RFC 1035, port ' + IStr(SrvPort) + ' UDP et TCP)', ClrWhite);
  { etat }
  Groove(Hps, 8, 48, W - 8, 146, 'Serveur');
  If SrvRun And (SrvUdp >= 0) Then
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrGreen);
    S := 'En marche depuis ' + Ago(PTicks - SrvT0) + ' - ' + IStr(StQ) + ' requ'#136'te(s)';
    If SrvTcp < 0 Then S := S + ' (TCP indisponible)';
  End
  Else If SrvRun Then
  Begin
    Bar(Hps, 20, 64, 32, 76, $C0C000);
    S := 'D'#130'marrage...';
  End
  Else
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrRed);
    S := 'Arr'#136't'#130' : aucune r'#130'ponse aux requ'#136'tes DNS';
    If SrvMsg <> '' Then S := 'Arr'#136't'#130' : ' + SrvMsg;
  End;
  Txt(Hps, 40, 62, Copy(S, 1, Cols - 3), 0);
  S := 'Zones : ' + IStr(GZ.NZone) + '   Enregistrements : ' + IStr(GZ.NRec);
  If CfgHosts Then S := S + '   HOSTS : ' + IStr(HN) + ' nom(s)' Else S := S + '   HOSTS : non';
  If AutoOn Then S := S + '   Avec OS/2 : oui' Else S := S + '   Avec OS/2 : non';
  Txt(Hps, 20, 80, Copy(S, 1, Cols), 0);
  Txt(Hps, 20, 98, Copy(UpText, 1, Cols), ClrDark);
  Txt(Hps, 20, 118, Copy('Fichier des zones : ' + ZonePath, 1, Cols), ClrMaroon);
  { vue choisie (menu Affichage) }
  If ViewIx = 0 Then
  Begin
    Groove(Hps, 8, 162, W - 8, PaintH - 8, ViewName(ViewIx));
    Txt(Hps, 20, 176, PadR('Nom', 25) + PadR('Type', 6) + 'Donn'#130'es', ClrNavy);
    Dummy := WinEndPaint(Hps);
    Exit;
  End;
  Groove(Hps, 8, 162, W - 8, PaintH - 8, ViewName(ViewIx));
  Rows := (PaintH - 14 - 178) Div 16;
  Y := 178;
  Case ViewIx Of
    1 :
      Begin
        Txt(Hps, 20, Y, PadR('Heure', 9) + PadR('Client', 16) + PadR('P', 2) + PadR('Nom', 23) + PadR('Type', 6) +
            'R'#130'sultat', ClrNavy);
        Y := Y + 18;
        If QlSeq = 0 Then Txt(Hps, 20, Y, 'Aucune requ'#136'te pour l''instant.', ClrDark);
        N := 0; K := QlSeq - 1;
        While (K >= 0) And (K > QlSeq - 1 - QLogN) And (N < Rows - 1) Do
        Begin
          J := K Mod QLogN;
          S := PadR(QlTime[J], 9) + PadR(IpStr(QlIp[J]), 16) + PadR(QlProto[J], 2) + PadR(QlName[J], 23) +
               PadR(QlType[J], 6) + QlRes[J];
          If (Pos('NXDOMAIN', QlRes[J]) > 0) Or (Pos('REFUSED', QlRes[J]) > 0) Or (Pos('FAIL', QlRes[J]) > 0) Then
            Txt(Hps, 20, Y, Copy(S, 1, Cols), ClrMaroon)
          Else Txt(Hps, 20, Y, Copy(S, 1, Cols), 0);
          Y := Y + 16; Inc(N); Dec(K);
        End;
      End;
    2 :
      Begin
        { lignes longues coupees (suite en retrait), les plus recentes en bas }
        N := 0; K := LogSeq - 1;
        While (K >= 0) And (K >= LogSeq - 200) And (N < Rows) Do
        Begin
          S := Copy(LogRing[K Mod 200], 12, 110);
          J := 1;
          If Length(S) > Cols Then J := 1 + (Length(S) - Cols + Cols - 10) Div (Cols - 9);
          If N + J > Rows Then Break;
          N := N + J; Dec(K);
        End;
        Inc(K);
        While K <= LogSeq - 1 Do
        Begin
          S := Copy(LogRing[K Mod 200], 12, 110);
          Txt(Hps, 20, Y, Copy(S, 1, Cols), 0);
          Y := Y + 16;
          Delete(S, 1, Cols);
          While S <> '' Do
          Begin
            Txt(Hps, 20 + 72, Y, Copy(S, 1, Cols - 9), 0);
            Delete(S, 1, Cols - 9);
            Y := Y + 16;
          End;
          Inc(K);
        End;
      End;
  Else
    Begin
      LX := W Div 2 + 4;
      Txt(Hps, 20, Y, 'Requ'#136'tes : ' + IStr(StQ) + ' (UDP ' + IStr(StUdp) + ', TCP ' + IStr(StTcp) + ')', 0);
      Txt(Hps, LX, Y, 'Connexions TCP : ' + IStr(StTcpConn), 0);
      Y := Y + 20;
      Txt(Hps, 20, Y, 'R'#130'ponses des zones :', ClrNavy);
      Txt(Hps, LX, Y, 'Types demand'#130's :', ClrNavy);
      Y := Y + 18;
      Txt(Hps, 28, Y, 'Avec r'#130'ponse : ' + IStr(StLocal) + Pct(StLocal, StQ), 0);
      Txt(Hps, LX + 8, Y, 'A : ' + IStr(StTypA) + '   AAAA : ' + IStr(StTypAAAA), 0);
      Y := Y + 16;
      Txt(Hps, 28, Y, 'Sans r'#130'ponse (NOERROR) : ' + IStr(StNoData), 0);
      Txt(Hps, LX + 8, Y, 'PTR : ' + IStr(StTypPtr) + '   MX : ' + IStr(StTypMx), 0);
      Y := Y + 16;
      Txt(Hps, 28, Y, 'NXDOMAIN : ' + IStr(StNx), 0);
      Txt(Hps, LX + 8, Y, 'Autres : ' + IStr(StTypOther), 0);
      Y := Y + 20;
      Txt(Hps, 20, Y, 'Relais :', ClrNavy);
      Txt(Hps, LX, Y, 'Erreurs :', ClrNavy);
      Y := Y + 18;
      Txt(Hps, 28, Y, 'Relay'#130'es : ' + IStr(StFwd) + '   r'#130'ponses : ' + IStr(StUpAns), 0);
      Txt(Hps, LX + 8, Y, 'REFUSED : ' + IStr(StRefused), 0);
      Y := Y + 16;
      Txt(Hps, 28, Y, 'Servies par le cache : ' + IStr(StCache) + Pct(StCache, StCache + StFwd), 0);
      Txt(Hps, LX + 8, Y, 'SERVFAIL : ' + IStr(StServFail), 0);
      Y := Y + 16;
      If SrvRun Then Txt(Hps, 28, Y, 'Dans le cache : ' + IStr(CacheCount) + ' r'#130'ponse(s)', 0);
      Txt(Hps, LX + 8, Y, 'FORMERR : ' + IStr(StFormErr) + '   NOTIMP : ' + IStr(StNotImp), 0);
      Y := Y + 20;
      Txt(Hps, 20, Y, 'Octets re'#135'us : ' + Octets(StBytesIn) + '   envoy'#130's : ' + Octets(StBytesOut), ClrDark);
    End;
  End;
  Dummy := WinEndPaint(Hps);
End;

{ --- menus (gabarit de PM) --- }

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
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

Procedure MAttr(Id, Mask : LongInt; On_ : Boolean);
Var A : LongInt;
Begin
  If On_ Then A := Mask Else A := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, Mask Or (A Shl 16));
End;

Procedure MenuState;
Var K : LongInt;
Begin
  If MenuH = 0 Then Exit;
  MAttr(cmStart, MIA_DISABLED, SrvRun);
  MAttr(cmStop, MIA_DISABLED, Not SrvRun);
  MAttr(cmRestart, MIA_DISABLED, Not SrvRun);
  MAttr(cmFlush, MIA_DISABLED, Not SrvRun);
  MAttr(cmFwd, MIA_CHECKED, CfgForward);
  MAttr(cmHosts, MIA_CHECKED, CfgHosts);
  MAttr(cmQLog, MIA_CHECKED, CfgQLog);
  MAttr(cmAuto, MIA_CHECKED, AutoOn);
  For K := 0 To 3 Do MAttr(cmView0 + K, MIA_CHECKED, K = ViewIx);
End;

{ --- CONFIG.SYS : RUN=...DNSSRV.EXE /START /MIN --- }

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
  { lance par DETACH ou depuis le dossier courant : nom sans chemin }
  If (S = '') Or (Pos(':', S) = 0) Then S := 'C:\DNSSRV.EXE';
  MyExe := UpStr(S);
End;

Function AutoStartOn : Boolean;
Var N, K : LongInt; L : String; On_ : Boolean;
Begin
  On_ := False;
  N := ReadAll(CfgSysPath, GBuf);
  L := '';
  For K := 0 To N Do
    If (K = N) Or (GBuf[K] = 10) Or (GBuf[K] = 13) Then
    Begin
      L := UpStr(Trim(L));
      If (Copy(L, 1, 4) = 'RUN=') And (Pos('DNSSRV', L) > 0) Then On_ := True;
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(GBuf[K]);
  AutoStartOn := On_;
End;

Function SetAutoStart(On_ : Boolean) : Boolean;
Var N, K, O : LongInt; L, U : String; Done : Boolean;

  Procedure Put(S : String);
  Begin
    S := S + Crlf;
    If O + Length(S) <= SizeOf(WBuf) Then
    Begin
      Move(S[1], WBuf[O], Length(S));
      O := O + Length(S);
    End;
  End;

Begin
  SetAutoStart := False;
  N := ReadAll(CfgSysPath, GBuf);
  If (N < 0) Or (N >= SizeOf(GBuf) - 1) Then Exit;
  O := 0;
  L := ''; Done := False;
  For K := 0 To N Do
    If (K = N) Or (GBuf[K] = 10) Then
    Begin
      If (Length(L) > 0) And (L[Length(L)] = #13) Then Delete(L, Length(L), 1);
      U := UpStr(Trim(L));
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('DNSSRV', U) > 0) Then
      Begin
        If On_ And Not Done Then
        Begin
          Put('RUN=' + MyExe + ' /START /MIN');
          Done := True;
        End;
      End
      Else If (K < N) Or (L <> '') Then Put(L);
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(GBuf[K]);
  If On_ And Not Done Then Put('RUN=' + MyExe + ' /START /MIN');
  SetAutoStart := WriteAll(CfgSysPath, @WBuf, O);
  AutoOn := AutoStartOn;
  If AutoOn Then LogMsg('Ligne RUN=' + MyExe + ' /START /MIN ajout'#130'e '#133' ' + CfgSysPath + '.')
  Else LogMsg('Ligne RUN=...DNSSRV retir'#130'e de ' + CfgSysPath + '.');
End;

{ --- serveur : fil d'execution --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  { fil preempte par la minuterie : le bureau reste vivant }
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  ServerLoop;
  Dummy := WinPostMsg(MainCl, WM_TIMER, 1, 0);
End;

Procedure StartServer;
Var T : LongInt;
Begin
  If SrvRun Then Exit;
  SrvStop := False;
  SrvMsg := '';
  SrvUdp := -1;
  SrvRun := True;
  If DosCreateThread(LongInt(@SrvTid), LongInt(@SrvThread), 0, 0, 262144) <> 0 Then
  Begin
    SrvRun := False;
    SrvMsg := 'impossible de cr'#130'er le fil du serveur';
  End;
  T := PTicks;
  While SrvRun And (SrvUdp < 0) And (PTicks - T < 2000) Do PSleep(50);
End;

Procedure StopServer;
Var T : LongInt;
Begin
  If Not SrvRun Then Exit;
  SrvStop := True;
  T := PTicks;
  While SrvRun And (PTicks - T < 5000) Do PSleep(50);
End;

{ --- zones de la fenetre (GZ) --- }

Procedure GLoad;
Var Bad : LongInt; Err : String;
Begin
  Bad := LoadZones(GZ, GBuf, Err);
  GStamp := PStamp(ZonePath);
  If Bad > 0 Then LogMsg('Fichier des zones : ' + IStr(Bad) + ' ligne(s) ignor'#130'e(s), ' + Err + '.');
End;

{ enregistre GZ et demande au serveur de relire le fichier }
Function GSave : Boolean;
Var N : LongInt;
Begin
  SortZones(GZ);
  If GZ.Serial < DaySerial Then GZ.Serial := DaySerial Else Inc(GZ.Serial);
  N := FormatZones(GZ, GBuf);
  GSave := WriteAll(ZonePath, @GBuf, N);
  GStamp := PStamp(ZonePath);
  If SrvRun Then QPush(qReload);
End;

Procedure SaveErr;
Begin
  Dummy := Ask('Impossible d'''#130'crire ' + ZonePath + ' (disque en lecture seule ?).', 'Zones', MB_OK Or MB_ICONERROR);
End;

Function RecLine(K : LongInt) : String;
Var S, D : String;
Begin
  S := GZ.Rec[K].Name;
  If Length(S) > 24 Then S := Copy(S, 1, 23) + '~';
  Case GZ.Rec[K].Typ Of
    tMX : D := IStr(GZ.Rec[K].Pref) + ' ' + GZ.Rec[K].Data;
    tTXT : D := '"' + GZ.Rec[K].Data + '"';
  Else
    D := GZ.Rec[K].Data;
  End;
  If GZ.Rec[K].Ttl > 0 Then D := D + ' (' + IStr(GZ.Rec[K].Ttl) + ' s)';
  RecLine := Copy(PadR(S, 25) + PadR(TypeName(GZ.Rec[K].Typ), 6) + D, 1, 72);
End;

{ liste de la vue Enregistrements : zones (en tete) et enregistrements ;
  seules les lignes changees sont recrites }
Procedure FillRecList;
Var K, J, N : LongInt; Done : Array[0..MaxRec - 1] Of Boolean; S : String;

  Procedure Put(T : String; Map : LongInt);
  Begin
    If N >= MaxRec Then Exit;
    LMap[N] := Map;
    If N < NCur Then
    Begin
      If LCur[N] <> T Then
      Begin
        Dummy := WinSendMsg(RecList, LM_SETITEMTEXT, N, Z(T));
        LCur[N] := T;
      End;
    End
    Else
    Begin
      Dummy := WinSendMsg(RecList, LM_INSERTITEM, -1, Z(T));
      LCur[N] := T;
    End;
    Inc(N);
  End;

Begin
  If RecList = 0 Then Exit;
  N := 0;
  For K := 0 To GZ.NRec - 1 Do Done[K] := False;
  For J := 0 To GZ.NZone - 1 Do
  Begin
    Put('--- zone ' + GZ.Zone[J] + ' (SOA et autorit'#130') ---', -1 - J);
    For K := 0 To GZ.NRec - 1 Do
      If (Not Done[K]) And (ZoneOf(GZ, GZ.Rec[K].Name) = J) Then
      Begin
        Done[K] := True;
        Put(RecLine(K), K);
      End;
  End;
  S := '';
  For K := 0 To GZ.NRec - 1 Do
    If Not Done[K] Then
    Begin
      If S = '' Then Put('--- hors des zones ---', -1000);
      S := 'x';
      Put(RecLine(K), K);
    End;
  If GZ.NRec + GZ.NZone = 0 Then Put('(aucun enregistrement : Zones -> Ajouter un enregistrement)', -1000);
  If NCur < N Then NCur := N;
  While NCur > N Do
  Begin
    Dec(NCur);
    Dummy := WinSendMsg(RecList, LM_DELETEITEM, NCur, 0);
  End;
End;

Function SelRec : LongInt;
Var R : LongInt;
Begin
  SelRec := -1;
  If RecList = 0 Then Exit;
  R := WinSendMsg(RecList, LM_QUERYSELECTION, -1, 0);
  If (R >= 0) And (R < NCur) Then
    If LMap[R] >= 0 Then SelRec := LMap[R];
End;

Procedure SelectRec(Ix : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NCur - 1 Do
    If LMap[K] = Ix Then
    Begin
      Dummy := WinSendMsg(RecList, LM_SELECTITEM, K, 1);
      Exit;
    End;
End;

{ controles de la vue Enregistrements (liste et boutons a droite) }
Procedure ClearView;
Var K : LongInt;
Begin
  For K := 0 To NVCtl - 1 Do Dummy := WinDestroyWindow(VCtl[K]);
  NVCtl := 0; RecList := 0; NCur := 0;
End;

Procedure VAdd(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt);
Var C : LongInt;
Begin
  If NVCtl > 7 Then Exit;
  C := WinCreateWindow(MainCl, Cls, Z(T), WS_VISIBLE Or WS_TABSTOP Or Style, X, CH - Y - H, W, H, MainCl, HWND_TOP,
                       Id, 0, 0);
  If C = 0 Then Exit;
  VCtl[NVCtl] := C;
  Inc(NVCtl);
  If Id = idRecList Then RecList := C;
End;

Procedure BuildView;
Var BX : LongInt;
Begin
  ClearView;
  If ViewIx <> 0 Then Exit;
  BX := CW - 156;
  VAdd(WC_LISTBOX, '', 0, 16, 194, MaxI(100, BX - 26), MaxI(40, CH - 16 - 194), idRecList);
  VAdd(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON, BX, 194, 136, 26, cmRecAdd);
  VAdd(WC_BUTTON, 'Modifier...', BS_PUSHBUTTON, BX, 226, 136, 26, cmRecEdit);
  VAdd(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON, BX, 258, 136, 26, cmRecDel);
  VAdd(WC_BUTTON, 'Zones...', BS_PUSHBUTTON, BX, 300, 136, 26, cmZones);
  FillRecList;
  If NCur > 1 Then Dummy := WinSendMsg(RecList, LM_SELECTITEM, 1, 1);
End;

Procedure InvalBand(Y1, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := CH - Y2; Rc[2] := CW; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(MainCl, LongInt(@Rc), 0);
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
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 120, 0);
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DnsSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, Id);
End;

Function CheckBox(Id : LongInt; S : String; On_ : Boolean; X, Y : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, S, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, Length(S) * 8 + 28, 22, Id);
  GrayBg(C);
  If On_ Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  CheckBox := C;
End;

{ 1 : parametres (Options -> Parametres) }
Procedure OpenSettings;
Begin
  DlgOpen(1, 'Param'#138'tres du Serveur DNS', 560, 420);
  Lbl('Port d'''#130'coute (UDP et TCP, 53 par d'#130'faut) :', 12, 14, 360);
  Dummy := Entry(idE0, IStr(CfgPort), 380, 14, 90);
  Lbl('Serveur DNS amont 1 (vide : celui de TCP/IP) :', 12, 44, 360);
  Dummy := Entry(idE0 + 1, CfgUp1, 380, 44, 166);
  Lbl('Serveur DNS amont 2 (facultatif) :', 12, 74, 360);
  Dummy := Entry(idE0 + 2, CfgUp2, 380, 74, 166);
  Lbl('Dur'#130'e de vie des r'#130'ponses des zones (TTL, s) :', 12, 104, 360);
  Dummy := Entry(idE0 + 3, IStr(CfgTtl), 380, 104, 90);
  Lbl('Dur'#130'e maximale dans le cache (s) :', 12, 134, 360);
  Lbl('0 : sans cache', 476, 134, 80);
  Dummy := Entry(idE0 + 4, IStr(CfgCacheMax), 380, 134, 90);
  Dummy := CheckBox(idChk0, 'Relayer les autres noms vers les serveurs amont (r'#130'cursion)', CfgForward, 12, 168);
  Dummy := CheckBox(idChk0 + 1, 'Relais r'#130'serv'#130' au r'#130'seau local (pas de r'#130'solveur ouvert)', CfgLocalOnly, 12, 194);
  Dummy := CheckBox(idChk0 + 2, 'R'#130'pondre aussi pour les noms du fichier HOSTS', CfgHosts, 12, 220);
  Dummy := CheckBox(idChk0 + 3, 'Journal des requ'#136'tes (DNSSRV.LOG)', CfgQLog, 12, 246);
  Dummy := CheckBox(idChk0 + 4, 'Journal du serveur (DNSSRV.LOG)', CfgLog, 12, 272);
  Dummy := CheckBox(idChk0 + 5, 'D'#130'marrer le serveur avec OS/2 (ligne RUN= de CONFIG.SYS)', AutoOn, 12, 298);
  Lbl('Un changement de port red'#130'marre le serveur. Pour que TCP/IP utilise', 12, 330, 540);
  Lbl('ce serveur : IP_DNS=127.0.0.1 (Configuration TCP/IP).', 12, 352, 540);
  Buttons(384);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var P, T, C, V : LongInt; U1, U2 : String; Restart, Auto : Boolean;
Begin
  P := SVal(CtlText(idE0), -1);
  U1 := Trim(CtlText(idE0 + 1)); U2 := Trim(CtlText(idE0 + 2));
  T := SVal(CtlText(idE0 + 3), -1); C := SVal(CtlText(idE0 + 4), -1);
  If (P < 1) Or (P > 65535) Then
  Begin
    Dummy := Ask('Le port doit '#136'tre entre 1 et 65535.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If ((U1 <> '') And Not ParseIp(U1, V)) Or ((U2 <> '') And Not ParseIp(U2, V)) Then
  Begin
    Dummy := Ask('Serveur amont : une adresse IPv4 (exemple : 10.0.2.3), ou vide.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (T < 1) Or (T > 604800) Or (C < 0) Or (C > 86400) Then
  Begin
    Dummy := Ask('TTL : de 1 '#133' 604800 s ; cache : de 0 '#133' 86400 s.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Restart := SrvRun And (P <> SrvPort);
  CfgPort := P; CfgUp1 := U1; CfgUp2 := U2; CfgTtl := T; CfgCacheMax := C;
  CfgForward := Checked(idChk0); CfgLocalOnly := Checked(idChk0 + 1); CfgHosts := Checked(idChk0 + 2);
  CfgQLog := Checked(idChk0 + 3); CfgLog := Checked(idChk0 + 4);
  Auto := Checked(idChk0 + 5);
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\DNSSRV.CFG.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
  If Auto <> AutoOn Then
    If Not SetAutoStart(Auto) Then
      Dummy := Ask('Impossible de modifier ' + CfgSysPath + ' (disque en lecture seule ?).', 'Param'#138'tres',
                   MB_OK Or MB_ICONERROR);
  DlgClose;
  If Restart Then
  Begin
    StopServer;
    SrvPort := CfgPort;
    StartServer;
  End
  Else If Not SrvRun Then SrvPort := CfgPort
  Else
  Begin
    QPush(qUpstream);
    QPush(qFlush);
  End;
  MenuState;
End;

{ 2 : un enregistrement (Ix : -1 nouveau) }
Procedure OpenRecord(Ix : LongInt);
Var K, Sel, X, W : LongInt; R : TRec; C : LongInt;
Begin
  DlgRec := Ix;
  If Ix >= 0 Then R := GZ.Rec[Ix]
  Else
  Begin
    R.Typ := tA; R.Pref := 10; R.Ttl := 0; R.Data := '';
    R.Name := '';
  End;
  If Ix >= 0 Then DlgOpen(2, 'Modifier un enregistrement', 560, 330)
  Else DlgOpen(2, 'Ajouter un enregistrement', 560, 330);
  Lbl('Nom :', 12, 14, 110);
  Dummy := Entry(idE0, R.Name, 130, 14, 416);
  Lbl('Type :', 12, 46, 110);
  Sel := 0;
  For K := 0 To NTyp - 1 Do If TypTab[K] = R.Typ Then Sel := K;
  X := 130;
  For K := 0 To NTyp - 1 Do
  Begin
    W := Length(TypeName(TypTab[K])) * 8 + 36;
    If K = 0 Then C := Ctl(WC_BUTTON, TypeName(TypTab[K]), BS_AUTORADIOBUTTON Or WS_TABSTOP Or WS_GROUP, X, 46, W, 22, idRad0 + K)
    Else C := Ctl(WC_BUTTON, TypeName(TypTab[K]), BS_AUTORADIOBUTTON, X, 46, W, 22, idRad0 + K);
    GrayBg(C);
    If K = Sel Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
    X := X + W + 6;
  End;
  Lbl('Donn'#130'es :', 12, 80, 110);
  Dummy := Entry(idE0 + 1, R.Data, 130, 80, 416);
  Lbl('Priorit'#130' (MX) :', 12, 112, 116);
  Dummy := Entry(idE0 + 2, IStr(R.Pref), 130, 112, 80);
  Lbl('TTL (s, vide : ' + IStr(CfgTtl) + ') :', 240, 112, 200);
  If R.Ttl > 0 Then Dummy := Entry(idE0 + 3, IStr(R.Ttl), 446, 112, 100)
  Else Dummy := Entry(idE0 + 3, '', 446, 112, 100);
  Lbl('A : adresse IPv4 (10.0.2.15) ; CNAME, NS, PTR : nom ; MX : nom du', 12, 150, 540);
  Lbl('serveur de courrier ; TXT : texte. Un nom sans point est compl'#130't'#130, 12, 172, 540);
  Lbl('par la zone ; @ : la zone elle-m'#136'me ; *.zone : nom g'#130'n'#130'rique.', 12, 194, 540);
  Lbl('PTR : le nom peut '#136'tre une adresse (10.0.2.15). Les PTR des adresses', 12, 222, 540);
  Lbl('A sont fabriqu'#130's : inutile de les '#130'crire.', 12, 244, 540);
  Buttons(290);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

{ nom complet : @, nom sans point complete par la zone Zn }
Function DlgName(S, Zn : String) : String;
Begin
  S := LowStr(Trim(S));
  If (Length(S) > 1) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1)
  Else If (S = '@') And (Zn <> '') Then S := Zn
  Else If (S <> '') And (Pos('.', S) = 0) And (Zn <> '') Then S := S + '.' + Zn;
  If (Length(S) > 1) And (S[1] = '.') Then Delete(S, 1, 1);
  DlgName := S;
End;

Procedure RecordOk;
Var R : TRec; K, T, V, Zi : LongInt; Nm, Dt, Zn, Nz, Err : String;
Begin
  T := tA;
  For K := 0 To NTyp - 1 Do If Checked(idRad0 + K) Then T := TypTab[K];
  Zn := '';
  If GZ.NZone > 0 Then Zn := GZ.Zone[0];
  Nm := Trim(CtlText(idE0));
  If (T = tPTR) And ParseIp(Nm, V) Then Nm := RevName(V)
  Else
  Begin
    Nm := DlgName(Nm, Zn);
  End;
  Zi := ZoneOf(GZ, Nm);
  If Zi >= 0 Then Zn := GZ.Zone[Zi];
  Err := '';
  If (Nm = '') Or Not ValidName(Nm) Or (Length(Nm) > 80) Then Err := 'Nom invalide : lettres, chiffres, tirets et points (80 caract'#138'res au plus).';
  R.Name := Nm; R.Typ := T; R.Pref := 0; R.Ttl := 0;
  Dt := Trim(CtlText(idE0 + 1));
  If Err = '' Then
    Case T Of
      tA : If ParseIp(Dt, V) Then R.Data := IpStr(V) Else Err := 'Adresse IPv4 invalide (exemple : 10.0.2.15).';
      tTXT :
        Begin
          If (Length(Dt) >= 2) And (Dt[1] = '"') And (Dt[Length(Dt)] = '"') Then Dt := Copy(Dt, 2, Length(Dt) - 2);
          If (Dt = '') Or (Pos('"', Dt) > 0) Or (Length(Dt) > 120) Then Err := 'Texte : de 1 '#133' 120 caract'#138'res, sans guillemet.'
          Else R.Data := Dt;
        End;
    Else
      Begin
        R.Data := DlgName(Dt, Zn);
        If (R.Data = '') Or Not ValidName(R.Data) Or (Pos('*', R.Data) > 0) Then Err := 'Donn'#130'es : un nom d''h'#244'te (exemple : serveur.' + Zn + ').';
      End;
    End;
  If (Err = '') And (T = tMX) Then
  Begin
    R.Pref := SVal(Trim(CtlText(idE0 + 2)), -1);
    If (R.Pref < 0) Or (R.Pref > 65535) Then Err := 'Priorit'#130' : de 0 '#133' 65535.';
  End;
  If (Err = '') And (Trim(CtlText(idE0 + 3)) <> '') Then
  Begin
    R.Ttl := SVal(Trim(CtlText(idE0 + 3)), -1);
    If (R.Ttl < 1) Or (R.Ttl > 604800) Then Err := 'TTL : de 1 '#133' 604800 secondes, ou vide.';
  End;
  { CNAME : seul enregistrement de son nom (RFC 1034) }
  If Err = '' Then
    For K := 0 To GZ.NRec - 1 Do
      If (K <> DlgRec) And (GZ.Rec[K].Name = R.Name) Then
      Begin
        If (T = tCNAME) Or (GZ.Rec[K].Typ = tCNAME) Then
          Err := 'Un nom qui a un CNAME ne peut pas avoir d''autre enregistrement (' + R.Name + ').';
        If (GZ.Rec[K].Typ = T) And (GZ.Rec[K].Data = R.Data) And (GZ.Rec[K].Pref = R.Pref) Then
          Err := 'Cet enregistrement existe d'#130'j'#133'.';
      End;
  If (Err = '') And (DlgRec < 0) And (GZ.NRec >= MaxRec) Then Err := IStr(MaxRec) + ' enregistrements au plus.';
  If Err <> '' Then
  Begin
    Dummy := Ask(Err, 'Enregistrement', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  { nom hors des zones : proposer la zone parente }
  If (ZoneOf(GZ, R.Name) < 0) And Not RevParse(R.Name, V) And (Pos('.', R.Name) > 0) And (GZ.NZone < MaxZone) Then
  Begin
    Nz := Copy(R.Name, Pos('.', R.Name) + 1, 80);
    If Pos('.', Nz) = 0 Then Nz := R.Name;
    If Ask(R.Name + ' n''appartient '#133' aucune zone. Cr'#130'er la zone ' + Nz + ' (le serveur fera autorit'#130' pour ' +
           'tous ses noms) ?'#10'Non : l''enregistrement est ajout'#130' seul.', 'Enregistrement', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
    Begin
      GZ.Zone[GZ.NZone] := Nz;
      Inc(GZ.NZone);
    End;
  End;
  If DlgRec >= 0 Then GZ.Rec[DlgRec] := R
  Else
  Begin
    GZ.Rec[GZ.NRec] := R;
    Inc(GZ.NRec);
  End;
  If Not GSave Then SaveErr;
  If DlgRec >= 0 Then LogMsg('Enregistrement modifi'#130' : ' + R.Name + ' ' + RecText(R) + '.')
  Else LogMsg('Enregistrement ajout'#130' : ' + R.Name + ' ' + RecText(R) + '.');
  DlgClose;
  FillRecList;
  For K := 0 To GZ.NRec - 1 Do
    If (GZ.Rec[K].Name = R.Name) And (GZ.Rec[K].Typ = R.Typ) And (GZ.Rec[K].Data = R.Data) Then SelectRec(K);
End;

Procedure DeleteRec(Ix : LongInt);
Var K : LongInt; R : TRec;
Begin
  If (Ix < 0) Or (Ix >= GZ.NRec) Then Exit;
  R := GZ.Rec[Ix];
  If Ask('Supprimer l''enregistrement ' + R.Name + ' ' + RecText(R) + ' ?', 'Enregistrement',
         MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  For K := Ix To GZ.NRec - 2 Do GZ.Rec[K] := GZ.Rec[K + 1];
  Dec(GZ.NRec);
  If Not GSave Then SaveErr;
  LogMsg('Enregistrement supprim'#130' : ' + R.Name + ' ' + RecText(R) + '.');
  FillRecList;
End;

{ 3 : zones }
Procedure FillZones;
Var K, J, N, H : LongInt;
Begin
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To GZ.NZone - 1 Do
  Begin
    N := 0;
    For J := 0 To GZ.NRec - 1 Do If ZoneOf(GZ, GZ.Rec[J].Name) = K Then Inc(N);
    Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(PadR(GZ.Zone[K], 34) + IStr(N) + ' enreg.'));
  End;
  If GZ.NZone > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenZones;
Begin
  DlgOpen(3, 'Zones du Serveur DNS', 560, 318);
  Lbl('Zones dont le serveur fait autorit'#130' (SOA, NXDOMAIN) :', 12, 10, 440);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 390, 170, idList);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 414, 36, 134, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or WS_TABSTOP, 414, 180, 134, 26, idCancel);
  Lbl('Nouvelle zone (exemple : maison.lan) :', 12, 218, 300);
  Dummy := Entry(idE0, '', 12, 244, 390);
  Dummy := Ctl(WC_BUTTON, 'Ajouter', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 414, 242, 134, 26, idAdd);
  Lbl('Zone inverse (in-addr.arpa) : fabriqu'#130'e d''apr'#138's les adresses A.', 12, 280, 540);
  FillZones;
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure ZoneAdd;
Var Nm : String; K : LongInt;
Begin
  Nm := LowStr(Trim(CtlText(idE0)));
  If (Length(Nm) > 1) And (Nm[Length(Nm)] = '.') Then Delete(Nm, Length(Nm), 1);
  If (Nm = '') Or Not ValidName(Nm) Or (Pos('*', Nm) > 0) Or (Length(Nm) > 60) Then
  Begin
    Dummy := Ask('Nom de zone invalide (exemple : maison.lan).', 'Zones', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  For K := 0 To GZ.NZone - 1 Do
    If GZ.Zone[K] = Nm Then
    Begin
      Dummy := Ask('La zone ' + Nm + ' existe d'#130'j'#133'.', 'Zones', MB_OK Or MB_ICONERROR);
      Exit;
    End;
  If GZ.NZone >= MaxZone Then
  Begin
    Dummy := Ask(IStr(MaxZone) + ' zones au plus.', 'Zones', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  GZ.Zone[GZ.NZone] := Nm;
  Inc(GZ.NZone);
  If Not GSave Then SaveErr;
  LogMsg('Zone ajout'#130'e : ' + Nm + '.');
  Dummy := WinSetWindowText(WinWindowFromID(DlgCl, idE0), Z(''));
  FillZones;
End;

Procedure ZoneDel;
Var I, K, J, N : LongInt; Nm : String;
Begin
  I := WinSendMsg(WinWindowFromID(DlgCl, idList), LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= GZ.NZone) Then Exit;
  Nm := GZ.Zone[I];
  N := 0;
  For K := 0 To GZ.NRec - 1 Do If ZoneOf(GZ, GZ.Rec[K].Name) = I Then Inc(N);
  If Ask('Supprimer la zone ' + Nm + ' et ses ' + IStr(N) + ' enregistrement(s) ?', 'Zones',
         MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  J := 0;
  For K := 0 To GZ.NRec - 1 Do
    If ZoneOf(GZ, GZ.Rec[K].Name) <> I Then
    Begin
      GZ.Rec[J] := GZ.Rec[K];
      Inc(J);
    End;
  GZ.NRec := J;
  For K := I To GZ.NZone - 2 Do GZ.Zone[K] := GZ.Zone[K + 1];
  Dec(GZ.NZone);
  If Not GSave Then SaveErr;
  LogMsg('Zone supprim'#130'e : ' + Nm + ' (' + IStr(N) + ' enregistrement(s)).');
  FillZones;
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
    Dummy := WinSendMsg(DlgCtl[K], EM_SETSEL, 255 Shl 16, 0);
  End
  Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then
  Begin
    If DlgKind = 3 Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idAdd, 0)
    Else Dummy := WinPostMsg(DlgCl, WM_COMMAND, idOk, 0);
  End
  Else If Vk = VK_ESC Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idCancel, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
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
            2 : RecordOk;
          Else
            DlgClose;
          End;
        idCancel : DlgClose;
        idAdd : If DlgKind = 3 Then ZoneAdd;
        idDel : If DlgKind = 3 Then ZoneDel;
      End;
    WM_CLOSE : DlgClose;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ --- fichiers dans le Bloc-notes --- }

Procedure Notepad(F : String);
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
  For K := 1 To Length(F) Do
  Begin
    Args[P] := Ord(F[K]); Inc(P);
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

Procedure HelpShow(Title : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@HelpBuf), Z2(Title), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Procedure Help;
Begin
  HelpLen := 0;
  HelpAdd('Le Serveur DNS r'#130'pond aux requ'#136'tes DNS des ordinateurs du r'#130'seau (port ' + IStr(SrvPort) + ' UDP et ');
  HelpAdd('TCP). Il n''est actif que tant que ce programme tourne.'#10#10);
  HelpAdd('1. Zones -> G'#130'rer les zones : domaines dont il fait autorit'#130' (exemple : os2zero.lan).'#10);
  HelpAdd('2. Zones -> Ajouter un enregistrement : A (adresse), CNAME (alias), MX (courrier), NS, PTR, TXT. ');
  HelpAdd('Les PTR (zone inverse) des adresses A sont fabriqu'#130's.'#10);
  HelpAdd('3. Sur les autres ordinateurs : serveur DNS = adresse de cet ordinateur. Sur OS2-Zero lui-m'#136'me : ');
  HelpAdd('IP_DNS=127.0.0.1 (Configuration TCP/IP).'#10#10);
  HelpAdd('Les autres noms sont relay'#130's vers les serveurs DNS amont (Options -> Relais) et gard'#130's en cache. ');
  HelpAdd('Fichier des zones : ' + ZonePath + ' (Fichier -> Ouvrir dans le Bloc-notes, puis F5 : recharger).'#10);
  HelpAdd('Options -> D'#130'marrer avec OS/2 : ajoute RUN=' + MyExe + ' /START /MIN '#133' CONFIG.SYS.'#10);
  HelpAdd('Affichage : enregistrements, requ'#136'tes r'#130'centes, journal, statistiques. F3 : quitter.');
  HelpShow('Aide du Serveur DNS');
End;

Procedure HelpProto;
Begin
  HelpLen := 0;
  HelpAdd('DNS (RFC 1034, 1035) : le client envoie une question (nom, type, classe IN) dans un datagramme UDP ');
  HelpAdd('(512 octets, 1232 avec EDNS0, RFC 6891) ; une r'#130'ponse trop longue porte l''indicateur TC et le ');
  HelpAdd('client repose la question sur TCP (longueur sur 2 octets avant chaque message).'#10#10);
  HelpAdd('En-t'#136'te : identifiant, QR (r'#130'ponse), AA (fait autorit'#130'), TC, RD (r'#130'cursion demand'#130'e), ');
  HelpAdd('RA (disponible), code : NOERROR, FORMERR, SERVFAIL, NXDOMAIN (nom inconnu), NOTIMP, REFUSED. ');
  HelpAdd('Sections : question, r'#130'ponses, autorit'#130' (SOA d''une r'#130'ponse n'#130'gative), additionnelle ');
  HelpAdd('(adresses des MX et NS). Les noms d'#130'j'#133' '#130'crits sont remplac'#130's par un pointeur ');
  HelpAdd('(compression, 2 octets).'#10#10);
  HelpAdd('Zone inverse : 15.2.0.10.in-addr.arpa PTR donne le nom de 10.0.2.15. ');
  HelpAdd('Classe CH : version.bind TXT rend la version du serveur. Transfert de zone (AXFR) : refus'#130'.');
  HelpShow('Protocole DNS');
End;

Procedure About;
Begin
  HelpLen := 0;
  HelpAdd('Serveur DNS d''OS2-Zero'#10'Version ' + AppVer + #10#10);
  HelpAdd('RFC 1034 et 1035 (UDP et TCP, compression des noms), EDNS0 (RFC 6891), zone inverse in-addr.arpa, ');
  HelpAdd('relais et cache vers les serveurs DNS amont.'#10#10);
  HelpAdd(#130'crit en Pascal (OS2PC), pour TCPIP32.DLL.'#10);
  HelpAdd('Sylvain Maltais - www.gladir.com/os2-0');
  HelpShow('Produit - Serveur DNS');
End;

{ --- fenetre principale --- }

Procedure SetView(V : LongInt);
Begin
  If V = ViewIx Then Exit;
  ViewIx := V;
  BuildView;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Procedure ReloadAll;
Begin
  GLoad;
  FillRecList;
  If SrvRun Then QPush(qReload) Else LoadHosts;
  LogMsg('Fichier des zones relu par la fen'#136'tre : ' + IStr(GZ.NZone) + ' zone(s), ' + IStr(GZ.NRec) +
         ' enregistrement(s).');
End;

Procedure Tick;
Begin
  Inc(TickN);
  If WasRun <> SrvRun Then
  Begin
    WasRun := SrvRun;
    MenuState;
    Dummy := WinInvalidateRect(MainCl, 0, 0);
  End;
  If DlgFr <> 0 Then Exit;
  { fichier des zones modifie a cote (Bloc-notes) }
  If (TickN Mod 5 = 0) And (PStamp(ZonePath) <> GStamp) Then
  Begin
    GLoad;
    FillRecList;
  End;
  { bande d'etat chaque seconde ; la vue seulement si elle a change (pas
    de scintillement) }
  InvalBand(34, 146);
  Case ViewIx Of
    1 : If QlSeq <> LastQl Then
        Begin
          LastQl := QlSeq;
          InvalBand(150, CH);
        End;
    2 : If LogSeq <> LastLog Then
        Begin
          LastLog := LogSeq;
          InvalBand(150, CH);
        End;
    3 : If (StQ <> LastSt) Or (TickN Mod 5 = 0) Then
        Begin
          LastSt := StQ;
          InvalBand(150, CH);
        End;
  End;
End;

Procedure DoCmd(C : LongInt);
Var K : LongInt;
Begin
  Case C Of
    cmQuit : Dummy := WinPostMsg(MainCl, WM_CLOSE, 0, 0);
    cmLog : Notepad(DataDir + '\DNSSRV.LOG');
    cmEditZone : Notepad(ZonePath);
    cmReload : ReloadAll;
    cmStart :
      Begin
        SrvPort := CfgPort;
        If OptPort > 0 Then SrvPort := OptPort;
        StartServer;
      End;
    cmStop : StopServer;
    cmRestart :
      Begin
        StopServer;
        StartServer;
      End;
    cmFlush : QPush(qFlush);
    cmStatReset : If SrvRun Then QPush(qStatReset) Else StatsReset;
    cmRecAdd : OpenRecord(-1);
    cmRecEdit :
      Begin
        K := SelRec;
        If K >= 0 Then OpenRecord(K)
        Else Dummy := Ask('Choisissez un enregistrement dans la liste (Affichage -> Enregistrements).', 'Modifier',
                          MB_OK Or MB_ICONINFO);
      End;
    cmRecDel :
      Begin
        K := SelRec;
        If K >= 0 Then DeleteRec(K)
        Else Dummy := Ask('Choisissez un enregistrement dans la liste (Affichage -> Enregistrements).', 'Supprimer',
                          MB_OK Or MB_ICONINFO);
      End;
    cmZones : OpenZones;
    cmView0..cmView0 + 3 : SetView(C - cmView0);
    cmSettings : OpenSettings;
    cmFwd :
      Begin
        CfgForward := Not CfgForward;
        Dummy := Ord(CfgSave);
        If SrvRun Then QPush(qFlush);
        If CfgForward Then LogMsg('Relais vers les serveurs amont activ'#130'.')
        Else LogMsg('Relais vers les serveurs amont d'#130'sactiv'#130'.');
      End;
    cmHosts :
      Begin
        CfgHosts := Not CfgHosts;
        Dummy := Ord(CfgSave);
        If SrvRun Then QPush(qReload);
      End;
    cmQLog :
      Begin
        CfgQLog := Not CfgQLog;
        Dummy := Ord(CfgSave);
      End;
    cmAuto :
      If Not SetAutoStart(Not AutoOn) Then
        Dummy := Ask('Impossible de modifier ' + CfgSysPath + ' (disque en lecture seule ?).', 'Options',
                     MB_OK Or MB_ICONERROR);
    cmHelp : Help;
    cmProto : HelpProto;
    cmAbout : About;
  End;
  MenuState;
  If ViewIx = 0 Then InvalBand(34, 190) Else Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER : Tick;
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If (Rc[2] <> CW) Or (Rc[3] <> CH) Then
        Begin
          CW := Rc[2]; CH := Rc[3];
          If (CW > 200) And (CH > 250) Then BuildView;
        End;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CHAR :
      Begin
        Fs := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) Then
        Begin
          If Vk = VK_F3 Then Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
          Else If Vk = VK_F1 Then Help
          Else If Vk = VK_F5 Then DoCmd(cmReload)
          Else If (Vk = VK_DELETE) And (ViewIx = 0) Then DoCmd(cmRecDel)
          Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CONTROL :
      If ((Mp1 And $FFFF) = idRecList) And (((Mp1 Shr 16) And $FFFF) = LN_ENTER) Then
      Begin
        If SelRec >= 0 Then DoCmd(cmRecEdit);
      End
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND : DoCmd(Mp1 And $FFFF);
    WM_CLOSE :
      Begin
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
  Dummy := WinRegisterClass(Hab, Z('DnsSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('DnsSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; ViewIx := 0; NVCtl := 0; RecList := 0; NCur := 0; CW := 0; CH := 0; TickN := 0;
  EnsureZoneFile;
  GLoad;
  LoadHosts;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('DnsSrvMain'), Z2('Serveur DNS'), 0, 0, 0,
                               LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  AutoOn := AutoStartOn;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmReload, '~Recharger les zones'#9'F5');
  MAdd(cmEditZone, '~Ouvrir le fichier des zones (Bloc-notes)');
  MAdd(cmLog, 'Afficher le ~journal');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Serveur');
  MAdd(cmStart, '~D'#130'marrer');
  MAdd(cmStop, '~Arr'#136'ter');
  MAdd(cmRestart, '~Red'#130'marrer');
  MAdd(0, '');
  MAdd(cmFlush, '~Vider le cache');
  MAdd(cmStatReset, 'Remettre les ~statistiques '#133' z'#130'ro');
  MSubEnd;
  MSubBegin(302, '~Zones');
  MAdd(cmRecAdd, '~Ajouter un enregistrement...');
  MAdd(cmRecEdit, '~Modifier l''enregistrement...');
  MAdd(cmRecDel, '~Supprimer l''enregistrement'#9'Suppr');
  MAdd(0, '');
  MAdd(cmZones, '~G'#130'rer les zones...');
  MSubEnd;
  MSubBegin(303, 'Affi~chage');
  MAdd(cmView0, '~Enregistrements');
  MAdd(cmView0 + 1, '~Requ'#136'tes r'#130'centes');
  MAdd(cmView0 + 2, '~Journal');
  MAdd(cmView0 + 3, '~Statistiques');
  MSubEnd;
  MSubBegin(304, '~Options');
  MAdd(cmSettings, '~Param'#138'tres...');
  MAdd(0, '');
  MAdd(cmFwd, '~Relais vers les DNS amont');
  MAdd(cmHosts, '~Noms du fichier HOSTS');
  MAdd(cmQLog, '~Journal des requ'#136'tes');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MSubEnd;
  MSubBegin(305, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmProto, '~Protocole DNS...');
  MAdd(0, '');
  MAdd(cmAbout, 'P~roduit...');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  { cadre (titre, menu, bords) compris : la fenetre tient en 640 x 480 }
  W := MinI(632, CX - 8); H := MinI(410, CY - 70);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  { /MIN : la fenetre est d'abord placee (taille et position), puis
    reduite ; reduite dans le meme appel, PMWIN retiendrait une position de
    restauration sans taille et la fenetre disparaitrait a Restaurer }
  If OptMin Then Fl := SWP_SIZE Or SWP_MOVE
  Else Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], Fl);
  If OptMin Then Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  Dummy := WinQueryWindowRect(MainCl, LongInt(@Rc));
  If (Rc[2] <> CW) Or (Rc[3] <> CH) Or (NVCtl = 0) Then
  Begin
    CW := Rc[2]; CH := Rc[3];
    If CH < 260 Then CH := H;
    If CW < 200 Then CW := W;
    BuildView;
  End;
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
  { le serveur n'existe que tant que la fenetre est ouverte : il demarre
    avec elle }
  SrvPort := CfgPort;
  If OptPort > 0 Then SrvPort := OptPort;
  StartServer;
  WasRun := SrvRun;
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
  If OptTest Then
  Begin
    SelfTest;
    Halt(0);
  End;
  {$IFDEF OS2PC}
  { lance par CONFIG.SYS avant le bureau : attendre Presentation Manager }
  If OptStart Then WaitDesktop;
  RunWindow;
  Dummy := 0;
  {$ELSE}
  EnsureZoneFile;
  SrvRun := True;
  ServerLoop;
  If SrvMsg <> '' Then WriteLn('DNSSRV : ', SrvMsg);
  {$ENDIF}
END.
