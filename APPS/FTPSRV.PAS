{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: FTPSRV - Serveur FTP d'OS2-Zero (RFC 959, 2389, 2428,
                3659, 2640) : comptes avec dossier racine, lecture seule
                ou lecture et ecriture, acces anonyme facultatif, modes
                passif (PASV, EPSV) et actif (PORT, EPRT), plusieurs
                clients en meme temps, fenetre de Presentation Manager.
}

Program FtpSrv;

{$R-,S-,I-}

{ Compilation : OS2PC FTPSRV.PAS FTPSRV.EXE

  Serveur FTP d'OS2-Zero (groupe Outils reseau du bureau). Tout le code
  est ici : le protocole FTP, les comptes (PBKDF2-HMAC-SHA-256), le
  confinement des chemins et la fenetre de PM.

    FTPSRV                fenetre du serveur (menus deroulants d'OS/2) ;
    FTPSRV /START         la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS/2 ; le programme attend alors le bureau) ;
    FTPSRV /PORT:n        port d'ecoute (21 par defaut), pour cette fois ;
    FTPSRV /MIN           fenetre reduite (avec /START) ;
    FTPSRV /ADDUSER:nom /PASSWORD:motdepasse [/ROOT:dossier] [/READONLY]
                          cree ou change un compte puis quitte ;
    FTPSRV /DELUSER:nom   supprime un compte puis quitte ;
    FTPSRV /ANONYMOUS:ON|OFF [/ROOT:dossier]
                          acces anonyme (lecture seule) puis quitte ;
    FTPSRV /PASV:debut-fin
                          plage des ports passifs (enregistree) ;
    FTPSRV /SELFTEST      verifie SHA-256, PBKDF2 et le confinement des
                          chemins (resultat sur la sortie) ;
    FTPSRV /?             aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est un fil d'execution du programme et s'arrete avec lui. Pour qu'il
  soit la au demarrage, la ligne RUN=C:\FTPSRV.EXE /START /MIN doit etre
  dans CONFIG.SYS (Options -> Demarrer avec OS/2 l'ajoute ou la retire).

  Protocole (RFC 959 et suivantes) :
    - connexion : USER, PASS, ACCT, REIN, QUIT ;
    - dossiers : PWD, CWD, CDUP (et XPWD, XCWD, XCUP), MKD, RMD (XMKD,
      XRMD) ;
    - listes : LIST (format de ls -l d'Unix), NLST, MLSD et MLST (RFC
      3659 : type, size, modify, perm), STAT [chemin] ;
    - fichiers : RETR, STOR, APPE, STOU, DELE, RNFR + RNTO, SIZE, MDTM,
      REST (reprise d'un telechargement ou d'un envoi), ABOR ;
    - connexion de donnees : PASV et EPSV (RFC 2428, EPSV ALL) dans une
      plage de ports reglable, PORT et EPRT (mode actif) ;
    - divers : SYST, FEAT (RFC 2389), OPTS UTF8 et OPTS MLST, TYPE (A,
      I, L 8), MODE S, STRU F, NOOP, ALLO, HELP, SITE (refuse), AUTH
      (refuse : voir Limites).
  Noms de fichiers en UTF-8 (RFC 2640, OPTS UTF8 ON par defaut) : les
  noms d'OS/2 (page de code 850) sont convertis dans les deux sens.

  Plusieurs clients en meme temps (12 au plus, reglable) : un seul fil
  d'execution (DosCreateThread, preempte : KrnTaskCtl 37) fait tourner
  tous les clients avec des sockets non bloquants et bsdselect de
  TCPIP32 ; chaque client a son tampon de transfert (16 Ko, en memoire
  statique : le fil du serveur n'appelle jamais GetMem) et ses listes
  sont produites au fur et a mesure (DosFindFirst/DosFindNext), sans
  limite de taille. Un verrou (DosCreateMutexSem) protege les comptes
  et le journal, partages avec le fil de la fenetre.

  Securite :
    - chaque compte a son dossier racine ; le client ne voit qu'un
      arbre virtuel (/a/b) : ".." au-dessus de la racine, lecteurs
      (C:), "\", noms speciaux d'OS/2 (CON, NUL, COM1, LPT1, CLOCK$,
      KBD$, SCREEN$...), caracteres interdits (< > | " * ? et codes de
      commande), noms finis par un point ou un espace et "..." sont
      refuses avant tout acces au disque ;
    - droit par compte : lecture seule ou lecture et ecriture (STOR,
      APPE, STOU, DELE, MKD, RMD, RNFR/RNTO) ;
    - acces anonyme (anonymous, ftp) desactive par defaut ; active, il
      est toujours en lecture seule, dans son propre dossier ;
    - mots de passe jamais enregistres ni journalises : FTPSRV.USR
      garde un PBKDF2-HMAC-SHA-256 sale (20000 tours) compare en temps
      constant ; un nom inconnu coute le meme calcul ; une seconde
      d'attente apres un echec, 3 essais par connexion, verrouillage
      d'une adresse apres 5 echecs (5 minutes), 60 s pour s'identifier,
      deconnexion apres 15 minutes d'inactivite (reglables) ;
    - mode actif : la connexion de donnees va toujours a l'adresse du
      client de la connexion de commande, jamais vers un port inferieur
      a 1024 (pas d'attaque par rebond, RFC 2577) ; mode passif : une
      connexion de donnees venue d'une autre adresse est refusee ;
    - lignes de commande de 1 Ko au plus, sequences Telnet (IAC)
      retirees, textes venus du reseau nettoyes avant le journal.

  Limites : FTP n'est pas chiffre (le mot de passe passe en clair sur le
  reseau, comme pour tout serveur FTP sans TLS). AUTH TLS (FTPS, RFC
  4217) est refuse : TLS32.DLL d'OS2-Zero n'a que le cote client et une
  seule connexion a la fois, alors qu'un serveur FTPS chiffre en meme
  temps la commande et les donnees de plusieurs clients. Pour un acces
  chiffre aux fichiers, utiliser ZeroSMB (SMB3 chiffre) ou un tunnel
  chiffre (VPN) ; le Serveur SSH (SSHSRV) refuse sftp.
  Pas d'IPv6 (EPSV 2 et EPRT |2| sont refuses), fichiers de 2 Go au plus
  (positions de 32 bits), TYPE A transmet le fichier tel quel (les
  fichiers d'OS/2 ont deja des fins de ligne CR LF).

  Fichiers : C:\FTPSRV\FTPSRV.CFG (reglages), FTPSRV.USR (comptes),
  FTPSRV.LOG (journal), PUBLIC (dossier anonyme par defaut), FICHIERS
  (racine par defaut des comptes) ; D:\FTPSRV si C: n'est pas accessible
  en ecriture (CD-ROM d'OS2-Zero).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre) : fpc -Mtp -O1 -oftpsrv APPS/FTPSRV.PAS ;
  ./ftpsrv /PORT:2121 (reglages dans ./ftpdata ou $FTPSRV_DIR). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 21;
  MaxUsers = 32;
  MaxCli = 12;
  MaxIpTrack = 32;
  XBufSz = 16384;
  MaxHist = 32;
  Crlf = #13#10;
  PwIter = 20000;           { tours de PBKDF2 des nouveaux mots de passe }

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
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS';
Function KSesCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function Sock_Init : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockBind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function SockListen(S, B : LongInt) : LongInt; External 'TCPIP32' Name 'listen';
Function SockAccept(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'accept';
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockIoctl(S, C, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'ioctl';
Function SockSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function SockHostId : LongInt; External 'TCPIP32' Name 'gethostid';

{ chaines ASCIIZ : chaque appel a son tampon (sur la pile de l'appelant)
  car le fil du serveur et celui de la fenetre travaillent en meme temps }
Procedure ZTo(S : String; Var B : TZ);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
End;

Function PeekB(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekB := P^[0];
End;
{$ENDIF}

{$IFNDEF OS2PC}
Function Slash(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  Slash := S;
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
  ZTo(Name, B);
  If DosScanEnv(LongInt(@B), LongInt(@P)) = 0 Then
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

{ --- verrou entre le fil du serveur et celui de la fenetre --- }

Var
  SemH : LongInt;

Procedure Lock;
Begin
  {$IFDEF OS2PC}
  If SemH <> 0 Then Dummy := DosRequestMutexSem(SemH, -1);
  {$ENDIF}
End;

Procedure Unlock;
Begin
  {$IFDEF OS2PC}
  If SemH <> 0 Then Dummy := DosReleaseMutexSem(SemH);
  {$ENDIF}
End;

{ --- dates --- }

Procedure UnixSplit(T : LongInt; Var Y, Mo, D, H, Mi, S : LongInt);
Var Days, Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  If T < 0 Then T := 0;
  Days := T Div 86400;
  T := T Mod 86400;
  H := T Div 3600; Mi := (T Div 60) Mod 60; S := T Mod 60;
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

{ date et heure de DOS/OS/2 (FDATE, FTIME) -> secondes Unix }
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

Function NowUnix : LongInt;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S);
  NowUnix := UnixTime(Y, Mo, D, H, Mi, S);
End;

{ --- fichiers (chemins d'OS/2 : X:\dossier\nom ; sous Linux les \
  deviennent des /) --- }

Function POpenRead(Name : String; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt; B : TZ;
Begin
  H := 0; A := 0;
  ZTo(Name, B);
  POpenRead := DosOpen(LongInt(@B), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;
{$ELSE}
Begin
  H := fpOpen(Slash(Name), O_RDONLY);
  POpenRead := H >= 0;
End;
{$ENDIF}

{ Mode : 0 cree ou remplace ; 1 ajoute a la fin (cree s'il manque) ;
  2 ouvre sans tronquer (cree s'il manque ; reprise par REST) }
Function POpenWrite(Name : String; Mode : LongInt; Var H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A, P : LongInt; B : TZ;
Begin
  H := 0; A := 0;
  ZTo(Name, B);
  If Mode = 0 Then POpenWrite := DosOpen(LongInt(@B), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0
  Else
  Begin
    If DosOpen(LongInt(@B), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then
    Begin
      POpenWrite := False;
      Exit;
    End;
    P := 0;
    If Mode = 1 Then Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
    POpenWrite := True;
  End;
End;
{$ELSE}
Begin
  If Mode = 0 Then H := fpOpen(Slash(Name), O_WRONLY Or O_CREAT Or O_TRUNC, 420)
  Else If Mode = 1 Then H := fpOpen(Slash(Name), O_WRONLY Or O_CREAT Or O_APPEND, 420)
  Else H := fpOpen(Slash(Name), O_WRONLY Or O_CREAT, 420);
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

{ position absolue ; rend Faux si impossible }
Function PSeek(H, Pos : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  PSeek := DosSetFilePtr(H, Pos, 0, LongInt(@A)) = 0;
End;
{$ELSE}
Begin
  PSeek := fpLSeek(H, Pos, Seek_Set) = Pos;
End;
{$ENDIF}

{ renseignements sur un fichier ou un dossier : taille, date (Unix),
  dossier ; Faux s'il n'existe pas }
Function PInfo(Name : String; Var Size, MTime : LongInt; Var IsDir : Boolean) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; Z : TZ;
Begin
  PInfo := False;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  ZTo(Name, Z);
  If DosQueryPathInfo(LongInt(@Z), 1, LongInt(@B), 24) <> 0 Then Exit;
  Size := B[12] Or (B[13] Shl 8) Or (B[14] Shl 16) Or (B[15] Shl 24);
  MTime := DosToUnix(B[8] Or (B[9] Shl 8), B[10] Or (B[11] Shl 8));
  IsDir := (B[20] And $10) <> 0;
  If IsDir Then Size := 0;
  PInfo := True;
End;
{$ELSE}
Var St : Stat;
Begin
  PInfo := False;
  If fpStat(Slash(Name), St) <> 0 Then Exit;
  IsDir := fpS_ISDIR(St.st_mode);
  If IsDir Then Size := 0 Else Size := St.st_size;
  MTime := St.st_mtime;
  PInfo := True;
End;
{$ENDIF}

Function PIsDir(Name : String) : Boolean;
Var Sz, Mt : LongInt; D : Boolean;
Begin
  PIsDir := PInfo(Name, Sz, Mt, D) And D;
End;

Function PMkDir(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : TZ;
Begin
  ZTo(Name, B);
  PMkDir := DosCreateDir(LongInt(@B), 0) = 0;
End;
{$ELSE}
Begin
  PMkDir := fpMkDir(Slash(Name), 493) = 0;
End;
{$ENDIF}

Function PRmDir(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : TZ;
Begin
  ZTo(Name, B);
  PRmDir := DosDeleteDir(LongInt(@B)) = 0;
End;
{$ELSE}
Begin
  PRmDir := fpRmDir(Slash(Name)) = 0;
End;
{$ENDIF}

Function PDelete(Name : String) : Boolean;
{$IFDEF OS2PC}
Var B : TZ;
Begin
  ZTo(Name, B);
  PDelete := DosDelete(LongInt(@B)) = 0;
End;
{$ELSE}
Begin
  PDelete := fpUnlink(Slash(Name)) = 0;
End;
{$ENDIF}

Function PRename(Old, Nw : String) : Boolean;
{$IFDEF OS2PC}
Var B1, B2 : TZ;
Begin
  ZTo(Old, B1); ZTo(Nw, B2);
  PRename := DosMove(LongInt(@B1), LongInt(@B2)) = 0;
End;
{$ELSE}
Begin
  PRename := fpRename(Slash(Old), Slash(Nw)) = 0;
End;
{$ENDIF}

{ parcours d'un dossier (une recherche par client) }
Type
  TFind = Record
    {$IFDEF OS2PC}
    H : LongInt;
    B : Array[0..319] Of Byte;
    First : Boolean;
    {$ELSE}
    D : PDir;
    Path : String;
    {$ENDIF}
    Open : Boolean;
  End;

Function PFindOpen(Var F : TFind; Dir : String) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt; Z : TZ;
Begin
  F.Open := False;
  F.H := -1; N := 1;
  If (Dir <> '') And (Dir[Length(Dir)] <> '\') Then Dir := Dir + '\';
  ZTo(Dir + '*', Z);
  If DosFindFirst(LongInt(@Z), LongInt(@F.H), $37, LongInt(@F.B), 320, LongInt(@N), 1) <> 0 Then
  Begin
    { dossier vide : pas d'erreur }
    PFindOpen := PIsDir(Dir);
    Exit;
  End;
  F.Open := N > 0;
  F.First := True;
  PFindOpen := True;
End;
{$ELSE}
Begin
  F.Open := False;
  F.Path := Slash(Dir);
  F.D := fpOpenDir(F.Path);
  F.Open := F.D <> Nil;
  PFindOpen := F.Open;
End;
{$ENDIF}

{ entree suivante (. et .. sautes) ; Faux a la fin }
Function PFindNext(Var F : TFind; Var Nm : String; Var Size, MTime : LongInt; Var IsDir : Boolean) : Boolean;
{$IFDEF OS2PC}
Var N, K : LongInt;
Begin
  PFindNext := False;
  While F.Open Do
  Begin
    If Not F.First Then
    Begin
      N := 1;
      If (DosFindNext(F.H, LongInt(@F.B), 320, LongInt(@N)) <> 0) Or (N = 0) Then
      Begin
        Dummy := DosFindClose(F.H);
        F.Open := False;
        Exit;
      End;
    End;
    F.First := False;
    Nm := '';
    For K := 0 To F.B[28] - 1 Do Nm := Nm + Chr(F.B[29 + K]);
    If (Nm <> '.') And (Nm <> '..') And (Nm <> '') Then
    Begin
      Size := F.B[16] Or (F.B[17] Shl 8) Or (F.B[18] Shl 16) Or (F.B[19] Shl 24);
      MTime := DosToUnix(F.B[12] Or (F.B[13] Shl 8), F.B[14] Or (F.B[15] Shl 8));
      IsDir := (F.B[24] And $10) <> 0;
      If IsDir Then Size := 0;
      PFindNext := True;
      Exit;
    End;
  End;
End;
{$ELSE}
Var E : PDirent; St : Stat;
Begin
  PFindNext := False;
  While F.Open Do
  Begin
    E := fpReadDir(F.D^);
    If E = Nil Then
    Begin
      fpCloseDir(F.D^);
      F.Open := False;
      Exit;
    End;
    Nm := StrPas(@E^.d_name[0]);
    If (Nm <> '.') And (Nm <> '..') And (fpStat(F.Path + '/' + Nm, St) = 0) Then
    Begin
      IsDir := fpS_ISDIR(St.st_mode);
      If IsDir Then Size := 0 Else Size := St.st_size;
      MTime := St.st_mtime;
      PFindNext := True;
      Exit;
    End;
  End;
End;
{$ENDIF}

Procedure PFindClose(Var F : TFind);
Begin
  If Not F.Open Then Exit;
  {$IFDEF OS2PC}
  Dummy := DosFindClose(F.H);
  {$ELSE}
  fpCloseDir(F.D^);
  {$ENDIF}
  F.Open := False;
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
Function PListen(Port, Backlog : LongInt) : LongInt;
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
  If (SockBind(S, LongInt(@A), 16) <> 0) Or (SockListen(S, Backlog) <> 0) Then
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
  If (fpBind(S, @A, SizeOf(A)) <> 0) Or (fpListen(S, Backlog) <> 0) Then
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

{ connexion sortante (mode actif) : bloquante (6 s au plus dans TCPIP32),
  puis non bloquante ; -1 : echec }
Function PConnect(Ip, Port : LongInt) : LongInt;
Var S, One : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K : LongInt;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  PConnect := -1;
  {$IFDEF OS2PC}
  S := SockSocket(2, 1, 0);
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

{ adresse locale d'une connexion (reponse a PASV) }
Function PLocalIp(S : LongInt) : LongInt;
{$IFDEF OS2PC}
Begin
  PLocalIp := MyIpAddr;
  Dummy := S;
End;
{$ELSE}
Var A : TInetSockAddr; Len : TSockLen;
Begin
  Len := SizeOf(A);
  If fpGetSockName(S, @A, @Len) = 0 Then PLocalIp := LongInt(ntohl(A.sin_addr.s_addr))
  Else PLocalIp := MyIpAddr;
End;
{$ENDIF}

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

{ attente commune : ensembles de sockets (masques de 32 x 32 bits) a
  lire et a ecrire, delai en ms ; rend le nombre de sockets prets }
Type
  TSockSet = Array[0..31] Of LongInt;

Procedure SetAdd(Var M : TSockSet; S : LongInt; Var Hi : LongInt);
Begin
  If (S < 0) Or (S >= 1024) Then Exit;
  M[S Shr 5] := M[S Shr 5] Or (1 Shl (S And 31));
  If S + 1 > Hi Then Hi := S + 1;
End;

Function PSelect(Var R, W : TSockSet; Hi, Ms : LongInt) : LongInt;
{$IFDEF OS2PC}
Var Tv : Array[0..1] Of LongInt;
Begin
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  If Hi > 128 Then Hi := 128;
  PSelect := SockSelect(Hi, LongInt(@R), LongInt(@W), 0, LongInt(@Tv));
End;
{$ELSE}
Var Tv : TTimeVal;
Begin
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  PSelect := fpSelect(Hi, @R, @W, Nil, @Tv);
End;
{$ENDIF}

{ attendre qu'une socket soit inscriptible ; Ms : delai }
Function PWaitWr(S, Ms : LongInt) : Boolean;
Var R, W : TSockSet; Hi : LongInt;
Begin
  FillChar(R, SizeOf(R), 0); FillChar(W, SizeOf(W), 0);
  Hi := 0;
  SetAdd(W, S, Hi);
  PWaitWr := PSelect(R, W, Hi, Ms) > 0;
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

{ adresse a.b.c.d -> entier (premier octet en haut) ; Faux si invalide }
Function ParseIp(S : String; Var Ip : LongInt) : Boolean;
Var K, N, V, D : LongInt;
Begin
  ParseIp := False;
  Ip := 0; N := 0; V := -1; D := 0;
  S := S + '.';
  For K := 1 To Length(S) Do
    If S[K] = '.' Then
    Begin
      If (V < 0) Or (V > 255) Then Exit;
      Ip := (Ip Shl 8) Or V;
      Inc(N); V := -1; D := 0;
    End
    Else If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If V < 0 Then V := 0;
      V := V * 10 + Ord(S[K]) - 48;
      Inc(D);
      If D > 3 Then Exit;
    End
    Else Exit;
  ParseIp := N = 4;
End;

Function HexB(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  HexB := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

{ comparaison en temps constant }
Function SameBytes(A, B : PBytes; N : LongInt) : Boolean;
Var K, D : LongInt;
Begin
  D := 0;
  For K := 0 To N - 1 Do D := D Or (A^[K] Xor B^[K]);
  SameBytes := D = 0;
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

{ AAAAMMJJHHMMSS (MDTM, MLSD) }
Function StampStr(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S);
  StampStr := IStr(Y) + Pad2(Mo) + Pad2(D) + Pad2(H) + Pad2(Mi) + Pad2(S);
End;

{ date de ls -l : "Jan 05 14:32" (moins de six mois) ou "Jan 05  2025" }
Function LsDate(T, Now_ : LongInt) : String;
Const Mn : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
  'Nov', 'Dec');
Var Y, Mo, D, H, Mi, S : LongInt; R : String;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S);
  R := Mn[Mo] + ' ' + Pad2(D) + ' ';
  If (Now_ - T < 15552000) And (T - Now_ < 86400) Then R := R + Pad2(H) + ':' + Pad2(Mi)
  Else R := R + ' ' + IStr(Y);
  LsDate := R;
End;

{ texte venu du reseau, rendu inoffensif pour le journal et la fenetre }
Function Clean(S : String) : String;
Var K : LongInt;
Begin
  If Length(S) > 80 Then S := Copy(S, 1, 80);
  For K := 1 To Length(S) Do
    If Ord(S[K]) < 32 Then S[K] := '?';
  Clean := S;
End;

{ --- tampon d'octets qui grandit (fil de la fenetre seulement : le fil
  du serveur n'alloue jamais de memoire) --- }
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
  If Not POpenWrite(Name, 0, H) Then Exit;
  WriteFileBuf := PWrite(H, P, N) = N;
  PClose(H);
End;

{ --- noms : page de code 850 (OS/2) <-> UTF-8 (RFC 2640) ; sous Linux
  les noms sont deja en UTF-8 : rien a convertir --- }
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

Function ToUtf8(S : String) : String;
Var R : String; K, U : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If Ord(S[K]) < 128 Then R := R + S[K]
    Else
    Begin
      U := Cp850U[Ord(S[K])];
      If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  ToUtf8 := R;
End;

{ UTF-8 -> 850 ; un texte qui n'est pas de l'UTF-8 valide est garde tel
  quel ; un caractere sans equivalent devient ? (refuse ensuite) }
Function FromUtf8(S : String) : String;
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
  If Ok Then FromUtf8 := R Else FromUtf8 := S;
End;

{ ==================================================================== }
{ SHA-256, HMAC, PBKDF2 (repris du Serveur SSH d'OS2-Zero) et nombres   }
{ aleatoires                                                            }
{ ==================================================================== }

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

Procedure ShaFinal(Var C0 : TSha; Var Out_ : TB32);
Var C : TSha; L, I, V : LongInt; Pd : Array[0..71] Of Byte;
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
Var C : TSha;
Begin
  ShaInit(C);
  ShaUpd(C, P, N);
  ShaFinal(C, Out_);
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

{ aleatoire : SHA-256 d'un reservoir brasse avec le compteur de cycles,
  l'heure et les evenements du reseau }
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
{ Reglages, comptes, journal                                            }
{ ==================================================================== }

Var
  DataDir : String[79];
  CfgPort, CfgPasvLo, CfgPasvHi, CfgMaxCli, CfgIdleMin, CfgMaxFail, CfgLockMin, CfgTries : LongInt;
  CfgPasvAddr : String[40];      { adresse annoncee par PASV (vide : celle de la carte) }
  CfgAnon, CfgLog : Boolean;
  CfgAnonRoot : String[120];
  NUsers : LongInt;
  UName : Array[0..MaxUsers - 1] Of String[32];
  UIter : Array[0..MaxUsers - 1] Of LongInt;
  USalt : Array[0..MaxUsers - 1] Of TBlk;
  UHash : Array[0..MaxUsers - 1] Of TB32;
  URoot : Array[0..MaxUsers - 1] Of String[100];
  UWrite : Array[0..MaxUsers - 1] Of Boolean;
  { journal recent (fenetre) }
  LogRing : Array[0..31] Of String[120];
  LogSeq : LongInt;
  { echecs par adresse }
  FailIp, FailN, FailT : Array[0..MaxIpTrack - 1] Of LongInt;

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('FTPSRV_DIR');
  If T <> '' Then
  Begin
    DataDir := T;
    If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
    Exit;
  End;
  {$IFDEF OS2PC}
  DataDir := 'C:\FTPSRV';
  If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
  If POpenWrite(DataDir + '\FTPSRV.TMP', 0, H) Then
  Begin
    PClose(H);
    Dummy := Ord(PDelete(DataDir + '\FTPSRV.TMP'));
    Exit;
  End;
  DataDir := 'D:\FTPSRV';
  If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
  {$ELSE}
  DataDir := 'ftpdata';
  If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
  H := 0;
  {$ENDIF}
End;

Procedure LogMsg(S : String);
Var H, K : LongInt; L : String;
Begin
  L := NowStr + ' ' + S;
  Lock;
  LogRing[LogSeq And 31] := Copy(L, 1, 120);
  Inc(LogSeq);
  Unlock;
  {$IFNDEF OS2PC}
  WriteLn(L);
  Flush(Output);
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Then Exit;
  { les deux fils ecrivent le journal : le fichier est ouvert sans partage
    en ecriture, un second essai attend que l'autre fil l'ait ferme }
  K := 0;
  While (Not POpenWrite(DataDir + '\FTPSRV.LOG', 1, H)) And (K < 5) Do
  Begin
    PSleep(10);
    Inc(K);
  End;
  If K < 5 Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgPasvLo := 50000; CfgPasvHi := 50099; CfgMaxCli := 8; CfgIdleMin := 15;
  CfgMaxFail := 5; CfgLockMin := 5; CfgTries := 3; CfgPasvAddr := ''; CfgAnon := False; CfgLog := True;
  CfgAnonRoot := DataDir + '\PUBLIC';
End;

Procedure CfgLoad;
Var B : TBuf; K, P : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\FTPSRV.CFG', B, 65536) Then Exit;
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
        Else If Key = 'PASVFROM' Then CfgPasvLo := SVal(V, 50000)
        Else If Key = 'PASVTO' Then CfgPasvHi := SVal(V, 50099)
        Else If Key = 'PASVADDRESS' Then CfgPasvAddr := Copy(V, 1, 40)
        Else If Key = 'MAXCLIENTS' Then CfgMaxCli := SVal(V, 8)
        Else If Key = 'IDLEMINUTES' Then CfgIdleMin := SVal(V, 15)
        Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
        Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 5)
        Else If Key = 'AUTHTRIES' Then CfgTries := SVal(V, 3)
        Else If Key = 'ANONYMOUS' Then CfgAnon := V = '1'
        Else If Key = 'ANONYMOUSROOT' Then CfgAnonRoot := Copy(V, 1, 120)
        Else If Key = 'LOG' Then CfgLog := V <> '0';
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgPasvLo < 1024) Or (CfgPasvLo > 65535) Then CfgPasvLo := 50000;
  If (CfgPasvHi < CfgPasvLo) Or (CfgPasvHi > 65535) Then CfgPasvHi := MinI(65535, CfgPasvLo + 99);
  If (CfgMaxCli < 1) Or (CfgMaxCli > MaxCli) Then CfgMaxCli := 8;
  If (CfgIdleMin < 0) Or (CfgIdleMin > 1440) Then CfgIdleMin := 15;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
  If (CfgTries < 1) Or (CfgTries > 10) Then CfgTries := 3;
  If CfgAnonRoot = '' Then CfgAnonRoot := DataDir + '\PUBLIC';
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur FTP d''OS2-Zero (FTPSRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'PasvFrom=' + IStr(CfgPasvLo) + Crlf);
  BufAdd(B, 'PasvTo=' + IStr(CfgPasvHi) + Crlf);
  BufAdd(B, 'PasvAddress=' + CfgPasvAddr + Crlf);
  BufAdd(B, 'MaxClients=' + IStr(CfgMaxCli) + Crlf);
  BufAdd(B, 'IdleMinutes=' + IStr(CfgIdleMin) + Crlf);
  BufAdd(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufAdd(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufAdd(B, 'AuthTries=' + IStr(CfgTries) + Crlf);
  BufAdd(B, 'Anonymous=' + IStr(Ord(CfgAnon)) + Crlf);
  BufAdd(B, 'AnonymousRoot=' + CfgAnonRoot + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := WriteFileBuf(DataDir + '\FTPSRV.CFG', B.P, B.Len);
  BufFree(B);
End;

{ --- comptes (FTPSRV.USR : nom:tours:sel:PBKDF2:RW|RO:racine, en
  hexadecimal ; la racine est en dernier : elle contient des :) --- }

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

Function UserFind(S : String) : LongInt;
Var K : LongInt;
Begin
  UserFind := -1;
  For K := 0 To NUsers - 1 Do If UpStr(UName[K]) = UpStr(S) Then UserFind := K;
End;

Procedure UsersLoad;
Var B : TBuf; K, P, It : LongInt; L, R, Nm : String;
Begin
  NUsers := 0;
  If Not ReadFileBuf(DataDir + '\FTPSRV.USR', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos(':', L);
      If (P > 1) And (P <= 33) And (L[1] <> ';') And (NUsers < MaxUsers) Then
      Begin
        Nm := Copy(L, 1, P - 1);
        R := Copy(L, P + 1, 255);
        P := Pos(':', R);
        It := SVal(Copy(R, 1, P - 1), 0);
        R := Copy(R, P + 1, 255);
        { sel (32 hex) : hachage (64 hex) : droit : racine }
        If (P > 1) And (It >= 1000) And (It <= 10000000) And (Length(R) > 33 + 64 + 4) And (R[33] = ':') And
           (R[98] = ':') And (R[101] = ':') Then
          If HexTo(R, 1, @USalt[NUsers], 16) And HexTo(R, 34, @UHash[NUsers], 32) And (UserFind(Nm) < 0) Then
          Begin
            UName[NUsers] := Nm;
            UIter[NUsers] := It;
            UWrite[NUsers] := UpStr(Copy(R, 99, 2)) = 'RW';
            URoot[NUsers] := Copy(R, 102, 100);
            Inc(NUsers);
          End;
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
End;

Function UsersSave : Boolean;
Var B : TBuf; K : LongInt; W : String;
Begin
  BufInit(B);
  BufAdd(B, '; comptes du Serveur FTP : nom:tours:sel:PBKDF2-HMAC-SHA-256:RW|RO:racine' + Crlf);
  For K := 0 To NUsers - 1 Do
  Begin
    If UWrite[K] Then W := 'RW' Else W := 'RO';
    BufAdd(B, UName[K] + ':' + IStr(UIter[K]) + ':' + HexOf(@USalt[K], 16) + ':' + HexOf(@UHash[K], 32) + ':' + W +
           ':' + URoot[K] + Crlf);
  End;
  UsersSave := WriteFileBuf(DataDir + '\FTPSRV.USR', B.P, B.Len);
  BufFree(B);
End;

{ nom : 1 a 32 caracteres, lettres non accentuees, chiffres, . _ - ;
  commence par une lettre ou un chiffre ; anonymous et ftp reserves }
Function UserNameOk(S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 32);
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-']) Then Ok := False;
  If Ok Then Ok := S[1] In ['A'..'Z', 'a'..'z', '0'..'9'];
  If (UpStr(S) = 'ANONYMOUS') Or (UpStr(S) = 'FTP') Then Ok := False;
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

{ dossier racine : chemin complet (X:\...), sans \ final (sauf X:\) }
Function RootFix(R : String) : String;
Begin
  R := Trim(R);
  {$IFDEF OS2PC}
  While (Length(R) > 3) And (R[Length(R)] = '\') Do Delete(R, Length(R), 1);
  If (Length(R) = 2) And (R[2] = ':') Then R := R + '\';
  {$ELSE}
  While (Length(R) > 1) And ((R[Length(R)] = '\') Or (R[Length(R)] = '/')) Do Delete(R, Length(R), 1);
  {$ENDIF}
  RootFix := R;
End;

Function RootProblem(R : String) : String;
Begin
  RootProblem := '';
  {$IFDEF OS2PC}
  If (Length(R) < 3) Or (R[2] <> ':') Or (R[3] <> '\') Or Not (UpCase(R[1]) In ['A'..'Z']) Then
  Begin
    RootProblem := 'Le dossier racine doit '#136'tre un chemin complet (exemple : C:\PUBLIC).';
    Exit;
  End;
  {$ENDIF}
  If R = '' Then RootProblem := 'Dossier racine vide.'
  Else If Length(R) > 100 Then RootProblem := 'Dossier racine trop long (100 caract'#138'res au plus).'
  Else If Pos('..', R) > 0 Then RootProblem := 'Le dossier racine ne peut pas contenir "..".'
  Else If Not PIsDir(R) Then RootProblem := 'Le dossier ' + R + ' n''existe pas.';
End;

{ creer ou changer un compte ; Pw vide : garder le mot de passe (compte
  existant) ; rend '' ou la raison du refus }
Function UserSet(Nm, Pw, Root : String; Wr : Boolean) : String;
Var K : LongInt; S : String; Salt : TBlk; H : TB32;
Begin
  UserSet := '';
  Nm := Trim(Nm);
  If Not UserNameOk(Nm) Then
  Begin
    UserSet := 'Nom d''utilisateur invalide : 1 '#133' 32 caract'#138'res, lettres sans accents, chiffres, . _ - ' +
               '(anonymous et ftp sont r'#130'serv'#130's).';
    Exit;
  End;
  K := UserFind(Nm);
  If (Pw <> '') Or (K < 0) Then
  Begin
    S := PasswordProblem(Pw);
    If S <> '' Then
    Begin
      UserSet := S;
      Exit;
    End;
  End;
  Root := RootFix(Root);
  S := RootProblem(Root);
  If S <> '' Then
  Begin
    UserSet := S;
    Exit;
  End;
  If (K < 0) And (NUsers >= MaxUsers) Then
  Begin
    UserSet := 'Trop de comptes (' + IStr(MaxUsers) + ' au plus).';
    Exit;
  End;
  If Pw <> '' Then
  Begin
    RandFill(@Salt, 16);
    Pbkdf2(Pw, @Salt, 16, PwIter, H);
  End;
  Lock;
  If K < 0 Then
  Begin
    K := NUsers;
    Inc(NUsers);
  End;
  UName[K] := Nm;
  If Pw <> '' Then
  Begin
    UIter[K] := PwIter; USalt[K] := Salt; UHash[K] := H;
  End;
  URoot[K] := Root;
  UWrite[K] := Wr;
  Unlock;
  FillChar(H, SizeOf(H), 0);
  If Not UsersSave Then UserSet := 'Impossible d''enregistrer ' + DataDir + '\FTPSRV.USR.'
  Else LogMsg('Compte ' + Nm + ' enregistr'#130' (racine ' + Root + ').');
End;

Function UserDel(Nm : String) : Boolean;
Var K, J : LongInt;
Begin
  UserDel := False;
  Nm := Trim(Nm);
  Lock;
  K := UserFind(Nm);
  If K >= 0 Then
  Begin
    For J := K To NUsers - 2 Do
    Begin
      UName[J] := UName[J + 1]; UIter[J] := UIter[J + 1]; USalt[J] := USalt[J + 1]; UHash[J] := UHash[J + 1];
      URoot[J] := URoot[J + 1]; UWrite[J] := UWrite[J + 1];
    End;
    Dec(NUsers);
  End;
  Unlock;
  If K < 0 Then Exit;
  UserDel := UsersSave;
  LogMsg('Compte ' + Nm + ' supprim'#130'.');
End;

{ verifier un mot de passe ; un nom inconnu coute le meme calcul ; rend
  le rang du compte (-1 : refuse) et sa racine et son droit }
Function UserCheck(Nm, Pw : String; Var Root : String; Var Wr : Boolean) : LongInt;
Var K, It : LongInt; T, Ref : TB32; Salt : TBlk; Known : Boolean;
Begin
  UserCheck := -1;
  Lock;
  K := UserFind(Nm);
  Known := K >= 0;
  If Known Then
  Begin
    Salt := USalt[K]; Ref := UHash[K]; It := UIter[K]; Root := URoot[K]; Wr := UWrite[K];
  End
  Else
  Begin
    For It := 0 To 15 Do Salt[It] := It;
    FillChar(Ref, SizeOf(Ref), $FF);
    It := PwIter;
  End;
  Unlock;
  If Length(Pw) > 64 Then Pw := Copy(Pw, 1, 64);
  Pbkdf2(Pw, @Salt, 16, It, T);
  If Known And SameBytes(@T, @Ref, 32) Then UserCheck := K;
  FillChar(T, SizeOf(T), 0); FillChar(Ref, SizeOf(Ref), 0);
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

Function LockedCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxIpTrack - 1 Do
    If (FailN[K] >= CfgMaxFail) And (PTicks - FailT[K] < CfgLockMin * 60000) Then Inc(N);
  LockedCount := N;
End;

{ ==================================================================== }
{ Chemins : arbre virtuel du client (/a/b) confine a la racine          }
{ ==================================================================== }

{ nom interdit : peripherique d'OS/2 (avec ou sans extension) }
Function DeviceName(N : String) : Boolean;
Var B : String; P : LongInt;
Begin
  B := UpStr(N);
  P := Pos('.', B);
  If P > 0 Then B := Copy(B, 1, P - 1);
  B := Trim(B);
  DeviceName := (B = 'CON') Or (B = 'PRN') Or (B = 'AUX') Or (B = 'NUL') Or (B = 'CLOCK$') Or (B = 'KBD$') Or
    (B = 'SCREEN$') Or (B = 'POINTER$') Or (B = 'MOUSE$') Or
    ((Length(B) = 4) And ((Copy(B, 1, 3) = 'COM') Or (Copy(B, 1, 3) = 'LPT')) And (B[4] In ['0'..'9']));
End;

{ un element de chemin est-il permis ? }
Function NameOk(N : String) : Boolean;
Var K : LongInt; AllDots : Boolean;
Begin
  NameOk := False;
  If (N = '') Or (Length(N) > 128) Then Exit;
  AllDots := True;
  For K := 1 To Length(N) Do
  Begin
    If (Ord(N[K]) < 32) Or (N[K] In [':', '<', '>', '|', '"', '*', '?', '\', '/']) Then Exit;
    If N[K] <> '.' Then AllDots := False;
  End;
  If AllDots Then Exit;
  If (N[Length(N)] = '.') Or (N[Length(N)] = ' ') Then Exit;
  If DeviceName(N) Then Exit;
  NameOk := True;
End;

{ chemin virtuel absolu normalise (/ ou /a/b) d'apres le dossier courant
  et l'argument du client ; Faux : hors de la racine ou nom interdit }
Function VPath(Cwd, Arg : String; Var V : String) : Boolean;
Var K, D : LongInt; P, Seg : String; Parts : Array[0..63] Of String[128];
Begin
  VPath := False;
  V := '';
  For K := 1 To Length(Arg) Do If Arg[K] = '\' Then Arg[K] := '/';
  If (Arg <> '') And (Arg[1] = '/') Then P := Arg
  Else If Length(Cwd) + Length(Arg) + 1 > 255 Then Exit
  Else P := Cwd + '/' + Arg;
  P := P + '/';
  D := 0; Seg := '';
  For K := 1 To Length(P) Do
    If P[K] = '/' Then
    Begin
      If (Seg = '') Or (Seg = '.') Then
      Else If Seg = '..' Then
      Begin
        If D = 0 Then Exit;       { au-dessus de la racine : refuse }
        Dec(D);
      End
      Else
      Begin
        If Not NameOk(Seg) Then Exit;
        If D >= 64 Then Exit;
        Parts[D] := Seg;
        Inc(D);
      End;
      Seg := '';
    End
    Else Seg := Seg + P[K];
  P := '';
  For K := 0 To D - 1 Do
  Begin
    If Length(P) + Length(Parts[K]) + 1 > 200 Then Exit;
    P := P + '/' + Parts[K];
  End;
  If P = '' Then P := '/';
  V := P;
  VPath := True;
End;

{ chemin d'OS/2 d'un chemin virtuel ; Faux s'il est trop long }
Function NPath(Root, V : String; Var N : String) : Boolean;
Var K : LongInt;
Begin
  NPath := False;
  If V = '/' Then
  Begin
    N := Root;
    NPath := True;
    Exit;
  End;
  If Length(Root) + Length(V) > 250 Then Exit;
  For K := 1 To Length(V) Do If V[K] = '/' Then V[K] := '\';
  If (Root <> '') And ((Root[Length(Root)] = '\') Or (Root[Length(Root)] = '/')) Then N := Root + Copy(V, 2, 255)
  Else N := Root + V;
  NPath := True;
End;

{ dernier element d'un chemin virtuel et son dossier }
Procedure VSplit(V : String; Var Dir, Nm : String);
Var K : LongInt;
Begin
  K := Length(V);
  While (K > 0) And (V[K] <> '/') Do Dec(K);
  Nm := Copy(V, K + 1, 255);
  If K <= 1 Then Dir := '/' Else Dir := Copy(V, 1, K - 1);
End;

{ motif * et ? (sans tenir compte des majuscules, comme OS/2) }
Function Match(Pat, S : String) : Boolean;
Var P, K, StarP, StarK : LongInt;
Begin
  Pat := UpStr(Pat); S := UpStr(S);
  P := 1; K := 1; StarP := 0; StarK := 0;
  While K <= Length(S) Do
  Begin
    If (P <= Length(Pat)) And ((Pat[P] = '?') Or (Pat[P] = S[K])) Then
    Begin
      Inc(P); Inc(K);
    End
    Else If (P <= Length(Pat)) And (Pat[P] = '*') Then
    Begin
      StarP := P; StarK := K;
      Inc(P);
    End
    Else If StarP > 0 Then
    Begin
      P := StarP + 1;
      Inc(StarK);
      K := StarK;
    End
    Else
    Begin
      Match := False;
      Exit;
    End;
  End;
  While (P <= Length(Pat)) And (Pat[P] = '*') Do Inc(P);
  Match := P > Length(Pat);
End;

{ ==================================================================== }
{ Moteur FTP : clients, commandes, transferts                           }
{ ==================================================================== }

Const
  { transfert en cours }
  XNone = 0; XList = 1; XRetr = 2; XStor = 3;
  { liste : LIST, NLST, MLSD }
  LmList = 1; LmNlst = 2; LmMlsd = 3;

Type
  TCli = Record
    Used : Boolean;
    Sock, Ip, T0, LastT : LongInt;
    InB : Array[0..1023] Of Byte;
    InN : LongInt;
    Stage : LongInt;            { 0 USER attendu, 1 PASS attendu, 2 identifie }
    User : String[32];
    Anon, CanWrite, Utf8, EpsvAll, Quit : Boolean;
    Root : String[120];         { dossier racine d'OS/2 }
    Cwd : String[200];          { dossier courant virtuel (/a/b) }
    Fails, WaitT : LongInt;     { echecs ; reponse differee jusqu'a WaitT }
    WaitMsg : String[80];
    Rest : LongInt;
    RnFr : String[250];         { RNFR : chemin d'OS/2 (vide : aucun) }
    RnFrV : String[200];
    PasvL, PasvT : LongInt;     { socket d'ecoute passive }
    ActIp, ActPort : LongInt;   { PORT, EPRT }
    Data : LongInt;             { connexion de donnees }
    XKind, XState, XT0, XFile, XBytes, XSize, XPos, XLen : LongInt;
    XEof : Boolean;
    XCmd : String[4];
    XName : String[200];        { chemin virtuel (fenetre, journal) }
    LFind : TFind;
    LMode : LongInt;
    LPat : String[128];
    LSingle : Boolean;          { liste d'un seul fichier }
    LDone : Boolean;
    LInData : Boolean;          { liste du dossier des reglages : FTPSRV.* caches }
    BytesIn, BytesOut, Files : LongInt;
    Activity : String[60];      { derniere commande (fenetre) }
    XBuf : Array[0..XBufSz - 1] Of Byte;
  End;
  PCli = ^TCli;

  THist = Record
    When : String[8];
    Who : String[16];
    Cmd : String[4];
    Name : String[60];
    Bytes, Ms : LongInt;
    Ok : Boolean;
  End;

Var
  Cli : Array[0..MaxCli - 1] Of TCli;
  Hist : Array[0..MaxHist - 1] Of THist;
  HistSeq : LongInt;
  SrvRun, SrvStop, KickAll, NetOk : Boolean;
  SrvPort, SrvListen, SrvT0, PasvNext : LongInt;
  SrvMsg : String;
  { statistiques depuis le demarrage du programme }
  StConn, StLogins, StAnon, StFail, StRefused, StFilesOut, StFilesIn, StBytesOut, StBytesIn, StMaxCli,
  StDirs, StDel, StAbort : LongInt;
  StKbOut, StKbIn : LongInt;      { Ko (au-dela de 2 Go d'octets) }

Function CliCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxCli - 1 Do If Cli[K].Used Then Inc(N);
  CliCount := N;
End;

Procedure CountOut(N : LongInt);
Begin
  StBytesOut := StBytesOut + N;
  While StBytesOut >= 1024 Do
  Begin
    StBytesOut := StBytesOut - 1024;
    Inc(StKbOut);
  End;
End;

Procedure CountIn(N : LongInt);
Begin
  StBytesIn := StBytesIn + N;
  While StBytesIn >= 1024 Do
  Begin
    StBytesIn := StBytesIn - 1024;
    Inc(StKbIn);
  End;
End;

Function Who(C : PCli) : String;
Begin
  If C^.Stage < 2 Then Who := IpStr(C^.Ip)
  Else If C^.Anon Then Who := 'anonyme@' + IpStr(C^.Ip)
  Else Who := C^.User + '@' + IpStr(C^.Ip);
End;

{ --- envoi sur la connexion de commande (reponses courtes) --- }

Procedure CtlSend(C : PCli; S : String);
Var K, R, T : LongInt;
Begin
  If C^.Sock < 0 Then Exit;
  { reponses et noms en page de code 850 : en UTF-8 si demande (RFC 2640) }
  If C^.Utf8 Then S := ToUtf8(S);
  S := S + Crlf;
  K := 1; T := PTicks;
  While K <= Length(S) Do
  Begin
    R := PSend(C^.Sock, @S[K], Length(S) - K + 1);
    If R < 0 Then
    Begin
      C^.Quit := True;
      Exit;
    End;
    K := K + R;
    If K <= Length(S) Then
    Begin
      If PTicks - T > 10000 Then
      Begin
        C^.Quit := True;
        Exit;
      End;
      Dummy := Ord(PWaitWr(C^.Sock, 200));
    End;
  End;
End;

Procedure Reply(C : PCli; Code : LongInt; S : String);
Begin
  CtlSend(C, IStr(Code) + ' ' + S);
End;

{ nom dans une reponse : CtlSend convertit toute la ligne en UTF-8 }
Function OutName(C : PCli; S : String) : String;
Begin
  OutName := S;
End;

Function Quote(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = '"' Then R := R + '""' Else R := R + S[K];
  Quote := R;
End;

{ --- fin des transferts et des connexions --- }

Procedure HistAdd(C : PCli; Ok : Boolean);
Var H : LongInt;
Begin
  H := HistSeq Mod MaxHist;
  Hist[H].When := ClockStr;
  If C^.Anon Then Hist[H].Who := 'anonyme' Else Hist[H].Who := Copy(C^.User, 1, 16);
  Hist[H].Cmd := C^.XCmd;
  Hist[H].Name := Copy(C^.XName, MaxI(1, Length(C^.XName) - 59), 60);
  Hist[H].Bytes := C^.XBytes;
  Hist[H].Ms := PTicks - C^.XT0;
  Hist[H].Ok := Ok;
  Inc(HistSeq);
End;

Procedure DataClose(C : PCli);
Begin
  If C^.Data >= 0 Then PSockClose(C^.Data);
  C^.Data := -1;
  If C^.PasvL >= 0 Then PSockClose(C^.PasvL);
  C^.PasvL := -1;
End;

{ arreter le transfert ; Ok : fini normalement (Msg : 226 ...) }
Procedure XferEnd(C : PCli; Ok : Boolean; Code : LongInt; Msg : String);
Var Ms : LongInt; S : String;
Begin
  If C^.XKind = XNone Then Exit;
  If C^.XKind = XList Then PFindClose(C^.LFind);
  If (C^.XKind = XRetr) Or (C^.XKind = XStor) Then
  Begin
    If C^.XFile >= 0 Then PClose(C^.XFile);
    C^.XFile := -1;
    Ms := PTicks - C^.XT0;
    If Ms < 1 Then Ms := 1;
    If Ok Then S := 'termin'#130 Else S := 'interrompu';
    LogMsg(Who(C) + ' : ' + C^.XCmd + ' ' + Clean(C^.XName) + ' ' + S + ' (' + IStr(C^.XBytes) + ' octets, ' +
           IStr(Ms Div 1000) + ',' + IStr((Ms Mod 1000) Div 100) + ' s).');
    If Ok Then
    Begin
      If C^.XKind = XRetr Then Inc(StFilesOut) Else Inc(StFilesIn);
      Inc(C^.Files);
    End
    Else Inc(StAbort);
    HistAdd(C, Ok);
  End;
  DataClose(C);
  C^.XKind := XNone; C^.XState := 0;
  If Code > 0 Then Reply(C, Code, Msg);
End;

Procedure CliClose(C : PCli; Why : String);
Begin
  If Not C^.Used Then Exit;
  XferEnd(C, False, 0, '');
  DataClose(C);
  If C^.Sock >= 0 Then PSockClose(C^.Sock);
  C^.Sock := -1;
  LogMsg(Who(C) + ' : fin de la connexion (' + Why + ', ' + IStr(C^.BytesOut) + ' octets envoy'#130's, ' +
         IStr(C^.BytesIn) + ' re'#135'us).');
  C^.Used := False;
End;

{ --- connexion de donnees --- }

{ ouvrir un port passif dans la plage reglee ; rend le port (0 : aucun) }
Function PasvOpen(C : PCli) : LongInt;
Var N, P, S, Span : LongInt;
Begin
  PasvOpen := 0;
  DataClose(C);
  C^.ActPort := 0;
  Span := CfgPasvHi - CfgPasvLo + 1;
  If Span < 1 Then Span := 1;
  For N := 0 To Span - 1 Do
  Begin
    P := CfgPasvLo + (PasvNext + N) Mod Span;
    S := PListen(P, 1);
    If S >= 0 Then
    Begin
      PasvNext := (PasvNext + N + 1) Mod Span;
      C^.PasvL := S; C^.PasvT := PTicks;
      PasvOpen := P;
      Exit;
    End;
  End;
End;

{ connexion passive arrivee ? (une autre adresse que le client : refusee) }
Procedure PasvPoll(C : PCli);
Var S, Ip : LongInt;
Begin
  If (C^.PasvL < 0) Or (C^.Data >= 0) Then Exit;
  S := PAccept(C^.PasvL, Ip);
  If S < 0 Then Exit;
  If Ip <> C^.Ip Then
  Begin
    LogMsg(Who(C) + ' : connexion de donn'#130'es de ' + IpStr(Ip) + ' refus'#130'e (autre adresse).');
    PSockClose(S);
    Exit;
  End;
  C^.Data := S;
  PSockClose(C^.PasvL);
  C^.PasvL := -1;
End;

{ debut d'un transfert : la connexion de donnees est-elle la (ou en
  route) ? Faux : reponse 425 deja envoyee }
Function DataReady(C : PCli) : Boolean;
Begin
  DataReady := False;
  If C^.ActPort > 0 Then
  Begin
    DataClose(C);
    C^.Data := PConnect(C^.ActIp, C^.ActPort);
    C^.ActPort := 0;
    If C^.Data < 0 Then
    Begin
      Reply(C, 425, 'Impossible d''ouvrir la connexion de donn'#130'es (mode actif).');
      Exit;
    End;
  End
  Else If (C^.PasvL < 0) And (C^.Data < 0) Then
  Begin
    Reply(C, 425, 'Utilisez d''abord PASV, EPSV, PORT ou EPRT.');
    Exit;
  End;
  PasvPoll(C);
  DataReady := True;
End;

Procedure XferBegin(C : PCli; Kind : LongInt; Cmd, VName : String);
Begin
  C^.XKind := Kind; C^.XCmd := Cmd; C^.XName := VName;
  C^.XT0 := PTicks; C^.XBytes := 0; C^.XEof := False;
  C^.XState := 1;
  C^.Activity := Cmd + ' ' + Clean(VName);
End;

{ fichiers du serveur (comptes, reglages, journal) : jamais lus, ecrits,
  renommes ni listes par un client, meme si sa racine les contient }
Function Reserved(N : String) : Boolean;
Var U, D : String; K : LongInt;
Begin
  U := UpStr(N); D := UpStr(DataDir);
  {$IFNDEF OS2PC}
  U := N; D := DataDir;
  For K := 1 To Length(U) Do If U[K] = '/' Then U[K] := '\';
  For K := 1 To Length(D) Do If D[K] = '/' Then D[K] := '\';
  {$ELSE}
  K := 0;
  {$ENDIF}
  Reserved := (U = D + '\FTPSRV.USR') Or (U = D + '\FTPSRV.CFG') Or (U = D + '\FTPSRV.LOG') Or
              (U = D + '\FTPSRV.TMP');
End;

{ --- listes --- }

Function ListLine(C : PCli; Nm : String; Sz, Mt : LongInt; Dir : Boolean) : String;
Var S, P : String;
Begin
  If C^.LMode = LmNlst Then ListLine := Nm + Crlf
  Else If C^.LMode = LmMlsd Then
  Begin
    If Dir Then
    Begin
      P := 'el';
      If C^.CanWrite Then P := P + 'cdfmp';
      ListLine := 'type=dir;modify=' + StampStr(Mt) + ';perm=' + P + '; ' + Nm + Crlf;
    End
    Else
    Begin
      P := 'r';
      If C^.CanWrite Then P := P + 'adfw';
      ListLine := 'type=file;size=' + IStr(Sz) + ';modify=' + StampStr(Mt) + ';perm=' + P + '; ' + Nm + Crlf;
    End;
  End
  Else
  Begin
    If Dir Then
    Begin
      If C^.CanWrite Then P := 'drwxr-xr-x' Else P := 'dr-xr-xr-x';
    End
    Else If C^.CanWrite Then P := '-rw-r--r--' Else P := '-r--r--r--';
    S := IStr(Sz);
    While Length(S) < 12 Do S := ' ' + S;
    ListLine := P + ' 1 ftp ftp ' + S + ' ' + LsDate(Mt, NowUnix) + ' ' + Nm + Crlf;
  End;
End;

{ remplir le tampon de transfert avec les lignes suivantes de la liste }
Procedure ListFill(C : PCli);
Var Nm, L : String; Sz, Mt : LongInt; Dir : Boolean;
Begin
  C^.XPos := 0; C^.XLen := 0;
  While (Not C^.LDone) And (C^.XLen < XBufSz - 600) Do
  Begin
    If Not PFindNext(C^.LFind, Nm, Sz, Mt, Dir) Then C^.LDone := True
    Else If C^.LInData And Reserved(DataDir + '\' + Nm) Then
    Else If (C^.LPat = '') Or Match(C^.LPat, Nm) Then
    Begin
      L := ListLine(C, Nm, Sz, Mt, Dir);
      If C^.Utf8 Then L := ToUtf8(L);
      Move(L[1], C^.XBuf[C^.XLen], Length(L));
      C^.XLen := C^.XLen + Length(L);
    End;
  End;
  If C^.LDone And (C^.XLen = 0) Then C^.XEof := True;
End;

{ preparer une liste : Arg (options -l -a retirees) peut etre vide, un
  dossier, un fichier ou un motif ; Faux : reponse d'erreur envoyee }
Function ListPrepare(C : PCli; Arg : String; Mode : LongInt; Var VName : String) : Boolean;
Var V, Dir, Nm, N, L : String; Sz, Mt : LongInt; IsD : Boolean;
Begin
  ListPrepare := False;
  Arg := Trim(Arg);
  While (Arg <> '') And (Arg[1] = '-') Do
  Begin
    While (Arg <> '') And (Arg[1] <> ' ') Do Delete(Arg, 1, 1);
    Arg := Trim(Arg);
  End;
  C^.LMode := Mode; C^.LPat := ''; C^.LSingle := False; C^.LDone := False;
  If (Pos('*', Arg) > 0) Or (Pos('?', Arg) > 0) Then
  Begin
    { motif dans le dernier element seulement }
    For Sz := 1 To Length(Arg) Do If Arg[Sz] = '\' Then Arg[Sz] := '/';
    VSplit('/' + Arg, Dir, Nm);
    If (Arg[1] <> '/') Then
    Begin
      If Dir = '/' Then Dir := '' Else Dir := Copy(Dir, 2, 255);
    End;
    If (Pos('*', Dir) > 0) Or (Pos('?', Dir) > 0) Then
    Begin
      Reply(C, 550, 'Motif permis dans le dernier nom seulement.');
      Exit;
    End;
    If Not VPath(C^.Cwd, Dir, V) Then
    Begin
      Reply(C, 550, 'Chemin refus'#130'.');
      Exit;
    End;
    C^.LPat := Copy(Nm, 1, 128);
  End
  Else If Not VPath(C^.Cwd, Arg, V) Then
  Begin
    Reply(C, 550, 'Chemin refus'#130'.');
    Exit;
  End;
  If Not NPath(C^.Root, V, N) Then
  Begin
    Reply(C, 550, 'Chemin trop long.');
    Exit;
  End;
  If Not PInfo(N, Sz, Mt, IsD) Then
  Begin
    Reply(C, 550, 'Fichier ou dossier introuvable.');
    Exit;
  End;
  VName := V;
  If Not IsD Then
  Begin
    If Mode = LmMlsd Then
    Begin
      Reply(C, 501, 'MLSD : ce n''est pas un dossier.');
      Exit;
    End;
    { un seul fichier }
    VSplit(V, Dir, Nm);
    C^.LSingle := True; C^.LDone := True;
    L := ListLine(C, Nm, Sz, Mt, False);
    If C^.Utf8 Then L := ToUtf8(L);
    Move(L[1], C^.XBuf[0], Length(L));
    C^.XPos := 0; C^.XLen := Length(L);
    ListPrepare := True;
    Exit;
  End;
  C^.LInData := Reserved(N + '\FTPSRV.USR');
  If Not PFindOpen(C^.LFind, N) Then
  Begin
    Reply(C, 550, 'Dossier illisible.');
    Exit;
  End;
  C^.XPos := 0; C^.XLen := 0;
  ListPrepare := True;
End;

{ --- avancer un transfert (appele a chaque tour de la boucle) --- }

Procedure XferStep(C : PCli);
Var R, N, Loops : LongInt;
Begin
  If C^.XState = 1 Then
  Begin
    PasvPoll(C);
    If C^.Data >= 0 Then
    Begin
      C^.XState := 2;
      If C^.XKind = XList Then Reply(C, 150, 'Liste en cours d''envoi.')
      Else If C^.XKind = XRetr Then
        Reply(C, 150, 'Envoi de ' + OutName(C, C^.XName) + ' (' + IStr(C^.XSize) + ' octets).')
      Else If C^.XCmd = 'STOU' Then Reply(C, 150, 'FILE: ' + OutName(C, C^.XName))
      Else Reply(C, 150, 'Pr'#136't '#133' recevoir ' + OutName(C, C^.XName) + '.');
      C^.XT0 := PTicks;
    End
    Else If PTicks - C^.XT0 > 30000 Then
    Begin
      XferEnd(C, False, 425, 'La connexion de donn'#130'es n''est pas arriv'#130'e.');
      Exit;
    End
    Else Exit;
  End;
  Loops := 0;
  If C^.XKind = XStor Then
  Begin
    Repeat
      R := PRecv(C^.Data, @C^.XBuf, XBufSz);
      If R > 0 Then
      Begin
        C^.LastT := PTicks;
        If PWrite(C^.XFile, @C^.XBuf, R) <> R Then
        Begin
          XferEnd(C, False, 452, 'Ecriture impossible (disque plein ?).');
          Exit;
        End;
        C^.XBytes := C^.XBytes + R;
        C^.BytesIn := C^.BytesIn + R;
        CountIn(R);
      End
      Else If R = 0 Then
      Begin
        XferEnd(C, True, 226, 'Transfert termin'#130' (' + IStr(C^.XBytes) + ' octets re'#135'us).');
        Exit;
      End
      Else If R = -2 Then
      Begin
        XferEnd(C, False, 426, 'Connexion de donn'#130'es coup'#130'e ; transfert interrompu.');
        Exit;
      End;
      Inc(Loops);
    Until (R <= 0) Or (Loops >= 8);
    Exit;
  End;
  { envoi : liste ou fichier }
  Repeat
    If C^.XPos >= C^.XLen Then
    Begin
      If C^.XKind = XList Then
      Begin
        If C^.LDone Then C^.XEof := True Else ListFill(C);
      End
      Else If Not C^.XEof Then
      Begin
        N := PRead(C^.XFile, @C^.XBuf, XBufSz);
        If N < 0 Then
        Begin
          XferEnd(C, False, 451, 'Lecture du fichier impossible.');
          Exit;
        End;
        If N = 0 Then C^.XEof := True;
        C^.XPos := 0; C^.XLen := N;
      End;
    End;
    If (C^.XPos >= C^.XLen) And C^.XEof Then
    Begin
      If C^.XKind = XList Then XferEnd(C, True, 226, 'Liste envoy'#130'e.')
      Else XferEnd(C, True, 226, 'Transfert termin'#130' (' + IStr(C^.XBytes) + ' octets envoy'#130's).');
      Exit;
    End;
    R := PSend(C^.Data, @C^.XBuf[C^.XPos], C^.XLen - C^.XPos);
    If R < 0 Then
    Begin
      XferEnd(C, False, 426, 'Connexion de donn'#130'es coup'#130'e ; transfert interrompu.');
      Exit;
    End;
    If R > 0 Then
    Begin
      C^.LastT := PTicks;
      C^.XPos := C^.XPos + R;
      If C^.XKind <> XList Then C^.XBytes := C^.XBytes + R;
      C^.BytesOut := C^.BytesOut + R;
      CountOut(R);
    End;
    Inc(Loops);
  Until (R = 0) Or (Loops >= 8);
End;

{ --- commandes --- }

Function NeedWrite(C : PCli) : Boolean;
Begin
  NeedWrite := C^.CanWrite;
  If Not C^.CanWrite Then
  Begin
    LogMsg(Who(C) + ' : ' + C^.Activity + ' refus'#130' (lecture seule).');
    Reply(C, 550, 'Permission refus'#130'e (acc'#138's en lecture seule).');
  End;
End;


{ argument -> chemin virtuel et chemin d'OS/2 ; Faux : 550 envoye }
Function Resolve(C : PCli; Arg : String; Var V, N : String) : Boolean;
Begin
  Resolve := False;
  If Arg = '' Then
  Begin
    Reply(C, 501, 'Nom de fichier attendu.');
    Exit;
  End;
  If Not VPath(C^.Cwd, Arg, V) Then
  Begin
    LogMsg(Who(C) + ' : chemin refus'#130' : ' + Clean(Copy(Arg, 1, 80)));
    Reply(C, 550, 'Chemin refus'#130' (hors de la racine ou nom interdit).');
    Exit;
  End;
  If Not NPath(C^.Root, V, N) Then
  Begin
    Reply(C, 550, 'Chemin trop long.');
    Exit;
  End;
  If Reserved(N) Then
  Begin
    LogMsg(Who(C) + ' : acc'#138's refus'#130' au fichier du serveur ' + N + '.');
    Reply(C, 550, 'Fichier r'#130'serv'#130' au serveur.');
    Exit;
  End;
  Resolve := True;
End;

Procedure DoUser(C : PCli; Arg : String);
Var U : String;
Begin
  XferEnd(C, False, 0, '');
  C^.Stage := 1;
  C^.User := Copy(Clean(Arg), 1, 32);
  U := UpStr(Arg);
  C^.Anon := (U = 'ANONYMOUS') Or (U = 'FTP');
  If C^.Anon And Not CfgAnon Then
  Begin
    C^.Stage := 0;
    Reply(C, 530, 'Acc'#138's anonyme d'#130'sactiv'#130' sur ce serveur.');
    Exit;
  End;
  If C^.Anon Then Reply(C, 331, 'Acc'#138's anonyme (lecture seule) : donnez votre adresse de courriel comme mot de passe.')
  Else Reply(C, 331, 'Mot de passe demand'#130' pour ' + C^.User + '.');
End;

Procedure DoPass(C : PCli; Arg : String);
Var Root : String; Wr : Boolean; K : LongInt;
Begin
  If C^.Stage <> 1 Then
  Begin
    Reply(C, 503, 'Donnez d''abord USER.');
    Exit;
  End;
  If C^.Anon Then
  Begin
    { le mot de passe d'un anonyme (adresse de courriel) n'est pas garde }
    C^.Stage := 2; C^.Root := CfgAnonRoot; C^.CanWrite := False; C^.Cwd := '/';
    If Not PIsDir(C^.Root) Then
    Begin
      C^.Stage := 0;
      LogMsg('Acc'#138's anonyme refus'#130' : dossier ' + C^.Root + ' introuvable.');
      Reply(C, 530, 'Dossier anonyme introuvable sur le serveur.');
      Exit;
    End;
    Inc(StAnon);
    LogMsg(Who(C) + ' : connexion anonyme (lecture seule, ' + C^.Root + ').');
    Reply(C, 230, 'Acc'#138's anonyme accord'#130' (lecture seule).');
    Exit;
  End;
  Root := ''; Wr := False;
  K := UserCheck(C^.User, Arg, Root, Wr);
  FillChar(Arg, SizeOf(Arg), 0);
  RandStir(PTicks);
  If K < 0 Then
  Begin
    Inc(C^.Fails); Inc(StFail);
    IpFail(C^.Ip);
    LogMsg('Echec de l''identification de ' + Clean(C^.User) + ' depuis ' + IpStr(C^.Ip) + ' (essai ' + IStr(C^.Fails) +
           ').');
    C^.Stage := 0;
    { une seconde d'attente avant la reponse ; apres le dernier essai, la
      connexion est coupee }
    C^.WaitT := PTicks + 1000;
    C^.WaitMsg := '530 Nom d''utilisateur ou mot de passe incorrect.';
    If (C^.Fails >= CfgTries) Or IpLocked(C^.Ip) Then C^.Quit := True;
    Exit;
  End;
  C^.Root := Root; C^.CanWrite := Wr; C^.Cwd := '/';
  If Not PIsDir(Root) Then
  Begin
    C^.Stage := 0;
    LogMsg('Compte ' + C^.User + ' : dossier racine ' + Root + ' introuvable.');
    Reply(C, 530, 'Dossier racine du compte introuvable sur le serveur.');
    Exit;
  End;
  IpOk(C^.Ip);
  C^.Stage := 2;
  Inc(StLogins);
  If Wr Then LogMsg(Who(C) + ' : identifi'#130' (lecture et '#130'criture, ' + Root + ').')
  Else LogMsg(Who(C) + ' : identifi'#130' (lecture seule, ' + Root + ').');
  Reply(C, 230, 'Utilisateur ' + C^.User + ' identifi'#130'.');
End;

Procedure DoCwd(C : PCli; Arg : String);
Var V, N : String;
Begin
  If Arg = '' Then Arg := '/';
  If Not Resolve(C, Arg, V, N) Then Exit;
  If Not PIsDir(N) Then
  Begin
    Reply(C, 550, 'Dossier introuvable.');
    Exit;
  End;
  C^.Cwd := V;
  Reply(C, 250, 'Dossier courant : "' + Quote(OutName(C, V)) + '".');
End;

Procedure DoMkd(C : PCli; Arg : String);
Var V, N : String; Sz, Mt : LongInt; D : Boolean;
Begin
  If Not NeedWrite(C) Then Exit;
  If Not Resolve(C, Arg, V, N) Then Exit;
  If PInfo(N, Sz, Mt, D) Then
  Begin
    Reply(C, 550, 'Ce nom existe d'#130'j'#133'.');
    Exit;
  End;
  If Not PMkDir(N) Then
  Begin
    Reply(C, 550, 'Impossible de cr'#130'er le dossier.');
    Exit;
  End;
  Inc(StDirs);
  LogMsg(Who(C) + ' : MKD ' + Clean(V));
  Reply(C, 257, '"' + Quote(OutName(C, V)) + '" cr'#130#130'.');
End;

Procedure DoRmd(C : PCli; Arg : String);
Var V, N : String;
Begin
  If Not NeedWrite(C) Then Exit;
  If Not Resolve(C, Arg, V, N) Then Exit;
  If V = '/' Then
  Begin
    Reply(C, 550, 'La racine ne peut pas '#136'tre supprim'#130'e.');
    Exit;
  End;
  If Not PIsDir(N) Then
  Begin
    Reply(C, 550, 'Dossier introuvable.');
    Exit;
  End;
  If Not PRmDir(N) Then
  Begin
    Reply(C, 550, 'Impossible de supprimer le dossier (pas vide ?).');
    Exit;
  End;
  If Copy(C^.Cwd + '/', 1, Length(V) + 1) = V + '/' Then C^.Cwd := '/';
  Inc(StDel);
  LogMsg(Who(C) + ' : RMD ' + Clean(V));
  Reply(C, 250, 'Dossier supprim'#130'.');
End;

Procedure DoDele(C : PCli; Arg : String);
Var V, N : String; Sz, Mt : LongInt; D : Boolean;
Begin
  If Not NeedWrite(C) Then Exit;
  If Not Resolve(C, Arg, V, N) Then Exit;
  If (Not PInfo(N, Sz, Mt, D)) Or D Then
  Begin
    Reply(C, 550, 'Fichier introuvable.');
    Exit;
  End;
  If Not PDelete(N) Then
  Begin
    Reply(C, 550, 'Impossible de supprimer le fichier (ouvert ?).');
    Exit;
  End;
  Inc(StDel);
  LogMsg(Who(C) + ' : DELE ' + Clean(V));
  Reply(C, 250, 'Fichier supprim'#130'.');
End;

Procedure DoRnfr(C : PCli; Arg : String);
Var V, N : String; Sz, Mt : LongInt; D : Boolean;
Begin
  If Not NeedWrite(C) Then Exit;
  If Not Resolve(C, Arg, V, N) Then Exit;
  If (V = '/') Or Not PInfo(N, Sz, Mt, D) Then
  Begin
    Reply(C, 550, 'Fichier ou dossier introuvable.');
    Exit;
  End;
  C^.RnFr := N; C^.RnFrV := V;
  Reply(C, 350, 'Pr'#136't : donnez le nouveau nom (RNTO).');
End;

Procedure DoRnto(C : PCli; Arg : String);
Var V, N, Old, OldV : String; Sz, Mt : LongInt; D : Boolean;
Begin
  Old := C^.RnFr; OldV := C^.RnFrV;
  C^.RnFr := '';
  If Old = '' Then
  Begin
    Reply(C, 503, 'Donnez d''abord RNFR.');
    Exit;
  End;
  If Not NeedWrite(C) Then Exit;
  If Not Resolve(C, Arg, V, N) Then Exit;
  If (V = '/') Or PInfo(N, Sz, Mt, D) Then
  Begin
    Reply(C, 553, 'Le nouveau nom existe d'#130'j'#133'.');
    Exit;
  End;
  If Not PRename(Old, N) Then
  Begin
    Reply(C, 553, 'Impossible de renommer.');
    Exit;
  End;
  LogMsg(Who(C) + ' : RNFR ' + Clean(OldV) + ' RNTO ' + Clean(V));
  Reply(C, 250, 'Renomm'#130'.');
End;

Procedure DoSize(C : PCli; Arg : String; Mdtm : Boolean);
Var V, N : String; Sz, Mt : LongInt; D : Boolean;
Begin
  If Not Resolve(C, Arg, V, N) Then Exit;
  If (Not PInfo(N, Sz, Mt, D)) Or (D And Not Mdtm) Then
  Begin
    Reply(C, 550, 'Fichier introuvable.');
    Exit;
  End;
  If Mdtm Then Reply(C, 213, StampStr(Mt)) Else Reply(C, 213, IStr(Sz));
End;

Procedure DoMlst(C : PCli; Arg : String);
Var V, N, Dir, Nm, L : String; Sz, Mt : LongInt; D : Boolean;
Begin
  If Arg = '' Then Arg := C^.Cwd;
  If Not Resolve(C, Arg, V, N) Then Exit;
  If Not PInfo(N, Sz, Mt, D) Then
  Begin
    Reply(C, 550, 'Fichier ou dossier introuvable.');
    Exit;
  End;
  C^.LMode := LmMlsd;
  VSplit(V, Dir, Nm);
  L := ListLine(C, '', Sz, Mt, D);
  L := Copy(L, 1, Length(L) - 3);      { sans " " + nom vide + CR LF }
  CtlSend(C, '250-Description de ' + OutName(C, V));
  CtlSend(C, ' ' + L + ' ' + OutName(C, V));
  CtlSend(C, '250 Fin.');
End;

{ STAT chemin : liste sur la connexion de commande }
Procedure DoStatPath(C : PCli; Arg : String);
Var VName, L : String; K, Lines : LongInt;
Begin
  If Not ListPrepare(C, Arg, LmList, VName) Then Exit;
  CtlSend(C, '213-Etat de ' + OutName(C, VName) + ' :');
  Lines := 0;
  Repeat
    If (C^.XLen = 0) And Not C^.LDone Then ListFill(C);
    L := '';
    For K := C^.XPos To C^.XLen - 1 Do
      If C^.XBuf[K] = 13 Then
      Else If C^.XBuf[K] = 10 Then
      Begin
        { la liste est deja en UTF-8 : CtlSend la convertirait deux fois }
        If C^.Utf8 Then L := FromUtf8(L);
        If Lines < 2000 Then CtlSend(C, ' ' + L);
        Inc(Lines);
        L := '';
      End
      Else If Length(L) < 250 Then L := L + Chr(C^.XBuf[K]);
    C^.XPos := 0; C^.XLen := 0;
  Until C^.LDone;
  PFindClose(C^.LFind);
  CtlSend(C, '213 Fin de l'''#130'tat.');
End;

Procedure DoStat(C : PCli);
Var S : String;
Begin
  CtlSend(C, '211-Serveur FTP d''OS2-Zero, '#130'tat de la connexion :');
  CtlSend(C, ' Connect'#130' depuis ' + IpStr(C^.Ip));
  If C^.Stage = 2 Then
  Begin
    If C^.Anon Then S := 'anonyme (lecture seule)' Else If C^.CanWrite Then S := C^.User + ' (lecture et '#130'criture)'
    Else S := C^.User + ' (lecture seule)';
    CtlSend(C, ' Compte : ' + S);
    CtlSend(C, ' Dossier courant : ' + OutName(C, C^.Cwd));
  End
  Else CtlSend(C, ' Pas encore identifi'#130);
  If C^.Utf8 Then S := 'UTF-8' Else S := 'page de code 850';
  If C^.XKind <> XNone Then CtlSend(C, ' Transfert : ' + C^.XCmd + ' ' + OutName(C, C^.XName) + ', ' + IStr(C^.XBytes) +
                                   ' octets');
  CtlSend(C, ' TYPE I ou A, MODE S, STRU F ; noms : ' + S);
  CtlSend(C, '211 Fin de l'''#130'tat.');
End;

Procedure DoFeat(C : PCli);
Begin
  CtlSend(C, '211-Extensions :');
  CtlSend(C, ' EPRT');
  CtlSend(C, ' EPSV');
  CtlSend(C, ' MDTM');
  CtlSend(C, ' MLST type*;size*;modify*;perm*;');
  CtlSend(C, ' PASV');
  CtlSend(C, ' REST STREAM');
  CtlSend(C, ' SIZE');
  CtlSend(C, ' TVFS');
  CtlSend(C, ' UTF8');
  CtlSend(C, '211 Fin.');
End;

Procedure DoHelp(C : PCli);
Begin
  CtlSend(C, '214-Commandes reconnues :');
  CtlSend(C, ' USER PASS ACCT REIN QUIT SYST FEAT OPTS HELP STAT NOOP ALLO');
  CtlSend(C, ' TYPE MODE STRU PWD  CWD  CDUP MKD  RMD  XPWD XCWD XCUP XMKD XRMD');
  CtlSend(C, ' LIST NLST MLSD MLST SIZE MDTM RETR STOR APPE STOU DELE RNFR RNTO');
  CtlSend(C, ' REST ABOR PASV EPSV PORT EPRT');
  CtlSend(C, '214 AUTH TLS (FTPS) n''est pas disponible.');
End;

{ PORT h1,h2,h3,h4,p1,p2 ; EPRT |1|adresse|port| }
Procedure DoPort(C : PCli; Arg : String; Ext : Boolean);
Var V : Array[0..5] Of LongInt; K, N, P, Ip : LongInt; D : Char; Parts : Array[0..3] Of String[64]; T : String;
Begin
  If C^.EpsvAll Then
  Begin
    Reply(C, 503, 'EPSV ALL en vigueur : PORT et EPRT refus'#130's.');
    Exit;
  End;
  Ip := 0; P := 0;
  If Ext Then
  Begin
    Arg := Trim(Arg);
    If Length(Arg) < 7 Then
    Begin
      Reply(C, 501, 'Syntaxe : EPRT |1|adresse|port|');
      Exit;
    End;
    D := Arg[1];
    N := 0; T := '';
    For K := 2 To Length(Arg) Do
      If Arg[K] = D Then
      Begin
        If N < 4 Then Parts[N] := Copy(T, 1, 64);
        Inc(N); T := '';
      End
      Else T := T + Arg[K];
    If N <> 3 Then
    Begin
      Reply(C, 501, 'Syntaxe : EPRT |1|adresse|port|');
      Exit;
    End;
    If Parts[0] <> '1' Then
    Begin
      Reply(C, 522, 'Seul IPv4 est pris en charge, utilisez (1).');
      Exit;
    End;
    If Not ParseIp(Parts[1], Ip) Then
    Begin
      Reply(C, 501, 'Adresse invalide.');
      Exit;
    End;
    P := SVal(Parts[2], -1);
  End
  Else
  Begin
    N := 0; T := '';
    Arg := Trim(Arg) + ',';
    For K := 1 To Length(Arg) Do
      If Arg[K] = ',' Then
      Begin
        If N < 6 Then V[N] := SVal(T, -1);
        Inc(N); T := '';
      End
      Else T := T + Arg[K];
    If N <> 6 Then
    Begin
      Reply(C, 501, 'Syntaxe : PORT h1,h2,h3,h4,p1,p2');
      Exit;
    End;
    For K := 0 To 5 Do
      If (V[K] < 0) Or (V[K] > 255) Then
      Begin
        Reply(C, 501, 'Syntaxe : PORT h1,h2,h3,h4,p1,p2');
        Exit;
      End;
    Ip := (V[0] Shl 24) Or (V[1] Shl 16) Or (V[2] Shl 8) Or V[3];
    P := V[4] * 256 + V[5];
  End;
  { pas d'attaque par rebond (RFC 2577) : jamais un port reserve ; la
    connexion va toujours a l'adresse du client }
  If (P < 1024) Or (P > 65535) Then
  Begin
    Reply(C, 504, 'Port refus'#130' (inf'#130'rieur '#133' 1024).');
    Exit;
  End;
  If Ip <> C^.Ip Then
    LogMsg(Who(C) + ' : ' + Copy('PORTEPRT', 1 + 4 * Ord(Ext), 4) + ' vers ' + IpStr(Ip) +
           ' : connexion envoy'#130'e '#133' l''adresse du client.');
  DataClose(C);
  C^.ActIp := C^.Ip; C^.ActPort := P;
  Reply(C, 200, 'Mode actif : connexion vers le port ' + IStr(P) + '.');
End;

Procedure DoPasv(C : PCli; Ext : Boolean; Arg : String);
Var P, Ip : LongInt; A : String;
Begin
  If Ext Then
  Begin
    A := UpStr(Trim(Arg));
    If A = 'ALL' Then
    Begin
      C^.EpsvAll := True;
      Reply(C, 200, 'EPSV ALL : seul EPSV sera accept'#130'.');
      Exit;
    End;
    If (A <> '') And (A <> '1') Then
    Begin
      Reply(C, 522, 'Seul IPv4 est pris en charge, utilisez (1).');
      Exit;
    End;
  End
  Else If C^.EpsvAll Then
  Begin
    Reply(C, 503, 'EPSV ALL en vigueur : PASV refus'#130'.');
    Exit;
  End;
  P := PasvOpen(C);
  If P = 0 Then
  Begin
    Reply(C, 425, 'Aucun port passif libre (ports ' + IStr(CfgPasvLo) + ' '#133' ' + IStr(CfgPasvHi) + ').');
    Exit;
  End;
  If Ext Then Reply(C, 229, 'Mode passif '#130'tendu (|||' + IStr(P) + '|)')
  Else
  Begin
    If (CfgPasvAddr = '') Or Not ParseIp(CfgPasvAddr, Ip) Then Ip := PLocalIp(C^.Sock);
    Reply(C, 227, 'Mode passif (' + IStr((Ip Shr 24) And 255) + ',' + IStr((Ip Shr 16) And 255) + ',' +
          IStr((Ip Shr 8) And 255) + ',' + IStr(Ip And 255) + ',' + IStr(P Shr 8) + ',' + IStr(P And 255) + ').');
  End;
End;

Procedure DoList(C : PCli; Arg : String; Mode : LongInt; Cmd : String);
Var VName : String;
Begin
  If Not ListPrepare(C, Arg, Mode, VName) Then Exit;
  If Not DataReady(C) Then
  Begin
    PFindClose(C^.LFind);
    Exit;
  End;
  XferBegin(C, XList, Cmd, VName);
  XferStep(C);
End;

Procedure DoRetr(C : PCli; Arg : String);
Var V, N : String; Sz, Mt, H : LongInt; D : Boolean;
Begin
  If Not Resolve(C, Arg, V, N) Then Exit;
  If (Not PInfo(N, Sz, Mt, D)) Or D Then
  Begin
    C^.Rest := 0;
    Reply(C, 550, 'Fichier introuvable.');
    Exit;
  End;
  If C^.Rest > Sz Then
  Begin
    C^.Rest := 0;
    Reply(C, 554, 'Position de reprise au-del'#133' de la fin du fichier.');
    Exit;
  End;
  If Not POpenRead(N, H) Then
  Begin
    C^.Rest := 0;
    Reply(C, 550, 'Fichier illisible (ouvert par un autre programme ?).');
    Exit;
  End;
  If (C^.Rest > 0) And Not PSeek(H, C^.Rest) Then
  Begin
    PClose(H);
    C^.Rest := 0;
    Reply(C, 554, 'Reprise impossible.');
    Exit;
  End;
  If Not DataReady(C) Then
  Begin
    PClose(H);
    C^.Rest := 0;
    Exit;
  End;
  XferBegin(C, XRetr, 'RETR', V);
  C^.XFile := H; C^.XSize := Sz - C^.Rest; C^.XPos := 0; C^.XLen := 0;
  If C^.Rest > 0 Then LogMsg(Who(C) + ' : RETR ' + Clean(V) + ' repris '#133' ' + IStr(C^.Rest) + '.');
  C^.Rest := 0;
  XferStep(C);
End;

{ STOR, APPE, STOU }
Procedure DoStor(C : PCli; Arg, Cmd : String);
Var V, N, Dir, Nm : String; Sz, Mt, H, K, Mode : LongInt; D : Boolean;
Begin
  If Not NeedWrite(C) Then
  Begin
    C^.Rest := 0;
    Exit;
  End;
  If Cmd = 'STOU' Then
  Begin
    { nom unique dans le dossier courant (ou celui donne) }
    K := 0;
    Repeat
      Nm := 'FTP' + IStr(10000 + (PTicks + K * 7919) Mod 90000) + '.TMP';
      If Not VPath(C^.Cwd, Nm, V) Or Not NPath(C^.Root, V, N) Then
      Begin
        Reply(C, 550, 'Chemin refus'#130'.');
        Exit;
      End;
      Inc(K);
    Until (Not PInfo(N, Sz, Mt, D)) Or (K > 50);
  End
  Else If Not Resolve(C, Arg, V, N) Then
  Begin
    C^.Rest := 0;
    Exit;
  End;
  If PInfo(N, Sz, Mt, D) And D Then
  Begin
    C^.Rest := 0;
    Reply(C, 553, 'C''est un dossier.');
    Exit;
  End;
  VSplit(V, Dir, Nm);
  Mode := 0;
  If Cmd = 'APPE' Then Mode := 1
  Else If C^.Rest > 0 Then Mode := 2;
  If Not POpenWrite(N, Mode, H) Then
  Begin
    C^.Rest := 0;
    Reply(C, 553, 'Impossible de cr'#130'er le fichier.');
    Exit;
  End;
  If (Mode = 2) And Not PSeek(H, C^.Rest) Then
  Begin
    PClose(H);
    C^.Rest := 0;
    Reply(C, 554, 'Reprise impossible.');
    Exit;
  End;
  If Not DataReady(C) Then
  Begin
    PClose(H);
    C^.Rest := 0;
    Exit;
  End;
  XferBegin(C, XStor, Cmd, V);
  C^.XFile := H; C^.XSize := 0; C^.XPos := 0; C^.XLen := 0;
  If C^.Rest > 0 Then LogMsg(Who(C) + ' : STOR ' + Clean(V) + ' repris '#133' ' + IStr(C^.Rest) + '.');
  C^.Rest := 0;
  XferStep(C);
End;

Procedure DoAbor(C : PCli);
Begin
  If C^.XKind = XNone Then
  Begin
    DataClose(C);
    Reply(C, 225, 'Aucun transfert en cours.');
    Exit;
  End;
  XferEnd(C, False, 426, 'Transfert interrompu par ABOR.');
  Reply(C, 226, 'ABOR termin'#130'.');
End;

{ une ligne de commande du client }
Procedure Command(C : PCli; Line : String);
Var P : LongInt; Cmd, Arg : String;
Begin
  P := Pos(' ', Line);
  If P > 0 Then
  Begin
    Cmd := UpStr(Copy(Line, 1, P - 1));
    Arg := Copy(Line, P + 1, 255);
  End
  Else
  Begin
    Cmd := UpStr(Line);
    Arg := '';
  End;
  If C^.Utf8 And (Cmd <> 'PASS') Then Arg := FromUtf8(Arg);
  If Cmd = 'PASS' Then C^.Activity := 'PASS ****'
  Else C^.Activity := Clean(Copy(Cmd + ' ' + Arg, 1, 60));
  { RNTO doit suivre RNFR immediatement }
  If (Cmd <> 'RNTO') And (Cmd <> 'RNFR') Then C^.RnFr := '';
  If Cmd = 'USER' Then DoUser(C, Arg)
  Else If Cmd = 'PASS' Then DoPass(C, Arg)
  Else If Cmd = 'QUIT' Then
  Begin
    Reply(C, 221, 'Au revoir.');
    C^.Quit := True;
  End
  Else If Cmd = 'NOOP' Then Reply(C, 200, 'NOOP.')
  Else If Cmd = 'SYST' Then Reply(C, 215, 'UNIX Type: L8')
  Else If Cmd = 'FEAT' Then DoFeat(C)
  Else If Cmd = 'HELP' Then DoHelp(C)
  Else If Cmd = 'OPTS' Then
  Begin
    Arg := UpStr(Trim(Arg));
    If (Arg = 'UTF8 ON') Or (Arg = 'UTF8') Or (Arg = 'UTF-8 ON') Then
    Begin
      C^.Utf8 := True;
      Reply(C, 200, 'Noms en UTF-8.');
    End
    Else If (Arg = 'UTF8 OFF') Or (Arg = 'UTF-8 OFF') Then
    Begin
      C^.Utf8 := False;
      Reply(C, 200, 'Noms en page de code 850.');
    End
    Else If Copy(Arg, 1, 5) = 'MLST ' Then Reply(C, 200, 'MLST OPTS type;size;modify;perm;')
    Else Reply(C, 501, 'Option inconnue.');
  End
  Else If Cmd = 'AUTH' Then
  Begin
    LogMsg(Who(C) + ' : AUTH ' + Clean(Arg) + ' refus'#130' (FTPS non disponible).');
    Reply(C, 504, 'AUTH TLS non disponible : ce serveur FTP n''est pas chiffr'#130'.');
  End
  Else If (Cmd = 'PBSZ') Or (Cmd = 'PROT') Or (Cmd = 'CCC') Then Reply(C, 503, 'Pas de session TLS (AUTH refus'#130').')
  Else If Cmd = 'REIN' Then
  Begin
    XferEnd(C, False, 0, '');
    DataClose(C);
    C^.Stage := 0; C^.Anon := False; C^.User := ''; C^.Cwd := '/'; C^.Rest := 0;
    Reply(C, 220, 'Pr'#136't pour un nouvel utilisateur.');
  End
  Else If (Cmd = 'STAT') And (Trim(Arg) = '') Then DoStat(C)
  Else If C^.Stage < 2 Then
  Begin
    If Cmd = 'ACCT' Then Reply(C, 503, 'Donnez d''abord USER et PASS.')
    Else Reply(C, 530, 'Identifiez-vous d''abord (USER et PASS).');
  End
  { --- apres l'identification --- }
  Else If Cmd = 'ACCT' Then Reply(C, 202, 'ACCT superflu sur ce serveur.')
  Else If Cmd = 'ALLO' Then Reply(C, 202, 'ALLO superflu sur ce serveur.')
  Else If (Cmd = 'PWD') Or (Cmd = 'XPWD') Then
    Reply(C, 257, '"' + Quote(OutName(C, C^.Cwd)) + '" est le dossier courant.')
  Else If (Cmd = 'CWD') Or (Cmd = 'XCWD') Then DoCwd(C, Arg)
  Else If (Cmd = 'CDUP') Or (Cmd = 'XCUP') Then DoCwd(C, '..')
  Else If (Cmd = 'MKD') Or (Cmd = 'XMKD') Then DoMkd(C, Arg)
  Else If (Cmd = 'RMD') Or (Cmd = 'XRMD') Then DoRmd(C, Arg)
  Else If Cmd = 'DELE' Then DoDele(C, Arg)
  Else If Cmd = 'RNFR' Then DoRnfr(C, Arg)
  Else If Cmd = 'RNTO' Then DoRnto(C, Arg)
  Else If Cmd = 'SIZE' Then DoSize(C, Arg, False)
  Else If Cmd = 'MDTM' Then DoSize(C, Arg, True)
  Else If Cmd = 'MLST' Then DoMlst(C, Arg)
  Else If (Cmd = 'STAT') And (C^.XKind <> XNone) Then DoStat(C)
  Else If Cmd = 'STAT' Then DoStatPath(C, Arg)
  Else If Cmd = 'TYPE' Then
  Begin
    Arg := UpStr(Trim(Arg));
    If (Arg = 'I') Or (Arg = 'L 8') Or (Arg = 'L8') Then Reply(C, 200, 'Type binaire (I).')
    Else If (Arg = 'A') Or (Arg = 'A N') Then Reply(C, 200, 'Type ASCII (A) : fichiers envoy'#130's tels quels (CR LF).')
    Else Reply(C, 504, 'Type non pris en charge.');
  End
  Else If Cmd = 'MODE' Then
  Begin
    If UpStr(Trim(Arg)) = 'S' Then Reply(C, 200, 'Mode flux (S).') Else Reply(C, 504, 'Seul MODE S est pris en charge.');
  End
  Else If Cmd = 'STRU' Then
  Begin
    If UpStr(Trim(Arg)) = 'F' Then Reply(C, 200, 'Structure fichier (F).')
    Else Reply(C, 504, 'Seul STRU F est pris en charge.');
  End
  Else If Cmd = 'REST' Then
  Begin
    P := SVal(Arg, -1);
    If P < 0 Then Reply(C, 501, 'Position invalide.')
    Else
    Begin
      C^.Rest := P;
      Reply(C, 350, 'Reprise '#133' la position ' + IStr(P) + '.');
    End;
  End
  Else If Cmd = 'PASV' Then DoPasv(C, False, Arg)
  Else If Cmd = 'EPSV' Then DoPasv(C, True, Arg)
  Else If Cmd = 'PORT' Then DoPort(C, Arg, False)
  Else If Cmd = 'EPRT' Then DoPort(C, Arg, True)
  Else If Cmd = 'LIST' Then DoList(C, Arg, LmList, 'LIST')
  Else If Cmd = 'NLST' Then DoList(C, Arg, LmNlst, 'NLST')
  Else If Cmd = 'MLSD' Then DoList(C, Arg, LmMlsd, 'MLSD')
  Else If Cmd = 'RETR' Then DoRetr(C, Arg)
  Else If (Cmd = 'STOR') Or (Cmd = 'APPE') Or (Cmd = 'STOU') Then DoStor(C, Arg, Cmd)
  Else If Cmd = 'ABOR' Then DoAbor(C)
  Else If Cmd = 'SITE' Then Reply(C, 502, 'SITE n''est pas pris en charge.')
  Else Reply(C, 500, 'Commande inconnue : ' + Clean(Copy(Cmd, 1, 16)) + '.');
End;

{ extraire la ligne suivante du tampon (sequences Telnet retirees) ;
  Faux s'il n'y a pas de ligne complete }
Function NextLine(C : PCli; Var L : String; Peek : Boolean) : Boolean;
Var K, E, J : LongInt;
Begin
  NextLine := False;
  E := -1;
  For K := 0 To C^.InN - 1 Do
    If C^.InB[K] = 10 Then
    Begin
      E := K;
      Break;
    End;
  If E < 0 Then Exit;
  L := ''; K := 0;
  While K < E Do
  Begin
    If C^.InB[K] = 255 Then
    Begin
      { IAC : commande Telnet (IP, Synch...) ; WILL/WONT/DO/DONT ont un
        octet de plus ; IAC IAC = 255 }
      If (K + 1 < E) And (C^.InB[K + 1] = 255) Then
      Begin
        If Length(L) < 255 Then L := L + #255;
        K := K + 2;
      End
      Else If (K + 1 < E) And (C^.InB[K + 1] >= 251) Then K := K + 3
      Else K := K + 2;
    End
    Else
    Begin
      If (C^.InB[K] <> 13) And (C^.InB[K] <> 0) And (Length(L) < 255) Then L := L + Chr(C^.InB[K]);
      Inc(K);
    End;
  End;
  If Not Peek Then
  Begin
    For J := E + 1 To C^.InN - 1 Do C^.InB[J - E - 1] := C^.InB[J];
    C^.InN := C^.InN - E - 1;
  End;
  NextLine := True;
End;

{ commandes permises pendant un transfert (les autres attendent) }
Function DuringXfer(L : String) : Boolean;
Var U : String;
Begin
  U := UpStr(Copy(Trim(L), 1, 4));
  DuringXfer := (U = 'ABOR') Or (U = 'STAT') Or (U = 'QUIT') Or (U = 'NOOP');
End;

Procedure CliPoll(C : PCli);
Var R : LongInt; L : String;
Begin
  { reponse differee (echec du mot de passe) }
  If C^.WaitT <> 0 Then
  Begin
    If PTicks - C^.WaitT < 0 Then Exit;
    C^.WaitT := 0;
    CtlSend(C, C^.WaitMsg);
    If C^.Quit Then
    Begin
      CliClose(C, 'trop d'''#130'checs');
      Exit;
    End;
  End;
  { commandes recues }
  If C^.InN < SizeOf(C^.InB) Then
  Begin
    R := PRecv(C^.Sock, @C^.InB[C^.InN], SizeOf(C^.InB) - C^.InN);
    If R > 0 Then
    Begin
      C^.InN := C^.InN + R;
      C^.LastT := PTicks;
    End
    Else If (R = 0) Or (R = -2) Then
    Begin
      CliClose(C, 'connexion ferm'#130'e par le client');
      Exit;
    End;
  End;
  PasvPoll(C);
  While (C^.WaitT = 0) And (Not C^.Quit) And NextLine(C, L, True) Do
  Begin
    If (C^.XKind <> XNone) And Not DuringXfer(L) Then Break;
    Dummy := Ord(NextLine(C, L, False));
    If Trim(L) <> '' Then Command(C, L);
    If Not C^.Used Then Exit;
  End;
  If (C^.InN >= SizeOf(C^.InB)) And Not NextLine(C, L, True) Then
  Begin
    C^.InN := 0;
    Reply(C, 500, 'Ligne de commande trop longue.');
  End;
  If C^.XKind <> XNone Then XferStep(C);
  If C^.Quit And (C^.WaitT = 0) Then
  Begin
    CliClose(C, 'QUIT');
    Exit;
  End;
  { delais : identification (60 s), inactivite }
  If C^.XKind = XNone Then
  Begin
    If (C^.Stage < 2) And (PTicks - C^.T0 > 60000) And (C^.WaitT = 0) Then
    Begin
      Reply(C, 421, 'D'#130'lai d''identification d'#130'pass'#130'.');
      CliClose(C, 'd'#130'lai d''identification');
    End
    Else If (CfgIdleMin > 0) And (PTicks - C^.LastT > CfgIdleMin * 60000) Then
    Begin
      Reply(C, 421, 'D'#130'connexion apr'#138's ' + IStr(CfgIdleMin) + ' minutes d''inactivit'#130'.');
      CliClose(C, 'inactivit'#130);
    End
    Else If (C^.PasvL >= 0) And (PTicks - C^.PasvT > 120000) Then
    Begin
      PSockClose(C^.PasvL);
      C^.PasvL := -1;
    End;
  End;
End;

Procedure NewClient(S, Ip : LongInt);
Var K : LongInt; C : PCli; L : String;
Begin
  Inc(StConn);
  RandStir(Ip);
  K := 0;
  While (K < MaxCli) And Cli[K].Used Do Inc(K);
  If IpLocked(Ip) Then
  Begin
    Inc(StRefused);
    LogMsg('Refus de ' + IpStr(Ip) + ' : adresse verrouill'#130'e (trop d'''#130'checs).');
    L := '421 Adresse verrouillee (trop d''echecs).' + Crlf;
    Dummy := PSend(S, @L[1], Length(L));
    PSockClose(S);
    Exit;
  End;
  If (K >= MaxCli) Or (CliCount >= CfgMaxCli) Then
  Begin
    Inc(StRefused);
    LogMsg('Refus de ' + IpStr(Ip) + ' : trop de clients (' + IStr(CfgMaxCli) + ' au plus).');
    L := '421 Trop de clients, reessayez plus tard.' + Crlf;
    Dummy := PSend(S, @L[1], Length(L));
    PSockClose(S);
    Exit;
  End;
  C := @Cli[K];
  C^.Sock := S; C^.Ip := Ip; C^.T0 := PTicks; C^.LastT := C^.T0; C^.InN := 0; C^.Stage := 0; C^.User := '';
  C^.Anon := False; C^.CanWrite := False; C^.Utf8 := True; C^.EpsvAll := False; C^.Quit := False;
  C^.Root := ''; C^.Cwd := '/'; C^.Fails := 0; C^.WaitT := 0; C^.Rest := 0; C^.RnFr := '';
  C^.PasvL := -1; C^.ActPort := 0; C^.Data := -1; C^.XKind := XNone; C^.XState := 0; C^.XFile := -1;
  C^.LFind.Open := False; C^.BytesIn := 0; C^.BytesOut := 0; C^.Files := 0; C^.Activity := 'connexion';
  C^.XName := ''; C^.XCmd := '';
  C^.Used := True;
  If CliCount > StMaxCli Then StMaxCli := CliCount;
  LogMsg('Connexion de ' + IpStr(Ip) + '.');
  Reply(C, 220, 'Serveur FTP d''OS2-Zero pr'#136't.');
End;

Procedure ServerLoop;
Var K, S, Ip, Hi : LongInt; R, W : TSockSet; C : PCli;
Begin
  SrvMsg := '';
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvMsg := 'TCP/IP indisponible (pas de carte r'#130'seau ?)';
    LogMsg(SrvMsg + '.');
    SrvRun := False;
    Exit;
  End;
  S := PListen(SrvPort, 8);
  If S < 0 Then
  Begin
    SrvMsg := 'le port ' + IStr(SrvPort) + ' est d'#130'j'#133' utilis'#130;
    LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SrvPort) + '.');
    SrvRun := False;
    Exit;
  End;
  SrvListen := S;
  For K := 0 To MaxCli - 1 Do Cli[K].Used := False;
  SrvRun := True; SrvT0 := PTicks; KickAll := False;
  If CfgAnon Then
    LogMsg('Serveur d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ' (' + IStr(NUsers) + ' compte(s), acc'#138's anonyme' +
           ' en lecture seule, ports passifs ' + IStr(CfgPasvLo) + '-' + IStr(CfgPasvHi) + ').')
  Else
    LogMsg('Serveur d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ' (' + IStr(NUsers) + ' compte(s), sans acc'#138's ' +
           'anonyme, ports passifs ' + IStr(CfgPasvLo) + '-' + IStr(CfgPasvHi) + ').');
  While Not SrvStop Do
  Begin
    { attendre un evenement (200 ms au plus) }
    FillChar(R, SizeOf(R), 0); FillChar(W, SizeOf(W), 0);
    Hi := 0;
    SetAdd(R, SrvListen, Hi);
    For K := 0 To MaxCli - 1 Do
      If Cli[K].Used Then
      Begin
        C := @Cli[K];
        If C^.WaitT = 0 Then SetAdd(R, C^.Sock, Hi);
        If (C^.PasvL >= 0) And (C^.Data < 0) Then SetAdd(R, C^.PasvL, Hi);
        If (C^.XKind = XStor) And (C^.Data >= 0) Then SetAdd(R, C^.Data, Hi);
        If ((C^.XKind = XRetr) Or (C^.XKind = XList)) And (C^.Data >= 0) Then SetAdd(W, C^.Data, Hi);
      End;
    Dummy := PSelect(R, W, Hi, 200);
    { nouvelles connexions }
    Repeat
      S := PAccept(SrvListen, Ip);
      If S >= 0 Then NewClient(S, Ip);
    Until S < 0;
    { clients }
    For K := 0 To MaxCli - 1 Do
      If Cli[K].Used Then
      Begin
        C := @Cli[K];
        If KickAll Then
        Begin
          Reply(C, 421, 'Le serveur ferme la connexion.');
          CliClose(C, 'd'#130'connect'#130' par l''administrateur');
        End
        Else CliPoll(C);
      End;
    KickAll := False;
  End;
  For K := 0 To MaxCli - 1 Do
    If Cli[K].Used Then
    Begin
      C := @Cli[K];
      Reply(C, 421, 'Arr'#136't du serveur.');
      CliClose(C, 'arr'#136't du serveur');
    End;
  PSockClose(SrvListen);
  SrvListen := -1;
  SrvRun := False;
  LogMsg('Serveur arr'#136't'#130'.');
End;

{ ==================================================================== }
{ Auto-test, ligne de commande                                          }
{ ==================================================================== }

Procedure Check(Nm, Got, Want : String; Var Ok, N : LongInt);
Begin
  Inc(N);
  If Got = Want Then
  Begin
    Inc(Ok);
    WriteLn('  OK     ', Nm);
  End
  Else
  Begin
    WriteLn('  ECHEC  ', Nm);
    WriteLn('         obtenu : ', Got);
    WriteLn('         attendu : ', Want);
  End;
End;

Function VP(Cwd, Arg : String) : String;
Var V : String;
Begin
  If VPath(Cwd, Arg, V) Then VP := V Else VP := '(refuse)';
End;

Procedure SelfTest;
Var H : TB32; S : String; Ok, N : LongInt; Salt : Array[0..3] Of Byte;
Begin
  WriteLn('FTPSRV ', AppVer, ' - auto-test');
  Ok := 0; N := 0;
  S := 'abc';
  Sha256(@S[1], 3, H);
  Check('SHA-256("abc")', HexOf(@H, 32), 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD', Ok, N);
  Salt[0] := Ord('s'); Salt[1] := Ord('a'); Salt[2] := Ord('l'); Salt[3] := Ord('t');
  Pbkdf2('password', @Salt, 4, 1, H);
  Check('PBKDF2-HMAC-SHA-256 (1 tour)', HexOf(@H, 32),
        '120FB6CFFCF8B32C43E7225256C4F837A86548C92CCC35480805987CB70BE17B', Ok, N);
  Pbkdf2('password', @Salt, 4, 4096, H);
  Check('PBKDF2-HMAC-SHA-256 (4096 tours)', HexOf(@H, 32),
        'C5E478D59288C841AA530DB6845C4C8D962893A001CE4E11A4963873AA98134A', Ok, N);
  Check('chemin a/b/../c', VP('/', 'a/b/../c'), '/a/c', Ok, N);
  Check('chemin absolu', VP('/x', '/y/z'), '/y/z', Ok, N);
  Check('chemin \ et ..\..', VP('/a/b', '..\..\c'), '/c', Ok, N);
  Check('au-dessus de la racine', VP('/', '../x'), '(refuse)', Ok, N);
  Check('au-dessus (..\..\..)', VP('/a', '..\..\WINDOWS'), '(refuse)', Ok, N);
  Check('lecteur C:', VP('/', 'C:\CONFIG.SYS'), '(refuse)', Ok, N);
  Check('peripherique CON', VP('/', 'con'), '(refuse)', Ok, N);
  Check('peripherique NUL.TXT', VP('/a', 'NUL.TXT'), '(refuse)', Ok, N);
  Check('peripherique COM1', VP('/', 'com1'), '(refuse)', Ok, N);
  Check('peripherique CLOCK$', VP('/', 'CLOCK$'), '(refuse)', Ok, N);
  Check('nom "..."', VP('/', '...'), '(refuse)', Ok, N);
  Check('nom fini par un point', VP('/', 'abc.'), '(refuse)', Ok, N);
  Check('caractere *', VP('/', 'a*b'), '(refuse)', Ok, N);
  Check('nom permis CONSOLE.TXT', VP('/', 'CONSOLE.TXT'), '/CONSOLE.TXT', Ok, N);
  Check('/ et .', VP('/a', '/./'), '/', Ok, N);
  If Match('*.TXT', 'lisezmoi.txt') And Match('A?C*', 'abcdef') And Not Match('*.txt', 'a.doc') Then S := 'oui'
  Else S := 'non';
  Check('motifs * et ?', S, 'oui', Ok, N);
  Check('UTF-8 -> 850 (e accent aigu)', FromUtf8('caf'#$C3#$A9), 'caf'#130, Ok, N);
  S := ToUtf8(#130);
  Check('850 -> UTF-8', HexOf(@S[1], Length(S)), 'C3A9', Ok, N);
  WriteLn('Resultat : ', Ok, '/', N);
End;

Procedure Usage;
Begin
  WriteLn('FTPSRV ', AppVer, ' - Serveur FTP d''OS2-Zero (RFC 959, 2389, 2428, 3659)');
  WriteLn;
  WriteLn('  FTPSRV                 fenetre du serveur');
  WriteLn('  FTPSRV /START          serveur demarre tout de suite (CONFIG.SYS : RUN=)');
  WriteLn('  FTPSRV /PORT:n         port d''ecoute (defaut 21)');
  WriteLn('  FTPSRV /MIN            fenetre reduite (avec /START)');
  WriteLn('  FTPSRV /ADDUSER:nom /PASSWORD:motdepasse [/ROOT:dossier] [/READONLY]');
  WriteLn('                         creer ou changer un compte (lecture et ecriture');
  WriteLn('                         sauf /READONLY ; racine par defaut : FTPSRV\FICHIERS)');
  WriteLn('  FTPSRV /DELUSER:nom    supprimer un compte');
  WriteLn('  FTPSRV /ANONYMOUS:ON|OFF [/ROOT:dossier]   acces anonyme (lecture seule)');
  WriteLn('  FTPSRV /PASV:debut-fin plage des ports passifs (defaut 50000-50099)');
  WriteLn('  FTPSRV /SELFTEST       essais (SHA-256, PBKDF2, chemins)');
  WriteLn('  FTPSRV /?              cette aide');
  WriteLn;
  WriteLn('Le serveur n''existe que tant que FTPSRV tourne. Pour l''avoir au demarrage :');
  WriteLn('Options -> Demarrer avec OS/2 (ligne RUN=C:\FTPSRV.EXE /START /MIN de CONFIG.SYS).');
  WriteLn('FTP n''est pas chiffre (AUTH TLS refuse) : mot de passe de 8 caracteres au');
  WriteLn('moins, lettres et chiffres ; FTPSRV.USR garde un PBKDF2 sale, jamais le mot');
  WriteLn('de passe.');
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
Var K, Act, Lo, Hi, P : LongInt; A, U, Nm, Pw, Root, An : String; Ro, RootSet : Boolean;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0;
  Act := 0; Nm := ''; Pw := ''; Root := ''; Ro := False; RootSet := False; An := '';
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
        WriteLn('FTPSRV : port invalide (', Copy(A, 7, 10), ').');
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
    Else If Copy(U, 1, 11) = '/ANONYMOUS:' Then
    Begin
      Act := 3; An := UpStr(Copy(A, 12, 10));
    End
    Else If Copy(U, 1, 10) = '/PASSWORD:' Then Pw := ArgVal(A, 11, K)
    Else If Copy(U, 1, 6) = '/ROOT:' Then
    Begin
      Root := ArgVal(A, 7, K);
      RootSet := True;
    End
    Else If U = '/READONLY' Then Ro := True
    Else If Copy(U, 1, 6) = '/PASV:' Then
    Begin
      P := Pos('-', A);
      Lo := SVal(Copy(A, 7, P - 7), 0); Hi := SVal(Copy(A, P + 1, 10), 0);
      If (P = 0) Or (Lo < 1024) Or (Hi < Lo) Or (Hi > 65535) Then
      Begin
        WriteLn('FTPSRV : plage invalide (/PASV:50000-50099 ; ports 1024 a 65535).');
        OptQuit := True;
        Exit;
      End;
      CfgPasvLo := Lo; CfgPasvHi := Hi;
      If CfgSave Then WriteLn('FTPSRV : ports passifs ', Lo, ' a ', Hi, '.')
      Else WriteLn('FTPSRV : impossible d''ecrire ', DataDir, '\FTPSRV.CFG.');
      If Act = 0 Then Act := 4;
    End
    Else If U = '/SELFTEST' Then
    Begin
      SelfTest;
      OptQuit := True;
      Exit;
    End
    Else
    Begin
      WriteLn('FTPSRV : parametre inconnu ', A, ' (FTPSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  If Act = 1 Then
  Begin
    If Not RootSet Then
    Begin
      Root := DataDir + '\FICHIERS';
      If Not PIsDir(Root) Then Dummy := Ord(PMkDir(Root));
    End;
    A := UserSet(Nm, Pw, Root, Not Ro);
    FillChar(Pw, SizeOf(Pw), 0);
    If A = '' Then WriteLn('FTPSRV : compte ', Nm, ' enregistre.') Else WriteLn('FTPSRV : ', A);
    OptQuit := True;
  End
  Else If Act = 2 Then
  Begin
    If UserDel(Nm) Then WriteLn('FTPSRV : compte ', Nm, ' supprime.')
    Else WriteLn('FTPSRV : compte ', Nm, ' introuvable.');
    OptQuit := True;
  End
  Else If Act = 3 Then
  Begin
    If RootSet Then CfgAnonRoot := RootFix(Root);
    CfgAnon := (An = 'ON') Or (An = '1') Or (An = 'OUI');
    If CfgAnon And Not PIsDir(CfgAnonRoot) Then Dummy := Ord(PMkDir(CfgAnonRoot));
    If Not CfgSave Then WriteLn('FTPSRV : impossible d''ecrire ', DataDir, '\FTPSRV.CFG.')
    Else If CfgAnon Then WriteLn('FTPSRV : acces anonyme en lecture seule (', CfgAnonRoot, ').')
    Else WriteLn('FTPSRV : acces anonyme desactive.');
    OptQuit := True;
  End
  Else If Act = 4 Then OptQuit := Not OptStart;
End;

Procedure CoreInit;
Begin
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  SrvListen := -1; SemH := 0; SrvRun := False; SrvStop := False; KickAll := False; NetOk := False;
  {$IFDEF OS2PC}
  Dummy := DosCreateMutexSem(0, LongInt(@SemH), 0, 0);
  {$ELSE}
  { programme fini avant d'avoir tout lu : pas de SIGPIPE }
  fpSignal(SIGPIPE, SignalHandler(SIG_IGN));
  {$ENDIF}
  PickDir;
  CfgLoad;
  UsersLoad;
  PasvNext := PTicks Mod MaxI(1, CfgPasvHi - CfgPasvLo + 1);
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
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400; BN_CLICKED = 1;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40; ES_UNREADABLE = $80;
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
  cmQuit = 100; cmLog = 101;
  cmStart = 110; cmStop = 111; cmKick = 112;
  cmUsers = 120; cmAddUser = 121;
  cmView0 = 130;                 { 130 a 133 : Connexions, Transferts, Journal, Statistiques }
  cmSettings = 140; cmAnon = 141; cmAuto = 142;
  cmHelp = 150; cmProto = 151; cmArch = 152; cmAbout = 153;
  idOk = 200; idCancel = 201; idAdd = 202; idEdit = 203; idDel = 204; idList = 205;
  idE0 = 210; idChk0 = 230;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrNavy = $000080; ClrWhite = $FFFFFF; ClrDark = $404040; ClrGreen = $008000;
  ClrRed = $C00000; ClrMaroon = $800000;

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
  ZBuf, ZBuf2 : TZ;
  PaintH : LongInt;
  SrvTid : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  NDlgCtl : LongInt;
  DlgUser : String[32];
  ViewIx : LongInt;               { 0 connexions, 1 transferts, 2 journal, 3 statistiques }
  AutoOn : Boolean;               { ligne RUN= dans CONFIG.SYS }

{ chaines ASCIIZ du fil de la fenetre }
Function Z(S : String) : LongInt;
Begin
  ZTo(S, ZBuf);
  Z := LongInt(@ZBuf);
End;

Function Z2(S : String) : LongInt;
Begin
  ZTo(S, ZBuf2);
  Z2 := LongInt(@ZBuf2);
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

{ texte cadre a gauche sur N caracteres }
Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N - 1) + '~';
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function Ago(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  If S >= 3600 Then Ago := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60) + ' min'
  Else If S >= 60 Then Ago := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s'
  Else Ago := IStr(S) + ' s';
End;

Function Octets(N : LongInt) : String;
Begin
  If N < 10240 Then Octets := IStr(N) + ' o'
  Else If N < 10485760 Then Octets := IStr(N Div 1024) + ' Ko'
  Else Octets := IStr(N Div 1048576) + ' Mo';
End;

Function KoStr(Kb, B : LongInt) : String;
Begin
  If Kb = 0 Then KoStr := IStr(B) + ' octets'
  Else If Kb < 10240 Then KoStr := IStr(Kb) + ' Ko'
  Else KoStr := IStr(Kb Div 1024) + ' Mo';
End;

Function ViewName(V : LongInt) : String;
Begin
  Case V Of
    0 : ViewName := 'Connexions en cours';
    1 : ViewName := 'Transferts r'#130'cents';
    2 : ViewName := 'Journal';
  Else
    ViewName := 'Statistiques';
  End;
End;

Procedure PaintMain(H : LongInt);
Var Hps, K, J, Y, W, Cols, Rows, N : LongInt; Rc : Array[0..3] Of LongInt; S, T, Dir, Nm : String; C : PCli;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Cols := (W - 40) Div 8;
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, 'Serveur FTP d''OS2-Zero (RFC 959, port ' + IStr(CfgPort) + ')', ClrWhite);
  { etat }
  Groove(Hps, 8, 48, W - 8, 146, 'Serveur');
  If SrvRun Then
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrGreen);
    S := 'En marche sur le port ' + IStr(SrvPort) + ' depuis ' + Ago(PTicks - SrvT0) + ' - ' + IStr(CliCount) +
         ' client(s)';
  End
  Else
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrRed);
    S := 'Arr'#136't'#130;
    If SrvMsg <> '' Then S := S + ' : ' + SrvMsg;
  End;
  Txt(Hps, 40, 62, Copy(S, 1, Cols - 3), 0);
  S := 'Comptes : ' + IStr(NUsers);
  If CfgAnon Then S := S + '   Anonyme : oui (lecture seule)' Else S := S + '   Anonyme : non';
  If AutoOn Then S := S + '   D'#130'marrage avec OS/2 : oui' Else S := S + '   D'#130'marrage avec OS/2 : non';
  Txt(Hps, 20, 80, Copy(S, 1, Cols), 0);
  Txt(Hps, 20, 98, Copy('Ports passifs ' + IStr(CfgPasvLo) + '-' + IStr(CfgPasvHi) + ', ' + IStr(CfgMaxCli) +
      ' clients au plus, r'#130'glages dans ' + DataDir, 1, Cols), ClrDark);
  If (NUsers = 0) And Not CfgAnon Then
    Txt(Hps, 20, 118, Copy('Aucun compte : Comptes -> Ajouter un compte.', 1, Cols), ClrMaroon)
  Else Txt(Hps, 20, 118, Copy('FTP n''est pas chiffr'#130' : mots de passe en clair sur le r'#130'seau.', 1, Cols), ClrMaroon);
  { vue choisie (menu Affichage) }
  Groove(Hps, 8, 162, W - 8, PaintH - 8, ViewName(ViewIx));
  Rows := (PaintH - 14 - 178) Div 16;
  Y := 178;
  If ViewIx = 0 Then
  Begin
    Txt(Hps, 20, Y, PadR('Compte', 11) + PadR('Adresse', 16) + PadR('Dossier', 14) + 'Activit'#130, ClrNavy);
    Y := Y + 18; N := 0;
    For K := 0 To MaxCli - 1 Do
      If Cli[K].Used And (N < Rows - 1) Then
      Begin
        C := @Cli[K];
        If C^.Stage < 2 Then S := '(identif.)' Else If C^.Anon Then S := 'anonyme' Else S := C^.User;
        T := C^.Activity;
        VSplit(C^.XName, Dir, Nm);
        If Length(Nm) > 16 Then Nm := Copy(Nm, 1, 15) + '~';
        If C^.XKind = XRetr Then
        Begin
          If C^.XSize > 0 Then J := C^.XBytes Div MaxI(1, C^.XSize Div 100) Else J := 100;
          If J > 100 Then J := 100;
          T := 'RETR ' + Nm + ' ' + IStr(J) + ' % (' + Octets(C^.XBytes) + ')';
        End
        Else If C^.XKind = XStor Then T := C^.XCmd + ' ' + Nm + ' (' + Octets(C^.XBytes) + ')'
        Else If C^.XKind = XNone Then T := T + ' (' + Ago(PTicks - C^.LastT) + ')';
        Txt(Hps, 20, Y, Copy(PadR(S, 11) + PadR(IpStr(C^.Ip), 16) + PadR(C^.Cwd, 14) + T, 1, Cols), 0);
        Y := Y + 16; Inc(N);
      End;
    If N = 0 Then
    Begin
      If SrvRun Then Txt(Hps, 20, Y, 'Aucun client connect'#130'.', ClrDark)
      Else Txt(Hps, 20, Y, 'Serveur arr'#136't'#130' : Serveur -> D'#130'marrer.', ClrDark);
    End;
  End
  Else If ViewIx = 1 Then
  Begin
    Txt(Hps, 20, Y, PadR('Heure', 9) + PadR('Compte', 11) + PadR('Cmd', 5) + PadR('Fichier', 30) + PadL('Octets', 10) +
        '  Dur'#130'e', ClrNavy);
    Y := Y + 18; N := 0;
    J := HistSeq - 1;
    While (J >= 0) And (J >= HistSeq - MaxHist) And (N < Rows - 1) Do
    Begin
      S := Hist[J Mod MaxHist].Name;
      If Length(S) > 29 Then S := '~' + Copy(S, Length(S) - 27, 28);
      T := IStr(Hist[J Mod MaxHist].Ms Div 1000) + ',' + IStr((Hist[J Mod MaxHist].Ms Mod 1000) Div 100) + ' s';
      If Not Hist[J Mod MaxHist].Ok Then T := T + ' interrompu';
      If Hist[J Mod MaxHist].Ok Then K := 0 Else K := ClrRed;
      Txt(Hps, 20, Y, Copy(PadR(Hist[J Mod MaxHist].When, 9) + PadR(Hist[J Mod MaxHist].Who, 11) +
          PadR(Hist[J Mod MaxHist].Cmd, 5) + PadR(S, 30) + PadL(IStr(Hist[J Mod MaxHist].Bytes), 10) + '  ' + T, 1, Cols), K);
      Y := Y + 16; Inc(N); Dec(J);
    End;
    If N = 0 Then Txt(Hps, 20, Y, 'Aucun fichier transf'#130'r'#130' depuis le lancement du programme.', ClrDark);
  End
  Else If ViewIx = 2 Then
  Begin
    Lock;
    For K := MaxI(0, LogSeq - Rows) To LogSeq - 1 Do
    Begin
      { sans la date (jour courant) : l'heure suffit }
      Txt(Hps, 20, Y, Copy(LogRing[K And 31], 12, Cols), ClrDark);
      Y := Y + 16;
    End;
    Unlock;
  End
  Else
  Begin
    { deux colonnes : libelle, valeur }
    Txt(Hps, 20, Y, 'Connexions re'#135'ues', 0);              Txt(Hps, 236, Y, IStr(StConn), ClrNavy);
    Txt(Hps, 20, Y + 18, 'Connexions refus'#130'es', 0);       Txt(Hps, 236, Y + 18, IStr(StRefused), ClrNavy);
    Txt(Hps, 20, Y + 36, 'Clients simultan'#130's (max.)', 0); Txt(Hps, 236, Y + 36, IStr(StMaxCli), ClrNavy);
    Txt(Hps, 20, Y + 54, 'Identifications', 0);          Txt(Hps, 236, Y + 54, IStr(StLogins), ClrNavy);
    Txt(Hps, 20, Y + 72, 'Connexions anonymes', 0);      Txt(Hps, 236, Y + 72, IStr(StAnon), ClrNavy);
    Txt(Hps, 20, Y + 90, 'Echecs d''identification', 0);  Txt(Hps, 236, Y + 90, IStr(StFail), ClrNavy);
    Txt(Hps, 20, Y + 108, 'Adresses verrouill'#130'es', 0);    Txt(Hps, 236, Y + 108, IStr(LockedCount), ClrNavy);
    Txt(Hps, 340, Y, 'Fichiers envoy'#130's', 0);              Txt(Hps, 532, Y, IStr(StFilesOut), ClrNavy);
    Txt(Hps, 340, Y + 18, 'Fichiers re'#135'us', 0);           Txt(Hps, 532, Y + 18, IStr(StFilesIn), ClrNavy);
    Txt(Hps, 340, Y + 36, 'Transferts interrompus', 0);   Txt(Hps, 532, Y + 36, IStr(StAbort), ClrNavy);
    Txt(Hps, 340, Y + 54, 'Octets envoy'#130's', 0);           Txt(Hps, 532, Y + 54, KoStr(StKbOut, StBytesOut), ClrNavy);
    Txt(Hps, 340, Y + 72, 'Octets re'#135'us', 0);             Txt(Hps, 532, Y + 72, KoStr(StKbIn, StBytesIn), ClrNavy);
    Txt(Hps, 340, Y + 90, 'Dossiers cr'#130#130's', 0);        Txt(Hps, 532, Y + 90, IStr(StDirs), ClrNavy);
    Txt(Hps, 340, Y + 108, 'Suppressions', 0);            Txt(Hps, 532, Y + 108, IStr(StDel), ClrNavy);
    If SrvRun Then S := 'En marche depuis ' + Ago(PTicks - SrvT0) Else S := 'Serveur arr'#136't'#130;
    Txt(Hps, 20, Y + 136, Copy(S + ' ; ' + IStr(CliCount) + ' client(s) en ce moment.', 1, Cols), ClrDark);
    Txt(Hps, 20, Y + 154, Copy('Compteurs depuis le lancement du programme.', 1, Cols), ClrDark);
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
  MAttr(cmKick, MIA_DISABLED, CliCount = 0);
  MAttr(cmAnon, MIA_CHECKED, CfgAnon);
  MAttr(cmAuto, MIA_CHECKED, AutoOn);
  For K := 0 To 3 Do MAttr(cmView0 + K, MIA_CHECKED, K = ViewIx);
End;

{ --- CONFIG.SYS : RUN=...FTPSRV.EXE /START /MIN --- }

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
  If S = '' Then S := 'C:\FTPSRV.EXE';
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
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('FTPSRV', L) > 0) Then On_ := True;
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
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('FTPSRV', U) > 0) Then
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
  AutoOn := AutoStartOn;
  If AutoOn Then LogMsg('Ligne RUN=' + MyExe + ' /START /MIN ajout'#130'e '#133' ' + CfgSysPath + '.')
  Else LogMsg('Ligne RUN=...FTPSRV retir'#130'e de ' + CfgSysPath + '.');
End;

{ --- serveur : fil d'execution --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  { fil preempte par la minuterie (comme TORRENT) : le bureau reste
    vivant pendant les transferts et le calcul de PBKDF2 }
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
  SrvRun := True;
  If DosCreateThread(LongInt(@SrvTid), LongInt(@SrvThread), 0, 0, 262144) <> 0 Then
  Begin
    SrvRun := False;
    SrvMsg := 'impossible de cr'#130'er le fil du serveur';
  End;
  T := PTicks;
  While SrvRun And (SrvListen < 0) And (PTicks - T < 1500) Do PSleep(50);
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
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 100, 0);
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FtpSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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

{ 1 : parametres (Options -> Parametres) }
Procedure OpenSettings;
Begin
  DlgOpen(1, 'Param'#138'tres du Serveur FTP', 560, 432);
  Lbl('Port d'''#130'coute (TCP, 21 par d'#130'faut) :', 12, 14, 340);
  Dummy := Entry(idE0, IStr(CfgPort), 360, 14, 90, 0);
  Lbl('Ports du mode passif : de', 12, 44, 340);
  Dummy := Entry(idE0 + 1, IStr(CfgPasvLo), 360, 44, 80, 0);
  Lbl(#133, 446, 44, 16);
  Dummy := Entry(idE0 + 2, IStr(CfgPasvHi), 466, 44, 80, 0);
  Lbl('Adresse annonc'#130'e par PASV (vide : auto) :', 12, 74, 340);
  Dummy := Entry(idE0 + 3, CfgPasvAddr, 360, 74, 186, 0);
  Lbl('Clients en m'#136'me temps (1 '#133' ' + IStr(MaxCli) + ') :', 12, 104, 340);
  Dummy := Entry(idE0 + 4, IStr(CfgMaxCli), 360, 104, 90, 0);
  Lbl('Inactivit'#130' avant d'#130'connexion (min) :', 12, 134, 340);
  Dummy := Entry(idE0 + 5, IStr(CfgIdleMin), 360, 134, 90, 0);
  Lbl('0 : jamais', 458, 134, 96);
  Lbl('Essais de mot de passe par connexion :', 12, 164, 340);
  Dummy := Entry(idE0 + 6, IStr(CfgTries), 360, 164, 90, 0);
  Lbl('Nombre d'''#130'checs avant verrouillage :', 12, 194, 340);
  Dummy := Entry(idE0 + 7, IStr(CfgMaxFail), 360, 194, 90, 0);
  Lbl('Dur'#130'e du verrouillage d''une adresse (min) :', 12, 224, 340);
  Dummy := Entry(idE0 + 8, IStr(CfgLockMin), 360, 224, 90, 0);
  Lbl('Dossier de l''acc'#138's anonyme :', 12, 254, 236);
  Dummy := Entry(idE0 + 9, CfgAnonRoot, 250, 254, 296, 0);
  Dummy := CheckBox(idChk0, 'Acc'#138's anonyme (anonymous, ftp) en lecture seule', CfgAnon, 12, 286);
  Dummy := CheckBox(idChk0 + 1, 'Journal des connexions et des transferts (FTPSRV.LOG)', CfgLog, 12, 312);
  Dummy := CheckBox(idChk0 + 2, 'D'#130'marrer le serveur avec OS/2 (ligne RUN= de CONFIG.SYS)', AutoOn, 12, 338);
  Lbl('Un changement de port red'#130'marre le serveur.', 12, 366, 540);
  Buttons(396);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var P, Lo, Hi, Mc, I, T, F, L, Ip : LongInt; Ad, Ar : String; Restart, Auto : Boolean;
Begin
  P := SVal(CtlText(idE0), -1); Lo := SVal(CtlText(idE0 + 1), -1); Hi := SVal(CtlText(idE0 + 2), -1);
  Ad := Trim(CtlText(idE0 + 3)); Mc := SVal(CtlText(idE0 + 4), -1); I := SVal(CtlText(idE0 + 5), -1);
  T := SVal(CtlText(idE0 + 6), -1); F := SVal(CtlText(idE0 + 7), -1); L := SVal(CtlText(idE0 + 8), -1);
  Ar := RootFix(CtlText(idE0 + 9));
  If (P < 1) Or (P > 65535) Then
  Begin
    Dummy := Ask('Le port doit '#136'tre entre 1 et 65535.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Lo < 1024) Or (Hi < Lo) Or (Hi > 65535) Or (P = Lo) Or ((P >= Lo) And (P <= Hi)) Then
  Begin
    Dummy := Ask('Ports passifs : de 1024 '#133' 65535, d'#130'but avant fin, sans le port d'''#130'coute.', 'Param'#138'tres',
                 MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Ad <> '') And Not ParseIp(Ad, Ip) Then
  Begin
    Dummy := Ask('Adresse annonc'#130'e invalide (exemple : 192.168.1.20, ou vide).', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Mc < 1) Or (Mc > MaxCli) Or (I < 0) Or (I > 1440) Or (T < 1) Or (T > 10) Or (F < 1) Or (F > 100) Or (L < 1) Or
     (L > 1440) Then
  Begin
    Dummy := Ask('Valeurs permises : clients 1 '#133' ' + IStr(MaxCli) + ', inactivit'#130' 0 '#133' 1440 min, essais 1 '#133' 10, ' +
                 #130'checs 1 '#133' 100, verrouillage 1 '#133' 1440 min.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If Checked(idChk0) And Not PIsDir(Ar) Then
  Begin
    If Ask('Le dossier ' + Ar + ' n''existe pas. Le cr'#130'er ?', 'Acc'#138's anonyme', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES
    Then Exit;
    If Not PMkDir(Ar) Then
    Begin
      Dummy := Ask('Impossible de cr'#130'er ' + Ar + '.', 'Acc'#138's anonyme', MB_OK Or MB_ICONERROR);
      Exit;
    End;
  End;
  If (Ar <> '') And (RootProblem(Ar) <> '') And Checked(idChk0) Then
  Begin
    Dummy := Ask(RootProblem(Ar), 'Acc'#138's anonyme', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Restart := SrvRun And (P <> SrvPort);
  CfgPort := P; CfgPasvLo := Lo; CfgPasvHi := Hi; CfgPasvAddr := Ad; CfgMaxCli := Mc; CfgIdleMin := I;
  CfgTries := T; CfgMaxFail := F; CfgLockMin := L;
  If Ar <> '' Then CfgAnonRoot := Ar;
  CfgAnon := Checked(idChk0);
  CfgLog := Checked(idChk0 + 1);
  Auto := Checked(idChk0 + 2);
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\FTPSRV.CFG.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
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
  Else If Not SrvRun Then SrvPort := CfgPort;
  MenuState;
End;

{ 2 : comptes }
Procedure FillUsers;
Var K, H : LongInt; S : String;
Begin
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To NUsers - 1 Do
  Begin
    If UWrite[K] Then S := 'lecture-'#130'criture' Else S := 'lecture seule';
    Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(PadR(UName[K], 10) + ' ' + PadR(S, 17) + URoot[K]));
  End;
  If NUsers > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenUsers;
Begin
  DlgOpen(2, 'Comptes du Serveur FTP', 560, 316);
  Lbl('Comptes autoris'#130's (nom, droit, dossier racine) :', 12, 10, 400);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 390, 206, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 414, 36, 134, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Modifier...', BS_PUSHBUTTON Or WS_TABSTOP, 414, 68, 134, 26, idEdit);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 414, 100, 134, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 414, 216, 134, 26, idCancel);
  Lbl('Mots de passe jamais enregistr'#130's : PBKDF2 sal'#130' dans FTPSRV.USR.', 12, 252, 540);
  Lbl('Acc'#138's anonyme : Options -> Acc'#138's anonyme (lecture seule).', 12, 276, 540);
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

{ 3 : compte (ajout ou modification) }
Procedure OpenAccount(Nm : String);
Var K : LongInt; R : String; Wr : Boolean;
Begin
  DlgUser := Nm;
  K := UserFind(Nm);
  If K >= 0 Then
  Begin
    R := URoot[K]; Wr := UWrite[K];
  End
  Else
  Begin
    R := DataDir + '\FICHIERS'; Wr := True;
  End;
  If Nm = '' Then DlgOpen(3, 'Ajouter un compte', 470, 272)
  Else DlgOpen(3, 'Compte ' + Nm, 470, 272);
  Lbl('Nom d''utilisateur :', 12, 14, 170);
  If Nm = '' Then Dummy := Entry(idE0, '', 190, 14, 266, 0) Else Dummy := Entry(idE0, Nm, 190, 14, 266, ES_READONLY);
  Lbl('Mot de passe :', 12, 46, 170);
  Dummy := Entry(idE0 + 1, '', 190, 46, 266, ES_UNREADABLE);
  Lbl('Confirmation :', 12, 78, 170);
  Dummy := Entry(idE0 + 2, '', 190, 78, 266, ES_UNREADABLE);
  Lbl('Dossier racine :', 12, 110, 170);
  Dummy := Entry(idE0 + 3, R, 190, 110, 266, 0);
  Dummy := CheckBox(idChk0, 'Lecture et '#130'criture (sinon : lecture seule)', Wr, 12, 142);
  If Nm = '' Then Lbl('8 caract'#138'res au moins, lettres et chiffres.', 12, 172, 450)
  Else Lbl('Mot de passe vide : il ne change pas.', 12, 172, 450);
  Lbl('Le client ne voit que ce dossier et ses sous-dossiers.', 12, 196, 450);
  Buttons(234);
  If Nm = '' Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0))
  Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 1));
End;

Procedure AccountOk;
Var Nm, P1, P2, R, Rt : String;
Begin
  Nm := Trim(CtlText(idE0)); P1 := CtlText(idE0 + 1); P2 := CtlText(idE0 + 2); Rt := RootFix(CtlText(idE0 + 3));
  If P1 <> P2 Then
  Begin
    FillChar(P1, SizeOf(P1), 0); FillChar(P2, SizeOf(P2), 0);
    Dummy := Ask('La confirmation ne correspond pas au mot de passe.', 'Compte', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (DlgUser = '') And (UserFind(Nm) >= 0) Then
  Begin
    Dummy := Ask('Le compte ' + Nm + ' existe d'#130'j'#133' (Modifier... pour le changer).', 'Compte', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Rt <> '') And Not PIsDir(Rt) And (Length(Rt) > 3) Then
    If Ask('Le dossier ' + Rt + ' n''existe pas. Le cr'#130'er ?', 'Compte', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
      Dummy := Ord(PMkDir(Rt));
  R := UserSet(Nm, P1, Rt, Checked(idChk0));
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
    WM_CONTROL :
      If (DlgKind = 2) And ((Mp1 And $FFFF) = idList) And (((Mp1 Shr 16) And $FFFF) = LN_ENTER) Then
        Dummy := WinPostMsg(H, WM_COMMAND, idEdit, 0)
      Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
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
        idEdit :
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
              If Ask('Supprimer le compte ' + Nm + ' ? (Les fichiers de son dossier restent.)', 'Comptes',
                     MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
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
  ArCmd('H|FTPSRV : couches, fils d''ex'#130'cution et fichiers du Serveur FTP');
  ArCmd('B|6|24|180|82|B|Client FTP|curl, FileZilla, ftp,|Client FTP d''OS2-Zero|(FTPCLI), lftp...');
  ArCmd('L|6|108|B|TCP 21 + ports passifs');
  ArCmd('B|6|128|180|98|K|Fichiers C:\FTPSRV|FTPSRV.CFG r'#130'glages|FTPSRV.USR comptes|FTPSRV.LOG journal|PUBLIC, FICHIERS');
  ArCmd('B|6|236|180|68|P|Fil de la fen'#136'tre PM|menus, vues, comptes,|param'#138'tres (verrou)');
  ArCmd('B|6|314|180|82|O|Noyau OS2KRNL|fil du serveur pr'#130'-|empt'#130' (KrnTaskCtl 37),|IFS : HPFS, FAT32...');
  ArCmd('Z|198|20|430|378|N|FTPSRV.EXE : fil du serveur (tous les clients)');
  ArCmd('B|206|38|414|38|T|TCPIP32.DLL + pilote (E1000, PCNET, ENA...)|sockets non bloquants ; bsdselect (200 ms)');
  ArCmd('B|206|84|414|68|B|Connexion de commande (RFC 959, 2389, 2640)|commandes de 1 Ko au plus ; r'#130'ponses '#133' 3' +
    ' chiffres|USER/PASS : PBKDF2-SHA-256, 3 essais, verrou|FEAT, OPTS UTF8, MLST/MLSD (RFC 3659)');
  ArCmd('B|206|160|414|68|G|Connexion de donn'#130'es (RFC 959, 2428)|PASV/EPSV : port de la plage, m'#136'me adresse|PORT/EP' +
    'RT : adresse du client, port >= 1024|LIST NLST MLSD RETR STOR APPE STOU REST');
  ArCmd('B|206|236|414|53|M|Chemin virtuel (/a/b) -> racine du compte|refus : .. au-dessus, C:, CON, NUL, COM1, *');
  ArCmd('B|206|297|414|53|O|DOSCALLS : DosOpen, DosRead, DosWrite,|DosFindFirst, DosMove, DosCreateDir...');
  ArCmd('B|206|358|414|38|K|Disques d''OS2-Zero (HPFS, FAT32, NTFS...)|tampon de 16 Ko par client (pas de GetMem)');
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
  ArCmd('H|Session FTP : identification, mode passif, t'#130'l'#130'chargement et reprise');
  ArCmd('B|20|22|144|18|B|Client FTP');
  ArCmd('B|468|22|144|18|N|FTPSRV (serveur)');
  ArCmd('V|B|92|40|396');
  ArCmd('V|N|540|40|396');
  ArCmd('N|4|50|1');
  ArCmd('L|100|44|K|connexion TCP au port 21 ; 220 Serveur pr'#136't');
  ArCmd('A|N|540|62|92|62');
  ArCmd('N|4|77|2');
  ArCmd('L|100|71|B|USER nom -> 331 ; PASS **** (jamais journalis'#130')');
  ArCmd('A|B|92|89|540|89');
  ArCmd('N|4|104|3');
  ArCmd('L|100|98|G|PBKDF2(mot, sel, 20000) = FTPSRV.USR ?');
  ArCmd('T|G|534|108|546|110');
  ArCmd('N|4|131|4');
  ArCmd('L|100|125|N|230 identifi'#130' (ou 530 apr'#136's 1 s d''attente)');
  ArCmd('A|N|540|143|92|143');
  ArCmd('N|4|158|5');
  ArCmd('L|100|152|B|EPSV -> 229 (port 50003) ou PASV -> 227 (h,p)');
  ArCmd('D|B|92|170|540|170');
  ArCmd('N|4|185|6');
  ArCmd('L|100|179|P|connexion de donn'#130'es au port 50003 (m'#136'me IP)');
  ArCmd('A|P|92|197|540|197');
  ArCmd('N|4|212|7');
  ArCmd('L|100|206|B|RETR /dossier/fichier.zip -> 150');
  ArCmd('D|B|92|224|540|224');
  ArCmd('N|4|239|8');
  ArCmd('L|100|233|P|donn'#130'es par blocs de 16 Ko (non bloquant)');
  ArCmd('A|P|540|251|92|251');
  ArCmd('N|4|266|9');
  ArCmd('L|100|260|N|fin : fermeture des donn'#130'es, puis 226');
  ArCmd('A|N|540|278|92|278');
  ArCmd('N|4|293|10');
  ArCmd('L|100|287|R|coupure ? REST 81920 puis RETR : reprise');
  ArCmd('D|R|92|305|540|305');
  ArCmd('N|4|320|11');
  ArCmd('L|100|314|G|STOR, APPE, MKD, DELE, RNFR/RNTO : droit RW');
  ArCmd('D|G|92|332|540|332');
  ArCmd('N|4|347|12');
  ArCmd('L|100|341|K|ABOR (426 puis 226), STAT, NOOP pendant');
  ArCmd('D|K|92|359|540|359');
  ArCmd('N|4|374|13');
  ArCmd('L|100|368|K|QUIT -> 221 ; inactivit'#130' : 421 et coupure');
  ArCmd('D|K|92|386|540|386');
End;

Procedure ArPage3;
Begin
  ArCmd('H|S'#130'curit'#130' : connexion, identification et confinement des chemins');
  ArCmd('B|6|24|200|52|B|Nouvelle connexion|adresse verrouill'#130'e ?|trop de clients ? -> 421');
  ArCmd('B|222|24|196|52|R|Echec de PASS|1 s d''attente, 530 ;|3 essais puis coupure');
  ArCmd('B|434|24|192|52|R|5 '#130'checs d''une adresse|verrouill'#130'e 5 minutes|(r'#130'glable)');
  ArCmd('B|6|92|300|68|G|Comptes (FTPSRV.USR)|PBKDF2-HMAC-SHA-256, sel 16 o,|20 000 tours ; nom inconnu :|m'#136'me' +
    ' calcul ; temps constant');
  ArCmd('B|322|92|304|68|G|Anonyme (anonymous, ftp)|d'#130'sactiv'#130' par d'#130'faut ; activ'#130' :|lecture seule,' +
    ' son dossier|(PUBLIC), courriel non gard'#130);
  ArCmd('A|B|206|50|222|50');
  ArCmd('A|R|418|50|434|50');
  ArCmd('A|B|104|76|104|92');
  ArCmd('A|B|104|84|474|84|474|92');
  ArCmd('Z|4|176|624|180|O|Chemin demand'#130' par le client (CWD, RETR, STOR, LIST...)');
  ArCmd('B|12|194|140|86|M|1. Argument|UTF-8 -> 850 ;|\ devient / ;|relatif au|dossier courant');
  ArCmd('B|164|194|140|86|M|2. . et ..|.. sous / :|550 refus'#130' ;|// et /./|sont ignor'#130's');
  ArCmd('B|316|194|140|86|M|3. Chaque nom|refus de : < > *|? " et ... ;|CON NUL AUX PRN|COM1 LPT1 CLOCK$');
  ArCmd('B|468|194|148|86|M|4. Racine|racine + /a/b|250 car. au plus|-> C:\FTP\a\b|(DOSCALLS)');
  ArCmd('A|M|152|236|164|236');
  ArCmd('A|M|304|236|316|236');
  ArCmd('A|M|456|236|468|236');
  ArCmd('B|12|298|290|52|G|Lecture (tout compte)|RETR, LIST, NLST, MLSD, MLST,|SIZE, MDTM, CWD, PWD, STAT');
  ArCmd('B|322|298|294|52|R|Ecriture (compte RW seulement)|STOR, APPE, STOU, DELE, MKD,|RMD, RNFR/RNTO ; sinon 550');
  ArCmd('A|M|542|280|542|298');
  ArCmd('A|M|542|288|156|288|156|298');
  ArCmd('B|12|362|604|36|K|Donn'#130'es : PASV et EPSV n''acceptent que l''adresse du client|PORT/EPRT : adresse du ' +
    'client, port >= 1024 (RFC 2577) ; AUTH TLS refus'#130);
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
    2 : ArTabName := '2. Session';
    3 : ArTabName := '3. S'#130'curit'#130;
  End;
End;

Const
  ArPages = 3;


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
  S := DataDir + '\FTPSRV.LOG';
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

Procedure HelpShow(Title : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@HelpBuf), Z2(Title), 0, MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Procedure Help;
Begin
  HelpLen := 0;
  HelpAdd('Le Serveur FTP partage des dossiers d''OS2-Zero avec les clients FTP (curl, FileZilla, ftp, Client FTP ');
  HelpAdd('d''OS2-Zero...) sur le port ' + IStr(CfgPort) + '. Il n''existe que tant que ce programme tourne.'#10#10);
  HelpAdd('1. Comptes -> Ajouter un compte : nom, mot de passe (8 caract'#138'res au moins, lettres et chiffres), ');
  HelpAdd('dossier racine (le client n''en sort pas) et droit d'''#130'criture.'#10);
  HelpAdd('2. Serveur -> D'#130'marrer (ou /START).'#10);
  HelpAdd('3. Depuis un client : ftp://nom@adresse/ (mode passif : ports ' + IStr(CfgPasvLo) + ' '#133' ' + IStr(CfgPasvHi) +
          ', '#133' ouvrir dans le pare-feu ou le routeur).'#10#10);
  HelpAdd('Options -> Acc'#138's anonyme : comptes anonymous et ftp, en lecture seule, dans le dossier ' + CfgAnonRoot + '.'#10);
  HelpAdd('Options -> D'#130'marrer avec OS/2 : ajoute RUN=' + MyExe + ' /START /MIN '#133' CONFIG.SYS.'#10);
  HelpAdd('Affichage : connexions, transferts, journal, statistiques.'#10#10);
  HelpAdd('FTP n''est pas chiffr'#130' (AUTH TLS refus'#130') : hors du r'#130'seau local, passez par un tunnel chiffr'#130' ');
  HelpAdd('(VPN) ou utilisez ZeroSMB (SMB3 chiffr'#130'). F3 : quitter (le serveur s''arr'#136'te).');
  HelpShow('Aide du Serveur FTP');
End;

Procedure HelpProto;
Begin
  HelpLen := 0;
  HelpAdd('FTP (RFC 959) utilise deux connexions TCP : une connexion de commande (port ' + IStr(CfgPort) + ') o'#151' le ');
  HelpAdd('client envoie des lignes (USER, PASS, CWD, RETR...) et re'#135'oit des r'#130'ponses '#133' 3 chiffres (1xx en cours, ');
  HelpAdd('2xx r'#130'ussi, 3xx suite attendue, 4xx '#130'chec passager, 5xx refus), et une connexion de donn'#130'es par ');
  HelpAdd('transfert ou liste.'#10#10);
  HelpAdd('Mode passif (PASV, EPSV RFC 2428) : le serveur ouvre un port de la plage ' + IStr(CfgPasvLo) + '-' +
          IStr(CfgPasvHi) + ' et le client s''y connecte (seule la m'#136'me adresse est accept'#130'e).'#10);
  HelpAdd('Mode actif (PORT, EPRT) : le serveur se connecte au client, '#133' son adresse et sur un port >= 1024 ');
  HelpAdd('(pas d''attaque par rebond, RFC 2577).'#10#10);
  HelpAdd('Extensions : FEAT et OPTS UTF8 (RFC 2389, 2640), MLSD, MLST, SIZE, MDTM, REST STREAM (RFC 3659). ');
  HelpAdd('REST n puis RETR ou STOR reprend un transfert coup'#130'. TYPE I et A envoient les octets tels quels ; ');
  HelpAdd('MODE S, STRU F. Noms en UTF-8 (convertis en page de code 850).'#10#10);
  HelpAdd('Liste des commandes : commande HELP d''un client FTP (quote HELP).');
  HelpShow('Protocole FTP');
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
      { fenetre Architecture ou boite ouverte : rien a rafraichir (sinon PM
        redessine sans arret) }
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
          cmLog : OpenLog;
          cmStart :
            Begin
              SrvPort := CfgPort;
              If OptPort > 0 Then SrvPort := OptPort;
              StartServer;
            End;
          cmStop : StopServer;
          cmKick : If CliCount > 0 Then KickAll := True;
          cmUsers : OpenUsers;
          cmAddUser : OpenAccount('');
          cmView0..cmView0 + 3 : ViewIx := (Mp1 And $FFFF) - cmView0;
          cmSettings : OpenSettings;
          cmAnon :
            Begin
              If Not CfgAnon And Not PIsDir(CfgAnonRoot) Then Dummy := Ord(PMkDir(CfgAnonRoot));
              CfgAnon := Not CfgAnon;
              If CfgAnon And Not PIsDir(CfgAnonRoot) Then
              Begin
                CfgAnon := False;
                Dummy := Ask('Impossible de cr'#130'er ' + CfgAnonRoot + '.', 'Acc'#138's anonyme', MB_OK Or MB_ICONERROR);
              End;
              If Not CfgSave Then
                Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\FTPSRV.CFG.', 'Options', MB_OK Or MB_ICONERROR);
              If CfgAnon Then LogMsg('Acc'#138's anonyme activ'#130' (lecture seule, ' + CfgAnonRoot + ').')
              Else LogMsg('Acc'#138's anonyme d'#130'sactiv'#130'.');
            End;
          cmAuto :
            If Not SetAutoStart(Not AutoOn) Then
              Dummy := Ask('Impossible de modifier ' + CfgSysPath + ' (disque en lecture seule ?).', 'Options',
                           MB_OK Or MB_ICONERROR);
          cmHelp : Help;
          cmProto : HelpProto;
          cmArch : ArOpen('Architecture du Serveur FTP', MainFr, MainCl);
          cmAbout :
            Dummy := Ask('Serveur FTP d''OS2-Zero, version ' + AppVer + '.'#10 +
              'RFC 959, 2389, 2428, 2640 et 3659 ; mots de passe en PBKDF2-HMAC-SHA-256. ' +
              #130'crit en Pascal (OS2PC).', 'A propos', MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If CliCount > 0 Then
          If Ask(IStr(CliCount) + ' client(s) connect'#130'(s). Arr'#136'ter le serveur et quitter ?',
                 'Serveur FTP', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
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
  Dummy := WinRegisterClass(Hab, Z('FtpSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('FtpSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; ArFrame := 0; ViewIx := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('FtpSrvMain'), Z2('Serveur FTP'), 0, 0, 0,
                               LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  AutoOn := AutoStartOn;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmLog, 'Afficher le ~journal');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Serveur');
  MAdd(cmStart, '~D'#130'marrer');
  MAdd(cmStop, '~Arr'#136'ter');
  MAdd(0, '');
  MAdd(cmKick, 'D'#130'~connecter les clients');
  MSubEnd;
  MSubBegin(302, '~Comptes');
  MAdd(cmUsers, '~G'#130'rer les comptes...');
  MAdd(cmAddUser, '~Ajouter un compte...');
  MSubEnd;
  MSubBegin(303, 'A~ffichage');
  MAdd(cmView0, '~Connexions en cours');
  MAdd(cmView0 + 1, '~Transferts r'#130'cents');
  MAdd(cmView0 + 2, '~Journal');
  MAdd(cmView0 + 3, '~Statistiques');
  MSubEnd;
  MSubBegin(304, '~Options');
  MAdd(cmSettings, '~Param'#138'tres...');
  MAdd(0, '');
  MAdd(cmAnon, 'Acc'#138's ~anonyme (lecture seule)');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MSubEnd;
  MSubBegin(305, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmProto, '~Protocole FTP...');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur FTP');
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
  If SrvMsg <> '' Then WriteLn('FTPSRV : ', SrvMsg);
  {$ENDIF}
END.
