{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TORRENT - Client Torrent d'OS2-Zero : client BitTorrent
  (fichiers .torrent, liens magnet, trackers HTTP, HTTPS et UDP, envoi
  aux autres pairs, creation de torrents), application de Presentation
  Manager du dossier Outils reseau.
}

Program Torrent;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\TORRENT.PAS TORRENT.EXE
  Essais sous Linux : fpc -O1 APPS/TORRENT.PAS (meme source, interface
  console a la place de Presentation Manager).

  Bureau, dossier Outils reseau, Client Torrent.

  Protocoles pris en charge :
  - metainfo .torrent (BEP 3) : codage bencode, torrents a un fichier et
    a plusieurs fichiers (arborescence), info_hash = SHA-1 du
    dictionnaire info tel qu'il est ecrit dans le fichier ; cles
    announce, announce-list (BEP 12, par niveaux), comment, created by,
    creation date, private ;
  - trackers HTTP (BEP 3 ; reponse compacte BEP 23 ou liste de
    dictionnaires), HTTPS par TLS32.DLL, UDP (BEP 15 : connect puis
    announce) ; evenements started, completed et stopped ; l'intervalle
    rendu par le tracker est respecte (min interval aussi) ; dans un
    niveau d'announce-list, le tracker qui repond passe en tete ;
  - protocole des pairs (BEP 3) : poignee de main, bitfield, have,
    interested / not interested, choke / unchoke, request de blocs de
    16 Ko (16 requetes en vol par pair), piece, cancel, keep-alive ;
    choix des pieces les plus rares d'abord (les pieces commencees
    d'abord), fin de partie (les derniers blocs demandes a plusieurs
    pairs, cancel aux autres) ; chaque piece est verifiee par SHA-1 :
    une piece fausse est rejetee et redemandee, le pair fautif est
    ecarte (deux pieces fausses, ou toute la piece venue de lui) ;
  - liens magnet (magnet:?xt=urn:btih:<40 hex ou 32 base32>&dn=&tr=
    &x.pe=) : protocole d'extension (BEP 10) et ut_metadata (BEP 9) pour
    obtenir le dictionnaire info aupres des pairs (verifie par SHA-1),
    puis telechargement normal ; le .torrent ainsi obtenu est
    enregistre. PAS DE DHT (ni PEX, ni chiffrement MSE) : un lien magnet
    doit donc porter au moins un tracker (tr=) ou un pair (x.pe=) ;
  - envoi : socket d'ecoute (port 6881 par defaut, reglable), les pairs
    interesses sont servis ; 4 pairs au plus sont debloques (les
    meilleurs debits) plus un pair optimiste change toutes les 30 s ;
    apres la fin du telechargement le torrent continue d'etre partage
    jusqu'au ratio de partage choisi (ou jusqu'a Suspendre) ;
  - creation d'un torrent a partir d'un fichier ou d'un dossier : taille
    des pieces automatique (environ 1500 pieces), un ou plusieurs
    trackers, commentaire, prive ; le .torrent est ecrit et peut etre
    aussitot partage.

  Stockage : les blocs recus sont ecrits directement a leur place dans
  les fichiers (DosOpen, DosSetFilePtr, DosWrite), l'arborescence d'un
  torrent a plusieurs fichiers est creee ; une piece complete est relue
  du disque pour son SHA-1. A l'ajout d'un torrent dont des fichiers
  existent deja, les pieces presentes sont verifiees (reprise) ; seules
  les pieces manquantes sont demandees.

  Fils d'execution :
  - le fil de Presentation Manager (fenetre, menus, boites) ne touche
    jamais au reseau : il depose des commandes dans une file et relit
    l'etat du moteur a la minuterie (1 s) ;
  - le fil du reseau (DosCreateThread, preempte : KrnTaskCtl 37) fait
    tourner le moteur : sockets non bloquants, attente par le select
    d'OS/2 de TCPIP32 (tableau de sockets, delai en ms), lecture et
    analyse des messages, choix des pieces, envoi, minuteries ;
  - six fils auxiliaires font les operations bloquantes : connect
    (jusqu'a 6 s pour un pair muet dans TCPIP32), annonces aux trackers
    (DNS, HTTP, TLS, UDP), soclose, verification des donnees, creation
    d'un torrent ;
  - l'etat partage est protege par un semaphore d'exclusion
    (DosCreateMutexSem) ; le DNS (gethostbyname) et TLS32 (une seule
    session par processus) ont chacun leur semaphore.

  Limites : 16 torrents, 40 connexions en tout (TCPIP32 n'a que 96
  sockets pour tout le systeme ; un socket d'ecoute a 48 connexions au
  plus), 200 pairs connus par torrent, 12 trackers, 2000 fichiers,
  65536 pieces de 16 Mo au plus, 2 Go au plus par torrent (positions
  de 32 bits) ; pas de DHT, de PEX, de chiffrement, d'IPv6, de
  torrents v2 (BEP 52), de priorites de fichiers.

  Reglages et liste des torrents : TORRENT.INI dans C:\TORRENT\ (ou
  D:\TORRENT\ si C: est en lecture seule, cas du CD en direct), avec
  une copie de chaque .torrent (y compris ceux obtenus par un lien
  magnet) : NNNNNNNN.TOR (8 premiers chiffres du hash), reprise au
  prochain demarrage (avec verification des donnees). Dossier de
  telechargement par defaut : TORRENTS sur le premier disque
  inscriptible.

  Ligne de commande :
    TORRENT fichier.torrent       ajoute le torrent et le demarre
    TORRENT "magnet:?xt=..."      ajoute le lien magnet et le demarre
    /DIR:dossier                  dossier de telechargement
    /PORT:n                       port d'ecoute
    /TEST                         essais internes (SHA-1, bencode,
                                  magnet) puis journal et progression
                                  sur COM1 (essais automatiques dans
                                  QEMU) ; /QUIT : quitter quand tout est
                                  telecharge (ou partage avec /SEED)
    /CREATE:chemin /TRACKER:url /OUT:x.torrent [/COMMENT:texte]
                                  [/PRIVATE] [/PIECE:Ko] [/SEED]
                                  creation d'un torrent
  Sous Linux (essais) : ./torrent x.torrent /DIR:dossier [/SEED]
  [/RATIO:r] [/TIMEOUT:s] ; ./torrent /CREATE:... ; ./torrent
  "magnet:?..." /DIR:... ; ./torrent /SELFTEST.

  API d'OS/2 utilisees :
  - PMWIN : WinCreateStdWindow, WinCreateWindow (WC_SCROLLBAR,
    WC_ENTRYFIELD, WC_BUTTON, WC_STATIC, WC_LISTBOX), WinCreateMenu,
    WinPopupMenu, MM_SETITEMATTR, WinStartTimer, WinMessageBox ;
  - PMGPI : GpiCreateLogColorTable, GpiBox, GpiLine, GpiCharStringAt ;
  - DOSCALLS : DosCreateThread, DosCreateMutexSem, DosAllocMem, DosOpen,
    DosSetFilePtr, DosRead, DosWrite, DosSetFileSize, DosFindFirst,
    DosCreateDir, DosDelete, DosDeleteDir, KrnTaskCtl, GetCommandLineA ;
  - TCPIP32 : sock_init, socket, bind, listen, accept, connect, send,
    recv, sendto, recvfrom, select, ioctl (FIONBIO), soclose,
    gethostbyname ;
  - TLS32 : TLSOPEN, TLSSEND, TLSRECV, TLSCLOSE (trackers HTTPS). }

{$IFNDEF OS2PC}
{$MODE OBJFPC}{$H-}
Uses cthreads, BaseUnix, Unix, Sockets, NetDB;
{$ENDIF}

Const
  AppName = 'Client Torrent';
  AppVer = 'OS2-Zero Client Torrent 1.0';
  UaStr = 'OS2-Zero-Torrent/1.0';
  PeerTag = '-OZ1000-';
{$IFDEF OS2PC}
  PathSep = '\';
{$ELSE}
  PathSep = '/';
{$ENDIF}
  { limites }
  MaxTor = 16;                         { torrents }
  MaxPeer = 40;                        { connexions en tout }
  MaxKnown = 200;                      { pairs connus par torrent }
  MaxTrk = 12;                         { trackers par torrent }
  MaxFiles = 2000;                     { fichiers par torrent }
  MaxPart = 48;                        { pieces commencees }
  MaxBlk = 1024;                       { blocs d'une piece (16 Mo) }
  BlkSize = 16384;                     { bloc demande }
  MaxQ = 16;                           { requetes en vol par pair }
  MaxPQ = 48;                          { requetes d'un pair a servir }
  InCap = 40960;                       { reception d'un pair }
  OutCap = 51200;                      { envoi d'un pair }
  BfCap = 8192;                        { bitfield d'un pair (65536 pieces) }
  MaxPieces = 65536;
  MaxJob = 40;                         { travaux des fils auxiliaires }
  NHelp = 6;                           { fils auxiliaires }
  MaxLog = 256;                        { lignes du journal }
  MaxMetaPc = 512;                     { morceaux de 16 Ko des metadonnees }
  MaxMeta = 8388608;                   { metadonnees (dictionnaire info) }
  MaxCmd = 24;                         { commandes de l'interface }
  MaxAnnPeers = 200;                   { pairs d'une reponse de tracker }
  MaxTorFile = 8388608;                { fichier .torrent }
  { etats d'un pair }
  psFree = 0; psConn = 1; psHs = 2; psAct = 3;
  { etats affiches d'un torrent }
  tsSearch = 0; tsDown = 1; tsSeed = 2; tsPause = 3; tsCheck = 4; tsErr = 5; tsDone = 6; tsMeta = 7;
  { travaux }
  jkConnect = 1; jkAnnounce = 2; jkCheck = 3; jkCreate = 4; jkClose = 5;
  { commandes }
  ckAddFile = 1; ckAddMagnet = 2; ckStart = 3; ckPause = 4; ckVerify = 5; ckRemove = 6;
  ckPrefs = 7; ckCreate = 8; ckQuit = 9; ckAddTrk = 10; ckSetRatio = 11;
  { evenements des annonces }
  evNone = 0; evCompleted = 1; evStarted = 2; evStopped = 3;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  THash = Array[0..19] Of Byte;
  { texte long (lien magnet de plus de 255 caracteres) }
  TLStr = Record
    L : LongInt;
    C : Array[0..2047] Of Byte;
  End;

  TFileEnt = Record
    Ofs, Len : LongInt;                { position dans le torrent, taille }
    PathOfs, PathLen : LongInt;        { chemin relatif (reserve des noms) }
  End;
  TFiles = Array[0..MaxFiles - 1] Of TFileEnt;
  PFiles = ^TFiles;

  TTracker = Record
    Url : String;
    Tier : LongInt;                    { niveau (announce-list) }
    Busy : Boolean;                    { annonce en cours }
    Started : Boolean;                 { started envoye }
    NextT : LongInt;                   { prochaine annonce (ms) }
    Interval, MinInt : LongInt;        { secondes }
    Fails : LongInt;
    Seeds, Leech, LastN : LongInt;
    Msg : String[90];
    DoneSent : Boolean;
    LastT : LongInt;
  End;

  TKnown = Record
    Ip, Port : LongInt;
    Fails : LongInt;
    NextTry : LongInt;
    InUse, Banned : Boolean;
  End;

  TTorrent = Record
    Used : Boolean;
    Uid : LongInt;
    Name : String;
    Hash : THash;
    HasMeta : Boolean;
    Meta : PBytes;                     { fichier .torrent complet }
    MetaLen, InfoOfs, InfoLen, HashOfs : LongInt;
    PieceLen, NPieces, Total : LongInt;
    Files : PFiles;
    NFiles : LongInt;
    Names : PBytes;
    Multi : Boolean;
    Dir : String;                      { dossier de telechargement }
    TorFile : String;                  { copie du .torrent }
    Have : PBytes;
    Act : PBytes;                      { piece commencee (1) }
    HaveN, HaveBytes : LongInt;
    NAct : LongInt;                    { pieces commencees }
    SendDone : Boolean;                { annoncer completed }
    ForceSeed : Boolean;               { partager sans limite de ratio }
    Avail : PLongs;
    Trk : Array[0..MaxTrk - 1] Of TTracker;
    NTrk : LongInt;
    Known : Array[0..MaxKnown - 1] Of TKnown;
    NKnown : LongInt;
    Running : Boolean;                 { demarre par l'utilisateur }
    Checking : Boolean;
    CheckPos : LongInt;                { pieces verifiees }
    NeedCheck : Boolean;
    Err : String[120];
    Complete, SeedDone, WasComplete : Boolean;
    UpK, UpB, DownK, DownB : LongInt;  { Ko et reste en octets }
    DlRate, UlRate, DlAcc, UlAcc : LongInt;
    Ratio : LongInt;                   { centiemes ; 0 : reglage general }
    Comment : String;
    CreatedBy : String[80];
    CreDate : LongInt;
    Private : Boolean;
    { lien magnet : metadonnees attendues }
    MetaSize : LongInt;
    MetaBuf : PBytes;
    MetaGot : Array[0..MaxMetaPc - 1] Of Byte;
    AddedT, DoneT : LongInt;
    Removing, DelFiles : Boolean;
    LastActive : LongInt;
    OptPeer, OptT, ChokeT : LongInt;
  End;

  TPeer = Record
    St : LongInt;
    Tor, TUid : LongInt;
    Sock, Ip, Port, Job, Kn : LongInt;
    Incoming : Boolean;
    PId : THash;
    Client : String[40];
    AmChoke, AmInt, HeChoke, HeInt : Boolean;
    HsDone : Boolean;                  { poignee de main recue }
    Ext : Boolean;
    UtMeta, MetaSz, MetaPc, MetaT : LongInt;
    HaveN : LongInt;
    AvOn : Boolean;                    { compte dans Avail }
    InB, OutB, Bf : PBytes;
    InLen, OutLen, OutPos : LongInt;
    NReq : LongInt;
    RqP, RqO, RqL, RqT : Array[0..MaxQ - 1] Of LongInt;
    NPq : LongInt;
    PqP, PqO, PqL : Array[0..MaxPQ - 1] Of LongInt;
    DlAcc, UlAcc, DlRate, UlRate, DlTot, UlTot : LongInt;
    TConn, TRecv, TSend, TBlock : LongInt;
    Opt : Boolean;
    Bad : LongInt;
    Snub : Boolean;
    Drop : Boolean;
    NoPen : Boolean;                   { fin sans penalite (verification) }
    Why : String[60];
  End;

  TPart = Record
    Used : Boolean;
    Tor, TUid, Piece, NBlk, Got : LongInt;
    St : Array[0..MaxBlk - 1] Of Byte;  { 0 manquant, 1 demande, 2 recu }
    Src : Array[0..MaxBlk - 1] Of Byte; { pair qui l'a envoye (+1) }
  End;

  TJob = Record
    Kind, State : LongInt;             { State : 0 libre, 1 en file, 2 en cours, 3 fini }
    Tor, TUid, Aux : LongInt;
    Ip, Port, Sock : LongInt;
    Url : String;
    Ev, Up, Down, Left, LPort : LongInt;
    Hash : THash;
    Ok : Boolean;
    Err : String[120];
    Interval, MinInt, Seeds, Leech, NPeers : LongInt;
    PIp, PPort : Array[0..MaxAnnPeers - 1] Of LongInt;
  End;

  TCmd = Record
    Kind, Tor, TUid, Arg : LongInt;
    S, S2 : String;
    L : TLStr;
  End;

  { antememoire des fichiers ouverts }
  TFCache = Record
    Uid, Fi, H, Age : Array[0..7] Of LongInt;
    Wr : Array[0..7] Of Boolean;
    Clock : LongInt;
  End;

  TSha1 = Record
    H0, H1, H2, H3, H4 : LongInt;
    W : Array[0..79] Of LongInt;
    Blk : Array[0..63] Of Byte;
    BN : LongInt;
    Len : LongInt;
  End;

  { demande de creation d'un torrent }
  TCreate = Record
    Src, OutF, Comment : String;
    Trk : Array[0..7] Of String;
    NTr, PieceK : LongInt;
    Private, Seed : Boolean;
    Busy, Done, Ok : Boolean;
    Prog : LongInt;                    { pour mille }
    Msg : String;
  End;

Var
  Dummy : LongInt;
  Tors : Array[0..MaxTor - 1] Of TTorrent;
  Peers : Array[0..MaxPeer - 1] Of TPeer;
  Parts : Array[0..MaxPart - 1] Of TPart;
  Jobs : Array[0..MaxJob - 1] Of TJob;
  Cmds : Array[0..MaxCmd - 1] Of TCmd;
  NCmd : LongInt;
  Cr : TCreate;
  { reglages }
  CfDir : String;                      { dossier de telechargement }
  CfPort, CfPeers, CfDlLim, CfUlLim, CfRatio : LongInt;   { Ko/s ; ratio en centiemes }
  AppDir, IniName : String;
  { etat global }
  MyId : THash;
  UidGen : LongInt;
  NetQuit, NetDone, NetUp : Boolean;
  HelpQuit : Boolean;
  HelpAlive : LongInt;
  ListenSock, ListenPort : LongInt;
  ListenErr : String;
  TotDl, TotUl : LongInt;              { debits totaux (octets/s) }
  DlTok, UlTok : LongInt;              { jetons des limites de debit }
  NetCache, HelpCache0, HelpCache1, HelpCache2 : TFCache;
  { journal }
  LogS : Array[0..MaxLog - 1] Of String[120];
  LogT : Array[0..MaxLog - 1] Of String[8];
  LogU : Array[0..MaxLog - 1] Of LongInt;
  LogN, LogSeq : LongInt;
  Notice : String;                     { message pour l'interface }
  NoticeSeq : LongInt;
  TestMode, QuitWhenDone, SeedMode, ConsoleMode : Boolean;
  RndSeed : LongInt;
  StateDirty : Boolean;
  PieceBuf : PBytes;                   { lecture d'une piece (fil du reseau) }

{ ==================================================================== }
{ Couche du systeme : OS2-Zero (DOSCALLS, TCPIP32, TLS32) ou Linux      }
{ ==================================================================== }

{$IFDEF OS2PC}
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(A, B, P, N : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS';
Function KGetCmdLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
Function sock_init : LongInt; External 'TCPIP32' Name 'sock_init';
Function so_socket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function so_bind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function so_listen(S, B : LongInt) : LongInt; External 'TCPIP32' Name 'listen';
Function so_accept(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'accept';
Function so_connect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function so_send(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function so_recv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function so_sendto(S, B, L, F, A, AL : LongInt) : LongInt; External 'TCPIP32' Name 'sendto';
Function so_recvfrom(S, B, L, F, A, AL : LongInt) : LongInt; External 'TCPIP32' Name 'recvfrom';
Function so_close(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function so_errno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function so_gethostbyname(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function so_select(PS, NR, NW, NE, Tm : LongInt) : LongInt; External 'TCPIP32' Name 'select';
Function so_ioctl(S, C, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'ioctl';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';

Var
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  SemG, SemD, SemT : LongInt;
  NetReady : Boolean;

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

{ chaine ASCIIZ dans un tampon local }
Procedure PutZB(Var B : Array Of Byte; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
End;

{ ligne sur le port serie COM1 (mode /TEST) }
Procedure ComChar(C : LongInt);
Begin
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

Procedure ComLog(S : String);
Var I, C : LongInt;
Begin
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    Case C Of
      130, 136, 137, 138 : C := Ord('e');
      144 : C := Ord('E');
      131, 132, 133 : C := Ord('a');
      135 : C := Ord('c');
      139, 140 : C := Ord('i');
      147, 148 : C := Ord('o');
      150, 151 : C := Ord('u');
    End;
    If C >= 128 Then C := Ord('?');
    ComChar(C);
  End;
  ComChar(13); ComChar(10);
End;
{$ELSE}
Var
  SemG, SemD, SemT : TRTLCriticalSection;
{$ENDIF}

{ ---- memoire ---- }

Function MemAlloc(N : LongInt) : PBytes;
{$IFDEF OS2PC}
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N + 16, $13) <> 0 Then P := 0;
  If P <> 0 Then FillChar(PBytes(P)^, N + 16, 0);
  MemAlloc := PBytes(P);
End;
{$ELSE}
Var P : PBytes;
Begin
  P := Nil;
  GetMem(P, N + 16);
  If P <> Nil Then FillChar(P^, N + 16, 0);
  MemAlloc := P;
End;
{$ENDIF}

Procedure MemFree(Var P : PBytes);
Begin
  If P = Nil Then Exit;
  {$IFDEF OS2PC}
  Dummy := DosFreeMem(LongInt(P));
  {$ELSE}
  FreeMem(P);
  {$ENDIF}
  P := Nil;
End;

{ ---- temps ---- }

Function MsNow : LongInt;
{$IFDEF OS2PC}
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);
  MsNow := V And $3FFFFFFF;
End;
{$ELSE}
Var T : TTimeVal;
Begin
  fpGetTimeOfDay(@T, Nil);
  MsNow := LongInt((Int64(T.tv_sec) * 1000 + T.tv_usec Div 1000) And $3FFFFFFF);
End;
{$ENDIF}

Procedure Snooze(Ms : LongInt);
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

Function Two(V : LongInt) : String;
Begin
  Two := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

{ secondes depuis 1970, heure HH:MM:SS }
Function UnixNow : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..15] Of Byte; Y, Mo, D, A, Yy, M2, Days : LongInt;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  Y := B[6] + B[7] * 256; Mo := B[5]; D := B[4];
  A := (14 - Mo) Div 12;
  Yy := Y + 4800 - A;
  M2 := Mo + 12 * A - 3;
  Days := D + (153 * M2 + 2) Div 5 + 365 * Yy + Yy Div 4 - Yy Div 100 + Yy Div 400 - 32045 - 2440588;
  UnixNow := Days * 86400 + B[0] * 3600 + B[1] * 60 + B[2];
End;
{$ELSE}
Begin
  UnixNow := LongInt(fpTime);
End;
{$ENDIF}

Function ClockStr : String;
{$IFDEF OS2PC}
Var B : Array[0..15] Of Byte;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  ClockStr := Two(B[0]) + ':' + Two(B[1]) + ':' + Two(B[2]);
End;
{$ELSE}
Var T : LongInt;
Begin
  T := LongInt(fpTime) Mod 86400;
  ClockStr := Two(T Div 3600) + ':' + Two((T Div 60) Mod 60) + ':' + Two(T Mod 60);
End;
{$ENDIF}

{ date (JJ/MM/AAAA) d'un temps Unix }
Function DateOf(T : LongInt) : String;
Var Z_, Era, Doe, Yoe, Doy, Mp, D, M, Y : LongInt;
Begin
  If T <= 0 Then
  Begin
    DateOf := '';
    Exit;
  End;
  Z_ := T Div 86400 + 719468;
  Era := Z_ Div 146097;
  Doe := Z_ - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  DateOf := Two(D) + '/' + Two(M) + '/' + Chr(48 + (Y Div 1000) Mod 10) + Chr(48 + (Y Div 100) Mod 10) + Two(Y Mod 100);
End;

{ ---- semaphores ---- }

Procedure LockG;
Begin
  {$IFDEF OS2PC}
  Dummy := DosRequestMutexSem(SemG, -1);
  {$ELSE}
  EnterCriticalSection(SemG);
  {$ENDIF}
End;

Procedure UnlockG;
Begin
  {$IFDEF OS2PC}
  Dummy := DosReleaseMutexSem(SemG);
  {$ELSE}
  LeaveCriticalSection(SemG);
  {$ENDIF}
End;

Procedure LockD;
Begin
  {$IFDEF OS2PC}
  Dummy := DosRequestMutexSem(SemD, -1);
  {$ELSE}
  EnterCriticalSection(SemD);
  {$ENDIF}
End;

Procedure UnlockD;
Begin
  {$IFDEF OS2PC}
  Dummy := DosReleaseMutexSem(SemD);
  {$ELSE}
  LeaveCriticalSection(SemD);
  {$ENDIF}
End;

Procedure LockT;
Begin
  {$IFDEF OS2PC}
  Dummy := DosRequestMutexSem(SemT, -1);
  {$ELSE}
  EnterCriticalSection(SemT);
  {$ENDIF}
End;

Procedure UnlockT;
Begin
  {$IFDEF OS2PC}
  Dummy := DosReleaseMutexSem(SemT);
  {$ELSE}
  LeaveCriticalSection(SemT);
  {$ENDIF}
End;

Procedure SemInit;
Begin
  {$IFDEF OS2PC}
  SemG := 0; SemD := 0; SemT := 0;
  Dummy := DosCreateMutexSem(0, LongInt(@SemG), 0, 0);
  Dummy := DosCreateMutexSem(0, LongInt(@SemD), 0, 0);
  Dummy := DosCreateMutexSem(0, LongInt(@SemT), 0, 0);
  {$ELSE}
  InitCriticalSection(SemG);
  InitCriticalSection(SemD);
  InitCriticalSection(SemT);
  {$ENDIF}
End;

{ ---- nombres au hasard ---- }

Function Rnd(N : LongInt) : LongInt;
Begin
  RndSeed := RndSeed * 1103515245 + 12345;
  If N <= 0 Then Rnd := 0
  Else Rnd := ((RndSeed Shr 8) And $7FFFFF) Mod N;
End;

{ ---- fichiers ---- }

Function NativePath(S : String) : String;
Var K : LongInt;
Begin
  {$IFNDEF OS2PC}
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  {$ELSE}
  K := 0;
  {$ENDIF}
  NativePath := S;
End;

{ ouvrir : Wr = lecture et ecriture (cree au besoin) }
Function FOpen(Name : String; Wr : Boolean; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  H := 0; A := 0;
  If Wr Then FOpen := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $11, $42, 0) = 0
  Else FOpen := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $01, $40, 0) = 0;
End;
{$ELSE}
Begin
  Name := NativePath(Name);
  If Wr Then H := fpOpen(Name, O_RDWR Or O_CREAT, 420) Else H := fpOpen(Name, O_RDONLY);
  FOpen := H >= 0;
End;
{$ENDIF}

{ creer (ou vider) un fichier }
Function FCreate(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  H := 0; A := 0;
  FCreate := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $42, 0) = 0;
End;
{$ELSE}
Begin
  Name := NativePath(Name);
  H := fpOpen(Name, O_RDWR Or O_CREAT Or O_TRUNC, 420);
  FCreate := H >= 0;
End;
{$ENDIF}

Procedure FClose(H : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosClose(H);
  {$ELSE}
  fpClose(H);
  {$ENDIF}
End;

Function FSize(H : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@A)) <> 0 Then A := 0;
  FSize := A;
End;
{$ELSE}
Begin
  FSize := LongInt(fpLSeek(H, 0, Seek_End));
End;
{$ENDIF}

Procedure FSetSize(H, N : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosSetFileSize(H, N);
  {$ELSE}
  fpFTruncate(H, N);
  {$ENDIF}
End;

Function FReadAt(H, Pos_ : LongInt; P : PBytes; Ofs, N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  Dummy := DosSetFilePtr(H, Pos_, 0, LongInt(@A));
  A := 0;
  If DosRead(H, LongInt(@P^[Ofs]), N, LongInt(@A)) <> 0 Then A := -1;
  FReadAt := A;
End;
{$ELSE}
Begin
  fpLSeek(H, Pos_, Seek_Set);
  FReadAt := fpRead(H, P^[Ofs], N);
End;
{$ENDIF}

Function FWriteAt(H, Pos_ : LongInt; P : PBytes; Ofs, N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  Dummy := DosSetFilePtr(H, Pos_, 0, LongInt(@A));
  A := 0;
  If DosWrite(H, LongInt(@P^[Ofs]), N, LongInt(@A)) <> 0 Then A := -1;
  FWriteAt := A;
End;
{$ELSE}
Begin
  fpLSeek(H, Pos_, Seek_Set);
  FWriteAt := fpWrite(H, P^[Ofs], N);
End;
{$ENDIF}

{ taille d'un fichier (-1 : absent ; -2 : dossier) }
Function PathSize(Name : String) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  FillChar(B, SizeOf(B), 0);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;
{$ELSE}
Var St : Stat;
Begin
  Name := NativePath(Name);
  If fpStat(Name, St) <> 0 Then PathSize := -1
  Else If fpS_ISDIR(St.st_mode) Then PathSize := -2
  Else If St.st_size > $7FFFFFFF Then PathSize := $7FFFFFFF
  Else PathSize := LongInt(St.st_size);
End;
{$ENDIF}

Function FExists(Name : String) : Boolean;
Begin
  FExists := PathSize(Name) >= 0;
End;

Procedure MkDir1(Name : String);
Begin
  {$IFDEF OS2PC}
  Dummy := DosCreateDir(Z(Name), 0);
  {$ELSE}
  fpMkDir(NativePath(Name), 493);
  {$ENDIF}
End;

{ cree chaque niveau du dossier du chemin P (fichier ou dossier termine par le separateur) }
Procedure MakeDirsOf(P : String);
Var K, St : LongInt;
Begin
  P := NativePath(P);
  St := 2;
  {$IFDEF OS2PC}
  If (Length(P) > 2) And (P[2] = ':') Then St := 4;
  {$ENDIF}
  For K := St To Length(P) Do
    If P[K] = PathSep Then MkDir1(Copy(P, 1, K - 1));
End;

Function FDelete(Name : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  FDelete := DosDelete(Z(Name)) = 0;
  {$ELSE}
  FDelete := fpUnlink(NativePath(Name)) = 0;
  {$ENDIF}
End;

Function DDelete(Name : String) : Boolean;
Begin
  {$IFDEF OS2PC}
  DDelete := DosDeleteDir(Z(Name)) = 0;
  {$ELSE}
  DDelete := fpRmDir(NativePath(Name)) = 0;
  {$ENDIF}
End;

{ lire un fichier entier (Max octets au plus) }
Function ReadWhole(Name : String; Max : LongInt; Var P : PBytes; Var N : LongInt) : Boolean;
Var H, Sz : LongInt;
Begin
  ReadWhole := False;
  P := Nil; N := 0;
  If Not FOpen(Name, False, H) Then Exit;
  Sz := FSize(H);
  If (Sz <= 0) Or (Sz > Max) Then
  Begin
    FClose(H);
    Exit;
  End;
  P := MemAlloc(Sz);
  If P = Nil Then
  Begin
    FClose(H);
    Exit;
  End;
  N := FReadAt(H, 0, P, 0, Sz);
  FClose(H);
  If N <> Sz Then
  Begin
    MemFree(P);
    N := 0;
    Exit;
  End;
  ReadWhole := True;
End;

Function WriteWhole(Name : String; P : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  WriteWhole := False;
  If Not FCreate(Name, H) Then Exit;
  WriteWhole := FWriteAt(H, 0, P, 0, N) = N;
  FClose(H);
End;

{ ---- parcours d'un dossier ---- }

Type
  TDirIt = Record
    {$IFDEF OS2PC}
    H : LongInt;
    First : Boolean;
    Spec : String;
    B : Array[0..1023] Of Byte;
    {$ELSE}
    D : PDir;
    Base : String;
    {$ENDIF}
  End;

Function DirOpen(Dir : String; Var It : TDirIt) : Boolean;
Begin
  {$IFDEF OS2PC}
  If (Dir <> '') And (Dir[Length(Dir)] <> '\') Then Dir := Dir + '\';
  It.Spec := Dir + '*';
  It.H := -1;
  It.First := True;
  DirOpen := True;
  {$ELSE}
  It.Base := NativePath(Dir);
  It.D := fpOpenDir(It.Base);
  DirOpen := It.D <> Nil;
  {$ENDIF}
End;

{ element suivant (hors . et ..) : nom, dossier ?, taille }
Function DirNext(Var It : TDirIt; Var Name : String; Var IsD : Boolean; Var Size : LongInt) : Boolean;
{$IFDEF OS2PC}
Var Rc, N, K, A : LongInt;
Begin
  DirNext := False;
  Repeat
    N := 1;
    If It.First Then
    Begin
      It.First := False;
      Rc := DosFindFirst(Z(It.Spec), LongInt(@It.H), $37, LongInt(@It.B), SizeOf(It.B), LongInt(@N), 1);
    End
    Else If It.H = -1 Then Exit
    Else Rc := DosFindNext(It.H, LongInt(@It.B), SizeOf(It.B), LongInt(@N));
    If (Rc <> 0) Or (N < 1) Then Exit;
    A := It.B[24];
    Name := '';
    For K := 0 To It.B[28] - 1 Do Name := Name + Chr(It.B[29 + K]);
    IsD := (A And $10) <> 0;
    Size := It.B[16] + It.B[17] * 256 + It.B[18] * 65536 + It.B[19] * 16777216;
  Until (Name <> '.') And (Name <> '..');
  DirNext := True;
End;
{$ELSE}
Var E : PDirent; S : String; K, Sz : LongInt;
Begin
  DirNext := False;
  Repeat
    E := fpReadDir(It.D^);
    If E = Nil Then Exit;
    S := '';
    K := 0;
    While (E^.d_name[K] <> #0) And (K < 255) Do
    Begin
      S := S + E^.d_name[K];
      Inc(K);
    End;
  Until (S <> '.') And (S <> '..');
  Name := S;
  Sz := PathSize(It.Base + '/' + S);
  IsD := Sz = -2;
  If Sz < 0 Then Sz := 0;
  Size := Sz;
  DirNext := True;
End;
{$ENDIF}

Procedure DirClose(Var It : TDirIt);
Begin
  {$IFDEF OS2PC}
  If It.H <> -1 Then Dummy := DosFindClose(It.H);
  It.H := -1;
  {$ELSE}
  If It.D <> Nil Then fpCloseDir(It.D^);
  It.D := Nil;
  {$ENDIF}
End;

{ ---- sockets ---- }

Function IpStr(Ip : LongInt) : String;
Var S, T : String; K : LongInt;
Begin
  S := '';
  For K := 3 DownTo 0 Do
  Begin
    Str((Ip Shr (K * 8)) And 255, T);
    S := S + T;
    If K > 0 Then S := S + '.';
  End;
  IpStr := S;
End;

{ a.b.c.d -> adresse (0 : pas une adresse) }
Function ParseIp(S : String) : LongInt;
Var K, V, N, Ip : LongInt; Ok : Boolean;
Begin
  ParseIp := 0;
  Ip := 0; V := 0; N := 0; Ok := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] In ['0'..'9'] Then
    Begin
      V := V * 10 + Ord(S[K]) - 48;
      If V > 255 Then Exit;
      Ok := True;
    End
    Else If (S[K] = '.') And Ok Then
    Begin
      Ip := (Ip Shl 8) Or V;
      V := 0; Inc(N); Ok := False;
    End
    Else Exit;
  End;
  If (N <> 3) Or Not Ok Then Exit;
  ParseIp := (Ip Shl 8) Or V;
End;

{$IFDEF OS2PC}
Procedure MkAddr(Var A : Array Of Byte; Ip, Port : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2;
  A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := (Ip Shr 24) And 255; A[5] := (Ip Shr 16) And 255;
  A[6] := (Ip Shr 8) And 255; A[7] := Ip And 255;
End;
{$ELSE}
Procedure MkAddr(Var A : TInetSockAddr; Ip, Port : LongInt);
Begin
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET;
  A.sin_port := htons(Word(Port));
  A.sin_addr.s_addr := htonl(LongWord(Ip));
End;
{$ENDIF}

Function NetInit : Boolean;
Begin
  {$IFDEF OS2PC}
  If Not NetReady Then NetReady := sock_init = 0;
  NetInit := NetReady;
  {$ELSE}
  NetInit := True;
  {$ENDIF}
End;

{ adresse d'un nom (0 : introuvable) }
Function Resolve(Host : String) : LongInt;
Var Ip : LongInt;
{$IFDEF OS2PC}
    R, P : LongInt; Hb : Array[0..299] Of Byte;
{$ELSE}
    Ha : Array[0..3] Of THostAddr; N : LongInt;
{$ENDIF}
Begin
  Ip := ParseIp(Host);
  If (Ip = 0) And ((Host = 'localhost') Or (Host = 'LOCALHOST')) Then Ip := $7F000001;
  If Ip = 0 Then
  Begin
    LockD;
    {$IFDEF OS2PC}
    PutZB(Hb, Host);
    R := so_gethostbyname(LongInt(@Hb));
    If R <> 0 Then
    Begin
      P := PLongs(PLongs(R + 16)^[0])^[0];
      If P <> 0 Then
        Ip := (PBytes(P)^[0] Shl 24) Or (PBytes(P)^[1] Shl 16) Or (PBytes(P)^[2] Shl 8) Or PBytes(P)^[3];
    End;
    {$ELSE}
    N := ResolveName(Host, Ha);
    If N > 0 Then Ip := LongInt(NToHl(Ha[0].s_addr));
    {$ENDIF}
    UnlockD;
  End;
  Resolve := Ip;
End;

{ connexion TCP (bloquante) ; -1 : echec }
Function TcpConnect(Ip, Port : LongInt) : LongInt;
Var S : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  TcpConnect := -1;
  {$IFDEF OS2PC}
  If Not NetInit Then Exit;
  S := so_socket(2, 1, 0);
  If S < 0 Then Exit;
  MkAddr(A, Ip, Port);
  If so_connect(S, LongInt(@A), 16) <> 0 Then
  Begin
    Dummy := so_close(S);
    Exit;
  End;
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Exit;
  MkAddr(A, Ip, Port);
  If fpConnect(S, @A, SizeOf(A)) <> 0 Then
  Begin
    fpClose(S);
    Exit;
  End;
  {$ENDIF}
  TcpConnect := S;
End;

Procedure SockNb(S : LongInt);
Var V : LongInt;
Begin
  V := 1;
  {$IFDEF OS2PC}
  Dummy := so_ioctl(S, $8004667E, LongInt(@V), 4);
  {$ELSE}
  V := fpFcntl(S, F_GETFL);
  fpFcntl(S, F_SETFL, V Or O_NONBLOCK);
  {$ENDIF}
End;

Procedure SockClose(S : LongInt);
Begin
  If S < 0 Then Exit;
  {$IFDEF OS2PC}
  Dummy := so_close(S);
  {$ELSE}
  fpShutdown(S, 2);
  fpClose(S);
  {$ENDIF}
End;

{ envoyer (non bloquant) : octets partis, 0 si le tampon est plein, -1 erreur }
Function SockSend(S : LongInt; P : PBytes; Ofs, N : LongInt) : LongInt;
Var R, E : LongInt;
Begin
  If N <= 0 Then
  Begin
    SockSend := 0;
    Exit;
  End;
  {$IFDEF OS2PC}
  R := so_send(S, LongInt(@P^[Ofs]), N, 0);
  If R < 0 Then
  Begin
    E := so_errno;
    If E = 10035 Then R := 0;
  End;
  {$ELSE}
  R := fpSend(S, @P^[Ofs], N, MSG_NOSIGNAL);
  If R < 0 Then
  Begin
    E := fpGetErrno;
    If (E = ESysEAGAIN) Or (E = ESysEINTR) Then R := 0;
  End;
  {$ENDIF}
  SockSend := R;
End;

{ recevoir (non bloquant) : >0 octets, 0 fermee, -1 erreur, -2 rien }
Function SockRecv(S : LongInt; P : PBytes; Ofs, N : LongInt) : LongInt;
Var R, E : LongInt;
Begin
  {$IFDEF OS2PC}
  R := so_recv(S, LongInt(@P^[Ofs]), N, 0);
  If R < 0 Then
  Begin
    E := so_errno;
    If E = 10035 Then R := -2;
  End;
  {$ELSE}
  R := fpRecv(S, @P^[Ofs], N, 0);
  If R < 0 Then
  Begin
    E := fpGetErrno;
    If (E = ESysEAGAIN) Or (E = ESysEINTR) Then R := -2;
  End;
  {$ENDIF}
  SockRecv := R;
End;

{ attente de lecture sur N sockets (SelS) : SelR[i] vrai si pret }
Var
  SelS : Array[0..MaxPeer + 3] Of LongInt;
  SelR : Array[0..MaxPeer + 3] Of Boolean;

Function WaitRead(N, Ms : LongInt) : LongInt;
Var K, R : LongInt;
{$IFDEF OS2PC}
    A : Array[0..MaxPeer + 3] Of LongInt;
{$ELSE}
    Fs : TFDSet; Tv : TTimeVal; Mx : LongInt;
{$ENDIF}
Begin
  For K := 0 To N - 1 Do SelR[K] := False;
  If N <= 0 Then
  Begin
    Snooze(Ms);
    WaitRead := 0;
    Exit;
  End;
  {$IFDEF OS2PC}
  For K := 0 To N - 1 Do A[K] := SelS[K];
  R := so_select(LongInt(@A), N, 0, 0, Ms);
  If R > 0 Then
    For K := 0 To N - 1 Do SelR[K] := A[K] <> -1;
  {$ELSE}
  fpFD_ZERO(Fs);
  Mx := 0;
  For K := 0 To N - 1 Do
  Begin
    fpFD_SET(SelS[K], Fs);
    If SelS[K] > Mx Then Mx := SelS[K];
  End;
  Tv.tv_sec := Ms Div 1000;
  Tv.tv_usec := (Ms Mod 1000) * 1000;
  R := fpSelect(Mx + 1, @Fs, Nil, Nil, @Tv);
  If R > 0 Then
    For K := 0 To N - 1 Do SelR[K] := fpFD_ISSET(SelS[K], Fs) <> 0;
  {$ENDIF}
  If R < 0 Then
  Begin
    { un socket invalide : on attend un peu et on repartira }
    Snooze(10);
  End;
  WaitRead := R;
End;

{ un seul socket : pret a lire dans Ms ? }
Function ReadyIn(S, Ms : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : Array[0..0] Of LongInt;
Begin
  A[0] := S;
  ReadyIn := so_select(LongInt(@A), 1, 0, 0, Ms) > 0;
End;
{$ELSE}
Var Fs : TFDSet; Tv : TTimeVal;
Begin
  fpFD_ZERO(Fs);
  fpFD_SET(S, Fs);
  Tv.tv_sec := Ms Div 1000;
  Tv.tv_usec := (Ms Mod 1000) * 1000;
  ReadyIn := fpSelect(S + 1, @Fs, Nil, Nil, @Tv) > 0;
End;
{$ENDIF}

{ socket d'ecoute ; -1 : echec }
Function TcpListen(Port : LongInt) : LongInt;
Var S : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte;
{$ELSE}
    A : TInetSockAddr; V : LongInt;
{$ENDIF}
Begin
  TcpListen := -1;
  {$IFDEF OS2PC}
  If Not NetInit Then Exit;
  S := so_socket(2, 1, 0);
  If S < 0 Then Exit;
  MkAddr(A, 0, Port);
  If (so_bind(S, LongInt(@A), 16) <> 0) Or (so_listen(S, 12) <> 0) Then
  Begin
    Dummy := so_close(S);
    Exit;
  End;
  SockNb(S);
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Exit;
  V := 1;
  fpSetSockOpt(S, SOL_SOCKET, SO_REUSEADDR, @V, SizeOf(V));
  MkAddr(A, 0, Port);
  If (fpBind(S, @A, SizeOf(A)) <> 0) Or (fpListen(S, 16) <> 0) Then
  Begin
    fpClose(S);
    Exit;
  End;
  SockNb(S);
  {$ENDIF}
  TcpListen := S;
End;

{ connexion entrante (non bloquant) ; -1 : aucune }
Function TcpAccept(L : LongInt; Var Ip, Port : LongInt) : LongInt;
Var S : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; AL : LongInt;
{$ELSE}
    A : TInetSockAddr; AL : TSockLen;
{$ENDIF}
Begin
  FillChar(A, SizeOf(A), 0);
  AL := 16;
  {$IFDEF OS2PC}
  S := so_accept(L, LongInt(@A), LongInt(@AL));
  If S >= 0 Then
  Begin
    Port := (A[2] Shl 8) Or A[3];
    Ip := (A[4] Shl 24) Or (A[5] Shl 16) Or (A[6] Shl 8) Or A[7];
  End;
  {$ELSE}
  AL := SizeOf(A);
  S := fpAccept(L, @A, @AL);
  If S >= 0 Then
  Begin
    Port := ntohs(A.sin_port);
    Ip := LongInt(ntohl(A.sin_addr.s_addr));
  End;
  {$ENDIF}
  If S < 0 Then S := -1;
  TcpAccept := S;
End;

{ ---- UDP ---- }

Function UdpOpen : LongInt;
Begin
  {$IFDEF OS2PC}
  If Not NetInit Then
  Begin
    UdpOpen := -1;
    Exit;
  End;
  UdpOpen := so_socket(2, 2, 0);
  {$ELSE}
  UdpOpen := fpSocket(AF_INET, SOCK_DGRAM, 0);
  {$ENDIF}
End;

Function UdpSendTo(S, Ip, Port : LongInt; P : PBytes; N : LongInt) : Boolean;
Var
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  MkAddr(A, Ip, Port);
  {$IFDEF OS2PC}
  UdpSendTo := so_sendto(S, LongInt(P), N, 0, LongInt(@A), 16) = N;
  {$ELSE}
  UdpSendTo := fpSendTo(S, P, N, 0, @A, SizeOf(A)) = N;
  {$ENDIF}
End;

{ datagramme attendu Ms au plus ; -1 : rien }
Function UdpRecv(S : LongInt; P : PBytes; Cap, Ms : LongInt) : LongInt;
Var R : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; AL : LongInt;
{$ELSE}
    A : TInetSockAddr; AL : TSockLen;
{$ENDIF}
Begin
  UdpRecv := -1;
  If Not ReadyIn(S, Ms) Then Exit;
  AL := 16;
  {$IFDEF OS2PC}
  R := so_recvfrom(S, LongInt(P), Cap, 0, LongInt(@A), LongInt(@AL));
  {$ELSE}
  AL := SizeOf(A);
  R := fpRecvFrom(S, P, Cap, 0, @A, @AL);
  {$ENDIF}
  If R >= 0 Then UdpRecv := R;
End;

{ ---- texte vers la console ou COM1 ---- }

Procedure OutLine(S : String);
Begin
  {$IFDEF OS2PC}
  If TestMode Then ComLog(S);
  {$ELSE}
  WriteLn(S);
  {$ENDIF}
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

Function SInt(S : String; Df : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(S, V, E);
  If (E <> 0) Or (S = '') Then V := Df;
  SInt := V;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function LowS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z'] Then S[K] := Chr(Ord(S[K]) + 32);
  LowS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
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

Const
  HexD : Array[0..15] Of Char = ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f');

Function Hex2(V : LongInt) : String;
Begin
  Hex2 := HexD[(V Shr 4) And 15] + HexD[V And 15];
End;

Function HashHex(Var H : THash) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To 19 Do S := S + Hex2(H[K]);
  HashHex := S;
End;

Function HexVal(C : Char) : LongInt;
Begin
  Case C Of
    '0'..'9' : HexVal := Ord(C) - 48;
    'a'..'f' : HexVal := Ord(C) - 87;
    'A'..'F' : HexVal := Ord(C) - 55;
  Else
    HexVal := -1;
  End;
End;

Function SameHash(Var A, B : THash) : Boolean;
Var K : LongInt;
Begin
  SameHash := False;
  For K := 0 To 19 Do If A[K] <> B[K] Then Exit;
  SameHash := True;
End;

{ un dixieme : 12,3 }
Function Dec1(V, Unit_ : LongInt) : String;
Var I, F : LongInt;
Begin
  I := V Div Unit_;
  F := ((V Mod Unit_) * 10) Div Unit_;
  Dec1 := IStr(I) + ',' + IStr(F);
End;

Function SizeStr(N : LongInt) : String;
Begin
  If N < 0 Then SizeStr := '?'
  Else If N < 1024 Then SizeStr := IStr(N) + ' o'
  Else If N < 1048576 Then SizeStr := Dec1(N, 1024) + ' Ko'
  Else If N < 1073741824 Then SizeStr := Dec1(N Div 1024, 1024) + ' Mo'
  Else SizeStr := Dec1(N Div 1048576, 1024) + ' Go';
End;

{ taille en Ko -> texte }
Function SizeK(K : LongInt) : String;
Begin
  If K < 1024 Then SizeK := IStr(K) + ' Ko'
  Else If K < 1048576 Then SizeK := Dec1(K, 1024) + ' Mo'
  Else SizeK := Dec1(K Div 1024, 1024) + ' Go';
End;

Function RateStr(B : LongInt) : String;
Begin
  If B <= 0 Then RateStr := '0'
  Else RateStr := Dec1(B, 1024);
End;

Function EtaStr(S : LongInt) : String;
Begin
  If S < 0 Then EtaStr := ''
  Else If S < 60 Then EtaStr := IStr(S) + 's'
  Else If S < 3600 Then EtaStr := IStr(S Div 60) + 'm' + Two(S Mod 60) + 's'
  Else If S < 86400 Then EtaStr := IStr(S Div 3600) + 'h' + Two((S Div 60) Mod 60) + 'm'
  Else If S < 8640000 Then EtaStr := IStr(S Div 86400) + 'j' + Two((S Div 3600) Mod 24) + 'h'
  Else EtaStr := '-';
End;

{ pour mille -> 12,3 % }
Function PmStr(P : LongInt) : String;
Begin
  PmStr := IStr(P Div 10) + ',' + IStr(P Mod 10) + ' %';
End;

{ ratio en centiemes -> 1,25 }
Function RatioStr(R : LongInt) : String;
Begin
  RatioStr := IStr(R Div 100) + ',' + Two(R Mod 100);
End;

{ 1,5 ou 1.5 -> 150 }
Function ParseRatio(S : String) : LongInt;
Var K, I, F, D : LongInt; Ok : Boolean;
Begin
  S := TrimS(S);
  I := 0; F := 0; D := 0; Ok := False;
  K := 1;
  While (K <= Length(S)) And (S[K] In ['0'..'9']) Do
  Begin
    I := I * 10 + Ord(S[K]) - 48;
    Ok := True;
    Inc(K);
  End;
  If (K <= Length(S)) And ((S[K] = ',') Or (S[K] = '.')) Then
  Begin
    Inc(K);
    While (K <= Length(S)) And (S[K] In ['0'..'9']) Do
    Begin
      If D < 2 Then
      Begin
        F := F * 10 + Ord(S[K]) - 48;
        Inc(D);
      End;
      Ok := True;
      Inc(K);
    End;
  End;
  If D = 1 Then F := F * 10;
  If Not Ok Or (I > 1000) Then ParseRatio := -1 Else ParseRatio := I * 100 + F;
End;

{ ---- conversion de texte ---- }

Const
  { Latin-1 (A0h a FFh) -> page 850 }
  L850 : Array[160..255] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238, 248, 241, 253,
    252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168, 183, 181, 182, 199, 142, 143,
    146, 128, 212, 144, 210, 211, 222, 214, 215, 216, 209, 165, 227, 224, 226, 229, 153, 158, 157,
    235, 233, 234, 154, 237, 232, 225, 133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137,
    141, 161, 140, 139, 208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231,
    152);

{ texte UTF-8 (ou Latin-1 s'il n'est pas valide) -> page 850 ; Bad : caractere des absents }
Function Utf8To850(S : String; Bad : Char) : String;
Var I, B, U, Need, C : LongInt; R : String; Ok : Boolean;
Begin
  { UTF-8 valide ? }
  Ok := True; I := 1;
  While (I <= Length(S)) And Ok Do
  Begin
    B := Ord(S[I]);
    If B < $80 Then Need := 0
    Else If (B And $E0) = $C0 Then Need := 1
    Else If (B And $F0) = $E0 Then Need := 2
    Else If (B And $F8) = $F0 Then Need := 3
    Else Ok := False;
    Inc(I);
    While Ok And (Need > 0) Do
    Begin
      If (I > Length(S)) Or ((Ord(S[I]) And $C0) <> $80) Then Ok := False;
      Inc(I); Dec(Need);
    End;
  End;
  R := ''; I := 1;
  While I <= Length(S) Do
  Begin
    B := Ord(S[I]);
    Inc(I);
    If B < $80 Then C := B
    Else If Not Ok Then
    Begin
      If B >= 160 Then C := L850[B] Else C := Ord(Bad);
    End
    Else
    Begin
      If (B And $E0) = $C0 Then
      Begin
        U := B And $1F; Need := 1;
      End
      Else If (B And $F0) = $E0 Then
      Begin
        U := B And $0F; Need := 2;
      End
      Else
      Begin
        U := B And $07; Need := 3;
      End;
      While (Need > 0) And (I <= Length(S)) Do
      Begin
        U := (U Shl 6) Or (Ord(S[I]) And $3F);
        Inc(I); Dec(Need);
      End;
      If (U >= 160) And (U <= 255) Then C := L850[U]
      Else If (U = $2018) Or (U = $2019) Then C := 39
      Else If (U = $201C) Or (U = $201D) Then C := 34
      Else If (U = $2013) Or (U = $2014) Then C := 45
      Else C := Ord(Bad);
    End;
    If Length(R) < 255 Then R := R + Chr(C);
  End;
  Utf8To850 := R;
End;

{ page 850 -> UTF-8 (affichage sous Linux, noms des fichiers d'un torrent cree) }
Function C850U(S : String) : String;
Var K, J, U : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then R := R + S[K]
    Else
    Begin
      U := Ord('_');
      For J := 160 To 255 Do If L850[J] = Ord(S[K]) Then U := J;
      If U < 128 Then R := R + Chr(U)
      Else R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F));
    End;
  End;
  C850U := R;
End;

{ noms : page 850 sous OS/2, deja en UTF-8 sous Linux }
Function Cp850ToUtf8(S : String) : String;
Begin
  {$IFDEF OS2PC}
  Cp850ToUtf8 := C850U(S);
  {$ELSE}
  Cp850ToUtf8 := S;
  {$ENDIF}
End;

{ un nom de fichier venu d'un torrent : caracteres interdits remplaces }
Function SafeComp(S : String) : String;
Var K : LongInt;
Begin
  {$IFDEF OS2PC}
  S := Utf8To850(S, '_');
  For K := 1 To Length(S) Do
    If (S[K] < ' ') Or (S[K] In ['<', '>', ':', '"', '/', '\', '|', '?', '*']) Then S[K] := '_';
  While (S <> '') And ((S[Length(S)] = '.') Or (S[Length(S)] = ' ')) Do Delete(S, Length(S), 1);
  {$ELSE}
  For K := 1 To Length(S) Do
    If (S[K] < ' ') Or (S[K] = '/') Then S[K] := '_';
  {$ENDIF}
  If (S = '') Or (S = '.') Or (S = '..') Then S := '_';
  SafeComp := S;
End;

{ ==================================================================== }
{ Journal                                                               }
{ ==================================================================== }

{ appele avec le semaphore general pris }
Procedure LogAdd(U : LongInt; S : String);
Var K : LongInt;
Begin
  K := LogSeq Mod MaxLog;
  LogS[K] := Copy(S, 1, 120);
  LogT[K] := ClockStr;
  LogU[K] := U;
  Inc(LogSeq);
  If LogN < MaxLog Then Inc(LogN);
  {$IFDEF OS2PC}
  If TestMode Then ComLog('TORRENT ' + LogT[K] + ' ' + S);
  {$ELSE}
  If ConsoleMode Then
  Begin
    WriteLn('  ', LogT[K], ' ', C850U(S));
    Flush(Output);
  End;
  {$ENDIF}
End;

Procedure SetNotice(S : String);
Begin
  Notice := S;
  Inc(NoticeSeq);
End;

{ ==================================================================== }
{ SHA-1                                                                 }
{ ==================================================================== }

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H0 := $67452301; C.H1 := LongInt($EFCDAB89); C.H2 := LongInt($98BADCFE);
  C.H3 := $10325476; C.H4 := LongInt($C3D2E1F0);
  C.BN := 0; C.Len := 0;
End;

{$IFDEF OS2PC}
{ compression d'un bloc de 64 octets (P^[O..O+63]) : assembleur 386
  deroule repris du Client Git (GITCLI.PAS) ; C [ebp+16], P [ebp+12],
  O [ebp+8] ; C.W recoit le message etendu. }
Procedure Sha1Run(Var C : TSha1; P : PBytes; O : LongInt);
Begin
  asm
    push esi
    push edi
    push ebx
    push ebp
    mov edi,[ebp+16]
    mov esi,[ebp+12]
    add esi,[ebp+8]
    mov eax,[esi+0]
    bswap eax
    mov [edi+20],eax
    mov eax,[esi+4]
    bswap eax
    mov [edi+24],eax
    mov eax,[esi+8]
    bswap eax
    mov [edi+28],eax
    mov eax,[esi+12]
    bswap eax
    mov [edi+32],eax
    mov eax,[esi+16]
    bswap eax
    mov [edi+36],eax
    mov eax,[esi+20]
    bswap eax
    mov [edi+40],eax
    mov eax,[esi+24]
    bswap eax
    mov [edi+44],eax
    mov eax,[esi+28]
    bswap eax
    mov [edi+48],eax
    mov eax,[esi+32]
    bswap eax
    mov [edi+52],eax
    mov eax,[esi+36]
    bswap eax
    mov [edi+56],eax
    mov eax,[esi+40]
    bswap eax
    mov [edi+60],eax
    mov eax,[esi+44]
    bswap eax
    mov [edi+64],eax
    mov eax,[esi+48]
    bswap eax
    mov [edi+68],eax
    mov eax,[esi+52]
    bswap eax
    mov [edi+72],eax
    mov eax,[esi+56]
    bswap eax
    mov [edi+76],eax
    mov eax,[esi+60]
    bswap eax
    mov [edi+80],eax
    mov eax,[edi+72]
    xor eax,[edi+52]
    xor eax,[edi+28]
    xor eax,[edi+20]
    rol eax,1
    mov [edi+84],eax
    mov eax,[edi+76]
    xor eax,[edi+56]
    xor eax,[edi+32]
    xor eax,[edi+24]
    rol eax,1
    mov [edi+88],eax
    mov eax,[edi+80]
    xor eax,[edi+60]
    xor eax,[edi+36]
    xor eax,[edi+28]
    rol eax,1
    mov [edi+92],eax
    mov eax,[edi+84]
    xor eax,[edi+64]
    xor eax,[edi+40]
    xor eax,[edi+32]
    rol eax,1
    mov [edi+96],eax
    mov eax,[edi+88]
    xor eax,[edi+68]
    xor eax,[edi+44]
    xor eax,[edi+36]
    rol eax,1
    mov [edi+100],eax
    mov eax,[edi+92]
    xor eax,[edi+72]
    xor eax,[edi+48]
    xor eax,[edi+40]
    rol eax,1
    mov [edi+104],eax
    mov eax,[edi+96]
    xor eax,[edi+76]
    xor eax,[edi+52]
    xor eax,[edi+44]
    rol eax,1
    mov [edi+108],eax
    mov eax,[edi+100]
    xor eax,[edi+80]
    xor eax,[edi+56]
    xor eax,[edi+48]
    rol eax,1
    mov [edi+112],eax
    mov eax,[edi+104]
    xor eax,[edi+84]
    xor eax,[edi+60]
    xor eax,[edi+52]
    rol eax,1
    mov [edi+116],eax
    mov eax,[edi+108]
    xor eax,[edi+88]
    xor eax,[edi+64]
    xor eax,[edi+56]
    rol eax,1
    mov [edi+120],eax
    mov eax,[edi+112]
    xor eax,[edi+92]
    xor eax,[edi+68]
    xor eax,[edi+60]
    rol eax,1
    mov [edi+124],eax
    mov eax,[edi+116]
    xor eax,[edi+96]
    xor eax,[edi+72]
    xor eax,[edi+64]
    rol eax,1
    mov [edi+128],eax
    mov eax,[edi+120]
    xor eax,[edi+100]
    xor eax,[edi+76]
    xor eax,[edi+68]
    rol eax,1
    mov [edi+132],eax
    mov eax,[edi+124]
    xor eax,[edi+104]
    xor eax,[edi+80]
    xor eax,[edi+72]
    rol eax,1
    mov [edi+136],eax
    mov eax,[edi+128]
    xor eax,[edi+108]
    xor eax,[edi+84]
    xor eax,[edi+76]
    rol eax,1
    mov [edi+140],eax
    mov eax,[edi+132]
    xor eax,[edi+112]
    xor eax,[edi+88]
    xor eax,[edi+80]
    rol eax,1
    mov [edi+144],eax
    mov eax,[edi+136]
    xor eax,[edi+116]
    xor eax,[edi+92]
    xor eax,[edi+84]
    rol eax,1
    mov [edi+148],eax
    mov eax,[edi+140]
    xor eax,[edi+120]
    xor eax,[edi+96]
    xor eax,[edi+88]
    rol eax,1
    mov [edi+152],eax
    mov eax,[edi+144]
    xor eax,[edi+124]
    xor eax,[edi+100]
    xor eax,[edi+92]
    rol eax,1
    mov [edi+156],eax
    mov eax,[edi+148]
    xor eax,[edi+128]
    xor eax,[edi+104]
    xor eax,[edi+96]
    rol eax,1
    mov [edi+160],eax
    mov eax,[edi+152]
    xor eax,[edi+132]
    xor eax,[edi+108]
    xor eax,[edi+100]
    rol eax,1
    mov [edi+164],eax
    mov eax,[edi+156]
    xor eax,[edi+136]
    xor eax,[edi+112]
    xor eax,[edi+104]
    rol eax,1
    mov [edi+168],eax
    mov eax,[edi+160]
    xor eax,[edi+140]
    xor eax,[edi+116]
    xor eax,[edi+108]
    rol eax,1
    mov [edi+172],eax
    mov eax,[edi+164]
    xor eax,[edi+144]
    xor eax,[edi+120]
    xor eax,[edi+112]
    rol eax,1
    mov [edi+176],eax
    mov eax,[edi+168]
    xor eax,[edi+148]
    xor eax,[edi+124]
    xor eax,[edi+116]
    rol eax,1
    mov [edi+180],eax
    mov eax,[edi+172]
    xor eax,[edi+152]
    xor eax,[edi+128]
    xor eax,[edi+120]
    rol eax,1
    mov [edi+184],eax
    mov eax,[edi+176]
    xor eax,[edi+156]
    xor eax,[edi+132]
    xor eax,[edi+124]
    rol eax,1
    mov [edi+188],eax
    mov eax,[edi+180]
    xor eax,[edi+160]
    xor eax,[edi+136]
    xor eax,[edi+128]
    rol eax,1
    mov [edi+192],eax
    mov eax,[edi+184]
    xor eax,[edi+164]
    xor eax,[edi+140]
    xor eax,[edi+132]
    rol eax,1
    mov [edi+196],eax
    mov eax,[edi+188]
    xor eax,[edi+168]
    xor eax,[edi+144]
    xor eax,[edi+136]
    rol eax,1
    mov [edi+200],eax
    mov eax,[edi+192]
    xor eax,[edi+172]
    xor eax,[edi+148]
    xor eax,[edi+140]
    rol eax,1
    mov [edi+204],eax
    mov eax,[edi+196]
    xor eax,[edi+176]
    xor eax,[edi+152]
    xor eax,[edi+144]
    rol eax,1
    mov [edi+208],eax
    mov eax,[edi+200]
    xor eax,[edi+180]
    xor eax,[edi+156]
    xor eax,[edi+148]
    rol eax,1
    mov [edi+212],eax
    mov eax,[edi+204]
    xor eax,[edi+184]
    xor eax,[edi+160]
    xor eax,[edi+152]
    rol eax,1
    mov [edi+216],eax
    mov eax,[edi+208]
    xor eax,[edi+188]
    xor eax,[edi+164]
    xor eax,[edi+156]
    rol eax,1
    mov [edi+220],eax
    mov eax,[edi+212]
    xor eax,[edi+192]
    xor eax,[edi+168]
    xor eax,[edi+160]
    rol eax,1
    mov [edi+224],eax
    mov eax,[edi+216]
    xor eax,[edi+196]
    xor eax,[edi+172]
    xor eax,[edi+164]
    rol eax,1
    mov [edi+228],eax
    mov eax,[edi+220]
    xor eax,[edi+200]
    xor eax,[edi+176]
    xor eax,[edi+168]
    rol eax,1
    mov [edi+232],eax
    mov eax,[edi+224]
    xor eax,[edi+204]
    xor eax,[edi+180]
    xor eax,[edi+172]
    rol eax,1
    mov [edi+236],eax
    mov eax,[edi+228]
    xor eax,[edi+208]
    xor eax,[edi+184]
    xor eax,[edi+176]
    rol eax,1
    mov [edi+240],eax
    mov eax,[edi+232]
    xor eax,[edi+212]
    xor eax,[edi+188]
    xor eax,[edi+180]
    rol eax,1
    mov [edi+244],eax
    mov eax,[edi+236]
    xor eax,[edi+216]
    xor eax,[edi+192]
    xor eax,[edi+184]
    rol eax,1
    mov [edi+248],eax
    mov eax,[edi+240]
    xor eax,[edi+220]
    xor eax,[edi+196]
    xor eax,[edi+188]
    rol eax,1
    mov [edi+252],eax
    mov eax,[edi+244]
    xor eax,[edi+224]
    xor eax,[edi+200]
    xor eax,[edi+192]
    rol eax,1
    mov [edi+256],eax
    mov eax,[edi+248]
    xor eax,[edi+228]
    xor eax,[edi+204]
    xor eax,[edi+196]
    rol eax,1
    mov [edi+260],eax
    mov eax,[edi+252]
    xor eax,[edi+232]
    xor eax,[edi+208]
    xor eax,[edi+200]
    rol eax,1
    mov [edi+264],eax
    mov eax,[edi+256]
    xor eax,[edi+236]
    xor eax,[edi+212]
    xor eax,[edi+204]
    rol eax,1
    mov [edi+268],eax
    mov eax,[edi+260]
    xor eax,[edi+240]
    xor eax,[edi+216]
    xor eax,[edi+208]
    rol eax,1
    mov [edi+272],eax
    mov eax,[edi+264]
    xor eax,[edi+244]
    xor eax,[edi+220]
    xor eax,[edi+212]
    rol eax,1
    mov [edi+276],eax
    mov eax,[edi+268]
    xor eax,[edi+248]
    xor eax,[edi+224]
    xor eax,[edi+216]
    rol eax,1
    mov [edi+280],eax
    mov eax,[edi+272]
    xor eax,[edi+252]
    xor eax,[edi+228]
    xor eax,[edi+220]
    rol eax,1
    mov [edi+284],eax
    mov eax,[edi+276]
    xor eax,[edi+256]
    xor eax,[edi+232]
    xor eax,[edi+224]
    rol eax,1
    mov [edi+288],eax
    mov eax,[edi+280]
    xor eax,[edi+260]
    xor eax,[edi+236]
    xor eax,[edi+228]
    rol eax,1
    mov [edi+292],eax
    mov eax,[edi+284]
    xor eax,[edi+264]
    xor eax,[edi+240]
    xor eax,[edi+232]
    rol eax,1
    mov [edi+296],eax
    mov eax,[edi+288]
    xor eax,[edi+268]
    xor eax,[edi+244]
    xor eax,[edi+236]
    rol eax,1
    mov [edi+300],eax
    mov eax,[edi+292]
    xor eax,[edi+272]
    xor eax,[edi+248]
    xor eax,[edi+240]
    rol eax,1
    mov [edi+304],eax
    mov eax,[edi+296]
    xor eax,[edi+276]
    xor eax,[edi+252]
    xor eax,[edi+244]
    rol eax,1
    mov [edi+308],eax
    mov eax,[edi+300]
    xor eax,[edi+280]
    xor eax,[edi+256]
    xor eax,[edi+248]
    rol eax,1
    mov [edi+312],eax
    mov eax,[edi+304]
    xor eax,[edi+284]
    xor eax,[edi+260]
    xor eax,[edi+252]
    rol eax,1
    mov [edi+316],eax
    mov eax,[edi+308]
    xor eax,[edi+288]
    xor eax,[edi+264]
    xor eax,[edi+256]
    rol eax,1
    mov [edi+320],eax
    mov eax,[edi+312]
    xor eax,[edi+292]
    xor eax,[edi+268]
    xor eax,[edi+260]
    rol eax,1
    mov [edi+324],eax
    mov eax,[edi+316]
    xor eax,[edi+296]
    xor eax,[edi+272]
    xor eax,[edi+264]
    rol eax,1
    mov [edi+328],eax
    mov eax,[edi+320]
    xor eax,[edi+300]
    xor eax,[edi+276]
    xor eax,[edi+268]
    rol eax,1
    mov [edi+332],eax
    mov eax,[edi+324]
    xor eax,[edi+304]
    xor eax,[edi+280]
    xor eax,[edi+272]
    rol eax,1
    mov [edi+336],eax
    mov eax,[edi+0]
    mov ebx,[edi+4]
    mov ecx,[edi+8]
    mov edx,[edi+12]
    mov esi,[edi+16]
    add esi,[edi+20]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+24]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+28]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+32]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+36]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+40]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+44]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+48]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+52]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+56]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+60]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+64]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+68]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+72]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+76]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+80]
    add esi,5A827999h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,ebx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+84]
    add edx,5A827999h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,eax
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+88]
    add ecx,5A827999h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,esi
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+92]
    add ebx,5A827999h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,edx
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+96]
    add eax,5A827999h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,ecx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+100]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+104]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+108]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+112]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+116]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+120]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+124]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+128]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+132]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+136]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+140]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+144]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+148]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+152]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+156]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+160]
    add esi,6ED9EBA1h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+164]
    add edx,6ED9EBA1h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+168]
    add ecx,6ED9EBA1h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+172]
    add ebx,6ED9EBA1h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+176]
    add eax,6ED9EBA1h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+180]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+184]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+188]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+192]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+196]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+200]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+204]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+208]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+212]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+216]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+220]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+224]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+228]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+232]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+236]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+240]
    add esi,08F1BBCDCh
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    and ebp,edx
    add esi,ebp
    mov ebp,ebx
    and ebp,ecx
    add esi,ebp
    rol ebx,30
    add edx,[edi+244]
    add edx,08F1BBCDCh
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    and ebp,ecx
    add edx,ebp
    mov ebp,eax
    and ebp,ebx
    add edx,ebp
    rol eax,30
    add ecx,[edi+248]
    add ecx,08F1BBCDCh
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    and ebp,ebx
    add ecx,ebp
    mov ebp,esi
    and ebp,eax
    add ecx,ebp
    rol esi,30
    add ebx,[edi+252]
    add ebx,08F1BBCDCh
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    and ebp,eax
    add ebx,ebp
    mov ebp,edx
    and ebp,esi
    add ebx,ebp
    rol edx,30
    add eax,[edi+256]
    add eax,08F1BBCDCh
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    and ebp,esi
    add eax,ebp
    mov ebp,ecx
    and ebp,edx
    add eax,ebp
    rol ecx,30
    add esi,[edi+260]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+264]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+268]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+272]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+276]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+280]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+284]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+288]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+292]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+296]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+300]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+304]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+308]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+312]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+316]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add esi,[edi+320]
    add esi,0CA62C1D6h
    mov ebp,eax
    rol ebp,5
    add esi,ebp
    mov ebp,ebx
    xor ebp,ecx
    xor ebp,edx
    add esi,ebp
    rol ebx,30
    add edx,[edi+324]
    add edx,0CA62C1D6h
    mov ebp,esi
    rol ebp,5
    add edx,ebp
    mov ebp,eax
    xor ebp,ebx
    xor ebp,ecx
    add edx,ebp
    rol eax,30
    add ecx,[edi+328]
    add ecx,0CA62C1D6h
    mov ebp,edx
    rol ebp,5
    add ecx,ebp
    mov ebp,esi
    xor ebp,eax
    xor ebp,ebx
    add ecx,ebp
    rol esi,30
    add ebx,[edi+332]
    add ebx,0CA62C1D6h
    mov ebp,ecx
    rol ebp,5
    add ebx,ebp
    mov ebp,edx
    xor ebp,esi
    xor ebp,eax
    add ebx,ebp
    rol edx,30
    add eax,[edi+336]
    add eax,0CA62C1D6h
    mov ebp,ebx
    rol ebp,5
    add eax,ebp
    mov ebp,ecx
    xor ebp,edx
    xor ebp,esi
    add eax,ebp
    rol ecx,30
    add [edi+0],eax
    add [edi+4],ebx
    add [edi+8],ecx
    add [edi+12],edx
    add [edi+16],esi
    pop ebp
    pop ebx
    pop edi
    pop esi
  end;
End;
{$ELSE}
Procedure Sha1Run(Var C : TSha1; P : PBytes; O : LongInt);
Var A, B, Cc, D, E, T : LongWord; I : LongInt; W : Array[0..79] Of LongWord;
Begin
  For I := 0 To 15 Do
    W[I] := (LongWord(P^[O + I * 4]) Shl 24) Or (LongWord(P^[O + I * 4 + 1]) Shl 16) Or
            (LongWord(P^[O + I * 4 + 2]) Shl 8) Or LongWord(P^[O + I * 4 + 3]);
  For I := 16 To 79 Do
  Begin
    T := W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16];
    W[I] := LongWord((T Shl 1) Or (T Shr 31));
  End;
  A := LongWord(C.H0); B := LongWord(C.H1); Cc := LongWord(C.H2); D := LongWord(C.H3); E := LongWord(C.H4);
  For I := 0 To 79 Do
  Begin
    If I < 20 Then T := LongWord(((B And Cc) Or ((Not B) And D)) + $5A827999)
    Else If I < 40 Then T := LongWord((B Xor Cc Xor D) + $6ED9EBA1)
    Else If I < 60 Then T := LongWord(((B And Cc) Or (B And D) Or (Cc And D)) + $8F1BBCDC)
    Else T := LongWord((B Xor Cc Xor D) + $CA62C1D6);
    T := LongWord(T + LongWord((A Shl 5) Or (A Shr 27)) + E + W[I]);
    E := D; D := Cc; Cc := LongWord((B Shl 30) Or (B Shr 2)); B := A; A := T;
  End;
  C.H0 := LongInt(LongWord(C.H0) + A); C.H1 := LongInt(LongWord(C.H1) + B);
  C.H2 := LongInt(LongWord(C.H2) + Cc); C.H3 := LongInt(LongWord(C.H3) + D);
  C.H4 := LongInt(LongWord(C.H4) + E);
End;
{$ENDIF}

Procedure Sha1Upd(Var C : TSha1; P : PBytes; Ofs, N : LongInt);
Var I, E : LongInt;
Begin
  I := Ofs; E := Ofs + N;
  While I < E Do
  Begin
    If (C.BN = 0) And (E - I >= 64) Then
    Begin
      Sha1Run(C, P, I);
      I := I + 64;
    End
    Else
    Begin
      C.Blk[C.BN] := P^[I];
      Inc(C.BN); Inc(I);
      If C.BN = 64 Then
      Begin
        Sha1Run(C, PBytes(@C.Blk), 0);
        C.BN := 0;
      End;
    End;
  End;
  C.Len := C.Len + N;
End;

Procedure Sha1Byte(Var C : TSha1; V : LongInt);
Begin
  C.Blk[C.BN] := V;
  Inc(C.BN);
  If C.BN = 64 Then
  Begin
    Sha1Run(C, PBytes(@C.Blk), 0);
    C.BN := 0;
  End;
End;

Procedure Sha1Put(Var H : THash; V, At : LongInt);
Begin
  H[At] := (V Shr 24) And 255; H[At + 1] := (V Shr 16) And 255;
  H[At + 2] := (V Shr 8) And 255; H[At + 3] := V And 255;
End;

Procedure Sha1Final(Var C : TSha1; Var H : THash);
Var L, I : LongInt;
Begin
  L := C.Len;
  Sha1Byte(C, $80);
  While C.BN <> 56 Do Sha1Byte(C, 0);
  For I := 0 To 2 Do Sha1Byte(C, 0);
  Sha1Byte(C, (L Shr 29) And 7);
  Sha1Byte(C, (L Shr 21) And 255);
  Sha1Byte(C, (L Shr 13) And 255);
  Sha1Byte(C, (L Shr 5) And 255);
  Sha1Byte(C, (L Shl 3) And 255);
  Sha1Put(H, C.H0, 0); Sha1Put(H, C.H1, 4); Sha1Put(H, C.H2, 8);
  Sha1Put(H, C.H3, 12); Sha1Put(H, C.H4, 16);
End;

Procedure Sha1Mem(P : PBytes; Ofs, N : LongInt; Var H : THash);
Var C : TSha1;
Begin
  Sha1Init(C);
  Sha1Upd(C, P, Ofs, N);
  Sha1Final(C, H);
End;

{ ==================================================================== }
{ Bencode                                                               }
{ B^[P..Len-1] ; chaque fonction rend la position qui suit l'element    }
{ ==================================================================== }

Function BeDigits(B : PBytes; Var P : LongInt; Len : LongInt; Var V : LongInt) : Boolean;
Var Ok : Boolean;
Begin
  V := 0; Ok := False;
  While (P < Len) And (B^[P] >= 48) And (B^[P] <= 57) Do
  Begin
    If V < 100000000 Then V := V * 10 + B^[P] - 48 Else V := 1000000000;
    Inc(P);
    Ok := True;
  End;
  BeDigits := Ok;
End;

{ fin de l'element qui commence en P (-1 : mal forme) }
Function BeEnd(B : PBytes; P, Len, Depth : LongInt) : LongInt;
Var V, R : LongInt;
Begin
  BeEnd := -1;
  If (P >= Len) Or (Depth > 64) Then Exit;
  Case Chr(B^[P]) Of
    'i' :
      Begin
        Inc(P);
        If (P < Len) And (B^[P] = Ord('-')) Then Inc(P);
        If Not BeDigits(B, P, Len, V) Then Exit;
        If (P >= Len) Or (B^[P] <> Ord('e')) Then Exit;
        BeEnd := P + 1;
      End;
    'l', 'd' :
      Begin
        Inc(P);
        While (P < Len) And (B^[P] <> Ord('e')) Do
        Begin
          R := BeEnd(B, P, Len, Depth + 1);
          If R < 0 Then Exit;
          P := R;
        End;
        If P >= Len Then Exit;
        BeEnd := P + 1;
      End;
    '0'..'9' :
      Begin
        If Not BeDigits(B, P, Len, V) Then Exit;
        If (P >= Len) Or (B^[P] <> Ord(':')) Then Exit;
        Inc(P);
        If (V < 0) Or (P + V > Len) Then Exit;
        BeEnd := P + V;
      End;
  End;
End;

{ chaine en P : debut et longueur }
Function BeStr(B : PBytes; P, Len : LongInt; Var SO, SL : LongInt) : Boolean;
Var V : LongInt;
Begin
  BeStr := False;
  If (P >= Len) Or (B^[P] < 48) Or (B^[P] > 57) Then Exit;
  If Not BeDigits(B, P, Len, V) Then Exit;
  If (P >= Len) Or (B^[P] <> Ord(':')) Then Exit;
  Inc(P);
  If P + V > Len Then Exit;
  SO := P; SL := V;
  BeStr := True;
End;

Function BeStrS(B : PBytes; P, Len : LongInt) : String;
Var SO, SL, K : LongInt; S : String;
Begin
  S := '';
  If BeStr(B, P, Len, SO, SL) Then
    For K := 0 To MinI(SL, 255) - 1 Do S := S + Chr(B^[SO + K]);
  BeStrS := S;
End;

{ entier en P ; Big : depasse 2^31 - 1 }
Function BeInt(B : PBytes; P, Len : LongInt; Var V : LongInt; Var Big : Boolean) : Boolean;
Var Neg : Boolean; N : LongInt;
Begin
  BeInt := False;
  Big := False;
  V := 0;
  If (P >= Len) Or (B^[P] <> Ord('i')) Then Exit;
  Inc(P);
  Neg := False;
  If (P < Len) And (B^[P] = Ord('-')) Then
  Begin
    Neg := True;
    Inc(P);
  End;
  N := 0;
  While (P < Len) And (B^[P] >= 48) And (B^[P] <= 57) Do
  Begin
    If V > 214748363 Then Big := True
    Else V := V * 10 + B^[P] - 48;
    Inc(P); Inc(N);
  End;
  If (N = 0) Or (P >= Len) Or (B^[P] <> Ord('e')) Then Exit;
  If Neg Then V := -V;
  BeInt := True;
End;

Function BeIntV(B : PBytes; P, Len, Df : LongInt) : LongInt;
Var V : LongInt; Big : Boolean;
Begin
  If (P >= 0) And BeInt(B, P, Len, V, Big) And Not Big Then BeIntV := V Else BeIntV := Df;
End;

{ valeur de la cle Key du dictionnaire en P (-1 : absente) }
Function BeFind(B : PBytes; P, Len : LongInt; Key : String) : LongInt;
Var SO, SL, K, Q : LongInt; Same : Boolean;
Begin
  BeFind := -1;
  If (P < 0) Or (P >= Len) Or (B^[P] <> Ord('d')) Then Exit;
  Inc(P);
  While (P < Len) And (B^[P] <> Ord('e')) Do
  Begin
    If Not BeStr(B, P, Len, SO, SL) Then Exit;
    Q := SO + SL;
    Same := SL = Length(Key);
    If Same Then
      For K := 0 To SL - 1 Do
        If B^[SO + K] <> Ord(Key[K + 1]) Then Same := False;
    If Same Then
    Begin
      BeFind := Q;
      Exit;
    End;
    P := BeEnd(B, Q, Len, 1);
    If P < 0 Then Exit;
  End;
End;

{ ---- construction d'un texte bencode ---- }

Type
  TBld = Record
    P : PBytes;
    Len, Cap : LongInt;
    Bad : Boolean;
  End;

Procedure BldInit(Var X : TBld; Cap : LongInt);
Begin
  X.P := MemAlloc(Cap);
  X.Cap := Cap; X.Len := 0;
  X.Bad := X.P = Nil;
End;

Procedure BldRaw(Var X : TBld; Src : PBytes; Ofs, N : LongInt);
Begin
  If X.Bad Or (N <= 0) Then Exit;
  If X.Len + N > X.Cap Then
  Begin
    X.Bad := True;
    Exit;
  End;
  Move(Src^[Ofs], X.P^[X.Len], N);
  X.Len := X.Len + N;
End;

Procedure BldS(Var X : TBld; S : String);
Var K : LongInt;
Begin
  If X.Bad Then Exit;
  If X.Len + Length(S) > X.Cap Then
  Begin
    X.Bad := True;
    Exit;
  End;
  For K := 1 To Length(S) Do X.P^[X.Len + K - 1] := Ord(S[K]);
  X.Len := X.Len + Length(S);
End;

Procedure BldStr(Var X : TBld; S : String);
Begin
  BldS(X, IStr(Length(S)) + ':' + S);
End;

Procedure BldInt(Var X : TBld; V : LongInt);
Begin
  BldS(X, 'i' + IStr(V) + 'e');
End;

{ ==================================================================== }
{ Adresses (URL) et codage %XX                                          }
{ ==================================================================== }

Function UrlEnc(P : PBytes; Ofs, N : LongInt) : String;
Var K, C : LongInt; S : String;
Begin
  S := '';
  For K := 0 To N - 1 Do
  Begin
    C := P^[Ofs + K];
    If Chr(C) In ['A'..'Z', 'a'..'z', '0'..'9', '.', '-', '_', '~'] Then S := S + Chr(C)
    Else S := S + '%' + UpS(Hex2(C));
  End;
  UrlEnc := S;
End;

Function UrlDec(S : String) : String;
Var K, A, B : LongInt; R : String;
Begin
  R := ''; K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) Then
    Begin
      A := HexVal(S[K + 1]); B := HexVal(S[K + 2]);
      If (A >= 0) And (B >= 0) Then
      Begin
        R := R + Chr(A * 16 + B);
        K := K + 3;
        Continue;
      End;
    End;
    If S[K] = '+' Then R := R + ' ' Else R := R + S[K];
    Inc(K);
  End;
  UrlDec := R;
End;

{ scheme://hote[:port]/chemin }
Function SplitUrl(U : String; Var Scheme, Host : String; Var Port : LongInt; Var Path : String) : Boolean;
Var K : LongInt; R : String;
Begin
  SplitUrl := False;
  K := Pos('://', U);
  If K = 0 Then Exit;
  Scheme := LowS(Copy(U, 1, K - 1));
  R := Copy(U, K + 3, 255);
  K := Pos('/', R);
  If K = 0 Then
  Begin
    Path := '/';
    Host := R;
  End
  Else
  Begin
    Path := Copy(R, K, 255);
    Host := Copy(R, 1, K - 1);
  End;
  If Scheme = 'https' Then Port := 443 Else Port := 80;
  K := Pos(':', Host);
  If K > 0 Then
  Begin
    Port := SInt(Copy(Host, K + 1, 10), -1);
    Host := Copy(Host, 1, K - 1);
  End;
  If (Host = '') Or (Port <= 0) Or (Port > 65535) Then Exit;
  If (Scheme <> 'http') And (Scheme <> 'https') And (Scheme <> 'udp') Then Exit;
  SplitUrl := True;
End;

{ ==================================================================== }
{ Torrents : metainfo, lien magnet, trackers, pairs connus              }
{ ==================================================================== }

Function GetBit(B : PBytes; I : LongInt) : Boolean;
Begin
  GetBit := (B^[I Shr 3] And ($80 Shr (I And 7))) <> 0;
End;

Procedure SetBit(B : PBytes; I : LongInt);
Begin
  B^[I Shr 3] := B^[I Shr 3] Or ($80 Shr (I And 7));
End;

Procedure ClrBit(B : PBytes; I : LongInt);
Begin
  B^[I Shr 3] := B^[I Shr 3] And Not ($80 Shr (I And 7));
End;

Function PieceSize(T, I : LongInt) : LongInt;
Begin
  If I < Tors[T].NPieces - 1 Then PieceSize := Tors[T].PieceLen
  Else PieceSize := Tors[T].Total - (Tors[T].NPieces - 1) * Tors[T].PieceLen;
End;

Function BfBytes(T : LongInt) : LongInt;
Begin
  BfBytes := (Tors[T].NPieces + 7) Div 8;
End;

{ nom affiche (page 850 sous OS/2) }
Function TorName(T : LongInt) : String;
Var S : String;
Begin
  S := Tors[T].Name;
  If S = '' Then S := HashHex(Tors[T].Hash);
  {$IFDEF OS2PC}
  S := Utf8To850(S, '?');
  {$ENDIF}
  TorName := S;
End;

Function FindTor(Uid : LongInt) : LongInt;
Var K : LongInt;
Begin
  FindTor := -1;
  For K := 0 To MaxTor - 1 Do
    If Tors[K].Used And (Tors[K].Uid = Uid) Then FindTor := K;
End;

Function FindHash(Var H : THash) : LongInt;
Var K : LongInt;
Begin
  FindHash := -1;
  For K := 0 To MaxTor - 1 Do
    If Tors[K].Used And Not Tors[K].Removing And SameHash(Tors[K].Hash, H) Then FindHash := K;
End;

Procedure TrkAdd(T : LongInt; U : String; Tier : LongInt);
Var K : LongInt; Sch, Ho, Pa : String; Po : LongInt;
Begin
  U := TrimS(U);
  If Not SplitUrl(U, Sch, Ho, Po, Pa) Then Exit;
  For K := 0 To Tors[T].NTrk - 1 Do
    If Tors[T].Trk[K].Url = U Then Exit;
  If Tors[T].NTrk >= MaxTrk Then Exit;
  K := Tors[T].NTrk;
  FillChar(Tors[T].Trk[K], SizeOf(TTracker), 0);
  Tors[T].Trk[K].Url := U;
  Tors[T].Trk[K].Tier := Tier;
  Tors[T].Trk[K].Msg := 'pas encore annonc'#130;
  Tors[T].Trk[K].NextT := MsNow;
  Tors[T].Trk[K].Seeds := -1; Tors[T].Trk[K].Leech := -1; Tors[T].Trk[K].LastN := -1;
  Inc(Tors[T].NTrk);
End;

Function MaxTier(T : LongInt) : LongInt;
Var K, M : LongInt;
Begin
  M := -1;
  For K := 0 To Tors[T].NTrk - 1 Do If Tors[T].Trk[K].Tier > M Then M := Tors[T].Trk[K].Tier;
  MaxTier := M;
End;

Procedure KnownAdd(T, Ip, Port : LongInt);
Var K, W : LongInt;
Begin
  If (Ip = 0) Or (Port <= 0) Or (Port > 65535) Then Exit;
  If ((Ip Shr 24) And 255) = 0 Then Exit;
  For K := 0 To Tors[T].NKnown - 1 Do
    If (Tors[T].Known[K].Ip = Ip) And (Tors[T].Known[K].Port = Port) Then Exit;
  If Tors[T].NKnown < MaxKnown Then
  Begin
    W := Tors[T].NKnown;
    Inc(Tors[T].NKnown);
  End
  Else
  Begin
    { liste pleine : remplacer un pair qui a echoue }
    W := -1;
    For K := 0 To MaxKnown - 1 Do
      If (W < 0) And Not Tors[T].Known[K].InUse And (Tors[T].Known[K].Fails > 0) Then W := K;
    If W < 0 Then Exit;
  End;
  FillChar(Tors[T].Known[W], SizeOf(TKnown), 0);
  Tors[T].Known[W].Ip := Ip;
  Tors[T].Known[W].Port := Port;
End;

Procedure TorFreeBufs(T : LongInt);
Var P : PBytes;
Begin
  MemFree(Tors[T].Meta);
  P := PBytes(Tors[T].Files);
  MemFree(P);
  Tors[T].Files := Nil;
  MemFree(Tors[T].Names);
  MemFree(Tors[T].Have);
  MemFree(Tors[T].Act);
  P := PBytes(Tors[T].Avail);
  MemFree(P);
  Tors[T].Avail := Nil;
  MemFree(Tors[T].MetaBuf);
  Tors[T].HasMeta := False;
End;

Function NewTorSlot : LongInt;
Var K, T : LongInt;
Begin
  T := -1;
  For K := MaxTor - 1 DownTo 0 Do If Not Tors[K].Used Then T := K;
  If T >= 0 Then
  Begin
    FillChar(Tors[T], SizeOf(TTorrent), 0);
    Inc(UidGen);
    Tors[T].Uid := UidGen;
    Tors[T].Used := True;
    Tors[T].AddedT := MsNow;
    Tors[T].OptPeer := -1;
    Tors[T].Dir := CfDir;
  End;
  NewTorSlot := T;
End;

{ chemin relatif du fichier F }
Function FileRel(T, F : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To MinI(Tors[T].Files^[F].PathLen, 255) - 1 Do
    S := S + Chr(Tors[T].Names^[Tors[T].Files^[F].PathOfs + K]);
  FileRel := S;
End;

{ chemin complet du fichier F }
Function FilePath(T, F : LongInt) : String;
Var S : String;
Begin
  S := Tors[T].Dir;
  If Tors[T].Multi Then S := S + SafeComp(Tors[T].Name) + PathSep;
  FilePath := S + FileRel(T, F);
End;

{ dossier racine des donnees (torrent a plusieurs fichiers) }
Function TopPath(T : LongInt) : String;
Begin
  If Tors[T].Multi Then TopPath := Tors[T].Dir + SafeComp(Tors[T].Name)
  Else TopPath := Tors[T].Dir + SafeComp(Tors[T].Name);
End;

{ lire la metainfo Buf (Len octets) dans le torrent T ; Buf lui appartient
  ensuite (libere avec le torrent) }
Function LoadMeta(T : LongInt; Buf : PBytes; Len : LongInt; Var Err : String) : Boolean;
Var E, I, IE, V, PL, HO, HL, Q, D, PLst, R, Tier, NF, Tot, L, K, NamesCap, NOfs : LongInt;
    Big, Priv : Boolean; H : THash; S, Pth : String;
Begin
  LoadMeta := False;
  Err := '';
  If (Len < 10) Or (Buf^[0] <> Ord('d')) Then
  Begin
    Err := 'ce n''est pas un fichier .torrent';
    Exit;
  End;
  E := BeEnd(Buf, 0, Len, 0);
  If E < 0 Then
  Begin
    Err := 'fichier .torrent mal form'#130;
    Exit;
  End;
  I := BeFind(Buf, 0, Len, 'info');
  If (I < 0) Or (Buf^[I] <> Ord('d')) Then
  Begin
    Err := 'pas de dictionnaire info';
    Exit;
  End;
  IE := BeEnd(Buf, I, Len, 1);
  Sha1Mem(Buf, I, IE - I, H);
  If Tors[T].MetaSize > 0 Then
  Begin
    { lien magnet : le dictionnaire doit avoir le hash attendu }
    If Not SameHash(H, Tors[T].Hash) Then
    Begin
      Err := 'le hash ne correspond pas au lien magnet';
      Exit;
    End;
  End;
  { nom, pieces }
  V := BeFind(Buf, I, Len, 'name.utf-8');
  If V < 0 Then V := BeFind(Buf, I, Len, 'name');
  S := '';
  If V >= 0 Then S := BeStrS(Buf, V, Len);
  If S = '' Then S := HashHex(H);
  PL := BeIntV(Buf, BeFind(Buf, I, Len, 'piece length'), Len, 0);
  If (PL <= 0) Or (PL > MaxBlk * BlkSize) Then
  Begin
    If BeFind(Buf, I, Len, 'meta version') >= 0 Then Err := 'torrent v2 (BEP 52) non pris en charge'
    Else Err := 'taille de pi'#138'ce invalide';
    Exit;
  End;
  V := BeFind(Buf, I, Len, 'pieces');
  If (V < 0) Or Not BeStr(Buf, V, Len, HO, HL) Or (HL Mod 20 <> 0) Or (HL = 0) Then
  Begin
    Err := 'liste des pi'#138'ces absente ou fausse';
    Exit;
  End;
  Priv := BeIntV(Buf, BeFind(Buf, I, Len, 'private'), Len, 0) = 1;
  { fichiers : compte et taille totale }
  V := BeFind(Buf, I, Len, 'files');
  NF := 0; Tot := 0;
  If (V >= 0) And (Buf^[V] = Ord('l')) Then
  Begin
    Q := V + 1;
    While (Q < Len) And (Buf^[Q] <> Ord('e')) Do
    Begin
      If Not BeInt(Buf, BeFind(Buf, Q, Len, 'length'), Len, L, Big) Or Big Or (L < 0) Then
      Begin
        If Big Then Err := 'fichier de plus de 2 Go (non pris en charge)' Else Err := 'longueur de fichier absente';
        Exit;
      End;
      If Tot > $7FFFFFFF - L Then
      Begin
        Err := 'torrent de plus de 2 Go (non pris en charge)';
        Exit;
      End;
      Tot := Tot + L;
      Inc(NF);
      Q := BeEnd(Buf, Q, Len, 2);
      If Q < 0 Then
      Begin
        Err := 'liste des fichiers mal form'#130'e';
        Exit;
      End;
    End;
    If NF = 0 Then
    Begin
      Err := 'liste des fichiers vide';
      Exit;
    End;
    If NF > MaxFiles Then
    Begin
      Err := 'plus de ' + IStr(MaxFiles) + ' fichiers (non pris en charge)';
      Exit;
    End;
  End
  Else
  Begin
    V := -1;
    If Not BeInt(Buf, BeFind(Buf, I, Len, 'length'), Len, L, Big) Or Big Or (L < 0) Then
    Begin
      If Big Then Err := 'torrent de plus de 2 Go (non pris en charge)' Else Err := 'longueur absente';
      Exit;
    End;
    NF := 1; Tot := L;
  End;
  If Tot <= 0 Then
  Begin
    Err := 'torrent vide';
    Exit;
  End;
  K := (Tot - 1) Div PL + 1;
  If K * 20 <> HL Then
  Begin
    Err := 'nombre de pi'#138'ces faux (' + IStr(HL Div 20) + ' au lieu de ' + IStr(K) + ')';
    Exit;
  End;
  If K > MaxPieces Then
  Begin
    Err := 'plus de 65536 pi'#138'ces (non pris en charge)';
    Exit;
  End;
  { tableaux }
  TorFreeBufs(T);
  Tors[T].Files := PFiles(MemAlloc(NF * SizeOf(TFileEnt)));
  NamesCap := Len + NF * 4 + 512;
  Tors[T].Names := MemAlloc(NamesCap);
  Tors[T].Have := MemAlloc(K Div 8 + 8);
  Tors[T].Act := MemAlloc(K + 8);
  Tors[T].Avail := PLongs(MemAlloc(K * 4 + 16));
  If (Tors[T].Files = Nil) Or (Tors[T].Names = Nil) Or (Tors[T].Have = Nil) Or (Tors[T].Avail = Nil) Or (Tors[T].Act = Nil) Then
  Begin
    TorFreeBufs(T);
    Err := 'm'#130'moire insuffisante';
    Exit;
  End;
  Tors[T].Name := S;
  Tors[T].Hash := H;
  Tors[T].PieceLen := PL;
  Tors[T].NPieces := K;
  Tors[T].Total := Tot;
  Tors[T].HashOfs := HO;
  Tors[T].InfoOfs := I;
  Tors[T].InfoLen := IE - I;
  Tors[T].Private := Priv;
  Tors[T].NFiles := NF;
  Tors[T].Multi := V >= 0;
  NOfs := 0; Tot := 0;
  If V >= 0 Then
  Begin
    Q := V + 1; NF := 0;
    While (Q < Len) And (Buf^[Q] <> Ord('e')) Do
    Begin
      Dummy := Ord(BeInt(Buf, BeFind(Buf, Q, Len, 'length'), Len, L, Big));
      PLst := BeFind(Buf, Q, Len, 'path.utf-8');
      If PLst < 0 Then PLst := BeFind(Buf, Q, Len, 'path');
      Pth := '';
      If (PLst >= 0) And (Buf^[PLst] = Ord('l')) Then
      Begin
        D := PLst + 1;
        While (D < Len) And (Buf^[D] <> Ord('e')) Do
        Begin
          If Pth <> '' Then Pth := Pth + PathSep;
          Pth := Pth + SafeComp(BeStrS(Buf, D, Len));
          R := BeEnd(Buf, D, Len, 3);
          If R < 0 Then Break;
          D := R;
        End;
      End;
      If Pth = '' Then Pth := 'fichier' + IStr(NF);
      Tors[T].Files^[NF].Ofs := Tot;
      Tors[T].Files^[NF].Len := L;
      Tors[T].Files^[NF].PathOfs := NOfs;
      Tors[T].Files^[NF].PathLen := Length(Pth);
      For K := 1 To Length(Pth) Do
        If NOfs + K - 1 < NamesCap Then Tors[T].Names^[NOfs + K - 1] := Ord(Pth[K]);
      NOfs := NOfs + Length(Pth);
      Tot := Tot + L;
      Inc(NF);
      Q := BeEnd(Buf, Q, Len, 2);
    End;
  End
  Else
  Begin
    Pth := SafeComp(S);
    Tors[T].Files^[0].Ofs := 0;
    Tors[T].Files^[0].Len := Tors[T].Total;
    Tors[T].Files^[0].PathOfs := 0;
    Tors[T].Files^[0].PathLen := Length(Pth);
    For K := 1 To Length(Pth) Do Tors[T].Names^[K - 1] := Ord(Pth[K]);
  End;
  { trackers (announce-list par niveaux, sinon announce) }
  Tier := MaxTier(T) + 1;
  V := BeFind(Buf, 0, Len, 'announce-list');
  If (V >= 0) And (Buf^[V] = Ord('l')) Then
  Begin
    Q := V + 1;
    While (Q < Len) And (Buf^[Q] <> Ord('e')) Do
    Begin
      If Buf^[Q] = Ord('l') Then
      Begin
        D := Q + 1;
        While (D < Len) And (Buf^[D] <> Ord('e')) Do
        Begin
          TrkAdd(T, BeStrS(Buf, D, Len), Tier);
          R := BeEnd(Buf, D, Len, 3);
          If R < 0 Then Break;
          D := R;
        End;
        Inc(Tier);
      End;
      Q := BeEnd(Buf, Q, Len, 2);
      If Q < 0 Then Break;
    End;
  End;
  V := BeFind(Buf, 0, Len, 'announce');
  If V >= 0 Then TrkAdd(T, BeStrS(Buf, V, Len), Tier);
  V := BeFind(Buf, 0, Len, 'comment.utf-8');
  If V < 0 Then V := BeFind(Buf, 0, Len, 'comment');
  If V >= 0 Then Tors[T].Comment := BeStrS(Buf, V, Len);
  V := BeFind(Buf, 0, Len, 'created by');
  If V >= 0 Then Tors[T].CreatedBy := Copy(BeStrS(Buf, V, Len), 1, 80);
  Tors[T].CreDate := BeIntV(Buf, BeFind(Buf, 0, Len, 'creation date'), Len, 0);
  Tors[T].Meta := Buf;
  Tors[T].MetaLen := Len;
  Tors[T].HasMeta := True;
  Tors[T].HaveN := 0; Tors[T].HaveBytes := 0;
  LoadMeta := True;
End;

{ ---- lien magnet ---- }

Var
  MgHash : THash;
  MgName : String;
  MgTr : Array[0..MaxTrk - 1] Of String;
  MgNTr : LongInt;
  MgPIp, MgPPort : Array[0..7] Of LongInt;
  MgNPe : LongInt;

Function B32Val(C : Char) : LongInt;
Begin
  Case UpCase(C) Of
    'A'..'Z' : B32Val := Ord(UpCase(C)) - 65;
    '2'..'7' : B32Val := Ord(C) - 50 + 26;
  Else
    B32Val := -1;
  End;
End;

{ 40 chiffres hexadecimaux ou 32 caracteres base32 -> hash }
Function ParseBtih(S : String; Var H : THash) : Boolean;
Var K, A, B, Acc, Bits, N : LongInt;
Begin
  ParseBtih := False;
  If Length(S) = 40 Then
  Begin
    For K := 0 To 19 Do
    Begin
      A := HexVal(S[K * 2 + 1]); B := HexVal(S[K * 2 + 2]);
      If (A < 0) Or (B < 0) Then Exit;
      H[K] := A * 16 + B;
    End;
    ParseBtih := True;
  End
  Else If Length(S) = 32 Then
  Begin
    Acc := 0; Bits := 0; N := 0;
    For K := 1 To 32 Do
    Begin
      A := B32Val(S[K]);
      If A < 0 Then Exit;
      Acc := ((Acc Shl 5) Or A) And $FFFF;
      Bits := Bits + 5;
      If Bits >= 8 Then
      Begin
        Bits := Bits - 8;
        If N < 20 Then H[N] := (Acc Shr Bits) And 255;
        Inc(N);
      End;
    End;
    ParseBtih := N = 20;
  End;
End;

Function ParseMagnet(Var L : TLStr) : Boolean;
Var K, St, E, J : LongInt; P, Key, Va : String; Got : Boolean;
Begin
  ParseMagnet := False;
  MgName := ''; MgNTr := 0; MgNPe := 0; Got := False;
  FillChar(MgHash, SizeOf(MgHash), 0);
  P := '';
  For K := 0 To MinI(L.L, 8) - 1 Do P := P + Chr(L.C[K]);
  If LowS(P) <> 'magnet:?' Then Exit;
  St := 8;
  While St < L.L Do
  Begin
    E := St;
    While (E < L.L) And (L.C[E] <> Ord('&')) Do Inc(E);
    P := '';
    For K := St To MinI(E, St + 255) - 1 Do P := P + Chr(L.C[K]);
    St := E + 1;
    J := Pos('=', P);
    If J = 0 Then Continue;
    Key := LowS(Copy(P, 1, J - 1));
    Va := Copy(P, J + 1, 255);
    If Key = 'xt' Then
    Begin
      Va := UrlDec(Va);
      If LowS(Copy(Va, 1, 9)) = 'urn:btih:' Then
        If ParseBtih(Copy(Va, 10, 255), MgHash) Then Got := True;
    End
    Else If Key = 'dn' Then MgName := UrlDec(Va)
    Else If (Copy(Key, 1, 2) = 'tr') And (MgNTr < MaxTrk) Then
    Begin
      MgTr[MgNTr] := UrlDec(Va);
      Inc(MgNTr);
    End
    Else If (Key = 'x.pe') And (MgNPe < 8) Then
    Begin
      Va := UrlDec(Va);
      J := Pos(':', Va);
      If J > 0 Then
      Begin
        MgPIp[MgNPe] := Resolve(Copy(Va, 1, J - 1));
        MgPPort[MgNPe] := SInt(Copy(Va, J + 1, 6), 0);
        If (MgPIp[MgNPe] <> 0) And (MgPPort[MgNPe] > 0) Then Inc(MgNPe);
      End;
    End;
  End;
  ParseMagnet := Got;
End;

Procedure LStrSet(Var L : TLStr; S : String);
Var K : LongInt;
Begin
  L.L := Length(S);
  For K := 1 To Length(S) Do L.C[K - 1] := Ord(S[K]);
End;

{ ==================================================================== }
{ Stockage : fichiers du torrent (antememoire de 8 fichiers ouverts)    }
{ ==================================================================== }

Procedure CacheInit(Var C : TFCache);
Var K : LongInt;
Begin
  For K := 0 To 7 Do
  Begin
    C.Uid[K] := -1; C.Fi[K] := -1; C.H[K] := -1; C.Age[K] := 0; C.Wr[K] := False;
  End;
  C.Clock := 0;
End;

{ fermer les fichiers d'un torrent (Uid = -1 : tous) }
Procedure CacheDrop(Var C : TFCache; Uid : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 7 Do
    If (C.Uid[K] <> -1) And ((Uid = -1) Or (C.Uid[K] = Uid)) Then
    Begin
      FClose(C.H[K]);
      C.Uid[K] := -1; C.H[K] := -1; C.Fi[K] := -1;
    End;
End;

Function CacheGet(Var C : TFCache; T, F : LongInt; Wr : Boolean) : LongInt;
Var K, W, H : LongInt; P : String;
Begin
  CacheGet := -1;
  Inc(C.Clock);
  For K := 0 To 7 Do
    If (C.Uid[K] = Tors[T].Uid) And (C.Fi[K] = F) Then
    Begin
      If C.Wr[K] Or Not Wr Then
      Begin
        C.Age[K] := C.Clock;
        CacheGet := C.H[K];
        Exit;
      End;
      FClose(C.H[K]);
      C.Uid[K] := -1;
    End;
  W := 0;
  For K := 0 To 7 Do
    If C.Uid[K] = -1 Then W := K;
  If C.Uid[W] <> -1 Then
  Begin
    For K := 0 To 7 Do If C.Age[K] < C.Age[W] Then W := K;
    FClose(C.H[W]);
    C.Uid[W] := -1;
  End;
  P := FilePath(T, F);
  If Wr Then MakeDirsOf(P);
  If Not FOpen(P, Wr, H) Then Exit;
  C.Uid[W] := Tors[T].Uid; C.Fi[W] := F; C.H[W] := H; C.Wr[W] := Wr; C.Age[W] := C.Clock;
  CacheGet := H;
End;

{ premier fichier qui contient la position Pos }
Function FileAt(T, Pos_ : LongInt) : LongInt;
Var Lo, Hi, Mid : LongInt;
Begin
  Lo := 0; Hi := Tors[T].NFiles - 1;
  While Lo < Hi Do
  Begin
    Mid := (Lo + Hi + 1) Div 2;
    If Tors[T].Files^[Mid].Ofs <= Pos_ Then Lo := Mid Else Hi := Mid - 1;
  End;
  { fichiers vides au meme endroit : revenir au premier }
  While (Lo > 0) And (Tors[T].Files^[Lo - 1].Ofs = Tors[T].Files^[Lo].Ofs) Do Dec(Lo);
  FileAt := Lo;
End;

{ lire ou ecrire N octets a la position Pos du torrent }
Function StoreIO(Var C : TFCache; T, Pos_ : LongInt; P : PBytes; Ofs, N : LongInt; Wr : Boolean) : Boolean;
Var F, Part, H, FPos, Sz : LongInt;
Begin
  StoreIO := False;
  If Not Tors[T].HasMeta Then Exit;
  F := FileAt(T, Pos_);
  While N > 0 Do
  Begin
    While (F < Tors[T].NFiles) And (Pos_ >= Tors[T].Files^[F].Ofs + Tors[T].Files^[F].Len) Do Inc(F);
    If F >= Tors[T].NFiles Then Exit;
    FPos := Pos_ - Tors[T].Files^[F].Ofs;
    Part := MinI(N, Tors[T].Files^[F].Len - FPos);
    H := CacheGet(C, T, F, Wr);
    If H < 0 Then Exit;
    If Wr Then
    Begin
      Sz := FSize(H);
      If Sz < FPos Then FSetSize(H, FPos);
      If FWriteAt(H, FPos, P, Ofs, Part) <> Part Then Exit;
    End
    Else If FReadAt(H, FPos, P, Ofs, Part) <> Part Then Exit;
    Pos_ := Pos_ + Part; Ofs := Ofs + Part; N := N - Part;
  End;
  StoreIO := True;
End;

{ SHA-1 de la piece I (relue du disque) egal a celui de la metainfo ? }
Function PieceCheck(Var C : TFCache; T, I : LongInt; Buf : PBytes) : Boolean;
Var Ctx : TSha1; Sz, Pos_, N, K : LongInt; H : THash;
Begin
  PieceCheck := False;
  Sz := PieceSize(T, I);
  Pos_ := I * Tors[T].PieceLen;
  Sha1Init(Ctx);
  While Sz > 0 Do
  Begin
    N := MinI(Sz, 65536);
    If Not StoreIO(C, T, Pos_, Buf, 0, N, False) Then Exit;
    Sha1Upd(Ctx, Buf, 0, N);
    Pos_ := Pos_ + N; Sz := Sz - N;
  End;
  Sha1Final(Ctx, H);
  For K := 0 To 19 Do
    If H[K] <> Tors[T].Meta^[Tors[T].HashOfs + I * 20 + K] Then Exit;
  PieceCheck := True;
End;

{ creer les dossiers et les fichiers vides d'un torrent }
Procedure PrepareFiles(T : LongInt);
Var F, H : LongInt; P : String;
Begin
  For F := 0 To Tors[T].NFiles - 1 Do
  Begin
    P := FilePath(T, F);
    MakeDirsOf(P);
    If (Tors[T].Files^[F].Len = 0) And Not FExists(P) Then
      If FCreate(P, H) Then FClose(H);
  End;
End;

{ supprimer les fichiers d'un torrent (et ses dossiers vides) }
Procedure DeleteFiles(T : LongInt);
Var F, K, J : LongInt; P, R : String;
Begin
  If Not Tors[T].HasMeta Then Exit;
  For F := 0 To Tors[T].NFiles - 1 Do
  Begin
    Dummy := Ord(FDelete(FilePath(T, F)));
    If Tors[T].Multi Then
    Begin
      { dossiers du chemin, du plus profond au plus haut }
      R := FileRel(T, F);
      For K := Length(R) DownTo 1 Do
        If R[K] = PathSep Then
        Begin
          P := TopPath(T) + PathSep + Copy(R, 1, K - 1);
          Dummy := Ord(DDelete(P));
        End;
    End;
  End;
  J := 0;
  If Tors[T].Multi Then Dummy := Ord(DDelete(TopPath(T)));
End;

{ ==================================================================== }
{ Travaux des fils auxiliaires                                          }
{ ==================================================================== }

{ un travail libre (semaphore general pris) ; -1 : file pleine }
Function JobNew(Kind : LongInt) : LongInt;
Var K, J : LongInt;
Begin
  J := -1;
  For K := MaxJob - 1 DownTo 0 Do If Jobs[K].State = 0 Then J := K;
  If J >= 0 Then
  Begin
    Jobs[J].Kind := Kind;
    Jobs[J].Ok := False;
    Jobs[J].Err := '';
    Jobs[J].NPeers := 0;
    Jobs[J].Sock := -1;
    Jobs[J].Tor := -1; Jobs[J].TUid := 0; Jobs[J].Aux := -1;
  End;
  JobNew := J;
End;

Function JobsOf(Kind : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxJob - 1 Do
    If (Jobs[K].State In [1, 2]) And (Jobs[K].Kind = Kind) Then Inc(N);
  JobsOf := N;
End;

{ fermer un socket sans bloquer le fil du reseau }
Procedure CloseLater(S : LongInt);
Var J : LongInt;
Begin
  If S < 0 Then Exit;
  J := JobNew(jkClose);
  If J < 0 Then
  Begin
    SockClose(S);
    Exit;
  End;
  Jobs[J].Sock := S;
  Jobs[J].State := 1;
End;

{ ---- connexion a un pair ---- }

Procedure DoConnect(J : LongInt);
Begin
  Jobs[J].Sock := TcpConnect(Jobs[J].Ip, Jobs[J].Port);
  Jobs[J].Ok := Jobs[J].Sock >= 0;
End;

{ ---- requete HTTP (tracker) ---- }

{ K * 1024 + B en decimal (plus de 2 Go) }
Function BigDec(K, B : LongInt) : String;
Var D : Array[0..19] Of LongInt; I, C, N : LongInt; S : String;
Begin
  { D : chiffres de K, poids faible d'abord }
  For I := 0 To 19 Do D[I] := 0;
  N := 0;
  Repeat
    D[N] := K Mod 10;
    K := K Div 10;
    Inc(N);
  Until K = 0;
  { multiplier par 1024 }
  C := 0;
  For I := 0 To 19 Do
  Begin
    C := D[I] * 1024 + C;
    D[I] := C Mod 10;
    C := C Div 10;
  End;
  { ajouter B }
  C := B;
  For I := 0 To 19 Do
  Begin
    C := D[I] + C;
    D[I] := C Mod 10;
    C := C Div 10;
  End;
  I := 19;
  While (I > 0) And (D[I] = 0) Do Dec(I);
  S := '';
  While I >= 0 Do
  Begin
    S := S + Chr(48 + D[I]);
    Dec(I);
  End;
  BigDec := S;
End;

Function HdrVal(Hd, Name : String) : String;
Begin
  If LowS(Copy(Hd, 1, Length(Name) + 1)) = Name + ':' Then HdrVal := TrimS(Copy(Hd, Length(Name) + 2, 255))
  Else HdrVal := #1;
End;

{ GET Url + Q1 + Q2 ; le corps de la reponse dans Body^[0..BLen-1] }
Function HttpGet(Url, Q1, Q2 : String; Body : PBytes; Cap : LongInt; Var BLen : LongInt; Var Err : String) : Boolean;
Var Sch, Host, Path, Loc, Hd, V : String; Port, Ip, S, N, R, K, HEnd, Code, CLen, Redir, T0 : LongInt;
    Tls, Chunked, Done : Boolean; X : TBld; Buf : PBytes;
Begin
  HttpGet := False;
  BLen := 0;
  Buf := MemAlloc(Cap + 4096);
  If Buf = Nil Then
  Begin
    Err := 'm'#130'moire insuffisante';
    Exit;
  End;
  Redir := 0;
  Repeat
    Done := True;
    If Not SplitUrl(Url, Sch, Host, Port, Path) Or (Sch = 'udp') Then
    Begin
      Err := 'adresse invalide';
      MemFree(Buf);
      Exit;
    End;
    Tls := Sch = 'https';
    {$IFNDEF OS2PC}
    If Tls Then
    Begin
      Err := 'HTTPS non pris en charge dans la version Linux d''essai';
      MemFree(Buf);
      Exit;
    End;
    {$ENDIF}
    Ip := Resolve(Host);
    If Ip = 0 Then
    Begin
      Err := 'serveur introuvable (' + Host + ')';
      MemFree(Buf);
      Exit;
    End;
    S := TcpConnect(Ip, Port);
    If S < 0 Then
    Begin
      Err := 'pas de r'#130'ponse de ' + Host + ':' + IStr(Port);
      MemFree(Buf);
      Exit;
    End;
    { requete }
    BldInit(X, 4096);
    BldS(X, 'GET ' + Path);
    If Q1 <> '' Then
    Begin
      If Pos('?', Path) > 0 Then BldS(X, '&') Else BldS(X, '?');
      BldS(X, Q1);
    End;
    BldS(X, Q2);
    BldS(X, ' HTTP/1.0'#13#10'Host: ' + Host);
    If ((Port <> 80) And Not Tls) Or ((Port <> 443) And Tls) Then BldS(X, ':' + IStr(Port));
    BldS(X, #13#10'User-Agent: ' + UaStr + #13#10'Accept-Encoding: identity'#13#10'Connection: close'#13#10#13#10);
    N := 0;
    {$IFDEF OS2PC}
    If Tls Then
    Begin
      LockT;
      PutZB(ZBuf2, Host);
      If TlsOpen(S, LongInt(@ZBuf2)) <> 1 Then
      Begin
        UnlockT;
        SockClose(S);
        MemFree(X.P);
        Err := 'n'#130'gociation TLS refus'#130'e (' + Host + ')';
        MemFree(Buf);
        Exit;
      End;
      If TlsSend(1, LongInt(X.P), X.Len) <> X.Len Then N := -1;
      T0 := MsNow;
      While (N >= 0) And (N < Cap) And (MsNow - T0 < 30000) Do
      Begin
        R := TlsRecv(1, LongInt(@Buf^[N]), MinI(16384, Cap - N));
        If R <= 0 Then Break;
        N := N + R;
      End;
      Dummy := TlsClose(1);
      UnlockT;
    End
    Else
    {$ENDIF}
    Begin
      K := 0;
      T0 := MsNow;
      While (K < X.Len) And (MsNow - T0 < 20000) Do
      Begin
        R := SockSend(S, X.P, K, X.Len - K);
        If R < 0 Then Break;
        If R = 0 Then Snooze(20);
        K := K + R;
      End;
      If K < X.Len Then N := -1;
      T0 := MsNow;
      While (N >= 0) And (N < Cap) And (MsNow - T0 < 30000) Do
      Begin
        If Not ReadyIn(S, 1000) Then Continue;
        R := SockRecv(S, Buf, N, MinI(16384, Cap - N));
        If R = -2 Then Continue;
        If R <= 0 Then Break;
        N := N + R;
      End;
    End;
    SockClose(S);
    MemFree(X.P);
    If N <= 0 Then
    Begin
      Err := 'pas de r'#130'ponse HTTP de ' + Host;
      MemFree(Buf);
      Exit;
    End;
    { en-tetes }
    HEnd := -1;
    For K := 0 To N - 4 Do
      If (HEnd < 0) And (Buf^[K] = 13) And (Buf^[K + 1] = 10) And (Buf^[K + 2] = 13) And (Buf^[K + 3] = 10) Then
        HEnd := K;
    If HEnd < 0 Then
    Begin
      Err := 'r'#130'ponse HTTP incompl'#138'te';
      MemFree(Buf);
      Exit;
    End;
    Code := 0; CLen := -1; Chunked := False; Loc := '';
    K := 0; Hd := '';
    While K <= HEnd + 1 Do
    Begin
      If (Buf^[K] = 13) Or (K = HEnd + 1) Then
      Begin
        If Code = 0 Then
        Begin
          If Pos(' ', Hd) > 0 Then Code := SInt(Copy(Hd, Pos(' ', Hd) + 1, 3), -1) Else Code := -1;
        End
        Else
        Begin
          V := HdrVal(Hd, 'content-length');
          If V <> #1 Then CLen := SInt(V, -1);
          V := HdrVal(Hd, 'transfer-encoding');
          If (V <> #1) And (Pos('chunked', LowS(V)) > 0) Then Chunked := True;
          V := HdrVal(Hd, 'location');
          If V <> #1 Then Loc := V;
        End;
        Hd := '';
        K := K + 2;
        Continue;
      End;
      If Length(Hd) < 250 Then Hd := Hd + Chr(Buf^[K]);
      Inc(K);
    End;
    If ((Code = 301) Or (Code = 302) Or (Code = 303) Or (Code = 307)) And (Loc <> '') And (Redir < 2) Then
    Begin
      Inc(Redir);
      Url := Loc; Q1 := ''; Q2 := '';
      Done := False;
      Continue;
    End;
    If Code <> 200 Then
    Begin
      Err := 'erreur HTTP ' + IStr(Code);
      MemFree(Buf);
      Exit;
    End;
    { corps }
    K := HEnd + 4;
    If Chunked Then
    Begin
      BLen := 0;
      While K < N Do
      Begin
        R := 0;
        While (K < N) And (HexVal(Chr(Buf^[K])) >= 0) Do
        Begin
          R := R * 16 + HexVal(Chr(Buf^[K]));
          Inc(K);
        End;
        While (K < N) And (Buf^[K] <> 10) Do Inc(K);
        Inc(K);
        If (R <= 0) Or (K + R > N) Then Break;
        If BLen + R <= Cap Then
        Begin
          Move(Buf^[K], Body^[BLen], R);
          BLen := BLen + R;
        End;
        K := K + R + 2;
      End;
    End
    Else
    Begin
      BLen := N - K;
      If (CLen >= 0) And (CLen < BLen) Then BLen := CLen;
      If BLen > Cap Then BLen := Cap;
      If BLen > 0 Then Move(Buf^[K], Body^[0], BLen);
    End;
  Until Done;
  MemFree(Buf);
  HttpGet := True;
End;

{ reponse d'un tracker HTTP (bencode) -> travail J }
Function ParseAnnounce(J : LongInt; B : PBytes; Len : LongInt) : Boolean;
Var V, SO, SL, K, Q, Ip, Po : LongInt; S : String;
Begin
  ParseAnnounce := False;
  If (Len < 2) Or (B^[0] <> Ord('d')) Or (BeEnd(B, 0, Len, 0) < 0) Then
  Begin
    Jobs[J].Err := 'r'#130'ponse du tracker illisible';
    Exit;
  End;
  V := BeFind(B, 0, Len, 'failure reason');
  If V >= 0 Then
  Begin
    Jobs[J].Err := 'refus : ' + Utf8To850(BeStrS(B, V, Len), '?');
    Exit;
  End;
  Jobs[J].Interval := BeIntV(B, BeFind(B, 0, Len, 'interval'), Len, 1800);
  Jobs[J].MinInt := BeIntV(B, BeFind(B, 0, Len, 'min interval'), Len, 0);
  Jobs[J].Seeds := BeIntV(B, BeFind(B, 0, Len, 'complete'), Len, -1);
  Jobs[J].Leech := BeIntV(B, BeFind(B, 0, Len, 'incomplete'), Len, -1);
  V := BeFind(B, 0, Len, 'peers');
  If V >= 0 Then
  Begin
    If BeStr(B, V, Len, SO, SL) Then
    Begin
      K := 0;
      While (K + 6 <= SL) And (Jobs[J].NPeers < MaxAnnPeers) Do
      Begin
        Jobs[J].PIp[Jobs[J].NPeers] := (B^[SO + K] Shl 24) Or (B^[SO + K + 1] Shl 16) Or (B^[SO + K + 2] Shl 8) Or B^[SO + K + 3];
        Jobs[J].PPort[Jobs[J].NPeers] := (B^[SO + K + 4] Shl 8) Or B^[SO + K + 5];
        Inc(Jobs[J].NPeers);
        K := K + 6;
      End;
    End
    Else If B^[V] = Ord('l') Then
    Begin
      Q := V + 1;
      While (Q < Len) And (B^[Q] <> Ord('e')) And (Jobs[J].NPeers < MaxAnnPeers) Do
      Begin
        S := BeStrS(B, BeFind(B, Q, Len, 'ip'), Len);
        Po := BeIntV(B, BeFind(B, Q, Len, 'port'), Len, 0);
        Ip := ParseIp(S);
        If (Ip <> 0) And (Po > 0) Then
        Begin
          Jobs[J].PIp[Jobs[J].NPeers] := Ip;
          Jobs[J].PPort[Jobs[J].NPeers] := Po;
          Inc(Jobs[J].NPeers);
        End;
        Q := BeEnd(B, Q, Len, 1);
        If Q < 0 Then Break;
      End;
    End;
  End;
  ParseAnnounce := True;
End;

Function EvName(E : LongInt) : String;
Begin
  Case E Of
    evStarted : EvName := 'started';
    evCompleted : EvName := 'completed';
    evStopped : EvName := 'stopped';
  Else
    EvName := '';
  End;
End;

Procedure AnnHttp(J : LongInt);
Var Q1, Q2 : String; B : PBytes; BL : LongInt; Err : String;
Begin
  Q1 := 'info_hash=' + UrlEnc(PBytes(@Jobs[J].Hash), 0, 20) + '&peer_id=' + UrlEnc(PBytes(@MyId), 0, 20) +
        '&port=' + IStr(Jobs[J].LPort);
  Q2 := '&uploaded=' + BigDec(Jobs[J].Up, 0) + '&downloaded=' + BigDec(Jobs[J].Down, 0) + '&left=' + IStr(Jobs[J].Left) +
        '&corrupt=0&key=' + Hex2(MyId[16]) + Hex2(MyId[17]) + Hex2(MyId[18]) + Hex2(MyId[19]) +
        '&numwant=80&compact=1&no_peer_id=1';
  If Jobs[J].Ev <> evNone Then Q2 := Q2 + '&event=' + EvName(Jobs[J].Ev);
  B := MemAlloc(131072);
  If B = Nil Then Exit;
  Err := '';
  If HttpGet(Jobs[J].Url, Q1, Q2, B, 131072, BL, Err) Then Jobs[J].Ok := ParseAnnounce(J, B, BL)
  Else Jobs[J].Err := Err;
  MemFree(B);
End;

{ ---- tracker UDP (BEP 15) ---- }

Procedure Put32(B : PBytes; O, V : LongInt);
Begin
  B^[O] := (V Shr 24) And 255; B^[O + 1] := (V Shr 16) And 255;
  B^[O + 2] := (V Shr 8) And 255; B^[O + 3] := V And 255;
End;

Function Get32(B : PBytes; O : LongInt) : LongInt;
Begin
  Get32 := (B^[O] Shl 24) Or (B^[O + 1] Shl 16) Or (B^[O + 2] Shl 8) Or B^[O + 3];
End;

{ 64 bits : K Ko }
Procedure Put64K(B : PBytes; O, K : LongInt);
Begin
  Put32(B, O, (K Shr 22) And $3FF);
  Put32(B, O + 4, (K And $3FFFFF) Shl 10);
End;

Procedure AnnUdp(J : LongInt);
Var Sch, Host, Path : String; Port, Ip, S, Tid, Try_, R, K : LongInt; B : Array[0..2047] Of Byte; P : PBytes;
    Conn : Array[0..7] Of Byte; Got : Boolean;
Begin
  P := PBytes(@B);
  If Not SplitUrl(Jobs[J].Url, Sch, Host, Port, Path) Then
  Begin
    Jobs[J].Err := 'adresse invalide';
    Exit;
  End;
  Ip := Resolve(Host);
  If Ip = 0 Then
  Begin
    Jobs[J].Err := 'serveur introuvable (' + Host + ')';
    Exit;
  End;
  S := UdpOpen;
  If S < 0 Then
  Begin
    Jobs[J].Err := 'socket UDP impossible';
    Exit;
  End;
  Got := False;
  For Try_ := 0 To 2 Do
  Begin
    { connect : protocole 0x41727101980, action 0 }
    Tid := Rnd($7FFFFFF) + 1;
    Put32(P, 0, $417); Put32(P, 4, $27101980); Put32(P, 8, 0); Put32(P, 12, Tid);
    If Not UdpSendTo(S, Ip, Port, P, 16) Then Break;
    R := UdpRecv(S, P, 2048, 3000 + Try_ * 2000);
    If (R >= 16) And (Get32(P, 0) = 0) And (Get32(P, 4) = Tid) Then
    Begin
      For K := 0 To 7 Do Conn[K] := B[8 + K];
      Got := True;
      Break;
    End;
  End;
  If Not Got Then
  Begin
    SockClose(S);
    Jobs[J].Err := 'pas de r'#130'ponse du tracker UDP';
    Exit;
  End;
  Got := False;
  For Try_ := 0 To 1 Do
  Begin
    Tid := Rnd($7FFFFFF) + 1;
    For K := 0 To 7 Do B[K] := Conn[K];
    Put32(P, 8, 1); Put32(P, 12, Tid);
    For K := 0 To 19 Do B[16 + K] := Jobs[J].Hash[K];
    For K := 0 To 19 Do B[36 + K] := MyId[K];
    Put64K(P, 56, Jobs[J].Down);
    Put32(P, 64, 0); Put32(P, 68, Jobs[J].Left);
    Put64K(P, 72, Jobs[J].Up);
    Put32(P, 80, Jobs[J].Ev);
    Put32(P, 84, 0);
    Put32(P, 88, Get32(PBytes(@MyId), 16));
    Put32(P, 92, 80);
    B[96] := (Jobs[J].LPort Shr 8) And 255; B[97] := Jobs[J].LPort And 255;
    If Not UdpSendTo(S, Ip, Port, P, 98) Then Break;
    R := UdpRecv(S, P, 2048, 4000 + Try_ * 3000);
    If (R >= 8) And (Get32(P, 4) = Tid) Then
    Begin
      If Get32(P, 0) = 3 Then
      Begin
        Jobs[J].Err := 'refus : ';
        For K := 8 To MinI(R, 100) - 1 Do Jobs[J].Err := Jobs[J].Err + Chr(B[K]);
        Got := True;
        Break;
      End;
      If (Get32(P, 0) = 1) And (R >= 20) Then
      Begin
        Jobs[J].Interval := Get32(P, 8);
        Jobs[J].Leech := Get32(P, 12);
        Jobs[J].Seeds := Get32(P, 16);
        K := 20;
        While (K + 6 <= R) And (Jobs[J].NPeers < MaxAnnPeers) Do
        Begin
          Jobs[J].PIp[Jobs[J].NPeers] := Get32(P, K);
          Jobs[J].PPort[Jobs[J].NPeers] := (B[K + 4] Shl 8) Or B[K + 5];
          Inc(Jobs[J].NPeers);
          K := K + 6;
        End;
        Jobs[J].Ok := True;
        Got := True;
        Break;
      End;
    End;
  End;
  SockClose(S);
  If Not Got Then Jobs[J].Err := 'pas de r'#130'ponse du tracker UDP (announce)';
End;

Procedure DoAnnounce(J : LongInt);
Begin
  Jobs[J].Interval := 1800; Jobs[J].MinInt := 0; Jobs[J].Seeds := -1; Jobs[J].Leech := -1;
  If LowS(Copy(Jobs[J].Url, 1, 6)) = 'udp://' Then AnnUdp(J) Else AnnHttp(J);
End;

{ ---- verification des donnees d'un torrent ---- }

Procedure DoCheck(J : LongInt; Var C : TFCache);
Var T, I, F, Sz, N, Pos_, E, K : LongInt; Ok : Boolean; FSz : PLongs; Buf : PBytes; Stop : Boolean;
Begin
  LockG;
  T := FindTor(Jobs[J].TUid);
  UnlockG;
  If T < 0 Then Exit;
  N := Tors[T].NFiles;
  FSz := PLongs(MemAlloc(N * 4 + 16));
  Buf := MemAlloc(65536);
  If (FSz = Nil) Or (Buf = Nil) Then
  Begin
    MemFree(Buf);
    Exit;
  End;
  For F := 0 To N - 1 Do FSz^[F] := PathSize(FilePath(T, F));
  For I := 0 To Tors[T].NPieces - 1 Do
  Begin
    LockG;
    Stop := Tors[T].Removing Or HelpQuit;
    UnlockG;
    If Stop Then Break;
    { les fichiers de la piece existent-ils, assez longs ? }
    Pos_ := I * Tors[T].PieceLen;
    Sz := PieceSize(T, I);
    E := Pos_ + Sz;
    F := FileAt(T, Pos_);
    Ok := True;
    While (F < N) And (Tors[T].Files^[F].Ofs < E) Do
    Begin
      If Tors[T].Files^[F].Len > 0 Then
      Begin
        K := MinI(E, Tors[T].Files^[F].Ofs + Tors[T].Files^[F].Len) - Tors[T].Files^[F].Ofs;
        If FSz^[F] < K Then Ok := False;
      End;
      Inc(F);
    End;
    If Ok Then Ok := PieceCheck(C, T, I, Buf);
    LockG;
    If Ok And Not GetBit(Tors[T].Have, I) Then
    Begin
      SetBit(Tors[T].Have, I);
      Inc(Tors[T].HaveN);
      Tors[T].HaveBytes := Tors[T].HaveBytes + Sz;
    End;
    Tors[T].CheckPos := I + 1;
    UnlockG;
  End;
  CacheDrop(C, Tors[T].Uid);
  MemFree(Buf);
  Buf := PBytes(FSz);
  MemFree(Buf);
  Jobs[J].Ok := True;
End;

{ ---- creation d'un torrent ---- }

Var
  CrN : LongInt;                       { fichiers trouves }
  CrRel : Array[0..MaxFiles - 1] Of String[200];
  CrLen : Array[0..MaxFiles - 1] Of LongInt;
  CrTot : LongInt;
  CrErr : String;

Procedure CrScan(Base, Rel : String; Depth : LongInt);
Var It : TDirIt; Nm : String; IsD : Boolean; Sz : LongInt;
Begin
  If (Depth > 12) Or (CrErr <> '') Then Exit;
  If Not DirOpen(Base + Rel, It) Then Exit;
  While (CrErr = '') And DirNext(It, Nm, IsD, Sz) Do
  Begin
    If IsD Then CrScan(Base, Rel + Nm + PathSep, Depth + 1)
    Else
    Begin
      If CrN >= MaxFiles Then
      Begin
        CrErr := 'plus de ' + IStr(MaxFiles) + ' fichiers';
        Break;
      End;
      If CrTot > $7FFFFFFF - Sz Then
      Begin
        CrErr := 'plus de 2 Go de donn'#130'es';
        Break;
      End;
      CrRel[CrN] := Rel + Nm;
      CrLen[CrN] := Sz;
      CrTot := CrTot + Sz;
      Inc(CrN);
    End;
  End;
  DirClose(It);
End;

{ ordre alphabetique des chemins (tri de Shell) : resultat reproductible }
Procedure CrSort;
Var Gap, I, J, TL : LongInt; TS : String[200];
Begin
  Gap := CrN Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To CrN - 1 Do
    Begin
      TS := CrRel[I]; TL := CrLen[I];
      J := I;
      While (J >= Gap) And (CrRel[J - Gap] > TS) Do
      Begin
        CrRel[J] := CrRel[J - Gap]; CrLen[J] := CrLen[J - Gap];
        J := J - Gap;
      End;
      CrRel[J] := TS; CrLen[J] := TL;
    End;
    Gap := Gap Div 2;
  End;
End;

Procedure CrSetProg(V : LongInt);
Begin
  LockG;
  Cr.Prog := V;
  UnlockG;
End;

Procedure DoCreate(J : LongInt);
Var Src, Base, Name, S, Comp : String; Sz, PL, NP, F, K, Pos_, N, Got, H, Need, Left, PI_ : LongInt; Multi, Ok : Boolean;
    X, Inf : TBld; Buf, Hs : PBytes; Ctx : TSha1; Hh : THash;
Begin
  CrErr := ''; CrN := 0; CrTot := 0;
  Src := Cr.Src;
  While (Length(Src) > 1) And (Src[Length(Src)] = PathSep) Do Delete(Src, Length(Src), 1);
  Sz := PathSize(Src);
  If Sz = -1 Then
  Begin
    Jobs[J].Err := 'introuvable : ' + Src;
    Exit;
  End;
  K := Length(Src);
  While (K > 0) And (Src[K] <> PathSep) And (Src[K] <> ':') Do Dec(K);
  Name := Copy(Src, K + 1, 255);
  Base := Copy(Src, 1, K);
  Multi := Sz = -2;
  If Multi Then
  Begin
    CrScan(Src + PathSep, '', 0);
    CrSort;
  End
  Else
  Begin
    CrN := 1; CrRel[0] := Name; CrLen[0] := Sz; CrTot := Sz;
  End;
  If CrErr <> '' Then
  Begin
    Jobs[J].Err := CrErr;
    Exit;
  End;
  If (CrN = 0) Or (CrTot = 0) Then
  Begin
    Jobs[J].Err := 'aucune donn'#130'e '#133' partager';
    Exit;
  End;
  { taille des pieces : environ 1500 pieces, de 32 Ko a 4 Mo }
  If Cr.PieceK > 0 Then PL := Cr.PieceK * 1024
  Else
  Begin
    PL := 32768;
    While (CrTot Div PL > 1500) And (PL < 4194304) Do PL := PL * 2;
  End;
  If PL < 16384 Then PL := 16384;
  If PL > 16777216 Then PL := 16777216;
  NP := (CrTot - 1) Div PL + 1;
  If NP > MaxPieces Then
  Begin
    Jobs[J].Err := 'trop de pi'#138'ces : choisir une taille de pi'#138'ce plus grande';
    Exit;
  End;
  Hs := MemAlloc(NP * 20);
  Buf := MemAlloc(65536);
  If (Hs = Nil) Or (Buf = Nil) Then
  Begin
    MemFree(Hs); MemFree(Buf);
    Jobs[J].Err := 'm'#130'moire insuffisante';
    Exit;
  End;
  { SHA-1 des pieces : lecture des fichiers a la suite }
  Sha1Init(Ctx);
  PI_ := 0; Got := 0; Ok := True;
  For F := 0 To CrN - 1 Do
  Begin
    If Multi Then S := Src + PathSep + CrRel[F] Else S := Src;
    If Not FOpen(S, False, H) Then
    Begin
      Jobs[J].Err := 'lecture impossible : ' + S;
      Ok := False;
      Break;
    End;
    Pos_ := 0;
    Left := CrLen[F];
    While Left > 0 Do
    Begin
      Need := MinI(MinI(Left, 65536), PL - Got);
      N := FReadAt(H, Pos_, Buf, 0, Need);
      If N <> Need Then
      Begin
        Jobs[J].Err := 'lecture impossible : ' + S;
        Ok := False;
        Break;
      End;
      Sha1Upd(Ctx, Buf, 0, N);
      Pos_ := Pos_ + N; Left := Left - N; Got := Got + N;
      If Got = PL Then
      Begin
        Sha1Final(Ctx, Hh);
        Move(Hh, Hs^[PI_ * 20], 20);
        Inc(PI_);
        Sha1Init(Ctx);
        Got := 0;
        CrSetProg((PI_ * 1000) Div NP);
        LockG;
        If HelpQuit Then Ok := False;
        UnlockG;
        If Not Ok Then Break;
      End;
    End;
    FClose(H);
    If Not Ok Then Break;
  End;
  If Ok And (Got > 0) Then
  Begin
    Sha1Final(Ctx, Hh);
    Move(Hh, Hs^[PI_ * 20], 20);
    Inc(PI_);
  End;
  MemFree(Buf);
  If Not Ok Then
  Begin
    MemFree(Hs);
    If Jobs[J].Err = '' Then Jobs[J].Err := 'cr'#130'ation interrompue';
    Exit;
  End;
  { dictionnaire info (cles dans l'ordre) }
  BldInit(Inf, NP * 20 + CrN * 300 + 4096);
  BldS(Inf, 'd');
  If Multi Then
  Begin
    BldS(Inf, '5:filesl');
    For F := 0 To CrN - 1 Do
    Begin
      BldS(Inf, 'd6:length');
      BldInt(Inf, CrLen[F]);
      BldS(Inf, '4:pathl');
      S := CrRel[F];
      While S <> '' Do
      Begin
        K := Pos(PathSep, S);
        If K = 0 Then K := Length(S) + 1;
        Comp := Cp850ToUtf8(Copy(S, 1, K - 1));
        BldStr(Inf, Comp);
        Delete(S, 1, K);
      End;
      BldS(Inf, 'ee');
    End;
    BldS(Inf, 'e');
  End
  Else
  Begin
    BldS(Inf, '6:length');
    BldInt(Inf, CrTot);
  End;
  BldS(Inf, '4:name');
  BldStr(Inf, Cp850ToUtf8(Name));
  BldS(Inf, '12:piece length');
  BldInt(Inf, PL);
  BldS(Inf, '6:pieces' + IStr(NP * 20) + ':');
  BldRaw(Inf, Hs, 0, NP * 20);
  If Cr.Private Then BldS(Inf, '7:privatei1e');
  BldS(Inf, 'e');
  MemFree(Hs);
  { fichier .torrent }
  BldInit(X, Inf.Len + 8192);
  BldS(X, 'd');
  If Cr.NTr > 0 Then
  Begin
    BldS(X, '8:announce');
    BldStr(X, Cr.Trk[0]);
  End;
  If Cr.NTr > 1 Then
  Begin
    BldS(X, '13:announce-listl');
    For K := 0 To Cr.NTr - 1 Do
    Begin
      BldS(X, 'l');
      BldStr(X, Cr.Trk[K]);
      BldS(X, 'e');
    End;
    BldS(X, 'e');
  End;
  If Cr.Comment <> '' Then
  Begin
    BldS(X, '7:comment');
    BldStr(X, Cp850ToUtf8(Cr.Comment));
  End;
  BldS(X, '10:created by');
  BldStr(X, AppVer);
  BldS(X, '13:creation date');
  BldInt(X, UnixNow);
  BldS(X, '4:info');
  BldRaw(X, Inf.P, 0, Inf.Len);
  BldS(X, 'e');
  If Inf.Bad Or X.Bad Then Jobs[J].Err := 'm'#130'moire insuffisante'
  Else
  Begin
    MakeDirsOf(Cr.OutF);
    If WriteWhole(Cr.OutF, X.P, X.Len) Then
    Begin
      Jobs[J].Ok := True;
      Jobs[J].Err := IStr(CrN) + ' fichier(s), ' + SizeStr(CrTot) + ', ' + IStr(NP) + ' pi'#138'ces de ' + SizeStr(PL);
      Jobs[J].Url := Base;
    End
    Else Jobs[J].Err := 'impossible d'''#130'crire ' + Cr.OutF;
  End;
  MemFree(Inf.P);
  MemFree(X.P);
End;

{ ---- fil auxiliaire ---- }

Procedure HelperMain(N : LongInt);
Var K, J : LongInt; C : TFCache;
Begin
  CacheInit(C);
  While Not HelpQuit Do
  Begin
    J := -1;
    LockG;
    { les fermetures et les connexions d'abord }
    For K := 0 To MaxJob - 1 Do
      If (J < 0) And (Jobs[K].State = 1) And (Jobs[K].Kind = jkClose) Then J := K;
    For K := 0 To MaxJob - 1 Do
      If (J < 0) And (Jobs[K].State = 1) Then J := K;
    If J >= 0 Then Jobs[J].State := 2;
    UnlockG;
    If J < 0 Then
    Begin
      Snooze(25);
      Continue;
    End;
    Case Jobs[J].Kind Of
      jkConnect : DoConnect(J);
      jkAnnounce : DoAnnounce(J);
      jkCheck : DoCheck(J, C);
      jkCreate : DoCreate(J);
      jkClose : SockClose(Jobs[J].Sock);
    End;
    LockG;
    If Jobs[J].Kind = jkClose Then Jobs[J].State := 0 Else Jobs[J].State := 3;
    UnlockG;
  End;
  CacheDrop(C, -1);
  LockG;
  Dec(HelpAlive);
  UnlockG;
End;

{ ==================================================================== }
{ Pairs : connexions et messages (fil du reseau, semaphore pris)        }
{ ==================================================================== }

Var
  PInB, POutB, PBf : Array[0..MaxPeer - 1] Of PBytes;
  SelK : Array[0..MaxPeer + 3] Of LongInt;
  NowT : LongInt;                      { temps courant du fil du reseau }

Procedure PeerInit(K : LongInt);
Begin
  FillChar(Peers[K], SizeOf(TPeer), 0);
  Peers[K].InB := PInB[K]; Peers[K].OutB := POutB[K]; Peers[K].Bf := PBf[K];
  FillChar(Peers[K].Bf^, BfCap, 0);
  Peers[K].Sock := -1; Peers[K].Job := -1; Peers[K].Kn := -1; Peers[K].Tor := -1;
  Peers[K].AmChoke := True; Peers[K].HeChoke := True;
  Peers[K].MetaPc := -1;
End;

Function PeerSlot : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := MaxPeer - 1 DownTo 0 Do If Peers[K].St = psFree Then R := K;
  PeerSlot := R;
End;

Function TorPeers(T : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St <> psFree) And (Peers[K].Tor = T) Then Inc(N);
  TorPeers := N;
End;

Function TorPeersAct(T : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) Then Inc(N);
  TorPeersAct := N;
End;

Function PeersUsed : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxPeer - 1 Do If Peers[K].St <> psFree Then Inc(N);
  PeersUsed := N;
End;

Procedure PeerFail(K : LongInt; Why : String);
Begin
  If Not Peers[K].Drop Then
  Begin
    Peers[K].Drop := True;
    Peers[K].Why := Copy(Why, 1, 60);
  End;
End;

Function OutRoom(K : LongInt) : LongInt;
Var N : LongInt;
Begin
  If Peers[K].OutPos > 0 Then
  Begin
    N := Peers[K].OutLen - Peers[K].OutPos;
    If N > 0 Then Move(Peers[K].OutB^[Peers[K].OutPos], Peers[K].OutB^[0], N);
    Peers[K].OutLen := N;
    Peers[K].OutPos := 0;
  End;
  OutRoom := OutCap - Peers[K].OutLen;
End;

Procedure OutRaw(K : LongInt; Src : PBytes; Ofs, N : LongInt);
Begin
  If N <= 0 Then Exit;
  If OutRoom(K) < N Then
  Begin
    PeerFail(K, 'tampon d''envoi plein');
    Exit;
  End;
  Move(Src^[Ofs], Peers[K].OutB^[Peers[K].OutLen], N);
  Peers[K].OutLen := Peers[K].OutLen + N;
End;

Procedure OutStr(K : LongInt; S : String);
Var A : Array[0..255] Of Byte; I : LongInt;
Begin
  For I := 1 To Length(S) Do A[I - 1] := Ord(S[I]);
  OutRaw(K, PBytes(@A), 0, Length(S));
End;

Procedure Out32(K, V : LongInt);
Var A : Array[0..3] Of Byte;
Begin
  Put32(PBytes(@A), 0, V);
  OutRaw(K, PBytes(@A), 0, 4);
End;

Procedure OutByte(K, V : LongInt);
Var A : Array[0..0] Of Byte;
Begin
  A[0] := V;
  OutRaw(K, PBytes(@A), 0, 1);
End;

Procedure SendMsg0(K, Id : LongInt);
Begin
  Out32(K, 1);
  OutByte(K, Id);
End;

Procedure SendHave(K, I : LongInt);
Begin
  Out32(K, 5); OutByte(K, 4); Out32(K, I);
End;

Procedure SendReq(K, Id, I, B, L : LongInt);
Begin
  Out32(K, 13); OutByte(K, Id); Out32(K, I); Out32(K, B); Out32(K, L);
End;

Procedure SendHandshake(K : LongInt);
Var A : Array[0..67] Of Byte; I, T : LongInt; S : String;
Begin
  T := Peers[K].Tor;
  S := 'BitTorrent protocol';
  A[0] := 19;
  For I := 1 To 19 Do A[I] := Ord(S[I]);
  For I := 20 To 27 Do A[I] := 0;
  A[25] := $10;                        { protocole d'extension (BEP 10) }
  For I := 0 To 19 Do A[28 + I] := Tors[T].Hash[I];
  For I := 0 To 19 Do A[48 + I] := MyId[I];
  OutRaw(K, PBytes(@A), 0, 68);
End;

Procedure SendBitfield(K : LongInt);
Var T, N : LongInt;
Begin
  T := Peers[K].Tor;
  If Not Tors[T].HasMeta Or Tors[T].Checking Or (Tors[T].HaveN = 0) Then Exit;
  N := BfBytes(T);
  Out32(K, N + 1); OutByte(K, 5);
  OutRaw(K, Tors[T].Have, 0, N);
End;

Procedure SendExtHs(K : LongInt);
Var T : LongInt; S : String;
Begin
  T := Peers[K].Tor;
  S := 'd1:md11:ut_metadatai1ee';
  If Tors[T].HasMeta Then S := S + '13:metadata_sizei' + IStr(Tors[T].InfoLen) + 'e';
  S := S + '1:pi' + IStr(ListenPort) + 'e4:reqqi' + IStr(MaxPQ) + 'e1:v' + IStr(Length(UaStr)) + ':' + UaStr + 'e';
  Out32(K, Length(S) + 2); OutByte(K, 20); OutByte(K, 0);
  OutStr(K, S);
End;

Procedure SendMetaReq(K, Pc : LongInt);
Var S : String;
Begin
  S := 'd8:msg_typei0e5:piecei' + IStr(Pc) + 'ee';
  Out32(K, Length(S) + 2); OutByte(K, 20); OutByte(K, Peers[K].UtMeta);
  OutStr(K, S);
End;

Procedure PeerFlush(K : LongInt);
Var N : LongInt;
Begin
  While (Peers[K].OutLen > Peers[K].OutPos) And Not Peers[K].Drop Do
  Begin
    N := SockSend(Peers[K].Sock, Peers[K].OutB, Peers[K].OutPos, Peers[K].OutLen - Peers[K].OutPos);
    If N < 0 Then
    Begin
      PeerFail(K, 'connexion rompue');
      Exit;
    End;
    If N = 0 Then Exit;
    Peers[K].OutPos := Peers[K].OutPos + N;
    Peers[K].TSend := NowT;
  End;
  If Peers[K].OutPos >= Peers[K].OutLen Then
  Begin
    Peers[K].OutPos := 0;
    Peers[K].OutLen := 0;
  End;
End;

{ ---- pieces commencees ---- }

Function FindPart(T, I : LongInt) : LongInt;
Var P : LongInt;
Begin
  FindPart := -1;
  For P := 0 To MaxPart - 1 Do
    If Parts[P].Used And (Parts[P].Tor = T) And (Parts[P].Piece = I) Then
    Begin
      FindPart := P;
      Exit;
    End;
End;

Procedure PartFree(P : LongInt);
Var T : LongInt;
Begin
  T := Parts[P].Tor;
  If (T >= 0) And Tors[T].Used And (Tors[T].Act <> Nil) Then
  Begin
    Tors[T].Act^[Parts[P].Piece] := 0;
    Dec(Tors[T].NAct);
  End;
  Parts[P].Used := False;
End;

Procedure PartsFreeTor(T : LongInt);
Var P : LongInt;
Begin
  For P := 0 To MaxPart - 1 Do
    If Parts[P].Used And (Parts[P].Tor = T) Then PartFree(P);
  Tors[T].NAct := 0;
End;

{ un autre pair que K a-t-il demande ce bloc ? }
Function OtherReq(K, T, I, B : LongInt) : Boolean;
Var L, R : LongInt;
Begin
  OtherReq := False;
  For L := 0 To MaxPeer - 1 Do
    If (L <> K) And (Peers[L].St = psAct) And (Peers[L].Tor = T) Then
      For R := 0 To Peers[L].NReq - 1 Do
        If (Peers[L].RqP[R] = I) And (Peers[L].RqO[R] = B) Then
        Begin
          OtherReq := True;
          Exit;
        End;
End;

Procedure ReqRemove(K, R : LongInt);
Var J : LongInt;
Begin
  For J := R To Peers[K].NReq - 2 Do
  Begin
    Peers[K].RqP[J] := Peers[K].RqP[J + 1]; Peers[K].RqO[J] := Peers[K].RqO[J + 1];
    Peers[K].RqL[J] := Peers[K].RqL[J + 1]; Peers[K].RqT[J] := Peers[K].RqT[J + 1];
  End;
  Dec(Peers[K].NReq);
End;

{ la requete R de K est abandonnee : le bloc redevient manquant }
Procedure ReqRelease(K, R : LongInt);
Var T, P, B : LongInt;
Begin
  T := Peers[K].Tor;
  P := FindPart(T, Peers[K].RqP[R]);
  B := Peers[K].RqO[R] Div BlkSize;
  If (P >= 0) And (B < Parts[P].NBlk) Then
    If (Parts[P].St[B] = 1) And Not OtherReq(K, T, Peers[K].RqP[R], Peers[K].RqO[R]) Then Parts[P].St[B] := 0;
  ReqRemove(K, R);
End;

Procedure ReqReleaseAll(K : LongInt);
Begin
  While Peers[K].NReq > 0 Do ReqRelease(K, Peers[K].NReq - 1);
End;

{ ---- interet ---- }

Function Wants(K : LongInt) : Boolean;
Var T, B : LongInt;
Begin
  Wants := False;
  T := Peers[K].Tor;
  If (T < 0) Or Not Tors[T].HasMeta Or Tors[T].Complete Or Not Tors[T].Running Then Exit;
  For B := 0 To BfBytes(T) - 1 Do
    If (Peers[K].Bf^[B] And Not Tors[T].Have^[B]) <> 0 Then
    Begin
      Wants := True;
      Exit;
    End;
End;

Procedure UpdInt(K : LongInt);
Var W : Boolean;
Begin
  If Peers[K].St <> psAct Then Exit;
  W := Wants(K);
  If W <> Peers[K].AmInt Then
  Begin
    Peers[K].AmInt := W;
    If W Then SendMsg0(K, 2) Else SendMsg0(K, 3);
  End;
End;

{ ---- choix des blocs ---- }

Procedure ReqBlock(K, P, B : LongInt);
Var I, O, L, N : LongInt;
Begin
  I := Parts[P].Piece;
  O := B * BlkSize;
  L := MinI(BlkSize, PieceSize(Parts[P].Tor, I) - O);
  SendReq(K, 6, I, O, L);
  N := Peers[K].NReq;
  Peers[K].RqP[N] := I; Peers[K].RqO[N] := O; Peers[K].RqL[N] := L; Peers[K].RqT[N] := NowT;
  Inc(Peers[K].NReq);
  If Parts[P].St[B] = 0 Then Parts[P].St[B] := 1;
End;

Function HasReq(K, I, O : LongInt) : Boolean;
Var R : LongInt;
Begin
  HasReq := False;
  For R := 0 To Peers[K].NReq - 1 Do
    If (Peers[K].RqP[R] = I) And (Peers[K].RqO[R] = O) Then HasReq := True;
End;

Function PickOne(K : LongInt) : Boolean;
Var T, P, B, I, X, R, Best, BestA, A, N, Fp : LongInt; Bf : PBytes;
Begin
  PickOne := True;
  T := Peers[K].Tor;
  Bf := Peers[K].Bf;
  { 1. un bloc manquant d'une piece commencee }
  For P := 0 To MaxPart - 1 Do
    If Parts[P].Used And (Parts[P].Tor = T) And GetBit(Bf, Parts[P].Piece) Then
      For B := 0 To Parts[P].NBlk - 1 Do
        If Parts[P].St[B] = 0 Then
        Begin
          ReqBlock(K, P, B);
          Exit;
        End;
  { 2. une nouvelle piece : la plus rare }
  Fp := -1;
  For P := MaxPart - 1 DownTo 0 Do If Not Parts[P].Used Then Fp := P;
  N := Tors[T].NPieces;
  Best := -1; BestA := $7FFFFFFF;
  If Fp >= 0 Then
  Begin
    R := Rnd(N);
    For X := 0 To N - 1 Do
    Begin
      I := R + X;
      If I >= N Then I := I - N;
      If (Tors[T].Act^[I] = 0) And GetBit(Bf, I) And Not GetBit(Tors[T].Have, I) Then
      Begin
        A := Tors[T].Avail^[I];
        If A < BestA Then
        Begin
          Best := I; BestA := A;
          If A <= 1 Then Break;
        End;
      End;
    End;
  End;
  If Best >= 0 Then
  Begin
    P := Fp;
    Parts[P].Used := True;
    Parts[P].Tor := T; Parts[P].TUid := Tors[T].Uid; Parts[P].Piece := Best;
    Parts[P].NBlk := (PieceSize(T, Best) + BlkSize - 1) Div BlkSize;
    Parts[P].Got := 0;
    FillChar(Parts[P].St, SizeOf(Parts[P].St), 0);
    FillChar(Parts[P].Src, SizeOf(Parts[P].Src), 0);
    Tors[T].Act^[Best] := 1;
    Inc(Tors[T].NAct);
    ReqBlock(K, P, 0);
    Exit;
  End;
  { 3. fin de partie : toutes les pieces restantes sont commencees ;
    un bloc deja demande a un autre pair }
  If Tors[T].NPieces - Tors[T].HaveN - Tors[T].NAct = 0 Then
    For P := 0 To MaxPart - 1 Do
      If Parts[P].Used And (Parts[P].Tor = T) And GetBit(Bf, Parts[P].Piece) Then
        For B := 0 To Parts[P].NBlk - 1 Do
          If (Parts[P].St[B] = 1) And Not HasReq(K, Parts[P].Piece, B * BlkSize) Then
          Begin
            ReqBlock(K, P, B);
            Exit;
          End;
  PickOne := False;
End;

Procedure FillRequests(K : LongInt);
Var T : LongInt;
Begin
  T := Peers[K].Tor;
  If (T < 0) Or Not Tors[T].HasMeta Or Tors[T].Complete Or Tors[T].Checking Or Not Tors[T].Running Then Exit;
  If Peers[K].HeChoke Or Not Peers[K].AmInt Then Exit;
  While (Peers[K].NReq < MaxQ) And Not Peers[K].Drop Do
    If Not PickOne(K) Then Break;
End;

{ ---- envoi des blocs demandes ---- }

Procedure AddUp(T, N : LongInt);
Begin
  Tors[T].UpB := Tors[T].UpB + N;
  Tors[T].UpK := Tors[T].UpK + Tors[T].UpB Div 1024;
  Tors[T].UpB := Tors[T].UpB Mod 1024;
End;

Procedure AddDown(T, N : LongInt);
Begin
  Tors[T].DownB := Tors[T].DownB + N;
  Tors[T].DownK := Tors[T].DownK + Tors[T].DownB Div 1024;
  Tors[T].DownB := Tors[T].DownB Mod 1024;
End;

Procedure ServeUploads(K : LongInt);
Var T, I, O, L, J : LongInt;
Begin
  T := Peers[K].Tor;
  If (T < 0) Or Peers[K].AmChoke Or Tors[T].Checking Or Not Tors[T].HasMeta Then Exit;
  While (Peers[K].NPq > 0) And Not Peers[K].Drop Do
  Begin
    I := Peers[K].PqP[0]; O := Peers[K].PqO[0]; L := Peers[K].PqL[0];
    If (CfUlLim > 0) And (UlTok <= 0) Then Exit;
    If OutRoom(K) < L + 13 + 2048 Then Exit;
    J := Peers[K].OutLen;
    Put32(Peers[K].OutB, J, L + 9);
    Peers[K].OutB^[J + 4] := 7;
    Put32(Peers[K].OutB, J + 5, I);
    Put32(Peers[K].OutB, J + 9, O);
    If StoreIO(NetCache, T, I * Tors[T].PieceLen + O, Peers[K].OutB, J + 13, L, False) Then
    Begin
      Peers[K].OutLen := J + 13 + L;
      Peers[K].UlAcc := Peers[K].UlAcc + L;
      Peers[K].UlTot := Peers[K].UlTot + L;
      Tors[T].UlAcc := Tors[T].UlAcc + L;
      AddUp(T, L);
      UlTok := UlTok - L;
      StateDirty := True;
    End;
    For J := 0 To Peers[K].NPq - 2 Do
    Begin
      Peers[K].PqP[J] := Peers[K].PqP[J + 1]; Peers[K].PqO[J] := Peers[K].PqO[J + 1];
      Peers[K].PqL[J] := Peers[K].PqL[J + 1];
    End;
    Dec(Peers[K].NPq);
  End;
End;

{ ---- choke ---- }

Procedure SetChoke(K : LongInt; Ch : Boolean);
Begin
  If Peers[K].AmChoke = Ch Then Exit;
  Peers[K].AmChoke := Ch;
  If Ch Then
  Begin
    SendMsg0(K, 0);
    Peers[K].NPq := 0;
  End
  Else SendMsg0(K, 1);
End;

Function Unchoked(T : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) And Not Peers[K].AmChoke Then Inc(N);
  Unchoked := N;
End;

{ tous les 10 s : les 4 meilleurs debits et un pair optimiste }
Procedure ChokeRound(T : LongInt);
Var C : Array[0..MaxPeer - 1] Of LongInt; V : Array[0..MaxPeer - 1] Of LongInt; N, K, I, J, X, Ch : LongInt;
    Top : Boolean;
Begin
  N := 0;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) And Peers[K].HeInt Then
    Begin
      C[N] := K;
      If Tors[T].Complete Then V[N] := Peers[K].UlRate Else V[N] := Peers[K].DlRate;
      Inc(N);
    End;
  For I := 0 To N - 2 Do
    For J := I + 1 To N - 1 Do
      If V[J] > V[I] Then
      Begin
        X := V[I]; V[I] := V[J]; V[J] := X;
        X := C[I]; C[I] := C[J]; C[J] := X;
      End;
  { optimiste : change toutes les 30 s }
  If (NowT - Tors[T].OptT >= 30000) Or (Tors[T].OptPeer < 0) Or (Peers[MaxI(0, Tors[T].OptPeer)].Tor <> T) Then
  Begin
    Tors[T].OptPeer := -1;
    If N > 4 Then
    Begin
      Ch := 4 + Rnd(N - 4);
      Tors[T].OptPeer := C[Ch];
    End;
    Tors[T].OptT := NowT;
  End;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) Then
    Begin
      Top := False;
      For I := 0 To MinI(N, 4) - 1 Do If C[I] = K Then Top := True;
      Peers[K].Opt := (K = Tors[T].OptPeer) And Not Top;
      SetChoke(K, Not (Top Or Peers[K].Opt));
    End;
End;

{ ---- reception d'un bloc ---- }

Procedure TorCompleted(T : LongInt); Forward;

Procedure PieceDone(P : LongInt);
Var T, I, K, B, S, NSrc, Only, L : LongInt; Ok : Boolean; Seen : Array[0..MaxPeer] Of Boolean;
Begin
  T := Parts[P].Tor;
  I := Parts[P].Piece;
  Ok := PieceCheck(NetCache, T, I, PieceBuf);
  If Ok Then
  Begin
    PartFree(P);
    If Not GetBit(Tors[T].Have, I) Then
    Begin
      SetBit(Tors[T].Have, I);
      Inc(Tors[T].HaveN);
      Tors[T].HaveBytes := Tors[T].HaveBytes + PieceSize(T, I);
    End;
    For K := 0 To MaxPeer - 1 Do
      If (Peers[K].St = psAct) And (Peers[K].Tor = T) Then
      Begin
        SendHave(K, I);
        UpdInt(K);
      End;
    StateDirty := True;
    If Tors[T].HaveN = Tors[T].NPieces Then TorCompleted(T);
    Exit;
  End;
  { piece fausse : rejetee, les pairs qui l'ont envoyee sont suspects }
  For K := 0 To MaxPeer Do Seen[K] := False;
  NSrc := 0; Only := -1;
  For B := 0 To Parts[P].NBlk - 1 Do
  Begin
    S := Parts[P].Src[B] - 1;
    If (S >= 0) And Not Seen[S] Then
    Begin
      Seen[S] := True;
      Inc(NSrc);
      Only := S;
    End;
  End;
  LogAdd(Tors[T].Uid, 'Pi'#138'ce ' + IStr(I) + ' rejet'#130'e (SHA-1 faux), redemand'#130'e');
  For K := 0 To MaxPeer - 1 Do
    If Seen[K] And (Peers[K].St = psAct) And (Peers[K].Tor = T) Then
    Begin
      Inc(Peers[K].Bad);
      If (NSrc = 1) Or (Peers[K].Bad >= 2) Then
      Begin
        LogAdd(Tors[T].Uid, 'Pair ' + IpStr(Peers[K].Ip) + ' '#130'cart'#130' (donn'#130'es fausses)');
        L := Peers[K].Kn;
        If (L >= 0) And (L < Tors[T].NKnown) Then Tors[T].Known[L].Banned := True;
        PeerFail(K, 'donn'#130'es fausses');
        { ses blocs des autres pieces commencees sont oublies }
        For L := 0 To MaxPart - 1 Do
          If (L <> P) And Parts[L].Used And (Parts[L].Tor = T) Then
            For B := 0 To Parts[L].NBlk - 1 Do
              If (Parts[L].Src[B] = K + 1) And (Parts[L].St[B] = 2) Then
              Begin
                Parts[L].St[B] := 0;
                Parts[L].Src[B] := 0;
                Dec(Parts[L].Got);
              End;
      End;
    End;
  If Only < 0 Then Only := 0;
  FillChar(Parts[P].St, SizeOf(Parts[P].St), 0);
  FillChar(Parts[P].Src, SizeOf(Parts[P].Src), 0);
  Parts[P].Got := 0;
End;

Procedure GotBlock(K, I, O : LongInt; D : PBytes; DOfs, N : LongInt);
Var T, R, P, B, L, X : LongInt; Found : Boolean;
Begin
  T := Peers[K].Tor;
  If (T < 0) Or Not Tors[T].HasMeta Or (I < 0) Or (I >= Tors[T].NPieces) Then Exit;
  Found := False;
  For R := 0 To Peers[K].NReq - 1 Do
    If Not Found And (Peers[K].RqP[R] = I) And (Peers[K].RqO[R] = O) Then
    Begin
      ReqRemove(K, R);
      Found := True;
      Break;
    End;
  Peers[K].DlAcc := Peers[K].DlAcc + N;
  Peers[K].DlTot := Peers[K].DlTot + N;
  Peers[K].TBlock := NowT;
  Peers[K].Snub := False;
  Tors[T].DlAcc := Tors[T].DlAcc + N;
  AddDown(T, N);
  P := FindPart(T, I);
  If P < 0 Then Exit;
  If O Mod BlkSize <> 0 Then Exit;
  B := O Div BlkSize;
  If B >= Parts[P].NBlk Then Exit;
  If N <> MinI(BlkSize, PieceSize(T, I) - O) Then Exit;
  If Parts[P].St[B] = 2 Then Exit;
  If Not StoreIO(NetCache, T, I * Tors[T].PieceLen + O, D, DOfs, N, True) Then
  Begin
    Tors[T].Err := 'erreur d'''#130'criture (disque plein ou prot'#130'g'#130' ?)';
    LogAdd(Tors[T].Uid, 'Erreur d'''#130'criture dans ' + Tors[T].Dir);
    Exit;
  End;
  Parts[P].St[B] := 2;
  Parts[P].Src[B] := K + 1;
  Inc(Parts[P].Got);
  { fin de partie : annuler ce bloc chez les autres pairs }
  For L := 0 To MaxPeer - 1 Do
    If (L <> K) And (Peers[L].St = psAct) And (Peers[L].Tor = T) Then
      For X := Peers[L].NReq - 1 DownTo 0 Do
        If (Peers[L].RqP[X] = I) And (Peers[L].RqO[X] = O) Then
        Begin
          SendReq(L, 8, I, O, Peers[L].RqL[X]);
          ReqRemove(L, X);
        End;
  If Parts[P].Got >= Parts[P].NBlk Then PieceDone(P);
End;

{ ---- metadonnees (ut_metadata, BEP 9) ---- }

Procedure MetaInstall(T : LongInt); Forward;

Procedure MetaMsg(K : LongInt; D : PBytes; O, N : LongInt);
Var T, E, Typ, Pc, L, Want, Tot : LongInt; S : String;
Begin
  T := Peers[K].Tor;
  E := BeEnd(D, O, O + N, 0);
  If E < 0 Then Exit;
  Typ := BeIntV(D, BeFind(D, O, E, 'msg_type'), E, -1);
  Pc := BeIntV(D, BeFind(D, O, E, 'piece'), E, -1);
  If Pc < 0 Then Exit;
  Case Typ Of
    0 :
      Begin
        If Peers[K].UtMeta <= 0 Then Exit;
        If Tors[T].HasMeta And (Pc * 16384 < Tors[T].InfoLen) Then
        Begin
          L := MinI(16384, Tors[T].InfoLen - Pc * 16384);
          S := 'd8:msg_typei1e5:piecei' + IStr(Pc) + 'e10:total_sizei' + IStr(Tors[T].InfoLen) + 'ee';
          If OutRoom(K) < L + Length(S) + 64 Then Exit;
          Out32(K, 2 + Length(S) + L); OutByte(K, 20); OutByte(K, Peers[K].UtMeta);
          OutStr(K, S);
          OutRaw(K, Tors[T].Meta, Tors[T].InfoOfs + Pc * 16384, L);
        End
        Else
        Begin
          S := 'd8:msg_typei2e5:piecei' + IStr(Pc) + 'ee';
          Out32(K, 2 + Length(S)); OutByte(K, 20); OutByte(K, Peers[K].UtMeta);
          OutStr(K, S);
        End;
      End;
    1 :
      Begin
        If Tors[T].HasMeta Or (Tors[T].MetaBuf = Nil) Or (Pc <> Peers[K].MetaPc) Then Exit;
        Peers[K].MetaPc := -1;
        Want := MinI(16384, Tors[T].MetaSize - Pc * 16384);
        L := O + N - E;
        If (Want <= 0) Or (L <> Want) Then
        Begin
          If Tors[T].MetaGot[Pc] = 1 Then Tors[T].MetaGot[Pc] := 0;
          Exit;
        End;
        Move(D^[E], Tors[T].MetaBuf^[Pc * 16384], L);
        Tors[T].MetaGot[Pc] := 2;
        Tot := (Tors[T].MetaSize + 16383) Div 16384;
        For L := 0 To Tot - 1 Do If Tors[T].MetaGot[L] <> 2 Then Exit;
        MetaInstall(T);
      End;
    2 :
      Begin
        If Pc = Peers[K].MetaPc Then
        Begin
          If Tors[T].MetaGot[Pc] = 1 Then Tors[T].MetaGot[Pc] := 0;
          Peers[K].MetaPc := -1;
          Peers[K].UtMeta := 0;            { ne plus lui demander }
        End;
      End;
  End;
End;

{ demander les morceaux des metadonnees aux pairs qui les ont }
Procedure MetaAsk(T : LongInt);
Var K, Pc, Tot, Q : LongInt;
Begin
  If Tors[T].HasMeta Or Not Tors[T].Running Then Exit;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) And (Peers[K].UtMeta > 0) And (Peers[K].MetaPc = -1) And
       Not Peers[K].Drop Then
    Begin
      If Tors[T].MetaSize = 0 Then
      Begin
        If (Peers[K].MetaSz <= 0) Or (Peers[K].MetaSz > MaxMeta) Then Continue;
        Tors[T].MetaSize := Peers[K].MetaSz;
        Tors[T].MetaBuf := MemAlloc(Tors[T].MetaSize);
        If Tors[T].MetaBuf = Nil Then
        Begin
          Tors[T].MetaSize := 0;
          Exit;
        End;
        FillChar(Tors[T].MetaGot, SizeOf(Tors[T].MetaGot), 0);
        LogAdd(Tors[T].Uid, 'M'#130'tadonn'#130'es : ' + SizeStr(Tors[T].MetaSize) + ' '#133' recevoir des pairs');
      End;
      If Peers[K].MetaSz <> Tors[T].MetaSize Then Continue;
      Tot := (Tors[T].MetaSize + 16383) Div 16384;
      Pc := -1;
      For Q := 0 To Tot - 1 Do If (Pc < 0) And (Tors[T].MetaGot[Q] = 0) Then Pc := Q;
      If Pc < 0 Then Exit;
      Tors[T].MetaGot[Pc] := 1;
      Peers[K].MetaPc := Pc;
      Peers[K].MetaT := NowT;
      SendMetaReq(K, Pc);
    End;
End;

{ ---- poignee de main et messages ---- }

Function ClientOf(Var Id : THash) : String;
Var C, V, S : String; K : LongInt;
Begin
  If (Id[0] = Ord('-')) And (Id[7] = Ord('-')) Then
  Begin
    C := Chr(Id[1]) + Chr(Id[2]);
    V := '';
    For K := 3 To 6 Do
      If Chr(Id[K]) In ['0'..'9', 'A'..'Z'] Then
      Begin
        If V <> '' Then V := V + '.';
        V := V + Chr(Id[K]);
      End;
    If C = 'AZ' Then S := 'Vuze'
    Else If C = 'UT' Then S := 'uTorrent'
    Else If C = 'TR' Then S := 'Transmission'
    Else If C = 'qB' Then S := 'qBittorrent'
    Else If C = 'DE' Then S := 'Deluge'
    Else If C = 'LT' Then S := 'libtorrent'
    Else If C = 'lt' Then S := 'rTorrent'
    Else If C = 'BT' Then S := 'BitTorrent'
    Else If C = 'BI' Then S := 'BiglyBT'
    Else If C = 'KT' Then S := 'KTorrent'
    Else If C = 'TX' Then S := 'Tixati'
    Else If C = 'WW' Then S := 'WebTorrent'
    Else If C = 'FD' Then S := 'Free Download Manager'
    Else If C = 'OZ' Then S := 'OS2-Zero Torrent'
    Else If C = 'A2' Then S := 'aria2'
    Else S := C;
    ClientOf := S + ' ' + V;
  End
  Else If (Id[0] = Ord('A')) And (Id[1] = Ord('2')) And (Id[2] = Ord('-')) Then
  Begin
    V := '';
    K := 3;
    While (K < 12) And (Chr(Id[K]) In ['0'..'9', '-']) Do
    Begin
      If Id[K] = Ord('-') Then V := V + '.' Else V := V + Chr(Id[K]);
      Inc(K);
    End;
    While (V <> '') And (V[Length(V)] = '.') Do Delete(V, Length(V), 1);
    ClientOf := 'aria2 ' + V;
  End
  Else If (Id[0] = Ord('M')) And (Chr(Id[1]) In ['0'..'9']) Then ClientOf := 'BitTorrent (mainline)'
  Else ClientOf := 'inconnu';
End;

Procedure ExtHs(K : LongInt; D : PBytes; O, N : LongInt);
Var M, V, E : LongInt;
Begin
  E := O + N;
  If (N < 2) Or (D^[O] <> Ord('d')) Then Exit;
  M := BeFind(D, O, E, 'm');
  If M >= 0 Then Peers[K].UtMeta := BeIntV(D, BeFind(D, M, E, 'ut_metadata'), E, 0);
  Peers[K].MetaSz := BeIntV(D, BeFind(D, O, E, 'metadata_size'), E, 0);
  V := BeFind(D, O, E, 'v');
  If V >= 0 Then Peers[K].Client := Copy(Utf8To850(BeStrS(D, V, E), '?'), 1, 40);
  MetaAsk(Peers[K].Tor);
End;

{ bits de Bf (Nb octets) : compte, et faux s'il y a des bits apres la derniere piece }
Function BfCount(T : LongInt; Bf : PBytes; Var Cnt : LongInt) : Boolean;
Var I, N : LongInt;
Begin
  BfCount := True;
  Cnt := 0;
  N := Tors[T].NPieces;
  For I := 0 To N - 1 Do If GetBit(Bf, I) Then Inc(Cnt);
  For I := N To ((N + 7) Div 8) * 8 - 1 Do
    If GetBit(Bf, I) Then BfCount := False;
  For I := (N + 7) Div 8 To BfCap - 1 Do If Bf^[I] <> 0 Then BfCount := False;
End;

Procedure AvAdd(K, D : LongInt);
Var T, I : LongInt;
Begin
  T := Peers[K].Tor;
  If (T < 0) Or Not Tors[T].HasMeta Then Exit;
  For I := 0 To Tors[T].NPieces - 1 Do
    If GetBit(Peers[K].Bf, I) Then Tors[T].Avail^[I] := Tors[T].Avail^[I] + D;
End;

Procedure HandleMsg(K : LongInt; D : PBytes; O, L : LongInt);
Var T, Id, I, B, N, R, U : LongInt;
Begin
  T := Peers[K].Tor;
  Id := D^[O];
  Case Id Of
    0 :
      Begin
        Peers[K].HeChoke := True;
        ReqReleaseAll(K);
      End;
    1 : Peers[K].HeChoke := False;
    2 :
      Begin
        Peers[K].HeInt := True;
        If Peers[K].AmChoke And (Unchoked(T) < 4) And Tors[T].HasMeta Then SetChoke(K, False);
      End;
    3 :
      Begin
        Peers[K].HeInt := False;
        If Not Peers[K].AmChoke Then SetChoke(K, True);
      End;
    4 :
      If L >= 5 Then
      Begin
        I := Get32(D, O + 1);
        If (I < 0) Or (I >= BfCap * 8) Or (Tors[T].HasMeta And (I >= Tors[T].NPieces)) Then
        Begin
          PeerFail(K, 'message have invalide');
          Exit;
        End;
        If Not GetBit(Peers[K].Bf, I) Then
        Begin
          SetBit(Peers[K].Bf, I);
          Inc(Peers[K].HaveN);
          If Peers[K].AvOn Then Inc(Tors[T].Avail^[I]);
          If Tors[T].HasMeta And Not Peers[K].AmInt And Not GetBit(Tors[T].Have, I) Then UpdInt(K);
        End;
      End;
    5 :
      Begin
        N := L - 1;
        If (N > BfCap) Or (Tors[T].HasMeta And (N <> BfBytes(T))) Then
        Begin
          PeerFail(K, 'bitfield invalide');
          Exit;
        End;
        If Peers[K].AvOn Then AvAdd(K, -1);
        FillChar(Peers[K].Bf^, BfCap, 0);
        Move(D^[O + 1], Peers[K].Bf^[0], N);
        If Tors[T].HasMeta Then
        Begin
          If Not BfCount(T, Peers[K].Bf, Peers[K].HaveN) Then
          Begin
            PeerFail(K, 'bitfield invalide');
            Exit;
          End;
          AvAdd(K, 1);
          Peers[K].AvOn := True;
          UpdInt(K);
        End;
      End;
    6 :
      If L >= 13 Then
      Begin
        I := Get32(D, O + 1); B := Get32(D, O + 5); N := Get32(D, O + 9);
        If Peers[K].AmChoke Or Not Tors[T].HasMeta Then Exit;
        If (I < 0) Or (I >= Tors[T].NPieces) Or Not GetBit(Tors[T].Have, I) Or (B < 0) Or (N <= 0) Or
           (N > 32768) Or (B + N > PieceSize(T, I)) Then Exit;
        If Peers[K].NPq < MaxPQ Then
        Begin
          R := Peers[K].NPq;
          Peers[K].PqP[R] := I; Peers[K].PqO[R] := B; Peers[K].PqL[R] := N;
          Inc(Peers[K].NPq);
        End;
      End;
    7 :
      If L >= 9 Then GotBlock(K, Get32(D, O + 1), Get32(D, O + 5), D, O + 9, L - 9);
    8 :
      If L >= 13 Then
      Begin
        I := Get32(D, O + 1); B := Get32(D, O + 5);
        R := 0;
        While R < Peers[K].NPq Do
          If (Peers[K].PqP[R] = I) And (Peers[K].PqO[R] = B) Then
          Begin
            For U := R To Peers[K].NPq - 2 Do
            Begin
              Peers[K].PqP[U] := Peers[K].PqP[U + 1]; Peers[K].PqO[U] := Peers[K].PqO[U + 1];
              Peers[K].PqL[U] := Peers[K].PqL[U + 1];
            End;
            Dec(Peers[K].NPq);
          End
          Else Inc(R);
      End;
    20 :
      If (L >= 2) And Peers[K].Ext Then
      Begin
        If D^[O + 1] = 0 Then ExtHs(K, D, O + 2, L - 2)
        Else If D^[O + 1] = 1 Then MetaMsg(K, D, O + 2, L - 2);
      End;
  End;
End;

{ poignee de main recue (D^[0..67]) }
Procedure GotHandshake(K : LongInt);
Var I, T, Kn : LongInt; S : String; Same : Boolean;
Begin
  T := Peers[K].Tor;
  For I := 0 To 19 Do Peers[K].PId[I] := Peers[K].InB^[48 + I];
  Same := True;
  For I := 0 To 19 Do If Peers[K].PId[I] <> MyId[I] Then Same := False;
  If Same Then
  Begin
    Kn := Peers[K].Kn;
    If (Kn >= 0) And (Kn < Tors[T].NKnown) Then Tors[T].Known[Kn].Banned := True;
    PeerFail(K, 'connexion '#133' soi-m'#136'me');
    Exit;
  End;
  Peers[K].Ext := (Peers[K].InB^[25] And $10) <> 0;
  Peers[K].Client := ClientOf(Peers[K].PId);
  Peers[K].HsDone := True;
  Peers[K].St := psAct;
  Peers[K].TBlock := NowT;
  If Not Peers[K].Incoming Then SendBitfield(K);
  If Peers[K].Ext Then SendExtHs(K);
  S := '';
  If Peers[K].Incoming Then S := ' (entrant)';
  LogAdd(Tors[T].Uid, 'Pair ' + IpStr(Peers[K].Ip) + ':' + IStr(Peers[K].Port) + ' connect'#130' : ' + Peers[K].Client + S);
End;

Procedure PeerParse(K : LongInt);
Var P, L, T, I : LongInt; D : PBytes; S : String; Ok : Boolean; H : THash;
Begin
  D := Peers[K].InB;
  P := 0;
  While Not Peers[K].Drop Do
  Begin
    If Not Peers[K].HsDone Then
    Begin
      If Peers[K].InLen < 48 Then Break;
      S := 'BitTorrent protocol';
      Ok := D^[0] = 19;
      For I := 1 To 19 Do If D^[I] <> Ord(S[I]) Then Ok := False;
      If Not Ok Then
      Begin
        PeerFail(K, 'protocole inconnu (chiffrement ?)');
        Break;
      End;
      For I := 0 To 19 Do H[I] := D^[28 + I];
      If Peers[K].Tor < 0 Then
      Begin
        { connexion entrante : quel torrent ? }
        T := FindHash(H);
        If (T < 0) Or Not Tors[T].Running Or Tors[T].SeedDone Or (TorPeers(T) > CfPeers + 4) Then
        Begin
          PeerFail(K, 'torrent inconnu ou complet');
          Break;
        End;
        Peers[K].Tor := T; Peers[K].TUid := Tors[T].Uid;
        SendHandshake(K);
        SendBitfield(K);
      End
      Else If Not SameHash(H, Tors[Peers[K].Tor].Hash) Then
      Begin
        PeerFail(K, 'mauvais torrent');
        Break;
      End;
      If Peers[K].InLen < 68 Then Break;
      GotHandshake(K);
      P := 68;
      Continue;
    End;
    If Peers[K].InLen - P < 4 Then Break;
    L := Get32(D, P);
    If L = 0 Then
    Begin
      P := P + 4;
      Continue;
    End;
    If (L < 0) Or (L > InCap - 4) Then
    Begin
      PeerFail(K, 'message trop long');
      Break;
    End;
    If Peers[K].InLen - P < 4 + L Then Break;
    HandleMsg(K, D, P + 4, L);
    P := P + 4 + L;
  End;
  If P > 0 Then
  Begin
    L := Peers[K].InLen - P;
    If L > 0 Then Move(D^[P], D^[0], L);
    Peers[K].InLen := L;
  End;
End;

Procedure PeerRead(K : LongInt);
Var N, Mx : LongInt;
Begin
  Mx := InCap - Peers[K].InLen;
  If (CfDlLim > 0) And (Peers[K].St = psAct) Then Mx := MinI(Mx, MaxI(DlTok, 0));
  If Mx <= 0 Then Exit;
  N := SockRecv(Peers[K].Sock, Peers[K].InB, Peers[K].InLen, Mx);
  If N = -2 Then Exit;
  If N = 0 Then
  Begin
    PeerFail(K, 'ferm'#130'e par le pair');
    Exit;
  End;
  If N < 0 Then
  Begin
    PeerFail(K, 'erreur de r'#130'ception');
    Exit;
  End;
  Peers[K].InLen := Peers[K].InLen + N;
  Peers[K].TRecv := NowT;
  DlTok := DlTok - N;
  PeerParse(K);
End;

{ fin d'une connexion (le socket est ferme par un fil auxiliaire) }
Procedure PeerDrop(K : LongInt);
Var T, Kn, J, Bk : LongInt; Long_ : Boolean;
Begin
  T := Peers[K].Tor;
  If (T >= 0) And Tors[T].Used Then
  Begin
    If Peers[K].St = psAct Then ReqReleaseAll(K);
    If Peers[K].AvOn Then AvAdd(K, -1);
    If (Peers[K].MetaPc >= 0) And (Tors[T].MetaGot[Peers[K].MetaPc] = 1) Then Tors[T].MetaGot[Peers[K].MetaPc] := 0;
    Kn := Peers[K].Kn;
    If (Kn >= 0) And (Kn < Tors[T].NKnown) Then
    Begin
      Tors[T].Known[Kn].InUse := False;
      Long_ := Peers[K].HsDone And (NowT - Peers[K].TConn > 60000);
      If Peers[K].NoPen Then
        Tors[T].Known[Kn].NextTry := NowT
      Else
      Begin
        If Long_ Then Tors[T].Known[Kn].Fails := 0 Else Inc(Tors[T].Known[Kn].Fails);
        Bk := 15000;
        For J := 2 To MinI(Tors[T].Known[Kn].Fails, 7) Do Bk := Bk * 2;
        Tors[T].Known[Kn].NextTry := NowT + Bk;
      End;
    End;
    If Tors[T].OptPeer = K Then Tors[T].OptPeer := -1;
    If Peers[K].HsDone Then
      LogAdd(Tors[T].Uid, 'Pair ' + IpStr(Peers[K].Ip) + ' d'#130'connect'#130' : ' + Peers[K].Why);
  End;
  If Peers[K].St = psConn Then
  Begin
    J := Peers[K].Job;
    If (J >= 0) And (Jobs[J].Kind = jkConnect) And (Jobs[J].Aux = K) Then Jobs[J].Aux := -1;
  End;
  If Peers[K].Sock >= 0 Then CloseLater(Peers[K].Sock);
  PeerInit(K);
End;

{ connexion etablie (sortante) : poignee de main et bitfield }
Procedure PeerStart(K, S : LongInt);
Begin
  Peers[K].Sock := S;
  SockNb(S);
  Peers[K].St := psHs;
  Peers[K].TConn := NowT; Peers[K].TRecv := NowT; Peers[K].TSend := NowT;
  SendHandshake(K);
  { le bitfield attend la poignee de main du pair (aria2 refuse sinon) }
  PeerFlush(K);
End;

Procedure StartConnect(T, Kn : LongInt);
Var K, J : LongInt;
Begin
  K := PeerSlot;
  If K < 0 Then Exit;
  J := JobNew(jkConnect);
  If J < 0 Then Exit;
  PeerInit(K);
  Peers[K].St := psConn;
  Peers[K].Tor := T; Peers[K].TUid := Tors[T].Uid;
  Peers[K].Ip := Tors[T].Known[Kn].Ip; Peers[K].Port := Tors[T].Known[Kn].Port;
  Peers[K].Kn := Kn; Peers[K].Job := J;
  Peers[K].TConn := NowT;
  Tors[T].Known[Kn].InUse := True;
  Jobs[J].Ip := Peers[K].Ip; Jobs[J].Port := Peers[K].Port;
  Jobs[J].Aux := K; Jobs[J].TUid := Tors[T].Uid;
  Jobs[J].State := 1;
End;

Procedure AcceptAll;
Var S, Ip, Port, K : LongInt;
Begin
  Repeat
    S := TcpAccept(ListenSock, Ip, Port);
    If S < 0 Then Exit;
    K := PeerSlot;
    If K < 0 Then CloseLater(S)
    Else
    Begin
      PeerInit(K);
      Peers[K].St := psHs;
      Peers[K].Sock := S;
      SockNb(S);
      Peers[K].Ip := Ip; Peers[K].Port := Port;
      Peers[K].Incoming := True;
      Peers[K].TConn := NowT; Peers[K].TRecv := NowT; Peers[K].TSend := NowT;
    End;
  Until False;
End;

{ ==================================================================== }
{ Torrents : etats, annonces, connexions, commandes                     }
{ ==================================================================== }

Function RatioOf(T : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := Tors[T].Total Div 1024;
  If D <= 0 Then D := 1;
  If Tors[T].UpK < 20000000 Then RatioOf := Tors[T].UpK * 100 Div D
  Else RatioOf := (Tors[T].UpK Div D) * 100;
End;

Function RatioLim(T : LongInt) : LongInt;
Begin
  If Tors[T].Ratio > 0 Then RatioLim := Tors[T].Ratio Else RatioLim := CfRatio;
End;

Function TorState(T : LongInt) : LongInt;
Var K : LongInt; Got : Boolean;
Begin
  If Tors[T].Err <> '' Then TorState := tsErr
  Else If Tors[T].Checking Or Tors[T].NeedCheck Then TorState := tsCheck
  Else If Not Tors[T].Running Then
  Begin
    If Tors[T].SeedDone Then TorState := tsDone Else TorState := tsPause;
  End
  Else If Not Tors[T].HasMeta Then TorState := tsMeta
  Else If Tors[T].Complete Then TorState := tsSeed
  Else
  Begin
    Got := Tors[T].DlRate > 0;
    For K := 0 To MaxPeer - 1 Do
      If (Peers[K].St = psAct) And (Peers[K].Tor = T) And Not Peers[K].HeChoke Then Got := True;
    If Got Then TorState := tsDown Else TorState := tsSearch;
  End;
End;

Function StateName(S : LongInt) : String;
Begin
  Case S Of
    tsSearch : StateName := 'Recherche de pairs';
    tsDown : StateName := 'T'#130'l'#130'chargement';
    tsSeed : StateName := 'Partage';
    tsPause : StateName := 'Suspendu';
    tsCheck : StateName := 'V'#130'rification';
    tsErr : StateName := 'Erreur';
    tsDone : StateName := 'Termin'#130;
    tsMeta : StateName := 'M'#130'tadonn'#130'es';
  Else
    StateName := '?';
  End;
End;

Function AnyFileExists(T : LongInt) : Boolean;
Var F : LongInt;
Begin
  AnyFileExists := False;
  For F := 0 To Tors[T].NFiles - 1 Do
    If PathSize(FilePath(T, F)) >= 0 Then
    Begin
      AnyFileExists := True;
      Exit;
    End;
End;

Function Hex8(T : LongInt) : String;
Begin
  Hex8 := UpS(Copy(HashHex(Tors[T].Hash), 1, 8));
End;

Procedure DropPeersOf(T : LongInt; Why : String; NoPen : Boolean);
Var K : LongInt;
Begin
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St <> psFree) And (Peers[K].Tor = T) Then
    Begin
      Peers[K].NoPen := NoPen;
      PeerFail(K, Why);
      PeerDrop(K);
    End;
End;

{ ---- annonces ---- }

Procedure AnnSend(T, R, Ev : LongInt);
Var J : LongInt;
Begin
  J := JobNew(jkAnnounce);
  If J < 0 Then Exit;
  Jobs[J].Url := Tors[T].Trk[R].Url;
  Jobs[J].Ev := Ev;
  Jobs[J].Up := Tors[T].UpK;
  Jobs[J].Down := Tors[T].DownK;
  If Tors[T].HasMeta Then Jobs[J].Left := Tors[T].Total - Tors[T].HaveBytes Else Jobs[J].Left := 16777216;
  Jobs[J].LPort := ListenPort;
  If Jobs[J].LPort <= 0 Then Jobs[J].LPort := CfPort;
  Jobs[J].Hash := Tors[T].Hash;
  Jobs[J].Tor := T; Jobs[J].TUid := Tors[T].Uid;
  Jobs[J].State := 1;
  If Ev <> evStopped Then
  Begin
    Tors[T].Trk[R].Busy := True;
    Tors[T].Trk[R].Msg := 'annonce en cours...';
  End;
End;

Procedure AnnTick(T : LongInt);
Var R, Q, Ev : LongInt; Ok : Boolean;
Begin
  For R := 0 To Tors[T].NTrk - 1 Do
  Begin
    If Tors[T].Trk[R].Busy Or (Tors[T].Trk[R].NextT - NowT > 0) Then Continue;
    Ok := True;
    For Q := 0 To R - 1 Do
      If (Tors[T].Trk[Q].Tier = Tors[T].Trk[R].Tier) And ((Tors[T].Trk[Q].Fails = 0) Or Tors[T].Trk[Q].Busy) Then Ok := False;
    If Not Ok Then Continue;
    If JobsOf(jkAnnounce) >= NHelp - 2 Then Exit;
    Ev := evNone;
    If Not Tors[T].Trk[R].Started Then Ev := evStarted
    Else If Tors[T].Complete And Tors[T].SendDone And Not Tors[T].Trk[R].DoneSent Then Ev := evCompleted;
    AnnSend(T, R, Ev);
  End;
End;

Procedure AnnDone(J : LongInt);
Var T, R, Q, F, K, Iv, Bk : LongInt; Tmp : TTracker;
Begin
  T := FindTor(Jobs[J].TUid);
  If T < 0 Then Exit;
  R := -1;
  For K := 0 To Tors[T].NTrk - 1 Do If Tors[T].Trk[K].Url = Jobs[J].Url Then R := K;
  If R < 0 Then Exit;
  If Jobs[J].Ev = evStopped Then
  Begin
    Tors[T].Trk[R].Started := False;
    Tors[T].Trk[R].DoneSent := False;
    Exit;
  End;
  Tors[T].Trk[R].Busy := False;
  Tors[T].Trk[R].LastT := NowT;
  If Not Tors[T].Running Then Exit;
  If Jobs[J].Ok Then
  Begin
    Tors[T].Trk[R].Fails := 0;
    If Jobs[J].Ev = evStarted Then Tors[T].Trk[R].Started := True;
    If Jobs[J].Ev = evCompleted Then Tors[T].Trk[R].DoneSent := True;
    Iv := Jobs[J].Interval;
    If Iv < Jobs[J].MinInt Then Iv := Jobs[J].MinInt;
    If Iv < 30 Then Iv := 30;
    If Iv > 7200 Then Iv := 7200;
    Tors[T].Trk[R].Interval := Iv;
    Tors[T].Trk[R].MinInt := Jobs[J].MinInt;
    Tors[T].Trk[R].NextT := NowT + Iv * 1000;
    Tors[T].Trk[R].Seeds := Jobs[J].Seeds;
    Tors[T].Trk[R].Leech := Jobs[J].Leech;
    Tors[T].Trk[R].LastN := Jobs[J].NPeers;
    Tors[T].Trk[R].Msg := 'OK, ' + IStr(Jobs[J].NPeers) + ' pair(s)';
    For K := 0 To Jobs[J].NPeers - 1 Do KnownAdd(T, Jobs[J].PIp[K], Jobs[J].PPort[K]);
    LogAdd(Tors[T].Uid, 'Tracker ' + Copy(Jobs[J].Url, 1, 60) + ' : ' + IStr(Jobs[J].NPeers) + ' pair(s)');
    { le tracker qui repond passe en tete de son niveau (BEP 12) }
    F := R;
    For Q := R - 1 DownTo 0 Do If Tors[T].Trk[Q].Tier = Tors[T].Trk[R].Tier Then F := Q;
    If F < R Then
    Begin
      Tmp := Tors[T].Trk[R];
      For Q := R DownTo F + 1 Do Tors[T].Trk[Q] := Tors[T].Trk[Q - 1];
      Tors[T].Trk[F] := Tmp;
    End;
  End
  Else
  Begin
    Inc(Tors[T].Trk[R].Fails);
    Bk := 30000;
    For K := 2 To MinI(Tors[T].Trk[R].Fails, 7) Do Bk := Bk * 2;
    If Bk > 1800000 Then Bk := 1800000;
    Tors[T].Trk[R].NextT := NowT + Bk;
    Tors[T].Trk[R].Msg := Copy(Jobs[J].Err, 1, 90);
    LogAdd(Tors[T].Uid, 'Tracker ' + Copy(Jobs[J].Url, 1, 50) + ' : ' + Jobs[J].Err);
  End;
End;

{ arret : plus de connexions, annonce stopped }
Procedure TorStop(T : LongInt; Why : String);
Var R : LongInt;
Begin
  DropPeersOf(T, Why, True);
  PartsFreeTor(T);
  For R := 0 To Tors[T].NTrk - 1 Do
  Begin
    If Tors[T].Trk[R].Started Then AnnSend(T, R, evStopped);
    Tors[T].Trk[R].Started := False;
    Tors[T].Trk[R].Busy := False;
    Tors[T].Trk[R].DoneSent := False;
    Tors[T].Trk[R].NextT := NowT;
    Tors[T].Trk[R].Fails := 0;
  End;
  CacheDrop(NetCache, Tors[T].Uid);
End;

{ ---- connexions sortantes ---- }

Function PeerKnownBusy(T, Ip, Port : LongInt) : Boolean;
Var K : LongInt;
Begin
  PeerKnownBusy := False;
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St <> psFree) And (Peers[K].Tor = T) And (Peers[K].Ip = Ip) And (Peers[K].Port = Port) Then
      PeerKnownBusy := True;
End;

Procedure ConnTick(T : LongInt);
Var N, X, K, St, Lim : LongInt;
Begin
  If Tors[T].NKnown = 0 Then Exit;
  Lim := CfPeers;
  If Tors[T].Complete Then Lim := MaxI(2, CfPeers Div 2);
  N := TorPeers(T);
  St := Rnd(Tors[T].NKnown);
  For X := 0 To Tors[T].NKnown - 1 Do
  Begin
    If N >= Lim Then Exit;
    If PeersUsed >= MaxPeer - 2 Then Exit;
    If JobsOf(jkConnect) >= 3 Then Exit;
    K := (St + X) Mod Tors[T].NKnown;
    If Tors[T].Known[K].InUse Or Tors[T].Known[K].Banned Then Continue;
    If Tors[T].Known[K].NextTry - NowT > 0 Then Continue;
    If PeerKnownBusy(T, Tors[T].Known[K].Ip, Tors[T].Known[K].Port) Then Continue;
    StartConnect(T, K);
    Inc(N);
  End;
End;

{ ---- fin du telechargement ---- }

Procedure TorCompleted(T : LongInt);
Var K : LongInt;
Begin
  If Tors[T].Complete Then Exit;
  Tors[T].Complete := True;
  Tors[T].DoneT := NowT;
  PartsFreeTor(T);
  CacheDrop(NetCache, Tors[T].Uid);
  If Not Tors[T].WasComplete Then
  Begin
    Tors[T].SendDone := True;
    For K := 0 To Tors[T].NTrk - 1 Do
      If Tors[T].Trk[K].Started And Not Tors[T].Trk[K].Busy Then Tors[T].Trk[K].NextT := NowT;
    SetNotice('T'#130'l'#130'chargement termin'#130' : ' + Utf8To850(Tors[T].Name, '?'));
  End;
  Tors[T].WasComplete := True;
  LogAdd(Tors[T].Uid, 'T'#130'l'#130'chargement termin'#130' (' + SizeStr(Tors[T].Total) + ')');
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) Then
    Begin
      UpdInt(K);
      If Peers[K].HaveN >= Tors[T].NPieces Then PeerFail(K, 'deux sources compl'#138'tes');
    End;
  StateDirty := True;
End;

{ ---- metadonnees recues (lien magnet) ---- }

Procedure ValidatePeers(T : LongInt);
Var K, C : LongInt;
Begin
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) Then
    Begin
      If Not BfCount(T, Peers[K].Bf, C) Then
      Begin
        PeerFail(K, 'bitfield invalide');
        Continue;
      End;
      Peers[K].HaveN := C;
      AvAdd(K, 1);
      Peers[K].AvOn := True;
      Peers[K].MetaPc := -1;
      UpdInt(K);
    End;
End;

Procedure MetaInstall(T : LongInt);
Var X : TBld; H : THash; K, Tr : LongInt; Err : String; Ok : Boolean;
Begin
  Sha1Mem(Tors[T].MetaBuf, 0, Tors[T].MetaSize, H);
  If Not SameHash(H, Tors[T].Hash) Then
  Begin
    LogAdd(Tors[T].Uid, 'M'#130'tadonn'#130'es fausses (SHA-1), nouvelle demande');
    FillChar(Tors[T].MetaGot, SizeOf(Tors[T].MetaGot), 0);
    Exit;
  End;
  BldInit(X, Tors[T].MetaSize + 4096);
  BldS(X, 'd');
  If Tors[T].NTrk > 0 Then
  Begin
    BldS(X, '8:announce');
    BldStr(X, Tors[T].Trk[0].Url);
    BldS(X, '13:announce-listl');
    For Tr := 0 To Tors[T].NTrk - 1 Do
    Begin
      BldS(X, 'l');
      BldStr(X, Tors[T].Trk[Tr].Url);
      BldS(X, 'e');
    End;
    BldS(X, 'e');
  End;
  BldS(X, '4:info');
  BldRaw(X, Tors[T].MetaBuf, 0, Tors[T].MetaSize);
  BldS(X, 'e');
  If X.Bad Then
  Begin
    MemFree(X.P);
    Tors[T].Err := 'm'#130'moire insuffisante';
    Exit;
  End;
  { les trackers sont relus de la metainfo }
  Tors[T].NTrk := 0;
  Ok := LoadMeta(T, X.P, X.Len, Err);
  Tors[T].MetaSize := 0;
  If Not Ok Then
  Begin
    MemFree(X.P);
    Tors[T].Err := Copy(Err, 1, 120);
    LogAdd(Tors[T].Uid, 'M'#130'tadonn'#130'es refus'#130'es : ' + Err);
    Exit;
  End;
  For Tr := 0 To Tors[T].NTrk - 1 Do Tors[T].Trk[Tr].NextT := NowT + 60000;
  LogAdd(Tors[T].Uid, 'M'#130'tadonn'#130'es re'#135'ues : ' + Utf8To850(Tors[T].Name, '?') + ' (' + SizeStr(Tors[T].Total) + ', ' +
         IStr(Tors[T].NPieces) + ' pi'#138'ces)');
  If AppDir <> '' Then
  Begin
    Tors[T].TorFile := AppDir + Hex8(T) + '.TOR';
    If Not WriteWhole(Tors[T].TorFile, Tors[T].Meta, Tors[T].MetaLen) Then Tors[T].TorFile := '';
  End;
  If ConsoleMode Then
  Begin
    Err := Tors[T].Dir + SafeComp(Tors[T].Name) + '.torrent';
    If WriteWhole(Err, Tors[T].Meta, Tors[T].MetaLen) Then LogAdd(Tors[T].Uid, 'Fichier .torrent enregistr'#130' : ' + Err);
  End;
  If AnyFileExists(T) Then
  Begin
    { des fichiers existent : verification (les pairs seront reconnectes) }
    Tors[T].NeedCheck := True;
  End
  Else
  Begin
    PrepareFiles(T);
    ValidatePeers(T);
  End;
  K := 0;
  StateDirty := True;
End;

Procedure MetaTimeouts(T : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxPeer - 1 Do
    If (Peers[K].St = psAct) And (Peers[K].Tor = T) And (Peers[K].MetaPc >= 0) And (NowT - Peers[K].MetaT > 20000) Then
    Begin
      If Tors[T].MetaGot[Peers[K].MetaPc] = 1 Then Tors[T].MetaGot[Peers[K].MetaPc] := 0;
      Peers[K].MetaPc := -1;
      Peers[K].UtMeta := 0;
    End;
End;

{ ---- verification ---- }

Procedure CheckStart(T : LongInt);
Var J : LongInt;
Begin
  J := JobNew(jkCheck);
  If J < 0 Then Exit;
  DropPeersOf(T, 'v'#130'rification des donn'#130'es', True);
  PartsFreeTor(T);
  CacheDrop(NetCache, Tors[T].Uid);
  FillChar(Tors[T].Have^, Tors[T].NPieces Div 8 + 8, 0);
  Tors[T].HaveN := 0;
  Tors[T].HaveBytes := 0;
  Tors[T].Complete := False;
  Tors[T].Checking := True;
  Tors[T].NeedCheck := False;
  Tors[T].CheckPos := 0;
  Jobs[J].Tor := T; Jobs[J].TUid := Tors[T].Uid;
  Jobs[J].State := 1;
  LogAdd(Tors[T].Uid, 'V'#130'rification des donn'#130'es...');
End;

Procedure CheckDone(J : LongInt);
Var T : LongInt;
Begin
  T := FindTor(Jobs[J].TUid);
  If T < 0 Then Exit;
  Tors[T].Checking := False;
  If Tors[T].Removing Then Exit;
  LogAdd(Tors[T].Uid, 'V'#130'rification termin'#130'e : ' + IStr(Tors[T].HaveN) + ' / ' + IStr(Tors[T].NPieces) + ' pi'#138'ces pr'#130'sentes');
  If Tors[T].HaveN = Tors[T].NPieces Then
  Begin
    Tors[T].Complete := True;
    Tors[T].WasComplete := True;
  End
  Else PrepareFiles(T);
  StateDirty := True;
End;

{ ---- ajout d'un torrent ---- }

Function DirFix(D : String) : String;
Begin
  If D = '' Then D := CfDir;
  If (D <> '') And (D[Length(D)] <> PathSep) Then D := D + PathSep;
  DirFix := D;
End;

Function DupOf(T : LongInt) : LongInt;
Var K : LongInt;
Begin
  DupOf := -1;
  For K := 0 To MaxTor - 1 Do
    If (K <> T) And Tors[K].Used And Not Tors[K].Removing And SameHash(Tors[K].Hash, Tors[T].Hash) Then DupOf := K;
End;

{ ajoute le .torrent Path ; -1 en cas d'erreur (Notice) }
Function AddTorFile(Path, Dir : String; Run, Quiet : Boolean) : LongInt;
Var B : PBytes; N, T : LongInt; Err : String;
Begin
  AddTorFile := -1;
  B := Nil; N := 0;
  If Not ReadWhole(Path, MaxTorFile, B, N) Then
  Begin
    SetNotice('Impossible de lire ' + Path);
    Exit;
  End;
  T := NewTorSlot;
  If T < 0 Then
  Begin
    MemFree(B);
    SetNotice('Trop de torrents (' + IStr(MaxTor) + ' au plus).');
    Exit;
  End;
  If Not LoadMeta(T, B, N, Err) Then
  Begin
    MemFree(B);
    TorFreeBufs(T);
    Tors[T].Used := False;
    SetNotice(Path + ' : ' + Err);
    Exit;
  End;
  If DupOf(T) >= 0 Then
  Begin
    TorFreeBufs(T);
    Tors[T].Used := False;
    If Not Quiet Then SetNotice('Ce torrent est d'#130'j'#133' dans la liste.');
    Exit;
  End;
  Tors[T].Dir := DirFix(Dir);
  Tors[T].TorFile := Path;
  If AppDir <> '' Then
  Begin
    Tors[T].TorFile := AppDir + Hex8(T) + '.TOR';
    If UpS(Tors[T].TorFile) <> UpS(Path) Then
      If Not WriteWhole(Tors[T].TorFile, B, N) Then Tors[T].TorFile := Path;
  End;
  If AnyFileExists(T) Then Tors[T].NeedCheck := True Else PrepareFiles(T);
  Tors[T].Running := Run;
  LogAdd(Tors[T].Uid, 'Torrent ajout'#130' : ' + Utf8To850(Tors[T].Name, '?') + ' (' + SizeStr(Tors[T].Total) + ', ' +
         IStr(Tors[T].NPieces) + ' pi'#138'ces de ' + SizeStr(Tors[T].PieceLen) + ', ' + IStr(Tors[T].NFiles) + ' fichier(s))');
  StateDirty := True;
  AddTorFile := T;
End;

Function AddMagnet(Var L : TLStr; Dir : String; Run : Boolean) : LongInt;
Var T, K : LongInt; P : String;
Begin
  AddMagnet := -1;
  If Not ParseMagnet(L) Then
  Begin
    SetNotice('Lien magnet invalide (il faut xt=urn:btih:...).');
    Exit;
  End;
  T := FindHash(MgHash);
  If T >= 0 Then
  Begin
    For K := 0 To MgNTr - 1 Do TrkAdd(T, MgTr[K], MaxTier(T) + 1);
    SetNotice('Ce torrent est d'#130'j'#133' dans la liste.');
    Exit;
  End;
  { metadonnees deja obtenues lors d'une session precedente ? }
  If AppDir <> '' Then
  Begin
    P := AppDir + UpS(Copy(HashHex(MgHash), 1, 8)) + '.TOR';
    If FExists(P) Then
    Begin
      T := AddTorFile(P, Dir, Run, True);
      If (T >= 0) And SameHash(Tors[T].Hash, MgHash) Then
      Begin
        For K := 0 To MgNTr - 1 Do TrkAdd(T, MgTr[K], MaxTier(T) + 1);
        For K := 0 To MgNPe - 1 Do KnownAdd(T, MgPIp[K], MgPPort[K]);
        AddMagnet := T;
        Exit;
      End;
      If T >= 0 Then
      Begin
        TorFreeBufs(T);
        Tors[T].Used := False;
      End;
    End;
  End;
  T := NewTorSlot;
  If T < 0 Then
  Begin
    SetNotice('Trop de torrents (' + IStr(MaxTor) + ' au plus).');
    Exit;
  End;
  Tors[T].Hash := MgHash;
  Tors[T].Name := MgName;
  If Tors[T].Name = '' Then Tors[T].Name := HashHex(MgHash);
  Tors[T].Dir := DirFix(Dir);
  For K := 0 To MgNTr - 1 Do TrkAdd(T, MgTr[K], K);
  For K := 0 To MgNPe - 1 Do KnownAdd(T, MgPIp[K], MgPPort[K]);
  Tors[T].Running := Run;
  LogAdd(Tors[T].Uid, 'Lien magnet ajout'#130' : ' + Utf8To850(Tors[T].Name, '?') + ' (' + IStr(MgNTr) + ' tracker(s), ' +
         IStr(MgNPe) + ' pair(s))');
  If (MgNTr = 0) And (MgNPe = 0) Then
    LogAdd(Tors[T].Uid, 'Attention : pas de tracker dans le lien (pas de DHT) : aucun pair ne sera trouv'#130);
  StateDirty := True;
  AddMagnet := T;
End;

{ suppression definitive (plus aucun travail sur le torrent) }
Procedure TorFinalize(T : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxJob - 1 Do
    If (Jobs[K].State In [1, 2]) And (Jobs[K].Kind = jkCheck) And (Jobs[K].TUid = Tors[T].Uid) Then Exit;
  CacheDrop(NetCache, Tors[T].Uid);
  If Tors[T].DelFiles Then
  Begin
    DeleteFiles(T);
    LogAdd(0, 'Fichiers supprim'#130's : ' + Utf8To850(Tors[T].Name, '?'));
  End;
  If (AppDir <> '') And (Tors[T].TorFile <> '') And (UpS(Copy(Tors[T].TorFile, 1, Length(AppDir))) = UpS(AppDir)) Then
    Dummy := Ord(FDelete(Tors[T].TorFile));
  TorFreeBufs(T);
  Tors[T].Used := False;
  StateDirty := True;
End;

{ ---- etat (TORRENT.INI) ---- }

Const
  MaxIni = 48;

Var
  IniK : Array[0..MaxIni - 1] Of String[24];
  IniV : Array[0..MaxIni - 1] Of String;
  NIni : LongInt;
  SaveT : LongInt;

Function IniGet(K, Df : String) : String;
Var I : LongInt;
Begin
  IniGet := Df;
  For I := 0 To NIni - 1 Do If IniK[I] = K Then IniGet := IniV[I];
End;

Procedure IniSet(K, V : String);
Var I : LongInt;
Begin
  For I := 0 To NIni - 1 Do
    If IniK[I] = K Then
    Begin
      IniV[I] := V;
      Exit;
    End;
  If NIni < MaxIni Then
  Begin
    IniK[NIni] := K; IniV[NIni] := V;
    Inc(NIni);
  End;
End;

Function Field(S : String; N : LongInt) : String;
Var K : LongInt;
Begin
  While N > 0 Do
  Begin
    K := Pos('|', S);
    If K = 0 Then
    Begin
      Field := '';
      Exit;
    End;
    Delete(S, 1, K);
    Dec(N);
  End;
  K := Pos('|', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  Field := S;
End;

Function BStr(B : Boolean) : String;
Begin
  If B Then BStr := '1' Else BStr := '0';
End;

Procedure SaveState;
Var X : TBld; T, I, R : LongInt;
  Procedure Ln(S : String);
  Begin
    BldS(X, S);
    BldS(X, #13#10);
  End;
Begin
  If ConsoleMode Or (IniName = '') Then Exit;
  BldInit(X, 65536);
  Ln('[Torrent]');
  Ln('Dir=' + CfDir);
  Ln('Port=' + IStr(CfPort));
  Ln('Peers=' + IStr(CfPeers));
  Ln('DlLim=' + IStr(CfDlLim));
  Ln('UlLim=' + IStr(CfUlLim));
  Ln('Ratio=' + IStr(CfRatio));
  For I := 0 To NIni - 1 Do
    If Copy(IniK[I], 1, 2) = 'Ui' Then Ln(IniK[I] + '=' + IniV[I]);
  I := 0;
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used And Not Tors[T].Removing Then
    Begin
      If Tors[T].HasMeta Then
        Ln('T' + IStr(I) + '=' + BStr(Tors[T].Running) + '|' + BStr(Tors[T].SeedDone) + '|' + IStr(Tors[T].UpK) + '|' +
           IStr(Tors[T].DownK) + '|' + IStr(Tors[T].Ratio) + '|' + BStr(Tors[T].ForceSeed) + '|' + BStr(Tors[T].WasComplete) +
           '|' + Tors[T].Dir + '|' + Tors[T].TorFile)
      Else
      Begin
        Ln('M' + IStr(I) + '=' + HashHex(Tors[T].Hash) + '|' + BStr(Tors[T].Running) + '|' + Tors[T].Dir + '|' + Tors[T].Name);
        For R := 0 To Tors[T].NTrk - 1 Do Ln('MT' + IStr(I) + '=' + Tors[T].Trk[R].Url);
      End;
      Inc(I);
    End;
  If Not X.Bad Then Dummy := Ord(WriteWhole(IniName, X.P, X.Len));
  MemFree(X.P);
  StateDirty := False;
End;

{ lecture au demarrage (avant le fil du reseau) }
Procedure LoadState;
Var B : PBytes; N, P, E, T, I, K : LongInt; S, Key, V : String; H : THash; L : TLStr;
Begin
  B := Nil; N := 0;
  If (IniName = '') Or Not ReadWhole(IniName, 1048576, B, N) Then Exit;
  P := 0;
  T := -1;
  While P < N Do
  Begin
    E := P;
    While (E < N) And (B^[E] <> 13) And (B^[E] <> 10) Do Inc(E);
    S := '';
    For I := P To MinI(E, P + 255) - 1 Do S := S + Chr(B^[I]);
    P := E + 1;
    K := Pos('=', S);
    If K = 0 Then Continue;
    Key := Copy(S, 1, K - 1);
    V := Copy(S, K + 1, 255);
    If Key = 'Dir' Then CfDir := V
    Else If Key = 'Port' Then CfPort := SInt(V, CfPort)
    Else If Key = 'Peers' Then CfPeers := SInt(V, CfPeers)
    Else If Key = 'DlLim' Then CfDlLim := SInt(V, 0)
    Else If Key = 'UlLim' Then CfUlLim := SInt(V, 0)
    Else If Key = 'Ratio' Then CfRatio := SInt(V, CfRatio)
    Else If Copy(Key, 1, 2) = 'Ui' Then IniSet(Key, V)
    Else If (Key[1] = 'T') And (Length(Key) > 1) And (Key[2] In ['0'..'9']) Then
    Begin
      T := AddTorFile(Field(V, 8), Field(V, 7), Field(V, 0) = '1', True);
      If T >= 0 Then
      Begin
        Tors[T].SeedDone := Field(V, 1) = '1';
        Tors[T].UpK := SInt(Field(V, 2), 0);
        Tors[T].DownK := SInt(Field(V, 3), 0);
        Tors[T].Ratio := SInt(Field(V, 4), 0);
        Tors[T].ForceSeed := Field(V, 5) = '1';
        Tors[T].WasComplete := Field(V, 6) = '1';
      End;
    End
    Else If (Key[1] = 'M') And (Length(Key) > 1) And (Key[2] In ['0'..'9']) Then
    Begin
      T := -1;
      If ParseBtih(Field(V, 0), H) Then
      Begin
        LStrSet(L, 'magnet:?xt=urn:btih:' + Field(V, 0));
        T := AddMagnet(L, Field(V, 2), Field(V, 1) = '1');
        If (T >= 0) And Not Tors[T].HasMeta Then Tors[T].Name := Field(V, 3);
      End;
    End
    Else If (Copy(Key, 1, 2) = 'MT') And (T >= 0) Then TrkAdd(T, V, MaxTier(T) + 1);
  End;
  MemFree(B);
  Notice := '';
  StateDirty := False;
End;

{ ---- commandes de l'interface ---- }

Procedure CmdPut(Kind, TUid, Arg : LongInt; S, S2 : String);
Begin
  LockG;
  If NCmd < MaxCmd Then
  Begin
    Cmds[NCmd].Kind := Kind; Cmds[NCmd].TUid := TUid; Cmds[NCmd].Arg := Arg;
    Cmds[NCmd].S := S; Cmds[NCmd].S2 := S2;
    Cmds[NCmd].L.L := 0;
    Inc(NCmd);
  End;
  UnlockG;
End;

Procedure CmdMagnet(Var L : TLStr; Dir : String);
Begin
  LockG;
  If NCmd < MaxCmd Then
  Begin
    Cmds[NCmd].Kind := ckAddMagnet; Cmds[NCmd].TUid := 0; Cmds[NCmd].Arg := 1;
    Cmds[NCmd].S := ''; Cmds[NCmd].S2 := Dir;
    Cmds[NCmd].L := L;
    Inc(NCmd);
  End;
  UnlockG;
End;

Procedure ListenOpen;
Begin
  ListenSock := TcpListen(CfPort);
  If ListenSock >= 0 Then
  Begin
    ListenPort := CfPort;
    ListenErr := '';
    LogAdd(0, 'En '#130'coute sur le port ' + IStr(CfPort));
  End
  Else
  Begin
    ListenPort := 0;
    ListenErr := 'port ' + IStr(CfPort) + ' indisponible';
    LogAdd(0, 'Impossible d'''#130'couter sur le port ' + IStr(CfPort) + ' (envoi aux pairs entrants impossible)');
  End;
End;

Procedure CreateDone(J : LongInt);
Var T : LongInt;
Begin
  Cr.Ok := Jobs[J].Ok;
  Cr.Msg := Jobs[J].Err;
  Cr.Busy := False;
  Cr.Done := True;
  If Cr.Ok Then
  Begin
    LogAdd(0, 'Torrent cr'#130#130' : ' + Cr.OutF + ' (' + Cr.Msg + ')');
    If Cr.Seed Then
    Begin
      T := AddTorFile(Cr.OutF, Jobs[J].Url, True, False);
      If T >= 0 Then Cr.Msg := Cr.Msg + ' ; partag'#130' depuis ' + Jobs[J].Url;
    End;
  End
  Else LogAdd(0, 'Cr'#130'ation impossible : ' + Cr.Msg);
End;

Procedure ProcessCmds;
Var C, T, J : LongInt;
Begin
  For C := 0 To NCmd - 1 Do
  Begin
    T := -1;
    If Cmds[C].TUid <> 0 Then
    Begin
      T := FindTor(Cmds[C].TUid);
      If (T < 0) Or Tors[T].Removing Then Continue;
    End;
    Case Cmds[C].Kind Of
      ckAddFile : Dummy := AddTorFile(Cmds[C].S, Cmds[C].S2, Cmds[C].Arg <> 0, False);
      ckAddMagnet : Dummy := AddMagnet(Cmds[C].L, Cmds[C].S2, Cmds[C].Arg <> 0);
      ckStart :
        If (T >= 0) And Not Tors[T].Running Then
        Begin
          If Tors[T].SeedDone Then
          Begin
            Tors[T].SeedDone := False;
            Tors[T].ForceSeed := True;
          End;
          Tors[T].Err := '';
          Tors[T].Running := True;
          LogAdd(Tors[T].Uid, 'D'#130'marr'#130);
          StateDirty := True;
        End;
      ckPause :
        If (T >= 0) And Tors[T].Running Then
        Begin
          Tors[T].Running := False;
          TorStop(T, 'torrent suspendu');
          LogAdd(Tors[T].Uid, 'Suspendu');
          StateDirty := True;
        End;
      ckVerify :
        If (T >= 0) And Tors[T].HasMeta And Not Tors[T].Checking Then
        Begin
          TorStop(T, 'v'#130'rification des donn'#130'es');
          Tors[T].NeedCheck := True;
          Tors[T].Err := '';
        End;
      ckRemove :
        If T >= 0 Then
        Begin
          TorStop(T, 'torrent supprim'#130);
          Tors[T].Running := False;
          Tors[T].Removing := True;
          Tors[T].DelFiles := Cmds[C].Arg <> 0;
          LogAdd(0, 'Supprim'#130' de la liste : ' + Utf8To850(Tors[T].Name, '?'));
        End;
      ckPrefs :
        Begin
          If Cmds[C].Arg <> ListenPort Then
          Begin
            If ListenSock >= 0 Then CloseLater(ListenSock);
            ListenSock := -1;
            CfPort := Cmds[C].Arg;
            ListenOpen;
          End;
          StateDirty := True;
        End;
      ckCreate :
        If Not Cr.Busy Then
        Begin
          J := JobNew(jkCreate);
          If J >= 0 Then
          Begin
            Cr.Busy := True; Cr.Done := False; Cr.Ok := False; Cr.Prog := 0; Cr.Msg := '';
            Jobs[J].State := 1;
          End;
        End;
      ckQuit : NetQuit := True;
      ckAddTrk : If T >= 0 Then TrkAdd(T, Cmds[C].S, MaxTier(T) + 1);
      ckSetRatio :
        If T >= 0 Then
        Begin
          Tors[T].Ratio := Cmds[C].Arg;
          StateDirty := True;
        End;
    End;
  End;
  NCmd := 0;
End;

Procedure HarvestJobs;
Var J, K : LongInt;
Begin
  For J := 0 To MaxJob - 1 Do
    If Jobs[J].State = 3 Then
    Begin
      Case Jobs[J].Kind Of
        jkConnect :
          Begin
            K := Jobs[J].Aux;
            If (K >= 0) And (Peers[K].St = psConn) And (Peers[K].Job = J) Then
            Begin
              Peers[K].Job := -1;
              If Jobs[J].Ok Then PeerStart(K, Jobs[J].Sock)
              Else PeerFail(K, 'connexion impossible');
            End
            Else If Jobs[J].Ok Then CloseLater(Jobs[J].Sock);
          End;
        jkAnnounce : AnnDone(J);
        jkCheck : CheckDone(J);
        jkCreate : CreateDone(J);
      End;
      Jobs[J].State := 0;
    End;
End;

{ ---- minuteries ---- }

Var
  LastSec, LastTorT : LongInt;

Procedure Tick1s;
Var K, T, R, Dt, NumT : LongInt;
Begin
  Dt := NowT - LastSec;
  If Dt <= 0 Then Dt := 1000;
  LastSec := NowT;
  TotDl := 0; TotUl := 0;
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used Then
    Begin
      Tors[T].DlRate := (Tors[T].DlRate + Tors[T].DlAcc * 1000 Div Dt) Div 2;
      Tors[T].UlRate := (Tors[T].UlRate + Tors[T].UlAcc * 1000 Div Dt) Div 2;
      If Tors[T].DlRate < 64 Then Tors[T].DlRate := 0;
      If Tors[T].UlRate < 64 Then Tors[T].UlRate := 0;
      Tors[T].DlAcc := 0; Tors[T].UlAcc := 0;
      TotDl := TotDl + Tors[T].DlRate;
      TotUl := TotUl + Tors[T].UlRate;
      If (Tors[T].DlRate > 0) Or (Tors[T].UlRate > 0) Then Tors[T].LastActive := NowT;
    End;
  For K := 0 To MaxPeer - 1 Do
    If Peers[K].St <> psFree Then
    Begin
      Peers[K].DlRate := (Peers[K].DlRate + Peers[K].DlAcc * 1000 Div Dt) Div 2;
      Peers[K].UlRate := (Peers[K].UlRate + Peers[K].UlAcc * 1000 Div Dt) Div 2;
      Peers[K].DlAcc := 0; Peers[K].UlAcc := 0;
      T := Peers[K].Tor;
      Case Peers[K].St Of
        psHs :
          If NowT - Peers[K].TConn > 20000 Then PeerFail(K, 'pas de poign'#130'e de main');
        psAct :
          Begin
            If NowT - Peers[K].TRecv > 180000 Then PeerFail(K, 'inactif')
            Else If (NowT - Peers[K].TSend > 100000) And (Peers[K].OutLen = 0) Then Out32(K, 0);
            If (Peers[K].NReq > 0) And (NowT - Peers[K].RqT[0] > 60000) Then
            Begin
              Peers[K].Snub := True;
              ReqReleaseAll(K);
            End;
            { deux sources completes, ou plus rien a echanger depuis longtemps }
            If (T >= 0) And Tors[T].HasMeta And Tors[T].Complete And (Peers[K].HaveN >= Tors[T].NPieces) Then
              PeerFail(K, 'deux sources compl'#138'tes');
          End;
      End;
    End;
  { ratio de partage atteint }
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used And Tors[T].Running And Tors[T].Complete And Not Tors[T].ForceSeed And Not Tors[T].Checking Then
    Begin
      R := RatioLim(T);
      If (R > 0) And (RatioOf(T) >= R) Then
      Begin
        Tors[T].SeedDone := True;
        Tors[T].Running := False;
        TorStop(T, 'ratio de partage atteint');
        LogAdd(Tors[T].Uid, 'Ratio de partage atteint (' + RatioStr(RatioOf(T)) + ') : partage termin'#130);
        StateDirty := True;
      End;
    End;
  NumT := 0;
  If StateDirty And (NowT - SaveT > 30000) Then
  Begin
    SaveT := NowT;
    SaveState;
  End;
End;

Procedure TorTicks;
Var T : LongInt;
Begin
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used Then
    Begin
      If Tors[T].Removing Then
      Begin
        TorFinalize(T);
        Continue;
      End;
      If Tors[T].NeedCheck And Not Tors[T].Checking And Tors[T].HasMeta And (JobsOf(jkCheck) = 0) Then CheckStart(T);
      If Not Tors[T].Running Or Tors[T].Checking Or Tors[T].NeedCheck Or (Tors[T].Err <> '') Then Continue;
      AnnTick(T);
      ConnTick(T);
      If Not Tors[T].HasMeta Then
      Begin
        MetaTimeouts(T);
        MetaAsk(T);
      End;
      If NowT - Tors[T].ChokeT >= 10000 Then
      Begin
        Tors[T].ChokeT := NowT;
        If Tors[T].HasMeta Then ChokeRound(T);
      End;
    End;
End;

{ ==================================================================== }
{ Fil du reseau                                                         }
{ ==================================================================== }

Procedure NetMain;
Var K, N, R, I, LastTok, Dt, Ms, T0 : LongInt; Pend : Boolean;
Begin
  LockG;
  NowT := MsNow;
  LastSec := NowT; LastTorT := 0; LastTok := NowT; SaveT := NowT;
  For K := 0 To MaxPeer - 1 Do PeerInit(K);
  ListenSock := -1;
  ListenOpen;
  NetUp := True;
  UnlockG;
  While True Do
  Begin
    LockG;
    NowT := MsNow;
    If NetQuit Then Break;
    { jetons des limites de debit }
    Dt := NowT - LastTok;
    If Dt > 0 Then
    Begin
      LastTok := NowT;
      If Dt > 1000 Then Dt := 1000;
      If CfDlLim > 0 Then DlTok := MinI(DlTok + (CfDlLim * Dt Div 1000) * 1024, CfDlLim * 1024) Else DlTok := $3FFFFFFF;
      If CfUlLim > 0 Then UlTok := MinI(UlTok + (CfUlLim * Dt Div 1000) * 1024, CfUlLim * 1024) Else UlTok := $3FFFFFFF;
    End;
    ProcessCmds;
    HarvestJobs;
    If NowT - LastSec >= 1000 Then Tick1s;
    If NowT - LastTorT >= 250 Then
    Begin
      LastTorT := NowT;
      TorTicks;
    End;
    { travail des pairs }
    Pend := False;
    For K := 0 To MaxPeer - 1 Do
    Begin
      If Peers[K].St = psAct Then
      Begin
        FillRequests(K);
        ServeUploads(K);
      End;
      If (Peers[K].St In [psHs, psAct]) And Not Peers[K].Drop Then
      Begin
        PeerFlush(K);
        If Peers[K].OutLen > Peers[K].OutPos Then Pend := True;
        If (Peers[K].NPq > 0) And Not Peers[K].AmChoke Then Pend := True;
      End;
      If Peers[K].Drop Then PeerDrop(K);
    End;
    { attente }
    N := 0;
    If ListenSock >= 0 Then
    Begin
      SelS[N] := ListenSock; SelK[N] := -1;
      Inc(N);
    End;
    For K := 0 To MaxPeer - 1 Do
      If (Peers[K].St In [psHs, psAct]) And (Peers[K].Sock >= 0) Then
        If (Peers[K].St = psHs) Or (CfDlLim = 0) Or (DlTok > 0) Then
        Begin
          SelS[N] := Peers[K].Sock; SelK[N] := K;
          Inc(N);
        End;
    UnlockG;
    Ms := 50;
    If Pend Then Ms := 10;
    If (CfDlLim > 0) And (DlTok <= 0) Then Ms := 20;
    R := WaitRead(N, Ms);
    LockG;
    NowT := MsNow;
    If R > 0 Then
      For I := 0 To N - 1 Do
        If SelR[I] Then
        Begin
          K := SelK[I];
          If K < 0 Then
          Begin
            If SelS[I] = ListenSock Then AcceptAll;
          End
          Else If (Peers[K].Sock = SelS[I]) And (Peers[K].St In [psHs, psAct]) And Not Peers[K].Drop Then
          Begin
            PeerRead(K);
            If Not Peers[K].Drop Then PeerFlush(K);
          End;
        End;
    For K := 0 To MaxPeer - 1 Do If Peers[K].Drop Then PeerDrop(K);
    UnlockG;
  End;
  { arret : annonces stopped, fermeture des connexions }
  For K := 0 To MaxTor - 1 Do
    If Tors[K].Used And Tors[K].Running Then TorStop(K, 'fin du programme');
  For K := 0 To MaxPeer - 1 Do
    If Peers[K].St <> psFree Then
    Begin
      Peers[K].NoPen := True;
      PeerDrop(K);
    End;
  If ListenSock >= 0 Then CloseLater(ListenSock);
  ListenSock := -1;
  SaveState;
  CacheDrop(NetCache, -1);
  UnlockG;
  { laisser partir les annonces stopped (3 s au plus) }
  T0 := MsNow;
  Repeat
    LockG;
    N := JobsOf(jkAnnounce) + JobsOf(jkClose);
    UnlockG;
    If N = 0 Then Break;
    Snooze(50);
  Until MsNow - T0 > 3000;
  HelpQuit := True;
  T0 := MsNow;
  Repeat
    LockG;
    N := HelpAlive;
    UnlockG;
    If N <= 0 Then Break;
    Snooze(50);
  Until MsNow - T0 > 6000;
  NetDone := True;
End;

{ ---- fils d'execution ---- }

{$IFDEF OS2PC}
Function NetThread(P : LongInt) : LongInt;
Begin
  NetThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  NetMain;
End;

Function HelpThread(P : LongInt) : LongInt;
Begin
  HelpThread := 0;
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  HelperMain(P);
End;

Function StartThreads : Boolean;
Var K, Tid : LongInt;
Begin
  StartThreads := False;
  HelpAlive := 0;
  For K := 0 To NHelp - 1 Do
  Begin
    Tid := 0;
    If DosCreateThread(LongInt(@Tid), LongInt(@HelpThread), K, 0, 262144) = 0 Then Inc(HelpAlive);
  End;
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@NetThread), 0, 0, 262144) <> 0 Then Exit;
  StartThreads := HelpAlive > 0;
End;
{$ELSE}
Function NetThread(P : Pointer) : PtrInt;
Begin
  NetThread := 0;
  NetMain;
End;

Function HelpThread(P : Pointer) : PtrInt;
Begin
  HelpThread := 0;
  HelperMain(PtrInt(P));
End;

Function StartThreads : Boolean;
Var K : LongInt;
Begin
  HelpAlive := 0;
  For K := 0 To NHelp - 1 Do
    If BeginThread(@HelpThread, Pointer(PtrInt(K))) <> 0 Then Inc(HelpAlive);
  StartThreads := (BeginThread(@NetThread, Nil) <> 0) And (HelpAlive > 0);
End;
{$ENDIF}

{ ---- initialisation du moteur ---- }

Function EngineInit : Boolean;
Var K : LongInt; S : String;
Begin
  EngineInit := False;
  RndSeed := MsNow Xor UnixNow;
  S := PeerTag;
  For K := 0 To 7 Do MyId[K] := Ord(S[K + 1]);
  For K := 8 To 19 Do MyId[K] := Ord('0') + Rnd(10);
  For K := 0 To MaxPeer - 1 Do
  Begin
    PInB[K] := MemAlloc(InCap);
    POutB[K] := MemAlloc(OutCap);
    PBf[K] := MemAlloc(BfCap);
    If (PInB[K] = Nil) Or (POutB[K] = Nil) Or (PBf[K] = Nil) Then Exit;
    PeerInit(K);
  End;
  PieceBuf := MemAlloc(65536);
  If PieceBuf = Nil Then Exit;
  CacheInit(NetCache);
  For K := 0 To MaxJob - 1 Do Jobs[K].State := 0;
  For K := 0 To MaxPart - 1 Do Parts[K].Used := False;
  NCmd := 0;
  ListenSock := -1;
  EngineInit := True;
End;

{ ==================================================================== }
{ Essais internes (/TEST, /SELFTEST)                                     }
{ ==================================================================== }

Procedure Say(S : String);
Begin
  {$IFDEF OS2PC}
  OutLine(S);
  {$ELSE}
  WriteLn(C850U(S));
  {$ENDIF}
End;

Function SelfTest : Boolean;
Var H : THash; S : String; A : Array[0..255] Of Byte; K, E, V, Fails : LongInt; P : PBytes; Ctx : TSha1;
  Procedure Chk(Name : String; Ok : Boolean);
  Begin
    If Ok Then Say('  OK    ' + Name)
    Else
    Begin
      Say('  ECHEC ' + Name);
      Inc(Fails);
    End;
  End;
  Procedure SetA(T : String);
  Var I : LongInt;
  Begin
    For I := 1 To Length(T) Do A[I - 1] := Ord(T[I]);
  End;
Begin
  Fails := 0;
  P := PBytes(@A);
  Say('Essais internes du Client Torrent :');
  SetA('abc');
  Sha1Mem(P, 0, 3, H);
  Chk('SHA-1 "abc"', HashHex(H) = 'a9993e364706816aba3e25717850c26c9cd0d89d');
  Sha1Mem(P, 0, 0, H);
  Chk('SHA-1 ""', HashHex(H) = 'da39a3ee5e6b4b0d3255bfef95601890afd80709');
  S := 'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq';
  SetA(S);
  Sha1Mem(P, 0, Length(S), H);
  Chk('SHA-1 448 bits', HashHex(H) = '84983e441c3bd26ebaae4aa1f95129e5e54670f1');
  For K := 0 To 255 Do A[K] := Ord('a');
  Sha1Init(Ctx);
  For K := 1 To 1000000 Div 250 Do Sha1Upd(Ctx, P, 0, 250);
  Sha1Final(Ctx, H);
  Chk('SHA-1 un million de "a"', HashHex(H) = '34aa973cd4c4daa4f61eeb2bdbad27316534016f');
  S := 'd3:bari42e3:fool1:a2:bcee';
  SetA(S);
  E := BeEnd(P, 0, Length(S), 0);
  Chk('bencode : fin du dictionnaire', E = Length(S));
  V := BeIntV(P, BeFind(P, 0, Length(S), 'bar'), Length(S), -1);
  Chk('bencode : entier', V = 42);
  K := BeFind(P, 0, Length(S), 'foo');
  Chk('bencode : liste', (K >= 0) And (A[K] = Ord('l')) And (BeStrS(P, K + 1, Length(S)) = 'a'));
  Chk('magnet : hexad'#130'cimal', ParseBtih('A9993E364706816ABA3E25717850C26C9CD0D89D', H) And
      (HashHex(H) = 'a9993e364706816aba3e25717850c26c9cd0d89d'));
  Chk('magnet : base32', ParseBtih('VGMT4NSHA2AWVOR6EVYXQUGCNSONBWE5', H) And
      (HashHex(H) = 'a9993e364706816aba3e25717850c26c9cd0d89d'));
  Chk('URL : d'#130'codage', UrlDec('a%20b+c%2Fd') = 'a b c/d');
  SelfTest := Fails = 0;
  If Fails = 0 Then Say('Essais internes : tous r'#130'ussis') Else Say('Essais internes : ' + IStr(Fails) + ' '#130'chec(s)');
End;
{ ==================================================================== }
{ Interface de Presentation Manager (OS2-Zero)                          }
{ ==================================================================== }

{$IFDEF OS2PC}

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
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
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Sh : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function DosQueryCurrentDisk(PDisk, PMap : LongInt) : LongInt; External 'DOSCALLS';

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_CHAR = $007A;
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40;
  SBS_VERT = 1;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  PVK_TAB = $06; PVK_BACKTAB = $07; PVK_NEWLINE = $08; PVK_ESC = $0F; PVK_SPACE = $10;
  PVK_PAGEUP = $11; PVK_PAGEDOWN = $12; PVK_END = $13; PVK_HOME = $14;
  PVK_LEFT = $15; PVK_UP = $16; PVK_RIGHT = $17; PVK_DOWN = $18;
  PVK_INSERT = $1A; PVK_DELETE = $1B; PVK_ENTER = $1E;
  PVK_F1 = $20; PVK_F3 = $22; PVK_F5 = $24; PVK_F6 = $25;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrMaroon = $800000; ClrRed = $FF0000;
  ClrBlue = $0000FF; ClrGreen = $008000; ClrTeal = $008080; ClrOlive = $808000;
  ClrGray = $808080; ClrYellow = $FFFF00; ClrLime = $00C000;
  { commandes }
  CM_OPEN = 100; CM_MAGNET = 101; CM_CREATE = 102; CM_EXIT = 103;
  CM_START = 120; CM_PAUSE = 121; CM_VERIFY = 122; CM_REMOVE = 123; CM_REMOVEDEL = 124;
  CM_PROPS = 125; CM_STARTALL = 126; CM_PAUSEALL = 127; CM_COPYMAG = 128;
  CM_DETAILS = 140; CM_TOOLBAR = 141; CM_FALL = 142; CM_FDOWN = 143; CM_FDONE = 144; CM_FACTIVE = 145;
  CM_PREFS = 160;
  CM_HELP = 180; CM_HELPKEYS = 181; CM_HELPPROTO = 182; CM_ABOUT = 183;
  SM_FILE = 900; SM_TOR = 901; SM_VIEW = 902; SM_OPT = 903; SM_HELP = 904;
  ID_LSB = 10; ID_DSB = 11;
  SbW = 16; ChW = 8;
  StH = 20; HdrH = 18; RowH = 18; TabH = 22; LnH = 16;
  NCol = 8;
  NTab = 5;
  TbBtns = 12;
  TbCmd : Array[0..TbBtns - 1] Of LongInt = (
    CM_OPEN, CM_MAGNET, CM_CREATE, 0, CM_START, CM_PAUSE, CM_REMOVE, 0, CM_PROPS, CM_PREFS, 0, CM_HELP);
  MaxDet = 2100;

Type
  PByt = ^Byte;
  TRow = Record
    Uid, Size, Pm, St, Dl, Ul, Ratio : LongInt;
    Name : String[80];
    StTxt : String[40];
    PeerS, EtaS : String[12];
    Running, Complete, HasMeta : Boolean;
  End;

Var
  Hab, Hmq, Frame, MainWnd, MenuBar, PopH, LSb, DSb : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  TxtBuf : Array[0..2100] Of Byte;
  NameZ2 : Array[0..31] Of Byte;
  SubH : Array[0..4] Of LongInt;
  { disposition }
  PaintH, CW, CH, TbH, LT, LB, DT, DB, LRows, DRows, DCols : LongInt;
  ColX : Array[0..NCol] Of LongInt;
  OptDetails, OptToolbar : Boolean;
  OptFilter : LongInt;                 { 0 tous, 1 en cours, 2 termines, 3 actifs }
  CurTab : LongInt;
  TbDown, TbHot : LongInt;
  { image de l'etat du moteur (copiee a la minuterie) }
  Rows : Array[0..MaxTor - 1] Of TRow;
  RowN, LTop, SelUid, SelRow : LongInt;
  DetL : Array[0..MaxDet - 1] Of String[110];
  DetN, DTop : LongInt;
  DetHead : String;
  SnDl, SnUl, SnPeers, SnPort, SnTorN : LongInt;
  SnPortErr, SnCreate, Hint : String;
  SnCrBusy, SnCrDone : Boolean;
  LastNotice, LastLog : LongInt;
  ModalDepth : LongInt;
  QuitDone, TestQuit : Boolean;
  TestT, TestStartT : LongInt;
  CmdDir : String;                     { /DIR: de la ligne de commande }

{ ---- utilitaires ---- }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PByt(A + K - 1)^ := Ord(S[K]);
  PByt(A + Length(S))^ := 0;
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < 255) And (PByt(A + K)^ <> 0) Do
  Begin
    S := S + Chr(PByt(A + K)^);
    Inc(K);
  End;
  GetZ := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= 32768 Then V := V - 65536;
  S16 := V;
End;

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or (B Shl 16);
End;

Function Ask(Text : String; Fl : LongInt) : LongInt;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(AppName), 0, Fl Or MB_MOVEABLE);
End;

Procedure Info(Text : String);
Begin
  Dummy := Ask(Text, MB_OK Or MB_ICONINFO);
End;

Procedure Warn(Text : String);
Begin
  Dummy := Ask(Text, MB_OK Or MB_ICONWARNING);
End;

Function DirWritable(D : String) : Boolean;
Var H : LongInt;
Begin
  DirWritable := False;
  MkDir1(Copy(D, 1, Length(D) - 1));
  If FCreate(D + 'ESSAI.$$$', H) Then
  Begin
    FClose(H);
    Dummy := Ord(FDelete(D + 'ESSAI.$$$'));
    DirWritable := True;
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure Bar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - Y2;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2 - 1; P[1] := PaintH - Y1 - 1;
  Dummy := GpiBox(Hps, 3, LongInt(@P[0]), 0, 0);
End;

Procedure Line(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2; P[1] := PaintH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P[0]));
End;

Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then
  Begin
    A := ClrHi; B := ClrShadow;
  End
  Else
  Begin
    A := ClrShadow; B := ClrHi;
  End;
  Line(Hps, X1, Y1, X2 - 1, Y1, A);
  Line(Hps, X1, Y1, X1, Y2 - 1, A);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

Procedure Txt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

Procedure TxtB(Hps, X, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(Hps, X, Y, S, C);
  Txt(Hps, X + 1, Y, S, C);
End;

Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div ChW;
  If N < 1 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 2) + '..' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

Procedure Disc(Hps, X, Y, R, C : LongInt);
Var D, W : LongInt;
Begin
  For D := -R To R Do
  Begin
    W := R;
    While (W > 0) And (W * W + D * D > R * R + R) Do Dec(W);
    Line(Hps, X - W, Y + D, X + W, Y + D, C);
  End;
End;

{ ---- icones de la barre d'outils (20 x 20) ---- }

{ fleche vers le bas (telechargement) }
Procedure ArrowDown(Hps, X, Y, C : LongInt);
Var K : LongInt;
Begin
  Bar(Hps, X + 7, Y + 2, X + 13, Y + 10, C);
  For K := 0 To 6 Do Line(Hps, X + 3 + K, Y + 10 + K, X + 17 - K, Y + 10 + K, C);
End;

Procedure Icon(Hps, Cmd, X, Y : LongInt; En : Boolean);
Var C1, C2, C3, C4, K : LongInt;
Begin
  If En Then
  Begin
    C1 := ClrNavy; C2 := ClrGreen; C3 := $C00000; C4 := $806000;
  End
  Else
  Begin
    C1 := ClrShadow; C2 := ClrShadow; C3 := ClrShadow; C4 := ClrShadow;
  End;
  Case Cmd Of
    CM_OPEN :
      Begin
        { dossier ouvert et fleche }
        Bar(Hps, X + 1, Y + 6, X + 7, Y + 8, C4);
        Bar(Hps, X + 1, Y + 8, X + 16, Y + 18, C4);
        If En Then Bar(Hps, X + 2, Y + 9, X + 15, Y + 17, $F0C040);
        For K := 0 To 5 Do Line(Hps, X + 5 + K, Y + 12 + K, X + 19, Y + 12 + K, C4);
        If En Then For K := 0 To 4 Do Line(Hps, X + 7 + K, Y + 13 + K, X + 18, Y + 13 + K, $F8E080);
        Line(Hps, X + 13, Y + 1, X + 18, Y + 1, C2);
        Line(Hps, X + 18, Y + 1, X + 18, Y + 5, C2);
        Line(Hps, X + 16, Y + 3, X + 18, Y + 1, C2);
      End;
    CM_MAGNET :
      Begin
        { aimant en fer a cheval }
        Bar(Hps, X + 3, Y + 2, X + 8, Y + 14, C3);
        Bar(Hps, X + 12, Y + 2, X + 17, Y + 14, C3);
        Bar(Hps, X + 3, Y + 12, X + 17, Y + 18, C3);
        If En Then Bar(Hps, X + 8, Y + 12, X + 12, Y + 14, ClrFace);
        Bar(Hps, X + 3, Y + 2, X + 8, Y + 5, ClrShadow);
        Bar(Hps, X + 12, Y + 2, X + 17, Y + 5, ClrShadow);
        If En Then
        Begin
          Bar(Hps, X + 4, Y + 2, X + 7, Y + 4, ClrWhite);
          Bar(Hps, X + 13, Y + 2, X + 16, Y + 4, ClrWhite);
        End;
      End;
    CM_CREATE :
      Begin
        { feuille et etoile }
        Bar(Hps, X + 3, Y + 1, X + 15, Y + 19, ClrShadow);
        Bar(Hps, X + 4, Y + 2, X + 14, Y + 18, ClrWhite);
        For K := 0 To 3 Do Line(Hps, X + 6, Y + 6 + K * 3, X + 12, Y + 6 + K * 3, C1);
        Bar(Hps, X + 15, Y + 9, X + 17, Y + 19, C4);
        Line(Hps, X + 12, Y + 14, X + 19, Y + 14, C4);
      End;
    CM_START :
      Begin
        { triangle vert }
        For K := 0 To 7 Do Line(Hps, X + 5 + K, Y + 3 + K, X + 5 + K, Y + 17 - K, C2);
      End;
    CM_PAUSE :
      Begin
        Bar(Hps, X + 5, Y + 3, X + 9, Y + 17, C1);
        Bar(Hps, X + 11, Y + 3, X + 15, Y + 17, C1);
      End;
    CM_REMOVE :
      Begin
        Disc(Hps, X + 10, Y + 10, 8, C3);
        For K := 0 To 1 Do
        Begin
          Line(Hps, X + 6 + K, Y + 6, X + 13 + K, Y + 14, ClrWhite);
          Line(Hps, X + 6 + K, Y + 14, X + 13 + K, Y + 6, ClrWhite);
        End;
      End;
    CM_PROPS :
      Begin
        { feuille et loupe }
        Bar(Hps, X + 2, Y + 1, X + 14, Y + 19, ClrShadow);
        Bar(Hps, X + 3, Y + 2, X + 13, Y + 18, ClrWhite);
        For K := 0 To 4 Do Line(Hps, X + 5, Y + 5 + K * 3, X + 11, Y + 5 + K * 3, C1);
        Disc(Hps, X + 14, Y + 12, 4, C1);
        If En Then Disc(Hps, X + 14, Y + 12, 2, $80C0FF);
        Line(Hps, X + 16, Y + 15, X + 19, Y + 19, C1);
        Line(Hps, X + 17, Y + 15, X + 19, Y + 18, C1);
      End;
    CM_PREFS :
      Begin
        { engrenage }
        Disc(Hps, X + 10, Y + 10, 7, ClrShadow);
        Bar(Hps, X + 8, Y + 1, X + 13, Y + 19, ClrShadow);
        Bar(Hps, X + 1, Y + 8, X + 19, Y + 13, ClrShadow);
        Disc(Hps, X + 10, Y + 10, 5, C1);
        Disc(Hps, X + 10, Y + 10, 2, ClrFace);
      End;
    CM_HELP :
      Begin
        Bar(Hps, X + 3, Y + 1, X + 17, Y + 19, C1);
        TxtB(Hps, X + 6, Y + 3, '?', ClrYellow);
      End;
  End;
End;

Function TbEnabled(Cmd : LongInt) : Boolean; Forward;

Function TbX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 4;
  For I := 0 To K - 1 Do
    If TbCmd[I] = 0 Then X := X + 8 Else X := X + 26;
  TbX := X;
End;

Function TbAt(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbAt := -1;
  If (TbH = 0) Or (Y < 3) Or (Y >= 27) Then Exit;
  For K := 0 To TbBtns - 1 Do
    If TbCmd[K] <> 0 Then
    Begin
      Bx := TbX(K);
      If (X >= Bx) And (X < Bx + 25) Then TbAt := K;
    End;
End;

Function TbTip(Cmd : LongInt) : String;
Begin
  Case Cmd Of
    CM_OPEN : TbTip := 'Ouvrir un fichier .torrent (Ctrl+O)';
    CM_MAGNET : TbTip := 'Ajouter un lien magnet (Ctrl+U)';
    CM_CREATE : TbTip := 'Cr'#130'er un torrent (Ctrl+N)';
    CM_START : TbTip := 'D'#130'marrer le torrent choisi';
    CM_PAUSE : TbTip := 'Suspendre le torrent choisi';
    CM_REMOVE : TbTip := 'Supprimer le torrent de la liste (Suppr)';
    CM_PROPS : TbTip := 'Propri'#130't'#130's du torrent (Entr'#130'e)';
    CM_PREFS : TbTip := 'Pr'#130'f'#130'rences';
    CM_HELP : TbTip := 'Aide (F1)';
  Else
    TbTip := '';
  End;
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X : LongInt; Dn : Boolean;
Begin
  Bar(Hps, 0, 0, CW, TbH, ClrFace);
  Line(Hps, 0, TbH - 1, CW - 1, TbH - 1, ClrShadow);
  For K := 0 To TbBtns - 1 Do
  Begin
    X := TbX(K);
    If TbCmd[K] = 0 Then
    Begin
      Line(Hps, X + 3, 4, X + 3, TbH - 5, ClrShadow);
      Line(Hps, X + 4, 4, X + 4, TbH - 5, ClrHi);
    End
    Else
    Begin
      Dn := (TbDown = K) And (TbHot = K);
      Bar(Hps, X, 3, X + 25, 27, ClrFace);
      Bevel(Hps, X, 3, X + 25, 27, Not Dn);
      If Dn Then Icon(Hps, TbCmd[K], X + 3, 6, TbEnabled(TbCmd[K]))
      Else Icon(Hps, TbCmd[K], X + 2, 5, TbEnabled(TbCmd[K]));
    End;
  End;
End;

{ ==================================================================== }
{ Image de l'etat du moteur                                             }
{ ==================================================================== }

Const
  ColName : Array[0..NCol - 1] Of String[12] = (
    'Nom', 'Taille', 'Progression', #144'tat', 'Pairs', 'R'#130'ception', 'Envoi', 'Restant');
  ColW : Array[0..NCol - 1] Of LongInt = (0, 64, 80, 112, 56, 76, 56, 64);
  TabName : Array[0..NTab - 1] Of String[12] = ('G'#130'n'#130'ral', 'Fichiers', 'Pairs', 'Trackers', 'Journal');

Function RowVisible(T : LongInt) : Boolean;
Var S : LongInt;
Begin
  S := TorState(T);
  Case OptFilter Of
    1 : RowVisible := Not Tors[T].Complete And (S <> tsDone);
    2 : RowVisible := Tors[T].Complete Or (S = tsDone);
    3 : RowVisible := (Tors[T].DlRate > 0) Or (Tors[T].UlRate > 0) Or (TorPeersAct(T) > 0);
  Else
    RowVisible := True;
  End;
End;

Procedure DetAdd(S : String);
Begin
  If DetN >= MaxDet Then Exit;
  DetL[DetN] := Copy(S, 1, 110);
  Inc(DetN);
End;

Function Cols(S : String; W : LongInt) : String;
Begin
  If Length(S) >= W Then Cols := Copy(S, 1, MaxI(0, W - 1)) + ' ' Else Cols := PadR(S, W);
End;

{ details du torrent T (semaphore pris) }
Procedure BuildDetails(T : LongInt);
Var K, F, I, A, B, P, Got, Len, W, U, Q, St : LongInt; S, Fl : String;
Begin
  DetN := 0; DetHead := '';
  If T < 0 Then
  Begin
    If CurTab = 4 Then
    Begin
      For K := MaxI(0, LogSeq - LogN) To LogSeq - 1 Do
        DetAdd(LogT[K Mod MaxLog] + ' ' + LogS[K Mod MaxLog]);
    End
    Else DetAdd('(aucun torrent choisi)');
    Exit;
  End;
  W := MaxI(20, DCols - 44);
  Case CurTab Of
    0 :
      Begin
        DetAdd('Nom :              ' + Utf8To850(Tors[T].Name, '?'));
        DetAdd('Hash (SHA-1) :     ' + HashHex(Tors[T].Hash));
        S := StateName(TorState(T));
        If Tors[T].Err <> '' Then S := S + ' : ' + Tors[T].Err;
        If Tors[T].Checking Then S := S + ' (' + IStr(Tors[T].CheckPos) + ' / ' + IStr(Tors[T].NPieces) + ' pi'#138'ces)';
        DetAdd(#144'tat :             ' + S);
        DetAdd('Dossier :          ' + Tors[T].Dir);
        If Tors[T].HasMeta Then
        Begin
          DetAdd('Taille :           ' + SizeStr(Tors[T].Total) + ' (' + IStr(Tors[T].NFiles) + ' fichier(s), ' +
                 IStr(Tors[T].NPieces) + ' pi'#138'ces de ' + SizeStr(Tors[T].PieceLen) + ')');
          DetAdd('Pr'#130'sent :          ' + SizeStr(Tors[T].HaveBytes) + ' (' +
                 PmStr(Tors[T].HaveN * 1000 Div MaxI(1, Tors[T].NPieces)) + ', ' + IStr(Tors[T].HaveN) + ' pi'#138'ces)');
        End
        Else
        Begin
          S := 'en attente des pairs';
          If Tors[T].MetaSize > 0 Then
          Begin
            Got := 0;
            For K := 0 To (Tors[T].MetaSize + 16383) Div 16384 - 1 Do If Tors[T].MetaGot[K] = 2 Then Inc(Got);
            S := IStr(Got) + ' / ' + IStr((Tors[T].MetaSize + 16383) Div 16384) + ' morceaux (' + SizeStr(Tors[T].MetaSize) + ')';
          End;
          DetAdd('M'#130'tadonn'#130'es :     ' + S);
        End;
        U := RatioLim(T);
        If Tors[T].ForceSeed Or (U = 0) Then S := 'sans limite' Else S := 'limite ' + RatioStr(U);
        DetAdd('Re'#135'u / envoy'#130' :    ' + SizeK(Tors[T].DownK) + ' / ' + SizeK(Tors[T].UpK) + ', ratio ' +
               RatioStr(RatioOf(T)) + ' (' + S + ')');
        DetAdd('D'#130'bits :           r'#130'ception ' + RateStr(Tors[T].DlRate) + ' Ko/s, envoi ' +
               RateStr(Tors[T].UlRate) + ' Ko/s');
        DetAdd('Pairs :            ' + IStr(TorPeersAct(T)) + ' connect'#130's, ' + IStr(Tors[T].NKnown) + ' connus');
        If Tors[T].Comment <> '' Then DetAdd('Commentaire :      ' + Utf8To850(Tors[T].Comment, '?'));
        S := Utf8To850(Tors[T].CreatedBy, '?');
        If Tors[T].CreDate > 0 Then S := S + ' le ' + DateOf(Tors[T].CreDate);
        If S <> '' Then DetAdd('Cr'#130#130' par :         ' + S);
        If Tors[T].HasMeta Then
        Begin
          If Tors[T].Private Then DetAdd('Priv'#130' :            oui (trackers seulement)')
          Else DetAdd('Priv'#130' :            non');
        End;
        If Tors[T].TorFile <> '' Then DetAdd('Copie .torrent :   ' + Tors[T].TorFile);
      End;
    1 :
      Begin
        DetHead := Cols('Fichier', W) + Cols('Taille', 12) + Cols('Fait', 10);
        If Not Tors[T].HasMeta Then DetAdd('(liste des fichiers inconnue : m'#130'tadonn'#130'es pas encore re'#135'ues)')
        Else
          For F := 0 To Tors[T].NFiles - 1 Do
          Begin
            Len := Tors[T].Files^[F].Len;
            Got := 0;
            If Len > 0 Then
            Begin
              A := Tors[T].Files^[F].Ofs Div Tors[T].PieceLen;
              B := (Tors[T].Files^[F].Ofs + Len - 1) Div Tors[T].PieceLen;
              For P := A To B Do
                If GetBit(Tors[T].Have, P) Then
                  Got := Got + MinI(Tors[T].Files^[F].Ofs + Len, P * Tors[T].PieceLen + PieceSize(T, P)) -
                         MaxI(Tors[T].Files^[F].Ofs, P * Tors[T].PieceLen);
              I := Got Div MaxI(1, Len Div 1000);
              If Got >= Len Then I := 1000;
              If I > 1000 Then I := 1000;
            End
            Else I := 1000;
            DetAdd(Cols(Utf8To850(FileRel(T, F), '?'), W) + Cols(SizeStr(Len), 12) + Cols(PmStr(I), 10));
          End;
      End;
    2 :
      Begin
        DetHead := Cols('Adresse', 22) + Cols('Client', 20) + Cols('Drapeaux', 9) + Cols('R'#130'cep.', 8) +
                   Cols('Envoi', 8) + Cols('A', 7);
        For K := 0 To MaxPeer - 1 Do
          If (Peers[K].St <> psFree) And (Peers[K].Tor = T) Then
          Begin
            S := IpStr(Peers[K].Ip) + ':' + IStr(Peers[K].Port);
            If Peers[K].St = psConn Then
            Begin
              DetAdd(Cols(S, 22) + 'connexion en cours...');
              Continue;
            End;
            If Peers[K].St = psHs Then
            Begin
              DetAdd(Cols(S, 22) + 'poign'#130'e de main...');
              Continue;
            End;
            Fl := '';
            If Peers[K].AmInt And Not Peers[K].HeChoke Then Fl := Fl + 'D'
            Else If Peers[K].AmInt Then Fl := Fl + 'd';
            If Peers[K].HeInt And Not Peers[K].AmChoke Then Fl := Fl + 'U'
            Else If Peers[K].HeInt Then Fl := Fl + 'u';
            If Peers[K].Incoming Then Fl := Fl + 'I';
            If Peers[K].Opt Then Fl := Fl + 'O';
            If Peers[K].Snub Then Fl := Fl + 'S';
            If Peers[K].Ext Then Fl := Fl + 'E';
            If Tors[T].HasMeta Then Q := Peers[K].HaveN * 1000 Div MaxI(1, Tors[T].NPieces) Else Q := 0;
            DetAdd(Cols(S, 22) + Cols(Peers[K].Client, 20) + Cols(Fl, 9) + Cols(RateStr(Peers[K].DlRate), 8) +
                   Cols(RateStr(Peers[K].UlRate), 8) + Cols(PmStr(Q), 7));
          End;
        If DetN = 0 Then DetAdd('(aucun pair connect'#130')');
      End;
    3 :
      Begin
        DetHead := Cols('Adresse', MaxI(20, DCols - 50)) + Cols('Niv.', 5) + Cols(#144'tat', 24) + Cols('Gr/Pa', 10) +
                   Cols('Dans', 8);
        For K := 0 To Tors[T].NTrk - 1 Do
        Begin
          S := '';
          If Tors[T].Trk[K].Seeds >= 0 Then S := IStr(Tors[T].Trk[K].Seeds) + '/' + IStr(Tors[T].Trk[K].Leech);
          If Tors[T].Trk[K].Busy Or Not Tors[T].Running Then Fl := ''
          Else Fl := EtaStr(MaxI(0, (Tors[T].Trk[K].NextT - NowT) Div 1000));
          DetAdd(Cols(Tors[T].Trk[K].Url, MaxI(20, DCols - 50)) + Cols(IStr(Tors[T].Trk[K].Tier + 1), 5) +
                 Cols(Tors[T].Trk[K].Msg, 24) + Cols(S, 10) + Cols(Fl, 8));
        End;
        If Tors[T].NTrk = 0 Then DetAdd('(aucun tracker)');
      End;
    4 :
      Begin
        St := MaxI(0, LogSeq - LogN);
        For K := St To LogSeq - 1 Do
          If (LogU[K Mod MaxLog] = Tors[T].Uid) Or (LogU[K Mod MaxLog] = 0) Then
            DetAdd(LogT[K Mod MaxLog] + ' ' + LogS[K Mod MaxLog]);
      End;
  End;
End;

Procedure Snapshot;
Var T, N, St, Left, Sel, Rate : LongInt; S : String;
Begin
  LockG;
  N := 0; Sel := -1;
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used And Not Tors[T].Removing And RowVisible(T) Then
    Begin
      Rows[N].Uid := Tors[T].Uid;
      Rows[N].Name := Copy(Utf8To850(Tors[T].Name, '?'), 1, 80);
      If Tors[T].HasMeta Then Rows[N].Size := Tors[T].Total Else Rows[N].Size := -1;
      St := TorState(T);
      Rows[N].St := St;
      If St = tsCheck Then Rows[N].Pm := Tors[T].CheckPos * 1000 Div MaxI(1, Tors[T].NPieces)
      Else If Tors[T].HasMeta Then Rows[N].Pm := Tors[T].HaveN * 1000 Div MaxI(1, Tors[T].NPieces)
      Else Rows[N].Pm := 0;
      If (Rows[N].Pm = 1000) And Tors[T].HasMeta And (Tors[T].HaveN < Tors[T].NPieces) Then Rows[N].Pm := 999;
      S := StateName(St);
      If St = tsErr Then S := 'Erreur : ' + Tors[T].Err;
      Rows[N].StTxt := Copy(S, 1, 40);
      Rows[N].PeerS := IStr(TorPeersAct(T)) + '/' + IStr(Tors[T].NKnown);
      Rows[N].Dl := Tors[T].DlRate; Rows[N].Ul := Tors[T].UlRate;
      Rows[N].Ratio := RatioOf(T);
      Rows[N].EtaS := '';
      If Tors[T].HasMeta And Not Tors[T].Complete And (St = tsDown) Then
      Begin
        Left := Tors[T].Total - Tors[T].HaveBytes;
        Rate := Tors[T].DlRate;
        If Rate > 0 Then Rows[N].EtaS := EtaStr(Left Div Rate) Else Rows[N].EtaS := '-';
      End
      Else If Tors[T].Complete Then Rows[N].EtaS := 'ratio ' + RatioStr(RatioOf(T));
      Rows[N].Running := Tors[T].Running;
      Rows[N].Complete := Tors[T].Complete;
      Rows[N].HasMeta := Tors[T].HasMeta;
      If Tors[T].Uid = SelUid Then Sel := N;
      Inc(N);
    End;
  RowN := N;
  If (Sel < 0) And (RowN > 0) Then
  Begin
    If SelRow >= RowN Then SelRow := RowN - 1;
    If SelRow < 0 Then SelRow := 0;
    Sel := SelRow;
    SelUid := Rows[Sel].Uid;
  End;
  If RowN = 0 Then SelUid := 0;
  SelRow := Sel;
  If OptDetails Then
  Begin
    If SelUid <> 0 Then BuildDetails(FindTor(SelUid)) Else BuildDetails(-1);
  End;
  SnDl := TotDl; SnUl := TotUl;
  SnPeers := 0;
  For T := 0 To MaxPeer - 1 Do If Peers[T].St = psAct Then Inc(SnPeers);
  SnPort := ListenPort; SnPortErr := ListenErr;
  SnTorN := 0;
  For T := 0 To MaxTor - 1 Do If Tors[T].Used And Not Tors[T].Removing Then Inc(SnTorN);
  SnCrBusy := Cr.Busy; SnCrDone := Cr.Done;
  If Cr.Busy Then SnCreate := 'Cr'#130'ation du torrent : ' + PmStr(Cr.Prog) Else SnCreate := '';
  UnlockG;
End;

{ ==================================================================== }
{ Disposition et dessin de la fenetre                                   }
{ ==================================================================== }

Procedure SyncScroll;
Var N : LongInt;
Begin
  If LSb <> 0 Then
  Begin
    N := MaxI(0, RowN - LRows);
    If LTop > N Then LTop := N;
    If LTop < 0 Then LTop := 0;
    Dummy := WinSendMsg(LSb, SBM_SETSCROLLBAR, LTop, Mk2(0, N));
    Dummy := WinSendMsg(LSb, SBM_SETTHUMBSIZE, Mk2(LRows, RowN), 0);
  End;
  If (DSb <> 0) And OptDetails Then
  Begin
    N := MaxI(0, DetN - DRows);
    If DTop > N Then DTop := N;
    If DTop < 0 Then DTop := 0;
    Dummy := WinSendMsg(DSb, SBM_SETSCROLLBAR, DTop, Mk2(0, N));
    Dummy := WinSendMsg(DSb, SBM_SETTHUMBSIZE, Mk2(DRows, DetN), 0);
  End;
End;

Procedure Layout;
Var Rc : Array[0..3] Of LongInt; K, W, Dh : LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  If OptToolbar Then TbH := 30 Else TbH := 0;
  LT := TbH;
  If OptDetails Then
  Begin
    Dh := MaxI(110, (CH - TbH - StH) * 42 Div 100);
    LB := CH - StH - Dh;
    If LB < LT + HdrH + RowH * 2 Then LB := LT + HdrH + RowH * 2;
  End
  Else LB := CH - StH;
  LRows := MaxI(1, (LB - LT - HdrH) Div RowH);
  DT := LB + 4 + TabH + HdrH;
  DB := CH - StH - 2;
  DRows := MaxI(1, (DB - DT) Div LnH);
  DCols := MaxI(30, (CW - SbW - 12) Div ChW);
  { colonnes : la colonne Nom prend le reste }
  W := 0;
  For K := 1 To NCol - 1 Do W := W + ColW[K];
  ColX[0] := 2;
  ColX[1] := MaxI(2 + 96, CW - SbW - 2 - W);
  For K := 2 To NCol Do ColX[K] := ColX[K - 1] + ColW[K - 1];
  { barres de defilement (coordonnees de PM : origine en bas) }
  Dummy := WinSetWindowPos(LSb, HWND_TOP, CW - SbW, CH - LB, SbW, LB - LT - HdrH, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  If OptDetails Then
    Dummy := WinSetWindowPos(DSb, HWND_TOP, CW - SbW, CH - DB, SbW, DB - DT, SWP_MOVE Or SWP_SIZE Or SWP_SHOW)
  Else Dummy := WinSetWindowPos(DSb, HWND_TOP, 0, 0, 0, 0, SWP_HIDE);
End;

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If MainWnd = 0 Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

Procedure InvalidateData;
Begin
  InvRect(0, LT + HdrH, CW - SbW, LB);
  If OptDetails Then InvRect(0, LB, CW, CH);
  InvRect(0, CH - StH, CW, CH);
End;

Function StateColor(St : LongInt) : LongInt;
Begin
  Case St Of
    tsDown : StateColor := ClrNavy;
    tsSeed, tsDone : StateColor := ClrGreen;
    tsErr : StateColor := ClrMaroon;
    tsCheck : StateColor := ClrOlive;
    tsMeta, tsSearch : StateColor := ClrTeal;
  Else
    StateColor := ClrGray;
  End;
End;

Procedure PaintRow(Hps, R, Y : LongInt);
Var Fg, Bg, X, W, Pw, C : LongInt; S : String; Sel : Boolean;
Begin
  Sel := R = SelRow;
  If Sel Then
  Begin
    Bg := ClrNavy; Fg := ClrWhite;
  End
  Else
  Begin
    Bg := ClrWhite; Fg := ClrDark;
  End;
  Bar(Hps, 0, Y, CW - SbW, Y + RowH, Bg);
  Txt(Hps, ColX[0] + 4, Y + 1, Fit(Rows[R].Name, ColX[1] - ColX[0] - 8), Fg);
  If Rows[R].Size >= 0 Then S := SizeStr(Rows[R].Size) Else S := '?';
  Txt(Hps, ColX[2] - 4 - Length(S) * ChW, Y + 1, Fit(S, ColW[1] - 6), Fg);
  { barre de progression }
  X := ColX[2] + 3; W := ColW[2] - 6;
  Bar(Hps, X, Y + 2, X + W, Y + RowH - 2, ClrWhite);
  Bevel(Hps, X, Y + 2, X + W, Y + RowH - 2, False);
  Pw := (W - 2) * Rows[R].Pm Div 1000;
  C := StateColor(Rows[R].St);
  If Rows[R].St = tsPause Then C := ClrGray;
  Bar(Hps, X + 1, Y + 3, X + 1 + Pw, Y + RowH - 3, C);
  S := PmStr(Rows[R].Pm);
  If Pw > (W - Length(S) * ChW) Div 2 + 8 Then C := ClrWhite Else C := ClrDark;
  Txt(Hps, X + (W - Length(S) * ChW) Div 2, Y + 1, S, C);
  If Sel Then C := Fg Else C := StateColor(Rows[R].St);
  Txt(Hps, ColX[3] + 4, Y + 1, Fit(Rows[R].StTxt, ColW[3] - 6), C);
  Txt(Hps, ColX[4] + 4, Y + 1, Fit(Rows[R].PeerS, ColW[4] - 6), Fg);
  S := RateStr(Rows[R].Dl);
  Txt(Hps, ColX[6] - 6 - Length(S) * ChW, Y + 1, S, Fg);
  S := RateStr(Rows[R].Ul);
  Txt(Hps, ColX[7] - 6 - Length(S) * ChW, Y + 1, S, Fg);
  Txt(Hps, ColX[7] + 4, Y + 1, Fit(Rows[R].EtaS, ColW[7] - 6), Fg);
End;

Procedure PaintList(Hps : LongInt);
Var K, R, Y : LongInt;
Begin
  { en-tete des colonnes }
  Bar(Hps, 0, LT, CW, LT + HdrH, ClrFace);
  For K := 0 To NCol - 1 Do
  Begin
    Bevel(Hps, ColX[K], LT, MinI(ColX[K + 1], CW), LT + HdrH, True);
    If K = 0 Then Txt(Hps, ColX[K] + 4, LT + 1, ColName[K], ClrDark)
    Else Txt(Hps, ColX[K] + 4, LT + 1, Fit(ColName[K], ColW[K] - 6), ClrDark);
  End;
  Bar(Hps, ColX[NCol], LT, CW, LT + HdrH, ClrFace);
  { rangees }
  Y := LT + HdrH;
  For R := LTop To LTop + LRows Do
  Begin
    If Y >= LB Then Break;
    If R < RowN Then PaintRow(Hps, R, Y)
    Else Bar(Hps, 0, Y, CW - SbW, MinI(Y + RowH, LB), ClrWhite);
    Y := Y + RowH;
  End;
  If Y < LB Then Bar(Hps, 0, Y, CW - SbW, LB, ClrWhite);
  If RowN = 0 Then
  Begin
    Txt(Hps, 16, LT + HdrH + 8, 'Aucun torrent. Fichier -> Ouvrir un torrent (Ctrl+O), ou Ajouter un lien', ClrGray);
    Txt(Hps, 16, LT + HdrH + 26, 'magnet (Ctrl+U), ou Cr'#130'er un torrent pour partager vos fichiers.', ClrGray);
  End;
End;

Function TabX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 6;
  For I := 0 To K - 1 Do X := X + Length(TabName[I]) * ChW + 20;
  TabX := X;
End;

Procedure PaintDetails(Hps : LongInt);
Var K, X, W, Y, Ty, I : LongInt;
Begin
  Bar(Hps, 0, LB, CW, DB + 2, ClrFace);
  Line(Hps, 0, LB, CW - 1, LB, ClrShadow);
  Line(Hps, 0, LB + 1, CW - 1, LB + 1, ClrHi);
  { onglets a la OS/2 }
  Ty := LB + 4;
  For K := 0 To NTab - 1 Do
  Begin
    X := TabX(K); W := Length(TabName[K]) * ChW + 16;
    If K = CurTab Then
    Begin
      Bar(Hps, X - 2, Ty, X + W + 2, Ty + TabH + 1, ClrFace);
      Line(Hps, X - 2, Ty + TabH, X - 2, Ty, ClrHi);
      Line(Hps, X - 2, Ty, X + W + 1, Ty, ClrHi);
      Line(Hps, X + W + 2, Ty + 1, X + W + 2, Ty + TabH, ClrDark);
      Line(Hps, X + W + 1, Ty + 1, X + W + 1, Ty + TabH, ClrShadow);
      TxtB(Hps, X + 8, Ty + 4, TabName[K], ClrDark);
    End
    Else
    Begin
      Line(Hps, X, Ty + TabH, X, Ty + 3, ClrHi);
      Line(Hps, X, Ty + 3, X + W - 1, Ty + 3, ClrHi);
      Line(Hps, X + W, Ty + 4, X + W, Ty + TabH, ClrShadow);
      Txt(Hps, X + 8, Ty + 6, TabName[K], ClrDark);
    End;
  End;
  X := TabX(CurTab);
  Line(Hps, 0, Ty + TabH, X - 3, Ty + TabH, ClrHi);
  Line(Hps, X + Length(TabName[CurTab]) * ChW + 19, Ty + TabH, CW - 1, Ty + TabH, ClrHi);
  { en-tete des colonnes de l'onglet }
  Y := Ty + TabH + 1;
  If DetHead <> '' Then
  Begin
    Bar(Hps, 2, Y, CW - SbW, Y + HdrH - 1, ClrFace);
    Txt(Hps, 6, Y, Copy(DetHead, 1, DCols), ClrNavy);
  End;
  { lignes }
  Bar(Hps, 2, DT, CW - SbW, DB, ClrWhite);
  Bevel(Hps, 1, DT - 1, CW - SbW + 1, DB + 1, False);
  Y := DT + 1;
  For I := DTop To DetN - 1 Do
  Begin
    If Y + LnH > DB Then Break;
    Txt(Hps, 6, Y, Copy(DetL[I], 1, DCols), ClrDark);
    Y := Y + LnH;
  End;
End;

Procedure Panel(Hps, X1, X2 : LongInt; S : String; C : LongInt);
Var Y : LongInt;
Begin
  If X2 <= X1 + 8 Then Exit;
  Y := CH - StH;
  Bevel(Hps, X1, Y + 2, X2, CH - 1, False);
  Txt(Hps, X1 + 4, Y + 3, Fit(S, X2 - X1 - 8), C);
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, X1, X2, X3 : LongInt; S : String;
Begin
  Y := CH - StH;
  Bar(Hps, 0, Y, CW, CH, ClrFace);
  Line(Hps, 0, Y, CW - 1, Y, ClrHi);
  X1 := CW * 46 Div 100; X2 := CW * 74 Div 100; X3 := CW - 2;
  S := Hint;
  If S = '' Then S := SnCreate;
  If S = '' Then S := IStr(SnTorN) + ' torrent(s), ' + IStr(SnPeers) + ' pair(s) connect'#130'(s)';
  Panel(Hps, 2, X1, S, ClrDark);
  Panel(Hps, X1, X2, 'R'#130'c. ' + RateStr(SnDl) + ' / Env. ' + RateStr(SnUl) + ' Ko/s', ClrNavy);
  If SnPort > 0 Then S := 'Port ' + IStr(SnPort) Else S := 'Port : ' + SnPortErr;
  Panel(Hps, X2, X3, S, ClrDark);
End;

Procedure PaintAll(H : LongInt);
Var Hps, Top, Bot : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Top := CH - Rc[3]; Bot := CH - Rc[1];
  If (Top < TbH) And OptToolbar Then PaintToolbar(Hps);
  If (Bot > LT) And (Top < LB) Then PaintList(Hps);
  If OptDetails And (Bot > LB) And (Top < CH - StH) Then PaintDetails(Hps);
  If Bot > CH - StH Then PaintStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnHdr, MnOuter : Array[0..3] Of LongInt;

Procedure PutW(A, V : LongInt);
Begin
  PByt(A)^ := V And 255; PByt(A + 1)^ := (V Shr 8) And 255;
End;

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
End;

Procedure MItemA(Id : LongInt; S : String; Attr : LongInt);
Begin
  If MnLen > 8000 Then Exit;
  If Id = 0 Then PutW(LongInt(@MnTpl) + MnLen, MIS_SEPARATOR) Else PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT);
  PutW(LongInt(@MnTpl) + MnLen + 2, Attr);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MItem(Id : LongInt; S : String);
Begin
  MItemA(Id, S, 0);
End;

Procedure MSep;
Begin
  MItemA(0, '', 0);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT Or MIS_SUBMENU);
  PutW(LongInt(@MnTpl) + MnLen + 2, 0);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnOuter[MnDepth] := MnCnt + 1;
  MnHdr[MnDepth] := MnLen;
  Inc(MnDepth);
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  Dec(MnDepth);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth], MnLen - MnHdr[MnDepth]);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 2, 0);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 4, MnCnt);
  MnCnt := MnOuter[MnDepth];
End;

Function MDone(Owner : LongInt) : LongInt;
Begin
  PutW(LongInt(@MnTpl), MnLen); PutW(LongInt(@MnTpl) + 2, 0); PutW(LongInt(@MnTpl) + 4, MnCnt);
  MDone := WinCreateMenu(Owner, LongInt(@MnTpl));
End;

Procedure BuildMenuBar;
Var K : LongInt; It : Array[0..3] Of LongInt;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MItem(CM_OPEN, '~Ouvrir un torrent...'#9'Ctrl+O');
  MItem(CM_MAGNET, 'Ajouter un lien ~magnet...'#9'Ctrl+U');
  MSep;
  MItem(CM_CREATE, '~Cr'#130'er un torrent...'#9'Ctrl+N');
  MSep;
  MItem(CM_EXIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_TOR, '~Torrent');
  MItem(CM_START, '~D'#130'marrer');
  MItem(CM_PAUSE, '~Suspendre');
  MSep;
  MItem(CM_VERIFY, '~V'#130'rifier les donn'#130'es');
  MSep;
  MItem(CM_REMOVE, 'Supprimer de la ~liste'#9'Suppr');
  MItem(CM_REMOVEDEL, 'Supprimer avec les ~fichiers...');
  MSep;
  MItem(CM_COPYMAG, 'Copier le lien ~magnet');
  MItem(CM_STARTALL, 'Tout d'#130'~marrer');
  MItem(CM_PAUSEALL, 'Tout s~uspendre');
  MSep;
  MItem(CM_PROPS, '~Propri'#130't'#130's...'#9'Entr'#130'e');
  MSubEnd;
  MSubBegin(SM_VIEW, '~Affichage');
  MItem(CM_DETAILS, '~Volet des d'#130'tails'#9'F6');
  MItem(CM_TOOLBAR, '~Barre d''outils');
  MSep;
  MItem(CM_FALL, '~Tous les torrents');
  MItem(CM_FDOWN, 'En ~cours');
  MItem(CM_FDONE, 'T~ermin'#130's');
  MItem(CM_FACTIVE, '~Actifs');
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_PREFS, '~Pr'#130'f'#130'rences...');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELP, '~Sommaire'#9'F1');
  MItem(CM_HELPKEYS, '~Touches du clavier');
  MItem(CM_HELPPROTO, '~Protocole BitTorrent');
  MSep;
  MItem(CM_ABOUT, '~A propos du Client Torrent');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 4 Do
  Begin
    It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
    SubH[K] := 0;
    If WinSendMsg(MenuBar, MM_QUERYITEM, Mk2(SM_FILE + K, 1), LongInt(@It[0])) <> 0 Then SubH[K] := It[2];
  End;
End;

Function SubOf(Id : LongInt) : LongInt;
Begin
  If Id < 120 Then SubOf := SubH[0]
  Else If Id < 140 Then SubOf := SubH[1]
  Else If Id < 160 Then SubOf := SubH[2]
  Else If Id < 180 Then SubOf := SubH[3]
  Else SubOf := SubH[4];
End;

Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var H, V : LongInt;
Begin
  H := SubOf(Id);
  If H = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy := WinSendMsg(H, MM_SETITEMATTR, Id, Mask Or (V Shl 16));
End;

Procedure MEnable(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_DISABLED, Not On);
End;

Procedure MCheck(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_CHECKED, On);
End;

Function SelOk : Boolean;
Begin
  SelOk := (SelRow >= 0) And (SelRow < RowN);
End;

Function TbEnabled(Cmd : LongInt) : Boolean;
Begin
  Case Cmd Of
    CM_START : TbEnabled := SelOk And Not Rows[SelRow].Running;
    CM_PAUSE : TbEnabled := SelOk And Rows[SelRow].Running;
    CM_REMOVE, CM_PROPS : TbEnabled := SelOk;
    CM_CREATE : TbEnabled := Not SnCrBusy;
  Else
    TbEnabled := True;
  End;
End;

Procedure UpdateMenus;
Var S : Boolean;
Begin
  If MenuBar = 0 Then Exit;
  S := SelOk;
  MEnable(CM_START, TbEnabled(CM_START));
  MEnable(CM_PAUSE, TbEnabled(CM_PAUSE));
  MEnable(CM_VERIFY, S And Rows[MaxI(0, SelRow)].HasMeta);
  MEnable(CM_REMOVE, S);
  MEnable(CM_REMOVEDEL, S);
  MEnable(CM_PROPS, S);
  MEnable(CM_COPYMAG, S);
  MEnable(CM_STARTALL, RowN > 0);
  MEnable(CM_PAUSEALL, RowN > 0);
  MEnable(CM_CREATE, Not SnCrBusy);
  MCheck(CM_DETAILS, OptDetails);
  MCheck(CM_TOOLBAR, OptToolbar);
  MCheck(CM_FALL, OptFilter = 0);
  MCheck(CM_FDOWN, OptFilter = 1);
  MCheck(CM_FDONE, OptFilter = 2);
  MCheck(CM_FACTIVE, OptFilter = 3);
  If OptToolbar Then InvRect(0, 0, CW, TbH);
End;

Procedure Popup(X, Y : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := MDone(HWND_DESKTOP);
  P[0] := X; P[1] := CH - 1 - Y;
  Dummy := WinMapWindowPoints(MainWnd, HWND_DESKTOP, LongInt(@P[0]), 1);
  If PopH <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, MainWnd, PopH, P[0], P[1], 0, 0);
End;

{ ==================================================================== }
{ Boites de dialogue (cadre de boite, controles de PM)                  }
{ ==================================================================== }

Const
  MaxDc = 16;

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH, DlgSep : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..MaxDc - 1] Of LongInt;
  DVal : Array[0..MaxDc - 1] Of String;
  DChk : Array[0..MaxDc - 1] Of Boolean;
  DIsEdit, DIsChk : Array[0..MaxDc - 1] Of Boolean;
  DBrMode : Array[0..MaxDc - 1] Of LongInt;
  DLbl : LongInt;                      { texte a mettre a jour (magnet) }
  MagL : TLStr;                        { lien magnet complet (presse-papiers) }

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  FillChar(TxtBuf, 260, 0);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H; DlgSep := 46; DLbl := 0;
  For K := 0 To MaxDc - 1 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False;
    DIsEdit[K] := False; DIsChk[K] := False; DBrMode[K] := -1;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'TorDlg');
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP,
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Function DLabel(T : String; X, Y, W : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0);
  Gray(H);
  DLabel := H;
End;

Procedure DEdit(Ix : LongInt; T : String; X, Y, W : LongInt);
Begin
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, 100 + Ix);
  Dummy := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, 250, 0);
  SetText(DCtl[Ix], T);
  DIsEdit[Ix] := True;
End;

{ bouton Parcourir... d'un champ (Mode : voir FileBox) }
Procedure DBrowse(Ix, Mode, X, Y : LongInt);
Begin
  DBrMode[Ix] := Mode;
  Dummy := DMake(WC_BUTTON, 'Parcourir...', BS_PUSHBUTTON Or WS_TABSTOP, X, Y - 2, 104, 26, 200 + Ix);
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DIsChk[Ix] := True;
End;

Procedure DButtons(OkText : String);
Begin
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 200, DlgH - 36, 100, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To MaxDc - 1 Do
    If DCtl[K] <> 0 Then
    Begin
      If DIsEdit[K] Then DVal[K] := CtlText(DCtl[K])
      Else If DIsChk[K] Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0;
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  If DCtl[0] <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[0]);
    If DIsEdit[0] Then Dummy := WinSendMsg(DCtl[0], EM_SETSEL, Mk2(0, 255), 0);
  End;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  If DlgFrm <> 0 Then Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  Dec(ModalDepth);
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Function FileBox(Title : String; Mode, Owner : LongInt; Var Path : String) : Boolean; Forward;

{ texte du presse-papiers -> MagL ; vrai si c'est un lien magnet }
Function ClipMagnet : Boolean;
Var P, K : LongInt; S : String;
Begin
  ClipMagnet := False;
  MagL.L := 0;
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  P := WinQueryClipbrdData(Hab, 1);
  If P <> 0 Then
  Begin
    K := 0;
    While (PByt(P + K)^ = 32) Or (PByt(P + K)^ = 9) Do Inc(K);
    While (MagL.L < 2047) And (PByt(P + K)^ > 32) Do
    Begin
      MagL.C[MagL.L] := PByt(P + K)^;
      Inc(MagL.L); Inc(K);
    End;
  End;
  Dummy := WinCloseClipbrd(Hab);
  S := '';
  For K := 0 To MinI(MagL.L, 8) - 1 Do S := S + Chr(MagL.C[K]);
  ClipMagnet := LowS(S) = 'magnet:?';
  If LowS(S) <> 'magnet:?' Then MagL.L := 0;
End;

Function LHead(Var X : TLStr; N : LongInt) : String;
Var I : LongInt; R : String;
Begin
  R := '';
  For I := 0 To MinI(X.L, N) - 1 Do R := R + Chr(X.C[I]);
  LHead := R;
End;

Procedure MagShow;
Begin
  SetText(DCtl[0], LHead(MagL, 250));
  If DLbl <> 0 Then
  Begin
    If MagL.L > 250 Then SetText(DLbl, '(lien de ' + IStr(MagL.L) + ' caract'#138'res, pris en entier)')
    Else SetText(DLbl, '');
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk, Id, Ix : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
          Line(Hps, 8, Rc[3] - DlgSep, Rc[2] - 9, Rc[3] - DlgSep, ClrShadow);
          Line(Hps, 8, Rc[3] - DlgSep + 1, Rc[2] - 9, Rc[3] - DlgSep + 1, ClrHi);
          Dummy := WinEndPaint(Hps);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_COMMAND :
      Begin
        Id := Lo16(Mp1);
        Case Id Of
          1 :
            Begin
              DlgCollect;
              DlgRes := 1; DlgDone := True;
            End;
          2 :
            Begin
              DlgRes := 2; DlgDone := True;
            End;
          300 :
            If ClipMagnet Then MagShow
            Else Dummy := WinMessageBox(HWND_DESKTOP, DlgFrm, Z('Le presse-papiers ne contient pas de lien magnet.'),
                                        Z2(AppName), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
        Else
          If (Id >= 200) And (Id < 200 + MaxDc) Then
          Begin
            Ix := Id - 200;
            If DCtl[Ix] <> 0 Then
            Begin
              S := CtlText(DCtl[Ix]);
              If FileBox('Choisir', DBrMode[Ix], DlgFrm, S) Then SetText(DCtl[Ix], S);
              Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFrm);
              Dummy := WinSetFocus(HWND_DESKTOP, DCtl[Ix]);
            End;
          End;
        End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = PVK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Boite de choix d'un fichier ou d'un dossier                           }
{ ==================================================================== }
{ WinFileDlg de PMCTLS ne rend que DID_CANCEL dans OS2-Zero : la boite
  est faite de controles PM (comme dans SQL Developer). Modes :
  0 ouvrir un .torrent, 1 choisir un dossier, 2 fichier ou dossier a
  partager, 3 enregistrer un .torrent. }

Const
  FbW = 460; FbH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH : LongInt;
  FbDone, FbOk, FbFilt : Boolean;
  FbMode : LongInt;
  FbDir, FbMask, FbRes, FbLast : String;
  FbN : LongInt;
  FbItem : Array[0..499] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpS(N); M := UpS(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      FbMatch := False;
      Exit;
    End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FbMatch := J > Length(M);
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbMode = 1 Then FbShow := False
  Else If FbFilt And ((FbMode = 0) Or (FbMode = 3)) Then FbShow := FbMatch(N, '*.TORRENT') Or FbMatch(N, '*.TOR')
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 499 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt;
Begin
  FbChoose := False;
  S := TrimS(S);
  If S = '' Then Exit;
  If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FbEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
  Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FbDir := S; FbFill;
    Exit;
  End;
  Sz := PathSize(S);
  If Sz = -2 Then
  Begin
    FbDir := S + '\'; FbFill;
    Exit;
  End;
  If (FbMode = 0) And (Sz < 0) Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2(AppName), 0,
                           MB_OK Or MB_ICONWARNING Or MB_MOVEABLE);
    Exit;
  End;
  If FbMode = 1 Then Exit;
  FbRes := S;
  FbChoose := True;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Rc[2] := FbW; Rc[3] := FbH;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(P, 0, 3, 0, 0, 0);
          Bar(P, 0, 0, Rc[2], Rc[3], ClrFace);
          If FbMode = 1 Then S := 'Dossier choisi :' Else S := 'Nom du fichier :';
          Txt(P, 10, 6, S, ClrDark);
          S := 'Dossier : ' + FbDir;
          If FbMode <> 1 Then
          Begin
            If FbFilt And (FbMode <> 2) Then S := S + '*.torrent' Else S := S + FbMask;
          End;
          Txt(P, 10, 56, Fit(S, FbW - 20), ClrNavy);
          Dummy := WinEndPaint(P);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End
              Else If FbMode = 1 Then SetText(FbName, FbDir);
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then SetText(FbName, FbItem[I])
            Else If (K = LN_SELECT) And (FbMode = 2) And (FbItem[I] <> '[..]') And (FbItem[I][2] <> '-') Then
              SetText(FbName, Copy(FbItem[I], 2, Length(FbItem[I]) - 2));
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) = 1;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If FbMode = 1 Then
          Begin
            S := TrimS(CtlText(FbName));
            If (S <> '') And (S <> FbDir) Then
            Begin
              If S[Length(S)] <> '\' Then S := S + '\';
              If Pos(':', S) = 0 Then S := FbDir + S;
            End
            Else S := FbDir;
            FbRes := S; FbOk := True; FbDone := True;
          End
          Else If TrimS(CtlText(FbName)) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; FbDone := True;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; FbDone := True;
              End;
          End;
        3 :
          Begin
            { le dossier courant lui-meme (partager un dossier) }
            S := FbDir;
            If Length(S) > 3 Then S := Copy(S, 1, Length(S) - 1);
            FbRes := S; FbOk := True; FbDone := True;
          End;
      Else
        FbDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = PVK_ENTER) Or (Vk = PVK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = PVK_ESC) Then FbDone := True
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = PVK_TAB) Or (Vk = PVK_BACKTAB)) Then
        Begin
          P := WinQueryFocus(HWND_DESKTOP);
          If P = FbName Then Dummy := WinSetFocus(HWND_DESKTOP, FbList)
          Else If (P = FbList) And (FbChkH <> 0) Then Dummy := WinSetFocus(HWND_DESKTOP, FbChkH)
          Else Dummy := WinSetFocus(HWND_DESKTOP, FbName);
        End
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : FbDone := True;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function FileBox(Title : String; Mode, Owner : LongInt; Var Path : String) : Boolean;
Var Fl, I, Fw, Fh, Sw, Sh, C : LongInt; S : String; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  FileBox := False;
  FbMode := Mode;
  Path := TrimS(Path);
  If Path = '' Then Path := FbLast;
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  If PathSize(Copy(FbDir, 1, MaxI(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  If Mode = 1 Then S := FbDir;
  FbMask := '*.*';
  FbFilt := (Mode = 0) Or (Mode = 3);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  FbClient := 0;
  Case Mode Of
    0 : Title := 'Ouvrir un torrent';
    1 : Title := 'Choisir un dossier';
    2 : Title := 'Fichier ou dossier '#133' partager';
    3 : Title := 'Enregistrer le torrent sous';
  End;
  FbFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TorFDlg'), Z2(Title), 0, 0, 0, LongInt(@FbClient));
  If FbFrame = 0 Then Exit;
  FbName := WinCreateWindow(FbClient, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            10, FbH - 50, FbW - 20, 20, FbClient, HWND_TOP, 101, 0, 0);
  Dummy := WinSendMsg(FbName, EM_SETTEXTLIMIT, 250, 0);
  FbList := WinCreateWindow(FbClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 10, 76, FbW - 20, FbH - 160,
                            FbClient, HWND_TOP, 102, 0, 0);
  FbChkH := 0;
  If (Mode = 0) Or (Mode = 3) Then
  Begin
    FbChkH := WinCreateWindow(FbClient, WC_BUTTON, Z('Seulement les fichiers .torrent'),
                              WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 46, FbW - 20, 20, FbClient, HWND_TOP, 103, 0, 0);
    Gray(FbChkH);
    Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  End;
  Case Mode Of
    1 : S := 'Choisir';
    3 : S := 'Enregistrer';
  Else
    S := 'Ouvrir';
  End;
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           FbW - 200, 10, 90, 26, FbClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           FbW - 102, 10, 90, 26, FbClient, HWND_TOP, 2, 0, 0);
  If Mode = 2 Then
    Dummy := WinCreateWindow(FbClient, WC_BUTTON, Z('Ce dossier'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                             10, 10, 110, 26, FbClient, HWND_TOP, 3, 0, 0);
  FbFill;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := FbH;
  Dummy := WinCalcFrameRect(FbFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(FbFrame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, FbFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, FbList);
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 0);
  Inc(ModalDepth);
  FbDone := False; FbOk := False; FbRes := '';
  While Not FbDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      FbDone := True; DlgDone := True;
      Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(ModalDepth);
  If Owner <> 0 Then Dummy := WinEnableWindow(Owner, 1);
  Dummy := WinDestroyWindow(FbFrame);
  FbFrame := 0; FbClient := 0;
  If Owner <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Owner);
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    If Mode <> 1 Then FbLast := FbRes Else FbLast := FbRes;
    FileBox := True;
  End;
End;

{ ==================================================================== }
{ Aide : texte dans une liste                                           }
{ ==================================================================== }

Var
  HlFrame, HlClient, HlList : LongInt;
  HlDone : Boolean;

Procedure HL(S : String);
Begin
  Dummy := WinSendMsg(HlList, LM_INSERTITEM, -1, Z(S));
End;

Procedure HelpText(Kind : LongInt);
Begin
  Case Kind Of
    0 :
      Begin
        HL('CLIENT TORRENT D''OS2-ZERO');
        HL('');
        HL('Le Client Torrent t'#130'l'#130'charge et partage des fichiers avec le protocole');
        HL('BitTorrent : les donn'#130'es viennent par morceaux (pi'#138'ces) de plusieurs');
        HL('ordinateurs (les pairs) ; chaque pi'#138'ce est v'#130'rifi'#130'e par son SHA-1.');
        HL('');
        HL('AJOUTER UN TORRENT');
        HL('  Fichier -> Ouvrir un torrent (Ctrl+O) : un fichier .torrent ; choisir');
        HL('  le dossier de t'#130'l'#130'chargement. Si les fichiers y sont d'#130'j'#133' (en');
        HL('  partie), les pi'#138'ces pr'#130'sentes sont v'#130'rifi'#130'es et gard'#130'es : seules les');
        HL('  pi'#138'ces manquantes sont demand'#130'es (reprise).');
        HL('  Fichier -> Ajouter un lien magnet (Ctrl+U) : magnet:?xt=urn:btih:...');
        HL('  Le bouton Coller prend le lien entier dans le presse-papiers (un lien');
        HL('  peut d'#130'passer 255 caract'#138'res). Le lien doit porter un tracker (tr=)');
        HL('  ou un pair (x.pe=) : le client n''a pas de DHT. Les m'#130'tadonn'#130'es sont');
        HL('  demand'#130'es aux pairs (ut_metadata), puis le t'#130'l'#130'chargement commence.');
        HL('');
        HL('LA LISTE');
        HL('  Nom, Taille, Progression, '#144'tat, Pairs (connect'#130's/connus), R'#130'ception');
        HL('  et Envoi (Ko/s), Restant (temps estim'#130', ou ratio une fois fini).');
        HL('  '#144'tats : Recherche de pairs, T'#130'l'#130'chargement, Partage, Suspendu,');
        HL('  V'#130'rification, M'#130'tadonn'#130'es (lien magnet), Erreur, Termin'#130'.');
        HL('  Bouton 2 de la souris sur un torrent : menu contextuel.');
        HL('  Affichage -> filtres : Tous, En cours, Termin'#130's, Actifs.');
        HL('');
        HL('LE VOLET DES D'#144'TAILS (F6)');
        HL('  G'#130'n'#130'ral : hash, dossier, taille, ratio, commentaire.');
        HL('  Fichiers : chaque fichier et sa part d'#130'j'#133' t'#130'l'#130'charg'#130'e.');
        HL('  Pairs : adresse, logiciel, drapeaux, d'#130'bits, part du pair.');
        HL('    D/d : on re'#135'oit / int'#130'ress'#130' mais bloqu'#130' ; U/u : on envoie /');
        HL('    le pair attend ; I : entrant ; O : optimiste ; S : muet ; E : BEP 10.');
        HL('  Trackers : '#130'tat de chaque annonce, graines/pairs, prochaine annonce.');
        HL('  Journal : les '#130'v'#130'nements du torrent.');
        HL('');
        HL('PARTAGE');
        HL('  Un torrent termin'#130' reste partag'#130' jusqu''au ratio choisi (Options ->');
        HL('  Pr'#130'f'#130'rences, ou Propri'#130't'#130's du torrent), puis passe '#133' Termin'#130'.');
        HL('  D'#130'marrer un torrent termin'#130' le partage sans limite. Le port');
        HL('  d'''#130'coute (6881) re'#135'oit les pairs entrants.');
        HL('');
        HL('CR'#144'ER UN TORRENT (Ctrl+N)');
        HL('  Un fichier ou un dossier, un ou plusieurs trackers, un commentaire ;');
        HL('  la taille des pi'#138'ces est choisie toute seule (environ 1500 pi'#138'ces).');
        HL('  Le .torrent est '#130'crit puis, si on le demande, partag'#130' aussit'#147't.');
        HL('');
        HL('FICHIERS');
        HL('  TORRENT.INI et une copie de chaque .torrent (NNNNNNNN.TOR) dans');
        HL('  C:\TORRENT\ (ou D:\TORRENT\ si C: est en lecture seule) : la liste');
        HL('  revient au prochain d'#130'marrage.');
        HL('');
        HL('LIGNE DE COMMANDE');
        HL('  TORRENT fichier.torrent | "magnet:?..." [/DIR:dossier] [/PORT:n]');
        HL('  TORRENT /CREATE:chemin /TRACKER:url /OUT:x.torrent [/COMMENT:texte]');
        HL('          [/PRIVATE] [/PIECE:Ko] [/SEED]');
        HL('  /TEST : essais internes et progression sur COM1 ; /QUIT : quitter');
        HL('  quand tout est t'#130'l'#130'charg'#130'.');
        HL('');
        HL('LIMITES');
        HL('  16 torrents, 40 connexions, 2 Go par torrent ; pas de DHT, de PEX,');
        HL('  de chiffrement (MSE), d''IPv6, ni de torrents v2.');
      End;
    1 :
      Begin
        HL('TOUCHES DU CLAVIER');
        HL('');
        HL('  Ctrl+O          Ouvrir un torrent');
        HL('  Ctrl+U          Ajouter un lien magnet');
        HL('  Ctrl+N          Cr'#130'er un torrent');
        HL('  Haut, Bas       Torrent pr'#130'c'#130'dent, suivant');
        HL('  D'#130'but, Fin      Premier, dernier torrent');
        HL('  Entr'#130'e          Propri'#130't'#130's du torrent');
        HL('  Espace          D'#130'marrer ou suspendre le torrent');
        HL('  Suppr           Supprimer le torrent de la liste');
        HL('  F6              Volet des d'#130'tails');
        HL('  Tab, Maj+Tab    Onglet suivant, pr'#130'c'#130'dent du volet');
        HL('  Pg.pr'#130'c, Pg.suiv Faire d'#130'filer le volet des d'#130'tails');
        HL('  F1              Aide');
        HL('  F3              Quitter');
      End;
    2 :
      Begin
        HL('LE PROTOCOLE BITTORRENT');
        HL('');
        HL('1. Le fichier .torrent (bencode) d'#130'crit les donn'#130'es : nom, fichiers,');
        HL('   taille des pi'#138'ces et SHA-1 de chaque pi'#138'ce (dictionnaire info).');
        HL('   Le SHA-1 du dictionnaire info (info_hash) d'#130'signe le torrent.');
        HL('2. Le client annonce le torrent aux trackers : HTTP ou HTTPS (GET');
        HL('   /announce?info_hash=...&peer_id=...&port=...&left=...), ou UDP');
        HL('   (BEP 15 : connect puis announce). La r'#130'ponse donne des pairs');
        HL('   (liste compacte : 6 octets par pair) et l''intervalle des annonces.');
        HL('3. Avec chaque pair (TCP) : poign'#130'e de main (19 "BitTorrent protocol",');
        HL('   8 octets r'#130'serv'#130's, info_hash, peer_id), puis des messages');
        HL('   <longueur><id><donn'#130'es> : choke, unchoke, interested,');
        HL('   not interested, have, bitfield, request (blocs de 16 Ko), piece,');
        HL('   cancel ; extension (BEP 10) pour ut_metadata (BEP 9).');
        HL('4. Les pi'#138'ces les plus rares sont demand'#130'es d''abord ; '#133' la fin,');
        HL('   les derniers blocs sont demand'#130's '#133' plusieurs pairs (fin de partie).');
        HL('5. Chaque pi'#138'ce re'#135'ue est v'#130'rifi'#130'e (SHA-1) : fausse, elle est');
        HL('   rejet'#130'e, redemand'#130'e, et le pair fautif est '#130'cart'#130'.');
        HL('6. Envoi : 4 pairs d'#130'bloqu'#130's (les meilleurs d'#130'bits, revu toutes');
        HL('   les 10 s) plus un pair optimiste chang'#130' toutes les 30 s.');
        HL('');
        HL('Fils d''ex'#130'cution du programme : l''interface (Presentation');
        HL('Manager), le fil du r'#130'seau (select de TCPIP32 sur tous les sockets)');
        HL('et six fils auxiliaires pour ce qui bloque (connexions, annonces,');
        HL('v'#130'rification des donn'#130'es, cr'#130'ation d''un torrent).');
      End;
  End;
End;

Function HlProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  HlProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(P, 0, 3, 0, 0, 0);
          Bar(P, 0, 0, Rc[2], Rc[3], ClrFace);
          Dummy := WinEndPaint(P);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : HlProc := 0;
    WM_COMMAND : HlDone := True;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = PVK_ESC) Then HlDone := True
        Else HlProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : HlDone := True;
  Else
    HlProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure HelpBox(Kind : LongInt);
Var Fl, Fw, Fh, Sw, Sh, W, H : LongInt; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt; T : String;
Begin
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(Sw - 40, 600); H := MinI(Sh - 70, 400);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  HlClient := 0;
  Case Kind Of
    1 : T := 'Touches du clavier';
    2 : T := 'Protocole BitTorrent';
  Else
    T := 'Aide du Client Torrent';
  End;
  HlFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('TorHelp'), Z2(T), 0, 0, 0, LongInt(@HlClient));
  If HlFrame = 0 Then Exit;
  HlList := WinCreateWindow(HlClient, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 8, 46, W - 16, H - 54,
                            HlClient, HWND_TOP, 102, 0, 0);
  Dummy := WinCreateWindow(HlClient, WC_BUTTON, Z('Fermer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           W - 100, 10, 90, 26, HlClient, HWND_TOP, 1, 0, 0);
  HelpText(Kind);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(HlFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(HlFrame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, HlFrame);
  Dummy := WinSetFocus(HWND_DESKTOP, HlList);
  Dummy := WinEnableWindow(Frame, 0);
  Inc(ModalDepth);
  HlDone := False;
  While Not HlDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      HlDone := True;
      Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(ModalDepth);
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(HlFrame);
  HlFrame := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
End;

{ ==================================================================== }
{ Boites du Client Torrent                                              }
{ ==================================================================== }

Var
  CrWait : Boolean;
  HintT : LongInt;

Procedure SetHint(S : String);
Begin
  Hint := S;
  HintT := MsNow;
  InvRect(0, CH - StH, CW, CH);
End;

Function DirSlash(D : String) : String;
Begin
  D := TrimS(D);
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  DirSlash := D;
End;

Procedure Refresh;
Begin
  Snapshot;
  UpdateMenus;
  SyncScroll;
  InvalidateData;
End;

{ laisser le fil du reseau traiter une commande, puis redessiner }
Procedure SoonRefresh;
Begin
  Dummy := DosSleep(120);
  Refresh;
End;

Procedure DoOpen;
Var Path, Dir : String; Run : Boolean;
Begin
  Path := FbLast;
  If Not FileBox('', 0, Frame, Path) Then Exit;
  LockG;
  Dir := CfDir;
  UnlockG;
  If Not DlgCreate('Ajouter un torrent', 520, 178) Then Exit;
  Dummy := DLabel('Fichier : ' + Fit(Path, 420), 12, 10, 496);
  Dummy := DLabel('Dossier de t'#130'l'#130'chargement :', 12, 40, 300);
  DEdit(0, Dir, 12, 64, 384);
  DBrowse(0, 1, 404, 64);
  DCheck(1, 'D'#130'marrer tout de suite', 12, 96, 300, True);
  DButtons('Ajouter');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  Dir := DirSlash(DVal[0]);
  Run := DChk[1];
  CmdPut(ckAddFile, 0, Ord(Run), Path, Dir);
  SetHint('Ajout de ' + Path);
  SoonRefresh;
End;

Procedure DoMagnet;
Var S, Dir : String; L : TLStr;
Begin
  LockG;
  Dir := CfDir;
  UnlockG;
  If Not DlgCreate('Ajouter un lien magnet', 520, 196) Then Exit;
  Dummy := DLabel('Lien magnet (magnet:?xt=urn:btih:...) :', 12, 10, 496);
  DEdit(0, '', 12, 34, 400);
  Dummy := DMake(WC_BUTTON, 'Coller', BS_PUSHBUTTON Or WS_TABSTOP, 420, 32, 88, 26, 300);
  DLbl := DLabel('', 12, 58, 496);
  Dummy := DLabel('Dossier de t'#130'l'#130'chargement :', 12, 86, 300);
  DEdit(1, Dir, 12, 110, 384);
  DBrowse(1, 1, 404, 110);
  DButtons('Ajouter');
  If ClipMagnet Then MagShow;
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  S := TrimS(DVal[0]);
  If (MagL.L > 0) And (S = LHead(MagL, 250)) Then L := MagL Else LStrSet(L, S);
  If LowS(LHead(L, 8)) <> 'magnet:?' Then
  Begin
    Warn('Ce n''est pas un lien magnet (il commence par magnet:?).');
    Exit;
  End;
  CmdMagnet(L, DirSlash(DVal[1]));
  SetHint('Lien magnet ajout'#130);
  SoonRefresh;
End;

Procedure DoNewTorrent;
Var Src, OutF, S : String; K, N, Pk : LongInt;
Begin
  If SnCrBusy Then
  Begin
    Info('Une cr'#130'ation de torrent est d'#130'j'#133' en cours.');
    Exit;
  End;
  If Not DlgCreate('Cr'#130'er un torrent', 540, 384) Then Exit;
  Dummy := DLabel('Fichier ou dossier '#133' partager :', 12, 10, 400);
  DEdit(0, '', 12, 32, 400);
  DBrowse(0, 2, 424, 32);
  Dummy := DLabel('Trackers (un par champ : http://, https:// ou udp://) :', 12, 62, 516);
  DEdit(1, '', 12, 84, 516);
  DEdit(2, '', 12, 110, 516);
  DEdit(3, '', 12, 136, 516);
  Dummy := DLabel('Commentaire :', 12, 168, 120);
  DEdit(4, '', 140, 168, 388);
  Dummy := DLabel('Taille des pi'#138'ces (Ko ; 0 : automatique) :', 12, 198, 340);
  DEdit(5, '0', 360, 198, 80);
  Dummy := DLabel('Fichier .torrent '#133' '#130'crire :', 12, 228, 400);
  DEdit(6, '', 12, 250, 400);
  DBrowse(6, 3, 424, 250);
  DCheck(7, 'Torrent priv'#130' (trackers seulement)', 12, 282, 516, False);
  DCheck(8, 'Partager aussit'#147't (depuis le dossier de la source)', 12, 306, 516, True);
  DButtons('Cr'#130'er');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  Src := TrimS(DVal[0]);
  While (Length(Src) > 3) And (Src[Length(Src)] = '\') Do Delete(Src, Length(Src), 1);
  If (Src = '') Or (PathSize(Src) = -1) Then
  Begin
    Warn('Fichier ou dossier introuvable : ' + Src);
    Exit;
  End;
  OutF := TrimS(DVal[6]);
  If OutF = '' Then OutF := Src + '.torrent';
  Pk := SInt(TrimS(DVal[5]), 0);
  If (Pk < 0) Or ((Pk > 0) And (Pk < 16)) Or (Pk > 16384) Then
  Begin
    Warn('Taille des pi'#138'ces : 0 (automatique) ou de 16 '#133' 16384 Ko.');
    Exit;
  End;
  LockG;
  Cr.Src := Src;
  Cr.OutF := OutF;
  Cr.Comment := TrimS(DVal[4]);
  N := 0;
  For K := 1 To 3 Do
  Begin
    S := TrimS(DVal[K]);
    If S <> '' Then
    Begin
      Cr.Trk[N] := S;
      Inc(N);
    End;
  End;
  Cr.NTr := N;
  Cr.PieceK := Pk;
  Cr.Private := DChk[7];
  Cr.Seed := DChk[8];
  Cr.Done := False;
  UnlockG;
  CmdPut(ckCreate, 0, 0, '', '');
  CrWait := True;
  SetHint('Cr'#130'ation du torrent...');
  SoonRefresh;
End;

Procedure CreateFinished;
Var Ok : Boolean; M, F : String;
Begin
  LockG;
  Ok := Cr.Ok; M := Cr.Msg; F := Cr.OutF;
  UnlockG;
  CrWait := False;
  If TestMode Then
  Begin
    If Ok Then ComLog('TORRENT CREE ' + F + ' : ' + M) Else ComLog('TORRENT CREATION ECHOUEE : ' + M);
  End;
  If QuitWhenDone And TestMode Then Exit;
  If Ok Then Info('Torrent cr'#130#130' : ' + F + #13#10 + M)
  Else Warn('Cr'#130'ation impossible : ' + M);
End;

Procedure DoPrefs;
Var Port, Pe, Dl, Ul, Ra : LongInt;
Begin
  If Not DlgCreate('Pr'#130'f'#130'rences', 520, 284) Then Exit;
  LockG;
  Dummy := DLabel('Dossier de t'#130'l'#130'chargement :', 12, 10, 400);
  DEdit(0, CfDir, 12, 32, 384);
  DBrowse(0, 1, 404, 32);
  Dummy := DLabel('Port d'''#130'coute des pairs entrants :', 12, 66, 360);
  DEdit(1, IStr(CfPort), 380, 66, 120);
  Dummy := DLabel('Connexions par torrent (1 '#133' 40) :', 12, 94, 360);
  DEdit(2, IStr(CfPeers), 380, 94, 120);
  Dummy := DLabel('Limite de r'#130'ception (Ko/s ; 0 : aucune) :', 12, 122, 360);
  DEdit(3, IStr(CfDlLim), 380, 122, 120);
  Dummy := DLabel('Limite d''envoi (Ko/s ; 0 : aucune) :', 12, 150, 360);
  DEdit(4, IStr(CfUlLim), 380, 150, 120);
  Dummy := DLabel('Ratio de partage (ex. 2,00 ; 0 : sans limite) :', 12, 178, 360);
  DEdit(5, RatioStr(CfRatio), 380, 178, 120);
  UnlockG;
  Dummy := DLabel('Un torrent termin'#130' est partag'#130' jusqu''au ratio, puis s''arr'#136'te.', 12, 206, 496);
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  Port := SInt(TrimS(DVal[1]), -1);
  Pe := SInt(TrimS(DVal[2]), -1);
  Dl := SInt(TrimS(DVal[3]), -1);
  Ul := SInt(TrimS(DVal[4]), -1);
  Ra := ParseRatio(DVal[5]);
  If (Port < 1) Or (Port > 65535) Then
  Begin
    Warn('Port invalide (1 '#133' 65535).');
    Exit;
  End;
  If (Pe < 1) Or (Pe > MaxPeer) Then
  Begin
    Warn('Nombre de connexions invalide (1 '#133' 40).');
    Exit;
  End;
  If (Dl < 0) Or (Ul < 0) Or (Dl > 1000000) Or (Ul > 1000000) Then
  Begin
    Warn('Limite de d'#130'bit invalide.');
    Exit;
  End;
  If Ra < 0 Then
  Begin
    Warn('Ratio invalide (exemple : 1,50).');
    Exit;
  End;
  LockG;
  If TrimS(DVal[0]) <> '' Then CfDir := DirSlash(DVal[0]);
  CfPeers := Pe; CfDlLim := Dl; CfUlLim := Ul; CfRatio := Ra;
  StateDirty := True;
  UnlockG;
  CmdPut(ckPrefs, 0, Port, '', '');
  SoonRefresh;
End;

Procedure DoProps;
Var T, Uid, R : LongInt; Nm, Hx, Dr, RS, Tr : String; Fs : Boolean;
Begin
  If Not SelOk Then Exit;
  Uid := Rows[SelRow].Uid;
  LockG;
  T := FindTor(Uid);
  If T < 0 Then
  Begin
    UnlockG;
    Exit;
  End;
  Nm := Utf8To850(Tors[T].Name, '?');
  Hx := HashHex(Tors[T].Hash);
  Dr := Tors[T].Dir;
  If Tors[T].Ratio > 0 Then RS := RatioStr(Tors[T].Ratio) Else RS := '';
  Fs := Tors[T].ForceSeed;
  UnlockG;
  If Not DlgCreate('Propri'#130't'#130's du torrent', 540, 262) Then Exit;
  Dummy := DLabel('Nom : ' + Fit(Nm, 440), 12, 10, 516);
  Dummy := DLabel('Hash : ' + Hx, 12, 32, 516);
  Dummy := DLabel('Dossier : ' + Fit(Dr, 420), 12, 54, 516);
  Dummy := DLabel('Ratio de ce torrent (vide : r'#130'glage g'#130'n'#130'ral) :', 12, 86, 400);
  DEdit(0, RS, 420, 86, 108);
  DCheck(1, 'Partager sans limite de ratio', 12, 116, 400, Fs);
  Dummy := DLabel('Ajouter un tracker :', 12, 146, 300);
  DEdit(2, '', 12, 168, 516);
  DButtons('Appliquer');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  If TrimS(DVal[0]) = '' Then R := 0 Else R := ParseRatio(DVal[0]);
  If R < 0 Then
  Begin
    Warn('Ratio invalide (exemple : 1,50).');
    Exit;
  End;
  CmdPut(ckSetRatio, Uid, R, '', '');
  LockG;
  T := FindTor(Uid);
  If T >= 0 Then
  Begin
    Tors[T].ForceSeed := DChk[1];
    StateDirty := True;
  End;
  UnlockG;
  Tr := TrimS(DVal[2]);
  If Tr <> '' Then CmdPut(ckAddTrk, Uid, 0, Tr, '');
  SoonRefresh;
End;

Procedure ClipText(P : PBytes; N : LongInt);
Var M : PBytes;
Begin
  M := MemAlloc(N + 16);
  If M = Nil Then Exit;
  If N > 0 Then Move(P^[0], M^[0], N);
  M^[N] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(M), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure DoCopyMagnet;
Var T, K : LongInt; X : TBld; S : String;
Begin
  If Not SelOk Then Exit;
  BldInit(X, 4096);
  LockG;
  T := FindTor(Rows[SelRow].Uid);
  If T >= 0 Then
  Begin
    BldS(X, 'magnet:?xt=urn:btih:' + HashHex(Tors[T].Hash));
    S := Copy(Tors[T].Name, 1, 200);
    BldS(X, '&dn=' + UrlEnc(PBytes(@S[1]), 0, Length(S)));
    For K := 0 To MinI(Tors[T].NTrk, 4) - 1 Do
    Begin
      S := Tors[T].Trk[K].Url;
      BldS(X, '&tr=' + UrlEnc(PBytes(@S[1]), 0, MinI(Length(S), 80)));
    End;
  End;
  UnlockG;
  If (T >= 0) And Not X.Bad Then
  Begin
    ClipText(X.P, X.Len);
    SetHint('Lien magnet copi'#130' dans le presse-papiers (' + IStr(X.Len) + ' caract'#138'res)');
  End;
  MemFree(X.P);
End;

Procedure SetOpt(K, V : String);
Begin
  LockG;
  IniSet(K, V);
  StateDirty := True;
  UnlockG;
End;

Procedure ApplyView;
Begin
  Layout;
  Snapshot;
  UpdateMenus;
  SyncScroll;
  Invalidate;
End;

Procedure DoMenu(Cmd : LongInt);
Var Uid, R : LongInt;
Begin
  Uid := 0;
  If SelOk Then Uid := Rows[SelRow].Uid;
  Case Cmd Of
    CM_OPEN : DoOpen;
    CM_MAGNET : DoMagnet;
    CM_CREATE : DoNewTorrent;
    CM_EXIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_START :
      If Uid <> 0 Then
      Begin
        CmdPut(ckStart, Uid, 0, '', '');
        SoonRefresh;
      End;
    CM_PAUSE :
      If Uid <> 0 Then
      Begin
        CmdPut(ckPause, Uid, 0, '', '');
        SoonRefresh;
      End;
    CM_VERIFY :
      If Uid <> 0 Then
      Begin
        CmdPut(ckVerify, Uid, 0, '', '');
        SoonRefresh;
      End;
    CM_REMOVE :
      If Uid <> 0 Then
        If Ask('Supprimer "' + Rows[SelRow].Name + '" de la liste ?'#13#10 +
               '(les fichiers t'#130'l'#130'charg'#130's sont gard'#130's)', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
        Begin
          CmdPut(ckRemove, Uid, 0, '', '');
          SoonRefresh;
        End;
    CM_REMOVEDEL :
      If Uid <> 0 Then
        If Ask('Supprimer "' + Rows[SelRow].Name + '" ET SES FICHIERS ?'#13#10 +
               'Les fichiers t'#130'l'#130'charg'#130's seront effac'#130's du disque.', MB_YESNO Or MB_ICONWARNING) = MBID_YES Then
        Begin
          CmdPut(ckRemove, Uid, 1, '', '');
          SoonRefresh;
        End;
    CM_PROPS : DoProps;
    CM_COPYMAG : DoCopyMagnet;
    CM_STARTALL, CM_PAUSEALL :
      Begin
        For R := 0 To RowN - 1 Do
          If Cmd = CM_STARTALL Then CmdPut(ckStart, Rows[R].Uid, 0, '', '')
          Else CmdPut(ckPause, Rows[R].Uid, 0, '', '');
        SoonRefresh;
      End;
    CM_DETAILS :
      Begin
        OptDetails := Not OptDetails;
        SetOpt('UiDetails', BStr(OptDetails));
        ApplyView;
      End;
    CM_TOOLBAR :
      Begin
        OptToolbar := Not OptToolbar;
        SetOpt('UiToolbar', BStr(OptToolbar));
        ApplyView;
      End;
    CM_FALL, CM_FDOWN, CM_FDONE, CM_FACTIVE :
      Begin
        OptFilter := Cmd - CM_FALL;
        SetOpt('UiFilter', IStr(OptFilter));
        LTop := 0;
        ApplyView;
      End;
    CM_PREFS : DoPrefs;
    CM_HELP : HelpBox(0);
    CM_HELPKEYS : HelpBox(1);
    CM_HELPPROTO : HelpBox(2);
    CM_ABOUT :
      Info(AppVer + #13#10#13#10 + 'Client BitTorrent pour OS2-Zero, '#130'crit en Pascal.'#13#10 +
           'Fichiers .torrent, liens magnet, trackers HTTP, HTTPS et UDP,'#13#10 +
           'partage et cr'#130'ation de torrents.'#13#10#13#10 + 'Sylvain Maltais - https://www.gladir.com/os2-0');
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure SelectRow(R : LongInt);
Begin
  If RowN = 0 Then Exit;
  If R < 0 Then R := 0;
  If R >= RowN Then R := RowN - 1;
  If R <> SelRow Then DTop := 0;
  SelRow := R;
  SelUid := Rows[R].Uid;
  If SelRow < LTop Then LTop := SelRow;
  If SelRow >= LTop + LRows Then LTop := SelRow - LRows + 1;
  Snapshot;
  UpdateMenus;
  SyncScroll;
  InvRect(0, LT, CW - SbW, LB);
  If OptDetails Then InvRect(0, LB, CW, CH - StH);
End;

Procedure SetTab(K : LongInt);
Begin
  If K < 0 Then K := NTab - 1;
  If K >= NTab Then K := 0;
  CurTab := K;
  DTop := 0;
  Snapshot;
  SyncScroll;
  If CurTab = 4 Then
  Begin
    DTop := MaxI(0, DetN - DRows);
    SyncScroll;
  End;
  InvRect(0, LB, CW, CH - StH);
End;

Procedure ScrollDet(V : LongInt);
Begin
  DTop := V;
  SyncScroll;
  InvRect(0, LB, CW, CH - StH);
End;

Procedure ScrollList(V : LongInt);
Begin
  LTop := V;
  SyncScroll;
  InvRect(0, LT, CW - SbW, LB);
End;

Procedure MouseDown(X, Y, Btn : LongInt; Dbl : Boolean);
Var K, R : LongInt;
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  If (Y < TbH) And (Btn = 1) Then
  Begin
    K := TbAt(X, Y);
    If (K >= 0) And TbEnabled(TbCmd[K]) Then
    Begin
      TbDown := K; TbHot := K;
      Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
      InvRect(0, 0, CW, TbH);
    End;
    Exit;
  End;
  If (Y >= LT + HdrH) And (Y < LB) And (X < CW - SbW) Then
  Begin
    R := LTop + (Y - LT - HdrH) Div RowH;
    If R < RowN Then
    Begin
      SelectRow(R);
      If Dbl And (Btn = 1) Then DoMenu(CM_PROPS);
    End;
    If Btn = 2 Then
    Begin
      MStart;
      If R < RowN Then
      Begin
        If Rows[R].Running Then MItem(CM_PAUSE, '~Suspendre') Else MItem(CM_START, '~D'#130'marrer');
        If Rows[R].HasMeta Then MItem(CM_VERIFY, '~V'#130'rifier les donn'#130'es')
        Else MItemA(CM_VERIFY, '~V'#130'rifier les donn'#130'es', MIA_DISABLED);
        MSep;
        MItem(CM_REMOVE, 'Supprimer de la ~liste');
        MItem(CM_REMOVEDEL, 'Supprimer avec les ~fichiers...');
        MSep;
        MItem(CM_COPYMAG, 'Copier le lien ~magnet');
        MItem(CM_PROPS, '~Propri'#130't'#130's...');
      End
      Else
      Begin
        MItem(CM_OPEN, '~Ouvrir un torrent...');
        MItem(CM_MAGNET, 'Ajouter un lien ~magnet...');
        MItem(CM_CREATE, '~Cr'#130'er un torrent...');
      End;
      Popup(X, Y);
    End;
    Exit;
  End;
  If OptDetails And (Y >= LB + 4) And (Y < LB + 4 + TabH) And (Btn = 1) Then
  Begin
    For K := 0 To NTab - 1 Do
      If (X >= TabX(K)) And (X < TabX(K) + Length(TabName[K]) * ChW + 16) Then SetTab(K);
  End;
End;

Procedure MouseUp(X, Y : LongInt);
Var K : LongInt;
Begin
  If TbDown >= 0 Then
  Begin
    K := TbDown;
    TbDown := -1;
    Dummy := WinSetCapture(HWND_DESKTOP, 0);
    InvRect(0, 0, CW, TbH);
    If (TbAt(X, Y) = K) And TbEnabled(TbCmd[K]) Then DoMenu(TbCmd[K]);
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var K : LongInt; S : String;
Begin
  If TbDown >= 0 Then
  Begin
    K := TbAt(X, Y);
    If (K = TbDown) <> (TbHot = TbDown) Then
    Begin
      If K = TbDown Then TbHot := K Else TbHot := -1;
      InvRect(0, 0, CW, TbH);
    End;
    Exit;
  End;
  S := '';
  If Y < TbH Then
  Begin
    K := TbAt(X, Y);
    If K >= 0 Then S := TbTip(TbCmd[K]);
  End;
  If S <> Hint Then
  Begin
    Hint := S;
    HintT := MsNow;
    InvRect(0, CH - StH, CW, CH);
  End;
End;

Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Var Ctrl, Shift : Boolean; C : Char;
Begin
  KeyDown := True;
  Ctrl := (Fl And KC_CTRL) <> 0;
  Shift := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      PVK_F1 : DoMenu(CM_HELP);
      PVK_F3 : DoMenu(CM_EXIT);
      PVK_F6 : DoMenu(CM_DETAILS);
      PVK_UP : SelectRow(SelRow - 1);
      PVK_DOWN : SelectRow(SelRow + 1);
      PVK_HOME : SelectRow(0);
      PVK_END : SelectRow(RowN - 1);
      PVK_PAGEUP : If OptDetails Then ScrollDet(DTop - (DRows - 1)) Else SelectRow(SelRow - LRows);
      PVK_PAGEDOWN : If OptDetails Then ScrollDet(DTop + (DRows - 1)) Else SelectRow(SelRow + LRows);
      PVK_NEWLINE, PVK_ENTER : DoMenu(CM_PROPS);
      PVK_DELETE : DoMenu(CM_REMOVE);
      PVK_SPACE :
        If SelOk Then
        Begin
          If Rows[SelRow].Running Then DoMenu(CM_PAUSE) Else DoMenu(CM_START);
        End;
      PVK_TAB : If OptDetails Then SetTab(CurTab + 1);
      PVK_BACKTAB : If OptDetails Then SetTab(CurTab - 1);
    Else
      KeyDown := False;
    End;
    If KeyDown Or ((Fl And KC_CHAR) = 0) Then Exit;
    KeyDown := True;
  End;
  If Ctrl And (Ch > 0) Then
  Begin
    C := Chr(Ch Or $20);
    If Ch < 32 Then C := Chr(Ch + 96);
    Case C Of
      'o' : DoMenu(CM_OPEN);
      'u' : DoMenu(CM_MAGNET);
      'n' : DoMenu(CM_CREATE);
    Else
      KeyDown := False;
    End;
  End
  Else KeyDown := False;
  If Shift Then Dummy := 0;
End;

{ ==================================================================== }
{ Minuterie (1 s)                                                       }
{ ==================================================================== }

Procedure TestReport;
Var T, NT, NOk : LongInt; Bad : Boolean; S : String;
Begin
  LockG;
  NT := 0; NOk := 0; Bad := False;
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used And Not Tors[T].Removing Then
    Begin
      Inc(NT);
      If Tors[T].Err <> '' Then Bad := True;
      If SeedMode Then
      Begin
        If Tors[T].SeedDone Then Inc(NOk);
      End
      Else If Tors[T].HasMeta And Tors[T].Complete And Not Tors[T].Checking And Not Tors[T].NeedCheck Then Inc(NOk);
      If MsNow - TestT >= 5000 Then
      Begin
        If Tors[T].HasMeta Then S := PmStr(Tors[T].HaveN * 1000 Div MaxI(1, Tors[T].NPieces)) Else S := '0,0 %';
        ComLog('TORRENT PROGRESSION ' + Copy(Utf8To850(Tors[T].Name, '?'), 1, 40) + ' ' + S + ' ' +
               StateName(TorState(T)) + ' pairs ' + IStr(TorPeersAct(T)) + '/' + IStr(Tors[T].NKnown) +
               ' recu ' + IStr(Tors[T].DownK) + ' Ko envoye ' + IStr(Tors[T].UpK) + ' Ko');
      End;
    End;
  UnlockG;
  If MsNow - TestT >= 5000 Then TestT := MsNow;
  If (NT > 0) And (NOk = NT) And Not TestQuit Then
  Begin
    TestQuit := True;
    ComLog('TORRENT TERMINE');
    If QuitWhenDone Then Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
  End;
  If Bad And Not TestQuit Then
  Begin
    TestQuit := True;
    ComLog('TORRENT ERREUR');
    If QuitWhenDone Then Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
  End;
End;

Procedure OnTimer;
Var S : String; Sq : LongInt;
Begin
  If TestMode Then TestReport;
  If ModalDepth > 0 Then Exit;
  If (Hint <> '') And (MsNow - HintT > 8000) And (TbDown < 0) Then Hint := '';
  Refresh;
  LockG;
  Sq := NoticeSeq; S := Notice;
  UnlockG;
  If Sq <> LastNotice Then
  Begin
    LastNotice := Sq;
    If S <> '' Then
    Begin
      If Copy(S, 1, 14) = 'T'#130'l'#130'chargement' Then SetHint(S)
      Else If Not (TestMode And QuitWhenDone) Then Warn(S)
      Else ComLog('TORRENT AVIS ' + S);
    End;
  End;
  If CrWait And SnCrDone And Not SnCrBusy Then CreateFinished;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Cmd, Fl, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      If LSb <> 0 Then
      Begin
        Layout;
        SyncScroll;
        Invalidate;
      End;
    WM_COMMAND : DoMenu(Lo16(Mp1));
    WM_TIMER : OnTimer;
    WM_VSCROLL :
      Begin
        Cmd := Hi16(Mp2);
        If Lo16(Mp1) = ID_DSB Then
          Case Cmd Of
            SB_LINEUP : ScrollDet(DTop - 1);
            SB_LINEDOWN : ScrollDet(DTop + 1);
            SB_PAGEUP : ScrollDet(DTop - (DRows - 1));
            SB_PAGEDOWN : ScrollDet(DTop + (DRows - 1));
            SB_SLIDERTRACK, SB_SLIDERPOSITION : ScrollDet(S16(Mp2));
          End
        Else
          Case Cmd Of
            SB_LINEUP : ScrollList(LTop - 1);
            SB_LINEDOWN : ScrollList(LTop + 1);
            SB_PAGEUP : ScrollList(LTop - (LRows - 1));
            SB_PAGEDOWN : ScrollList(LTop + (LRows - 1));
            SB_SLIDERTRACK, SB_SLIDERPOSITION : ScrollList(S16(Mp2));
          End;
      End;
    WM_BUTTON1DOWN, WM_BUTTON2DOWN, WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If Msg = WM_BUTTON2DOWN Then MouseDown(X, Y, 2, False) Else MouseDown(X, Y, 1, Msg = WM_BUTTON1DBLCLK);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseUp(X, Y);
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseMove(X, Y);
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And (ModalDepth = 0) And KeyDown(Fl, Lo16(Mp2), Vk) Then MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Var
  ClItems : Array[0..7] Of TLStr;
  ClN, ClPort, ClPiece : LongInt;
  ClCreate, ClOut, ClComment : String;
  ClTrk : Array[0..7] Of String;
  ClNTrk : LongInt;
  ClPrivate : Boolean;

Procedure ParseCmdLine;
Var P, K, N : LongInt; L : TLStr; Q : Boolean; S, U : String;
Begin
  ClN := 0; ClPort := 0; ClPiece := 0; ClNTrk := 0; ClPrivate := False;
  ClCreate := ''; ClOut := ''; ClComment := ''; CmdDir := '';
  P := KGetCmdLine;
  If P = 0 Then Exit;
  K := 0; N := 0;
  While PByt(P + K)^ <> 0 Do
  Begin
    While (PByt(P + K)^ = 32) Or (PByt(P + K)^ = 9) Do Inc(K);
    If PByt(P + K)^ = 0 Then Break;
    L.L := 0; Q := False;
    While PByt(P + K)^ <> 0 Do
    Begin
      If PByt(P + K)^ = 34 Then Q := Not Q
      Else If (PByt(P + K)^ = 32) And Not Q Then Break
      Else If L.L < 2047 Then
      Begin
        L.C[L.L] := PByt(P + K)^;
        Inc(L.L);
      End;
      Inc(K);
    End;
    Inc(N);
    If N = 1 Then Continue;            { le nom du programme }
    S := LHead(L, 255);
    U := UpS(S);
    If Copy(U, 1, 5) = '/DIR:' Then CmdDir := DirSlash(Copy(S, 6, 255))
    Else If Copy(U, 1, 6) = '/PORT:' Then ClPort := SInt(Copy(S, 7, 6), 0)
    Else If U = '/TEST' Then TestMode := True
    Else If U = '/QUIT' Then QuitWhenDone := True
    Else If U = '/SEED' Then SeedMode := True
    Else If Copy(U, 1, 8) = '/CREATE:' Then ClCreate := Copy(S, 9, 255)
    Else If (Copy(U, 1, 9) = '/TRACKER:') And (ClNTrk < 8) Then
    Begin
      ClTrk[ClNTrk] := Copy(S, 10, 255);
      Inc(ClNTrk);
    End
    Else If Copy(U, 1, 5) = '/OUT:' Then ClOut := Copy(S, 6, 255)
    Else If Copy(U, 1, 9) = '/COMMENT:' Then ClComment := Copy(S, 10, 255)
    Else If U = '/PRIVATE' Then ClPrivate := True
    Else If Copy(U, 1, 7) = '/PIECE:' Then ClPiece := SInt(Copy(S, 8, 9), 0)
    Else If (S <> '') And (S[1] <> '/') And (ClN < 8) Then
    Begin
      ClItems[ClN] := L;
      Inc(ClN);
    End;
  End;
End;

Procedure QueueCmdLine;
Var K : LongInt; D : String;
Begin
  If CmdDir <> '' Then D := CmdDir Else D := '';
  For K := 0 To ClN - 1 Do
  Begin
    If LowS(LHead(ClItems[K], 7)) = 'magnet:' Then CmdMagnet(ClItems[K], D)
    Else CmdPut(ckAddFile, 0, 1, LHead(ClItems[K], 255), D);
  End;
  If ClCreate <> '' Then
  Begin
    LockG;
    Cr.Src := ClCreate;
    Cr.OutF := ClOut;
    If Cr.OutF = '' Then Cr.OutF := ClCreate + '.torrent';
    Cr.Comment := ClComment;
    For K := 0 To ClNTrk - 1 Do Cr.Trk[K] := ClTrk[K];
    Cr.NTr := ClNTrk;
    Cr.PieceK := ClPiece;
    Cr.Private := ClPrivate;
    Cr.Seed := SeedMode;
    Cr.Done := False;
    UnlockG;
    CmdPut(ckCreate, 0, 0, '', '');
    CrWait := True;
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, Fw, Fh, T0 : LongInt;
  NetOk : Boolean;

BEGIN
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; MainWnd := 0; MenuBar := 0; PopH := 0; LSb := 0; DSb := 0;
  TbDown := -1; TbHot := -1; ModalDepth := 0;
  RowN := 0; LTop := 0; SelUid := 0; SelRow := -1; DetN := 0; DTop := 0; CurTab := 0;
  Hint := ''; HintT := 0; CrWait := False; FbLast := '';
  LastNotice := 0; TestQuit := False; TestT := 0;
  ConsoleMode := False; TestMode := False; QuitWhenDone := False; SeedMode := False;
  CfPort := 6881; CfPeers := 30; CfDlLim := 0; CfUlLim := 0; CfRatio := 200;
  ParseCmdLine;
  SemInit;
  If Not EngineInit Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('M'#130'moire insuffisante pour le Client Torrent.'),
                           Z2(AppName), 0, MB_OK Or MB_ICONERROR);
    Dummy := DosExit(1, 1);
  End;
  NetOk := NetInit;
  { dossier des reglages : C:\TORRENT\, sinon D:\TORRENT\ (CD en direct) }
  AppDir := 'C:\TORRENT\';
  If Not DirWritable(AppDir) Then
  Begin
    AppDir := 'D:\TORRENT\';
    If Not DirWritable(AppDir) Then AppDir := '';
  End;
  If AppDir <> '' Then IniName := AppDir + 'TORRENT.INI' Else IniName := '';
  CfDir := 'C:\TORRENTS\';
  If Not DirWritable(CfDir) Then
  Begin
    CfDir := 'D:\TORRENTS\';
    If Not DirWritable(CfDir) Then CfDir := 'C:\TORRENTS\';
  End;
  If TestMode Then
  Begin
    ComLog('TORRENT ' + AppVer);
    Dummy := Ord(SelfTest);
  End;
  LoadState;
  If ClPort > 0 Then CfPort := ClPort;
  OptDetails := IniGet('UiDetails', '1') = '1';
  OptToolbar := IniGet('UiToolbar', '1') = '1';
  OptFilter := SInt(IniGet('UiFilter', '0'), 0);
  If (OptFilter < 0) Or (OptFilter > 3) Then OptFilter := 0;
  If Not StartThreads Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('Impossible de cr'#130'er les fils d''ex'#130'cution.'),
                           Z2(AppName), 0, MB_OK Or MB_ICONERROR);
    Dummy := DosExit(1, 1);
  End;
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('TorMain'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('TorDlg'), LongInt(@DlgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TorFDlg'), LongInt(@FbProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('TorHelp'), LongInt(@HlProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'TorMain');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  LSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                         ID_LSB, 0, 0);
  DSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                         ID_DSB, 0, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 720); Fh := MinI(Sh, 520);
  If Sw > 640 Then Fh := MinI(Sh - 40, 520);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  Snapshot;
  UpdateMenus;
  SyncScroll;
  Dummy := WinStartTimer(Hab, MainWnd, 1, 1000);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  T0 := MsNow;
  Repeat
    Dummy := DosSleep(20);
  Until NetUp Or (MsNow - T0 > 3000);
  QueueCmdLine;
  If Not NetOk Then
  Begin
    If TestMode Then ComLog('TORRENT RESEAU ABSENT');
    If Not QuitWhenDone Then Warn('R'#130'seau absent (TCP/IP n''est pas configur'#130') : aucun pair ne sera joint.');
  End;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, MainWnd, 1);
  CmdPut(ckQuit, 0, 0, '', '');
  T0 := MsNow;
  Repeat
    Dummy := DosSleep(50);
  Until NetDone Or (MsNow - T0 > 8000);
  If TestMode Then ComLog('TORRENT FIN');
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
  Dummy := DosExit(1, 0);
END.
{$ENDIF}
{ ==================================================================== }
{ Programme principal sous Linux (essais) : interface console           }
{ ==================================================================== }

{$IFNDEF OS2PC}
Var
  ArgDir, ArgCreate, ArgOut, ArgComment : String;
  ArgTrk : Array[0..7] Of String;
  NArgTrk, ArgPiece, ArgTimeout, NItems, K, T, Code, T0, LastP, NT, NOk : LongInt;
  ArgPrivate, ArgSelf, Bad : Boolean;
  Items : Array[0..15] Of TLStr;
  L : TLStr;
  S, U : String;
  Pc : PChar;

Procedure Con(S : String);
Begin
  WriteLn(C850U(S));
  Flush(Output);
End;

Function LHead(Var X : TLStr; N : LongInt) : String;
Var I : LongInt; R : String;
Begin
  R := '';
  For I := 0 To MinI(X.L, N) - 1 Do R := R + Chr(X.C[I]);
  LHead := R;
End;

Function TorLine(T : LongInt) : String;
Var S : String; Pm : LongInt;
Begin
  S := Copy(Utf8To850(Tors[T].Name, '?'), 1, 28);
  If Tors[T].HasMeta Then
  Begin
    If Tors[T].Checking Then Pm := Tors[T].CheckPos * 1000 Div MaxI(1, Tors[T].NPieces)
    Else Pm := Tors[T].HaveN * 1000 Div MaxI(1, Tors[T].NPieces);
  End
  Else Pm := 0;
  S := S + ' | ' + StateName(TorState(T)) + ' | ' + PmStr(Pm) + ' | pairs ' + IStr(TorPeersAct(T)) + '/' + IStr(Tors[T].NKnown) +
       ' | re' + #135 + 'u ' + RateStr(Tors[T].DlRate) + ' | envoy' + #130 + ' ' + RateStr(Tors[T].UlRate) +
       ' | ratio ' + RatioStr(RatioOf(T)) + ' | total re'#135'u ' + IStr(Tors[T].DownK) + ' Ko, envoy'#130' ' + IStr(Tors[T].UpK) + ' Ko';
  If Tors[T].Err <> '' Then S := S + ' | ' + Tors[T].Err;
  TorLine := S;
End;

Begin
  ConsoleMode := True;
  CfDir := '.' + PathSep; CfPort := 6881; CfPeers := 30; CfDlLim := 0; CfUlLim := 0; CfRatio := 0;
  AppDir := ''; IniName := '';
  ArgDir := ''; ArgCreate := ''; ArgOut := ''; ArgComment := '';
  NArgTrk := 0; ArgPiece := 0; ArgTimeout := 0; NItems := 0;
  ArgPrivate := False; ArgSelf := False; SeedMode := False;
  For K := 1 To argc - 1 Do
  Begin
    Pc := argv[K];
    L.L := 0;
    While (Pc[L.L] <> #0) And (L.L < 2047) Do
    Begin
      L.C[L.L] := Ord(Pc[L.L]);
      Inc(L.L);
    End;
    S := LHead(L, 255);
    U := UpS(S);
    If Copy(U, 1, 5) = '/DIR:' Then ArgDir := Copy(S, 6, 255)
    Else If Copy(U, 1, 6) = '/PORT:' Then CfPort := SInt(Copy(S, 7, 6), 6881)
    Else If Copy(U, 1, 7) = '/PEERS:' Then CfPeers := SInt(Copy(S, 8, 6), 30)
    Else If U = '/SEED' Then SeedMode := True
    Else If Copy(U, 1, 7) = '/RATIO:' Then CfRatio := ParseRatio(Copy(S, 8, 20))
    Else If Copy(U, 1, 9) = '/TIMEOUT:' Then ArgTimeout := SInt(Copy(S, 10, 9), 0)
    Else If Copy(U, 1, 7) = '/DLLIM:' Then CfDlLim := SInt(Copy(S, 8, 9), 0)
    Else If Copy(U, 1, 7) = '/ULLIM:' Then CfUlLim := SInt(Copy(S, 8, 9), 0)
    Else If Copy(U, 1, 8) = '/CREATE:' Then ArgCreate := Copy(S, 9, 255)
    Else If (Copy(U, 1, 9) = '/TRACKER:') And (NArgTrk < 8) Then
    Begin
      ArgTrk[NArgTrk] := Copy(S, 10, 255);
      Inc(NArgTrk);
    End
    Else If Copy(U, 1, 5) = '/OUT:' Then ArgOut := Copy(S, 6, 255)
    Else If Copy(U, 1, 9) = '/COMMENT:' Then ArgComment := Copy(S, 10, 255)
    Else If U = '/PRIVATE' Then ArgPrivate := True
    Else If Copy(U, 1, 7) = '/PIECE:' Then ArgPiece := SInt(Copy(S, 8, 9), 0)
    Else If U = '/SELFTEST' Then ArgSelf := True
    Else If (S <> '') And (S[1] <> '/') And (NItems < 16) Then
    Begin
      Items[NItems] := L;
      Inc(NItems);
    End
    Else
    Begin
      Con('Option inconnue : ' + S);
      Halt(3);
    End;
  End;
  If ArgSelf Then
  Begin
    If SelfTest Then Halt(0) Else Halt(1);
  End;
  If (NItems = 0) And (ArgCreate = '') Then
  Begin
    Con(AppVer);
    Con('Usage : torrent fichier.torrent|"magnet:?..." [/DIR:dossier] [/PORT:n] [/SEED] [/RATIO:r] [/TIMEOUT:s]');
    Con('        torrent /CREATE:chemin /TRACKER:url [/TRACKER:url2] /OUT:x.torrent [/COMMENT:t] [/PRIVATE] [/PIECE:Ko] [/SEED]');
    Con('        torrent /SELFTEST');
    Halt(3);
  End;
  If ArgDir <> '' Then CfDir := ArgDir;
  If CfDir[Length(CfDir)] <> PathSep Then CfDir := CfDir + PathSep;
  If Not NetInit Or Not EngineInit Then
  Begin
    Con('Initialisation impossible');
    Halt(4);
  End;
  SemInit;
  If Not StartThreads Then
  Begin
    Con('Fils d''ex'#130'cution impossibles');
    Halt(4);
  End;
  T0 := MsNow;
  Repeat
    Snooze(20);
  Until NetUp Or (MsNow - T0 > 5000);
  If ArgCreate <> '' Then
  Begin
    LockG;
    Cr.Src := ArgCreate;
    Cr.OutF := ArgOut;
    If Cr.OutF = '' Then Cr.OutF := ArgCreate + '.torrent';
    Cr.Comment := ArgComment;
    For K := 0 To NArgTrk - 1 Do Cr.Trk[K] := ArgTrk[K];
    Cr.NTr := NArgTrk;
    Cr.PieceK := ArgPiece;
    Cr.Private := ArgPrivate;
    Cr.Seed := SeedMode;
    UnlockG;
    CmdPut(ckCreate, 0, 0, '', '');
    Repeat
      Snooze(100);
      LockG;
      Bad := Cr.Done;
      UnlockG;
    Until Bad;
    If Not Cr.Ok Then
    Begin
      Con('Erreur : ' + Cr.Msg);
      Halt(1);
    End;
    Con('Torrent cr'#130#130' : ' + Cr.OutF + ' : ' + Cr.Msg);
    If Not SeedMode Then
    Begin
      CmdPut(ckQuit, 0, 0, '', '');
      T0 := MsNow;
      Repeat Snooze(50) Until NetDone Or (MsNow - T0 > 8000);
      Halt(0);
    End;
  End;
  For K := 0 To NItems - 1 Do
  Begin
    S := LowS(LHead(Items[K], 7));
    If S = 'magnet:' Then CmdMagnet(Items[K], CfDir)
    Else CmdPut(ckAddFile, 0, 1, LHead(Items[K], 255), CfDir);
  End;
  T0 := MsNow; LastP := 0; Code := -1;
  Repeat
    Snooze(200);
    LockG;
    If Notice <> '' Then
    Begin
      Con('* ' + Notice);
      Notice := '';
    End;
    NT := 0; NOk := 0; Bad := False;
    For T := 0 To MaxTor - 1 Do
      If Tors[T].Used And Not Tors[T].Removing Then
      Begin
        Inc(NT);
        If Tors[T].Err <> '' Then Bad := True;
        If SeedMode Then
        Begin
          If Tors[T].SeedDone Then Inc(NOk);
        End
        Else If Tors[T].HasMeta And Tors[T].Complete And Not Tors[T].Checking And Not Tors[T].NeedCheck Then Inc(NOk);
      End;
    If MsNow - LastP >= 2000 Then
    Begin
      LastP := MsNow;
      For T := 0 To MaxTor - 1 Do
        If Tors[T].Used Then Con('[' + ClockStr + '] ' + TorLine(T));
    End;
    UnlockG;
    If Bad Then Code := 1
    Else If (NT > 0) And (NOk = NT) Then Code := 0
    Else If (NT = 0) And (MsNow - T0 > 3000) Then Code := 1
    Else If (ArgTimeout > 0) And (MsNow - T0 > ArgTimeout * 1000) Then Code := 2;
  Until Code >= 0;
  LockG;
  For T := 0 To MaxTor - 1 Do
    If Tors[T].Used Then Con('Fin : ' + TorLine(T));
  UnlockG;
  If Code = 0 Then Con('Termin'#130'.')
  Else If Code = 2 Then Con('D'#130'lai d'#130'pass'#130'.')
  Else Con('Erreur.');
  CmdPut(ckQuit, 0, 0, '', '');
  T0 := MsNow;
  Repeat Snooze(50) Until NetDone Or (MsNow - T0 > 10000);
  Halt(Code);
End.
{$ENDIF}
