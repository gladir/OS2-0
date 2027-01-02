{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: VPNSRV - Serveur VPN d'OS2-Zero (WireGuard, UDP 51820) :
                les clients WireGuard (Windows, macOS, Linux, Android,
                iOS, wg-quick...) atteignent par un tunnel chiffre les
                services d'OS2-Zero (Web, SSH, Bureau a distance...) et,
                a travers lui, le reseau local et Internet.
}

Program VpnSrv;

{$R-,S-,I-}

{ Compilation : OS2PC VPNSRV.PAS VPNSRV.EXE

  Serveur VPN d'OS2-Zero (dossier Outils reseau du bureau). Tout le code
  est ici : le protocole WireGuard, sa cryptographie, une petite pile
  TCP/IP en espace utilisateur (traduction d'adresses) et la fenetre de
  Presentation Manager.

    VPNSRV                fenetre du serveur (menus deroulants d'OS/2) ;
    VPNSRV /START         la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS/2 ; le programme attend alors le
                          bureau) ; tape a une invite de commandes, le
                          serveur est relance en arriere-plan et l'invite
                          revient ;
    VPNSRV /PORT:n        port UDP d'ecoute (51820 par defaut), pour
                          cette fois ;
    VPNSRV /MIN           fenetre reduite (avec /START) ;
    VPNSRV /ADDPEER:nom [/KEY:clepublique] [/IP:a.b.c.d] [/PSK]
                          ajoute un pair (client) ; sans /KEY, une paire
                          de cles est creee pour le client et sa
                          configuration ecrite (nom.conf, dossier des
                          reglages ou /FILE:chemin) ; /PSK : cle
                          pre-partagee en plus ;
    VPNSRV /EXPORT:nom [/FILE:chemin]
                          nouvelle paire de cles pour le pair nom et sa
                          configuration de client (l'ancienne ne vaut
                          plus) ;
    VPNSRV /DELPEER:nom   supprime un pair ;
    VPNSRV /LIST          cle publique du serveur et liste des pairs ;
    VPNSRV /SELFTEST      21 essais : BLAKE2s, HMAC-BLAKE2s, ChaCha20,
                          Poly1305, ChaCha20-Poly1305, HChaCha20,
                          XChaCha20-Poly1305, X25519 (vecteurs des RFC
                          7693, 8439, 7748 et du brouillon XChaCha),
                          fenetre anti-rejeu, et une poignee de main
                          WireGuard complete : initiation calculee par une
                          autre mise en oeuvre (cles fixes), reponse
                          attendue octet pour octet, paquet de donnees
                          dechiffre puis rejoue (refuse) ; aussi dans la
                          fenetre (Options -> Essais de la cryptographie) ;
    VPNSRV /COOKIE        (essais) le serveur se croit toujours sous
                          charge : reponse "cookie" a chaque initiation ;
    VPNSRV /?             aide des parametres.

  Fenetre (aspect d'OS/2 Warp 3, 640 x 460) : bandeau, cadres Serveur
  (etat, cle publique, point d'acces, NAT, DNS relaye, demarrage avec
  OS/2), Pairs (nom, adresse, derniere poignee de main, octets recus et
  envoyes ; voyant vert : session en cours) et Journal (compteurs et
  dernieres lignes). Menus : Fichier (Exporter la configuration du
  client, Informations de connexion, Quitter F3), Serveur (Demarrer,
  Arreter, Parametres), Pairs (Gerer les pairs, Ajouter un pair),
  Options (Demarrer avec OS/2, NAT, Pair a pair, Afficher le journal,
  Essais de la cryptographie), Aide (Utilisation F1, Architecture : trois
  schemas, A propos). La boite d'exportation montre la configuration,
  cle privee du client masquee sauf si "Afficher la cle privee" est
  coche ; Copier la met dans le presse-papiers.

  Le serveur est une tache (DosCreateThread) du programme : il existe tant
  que la fenetre est ouverte. La fenetre et la tache partagent la liste
  des pairs (Pc, modifiee par la fenetre ; la tache en fait sa copie Pr
  quand PeersDirty est leve) ; VPNSRV.PRS change par un autre programme
  (VPNSRV /ADDPEER tape pendant que le serveur tourne) est relu dans les
  3 secondes.

  Protocole : WireGuard (J. Donenfeld, "WireGuard: Next Generation Kernel
  Network Tunnel", NDSS 2017 ; www.wireguard.com/protocol), sur UDP :
    - poignee de main Noise_IKpsk2_25519_ChaChaPoly_BLAKE2s : le client
      (initiateur) envoie l'initiation (type 1, 148 octets : index,
      cle ephemere, cle statique chiffree, horodatage TAI64N chiffre,
      mac1, mac2) ; le serveur (repondeur) la verifie, reconnait le pair
      par sa cle publique, refuse un horodatage qui n'est pas plus recent
      que le dernier (rejeu) et repond (type 2, 92 octets) ; les deux
      derivent alors deux cles de transport (HKDF sur HMAC-BLAKE2s) ;
    - donnees (type 4) : index du destinataire, compteur de 64 bits,
      paquet IP chiffre par ChaCha20-Poly1305 (nonce = compteur) et
      complete a un multiple de 16 octets ; fenetre anti-rejeu de 2048
      compteurs ; un paquet vide est un "keepalive" ;
    - les nouvelles cles d'un repondeur ne servent a l'envoi qu'apres le
      premier paquet de donnees du client (confirmation) ; trois jeux de
      cles par pair (precedent, courant, suivant) ;
    - minuteries : session refusee apres 180 s (REJECT_AFTER_TIME, le
      client renegocie apres 120 s), keepalive apres 10 s de silence du
      serveur quand le client a envoye des donnees ;
    - mac1 (BLAKE2s avec cle = HASH("mac1----" || cle publique du
      serveur)) est toujours verifie : un paquet qui ne connait pas la
      cle du serveur est ignore sans calcul couteux ; sous charge (plus
      de 20 initiations par seconde, ou /COOKIE pour les essais) le
      serveur exige mac2 et repond par un "cookie" (type 3, chiffre par
      XChaCha20-Poly1305, secret change toutes les 2 minutes) ;
    - routage par cle : un pair ne peut envoyer que depuis son adresse du
      tunnel (AllowedIPs = cette adresse /32 du cote serveur).
  Le serveur est repondeur : il ne prend pas l'initiative des poignees de
  main (le client les refait ; la configuration exportee met
  PersistentKeepalive = 25).

  Reseau derriere le tunnel (pas d'interface virtuelle dans TCPIP32.DLL :
  le serveur decode lui-meme les paquets IP et les relaie par des sockets
  ordinaires, comme une pile "netstack" en espace utilisateur) :
    - adresse du serveur dans le tunnel (10.8.0.1 par defaut, reseau
      10.8.0.0/24) : services d'OS2-Zero eux-memes ; ping (echo ICMP)
      repondu tout de suite ; TCP relaye vers 127.0.0.1:port (Serveur
      Web, SSH, Bureau a distance, FTP...) ; UDP vers 127.0.0.1:port ;
      DNS (UDP 53) relaye au serveur DNS d'OS2-Zero (IP_DNS, DHCP ; ou
      Dns= des reglages) ;
    - autres adresses (Options -> NAT) :
      traduction d'adresses : TCP (connexion ouverte par le serveur, avec
      sa propre adresse, puis donnees relayees dans les deux sens), UDP
      (une socket par flux, 2 minutes d'inactivite), ping (socket ICMP
      brute, identifiants traduits) ; refus : ICMP "interdit" ;
    - pair vers pair (adresse d'un autre pair du tunnel) : paquet chiffre
      de nouveau vers ce pair (option) ;
    - TCP cote tunnel : le serveur tient lui-meme la connexion du client
      (SYN-ACK seulement une fois la vraie connexion etablie ; RST si
      elle est refusee), MSS 1380, fenetre de 16 Ko, reemission (retour
      en arriere de N, delai double jusqu'a 8 s), demi-fermeture, 32
      connexions a la fois ; fragments IP et IPv6 ignores.

  Securite :
    - la cle privee du serveur est creee au premier demarrage (aleas :
      compteur de cycles, horloge, evenements du reseau, brasses par
      BLAKE2s), gardee dans VPNSRV.KEY du dossier des reglages, jamais
      affichee ni ecrite dans le journal ; seule la cle publique est
      montree ;
    - un pair inconnu ou desactive n'obtient aucune reponse (la poignee
      de main echoue sans message ; une ligne au journal, 1 par 30 s) ; cle pre-partagee facultative par pair
      (protection supplementaire, "post-quantique") ;
    - l'exportation d'une configuration de client cree la paire de cles
      du client : le fichier .conf contient la cle privee du CLIENT (a
      transmettre par un moyen sur, puis effacer) ; le serveur ne garde
      que la cle publique ;
    - toutes les longueurs recues sont verifiees avant usage ;
      comparaisons des etiquettes en temps constant.

  Fichiers : C:\VPNSRV\VPNSRV.CFG (reglages), VPNSRV.PRS (pairs : nom,
  cle publique, adresse, cle pre-partagee), VPNSRV.KEY (cle privee du
  serveur), VPNSRV.LOG (journal), nom.conf (configurations exportees) ;
  D:\VPNSRV si C: n'est pas accessible en ecriture (CD-ROM d'OS2-Zero).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre) : fpc -Mtp -O1 -ovpnsrv APPS/VPNSRV.PAS, puis
  VPNSRV_DIR=dossier ./vpnsrv (reglages dans ce dossier).

  Essais faits : sous Linux, le serveur (Free Pascal) contre le client
  WireGuard de reference wireguard-go et l'outil wg, dans un espace de
  noms reseau : poignee de main, ping de 10.8.0.1, HTTP et envoi de 2 Mo
  vers des services locaux, telechargement de 3 Mo (identique), NAT
  (TCP, UDP, ping), DNS relaye, second pair avec cle pre-partagee, pair a
  pair, cookie sous charge (/COOKIE : initiation, cookie, initiation avec
  mac2, reponse), cle inconnue refusee, renegociation des cles apres
  2 minutes (190 pings, aucun perdu). Dans OS2-Zero (QEMU, port UDP
  redirige vers 51820) : poignee de main, ping, HTTP vers le Serveur Web
  d'OS2-Zero, NAT vers l'hote (TCP : 3 Mo recus identiques et 1 Mo
  envoye, UDP, ping), DNS relaye, pair a cle pre-partagee, configuration
  exportee utilisee telle quelle par un autre client, pair a pair, pair
  ajoute par VPNSRV /ADDPEER pendant que le serveur tourne, longue suite
  de pings pendant les renegociations ; VPNSRV /SELFTEST : 21 essais
  reussis. }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 51820;
  MaxPeers = 32;
  MaxFlows = 32;          { connexions TCP relayees }
  MaxUdpFl = 32;          { flux UDP relayes }
  MaxPings = 16;          { echos ICMP en cours (traduits) }
  Crlf = #13#10;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TZ = Array[0..299] Of Byte;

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
Function Sock_Init : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockBind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockSendTo(S, B, L, F, A, AL : LongInt) : LongInt; External 'TCPIP32' Name 'sendto';
Function SockRecvFrom(S, B, L, F, A, PAL : LongInt) : LongInt; External 'TCPIP32' Name 'recvfrom';
Function SockShutdown(S, How : LongInt) : LongInt; External 'TCPIP32' Name 'shutdown';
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

{ nom de fichier a zero final dans un tampon de l'appelant (les deux
  fils s'en servent : chacun a le sien, sur sa pile) }
Function ZL(Const S : String; Var B : TZ) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
  ZL := LongInt(@B);
End;

Function PeekB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekB := P^[0];
End;
{$ELSE}
Function UnixName(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  UnixName := S;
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
  PTicks := LongInt((Int64(T.tv_sec) * 1000 + T.tv_usec Div 1000) And $FFFFFFFF);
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
  If Append Then H := fpOpen(UnixName(Name), O_WRONLY Or O_CREAT Or O_APPEND, 384)
  Else H := fpOpen(UnixName(Name), O_WRONLY Or O_CREAT Or O_TRUNC, 384);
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
Var B : Array[0..63] Of Byte; Zb : TZ;
Begin
  PIsDir := False;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  If DosQueryPathInfo(ZL(Name, Zb), 1, LongInt(@B), 24) <> 0 Then Exit;
  PIsDir := (B[20] And $10) <> 0;
End;
{$ELSE}
Var St : Stat;
Begin
  PIsDir := (fpStat(UnixName(Name), St) = 0) And fpS_ISDIR(St.st_mode);
End;
{$ENDIF}

Function PFileThere(Name : String) : Boolean;
Var H : LongInt;
Begin
  PFileThere := False;
  If POpenRead(Name, H) Then
  Begin
    PClose(H);
    PFileThere := True;
  End;
End;

Procedure PMkDir(Name : String);
{$IFDEF OS2PC}
Var B : TZ;
Begin
  Dummy := DosCreateDir(ZL(Name, B), 0);
End;
{$ELSE}
Begin
  fpMkDir(UnixName(Name), 448);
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

{ aleas du systeme (Linux : /dev/urandom ; OS2-Zero : aucun, le
  reservoir est nourri par le compteur de cycles et les evenements) }
Function PSysRandom(P : PBytes; N : LongInt) : Boolean;
{$IFDEF OS2PC}
Begin
  PSysRandom := False;
  If N > 0 Then P^[0] := P^[0];
End;
{$ELSE}
Var H : LongInt;
Begin
  PSysRandom := False;
  H := fpOpen('/dev/urandom', O_RDONLY);
  If H < 0 Then Exit;
  PSysRandom := fpRead(H, P^, N) = N;
  fpClose(H);
End;
{$ENDIF}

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

{ serveur DNS de la pile (IP_DNS ou DHCP ; Linux : /etc/resolv.conf) }
Function PStackDns : LongInt;
{$IFDEF OS2PC}
Var Inf : Array[0..15] Of LongInt; K : LongInt;
Begin
  For K := 0 To 15 Do Inf[K] := 0;
  Dummy := TcpipInfo(LongInt(@Inf));
  PStackDns := Inf[4];
  If Inf[1] <> 0 Then MyIpAddr := Inf[1];
End;
{$ELSE}
Var F : Text; L : String; K, V, P, N : LongInt;
Begin
  PStackDns := 0;
  Assign(F, '/etc/resolv.conf');
  Reset(F);
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, L);
    If Copy(L, 1, 11) = 'nameserver ' Then
    Begin
      L := Copy(L, 12, 40); V := 0; P := 0; N := 0;
      For K := 1 To Length(L) + 1 Do
        If (K > Length(L)) Or (L[K] = '.') Or (L[K] = ' ') Then
        Begin
          V := (V Shl 8) Or (P And 255); P := 0; Inc(N);
          If (K <= Length(L)) And (L[K] = ' ') Then Break;
        End
        Else If (L[K] >= '0') And (L[K] <= '9') Then P := P * 10 + Ord(L[K]) - 48
        Else Begin N := 0; Break; End;
      If N = 4 Then
      Begin
        PStackDns := V;
        Break;
      End;
    End;
  End;
  Close(F);
End;
{$ENDIF}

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

{ socket ICMP brute (non bloquante) : envoi du message ICMP seul,
  reception du paquet IP entier ; -1 : impossible }
Function PIcmpOpen : LongInt;
Var S, One : LongInt;
Begin
  {$IFDEF OS2PC}
  S := SockSocket(2, 3, 1);
  If S >= 0 Then
  Begin
    One := 1;
    Dummy := SockIoctl(S, $8004667E, LongInt(@One), 4);
  End;
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_RAW, 1);
  If S >= 0 Then fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
  One := 0;
  {$ENDIF}
  PIcmpOpen := S;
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

{ fin de l'emission (le FIN part quand le tampon est vide) }
Procedure PShutWr(S : LongInt);
Begin
  If S < 0 Then Exit;
  {$IFDEF OS2PC}
  Dummy := SockShutdown(S, 1);
  {$ELSE}
  fpShutdown(S, 1);
  {$ENDIF}
End;

Procedure PSockClose(S : LongInt);
Begin
  If S < 0 Then Exit;
  {$IFDEF OS2PC}
  Dummy := SockClose(S);
  {$ELSE}
  fpClose(S);
  {$ENDIF}
End;

{ connexion TCP a Ip:Port, bloquante (fil de connexion d'OS2-Zero) ;
  rend la socket (non bloquante) ou -1 (Refus : connexion refusee) }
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
  One := 1;
  fpSetSockOpt(S, 6, 1, @One, 4);
  {$ENDIF}
  PConnect := S;
End;

{$IFNDEF OS2PC}
{ Linux : connexion non bloquante ; rend la socket (-1 : echec) ; Done :
  deja etablie }
Function PConnectNb(Ip, Port : LongInt; Var Done : Boolean) : LongInt;
Var S, R, One : LongInt; A : TInetSockAddr;
Begin
  PConnectNb := -1;
  Done := False;
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Exit;
  fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
  One := 1;
  fpSetSockOpt(S, 6, 1, @One, 4);
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET; A.sin_port := htons(Port); A.sin_addr.s_addr := htonl(LongWord(Ip));
  R := fpConnect(S, @A, SizeOf(A));
  If R = 0 Then Done := True
  Else If SocketError <> ESysEINPROGRESS Then
  Begin
    fpClose(S);
    Exit;
  End;
  PConnectNb := S;
End;

{ 1 : en cours ; 2 : etablie ; 3 : refusee ; 4 : autre echec }
Function PConnectPoll(S : LongInt) : LongInt;
Var W : Array[0..31] Of LongInt; Tv : TTimeVal; K, E : LongInt; L : TSockLen;
Begin
  PConnectPoll := 4;
  If (S < 0) Or (S >= 1024) Then Exit;
  For K := 0 To 31 Do W[K] := 0;
  W[S Shr 5] := 1 Shl (S And 31);
  Tv.tv_sec := 0; Tv.tv_usec := 0;
  K := fpSelect(S + 1, Nil, @W, Nil, @Tv);
  If K = 0 Then
  Begin
    PConnectPoll := 1;
    Exit;
  End;
  E := 0; L := 4;
  fpGetSockOpt(S, SOL_SOCKET, SO_ERROR, @E, @L);
  If E = 0 Then PConnectPoll := 2
  Else If E = ESysECONNREFUSED Then PConnectPoll := 3;
End;
{$ENDIF}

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

{ attendre qu'une des sockets de R soit lisible (Ms au plus) }
Function PSelect(Var R : TFdMask; MaxFd, Ms : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Tv : Array[0..1] Of LongInt;
Begin
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  PSelect := SockSelect(MaxFd, LongInt(@R), 0, 0, LongInt(@Tv));
End;
{$ELSE}
Var Tv : TTimeVal;
Begin
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  PSelect := fpSelect(MaxFd, @R, Nil, Nil, @Tv);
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

Function ParseIp(S : String; Var V : LongInt) : Boolean;
Var K, Part, Dots : LongInt; Digits : Boolean;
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
      Part := Part * 10 + Ord(S[K]) - 48;
      Digits := True;
      If Part > 999 Then Exit;
    End
    Else Exit;
  ParseIp := Dots = 3;
End;

Function HexB(V : LongInt) : String;
Const Hx : String[16] = '0123456789abcdef';
Begin
  HexB := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function HexOf(P : PBytes; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do
    If Length(S) < 254 Then S := S + HexB(P^[K]);
  HexOf := S;
End;

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (UpCase(C) >= 'A') And (UpCase(C) <= 'F') Then HexVal := Ord(UpCase(C)) - 55
  Else HexVal := -1;
End;

{ hexadecimal -> octets ; rend le nombre d'octets }
Function HexTo(S : String; P : PBytes; Max : LongInt) : LongInt;
Var K, N, A, B : LongInt;
Begin
  N := 0; K := 1;
  While (K < Length(S)) And (N < Max) Do
  Begin
    A := HexVal(S[K]); B := HexVal(S[K + 1]);
    If (A < 0) Or (B < 0) Then Break;
    P^[N] := A * 16 + B;
    Inc(N);
    K := K + 2;
  End;
  HexTo := N;
End;

{ --- acces aux octets --- }

Function G16B(P : PBytes; O : LongInt) : LongInt;
Begin
  G16B := (P^[O] Shl 8) Or P^[O + 1];
End;

Function G32B(P : PBytes; O : LongInt) : LongInt;
Begin
  G32B := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

Function G32(P : PBytes; O : LongInt) : LongInt;
Begin
  G32 := P^[O] Or (P^[O + 1] Shl 8) Or (P^[O + 2] Shl 16) Or (P^[O + 3] Shl 24);
End;

Procedure S16B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 8) And 255; P^[O + 1] := V And 255;
End;

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 24) And 255; P^[O + 1] := (V Shr 16) And 255;
  P^[O + 2] := (V Shr 8) And 255; P^[O + 3] := V And 255;
End;

Procedure S32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
End;

{ comparaison en temps constant }
Function SameBytes(A, B : PBytes; N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  D := 0;
  For K := 0 To N - 1 Do D := D Or (A^[K] Xor B^[K]);
  SameBytes := D = 0;
End;

Function AllZero(A : PBytes; N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  D := 0;
  For K := 0 To N - 1 Do D := D Or A^[K];
  AllZero := D = 0;
End;

Function NowStr : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S);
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
  If (Need < 0) Or (B.Len + Need > 4194304) Then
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

{ --- base64 (cles WireGuard : 32 octets = 44 caracteres) --- }
Const
  B64 : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Function B64Of(P : PBytes; N : LongInt) : String;
Var K, V : LongInt; S : String;
Begin
  S := ''; K := 0;
  While (K < N) And (Length(S) < 250) Do
  Begin
    V := P^[K] Shl 16;
    If K + 1 < N Then V := V Or (P^[K + 1] Shl 8);
    If K + 2 < N Then V := V Or P^[K + 2];
    S := S + B64[((V Shr 18) And 63) + 1] + B64[((V Shr 12) And 63) + 1];
    If K + 1 < N Then S := S + B64[((V Shr 6) And 63) + 1] Else S := S + '=';
    If K + 2 < N Then S := S + B64[(V And 63) + 1] Else S := S + '=';
    K := K + 3;
  End;
  B64Of := S;
End;

{ base64 -> octets ; rend le nombre d'octets (-1 : caractere invalide) }
Function B64To(S : String; P : PBytes; Max : LongInt) : LongInt;
Var K, V, Bits, O, C, D : LongInt;
Begin
  V := 0; Bits := 0; O := 0;
  B64To := -1;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 65) And (C <= 90) Then D := C - 65
    Else If (C >= 97) And (C <= 122) Then D := C - 71
    Else If (C >= 48) And (C <= 57) Then D := C + 4
    Else If C = 43 Then D := 62
    Else If C = 47 Then D := 63
    Else If C = 61 Then D := -2
    Else If C <= 32 Then D := -3
    Else Exit;
    If D >= 0 Then
    Begin
      V := ((V Shl 6) Or D) And $FFFFFF;
      Bits := Bits + 6;
      If Bits >= 8 Then
      Begin
        Bits := Bits - 8;
        If O < Max Then P^[O] := (V Shr Bits) And 255;
        Inc(O);
      End;
    End;
  End;
  B64To := O;
End;

{ ==================================================================== }
{ Cryptographie de WireGuard : BLAKE2s (RFC 7693), HMAC-BLAKE2s, HKDF, }
{ ChaCha20 et Poly1305 (RFC 8439), XChaCha20-Poly1305, X25519 (RFC     }
{ 7748, repris du Serveur SSH d'OS2-Zero)                              }
{ ==================================================================== }

Type
  TB32 = Array[0..31] Of Byte;
  TB16 = Array[0..15] Of Byte;
  TBlake = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T, OutLen : LongInt;
  End;
  TFe = Array[0..31] Of LongInt;
  TW16 = Array[0..15] Of LongInt;
  TW17 = Array[0..16] Of LongInt;
  TNc = Array[0..11] Of Byte;
  TPoly = Record
    H, R : TW17;
    S : TB16;
  End;

Const
  B2Iv : Array[0..7] Of LongInt = ($6A09E667, $BB67AE85, $3C6EF372, $A54FF53A, $510E527F, $9B05688C,
    $1F83D9AB, $5BE0CD19);
  B2Sig : Array[0..159] Of Byte = (
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
    14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3,
    11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4,
    7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8,
    9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13,
    2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9,
    12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11,
    13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10,
    6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5,
    10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0);

{ decalage logique a droite (1 <= N <= 31) : le Shr d'OS2PC sur un
  LongInt garde le signe }
Function Sr(X, N : LongInt) : LongInt;
Begin
  Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));
End;

Function Ror(X, N : LongInt) : LongInt;
Begin
  Ror := Sr(X, N) Or (X Shl (32 - N));
End;

Function Rol(X, N : LongInt) : LongInt;
Begin
  Rol := (X Shl N) Or Sr(X, 32 - N);
End;

{ --- BLAKE2s --- }

Procedure B2Compress(Var C : TBlake; Last : Boolean);
Var V, M : Array[0..15] Of LongInt; I, R, A, B, Cc, D, X, Y : LongInt;
Begin
  For I := 0 To 15 Do M[I] := G32(@C.B, I * 4);
  For I := 0 To 7 Do
  Begin
    V[I] := C.H[I]; V[I + 8] := B2Iv[I];
  End;
  V[12] := V[12] Xor C.T;
  If Last Then V[14] := Not V[14];
  For R := 0 To 9 Do
    For I := 0 To 7 Do
    Begin
      Case I Of
        0 : Begin A := 0; B := 4; Cc := 8; D := 12; End;
        1 : Begin A := 1; B := 5; Cc := 9; D := 13; End;
        2 : Begin A := 2; B := 6; Cc := 10; D := 14; End;
        3 : Begin A := 3; B := 7; Cc := 11; D := 15; End;
        4 : Begin A := 0; B := 5; Cc := 10; D := 15; End;
        5 : Begin A := 1; B := 6; Cc := 11; D := 12; End;
        6 : Begin A := 2; B := 7; Cc := 8; D := 13; End;
      Else
        Begin A := 3; B := 4; Cc := 9; D := 14; End;
      End;
      X := M[B2Sig[R * 16 + I * 2]]; Y := M[B2Sig[R * 16 + I * 2 + 1]];
      V[A] := V[A] + V[B] + X;
      V[D] := Ror(V[D] Xor V[A], 16);
      V[Cc] := V[Cc] + V[D];
      V[B] := Ror(V[B] Xor V[Cc], 12);
      V[A] := V[A] + V[B] + Y;
      V[D] := Ror(V[D] Xor V[A], 8);
      V[Cc] := V[Cc] + V[D];
      V[B] := Ror(V[B] Xor V[Cc], 7);
    End;
  For I := 0 To 7 Do C.H[I] := C.H[I] Xor V[I] Xor V[I + 8];
End;

Procedure B2Upd(Var C : TBlake; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    If C.N = 64 Then
    Begin
      C.T := C.T + 64;
      B2Compress(C, False);
      C.N := 0;
    End;
    C.B[C.N] := P^[K];
    Inc(C.N); Inc(K);
  End;
End;

Procedure B2Init(Var C : TBlake; OutLen : LongInt; Key : PBytes; KeyLen : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 7 Do C.H[I] := B2Iv[I];
  C.H[0] := C.H[0] Xor $01010000 Xor (KeyLen Shl 8) Xor OutLen;
  C.N := 0; C.T := 0; C.OutLen := OutLen;
  For I := 0 To 63 Do C.B[I] := 0;
  If KeyLen > 0 Then
  Begin
    B2Upd(C, Key, KeyLen);
    C.N := 64;
  End;
End;

Procedure B2Final(Var C : TBlake; Out_ : PBytes);
Var I : LongInt;
Begin
  C.T := C.T + C.N;
  For I := C.N To 63 Do C.B[I] := 0;
  B2Compress(C, True);
  For I := 0 To C.OutLen - 1 Do Out_^[I] := (C.H[I Shr 2] Shr ((I And 3) * 8)) And 255;
End;

{ HASH(a || b) : BLAKE2s de 32 octets }
Procedure Hash2(Out_ : PBytes; A : PBytes; AN : LongInt; B : PBytes; BN : LongInt);
Var C : TBlake;
Begin
  B2Init(C, 32, Nil, 0);
  B2Upd(C, A, AN);
  If BN > 0 Then B2Upd(C, B, BN);
  B2Final(C, Out_);
End;

{ MAC(cle, texte) : BLAKE2s a cle, 16 octets }
Procedure Mac16(Out_ : PBytes; Key : PBytes; KeyLen : LongInt; P : PBytes; N : LongInt);
Var C : TBlake;
Begin
  B2Init(C, 16, Key, KeyLen);
  B2Upd(C, P, N);
  B2Final(C, Out_);
End;

{ HMAC-BLAKE2s (32 octets) ; cle de 64 octets au plus }
Procedure HmacB(Out_ : PBytes; Key : PBytes; KN : LongInt; P : PBytes; N : LongInt);
Var Kb : Array[0..63] Of Byte; I : LongInt; C : TBlake; Inner : TB32;
Begin
  For I := 0 To 63 Do Kb[I] := 0;
  For I := 0 To KN - 1 Do Kb[I] := Key^[I];
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36;
  B2Init(C, 32, Nil, 0);
  B2Upd(C, @Kb, 64);
  If N > 0 Then B2Upd(C, P, N);
  B2Final(C, @Inner);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;
  B2Init(C, 32, Nil, 0);
  B2Upd(C, @Kb, 64);
  B2Upd(C, @Inner, 32);
  B2Final(C, Out_);
  FillChar(Kb, 64, 0); FillChar(Inner, 32, 0);
End;

{ KDF de WireGuard (HKDF a HMAC-BLAKE2s) : Ck <- T1 ; T2, T3 si N >= 2,
  3 }
Procedure Kdf(Var Ck : TB32; P : PBytes; N, Cnt : LongInt; Var O2, O3 : TB32);
Var T0, T1, T2 : TB32; B : Array[0..32] Of Byte; I : LongInt;
Begin
  HmacB(@T0, @Ck, 32, P, N);
  B[0] := 1;
  HmacB(@T1, @T0, 32, @B, 1);
  If Cnt >= 2 Then
  Begin
    For I := 0 To 31 Do B[I] := T1[I];
    B[32] := 2;
    HmacB(@T2, @T0, 32, @B, 33);
    O2 := T2;
    If Cnt >= 3 Then
    Begin
      For I := 0 To 31 Do B[I] := T2[I];
      B[32] := 3;
      HmacB(@O3, @T0, 32, @B, 33);
    End;
  End;
  Ck := T1;
  FillChar(T0, 32, 0); FillChar(T1, 32, 0); FillChar(T2, 32, 0); FillChar(B, 33, 0);
End;

{ --- ChaCha20 --- }

Procedure QR(Var X : TW16; A, B, C, D : LongInt);
Begin
  X[A] := X[A] + X[B]; X[D] := Rol(X[D] Xor X[A], 16);
  X[C] := X[C] + X[D]; X[B] := Rol(X[B] Xor X[C], 12);
  X[A] := X[A] + X[B]; X[D] := Rol(X[D] Xor X[A], 8);
  X[C] := X[C] + X[D]; X[B] := Rol(X[B] Xor X[C], 7);
End;

Procedure ChaInit(Var S : TW16; Key : PBytes);
Var I : LongInt;
Begin
  S[0] := $61707865; S[1] := $3320646E; S[2] := $79622D32; S[3] := $6B206574;
  For I := 0 To 7 Do S[4 + I] := G32(Key, I * 4);
End;

Procedure ChaRounds(Var X : TW16);
Var I : LongInt;
Begin
  For I := 1 To 10 Do
  Begin
    QR(X, 0, 4, 8, 12); QR(X, 1, 5, 9, 13); QR(X, 2, 6, 10, 14); QR(X, 3, 7, 11, 15);
    QR(X, 0, 5, 10, 15); QR(X, 1, 6, 11, 12); QR(X, 2, 7, 8, 13); QR(X, 3, 4, 9, 14);
  End;
End;

{ bloc de 64 octets : cle, compteur, nonce de 12 octets }
Procedure ChaBlock(Key : PBytes; Ctr : LongInt; Nonce : PBytes; Out_ : PBytes);
Var S, X : TW16; I : LongInt;
Begin
  ChaInit(S, Key);
  S[12] := Ctr; S[13] := G32(Nonce, 0); S[14] := G32(Nonce, 4); S[15] := G32(Nonce, 8);
  For I := 0 To 15 Do X[I] := S[I];
  ChaRounds(X);
  For I := 0 To 15 Do S32(Out_, I * 4, X[I] + S[I]);
End;

Procedure ChaXor(Key : PBytes; Ctr : LongInt; Nonce : PBytes; Src, Dst : PBytes; N : LongInt);
Var Ks : Array[0..63] Of Byte; K, I, L : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    ChaBlock(Key, Ctr, Nonce, @Ks);
    Inc(Ctr);
    L := N - K;
    If L > 64 Then L := 64;
    For I := 0 To L - 1 Do Dst^[K + I] := Src^[K + I] Xor Ks[I];
    K := K + 64;
  End;
  FillChar(Ks, 64, 0);
End;

{ HChaCha20 : sous-cle de XChaCha20 (cle, 16 octets de nonce) }
Procedure HChaCha(Key : PBytes; Nonce : PBytes; Out_ : PBytes);
Var X : TW16; I : LongInt;
Begin
  ChaInit(X, Key);
  For I := 0 To 3 Do X[12 + I] := G32(Nonce, I * 4);
  ChaRounds(X);
  For I := 0 To 3 Do
  Begin
    S32(Out_, I * 4, X[I]);
    S32(Out_, 16 + I * 4, X[12 + I]);
  End;
End;

{ --- Poly1305 (chiffres de 8 bits, comme TweetNaCl : produits sur moins
  de 31 bits) --- }

Procedure PAdd(Var H : TW17; Var C : TW17);
Var J, U : LongInt;
Begin
  U := 0;
  For J := 0 To 16 Do
  Begin
    U := U + H[J] + C[J];
    H[J] := U And 255;
    U := Sr(U, 8);
  End;
End;

Procedure PolyInit(Var P : TPoly; Key : PBytes);
Var J : LongInt;
Begin
  For J := 0 To 15 Do P.R[J] := Key^[J];
  P.R[3] := P.R[3] And 15; P.R[4] := P.R[4] And 252; P.R[7] := P.R[7] And 15; P.R[8] := P.R[8] And 252;
  P.R[11] := P.R[11] And 15; P.R[12] := P.R[12] And 252; P.R[15] := P.R[15] And 15;
  P.R[16] := 0;
  For J := 0 To 16 Do P.H[J] := 0;
  For J := 0 To 15 Do P.S[J] := Key^[16 + J];
End;

{ un bloc de L octets (L <= 16 ; L < 16 : dernier bloc, le 1 suit) }
Procedure PolyBlock(Var P : TPoly; M : PBytes; L : LongInt);
Var C, X : TW17; I, J, U : LongInt;
Begin
  For J := 0 To 16 Do C[J] := 0;
  For J := 0 To L - 1 Do C[J] := M^[J];
  C[L] := 1;
  PAdd(P.H, C);
  For I := 0 To 16 Do
  Begin
    U := 0;
    For J := 0 To 16 Do
      If J <= I Then U := U + P.H[J] * P.R[I - J]
      Else U := U + P.H[J] * 320 * P.R[I + 17 - J];
    X[I] := U;
  End;
  U := 0;
  For J := 0 To 15 Do
  Begin
    U := U + X[J];
    P.H[J] := U And 255;
    U := Sr(U, 8);
  End;
  U := U + X[16];
  P.H[16] := U And 3;
  U := 5 * Sr(U, 2);
  For J := 0 To 15 Do
  Begin
    U := U + P.H[J];
    P.H[J] := U And 255;
    U := Sr(U, 8);
  End;
  P.H[16] := P.H[16] + U;
End;

Procedure PolyFinal(Var P : TPoly; Out_ : PBytes);
Const MinusP : TW17 = (5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 252);
Var G, C, Mp : TW17; J, S : LongInt;
Begin
  For J := 0 To 16 Do
  Begin
    G[J] := P.H[J]; Mp[J] := MinusP[J];
  End;
  PAdd(P.H, Mp);
  S := -(Sr(P.H[16], 7) And 1);
  For J := 0 To 16 Do P.H[J] := P.H[J] Xor (S And (G[J] Xor P.H[J]));
  For J := 0 To 15 Do C[J] := P.S[J];
  C[16] := 0;
  PAdd(P.H, C);
  For J := 0 To 15 Do Out_^[J] := P.H[J] And 255;
  FillChar(P, SizeOf(P), 0);
End;

Procedure Poly1305(Out_ : PBytes; M : PBytes; N : LongInt; Key : PBytes);
Var P : TPoly; K : LongInt;
Begin
  PolyInit(P, Key);
  K := 0;
  While N - K >= 16 Do
  Begin
    PolyBlock(P, @M^[K], 16);
    K := K + 16;
  End;
  If N - K > 0 Then PolyBlock(P, @M^[K], N - K);
  PolyFinal(P, Out_);
End;

{ donnees completees de zeros a un multiple de 16 (ChaCha20-Poly1305) }
Procedure PolyPad(Var P : TPoly; M : PBytes; N : LongInt);
Var K, I : LongInt; T : TB16;
Begin
  K := 0;
  While N - K >= 16 Do
  Begin
    PolyBlock(P, @M^[K], 16);
    K := K + 16;
  End;
  If N - K > 0 Then
  Begin
    For I := 0 To 15 Do T[I] := 0;
    For I := 0 To N - K - 1 Do T[I] := M^[K + I];
    PolyBlock(P, @T, 16);
  End;
End;

{ etiquette de ChaCha20-Poly1305 (RFC 8439, 2.8) : Ct = texte chiffre }
Procedure AeadTag(Key, Nonce : PBytes; Aad : PBytes; AadN : LongInt; Ct : PBytes; N : LongInt; Tag : PBytes);
Var Otk : Array[0..63] Of Byte; P : TPoly; L : TB16; I : LongInt;
Begin
  ChaBlock(Key, 0, Nonce, @Otk);
  PolyInit(P, @Otk);
  If AadN > 0 Then PolyPad(P, Aad, AadN);
  If N > 0 Then PolyPad(P, Ct, N);
  For I := 0 To 15 Do L[I] := 0;
  S32(@L, 0, AadN); S32(@L, 8, N);
  PolyBlock(P, @L, 16);
  PolyFinal(P, Tag);
  FillChar(Otk, 64, 0);
End;

{ chiffrer : Dst <- texte chiffre (N octets) puis etiquette (16) }
Procedure AeadSealN(Key, Nonce : PBytes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt; Dst : PBytes);
Begin
  If N > 0 Then ChaXor(Key, 1, Nonce, Src, Dst, N);
  AeadTag(Key, Nonce, Aad, AadN, Dst, N, @Dst^[N]);
End;

{ dechiffrer : Src = texte chiffre + etiquette (N octets en tout) ;
  Dst <- N - 16 octets ; faux : etiquette fausse (rien n'est ecrit) }
Function AeadOpenN(Key, Nonce : PBytes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt; Dst : PBytes) : Boolean;
Var Tag : TB16;
Begin
  AeadOpenN := False;
  If N < 16 Then Exit;
  AeadTag(Key, Nonce, Aad, AadN, Src, N - 16, @Tag);
  If Not SameBytes(@Tag, @Src^[N - 16], 16) Then Exit;
  If N > 16 Then ChaXor(Key, 1, Nonce, Src, Dst, N - 16);
  AeadOpenN := True;
End;

{ AEAD de WireGuard : nonce = 4 zeros puis compteur de 64 bits (Lo, Hi) }
Procedure WgNonce(Var Nc : TNc; Lo, Hi : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 3 Do Nc[I] := 0;
  S32(@Nc, 4, Lo); S32(@Nc, 8, Hi);
End;

Procedure AeadSeal(Key : PBytes; Lo, Hi : LongInt; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt; Dst : PBytes);
Var Nc : TNc;
Begin
  WgNonce(Nc, Lo, Hi);
  AeadSealN(Key, @Nc, Aad, AadN, Src, N, Dst);
End;

Function AeadOpen(Key : PBytes; Lo, Hi : LongInt; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt;
                  Dst : PBytes) : Boolean;
Var Nc : TNc;
Begin
  WgNonce(Nc, Lo, Hi);
  AeadOpen := AeadOpenN(Key, @Nc, Aad, AadN, Src, N, Dst);
End;

{ XChaCha20-Poly1305 (nonce de 24 octets : reponse "cookie") }
Procedure XSeal(Key, Nonce : PBytes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt; Dst : PBytes);
Var Sk : TB32; Nc : Array[0..11] Of Byte; I : LongInt;
Begin
  HChaCha(Key, Nonce, @Sk);
  For I := 0 To 3 Do Nc[I] := 0;
  For I := 0 To 7 Do Nc[4 + I] := Nonce^[16 + I];
  AeadSealN(@Sk, @Nc, Aad, AadN, Src, N, Dst);
  FillChar(Sk, 32, 0);
End;

Function XOpen(Key, Nonce : PBytes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt; Dst : PBytes) : Boolean;
Var Sk : TB32; Nc : Array[0..11] Of Byte; I : LongInt;
Begin
  HChaCha(Key, Nonce, @Sk);
  For I := 0 To 3 Do Nc[I] := 0;
  For I := 0 To 7 Do Nc[4 + I] := Nonce^[16 + I];
  XOpen := AeadOpenN(@Sk, @Nc, Aad, AadN, Src, N, Dst);
  FillChar(Sk, 32, 0);
End;

{ --- X25519 (base 2^8, 32 chiffres ; du Serveur SSH d'OS2-Zero) --- }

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
  FillChar(E, 32, 0);
End;

{ cle publique d'une cle privee (multiple du point de base u = 9) }
Procedure PubOf(Var Pub : TB32; Var Priv : TB32);
Var B : TB32; I : LongInt;
Begin
  For I := 0 To 31 Do B[I] := 0;
  B[0] := 9;
  X25519(Pub, Priv, B);
End;

{ --- aleas : reservoir de 32 octets brasse par BLAKE2s avec le compteur
  de cycles, l'horloge et les evenements du reseau --- }
Var
  RndPool : TB32;
  RndCtr : LongInt;

Procedure RandStir(V : LongInt);
Var B : Array[0..43] Of Byte; I : LongInt;
Begin
  For I := 0 To 31 Do B[I] := RndPool[I];
  Inc(RndCtr);
  S32(@B, 32, V); S32(@B, 36, PRdtsc); S32(@B, 40, RndCtr);
  Hash2(@RndPool, @B, 44, Nil, 0);
End;

Procedure RandFill(P : PBytes; N : LongInt);
Var B : Array[0..43] Of Byte; T : TB32; K, I : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    Inc(RndCtr);
    For I := 0 To 31 Do B[I] := RndPool[I];
    S32(@B, 32, PRdtsc); S32(@B, 36, PTicks); S32(@B, 40, RndCtr);
    Mac16(@T, @B, 32, @B[32], 12);
    Hash2(@T, @B, 44, @T, 16);
    { le reservoir avance : une sortie ne dit rien du reservoir suivant }
    B[32] := B[32] Xor $A5;
    Hash2(@RndPool, @B, 44, @T, 32);
    For I := 0 To 31 Do
      If K + I < N Then P^[K + I] := T[I];
    K := K + 32;
  End;
  FillChar(T, 32, 0); FillChar(B, 44, 0);
End;

Procedure RandInit;
Var B : Array[0..63] Of Byte; I, Y, Mo, D, H, Mi, S : LongInt;
Begin
  For I := 0 To 63 Do B[I] := 0;
  Dummy := Ord(PSysRandom(@B, 64));
  PNow(Y, Mo, D, H, Mi, S);
  Hash2(@RndPool, @B, 64, @RndPool, 32);
  RandStir(Y * 372 + Mo * 31 + D);
  RandStir(H * 3600 + Mi * 60 + S);
  For I := 1 To 64 Do RandStir(PTicks Xor (PRdtsc Shl 7));
  FillChar(B, 64, 0);
End;

{ cle privee X25519 (bornee comme le demande la RFC 7748) }
Procedure NewPrivate(Var K : TB32);
Var I : LongInt;
Begin
  For I := 1 To 16 Do RandStir(PRdtsc);
  RandFill(@K, 32);
  K[0] := K[0] And 248;
  K[31] := (K[31] And 127) Or 64;
End;

{ ==================================================================== }
{ Reglages, pairs, cle du serveur, journal                              }
{ ==================================================================== }

Const
  RejectAfterTime = 180000;    { ms : une session n'est plus acceptee }
  RekeyAfterTime = 120000;     { ms : le client renegocie }
  KeepaliveTime = 10000;       { ms : keepalive du serveur }
  CookieLife = 120000;         { ms : vie du secret des cookies }
  LoadLimit = 20;              { initiations par seconde : "sous charge" }
  TunMtu = 1420;
  WinBits = 2048;              { fenetre anti-rejeu }

Type
  TPeerCfg = Record
    Name : String[32];
    Pub, Psk : TB32;
    HasPsk, Enabled : Boolean;
    TunIp : LongInt;
  End;
  TKeyPair = Record
    Used, Confirmed : Boolean;
    LocalIdx, RemoteIdx : LongInt;
    SendKey, RecvKey : TB32;
    SendCtr : LongInt;
    RecvMax : LongInt;                   { plus grand compteur recu + 1 }
    Win : Array[0..63] Of LongInt;        { compteurs deja vus (2048 bits) }
    Born : LongInt;
  End;
  TPeer = Record
    C : TPeerCfg;
    Ss : TB32;                           { DH(cle du serveur, cle du pair) }
    SsOk : Boolean;
    LastTs : Array[0..11] Of Byte;       { dernier horodatage TAI64N }
    LastInit : LongInt;
    EpIp, EpPort : LongInt;              { point d'acces du pair }
    LastHs : LongInt;                    { PTicks de la derniere poignee (0 : aucune) }
    LastHsClock : String[19];
    RxMo, RxB, TxMo, TxB : LongInt;      { octets : mebioctets et reste }
    LastRx, LastTx, KaDue : LongInt;
    Kp : Array[0..2] Of TKeyPair;        { 0 precedent, 1 courant, 2 suivant }
  End;

Var
  DataDir : String[79];
  CfgPort, CfgTunIp, CfgPrefix, CfgDns, CfgKeepalive : LongInt;
  CfgEndpoint : String[63];
  CfgNat, CfgP2P, CfgLog, CfgCookie : Boolean;
  { pairs : Pc = configuration (fenetre, fichiers), Pr = pairs du serveur }
  NPc : LongInt;
  Pc : Array[0..MaxPeers - 1] Of TPeerCfg;
  NPr : LongInt;
  Pr : Array[0..MaxPeers - 1] Of TPeer;
  PrTmp : Array[0..MaxPeers - 1] Of TPeer;
  PeersDirty : Boolean;               { Pc change : le serveur reprend Pc }
  PeersBusy : Boolean;                { boite des pairs ouverte (PM) }
  PrsHash : Array[0..31] Of Byte;     { empreinte de VPNSRV.PRS lu ou ecrit }
  { cle du serveur (jamais affichee) }
  SPriv, SPub : TB32;
  SKeyOk : Boolean;
  { journal recent (fenetre) }
  LogRing : Array[0..15] Of String[120];
  LogSeq : LongInt;

Function TunMask : LongInt;
Begin
  If (CfgPrefix <= 0) Or (CfgPrefix > 30) Then TunMask := -256
  Else TunMask := -1 Shl (32 - CfgPrefix);
End;

Function TunNet : LongInt;
Begin
  TunNet := CfgTunIp And TunMask;
End;

Function InTunnel(Ip : LongInt) : Boolean;
Begin
  InTunnel := (Ip And TunMask) = TunNet;
End;

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('VPNSRV_DIR');
  If T <> '' Then
  Begin
    DataDir := T;
    If Not PIsDir(DataDir) Then PMkDir(DataDir);
    Exit;
  End;
  {$IFDEF OS2PC}
  DataDir := 'C:\VPNSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  If POpenWrite(DataDir + '\VPNSRV.TMP', False, H) Then
  Begin
    PClose(H);
    Dummy := Ord(PDelete(DataDir + '\VPNSRV.TMP'));
    Exit;
  End;
  DataDir := 'D:\VPNSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  {$ELSE}
  DataDir := 'vpndata';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  H := 0;
  {$ENDIF}
End;

{ texte venu du reseau ou d'un fichier, rendu inoffensif pour le journal }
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
  If POpenWrite(DataDir + '\VPNSRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgTunIp := $0A080001; CfgPrefix := 24; CfgDns := 0; CfgKeepalive := 25;
  CfgEndpoint := ''; CfgNat := True; CfgP2P := True; CfgLog := True; CfgCookie := False;
End;

Procedure CfgLoad;
Var B : TBuf; K, P, V : LongInt; L, Key, Vs : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\VPNSRV.CFG', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos('=', L);
      If (P > 0) And (L[1] <> ';') Then
      Begin
        Key := UpStr(Trim(Copy(L, 1, P - 1))); Vs := Trim(Copy(L, P + 1, 255));
        If Key = 'PORT' Then CfgPort := SVal(Vs, DefPort)
        Else If Key = 'ADDRESS' Then
        Begin
          If ParseIp(Vs, V) Then CfgTunIp := V;
        End
        Else If Key = 'PREFIX' Then CfgPrefix := SVal(Vs, 24)
        Else If Key = 'DNS' Then
        Begin
          If Not ParseIp(Vs, CfgDns) Then CfgDns := 0;
        End
        Else If Key = 'ENDPOINT' Then CfgEndpoint := Copy(Vs, 1, 63)
        Else If Key = 'KEEPALIVE' Then CfgKeepalive := SVal(Vs, 25)
        Else If Key = 'NAT' Then CfgNat := Vs <> '0'
        Else If Key = 'PEERTOPEER' Then CfgP2P := Vs <> '0'
        Else If Key = 'LOG' Then CfgLog := Vs <> '0';
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgPrefix < 16) Or (CfgPrefix > 30) Then CfgPrefix := 24;
  If (CfgKeepalive < 0) Or (CfgKeepalive > 3600) Then CfgKeepalive := 25;
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur VPN d''OS2-Zero (VPNSRV, WireGuard)' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'Address=' + IpStr(CfgTunIp) + Crlf);
  BufAdd(B, 'Prefix=' + IStr(CfgPrefix) + Crlf);
  If CfgDns <> 0 Then BufAdd(B, 'Dns=' + IpStr(CfgDns) + Crlf) Else BufAdd(B, 'Dns=' + Crlf);
  BufAdd(B, 'Endpoint=' + CfgEndpoint + Crlf);
  BufAdd(B, 'KeepAlive=' + IStr(CfgKeepalive) + Crlf);
  BufAdd(B, 'Nat=' + IStr(Ord(CfgNat)) + Crlf);
  BufAdd(B, 'PeerToPeer=' + IStr(Ord(CfgP2P)) + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := WriteFileBuf(DataDir + '\VPNSRV.CFG', B.P, B.Len);
  BufFree(B);
End;

{ --- cle du serveur (VPNSRV.KEY : PrivateKey=base64) --- }

Function KeyLoad : Boolean;
Var B : TBuf; K : LongInt; L : String; O : TBuf;
Begin
  KeyLoad := False;
  SKeyOk := False;
  L := '';
  If ReadFileBuf(DataDir + '\VPNSRV.KEY', B, 4096) Then
  Begin
    For K := 0 To B.Len Do
      If (K = B.Len) Or (B.P^[K] = 10) Or (B.P^[K] = 13) Then
      Begin
        L := Trim(L);
        If UpStr(Copy(L, 1, 11)) = 'PRIVATEKEY=' Then
          If B64To(Trim(Copy(L, 12, 80)), @SPriv, 32) = 32 Then SKeyOk := True;
        L := '';
      End
      Else If Length(L) < 200 Then L := L + Chr(B.P^[K]);
    BufFree(B);
  End;
  L := '';
  If Not SKeyOk Then
  Begin
    { premier demarrage : nouvelle cle }
    NewPrivate(SPriv);
    BufInit(O);
    BufAdd(O, '; Cle privee du Serveur VPN d''OS2-Zero : ne jamais la donner ni la copier.' + Crlf);
    L := 'PrivateKey=' + B64Of(@SPriv, 32) + Crlf;
    BufAdd(O, L);
    FillChar(L, SizeOf(L), 0);
    SKeyOk := WriteFileBuf(DataDir + '\VPNSRV.KEY', O.P, O.Len);
    BufFree(O);
    If SKeyOk Then LogMsg('Nouvelle cle du serveur creee (' + DataDir + '\VPNSRV.KEY)')
    Else LogMsg('Impossible d''ecrire ' + DataDir + '\VPNSRV.KEY');
  End;
  If SKeyOk Then PubOf(SPub, SPriv);
  KeyLoad := SKeyOk;
End;

{ --- pairs (VPNSRV.PRS : nom|cle publique|adresse|cle pre-partagee|actif) --- }

Function PeerLine(Var C : TPeerCfg) : String;
Var S : String;
Begin
  S := C.Name + '|' + B64Of(@C.Pub, 32) + '|' + IpStr(C.TunIp) + '|';
  If C.HasPsk Then S := S + B64Of(@C.Psk, 32);
  S := S + '|' + IStr(Ord(C.Enabled));
  PeerLine := S;
End;

Function NameOk(S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 32);
  For K := 1 To Length(S) Do
    If Not (((S[K] >= 'a') And (S[K] <= 'z')) Or ((S[K] >= 'A') And (S[K] <= 'Z')) Or
            ((S[K] >= '0') And (S[K] <= '9')) Or (S[K] = '-') Or (S[K] = '_') Or (S[K] = '.')) Then Ok := False;
  NameOk := Ok;
End;

Procedure PeersLoad;
Var B : TBuf; K, F, J : LongInt; L : String; Fd : Array[0..4] Of String[80]; C : TPeerCfg;
Begin
  NPc := 0;
  FillChar(PrsHash, 32, 0);
  If Not ReadFileBuf(DataDir + '\VPNSRV.PRS', B, 65536) Then Exit;
  Hash2(@PrsHash, B.P, B.Len, Nil, 0);
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      If (L <> '') And (L[1] <> ';') And (NPc < MaxPeers) Then
      Begin
        For F := 0 To 4 Do Fd[F] := '';
        F := 0;
        For J := 1 To Length(L) Do
          If L[J] = '|' Then Inc(F)
          Else If F <= 4 Then Fd[F] := Fd[F] + L[J];
        FillChar(C, SizeOf(C), 0);
        C.Name := Copy(Fd[0], 1, 32);
        C.Enabled := Fd[4] <> '0';
        C.HasPsk := B64To(Fd[3], @C.Psk, 32) = 32;
        If NameOk(C.Name) And (B64To(Fd[1], @C.Pub, 32) = 32) And ParseIp(Fd[2], C.TunIp) Then
        Begin
          Pc[NPc] := C;
          Inc(NPc);
        End;
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
End;

Function PeersSave : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufAdd(B, '; Pairs du Serveur VPN d''OS2-Zero : nom|cle publique|adresse du tunnel|cle pre-partagee|actif' + Crlf);
  For K := 0 To NPc - 1 Do BufAdd(B, PeerLine(Pc[K]) + Crlf);
  PeersSave := WriteFileBuf(DataDir + '\VPNSRV.PRS', B.P, B.Len);
  Hash2(@PrsHash, B.P, B.Len, Nil, 0);
  BufFree(B);
End;

{ VPNSRV.PRS change par un autre programme (VPNSRV /ADDPEER pendant que
  le serveur tourne) ? }
Function PeersChanged : Boolean;
Var B : TBuf; D : Array[0..31] Of Byte;
Begin
  FillChar(D, 32, 0);
  If ReadFileBuf(DataDir + '\VPNSRV.PRS', B, 65536) Then
  Begin
    Hash2(@D, B.P, B.Len, Nil, 0);
    BufFree(B);
  End;
  PeersChanged := Not SameBytes(@D, @PrsHash, 32);
End;

Function PeerFind(Nm : String) : LongInt;
Var K : LongInt;
Begin
  PeerFind := -1;
  For K := 0 To NPc - 1 Do
    If UpStr(Pc[K].Name) = UpStr(Nm) Then PeerFind := K;
End;

{ premiere adresse libre du tunnel (apres celle du serveur) }
Function FreeTunIp : LongInt;
Var A, K, Last : LongInt; Used : Boolean;
Begin
  FreeTunIp := 0;
  Last := TunNet Or Not TunMask;
  A := TunNet + 1;
  While A < Last Do
  Begin
    Used := A = CfgTunIp;
    For K := 0 To NPc - 1 Do If Pc[K].TunIp = A Then Used := True;
    If Not Used Then
    Begin
      FreeTunIp := A;
      Exit;
    End;
    Inc(A);
  End;
End;

{ adresse de tunnel acceptable pour un pair (sauf le pair Skip) ; '' : oui }
Function TunIpProblem(A, Skip : LongInt) : String;
Var K : LongInt;
Begin
  TunIpProblem := '';
  If Not InTunnel(A) Then TunIpProblem := 'l''adresse doit '#136'tre dans le r'#130'seau du tunnel ' + IpStr(TunNet) + '/' +
    IStr(CfgPrefix)
  Else If (A = CfgTunIp) Then TunIpProblem := 'c''est l''adresse du serveur'
  Else If (A = TunNet) Or (A = (TunNet Or Not TunMask)) Then TunIpProblem := 'adresse de r'#130'seau ou de diffusion'
  Else
    For K := 0 To NPc - 1 Do
      If (K <> Skip) And (Pc[K].TunIp = A) Then TunIpProblem := 'd'#130'j'#133' prise par ' + Pc[K].Name;
End;

{ point d'acces du serveur tel que le client doit l'ecrire }
Function EndpointStr : String;
Var S : String;
Begin
  S := CfgEndpoint;
  If S = '' Then S := IpStr(MyIpAddr);
  If Pos(':', S) = 0 Then S := S + ':' + IStr(CfgPort);
  EndpointStr := S;
End;

{ configuration d'un client (format de wg-quick, fins de ligne LF) }
Procedure ClientConf(Var C : TPeerCfg; Var CPriv : TB32; Var O : TBuf);
Const Lf = #10;
Begin
  BufInit(O);
  BufAdd(O, '# Client WireGuard "' + C.Name + '" du Serveur VPN d''OS2-Zero' + Lf);
  BufAdd(O, '# ATTENTION : ce fichier contient la cle privee du client.' + Lf);
  BufAdd(O, '# Le transmettre par un moyen sur, l''importer dans le client, puis l''effacer.' + Lf);
  BufAdd(O, '[Interface]' + Lf);
  BufAdd(O, 'PrivateKey = ' + B64Of(@CPriv, 32) + Lf);
  BufAdd(O, 'Address = ' + IpStr(C.TunIp) + '/32' + Lf);
  BufAdd(O, 'DNS = ' + IpStr(CfgTunIp) + Lf);
  BufAdd(O, 'MTU = ' + IStr(TunMtu) + Lf);
  BufAdd(O, Lf);
  BufAdd(O, '[Peer]' + Lf);
  BufAdd(O, 'PublicKey = ' + B64Of(@SPub, 32) + Lf);
  If C.HasPsk Then BufAdd(O, 'PresharedKey = ' + B64Of(@C.Psk, 32) + Lf);
  BufAdd(O, 'Endpoint = ' + EndpointStr + Lf);
  If CfgNat Then BufAdd(O, 'AllowedIPs = 0.0.0.0/0' + Lf)
  Else BufAdd(O, 'AllowedIPs = ' + IpStr(TunNet) + '/' + IStr(CfgPrefix) + Lf);
  If CfgKeepalive > 0 Then BufAdd(O, 'PersistentKeepalive = ' + IStr(CfgKeepalive) + Lf);
End;

{ nouvelle paire de cles pour le pair K de Pc et ecriture de sa
  configuration (Path vide : dossier des reglages, nom.conf) ; rend le
  nom du fichier ('' : echec) ; Txt : le texte }
Function PeerExport(K : LongInt; Path : String; Var Txt : TBuf) : String;
Var CPriv : TB32;
Begin
  PeerExport := '';
  NewPrivate(CPriv);
  PubOf(Pc[K].Pub, CPriv);
  ClientConf(Pc[K], CPriv, Txt);
  FillChar(CPriv, 32, 0);
  If Path = '' Then Path := DataDir + '\' + Pc[K].Name + '.conf';
  If Not WriteFileBuf(Path, Txt.P, Txt.Len) Then
  Begin
    { disque sans noms longs : nom 8.3 }
    Path := DataDir + '\' + Copy(Pc[K].Name, 1, 8) + '.CNF';
    If Not WriteFileBuf(Path, Txt.P, Txt.Len) Then Path := '';
  End;
  PeerExport := Path;
  PeersDirty := True;
End;

{ ==================================================================== }
{ Protocole WireGuard : poignee de main (repondeur), cookies, donnees   }
{ ==================================================================== }

Const
  WgConstruction = 'Noise_IKpsk2_25519_ChaChaPoly_BLAKE2s';
  WgIdentifier = 'WireGuard v1 zx2c4 Jason@zx2c4.com';
  WgLabelMac1 = 'mac1----';
  WgLabelCookie = 'cookie--';

Var
  USock : LongInt;                       { socket UDP du serveur }
  SrvRun, SrvStop : Boolean;
  SrvMsg : String[120];
  SrvPort, SrvT0 : LongInt;
  Ck0, Hs0, Mac1Key, CookieKey : TB32;   { valeurs de depart de la poignee }
  CkSecret : TB32;
  CkBorn : LongInt;
  InitT : Array[0..31] Of LongInt;       { heures des dernieres initiations }
  InitPos : LongInt;
  LastWarn : LongInt;
  StatHs, StatRefused, StatCookies, StatRxPk, StatTxPk, StatBad : LongInt;
  { essais (/SELFTEST) : cle ephemere imposee }
  TestEph : Boolean;
  TestEphKey : TB32;
  { dernier paquet de reponse (essais) }
  LastOut : Array[0..127] Of Byte;
  LastOutN : LongInt;

Procedure StrB(S : String; P : PBytes);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
End;

{ valeurs qui ne dependent que de la cle du serveur }
Procedure WgSetup;
Var B : Array[0..63] Of Byte; T : TB32; I : LongInt;
Begin
  StrB(WgConstruction, @B);
  Hash2(@Ck0, @B, Length(WgConstruction), Nil, 0);
  StrB(WgIdentifier, @B);
  Hash2(@T, @Ck0, 32, @B, Length(WgIdentifier));
  Hash2(@Hs0, @T, 32, @SPub, 32);
  StrB(WgLabelMac1, @B);
  For I := 0 To 31 Do B[8 + I] := SPub[I];
  Hash2(@Mac1Key, @B, 40, Nil, 0);
  StrB(WgLabelCookie, @B);
  For I := 0 To 31 Do B[8 + I] := SPub[I];
  Hash2(@CookieKey, @B, 40, Nil, 0);
  RandFill(@CkSecret, 32);
  CkBorn := PTicks;
End;

Procedure AddBytes(Var Mo, B : LongInt; N : LongInt);
Begin
  B := B + N;
  While B >= 1048576 Do
  Begin
    B := B - 1048576;
    Inc(Mo);
  End;
End;

Procedure KpWipe(Var K : TKeyPair);
Begin
  FillChar(K, SizeOf(K), 0);
End;

{ pairs de Pc -> Pr (l'etat d'un pair de meme cle est garde) ; AllNew :
  cle du serveur changee, secrets statiques a refaire }
Procedure ApplyPeers(AllNew : Boolean);
Var K, J, F : LongInt; Base : TB32;
Begin
  For K := 0 To NPc - 1 Do
  Begin
    F := -1;
    For J := 0 To NPr - 1 Do
      If SameBytes(@Pr[J].C.Pub, @Pc[K].Pub, 32) Then F := J;
    If (F >= 0) And Not AllNew Then PrTmp[K] := Pr[F]
    Else
    Begin
      FillChar(PrTmp[K], SizeOf(TPeer), 0);
      Base := Pc[K].Pub;
      X25519(PrTmp[K].Ss, SPriv, Base);
      PrTmp[K].SsOk := Not AllZero(@PrTmp[K].Ss, 32);
      PrTmp[K].LastHsClock := '';
    End;
    PrTmp[K].C := Pc[K];
    { un pair desactive perd ses sessions }
    If Not Pc[K].Enabled Then
      For J := 0 To 2 Do KpWipe(PrTmp[K].Kp[J]);
  End;
  For K := 0 To NPc - 1 Do Pr[K] := PrTmp[K];
  For K := NPc To MaxPeers - 1 Do FillChar(Pr[K], SizeOf(TPeer), 0);
  NPr := NPc;
  FillChar(PrTmp, SizeOf(PrTmp), 0);
End;

{ index local libre (aleatoire, jamais 0) }
Function NewIndex : LongInt;
Var V, K, J : LongInt; Used : Boolean; B : Array[0..3] Of Byte;
Begin
  If TestEph Then
  Begin
    NewIndex := $55667788;
    Exit;
  End;
  Repeat
    RandFill(@B, 4);
    V := G32(@B, 0);
    Used := V = 0;
    For K := 0 To NPr - 1 Do
      For J := 0 To 2 Do
        If Pr[K].Kp[J].Used And (Pr[K].Kp[J].LocalIdx = V) Then Used := True;
  Until Not Used;
  NewIndex := V;
End;

Function FindIndex(Idx : LongInt; Var P, K : LongInt) : Boolean;
Var I, J : LongInt;
Begin
  FindIndex := False;
  For I := 0 To NPr - 1 Do
    For J := 0 To 2 Do
      If Pr[I].Kp[J].Used And (Pr[I].Kp[J].LocalIdx = Idx) Then
      Begin
        P := I; K := J;
        FindIndex := True;
        Exit;
      End;
End;

Procedure WgSendRaw(P : PBytes; N, Ip, Port : LongInt);
Begin
  If (USock >= 0) And (Ip <> 0) Then Dummy := Ord(PUdpSend(USock, P, N, Ip, Port));
  If N <= 128 Then
  Begin
    Move(P^[0], LastOut, N);
    LastOutN := N;
  End;
End;

Function Warn : Boolean;
Var W : Boolean;
Begin
  W := PTicks - LastWarn > 30000;
  If W Then LastWarn := PTicks;
  Warn := W;
End;

{ sous charge : LoadLimit initiations dans la derniere seconde }
Function UnderLoad : Boolean;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To 31 Do
    If (InitT[K] <> 0) And (PTicks - InitT[K] < 1000) Then Inc(N);
  UnderLoad := CfgCookie Or (N >= LoadLimit);
End;

{ cookie d'une adresse : MAC(secret, adresse || port) }
Procedure CookieOf(Ip, Port : LongInt; Var Ck : TB16);
Var A : Array[0..5] Of Byte;
Begin
  If PTicks - CkBorn > CookieLife Then
  Begin
    RandFill(@CkSecret, 32);
    CkBorn := PTicks;
  End;
  S32B(@A, 0, Ip); S16B(@A, 4, Port);
  Mac16(@Ck, @CkSecret, 32, @A, 6);
End;

{ reponse "cookie" (type 3) a un message M dont mac1 est a l'offset MO }
Procedure SendCookie(M : PBytes; MO, Ip, Port : LongInt);
Var O : Array[0..63] Of Byte; Ck : TB16; I : LongInt;
Begin
  CookieOf(Ip, Port, Ck);
  FillChar(O, 64, 0);
  O[0] := 3;
  For I := 0 To 3 Do O[4 + I] := M^[4 + I];
  RandFill(@O[8], 24);
  XSeal(@CookieKey, @O[8], @M^[MO], 16, @Ck, 16, @O[32]);
  WgSendRaw(@O, 64, Ip, Port);
  Inc(StatCookies);
End;

{ initiation (type 1, 148 octets) : reponse (type 2) si tout est juste }
Procedure WgInitiation(M : PBytes; N, Ip, Port : LongInt);
Var Ck, H, K, T, Dh, Ei, Er, ErPub, SiPub, Psk : TB32; Ts : Array[0..11] Of Byte; Mac : TB16;
    O : Array[0..91] Of Byte; P, I, J, L : LongInt; Newer : Boolean; B : Array[0..39] Of Byte;
Begin
  If N <> 148 Then Exit;
  { mac1 : l'expediteur connait la cle publique du serveur }
  Mac16(@Mac, @Mac1Key, 32, M, 116);
  If Not SameBytes(@Mac, @M^[116], 16) Then
  Begin
    Inc(StatBad);
    Exit;
  End;
  InitT[InitPos And 31] := PTicks;
  Inc(InitPos);
  RandStir(PRdtsc Xor (Port Shl 16) Xor Ip);
  If UnderLoad Then
  Begin
    CookieOf(Ip, Port, Mac);
    Mac16(@T, @Mac, 16, M, 132);
    If Not SameBytes(@T, @M^[132], 16) Then
    Begin
      SendCookie(M, 116, Ip, Port);
      Exit;
    End;
  End;
  { Ci, Hi ; ephemere du client }
  Ck := Ck0;
  For I := 0 To 31 Do Ei[I] := M^[8 + I];
  Kdf(Ck, @Ei, 32, 1, T, T);
  Hash2(@H, @Hs0, 32, @Ei, 32);
  X25519(Dh, SPriv, Ei);
  If AllZero(@Dh, 32) Then Exit;
  Kdf(Ck, @Dh, 32, 2, K, T);
  If Not AeadOpen(@K, 0, 0, @H, 32, @M^[40], 48, @SiPub) Then
  Begin
    Inc(StatBad);
    Exit;
  End;
  Hash2(@H, @H, 32, @M^[40], 48);
  { pair connu ? }
  P := -1;
  For I := 0 To NPr - 1 Do
    If Pr[I].C.Enabled And Pr[I].SsOk And SameBytes(@Pr[I].C.Pub, @SiPub, 32) Then P := I;
  If P < 0 Then
  Begin
    Inc(StatRefused);
    If Warn Then LogMsg('Initiation refus'#130'e : cl'#130' inconnue ou pair d'#130'sactiv'#130' (' + IpStr(Ip) + ':' + IStr(Port) + ')');
    Exit;
  End;
  Kdf(Ck, @Pr[P].Ss, 32, 2, K, T);
  If Not AeadOpen(@K, 0, 0, @H, 32, @M^[88], 28, @Ts) Then
  Begin
    Inc(StatBad);
    Exit;
  End;
  Hash2(@H, @H, 32, @M^[88], 28);
  { horodatage plus recent que le dernier (rejeu), pas plus de 50 par
    seconde (inondation) }
  Newer := False;
  L := 0;
  For I := 0 To 11 Do
    If L = 0 Then
    Begin
      If Ts[I] > Pr[P].LastTs[I] Then Begin Newer := True; L := 1; End
      Else If Ts[I] < Pr[P].LastTs[I] Then L := 1;
    End;
  If (Not Newer) Or ((Pr[P].LastInit <> 0) And (PTicks - Pr[P].LastInit < 20)) Then
  Begin
    Inc(StatRefused);
    If Warn Then LogMsg('Initiation rejou'#130'e ou trop rapide ignor'#130'e (' + Pr[P].C.Name + ')');
    Exit;
  End;
  For I := 0 To 11 Do Pr[P].LastTs[I] := Ts[I];
  Pr[P].LastInit := PTicks;
  { reponse }
  If TestEph Then Er := TestEphKey Else NewPrivate(Er);
  PubOf(ErPub, Er);
  FillChar(O, 92, 0);
  O[0] := 2;
  L := NewIndex;
  S32(@O, 4, L);
  For I := 0 To 3 Do O[8 + I] := M^[4 + I];
  For I := 0 To 31 Do O[12 + I] := ErPub[I];
  Kdf(Ck, @ErPub, 32, 1, T, T);
  Hash2(@H, @H, 32, @ErPub, 32);
  X25519(Dh, Er, Ei);
  Kdf(Ck, @Dh, 32, 1, T, T);
  X25519(Dh, Er, SiPub);
  Kdf(Ck, @Dh, 32, 1, T, T);
  If Pr[P].C.HasPsk Then Psk := Pr[P].C.Psk Else FillChar(Psk, 32, 0);
  Kdf(Ck, @Psk, 32, 3, T, K);
  Hash2(@H, @H, 32, @T, 32);
  AeadSeal(@K, 0, 0, @H, 32, @B, 0, @O[44]);
  Hash2(@H, @H, 32, @O[44], 16);
  { mac1 : cle = HASH("mac1----" || cle publique du client) }
  StrB(WgLabelMac1, @B);
  For I := 0 To 31 Do B[8 + I] := SiPub[I];
  Hash2(@T, @B, 40, Nil, 0);
  Mac16(@O[60], @T, 32, @O, 60);
  { nouvelles cles : Kp[2] ("suivant"), confirmees par le premier paquet
    de donnees du client }
  KpWipe(Pr[P].Kp[2]);
  With Pr[P].Kp[2] Do
  Begin
    Used := True; Confirmed := False;
    LocalIdx := L; RemoteIdx := G32(M, 4);
    Kdf(Ck, @B, 0, 2, T, T);
    { premiere cle : initiateur -> repondeur (reception du serveur) }
    RecvKey := Ck; SendKey := T;
    SendCtr := 0; RecvMax := 0;
    For J := 0 To 63 Do Win[J] := 0;
    Born := PTicks;
  End;
  Pr[P].EpIp := Ip; Pr[P].EpPort := Port;
  WgSendRaw(@O, 92, Ip, Port);
  Inc(StatHs);
  Pr[P].LastHs := PTicks;
  Pr[P].LastHsClock := NowStr;
  If (Pr[P].Kp[1].Used = False) Or (PTicks - Pr[P].Kp[1].Born > RekeyAfterTime + 60000) Then
    LogMsg('Poign'#130'e de main : ' + Pr[P].C.Name + ' depuis ' + IpStr(Ip) + ':' + IStr(Port));
  FillChar(Er, 32, 0); FillChar(Dh, 32, 0); FillChar(K, 32, 0); FillChar(Ck, 32, 0); FillChar(T, 32, 0);
End;

{ fenetre anti-rejeu : Vrai si le compteur C est nouveau (et le note) }
Function ReplayOk(Var Kp : TKeyPair; C : LongInt; Commit : Boolean) : Boolean;
Var Top, D, I, B : LongInt;
Begin
  ReplayOk := False;
  If C < 0 Then Exit;
  Top := Kp.RecvMax - 1;                  { plus grand compteur vu (-1 : aucun) }
  If C > Top Then
  Begin
    ReplayOk := True;
    If Not Commit Then Exit;
    D := C - Top;
    If D >= WinBits Then
      For I := 0 To 63 Do Kp.Win[I] := 0
    Else
      For I := 1 To D Do
      Begin
        B := (Top + I) And (WinBits - 1);
        Kp.Win[B Shr 5] := Kp.Win[B Shr 5] And Not (1 Shl (B And 31));
      End;
    B := C And (WinBits - 1);
    Kp.Win[B Shr 5] := Kp.Win[B Shr 5] Or (1 Shl (B And 31));
    Kp.RecvMax := C + 1;
    Exit;
  End;
  If Top - C >= WinBits Then Exit;
  B := C And (WinBits - 1);
  If ((Kp.Win[B Shr 5] Shr (B And 31)) And 1) <> 0 Then Exit;
  ReplayOk := True;
  If Commit Then Kp.Win[B Shr 5] := Kp.Win[B Shr 5] Or (1 Shl (B And 31));
End;

{ paquet IP dechiffre d'un pair (reseau derriere le tunnel) }
Procedure NetIn(P : LongInt; Pk : PBytes; N : LongInt); Forward;

Var
  PlainB : Array[0..2047] Of Byte;
  SealB : Array[0..2079] Of Byte;

{ donnees (type 4) }
Procedure WgData(M : PBytes; N, Ip, Port : LongInt);
Var P, K, C, L, Tl : LongInt;
Begin
  If (N < 32) Or (N > 2048) Then Exit;
  If Not FindIndex(G32(M, 4), P, K) Then Exit;
  If Not Pr[P].C.Enabled Then Exit;
  If G32(M, 12) <> 0 Then Exit;
  C := G32(M, 8);
  With Pr[P].Kp[K] Do
  Begin
    If PTicks - Born > RejectAfterTime Then Exit;
    If Not ReplayOk(Pr[P].Kp[K], C, False) Then Exit;
    If Not AeadOpen(@RecvKey, C, 0, Nil, 0, @M^[16], N - 16, @PlainB) Then
    Begin
      Inc(StatBad);
      Exit;
    End;
    Dummy := Ord(ReplayOk(Pr[P].Kp[K], C, True));
  End;
  L := N - 32;
  { confirmation des nouvelles cles : suivant -> courant -> precedent }
  If K = 2 Then
  Begin
    Pr[P].Kp[0] := Pr[P].Kp[1];
    Pr[P].Kp[1] := Pr[P].Kp[2];
    Pr[P].Kp[1].Confirmed := True;
    KpWipe(Pr[P].Kp[2]);
  End;
  { le pair change d'adresse (itinerance) }
  Pr[P].EpIp := Ip; Pr[P].EpPort := Port;
  Pr[P].LastRx := PTicks;
  AddBytes(Pr[P].RxMo, Pr[P].RxB, N);
  Inc(StatRxPk);
  RandStir(C Xor PRdtsc);
  If L = 0 Then Exit;                   { keepalive }
  If Pr[P].KaDue = 0 Then Pr[P].KaDue := PTicks + KeepaliveTime;
  { paquet IPv4 dont la source est l'adresse du pair (routage par cle) }
  If (PlainB[0] Shr 4) <> 4 Then Exit;
  Tl := (PlainB[2] Shl 8) Or PlainB[3];
  If (Tl < 20) Or (Tl > L) Then Exit;
  If G32B(@PlainB, 12) <> Pr[P].C.TunIp Then
  Begin
    If Warn Then LogMsg('Paquet de ' + Pr[P].C.Name + ' avec une source ' + IpStr(G32B(@PlainB, 12)) + ' refus'#130);
    Exit;
  End;
  NetIn(P, @PlainB, Tl);
End;

{ cles d'envoi valides du pair P (-1 : aucune) }
Function SendSlot(P : LongInt) : LongInt;
Begin
  SendSlot := -1;
  With Pr[P].Kp[1] Do
    If Used And Confirmed And (PTicks - Born < RejectAfterTime) And (SendCtr >= 0) And (SendCtr < $7FFFFF00) Then
      SendSlot := 1;
End;

{ envoyer un paquet IP (N octets ; 0 : keepalive) au pair P ; faux : pas
  de session }
Function WgSend(P : LongInt; Pk : PBytes; N : LongInt) : Boolean;
Var K, L, I, C : LongInt;
Begin
  WgSend := False;
  If (P < 0) Or (P >= NPr) Or (N > TunMtu) Or (Pr[P].EpIp = 0) Then Exit;
  K := SendSlot(P);
  If K < 0 Then Exit;
  L := (N + 15) And Not 15;
  For I := 0 To N - 1 Do PlainB[I] := Pk^[I];
  For I := N To L - 1 Do PlainB[I] := 0;
  With Pr[P].Kp[K] Do
  Begin
    C := SendCtr;
    Inc(SendCtr);
    SealB[0] := 4; SealB[1] := 0; SealB[2] := 0; SealB[3] := 0;
    S32(@SealB, 4, RemoteIdx);
    S32(@SealB, 8, C); S32(@SealB, 12, 0);
    AeadSeal(@SendKey, C, 0, Nil, 0, @PlainB, L, @SealB[16]);
  End;
  WgSendRaw(@SealB, L + 32, Pr[P].EpIp, Pr[P].EpPort);
  Pr[P].LastTx := PTicks;
  Pr[P].KaDue := 0;
  AddBytes(Pr[P].TxMo, Pr[P].TxB, L + 32);
  Inc(StatTxPk);
  WgSend := True;
End;

{ datagramme recu sur le port du serveur }
Procedure WgIn(M : PBytes; N, Ip, Port : LongInt);
Begin
  If N < 4 Then Exit;
  If (M^[1] <> 0) Or (M^[2] <> 0) Or (M^[3] <> 0) Then Exit;
  Case M^[0] Of
    1 : WgInitiation(M, N, Ip, Port);
    4 : WgData(M, N, Ip, Port);
  End;
  { 2 (reponse) et 3 (cookie) : le serveur n'initie pas de poignee }
End;

{ minuteries : keepalive, cles perimees effacees }
Procedure WgTimers;
Var P, K : LongInt;
Begin
  For P := 0 To NPr - 1 Do
  Begin
    If (Pr[P].KaDue <> 0) And (PTicks - Pr[P].KaDue >= 0) Then
    Begin
      Pr[P].KaDue := 0;
      Dummy := Ord(WgSend(P, @PlainB, 0));
    End;
    For K := 0 To 2 Do
      If Pr[P].Kp[K].Used And (PTicks - Pr[P].Kp[K].Born > RejectAfterTime * 3) Then KpWipe(Pr[P].Kp[K]);
  End;
End;

{ ==================================================================== }
{ Reseau derriere le tunnel : pile en espace utilisateur (ICMP, UDP,    }
{ TCP) et traduction d'adresses par les sockets de TCPIP32              }
{ ==================================================================== }

Const
  fsFree = 0; fsConn = 1; fsSynRcvd = 2; fsEstab = 3; fsDead = 4;
  CliCap = 32768;            { tampon serveur -> client d'une connexion }
  SrvCap = 16384;            { tampon client -> serveur (fenetre annoncee) }
  OurMss = 1380;             { MTU du tunnel (1420) - 40 }
  LoopIp = $7F000001;

Type
  TFlow = Record
    St, Peer, CIp, CPort, DIp, DPort, RIp, RPort, Sock, CState : LongInt;
    RcvNxt, Iss, SndUna, Sent, SndWnd, Mss, FinSeq : LongInt;
    CliB, SrvB : PBytes;
    CliHead, CliLen, SrvHead, SrvLen : LongInt;
    CliFin, ShutDone, SrvEof, FinSent, FinAcked : Boolean;
    RtoT, Rto, Retries, LastAct, Born : LongInt;
  End;
  TUdpFl = Record
    Used : Boolean;
    Peer, CPort, DIp, DPort, RIp, RPort, Sock, Last : LongInt;
  End;
  TPing = Record
    Used : Boolean;
    Peer, Id, Dst, T : LongInt;
  End;

Var
  Fl : Array[0..MaxFlows - 1] Of TFlow;
  Uf : Array[0..MaxUdpFl - 1] Of TUdpFl;
  Pg : Array[0..MaxPings - 1] Of TPing;
  IcmpSock, IpIdent : LongInt;
  NetPk : Array[0..1599] Of Byte;        { paquet vers un client }
  NetTmp : Array[0..4095] Of Byte;
  StatTcp, StatUdp, StatPing : LongInt;

{ --- sommes de controle --- }

Function CkAdd(P : PBytes; N, S : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While K + 1 < N Do
  Begin
    S := S + ((P^[K] Shl 8) Or P^[K + 1]);
    K := K + 2;
  End;
  If K < N Then S := S + (P^[K] Shl 8);
  CkAdd := S;
End;

Function CkFold(S : LongInt) : LongInt;
Begin
  While (S And $FFFF0000) <> 0 Do S := (S And $FFFF) + ((S Shr 16) And $FFFF);
  CkFold := (Not S) And $FFFF;
End;

{ somme du pseudo-en-tete (TCP, UDP) }
Function CkPseudo(Src, Dst, Proto, Len : LongInt) : LongInt;
Begin
  CkPseudo := ((Src Shr 16) And $FFFF) + (Src And $FFFF) + ((Dst Shr 16) And $FFFF) + (Dst And $FFFF) + Proto + Len;
End;

{ en-tete IPv4 de 20 octets en NetPk (donnees : Len octets apres) }
Procedure IpHdr(Src, Dst, Proto, Len : LongInt);
Begin
  NetPk[0] := $45; NetPk[1] := 0;
  S16B(@NetPk, 2, 20 + Len);
  Inc(IpIdent);
  S16B(@NetPk, 4, IpIdent And $FFFF);
  S16B(@NetPk, 6, $4000);
  NetPk[8] := 64; NetPk[9] := Proto;
  S16B(@NetPk, 10, 0);
  S32B(@NetPk, 12, Src); S32B(@NetPk, 16, Dst);
  S16B(@NetPk, 10, CkFold(CkAdd(@NetPk, 20, 0)));
End;

Function PeerByTun(Ip : LongInt) : LongInt;
Var K : LongInt;
Begin
  PeerByTun := -1;
  For K := 0 To NPr - 1 Do
    If Pr[K].C.Enabled And (Pr[K].C.TunIp = Ip) Then PeerByTun := K;
End;

{ ICMP "destination inaccessible" (Code : 1 hote, 3 port, 13 interdit)
  pour le paquet Pk du pair P }
Procedure IcmpUnreach(P : LongInt; Pk : PBytes; N, Code : LongInt);
Var Ihl, L, K : LongInt;
Begin
  Ihl := (Pk^[0] And 15) * 4;
  If Pk^[9] = 1 Then
    If (N > Ihl) And (Pk^[Ihl] <> 8) Then Exit;     { pas de reponse a une erreur ICMP }
  L := Ihl + 8;
  If L > N Then L := N;
  NetPk[20] := 3; NetPk[21] := Code;
  For K := 22 To 27 Do NetPk[K] := 0;
  For K := 0 To L - 1 Do NetPk[28 + K] := Pk^[K];
  S16B(@NetPk, 22, CkFold(CkAdd(@NetPk[20], 8 + L, 0)));
  IpHdr(CfgTunIp, Pr[P].C.TunIp, 1, 8 + L);
  Dummy := Ord(WgSend(P, @NetPk, 28 + L));
End;

{ --- ICMP : echo local, echos traduits vers le reseau --- }

Procedure IcmpIn(P : LongInt; Pk : PBytes; N, Ihl, Dst : LongInt);
Var L, K, S, Best : LongInt;
Begin
  L := N - Ihl;
  If (L < 8) Or (Pk^[Ihl] <> 8) Then Exit;
  If CkFold(CkAdd(@Pk^[Ihl], L, 0)) <> 0 Then Exit;
  If Dst = CfgTunIp Then
  Begin
    { echo du serveur lui-meme }
    For K := 0 To L - 1 Do NetPk[20 + K] := Pk^[Ihl + K];
    NetPk[20] := 0;
    S16B(@NetPk, 22, 0);
    S16B(@NetPk, 22, CkFold(CkAdd(@NetPk[20], L, 0)));
    IpHdr(CfgTunIp, Pr[P].C.TunIp, 1, L);
    Dummy := Ord(WgSend(P, @NetPk, 20 + L));
    Inc(StatPing);
    Exit;
  End;
  If (IcmpSock < 0) Or (L > 1400) Then
  Begin
    IcmpUnreach(P, Pk, N, 13);
    Exit;
  End;
  { echo traduit : identifiant $5600 + case, reponse rendue au pair }
  S := -1; Best := 0;
  For K := 0 To MaxPings - 1 Do
    If Not Pg[K].Used Then S := K
    Else If (S < 0) And (PTicks - Pg[K].T > PTicks - Pg[Best].T) Then Best := K;
  If S < 0 Then S := Best;
  Pg[S].Used := True; Pg[S].Peer := P; Pg[S].Id := G16B(Pk, Ihl + 4); Pg[S].Dst := Dst; Pg[S].T := PTicks;
  For K := 0 To L - 1 Do NetTmp[K] := Pk^[Ihl + K];
  S16B(@NetTmp, 4, $5600 + S);
  S16B(@NetTmp, 2, 0);
  S16B(@NetTmp, 2, CkFold(CkAdd(@NetTmp, L, 0)));
  Dummy := Ord(PUdpSend(IcmpSock, @NetTmp, L, Dst, 0));
  Inc(StatPing);
End;

Procedure IcmpPoll;
Var R, Ip, Port, Ihl, L, S, K, C : LongInt;
Begin
  If IcmpSock < 0 Then Exit;
  C := 0;
  Repeat
    R := PUdpRecv(IcmpSock, @NetTmp, 2048, Ip, Port);
    Inc(C);
    If R >= 28 Then
    Begin
      Ihl := (NetTmp[0] And 15) * 4;
      L := R - Ihl;
      If (Ihl >= 20) And (L >= 8) And (NetTmp[Ihl] = 0) Then
      Begin
        S := G16B(@NetTmp, Ihl + 4) - $5600;
        Ip := G32B(@NetTmp, 12);
        If (S >= 0) And (S < MaxPings) And Pg[S].Used And (Pg[S].Dst = Ip) And (Pg[S].Peer < NPr) Then
        Begin
          For K := 0 To L - 1 Do NetPk[20 + K] := NetTmp[Ihl + K];
          S16B(@NetPk, 24, Pg[S].Id);
          S16B(@NetPk, 22, 0);
          S16B(@NetPk, 22, CkFold(CkAdd(@NetPk[20], L, 0)));
          IpHdr(Ip, Pr[Pg[S].Peer].C.TunIp, 1, L);
          Dummy := Ord(WgSend(Pg[S].Peer, @NetPk, 20 + L));
          Pg[S].Used := False;
        End;
      End;
    End;
  Until (R <= 0) Or (C > 32);
  For K := 0 To MaxPings - 1 Do
    If Pg[K].Used And (PTicks - Pg[K].T > 10000) Then Pg[K].Used := False;
End;

{ --- UDP : un flux par (pair, port du client, destination) --- }

Function DnsIp : LongInt;
Begin
  If CfgDns <> 0 Then DnsIp := CfgDns Else DnsIp := PStackDns;
End;

{ paquet UDP vers le client : source Src:SPort, donnees Pl (L octets) }
Procedure UdpToPeer(P, Src, SPort, DPort : LongInt; Pl : PBytes; L : LongInt);
Var K, S : LongInt;
Begin
  If (L < 0) Or (L > TunMtu - 28) Then Exit;
  S16B(@NetPk, 20, SPort); S16B(@NetPk, 22, DPort); S16B(@NetPk, 24, 8 + L); S16B(@NetPk, 26, 0);
  For K := 0 To L - 1 Do NetPk[28 + K] := Pl^[K];
  S := CkPseudo(Src, Pr[P].C.TunIp, 17, 8 + L);
  S := CkFold(CkAdd(@NetPk[20], 8 + L, S));
  If S = 0 Then S := $FFFF;
  S16B(@NetPk, 26, S);
  IpHdr(Src, Pr[P].C.TunIp, 17, 8 + L);
  Dummy := Ord(WgSend(P, @NetPk, 28 + L));
End;

Procedure UdpIn(P : LongInt; Pk : PBytes; N, Ihl, Dst : LongInt);
Var SP, DP, L, K, F, Old, RIp, RPort : LongInt;
Begin
  If N - Ihl < 8 Then Exit;
  SP := G16B(Pk, Ihl); DP := G16B(Pk, Ihl + 2);
  L := G16B(Pk, Ihl + 4) - 8;
  If (L < 0) Or (Ihl + 8 + L > N) Then Exit;
  F := -1;
  For K := 0 To MaxUdpFl - 1 Do
    If Uf[K].Used And (Uf[K].Peer = P) And (Uf[K].CPort = SP) And (Uf[K].DIp = Dst) And (Uf[K].DPort = DP) Then F := K;
  If F < 0 Then
  Begin
    If Dst = CfgTunIp Then
    Begin
      If DP = 53 Then
      Begin
        RIp := DnsIp; RPort := 53;
        If RIp = 0 Then Exit;
      End
      Else
      Begin
        RIp := LoopIp; RPort := DP;
      End;
    End
    Else
    Begin
      RIp := Dst; RPort := DP;
    End;
    { case libre, sinon la plus ancienne }
    Old := 0;
    For K := MaxUdpFl - 1 DownTo 0 Do
      If Not Uf[K].Used Then F := K
      Else If Uf[K].Last - Uf[Old].Last < 0 Then Old := K;
    If F < 0 Then
    Begin
      F := Old;
      PSockClose(Uf[F].Sock);
      Uf[F].Used := False;
    End;
    Uf[F].Sock := PUdpOpen(0);
    If Uf[F].Sock < 0 Then Exit;
    Uf[F].Used := True; Uf[F].Peer := P; Uf[F].CPort := SP; Uf[F].DIp := Dst; Uf[F].DPort := DP;
    Uf[F].RIp := RIp; Uf[F].RPort := RPort;
  End;
  Uf[F].Last := PTicks;
  Dummy := Ord(PUdpSend(Uf[F].Sock, @Pk^[Ihl + 8], L, Uf[F].RIp, Uf[F].RPort));
  Inc(StatUdp);
End;

Procedure UdpPoll;
Var K, R, Ip, Port, C, Life : LongInt;
Begin
  For K := 0 To MaxUdpFl - 1 Do
    If Uf[K].Used Then
    Begin
      C := 0;
      Repeat
        R := PUdpRecv(Uf[K].Sock, @NetTmp, 2048, Ip, Port);
        Inc(C);
        If (R >= 0) And (Ip = Uf[K].RIp) And (Port = Uf[K].RPort) And (Uf[K].Peer < NPr) Then
        Begin
          UdpToPeer(Uf[K].Peer, Uf[K].DIp, Uf[K].DPort, Uf[K].CPort, @NetTmp, R);
          Uf[K].Last := PTicks;
        End;
      Until (R < 0) Or (C > 16);
      If Uf[K].DPort = 53 Then Life := 30000 Else Life := 120000;
      If PTicks - Uf[K].Last > Life Then
      Begin
        PSockClose(Uf[K].Sock);
        Uf[K].Used := False;
      End;
    End;
End;

{ --- TCP : le serveur tient la connexion du client et en ouvre une
  vraie (TCPIP32) vers la destination --- }

Function SeqD(A, B : LongInt) : LongInt;
Begin
  SeqD := A - B;
End;

Function SrvFree(F : LongInt) : LongInt;
Begin
  SrvFree := SrvCap - Fl[F].SrvLen;
End;

{ segment TCP vers le client : Flags, numero Seq, donnees D (L octets) }
Procedure TcpOut(F, Flags, Seq : LongInt; D : PBytes; L : LongInt);
Var Hl, K, S, W : LongInt;
Begin
  If Fl[F].Peer >= NPr Then Exit;
  If (Flags And 2) <> 0 Then Hl := 24 Else Hl := 20;
  S16B(@NetPk, 20, Fl[F].DPort); S16B(@NetPk, 22, Fl[F].CPort);
  S32B(@NetPk, 24, Seq);
  If (Flags And $10) <> 0 Then S32B(@NetPk, 28, Fl[F].RcvNxt) Else S32B(@NetPk, 28, 0);
  NetPk[32] := (Hl Div 4) Shl 4; NetPk[33] := Flags;
  W := SrvFree(F);
  If W > 65535 Then W := 65535;
  If W < 0 Then W := 0;
  S16B(@NetPk, 34, W);
  S16B(@NetPk, 36, 0); S16B(@NetPk, 38, 0);
  If Hl = 24 Then
  Begin
    NetPk[40] := 2; NetPk[41] := 4; S16B(@NetPk, 42, OurMss);
  End;
  For K := 0 To L - 1 Do NetPk[20 + Hl + K] := D^[K];
  S := CkPseudo(Fl[F].DIp, Pr[Fl[F].Peer].C.TunIp, 6, Hl + L);
  S16B(@NetPk, 36, CkFold(CkAdd(@NetPk[20], Hl + L, S)));
  IpHdr(Fl[F].DIp, Pr[Fl[F].Peer].C.TunIp, 6, Hl + L);
  Dummy := Ord(WgSend(Fl[F].Peer, @NetPk, 20 + Hl + L));
End;

{ RST en reponse a un segment sans connexion }
Procedure TcpRstTo(P, Src, Dst, SP, DP, Seq, Ack, Flags, L : LongInt);
Var S : LongInt;
Begin
  S16B(@NetPk, 20, DP); S16B(@NetPk, 22, SP);
  If (Flags And $10) <> 0 Then
  Begin
    S32B(@NetPk, 24, Ack); S32B(@NetPk, 28, 0);
    NetPk[33] := 4;
  End
  Else
  Begin
    If (Flags And 2) <> 0 Then Inc(L);
    If (Flags And 1) <> 0 Then Inc(L);
    S32B(@NetPk, 24, 0); S32B(@NetPk, 28, Seq + L);
    NetPk[33] := $14;
  End;
  NetPk[32] := $50;
  S16B(@NetPk, 34, 0); S16B(@NetPk, 36, 0); S16B(@NetPk, 38, 0);
  S := CkPseudo(Dst, Src, 6, 20);
  S16B(@NetPk, 36, CkFold(CkAdd(@NetPk[20], 20, S)));
  IpHdr(Dst, Src, 6, 20);
  Dummy := Ord(WgSend(P, @NetPk, 40));
End;

Procedure FlowFree(F : LongInt);
Begin
  If Fl[F].Sock >= 0 Then PSockClose(Fl[F].Sock);
  Fl[F].Sock := -1;
  Fl[F].St := fsFree;
End;

{ fin d'une connexion : RST au client, socket fermee (ou attente du fil
  de connexion) }
Procedure FlowReset(F : LongInt; ToClient : Boolean);
Begin
  If ToClient And (Fl[F].St >= fsSynRcvd) Then TcpOut(F, $14, SeqD(Fl[F].SndUna, -Fl[F].Sent), Nil, 0);
  If (Fl[F].St = fsConn) And (Fl[F].CState = 1) Then
  Begin
    {$IFDEF OS2PC}
    Fl[F].St := fsDead;
    Exit;
    {$ENDIF}
  End;
  FlowFree(F);
End;

{$IFDEF OS2PC}
{ fil de connexion (connect de TCPIP32 est bloquant) }
Function ConnThread(P : LongInt) : LongInt;
Var S : LongInt; R : Boolean;
Begin
  ConnThread := 0;
  S := PConnect(Fl[P].RIp, Fl[P].RPort, R);
  Fl[P].Sock := S;
  If S >= 0 Then Fl[P].CState := 2
  Else If R Then Fl[P].CState := 3
  Else Fl[P].CState := 4;
End;
{$ENDIF}

Procedure FlowStart(F : LongInt);
Var Done : Boolean; Tid : LongInt;
Begin
  Fl[F].Sock := -1;
  Fl[F].CState := 1;
  {$IFDEF OS2PC}
  Tid := 0; Done := False;
  If DosCreateThread(LongInt(@Tid), LongInt(@ConnThread), F, 0, 65536) <> 0 Then Fl[F].CState := 4;
  {$ELSE}
  Tid := 0;
  Fl[F].Sock := PConnectNb(Fl[F].RIp, Fl[F].RPort, Done);
  If Fl[F].Sock < 0 Then Fl[F].CState := 4
  Else If Done Then Fl[F].CState := 2;
  {$ENDIF}
End;

Procedure CliGet(F, Off : LongInt; D : PBytes; L : LongInt);
Var K, P : LongInt;
Begin
  P := (Fl[F].CliHead + Off) Mod CliCap;
  For K := 0 To L - 1 Do
  Begin
    D^[K] := Fl[F].CliB^[P];
    Inc(P);
    If P = CliCap Then P := 0;
  End;
End;

{ emettre vers le client ce que la fenetre permet }
Procedure FlowOutput(F : LongInt);
Var L : LongInt; Idle : Boolean;
Begin
  With Fl[F] Do
  Begin
    Idle := (Sent = 0) And Not (FinSent And Not FinAcked);
    While (Sent < CliLen) And (Sent < SndWnd) Do
    Begin
      L := CliLen - Sent;
      If L > Mss Then L := Mss;
      If L > SndWnd - Sent Then L := SndWnd - Sent;
      CliGet(F, Sent, @NetTmp, L);
      TcpOut(F, $18, SeqD(SndUna, -Sent), @NetTmp, L);
      Sent := Sent + L;
    End;
    If SrvEof And (Sent = CliLen) And Not FinSent Then
    Begin
      FinSeq := SeqD(SndUna, -CliLen);
      TcpOut(F, $11, FinSeq, Nil, 0);
      FinSent := True;
    End;
    If Idle And ((Sent > 0) Or (FinSent And Not FinAcked)) Then RtoT := PTicks + Rto;
  End;
End;

Function NextSeq(F : LongInt) : LongInt;
Begin
  With Fl[F] Do
    If FinSent Then NextSeq := SeqD(FinSeq, -1) Else NextSeq := SeqD(SndUna, -Sent);
End;

Procedure TcpIn(P : LongInt; Pk : PBytes; N, Ihl, Src, Dst : LongInt);
Var SP, DP, Seq, Ack, Doff, Flags, Win, L, F, K, O, A, Da, Take, Part, Q, Opt : LongInt; NeedAck : Boolean;
Begin
  If N - Ihl < 20 Then Exit;
  SP := G16B(Pk, Ihl); DP := G16B(Pk, Ihl + 2);
  Seq := G32B(Pk, Ihl + 4); Ack := G32B(Pk, Ihl + 8);
  Doff := (Pk^[Ihl + 12] Shr 4) * 4; Flags := Pk^[Ihl + 13]; Win := G16B(Pk, Ihl + 14);
  If (Doff < 20) Or (Ihl + Doff > N) Then Exit;
  If CkFold(CkAdd(@Pk^[Ihl], N - Ihl, CkPseudo(Src, Dst, 6, N - Ihl))) <> 0 Then Exit;
  L := N - Ihl - Doff;
  O := Ihl + Doff;
  F := -1;
  For K := 0 To MaxFlows - 1 Do
    If (Fl[K].St <> fsFree) And (Fl[K].St <> fsDead) And (Fl[K].Peer = P) And (Fl[K].CPort = SP) And
       (Fl[K].DIp = Dst) And (Fl[K].DPort = DP) Then F := K;
  If F < 0 Then
  Begin
    If (Flags And 4) <> 0 Then Exit;
    If (Flags And $12) <> 2 Then
    Begin
      TcpRstTo(P, Src, Dst, SP, DP, Seq, Ack, Flags, L);
      Exit;
    End;
    { SYN : nouvelle connexion }
    For K := MaxFlows - 1 DownTo 0 Do
      If Fl[K].St = fsFree Then F := K;
    If F < 0 Then
    Begin
      TcpRstTo(P, Src, Dst, SP, DP, Seq, Ack, Flags, L);
      Exit;
    End;
    If Fl[F].CliB = Nil Then GetMem(Fl[F].CliB, CliCap);
    If Fl[F].SrvB = Nil Then GetMem(Fl[F].SrvB, SrvCap);
    If (Fl[F].CliB = Nil) Or (Fl[F].SrvB = Nil) Then Exit;
    With Fl[F] Do
    Begin
      St := fsConn; Peer := P; CIp := Src; CPort := SP; DIp := Dst; DPort := DP;
      If Dst = CfgTunIp Then RIp := LoopIp Else RIp := Dst;
      RPort := DP;
      RcvNxt := SeqD(Seq, -1);
      RandFill(@NetTmp, 4);
      Iss := G32(@NetTmp, 0);
      SndUna := Iss; Sent := 0; SndWnd := Win; FinSeq := 0;
      CliHead := 0; CliLen := 0; SrvHead := 0; SrvLen := 0;
      CliFin := False; ShutDone := False; SrvEof := False; FinSent := False; FinAcked := False;
      Rto := 1000; Retries := 0; RtoT := 0; LastAct := PTicks; Born := PTicks;
      Mss := 536;
      { option MSS du client }
      Opt := Ihl + 20;
      While Opt < Ihl + Doff Do
      Begin
        If Pk^[Opt] = 0 Then Break;
        If Pk^[Opt] = 1 Then Inc(Opt)
        Else
        Begin
          If Opt + 1 >= Ihl + Doff Then Break;
          If (Pk^[Opt] = 2) And (Pk^[Opt + 1] = 4) And (Opt + 3 < Ihl + Doff) Then Mss := G16B(Pk, Opt + 2);
          If Pk^[Opt + 1] < 2 Then Break;
          Opt := Opt + Pk^[Opt + 1];
        End;
      End;
      If Mss > OurMss Then Mss := OurMss;
      If Mss < 64 Then Mss := 64;
    End;
    Inc(StatTcp);
    FlowStart(F);
    Exit;
  End;
  Fl[F].LastAct := PTicks;
  If (Flags And 4) <> 0 Then
  Begin
    FlowReset(F, False);
    Exit;
  End;
  Case Fl[F].St Of
    fsConn : Exit;
    fsSynRcvd :
      Begin
        If (Flags And $12) = 2 Then
        Begin
          TcpOut(F, $12, Fl[F].Iss, Nil, 0);
          Exit;
        End;
        If ((Flags And $10) = 0) Or (Ack <> SeqD(Fl[F].Iss, -1)) Then Exit;
        Fl[F].St := fsEstab;
        Fl[F].SndUna := SeqD(Fl[F].Iss, -1);
        Fl[F].Sent := 0; Fl[F].Rto := 1000; Fl[F].Retries := 0; Fl[F].RtoT := 0;
      End;
  End;
  If (Flags And 2) <> 0 Then
  Begin
    TcpOut(F, $10, NextSeq(F), Nil, 0);
    Exit;
  End;
  NeedAck := False;
  With Fl[F] Do
  Begin
    If (Flags And $10) <> 0 Then
    Begin
      A := SeqD(Ack, SndUna);
      Q := Sent;
      If FinSent Then Q := CliLen + 1;
      If (A > 0) And (A <= Q) Then
      Begin
        Da := A;
        If Da > CliLen Then Da := CliLen;
        CliHead := (CliHead + Da) Mod CliCap;
        CliLen := CliLen - Da;
        SndUna := SeqD(SndUna, -Da);
        Sent := Sent - Da;
        If Sent < 0 Then Sent := 0;
        If FinSent And (SeqD(Ack, FinSeq) >= 1) Then FinAcked := True;
        Rto := 1000; Retries := 0;
        If (Sent > 0) Or (FinSent And Not FinAcked) Then RtoT := PTicks + Rto Else RtoT := 0;
      End;
      SndWnd := Win;
    End;
    If L > 0 Then
    Begin
      K := SeqD(RcvNxt, Seq);
      If (K >= 0) And (K < L) Then
      Begin
        Take := L - K;
        If Take > SrvCap - SrvLen Then Take := SrvCap - SrvLen;
        For Part := 0 To Take - 1 Do SrvB^[(SrvHead + SrvLen + Part) Mod SrvCap] := Pk^[O + K + Part];
        SrvLen := SrvLen + Take;
        RcvNxt := SeqD(RcvNxt, -Take);
      End;
      NeedAck := True;
    End;
    If ((Flags And 1) <> 0) And (SeqD(SeqD(Seq, -L), RcvNxt) = 0) And Not CliFin Then
    Begin
      RcvNxt := SeqD(RcvNxt, -1);
      CliFin := True;
      NeedAck := True;
    End
    Else If (Flags And 1) <> 0 Then NeedAck := True;
  End;
  If NeedAck Then TcpOut(F, $10, NextSeq(F), Nil, 0);
  FlowOutput(F);
End;

{ travail d'une connexion : etat de la vraie connexion, donnees dans les
  deux sens, reemission, fin }
Procedure FlowPoll(F : LongInt);
Var R, K, L, Before : LongInt;
Begin
  Case Fl[F].St Of
    fsDead :
      If Fl[F].CState <> 1 Then FlowFree(F);
    fsConn :
      Begin
        {$IFNDEF OS2PC}
        If Fl[F].CState = 1 Then Fl[F].CState := PConnectPoll(Fl[F].Sock);
        If (Fl[F].CState = 1) And (PTicks - Fl[F].Born > 15000) Then Fl[F].CState := 4;
        {$ENDIF}
        If Fl[F].CState = 2 Then
        Begin
          Fl[F].St := fsSynRcvd;
          Fl[F].RtoT := PTicks + Fl[F].Rto;
          TcpOut(F, $12, Fl[F].Iss, Nil, 0);
        End
        Else If Fl[F].CState >= 3 Then
        Begin
          { refusee (RST au client) ou injoignable }
          TcpRstTo(Fl[F].Peer, Fl[F].CIp, Fl[F].DIp, Fl[F].CPort, Fl[F].DPort, SeqD(Fl[F].RcvNxt, 1), 0, 2, 0);
          FlowFree(F);
        End;
      End;
    fsSynRcvd :
      If PTicks - Fl[F].RtoT >= 0 Then
      Begin
        Inc(Fl[F].Retries);
        If Fl[F].Retries > 6 Then FlowFree(F)
        Else
        Begin
          Fl[F].Rto := MinI(Fl[F].Rto * 2, 8000);
          Fl[F].RtoT := PTicks + Fl[F].Rto;
          TcpOut(F, $12, Fl[F].Iss, Nil, 0);
        End;
      End;
    fsEstab :
      With Fl[F] Do
      Begin
        { vers la destination }
        If SrvLen > 0 Then
        Begin
          Before := SrvCap - SrvLen;
          L := SrvLen;
          If SrvHead + L > SrvCap Then L := SrvCap - SrvHead;
          R := PSend(Sock, @SrvB^[SrvHead], L);
          If R = -2 Then
          Begin
            FlowReset(F, True);
            Exit;
          End;
          If R > 0 Then
          Begin
            SrvHead := (SrvHead + R) Mod SrvCap;
            SrvLen := SrvLen - R;
            If SrvLen = 0 Then SrvHead := 0;
            LastAct := PTicks;
            { fenetre rouverte : le dire au client }
            If (Before < 4096) And (SrvCap - SrvLen >= 4096) Then TcpOut(F, $10, NextSeq(F), Nil, 0);
          End;
        End;
        If CliFin And (SrvLen = 0) And Not ShutDone Then
        Begin
          PShutWr(Sock);
          ShutDone := True;
        End;
        { depuis la destination }
        K := 0;
        While (Not SrvEof) And (CliLen < CliCap) And (K < 8) Do
        Begin
          L := CliCap - CliLen;
          If L > 4096 Then L := 4096;
          R := PRecv(Sock, @NetTmp, L);
          If R = 0 Then SrvEof := True
          Else If R = -2 Then
          Begin
            FlowReset(F, True);
            Exit;
          End
          Else If R < 0 Then Break
          Else
          Begin
            For L := 0 To R - 1 Do CliB^[(CliHead + CliLen + L) Mod CliCap] := NetTmp[L];
            CliLen := CliLen + R;
            LastAct := PTicks;
          End;
          Inc(K);
        End;
        FlowOutput(F);
        { fenetre du client fermee : minuterie de sonde }
        If (SndWnd = 0) And (CliLen > Sent) And (RtoT = 0) Then RtoT := PTicks + Rto;
        { reemission : retour en arriere jusqu'a SndUna }
        If (RtoT <> 0) And (PTicks - RtoT >= 0) Then
        Begin
          Inc(Retries);
          If Retries > 12 Then
          Begin
            FlowReset(F, True);
            Exit;
          End;
          Rto := MinI(Rto * 2, 8000);
          RtoT := PTicks + Rto;
          If (SndWnd = 0) And (CliLen > 0) Then
          Begin
            { sonde d'un octet : le client repond avec sa fenetre }
            CliGet(F, 0, @NetTmp, 1);
            TcpOut(F, $18, SndUna, @NetTmp, 1);
            If Sent < 1 Then Sent := 1;
          End
          Else
          Begin
            Sent := 0;
            If FinSent And Not FinAcked Then FinSent := False;
            FlowOutput(F);
            RtoT := PTicks + Rto;
          End;
        End;
        If CliFin And FinAcked And (SrvLen = 0) Then
        Begin
          FlowFree(F);
          Exit;
        End;
        If PTicks - LastAct > 600000 Then FlowReset(F, True);
      End;
  End;
End;

{ --- paquet IP d'un pair --- }
Procedure NetIn(P : LongInt; Pk : PBytes; N : LongInt);
Var Ihl, Proto, Src, Dst, Q : LongInt;
Begin
  Ihl := (Pk^[0] And 15) * 4;
  If (Ihl < 20) Or (Ihl > N) Then Exit;
  If CkFold(CkAdd(Pk, Ihl, 0)) <> 0 Then Exit;
  { fragments : ignores (pas de reassemblage) }
  If (G16B(Pk, 6) And $3FFF) <> 0 Then Exit;
  Proto := Pk^[9];
  Src := G32B(Pk, 12); Dst := G32B(Pk, 16);
  If Dst <> CfgTunIp Then
  Begin
    If InTunnel(Dst) Then
    Begin
      Q := PeerByTun(Dst);
      If (Q >= 0) And (Q <> P) And CfgP2P Then
      Begin
        If Not WgSend(Q, Pk, N) Then IcmpUnreach(P, Pk, N, 1);
      End
      Else If (Dst <> (TunNet Or Not TunMask)) Then IcmpUnreach(P, Pk, N, 1);
      Exit;
    End;
    If (Dst = 0) Or (Dst = -1) Or (((Dst Shr 28) And 15) >= 14) Then Exit;
    If Not CfgNat Then
    Begin
      IcmpUnreach(P, Pk, N, 13);
      Exit;
    End;
  End;
  Case Proto Of
    1 : IcmpIn(P, Pk, N, Ihl, Dst);
    6 : TcpIn(P, Pk, N, Ihl, Src, Dst);
    17 : UdpIn(P, Pk, N, Ihl, Dst);
  Else
    IcmpUnreach(P, Pk, N, 2);
  End;
End;

Procedure NetInit;
Var K : LongInt;
Begin
  For K := 0 To MaxFlows - 1 Do
  Begin
    Fl[K].St := fsFree; Fl[K].Sock := -1;
  End;
  For K := 0 To MaxUdpFl - 1 Do Uf[K].Used := False;
  For K := 0 To MaxPings - 1 Do Pg[K].Used := False;
  IpIdent := PTicks And $FFFF;
End;

Procedure NetDone;
Var K, T : LongInt; Busy : Boolean;
Begin
  For K := 0 To MaxFlows - 1 Do
    If (Fl[K].St = fsSynRcvd) Or (Fl[K].St = fsEstab) Then FlowReset(K, True)
    Else If Fl[K].St = fsConn Then FlowReset(K, False);
  { fils de connexion encore en cours : les attendre un peu }
  T := PTicks;
  Repeat
    Busy := False;
    For K := 0 To MaxFlows - 1 Do
      If Fl[K].St = fsDead Then
      Begin
        If Fl[K].CState <> 1 Then FlowFree(K) Else Busy := True;
      End;
    If Busy Then PSleep(50);
  Until (Not Busy) Or (PTicks - T > 8000);
  For K := 0 To MaxUdpFl - 1 Do
    If Uf[K].Used Then
    Begin
      PSockClose(Uf[K].Sock);
      Uf[K].Used := False;
    End;
  If IcmpSock >= 0 Then PSockClose(IcmpSock);
  IcmpSock := -1;
End;

{ ==================================================================== }
{ Boucle du serveur (tache du programme)                                }
{ ==================================================================== }

Var
  RxBuf : Array[0..2047] Of Byte;

Function FlowCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxFlows - 1 Do
    If Fl[K].St <> fsFree Then Inc(N);
  FlowCount := N;
End;

Procedure ServerLoop;
Var R, Ip, Port, C, K, MaxFd, LastTm, LastPrs : LongInt; M : TFdMask;
Begin
  SrvRun := True;
  SrvMsg := '';
  If Not PNetInit Then
  Begin
    SrvMsg := 'r'#130'seau absent (TCPIP32)';
    SrvRun := False;
    Exit;
  End;
  Dummy := PStackDns;
  If Not SKeyOk Then Dummy := Ord(KeyLoad);
  If Not SKeyOk Then
  Begin
    SrvMsg := 'cl'#130' du serveur impossible '#133' cr'#130'er';
    SrvRun := False;
    Exit;
  End;
  WgSetup;
  USock := PUdpOpen(SrvPort);
  If USock < 0 Then
  Begin
    SrvMsg := 'port UDP ' + IStr(SrvPort) + ' d'#130'j'#133' pris';
    LogMsg('Impossible d''ouvrir le port UDP ' + IStr(SrvPort));
    SrvRun := False;
    Exit;
  End;
  NetInit;
  IcmpSock := PIcmpOpen;
  ApplyPeers(True);
  PeersDirty := False;
  SrvT0 := PTicks;
  LogMsg('Serveur VPN d'#130'marr'#130' : UDP ' + IStr(SrvPort) + ', tunnel ' + IpStr(CfgTunIp) + '/' + IStr(CfgPrefix) + ', ' +
         IStr(NPr) + ' pair(s)');
  LastTm := PTicks; LastPrs := PTicks;
  While Not SrvStop Do
  Begin
    { pairs ajoutes ou retires par VPNSRV /ADDPEER, /DELPEER... }
    If (PTicks - LastPrs >= 3000) And Not PeersBusy Then
    Begin
      LastPrs := PTicks;
      If PeersChanged Then
      Begin
        PeersLoad;
        PeersDirty := True;
        LogMsg('Pairs relus (' + DataDir + '\VPNSRV.PRS modifi'#130') : ' + IStr(NPc) + ' pair(s)');
      End;
    End;
    If PeersDirty Then
    Begin
      PeersDirty := False;
      ApplyPeers(False);
    End;
    C := 0;
    Repeat
      R := PUdpRecv(USock, @RxBuf, 2048, Ip, Port);
      If R > 0 Then WgIn(@RxBuf, R, Ip, Port);
      Inc(C);
    Until (R <= 0) Or (C > 64);
    UdpPoll;
    IcmpPoll;
    For K := 0 To MaxFlows - 1 Do
      If Fl[K].St <> fsFree Then FlowPoll(K);
    If PTicks - LastTm >= 100 Then
    Begin
      LastTm := PTicks;
      WgTimers;
    End;
    If C <= 1 Then
    Begin
      { attendre un datagramme ou des donnees d'une connexion }
      FdZero(M);
      FdSet(M, USock); MaxFd := USock;
      If IcmpSock >= 0 Then
      Begin
        FdSet(M, IcmpSock); MaxFd := MaxI(MaxFd, IcmpSock);
      End;
      For K := 0 To MaxUdpFl - 1 Do
        If Uf[K].Used Then
        Begin
          FdSet(M, Uf[K].Sock); MaxFd := MaxI(MaxFd, Uf[K].Sock);
        End;
      For K := 0 To MaxFlows - 1 Do
        If (Fl[K].St = fsEstab) And (Not Fl[K].SrvEof) And (Fl[K].CliLen < CliCap) Then
        Begin
          FdSet(M, Fl[K].Sock); MaxFd := MaxI(MaxFd, Fl[K].Sock);
        End;
      Dummy := PSelect(M, MaxFd + 1, 10);
    End;
  End;
  NetDone;
  PSockClose(USock);
  USock := -1;
  LogMsg('Serveur VPN arr'#136't'#130);
  SrvRun := False;
End;

{ ==================================================================== }
{ Essais (/SELFTEST)                                                    }
{ ==================================================================== }

Var
  StOk, StBad : LongInt;
  StOut : Array[0..47] Of String[100];
  StN : LongInt;

Procedure StLine(S : String);
Begin
  If StN < 48 Then
  Begin
    StOut[StN] := S;
    Inc(StN);
  End;
  {$IFNDEF OS2PC}
  WriteLn(S);
  {$ENDIF}
End;

Procedure Check(Nm, Got, Want : String);
Begin
  If Got = Want Then
  Begin
    Inc(StOk);
    StLine('  ok     ' + Nm);
  End
  Else
  Begin
    Inc(StBad);
    StLine('  '#144'CHEC  ' + Nm);
    StLine('         obtenu  : ' + Copy(Got, 1, 80));
    StLine('         attendu : ' + Copy(Want, 1, 80));
  End;
End;

{ poignee de main complete : initiation produite par une autre mise en
  oeuvre (cryptography + hashlib de Python, d'apres le protocole de
  WireGuard) avec des cles fixes ; le serveur doit reconnaitre le pair,
  repondre octet pour octet comme elle, puis dechiffrer un paquet de
  donnees et rejeter sa repetition }
Procedure TestHandshake;
Const
  SrvPrivH = '48d4ea6be1d3b65d1c59a12c3ee8bb2ff7cd2bd22bb7cd1d7a2e44eab5a4a960';
  CliPubH = '07a37cbc142093c8b755dc1b10e86cb426374ad16aa853ed0bdfc0b2b86d1c7c';
  EphH = '5843f4b3bd0c96b45b6e07ab62fd0fc74f9f4c02da6cc61b96bbe3e6e4dbad4c';
  InitH1 = '01000000443322115869aff450549732cbaaed5e5df9b30a6da31cb0e5742bad5ad4a1a768f1a67be64dee3b9fbdc4a0470db49614656517e9aabc367e03c3e50f76c2c3b3abb0592887';
  InitH2 = '9b267a018d98a3e3cb0dd2660d8bf10fc9ce1d10df524c2a4bbe0435c5e447355ee7c0907d900e4e1a6bb606826d51a52da1ac475a794711ed2300000000000000000000000000000000';
  RespH1 = '0200000088776655443322116d42371d93187a0d7534575ce0194d7124cc918bb8d8756c3f3f061931f112525e70';
  RespH2 = 'cd28e1ee1d67d7642dffaab9158e84e10ddbe91f3137198885c22ae9c32900000000000000000000000000000000';
  DataH = '040000008877665500000000000000004fe5b92f6a5a44dfe4a056f31f67c714b83e9816806e1b304d29ef9c1a3717d33eda5424bd62656693860898f0f696990a0d7055403e543856952e7053fc0d8c';
Var Msg : Array[0..255] Of Byte; N, I, Seq0 : LongInt; S : String; Log0 : Boolean;
Begin
  N := 0;
  { pas de trace des essais dans le journal }
  Log0 := CfgLog; Seq0 := LogSeq;
  CfgLog := False;
  HexTo(SrvPrivH, @SPriv, 32);
  PubOf(SPub, SPriv);
  SKeyOk := True;
  WgSetup;
  NPc := 1;
  FillChar(Pc[0], SizeOf(TPeerCfg), 0);
  Pc[0].Name := 'essai'; Pc[0].Enabled := True; Pc[0].TunIp := $0A080002;
  HexTo(CliPubH, @Pc[0].Pub, 32);
  NPr := 0;
  ApplyPeers(True);
  TestEph := True;
  HexTo(EphH, @TestEphKey, 32);
  N := HexTo(InitH1, @Msg, 128);
  N := N + HexTo(InitH2, @Msg[N], 128);
  USock := -1; LastOutN := 0;
  WgIn(@Msg, N, $7F000001, 40000);
  S := HexOf(@LastOut, 46);
  Check('WireGuard : cl'#130' publique du serveur', HexOf(@SPub, 32), '0781476f8759e6eb70040410de9cf4c6ee5301d4c9363ab0e67ed8ec56620c6f');
  Check('WireGuard : initiation (148 octets) accept'#130'e', IStr(LastOutN), '92');
  Check('WireGuard : r'#130'ponse (d'#130'but)', S, RespH1);
  Check('WireGuard : r'#130'ponse (fin)', HexOf(@LastOut[46], 46), RespH2);
  { paquet de donnees du client (ping de 10.8.0.2 vers 10.8.0.1) }
  N := HexTo(DataH, @Msg, 128);
  StatRxPk := 0;
  WgIn(@Msg, N, $7F000001, 40000);
  Check('WireGuard : donn'#130'es d'#130'chiffr'#130'es (cl'#130's de transport)', IStr(StatRxPk), '1');
  Check('WireGuard : r'#130'ponse au ping chiffr'#130'e (80 octets)', IStr(LastOutN) + ' ' + IStr(LastOut[0]), '80 4');
  WgIn(@Msg, N, $7F000001, 40000);
  Check('WireGuard : r'#130'p'#130'tition du m'#136'me paquet rejet'#130'e', IStr(StatRxPk), '1');
  Check('WireGuard : cl'#130's confirm'#130'es (suivant -> courant)', IStr(Ord(Pr[0].Kp[1].Confirmed)), '1');
  TestEph := False;
  CfgLog := Log0; LogSeq := Seq0;
  FillChar(SPriv, 32, 0); SKeyOk := False;
  NPc := 0; NPr := 0;
  I := 0;
End;

Procedure SelfTest;
Var K : Array[0..63] Of Byte; B : Array[0..255] Of Byte; O : Array[0..255] Of Byte; T : TB32;
    I : LongInt; S : String; Pr_, Pu, Q : TB32; N : Array[0..23] Of Byte; Kp : TKeyPair;
Begin
  StOk := 0; StBad := 0; StN := 0;
  S := 'abc';
  StrB(S, @B);
  Hash2(@T, @B, 3, Nil, 0);
  Check('BLAKE2s("abc") (RFC 7693)', HexOf(@T, 32), '508c5e8c327c14e2e1a72ba34eeb452f37458b209ed63a294d999b4c86675982');
  For I := 0 To 199 Do B[I] := I;
  Hash2(@T, @B, 100, @B[100], 100);
  Check('BLAKE2s 200 octets', HexOf(@T, 32), '6d244e1a06ce4ef578dd0f63aff0936706735119ca9c8d22d86c801414ab9741');
  For I := 0 To 31 Do K[I] := I;
  S := 'OS2-Zero';
  StrB(S, @B);
  Mac16(@T, @K, 32, @B, 8);
  Check('BLAKE2s '#133' cl'#130', 16 octets', HexOf(@T, 16), 'e7ddce4a188ed606b456cec36cc57083');
  S := 'WireGuard';
  StrB(S, @B);
  HmacB(@T, @K, 32, @B, 9);
  Check('HMAC-BLAKE2s', HexOf(@T, 32), '5415924543576b3f5ee867c94e1aab70586d33b32fae3fccd2c635b3e1d7198d');
  For I := 0 To 11 Do N[I] := 0;
  N[7] := $4A;
  S := 'Ladies and Gentlemen of the class of ''99: If I could offer you only one tip for the future, sunscreen would be it.';
  StrB(S, @B);
  ChaXor(@K, 1, @N, @B, @O, Length(S));
  Check('ChaCha20 (RFC 8439, 2.4.2)', HexOf(@O, 32) + HexOf(@O[96], 18),
        '6e2e359a2568f98041ba0728dd0d6981e97e7aec1d4360c20a27afccfd9fae0b5af90bbf74a35be6b40b8eedf2785e42874d');
  HexTo('85d6be7857556d337f4452fe42d506a80103808afb0db2fd4abff6af4149f51b', @K, 32);
  S := 'Cryptographic Forum Research Group';
  StrB(S, @B);
  Poly1305(@T, @B, Length(S), @K);
  Check('Poly1305 (RFC 8439, 2.5.2)', HexOf(@T, 16), 'a8061dc1305136c6c22b8baf0c0127a9');
  For I := 0 To 31 Do K[I] := $80 + I;
  HexTo('070000004041424344454647', @N, 12);
  HexTo('50515253c0c1c2c3c4c5c6c7', @Q, 12);
  S := 'Ladies and Gentlemen of the class of ''99: If I could offer you only one tip for the future, sunscreen would be it.';
  StrB(S, @B);
  AeadSealN(@K, @N, @Q, 12, @B, Length(S), @O);
  Check('ChaCha20-Poly1305 (RFC 8439, 2.8.2)', HexOf(@O, 16) + ' ' + HexOf(@O[Length(S)], 16),
        'd31a8d34648e60db7b86afbc53ef7ec2 1ae10b594f09e26a7e902ecbd0600691');
  O[5] := O[5] Xor 1;
  If AeadOpenN(@K, @N, @Q, 12, @O, Length(S) + 16, @B[128]) Then S := 'acceptee' Else S := 'refusee';
  Check('ChaCha20-Poly1305 : octet chang'#130' refus'#130, S, 'refusee');
  For I := 0 To 31 Do K[I] := I;
  HexTo('000000090000004a0000000031415927', @N, 16);
  HChaCha(@K, @N, @T);
  Check('HChaCha20 (xchacha-03, 2.2.1)', HexOf(@T, 32), '82413b4227b27bfed30e42508a877d73a0f9e4d58a74a853c12ec41326d3ecdc');
  For I := 0 To 31 Do K[I] := $80 + I;
  For I := 0 To 23 Do N[I] := $40 + I;
  S := 'Ladies and Gentlemen of the class of ''99: If I could offer you only one tip for the future, sunscreen would be it.';
  StrB(S, @B);
  XSeal(@K, @N, @Q, 12, @B, Length(S), @O);
  Check('XChaCha20-Poly1305 (xchacha-03, A.3.1)', HexOf(@O, 16) + ' ' + HexOf(@O[Length(S)], 16),
        'bd6d179d3e83d43b9576579493c0e939 c0875924c1c7987947deafd8780acf49');
  HexTo('77076d0a7318a57d3c16c17251b26645df4c2f87ebc0992ab177fba51db92c2a', @Pr_, 32);
  PubOf(Pu, Pr_);
  Check('X25519 cl'#130' publique (RFC 7748, 6.1)', HexOf(@Pu, 32), '8520f0098930a754748b7ddcb43ef75a0dbf3a0d26381af4eba4a98eaa9b4e6a');
  HexTo('de9edb7d7b7dc1b4d35b61c2ece435373f8343c85b78674dadfc7e146f882b4f', @Q, 32);
  X25519(T, Pr_, Q);
  Check('X25519 secret partag'#130' (RFC 7748, 6.1)', HexOf(@T, 32), '4a5d9d5ba4ce2de1728e3bf480350f25e07e21c947d19e3376f09b3c1e161742');
  { fenetre anti-rejeu }
  FillChar(Kp, SizeOf(Kp), 0);
  S := '';
  If ReplayOk(Kp, 5, True) Then S := S + '1' Else S := S + '0';
  If ReplayOk(Kp, 5, True) Then S := S + '1' Else S := S + '0';
  If ReplayOk(Kp, 3, True) Then S := S + '1' Else S := S + '0';
  If ReplayOk(Kp, 3000, True) Then S := S + '1' Else S := S + '0';
  If ReplayOk(Kp, 900, True) Then S := S + '1' Else S := S + '0';
  If ReplayOk(Kp, 1000, True) Then S := S + '1' Else S := S + '0';
  Check('Fen'#136'tre anti-rejeu (2048 compteurs)', S, '101101');
  TestHandshake;
  FillChar(Pr_, 32, 0);
  StLine(IStr(StOk) + ' essais r'#130'ussis, ' + IStr(StBad) + ' '#130'chec(s).');
End;

{ ==================================================================== }
{ Ligne de commande                                                      }
{ ==================================================================== }

Var
  OptStart, OptMin, OptQuit, OptDetached : Boolean;
  OptPort, OptExit : LongInt;

Procedure SOut(S : String);
Begin
  WriteLn(S);
End;

Procedure Usage;
Begin
  SOut('VPNSRV - Serveur VPN d''OS2-Zero ' + AppVer + ' (WireGuard, UDP ' + IStr(DefPort) + ')');
  SOut('');
  SOut('  VPNSRV                  fen'#136'tre du serveur');
  SOut('  VPNSRV /START [/MIN]    serveur d'#130'marr'#130' tout de suite (CONFIG.SYS : RUN=)');
  SOut('  VPNSRV /PORT:n          port UDP d'''#130'coute pour cette fois');
  SOut('  VPNSRV /ADDPEER:nom [/KEY:cl'#130'] [/IP:a.b.c.d] [/PSK] [/FILE:chemin]');
  SOut('                          ajoute un pair ; sans /KEY : configuration du client');
  SOut('                          cr'#130#130'e (nom.conf, contient la cl'#130' priv'#130'e du client)');
  SOut('  VPNSRV /EXPORT:nom [/FILE:chemin]');
  SOut('                          nouvelle configuration du client (nouvelles cl'#130's)');
  SOut('  VPNSRV /DELPEER:nom     supprime un pair');
  SOut('  VPNSRV /LIST            cl'#130' publique du serveur et pairs');
  SOut('  VPNSRV /SELFTEST        essais de la cryptographie et du protocole');
  SOut('');
  SOut('R'#130'glages : ' + DataDir + '\VPNSRV.CFG ; pairs : VPNSRV.PRS ; journal : VPNSRV.LOG');
End;

Function ArgVal(A : String; P : LongInt) : String;
Begin
  ArgVal := Copy(A, P, 255);
End;

Procedure ListPeers;
Var K : LongInt; S : String;
Begin
  SOut('Serveur VPN d''OS2-Zero : cl'#130' publique ' + B64Of(@SPub, 32));
  SOut('Point d''acc'#138's : ' + EndpointStr + ', tunnel ' + IpStr(CfgTunIp) + '/' + IStr(CfgPrefix));
  If NPc = 0 Then SOut('Aucun pair.');
  For K := 0 To NPc - 1 Do
  Begin
    S := '  ' + Pc[K].Name + '  ' + IpStr(Pc[K].TunIp) + '  ' + B64Of(@Pc[K].Pub, 32);
    If Pc[K].HasPsk Then S := S + '  (cl'#130' pr'#130'-partag'#130'e)';
    If Not Pc[K].Enabled Then S := S + '  (d'#130'sactiv'#130')';
    SOut(S);
  End;
End;

Procedure ParseArgs;
Var K, I, Ip : LongInt; A, U, Add, Exp, Del, Key, IpS, FileS, Nm, Err : String; Psk, DoList, DoTest : Boolean;
    Txt : TBuf; C : TPeerCfg;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptDetached := False; OptPort := 0; OptExit := 0;
  Add := ''; Exp := ''; Del := ''; Key := ''; IpS := ''; FileS := ''; Psk := False; DoList := False; DoTest := False;
  For K := 1 To ParamCount Do
  Begin
    A := ParamStr(K);
    U := UpStr(A);
    If (U = '/START') Or (U = '-START') Then OptStart := True
    Else If (U = '/MIN') Or (U = '-MIN') Then OptMin := True
    Else If U = '/DETACHED' Then OptDetached := True
    Else If U = '/COOKIE' Then CfgCookie := True
    Else If Copy(U, 1, 6) = '/PORT:' Then OptPort := SVal(ArgVal(A, 7), 0)
    Else If Copy(U, 1, 9) = '/ADDPEER:' Then Add := ArgVal(A, 10)
    Else If Copy(U, 1, 8) = '/EXPORT:' Then Exp := ArgVal(A, 9)
    Else If Copy(U, 1, 9) = '/DELPEER:' Then Del := ArgVal(A, 10)
    Else If Copy(U, 1, 5) = '/KEY:' Then Key := ArgVal(A, 6)
    Else If Copy(U, 1, 4) = '/IP:' Then IpS := ArgVal(A, 5)
    Else If Copy(U, 1, 6) = '/FILE:' Then FileS := ArgVal(A, 7)
    Else If U = '/PSK' Then Psk := True
    Else If U = '/LIST' Then DoList := True
    Else If U = '/SELFTEST' Then DoTest := True
    Else If (U = '/?') Or (U = '-?') Or (U = '/H') Or (U = '--HELP') Then
    Begin
      Usage;
      OptQuit := True;
      Exit;
    End
    Else
    Begin
      SOut('VPNSRV : param'#138'tre inconnu ' + A + ' (VPNSRV /? pour l''aide)');
      OptQuit := True; OptExit := 1;
      Exit;
    End;
  End;
  If (OptPort < 0) Or (OptPort > 65535) Then OptPort := 0;
  If DoTest Then
  Begin
    SelfTest;
    {$IFDEF OS2PC}
    For I := 0 To StN - 1 Do SOut(StOut[I]);
    {$ENDIF}
    OptQuit := True;
    If StBad > 0 Then OptExit := 1;
    Exit;
  End;
  If Add <> '' Then
  Begin
    OptQuit := True; OptExit := 1;
    If Not NameOk(Add) Then
    Begin
      SOut('Nom de pair invalide (lettres, chiffres, - _ . ; 32 caract'#138'res au plus).');
      Exit;
    End;
    If PeerFind(Add) >= 0 Then
    Begin
      SOut('Le pair ' + Add + ' existe d'#130'j'#133'.');
      Exit;
    End;
    If NPc >= MaxPeers Then
    Begin
      SOut('Trop de pairs (' + IStr(MaxPeers) + ' au plus).');
      Exit;
    End;
    FillChar(C, SizeOf(C), 0);
    C.Name := Add; C.Enabled := True;
    If IpS <> '' Then
    Begin
      If Not ParseIp(IpS, Ip) Then
      Begin
        SOut('Adresse invalide : ' + IpS);
        Exit;
      End;
    End
    Else Ip := FreeTunIp;
    Err := TunIpProblem(Ip, -1);
    If Err <> '' Then
    Begin
      SOut('Adresse ' + IpStr(Ip) + ' refus'#130'e : ' + Err);
      Exit;
    End;
    C.TunIp := Ip;
    If Psk Then
    Begin
      RandFill(@C.Psk, 32);
      C.HasPsk := True;
    End;
    If Key <> '' Then
    Begin
      If B64To(Key, @C.Pub, 32) <> 32 Then
      Begin
        SOut('Cl'#130' publique invalide (44 caract'#138'res en base 64).');
        Exit;
      End;
      For I := 0 To NPc - 1 Do
        If SameBytes(@Pc[I].Pub, @C.Pub, 32) Then
        Begin
          SOut('Cette cl'#130' est d'#130'j'#133' celle du pair ' + Pc[I].Name + '.');
          Exit;
        End;
    End;
    Pc[NPc] := C;
    Inc(NPc);
    If Key = '' Then
    Begin
      Nm := PeerExport(NPc - 1, FileS, Txt);
      BufFree(Txt);
      If Nm = '' Then
      Begin
        SOut('Impossible d'''#130'crire la configuration du client.');
        Dec(NPc);
        Exit;
      End;
      SOut('Configuration du client ' + Add + ' : ' + Nm);
      SOut('Ce fichier contient la cl'#130' priv'#130'e du client : le transmettre par un moyen s'#150'r, puis l''effacer.');
    End;
    If Not PeersSave Then
    Begin
      SOut('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.PRS');
      Exit;
    End;
    SOut('Pair ' + Add + ' ajout'#130' : ' + IpStr(Ip));
    OptExit := 0;
    Exit;
  End;
  If Exp <> '' Then
  Begin
    OptQuit := True; OptExit := 1;
    K := PeerFind(Exp);
    If K < 0 Then
    Begin
      SOut('Pair inconnu : ' + Exp);
      Exit;
    End;
    Nm := PeerExport(K, FileS, Txt);
    BufFree(Txt);
    If (Nm = '') Or Not PeersSave Then
    Begin
      SOut('Impossible d'''#130'crire la configuration.');
      Exit;
    End;
    SOut('Nouvelle configuration du client ' + Pc[K].Name + ' : ' + Nm + ' (l''ancienne ne vaut plus).');
    SOut('Ce fichier contient la cl'#130' priv'#130'e du client : le transmettre par un moyen s'#150'r, puis l''effacer.');
    OptExit := 0;
    Exit;
  End;
  If Del <> '' Then
  Begin
    OptQuit := True; OptExit := 1;
    K := PeerFind(Del);
    If K < 0 Then
    Begin
      SOut('Pair inconnu : ' + Del);
      Exit;
    End;
    For I := K To NPc - 2 Do Pc[I] := Pc[I + 1];
    Dec(NPc);
    If PeersSave Then
    Begin
      SOut('Pair ' + Del + ' supprim'#130'.');
      OptExit := 0;
    End;
    Exit;
  End;
  If DoList Then
  Begin
    ListPeers;
    OptQuit := True;
  End;
End;

Procedure CoreInit;
Begin
  USock := -1; IcmpSock := -1;
  SrvRun := False; SrvStop := False; SrvMsg := '';
  LogSeq := 0; NPc := 0; NPr := 0; PeersDirty := False; PeersBusy := False; LastWarn := PTicks - 100000;
  StatHs := 0; StatRefused := 0; StatCookies := 0; StatRxPk := 0; StatTxPk := 0; StatBad := 0;
  StatTcp := 0; StatUdp := 0; StatPing := 0;
  FillChar(InitT, SizeOf(InitT), 0); InitPos := 0;
  TestEph := False;
  FillChar(Fl, SizeOf(Fl), 0);
  NetInit;
  RandInit;
  PickDir;
  CfgLoad;
  PeersLoad;
  Dummy := Ord(PNetInit);
  If MyIpAddr = 0 Then Dummy := PStackDns;
  Dummy := Ord(KeyLoad);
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
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400; BN_CLICKED = 1;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22;
  { commandes }
  cmQuit = 100; cmExport = 101; cmInfo = 102; cmStart = 110; cmStop = 111; cmSettings = 113; cmArch = 115;
  cmPeers = 120; cmAddPeer = 121; cmAuto = 130; cmLog = 131; cmNat = 132; cmP2P = 133; cmHelp = 140; cmAbout = 141;
  cmSelfTest = 142;
  idOk = 200; idCancel = 201; idAdd = 202; idEdit = 203; idDel = 204; idList = 205; idExp = 206; idOnOff = 207;
  idCopy = 208; idShow = 209;
  idE0 = 210; idChk0 = 230; idTxt0 = 250;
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
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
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
  DlgPeer : LongInt;               { pair modifie (-1 : nouveau) }
  ExpTxt : TBuf;                   { configuration exportee (boite 4) }
  ExpPath : String;
  ExpShow, ExpBack : Boolean;
  ArFrame : LongInt;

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
  If S < 0 Then S := 0;
  If S >= 3600 Then Ago := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60)
  Else If S >= 60 Then Ago := IStr(S Div 60) + ' min ' + Pad2(S Mod 60)
  Else Ago := IStr(S) + ' s';
End;

Function Volume(Mo, B : LongInt) : String;
Begin
  If Mo >= 10 Then Volume := IStr(Mo) + ' Mo'
  Else If Mo > 0 Then Volume := IStr(Mo * 1024 + B Div 1024) + ' Ko'
  Else If B >= 10240 Then Volume := IStr(B Div 1024) + ' Ko'
  Else Volume := IStr(B) + ' o';
End;

Function Col(S : String; N : LongInt) : String;
Begin
  S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  Col := S;
End;

Function AutoStartOn : Boolean; Forward;

{ pair du serveur (etat de la tache) correspondant a Pc[K] }
Function LiveOf(K : LongInt) : LongInt;
Var J : LongInt;
Begin
  LiveOf := -1;
  If Not SrvRun Then Exit;
  For J := 0 To NPr - 1 Do
    If SameBytes(@Pr[J].C.Pub, @Pc[K].Pub, 32) Then LiveOf := J;
End;

Function PeerUp(J : LongInt) : Boolean;
Begin
  PeerUp := (J >= 0) And Pr[J].Kp[1].Used And Pr[J].Kp[1].Confirmed And (PTicks - Pr[J].LastRx < 180000);
End;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W, J, NUp, C : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Serveur VPN d''OS2-Zero (WireGuard, UDP ' + IStr(CfgPort) + ')', ClrWhite);
  { serveur }
  Groove(Hps, 8, 48, W - 8, 156, 'Serveur');
  If SrvRun Then
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrGreen);
    S := 'En marche : UDP ' + IStr(SrvPort) + ', tunnel ' + IpStr(CfgTunIp) + '/' + IStr(CfgPrefix) + ', depuis ' +
         Ago(PTicks - SrvT0);
  End
  Else
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrRed);
    S := 'Arr'#136't'#130;
    If SrvMsg <> '' Then S := S + ' : ' + SrvMsg;
  End;
  Txt(Hps, 40, 62, S, 0);
  Txt(Hps, 20, 80, 'Noise_IKpsk2 : Curve25519, ChaCha20-Poly1305, BLAKE2s (WireGuard)', 0);
  If SKeyOk Then S := 'Cl'#130' publique : ' + B64Of(@SPub, 32)
  Else S := 'Cl'#130' du serveur : cr'#130#130'e au premier d'#130'marrage';
  Txt(Hps, 20, 98, S, ClrDark);
  S := 'Point d''acc'#138's : ' + EndpointStr;
  If CfgNat Then S := S + '   NAT : oui' Else S := S + '   NAT : non';
  If CfgP2P Then S := S + '   pair '#133' pair : oui' Else S := S + '   pair '#133' pair : non';
  Txt(Hps, 20, 116, Copy(S, 1, (W - 40) Div 8), 0);
  If DnsIp <> 0 Then S := 'DNS relay'#130' : ' + IpStr(DnsIp) Else S := 'DNS : aucun serveur connu';
  If AutoStartOn Then S := S + '   D'#130'marrage avec OS/2 : oui' Else S := S + '   D'#130'marrage avec OS/2 : non';
  Txt(Hps, 20, 134, S, 0);
  { pairs }
  Groove(Hps, 8, 170, W - 8, 300, 'Pairs');
  NUp := 0;
  For K := 0 To NPc - 1 Do
    If PeerUp(LiveOf(K)) Then Inc(NUp);
  If NPc = 0 Then
    Txt(Hps, 20, 186, 'Aucun pair : Pairs -> Ajouter un pair (la configuration du client est cr'#130#130'e).', ClrDark)
  Else
  Begin
    Txt(Hps, 32, 186, Col('Nom', 14) + Col('Tunnel', 11) + Col('Poign'#130'e de main', 20) + Col('Re'#135'us', 9) + 'Envoy'#130's', ClrNavy);
    Y := 204;
    For K := 0 To NPc - 1 Do
    Begin
      If Y + 16 > 296 Then
      Begin
        Txt(Hps, 20, Y - 2, '... ' + IStr(NPc - K) + ' autre(s) : Pairs -> G'#130'rer les pairs', ClrDark);
        Break;
      End;
      J := LiveOf(K);
      If Not Pc[K].Enabled Then
      Begin
        S := 'd'#130'sactiv'#130; C := $808080;
      End
      Else If (J >= 0) And (Pr[J].LastHs <> 0) Then
      Begin
        S := 'il y a ' + Ago(PTicks - Pr[J].LastHs);
        If PeerUp(J) Then C := ClrGreen Else C := ClrDark;
      End
      Else
      Begin
        S := 'jamais'; C := ClrDark;
      End;
      Bar(Hps, 20, Y + 3, 28, Y + 11, C);
      S := Col(Pc[K].Name, 12) + '  ' + Col(IpStr(Pc[K].TunIp), 11) + Col(S, 20);
      If J >= 0 Then S := S + Col(Volume(Pr[J].RxMo, Pr[J].RxB), 9) + Volume(Pr[J].TxMo, Pr[J].TxB);
      Txt(Hps, 32, Y, Copy(S, 1, (W - 52) Div 8), 0);
      Y := Y + 16;
    End;
  End;
  { journal }
  Groove(Hps, 8, 314, W - 8, PaintH - 8, 'Journal');
  Txt(Hps, 20, 330, 'Connect'#130's : ' + IStr(NUp) + '/' + IStr(NPc) + '   poign'#130'es : ' + IStr(StatHs) + '   refus : ' +
      IStr(StatRefused) + '   cookies : ' + IStr(StatCookies) + '   TCP : ' + IStr(StatTcp), 0);
  Y := 350;
  { les dernieres lignes qui tiennent dans le cadre }
  J := MinI(16, MaxI(1, (PaintH - 12 - Y) Div 16));
  For K := MaxI(0, LogSeq - J) To LogSeq - 1 Do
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

Procedure MAttr(Id, Mask : LongInt; On_ : Boolean);
Var A : LongInt;
Begin
  If On_ Then A := Mask Else A := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, Mask Or (A Shl 16));
End;

Procedure MenuState;
Begin
  If MenuH = 0 Then Exit;
  MAttr(cmStart, MIA_DISABLED, SrvRun);
  MAttr(cmStop, MIA_DISABLED, Not SrvRun);
  MAttr(cmAuto, MIA_CHECKED, AutoStartOn);
  MAttr(cmNat, MIA_CHECKED, CfgNat);
  MAttr(cmP2P, MIA_CHECKED, CfgP2P);
End;

{ --- CONFIG.SYS : RUN=...VPNSRV.EXE /START /MIN --- }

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
  S := UpStr(ParamStr(0));
  { lance depuis une invite : ParamStr(0) est ce qui a ete tape }
  If S = '' Then S := 'C:\VPNSRV.EXE';
  If Pos('\', S) = 0 Then S := 'C:\' + S;
  If Pos('.EXE', S) = 0 Then S := S + '.EXE';
  MyExe := S;
End;

Var
  AutoCache : Boolean;
  AutoT : LongInt;

Function AutoStartOn : Boolean;
Var B : TBuf; K : LongInt; L : String; On_ : Boolean;
Begin
  { relu au plus une fois par 5 s (la fenetre se redessine chaque seconde) }
  If (AutoT <> 0) And (PTicks - AutoT < 5000) Then
  Begin
    AutoStartOn := AutoCache;
    Exit;
  End;
  On_ := False;
  If ReadFileBuf(CfgSysPath, B, 262144) Then
  Begin
    L := '';
    For K := 0 To B.Len Do
      If (K = B.Len) Or (B.P^[K] = 10) Or (B.P^[K] = 13) Then
      Begin
        L := UpStr(Trim(L));
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('VPNSRV', L) > 0) Then On_ := True;
        L := '';
      End
      Else If Length(L) < 250 Then L := L + Chr(B.P^[K]);
  End;
  BufFree(B);
  AutoCache := On_;
  AutoT := PTicks;
  If AutoT = 0 Then AutoT := 1;
  AutoStartOn := On_;
End;

Function SetAutoStart(On_ : Boolean) : Boolean;
Var B, O : TBuf; K : LongInt; L, U : String; Done : Boolean;
Begin
  SetAutoStart := False;
  AutoT := 0;
  If Not ReadFileBuf(CfgSysPath, B, 262144) Then Exit;
  BufInit(O);
  L := ''; Done := False;
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      If (Length(L) > 0) And (L[Length(L)] = #13) Then Delete(L, Length(L), 1);
      U := UpStr(Trim(L));
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('VPNSRV', U) > 0) Then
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
  AutoT := 0;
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
  While SrvRun And (PTicks - T < 10000) Do PSleep(50);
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

Procedure LblId(Id : LongInt; T : String; X, Y, W : LongInt);
Begin
  GrayBg(Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 18, Id));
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
Var Fcf, CX, CY : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If DlgFr <> 0 Then Exit;
  DlgKind := Kind; NDlgCtl := 0;
  PeersBusy := True;
  Fcf := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fcf), Z('VpnSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  PeersBusy := False;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MainFr);
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

Procedure Buttons(Y : LongInt);
Begin
  Dummy := Ctl(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, Y, 90, 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 110, Y, 90, 26, idCancel);
End;

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt; Fl_ : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or Fl_, X, Y, W, 22, Id);
End;

Function CheckBox(Id : LongInt; S : String; On_ : Boolean; X, Y : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, S, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, Length(S) * 8 + 28, 22, Id);
  GrayBg(C);
  If On_ Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  CheckBox := C;
End;

Procedure Err(S : String);
Begin
  Dummy := Ask(S, 'Serveur VPN', MB_OK Or MB_ICONERROR);
End;

{ 1 : parametres }
Procedure OpenSettings;
Var S : String;
Begin
  DlgOpen(1, 'Param'#138'tres du Serveur VPN', 580, 420);
  Lbl('Port d'''#130'coute (UDP) :', 12, 12, 330);
  Dummy := Entry(idE0, IStr(CfgPort), 350, 12, 90, 0);
  Lbl('Adresse du serveur dans le tunnel :', 12, 42, 330);
  Dummy := Entry(idE0 + 1, IpStr(CfgTunIp), 350, 42, 130, 0);
  Lbl('Longueur du pr'#130'fixe du tunnel (16 '#133' 30) :', 12, 72, 330);
  Dummy := Entry(idE0 + 2, IStr(CfgPrefix), 350, 72, 60, 0);
  Lbl('Point d''acc'#138's annonc'#130' (vide : auto) :', 12, 102, 330);
  Dummy := Entry(idE0 + 3, CfgEndpoint, 350, 102, 218, 0);
  If CfgDns <> 0 Then S := IpStr(CfgDns) Else S := '';
  Lbl('DNS relay'#130' (vide : celui d''OS2-Zero) :', 12, 132, 330);
  Dummy := Entry(idE0 + 4, S, 350, 132, 130, 0);
  Lbl('Keepalive des clients (s, 0 : aucun) :', 12, 162, 330);
  Dummy := Entry(idE0 + 5, IStr(CfgKeepalive), 350, 162, 60, 0);
  Dummy := CheckBox(idChk0, 'NAT : acc'#138's au r'#130'seau et '#133' Internet derri'#138're le serveur', CfgNat, 12, 196);
  Dummy := CheckBox(idChk0 + 1, 'Les pairs se joignent entre eux (pair '#133' pair)', CfgP2P, 12, 224);
  Dummy := CheckBox(idChk0 + 2, 'Journal (VPNSRV.LOG)', CfgLog, 12, 252);
  Dummy := CheckBox(idChk0 + 3, 'D'#130'marrer le serveur avec OS/2 (CONFIG.SYS)', AutoStartOn, 12, 280);
  Lbl('Un changement de port ou d''adresse red'#130'marre le serveur ; les', 12, 312, 560);
  Lbl('configurations de clients d'#130'j'#133' export'#130'es sont '#133' refaire.', 12, 334, 560);
  Buttons(378);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var P, A, L, D, Ka, K : LongInt; Ep, Ds : String; Restart, Auto : Boolean;
Begin
  P := SVal(CtlText(idE0), -1);
  If (P < 1) Or (P > 65535) Then
  Begin
    Err('Le port doit '#136'tre entre 1 et 65535.');
    Exit;
  End;
  If Not ParseIp(Trim(CtlText(idE0 + 1)), A) Then
  Begin
    Err('Adresse du serveur dans le tunnel invalide (ex. 10.8.0.1).');
    Exit;
  End;
  L := SVal(CtlText(idE0 + 2), -1);
  If (L < 16) Or (L > 30) Then
  Begin
    Err('Le pr'#130'fixe doit '#136'tre entre 16 et 30 (24 : 254 adresses).');
    Exit;
  End;
  Ep := Trim(CtlText(idE0 + 3));
  Ds := Trim(CtlText(idE0 + 4));
  D := 0;
  If Ds <> '' Then
    If Not ParseIp(Ds, D) Then
    Begin
      Err('Adresse du DNS invalide.');
      Exit;
    End;
  Ka := SVal(CtlText(idE0 + 5), -1);
  If (Ka < 0) Or (Ka > 3600) Then
  Begin
    Err('PersistentKeepalive : 0 '#133' 3600 secondes.');
    Exit;
  End;
  { les pairs doivent rester dans le reseau du tunnel }
  For K := 0 To NPc - 1 Do
    If ((Pc[K].TunIp Xor A) And (Not 0 Shl (32 - L))) <> 0 Then
    Begin
      Err('Le pair ' + Pc[K].Name + ' (' + IpStr(Pc[K].TunIp) + ') sortirait du r'#130'seau du tunnel.');
      Exit;
    End
    Else If Pc[K].TunIp = A Then
    Begin
      Err('Le pair ' + Pc[K].Name + ' a d'#130'j'#133' l''adresse ' + IpStr(A) + '.');
      Exit;
    End;
  Restart := SrvRun And ((P <> SrvPort) Or (A <> CfgTunIp) Or (L <> CfgPrefix));
  CfgPort := P; CfgTunIp := A; CfgPrefix := L; CfgEndpoint := Copy(Ep, 1, 63); CfgDns := D; CfgKeepalive := Ka;
  CfgNat := Checked(idChk0); CfgP2P := Checked(idChk0 + 1); CfgLog := Checked(idChk0 + 2);
  Auto := Checked(idChk0 + 3);
  If Not CfgSave Then Err('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.CFG.');
  If Auto <> AutoStartOn Then
    If Not SetAutoStart(Auto) Then Err('Impossible de modifier ' + CfgSysPath + '.');
  DlgClose;
  If Restart Then
  Begin
    StopServer;
    SrvPort := CfgPort;
    StartServer;
  End
  Else If Not SrvRun Then SrvPort := CfgPort;
  MenuState;
End;

{ 2 : pairs }
Procedure FillPeers;
Var K, H : LongInt; S : String;
Begin
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To NPc - 1 Do
  Begin
    S := Col(Pc[K].Name, 14) + ' ' + IpStr(Pc[K].TunIp);
    If Pc[K].HasPsk Then S := S + ' (PSK)';
    If Not Pc[K].Enabled Then S := S + ' (d'#130'sactiv'#130')';
    Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(S));
  End;
  If NPc > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenPeers;
Begin
  DlgOpen(2, 'Pairs du Serveur VPN', 520, 330);
  Lbl('Clients autoris'#130's (une cl'#130' publique chacun) :', 12, 10, 380);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 300, 226, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 324, 36, 184, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Modifier...', BS_PUSHBUTTON Or WS_TABSTOP, 324, 68, 184, 26, idEdit);
  Dummy := Ctl(WC_BUTTON, 'Activer / d'#130'sactiver', BS_PUSHBUTTON Or WS_TABSTOP, 324, 100, 184, 26, idOnOff);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 324, 132, 184, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Exporter la config...', BS_PUSHBUTTON Or WS_TABSTOP, 324, 164, 184, 26, idExp);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 324, 236, 184, 26, idCancel);
  Lbl('Le serveur ne garde que les cl'#130's publiques des clients.', 12, 274, 500);
  Lbl('Pairs enregistr'#130's dans ' + DataDir + '\VPNSRV.PRS.', 12, 296, 500);
  FillPeers;
End;

Function SelPeer : LongInt;
Var H, I : LongInt;
Begin
  SelPeer := -1;
  H := WinWindowFromID(DlgCl, idList);
  I := WinSendMsg(H, LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I < NPc) Then SelPeer := I;
End;

{ 3 : pair (ajout ou modification) }
Procedure OpenPeer(K : LongInt);
Var S : String;
Begin
  DlgPeer := K;
  If K < 0 Then DlgOpen(3, 'Ajouter un pair', 560, 300)
  Else DlgOpen(3, 'Pair ' + Pc[K].Name, 560, 300);
  Lbl('Nom :', 12, 12, 190);
  If K < 0 Then S := '' Else S := Pc[K].Name;
  Dummy := Entry(idE0, S, 210, 12, 200, 0);
  Lbl('Cl'#130' publique du client :', 12, 44, 190);
  If K < 0 Then S := '' Else S := B64Of(@Pc[K].Pub, 32);
  Dummy := Entry(idE0 + 1, S, 210, 44, 338, 0);
  Lbl('(vide : cl'#130's cr'#130#130'es, config. export'#130'e)', 210, 68, 338);
  Lbl('Adresse dans le tunnel :', 12, 98, 190);
  If K < 0 Then S := IpStr(FreeTunIp) Else S := IpStr(Pc[K].TunIp);
  Dummy := Entry(idE0 + 2, S, 210, 98, 130, 0);
  Dummy := CheckBox(idChk0, 'Cl'#130' pr'#130'-partag'#130'e (PresharedKey, en plus des cl'#130's)', (K >= 0) And Pc[K].HasPsk, 12, 132);
  Dummy := CheckBox(idChk0 + 1, 'Pair actif (sinon : poign'#130'es de main refus'#130'es)', (K < 0) Or Pc[K].Enabled, 12, 160);
  Lbl('La cl'#130' publique s''obtient du client WireGuard (wg pubkey).', 12, 196, 540);
  Lbl('Une nouvelle cl'#130' pr'#130'-partag'#130'e demande d''exporter la configuration.', 12, 218, 540);
  Buttons(260);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure OpenExport(K : LongInt; Back : Boolean); Forward;

Procedure PeerOk;
Var C : TPeerCfg; Nm, Ks, E : String; Ip, F, I : LongInt; NewPsk, NeedExp : Boolean;
Begin
  Nm := Trim(CtlText(idE0)); Ks := Trim(CtlText(idE0 + 1));
  If Not NameOk(Nm) Then
  Begin
    Err('Nom invalide : lettres, chiffres, - _ . (32 caract'#138'res au plus).');
    Exit;
  End;
  F := PeerFind(Nm);
  If (F >= 0) And (F <> DlgPeer) Then
  Begin
    Err('Le pair ' + Nm + ' existe d'#130'j'#133'.');
    Exit;
  End;
  If Not ParseIp(Trim(CtlText(idE0 + 2)), Ip) Then
  Begin
    Err('Adresse dans le tunnel invalide.');
    Exit;
  End;
  E := TunIpProblem(Ip, DlgPeer);
  If E <> '' Then
  Begin
    Err('Adresse ' + IpStr(Ip) + ' : ' + E);
    Exit;
  End;
  If DlgPeer < 0 Then
  Begin
    If NPc >= MaxPeers Then
    Begin
      Err('Trop de pairs (' + IStr(MaxPeers) + ' au plus).');
      Exit;
    End;
    FillChar(C, SizeOf(C), 0);
  End
  Else C := Pc[DlgPeer];
  NeedExp := False;
  If Ks <> '' Then
  Begin
    If B64To(Ks, @C.Pub, 32) <> 32 Then
    Begin
      Err('Cl'#130' publique invalide (44 caract'#138'res en base 64).');
      Exit;
    End;
    For I := 0 To NPc - 1 Do
      If (I <> DlgPeer) And SameBytes(@Pc[I].Pub, @C.Pub, 32) Then
      Begin
        Err('Cette cl'#130' est d'#130'j'#133' celle du pair ' + Pc[I].Name + '.');
        Exit;
      End;
  End
  Else NeedExp := True;
  C.Name := Nm; C.TunIp := Ip;
  C.Enabled := Checked(idChk0 + 1);
  NewPsk := Checked(idChk0) And Not C.HasPsk;
  If NewPsk Then
  Begin
    RandFill(@C.Psk, 32);
    NeedExp := True;
  End;
  If Not Checked(idChk0) Then FillChar(C.Psk, 32, 0);
  C.HasPsk := Checked(idChk0);
  If DlgPeer < 0 Then
  Begin
    DlgPeer := NPc;
    Inc(NPc);
  End;
  Pc[DlgPeer] := C;
  PeersDirty := True;
  If Not PeersSave Then Err('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.PRS.');
  F := DlgPeer;
  DlgClose;
  If NeedExp Then OpenExport(F, True) Else OpenPeers;
End;

{ 4 : configuration exportee d'un client }
Procedure ExpLines;
Var K, N, L : LongInt; S : String;
Begin
  { texte de la configuration, ligne par ligne, dans les etiquettes
    idTxt0.. ; cle privee masquee sauf si demandee }
  N := 0; S := '';
  For K := 0 To ExpTxt.Len Do
    If (K = ExpTxt.Len) Or (ExpTxt.P^[K] = 10) Then
    Begin
      If (Copy(S, 1, 10) = 'PrivateKey') And Not ExpShow Then S := 'PrivateKey = ******** (Afficher la cl'#130' priv'#130'e)';
      If (Copy(S, 1, 12) = 'PresharedKey') And Not ExpShow Then S := 'PresharedKey = ********';
      If (S <> '') And (S[1] <> '#') And (N < 14) Then
      Begin
        SetCtl(idTxt0 + N, S);
        Inc(N);
      End;
      S := '';
    End
    Else If Length(S) < 80 Then S := S + Chr(ExpTxt.P^[K]);
  For L := N To 13 Do SetCtl(idTxt0 + L, '');
End;

Procedure OpenExport(K : LongInt; Back : Boolean);
Var I : LongInt;
Begin
  ExpBack := Back;
  ExpShow := False;
  BufFree(ExpTxt);
  ExpPath := PeerExport(K, '', ExpTxt);
  If Not PeersSave Then Err('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.PRS.');
  DlgOpen(4, 'Configuration du client ' + Pc[K].Name, 600, 440);
  If ExpPath <> '' Then Lbl('Fichier : ' + ExpPath, 12, 8, 580)
  Else Lbl('Fichier impossible '#133' '#130'crire : copiez le texte.', 12, 8, 580);
  For I := 0 To 13 Do LblId(idTxt0 + I, '', 24, 34 + I * 18, 564);
  Lbl('ATTENTION : cette configuration contient la cl'#130' priv'#130'e du client.', 12, 296, 580);
  Lbl('La transmettre par un moyen s'#150'r, l''importer dans le client (WireGuard :', 12, 318, 580);
  Lbl('Importer un tunnel), puis effacer le fichier. Une nouvelle exportation', 12, 340, 580);
  Lbl('cr'#130'e de nouvelles cl'#130's : la configuration pr'#130'c'#130'dente ne vaut plus.', 12, 362, 580);
  Dummy := CheckBox(idShow, 'Afficher la cl'#130' priv'#130'e', False, 12, 402);
  Dummy := Ctl(WC_BUTTON, 'Copier', BS_PUSHBUTTON Or WS_TABSTOP, 376, 402, 100, 26, idCopy);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 488, 402, 100, 26, idCancel);
  ExpLines;
End;

Procedure ExpCopy;
Var P : PBytes;
Begin
  If ExpTxt.Len = 0 Then Exit;
  GetMem(P, ExpTxt.Len + 1);
  If P = Nil Then Exit;
  Move(ExpTxt.P^[0], P^[0], ExpTxt.Len);
  P^[ExpTxt.Len] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(P), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
    Dummy := Ask('Configuration copi'#130'e dans le presse-papiers (avec la cl'#130' priv'#130'e du client).', 'Serveur VPN',
                 MB_OK Or MB_ICONINFO);
  End;
  FillChar(P^[0], ExpTxt.Len, 0);
  FreeMem(P, ExpTxt.Len + 1);
End;

Procedure ExpClose;
Begin
  If ExpTxt.Len > 0 Then FillChar(ExpTxt.P^[0], ExpTxt.Len, 0);
  BufFree(ExpTxt);
  DlgClose;
  If ExpBack Then OpenPeers;
End;

{ 5 : informations de connexion }
Procedure OpenInfo;
Begin
  DlgOpen(5, 'Informations de connexion', 600, 330);
  Lbl('Cl'#130' publique du serveur (PublicKey du [Peer] du client) :', 12, 10, 580);
  If SKeyOk Then Dummy := Entry(idE0, B64Of(@SPub, 32), 12, 34, 576, ES_READONLY)
  Else Lbl('(cr'#130#130'e au premier d'#130'marrage du serveur)', 12, 34, 576);
  Lbl('Point d''acc'#138's (Endpoint) : ' + EndpointStr, 12, 66, 580);
  Lbl('Adresse du serveur dans le tunnel : ' + IpStr(CfgTunIp) + '/' + IStr(CfgPrefix), 12, 90, 580);
  If CfgNat Then Lbl('AllowedIPs du client : 0.0.0.0/0 (tout par le tunnel, NAT)', 12, 114, 580)
  Else Lbl('AllowedIPs du client : ' + IpStr(TunNet) + '/' + IStr(CfgPrefix) + ' (tunnel seulement)', 12, 114, 580);
  Lbl('Par le tunnel : ping ' + IpStr(CfgTunIp) + ', http://' + IpStr(CfgTunIp) + '/ (Serveur Web),', 12, 146, 580);
  Lbl('ssh ' + IpStr(CfgTunIp) + ' (Serveur SSH), DNS ' + IpStr(CfgTunIp) + ' (relay'#130').', 12, 168, 580);
  Lbl('Derri'#138're un routeur : rediriger le port UDP ' + IStr(CfgPort) + ' vers OS2-Zero ; QEMU :', 12, 200, 580);
  Lbl('-nic user,hostfwd=udp::' + IStr(CfgPort) + '-:' + IStr(CfgPort) + ' (Endpoint : adresse de l''h'#147'te).', 12, 222, 580);
  Lbl('La cl'#130' priv'#130'e du serveur ne quitte jamais ' + DataDir + '\VPNSRV.KEY.', 12, 254, 580);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 488, 292, 100, 26, idCancel);
End;

{ 6 : essais }
Procedure OpenSelfTest;
Var K : LongInt;
Begin
  SelfTest;
  DlgOpen(6, 'Essais de la cryptographie et du protocole', 600, 440);
  For K := 0 To MinI(StN, 22) - 1 Do LblId(0, StOut[K], 12, 6 + K * 17, 580);
  If StN > 22 Then LblId(0, StOut[StN - 1], 12, 6 + 22 * 17, 580);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 488, 406, 100, 26, idCancel);
  { la cle du serveur a ete remplacee par celle des essais : la relire }
  Dummy := Ord(KeyLoad);
  PeersLoad;
End;

{ --- architecture (schemas, comme SSHSRV et RDPSRV) ---
  Commandes de dessin (une chaine par commande, champs separes par |) :
    H|titre                     titre de la page
    B|x|y|l|h|c|titre|ligne...  boite : bandeau colore et lignes de texte
    Z|x|y|l|h|c|titre           zone : cadre et titre colores
    L|x|y|c|texte               texte
    N|x|y|n                     numero d'etape (pastille)
    A|c|x1|y1|x2|y2...          fleche (segments), D : double pointe
    V|c|x|y1|y2                 ligne de vie (diagramme de sequence)
    T|c|x1|y1|x2|y2             rectangle plein (marque)
  Couleurs : N marine, B bleu, G vert, R rouge, O orange, P violet,
  T sarcelle, K gris, M bordeaux, Y olive. }

Const
  ArW = 632;
  ArClientH = 438;
  ArBtnY = 406;
  ArPages = 3;

Var
  ArClient, ArHps, ArH, ArCur, ArLastC : LongInt;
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

Procedure ArSeg(X1, Y1, X2, Y2, C : LongInt);
Var T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  If Y1 = Y2 Then ArFill(X1, Y1 - 1, X2 + 1, Y1 + 1, C)
  Else ArFill(X1 - 1, Y1, X1 + 1, Y2 + 1, C);
End;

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
    X := ArI(2);
    ArFill(X, ArI(3), X + 1, ArI(4), $808080);
  End
  Else If ArF[0] = 'T' Then ArFill(ArI(2), ArI(3), ArI(4) + 1, ArI(5) + 1, ArRgb(ArF[1]));
End;

Procedure ArPage1;
Begin
  ArCmd('H|VPNSRV : couches du Serveur VPN (WireGuard) et chemin d''un paquet');
  ArCmd('B|6|24|180|82|B|Client WireGuard|Windows, Linux (wg),|Android, iOS, macOS|fichier nom.conf|export'#130' par VPNSRV');
  ArCmd('L|6|108|B|UDP 51820 (r'#130'glable)');
  ArCmd('B|6|128|180|98|K|Fichiers C:\VPNSRV|VPNSRV.CFG r'#130'glages|VPNSRV.PRS pairs|VPNSRV.KEY cl'#130' priv'#130'e|' +
    'VPNSRV.LOG journal|nom.conf client');
  ArCmd('B|6|236|180|68|P|Fen'#136'tre PM|menus, panneau,|Param'#138'tres, Pairs,|Exporter la config.');
  ArCmd('B|6|314|180|82|O|Noyau OS2KRNL|t'#131'ches (DosCreate-|Thread), horloge,|al'#130'a (RDTSC),|fichiers');
  ArCmd('Z|198|20|430|378|N|VPNSRV.EXE : t'#131'che serveur du programme');
  ArCmd('B|206|38|414|38|T|TCPIP32.DLL + pilote (E1000, PCNET, ENA, XENNET)|socket UDP du serveur ; sockets ' +
    'TCP, UDP, ICMP');
  ArCmd('B|206|84|414|68|B|WireGuard : poign'#130'e de main (r'#130'pondeur)|Noise_IKpsk2 : X25519, BLAKE2s, HKDF|' +
    'mac1 toujours ; charge : r'#130'ponse cookie (mac2)|horodatage TAI64N : rejeu refus'#130);
  ArCmd('B|206|160|414|68|G|WireGuard : donn'#130'es (type 4)|ChaCha20-Poly1305, compteur 64 bits|fen'#136'tre anti-' +
    'rejeu 2048 ; cl'#130's de 3 min|keepalive ; routage par cl'#130' (source = pair)');
  ArCmd('B|206|236|414|53|M|Pile IP en espace utilisateur|IPv4 : ICMP (echo), UDP, TCP (MSS 1380)|pas de pilote ' +
    'virtuel : aucun changement de TCPIP32');
  ArCmd('B|206|297|414|53|O|Relais (traduction d''adresses)|TCP : vraie connexion, UDP : flux, ping brut|' +
    '10.8.0.1 -> 127.0.0.1 (services d''OS2-Zero)');
  ArCmd('B|206|358|414|38|K|Serveur Web, SSH, DNS (relay'#130'), Internet (NAT)|pairs entre eux : 10.8.0.x -> 10.8.0.y');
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
  ArCmd('H|Poign'#130'e de main Noise_IKpsk2 (WireGuard) : le client initie, VPNSRV r'#130'pond');
  ArCmd('B|20|22|144|18|B|Client (initiateur)');
  ArCmd('B|468|22|144|18|N|VPNSRV (r'#130'pondeur)');
  ArCmd('V|B|92|40|396');
  ArCmd('V|N|540|40|396');
  ArCmd('N|4|50|1');
  ArCmd('L|100|44|B|Initiation (148 o) : index, Ei, statique, TAI64N, mac1');
  ArCmd('A|B|92|62|540|62');
  ArCmd('N|4|77|2');
  ArCmd('L|100|71|R|sous charge : Cookie (64 o, XChaCha20-Poly1305)');
  ArCmd('D|R|540|89|92|89');
  ArCmd('N|4|104|3');
  ArCmd('L|100|98|B|Initiation avec mac2 = MAC(cookie, message)');
  ArCmd('A|B|92|116|540|116');
  ArCmd('N|4|131|4');
  ArCmd('L|100|129|G|DH(Sr,Ei), DH(Sr,Si) : cl'#130' du client connue ?');
  ArCmd('T|G|534|135|546|137');
  ArCmd('N|4|158|5');
  ArCmd('L|100|156|G|horodatage > dernier (rejeu), Er, DH(Er,Ei), PSK');
  ArCmd('T|G|534|162|546|164');
  ArCmd('N|4|185|6');
  ArCmd('L|100|179|N|R'#130'ponse (92 o) : index, Er, vide chiffr'#130', mac1');
  ArCmd('A|N|540|197|92|197');
  ArCmd('N|4|212|7');
  ArCmd('L|100|210|P|cl'#130's de transport = HKDF(C) : envoi, r'#130'ception');
  ArCmd('T|P|86|216|98|218');
  ArCmd('T|P|534|216|546|218');
  ArCmd('N|4|239|8');
  ArCmd('L|100|233|B|Donn'#130'es (type 4) : confirme les nouvelles cl'#130's');
  ArCmd('A|B|92|251|540|251');
  ArCmd('N|4|266|9');
  ArCmd('L|100|260|P|Donn'#130'es : paquets IP chiffr'#130's, compteur 64 bits');
  ArCmd('D|P|92|278|540|278');
  ArCmd('N|4|293|10');
  ArCmd('L|100|287|K|rien '#133' envoyer : keepalive (32 o) apr'#138's 10 s');
  ArCmd('D|K|92|305|540|305');
  ArCmd('N|4|320|11');
  ArCmd('L|100|314|B|2 min : nouvelle initiation (nouvelles cl'#130's)');
  ArCmd('A|B|92|332|540|332');
  ArCmd('N|4|347|12');
  ArCmd('L|100|341|R|3 min sans poign'#130'e : cl'#130's effac'#130'es, paquets refus'#130's');
  ArCmd('T|R|534|353|546|355');
  ArCmd('L|20|370|K|Sr/Si : cl'#130's statiques ; Er/Ei : cl'#130's '#130'ph'#130'm'#138'res');
End;

Procedure ArPage3;
Begin
  ArCmd('H|Paquet IP d'#130'chiffr'#130' d''un pair : pile en espace utilisateur et relais');
  ArCmd('B|6|24|200|52|B|Paquet IPv4 du pair|source = adresse du pair|(sinon refus'#130')');
  ArCmd('B|222|24|196|52|K|Destination ?|en-t'#136'te et somme|de contr'#148'le v'#130'rifi'#130's');
  ArCmd('B|434|24|192|52|R|Refus|fragments, IPv6 ;|NAT coup'#130' : ICMP 13');
  ArCmd('A|B|206|50|222|50');
  ArCmd('A|R|418|50|434|50');
  ArCmd('B|6|92|196|84|G|10.8.0.1 (serveur)|ICMP echo : r'#130'ponse|UDP 53 : DNS relay'#130'|TCP, UDP : vers|127.0.0.1 (m'#136'me port)');
  ArCmd('B|218|92|196|84|P|10.8.0.x (autre pair)|pair '#133' pair permis :|paquet rechiffr'#130' pour|ce pair ;' +
    ' sinon|ICMP inaccessible');
  ArCmd('B|430|92|196|84|O|autre adresse (NAT)|TCP : vraie connexion|UDP : flux (2 min)|ICMP : socket brute,|' +
    'identifiant traduit');
  ArCmd('A|K|320|76|320|84|104|84|104|92');
  ArCmd('A|K|320|76|320|92');
  ArCmd('A|K|320|76|320|84|528|84|528|92');
  ArCmd('Z|4|192|624|204|N|Relais TCP (un par connexion, 32 au plus)');
  ArCmd('B|12|212|196|84|M|SYN du pair|connect() par TCPIP32|(t'#131'che '#133' part : 6 s|au plus) ; refus :|RST au pair');
  ArCmd('B|222|212|196|84|M|SYN-ACK au pair|seulement si la|connexion a r'#130'ussi ;|MSS 1380 (MTU|du tunnel 1420)');
  ArCmd('B|432|212|188|84|K|Fin|FIN dans les deux|sens (shutdown),|RST, inactivit'#130'|10 min');
  ArCmd('B|12|310|296|74|O|Pair -> destination|tampon 16 Ko = fen'#136'tre annonc'#130'e ;|send() non bloquant ;' +
    ' fen'#136'tre|rouverte : ACK au pair');
  ArCmd('B|324|310|296|74|O|Destination -> pair|tampon 32 Ko ; segments dans la|fen'#136'tre du pair ; ' +
    'r'#130#130'mission|(1 s, doubl'#130' jusqu''a 8 s)');
  ArCmd('A|M|208|254|222|254');
  ArCmd('A|K|418|254|432|254');
  ArCmd('A|O|320|296|320|302|160|302|160|310');
  ArCmd('A|O|320|296|320|302|472|302|472|310');
End;

Procedure ArPage(N : LongInt);
Begin
  Case N Of
    1 : ArPage1;
    2 : ArPage2;
    3 : ArPage3;
  End;
End;

Function ArTabName(N : LongInt) : String;
Begin
  ArTabName := '';
  Case N Of
    1 : ArTabName := '1. Couches';
    2 : ArTabName := '2. Poign'#130'e';
    3 : ArTabName := '3. R'#130'seau';
  End;
End;

Procedure ArPaint;
Var K, X : LongInt;
Begin
  ArFill(0, 0, ArW, ArClientH, $CCCCCC);
  ArPage(ArCur);
  For K := 1 To ArPages Do
  Begin
    X := 6 + (K - 1) * 146;
    If K = ArCur Then ArFill(X, ArBtnY - 4, X + 140, ArBtnY - 1, $000080);
  End;
End;

Function ArProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fs, Vk, Id : LongInt;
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
        Fs := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fs And $40) = 0) And ((Fs And 2) <> 0) Then
        Begin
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

Procedure ArOpen(Title : String; Owner, OwnerCl : LongInt);
Var Fcf, Fw, Fh, Sw, Sh, K : LongInt; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  ArCur := 1;
  Dummy := WinRegisterClass(Hab, Z('ARCHWIN'), LongInt(@ArProc), 0, 0);
  Fcf := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  ArClient := 0;
  ArFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fcf), Z('ARCHWIN'), Z2(Title), 0, 0, 0, LongInt(@ArClient));
  If ArFrame = 0 Then Exit;
  For K := 1 To ArPages Do
    Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z(ArTabName(K)), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                             6 + (K - 1) * 146, ArClientH - ArBtnY - 26, 140, 26, ArClient, HWND_TOP, K, 0, 0);
  Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z('Fermer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           ArW - 104, ArClientH - ArBtnY - 26, 98, 26, ArClient, HWND_TOP, 99, 0, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ArW; Rc[3] := ArClientH;
  Dummy := WinCalcFrameRect(ArFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  K := MaxI(0, (Sh - Fh) Div 2);
  Fcf := MaxI(0, (Sw - Fw) Div 2);
  Dummy := WinSetWindowPos(ArFrame, HWND_TOP, Fcf, K, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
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

{ --- clavier et messages des boites --- }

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

Procedure DlgCancel;
Begin
  Case DlgKind Of
    3 :
      Begin
        DlgClose;
        OpenPeers;
      End;
    4 : ExpClose;
  Else
    DlgClose;
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, I : LongInt; Rc : Array[0..3] Of LongInt;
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
    WM_CONTROL :
      If (DlgKind = 4) And ((Mp1 And $FFFF) = idShow) And (((Mp1 Shr 16) And $FFFF) = BN_CLICKED) Then
      Begin
        ExpShow := Checked(idShow);
        ExpLines;
      End
      Else If (DlgKind = 2) And ((Mp1 And $FFFF) = idList) And (((Mp1 Shr 16) And $FFFF) = LN_ENTER) Then
        Dummy := WinPostMsg(H, WM_COMMAND, idEdit, 0)
      Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : SettingsOk;
            2 : DlgClose;
            3 : PeerOk;
            4 : ExpClose;
          Else
            DlgClose;
          End;
        idCancel : DlgCancel;
        idAdd :
          Begin
            DlgClose;
            OpenPeer(-1);
          End;
        idEdit :
          Begin
            K := SelPeer;
            If K >= 0 Then
            Begin
              DlgClose;
              OpenPeer(K);
            End;
          End;
        idOnOff :
          Begin
            K := SelPeer;
            If K >= 0 Then
            Begin
              Pc[K].Enabled := Not Pc[K].Enabled;
              PeersDirty := True;
              If Not PeersSave Then Err('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.PRS.');
              FillPeers;
              Dummy := WinSendMsg(WinWindowFromID(DlgCl, idList), LM_SELECTITEM, K, 1);
            End;
          End;
        idDel :
          Begin
            K := SelPeer;
            If K >= 0 Then
              If Ask('Supprimer le pair ' + Pc[K].Name + ' ? Sa configuration ne donnera plus acc'#138's.', 'Pairs',
                     MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              Begin
                For I := K To NPc - 2 Do Pc[I] := Pc[I + 1];
                Dec(NPc);
                PeersDirty := True;
                If Not PeersSave Then Err('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.PRS.');
                FillPeers;
              End;
          End;
        idExp :
          Begin
            K := SelPeer;
            If K >= 0 Then
              If Ask('Cr'#130'er une nouvelle configuration pour ' + Pc[K].Name + ' ? De nouvelles cl'#130's sont cr'#130#130'es ' +
                     'et l''ancienne configuration du client ne vaut plus.', 'Exporter', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              Begin
                DlgClose;
                OpenExport(K, True);
              End;
          End;
        idCopy : ExpCopy;
      End;
    WM_CLOSE : DlgCancel;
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
  S := DataDir + '\VPNSRV.LOG';
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Dummy := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z('C:\NOTEPAD.EXE'));
End;

Var
  HelpBuf : Array[0..1279] Of Byte;
  HelpLen : LongInt;

Procedure HelpAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < 1278 Then
    Begin
      HelpBuf[HelpLen] := Ord(S[K]);
      Inc(HelpLen);
    End;
  HelpBuf[HelpLen] := 0;
End;

Procedure Help;
Begin
  HelpLen := 0;
  HelpAdd('Le Serveur VPN relie des clients WireGuard (Windows, Linux, Android, iOS, macOS) '#133' OS2-Zero par un ');
  HelpAdd('tunnel chiffr'#130' sur le port UDP ' + IStr(CfgPort) + '.'#10#10);
  HelpAdd('1. Pairs -> Ajouter un pair : nom et adresse dans le tunnel ; sans cl'#130' publique, la configuration ');
  HelpAdd('du client (nom.conf) est cr'#130#130'e dans ' + DataDir + '.'#10);
  HelpAdd('2. Serveur -> D'#130'marrer (ou VPNSRV /START ; Options -> D'#130'marrer avec OS/2).'#10);
  HelpAdd('3. Sur le client : importer nom.conf, activer le tunnel.'#10);
  HelpAdd('4. Par le tunnel : ping ' + IpStr(CfgTunIp) + ', Serveur Web http://' + IpStr(CfgTunIp) + '/, ssh ' +
          IpStr(CfgTunIp) + ' ; avec le NAT, le r'#130'seau et Internet derri'#138're OS2-Zero.'#10#10);
  HelpAdd('Routeur ou QEMU : rediriger le port UDP vers OS2-Zero et indiquer l''adresse publique dans ');
  HelpAdd('Param'#138'tres -> Point d''acc'#138's. Ligne de commande : VPNSRV /? ; journal : VPNSRV.LOG.');
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@HelpBuf), Z2('Aide'), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
      { boite ou schemas ouverts : rien a rafraichir (PM redessinerait
        sans arret) }
      If (ArFrame = 0) And (DlgFr = 0) Then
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
          cmExport :
            If NPc = 0 Then OpenPeer(-1) Else OpenPeers;
          cmInfo : OpenInfo;
          cmStart :
            Begin
              SrvPort := CfgPort;
              If OptPort > 0 Then SrvPort := OptPort;
              StartServer;
            End;
          cmStop : StopServer;
          cmSettings : OpenSettings;
          cmPeers : OpenPeers;
          cmAddPeer : OpenPeer(-1);
          cmAuto :
            If Not SetAutoStart(Not AutoStartOn) Then Err('Impossible de modifier ' + CfgSysPath + '.');
          cmNat, cmP2P :
            Begin
              If (Mp1 And $FFFF) = cmNat Then CfgNat := Not CfgNat Else CfgP2P := Not CfgP2P;
              If Not CfgSave Then Err('Impossible d'''#130'crire ' + DataDir + '\VPNSRV.CFG.');
            End;
          cmLog : OpenLog;
          cmSelfTest :
            If SrvRun Then
              Dummy := Ask('Arr'#136'tez d''abord le serveur (les essais utilisent une cl'#130' de serveur fixe).', 'Essais',
                           MB_OK Or MB_ICONWARNING)
            Else OpenSelfTest;
          cmHelp : Help;
          cmArch : ArOpen('Architecture du Serveur VPN', MainFr, MainCl);
          cmAbout :
            Dummy := Ask('Serveur VPN d''OS2-Zero, version ' + AppVer + '.'#10 +
              'WireGuard : Noise_IKpsk2, Curve25519, ChaCha20-Poly1305, BLAKE2s ; pile IP et relais en espace ' +
              'utilisateur. '#144'crit en Pascal (OS2PC).', 'A propos', MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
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
Var Fcf, CX, CY, W, H : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('VpnSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VpnSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fcf := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; ArFrame := 0; AutoT := 0;
  BufInit(ExpTxt);
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fcf), Z('VpnSrvMain'),
                               Z2('Serveur VPN'), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmExport, '~Exporter la configuration du client...');
  MAdd(cmInfo, 'I~nformations de connexion...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Serveur');
  MAdd(cmStart, '~D'#130'marrer');
  MAdd(cmStop, '~Arr'#136'ter');
  MAdd(0, '');
  MAdd(cmSettings, '~Param'#138'tres...');
  MSubEnd;
  MSubBegin(302, '~Pairs');
  MAdd(cmPeers, '~G'#130'rer les pairs...');
  MAdd(cmAddPeer, '~Ajouter un pair...');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MAdd(cmNat, '~NAT (r'#130'seau derri'#138're le serveur)');
  MAdd(cmP2P, '~Pair '#133' pair');
  MAdd(0, '');
  MAdd(cmLog, 'Afficher le ~journal');
  MAdd(cmSelfTest, '~Essais de la cryptographie...');
  MSubEnd;
  MSubBegin(304, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur VPN');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(640, CX); H := MinI(460, CY - 40);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  If OptMin Then Fcf := SWP_SIZE Or SWP_MOVE
  Else Fcf := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], Fcf);
  If OptMin Then Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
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
  If T > 0 Then PSleep(8000);
End;

{ port UDP deja pris (un serveur VPN y ecoute) ? }
Function PortBusy(P : LongInt) : Boolean;
Var S : LongInt;
Begin
  PortBusy := False;
  If Not PNetInit Then Exit;
  S := PUdpOpen(P);
  If S < 0 Then PortBusy := True Else PSockClose(S);
End;

{ VPNSRV /START tape a une invite : lancer le serveur detache et rendre
  la main ; False : ce processus ouvre lui-meme la fenetre (RUN= de
  CONFIG.SYS avant le bureau, instance deja detachee) }
Function DetachStart : Boolean;
Var Args : Array[0..599] Of Byte; Res : Array[0..1] Of LongInt; Fail : Array[0..259] Of Byte;
    P, K, R, T0 : LongInt; Exe, Prm, A : String; Up : Boolean;
Begin
  DetachStart := False;
  If (Not OptStart) Or OptDetached Then Exit;
  If KSesCtl(10, 0, 0) < 0 Then Exit;
  DetachStart := True;
  OptExit := 0;
  If PortBusy(SrvPort) Then
  Begin
    WriteLn('Le port UDP ', SrvPort, ' est d'#130'j'#133' pris (Serveur VPN d'#130'j'#133' en marche ?).');
    OptExit := 1;
    Exit;
  End;
  Exe := ParamStr(0);
  If Exe = '' Then Exe := 'VPNSRV.EXE';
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
    WriteLn('VPNSRV : impossible de lancer le serveur en arri'#138're-plan (erreur ', R, ').');
    OptExit := 1;
    Exit;
  End;
  { attendre qu'il ecoute (cle creee au premier demarrage) }
  T0 := PTicks;
  Repeat
    PSleep(500);
    Up := PortBusy(SrvPort);
  Until Up Or (PTicks - T0 > 20000);
  If Up Then
    WriteLn('Serveur VPN d'#130'marr'#130' en arri'#138're-plan (PID ', Res[0], ', UDP ', SrvPort, ').')
  Else
  Begin
    WriteLn('Serveur VPN lanc'#130' (PID ', Res[0], ') ; il n'''#130'coute pas encore (VPNSRV.LOG).');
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
  { tape a une invite : serveur detache, l'invite revient }
  If DetachStart Then Halt(OptExit);
  { lance par CONFIG.SYS avant le bureau : attendre Presentation Manager }
  If OptStart Then WaitDesktop;
  RunWindow;
  {$ELSE}
  ServerLoop;
  If SrvMsg <> '' Then WriteLn('VPNSRV : ', SrvMsg);
  {$ENDIF}
END.
