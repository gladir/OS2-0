{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: GITSRV - Serveur Git d'OS2-Zero : depots Git nus servis
                aux clients git (git clone, fetch, pull, push) par le
                protocole git:// (port 9418) et par le protocole "smart
                HTTP" de git (port 8080), comptes et mots de passe pour
                l'envoi (push), fenetre de Presentation Manager.
}

Program GitSrv;

{$R-,S-,I-}

{ Compilation : OS2PC GITSRV.PAS GITSRV.EXE

  Serveur Git d'OS2-Zero (dossier Outils reseau du bureau). Tout le code
  est ici : protocole de git (lignes pkt-line, annonce des references,
  negociation, paquets d'objets), objets et packs de git (SHA-1, zlib,
  deltas, index v2), protocole HTTP, comptes et fenetre de PM.

    GITSRV                fenetre du serveur (menus deroulants d'OS/2) ;
    GITSRV /START         la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS/2 ; le programme attend alors le bureau) ;
    GITSRV /MIN           fenetre reduite (avec /START) ;
    GITSRV /PORT:n        port du protocole git:// (9418), pour cette fois ;
    GITSRV /HTTPPORT:n    port HTTP (8080), pour cette fois ;
    GITSRV /ROOT:dossier  dossier des depots (C:\GIT), pour cette fois ;
    GITSRV /NEWREPO:nom   cree le depot nu nom.git puis quitte ;
    GITSRV /DELREPO:nom   supprime le depot nom.git puis quitte ;
    GITSRV /LIST          liste des depots (branches, etiquettes) ;
    GITSRV /ADDUSER:nom /PASSWORD:motdepasse
                          cree ou change un compte (envoi) puis quitte ;
    GITSRV /DELUSER:nom   supprime un compte puis quitte ;
    GITSRV /SELFTEST      verifie SHA-1, SHA-256, PBKDF2, zlib et deltas ;
    GITSRV /STATUS        (ou -STATUS, --status ; demande 299) : un GITSRV
                          est-il en cours, et sert-il les depots ? Texte
                          sur la sortie (PID, ports git:// et HTTP sondes,
                          depuis quand, connexion en cours, compteurs,
                          depots servis, comptes, version) et code de
                          sortie : 0 en service, 1 en cours sans service,
                          2 pas en cours (voir "GITSRV /STATUS" plus bas) ;
    GITSRV /STOP          arrete le GITSRV en cours (serveur et fenetre) :
                          0 arrete, 1 pas arrete en 15 s, 2 pas en cours ;
    GITSRV /?             aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est une tache (fil) du programme et s'arrete avec lui. Pour l'avoir des
  le demarrage d'OS/2, la ligne RUN=C:\GITSRV.EXE /START /MIN est ajoutee
  a CONFIG.SYS (Options -> Demarrer avec OS/2), et retiree de meme.

  Depots : des depots nus ("bare"), au format de git, un dossier nom.git
  par depot dans la racine (C:\GIT par defaut, D:\GIT si C: est en
  lecture seule, comme le CD en direct) : HEAD, config, description,
  refs\heads, refs\tags, packed-refs, objects\pack\pack-*.pack et .idx,
  objets libres objects\xx\... Les references envoyees sont ecrites dans
  packed-refs (le systeme de fichiers du CD rend les noms 8.3 en
  majuscules : refs\HEADS\MAIN) et le vrai nom du depot est garde dans
  son config ([gitsrv] name). Un depot cree ici est lu par le git
  d'origine (git clone C:\GIT\nom.git, git fsck),
  et un depot nu fait par git peut etre copie dans la racine.

  Protocoles (version 0 de git ; un client qui demande la version 2 recoit
  la version 0, comme d'un ancien serveur, et la suit) :
    - git:// (port 9418) : demande "git-upload-pack /nom.git\0host=..\0" ;
      git-upload-pack (clone, fetch, pull, ls-remote) ; git-receive-pack
      (push) seulement si Options -> Envoi anonyme par git:// est coche :
      git:// n'a pas d'authentification (refus "ERR" sinon) ;
    - smart HTTP (port 8080) : GET /nom.git/info/refs?service=git-upload-
      pack ou git-receive-pack, puis POST /nom.git/git-upload-pack ou
      /nom.git/git-receive-pack ; corps de requete avec Content-Length
      ou en morceaux (chunked), compresse par gzip ou non ; GET / donne
      une page HTML avec la liste des depots et la commande git clone ;
    - lecture : anonyme si Options -> Lecture anonyme est coche (defaut),
      sinon compte et mot de passe (HTTP seulement ; git:// refuse alors) ;
    - envoi (push) : par HTTP, compte et mot de passe (authentification
      Basic, 401 sinon) ; les mots de passe ne sont jamais enregistres :
      GITSRV.USR garde un PBKDF2-HMAC-SHA-256 sale (20000 tours), compare
      en temps constant ; un nom inconnu coute le meme calcul ; un compte
      verifie est garde 5 minutes en memoire (empreinte salee, jamais le
      mot de passe) pour ne pas refaire le calcul a chaque requete ;
      verrouillage d'une adresse apres 5 echecs (5 minutes) ; le journal
      ne contient jamais de mot de passe ni d'en-tete Authorization.

  git-upload-pack : annonce des references (HEAD et symref=HEAD:..., refs/
  heads, refs/tags et leur ligne "^(accolades)" pour les etiquettes annotees), demandes
  "want", negociation "have" / ACK / NAK, multi_ack_detailed (avec ou sans
  etat : git:// ou HTTP), puis un pack fait a la volee : objets atteints
  depuis les "want" moins ceux de l'historique commun, sans deltas,
  compresses par zlib, envoyes par side-band-64k (progression sur la
  bande 2) ou tels quels.

  git-receive-pack : commandes "ancien nouveau reference" (creation,
  avance, forcage, suppression), pack recu (OFS_DELTA et REF_DELTA, base
  dans le depot permise), verifie (en-tete, tailles, empreinte SHA-1 de
  fin), objets resolus et haches, index v2 ecrit (pack-<sha>.idx a cote
  de pack-<sha>.pack), references mises a jour, rapport report-status
  ("unpack ok", "ok ref" ou "ng ref raison"). Le premier envoi dans un
  depot vide fait pointer HEAD sur la branche envoyee si la branche par
  defaut n'existe pas.

  Une connexion a la fois (les clients git n'ouvrent qu'une connexion
  par requete) ; le travail long (zlib, SHA-1, PBKDF2) cede le processeur
  regulierement : les programmes de PM ne sont pas preemptes.

  Fichiers : C:\GITSRV\GITSRV.CFG (reglages), GITSRV.USR (comptes),
  GITSRV.LOG (journal) ; D:\GITSRV si C: n'est pas accessible en ecriture.

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre) : fpc -Mtp -O1 -ogitsrv APPS/GITSRV.PAS. }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefGitPort = 9418;
  DefHttpPort = 8080;
  MaxUsers = 32;
  MaxIpTrack = 32;
  MaxRepos = 64;
  Crlf = #13#10;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TOid = Array[0..19] Of Byte;         { empreinte SHA-1 d'un objet }
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  { tampon d'octets qui grandit }
  TBuf = Record
    P : PBytes;
    N, Cap : LongInt;
  End;

Var
  Dummy : LongInt;
  OidZero : TOid;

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
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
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

Type
  TZPath = Array[0..299] Of Byte;

{ chemin ASCIIZ dans un tampon de l'appelant (sur sa pile) : les deux
  fils du programme (fenetre et serveur) peuvent ouvrir des fichiers en
  meme temps }
Function ZP(Const S : String; Var B : TZPath) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
  ZP := LongInt(@B);
End;

Function PeekB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekB := P^[0];
End;
{$ENDIF}

{ decalage logique a droite (0 <= N <= 31), identique sous les deux cibles }
Function Sr(X, N : LongInt) : LongInt;
Begin
  If N = 0 Then Sr := X
  Else Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));
End;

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

{ le travail long (zlib, SHA-1, PBKDF2) cede le processeur au bureau
  toutes les 30 ms : le noyau ne preempte pas un programme de PM }
Var
  BrWork, BrTick : LongInt;

Procedure Breathe(W : LongInt);
Var T : LongInt;
Begin
  BrWork := BrWork + W;
  If BrWork < 16384 Then Exit;
  BrWork := 0;
  T := PTicks;
  If (T - BrTick >= 30) Or (T < BrTick) Then
  Begin
    {$IFDEF OS2PC}
    Dummy := DosSleep(0);
    {$ENDIF}
    BrTick := PTicks;
  End;
End;

Function PEnv(Name : String) : String;
{$IFDEF OS2PC}
Var P, K : LongInt; S : String; Zb : TZPath;
Begin
  P := 0; S := '';
  If DosScanEnv(ZP(Name, Zb), LongInt(@P)) = 0 Then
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

{$IFNDEF OS2PC}
Function LxPath(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  LxPath := S;
End;
{$ENDIF}

Function POpenRead(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt; Zb : TZPath;
Begin
  H := 0; A := 0;
  POpenRead := DosOpen(ZP(Name, Zb), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;
{$ELSE}
Begin
  H := fpOpen(LxPath(Name), O_RDONLY);
  POpenRead := H >= 0;
End;
{$ENDIF}

Function POpenWrite(Name : String; Append : Boolean; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A, P : LongInt; Zb : TZPath;
Begin
  H := 0; A := 0;
  If Append Then
  Begin
    If DosOpen(ZP(Name, Zb), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then
    Begin
      POpenWrite := False;
      Exit;
    End;
    P := 0;
    Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
    POpenWrite := True;
  End
  Else POpenWrite := DosOpen(ZP(Name, Zb), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;
{$ELSE}
Begin
  If Append Then H := fpOpen(LxPath(Name), O_WRONLY Or O_CREAT Or O_APPEND, 420)
  Else H := fpOpen(LxPath(Name), O_WRONLY Or O_CREAT Or O_TRUNC, 420);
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

{ lecture a une position du fichier }
Function PReadAt(H, Pos : LongInt; P : PBytes; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosSetFilePtr(H, Pos, 0, LongInt(@A)) <> 0 Then
  Begin
    PReadAt := -1;
    Exit;
  End;
  PReadAt := PRead(H, P, N);
End;
{$ELSE}
Begin
  If fpLSeek(H, Pos, Seek_Set) < 0 Then
  Begin
    PReadAt := -1;
    Exit;
  End;
  PReadAt := fpRead(H, P^, N);
End;
{$ENDIF}

Function PFileSize(H : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosSetFilePtr(H, 0, 2, LongInt(@A)) <> 0 Then A := -1;
  PFileSize := A;
End;
{$ELSE}
Begin
  PFileSize := fpLSeek(H, 0, Seek_End);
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
Var B : Array[0..63] Of Byte; Zb : TZPath;
Begin
  PIsDir := False;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  If DosQueryPathInfo(ZP(Name, Zb), 1, LongInt(@B), 24) <> 0 Then Exit;
  PIsDir := (B[20] And $10) <> 0;
End;
{$ELSE}
Var St : Stat;
Begin
  PIsDir := (fpStat(LxPath(Name), St) = 0) And fpS_ISDIR(St.st_mode);
End;
{$ENDIF}

Function PIsFile(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; Zb : TZPath;
Begin
  PIsFile := False;
  If DosQueryPathInfo(ZP(Name, Zb), 1, LongInt(@B), 24) <> 0 Then Exit;
  PIsFile := (B[20] And $10) = 0;
End;
{$ELSE}
Var St : Stat;
Begin
  PIsFile := (fpStat(LxPath(Name), St) = 0) And fpS_ISREG(St.st_mode);
End;
{$ENDIF}

Procedure PMkDir(Name : String);
{$IFDEF OS2PC}
Var Zb : TZPath;
Begin
  Dummy := DosCreateDir(ZP(Name, Zb), 0);
End;
{$ELSE}
Begin
  fpMkDir(LxPath(Name), 493);
End;
{$ENDIF}

Function PRmDir(Name : String) : Boolean;
{$IFDEF OS2PC}
Var Zb : TZPath;
Begin
  PRmDir := DosDeleteDir(ZP(Name, Zb)) = 0;
End;
{$ELSE}
Begin
  PRmDir := fpRmDir(LxPath(Name)) = 0;
End;
{$ENDIF}

Function PDelete(Name : String) : Boolean;
{$IFDEF OS2PC}
Var Zb : TZPath;
Begin
  PDelete := DosDelete(ZP(Name, Zb)) = 0;
End;
{$ELSE}
Begin
  PDelete := fpUnlink(LxPath(Name)) = 0;
End;
{$ENDIF}

{ renomme A en B (B remplace s'il existe) }
Function PRename(A, B : String) : Boolean;
{$IFDEF OS2PC}
Var Za, Zb : TZPath;
Begin
  Dummy := DosDelete(ZP(B, Zb));
  PRename := DosMove(ZP(A, Za), ZP(B, Zb)) = 0;
End;
{$ELSE}
Begin
  PRename := fpRename(LxPath(A), LxPath(B)) = 0;
End;
{$ENDIF}

{ contenu d'un dossier : PDirFirst puis PDirNext tant que vrai ; Nm,
  IsDir ; PDirClose }
Type
  TDirScan = Record
    {$IFDEF OS2PC}
    H, N : LongInt;
    B : Array[0..299] Of Byte;
    {$ELSE}
    SR : SearchRec;
    {$ENDIF}
    Nm : String;
    IsDir : Boolean;
  End;

Procedure DirFill(Var D : TDirScan);
{$IFDEF OS2PC}
Var K : LongInt;
Begin
  D.Nm := '';
  For K := 0 To D.B[28] - 1 Do D.Nm := D.Nm + Chr(D.B[29 + K]);
  D.IsDir := (D.B[24] And $10) <> 0;
End;
{$ELSE}
Begin
  D.Nm := D.SR.Name;
  D.IsDir := (D.SR.Attr And Directory) <> 0;
End;
{$ENDIF}

Function PDirNext(Var D : TDirScan) : Boolean; Forward;

Function PDirFirst(Dir : String; Var D : TDirScan) : Boolean;
{$IFDEF OS2PC}
Var Zb : TZPath;
Begin
  D.H := -1; D.N := 1;
  PDirFirst := False;
  If (DosFindFirst(ZP(Dir + '\*', Zb), LongInt(@D.H), $37, LongInt(@D.B), 300, LongInt(@D.N), 1) <> 0) Or (D.N < 1) Then
  Begin
    D.H := -1;
    Exit;
  End;
  DirFill(D);
  If (D.Nm = '.') Or (D.Nm = '..') Then PDirFirst := PDirNext(D) Else PDirFirst := True;
End;
{$ELSE}
Begin
  PDirFirst := False;
  FindFirst(LxPath(Dir) + '/*', AnyFile, D.SR);
  If DosError <> 0 Then Exit;
  DirFill(D);
  If (D.Nm = '.') Or (D.Nm = '..') Then PDirFirst := PDirNext(D) Else PDirFirst := True;
End;
{$ENDIF}

Function PDirNext(Var D : TDirScan) : Boolean;
Begin
  PDirNext := False;
  Repeat
    {$IFDEF OS2PC}
    D.N := 1;
    If (D.H = -1) Or (DosFindNext(D.H, LongInt(@D.B), 300, LongInt(@D.N)) <> 0) Or (D.N < 1) Then Exit;
    {$ELSE}
    FindNext(D.SR);
    If DosError <> 0 Then Exit;
    {$ENDIF}
    DirFill(D);
  Until (D.Nm <> '.') And (D.Nm <> '..');
  PDirNext := True;
End;

Procedure PDirClose(Var D : TDirScan);
Begin
  {$IFDEF OS2PC}
  If D.H <> -1 Then Dummy := DosFindClose(D.H);
  D.H := -1;
  {$ELSE}
  FindClose(D.SR);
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

{ attendre que l'une des deux sockets d'ecoute A ou B (-1 : absente) ait
  une connexion ; rend 1 (A), 2 (B), 3 (les deux) ou 0 }
Function PWait2(A, B, Ms : LongInt) : LongInt;
Var M : Array[0..31] Of LongInt; K, N, R : LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt;
{$ELSE}
    Tv : TTimeVal;
{$ENDIF}
Begin
  PWait2 := 0;
  If (A >= 1024) Or (B >= 1024) Or ((A < 0) And (B < 0)) Then Exit;
  For K := 0 To 31 Do M[K] := 0;
  If A >= 0 Then M[A Shr 5] := M[A Shr 5] Or (1 Shl (A And 31));
  If B >= 0 Then M[B Shr 5] := M[B Shr 5] Or (1 Shl (B And 31));
  If A > B Then N := A + 1 Else N := B + 1;
  {$IFDEF OS2PC}
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  K := SockSelect(N, LongInt(@M), 0, 0, LongInt(@Tv));
  {$ELSE}
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  K := fpSelect(N, @M, Nil, Nil, @Tv);
  {$ENDIF}
  R := 0;
  If K > 0 Then
  Begin
    If (A >= 0) And ((M[A Shr 5] And (1 Shl (A And 31))) <> 0) Then R := R Or 1;
    If (B >= 0) And ((M[B Shr 5] And (1 Shl (B And 31))) <> 0) Then R := R Or 2;
  End;
  PWait2 := R;
End;

{ connexion TCP a Ip:Port (GITSRV /STATUS : 127.0.0.1) ; rend la socket
  (non bloquante une fois connectee) ou -1 (Refus : connexion refusee,
  sinon delai depasse ou erreur) ; meme fonction que dans SSHSRV }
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

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

{ Copy sans s'arreter aux octets nuls : avec OS2PC, Copy ne voit la
  chaine que jusqu'a son premier octet nul (Copy('a'#0'bc', 3, 2) rend
  '') ; or les capacites de Git suivent justement un \0 }
Function SubStr(Const S : String; I, N : LongInt) : String;
Var R : String; L : LongInt;
Begin
  If I < 1 Then I := 1;
  L := Length(S) - I + 1;
  If N < L Then L := N;
  If L < 0 Then L := 0;
  If L > 0 Then Move(S[I], R[1], L);
  R[0] := Chr(L);
  SubStr := R;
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
  IpStr := IStr(Sr(V, 24) And 255) + '.' + IStr((V Shr 16) And 255) + '.' + IStr((V Shr 8) And 255) + '.' +
           IStr(V And 255);
End;

Const
  HexD : String[16] = '0123456789abcdef';

Function HexB(V : LongInt) : String;
Begin
  HexB := HexD[((V Shr 4) And 15) + 1] + HexD[(V And 15) + 1];
End;

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (C >= 'a') And (C <= 'f') Then HexVal := Ord(C) - 87
  Else If (C >= 'A') And (C <= 'F') Then HexVal := Ord(C) - 55
  Else HexVal := -1;
End;

Function HexOf(P : PBytes; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do S := S + HexB(P^[K]);
  HexOf := S;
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

Function OidHex(Const H : TOid) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To 19 Do S := S + HexB(H[I]);
  OidHex := S;
End;

{ 40 chiffres hexadecimaux (minuscules ou majuscules) -> empreinte }
Function OidParse(Const S : String; Var H : TOid) : Boolean;
Var I, A, B : LongInt;
Begin
  OidParse := False;
  If Length(S) < 40 Then Exit;
  For I := 0 To 19 Do
  Begin
    A := HexVal(S[I * 2 + 1]); B := HexVal(S[I * 2 + 2]);
    If (A < 0) Or (B < 0) Then Exit;
    H[I] := A * 16 + B;
  End;
  OidParse := True;
End;

Function OidEq(Const A, B : TOid) : Boolean;
Var I : LongInt;
Begin
  OidEq := False;
  For I := 0 To 19 Do If A[I] <> B[I] Then Exit;
  OidEq := True;
End;

Function OidIsZero(Const A : TOid) : Boolean;
Begin
  OidIsZero := OidEq(A, OidZero);
End;

{ -1, 0, 1 (ordre des octets) }
Function OidCmpP(Const A : TOid; P : PBytes; O : LongInt) : LongInt;
Var I : LongInt;
Begin
  OidCmpP := 0;
  For I := 0 To 19 Do
    If A[I] <> P^[O + I] Then
    Begin
      If A[I] < P^[O + I] Then OidCmpP := -1 Else OidCmpP := 1;
      Exit;
    End;
End;

Procedure OidFrom(P : PBytes; O : LongInt; Var H : TOid);
Var I : LongInt;
Begin
  For I := 0 To 19 Do H[I] := P^[O + I];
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

Function HourStr : String;
Var Y, Mo, D, H, Mi, S, Wd : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S, Wd);
  HourStr := Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

{ --- tampons --- }

Var
  BufOom : Boolean;                    { une allocation a echoue }

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

{ capacite d'au moins N octets (contenu garde) ; faux si la memoire manque }
Function BufNeed(Var B : TBuf; N : LongInt) : Boolean;
Var Q : PBytes; C : LongInt;
Begin
  BufNeed := True;
  If N <= B.Cap Then Exit;
  BufNeed := False;
  If (N < 0) Or (N > 268435456) Then
  Begin
    BufOom := True;
    Exit;
  End;
  C := B.Cap * 2;
  If C < 256 Then C := 256;
  While C < N Do C := C * 2;
  If C > 4194304 Then
  Begin
    C := B.Cap + B.Cap Div 4;
    If C < N Then C := N;
    C := (C + 65535) And Not 65535;
  End;
  GetMem(Q, C);
  If Q = Nil Then
  Begin
    BufOom := True;
    Exit;
  End;
  If B.N > 0 Then Move(B.P^[0], Q^[0], B.N);
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Q; B.Cap := C;
  BufNeed := True;
End;

Procedure BufByte(Var B : TBuf; V : LongInt);
Begin
  If B.N >= B.Cap Then
    If Not BufNeed(B, B.N + 1) Then Exit;
  B.P^[B.N] := V And 255;
  Inc(B.N);
End;

Procedure BufStr(Var B : TBuf; Const S : String);
Begin
  If Length(S) = 0 Then Exit;
  If Not BufNeed(B, B.N + Length(S)) Then Exit;
  Move(S[1], B.P^[B.N], Length(S));
  B.N := B.N + Length(S);
End;

Procedure BufMem(Var B : TBuf; P : PBytes; N : LongInt);
Begin
  If N <= 0 Then Exit;
  If Not BufNeed(B, B.N + N) Then Exit;
  Move(P^[0], B.P^[B.N], N);
  B.N := B.N + N;
End;

Procedure BufOid(Var B : TBuf; Const H : TOid);
Begin
  If Not BufNeed(B, B.N + 20) Then Exit;
  Move(H[0], B.P^[B.N], 20);
  B.N := B.N + 20;
End;

Procedure PutBE32(Var B : TBuf; V : LongInt);
Begin
  BufByte(B, Sr(V, 24)); BufByte(B, (V Shr 16) And 255);
  BufByte(B, (V Shr 8) And 255); BufByte(B, V And 255);
End;

Function BE32(P : PBytes; O : LongInt) : LongInt;
Begin
  BE32 := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

{ ligne de B a partir de Pos (sans la fin de ligne) ; faux a la fin }
Function BufLine(Var B : TBuf; Var Pos : LongInt; Var S : String) : Boolean;
Begin
  S := '';
  BufLine := Pos < B.N;
  While (Pos < B.N) And (B.P^[Pos] <> 10) Do
  Begin
    If (B.P^[Pos] <> 13) And (Length(S) < 255) Then S := S + Chr(B.P^[Pos]);
    Inc(Pos);
  End;
  If Pos < B.N Then Inc(Pos);
End;

{ --- fichiers entiers --- }
Function FileLoad(Name : String; Var B : TBuf; Max : LongInt) : Boolean;
Var H, N, Sz : LongInt;
Begin
  FileLoad := False;
  B.N := 0;
  If Not POpenRead(Name, H) Then Exit;
  Sz := PFileSize(H);
  If (Sz < 0) Or (Sz > Max) Or Not BufNeed(B, Sz + 1) Then
  Begin
    PClose(H);
    Exit;
  End;
  N := 0;
  If Sz > 0 Then N := PReadAt(H, 0, B.P, Sz);
  PClose(H);
  If N <> Sz Then Exit;
  B.N := Sz;
  FileLoad := True;
End;

Function FileSave(Name : String; P : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  FileSave := False;
  If Not POpenWrite(Name, False, H) Then Exit;
  If N > 0 Then FileSave := PWrite(H, P, N) = N Else FileSave := True;
  PClose(H);
End;

Function FileSaveStr(Name, S : String) : Boolean;
Begin
  If S = '' Then FileSaveStr := FileSave(Name, Nil, 0)
  Else FileSaveStr := FileSave(Name, @S[1], Length(S));
End;

Function ParentOf(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  ParentOf := Copy(P, 1, K - 1);
End;

{ cree le dossier et ses parents }
Procedure MkDirs(P : String);
Begin
  If (P = '') Or PIsDir(P) Then Exit;
  If (Length(P) <= 3) And (Pos(':', P) > 0) Then Exit;
  MkDirs(ParentOf(P));
  PMkDir(P);
End;

{ supprime un dossier et tout son contenu }
Function RmTree(Dir : String; Depth : LongInt) : Boolean;
Var D : TDirScan; Ok, More : Boolean; Names : Array[0..63] Of String[80]; Dirs : Array[0..63] Of Boolean;
    N, K : LongInt;
Begin
  RmTree := False;
  If Depth > 12 Then Exit;
  Ok := True;
  { par lots : la recherche n'aime pas que l'on efface pendant qu'elle parcourt }
  Repeat
    N := 0;
    More := PDirFirst(Dir, D);
    While More And (N < 64) Do
    Begin
      Names[N] := D.Nm; Dirs[N] := D.IsDir;
      Inc(N);
      More := PDirNext(D);
    End;
    PDirClose(D);
    For K := 0 To N - 1 Do
      If Dirs[K] Then
      Begin
        If Not RmTree(Dir + '\' + Names[K], Depth + 1) Then Ok := False;
      End
      Else If Not PDelete(Dir + '\' + Names[K]) Then Ok := False;
  Until (N = 0) Or Not Ok;
  If Ok Then Ok := PRmDir(Dir);
  RmTree := Ok;
End;

{ --- base64 (authentification Basic) --- }
Function B64Dec(S : String) : String;
Var K, V, Bits, C, D : LongInt; O : String;
Begin
  V := 0; Bits := 0; O := '';
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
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
        If Length(O) < 255 Then O := O + Chr(Sr(V, Bits) And 255);
      End;
    End;
  End;
  B64Dec := O;
End;

{ octets aleatoires (sels) }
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
{ SHA-1 (empreintes des objets de git), CRC-32, Adler-32                }
{ ==================================================================== }

Type
  TSha1 = Record
    H : Array[0..4] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;                    { octets dans B ; total (< 512 Mo) }
  End;

Function Rol(X, N : LongInt) : LongInt;
Begin
  Rol := (X Shl N) Or Sr(X, 32 - N);
End;

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE);
  C.H[3] := $10325476; C.H[4] := LongInt($C3D2E1F0);
  C.N := 0; C.T := 0;
End;

Procedure Sha1Block(Var C : TSha1; P : PBytes; O : LongInt);
Var W : Array[0..79] Of LongInt; A, B, Cc, D, E, T, I : LongInt;
Begin
  For I := 0 To 15 Do
    W[I] := (P^[O + I * 4] Shl 24) Or (P^[O + I * 4 + 1] Shl 16) Or (P^[O + I * 4 + 2] Shl 8) Or P^[O + I * 4 + 3];
  For I := 16 To 79 Do W[I] := Rol(W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16], 1);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3]; E := C.H[4];
  For I := 0 To 19 Do
  Begin
    T := Rol(A, 5) + ((B And Cc) Or ((Not B) And D)) + E + $5A827999 + W[I];
    E := D; D := Cc; Cc := Rol(B, 30); B := A; A := T;
  End;
  For I := 20 To 39 Do
  Begin
    T := Rol(A, 5) + (B Xor Cc Xor D) + E + $6ED9EBA1 + W[I];
    E := D; D := Cc; Cc := Rol(B, 30); B := A; A := T;
  End;
  For I := 40 To 59 Do
  Begin
    T := Rol(A, 5) + ((B And Cc) Or (B And D) Or (Cc And D)) + E + LongInt($8F1BBCDC) + W[I];
    E := D; D := Cc; Cc := Rol(B, 30); B := A; A := T;
  End;
  For I := 60 To 79 Do
  Begin
    T := Rol(A, 5) + (B Xor Cc Xor D) + E + LongInt($CA62C1D6) + W[I];
    E := D; D := Cc; Cc := Rol(B, 30); B := A; A := T;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc;
  C.H[3] := C.H[3] + D; C.H[4] := C.H[4] + E;
End;

Procedure Sha1Upd(Var C : TSha1; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  I := 0;
  C.T := C.T + N;
  While I < N Do
  Begin
    If (C.N = 0) And (N - I >= 64) Then
    Begin
      Sha1Block(C, P, I);
      I := I + 64;
      Breathe(64);
    End
    Else
    Begin
      C.B[C.N] := P^[I];
      Inc(C.N); Inc(I);
      If C.N = 64 Then
      Begin
        Sha1Block(C, @C.B, 0);
        C.N := 0;
      End;
    End;
  End;
End;

Procedure Sha1Str(Var C : TSha1; S : String);
Begin
  If Length(S) > 0 Then Sha1Upd(C, @S[1], Length(S));
End;

Procedure Sha1Final(Var C0 : TSha1; Var H : TOid);
Var C : TSha1; L, I, V : LongInt; Pd : Array[0..71] Of Byte;
Begin
  C := C0;
  L := C.T;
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
  Sha1Upd(C, @Pd, I + 8);
  For I := 0 To 4 Do
  Begin
    V := C.H[I];
    H[I * 4] := Sr(V, 24); H[I * 4 + 1] := Sr(V, 16) And 255; H[I * 4 + 2] := Sr(V, 8) And 255;
    H[I * 4 + 3] := V And 255;
  End;
End;

Function TypeName(T : LongInt) : String; Forward;

{ empreinte d'un objet de git : SHA-1 de "type taille\0" puis du contenu }
Procedure ObjHash(T : LongInt; P : PBytes; N : LongInt; Var H : TOid);
Var C : TSha1; Z : Byte;
Begin
  Sha1Init(C);
  Sha1Str(C, TypeName(T) + ' ' + IStr(N));
  Z := 0;
  Sha1Upd(C, @Z, 1);
  If N > 0 Then Sha1Upd(C, P, N);
  Sha1Final(C, H);
End;

Var
  CrcTab : Array[0..255] Of LongInt;
  CrcReady : Boolean;

Procedure CrcInit;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 0 To 7 Do
      If (C And 1) <> 0 Then C := LongInt($EDB88320) Xor Sr(C, 1)
      Else C := Sr(C, 1);
    CrcTab[I] := C;
  End;
  CrcReady := True;
End;

Function Crc32(P : PBytes; Ofs, N : LongInt) : LongInt;
Var C, I : LongInt;
Begin
  If Not CrcReady Then CrcInit;
  C := LongInt($FFFFFFFF);
  For I := Ofs To Ofs + N - 1 Do
    C := CrcTab[(C Xor P^[I]) And 255] Xor Sr(C, 8);
  Crc32 := Not C;
End;

{ Adler-32 en continu : V = valeur precedente (1 au debut) }
Function AdlerUpd(V : LongInt; P : PBytes; Ofs, N : LongInt) : LongInt;
Var A, S, I : LongInt;
Begin
  A := V And $FFFF; S := Sr(V, 16) And $FFFF;
  For I := Ofs To Ofs + N - 1 Do
  Begin
    A := A + P^[I];
    If A >= 65521 Then A := A - 65521;
    S := S + A;
    If S >= 65521 Then S := S - 65521;
  End;
  AdlerUpd := (S Shl 16) Or A;
End;

{ ==================================================================== }
{ SHA-256, HMAC, PBKDF2 (mots de passe), aleatoire                      }
{ (repris du Serveur SSH d'OS2-Zero)                                    }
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
  TS256 = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TB32 = Array[0..31] Of Byte;
  TBlk = Array[0..15] Of Byte;

Function Ror(X, N : LongInt) : LongInt;
Begin
  Ror := Sr(X, N) Or (X Shl (32 - N));
End;

Procedure ShaInit(Var C : TS256);
Var I : LongInt;
Begin
  For I := 0 To 7 Do C.H[I] := ShIv[I];
  C.N := 0; C.T := 0;
End;

Procedure ShaBlock(Var C : TS256);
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

Procedure ShaUpd(Var C : TS256; P : PBytes; N : LongInt);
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

Procedure ShaFinal(Var C0 : TS256; Var Out_ : TB32);
Var C : TS256; L, I, V : LongInt; Pd : Array[0..71] Of Byte;
Begin
  C := C0;
  L := C.T;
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
Var C : TS256;
Begin
  ShaInit(C);
  ShaUpd(C, P, N);
  ShaFinal(C, Out_);
End;

Procedure HmacPre(K : PBytes; KN : LongInt; Var Ci, Co : TS256);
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

Procedure HmacRun(Var Ci, Co : TS256; M : PBytes; MN : LongInt; Var Out_ : TB32);
Var C : TS256; T : TB32;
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
Var Ci, Co : TS256; U, T : TB32; B : Array[0..67] Of Byte; I, J : LongInt;
Begin
  If Pw = '' Then HmacPre(@B, 0, Ci, Co) Else HmacPre(@Pw[1], Length(Pw), Ci, Co);
  For I := 0 To SaltN - 1 Do B[I] := Salt^[I];
  B[SaltN] := 0; B[SaltN + 1] := 0; B[SaltN + 2] := 0; B[SaltN + 3] := 1;
  HmacRun(Ci, Co, @B, SaltN + 4, U);
  T := U;
  For I := 2 To Iter Do
  Begin
    HmacRun(Ci, Co, @U, 32, U);
    For J := 0 To 31 Do T[J] := T[J] Xor U[J];
    Breathe(256);
  End;
  Out_ := T;
  For J := 0 To 31 Do
  Begin
    T[J] := 0; U[J] := 0;
  End;
End;

{ aleatoire : SHA-256 d'un reservoir brasse avec le compteur de cycles,
  l'heure et les evenements du reseau }
Procedure RandFill(P : PBytes; N : LongInt);
Var C : TS256; T : TB32; K, I, V : LongInt;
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
{ zlib : inflate (blocs stockes, Huffman fixe et dynamique) et deflate  }
{ (LZ77 + Huffman fixe) ; repris de Zero Git (GIT.PAS)                  }
{ ==================================================================== }

Type
  THuff = Record
    Cnt : Array[0..15] Of LongInt;
    Sym : Array[0..287] Of LongInt;
  End;

Const
  ZChunk = 32768;

Type
  TZChunk = Array[0..ZChunk - 1] Of Byte;

{ source de l'inflate : ZSrc = 0 memoire fixe ; 1 fichier (poignee ZFH,
  par morceaux) ; 2 tampon qui grandit (ZPullBuf, complete par ZPullFn :
  donnees qui arrivent du reseau) }
Type
  TPullFn = Function : Boolean;

Var
  ZIn : PBytes;
  ZPos, ZEnd, ZBit, ZBitN : LongInt;
  ZErr, ZShort : Boolean;
  ZLitW, ZDst, ZFixL, ZFixD : THuff;
  ZFixOk : Boolean;
  ZSrc : LongInt;
  ZFH, ZFBase, ZFSize : LongInt;
  ZInB : ^TZChunk;
  ZPullBuf : ^TBuf;
  ZO : ^TBuf;
  ZTotal, ZLimit : LongInt;
  ZStop, ZRaw : Boolean;

Function ZPullMore : Boolean; Forward;

Const
  LenBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17,
    19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258);
  LenExtra : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  DistBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33,
    49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097,
    6145, 8193, 12289, 16385, 24577);
  DistExtra : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  ClOrder : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11,
    4, 12, 3, 13, 2, 14, 1, 15);

{ plus d'entree : morceau suivant du fichier, ou donnees du reseau }
Function ZRefill : Boolean;
Var N : LongInt;
Begin
  ZRefill := False;
  If ZSrc = 1 Then
  Begin
    ZFBase := ZFBase + ZEnd;
    N := ZFSize - ZFBase;
    If N > ZChunk Then N := ZChunk;
    If N <= 0 Then
    Begin
      ZShort := True;
      Exit;
    End;
    N := PReadAt(ZFH, ZFBase, PBytes(ZInB), N);
    If N <= 0 Then Exit;
    ZIn := PBytes(ZInB); ZPos := 0; ZEnd := N;
    ZRefill := True;
  End
  Else If ZSrc = 2 Then
  Begin
    If Not ZPullMore Then
    Begin
      ZShort := True;
      Exit;
    End;
    ZIn := ZPullBuf^.P; ZEnd := ZPullBuf^.N;
    ZRefill := ZPos < ZEnd;
  End
  Else ZShort := True;
End;

Function ZByteIn : LongInt;
Begin
  ZByteIn := -1;
  If ZPos >= ZEnd Then
    If Not ZRefill Then Exit;
  ZByteIn := ZIn^[ZPos];
  Inc(ZPos);
End;

Procedure ZOut(V : LongInt);
Begin
  If ZO^.N >= ZO^.Cap Then
    If Not BufNeed(ZO^, ZO^.N + 1) Then
    Begin
      ZErr := True;
      Exit;
    End;
  ZO^.P^[ZO^.N] := V;
  Inc(ZO^.N);
  Inc(ZTotal);
  If ZTotal >= ZLimit Then ZStop := True;
End;

Function ZBits(N : LongInt) : LongInt;
Var V : LongInt;
Begin
  While ZBitN < N Do
  Begin
    If ZPos >= ZEnd Then
      If Not ZRefill Then
      Begin
        ZErr := True;
        ZBits := 0;
        Exit;
      End;
    ZBit := ZBit Or (ZIn^[ZPos] Shl ZBitN);
    Inc(ZPos);
    ZBitN := ZBitN + 8;
  End;
  V := ZBit And ((1 Shl N) - 1);
  ZBit := Sr(ZBit, N);
  ZBitN := ZBitN - N;
  ZBits := V;
End;

Procedure HuffBuild(Var H : THuff; Var Lens : Array Of LongInt; N : LongInt);
Var Offs : Array[0..15] Of LongInt; I : LongInt;
Begin
  For I := 0 To 15 Do H.Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(H.Cnt[Lens[I]]);
  H.Cnt[0] := 0;
  Offs[1] := 0;
  For I := 1 To 14 Do Offs[I + 1] := Offs[I] + H.Cnt[I];
  For I := 0 To N - 1 Do
    If Lens[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens[I]]] := I;
      Inc(Offs[Lens[I]]);
    End;
End;

Function HuffDecode(Var H : THuff) : LongInt;
Var Code, First, Index, Len, C : LongInt;
Begin
  Code := 0; First := 0; Index := 0;
  For Len := 1 To 15 Do
  Begin
    If ZBitN = 0 Then
    Begin
      If ZPos >= ZEnd Then
        If Not ZRefill Then
        Begin
          ZErr := True; HuffDecode := -1; Exit;
        End;
      ZBit := ZIn^[ZPos];
      Inc(ZPos);
      ZBitN := 8;
    End;
    Code := Code Or (ZBit And 1);
    ZBit := Sr(ZBit, 1);
    Dec(ZBitN);
    C := H.Cnt[Len];
    If Code - C < First Then
    Begin
      HuffDecode := H.Sym[Index + (Code - First)];
      Exit;
    End;
    Index := Index + C;
    First := (First + C) Shl 1;
    Code := Code Shl 1;
  End;
  ZErr := True;
  HuffDecode := -1;
End;

Procedure ZFixed;
Var L : Array[0..287] Of LongInt; I : LongInt;
Begin
  For I := 0 To 143 Do L[I] := 8;
  For I := 144 To 255 Do L[I] := 9;
  For I := 256 To 279 Do L[I] := 7;
  For I := 280 To 287 Do L[I] := 8;
  HuffBuild(ZFixL, L, 288);
  For I := 0 To 29 Do L[I] := 5;
  HuffBuild(ZFixD, L, 30);
  ZFixOk := True;
End;

Function ZCodes(Var Lit, Dst : THuff) : Boolean;
Var S, Len, D, I, K : LongInt;
Begin
  ZCodes := False;
  Repeat
    S := HuffDecode(Lit);
    If S < 0 Then Exit;
    If S < 256 Then ZOut(S)
    Else If S > 256 Then
    Begin
      S := S - 257;
      If S > 28 Then Exit;
      Len := LenBase[S] + ZBits(LenExtra[S]);
      D := HuffDecode(Dst);
      If (D < 0) Or (D > 29) Then Exit;
      D := DistBase[D] + ZBits(DistExtra[D]);
      If ZErr Or (D > ZTotal) Or (D > ZChunk) Then Exit;
      If Not BufNeed(ZO^, ZO^.N + Len) Then Exit;
      K := ZO^.N - D;
      For I := 0 To Len - 1 Do ZO^.P^[ZO^.N + I] := ZO^.P^[K + I];
      ZO^.N := ZO^.N + Len;
      ZTotal := ZTotal + Len;
      If ZTotal >= ZLimit Then ZStop := True;
      Breathe(Len);
    End;
    If ZErr Then Exit;
    If ZStop Then
    Begin
      ZCodes := True; Exit;
    End;
  Until S = 256;
  ZCodes := Not ZErr;
End;

Function ZDynamic : Boolean;
Var L : Array[0..319] Of LongInt; NL, ND, NC, I, S, Prev, R : LongInt;
    CL : THuff;
Begin
  ZDynamic := False;
  NL := ZBits(5) + 257; ND := ZBits(5) + 1; NC := ZBits(4) + 4;
  If (NL > 288) Or (ND > 32) Then Exit;
  For I := 0 To 18 Do L[I] := 0;
  For I := 0 To NC - 1 Do L[ClOrder[I]] := ZBits(3);
  HuffBuild(CL, L, 19);
  I := 0;
  While I < NL + ND Do
  Begin
    S := HuffDecode(CL);
    If S < 0 Then Exit;
    If S < 16 Then
    Begin
      L[I] := S; Inc(I);
    End
    Else
    Begin
      Prev := 0;
      If S = 16 Then
      Begin
        If I = 0 Then Exit;
        Prev := L[I - 1];
        R := 3 + ZBits(2);
      End
      Else If S = 17 Then R := 3 + ZBits(3)
      Else R := 11 + ZBits(7);
      If I + R > NL + ND Then Exit;
      While R > 0 Do
      Begin
        L[I] := Prev; Inc(I); Dec(R);
      End;
    End;
  End;
  If ZErr Then Exit;
  HuffBuild(ZLitW, L, NL);
  For I := 0 To ND - 1 Do L[I] := L[NL + I];
  HuffBuild(ZDst, L, ND);
  ZDynamic := True;
End;

Procedure ZSrcMem(P : PBytes; Ofs, Lim : LongInt);
Begin
  ZSrc := 0;
  ZIn := P; ZPos := Ofs; ZEnd := Ofs + Lim; ZFBase := 0;
End;

Procedure ZSrcFile(H, Pos : LongInt);
Begin
  If ZInB = Nil Then GetMem(ZInB, ZChunk);
  ZSrc := 1;
  ZFH := H; ZFSize := PFileSize(H);
  ZFBase := Pos; ZEnd := 0; ZPos := 0;
  ZIn := PBytes(ZInB);
End;

{ tampon qui grandit (reseau) : de B a partir de Ofs }
Procedure ZSrcPull(Var B : TBuf; Ofs : LongInt);
Begin
  ZSrc := 2;
  ZPullBuf := @B;
  ZIn := B.P; ZPos := Ofs; ZEnd := B.N; ZFBase := 0;
End;

{ decompresse le flux zlib (ZRaw : deflate seul, sans en-tete ni Adler)
  vers O (ajoute) ; s'arrete apres Limit octets produits ; Used : octets
  du flux consommes (en-tete et Adler-32 compris) }
Function ZRun(Var O : TBuf; Limit : LongInt; Var Used : LongInt) : Boolean;
Var Fin, Typ, Len, NLen, Start, I, C : LongInt;
Begin
  ZRun := False;
  Used := 0;
  ZO := @O;
  Start := ZFBase + ZPos;
  ZBit := 0; ZBitN := 0; ZErr := False; ZStop := False; ZShort := False;
  ZTotal := 0; ZLimit := Limit;
  If Not ZRaw Then
  Begin
    C := ZByteIn;
    If (C < 0) Or ((C And 15) <> 8) Then Exit;
    If ZByteIn < 0 Then Exit;
  End;
  If Not ZFixOk Then ZFixed;
  Repeat
    Fin := ZBits(1);
    Typ := ZBits(2);
    If ZErr Then Exit;
    Case Typ Of
      0 :
        Begin
          ZBit := 0; ZBitN := 0;
          Len := ZByteIn; C := ZByteIn;
          Len := Len Or (C Shl 8);
          NLen := ZByteIn; C := ZByteIn;
          If C < 0 Then Exit;
          NLen := NLen Or (C Shl 8);
          If ((Len Xor NLen) And $FFFF) <> $FFFF Then Exit;
          For I := 1 To Len Do
          Begin
            C := ZByteIn;
            If C < 0 Then Exit;
            ZOut(C);
            If ZErr Then Exit;
            If ZStop Then Break;
          End;
        End;
      1 : If Not ZCodes(ZFixL, ZFixD) Then Exit;
      2 :
        Begin
          If Not ZDynamic Then Exit;
          If Not ZCodes(ZLitW, ZDst) Then Exit;
        End;
    Else
      Exit;
    End;
    If ZStop Then
    Begin
      ZRun := Not ZErr;
      Exit;
    End;
  Until Fin = 1;
  If ZErr Then Exit;
  { octets entiers restants dans le tampon de bits : rendus }
  ZPos := ZPos - (ZBitN Div 8);
  If ZRaw Then Used := ZFBase + ZPos - Start
  Else Used := ZFBase + ZPos + 4 - Start;     { Adler-32 }
  ZRun := True;
End;

{ flux zlib en memoire (P, de Ofs a Ofs + Lim) -> O }
Function ZInflate(P : PBytes; Ofs, Lim : LongInt; Var O : TBuf; Var Used : LongInt) : Boolean;
Begin
  ZRaw := False;
  ZSrcMem(P, Ofs, Lim);
  ZInflate := ZRun(O, $7FFFFFFF, Used);
  If Used > Lim Then ZInflate := False;
End;

{ compression : LZ77 (chaines de hachage) + codes de Huffman fixes }
Var
  ZoBuf, ZoCnt : LongInt;
  ZHead, ZPrev : PLongs;

Procedure ZPut(Var O : TBuf; V, N : LongInt);
Begin
  ZoBuf := ZoBuf Or (V Shl ZoCnt);
  Inc(ZoCnt, N);
  While ZoCnt >= 8 Do
  Begin
    BufByte(O, ZoBuf And 255);
    ZoBuf := Sr(ZoBuf, 8);
    Dec(ZoCnt, 8);
  End;
End;

{ code de Huffman (bits de poids fort d'abord) }
Procedure ZPutRev(Var O : TBuf; Code, N : LongInt);
Var R, I : LongInt;
Begin
  R := 0;
  For I := 1 To N Do
  Begin
    R := (R Shl 1) Or (Code And 1);
    Code := Code Shr 1;
  End;
  ZPut(O, R, N);
End;

Procedure ZEmit(Var O : TBuf; V : LongInt);
Begin
  If V < 144 Then ZPutRev(O, $30 + V, 8)
  Else If V < 256 Then ZPutRev(O, $190 + V - 144, 9)
  Else If V < 280 Then ZPutRev(O, V - 256, 7)
  Else ZPutRev(O, $C0 + V - 280, 8);
End;

Procedure ZMatch(Var O : TBuf; L, D : LongInt);
Var K : LongInt;
Begin
  K := 28;
  While LenBase[K] > L Do Dec(K);
  ZEmit(O, 257 + K);
  If LenExtra[K] > 0 Then ZPut(O, L - LenBase[K], LenExtra[K]);
  K := 29;
  While DistBase[K] > D Do Dec(K);
  ZPutRev(O, K, 5);
  If DistExtra[K] > 0 Then ZPut(O, D - DistBase[K], DistExtra[K]);
End;

{ flux zlib des N octets de P (a partir de Ofs) -> O (ajoute) }
Procedure ZDeflate(P : PBytes; Ofs, N : LongInt; Var O : TBuf);
Const HSize = 32768; Win = 32768; MaxChain = 32;
Var I, J, H, A, Best, BestD, L, C, Lim, E : LongInt;
Begin
  BufByte(O, $78); BufByte(O, $9C);
  If ZHead = Nil Then
  Begin
    GetMem(ZHead, HSize * 4); GetMem(ZPrev, Win * 4);
  End;
  For I := 0 To HSize - 1 Do ZHead^[I] := -1;
  ZoBuf := 0; ZoCnt := 0;
  ZPut(O, 1, 1); ZPut(O, 1, 2);        { bloc final, Huffman fixe }
  E := Ofs + N;
  I := Ofs;
  While I < E Do
  Begin
    Best := 0; BestD := 0;
    If I + 2 < E Then
    Begin
      H := ((P^[I] Shl 10) Xor (P^[I + 1] Shl 5) Xor P^[I + 2]) And (HSize - 1);
      J := ZHead^[H];
      C := 0;
      Lim := MinI(258, E - I);
      While (J >= 0) And (I - J <= Win - 1) And (C < MaxChain) Do
      Begin
        If (P^[J + Best] = P^[I + Best]) And (P^[J] = P^[I]) Then
        Begin
          L := 0;
          While (L < Lim) And (P^[J + L] = P^[I + L]) Do Inc(L);
          If L > Best Then
          Begin
            Best := L; BestD := I - J;
            If L >= Lim Then Break;
          End;
        End;
        J := ZPrev^[J And (Win - 1)];
        Inc(C);
      End;
      ZPrev^[I And (Win - 1)] := ZHead^[H];
      ZHead^[H] := I;
    End;
    If Best >= 3 Then
    Begin
      ZMatch(O, Best, BestD);
      For J := I + 1 To I + Best - 1 Do
        If J + 2 < E Then
        Begin
          H := ((P^[J] Shl 10) Xor (P^[J + 1] Shl 5) Xor P^[J + 2]) And (HSize - 1);
          ZPrev^[J And (Win - 1)] := ZHead^[H];
          ZHead^[H] := J;
        End;
      Inc(I, Best);
      Breathe(Best * 4);
    End
    Else
    Begin
      ZEmit(O, P^[I]);
      Inc(I);
      Breathe(4);
    End;
  End;
  ZEmit(O, 256);
  If ZoCnt > 0 Then ZPut(O, 0, 8 - ZoCnt);
  A := AdlerUpd(1, P, Ofs, N);
  PutBE32(O, A);
End;

{ ==================================================================== }
{ Reglages, comptes, journal                                            }
{ ==================================================================== }

Const
  PwIter = 20000;           { tours de PBKDF2 des nouveaux mots de passe }

Var
  DataDir : String[79];
  CfgRoot : String[79];               { dossier des depots }
  CfgGitPort, CfgHttpPort, CfgMaxFail, CfgLockMin, CfgMaxPushMb : LongInt;
  CfgGitOn, CfgHttpOn, CfgAnonRead, CfgGitPush, CfgLog : Boolean;
  CfgBranch : String[40];             { branche par defaut des nouveaux depots }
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
  { comptes verifies recemment : empreinte salee (jamais le mot de passe) }
  AuthKey : TBlk;
  AuthMem : Array[0..7] Of TB32;
  AuthT : Array[0..7] Of LongInt;

Function Writable(Dir : String) : Boolean;
Var H : LongInt;
Begin
  Writable := False;
  If Not PIsDir(Dir) Then MkDirs(Dir);
  If POpenWrite(Dir + '\GITSRV.TMP', False, H) Then
  Begin
    PClose(H);
    Dummy := Ord(PDelete(Dir + '\GITSRV.TMP'));
    Writable := True;
  End;
End;

Procedure PickDir;
Var T : String;
Begin
  T := PEnv('GITSRV_DIR');
  If T <> '' Then
  Begin
    DataDir := T;
    If Not PIsDir(DataDir) Then MkDirs(DataDir);
    Exit;
  End;
  {$IFDEF OS2PC}
  DataDir := 'C:\GITSRV';
  If Writable(DataDir) Then Exit;
  DataDir := 'D:\GITSRV';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
  {$ELSE}
  DataDir := 'gitsrvdata';
  If Not PIsDir(DataDir) Then PMkDir(DataDir);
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
  If POpenWrite(DataDir + '\GITSRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgGitPort := DefGitPort; CfgHttpPort := DefHttpPort; CfgMaxFail := 5; CfgLockMin := 5; CfgMaxPushMb := 64;
  CfgGitOn := True; CfgHttpOn := True; CfgAnonRead := True; CfgGitPush := False; CfgLog := True;
  CfgBranch := 'main';
  {$IFDEF OS2PC}
  If Copy(DataDir, 1, 2) = 'D:' Then CfgRoot := 'D:\GIT' Else CfgRoot := 'C:\GIT';
  {$ELSE}
  CfgRoot := DataDir + '\git';
  {$ENDIF}
End;

Function BranchOk(S : String) : Boolean; Forward;

Procedure CfgLoad;
Var B : TBuf; K, P : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  BufInit(B);
  If Not FileLoad(DataDir + '\GITSRV.CFG', B, 65536) Then
  Begin
    BufFree(B);
    Exit;
  End;
  K := 0;
  While BufLine(B, K, L) Do
  Begin
    L := Trim(L);
    P := Pos('=', L);
    If (P > 0) And (L[1] <> ';') Then
    Begin
      Key := UpStr(Trim(Copy(L, 1, P - 1))); V := Trim(Copy(L, P + 1, 255));
      If Key = 'GITPORT' Then CfgGitPort := SVal(V, DefGitPort)
      Else If Key = 'HTTPPORT' Then CfgHttpPort := SVal(V, DefHttpPort)
      Else If Key = 'ROOT' Then CfgRoot := Copy(V, 1, 79)
      Else If Key = 'GIT' Then CfgGitOn := V <> '0'
      Else If Key = 'HTTP' Then CfgHttpOn := V <> '0'
      Else If Key = 'ANONYMOUSREAD' Then CfgAnonRead := V <> '0'
      Else If Key = 'GITPUSH' Then CfgGitPush := V <> '0'
      Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
      Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 5)
      Else If Key = 'MAXPUSHMB' Then CfgMaxPushMb := SVal(V, 64)
      Else If Key = 'DEFAULTBRANCH' Then CfgBranch := Copy(V, 1, 40)
      Else If Key = 'LOG' Then CfgLog := V <> '0';
    End;
  End;
  BufFree(B);
  If (CfgGitPort < 1) Or (CfgGitPort > 65535) Then CfgGitPort := DefGitPort;
  If (CfgHttpPort < 1) Or (CfgHttpPort > 65535) Then CfgHttpPort := DefHttpPort;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
  If (CfgMaxPushMb < 1) Or (CfgMaxPushMb > 256) Then CfgMaxPushMb := 64;
  If Not BranchOk(CfgBranch) Then CfgBranch := 'main';
  If CfgRoot = '' Then CfgDefaults;
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufStr(B, '; Serveur Git d''OS2-Zero (GITSRV)' + Crlf);
  BufStr(B, 'GitPort=' + IStr(CfgGitPort) + Crlf);
  BufStr(B, 'HttpPort=' + IStr(CfgHttpPort) + Crlf);
  BufStr(B, 'Root=' + CfgRoot + Crlf);
  BufStr(B, 'Git=' + IStr(Ord(CfgGitOn)) + Crlf);
  BufStr(B, 'Http=' + IStr(Ord(CfgHttpOn)) + Crlf);
  BufStr(B, 'AnonymousRead=' + IStr(Ord(CfgAnonRead)) + Crlf);
  BufStr(B, 'GitPush=' + IStr(Ord(CfgGitPush)) + Crlf);
  BufStr(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufStr(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufStr(B, 'MaxPushMB=' + IStr(CfgMaxPushMb) + Crlf);
  BufStr(B, 'DefaultBranch=' + CfgBranch + Crlf);
  BufStr(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := FileSave(DataDir + '\GITSRV.CFG', B.P, B.N);
  BufFree(B);
End;

{ --- comptes (GITSRV.USR : nom:tours:sel:PBKDF2, en hexadecimal) --- }

Procedure UsersLoad;
Var B : TBuf; K, P, P2, P3, It : LongInt; L, R : String;
Begin
  NUsers := 0;
  BufInit(B);
  If Not FileLoad(DataDir + '\GITSRV.USR', B, 65536) Then
  Begin
    BufFree(B);
    Exit;
  End;
  K := 0;
  While BufLine(B, K, L) Do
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
  End;
  BufFree(B);
End;

Function UsersSave : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufStr(B, '; comptes du Serveur Git : nom:tours:sel:PBKDF2-HMAC-SHA-256' + Crlf);
  For K := 0 To NUsers - 1 Do
    BufStr(B, UName[K] + ':' + IStr(UIter[K]) + ':' + UpStr(HexOf(@USalt[K], 16)) + ':' +
           UpStr(HexOf(@UHash[K], 32)) + Crlf);
  UsersSave := FileSave(DataDir + '\GITSRV.USR', B.P, B.N);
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

{ regle des mots de passe : 8 caracteres au moins, lettres et chiffres }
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

Procedure AuthForget;
Var K : LongInt;
Begin
  For K := 0 To 7 Do AuthT[K] := 0;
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
  AuthForget;
  If Not UsersSave Then UserSet := 'Impossible d''enregistrer ' + DataDir + '\GITSRV.USR.'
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
  AuthForget;
  UserDel := UsersSave;
  LogMsg('Compte ' + Nm + ' supprim'#130'.');
End;

{ empreinte de "nom:mot" avec la cle de cette execution du programme
  (memoire seulement) : un compte verifie n'est pas recalcule (PBKDF2)
  pendant 5 minutes }
Procedure AuthPrint(Nm, Pw : String; Var T : TB32);
Var Ci, Co : TS256; S : String;
Begin
  HmacPre(@AuthKey, 16, Ci, Co);
  S := UpStr(Nm) + ':' + Pw;
  HmacRun(Ci, Co, @S[1], Length(S), T);
  FillChar(S, SizeOf(S), 0);
End;

{ verifier un mot de passe ; un nom inconnu coute le meme calcul }
Function UserCheck(Nm, Pw : String) : Boolean;
Var K, I, Old : LongInt; T : TB32; Salt : TBlk;
Begin
  UserCheck := False;
  AuthPrint(Nm, Pw, T);
  For I := 0 To 7 Do
    If (AuthT[I] <> 0) And (PTicks - AuthT[I] < 300000) And SameBytes(@AuthMem[I], @T, 32) Then
    Begin
      UserCheck := UserFind(Nm) >= 0;
      Exit;
    End;
  K := UserFind(Nm);
  If (K >= 0) And (Length(Pw) <= 64) Then
  Begin
    Pbkdf2(Pw, @USalt[K], 16, UIter[K], T);
    If SameBytes(@T, @UHash[K], 32) Then
    Begin
      UserCheck := True;
      AuthPrint(Nm, Pw, T);
      Old := 0;
      For I := 1 To 7 Do If AuthT[I] < AuthT[Old] Then Old := I;
      AuthMem[Old] := T;
      AuthT[Old] := PTicks;
      If AuthT[Old] = 0 Then AuthT[Old] := 1;
    End;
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
{ Depots : noms, creation, suppression, liste                           }
{ ==================================================================== }

{ nom d'un depot : 1 a 40 caracteres, lettres sans accents, chiffres,
  - _ . (pas au debut) ; ".git" a la fin est retire }
Function RepoNameOk(Var S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  S := Trim(S);
  While (S <> '') And (S[1] = '/') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = '/') Do Delete(S, Length(S), 1);
  If (Length(S) > 4) And (LowStr(Copy(S, Length(S) - 3, 4)) = '.git') Then S := Copy(S, 1, Length(S) - 4);
  Ok := (Length(S) >= 1) And (Length(S) <= 40);
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-']) Then Ok := False;
  If Ok Then Ok := S[1] In ['A'..'Z', 'a'..'z', '0'..'9'];
  If Ok Then Ok := Pos('..', S) = 0;
  RepoNameOk := Ok;
End;

Function BranchOk(S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 40);
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-', '/']) Then Ok := False;
  If Ok Then Ok := (S[1] <> '/') And (S[1] <> '.') And (S[Length(S)] <> '/') And (Pos('..', S) = 0) And
    (Pos('//', S) = 0);
  BranchOk := Ok;
End;

Function RepoDir(Nm : String) : String;
Begin
  RepoDir := CfgRoot + '\' + Nm + '.git';
End;

Function RepoExists(Nm : String) : Boolean;
Begin
  RepoExists := PIsDir(RepoDir(Nm)) And PIsFile(RepoDir(Nm) + '\HEAD');
End;

{ cree un depot nu au format de git ; rend '' ou la raison du refus }
Function RepoCreate(Nm, Desc, Branch : String) : String;
Var D : String;
Begin
  RepoCreate := '';
  If Not RepoNameOk(Nm) Then
  Begin
    RepoCreate := 'Nom de d'#130'p'#147't invalide : 1 '#133' 40 caract'#138'res, lettres sans accents, chiffres, - _ .';
    Exit;
  End;
  If Branch = '' Then Branch := CfgBranch;
  If Not BranchOk(Branch) Then
  Begin
    RepoCreate := 'Nom de branche invalide : ' + Branch;
    Exit;
  End;
  D := RepoDir(Nm);
  If PIsDir(D) Then
  Begin
    RepoCreate := 'Le d'#130'p'#147't ' + Nm + '.git existe d'#130'j'#133'.';
    Exit;
  End;
  MkDirs(D);
  MkDirs(D + '\objects\pack');
  MkDirs(D + '\objects\info');
  MkDirs(D + '\refs\heads');
  MkDirs(D + '\refs\tags');
  MkDirs(D + '\info');
  If Desc = '' Then Desc := 'D'#130'p'#147't ' + Nm;
  If Not FileSaveStr(D + '\HEAD', 'ref: refs/heads/' + Branch + #10) Or
     Not FileSaveStr(D + '\config', '[core]'#10#9'repositoryformatversion = 0'#10#9'filemode = false'#10 +
       #9'bare = true'#10'[gitsrv]'#10#9'name = ' + Nm + #10#9'created = ' + NowStr + #10) Or
     Not FileSaveStr(D + '\description', Desc + #10) Or
     Not FileSaveStr(D + '\info\exclude', '# git ls-files --others --exclude-from=.git/info/exclude'#10) Then
  Begin
    RepoCreate := 'Impossible d'''#130'crire dans ' + D + '.';
    Exit;
  End;
  LogMsg('D'#130'p'#147't ' + Nm + '.git cr'#130#130' (branche ' + Branch + ').');
End;

Function RepoDelete(Nm : String) : String;
Begin
  RepoDelete := '';
  If Not RepoNameOk(Nm) Or Not PIsDir(RepoDir(Nm)) Then
  Begin
    RepoDelete := 'D'#130'p'#147't introuvable : ' + Nm;
    Exit;
  End;
  If Not RmTree(RepoDir(Nm), 0) Then RepoDelete := 'Impossible de supprimer tout ' + RepoDir(Nm) + '.'
  Else LogMsg('D'#130'p'#147't ' + Nm + '.git supprim'#130'.');
End;

{ nom du depot avec sa casse (config, [gitsrv] name =) : un systeme de
  fichiers 8.3 rend DEMO.GIT pour demo.git }
Function RepoRealName(Nm : String) : String;
Var B : TBuf; K : LongInt; S : String;
Begin
  RepoRealName := Nm;
  BufInit(B);
  If FileLoad(RepoDir(Nm) + '\config', B, 65536) Then
  Begin
    K := 0;
    While BufLine(B, K, S) Do
    Begin
      S := Trim(S);
      If (Copy(S, 1, 4) = 'name') And (Pos('=', S) > 0) Then
      Begin
        S := Trim(Copy(S, Pos('=', S) + 1, 80));
        If UpStr(S) = UpStr(Nm) Then RepoRealName := S;
      End;
    End;
  End;
  BufFree(B);
End;

Function RepoDesc(Nm : String) : String;
Var B : TBuf; K : LongInt; S : String;
Begin
  RepoDesc := '';
  BufInit(B);
  If FileLoad(RepoDir(Nm) + '\description', B, 4096) Then
  Begin
    K := 0;
    If BufLine(B, K, S) Then
      If Pos('Unnamed repository', S) = 0 Then RepoDesc := Copy(S, 1, 60);
  End;
  BufFree(B);
End;

{ ==================================================================== }
{ References : HEAD, refs\..., packed-refs                              }
{ ==================================================================== }

Const
  MaxRefs = 2000;

Type
  TRefs = Record
    N : LongInt;
    Name : Array[0..MaxRefs - 1] Of String[120];
    Oid : Array[0..MaxRefs - 1] Of TOid;
  End;
  PRefs = ^TRefs;

Var
  GitDir : String;                     { depot ouvert (dossier nom.git) }

{ nom de reference recu : refs/..., sans .., sans caracteres speciaux }
Function RefNameOk(S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 6) And (Length(S) <= 120) And (Copy(S, 1, 5) = 'refs/');
  For K := 1 To Length(S) Do
    If (Ord(S[K]) <= 32) Or (Ord(S[K]) >= 127) Or (S[K] In ['~', '^', ':', '?', '*', '[', '\']) Then Ok := False;
  If Ok Then Ok := (Pos('..', S) = 0) And (Pos('//', S) = 0) And (Pos('/.', S) = 0) And (Pos('@{', S) = 0) And
    (S[Length(S)] <> '/') And (S[Length(S)] <> '.') And (Copy(S, Length(S) - 4, 5) <> '.lock');
  RefNameOk := Ok;
End;

Function RefPath(Name : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(Name) Do If Name[K] = '/' Then Name[K] := '\';
  RefPath := GitDir + '\' + Name;
End;

Procedure RefsAdd(Var R : TRefs; Nm : String; Const H : TOid);
Var K : LongInt;
Begin
  For K := 0 To R.N - 1 Do
    If R.Name[K] = Nm Then
    Begin
      R.Oid[K] := H;
      Exit;
    End;
  If R.N >= MaxRefs Then Exit;
  R.Name[R.N] := Nm;
  R.Oid[R.N] := H;
  Inc(R.N);
End;

{ references libres de Rel (refs, refs/heads...) }
Procedure RefsScanDir(Var R : TRefs; Rel : String; Depth : LongInt);
Var D : TDirScan; More : Boolean; B : TBuf; P : LongInt; S : String; H : TOid;
    Names : Array[0..31] Of String[80]; Dirs : Array[0..31] Of Boolean; N, K : LongInt;
Begin
  If Depth > 8 Then Exit;
  BufInit(B);
  { lu par lots de 32 : la recherche reste ouverte le moins possible }
  More := PDirFirst(RefPath(Rel), D);
  While More Do
  Begin
    N := 0;
    While More And (N < 32) Do
    Begin
      Names[N] := D.Nm; Dirs[N] := D.IsDir;
      Inc(N);
      More := PDirNext(D);
    End;
    For K := 0 To N - 1 Do
      If Dirs[K] Then RefsScanDir(R, Rel + '/' + Names[K], Depth + 1)
      Else If FileLoad(RefPath(Rel + '/' + Names[K]), B, 4096) Then
      Begin
        P := 0;
        If BufLine(B, P, S) Then
          If OidParse(S, H) Then RefsAdd(R, Rel + '/' + Names[K], H);
      End;
  End;
  PDirClose(D);
  BufFree(B);
End;

Procedure RefsSort(Var R : TRefs);
Var I, J : LongInt; T : String[120]; H : TOid;
Begin
  For I := 1 To R.N - 1 Do
  Begin
    T := R.Name[I]; H := R.Oid[I];
    J := I - 1;
    While (J >= 0) And (R.Name[J] > T) Do
    Begin
      R.Name[J + 1] := R.Name[J]; R.Oid[J + 1] := R.Oid[J];
      Dec(J);
    End;
    R.Name[J + 1] := T; R.Oid[J + 1] := H;
  End;
End;

{ toutes les references du depot (packed-refs, puis les libres par-dessus) }
Procedure RefsLoad(Var R : TRefs);
Var B : TBuf; P : LongInt; S : String; H : TOid;
Begin
  R.N := 0;
  BufInit(B);
  If FileLoad(GitDir + '\packed-refs', B, 16777216) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If (Length(S) > 41) And (S[1] <> '#') And (S[1] <> '^') And (S[41] = ' ') Then
        If OidParse(S, H) Then RefsAdd(R, Copy(S, 42, 120), H);
  End;
  BufFree(B);
  RefsScanDir(R, 'refs', 0);
  RefsSort(R);
End;

Function RefsFind(Var R : TRefs; Nm : String) : LongInt;
Var K : LongInt;
Begin
  RefsFind := -1;
  For K := 0 To R.N - 1 Do If R.Name[K] = Nm Then
  Begin
    RefsFind := K;
    Exit;
  End;
End;

{ cible de HEAD (refs/heads/main) ; '' si HEAD est detachee ou illisible }
Function HeadTarget : String;
Var B : TBuf; P : LongInt; S : String;
Begin
  HeadTarget := '';
  BufInit(B);
  If FileLoad(GitDir + '\HEAD', B, 4096) Then
  Begin
    P := 0;
    If BufLine(B, P, S) Then
      If Copy(S, 1, 5) = 'ref: ' Then HeadTarget := Trim(Copy(S, 6, 200));
  End;
  BufFree(B);
End;

{ les references ecrites par GITSRV vont dans packed-refs : un fichier de
  texte garde la casse et les noms longs meme sur un systeme de fichiers
  8.3 qui rend les noms en majuscules (FAT du CD en direct) ; une
  reference libre du meme nom (ecrite par git) est retiree.
  Del : retirer Nm ; sinon Nm -> H. }
Function PackedRefSet(Nm : String; Const H : TOid; Del : Boolean) : Boolean;
Var B, O : TBuf; P : LongInt; S : String; Skip, Found : Boolean;
Begin
  BufInit(B); BufInit(O);
  Found := False;
  If FileLoad(GitDir + '\packed-refs', B, 16777216) Then
  Begin
    P := 0; Skip := False;
    While BufLine(B, P, S) Do
    Begin
      If (S <> '') And (S[1] = '^') Then
      Begin
        If Not Skip Then BufStr(O, S + #10);
      End
      Else If (S <> '') And (S[1] = '#') Then
      Begin
        { en-tete de git (peeled, sorted) : plus vrai apres un changement }
      End
      Else
      Begin
        Skip := (Length(S) > 41) And (Copy(S, 42, 255) = Nm);
        If Skip Then Found := True Else If S <> '' Then BufStr(O, S + #10);
      End;
    End;
  End;
  If Not Del Then BufStr(O, OidHex(H) + ' ' + Nm + #10);
  If Del And Not Found Then PackedRefSet := True
  Else PackedRefSet := Not BufOom And FileSave(GitDir + '\packed-refs', O.P, O.N);
  BufFree(B); BufFree(O);
End;

Function RefWrite(Nm : String; Const H : TOid) : Boolean;
Begin
  RefWrite := False;
  If Not PackedRefSet(Nm, H, False) Then Exit;
  If PIsFile(RefPath(Nm)) Then Dummy := Ord(PDelete(RefPath(Nm)));
  RefWrite := Not PIsFile(RefPath(Nm));
End;

Function RefDelete(Nm : String) : Boolean;
Begin
  If PIsFile(RefPath(Nm)) Then Dummy := Ord(PDelete(RefPath(Nm)));
  RefDelete := PackedRefSet(Nm, OidZero, True) And Not PIsFile(RefPath(Nm));
End;

{ ==================================================================== }
{ Objets : libres (objects\xx\...) et packs (objects\pack, index v2)    }
{ ==================================================================== }

Const
  OtCommit = 1; OtTree = 2; OtBlob = 3; OtTag = 4; OtOfsDelta = 6; OtRefDelta = 7;
  MaxPack = 64;
  KIn = MaxPack;                       { "pack" en cours de reception (memoire) }
  MaxObjSize = 67108864;               { 64 Mo par objet }

Type
  TPack = Record
    Name : String[200];                { chemin sans extension }
    Idx : TBuf;
    N, H, Size : LongInt;              { objets, poignee du .pack, taille }
    Ok : Boolean;
  End;

Var
  Packs : Array[0..MaxPack - 1] Of TPack;
  PackN : LongInt;
  ObjErr : String;

Function TypeName(T : LongInt) : String;
Begin
  Case T Of
    OtCommit : TypeName := 'commit';
    OtTree : TypeName := 'tree';
    OtBlob : TypeName := 'blob';
    OtTag : TypeName := 'tag';
  Else
    TypeName := '?';
  End;
End;

Function TypeOfName(S : String) : LongInt;
Begin
  If S = 'commit' Then TypeOfName := OtCommit
  Else If S = 'tree' Then TypeOfName := OtTree
  Else If S = 'blob' Then TypeOfName := OtBlob
  Else If S = 'tag' Then TypeOfName := OtTag
  Else TypeOfName := 0;
End;

{ --- cache des objets resolus (bases des chaines de deltas) --- }
Const
  DcN = 32;
  DcMax = 4194304;
  DcBudget = 12582912;

Var
  DcKey, DcOfs, DcT, DcUse : Array[0..DcN - 1] Of LongInt;
  DcBuf : Array[0..DcN - 1] Of TBuf;
  DcTick, DcBytes : LongInt;

Procedure DcClear;
Var I : LongInt;
Begin
  For I := 0 To DcN - 1 Do
  Begin
    DcKey[I] := -1; DcOfs[I] := -1;
    BufFree(DcBuf[I]);
  End;
  DcBytes := 0;
End;

Function DcGet(Key, Ofs : LongInt; Var T : LongInt; Var D : TBuf) : Boolean;
Var I : LongInt;
Begin
  DcGet := False;
  For I := 0 To DcN - 1 Do
    If (DcOfs[I] = Ofs) And (DcKey[I] = Key) Then
    Begin
      D.N := 0;
      BufMem(D, DcBuf[I].P, DcBuf[I].N);
      T := DcT[I];
      Inc(DcTick); DcUse[I] := DcTick;
      DcGet := D.N = DcBuf[I].N;
      Exit;
    End;
End;

Procedure DcPut(Key, Ofs, T : LongInt; Var D : TBuf);
Var I, J, K : LongInt; Oom : Boolean;
Begin
  If (D.N > DcMax) Or (D.N = 0) Then Exit;
  For I := 0 To DcN - 1 Do
    If (DcOfs[I] = Ofs) And (DcKey[I] = Key) Then Exit;
  I := -1;
  For J := 0 To DcN - 1 Do
    If (DcOfs[J] < 0) And (I < 0) Then I := J;
  If I < 0 Then
  Begin
    I := 0;
    For J := 1 To DcN - 1 Do If DcUse[J] < DcUse[I] Then I := J;
    DcBytes := DcBytes - DcBuf[I].N;
    DcOfs[I] := -1; BufFree(DcBuf[I]);
  End;
  While DcBytes + D.N > DcBudget Do
  Begin
    J := -1;
    For K := 0 To DcN - 1 Do
      If (DcOfs[K] >= 0) And ((J < 0) Or (DcUse[K] < DcUse[J])) Then J := K;
    If J < 0 Then Break;
    DcBytes := DcBytes - DcBuf[J].N;
    DcOfs[J] := -1; BufFree(DcBuf[J]);
  End;
  Oom := BufOom;
  DcBuf[I].N := 0;
  BufMem(DcBuf[I], D.P, D.N);
  BufOom := Oom;
  If DcBuf[I].N <> D.N Then
  Begin
    BufFree(DcBuf[I]);
    Exit;
  End;
  DcKey[I] := Key; DcOfs[I] := Ofs; DcT[I] := T;
  Inc(DcTick); DcUse[I] := DcTick;
  DcBytes := DcBytes + D.N;
End;

{ --- packs --- }

Procedure PacksClose;
Var K : LongInt;
Begin
  For K := 0 To PackN - 1 Do
  Begin
    BufFree(Packs[K].Idx);
    If Packs[K].Ok And (Packs[K].H >= 0) Then PClose(Packs[K].H);
    Packs[K].Ok := False;
  End;
  PackN := 0;
  DcClear;
End;

{ ouvre les packs du depot GitDir (objects\pack\*.idx) }
Procedure PacksOpen;
Var D : TDirScan; More : Boolean; Nm, Dir : String; H : LongInt; P : ^TPack;
Begin
  PacksClose;
  Dir := GitDir + '\objects\pack';
  More := PDirFirst(Dir, D);
  While More And (PackN < MaxPack) Do
  Begin
    Nm := D.Nm;
    If (Length(Nm) > 4) And (LowStr(Copy(Nm, Length(Nm) - 3, 4)) = '.idx') And Not D.IsDir Then
    Begin
      P := @Packs[PackN];
      P^.Name := Dir + '\' + Copy(Nm, 1, Length(Nm) - 4);
      BufInit(P^.Idx);
      P^.Ok := False; P^.H := -1;
      If FileLoad(P^.Name + '.idx', P^.Idx, 134217728) Then
        If (P^.Idx.N >= 1072) And (BE32(P^.Idx.P, 0) = LongInt($FF744F63)) And (BE32(P^.Idx.P, 4) = 2) Then
          If POpenRead(P^.Name + '.pack', H) Then
          Begin
            P^.H := H;
            P^.N := BE32(P^.Idx.P, 8 + 255 * 4);
            P^.Size := PFileSize(H);
            P^.Ok := (P^.N >= 0) And (P^.Idx.N >= 1072 + P^.N * 28);
            If Not P^.Ok Then PClose(H);
          End;
      If P^.Ok Then Inc(PackN) Else BufFree(P^.Idx);
    End;
    More := PDirNext(D);
  End;
  PDirClose(D);
End;

{ position de l'objet H dans le pack K ; -1 s'il n'y est pas }
Function PackFind(K : LongInt; Const H : TOid) : LongInt;
Var Lo, Hi, Mid, C, Base, O : LongInt; P : PBytes;
Begin
  PackFind := -1;
  P := Packs[K].Idx.P;
  If H[0] = 0 Then Lo := 0 Else Lo := BE32(P, 8 + (H[0] - 1) * 4);
  Hi := BE32(P, 8 + H[0] * 4) - 1;
  Base := 8 + 1024;
  While Lo <= Hi Do
  Begin
    Mid := (Lo + Hi) Div 2;
    C := OidCmpP(H, P, Base + Mid * 20);
    If C = 0 Then
    Begin
      O := BE32(P, Base + Packs[K].N * 24 + Mid * 4);
      If O < 0 Then O := -1;            { decalage de plus de 2 Go : non gere }
      PackFind := O;
      Exit;
    End;
    If C < 0 Then Hi := Mid - 1 Else Lo := Mid + 1;
  End;
End;

{ en-tete d'un objet de pack (Q : octets lus a partir de son debut) ;
  rend la longueur de l'en-tete (0 si invalide) }
Function PackHdrParse(Q : PBytes; Avail : LongInt; Var T, Sz, BaseOfs : LongInt; Var BaseId : TOid) : LongInt;
Var I, C, Sh, O : LongInt;
Begin
  PackHdrParse := 0;
  If Avail < 1 Then Exit;
  C := Q^[0];
  T := (C Shr 4) And 7;
  Sz := C And 15;
  Sh := 4; I := 1;
  While (C And 128) <> 0 Do
  Begin
    If (I >= Avail) Or (Sh > 25) Then Exit;
    C := Q^[I]; Inc(I);
    Sz := Sz Or ((C And 127) Shl Sh);
    Sh := Sh + 7;
  End;
  BaseOfs := 0;
  If T = OtOfsDelta Then
  Begin
    If I >= Avail Then Exit;
    C := Q^[I]; Inc(I);
    O := C And 127;
    While (C And 128) <> 0 Do
    Begin
      If (I >= Avail) Or (O > $FFFFFF) Then Exit;
      C := Q^[I]; Inc(I);
      O := ((O + 1) Shl 7) Or (C And 127);
    End;
    BaseOfs := O;
  End
  Else If T = OtRefDelta Then
  Begin
    If I + 20 > Avail Then Exit;
    OidFrom(Q, I, BaseId);
    I := I + 20;
  End
  Else If (T < 1) Or (T > 4) Then Exit;
  If (Sz < 0) Or (Sz > MaxObjSize) Then Exit;
  PackHdrParse := I;
End;

Function DeltaVint(P : PBytes; N : LongInt; Var I : LongInt) : LongInt;
Var V, Sh, C : LongInt;
Begin
  V := 0; Sh := 0;
  Repeat
    If I >= N Then
    Begin
      DeltaVint := -1;
      Exit;
    End;
    C := P^[I]; Inc(I);
    If Sh <= 28 Then V := V Or ((C And 127) Shl Sh);
    Sh := Sh + 7;
  Until (C And 128) = 0;
  DeltaVint := V;
End;

{ applique le delta Dl a Base -> O ; faux si le delta est invalide }
Function DeltaApply(Var Base, Dl : TBuf; Var O : TBuf) : Boolean;
Var I, BSz, RSz, C, Ofs, Sz : LongInt;
Begin
  DeltaApply := False;
  I := 0;
  BSz := DeltaVint(Dl.P, Dl.N, I);
  RSz := DeltaVint(Dl.P, Dl.N, I);
  If (BSz <> Base.N) Or (RSz < 0) Or (RSz > MaxObjSize) Then Exit;
  O.N := 0;
  If Not BufNeed(O, RSz + 1) Then Exit;
  While I < Dl.N Do
  Begin
    C := Dl.P^[I]; Inc(I);
    If (C And 128) <> 0 Then
    Begin
      Ofs := 0; Sz := 0;
      If (C And 1) <> 0 Then Begin If I >= Dl.N Then Exit; Ofs := Dl.P^[I]; Inc(I); End;
      If (C And 2) <> 0 Then Begin If I >= Dl.N Then Exit; Ofs := Ofs Or (Dl.P^[I] Shl 8); Inc(I); End;
      If (C And 4) <> 0 Then Begin If I >= Dl.N Then Exit; Ofs := Ofs Or (Dl.P^[I] Shl 16); Inc(I); End;
      If (C And 8) <> 0 Then Begin If I >= Dl.N Then Exit; Ofs := Ofs Or (Dl.P^[I] Shl 24); Inc(I); End;
      If (C And 16) <> 0 Then Begin If I >= Dl.N Then Exit; Sz := Dl.P^[I]; Inc(I); End;
      If (C And 32) <> 0 Then Begin If I >= Dl.N Then Exit; Sz := Sz Or (Dl.P^[I] Shl 8); Inc(I); End;
      If (C And 64) <> 0 Then Begin If I >= Dl.N Then Exit; Sz := Sz Or (Dl.P^[I] Shl 16); Inc(I); End;
      If Sz = 0 Then Sz := 65536;
      If (Ofs < 0) Or (Ofs + Sz > Base.N) Or (O.N + Sz > RSz) Then Exit;
      Move(Base.P^[Ofs], O.P^[O.N], Sz);
      O.N := O.N + Sz;
    End
    Else If C > 0 Then
    Begin
      If (I + C > Dl.N) Or (O.N + C > RSz) Then Exit;
      Move(Dl.P^[I], O.P^[O.N], C);
      O.N := O.N + C;
      I := I + C;
    End
    Else Exit;
    Breathe(64);
  End;
  DeltaApply := O.N = RSz;
End;

{ pack en cours de reception (memoire) : lu par PackGet avec K = KIn }
Var
  InPk : ^TBuf;                        { octets du pack recu }
  InPkStart : LongInt;                 { debut du pack dans InPk }

Function ObjRead(Const H : TOid; Var T : LongInt; Var D : TBuf) : Boolean; Forward;
Function InRefBase(Const H : TOid; Var Ofs : LongInt) : Boolean; Forward;

{ objet a la position Ofs du pack K (ou du pack recu) -> type et contenu }
Function PackGet(K, Ofs : LongInt; Var T : LongInt; Var D : TBuf; Depth : LongInt) : Boolean;
Var Q : Array[0..63] Of Byte; N, HL, Sz, BO, Used, BT, BOfs : LongInt; BI : TOid; Base, Dl : TBuf;
    Ok, InBase : Boolean;
Begin
  PackGet := False;
  If Depth > 60 Then
  Begin
    ObjErr := 'cha'#140'ne de deltas trop longue';
    Exit;
  End;
  If DcGet(K, Ofs, T, D) Then
  Begin
    PackGet := True;
    Exit;
  End;
  If K = KIn Then
  Begin
    N := MinI(64, InPk^.N - (InPkStart + Ofs));
    If N <= 0 Then Exit;
    Move(InPk^.P^[InPkStart + Ofs], Q[0], N);
  End
  Else
  Begin
    N := PReadAt(Packs[K].H, Ofs, @Q, MinI(64, Packs[K].Size - Ofs));
    If N <= 0 Then Exit;
  End;
  HL := PackHdrParse(@Q, N, T, Sz, BO, BI);
  If HL = 0 Then
  Begin
    ObjErr := 'en-t'#136'te d''objet invalide';
    Exit;
  End;
  BufInit(Dl);
  ZRaw := False;
  If K = KIn Then ZSrcMem(InPk^.P, InPkStart + Ofs + HL, InPk^.N - (InPkStart + Ofs + HL))
  Else ZSrcFile(Packs[K].H, Ofs + HL);
  If T >= OtOfsDelta Then
  Begin
    Ok := ZRun(Dl, Sz, Used) And (Dl.N = Sz);
    If Not Ok Then
    Begin
      BufFree(Dl);
      ObjErr := 'delta illisible (zlib)';
      Exit;
    End;
    BufInit(Base);
    If T = OtOfsDelta Then
    Begin
      If (BO <= 0) Or (BO > Ofs) Then Ok := False
      Else Ok := PackGet(K, Ofs - BO, BT, Base, Depth + 1);
    End
    Else
    Begin
      InBase := False;
      If K = KIn Then InBase := InRefBase(BI, BOfs);
      If InBase Then Ok := PackGet(KIn, BOfs, BT, Base, Depth + 1)
      Else Ok := ObjRead(BI, BT, Base);
    End;
    If Ok Then Ok := DeltaApply(Base, Dl, D);
    BufFree(Base); BufFree(Dl);
    If Not Ok Then
    Begin
      If ObjErr = '' Then ObjErr := 'delta invalide';
      Exit;
    End;
    T := BT;
  End
  Else
  Begin
    D.N := 0;
    If Not BufNeed(D, Sz + 1) Then Exit;
    If Sz > 0 Then
      If Not ZRun(D, Sz, Used) Then
      Begin
        ObjErr := 'objet illisible (zlib)';
        Exit;
      End;
    If D.N <> Sz Then
    Begin
      ObjErr := 'taille d''objet incorrecte';
      Exit;
    End;
  End;
  DcPut(K, Ofs, T, D);
  PackGet := True;
End;

Function LoosePath(Const H : TOid) : String;
Var S : String;
Begin
  S := OidHex(H);
  LoosePath := GitDir + '\objects\' + Copy(S, 1, 2) + '\' + Copy(S, 3, 38);
End;

{ objet libre : zlib de "type taille\0contenu" }
Function LooseRead(Const H : TOid; Var T : LongInt; Var D : TBuf) : Boolean;
Var F, O : TBuf; Used, I, Sz : LongInt; S : String;
Begin
  LooseRead := False;
  BufInit(F); BufInit(O);
  If FileLoad(LoosePath(H), F, MaxObjSize) Then
    If ZInflate(F.P, 0, F.N, O, Used) Then
    Begin
      I := 0; S := '';
      While (I < O.N) And (I < 40) And (O.P^[I] <> 0) Do
      Begin
        S := S + Chr(O.P^[I]);
        Inc(I);
      End;
      If (I < O.N) And (Pos(' ', S) > 0) Then
      Begin
        T := TypeOfName(Copy(S, 1, Pos(' ', S) - 1));
        Sz := SVal(Copy(S, Pos(' ', S) + 1, 20), -1);
        If (T > 0) And (Sz = O.N - I - 1) Then
        Begin
          D.N := 0;
          BufMem(D, @O.P^[I + 1], Sz);
          LooseRead := D.N = Sz;
        End;
      End;
    End;
  BufFree(F); BufFree(O);
End;

{ lit un objet du depot ouvert (packs puis objets libres) }
Function ObjRead(Const H : TOid; Var T : LongInt; Var D : TBuf) : Boolean;
Var K, O : LongInt;
Begin
  ObjRead := False;
  D.N := 0;
  For K := 0 To PackN - 1 Do
  Begin
    O := PackFind(K, H);
    If O >= 0 Then
    Begin
      ObjRead := PackGet(K, O, T, D, 0);
      Exit;
    End;
  End;
  ObjRead := LooseRead(H, T, D);
End;

Function ObjExists(Const H : TOid) : Boolean;
Var K : LongInt;
Begin
  ObjExists := True;
  For K := 0 To PackN - 1 Do
    If PackFind(K, H) >= 0 Then Exit;
  ObjExists := PIsFile(LoosePath(H));
End;

{ type d'un objet sans tout le lire si possible ; 0 s'il manque }
Function ObjType(Const H : TOid) : LongInt;
Var T : LongInt; D : TBuf;
Begin
  ObjType := 0;
  BufInit(D);
  If ObjRead(H, T, D) Then ObjType := T;
  BufFree(D);
End;

{ ==================================================================== }
{ Ensembles d'empreintes (table de hachage ouverte)                     }
{ ==================================================================== }

Type
  TOids = Array[0..$3FFFFFF] Of TOid;
  POids = ^TOids;
  TOidSet = Record
    K : POids;
    V : PLongs;                        { valeur associee (index...) }
    Used : PBytes;
    Cap, N : LongInt;
  End;

Procedure SetInit(Var S : TOidSet; Cap : LongInt);
Var C : LongInt;
Begin
  C := 256;
  While C < Cap * 2 Do C := C * 2;
  S.Cap := C; S.N := 0;
  GetMem(S.K, C * 20); GetMem(S.V, C * 4); GetMem(S.Used, C);
  If (S.K = Nil) Or (S.V = Nil) Or (S.Used = Nil) Then
  Begin
    BufOom := True;
    S.Cap := 0;
    Exit;
  End;
  FillChar(S.Used^[0], C, 0);
End;

Procedure SetFree(Var S : TOidSet);
Begin
  If S.Cap > 0 Then
  Begin
    FreeMem(S.K, S.Cap * 20); FreeMem(S.V, S.Cap * 4); FreeMem(S.Used, S.Cap);
  End;
  S.Cap := 0; S.N := 0;
End;

Function SetSlot(Var S : TOidSet; Const H : TOid) : LongInt;
Var I : LongInt;
Begin
  I := (H[0] Or (H[1] Shl 8) Or (H[2] Shl 16)) And (S.Cap - 1);
  While (S.Used^[I] <> 0) And Not OidEq(S.K^[I], H) Do I := (I + 1) And (S.Cap - 1);
  SetSlot := I;
End;

Procedure SetGrow(Var S : TOidSet);
Var O : TOidSet; I, J : LongInt;
Begin
  O := S;
  SetInit(S, O.Cap);
  If S.Cap = 0 Then
  Begin
    S := O;
    Exit;
  End;
  For I := 0 To O.Cap - 1 Do
    If O.Used^[I] <> 0 Then
    Begin
      J := SetSlot(S, O.K^[I]);
      S.K^[J] := O.K^[I]; S.V^[J] := O.V^[I]; S.Used^[J] := 1;
      Inc(S.N);
    End;
  SetFree(O);
End;

Function SetHas(Var S : TOidSet; Const H : TOid) : Boolean;
Begin
  SetHas := False;
  If S.Cap = 0 Then Exit;
  SetHas := S.Used^[SetSlot(S, H)] <> 0;
End;

Function SetGet(Var S : TOidSet; Const H : TOid; Var V : LongInt) : Boolean;
Var I : LongInt;
Begin
  SetGet := False;
  If S.Cap = 0 Then Exit;
  I := SetSlot(S, H);
  If S.Used^[I] = 0 Then Exit;
  V := S.V^[I];
  SetGet := True;
End;

{ ajoute ; faux s'il y etait deja }
Function SetAdd(Var S : TOidSet; Const H : TOid; V : LongInt) : Boolean;
Var I : LongInt;
Begin
  SetAdd := False;
  If S.Cap = 0 Then Exit;
  If (S.N + 1) * 2 > S.Cap Then SetGrow(S);
  I := SetSlot(S, H);
  If S.Used^[I] <> 0 Then Exit;
  S.K^[I] := H; S.V^[I] := V; S.Used^[I] := 1;
  Inc(S.N);
  SetAdd := True;
End;

{ --- listes d'empreintes --- }
Type
  TOidList = Record
    A : POids;
    N, Cap : LongInt;
  End;

Procedure ListInit(Var L : TOidList);
Begin
  L.A := Nil; L.N := 0; L.Cap := 0;
End;

Procedure ListFree(Var L : TOidList);
Begin
  If L.A <> Nil Then FreeMem(L.A, L.Cap * 20);
  L.A := Nil; L.N := 0; L.Cap := 0;
End;

Procedure ListAdd(Var L : TOidList; Const H : TOid);
Var Q : POids; C : LongInt;
Begin
  If L.N >= L.Cap Then
  Begin
    C := L.Cap * 2;
    If C < 64 Then C := 64;
    GetMem(Q, C * 20);
    If Q = Nil Then
    Begin
      BufOom := True;
      Exit;
    End;
    If L.N > 0 Then Move(L.A^[0], Q^[0], L.N * 20);
    If L.A <> Nil Then FreeMem(L.A, L.Cap * 20);
    L.A := Q; L.Cap := C;
  End;
  L.A^[L.N] := H;
  Inc(L.N);
End;

{ --- commits et arbres --- }

{ arbre et parents d'un commit (contenu D) }
Procedure CommitParse(Var D : TBuf; Var Tree : TOid; Var Par : TOidList);
Var P : LongInt; S : String; H : TOid;
Begin
  Tree := OidZero;
  P := 0;
  While BufLine(D, P, S) Do
  Begin
    If S = '' Then Exit;
    If Copy(S, 1, 5) = 'tree ' Then Dummy := Ord(OidParse(Copy(S, 6, 40), Tree))
    Else If Copy(S, 1, 7) = 'parent ' Then
    Begin
      If OidParse(Copy(S, 8, 40), H) Then ListAdd(Par, H);
    End
    Else If (Copy(S, 1, 7) = 'author ') Or (Copy(S, 1, 10) = 'committer ') Then Exit;
  End;
End;

{ cible et type d'une etiquette annotee }
Function TagTarget(Var D : TBuf; Var H : TOid; Var T : LongInt) : Boolean;
Var P : LongInt; S : String; Ok : Boolean;
Begin
  P := 0; Ok := False; T := 0;
  While BufLine(D, P, S) And (S <> '') Do
  Begin
    If Copy(S, 1, 7) = 'object ' Then Ok := OidParse(Copy(S, 8, 40), H)
    Else If Copy(S, 1, 5) = 'type ' Then T := TypeOfName(Copy(S, 6, 10));
  End;
  TagTarget := Ok;
End;

{ ==================================================================== }
{ Connexion : entree (tampon Inb), sortie (Outb), lignes pkt-line,      }
{ bandes laterales (side-band, side-band-64k)                           }
{ ==================================================================== }

Var
  SrvRun, SrvStop : Boolean;
  SrvMsg : String;
  SrvGitPort, SrvHttpPort : LongInt;   { ports utilises (parametres ou /PORT:) }
  CSock, CIp : LongInt;                { connexion en cours }
  CHttp : Boolean;                     { entree : corps HTTP en memoire }
  Inb, Outb : TBuf;
  InP : LongInt;                       { position de lecture dans Inb }
  CDead : Boolean;                     { connexion perdue }
  CLast : LongInt;                     { derniere activite (ms) }
  SbMode : LongInt;                    { 0 : sans bande ; 1 : side-band ; 2 : side-band-64k }
  NoProgress : Boolean;
  InMax : LongInt;                     { taille permise de l'entree }
  { etat montre par la fenetre (chaines courtes seulement) }
  CurOn : Boolean;
  CProbe : Boolean;                    { connexion : sonde de GITSRV /STATUS }
  CurProto : String[8];
  CurSvc : String[20];
  CurRepo : String[44];
  CurUser : String[32];
  CurT0, CurIn, CurOut : LongInt;
  StatConn, StatFetch, StatPush, StatRefused, StatAuthFail : LongInt;
  StatBytesOut, StatBytesIn : LongInt;
  { connexions recentes (fenetre) }
  RecLine : Array[0..7] Of String[100];
  RecSeq : LongInt;
  RepoDirty : Boolean;                 { la liste des depots a change }

Procedure RecAdd(S : String);
Begin
  RecLine[RecSeq And 7] := Copy(HourStr + ' ' + S, 1, 100);
  Inc(RecSeq);
End;

{ plus de donnees du reseau dans Inb ; faux a la fin de la connexion,
  apres 60 s sans rien, si le serveur s'arrete ou si l'entree est trop
  grande }
Function NetMore : Boolean;
Var R : LongInt;
Begin
  NetMore := False;
  If CHttp Or CDead Then Exit;
  If Inb.N >= InMax Then
  Begin
    CDead := True;
    Exit;
  End;
  If Not BufNeed(Inb, Inb.N + 65536) Then
  Begin
    CDead := True;
    Exit;
  End;
  Repeat
    R := PRecv(CSock, @Inb.P^[Inb.N], MinI(65536, Inb.Cap - Inb.N));
    If R > 0 Then
    Begin
      Inb.N := Inb.N + R;
      CurIn := CurIn + R;
      StatBytesIn := StatBytesIn + R;
      CLast := PTicks;
      NetMore := True;
      Exit;
    End;
    If (R = 0) Or (R = -2) Then
    Begin
      CDead := True;
      Exit;
    End;
    If SrvStop Or (PTicks - CLast > 60000) Then
    Begin
      CDead := True;
      Exit;
    End;
    Dummy := Ord(PWait(CSock, False, 250));
  Until False;
End;

Function ZPullMore : Boolean;
Begin
  ZPullMore := NetMore;
End;

{ au moins N octets disponibles a partir de InP }
Function InNeed(N : LongInt) : Boolean;
Begin
  While Inb.N - InP < N Do
    If Not NetMore Then
    Begin
      InNeed := False;
      Exit;
    End;
  InNeed := True;
End;

Procedure OutFlush;
Var K, R, T : LongInt;
Begin
  K := 0;
  T := PTicks;
  While (K < Outb.N) And Not CDead Do
  Begin
    R := PSend(CSock, @Outb.P^[K], Outb.N - K);
    If R < 0 Then CDead := True
    Else If R > 0 Then
    Begin
      K := K + R;
      CurOut := CurOut + R;
      StatBytesOut := StatBytesOut + R;
      T := PTicks;
    End
    Else
    Begin
      If SrvStop Or (PTicks - T > 60000) Then CDead := True
      Else Dummy := Ord(PWait(CSock, True, 250));
    End;
  End;
  Outb.N := 0;
End;

Procedure OutMem(P : PBytes; N : LongInt);
Begin
  BufMem(Outb, P, N);
  If Outb.N >= 65536 Then OutFlush;
End;

Procedure OutStr(S : String);
Begin
  If S <> '' Then OutMem(@S[1], Length(S));
End;

Function Hex4(V : LongInt) : String;
Begin
  Hex4 := HexB(V Shr 8) + HexB(V);
End;

{ ligne pkt-line (longueur en 4 chiffres hexadecimaux, puis le texte) }
Procedure PktOut(S : String);
Begin
  OutStr(Hex4(Length(S) + 4) + S);
End;

Procedure PktFlush;
Begin
  OutStr('0000');
End;

{ donnees sur une bande (1 : pack, 2 : progression, 3 : erreur) }
Procedure SbOut(Band : LongInt; P : PBytes; N : LongInt);
Var Mx, K, L : LongInt; B : Byte;
Begin
  If SbMode = 0 Then
  Begin
    If Band = 1 Then OutMem(P, N);
    Exit;
  End;
  If SbMode = 2 Then Mx := 65515 Else Mx := 995;
  K := 0;
  While K < N Do
  Begin
    L := MinI(Mx, N - K);
    OutStr(Hex4(L + 5));
    B := Band;
    OutMem(@B, 1);
    OutMem(@P^[K], L);
    K := K + L;
  End;
End;

Procedure SbMsg(S : String);
Begin
  If (SbMode = 0) Or NoProgress Then Exit;
  SbOut(2, @S[1], Length(S));
End;

{ lit une ligne pkt-line : Flush vrai pour 0000 (et 0001) ; S : au plus
  255 premiers octets, sans le saut de ligne final ; faux si la
  connexion est perdue ou la ligne invalide }
Function PktRead(Var S : String; Var Flush : Boolean) : Boolean;
Var L, K, V : LongInt;
Begin
  PktRead := False;
  S := ''; Flush := False;
  If Not InNeed(4) Then Exit;
  L := 0;
  For K := 0 To 3 Do
  Begin
    V := HexVal(Chr(Inb.P^[InP + K]));
    If V < 0 Then Exit;
    L := L * 16 + V;
  End;
  InP := InP + 4;
  If L < 4 Then
  Begin
    Flush := (L = 0) Or (L = 1);
    PktRead := L <> 3;
    Exit;
  End;
  L := L - 4;
  If Not InNeed(L) Then Exit;
  { copie directe (Move) : la ligne peut contenir un \0 (capacites) }
  K := MinI(L, 255);
  If K > 0 Then Move(Inb.P^[InP], S[1], K);
  S[0] := Chr(K);
  InP := InP + L;
  If (S <> '') And (S[Length(S)] = #10) Then Delete(S, Length(S), 1);
  PktRead := True;
End;

{ ==================================================================== }
{ Annonce des references (git-upload-pack et git-receive-pack)          }
{ ==================================================================== }

Var
  Refs : PRefs;                        { references du depot ouvert }

Const
  SvcUpload = 1; SvcReceive = 2;

Function OpenRepo(Nm : String) : Boolean;
Begin
  GitDir := RepoDir(Nm);
  PacksOpen;
  RefsLoad(Refs^);
  OpenRepo := True;
End;

Procedure CloseRepo;
Begin
  PacksClose;
End;

Procedure Advertise(Svc : LongInt);
Var Caps, Hd : String; K, T, PT, Depth : LongInt; First, Ok : Boolean; D : TBuf; H : TOid;
Begin
  If Svc = SvcUpload Then
  Begin
    Caps := 'multi_ack_detailed multi_ack side-band-64k side-band no-progress';
    Hd := HeadTarget;
    If (Hd <> '') And (RefsFind(Refs^, Hd) >= 0) Then Caps := Caps + ' symref=HEAD:' + Hd;
    Caps := Caps + ' agent=gitsrv/' + AppVer + '-OS2-Zero';
  End
  Else Caps := 'report-status delete-refs no-thin quiet agent=gitsrv/' + AppVer + '-OS2-Zero';
  First := True;
  If Svc = SvcUpload Then
  Begin
    K := RefsFind(Refs^, HeadTarget);
    If K >= 0 Then
    Begin
      PktOut(OidHex(Refs^.Oid[K]) + ' HEAD'#0 + Caps + #10);
      First := False;
    End;
  End;
  BufInit(D);
  For K := 0 To Refs^.N - 1 Do
  Begin
    If First Then PktOut(OidHex(Refs^.Oid[K]) + ' ' + Refs^.Name[K] + #0 + Caps + #10)
    Else PktOut(OidHex(Refs^.Oid[K]) + ' ' + Refs^.Name[K] + #10);
    First := False;
    { etiquette annotee : sa cible (ligne "^" + accolades) }
    If (Svc = SvcUpload) And (Copy(Refs^.Name[K], 1, 10) = 'refs/tags/') Then
      If ObjRead(Refs^.Oid[K], T, D) And (T = OtTag) Then
      Begin
        Ok := True; Depth := 0;
        While Ok And (T = OtTag) And (Depth < 8) Do
        Begin
          Ok := TagTarget(D, H, PT);
          If Ok Then Ok := ObjRead(H, T, D);
          Inc(Depth);
        End;
        If Ok And (T <> OtTag) Then PktOut(OidHex(H) + ' ' + Refs^.Name[K] + '^{}'#10);
      End;
  End;
  BufFree(D);
  If First Then PktOut(OidHex(OidZero) + ' capabilities^{}'#0 + Caps + #10);
  PktFlush;
End;

{ ==================================================================== }
{ git-upload-pack : negociation, objets a envoyer, pack fait a la volee }
{ ==================================================================== }

Var
  UpErr : String;
  Sent : TOidSet;                      { objets deja mis dans la liste }
  Unin : TOidSet;                      { objets que le client a deja }
  OutL : TOidList;                     { objets a envoyer, dans l'ordre }

{ parcourt l'arbre H : Mark vrai -> marque tout dans Unin ; sinon ajoute a
  OutL ce qui n'est ni dans Unin ni deja envoye }
Function WalkTree(Const H : TOid; Mark : Boolean; Depth : LongInt) : Boolean;
Var D : TBuf; T, I, J, Md : LongInt; E : TOid; IsDir, IsSub : Boolean;
Begin
  WalkTree := False;
  If Depth > 64 Then
  Begin
    UpErr := 'arbre trop profond';
    Exit;
  End;
  If Mark Then
  Begin
    If Not SetAdd(Unin, H, 0) Then
    Begin
      WalkTree := True;
      Exit;
    End;
  End
  Else
  Begin
    If SetHas(Unin, H) Or SetHas(Sent, H) Then
    Begin
      WalkTree := True;
      Exit;
    End;
    Dummy := Ord(SetAdd(Sent, H, 0));
    ListAdd(OutL, H);
  End;
  BufInit(D);
  If Not ObjRead(H, T, D) Or (T <> OtTree) Then
  Begin
    BufFree(D);
    UpErr := 'arbre illisible ' + OidHex(H) + ' (' + ObjErr + ')';
    Exit;
  End;
  I := 0;
  While I < D.N Do
  Begin
    { mode en octal, espace, nom, \0, empreinte de 20 octets }
    Md := 0;
    While (I < D.N) And (D.P^[I] <> 32) Do
    Begin
      Md := Md * 8 + (D.P^[I] - 48);
      Inc(I);
    End;
    J := I;
    While (J < D.N) And (D.P^[J] <> 0) Do Inc(J);
    If J + 21 > D.N Then
    Begin
      BufFree(D);
      UpErr := 'arbre invalide ' + OidHex(H);
      Exit;
    End;
    OidFrom(D.P, J + 1, E);
    I := J + 21;
    IsDir := (Md And $F000) = $4000;
    IsSub := (Md And $F000) = $E000;
    If IsDir Then
    Begin
      If Not WalkTree(E, Mark, Depth + 1) Then
      Begin
        BufFree(D);
        Exit;
      End;
    End
    Else If Not IsSub Then
    Begin
      If Mark Then Dummy := Ord(SetAdd(Unin, E, 0))
      Else If Not SetHas(Unin, E) And Not SetHas(Sent, E) Then
      Begin
        Dummy := Ord(SetAdd(Sent, E, 0));
        ListAdd(OutL, E);
      End;
    End;
  End;
  BufFree(D);
  WalkTree := True;
End;

{ liste des objets a envoyer : atteints depuis Wants, moins l'historique
  des Haves communs (commits) et les arbres des commits de bordure }
Function Enumerate(Var Wants, Haves : TOidList) : Boolean;
Var UninC, Bnd : TOidSet; Q, Trees, BndL : TOidList; Par : TOidList; D : TBuf; H, Tr : TOid;
    I, K, T : LongInt; Ok : Boolean;
Begin
  Enumerate := False;
  SetInit(UninC, 1024); SetInit(Bnd, 64);
  ListInit(Q); ListInit(Trees); ListInit(BndL); ListInit(Par);
  BufInit(D);
  Ok := True;
  { historique commun : tous les ancetres des Haves }
  For I := 0 To Haves.N - 1 Do ListAdd(Q, Haves.A^[I]);
  I := 0;
  While Ok And (I < Q.N) Do
  Begin
    H := Q.A^[I];
    Inc(I);
    If SetAdd(UninC, H, 0) Then
      If ObjRead(H, T, D) And (T = OtCommit) Then
      Begin
        Par.N := 0;
        CommitParse(D, Tr, Par);
        For K := 0 To Par.N - 1 Do
          If Not SetHas(UninC, Par.A^[K]) Then ListAdd(Q, Par.A^[K]);
      End;
  End;
  { commits demandes }
  Q.N := 0;
  For I := 0 To Wants.N - 1 Do ListAdd(Q, Wants.A^[I]);
  I := 0;
  While Ok And (I < Q.N) Do
  Begin
    H := Q.A^[I];
    Inc(I);
    If SetHas(UninC, H) Or SetHas(Sent, H) Then Continue;
    If Not ObjRead(H, T, D) Then
    Begin
      UpErr := 'objet illisible ' + OidHex(H) + ' (' + ObjErr + ')';
      Ok := False;
      Break;
    End;
    If T = OtTree Then
    Begin
      { un arbre demande directement : parcouru avec les autres }
      ListAdd(Trees, H);
      Continue;
    End;
    Dummy := Ord(SetAdd(Sent, H, 0));
    ListAdd(OutL, H);
    If T = OtCommit Then
    Begin
      Par.N := 0;
      CommitParse(D, Tr, Par);
      ListAdd(Trees, Tr);
      For K := 0 To Par.N - 1 Do
        If SetHas(UninC, Par.A^[K]) Then
        Begin
          If SetAdd(Bnd, Par.A^[K], 0) Then ListAdd(BndL, Par.A^[K]);
        End
        Else If Not SetHas(Sent, Par.A^[K]) Then ListAdd(Q, Par.A^[K]);
    End
    Else If T = OtTag Then
    Begin
      If TagTarget(D, Tr, K) Then ListAdd(Q, Tr);
    End;
    Breathe(256);
  End;
  { arbres de la bordure : deja chez le client }
  For I := 0 To BndL.N - 1 Do
    If Ok Then
      If ObjRead(BndL.A^[I], T, D) And (T = OtCommit) Then
      Begin
        Par.N := 0;
        CommitParse(D, Tr, Par);
        If Not OidIsZero(Tr) Then Ok := WalkTree(Tr, True, 0);
      End;
  { arbres et fichiers des commits envoyes }
  For I := 0 To Trees.N - 1 Do
    If Ok Then
    Begin
      Tr := Trees.A^[I];
      If Not OidIsZero(Tr) Then Ok := WalkTree(Tr, False, 0);
    End;
  BufFree(D);
  SetFree(UninC); SetFree(Bnd);
  ListFree(Q); ListFree(Trees); ListFree(BndL); ListFree(Par);
  If BufOom And Ok Then
  Begin
    UpErr := 'm'#130'moire insuffisante';
    Ok := False;
  End;
  Enumerate := Ok;
End;

{ --- pack envoye : empreinte en continu, donnees sur la bande 1 --- }
Var
  PkSha : TSha1;
  PkBuf : TBuf;

Procedure PkOut(P : PBytes; N : LongInt);
Begin
  Sha1Upd(PkSha, P, N);
  BufMem(PkBuf, P, N);
  If PkBuf.N >= 32768 Then
  Begin
    SbOut(1, PkBuf.P, PkBuf.N);
    PkBuf.N := 0;
  End;
End;

{ en-tete d'objet de pack : type et taille }
Procedure PkObjHdr(Var O : TBuf; T, Sz : LongInt);
Var C : LongInt;
Begin
  C := (T Shl 4) Or (Sz And 15);
  Sz := Sr(Sz, 4);
  While Sz > 0 Do
  Begin
    BufByte(O, C Or 128);
    C := Sz And 127;
    Sz := Sr(Sz, 7);
  End;
  BufByte(O, C);
End;

Function SendPack : Boolean;
Var I, T, Last, Pct : LongInt; D, Z : TBuf; H : TOid; Hd : Array[0..11] Of Byte;
Begin
  SendPack := False;
  BufInit(D); BufInit(Z); BufInit(PkBuf);
  SbMsg('GITSRV (OS2-Zero) : ' + IStr(OutL.N) + ' objet(s) a envoyer, sans deltas.'#10);
  Sha1Init(PkSha);
  Hd[0] := Ord('P'); Hd[1] := Ord('A'); Hd[2] := Ord('C'); Hd[3] := Ord('K');
  Hd[4] := 0; Hd[5] := 0; Hd[6] := 0; Hd[7] := 2;
  Hd[8] := Sr(OutL.N, 24); Hd[9] := Sr(OutL.N, 16) And 255; Hd[10] := Sr(OutL.N, 8) And 255; Hd[11] := OutL.N And 255;
  PkOut(@Hd, 12);
  Last := PTicks;
  For I := 0 To OutL.N - 1 Do
  Begin
    If Not ObjRead(OutL.A^[I], T, D) Then
    Begin
      UpErr := 'objet illisible ' + OidHex(OutL.A^[I]) + ' (' + ObjErr + ')';
      BufFree(D); BufFree(Z); BufFree(PkBuf);
      Exit;
    End;
    Z.N := 0;
    PkObjHdr(Z, T, D.N);
    ZDeflate(D.P, 0, D.N, Z);
    PkOut(Z.P, Z.N);
    If CDead Then Break;
    If (PTicks - Last > 1000) Or (I = OutL.N - 1) Then
    Begin
      Pct := ((I + 1) * 100) Div OutL.N;
      If I = OutL.N - 1 Then
        SbMsg('Envoi des objets : 100% (' + IStr(OutL.N) + '/' + IStr(OutL.N) + '), fait.'#10)
      Else SbMsg('Envoi des objets : ' + IStr(Pct) + '% (' + IStr(I + 1) + '/' + IStr(OutL.N) + ')'#13);
      Last := PTicks;
    End;
  End;
  If BufOom Then UpErr := 'm'#130'moire insuffisante';
  Sha1Final(PkSha, H);
  BufMem(PkBuf, @H, 20);
  SbOut(1, PkBuf.P, PkBuf.N);
  PkBuf.N := 0;
  If SbMode > 0 Then PktFlush;
  OutFlush;
  BufFree(D); BufFree(Z); BufFree(PkBuf);
  SendPack := Not CDead And Not BufOom;
End;

{ Stateless : requete HTTP (une seule ronde de negociation par requete) }
Function UploadPack(Stateless : Boolean) : Boolean;
Var S, Caps : String; Flush, Done, Ok : Boolean; Wants, Haves : TOidList; H, LastCommon : TOid; K, NHave, MultiAck : LongInt;
    HvSet : TOidSet;
Begin
  UploadPack := False;
  UpErr := '';
  SbMode := 0; NoProgress := False; MultiAck := 0;
  If Not Stateless Then
  Begin
    Advertise(SvcUpload);
    OutFlush;
  End;
  ListInit(Wants); ListInit(Haves);
  { want <oid> [capacites] ... 0000 }
  Ok := True;
  Repeat
    If Not PktRead(S, Flush) Then
    Begin
      { ls-remote : le client part apres l'annonce }
      ListFree(Wants); ListFree(Haves);
      UploadPack := Wants.N = 0;
      Exit;
    End;
    If Flush Then Break;
    If Copy(S, 1, 5) = 'want ' Then
    Begin
      If Not OidParse(Copy(S, 6, 40), H) Then Ok := False
      Else
      Begin
        If Wants.N = 0 Then
        Begin
          Caps := ' ' + Copy(S, 46, 255) + ' ';
          If Pos(' side-band-64k ', Caps) > 0 Then SbMode := 2
          Else If Pos(' side-band ', Caps) > 0 Then SbMode := 1;
          NoProgress := Pos(' no-progress ', Caps) > 0;
          If Pos(' multi_ack_detailed ', Caps) > 0 Then MultiAck := 2
          Else If Pos(' multi_ack ', Caps) > 0 Then MultiAck := 1;
        End;
        If Not ObjExists(H) Then
        Begin
          PktOut('ERR upload-pack: not our ref ' + OidHex(H));
          OutFlush;
          ListFree(Wants); ListFree(Haves);
          UpErr := 'objet demand'#130' inconnu';
          Exit;
        End;
        ListAdd(Wants, H);
      End;
    End
    Else If (Copy(S, 1, 8) = 'shallow ') Or (Copy(S, 1, 7) = 'deepen ') Or (Copy(S, 1, 7) = 'deepen-') Then
    Begin
      PktOut('ERR GITSRV : clones partiels (--depth) non pris en charge');
      OutFlush;
      ListFree(Wants); ListFree(Haves);
      UpErr := 'clone partiel refus'#130;
      Exit;
    End
    Else If Copy(S, 1, 7) <> 'filter ' Then Ok := False;
  Until Not Ok;
  If Not Ok Or (Wants.N = 0) Then
  Begin
    ListFree(Wants); ListFree(Haves);
    UploadPack := Wants.N = 0;
    If Not Ok Then UpErr := 'demande invalide';
    Exit;
  End;
  { negociation (comme git upload-pack) : avec multi_ack_detailed, "ACK x
    common" pour chaque objet commun, NAK a chaque 0000 ; sans, ACK pour
    le premier commun ; "done" -> ACK du dernier commun ou NAK ; sans
    etat (HTTP), la requete se termine au premier 0000 }
  Done := False; NHave := 0;
  SetInit(HvSet, 256);
  Repeat
    If Not PktRead(S, Flush) Then
    Begin
      ListFree(Wants); ListFree(Haves); SetFree(HvSet);
      UpErr := 'connexion perdue pendant la n'#130'gociation';
      Exit;
    End;
    If Flush Then
    Begin
      If (Haves.N = 0) Or (MultiAck > 0) Then PktOut('NAK'#10);
      OutFlush;
      If Stateless Then
      Begin
        ListFree(Wants); ListFree(Haves); SetFree(HvSet);
        UploadPack := True;
        Exit;
      End;
    End
    Else If Copy(S, 1, 5) = 'have ' Then
    Begin
      Inc(NHave);
      If OidParse(Copy(S, 6, 40), H) Then
        If ObjExists(H) Then
        Begin
          If SetAdd(HvSet, H, 0) Then ListAdd(Haves, H);
          LastCommon := H;
          If MultiAck = 2 Then PktOut('ACK ' + OidHex(H) + ' common'#10)
          Else If MultiAck = 1 Then PktOut('ACK ' + OidHex(H) + ' continue'#10)
          Else If Haves.N = 1 Then PktOut('ACK ' + OidHex(H) + #10);
        End;
    End
    Else If S = 'done' Then
    Begin
      If Haves.N = 0 Then PktOut('NAK'#10)
      Else If MultiAck > 0 Then PktOut('ACK ' + OidHex(LastCommon) + #10);
      Done := True;
    End
    Else
    Begin
      ListFree(Wants); ListFree(Haves); SetFree(HvSet);
      UpErr := 'ligne inattendue';
      Exit;
    End;
  Until Done;
  SetFree(HvSet);
  OutFlush;
  SetInit(Sent, 4096); SetInit(Unin, 4096); ListInit(OutL);
  If Enumerate(Wants, Haves) Then UploadPack := SendPack
  Else
  Begin
    If SbMode > 0 Then
    Begin
      S := 'GITSRV : ' + UpErr + #10;
      SbOut(3, @S[1], Length(S));
      PktFlush;
    End
    Else PktOut('ERR GITSRV : ' + UpErr);
    OutFlush;
  End;
  K := OutL.N;
  If Haves.N > 0 Then RecAdd('envoi de ' + IStr(K) + ' objet(s), ' + IStr(Haves.N) + ' commun(s)')
  Else RecAdd('envoi de ' + IStr(K) + ' objet(s) (clone)');
  SetFree(Sent); SetFree(Unin); ListFree(OutL);
  ListFree(Wants); ListFree(Haves);
  Inc(StatFetch);
End;

{ ==================================================================== }
{ git-receive-pack : pack recu, index v2, mise a jour des references    }
{ ==================================================================== }

Const
  MaxRxObj = 500000;
  MaxCmd = 64;

Var
  RxN, RxCap : LongInt;
  RxOfs, RxType, RxCrc : PLongs;
  RxOid : POids;
  RxDone : PBytes;
  RxMap : TOidSet;                     { empreinte -> rang dans le pack recu }
  ThinSet : TOidSet;                   { bases prises dans le depot (pack "mince") }
  ThinL : TOidList;
  RxPackOid : TOid;                    { empreinte (nom) du pack ecrit }
  RxStored : LongInt;                  { objets ecrits }

Function InRefBase(Const H : TOid; Var Ofs : LongInt) : Boolean;
Var I : LongInt;
Begin
  InRefBase := False;
  If SetGet(RxMap, H, I) Then
  Begin
    Ofs := RxOfs^[I];
    InRefBase := True;
  End
  Else If SetAdd(ThinSet, H, 0) Then ListAdd(ThinL, H);
End;

Procedure RxFree;
Begin
  If RxCap > 0 Then
  Begin
    FreeMem(RxOfs, RxCap * 4); FreeMem(RxType, RxCap * 4); FreeMem(RxCrc, RxCap * 4);
    FreeMem(RxOid, RxCap * 20); FreeMem(RxDone, RxCap);
  End;
  RxCap := 0; RxN := 0;
  SetFree(RxMap); SetFree(ThinSet); ListFree(ThinL);
End;

Function RxAlloc(N : LongInt) : Boolean;
Begin
  RxAlloc := False;
  RxCap := N + 1024; RxN := 0;
  GetMem(RxOfs, RxCap * 4); GetMem(RxType, RxCap * 4); GetMem(RxCrc, RxCap * 4);
  GetMem(RxOid, RxCap * 20); GetMem(RxDone, RxCap);
  If (RxOfs = Nil) Or (RxType = Nil) Or (RxCrc = Nil) Or (RxOid = Nil) Or (RxDone = Nil) Then Exit;
  SetInit(RxMap, N + 16); SetInit(ThinSet, 64); ListInit(ThinL);
  RxAlloc := RxMap.Cap > 0;
End;

{ tri des rangs par empreinte (tas) }
Var
  SortIx : PLongs;

Function OidLess(A, B : LongInt) : Boolean;
Begin
  OidLess := OidCmpP(RxOid^[SortIx^[A]], @RxOid^[SortIx^[B]], 0) < 0;
End;

Procedure SiftDown(Rt, E : LongInt);
Var Ch, T : LongInt;
Begin
  While Rt * 2 + 1 < E Do
  Begin
    Ch := Rt * 2 + 1;
    If (Ch + 1 < E) And OidLess(Ch, Ch + 1) Then Inc(Ch);
    If Not OidLess(Rt, Ch) Then Exit;
    T := SortIx^[Rt]; SortIx^[Rt] := SortIx^[Ch]; SortIx^[Ch] := T;
    Rt := Ch;
  End;
End;

Procedure SortByOid(Ix : PLongs; N : LongInt);
Var I, T, E : LongInt;
Begin
  SortIx := Ix;
  For I := N Div 2 - 1 DownTo 0 Do SiftDown(I, N);
  For E := N - 1 DownTo 1 Do
  Begin
    T := Ix^[0]; Ix^[0] := Ix^[E]; Ix^[E] := T;
    SiftDown(0, E);
  End;
End;

{ lit le pack qui suit les commandes (dans Inb a partir de InP), resout
  ses deltas et l'ecrit dans objects\pack avec son index ; '' ou l'erreur }
Function RecvPack : String;
Var PS, Pos, N, I, T, Sz, BO, HL, Used, E, K, Pass, Left, Off, PSz : LongInt;
    BI, H : TOid; Tmp, D, Thin, Ix : TBuf; C : TSha1; Prog : Boolean; Nm, Fn : String; Hd : Array[0..11] Of Byte;
    Ord_ : PLongs; Fh : LongInt;
Begin
  RecvPack := 'pack invalide';
  PS := InP;
  If Not InNeed(12) Then
  Begin
    RecvPack := 'pack tronqu'#130;
    Exit;
  End;
  If (Inb.P^[PS] <> Ord('P')) Or (Inb.P^[PS + 1] <> Ord('A')) Or (Inb.P^[PS + 2] <> Ord('C')) Or
     (Inb.P^[PS + 3] <> Ord('K')) Then Exit;
  K := BE32(Inb.P, PS + 4);
  N := BE32(Inb.P, PS + 8);
  If ((K <> 2) And (K <> 3)) Or (N < 0) Or (N > MaxRxObj) Then Exit;
  If Not RxAlloc(N) Then
  Begin
    RxFree;
    RecvPack := 'm'#130'moire insuffisante';
    Exit;
  End;
  BufInit(Tmp); BufInit(D); BufInit(Thin); BufInit(Ix);
  Pos := 12;
  For I := 0 To N - 1 Do
  Begin
    While (Inb.N - (PS + Pos) < 64) And NetMore Do ;
    HL := PackHdrParse(@Inb.P^[PS + Pos], Inb.N - (PS + Pos), T, Sz, BO, BI);
    If HL = 0 Then
    Begin
      RecvPack := 'en-t'#136'te de l''objet ' + IStr(I) + ' invalide';
      RxFree; BufFree(Tmp);
      Exit;
    End;
    ZRaw := False;
    ZSrcPull(Inb, PS + Pos + HL);
    Tmp.N := 0;
    If Not ZRun(Tmp, $7FFFFFFF, Used) Or (Tmp.N <> Sz) Then
    Begin
      RecvPack := 'objet ' + IStr(I) + ' illisible (zlib)';
      RxFree; BufFree(Tmp);
      Exit;
    End;
    E := PS + Pos + HL + Used;
    While (Inb.N < E) And NetMore Do ;
    If Inb.N < E Then
    Begin
      RecvPack := 'pack tronqu'#130;
      RxFree; BufFree(Tmp);
      Exit;
    End;
    RxOfs^[I] := Pos; RxType^[I] := T;
    RxCrc^[I] := Crc32(Inb.P, PS + Pos, E - (PS + Pos));
    If T < OtOfsDelta Then
    Begin
      ObjHash(T, Tmp.P, Tmp.N, H);
      RxOid^[I] := H; RxDone^[I] := 1;
      Dummy := Ord(SetAdd(RxMap, H, I));
    End
    Else RxDone^[I] := 0;
    Pos := E - PS;
    RxN := I + 1;
  End;
  BufFree(Tmp);
  While (Inb.N < PS + Pos + 20) And NetMore Do ;
  If Inb.N < PS + Pos + 20 Then
  Begin
    RecvPack := 'pack tronqu'#130;
    RxFree;
    Exit;
  End;
  Sha1Init(C);
  Sha1Upd(C, @Inb.P^[PS], Pos);
  Sha1Final(C, H);
  If OidCmpP(H, Inb.P, PS + Pos) <> 0 Then
  Begin
    RecvPack := 'empreinte du pack incorrecte';
    RxFree;
    Exit;
  End;
  InP := PS + Pos + 20;
  { deltas : resolus en plusieurs passes (une base REF_DELTA peut venir
    plus loin dans le pack) }
  InPk := @Inb; InPkStart := PS;
  DcClear;
  Pass := 0;
  Repeat
    Prog := False; Left := 0;
    For I := 0 To N - 1 Do
      If RxDone^[I] = 0 Then
      Begin
        ObjErr := '';
        If PackGet(KIn, RxOfs^[I], T, D, 0) Then
        Begin
          ObjHash(T, D.P, D.N, H);
          RxOid^[I] := H; RxDone^[I] := 1; RxType^[I] := T;
          Dummy := Ord(SetAdd(RxMap, H, I));
          Prog := True;
        End
        Else Inc(Left);
      End;
    Inc(Pass);
  Until (Left = 0) Or Not Prog Or (Pass > 50);
  DcClear;
  If Left > 0 Then
  Begin
    BufFree(D);
    RxFree;
    RecvPack := IStr(Left) + ' delta(s) sans base';
    Exit;
  End;
  { pack mince : les bases prises dans le depot sont ajoutees au pack,
    qui reste ainsi complet (comme git index-pack --fix-thin) }
  RxN := N;
  For I := 0 To ThinL.N - 1 Do
    If Not SetHas(RxMap, ThinL.A^[I]) And (RxN < RxCap) Then
      If ObjRead(ThinL.A^[I], T, D) Then
      Begin
        Off := Thin.N;
        PkObjHdr(Thin, T, D.N);
        ZDeflate(D.P, 0, D.N, Thin);
        RxOfs^[RxN] := Pos + Off; RxType^[RxN] := T;
        RxCrc^[RxN] := Crc32(Thin.P, Off, Thin.N - Off);
        RxOid^[RxN] := ThinL.A^[I]; RxDone^[RxN] := 1;
        Dummy := Ord(SetAdd(RxMap, ThinL.A^[I], RxN));
        Inc(RxN);
      End;
  BufFree(D);
  RxStored := RxN;
  If RxN = 0 Then
  Begin
    RxFree; BufFree(Thin);
    RecvPack := '';
    Exit;
  End;
  { pack final : en-tete (nombre corrige), objets recus, bases ajoutees }
  Move(Inb.P^[PS], Hd, 12);
  Hd[8] := Sr(RxN, 24); Hd[9] := Sr(RxN, 16) And 255; Hd[10] := Sr(RxN, 8) And 255; Hd[11] := RxN And 255;
  Sha1Init(C);
  Sha1Upd(C, @Hd, 12);
  Sha1Upd(C, @Inb.P^[PS + 12], Pos - 12);
  If Thin.N > 0 Then Sha1Upd(C, Thin.P, Thin.N);
  Sha1Final(C, RxPackOid);
  PSz := Pos + Thin.N + 20;
  Nm := GitDir + '\objects\pack\pack-' + OidHex(RxPackOid);
  MkDirs(GitDir + '\objects\pack');
  If Not PIsFile(Nm + '.idx') Then
  Begin
    RecvPack := 'impossible d'''#130'crire le pack';
    If Not POpenWrite(Nm + '.pack', False, Fh) Then
    Begin
      RxFree; BufFree(Thin);
      Exit;
    End;
    K := PWrite(Fh, @Hd, 12) + PWrite(Fh, @Inb.P^[PS + 12], Pos - 12);
    If Thin.N > 0 Then K := K + PWrite(Fh, Thin.P, Thin.N);
    K := K + PWrite(Fh, @RxPackOid, 20);
    PClose(Fh);
    If K <> PSz Then
    Begin
      Dummy := Ord(PDelete(Nm + '.pack'));
      RxFree; BufFree(Thin);
      Exit;
    End;
    { index v2 : entete, eventail, empreintes triees, CRC, positions }
    GetMem(Ord_, RxN * 4);
    If Ord_ = Nil Then
    Begin
      RxFree; BufFree(Thin);
      RecvPack := 'm'#130'moire insuffisante';
      Exit;
    End;
    For I := 0 To RxN - 1 Do Ord_^[I] := I;
    SortByOid(Ord_, RxN);
    PutBE32(Ix, LongInt($FF744F63)); PutBE32(Ix, 2);
    K := 0;
    For I := 0 To 255 Do
    Begin
      While (K < RxN) And (RxOid^[Ord_^[K]][0] <= I) Do Inc(K);
      PutBE32(Ix, K);
    End;
    For I := 0 To RxN - 1 Do BufOid(Ix, RxOid^[Ord_^[I]]);
    For I := 0 To RxN - 1 Do PutBE32(Ix, RxCrc^[Ord_^[I]]);
    For I := 0 To RxN - 1 Do PutBE32(Ix, RxOfs^[Ord_^[I]]);
    BufOid(Ix, RxPackOid);
    Sha1Init(C);
    Sha1Upd(C, Ix.P, Ix.N);
    Sha1Final(C, H);
    BufOid(Ix, H);
    FreeMem(Ord_, RxN * 4);
    Fn := Nm + '.idx';
    If BufOom Or Not FileSave(Fn, Ix.P, Ix.N) Then
    Begin
      Dummy := Ord(PDelete(Fn));
      Dummy := Ord(PDelete(Nm + '.pack'));
      RxFree; BufFree(Thin); BufFree(Ix);
      Exit;
    End;
  End;
  BufFree(Thin); BufFree(Ix);
  RxFree;
  RecvPack := '';
End;

Type
  TCmd = Record
    Old, New_ : TOid;
    Ref : String[120];
    St : String[80];                   { '' : ok ; sinon la raison du refus }
  End;

Var
  Cmds : Array[0..MaxCmd - 1] Of TCmd;
  NCmd : LongInt;

{ Who : compte (HTTP) ou '' (git:// anonyme) }
Function ReceivePack(Stateless : Boolean; Who : String) : Boolean;
Var S, Caps, Unp, Hd : String; Flush, NeedPack, Report, HadHeads, HeadOk : Boolean; I, K, T : LongInt;
    Created : String;
Begin
  ReceivePack := False;
  SbMode := 0;
  If Not Stateless Then
  Begin
    Advertise(SvcReceive);
    OutFlush;
  End;
  NCmd := 0; Caps := ''; NeedPack := False;
  Repeat
    If Not PktRead(S, Flush) Then
    Begin
      { rien a envoyer : le client part apres l'annonce }
      ReceivePack := NCmd = 0;
      Exit;
    End;
    If Flush Then Break;
    If NCmd = 0 Then
    Begin
      K := Pos(#0, S);
      If K > 0 Then
      Begin
        Caps := ' ' + SubStr(S, K + 1, 253) + ' ';
        S := SubStr(S, 1, K - 1);
      End;
    End;
    If (NCmd < MaxCmd) And (Length(S) > 82) And (S[41] = ' ') And (S[82] = ' ') Then
    Begin
      If OidParse(Copy(S, 1, 40), Cmds[NCmd].Old) And OidParse(Copy(S, 42, 40), Cmds[NCmd].New_) Then
      Begin
        Cmds[NCmd].Ref := Copy(S, 83, 120);
        Cmds[NCmd].St := '';
        If Not OidIsZero(Cmds[NCmd].New_) Then NeedPack := True;
        Inc(NCmd);
      End;
    End;
  Until False;
  If NCmd = 0 Then
  Begin
    ReceivePack := True;
    Exit;
  End;
  Report := Pos(' report-status ', Caps) > 0;
  Unp := '';
  RxStored := 0;
  If NeedPack Or (Inb.N - InP >= 12) Then Unp := RecvPack;
  PacksOpen;
  RefsLoad(Refs^);
  HadHeads := False;
  For K := 0 To Refs^.N - 1 Do If Copy(Refs^.Name[K], 1, 11) = 'refs/heads/' Then HadHeads := True;
  Created := '';
  For I := 0 To NCmd - 1 Do
    With Cmds[I] Do
    Begin
      If Unp <> '' Then St := 'unpacker error'
      Else If Not RefNameOk(Ref) Then St := 'nom de reference invalide'
      Else
      Begin
        K := RefsFind(Refs^, Ref);
        If OidIsZero(Old) And (K >= 0) And Not OidIsZero(New_) Then St := 'la reference existe deja'
        Else If Not OidIsZero(Old) And ((K < 0) Or Not OidEq(Refs^.Oid[K], Old)) Then
          St := 'reference changee entre-temps (git fetch puis recommencer)'
        Else If OidIsZero(New_) Then
        Begin
          If K < 0 Then St := 'reference inexistante'
          Else If Not RefDelete(Ref) Then St := 'impossible de supprimer la reference';
        End
        Else
        Begin
          T := ObjType(New_);
          If T = 0 Then St := 'objet manquant ' + Copy(OidHex(New_), 1, 12)
          Else If (Copy(Ref, 1, 11) = 'refs/heads/') And (T <> OtCommit) Then St := 'une branche doit designer un commit'
          Else If Not RefWrite(Ref, New_) Then St := 'impossible d''ecrire la reference'
          Else If (K < 0) And (Copy(Ref, 1, 11) = 'refs/heads/') And (Created = '') Then Created := Ref;
        End;
      End;
      If St = '' Then
      Begin
        If OidIsZero(New_) Then S := 'suppression'
        Else If OidIsZero(Old) Then S := 'cr'#130'ation ' + Copy(OidHex(New_), 1, 7)
        Else S := Copy(OidHex(Old), 1, 7) + '..' + Copy(OidHex(New_), 1, 7);
        LogMsg('Envoi (push) ' + Clean(Ref) + ' : ' + S + ' par ' + Who + ' depuis ' + IpStr(CIp) + '.');
      End
      Else LogMsg('Envoi (push) ' + Clean(Ref) + ' refus'#130' : ' + St + '.');
    End;
  { premier envoi : HEAD sur la branche envoyee si sa cible manque }
  RefsLoad(Refs^);
  Hd := HeadTarget;
  HeadOk := (Hd <> '') And (RefsFind(Refs^, Hd) >= 0);
  If Not HeadOk And Not HadHeads And (Created <> '') Then
    If FileSaveStr(GitDir + '\HEAD', 'ref: ' + Created + #10) Then
      LogMsg('HEAD de ' + CurRepo + ' -> ' + Created + '.');
  If Report Then
  Begin
    If Unp = '' Then PktOut('unpack ok'#10) Else PktOut('unpack ' + Unp + #10);
    For I := 0 To NCmd - 1 Do
      If Cmds[I].St = '' Then PktOut('ok ' + Cmds[I].Ref + #10)
      Else PktOut('ng ' + Cmds[I].Ref + ' ' + Cmds[I].St + #10);
    PktFlush;
  End;
  OutFlush;
  If Unp <> '' Then LogMsg('Pack refus'#130' de ' + IpStr(CIp) + ' : ' + Unp + '.');
  K := 0;
  For I := 0 To NCmd - 1 Do If Cmds[I].St = '' Then Inc(K);
  RecAdd('push : ' + IStr(K) + '/' + IStr(NCmd) + ' r'#130'f., ' + IStr(RxStored) + ' objet(s)');
  Inc(StatPush);
  RepoDirty := True;
  ReceivePack := Unp = '';
End;

{ ==================================================================== }
{ Liste des depots (fenetre, /LIST, page d'accueil HTTP)                }
{ ==================================================================== }

{ une liste par fil : SrvRepos pour la tache du serveur (page HTTP) et la
  ligne de commande, WinRepos pour la fenetre }
Type
  TRepoList = Record
    N : LongInt;
    Nm : Array[0..MaxRepos - 1] Of String[40];
    Br, Tg : Array[0..MaxRepos - 1] Of LongInt;
    Ds : Array[0..MaxRepos - 1] Of String[60];
  End;

Var
  SrvRepos, WinRepos : TRepoList;

{ references sous Dir (fichiers, recursivement) }
Function CountFiles(Dir : String; Depth : LongInt) : LongInt;
Var D : TDirScan; More : Boolean; N : LongInt;
Begin
  N := 0;
  If Depth < 8 Then
  Begin
    More := PDirFirst(Dir, D);
    While More Do
    Begin
      If D.IsDir Then N := N + CountFiles(Dir + '\' + D.Nm, Depth + 1) Else Inc(N);
      More := PDirNext(D);
    End;
    PDirClose(D);
  End;
  CountFiles := N;
End;

{ branches et etiquettes du depot Dir (libres + packed-refs) }
Procedure CountRefs(Dir : String; Var Br, Tg : LongInt);
Var B : TBuf; P : LongInt; S : String;
Begin
  Br := CountFiles(Dir + '\refs\heads', 0);
  Tg := CountFiles(Dir + '\refs\tags', 0);
  BufInit(B);
  If FileLoad(Dir + '\packed-refs', B, 4194304) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
      If (Length(S) > 41) And (S[41] = ' ') Then
      Begin
        S := Copy(S, 42, 255);
        If (Copy(S, 1, 11) = 'refs/heads/') And Not PIsFile(Dir + '\refs\heads\' + Copy(S, 12, 200)) Then Inc(Br);
        If (Copy(S, 1, 10) = 'refs/tags/') And Not PIsFile(Dir + '\refs\tags\' + Copy(S, 11, 200)) Then Inc(Tg);
      End;
  End;
  BufFree(B);
End;

Procedure RepoScan(Var L : TRepoList);
Var D : TDirScan; More : Boolean; Nm : String; I, J : LongInt; T : String[40]; Tb, Tt : LongInt; Td : String[60];
Begin
  L.N := 0;
  More := PDirFirst(CfgRoot, D);
  While More And (L.N < MaxRepos) Do
  Begin
    Nm := D.Nm;
    If D.IsDir And (Length(Nm) > 4) And (LowStr(Copy(Nm, Length(Nm) - 3, 4)) = '.git') Then
    Begin
      Nm := Copy(Nm, 1, Length(Nm) - 4);
      If RepoNameOk(Nm) And PIsFile(RepoDir(Nm) + '\HEAD') Then
      Begin
        L.Nm[L.N] := RepoRealName(Nm);
        Inc(L.N);
      End;
    End;
    More := PDirNext(D);
  End;
  PDirClose(D);
  { ordre alphabetique }
  For I := 1 To L.N - 1 Do
  Begin
    T := L.Nm[I];
    J := I - 1;
    While (J >= 0) And (UpStr(L.Nm[J]) > UpStr(T)) Do
    Begin
      L.Nm[J + 1] := L.Nm[J];
      Dec(J);
    End;
    L.Nm[J + 1] := T;
  End;
  For I := 0 To L.N - 1 Do
  Begin
    CountRefs(RepoDir(L.Nm[I]), Tb, Tt);
    Td := RepoDesc(L.Nm[I]);
    L.Br[I] := Tb; L.Tg[I] := Tt; L.Ds[I] := Td;
  End;
End;

{ ==================================================================== }
{ Sessions : git:// (git daemon) et smart HTTP                          }
{ ==================================================================== }

{ protocole git:// : "git-upload-pack /nom.git\0host=...\0" }
Procedure GitSession;
Var S, Cmd, Path, Nm : String; Flush : Boolean; K : LongInt;
Begin
  InMax := CfgMaxPushMb * 1048576 + 65536;
  If Not PktRead(S, Flush) Or Flush Then Exit;
  { sonde de GITSRV /STATUS : reponse courte, sans journal ni compteur }
  If Copy(S, 1, 13) = 'gitsrv-status' Then
  Begin
    CProbe := True;
    PktOut('gitsrv-status ok GITSRV/' + AppVer + #10);
    OutFlush;
    Exit;
  End;
  K := Pos(' ', S);
  If K = 0 Then Exit;
  Cmd := Copy(S, 1, K - 1);
  Path := Copy(S, K + 1, 255);
  K := Pos(#0, Path);
  If K > 0 Then Path := Copy(Path, 1, K - 1);
  Nm := Path;
  CurSvc := Copy(Cmd, 1, 20);
  If Not RepoNameOk(Nm) Or Not RepoExists(Nm) Then
  Begin
    Inc(StatRefused);
    LogMsg('git:// ' + IpStr(CIp) + ' : d'#130'p'#147't introuvable ' + Clean(Path) + '.');
    PktOut('ERR depot introuvable sur ce serveur : ' + Clean(Path));
    OutFlush;
    Exit;
  End;
  CurRepo := Nm + '.git';
  If Cmd = 'git-upload-pack' Then
  Begin
    If Not CfgAnonRead Then
    Begin
      Inc(StatRefused);
      LogMsg('git:// ' + IpStr(CIp) + ' : lecture anonyme d'#130'sactiv'#130'e (' + Nm + ').');
      PktOut('ERR lecture anonyme desactivee : utilisez http://.../' + Nm + '.git avec un compte');
      OutFlush;
      Exit;
    End;
    LogMsg('git:// ' + IpStr(CIp) + ' : git-upload-pack ' + Nm + '.git.');
    Dummy := Ord(OpenRepo(Nm));
    If Not UploadPack(False) Then LogMsg('git-upload-pack ' + Nm + ' : ' + UpErr + '.');
  End
  Else If Cmd = 'git-receive-pack' Then
  Begin
    If Not CfgGitPush Then
    Begin
      Inc(StatRefused);
      LogMsg('git:// ' + IpStr(CIp) + ' : envoi (push) refus'#130' (git:// en lecture seule) ' + Nm + '.');
      PktOut('ERR envoi (push) par git:// desactive : utilisez http://adresse:' + IStr(SrvHttpPort) + '/' + Nm +
        '.git avec un compte');
      OutFlush;
      Exit;
    End;
    LogMsg('git:// ' + IpStr(CIp) + ' : git-receive-pack ' + Nm + '.git (anonyme).');
    Dummy := Ord(OpenRepo(Nm));
    Dummy := Ord(ReceivePack(False, 'anonyme'));
  End
  Else
  Begin
    Inc(StatRefused);
    PktOut('ERR service inconnu : ' + Clean(Cmd));
    OutFlush;
  End;
End;

{ --- HTTP --- }

Var
  HMethod, HPath, HQuery, HAuth, HHost, HAgent : String;
  HLen : LongInt;
  HChunked, HGzip, HExpect : Boolean;

Procedure HttpHead(Code : LongInt; Reason, CType : String; Extra : String);
Begin
  OutStr('HTTP/1.1 ' + IStr(Code) + ' ' + Reason + Crlf + 'Server: GITSRV/' + AppVer + ' (OS2-Zero)' + Crlf);
  If CType <> '' Then OutStr('Content-Type: ' + CType + Crlf);
  OutStr('Cache-Control: no-cache' + Crlf + 'Connection: close' + Crlf);
  If Extra <> '' Then OutStr(Extra);
  OutStr(Crlf);
End;

Procedure HttpText(Code : LongInt; Reason, Msg, Extra : String);
Begin
  HttpHead(Code, Reason, 'text/plain; charset=us-ascii', 'Content-Length: ' + IStr(Length(Msg) + 2) + Crlf + Extra);
  OutStr(Msg + Crlf);
  OutFlush;
End;

Function UrlDecode(S : String) : String;
Var O : String; K, A, B : LongInt;
Begin
  O := ''; K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) Then
    Begin
      A := HexVal(S[K + 1]); B := HexVal(S[K + 2]);
      If (A >= 0) And (B >= 0) Then
      Begin
        O := O + Chr(A * 16 + B);
        K := K + 3;
        Continue;
      End;
    End;
    O := O + S[K];
    Inc(K);
  End;
  UrlDecode := O;
End;

Function HtmlEsc(S : String) : String;
Var O : String; K : LongInt;
Begin
  O := '';
  For K := 1 To Length(S) Do
    Case S[K] Of
      '<' : O := O + '&lt;';
      '>' : O := O + '&gt;';
      '&' : O := O + '&amp;';
      '"' : O := O + '&quot;';
      #130 : O := O + '&eacute;';
      #138 : O := O + '&egrave;';
      #136 : O := O + '&ecirc;';
      #133 : O := O + '&agrave;';
      #135 : O := O + '&ccedil;';
      #147 : O := O + '&ocirc;';
    Else
      If Ord(S[K]) >= 128 Then O := O + '?' Else O := O + S[K];
    End;
  HtmlEsc := Copy(O, 1, 255);
End;

{ page d'accueil : liste des depots et commandes git clone }
Procedure HttpIndex;
Var B : TBuf; I : LongInt; Host : String;
Begin
  RepoScan(SrvRepos);
  Host := HHost;
  If Host = '' Then Host := IpStr(MyIpAddr) + ':' + IStr(SrvHttpPort);
  BufInit(B);
  BufStr(B, '<!DOCTYPE html>'#10'<html><head><meta charset="us-ascii"><title>Serveur Git OS2-Zero</title>');
  BufStr(B, '<style>body{font-family:sans-serif;background:#ccc}h1{background:#000080;color:#fff;padding:6px}');
  BufStr(B, 'table{background:#fff;border-collapse:collapse}td,th{border:1px solid #888;padding:4px 8px}');
  BufStr(B, 'code{background:#eee}</style></head><body>'#10'<h1>Serveur Git d''OS2-Zero</h1>'#10);
  BufStr(B, '<p>' + IStr(SrvRepos.N) + ' depot(s). Lecture : ');
  If CfgAnonRead Then BufStr(B, 'anonyme') Else BufStr(B, 'avec un compte');
  BufStr(B, ' ; envoi (push) : avec un compte, par HTTP.</p>'#10'<table><tr><th>Depot</th><th>Branches</th>');
  BufStr(B, '<th>Etiquettes</th><th>Description</th><th>Cloner</th></tr>'#10);
  For I := 0 To SrvRepos.N - 1 Do
  Begin
    BufStr(B, '<tr><td>' + HtmlEsc(SrvRepos.Nm[I]) + '.git</td><td>' + IStr(SrvRepos.Br[I]) + '</td><td>' +
      IStr(SrvRepos.Tg[I]) + '</td><td>' + HtmlEsc(SrvRepos.Ds[I]) + '</td>');
    BufStr(B, '<td><code>git clone http://' + HtmlEsc(Host) + '/' + HtmlEsc(SrvRepos.Nm[I]) + '.git</code></td></tr>'#10);
  End;
  BufStr(B, '</table>'#10'<p>Aussi : <code>git clone git://adresse/nom.git</code> (port ' + IStr(SrvGitPort) +
    ').</p>'#10'<p><small>GITSRV ' + AppVer + ', OS2-Zero</small></p></body></html>'#10);
  HttpHead(200, 'OK', 'text/html; charset=us-ascii', 'Content-Length: ' + IStr(B.N) + Crlf);
  OutMem(B.P, B.N);
  OutFlush;
  BufFree(B);
End;

{ corps de la requete (Content-Length ou morceaux, gzip) -> Inb, lu
  ensuite comme une entree en memoire ; faux si invalide ou trop grand }
Function HttpBody(BodyAt : LongInt) : Boolean;
Var Body, Gz : TBuf; P, Sz, K, Fl, Used, V : LongInt; S : String;
Begin
  HttpBody := False;
  BufInit(Body);
  If HExpect And (Inb.N = BodyAt) Then
  Begin
    OutStr('HTTP/1.1 100 Continue' + Crlf + Crlf);
    OutFlush;
  End;
  InMax := CfgMaxPushMb * 1048576 + 65536;
  If HChunked Then
  Begin
    P := BodyAt;
    Repeat
      { ligne de taille }
      S := '';
      Repeat
        While P >= Inb.N Do If Not NetMore Then Begin BufFree(Body); Exit; End;
        If Inb.P^[P] = 10 Then Break;
        If (Inb.P^[P] <> 13) And (Length(S) < 40) Then S := S + Chr(Inb.P^[P]);
        Inc(P);
      Until False;
      Inc(P);
      Sz := 0; K := 1;
      While (K <= Length(S)) And (HexVal(S[K]) >= 0) Do
      Begin
        Sz := Sz * 16 + HexVal(S[K]);
        If Sz > InMax Then Begin BufFree(Body); Exit; End;
        Inc(K);
      End;
      If K = 1 Then Begin BufFree(Body); Exit; End;
      If Sz = 0 Then Break;
      While Inb.N < P + Sz + 2 Do If Not NetMore Then Begin BufFree(Body); Exit; End;
      BufMem(Body, @Inb.P^[P], Sz);
      P := P + Sz + 2;
      If Body.N > InMax Then Begin BufFree(Body); Exit; End;
    Until False;
  End
  Else
  Begin
    If (HLen < 0) Or (HLen > InMax) Then Exit;
    While Inb.N < BodyAt + HLen Do If Not NetMore Then Exit;
    BufMem(Body, @Inb.P^[BodyAt], HLen);
  End;
  If BufOom Then Begin BufFree(Body); Exit; End;
  If HGzip Then
  Begin
    { en-tete gzip (RFC 1952), puis deflate brut }
    If (Body.N < 18) Or (Body.P^[0] <> $1F) Or (Body.P^[1] <> $8B) Or (Body.P^[2] <> 8) Then
    Begin
      BufFree(Body);
      Exit;
    End;
    Fl := Body.P^[3];
    P := 10;
    If (Fl And 4) <> 0 Then P := P + 2 + Body.P^[P] + Body.P^[P + 1] * 256;
    If (Fl And 8) <> 0 Then Begin While (P < Body.N) And (Body.P^[P] <> 0) Do Inc(P); Inc(P); End;
    If (Fl And 16) <> 0 Then Begin While (P < Body.N) And (Body.P^[P] <> 0) Do Inc(P); Inc(P); End;
    If (Fl And 2) <> 0 Then P := P + 2;
    If P >= Body.N Then Begin BufFree(Body); Exit; End;
    BufInit(Gz);
    ZRaw := True;
    ZSrcMem(Body.P, P, Body.N - P);
    V := 0;
    If Not ZRun(Gz, InMax, Used) Then V := 1;
    ZRaw := False;
    BufFree(Body);
    If V <> 0 Then Begin BufFree(Gz); Exit; End;
    Body := Gz;
  End;
  BufFree(Inb);
  Inb := Body;
  InP := 0;
  CHttp := True;
  HttpBody := True;
End;

{ Basic : vrai si le compte est bon ; sinon la reponse (401, 403) est
  deja envoyee }
Function HttpAuth(Var Who : String) : Boolean;
Var S, U, Pw : String; K : LongInt;
Begin
  HttpAuth := False;
  Who := '';
  If IpLocked(CIp) Then
  Begin
    Inc(StatRefused);
    HttpText(403, 'Forbidden', 'GITSRV : adresse verrouillee apres trop d''echecs, reessayez plus tard.', '');
    Exit;
  End;
  If NUsers = 0 Then
  Begin
    Inc(StatRefused);
    LogMsg('HTTP ' + IpStr(CIp) + ' : refus, aucun compte (Utilisateurs -> Ajouter).');
    HttpText(403, 'Forbidden', 'GITSRV : aucun compte sur ce serveur (Utilisateurs -> Ajouter un utilisateur).', '');
    Exit;
  End;
  If UpStr(Copy(HAuth, 1, 6)) <> 'BASIC ' Then
  Begin
    HttpText(401, 'Unauthorized', 'GITSRV : compte et mot de passe exiges.',
      'WWW-Authenticate: Basic realm="Serveur Git OS2-Zero"' + Crlf);
    Exit;
  End;
  S := B64Dec(Trim(Copy(HAuth, 7, 255)));
  K := Pos(':', S);
  U := Copy(S, 1, K - 1); Pw := Copy(S, K + 1, 255);
  FillChar(S, SizeOf(S), 0);
  If (K > 1) And UserCheck(U, Pw) Then
  Begin
    FillChar(Pw, SizeOf(Pw), 0);
    IpOk(CIp);
    Who := UName[UserFind(U)];
    CurUser := Who;
    HttpAuth := True;
    Exit;
  End;
  FillChar(Pw, SizeOf(Pw), 0);
  Inc(StatAuthFail);
  IpFail(CIp);
  LogMsg('HTTP ' + IpStr(CIp) + ' : authentification refus'#130'e (' + Clean(U) + ').');
  HttpText(401, 'Unauthorized', 'GITSRV : compte ou mot de passe incorrect.',
    'WWW-Authenticate: Basic realm="Serveur Git OS2-Zero"' + Crlf);
End;

Procedure HttpSession;
Var I, K, HEnd, Svc, Action : LongInt; L, Nm, Hn, Hv, Who, Sn : String; Ok : Boolean;
Begin
  InMax := 65536;
  { en-tetes : jusqu'a la ligne vide }
  HEnd := -1; I := 0;
  Repeat
    While I + 3 < Inb.N Do
    Begin
      If (Inb.P^[I] = 13) And (Inb.P^[I + 1] = 10) And (Inb.P^[I + 2] = 13) And (Inb.P^[I + 3] = 10) Then
      Begin
        HEnd := I + 4;
        Break;
      End;
      Inc(I);
    End;
    If HEnd >= 0 Then Break;
    If Not NetMore Then Exit;
  Until False;
  HMethod := ''; HPath := ''; HQuery := ''; HAuth := ''; HHost := ''; HAgent := '';
  HLen := 0; HChunked := False; HGzip := False; HExpect := False;
  K := 0;
  Ok := BufLine(Inb, K, L);
  I := Pos(' ', L);
  HMethod := Copy(L, 1, I - 1);
  L := Copy(L, I + 1, 255);
  I := Pos(' ', L);
  If I > 0 Then L := Copy(L, 1, I - 1);
  I := Pos('?', L);
  If I > 0 Then
  Begin
    HQuery := Copy(L, I + 1, 255);
    L := Copy(L, 1, I - 1);
  End;
  HPath := UrlDecode(L);
  While (K < HEnd - 2) And BufLine(Inb, K, L) Do
  Begin
    I := Pos(':', L);
    If I > 0 Then
    Begin
      Hn := UpStr(Trim(Copy(L, 1, I - 1))); Hv := Trim(Copy(L, I + 1, 255));
      If Hn = 'CONTENT-LENGTH' Then HLen := SVal(Hv, -1)
      Else If Hn = 'TRANSFER-ENCODING' Then HChunked := Pos('CHUNKED', UpStr(Hv)) > 0
      Else If Hn = 'CONTENT-ENCODING' Then HGzip := Pos('GZIP', UpStr(Hv)) > 0
      Else If Hn = 'EXPECT' Then HExpect := Pos('100', Hv) > 0
      Else If Hn = 'AUTHORIZATION' Then HAuth := Hv
      Else If Hn = 'HOST' Then HHost := Clean(Hv)
      Else If Hn = 'USER-AGENT' Then HAgent := Clean(Hv);
    End;
  End;
  { sonde de GITSRV /STATUS : reponse courte, sans journal ni compteur }
  If HPath = '/gitsrv-status' Then
  Begin
    CProbe := True;
    HttpText(200, 'OK', 'gitsrv-status ok GITSRV/' + AppVer, '');
    Exit;
  End;
  { route : /, /nom.git/info/refs, /nom.git/git-upload-pack, /nom.git/git-receive-pack }
  Action := 0; Nm := '';
  If (HPath = '/') Or (HPath = '') Or (UpStr(HPath) = '/INDEX.HTML') Then Action := 1
  Else
  Begin
    Sn := '/info/refs';
    If (Length(HPath) > Length(Sn)) And (Copy(HPath, Length(HPath) - Length(Sn) + 1, 255) = Sn) Then
    Begin
      Action := 2; Nm := Copy(HPath, 1, Length(HPath) - Length(Sn));
    End;
    Sn := '/git-upload-pack';
    If (Length(HPath) > Length(Sn)) And (Copy(HPath, Length(HPath) - Length(Sn) + 1, 255) = Sn) Then
    Begin
      Action := 3; Nm := Copy(HPath, 1, Length(HPath) - Length(Sn));
    End;
    Sn := '/git-receive-pack';
    If (Length(HPath) > Length(Sn)) And (Copy(HPath, Length(HPath) - Length(Sn) + 1, 255) = Sn) Then
    Begin
      Action := 4; Nm := Copy(HPath, 1, Length(HPath) - Length(Sn));
    End;
  End;
  CurSvc := Copy(HMethod + ' ' + Copy(HPath, 1, 12), 1, 20);
  If Action = 1 Then
  Begin
    If (HMethod <> 'GET') And (HMethod <> 'HEAD') Then HttpText(405, 'Method Not Allowed', 'GITSRV : GET seulement.', '')
    Else HttpIndex;
    Exit;
  End;
  If (Action = 0) Or Not RepoNameOk(Nm) Or Not RepoExists(Nm) Then
  Begin
    Inc(StatRefused);
    LogMsg('HTTP ' + IpStr(CIp) + ' : introuvable ' + Clean(HMethod + ' ' + HPath) + '.');
    HttpText(404, 'Not Found', 'GITSRV : depot introuvable.', '');
    Exit;
  End;
  CurRepo := Nm + '.git';
  Svc := SvcUpload;
  If Action = 2 Then
  Begin
    If HMethod <> 'GET' Then
    Begin
      HttpText(405, 'Method Not Allowed', 'GITSRV : GET seulement.', '');
      Exit;
    End;
    If Pos('service=git-receive-pack', HQuery) > 0 Then Svc := SvcReceive
    Else If Pos('service=git-upload-pack', HQuery) = 0 Then
    Begin
      HttpText(403, 'Forbidden', 'GITSRV : protocole "smart HTTP" seulement (git 1.6.6 ou plus recent).', '');
      Exit;
    End;
  End
  Else
  Begin
    If HMethod <> 'POST' Then
    Begin
      HttpText(405, 'Method Not Allowed', 'GITSRV : POST seulement.', '');
      Exit;
    End;
    If Action = 4 Then Svc := SvcReceive;
  End;
  If Svc = SvcReceive Then CurSvc := 'git-receive-pack' Else CurSvc := 'git-upload-pack';
  Who := '';
  If (Svc = SvcReceive) Or Not CfgAnonRead Then
    If Not HttpAuth(Who) Then Exit;
  If Action = 2 Then
  Begin
    Dummy := Ord(OpenRepo(Nm));
    If Svc = SvcUpload Then
    Begin
      HttpHead(200, 'OK', 'application/x-git-upload-pack-advertisement', '');
      PktOut('# service=git-upload-pack'#10);
    End
    Else
    Begin
      HttpHead(200, 'OK', 'application/x-git-receive-pack-advertisement', '');
      PktOut('# service=git-receive-pack'#10);
    End;
    PktFlush;
    Advertise(Svc);
    OutFlush;
    If Svc = SvcReceive Then LogMsg('HTTP ' + IpStr(CIp) + ' : r'#130'f'#130'rences (envoi) de ' + Nm + '.git pour ' + Who + '.')
    Else LogMsg('HTTP ' + IpStr(CIp) + ' : r'#130'f'#130'rences de ' + Nm + '.git.');
    Exit;
  End;
  If Not HttpBody(HEnd) Then
  Begin
    Inc(StatRefused);
    LogMsg('HTTP ' + IpStr(CIp) + ' : corps de requ'#136'te invalide ou trop grand (' + Nm + ').');
    HttpText(413, 'Request Entity Too Large', 'GITSRV : requete invalide ou trop grande (MaxPushMB=' +
      IStr(CfgMaxPushMb) + ').', '');
    Exit;
  End;
  Dummy := Ord(OpenRepo(Nm));
  If Svc = SvcUpload Then
  Begin
    HttpHead(200, 'OK', 'application/x-git-upload-pack-result', '');
    If Not UploadPack(True) Then LogMsg('git-upload-pack ' + Nm + ' : ' + UpErr + '.');
  End
  Else
  Begin
    HttpHead(200, 'OK', 'application/x-git-receive-pack-result', '');
    Dummy := Ord(ReceivePack(True, Who));
  End;
  OutFlush;
End;

{ ==================================================================== }
{ Serveur : ecoute (git:// et HTTP), une connexion a la fois            }
{ ==================================================================== }

Var
  SrvGitOk, SrvHttpOk : Boolean;
  NetOk : Boolean;

{ ==================================================================== }
{ Etat publie pour GITSRV /STATUS (et GITSRV /STOP)                     }
{ ==================================================================== }

{ Meme mecanisme que SSHSRV /STATUS. Chaque GITSRV qui ouvre sa fenetre
  (ou, sous Linux, qui sert) prend une case du bloc d'etat et la tient a
  jour une fois par seconde (minuterie de la fenetre ; sous Linux, boucle
  du serveur) : numero de processus, etat, ports git:// et HTTP (et ceux
  qui ecoutent vraiment), heures de lancement et de demarrage du
  serveur, battement de coeur, connexion en cours (protocole, adresse,
  service, depot, compte), compteurs (connexions, clones/fetch, push,
  refus, mots de passe refuses, octets), dossier des depots, comptes,
  options de lecture et d'envoi anonymes, message d'arret, version.
  Jamais de mot de passe ni d'empreinte de compte. Sous OS2-Zero le bloc
  est la memoire partagee nommee \SHAREMEM\GITSRV.STA (quatre cases) ;
  sous Linux, le fichier GITSRV.STA du dossier des donnees. En quittant,
  le programme libere sa case ; une case dont le processus n'existe plus
  (programme arrete brutalement) est reprise par le suivant, et
  GITSRV /STATUS la signale sans la croire.

  GITSRV /STOP met StopReq a 1 dans la case de chaque GITSRV en cours :
  la fenetre (minuterie) arrete alors le serveur et quitte ; sous Linux,
  la boucle du serveur s'arrete. }

Const
  StaMagic = $53544947;       { 'GITS' }
  StaVer = 1;
  StaSlots = 4;
  StaName = '\SHAREMEM\GITSRV.STA';
  { etats d'une case }
  StFree = 0; StStopped = 1; StListen = 2;
  { Flags d'une case }
  SfGit = 1; SfHttp = 2; SfAnonRead = 4; SfGitPush = 8; SfGitOn = 16; SfHttpOn = 32;

Type
  TStaSlot = Record
    Pid, State, GitPort, HttpPort, Flags, Ip : LongInt;
    ProcT0, SrvT0 : LongInt;        { heures (Unix, heure locale) du lancement, du demarrage du serveur }
    Beat, BeatT : LongInt;          { dernier battement : heure Unix, tops (ms) }
    IsBusy, CliIp, BusyMs, BusyOut : LongInt;
    NConn, NFetch, NPush, NRefused, NAuthFail, NBytesOut, NBytesIn, NUsr : LongInt;
    StopReq : LongInt;              { GITSRV /STOP : arret demande }
    Proto : String[8];
    Svc : String[20];
    Repo : String[44];
    User : String[32];
    Root : String[80];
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
  StaIx, StaLast, StaProcT0, StaSrvT0 : LongInt;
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
  StaFile := DataDir + '\GITSRV.STA';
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
{$IFDEF OS2PC}
Var Zb : TZPath;
{$ENDIF}
Begin
  Sta := Nil; StaIx := -1; StaLast := PTicks - 100000;
  StaProcT0 := NowUnix; StaSrvT0 := 0;
  {$IFDEF OS2PC}
  { taille du bloc : celle du record, arrondie a la page ; un bloc deja
    cree d'une autre taille (Rsv1) n'est pas touche }
  If DosAllocSharedMem(LongInt(@Sta), ZP(StaName, Zb), (SizeOf(TStaBlock) + 4095) And Not 4095, $13) = 0 Then
  Begin
    FillChar(Sta^, SizeOf(TStaBlock), 0);
    Sta^.Rsv1 := SizeOf(TStaBlock);
  End
  Else If DosGetNamedSharedMem(LongInt(@Sta), ZP(StaName, Zb), 3) <> 0 Then Sta := Nil;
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

{ mettre la case a jour (au plus une fois par seconde sauf Force) ; rend
  Vrai si GITSRV /STOP a demande l'arret }
Function StaSync(Force : Boolean) : Boolean;
Var F : LongInt;
Begin
  StaSync := False;
  If Sta = Nil Then Exit;
  If (Not Force) And (PTicks - StaLast < 1000) And (PTicks - StaLast >= 0) Then Exit;
  StaLast := PTicks;
  {$IFNDEF OS2PC}
  StaLoad(StaLocal);
  {$ENDIF}
  If (StaIx < 0) Or (Sta^.Slot[StaIx].Pid <> MyPid) Then StaClaim;
  If StaIx < 0 Then Exit;
  If SrvRun And (SrvGitOk Or SrvHttpOk) Then
  Begin
    If StaSrvT0 = 0 Then StaSrvT0 := NowUnix;
  End
  Else StaSrvT0 := 0;
  F := 0;
  If SrvRun And SrvGitOk Then F := F Or SfGit;
  If SrvRun And SrvHttpOk Then F := F Or SfHttp;
  If CfgAnonRead Then F := F Or SfAnonRead;
  If CfgGitPush Then F := F Or SfGitPush;
  If CfgGitOn Then F := F Or SfGitOn;
  If CfgHttpOn Then F := F Or SfHttpOn;
  With Sta^.Slot[StaIx] Do
  Begin
    StaSync := StopReq <> 0;
    Pid := MyPid;
    If SrvRun And (SrvGitOk Or SrvHttpOk) Then State := StListen Else State := StStopped;
    GitPort := SrvGitPort; HttpPort := SrvHttpPort; Flags := F; Ip := MyIpAddr;
    ProcT0 := StaProcT0; SrvT0 := StaSrvT0;
    Beat := NowUnix; BeatT := PTicks;
    IsBusy := Ord(CurOn And Not CProbe);
    If IsBusy <> 0 Then
    Begin
      CliIp := CIp; BusyMs := PTicks - CurT0; BusyOut := CurOut;
      Proto := CurProto; Svc := CurSvc; Repo := CurRepo; User := CurUser;
    End
    Else
    Begin
      CliIp := 0; BusyMs := 0; BusyOut := 0;
      Proto := ''; Svc := ''; Repo := ''; User := '';
    End;
    NConn := StatConn; NFetch := StatFetch; NPush := StatPush; NRefused := StatRefused;
    NAuthFail := StatAuthFail; NBytesOut := StatBytesOut; NBytesIn := StatBytesIn; NUsr := NUsers;
    Root := Copy(CfgRoot, 1, 80);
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

Procedure Serve(S, Ip : LongInt; IsHttp : Boolean);
Var BOut, BIn : LongInt;
Begin
  RandStir(Ip);
  Inc(StatConn);
  CProbe := False; BOut := StatBytesOut; BIn := StatBytesIn;
  CSock := S; CIp := Ip; CDead := False; CLast := PTicks; CHttp := False;
  Inb.N := 0; InP := 0; Outb.N := 0; BufOom := False;
  CurUser := ''; CurRepo := ''; CurSvc := ''; CurIn := 0; CurOut := 0; CurT0 := PTicks;
  If IsHttp Then CurProto := 'HTTP' Else CurProto := 'git://';
  CurOn := True;
  If IsHttp Then HttpSession Else GitSession;
  If Not CDead Then OutFlush;
  CloseRepo;
  { sonde de GITSRV /STATUS : ne compte pas }
  If CProbe Then
  Begin
    Dec(StatConn);
    StatBytesOut := BOut; StatBytesIn := BIn;
  End;
  CurOn := False;
  CProbe := False;
  If (CurRepo <> '') And (CurSvc <> '') Then
    RecAdd(IpStr(Ip) + ' ' + CurProto + ' ' + CurRepo + ' ' + Copy(CurSvc, 5, 12));
  { gros tampons rendus a la memoire }
  If Inb.Cap > 1048576 Then BufFree(Inb);
  If Outb.Cap > 1048576 Then BufFree(Outb);
  CHttp := False;
End;

Procedure ServerLoop;
Var LG, LH, S, Ip, R : LongInt;
Begin
  SrvMsg := '';
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvMsg := 'TCP/IP indisponible (pas de carte r'#130'seau ?)';
    LogMsg(SrvMsg + '.');
    Exit;
  End;
  If Not PIsDir(CfgRoot) Then MkDirs(CfgRoot);
  LG := -1; LH := -1;
  If CfgGitOn Then
  Begin
    LG := PListen(SrvGitPort);
    If LG < 0 Then LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SrvGitPort) + ' (git://).');
  End;
  If CfgHttpOn Then
  Begin
    LH := PListen(SrvHttpPort);
    If LH < 0 Then LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SrvHttpPort) + ' (HTTP).');
  End;
  SrvGitOk := LG >= 0; SrvHttpOk := LH >= 0;
  If (LG < 0) And (LH < 0) Then
  Begin
    If CfgGitOn Or CfgHttpOn Then SrvMsg := 'ports ' + IStr(SrvGitPort) + ' et ' + IStr(SrvHttpPort) + ' d'#130'j'#133' utilis'#130's'
    Else SrvMsg := 'git:// et HTTP d'#130'sactiv'#130's (Param'#138'tres)';
    LogMsg('Serveur non d'#130'marr'#130' : ' + SrvMsg + '.');
    Exit;
  End;
  SrvRun := True;
  S := 0;
  If LG >= 0 Then S := 1;
  LogMsg('Serveur d'#130'marr'#130' : ' + Copy('git:// port ' + IStr(SrvGitPort) + ', ', 1, 40 * S) +
    Copy('HTTP port ' + IStr(SrvHttpPort), 1, 40 * Ord(LH >= 0)) + ' ; d'#130'p'#147'ts dans ' + CfgRoot + '.');
  While Not SrvStop Do
  Begin
    {$IFNDEF OS2PC}
    { Linux : case du bloc d'etat (GITSRV /STATUS) ; GITSRV /STOP }
    If StaSync(False) Then
    Begin
      LogMsg('Arr'#136't demand'#130' par GITSRV /STOP.');
      SrvStop := True;
    End;
    {$ENDIF}
    R := PWait2(LG, LH, 250);
    If (R And 1) <> 0 Then
    Begin
      S := PAccept(LG, Ip);
      If S >= 0 Then
      Begin
        Serve(S, Ip, False);
        PSockClose(S);
      End;
    End;
    If (R And 2) <> 0 Then
    Begin
      S := PAccept(LH, Ip);
      If S >= 0 Then
      Begin
        Serve(S, Ip, True);
        PSockClose(S);
      End;
    End;
  End;
  PSockClose(LG); PSockClose(LH);
  SrvRun := False; SrvGitOk := False; SrvHttpOk := False;
  LogMsg('Serveur arr'#136't'#130'.');
End;

{ ==================================================================== }
{ GITSRV /STATUS : un GITSRV tourne-t-il, et sert-il les depots ?        }
{ ==================================================================== }

{ GITSRV /STATUS n'ouvre ni fenetre ni serveur (comme SSHSRV /STATUS).
  Il lit le bloc d'etat (\SHAREMEM\GITSRV.STA ; Linux : GITSRV.STA du
  dossier des donnees), verifie que chaque processus inscrit existe
  encore (OS2-Zero : liste des processus du noyau, KrnTaskCtl 35 ; un
  GITSRV sans case est trouve aussi par cette liste), puis sonde le
  service sur 127.0.0.1 :
    - git:// : la ligne pkt-line "gitsrv-status" ; le serveur repond
      "gitsrv-status ok GITSRV/version" et ferme ;
    - HTTP : GET /gitsrv-status ; le serveur repond 200 et le meme
      texte.
  Ces deux sondes ne comptent pas comme des connexions et n'ecrivent
  rien au journal. Le serveur sert une connexion a la fois : occupe par
  un clone ou un push, il ne repond a la sonde qu'apres (4 s d'attente
  par port) ; /STATUS le dit et compte le serveur comme en service. Les
  depots servis sont relus dans le dossier des depots de l'instance.

  Code de sortie (IF ERRORLEVEL dans un .CMD) :
    0  en service : un GITSRV tourne et au moins un de ses ports (git://
       ou HTTP) repond ;
    1  GITSRV tourne mais ne fournit pas le service : serveur arrete
       (Serveur -> Demarrer), ports deja pris, TCP/IP absent, ou les
       ports ne repondent pas ;
    2  aucun GITSRV en cours d'execution (une case orpheline, laissee par
       un programme arrete brutalement, est signalee).

  GITSRV /STOP demande l'arret a chaque GITSRV en cours (case du bloc
  d'etat) et attend leur fin (15 s au plus) : 0 arretes, 1 pas arretes
  a temps, 2 aucun GITSRV en cours. }

Var
  StaCode : LongInt;          { code de sortie de /STATUS et /STOP }

{$IFNDEF OS2PC}
Function Plain850(C : LongInt) : LongInt;
Begin
  Case C Of
    130, 136, 137, 138 : Plain850 := Ord('e');
    131, 132, 133, 134 : Plain850 := Ord('a');
    135 : Plain850 := Ord('c');
    139, 140, 141 : Plain850 := Ord('i');
    147, 148, 149 : Plain850 := Ord('o');
    150, 151 : Plain850 := Ord('u');
    144, 210 : Plain850 := Ord('E');
    183 : Plain850 := Ord('A');
    128 : Plain850 := Ord('C');
  Else
    Plain850 := C;
  End;
End;
{$ENDIF}

{ ligne de /STATUS : page de code 850 sous OS2-Zero, sans accents sous
  Linux }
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
Var Y, Mo, D, H, Mi, S, Wd, Days, Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  If T <= 0 Then
  Begin
    StaDate := '?';
    Exit;
  End;
  { heure Unix -> date (calcul civil) }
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
  If Wd < 0 Then Wd := 0;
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

Function StaOct(N : LongInt) : String;
Begin
  If N < 10240 Then StaOct := IStr(N) + ' octets'
  Else If N < 10485760 Then StaOct := IStr(N Div 1024) + ' Ko'
  Else StaOct := IStr(N Div 1048576) + ' Mo';
End;

Function OuiNon(B : Boolean) : String;
Begin
  If B Then OuiNon := 'oui' Else OuiNon := 'non';
End;

{ sonde d'un port (127.0.0.1) : 0 reponse de GITSRV (Ban : sa version),
  1 connexion refusee, 2 connexion acceptee mais rien recu en 4 s,
  3 fermee sans reponse, 4 TCP/IP indisponible, 5 pas de reponse a la
  connexion, 6 reponse qui n'est pas de GITSRV ; IsHttp : sonde HTTP
  (GET /gitsrv-status), sinon git:// (pkt-line gitsrv-status) ; Ms :
  duree }
Function StaProbePort(Port : LongInt; IsHttp : Boolean; Var Ban : String; Var Ms : LongInt) : LongInt;
Var S, T0, R, K, N : LongInt; Refus, Fin : Boolean; B : Array[0..255] Of Byte; L : String;
Begin
  Ban := ''; Ms := 0;
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    StaProbePort := 4;
    Exit;
  End;
  T0 := PTicks;
  S := PConnect($7F000001, Port, Refus);
  If S < 0 Then
  Begin
    If Refus Then StaProbePort := 1 Else StaProbePort := 5;
    Ms := PTicks - T0;
    Exit;
  End;
  If IsHttp Then
    L := 'GET /gitsrv-status HTTP/1.0' + Crlf + 'Host: 127.0.0.1' + Crlf + 'User-Agent: gitsrv-status' + Crlf + Crlf
  Else L := '0012gitsrv-status'#10;
  Dummy := PSend(S, @L[1], Length(L));
  { la reponse, jusqu'a la fermeture par le serveur (4 s au plus) }
  N := 0; Fin := False;
  Repeat
    If PWait(S, False, 250) Then
    Begin
      K := PRecv(S, @B[N], 255 - N);
      If K > 0 Then N := N + K
      Else If K <> -1 Then Fin := True;
    End;
  Until Fin Or (N >= 255) Or (PTicks - T0 > 4000);
  PSockClose(S);
  Ms := PTicks - T0;
  L := '';
  For K := 0 To N - 1 Do L := L + Chr(B[K]);
  K := Pos('gitsrv-status ok ', L);
  If K > 0 Then
  Begin
    R := 0;
    Ban := Copy(L, K + 17, 40);
    K := 1;
    While (K <= Length(Ban)) And (Ban[K] > ' ') Do Inc(K);
    Ban := Clean(Copy(Ban, 1, K - 1));
  End
  Else If N > 0 Then
  Begin
    R := 6;
    { premiere ligne (HTTP) ou ligne pkt-line (git://) }
    K := Pos(#10, L);
    If K > 0 Then L := Copy(L, 1, K - 1);
    If (Not IsHttp) And (Length(L) > 4) Then L := Copy(L, 5, 255);
    Ban := Clean(L);
  End
  Else If Fin Then R := 3
  Else R := 2;
  StaProbePort := R;
End;

Function StaProbeText(R, Port : LongInt; Ban : String; Ms : LongInt) : String;
Var S : String;
Begin
  Case R Of
    0 : S := 'r'#130'pond (' + Ban + '), ' + IStr(Ms) + ' ms';
    1 : S := 'connexion refus'#130'e (personne n'''#130'coute sur le port ' + IStr(Port) + ')';
    2 : S := 'connexion accept'#130'e, mais aucune r'#130'ponse en 4 s';
    3 : S := 'connexion ferm'#130'e sans r'#130'ponse';
    4 : S := 'TCP/IP indisponible : sonde impossible';
    5 : S := 'pas de r'#130'ponse '#133' la connexion (port ' + IStr(Port) + ')';
    6 : S := 'r'#130'ponse qui n''est pas de GITSRV : ' + Copy(Ban, 1, 40);
  Else
    S := '?';
  End;
  StaProbeText := S;
End;

{ bloc d'etat lu par /STATUS et /STOP (Nil : absent ou illisible) }
Function StaPeek(Rw : Boolean) : PStaBlock;
Var B : PStaBlock; Fl : LongInt;
{$IFDEF OS2PC}
    Zb : TZPath;
{$ENDIF}
Begin
  B := Nil;
  {$IFDEF OS2PC}
  If Rw Then Fl := 3 Else Fl := 1;
  If DosGetNamedSharedMem(LongInt(@B), ZP(StaName, Zb), Fl) <> 0 Then B := Nil;
  {$ELSE}
  StaLoad(StaLocal);
  B := @StaLocal;
  Fl := Ord(Rw);
  {$ENDIF}
  If B <> Nil Then
    If (B^.Magic <> StaMagic) Or (B^.Version <> StaVer) Or (B^.Rsv1 <> SizeOf(TStaBlock)) Then B := Nil;
  StaPeek := B;
End;

{ la case K est-elle celle d'un GITSRV vivant ? }
Function SlotAlive(B : PStaBlock; K : LongInt) : Boolean;
Var Nm : String;
Begin
  SlotAlive := False;
  If B = Nil Then Exit;
  If (B^.Slot[K].Pid <> 0) And (B^.Slot[K].Pid <> MyPid) Then
    If PidAlive(B^.Slot[K].Pid, Nm) Then
      { numero repris par un autre programme : pas GITSRV }
      SlotAlive := (Nm = '') Or (Pos('GITSRV', UpStr(Nm)) > 0);
End;

{ texte d'une ligne de sonde ; Ok : le port repond }
Function StaPortLine(Lbl : String; Port : LongInt; IsHttp, Listening, Enabled, Busy : Boolean;
  Var Ok : Boolean) : String;
Var R, Ms : LongInt; Ban, S : String;
Begin
  S := Lbl + 'port ' + IStr(Port) + ' : ';
  If Not Enabled Then S := S + 'd'#130'sactiv'#130' (Serveur -> Param'#138'tres)'
  Else If Not Listening Then S := S + 'pas d'''#130'coute (port d'#130'j'#133' pris ?)'
  Else
  Begin
    R := StaProbePort(Port, IsHttp, Ban, Ms);
    If R = 0 Then Ok := True;
    S := S + StaProbeText(R, Port, Ban, Ms);
    If (R = 2) And Busy Then S := S + ' (occup'#130')';
  End;
  StaPortLine := S;
End;

Procedure StatusCmd;
Var K, J, NAlive, NOk, NOther, Now_ : LongInt;
    Nm, S, OldRoot, LG, LH : String; B : PStaBlock; Ok : Boolean;
    Alive : Array[0..StaSlots - 1] Of Boolean;
    {$IFDEF OS2PC}
    PB : Array[0..63] Of LongInt; P : PBytes; Known : Boolean;
    {$ENDIF}
Begin
  SOut('GITSRV ' + AppVer + ' /STATUS - Serveur Git d''OS2-Zero');
  SOut('');
  Now_ := NowUnix;
  NAlive := 0; NOk := 0; NOther := 0;
  B := StaPeek(False);
  For K := 0 To StaSlots - 1 Do Alive[K] := SlotAlive(B, K);
  { instances inscrites }
  If B <> Nil Then
    For K := 0 To StaSlots - 1 Do
      If Alive[K] Then
      With B^.Slot[K] Do
      Begin
        Inc(NAlive);
        SOut('Instance ' + IStr(NAlive) + ' : processus GITSRV.EXE, PID ' + IStr(Pid) + ', lanc'#130' le ' +
             StaDate(ProcT0));
        Ok := False;
        If State = StListen Then
        Begin
          LG := StaPortLine('  Sonde git:// : ', GitPort, False, (Flags And SfGit) <> 0, (Flags And SfGitOn) <> 0,
            IsBusy <> 0, Ok);
          LH := StaPortLine('  Sonde HTTP   : ', HttpPort, True, (Flags And SfHttp) <> 0, (Flags And SfHttpOn) <> 0,
            IsBusy <> 0, Ok);
          If Ok Or (IsBusy <> 0) Then
          Begin
            Inc(NOk);
            If Ok Then SOut('  '#144'tat         : EN SERVICE (le serveur Git r'#130'pond)')
            Else SOut('  '#144'tat         : EN SERVICE, OCCUP'#144' (une connexion '#133' la fois)');
          End
          Else SOut('  '#144'tat         : en '#130'coute, mais LE SERVICE NE R'#144'POND PAS');
          SOut(LG);
          SOut(LH);
          S := '  Adresses     : ';
          If (Flags And SfGit) <> 0 Then S := S + 'git://' + IpStr(Ip) + ':' + IStr(GitPort) + '/nom.git  ';
          If (Flags And SfHttp) <> 0 Then S := S + 'http://' + IpStr(Ip) + ':' + IStr(HttpPort) + '/nom.git';
          SOut(S);
          If SrvT0 > 0 Then
            SOut('  Depuis       : ' + StaDate(SrvT0) + ' (' + StaDur(Now_ - SrvT0) + ')');
          If IsBusy <> 0 Then
          Begin
            S := '  Connexion    : 1 en cours : ' + Proto + ' ' + IpStr(CliIp) + ' ' + Svc + ' ' + Repo;
            If User <> '' Then S := S + ' (' + User + ')';
            SOut(S);
            SOut('                 depuis ' + StaDur(BusyMs Div 1000) + ', ' + StaOct(BusyOut) + ' envoy'#130's');
          End
          Else SOut('  Connexion    : aucune en cours (en attente d''un client)');
        End
        Else
        Begin
          SOut('  '#144'tat         : SERVEUR ARR'#210'T'#144' (fen'#136'tre ouverte : Serveur -> D'#130'marrer)');
          If Msg <> '' Then SOut('  Raison       : ' + Msg);
          SOut('  Ports pr'#130'vus : git:// ' + IStr(GitPort) + ', HTTP ' + IStr(HttpPort));
        End;
        SOut('  Connexions   : ' + IStr(NConn) + ' ; clones/fetch : ' + IStr(NFetch) + ' ; push : ' + IStr(NPush));
        SOut('  Refus        : ' + IStr(NRefused) + ' ; mots de passe refus'#130's : ' + IStr(NAuthFail));
        SOut('  Octets       : ' + StaOct(NBytesOut) + ' envoy'#130's, ' + StaOct(NBytesIn) + ' re'#135'us');
        { depots servis : relus dans le dossier de l'instance }
        OldRoot := CfgRoot;
        CfgRoot := Root;
        RepoScan(SrvRepos);
        CfgRoot := OldRoot;
        SOut('  D'#130'p'#147'ts       : ' + IStr(SrvRepos.N) + ' dans ' + Root);
        For J := 0 To SrvRepos.N - 1 Do
          If J < 8 Then
            SOut('                 ' + SrvRepos.Nm[J] + '.git  ' + IStr(SrvRepos.Br[J]) + ' branche(s), ' +
                 IStr(SrvRepos.Tg[J]) + ' '#130'tiquette(s)')
          Else If J = 8 Then SOut('                 ... et ' + IStr(SrvRepos.N - 8) + ' autre(s) (GITSRV /LIST)');
        S := '  Comptes      : ' + IStr(NUsr) + ' ; lecture anonyme : ' + OuiNon((Flags And SfAnonRead) <> 0) +
             ' ; envoi anonyme par git:// : ' + OuiNon((Flags And SfGitPush) <> 0);
        SOut(S);
        If NUsr = 0 Then SOut('                 (aucun compte : envoi (push) par HTTP impossible)');
        SOut('  Version      : ' + Ver + ' ; dernier signe de vie il y a ' + StaDur(Now_ - Beat));
        If (PTicks - BeatT > 15000) And (PTicks - BeatT >= 0) Then
          SOut('  Attention    : aucun battement depuis ' + StaDur((PTicks - BeatT) Div 1000) +
               ' (programme bloqu'#130' ?)');
        SOut('');
      End;
  {$IFDEF OS2PC}
  { GITSRV sans case (bloc d'etat absent) }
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
        If Pos('GITSRV', UpStr(Nm)) > 0 Then
        Begin
          Known := False;
          If B <> Nil Then
            For J := 0 To StaSlots - 1 Do
              If Alive[J] And (B^.Slot[J].Pid = PB[0]) Then Known := True;
          If Not Known Then
          Begin
            Inc(NOther);
            SOut('Processus ' + Nm + ', PID ' + IStr(PB[0]) + ' : GITSRV sans bloc d'''#130'tat ;');
            SOut('  sonde des ports de GITSRV.CFG :');
            Ok := False;
            SOut(StaPortLine('  Sonde git:// : ', CfgGitPort, False, True, CfgGitOn, False, Ok));
            SOut(StaPortLine('  Sonde HTTP   : ', CfgHttpPort, True, True, CfgHttpOn, False, Ok));
            If Ok Then Inc(NOk);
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
        SOut('Note : GITSRV (PID ' + IStr(B^.Slot[K].Pid) + ') s''est arr'#136't'#130' sans se fermer');
        SOut('  (case orpheline) ;');
        SOut('  dernier signe de vie le ' + StaDate(B^.Slot[K].Beat) + '.');
      End;
  If NAlive + NOther = 0 Then
  Begin
    SOut('GITSRV n''est pas en cours d''ex'#130'cution : aucun serveur Git d''OS2-Zero.');
    SOut('  (GITSRV /START le d'#130'marre ; dans la fen'#136'tre, Options -> D'#130'marrer avec');
    SOut('  OS/2 ajoute la ligne RUN= '#133' CONFIG.SYS)');
    { autre programme sur les ports configures ? }
    K := StaProbePort(CfgGitPort, False, S, J);
    If (K = 0) Or (K = 6) Then
      SOut('  Le port ' + IStr(CfgGitPort) + ' r'#130'pond pourtant (autre programme) : ' + Copy(S, 1, 40));
    K := StaProbePort(CfgHttpPort, True, S, J);
    If (K = 0) Or (K = 6) Then
      SOut('  Le port ' + IStr(CfgHttpPort) + ' r'#130'pond pourtant (autre programme) : ' + Copy(S, 1, 40));
    StaCode := 2;
    SOut('');
  End
  Else If NOk > 0 Then StaCode := 0
  Else StaCode := 1;
  Case StaCode Of
    0 : SOut('R'#130'sultat : EN SERVICE (code de sortie 0)');
    1 : SOut('R'#130'sultat : GITSRV EN COURS, SANS SERVICE GIT (code de sortie 1)');
  Else
    SOut('R'#130'sultat : PAS EN COURS (code de sortie 2)');
  End;
End;

{ GITSRV /STOP : demander l'arret a chaque GITSRV en cours }
Procedure StopCmd;
Var K, N, T0 : LongInt; B : PStaBlock; Pids : Array[0..StaSlots - 1] Of LongInt; Left : Boolean; Nm : String;
Begin
  B := StaPeek(True);
  N := 0;
  For K := 0 To StaSlots - 1 Do
  Begin
    Pids[K] := 0;
    If SlotAlive(B, K) Then
    Begin
      Pids[K] := B^.Slot[K].Pid;
      B^.Slot[K].StopReq := 1;
      Inc(N);
    End;
  End;
  If N = 0 Then
  Begin
    SOut('GITSRV n''est pas en cours d''ex'#130'cution (rien '#133' arr'#136'ter).');
    StaCode := 2;
    Exit;
  End;
  {$IFNDEF OS2PC}
  StaSave(StaLocal);
  {$ENDIF}
  SOut('Arr'#136't du serveur Git demand'#130' (' + IStr(N) + ' instance(s)) ...');
  T0 := PTicks;
  Repeat
    PSleep(500);
    Left := False;
    For K := 0 To StaSlots - 1 Do
      If Pids[K] <> 0 Then
        If PidAlive(Pids[K], Nm) Then Left := True Else Pids[K] := 0;
    {$IFNDEF OS2PC}
    { Linux : la demande a pu etre ecrasee par une mise a jour du serveur }
    If Left Then
    Begin
      B := StaPeek(True);
      If B <> Nil Then
      Begin
        For K := 0 To StaSlots - 1 Do
          If (Pids[K] <> 0) And (B^.Slot[K].Pid = Pids[K]) Then B^.Slot[K].StopReq := 1;
        StaSave(StaLocal);
      End;
    End;
    {$ENDIF}
  Until (Not Left) Or (PTicks - T0 > 15000);
  If Left Then
  Begin
    SOut('Le serveur Git ne s''est pas arr'#136't'#130' en 15 s (bo'#140'te de dialogue ouverte ?).');
    StaCode := 1;
  End
  Else
  Begin
    SOut('Serveur Git arr'#136't'#130'.');
    StaCode := 0;
  End;
End;

{ ==================================================================== }
{ Auto-test, ligne de commande                                          }
{ ==================================================================== }

Procedure Check(Nm, Got, Want : String; Var Ok : LongInt);
Begin
  If Got = Want Then
  Begin
    WriteLn('  OK   ', Nm);
    Inc(Ok);
  End
  Else WriteLn('  ECHEC ', Nm, ' : ', Got, ' au lieu de ', Want);
End;

Procedure SelfTest;
Var Ok, K, Used : LongInt; C : TSha1; H : TOid; T : TB32; S : String; A, B, Dl, O : TBuf;
Begin
  Ok := 0;
  WriteLn('GITSRV ', AppVer, ' : auto-test');
  S := 'abc';
  Sha1Init(C); Sha1Str(C, S); Sha1Final(C, H);
  Check('SHA-1 "abc"', OidHex(H), 'a9993e364706816aba3e25717850c26c9cd0d89d', Ok);
  S := '';
  For K := 1 To 200 Do S := S + Chr(97 + K Mod 26);
  Sha1Init(C); Sha1Str(C, S); Sha1Str(C, S); Sha1Final(C, H);
  Check('SHA-1 400 octets', OidHex(H), '9cdbf88ba9aceb4877bac3cc9df38622940520f9', Ok);
  S := 'hello'#10;
  ObjHash(OtBlob, @S[1], Length(S), H);
  Check('objet blob "hello\n" (git hash-object)', OidHex(H), 'ce013625030ba8dba906f756967f9e9ca394464a', Ok);
  S := 'abc';
  Sha256(@S[1], 3, T);
  Check('SHA-256 "abc"', HexOf(@T, 32), 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad', Ok);
  S := 'salt';
  Pbkdf2('password', @S[1], 4, 1, T);
  Check('PBKDF2-HMAC-SHA-256 (1 tour)', HexOf(@T, 32), '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b', Ok);
  Pbkdf2('password', @S[1], 4, 4096, T);
  Check('PBKDF2-HMAC-SHA-256 (4096 tours)', HexOf(@T, 32),
    'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a', Ok);
  { zlib : aller et retour }
  BufInit(A); BufInit(B); BufInit(Dl); BufInit(O);
  For K := 0 To 99999 Do BufByte(A, Ord('a') + (K * 7 + K Div 100) Mod 23);
  ZDeflate(A.P, 0, A.N, B);
  If ZInflate(B.P, 0, B.N, O, Used) And (O.N = A.N) And (Used = B.N) And SameBytes(A.P, O.P, A.N) Then
    Check('zlib (100 000 octets, ' + IStr(B.N) + ' compress'#130's)', 'ok', 'ok', Ok)
  Else Check('zlib aller et retour', 'diff'#130'rent', 'ok', Ok);
  { delta : copie de 5 octets de la base, insertion de 6 octets }
  A.N := 0; BufStr(A, 'hello world');
  Dl.N := 0;
  BufByte(Dl, 11); BufByte(Dl, 11);
  BufByte(Dl, $90); BufByte(Dl, 5);
  BufByte(Dl, 6); BufStr(Dl, ' there');
  O.N := 0;
  S := '';
  If DeltaApply(A, Dl, O) Then For K := 0 To O.N - 1 Do S := S + Chr(O.P^[K]);
  Check('delta (copie et insertion)', S, 'hello there', Ok);
  BufFree(A); BufFree(B); BufFree(Dl); BufFree(O);
  WriteLn('GITSRV : ', Ok, '/8 essais reussis.');
End;

Procedure Usage;
Begin
  WriteLn('GITSRV ', AppVer, ' - Serveur Git d''OS2-Zero (git:// et smart HTTP)');
  WriteLn;
  WriteLn('  GITSRV                 fenetre du serveur');
  WriteLn('  GITSRV /START          serveur demarre tout de suite (CONFIG.SYS : RUN=)');
  WriteLn('  GITSRV /MIN            fenetre reduite (avec /START)');
  WriteLn('  GITSRV /PORT:n         port git:// (defaut 9418), pour cette fois');
  WriteLn('  GITSRV /HTTPPORT:n     port HTTP (defaut 8080), pour cette fois');
  WriteLn('  GITSRV /ROOT:dossier   dossier des depots (defaut C:\GIT), pour cette fois');
  WriteLn('  GITSRV /NEWREPO:nom    creer le depot nu nom.git');
  WriteLn('  GITSRV /DELREPO:nom    supprimer le depot nom.git');
  WriteLn('  GITSRV /LIST           liste des depots');
  WriteLn('  GITSRV /ADDUSER:nom /PASSWORD:motdepasse   creer ou changer un compte (push)');
  WriteLn('  GITSRV /DELUSER:nom    supprimer un compte');
  WriteLn('  GITSRV /SELFTEST       essais des algorithmes');
  WriteLn('  GITSRV /STATUS         un GITSRV tourne-t-il et sert-il les depots ? (PID, ports');
  WriteLn('                         git:// et HTTP sondes, depuis quand, connexion en cours,');
  WriteLn('                         compteurs, depots servis, comptes) ; code de sortie 0 en');
  WriteLn('                         service, 1 en cours sans service, 2 pas en cours');
  WriteLn('                         (aussi -STATUS, --status)');
  WriteLn('  GITSRV /STOP           arreter le GITSRV en cours (serveur et fenetre) ; code 0');
  WriteLn('                         arrete, 1 pas arrete en 15 s, 2 pas en cours');
  WriteLn('  GITSRV /?              cette aide');
  WriteLn;
  WriteLn('Cloner : git clone git://adresse/nom.git ou git clone http://adresse:8080/nom.git');
  WriteLn('Envoyer : git push http://compte@adresse:8080/nom.git (mot de passe demande).');
End;

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptPort, OptHttpPort, OptExit : LongInt;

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

Procedure ListRepos;
Var I : LongInt;
Begin
  RepoScan(SrvRepos);
  WriteLn('Depots de ', CfgRoot, ' : ', SrvRepos.N);
  For I := 0 To SrvRepos.N - 1 Do
    WriteLn('  ', SrvRepos.Nm[I], '.git  ', SrvRepos.Br[I], ' branche(s), ', SrvRepos.Tg[I], ' etiquette(s)  ',
      SrvRepos.Ds[I]);
End;

Procedure ParseArgs;
Var K, Act : LongInt; A, U, Nm, Pw, R : String;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0; OptHttpPort := 0; OptExit := 0;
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
    Else If Copy(U, 1, 6) = '/PORT:' Then OptPort := SVal(Copy(A, 7, 10), 0)
    Else If Copy(U, 1, 10) = '/HTTPPORT:' Then OptHttpPort := SVal(Copy(A, 11, 10), 0)
    Else If Copy(U, 1, 6) = '/ROOT:' Then CfgRoot := Copy(ArgVal(A, 7, K), 1, 79)
    Else If Copy(U, 1, 9) = '/NEWREPO:' Then
    Begin
      Act := 3; Nm := ArgVal(A, 10, K);
    End
    Else If Copy(U, 1, 9) = '/DELREPO:' Then
    Begin
      Act := 4; Nm := ArgVal(A, 10, K);
    End
    Else If U = '/LIST' Then Act := 5
    Else If Copy(U, 1, 9) = '/ADDUSER:' Then
    Begin
      Act := 1; Nm := ArgVal(A, 10, K);
    End
    Else If Copy(U, 1, 9) = '/DELUSER:' Then
    Begin
      Act := 2; Nm := ArgVal(A, 10, K);
    End
    Else If Copy(U, 1, 10) = '/PASSWORD:' Then Pw := ArgVal(A, 11, K)
    Else If (U = '/STATUS') Or (U = '-STATUS') Or (U = '--STATUS') Then
    Begin
      StatusCmd;
      OptExit := StaCode;
      OptQuit := True;
      Exit;
    End
    Else If (U = '/STOP') Or (U = '-STOP') Or (U = '--STOP') Then
    Begin
      StopCmd;
      OptExit := StaCode;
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
      WriteLn('GITSRV : parametre inconnu ', A, ' (GITSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  If ((OptPort <> 0) And ((OptPort < 1) Or (OptPort > 65535))) Or
     ((OptHttpPort <> 0) And ((OptHttpPort < 1) Or (OptHttpPort > 65535))) Then
  Begin
    WriteLn('GITSRV : port invalide.');
    OptQuit := True;
    Exit;
  End;
  Case Act Of
    1 :
      Begin
        R := UserSet(Nm, Pw);
        FillChar(Pw, SizeOf(Pw), 0);
        If R = '' Then WriteLn('GITSRV : compte ', Nm, ' enregistre.') Else WriteLn('GITSRV : ', R);
        OptQuit := True;
      End;
    2 :
      Begin
        If UserDel(Nm) Then WriteLn('GITSRV : compte ', Nm, ' supprime.')
        Else WriteLn('GITSRV : compte ', Nm, ' introuvable.');
        OptQuit := True;
      End;
    3 :
      Begin
        If Not PIsDir(CfgRoot) Then MkDirs(CfgRoot);
        R := RepoCreate(Nm, '', '');
        If R = '' Then WriteLn('GITSRV : depot ', RepoDir(Nm), ' cree.') Else WriteLn('GITSRV : ', R);
        OptQuit := True;
      End;
    4 :
      Begin
        R := RepoDelete(Nm);
        If R = '' Then WriteLn('GITSRV : depot ', Nm, '.git supprime.') Else WriteLn('GITSRV : ', R);
        OptQuit := True;
      End;
    5 :
      Begin
        ListRepos;
        OptQuit := True;
      End;
  End;
End;

Procedure CoreInit;
Begin
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  FillChar(OidZero, SizeOf(OidZero), 0);
  BufInit(Inb); BufInit(Outb);
  PackN := 0; RxCap := 0; DcClear;
  New(Refs);
  Refs^.N := 0;
  CSock := -1;
  {$IFNDEF OS2PC}
  fpSignal(SIGPIPE, SignalHandler(SIG_IGN));
  {$ENDIF}
  PickDir;
  CfgLoad;
  UsersLoad;
  RandFill(@AuthKey, 16);
  AuthForget;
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
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40; ES_UNREADABLE = $80;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  LM_DELETEALL = $016E;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22;
  { commandes }
  cmQuit = 100; cmNewRepo = 101; cmRepos = 102; cmInfo = 103;
  cmStart = 110; cmStop = 111; cmSettings = 113; cmArch = 115; cmProto = 116;
  cmUsers = 120; cmAddUser = 121;
  cmAuto = 130; cmLog = 131; cmAnon = 132; cmGitPush = 133;
  cmHelp = 140; cmAbout = 141;
  idOk = 200; idCancel = 201; idAdd = 202; idPw = 203; idDel = 204; idList = 205;
  idNewRepo = 206; idRepoDel = 207; idRepoInfo = 208;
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
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  PaintH : LongInt;
  SrvTid : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  NDlgCtl : LongInt;
  DlgUser : String[32];
  DlgBack : Boolean;       { boite ouverte depuis Depots ou Utilisateurs : y revenir }
  TickN : LongInt;
  AutoOn : Boolean;        { ligne RUN= dans CONFIG.SYS (relue a chaque changement) }

{ chaines ASCIIZ pour PM (fil de la fenetre seulement) }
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

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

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

{ boite de message ouverte : la minuterie ne redessine pas la fenetre
  (sinon PM efface et redessine la boite a chaque seconde) }
Var InBox : LongInt;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Var Ow : LongInt;
Begin
  Ow := MainFr;
  If DlgFr <> 0 Then Ow := DlgFr;
  Inc(InBox);
  Ask := WinMessageBox(HWND_DESKTOP, Ow, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InBox);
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

Function Octets(N : LongInt) : String;
Begin
  If N < 10240 Then Octets := IStr(N) + ' octets'
  Else If N < 10485760 Then Octets := IStr(N Div 1024) + ' Ko'
  Else Octets := IStr(N Div 1048576) + ' Mo';
End;

Function OurAddr : String;
Begin
  If MyIpAddr = 0 Then OurAddr := 'adresse' Else OurAddr := IpStr(MyIpAddr);
End;

Function HttpUrl(Nm : String) : String;
Begin
  If SrvHttpPort = 80 Then HttpUrl := 'http://' + OurAddr + '/' + Nm + '.git'
  Else HttpUrl := 'http://' + OurAddr + ':' + IStr(SrvHttpPort) + '/' + Nm + '.git';
End;

Function GitUrl(Nm : String) : String;
Begin
  If SrvGitPort = 9418 Then GitUrl := 'git://' + OurAddr + '/' + Nm + '.git'
  Else GitUrl := 'git://' + OurAddr + ':' + IStr(SrvGitPort) + '/' + Nm + '.git';
End;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W, Mx : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Mx := (W - 40) Div 8;
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Serveur Git d''OS2-Zero (git:// port ' + IStr(SrvGitPort) + ', HTTP port ' + IStr(SrvHttpPort) + ')',
    ClrWhite);
  { serveur }
  Groove(Hps, 8, 46, W - 8, 138, 'Serveur');
  If SrvRun Then
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrGreen);
    S := 'En marche :';
    If SrvGitOk Then S := S + ' git:// ' + IStr(SrvGitPort);
    If SrvHttpOk Then S := S + ' HTTP ' + IStr(SrvHttpPort);
    If CurOn Then S := S + ' - connexion en cours' Else S := S + ' - en attente d''un client';
  End
  Else
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrRed);
    S := 'Arr'#136't'#130;
    If SrvMsg <> '' Then S := S + ' : ' + SrvMsg
    Else S := S + ' : d'#130'p'#147'ts inaccessibles (Serveur -> D'#130'marrer)';
  End;
  Txt(Hps, 40, 62, Copy(S, 1, Mx - 3), 0);
  Txt(Hps, 20, 80, Copy('Adresses : ' + HttpUrl('nom') + '   ' + GitUrl('nom'), 1, Mx), ClrNavy);
  If CfgAnonRead Then S := 'Lecture : anonyme' Else S := 'Lecture : avec un compte (HTTP)';
  If CfgGitPush Then S := S + '   Envoi : compte HTTP ou git:// ANONYME'
  Else S := S + '   Envoi (push) : compte, par HTTP';
  S := S + '   Comptes : ' + IStr(NUsers);
  Txt(Hps, 20, 98, Copy(S, 1, Mx), 0);
  If AutoOn Then S := 'D'#130'marrage avec OS/2 : oui' Else S := 'D'#130'marrage avec OS/2 : non';
  S := S + '   Connexions : ' + IStr(StatConn) + '   clones/fetch : ' + IStr(StatFetch) + '   push : ' + IStr(StatPush);
  Txt(Hps, 20, 116, Copy(S, 1, Mx), 0);
  { depots }
  Groove(Hps, 8, 150, W - 8, 236, 'D'#130'p'#147'ts');
  S := IStr(WinRepos.N) + ' d'#130'p'#147't(s) dans ' + CfgRoot;
  If WinRepos.N = 0 Then S := S + ' (Fichier -> Nouveau d'#130'p'#147't)';
  Txt(Hps, 20, 166, Copy(S, 1, Mx), 0);
  Y := 184;
  For K := 0 To MinI(WinRepos.N, 3) - 1 Do
  Begin
    If (K = 2) And (WinRepos.N > 3) Then
    Begin
      Txt(Hps, 20, Y, '... et ' + IStr(WinRepos.N - 2) + ' autres (Fichier -> G'#130'rer les d'#130'p'#147'ts)', ClrDark);
      Break;
    End;
    S := WinRepos.Nm[K] + '.git';
    While Length(S) < 22 Do S := S + ' ';
    S := S + ' ' + IStr(WinRepos.Br[K]) + ' br., ' + IStr(WinRepos.Tg[K]) + ' '#130't.   ' + WinRepos.Ds[K];
    Txt(Hps, 20, Y, Copy(S, 1, Mx), ClrNavy);
    Y := Y + 16;
  End;
  { connexions }
  Groove(Hps, 8, 248, W - 8, 316, 'Connexions');
  If CurOn Then
  Begin
    S := 'En cours : ' + CurProto + ' ' + IpStr(CIp) + ' ' + CurSvc + ' ' + CurRepo;
    If CurUser <> '' Then S := S + ' (' + CurUser + ')';
    S := S + ', ' + IStr((PTicks - CurT0) Div 1000) + ' s, ' + Octets(CurOut) + ' envoy'#130's';
    Txt(Hps, 20, 264, Copy(S, 1, Mx), ClrGreen);
  End
  Else Txt(Hps, 20, 264, Copy('Aucune connexion en cours.   Envoy'#130's : ' + Octets(StatBytesOut) + ', re'#135'us : ' +
    Octets(StatBytesIn), 1, Mx), ClrDark);
  Y := 282;
  For K := MaxI(0, RecSeq - 2) To RecSeq - 1 Do
  Begin
    Txt(Hps, 20, Y, Copy(RecLine[K And 7], 1, Mx), 0);
    Y := Y + 16;
  End;
  { journal }
  Groove(Hps, 8, 328, W - 8, PaintH - 8, 'Journal');
  Txt(Hps, 20, 344, 'Refus : ' + IStr(StatRefused) + '   mots de passe refus'#130's : ' + IStr(StatAuthFail) +
      '   (Options -> Afficher le journal)', 0);
  Y := 362;
  K := MaxI(1, (PaintH - 12 - 362) Div 16);
  For K := MaxI(0, LogSeq - K) To LogSeq - 1 Do
  Begin
    If Y + 16 > PaintH - 10 Then Break;
    Txt(Hps, 20, Y, Copy(LogRing[K And 15], 12, Mx), ClrDark);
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
  MAttr(cmAuto, MIA_CHECKED, AutoOn);
  MAttr(cmAnon, MIA_CHECKED, CfgAnonRead);
  MAttr(cmGitPush, MIA_CHECKED, CfgGitPush);
End;

{ --- CONFIG.SYS : RUN=...GITSRV.EXE /START /MIN --- }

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
  If S = '' Then S := 'C:\GITSRV.EXE';
  MyExe := UpStr(S);
End;

Function AutoStartOn : Boolean;
Var B : TBuf; K : LongInt; L : String; On_ : Boolean;
Begin
  On_ := False;
  BufInit(B);
  If FileLoad(CfgSysPath, B, 262144) Then
  Begin
    L := '';
    For K := 0 To B.N Do
      If (K = B.N) Or (B.P^[K] = 10) Or (B.P^[K] = 13) Then
      Begin
        L := UpStr(Trim(L));
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('GITSRV', L) > 0) Then On_ := True;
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
  BufInit(B);
  If Not FileLoad(CfgSysPath, B, 262144) Then Exit;
  BufInit(O);
  L := ''; Done := False;
  For K := 0 To B.N Do
    If (K = B.N) Or (B.P^[K] = 10) Then
    Begin
      If (Length(L) > 0) And (L[Length(L)] = #13) Then Delete(L, Length(L), 1);
      U := UpStr(Trim(L));
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('GITSRV', U) > 0) Then
      Begin
        If On_ And Not Done Then
        Begin
          BufStr(O, 'RUN=' + MyExe + ' /START /MIN' + Crlf);
          Done := True;
        End;
      End
      Else If (K < B.N) Or (L <> '') Then BufStr(O, L + Crlf);
      L := '';
    End
    Else If Length(L) < 250 Then L := L + Chr(B.P^[K]);
  If On_ And Not Done Then BufStr(O, 'RUN=' + MyExe + ' /START /MIN' + Crlf);
  SetAutoStart := FileSave(CfgSysPath, O.P, O.N);
  BufFree(B); BufFree(O);
  AutoOn := AutoStartOn;
  If AutoOn Then LogMsg('CONFIG.SYS : RUN=' + MyExe + ' /START /MIN ajout'#130'.')
  Else LogMsg('CONFIG.SYS : ligne RUN= du Serveur Git retir'#130'e.');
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
  SrvGitPort := CfgGitPort; SrvHttpPort := CfgHttpPort;
  If OptPort > 0 Then SrvGitPort := OptPort;
  If OptHttpPort > 0 Then SrvHttpPort := OptHttpPort;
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
  While SrvRun And (PTicks - T < 8000) Do PSleep(50);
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
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 79, 0);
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GitSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  DlgOpen(1, 'Param'#138'tres du Serveur Git', 580, 430);
  Lbl('Port git:// (TCP, 9418 d''habitude) :', 12, 12, 340);
  Dummy := Entry(idE0, IStr(CfgGitPort), 360, 12, 90, 0);
  Lbl('Port HTTP (TCP) :', 12, 40, 340);
  Dummy := Entry(idE0 + 1, IStr(CfgHttpPort), 360, 40, 90, 0);
  Lbl('Dossier des d'#130'p'#147'ts :', 12, 68, 170);
  Dummy := Entry(idE0 + 2, CfgRoot, 190, 68, 376, 0);
  Lbl('Branche des nouveaux d'#130'p'#147'ts :', 12, 96, 340);
  Dummy := Entry(idE0 + 3, CfgBranch, 360, 96, 140, 0);
  Lbl('Taille maximale d''un envoi (Mo) :', 12, 124, 340);
  Dummy := Entry(idE0 + 4, IStr(CfgMaxPushMb), 360, 124, 90, 0);
  Lbl(#144'checs avant verrouillage d''une adresse :', 12, 152, 340);
  Dummy := Entry(idE0 + 5, IStr(CfgMaxFail), 360, 152, 90, 0);
  Lbl('Dur'#130'e du verrouillage (min) :', 12, 180, 340);
  Dummy := Entry(idE0 + 6, IStr(CfgLockMin), 360, 180, 90, 0);
  Dummy := CheckBox(idChk0, 'Protocole git:// (lecture sans compte)', CfgGitOn, 12, 212);
  Dummy := CheckBox(idChk0 + 1, 'Smart HTTP (lecture ; envoi avec un compte)', CfgHttpOn, 12, 238);
  Dummy := CheckBox(idChk0 + 2, 'Lecture anonyme (clone et fetch sans compte)', CfgAnonRead, 12, 264);
  Dummy := CheckBox(idChk0 + 3, 'Envoi (push) anonyme par git:// (d'#130'conseill'#130')', CfgGitPush, 12, 290);
  Dummy := CheckBox(idChk0 + 4, 'Journal des connexions (GITSRV.LOG)', CfgLog, 12, 316);
  Dummy := CheckBox(idChk0 + 5, 'D'#130'marrer le serveur avec OS/2 (CONFIG.SYS)', AutoOn, 12, 342);
  Lbl('Un changement de port ou de dossier red'#130'marre le serveur.', 12, 368, 556);
  Buttons(396);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var Gp, Hp, Mb, F, L : LongInt; Rt, Br : String; Restart, Auto : Boolean;
Begin
  Gp := SVal(CtlText(idE0), -1); Hp := SVal(CtlText(idE0 + 1), -1);
  Rt := Trim(CtlText(idE0 + 2)); Br := Trim(CtlText(idE0 + 3));
  Mb := SVal(CtlText(idE0 + 4), -1); F := SVal(CtlText(idE0 + 5), -1); L := SVal(CtlText(idE0 + 6), -1);
  If (Gp < 1) Or (Gp > 65535) Or (Hp < 1) Or (Hp > 65535) Or (Gp = Hp) Then
  Begin
    Dummy := Ask('Les ports doivent '#136'tre entre 1 et 65535 et diff'#130'rents.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Mb < 1) Or (Mb > 1024) Or (F < 1) Or (F > 100) Or (L < 1) Or (L > 1440) Then
  Begin
    Dummy := Ask('Valeurs permises : envoi 1 '#133' 1024 Mo, '#130'checs 1 '#133' 100, verrouillage 1 '#133' 1440 min.',
                 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If Not BranchOk(Br) Then
  Begin
    Dummy := Ask('Nom de branche invalide : ' + Br, 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  While (Length(Rt) > 3) And (Rt[Length(Rt)] = '\') Do Delete(Rt, Length(Rt), 1);
  If Rt = '' Then
  Begin
    Dummy := Ask('Indiquez le dossier des d'#130'p'#147'ts (ex. C:\GIT).', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If Not PIsDir(Rt) Then MkDirs(Rt);
  If Not PIsDir(Rt) Then
  Begin
    Dummy := Ask('Impossible de cr'#130'er le dossier ' + Rt + '.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If Checked(idChk0 + 3) And Not CfgGitPush Then
    If Ask('Avec l''envoi anonyme par git://, n''importe qui sur le r'#130'seau peut modifier les d'#130'p'#147'ts. ' +
           'Continuer ?', 'Param'#138'tres', MB_YESNO Or MB_ICONWARNING) <> MBID_YES Then Exit;
  Restart := SrvRun And ((Gp <> SrvGitPort) Or (Hp <> SrvHttpPort) Or (UpStr(Rt) <> UpStr(CfgRoot)) Or
             (Checked(idChk0) <> CfgGitOn) Or (Checked(idChk0 + 1) <> CfgHttpOn));
  If Restart Then StopServer;
  CfgGitPort := Gp; CfgHttpPort := Hp; CfgRoot := Copy(Rt, 1, 79); CfgBranch := Copy(Br, 1, 40);
  CfgMaxPushMb := Mb; CfgMaxFail := F; CfgLockMin := L;
  CfgGitOn := Checked(idChk0); CfgHttpOn := Checked(idChk0 + 1); CfgAnonRead := Checked(idChk0 + 2);
  CfgGitPush := Checked(idChk0 + 3); CfgLog := Checked(idChk0 + 4);
  Auto := Checked(idChk0 + 5);
  OptPort := 0; OptHttpPort := 0;
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\GITSRV.CFG.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
  If Auto <> AutoOn Then
    If Not SetAutoStart(Auto) Then
      Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
  DlgClose;
  If Restart Then StartServer
  Else If Not SrvRun Then
  Begin
    SrvGitPort := CfgGitPort; SrvHttpPort := CfgHttpPort;
  End;
  RepoScan(WinRepos);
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
  DlgOpen(2, 'Utilisateurs du Serveur Git', 470, 300);
  Lbl('Comptes autoris'#130's '#133' envoyer (push) :', 12, 10, 300);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 270, 196, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 294, 36, 164, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Mot de passe...', BS_PUSHBUTTON Or WS_TABSTOP, 294, 68, 164, 26, idPw);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 294, 100, 164, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 294, 206, 164, 26, idCancel);
  Lbl('Mots de passe : PBKDF2-HMAC-SHA-256 sal'#130', pas en clair.', 12, 240, 450);
  Lbl('Lecture sans compte : Options -> Lecture anonyme.', 12, 262, 450);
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
  If DlgBack Then OpenUsers;
End;

{ textes de plus de 255 caracteres (aide, adresses) : assembles morceau
  par morceau dans HelpBuf }
Var
  HelpBuf : Array[0..1535] Of Byte;
  HelpLen : LongInt;

Procedure HelpAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < SizeOf(HelpBuf) - 2 Then
    Begin
      HelpBuf[HelpLen] := Ord(S[K]);
      Inc(HelpLen);
    End;
  HelpBuf[HelpLen] := 0;
End;

Procedure HelpShow(Cap : String);
Var Ow : LongInt;
Begin
  Ow := MainFr;
  If DlgFr <> 0 Then Ow := DlgFr;
  Inc(InBox);
  Dummy := WinMessageBox(HWND_DESKTOP, Ow, LongInt(@HelpBuf), Z2(Cap), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
  Dec(InBox);
End;

{ 4 : depots }
Procedure FillRepos;
Var K, H : LongInt; S : String;
Begin
  RepoScan(WinRepos);
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To WinRepos.N - 1 Do
  Begin
    S := WinRepos.Nm[K] + '.git';
    While Length(S) < 24 Do S := S + ' ';
    S := S + IStr(WinRepos.Br[K]) + ' br., ' + IStr(WinRepos.Tg[K]) + ' '#130't.';
    Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(S));
  End;
  If WinRepos.N > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenRepos;
Begin
  DlgOpen(4, 'D'#130'p'#147'ts du Serveur Git', 540, 320);
  Lbl('D'#130'p'#147'ts nus (bare) de ' + CfgRoot + ' :', 12, 10, 500);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 340, 216, idList);
  Dummy := Ctl(WC_BUTTON, 'Nouveau...', BS_PUSHBUTTON Or WS_TABSTOP, 364, 36, 164, 26, idNewRepo);
  Dummy := Ctl(WC_BUTTON, 'Adresses...', BS_PUSHBUTTON Or WS_TABSTOP, 364, 68, 164, 26, idRepoInfo);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 364, 100, 164, 26, idRepoDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 364, 226, 164, 26, idCancel);
  Lbl('Dossier nom.git : HEAD, objects, refs (comme git init --bare).', 12, 262, 516);
  Lbl('Un d'#130'p'#147't vide re'#135'oit son contenu par git push.', 12, 284, 516);
  FillRepos;
End;

Function SelRepo : String;
Var H, I : LongInt;
Begin
  SelRepo := '';
  H := WinWindowFromID(DlgCl, idList);
  I := WinSendMsg(H, LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I < WinRepos.N) Then SelRepo := WinRepos.Nm[I];
End;

Procedure RepoAddr(Nm : String);
Begin
  HelpLen := 0;
  HelpAdd('Cloner (lecture) :'#10'  git clone ' + HttpUrl(Nm) + #10);
  If CfgGitOn And CfgAnonRead Then HelpAdd('  git clone ' + GitUrl(Nm) + #10);
  HelpAdd(#10'Envoyer (compte du serveur) :'#10'  git push ' + HttpUrl(Nm) + ' main'#10#10);
  HelpAdd('Depuis un d'#130'p'#147't existant :'#10'  git remote add origin ' + HttpUrl(Nm) + #10'  git push -u origin main');
  HelpShow(Nm + '.git');
End;

{ 5 : nouveau depot }
Procedure OpenNewRepo;
Begin
  DlgOpen(5, 'Nouveau d'#130'p'#147't', 480, 214);
  Lbl('Nom (sans .git) :', 12, 14, 170);
  Dummy := Entry(idE0, '', 190, 14, 276, 0);
  Lbl('Description :', 12, 46, 170);
  Dummy := Entry(idE0 + 1, '', 190, 46, 276, 0);
  Lbl('Branche par d'#130'faut :', 12, 78, 170);
  Dummy := Entry(idE0 + 2, CfgBranch, 190, 78, 140, 0);
  Lbl('Nom : lettres sans accents, chiffres, - _ . (40 au plus).', 12, 110, 456);
  Lbl('Le d'#130'p'#147't est cr'#130#130' vide dans ' + Copy(CfgRoot, 1, 30) + '.', 12, 132, 456);
  Buttons(174);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure NewRepoOk;
Var Nm, R : String;
Begin
  Nm := Trim(CtlText(idE0));
  If Not PIsDir(CfgRoot) Then MkDirs(CfgRoot);
  R := RepoCreate(Nm, Trim(CtlText(idE0 + 1)), Trim(CtlText(idE0 + 2)));
  If R <> '' Then
  Begin
    Dummy := Ask(R, 'Nouveau d'#130'p'#147't', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Dummy := RepoNameOk(Nm);
  DlgClose;
  RepoScan(WinRepos);
  RepoAddr(Nm);
  If DlgBack Then OpenRepos;
End;

{ 6 : informations de connexion }
Procedure OpenInfo;
Var Nm, S : String;
Begin
  If Not NetOk Then NetOk := PNetInit;
  Nm := 'nom';
  If WinRepos.N > 0 Then Nm := WinRepos.Nm[0];
  DlgOpen(6, 'Informations de connexion', 600, 326);
  Lbl('Adresse de cet ordinateur : ' + OurAddr + '   d'#130'p'#147'ts : ' + Copy(CfgRoot, 1, 30), 12, 12, 580);
  If CfgAnonRead Then S := 'anonyme' Else S := 'avec un compte (HTTP seulement)';
  Lbl('Lecture : ' + S + '   comptes : ' + IStr(NUsers), 12, 30, 580);
  Lbl('Cloner :', 12, 56, 580);
  Lbl('  git clone ' + HttpUrl(Nm), 12, 74, 580);
  If CfgGitOn And CfgAnonRead Then Lbl('  git clone ' + GitUrl(Nm), 12, 92, 580)
  Else Lbl('  (git:// : lecture anonyme d'#130'sactiv'#130'e)', 12, 92, 580);
  Lbl('Envoyer (push), avec un compte (Utilisateurs -> Ajouter) :', 12, 118, 580);
  Lbl('  git push ' + HttpUrl(Nm) + ' main', 12, 136, 580);
  Lbl('  git remote add origin ' + HttpUrl(Nm), 12, 154, 580);
  Lbl('Git demande le nom et le mot de passe (ou un gestionnaire', 12, 180, 580);
  Lbl('d''identifiants s''en charge). HTTP n''est pas chiffr'#130' : r'#130'seau local', 12, 198, 580);
  Lbl('ou tunnel SSH (ssh -L 8080:localhost:' + IStr(SrvHttpPort) + ' ...).', 12, 216, 580);
  Lbl('Page des d'#130'p'#147'ts dans un navigateur : http://' + OurAddr + ':' + IStr(SrvHttpPort) + '/', 12, 242, 580);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, 284, 110, 26, idCancel);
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
  ArPages = 3;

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
  ArCmd('H|GITSRV : couches du Serveur Git et chemin d''une requ'#136'te');
  ArCmd('B|6|24|180|82|B|Client Git|git clone, fetch,|pull, push, ls-remote|(Linux, Windows,|macOS...)');
  ArCmd('L|6|108|B|git:// 9418, HTTP 8080');
  ArCmd('B|6|128|180|98|K|Fichiers C:\GITSRV|GITSRV.CFG r'#130'glages|GITSRV.USR comptes|GITSRV.LOG journal|' +
    'C:\GIT\nom.git d'#130'p'#147'ts');
  ArCmd('B|6|236|180|68|P|Fen'#136'tre PM|menus, panneau,|d'#130'p'#147'ts, comptes,|param'#138'tres');
  ArCmd('B|6|314|180|82|O|Noyau OS2KRNL|t'#131'ches (DosCreate-|Thread), fichiers|(IFS : HPFS, FAT32),|horloge, al'#130'a');
  ArCmd('Z|198|20|430|378|N|GITSRV.EXE : t'#131'che serveur du programme');
  ArCmd('B|206|38|414|38|T|TCPIP32.DLL + pilote (E1000, PCNET, ENA...)|socket, listen, accept ; recv/send ' +
    'non bloquants');
  ArCmd('B|206|84|414|53|B|git:// (git daemon) ou smart HTTP (HTTP/1.1)|"git-upload-pack /nom.git" ; GET ' +
    'info/refs, POST|HTTP : Basic, gzip, en morceaux, 401/403/404');
  ArCmd('B|206|145|414|68|G|git-upload-pack (clone, fetch, ls-remote)|r'#130'f'#130'rences : HEAD, branches, ' +
    #130'tiquettes|want, have, ACK, NAK (multi_ack_detailed)|pack fait '#133' la vol'#130'e, side-band-64k');
  ArCmd('B|206|221|414|68|M|git-receive-pack (push, compte exig'#130')|commandes : ancien nouveau r'#130'f'#130'rence ' +
    '; pack|deltas r'#130'solus, empreintes SHA-1, index v2|report-status : ok ou ng par r'#130'f'#130'rence');
  ArCmd('B|206|297|414|53|O|Magasin d''objets (d'#130'p'#147't nu)|objets libres (zlib), packs .pack + .idx v2|' +
    'refs/heads, refs/tags, packed-refs, HEAD');
  ArCmd('B|206|358|414|38|K|Syst'#138'me de fichiers : C:\GIT (ou D:\GIT)|un dossier nom.git par d'#130'p'#147't');
  ArCmd('D|N|412|76|412|84');
  ArCmd('D|N|412|137|412|145');
  ArCmd('D|N|412|213|412|221');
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
  ArCmd('H|Clone et fetch : git-upload-pack (protocole v0, sans ou avec '#130'tat)');
  ArCmd('B|20|22|144|18|B|Client Git');
  ArCmd('B|468|22|144|18|N|GITSRV (serveur)');
  ArCmd('V|B|92|40|312');
  ArCmd('V|N|540|40|312');
  ArCmd('N|4|50|1');
  ArCmd('L|100|44|K|git-upload-pack /demo.git (HTTP : GET info/refs)');
  ArCmd('A|K|92|62|540|62');
  ArCmd('N|4|77|2');
  ArCmd('L|100|71|N|HEAD, refs/heads/..., refs/tags/..., capacit'#130's');
  ArCmd('A|N|540|89|92|89');
  ArCmd('N|4|104|3');
  ArCmd('L|100|98|B|want <commit> multi_ack_detailed side-band-64k');
  ArCmd('A|B|92|116|540|116');
  ArCmd('N|4|131|4');
  ArCmd('L|100|125|B|have <commit> ... (32 par ronde), 0000');
  ArCmd('A|B|92|143|540|143');
  ArCmd('N|4|158|5');
  ArCmd('L|100|152|N|ACK <commit> common ... NAK (HTTP : fin)');
  ArCmd('A|N|540|170|92|170');
  ArCmd('N|4|185|6');
  ArCmd('L|100|179|B|have communs, done (HTTP : nouvelle requ'#136'te)');
  ArCmd('A|B|92|197|540|197');
  ArCmd('N|4|212|7');
  ArCmd('L|100|206|N|ACK <dernier commun> ou NAK (clone)');
  ArCmd('A|N|540|224|92|224');
  ArCmd('N|4|239|8');
  ArCmd('L|100|233|G|bande 2 : Envoi des objets : 45% (9/20)');
  ArCmd('A|G|540|251|92|251');
  ArCmd('N|4|266|9');
  ArCmd('L|100|260|G|bande 1 : PACK v2, objets zlib, SHA-1 final');
  ArCmd('A|G|540|278|92|278');
  ArCmd('N|4|293|10');
  ArCmd('L|100|287|K|0000 ; le client indexe le pack (index-pack)');
  ArCmd('A|K|540|305|92|305');
  ArCmd('B|20|318|592|78|K|Objets envoy'#130's (sans deltas)|commits atteints depuis les want, moins l''historique ' +
    'des have communs ;|arbres et fichiers nouveaux seulement ; lus dans les objets libres et|' +
    'les packs (deltas OFS et REF r'#130'solus, cache de 4 Mo).');
End;

Procedure ArPage3;
Begin
  ArCmd('H|Push : git-receive-pack par HTTP, compte et enregistrement');
  ArCmd('B|20|22|144|18|B|Client Git');
  ArCmd('B|468|22|144|18|N|GITSRV (serveur)');
  ArCmd('V|B|92|40|230');
  ArCmd('V|N|540|40|230');
  ArCmd('N|4|50|1');
  ArCmd('L|100|44|K|GET info/refs?service=git-receive-pack');
  ArCmd('A|K|92|62|540|62');
  ArCmd('N|4|77|2');
  ArCmd('L|100|71|R|401 + WWW-Authenticate: Basic');
  ArCmd('A|R|540|89|92|89');
  ArCmd('N|4|104|3');
  ArCmd('L|100|98|B|Authorization: Basic (compte:mot de passe)');
  ArCmd('A|B|92|116|540|116');
  ArCmd('N|4|131|4');
  ArCmd('L|100|125|N|r'#130'f'#130'rences + report-status delete-refs');
  ArCmd('A|N|540|143|92|143');
  ArCmd('N|4|158|5');
  ArCmd('L|100|152|B|POST : ancien nouveau r'#130'f'#130'rence, puis PACK');
  ArCmd('A|B|92|170|540|170');
  ArCmd('N|4|185|6');
  ArCmd('L|100|179|G|unpack ok, ok refs/heads/main (ou ng raison)');
  ArCmd('A|G|540|197|92|197');
  ArCmd('L|100|208|K|(git:// : envoi refus'#130' sauf option, sans compte)');
  ArCmd('B|20|240|290|158|G|V'#130'rification du compte|PBKDF2-HMAC-SHA-256 (20000 tours,|sel de 16 octets), ' +
    'temps constant ;|m'#130'moire 5 min (empreinte, jamais|le mot de passe) ; 5 '#130'checs :|adresse verrouill'#130'e ' +
    '5 min ;|HTTP non chiffr'#130' : r'#130'seau local|ou tunnel SSH');
  ArCmd('B|322|240|290|158|M|Enregistrement du pack|objets : zlib, SHA-1 ; deltas|' +
    'r'#130'solus en plusieurs passes ;|bases prises dans le d'#130'p'#147't|' +
    'ajout'#130'es ; pack-<sha>.pack et|.idx v2 ; r'#130'f'#130'rences dans|packed-refs ; HEAD vers la|1re branche si besoin');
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
    2 : ArTabName := '2. Clone, fetch';
    3 : ArTabName := '3. Push';
  End;
End;

Procedure ArPaint;
Var K, X : LongInt;
Begin
  ArFill(0, 0, ArW, ArClientH, $CCCCCC);
  ArPage(ArCur);
  { onglet courant : trait sous le bouton }
  For K := 1 To ArPages Do
  Begin
    X := 6 + (K - 1) * 146;
    If K = ArCur Then ArFill(X, ArBtnY - 4, X + 140, ArBtnY - 1, $000080);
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
                             6 + (K - 1) * 146, ArClientH - ArBtnY - 26, 140, 26, ArClient, HWND_TOP, K, 0, 0);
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

{ fermeture d'une boite : retour a la liste d'ou elle a ete ouverte }
Procedure DlgBackOrClose;
Var K : LongInt;
Begin
  K := DlgKind;
  DlgClose;
  If DlgBack Then
  Begin
    If K = 3 Then OpenUsers
    Else If K = 5 Then OpenRepos;
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt; Nm, R : String;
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
            4 : DlgClose;
            5 : NewRepoOk;
            6 : DlgClose;
          End;
        idCancel : DlgBackOrClose;
        idAdd :
          Begin
            DlgClose;
            DlgBack := True;
            OpenAccount('');
          End;
        idPw :
          Begin
            Nm := SelUser;
            If Nm <> '' Then
            Begin
              DlgClose;
              DlgBack := True;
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
        idNewRepo :
          Begin
            DlgClose;
            DlgBack := True;
            OpenNewRepo;
          End;
        idRepoInfo :
          Begin
            Nm := SelRepo;
            If Nm <> '' Then RepoAddr(Nm);
          End;
        idRepoDel :
          Begin
            Nm := SelRepo;
            If Nm <> '' Then
              If Ask('Supprimer d'#130'finitivement le d'#130'p'#147't ' + Nm + '.git et tout son historique ?',
                     'D'#130'p'#147'ts', MB_YESNO Or MB_ICONWARNING) = MBID_YES Then
              Begin
                If CurOn And (CurRepo = Nm + '.git') Then
                  Dummy := Ask('Une connexion utilise ce d'#130'p'#147't : r'#130'essayez dans un instant.', 'D'#130'p'#147'ts',
                               MB_OK Or MB_ICONWARNING)
                Else
                Begin
                  R := RepoDelete(Nm);
                  If R <> '' Then Dummy := Ask(R, 'D'#130'p'#147'ts', MB_OK Or MB_ICONERROR);
                  FillRepos;
                End;
              End;
          End;
      End;
    WM_CLOSE : DlgBackOrClose;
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
  S := DataDir + '\GITSRV.LOG';
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Dummy := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z('C:\NOTEPAD.EXE'));
End;

Procedure Help;
Begin
  HelpLen := 0;
  HelpAdd('Le Serveur Git h'#130'berge des d'#130'p'#147'ts Git sur OS2-Zero. Il ne fonctionne que pendant que GITSRV ');
  HelpAdd('est charg'#130' : quitter le programme arr'#136'te le serveur.'#10#10);
  HelpAdd('1. Fichier -> Nouveau d'#130'p'#147't (d'#130'p'#147't nu dans ' + Copy(CfgRoot, 1, 30) + ').'#10);
  HelpAdd('2. Utilisateurs -> Ajouter un utilisateur : compte exig'#130' pour envoyer (push).'#10);
  HelpAdd('3. Serveur -> D'#130'marrer (ou GITSRV /START ; Options -> D'#130'marrer avec OS/2 ajoute ');
  HelpAdd('RUN=C:\GITSRV.EXE /START /MIN '#133' CONFIG.SYS).'#10);
  HelpAdd('4. Sur un autre ordinateur : git clone http://adresse:' + IStr(SrvHttpPort) + '/nom.git, ');
  HelpAdd('ou git clone git://adresse/nom.git ; git push demande le compte et le mot de passe.'#10#10);
  HelpAdd('Fichier -> Informations de connexion donne les commandes exactes. Journal : ' + DataDir + '\GITSRV.LOG ; ');
  HelpAdd('param'#138'tres de la ligne de commande : GITSRV /?.'#10#10);
  HelpAdd('GITSRV /STATUS (ligne de commande) dit si un Serveur Git tourne et s''il r'#130'pond (code 0 en ');
  HelpAdd('service, 1 en cours sans service, 2 pas en cours) ; GITSRV /STOP l''arr'#136'te.');
  HelpShow('Aide - Serveur Git');
End;

Procedure Proto;
Begin
  HelpLen := 0;
  HelpAdd('Protocoles de transfert de Git (version 0) :'#10#10);
  HelpAdd('git:// (port 9418, comme git daemon) : lecture sans compte ; l''envoi n''y est permis que par ');
  HelpAdd('Options -> Envoi anonyme par git://.'#10#10);
  HelpAdd('Smart HTTP (port ' + IStr(SrvHttpPort) + ') : GET /nom.git/info/refs?service=git-upload-pack ');
  HelpAdd('ou git-receive-pack, puis POST /nom.git/git-upload-pack (clone, fetch) ou git-receive-pack (push, ');
  HelpAdd('authentification Basic). Corps gzip et en morceaux accept'#130's.'#10#10);
  HelpAdd('Clone et fetch : r'#130'f'#130'rences, want, have, ACK/NAK (multi_ack_detailed), puis un pack v2 fait ');
  HelpAdd(#133' la vol'#130'e (sans deltas), envoy'#130' par side-band-64k. Push : commandes, pack (deltas OFS ou ');
  HelpAdd('REF), index v2, report-status. Non pris en charge : protocole v2 (le client revient au v0), ');
  HelpAdd('clones partiels (--depth, --filter), HTTPS (utiliser un tunnel SSH).');
  HelpShow('Protocole Git');
End;

Var
  StaStopping : Boolean;       { GITSRV /STOP recu }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
      Begin
      { case du bloc d'etat (GITSRV /STATUS) ; GITSRV /STOP : arreter le
        serveur et quitter (pas pendant une boite de message) }
      If StaSync(False) And (InBox = 0) And Not StaStopping Then
      Begin
        StaStopping := True;
        LogMsg('Arr'#136't demand'#130' par GITSRV /STOP.');
        StopServer;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
      { boite ou schemas ouverts : rien a rafraichir (sinon PM redessine
        sans arret) }
      If (ArFrame = 0) And (DlgFr = 0) And (InBox = 0) Then
      Begin
        Inc(TickN);
        If RepoDirty Or (TickN Mod 10 = 0) Then
        Begin
          RepoDirty := False;
          RepoScan(WinRepos);
        End;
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
          cmNewRepo :
            Begin
              DlgBack := False;
              OpenNewRepo;
            End;
          cmRepos :
            Begin
              DlgBack := False;
              OpenRepos;
            End;
          cmInfo : OpenInfo;
          cmStart : StartServer;
          cmStop : StopServer;
          cmSettings : OpenSettings;
          cmUsers :
            Begin
              DlgBack := False;
              OpenUsers;
            End;
          cmAddUser :
            Begin
              DlgBack := False;
              OpenAccount('');
            End;
          cmAuto :
            If Not SetAutoStart(Not AutoOn) Then
              Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Options', MB_OK Or MB_ICONERROR);
          cmAnon :
            Begin
              CfgAnonRead := Not CfgAnonRead;
              Dummy := Ord(CfgSave);
              If CfgAnonRead Then LogMsg('Lecture anonyme permise.') Else LogMsg('Lecture anonyme interdite.');
            End;
          cmGitPush :
            If CfgGitPush Then
            Begin
              CfgGitPush := False;
              Dummy := Ord(CfgSave);
              LogMsg('Envoi anonyme par git:// interdit.');
            End
            Else If Ask('Avec l''envoi anonyme par git://, n''importe qui sur le r'#130'seau peut modifier les ' +
                        'd'#130'p'#147'ts. Continuer ?', 'Options', MB_YESNO Or MB_ICONWARNING) = MBID_YES Then
            Begin
              CfgGitPush := True;
              Dummy := Ord(CfgSave);
              LogMsg('Envoi anonyme par git:// permis.');
            End;
          cmLog : OpenLog;
          cmHelp : Help;
          cmProto : Proto;
          cmArch : ArOpen('Architecture du Serveur Git', MainFr, MainCl);
          cmAbout :
            Dummy := Ask('Serveur Git d''OS2-Zero, version ' + AppVer + '.'#10 +
              'git:// et smart HTTP : clone, fetch, push ; d'#130'p'#147'ts nus, packs v2, zlib, SHA-1, ' +
              #130'crit en Pascal (OS2PC).', 'A propos', MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If CurOn Then
          If Ask('Une connexion est en cours (' + CurProto + ' ' + CurRepo + '). Arr'#136'ter le serveur et quitter ?',
                 'Serveur Git', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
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
  InBox := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('GitSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GitSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; ArFrame := 0; TickN := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GitSrvMain'),
                               Z2('Serveur Git'), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmNewRepo, '~Nouveau d'#130'p'#147't...');
  MAdd(cmRepos, '~G'#130'rer les d'#130'p'#147'ts...');
  MAdd(0, '');
  MAdd(cmInfo, '~Informations de connexion...');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Serveur');
  MAdd(cmStart, '~D'#130'marrer');
  MAdd(cmStop, '~Arr'#136'ter');
  MAdd(0, '');
  MAdd(cmSettings, '~Param'#138'tres...');
  MSubEnd;
  MSubBegin(302, '~Utilisateurs');
  MAdd(cmUsers, '~G'#130'rer les utilisateurs...');
  MAdd(cmAddUser, '~Ajouter un utilisateur...');
  MSubEnd;
  MSubBegin(303, '~Options');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MAdd(cmAnon, '~Lecture anonyme');
  MAdd(cmGitPush, '~Envoi anonyme par git://');
  MAdd(0, '');
  MAdd(cmLog, 'Afficher le ~journal');
  MSubEnd;
  MSubBegin(304, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmProto, '~Protocole Git...');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur Git');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(640, CX); H := MinI(460, CY - 40);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  { /MIN (ligne RUN=) : la fenetre est d'abord placee avec sa taille, puis
    reduite ; reduite dans le meme appel, PMWIN retiendrait une position de
    restauration sans taille et la fenetre disparaitrait a Restaurer }
  If OptMin Then Fl := SWP_SIZE Or SWP_MOVE
  Else Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], Fl);
  If OptMin Then Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  AutoOn := AutoStartOn;
  NetOk := PNetInit;
  { case du bloc d'etat (GITSRV /STATUS, GITSRV /STOP) }
  StaStopping := False;
  StaOpen;
  Dummy := Ord(StaSync(True));
  RepoScan(WinRepos);
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
  If OptStart Then StartServer;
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
{$ENDIF}


BEGIN
  CoreInit;
  ParseArgs;
  If OptQuit Then Halt(OptExit);
  SrvGitPort := CfgGitPort; SrvHttpPort := CfgHttpPort;
  If OptPort > 0 Then SrvGitPort := OptPort;
  If OptHttpPort > 0 Then SrvHttpPort := OptHttpPort;
  SrvStop := False;
  {$IFDEF OS2PC}
  { lance par CONFIG.SYS avant le bureau : attendre Presentation Manager }
  If OptStart Then WaitDesktop;
  RunWindow;
  Dummy := 0;
  {$ELSE}
  StaOpen;
  ServerLoop;
  StaDone;
  If SrvMsg <> '' Then WriteLn('GITSRV : ', SrvMsg);
  {$ENDIF}
END.
