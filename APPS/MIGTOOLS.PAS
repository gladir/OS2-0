{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MIGTOOLS - Outil de migration d'OS/2-0 : le systeme dans
                une image de disque (.IMG, .RAW, .VHD, .VDI, .VMDK,
                .QCOW2) ou dans le nuage (Amazon Web Services, Oracle
                Cloud Infrastructure, Alibaba Cloud).
}

Program MIGTOOLS;

{$R-,S-,I-}

{ Compilation : OS2PC MIGTOOLS.PAS   (produit MIGTOOLS.EXE)

  Dossier Systeme OS2-Zero du bureau, objet "Outil de migration". Fenetre de
  Presentation Manager aux menus deroulants d'OS/2 (Fichier, Migration,
  Options, Aide) et un assistant de sept etapes :

    1. Destination : un fichier d'image de disque (RAW/IMG, VHD fixe ou
       dynamique, VDI de VirtualBox, VMDK de VMware, QCOW2 de QEMU),
       Amazon Web Services (EC2), Oracle Cloud Infrastructure ou Alibaba
       Cloud (ECS) ;
    2. Taille du disque dur a creer (Mo ou Go) ;
    3. Contenu : a) tout le disque, secteur par secteur, sans exception ;
       b) le systeme et les composants de base (comme l'installation :
       noyau, pilotes, bibliotheques, bureau, utilitaires, reseau ; ni
       jeux, ni multimedia, ni documents) ; c) le Serveur Web seulement
       (systeme minimal, reseau, WEBSRV.EXE et C:\WWW, demarre par
       RUN=C:\WEBSRV.EXE /SERVICE, sans bureau) ;
    4. Bureau a distance (RDPSRV) : active par defaut pour AWS et OCI,
       compte et mot de passe (hachage NT seulement sur le disque) ;
    5. Serveur SSH (SSHSRV) : active par defaut pour AWS, compte et mot
       de passe (PBKDF2-HMAC-SHA-256 sale seulement sur le disque),
       RUN=C:\SSHSRV.EXE /START /MIN ;
    6. Nuage : identifiants (AWS : cle d'acces et cle secrete, jeton de
       session facultatif ; OCI : cle d'API - locataire, utilisateur,
       empreinte, cle privee RSA - ou utilisateur et jeton
       d'authentification) et informations de connexion (region,
       compartiment, seau, nom de l'image ; Alibaba Cloud : region,
       fichier .csv de l'AccessKey ou AccessKey ID et AccessKey Secret
       masque, seau OSS, nom de l'image, architecture, type d'instance
       facultatif, case "Creer le role AliyunECSImageImportDefaultRole") ;
       bouton Tester la connexion ;
    7. Fabrication de l'image et televersement, avec progression,
       journal et annulation.

  Images b) et c) : un disque neuf est construit secteur par secteur sans
  rien ecrire sur le disque d'OS/2-0 : secteur d'amorce principal (celui
  d'INSTALL), zone d'amorcage (OS20BOOT : OS2LDR, OS2KRNL, HPFS.IFS),
  partition HPFS (2 Go au plus) formatee comme le fait HPFS.IFS, avec
  ses repertoires (arbres B de dnodes) et ses fichiers (fnodes et
  extensions contigues) ; CONFIG.SYS adapte.

  Nuage :
    - AWS : API EBS direct (StartSnapshot, PutSnapshotBlock par blocs de
      512 Ko - les blocs vides ne sont pas envoyes -, CompleteSnapshot),
      puis EC2 RegisterImage (AMI amorcable : BIOS, HVM, x86_64,
      /dev/sda1) ; signature AWS Signature Version 4 (HMAC-SHA256) ; la
      cle secrete ne quitte jamais l'ordinateur ; aucun seau S3 ni role
      vmimport n'est necessaire ;
    - OCI : image QCOW2 envoyee dans Object Storage (envoi en plusieurs
      parties), puis CreateImage (mode emule : disque IDE et carte
      e1000 qu'OS/2-0 connait) ; requetes signees par la cle d'API
      (RSA-SHA256, draft-cavage-http-signatures) ; avec un jeton
      d'authentification, l'image est seulement deposee (API Swift) et
      s'importe depuis la console ;
    - Alibaba Cloud : image QCOW2 (creuse : seules les grappes non vides
      sont envoyees, sans fichier temporaire) envoyee dans un seau OSS
      par InitiateMultipartUpload, UploadPart (parties de 8 Mo,
      Content-MD5, ETag et CRC-64 x-oss-hash-crc64ecma verifies, quatre
      essais) et CompleteMultipartUpload (CRC-64 de l'objet verifie) ;
      seau cree s'il manque (PutBucket) ; role de service
      AliyunECSImageImportDefaultRole cree s'il manque (RAM CreateRole
      et AttachPolicyToRole) ; puis ECS ImportImage (Platform "Others
      Linux", BIOS, x86_64 ou i386, format QCOW2) suivi par
      DescribeImages et DescribeTasks ; instance facultative
      (RunInstances). Signatures ACS3-HMAC-SHA256 (API RPC d'ECS, RAM,
      STS, VPC) et OSS4-HMAC-SHA256 (OSS). ECS n'offre que des cartes
      virtio, sans pilote dans OS/2-0 : console VNC seulement ;
    - HTTPS : TLS 1.3 ou 1.2 ecrit ici, avec VERIFICATION des
      certificats du serveur (chaine jusqu'aux autorites racines
      d'Amazon, de DigiCert et de GlobalSign incluses, signatures RSA PKCS #1 et PSS,
      dates, nom du serveur) ; une autorite de plus (mandataire
      d'entreprise, essais) peut etre ajoutee par SET MIGTOOLS_CA=fichier.pem ;
      echange de cles X25519 ou P-256 (les deux offerts d'emblee),
      ou P-384 quand le serveur le demande par un HelloRetryRequest
      (RFC 8446 4.1.4 : message_hash, cookie, second ClientHello) ;
    - les cles secretes ne sont jamais enregistrees (seuls la region,
      le seau, etc. vont dans MIGTOOLS.INI) ; l'AccessKey Secret
      d'Alibaba Cloud n'est ni enregistre ni ecrit dans le journal.

  Parametres :
    MIGTOOLS /?                       aide ;
    MIGTOOLS /DEST:FILE|AWS|OCI|ALIBABA|ALIYUN|VIRT|USB /CONTENT:ALL|SYSTEM|WEB /SIZE:n[M|G]
             /FILE:chemin /FORMAT:RAW|VHD|VHDD|VDI|VMDK|QCOW2
             /REGION:r /NAME:nom ...  migration sans fenetre (journal sur
                                      la sortie) ; /YES : sans question ;
    MIGTOOLS /DEST:ALIBABA /REGION:r /BUCKET:seau /KEY:LTAI...
             [/ALIKEYS:fichier.csv] [/ARCH:X86_64|I386] [/NOROLE]
             [/INSTANCE:type /VSWITCH:vsw /SECGROUP:sg /DISKCAT:c]
                                      Alibaba Cloud ; secret : SET
                                      ALIBABA_CLOUD_ACCESS_KEY_SECRET
                                      (jeton STS facultatif :
                                      ALIBABA_CLOUD_SECURITY_TOKEN) ;
    MIGTOOLS /SELFTEST                verifie les algorithmes (SHA-256,
                                      HMAC, AES-GCM, X25519, RSA, MD5,
                                      SigV4, ACS3, OSS4, CRC-64) sur des
                                      vecteurs connus.

  Sous Free Pascal (Linux), le meme source donne l'outil pour les essais
  (sans fenetre ; disque source : SET MIG_DISK=image, fichiers du
  systeme : SET MIG_ROOT=dossier). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets, NetDb;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  Crlf = #13#10;
  SecPerMb = 2048;
  ChunkSec = 2048;            { lecture du disque source par 1 Mo }
  ChunkBytes = 1048576;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;

Var
  Dummy : LongInt;
  JobCancel : Boolean;          { annulation demandee (fenetre) }
  { interface PM : la tache tourne dans le fil de la fenetre et vide la
    file de messages de temps en temps (JobYield) ; les tampons des
    chaines temporaires d'OS2PC sont globaux : pas de second fil }
  YieldHab : LongInt;           { 0 : ligne de commande }
  YieldQuit : Boolean;          { WM_QUIT recu pendant la tache }
  YieldBusy : Boolean;
  YieldLast : LongInt;
  YieldMsg : Array[0..7] Of LongInt;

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
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function SockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockIoctl(S, C, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'ioctl';
Function SockSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function SockHostByName(N : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function SockInetAddr(N : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';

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

{ chaines ASCIIZ en memoire }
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


Function PeekB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekB := P^[0];
End;

Function PeekL(A : LongInt) : LongInt;
Var P : PLongs;
Begin
  P := Pointer(A);
  PeekL := P^[0];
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

{ pendant une tache lancee de la fenetre : traiter les messages de PM en
  attente (dessin, bouton Annuler...), au plus toutes les 40 ms }
Procedure JobYield;
Var T : LongInt;
Begin
  {$IFDEF OS2PC}
  If (YieldHab = 0) Or YieldBusy Then Exit;
  T := PTicks;
  If (T - YieldLast >= 0) And (T - YieldLast < 40) Then Exit;
  YieldLast := T;
  YieldBusy := True;
  While WinPeekMsg(YieldHab, LongInt(@YieldMsg), 0, 0, 0, 1) <> 0 Do
    If YieldMsg[1] = $002A Then
    Begin
      YieldQuit := True;
      JobCancel := True;
    End
    Else Dummy := WinDispatchMsg(YieldHab, LongInt(@YieldMsg));
  YieldBusy := False;
  {$ELSE}
  T := 0; T := T;
  {$ENDIF}
End;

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

{ --- fichiers (positions sur 32 bits : 2 Go par fichier au plus) --- }

Function PFix(Name : String) : String;
{$IFNDEF OS2PC}
Var K : LongInt;
{$ENDIF}
Begin
  {$IFNDEF OS2PC}
  For K := 1 To Length(Name) Do If Name[K] = '\' Then Name[K] := '/';
  {$ENDIF}
  PFix := Name;
End;

Function POpenRead(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  H := 0; A := 0;
  POpenRead := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;
{$ELSE}
Begin
  H := fpOpen(PFix(Name), O_RDONLY);
  POpenRead := H >= 0;
End;
{$ENDIF}

{ cree (ou vide) un fichier, ouvert en lecture et ecriture }
Function PCreate(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  H := 0; A := 0;
  PCreate := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) = 0;
End;
{$ELSE}
Begin
  H := fpOpen(PFix(Name), O_RDWR Or O_CREAT Or O_TRUNC, 420);
  PCreate := H >= 0;
End;
{$ENDIF}

Function POpenAppend(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A, P : LongInt;
Begin
  H := 0; A := 0;
  If DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then
  Begin
    POpenAppend := False;
    Exit;
  End;
  P := 0;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
  POpenAppend := True;
End;
{$ELSE}
Begin
  H := fpOpen(PFix(Name), O_WRONLY Or O_CREAT Or O_APPEND, 420);
  POpenAppend := H >= 0;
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

Function PSeek(H, Ofs : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  PSeek := DosSetFilePtr(H, Ofs, 0, LongInt(@A)) = 0;
End;
{$ELSE}
Begin
  PSeek := fpLSeek(H, Ofs, Seek_Set) = Ofs;
End;
{$ENDIF}

Function PFileSize(H : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A, Cur : LongInt;
Begin
  Cur := 0; A := 0;
  Dummy := DosSetFilePtr(H, 0, 1, LongInt(@Cur));
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@A));
  Dummy := DosSetFilePtr(H, Cur, 0, LongInt(@Cur));
  PFileSize := A;
End;
{$ELSE}
Var Cur, E : Int64;
Begin
  Cur := fpLSeek(H, 0, Seek_Cur);
  E := fpLSeek(H, 0, Seek_End);
  fpLSeek(H, Cur, Seek_Set);
  If E > $7FFFFFFF Then E := $7FFFFFFF;
  PFileSize := LongInt(E);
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
Var St : Stat;
Begin
  PIsDir := (fpStat(PFix(Name), St) = 0) And fpS_ISDIR(St.st_mode);
End;
{$ENDIF}

Function PExists(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  PExists := DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) = 0;
End;
{$ELSE}
Var St : Stat;
Begin
  PExists := fpStat(PFix(Name), St) = 0;
End;
{$ENDIF}

Procedure PMkDir(Name : String);
Begin
  {$IFDEF OS2PC}
  Dummy := DosCreateDir(Z(Name), 0);
  {$ELSE}
  fpMkDir(PFix(Name), 493);
  {$ENDIF}
End;

Function PDelete(Name : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  PDelete := DosDelete(Z(Name)) = 0;
  {$ELSE}
  PDelete := fpUnlink(PFix(Name)) = 0;
  {$ENDIF}
End;

{ espace libre (Mo) de l'unite du chemin Name (C:\..., D:\...) ; -1 si
  inconnu }
Function PFreeMb(Name : String) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..31] Of LongInt; D, Bps : LongInt;
Begin
  PFreeMb := -1;
  If (Length(Name) < 2) Or (Name[2] <> ':') Then Exit;
  D := Ord(UpCase(Name[1])) - 64;
  If DosQueryFSInfo(D, 1, LongInt(@B), 18) <> 0 Then Exit;
  { FSALLOCATE : id, secteurs par unite, unites, unites libres, octets par secteur (mot) }
  Bps := B[4] And $FFFF;
  If (Bps < 128) Or (B[1] <= 0) Or (B[3] < 0) Then Exit;
  If Bps * B[1] >= 1048576 Then PFreeMb := B[3] * ((Bps * B[1]) Div 1048576)
  Else PFreeMb := B[3] Div (1048576 Div (Bps * B[1]));
End;
{$ELSE}
Begin
  PFreeMb := 100000;
End;
{$ENDIF}

{ --- recherche de fichiers (DosFindFirst, FILEFINDBUF3) --- }

Type
  TFindRec = Record
    {$IFDEF OS2PC}
    H, N : LongInt;
    B : Array[0..299] Of Byte;
    {$ELSE}
    Sr : SearchRec;
    {$ENDIF}
    Name : String;
    Attr, Size, Time : LongInt;     { Time : heure Unix }
  End;

Function DosDateToUnix(Dt, Tm : LongInt) : LongInt; Forward;

Procedure FindFill(Var F : TFindRec);
{$IFDEF OS2PC}
Var K : LongInt;
Begin
  F.Name := '';
  For K := 0 To F.B[28] - 1 Do F.Name := F.Name + Chr(F.B[29 + K]);
  F.Attr := F.B[24] Or (F.B[25] Shl 8);
  F.Size := F.B[16] Or (F.B[17] Shl 8) Or (F.B[18] Shl 16) Or (F.B[19] Shl 24);
  F.Time := DosDateToUnix(F.B[12] Or (F.B[13] Shl 8), F.B[14] Or (F.B[15] Shl 8));
End;
{$ELSE}
Var Dt : DateTime;
Begin
  F.Name := F.Sr.Name;
  F.Attr := F.Sr.Attr;
  If F.Sr.Size > $7FFFFFFF Then F.Size := $7FFFFFFF Else F.Size := F.Sr.Size;
  UnpackTime(F.Sr.Time, Dt);
  F.Time := DosDateToUnix(((Dt.Year - 1980) Shl 9) Or (Dt.Month Shl 5) Or Dt.Day,
                          (Dt.Hour Shl 11) Or (Dt.Min Shl 5) Or (Dt.Sec Div 2));
End;
{$ENDIF}

{ Spec : dossier\*  ; rend Faux s'il n'y a rien }
Function PFindFirst(Spec : String; Var F : TFindRec) : Boolean;
Begin
  {$IFDEF OS2PC}
  F.H := -1; F.N := 1;
  PFindFirst := (DosFindFirst(Z(Spec), LongInt(@F.H), $37, LongInt(@F.B), 300, LongInt(@F.N), 1) = 0) And (F.N > 0);
  {$ELSE}
  FindFirst(PFix(Spec), $37, F.Sr);
  PFindFirst := DosError = 0;
  {$ENDIF}
  FindFill(F);
End;

Function PFindNext(Var F : TFindRec) : Boolean;
Begin
  {$IFDEF OS2PC}
  F.N := 1;
  PFindNext := (DosFindNext(F.H, LongInt(@F.B), 300, LongInt(@F.N)) = 0) And (F.N > 0);
  {$ELSE}
  FindNext(F.Sr);
  PFindNext := DosError = 0;
  {$ENDIF}
  FindFill(F);
End;

Procedure PFindClose(Var F : TFindRec);
Begin
  {$IFDEF OS2PC}
  If F.H <> -1 Then Dummy := DosFindClose(F.H);
  F.H := -1;
  {$ELSE}
  FindClose(F.Sr);
  {$ENDIF}
End;

{ --- disques durs (KrnDiskCtl ; Linux : SET MIG_DISK=image) --- }

{$IFNDEF OS2PC}
Var
  LinDisk, LinUsb : LongInt;
{$ENDIF}

Const
  { KrnDiskCtl 1 : base du disque ; IDE : port, AHCI : 10000h + port, disque
    du BIOS (INT 13h : cle USB) : 20000h + unite du BIOS (80h...) }
  BiosDiskTag = $20000;

{ Linux (essais) : SET MIG_DISK=image (disque 0, celui d'OS/2-0) et
  SET MIG_USB=image (disque 1, une cle USB vue par le BIOS en 81h) }
Function PDiskCount : LongInt;
Begin
  {$IFDEF OS2PC}
  PDiskCount := KDisk(0, 0, 0);
  {$ELSE}
  If PEnv('MIG_USB') <> '' Then PDiskCount := 2
  Else If PEnv('MIG_DISK') <> '' Then PDiskCount := 1 Else PDiskCount := 0;
  {$ENDIF}
End;

{ nombre de secteurs du disque D (0 : absent) et modele }
Function PDiskInfo(D : LongInt; Var Model : String) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; K : LongInt;
Begin
  PDiskInfo := 0; Model := '';
  If KDisk(1, D, LongInt(@B)) <> 1 Then Exit;
  K := 12;
  While (K < 53) And (B[K] <> 0) Do
  Begin
    Model := Model + Chr(B[K]);
    Inc(K);
  End;
  PDiskInfo := B[0] Or (B[1] Shl 8) Or (B[2] Shl 16) Or (B[3] Shl 24);
End;
{$ELSE}
Var H, N : LongInt; E : String;
Begin
  If D = 1 Then E := 'MIG_USB' Else E := 'MIG_DISK';
  PDiskInfo := 0; Model := 'Image ' + PEnv(E);
  If D = 1 Then Model := 'Disque du BIOS 81h (image ' + PEnv(E) + ')';
  If Not POpenRead(PEnv(E), H) Then Exit;
  N := PFileSize(H);
  PClose(H);
  PDiskInfo := N Div 512;
End;
{$ENDIF}

{ lire N secteurs (N <= 2048) du disque D a partir de Lba }
Function PDiskRead(D, Lba, N : LongInt; P : PBytes) : Boolean;
{$IFDEF OS2PC}
Var R : Array[0..2] Of LongInt;
Begin
  R[0] := Lba; R[1] := N; R[2] := LongInt(P);
  PDiskRead := KDisk(2, D, LongInt(@R)) = 0;
End;
{$ELSE}
Var Got, H : LongInt;
Begin
  PDiskRead := False;
  If D = 1 Then
  Begin
    If LinUsb <= 0 Then LinUsb := fpOpen(PFix(PEnv('MIG_USB')), O_RDWR);
    H := LinUsb;
  End
  Else
  Begin
    If LinDisk <= 0 Then
      If Not POpenRead(PEnv('MIG_DISK'), LinDisk) Then Exit;
    H := LinDisk;
  End;
  If H <= 0 Then Exit;
  If fpLSeek(H, Int64(Lba) * 512, Seek_Set) < 0 Then Exit;
  Got := fpRead(H, P^, N * 512);
  If (Got >= 0) And (Got < N * 512) Then FillChar(P^[Got], N * 512 - Got, 0);
  PDiskRead := Got >= 0;
End;
{$ENDIF}

{ ecrire N secteurs sur le disque D a partir de Lba }
Function PDiskWrite(D, Lba, N : LongInt; P : PBytes) : Boolean;
{$IFDEF OS2PC}
Var R : Array[0..2] Of LongInt;
Begin
  R[0] := Lba; R[1] := N; R[2] := LongInt(P);
  PDiskWrite := KDisk(3, D, LongInt(@R)) = 0;
End;
{$ELSE}
Begin
  PDiskWrite := False;
  If D <> 1 Then Exit;
  If LinUsb <= 0 Then LinUsb := fpOpen(PFix(PEnv('MIG_USB')), O_RDWR);
  If LinUsb <= 0 Then Exit;
  If fpLSeek(LinUsb, Int64(Lba) * 512, Seek_Set) < 0 Then Exit;
  PDiskWrite := fpWrite(LinUsb, P^, N * 512) = N * 512;
End;
{$ENDIF}

{ base du disque D (KrnDiskCtl 1) : BiosDiskTag et plus pour un disque du
  BIOS (cle USB) }
Function PDiskBase(D : LongInt) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  PDiskBase := 0;
  If KDisk(1, D, LongInt(@B)) <> 1 Then Exit;
  PDiskBase := B[4] Or (B[5] Shl 8) Or (B[6] Shl 16) Or (B[7] Shl 24);
End;
{$ELSE}
Begin
  If D = 1 Then PDiskBase := BiosDiskTag + $81 Else PDiskBase := $1F0;
End;
{$ENDIF}

{ lettre (2 = C:) de la partition du disque D qui commence a Start ; -1 }
Function PPartLetter(D, Start : LongInt) : LongInt;
Begin
  {$IFDEF OS2PC}
  PPartLetter := KDisk(4, D, Start);
  {$ELSE}
  If (D = 0) And (Start > 0) Then PPartLetter := 2 Else PPartLetter := -1;
  {$ENDIF}
End;

{ OS/2-0 a-t-il demarre d'un disque dur ? }
Function PBootFromDisk : Boolean;
{$IFDEF OS2PC}
Var P : LongInt;
Begin
  P := 0;
  PBootFromDisk := KDisk(10, 0, LongInt(@P)) = 1;
End;
{$ELSE}
Begin
  PBootFromDisk := PEnv('MIG_DISK') <> '';
End;
{$ENDIF}

Procedure PFlushDisks;
Begin
  {$IFDEF OS2PC}
  Dummy := KDisk(8, 0, 0);
  {$ENDIF}
End;

{ --- sockets (client) --- }

Var
  NetReady : Boolean;

Function PNetInit : Boolean;
Begin
  If Not NetReady Then
  Begin
    {$IFDEF OS2PC}
    { le code rendu varie selon la pile (deja initialisee...) : les erreurs
      se voient a la connexion }
    Dummy := SockInit;
    NetReady := True;
    {$ELSE}
    NetReady := True;
    {$ENDIF}
  End;
  PNetInit := NetReady;
End;

{ adresse IPv4 (ordre de l'hote) d'un nom ; 0 : introuvable }
Function PResolve(Host : String) : LongInt;
{$IFDEF OS2PC}
Var Ip, H, L : LongInt;
Begin
  PResolve := 0;
  If Not PNetInit Then Exit;
  Ip := SockInetAddr(Z(Host));
  If (Ip = -1) Or (Ip = 0) Then
  Begin
    H := SockHostByName(Z(Host));
    If H = 0 Then Exit;
    L := PeekL(PeekL(H + 16));
    If L = 0 Then Exit;
    Ip := PeekL(L);
  End;
  { reseau -> hote }
  PResolve := ((Ip And 255) Shl 24) Or (((Ip Shr 8) And 255) Shl 16) Or (((Ip Shr 16) And 255) Shl 8) Or
              ((Ip Shr 24) And 255);
End;
{$ELSE}
Var E : THostEntry; A : in_addr;
Begin
  PResolve := 0;
  A := StrToHostAddr(Host);
  If A.s_addr <> 0 Then
  Begin
    PResolve := LongInt(A.s_addr);
    Exit;
  End;
  If ResolveHostByName(Host, E) Then PResolve := LongInt(E.Addr.s_addr);
End;
{$ENDIF}

{ connexion TCP (bloquante) puis socket non bloquante ; -1 : echec }
Function PConnect(Ip, Port : LongInt) : LongInt;
Var S, One : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K : LongInt;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  PConnect := -1;
  If Not PNetInit Then Exit;
  {$IFDEF OS2PC}
  S := SockSocket(2, 1, 6);
  If S < 0 Then Exit;
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := (Ip Shr 24) And 255; A[5] := (Ip Shr 16) And 255; A[6] := (Ip Shr 8) And 255; A[7] := Ip And 255;
  If SockConnect(S, LongInt(@A), 16) <> 0 Then
  Begin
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
    fpClose(S);
    Exit;
  End;
  fpFcntl(S, F_SETFL, fpFcntl(S, F_GETFL) Or O_NONBLOCK);
  One := 1;
  fpSetSockOpt(S, 6, 1, @One, 4);
  {$ENDIF}
  PConnect := S;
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

{ attendre qu'une socket soit lisible (Wr : inscriptible) }
Function PWait(S : LongInt; Wr : Boolean; Ms : LongInt) : Boolean;
Var M : Array[0..31] Of LongInt; K : LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt; T0, Sl : LongInt;
{$ELSE}
    Tv : TTimeVal;
{$ENDIF}
Begin
  PWait := False;
  If (S < 0) Or (S >= 1024) Then Exit;
  {$IFDEF OS2PC}
  { fenetre : attente par tranches de 50 ms, messages traites entre deux }
  T0 := PTicks;
  Repeat
    JobYield;
    For K := 0 To 31 Do M[K] := 0;
    M[S Shr 5] := 1 Shl (S And 31);
    Sl := Ms - (PTicks - T0);
    If Sl < 0 Then Sl := 0;
    If (YieldHab <> 0) And (Sl > 50) Then Sl := 50;
    Tv[0] := Sl Div 1000; Tv[1] := (Sl Mod 1000) * 1000;
    If Wr Then K := SockSelect(S + 1, 0, LongInt(@M), 0, LongInt(@Tv))
    Else K := SockSelect(S + 1, LongInt(@M), 0, 0, LongInt(@Tv));
  Until (K <> 0) Or (PTicks - T0 >= Ms);
  {$ELSE}
  For K := 0 To 31 Do M[K] := 0;
  M[S Shr 5] := 1 Shl (S And 31);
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

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoStr := S;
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

Function HexB(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  HexB := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexB(V Shr 24) + HexB(V Shr 16) + HexB(V Shr 8) + HexB(V);
End;

{ octets en hexadecimal minuscule (SigV4, empreintes) }
Function HexLo(P : PBytes; N : LongInt) : String;
Const Hx : String[16] = '0123456789abcdef';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do S := S + Hx[(P^[K] Shr 4) + 1] + Hx[(P^[K] And 15) + 1];
  HexLo := S;
End;

{ taille lisible : 1 536 Mo -> "1,5 Go" }
Function SizeStr(Mb : LongInt) : String;
Begin
  If Mb >= 1024 Then
  Begin
    If (Mb Mod 1024) = 0 Then SizeStr := IStr(Mb Div 1024) + ' Go'
    Else SizeStr := IStr(Mb Div 1024) + ',' + IStr(((Mb Mod 1024) * 10) Div 1024) + ' Go';
  End
  Else SizeStr := IStr(Mb) + ' Mo';
End;

{ --- acces aux octets --- }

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

Function G24B(P : PBytes; O : LongInt) : LongInt;
Begin
  G24B := (P^[O] Shl 16) Or (P^[O + 1] Shl 8) Or P^[O + 2];
End;

Function G32B(P : PBytes; O : LongInt) : LongInt;
Begin
  G32B := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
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

Procedure S24B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 16) And 255; P^[O + 1] := (V Shr 8) And 255; P^[O + 2] := V And 255;
End;

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 24) And 255; P^[O + 1] := (V Shr 16) And 255;
  P^[O + 2] := (V Shr 8) And 255; P^[O + 3] := V And 255;
End;

{ entier de 64 bits (Hi:Lo) gros-boutiste / petit-boutiste }
Procedure S64B(P : PBytes; O, Hi, Lo : LongInt);
Begin
  S32B(P, O, Hi); S32B(P, O + 4, Lo);
End;

Procedure S64(P : PBytes; O, Hi, Lo : LongInt);
Begin
  S32(P, O, Lo); S32(P, O + 4, Hi);
End;

{ nombre de secteurs -> octets sur 64 bits (Hi, Lo) }
Procedure SecToBytes(Sec : LongInt; Var Hi, Lo : LongInt);
Begin
  Hi := (Sec Shr 23) And $1FF;
  Lo := Sec Shl 9;
End;

Procedure Zero(P : PBytes; N : LongInt);
Begin
  If N > 0 Then FillChar(P^[0], N, 0);
End;

Function IsZero(P : PBytes; N : LongInt) : Boolean;
Var K : LongInt; L : PLongs;
Begin
  IsZero := False;
  L := PLongs(P);
  For K := 0 To (N Div 4) - 1 Do
    If L^[K] <> 0 Then Exit;
  For K := (N Div 4) * 4 To N - 1 Do
    If P^[K] <> 0 Then Exit;
  IsZero := True;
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

Function DaysFrom(Y, Mo, D : LongInt) : LongInt;
Var A, Yy, M2 : LongInt;
Begin
  A := (14 - Mo) Div 12;
  Yy := Y + 4800 - A;
  M2 := Mo + 12 * A - 3;
  DaysFrom := D + (153 * M2 + 2) Div 5 + 365 * Yy + Yy Div 4 - Yy Div 100 + Yy Div 400 - 32045 - 2440588;
End;

Function UnixTime(Y, Mo, D, H, Mi, S : LongInt) : LongInt;
Begin
  UnixTime := DaysFrom(Y, Mo, D) * 86400 + H * 3600 + Mi * 60 + S;
End;

Function DosDateToUnix(Dt, Tm : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  Y := 1980 + ((Dt Shr 9) And 127);
  M := (Dt Shr 5) And 15;
  D := Dt And 31;
  If (M < 1) Or (M > 12) Then M := 1;
  If D < 1 Then D := 1;
  DosDateToUnix := UnixTime(Y, M, D, (Tm Shr 11) And 31, (Tm Shr 5) And 63, (Tm And 31) * 2);
End;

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

{ heure locale de l'ordinateur (secondes Unix) }
Function NowLocal : LongInt;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S, Wd);
  NowLocal := UnixTime(Y, Mo, D, H, Mi, S);
End;

Var
  { ecart entre l'heure UTC et l'heure locale (secondes) : appris de
    l'en-tete Date des serveurs ; sinon SET TZ ou 0 }
  UtcSkew : LongInt;
  UtcKnown : Boolean;

{ fuseau d'OS/2 : SET TZ=EST5EDT, CET-1CEST... (heures a ajouter a
  l'heure locale pour obtenir l'UTC) ; l'heure d'ete n'est pas devinee }
Procedure TzInit;
Var S : String; K, Sg, V : LongInt;
Begin
  UtcSkew := 0;
  S := UpStr(PEnv('TZ'));
  K := 1;
  While (K <= Length(S)) And (S[K] >= 'A') And (S[K] <= 'Z') Do Inc(K);
  If K > Length(S) Then Exit;
  Sg := 1;
  If S[K] = '-' Then
  Begin
    Sg := -1; Inc(K);
  End
  Else If S[K] = '+' Then Inc(K);
  V := 0;
  While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
  Begin
    V := V * 10 + Ord(S[K]) - 48; Inc(K);
  End;
  If V <= 14 Then UtcSkew := Sg * V * 3600;
End;

Function NowUtc : LongInt;
Begin
  NowUtc := NowLocal + UtcSkew;
End;

Function NowStr : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S, Wd);
  NowStr := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

{ AAAAMMJJTHHMMSSZ (SigV4) }
Function AmzDate(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  AmzDate := IStr(Y) + Pad2(Mo) + Pad2(D) + 'T' + Pad2(H) + Pad2(Mi) + Pad2(S) + 'Z';
End;

{ Sun, 06 Nov 1994 08:49:37 GMT (RFC 7231) }
Function HttpDate(T : LongInt) : String;
Const
  Dn : Array[0..6] Of String[3] = ('Thu', 'Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed');
  Mn : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
    'Nov', 'Dec');
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  HttpDate := Dn[(T Div 86400) Mod 7] + ', ' + Pad2(D) + ' ' + Mn[Mo] + ' ' + IStr(Y) + ' ' + Pad2(H) + ':' +
              Pad2(Mi) + ':' + Pad2(S) + ' GMT';
End;

{ lire une date HTTP (RFC 7231) ; 0 si illisible }
Function ParseHttpDate(S : String) : LongInt;
Const Mn : String[36] = 'JANFEBMARAPRMAYJUNJULAUGSEPOCTNOVDEC';
Var K, D, Mo, Y, H, Mi, Se : LongInt; P : String;
Begin
  ParseHttpDate := 0;
  K := Pos(',', S);
  If K = 0 Then Exit;
  S := Trim(Copy(S, K + 1, 255));
  { 06 Nov 1994 08:49:37 GMT }
  If Length(S) < 20 Then Exit;
  D := SVal(Copy(S, 1, 2), -1);
  P := UpStr(Copy(S, 4, 3));
  Mo := (Pos(P, Mn) + 2) Div 3;
  Y := SVal(Copy(S, 8, 4), -1);
  H := SVal(Copy(S, 13, 2), -1); Mi := SVal(Copy(S, 16, 2), -1); Se := SVal(Copy(S, 19, 2), -1);
  If (D < 1) Or (Mo < 1) Or (Y < 2000) Or (H < 0) Or (Mi < 0) Or (Se < 0) Then Exit;
  ParseHttpDate := UnixTime(Y, Mo, D, H, Mi, Se);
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
  If (Need < 0) Or (B.Len + Need > 33554432) Then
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

{ chaine Pascal a partir d'une partie du tampon (255 caracteres au plus) }
Function BufStr(Var B : TBuf; O, N : LongInt) : String;
Var S : String;
Begin
  If O < 0 Then O := 0;
  If O + N > B.Len Then N := B.Len - O;
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  S[0] := Chr(N);
  If N > 0 Then Move(B.P^[O], S[1], N);
  { OS2PC : les chaines sont aussi terminees par un octet nul }
  If N < 255 Then S[N + 1] := #0;
  BufStr := S;
End;

{ --- base64 --- }
Const
  B64 : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Procedure B64Enc(P : PBytes; N : LongInt; Var B : TBuf);
Var K, V : LongInt;
Begin
  K := 0;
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
  End;
End;

Function B64Str(P : PBytes; N : LongInt) : String;
Var B : TBuf;
Begin
  BufInit(B);
  B64Enc(P, N, B);
  B64Str := BufStr(B, 0, B.Len);
  BufFree(B);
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
  If Not PCreate(Name, H) Then Exit;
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
{ Cryptographie : SHA-256, HMAC, HKDF, AES-128-GCM, X25519, P-256,      }
{ P-384 et ECDSA, certificats X.509 (repris du Serveur Web d'OS/2-0)    }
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
{ P-256 et P-384 : nombres en chiffres de 15 bits (produits sur 30     }
{ bits : pas de debordement des entiers de 32 bits), multiplication de   }
{ Montgomery generale (modules p et n). Un module utilise N chiffres :   }
{ 18 (270 bits) pour P-256, comme avant, et 26 (390 bits) pour P-384     }
{ (2026 : ECDHE secp384r1 apres un HelloRetryRequest) ; les chiffres     }
{ au-dela de N restent nuls.                                            }
{ ==================================================================== }

Const
  ENL = 26;
  LM = $7FFF;

Type
  TBig = Array[0..ENL - 1] Of LongInt;
  TMod = Record
    M, R2, One : TBig;
    MInv, N : LongInt;   { N : chiffres utilises (18 ou 26) }
  End;
  TPt = Record
    X, Y, Z : TBig;     { jacobiennes, domaine de Montgomery ; Z = 0 : infini }
  End;

Var
  ModP, ModN : TMod;    { courbe courante (EccInit : P-256, Ecc384Init : P-384) }
  GxM, GyM : TBig;      { point de base (Montgomery) }
  EcBM : TBig;            { coefficient b (Montgomery) }
  EccReady, Ecc384Ready : Boolean;
  EccLen : LongInt;     { octets d'une coordonnee : 32 ou 48 (0 : aucune courbe) }
  { parametres gardes des deux courbes (recopies dans la courbe courante) }
  C2P, C2N, C3P, C3N : TMod;
  C2Gx, C2Gy, C2B, C3Gx, C3Gy, C3B : TBig;

Procedure BigZero(Var A : TBig);
Var I : LongInt;
Begin
  For I := 0 To ENL - 1 Do A[I] := 0;
End;

Function BigIsZero(Var A : TBig) : Boolean;
Var I, V : LongInt;
Begin
  V := 0;
  For I := 0 To ENL - 1 Do V := V Or A[I];
  BigIsZero := V = 0;
End;

{ -1, 0, 1 }
Function BigCmp(Var A, B : TBig) : LongInt;
Var I : LongInt;
Begin
  BigCmp := 0;
  For I := ENL - 1 DownTo 0 Do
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
  For I := 0 To ENL - 1 Do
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

{ L octets gros-boutistes (L <= 48) -> nombre }
Procedure BigFromBytesN(Var A : TBig; P : PBytes; L : LongInt);
Var I, B : LongInt;
Begin
  BigZero(A);
  For I := 0 To L * 8 - 1 Do
  Begin
    B := (P^[L - 1 - (I Div 8)] Shr (I And 7)) And 1;
    If B <> 0 Then A[I Div 15] := A[I Div 15] Or (1 Shl (I Mod 15));
  End;
End;

Procedure BigToBytesN(Var A : TBig; P : PBytes; L : LongInt);
Var I : LongInt;
Begin
  For I := 0 To L - 1 Do P^[I] := 0;
  For I := 0 To L * 8 - 1 Do
    If ((A[I Div 15] Shr (I Mod 15)) And 1) <> 0 Then
      P^[L - 1 - (I Div 8)] := P^[L - 1 - (I Div 8)] Or (1 Shl (I And 7));
End;

{ 32 octets gros-boutistes -> nombre }
Procedure BigFromBytes(Var A : TBig; P : PBytes);
Begin
  BigFromBytesN(A, P, 32);
End;

Procedure BigToBytes(Var A : TBig; P : PBytes);
Begin
  BigToBytesN(A, P, 32);
End;

Procedure ModAdd(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var I, C, V : LongInt;
Begin
  C := 0;
  For I := 0 To Md.N - 1 Do
  Begin
    V := A[I] + B[I] + C;
    R[I] := V And LM;
    C := V Shr 15;
  End;
  For I := Md.N To ENL - 1 Do R[I] := 0;
  If BigCmp(R, Md.M) >= 0 Then BigSubIn(R, Md.M);
End;

Procedure ModSub(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var I, C, V : LongInt; Neg : Boolean;
Begin
  C := 0;
  For I := 0 To Md.N - 1 Do
  Begin
    V := A[I] - B[I] - C;
    If V < 0 Then
    Begin
      V := V + 32768; C := 1;
    End
    Else C := 0;
    R[I] := V;
  End;
  For I := Md.N To ENL - 1 Do R[I] := 0;
  Neg := C <> 0;
  If Neg Then
  Begin
    { A - B + M : la retenue qui sort du chiffre N - 1 se perd (modulo
      2^(15 N)), le resultat est exact }
    C := 0;
    For I := 0 To Md.N - 1 Do
    Begin
      V := R[I] + Md.M[I] + C;
      R[I] := V And LM;
      C := V Shr 15;
    End;
  End;
End;

{ R := A * B / 2^(15 N) mod M }
Procedure EcMontMul(Var R : TBig; Var A, B : TBig; Var Md : TMod);
Var T : Array[0..ENL + 1] Of LongInt; I, J, S, C, M, K : LongInt; Ok : Boolean; Q : TBig;
Begin
  K := Md.N;
  For I := 0 To K + 1 Do T[I] := 0;
  For I := 0 To K - 1 Do
  Begin
    C := 0;
    For J := 0 To K - 1 Do
    Begin
      S := T[J] + A[I] * B[J] + C;
      T[J] := S And LM;
      C := S Shr 15;
    End;
    S := T[K] + C;
    T[K] := S And LM;
    T[K + 1] := S Shr 15;
    M := (T[0] * Md.MInv) And LM;
    S := T[0] + M * Md.M[0];
    C := S Shr 15;
    For J := 1 To K - 1 Do
    Begin
      S := T[J] + M * Md.M[J] + C;
      T[J - 1] := S And LM;
      C := S Shr 15;
    End;
    S := T[K] + C;
    T[K - 1] := S And LM;
    C := S Shr 15;
    T[K] := T[K + 1] + C;
  End;
  BigZero(Q);
  For I := 0 To K - 1 Do Q[I] := T[I];
  { T < 2 M : une soustraction au plus (chiffre K garde s'il y a la
    place, sinon la retenue perdue est celle de 2^(15 N)) }
  Ok := T[K] <> 0;
  If K < ENL Then Q[K] := T[K];
  If Ok Or (BigCmp(Q, Md.M) >= 0) Then BigSubIn(Q, Md.M);
  R := Q;
End;

{ module de L octets (gros-boutiste) : N chiffres, -M^-1 mod 2^15,
  R mod M, R^2 mod M (R = 2^(15 N)) }
Procedure ModSetupN(Var Md : TMod; P : PBytes; L : LongInt);
Var I, Inv : LongInt; T : TBig;
Begin
  BigFromBytesN(Md.M, P, L);
  Md.N := (L * 8 + 14) Div 15;
  Inv := Md.M[0];
  For I := 1 To 5 Do Inv := (Inv * (2 - ((Md.M[0] * Inv) And LM))) And LM;
  Md.MInv := (32768 - Inv) And LM;
  { 1 * 2^540 mod M par doublements }
  BigZero(T);
  T[0] := 1;
  For I := 1 To 30 * Md.N Do
  Begin
    ModAdd(T, T, T, Md);
    If I = 15 * Md.N Then Md.One := T;
  End;
  Md.R2 := T;
End;

Procedure ToMont(Var R : TBig; Var A : TBig; Var Md : TMod);
Begin
  EcMontMul(R, A, Md.R2, Md);
End;

Procedure FromMont(Var R : TBig; Var A : TBig; Var Md : TMod);
Var One : TBig;
Begin
  BigZero(One);
  One[0] := 1;
  EcMontMul(R, A, One, Md);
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
  For I := 15 * Md.N - 1 DownTo 0 Do
  Begin
    EcMontMul(Acc, Acc, Acc, Md);
    If ((E[I Div 15] Shr (I Mod 15)) And 1) <> 0 Then EcMontMul(Acc, Acc, A, Md);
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

  P384P : Array[0..47] Of Byte = ($FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FE,
    $FF, $FF, $FF, $FF, $00, $00, $00, $00, $00, $00, $00, $00, $FF, $FF, $FF, $FF);
  P384N : Array[0..47] Of Byte = ($FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $C7, $63, $4D, $81, $F4, $37, $2D, $DF,
    $58, $1A, $0D, $B2, $48, $B0, $A7, $7A, $EC, $EC, $19, $6A, $CC, $C5, $29, $73);
  P384B : Array[0..47] Of Byte = ($B3, $31, $2F, $A7, $E2, $3E, $E7, $E4, $98, $8E, $05, $6B, $E3, $F8, $2D, $19,
    $18, $1D, $9C, $6E, $FE, $81, $41, $12, $03, $14, $08, $8F, $50, $13, $87, $5A,
    $C6, $56, $39, $8D, $8A, $2E, $D1, $9D, $2A, $85, $C8, $ED, $D3, $EC, $2A, $EF);
  P384Gx : Array[0..47] Of Byte = ($AA, $87, $CA, $22, $BE, $8B, $05, $37, $8E, $B1, $C7, $1E, $F3, $20, $AD, $74,
    $6E, $1D, $3B, $62, $8B, $A7, $9B, $98, $59, $F7, $41, $E0, $82, $54, $2A, $38,
    $55, $02, $F2, $5D, $BF, $55, $29, $6C, $3A, $54, $5E, $38, $72, $76, $0A, $B7);
  P384Gy : Array[0..47] Of Byte = ($36, $17, $DE, $4A, $96, $26, $2C, $6F, $5D, $9E, $98, $BF, $92, $92, $DC, $29,
    $F8, $F4, $1D, $BD, $28, $9A, $14, $7C, $E9, $DA, $31, $13, $B5, $F0, $B8, $C0,
    $0A, $60, $B1, $CE, $1D, $7E, $81, $9D, $7A, $43, $1D, $7C, $90, $EA, $0E, $5F);

{ courbe courante := P-256 ; les parametres sont calcules une fois puis
  recopies a chaque appel (le client peut avoir pris P-384 entre-temps) }
Procedure EccInit;
Var T : TBig; B : Array[0..31] Of Byte; I : LongInt;
Begin
  If Not EccReady Then
  Begin
    For I := 0 To 31 Do B[I] := P256P[I];
    ModSetupN(C2P, @B, 32);
    For I := 0 To 31 Do B[I] := P256N[I];
    ModSetupN(C2N, @B, 32);
    For I := 0 To 31 Do B[I] := P256Gx[I];
    BigFromBytesN(T, @B, 32); ToMont(C2Gx, T, C2P);
    For I := 0 To 31 Do B[I] := P256Gy[I];
    BigFromBytesN(T, @B, 32); ToMont(C2Gy, T, C2P);
    For I := 0 To 31 Do B[I] := P256B[I];
    BigFromBytesN(T, @B, 32); ToMont(C2B, T, C2P);
    EccReady := True;
  End;
  ModP := C2P; ModN := C2N; GxM := C2Gx; GyM := C2Gy; EcBM := C2B;
  EccLen := 32;
End;

{ courbe courante := P-384 (2026 : ECDHE secp384r1 du client TLS) }
Procedure Ecc384Init;
Var T : TBig; B : Array[0..47] Of Byte; I : LongInt;
Begin
  If Not Ecc384Ready Then
  Begin
    For I := 0 To 47 Do B[I] := P384P[I];
    ModSetupN(C3P, @B, 48);
    For I := 0 To 47 Do B[I] := P384N[I];
    ModSetupN(C3N, @B, 48);
    For I := 0 To 47 Do B[I] := P384Gx[I];
    BigFromBytesN(T, @B, 48); ToMont(C3Gx, T, C3P);
    For I := 0 To 47 Do B[I] := P384Gy[I];
    BigFromBytesN(T, @B, 48); ToMont(C3Gy, T, C3P);
    For I := 0 To 47 Do B[I] := P384B[I];
    BigFromBytesN(T, @B, 48); ToMont(C3B, T, C3P);
    Ecc384Ready := True;
  End;
  ModP := C3P; ModN := C3N; GxM := C3Gx; GyM := C3Gy; EcBM := C3B;
  EccLen := 48;
End;

{ courbe d'un groupe TLS (0017h secp256r1, 0018h secp384r1) ; faux sinon }
Function EcSelect(Grp : LongInt) : Boolean;
Begin
  EcSelect := True;
  If Grp = $0017 Then EccInit
  Else If Grp = $0018 Then Ecc384Init
  Else EcSelect := False;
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
  EcMontMul(Delta, P.Z, P.Z, ModP);
  EcMontMul(Gamma, P.Y, P.Y, ModP);
  EcMontMul(Beta, P.X, Gamma, ModP);
  ModSub(T1, P.X, Delta, ModP);
  ModAdd(T2, P.X, Delta, ModP);
  EcMontMul(T3, T1, T2, ModP);
  ModAdd(Alpha, T3, T3, ModP);
  ModAdd(Alpha, Alpha, T3, ModP);
  { Z3 = (Y+Z)^2 - gamma - delta }
  ModAdd(T1, P.Y, P.Z, ModP);
  EcMontMul(T2, T1, T1, ModP);
  ModSub(T2, T2, Gamma, ModP);
  ModSub(R.Z, T2, Delta, ModP);
  { X3 = alpha^2 - 8 beta }
  ModAdd(Beta, Beta, Beta, ModP);
  ModAdd(Beta, Beta, Beta, ModP);         { 4 beta }
  EcMontMul(T1, Alpha, Alpha, ModP);
  ModAdd(T2, Beta, Beta, ModP);
  ModSub(R.X, T1, T2, ModP);
  { Y3 = alpha (4 beta - X3) - 8 gamma^2 }
  ModSub(T1, Beta, R.X, ModP);
  EcMontMul(T2, Alpha, T1, ModP);
  EcMontMul(T3, Gamma, Gamma, ModP);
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
  EcMontMul(Z1Z1, P.Z, P.Z, ModP);
  EcMontMul(U2, X2, Z1Z1, ModP);
  EcMontMul(T1, P.Z, Z1Z1, ModP);
  EcMontMul(S2, Y2, T1, ModP);
  ModSub(H, U2, P.X, ModP);
  ModSub(T1, S2, P.Y, ModP);
  If BigIsZero(H) Then
  Begin
    If BigIsZero(T1) Then PtDbl(R, P)
    Else BigZero(R.Z);
    Exit;
  End;
  EcMontMul(HH, H, H, ModP);
  ModAdd(I_, HH, HH, ModP);
  ModAdd(I_, I_, I_, ModP);
  EcMontMul(J, H, I_, ModP);
  ModAdd(Rr, T1, T1, ModP);
  EcMontMul(V, P.X, I_, ModP);
  EcMontMul(T1, Rr, Rr, ModP);
  ModSub(T1, T1, J, ModP);
  ModSub(T1, T1, V, ModP);
  ModSub(Q.X, T1, V, ModP);
  ModSub(T1, V, Q.X, ModP);
  EcMontMul(T2, Rr, T1, ModP);
  EcMontMul(T1, P.Y, J, ModP);
  ModAdd(T1, T1, T1, ModP);
  ModSub(Q.Y, T2, T1, ModP);
  ModAdd(T1, P.Z, H, ModP);
  EcMontMul(T2, T1, T1, ModP);
  ModSub(T2, T2, Z1Z1, ModP);
  ModSub(Q.Z, T2, HH, ModP);
  R := Q;
End;

{ K * (X2, Y2) -> X, Y affines (EccLen octets chacun) sur la courbe
  courante ; (X2, Y2) affine, domaine de Montgomery ; faux si le resultat
  est le point a l'infini }
Function EcMulAff(K : PBytes; Var X2, Y2 : TBig; X, Y : PBytes) : Boolean;
Var P : TPt; I : LongInt; Zi, Z2, T, A : TBig;
Begin
  BigZero(P.X); BigZero(P.Y); BigZero(P.Z);
  For I := EccLen * 8 - 1 DownTo 0 Do
  Begin
    PtDbl(P, P);
    If ((K^[EccLen - 1 - (I Div 8)] Shr (I And 7)) And 1) <> 0 Then PtAddAff(P, P, X2, Y2);
  End;
  EcMulAff := Not BigIsZero(P.Z);
  If BigIsZero(P.Z) Then Exit;
  ModInv(Zi, P.Z, ModP);
  EcMontMul(Z2, Zi, Zi, ModP);
  EcMontMul(T, P.X, Z2, ModP);
  FromMont(A, T, ModP);
  BigToBytesN(A, X, EccLen);
  If Y <> Nil Then
  Begin
    EcMontMul(T, Z2, Zi, ModP);
    EcMontMul(T, P.Y, T, ModP);
    FromMont(A, T, ModP);
    BigToBytesN(A, Y, EccLen);
  End;
End;

{ sans courbe choisie : P-256 (appels d'avant P-384, essais /TEST) }
Procedure EcDefault;
Begin
  If EccLen = 0 Then EccInit;
End;

{ K * G -> X, Y affines (octets) sur la courbe courante }
Procedure EcMulG(K : PBytes; X, Y : PBytes);
Begin
  EcDefault;
  Dummy := Ord(EcMulAff(K, GxM, GyM, X, Y));
End;

{ cle privee aleatoire (1 <= d < n, EccLen octets) sur la courbe courante }
Procedure EcKeyGen(D : PBytes);
Var T : TBig;
Begin
  EcDefault;
  Repeat
    RandFill(D, EccLen);
    BigFromBytesN(T, D, EccLen);
  Until (Not BigIsZero(T)) And (BigCmp(T, ModN.M) < 0);
End;

{ cle publique non compressee (04 || X || Y, 2 EccLen + 1 octets) de la
  cle privee D }
Procedure EcPub(D : PBytes; Out_ : PBytes);
Begin
  EcDefault;
  Out_^[0] := 4;
  EcMulG(D, @Out_^[1], @Out_^[1 + EccLen]);
End;

{ ECDH : X de D * Q (EccLen octets), ou Q (04 || X || Y) est verifie : sur
  la courbe, coordonnees < p (pas d'attaque par courbe invalide) }
Function EcDh(D, Q, X : PBytes) : Boolean;
Var Px, Py, T, Y2, X3 : TBig;
Begin
  EcDh := False;
  EcDefault;
  If Q^[0] <> 4 Then Exit;
  BigFromBytesN(T, @Q^[1], EccLen);
  If BigCmp(T, ModP.M) >= 0 Then Exit;
  ToMont(Px, T, ModP);
  BigFromBytesN(T, @Q^[1 + EccLen], EccLen);
  If BigCmp(T, ModP.M) >= 0 Then Exit;
  ToMont(Py, T, ModP);
  { y^2 = x^3 - 3x + b (cofacteur 1 : un point de la courbe suffit) }
  EcMontMul(Y2, Py, Py, ModP);
  EcMontMul(T, Px, Px, ModP);
  EcMontMul(X3, T, Px, ModP);
  ModSub(X3, X3, Px, ModP);
  ModSub(X3, X3, Px, ModP);
  ModSub(X3, X3, Px, ModP);
  ModAdd(X3, X3, EcBM, ModP);
  If BigCmp(Y2, X3) <> 0 Then Exit;
  EcDh := EcMulAff(D, Px, Py, X, Nil);
End;
{ autorites racines incluses (nom DER, module, exposant) : Amazon Root CA 1 et 2,
  Starfield Services Root CA - G2, DigiCert Global Root G2, DigiCert TLS RSA4096 Root G5 ;
  pour Alibaba Cloud (aliyuncs.com, certificats de GlobalSign) : GlobalSign Root CA - R3,
  GlobalSign Root R46 et GlobalSign Root CA - R6 (cles RSA) }
Const
  NRoots = 8;
  RootName : Array[0..NRoots - 1] Of String[40] = ('Amazon Root CA 1',
    'Amazon Root CA 2',
    'Starfield Services Root CA - G2',
    'DigiCert Global Root G2',
    'DigiCert TLS RSA4096 Root G5',
    'GlobalSign Root CA - R3',
    'GlobalSign Root R46',
    'GlobalSign Root CA - R6');
  RootOfs : Array[0..NRoots - 1] Of LongInt = (0, 318, 892, 1306, 1664, 2258, 2595, 3182);
  RootSubjN : Array[0..NRoots - 1] Of LongInt = (59, 59, 155, 99, 79, 78, 72, 78);
  RootModN : Array[0..NRoots - 1] Of LongInt = (256, 512, 256, 256, 512, 256, 512, 512);
  RootExpN : Array[0..NRoots - 1] Of LongInt = (3, 3, 3, 3, 3, 3, 3, 3);
  RootData : Array[0..3774] Of Byte = (
    $30, $39, $31, $0B, $30, $09, $06, $03, $55, $04, $06, $13, $02, $55, $53, $31, $0F, $30, $0D, $06, $03, $55, $04,
    $0A, $13, $06, $41, $6D, $61, $7A, $6F, $6E, $31, $19, $30, $17, $06, $03, $55, $04, $03, $13, $10, $41, $6D, $61,
    $7A, $6F, $6E, $20, $52, $6F, $6F, $74, $20, $43, $41, $20, $31, $B2, $78, $80, $71, $CA, $78, $D5, $E3, $71, $AF,
    $47, $80, $50, $74, $7D, $6E, $D8, $D7, $88, $76, $F4, $99, $68, $F7, $58, $21, $60, $F9, $74, $84, $01, $2F, $AC,
    $02, $2D, $86, $D3, $A0, $43, $7A, $4E, $B2, $A4, $D0, $36, $BA, $01, $BE, $8D, $DB, $48, $C8, $07, $17, $36, $4C,
    $F4, $EE, $88, $23, $C7, $3E, $EB, $37, $F5, $B5, $19, $F8, $49, $68, $B0, $DE, $D7, $B9, $76, $38, $1D, $61, $9E,
    $A4, $FE, $82, $36, $A5, $E5, $4A, $56, $E4, $45, $E1, $F9, $FD, $B4, $16, $FA, $74, $DA, $9C, $9B, $35, $39, $2F,
    $FA, $B0, $20, $50, $06, $6C, $7A, $D0, $80, $B2, $A6, $F9, $AF, $EC, $47, $19, $8F, $50, $38, $07, $DC, $A2, $87,
    $39, $58, $F8, $BA, $D5, $A9, $F9, $48, $67, $30, $96, $EE, $94, $78, $5E, $6F, $89, $A3, $51, $C0, $30, $86, $66,
    $A1, $45, $66, $BA, $54, $EB, $A3, $C3, $91, $F9, $48, $DC, $FF, $D1, $E8, $30, $2D, $7D, $2D, $74, $70, $35, $D7,
    $88, $24, $F7, $9E, $C4, $59, $6E, $BB, $73, $87, $17, $F2, $32, $46, $28, $B8, $43, $FA, $B7, $1D, $AA, $CA, $B4,
    $F2, $9F, $24, $0E, $2D, $4B, $F7, $71, $5C, $5E, $69, $FF, $EA, $95, $02, $CB, $38, $8A, $AE, $50, $38, $6F, $DB,
    $FB, $2D, $62, $1B, $C5, $C7, $1E, $54, $E1, $77, $E0, $67, $C8, $0F, $9C, $87, $23, $D6, $3F, $40, $20, $7F, $20,
    $80, $C4, $80, $4C, $3E, $3B, $24, $26, $8E, $04, $AE, $6C, $9A, $C8, $AA, $0D, $01, $00, $01, $30, $39, $31, $0B,
    $30, $09, $06, $03, $55, $04, $06, $13, $02, $55, $53, $31, $0F, $30, $0D, $06, $03, $55, $04, $0A, $13, $06, $41,
    $6D, $61, $7A, $6F, $6E, $31, $19, $30, $17, $06, $03, $55, $04, $03, $13, $10, $41, $6D, $61, $7A, $6F, $6E, $20,
    $52, $6F, $6F, $74, $20, $43, $41, $20, $32, $AD, $96, $9F, $2D, $9C, $4A, $4C, $4A, $81, $79, $51, $99, $EC, $8A,
    $CB, $6B, $60, $51, $13, $BC, $4D, $6D, $06, $FC, $B0, $08, $8D, $DD, $19, $10, $6A, $C7, $26, $0C, $35, $D8, $C0,
    $6F, $20, $84, $E9, $94, $B1, $9B, $85, $03, $C3, $5B, $DB, $4A, $E8, $C8, $F8, $90, $76, $D9, $5B, $4F, $E3, $4C,
    $E8, $06, $36, $4D, $CC, $9A, $AC, $3D, $0C, $90, $2B, $92, $D4, $06, $19, $60, $AC, $37, $44, $79, $85, $81, $82,
    $AD, $5A, $37, $E0, $0D, $CC, $9D, $A6, $4C, $52, $76, $EA, $43, $9D, $B7, $04, $D1, $50, $F6, $55, $E0, $D5, $D2,
    $A6, $49, $85, $E9, $37, $E9, $CA, $7E, $AE, $5C, $95, $4D, $48, $9A, $3F, $AE, $20, $5A, $6D, $88, $95, $D9, $34,
    $B8, $52, $1A, $43, $90, $B0, $BF, $6C, $05, $B9, $B6, $78, $B7, $EA, $D0, $E4, $3A, $3C, $12, $53, $62, $FF, $4A,
    $F2, $7B, $BE, $35, $05, $A9, $12, $34, $E3, $F3, $64, $74, $62, $2C, $3D, $00, $49, $5A, $28, $FE, $32, $44, $BB,
    $87, $DD, $65, $27, $02, $71, $3B, $DA, $4A, $F7, $1F, $DA, $CD, $F7, $21, $55, $90, $4F, $0F, $EC, $AE, $82, $E1,
    $9F, $6B, $D9, $45, $D3, $BB, $F0, $5F, $87, $ED, $3C, $2C, $39, $86, $DA, $3F, $DE, $EC, $72, $55, $EB, $79, $A3,
    $AD, $DB, $DD, $7C, $B0, $BA, $1C, $CE, $FC, $DE, $4F, $35, $76, $CF, $0F, $F8, $78, $1F, $6A, $36, $51, $46, $27,
    $61, $5B, $E9, $9E, $CF, $F0, $A2, $55, $7D, $7C, $25, $8A, $6F, $2F, $B4, $C5, $CF, $84, $2E, $2B, $FD, $0D, $51,
    $10, $6C, $FB, $5F, $1B, $BC, $1B, $7E, $C5, $AE, $3B, $98, $01, $31, $92, $FF, $0B, $57, $F4, $9A, $B2, $B9, $57,
    $E9, $AB, $EF, $0D, $76, $D1, $F0, $EE, $F4, $CE, $86, $A7, $E0, $6E, $E9, $B4, $69, $A1, $DF, $69, $F6, $33, $C6,
    $69, $2E, $97, $13, $9E, $A5, $87, $B0, $57, $10, $81, $37, $C9, $53, $B3, $BB, $7F, $F6, $92, $D1, $9C, $D0, $18,
    $F4, $92, $6E, $DA, $83, $4F, $A6, $63, $99, $4C, $A5, $FB, $5E, $EF, $21, $64, $7A, $20, $5F, $6C, $64, $85, $15,
    $CB, $37, $E9, $62, $0C, $0B, $2A, $16, $DC, $01, $2E, $32, $DA, $3E, $4B, $F5, $9E, $3A, $F6, $17, $40, $94, $EF,
    $9E, $91, $08, $86, $FA, $BE, $63, $A8, $5A, $33, $EC, $CB, $74, $43, $95, $F9, $6C, $69, $52, $36, $C7, $29, $6F,
    $FC, $55, $03, $5C, $1F, $FB, $9F, $BD, $47, $EB, $E7, $49, $47, $95, $0B, $4E, $89, $22, $09, $49, $E0, $F5, $61,
    $1E, $F1, $BF, $2E, $8A, $72, $6E, $80, $59, $FF, $57, $3A, $F9, $75, $32, $A3, $4E, $5F, $EC, $ED, $28, $62, $D9,
    $4D, $73, $F2, $CC, $81, $17, $60, $ED, $CD, $EB, $DC, $DB, $A7, $CA, $C5, $7E, $02, $BD, $F2, $54, $08, $54, $FD,
    $B4, $2D, $09, $2C, $17, $54, $4A, $98, $D1, $54, $E1, $51, $67, $08, $D2, $ED, $6E, $7E, $6F, $3F, $D2, $2D, $81,
    $59, $29, $66, $CB, $90, $39, $95, $11, $1E, $74, $27, $FE, $DD, $EB, $AF, $01, $00, $01, $30, $81, $98, $31, $0B,
    $30, $09, $06, $03, $55, $04, $06, $13, $02, $55, $53, $31, $10, $30, $0E, $06, $03, $55, $04, $08, $13, $07, $41,
    $72, $69, $7A, $6F, $6E, $61, $31, $13, $30, $11, $06, $03, $55, $04, $07, $13, $0A, $53, $63, $6F, $74, $74, $73,
    $64, $61, $6C, $65, $31, $25, $30, $23, $06, $03, $55, $04, $0A, $13, $1C, $53, $74, $61, $72, $66, $69, $65, $6C,
    $64, $20, $54, $65, $63, $68, $6E, $6F, $6C, $6F, $67, $69, $65, $73, $2C, $20, $49, $6E, $63, $2E, $31, $3B, $30,
    $39, $06, $03, $55, $04, $03, $13, $32, $53, $74, $61, $72, $66, $69, $65, $6C, $64, $20, $53, $65, $72, $76, $69,
    $63, $65, $73, $20, $52, $6F, $6F, $74, $20, $43, $65, $72, $74, $69, $66, $69, $63, $61, $74, $65, $20, $41, $75,
    $74, $68, $6F, $72, $69, $74, $79, $20, $2D, $20, $47, $32, $D5, $0C, $3A, $C4, $2A, $F9, $4E, $E2, $F5, $BE, $19,
    $97, $5F, $8E, $88, $53, $B1, $1F, $3F, $CB, $CF, $9F, $20, $13, $6D, $29, $3A, $C8, $0F, $7D, $3C, $F7, $6B, $76,
    $38, $63, $D9, $36, $60, $A8, $9B, $5E, $5C, $00, $80, $B2, $2F, $59, $7F, $F6, $87, $F9, $25, $43, $86, $E7, $69,
    $1B, $52, $9A, $90, $E1, $71, $E3, $D8, $2D, $0D, $4E, $6F, $F6, $C8, $49, $D9, $B6, $F3, $1A, $56, $AE, $2B, $B6,
    $74, $14, $EB, $CF, $FB, $26, $E3, $1A, $BA, $1D, $96, $2E, $6A, $3B, $58, $94, $89, $47, $56, $FF, $25, $A0, $93,
    $70, $53, $83, $DA, $84, $74, $14, $C3, $67, $9E, $04, $68, $3A, $DF, $8E, $40, $5A, $1D, $4A, $4E, $CF, $43, $91,
    $3B, $E7, $56, $D6, $00, $70, $CB, $52, $EE, $7B, $7D, $AE, $3A, $E7, $BC, $31, $F9, $45, $F6, $C2, $60, $CF, $13,
    $59, $02, $2B, $80, $CC, $34, $47, $DF, $B9, $DE, $90, $65, $6D, $02, $CF, $2C, $91, $A6, $A6, $E7, $DE, $85, $18,
    $49, $7C, $66, $4E, $A3, $3A, $6D, $A9, $B5, $EE, $34, $2E, $BA, $0D, $03, $B8, $33, $DF, $47, $EB, $B1, $6B, $8D,
    $25, $D9, $9B, $CE, $81, $D1, $45, $46, $32, $96, $70, $87, $DE, $02, $0E, $49, $43, $85, $B6, $6C, $73, $BB, $64,
    $EA, $61, $41, $AC, $C9, $D4, $54, $DF, $87, $2F, $C7, $22, $B2, $26, $CC, $9F, $59, $54, $68, $9F, $FC, $BE, $2A,
    $2F, $C4, $55, $1C, $75, $40, $60, $17, $85, $02, $55, $39, $8B, $7F, $05, $01, $00, $01, $30, $61, $31, $0B, $30,
    $09, $06, $03, $55, $04, $06, $13, $02, $55, $53, $31, $15, $30, $13, $06, $03, $55, $04, $0A, $13, $0C, $44, $69,
    $67, $69, $43, $65, $72, $74, $20, $49, $6E, $63, $31, $19, $30, $17, $06, $03, $55, $04, $0B, $13, $10, $77, $77,
    $77, $2E, $64, $69, $67, $69, $63, $65, $72, $74, $2E, $63, $6F, $6D, $31, $20, $30, $1E, $06, $03, $55, $04, $03,
    $13, $17, $44, $69, $67, $69, $43, $65, $72, $74, $20, $47, $6C, $6F, $62, $61, $6C, $20, $52, $6F, $6F, $74, $20,
    $47, $32, $BB, $37, $CD, $34, $DC, $7B, $6B, $C9, $B2, $68, $90, $AD, $4A, $75, $FF, $46, $BA, $21, $0A, $08, $8D,
    $F5, $19, $54, $C9, $FB, $88, $DB, $F3, $AE, $F2, $3A, $89, $91, $3C, $7A, $E6, $AB, $06, $1A, $6B, $CF, $AC, $2D,
    $E8, $5E, $09, $24, $44, $BA, $62, $9A, $7E, $D6, $A3, $A8, $7E, $E0, $54, $75, $20, $05, $AC, $50, $B7, $9C, $63,
    $1A, $6C, $30, $DC, $DA, $1F, $19, $B1, $D7, $1E, $DE, $FD, $D7, $E0, $CB, $94, $83, $37, $AE, $EC, $1F, $43, $4E,
    $DD, $7B, $2C, $D2, $BD, $2E, $A5, $2F, $E4, $A9, $B8, $AD, $3A, $D4, $99, $A4, $B6, $25, $E9, $9B, $6B, $00, $60,
    $92, $60, $FF, $4F, $21, $49, $18, $F7, $67, $90, $AB, $61, $06, $9C, $8F, $F2, $BA, $E9, $B4, $E9, $92, $32, $6B,
    $B5, $F3, $57, $E8, $5D, $1B, $CD, $8C, $1D, $AB, $95, $04, $95, $49, $F3, $35, $2D, $96, $E3, $49, $6D, $DD, $77,
    $E3, $FB, $49, $4B, $B4, $AC, $55, $07, $A9, $8F, $95, $B3, $B4, $23, $BB, $4C, $6D, $45, $F0, $F6, $A9, $B2, $95,
    $30, $B4, $FD, $4C, $55, $8C, $27, $4A, $57, $14, $7C, $82, $9D, $CD, $73, $92, $D3, $16, $4A, $06, $0C, $8C, $50,
    $D1, $8F, $1E, $09, $BE, $17, $A1, $E6, $21, $CA, $FD, $83, $E5, $10, $BC, $83, $A5, $0A, $C4, $67, $28, $F6, $73,
    $14, $14, $3D, $46, $76, $C3, $87, $14, $89, $21, $34, $4D, $AF, $0F, $45, $0C, $A6, $49, $A1, $BA, $BB, $9C, $C5,
    $B1, $33, $83, $29, $85, $01, $00, $01, $30, $4D, $31, $0B, $30, $09, $06, $03, $55, $04, $06, $13, $02, $55, $53,
    $31, $17, $30, $15, $06, $03, $55, $04, $0A, $13, $0E, $44, $69, $67, $69, $43, $65, $72, $74, $2C, $20, $49, $6E,
    $63, $2E, $31, $25, $30, $23, $06, $03, $55, $04, $03, $13, $1C, $44, $69, $67, $69, $43, $65, $72, $74, $20, $54,
    $4C, $53, $20, $52, $53, $41, $34, $30, $39, $36, $20, $52, $6F, $6F, $74, $20, $47, $35, $B3, $D0, $F4, $C9, $79,
    $11, $9D, $FD, $FC, $66, $81, $E7, $CC, $D5, $E4, $BC, $EC, $81, $3E, $6A, $35, $8E, $2E, $B7, $E7, $DE, $AF, $F9,
    $07, $4D, $CF, $30, $9D, $EA, $09, $0B, $99, $BD, $6C, $57, $DA, $18, $4A, $B8, $78, $AC, $3A, $39, $A8, $A6, $48,
    $AC, $2E, $72, $E5, $BD, $EB, $F1, $1A, $CD, $E7, $A4, $03, $A9, $3F, $11, $B4, $D8, $2F, $89, $16, $FB, $94, $01,
    $3D, $BB, $2F, $F8, $13, $05, $A1, $78, $1C, $8E, $28, $E0, $45, $E0, $83, $F4, $59, $1B, $95, $B3, $AE, $7E, $03,
    $45, $E5, $BE, $C2, $42, $FE, $EE, $F2, $3C, $B6, $85, $13, $98, $32, $9D, $16, $A8, $29, $C2, $0B, $1C, $38, $DC,
    $9F, $31, $77, $5C, $BF, $27, $A3, $FC, $27, $AC, $B7, $2B, $BD, $74, $9B, $17, $2D, $F2, $81, $DA, $5D, $B0, $E1,
    $23, $17, $3E, $88, $4A, $12, $23, $D0, $EA, $CF, $9D, $DE, $03, $17, $B1, $42, $4A, $A0, $16, $4C, $A4, $6D, $93,
    $E9, $3F, $3A, $EE, $3A, $7C, $9D, $58, $9D, $F4, $4E, $8F, $FC, $3B, $23, $C8, $6D, $B8, $E2, $05, $DA, $CC, $EB,
    $EC, $C3, $31, $F4, $D7, $A7, $29, $54, $80, $CF, $44, $5B, $4C, $6F, $30, $9E, $F3, $CC, $DD, $1F, $94, $43, $9D,
    $4D, $7F, $70, $70, $0D, $D4, $3A, $D1, $37, $F0, $6C, $9D, $9B, $C0, $14, $93, $58, $EF, $CD, $41, $38, $75, $BC,
    $13, $03, $95, $7C, $7F, $E3, $5C, $E9, $D5, $0D, $D5, $E2, $7C, $10, $62, $AA, $6B, $F0, $3D, $76, $F3, $3F, $A3,
    $E8, $B0, $C1, $FD, $EF, $AA, $57, $4D, $AC, $86, $A7, $18, $B4, $29, $C1, $2C, $0E, $BF, $64, $BE, $29, $8C, $D8,
    $02, $2D, $CD, $5C, $2F, $F2, $7F, $EF, $15, $F4, $0C, $15, $AC, $0A, $B0, $F1, $D3, $0D, $4F, $6A, $4D, $77, $97,
    $01, $A0, $F1, $66, $B7, $B7, $CE, $EF, $CE, $EC, $EC, $A5, $75, $CA, $AC, $E3, $E1, $63, $F7, $B8, $A1, $04, $C8,
    $BC, $7B, $3F, $5D, $2D, $16, $22, $56, $ED, $48, $49, $FE, $A7, $2F, $79, $30, $25, $9B, $BA, $6B, $2D, $3F, $9D,
    $3B, $C4, $17, $E7, $1D, $2E, $FB, $F2, $CF, $A6, $FC, $E3, $14, $2C, $96, $98, $21, $8C, $B4, $91, $E9, $19, $60,
    $83, $F2, $30, $2B, $06, $73, $50, $D5, $98, $3B, $06, $E9, $C7, $8A, $0C, $60, $8C, $28, $F8, $52, $9B, $6E, $E1,
    $F6, $4D, $BB, $06, $24, $9B, $D7, $2B, $26, $3F, $FD, $2A, $2F, $71, $F5, $D6, $24, $BE, $7F, $31, $9E, $0F, $6D,
    $E8, $8F, $4F, $4D, $A3, $3F, $FF, $35, $EA, $DF, $49, $5E, $41, $8F, $86, $F9, $F1, $77, $79, $4B, $1B, $B4, $A3,
    $5E, $2F, $FB, $46, $02, $D0, $66, $13, $5E, $5E, $85, $4F, $CE, $D8, $70, $88, $7B, $CE, $01, $B5, $96, $97, $D7,
    $CD, $7D, $FD, $82, $F8, $C2, $24, $C1, $CA, $01, $39, $4F, $8D, $A2, $C1, $14, $40, $1F, $9C, $66, $D5, $0C, $09,
    $46, $D6, $F2, $D0, $D1, $48, $76, $56, $3A, $43, $CB, $B6, $0A, $11, $39, $BA, $8C, $13, $6C, $06, $B5, $9E, $CF,
    $EB, $01, $00, $01, $30, $4C, $31, $20, $30, $1E, $06, $03, $55, $04, $0B, $13, $17, $47, $6C, $6F, $62, $61, $6C,
    $53, $69, $67, $6E, $20, $52, $6F, $6F, $74, $20, $43, $41, $20, $2D, $20, $52, $33, $31, $13, $30, $11, $06, $03,
    $55, $04, $0A, $13, $0A, $47, $6C, $6F, $62, $61, $6C, $53, $69, $67, $6E, $31, $13, $30, $11, $06, $03, $55, $04,
    $03, $13, $0A, $47, $6C, $6F, $62, $61, $6C, $53, $69, $67, $6E, $CC, $25, $76, $90, $79, $06, $78, $22, $16, $F5,
    $C0, $83, $B6, $84, $CA, $28, $9E, $FD, $05, $76, $11, $C5, $AD, $88, $72, $FC, $46, $02, $43, $C7, $B2, $8A, $9D,
    $04, $5F, $24, $CB, $2E, $4B, $E1, $60, $82, $46, $E1, $52, $AB, $0C, $81, $47, $70, $6C, $DD, $64, $D1, $EB, $F5,
    $2C, $A3, $0F, $82, $3D, $0C, $2B, $AE, $97, $D7, $B6, $14, $86, $10, $79, $BB, $3B, $13, $80, $77, $8C, $08, $E1,
    $49, $D2, $6A, $62, $2F, $1F, $5E, $FA, $96, $68, $DF, $89, $27, $95, $38, $9F, $06, $D7, $3E, $C9, $CB, $26, $59,
    $0D, $73, $DE, $B0, $C8, $E9, $26, $0E, $83, $15, $C6, $EF, $5B, $8B, $D2, $04, $60, $CA, $49, $A6, $28, $F6, $69,
    $3B, $F6, $CB, $C8, $28, $91, $E5, $9D, $8A, $61, $57, $37, $AC, $74, $14, $DC, $74, $E0, $3A, $EE, $72, $2F, $2E,
    $9C, $FB, $D0, $BB, $BF, $F5, $3D, $00, $E1, $06, $33, $E8, $82, $2B, $AE, $53, $A6, $3A, $16, $73, $8C, $DD, $41,
    $0E, $20, $3A, $C0, $B4, $A7, $A1, $E9, $B2, $4F, $90, $2E, $32, $60, $E9, $57, $CB, $B9, $04, $92, $68, $68, $E5,
    $38, $26, $60, $75, $B2, $9F, $77, $FF, $91, $14, $EF, $AE, $20, $49, $FC, $AD, $40, $15, $48, $D1, $02, $31, $61,
    $19, $5E, $B8, $97, $EF, $AD, $77, $B7, $64, $9A, $7A, $BF, $5F, $C1, $13, $EF, $9B, $62, $FB, $0D, $6C, $E0, $54,
    $69, $16, $A9, $03, $DA, $6E, $E9, $83, $93, $71, $76, $C6, $69, $85, $82, $17, $01, $00, $01, $30, $46, $31, $0B,
    $30, $09, $06, $03, $55, $04, $06, $13, $02, $42, $45, $31, $19, $30, $17, $06, $03, $55, $04, $0A, $13, $10, $47,
    $6C, $6F, $62, $61, $6C, $53, $69, $67, $6E, $20, $6E, $76, $2D, $73, $61, $31, $1C, $30, $1A, $06, $03, $55, $04,
    $03, $13, $13, $47, $6C, $6F, $62, $61, $6C, $53, $69, $67, $6E, $20, $52, $6F, $6F, $74, $20, $52, $34, $36, $AC,
    $AC, $74, $32, $E8, $B3, $65, $E5, $BA, $ED, $43, $26, $1D, $A6, $89, $0D, $45, $BA, $29, $88, $B2, $A4, $1D, $63,
    $DD, $D3, $C1, $2C, $09, $57, $89, $39, $A1, $55, $E9, $67, $34, $77, $0C, $6E, $E4, $55, $1D, $52, $25, $D2, $13,
    $6B, $5E, $E1, $1D, $A9, $B7, $7D, $89, $32, $5F, $0D, $9E, $9F, $2C, $7A, $63, $60, $40, $1F, $A6, $B0, $B6, $78,
    $8F, $99, $54, $96, $08, $58, $AE, $E4, $06, $BC, $62, $05, $02, $16, $BF, $AF, $A8, $23, $03, $B6, $94, $0F, $BC,
    $6E, $6C, $C2, $CB, $D5, $A6, $BB, $0C, $E9, $F6, $C1, $02, $FB, $21, $DE, $66, $DD, $17, $AB, $74, $42, $EF, $F0,
    $74, $2F, $25, $F4, $EA, $6B, $55, $5B, $90, $DB, $9D, $DF, $5E, $87, $0A, $40, $FB, $AD, $19, $6B, $FB, $F7, $CA,
    $60, $88, $DE, $DA, $C1, $8F, $D6, $AE, $D5, $7F, $D4, $3C, $83, $EE, $D7, $16, $4C, $83, $45, $33, $6B, $27, $D0,
    $86, $D0, $1C, $2D, $6B, $F3, $AB, $7D, $F1, $85, $A9, $F5, $28, $D2, $AD, $EF, $F3, $84, $4B, $1C, $87, $FC, $13,
    $A3, $3A, $72, $A2, $5A, $11, $2B, $D6, $27, $71, $27, $ED, $81, $2D, $6D, $66, $81, $92, $87, $B4, $1B, $58, $7A,
    $CC, $3F, $0A, $FA, $46, $4F, $4D, $78, $5C, $F8, $2B, $48, $E3, $04, $84, $CB, $5D, $F6, $B4, $6A, $B3, $65, $FC,
    $42, $9E, $51, $26, $23, $20, $CB, $3D, $14, $F9, $81, $ED, $65, $16, $00, $4F, $1A, $64, $97, $66, $08, $CF, $8C,
    $7B, $E3, $2B, $C0, $9D, $F9, $14, $F2, $1B, $F1, $56, $6A, $16, $BF, $2C, $85, $85, $CD, $78, $38, $9A, $EB, $42,
    $6A, $02, $34, $18, $83, $17, $4E, $94, $56, $F8, $B6, $82, $B5, $F3, $96, $DD, $3D, $F3, $BE, $7F, $20, $77, $3E,
    $7B, $19, $23, $6B, $2C, $D4, $72, $73, $43, $57, $7D, $E0, $F8, $D7, $69, $4F, $17, $36, $04, $F9, $C0, $90, $60,
    $37, $45, $DE, $E6, $0C, $D8, $74, $8D, $AE, $9C, $A2, $6D, $74, $5D, $42, $BE, $06, $F5, $D9, $64, $6E, $02, $10,
    $AC, $89, $B0, $4C, $3B, $07, $4D, $40, $7E, $24, $C5, $8A, $98, $82, $79, $8E, $A4, $A7, $82, $20, $8D, $23, $FA,
    $27, $71, $C9, $DF, $C6, $41, $74, $A0, $4D, $F6, $91, $16, $DC, $46, $8C, $5F, $29, $63, $31, $59, $71, $0C, $D8,
    $6F, $C2, $B6, $32, $7D, $FB, $E6, $5D, $53, $A6, $7E, $15, $FC, $BB, $75, $7C, $5D, $EC, $F8, $F6, $17, $1C, $EC,
    $C7, $6B, $19, $CB, $F3, $7B, $F0, $2B, $07, $A5, $D9, $6C, $79, $54, $76, $6C, $9D, $1C, $A6, $6E, $0E, $E9, $79,
    $0C, $A8, $23, $6A, $A3, $DF, $1B, $30, $31, $9F, $B1, $54, $7B, $FE, $6A, $CB, $66, $AA, $DC, $65, $D0, $A2, $9E,
    $4A, $9A, $07, $21, $6B, $81, $8F, $DB, $C4, $59, $FA, $DE, $22, $C0, $04, $9C, $E3, $AA, $5B, $36, $93, $E8, $3D,
    $BD, $7A, $A1, $9D, $0B, $76, $B1, $0B, $C7, $9D, $FD, $CF, $98, $A8, $06, $C2, $F8, $2A, $A3, $A1, $83, $A0, $B7,
    $25, $72, $A5, $02, $E3, $01, $00, $01, $30, $4C, $31, $20, $30, $1E, $06, $03, $55, $04, $0B, $13, $17, $47, $6C,
    $6F, $62, $61, $6C, $53, $69, $67, $6E, $20, $52, $6F, $6F, $74, $20, $43, $41, $20, $2D, $20, $52, $36, $31, $13,
    $30, $11, $06, $03, $55, $04, $0A, $13, $0A, $47, $6C, $6F, $62, $61, $6C, $53, $69, $67, $6E, $31, $13, $30, $11,
    $06, $03, $55, $04, $03, $13, $0A, $47, $6C, $6F, $62, $61, $6C, $53, $69, $67, $6E, $95, $07, $E8, $73, $CA, $66,
    $F9, $EC, $14, $CA, $7B, $3C, $F7, $0D, $08, $F1, $B4, $45, $0B, $2C, $82, $B4, $48, $C6, $EB, $5B, $3C, $AE, $83,
    $B8, $41, $92, $33, $14, $A4, $6F, $7F, $E9, $2A, $CC, $C6, $B0, $88, $6B, $C5, $B6, $89, $D1, $C6, $B2, $FF, $14,
    $CE, $51, $14, $21, $EC, $4A, $DD, $1B, $5A, $C6, $D6, $87, $EE, $4D, $3A, $15, $06, $ED, $64, $66, $0B, $92, $80,
    $CA, $44, $DE, $73, $94, $4E, $F3, $A7, $89, $7F, $4F, $78, $63, $08, $C8, $12, $50, $6D, $42, $66, $2F, $4D, $B9,
    $79, $28, $4D, $52, $1A, $8A, $1A, $80, $B7, $19, $81, $0E, $7E, $C4, $8A, $BC, $64, $4C, $21, $1C, $43, $68, $D7,
    $3D, $3C, $8A, $C5, $B2, $66, $D5, $90, $9A, $B7, $31, $06, $C5, $BE, $E2, $6D, $32, $06, $A6, $1E, $F9, $B9, $EB,
    $AA, $A3, $B8, $BF, $BE, $82, $63, $50, $D0, $F0, $18, $89, $DF, $E4, $0F, $79, $F5, $EA, $A2, $1F, $2A, $D2, $70,
    $2E, $7B, $E7, $BC, $93, $BB, $6D, $53, $E2, $48, $7C, $8C, $10, $07, $38, $FF, $66, $B2, $77, $61, $7E, $E0, $EA,
    $8C, $3C, $AA, $B4, $A4, $F6, $F3, $95, $4A, $12, $07, $6D, $FD, $8C, $B2, $89, $CF, $D0, $A0, $61, $77, $C8, $58,
    $74, $B0, $D4, $23, $3A, $F7, $5D, $3A, $CA, $A2, $DB, $9D, $09, $DE, $5D, $44, $2D, $90, $F1, $81, $CD, $57, $92,
    $FA, $7E, $BC, $50, $04, $63, $34, $DF, $6B, $93, $18, $BE, $6B, $36, $B2, $39, $E4, $AC, $24, $36, $B7, $F0, $EF,
    $B6, $1C, $13, $57, $93, $B6, $DE, $B2, $F8, $E2, $85, $B7, $73, $A2, $B8, $35, $AA, $45, $F2, $E0, $9D, $36, $A1,
    $6F, $54, $8A, $F1, $72, $56, $6E, $2E, $88, $C5, $51, $42, $44, $15, $94, $EE, $A3, $C5, $38, $96, $9B, $4E, $4E,
    $5A, $0B, $47, $F3, $06, $36, $49, $77, $30, $BC, $71, $37, $E5, $A6, $EC, $21, $08, $75, $FC, $E6, $61, $16, $3F,
    $77, $D5, $D9, $91, $97, $84, $0A, $6C, $D4, $02, $4D, $74, $C0, $14, $ED, $FD, $39, $FB, $83, $F2, $5E, $14, $A1,
    $04, $B0, $0B, $E9, $FE, $EE, $8F, $E1, $6E, $0B, $B2, $08, $B3, $61, $66, $09, $6A, $B1, $06, $3A, $65, $96, $59,
    $C0, $F0, $35, $FD, $C9, $DA, $28, $8D, $1A, $11, $87, $70, $81, $0A, $A8, $9A, $75, $1D, $9E, $3A, $86, $05, $00,
    $9E, $DB, $80, $D6, $25, $F9, $DC, $05, $9E, $27, $59, $4C, $76, $39, $5B, $EA, $F9, $A5, $A1, $D8, $83, $0F, $D1,
    $FF, $DF, $30, $11, $F9, $85, $CF, $33, $48, $F5, $CA, $6D, $64, $14, $2C, $7A, $58, $4F, $D3, $4B, $08, $49, $C5,
    $95, $64, $1A, $63, $0E, $79, $3D, $F5, $B3, $8C, $CA, $58, $AD, $9C, $42, $45, $79, $6E, $0E, $87, $19, $5C, $54,
    $B1, $65, $B6, $BF, $8C, $9B, $DC, $13, $E9, $0D, $6F, $B8, $2E, $DC, $67, $6E, $C9, $8B, $11, $B5, $84, $14, $8A,
    $00, $19, $70, $83, $79, $91, $97, $91, $D4, $1A, $27, $BF, $37, $1E, $32, $07, $D8, $14, $63, $3C, $28, $4C, $AF,
    $01, $00, $01);
{ ==================================================================== }
{ Cryptographie a cle publique : MD5, SHA-384/512, grands nombres, RSA  }
{ (PKCS #1 v1.5, PSS), DER, certificats X.509 et leur verification       }
{ ==================================================================== }

{ --- MD5 (RFC 1321) : empreinte d'une cle d'API d'OCI --- }

Type
  TB16 = Array[0..15] Of Byte;
  TMd5 = Record
    H : Array[0..3] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;

Const
  Md5S : Array[0..63] Of Byte = (7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 5, 9, 14, 20, 5, 9, 14,
    20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 6, 10, 15, 21, 6, 10,
    15, 21, 6, 10, 15, 21, 6, 10, 15, 21);
  Md5K : Array[0..63] Of LongInt = (
    $D76AA478, $E8C7B756, $242070DB, $C1BDCEEE, $F57C0FAF, $4787C62A, $A8304613, $FD469501,
    $698098D8, $8B44F7AF, $FFFF5BB1, $895CD7BE, $6B901122, $FD987193, $A679438E, $49B40821,
    $F61E2562, $C040B340, $265E5A51, $E9B6C7AA, $D62F105D, $02441453, $D8A1E681, $E7D3FBC8,
    $21E1CDE6, $C33707D6, $F4D50D87, $455A14ED, $A9E3E905, $FCEFA3F8, $676F02D9, $8D2A4C8A,
    $FFFA3942, $8771F681, $6D9D6122, $FDE5380C, $A4BEEA44, $4BDECFA9, $F6BB4B60, $BEBFBC70,
    $289B7EC6, $EAA127FA, $D4EF3085, $04881D05, $D9D4D039, $E6DB99E5, $1FA27CF8, $C4AC5665,
    $F4292244, $432AFF97, $AB9423A7, $FC93A039, $655B59C3, $8F0CCC92, $FFEFF47D, $85845DD1,
    $6FA87E4F, $FE2CE6E0, $A3014314, $4E0811A1, $F7537E82, $BD3AF235, $2AD7D2BB, $EB86D391);

Function Rol(X, N : LongInt) : LongInt;
Begin
  Rol := (X Shl N) Or Sr(X, 32 - N);
End;

Procedure Md5Block(Var C : TMd5);
Var X : Array[0..15] Of LongInt; A, B, Cc, D, F, G, I, T : LongInt;
Begin
  For I := 0 To 15 Do X[I] := G32(@C.B, I * 4);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  For I := 0 To 63 Do
  Begin
    Case I Div 16 Of
      0 : Begin F := (B And Cc) Or ((Not B) And D); G := I; End;
      1 : Begin F := (D And B) Or ((Not D) And Cc); G := (5 * I + 1) And 15; End;
      2 : Begin F := B Xor Cc Xor D; G := (3 * I + 5) And 15; End;
    Else
      Begin F := Cc Xor (B Or (Not D)); G := (7 * I) And 15; End;
    End;
    T := D; D := Cc; Cc := B;
    B := B + Rol(A + F + Md5K[I] + X[G], Md5S[I]);
    A := T;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
End;

Procedure Md5(P : PBytes; N : LongInt; Var Out_ : TB16);
Var C : TMd5; K, L : LongInt;
Begin
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE); C.H[3] := $10325476;
  C.N := 0; C.T := N;
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K]; Inc(C.N);
    If C.N = 64 Then
    Begin
      Md5Block(C); C.N := 0;
    End;
  End;
  C.B[C.N] := $80; Inc(C.N);
  If C.N > 56 Then
  Begin
    While C.N < 64 Do Begin C.B[C.N] := 0; Inc(C.N); End;
    Md5Block(C); C.N := 0;
  End;
  While C.N < 56 Do Begin C.B[C.N] := 0; Inc(C.N); End;
  L := C.T;
  S32(@C.B, 56, L Shl 3); S32(@C.B, 60, Sr(L, 29));
  Md5Block(C);
  For K := 0 To 3 Do S32(@Out_, K * 4, C.H[K]);
End;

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
  BL = 600;                    { 9 000 bits : produits de modules de 4 096 bits }
  BM = $7FFF;

Type
  TNum = Record
    N : LongInt;
    D : Array[0..BL - 1] Of LongInt;
  End;
  TMont = Record
    M, R2 : TNum;
    Ninv : LongInt;
  End;

Var
  MW : Array[0..BL + 1] Of LongInt;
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
    A.D[K] := V And BM; C := V Shr 15;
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
      R.D[K] := V And BM; C := V Shr 15;
    End;
    If NumCmp(R, M) >= 0 Then NumSubIn(R, M);
  End;
  R.N := M.N;
End;

{ R := A * B (produit ordinaire) }
Procedure NumMul(Var R, A, B : TNum);
Var I, J, C, V : LongInt;
Begin
  NumZero(R, MinI(BL, A.N + B.N + 1));
  For I := 0 To A.N - 1 Do
  Begin
    C := 0;
    For J := 0 To B.N - 1 Do
      If I + J < R.N Then
      Begin
        V := R.D[I + J] + A.D[I] * B.D[J] + C;
        R.D[I + J] := V And BM; C := V Shr 15;
      End;
    J := I + B.N;
    While (C <> 0) And (J < R.N) Do
    Begin
      V := R.D[J] + C;
      R.D[J] := V And BM; C := V Shr 15;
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
  For K := 1 To 5 Do X := (X * (2 - M.D[0] * X)) And BM;
  Mt.Ninv := (32768 - X) And BM;
  { R2 = 2^(30 N) mod M }
  NumZero(Mt.R2, M.N + 1);
  Mt.R2.D[0] := 1;
  For I := 1 To 30 * M.N Do
  Begin
    C := 0;
    For K := 0 To Mt.R2.N - 1 Do
    Begin
      V := (Mt.R2.D[K] Shl 1) Or C;
      Mt.R2.D[K] := V And BM; C := V Shr 15;
    End;
    If NumCmp(Mt.R2, M) >= 0 Then NumSubIn(Mt.R2, M);
  End;
  Mt.R2.N := M.N;
End;

{ R := A B / 2^(15 N) mod M }
Procedure MontMul(Var R, A, B : TNum; Var Mt : TMont);
Var I, J, N, C, V, M, Ai : LongInt; Ge : Boolean;
Begin
  N := Mt.M.N;
  For I := 0 To N + 1 Do MW[I] := 0;
  For I := 0 To N - 1 Do
  Begin
    Ai := NumDig(A, I);
    C := 0;
    For J := 0 To N - 1 Do
    Begin
      V := MW[J] + Ai * NumDig(B, J) + C;
      MW[J] := V And BM; C := V Shr 15;
    End;
    V := MW[N] + C;
    MW[N] := V And BM; MW[N + 1] := MW[N + 1] + (V Shr 15);
    M := (MW[0] * Mt.Ninv) And BM;
    V := MW[0] + M * Mt.M.D[0];
    C := V Shr 15;
    For J := 1 To N - 1 Do
    Begin
      V := MW[J] + M * Mt.M.D[J] + C;
      MW[J - 1] := V And BM; C := V Shr 15;
    End;
    V := MW[N] + C;
    MW[N - 1] := V And BM; C := V Shr 15;
    MW[N] := MW[N + 1] + C;
    MW[N + 1] := 0;
  End;
  { MW[0..N] < 2M : soustraire M si besoin }
  Ge := MW[N] <> 0;
  If Not Ge Then
  Begin
    Ge := True;
    For I := N - 1 DownTo 0 Do
      If MW[I] <> Mt.M.D[I] Then
      Begin
        Ge := MW[I] > Mt.M.D[I];
        Break;
      End;
  End;
  If Ge Then
  Begin
    C := 0;
    For I := 0 To N - 1 Do
    Begin
      V := MW[I] - Mt.M.D[I] - C;
      If V < 0 Then
      Begin
        V := V + 32768; C := 1;
      End
      Else C := 0;
      MW[I] := V;
    End;
  End;
  R.N := N;
  For I := 0 To N - 1 Do R.D[I] := MW[I];
End;

{ R := Base^E mod M (Base < M ; E gros-boutiste) }
Procedure ModExp(Var R, Base : TNum; E : PBytes; EL : LongInt; Var Mt : TMont);
Var I, Bit : LongInt; Started : Boolean;
Begin
  MontMul(NumX, Base, Mt.R2, Mt);           { Base en Montgomery }
  Started := False;
  NumZero(R, Mt.M.N);
  For I := 0 To EL - 1 Do
    For Bit := 7 DownTo 0 Do
    Begin
      If Started Then MontMul(R, R, R, Mt);
      If ((E^[I] Shr Bit) And 1) <> 0 Then
      Begin
        If Started Then MontMul(R, R, NumX, Mt)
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
  MontMul(R, R, NumA, Mt);                  { sortie de Montgomery }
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

{ RSASSA-PSS (SHA-256, MGF1-SHA256, sel de 32 octets) de l'empreinte H }
Function RsaVerifyPss(NP : PBytes; NL : LongInt; EP : PBytes; EL : LongInt; SP : PBytes; SL : LongInt;
                      H : PBytes) : Boolean;
Var Em, Db : Array[0..1023] Of Byte; M : Array[0..103] Of Byte; T : TB32; K, Bits, EmLen, DbLen, I, J, Ctr : LongInt;
    C : Array[0..35] Of Byte;
Begin
  RsaVerifyPss := False;
  If Not RsaPublic(NP, NL, EP, EL, SP, SL, @Em, K) Then Exit;
  Bits := NumBits(NumB) - 1;               { emBits }
  EmLen := (Bits + 7) Div 8;
  { Em a K octets ; si EmLen < K, l'octet de tete doit etre nul }
  If EmLen < K Then
  Begin
    If Em[0] <> 0 Then Exit;
    Move(Em[1], Em[0], EmLen);
  End;
  If (EmLen < 32 + 32 + 2) Or (Em[EmLen - 1] <> $BC) Then Exit;
  DbLen := EmLen - 32 - 1;
  { masque : MGF1(H', DbLen) }
  I := 0; Ctr := 0;
  While I < DbLen Do
  Begin
    For J := 0 To 31 Do C[J] := Em[DbLen + J];
    C[32] := Sr(Ctr, 24) And 255; C[33] := Sr(Ctr, 16) And 255; C[34] := Sr(Ctr, 8) And 255; C[35] := Ctr And 255;
    Sha256(@C, 36, T);
    For J := 0 To 31 Do
      If I + J < DbLen Then Db[I + J] := Em[I + J] Xor T[J];
    I := I + 32; Inc(Ctr);
  End;
  Db[0] := Db[0] And (255 Shr (8 * EmLen - Bits));
  For I := 0 To DbLen - 32 - 2 Do
    If Db[I] <> 0 Then Exit;
  If Db[DbLen - 32 - 1] <> 1 Then Exit;
  { M' = 8 zeros || H || sel }
  For I := 0 To 7 Do M[I] := 0;
  For I := 0 To 31 Do M[8 + I] := H^[I];
  For I := 0 To 31 Do M[40 + I] := Db[DbLen - 32 + I];
  Sha256(@M, 72, T);
  RsaVerifyPss := SameBytes(@T, @Em[DbLen], 32);
End;

{ --- cle privee RSA (PKCS #1 ou PKCS #8 non chiffre) --- }

Var
  RkN, RkE, RkD, RkP, RkQ, RkDp, RkDq, RkQi : TBuf;
  RkOk : Boolean;
  RkBits : LongInt;

{ en-tete DER en O (borne E) ; rend Faux si invalide }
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
    For I := 0 To K - 1 Do L := (L Shl 8) Or P^[O + 2 + I];
    Hl := 2 + K;
  End;
  If O + Hl + L > E Then Exit;
  Len := L;
  DerAt := True;
End;

{ entier DER (sans les zeros de tete) copie dans B }
Function DerInt(P : PBytes; Var O : LongInt; E : LongInt; Var B : TBuf) : Boolean;
Var T, L, H, S : LongInt;
Begin
  DerInt := False;
  If Not DerAt(P, O, E, T, L, H) Or (T <> 2) Then Exit;
  S := O + H;
  While (L > 1) And (P^[S] = 0) Do
  Begin
    Inc(S); Dec(L);
  End;
  B.Len := 0;
  BufAddB(B, @P^[S], L);
  O := S + L;
  DerInt := True;
End;

{ bloc PEM Lbl (ou le premier si Lbl = '') de B -> Der }
Function PemBlock(Var B : TBuf; Lbl : String; Var Der : TBuf; Var Found : String) : Boolean;
Var K, S, E, J : LongInt; Ln : String;
Begin
  PemBlock := False;
  Found := '';
  K := 0;
  While K < B.Len Do
  Begin
    J := K;
    While (J < B.Len) And (B.P^[J] <> 10) Do Inc(J);
    Ln := Trim(BufStr(B, K, J - K));
    If (Copy(Ln, 1, 11) = '-----BEGIN ') And ((Lbl = '') Or (Ln = '-----BEGIN ' + Lbl + '-----')) Then
    Begin
      Found := Copy(Ln, 12, Length(Ln) - 16);
      S := J + 1;
      E := S;
      While E < B.Len Do
      Begin
        J := E;
        While (J < B.Len) And (B.P^[J] <> 10) Do Inc(J);
        Ln := Trim(BufStr(B, E, J - E));
        If Copy(Ln, 1, 9) = '-----END ' Then Break;
        E := J + 1;
      End;
      BufInit(Der);
      If Not BufGrow(Der, E - S + 4) Then Exit;
      Der.Len := B64Dec(@B.P^[S], E - S, Der.P, Der.Cap);
      PemBlock := Der.Len > 0;
      Exit;
    End;
    K := J + 1;
  End;
End;

Function RsaLoadKey(Name : String) : Boolean;
Var B, Der : TBuf; O, E, T, L, H : LongInt; Lbl : String; P : PBytes;
Begin
  RsaLoadKey := False;
  RkOk := False;
  RsErr := '';
  If Not ReadFileBuf(Name, B, 65536) Then
  Begin
    RsErr := 'fichier de cl'#130' illisible : ' + Name;
    Exit;
  End;
  If Not PemBlock(B, '', Der, Lbl) Then
  Begin
    BufFree(B);
    RsErr := 'aucune cl'#130' PEM dans ' + Name;
    Exit;
  End;
  BufFree(B);
  If (Lbl = 'ENCRYPTED PRIVATE KEY') Or (Pos('ENCRYPTED', Lbl) > 0) Then
  Begin
    BufFree(Der);
    RsErr := 'cl'#130' prot'#130'g'#130'e par une phrase de passe : non prise en charge (openssl rsa -in cle.pem ' +
             '-out cle2.pem)';
    Exit;
  End;
  P := Der.P;
  O := 0; E := Der.Len;
  If Not DerAt(P, O, E, T, L, H) Or (T <> $30) Then
  Begin
    BufFree(Der);
    RsErr := 'cl'#130' illisible (DER)';
    Exit;
  End;
  O := O + H; E := O + L;
  If Lbl = 'PRIVATE KEY' Then
  Begin
    { PKCS #8 : version, algorithme, OCTET STRING (RSAPrivateKey) }
    If Not DerAt(P, O, E, T, L, H) Or (T <> 2) Then Exit;
    O := O + H + L;
    If Not DerAt(P, O, E, T, L, H) Or (T <> $30) Then Exit;
    If (L < 11) Or (P^[O + H + 2] <> $2A) Or (P^[O + H + 10] <> 1) Then
    Begin
      BufFree(Der);
      RsErr := 'la cl'#130' n''est pas une cl'#130' RSA';
      Exit;
    End;
    O := O + H + L;
    If Not DerAt(P, O, E, T, L, H) Or (T <> 4) Then Exit;
    O := O + H; E := O + L;
    If Not DerAt(P, O, E, T, L, H) Or (T <> $30) Then Exit;
    O := O + H; E := O + L;
  End
  Else If Lbl <> 'RSA PRIVATE KEY' Then
  Begin
    BufFree(Der);
    RsErr := 'type de cl'#130' non pris en charge : ' + Lbl;
    Exit;
  End;
  { RSAPrivateKey : version, n, e, d, p, q, dp, dq, qinv }
  If Not DerAt(P, O, E, T, L, H) Or (T <> 2) Then Exit;
  O := O + H + L;
  BufInit(RkN); BufInit(RkE); BufInit(RkD); BufInit(RkP); BufInit(RkQ); BufInit(RkDp); BufInit(RkDq); BufInit(RkQi);
  If DerInt(P, O, E, RkN) And DerInt(P, O, E, RkE) And DerInt(P, O, E, RkD) And DerInt(P, O, E, RkP) And
     DerInt(P, O, E, RkQ) And DerInt(P, O, E, RkDp) And DerInt(P, O, E, RkDq) And DerInt(P, O, E, RkQi) Then
  Begin
    RkBits := RkN.Len * 8;
    RkOk := (RkN.Len >= 256) And (RkN.Len <= 512);
    If Not RkOk Then RsErr := 'cl'#130' RSA de 2 048 '#133' 4 096 bits attendue';
  End
  Else RsErr := 'cl'#130' RSA incompl'#138'te';
  BufFree(Der);
  RsaLoadKey := RkOk;
End;

{ m = c^d mod n par les restes chinois : signature PKCS #1 v1.5 SHA-256 }
Var
  RsP, RsQ, RsM1, RsM2, RsH, RsT : TNum;
  RsMp, RsMq : TMont;

Function RsaSign(H : PBytes; Out_ : PBytes; Var K : LongInt) : Boolean;
Var Em, Chk : Array[0..511] Of Byte; Pre : Array[0..18] Of Byte; I, P, Nn : LongInt;
Begin
  RsaSign := False;
  If Not RkOk Then Exit;
  K := RkN.Len;
  Nn := DigestPrefix(1, True, Pre);
  P := K - 32 - Nn;
  Em[0] := 0; Em[1] := 1;
  For I := 2 To P - 2 Do Em[I] := $FF;
  Em[P - 1] := 0;
  For I := 0 To Nn - 1 Do Em[P + I] := Pre[I];
  For I := 0 To 31 Do Em[P + Nn + I] := H^[I];
  NumFromBE(NumC, @Em, K, 0);                 { message }
  NumFromBE(RsP, RkP.P, RkP.Len, 0);
  NumFromBE(RsQ, RkQ.P, RkQ.Len, 0);
  { m1 = c^dp mod p ; m2 = c^dq mod q }
  MontInit(RsMp, RsP);
  NumMod(RsT, NumC, RsP);
  ModExp(RsM1, RsT, RkDp.P, RkDp.Len, RsMp);
  MontInit(RsMq, RsQ);
  NumMod(RsT, NumC, RsQ);
  ModExp(RsM2, RsT, RkDq.P, RkDq.Len, RsMq);
  { h = qinv (m1 - m2) mod p }
  NumMod(RsT, RsM2, RsP);
  RsM1.D[RsM1.N] := 0;
  RsM1.N := RsP.N + 1;
  If NumCmp(RsM1, RsT) < 0 Then NumAddIn(RsM1, RsP);
  NumSubIn(RsM1, RsT);
  NumMod(RsH, RsM1, RsP);
  NumFromBE(RsT, RkQi.P, RkQi.Len, RsP.N);
  NumMod(NumA, RsT, RsP);
  MontMul(RsT, RsH, NumA, RsMp);
  MontMul(RsH, RsT, RsMp.R2, RsMp);
  { m = m2 + h q }
  NumMul(RsT, RsH, RsQ);
  RsT.N := MinI(BL, (K * 8 + 14) Div 15 + 1);
  RsM2.N := RsT.N;
  For I := RsQ.N To RsT.N - 1 Do RsM2.D[I] := 0;
  NumAddIn(RsT, RsM2);
  NumToBE(RsT, Out_, K);
  { verification de la signature (protection contre une faute de calcul) }
  If Not RsaPublic(RkN.P, RkN.Len, RkE.P, RkE.Len, Out_, K, @Chk, I) Then Exit;
  For I := 0 To K - 1 Do
    If Chk[I] <> Em[I] Then Exit;
  FillChar(Em, SizeOf(Em), 0);
  RsaSign := True;
End;

{ cle publique DER (SubjectPublicKeyInfo) de la cle chargee }
Procedure RsaPubDer(Var Out_ : TBuf);
Var S, I, B : TBuf;
  Procedure Hdr(Var X : TBuf; Tag, L : LongInt);
  Begin
    BufAddC(X, Tag);
    If L < 128 Then BufAddC(X, L)
    Else If L < 256 Then
    Begin
      BufAddC(X, $81); BufAddC(X, L);
    End
    Else
    Begin
      BufAddC(X, $82); BufAddC(X, L Shr 8); BufAddC(X, L And 255);
    End;
  End;
  Procedure IntOf(Var X : TBuf; Var V : TBuf);
  Begin
    If (V.P^[0] And $80) <> 0 Then
    Begin
      Hdr(X, 2, V.Len + 1); BufAddC(X, 0);
    End
    Else Hdr(X, 2, V.Len);
    BufAddB(X, V.P, V.Len);
  End;
Begin
  BufInit(S); BufInit(I); BufInit(B);
  IntOf(I, RkN); IntOf(I, RkE);
  Hdr(B, $30, I.Len); BufAddB(B, I.P, I.Len);
  I.Len := 0;
  BufAddC(I, 0); BufAddB(I, B.P, B.Len);
  B.Len := 0;
  Hdr(B, 3, I.Len); BufAddB(B, I.P, I.Len);
  BufAdd(S, #$30#$0D#$06#$09#$2A#$86#$48#$86#$F7#$0D#$01#$01#$01#$05);
  BufAddC(S, 0);
  BufAddB(S, B.P, B.Len);
  BufInit(Out_);
  Hdr(Out_, $30, S.Len); BufAddB(Out_, S.P, S.Len);
  BufFree(S); BufFree(I); BufFree(B);
End;

{ empreinte de la cle d'API (MD5 de la cle publique DER, xx:xx:...) }
Function RsaFingerprint : String;
Var D : TBuf; H : TB16; S : String; K : LongInt;
Begin
  RsaPubDer(D);
  Md5(D.P, D.Len, H);
  BufFree(D);
  S := '';
  For K := 0 To 15 Do
  Begin
    If K > 0 Then S := S + ':';
    S := S + LoStr(HexB(H[K]));
  End;
  RsaFingerprint := S;
End;

{ --- certificats X.509 --- }

Const
  MaxCerts = 10;

Type
  TCert = Record
    P : PBytes;                    { le certificat (DER) }
    L : LongInt;
    TbsO, TbsL : LongInt;          { TBSCertificate complet (en-tete compris) }
    SigAlg : LongInt;              { 1 sha256RSA, 2 sha384RSA, 3 sha512RSA, 9 PSS, 0 autre }
    SigO, SigL : LongInt;
    IssO, IssL, SubO, SubL : LongInt;
    DayFrom, DayTo : LongInt;      { jours depuis 1970 }
    KeyRsa : Boolean;
    NO, NL, EO, EL : LongInt;
    IsCA : Boolean;
    SanO, SanL : LongInt;          { valeur de subjectAltName }
  End;

Var
  Certs : Array[0..MaxCerts - 1] Of TCert;
  NCerts : LongInt;
  CertErr : String;
  { autorites ajoutees (SET MIGTOOLS_CA=fichier.pem) }
  ExtraCa : Array[0..7] Of TCert;
  ExtraBuf : Array[0..7] Of TBuf;
  NExtra : LongInt;
  ExtraLoaded : Boolean;

{ OID (contenu) en O, longueur L : compare a la liste d'octets hexadecimaux }
Function OidIs(P : PBytes; O, L : LongInt; Const Hx : String) : Boolean;
Var K : LongInt;
Begin
  OidIs := False;
  If Length(Hx) <> L * 2 Then Exit;
  For K := 0 To L - 1 Do
    If HexB(P^[O + K]) <> Copy(Hx, K * 2 + 1, 2) Then Exit;
  OidIs := True;
End;

{ date ASN.1 (UTCTime 17h ou GeneralizedTime 18h) en jours }
Function DerDays(P : PBytes; O, L, T : LongInt) : LongInt;
Var Y, Mo, D, K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To L - 1 Do S := S + Chr(P^[O + K]);
  If T = $17 Then
  Begin
    Y := SVal(Copy(S, 1, 2), 0);
    If Y < 50 Then Y := Y + 2000 Else Y := Y + 1900;
    Delete(S, 1, 2);
  End
  Else
  Begin
    Y := SVal(Copy(S, 1, 4), 0);
    Delete(S, 1, 4);
  End;
  Mo := SVal(Copy(S, 1, 2), 1); D := SVal(Copy(S, 3, 2), 1);
  DerDays := DaysFrom(Y, Mo, D);
End;

{ analyse d'un certificat ; rend Faux s'il est illisible }
Function CertParse(Var C : TCert; P : PBytes; L : LongInt) : Boolean;
Var O, E, T, Ln, H, Te, O2, E2, To_, Tl, Th, K, Tv, Lv, Hv, Vo, T2, L2, H2, Xe, Xt, Xl, Xh, Xo : LongInt;
Begin
  CertParse := False;
  C.P := P; C.L := L;
  C.SigAlg := 0; C.KeyRsa := False; C.IsCA := False; C.SanO := 0; C.SanL := 0;
  If Not DerAt(P, 0, L, T, Ln, H) Or (T <> $30) Then Exit;
  O := H; E := H + Ln;
  { TBSCertificate }
  If Not DerAt(P, O, E, T, Ln, H) Or (T <> $30) Then Exit;
  C.TbsO := O; C.TbsL := H + Ln;
  Te := O + H + Ln;
  O2 := O + H;
  { algorithme de signature }
  O := Te;
  If Not DerAt(P, O, E, T, Ln, H) Or (T <> $30) Then Exit;
  If DerAt(P, O + H, O + H + Ln, Tv, Lv, Hv) And (Tv = 6) Then
  Begin
    If OidIs(P, O + H + Hv, Lv, '2A864886F70D01010B') Then C.SigAlg := 1
    Else If OidIs(P, O + H + Hv, Lv, '2A864886F70D01010C') Then C.SigAlg := 2
    Else If OidIs(P, O + H + Hv, Lv, '2A864886F70D01010D') Then C.SigAlg := 3
    Else If OidIs(P, O + H + Hv, Lv, '2A864886F70D01010A') Then C.SigAlg := 9;
  End;
  O := O + H + Ln;
  If Not DerAt(P, O, E, T, Ln, H) Or (T <> 3) Or (Ln < 2) Then Exit;
  C.SigO := O + H + 1; C.SigL := Ln - 1;
  { champs du TBSCertificate }
  O := O2; E2 := Te;
  If Not DerAt(P, O, E2, T, Ln, H) Then Exit;
  If T = $A0 Then
  Begin
    O := O + H + Ln;
    If Not DerAt(P, O, E2, T, Ln, H) Then Exit;
  End;
  O := O + H + Ln;                                      { numero de serie }
  If Not DerAt(P, O, E2, T, Ln, H) Then Exit;
  O := O + H + Ln;                                      { algorithme }
  If Not DerAt(P, O, E2, T, Ln, H) Or (T <> $30) Then Exit;
  C.IssO := O; C.IssL := H + Ln;
  O := O + H + Ln;
  If Not DerAt(P, O, E2, T, Ln, H) Or (T <> $30) Then Exit;      { validite }
  To_ := O + H;
  If Not DerAt(P, To_, O + H + Ln, Tv, Lv, Hv) Then Exit;
  C.DayFrom := DerDays(P, To_ + Hv, Lv, Tv);
  To_ := To_ + Hv + Lv;
  If Not DerAt(P, To_, O + H + Ln, Tv, Lv, Hv) Then Exit;
  C.DayTo := DerDays(P, To_ + Hv, Lv, Tv);
  O := O + H + Ln;
  If Not DerAt(P, O, E2, T, Ln, H) Or (T <> $30) Then Exit;
  C.SubO := O; C.SubL := H + Ln;
  O := O + H + Ln;
  { cle publique }
  If Not DerAt(P, O, E2, T, Ln, H) Or (T <> $30) Then Exit;
  To_ := O + H; Tl := O + H + Ln;
  If DerAt(P, To_, Tl, Tv, Lv, Hv) And (Tv = $30) Then
  Begin
    If DerAt(P, To_ + Hv, To_ + Hv + Lv, T, K, Th) And (T = 6) And OidIs(P, To_ + Hv + Th, K, '2A864886F70D010101') Then
    Begin
      To_ := To_ + Hv + Lv;
      If DerAt(P, To_, Tl, Tv, Lv, Hv) And (Tv = 3) Then
      Begin
        To_ := To_ + Hv + 1;
        If DerAt(P, To_, Tl, Tv, Lv, Hv) And (Tv = $30) Then
        Begin
          To_ := To_ + Hv;
          If DerAt(P, To_, Tl, Tv, Lv, Hv) And (Tv = 2) Then
          Begin
            C.NO := To_ + Hv; C.NL := Lv;
            To_ := To_ + Hv + Lv;
            If DerAt(P, To_, Tl, Tv, Lv, Hv) And (Tv = 2) Then
            Begin
              C.EO := To_ + Hv; C.EL := Lv;
              C.KeyRsa := True;
            End;
          End;
        End;
      End;
    End;
  End;
  O := O + H + Ln;
  { extensions [3] }
  While O < E2 Do
  Begin
    If Not DerAt(P, O, E2, T, Ln, H) Then Exit;
    If T = $A3 Then
    Begin
      To_ := O + H;
      If DerAt(P, To_, O + H + Ln, Tv, Lv, Hv) And (Tv = $30) Then
      Begin
        Tl := To_ + Hv + Lv;
        To_ := To_ + Hv;
        While To_ < Tl Do
        Begin
          If Not DerAt(P, To_, Tl, Tv, Lv, Hv) Or (Tv <> $30) Then Break;
          { extension : OID, critique ?, OCTET STRING }
          K := To_ + Hv;
          Xe := To_ + Hv + Lv;
          If DerAt(P, K, Xe, Xt, Xl, Xh) And (Xt = 6) Then
          Begin
            O2 := K + Xh; Xo := Xl;
            K := K + Xh + Xl;
            If DerAt(P, K, Xe, Xt, Xl, Xh) And (Xt = 1) Then K := K + Xh + Xl;
            If DerAt(P, K, Xe, Xt, Xl, Xh) And (Xt = 4) Then
            Begin
              Vo := K + Xh;
              If OidIs(P, O2, Xo, '551D11') Then
              Begin
                C.SanO := Vo; C.SanL := Xl;
              End
              Else If OidIs(P, O2, Xo, '551D13') Then
              Begin
                { basicConstraints : SEQUENCE ( cA BOOLEAN, pathLen ) }
                If DerAt(P, Vo, Vo + Xl, T2, L2, H2) And (T2 = $30) And (L2 >= 3) Then
                  C.IsCA := (P^[Vo + H2] = 1) And (P^[Vo + H2 + 2] <> 0);
              End;
            End;
          End;
          To_ := Xe;
        End;
      End;
    End;
    O := O + H + Ln;
  End;
  CertParse := True;
End;

{ nom commun (CN) d'un nom DER, pour les messages }
Function NameCN(P : PBytes; O, L : LongInt) : String;
Var K : LongInt; S : String;
Begin
  NameCN := '?';
  For K := O To O + L - 5 Do
    If (P^[K] = 6) And (P^[K + 1] = 3) And (P^[K + 2] = $55) And (P^[K + 3] = 4) And (P^[K + 4] = 3) Then
    Begin
      S := '';
      If K + 6 < O + L Then
      Begin
        S[0] := Chr(MinI(P^[K + 6], 60));
        Move(P^[K + 7], S[1], Length(S));
        S[Length(S) + 1] := #0;
      End;
      NameCN := S;
      Exit;
    End;
End;

Function SameName(A : PBytes; AO, AL : LongInt; B : PBytes; BO, BL : LongInt) : Boolean;
Var K : LongInt;
Begin
  SameName := False;
  If AL <> BL Then Exit;
  For K := 0 To AL - 1 Do
    If A^[AO + K] <> B^[BO + K] Then Exit;
  SameName := True;
End;

{ la signature du certificat C est-elle faite par la cle (N, E) ? }
Function CertSignedBy(Var C : TCert; NP : PBytes; NL : LongInt; EP : PBytes; EL : LongInt) : Boolean;
Var H : TB64; HL : LongInt;
Begin
  CertSignedBy := False;
  If (C.SigAlg < 1) Or (C.SigAlg > 3) Then Exit;
  HL := HashOf(C.SigAlg, @C.P^[C.TbsO], C.TbsL, H);
  CertSignedBy := RsaVerifyPkcs1(NP, NL, EP, EL, @C.P^[C.SigO], C.SigL, C.SigAlg, @H, HL);
End;

{ nom d'hote dans subjectAltName (dNSName, joker * sur la premiere etiquette) }
Function CertHostOk(Var C : TCert; Host : String) : Boolean;
Var O, E, T, L, H, K : LongInt; S, Rest : String;
Begin
  CertHostOk := False;
  If C.SanL = 0 Then Exit;
  Host := LoStr(Host);
  O := C.SanO; E := C.SanO + C.SanL;
  If Not DerAt(C.P, O, E, T, L, H) Or (T <> $30) Then Exit;
  O := O + H;
  While O < E Do
  Begin
    If Not DerAt(C.P, O, E, T, L, H) Then Exit;
    If (T = $82) And (L < 250) Then
    Begin
      S[0] := Chr(L);
      Move(C.P^[O + H], S[1], L);
      S[L + 1] := #0;
      S := LoStr(S);
      If S = Host Then
      Begin
        CertHostOk := True;
        Exit;
      End;
      If (Copy(S, 1, 2) = '*.') Then
      Begin
        K := Pos('.', Host);
        If K > 1 Then
        Begin
          Rest := Copy(Host, K, 255);
          If Rest = Copy(S, 2, 255) Then
          Begin
            CertHostOk := True;
            Exit;
          End;
        End;
      End;
    End;
    O := O + H + L;
  End;
End;

{ autorites de SET MIGTOOLS_CA (PEM, plusieurs certificats) }
Procedure LoadExtraCa;
Var B, D : TBuf; Lbl, Name : String; K, Start : LongInt;
Begin
  If ExtraLoaded Then Exit;
  ExtraLoaded := True;
  NExtra := 0;
  Name := PEnv('MIGTOOLS_CA');
  If Name = '' Then Exit;
  If Not ReadFileBuf(Name, B, 1048576) Then Exit;
  Start := 0;
  While NExtra < 8 Do
  Begin
    { chercher le bloc suivant a partir de Start }
    K := Start;
    While (K < B.Len - 27) And Not ((B.P^[K] = Ord('-')) And (BufStr(B, K, 27) = '-----BEGIN CERTIFICATE-----')) Do
      Inc(K);
    If K >= B.Len - 27 Then Break;
    D.Len := B.Len - K;
    D.P := @B.P^[K]; D.Cap := D.Len;
    If Not PemBlock(D, 'CERTIFICATE', ExtraBuf[NExtra], Lbl) Then Break;
    If CertParse(ExtraCa[NExtra], ExtraBuf[NExtra].P, ExtraBuf[NExtra].Len) And ExtraCa[NExtra].KeyRsa Then
      Inc(NExtra);
    Start := K + 27;
  End;
  BufFree(B);
End;

{ verifier la chaine Certs[0..NCerts-1] pour Host ; rend '' si elle est bonne }
Var VDebug : Boolean;

{ la signature de Certs[I] est-elle faite par une racine (incluse ou
  ajoutee) ? }
Function ChainRootOk(I : LongInt) : Boolean;
Var R : LongInt;
Begin
  ChainRootOk := True;
  For R := 0 To NRoots - 1 Do
    If SameName(Certs[I].P, Certs[I].IssO, Certs[I].IssL, @RootData, RootOfs[R], RootSubjN[R]) Then
      If CertSignedBy(Certs[I], @RootData[RootOfs[R] + RootSubjN[R]], RootModN[R],
                      @RootData[RootOfs[R] + RootSubjN[R] + RootModN[R]], RootExpN[R]) Then
        Exit;
  For R := 0 To NExtra - 1 Do
    If SameName(Certs[I].P, Certs[I].IssO, Certs[I].IssL, ExtraCa[R].P, ExtraCa[R].SubO, ExtraCa[R].SubL) Then
      If CertSignedBy(Certs[I], @ExtraCa[R].P^[ExtraCa[R].NO], ExtraCa[R].NL, @ExtraCa[R].P^[ExtraCa[R].EO],
                      ExtraCa[R].EL) Then
        Exit;
  ChainRootOk := False;
End;

{ indice de l'intermediaire de la chaine qui a signe Certs[I], ou -1 }
Function ChainIssuer(I : LongInt) : LongInt;
Var J : LongInt;
Begin
  ChainIssuer := -1;
  For J := 0 To NCerts - 1 Do
    If J <> I Then
      If Certs[J].KeyRsa Then
        If Certs[J].IsCA Then
          If SameName(Certs[I].P, Certs[I].IssO, Certs[I].IssL, Certs[J].P, Certs[J].SubO, Certs[J].SubL) Then
            If CertSignedBy(Certs[I], @Certs[J].P^[Certs[J].NO], Certs[J].NL, @Certs[J].P^[Certs[J].EO], Certs[J].EL) Then
            Begin
              ChainIssuer := J;
              Exit;
            End;
End;

{ verification de la chaine du serveur ; rend '' si elle est bonne, sinon
  la raison (boucle While et resultat local : OS2PC) }
Function VerifyChain(Host : String) : String;
Var I, J, Depth, Today : LongInt; Res : String; Done : Boolean;
Begin
  Res := '';
  Done := False;
  LoadExtraCa;
  If NCerts = 0 Then
  Begin
    Res := 'aucun certificat';
    Done := True;
  End;
  If Not Done Then
    If Not Certs[0].KeyRsa Then
    Begin
      Res := 'cl'#130' du serveur non RSA';
      Done := True;
    End;
  If Not Done Then
    If Not CertHostOk(Certs[0], Host) Then
    Begin
      Res := 'le certificat n''est pas celui de ' + Host + ' (' + NameCN(Certs[0].P, Certs[0].SubO, Certs[0].SubL) + ')';
      Done := True;
    End;
  Today := NowUtc Div 86400;
  I := 0;
  Depth := 0;
  While (Not Done) And (Depth <= 6) Do
  Begin
    { dates (un jour de tolerance : fuseau de l'horloge) }
    If (Today + 1 < Certs[I].DayFrom) Or (Today - 1 > Certs[I].DayTo) Then
    Begin
      Res := 'certificat expir'#130' ou pas encore valide : ' + NameCN(Certs[I].P, Certs[I].SubO, Certs[I].SubL) +
             ' (v'#130'rifiez la date de l''ordinateur)';
      Done := True;
    End
    Else If ChainRootOk(I) Then
      Done := True
    Else
    Begin
      J := ChainIssuer(I);
      If J < 0 Then
      Begin
        If (Certs[I].SigAlg < 1) Or (Certs[I].SigAlg > 3) Then
          Res := 'algorithme de signature non pris en charge : ' + NameCN(Certs[I].P, Certs[I].SubO, Certs[I].SubL)
        Else
          Res := 'autorit'#130' de certification inconnue : ' + NameCN(Certs[I].P, Certs[I].IssO, Certs[I].IssL) +
                 ' (SET MIGTOOLS_CA=fichier.pem pour l''ajouter)';
        Done := True;
      End
      Else I := J;
    End;
    Inc(Depth);
  End;
  If Not Done Then Res := 'cha'#140'ne de certificats trop longue';
  If VDebug Then WriteLn('VC: niveaux ', Depth, ', resultat [', Res, ']');
  VerifyChain := Res;
End;
{ ==================================================================== }
{ Source de l'image : disque d'OS/2-0 (secteur par secteur) ou disque    }
{ neuf construit en memoire (secteur d'amorce, zone d'amorcage, volume   }
{ HPFS) a partir des fichiers choisis                                    }
{ ==================================================================== }

Procedure JobLog(S : String); Forward;

Const
  { contenu }
  CtAll = 0; CtSystem = 1; CtWeb = 2;
  { disque construit (comme INSTALL) }
  FirstLba = 8192;
  HBand = 16384;              { 8 Mo par bande, 4 secteurs de bitmap }
  HMaxBands = 256;            { 2 Go par volume HPFS (HPFS.IFS) }
  HDnSize = 2048;
  HDnHdr = 20;
  MaxNodes = 8000;
  MaxExt = 24000;
  MaxMeta = 24000;
  MaxData = 24000;
  MaxMem = 8;

  { secteur d'amorce principal : code de KERNEL/HDBOOT.ASM (celui d'INSTALL.EXE) }
  MbrCode : Array[0..445] Of Byte = (
    $FA, $31, $C0, $8E, $D8, $8E, $C0, $8E, $D0, $BC, $00, $7C, $FB, $FC, $88, $16, $93, $7D, $BE, $31,
    $7D, $E8, $04, $01, $BE, $BE, $7D, $B9, $04, $00, $F6, $04, $80, $75, $0B, $83, $C6, $10, $E2, $F6,
    $BE, $39, $7D, $E9, $FD, $00, $66, $8B, $44, $08, $66, $A3, $38, $05, $66, $8B, $44, $0C, $66, $A3,
    $3C, $05, $B4, $41, $BB, $AA, $55, $8A, $16, $93, $7D, $CD, $13, $72, $06, $81, $FB, $55, $AA, $74,
    $06, $BE, $51, $7D, $E9, $D4, $00, $C7, $06, $96, $7D, $01, $00, $C7, $06, $98, $7D, $00, $00, $C7,
    $06, $9A, $7D, $00, $10, $66, $C7, $06, $9C, $7D, $01, $00, $00, $00, $E8, $94, $00, $1E, $B8, $00,
    $10, $8E, $D8, $66, $81, $3E, $00, $00, $4F, $53, $32, $30, $75, $7D, $66, $81, $3E, $04, $00, $42,
    $4F, $4F, $54, $75, $72, $66, $A1, $20, $00, $66, $8B, $1E, $24, $00, $1F, $66, $A3, $0C, $05, $66,
    $89, $1E, $10, $05, $66, $A3, $9C, $7D, $66, $81, $C3, $FF, $01, $00, $00, $66, $C1, $EB, $09, $66,
    $83, $FB, $7F, $76, $03, $BB, $7F, $00, $89, $1E, $96, $7D, $C7, $06, $98, $7D, $00, $00, $C7, $06,
    $9A, $7D, $00, $20, $E8, $3A, $00, $C7, $06, $00, $05, $4F, $42, $A0, $93, $7D, $A2, $02, $05, $C6,
    $06, $03, $05, $00, $66, $C7, $06, $04, $05, $01, $00, $00, $00, $66, $C7, $06, $08, $05, $00, $02,
    $00, $00, $C7, $06, $34, $05, $48, $44, $8A, $16, $93, $7D, $30, $F6, $EA, $00, $00, $00, $20, $1F,
    $BE, $69, $7D, $EB, $22, $BE, $94, $7D, $8A, $16, $93, $7D, $B4, $42, $CD, $13, $72, $01, $C3, $BE,
    $81, $7D, $EB, $0F, $AC, $08, $C0, $74, $09, $B4, $0E, $BB, $07, $00, $CD, $10, $EB, $F2, $C3, $E8,
    $EE, $FF, $F4, $EB, $FD, $4F, $53, $2F, $32, $2D, $30, $20, $00, $50, $61, $73, $20, $64, $65, $20,
    $70, $61, $72, $74, $69, $74, $69, $6F, $6E, $20, $61, $63, $74, $69, $76, $65, $00, $49, $4E, $54,
    $20, $31, $33, $68, $20, $65, $74, $65, $6E, $64, $75, $65, $20, $61, $62, $73, $65, $6E, $74, $65,
    $00, $5A, $6F, $6E, $65, $20, $64, $27, $61, $6D, $6F, $72, $63, $61, $67, $65, $20, $61, $62, $73,
    $65, $6E, $74, $65, $00, $45, $72, $72, $65, $75, $72, $20, $64, $65, $20, $6C, $65, $63, $74, $75,
    $72, $65, $00, $00, $10, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00,
    $00, $00, $00, $00, $00, $00);

Type
  TName = String[254];
  TNameArr = Array[0..MaxNodes - 1] Of TName;
  PNameArr = ^TNameArr;
  TBufArr = Array[0..MaxMeta - 1] Of PBytes;
  PBufArr = ^TBufArr;

Var
  { reglages de la source }
  SrcMode : LongInt;          { 0 : disque d'OS/2-0 ; 1 : disque construit }
  SrcTotSec : LongInt;        { taille du disque virtuel (secteurs) }
  SrcDisk, SrcDiskSec : LongInt;
  SrcRoot : String;           { C:\ (OS/2-0) ou MIG_ROOT (essais) }
  SrcErr : String;
  SrcUsedMb : LongInt;        { donnees a copier (Mo) }
  { arbre des fichiers }
  NCount : LongInt;
  NName : PNameArr;
  NParent, NSize, NTime, NAttr, NFnode, NExt, NExtN, NRootDn, NMem, NAnode : PLongs;
  { extensions des fichiers : secteur du fichier, longueur, secteur du volume }
  ExCount : LongInt;
  ExF, ExL, ExD : PLongs;
  { morceaux du disque en memoire (secteur absolu, nombre, octets) }
  MCount : LongInt;
  MSec, MN : PLongs;
  MP : PBufArr;
  { morceaux du disque lus dans un fichier (secteur absolu, nombre,
    noeud, decalage dans le fichier en secteurs) ; noeud < 0 : fichier
    d'amorcage -1 - k }
  DCount : LongInt;
  DSec, DN, DNode, DOff : PLongs;
  BootPath : Array[0..2] Of String;
  { fichiers produits en memoire (CONFIG.SYS) }
  MemCount : LongInt;
  MemBuf : Array[0..MaxMem - 1] Of TBuf;
  { volume HPFS }
  HTot, HNB, HNDir, HDirStart, HDirEnd, HCursor, HDnNext, HPart : LongInt;
  HBmp : PBytes;               { bitmaps des bandes (2048 octets chacune) }
  HDirBmp : Array[0..2047] Of Byte;
  HUpper : Array[0..255] Of Byte;
  HNow : LongInt;
  { lecture : fichier ouvert }
  RdNode, RdH : LongInt;

Procedure HInitUpper;
Var I : LongInt;
Begin
  For I := 0 To 255 Do HUpper[I] := I;
  For I := 97 To 122 Do HUpper[I] := I - 32;
  HUpper[129] := 154; HUpper[130] := 144; HUpper[131] := 182; HUpper[132] := 142;
  HUpper[133] := 183; HUpper[134] := 143; HUpper[135] := 128; HUpper[136] := 210;
  HUpper[137] := 211; HUpper[138] := 212; HUpper[139] := 216; HUpper[140] := 215;
  HUpper[141] := 222; HUpper[145] := 146; HUpper[147] := 226; HUpper[148] := 153;
  HUpper[149] := 227; HUpper[150] := 234; HUpper[151] := 235; HUpper[155] := 157;
  HUpper[160] := 181; HUpper[161] := 214; HUpper[162] := 224; HUpper[163] := 233;
  HUpper[164] := 165; HUpper[198] := 199; HUpper[208] := 209; HUpper[213] := 73;
  HUpper[228] := 229; HUpper[231] := 232; HUpper[236] := 237;
End;

{ ordre des noms de HPFS (majuscules de la page 850, puis longueur) }
Function HCmp(Const A, B : TName) : LongInt;
Var I, N, C1, C2 : LongInt;
Begin
  HCmp := 0;
  N := MinI(Length(A), Length(B));
  For I := 1 To N Do
  Begin
    C1 := HUpper[Ord(A[I])]; C2 := HUpper[Ord(B[I])];
    If C1 <> C2 Then
    Begin
      If C1 < C2 Then HCmp := -1 Else HCmp := 1;
      Exit;
    End;
  End;
  If Length(A) < Length(B) Then HCmp := -1
  Else If Length(A) > Length(B) Then HCmp := 1;
End;

Function Is8x3(S : String) : Boolean;
Var I, P, C : LongInt; R : Boolean;
Begin
  R := True;
  P := 0;
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If S[I] = '.' Then
    Begin
      If P > 0 Then R := False;
      P := I;
    End
    Else If (C = 32) Or (C = 43) Or (C = 44) Or (C = 59) Or (C = 61) Or (C = 91) Or (C = 93) Then
      R := False;
  End;
  If P = 0 Then
  Begin
    If Length(S) > 8 Then R := False;
  End
  Else If (P = 1) Or (P > 9) Or (Length(S) - P > 3) Or (P = Length(S)) Then R := False;
  Is8x3 := R;
End;

{ --- memoire des tables --- }

Function SrcAlloc : Boolean;
Begin
  SrcAlloc := False;
  If NName = Nil Then
  Begin
    GetMem(NName, SizeOf(TNameArr));
    GetMem(NParent, MaxNodes * 4); GetMem(NSize, MaxNodes * 4); GetMem(NTime, MaxNodes * 4);
    GetMem(NAttr, MaxNodes * 4); GetMem(NFnode, MaxNodes * 4); GetMem(NExt, MaxNodes * 4);
    GetMem(NExtN, MaxNodes * 4); GetMem(NRootDn, MaxNodes * 4); GetMem(NMem, MaxNodes * 4);
    GetMem(NAnode, MaxNodes * 4);
    GetMem(ExF, MaxExt * 4); GetMem(ExL, MaxExt * 4); GetMem(ExD, MaxExt * 4);
    GetMem(MSec, MaxMeta * 4); GetMem(MN, MaxMeta * 4); GetMem(MP, SizeOf(TBufArr));
    GetMem(DSec, MaxData * 4); GetMem(DN, MaxData * 4); GetMem(DNode, MaxData * 4); GetMem(DOff, MaxData * 4);
    GetMem(HBmp, HMaxBands * 2048);
    If (NName = Nil) Or (HBmp = Nil) Or (DOff = Nil) Then Exit;
  End;
  SrcAlloc := True;
End;

Procedure SrcReset;
Var K : LongInt;
Begin
  For K := 0 To MCount - 1 Do
    If MP^[K] <> Nil Then FreeMem(MP^[K], MN^[K] * 512);
  MCount := 0; DCount := 0; NCount := 0; ExCount := 0;
  For K := 0 To MemCount - 1 Do BufFree(MemBuf[K]);
  MemCount := 0;
  If RdH > 0 Then PClose(RdH);
  RdH := 0; RdNode := -999;
  SrcErr := '';
End;

{ morceau en memoire de N secteurs au secteur absolu Sec (mis a zero) }
Function MetaAdd(Sec, N : LongInt) : PBytes;
Var P : PBytes;
Begin
  MetaAdd := Nil;
  If MCount >= MaxMeta Then
  Begin
    SrcErr := 'trop de structures (plus de ' + IStr(MaxMeta) + ')';
    Exit;
  End;
  GetMem(P, N * 512);
  If P = Nil Then
  Begin
    SrcErr := 'm'#130'moire insuffisante';
    Exit;
  End;
  Zero(P, N * 512);
  MSec^[MCount] := Sec; MN^[MCount] := N; MP^[MCount] := P;
  Inc(MCount);
  MetaAdd := P;
End;

Procedure DataAdd(Sec, N, Node, Off : LongInt);
Begin
  If DCount >= MaxData Then
  Begin
    SrcErr := 'trop de morceaux de fichiers';
    Exit;
  End;
  DSec^[DCount] := Sec; DN^[DCount] := N; DNode^[DCount] := Node; DOff^[DCount] := Off;
  Inc(DCount);
End;

{ tri des morceaux en memoire par secteur (tri par tas) }
Procedure MetaSort;
Var I, N, K : LongInt;
  Procedure Sw(A, B : LongInt);
  Var T : LongInt; Q : PBytes;
  Begin
    T := MSec^[A]; MSec^[A] := MSec^[B]; MSec^[B] := T;
    T := MN^[A]; MN^[A] := MN^[B]; MN^[B] := T;
    Q := MP^[A]; MP^[A] := MP^[B]; MP^[B] := Q;
  End;
  Procedure Down(I, N : LongInt);
  Var C : LongInt;
  Begin
    While I * 2 + 1 < N Do
    Begin
      C := I * 2 + 1;
      If (C + 1 < N) And (MSec^[C + 1] > MSec^[C]) Then Inc(C);
      If MSec^[I] >= MSec^[C] Then Exit;
      Sw(I, C);
      I := C;
    End;
  End;
Begin
  N := MCount;
  For I := N Div 2 - 1 DownTo 0 Do Down(I, N);
  For K := N - 1 DownTo 1 Do
  Begin
    Sw(0, K);
    Down(0, K);
  End;
End;

{ --- arbre des fichiers --- }

Function NodeAdd(Parent : LongInt; Const Name : String; IsDir : Boolean; Size, Time, Attr : LongInt) : LongInt;
Var K : LongInt;
Begin
  NodeAdd := -1;
  If NCount >= MaxNodes Then
  Begin
    SrcErr := 'trop de fichiers (plus de ' + IStr(MaxNodes) + ')';
    Exit;
  End;
  K := NCount;
  NName^[K] := Name; NParent^[K] := Parent; NSize^[K] := Size; NTime^[K] := Time;
  If IsDir Then NAttr^[K] := (Attr And $07) Or $10 Else NAttr^[K] := Attr And $27;
  If Not Is8x3(Name) Then NAttr^[K] := NAttr^[K] Or $40;
  NFnode^[K] := 0; NExt^[K] := 0; NExtN^[K] := 0; NRootDn^[K] := 0; NMem^[K] := -1; NAnode^[K] := 0;
  If Time = 0 Then NTime^[K] := HNow;
  Inc(NCount);
  NodeAdd := K;
End;

Function NodeIsDir(K : LongInt) : Boolean;
Begin
  NodeIsDir := (NAttr^[K] And $10) <> 0;
End;

{ chemin du fichier source du noeud K }
Function NodePath(K : LongInt) : String;
Var S : String;
Begin
  S := '';
  While K > 0 Do
  Begin
    If S = '' Then S := NName^[K] Else S := NName^[K] + '\' + S;
    K := NParent^[K];
  End;
  NodePath := SrcRoot + S;
End;

{ fichier produit en memoire }
Function NodeAddMem(Parent : LongInt; Const Name : String; Var B : TBuf) : LongInt;
Var K : LongInt;
Begin
  NodeAddMem := -1;
  If MemCount >= MaxMem Then Exit;
  K := NodeAdd(Parent, Name, False, B.Len, HNow, $20);
  If K < 0 Then Exit;
  MemBuf[MemCount] := B;
  NMem^[K] := MemCount;
  Inc(MemCount);
  NodeAddMem := K;
End;

{ --- choix des fichiers --- }

Function ExtOf(Const N : String) : String;
Var K : LongInt;
Begin
  ExtOf := '';
  For K := Length(N) DownTo 1 Do
    If N[K] = '.' Then
    Begin
      ExtOf := UpStr(Copy(N, K + 1, 10));
      Exit;
    End;
End;

Function InList(Const U, L : String) : Boolean;
Begin
  InList := Pos(' ' + U + ' ', ' ' + L + ' ') > 0;
End;

Const
  { jeux et loisirs (comme les choix d'INSTALL) }
  Games0 = 'KLONDIKE.EXE ECHECS.EXE MAHJONGG.EXE SUDOKU.EXE OTHELLO.EXE TILEMAN.EXE HEX2048.EXE BACKGAM.EXE POKER.EXE BILLARD.EXE CHECKERS.EXE YATHZEE.EXE BATTLE.EXE POWER4.EXE SOKOBAN.EXE BACCARAT.EXE';
  Games1 = 'HANOIS.EXE BABY.EXE 421.EXE CENTIPED.EXE ASTEROID.EXE BADUGI.EXE TTT.EXE BASEBALL.EXE EXCAVAT.EXE PINBALL.EXE BARBU.EXE BREAKOUT.EXE BATAILLE.EXE INVADERS.EXE FREECELL.EXE MISSILE.EXE';
  Games2 = 'L25.EXE BUBBLE.EXE BLACKJAK.EXE BLOX.EXE GOLF.EXE FROGGER.EXE HANGMAN.EXE LIGHTS.EXE LUNAR.EXE BOSTON.EXE CANNONBA.EXE BINGO.EXE CRAPS.EXE ROULETTE.EXE XIANGQI.EXE TTT3D.EXE';
  Games3 = 'PATIENCE.EXE PLOMBIER.EXE SOCCER.EXE 747.EXE ANAGRAM.EXE 1942.EXE KENO.EXE LODERUNN.EXE ARRAYP.EXE MARSIEN.EXE ASTROMAN.EXE REVES.EXE CROSSGEN.EXE GSODOKU.EXE MAKEMAZE.EXE FRACTAL.EXE';
  { (une seule chaine par constante : OS2PC ne garde que le premier
    morceau d'une constante concatenee) }
  MultiM = 'DIGAUDIO.EXE GLTEST.EXE MDM.DLL SBAUDIO.DLL ICHAUDIO.DLL ESAUDIO.DLL NOTATOR.EXE MP3PLAY.EXE OPENGL.DLL';
  { systeme minimal du Serveur Web (sans bureau) }
  WebExe = 'CMD.EXE CHKDSK.EXE ATTRIB.EXE MORE.EXE FIND.EXE SORT.EXE TREE.EXE XCOPY.EXE MODE.EXE MEM.EXE IFCONFIG.EXE IPCONFIG.EXE PING.EXE HOST.EXE NET.EXE WEBSRV.EXE';
  { extensions des fichiers du systeme }
  SysExt = 'EXE DLL IFS SYS DCP FLT ADD DMD HLP INF MSG FON ICO PAK C3D CFG RC';

Function WantSystem(Const N : String) : Boolean;
Var U, E : String;
Begin
  U := UpStr(N);
  E := ExtOf(U);
  WantSystem := False;
  { CARTOGRA.PAK (cartes d'exemple de Cartographium, CD d'installation
    seulement, deplie par INSTALL dans C:\CARTOGRA) : un exemple, comme
    les autres repertoires d'exemples que /CONTENT:SYSTEM ne copie pas ;
    il n'est ni recopie ni deplie (/CONTENT:ALL copie C:\CARTOGRA d'un
    systeme installe) }
  If (U = 'CONFIG.SYS') Or (U = 'OS2BOOT') Or (U = 'INSTALL.EXE') Or (U = 'CARTOGRA.PAK') Then Exit;
  If (U = 'OS2LDR') Or (U = 'OS2KRNL') Then
  Begin
    WantSystem := True;
    Exit;
  End;
  { tests separes (pas de longue suite de Or d'appels de fonction) }
  If Not InList(E, SysExt) Then Exit;
  If Copy(U, 1, 4) = 'TEST' Then Exit;
  If InList(U, Games0) Then Exit;
  If InList(U, Games1) Then Exit;
  If InList(U, Games2) Then Exit;
  If InList(U, Games3) Then Exit;
  If InList(U, MultiM) Then Exit;
  WantSystem := True;
End;

Function WantWeb(Const N : String) : Boolean;
Var U, E : String;
Begin
  U := UpStr(N);
  E := ExtOf(U);
  WantWeb := False;
  If (U = 'CONFIG.SYS') Or (U = 'OS2BOOT') Or (U = 'INSTALL.EXE') Or (Copy(U, 1, 4) = 'TEST') Then Exit;
  If (U = 'OS2LDR') Or (U = 'OS2KRNL') Then WantWeb := True
  Else If (E = 'DLL') Or (E = 'IFS') Or (E = 'SYS') Or (E = 'DCP') Or (E = 'FLT') Or (E = 'MSG') Then
    WantWeb := Not InList(U, MultiM)
  Else If E = 'EXE' Then WantWeb := InList(U, WebExe);
End;

{ dossiers sous la racine a copier en entier (Web : C:\WWW et les dossiers
  des sites qui sont sur C:) }
Var
  KeepDirs : Array[0..15] Of String[64];
  NKeep : LongInt;

Procedure KeepDir(D : String);
Var K : LongInt;
Begin
  D := UpStr(Trim(D));
  If (D = '') Or (Pos('\', D) > 0) Or (Pos(':', D) > 0) Then Exit;
  For K := 0 To NKeep - 1 Do
    If KeepDirs[K] = D Then Exit;
  If NKeep < 16 Then
  Begin
    KeepDirs[NKeep] := D;
    Inc(NKeep);
  End;
End;

Function IsKept(Const N : String) : Boolean;
Var K : LongInt; U : String;
Begin
  U := UpStr(N);
  IsKept := False;
  For K := 0 To NKeep - 1 Do
    If KeepDirs[K] = U Then IsKept := True;
End;

{ dossiers des sites du Serveur Web : chemins C:\xxx de WEBSRV.CFG }
Procedure WebSiteDirs;
Var B : TBuf; K, J : LongInt; L, U, D : String;
Begin
  KeepDir('WWW');
  If Not ReadFileBuf(SrcRoot + 'WWW\WEBSRV.CFG', B, 262144) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      U := UpStr(L);
      J := Pos('C:\', U);
      While J > 0 Do
      Begin
        D := '';
        J := J + 3;
        While (J <= Length(U)) And Not (U[J] In ['\', ';', ' ', '"', ',', '|', #9, #13]) Do
        Begin
          D := D + U[J]; Inc(J);
        End;
        If (J <= Length(U)) And (U[J] = '\') Then KeepDir(D);
        Delete(U, 1, J - 1);
        J := Pos('C:\', U);
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
End;

Var
  ScanKb : LongInt;
  ScanDebug : Boolean;

{ ajouter le contenu du dossier source Path sous le noeud Parent : le
  dossier est d'abord lu en entier (une recherche ouverte pendant une autre
  interromprait la premiere), puis les sous-dossiers sont parcourus }
Function ScanDir(Path : String; Parent, Depth : LongInt) : Boolean;
Var F : TFindRec; Ok : Boolean; K, First : LongInt;
Begin
  ScanDir := False;
  If Depth > 24 Then
  Begin
    SrcErr := 'dossiers trop imbriqu'#130's : ' + Path;
    Exit;
  End;
  First := NCount;
  Ok := PFindFirst(Path + '*', F);
  While Ok Do
  Begin
    If (F.Name <> '.') And (F.Name <> '..') And (F.Name <> '') Then
    Begin
      If (F.Attr And $10) <> 0 Then K := NodeAdd(Parent, F.Name, True, 0, F.Time, F.Attr)
      Else
      Begin
        K := NodeAdd(Parent, F.Name, False, F.Size, F.Time, F.Attr);
        ScanKb := ScanKb + (F.Size + 1023) Div 1024;
      End;
      If K < 0 Then
      Begin
        PFindClose(F);
        Exit;
      End;
    End;
    Ok := PFindNext(F);
  End;
  PFindClose(F);
  For K := First To NCount - 1 Do
    If (NParent^[K] = Parent) And NodeIsDir(K) Then
      If Not ScanDir(Path + NName^[K] + '\', K, Depth + 1) Then Exit;
  ScanDir := True;
End;

{ --- Bureau a distance (RDPSRV) sur le disque construit ---
  Etape 4 de l'assistant : serveur active par defaut pour AWS et OCI,
  compte et mot de passe choisis. Le mot de passe n'est ni enregistre ni
  ecrit sur le disque : seul son hachage NT (MD4 du mot de passe en
  UTF-16LE, ce que NTLM exige, comme la base SAM de Windows) va dans
  C:\RDPSRV\RDPSRV.USR, au format de RDPSRV (nom:hachage). Le certificat
  (RDPSRV.PEM) est cree au premier demarrage, donc propre a chaque
  ordinateur migre. }

Const
  RdpDefPort = 3389;
  Md4S : Array[0..11] Of Byte = (3, 7, 11, 19, 3, 5, 9, 13, 3, 9, 11, 15);
  Md4K2 : Array[0..15] Of Byte = (0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15);
  Md4K3 : Array[0..15] Of Byte = (0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15);

Var
  RdpOn : Boolean;                { serveur RDP active sur le disque construit }
  RdpTouched : Boolean;           { etape 4 deja lue : le choix de l'utilisateur est garde }
  RdpUser : String[20];
  RdpPort : LongInt;
  RdpHash : TB16;                 { hachage NT du mot de passe (le mot de passe est oublie) }
  RdpHashOk : Boolean;
  MkCloud, MkAws : Boolean;       { disque construit pour le nuage (OCI ou AWS), pour AWS }
  MkAli : Boolean;                { disque construit pour Alibaba Cloud (ECS) }
  JForCloud : LongInt;            { /FORCLOUD: fichier d'image prepare pour AWS (1), OCI (2) ou Alibaba Cloud (3) }

{ MD4 (RFC 1320) d'au plus 180 octets }
Procedure Md4Of(P : PBytes; N : LongInt; Var Out_ : TB16);
Var Bf : Array[0..255] Of Byte; M : Array[0..15] Of LongInt; H, X : Array[0..3] Of LongInt;
    Tot, Blk, I, T, A, B, Cc, D, F, G, S : LongInt;
Begin
  For I := 0 To 255 Do Bf[I] := 0;
  If N > 180 Then N := 180;
  For I := 0 To N - 1 Do Bf[I] := P^[I];
  Bf[N] := $80;
  Tot := ((N + 8) Div 64 + 1) * 64;
  Bf[Tot - 8] := (N Shl 3) And 255; Bf[Tot - 7] := (N Shr 5) And 255;
  H[0] := $67452301; H[1] := LongInt($EFCDAB89); H[2] := LongInt($98BADCFE); H[3] := $10325476;
  Blk := 0;
  While Blk < Tot Do
  Begin
    For I := 0 To 15 Do
      M[I] := Bf[Blk + I * 4] Or (Bf[Blk + I * 4 + 1] Shl 8) Or (Bf[Blk + I * 4 + 2] Shl 16) Or
              (Bf[Blk + I * 4 + 3] Shl 24);
    For I := 0 To 3 Do X[I] := H[I];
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
    End;
    For I := 0 To 3 Do H[I] := H[I] + X[I];
    Blk := Blk + 64;
  End;
  For I := 0 To 3 Do
  Begin
    Out_[I * 4] := H[I] And 255; Out_[I * 4 + 1] := (H[I] Shr 8) And 255;
    Out_[I * 4 + 2] := (H[I] Shr 16) And 255; Out_[I * 4 + 3] := Sr(H[I], 24) And 255;
  End;
  For I := 0 To 255 Do Bf[I] := 0;
End;

{ hachage NT : MD4 du mot de passe en UTF-16LE (code du caractere, comme
  RDPSRV) }
Procedure RdpNtHash(Const Pw : String; Var Out_ : TB16);
Var B : Array[0..179] Of Byte; I, N : LongInt;
Begin
  N := Length(Pw);
  If N > 64 Then N := 64;
  For I := 1 To N Do
  Begin
    B[(I - 1) * 2] := Ord(Pw[I]); B[(I - 1) * 2 + 1] := 0;
  End;
  Md4Of(@B, N * 2, Out_);
  For I := 0 To 179 Do B[I] := 0;
End;

{ memes regles que RDPSRV : nom de 1 a 20 caracteres (espaces permis, sans
  accents ni " / \ [ ] : ; | = , + * ? < > @) }
Function RdpUserOk(Const S : String) : Boolean;
Var K : LongInt; Ok, Vis : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 20);
  If Ok Then Ok := (S[1] <> ' ') And (S[Length(S)] <> ' ');
  Vis := False;
  For K := 1 To Length(S) Do
  Begin
    If (Ord(S[K]) < 32) Or (Ord(S[K]) > 126) Then Ok := False
    Else If Pos(S[K], '"/\[]:;|=,+*?<>@') > 0 Then Ok := False;
    If (S[K] <> ' ') And (S[K] <> '.') Then Vis := True;
  End;
  RdpUserOk := Ok And Vis;
End;

{ 8 a 64 caracteres, lettres et chiffres ; '' ou la raison du refus }
Function RdpPwProblem(Const S : String) : String;
Var K : LongInt; L, D : Boolean;
Begin
  RdpPwProblem := '';
  L := False; D := False;
  For K := 1 To Length(S) Do
  Begin
    If ((S[K] >= 'A') And (S[K] <= 'Z')) Or ((S[K] >= 'a') And (S[K] <= 'z')) Then L := True;
    If (S[K] >= '0') And (S[K] <= '9') Then D := True;
  End;
  If Length(S) < 8 Then RdpPwProblem := 'Le mot de passe doit avoir au moins 8 caract'#138'res.'
  Else If Length(S) > 64 Then RdpPwProblem := 'Le mot de passe est trop long (64 caract'#138'res au plus).'
  Else If Not (L And D) Then RdpPwProblem := 'Le mot de passe doit contenir des lettres et des chiffres.';
End;

{ le serveur RDP va-t-il sur le disque construit ? (pas sur le Serveur Web
  seul, sans bureau, ni sur la copie telle quelle du disque) }
Function RdpActive(Content : LongInt) : Boolean;
Begin
  RdpActive := RdpOn And RdpHashOk And (Content = CtSystem) And PExists(SrcRoot + 'RDPSRV.EXE');
End;

{ C:\RDPSRV\RDPSRV.USR et RDPSRV.CFG du disque construit }
Function RdpAddFiles : Boolean;
Var D, K : LongInt; B : TBuf;
Begin
  RdpAddFiles := False;
  D := -1;
  For K := 1 To NCount - 1 Do
    If (NParent^[K] = 0) And NodeIsDir(K) And (UpStr(NName^[K]) = 'RDPSRV') Then D := K;
  If D < 0 Then D := NodeAdd(0, 'RDPSRV', True, 0, HNow, $10);
  If D < 0 Then Exit;
  BufInit(B);
  BufAdd(B, '; comptes du Serveur Bureau a distance : nom:hachage NT (MD4)' + Crlf);
  BufAdd(B, '; cree par l''Outil de migration (le mot de passe n''est pas enregistre)' + Crlf);
  BufAdd(B, RdpUser + ':' + HexLo(@RdpHash, 16) + Crlf);
  If NodeAddMem(D, 'RDPSRV.USR', B) < 0 Then Exit;
  BufInit(B);
  BufAdd(B, '; Serveur Bureau a distance d''OS/2-0 (RDPSRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(RdpPort) + Crlf);
  BufAdd(B, 'IdleMinutes=0' + Crlf + 'MaxFailures=5' + Crlf + 'LockMinutes=5' + Crlf + 'ScanMs=80' + Crlf + 'Log=1' + Crlf);
  If NodeAddMem(D, 'RDPSRV.CFG', B) < 0 Then Exit;
  RdpAddFiles := True;
End;

{ --- Serveur SSH (SSHSRV) sur le disque construit ---
  Etape 5 de l'assistant : serveur active par defaut pour AWS, compte et
  mot de passe choisis. Le mot de passe n'est ni enregistre ni ecrit sur le
  disque : C:\SSHSRV\SSHSRV.USR recoit un PBKDF2-HMAC-SHA-256 sale (20000
  tours), au format de SSHSRV (nom:tours:sel:PBKDF2). La cle d'hote
  (SSHSRV.KEY) est creee au premier demarrage, donc propre a chaque
  ordinateur migre. }

Const
  SshDefPort = 22;
  SshIter = 20000;

Var
  SshOn : Boolean;                { serveur SSH active sur le disque construit }
  SshTouched : Boolean;           { etape 5 deja lue : le choix de l'utilisateur est garde }
  SshUser : String[32];
  SshPort : LongInt;
  SshSalt : TBlk;
  SshHash : TB32;                 { PBKDF2 du mot de passe (le mot de passe est oublie) }
  SshHashOk : Boolean;

{ PBKDF2-HMAC-SHA-256, un bloc de 32 octets (RFC 8018), comme SSHSRV }
Procedure SshPbkdf2(Const Pw : String; Salt : PBytes; Iter : LongInt; Var Out_ : TB32);
Var P : Array[0..67] Of Byte; B : Array[0..19] Of Byte; U, T : TB32; I, J, N : LongInt;
Begin
  N := Length(Pw);
  If N > 64 Then N := 64;
  For I := 1 To N Do P[I - 1] := Ord(Pw[I]);
  For I := 0 To 15 Do B[I] := Salt^[I];
  B[16] := 0; B[17] := 0; B[18] := 0; B[19] := 1;
  Hmac(@P, N, @B, 20, U);
  T := U;
  For I := 2 To Iter Do
  Begin
    Hmac(@P, N, @U, 32, U);
    For J := 0 To 31 Do T[J] := T[J] Xor U[J];
  End;
  Out_ := T;
  For I := 0 To 67 Do P[I] := 0;
  For J := 0 To 31 Do
  Begin
    U[J] := 0; T[J] := 0;
  End;
End;

{ nouveau sel aleatoire et hachage du mot de passe }
Procedure SshSetPassword(Const Pw : String);
Begin
  RandFill(@SshSalt, 16);
  SshPbkdf2(Pw, @SshSalt, SshIter, SshHash);
  SshHashOk := True;
End;

{ memes regles que SSHSRV : 1 a 32 caracteres, lettres sans accents,
  chiffres, . _ - ; commence par une lettre ou un chiffre }
Function SshUserOk(Const S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 32);
  For K := 1 To Length(S) Do
    If Not (((S[K] >= 'A') And (S[K] <= 'Z')) Or ((S[K] >= 'a') And (S[K] <= 'z')) Or
            ((S[K] >= '0') And (S[K] <= '9')) Or (S[K] = '.') Or (S[K] = '_') Or (S[K] = '-')) Then Ok := False;
  If Ok Then Ok := (S[1] <> '.') And (S[1] <> '_') And (S[1] <> '-');
  SshUserOk := Ok;
End;

{ le serveur SSH va-t-il sur le disque construit ? (systeme et composants
  de base seulement : il demarre avec le bureau) }
Function SshActive(Content : LongInt) : Boolean;
Begin
  SshActive := SshOn And SshHashOk And (Content = CtSystem) And PExists(SrcRoot + 'SSHSRV.EXE');
End;

{ C:\SSHSRV\SSHSRV.USR et SSHSRV.CFG du disque construit }
Function SshAddFiles : Boolean;
Var D, K : LongInt; B : TBuf;
Begin
  SshAddFiles := False;
  D := -1;
  For K := 1 To NCount - 1 Do
    If (NParent^[K] = 0) And NodeIsDir(K) And (UpStr(NName^[K]) = 'SSHSRV') Then D := K;
  If D < 0 Then D := NodeAdd(0, 'SSHSRV', True, 0, HNow, $10);
  If D < 0 Then Exit;
  BufInit(B);
  BufAdd(B, '; comptes du Serveur SSH : nom:tours:sel:PBKDF2-HMAC-SHA-256' + Crlf);
  BufAdd(B, '; cree par l''Outil de migration (le mot de passe n''est pas enregistre)' + Crlf);
  BufAdd(B, SshUser + ':' + IStr(SshIter) + ':' + HexLo(@SshSalt, 16) + ':' + HexLo(@SshHash, 32) + Crlf);
  If NodeAddMem(D, 'SSHSRV.USR', B) < 0 Then Exit;
  BufInit(B);
  BufAdd(B, '; Serveur SSH d''OS/2-0 (SSHSRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(SshPort) + Crlf);
  BufAdd(B, 'IdleMinutes=30' + Crlf + 'MaxFailures=5' + Crlf + 'LockMinutes=5' + Crlf + 'AuthTries=3' + Crlf +
            'LoginGrace=60' + Crlf + 'Shell=' + Crlf + 'Log=1' + Crlf);
  If NodeAddMem(D, 'SSHSRV.CFG', B) < 0 Then Exit;
  SshAddFiles := True;
End;

{ CONFIG.SYS du disque construit : reglages de l'actuel (langue, pays,
  clavier, reseau, affichage, fuseau) et choix du contenu }
Procedure MakeConfig(Content : LongInt; Var B : TBuf);
Var Cur : TBuf; K : LongInt; L, U : String; HasNtfs, Ram : Boolean;
  Procedure W(Const S : String);
  Begin
    BufAdd(B, S + Crlf);
  End;
Begin
  BufInit(B);
  HasNtfs := PExists(SrcRoot + 'NTFS.IFS');
  Ram := False;
  W('REM CONFIG.SYS de OS/2-0 (disque cr'#130#130' par l''Outil de migration)');
  If Content = CtWeb Then
  Begin
    W('REM Serveur Web seulement : pas de bureau ; WEBSRV.EXE /SERVICE d'#130'marre avec OS/2-0.');
    W('PROTSHELL=C:\CMD.EXE');
  End
  Else W('PROTSHELL=C:\PMSHELL.EXE');
  W('LIBPATH=.;C:\;');
  If ReadFileBuf(SrcRoot + 'CONFIG.SYS', Cur, 65536) Then
  Begin
    L := '';
    For K := 0 To Cur.Len Do
      If (K = Cur.Len) Or (Cur.P^[K] = 10) Then
      Begin
        U := UpStr(Trim(L));
        If (Pos('/RAMDISK', U) > 0) And (Copy(U, 1, 4) = 'IFS=') Then Ram := True;
        L := '';
      End
      Else If (Cur.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(Cur.P^[K]);
  End;
  If Ram Then W('IFS=C:\HPFS.IFS /CACHE:64 /AUTOCHECK:C /RAMDISK:4096')
  Else W('IFS=C:\HPFS.IFS /CACHE:64 /AUTOCHECK:C');
  If HasNtfs Then W('IFS=C:\NTFS.IFS');
  W('SET COMSPEC=C:\CMD.EXE');
  W('SET PATH=C:\;');
  W('SET HELP=C:\AIDE;');
  W('SET ETC=C:\MPTN\ETC');              { demande 327 : HOSTS de TCP/IP }
  W('SET OS2_SHELL=C:\CMD.EXE');
  If Content <> CtWeb Then W('SET RUNWORKPLACE=C:\PMSHELL.EXE');
  { reglages repris }
  If Cur.Len > 0 Then
  Begin
    L := '';
    For K := 0 To Cur.Len Do
      If (K = Cur.Len) Or (Cur.P^[K] = 10) Then
      Begin
        U := UpStr(Trim(L));
        If (Copy(U, 1, 13) = 'SET LANGUAGE=') Or (Copy(U, 1, 8) = 'COUNTRY=') Or (Copy(U, 1, 9) = 'CODEPAGE=') Or (Copy(U, 1, 12) = 'DUMPPROCESS=') Or
           (Copy(U, 1, 11) = 'DEVINFO=KBD') Or
           ((Not MkCloud) And ((Copy(U, 1, 14) = 'SET NETDRIVER=') Or (Copy(U, 1, 7) = 'SET IP_'))) Or
           (Copy(U, 1, 7) = 'SET TZ=') Or (Copy(U, 1, 16) = 'SET AUDIODRIVER=') Or
           (Copy(U, 1, 13) = 'SET MIGTOOLS_') Or (Copy(U, 1, 16) = 'SET HTTPS_PROXY=') Or
           ((Content <> CtWeb) And (Copy(U, 1, 17) = 'SET PMRESOLUTION=')) Or
           ((Content <> CtWeb) And (Copy(U, 1, 7) = 'DEVICE=')) Then W(Trim(L));
        L := '';
      End
      Else If (Cur.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(Cur.P^[K]);
    BufFree(Cur);
  End;
  W('REM Console serie (COM1, AWS EC2) : active des que le port est utilise.');
  If MkCloud Then
  Begin
    { pilote et adresse de cet ordinateur non repris : detection de la
      carte (E1000, PCNET, ENA, XENNET) et DHCP du nuage }
    W('REM Nuage : carte detectee (ENA.DLL sur Nitro, XENNET.DLL sur Xen, E1000.DLL sur OCI), adresse par DHCP.');
    If MkAli Then
      W('REM Alibaba Cloud ECS : cartes virtio (pas encore de pilote) ; console : Connexion a distance -> VNC.');
  End;
  W('REM Reseau : DHCP, ou SET IP_ADDRESS=, IP_NETMASK=, IP_GATEWAY=, IP_DNS=');
  If Content = CtWeb Then W('RUN=C:\WEBSRV.EXE /SERVICE');
  If RdpActive(Content) Then
  Begin
    W('REM Bureau a distance (RDP, NLA) : compte ' + RdpUser + ', port ' + IStr(RdpPort) + '.');
    W('RUN=C:\RDPSRV.EXE /START /MIN');
  End;
  If SshActive(Content) Then
  Begin
    W('REM Serveur SSH (SSH-2 chiffre) : compte ' + SshUser + ', port ' + IStr(SshPort) + '.');
    W('RUN=C:\SSHSRV.EXE /START /MIN');
  End;
End;

{ arbre des fichiers selon le contenu choisi }
Function CollectFiles(Content : LongInt) : Boolean;
Var F : TFindRec; Ok, Want : Boolean; K, R : LongInt; B, Hb : TBuf;
Begin
  CollectFiles := False;
  NKeep := 0;
  ScanKb := 0;
  R := NodeAdd(-1, '', True, 0, HNow, $10);
  If R <> 0 Then Exit;
  If Content = CtWeb Then WebSiteDirs
  Else
  Begin
    KeepDir('AIDE');
    KeepDir('DESKTOP');
  End;
  KeepDir('MPTN');                       { HOSTS de TCP/IP (demande 327) }
  Ok := PFindFirst(SrcRoot + '*', F);
  While Ok Do
  Begin
    If (F.Name <> '.') And (F.Name <> '..') And (F.Name <> '') Then
    Begin
      If (F.Attr And $10) <> 0 Then
      Begin
        If IsKept(F.Name) Then
          If NodeAdd(0, F.Name, True, 0, F.Time, F.Attr) < 0 Then
          Begin
            PFindClose(F);
            Exit;
          End;
      End
      Else
      Begin
        If Content = CtWeb Then Want := WantWeb(F.Name) Else Want := WantSystem(F.Name);
        If ScanDebug Then JobLog('Racine : ' + F.Name + ' (' + IStr(F.Size) + ' octets, attributs ' + IStr(F.Attr) +
                                 ') : ' + IStr(Ord(Want)));
        If Want Then
        Begin
          If NodeAdd(0, F.Name, False, F.Size, F.Time, F.Attr) < 0 Then
          Begin
            PFindClose(F);
            Exit;
          End;
          ScanKb := ScanKb + (F.Size + 1023) Div 1024;
        End;
      End;
    End;
    Ok := PFindNext(F);
  End;
  PFindClose(F);
  { puis les dossiers gardes, la recherche de la racine etant fermee }
  R := NCount;
  For K := 1 To R - 1 Do
    If NodeIsDir(K) And (NParent^[K] = 0) Then
      If Not ScanDir(SrcRoot + NName^[K] + '\', K, 1) Then Exit;
  { dossiers vides attendus par le bureau }
  If Content <> CtWeb Then
  Begin
    Want := False;
    For K := 1 To NCount - 1 Do
      If (NParent^[K] = 0) And (UpStr(NName^[K]) = 'DESKTOP') Then Want := True;
    If Not Want Then Dummy := NodeAdd(0, 'DESKTOP', True, 0, HNow, $10);
    Want := False;
    For K := 1 To NCount - 1 Do
      If (NParent^[K] = 0) And (UpStr(NName^[K]) = 'AIDE') Then Want := True;
    If Not Want Then Dummy := NodeAdd(0, 'AIDE', True, 0, HNow, $10);
  End;
  { demande 327 : C:\MPTN\ETC\HOSTS (SET ETC=C:\MPTN\ETC), avec la ligne de
    localhost, s'il n'est pas deja dans la source (repertoire MPTN garde) }
  Want := False;
  For K := 1 To NCount - 1 Do
    If (NParent^[K] = 0) And (UpStr(NName^[K]) = 'MPTN') Then Want := True;
  If Not Want Then
  Begin
    R := NodeAdd(0, 'MPTN', True, 0, HNow, $10);
    If R > 0 Then R := NodeAdd(R, 'ETC', True, 0, HNow, $10);
    If R > 0 Then
    Begin
      BufInit(Hb);
      BufAdd(Hb, '# HOSTS d''OS2-Zero (C:\MPTN\ETC\HOSTS) : noms locaux, lus par TCPIP32.DLL' + Crlf);
      BufAdd(Hb, '# avant le DNS. Format : adresse nom [alias...] ; # commentaire.' + Crlf);
      BufAdd(Hb, '127.0.0.1       localhost' + Crlf);
      If NodeAddMem(R, 'HOSTS', Hb) < 0 Then BufFree(Hb);
    End;
  End;
  { Serveur SSH : active par defaut pour AWS (choix de l'etape 5 garde) }
  If Not SshTouched Then SshOn := MkAws;
  MakeConfig(Content, B);
  If NodeAddMem(0, 'CONFIG.SYS', B) < 0 Then Exit;
  If MkAws Then
  Begin
    If PExists(SrcRoot + 'ENA.DLL') And PExists(SrcRoot + 'XENNET.DLL') Then
      JobLog('AWS : pilotes reseau ENA.DLL (instances Nitro : t3, m5, c5...) et XENNET.DLL (Xen : t2, m4...) copies.')
    Else JobLog('Attention : ENA.DLL ou XENNET.DLL introuvable dans ' + SrcRoot + ' : pas de reseau sur EC2.');
  End;
  If RdpActive(Content) Then
    If Not RdpAddFiles Then
    Begin
      SrcErr := 'Impossible d''ajouter C:\RDPSRV (Bureau a distance) au disque.';
      Exit;
    End
    Else JobLog('Bureau '#133' distance : RDPSRV d'#130'marre avec OS/2-0 (port ' + IStr(RdpPort) + ', compte ' + RdpUser +
                ', NLA) ; seul le hachage NT du mot de passe est '#130'crit (C:\RDPSRV\RDPSRV.USR).')
  Else If RdpOn And (Content = CtSystem) And Not PExists(SrcRoot + 'RDPSRV.EXE') Then
    JobLog('Bureau '#133' distance : RDPSRV.EXE introuvable dans ' + SrcRoot + ' ; serveur RDP non install'#130'.');
  If SshActive(Content) Then
    If Not SshAddFiles Then
    Begin
      SrcErr := 'Impossible d''ajouter C:\SSHSRV (Serveur SSH) au disque.';
      Exit;
    End
    Else JobLog('Serveur SSH : SSHSRV d'#130'marre avec OS/2-0 (port ' + IStr(SshPort) + ', compte ' + SshUser +
                ') ; seul un PBKDF2 sal'#130' du mot de passe est '#130'crit (C:\SSHSRV\SSHSRV.USR).')
  Else If SshOn And (Content = CtSystem) And Not PExists(SrcRoot + 'SSHSRV.EXE') Then
    JobLog('Serveur SSH : SSHSRV.EXE introuvable dans ' + SrcRoot + ' ; serveur SSH non install'#130'.')
  Else If SshOn And (Content = CtSystem) And Not SshHashOk Then
    JobLog('Serveur SSH : aucun mot de passe choisi (SET SSH_PASSWORD ou /SSHPASSWORD:) ; serveur SSH non install'#130'.');
  If Not PExists(SrcRoot + 'OS2KRNL') Or Not PExists(SrcRoot + 'OS2LDR') Or Not PExists(SrcRoot + 'HPFS.IFS') Then
  Begin
    SrcErr := 'OS2LDR, OS2KRNL ou HPFS.IFS introuvable dans ' + SrcRoot;
    Exit;
  End;
  CollectFiles := SrcErr = '';
End;

{ --- volume HPFS --- }

Function BandBitmapSec(B, TotSec : LongInt) : LongInt;
Var S : LongInt;
Begin
  If B = 0 Then S := 18
  Else If Odd(B) Then
  Begin
    S := B * HBand + HBand - 4;
    If S + 4 > TotSec Then S := TotSec - 4;
  End
  Else S := B * HBand;
  BandBitmapSec := S;
End;

{ le secteur S est-il reserve (zone systeme, bande des repertoires,
  bitmap de sa bande) ? }
Function HReserved(S : LongInt) : Boolean;
Var B, Bs : LongInt;
Begin
  HReserved := True;
  If S <= 48 Then Exit;
  If (S >= HDirStart) And (S <= HDirEnd) Then Exit;
  B := S Div HBand;
  If B < HNB Then
  Begin
    Bs := BandBitmapSec(B, HTot);
    If (S >= Bs) And (S < Bs + 4) Then Exit;
  End;
  HReserved := False;
End;

{ premier secteur libre a partir de S }
Function HSkip(S : LongInt) : LongInt;
Begin
  While (S < HTot) And HReserved(S) Do Inc(S);
  HSkip := S;
End;

{ prochain secteur reserve a partir de S (pour borner une extension) }
Function HNextReserved(S : LongInt) : LongInt;
Var B, Bs, R : LongInt;
Begin
  R := HTot;
  If S < HDirStart Then R := HDirStart;
  B := S Div HBand;
  While B < HNB Do
  Begin
    Bs := BandBitmapSec(B, HTot);
    If Bs >= S Then
    Begin
      If Bs < R Then R := Bs;
      HNextReserved := R;
      Exit;
    End;
    Inc(B);
  End;
  HNextReserved := R;
End;

Procedure HMarkUsed(S, N : LongInt);
Var I, K : LongInt;
Begin
  For I := S To S + N - 1 Do
  Begin
    K := (I Div HBand) * 2048 + ((I Mod HBand) Shr 3);
    HBmp^[K] := HBmp^[K] And Not (1 Shl (I And 7));
  End;
End;

{ un morceau de N secteurs au plus ; rend le nombre obtenu (0 : plein) }
Function HAlloc(Want : LongInt; Var Start : LongInt) : LongInt;
Var E, Got : LongInt;
Begin
  HAlloc := 0;
  HCursor := HSkip(HCursor);
  If HCursor >= HTot Then Exit;
  E := HNextReserved(HCursor);
  Got := MinI(Want, E - HCursor);
  If Got <= 0 Then Exit;
  Start := HCursor;
  HMarkUsed(Start, Got);
  HCursor := HCursor + Got;
  HAlloc := Got;
End;

Function HAllocSec : LongInt;
Var S : LongInt;
Begin
  If HAlloc(1, S) = 1 Then HAllocSec := S Else HAllocSec := 0;
End;

{ morceau du volume (secteur relatif au volume) }
Function HMeta(Sec, N : LongInt) : PBytes;
Begin
  HMeta := MetaAdd(HPart + Sec, N);
End;

{ fnode (comme BuildFnode de HPFS.IFS) }
Procedure HFnode(P : PBytes; Up : LongInt; Const Name : TName; IsDir : Boolean);
Var I, L : LongInt;
Begin
  S32(P, 0, $F7E40AAE);
  L := Length(Name);
  P^[12] := L;
  If L > 15 Then L := 15;
  For I := 1 To L Do P^[13 + I - 1] := Ord(Name[I]);
  S32(P, 28, Up);
  If IsDir Then S16(P, 54, $0100);
  P^[56 + 4] := 8; P^[56 + 5] := 0; S16(P, 56 + 6, 8);
  S16(P, 184, 196);
End;

{ entree de repertoire (comme BuildDe) ; rend sa longueur }
Function HDe(P : PBytes; O : LongInt; Const Name : TName; Attr, Fnode, Size, T, Down : LongInt) : LongInt;
Var I, L, Len : LongInt;
Begin
  L := Length(Name);
  Len := (31 + L + 3) And Not 3;
  If Down <> 0 Then Len := Len + 4;
  Zero(@P^[O], Len);
  S16(P, O, Len);
  If Down <> 0 Then P^[O + 2] := $04;
  P^[O + 3] := Attr;
  S32(P, O + 4, Fnode);
  S32(P, O + 8, T);
  S32(P, O + 12, Size);
  S32(P, O + 16, T);
  S32(P, O + 20, T);
  P^[O + 30] := L;
  For I := 1 To L Do P^[O + 31 + I - 1] := Ord(Name[I]);
  If Down <> 0 Then S32(P, O + Len - 4, Down);
  HDe := Len;
End;

Function HLast(P : PBytes; O, Down : LongInt) : LongInt;
Var Len : LongInt;
Begin
  Zero(@P^[O], 36);
  Len := 32;
  P^[O + 2] := $08;
  P^[O + 30] := 1;
  P^[O + 31] := 255;
  If Down <> 0 Then
  Begin
    Len := 36;
    P^[O + 2] := $08 Or $04;
    S32(P, O + 32, Down);
  End;
  S16(P, O, Len);
  HLast := Len;
End;

Function HDeSize(L : LongInt; Down : Boolean) : LongInt;
Begin
  If Down Then HDeSize := ((31 + L + 3) And Not 3) + 4 Else HDeSize := (31 + L + 3) And Not 3;
End;

{ --- arbres B des repertoires (construits d'un coup, niveau par niveau) --- }

Const
  MaxLvl = 4000;

Var
  { entrees d'un niveau : noeud (-1 : entree ^A^A), fils de gauche }
  LvE, LvD : PLongs;
  LvN : LongInt;
  { dnodes du repertoire en cours : secteur, parent, tampon }
  DnSec, DnUp : PLongs;
  DnBuf : PBufArr;
  DnCount : LongInt;
  DirOf : LongInt;               { repertoire en cours }
  DnFirstName : TName;

Function EntName(E : LongInt) : TName;
Begin
  If E < 0 Then EntName := #1#1 Else EntName := NName^[E];
End;

{ nouveau dnode (bande des repertoires) }
Function DnNew : LongInt;
Var P : PBytes; K, S : LongInt;
Begin
  DnNew := -1;
  If (HDnNext >= HNDir) Or (DnCount >= MaxLvl) Then
  Begin
    SrcErr := 'bande des r'#130'pertoires pleine (trop de fichiers dans un dossier)';
    Exit;
  End;
  S := HDirStart + HDnNext * 4;
  HDirBmp[HDnNext Shr 3] := HDirBmp[HDnNext Shr 3] And Not (1 Shl (HDnNext And 7));
  Inc(HDnNext);
  P := HMeta(S, 4);
  If P = Nil Then Exit;
  S32(P, 0, $77E40AAE);
  S32(P, 4, HDnHdr);
  S32(P, 16, S);
  K := DnCount;
  DnSec^[K] := S; DnUp^[K] := 0; DnBuf^[K] := P;
  Inc(DnCount);
  DnNew := K;
End;

{ ecrire l'entree E (fils Down : indice de dnode ou -1) dans le dnode K }
Procedure DnPut(K, E, Down : LongInt);
Var P : PBytes; O, D, Fn, A, Sz : LongInt;
Begin
  P := DnBuf^[K];
  O := G32(P, 4);
  If Down >= 0 Then
  Begin
    D := DnSec^[Down];
    DnUp^[Down] := DnSec^[K];
  End
  Else D := 0;
  If E < 0 Then
  Begin
    { ^A^A : le repertoire lui-meme }
    Fn := NFnode^[DirOf];
    O := O + HDe(P, O, #1#1, $10, Fn, 0, NTime^[DirOf], D);
    P^[G32(P, 4) + 2] := P^[G32(P, 4) + 2] Or $01;
  End
  Else
  Begin
    If NMem^[E] >= 0 Then Sz := MemBuf[NMem^[E]].Len Else Sz := NSize^[E];
    If NodeIsDir(E) Then Sz := 0;
    A := NAttr^[E];
    O := O + HDe(P, O, NName^[E], A, NFnode^[E], Sz, NTime^[E], D);
  End;
  S32(P, 4, O);
End;

Procedure DnEnd(K, Down : LongInt);
Var P : PBytes; O, D : LongInt;
Begin
  P := DnBuf^[K];
  O := G32(P, 4);
  If Down >= 0 Then
  Begin
    D := DnSec^[Down];
    DnUp^[Down] := DnSec^[K];
  End
  Else D := 0;
  O := O + HLast(P, O, D);
  S32(P, 4, O);
End;

Function EntSize(E, Down : LongInt) : LongInt;
Begin
  If E < 0 Then EntSize := HDeSize(2, Down >= 0) Else EntSize := HDeSize(Length(NName^[E]), Down >= 0);
End;

{ un niveau : entrees LvE/LvD (LvN), fils de droite Tail ; rend le dnode
  racine (le niveau du dessus est construit a son tour) }
Function BuildLevel(Tail : LongInt) : LongInt;
Var Tot, I, K, Sz, NSep, Cur, Cap : LongInt; SepE, SepD : PLongs;
Begin
  BuildLevel := -1;
  Tot := 0;
  For I := 0 To LvN - 1 Do Tot := Tot + EntSize(LvE^[I], LvD^[I]);
  If Tot + 36 <= HDnSize - HDnHdr Then
  Begin
    K := DnNew;
    If K < 0 Then Exit;
    For I := 0 To LvN - 1 Do DnPut(K, LvE^[I], LvD^[I]);
    DnEnd(K, Tail);
    BuildLevel := K;
    Exit;
  End;
  Cap := LvN * 4;
  GetMem(SepE, Cap); GetMem(SepD, Cap);
  NSep := 0;
  Cur := DnNew;
  If Cur < 0 Then Exit;
  Sz := 0;
  I := 0;
  While I < LvN Do
  Begin
    { remplir a 1 500 octets environ : de la place pour les ajouts futurs ;
      la derniere entree reste toujours a droite }
    If (Sz > 0) And (Sz + EntSize(LvE^[I], LvD^[I]) + 36 > 1500) And (I < LvN - 1) Then
    Begin
      { LvE[I] monte : son fils devient le fils final du dnode ferme }
      DnEnd(Cur, LvD^[I]);
      SepE^[NSep] := LvE^[I]; SepD^[NSep] := Cur;
      Inc(NSep);
      Cur := DnNew;
      If Cur < 0 Then Exit;
      Sz := 0;
      Inc(I);
    End
    Else
    Begin
      DnPut(Cur, LvE^[I], LvD^[I]);
      Sz := Sz + EntSize(LvE^[I], LvD^[I]);
      Inc(I);
    End;
  End;
  DnEnd(Cur, Tail);
  { niveau du dessus }
  For I := 0 To NSep - 1 Do
  Begin
    LvE^[I] := SepE^[I]; LvD^[I] := SepD^[I];
  End;
  LvN := NSep;
  FreeMem(SepE, Cap); FreeMem(SepD, Cap);
  BuildLevel := BuildLevel(Cur);
End;

{ tri des enfants (indices dans LvE) par nom }
Procedure SortLv;
Var I, J, T : LongInt;
Begin
  { tri par insertion binaire (dossiers de quelques milliers d'entrees) }
  For I := 1 To LvN - 1 Do
  Begin
    T := LvE^[I];
    J := I - 1;
    While (J >= 0) And (HCmp(EntName(LvE^[J]), EntName(T)) > 0) Do
    Begin
      LvE^[J + 1] := LvE^[J];
      Dec(J);
    End;
    LvE^[J + 1] := T;
  End;
End;

Function BuildDir(D : LongInt) : Boolean;
Var I, R : LongInt; P : PBytes;
Begin
  BuildDir := False;
  DirOf := D;
  DnCount := 0;
  LvN := 0;
  LvE^[LvN] := -1; LvD^[LvN] := -1; Inc(LvN);
  For I := 1 To NCount - 1 Do
    If NParent^[I] = D Then
    Begin
      If LvN >= MaxNodes Then Exit;
      LvE^[LvN] := I; LvD^[LvN] := -1;
      Inc(LvN);
    End;
  SortLv;
  For I := 0 To LvN - 1 Do LvD^[I] := -1;
  R := BuildLevel(-1);
  If R < 0 Then Exit;
  { racine : parent = fnode du repertoire, indicateur de racine }
  DnUp^[R] := NFnode^[D];
  P := DnBuf^[R];
  P^[8] := 1;
  For I := 0 To DnCount - 1 Do S32(DnBuf^[I], 12, DnUp^[I]);
  NRootDn^[D] := DnSec^[R];
  BuildDir := True;
End;

{ extensions du fichier K dans son fnode (ou des anodes) }
Function StoreExt(K : LongInt; P : PBytes) : Boolean;
Var I, J, N, A, Na, B : LongInt; Q : PBytes;
Begin
  StoreExt := False;
  N := NExtN^[K]; B := NExt^[K];
  If N <= 8 Then
  Begin
    P^[56 + 4] := 8 - N; P^[56 + 5] := N; S16(P, 56 + 6, 8 + 12 * N);
    For I := 0 To N - 1 Do
    Begin
      S32(P, 56 + 8 + I * 12, ExF^[B + I]);
      S32(P, 56 + 8 + I * 12 + 4, ExL^[B + I]);
      S32(P, 56 + 8 + I * 12 + 8, ExD^[B + I]);
    End;
  End
  Else
  Begin
    Na := (N + 39) Div 40;
    If Na > 12 Then
    Begin
      SrcErr := 'fichier trop morcel'#130' : ' + NName^[K];
      Exit;
    End;
    P^[56] := $80;
    P^[56 + 4] := 12 - Na; P^[56 + 5] := Na; S16(P, 56 + 6, 8 + 8 * Na);
    For J := 0 To Na - 1 Do
    Begin
      A := NAnode^[K] + J;
      Q := HMeta(A, 1);
      If Q = Nil Then Exit;
      S32(Q, 0, $37E40AAE);
      S32(Q, 4, A);
      S32(Q, 8, NFnode^[K]);
      Q^[12] := $20;
      I := MinI(40, N - J * 40);
      Q^[16] := 40 - I; Q^[17] := I; S16(Q, 18, 8 + 12 * I);
      For I := 0 To MinI(40, N - J * 40) - 1 Do
      Begin
        S32(Q, 20 + I * 12, ExF^[B + J * 40 + I]);
        S32(Q, 20 + I * 12 + 4, ExL^[B + J * 40 + I]);
        S32(Q, 20 + I * 12 + 8, ExD^[B + J * 40 + I]);
      End;
      If J < Na - 1 Then S32(P, 56 + 8 + J * 8, ExF^[B + (J + 1) * 40]) Else S32(P, 56 + 8 + J * 8, -1);
      S32(P, 56 + 8 + J * 8 + 4, A);
    End;
  End;
  StoreExt := True;
End;

{ place des fichiers : fnodes, donnees, anodes }
Function AllocFiles : Boolean;
Var K, Need, Got, S, Fs, Na, J, Sz : LongInt;
Begin
  AllocFiles := False;
  NFnode^[0] := 44;
  For K := 1 To NCount - 1 Do
  Begin
    NFnode^[K] := HAllocSec;
    If NFnode^[K] = 0 Then
    Begin
      SrcErr := 'le disque est trop petit pour les fichiers choisis';
      Exit;
    End;
    If Not NodeIsDir(K) Then
    Begin
      If NMem^[K] >= 0 Then Sz := MemBuf[NMem^[K]].Len Else Sz := NSize^[K];
      Need := (Sz + 511) Div 512;
      NExt^[K] := ExCount; NExtN^[K] := 0;
      Fs := 0;
      While Need > 0 Do
      Begin
        Got := HAlloc(Need, S);
        If Got = 0 Then
        Begin
          SrcErr := 'le disque est trop petit pour les fichiers choisis';
          Exit;
        End;
        If ExCount >= MaxExt Then
        Begin
          SrcErr := 'trop d''extensions';
          Exit;
        End;
        ExF^[ExCount] := Fs; ExL^[ExCount] := Got; ExD^[ExCount] := S;
        Inc(ExCount); Inc(NExtN^[K]);
        DataAdd(HPart + S, Got, K, Fs);
        Fs := Fs + Got;
        Need := Need - Got;
      End;
      If NExtN^[K] > 8 Then
      Begin
        { anodes contigues }
        Na := (NExtN^[K] + 39) Div 40;
        If HAlloc(Na, S) <> Na Then
        Begin
          SrcErr := 'le disque est trop petit pour les fichiers choisis';
          Exit;
        End;
        NAnode^[K] := S;
        J := 0; J := J;
      End;
    End;
  End;
  AllocFiles := True;
End;

{ toutes les structures du volume (comme FormatVol de HPFS.IFS) }
Function BuildVolume(Lbl : String) : Boolean;
Var B, I, S, Used, Serial, K : LongInt; P : PBytes; Sz : LongInt;
Begin
  BuildVolume := False;
  { bitmaps : 1 = libre }
  For B := 0 To HNB - 1 Do
  Begin
    For I := 0 To 2047 Do HBmp^[B * 2048 + I] := 0;
    For I := 0 To HBand - 1 Do
    Begin
      S := B * HBand + I;
      Used := 0;
      If (S >= HTot) Or (S <= 48) Or ((S >= HDirStart) And (S <= HDirEnd)) Then Used := 1
      Else If (S >= BandBitmapSec(B, HTot)) And (S < BandBitmapSec(B, HTot) + 4) Then Used := 1;
      If Used = 0 Then HBmp^[B * 2048 + (I Shr 3)] := HBmp^[B * 2048 + (I Shr 3)] Or (1 Shl (I And 7));
    End;
  End;
  For I := 0 To 2047 Do HDirBmp[I] := 0;
  For I := 0 To HNDir - 1 Do HDirBmp[I Shr 3] := HDirBmp[I Shr 3] Or (1 Shl (I And 7));
  HDnNext := 0;
  HCursor := HDirEnd + 1;
  If Not AllocFiles Then Exit;
  { arbres des repertoires }
  GetMem(LvE, MaxNodes * 4); GetMem(LvD, MaxNodes * 4);
  GetMem(DnSec, MaxLvl * 4); GetMem(DnUp, MaxLvl * 4); GetMem(DnBuf, MaxLvl * SizeOf(PBytes));
  For K := 0 To NCount - 1 Do
    If NodeIsDir(K) Then
      If Not BuildDir(K) Then
      Begin
        If SrcErr = '' Then SrcErr := 'arbre du dossier ' + NName^[K];
        Exit;
      End;
  FreeMem(LvE, MaxNodes * 4); FreeMem(LvD, MaxNodes * 4);
  FreeMem(DnSec, MaxLvl * 4); FreeMem(DnUp, MaxLvl * 4); FreeMem(DnBuf, MaxLvl * SizeOf(PBytes));
  { fnodes }
  For K := 0 To NCount - 1 Do
  Begin
    P := HMeta(NFnode^[K], 1);
    If P = Nil Then Exit;
    If K = 0 Then HFnode(P, 44, '', True) Else HFnode(P, NFnode^[NParent^[K]], NName^[K], NodeIsDir(K));
    If NodeIsDir(K) Then
    Begin
      P^[56 + 4] := 7; P^[56 + 5] := 1; S16(P, 56 + 6, 20);
      S32(P, 56 + 8, 0); S32(P, 56 + 12, 4); S32(P, 56 + 16, NRootDn^[K]);
    End
    Else
    Begin
      If NMem^[K] >= 0 Then Sz := MemBuf[NMem^[K]].Len Else Sz := NSize^[K];
      S32(P, 160, Sz);
      If Not StoreExt(K, P) Then Exit;
    End;
  End;
  { bitmaps des bandes et leur repertoire }
  P := HMeta(22, 4);
  If P = Nil Then Exit;
  For B := 0 To HNB - 1 Do S32(P, B * 4, BandBitmapSec(B, HTot));
  For B := 0 To HNB - 1 Do
  Begin
    P := HMeta(BandBitmapSec(B, HTot), 4);
    If P = Nil Then Exit;
    Move(HBmp^[B * 2048], P^[0], 2048);
  End;
  P := HMeta(45, 4);
  If P = Nil Then Exit;
  Move(HDirBmp, P^[0], 2048);
  { pages de codes (850) }
  P := HMeta(34, 1);
  If P = Nil Then Exit;
  S32(P, 0, $494521F7); S32(P, 4, 1); S16(P, 18, 850); S32(P, 24, 35);
  P := HMeta(35, 1);
  If P = Nil Then Exit;
  S32(P, 0, $894521F7); S32(P, 4, 1); S16(P, 20, 26); S16(P, 28, 850);
  For I := 0 To 127 Do P^[32 + I] := HUpper[128 + I];
  { superbloc }
  P := HMeta(16, 1);
  If P = Nil Then Exit;
  S32(P, 0, $F995E849); S32(P, 4, $FA53E9C5);
  P^[8] := 2; P^[9] := 2;
  S32(P, 12, 44); S32(P, 16, HTot); S32(P, 24, 22); S32(P, 32, 26);
  S32(P, 48, HNDir * 4); S32(P, 52, HDirStart); S32(P, 56, HDirEnd); S32(P, 60, 45); S32(P, 96, 36);
  { bloc de reserve }
  P := HMeta(17, 1);
  If P = Nil Then Exit;
  S32(P, 0, $F9911849); S32(P, 4, $FA5229C5); S32(P, 12, 30); S32(P, 32, 34); S32(P, 36, 1);
  { secteur d'amorce du volume }
  Serial := (HNow Xor (HTot * 40503)) And $7FFFFFFF;
  P := HMeta(0, 1);
  If P = Nil Then Exit;
  P^[0] := $EB; P^[1] := $3C; P^[2] := $90;
  Lbl := 'OS2-0 20';
  For I := 1 To 8 Do P^[3 + I - 1] := Ord(Lbl[I]);
  S16(P, 11, 512);
  P^[13] := 1;
  If HTot < 65536 Then S16(P, 19, HTot) Else S32(P, 32, HTot);
  P^[21] := $F8;
  S16(P, 24, 63); S16(P, 26, 16);
  S32(P, 28, HPart);
  P^[36] := $80; P^[38] := $28;
  S32(P, 39, Serial);
  Lbl := 'OS2-0      ';
  For I := 1 To 11 Do P^[43 + I - 1] := Ord(Lbl[I]);
  Lbl := 'HPFS    ';
  For I := 1 To 8 Do P^[54 + I - 1] := Ord(Lbl[I]);
  Lbl := #$31#$C0#$8E#$D8#$BE#$5A#$7C#$AC#$0A#$C0#$74#$09#$B4#$0E#$BB#$07#$00#$CD#$10#$EB#$F2#$F4#$EB#$FD;
  For I := 1 To Length(Lbl) Do P^[$3E + I - 1] := Ord(Lbl[I]);
  Lbl := 'Volume HPFS de OS/2-0 non amorcable.'#13#10;
  For I := 1 To Length(Lbl) Do P^[$5A + I - 1] := Ord(Lbl[I]);
  S16(P, 510, $AA55);
  BuildVolume := SrcErr = '';
End;

Procedure PutChs(P : PBytes; O, Lba : LongInt);
Var C, H, S : LongInt;
Begin
  C := Lba Div (255 * 63);
  If C > 1023 Then
  Begin
    P^[O] := $FE; P^[O + 1] := $FF; P^[O + 2] := $FF;
  End
  Else
  Begin
    H := (Lba Div 63) Mod 255; S := (Lba Mod 63) + 1;
    P^[O] := H; P^[O + 1] := S Or ((C Shr 2) And $C0); P^[O + 2] := C And $FF;
  End;
End;

{ secteur 0 (code d'INSTALL, partition 07h active) et zone d'amorcage }
Function BuildBootArea : Boolean;
Var P, Q : PBytes; K, Lba, H, Sz : LongInt; Nm : String;
Begin
  BuildBootArea := False;
  P := MetaAdd(0, 1);
  If P = Nil Then Exit;
  For K := 0 To 445 Do P^[K] := MbrCode[K];
  P^[446] := $80; P^[446 + 4] := 7;
  PutChs(P, 446 + 1, HPart);
  PutChs(P, 446 + 5, HPart + HTot - 1);
  S32(P, 446 + 8, HPart); S32(P, 446 + 12, HTot);
  P^[510] := $55; P^[511] := $AA;
  { repertoire OS20BOOT au secteur 1, fichiers a partir du secteur 2 }
  Q := MetaAdd(1, 1);
  If Q = Nil Then Exit;
  Nm := 'OS20BOOT';
  For K := 1 To 8 Do Q^[K - 1] := Ord(Nm[K]);
  S32(Q, 8, 3);
  Lba := 2;
  For K := 0 To 2 Do
  Begin
    Case K Of
      0 : Nm := 'OS2LDR';
      1 : Nm := 'OS2KRNL';
    Else
      Nm := 'HPFS.IFS';
    End;
    BootPath[K] := SrcRoot + Nm;
    If Not POpenRead(BootPath[K], H) Then
    Begin
      SrcErr := Nm + ' illisible';
      Exit;
    End;
    Sz := PFileSize(H);
    PClose(H);
    Move(Nm[1], Q^[16 + K * 32], Length(Nm));
    S32(Q, 16 + K * 32 + 16, Lba);
    S32(Q, 16 + K * 32 + 20, Sz);
    DataAdd(Lba, (Sz + 511) Div 512, -1 - K, 0);
    Lba := Lba + (Sz + 511) Div 512;
  End;
  If Lba > FirstLba Then
  Begin
    SrcErr := 'zone d''amor'#135'age trop petite';
    Exit;
  End;
  BuildBootArea := True;
End;

{ preparer la source selon le contenu et la taille (Mo) }
Function SrcPrepare(Content, SizeMb : LongInt) : Boolean;
Var Model : String; Avail, K, MaxDir, Need : LongInt; P : PBytes;
Begin
  SrcPrepare := False;
  SrcReset;
  If Not SrcAlloc Then
  Begin
    SrcErr := 'm'#130'moire insuffisante';
    Exit;
  End;
  HInitUpper;
  HNow := NowLocal;
  {$IFNDEF OS2PC}
  If PEnv('MIG_NOW') <> '' Then HNow := SVal(PEnv('MIG_NOW'), HNow);
  {$ENDIF}
  SrcTotSec := SizeMb * SecPerMb;
  If Content = CtAll Then
  Begin
    SrcMode := 0;
    If Not PBootFromDisk Then
    Begin
      SrcErr := 'OS/2-0 n''a pas d'#130'marr'#130' d''un disque dur : rien '#133' copier secteur par secteur';
      Exit;
    End;
    SrcDisk := -1;
    For K := 0 To PDiskCount - 1 Do
      If SrcDisk < 0 Then
      Begin
        GetMem(P, 512);
        If PDiskRead(K, 0, 1, P) Then
          For Avail := 0 To 3 Do
            If (P^[446 + Avail * 16 + 4] <> 0) And (PPartLetter(K, G32(P, 446 + Avail * 16 + 8)) = 2) Then
              SrcDisk := K;
        FreeMem(P, 512);
      End;
    If SrcDisk < 0 Then SrcDisk := 0;
    SrcDiskSec := PDiskInfo(SrcDisk, Model);
    If SrcDiskSec <= 0 Then
    Begin
      SrcErr := 'disque dur illisible';
      Exit;
    End;
    { fin de la derniere partition : le disque cree ne peut etre plus petit }
    GetMem(P, 512);
    Need := FirstLba;
    If PDiskRead(SrcDisk, 0, 1, P) Then
      For K := 0 To 3 Do
        If P^[446 + K * 16 + 4] <> 0 Then
          Need := MaxI(Need, G32(P, 446 + K * 16 + 8) + G32(P, 446 + K * 16 + 12));
    FreeMem(P, 512);
    SrcUsedMb := (SrcDiskSec + 2047) Div 2048;
    If SrcTotSec < Need Then
    Begin
      SrcErr := 'le disque '#133' cr'#130'er doit avoir au moins ' + IStr((Need + 2047) Div 2048) +
                ' Mo (fin des partitions du disque d''OS/2-0)';
      Exit;
    End;
    SrcPrepare := True;
    Exit;
  End;
  { disque construit }
  SrcMode := 1;
  HPart := FirstLba;
  Avail := SrcTotSec - FirstLba;
  HTot := MinI(Avail, HMaxBands * HBand);
  HNB := (HTot + HBand - 1) Div HBand;
  If (HNB > 1) And (HTot - (HNB - 1) * HBand < 64) Then
  Begin
    Dec(HNB);
    HTot := HNB * HBand;
  End;
  If HTot < 65536 Then
  Begin
    SrcErr := 'disque trop petit (36 Mo au moins)';
    Exit;
  End;
  HNDir := HTot Div 512;
  If HNDir < 16 Then HNDir := 16;
  MaxDir := (MinI(HTot, HBand) - 64) Div 8;
  If HNDir > MaxDir Then HNDir := MaxDir;
  If HNDir > 2000 Then HNDir := 2000;
  HDirStart := 52;
  HDirEnd := HDirStart + HNDir * 4 - 1;
  If Not CollectFiles(Content) Then
  Begin
    If SrcErr = '' Then SrcErr := 'lecture des fichiers de ' + SrcRoot;
    Exit;
  End;
  SrcUsedMb := ScanKb Div 1024 + 1;
  If Not BuildVolume('OS2-0') Then Exit;
  If Not BuildBootArea Then Exit;
  MetaSort;
  SrcPrepare := SrcErr = '';
End;

{ --- lecture de la source --- }

{ lire N secteurs (N <= 2048) a partir de Lba ; Data : y a-t-il autre
  chose que des zeros a priori (disque construit) }
Function SrcRead(Lba, N : LongInt; P : PBytes; Var Data : Boolean) : Boolean;
Var Lo, Hi, Mid, K, A, B, Got, Fo, Sz, Mem : LongInt; Ok : Boolean;
Begin
  SrcRead := False;
  Data := False;
  If SrcMode = 0 Then
  Begin
    Zero(P, N * 512);
    Data := True;
    If Lba >= SrcDiskSec Then
    Begin
      SrcRead := True;
      Data := False;
      Exit;
    End;
    K := MinI(N, SrcDiskSec - Lba);
    SrcRead := PDiskRead(SrcDisk, Lba, K, P);
    Exit;
  End;
  Zero(P, N * 512);
  { morceaux en memoire : le premier qui finit apres Lba }
  Lo := 0; Hi := MCount;
  While Lo < Hi Do
  Begin
    Mid := (Lo + Hi) Div 2;
    If MSec^[Mid] + MN^[Mid] <= Lba Then Lo := Mid + 1 Else Hi := Mid;
  End;
  { les morceaux ne se chevauchent pas, mais un morceau peut commencer
    avant Lba : reculer tant que la fin depasse Lba }
  K := Lo;
  While (K > 0) And (MSec^[K - 1] + MN^[K - 1] > Lba) Do Dec(K);
  While (K < MCount) And (MSec^[K] < Lba + N) Do
  Begin
    A := MaxI(Lba, MSec^[K]); B := MinI(Lba + N, MSec^[K] + MN^[K]);
    If B > A Then
    Begin
      Move(MP^[K]^[(A - MSec^[K]) * 512], P^[(A - Lba) * 512], (B - A) * 512);
      Data := True;
    End;
    Inc(K);
  End;
  { morceaux de fichiers (dans l'ordre des secteurs : allocation croissante,
    sauf la zone d'amorcage ajoutee a la fin) }
  For K := 0 To DCount - 1 Do
    If (DSec^[K] < Lba + N) And (DSec^[K] + DN^[K] > Lba) Then
    Begin
      A := MaxI(Lba, DSec^[K]); B := MinI(Lba + N, DSec^[K] + DN^[K]);
      Fo := (DOff^[K] + A - DSec^[K]) * 512;
      Data := True;
      Mem := -1;
      If DNode^[K] >= 0 Then Mem := NMem^[DNode^[K]];
      If Mem >= 0 Then
      Begin
        Sz := MemBuf[Mem].Len - Fo;
        If Sz > (B - A) * 512 Then Sz := (B - A) * 512;
        If Sz > 0 Then Move(MemBuf[Mem].P^[Fo], P^[(A - Lba) * 512], Sz);
      End
      Else
      Begin
      If RdNode <> DNode^[K] Then
      Begin
        If RdH > 0 Then PClose(RdH);
        RdH := 0;
        If DNode^[K] >= 0 Then Ok := POpenRead(NodePath(DNode^[K]), RdH)
        Else Ok := POpenRead(BootPath[-1 - DNode^[K]], RdH);
        If Not Ok Then
        Begin
          If DNode^[K] >= 0 Then SrcErr := 'fichier illisible : ' + NodePath(DNode^[K])
          Else SrcErr := 'fichier illisible : ' + BootPath[-1 - DNode^[K]];
          RdNode := -999;
          Exit;
        End;
        RdNode := DNode^[K];
      End;
      If Not PSeek(RdH, Fo) Then
      Begin
        SrcErr := 'lecture impossible : ' + NodePath(DNode^[K]);
        Exit;
      End;
      Got := PRead(RdH, @P^[(A - Lba) * 512], (B - A) * 512);
      If Got < 0 Then
      Begin
        SrcErr := 'lecture impossible : ' + NodePath(DNode^[K]);
        Exit;
      End;
      End;
    End;
  SrcRead := True;
End;

Procedure SrcDone;
Begin
  If RdH > 0 Then PClose(RdH);
  RdH := 0; RdNode := -999;
  {$IFNDEF OS2PC}
  If LinDisk > 0 Then fpClose(LinDisk);
  LinDisk := 0;
  {$ENDIF}
End;
{ ==================================================================== }
{ Journal, progression et formats d'image                               }
{ ==================================================================== }

Const
  FmRaw = 0; FmVhdFixed = 1; FmVhdDyn = 2; FmVdi = 3; FmVmdk = 4; FmQcow2 = 5;
  NFormats = 6;
  FmName : Array[0..NFormats - 1] Of String[40] = ('RAW / IMG (brut)', 'VHD fixe (Hyper-V, Azure)',
    'VHD dynamique (Virtual PC)', 'VDI dynamique (VirtualBox)', 'VMDK clairseme (VMware)', 'QCOW2 (QEMU, OCI)');
  FmExt : Array[0..NFormats - 1] Of String[6] = ('.IMG', '.VHD', '.VHD', '.VDI', '.VMDK', '.QCOW2');
  FmKey : Array[0..NFormats - 1] Of String[6] = ('RAW', 'VHD', 'VHDD', 'VDI', 'VMDK', 'QCOW2');
  LogMax = 200;
  MaxFileOfs = $7FFFFFFF;

Var
  { journal (la fenetre le lit) }
  LogLines : Array[0..LogMax - 1] Of String[120];
  LogHead, LogCount, LogSerial : LongInt;
  LogLnEnt : Array[0..LogMax - 1] Of LongInt;   { numero d'entree de chaque ligne affichee }
  LogFull : Array[0..LogMax - 1] Of String;     { entrees entieres (heure et texte), par numero }
  LogAll : TBuf;                                { tout le journal de la session (Copier, Enregistrer) }
  LogConsole : Boolean;
  LogFile : String;
  { progression : Done / Tot (unites quelconques) }
  ProgDone, ProgTot : LongInt;
  ProgText : String[120];
  { ecriture }
  WrFmt, WrH, WrPos : LongInt;
  WrErr : String;
  WrMap : PLongs;              { par bloc du format : position+1 (0 : vide) }
  WrMapN, WrAlloc : LongInt;
  WrMeta : LongInt;            { QCOW2 : grappes de tete (en-tete, L1, L2) }
  WrBuf : PBytes;              { bloc de 2 Mo (VHD) en preparation }
  WrBufUsed : Boolean;
  WrUuid : Array[0..15] Of Byte;

Procedure LogPut(Const T : String);
Begin
  LogLnEnt[(LogHead + LogCount) Mod LogMax] := LogSerial;
  LogLines[(LogHead + LogCount) Mod LogMax] := Copy(T, 1, 120);
  If LogCount < LogMax Then Inc(LogCount) Else LogHead := (LogHead + 1) Mod LogMax;
End;

{ journal : en memoire, une ligne longue est coupee aux espaces en lignes de
  44 caracteres au plus (lisible en entier dans l'assistant) ; console et
  fichier du journal gardent la ligne entiere }
Procedure JobLog(S : String);
Var H, K : LongInt; L, R, Pf : String;
Begin
  L := Copy(NowStr, 12, 8) + '  ' + S;
  Pf := Copy(NowStr, 12, 8) + '  ';
  R := S;
  If R = '' Then LogPut(Pf);
  While R <> '' Do
  Begin
    If Length(R) <= 44 Then
    Begin
      LogPut(Pf + R);
      R := '';
    End
    Else
    Begin
      K := 45;
      While (K > 20) And (R[K] <> ' ') Do Dec(K);
      If K <= 20 Then K := 44;
      LogPut(Pf + Copy(R, 1, K));
      R := Trim(Copy(R, K + 1, 255));
    End;
    Pf := '          ';
  End;
  { entree entiere : copie d'une ligne, et tout le journal (2 Mo au plus :
    la premiere moitie part, coupee a une fin de ligne) }
  LogFull[LogSerial Mod LogMax] := L;
  If LogAll.Len > 2000000 Then
  Begin
    H := LogAll.Len Div 2;
    While (H < LogAll.Len) And (LogAll.P^[H - 1] <> 10) Do Inc(H);
    Move(LogAll.P^[H], LogAll.P^[0], LogAll.Len - H);
    LogAll.Len := LogAll.Len - H;
  End;
  BufAdd(LogAll, L);
  BufAdd(LogAll, Crlf);
  Inc(LogSerial);
  If LogConsole Then WriteLn(L);
  JobYield;
  If LogFile <> '' Then
    If POpenAppend(LogFile, H) Then
    Begin
      { fin de ligne ecrite a part : une ligne de 255 caracteres la perdait }
      L := NowStr + ' ' + S;
      Dummy := PWrite(H, @L[1], Length(L));
      L := Crlf;
      Dummy := PWrite(H, @L[1], Length(L));
      PClose(H);
    End;
End;

{ entree entiere (heure et texte) de la ligne affichee K (0 : la plus
  ancienne du journal en memoire) }
Function LogEntry(K : LongInt) : String;
Var E : LongInt;
Begin
  LogEntry := '';
  If (K < 0) Or (K >= LogCount) Then Exit;
  E := LogLnEnt[(LogHead + K) Mod LogMax];
  If (E >= 0) And (E < LogSerial) And (LogSerial - E <= LogMax) Then LogEntry := LogFull[E Mod LogMax]
  Else LogEntry := Trim(LogLines[(LogHead + K) Mod LogMax]);
End;

{ --- ecriture du fichier --- }

Function WrAt(Ofs : LongInt; P : PBytes; N : LongInt) : Boolean;
Begin
  WrAt := False;
  If (Ofs < 0) Or (Ofs > MaxFileOfs - N) Then
  Begin
    WrErr := 'l''image d'#130'passe 2 Go (taille maximale d''un fichier d''OS/2-0) : choisissez un format ' +
             'dynamique ou un disque plus petit';
    Exit;
  End;
  If Not PSeek(WrH, Ofs) Then
  Begin
    WrErr := 'positionnement impossible dans le fichier';
    Exit;
  End;
  If PWrite(WrH, P, N) <> N Then
  Begin
    WrErr := 'erreur d''ecriture (disque plein ?)';
    Exit;
  End;
  WrAt := True;
End;

{ --- VHD --- }

Procedure VhdGeometry(TotSec : LongInt; Var C, H, S : LongInt);
Var Cth : LongInt;
Begin
  If TotSec > 65535 * 16 * 255 Then TotSec := 65535 * 16 * 255;
  If TotSec >= 65535 * 16 * 63 Then
  Begin
    S := 255; H := 16; Cth := TotSec Div S;
  End
  Else
  Begin
    S := 17; Cth := TotSec Div S;
    H := (Cth + 1023) Div 1024;
    If H < 4 Then H := 4;
    If (Cth >= H * 1024) Or (H > 16) Then
    Begin
      S := 31; H := 16; Cth := TotSec Div S;
    End;
    If Cth >= H * 1024 Then
    Begin
      S := 63; H := 16; Cth := TotSec Div S;
    End;
  End;
  C := Cth Div H;
End;

Procedure VhdFooter(P : PBytes; Dynamic : Boolean);
Var K, Sum, C, H, S, Hi, Lo : LongInt; Nm : String;
Begin
  Zero(P, 512);
  Nm := 'conectix';
  For K := 1 To 8 Do P^[K - 1] := Ord(Nm[K]);
  S32B(P, 8, 2);
  S32B(P, 12, $00010000);
  If Dynamic Then S64B(P, 16, 0, 512) Else S64B(P, 16, -1, -1);
  S32B(P, 24, NowUtc - 946684800);
  Nm := 'win ';                           { taille = current size (Hyper-V), pas la geometrie }
  For K := 1 To 4 Do P^[28 + K - 1] := Ord(Nm[K]);
  S32B(P, 32, $00010000);
  Nm := 'OS2 ';
  For K := 1 To 4 Do P^[36 + K - 1] := Ord(Nm[K]);
  SecToBytes(SrcTotSec, Hi, Lo);
  S64B(P, 40, Hi, Lo);
  S64B(P, 48, Hi, Lo);
  VhdGeometry(SrcTotSec, C, H, S);
  S16B(P, 56, C); P^[58] := H; P^[59] := S;
  If Dynamic Then S32B(P, 60, 3) Else S32B(P, 60, 2);
  Move(WrUuid, P^[68], 16);
  Sum := 0;
  For K := 0 To 511 Do Sum := Sum + P^[K];
  S32B(P, 64, Not Sum);
End;

{ --- en-tetes --- }

Function WrBegin(Fmt : LongInt; Path : String) : Boolean;
Var P : PBytes; K, N, Sum, Gt, GdSec, L2 : LongInt; Nm : String;
Begin
  WrBegin := False;
  WrErr := '';
  WrFmt := Fmt;
  WrAlloc := 0;
  WrBufUsed := False;
  RandFill(@WrUuid, 16);
  WrUuid[6] := (WrUuid[6] And $0F) Or $40; WrUuid[8] := (WrUuid[8] And $3F) Or $80;
  If ((Fmt = FmRaw) Or (Fmt = FmVhdFixed)) And (SrcTotSec > (MaxFileOfs Div 512) - 2) Then
  Begin
    WrErr := 'un disque brut ou VHD fixe ne peut d'#130'passer 2 047 Mo sur OS/2-0 : choisissez un format ' +
             'dynamique (VHD dynamique, VDI, VMDK, QCOW2) ou une taille plus petite';
    Exit;
  End;
  If Not PCreate(Path, WrH) Then
  Begin
    WrErr := 'impossible de cr'#130'er ' + Path;
    Exit;
  End;
  GetMem(P, 4096);
  Zero(P, 4096);
  Case Fmt Of
    FmRaw, FmVhdFixed :
      WrPos := 0;
    FmVhdDyn :
      Begin
        WrMapN := (SrcTotSec + 4095) Div 4096;
        GetMem(WrMap, WrMapN * 4);
        For K := 0 To WrMapN - 1 Do WrMap^[K] := 0;
        GetMem(WrBuf, 2097152);
        VhdFooter(P, True);
        If Not WrAt(0, P, 512) Then Exit;
        Zero(P, 1024);
        Nm := 'cxsparse';
        For K := 1 To 8 Do P^[K - 1] := Ord(Nm[K]);
        S64B(P, 8, -1, -1);
        S64B(P, 16, 0, 1536);
        S32B(P, 24, $00010000);
        S32B(P, 28, WrMapN);
        S32B(P, 32, 2097152);
        Sum := 0;
        For K := 0 To 1023 Do Sum := Sum + P^[K];
        S32B(P, 36, Not Sum);
        If Not WrAt(512, P, 1024) Then Exit;
        { table des blocs : remplie a la fin }
        WrPos := 1536 + ((WrMapN * 4 + 511) Div 512) * 512;
      End;
    FmVdi :
      Begin
        WrMapN := (SrcTotSec + 2047) Div 2048;
        GetMem(WrMap, WrMapN * 4);
        For K := 0 To WrMapN - 1 Do WrMap^[K] := 0;
        WrPos := ((512 + WrMapN * 4 + 1048575) Div 1048576) * 1048576;
      End;
    FmVmdk :
      Begin
        { grains de 64 Ko, 512 entrees par table }
        WrMapN := (SrcTotSec + 127) Div 128;
        GetMem(WrMap, WrMapN * 4);
        For K := 0 To WrMapN - 1 Do WrMap^[K] := 0;
        Gt := (WrMapN + 511) Div 512;
        GdSec := 21;
        N := GdSec + (Gt * 4 + 511) Div 512;         { premiere table }
        N := N + Gt * 4;                             { fin des tables }
        N := ((N + 127) Div 128) * 128;              { overHead }
        WrMeta := N;
        WrPos := N * 512;
      End;
    FmQcow2 :
      Begin
        { grappes de 64 Ko ; L2 : 8 192 entrees (512 Mo) }
        WrMapN := (SrcTotSec + 127) Div 128;
        GetMem(WrMap, WrMapN * 4);
        For K := 0 To WrMapN - 1 Do WrMap^[K] := 0;
        L2 := (WrMapN + 8191) Div 8192;
        WrMeta := 2 + L2;
        WrPos := WrMeta * 65536;
      End;
  End;
  FreeMem(P, 4096);
  If (Fmt <> FmRaw) And (Fmt <> FmVhdFixed) And (WrMap = Nil) Then
  Begin
    WrErr := 'm'#130'moire insuffisante';
    Exit;
  End;
  WrBegin := True;
End;

{ un morceau de 1 Mo (morceau Idx du disque, Sec secteurs utiles) }
Function WrChunk(Idx : LongInt; P : PBytes; Sec : LongInt; Empty : Boolean) : Boolean;
Var K, G, O, B, Pos2 : LongInt; Bm : Array[0..511] Of Byte;
Begin
  WrChunk := False;
  Case WrFmt Of
    FmRaw, FmVhdFixed :
      Begin
        If Not WrAt(Idx * ChunkBytes, P, Sec * 512) Then Exit;
        WrPos := Idx * ChunkBytes + Sec * 512;
      End;
    FmVhdDyn :
      Begin
        { blocs de 2 Mo : morceaux pairs puis impairs }
        B := Idx Div 2;
        If (Idx And 1) = 0 Then
        Begin
          Zero(WrBuf, 2097152);
          WrBufUsed := False;
        End;
        Move(P^[0], WrBuf^[(Idx And 1) * ChunkBytes], Sec * 512);
        If Not Empty Then WrBufUsed := True;
        If ((Idx And 1) = 1) Or ((Idx + 1) * ChunkSec >= SrcTotSec) Then
          If WrBufUsed Then
          Begin
            For K := 0 To 511 Do Bm[K] := $FF;
            If Not WrAt(WrPos, @Bm, 512) Then Exit;
            If Not WrAt(WrPos + 512, WrBuf, 2097152) Then Exit;
            WrMap^[B] := WrPos Div 512 + 1;
            WrPos := WrPos + 512 + 2097152;
            Inc(WrAlloc);
          End;
      End;
    FmVdi :
      If Not Empty Then
      Begin
        If Sec < ChunkSec Then Zero(@P^[Sec * 512], (ChunkSec - Sec) * 512);
        If Not WrAt(WrPos, P, ChunkBytes) Then Exit;
        WrMap^[Idx] := WrAlloc + 1;
        Inc(WrAlloc);
        WrPos := WrPos + ChunkBytes;
      End;
    FmVmdk, FmQcow2 :
      If Not Empty Then
        For G := 0 To 15 Do
        Begin
          O := G * 65536;
          If (G * 128 < Sec) And Not IsZero(@P^[O], 65536) Then
          Begin
            If WrFmt = FmVmdk Then Pos2 := WrPos Div 512 Else Pos2 := WrPos Div 65536;
            If Not WrAt(WrPos, @P^[O], 65536) Then Exit;
            WrMap^[Idx * 16 + G] := Pos2 + 1;
            Inc(WrAlloc);
            WrPos := WrPos + 65536;
          End;
        End;
  End;
  WrChunk := True;
End;

{ QCOW2 : en-tete, table L1 et tables L2 (grappes 0 a WrMeta - 1) dans
  P (WrMeta * 64 Ko) ; tables de comptage a partir de la grappe RcAt
  (RcN grappes) dans Q ; RcAt et RcN calcules ici }
Procedure QcowLayout(DataEnd : LongInt; Var RcAt, RcTab, RcBlk : LongInt);
Var Tot : LongInt;
Begin
  { grappes : 0 .. DataEnd - 1 ; puis la table de comptage et ses blocs }
  RcBlk := 1; RcTab := 1;
  Repeat
    Tot := DataEnd + RcTab + RcBlk;
    If RcBlk * 32768 < Tot Then Inc(RcBlk)
    Else If RcTab * 8192 < RcBlk Then Inc(RcTab)
    Else Break;
  Until False;
  RcAt := DataEnd;
End;

Procedure QcowMeta(P : PBytes; DataEnd, RcAt, RcTab : LongInt);
Var K, L2, Hi, Lo, E, Ph : LongInt; Nm : String;
Begin
  L2 := (WrMapN + 8191) Div 8192;
  Zero(P, WrMeta * 65536);
  Nm := 'QFI';
  For K := 1 To 3 Do P^[K - 1] := Ord(Nm[K]);
  P^[3] := $FB;
  S32B(P, 4, 2);                          { version 2 }
  S32B(P, 20, 16);                        { grappes de 64 Ko }
  SecToBytes(SrcTotSec, Hi, Lo);
  S64B(P, 24, Hi, Lo);
  S32B(P, 32, 0);                         { pas de chiffrement }
  S32B(P, 36, L2);                        { entrees de L1 }
  S64B(P, 40, 0, 65536);                  { table L1 : grappe 1 }
  S64B(P, 48, RcAt Shr 16, RcAt Shl 16);  { table de comptage }
  S32B(P, 56, RcTab);
  { L1 : L2 aux grappes 2 .. ; bit 63 : copie unique }
  For K := 0 To L2 - 1 Do
  Begin
    S32B(P, 65536 + K * 8, $80000000 Or ((2 + K) Shr 16));
    S32B(P, 65536 + K * 8 + 4, (2 + K) Shl 16);
  End;
  { L2 }
  For K := 0 To WrMapN - 1 Do
    If WrMap^[K] <> 0 Then
    Begin
      Ph := WrMap^[K] - 1;
      E := (2 + K Div 8192) * 65536 + (K Mod 8192) * 8;
      S32B(P, E, $80000000 Or (Ph Shr 16));
      S32B(P, E + 4, Ph Shl 16);
    End;
  DataEnd := DataEnd;
End;

{ comptages (16 bits) : grappes 0 .. 1 + L2 et donnees et les tables de
  comptage elles-memes ; la grappe K est occupee si Used(K) }
Procedure QcowRefs(Q : PBytes; DataStart, DataEnd, RcAt, RcTab, RcBlk : LongInt);
Var K, B, E, L2 : LongInt;
Begin
  L2 := (WrMapN + 8191) Div 8192;
  Zero(Q, (RcTab + RcBlk) * 65536);
  { table : blocs aux grappes RcAt + RcTab .. }
  For B := 0 To RcBlk - 1 Do
  Begin
    E := RcAt + RcTab + B;
    S32B(Q, B * 8, E Shr 16);
    S32B(Q, B * 8 + 4, E Shl 16);
  End;
  { comptages : un mot gros-boutiste par grappe }
  For K := 0 To 1 + L2 Do S16B(Q, RcTab * 65536 + K * 2, 1);
  For K := 0 To WrMapN - 1 Do
    If WrMap^[K] <> 0 Then S16B(Q, RcTab * 65536 + (WrMap^[K] - 1) * 2, 1);
  For K := RcAt To RcAt + RcTab + RcBlk - 1 Do S16B(Q, RcTab * 65536 + K * 2, 1);
  DataStart := DataStart; DataEnd := DataEnd;
End;

Function WrEnd : Boolean;
Var P, Q : PBytes; K, N, Gt, GdSec, C, H, S, Cid, RcAt, RcTab, RcBlk, DataEnd, Hi, Lo : LongInt; D : String;
    B : TBuf;
Begin
  WrEnd := False;
  Case WrFmt Of
    FmRaw :
      ;
    FmVhdFixed :
      Begin
        GetMem(P, 512);
        VhdFooter(P, False);
        If Not WrAt(SrcTotSec * 512, P, 512) Then Exit;
        FreeMem(P, 512);
      End;
    FmVhdDyn :
      Begin
        N := ((WrMapN * 4 + 511) Div 512) * 512;
        GetMem(P, N);
        For K := 0 To N Div 4 - 1 Do S32B(P, K * 4, -1);
        For K := 0 To WrMapN - 1 Do
          If WrMap^[K] <> 0 Then S32B(P, K * 4, WrMap^[K] - 1);
        If Not WrAt(1536, P, N) Then Exit;
        FreeMem(P, N);
        GetMem(P, 512);
        VhdFooter(P, True);
        If Not WrAt(WrPos, P, 512) Then Exit;
        FreeMem(P, 512);
        FreeMem(WrBuf, 2097152);
      End;
    FmVdi :
      Begin
        N := ((512 + WrMapN * 4 + 1048575) Div 1048576) * 1048576;
        GetMem(P, 512 + WrMapN * 4);
        Zero(P, 512 + WrMapN * 4);
        D := '<<< Oracle VM VirtualBox Disk Image >>>'#10;
        For K := 1 To Length(D) Do P^[K - 1] := Ord(D[K]);
        S32(P, 64, $BEDA107F);
        S32(P, 68, $00010001);
        S32(P, 72, $190);                     { taille de l'en-tete }
        S32(P, 76, 1);                        { image dynamique }
        S32(P, 84 + 256, 512);                { offBlocks }
        S32(P, 88 + 256, N);                  { offData }
        S32(P, 92 + 256 + 12, 512);           { geometrie : octets par secteur }
        SecToBytes(SrcTotSec, Hi, Lo);
        S64(P, 112 + 256, Hi, Lo);            { cbDisk }
        S32(P, 120 + 256, 1048576);           { cbBlock }
        S32(P, 128 + 256, WrMapN);            { cBlocks }
        S32(P, 132 + 256, WrAlloc);           { cBlocksAllocated }
        Move(WrUuid, P^[136 + 256], 16);      { uuidCreate }
        Move(WrUuid, P^[152 + 256], 16);      { uuidModify }
        P^[152 + 256] := P^[152 + 256] Xor $5A;
        For K := 0 To WrMapN - 1 Do
          If WrMap^[K] <> 0 Then S32(P, 512 + K * 4, WrMap^[K] - 1) Else S32(P, 512 + K * 4, -1);
        If Not WrAt(0, P, 512 + WrMapN * 4) Then Exit;
        FreeMem(P, 512 + WrMapN * 4);
        { le fichier va jusqu'a la fin des donnees }
        If WrAlloc = 0 Then
        Begin
          GetMem(P, 512);
          Zero(P, 512);
          If Not WrAt(N - 512, P, 512) Then Exit;
          FreeMem(P, 512);
        End;
      End;
    FmVmdk :
      Begin
        Gt := (WrMapN + 511) Div 512;
        GdSec := 21;
        N := WrMeta * 512;
        GetMem(P, N);
        Zero(P, N);
        S32(P, 0, $564D444B);                 { KDMV }
        S32(P, 4, 1);
        S32(P, 8, 1);                         { test des fins de ligne valide ; pas de table redondante }
        S64(P, 12, 0, SrcTotSec);
        S64(P, 20, 0, 128);
        S64(P, 28, 0, 1);
        S64(P, 36, 0, 20);
        S32(P, 44, 512);
        S64(P, 48, 0, 0);
        S64(P, 56, 0, GdSec);
        S64(P, 64, 0, WrMeta);
        P^[73] := 10; P^[74] := 32; P^[75] := 13; P^[76] := 10;
        RandFill(@Cid, 4);
        VhdGeometry(SrcTotSec, C, H, S);
        BufInit(B);
        BufAdd(B, '# Disk DescriptorFile'#10'version=1'#10'CID=' + LoStr(Hex8(Cid)) + #10'parentCID=ffffffff'#10 +
               'createType="monolithicSparse"'#10#10'# Extent description'#10'RW ' + IStr(SrcTotSec) +
               ' SPARSE "os2-0.vmdk"'#10#10'# The Disk Data Base'#10'#DDB'#10#10);
        BufAdd(B, 'ddb.virtualHWVersion = "4"'#10'ddb.geometry.cylinders = "' + IStr(SrcTotSec Div (16 * 63)) + '"'#10 +
               'ddb.geometry.heads = "16"'#10'ddb.geometry.sectors = "63"'#10'ddb.adapterType = "ide"'#10 +
               'ddb.toolsVersion = "0"'#10);
        Move(B.P^[0], P^[512], MinI(B.Len, 20 * 512));
        BufFree(B);
        { repertoire des grains puis tables }
        For K := 0 To Gt - 1 Do S32(P, GdSec * 512 + K * 4, GdSec + (Gt * 4 + 511) Div 512 + K * 4);
        For K := 0 To WrMapN - 1 Do
          If WrMap^[K] <> 0 Then
            S32(P, (GdSec + (Gt * 4 + 511) Div 512) * 512 + K * 4, WrMap^[K] - 1);
        If Not WrAt(0, P, N) Then Exit;
        FreeMem(P, N);
      End;
    FmQcow2 :
      Begin
        DataEnd := WrPos Div 65536;
        QcowLayout(DataEnd, RcAt, RcTab, RcBlk);
        GetMem(P, WrMeta * 65536);
        QcowMeta(P, DataEnd, RcAt, RcTab);
        If Not WrAt(0, P, WrMeta * 65536) Then Exit;
        FreeMem(P, WrMeta * 65536);
        GetMem(Q, (RcTab + RcBlk) * 65536);
        QcowRefs(Q, WrMeta, DataEnd, RcAt, RcTab, RcBlk);
        If Not WrAt(RcAt * 65536, Q, (RcTab + RcBlk) * 65536) Then Exit;
        FreeMem(Q, (RcTab + RcBlk) * 65536);
      End;
  End;
  If WrMap <> Nil Then FreeMem(WrMap, WrMapN * 4);
  WrMap := Nil;
  PClose(WrH);
  WrH := 0;
  WrEnd := True;
End;

Procedure WrAbort;
Begin
  If WrH > 0 Then PClose(WrH);
  WrH := 0;
  If WrMap <> Nil Then FreeMem(WrMap, WrMapN * 4);
  WrMap := Nil;
End;

{ --- reglages du travail --- }

Const
  DsFile = 0; DsAws = 1; DsOci = 2; DsVirt = 3; DsUsb = 4; DsAli = 5;
  DsLast = DsAli;
  DsName : Array[0..DsLast] Of String[48] = ('Fichier d''image de disque', 'Amazon Web Services (EC2)',
    'Oracle Cloud Infrastructure', 'Fichier d''image disque pour Virtualisation',
    'Cl'#130' USB (OS/2-0 amor'#135'able)', 'Alibaba Cloud (ECS)');
  CtName : Array[0..2] Of String[60] = ('Tout le disque, sans exception',
    'Syst'#138'me et composants de base', 'Serveur Web seulement');
  MaxSizeMb = 65536;           { 64 Go }

Var
  { reglages du travail }
  JDest, JContent, JSizeMb, JFormat : LongInt;
  { Virtualisation (APPS/VIRTUAL.PAS) : machine creee pour l'image }
  VirtName : String[60];
  VirtMem : LongInt;
  VirtOpen : Boolean;            { ouvrir Virtualisation a la fin (fenetre) }
  VirtVbox : String;
  JFile : String;
  JName : String;              { nom de l'image dans le nuage }
  JRunning, JDone, JOk : Boolean;
  JResult : String;            { AMI, image OCI ou fichier }
  JBuf : PBytes;
  DataDir : String;            { dossier de MIGTOOLS.INI et du journal }
  OptQuit, OptCli, OptTest : Boolean;
  OptYes : Boolean;            { /YES : effacer la cle USB sans question }
  JUsb : LongInt;              { cle USB : disque de la table du noyau (-1 : aucun) }

Procedure ProgSet(Done, Tot : LongInt; Const T : String);
Begin
  ProgDone := Done; ProgTot := Tot; ProgText := Copy(T, 1, 120);
  JobYield;
End;

{ ==================================================================== }
{ TLS (client) : TLS 1.3 (TLS_AES_128_GCM_SHA256) ou TLS 1.2            }
{ (ECDHE-RSA-AES128-GCM-SHA256, extended master secret), X25519, P-256, }
{ P-384 (apres un HelloRetryRequest) ; certificat du serveur VERIFIE    }
{ (chaine, nom, signatures)                                             }
{ ==================================================================== }

Const
  RawCap = 18944;
  HsCap = 65536;

Var
  TSock : LongInt;
  TRaw : Array[0..RawCap - 1] Of Byte;
  TRawLen : LongInt;
  TPl : Array[0..16895] Of Byte;
  TPlPos, TPlLen : LongInt;
  TOut : Array[0..17407] Of Byte;
  THs : Array[0..HsCap - 1] Of Byte;
  THsLen : LongInt;
  TVer : LongInt;                    { 0303h ou 0304h }
  TRd, TWr : TAes;
  TRdOn, TWrOn : Boolean;
  TRdSeq, TWrSeq : LongInt;
  TEof, TFail : Boolean;
  TErr : String;
  TDeadline : LongInt;
  TTimeout : LongInt;                { delai d'une operation (ms) }
  TBytesIn, TBytesOut : LongInt;
  TTr : TSha;
  TEmptyHash : TB32;
  TRdSec, TWrSec : TB32;             { secrets de trafic (TLS 1.3 : KeyUpdate) }
  TCertMsg : TBuf;                   { message Certificate du serveur }
  TInfo : String[60];
  TFirst : Boolean;
  TTables : Boolean;
  { echange de cles : X25519 (001Dh), P-256 (0017h, exige par AWS) ou
    P-384 (0018h, demande par HelloRetryRequest : passerelles de sortie
    qui terminent TLS) ; cle ECDHE du client et point du serveur
    (04 || X || Y : 65 ou 97 octets) }
  TGroup : LongInt;
  TEcPriv : Array[0..47] Of Byte;
  TEcPub, TEcPeer : Array[0..96] Of Byte;
  TEcLen : LongInt;                  { octets d'une coordonnee : 32 ou 48 }
  { cookie d'un HelloRetryRequest (donnees de l'extension, renvoyees) }
  TCookie : Array[0..511] Of Byte;
  TCookieN : LongInt;

Procedure TlsFail(S : String);
Begin
  If Not TFail Then TErr := S;
  TFail := True;
End;

Function TLeft : LongInt;
Begin
  If TDeadline = 0 Then TLeft := 1000000000 Else TLeft := TDeadline - PTicks;
End;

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
    If JobCancel Then
    Begin
      TlsFail('annul'#130);
      Exit;
    End;
    If TLeft <= 0 Then
    Begin
      TlsFail('d'#130'lai d'#130'pass'#130' (le serveur ne r'#130'pond pas)');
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
      TlsFail('envoi impossible (connexion coup'#130'e)');
      Exit;
    End;
    If R = 0 Then
    Begin
      If (PTicks - T0 > TTimeout) Or JobCancel Then
      Begin
        TlsFail('le serveur ne lit plus');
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

Function RecPeek(Var Typ, L : LongInt) : Boolean;
Begin
  RecPeek := False;
  While TRawLen < 5 Do If Not NetFill Then Exit;
  Typ := TRaw[0];
  L := G16B(@TRaw, 3);
  If (L > 16384 + 2048) Or (TRaw[1] <> 3) Then
  Begin
    TlsFail('enregistrement TLS invalide (est-ce bien un serveur HTTPS ?)');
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
      TlsFail('enregistrement alt'#130'r'#130' (GCM)');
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
    Aad[4] := Sr(TRdSeq, 24) And 255; Aad[5] := Sr(TRdSeq, 16) And 255;
    Aad[6] := Sr(TRdSeq, 8) And 255; Aad[7] := TRdSeq And 255;
    Aad[8] := Typ; Aad[9] := 3; Aad[10] := 3; Aad[11] := N Shr 8; Aad[12] := N And 255;
    If Not GcmRun(TRd, @Aad, 13, @TRaw[13], N, @TPl, @TRaw[13 + N], True) Then
    Begin
      TlsFail('enregistrement alt'#130'r'#130' (GCM)');
      Exit;
    End;
    Inc(TRdSeq);
    TPlLen := N;
    RecOpen := Typ;
  End;
End;

Function RecSend(Typ : LongInt; P : PBytes; N : LongInt) : Boolean;
Var Aad : Array[0..12] Of Byte; L, K : LongInt;
Begin
  RecSend := False;
  If (N < 0) Or (N > 16384) Then Exit;
  If Not TWrOn Then
  Begin
    TOut[0] := Typ; TOut[1] := 3; TOut[2] := 3; TOut[3] := N Shr 8; TOut[4] := N And 255;
    If TFirst Then TOut[2] := 1;                { premier ClientHello : 0301 (compatibilite) }
    TFirst := False;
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
    TOut[9] := Sr(TWrSeq, 24) And 255; TOut[10] := Sr(TWrSeq, 16) And 255;
    TOut[11] := Sr(TWrSeq, 8) And 255; TOut[12] := TWrSeq And 255;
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

Function AlertText(D : LongInt) : String;
Begin
  Case D Of
    10 : AlertText := 'message inattendu';
    20 : AlertText := 'MAC incorrect';
    40 : AlertText := 'aucun param'#138'tre commun (handshake_failure)';
    42, 43, 44, 45, 46 : AlertText := 'certificat refus'#130;
    47 : AlertText := 'param'#138'tre ill'#130'gal';
    48 : AlertText := 'autorit'#130' inconnue';
    50 : AlertText := 'message mal form'#130;
    51 : AlertText := 'd'#130'chiffrement impossible';
    70 : AlertText := 'version de protocole refus'#130'e';
    71 : AlertText := 's'#130'curit'#130' insuffisante';
    80 : AlertText := 'erreur interne du serveur';
    112 : AlertText := 'nom de serveur inconnu (SNI)';
  Else
    AlertText := 'code ' + IStr(D);
  End;
End;

{ message de poignee de main suivant : type, longueur (corps en THs[4..]) }
Function HsNext(Var Typ, L : LongInt) : Boolean;
Var RT, RL, IT : LongInt;
Begin
  HsNext := False;
  Repeat
    If THsLen >= 4 Then
    Begin
      L := G24B(@THs, 1);
      If L > HsCap - 4 Then
      Begin
        TlsFail('message de poign'#130'e de main trop long');
        Exit;
      End;
      If THsLen >= 4 + L Then
      Begin
        Typ := THs[0];
        HsNext := True;
        Exit;
      End;
    End;
    If Not RecPeek(RT, RL) Then
    Begin
      If TEof And Not TFail Then TlsFail('connexion ferm'#130'e par le serveur pendant la poign'#130'e de main');
      Exit;
    End;
    IT := RecOpen(RT, RL);
    RecDrop(RL);
    If IT < 0 Then
    Begin
      TlsFail('enregistrement illisible');
      Exit;
    End;
    If IT = 20 Then
    Begin
      If (TVer <> $0304) Or TRdOn Then
      Begin
        { TLS 1.2 : ChangeCipherSpec du serveur, signale a l'appelant }
        If (TVer = $0303) And (THsLen = 0) Then
        Begin
          Typ := 20; L := 0;
          HsNext := True;
          Exit;
        End;
      End;
    End
    Else If IT = 21 Then
    Begin
      { pendant la poignee de main : negociation TLS refusee (pas les identifiants) }
      If TPlLen >= 2 Then TlsFail('n'#130'gociation TLS refus'#130'e par le serveur (alerte : ' + AlertText(TPl[1]) + ')')
      Else TlsFail('n'#130'gociation TLS refus'#130'e par le serveur (alerte)');
      Exit;
    End
    Else If IT = 22 Then
    Begin
      If THsLen + TPlLen > HsCap Then
      Begin
        TlsFail('poign'#130'e de main trop longue');
        Exit;
      End;
      Move(TPl[0], THs[THsLen], TPlLen);
      THsLen := THsLen + TPlLen;
    End
    Else
    Begin
      TlsFail('donn'#130'es avant la fin de la poign'#130'e de main');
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

{ message courant ajoute a la transcription puis retire }
Procedure HsTake(L : LongInt);
Begin
  ShaUpd(TTr, @THs, 4 + L);
  HsDrop(L);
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

Procedure TlsKeys(Var A : TAes; Var Sec : TB32);
Var K : Array[0..15] Of Byte; Iv : Array[0..11] Of Byte;
Begin
  ExpandLabel(Sec, 'key', Nil, 0, 16, @K);
  ExpandLabel(Sec, 'iv', Nil, 0, 12, @Iv);
  GcmInit(A, @K, @Iv);
  FillChar(K, 16, 0);
End;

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

{ certificats du serveur : liste TLS 1.3 (avec extensions) ou TLS 1.2 }
Function TakeCerts(V13 : Boolean; L : LongInt) : Boolean;
Var P : PBytes; O, E, N : LongInt;
Begin
  TakeCerts := False;
  BufFree(TCertMsg);
  BufInit(TCertMsg);
  BufAddB(TCertMsg, @THs[4], L);
  P := TCertMsg.P;
  O := 0;
  If V13 Then
  Begin
    If L < 1 Then Exit;
    O := 1 + P^[0];
  End;
  If O + 3 > L Then Exit;
  E := O + 3 + G24B(P, O);
  If E > L Then Exit;
  O := O + 3;
  NCerts := 0;
  While (O + 3 <= E) And (NCerts < MaxCerts) Do
  Begin
    N := G24B(P, O);
    If O + 3 + N > E Then Exit;
    If Not CertParse(Certs[NCerts], @P^[O + 3], N) Then
    Begin
      TlsFail('certificat du serveur illisible');
      Exit;
    End;
    Inc(NCerts);
    O := O + 3 + N;
    If V13 Then
    Begin
      If O + 2 > E Then Exit;
      O := O + 2 + G16B(P, O);
    End;
  End;
  TakeCerts := NCerts > 0;
End;

{ signature du serveur (algorithme TLS Scheme) sur Data avec la cle du
  certificat 0 }
Function SigCheck(Scheme : LongInt; Data : PBytes; DN : LongInt; Sig : PBytes; SL : LongInt) : Boolean;
Var H : TB64; Hh : TB32; K, Alg : LongInt;
Begin
  SigCheck := False;
  If Scheme = $0804 Then
  Begin
    Sha256(Data, DN, Hh);
    SigCheck := RsaVerifyPss(@Certs[0].P^[Certs[0].NO], Certs[0].NL, @Certs[0].P^[Certs[0].EO], Certs[0].EL, Sig, SL,
                             @Hh);
    Exit;
  End;
  Case Scheme Of
    $0401 : Alg := 1;
    $0501 : Alg := 2;
    $0601 : Alg := 3;
  Else
    Exit;
  End;
  K := HashOf(Alg, Data, DN, H);
  SigCheck := RsaVerifyPkcs1(@Certs[0].P^[Certs[0].NO], Certs[0].NL, @Certs[0].P^[Certs[0].EO], Certs[0].EL, Sig, SL,
                             Alg, @H, K);
End;

{ verification de la chaine pour Host ; rend Faux (TErr) sinon }
Function ChainOk(Host : String) : Boolean;
Var E : String;
Begin
  E := VerifyChain(Host);
  If E <> '' Then
  Begin
    TlsAlert(42);
    TlsFail('certificat du serveur refus'#130' : ' + E);
    ChainOk := False;
  End
  Else ChainOk := True;
End;

{ nom d'un groupe d'echange de cles (messages, TInfo) }
Function TlsGroupName(G : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  Case G Of
    $001D : TlsGroupName := 'X25519';
    $001E : TlsGroupName := 'X448';
    $0017 : TlsGroupName := 'P-256';
    $0018 : TlsGroupName := 'P-384';
    $0019 : TlsGroupName := 'P-521';
    $11EC : TlsGroupName := 'X25519MLKEM768';
  Else
    TlsGroupName := Hx[((G Shr 12) And 15) + 1] + Hx[((G Shr 8) And 15) + 1] + Hx[((G Shr 4) And 15) + 1] +
                    Hx[(G And 15) + 1] + 'h';
  End;
End;

Function Tls13(Host : String; Var Priv : TB32; Var Peer : TB32) : Boolean;
Var Early, Der, Hh, FinKey, Vd, HsSec, CHs, SHs, Ms, CAp, SAp, Zero, X2 : TB32;
    Shared : Array[0..47] Of Byte; ShLen : LongInt;
    Body, Out_ : TBuf; Tbs : Array[0..129] Of Byte; K, Typ, L, Sch, SL : LongInt; S : String;
Begin
  Tls13 := False;
  TVer := $0304;
  ShLen := 32;
  If (TGroup = $0017) Or (TGroup = $0018) Then
  Begin
    If (Not EcSelect(TGroup)) Or Not EcDh(@TEcPriv, @TEcPeer, @Shared) Then
    Begin
      TlsAlert(47);
      TlsFail('cl'#130' ' + TlsGroupName(TGroup) + ' du serveur invalide');
      Exit;
    End;
    ShLen := EccLen;
    FillChar(TEcPriv, 48, 0);
  End
  Else
  Begin
    X25519(X2, Priv, Peer);
    For K := 0 To 31 Do Shared[K] := X2[K];
    FillChar(X2, 32, 0);
    K := 0;
    For L := 0 To 31 Do K := K Or Shared[L];
    If K = 0 Then
    Begin
      TlsAlert(47);
      TlsFail('cl'#130' X25519 du serveur invalide');
      Exit;
    End;
  End;
  FillChar(Priv, 32, 0);
  For K := 0 To 31 Do Zero[K] := 0;
  Hmac(@Zero, 32, @Zero, 32, Early);
  ExpandLabel(Early, 'derived', @TEmptyHash, 32, 32, @Der);
  Hmac(@Der, 32, @Shared, ShLen, HsSec);
  FillChar(Shared, 48, 0);
  ShaFinal(TTr, Hh);
  ExpandLabel(HsSec, 'c hs traffic', @Hh, 32, 32, @CHs);
  ExpandLabel(HsSec, 's hs traffic', @Hh, 32, 32, @SHs);
  TlsKeys(TRd, SHs);
  TlsKeys(TWr, CHs);
  TRdOn := True;
  { EncryptedExtensions }
  If Not HsNext(Typ, L) Then Exit;
  If Typ <> 8 Then
  Begin
    TlsAlert(10);
    TlsFail('EncryptedExtensions attendu');
    Exit;
  End;
  HsTake(L);
  { Certificate (une demande de certificat du client n'est pas geree) }
  If Not HsNext(Typ, L) Then Exit;
  If Typ = 13 Then
  Begin
    TlsAlert(10);
    TlsFail('le serveur demande un certificat client (non pris en charge)');
    Exit;
  End;
  If (Typ <> 11) Or Not TakeCerts(True, L) Then
  Begin
    TlsAlert(50);
    TlsFail('certificat du serveur attendu');
    Exit;
  End;
  HsTake(L);
  If Not ChainOk(Host) Then Exit;
  { CertificateVerify : RSA-PSS sur la transcription }
  ShaFinal(TTr, Hh);
  If Not HsNext(Typ, L) Then Exit;
  If (Typ <> 15) Or (L < 4) Then
  Begin
    TlsAlert(10);
    TlsFail('CertificateVerify attendu');
    Exit;
  End;
  Sch := G16B(@THs, 4); SL := G16B(@THs, 6);
  For K := 0 To 63 Do Tbs[K] := 32;
  S := 'TLS 1.3, server CertificateVerify';
  For K := 1 To Length(S) Do Tbs[63 + K] := Ord(S[K]);
  Tbs[64 + Length(S)] := 0;
  For K := 0 To 31 Do Tbs[65 + Length(S) + K] := Hh[K];
  If (Sch <> $0804) Or (8 + SL > 4 + L) Or Not SigCheck(Sch, @Tbs, 97 + Length(S), @THs[8], SL) Then
  Begin
    TlsAlert(51);
    TlsFail('signature du serveur (CertificateVerify) incorrecte');
    Exit;
  End;
  HsTake(L);
  { Finished du serveur }
  ShaFinal(TTr, Hh);
  If Not HsNext(Typ, L) Then Exit;
  ExpandLabel(SHs, 'finished', Nil, 0, 32, @FinKey);
  Hmac(@FinKey, 32, @Hh, 32, Vd);
  If (Typ <> 20) Or (L <> 32) Or Not SameBytes(@Vd, @THs[4], 32) Then
  Begin
    TlsAlert(51);
    TlsFail('Finished du serveur incorrect');
    Exit;
  End;
  HsTake(L);
  { secrets de l'application (transcription jusqu'au Finished du serveur) }
  ShaFinal(TTr, Hh);
  ExpandLabel(HsSec, 'derived', @TEmptyHash, 32, 32, @Der);
  Hmac(@Der, 32, @Zero, 32, Ms);
  ExpandLabel(Ms, 'c ap traffic', @Hh, 32, 32, @CAp);
  ExpandLabel(Ms, 's ap traffic', @Hh, 32, 32, @SAp);
  { ChangeCipherSpec (compatibilite) puis Finished du client }
  K := 1;
  If Not RecSend(20, @K, 1) Then Exit;
  TWrOn := True;
  ExpandLabel(CHs, 'finished', Nil, 0, 32, @FinKey);
  Hmac(@FinKey, 32, @Hh, 32, Vd);
  BufInit(Body); BufInit(Out_);
  BufAddC(Out_, 20); Put24B(Out_, 32); BufAddB(Out_, @Vd, 32);
  If Not RecSend(22, Out_.P, Out_.Len) Then Exit;
  BufFree(Body); BufFree(Out_);
  TlsKeys(TRd, SAp);
  TlsKeys(TWr, CAp);
  TRdSec := SAp; TWrSec := CAp;
  FillChar(HsSec, 32, 0); FillChar(Ms, 32, 0); FillChar(CHs, 32, 0); FillChar(SHs, 32, 0);
  TInfo := 'TLS 1.3, AES-128-GCM, ' + TlsGroupName(TGroup);
  Tls13 := True;
End;

Function Tls12(Host : String; Var Priv : TB32; Var CRand, SRand : TB32; Ems : Boolean) : Boolean;
Var Pub, Peer, Base, Hh, X2 : TB32; Pms : Array[0..47] Of Byte; PmsLen : LongInt; Ms : Array[0..47] Of Byte; Kb : Array[0..39] Of Byte;
    Seed : Array[0..63] Of Byte; Vd : Array[0..11] Of Byte; Sk : TBuf; Msg : Array[0..15] Of Byte;
    K, Typ, L, PL, Sch, SL : LongInt;
Begin
  Tls12 := False;
  TVer := $0303;
  { Certificate }
  If Not HsNext(Typ, L) Then Exit;
  If (Typ <> 11) Or Not TakeCerts(False, L) Then
  Begin
    TlsAlert(50);
    TlsFail('certificat du serveur attendu');
    Exit;
  End;
  HsTake(L);
  If Not ChainOk(Host) Then Exit;
  { ServerKeyExchange : courbe X25519, P-256 ou P-384, signature RSA }
  If Not HsNext(Typ, L) Then Exit;
  TGroup := 0;
  If (Typ = 12) And (L >= 4 + 32 + 4) And (THs[4] = 3) And (G16B(@THs, 5) = $001D) And (THs[7] = 32) Then
    TGroup := $001D
  Else If (Typ = 12) And (L >= 4 + 65 + 4) And (THs[4] = 3) And (G16B(@THs, 5) = $0017) And (THs[7] = 65) Then
    TGroup := $0017
  Else If (Typ = 12) And (L >= 4 + 97 + 4) And (THs[4] = 3) And (G16B(@THs, 5) = $0018) And (THs[7] = 97) Then
    TGroup := $0018;
  If TGroup = 0 Then
  Begin
    TlsAlert(40);
    TlsFail('ServerKeyExchange X25519, P-256 ou P-384 attendu');
    Exit;
  End;
  If (TGroup = $0017) Or (TGroup = $0018) Then
  Begin
    For K := 0 To THs[7] - 1 Do TEcPeer[K] := THs[8 + K];
    PL := 4 + THs[7];
  End
  Else
  Begin
    For K := 0 To 31 Do Peer[K] := THs[8 + K];
    PL := 36;
  End;
  Sch := G16B(@THs, 4 + PL); SL := G16B(@THs, 6 + PL);
  If 4 + PL + 4 + SL > 4 + L Then
  Begin
    TlsAlert(50);
    TlsFail('ServerKeyExchange mal form'#130);
    Exit;
  End;
  BufInit(Sk);
  BufAddB(Sk, @CRand, 32); BufAddB(Sk, @SRand, 32); BufAddB(Sk, @THs[4], PL);
  If Not SigCheck(Sch, Sk.P, Sk.Len, @THs[8 + PL], SL) Then
  Begin
    BufFree(Sk);
    TlsAlert(51);
    TlsFail('signature du serveur (ServerKeyExchange) incorrecte');
    Exit;
  End;
  BufFree(Sk);
  HsTake(L);
  { ServerHelloDone }
  If Not HsNext(Typ, L) Then Exit;
  If Typ = 13 Then
  Begin
    TlsAlert(10);
    TlsFail('le serveur demande un certificat client (non pris en charge)');
    Exit;
  End;
  If Typ <> 14 Then
  Begin
    TlsAlert(10);
    TlsFail('ServerHelloDone attendu');
    Exit;
  End;
  HsTake(L);
  { ClientKeyExchange }
  BufInit(Sk);
  If (TGroup = $0017) Or (TGroup = $0018) Then
  Begin
    { cle P-256 du ClientHello, ou nouvelle cle sur la courbe du serveur }
    If (TGroup = $0018) Or (TEcLen <> 32) Then
    Begin
      Dummy := Ord(EcSelect(TGroup));
      EcKeyGen(@TEcPriv);
      EcPub(@TEcPriv, @TEcPub);
      TEcLen := EccLen;
    End;
    Msg[0] := 16; Msg[1] := 0; Msg[2] := 0; Msg[3] := 2 * TEcLen + 2;
    BufAddB(Sk, @Msg, 4); BufAddC(Sk, 2 * TEcLen + 1); BufAddB(Sk, @TEcPub, 2 * TEcLen + 1);
  End
  Else
  Begin
    For K := 0 To 31 Do Base[K] := 0;
    Base[0] := 9;
    X25519(Pub, Priv, Base);
    Msg[0] := 16; Msg[1] := 0; Msg[2] := 0; Msg[3] := 33;
    BufAddB(Sk, @Msg, 4); BufAddC(Sk, 32); BufAddB(Sk, @Pub, 32);
  End;
  ShaUpd(TTr, Sk.P, Sk.Len);
  If Not RecSend(22, Sk.P, Sk.Len) Then
  Begin
    BufFree(Sk);
    Exit;
  End;
  BufFree(Sk);
  PmsLen := 32;
  If (TGroup = $0017) Or (TGroup = $0018) Then
  Begin
    If (Not EcSelect(TGroup)) Or Not EcDh(@TEcPriv, @TEcPeer, @Pms) Then
    Begin
      TlsAlert(47);
      TlsFail('cl'#130' ' + TlsGroupName(TGroup) + ' du serveur invalide');
      Exit;
    End;
    PmsLen := EccLen;
    FillChar(TEcPriv, 48, 0);
  End
  Else
  Begin
    X25519(X2, Priv, Peer);
    For K := 0 To 31 Do Pms[K] := X2[K];
    FillChar(X2, 32, 0);
    K := 0;
    For L := 0 To 31 Do K := K Or Pms[L];
    If K = 0 Then
    Begin
      TlsAlert(47);
      TlsFail('cl'#130' X25519 du serveur invalide');
      Exit;
    End;
  End;
  FillChar(Priv, 32, 0);
  If Ems Then
  Begin
    ShaFinal(TTr, Hh);
    Prf12(@Pms, PmsLen, 'extended master secret', @Hh, 32, @Ms, 48);
  End
  Else
  Begin
    For K := 0 To 31 Do
    Begin
      Seed[K] := CRand[K]; Seed[32 + K] := SRand[K];
    End;
    Prf12(@Pms, PmsLen, 'master secret', @Seed, 64, @Ms, 48);
  End;
  FillChar(Pms, 48, 0);
  For K := 0 To 31 Do
  Begin
    Seed[K] := SRand[K]; Seed[32 + K] := CRand[K];
  End;
  Prf12(@Ms, 48, 'key expansion', @Seed, 64, @Kb, 40);
  { cles : client 0..15, serveur 16..31, sel client 32..35, serveur 36..39 }
  For K := 0 To 11 Do Seed[K] := 0;
  For K := 0 To 3 Do Seed[K] := Kb[32 + K];
  GcmInit(TWr, @Kb[0], @Seed);
  For K := 0 To 3 Do Seed[K] := Kb[36 + K];
  GcmInit(TRd, @Kb[16], @Seed);
  FillChar(Kb, 40, 0);
  { ChangeCipherSpec et Finished du client }
  K := 1;
  If Not RecSend(20, @K, 1) Then Exit;
  TWrOn := True; TWrSeq := 0;
  ShaFinal(TTr, Hh);
  Prf12(@Ms, 48, 'client finished', @Hh, 32, @Vd, 12);
  Msg[0] := 20; Msg[1] := 0; Msg[2] := 0; Msg[3] := 12;
  For K := 0 To 11 Do Msg[4 + K] := Vd[K];
  ShaUpd(TTr, @Msg, 16);
  If Not RecSend(22, @Msg, 16) Then Exit;
  { ChangeCipherSpec et Finished du serveur }
  If Not HsNext(Typ, L) Then Exit;
  If Typ <> 20 Then
  Begin
    TlsAlert(10);
    TlsFail('ChangeCipherSpec du serveur attendu');
    Exit;
  End;
  TRdOn := True; TRdSeq := 0;
  ShaFinal(TTr, Hh);
  If Not HsNext(Typ, L) Then Exit;
  Prf12(@Ms, 48, 'server finished', @Hh, 32, @Vd, 12);
  FillChar(Ms, 48, 0);
  If (Typ <> 20) Or (L <> 12) Or Not SameBytes(@Vd, @THs[4], 12) Then
  Begin
    TlsAlert(51);
    TlsFail('Finished du serveur incorrect');
    Exit;
  End;
  HsDrop(L);
  TInfo := 'TLS 1.2, ECDHE-RSA-AES128-GCM, ' + TlsGroupName(TGroup);
  Tls12 := True;
End;

{ ClientHello (ajoute a la transcription puis envoye). Premier envoi
  (Grp = 0) : deux parts de cle, X25519 (Pub) et P-256 (TEcPub), qui
  suffisent a AWS et a la plupart des serveurs sans aller-retour. Apres un
  HelloRetryRequest (RFC 8446, 4.1.4) : memes nombre aleatoire et
  identifiant de session, une seule part de cle du groupe demande (Grp :
  P-256 ou P-384) et le cookie s'il y en a un. }
Function TlsHello(Host : String; Var CRand, Sid, Pub : TB32; Grp : LongInt) : Boolean;
Var Body, Msg : TBuf; K, KL : LongInt;
Begin
  TlsHello := False;
  BufInit(Body); BufInit(Msg);
  Put16B(Body, $0303);
  BufAddB(Body, @CRand, 32);
  BufAddC(Body, 32); BufAddB(Body, @Sid, 32);
  Put16B(Body, 4); Put16B(Body, $1301); Put16B(Body, $C02F);
  BufAddC(Body, 1); BufAddC(Body, 0);
  { extensions }
  Put16B(Msg, 0); Put16B(Msg, Length(Host) + 5); Put16B(Msg, Length(Host) + 3); BufAddC(Msg, 0);
  Put16B(Msg, Length(Host)); BufAdd(Msg, Host);
  { groupes : X25519, P-256, P-384 (P-384 : apres un HelloRetryRequest ou
    en TLS 1.2) }
  Put16B(Msg, 10); Put16B(Msg, 8); Put16B(Msg, 6); Put16B(Msg, $001D); Put16B(Msg, $0017); Put16B(Msg, $0018);
  Put16B(Msg, 11); Put16B(Msg, 2); BufAddC(Msg, 1); BufAddC(Msg, 0);
  Put16B(Msg, 13); Put16B(Msg, 10); Put16B(Msg, 8);
  Put16B(Msg, $0804); Put16B(Msg, $0401); Put16B(Msg, $0501); Put16B(Msg, $0601);
  Put16B(Msg, 23); Put16B(Msg, 0);
  Put16B(Msg, $FF01); Put16B(Msg, 1); BufAddC(Msg, 0);
  Put16B(Msg, 43); Put16B(Msg, 5); BufAddC(Msg, 4); Put16B(Msg, $0304); Put16B(Msg, $0303);
  Put16B(Msg, 45); Put16B(Msg, 2); BufAddC(Msg, 1); BufAddC(Msg, 1);
  If Grp = 0 Then
  Begin
    Put16B(Msg, 51); Put16B(Msg, 107); Put16B(Msg, 105);
    Put16B(Msg, $001D); Put16B(Msg, 32); BufAddB(Msg, @Pub, 32);
    Put16B(Msg, $0017); Put16B(Msg, 65); BufAddB(Msg, @TEcPub, 65);
  End
  Else
  Begin
    KL := 2 * TEcLen + 1;
    Put16B(Msg, 51); Put16B(Msg, KL + 6); Put16B(Msg, KL + 4);
    Put16B(Msg, Grp); Put16B(Msg, KL); BufAddB(Msg, @TEcPub, KL);
  End;
  If TCookieN > 0 Then
  Begin
    Put16B(Msg, 44); Put16B(Msg, TCookieN);
    BufAddB(Msg, @TCookie, TCookieN);
  End;
  Put16B(Body, Msg.Len); BufAddB(Body, Msg.P, Msg.Len);
  Msg.Len := 0;
  BufAddC(Msg, 1); Put24B(Msg, Body.Len); BufAddB(Msg, Body.P, Body.Len);
  ShaUpd(TTr, Msg.P, Msg.Len);
  K := Ord(RecSend(22, Msg.P, Msg.Len));
  BufFree(Body); BufFree(Msg);
  TlsHello := K <> 0;
End;

{ poignee de main sur la socket S (deja connectee) pour le serveur Host }
Function TlsConnect(S : LongInt; Host : String) : Boolean;
Var Priv, Pub, Base, CRand, SRand, Peer, Hh : TB32; Sid : TB32; Mh : Array[0..35] Of Byte;
    K, Typ, L, P, E, ET, EL, Ver, Suite, Grp, HGrp : LongInt; HasKey, Ems, Down, IsHrr, HrrDone : Boolean;
Begin
  TlsConnect := False;
  If Not TTables Then
  Begin
    AesInitTables;
    TTables := True;
  End;
  TSock := S;
  THsLen := 0; TPlPos := 0; TPlLen := 0; TRawLen := 0;
  TRdOn := False; TWrOn := False; TEof := False; TFail := False; TErr := '';
  TRdSeq := 0; TWrSeq := 0;
  TVer := $0303;
  TInfo := '';
  TFirst := True;
  If TTimeout <= 0 Then TTimeout := 30000;
  TDeadline := PTicks + TTimeout;
  Sha256(Nil, 0, TEmptyHash);
  RandFill(@CRand, 32);
  RandFill(@Sid, 32);
  RandFill(@Priv, 32);
  For K := 0 To 31 Do Base[K] := 0;
  Base[0] := 9;
  X25519(Pub, Priv, Base);
  EccInit;
  EcKeyGen(@TEcPriv);
  EcPub(@TEcPriv, @TEcPub);
  TEcLen := 32;
  TGroup := 0;
  TCookieN := 0;
  HrrDone := False;
  HGrp := 0;                         { groupe demande par HelloRetryRequest }
  ShaInit(TTr);
  If Not TlsHello(Host, CRand, Sid, Pub, 0) Then Exit;
  { ServerHello, ou HelloRetryRequest (ServerHello dont le nombre
    aleatoire vaut SHA-256("HelloRetryRequest")) : le serveur veut une cle
    d'un autre groupe (P-384 : passerelles de sortie qui terminent TLS) ;
    une seule fois }
  Repeat
    If Not HsNext(Typ, L) Then Exit;
    If (Typ <> 2) Or (L < 38) Then
    Begin
      TlsAlert(10);
      TlsFail('ServerHello attendu');
      Exit;
    End;
    Ver := G16B(@THs, 4);
    For K := 0 To 31 Do SRand[K] := THs[6 + K];
    IsHrr := (SRand[0] = $CF) And (SRand[1] = $21) And (SRand[2] = $AD) And (SRand[3] = $74) And
             (SRand[4] = $E5) And (SRand[5] = $9A) And (SRand[6] = $61) And (SRand[7] = $11) And
             (SRand[28] = $C8) And (SRand[29] = $A8) And (SRand[30] = $33) And (SRand[31] = $9C);
    P := 38;
    P := P + 1 + THs[P];
    If P + 3 > 4 + L Then
    Begin
      TlsAlert(50);
      TlsFail('ServerHello mal form'#130);
      Exit;
    End;
    Suite := G16B(@THs, P);
    P := P + 3;
    HasKey := False; Ems := False; Grp := -1;
    If P + 2 <= 4 + L Then
    Begin
      E := MinI(P + 2 + G16B(@THs, P), 4 + L);
      P := P + 2;
      While P + 4 <= E Do
      Begin
        ET := G16B(@THs, P); EL := G16B(@THs, P + 2);
        If P + 4 + EL > E Then
        Begin
          TlsAlert(50);
          TlsFail('extension du ServerHello tronqu'#130'e');
          Exit;
        End;
        If (ET = 43) And (EL = 2) Then Ver := G16B(@THs, P + 4)
        Else If (ET = 51) And IsHrr Then
        Begin
          { HelloRetryRequest : le groupe demande seulement }
          If EL = 2 Then Grp := G16B(@THs, P + 4);
        End
        Else If (ET = 44) And IsHrr Then
        Begin
          { cookie (RFC 8446, 4.2.2) : renvoye tel quel }
          If (EL < 3) Or (EL > SizeOf(TCookie)) Then
          Begin
            TlsAlert(50);
            TlsFail('cookie du HelloRetryRequest trop grand');
            Exit;
          End;
          For K := 0 To EL - 1 Do TCookie[K] := THs[P + 4 + K];
          TCookieN := EL;
        End
        Else If (ET = 51) And (EL = 36) And (G16B(@THs, P + 4) = $001D) And (G16B(@THs, P + 6) = 32) And
                (HGrp = 0) Then
        Begin
          For K := 0 To 31 Do Peer[K] := THs[P + 8 + K];
          TGroup := $001D;
          HasKey := True;
        End
        Else If (ET = 51) And (EL = 4 + 2 * TEcLen + 1) And (G16B(@THs, P + 6) = 2 * TEcLen + 1) And
                (((G16B(@THs, P + 4) = $0017) And (TEcLen = 32) And (HGrp <> $0018)) Or
                 ((G16B(@THs, P + 4) = $0018) And (TEcLen = 48))) Then
        Begin
          For K := 0 To 2 * TEcLen Do TEcPeer[K] := THs[P + 8 + K];
          TGroup := G16B(@THs, P + 4);
          HasKey := True;
        End
        Else If ET = 51 Then
        Begin
          TlsAlert(47);
          If EL >= 2 Then
            TlsFail('le serveur a choisi le groupe ' + TlsGroupName(G16B(@THs, P + 4)) + ' (part de cl'#130' inattendue)')
          Else
            TlsFail('part de cl'#130' du serveur mal form'#130'e');
          Exit;
        End;
        If ET = 23 Then Ems := True;
        P := P + 4 + EL;
      End;
    End;
    If IsHrr Then
    Begin
      If HrrDone Then
      Begin
        TlsAlert(10);
        TlsFail('deuxi'#138'me HelloRetryRequest du serveur');
        Exit;
      End;
      If (Ver <> $0304) Or (Suite <> $1301) Then
      Begin
        TlsAlert(47);
        TlsFail('HelloRetryRequest sans TLS 1.3 / AES-128-GCM');
        Exit;
      End;
      { un groupe deja offert dans le premier ClientHello ne peut pas etre
        redemande (RFC 8446, 4.2.8) }
      If (Grp = $001D) Or (Grp = $0017) Then
      Begin
        TlsAlert(47);
        TlsFail('HelloRetryRequest non valable (groupe ' + TlsGroupName(Grp) + ' d'#130'j'#133' offert)');
        Exit;
      End;
      If (Grp <> -1) And (Grp <> $0018) Then
      Begin
        TlsAlert(40);
        TlsFail('le serveur demande le groupe ' + TlsGroupName(Grp) +
                ' (HelloRetryRequest) : MIGTOOLS ne conna'#140't que X25519, P-256 et P-384');
        Exit;
      End;
      If (Grp = -1) And (TCookieN = 0) Then
      Begin
        TlsAlert(50);
        TlsFail('HelloRetryRequest sans groupe ni cookie');
        Exit;
      End;
      { transcription : le premier ClientHello est remplace par
        message_hash (254, 00 00 20, SHA-256(ClientHello1)) (RFC 8446,
        4.4.1), puis viennent le HelloRetryRequest et le deuxieme
        ClientHello }
      ShaFinal(TTr, Hh);
      ShaInit(TTr);
      Mh[0] := 254; Mh[1] := 0; Mh[2] := 0; Mh[3] := 32;
      For K := 0 To 31 Do Mh[4 + K] := Hh[K];
      ShaUpd(TTr, @Mh, 36);
      HsTake(L);
      HrrDone := True;
      If Grp = -1 Then
        { cookie seul : memes parts de cle (X25519 et P-256) }
        HGrp := 0
      Else
      Begin
        HGrp := Grp;
        Dummy := Ord(EcSelect(Grp));
        EcKeyGen(@TEcPriv);
        EcPub(@TEcPriv, @TEcPub);
        TEcLen := EccLen;
        FillChar(Priv, 32, 0);
      End;
      If ScanDebug Then
      Begin
        If HGrp = 0 Then JobLog('TLS : ' + Host + ' : HelloRetryRequest (cookie)')
        Else JobLog('TLS : ' + Host + ' : HelloRetryRequest (' + TlsGroupName(HGrp) + ')');
      End;
      { les ChangeCipherSpec de compatibilite du serveur sont ignores
        (HsNext, TLS 1.3) }
      TVer := $0304;
      If Not TlsHello(Host, CRand, Sid, Pub, HGrp) Then Exit;
    End;
  Until Not IsHrr;
  HsTake(L);
  If HrrDone And ((Ver <> $0304) Or Not HasKey) Then
  Begin
    TlsAlert(47);
    TlsFail('ServerHello sans part de cl'#130' apr'#138's le HelloRetryRequest');
    Exit;
  End;
  If (Ver = $0304) And (Suite = $1301) And HasKey Then
  Begin
    TlsConnect := Tls13(Host, Priv, Peer);
    TPlPos := 0; TPlLen := 0; THsLen := 0;
    Exit;
  End;
  If (Ver = $0303) And (Suite = $C02F) Then
  Begin
    { protection contre le declassement (RFC 8446 4.1.3) }
    Down := (SRand[24] = $44) And (SRand[25] = $4F) And (SRand[26] = $57) And (SRand[27] = $4E) And
            (SRand[28] = $47) And (SRand[29] = $52) And (SRand[30] = $44);
    If Down Then
    Begin
      TlsAlert(47);
      TlsFail('d'#130'classement de version d'#130'tect'#130' (attaque possible)');
      Exit;
    End;
    TlsConnect := Tls12(Host, Priv, CRand, SRand, Ems);
    TPlPos := 0; TPlLen := 0; THsLen := 0;
    Exit;
  End;
  TlsAlert(40);
  TlsFail('aucune suite commune (TLS 1.2/1.3, AES-128-GCM, X25519, P-256 ou P-384, RSA)');
End;

{ KeyUpdate du serveur (TLS 1.3) }
Procedure KeyUpdate(Req : Boolean);
Var N : TB32; M : Array[0..4] Of Byte;
Begin
  ExpandLabel(TRdSec, 'traffic upd', Nil, 0, 32, @N);
  TRdSec := N;
  TlsKeys(TRd, TRdSec);
  If Req Then
  Begin
    M[0] := 24; M[1] := 0; M[2] := 0; M[3] := 1; M[4] := 0;
    If RecSend(22, @M, 5) Then
    Begin
      ExpandLabel(TWrSec, 'traffic upd', Nil, 0, 32, @N);
      TWrSec := N;
      TlsKeys(TWr, TWrSec);
    End;
  End;
End;

{ donnees : au plus N octets (bloquant) ; 0 : fin }
Function TlsRead(P : PBytes; N : LongInt) : LongInt;
Var RT, RL, IT, K, L : LongInt;
Begin
  TlsRead := 0;
  While TPlPos >= TPlLen Do
  Begin
    If TFail Or TEof Then Exit;
    If Not RecPeek(RT, RL) Then Exit;
    IT := RecOpen(RT, RL);
    RecDrop(RL);
    If IT = 23 Then TPlPos := 0
    Else If IT = 21 Then
    Begin
      If (TPlLen >= 2) And (TPl[1] <> 0) Then TlsFail('alerte du serveur : ' + AlertText(TPl[1]));
      TEof := True;
      TPlLen := 0;
      Exit;
    End
    Else If (IT = 22) And (TVer = $0304) Then
    Begin
      { NewSessionTicket ignores ; KeyUpdate }
      K := 0;
      While K + 4 <= TPlLen Do
      Begin
        L := G24B(@TPl, K + 1);
        If (TPl[K] = 24) And (L = 1) And (K + 5 <= TPlLen) Then KeyUpdate(TPl[K + 4] = 1);
        K := K + 4 + L;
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

Procedure TlsClose;
Begin
  If Not TFail And TWrOn Then TlsAlert(0);
  FillChar(TRd, SizeOf(TRd), 0); FillChar(TWr, SizeOf(TWr), 0);
  FillChar(TRdSec, 32, 0); FillChar(TWrSec, 32, 0);
  TRdOn := False; TWrOn := False;
End;
{ ==================================================================== }
{ HTTPS : HTTP/1.1 sur TLS, connexion gardee (keep-alive), mandataire   }
{ (CONNECT), lecture JSON et XML                                         }
{ ==================================================================== }

Var
  HHost : String;              { serveur de la connexion ouverte }
  HSock : LongInt;
  HOpen : Boolean;
  HErr : String;
  HStatus : LongInt;
  HResp, HRespHdr : TBuf;
  HRetries : LongInt;
  HCLen : String[20];
  HHdrs : TBuf;                { en-tetes supplementaires (plus de 255 caracteres : signatures) }
  HPath : TBuf;                { chemin et requete de plus de 255 caracteres (API RPC d'Alibaba
                                 Cloud) : remplace Path de HttpSendHead s'il n'est pas vide }          { Content-Length en texte (corps de plus de 2 Go) }

{ "hote:port" d'un reglage (port 443 par defaut) }
Procedure SplitHostPort(S : String; Var H : String; Var P : LongInt);
Var K : LongInt;
Begin
  S := Trim(S);
  If LoStr(Copy(S, 1, 7)) = 'http://' Then Delete(S, 1, 7);
  If LoStr(Copy(S, 1, 8)) = 'https://' Then Delete(S, 1, 8);
  K := Pos('/', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos(':', S);
  If K > 0 Then
  Begin
    H := Copy(S, 1, K - 1);
    P := SVal(Copy(S, K + 1, 6), 443);
  End
  Else
  Begin
    H := S; P := 443;
  End;
End;

Procedure HttpClose;
Begin
  If HOpen Then
  Begin
    TlsClose;
    PSockClose(HSock);
  End;
  HOpen := False;
  HSock := -1;
  HHost := '';
End;

{ connexion TCP puis TLS au serveur Host (mandataire et redirection
  d'essai : SET MIGTOOLS_PROXY=hote:port, SET MIGTOOLS_CONNECT=hote:port) }
Function HttpConnect(Host : String) : Boolean;
Var Ip, Port, K, N, Code : LongInt; Ph, S : String; B : Array[0..1023] Of Byte; Line : String;
Begin
  HttpConnect := False;
  If HOpen And (HHost = Host) Then
  Begin
    HttpConnect := True;
    Exit;
  End;
  HttpClose;
  HErr := '';
  If Not PNetInit Then
  Begin
    HErr := 'TCP/IP indisponible';
    Exit;
  End;
  Port := 443;
  Ph := Host;
  S := PEnv('MIGTOOLS_CONNECT');
  If S <> '' Then SplitHostPort(S, Ph, Port);
  S := PEnv('MIGTOOLS_PROXY');
  If S = '' Then S := PEnv('HTTPS_PROXY');
  If S <> '' Then SplitHostPort(S, Ph, Port);
  Ip := PResolve(Ph);
  If Ip = 0 Then
  Begin
    HErr := 'serveur introuvable : ' + Ph + ' (DNS)';
    Exit;
  End;
  HSock := PConnect(Ip, Port);
  If HSock < 0 Then
  Begin
    HErr := 'connexion impossible : ' + Ph + ':' + IStr(Port);
    Exit;
  End;
  { mandataire : tunnel CONNECT }
  If (PEnv('MIGTOOLS_PROXY') <> '') Or (PEnv('HTTPS_PROXY') <> '') Then
  Begin
    S := 'CONNECT ' + Host + ':443 HTTP/1.1'#13#10'Host: ' + Host + ':443'#13#10#13#10;
    TSock := HSock; TFail := False; TEof := False;
    If Not NetSendAll(@S[1], Length(S)) Then
    Begin
      HErr := 'mandataire : envoi impossible';
      PSockClose(HSock);
      Exit;
    End;
    N := 0; Line := ''; Code := 0;
    TDeadline := PTicks + 30000;
    Repeat
      If Not PWait(HSock, False, 500) Then
      Begin
        If PTicks > TDeadline Then Break;
      End
      Else
      Begin
        K := PRecv(HSock, @B[N], 1);
        If K <= 0 Then Break;
        Inc(N);
      End;
    Until (N >= 4) And (B[N - 1] = 10) And (B[N - 3] = 10) Or (N >= 1000);
    For K := 0 To MinI(N, 250) - 1 Do Line := Line + Chr(B[K]);
    If Copy(Line, 1, 5) = 'HTTP/' Then Code := SVal(Copy(Line, 10, 3), 0);
    If Code <> 200 Then
    Begin
      HErr := 'le mandataire refuse le tunnel (' + Copy(Line, 1, Pos(#13, Line + #13) - 1) + ')';
      PSockClose(HSock);
      Exit;
    End;
  End;
  TTimeout := 60000;
  If Not TlsConnect(HSock, Host) Then
  Begin
    HErr := Host + ' : ' + TErr;
    PSockClose(HSock);
    HSock := -1;
    Exit;
  End;
  HOpen := True;
  HHost := Host;
  If ScanDebug Then JobLog('TLS : ' + Host + ' : ' + TInfo);
  HttpConnect := True;
End;

{ en-tete Name de la reponse ('' s'il manque) }
Function HdrGet(Name : String) : String;
Var K, J, E : LongInt; L : String;
Begin
  HdrGet := '';
  Name := LoStr(Name) + ':';
  K := 0;
  While K < HRespHdr.Len Do
  Begin
    E := K;
    While (E < HRespHdr.Len) And (HRespHdr.P^[E] <> 10) Do Inc(E);
    L := BufStr(HRespHdr, K, E - K);
    J := Length(Name);
    If LoStr(Copy(L, 1, J)) = Name Then
    Begin
      HdrGet := Trim(Copy(L, J + 1, 255));
      Exit;
    End;
    K := E + 1;
  End;
End;

{ lire une ligne (CRLF) de la connexion TLS }
Function ReadLine(Var S : String) : Boolean;
Var C : Array[0..0] Of Byte; N : LongInt;
Begin
  ReadLine := False;
  S := '';
  Repeat
    N := TlsRead(@C, 1);
    If N <= 0 Then Exit;
    If C[0] = 10 Then
    Begin
      If (S <> '') And (S[Length(S)] = #13) Then Delete(S, Length(S), 1);
      ReadLine := True;
      Exit;
    End;
    If Length(S) < 255 Then S := S + Chr(C[0]);
  Until False;
End;

Function ReadBody(N : LongInt; Max : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  ReadBody := False;
  If HResp.Len + N > Max Then
  Begin
    HErr := 'r'#130'ponse trop longue';
    Exit;
  End;
  If Not BufGrow(HResp, N) Then Exit;
  K := 0;
  While K < N Do
  Begin
    R := TlsRead(@HResp.P^[HResp.Len], N - K);
    If R <= 0 Then Exit;
    HResp.Len := HResp.Len + R;
    K := K + R;
  End;
  ReadBody := True;
End;

{ reponse : ligne d'etat, en-tetes, corps (Content-Length ou morceaux) }
Function HttpReadResponse(Head : Boolean) : Boolean;
Var L, Te : String; Cl, N, T : LongInt; Close : Boolean;
Begin
  HttpReadResponse := False;
  HRespHdr.Len := 0; HResp.Len := 0;
  TDeadline := PTicks + TTimeout;
  Repeat
    If Not ReadLine(L) Then
    Begin
      HErr := 'pas de r'#130'ponse du serveur';
      If TErr <> '' Then HErr := HErr + ' (' + TErr + ')';
      Exit;
    End;
    HStatus := 0;
    If Copy(L, 1, 5) = 'HTTP/' Then HStatus := SVal(Copy(L, 10, 3), 0);
    { reponses 1xx (100 Continue) : la suite vient apres }
    Repeat
      If Not ReadLine(L) Then
      Begin
        HErr := 'r'#130'ponse coup'#130'e';
        Exit;
      End;
      If (L <> '') And (HStatus >= 200) Then
      Begin
        BufAdd(HRespHdr, L);
        BufAddC(HRespHdr, 10);
      End;
    Until L = '';
  Until HStatus >= 200;
  { heure UTC du serveur (signatures AWS et OCI) }
  T := ParseHttpDate(HdrGet('Date'));
  If T > 0 Then
  Begin
    UtcSkew := T - NowLocal;
    UtcKnown := True;
  End;
  Close := LoStr(HdrGet('Connection')) = 'close';
  Te := LoStr(HdrGet('Transfer-Encoding'));
  If Head Or (HStatus = 204) Or (HStatus = 304) Then
  Begin
  End
  Else If Pos('chunked', Te) > 0 Then
  Begin
    Repeat
      If Not ReadLine(L) Then Exit;
      N := 0;
      L := Trim(L);
      If Pos(';', L) > 0 Then L := Copy(L, 1, Pos(';', L) - 1);
      For T := 1 To Length(L) Do
      Begin
        If L[T] In ['0'..'9'] Then N := N * 16 + Ord(L[T]) - 48
        Else If UpCase(L[T]) In ['A'..'F'] Then N := N * 16 + Ord(UpCase(L[T])) - 55;
      End;
      If N > 0 Then
        If Not ReadBody(N, 4194304) Then Exit;
      If Not ReadLine(L) Then Exit;
    Until N = 0;
  End
  Else If HdrGet('Content-Length') <> '' Then
  Begin
    Cl := SVal(HdrGet('Content-Length'), 0);
    If Cl > 0 Then
      If Not ReadBody(Cl, 4194304) Then Exit;
  End
  Else
  Begin
    { jusqu'a la fin de la connexion }
    Close := True;
    Repeat
      If Not BufGrow(HResp, 4096) Then Break;
      N := TlsRead(@HResp.P^[HResp.Len], 4096);
      If N > 0 Then HResp.Len := HResp.Len + N;
    Until (N <= 0) Or (HResp.Len > 4194304);
  End;
  If Close Then HttpClose;
  HttpReadResponse := True;
End;

{ envoyer l'en-tete d'une requete (le corps suit avec HttpSendBody) }
Function HttpSendHead(Method, Host, Path, Headers : String; BodyLen : LongInt) : Boolean;
Var S : TBuf;
Begin
  HttpSendHead := False;
  If Not HttpConnect(Host) Then Exit;
  BufInit(S);
  If HPath.Len > 0 Then
  Begin
    BufAdd(S, Method + ' ');
    BufAddB(S, HPath.P, HPath.Len);
    BufAdd(S, ' HTTP/1.1'#13#10'Host: ' + Host + #13#10);
  End
  Else BufAdd(S, Method + ' ' + Path + ' HTTP/1.1'#13#10'Host: ' + Host + #13#10);
  BufAdd(S, 'User-Agent: MIGTOOLS/' + AppVer + ' (OS/2-0)'#13#10);
  BufAdd(S, Headers);
  If HHdrs.Len > 0 Then BufAddB(S, HHdrs.P, HHdrs.Len);
  If HCLen <> '' Then BufAdd(S, 'Content-Length: ' + HCLen + #13#10)
  Else If (BodyLen > 0) Or (Method = 'POST') Or (Method = 'PUT') Then BufAdd(S, 'Content-Length: ' + IStr(BodyLen) + #13#10);
  BufAdd(S, #13#10);
  TDeadline := PTicks + TTimeout;
  HttpSendHead := TlsWrite(S.P, S.Len);
  BufFree(S);
End;

Function HttpSendBody(P : PBytes; N : LongInt) : Boolean;
Begin
  TDeadline := PTicks + TTimeout;
  HttpSendBody := TlsWrite(P, N);
End;

{ requete complete ; une connexion gardee qui a ete fermee par le
  serveur est rouverte une fois }
Function HttpRequest0(Method, Host, Path, Headers : String; Body : PBytes; BodyLen : LongInt) : Boolean;
Var Try_ : LongInt; Reused : Boolean;
Begin
  HttpRequest0 := False;
  For Try_ := 1 To 2 Do
  Begin
    Reused := HOpen And (HHost = Host);
    HErr := '';
    If HttpSendHead(Method, Host, Path, Headers, BodyLen) Then
      If (BodyLen = 0) Or HttpSendBody(Body, BodyLen) Then
        If HttpReadResponse(Method = 'HEAD') Then
        Begin
          HttpRequest0 := True;
          Exit;
        End;
    If HErr = '' Then
    Begin
      If TErr <> '' Then HErr := TErr Else HErr := 'connexion perdue';
    End;
    HttpClose;
    If Not Reused Or JobCancel Then Exit;
  End;
End;

Function HttpRequest(Method, Host, Path, Headers : String; Body : PBytes; BodyLen : LongInt) : Boolean;
Begin
  HttpRequest := HttpRequest0(Method, Host, Path, Headers, Body, BodyLen);
  HHdrs.Len := 0;
  HPath.Len := 0;
End;

{ --- encodage d'URL (RFC 3986 : lettres, chiffres, - _ . ~) --- }
Function UrlEnc(S : String; KeepSlash : Boolean) : String;
Var R : String; K : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~']) Or (KeepSlash And (S[K] = '/')) Then
      R := R + S[K]
    Else R := R + '%' + HexB(Ord(S[K]));
  UrlEnc := R;
End;

{ --- JSON et XML (lecture d'une valeur simple) --- }

{ valeur (chaine, nombre ou booleen) de la premiere cle Key apres From }
Function JsonGetFrom(Var B : TBuf; Key : String; From : LongInt; Var At : LongInt) : String;
Var K, J, N : LongInt; S, Pat : String; Esc : Boolean;
Begin
  JsonGetFrom := '';
  At := -1;
  Pat := '"' + Key + '"';
  N := Length(Pat);
  K := From;
  While K + N <= B.Len Do
  Begin
    If (B.P^[K] = 34) And (BufStr(B, K, N) = Pat) Then
    Begin
      J := K + N;
      While (J < B.Len) And (B.P^[J] In [9, 10, 13, 32]) Do Inc(J);
      If (J < B.Len) And (B.P^[J] = Ord(':')) Then
      Begin
        Inc(J);
        While (J < B.Len) And (B.P^[J] In [9, 10, 13, 32]) Do Inc(J);
        S := '';
        If (J < B.Len) And (B.P^[J] = 34) Then
        Begin
          Inc(J);
          Esc := False;
          While (J < B.Len) And (Esc Or (B.P^[J] <> 34)) Do
          Begin
            If Esc Then
            Begin
              If B.P^[J] = Ord('n') Then S := S + ' ' Else S := S + Chr(B.P^[J]);
              Esc := False;
            End
            Else If B.P^[J] = 92 Then Esc := True
            Else If Length(S) < 255 Then S := S + Chr(B.P^[J]);
            Inc(J);
          End;
        End
        Else
          While (J < B.Len) And Not (B.P^[J] In [Ord(','), Ord('}'), Ord(']'), 10, 13, 32]) Do
          Begin
            If Length(S) < 255 Then S := S + Chr(B.P^[J]);
            Inc(J);
          End;
        JsonGetFrom := S;
        At := J;
        Exit;
      End;
    End;
    Inc(K);
  End;
End;

Function JsonGet(Var B : TBuf; Key : String) : String;
Var At : LongInt;
Begin
  JsonGet := JsonGetFrom(B, Key, 0, At);
End;


{ texte de la page 850 (OS/2-0) en UTF-8 (JSON, parametres des services) }
Const
  Cp850U : Array[128..255] Of Word = ($00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, 
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, 
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, 
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, 
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, 
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, 
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB, 
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580, 
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, 
    $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, 
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Function Utf8Of(S : String) : String;
Var R : String; K, C : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If C >= 128 Then C := Cp850U[C];
    If C < $80 Then R := R + Chr(C)
    Else If C < $800 Then R := R + Chr($C0 Or (C Shr 6)) + Chr($80 Or (C And $3F))
    Else R := R + Chr($E0 Or (C Shr 12)) + Chr($80 Or ((C Shr 6) And $3F)) + Chr($80 Or (C And $3F));
    If Length(R) > 240 Then Break;
  End;
  Utf8Of := R;
End;

{ chaine JSON (avec les echappements) }
Function JsonStr(S : String) : String;
Var R : String; K : LongInt;
Begin
  S := Utf8Of(S);
  R := '"';
  For K := 1 To Length(S) Do
    If (S[K] = '"') Or (S[K] = '\') Then R := R + '\' + S[K]
    Else If S[K] < ' ' Then R := R + ' '
    Else R := R + S[K];
  JsonStr := R + '"';
End;

{ texte de la premiere balise <Tag> }
Function XmlGet(Var B : TBuf; Tag : String) : String;
Var K, J, N : LongInt; S, Pat : String;
Begin
  XmlGet := '';
  Pat := '<' + Tag + '>';
  N := Length(Pat);
  For K := 0 To B.Len - N Do
    If (B.P^[K] = 60) And (BufStr(B, K, N) = Pat) Then
    Begin
      J := K + N;
      S := '';
      While (J < B.Len) And (B.P^[J] <> 60) And (Length(S) < 255) Do
      Begin
        S := S + Chr(B.P^[J]);
        Inc(J);
      End;
      XmlGet := S;
      Exit;
    End;
End;

{ message d'erreur d'un service (JSON : message / Message ; XML : Message) }
Function ServiceError : String;
Var S, C : String;
Begin
  S := JsonGet(HResp, 'message');
  If S = '' Then S := JsonGet(HResp, 'Message');
  If S = '' Then S := XmlGet(HResp, 'Message');
  C := JsonGet(HResp, 'code');
  If C = '' Then C := JsonGet(HResp, 'Code');
  If C = '' Then C := XmlGet(HResp, 'Code');
  If C = '' Then C := HdrGet('x-amzn-ErrorType');
  If (S = '') And (C = '') Then S := BufStr(HResp, 0, 120);
  If C <> '' Then S := C + ' : ' + S;
  ServiceError := 'HTTP ' + IStr(HStatus) + ' ' + S;
End;
{ ==================================================================== }
{ Amazon Web Services : signature Version 4, EBS direct (instantane),    }
{ EC2 (AMI), STS (verification des identifiants)                        }
{ ==================================================================== }

Const
  NAwsRegions = 22;
  AwsRegions : Array[0..NAwsRegions - 1] Of String[16] = ('us-east-1', 'us-east-2', 'us-west-1', 'us-west-2',
    'ca-central-1', 'ca-west-1', 'sa-east-1', 'eu-west-1', 'eu-west-2', 'eu-west-3', 'eu-central-1', 'eu-central-2',
    'eu-north-1', 'eu-south-1', 'ap-northeast-1', 'ap-northeast-2', 'ap-southeast-1', 'ap-southeast-2',
    'ap-south-1', 'me-central-1', 'af-south-1', 'il-central-1');
  AwsBlock = 524288;

Var
  AwsKey, AwsRegion : String;
  AwsTok : TBuf;               { jeton de session (STS : plus de 255 caracteres) ; jamais enregistre }
  AwsSecret : String;          { jamais enregistre }
  AwsErr : String;
  AwsSnap, AwsAmi : String;
  AwsVolType : String[8];

{ empreinte SHA-256 en hexadecimal }
Function Sha256Hex(P : PBytes; N : LongInt) : String;
Var H : TB32;
Begin
  Sha256(P, N, H);
  Sha256Hex := HexLo(@H, 32);
End;

Procedure HmacStr(K : PBytes; KN : LongInt; S : String; Var Out_ : TB32);
Begin
  Hmac(K, KN, @S[1], Length(S), Out_);
End;

{ signature SigV4 de la requete canonique Cr (hexadecimal) }
Function AwsSig(Var Cr : TBuf; Date, Region, Service, Secret : String) : String;
Var Scope, Canon, Sec : String; KDate, KReg, KSvc, KSig, Sig : TB32;
Begin
  Scope := Copy(Date, 1, 8) + '/' + Region + '/' + Service + '/aws4_request';
  Canon := 'AWS4-HMAC-SHA256'#10 + Date + #10 + Scope + #10 + Sha256Hex(Cr.P, Cr.Len);
  Sec := 'AWS4' + Secret;
  HmacStr(@Sec[1], Length(Sec), Copy(Date, 1, 8), KDate);
  FillChar(Sec, SizeOf(Sec), 0);
  HmacStr(@KDate, 32, Region, KReg);
  HmacStr(@KReg, 32, Service, KSvc);
  HmacStr(@KSvc, 32, 'aws4_request', KSig);
  HmacStr(@KSig, 32, Canon, Sig);
  FillChar(KDate, 32, 0); FillChar(KReg, 32, 0); FillChar(KSvc, 32, 0); FillChar(KSig, 32, 0);
  AwsSig := HexLo(@Sig, 32);
End;

{ requete signee (SigV4) ; Hdrs : en-tetes x-amz-* supplementaires et
  Content-Type ("nom:valeur" separes par #10, noms en minuscules, deja
  tries) ; PayloadHex : SHA-256 du corps (calcule si vide) }
Function AwsCall1(Service, Method, Path, Query, Hdrs : String; Body : PBytes; BodyLen : LongInt;
                  PayloadHex : String) : Boolean;
Var Host, Date, Day, Scope, Signed, Line, Name : String; Cr : TBuf; K, J, N, A, B : LongInt;
    Names : Array[0..15] Of String[40]; Vals : Array[0..15] Of String; T : String; Tn : String[40]; Rg : String;
Begin
  AwsCall1 := False;
  AwsErr := '';
  { IAM : point d'acces mondial, signe pour us-east-1 }
  Rg := AwsRegion;
  If Service = 'iam' Then
  Begin
    Rg := 'us-east-1';
    Host := 'iam.amazonaws.com';
  End
  Else Host := Service + '.' + AwsRegion + '.amazonaws.com';
  Date := AmzDate(NowUtc);
  Day := Copy(Date, 1, 8);
  If PayloadHex = '' Then PayloadHex := Sha256Hex(Body, BodyLen);
  { en-tetes signes : host, x-amz-date, jeton (valeur dans AwsTok), et ceux de Hdrs }
  N := 0;
  Names[N] := 'host'; Vals[N] := Host; Inc(N);
  Names[N] := 'x-amz-date'; Vals[N] := Date; Inc(N);
  If AwsTok.Len > 0 Then
  Begin
    Names[N] := 'x-amz-security-token'; Vals[N] := #1; Inc(N);
  End;
  K := 1;
  While (K <= Length(Hdrs)) And (N < 16) Do
  Begin
    J := K;
    While (J <= Length(Hdrs)) And (Hdrs[J] <> #10) Do Inc(J);
    Line := Copy(Hdrs, K, J - K);
    A := Pos(':', Line);
    If A > 0 Then
    Begin
      Names[N] := LoStr(Copy(Line, 1, A - 1)); Vals[N] := Trim(Copy(Line, A + 1, 255));
      Inc(N);
    End;
    K := J + 1;
  End;
  For A := 1 To N - 1 Do
    For B := A DownTo 1 Do
      If Names[B] < Names[B - 1] Then
      Begin
        Tn := Names[B]; Names[B] := Names[B - 1]; Names[B - 1] := Tn;
        T := Vals[B]; Vals[B] := Vals[B - 1]; Vals[B - 1] := T;
      End;
  BufInit(Cr);
  BufAdd(Cr, Method + #10 + Path + #10 + Query + #10);
  Signed := '';
  HHdrs.Len := 0;
  For A := 0 To N - 1 Do
  Begin
    BufAdd(Cr, Names[A] + ':');
    If Vals[A] = #1 Then BufAddB(Cr, AwsTok.P, AwsTok.Len) Else BufAdd(Cr, Vals[A]);
    BufAddC(Cr, 10);
    If Signed <> '' Then Signed := Signed + ';';
    Signed := Signed + Names[A];
    If Names[A] <> 'host' Then
    Begin
      BufAdd(HHdrs, Names[A] + ': ');
      If Vals[A] = #1 Then BufAddB(HHdrs, AwsTok.P, AwsTok.Len) Else BufAdd(HHdrs, Vals[A]);
      BufAdd(HHdrs, #13#10);
    End;
  End;
  BufAdd(Cr, #10 + Signed + #10 + PayloadHex);
  Scope := Day + '/' + Rg + '/' + Service + '/aws4_request';
  BufAdd(HHdrs, 'Authorization: AWS4-HMAC-SHA256 Credential=' + AwsKey + '/' + Scope);
  BufAdd(HHdrs, ', SignedHeaders=' + Signed);
  BufAdd(HHdrs, ', Signature=' + AwsSig(Cr, Date, Rg, Service, AwsSecret) + #13#10);
  BufFree(Cr);
  Name := Path;
  If Query <> '' Then Name := Name + '?' + Query;
  If Not HttpRequest(Method, Host, Name, '', Body, BodyLen) Then
  Begin
    AwsErr := HErr;
    Exit;
  End;
  If (HStatus < 200) Or (HStatus > 299) Then
  Begin
    AwsErr := ServiceError;
    Exit;
  End;
  AwsCall1 := True;
End;

{ horloge decalee : un nouvel essai avec l'heure du serveur (en-tete Date) }
Function AwsCall(Service, Method, Path, Query, Hdrs : String; Body : PBytes; BodyLen : LongInt;
                 PayloadHex : String) : Boolean;
Var Old : LongInt; Ok : Boolean;
Begin
  Old := UtcSkew;
  Ok := AwsCall1(Service, Method, Path, Query, Hdrs, Body, BodyLen, PayloadHex);
  If (Not Ok) And ((HStatus = 400) Or (HStatus = 401) Or (HStatus = 403)) And (Abs(Old - UtcSkew) >= 120) Then
    Ok := AwsCall1(Service, Method, Path, Query, Hdrs, Body, BodyLen, PayloadHex);
  AwsCall := Ok;
End;

{ API Query (EC2, STS) : corps application/x-www-form-urlencoded }
Function AwsQuery(Service, Params : String) : Boolean;
Begin
  AwsQuery := AwsCall(Service, 'POST', '/', '', 'content-type:application/x-www-form-urlencoded; charset=utf-8',
                      @Params[1], Length(Params), '');
End;

Function AwsQueryB(Service : String; Var B : TBuf) : Boolean;
Begin
  AwsQueryB := AwsCall(Service, 'POST', '/', '', 'content-type:application/x-www-form-urlencoded; charset=utf-8',
                       B.P, B.Len, '');
End;

{ identite du compte (Tester la connexion) }
Function AwsWhoAmI(Var Account, Arn : String) : Boolean;
Begin
  AwsWhoAmI := False;
  If Not AwsQuery('sts', 'Action=GetCallerIdentity&Version=2011-06-15') Then Exit;
  Account := XmlGet(HResp, 'Account');
  Arn := XmlGet(HResp, 'Arn');
  AwsWhoAmI := Account <> '';
  If Account = '' Then AwsErr := 'r'#130'ponse inattendue de STS';
End;

{ droits IAM de la migration }
Const
  NAwsRights = 6;
  AwsRights : Array[0..NAwsRights - 1] Of String[24] = ('ebs:StartSnapshot', 'ebs:PutSnapshotBlock',
    'ebs:CompleteSnapshot', 'ec2:DescribeSnapshots', 'ec2:RegisterImage', 'ec2:CreateTags');

Var
  AwsMissing : String;          { droits refuses (separes par ', ') }
  AwsDenied : Boolean;          { la migration a ete refusee par IAM }
  AwsNoTags : Boolean;          { ec2:CreateTags refuse : instantane sans etiquette }
  AwsRightsTxt : String;        { decision d'IAM pour chaque droit (journal) }
  AwsExplicit : Boolean;        { refus explicite (Deny, limite d'autorisations, SCP) }
  AwsDenyMsg : String;          { message d'AWS du refus (boite Droits AWS) }

{ position de S dans B a partir de From, ou -1 }
Function BufFind(Var B : TBuf; Const S : String; From : LongInt) : LongInt;
Var K, J : LongInt; Ok : Boolean;
Begin
  BufFind := -1;
  If From < 0 Then From := 0;
  For K := From To B.Len - Length(S) Do
  Begin
    Ok := True;
    J := 1;
    While Ok And (J <= Length(S)) Do
    Begin
      If B.P^[K + J - 1] <> Ord(S[J]) Then Ok := False;
      Inc(J);
    End;
    If Ok Then
    Begin
      BufFind := K;
      Exit;
    End;
  End;
End;

{ texte entre <Tag> et </Tag> dans HResp[A..Z) ; '' si absent }
Function BufTag(A, Z : LongInt; Const Tag : String) : String;
Var P, E : LongInt;
Begin
  BufTag := '';
  P := BufFind(HResp, '<' + Tag + '>', A);
  If (P < 0) Or (P >= Z) Then Exit;
  P := P + Length(Tag) + 2;
  E := BufFind(HResp, '</' + Tag + '>', P);
  If (E < 0) Or (E > Z) Or (E - P > 200) Then Exit;
  BufTag := BufStr(HResp, P, E - P);
End;

{ IAM SimulatePrincipalPolicy pour l'utilisateur Arn : rend Faux si la
  verification est impossible (droit iam:SimulatePrincipalPolicy absent,
  role ou compte racine, reponse illisible) ; sinon AwsMissing = droits
  refuses ('' : tous) et AwsRightsTxt = decision de chaque droit.
  Chaque resultat est un <member> de <EvaluationResults> : AWS y met
  <EvalDecision> AVANT <EvalActionName> (et des <member> imbriques :
  MatchedStatements, ResourceSpecificResults) ; on lit donc resultat par
  resultat, sans supposer d'ordre }
Function AwsCheckRights(Arn : String) : Boolean;
Var B : TBuf; K, P, Lim, Dep, St : LongInt; Nm, D : String; Dc : Array[0..NAwsRights - 1] Of String[24];
    Found : Boolean;
Begin
  AwsCheckRights := False;
  AwsMissing := '';
  AwsRightsTxt := '';
  AwsExplicit := False;
  AwsNoTags := False;
  If Pos(':user/', Arn) = 0 Then
  Begin
    AwsErr := 'la cl'#130' n''est pas celle d''un utilisateur IAM (r'#147'le ou compte racine)';
    Exit;
  End;
  BufInit(B);
  BufAdd(B, 'Action=SimulatePrincipalPolicy&Version=2010-05-08&PolicySourceArn=' + UrlEnc(Arn, False));
  For K := 0 To NAwsRights - 1 Do
    BufAdd(B, '&ActionNames.member.' + IStr(K + 1) + '=' + UrlEnc(AwsRights[K], False));
  If Not AwsQueryB('iam', B) Then
  Begin
    BufFree(B);
    Exit;
  End;
  BufFree(B);
  For K := 0 To NAwsRights - 1 Do Dc[K] := '';
  P := BufFind(HResp, '<EvaluationResults>', 0);
  Lim := -1;
  If P >= 0 Then Lim := BufFind(HResp, '</EvaluationResults>', P);
  If Lim < 0 Then
  Begin
    AwsErr := 'r'#130'ponse d''IAM (SimulatePrincipalPolicy) illisible';
    Exit;
  End;
  Found := False;
  Dep := 0; St := -1;
  While P < Lim Do
  Begin
    If HResp.P^[P] <> 60 Then Inc(P)
    Else If BufStr(HResp, P, 8) = '<member>' Then
    Begin
      If Dep = 0 Then St := P;
      Inc(Dep);
      P := P + 8;
    End
    Else If BufStr(HResp, P, 9) = '</member>' Then
    Begin
      Dec(Dep);
      If (Dep = 0) And (St >= 0) Then
      Begin
        { un resultat : son action et sa decision }
        Nm := LoStr(BufTag(St, P, 'EvalActionName'));
        D := BufTag(St, P, 'EvalDecision');
        For K := 0 To NAwsRights - 1 Do
          If Nm = LoStr(AwsRights[K]) Then
          Begin
            Dc[K] := D;
            Found := True;
          End;
        St := -1;
      End;
      If Dep < 0 Then Dep := 0;
      P := P + 9;
    End
    Else Inc(P);
  End;
  If Not Found Then
  Begin
    AwsErr := 'r'#130'ponse d''IAM (SimulatePrincipalPolicy) sans r'#130'sultat';
    Exit;
  End;
  For K := 0 To NAwsRights - 1 Do
  Begin
    D := Dc[K];
    If D = '' Then D := '?';
    If AwsRightsTxt <> '' Then AwsRightsTxt := AwsRightsTxt + ', ';
    AwsRightsTxt := AwsRightsTxt + AwsRights[K] + '=' + D;
    If D = 'explicitDeny' Then AwsExplicit := True;
    { ec2:CreateTags n'est qu'un plus (nom de l'instantane) }
    If (D <> 'allowed') And (AwsRights[K] = 'ec2:CreateTags') Then AwsNoTags := True
    Else If D <> 'allowed' Then
    Begin
      If AwsMissing <> '' Then AwsMissing := AwsMissing + ', ';
      AwsMissing := AwsMissing + AwsRights[K];
    End;
  End;
  JobLog('IAM (simulation des droits de ' + Copy(Arn, Pos(':user/', Arn) + 6, 60) + ') : ' + AwsRightsTxt + '.');
  AwsCheckRights := True;
End;

Function NewUuid : String;
Var U : Array[0..15] Of Byte; S : String;
Begin
  RandFill(@U, 16);
  U[6] := (U[6] And $0F) Or $40; U[8] := (U[8] And $3F) Or $80;
  S := HexLo(@U, 16);
  NewUuid := Copy(S, 1, 8) + '-' + Copy(S, 9, 4) + '-' + Copy(S, 13, 4) + '-' + Copy(S, 17, 4) + '-' + Copy(S, 21, 12);
End;

{ refus d'IAM (HTTP 403 AccessDenied, UnauthorizedOperation) : le droit
  manquant (d'apres le message d'AWS) et les droits a accorder }
Procedure AwsDeniedHint;
Var K, E : LongInt; Act, Why : String;
Begin
  If (HStatus <> 403) And (Pos('AccessDenied', AwsErr) = 0) And (Pos('UnauthorizedOperation', AwsErr) = 0) Then Exit;
  AwsDenyMsg := AwsErr;
  { un 403 n'est pas toujours un refus d'IAM : signature, cle, jeton, heure }
  If (Pos('AccessDenied', AwsErr) = 0) And (Pos('UnauthorizedOperation', AwsErr) = 0) And
     (Pos('not authorized', AwsErr) = 0) Then
  Begin
    If Pos('Signature', AwsErr) > 0 Then
      Why := 'signature refus'#130'e (cl'#130' secr'#138'te erron'#130'e, ou heure de l''ordinateur d'#130'cal'#130'e)'
    Else If (Pos('InvalidClientTokenId', AwsErr) > 0) Or (Pos('UnrecognizedClient', AwsErr) > 0) Or
            (Pos('AuthFailure', AwsErr) > 0) Then
      Why := 'cl'#130' d''acc'#138's inconnue, d'#130'sactiv'#130'e ou d''un autre compte'
    Else If Pos('Expired', AwsErr) > 0 Then Why := 'jeton de session ou requ'#136'te expir'#130's (heure de l''ordinateur ?)'
    Else If Pos('OptInRequired', AwsErr) > 0 Then Why := 'service ou r'#130'gion non activ'#130's pour ce compte'
    Else Why := 'motif donn'#130' par AWS ci-dessus';
    JobLog('Refus d''AWS (HTTP 403) qui ne vient PAS des droits IAM : ' + Why + '.');
    Exit;
  End;
  If Pos('explicit deny', LoStr(AwsErr)) > 0 Then
  Begin
    AwsExplicit := True;
    JobLog('Refus EXPLICITE : une instruction Deny, une limite d''autorisations ou une SCP d''AWS Organizations ' +
           'bloque ce droit ; ajouter un Allow ne suffit pas.');
  End;
  JobLog('La connexion et la signature sont bonnes : c''est IAM qui refuse l''action ' +
         '(droits de l''utilisateur de la cl'#130' d''acc'#138's).');
  K := Pos('perform: ', AwsErr);
  If K > 0 Then
  Begin
    Act := Copy(AwsErr, K + 9, 60);
    E := Pos(' ', Act);
    If E > 0 Then Act := Copy(Act, 1, E - 1);
    JobLog('Droit manquant : ' + Act + '.');
    AwsMissing := Act;
  End;
  AwsDenied := True;
  JobLog('Droits n'#130'cessaires : ebs:StartSnapshot, ebs:PutSnapshotBlock, ebs:CompleteSnapshot, ' +
         'ec2:DescribeSnapshots, ec2:RegisterImage, ec2:CreateTags.');
  JobLog('Console AWS : IAM -> Utilisateurs -> (l''utilisateur) -> Autorisations -> Ajouter des autorisations ' +
         '-> Cr'#130'er une strat'#130'gie en ligne (JSON : Aide -> Droits AWS (IAM)).');
End;

{ instantane EBS de la source (blocs de 512 Ko non vides), puis AMI }
{ « Tout le disque » vers le nuage : le systeme part tel quel ; dire ce
  qui lui manque pour EC2/OCI (pilotes, adresse fixe, console serie) }
Function FileHas(Name, Pat : String) : Boolean;
Var B : TBuf; K, J : LongInt; Ok : Boolean;
Begin
  FileHas := False;
  If Not ReadFileBuf(Name, B, 4194304) Then Exit;
  For K := 0 To B.Len - Length(Pat) Do
    If B.P^[K] = Ord(Pat[1]) Then
    Begin
      Ok := True;
      For J := 2 To Length(Pat) Do
        If Ok And (B.P^[K + J - 1] <> Ord(Pat[J])) Then Ok := False;
      If Ok Then
      Begin
        FileHas := True;
        Break;
      End;
    End;
  BufFree(B);
End;

Procedure CopyCloudCheck;
Var B : TBuf; K : LongInt; L, U, Bad : String; N : LongInt;
Begin
  If (JContent <> CtAll) Or Not MkCloud Then Exit;
  N := 0;
  JobLog('Tout le disque : le syst'#138'me de ' + SrcRoot + ' part tel quel (CONFIG.SYS, pilotes, noyau). ' +
         'Pour le nuage, b) Syst'#138'me et composants de base pr'#130'pare tout (pilotes, DHCP, comptes RDP/SSH).');
  If MkAws And Not PExists(SrcRoot + 'ENA.DLL') Then
  Begin
    JobLog('Attention : ' + SrcRoot + 'ENA.DLL absent : pas de r'#130'seau sur les instances Nitro (t3, m5...).');
    Inc(N);
  End;
  If MkAws And Not PExists(SrcRoot + 'XENNET.DLL') Then
  Begin
    JobLog('Attention : ' + SrcRoot + 'XENNET.DLL absent : pas de r'#130'seau sur les instances Xen (t2...).');
    Inc(N);
  End;
  If Not FileHas(SrcRoot + 'OS2KRNL', 'console serie (COM1) prete') Then
  Begin
    JobLog('Attention : noyau ' + SrcRoot + 'OS2KRNL ancien : console s'#130'rie absente ou muette sur EC2 Nitro ' +
           '(mettez OS/2-0 '#133' jour, ou choisissez b).');
    Inc(N);
  End;
  If ReadFileBuf(SrcRoot + 'CONFIG.SYS', B, 65536) Then
  Begin
    L := '';
    For K := 0 To B.Len Do
      If (K = B.Len) Or (B.P^[K] = 10) Then
      Begin
        U := UpStr(Trim(L));
        Bad := '';
        If (Copy(U, 1, 14) = 'SET NETDRIVER=') And (Pos('ENA', U) = 0) And (Pos('XENNET', U) = 0) Then
          Bad := 'pilote r'#130'seau impos'#130' (' + Copy(Trim(L), 15, 40) + ') : la carte du nuage ne sera pas utilis'#130'e'
        Else If Copy(U, 1, 14) = 'SET IP_ADDRESS' Then Bad := 'adresse IP fixe : le nuage donne l''adresse par DHCP'
        Else If (Copy(U, 1, 18) = 'SET SERIALCONSOLE=') And (Pos('NON', U) + Pos('OFF', U) > 0) Then
          Bad := 'console s'#130'rie d'#130'sactiv'#130'e';
        If Bad <> '' Then
        Begin
          JobLog('Attention : CONFIG.SYS : ' + Bad + '.');
          Inc(N);
        End;
        L := '';
      End
      Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
    BufFree(B);
  End;
  If N = 0 Then JobLog('Syst'#138'me copi'#130' v'#130'rifi'#130' : pilotes du nuage, noyau et CONFIG.SYS conviennent.');
End;

Function RunAwsJob : Boolean;
Var Body, Hd, St, Cs, Acc, Arn, Ph : String; Gib, Idx, NChunk, Lba, N, Half, Blk, Sent, Try_, Wait, T0 : LongInt;
    H : TB32; Data, Ok, BlkSigned, BlkSwitched : Boolean; Q : PBytes; Bd : TBuf;
Begin
  RunAwsJob := False;
  BlkSigned := False; BlkSwitched := False;
  AwsSnap := ''; AwsAmi := '';
  AwsDenied := False; AwsMissing := ''; AwsNoTags := False; AwsExplicit := False; AwsDenyMsg := '';
  If AwsVolType = '' Then AwsVolType := 'gp3';
  JobLog('AWS : r'#130'gion ' + AwsRegion + ', cl'#130' d''acc'#138's ' + Copy(AwsKey, 1, 4) + '...' +
         Copy(AwsKey, Length(AwsKey) - 3, 4));
  { la cle, puis les droits IAM, avant de lire le disque }
  ProgSet(0, 1, 'V'#130'rification de la cl'#130' et des droits IAM');
  If Not AwsWhoAmI(Acc, Arn) Then
  Begin
    JobLog('Erreur (cl'#130' d''acc'#138's, STS GetCallerIdentity) : ' + AwsErr + '.');
    Exit;
  End;
  JobLog('Compte ' + Acc + ' : ' + Arn + '.');
  If AwsCheckRights(Arn) Then
  Begin
    If AwsMissing <> '' Then
    Begin
      AwsDenied := True;
      If AwsExplicit Then JobLog('Droits IAM refus'#130's EXPLICITEMENT (Deny, limite d''autorisations ou SCP) : ' +
                                 AwsMissing + '.')
      Else JobLog('Droits IAM manquants : ' + AwsMissing + '.');
      JobLog('Rien n''a '#130't'#130' envoy'#130'. Ajoutez ces droits '#133' l''utilisateur (Aide -> Droits AWS (IAM)), ' +
             'puis recommencez.');
      Exit;
    End;
    If AwsNoTags Then JobLog('Droits IAM v'#130'rifi'#130's (ec2:CreateTags absent : instantan'#130' sans nom).')
    Else JobLog('Droits IAM v'#130'rifi'#130's : tous accord'#130's.');
  End
  Else JobLog('Droits IAM non v'#130'rifiables d''avance (' + AwsErr + ') : ils le seront '#133' chaque '#130'tape.');
  ProgSet(0, 1, 'Pr'#130'paration de la source');
  MkCloud := (JDest = DsAws) Or (JDest = DsOci) Or (JDest = DsAli) Or (JForCloud <> 0); MkAws := (JDest = DsAws) Or (JForCloud = 1);
  MkAli := (JDest = DsAli) Or (JForCloud = 3);
  CopyCloudCheck;
  If Not SrcPrepare(JContent, JSizeMb) Then
  Begin
    JobLog('Erreur : ' + SrcErr + '.');
    Exit;
  End;
  If SrcMode = 1 Then
    JobLog('Disque construit : ' + IStr(NCount - 1) + ' fichiers et dossiers (' + IStr(SrcUsedMb) + ' Mo).')
  Else JobLog('Disque d''OS/2-0 : ' + IStr(SrcDiskSec Div 2048) + ' Mo, copi'#130' secteur par secteur.');
  Gib := (JSizeMb + 1023) Div 1024;
  { StartSnapshot }
  ProgSet(0, 1, 'Cr'#130'ation de l''instantan'#130' EBS');
  BufInit(Bd);
  BufAdd(Bd, '{"VolumeSize":' + IStr(Gib) + ',"Timeout":120,"ClientToken":"' + NewUuid + '","Description":');
  BufAdd(Bd, JsonStr('OS/2-0 (Outil de migration) : ' + CtName[JContent]));
  If AwsNoTags Then BufAdd(Bd, '}')
  Else BufAdd(Bd, ',"Tags":[{"Key":"Name","Value":' + JsonStr(JName) + '}]}');
  Ok := AwsCall('ebs', 'POST', '/snapshots', '', 'content-type:application/json', Bd.P, Bd.Len, '');
  BufFree(Bd);
  If Not Ok Then
  Begin
    JobLog('Erreur (StartSnapshot) : ' + AwsErr + '.');
    AwsDeniedHint;
    SrcDone;
    Exit;
  End;
  AwsSnap := JsonGet(HResp, 'SnapshotId');
  If AwsSnap = '' Then
  Begin
    JobLog('Erreur : r'#130'ponse de StartSnapshot sans SnapshotId.');
    SrcDone;
    Exit;
  End;
  JobLog('Instantan'#130' ' + AwsSnap + ' (' + IStr(Gib) + ' Go) : envoi des blocs non vides...');
  If JBuf = Nil Then GetMem(JBuf, ChunkBytes);
  NChunk := (SrcTotSec + ChunkSec - 1) Div ChunkSec;
  Sent := 0;
  T0 := PTicks;
  For Idx := 0 To NChunk - 1 Do
  Begin
    If JobCancel Then
    Begin
      JobLog('Annul'#130' par l''utilisateur (l''instantan'#130' ' + AwsSnap + ' inachev'#130' sera supprim'#130' par AWS).');
      SrcDone;
      HttpClose;
      Exit;
    End;
    Lba := Idx * ChunkSec;
    N := MinI(ChunkSec, SrcTotSec - Lba);
    If Not SrcRead(Lba, N, JBuf, Data) Then
    Begin
      JobLog('Erreur de lecture au secteur ' + IStr(Lba) + ' : ' + SrcErr + '.');
      SrcDone;
      HttpClose;
      Exit;
    End;
    If N < ChunkSec Then Zero(@JBuf^[N * 512], (ChunkSec - N) * 512);
    If Data Then
      For Half := 0 To 1 Do
      Begin
        Q := @JBuf^[Half * AwsBlock];
        If Not IsZero(Q, AwsBlock) Then
        Begin
          Blk := Idx * 2 + Half;
          Sha256(Q, AwsBlock, H);
          Cs := B64Str(@H, 32);
          { PutSnapshotBlock : corps non signe (v4-unsigned-body des kits
            d'AWS) : empreinte UNSIGNED-PAYLOAD, aussi dans l'en-tete
            x-amz-content-sha256 ; avec le SHA-256 du bloc, AWS repondait
            InvalidSignatureException. L'integrite du bloc est verifiee par
            x-amz-checksum (SHA-256 en base 64). }
          Ok := False;
          Try_ := 0;
          Repeat
            Inc(Try_);
            { secours : si AWS refuse la signature, l'autre facon (corps
              signe, son SHA-256 dans x-amz-content-sha256), une fois }
            If BlkSigned Then Ph := HexLo(@H, 32) Else Ph := 'UNSIGNED-PAYLOAD';
            Hd := 'content-type:application/octet-stream'#10'x-amz-checksum:' + Cs + #10 +
                  'x-amz-checksum-algorithm:SHA256'#10'x-amz-content-sha256:' + Ph + #10 +
                  'x-amz-data-length:' + IStr(AwsBlock);
            Ok := AwsCall('ebs', 'PUT', '/snapshots/' + AwsSnap + '/blocks/' + IStr(Blk), '', Hd, Q, AwsBlock, Ph);
            If Not Ok Then
            Begin
              JobLog('Bloc ' + IStr(Blk) + ' : ' + AwsErr + ' (essai ' + IStr(Try_) + ').');
              If (HStatus = 403) And (Pos('Signature', AwsErr) > 0) And Not BlkSwitched Then
              Begin
                BlkSwitched := True;
                BlkSigned := Not BlkSigned;
                If BlkSigned Then JobLog('Nouvel essai avec le corps du bloc sign'#130' (SHA-256).')
                Else JobLog('Nouvel essai avec le corps du bloc non sign'#130' (UNSIGNED-PAYLOAD).');
              End
              Else If (HStatus = 400) Or (HStatus = 403) Or (HStatus = 404) Or JobCancel Then Try_ := 99
              Else PSleep(1000 * Try_);
            End
            Else If BlkSwitched And (Sent = 0) Then
            Begin
              If BlkSigned Then JobLog('Signature des blocs accept'#130'e avec le corps sign'#130' (SHA-256).')
              Else JobLog('Signature des blocs accept'#130'e avec UNSIGNED-PAYLOAD.');
            End;
          Until Ok Or (Try_ >= 4);
          If Not Ok Then
          Begin
            JobLog('Erreur (PutSnapshotBlock) : ' + AwsErr + '.');
            AwsDeniedHint;
            SrcDone;
            HttpClose;
            Exit;
          End;
          Inc(Sent);
        End;
      End;
    ProgSet(Idx + 1, NChunk, 'T'#130'l'#130'versement : ' + IStr(Idx + 1) + ' / ' + IStr(NChunk) + ' Mo (' +
            IStr(Sent) + ' blocs envoy'#130's)');
  End;
  SrcDone;
  JobLog(IStr(Sent) + ' blocs de 512 Ko envoy'#130's (' + IStr(Sent Div 2) + ' Mo, ' + IStr((PTicks - T0) Div 1000) +
         ' s).');
  { CompleteSnapshot }
  If Not AwsCall('ebs', 'POST', '/snapshots/completion/' + AwsSnap, '', 'x-amz-changedblockscount:' + IStr(Sent),
                 Nil, 0, '') Then
  Begin
    JobLog('Erreur (CompleteSnapshot) : ' + AwsErr + '.');
    AwsDeniedHint;
    Exit;
  End;
  JobLog('Instantan'#130' termin'#130' c'#147't'#130' client (' + JsonGet(HResp, 'Status') + ') ; attente de la ' +
         'disponibilit'#130'...');
  { attente : DescribeSnapshots jusqu'a completed (30 min au plus) }
  Wait := 0;
  St := '';
  Repeat
    If JobCancel Then
    Begin
      JobLog('Annul'#130' : l''instantan'#130' ' + AwsSnap + ' existe ; l''AMI n''a pas '#130't'#130' cr'#130#130'e.');
      Exit;
    End;
    If AwsQuery('ec2', 'Action=DescribeSnapshots&Version=2016-11-15&SnapshotId.1=' + AwsSnap) Then
    Begin
      St := XmlGet(HResp, 'status');
      ProgSet(SVal(XmlGet(HResp, 'progress'), 0), 100, 'Instantan'#130' : ' + St + ' ' + XmlGet(HResp, 'progress'));
    End
    Else JobLog('DescribeSnapshots : ' + AwsErr + '.');
    If St = 'error' Then
    Begin
      JobLog('Erreur : l''instantan'#130' est en '#130'chec (' + XmlGet(HResp, 'statusMessage') + ').');
      Exit;
    End;
    If St <> 'completed' Then
    Begin
      PSleep(5000);
      Inc(Wait);
    End;
  Until (St = 'completed') Or (Wait > 360);
  If St <> 'completed' Then
  Begin
    JobLog('L''instantan'#130' n''est pas pr'#136't apr'#138's 30 min : l''AMI pourra '#136'tre cr'#130#130'e plus tard ' +
           '(RegisterImage) avec ' + AwsSnap + '.');
    Exit;
  End;
  { RegisterImage : AMI amorcable par le BIOS (HVM) }
  ProgSet(0, 1, 'Enregistrement de l''AMI');
  BufInit(Bd);
  BufAdd(Bd, 'Action=RegisterImage&Version=2016-11-15&Name=' + UrlEnc(Utf8Of(JName), False));
  BufAdd(Bd, '&Description=' + UrlEnc('OS/2-0 (Outil de migration)', False));
  BufAdd(Bd, '&Architecture=x86_64&VirtualizationType=hvm&BootMode=legacy-bios&EnaSupport=true');
  BufAdd(Bd, '&RootDeviceName=%2Fdev%2Fsda1&BlockDeviceMapping.1.DeviceName=%2Fdev%2Fsda1');
  BufAdd(Bd, '&BlockDeviceMapping.1.Ebs.SnapshotId=' + AwsSnap + '&BlockDeviceMapping.1.Ebs.VolumeType=' + AwsVolType);
  BufAdd(Bd, '&BlockDeviceMapping.1.Ebs.DeleteOnTermination=true');
  Ok := AwsQueryB('ec2', Bd);
  BufFree(Bd);
  If Not Ok Then
  Begin
    JobLog('Erreur (RegisterImage) : ' + AwsErr + '.');
    AwsDeniedHint;
    Exit;
  End;
  AwsAmi := XmlGet(HResp, 'imageId');
  JobLog('AMI cr'#130#130'e : ' + AwsAmi + ' (' + JName + ', r'#130'gion ' + AwsRegion + ', instantan'#130' ' + AwsSnap +
         ').');
  JobLog('Lancement : EC2 -> Instances -> Lancer une instance -> Mes AMI ; console s'#130'rie : Actions -> ' +
         'Surveiller -> Console s'#130'rie EC2.');
  JobLog('Type d''instance : un type Nitro (t3.micro, t3a.small, m5.large...) : la console s'#130'rie EC2 n''existe que ' +
         'sur Nitro (pas sur t2). Le disque y est NVMe : OS/2-0 le lit par l''INT 13h du BIOS.');
  JobLog('Console s'#130'rie : activez-la une fois par compte (EC2 -> Param'#138'tres du compte -> Acc'#138's '#133' la console ' +
         's'#130'rie EC2) ; droit IAM ec2-instance-connect:SendSerialConsoleSSHPublicKey.');
  JobLog('Console s'#130'rie : l'''#130'cran reste noir tant qu''aucune touche n''est envoy'#130'e : appuyez sur Entr'#130'e ' +
         '(CMD.EXE s''ouvre). Pour voir si OS/2-0 a d'#130'marr'#130' : Actions -> Surveiller -> Obtenir le journal ' +
         'syst'#138'me, ou Obtenir une capture d'''#130'cran de l''instance.');
  JobLog('R'#130'seau : ENA.DLL (Nitro) ou XENNET.DLL (Xen) selon le type, adresse par DHCP ; RDP et Serveur Web ' +
         'joignables si le groupe de s'#130'curit'#130' ouvre leurs ports.');
  JResult := AwsAmi;
  HttpClose;
  RunAwsJob := True;
End;

{ --- fichier de cles d'acces d'AWS (console IAM : "Telecharger le fichier
  .csv", par exemple os2migrationtools_accessKeys.csv) :
    Access key ID,Secret access key
    AKIA...,wJalr...
  ou credentials.csv (User name,Password,Access key ID,Secret access key,...).
  Rend vrai avec Key et Sec ; sinon Err explique. La cle secrete reste en
  memoire seulement (tampon efface). --- }

Var
  AwsKeysFile : String;                { fichier .csv des cles (page AWS, /AWSKEYS:) }

{ champ K (0..) d'une ligne CSV (guillemets permis) }
Function CsvField(L : String; K : LongInt) : String;
Var I, N : LongInt; Q : Boolean; S : String;
Begin
  S := ''; N := 0; Q := False; I := 1;
  While I <= Length(L) Do
  Begin
    If L[I] = '"' Then
    Begin
      If Q And (I < Length(L)) And (L[I + 1] = '"') Then
      Begin
        If N = K Then S := S + '"';
        Inc(I);
      End
      Else Q := Not Q;
    End
    Else If (L[I] = ',') And Not Q Then
    Begin
      If N = K Then
      Begin
        CsvField := Trim(S);
        Exit;
      End;
      Inc(N);
    End
    Else If N = K Then S := S + L[I];
    Inc(I);
  End;
  If N = K Then CsvField := Trim(S) Else CsvField := '';
End;

Function CsvCount(L : String) : LongInt;
Var I, N : LongInt; Q : Boolean;
Begin
  N := 1; Q := False;
  For I := 1 To Length(L) Do
    If L[I] = '"' Then Q := Not Q
    Else If (L[I] = ',') And Not Q Then Inc(N);
  CsvCount := N;
End;

Function AwsKeyLike(S : String) : Boolean;
Var I : LongInt;
Begin
  AwsKeyLike := False;
  If (Length(S) < 16) Or (Length(S) > 128) Then Exit;
  If (Copy(S, 1, 4) <> 'AKIA') And (Copy(S, 1, 4) <> 'ASIA') Then Exit;
  For I := 1 To Length(S) Do
    If Not (((S[I] >= 'A') And (S[I] <= 'Z')) Or ((S[I] >= '0') And (S[I] <= '9'))) Then Exit;
  AwsKeyLike := True;
End;

Function AwsLoadCsv(Name : String; Var Key, Sec, Err : String) : Boolean;
Var B : TBuf; I, P, Ln, CKey, CSec, K, N : LongInt; L, F : String; Hdr : Boolean;
Begin
  AwsLoadCsv := False;
  Key := ''; Sec := ''; Err := '';
  Name := Trim(Name);
  If Name = '' Then
  Begin
    Err := 'Indiquez le fichier des cl'#130's d''acc'#138's (.csv).';
    Exit;
  End;
  If Not ReadFileBuf(Name, B, 65536) Then
  Begin
    Err := 'Fichier introuvable : ' + Name;
    Exit;
  End;
  CKey := -1; CSec := -1; Hdr := False;
  P := 0; Ln := 0;
  { saute l'indicateur d'ordre des octets UTF-8 }
  If (B.Len >= 3) And (B.P^[0] = $EF) And (B.P^[1] = $BB) And (B.P^[2] = $BF) Then P := 3;
  While (P < B.Len) And (Key = '') Do
  Begin
    L := '';
    While (P < B.Len) And (B.P^[P] <> 10) Do
    Begin
      If (B.P^[P] <> 13) And (Length(L) < 255) Then L := L + Chr(B.P^[P]);
      Inc(P);
    End;
    Inc(P);
    Inc(Ln);
    If Trim(L) = '' Then Continue;
    N := CsvCount(L);
    If Not Hdr Then
      For I := 0 To N - 1 Do
      Begin
        F := LoStr(CsvField(L, I));
        If F = 'access key id' Then CKey := I;
        If F = 'secret access key' Then CSec := I;
      End;
    If (CKey >= 0) And (CSec >= 0) And Not Hdr Then
    Begin
      Hdr := True;
      Continue;
    End;
    If Hdr Then
    Begin
      If AwsKeyLike(CsvField(L, CKey)) Then
      Begin
        Key := CsvField(L, CKey); Sec := CsvField(L, CSec);
      End;
    End
    Else
      { sans en-tete : la cle (AKIA..., ASIA...) puis la cle secrete }
      For K := 0 To N - 2 Do
        If (Key = '') And AwsKeyLike(CsvField(L, K)) Then
        Begin
          Key := CsvField(L, K); Sec := CsvField(L, K + 1);
        End;
  End;
  BufFree(B);
  L := ''; F := '';
  If Key = '' Then
  Begin
    Err := 'Aucune cl'#130' d''acc'#138's AWS (AKIA...) dans ' + Name +
           ' : choisissez le fichier .csv t'#130'l'#130'charg'#130' de la console IAM (Access key ID,Secret access key).';
    Exit;
  End;
  If Length(Sec) < 16 Then
  Begin
    Err := 'Cl'#130' secr'#138'te absente ou trop courte dans ' + Name + '.';
    Key := ''; Sec := '';
    Exit;
  End;
  AwsLoadCsv := True;
End;
{ ==================================================================== }
{ Oracle Cloud Infrastructure : requetes signees (cle d'API), Object     }
{ Storage (envoi en plusieurs parties), image personnalisee (QCOW2,      }
{ mode emule) ; API Swift (utilisateur et jeton d'authentification)      }
{ ==================================================================== }

Const
  NOciRegions = 24;
  OciRegions : Array[0..NOciRegions - 1] Of String[18] = ('ca-toronto-1', 'ca-montreal-1', 'us-ashburn-1',
    'us-phoenix-1', 'us-sanjose-1', 'us-chicago-1', 'sa-saopaulo-1', 'sa-santiago-1', 'uk-london-1', 'eu-frankfurt-1',
    'eu-amsterdam-1', 'eu-paris-1', 'eu-marseille-1', 'eu-zurich-1', 'eu-madrid-1', 'eu-milan-1', 'eu-stockholm-1',
    'ap-tokyo-1', 'ap-osaka-1', 'ap-sydney-1', 'ap-mumbai-1', 'ap-singapore-1', 'ap-seoul-1', 'me-dubai-1');
  OciPart = 16777216;          { parties de 16 Mo (10 Mo au moins sauf la derniere) }

Var
  OciMode : LongInt;           { 0 : cle d'API ; 1 : utilisateur et jeton d'authentification }
  OciRegion, OciTenancy, OciUser, OciFinger, OciKeyFile, OciCompartment, OciNs, OciBucket : String;
  OciUserName : String;
  OciToken : String;           { jamais enregistre }
  OciErr, OciImage, OciObject : String;
  { envoi en plusieurs parties }
  OciUpload : String;
  OciParts : TBuf;             { liste JSON des parties envoyees }
  OciPartN : LongInt;
  OciBuf : PBytes;
  OciBufLen : LongInt;
  OciSwiftUrl, OciSwiftTok : String;
  OciStreamOk : Boolean;
  QDataEnd, QRcAt, QRcTab, QRcBlk, QTotal, QSent, QLost : LongInt;
  QDest : LongInt;             { flux QCOW2 : 0 parties OCI, 1 PUT Swift, 2 parties OSS (Alibaba Cloud) }

Function OciHost(Svc : String) : String;
Begin
  OciHost := Svc + '.' + OciRegion + '.oraclecloud.com';
End;

{ requete signee (draft-cavage-http-signatures, rsa-sha256) ; ObjPut :
  PUT d'Object Storage (corps hors signature) }
Function OciCall(Method, Host, Path, CType : String; Body : PBytes; BodyLen : LongInt; ObjPut : Boolean) : Boolean;
Var Date, Lst, Sha : String; H : TB32; S : Array[0..511] Of Byte; K, Try_, Old : LongInt; Ss : TBuf;
Begin
  OciCall := False;
  OciErr := '';
  If Not RkOk Then
  Begin
    OciErr := 'cl'#130' priv'#130'e non charg'#130'e';
    Exit;
  End;
  For Try_ := 1 To 2 Do
  Begin
    Date := HttpDate(NowUtc);
    BufInit(Ss);
    BufAdd(Ss, 'date: ' + Date + #10'(request-target): ' + LoStr(Method) + ' ');
    BufAdd(Ss, Path);
    BufAdd(Ss, #10'host: ' + Host);
    Lst := 'date (request-target) host';
    HHdrs.Len := 0;
    BufAdd(HHdrs, 'Date: ' + Date + #13#10);
    If ((Method = 'POST') Or (Method = 'PUT')) And Not ObjPut Then
    Begin
      Sha256(Body, BodyLen, H);
      Sha := B64Str(@H, 32);
      BufAdd(Ss, #10'content-length: ' + IStr(BodyLen) + #10'content-type: ' + CType);
      BufAdd(Ss, #10'x-content-sha256: ' + Sha);
      Lst := Lst + ' content-length content-type x-content-sha256';
      BufAdd(HHdrs, 'Content-Type: ' + CType + #13#10'x-content-sha256: ' + Sha + #13#10);
    End
    Else If CType <> '' Then BufAdd(HHdrs, 'Content-Type: ' + CType + #13#10);
    Sha256(Ss.P, Ss.Len, H);
    BufFree(Ss);
    If Not RsaSign(@H, @S, K) Then
    Begin
      OciErr := 'signature RSA impossible';
      Exit;
    End;
    BufAdd(HHdrs, 'Authorization: Signature version="1",keyId="' + OciTenancy + '/');
    BufAdd(HHdrs, OciUser + '/' + OciFinger + '",algorithm="rsa-sha256",headers="' + Lst + '",signature="');
    B64Enc(@S, K, HHdrs);
    BufAdd(HHdrs, '"'#13#10);
    Old := UtcSkew;
    If Not HttpRequest(Method, Host, Path, '', Body, BodyLen) Then
    Begin
      OciErr := HErr;
      Exit;
    End;
    If (HStatus >= 200) And (HStatus <= 299) Then
    Begin
      OciCall := True;
      Exit;
    End;
    OciErr := ServiceError;
    { horloge trop decalee : un nouvel essai avec l'heure du serveur }
    If (HStatus <> 401) Or (Abs(Old - UtcSkew) < 120) Then Exit;
  End;
End;

{ espace de noms d'Object Storage et seau }
Function OciCheck(Var Info : String) : Boolean;
Begin
  OciCheck := False;
  Info := '';
  If Not RsaLoadKey(OciKeyFile) Then
  Begin
    OciErr := RsErr;
    Exit;
  End;
  If (OciFinger = '') Or (LoStr(OciFinger) <> RsaFingerprint) Then
  Begin
    If OciFinger <> '' Then
    Begin
      OciErr := 'l''empreinte ne correspond pas '#133' la cl'#130' (' + RsaFingerprint + ')';
      Exit;
    End;
    OciFinger := RsaFingerprint;
  End;
  If OciNs = '' Then
  Begin
    If Not OciCall('GET', OciHost('objectstorage'), '/n/', '', Nil, 0, False) Then Exit;
    OciNs := BufStr(HResp, 0, 100);
    While (OciNs <> '') And (OciNs[1] = '"') Do Delete(OciNs, 1, 1);
    While (OciNs <> '') And (OciNs[Length(OciNs)] = '"') Do Delete(OciNs, Length(OciNs), 1);
  End;
  If Not OciCall('GET', OciHost('objectstorage'), '/n/' + UrlEnc(OciNs, False) + '/b/' + UrlEnc(OciBucket, False), '',
                 Nil, 0, False) Then
  Begin
    OciErr := 'seau ' + OciBucket + ' : ' + OciErr;
    Exit;
  End;
  Info := 'espace de noms ' + OciNs + ', seau ' + OciBucket + ' (compartiment ' +
          Copy(JsonGet(HResp, 'compartmentId'), 1, 40) + '...)';
  If OciCompartment = '' Then OciCompartment := JsonGet(HResp, 'compartmentId');
  OciCheck := True;
End;

{ API Swift : jeton de session a partir de l'utilisateur et du jeton
  d'authentification }
Function SwiftAuth : Boolean;
Var Hd : String;
Begin
  SwiftAuth := False;
  Hd := 'X-Storage-User: ' + OciNs + ':' + OciUserName + #13#10'X-Storage-Pass: ' + OciToken + #13#10;
  If Not HttpRequest('GET', OciHost('swiftobjectstorage'), '/auth/v1.0', Hd, Nil, 0) Then
  Begin
    OciErr := HErr;
    Exit;
  End;
  If (HStatus < 200) Or (HStatus > 299) Then
  Begin
    OciErr := 'authentification Swift refus'#130'e (HTTP ' + IStr(HStatus) + ')';
    Exit;
  End;
  OciSwiftTok := HdrGet('X-Auth-Token');
  OciSwiftUrl := HdrGet('X-Storage-Url');
  SwiftAuth := OciSwiftTok <> '';
  If OciSwiftTok = '' Then OciErr := 'pas de X-Auth-Token';
End;

{ --- flux QCOW2 : passe 1 (grappes non vides), passe 2 (emission) --- }

Function QcowScan : Boolean;
Var Idx, NChunk, Lba, N, G, L2 : LongInt; Data : Boolean;
Begin
  QcowScan := False;
  WrMapN := (SrcTotSec + 127) Div 128;
  If WrMap <> Nil Then FreeMem(WrMap, WrMapN * 4);
  GetMem(WrMap, WrMapN * 4);
  For G := 0 To WrMapN - 1 Do WrMap^[G] := 0;
  L2 := (WrMapN + 8191) Div 8192;
  WrMeta := 2 + L2;
  QDataEnd := WrMeta;
  If JBuf = Nil Then GetMem(JBuf, ChunkBytes);
  NChunk := (SrcTotSec + ChunkSec - 1) Div ChunkSec;
  For Idx := 0 To NChunk - 1 Do
  Begin
    If JobCancel Then Exit;
    Lba := Idx * ChunkSec;
    N := MinI(ChunkSec, SrcTotSec - Lba);
    If Not SrcRead(Lba, N, JBuf, Data) Then
    Begin
      JobLog('Erreur de lecture au secteur ' + IStr(Lba) + ' : ' + SrcErr + '.');
      Exit;
    End;
    If Data Then
      For G := 0 To 15 Do
        If (G * 128 < N) And Not IsZero(@JBuf^[G * 65536], MinI(65536, (N - G * 128) * 512)) Then
        Begin
          WrMap^[Idx * 16 + G] := QDataEnd + 1;
          Inc(QDataEnd);
        End;
    ProgSet(Idx + 1, NChunk, 'Analyse du disque : ' + IStr(Idx + 1) + ' / ' + IStr(NChunk) + ' Mo');
  End;
  QcowLayout(QDataEnd, QRcAt, QRcTab, QRcBlk);
  QTotal := QRcAt + QRcTab + QRcBlk;
  QcowScan := True;
End;

{ taille totale en texte (grappes x 65 536 : plus de 2 Go possible) }
Function QcowBytesStr : String;
Var D : Array[0..19] Of LongInt; K, C, N : LongInt; S : String;
Begin
  For K := 0 To 19 Do D[K] := 0;
  N := QTotal;
  K := 0;
  While N > 0 Do
  Begin
    D[K] := N Mod 10; N := N Div 10; Inc(K);
  End;
  For N := 1 To 16 Do
  Begin
    C := 0;
    For K := 0 To 19 Do
    Begin
      D[K] := D[K] * 2 + C;
      C := D[K] Div 10; D[K] := D[K] Mod 10;
    End;
  End;
  S := '';
  K := 19;
  While (K > 0) And (D[K] = 0) Do Dec(K);
  For C := K DownTo 0 Do S := S + Chr(48 + D[C]);
  QcowBytesStr := S;
End;

{ une partie (OciBuf) envoyee : ETag gardee }
Function OciPutPart : Boolean;
Var Path, Et : String; Try_ : LongInt; Ok : Boolean;
Begin
  OciPutPart := False;
  Inc(OciPartN);
  Path := '/n/' + UrlEnc(OciNs, False) + '/b/' + UrlEnc(OciBucket, False) + '/u/' + UrlEnc(OciObject, False) +
          '?uploadId=' + UrlEnc(OciUpload, False) + '&uploadPartNum=' + IStr(OciPartN);
  Try_ := 0;
  Repeat
    Inc(Try_);
    Ok := OciCall('PUT', OciHost('objectstorage'), Path, 'application/octet-stream', OciBuf, OciBufLen, True);
    If Not Ok Then
    Begin
      JobLog('Partie ' + IStr(OciPartN) + ' : ' + OciErr + ' (essai ' + IStr(Try_) + ').');
      If (HStatus = 400) Or (HStatus = 401) Or (HStatus = 404) Or JobCancel Then Try_ := 99 Else PSleep(2000 * Try_);
    End;
  Until Ok Or (Try_ >= 4);
  If Not Ok Then Exit;
  Et := HdrGet('etag');
  If OciParts.Len > 0 Then BufAddC(OciParts, Ord(','));
  BufAdd(OciParts, '{"partNum":' + IStr(OciPartN) + ',"etag":' + JsonStr(Et) + '}');
  OciBufLen := 0;
  OciPutPart := True;
End;

Const
  AliPart = 8388608;            { parties OSS de 8 Mo (100 Ko a 5 Go, 10 000 parties au plus) }

Function AliPutPart : Boolean; Forward;

{ destination du flux (QDest) : parties OCI (cle d'API), corps d'un PUT
  Swift, ou parties OSS d'Alibaba Cloud (8 Mo) }
Function QPut(P : PBytes; N : LongInt) : Boolean;
Var K, M, Sz : LongInt;
Begin
  QPut := False;
  If QDest = 1 Then
  Begin
    If Not HttpSendBody(P, N) Then
    Begin
      OciErr := TErr;
      Exit;
    End;
  End
  Else
  Begin
    If QDest = 2 Then Sz := AliPart Else Sz := OciPart;
    K := 0;
    While K < N Do
    Begin
      M := MinI(N - K, Sz - OciBufLen);
      Move(P^[K], OciBuf^[OciBufLen], M);
      OciBufLen := OciBufLen + M;
      K := K + M;
      If OciBufLen = Sz Then
        If QDest = 2 Then
        Begin
          If Not AliPutPart Then Exit;
        End
        Else If Not OciPutPart Then Exit;
    End;
  End;
  Inc(QSent);
  QPut := True;
End;

{ emission de l'image QCOW2 dans l'ordre (en-tete, L1, L2, donnees,
  comptages) }
Function QcowStream : Boolean;
Var C : PBytes; K, L2, I, E, Ph, Idx, NChunk, Lba, N, G, B, Hi, Lo, Nm : LongInt; Data : Boolean; S : String;
Begin
  QcowStream := False;
  GetMem(C, 65536);
  L2 := (WrMapN + 8191) Div 8192;
  QSent := 0; QLost := 0;
  { grappe 0 : en-tete (version 2) }
  Zero(C, 65536);
  S := 'QFI';
  For K := 1 To 3 Do C^[K - 1] := Ord(S[K]);
  C^[3] := $FB;
  S32B(C, 4, 2); S32B(C, 20, 16);
  SecToBytes(SrcTotSec, Hi, Lo);
  S64B(C, 24, Hi, Lo);
  S32B(C, 36, L2);
  S64B(C, 40, 0, 65536);
  S64B(C, 48, QRcAt Shr 16, QRcAt Shl 16);
  S32B(C, 56, QRcTab);
  If Not QPut(C, 65536) Then Exit;
  { grappe 1 : L1 }
  Zero(C, 65536);
  For K := 0 To L2 - 1 Do
  Begin
    S32B(C, K * 8, $80000000 Or ((2 + K) Shr 16));
    S32B(C, K * 8 + 4, (2 + K) Shl 16);
  End;
  If Not QPut(C, 65536) Then Exit;
  { tables L2 }
  For I := 0 To L2 - 1 Do
  Begin
    Zero(C, 65536);
    For K := I * 8192 To MinI(WrMapN, (I + 1) * 8192) - 1 Do
      If WrMap^[K] <> 0 Then
      Begin
        Ph := WrMap^[K] - 1;
        E := (K Mod 8192) * 8;
        S32B(C, E, $80000000 Or (Ph Shr 16));
        S32B(C, E + 4, Ph Shl 16);
      End;
    If Not QPut(C, 65536) Then Exit;
  End;
  { donnees : grappes non vides de la passe 1, dans l'ordre }
  NChunk := (SrcTotSec + ChunkSec - 1) Div ChunkSec;
  For Idx := 0 To NChunk - 1 Do
  Begin
    If JobCancel Then Exit;
    Lba := Idx * ChunkSec;
    N := MinI(ChunkSec, SrcTotSec - Lba);
    Nm := 0;
    For G := 0 To 15 Do
      If (Idx * 16 + G < WrMapN) And (WrMap^[Idx * 16 + G] <> 0) Then Inc(Nm);
    If Not SrcRead(Lba, N, JBuf, Data) Then
    Begin
      JobLog('Erreur de lecture au secteur ' + IStr(Lba) + ' : ' + SrcErr + '.');
      Exit;
    End;
    If N < ChunkSec Then Zero(@JBuf^[N * 512], (ChunkSec - N) * 512);
    For G := 0 To 15 Do
      If (Idx * 16 + G < WrMapN) Then
      Begin
        If WrMap^[Idx * 16 + G] <> 0 Then
        Begin
          If Not QPut(@JBuf^[G * 65536], 65536) Then Exit;
        End
        Else If Not IsZero(@JBuf^[G * 65536], 65536) Then Inc(QLost);
      End;
    ProgSet(Idx + 1, NChunk, 'T'#130'l'#130'versement : ' + IStr(Idx + 1) + ' / ' + IStr(NChunk) + ' Mo (' +
            IStr(QSent Div 16) + ' Mo envoy'#130's)');
  End;
  { tables de comptage : toutes les grappes sont utilisees une fois }
  For B := 0 To QRcTab - 1 Do
  Begin
    Zero(C, 65536);
    For K := 0 To QRcBlk - 1 Do
      If K Div 8192 = B Then
      Begin
        E := QRcAt + QRcTab + K;
        S32B(C, (K Mod 8192) * 8, E Shr 16);
        S32B(C, (K Mod 8192) * 8 + 4, E Shl 16);
      End;
    If Not QPut(C, 65536) Then Exit;
  End;
  For B := 0 To QRcBlk - 1 Do
  Begin
    Zero(C, 65536);
    For K := 0 To 32767 Do
      If B * 32768 + K < QTotal Then S16B(C, K * 2, 1);
    If Not QPut(C, 65536) Then Exit;
  End;
  FreeMem(C, 65536);
  If QLost > 0 Then
    JobLog('Attention : ' + IStr(QLost) + ' grappes ont chang'#130' pendant la copie (disque en service).');
  QcowStream := True;
End;

{ image personnalisee OCI a partir de la source }
Function RunOciJob : Boolean;
Var Info, Body, Path, St : String; Wait, T0 : LongInt; Cb : TBuf;
Begin
  RunOciJob := False;
  OciImage := '';
  OciObject := LoStr(JName) + '.qcow2';
  JobLog('OCI : r'#130'gion ' + OciRegion + ', seau ' + OciBucket);
  If OciMode = 0 Then
  Begin
    If Not OciCheck(Info) Then
    Begin
      JobLog('Erreur : ' + OciErr + '.');
      Exit;
    End;
    JobLog('Connexion v'#130'rifi'#130'e : ' + Info + '.');
  End
  Else
  Begin
    If Not SwiftAuth Then
    Begin
      JobLog('Erreur : ' + OciErr + '.');
      Exit;
    End;
    JobLog('Authentification Swift r'#130'ussie (' + OciUserName + ').');
  End;
  ProgSet(0, 1, 'Pr'#130'paration de la source');
  MkCloud := (JDest = DsAws) Or (JDest = DsOci) Or (JDest = DsAli) Or (JForCloud <> 0); MkAws := (JDest = DsAws) Or (JForCloud = 1);
  MkAli := (JDest = DsAli) Or (JForCloud = 3);
  CopyCloudCheck;
  If Not SrcPrepare(JContent, JSizeMb) Then
  Begin
    JobLog('Erreur : ' + SrcErr + '.');
    Exit;
  End;
  If SrcMode = 1 Then
    JobLog('Disque construit : ' + IStr(NCount - 1) + ' fichiers et dossiers (' + IStr(SrcUsedMb) + ' Mo).')
  Else JobLog('Disque d''OS/2-0 : ' + IStr(SrcDiskSec Div 2048) + ' Mo, copi'#130' secteur par secteur.');
  JobLog('Passe 1 : relev'#130' des grappes non vides...');
  If Not QcowScan Then
  Begin
    SrcDone;
    Exit;
  End;
  JobLog('Image QCOW2 de ' + IStr(QTotal Div 16) + ' Mo (' + IStr(QDataEnd - WrMeta) + ' grappes de 64 Ko) : ' +
         OciObject);
  T0 := PTicks;
  If OciMode = 0 Then
  Begin
    { envoi en plusieurs parties }
    Path := '/n/' + UrlEnc(OciNs, False) + '/b/' + UrlEnc(OciBucket, False) + '/u';
    Body := '{"object":' + JsonStr(OciObject) + ',"contentType":"application/octet-stream"}';
    If Not OciCall('POST', OciHost('objectstorage'), Path, 'application/json', @Body[1], Length(Body), False) Then
    Begin
      JobLog('Erreur (CreateMultipartUpload) : ' + OciErr + '.');
      SrcDone;
      Exit;
    End;
    OciUpload := JsonGet(HResp, 'uploadId');
    BufInit(OciParts);
    OciPartN := 0; OciBufLen := 0;
    If OciBuf = Nil Then GetMem(OciBuf, OciPart);
    QDest := 0;
    OciStreamOk := QcowStream;
    If OciStreamOk And (OciBufLen > 0) Then OciStreamOk := OciPutPart;
    Path := '/n/' + UrlEnc(OciNs, False) + '/b/' + UrlEnc(OciBucket, False) + '/u/' + UrlEnc(OciObject, False) +
            '?uploadId=' + UrlEnc(OciUpload, False);
    If Not OciStreamOk Then
    Begin
      If JobCancel Then JobLog('Annul'#130' par l''utilisateur.')
      Else JobLog('Erreur (UploadPart) : ' + OciErr + '.');
      Dummy := Ord(OciCall('DELETE', OciHost('objectstorage'), Path, '', Nil, 0, False));
      SrcDone;
      BufFree(OciParts);
      Exit;
    End;
    { CommitMultipartUpload (liste dans un tampon : plusieurs centaines de parties) }
    BufInit(Cb);
    BufAdd(Cb, '{"partsToCommit":[');
    BufAddB(Cb, OciParts.P, OciParts.Len);
    BufAdd(Cb, ']}');
    If Not OciCall('POST', OciHost('objectstorage'), Path, 'application/json', Cb.P, Cb.Len, False) Then
    Begin
      JobLog('Erreur (CommitMultipartUpload) : ' + OciErr + '.');
      BufFree(Cb); BufFree(OciParts);
      SrcDone;
      Exit;
    End;
    BufFree(Cb); BufFree(OciParts);
    JobLog(IStr(OciPartN) + ' parties envoy'#130'es (' + IStr(QTotal Div 16) + ' Mo, ' + IStr((PTicks - T0) Div 1000) +
           ' s).');
  End
  Else
  Begin
    { Swift : un seul PUT de la taille connue (5 Go au plus) }
    SplitHostPort(OciSwiftUrl, Info, Wait);
    Path := Copy(OciSwiftUrl, Pos(Info, OciSwiftUrl) + Length(Info), 255);
    If Pos(':', Path) = 1 Then Delete(Path, 1, Pos('/', Path) - 1);
    Path := Path + '/' + UrlEnc(OciBucket, False) + '/' + UrlEnc(OciObject, False);
    HCLen := QcowBytesStr;
    OciStreamOk := HttpSendHead('PUT', Info, Path, 'X-Auth-Token: ' + OciSwiftTok + #13#10 +
                                'Content-Type: application/octet-stream'#13#10, 0);
    HCLen := '';
    QDest := 1;
    If OciStreamOk Then OciStreamOk := QcowStream;
    If OciStreamOk Then OciStreamOk := HttpReadResponse(False);
    If OciStreamOk And ((HStatus < 200) Or (HStatus > 299)) Then
    Begin
      OciErr := ServiceError;
      OciStreamOk := False;
    End;
    If Not OciStreamOk Then
    Begin
      If JobCancel Then JobLog('Annul'#130' par l''utilisateur.') Else JobLog('Erreur (PUT Swift) : ' + OciErr + '.');
      HttpClose;
      SrcDone;
      Exit;
    End;
    JobLog('Objet ' + OciObject + ' d'#130'pos'#130' (' + IStr(QTotal Div 16) + ' Mo, ' + IStr((PTicks - T0) Div 1000) +
           ' s).');
  End;
  SrcDone;
  If WrMap <> Nil Then FreeMem(WrMap, WrMapN * 4);
  WrMap := Nil;
  If OciMode = 1 Then
  Begin
    JobLog('Avec un jeton d''authentification, l''image s''importe depuis la console OCI : Calcul -> Images ' +
           'personnalis'#130'es -> Importer, seau ' + OciBucket + ', objet ' + OciObject +
           ', type QCOW2, mode '#130'mul'#130'.');
    JResult := OciObject;
    HttpClose;
    RunOciJob := True;
    Exit;
  End;
  { CreateImage : mode emule (disque IDE, carte e1000) }
  ProgSet(0, 1, 'Cr'#130'ation de l''image personnalis'#130'e');
  BufInit(Cb);
  BufAdd(Cb, '{"compartmentId":' + JsonStr(OciCompartment) + ',"displayName":' + JsonStr(JName));
  BufAdd(Cb, ',"launchMode":"EMULATED","imageSourceDetails":{"sourceType":"objectStorageTuple","namespaceName":');
  BufAdd(Cb, JsonStr(OciNs) + ',"bucketName":' + JsonStr(OciBucket) + ',"objectName":' + JsonStr(OciObject));
  BufAdd(Cb, ',"sourceImageType":"QCOW2","operatingSystem":"OS/2-0","operatingSystemVersion":' + JsonStr(AppVer) + '}}');
  If Not OciCall('POST', OciHost('iaas'), '/20160918/images', 'application/json', Cb.P, Cb.Len, False) Then
  Begin
    BufFree(Cb);
    JobLog('Erreur (CreateImage) : ' + OciErr + '.');
    Exit;
  End;
  BufFree(Cb);
  OciImage := JsonGet(HResp, 'id');
  JobLog('Image ' + OciImage + ' en cours d''importation...');
  Wait := 0;
  St := JsonGet(HResp, 'lifecycleState');
  While (St <> 'AVAILABLE') And (Wait < 240) Do
  Begin
    If JobCancel Then
    Begin
      JobLog('Attente annul'#130'e : l''importation continue chez OCI (' + OciImage + ').');
      HttpClose;
      Exit;
    End;
    PSleep(10000);
    Inc(Wait);
    If OciCall('GET', OciHost('iaas'), '/20160918/images/' + UrlEnc(OciImage, False), '', Nil, 0, False) Then
    Begin
      St := JsonGet(HResp, 'lifecycleState');
      ProgSet(Wait Mod 60, 60, 'Importation de l''image : ' + St);
    End;
    If (St = 'DELETED') Or (St = 'DISABLED') Then
    Begin
      JobLog('Erreur : l''importation a '#130'chou'#130' (' + St + ').');
      HttpClose;
      Exit;
    End;
  End;
  HttpClose;
  If St <> 'AVAILABLE' Then
  Begin
    JobLog('L''importation n''est pas termin'#130'e apr'#138's 40 min ; elle continue chez OCI (' + OciImage + ').');
    JResult := OciImage;
    RunOciJob := True;
    Exit;
  End;
  JobLog('Image personnalis'#130'e pr'#136'te : ' + OciImage + ' (' + JName + ').');
  JobLog('Lancement : Calcul -> Instances -> Cr'#130'er, image personnalis'#130'e ' + JName + ', forme VM.Standard ' +
         '(mode '#130'mul'#130').');
  JResult := OciImage;
  RunOciJob := True;
End;
{ ==================================================================== }
{ Alibaba Cloud : API RPC signees ACS3-HMAC-SHA256 (ECS, STS, RAM, VPC),}
{ Object Storage Service signe OSS4-HMAC-SHA256 (envoi en plusieurs     }
{ parties, MD5 et CRC-64 verifies), ImportImage (image QCOW2), instance }
{ ==================================================================== }

{ Chemin d'Alibaba Cloud (meme qualite que AWS et OCI) :
    1. STS GetCallerIdentity : la cle AccessKey est-elle valide (compte) ;
    2. OSS : le seau (bucket) existe-t-il dans la region (GetBucketInfo,
       sinon PutBucket, prive) ;
    3. RAM : le role de service AliyunECSImageImportDefaultRole, qu'exige
       ImportImage pour lire l'objet OSS, existe-t-il (GetRole) ; sinon
       CreateRole (relation de confiance : ecs.aliyuncs.com) puis
       AttachPolicyToRole (strategie systeme AliyunECSImageImportRolePolicy) ;
    4. image QCOW2 fabriquee a la volee comme pour OCI (passe 1 : grappes
       non vides ; passe 2 : emission), sans fichier temporaire, envoyee
       dans OSS en parties de 8 Mo : InitiateMultipartUpload, UploadPart
       (Content-MD5 verifie par OSS, ETag et x-oss-hash-crc64ecma
       verifies ici, quatre essais par partie), CompleteMultipartUpload
       (CRC-64 de tout l'objet compare), AbortMultipartUpload en cas
       d'echec ;
    5. ECS ImportImage (Platform Others Linux, OSType linux, BootMode
       BIOS, Architecture x86_64 ou i386, Features.NvmeSupport
       unsupported : le disque est lu par l'INT 13h du BIOS), puis
       DescribeImages (Status, Progress) et DescribeTasks jusqu'a
       Available ;
    6. facultatif : RunInstances (type d'instance choisi ; groupe de
       securite et vSwitch donnes, sinon les premiers du compte).
  Pourquoi QCOW2 (ImportImage lit RAW, VHD et QCOW2) : seules les grappes
  non vides partent (un disque de 1 Go qui porte 80 Mo envoie environ
  80 Mo, la ou RAW enverrait 1 Go et un VHD fixe plus encore), l'image
  est produite en flux sans fichier temporaire (un fichier d'OS/2-0 fait
  2 Go au plus), et le meme flux sert deja a OCI.
  Les cles : AccessKey ID dans le champ ou /KEY:, AccessKey Secret par
  SET ALIBABA_CLOUD_ACCESS_KEY_SECRET (noms des kits d'Alibaba Cloud,
  aussi ALIBABA_CLOUD_ACCESS_KEY_ID et ALIBABA_CLOUD_SECURITY_TOKEN) ou
  par le fichier .csv de la console RAM ; le secret n'est ni enregistre
  (MIGTOOLS.INI) ni ecrit dans le journal : il sert seulement a signer. }

Const
  NAliRegions = 26;
  AliRegions : Array[0..NAliRegions - 1] Of String[16] = ('us-east-1', 'us-west-1', 'eu-central-1', 'eu-west-1',
    'me-east-1', 'me-central-1', 'ap-southeast-1', 'ap-southeast-3', 'ap-southeast-5', 'ap-southeast-6',
    'ap-southeast-7', 'ap-northeast-1', 'ap-northeast-2', 'cn-hongkong', 'cn-hangzhou', 'cn-shanghai', 'cn-beijing',
    'cn-shenzhen', 'cn-qingdao', 'cn-zhangjiakou', 'cn-huhehaote', 'cn-wulanchabu', 'cn-chengdu', 'cn-guangzhou',
    'cn-heyuan', 'cn-fuzhou');
  AliRoleDef = 'AliyunECSImageImportDefaultRole';
  AliRolePol = 'AliyunECSImageImportRolePolicy';
  AliEmptySha = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
  AliTrust = '{"Statement":[{"Action":"sts:AssumeRole","Effect":"Allow","Principal":{"Service":' +
             '["ecs.aliyuncs.com"]}}],"Version":"1"}';

Var
  AliKeyId, AliRegion, AliBucket : String;
  AliSecret : String;           { jamais enregistre ni ecrit dans le journal }
  AliTok : TBuf;                { jeton STS facultatif (ALIBABA_CLOUD_SECURITY_TOKEN) ; jamais enregistre }
  AliKeysFile : String;         { fichier .csv de la console RAM (page Alibaba, /ALIKEYS:) }
  AliErr, AliCode : String;
  AliArch : String[8];          { x86_64 (defaut) ou i386 }
  AliRole : Boolean;            { creer le role de service s'il manque }
  AliInstType, AliVSwitch, AliSecGroup, AliDiskCat : String;
  AliImage, AliTask, AliObject, AliInstance, AliAccount, AliArn : String;
  AliUpload : String;
  AliParts : TBuf;              { <Part>...</Part> de CompleteMultipartUpload }
  AliPartN : LongInt;
  AliCrcH, AliCrcL : LongInt;   { CRC-64 (ECMA-182, celui d'OSS) de l'objet envoye }
  AliDenied : Boolean;          { RAM a refuse une action (boite Droits Alibaba Cloud) }
  AliMissing : String;          { action refusee }
  AliDenyMsg : String;
  AliRoleTxt : String;          { etat du role de service (Tester la connexion) }
  AliPN : Array[0..39] Of String[64];
  AliPV : Array[0..39] Of String;
  AliPC : LongInt;
  Crc64T : Array[0..511] Of LongInt;
  Crc64Ok : Boolean;

{ --- CRC-64 d'OSS (ECMA-182 reflechi, valeur initiale et finale a 1 :
  CRC-64/XZ) sur deux moities de 32 bits ; registre H:L --- }
Procedure Crc64Init;
Var I, J, H, L, C : LongInt;
Begin
  If Crc64Ok Then Exit;
  For I := 0 To 255 Do
  Begin
    H := 0; L := I;
    For J := 1 To 8 Do
    Begin
      C := L And 1;
      L := ((L Shr 1) And $7FFFFFFF) Or (H Shl 31);
      H := (H Shr 1) And $7FFFFFFF;
      If C <> 0 Then
      Begin
        H := H Xor LongInt($C96C5795);
        L := L Xor LongInt($D7870F42);
      End;
    End;
    Crc64T[I * 2] := H; Crc64T[I * 2 + 1] := L;
  End;
  Crc64Ok := True;
End;

Procedure Crc64Upd(Var H, L : LongInt; P : PBytes; N : LongInt);
Var K, I, Hh, Ll : LongInt;
Begin
  Hh := H; Ll := L;
  For K := 0 To N - 1 Do
  Begin
    I := ((Ll Xor P^[K]) And $FF) * 2;
    Ll := ((Ll Shr 8) And $00FFFFFF) Or (Hh Shl 24);
    Hh := (Hh Shr 8) And $00FFFFFF;
    Hh := Hh Xor Crc64T[I];
    Ll := Ll Xor Crc64T[I + 1];
  End;
  H := Hh; L := Ll;
End;

{ entier de 64 bits sans signe H:L en decimal (en-tete x-oss-hash-crc64ecma) }
Function U64Str(H, L : LongInt) : String;
Var W : Array[0..3] Of LongInt; K, R, V : LongInt; S : String; Nul : Boolean;
Begin
  W[0] := (H Shr 16) And $FFFF; W[1] := H And $FFFF; W[2] := (L Shr 16) And $FFFF; W[3] := L And $FFFF;
  S := '';
  Repeat
    R := 0; Nul := True;
    For K := 0 To 3 Do
    Begin
      V := R * 65536 + W[K];
      W[K] := V Div 10; R := V Mod 10;
      If W[K] <> 0 Then Nul := False;
    End;
    S := Chr(48 + R) + S;
  Until Nul;
  U64Str := S;
End;

{ CRC-64 d'un tampon (valeur finale) en decimal }
Function Crc64Str(P : PBytes; N : LongInt) : String;
Var H, L : LongInt;
Begin
  Crc64Init;
  H := -1; L := -1;
  Crc64Upd(H, L, P, N);
  Crc64Str := U64Str(Not H, Not L);
End;

{ --- encodage (RFC 3986, comme les kits d'Alibaba Cloud : lettres,
  chiffres, - _ . ~ ; l'espace devient %20) dans un tampon --- }
Procedure UrlEncB(Var B : TBuf; Const S : String; KeepSlash : Boolean);
Const Hx : String[16] = '0123456789ABCDEF';
Var K : LongInt; C : Char;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If (C In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~']) Or (KeepSlash And (C = '/')) Then BufAddC(B, Ord(C))
    Else
    Begin
      BufAddC(B, Ord('%'));
      BufAddC(B, Ord(Hx[(Ord(C) Shr 4) + 1]));
      BufAddC(B, Ord(Hx[(Ord(C) And 15) + 1]));
    End;
  End;
End;

{ AAAA-MM-JJTHH:MM:SSZ (x-acs-date) }
Function AliIsoDate(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S, Wd);
  AliIsoDate := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + 'T' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + 'Z';
End;

{ signature ACS3-HMAC-SHA256 de la requete canonique Cr (hexadecimal) :
  HMAC-SHA256(secret, "ACS3-HMAC-SHA256" LF SHA256hex(requete canonique)) }
Function AliSig3(Var Cr : TBuf; Const Secret : String) : String;
Var H : TB32; Sts, Sec : String;
Begin
  Sts := 'ACS3-HMAC-SHA256'#10 + Sha256Hex(Cr.P, Cr.Len);
  Sec := Secret;
  Hmac(@Sec[1], Length(Sec), @Sts[1], Length(Sts), H);
  FillChar(Sec, SizeOf(Sec), 0);
  AliSig3 := HexLo(@H, 32);
End;

{ signature OSS4-HMAC-SHA256 de la requete canonique Cr : cle derivee de
  "aliyun_v4" + secret, date (AAAAMMJJ), region, "oss", "aliyun_v4_request" }
Function OssSig4(Var Cr : TBuf; Const Date, Region, Secret : String) : String;
Var Sts, Sec : String; KDate, KReg, KSvc, KSig, Sig : TB32;
Begin
  Sts := 'OSS4-HMAC-SHA256'#10 + Date + #10 + Copy(Date, 1, 8) + '/' + Region + '/oss/aliyun_v4_request'#10 +
         Sha256Hex(Cr.P, Cr.Len);
  Sec := 'aliyun_v4' + Secret;
  HmacStr(@Sec[1], Length(Sec), Copy(Date, 1, 8), KDate);
  FillChar(Sec, SizeOf(Sec), 0);
  HmacStr(@KDate, 32, Region, KReg);
  HmacStr(@KReg, 32, 'oss', KSvc);
  HmacStr(@KSvc, 32, 'aliyun_v4_request', KSig);
  HmacStr(@KSig, 32, Sts, Sig);
  FillChar(KDate, 32, 0); FillChar(KReg, 32, 0); FillChar(KSvc, 32, 0); FillChar(KSig, 32, 0);
  OssSig4 := HexLo(@Sig, 32);
End;

{ --- points d'acces (ceux des kits d'Alibaba Cloud) --- }

Function AliEcsHost : String;
Begin
  If AliRegion = 'cn-hangzhou' Then AliEcsHost := 'ecs-cn-hangzhou.aliyuncs.com'
  Else AliEcsHost := 'ecs.' + AliRegion + '.aliyuncs.com';
End;

Function AliVpcHost : String;
Begin
  If AliRegion = 'cn-hangzhou' Then AliVpcHost := 'vpc.aliyuncs.com'
  Else AliVpcHost := 'vpc.' + AliRegion + '.aliyuncs.com';
End;

Function AliOssHost : String;
Begin
  AliOssHost := AliBucket + '.oss-' + AliRegion + '.aliyuncs.com';
End;

{ un parametre de l'appel RPC suivant }
Procedure AliP(Const N, V : String);
Begin
  If AliPC >= 40 Then Exit;
  AliPN[AliPC] := N; AliPV[AliPC] := V;
  Inc(AliPC);
End;

Function AliMask(Const K : String) : String;
Begin
  If Length(K) <= 8 Then AliMask := '****' Else AliMask := Copy(K, 1, 4) + '...' + Copy(K, Length(K) - 3, 4);
End;

{ appel RPC (ECS, STS, RAM, VPC) : POST, parametres dans la requete
  (tries, encodes), corps vide ; en-tetes signes : accept, host,
  x-acs-action, x-acs-content-sha256, x-acs-date, x-acs-security-token
  (jeton STS), x-acs-signature-nonce, x-acs-version }
Function AliRpc1(Const Host, Action, Version : String) : Boolean;
Var Cr, Q : TBuf; A, B : LongInt; Tn : String[64]; T, Date, Nonce, Signed : String;
Begin
  AliRpc1 := False;
  AliErr := ''; AliCode := '';
  If (AliKeyId = '') Or (AliSecret = '') Then
  Begin
    AliErr := 'AccessKey ID et AccessKey Secret n'#130'cessaires';
    Exit;
  End;
  For A := 1 To AliPC - 1 Do
    For B := A DownTo 1 Do
      If AliPN[B] < AliPN[B - 1] Then
      Begin
        Tn := AliPN[B]; AliPN[B] := AliPN[B - 1]; AliPN[B - 1] := Tn;
        T := AliPV[B]; AliPV[B] := AliPV[B - 1]; AliPV[B - 1] := T;
      End;
  BufInit(Q);
  For A := 0 To AliPC - 1 Do
  Begin
    If A > 0 Then BufAddC(Q, Ord('&'));
    UrlEncB(Q, AliPN[A], False);
    BufAddC(Q, Ord('='));
    UrlEncB(Q, Utf8Of(AliPV[A]), False);
  End;
  Date := AliIsoDate(NowUtc);
  Nonce := NewUuid;
  BufInit(Cr);
  BufAdd(Cr, 'POST'#10'/'#10);
  BufAddB(Cr, Q.P, Q.Len);
  BufAdd(Cr, #10'accept:application/json'#10'host:' + Host + #10'x-acs-action:' + Action + #10);
  BufAdd(Cr, 'x-acs-content-sha256:' + AliEmptySha + #10'x-acs-date:' + Date + #10);
  Signed := 'accept;host;x-acs-action;x-acs-content-sha256;x-acs-date';
  If AliTok.Len > 0 Then
  Begin
    BufAdd(Cr, 'x-acs-security-token:');
    BufAddB(Cr, AliTok.P, AliTok.Len);
    BufAddC(Cr, 10);
    Signed := Signed + ';x-acs-security-token';
  End;
  BufAdd(Cr, 'x-acs-signature-nonce:' + Nonce + #10'x-acs-version:' + Version + #10#10);
  Signed := Signed + ';x-acs-signature-nonce;x-acs-version';
  BufAdd(Cr, Signed + #10 + AliEmptySha);
  HHdrs.Len := 0;
  BufAdd(HHdrs, 'Accept: application/json'#13#10'x-acs-action: ' + Action + #13#10'x-acs-version: ' + Version +
         #13#10'x-acs-date: ' + Date + #13#10'x-acs-signature-nonce: ' + Nonce + #13#10);
  BufAdd(HHdrs, 'x-acs-content-sha256: ' + AliEmptySha + #13#10);
  If AliTok.Len > 0 Then
  Begin
    BufAdd(HHdrs, 'x-acs-security-token: ');
    BufAddB(HHdrs, AliTok.P, AliTok.Len);
    BufAdd(HHdrs, #13#10);
  End;
  BufAdd(HHdrs, 'Authorization: ACS3-HMAC-SHA256 Credential=' + AliKeyId + ',SignedHeaders=' + Signed);
  BufAdd(HHdrs, ',Signature=' + AliSig3(Cr, AliSecret) + #13#10);
  BufFree(Cr);
  HPath.Len := 0;
  BufAdd(HPath, '/');
  If Q.Len > 0 Then
  Begin
    BufAddC(HPath, Ord('?'));
    BufAddB(HPath, Q.P, Q.Len);
  End;
  BufFree(Q);
  If Not HttpRequest('POST', Host, '/', '', Nil, 0) Then
  Begin
    AliErr := HErr;
    Exit;
  End;
  If (HStatus < 200) Or (HStatus > 299) Then
  Begin
    AliCode := JsonGet(HResp, 'Code');
    AliErr := ServiceError;
    Exit;
  End;
  AliRpc1 := True;
End;

{ horloge decalee (InvalidTimeStamp) : un nouvel essai avec l'heure du
  serveur (en-tete Date) ; les parametres sont oublies ensuite }
Function AliRpc(Const Host, Action, Version : String) : Boolean;
Var Old : LongInt; Ok : Boolean;
Begin
  Old := UtcSkew;
  Ok := AliRpc1(Host, Action, Version);
  If (Not Ok) And ((HStatus = 400) Or (HStatus = 403)) And (Abs(Old - UtcSkew) >= 120) Then
    Ok := AliRpc1(Host, Action, Version);
  AliPC := 0;
  AliRpc := Ok;
End;

{ requete OSS signee (OSS4-HMAC-SHA256 ; corps non signe UNSIGNED-PAYLOAD,
  comme les kits d'Alibaba Cloud : l'integrite des parties est verifiee par
  Content-MD5 et le CRC-64) ; Key : objet ('' : le seau lui-meme) ; Query :
  parametres tries et encodes ('uploads', 'partNumber=1&uploadId=...') ;
  CType, Md5 : Content-Type et Content-MD5 (signes s'ils sont presents) }
Function OssCall1(Const Method, Key, Query, CType, Md5 : String; Body : PBytes; BodyLen : LongInt) : Boolean;
Var Host, Date, Path : String; Cr, Pb : TBuf;
Begin
  OssCall1 := False;
  AliErr := ''; AliCode := '';
  Host := AliOssHost;
  Date := AmzDate(NowUtc);
  BufInit(Cr);
  BufAdd(Cr, Method + #10'/' + AliBucket + '/');
  UrlEncB(Cr, Key, True);
  BufAdd(Cr, #10 + Query + #10);
  HHdrs.Len := 0;
  If Md5 <> '' Then
  Begin
    BufAdd(Cr, 'content-md5:' + Md5 + #10);
    BufAdd(HHdrs, 'Content-MD5: ' + Md5 + #13#10);
  End;
  If CType <> '' Then
  Begin
    BufAdd(Cr, 'content-type:' + CType + #10);
    BufAdd(HHdrs, 'Content-Type: ' + CType + #13#10);
  End;
  BufAdd(Cr, 'x-oss-content-sha256:UNSIGNED-PAYLOAD'#10'x-oss-date:' + Date + #10);
  BufAdd(HHdrs, 'x-oss-content-sha256: UNSIGNED-PAYLOAD'#13#10'x-oss-date: ' + Date + #13#10);
  If AliTok.Len > 0 Then
  Begin
    BufAdd(Cr, 'x-oss-security-token:');
    BufAddB(Cr, AliTok.P, AliTok.Len);
    BufAddC(Cr, 10);
    BufAdd(HHdrs, 'x-oss-security-token: ');
    BufAddB(HHdrs, AliTok.P, AliTok.Len);
    BufAdd(HHdrs, #13#10);
  End;
  BufAdd(Cr, #10#10'UNSIGNED-PAYLOAD');
  BufAdd(HHdrs, 'Authorization: OSS4-HMAC-SHA256 Credential=' + AliKeyId + '/' + Copy(Date, 1, 8) + '/' + AliRegion +
         '/oss/aliyun_v4_request, Signature=' + OssSig4(Cr, Date, AliRegion, AliSecret) + #13#10);
  BufFree(Cr);
  BufInit(Pb);
  BufAddC(Pb, Ord('/'));
  UrlEncB(Pb, Key, True);
  If Query <> '' Then
  Begin
    BufAddC(Pb, Ord('?'));
    BufAdd(Pb, Query);
  End;
  HPath.Len := 0;
  BufAddB(HPath, Pb.P, Pb.Len);
  BufFree(Pb);
  Path := '/';
  If Not HttpRequest(Method, Host, Path, '', Body, BodyLen) Then
  Begin
    AliErr := HErr;
    Exit;
  End;
  If (HStatus < 200) Or (HStatus > 299) Then
  Begin
    AliCode := XmlGet(HResp, 'Code');
    AliErr := ServiceError;
    Exit;
  End;
  OssCall1 := True;
End;

Function OssCall(Const Method, Key, Query, CType, Md5 : String; Body : PBytes; BodyLen : LongInt) : Boolean;
Var Old : LongInt; Ok : Boolean;
Begin
  Old := UtcSkew;
  Ok := OssCall1(Method, Key, Query, CType, Md5, Body, BodyLen);
  If (Not Ok) And (HStatus = 403) And (Abs(Old - UtcSkew) >= 120) Then
    Ok := OssCall1(Method, Key, Query, CType, Md5, Body, BodyLen);
  OssCall := Ok;
End;

{ refus de RAM (droits de l'utilisateur de la cle) : action refusee et
  marche a suivre ; un refus de signature ou de cle n'en est pas un }
Procedure AliDeniedHint(Const Act : String);
Var Why : String;
Begin
  If (HStatus <> 403) And (HStatus <> 401) Then Exit;
  If (Pos('SignatureDoesNotMatch', AliErr) > 0) Or (Pos('IncompleteSignature', AliErr) > 0) Then
  Begin
    JobLog('Refus d''Alibaba Cloud qui ne vient PAS des droits RAM : signature refus'#130'e (AccessKey Secret ' +
           'erron'#130', ou heure de l''ordinateur d'#130'cal'#130'e).');
    Exit;
  End;
  If (Pos('InvalidAccessKeyId', AliErr) > 0) Or (Pos('InvalidSecurityToken', AliErr) > 0) Then
  Begin
    JobLog('Refus d''Alibaba Cloud : AccessKey ID inconnu, d'#130'sactiv'#130' ou jeton STS expir'#130'.');
    Exit;
  End;
  If (Pos('Forbidden', AliErr) = 0) And (Pos('NoPermission', AliErr) = 0) And (Pos('AccessDenied', AliErr) = 0) And
     (Pos('NotAuthorized', AliErr) = 0) Then
  Begin
    Why := 'motif donn'#130' ci-dessus';
    JobLog('Refus d''Alibaba Cloud (HTTP ' + IStr(HStatus) + ') : ' + Why + '.');
    Exit;
  End;
  AliDenied := True;
  AliMissing := Act;
  AliDenyMsg := Copy(AliErr, 1, 200);
  JobLog('La connexion et la signature sont bonnes : c''est RAM qui refuse ' + Act + ' (droits de l''utilisateur ' +
         'de la cl'#130' AccessKey).');
  JobLog('Console RAM : Identit'#130's -> Utilisateurs -> l''utilisateur -> Ajouter des autorisations : strat'#130'gie ' +
         'personnalis'#130'e (Aide -> Droits Alibaba Cloud (RAM), ou Fichier -> '#144'crire la strat'#130'gie RAM).');
End;

{ identite de la cle (STS GetCallerIdentity, aucun droit necessaire) }
Function AliWhoAmI : Boolean;
Begin
  AliWhoAmI := False;
  AliAccount := ''; AliArn := '';
  If Not AliRpc('sts.aliyuncs.com', 'GetCallerIdentity', '2015-04-01') Then Exit;
  AliAccount := JsonGet(HResp, 'AccountId');
  AliArn := JsonGet(HResp, 'Arn');
  If AliAccount = '' Then
  Begin
    AliErr := 'r'#130'ponse inattendue de STS (GetCallerIdentity)';
    Exit;
  End;
  AliWhoAmI := True;
End;

{ nom de seau OSS : 3 a 63 caracteres, minuscules, chiffres et traits
  d'union, sans trait d'union au debut ni a la fin }
Function AliBucketOk(Const B : String) : Boolean;
Var K : LongInt;
Begin
  AliBucketOk := False;
  If (Length(B) < 3) Or (Length(B) > 63) Then Exit;
  For K := 1 To Length(B) Do
    If Not (B[K] In ['a'..'z', '0'..'9', '-']) Then Exit;
  If (B[1] = '-') Or (B[Length(B)] = '-') Then Exit;
  AliBucketOk := True;
End;

{ region : minuscules, chiffres et traits d'union (cn-hangzhou, us-east-1) }
Function AliRegionOk(Const R : String) : Boolean;
Var K : LongInt;
Begin
  AliRegionOk := False;
  If (Length(R) < 4) Or (Length(R) > 30) Or (Pos('-', R) = 0) Then Exit;
  For K := 1 To Length(R) Do
    If Not (R[K] In ['a'..'z', '0'..'9', '-']) Then Exit;
  AliRegionOk := True;
End;

Function AliRegionKnown(Const R : String) : Boolean;
Var K : LongInt;
Begin
  AliRegionKnown := False;
  For K := 0 To NAliRegions - 1 Do
    If AliRegions[K] = R Then AliRegionKnown := True;
End;

{ le seau existe-t-il, dans la bonne region ? Sinon (Create) il est cree
  (prive, classe Standard) ; Faux : AliErr dit pourquoi ; Info : etat }
Function AliBucketReady(Create : Boolean; Var Info : String) : Boolean;
Var Loc, Body, Ep : String;
Begin
  AliBucketReady := False;
  Info := '';
  If OssCall('GET', '', 'bucketInfo', '', '', Nil, 0) Then
  Begin
    Loc := XmlGet(HResp, 'Location');
    If (Loc <> '') And (Loc <> 'oss-' + AliRegion) Then
    Begin
      AliErr := 'le seau ' + AliBucket + ' est dans la r'#130'gion ' + Copy(Loc, 5, 40) + ' : ImportImage exige un seau ' +
                'de la r'#130'gion ' + AliRegion;
      Exit;
    End;
    Info := 'seau ' + AliBucket + ' pr'#130'sent';
    AliBucketReady := True;
    Exit;
  End;
  Ep := XmlGet(HResp, 'Endpoint');
  If Ep <> '' Then
  Begin
    AliErr := 'le seau ' + AliBucket + ' est d''une autre r'#130'gion (point d''acc'#138's ' + Ep + ')';
    Exit;
  End;
  If (HStatus <> 404) Or (Pos('NoSuchBucket', AliErr) = 0) Then
  Begin
    AliErr := 'seau ' + AliBucket + ' : ' + AliErr;
    Exit;
  End;
  If Not Create Then
  Begin
    Info := 'seau ' + AliBucket + ' absent, '#133' cr'#130'er';
    AliBucketReady := True;
    Exit;
  End;
  Body := '<?xml version="1.0" encoding="UTF-8"?><CreateBucketConfiguration><StorageClass>Standard</StorageClass>' +
          '</CreateBucketConfiguration>';
  If Not OssCall('PUT', '', '', 'application/xml', '', @Body[1], Length(Body)) Then
  Begin
    If HStatus = 409 Then
      AliErr := 'le nom de seau ' + AliBucket + ' est d'#130'j'#133' pris (les noms de seaux sont communs '#133' tous les ' +
                'comptes) : choisissez-en un autre'
    Else AliErr := 'cr'#130'ation du seau ' + AliBucket + ' (PutBucket) : ' + AliErr;
    Exit;
  End;
  JobLog('Seau OSS ' + AliBucket + ' cr'#130#130' (r'#130'gion ' + AliRegion + ', priv'#130', classe Standard).');
  Info := 'seau ' + AliBucket + ' cr'#130#130;
  AliBucketReady := True;
End;

{ role de service AliyunECSImageImportDefaultRole : ImportImage le prend
  pour lire l'objet dans OSS. Make : le creer (CreateRole) et lui attacher
  la strategie systeme AliyunECSImageImportRolePolicy s'il manque. Rend
  Faux si le role manque (ou n'est pas verifiable) ; AliRoleTxt : etat }
Function AliRoleReady(Make : Boolean) : Boolean;
Var Exists : Boolean;
Begin
  AliRoleReady := False;
  AliRoleTxt := '';
  AliP('RoleName', AliRoleDef);
  Exists := AliRpc('ram.aliyuncs.com', 'GetRole', '2015-05-01');
  If (Not Exists) And (Pos('EntityNotExist', AliErr) = 0) Then
  Begin
    AliRoleTxt := 'r'#147'le non v'#130'rifiable';
    JobLog('RAM : r'#147'le ' + AliRoleDef + ' non v'#130'rifiable (' + AliErr + ').');
    Exit;
  End;
  If Not Exists Then
  Begin
    If Not Make Then
    Begin
      AliRoleTxt := 'r'#147'le de service absent';
      JobLog('RAM : le r'#147'le ' + AliRoleDef + ' n''existe pas : ImportImage le demande pour lire OSS.');
      Exit;
    End;
    AliP('RoleName', AliRoleDef);
    AliP('AssumeRolePolicyDocument', AliTrust);
    AliP('Description', 'ECS ImportImage : lecture des images dans OSS (OS2-Zero, Outil de migration)');
    If Not AliRpc('ram.aliyuncs.com', 'CreateRole', '2015-05-01') Then
    Begin
      AliRoleTxt := 'r'#147'le absent, cr'#130'ation refus'#130'e';
      JobLog('RAM : cr'#130'ation du r'#147'le ' + AliRoleDef + ' impossible (' + AliErr + ').');
      AliDeniedHint('ram:CreateRole');
      Exit;
    End;
    JobLog('RAM : r'#147'le de service ' + AliRoleDef + ' cr'#130#130' (confiance : ecs.aliyuncs.com).');
  End;
  { strategie systeme du role }
  AliP('RoleName', AliRoleDef);
  If AliRpc('ram.aliyuncs.com', 'ListPoliciesForRole', '2015-05-01') Then
  Begin
    If BufFind(HResp, '"' + AliRolePol + '"', 0) >= 0 Then
    Begin
      AliRoleTxt := 'r'#147'le de service pr'#130'sent';
      AliRoleReady := True;
      Exit;
    End;
  End
  Else If Exists Then
  Begin
    { role present ; ses strategies ne sont pas lisibles (droit manquant) }
    AliRoleTxt := 'r'#147'le de service pr'#130'sent';
    AliRoleReady := True;
    Exit;
  End;
  If Not Make Then
  Begin
    AliRoleTxt := 'r'#147'le sans sa strat'#130'gie';
    JobLog('RAM : le r'#147'le ' + AliRoleDef + ' n''a pas la strat'#130'gie ' + AliRolePol + '.');
    Exit;
  End;
  AliP('PolicyType', 'System');
  AliP('PolicyName', AliRolePol);
  AliP('RoleName', AliRoleDef);
  If Not AliRpc('ram.aliyuncs.com', 'AttachPolicyToRole', '2015-05-01') Then
    If Pos('EntityAlreadyExists', AliErr) = 0 Then
    Begin
      AliRoleTxt := 'strat'#130'gie du r'#147'le refus'#130'e';
      JobLog('RAM : strat'#130'gie ' + AliRolePol + ' non attach'#130'e (' + AliErr + ').');
      AliDeniedHint('ram:AttachPolicyToRole');
      Exit;
    End;
  JobLog('RAM : strat'#130'gie syst'#138'me ' + AliRolePol + ' attach'#130'e au r'#147'le.');
  AliRoleTxt := 'r'#147'le de service pr'#136't';
  AliRoleReady := True;
End;

{ une partie (OciBuf) envoyee dans OSS : Content-MD5 (verifie par OSS),
  ETag et CRC-64 de la reponse verifies ici ; quatre essais }
Function AliPutPart : Boolean;
Var Q, Md, Want, Et, Ce, Crc : String; H16 : TB16; Try_, Ph, Pl : LongInt; Ok : Boolean;
Begin
  AliPutPart := False;
  Inc(AliPartN);
  Md5(OciBuf, OciBufLen, H16);
  Md := B64Str(@H16, 16);
  Want := UpStr(HexLo(@H16, 16));
  Ph := -1; Pl := -1;
  Crc64Upd(Ph, Pl, OciBuf, OciBufLen);
  Crc := U64Str(Not Ph, Not Pl);
  Q := 'partNumber=' + IStr(AliPartN) + '&uploadId=' + UrlEnc(AliUpload, False);
  Try_ := 0;
  Et := '';
  Repeat
    Inc(Try_);
    Ok := OssCall('PUT', AliObject, Q, 'application/octet-stream', Md, OciBuf, OciBufLen);
    If Ok Then
    Begin
      Et := HdrGet('ETag');
      Ce := HdrGet('x-oss-hash-crc64ecma');
      If UpStr(Et) <> '"' + Want + '"' Then
      Begin
        Ok := False;
        AliErr := 'ETag ' + Copy(Et, 1, 40) + ' diff'#130'rent du MD5 de la partie';
      End
      Else If (Ce <> '') And (Ce <> Crc) Then
      Begin
        Ok := False;
        AliErr := 'CRC-64 de la partie diff'#130'rent (' + Ce + ' au lieu de ' + Crc + ')';
      End;
    End;
    If Not Ok Then
    Begin
      JobLog('Partie ' + IStr(AliPartN) + ' : ' + AliErr + ' (essai ' + IStr(Try_) + ').');
      If (HStatus = 401) Or (HStatus = 403) Or (HStatus = 404) Or JobCancel Then Try_ := 99
      Else PSleep(2000 * Try_);
    End;
  Until Ok Or (Try_ >= 4);
  If Not Ok Then Exit;
  Crc64Upd(AliCrcH, AliCrcL, OciBuf, OciBufLen);
  BufAdd(AliParts, '<Part><PartNumber>' + IStr(AliPartN) + '</PartNumber><ETag>' + Et + '</ETag></Part>');
  OciBufLen := 0;
  AliPutPart := True;
End;

{ statut d'une image dans la reponse de DescribeImages : la premiere
  valeur de "Status" qui en est un (DetectionOptions a aussi un Status) }
Function AliImgStatus : String;
Var At, K : LongInt; S : String;
Begin
  AliImgStatus := '';
  K := 0;
  Repeat
    S := JsonGetFrom(HResp, 'Status', K, At);
    If At < 0 Then Exit;
    If (S = 'Creating') Or (S = 'Waiting') Or (S = 'Available') Or (S = 'UnAvailable') Or (S = 'CreateFailed') Or
       (S = 'Deprecated') Then
    Begin
      AliImgStatus := S;
      Exit;
    End;
    K := At;
  Until False;
End;

{ premiere chaine du tableau "Nom":["..."] de la reponse }
Function JsonFirstOf(Const Name : String) : String;
Var P, E : LongInt;
Begin
  JsonFirstOf := '';
  P := BufFind(HResp, '"' + Name + '":["', 0);
  If P < 0 Then Exit;
  P := P + Length(Name) + 5;
  E := P;
  While (E < HResp.Len) And (HResp.P^[E] <> 34) And (E - P < 120) Do Inc(E);
  JsonFirstOf := BufStr(HResp, P, E - P);
End;

{ attente de 10 s, interrompue par l'annulation (fenetre reactive) }
Procedure AliWait10;
Var K : LongInt;
Begin
  For K := 1 To 20 Do
  Begin
    If JobCancel Then Exit;
    PSleep(500);
    JobYield;
  End;
End;

{ facultatif : une instance a partir de l'image (RunInstances) }
Function AliRunInstance(Gib : LongInt) : Boolean;
Var Vpc : String;
Begin
  AliRunInstance := False;
  AliInstance := '';
  ProgSet(0, 1, 'Cr'#130'ation de l''instance ECS');
  Vpc := '';
  If AliSecGroup = '' Then
  Begin
    AliP('RegionId', AliRegion);
    AliP('PageSize', '10');
    If Not AliRpc(AliEcsHost, 'DescribeSecurityGroups', '2014-05-26') Then
    Begin
      JobLog('Instance : groupes de s'#130'curit'#130' illisibles (' + AliErr + ').');
      AliDeniedHint('ecs:DescribeSecurityGroups');
      Exit;
    End;
    AliSecGroup := JsonGet(HResp, 'SecurityGroupId');
    Vpc := JsonGet(HResp, 'VpcId');
    If AliSecGroup = '' Then
    Begin
      JobLog('Instance : aucun groupe de s'#130'curit'#130' dans ' + AliRegion + ' : cr'#130'ez un VPC, un vSwitch et un ' +
             'groupe de s'#130'curit'#130' (console ECS), ou /SECGROUP: et /VSWITCH:.');
      Exit;
    End;
    JobLog('Instance : groupe de s'#130'curit'#130' ' + AliSecGroup + ' (VPC ' + Vpc + ').');
  End;
  If AliVSwitch = '' Then
  Begin
    AliP('RegionId', AliRegion);
    If Vpc <> '' Then AliP('VpcId', Vpc);
    AliP('PageSize', '10');
    If Not AliRpc(AliVpcHost, 'DescribeVSwitches', '2016-04-28') Then
    Begin
      JobLog('Instance : vSwitch illisibles (' + AliErr + ').');
      AliDeniedHint('vpc:DescribeVSwitches');
      Exit;
    End;
    AliVSwitch := JsonGet(HResp, 'VSwitchId');
    If AliVSwitch = '' Then
    Begin
      JobLog('Instance : aucun vSwitch dans le VPC ' + Vpc + ' : cr'#130'ez-en un (console VPC) ou /VSWITCH:.');
      Exit;
    End;
    JobLog('Instance : vSwitch ' + AliVSwitch + ' (zone ' + JsonGet(HResp, 'ZoneId') + ').');
  End;
  AliP('RegionId', AliRegion);
  AliP('ImageId', AliImage);
  AliP('InstanceType', AliInstType);
  AliP('SecurityGroupId', AliSecGroup);
  AliP('VSwitchId', AliVSwitch);
  AliP('InstanceName', JName);
  AliP('Description', 'OS2-Zero (Outil de migration)');
  AliP('SystemDisk.Category', AliDiskCat);
  AliP('SystemDisk.Size', IStr(MaxI(20, Gib)));
  AliP('InstanceChargeType', 'PostPaid');
  AliP('Amount', '1');
  AliP('ClientToken', NewUuid);
  If Not AliRpc(AliEcsHost, 'RunInstances', '2014-05-26') Then
  Begin
    JobLog('Erreur (RunInstances) : ' + AliErr + '.');
    AliDeniedHint('ecs:RunInstances');
    If Pos('InvalidInstanceType', AliErr) + Pos('NotSupported', AliErr) > 0 Then
      JobLog('Type d''instance : choisissez une famille sans NVMe (g7, c7, r7, t6, u1, e...) ; l''image ' +
             'est d'#130'clar'#130'e sans NVMe (Features.NvmeSupport=unsupported).');
    Exit;
  End;
  AliInstance := JsonFirstOf('InstanceIdSets');
  JobLog('Instance cr'#130#130'e : ' + AliInstance + ' (' + AliInstType + ', disque ' + AliDiskCat + ' de ' +
         IStr(MaxI(20, Gib)) + ' Go, paiement '#133' l''usage).');
  AliRunInstance := True;
End;

{ image personnalisee ECS a partir de la source }
Function RunAliJob : Boolean;
Var Info, Body, St, Pr, Ce, Want : String; Wait, T0, Gib, K : LongInt; Cb : TBuf; H16 : TB16; Ok : Boolean;
Begin
  RunAliJob := False;
  AliImage := ''; AliTask := ''; AliInstance := '';
  AliDenied := False; AliMissing := ''; AliDenyMsg := '';
  AliObject := LoStr(JName) + '.qcow2';
  Gib := (JSizeMb + 1023) Div 1024;
  Crc64Init;
  JobLog('Alibaba Cloud : r'#130'gion ' + AliRegion + ', seau OSS ' + AliBucket + ', AccessKey ' + AliMask(AliKeyId));
  If Not AliRegionKnown(AliRegion) Then
    JobLog('Attention : r'#130'gion ' + AliRegion + ' absente de la liste connue (' + AliEcsHost + ' est essay'#130').');
  ProgSet(0, 1, 'V'#130'rification de la cl'#130' AccessKey');
  If Not AliWhoAmI Then
  Begin
    JobLog('Erreur (AccessKey, STS GetCallerIdentity) : ' + AliErr + '.');
    AliDeniedHint('sts:GetCallerIdentity');
    Exit;
  End;
  JobLog('Compte ' + AliAccount + ' : ' + AliArn + '.');
  { le seau, puis le role de service, avant de lire le disque }
  ProgSet(0, 1, 'Seau OSS ' + AliBucket);
  If Not AliBucketReady(True, Info) Then
  Begin
    JobLog('Erreur : ' + AliErr + '.');
    AliDeniedHint('oss:GetBucketInfo / oss:PutBucket');
    Exit;
  End;
  JobLog('OSS : ' + Info + ' (' + AliOssHost + ').');
  ProgSet(0, 1, 'R'#147'le de service ' + AliRoleDef);
  If AliRoleReady(AliRole) Then JobLog('RAM : ' + AliRoleTxt + ' (' + AliRoleDef + ').')
  Else
  Begin
    JobLog('Sans ce r'#147'le, ImportImage r'#130'pond NoSetRoletoECSServiceAccount. Marche '#133' suivre : Aide -> ' +
           'Droits Alibaba Cloud (RAM).');
    If AliDenied Then
    Begin
      JobLog('Rien n''a '#130't'#130' envoy'#130'. Donnez les droits RAM, ou cr'#130'ez le r'#147'le dans la console, puis ' +
             'recommencez.');
      Exit;
    End;
  End;
  ProgSet(0, 1, 'Pr'#130'paration de la source');
  MkCloud := True; MkAws := False; MkAli := True;
  CopyCloudCheck;
  If Not SrcPrepare(JContent, JSizeMb) Then
  Begin
    JobLog('Erreur : ' + SrcErr + '.');
    Exit;
  End;
  If SrcMode = 1 Then
    JobLog('Disque construit : ' + IStr(NCount - 1) + ' fichiers et dossiers (' + IStr(SrcUsedMb) + ' Mo).')
  Else JobLog('Disque d''OS/2-0 : ' + IStr(SrcDiskSec Div 2048) + ' Mo, copi'#130' secteur par secteur.');
  JobLog('Passe 1 : relev'#130' des grappes non vides...');
  If Not QcowScan Then
  Begin
    SrcDone;
    Exit;
  End;
  JobLog('Image QCOW2 de ' + IStr(QTotal Div 16) + ' Mo (' + IStr(QDataEnd - WrMeta) + ' grappes de 64 Ko) : ' +
         AliObject + ' ; disque virtuel de ' + IStr(Gib) + ' Go.');
  T0 := PTicks;
  { InitiateMultipartUpload }
  ProgSet(0, 1, 'D'#130'but de l''envoi en plusieurs parties');
  If Not OssCall('POST', AliObject, 'uploads', 'application/octet-stream', '', Nil, 0) Then
  Begin
    JobLog('Erreur (InitiateMultipartUpload) : ' + AliErr + '.');
    AliDeniedHint('oss:PutObject');
    SrcDone;
    Exit;
  End;
  AliUpload := XmlGet(HResp, 'UploadId');
  If AliUpload = '' Then
  Begin
    JobLog('Erreur : r'#130'ponse d''InitiateMultipartUpload sans UploadId.');
    SrcDone;
    Exit;
  End;
  BufInit(AliParts);
  AliPartN := 0; OciBufLen := 0;
  AliCrcH := -1; AliCrcL := -1;
  If OciBuf = Nil Then GetMem(OciBuf, OciPart);
  QDest := 2;
  Ok := QcowStream;
  If Ok And (OciBufLen > 0) Then Ok := AliPutPart;
  If Not Ok Then
  Begin
    If JobCancel Then JobLog('Annul'#130' par l''utilisateur.')
    Else JobLog('Erreur (UploadPart) : ' + AliErr + '.');
    AliDeniedHint('oss:PutObject');
    If OssCall('DELETE', AliObject, 'uploadId=' + UrlEnc(AliUpload, False), '', '', Nil, 0) Then
      JobLog('Envoi abandonn'#130' (AbortMultipartUpload) : les parties d'#130'j'#133' envoy'#130'es sont effac'#130'es.');
    SrcDone;
    BufFree(AliParts);
    Exit;
  End;
  SrcDone;
  If WrMap <> Nil Then FreeMem(WrMap, WrMapN * 4);
  WrMap := Nil;
  { CompleteMultipartUpload : liste des parties (MD5 du corps), CRC-64 de
    tout l'objet compare a celui d'OSS }
  ProgSet(0, 1, 'Fin de l''envoi (CompleteMultipartUpload)');
  BufInit(Cb);
  BufAdd(Cb, '<CompleteMultipartUpload>');
  BufAddB(Cb, AliParts.P, AliParts.Len);
  BufAdd(Cb, '</CompleteMultipartUpload>');
  BufFree(AliParts);
  Md5(Cb.P, Cb.Len, H16);
  Ok := OssCall('POST', AliObject, 'uploadId=' + UrlEnc(AliUpload, False), 'application/xml', B64Str(@H16, 16), Cb.P,
                Cb.Len);
  BufFree(Cb);
  If Not Ok Then
  Begin
    JobLog('Erreur (CompleteMultipartUpload) : ' + AliErr + '.');
    AliDeniedHint('oss:PutObject');
    Exit;
  End;
  Want := U64Str(Not AliCrcH, Not AliCrcL);
  Ce := HdrGet('x-oss-hash-crc64ecma');
  If (Ce <> '') And (Ce <> Want) Then
  Begin
    JobLog('Erreur : CRC-64 de l''objet ' + AliObject + ' diff'#130'rent (OSS ' + Ce + ', envoy'#130' ' + Want + ').');
    Exit;
  End;
  If Ce <> '' Then
    JobLog(IStr(AliPartN) + ' parties envoy'#130'es (' + IStr(QTotal Div 16) + ' Mo, ' + IStr((PTicks - T0) Div 1000) +
           ' s) ; CRC-64 de l''objet v'#130'rifi'#130' (' + Want + ').')
  Else
    JobLog(IStr(AliPartN) + ' parties envoy'#130'es (' + IStr(QTotal Div 16) + ' Mo, ' + IStr((PTicks - T0) Div 1000) +
           ' s) ; MD5 de chaque partie v'#130'rifi'#130'.');
  { ImportImage }
  ProgSet(0, 1, 'Importation de l''image (ImportImage)');
  AliP('RegionId', AliRegion);
  AliP('ImageName', JName);
  AliP('Description', 'OS2-Zero (Outil de migration), ' + CtName[JContent]);
  AliP('OSType', 'linux');
  AliP('Platform', 'Others Linux');
  AliP('Architecture', AliArch);
  AliP('BootMode', 'BIOS');
  AliP('RoleName', AliRoleDef);
  AliP('ClientToken', NewUuid);
  AliP('DiskDeviceMapping.1.OSSBucket', AliBucket);
  AliP('DiskDeviceMapping.1.OSSObject', AliObject);
  AliP('DiskDeviceMapping.1.Format', 'QCOW2');
  AliP('DiskDeviceMapping.1.DiskImageSize', IStr(Gib));
  AliP('Features.NvmeSupport', 'unsupported');
  If Not AliRpc(AliEcsHost, 'ImportImage', '2014-05-26') Then
  Begin
    JobLog('Erreur (ImportImage) : ' + AliErr + '.');
    If Pos('NoSetRoletoECSServiceAccount', AliErr) > 0 Then
      JobLog('Le r'#147'le de service ' + AliRoleDef + ' manque ou n''a pas la strat'#130'gie ' + AliRolePol +
             ' : Aide -> Droits Alibaba Cloud (RAM).')
    Else AliDeniedHint('ecs:ImportImage');
    JobLog('L''objet oss://' + AliBucket + '/' + AliObject + ' est gard'#130' : l''importation peut se refaire depuis ' +
           'la console ECS (Images -> Importer une image).');
    Exit;
  End;
  AliImage := JsonGet(HResp, 'ImageId');
  AliTask := JsonGet(HResp, 'TaskId');
  JobLog('Image ' + AliImage + ' en cours d''importation (t'#131'che ' + AliTask + ')...');
  Wait := 0;
  St := '';
  Repeat
    If JobCancel Then
    Begin
      JobLog('Attente annul'#130'e : l''importation continue chez Alibaba Cloud (' + AliImage + ').');
      HttpClose;
      Exit;
    End;
    AliWait10;
    Inc(Wait);
    AliP('RegionId', AliRegion);
    AliP('ImageId', AliImage);
    AliP('Status', 'Creating,Waiting,Available,UnAvailable,CreateFailed');
    AliP('ImageOwnerAlias', 'self');
    If AliRpc(AliEcsHost, 'DescribeImages', '2014-05-26') Then
    Begin
      St := AliImgStatus;
      Pr := JsonGet(HResp, 'Progress');
      If St = '' Then St := '?';
      K := SVal(Copy(Pr, 1, Pos('%', Pr + '%') - 1), 0);
      ProgSet(K, 100, 'Importation de l''image : ' + St + ' ' + Pr);
      If (JsonGet(HResp, 'TotalCount') = '0') Or (St = 'CreateFailed') Or (St = 'UnAvailable') Then
      Begin
        { la tache dit pourquoi }
        AliP('RegionId', AliRegion);
        AliP('TaskIds', AliTask);
        If AliRpc(AliEcsHost, 'DescribeTasks', '2014-05-26') Then
          JobLog('T'#131'che ' + AliTask + ' : ' + JsonGet(HResp, 'TaskStatus') + '.');
        JobLog('Erreur : l''importation a '#130'chou'#130' (' + St + ') : format, taille (DiskImageSize) ou r'#147'le ' +
               AliRoleDef + ' ; voir ECS -> Images.');
        HttpClose;
        Exit;
      End;
    End
    Else JobLog('DescribeImages : ' + AliErr + '.');
  Until (St = 'Available') Or (Wait >= 360);
  If St <> 'Available' Then
  Begin
    JobLog('L''importation n''est pas termin'#130'e apr'#138's 60 min ; elle continue chez Alibaba Cloud (' + AliImage +
           ').');
    JResult := AliImage;
    HttpClose;
    RunAliJob := True;
    Exit;
  End;
  JobLog('Image personnalis'#130'e pr'#136'te : ' + AliImage + ' (' + JName + ', r'#130'gion ' + AliRegion + ').');
  JResult := AliImage;
  If AliInstType <> '' Then
  Begin
    If AliRunInstance(Gib) Then JResult := AliImage + ', instance ' + AliInstance;
  End
  Else JobLog('Lancement : ECS -> Instances -> Cr'#130'er une instance -> Images personnalis'#130'es -> ' + JName +
              ' (famille sans NVMe : g7, c7, r7, t6, u1, e...).');
  JobLog('Console : ECS -> Instances -> Connexion '#133' distance -> VNC : l'''#130'cran d''OS/2-0 (bureau ' +
         'ou CMD.EXE).');
  JobLog('R'#130'seau : les ECS ont des cartes virtio, sans pilote dans OS/2-0 pour l''instant : RDP, SSH et ' +
         'Serveur Web ne sont pas joignables ; la console VNC reste disponible.');
  JobLog('L''objet oss://' + AliBucket + '/' + AliObject + ' peut '#136'tre effac'#130' (console OSS) : l''image ne ' +
         'd'#130'pend plus de lui.');
  HttpClose;
  RunAliJob := True;
End;

{ --- fichier de cles AccessKey de la console RAM (Creer une AccessKey ->
  Telecharger le fichier CSV) : "AccessKey ID,AccessKey Secret" puis la
  ligne des cles ; ou sans en-tete, LTAI... suivi du secret. Le secret
  reste en memoire seulement (tampon efface). --- }

Function AliKeyLike(Const S : String) : Boolean;
Var I : LongInt;
Begin
  AliKeyLike := False;
  If (Length(S) < 16) Or (Length(S) > 128) Then Exit;
  If Copy(S, 1, 4) <> 'LTAI' Then Exit;
  For I := 1 To Length(S) Do
    If Not (S[I] In ['A'..'Z', 'a'..'z', '0'..'9']) Then Exit;
  AliKeyLike := True;
End;

Function AliLoadCsv(Name : String; Var Key, Sec, Err : String) : Boolean;
Var B : TBuf; I, P, CKey, CSec, K, N : LongInt; L, F, G : String; Hdr : Boolean;
Begin
  AliLoadCsv := False;
  Key := ''; Sec := ''; Err := '';
  Name := Trim(Name);
  If Name = '' Then
  Begin
    Err := 'Indiquez le fichier des cl'#130's AccessKey (.csv).';
    Exit;
  End;
  If Not ReadFileBuf(Name, B, 65536) Then
  Begin
    Err := 'Fichier introuvable : ' + Name;
    Exit;
  End;
  CKey := -1; CSec := -1; Hdr := False;
  P := 0;
  If (B.Len >= 3) And (B.P^[0] = $EF) And (B.P^[1] = $BB) And (B.P^[2] = $BF) Then P := 3;
  While (P < B.Len) And (Key = '') Do
  Begin
    L := '';
    While (P < B.Len) And (B.P^[P] <> 10) Do
    Begin
      If (B.P^[P] <> 13) And (Length(L) < 255) Then L := L + Chr(B.P^[P]);
      Inc(P);
    End;
    Inc(P);
    If Trim(L) = '' Then Continue;
    N := CsvCount(L);
    If Not Hdr Then
      For I := 0 To N - 1 Do
      Begin
        F := LoStr(CsvField(L, I));
        G := '';
        For K := 1 To Length(F) Do If F[K] <> ' ' Then G := G + F[K];
        If (G = 'accesskeyid') Or (G = 'accesskey_id') Then CKey := I;
        If (G = 'accesskeysecret') Or (G = 'accesskey_secret') Then CSec := I;
      End;
    If (CKey >= 0) And (CSec >= 0) And Not Hdr Then
    Begin
      Hdr := True;
      Continue;
    End;
    If Hdr Then
    Begin
      If AliKeyLike(CsvField(L, CKey)) Then
      Begin
        Key := CsvField(L, CKey); Sec := CsvField(L, CSec);
      End;
    End
    Else
      For K := 0 To N - 2 Do
        If (Key = '') And AliKeyLike(CsvField(L, K)) Then
        Begin
          Key := CsvField(L, K); Sec := CsvField(L, K + 1);
        End;
  End;
  BufFree(B);
  L := ''; F := ''; G := '';
  If Key = '' Then
  Begin
    Err := 'Aucune AccessKey d''Alibaba Cloud (LTAI...) dans ' + Name + ' : choisissez le fichier .csv ' +
           't'#130'l'#130'charg'#130' de la console RAM (AccessKey ID,AccessKey Secret).';
    Exit;
  End;
  If Length(Sec) < 16 Then
  Begin
    Err := 'AccessKey Secret absent ou trop court dans ' + Name + '.';
    Key := ''; Sec := '';
    Exit;
  End;
  AliLoadCsv := True;
End;

{ Tester la connexion : cle (STS), region (ECS DescribeRegions), seau
  (OSS) et role de service (RAM) ; rend un texte court }
Function AliTest : String;
Var Info, R : String;
Begin
  AliDenied := False; AliMissing := ''; AliDenyMsg := '';
  If (AliKeyId = '') Or (AliSecret = '') Then
  Begin
    AliTest := 'AccessKey ID et AccessKey Secret n'#130'cessaires.';
    Exit;
  End;
  If Not AliWhoAmI Then
  Begin
    AliTest := #144'chec : ' + AliErr;
    Exit;
  End;
  JobLog('Alibaba Cloud : compte ' + AliAccount + ' (' + AliArn + ').');
  AliP('AcceptLanguage', 'en-US');
  If Not AliRpc(AliEcsHost, 'DescribeRegions', '2014-05-26') Then
  Begin
    AliDeniedHint('ecs:DescribeRegions');
    AliTest := 'Cl'#130' valide (compte ' + AliAccount + '), mais ECS : ' + AliErr;
    Exit;
  End;
  If (BufFind(HResp, '"RegionId":"' + AliRegion + '"', 0) < 0) And (BufFind(HResp, '"RegionId": "' + AliRegion + '"', 0) < 0) Then
  Begin
    AliTest := 'Cl'#130' valide (compte ' + AliAccount + '), mais r'#130'gion inconnue d''ECS : ' + AliRegion + '.';
    Exit;
  End;
  If Not AliBucketReady(False, Info) Then
  Begin
    AliDeniedHint('oss:GetBucketInfo');
    AliTest := 'Cl'#130' valide (compte ' + AliAccount + '), mais ' + AliErr;
    Exit;
  End;
  If AliRoleReady(False) Then R := AliRoleTxt
  Else If AliRole Then R := 'r'#147'le de service '#133' cr'#130'er'
  Else R := AliRoleTxt;
  JobLog('Alibaba Cloud : ' + Info + ' ; ' + R + '.');
  AliTest := 'Connexion r'#130'ussie (compte ' + AliAccount + ') : ' + Info + ' ; ' + R + '.';
End;
{ ==================================================================== }
{ Travail de migration : reglages, fabrication, televersement, ligne de  }
{ commande, verification des algorithmes                                 }
{ ==================================================================== }

{ taille conseillee (Mo) selon le contenu }
Function SuggestMb(Content : LongInt) : LongInt;
Var Model : String; N, K : LongInt; P : PBytes;
Begin
  If Content = CtAll Then
  Begin
    N := 0;
    If PDiskCount > 0 Then N := PDiskInfo(0, Model);
    { fin de la derniere partition, arrondie au Mo }
    GetMem(P, 512);
    If (N > 0) And PDiskRead(0, 0, 1, P) Then
    Begin
      K := FirstLba;
      For N := 0 To 3 Do
        If P^[446 + N * 16 + 4] <> 0 Then K := MaxI(K, G32(P, 446 + N * 16 + 8) + G32(P, 446 + N * 16 + 12));
      N := K;
    End;
    FreeMem(P, 512);
    If N > 0 Then SuggestMb := (N + 2047) Div 2048 Else SuggestMb := 1024;
  End
  Else If Content = CtWeb Then SuggestMb := 512
  Else SuggestMb := 1024;
End;

{ nom par defaut de l'image : os2-0-AAAAMMJJ-HHMM }
Function DefaultName : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S, Wd);
  DefaultName := 'os2-0-' + IStr(Y) + Pad2(Mo) + Pad2(D) + '-' + Pad2(H) + Pad2(Mi);
End;

{ --- fichier d'image --- }

{ --- cle USB : disque que le BIOS presente comme disque dur (INT 13h) --- }

{ le disque D porte-t-il C: (OS/2-0 a demarre de ce disque) ? }
Function DiskHasC(D : LongInt) : Boolean;
Var B : Array[0..511] Of Byte; K, E, St : LongInt;
Begin
  DiskHasC := False;
  If Not PDiskRead(D, 0, 1, PBytes(@B)) Then Exit;
  If (B[510] <> $55) Or (B[511] <> $AA) Then Exit;
  For K := 0 To 3 Do
  Begin
    E := 446 + K * 16;
    St := B[E + 8] Or (B[E + 9] Shl 8) Or (B[E + 10] Shl 16) Or (B[E + 11] Shl 24);
    If (B[E + 4] <> 0) And (St > 0) And (PPartLetter(D, St) = 2) Then DiskHasC := True;
  End;
End;

{ disque du BIOS (cle USB) qui peut recevoir OS/2-0 : pas celui de C: }
Function UsbOk(D : LongInt) : Boolean;
Var M : String;
Begin
  UsbOk := False;
  If (D < 0) Or (D >= PDiskCount) Then Exit;
  If PDiskBase(D) < BiosDiskTag Then Exit;
  If PDiskInfo(D, M) < 2048 Then Exit;
  UsbOk := Not DiskHasC(D);
End;

Function UsbName(D : LongInt) : String;
Var M : String; N : LongInt;
Begin
  N := PDiskInfo(D, M);
  UsbName := M + ', ' + SizeStr(N Div 2048);
End;

{ premiere cle utilisable, -1 s'il n'y en a pas }
Function UsbFirst : LongInt;
Var D : LongInt;
Begin
  UsbFirst := -1;
  For D := PDiskCount - 1 DownTo 0 Do
    If UsbOk(D) Then UsbFirst := D;
End;

{ OS/2-0 sur une cle USB : le disque (construit ou copie) est ecrit
  directement sur la cle (secteurs de 1 Mo non vides ; le secteur 0, table
  des partitions et amorce, en dernier, puis relu) }
Function RunUsbJob : Boolean;
Var Idx, NChunk, Lba, N, Used, T, Sec, K : LongInt; Data : Boolean; M : String;
    S0, Chk : Array[0..511] Of Byte;
Begin
  RunUsbJob := False;
  If Not UsbOk(JUsb) Then
  Begin
    JobLog('Erreur : aucune cl'#130' USB utilisable (elle doit '#136'tre branch'#130'e avant le d'#130'marrage, pour que le ' +
           'BIOS la voie comme un disque).');
    Exit;
  End;
  Sec := PDiskInfo(JUsb, M);
  JobLog('Cl'#130' USB : ' + UsbName(JUsb) + ' (INT 13h du BIOS).');
  ProgSet(0, 1, 'Pr'#130'paration de la source');
  MkCloud := (JDest = DsAws) Or (JDest = DsOci) Or (JDest = DsAli) Or (JForCloud <> 0); MkAws := (JDest = DsAws) Or (JForCloud = 1);
  MkAli := (JDest = DsAli) Or (JForCloud = 3);
  CopyCloudCheck;
  If Not SrcPrepare(JContent, JSizeMb) Then
  Begin
    JobLog('Erreur : ' + SrcErr + '.');
    Exit;
  End;
  If SrcMode = 1 Then
    JobLog('Disque construit : ' + IStr(NCount - 1) + ' fichiers et dossiers (' + IStr(SrcUsedMb) +
           ' Mo), volume HPFS de ' + IStr(HTot Div 2048) + ' Mo.')
  Else JobLog('Disque d''OS/2-0 : ' + IStr(SrcDiskSec Div 2048) + ' Mo, copi'#130' secteur par secteur.');
  If SrcTotSec > Sec Then
  Begin
    JobLog('Erreur : la cl'#130' (' + SizeStr(Sec Div 2048) + ') est plus petite que le disque '#133' cr'#130'er (' +
           SizeStr(SrcTotSec Div 2048) + ') : r'#130'duisez la taille ('#130'tape 2).');
    SrcDone;
    Exit;
  End;
  If JBuf = Nil Then GetMem(JBuf, ChunkBytes);
  NChunk := (SrcTotSec + ChunkSec - 1) Div ChunkSec;
  Used := 0;
  T := PTicks;
  For Idx := 0 To NChunk - 1 Do
  Begin
    If JobCancel Then
    Begin
      JobLog('Annul'#130' par l''utilisateur : la cl'#130' n''est pas amor'#135'able (secteur 0 effac'#130').');
      SrcDone;
      Exit;
    End;
    Lba := Idx * ChunkSec;
    N := MinI(ChunkSec, SrcTotSec - Lba);
    If Not SrcRead(Lba, N, JBuf, Data) Then
    Begin
      JobLog('Erreur de lecture au secteur ' + IStr(Lba) + ' : ' + SrcErr + '.');
      SrcDone;
      Exit;
    End;
    { secteur 0 mis de cote (ecrit a la fin) et efface d'abord : une cle
      interrompue ne demarre pas a moitie ecrite }
    If Idx = 0 Then
    Begin
      If Data Then Move(JBuf^[0], S0[0], 512) Else FillChar(S0, 512, 0);
      If Not Data Then FillChar(JBuf^[0], N * 512, 0);
      FillChar(JBuf^[0], 512, 0);
      Data := True;
    End;
    If Data And ((Idx = 0) Or Not IsZero(JBuf, N * 512)) Then
    Begin
      If Not PDiskWrite(JUsb, Lba, N, JBuf) Then
      Begin
        JobLog('Erreur d'''#130'criture sur la cl'#130' au secteur ' + IStr(Lba) + ' (cl'#130' retir'#130'e ou prot'#130'g'#130'e ?).');
        SrcDone;
        Exit;
      End;
      Inc(Used);
    End;
    ProgSet(Idx + 1, NChunk + 1, #144'criture sur la cl'#130' USB : ' + IStr(Idx + 1) + ' / ' + IStr(NChunk) + ' Mo');
  End;
  SrcDone;
  If Not PDiskWrite(JUsb, 0, 1, PBytes(@S0)) Then
  Begin
    JobLog('Erreur d'''#130'criture du secteur 0 de la cl'#130'.');
    Exit;
  End;
  FillChar(Chk, 512, 0);
  If Not PDiskRead(JUsb, 0, 1, PBytes(@Chk)) Then
  Begin
    JobLog('Erreur : relecture du secteur 0 de la cl'#130' impossible.');
    Exit;
  End;
  For K := 0 To 511 Do
    If Chk[K] <> S0[K] Then
    Begin
      JobLog('Erreur : le secteur 0 relu de la cl'#130' diff'#138're de celui qui a '#130't'#130' '#130'crit.');
      Exit;
    End;
  ProgSet(NChunk + 1, NChunk + 1, 'Cl'#130' USB pr'#136'te');
  JobLog('Cl'#130' USB pr'#136'te : ' + IStr(Used) + ' Mo '#130'crits sur ' + IStr(NChunk) + ' Mo (' +
         IStr((PTicks - T) Div 1000) + ' s), secteur 0 relu et v'#130'rifi'#130'.');
  JobLog('Pour d'#130'marrer OS/2-0 : cl'#130' branch'#130'e, choisir la cl'#130' dans le menu d''amor'#135'age du BIOS (F12, F11, ' +
         #144'chap...), en mode Legacy ou CSM (pas UEFI seul).');
  JResult := 'cl'#130' USB (' + M + ')';
  RunUsbJob := True;
End;

Function RunFileJob : Boolean;
Var Idx, NChunk, Lba, N, Used, T : LongInt; Data, Empty : Boolean;
Begin
  RunFileJob := False;
  ProgSet(0, 1, 'Pr'#130'paration de la source');
  MkCloud := (JDest = DsAws) Or (JDest = DsOci) Or (JDest = DsAli) Or (JForCloud <> 0); MkAws := (JDest = DsAws) Or (JForCloud = 1);
  MkAli := (JDest = DsAli) Or (JForCloud = 3);
  CopyCloudCheck;
  If Not SrcPrepare(JContent, JSizeMb) Then
  Begin
    JobLog('Erreur : ' + SrcErr + '.');
    Exit;
  End;
  If SrcMode = 1 Then
    JobLog('Disque construit : ' + IStr(NCount - 1) + ' fichiers et dossiers (' + IStr(SrcUsedMb) +
           ' Mo), volume HPFS de ' + IStr(HTot Div 2048) + ' Mo.')
  Else JobLog('Disque d''OS/2-0 : ' + IStr(SrcDiskSec Div 2048) + ' Mo, copi'#130' secteur par secteur.');
  If Not WrBegin(JFormat, JFile) Then
  Begin
    JobLog('Erreur : ' + WrErr + '.');
    SrcDone;
    Exit;
  End;
  JobLog('Image ' + FmName[JFormat] + ' : ' + JFile);
  If JBuf = Nil Then GetMem(JBuf, ChunkBytes);
  NChunk := (SrcTotSec + ChunkSec - 1) Div ChunkSec;
  Used := 0;
  T := PTicks;
  For Idx := 0 To NChunk - 1 Do
  Begin
    If JobCancel Then
    Begin
      JobLog('Annul'#130' par l''utilisateur.');
      WrAbort;
      Dummy := Ord(PDelete(JFile));
      SrcDone;
      Exit;
    End;
    Lba := Idx * ChunkSec;
    N := MinI(ChunkSec, SrcTotSec - Lba);
    If Not SrcRead(Lba, N, JBuf, Data) Then
    Begin
      JobLog('Erreur de lecture au secteur ' + IStr(Lba) + ' : ' + SrcErr + '.');
      WrAbort;
      SrcDone;
      Exit;
    End;
    Empty := (Not Data) Or IsZero(JBuf, N * 512);
    If Not Empty Then Inc(Used);
    If Not WrChunk(Idx, JBuf, N, Empty) Then
    Begin
      JobLog('Erreur : ' + WrErr + '.');
      WrAbort;
      SrcDone;
      Exit;
    End;
    ProgSet(Idx + 1, NChunk, 'Fabrication de l''image : ' + IStr(Idx + 1) + ' / ' + IStr(NChunk) + ' Mo');
  End;
  If Not WrEnd Then
  Begin
    JobLog('Erreur : ' + WrErr + '.');
    WrAbort;
    SrcDone;
    Exit;
  End;
  SrcDone;
  JobLog('Image termin'#130'e : ' + IStr(Used) + ' Mo de donn'#130'es sur ' + IStr(NChunk) + ' Mo (' +
         IStr((PTicks - T) Div 1000) + ' s).');
  JResult := JFile;
  RunFileJob := True;
End;


{ --- Virtualisation (APPS/VIRTUAL.PAS) : machine pour l'image creee --- }

{ dossier des machines de Virtualisation : C:\VMS, ou D:\VMS si C: est en
  lecture seule (OS/2-0 amorce depuis son CD-ROM), comme VIRTUAL.EXE }
Function VirtDir : String;
Var K, H : LongInt; D : String;
Begin
  VirtDir := 'C:\VMS\';
  For K := 0 To 1 Do
  Begin
    D := Chr(Ord('C') + K) + ':\VMS';
    PMkDir(D);
    If PCreate(D + '\VMS.TMP', H) Then
    Begin
      PClose(H);
      Dummy := Ord(PDelete(D + '\VMS.TMP'));
      VirtDir := D + '\';
      Exit;
    End;
  End;
End;

{ formats que Virtualisation sait lire (disque brut, VHD fixe ou
  dynamique, VDI) }
Function VirtFormatOk(Fmt : LongInt) : Boolean;
Begin
  VirtFormatOk := (Fmt = FmRaw) Or (Fmt = FmVhdFixed) Or (Fmt = FmVhdDyn) Or (Fmt = FmVdi);
End;

Function FileDir(Const P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> '/') Do Dec(K);
  FileDir := Copy(P, 1, K);
End;

Function FileBase(Const P : String) : String;
Var K, E : LongInt; S : String;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> '/') Do Dec(K);
  S := Copy(P, K + 1, 255);
  E := Length(S);
  While (E > 0) And (S[E] <> '.') Do Dec(E);
  If E > 0 Then S := Copy(S, 1, E - 1);
  FileBase := S;
End;

{ uuid entre accolades, en minuscules (forme de VirtualBox) }
Function VbUuid : String;
Begin
  VbUuid := '{' + NewUuid + '}';
End;

{ attribut XML : sans guillemets ni < > & }
Function XmlSafe(Const S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If Not (S[K] In ['"', '<', '>', '&']) Then R := R + S[K];
  XmlSafe := R;
End;

{ ecrit le .vbox (format de VirtualBox, comme VmSave de VIRTUAL.PAS) a
  cote de l'image et l'inscrit dans OS2.INI (PM_Virtualisation) }
Var
  VbBuf : TBuf;

Procedure VbW(Const S : String);
Begin
  BufAdd(VbBuf, S);
  BufAdd(VbBuf, #13#10);
End;

Function VirtRegister : Boolean;
Var H, K, N : LongInt; Vb, Fmt, Mu, Du, Nm, Loc : String;
  {$IFDEF OS2PC}
  Q : Array[0..299] Of Byte; Cur : String; Found : Boolean;
  {$ENDIF}
Begin
  VirtRegister := False;
  Vb := FileDir(JFile) + FileBase(JFile) + '.VBOX';
  Case JFormat Of
    FmVhdFixed, FmVhdDyn : Fmt := 'VHD';
    FmVdi : Fmt := 'VDI';
  Else
    Fmt := 'RAW';
  End;
  Nm := XmlSafe(VirtName);
  If Nm = '' Then Nm := FileBase(JFile);
  If VirtMem < 16 Then VirtMem := 64;
  If VirtMem > 128 Then VirtMem := 128;
  Mu := VbUuid; Du := VbUuid;
  Loc := Copy(JFile, Length(FileDir(JFile)) + 1, 255);
  BufInit(VbBuf);
  VbW('<?xml version="1.0"?>');
  VbW('<!-- Virtualisation d''OS/2-0 (format de VirtualBox) : machine creee par l''Outil de migration -->');
  VbW('<VirtualBox xmlns="http://www.virtualbox.org/" version="1.16-windows">');
  VbW('  <Machine uuid="' + Mu + '" name="' + Nm + '" OSType="OS2Warp3" snapshotFolder="Snapshots">');
  VbW('    <MediaRegistry>');
  VbW('      <HardDisks>');
  VbW('        <HardDisk uuid="' + Du + '" location="' + XmlSafe(Loc) + '" format="' + Fmt + '" type="Normal"/>');
  VbW('      </HardDisks>');
  VbW('    </MediaRegistry>');
  VbW('    <Description distribution="OS2-Zero"/>');
  VbW('    <Hardware>');
  VbW('      <CPU>');
  VbW('        <HardwareVirtExLargePages enabled="false"/>');
  VbW('      </CPU>');
  VbW('      <Memory RAMSize="' + IStr(VirtMem) + '"/>');
  VbW('      <Boot>');
  VbW('        <Order position="1" device="HardDisk"/>');
  VbW('        <Order position="2" device="Floppy"/>');
  VbW('      </Boot>');
  VbW('      <Display VRAMSize="8"/>');
  VbW('    </Hardware>');
  VbW('    <StorageControllers>');
  VbW('      <StorageController name="IDE" type="PIIX4" PortCount="2" useHostIOCache="true" Bootable="true">');
  VbW('        <AttachedDevice type="HardDisk" hotpluggable="false" port="0" device="0">');
  VbW('          <Image uuid="' + Du + '"/>');
  VbW('        </AttachedDevice>');
  VbW('      </StorageController>');
  VbW('      <StorageController name="Floppy" type="I82078" PortCount="1" useHostIOCache="true" Bootable="true">');
  VbW('        <AttachedDevice type="Floppy" hotpluggable="false" port="0" device="0">');
  VbW('        </AttachedDevice>');
  VbW('      </StorageController>');
  VbW('    </StorageControllers>');
  VbW('  </Machine>');
  VbW('</VirtualBox>');
  Dummy := Ord(PDelete(Vb));
  If Not PCreate(Vb, H) Then
  Begin
    BufFree(VbBuf);
    JobLog('Erreur : impossible d'''#130'crire ' + Vb + '.');
    Exit;
  End;
  N := PWrite(H, VbBuf.P, VbBuf.Len);
  PClose(H);
  K := VbBuf.Len;
  BufFree(VbBuf);
  If N <> K Then
  Begin
    JobLog('Erreur : '#130'criture de ' + Vb + ' incompl'#138'te.');
    Exit;
  End;
  VirtVbox := Vb;
  JobLog('Machine virtuelle : ' + Nm + ' (' + IStr(VirtMem) + ' Mo, OS2-Zero) : ' + Vb);
  {$IFDEF OS2PC}
  { registre de Virtualisation : Machines=n, Machine0..n-1=chemin du .vbox }
  FillChar(Q, SizeOf(Q), 0);
  Dummy := PrfQueryProfileString(-1, Z('PM_Virtualisation'), Z2('Machines'), 0, LongInt(@Q), 290);
  N := SVal(GetZ(LongInt(@Q)), 0);
  If N < 0 Then N := 0;
  Found := False;
  For K := 0 To N - 1 Do
  Begin
    FillChar(Q, SizeOf(Q), 0);
    Dummy := PrfQueryProfileString(-1, Z('PM_Virtualisation'), Z2('Machine' + IStr(K)), 0, LongInt(@Q), 290);
    Cur := GetZ(LongInt(@Q));
    If UpStr(Cur) = UpStr(Vb) Then Found := True;
  End;
  If Not Found Then
  Begin
    PutZ(LongInt(@Q), Vb);
    Dummy := PrfWriteProfileString(-1, Z('PM_Virtualisation'), Z2('Machine' + IStr(N)), LongInt(@Q));
    PutZ(LongInt(@Q), IStr(N + 1));
    Dummy := PrfWriteProfileString(-1, Z('PM_Virtualisation'), Z2('Machines'), LongInt(@Q));
  End;
  JobLog('Ajout'#130'e '#133' Virtualisation (Syst'#138'me OS/2 -> Virtualisation).');
  {$ENDIF}
  VirtRegister := True;
End;

{ --- verification avant le travail --- }

Function JobCheck(Var Why : String) : Boolean;
Var Free : LongInt;
Begin
  JobCheck := False;
  Why := '';
  If (JSizeMb < 64) Or (JSizeMb > MaxSizeMb) Then
  Begin
    Why := 'taille du disque : de 64 Mo '#133' 64 Go';
    Exit;
  End;
  If (JDest = DsVirt) And (JFile = '') Then JFile := VirtDir + 'OS2-0' + FmExt[JFormat];
  If (JDest = DsFile) Or (JDest = DsVirt) Then
  Begin
    If (JDest = DsVirt) And Not VirtFormatOk(JFormat) Then
    Begin
      Why := 'Virtualisation lit les images RAW, VHD et VDI (pas VMDK ni QCOW2)';
      Exit;
    End;
    If JFile = '' Then
    Begin
      Why := 'nom du fichier d''image manquant';
      Exit;
    End;
    If ((JFormat = FmRaw) Or (JFormat = FmVhdFixed)) And (JSizeMb > 2047) Then
    Begin
      Why := 'une image brute ou VHD fixe d'#130'passe 2 Go : choisissez un format dynamique';
      Exit;
    End;
    Free := PFreeMb(JFile);
    If (Free >= 0) And (((JFormat = FmRaw) Or (JFormat = FmVhdFixed)) And (Free < JSizeMb + 1)) Then
    Begin
      Why := 'espace libre insuffisant sur ' + Copy(JFile, 1, 2) + ' (' + IStr(Free) + ' Mo)';
      Exit;
    End;
  End
  Else If JDest = DsUsb Then
  Begin
    If Not UsbOk(JUsb) Then JUsb := UsbFirst;
    If JUsb < 0 Then
    Begin
      Why := 'aucune cl'#130' USB vue par le BIOS : branchez-la, puis red'#130'marrez OS/2-0 (le BIOS ne voit que ' +
             'les cl'#130's pr'#130'sentes au d'#130'marrage)';
      Exit;
    End;
    If PDiskInfo(JUsb, Why) Div 2048 < JSizeMb Then
    Begin
      Why := 'la cl'#130' fait ' + SizeStr(PDiskInfo(JUsb, Why) Div 2048) + ', moins que la taille choisie (' +
             SizeStr(JSizeMb) + ') : r'#130'duisez la taille ('#130'tape 2)';
      Exit;
    End;
    Why := '';
    If OptCli And Not OptYes Then
    Begin
      Why := 'tout le contenu de la cl'#130' (' + UsbName(JUsb) + ') sera effac'#130' : ajoutez /YES pour confirmer';
      Exit;
    End;
  End
  Else If JDest = DsAli Then
  Begin
    If (AliKeyId = '') Or (AliSecret = '') Then
    Begin
      Why := 'AccessKey ID et AccessKey Secret d''Alibaba Cloud n'#130'cessaires (fichier .csv de la console RAM, ' +
             'ou variables ALIBABA_CLOUD_ACCESS_KEY_ID et ALIBABA_CLOUD_ACCESS_KEY_SECRET)';
      Exit;
    End;
    If Not AliRegionOk(AliRegion) Then
    Begin
      Why := 'r'#130'gion Alibaba Cloud manquante ou invalide (ex. us-east-1, eu-central-1, ap-southeast-1)';
      Exit;
    End;
    If Not AliBucketOk(AliBucket) Then
    Begin
      Why := 'nom du seau OSS invalide : 3 '#133' 63 caract'#138'res, minuscules, chiffres et tirets';
      Exit;
    End;
    If (AliArch <> 'x86_64') And (AliArch <> 'i386') Then AliArch := 'x86_64';
  End
  Else If JDest = DsAws Then
  Begin
    If (AwsKey = '') Or (AwsSecret = '') Then
    Begin
      Why := 'cl'#130' d''acc'#138's et cl'#130' secr'#138'te AWS n'#130'cessaires';
      Exit;
    End;
    If AwsRegion = '' Then
    Begin
      Why := 'r'#130'gion AWS manquante';
      Exit;
    End;
  End
  Else
  Begin
    If (OciRegion = '') Or (OciBucket = '') Then
    Begin
      Why := 'r'#130'gion et seau OCI n'#130'cessaires';
      Exit;
    End;
    If (OciMode = 0) And ((OciTenancy = '') Or (OciUser = '') Or (OciKeyFile = '')) Then
    Begin
      Why := 'locataire, utilisateur et fichier de cl'#130' priv'#130'e OCI n'#130'cessaires';
      Exit;
    End;
    If (OciMode = 1) And ((OciUserName = '') Or (OciToken = '') Or (OciNs = '')) Then
    Begin
      Why := 'espace de noms, utilisateur et jeton d''authentification OCI n'#130'cessaires';
      Exit;
    End;
  End;
  If ((JDest = DsAws) Or (JDest = DsOci) Or (JDest = DsAli)) And (JName = '') Then JName := DefaultName;
  { nom d'une image ECS : 2 a 128 caracteres, commence par une lettre ; lettres, chiffres, . _ - : ;
    jamais aliyun ni acs: au debut }
  If JDest = DsAli Then
  Begin
    For Free := 1 To Length(JName) Do
      If Not (JName[Free] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-', ':']) Then JName[Free] := '-';
    If (JName = '') Or Not (JName[1] In ['A'..'Z', 'a'..'z']) Then JName := 'os2-' + JName;
    If (LoStr(Copy(JName, 1, 6)) = 'aliyun') Or (LoStr(Copy(JName, 1, 4)) = 'acs:') Then JName := 'os2-' + JName;
    While Length(JName) < 2 Do JName := JName + '-';
    If Length(JName) > 128 Then JName := Copy(JName, 1, 128);
  End;
  { nom d'une AMI : lettres, chiffres, espace et ( ) [ ] . / - _ ' @ (3 a 128 caracteres) }
  If JDest = DsAws Then
  Begin
    For Free := 1 To Length(JName) Do
      If Not (JName[Free] In ['A'..'Z', 'a'..'z', '0'..'9', ' ', '(', ')', '[', ']', '.', '/', '-', '_', '''', '@']) Then
        JName[Free] := '-';
    While Length(JName) < 3 Do JName := JName + '-';
  End;
  JobCheck := True;
End;

{ le travail complet (dans la tache de la fenetre ou sur la ligne de
  commande) }
Procedure RunJob;
Var Why : String; T : LongInt;
Begin
  JRunning := True; JDone := False; JOk := False; JResult := '';
  JobCancel := False;
  T := PTicks;
  JobLog('=== Migration : ' + DsName[JDest] + ' ; ' + CtName[JContent] + ' ; disque de ' + SizeStr(JSizeMb));
  If Not JobCheck(Why) Then JobLog('Erreur : ' + Why + '.')
  Else
    Case JDest Of
      DsFile : JOk := RunFileJob;
      DsAws : JOk := RunAwsJob;
      DsOci : JOk := RunOciJob;
      DsVirt :
        Begin
          JOk := RunFileJob;
          If JOk Then JOk := VirtRegister;
        End;
      DsUsb : JOk := RunUsbJob;
      DsAli : JOk := RunAliJob;
    End;
  HttpClose;
  If JOk Then JobLog('=== Termin'#130' (' + IStr((PTicks - T) Div 1000) + ' s) : ' + JResult)
  Else JobLog('=== '#144'chec de la migration.');
  JRunning := False; JDone := True;
End;

{ Tester la connexion (etape 4) : rend un texte }
Function TestCloud : String;
Var A, B : String;
Begin
  AwsMissing := ''; AwsDenyMsg := ''; AwsExplicit := False;
  If JDest = DsAli Then TestCloud := AliTest
  Else If JDest = DsAws Then
  Begin
    If (AwsKey = '') Or (AwsSecret = '') Then TestCloud := 'Cl'#130' d''acc'#138's et cl'#130' secr'#138'te n'#130'cessaires.'
    Else If Not AwsWhoAmI(A, B) Then TestCloud := #144'chec : ' + AwsErr
    Else If Not AwsCheckRights(B) Then
      TestCloud := 'Connexion r'#130'ussie : compte ' + A + ' (' + B + '). Droits EBS et EC2 non v'#130'rifiables ' +
                   'd''avance (' + AwsErr + ').'
    Else If AwsExplicit Then
      TestCloud := 'Cl'#130' valide (compte ' + A + '), mais refus EXPLICITE (Deny, limite, SCP) : ' + AwsMissing + '.'
    Else If AwsMissing <> '' Then
      TestCloud := 'Cl'#130' valide (compte ' + A + '), mais droits IAM manquants : ' + AwsMissing + '.'
    Else TestCloud := 'Connexion r'#130'ussie : compte ' + A + ' ; droits EBS et EC2 accord'#130's.';
  End
  Else If OciMode = 0 Then
  Begin
    If OciCheck(A) Then TestCloud := 'Connexion r'#130'ussie : ' + A + '.'
    Else TestCloud := #144'chec : ' + OciErr;
  End
  Else
  Begin
    If SwiftAuth Then TestCloud := 'Connexion r'#130'ussie (API Swift, ' + OciUserName + ').'
    Else TestCloud := #144'chec : ' + OciErr;
  End;
  HttpClose;
End;

{ --- reglages (MIGTOOLS.INI : jamais de cle secrete ni de jeton) --- }

Function IniLine(Var B : TBuf; Key : String) : String;
Var K, J : LongInt; L : String;
Begin
  IniLine := '';
  K := 0;
  While K < B.Len Do
  Begin
    J := K;
    While (J < B.Len) And (B.P^[J] <> 10) Do Inc(J);
    L := Trim(BufStr(B, K, J - K));
    If UpStr(Copy(L, 1, Length(Key) + 1)) = UpStr(Key) + '=' Then
    Begin
      IniLine := Trim(Copy(L, Length(Key) + 2, 255));
      Exit;
    End;
    K := J + 1;
  End;
End;

Procedure CfgLoad;
Var B : TBuf; S : String;
Begin
  JDest := DsFile; JContent := CtSystem; JFormat := FmVdi; JSizeMb := 0;
  JUsb := -1;
  VirtName := 'OS2-0 (migration)'; VirtMem := 64; VirtOpen := True;
  AwsRegion := 'us-east-1'; OciRegion := 'ca-toronto-1'; AwsVolType := 'gp3';
  RdpUser := 'Administrateur'; RdpPort := RdpDefPort; RdpOn := False; RdpTouched := False; RdpHashOk := False;
  SshUser := 'admin'; SshPort := SshDefPort; SshOn := False; SshTouched := False; SshHashOk := False;
  AliRegion := 'us-east-1'; AliArch := 'x86_64'; AliRole := True; AliDiskCat := 'cloud_essd';
  If Not ReadFileBuf(DataDir + '\MIGTOOLS.INI', B, 65536) Then Exit;
  JDest := SVal(IniLine(B, 'Destination'), DsFile);
  JContent := SVal(IniLine(B, 'Content'), CtSystem);
  JFormat := SVal(IniLine(B, 'Format'), FmVdi);
  JSizeMb := SVal(IniLine(B, 'SizeMb'), 0);
  JFile := IniLine(B, 'File');
  S := IniLine(B, 'AwsRegion'); If S <> '' Then AwsRegion := S;
  AwsKey := IniLine(B, 'AwsAccessKeyId');
  S := IniLine(B, 'AwsVolumeType'); If S <> '' Then AwsVolType := S;
  S := IniLine(B, 'OciRegion'); If S <> '' Then OciRegion := S;
  OciMode := SVal(IniLine(B, 'OciAuth'), 0);
  OciTenancy := IniLine(B, 'OciTenancy'); OciUser := IniLine(B, 'OciUser');
  OciFinger := IniLine(B, 'OciFingerprint'); OciKeyFile := IniLine(B, 'OciKeyFile');
  OciCompartment := IniLine(B, 'OciCompartment'); OciNs := IniLine(B, 'OciNamespace');
  OciBucket := IniLine(B, 'OciBucket'); OciUserName := IniLine(B, 'OciUserName');
  S := IniLine(B, 'AliRegion'); If S <> '' Then AliRegion := LoStr(S);
  AliKeyId := IniLine(B, 'AliAccessKeyId'); AliBucket := IniLine(B, 'AliBucket');
  AliKeysFile := IniLine(B, 'AliKeysFile');
  S := IniLine(B, 'AliArch'); If (S = 'i386') Or (S = 'x86_64') Then AliArch := S;
  AliRole := SVal(IniLine(B, 'AliCreateRole'), 1) <> 0;
  AliInstType := IniLine(B, 'AliInstanceType'); AliVSwitch := IniLine(B, 'AliVSwitch');
  AliSecGroup := IniLine(B, 'AliSecurityGroup');
  S := IniLine(B, 'AliDiskCategory'); If S <> '' Then AliDiskCat := S;
  S := IniLine(B, 'VirtName'); If S <> '' Then VirtName := Copy(S, 1, 60);
  VirtMem := SVal(IniLine(B, 'VirtMemMb'), 64);
  S := IniLine(B, 'RdpUser'); If RdpUserOk(S) Then RdpUser := S;
  RdpPort := SVal(IniLine(B, 'RdpPort'), RdpDefPort);
  If (RdpPort < 1) Or (RdpPort > 65535) Then RdpPort := RdpDefPort;
  S := IniLine(B, 'SshUser'); If SshUserOk(S) Then SshUser := S;
  SshPort := SVal(IniLine(B, 'SshPort'), SshDefPort);
  If (SshPort < 1) Or (SshPort > 65535) Then SshPort := SshDefPort;
  If (JDest < 0) Or (JDest > DsLast) Then JDest := DsFile;
  If (JContent < 0) Or (JContent > 2) Then JContent := CtSystem;
  If (JFormat < 0) Or (JFormat >= NFormats) Then JFormat := FmVdi;
  BufFree(B);
End;

Procedure CfgSave;
Var B : TBuf;
  Procedure W(K, V : String);
  Begin
    BufAdd(B, K + '=' + V + Crlf);
  End;
Begin
  BufInit(B);
  BufAdd(B, '; Outil de migration d''OS/2-0 : les cles secretes et les jetons ne sont jamais enregistres' + Crlf);
  W('Destination', IStr(JDest)); W('Content', IStr(JContent)); W('Format', IStr(JFormat));
  W('SizeMb', IStr(JSizeMb)); W('File', JFile);
  W('AwsRegion', AwsRegion); W('AwsAccessKeyId', AwsKey); W('AwsVolumeType', AwsVolType);
  W('OciRegion', OciRegion); W('OciAuth', IStr(OciMode)); W('OciTenancy', OciTenancy); W('OciUser', OciUser);
  W('OciFingerprint', OciFinger); W('OciKeyFile', OciKeyFile); W('OciCompartment', OciCompartment);
  W('OciNamespace', OciNs); W('OciBucket', OciBucket); W('OciUserName', OciUserName);
  { Alibaba Cloud : jamais l'AccessKey Secret ni le jeton STS ; seulement l'ID et le nom du fichier .csv }
  W('AliRegion', AliRegion); W('AliAccessKeyId', AliKeyId); W('AliKeysFile', AliKeysFile);
  W('AliBucket', AliBucket); W('AliArch', AliArch); W('AliCreateRole', IStr(Ord(AliRole)));
  W('AliInstanceType', AliInstType); W('AliVSwitch', AliVSwitch); W('AliSecurityGroup', AliSecGroup);
  W('AliDiskCategory', AliDiskCat);
  W('VirtName', VirtName); W('VirtMemMb', IStr(VirtMem));
  { Bureau a distance : nom et port seulement (ni mot de passe ni hachage) }
  W('RdpUser', RdpUser); W('RdpPort', IStr(RdpPort));
  { Serveur SSH : nom et port seulement (ni mot de passe ni hachage) }
  W('SshUser', SshUser); W('SshPort', IStr(SshPort));
  Dummy := Ord(WriteFileBuf(DataDir + '\MIGTOOLS.INI', B.P, B.Len));
  BufFree(B);
End;

{ dossier des reglages : C:\MIGTOOLS, sinon D:\MIGTOOLS (CD-ROM) }
Procedure DataInit;
Var S : String; H : LongInt;
Begin
  {$IFDEF OS2PC}
  SrcRoot := 'C:\';
  DataDir := 'C:\MIGTOOLS';
  PMkDir(DataDir);
  If Not PCreate(DataDir + '\ESSAI.TMP', H) Then
  Begin
    DataDir := 'D:\MIGTOOLS';
    PMkDir(DataDir);
  End
  Else
  Begin
    PClose(H);
    Dummy := Ord(PDelete(DataDir + '\ESSAI.TMP'));
  End;
  {$ELSE}
  SrcRoot := PEnv('MIG_ROOT');
  If (SrcRoot <> '') And (SrcRoot[Length(SrcRoot)] <> '/') Then SrcRoot := SrcRoot + '/';
  DataDir := 'migdata';
  PMkDir(DataDir);
  H := 0;
  {$ENDIF}
  S := PEnv('MIGTOOLS_DIR');
  If S <> '' Then DataDir := S;
  LogFile := DataDir + '\MIGTOOLS.LOG';
End;

{ --- verification des algorithmes (vecteurs publies) --- }

Function SelfTest : Boolean;
Var H : TB32; H64 : TB64; H16 : TB16; S, Got : String; K, Ok, N : LongInt; A : TAes; Key, Iv, P, C, Tg : TB32;
    B : TBuf; Q : PBytes;
  Procedure Chk(Nm, G, W : String);
  Begin
    Inc(N);
    If G = W Then
    Begin
      Inc(Ok);
      WriteLn('  OK     ', Nm);
    End
    Else WriteLn('  ECHEC  ', Nm, ' : ', G, ' (attendu ', W, ')');
  End;
  Function HexIn(X : String; Q : PBytes) : LongInt;
  Var I : LongInt;
  Begin
    For I := 0 To Length(X) Div 2 - 1 Do Q^[I] := SVal('$' + Copy(X, I * 2 + 1, 2), 0);
    HexIn := Length(X) Div 2;
  End;
Begin
  Ok := 0; N := 0;
  AesInitTables;
  S := 'abc';
  Sha256(@S[1], 3, H); Chk('SHA-256', HexLo(@H, 32), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  Sha5(@S[1], 3, 512, H64); Chk('SHA-512', Copy(HexLo(@H64, 64), 1, 32), 'ddaf35a193617abacc417349ae204131');
  Sha5(@S[1], 3, 384, H64); Chk('SHA-384', Copy(HexLo(@H64, 48), 1, 32), 'cb00753f45a35e8bb5a03d699ac65007');
  Md5(@S[1], 3, H16); Chk('MD5', HexLo(@H16, 16), '900150983cd24fb0d6963f7d28e17f72');
  Md4Of(@S[1], 3, H16); Chk('MD4', HexLo(@H16, 16), 'a448017aaf21d8525fc10ae87aa6729d');
  RdpNtHash('password', H16); Chk('Hachage NT (RDP)', HexLo(@H16, 16), '8846f7eaee8fb117ad06bdd830b7586c');
  { HMAC-SHA256 : RFC 4231, cas 2 }
  S := 'what do ya want for nothing?';
  Got := 'Jefe';
  Hmac(@Got[1], 4, @S[1], Length(S), H);
  Chk('HMAC-SHA256', HexLo(@H, 32), '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843');
  { AES-128-GCM : cas de test 2 (cle, IV et texte nuls) }
  For K := 0 To 31 Do
  Begin
    Key[K] := 0; Iv[K] := 0; P[K] := 0;
  End;
  GcmInit(A, @Key, @Iv);
  Dummy := Ord(GcmRun(A, Nil, 0, @P, 16, @C, @Tg, False));
  Chk('AES-128-GCM', HexLo(@C, 16) + HexLo(@Tg, 16), '0388dace60b6a392f328c2b971b2fe78ab6e47d42cec13bdf53a67b21257bddf');
  { X25519 : RFC 7748 }
  K := HexIn('a546e36bf0527c9d3b16154b82465edd62144c0ac1fc5a18506a2244ba449ac4', @Key);
  K := HexIn('e6db6867583030db3594c1a424b15f7c726624ec26b3353b10a903a6d0ab1c4c', @Iv);
  X25519(C, Key, Iv);
  Chk('X25519', HexLo(@C, 32), 'c3da55379de9c6908e94ea4df28d084f32eccf03491c71f754b4075577a28552');
  { P-256 (ECDH) : RFC 5903, 8.1 : cle publique de i, puis x de i * g^r }
  K := HexIn('c88f01f510d9ac3f70a292daa2316de544e9aab8afe84049c62a9c57862d1433', @Key);
  GetMem(Q, 65);
  EcPub(@Key, Q);
  Got := HexLo(Q, 65);
  K := HexIn('04d12dfb5289c8d4f81208b70270398c342296970a0bccb74c736fc7554494bf6356fbf3ca366cc23e8157854c13c58d6aac23f046ada30f8353e74f33039872ab', Q);
  If EcDh(@Key, Q, @C) Then Got := Got + HexLo(@C, 32) Else Got := Got + 'invalide';
  FreeMem(Q, 65);
  Chk('P-256 (ECDH)', Copy(Got, 1, 20) + Copy(Got, 131, 64), '04dad0b65394221cf9b0' +
      'd6840f6b42f6edafd13116e0e12565202fef8e9ece7dce03812464d04b9442de');
  { P-384 (ECDH) : RFC 5903, 8.2 : cle publique de i, puis x de i * g^r
    (2026 : ECDHE secp384r1 du client TLS) ; la courbe P-256 est remise
    ensuite (les essais suivants et les connexions la supposent) }
  GetMem(Q, 160);
  Ecc384Init;
  K := HexIn('099f3c7034d4a2c699884d73a375a67f7624ef7c6b3c0f160647b67414dce655e35b538041e649ee3faef896783ab194', Q);
  EcPub(Q, @Q^[48]);
  Chk('P-384 (cl'#130' publique)', HexLo(@Q^[48], 97), '04667842d7d180ac2cde6f74f37551f55755c7645c20ef73e31634fe72b4c55ee6de3a' +
      'c808acb4bdb4c88732aee95f41aa9482ed1fc0eeb9cafc4984625ccfc23f65032149e0e144ada024181535a0f38eeb9fcff3c2c947dae69b4c634573a81c');
  K := HexIn('04e558dbef53eecde3d3fccfc1aea08a89a987475d12fd950d83cfa41732bc509d0d1ac43a0336def96fda41d0774a3571dcfbec7a' +
             'acf3196472169e838430367f66eebe3c6e70c416dd5f0c68759dd1fff83fa40142209dff5eaad96db9e6386c', @Q^[48]);
  If EcDh(Q, @Q^[48], @Q^[112]) Then Got := HexLo(@Q^[112], 48) Else Got := 'invalide';
  Chk('P-384 (ECDH)', Got, '11187331c279962d93d604243fd592cb9d0a926f422e47187521287e7156c5c4d603135569b9e9d09cf5d4a270f59746');
  { point hors de la courbe refuse (y + 1) }
  Q^[48 + 96] := Q^[48 + 96] Xor 1;
  If EcDh(Q, @Q^[48], @Q^[112]) Then Got := 'accepte' Else Got := 'refuse';
  Chk('P-384 (point hors courbe)', Got, 'refuse');
  FreeMem(Q, 160);
  EccInit;
  { AWS Signature Version 4 : get-vanilla de la suite d'essais d'AWS }
  BufInit(B);
  BufAdd(B, 'GET'#10'/'#10#10'host:example.amazonaws.com'#10'x-amz-date:20150830T123600Z'#10#10'host;x-amz-date'#10 +
         'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
  Chk('AWS SigV4', AwsSig(B, '20150830T123600Z', 'us-east-1', 'service', 'wJalrXUtnFEMI/K7MDENG+bPxRfiCYEXAMPLEKEY'),
      '5fa00fa31553b73ebf1942676e86291e8372ff2a2260956d9b8aae1d763fbf31');
  BufFree(B);
  { Alibaba Cloud ACS3-HMAC-SHA256 : exemple de la documentation officielle (RunInstances, cn-shanghai) }
  BufInit(B);
  BufAdd(B, 'POST'#10'/'#10'ImageId=win2019_1809_x64_dtc_zh-cn_40G_alibase_20230811.vhd&RegionId=cn-shanghai'#10 +
         'host:ecs.cn-shanghai.aliyuncs.com'#10'x-acs-action:RunInstances'#10);
  BufAdd(B, 'x-acs-content-sha256:' + AliEmptySha + #10'x-acs-date:2023-10-26T10:22:32Z'#10 +
         'x-acs-signature-nonce:3156853299f313e23d1673dc12e1703d'#10'x-acs-version:2014-05-26'#10#10);
  BufAdd(B, 'host;x-acs-action;x-acs-content-sha256;x-acs-date;x-acs-signature-nonce;x-acs-version'#10 + AliEmptySha);
  Chk('Alibaba ACS3', AliSig3(B, 'YourAccessKeySecret'), '06563a9e1b43f5dfe96b81484da74bceab24a1d853912eee15083a6f0f3283c0');
  BufFree(B);
  { Alibaba Cloud OSS4-HMAC-SHA256 : valeur calculee par le kit officiel oss2 (UploadPart) }
  BufInit(B);
  BufAdd(B, 'PUT'#10'/examplebucket/os2-zero.qcow2'#10'partNumber=1&uploadId=0004B9894A22E5B1888A1E29F823ABCD'#10);
  BufAdd(B, 'content-md5:eB5eJF1ptWaXm4bijSPyxw=='#10'content-type:application/octet-stream'#10 +
         'x-oss-content-sha256:UNSIGNED-PAYLOAD'#10'x-oss-date:20250411T064124Z'#10#10#10'UNSIGNED-PAYLOAD');
  Chk('Alibaba OSS4', OssSig4(B, '20250411T064124Z', 'cn-hangzhou', 'TestSecretTestSecretTestSecre'),
      '1fd03bf1fc482831a786de96af7941399ae2e7613df966c650ef7de7bbda8a03');
  BufFree(B);
  { CRC-64 d'OSS (x-oss-hash-crc64ecma) : CRC-64/XZ de "123456789" }
  Crc64Init;
  S := '123456789';
  Chk('CRC-64 (OSS)', Crc64Str(@S[1], 9), '11051210869376104954');
  { RSA : signature de la racine Amazon Root CA 1 sur elle-meme (cle incluse) }
  Got := 'non';
  If RootModN[0] = 256 Then Got := 'oui';
  Chk('Racines incluses (' + IStr(NRoots) + ')', Got, 'oui');
  WriteLn('MIGTOOLS : ', Ok, '/', N, ' essais r'#130'ussis');
  SelfTest := Ok = N;
End;

{ --- ligne de commande --- }

Procedure Usage;
Begin
  WriteLn('MIGTOOLS ', AppVer, ' - Outil de migration d''OS/2-0');
  WriteLn;
  WriteLn('  MIGTOOLS                fenetre et assistant (Presentation Manager)');
  WriteLn('  MIGTOOLS /DEST:FILE /FILE:C:\OS2-0.VDI /FORMAT:VDI /SIZE:1G /CONTENT:SYSTEM');
  WriteLn('  MIGTOOLS /DEST:VIRT [/FILE:C:\VMS\OS2-0.VDI] [/VMNAME:nom] [/VMMEM:64]  (machine de Virtualisation)');
  WriteLn('  MIGTOOLS /DEST:USB [/DISK:n] /YES     OS/2-0 amorcable sur une cle USB (vue par le BIOS ; effacee)');
  WriteLn('  MIGTOOLS /DEST:AWS /REGION:ca-central-1 /KEY:AKIA... (cle secrete : SET AWS_SECRET_ACCESS_KEY)');
  WriteLn('  MIGTOOLS /DEST:AWS /REGION:ca-central-1 /AWSKEYS:C:\accessKeys.csv (fichier .csv de la console IAM)');
  WriteLn('  MIGTOOLS /DEST:OCI /REGION:ca-toronto-1 /TENANCY:ocid1... /USER:ocid1... /KEYFILE:C:\OCI.PEM');
  WriteLn('           /BUCKET:seau [/COMPARTMENT:ocid1...] [/NAMESPACE:ns]');
  WriteLn('  MIGTOOLS /DEST:OCI /OCIUSER:nom /NAMESPACE:ns /BUCKET:seau (jeton : SET OCI_AUTH_TOKEN)');
  WriteLn('  MIGTOOLS /DEST:ALIBABA /REGION:us-east-1 /BUCKET:seau /KEY:LTAI...');
  WriteLn('           (secret : SET ALIBABA_CLOUD_ACCESS_KEY_SECRET ; ou /ALIKEYS:C:\AccessKey.csv de la console RAM)');
  WriteLn('           [/ARCH:X86_64|I386] [/NOROLE] [/INSTANCE:ecs.t6-c1m1.large [/VSWITCH:vsw-...]');
  WriteLn('           [/SECGROUP:sg-...] [/DISKCAT:cloud_essd]]   (/DEST:ALIYUN : meme chose)');
  WriteLn;
  WriteLn('  /CONTENT:ALL|SYSTEM|WEB  tout le disque, systeme et composants de base, Serveur Web');
  WriteLn('  /SIZE:n[M|G]             taille du disque cree (64 Mo a 64 Go)');
  WriteLn('  /FORMAT:RAW|VHD|VHDD|VDI|VMDK|QCOW2   format du fichier d''image');
  WriteLn('  /NAME:nom                nom de l''AMI, de l''image OCI ou de l''image ECS d''Alibaba Cloud');
  WriteLn('  /RDPUSER:nom /RDPPORT:n  Bureau a distance (RDPSRV) sur le disque construit (contenu SYSTEM) ;');
  WriteLn('                           mot de passe : SET RDP_PASSWORD (ou /RDPPASSWORD:, visible) ; /NORDP');
  WriteLn('  /FORCLOUD:AWS|OCI|ALIBABA  fichier d''image prepare pour le nuage (pilotes, DHCP), a televerser soi-meme');
  WriteLn('  /SSHUSER:nom /SSHPORT:n  Serveur SSH (SSHSRV) sur le disque construit (actif par defaut pour AWS) ;');
  WriteLn('                           mot de passe : SET SSH_PASSWORD (ou /SSHPASSWORD:, visible) ; /NOSSH');
  WriteLn('  /TEST                    verifier seulement la connexion au nuage');
  WriteLn('  /SECRET:cle /TOKEN:jeton /AUTHTOKEN:jeton  (deconseille : visibles dans la liste des processus)');
  WriteLn('  /SELFTEST                verifier les algorithmes');
  WriteLn('  /?                       cette aide');
  WriteLn;
  WriteLn('Securite : HTTPS avec verification des certificats (Amazon, DigiCert, GlobalSign ; SET MIGTOOLS_CA=');
  WriteLn('fichier.pem pour une autorite de plus), signatures AWS SigV4, OCI (RSA-SHA256), Alibaba Cloud');
  WriteLn('ACS3-HMAC-SHA256 et OSS4-HMAC-SHA256 ; aucune cle secrete enregistree ni ecrite dans le journal.');
  WriteLn('Mandataire : SET MIGTOOLS_PROXY=hote:port (ou HTTPS_PROXY), tunnel CONNECT.');
End;

Function SizeArg(S : String) : LongInt;
Var M : LongInt; U : Char;
Begin
  S := UpStr(Trim(S));
  M := 1;
  If S <> '' Then
  Begin
    U := S[Length(S)];
    If U = 'G' Then M := 1024;
    If (U = 'G') Or (U = 'M') Then Delete(S, Length(S), 1);
    If Copy(S, Length(S) - 1, 2) = 'GB' Then
    Begin
      M := 1024; Delete(S, Length(S) - 1, 2);
    End;
  End;
  SizeArg := SVal(S, 0) * M;
End;

Procedure ParseArgs;
Var K, I : LongInt; A, U, V, S : String;
Begin
  OptQuit := False; OptCli := False; OptTest := False;
  AwsKeysFile := '';
  For K := 1 To ParamCount Do
  Begin
    A := ParamStr(K);
    U := UpStr(A);
    I := Pos(':', A);
    If I > 0 Then V := Copy(A, I + 1, 255) Else V := '';
    If (U = '/?') Or (U = '-?') Or (U = '/H') Or (U = '/HELP') Or (U = '--HELP') Then
    Begin
      Usage;
      OptQuit := True;
      Exit;
    End
    Else If U = '/SELFTEST' Then
    Begin
      If SelfTest Then Halt(0) Else Halt(1);
    End
    Else If Copy(U, 1, 6) = '/DEST:' Then
    Begin
      OptCli := True;
      V := UpStr(V);
      If V = 'AWS' Then JDest := DsAws Else If V = 'OCI' Then JDest := DsOci
      Else If V = 'VIRT' Then JDest := DsVirt Else If V = 'USB' Then JDest := DsUsb
      Else If (V = 'ALIBABA') Or (V = 'ALIYUN') Or (V = 'ALI') Then JDest := DsAli Else JDest := DsFile;
    End
    Else If Copy(U, 1, 6) = '/DISK:' Then JUsb := SVal(V, -1)
    Else If Copy(U, 1, 8) = '/VMNAME:' Then VirtName := Copy(V, 1, 60)
    Else If Copy(U, 1, 7) = '/VMMEM:' Then VirtMem := SVal(V, 64)
    Else If Copy(U, 1, 9) = '/CONTENT:' Then
    Begin
      V := UpStr(V);
      If V = 'ALL' Then JContent := CtAll Else If V = 'WEB' Then JContent := CtWeb Else JContent := CtSystem;
    End
    Else If Copy(U, 1, 6) = '/SIZE:' Then JSizeMb := SizeArg(V)
    Else If Copy(U, 1, 6) = '/FILE:' Then JFile := V
    Else If Copy(U, 1, 8) = '/FORMAT:' Then
    Begin
      For I := 0 To NFormats - 1 Do
        If UpStr(V) = FmKey[I] Then JFormat := I;
    End
    Else If Copy(U, 1, 6) = '/NAME:' Then JName := V
    Else If Copy(U, 1, 9) = '/RDPUSER:' Then
    Begin
      If RdpUserOk(V) Then RdpUser := V;
      RdpOn := True; RdpTouched := True;
    End
    Else If Copy(U, 1, 13) = '/RDPPASSWORD:' Then
    Begin
      If RdpPwProblem(V) = '' Then
      Begin
        RdpNtHash(V, RdpHash); RdpHashOk := True; RdpOn := True; RdpTouched := True;
      End
      Else WriteLn('Bureau a distance : ', RdpPwProblem(V));
      V := '';
    End
    Else If Copy(U, 1, 9) = '/RDPPORT:' Then RdpPort := SVal(V, RdpDefPort)
    Else If Copy(U, 1, 9) = '/SSHUSER:' Then
    Begin
      If SshUserOk(V) Then SshUser := V;
      SshOn := True; SshTouched := True;
    End
    Else If Copy(U, 1, 13) = '/SSHPASSWORD:' Then
    Begin
      If RdpPwProblem(V) = '' Then SshSetPassword(V)
      Else WriteLn('Serveur SSH : ', RdpPwProblem(V));
      V := '';
    End
    Else If Copy(U, 1, 9) = '/SSHPORT:' Then
    Begin
      SshPort := SVal(V, SshDefPort);
      If (SshPort < 1) Or (SshPort > 65535) Then SshPort := SshDefPort;
    End
    Else If Copy(U, 1, 10) = '/FORCLOUD:' Then
    Begin
      If UpStr(V) = 'AWS' Then JForCloud := 1 Else If UpStr(V) = 'OCI' Then JForCloud := 2
      Else If (UpStr(V) = 'ALIBABA') Or (UpStr(V) = 'ALIYUN') Then JForCloud := 3 Else JForCloud := 0;
    End
    Else If U = '/NOSSH' Then
    Begin
      SshOn := False; SshTouched := True;
    End
    Else If U = '/NORDP' Then
    Begin
      RdpOn := False; RdpTouched := True;
    End
    Else If Copy(U, 1, 8) = '/REGION:' Then
    Begin
      AwsRegion := LoStr(V); OciRegion := LoStr(V); AliRegion := LoStr(V);
    End
    Else If Copy(U, 1, 5) = '/KEY:' Then
    Begin
      AwsKey := V; AliKeyId := V;
    End
    Else If Copy(U, 1, 9) = '/AWSKEYS:' Then AwsKeysFile := V
    Else If Copy(U, 1, 9) = '/ALIKEYS:' Then AliKeysFile := V
    Else If Copy(U, 1, 6) = '/ARCH:' Then
    Begin
      If (UpStr(V) = 'I386') Or (UpStr(V) = 'X86') Then AliArch := 'i386' Else AliArch := 'x86_64';
    End
    Else If U = '/NOROLE' Then AliRole := False
    Else If Copy(U, 1, 10) = '/INSTANCE:' Then AliInstType := V
    Else If Copy(U, 1, 9) = '/VSWITCH:' Then AliVSwitch := V
    Else If Copy(U, 1, 10) = '/SECGROUP:' Then AliSecGroup := V
    Else If Copy(U, 1, 9) = '/DISKCAT:' Then AliDiskCat := LoStr(V)
    Else If Copy(U, 1, 8) = '/SECRET:' Then
    Begin
      AwsSecret := V; AliSecret := V;
    End
    Else If Copy(U, 1, 7) = '/TOKEN:' Then
    Begin
      AwsTok.Len := 0; BufAdd(AwsTok, V);
      AliTok.Len := 0; BufAdd(AliTok, V);
    End
    Else If Copy(U, 1, 9) = '/VOLTYPE:' Then AwsVolType := LoStr(V)
    Else If Copy(U, 1, 9) = '/TENANCY:' Then OciTenancy := V
    Else If Copy(U, 1, 6) = '/USER:' Then OciUser := V
    Else If Copy(U, 1, 13) = '/FINGERPRINT:' Then OciFinger := LoStr(V)
    Else If Copy(U, 1, 9) = '/KEYFILE:' Then OciKeyFile := V
    Else If Copy(U, 1, 13) = '/COMPARTMENT:' Then OciCompartment := V
    Else If Copy(U, 1, 11) = '/NAMESPACE:' Then OciNs := V
    Else If Copy(U, 1, 8) = '/BUCKET:' Then
    Begin
      OciBucket := V; AliBucket := V;
    End
    Else If Copy(U, 1, 9) = '/OCIUSER:' Then
    Begin
      OciUserName := V; OciMode := 1;
    End
    Else If Copy(U, 1, 11) = '/AUTHTOKEN:' Then OciToken := V
    Else If U = '/TEST' Then OptTest := True
    Else If U = '/DEBUG' Then Begin ScanDebug := True; VDebug := True; End
    Else If U = '/YES' Then OptYes := True
    Else If Copy(U, 1, 5) = '/LOG:' Then LogFile := V
    Else
    Begin
      WriteLn('MIGTOOLS : param'#138'tre inconnu ', A, ' (MIGTOOLS /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  { fichier .csv des cles d'acces d'AWS (console IAM) }
  If AwsKeysFile <> '' Then
    If Not AwsLoadCsv(AwsKeysFile, AwsKey, AwsSecret, S) Then
    Begin
      WriteLn('MIGTOOLS : ', S);
      OptQuit := True;
      Exit;
    End;
  { fichier .csv de l'AccessKey d'Alibaba Cloud (console RAM) : AccessKey ID et AccessKey Secret }
  If (AliKeysFile <> '') And (JDest = DsAli) Then
    If Not AliLoadCsv(AliKeysFile, AliKeyId, AliSecret, S) Then
    Begin
      WriteLn('MIGTOOLS : ', S);
      OptQuit := True;
      Exit;
    End;
  { cles secretes par l'environnement (pas sur la ligne de commande) }
  If AliSecret = '' Then AliSecret := PEnv('ALIBABA_CLOUD_ACCESS_KEY_SECRET');
  If AliKeyId = '' Then AliKeyId := PEnv('ALIBABA_CLOUD_ACCESS_KEY_ID');
  If AliTok.Len = 0 Then BufAdd(AliTok, PEnv('ALIBABA_CLOUD_SECURITY_TOKEN'));
  If AwsSecret = '' Then AwsSecret := PEnv('AWS_SECRET_ACCESS_KEY');
  If AwsKey = '' Then AwsKey := PEnv('AWS_ACCESS_KEY_ID');
  If AwsTok.Len = 0 Then BufAdd(AwsTok, PEnv('AWS_SESSION_TOKEN'));
  If OciToken = '' Then OciToken := PEnv('OCI_AUTH_TOKEN');
  { mot de passe du Bureau a distance (RDPSRV) : SET RDP_PASSWORD }
  S := PEnv('RDP_PASSWORD');
  If (S <> '') And Not RdpHashOk Then
  Begin
    If RdpPwProblem(S) = '' Then
    Begin
      RdpNtHash(S, RdpHash); RdpHashOk := True; RdpOn := True; RdpTouched := True;
    End
    Else WriteLn('Bureau a distance (RDP_PASSWORD) : ', RdpPwProblem(S));
    S := '';
  End;
  { mot de passe du Serveur SSH (SSHSRV) : SET SSH_PASSWORD }
  S := PEnv('SSH_PASSWORD');
  If (S <> '') And Not SshHashOk Then
  Begin
    If RdpPwProblem(S) = '' Then SshSetPassword(S)
    Else WriteLn('Serveur SSH (SSH_PASSWORD) : ', RdpPwProblem(S));
    S := '';
  End;
  If OptCli And (JSizeMb = 0) Then JSizeMb := SuggestMb(JContent);
  If OptTest Then OptCli := True;
End;

{ migration sans fenetre }
Procedure RunCli;
Begin
  LogConsole := True;
  If OptTest Then
  Begin
    WriteLn(TestCloud);
    Exit;
  End;
  RunJob;
  If Not JOk Then Halt(1);
End;
{$IFDEF OS2PC}
{ ==================================================================== }
{ Fenetre et assistant (Presentation Manager)                           }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  WM_BUTTON2DOWN = $0074; WM_CONTEXTMENU = $0424; WM_MENUEND = $0035;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3; HWND_BOTTOM = 4;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40; ES_UNREADABLE = $80;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LM_QUERYITEMCOUNT = $0160; LM_SETTOPINDEX = $0168;
  LN_SELECT = 1;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22;
  { commandes }
  cmQuit = 100; cmWizard = 110; cmStart = 111; cmCancel = 112; cmTest = 113; cmLog = 120; cmSelf = 121;
  cmLogLine = 130; cmLogAll = 131; cmLogSave = 132;   { journal : copier la ligne, tout, enregistrer }
  cmAwsJson = 133; cmOciPol = 134;                     { ecrire les fichiers de droits AWS et OCI }
  cmAliPol = 135;                                      { ecrire la strategie RAM d'Alibaba Cloud }
  cmHelp = 140; cmAbout = 141; cmIam = 142; cmRam = 143;
  idBack = 200; idNext = 201; idClose = 202; idGo = 203; idTestBtn = 204; idStop = 205; idList = 206;
  idLog = 207; idOk = 208;
  idLogCopy = 210; idLogSave = 211; idLogMsg = 212;   { page 5 : boutons du journal }
  idRamBtn = 213;              { page Alibaba Cloud : bouton Droits RAM }
  idOk2 = 214;                 { page Alibaba Cloud : 2e ligne du resultat du test }
  idR0 = 220;                  { boutons radio }
  idE0 = 240;                  { zones de saisie }
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrNavy = $000080; ClrWhite = $FFFFFF; ClrDark = $404040; ClrGreen = $008000;
  ClrRed = $C00000; ClrTeal = $008080;
  { assistant }
  WizW = 620; WizH = 450; WizX = 160;
  StepName : Array[1..7] Of String[24] = ('Destination', 'Taille disque', 'Contenu', 'Bureau RDP',
    'Serveur SSH', 'Connexion', 'Fabrication');

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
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
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, MainFr, MainCl, MenuH, DlgFr, DlgCl, DlgKind, DlgH : LongInt;
  LogNote : String;                     { message bref sur le journal (fenetre principale, assistant) }
  LogNoteT : LongInt;
  PaintKey, LastPaintKey : LongInt;     { etat affiche par la fenetre principale (minuterie) }
  Qmsg : Array[0..7] Of LongInt;
  MnTpl : Array[0..2047] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  TxtBuf : Array[0..2047] Of Byte;
  PaintH : LongInt;
  JobTid : LongInt;
  DlgCtl : Array[0..39] Of LongInt;
  NDlgCtl : LongInt;
  WizPage : LongInt;
  WizLogSeen : LongInt;
  TestMsg : String;
  SysInfo : String;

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

{ barre de progression (cadre grave, blocs bleus comme l'installation) }
Procedure ProgBar(Hps, X1, Y1, X2, Y2, Done, Tot : LongInt);
Var F : LongInt;
Begin
  Bar(Hps, X1, Y1, X2, Y2, ClrWhite);
  Bar(Hps, X1, Y1, X2, Y1 + 1, $808080); Bar(Hps, X1, Y1, X1 + 1, Y2, $808080);
  If Tot <= 0 Then Exit;
  If Done > Tot Then Done := Tot;
  F := ((X2 - X1 - 4) * (Done Div 16)) Div MaxI(1, Tot Div 16);
  If Tot < 16 Then F := ((X2 - X1 - 4) * Done) Div Tot;
  Bar(Hps, X1 + 2, Y1 + 2, X1 + 2 + F, Y2 - 2, ClrNavy);
End;

Procedure FixExt;
Var K : LongInt;
Begin
  If JFile = '' Then JFile := 'D:\OS2-0' + FmExt[JFormat];
  K := Length(JFile);
  While (K > 0) And (JFile[K] <> '.') And (JFile[K] <> '\') Do Dec(K);
  If (K > 0) And (JFile[K] = '.') Then JFile := Copy(JFile, 1, K - 1);
  JFile := JFile + FmExt[JFormat];
End;

Function Dests : String;
Begin
  Case JDest Of
    DsFile :
      Begin
        FixExt;
        Dests := FmName[JFormat] + ' : ' + JFile;
      End;
    DsVirt :
      Begin
        FixExt;
        Dests := 'Virtualisation : ' + JFile;
      End;
    DsAws : Dests := 'AWS, r'#130'gion ' + AwsRegion + ' (AMI ' + JName + ')';
    DsAli : Dests := 'Alibaba Cloud, r'#130'gion ' + AliRegion + ', seau ' + AliBucket + ' (image ' + JName + ')';
    DsUsb :
      If UsbOk(JUsb) Then Dests := 'Cl'#130' USB : ' + UsbName(JUsb)
      Else Dests := 'Cl'#130' USB (aucune trouv'#130'e)';
  Else
    Dests := 'OCI, r'#130'gion ' + OciRegion + ', seau ' + OciBucket + ' (image ' + JName + ')';
  End;
End;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W, First : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Outil de migration d''OS/2-0 : image, AWS, Oracle Cloud, Alibaba Cloud', ClrWhite);
  Groove(Hps, 8, 48, W - 8, 118, 'Syst'#138'me');
  Txt(Hps, 20, 62, SysInfo, 0);
  Txt(Hps, 20, 80, 'Contenu : ' + CtName[JContent] + ' ; disque cr'#130#130' : ' + SizeStr(JSizeMb), ClrDark);
  Txt(Hps, 20, 98, 'Destination : ' + Copy(Dests, 1, (W - 140) Div 8), ClrDark);
  Groove(Hps, 8, 132, W - 8, 206, 'Migration');
  If JRunning Then S := 'En cours : ' + ProgText
  Else If JDone And JOk Then S := 'Termin'#130'e : ' + JResult
  Else If JDone And JobCancel Then S := 'Annul'#130'e par l''utilisateur.'
  Else If JDone Then S := #144'chec (voir le journal)'
  Else S := 'Pr'#136't : Migration -> Assistant de migration (7 '#130'tapes).';
  Txt(Hps, 20, 146, Copy(S, 1, (W - 40) Div 8), 0);
  If JRunning Or JDone Then ProgBar(Hps, 20, 170, W - 20, 192, ProgDone, ProgTot);
  If (LogNote <> '') And (PTicks - LogNoteT < 5000) Then
    Groove(Hps, 8, 220, W - 8, PaintH - 8, 'Journal : ' + Copy(LogNote, 1, (W - 140) Div 8))
  Else Groove(Hps, 8, 220, W - 8, PaintH - 8, 'Journal (bouton 2 : copier, enregistrer)');
  Y := 236;
  First := LogCount - (PaintH - 250) Div 16;
  If First < 0 Then First := 0;
  For K := First To LogCount - 1 Do
  Begin
    If Y + 16 > PaintH - 12 Then Break;
    Txt(Hps, 20, Y, Copy(LogLines[(LogHead + K) Mod LogMax], 1, (W - 40) Div 8), ClrDark);
    Y := Y + 16;
  End;
  Dummy := WinEndPaint(Hps);
End;

{ --- menus --- }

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

Procedure MenuItem(Id : LongInt; En : Boolean);
Var A : LongInt;
Begin
  If En Then A := 0 Else A := MIA_DISABLED;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (A Shl 16));
End;

Procedure MenuState;
Begin
  If MenuH = 0 Then Exit;
  MenuItem(cmWizard, Not JRunning);
  MenuItem(cmStart, Not JRunning);
  MenuItem(cmCancel, JRunning);
  MenuItem(cmTest, (Not JRunning) And ((JDest = DsAws) Or (JDest = DsOci) Or (JDest = DsAli)));
End;

{ --- controles des boites --- }

{ controle de la boite : place en dessous des precedents (HWND_BOTTOM),
  comme une boite de dialogue de PM : l'ordre des freres est celui de la
  creation, et un groupe de boutons radio va de celui qui a WS_GROUP au
  prochain WS_GROUP (avec HWND_TOP, l'ordre etait inverse et plusieurs
  boutons d'un meme groupe pouvaient rester coches) }
Function Ctl(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - YTop - H, W, H, DlgCl, HWND_BOTTOM, Id, 0, 0);
  If (NDlgCtl < 40) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
  Begin
    DlgCtl[NDlgCtl] := C;
    Inc(NDlgCtl);
  End;
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 250, 0);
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
  GrayBg(Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0));
End;

Function LblId(Id : LongInt; T : String; X, Y, W : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 20, Id);
  GrayBg(C);
  LblId := C;
End;

Var
  WizQuiet : Boolean;                   { lecture de la page sans message (Precedent, Fermer) }

{ texte tel quel (mot de passe : espaces gardes) }
Function CtlRaw(Id : LongInt) : String;
Var H : LongInt;
Begin
  H := WinWindowFromID(DlgCl, Id);
  FillChar(TxtBuf, 300, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlRaw := GetZ(LongInt(@TxtBuf));
  FillChar(TxtBuf, 300, 0);
End;

Function CtlText(Id : LongInt) : String;
Var H : LongInt;
Begin
  H := WinWindowFromID(DlgCl, Id);
  FillChar(TxtBuf, 300, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
  FillChar(TxtBuf, 300, 0);
End;

{ texte long (jeton de session AWS) dans un tampon }
Procedure CtlTextBuf(Id : LongInt; Var B : TBuf);
Var H, K : LongInt;
Begin
  H := WinWindowFromID(DlgCl, Id);
  FillChar(TxtBuf, SizeOf(TxtBuf), 0);
  Dummy := WinQueryWindowText(H, 2040, LongInt(@TxtBuf));
  B.Len := 0;
  K := 0;
  While (K < 2040) And (TxtBuf[K] <> 0) Do
  Begin
    If TxtBuf[K] > 32 Then BufAddC(B, TxtBuf[K]);
    Inc(K);
  End;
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

Procedure EnableId(Id : LongInt; En : Boolean);
Begin
  Dummy := WinEnableWindow(WinWindowFromID(DlgCl, Id), Ord(En));
End;

Function Btn(Id : LongInt; S : String; X, Y, W : LongInt; Def : Boolean) : LongInt;
Var F : LongInt;
Begin
  F := BS_PUSHBUTTON Or WS_TABSTOP;
  If Def Then F := F Or BS_DEFAULT;
  Btn := Ctl(WC_BUTTON, S, F, X, Y, W, 26, Id);
End;

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt; Fl : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or Fl, X, Y, W, 20, Id);
End;

Function Radio(Id : LongInt; S : String; On_, First : Boolean; X, Y : LongInt) : LongInt;
Var C, F : LongInt;
Begin
  F := BS_AUTORADIOBUTTON Or WS_TABSTOP;
  If First Then F := F Or WS_GROUP;
  C := Ctl(WC_BUTTON, S, F, X, Y, Length(S) * 8 + 30, 20, Id);
  GrayBg(C);
  If On_ Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  Radio := C;
End;

Procedure DlgOpen(Kind : LongInt; Title : String; W, H : LongInt);
Var Fl, CX, CY : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If DlgFr <> 0 Then Exit;
  DlgKind := Kind; NDlgCtl := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('MigToolsDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  DlgFr := 0; DlgCl := 0; NDlgCtl := 0; DlgKind := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, MainFr);
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

{ retirer tous les controles de la boite (changement de page) }
Procedure DlgClear;
Var K, H : LongInt;
Begin
  For K := 0 To 299 Do
  Begin
    H := WinWindowFromID(DlgCl, K);
    If H <> 0 Then Dummy := WinDestroyWindow(H);
  End;
  { libelles sans numero (0) }
  H := WinWindowFromID(DlgCl, 0);
  While H <> 0 Do
  Begin
    Dummy := WinDestroyWindow(H);
    H := WinWindowFromID(DlgCl, 0);
  End;
  NDlgCtl := 0;
End;

{ --- la tache de migration --- }

{ boite de message d'un texte de plus de 255 caracteres (tampon) }
Function AskBuf(Var B : TBuf; Cap : String; Fl : LongInt) : LongInt;
Var Ow : LongInt;
Begin
  Ow := MainFr;
  If DlgFr <> 0 Then Ow := DlgFr;
  BufAddC(B, 0);
  AskBuf := WinMessageBox(HWND_DESKTOP, Ow, LongInt(B.P), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ strategie IAM d'AWS (JSON) pour l'utilisateur de la cle d'acces : droits
  de la migration, et iam:SimulatePrincipalPolicy sur lui-meme (Tester la
  connexion verifie alors ces droits d'avance) }
Procedure AwsPolicyJson(Var J : TBuf);
Var K : LongInt;
Begin
  BufAdd(J, '{'#13#10'  "Version": "2012-10-17",'#13#10'  "Statement": ['#13#10);
  BufAdd(J, '    {'#13#10'      "Sid": "OS2Migration",'#13#10'      "Effect": "Allow",'#13#10'      "Action": ['#13#10);
  For K := 0 To NAwsRights - 1 Do
  Begin
    BufAdd(J, '        "' + AwsRights[K] + '"');
    If K < NAwsRights - 1 Then BufAdd(J, ',');
    BufAdd(J, #13#10);
  End;
  BufAdd(J, '      ],'#13#10'      "Resource": "*"'#13#10'    },'#13#10);
  BufAdd(J, '    {'#13#10'      "Sid": "OS2CheckPermissions",'#13#10'      "Effect": "Allow",'#13#10);
  BufAdd(J, '      "Action": "iam:SimulatePrincipalPolicy",'#13#10);
  BufAdd(J, '      "Resource": "arn:aws:iam::*:user/${aws:username}"'#13#10'    }'#13#10'  ]'#13#10'}'#13#10);
End;

{ strategie d'Oracle Cloud (OCI IAM) pour le groupe de l'utilisateur :
  instructions "Allow group ..." ; Json : tableau JSON de chaines (pour
  oci iam policy create --statements file://...), sinon une par ligne }
Procedure OciPolicy(Var B : TBuf; Json : Boolean);
Var C, W : String; St : Array[0..3] Of String; K : LongInt;
Begin
  If Copy(OciCompartment, 1, 18) = 'ocid1.compartment.' Then C := 'compartment id ' + OciCompartment
  Else C := 'tenancy';
  W := '';
  If OciBucket <> '' Then W := ' where target.bucket.name=''' + OciBucket + '''';
  St[0] := 'Allow group OS2-0-Migration to read objectstorage-namespaces in tenancy';
  St[1] := 'Allow group OS2-0-Migration to read buckets in ' + C;
  St[2] := 'Allow group OS2-0-Migration to manage objects in ' + C + W;
  St[3] := 'Allow group OS2-0-Migration to manage instance-images in ' + C;
  If Json Then BufAdd(B, '['#13#10);
  For K := 0 To 3 Do
  Begin
    If Json Then
    Begin
      BufAdd(B, '  ' + JsonStr(St[K]));
      If K < 3 Then BufAdd(B, ',');
    End
    Else BufAdd(B, St[K]);
    BufAdd(B, #13#10);
  End;
  If Json Then BufAdd(B, ']'#13#10);
End;

{ strategie IAM a donner a l'utilisateur de la cle d'acces (aussi ecrite
  dans AWS-IAM.JSON du dossier des reglages) }
Procedure IamHelp;
Var B, J : TBuf; K : LongInt;
Begin
  BufInit(J);
  AwsPolicyJson(J);
  Dummy := Ord(WriteFileBuf(DataDir + '\AWS-IAM.JSON', J.P, J.Len));
  BufInit(B);
  If AwsMissing <> '' Then
  Begin
    { boite courte (ecran de 640 x 480) : droits manquants et etapes }
    If Pos(',', AwsMissing) > 0 Then BufAdd(B, 'Droits IAM manquants :'#10'  ') Else BufAdd(B, 'Droit IAM manquant :'#10'  ');
    BufAdd(B, AwsMissing + '.'#10#10);
    If AwsDenyMsg <> '' Then BufAdd(B, 'Message d''AWS : ' + AwsDenyMsg + #10#10);
    If AwsExplicit Then
      BufAdd(B, 'Refus EXPLICITE : une instruction Deny, une limite d''autorisations ou une SCP bloque ces droits ; ' +
                'ajouter un Allow ne suffit pas.'#10#10)
    Else
      BufAdd(B, 'La cl'#130' et la connexion sont bonnes : seuls ces droits manquent '#133' l''utilisateur IAM de la cl'#130'.'#10#10);
    BufAdd(B, 'Pour corriger (console AWS, compte administrateur) :'#10);
    BufAdd(B, '1. IAM -> Utilisateurs -> l''utilisateur de la cl'#130' -> Autorisations ;'#10);
    BufAdd(B, '2. Ajouter des autorisations -> Cr'#130'er une strat'#130'gie en ligne -> JSON ;'#10);
    BufAdd(B, '3. coller la strat'#130'gie de ' + DataDir + '\AWS-IAM.JSON, Suivant, nommer, Cr'#130'er ;'#10);
    BufAdd(B, '4. Tester la connexion de nouveau (m'#136'me cl'#130').'#10#10);
    BufAdd(B, 'Afficher la strat'#130'gie JSON maintenant ?');
    K := AskBuf(B, 'Droits AWS (IAM) insuffisants', MB_YESNO Or MB_ICONWARNING);
    BufFree(B);
    BufInit(B);
    If K <> MBID_YES Then
    Begin
      BufFree(B); BufFree(J);
      Exit;
    End;
  End;
  If (AwsMissing = '') And (AwsDenyMsg <> '') Then BufAdd(B, 'Refus d''AWS : ' + AwsDenyMsg + #10#10);
  BufAdd(B, 'Strat'#130'gie IAM pour l''utilisateur de la cl'#130' d''acc'#138's AWS (JSON) :'#10#10);
  BufAddB(B, J.P, J.Len);
  BufAdd(B, #10'Console AWS (administrateur) : IAM -> Utilisateurs -> l''utilisateur -> Autorisations -> ');
  BufAdd(B, 'Ajouter des autorisations -> Cr'#130'er une strat'#130'gie en ligne -> JSON : coller, Suivant, ');
  BufAdd(B, 'nommer (OS2-0-Migration), Cr'#130'er. Puis Tester la connexion de nouveau.'#10#10);
  BufAdd(B, 'Tester la connexion v'#130'rifie la cl'#130' et ces droits (iam:SimulatePrincipalPolicy, 2e instruction).'#10);
  BufAdd(B, 'JSON aussi dans ' + DataDir + '\AWS-IAM.JSON ; Fichier -> '#144'crire le fichier de droits JSON d''AWS.');
  Dummy := AskBuf(B, 'Droits AWS (IAM)', MB_OK Or MB_ICONINFO);
  BufFree(B); BufFree(J);
End;

{ strategie RAM d'Alibaba Cloud (JSON, Version "1") pour l'utilisateur de
  l'AccessKey : OSS sur le seau seulement (InitiateMultipartUpload,
  UploadPart et CompleteMultipartUpload relevent de oss:PutObject), ECS
  (ImportImage, suivi, instance facultative), VPC (vSwitch) et RAM (role de
  service de l'import ; inutile une fois le role cree) }
Procedure AliPolicyJson(Var J : TBuf);
Var Bk : String;
Begin
  Bk := AliBucket;
  If Bk = '' Then Bk := '*';
  BufAdd(J, '{'#13#10'  "Version": "1",'#13#10'  "Statement": ['#13#10);
  BufAdd(J, '    {"Effect": "Allow", "Action": ["oss:GetBucketInfo", "oss:PutBucket"],'#13#10);
  BufAdd(J, '     "Resource": ["acs:oss:*:*:' + Bk + '"]},'#13#10);
  BufAdd(J, '    {"Effect": "Allow", "Action": ["oss:PutObject", "oss:GetObject",'#13#10);
  BufAdd(J, '       "oss:AbortMultipartUpload", "oss:ListParts"],'#13#10);
  BufAdd(J, '     "Resource": ["acs:oss:*:*:' + Bk + '/*"]},'#13#10);
  BufAdd(J, '    {"Effect": "Allow", "Action": ["ecs:ImportImage", "ecs:DescribeImages",'#13#10);
  BufAdd(J, '       "ecs:DescribeTasks", "ecs:DescribeRegions", "ecs:RunInstances",'#13#10);
  BufAdd(J, '       "ecs:DescribeSecurityGroups", "vpc:DescribeVSwitches"],'#13#10);
  BufAdd(J, '     "Resource": "*"},'#13#10);
  BufAdd(J, '    {"Effect": "Allow", "Action": ["ram:GetRole", "ram:ListPoliciesForRole",'#13#10);
  BufAdd(J, '       "ram:CreateRole", "ram:AttachPolicyToRole", "ram:PassRole"],'#13#10);
  BufAdd(J, '     "Resource": "*"}'#13#10'  ]'#13#10'}'#13#10);
End;

{ droits RAM et role de service d'Alibaba Cloud (aussi ecrits dans
  ALIBABA-RAM.JSON du dossier des reglages) }
Procedure RamHelp;
Var B, J : TBuf; K : LongInt; Bk : String;
Begin
  BufInit(J);
  AliPolicyJson(J);
  Dummy := Ord(WriteFileBuf(DataDir + '\ALIBABA-RAM.JSON', J.P, J.Len));
  BufFree(J);
  Bk := AliBucket;
  If Bk = '' Then Bk := 'tous les seaux';
  { boites de 50 colonnes au plus (ecran de 640 x 480) }
  BufInit(B);
  If AliMissing <> '' Then
  Begin
    BufAdd(B, 'Action refus'#130'e par RAM : ' + AliMissing + '.'#10#10);
    If AliDenyMsg <> '' Then BufAdd(B, 'Message d''Alibaba Cloud : ' + Copy(AliDenyMsg, 1, 120) + #10#10);
    BufAdd(B, 'L''AccessKey et la signature sont bonnes : seuls'#10'ces droits manquent '#133' l''utilisateur RAM.'#10#10);
    BufAdd(B, 'Console RAM (compte principal) : Strat'#130'gies ->'#10'Cr'#130'er une strat'#130'gie -> JSON : coller'#10);
    BufAdd(B, DataDir + '\ALIBABA-RAM.JSON, puis l''attacher'#10#133' l''utilisateur ; Tester la connexion de nouveau.'#10#10);
    BufAdd(B, 'Afficher les droits n'#130'cessaires ?');
    K := AskBuf(B, 'Droits Alibaba Cloud (RAM) insuffisants', MB_YESNO Or MB_ICONWARNING);
    BufFree(B);
    If K <> MBID_YES Then Exit;
    BufInit(B);
  End;
  BufAdd(B, 'Strat'#130'gie RAM de l''utilisateur de l''AccessKey'#10'(JSON '#130'crit dans ' + DataDir +
            '\ALIBABA-RAM.JSON) :'#10#10);
  BufAdd(B, 'OSS, seau ' + Bk + ' :'#10'  oss:GetBucketInfo, oss:PutBucket,'#10'  oss:PutObject, oss:GetObject,'#10 +
            '  oss:AbortMultipartUpload, oss:ListParts ;'#10);
  BufAdd(B, 'ECS : ecs:ImportImage, ecs:DescribeImages,'#10'  ecs:DescribeTasks, ecs:DescribeRegions ;'#10);
  BufAdd(B, 'instance : ecs:RunInstances,'#10'  ecs:DescribeSecurityGroups, vpc:DescribeVSwitches ;'#10);
  BufAdd(B, 'r'#147'le de service : ram:GetRole, ram:PassRole,'#10'  ram:ListPoliciesForRole, ram:CreateRole,'#10 +
            '  ram:AttachPolicyToRole.'#10#10);
  BufAdd(B, 'Console RAM : Strat'#130'gies -> Cr'#130'er -> JSON :'#10'coller le fichier, nommer OS2-Zero-Migration ;'#10);
  BufAdd(B, 'puis Utilisateurs -> l''utilisateur -> Ajouter des'#10'autorisations.'#10#10);
  BufAdd(B, 'Afficher le r'#147'le de service d''ImportImage ?');
  K := AskBuf(B, 'Droits Alibaba Cloud (RAM)', MB_YESNO Or MB_ICONINFO);
  BufFree(B);
  If K <> MBID_YES Then Exit;
  BufInit(B);
  BufAdd(B, 'ImportImage lit l''image dans OSS au nom d''ECS,'#10'par le r'#147'le ' + AliRoleDef + ' :'#10);
  BufAdd(B, '- confiance : service ecs.aliyuncs.com'#10'  (sts:AssumeRole) ;'#10);
  BufAdd(B, '- strat'#130'gie syst'#138'me ' + AliRolePol + '.'#10#10);
  BufAdd(B, 'S''il manque, l''outil le cr'#130'e (RAM CreateRole puis'#10'AttachPolicyToRole) quand la case de l'''#130'tape 6'#10);
  BufAdd(B, 'est coch'#130'e et que l''utilisateur en a le droit.'#10#10);
  BufAdd(B, 'Sinon : console RAM -> R'#147'les -> Cr'#130'er un r'#147'le ->'#10'Service Alibaba Cloud -> ECS, nommer ' +
            AliRoleDef + ','#10'puis lui attacher ' + AliRolePol + '.'#10#10);
  BufAdd(B, 'Sans ce r'#147'le, ImportImage r'#130'pond'#10'NoSetRoletoECSServiceAccount.');
  Dummy := AskBuf(B, 'R'#147'le de service d''ECS', MB_OK Or MB_ICONINFO);
  BufFree(B);
End;

{ lance un programme sans l'attendre (DosExecPgm asynchrone) }
Function RunProg(Exe, Arg : String) : Boolean;
Var Args : Array[0..599] Of Byte; Res : Array[0..1] Of LongInt; Fail : Array[0..259] Of Byte; K, P : LongInt;
Begin
  P := 0;
  For K := 1 To Length(Exe) Do
  Begin
    Args[P] := Ord(Exe[K]); Inc(P);
  End;
  Args[P] := 0; Inc(P);
  For K := 1 To Length(Arg) Do
  Begin
    Args[P] := Ord(Arg[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  RunProg := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z(Exe)) = 0;
End;

Procedure JobRun;
Begin
  YieldHab := Hab; YieldLast := 0; YieldBusy := False;
  RunJob;
  YieldHab := 0;
  { les secrets ne restent pas en memoire }
  FillChar(AwsSecret, SizeOf(AwsSecret), 0); AwsSecret := '';
  FillChar(OciToken, SizeOf(OciToken), 0); OciToken := '';
  If AwsTok.Len > 0 Then
  Begin
    FillChar(AwsTok.P^[0], AwsTok.Len, 0); AwsTok.Len := 0;
  End;
  FillChar(AliSecret, SizeOf(AliSecret), 0); AliSecret := '';
  If AliTok.Len > 0 Then
  Begin
    FillChar(AliTok.P^[0], AliTok.Len, 0); AliTok.Len := 0;
  End;
  Dummy := WinPostMsg(MainCl, WM_TIMER, 1, 0);
  If JOk And (JDest = DsVirt) And VirtOpen And (Not YieldQuit) And (VirtVbox <> '') Then
    If Not RunProg('C:\VIRTUAL.EXE', '/ADD:' + VirtVbox) Then
      JobLog('Virtualisation (C:\VIRTUAL.EXE) n''a pas pu '#136'tre ouverte.');
  { fenetre fermee pendant la tache }
  If YieldQuit Then Dummy := WinPostMsg(MainCl, WM_QUIT, 0, 0)
  Else If (JDest = DsAws) And AwsDenied Then IamHelp
  Else If (JDest = DsAli) And AliDenied Then RamHelp;
End;

Procedure StartJob;
Var Why : String;
Begin
  If JRunning Then Exit;
  If Not JobCheck(Why) Then
  Begin
    Dummy := Ask('Impossible de commencer : ' + Why + '.', 'Outil de migration', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (JDest = DsUsb) And (Ask('TOUT le contenu de la cl'#130' ' + UsbName(JUsb) + ' sera effac'#130' et remplac'#130' par ' +
     'OS/2-0. Continuer ?', 'Cl'#130' USB', MB_YESNO Or MB_ICONWARNING) <> MBID_YES) Then Exit;
  If (JContent = CtAll) And (Ask('Le disque d''OS/2-0 est copi'#130' pendant qu''il sert. Fermez les programmes qui ' +
     #130'crivent des fichiers avant de continuer. Commencer ?', 'Tout le disque', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES)
  Then Exit;
  CfgSave;
  JRunning := True; JDone := False; JOk := False; JobCancel := False;
  ProgSet(0, 1, 'D'#130'marrage');
  { dans ce fil : les messages sont traites pendant la tache (JobYield) }
  JobRun;
End;

{ annulation : la tache (plus bas dans la pile) s'arrete a son prochain
  point de controle }
Procedure CancelJob;
Begin
  If Not JRunning Then Exit;
  JobCancel := True;
End;

{ --- assistant --- }

Procedure WizButtons;
Begin
  Dummy := Btn(idBack, '< Pr'#130'c'#130'dent', WizX, WizH - 36, 120, False);
  If WizPage < 7 Then Dummy := Btn(idNext, 'Suivant >', WizX + 130, WizH - 36, 120, True);
  Dummy := Btn(idClose, 'Fermer', WizW - 132, WizH - 36, 120, False);
  EnableId(idBack, (WizPage > 1) And Not JRunning);
End;

Procedure FillFormats;
Var K, H : LongInt;
Begin
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To NFormats - 1 Do Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(FmName[K] + '  (' + FmExt[K] + ')'));
  Dummy := WinSendMsg(H, LM_SELECTITEM, JFormat, 1);
End;

{ liste des disques du BIOS (cles USB) de l'etape 4 }
Var
  UsbItem : Array[0..7] Of LongInt;
  NUsbItem : LongInt;

Procedure FillUsb;
Var D, Sel : LongInt; S : String; H : LongInt;
Begin
  NUsbItem := 0; Sel := -1;
  H := WinWindowFromID(DlgCl, idList);
  For D := 0 To PDiskCount - 1 Do
    If (PDiskBase(D) >= BiosDiskTag) And (NUsbItem < 8) Then
    Begin
      S := UsbName(D);
      If DiskHasC(D) Then S := S + ' - OS/2-0 a d'#130'marr'#130' de ce disque';
      Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(Copy(S, 1, 100)));
      UsbItem[NUsbItem] := D;
      If (D = JUsb) Or ((Sel < 0) And UsbOk(D)) Then Sel := NUsbItem;
      Inc(NUsbItem);
    End;
  If Sel >= 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, Sel, 1);
End;

{ nom du fichier : extension du format choisi }
Var
  FbMode : Boolean;                     { page Choisir un fichier (bouton ...) }
  FbPurpose : LongInt;                  { 0 : cles AWS ; 1 : journal ; 2, 3, 4 : droits AWS, OCI, Alibaba ; 5 : AccessKey Alibaba }
  FbFromMain : Boolean;                 { boite ouverte (fenetre principale) pour enregistrer seulement }
  LogSaveDir : String;                  { dossier du dernier journal enregistre }
  CtxMenu, CtxLine : LongInt;           { menu contextuel du journal ; ligne visee (-1 : aucune) }
  CtxOpen : Boolean;                    { menu ouvert : la fenetre principale ne se redessine pas dessus }

Procedure FbShow; Forward;

{ texte du test sur deux lignes de 55 caracteres (coupe a un espace) }
Procedure Split55(Const S : String; Var A, B : String);
Var K : LongInt;
Begin
  A := S; B := '';
  If Length(S) <= 55 Then Exit;
  K := 55;
  While (K > 20) And (S[K] <> ' ') Do Dec(K);
  If S[K] <> ' ' Then K := 55;
  A := Copy(S, 1, K);
  B := Copy(S, K + 1, 55);
End;

{ page 6 d'Alibaba Cloud : les champs dans les variables (l'AccessKey
  Secret seulement en memoire) }
Procedure AliRead;
Var S : String;
Begin
  AliRegion := LoStr(CtlText(idE0)); AliKeyId := CtlText(idE0 + 1); AliSecret := CtlText(idE0 + 2);
  AliBucket := LoStr(CtlText(idE0 + 3)); AliInstType := CtlText(idE0 + 4); JName := CtlText(idE0 + 5);
  AliKeysFile := CtlText(idE0 + 6);
  If Checked(idR0 + 1) Then AliArch := 'i386' Else AliArch := 'x86_64';
  AliRole := Checked(idR0 + 7);
  S := '';
End;

{ etape 4 : champs du compte selon la case Activer }
Procedure RdpEnable(On_ : Boolean);
Var K : LongInt;
Begin
  For K := 0 To 3 Do EnableId(idE0 + K, On_);
End;

Procedure WizShow;
Var Y, Model : LongInt; S, Sec2 : String; Nd : LongInt;
Begin
  DlgClear;
  WizLogSeen := 0;
  If FbMode Then
  Begin
    FbShow;
    Exit;
  End;
  Case WizPage Of
    1 :
      Begin
        Lbl('O'#151' migrer OS/2-0 ?', WizX, 14, 420);
        Dummy := Radio(idR0, DsName[DsFile], JDest = DsFile, True, WizX + 10, 38);
        Dummy := Radio(idR0 + 1, DsName[DsAws], JDest = DsAws, False, WizX + 10, 60);
        Dummy := Radio(idR0 + 2, DsName[DsOci], JDest = DsOci, False, WizX + 10, 82);
        Dummy := Radio(idR0 + 5, DsName[DsAli], JDest = DsAli, False, WizX + 10, 104);
        Dummy := Radio(idR0 + 3, DsName[DsVirt], JDest = DsVirt, False, WizX + 10, 126);
        Dummy := Radio(idR0 + 4, DsName[DsUsb], JDest = DsUsb, False, WizX + 10, 148);
        Lbl('Format du fichier d''image :', WizX, 172, 300);
        Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, WizX, 192, 420, 76, idList);
        FillFormats;
        Lbl('Fichier :', WizX, 276, 80);
        FixExt;
        Dummy := Entry(idE0, JFile, WizX + 80, 276, 360, 0);
        Lbl('AWS : instantan'#130' EBS, puis image AMI.', WizX, 302, 440);
        Lbl('OCI : image QCOW2 en mode '#130'mul'#130'.', WizX, 319, 440);
        Lbl('Alibaba Cloud : QCOW2 dans OSS, puis ImportImage (ECS).', WizX, 336, 440);
        Lbl('Virtualisation : RAW, VHD ou VDI, machine ajout'#130'e.', WizX, 353, 440);
        Lbl('Cl'#130' USB : OS/2-0 '#130'crit sur la cl'#130', qui d'#130'marre.', WizX, 370, 440);
        { cle USB et Alibaba Cloud (QCOW2 envoye a la volee) : ni format ni fichier }
        EnableId(idList, (JDest <> DsUsb) And (JDest <> DsAli));
        EnableId(idE0, (JDest <> DsUsb) And (JDest <> DsAli));
      End;
    2 :
      Begin
        Lbl('Taille du disque dur '#133' cr'#130'er :', WizX, 14, 420);
        If JSizeMb Mod 1024 = 0 Then S := IStr(JSizeMb Div 1024) Else S := IStr(JSizeMb);
        Dummy := Entry(idE0, S, WizX + 10, 44, 100, 0);
        Dummy := Radio(idR0, 'Mo', JSizeMb Mod 1024 <> 0, True, WizX + 130, 44);
        Dummy := Radio(idR0 + 1, 'Go', JSizeMb Mod 1024 = 0, False, WizX + 200, 44);
        Nd := 0;
        If PDiskCount > 0 Then Nd := PDiskInfo(0, S);
        If Nd > 0 Then Lbl('Disque d''OS/2-0 : ' + SizeStr(Nd Div 2048) + ' (' + Copy(S, 1, 30) + ')', WizX, 90, 440)
        Else Lbl('OS/2-0 a d'#130'marr'#130' du CD-ROM (pas de disque dur).', WizX, 90, 440);
        Lbl('Minimum selon le contenu (et taille conseill'#130'e) :', WizX, 116, 440);
        Lbl('- tout le disque : ' + SizeStr(SuggestMb(CtAll)) + ' (fin des partitions)', WizX + 10, 136, 430);
        Lbl('- syst'#138'me et composants : 256 Mo (1 Go)', WizX + 10, 156, 430);
        Lbl('- Serveur Web seulement : 128 Mo (512 Mo)', WizX + 10, 176, 430);
        Lbl('Le volume HPFS fait 2 Go au plus ; le reste du', WizX, 206, 440);
        Lbl('disque reste libre. AWS : arrondi au Go.', WizX, 226, 440);
        Lbl('OCI : volume d''amor'#135'age d''au moins 50 Go.', WizX, 246, 440);
        Lbl('Fichier RAW ou VHD fixe : 2 047 Mo au plus.', WizX, 266, 440);
        Lbl('Alibaba Cloud : arrondi au Go ; disque syst'#138'me', WizX, 286, 440);
        Lbl('ECS de 20 Go au moins (l''instance l''agrandit).', WizX, 304, 440);
        Model := 0; Model := Model;
      End;
    3 :
      Begin
        Lbl('Que faut-il inclure dans la migration ?', WizX, 14, 420);
        Dummy := Radio(idR0, 'a) Tout le contenu du disque, sans exception', JContent = CtAll, True, WizX + 10, 44);
        Lbl('Copie secteur par secteur du disque d''OS/2-0', WizX + 34, 66, 410);
        Lbl('(partitions, fichiers et r'#130'glages).', WizX + 34, 84, 410);
        Dummy := Radio(idR0 + 1, 'b) Le syst'#138'me et les composants de base', JContent = CtSystem, False, WizX + 10, 112);
        Lbl('Comme l''installation : noyau, pilotes, bureau,', WizX + 34, 134, 410);
        Lbl('utilitaires et r'#130'seau ; sans jeux, multim'#130'dia', WizX + 34, 152, 410);
        Lbl('ni documents. Disque neuf (HPFS).', WizX + 34, 170, 410);
        Dummy := Radio(idR0 + 2, 'c) Le Serveur Web seulement', JContent = CtWeb, False, WizX + 10, 198);
        Lbl('Syst'#138'me minimal sans bureau : r'#130'seau, WEBSRV.EXE,', WizX + 34, 220, 410);
        Lbl('C:\WWW et les sites ; le serveur d'#130'marre avec', WizX + 34, 238, 410);
        Lbl('OS/2-0 (RUN=C:\WEBSRV.EXE /SERVICE).', WizX + 34, 256, 410);
      End;
    4 :
      Begin
        If Not RdpTouched Then RdpOn := (JDest = DsAws) Or (JDest = DsOci);
        Lbl('Bureau '#133' distance (RDP) sur l''ordinateur migr'#130' :', WizX, 10, 440);
        Dummy := Ctl(WC_BUTTON, 'Activer le Serveur Bureau '#133' distance (RDPSRV)', BS_AUTOCHECKBOX Or WS_TABSTOP,
                     WizX + 10, 36, 400, 20, idR0 + 5);
        GrayBg(WinWindowFromID(DlgCl, idR0 + 5));
        If RdpOn Then Dummy := WinSendMsg(WinWindowFromID(DlgCl, idR0 + 5), BM_SETCHECK, 1, 0);
        Lbl('Nom d''utilisateur :', WizX + 10, 70, 160); Dummy := Entry(idE0, RdpUser, WizX + 170, 70, 200, 0);
        Lbl('Mot de passe :', WizX + 10, 98, 160);
        Dummy := Entry(idE0 + 1, '', WizX + 170, 98, 200, ES_UNREADABLE);
        Lbl('Confirmation :', WizX + 10, 126, 160);
        Dummy := Entry(idE0 + 2, '', WizX + 170, 126, 200, ES_UNREADABLE);
        Lbl('Port TCP :', WizX + 10, 154, 160); Dummy := Entry(idE0 + 3, IStr(RdpPort), WizX + 170, 154, 70, 0);
        Lbl('(3389 par d'#130'faut)', WizX + 250, 154, 190);
        Y := 186;
        If JContent = CtWeb Then
        Begin
          Lbl('Serveur Web seulement : pas de bureau, donc pas de', WizX, Y, 440);
          Lbl('Bureau '#133' distance. Choisissez b) '#133' l'''#130'tape 3.', WizX, Y + 18, 440);
        End
        Else If JContent = CtAll Then
        Begin
          Lbl('Copie telle quelle du disque : le Bureau '#133' distance', WizX, Y, 440);
          Lbl('et ses comptes sont ceux de cet ordinateur (RDPSRV).', WizX, Y + 18, 440);
        End
        Else If Not PExists(SrcRoot + 'RDPSRV.EXE') Then
          Lbl('RDPSRV.EXE introuvable dans ' + SrcRoot + '.', WizX, Y, 440)
        Else
        Begin
          Lbl('Le serveur d'#130'marre avec OS/2-0 (RUN=C:\RDPSRV.EXE).', WizX, Y, 440);
          Lbl('NLA obligatoire (TLS puis CredSSP, NTLMv2). Le mot de', WizX, Y + 18, 440);
          Lbl('passe n''est pas enregistr'#130' : seul son hachage NT va', WizX, Y + 36, 440);
          Lbl('dans C:\RDPSRV\RDPSRV.USR du disque construit.', WizX, Y + 54, 440);
          Y := Y + 78;
          If RdpHashOk Then
          Begin
            Lbl('Mot de passe d'#130'j'#133' choisi : laissez vide pour le garder.', WizX, Y, 440);
            Y := Y + 22;
          End;
          If JDest = DsAws Then
          Begin
            Lbl('AWS : ouvrez le port TCP dans le groupe de s'#130'curit'#130',', WizX, Y, 440);
            Lbl('pour votre adresse IP seulement (pas 0.0.0.0/0).', WizX, Y + 18, 440);
            Lbl('R'#130'seau d''EC2 : ENA.DLL (Nitro : t3, m5...) ou', WizX, Y + 40, 440);
            Lbl('XENNET.DLL (Xen : t2...), copi'#130's avec le syst'#138'me.', WizX, Y + 58, 440);
          End
          Else If JDest = DsOci Then
          Begin
            Lbl('OCI : mode '#130'mul'#130' (carte e1000) ; ouvrez le port dans la', WizX, Y, 440);
            Lbl('liste de s'#130'curit'#130' du VCN, pour votre adresse seulement.', WizX, Y + 18, 440);
          End
          Else If JDest = DsAli Then
          Begin
            Lbl('Alibaba Cloud : les cartes r'#130'seau d''ECS sont virtio, sans', WizX, Y, 440);
            Lbl('pilote dans OS/2-0 : pas de RDP sur ECS (console VNC).', WizX, Y + 18, 440);
          End;
        End;
        If (JContent <> CtSystem) Or Not PExists(SrcRoot + 'RDPSRV.EXE') Then
        Begin
          EnableId(idR0 + 5, False);
          RdpEnable(False);
        End
        Else RdpEnable(RdpOn);
      End;
    5 :
      Begin
        If Not SshTouched Then SshOn := JDest = DsAws;
        Lbl('Serveur SSH (ligne de commande '#133' distance) :', WizX, 10, 440);
        Dummy := Ctl(WC_BUTTON, 'Activer le Serveur SSH (SSHSRV, SSH-2 chiffr'#130')', BS_AUTOCHECKBOX Or WS_TABSTOP,
                     WizX + 10, 36, 400, 20, idR0 + 6);
        GrayBg(WinWindowFromID(DlgCl, idR0 + 6));
        If SshOn Then Dummy := WinSendMsg(WinWindowFromID(DlgCl, idR0 + 6), BM_SETCHECK, 1, 0);
        Lbl('Nom d''utilisateur :', WizX + 10, 70, 160); Dummy := Entry(idE0, SshUser, WizX + 170, 70, 200, 0);
        Lbl('Mot de passe :', WizX + 10, 98, 160);
        Dummy := Entry(idE0 + 1, '', WizX + 170, 98, 200, ES_UNREADABLE);
        Lbl('Confirmation :', WizX + 10, 126, 160);
        Dummy := Entry(idE0 + 2, '', WizX + 170, 126, 200, ES_UNREADABLE);
        Lbl('Port TCP :', WizX + 10, 154, 160); Dummy := Entry(idE0 + 3, IStr(SshPort), WizX + 170, 154, 70, 0);
        Lbl('(22 par d'#130'faut)', WizX + 250, 154, 190);
        Y := 186;
        If JContent = CtWeb Then
        Begin
          Lbl('Serveur Web seulement : pas de Serveur SSH (il d'#130'marre', WizX, Y, 440);
          Lbl('avec le bureau). Choisissez b) '#133' l'''#130'tape 3.', WizX, Y + 18, 440);
        End
        Else If JContent = CtAll Then
        Begin
          Lbl('Copie telle quelle du disque : le Serveur SSH et ses', WizX, Y, 440);
          Lbl('comptes sont ceux de cet ordinateur (SSHSRV).', WizX, Y + 18, 440);
        End
        Else If Not PExists(SrcRoot + 'SSHSRV.EXE') Then
          Lbl('SSHSRV.EXE introuvable dans ' + SrcRoot + '.', WizX, Y, 440)
        Else
        Begin
          Lbl('Le serveur d'#130'marre avec OS/2-0 (RUN=C:\SSHSRV.EXE) :', WizX, Y, 440);
          Lbl('CMD.EXE par ssh, toujours chiffr'#130' (curve25519, AES).', WizX, Y + 18, 440);
          Lbl('Le mot de passe n''est pas enregistr'#130' : seul un PBKDF2', WizX, Y + 36, 440);
          Lbl('sal'#130' va dans C:\SSHSRV\SSHSRV.USR du disque construit.', WizX, Y + 54, 440);
          Y := Y + 78;
          If SshHashOk Then
          Begin
            Lbl('Mot de passe d'#130'j'#133' choisi : laissez vide pour le garder.', WizX, Y, 440);
            Y := Y + 22;
          End;
          If JDest = DsAws Then
          Begin
            Lbl('AWS : ouvrez le port 22 dans le groupe de s'#130'curit'#130',', WizX, Y, 440);
            Lbl('pour votre adresse IP seulement ; ssh nom@IP publique.', WizX, Y + 18, 440);
            Lbl('Empreinte de la cl'#130' : journal C:\SSHSRV\SSHSRV.LOG.', WizX, Y + 36, 440);
          End
          Else If JDest = DsAli Then
          Begin
            Lbl('Alibaba Cloud : les cartes r'#130'seau d''ECS sont virtio, sans', WizX, Y, 440);
            Lbl('pilote dans OS/2-0 : pas de SSH sur ECS (console VNC).', WizX, Y + 18, 440);
          End;
        End;
        If (JContent <> CtSystem) Or Not PExists(SrcRoot + 'SSHSRV.EXE') Then
        Begin
          EnableId(idR0 + 6, False);
          RdpEnable(False);
        End
        Else RdpEnable(SshOn);
      End;
    6 :
      If JDest = DsFile Then
      Begin
        Lbl('Aucune connexion n'#130'cessaire : l''image est '#130'crite dans', WizX, 14, 440);
        Lbl(JFile, WizX + 10, 38, 430);
      End
      Else If JDest = DsUsb Then
      Begin
        Lbl('Cl'#130' USB qui recevra OS/2-0 (amor'#135'able) :', WizX, 10, 440);
        Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, WizX, 32, 440, 90, idList);
        FillUsb;
        If NUsbItem = 0 Then
        Begin
          Lbl('Aucune cl'#130' USB vue par le BIOS. Branchez-la, puis', WizX, 132, 440);
          Lbl('red'#130'marrez : le BIOS ne voit que les cl'#130's pr'#130'sentes', WizX, 150, 440);
          Lbl('au d'#130'marrage (OS/2-0 n''a pas de pilote USB).', WizX, 168, 440);
        End
        Else
        Begin
          Lbl('TOUT le contenu de la cl'#130' choisie sera effac'#130' :', WizX, 132, 440);
          Lbl('table des partitions, amorce d''OS/2-0, volume HPFS.', WizX, 150, 440);
          Lbl('Le reste de la cl'#130' (au-del'#133' de la taille) reste libre.', WizX, 168, 440);
        End;
        Lbl('D'#130'marrer : menu d''amor'#135'age du BIOS (F12, F11...),', WizX, 198, 440);
        Lbl('mode Legacy ou CSM. Le BIOS de VirtualBox ne voit pas', WizX, 216, 440);
        Lbl('les cl'#130's USB : faites-y une image RAW (.IMG) et', WizX, 234, 440);
        Lbl('copiez-la sur la cl'#130' avec Rufus, balenaEtcher ou dd.', WizX, 252, 440);
      End
      Else If JDest = DsVirt Then
      Begin
        Lbl('Machine virtuelle ajout'#130'e '#133' Virtualisation :', WizX, 14, 440);
        Lbl('Nom :', WizX, 46, 150); Dummy := Entry(idE0, VirtName, WizX + 150, 46, 290, 0);
        Lbl('M'#130'moire (Mo) :', WizX, 76, 150); Dummy := Entry(idE0 + 1, IStr(VirtMem), WizX + 150, 76, 80, 0);
        Lbl('16 '#133' 128 (64 conseill'#130's)', WizX + 240, 76, 200);
        Lbl('Disque :', WizX, 106, 150); Lbl(JFile, WizX + 150, 106, 290);
        Dummy := Ctl(WC_BUTTON, 'Ouvrir Virtualisation '#133' la fin', BS_AUTOCHECKBOX Or WS_TABSTOP, WizX, 140, 300, 20,
                     idR0 + 4);
        GrayBg(WinWindowFromID(DlgCl, idR0 + 4));
        If VirtOpen Then Dummy := WinSendMsg(WinWindowFromID(DlgCl, idR0 + 4), BM_SETCHECK, 1, 0);
        Lbl('Fichier .VBOX (format de VirtualBox) '#130'crit', WizX, 180, 440);
        Lbl(#133' c'#147't'#130' du disque ; type OS/2 Warp 3 ;', WizX, 198, 440);
        Lbl('amor'#135'age par le disque dur.', WizX, 216, 440);
      End
      Else If JDest = DsAli Then
      Begin
        Lbl('AccessKey RAM d''Alibaba Cloud (OSS et ECS) :', WizX, 8, 440);
        Y := 32;
        Lbl('R'#130'gion :', WizX, Y, 150); Dummy := Entry(idE0, AliRegion, WizX + 150, Y, 120, 0);
        Lbl('(ex. eu-central-1)', WizX + 280, Y, 160); Y := Y + 26;
        { fichier .csv de l'AccessKey (console RAM) : bouton ... pour le choisir }
        Lbl('Fichier .csv :', WizX, Y, 150);
        Dummy := Entry(idE0 + 6, AliKeysFile, WizX + 150, Y, 252, 0);
        Dummy := Btn(idKeyBrowse, '...', WizX + 408, Y - 3, 32, False); Y := Y + 26;
        Lbl('AccessKey ID :', WizX, Y, 150); Dummy := Entry(idE0 + 1, AliKeyId, WizX + 150, Y, 290, 0); Y := Y + 26;
        Lbl('AccessKey Secret :', WizX, Y, 150);
        Dummy := Entry(idE0 + 2, AliSecret, WizX + 150, Y, 290, ES_UNREADABLE); Y := Y + 26;
        Lbl('Seau OSS :', WizX, Y, 150); Dummy := Entry(idE0 + 3, AliBucket, WizX + 150, Y, 290, 0); Y := Y + 26;
        Lbl('Nom de l''image :', WizX, Y, 150);
        If JName = '' Then JName := DefaultName;
        Dummy := Entry(idE0 + 5, JName, WizX + 150, Y, 290, 0); Y := Y + 26;
        Lbl('Type d''instance :', WizX, Y, 150); Dummy := Entry(idE0 + 4, AliInstType, WizX + 150, Y, 290, 0);
        Y := Y + 26;
        Lbl('Architecture :', WizX, Y, 150);
        Dummy := Radio(idR0, 'x86_64', AliArch <> 'i386', True, WizX + 150, Y);
        Dummy := Radio(idR0 + 1, 'i386', AliArch = 'i386', False, WizX + 260, Y); Y := Y + 26;
        Dummy := Ctl(WC_BUTTON, 'Cr'#130'er ' + AliRoleDef + ' s''il manque', BS_AUTOCHECKBOX Or WS_TABSTOP Or WS_GROUP,
                     WizX, Y, 440, 20, idR0 + 7);
        GrayBg(WinWindowFromID(DlgCl, idR0 + 7));
        If AliRole Then Dummy := WinSendMsg(WinWindowFromID(DlgCl, idR0 + 7), BM_SETCHECK, 1, 0);
        Y := Y + 30;
        Dummy := Btn(idTestBtn, 'Tester la connexion', WizX, Y, 180, False);
        Dummy := Btn(idRamBtn, 'Droits RAM...', WizX + 190, Y, 130, False);
        Split55(TestMsg, S, Sec2);
        Dummy := LblId(idOk, S, WizX, Y + 30, 440);
        Dummy := LblId(idOk2, Sec2, WizX, Y + 48, 440);
        Lbl('Type d''instance facultatif (ex. ecs.t6-c1m1.large) :', WizX, Y + 72, 440);
        Lbl('vide, l''image est seulement import'#130'e. Le secret n''est', WizX, Y + 90, 440);
        Lbl('ni enregistr'#130' ni '#130'crit dans le journal (ACS3, OSS4).', WizX, Y + 108, 440);
      End
      Else If JDest = DsAws Then
      Begin
        Lbl('Cl'#130' d''acc'#138's IAM (droits EBS direct et EC2) :', WizX, 10, 440);
        Y := 38;
        Lbl('R'#130'gion :', WizX, Y, 150); Dummy := Entry(idE0, AwsRegion, WizX + 150, Y, 290, 0); Y := Y + 28;
        { fichier .csv des cles (console IAM) : bouton ... pour le choisir }
        Lbl('Fichier des cl'#130's :', WizX, Y, 150);
        Dummy := Entry(idE0 + 6, AwsKeysFile, WizX + 150, Y, 252, 0);
        Dummy := Btn(idKeyBrowse, '...', WizX + 408, Y - 3, 32, False); Y := Y + 28;
        Lbl('Cl'#130' d''acc'#138's :', WizX, Y, 150); Dummy := Entry(idE0 + 1, AwsKey, WizX + 150, Y, 290, 0); Y := Y + 28;
        Lbl('Cl'#130' secr'#138'te :', WizX, Y, 150);
        Dummy := Entry(idE0 + 2, AwsSecret, WizX + 150, Y, 290, ES_UNREADABLE); Y := Y + 28;
        Lbl('Jeton (facultatif) :', WizX, Y, 150);
        Dummy := Entry(idE0 + 3, '', WizX + 150, Y, 290, ES_UNREADABLE); Y := Y + 28;
        Lbl('Type de volume :', WizX, Y, 150); Dummy := Entry(idE0 + 4, AwsVolType, WizX + 150, Y, 100, 0); Y := Y + 28;
        Lbl('Nom de l''AMI :', WizX, Y, 150);
        If JName = '' Then JName := DefaultName;
        Dummy := Entry(idE0 + 5, JName, WizX + 150, Y, 290, 0); Y := Y + 36;
        Dummy := Btn(idTestBtn, 'Tester la connexion', WizX, Y, 180, False);
        Dummy := LblId(idOk, TestMsg, WizX, Y + 32, 440);
        Lbl('La cl'#130' secr'#138'te n''est ni enregistr'#130'e ni envoy'#130'e :', WizX, Y + 60, 440);
        Lbl('elle sert seulement '#133' signer (SigV4).', WizX, Y + 80, 440);
      End
      Else
      Begin
        Y := 8;
        Dummy := Radio(idR0, 'Cl'#130' d''API (tout automatique)', OciMode = 0, True, WizX, Y);
        Dummy := Radio(idR0 + 1, 'Utilisateur et jeton', OciMode = 1, False, WizX + 250, Y); Y := Y + 26;
        Lbl('R'#130'gion :', WizX, Y, 150); Dummy := Entry(idE0, OciRegion, WizX + 150, Y, 290, 0); Y := Y + 24;
        Lbl('Locataire (OCID) :', WizX, Y, 150); Dummy := Entry(idE0 + 1, OciTenancy, WizX + 150, Y, 290, 0); Y := Y + 24;
        Lbl('Utilisateur (OCID) :', WizX, Y, 150); Dummy := Entry(idE0 + 2, OciUser, WizX + 150, Y, 290, 0); Y := Y + 24;
        Lbl('Cl'#130' priv'#130'e (PEM) :', WizX, Y, 150); Dummy := Entry(idE0 + 3, OciKeyFile, WizX + 150, Y, 290, 0);
        Y := Y + 24;
        Lbl('Compartiment :', WizX, Y, 150); Dummy := Entry(idE0 + 4, OciCompartment, WizX + 150, Y, 290, 0); Y := Y + 24;
        Lbl('Espace de noms :', WizX, Y, 150); Dummy := Entry(idE0 + 5, OciNs, WizX + 150, Y, 290, 0); Y := Y + 24;
        Lbl('Seau :', WizX, Y, 150); Dummy := Entry(idE0 + 6, OciBucket, WizX + 150, Y, 290, 0); Y := Y + 24;
        Lbl('Nom d''utilisateur :', WizX, Y, 150); Dummy := Entry(idE0 + 7, OciUserName, WizX + 150, Y, 290, 0);
        Y := Y + 24;
        Lbl('Jeton d''auth. :', WizX, Y, 150);
        Dummy := Entry(idE0 + 8, OciToken, WizX + 150, Y, 290, ES_UNREADABLE); Y := Y + 24;
        Lbl('Nom de l''image :', WizX, Y, 150);
        If JName = '' Then JName := DefaultName;
        Dummy := Entry(idE0 + 9, JName, WizX + 150, Y, 290, 0); Y := Y + 28;
        Dummy := Btn(idTestBtn, 'Tester la connexion', WizX, Y, 180, False);
        Dummy := LblId(idOk, TestMsg, WizX + 190, Y + 3, 250);
      End;
    7 :
      Begin
        Lbl('R'#130'sum'#130' :', WizX, 6, 440);
        Lbl('- ' + Copy(DsName[JDest], 1, 50), WizX + 10, 22, 430);
        Lbl('- ' + CtName[JContent] + ', disque de ' + SizeStr(JSizeMb), WizX + 10, 38, 430);
        Lbl('- ' + Copy(Dests, 1, 52), WizX + 10, 54, 430);
        If RdpActive(JContent) Then S := 'activ'#130' (' + RdpUser + ', port ' + IStr(RdpPort) + ')'
        Else If JContent = CtAll Then S := 'celui du disque copi'#130
        Else S := 'd'#130'sactiv'#130;
        Lbl('- Bureau RDP : ' + Copy(S, 1, 38), WizX + 10, 70, 430);
        If (Not SshTouched) And (JDest = DsAws) Then SshOn := True;
        If SshActive(JContent) Then S := 'activ'#130' (' + SshUser + ', port ' + IStr(SshPort) + ')'
        Else If JContent = CtAll Then S := 'celui du disque copi'#130
        Else S := 'd'#130'sactiv'#130;
        Lbl('- Serveur SSH : ' + Copy(S, 1, 37), WizX + 10, 86, 430);
        Dummy := Btn(idGo, 'D'#130'marrer la migration', WizX, 104, 200, True);
        Dummy := Btn(idStop, 'Annuler la migration', WizX + 210, 104, 200, False);
        { barre de progression (PaintDlg) en 134-154, etat en 162, puis
          les boutons du journal et sa liste }
        Dummy := LblId(idOk, '', WizX, 162, 440);
        Dummy := Btn(idLogCopy, 'Copier le journal', WizX, 188, 200, False);
        Dummy := Btn(idLogSave, 'Enregistrer le journal...', WizX + 210, 188, 200, False);
        Dummy := Ctl(WC_LISTBOX, '', 0, WizX, 222, 440, WizH - 268, idLog);
        EnableId(idGo, Not JRunning);
        EnableId(idStop, JRunning);
      End;
  End;
  WizButtons;
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

{ lire la page courante ; rend Faux (message) si une valeur est mauvaise }
Function WizRead : Boolean;
Var V, K : LongInt; S : String;
Begin
  WizRead := False;
  Case WizPage Of
    1 :
      Begin
        If Checked(idR0 + 1) Then JDest := DsAws Else If Checked(idR0 + 2) Then JDest := DsOci
        Else If Checked(idR0 + 3) Then JDest := DsVirt Else If Checked(idR0 + 4) Then JDest := DsUsb
        Else If Checked(idR0 + 5) Then JDest := DsAli
        Else JDest := DsFile;
        K := WinSendMsg(WinWindowFromID(DlgCl, idList), LM_QUERYSELECTION, -1, 0);
        If (K >= 0) And (K < NFormats) Then JFormat := K;
        JFile := CtlText(idE0);
        If (JDest = DsVirt) And Not VirtFormatOk(JFormat) Then
        Begin
          Dummy := Ask('Virtualisation lit les images RAW/IMG, VHD (fixe ou dynamique) et VDI : choisissez l''un ' +
                       'de ces formats (VDI dynamique conseill'#130').', 'Destination', MB_OK Or MB_ICONERROR);
          Exit;
        End;
        If (JDest = DsFile) Or (JDest = DsVirt) Then
        Begin
          FixExt;
          If (Length(JFile) < 4) Or (JFile[2] <> ':') Then
          Begin
            Dummy := Ask('Indiquez le chemin complet du fichier d''image (par exemple D:\OS2-0.VDI).', 'Destination',
                         MB_OK Or MB_ICONERROR);
            Exit;
          End;
        End;
      End;
    2 :
      Begin
        { nombre, avec une unite au besoin (100M, 100 Mo, 2G, 2 Go) ; sans
          unite, celle du bouton coche }
        S := UpStr(CtlText(idE0));
        K := 0;
        While (Length(S) > 0) And (S[Length(S)] In ['O', 'B', ' ']) Do S := Copy(S, 1, Length(S) - 1);
        If (Length(S) > 0) And (S[Length(S)] = 'M') Then K := 1
        Else If (Length(S) > 0) And (S[Length(S)] = 'G') Then K := 2;
        If K > 0 Then S := Copy(S, 1, Length(S) - 1);
        V := SVal(S, -1);
        If V <= 0 Then
        Begin
          Dummy := Ask('Indiquez la taille par un nombre entier, en Mo ou en Go (par exemple 512 Mo ou 2 Go).',
                       'Taille', MB_OK Or MB_ICONERROR);
          Exit;
        End;
        If (K = 0) And Checked(idR0 + 1) Then
        Begin
          { Go coche avec un nombre qui ne peut etre que des Mo (100 Go et plus
            depasse le maximum) : proposer des Mo }
          If (V > MaxSizeMb Div 1024) And (V >= 64) And (V <= MaxSizeMb) Then
          Begin
            If Ask(IStr(V) + ' Go d'#130'passe 64 Go. Vouliez-vous dire ' + IStr(V) + ' Mo ?',
                   'Taille', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
            K := 1;
          End
          Else K := 2;
        End;
        If K = 2 Then V := V * 1024;
        If (V < 64) Or (V > MaxSizeMb) Then
        Begin
          If V < 64 Then
            Dummy := Ask(IStr(V) + ' Mo est trop petit : la taille doit aller de 64 Mo '#133' 64 Go.', 'Taille',
                         MB_OK Or MB_ICONERROR)
          Else
            Dummy := Ask(IStr(V Div 1024) + ' Go est trop grand : la taille doit aller de 64 Mo '#133' 64 Go.', 'Taille',
                         MB_OK Or MB_ICONERROR);
          Exit;
        End;
        JSizeMb := V;
      End;
    3 :
      Begin
        If Checked(idR0) Then JContent := CtAll Else If Checked(idR0 + 2) Then JContent := CtWeb Else JContent := CtSystem;
        If (JContent = CtAll) And (JSizeMb < SuggestMb(CtAll)) Then
        Begin
          Dummy := Ask('Pour copier tout le disque, la taille doit '#136'tre d''au moins ' + SizeStr(SuggestMb(CtAll)) +
                       ' (fin des partitions). La taille est ajust'#130'e.', 'Contenu', MB_OK Or MB_ICONINFO);
          JSizeMb := SuggestMb(CtAll);
        End;
        If (JContent = CtAll) And Not PBootFromDisk Then
        Begin
          Dummy := Ask('OS/2-0 a d'#130'marr'#130' du CD-ROM : il n''y a pas de disque '#133' copier tel quel. Choisissez b) ou c).',
                       'Contenu', MB_OK Or MB_ICONERROR);
          Exit;
        End;
      End;
    4 :
      If (JContent = CtSystem) And PExists(SrcRoot + 'RDPSRV.EXE') Then
      Begin
        RdpTouched := True;
        RdpOn := Checked(idR0 + 5);
        S := CtlText(idE0);
        If RdpUserOk(S) Then RdpUser := S;
        If RdpOn And Not WizQuiet Then
        Begin
          If Not RdpUserOk(S) Then
          Begin
            Dummy := Ask('Nom d''utilisateur invalide : 1 '#133' 20 caract'#138'res, espaces permis, sans accents ni ' +
                         '" / \ [ ] : ; | = , + * ? < > @.', 'Bureau '#133' distance', MB_OK Or MB_ICONERROR);
            Exit;
          End;
          V := SVal(CtlText(idE0 + 3), -1);
          If (V < 1) Or (V > 65535) Then
          Begin
            Dummy := Ask('Le port TCP va de 1 '#133' 65535 (3389 par d'#130'faut).', 'Bureau '#133' distance',
                         MB_OK Or MB_ICONERROR);
            Exit;
          End;
          RdpPort := V;
          S := CtlRaw(idE0 + 1);
          If Not ((S = '') And (CtlRaw(idE0 + 2) = '') And RdpHashOk) Then
          Begin
            If S <> CtlRaw(idE0 + 2) Then
            Begin
              S := '';
              Dummy := Ask('Les deux mots de passe ne sont pas identiques.', 'Bureau '#133' distance',
                           MB_OK Or MB_ICONERROR);
              Exit;
            End;
            If RdpPwProblem(S) <> '' Then
            Begin
              Dummy := Ask(RdpPwProblem(S) + ' (comme pour RDPSRV)', 'Bureau '#133' distance', MB_OK Or MB_ICONERROR);
              S := '';
              Exit;
            End;
            RdpNtHash(S, RdpHash);
            RdpHashOk := True;
            S := '';
          End;
        End;
      End;
    5 :
      If (JContent = CtSystem) And PExists(SrcRoot + 'SSHSRV.EXE') Then
      Begin
        SshTouched := True;
        SshOn := Checked(idR0 + 6);
        S := CtlText(idE0);
        If SshUserOk(S) Then SshUser := S;
        If SshOn And Not WizQuiet Then
        Begin
          If Not SshUserOk(S) Then
          Begin
            Dummy := Ask('Nom d''utilisateur invalide : 1 '#133' 32 caract'#138'res, lettres sans accents, chiffres, . _ - ' +
                         '(commence par une lettre ou un chiffre).', 'Serveur SSH', MB_OK Or MB_ICONERROR);
            Exit;
          End;
          V := SVal(CtlText(idE0 + 3), -1);
          If (V < 1) Or (V > 65535) Then
          Begin
            Dummy := Ask('Le port TCP va de 1 '#133' 65535 (22 par d'#130'faut).', 'Serveur SSH', MB_OK Or MB_ICONERROR);
            Exit;
          End;
          If (V = RdpPort) And RdpActive(JContent) Then
          Begin
            Dummy := Ask('Le port ' + IStr(V) + ' est d'#130'j'#133' celui du Bureau '#133' distance.', 'Serveur SSH',
                         MB_OK Or MB_ICONERROR);
            Exit;
          End;
          SshPort := V;
          S := CtlRaw(idE0 + 1);
          If Not ((S = '') And (CtlRaw(idE0 + 2) = '') And SshHashOk) Then
          Begin
            If S <> CtlRaw(idE0 + 2) Then
            Begin
              S := '';
              Dummy := Ask('Les deux mots de passe ne sont pas identiques.', 'Serveur SSH', MB_OK Or MB_ICONERROR);
              Exit;
            End;
            If RdpPwProblem(S) <> '' Then
            Begin
              Dummy := Ask(RdpPwProblem(S) + ' (comme pour SSHSRV)', 'Serveur SSH', MB_OK Or MB_ICONERROR);
              S := '';
              Exit;
            End;
            SshSetPassword(S);
            S := '';
          End;
        End;
      End;
    6 :
      If JDest = DsUsb Then
      Begin
        K := WinSendMsg(WinWindowFromID(DlgCl, idList), LM_QUERYSELECTION, -1, 0);
        If (K < 0) Or (K >= NUsbItem) Then
        Begin
          If NUsbItem = 0 Then
            Dummy := Ask('Aucune cl'#130' USB vue par le BIOS : branchez-la et red'#130'marrez l''ordinateur (le BIOS ne voit que ' +
                         'les cl'#130's pr'#130'sentes au d'#130'marrage).', 'Cl'#130' USB', MB_OK Or MB_ICONERROR)
          Else Dummy := Ask('Choisissez la cl'#130' USB dans la liste.', 'Cl'#130' USB', MB_OK Or MB_ICONERROR);
          Exit;
        End;
        If Not UsbOk(UsbItem[K]) Then
        Begin
          Dummy := Ask('OS/2-0 a d'#130'marr'#130' de ce disque : il ne peut pas '#136'tre effac'#130'.', 'Cl'#130' USB',
                       MB_OK Or MB_ICONERROR);
          Exit;
        End;
        JUsb := UsbItem[K];
        V := PDiskInfo(JUsb, S) Div 2048;
        If V < JSizeMb Then
        Begin
          Dummy := Ask('La cl'#130' fait ' + SizeStr(V) + ', moins que la taille choisie (' + SizeStr(JSizeMb) +
                       ') : la taille devient ' + SizeStr(V) + '.', 'Cl'#130' USB', MB_OK Or MB_ICONINFO);
          JSizeMb := V;
        End;
      End
      Else If JDest = DsVirt Then
      Begin
        VirtName := Copy(CtlText(idE0), 1, 60);
        If VirtName = '' Then VirtName := 'OS2-0 (migration)';
        V := SVal(CtlText(idE0 + 1), -1);
        If (V < 16) Or (V > 128) Then
        Begin
          Dummy := Ask('La m'#130'moire de la machine va de 16 '#133' 128 Mo.', 'Virtualisation', MB_OK Or MB_ICONERROR);
          Exit;
        End;
        VirtMem := V;
        VirtOpen := Checked(idR0 + 4);
      End
      Else If JDest = DsAli Then
      Begin
        AliRead;
        { cles vides et fichier .csv indique : les lire }
        If (AliKeysFile <> '') And ((AliKeyId = '') Or (AliSecret = '')) Then
          If Not AliLoadCsv(AliKeysFile, AliKeyId, AliSecret, S) Then
          Begin
            Dummy := Ask(S, 'Fichier AccessKey d''Alibaba Cloud', MB_OK Or MB_ICONERROR);
            Exit;
          End;
        If Not WizQuiet Then
        Begin
          If Not AliRegionOk(AliRegion) Then
          Begin
            Dummy := Ask('R'#130'gion invalide : minuscules, chiffres et tirets (us-east-1, eu-central-1, ap-southeast-1, ' +
                         'cn-hongkong...).', 'Alibaba Cloud', MB_OK Or MB_ICONERROR);
            Exit;
          End;
          If (AliKeyId <> '') And Not AliKeyLike(AliKeyId) And (Copy(AliKeyId, 1, 4) <> 'STS.') Then
            If Ask('L''AccessKey ID ne ressemble pas '#133' ceux d''Alibaba Cloud (LTAI..., ou STS.... avec un jeton). ' +
                   'Continuer quand m'#136'me ?', 'Alibaba Cloud', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
          If (AliBucket <> '') And Not AliBucketOk(AliBucket) Then
          Begin
            Dummy := Ask('Nom de seau OSS invalide : 3 '#133' 63 caract'#138'res, minuscules, chiffres et tirets, sans tiret ' +
                         'au d'#130'but ni '#133' la fin.', 'Alibaba Cloud', MB_OK Or MB_ICONERROR);
            Exit;
          End;
        End;
      End
      Else If JDest = DsAws Then
      Begin
        AwsRegion := LoStr(CtlText(idE0)); AwsKey := CtlText(idE0 + 1); AwsSecret := CtlText(idE0 + 2);
        { cles vides et fichier .csv indique : les lire }
        AwsKeysFile := CtlText(idE0 + 6);
        If (AwsKeysFile <> '') And ((AwsKey = '') Or (AwsSecret = '')) Then
          If Not AwsLoadCsv(AwsKeysFile, AwsKey, AwsSecret, S) Then
          Begin
            Dummy := Ask(S, 'Fichier des cl'#130's AWS', MB_OK Or MB_ICONERROR);
            Exit;
          End;
        CtlTextBuf(idE0 + 3, AwsTok);
        S := LoStr(CtlText(idE0 + 4));
        If S <> '' Then AwsVolType := S;
        JName := CtlText(idE0 + 5);
      End
      Else If JDest = DsOci Then
      Begin
        If Checked(idR0 + 1) Then OciMode := 1 Else OciMode := 0;
        OciRegion := LoStr(CtlText(idE0)); OciTenancy := CtlText(idE0 + 1); OciUser := CtlText(idE0 + 2);
        OciKeyFile := CtlText(idE0 + 3); OciCompartment := CtlText(idE0 + 4); OciNs := CtlText(idE0 + 5);
        OciBucket := CtlText(idE0 + 6); OciUserName := CtlText(idE0 + 7); OciToken := CtlText(idE0 + 8);
        JName := CtlText(idE0 + 9);
        OciFinger := '';
      End;
  End;
  WizRead := True;
End;

Procedure OpenWizard;
Begin
  If JSizeMb = 0 Then JSizeMb := SuggestMb(JContent);
  TestMsg := '';
  If JRunning Then WizPage := 7 Else WizPage := 1;
  FbMode := False;
  DlgOpen(10, 'Assistant de migration', WizW, WizH);
  WizShow;
End;

Procedure WizGo(Delta : LongInt);
Begin
  If (Delta > 0) And Not WizRead Then Exit;
  If Delta < 0 Then
  Begin
    WizQuiet := True;
    Dummy := Ord(WizRead);
    WizQuiet := False;
  End;
  WizPage := WizPage + Delta;
  If WizPage < 1 Then WizPage := 1;
  If WizPage > 7 Then WizPage := 7;
  WizShow;
End;

{ mise a jour de la page 5 (minuterie) }
Procedure WizTick;
Var H : LongInt;
Begin
  If (DlgKind <> 10) Or (WizPage <> 7) Or FbMode Then Exit;
  { message du journal (copie, enregistrement) laisse 4 s }
  If (LogNote <> '') And (PTicks - LogNoteT < 4000) Then
  Else If JRunning Then SetCtl(idOk, Copy(ProgText, 1, 60))
  Else If JDone And JOk Then SetCtl(idOk, 'Termin'#130' : ' + Copy(JResult, 1, 48))
  Else If JDone And JobCancel Then SetCtl(idOk, 'Migration annul'#130'e.')
  Else If JDone Then SetCtl(idOk, #144'chec : voir le journal.');
  H := WinWindowFromID(DlgCl, idLog);
  While WizLogSeen < LogCount Do
  Begin
    Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(Copy(LogLines[(LogHead + WizLogSeen) Mod LogMax], 1, 100)));
    Inc(WizLogSeen);
  End;
  If WizLogSeen > 0 Then Dummy := WinSendMsg(H, LM_SETTOPINDEX, MaxI(0, WizLogSeen - 8), 0);
  EnableId(idGo, Not JRunning);
  EnableId(idStop, JRunning);
  EnableId(idBack, Not JRunning);
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure PaintDlg(H : LongInt);
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  PaintH := Rc[3];
  Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
  If DlgKind = 10 Then
  Begin
    { colonne des etapes, a la maniere de l'installation d'OS/2 }
    Bar(Hps, 0, 0, WizX - 14, PaintH, ClrTeal);
    Txt(Hps, 10, 12, 'Migration', ClrWhite);
    For K := 1 To 7 Do
    Begin
      If K = WizPage Then Bar(Hps, 4, 34 + K * 30 - 4, WizX - 18, 34 + K * 30 + 20, ClrNavy);
      If K < WizPage Then Txt(Hps, 10, 34 + K * 30, IStr(K) + '. ' + Copy(StepName[K], 1, 13), $C0FFC0)
      Else Txt(Hps, 10, 34 + K * 30, IStr(K) + '. ' + Copy(StepName[K], 1, 13), ClrWhite);
    End;
    Txt(Hps, 10, PaintH - 30, 'OS/2-0', ClrWhite);
    If (WizPage = 7) And (JRunning Or JDone) And Not FbMode Then ProgBar(Hps, WizX, 134, WizX + 440, 154, ProgDone, ProgTot);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ --- "Choisir un fichier" (bouton ... du fichier des cles d'acces AWS) :
  la page de l'assistant devient un explorateur (unites, dossiers, fichiers
  .csv ou tous) ; double-clic ou Entree ouvre un dossier ; Ouvrir lit les
  cles du fichier choisi et revient a la page AWS. Dans l'assistant meme,
  pas de seconde fenetre (la fenetre principale, redessinee par sa
  minuterie, passait devant l'assistant). --- }
Const
  idKeyBrowse = 209; idFbList = 290; idFbName = 291; idFbDir = 292; idFbAll = 293; idFbOk = 294;
  idFbCancel = 295;
  LN_ENTER = 2;

Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';

Var
  FbN : LongInt;
  FbDir, FbRes : String;
  FbItem : Array[0..511] Of String[80];

Procedure FbAdd(S : String);
Begin
  If FbN > 511 Then Exit;
  FbItem[FbN] := Copy(S, 1, 80);
  Inc(FbN);
End;

Procedure FbFill;
Var F : TFindRec; Pass, K, Dk, Map : LongInt; Ok, All : Boolean; E : String;
Begin
  FbN := 0;
  All := Checked(idFbAll);
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 0 To 1 Do
  Begin
    Ok := PFindFirst(FbDir + '*', F);
    While Ok Do
    Begin
      If (F.Name <> '.') And (F.Name <> '..') And (F.Name <> '') And (Length(F.Name) <= 78) Then
      Begin
        E := UpStr(Copy(F.Name, Length(F.Name) - 3, 4));
        If (Pass = 0) And ((F.Attr And $10) <> 0) Then FbAdd('[' + F.Name + ']')
        Else If (Pass = 1) And ((F.Attr And $10) = 0) And
                (All Or (((FbPurpose = 0) Or (FbPurpose = 5)) And (E = '.CSV')) Or
                 ((FbPurpose = 1) And ((E = '.TXT') Or (E = '.LOG'))) Or
                 ((FbPurpose >= 2) And (FbPurpose <= 4) And ((E = 'JSON') Or (E = '.TXT')))) Then
          FbAdd(F.Name);
      End;
      Ok := PFindNext(F);
    End;
    PFindClose(F);
  End;
  Dk := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Dk), LongInt(@Map));
  For K := 0 To 25 Do
    If (Map And (1 Shl K)) <> 0 Then FbAdd('<' + Chr(65 + K) + ':>');
  Dummy := WinSendMsg(WinWindowFromID(DlgCl, idFbList), LM_DELETEALL, 0, 0);
  For K := 0 To FbN - 1 Do Dummy := WinSendMsg(WinWindowFromID(DlgCl, idFbList), LM_INSERTITEM, -1, Z(FbItem[K]));
  SetCtl(idFbDir, 'Dossier : ' + FbDir);
End;

{ controles du mode "Choisir un fichier" (appele par WizShow) }
Procedure FbShow;
Begin
  If (FbPurpose >= 1) And (FbPurpose <= 4) Then
  Begin
    Case FbPurpose Of
      1 : Lbl('Enregistrer le journal (texte) sous :', WizX, 10, 440);
      2 : Lbl(#144'crire le fichier de droits JSON d''AWS (IAM) sous :', WizX, 10, 440);
      4 : Lbl(#144'crire la strat'#130'gie RAM d''Alibaba Cloud (JSON) sous :', WizX, 10, 440);
    Else
      Lbl(#144'crire la strat'#130'gie d''Oracle Cloud (OCI) sous :', WizX, 10, 440);
    End;
    Dummy := LblId(idFbDir, 'Dossier : ', WizX, 34, 440);
    Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, WizX, 58, 440, 210, idFbList);
    Lbl('Nom du fichier :', WizX, 280, 130);
    Case FbPurpose Of
      1 : Dummy := Entry(idFbName, 'MIGTOOLS-JOURNAL.TXT', WizX + 130, 280, 310, 0);
      2 : Dummy := Entry(idFbName, 'OS2MIGRATION-AWS-IAM.JSON', WizX + 130, 280, 310, 0);
      4 : Dummy := Entry(idFbName, 'OS2MIGRATION-ALIBABA-RAM.JSON', WizX + 130, 280, 310, 0);
    Else
      Dummy := Entry(idFbName, 'OS2MIGRATION-OCI-POLICY.JSON', WizX + 130, 280, 310, 0);
    End;
    If FbPurpose = 1 Then
      Dummy := Ctl(WC_BUTTON, 'Tous les fichiers (sinon .txt et .log)', BS_AUTOCHECKBOX Or WS_TABSTOP, WizX, 310, 340, 20,
                   idFbAll)
    Else
      Dummy := Ctl(WC_BUTTON, 'Tous les fichiers (sinon .json et .txt)', BS_AUTOCHECKBOX Or WS_TABSTOP, WizX, 310, 340, 20,
                   idFbAll);
    If FbPurpose = 3 Then
      Lbl('.json : tableau pour la CLI OCI ; .txt : une instruction par ligne.', WizX, 340, 440);
    GrayBg(WinWindowFromID(DlgCl, idFbAll));
    Dummy := Btn(idFbOk, 'Enregistrer', WizX, WizH - 36, 120, True);
    Dummy := Btn(idFbCancel, 'Annuler', WizX + 130, WizH - 36, 120, False);
    FbFill;
    Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idFbName));
    Exit;
  End;
  If FbPurpose = 5 Then Lbl('Choisir le fichier AccessKey (.csv de la console RAM) :', WizX, 10, 440)
  Else Lbl('Choisir le fichier des cl'#130's d''acc'#138's AWS (.csv) :', WizX, 10, 440);
  Dummy := LblId(idFbDir, 'Dossier : ', WizX, 34, 440);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, WizX, 58, 440, 210, idFbList);
  Lbl('Nom du fichier :', WizX, 280, 130);
  Dummy := Entry(idFbName, '', WizX + 130, 280, 310, 0);
  Dummy := Ctl(WC_BUTTON, 'Tous les fichiers (sinon .csv)', BS_AUTOCHECKBOX Or WS_TABSTOP, WizX, 310, 300, 20, idFbAll);
  GrayBg(WinWindowFromID(DlgCl, idFbAll));
  Dummy := Btn(idFbOk, 'Ouvrir', WizX, WizH - 36, 120, True);
  Dummy := Btn(idFbCancel, 'Annuler', WizX + 130, WizH - 36, 120, False);
  FbFill;
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idFbList));
End;

{ cles d'acces lues dans le fichier .csv de la page AWS : AwsKey,
  AwsSecret et TestMsg avant la reconstruction de la page (les champs sont
  crees avec leur texte) ; rend le texte de l'erreur, ou '' }
Function AwsKeysFromFile : String;
Var K, Sc, E : String;
Begin
  AwsKeysFromFile := '';
  If AwsLoadCsv(AwsKeysFile, K, Sc, E) Then
  Begin
    AwsKey := K; AwsSecret := Sc;
    TestMsg := 'Cl'#130's lues : ' + Copy(K, 1, 4) + '...' + Copy(K, Length(K) - 3, 4) + ' (cl'#130' secr'#138'te masqu'#130'e).';
  End
  Else AwsKeysFromFile := E;
  K := ''; Sc := ''; E := '';
End;

{ bouton ... : garder les valeurs de la page AWS, puis le mode fichier }
Procedure FbStart;
Var S : String;
Begin
  AwsRegion := LoStr(CtlText(idE0)); AwsKey := CtlText(idE0 + 1); AwsSecret := CtlText(idE0 + 2);
  CtlTextBuf(idE0 + 3, AwsTok);
  S := LoStr(CtlText(idE0 + 4));
  If S <> '' Then AwsVolType := S;
  JName := CtlText(idE0 + 5);
  AwsKeysFile := CtlText(idE0 + 6);
  FbPurpose := 0;
  { dossier de depart : celui du fichier deja indique, sinon C:\ }
  FbDir := 'C:\';
  S := AwsKeysFile;
  While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
  If (Length(S) >= 3) And (S[2] = ':') Then FbDir := S;
  FbMode := True;
  WizShow;
End;

{ fichier .csv de l'AccessKey d'Alibaba Cloud (page Alibaba) : rend le
  texte de l'erreur, ou '' }
Function AliKeysFromFile : String;
Var K, Sc, E : String;
Begin
  AliKeysFromFile := '';
  If AliLoadCsv(AliKeysFile, K, Sc, E) Then
  Begin
    AliKeyId := K; AliSecret := Sc;
    TestMsg := 'AccessKey lue : ' + AliMask(K) + ' (secret masqu'#130').';
  End
  Else AliKeysFromFile := E;
  K := ''; Sc := ''; E := '';
End;

{ bouton ... de la page Alibaba : garder ses valeurs, puis le mode fichier }
Procedure AliFbStart;
Var S : String;
Begin
  AliRead;
  FbPurpose := 5;
  FbDir := 'C:\';
  S := AliKeysFile;
  While (S <> '') And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
  If (Length(S) >= 3) And (S[2] = ':') Then FbDir := S;
  FbMode := True;
  WizShow;
End;

{ fin du mode fichier : Ok vrai = Ouvrir }
Procedure LogTell(Msg : String); Forward;

Procedure PolicyDone(Purpose : LongInt; Const Name : String); Forward;

Procedure FbEnd(Ok : Boolean);
Var E : String; Fm, Wrote : Boolean; Pol : TBuf; Pu : LongInt;
Begin
  If (FbPurpose >= 1) And (FbPurpose <= 4) Then
  Begin
    { enregistrer : le journal (1), les droits JSON d'AWS (2), la strategie
      d'Oracle Cloud (3), la strategie RAM d'Alibaba Cloud (4) }
    If Ok Then
    Begin
      If PExists(FbRes) Then
        If Ask('Le fichier ' + Copy(FbRes, 1, 120) + ' existe d'#130'j'#133'. Le remplacer ?', 'Enregistrer',
               MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
      BufInit(Pol);
      If FbPurpose = 2 Then AwsPolicyJson(Pol)
      Else If FbPurpose = 4 Then AliPolicyJson(Pol)
      Else If FbPurpose = 3 Then OciPolicy(Pol, UpStr(Copy(FbRes, Length(FbRes) - 3, 4)) <> '.TXT');
      If FbPurpose = 1 Then Wrote := WriteFileBuf(FbRes, LogAll.P, LogAll.Len)
      Else Wrote := WriteFileBuf(FbRes, Pol.P, Pol.Len);
      BufFree(Pol);
      If Not Wrote Then
      Begin
        Dummy := Ask('Impossible d'''#130'crire ' + Copy(FbRes, 1, 120) + ' (unit'#130', dossier ou nom ?).',
                     'Enregistrer', MB_OK Or MB_ICONERROR);
        Exit;
      End;
      LogSaveDir := FbRes;
      While (LogSaveDir <> '') And (LogSaveDir[Length(LogSaveDir)] <> '\') Do Delete(LogSaveDir, Length(LogSaveDir), 1);
    End;
    Pu := FbPurpose;
    FbMode := False; FbPurpose := 0;
    Fm := FbFromMain; FbFromMain := False;
    If Fm Then DlgClose
    Else
    Begin
      WizShow;
      Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idLogSave));
    End;
    If Ok And (Pu = 1) Then LogTell('Journal enregistr'#130' : ' + FbRes)
    Else If Ok Then PolicyDone(Pu, FbRes);
    Exit;
  End;
  FbMode := False;
  Pu := FbPurpose; FbPurpose := 0;
  E := '';
  If Ok And (Pu = 5) Then
  Begin
    AliKeysFile := FbRes;
    E := AliKeysFromFile;
  End
  Else If Ok Then
  Begin
    AwsKeysFile := FbRes;
    E := AwsKeysFromFile;
  End;
  WizShow;
  { le focus sur un controle de la page (la liste detruite le laissait a
    l'assistant lui-meme, que PM redessinait alors sans fin) }
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 6));
  If (E <> '') And (Pu = 5) Then Dummy := Ask(E, 'Fichier AccessKey d''Alibaba Cloud', MB_OK Or MB_ICONERROR)
  Else If E <> '' Then Dummy := Ask(E, 'Fichier des cl'#130's AWS', MB_OK Or MB_ICONERROR);
End;

Procedure FbAccept;
Var S : String;
Begin
  S := CtlText(idFbName);
  If S = '' Then Exit;
  If (Pos(':', S) = 0) And (Copy(S, 1, 1) <> '\') Then S := FbDir + S;
  FbRes := S;
  FbEnd(True);
End;

Procedure FbPick(Enter : Boolean);
Var I : LongInt; S : String;
Begin
  I := WinSendMsg(WinWindowFromID(DlgCl, idFbList), LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= FbN) Then Exit;
  S := FbItem[I];
  If S[1] = '<' Then
  Begin
    If Enter Then
    Begin
      FbDir := Copy(S, 2, 2) + '\';
      FbFill;
    End;
  End
  Else If S[1] = '[' Then
  Begin
    If Enter Then
    Begin
      S := Copy(S, 2, Length(S) - 2);
      If S = '..' Then
      Begin
        Delete(FbDir, Length(FbDir), 1);
        While (Length(FbDir) > 0) And (FbDir[Length(FbDir)] <> '\') Do Delete(FbDir, Length(FbDir), 1);
      End
      Else FbDir := FbDir + S + '\';
      FbFill;
    End;
  End
  Else
  Begin
    SetCtl(idFbName, S);
    If Enter Then FbAccept;
  End;
End;

{ --- journal : presse-papiers, enregistrement, menu contextuel --- }

Const
  ClipMax = 32000;              { presse-papiers de PMWIN : 32 Ko de texte au plus }

{ message bref : sous les boutons de l'assistant (page 5), sinon dans le
  titre du cadre Journal de la fenetre principale (5 s) }
Procedure LogTell(Msg : String);
Begin
  LogNote := Msg;
  LogNoteT := PTicks;
  If (DlgKind = 10) And (WizPage = 7) And Not FbMode Then SetCtl(idOk, Copy(Msg, 1, 54));
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

{ texte (CF_TEXT) dans le presse-papiers : PMWIN en garde une copie }
Function ClipPut(P : PBytes; N : LongInt) : Boolean;
Var T : PBytes; Ok : Boolean;
Begin
  ClipPut := False;
  If N < 0 Then Exit;
  GetMem(T, N + 1);
  If T = Nil Then Exit;
  If N > 0 Then Move(P^[0], T^[0], N);
  T^[N] := 0;
  Ok := False;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Ok := WinSetClipbrdData(Hab, LongInt(T), 1, $400) <> 0;
    Dummy := WinCloseClipbrd(Hab);
  End;
  FreeMem(T, N + 1);
  ClipPut := Ok;
End;

{ une entree du journal (ligne affichee K) }
Procedure LogCopyLine(K : LongInt);
Var S : String;
Begin
  S := LogEntry(K);
  If S = '' Then Exit;
  If ClipPut(@S[1], Length(S)) Then LogTell('Ligne copi'#130'e dans le presse-papiers.')
  Else LogTell('Presse-papiers indisponible.');
End;

{ tout le journal de la session (les 32 derniers Ko s'il est plus long) }
Procedure LogCopyAll;
Var A : LongInt;
Begin
  If LogAll.Len = 0 Then
  Begin
    LogTell('Le journal est vide.');
    Exit;
  End;
  A := 0;
  If LogAll.Len > ClipMax Then
  Begin
    A := LogAll.Len - ClipMax;
    While (A < LogAll.Len) And (LogAll.P^[A - 1] <> 10) Do Inc(A);
  End;
  If Not ClipPut(@LogAll.P^[A], LogAll.Len - A) Then LogTell('Presse-papiers indisponible.')
  Else If A > 0 Then LogTell('Fin du journal copi'#130'e (32 Ko) ; tout : Enregistrer le journal.')
  Else LogTell('Journal copi'#130' dans le presse-papiers.');
End;

{ Enregistrer le journal : page de choix du fichier de l'assistant ; depuis
  la fenetre principale, une boite pour cela seulement }
Procedure SaveStart(Purpose : LongInt; FromMain : Boolean);
Begin
  If FromMain And (DlgFr <> 0) Then Exit;
  FbPurpose := Purpose;
  FbFromMain := FromMain;
  If LogSaveDir = '' Then LogSaveDir := 'C:\';
  FbDir := LogSaveDir;
  FbMode := True;
  If FromMain Then
  Begin
    WizPage := 7;
    Case Purpose Of
      1 : DlgOpen(10, 'Enregistrer le journal', WizW, WizH);
      2 : DlgOpen(10, 'Droits JSON d''AWS', WizW, WizH);
      4 : DlgOpen(10, 'Strat'#130'gie RAM d''Alibaba Cloud', WizW, WizH);
    Else
      DlgOpen(10, 'Strat'#130'gie d''Oracle Cloud', WizW, WizH);
    End;
  End;
  WizShow;
End;

Procedure LogSaveStart(FromMain : Boolean);
Begin
  If LogAll.Len = 0 Then
  Begin
    LogTell('Le journal est vide.');
    Exit;
  End;
  SaveStart(1, FromMain);
End;

{ fichier de droits ecrit : ou le donner a AWS ou a Oracle Cloud }
Procedure PolicyDone(Purpose : LongInt; Const Name : String);
Var B : TBuf;
Begin
  BufInit(B);
  If Purpose = 2 Then
  Begin
    LogTell('Droits JSON d''AWS '#130'crits : ' + Name);
    BufAdd(B, 'Fichier de droits JSON d''AWS '#130'crit :'#10'  ' + Name + #10#10);
    BufAdd(B, 'Console AWS (compte administrateur) : IAM -> Utilisateurs -> l''utilisateur de la cl'#130' d''acc'#138's ');
    BufAdd(B, '-> Autorisations -> Ajouter des autorisations -> Cr'#130'er une strat'#130'gie en ligne -> JSON : coller le ');
    BufAdd(B, 'contenu du fichier, Suivant, nommer (OS2-0-Migration), Cr'#130'er.'#10#10);
    BufAdd(B, 'Ou, avec la CLI d''AWS :'#10'  aws iam put-user-policy --user-name <utilisateur> ');
    BufAdd(B, '--policy-name OS2-0-Migration --policy-document file://' + Copy(Name, Length(FileDir(Name)) + 1, 80) + #10#10);
    BufAdd(B, 'Puis : Migration -> Assistant, '#130'tape 6, Tester la connexion.');
    Dummy := AskBuf(B, 'Droits AWS (IAM)', MB_OK Or MB_ICONINFO);
  End
  Else If Purpose = 4 Then
  Begin
    LogTell('Strat'#130'gie RAM d''Alibaba Cloud '#130'crite : ' + Name);
    BufAdd(B, 'Strat'#130'gie RAM d''Alibaba Cloud '#130'crite :'#10'  ' + Name + #10#10);
    BufAdd(B, 'Console RAM (compte principal) : Strat'#130'gies -> Cr'#130'er une strat'#130'gie -> JSON : coller le ');
    BufAdd(B, 'contenu du fichier, nommer (OS2-Zero-Migration) ; puis Identit'#130's -> Utilisateurs -> l''utilisateur de ');
    BufAdd(B, 'l''AccessKey -> Ajouter des autorisations -> cette strat'#130'gie.'#10#10);
    BufAdd(B, 'Ou, avec la CLI d''Alibaba Cloud :'#10'  aliyun ram CreatePolicy --PolicyName OS2-Zero-Migration ');
    BufAdd(B, '--PolicyDocument "$(cat ' + Copy(Name, Length(FileDir(Name)) + 1, 80) + ')"'#10);
    BufAdd(B, '  aliyun ram AttachPolicyToUser --PolicyType Custom --PolicyName OS2-Zero-Migration ');
    BufAdd(B, '--UserName <utilisateur>'#10#10);
    If AliBucket = '' Then BufAdd(B, 'Aucun seau indiqu'#130' (Assistant, '#130'tape 6) : tous les seaux sont permis.'#10);
    BufAdd(B, 'La 4e instruction (RAM) sert '#133' cr'#130'er le r'#147'le ' + AliRoleDef + ' ; '#133' retirer une fois le ');
    BufAdd(B, 'r'#147'le cr'#130#130'. Puis : Migration -> Assistant, '#130'tape 6, Tester la connexion.');
    Dummy := AskBuf(B, 'Strat'#130'gie RAM d''Alibaba Cloud', MB_OK Or MB_ICONINFO);
  End
  Else
  Begin
    LogTell('Strat'#130'gie d''Oracle Cloud '#130'crite : ' + Name);
    BufAdd(B, 'Strat'#130'gie d''Oracle Cloud '#130'crite :'#10'  ' + Name + #10#10);
    BufAdd(B, 'Console OCI (administrateur) : Identit'#130' et s'#130'curit'#130' -> Groupes : cr'#130'er le groupe ');
    BufAdd(B, 'OS2-0-Migration et y ajouter l''utilisateur de la migration ; puis Strat'#130'gies -> Cr'#130'er une ');
    BufAdd(B, 'strat'#130'gie (dans le compartiment racine) -> '#130'diteur manuel : coller les instructions.'#10#10);
    BufAdd(B, 'Ou, avec la CLI d''OCI (fichier .json) :'#10'  oci iam policy create --compartment-id <ocid du locataire> ');
    BufAdd(B, '--name OS2-0-Migration --description "Outil de migration d''OS/2-0" --statements file://' +
              Copy(Name, Length(FileDir(Name)) + 1, 80) + #10#10);
    If Copy(OciCompartment, 1, 18) <> 'ocid1.compartment.' Then
      BufAdd(B, 'Les droits portent sur tout le locataire (tenancy) : remplacez "tenancy" par "compartment <nom>" ' +
                'pour les limiter '#133' un compartiment.'#10);
    If OciBucket = '' Then BufAdd(B, 'Aucun seau indiqu'#130' (Assistant, '#130'tape 6) : les objets de tous les seaux sont permis.');
    Dummy := AskBuf(B, 'Strat'#130'gie d''Oracle Cloud', MB_OK Or MB_ICONINFO);
  End;
  BufFree(B);
End;

{ menu contextuel du journal en X, Y (repere de HPar) ; Line : ligne visee }
Procedure LogMenu(HPar, HOwn, X, Y, Line : LongInt);
Begin
  CtxLine := Line;
  MStart;
  If Line >= 0 Then MAdd(cmLogLine, 'Copier la ~ligne');
  MAdd(cmLogAll, 'Copier ~tout le journal');
  MAdd(0, '');
  MAdd(cmLogSave, '~Enregistrer le journal sous...');
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := MDone(HWND_DESKTOP);
  If CtxMenu = 0 Then Exit;
  CtxOpen := True;
  If WinPopupMenu(HPar, HOwn, CtxMenu, X, Y, cmLogAll, 0) = 0 Then CtxOpen := False;
End;

{ commandes du journal (menus, boutons) }
Function LogCommand(Cmd : LongInt) : Boolean;
Begin
  LogCommand := True;
  CtxOpen := False;
  Case Cmd Of
    cmLogLine : LogCopyLine(CtxLine);
    cmLogAll, idLogCopy : LogCopyAll;
    cmLogSave : LogSaveStart(DlgFr = 0);
    idLogSave : LogSaveStart(False);
  Else
    LogCommand := False;
  End;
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
  Else If FbMode And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
  Begin
    If WinQueryFocus(HWND_DESKTOP) = WinWindowFromID(DlgCl, idFbList) Then FbPick(True) Else FbAccept;
  End
  Else If FbMode And (Vk = VK_ESC) Then FbEnd(False)
  Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then
  Begin
    If WizPage < 7 Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idNext, 0);
  End
  Else If Vk = VK_ESC Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idClose, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var S, S2 : String;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT : PaintDlg(H);
    WM_CHAR : DlgKey(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_CONTEXTMENU :
      { bouton 2 sur la liste du journal (page 5) : la ligne est choisie }
      If (Not FbMode) And (WizPage = 7) Then
        LogMenu(WinWindowFromID(DlgCl, idLog), DlgCl, Mp1 And $FFFF, (Mp1 Shr 16) And $FFFF,
                WinSendMsg(WinWindowFromID(DlgCl, idLog), LM_QUERYSELECTION, -1, 0));
    WM_MENUEND : CtxOpen := False;
    WM_CONTROL :
      If FbMode Then
      Begin
        If (Mp1 And $FFFF) = idFbList Then
        Begin
          If ((Mp1 Shr 16) And $FFFF) = LN_ENTER Then FbPick(True)
          Else If ((Mp1 Shr 16) And $FFFF) = LN_SELECT Then FbPick(False);
        End
        Else If (Mp1 And $FFFF) = idFbAll Then FbFill;
      End
      Else If ((Mp1 And $FFFF) = idR0 + 5) And (WizPage = 4) Then RdpEnable(Checked(idR0 + 5))
      Else If ((Mp1 And $FFFF) = idR0 + 6) And (WizPage = 5) Then RdpEnable(Checked(idR0 + 6))
      Else If (((Mp1 And $FFFF) = idR0 + 4) Or ((Mp1 And $FFFF) = idR0 + 5)) And (WizPage = 1) Then
      Begin
        { cle USB, Alibaba Cloud (QCOW2 envoye a la volee) : ni format ni fichier }
        EnableId(idList, False);
        EnableId(idE0, False);
      End
      Else If ((Mp1 And $FFFF) >= idR0) And ((Mp1 And $FFFF) <= idR0 + 2) And (WizPage = 1) Then
      Begin
        EnableId(idList, True);
        EnableId(idE0, True);
      End
      Else If ((Mp1 And $FFFF) = idR0 + 3) And (WizPage = 1) Then
      Begin
        EnableId(idList, True);
        EnableId(idE0, True);
        { Virtualisation : format qu'elle lit et dossier de ses machines }
        If Not VirtFormatOk(JFormat) Then
        Begin
          JFormat := FmVdi;
          Dummy := WinSendMsg(WinWindowFromID(DlgCl, idList), LM_SELECTITEM, JFormat, 1);
        End;
        JFile := CtlText(idE0);
        If (JFile = '') Or (UpStr(Copy(JFile, 1, 9)) = 'D:\OS2-0.') Then JFile := VirtDir + 'OS2-0';
        FixExt;
        SetCtl(idE0, JFile);
      End
      Else If ((Mp1 And $FFFF) = idList) And (((Mp1 Shr 16) And $FFFF) = LN_SELECT) And (WizPage = 1) Then
      Begin
        JFormat := WinSendMsg(WinWindowFromID(DlgCl, idList), LM_QUERYSELECTION, -1, 0);
        If (JFormat < 0) Or (JFormat >= NFormats) Then JFormat := FmVdi;
        JFile := CtlText(idE0);
        FixExt;
        SetCtl(idE0, JFile);
      End;
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idNext : WizGo(1);
        idBack : WizGo(-1);
        idClose, idOk :
          Begin
            WizQuiet := True;
            If WizPage < 7 Then Dummy := Ord(WizRead);
            WizQuiet := False;
            DlgClose;
          End;
        idTestBtn :
          If WizRead Then
          Begin
            TestMsg := 'Connexion en cours...';
            SetCtl(idOk, TestMsg);
            TestMsg := Copy(TestCloud, 1, 120);
            If JDest = DsAli Then
            Begin
              Split55(TestMsg, S, S2);
              SetCtl(idOk, S); SetCtl(idOk2, S2);
            End
            Else SetCtl(idOk, TestMsg);
            { droits manquants : boite qui les nomme et dit comment corriger }
            If (JDest = DsAws) And (AwsMissing <> '') Then IamHelp;
            If (JDest = DsAli) And (AliMissing <> '') Then RamHelp;
          End;
        idKeyBrowse : If JDest = DsAli Then AliFbStart Else FbStart;
        idRamBtn :
          Begin
            AliRead;
            AliMissing := '';
            RamHelp;
          End;
        idLogCopy, idLogSave, cmLogLine, cmLogAll, cmLogSave : Dummy := Ord(LogCommand(Mp1 And $FFFF));
        idFbOk : FbAccept;
        idFbCancel : FbEnd(False);
        idGo :
          Begin
            StartJob;
            WizTick;
          End;
        idStop :
          If Ask('Annuler la migration en cours ?', 'Outil de migration', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
            JobCancel := True;
      End;
    WM_CLOSE : DlgClose;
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
  S := LogFile;
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Dummy := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z('C:\NOTEPAD.EXE'));
End;

Procedure Help;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, 'L''Outil de migration copie OS/2-0 dans une image de disque, dans Virtualisation ou dans le nuage.'#10#10);
  BufAdd(B, 'Migration -> Assistant de migration :'#10);
  BufAdd(B, '1. destination (fichier .IMG, .VHD, .VDI, .VMDK, .QCOW2 ; Virtualisation ; AWS ; Oracle OCI ; ' +
            'Alibaba Cloud) ;'#10);
  BufAdd(B, '2. taille du disque '#133' cr'#130'er (512M, 2G...) ;'#10);
  BufAdd(B, '3. contenu : tout le disque, le syst'#138'me de base, ou le Serveur Web ;'#10);
  BufAdd(B, '4. identifiants du nuage (bouton Tester la connexion) ou machine de Virtualisation ;'#10);
  BufAdd(B, '5. fabrication et t'#130'l'#130'versement (progression et journal).'#10#10);
  BufAdd(B, 'HTTPS v'#130'rifi'#130' (certificats Amazon, DigiCert et GlobalSign ; X25519 ou P-256), signatures AWS ');
  BufAdd(B, 'SigV4, OCI RSA-SHA256, Alibaba ACS3-HMAC-SHA256 et OSS4-HMAC-SHA256. Les cl'#130's secr'#138'tes ne sont ');
  BufAdd(B, 'jamais enregistr'#130'es.'#10);
  BufAdd(B, 'Alibaba Cloud : image QCOW2 envoy'#130'e en parties dans OSS (MD5 et CRC-64 v'#130'rifi'#130's), puis ');
  BufAdd(B, 'ImportImage d''ECS (r'#147'le ' + AliRoleDef + ') ; ECS n''a que des cartes virtio : console VNC.'#10);
  BufAdd(B, 'Droits : Aide -> Droits AWS (IAM), Droits Alibaba Cloud (RAM). Param'#138'tres : MIGTOOLS /?');
  Dummy := AskBuf(B, 'Aide', MB_OK Or MB_ICONINFO);
  BufFree(B);
End;


{ bouton 2 dans la fenetre principale (X, Y : repere PM, origine en bas) }
Procedure MainCtx(X, Y : LongInt);
Var Rc : Array[0..3] Of LongInt; Yt, First, Row, K : LongInt;
Begin
  Dummy := WinQueryWindowRect(MainCl, LongInt(@Rc));
  Yt := Rc[3] - Y;
  K := -1;
  If Yt >= 236 Then
  Begin
    { meme calcul que PaintMain }
    First := LogCount - (Rc[3] - 250) Div 16;
    If First < 0 Then First := 0;
    Row := (Yt - 236) Div 16;
    If First + Row < LogCount Then K := First + Row;
  End;
  LogMenu(MainCl, MainCl, X, Y, K);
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
        WizTick;
        { l'assistant ouvert recouvre la fenetre principale : pas besoin de la
          redessiner (elle passait devant l'assistant en se redessinant) }
        If (LogNote <> '') And (PTicks - LogNoteT >= 5000) Then LogNote := '';
        { redessin seulement si l'affichage change (journal, progression,
          etat, message) : redessinee a chaque minuterie, la fenetre faisait
          clignoter celles qui la couvrent }
        PaintKey := LogSerial * 7 + ProgDone * 3 + ProgTot + Ord(JRunning) * 2 + Ord(JDone) * 5 + Length(LogNote) +
                    Length(ProgText) * 11 + Length(JResult) * 13;
        If (DlgFr = 0) And Not CtxOpen And (PaintKey <> LastPaintKey) Then Dummy := WinInvalidateRect(H, 0, 0);
        LastPaintKey := PaintKey;
      End;
    WM_BUTTON2DOWN :
      { menu contextuel du journal ; la ligne sous le pointeur (cadre Journal) }
      If DlgFr = 0 Then MainCtx(Mp1 And $FFFF, (Mp1 Shr 16) And $FFFF);
    WM_MENUEND : CtxOpen := False;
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
          cmWizard : OpenWizard;
          cmStart :
            Begin
              OpenWizard;
              WizPage := 7;
              WizShow;
            End;
          cmCancel :
            If Ask('Annuler la migration en cours ?', 'Outil de migration', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              JobCancel := True;
          cmTest :
            Begin
              OpenWizard;
              WizPage := 6;
              WizShow;
            End;
          cmLog : OpenLog;
          cmLogLine, cmLogAll, cmLogSave : Dummy := Ord(LogCommand(Mp1 And $FFFF));
          cmAwsJson : SaveStart(2, True);
          cmOciPol : SaveStart(3, True);
          cmAliPol : SaveStart(4, True);
          cmSelf :
            Begin
              LogConsole := False;
              If SelfTest Then
                Dummy := Ask('SHA-256, SHA-384/512, MD5, HMAC, AES-128-GCM, X25519, P-256, AWS SigV4, Alibaba ' +
                             'ACS3 et OSS4, CRC-64 d''OSS : tous les vecteurs de r'#130'f'#130'rence sont v'#130'rifi'#130's.',
                             'V'#130'rification', MB_OK Or MB_ICONINFO)
              Else Dummy := Ask('Un algorithme ne donne pas le r'#130'sultat attendu : ne migrez pas vers le nuage.',
                                'V'#130'rification', MB_OK Or MB_ICONERROR);
            End;
          cmHelp : Help;
          cmIam : IamHelp;
          cmRam :
            Begin
              AliMissing := '';
              RamHelp;
            End;
          cmAbout :
            Dummy := Ask('Outil de migration d''OS/2-0, version ' + AppVer + '.'#10 +
              'Images RAW, VHD, VDI, VMDK, QCOW2 ; AWS (EBS direct, AMI) ; Oracle OCI (Object Storage, ' +
              'image personnalis'#130'e) ; Alibaba Cloud (OSS, ImportImage d''ECS). '#144'crit en Pascal (OS2PC).',
              'A propos', MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If JRunning Then
        Begin
          If Ask('Une migration est en cours. L''annuler et quitter ?', 'Outil de migration',
                 MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
          CancelJob;
        End;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure RunWindow;
Var Fl, CX, CY, W, H, N : LongInt; Rc : Array[0..3] Of LongInt; M : String;
Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('MigToolsMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('MigToolsDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('MigToolsMain'), Z2('Outil de migration'), 0, 0, 0,
                               LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmLog, 'Afficher le ~journal');
  MAdd(cmLogAll, '~Copier tout le journal');
  MAdd(cmLogSave, '~Enregistrer le journal sous...');
  MAdd(0, '');
  MAdd(cmAwsJson, #144'crire le fichier de droits JSON d''~AWS...');
  MAdd(cmOciPol, #144'crire la strat'#130'gie d''~Oracle Cloud (OCI)...');
  MAdd(cmAliPol, #144'crire la strat'#130'gie RAM d''A~libaba Cloud...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Migration');
  MAdd(cmWizard, '~Assistant de migration...');
  MAdd(cmStart, '~D'#130'marrer avec les derniers r'#130'glages...');
  MAdd(cmCancel, 'A~nnuler la migration');
  MAdd(0, '');
  MAdd(cmTest, '~Tester la connexion au nuage...');
  MSubEnd;
  MSubBegin(302, '~Options');
  MAdd(cmSelf, '~V'#130'rifier les algorithmes de chiffrement');
  MSubEnd;
  MSubBegin(303, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(0, '');
  MAdd(cmIam, '~Droits AWS (IAM)...');
  MAdd(cmRam, 'Droits A~libaba Cloud (RAM)...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de l''Outil de migration');
  MSubEnd;
  MenuH := MDone(MainFr);
  { systeme : disque et demarrage }
  N := 0;
  If PDiskCount > 0 Then N := PDiskInfo(0, M);
  If PBootFromDisk And (N > 0) Then SysInfo := 'OS/2-0 sur disque dur : ' + SizeStr(N Div 2048) + ' (' + Copy(M, 1, 28) + ')'
  Else SysInfo := 'OS/2-0 d'#130'marr'#130' du CD-ROM (contenu a) indisponible)';
  If JSizeMb = 0 Then JSizeMb := SuggestMb(JContent);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(640, CX); H := MinI(440, CY - 40);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
  MenuState;
  JobLog('Outil de migration ' + AppVer + ' : Migration -> Assistant de migration.');
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  CancelJob;
End;
{$ENDIF}
{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Begin
  TzInit;
  DataInit;
  CfgLoad;
  ParseArgs;
  If OptQuit Then Halt(0);
  {$IFDEF OS2PC}
  If OptCli Then RunCli Else RunWindow;
  {$ELSE}
  RunCli;
  {$ENDIF}
End.
