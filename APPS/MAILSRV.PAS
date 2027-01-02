{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: MAILSRV - Serveur de courriel d'OS2-Zero : SMTP (RFC 5321,
                reception sur le port 25 et soumission sur le port 587,
                AUTH PLAIN et LOGIN), POP2 (RFC 937), POP3 (RFC 1939) et
                IMAP4rev1 (RFC 3501), comptes et domaines locaux, boites
                aux lettres sur disque, relais sortant facultatif par un
                serveur SMTP intermediaire, fenetre de Presentation
                Manager.
}

Program MailSrv;

{$R-,S-,I-}

{ Compilation : OS2PC MAILSRV.PAS MAILSRV.EXE

  Serveur de courriel d'OS2-Zero (groupe Outils reseau du bureau). Tout
  le code est ici : les quatre protocoles, les comptes (PBKDF2-HMAC-
  SHA-256), le stockage des messages et la fenetre de PM.

    MAILSRV               fenetre du serveur (menus deroulants d'OS/2) ;
    MAILSRV /START        la meme fenetre, serveur demarre tout de suite
                          (ligne RUN= de CONFIG.SYS : Options -> Demarrer
                          avec OS/2 ; le programme attend alors le bureau) ;
    MAILSRV /MIN          fenetre reduite (avec /START) ;
    MAILSRV /SMTP:n /SUBMISSION:n /POP2:n /POP3:n /IMAP:n
                          ports d'ecoute pour cette fois (0 : service
                          arrete) ;
    MAILSRV /ADDUSER:nom /PASSWORD:motdepasse [/QUOTA:ko]
                          cree ou change un compte puis quitte ;
    MAILSRV /DELUSER:nom  supprime un compte puis quitte (ses messages
                          restent sur le disque) ;
    MAILSRV /DOMAINS:a,b  domaines locaux (enregistres) ;
    MAILSRV /HOST:nom     nom du serveur (EHLO, Received:) ;
    MAILSRV /SMARTHOST:hote[:port]
                          relais sortant (vide : aucun) ;
    MAILSRV /SELFTEST     verifie SHA-256, PBKDF2, Base64, les adresses,
                          les ensembles de messages d'IMAP et l'analyse
                          MIME (resultat sur la sortie) ;
    MAILSRV /?            aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est un fil d'execution du programme et s'arrete avec lui. Pour qu'il
  soit la au demarrage, la ligne RUN=C:\MAILSRV.EXE /START /MIN doit
  etre dans CONFIG.SYS (Options -> Demarrer avec OS/2 l'ajoute ou la
  retire).

  Services (chacun peut etre arrete ; ports reglables) :
    - SMTP, port 25 (reception) : EHLO, HELO, MAIL FROM (SIZE, BODY),
      RCPT TO, DATA, RSET, NOOP, QUIT, HELP, VRFY (252 : refuse
      poliment, le message sera tout de meme accepte), EXPN (refuse),
      AUTH PLAIN et AUTH LOGIN (RFC 4954), extensions SIZE, 8BITMIME,
      PIPELINING, ENHANCEDSTATUSCODES ; un message pour un compte local
      est livre tout de suite dans sa boite de reception ; pour une
      autre adresse (relais), l'expediteur doit s'etre identifie (AUTH) :
      le serveur n'est jamais un relais ouvert ;
    - SMTP, port 587 (soumission, RFC 6409) : comme le port 25, mais
      MAIL FROM demande d'abord une identification (530) ;
    - POP2, port 109 (RFC 937) : HELO nom mot, FOLD, READ, RETR, ACKS,
      ACKD, NACK, QUIT ;
    - POP3, port 110 (RFC 1939, 2449, 5034) : USER, PASS, AUTH PLAIN,
      STAT, LIST, RETR, DELE, RSET, TOP, UIDL, NOOP, QUIT, CAPA ; APOP
      est refuse (voir Limites) ;
    - IMAP4rev1, port 143 (RFC 3501, 2177, 2342, 7888) : CAPABILITY,
      NOOP, LOGOUT, LOGIN, AUTHENTICATE PLAIN, SELECT, EXAMINE, CREATE,
      DELETE, RENAME, SUBSCRIBE, UNSUBSCRIBE, LIST, LSUB, STATUS,
      APPEND, CHECK, CLOSE, EXPUNGE, SEARCH, FETCH, STORE, COPY, UID
      (FETCH, STORE, SEARCH, COPY), IDLE, NAMESPACE ; FETCH connait
      FLAGS, UID, INTERNALDATE, RFC822.SIZE, ENVELOPE, BODY,
      BODYSTRUCTURE, BODY[...] et BODY.PEEK[...] (HEADER, TEXT, MIME,
      HEADER.FIELDS, HEADER.FIELDS.NOT, parties 1, 2.1... et <o.n>),
      RFC822, RFC822.HEADER, RFC822.TEXT, ALL, FAST, FULL ; litteraux
      en accolades, synchronises ou non (LITERAL+).

  Stockage (un fichier par message, facile a sauvegarder et a lire) :
    C:\MAILSRV\MAILSRV.CFG       reglages ;
    C:\MAILSRV\MAILSRV.USR       comptes (nom:tours:sel:PBKDF2:quota:dossier) ;
    C:\MAILSRV\MAILSRV.LOG       journal ;
    C:\MAILSRV\BOITES\<dossier>  boites d'un compte (dossier en 8.3, tire
                                 du nom du compte) :
        DOSSIERS.LST             dossiers d'IMAP : Fnnn|abonne|nom ;
        INBOX\, Fnnn\            un dossier d'IMAP chacun :
            INDEX.DAT            en-tete (MIX1, UIDVALIDITY, UIDNEXT,
                                 nombre) puis 16 octets par message (UID,
                                 drapeaux, taille, date de reception) ;
            0000002A.EML         le message, tel qu'il a ete recu (fins
                                 de ligne CR LF), nomme par son UID ;
    C:\MAILSRV\FILE\             messages en attente du relais sortant
                                 (Qnnnnnnn.EML et Qnnnnnnn.ENV) ;
    C:\MAILSRV\TEMP\             messages en cours de reception.
  D:\MAILSRV si C: n'est pas accessible en ecriture.

  Plusieurs clients en meme temps (12 au plus, reglable) : un seul fil
  d'execution (DosCreateThread, preempte : KrnTaskCtl 37) fait tourner
  tous les services avec des sockets non bloquants et bsdselect de
  TCPIP32. Les reponses passent par une file par client (texte et
  morceaux de fichiers : un gros message part par blocs, sans bloquer
  les autres clients). Le fil du serveur n'appelle jamais GetMem : tous
  ses tampons sont statiques. Un verrou (DosCreateMutexSem) protege les
  comptes, le journal et les compteurs partages avec la fenetre.

  Securite :
    - pas de relais ouvert : une adresse d'un domaine qui n'est pas
      local n'est acceptee (RCPT TO) que d'un client identifie par AUTH,
      et seulement si un relais sortant est regle ; sinon 550 ou 554 ;
    - mots de passe jamais enregistres ni journalises : MAILSRV.USR
      garde un PBKDF2-HMAC-SHA-256 sale (20000 tours) compare en temps
      constant ; un nom inconnu coute le meme calcul ; une seconde
      d'attente apres un echec, 3 essais par connexion, verrouillage
      d'une adresse apres 5 echecs (5 minutes), 60 s pour s'identifier,
      deconnexion apres 15 minutes d'inactivite (reglables) ;
    - quota par compte (Ko, 0 : sans limite) : boite pleine, 452 au
      RCPT TO ; message qui ne tient plus dans une boite, 552 apres
      DATA ; taille maximale d'un message (SIZE, 552) ; 32
      destinataires par message ;
    - lignes de commande de 8 Ko au plus, litteraux d'IMAP de 64 Ko au
      plus (sauf le message d'APPEND, limite a la taille maximale),
      textes venus du reseau nettoyes avant le journal ; les noms de
      dossiers d'IMAP ne deviennent jamais des noms de fichiers (Fnnn).

  Limites : ni STARTTLS ni SMTPS/POP3S/IMAPS : TLS32.DLL d'OS2-Zero n'a
  que le cote client et une seule connexion a la fois ; les mots de
  passe passent donc en clair sur le reseau (comme pour le Serveur FTP) :
  reserver le serveur au reseau local ou a un tunnel chiffre (VPN).
  APOP (POP3) et CRAM-MD5 demandent que le serveur connaisse le mot de
  passe en clair : ils sont refuses, les mots de passe n'etant gardes
  que haches. Le relais sortant passe par un serveur SMTP intermediaire
  (smarthost) qui accepte OS2-Zero sans identification (pas de recherche
  MX dans le DNS) ; un message qu'il refuse, ou qu'il n'a pas pris apres
  48 essais (un jour), revient a l'expediteur local en avis de non-
  remise ; Serveur -> Envoyer la file d'attente refait un essai tout de
  suite. 2500 messages par dossier, 64 dossiers par compte, 64
  comptes ; messages de 2 Go au plus ; IMAP : pas de MULTIAPPEND ni
  de SORT/THREAD, les parties message/rfc822 sont decrites comme
  application/octet-stream dans BODYSTRUCTURE.

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre) : fpc -Mtp -O1 -omailsrv APPS/MAILSRV.PAS ;
  ./mailsrv /SMTP:2525 /SUBMISSION:2587 /POP2:2109 /POP3:2110 /IMAP:2143
  (reglages dans ./maildata ou $MAILSRV_DIR). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  MaxUsers = 64;
  MaxCli = 12;                { clients en meme temps (slot 12 : relais) }
  MaxSlot = 13;
  MaxMsg = 2500;              { messages par dossier }
  MaxFold = 64;               { dossiers par compte }
  MaxRcpt = 32;
  MaxIpTrack = 32;
  MaxRng = 256;               { intervalles d'un ensemble de messages }
  MaxPart = 32;               { parties MIME analysees }
  InSz = 8192;
  OutSz = 16384;
  FbSz = 4096;
  WbSz = 4096;
  Crlf = #13#10;
  PwIter = 20000;             { tours de PBKDF2 des nouveaux mots de passe }
  { services }
  SvSmtp = 0; SvSubm = 1; SvPop2 = 2; SvPop3 = 3; SvImap = 4; SvRelay = 5;
  NSvc = 5;
  { drapeaux d'un message }
  FSeen = 1; FAns = 2; FFlag = 4; FDel = 8; FDraft = 16; FRecent = 32;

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

Const
  DefPort : Array[0..NSvc - 1] Of LongInt = (25, 587, 109, 110, 143);

Var
  DataDir : String[79];
  BoxRoot : String[90];            { DataDir\BOITES }
  CfgPort : Array[0..NSvc - 1] Of LongInt;
  CfgOn : Array[0..NSvc - 1] Of Boolean;
  CfgHost : String[63];            { nom du serveur (EHLO, Received:) }
  CfgDomains : String[200];        { domaines locaux, separes par des virgules }
  CfgMaxKb, CfgMaxCli, CfgIdleMin, CfgMaxFail, CfgLockMin, CfgTries, CfgSmartPort : LongInt;
  CfgLog, CfgAuth25 : Boolean;
  CfgSmart : String[63];           { relais sortant (vide : aucun) }
  CfgPostmaster : String[32];      { compte qui recoit postmaster@ et abuse@ }
  NUsers : LongInt;
  UName : Array[0..MaxUsers - 1] Of String[32];
  UIter : Array[0..MaxUsers - 1] Of LongInt;
  USalt : Array[0..MaxUsers - 1] Of TBlk;
  UHash : Array[0..MaxUsers - 1] Of TB32;
  UQuota : Array[0..MaxUsers - 1] Of LongInt;   { Ko, 0 : sans limite }
  UDir : Array[0..MaxUsers - 1] Of String[8];
  { journal recent (fenetre) }
  LogRing : Array[0..31] Of String[120];
  LogSeq : LongInt;
  { echecs par adresse }
  FailIp, FailN, FailT : Array[0..MaxIpTrack - 1] Of LongInt;

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoStr := S;
End;

Function PathJoin(A, B : String) : String;
Begin
  PathJoin := A + '\' + B;
End;

Procedure MkDirQ(D : String);
Begin
  If Not PIsDir(D) Then Dummy := Ord(PMkDir(D));
End;

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('MAILSRV_DIR');
  If T <> '' Then DataDir := T
  Else
  Begin
    {$IFDEF OS2PC}
    DataDir := 'C:\MAILSRV';
    MkDirQ(DataDir);
    If POpenWrite(DataDir + '\MAILSRV.TMP', 0, H) Then
    Begin
      PClose(H);
      Dummy := Ord(PDelete(DataDir + '\MAILSRV.TMP'));
    End
    Else DataDir := 'D:\MAILSRV';
    {$ELSE}
    DataDir := 'maildata';
    H := 0;
    {$ENDIF}
  End;
  MkDirQ(DataDir);
  BoxRoot := DataDir + '\BOITES';
  MkDirQ(BoxRoot);
  MkDirQ(DataDir + '\FILE');
  MkDirQ(DataDir + '\TEMP');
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
  { les deux fils ecrivent le journal : un second essai attend que l'autre
    fil ait ferme le fichier }
  K := 0;
  While (Not POpenWrite(DataDir + '\MAILSRV.LOG', 1, H)) And (K < 5) Do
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

Function DefHost : String;
Var S : String;
Begin
  S := LoStr(PEnv('HOSTNAME'));
  If S = '' Then S := 'os2-zero';
  If Pos('.', S) = 0 Then S := S + '.os2zero.local';
  DefHost := Copy(S, 1, 63);
End;

Procedure CfgDefaults;
Var K : LongInt;
Begin
  For K := 0 To NSvc - 1 Do
  Begin
    CfgPort[K] := DefPort[K];
    CfgOn[K] := True;
  End;
  CfgHost := DefHost;
  CfgDomains := 'os2zero.local';
  CfgMaxKb := 10240; CfgMaxCli := 8; CfgIdleMin := 15; CfgMaxFail := 5; CfgLockMin := 5; CfgTries := 3;
  CfgLog := True; CfgAuth25 := True; CfgSmart := ''; CfgSmartPort := 25; CfgPostmaster := '';
End;

Const
  SvcKey : Array[0..NSvc - 1] Of String[10] = ('SMTP', 'SUBMISSION', 'POP2', 'POP3', 'IMAP');

Procedure CfgLoad;
Var B : TBuf; K, P, J : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\MAILSRV.CFG', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      P := Pos('=', L);
      If (P > 0) And (L[1] <> ';') Then
      Begin
        Key := UpStr(Trim(Copy(L, 1, P - 1))); V := Trim(Copy(L, P + 1, 255));
        For J := 0 To NSvc - 1 Do
        Begin
          If Key = SvcKey[J] + 'PORT' Then CfgPort[J] := SVal(V, DefPort[J]);
          If Key = SvcKey[J] Then CfgOn[J] := V <> '0';
        End;
        If Key = 'HOSTNAME' Then CfgHost := LoStr(Copy(V, 1, 63))
        Else If Key = 'DOMAINS' Then CfgDomains := LoStr(Copy(V, 1, 200))
        Else If Key = 'MAXMESSAGEKB' Then CfgMaxKb := SVal(V, 10240)
        Else If Key = 'MAXCLIENTS' Then CfgMaxCli := SVal(V, 8)
        Else If Key = 'IDLEMINUTES' Then CfgIdleMin := SVal(V, 15)
        Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
        Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 5)
        Else If Key = 'AUTHTRIES' Then CfgTries := SVal(V, 3)
        Else If Key = 'AUTHON25' Then CfgAuth25 := V <> '0'
        Else If Key = 'SMARTHOST' Then CfgSmart := Copy(V, 1, 63)
        Else If Key = 'SMARTPORT' Then CfgSmartPort := SVal(V, 25)
        Else If Key = 'POSTMASTER' Then CfgPostmaster := LoStr(Copy(V, 1, 32))
        Else If Key = 'LOG' Then CfgLog := V <> '0';
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  For J := 0 To NSvc - 1 Do
    If (CfgPort[J] < 1) Or (CfgPort[J] > 65535) Then CfgPort[J] := DefPort[J];
  If CfgHost = '' Then CfgHost := DefHost;
  If (CfgMaxKb < 16) Or (CfgMaxKb > 1048576) Then CfgMaxKb := 10240;
  If (CfgMaxCli < 1) Or (CfgMaxCli > MaxCli) Then CfgMaxCli := 8;
  If (CfgIdleMin < 0) Or (CfgIdleMin > 1440) Then CfgIdleMin := 15;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 1) Or (CfgLockMin > 1440) Then CfgLockMin := 5;
  If (CfgTries < 1) Or (CfgTries > 10) Then CfgTries := 3;
  If (CfgSmartPort < 1) Or (CfgSmartPort > 65535) Then CfgSmartPort := 25;
End;

Function CfgSave : Boolean;
Var B : TBuf; J : LongInt;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur de courriel d''OS2-Zero (MAILSRV)' + Crlf);
  For J := 0 To NSvc - 1 Do
  Begin
    BufAdd(B, SvcKey[J] + '=' + IStr(Ord(CfgOn[J])) + Crlf);
    BufAdd(B, SvcKey[J] + 'Port=' + IStr(CfgPort[J]) + Crlf);
  End;
  BufAdd(B, 'HostName=' + CfgHost + Crlf);
  BufAdd(B, 'Domains=' + CfgDomains + Crlf);
  BufAdd(B, 'MaxMessageKb=' + IStr(CfgMaxKb) + Crlf);
  BufAdd(B, 'MaxClients=' + IStr(CfgMaxCli) + Crlf);
  BufAdd(B, 'IdleMinutes=' + IStr(CfgIdleMin) + Crlf);
  BufAdd(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufAdd(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufAdd(B, 'AuthTries=' + IStr(CfgTries) + Crlf);
  BufAdd(B, 'AuthOn25=' + IStr(Ord(CfgAuth25)) + Crlf);
  BufAdd(B, 'SmartHost=' + CfgSmart + Crlf);
  BufAdd(B, 'SmartPort=' + IStr(CfgSmartPort) + Crlf);
  BufAdd(B, 'Postmaster=' + CfgPostmaster + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := WriteFileBuf(DataDir + '\MAILSRV.CFG', B.P, B.Len);
  BufFree(B);
End;

{ --- comptes (MAILSRV.USR : nom:tours:sel:PBKDF2:quota:dossier, en
  hexadecimal pour le sel et le hachage) --- }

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
  S := LoStr(S);
  For K := 0 To NUsers - 1 Do If UName[K] = S Then UserFind := K;
End;

{ champ N (1...) d'une ligne separee par des : }
Function Field(L : String; N : LongInt) : String;
Var K, P : LongInt;
Begin
  For K := 1 To N - 1 Do
  Begin
    P := Pos(':', L);
    If P = 0 Then
    Begin
      Field := '';
      Exit;
    End;
    Delete(L, 1, P);
  End;
  P := Pos(':', L);
  If P > 0 Then L := Copy(L, 1, P - 1);
  Field := L;
End;

Procedure UsersLoad;
Var B : TBuf; K, It : LongInt; L, Nm, Sa, Ha, Di : String;
Begin
  NUsers := 0;
  If Not ReadFileBuf(DataDir + '\MAILSRV.USR', B, 65536) Then Exit;
  L := '';
  For K := 0 To B.Len Do
    If (K = B.Len) Or (B.P^[K] = 10) Then
    Begin
      L := Trim(L);
      If (L <> '') And (L[1] <> ';') And (NUsers < MaxUsers) Then
      Begin
        Nm := LoStr(Field(L, 1)); It := SVal(Field(L, 2), 0); Sa := Field(L, 3); Ha := Field(L, 4);
        Di := UpStr(Field(L, 6));
        If (Nm <> '') And (Length(Nm) <= 32) And (It >= 1000) And (It <= 10000000) And (Length(Sa) = 32) And
           (Length(Ha) = 64) And (Di <> '') And (Length(Di) <= 8) And (UserFind(Nm) < 0) Then
          If HexTo(Sa, 1, @USalt[NUsers], 16) And HexTo(Ha, 1, @UHash[NUsers], 32) Then
          Begin
            UName[NUsers] := Nm;
            UIter[NUsers] := It;
            UQuota[NUsers] := SVal(Field(L, 5), 0);
            UDir[NUsers] := Di;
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
  BufAdd(B, '; comptes du Serveur de courriel : nom:tours:sel:PBKDF2-HMAC-SHA-256:quota (Ko):dossier' + Crlf);
  For K := 0 To NUsers - 1 Do
    BufAdd(B, UName[K] + ':' + IStr(UIter[K]) + ':' + HexOf(@USalt[K], 16) + ':' + HexOf(@UHash[K], 32) + ':' +
           IStr(UQuota[K]) + ':' + UDir[K] + Crlf);
  UsersSave := WriteFileBuf(DataDir + '\MAILSRV.USR', B.P, B.Len);
  BufFree(B);
End;

{ nom : 1 a 32 caracteres, lettres non accentuees, chiffres, . _ - ;
  commence par une lettre ou un chiffre (partie locale de l'adresse) }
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

Function DirUsed(D : String) : Boolean;
Var K : LongInt;
Begin
  DirUsed := PIsDir(BoxRoot + '\' + D);
  For K := 0 To NUsers - 1 Do If UDir[K] = D Then DirUsed := True;
End;

{ dossier (8.3) d'un nouveau compte : le nom, sans les points, en
  majuscules ; un dossier deja pris (ou reste d'un ancien compte) donne
  NOM01, NOM02... : un compte recree ne retrouve jamais le courrier d'un
  autre }
Function NewDir(Nm : String) : String;
Var K : LongInt; B, D : String;
Begin
  B := '';
  For K := 1 To Length(Nm) Do
    If Nm[K] In ['A'..'Z', 'a'..'z', '0'..'9', '_', '-'] Then B := B + UpCase(Nm[K]);
  If B = '' Then B := 'U';
  D := Copy(B, 1, 8);
  If Not DirUsed(D) Then
  Begin
    NewDir := D;
    Exit;
  End;
  For K := 1 To 99 Do
  Begin
    D := Copy(B, 1, 6) + Pad2(K);
    If Not DirUsed(D) Then
    Begin
      NewDir := D;
      Exit;
    End;
  End;
  NewDir := '';
End;

{ creer ou changer un compte ; Pw vide : garder le mot de passe (compte
  existant) ; rend '' ou la raison du refus }
Function UserSet(Nm, Pw : String; Quota : LongInt) : String;
Var K : LongInt; S, D : String; Salt : TBlk; H : TB32;
Begin
  UserSet := '';
  Nm := LoStr(Trim(Nm));
  If Not UserNameOk(Nm) Then
  Begin
    UserSet := 'Nom de compte invalide : 1 '#133' 32 caract'#138'res, lettres sans accents, chiffres, . _ -';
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
  If (Quota < 0) Or (Quota > 4000000) Then
  Begin
    UserSet := 'Quota invalide (Ko, 0 : sans limite).';
    Exit;
  End;
  If (K < 0) And (NUsers >= MaxUsers) Then
  Begin
    UserSet := 'Trop de comptes (' + IStr(MaxUsers) + ' au plus).';
    Exit;
  End;
  D := '';
  If K < 0 Then
  Begin
    D := NewDir(Nm);
    If D = '' Then
    Begin
      UserSet := 'Impossible de choisir un dossier pour ce compte.';
      Exit;
    End;
    MkDirQ(BoxRoot + '\' + D);
    MkDirQ(BoxRoot + '\' + D + '\INBOX');
    If Not PIsDir(BoxRoot + '\' + D + '\INBOX') Then
    Begin
      UserSet := 'Impossible de cr'#130'er ' + BoxRoot + '\' + D + '.';
      Exit;
    End;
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
    UDir[K] := D;
    Inc(NUsers);
  End;
  UName[K] := Nm;
  If Pw <> '' Then
  Begin
    UIter[K] := PwIter; USalt[K] := Salt; UHash[K] := H;
  End;
  UQuota[K] := Quota;
  Unlock;
  FillChar(H, SizeOf(H), 0);
  If Not UsersSave Then UserSet := 'Impossible d''enregistrer ' + DataDir + '\MAILSRV.USR.'
  Else LogMsg('Compte ' + Nm + ' enregistr'#130' (bo'#140'tes ' + BoxRoot + '\' + UDir[K] + ').');
End;

Function UserDel(Nm : String) : Boolean;
Var K, J : LongInt;
Begin
  UserDel := False;
  Nm := LoStr(Trim(Nm));
  Lock;
  K := UserFind(Nm);
  If K >= 0 Then
  Begin
    For J := K To NUsers - 2 Do
    Begin
      UName[J] := UName[J + 1]; UIter[J] := UIter[J + 1]; USalt[J] := USalt[J + 1]; UHash[J] := UHash[J + 1];
      UQuota[J] := UQuota[J + 1]; UDir[J] := UDir[J + 1];
    End;
    Dec(NUsers);
  End;
  Unlock;
  If K < 0 Then Exit;
  UserDel := UsersSave;
  LogMsg('Compte ' + Nm + ' supprim'#130' (ses messages restent sur le disque).');
End;

{ verifier un mot de passe ; un nom inconnu coute le meme calcul ; rend
  Vrai et le nom exact et le dossier du compte }
Function UserCheck(Nm, Pw : String; Var Exact, Dir : String) : Boolean;
Var K, It : LongInt; T, Ref : TB32; Salt : TBlk; Known : Boolean;
Begin
  UserCheck := False;
  Nm := LoStr(Nm);
  { nom@domaine : la partie locale seulement }
  If Pos('@', Nm) > 0 Then Nm := Copy(Nm, 1, Pos('@', Nm) - 1);
  Lock;
  K := UserFind(Nm);
  Known := K >= 0;
  If Known Then
  Begin
    Salt := USalt[K]; Ref := UHash[K]; It := UIter[K]; Exact := UName[K]; Dir := UDir[K];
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
  If Known And SameBytes(@T, @Ref, 32) Then UserCheck := True;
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

{ --- domaines et adresses --- }

{ domaine local : un des domaines regles, le nom du serveur, localhost }
Function LocalDomain(D : String) : Boolean;
Var S, T : String; K : LongInt;
Begin
  D := LoStr(Trim(D));
  LocalDomain := (D = CfgHost) Or (D = 'localhost');
  S := CfgDomains + ',';
  T := '';
  For K := 1 To Length(S) Do
    If (S[K] = ',') Or (S[K] = ' ') Or (S[K] = ';') Then
    Begin
      If (T <> '') And (T = D) Then LocalDomain := True;
      T := '';
    End
    Else T := T + S[K];
End;

{ premier domaine local (adresses des avis) }
Function FirstDomain : String;
Var S : String; K : LongInt;
Begin
  S := Trim(CfgDomains);
  K := 1;
  While (K <= Length(S)) And Not (S[K] In [',', ' ', ';']) Do Inc(K);
  S := Copy(S, 1, K - 1);
  If S = '' Then S := CfgHost;
  FirstDomain := S;
End;

{ partie locale -> compte (-1 : inconnu) ; nom+suite est livre a nom ;
  postmaster et abuse vont au compte Postmaster (ou au premier compte) }
Function LocalUser(Lp : String) : LongInt;
Var K : LongInt;
Begin
  Lp := LoStr(Lp);
  If Pos('+', Lp) > 1 Then Lp := Copy(Lp, 1, Pos('+', Lp) - 1);
  K := UserFind(Lp);
  If (K < 0) And ((Lp = 'postmaster') Or (Lp = 'abuse')) Then
  Begin
    K := UserFind(CfgPostmaster);
    If (K < 0) And (NUsers > 0) Then K := 0;
  End;
  LocalUser := K;
End;

{ ==================================================================== }
{ Boites aux lettres : dossiers, index, messages (fil du serveur, ou     }
{ ligne de commande ; tampons statiques)                                }
{ ==================================================================== }

Var
  IxN, IxValid, IxNext : LongInt;
  IxUid, IxFlg, IxSize, IxDate : Array[0..MaxMsg - 1] Of LongInt;
  IxRaw : Array[0..16 * MaxMsg + 15] Of Byte;
  GenCtr : LongInt;                { chaque IdxSave l'augmente }
  FoN : LongInt;
  FoDir : Array[0..MaxFold - 1] Of String[8];
  FoSub : Array[0..MaxFold - 1] Of Boolean;
  FoName : Array[0..MaxFold - 1] Of String[100];
  FoRaw : Array[0..12287] Of Byte;
  CopyBuf : Array[0..8191] Of Byte;
  SumRaw : Array[0..4095] Of Byte;

Function Get32(P : PBytes; O : LongInt) : LongInt;
Begin
  Get32 := P^[O] Or (P^[O + 1] Shl 8) Or (P^[O + 2] Shl 16) Or (P^[O + 3] Shl 24);
End;

Procedure Put32(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255; P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexB(V Shr 24) + HexB(V Shr 16) + HexB(V Shr 8) + HexB(V);
End;

Function MsgFile(FPath : String; Uid : LongInt) : String;
Begin
  MsgFile := FPath + '\' + Hex8(Uid) + '.EML';
End;

Function FileSize(Name : String) : LongInt;
Var Sz, Mt : LongInt; D : Boolean;
Begin
  If PInfo(Name, Sz, Mt, D) And Not D Then FileSize := Sz Else FileSize := -1;
End;

{ lire tout un petit fichier dans un tampon statique ; -1 : absent }
Function ReadSmall(Name : String; P : PBytes; Max : LongInt) : LongInt;
Var H, N, T : LongInt;
Begin
  ReadSmall := -1;
  If Not POpenRead(Name, H) Then Exit;
  T := 0;
  Repeat
    N := PRead(H, @P^[T], Max - T);
    If N > 0 Then T := T + N;
  Until (N <= 0) Or (T >= Max);
  PClose(H);
  ReadSmall := T;
End;

Function WriteSmall(Name : String; P : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  WriteSmall := False;
  If Not POpenWrite(Name, 0, H) Then Exit;
  WriteSmall := (N = 0) Or (PWrite(H, P, N) = N);
  PClose(H);
End;

Function IdxSave(FPath : String) : Boolean;
Var K : LongInt;
Begin
  IxRaw[0] := Ord('M'); IxRaw[1] := Ord('I'); IxRaw[2] := Ord('X'); IxRaw[3] := Ord('1');
  Put32(@IxRaw, 4, IxValid); Put32(@IxRaw, 8, IxNext); Put32(@IxRaw, 12, IxN);
  For K := 0 To IxN - 1 Do
  Begin
    Put32(@IxRaw, 16 + K * 16, IxUid[K]); Put32(@IxRaw, 20 + K * 16, IxFlg[K]);
    Put32(@IxRaw, 24 + K * 16, IxSize[K]); Put32(@IxRaw, 28 + K * 16, IxDate[K]);
  End;
  IdxSave := WriteSmall(FPath + '\INDEX.DAT', @IxRaw, 16 + IxN * 16);
  Inc(GenCtr);
End;

{ index d'un dossier ; absent : dossier vide, nouvel UIDVALIDITY }
Function IdxLoad(FPath : String) : Boolean;
Var N, K : LongInt;
Begin
  IdxLoad := True;
  IxN := 0; IxNext := 1;
  N := ReadSmall(FPath + '\INDEX.DAT', @IxRaw, SizeOf(IxRaw));
  If (N >= 16) And (IxRaw[0] = Ord('M')) And (IxRaw[1] = Ord('I')) And (IxRaw[2] = Ord('X')) And
     (IxRaw[3] = Ord('1')) Then
  Begin
    IxValid := Get32(@IxRaw, 4); IxNext := Get32(@IxRaw, 8); IxN := Get32(@IxRaw, 12);
    If (IxN < 0) Or (IxN > MaxMsg) Or (16 + IxN * 16 > N) Then IxN := (N - 16) Div 16;
    For K := 0 To IxN - 1 Do
    Begin
      IxUid[K] := Get32(@IxRaw, 16 + K * 16); IxFlg[K] := Get32(@IxRaw, 20 + K * 16);
      IxSize[K] := Get32(@IxRaw, 24 + K * 16); IxDate[K] := Get32(@IxRaw, 28 + K * 16);
      If IxUid[K] >= IxNext Then IxNext := IxUid[K] + 1;
    End;
  End
  Else
  Begin
    IxValid := NowUnix;
    If IxValid <= 0 Then IxValid := 1;
    IdxLoad := N < 0;
    { nouveau dossier : l'index est ecrit tout de suite (UIDVALIDITY stable) }
    If (N < 0) And PIsDir(FPath) Then Dummy := Ord(IdxSave(FPath));
  End;
End;

{ rang d'un UID dans l'index (recherche dichotomique) ; -1 : absent }
Function IdxFind(Uid : LongInt) : LongInt;
Var A, B, M : LongInt;
Begin
  IdxFind := -1;
  A := 0; B := IxN - 1;
  While A <= B Do
  Begin
    M := (A + B) Div 2;
    If IxUid[M] = Uid Then
    Begin
      IdxFind := M;
      Exit;
    End;
    If IxUid[M] < Uid Then A := M + 1 Else B := M - 1;
  End;
End;

Function FileCopy(Src, Dst : String) : Boolean;
Var Hi, Ho, N : LongInt; Ok : Boolean;
Begin
  FileCopy := False;
  If Not POpenRead(Src, Hi) Then Exit;
  If Not POpenWrite(Dst, 0, Ho) Then
  Begin
    PClose(Hi);
    Exit;
  End;
  Ok := True;
  Repeat
    N := PRead(Hi, @CopyBuf, SizeOf(CopyBuf));
    If N > 0 Then
      If PWrite(Ho, @CopyBuf, N) <> N Then Ok := False;
  Until (N <= 0) Or Not Ok;
  PClose(Hi); PClose(Ho);
  If Not Ok Then Dummy := Ord(PDelete(Dst));
  FileCopy := Ok And (N = 0);
End;

{ ajouter le fichier Src au dossier FPath ; rend l'UID (0 : echec) }
Function Deliver(FPath, Src : String; Flags, Date : LongInt) : LongInt;
Var Uid, Sz : LongInt;
Begin
  Deliver := 0;
  MkDirQ(FPath);
  If Not IdxLoad(FPath) Then Exit;
  If IxN >= MaxMsg Then Exit;
  Uid := IxNext;
  Sz := FileSize(Src);
  If Sz < 0 Then Exit;
  If Not FileCopy(Src, MsgFile(FPath, Uid)) Then Exit;
  IxUid[IxN] := Uid; IxFlg[IxN] := Flags; IxSize[IxN] := Sz; IxDate[IxN] := Date;
  Inc(IxN);
  IxNext := Uid + 1;
  If IdxSave(FPath) Then Deliver := Uid
  Else Dummy := Ord(PDelete(MsgFile(FPath, Uid)));
End;

{ --- dossiers d'un compte (DOSSIERS.LST : Fnnn|1|nom) --- }

Procedure FoLoad(APath : String);
Var N, K, P, Q : LongInt; L, D : String;
Begin
  FoN := 1;
  FoDir[0] := 'INBOX'; FoName[0] := 'INBOX'; FoSub[0] := True;
  N := ReadSmall(APath + '\DOSSIERS.LST', @FoRaw, SizeOf(FoRaw));
  L := '';
  For K := 0 To N Do
    If (K = N) Or (FoRaw[K] = 10) Then
    Begin
      P := Pos('|', L);
      If (P > 1) And (P <= 9) And (FoN < MaxFold) Then
      Begin
        D := UpStr(Copy(L, 1, P - 1));
        Delete(L, 1, P);
        Q := Pos('|', L);
        If (Q = 2) And (Length(L) > 2) Then
        Begin
          FoDir[FoN] := D; FoSub[FoN] := L[1] = '1'; FoName[FoN] := Copy(L, 3, 100);
          Inc(FoN);
        End;
      End;
      L := '';
    End
    Else If (FoRaw[K] <> 13) And (Length(L) < 250) Then L := L + Chr(FoRaw[K]);
End;

Function FoSave(APath : String) : Boolean;
Var K, N, J : LongInt; L : String;
Begin
  N := 0;
  For K := 1 To FoN - 1 Do
  Begin
    L := FoDir[K] + '|' + IStr(Ord(FoSub[K])) + '|' + FoName[K] + Crlf;
    For J := 1 To Length(L) Do
    Begin
      FoRaw[N] := Ord(L[J]);
      Inc(N);
    End;
  End;
  FoSave := WriteSmall(APath + '\DOSSIERS.LST', @FoRaw, N);
End;

{ INBOX ne tient pas compte de la casse ; les autres noms, si }
Function FoFind(Nm : String) : LongInt;
Var K : LongInt;
Begin
  FoFind := -1;
  If UpStr(Nm) = 'INBOX' Then
  Begin
    FoFind := 0;
    Exit;
  End;
  For K := 1 To FoN - 1 Do If FoName[K] = Nm Then FoFind := K;
End;

{ nom de dossier d'IMAP : 1 a 100 caracteres imprimables, sans * % | ni
  / au debut ou a la fin ni // }
Function FoNameOk(Nm : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(Nm) >= 1) And (Length(Nm) <= 100);
  For K := 1 To Length(Nm) Do
    If (Ord(Nm[K]) < 32) Or (Ord(Nm[K]) > 126) Or (Nm[K] In ['*', '%', '|']) Then Ok := False;
  If Ok Then Ok := (Nm[1] <> '/') And (Nm[Length(Nm)] <> '/') And (Pos('//', Nm) = 0);
  FoNameOk := Ok;
End;

{ nouveau dossier (Fnnn) ; rend son rang (-1 : echec) }
Function FoAdd(APath, Nm : String) : LongInt;
Var K, J : LongInt; D : String; Used : Boolean;
Begin
  FoAdd := -1;
  If FoN >= MaxFold Then Exit;
  D := '';
  For K := 1 To 999 Do
    If D = '' Then
    Begin
      D := 'F' + Pad2(K Div 10) + IStr(K Mod 10);
      Used := PIsDir(APath + '\' + D);
      For J := 1 To FoN - 1 Do If FoDir[J] = D Then Used := True;
      If Used Then D := '';
    End;
  If D = '' Then Exit;
  If Not PMkDir(APath + '\' + D) Then Exit;
  FoDir[FoN] := D; FoName[FoN] := Nm; FoSub[FoN] := True;
  Inc(FoN);
  If FoSave(APath) Then FoAdd := FoN - 1;
End;

{ vider et retirer le dossier d'un dossier d'IMAP }
Procedure PurgeDir(D : String);
Var F : TFind; Nm : String; Sz, Mt : LongInt; Dir : Boolean;
Begin
  If PFindOpen(F, D) Then
  Begin
    While PFindNext(F, Nm, Sz, Mt, Dir) Do
      If Not Dir Then Dummy := Ord(PDelete(D + '\' + Nm));
    PFindClose(F);
  End;
  Dummy := Ord(PRmDir(D));
End;

{ octets et messages de tous les dossiers d'un compte (index seulement ;
  tampon protege par le verrou : la fenetre l'appelle aussi) }
Function AcctBytes(APath : String; Var Msgs : LongInt) : LongInt;
Var F : TFind; Nm : String; Sz, Mt, H, N, K, T, Cnt : LongInt; Dir : Boolean;
Begin
  T := 0; Msgs := 0;
  Lock;
  If PFindOpen(F, APath) Then
  Begin
    While PFindNext(F, Nm, Sz, Mt, Dir) Do
      If Dir And POpenRead(APath + '\' + Nm + '\INDEX.DAT', H) Then
      Begin
        N := PRead(H, @SumRaw, 16);
        If (N = 16) And (SumRaw[0] = Ord('M')) Then
        Begin
          Cnt := Get32(@SumRaw, 12);
          Msgs := Msgs + Cnt;
          Repeat
            N := PRead(H, @SumRaw, SizeOf(SumRaw));
            K := 0;
            While K + 16 <= N Do
            Begin
              T := T + Get32(@SumRaw, K + 8);
              K := K + 16;
            End;
          Until N < SizeOf(SumRaw);
        End;
        PClose(H);
      End;
    PFindClose(F);
  End;
  Unlock;
  AcctBytes := T;
End;

{ le message de Sz octets depasse-t-il le quota du compte Nm ? }
Function OverQuota(Nm : String; Sz : LongInt) : Boolean;
Var K, Q, M : LongInt; D : String;
Begin
  OverQuota := False;
  Lock;
  K := UserFind(Nm);
  If K >= 0 Then
  Begin
    Q := UQuota[K]; D := UDir[K];
  End
  Else Q := 0;
  Unlock;
  If Q <= 0 Then Exit;
  OverQuota := (AcctBytes(BoxRoot + '\' + D, M) Div 1024) + (Sz Div 1024) >= Q;
End;

{ ==================================================================== }
{ Textes : Base64, dates, adresses                                      }
{ ==================================================================== }

Const
  B64 : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  MonN : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov',
    'Dec');
  DayN : Array[0..6] Of String[3] = ('Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat');

Function B64Enc(S : String) : String;
Var R : String; K, V, N : LongInt;
Begin
  R := ''; K := 1;
  While K <= Length(S) Do
  Begin
    N := MinI(3, Length(S) - K + 1);
    V := Ord(S[K]) Shl 16;
    If N > 1 Then V := V Or (Ord(S[K + 1]) Shl 8);
    If N > 2 Then V := V Or Ord(S[K + 2]);
    R := R + B64[((V Shr 18) And 63) + 1] + B64[((V Shr 12) And 63) + 1];
    If N > 1 Then R := R + B64[((V Shr 6) And 63) + 1] Else R := R + '=';
    If N > 2 Then R := R + B64[(V And 63) + 1] Else R := R + '=';
    K := K + 3;
  End;
  B64Enc := R;
End;

{ ajouter un octet a une chaine, par son indice (sans concatener Chr) }
Procedure AddByte(Var R : String; B : LongInt);
Begin
  If Length(R) >= 255 Then Exit;
  R := R + ' ';
  R[Length(R)] := Chr(B And 255);
End;

{ valeur d'un caractere de Base64 (-1 : autre) }
Function B64Val(Ch : Char) : LongInt;
Begin
  If (Ch >= 'A') And (Ch <= 'Z') Then B64Val := Ord(Ch) - 65
  Else If (Ch >= 'a') And (Ch <= 'z') Then B64Val := Ord(Ch) - 97 + 26
  Else If (Ch >= '0') And (Ch <= '9') Then B64Val := Ord(Ch) - 48 + 52
  Else If Ch = '+' Then B64Val := 62
  Else If Ch = '/' Then B64Val := 63
  Else B64Val := -1;
End;

{ Faux si le texte n'est pas du Base64 }
Function B64Dec(S : String; Var R : String) : Boolean;
Var K, V, N, C : LongInt; Done : Boolean;
Begin
  B64Dec := False;
  R := ''; V := 0; N := 0; K := 1; Done := False;
  While (K <= Length(S)) And Not Done Do
  Begin
    If S[K] = '=' Then Done := True
    Else If (S[K] <> ' ') And (S[K] <> #9) Then
    Begin
      C := B64Val(S[K]);
      If C < 0 Then Exit;
      V := (V Shl 6) Or C;
      Inc(N);
      If N = 4 Then
      Begin
        AddByte(R, V Shr 16); AddByte(R, V Shr 8); AddByte(R, V);
        N := 0; V := 0;
      End;
    End;
    Inc(K);
  End;
  If N = 1 Then Exit;
  If N = 2 Then AddByte(R, V Shr 4);
  If N = 3 Then
  Begin
    AddByte(R, V Shr 10); AddByte(R, V Shr 2);
  End;
  B64Dec := True;
End;

{ date de l'en-tete (RFC 5322) : Sat, 02 Jan 2027 14:05:00 +0000 }
Function MailDate(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S);
  MailDate := DayN[((T Div 86400) + 4) Mod 7] + ', ' + Pad2(D) + ' ' + MonN[Mo] + ' ' + IStr(Y) + ' ' + Pad2(H) +
              ':' + Pad2(Mi) + ':' + Pad2(S) + ' +0000';
End;

{ date d'IMAP (INTERNALDATE) : 02-Jan-2027 14:05:00 +0000 }
Function ImapDate(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  UnixSplit(T, Y, Mo, D, H, Mi, S);
  ImapDate := Pad2(D) + '-' + MonN[Mo] + '-' + IStr(Y) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + ' +0000';
End;

{ jj-Mmm-aaaa [hh:mm:ss +zzzz] -> secondes Unix ; -1 : invalide }
Function ParseImapDate(S : String) : LongInt;
Var D, Mo, Y, K, H, Mi, Sc, Z : LongInt; T : String;
Begin
  ParseImapDate := -1;
  S := Trim(S);
  K := Pos('-', S);
  If K = 0 Then Exit;
  D := SVal(Copy(S, 1, K - 1), -1);
  Delete(S, 1, K);
  T := UpStr(Copy(S, 1, 3));
  Mo := 0;
  For K := 1 To 12 Do If UpStr(MonN[K]) = T Then Mo := K;
  If (Mo = 0) Or (Length(S) < 8) Or (S[4] <> '-') Then Exit;
  Y := SVal(Copy(S, 5, 4), -1);
  If (D < 1) Or (D > 31) Or (Y < 1970) Or (Y > 2100) Then Exit;
  H := 0; Mi := 0; Sc := 0; Z := 0;
  S := Trim(Copy(S, 9, 255));
  If (Length(S) >= 8) And (S[3] = ':') And (S[6] = ':') Then
  Begin
    H := SVal(Copy(S, 1, 2), 0); Mi := SVal(Copy(S, 4, 2), 0); Sc := SVal(Copy(S, 7, 2), 0);
    S := Trim(Copy(S, 9, 255));
    If (Length(S) = 5) And (S[1] In ['+', '-']) Then
    Begin
      Z := SVal(Copy(S, 2, 2), 0) * 3600 + SVal(Copy(S, 4, 2), 0) * 60;
      If S[1] = '-' Then Z := -Z;
    End;
  End;
  ParseImapDate := UnixTime(Y, Mo, D, H, Mi, Sc) - Z;
End;

{ adresse d'un chemin SMTP (<a@b> ou a@b) ; Faux si la syntaxe est
  mauvaise ; <> (expediteur vide) est permis pour MAIL FROM }
Function ParsePath(S : String; Var A : String; EmptyOk : Boolean) : Boolean;
Var K : LongInt;
Begin
  ParsePath := False;
  S := Trim(S);
  If (S <> '') And (S[1] = '<') Then
  Begin
    K := Pos('>', S);
    If K = 0 Then Exit;
    A := Copy(S, 2, K - 2);
  End
  Else
  Begin
    K := Pos(' ', S);
    If K > 0 Then A := Copy(S, 1, K - 1) Else A := S;
  End;
  { route source (@a,@b:x@y) : la route est ignoree (RFC 5321, C) }
  If (A <> '') And (A[1] = '@') And (Pos(':', A) > 0) Then Delete(A, 1, Pos(':', A));
  If A = '' Then
  Begin
    ParsePath := EmptyOk;
    Exit;
  End;
  If (Length(A) > 100) Or (Pos('@', A) < 2) Or (Pos('@', A) = Length(A)) Then Exit;
  For K := 1 To Length(A) Do If (Ord(A[K]) <= 32) Or (A[K] In ['<', '>', '(', ')', ',', ';', '\', '"']) Then Exit;
  ParsePath := True;
End;

Function AddrLocal(A : String) : String;
Begin
  AddrLocal := Copy(A, 1, Pos('@', A) - 1);
End;

Function AddrDomain(A : String) : String;
Begin
  AddrDomain := LoStr(Copy(A, Pos('@', A) + 1, 255));
End;

{ parametre d'une commande MAIL : SIZE=n ; -1 : absent }
Function MailParam(S, Key : String) : String;
Var U : String; K : LongInt;
Begin
  MailParam := '';
  U := UpStr(S);
  K := Pos(' ' + Key + '=', U);
  If K = 0 Then Exit;
  S := Copy(S, K + Length(Key) + 2, 255);
  K := Pos(' ', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  MailParam := S;
End;

{ ==================================================================== }
{ Clients : file de sortie (texte et morceaux de fichiers)              }
{ ==================================================================== }

Const
  { morceaux de la file de sortie }
  PkText = 0; PkFile = 1; PkEnd = 2;
  MaxPc = 8;
  { travaux d'IMAP en plusieurs etapes }
  JbNone = 0; JbFetch = 1;
  { elements de FETCH }
  FiUid = 1; FiFlags = 2; FiDate = 4; FiSize = 8; FiEnv = 16; FiBStr = 32; FiBody = 64;
  { sections de BODY[...] }
  SkFull = 0; SkHeader = 1; SkText = 2; SkMime = 3; SkFields = 4; SkFieldsNot = 5; SkPart = 6;
  MaxSec = 8;

Type
  TPiece = Record
    K, Len, Off : LongInt;
    Dot, Started : Boolean;
    Name : String[120];
  End;

  TSec = Record
    Kind : LongInt;
    Part : String[24];
    Fields : String[200];
    Peek : Boolean;
    POff, PLen : LongInt;          { <origine.longueur> ; -1 : tout }
    Lbl : String[250];             { nom repris dans la reponse }
  End;

  TCli = Record
    Used, Quit, Dead, Idle, Esmtp, HasFrom, DataMode, DOver, DMid, RdOnly, Auth : Boolean;
    Svc, Sock, Ip, T0, LastT, Stage : LongInt;
    InB : Array[0..InSz - 1] Of Byte;
    InN : LongInt;
    OutB : Array[0..OutSz - 1] Of Byte;
    OutH, OutT : LongInt;
    Pc : Array[0..MaxPc - 1] Of TPiece;
    PcN : LongInt;
    FH, FLeft, FbH, FbT, FLast : LongInt;
    FBol : Boolean;
    FBuf : Array[0..FbSz - 1] Of Byte;
    Acct : String[32];
    APath : String[100];
    Fails, WaitT, Cmds : LongInt;
    WaitMsg : String[120];
    AuthStep, AuthMech : LongInt;
    AuthTag : String[40];
    AuthUser : String[64];
    Activity : String[60];
    BytesIn, BytesOut, MsgIn, MsgOut : LongInt;
    { SMTP }
    Helo : String[64];
    MailFrom : String[100];
    NRcpt : LongInt;
    Rcpt : Array[0..MaxRcpt - 1] Of String[100];
    RAcct : Array[0..MaxRcpt - 1] Of String[32];   { compte local ; '' : relais }
    DFile, DSize, DMax : LongInt;
    DName : String[100];
    WBuf : Array[0..WbSz - 1] Of Byte;
    WbN : LongInt;
    { dossier ouvert (POP2, POP3, IMAP) : instantane }
    FPath : String[120];
    FName : String[100];
    SN, SValid, SNext, LastGen, Cur : LongInt;
    SUid, SSize, SDate : Array[0..MaxMsg - 1] Of LongInt;
    SFlg : Array[0..MaxMsg - 1] Of Byte;
    { IMAP }
    CmdB : Array[0..InSz - 1] Of Byte;
    CmdN, LitWant, AppLeft : LongInt;
    AppFlags, AppDate : LongInt;
    AppBox : String[100];
    Tag : String[40];
    IdleT : LongInt;
    Job, JPos : LongInt;
    JUid, JDirty : Boolean;
    JRngN : LongInt;
    JLo, JHi : Array[0..MaxRng - 1] Of LongInt;
    FItems, FSecN : LongInt;
    FSec : Array[0..MaxSec - 1] Of TSec;
    { relais sortant }
    RState, RIdx, RCode, ROk, RT : LongInt;
    RLine : String[120];
    RBase : String[100];           { FILE\Qnnnnnnn (sans extension) }
  End;
  PCli = ^TCli;

Var
  Cli : Array[0..MaxSlot - 1] Of TCli;
  RawBuf : Array[0..2047] Of Byte;
  SrvRun, SrvStop, KickAll, NetOk, QueueKick, QueueForce : Boolean;
  SrvListen : Array[0..NSvc - 1] Of LongInt;
  SvcPort : Array[0..NSvc - 1] Of LongInt;      { ports de cette fois (0 : arrete) }
  SvcUp : Array[0..NSvc - 1] Of Boolean;
  SrvT0 : LongInt;
  SrvMsg : String;
  { statistiques depuis le demarrage du programme }
  StConn : Array[0..NSvc - 1] Of LongInt;
  StLogins, StFail, StRefused, StMaxCli, StMsgIn, StMsgOut, StRelayed, StRelayFail, StBounce, StDenied,
  StKbOut, StKbIn, StBytesOut, StBytesIn, StQueue : LongInt;

Const
  SvcName : Array[0..SvSmtp + 5] Of String[12] = ('SMTP', 'Soumission', 'POP2', 'POP3', 'IMAP', 'Relais');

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
  If C^.Acct = '' Then Who := SvcName[C^.Svc] + ' ' + IpStr(C^.Ip)
  Else Who := SvcName[C^.Svc] + ' ' + C^.Acct + '@' + IpStr(C^.Ip);
End;

{ --- envoi : la file est videe sans bloquer ; Drain rend Vrai si elle
  est vide --- }

Procedure PcPop(C : PCli);
Var K : LongInt;
Begin
  For K := 1 To C^.PcN - 1 Do C^.Pc[K - 1] := C^.Pc[K];
  Dec(C^.PcN);
  If C^.PcN = 0 Then
  Begin
    C^.OutH := 0; C^.OutT := 0;
  End;
End;

Procedure SendBytes(C : PCli; P : PBytes; N : LongInt; Var Sent : LongInt);
Begin
  Sent := 0;
  If N <= 0 Then Exit;
  Sent := PSend(C^.Sock, P, N);
  If Sent < 0 Then
  Begin
    C^.Quit := True;
    C^.Dead := True;
    Sent := 0;
    Exit;
  End;
  C^.BytesOut := C^.BytesOut + Sent;
  CountOut(Sent);
End;

{ remplir FBuf avec le morceau de fichier suivant (points doubles) }
Procedure FileFill(C : PCli; Var P : TPiece);
Var N, K, B : LongInt;
Begin
  C^.FbH := 0; C^.FbT := 0;
  N := MinI(C^.FLeft, 2048);
  If N <= 0 Then Exit;
  If C^.FH >= 0 Then N := PRead(C^.FH, @RawBuf, N) Else N := -1;
  If N <= 0 Then
  Begin
    { fichier plus court que prevu (efface entre-temps) : des espaces,
      pour respecter la longueur annoncee }
    N := MinI(C^.FLeft, 2048);
    For K := 0 To N - 1 Do RawBuf[K] := 32;
  End;
  C^.FLeft := C^.FLeft - N;
  For K := 0 To N - 1 Do
  Begin
    B := RawBuf[K];
    If P.Dot And C^.FBol And (B = 46) Then
    Begin
      C^.FBuf[C^.FbT] := 46;
      Inc(C^.FbT);
    End;
    C^.FBuf[C^.FbT] := B;
    Inc(C^.FbT);
    C^.FBol := B = 10;
    C^.FLast := B;
  End;
End;

Function Drain(C : PCli) : Boolean;
Var N : LongInt; P : ^TPiece;
Begin
  Drain := False;
  While (C^.PcN > 0) And Not C^.Dead Do
  Begin
    P := @C^.Pc[0];
    If P^.K = PkText Then
    Begin
      SendBytes(C, @C^.OutB[C^.OutH], P^.Len, N);
      C^.OutH := C^.OutH + N;
      P^.Len := P^.Len - N;
      If P^.Len > 0 Then Exit;
      PcPop(C);
    End
    Else If P^.K = PkFile Then
    Begin
      If Not P^.Started Then
      Begin
        P^.Started := True;
        C^.FH := -1;
        If POpenRead(P^.Name, C^.FH) Then
        Begin
          If Not PSeek(C^.FH, P^.Off) Then
          Begin
            PClose(C^.FH);
            C^.FH := -1;
          End;
        End
        Else C^.FH := -1;
        C^.FLeft := P^.Len; C^.FbH := 0; C^.FbT := 0; C^.FBol := True;
      End;
      If C^.FbH >= C^.FbT Then FileFill(C, P^);
      If C^.FbH >= C^.FbT Then
      Begin
        If C^.FH >= 0 Then PClose(C^.FH);
        C^.FH := -1;
        PcPop(C);
      End
      Else
      Begin
        SendBytes(C, @C^.FBuf[C^.FbH], C^.FbT - C^.FbH, N);
        C^.FbH := C^.FbH + N;
        If C^.FbH < C^.FbT Then Exit;
      End;
    End
    Else
    Begin
      { fin d'un message de POP3 : CR LF s'il manque, puis . seul }
      If Not P^.Started Then
      Begin
        P^.Started := True;
        C^.FbH := 0; C^.FbT := 0;
        If C^.FLast <> 10 Then
        Begin
          C^.FBuf[0] := 13; C^.FBuf[1] := 10; C^.FbT := 2;
        End;
        C^.FBuf[C^.FbT] := 46; C^.FBuf[C^.FbT + 1] := 13; C^.FBuf[C^.FbT + 2] := 10;
        C^.FbT := C^.FbT + 3;
      End;
      SendBytes(C, @C^.FBuf[C^.FbH], C^.FbT - C^.FbH, N);
      C^.FbH := C^.FbH + N;
      If C^.FbH < C^.FbT Then Exit;
      C^.FbH := 0; C^.FbT := 0;
      PcPop(C);
    End;
  End;
  Drain := C^.PcN = 0;
End;

{ vider la file en attendant (30 s au plus) : seulement quand une reponse
  ne tient pas dans le tampon }
Procedure DrainBlock(C : PCli; Need : LongInt);
Var T : LongInt;
Begin
  T := PTicks;
  While Not C^.Dead Do
  Begin
    Dummy := Ord(Drain(C));
    If (C^.PcN = 0) Or ((C^.PcN < MaxPc - 1) And (OutSz - C^.OutT + C^.OutH >= Need)) Then Exit;
    If PTicks - T > 30000 Then
    Begin
      C^.Quit := True;
      C^.Dead := True;
      Break;
    End;
    Dummy := Ord(PWaitWr(C^.Sock, 200));
  End;
  C^.PcN := 0; C^.OutH := 0; C^.OutT := 0;
End;

Function OutFree(C : PCli) : LongInt;
Begin
  OutFree := OutSz - (C^.OutT - C^.OutH);
End;

Procedure EmitB(C : PCli; P : PBytes; N : LongInt);
Var M : LongInt;
Begin
  While (N > 0) And Not C^.Dead Do
  Begin
    If C^.OutT + N > OutSz Then
    Begin
      { tasser le tampon }
      If C^.OutH > 0 Then
      Begin
        For M := C^.OutH To C^.OutT - 1 Do C^.OutB[M - C^.OutH] := C^.OutB[M];
        C^.OutT := C^.OutT - C^.OutH; C^.OutH := 0;
      End;
      If C^.OutT + N > OutSz Then DrainBlock(C, MinI(N, OutSz Div 2));
      If C^.Dead Then Exit;
    End;
    If (C^.PcN = MaxPc) And (C^.Pc[C^.PcN - 1].K <> PkText) Then DrainBlock(C, 0);
    If C^.Dead Then Exit;
    M := MinI(N, OutSz - C^.OutT);
    Move(P^[0], C^.OutB[C^.OutT], M);
    C^.OutT := C^.OutT + M;
    If (C^.PcN > 0) And (C^.Pc[C^.PcN - 1].K = PkText) Then C^.Pc[C^.PcN - 1].Len := C^.Pc[C^.PcN - 1].Len + M
    Else
    Begin
      C^.Pc[C^.PcN].K := PkText; C^.Pc[C^.PcN].Len := M; C^.Pc[C^.PcN].Started := False;
      Inc(C^.PcN);
    End;
    P := @P^[M];
    N := N - M;
  End;
End;

Procedure Emit(C : PCli; S : String);
Begin
  If S <> '' Then EmitB(C, @S[1], Length(S));
End;

Procedure EmitLn(C : PCli; S : String);
Begin
  Emit(C, S + Crlf);
End;

{ morceau de fichier (Dot : points doubles de POP3 et SMTP) }
Procedure EmitFile(C : PCli; FName_ : String; AOff, ALen : LongInt; ADot : Boolean);
Begin
  If C^.Dead Or (ALen <= 0) Then Exit;
  If C^.PcN >= MaxPc Then DrainBlock(C, 0);
  If C^.Dead Then Exit;
  C^.Pc[C^.PcN].K := PkFile; C^.Pc[C^.PcN].Off := AOff; C^.Pc[C^.PcN].Len := ALen;
  C^.Pc[C^.PcN].Dot := ADot; C^.Pc[C^.PcN].Started := False; C^.Pc[C^.PcN].Name := FName_;
  Inc(C^.PcN);
End;

Procedure EmitEnd(C : PCli);
Begin
  If C^.Dead Then Exit;
  If C^.PcN >= MaxPc Then DrainBlock(C, 0);
  If C^.Dead Then Exit;
  C^.Pc[C^.PcN].K := PkEnd; C^.Pc[C^.PcN].Started := False;
  Inc(C^.PcN);
End;

{ --- fin des connexions --- }

Function TempName(C : PCli) : String;
Var K : LongInt;
Begin
  K := 0;
  While (K < MaxSlot) And (@Cli[K] <> C) Do Inc(K);
  TempName := DataDir + '\TEMP\IN' + Pad2(K) + '.TMP';
End;

Procedure WFlush(C : PCli);
Begin
  If (C^.WbN > 0) And (C^.DFile >= 0) Then
    If PWrite(C^.DFile, @C^.WBuf, C^.WbN) <> C^.WbN Then C^.DOver := True;
  C^.WbN := 0;
End;

Procedure WAdd(C : PCli; P : PBytes; N : LongInt);
Var M : LongInt;
Begin
  While N > 0 Do
  Begin
    If C^.WbN = WbSz Then WFlush(C);
    M := MinI(N, WbSz - C^.WbN);
    Move(P^[0], C^.WBuf[C^.WbN], M);
    C^.WbN := C^.WbN + M;
    P := @P^[M];
    N := N - M;
  End;
End;

Procedure WStr(C : PCli; S : String);
Begin
  If S <> '' Then WAdd(C, @S[1], Length(S));
End;

Procedure TempClose(C : PCli; Del : Boolean);
Begin
  If C^.DFile >= 0 Then
  Begin
    WFlush(C);
    PClose(C^.DFile);
  End;
  C^.DFile := -1; C^.WbN := 0;
  If Del And (C^.DName <> '') Then Dummy := Ord(PDelete(C^.DName));
  If Del Then C^.DName := '';
End;

Procedure CliClose(C : PCli; Why : String);
Begin
  If Not C^.Used Then Exit;
  Dummy := Ord(Drain(C));
  If C^.FH >= 0 Then PClose(C^.FH);
  C^.FH := -1;
  TempClose(C, True);
  If C^.Sock >= 0 Then PSockClose(C^.Sock);
  C^.Sock := -1;
  If C^.Svc <> SvRelay Then
    LogMsg(Who(C) + ' : fin de la connexion (' + Why + ', ' + IStr(C^.BytesOut) + ' octets envoy'#130's, ' +
           IStr(C^.BytesIn) + ' re'#135'us).');
  C^.Used := False;
End;

{ --- lignes recues --- }

{ position du LF de la premiere ligne complete de InB ; -1 : aucune }
Function LineEnd(C : PCli) : LongInt;
Var K : LongInt;
Begin
  LineEnd := -1;
  For K := 0 To C^.InN - 1 Do
    If C^.InB[K] = 10 Then
    Begin
      LineEnd := K;
      Exit;
    End;
End;

Procedure InDrop(C : PCli; N : LongInt);
Var J : LongInt;
Begin
  If N >= C^.InN Then
  Begin
    C^.InN := 0;
    Exit;
  End;
  For J := N To C^.InN - 1 Do C^.InB[J - N] := C^.InB[J];
  C^.InN := C^.InN - N;
End;

{ ligne suivante (255 caracteres au plus, le reste est perdu) }
Function NextLine(C : PCli; Var L : String) : Boolean;
Var K, E : LongInt;
Begin
  NextLine := False;
  E := LineEnd(C);
  If E < 0 Then Exit;
  L := '';
  For K := 0 To E - 1 Do
    If (C^.InB[K] <> 13) And (C^.InB[K] <> 0) And (Length(L) < 255) Then L := L + Chr(C^.InB[K]);
  InDrop(C, E + 1);
  NextLine := True;
End;

{ peut-on traiter la commande suivante ? (les reponses precedentes sont
  parties ou presque : l'ordre est garde, le tampon ne deborde pas) }
Function CanRun(C : PCli) : Boolean;
Begin
  CanRun := (C^.WaitT = 0) And Not C^.Quit And (C^.Job = JbNone) And (C^.PcN < 3) And (OutFree(C) > 8192);
End;

{ --- identification commune aux services --- }

{ echec : reponse differee d'une seconde ; trop d'essais : coupure }
Procedure AuthFail(C : PCli; User, Reply : String);
Begin
  Inc(C^.Fails);
  Inc(StFail);
  IpFail(C^.Ip);
  LogMsg(SvcName[C^.Svc] + ' ' + IpStr(C^.Ip) + ' : '#130'chec de l''identification de ' + Clean(Copy(User, 1, 32)) +
         '.');
  C^.WaitT := PTicks + 1000;
  If C^.WaitT = 0 Then C^.WaitT := 1;
  C^.WaitMsg := Reply;
End;

Procedure AuthOk(C : PCli; Exact, Dir : String);
Begin
  C^.Auth := True;
  C^.Acct := Exact;
  C^.APath := BoxRoot + '\' + Dir;
  MkDirQ(C^.APath);
  MkDirQ(C^.APath + '\INBOX');
  IpOk(C^.Ip);
  Inc(StLogins);
  C^.Fails := 0;
  LogMsg(Who(C) + ' : identifi'#130'.');
End;

{ AUTH PLAIN : [autorisation] NUL nom NUL mot ; rend Faux si la forme
  est mauvaise }
{ AUTH PLAIN : [identite] NUL nom NUL mot de passe ; S est lu octet par
  octet (ni Pos ni Delete sur une chaine qui contient des octets nuls) }
Function PlainSplit(Var S : String; Var U, P : String) : Boolean;
Var K, A, B : LongInt;
Begin
  PlainSplit := False;
  A := 0; B := 0;
  For K := 1 To Length(S) Do
    If Ord(S[K]) = 0 Then
    Begin
      If A = 0 Then A := K
      Else If B = 0 Then B := K;
    End;
  If (A = 0) Or (B = 0) Then Exit;
  U := '';
  For K := A + 1 To B - 1 Do U := U + S[K];
  P := '';
  For K := B + 1 To Length(S) Do P := P + S[K];
  PlainSplit := (U <> '') And (P <> '');
End;

{ ==================================================================== }
{ SMTP (RFC 5321, 6409, 4954)                                           }
{ ==================================================================== }

Var
  MsgSeq, QSeq : LongInt;

Procedure SmtpReset(C : PCli);
Begin
  C^.HasFrom := False; C^.MailFrom := ''; C^.NRcpt := 0;
  TempClose(C, True);
  C^.DataMode := False;
End;

Procedure SmtpOk(C : PCli; S : String);
Begin
  EmitLn(C, S);
End;

{ file d'attente du relais : FILE\Qnnnnnnn.EML et .ENV }
Function Enqueue(C : PCli; Src : String) : Boolean;
Var B, E : String; K, H : LongInt; L : String;
Begin
  Enqueue := False;
  If QSeq = 0 Then QSeq := NowUnix;
  Repeat
    Inc(QSeq);
    B := DataDir + '\FILE\Q' + Copy(Hex8(QSeq), 2, 7);
  Until FileSize(B + '.ENV') < 0;
  If Not FileCopy(Src, B + '.EML') Then Exit;
  If Not POpenWrite(B + '.ENV', 0, H) Then
  Begin
    Dummy := Ord(PDelete(B + '.EML'));
    Exit;
  End;
  L := 'FROM=' + C^.MailFrom + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  For K := 0 To C^.NRcpt - 1 Do
    If C^.RAcct[K] = '' Then
    Begin
      L := 'TO=' + C^.Rcpt[K] + Crlf;
      Dummy := PWrite(H, @L[1], Length(L));
    End;
  L := 'TRIES=0' + Crlf + 'NEXT=0' + Crlf + 'FIRST=' + IStr(NowUnix) + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  PClose(H);
  E := B;
  Inc(StQueue);
  QueueKick := True;
  LogMsg(Who(C) + ' : message mis en file pour le relais sortant (' + Copy(E, Length(E) - 7, 8) + ').');
  Enqueue := True;
End;

{ dossier du compte Nm (verrou : la fenetre peut changer les comptes) }
Function AcctDirOf(Nm : String) : String;
Var K : LongInt;
Begin
  Lock;
  K := UserFind(Nm);
  If K >= 0 Then AcctDirOf := UDir[K] Else AcctDirOf := '';
  Unlock;
End;

Procedure SmtpFinish(C : PCli);
Var K, Ok, Bad, Uid : LongInt; D : String; Relay : Boolean;
Begin
  TempClose(C, False);
  C^.DataMode := False;
  If C^.DOver Then
  Begin
    SmtpOk(C, '552 5.3.4 Message trop gros (' + IStr(CfgMaxKb) + ' Ko au plus)');
    LogMsg(Who(C) + ' : message refus'#130' (trop gros).');
    SmtpReset(C);
    Exit;
  End;
  { quota : le message entier doit tenir dans chaque boite locale }
  For K := 0 To C^.NRcpt - 1 Do
    If (C^.RAcct[K] <> '') And OverQuota(C^.RAcct[K], C^.DSize) Then
    Begin
      SmtpOk(C, '552 5.2.2 <' + C^.Rcpt[K] + '> : boite pleine (quota), message refuse');
      LogMsg(Who(C) + ' : message refus'#130' (bo'#140'te de ' + C^.RAcct[K] + ' pleine).');
      SmtpReset(C);
      Exit;
    End;
  Ok := 0; Bad := 0; Relay := False;
  For K := 0 To C^.NRcpt - 1 Do
    If C^.RAcct[K] <> '' Then
    Begin
      D := AcctDirOf(C^.RAcct[K]);
      Uid := 0;
      If D <> '' Then Uid := Deliver(BoxRoot + '\' + D + '\INBOX', C^.DName, FRecent, NowUnix);
      If Uid > 0 Then
      Begin
        Inc(Ok);
        LogMsg(Who(C) + ' : message de <' + Clean(C^.MailFrom) + '> livr'#130' '#133' ' + C^.RAcct[K] + ' (' +
               IStr(C^.DSize) + ' octets, UID ' + IStr(Uid) + ').');
      End
      Else
      Begin
        Inc(Bad);
        LogMsg(Who(C) + ' : livraison impossible '#133' ' + C^.RAcct[K] + ' (dossier plein ou disque ?).');
      End;
    End
    Else Relay := True;
  If Relay Then
  Begin
    If Enqueue(C, C^.DName) Then Inc(Ok) Else Inc(Bad);
  End;
  If Ok > 0 Then
  Begin
    Inc(StMsgIn);
    Inc(C^.MsgIn);
    SmtpOk(C, '250 2.0.0 Ok : message ' + Hex8(MsgSeq) + ' accepte');
  End
  Else SmtpOk(C, '451 4.3.0 Erreur locale : message non enregistre, reessayez plus tard');
  SmtpReset(C);
End;

{ DATA : les lignes vont dans le fichier temporaire ; . seul termine ;
  un point en debut de ligne est retire (RFC 5321, 4.5.2) }
Procedure SmtpData(C : PCli);
Var K, E, S, L : LongInt; Done : Boolean;
Begin
  K := 0; Done := False;
  While Not Done Do
  Begin
    E := -1;
    For L := K To C^.InN - 1 Do
      If C^.InB[L] = 10 Then
      Begin
        E := L;
        Break;
      End;
    If E < 0 Then
    Begin
      { ligne tres longue : ecrite par morceaux }
      If C^.InN - K >= InSz Div 2 Then
      Begin
        S := K;
        If (Not C^.DMid) And (C^.InB[K] = 46) Then S := K + 1;
        L := C^.InN - S;
        If (L > 0) And (C^.InB[C^.InN - 1] = 13) Then Dec(L);
        If L > 0 Then
        Begin
          If Not C^.DOver Then WAdd(C, @C^.InB[S], L);
          C^.DSize := C^.DSize + L;
        End;
        K := S + L;
        C^.DMid := True;
      End;
      Break;
    End;
    L := E;
    If (L > K) And (C^.InB[L - 1] = 13) Then Dec(L);
    If (Not C^.DMid) And (L - K = 1) And (C^.InB[K] = 46) Then
    Begin
      K := E + 1;
      Done := True;
    End
    Else
    Begin
      S := K;
      If (Not C^.DMid) And (C^.InB[K] = 46) Then S := K + 1;
      If Not C^.DOver Then
      Begin
        If L > S Then WAdd(C, @C^.InB[S], L - S);
        WStr(C, Crlf);
      End;
      C^.DSize := C^.DSize + L - S + 2;
      C^.DMid := False;
      K := E + 1;
    End;
    If C^.DSize > C^.DMax Then C^.DOver := True;
  End;
  InDrop(C, K);
  If Done Then SmtpFinish(C);
End;

Function SmtpAuthAllowed(C : PCli) : Boolean;
Begin
  SmtpAuthAllowed := (Not C^.Auth) And ((C^.Svc = SvSubm) Or CfgAuth25);
End;

Procedure SmtpTryAuth(C : PCli; U, P : String);
Var Ex, Di : String;
Begin
  C^.AuthStep := 0;
  If UserCheck(U, P, Ex, Di) Then
  Begin
    AuthOk(C, Ex, Di);
    SmtpOk(C, '235 2.7.0 Identification reussie');
  End
  Else AuthFail(C, U, '535 5.7.8 Identification refusee');
  FillChar(P, SizeOf(P), 0);
End;

{ ligne d'AUTH (reponse a 334) }
Procedure SmtpAuthLine(C : PCli; L : String);
Var S, U, P : String;
Begin
  L := Trim(L);
  If L = '*' Then
  Begin
    C^.AuthStep := 0;
    SmtpOk(C, '501 5.0.0 AUTH annule');
    Exit;
  End;
  If Not B64Dec(L, S) Then
  Begin
    C^.AuthStep := 0;
    SmtpOk(C, '501 5.5.2 Base64 invalide');
    Exit;
  End;
  Case C^.AuthStep Of
    1 :
      If PlainSplit(S, U, P) Then SmtpTryAuth(C, U, P)
      Else
      Begin
        C^.AuthStep := 0;
        SmtpOk(C, '501 5.5.2 AUTH PLAIN mal forme');
      End;
    2 :
      Begin
        C^.AuthUser := Copy(S, 1, 64);
        C^.AuthStep := 3;
        SmtpOk(C, '334 UGFzc3dvcmQ6');
      End;
    3 : SmtpTryAuth(C, C^.AuthUser, S);
  End;
  FillChar(S, SizeOf(S), 0); FillChar(P, SizeOf(P), 0);
End;

Procedure SmtpAuth(C : PCli; Arg : String);
Var M, Ir, S, U, P : String; K : LongInt;
Begin
  If Not SmtpAuthAllowed(C) Then
  Begin
    If C^.Auth Then SmtpOk(C, '503 5.5.1 Deja identifie')
    Else SmtpOk(C, '502 5.5.1 AUTH non disponible sur ce port (utilisez le port de soumission)');
    Exit;
  End;
  If C^.HasFrom Then
  Begin
    SmtpOk(C, '503 5.5.1 AUTH interdit pendant un envoi');
    Exit;
  End;
  Arg := Trim(Arg);
  K := Pos(' ', Arg);
  If K > 0 Then
  Begin
    M := UpStr(Copy(Arg, 1, K - 1)); Ir := Trim(Copy(Arg, K + 1, 255));
  End
  Else
  Begin
    M := UpStr(Arg); Ir := '';
  End;
  If M = 'PLAIN' Then
  Begin
    If Ir = '' Then
    Begin
      C^.AuthStep := 1;
      SmtpOk(C, '334 ');
    End
    Else If (Ir <> '=') And B64Dec(Ir, S) And PlainSplit(S, U, P) Then SmtpTryAuth(C, U, P)
    Else SmtpOk(C, '501 5.5.2 AUTH PLAIN mal forme');
  End
  Else If M = 'LOGIN' Then
  Begin
    If Ir = '' Then
    Begin
      C^.AuthStep := 2;
      SmtpOk(C, '334 VXNlcm5hbWU6');
    End
    Else If B64Dec(Ir, S) Then
    Begin
      C^.AuthUser := Copy(S, 1, 64);
      C^.AuthStep := 3;
      SmtpOk(C, '334 UGFzc3dvcmQ6');
    End
    Else SmtpOk(C, '501 5.5.2 Base64 invalide');
  End
  Else SmtpOk(C, '504 5.5.4 Mecanisme non pris en charge (PLAIN, LOGIN)');
  FillChar(S, SizeOf(S), 0); FillChar(P, SizeOf(P), 0); FillChar(Ir, SizeOf(Ir), 0);
End;

Procedure SmtpRcpt(C : PCli; Arg : String);
Var A, Lp : String; K : LongInt;
Begin
  If Not C^.HasFrom Then
  Begin
    SmtpOk(C, '503 5.5.1 MAIL FROM d''abord');
    Exit;
  End;
  If UpStr(Copy(Arg, 1, 3)) <> 'TO:' Then
  Begin
    SmtpOk(C, '501 5.5.4 Syntaxe : RCPT TO:<adresse>');
    Exit;
  End;
  Arg := Trim(Copy(Arg, 4, 255));
  If C^.NRcpt >= MaxRcpt Then
  Begin
    SmtpOk(C, '452 4.5.3 Trop de destinataires (' + IStr(MaxRcpt) + ' au plus)');
    Exit;
  End;
  { <postmaster> sans domaine (RFC 5321, 4.5.1) }
  If UpStr(Copy(Arg, 1, 12)) = '<POSTMASTER>' Then A := 'postmaster@' + FirstDomain
  Else If Not ParsePath(Arg, A, False) Then
  Begin
    SmtpOk(C, '501 5.1.3 Adresse invalide');
    Exit;
  End;
  If LocalDomain(AddrDomain(A)) Then
  Begin
    Lp := AddrLocal(A);
    Lock;
    K := LocalUser(Lp);
    If K >= 0 Then Lp := UName[K];
    Unlock;
    If K < 0 Then
    Begin
      SmtpOk(C, '550 5.1.1 <' + A + '> : destinataire inconnu');
      LogMsg(Who(C) + ' : destinataire inconnu <' + Clean(A) + '>.');
      Exit;
    End;
    If OverQuota(Lp, 0) Then
    Begin
      SmtpOk(C, '452 4.2.2 <' + A + '> : boite pleine (quota)');
      LogMsg(Who(C) + ' : bo'#140'te de ' + Lp + ' pleine (quota).');
      Exit;
    End;
    C^.RAcct[C^.NRcpt] := Lp;
  End
  Else
  Begin
    If Not C^.Auth Then
    Begin
      Inc(StDenied);
      SmtpOk(C, '554 5.7.1 <' + A + '> : relais refuse (identifiez-vous)');
      LogMsg(Who(C) + ' : relais refus'#130' vers <' + Clean(A) + '> (client non identifi'#130').');
      Exit;
    End;
    If CfgSmart = '' Then
    Begin
      SmtpOk(C, '550 5.7.1 <' + A + '> : aucun relais sortant configure');
      Exit;
    End;
    C^.RAcct[C^.NRcpt] := '';
  End;
  C^.Rcpt[C^.NRcpt] := A;
  Inc(C^.NRcpt);
  SmtpOk(C, '250 2.1.5 Ok');
End;

Procedure SmtpMail(C : PCli; Arg : String);
Var A, S : String; Sz : LongInt;
Begin
  If C^.Helo = '' Then
  Begin
    SmtpOk(C, '503 5.5.1 EHLO ou HELO d''abord');
    Exit;
  End;
  If (C^.Svc = SvSubm) And Not C^.Auth Then
  Begin
    SmtpOk(C, '530 5.7.0 Identification requise (AUTH)');
    Exit;
  End;
  If C^.HasFrom Then
  Begin
    SmtpOk(C, '503 5.5.1 MAIL deja donne (RSET pour recommencer)');
    Exit;
  End;
  If UpStr(Copy(Arg, 1, 5)) <> 'FROM:' Then
  Begin
    SmtpOk(C, '501 5.5.4 Syntaxe : MAIL FROM:<adresse>');
    Exit;
  End;
  Arg := Trim(Copy(Arg, 6, 255));
  If Not ParsePath(Arg, A, True) Then
  Begin
    SmtpOk(C, '501 5.1.7 Adresse de l''expediteur invalide');
    Exit;
  End;
  S := MailParam(' ' + Arg, 'SIZE');
  If S <> '' Then
  Begin
    Sz := SVal(S, -1);
    If (Sz < 0) Or (Sz Div 1024 >= CfgMaxKb) Then
    Begin
      SmtpOk(C, '552 5.3.4 Message trop gros (' + IStr(CfgMaxKb) + ' Ko au plus)');
      Exit;
    End;
  End;
  C^.MailFrom := A; C^.HasFrom := True; C^.NRcpt := 0;
  SmtpOk(C, '250 2.1.0 Ok');
End;

Procedure SmtpDataCmd(C : PCli);
Var P, L : String;
Begin
  If Not C^.HasFrom Then
  Begin
    SmtpOk(C, '503 5.5.1 MAIL FROM d''abord');
    Exit;
  End;
  If C^.NRcpt = 0 Then
  Begin
    SmtpOk(C, '554 5.5.1 Aucun destinataire valide');
    Exit;
  End;
  C^.DName := TempName(C);
  If Not POpenWrite(C^.DName, 0, C^.DFile) Then
  Begin
    C^.DFile := -1;
    SmtpOk(C, '451 4.3.0 Erreur locale (fichier temporaire)');
    Exit;
  End;
  Inc(MsgSeq);
  If C^.Auth Then P := 'ESMTPA' Else If C^.Esmtp Then P := 'ESMTP' Else P := 'SMTP';
  C^.WbN := 0; C^.DSize := 0; C^.DOver := False; C^.DMid := False;
  C^.DMax := CfgMaxKb * 1024;
  WStr(C, 'Return-Path: <' + C^.MailFrom + '>' + Crlf);
  WStr(C, 'Received: from ' + C^.Helo + ' ([' + IpStr(C^.Ip) + '])' + Crlf);
  L := #9'by ' + CfgHost + ' (Serveur de courriel OS2-Zero ' + AppVer + ') with ' + P + ' id ' + Hex8(MsgSeq);
  If C^.NRcpt = 1 Then
  Begin
    WStr(C, L + Crlf);
    L := #9'for <' + C^.Rcpt[0] + '>';
  End;
  WStr(C, L + ';' + Crlf + #9 + MailDate(NowUnix) + Crlf);
  C^.DataMode := True;
  SmtpOk(C, '354 Envoyez le message ; terminez par <CRLF>.<CRLF>');
End;

Procedure SmtpCmd(C : PCli; L : String);
Var K : LongInt; Cmd, Arg : String;
Begin
  If C^.AuthStep > 0 Then
  Begin
    SmtpAuthLine(C, L);
    Exit;
  End;
  K := Pos(' ', L);
  If K > 0 Then
  Begin
    Cmd := UpStr(Copy(L, 1, K - 1)); Arg := Trim(Copy(L, K + 1, 255));
  End
  Else
  Begin
    Cmd := UpStr(Trim(L)); Arg := '';
  End;
  Inc(C^.Cmds);
  If Cmd <> 'AUTH' Then C^.Activity := Clean(Copy(Cmd + ' ' + Arg, 1, 40)) Else C^.Activity := 'AUTH';
  If (Cmd = 'EHLO') Or (Cmd = 'HELO') Then
  Begin
    If Arg = '' Then
    Begin
      SmtpOk(C, '501 5.5.4 Syntaxe : ' + Cmd + ' nom');
      Exit;
    End;
    SmtpReset(C);
    C^.Helo := Copy(Clean(Arg), 1, 64);
    C^.Esmtp := Cmd = 'EHLO';
    If Cmd = 'HELO' Then SmtpOk(C, '250 ' + CfgHost)
    Else
    Begin
      SmtpOk(C, '250-' + CfgHost + ' Bonjour ' + C^.Helo + ' [' + IpStr(C^.Ip) + ']');
      SmtpOk(C, '250-SIZE ' + IStr(CfgMaxKb * 1024));
      SmtpOk(C, '250-8BITMIME');
      SmtpOk(C, '250-PIPELINING');
      SmtpOk(C, '250-ENHANCEDSTATUSCODES');
      If SmtpAuthAllowed(C) Then SmtpOk(C, '250-AUTH PLAIN LOGIN');
      SmtpOk(C, '250 HELP');
    End;
  End
  Else If Cmd = 'MAIL' Then SmtpMail(C, Arg)
  Else If Cmd = 'RCPT' Then SmtpRcpt(C, Arg)
  Else If Cmd = 'DATA' Then SmtpDataCmd(C)
  Else If Cmd = 'RSET' Then
  Begin
    SmtpReset(C);
    SmtpOk(C, '250 2.0.0 Ok');
  End
  Else If Cmd = 'NOOP' Then SmtpOk(C, '250 2.0.0 Ok')
  Else If Cmd = 'QUIT' Then
  Begin
    SmtpOk(C, '221 2.0.0 ' + CfgHost + ' au revoir');
    C^.Quit := True;
  End
  Else If Cmd = 'AUTH' Then SmtpAuth(C, Arg)
  Else If Cmd = 'VRFY' Then SmtpOk(C, '252 2.5.2 VRFY refuse, mais le message sera accepte et livre si possible')
  Else If Cmd = 'EXPN' Then SmtpOk(C, '502 5.5.1 EXPN non disponible')
  Else If Cmd = 'HELP' Then
    SmtpOk(C, '214 2.0.0 Commandes : EHLO HELO AUTH MAIL RCPT DATA RSET NOOP VRFY HELP QUIT')
  Else If Cmd = 'STARTTLS' Then SmtpOk(C, '502 5.5.1 STARTTLS non disponible')
  Else If (Cmd = 'BDAT') Or (Cmd = 'ETRN') Or (Cmd = 'TURN') Then SmtpOk(C, '502 5.5.1 Commande non disponible')
  Else SmtpOk(C, '500 5.5.2 Commande inconnue');
End;

{ ==================================================================== }
{ Instantane d'un dossier, POP3 (RFC 1939) et POP2 (RFC 937)           }
{ ==================================================================== }

Const
  PopDel = 128;      { POP : efface a la fin de la session }
  PopRead = 64;      { POP : lu (\Seen a la fin de la session) }

Var
  ScanBuf : Array[0..8191] Of Byte;

{ instantane du dossier FPath dans la session (messages \Deleted caches
  si Hide) }
Procedure SnapLoad(C : PCli; FPath : String; Hide : Boolean);
Var K : LongInt;
Begin
  Dummy := Ord(IdxLoad(FPath));
  C^.FPath := FPath;
  C^.SN := 0; C^.SValid := IxValid; C^.SNext := IxNext;
  For K := 0 To IxN - 1 Do
    If Not (Hide And ((IxFlg[K] And FDel) <> 0)) Then
    Begin
      C^.SUid[C^.SN] := IxUid[K]; C^.SSize[C^.SN] := IxSize[K]; C^.SDate[C^.SN] := IxDate[K];
      C^.SFlg[C^.SN] := IxFlg[K] And 63;
      Inc(C^.SN);
    End;
  C^.LastGen := GenCtr;
End;

{ fin d'une session POP : effacer les messages marques, \Seen aux autres
  messages lus ; rend le nombre de messages effaces }
Function PopApply(C : PCli) : LongInt;
Var K, J, N, D : LongInt; Ch : Boolean;
Begin
  PopApply := 0;
  If C^.FPath = '' Then Exit;
  Ch := False;
  For K := 0 To C^.SN - 1 Do If (C^.SFlg[K] And (PopDel Or PopRead)) <> 0 Then Ch := True;
  If Not Ch Then Exit;
  Dummy := Ord(IdxLoad(C^.FPath));
  D := 0;
  For K := 0 To C^.SN - 1 Do
  Begin
    J := IdxFind(C^.SUid[K]);
    If J >= 0 Then
    Begin
      If (C^.SFlg[K] And PopDel) <> 0 Then
      Begin
        IxFlg[J] := -1;
        Dummy := Ord(PDelete(MsgFile(C^.FPath, C^.SUid[K])));
        Inc(D);
      End
      Else If (C^.SFlg[K] And PopRead) <> 0 Then IxFlg[J] := (IxFlg[J] Or FSeen) And Not FRecent;
    End;
  End;
  N := 0;
  For K := 0 To IxN - 1 Do
    If IxFlg[K] <> -1 Then
    Begin
      IxUid[N] := IxUid[K]; IxFlg[N] := IxFlg[K]; IxSize[N] := IxSize[K]; IxDate[N] := IxDate[K];
      Inc(N);
    End;
  IxN := N;
  Dummy := Ord(IdxSave(C^.FPath));
  For K := 0 To C^.SN - 1 Do C^.SFlg[K] := C^.SFlg[K] And 63;
  PopApply := D;
  If D > 0 Then LogMsg(Who(C) + ' : ' + IStr(D) + ' message(s) effac'#130'(s).');
End;

{ numero de message de POP (1...) -> rang (-1 : inexistant ou efface) }
Function PopMsg(C : PCli; S : String) : LongInt;
Var N : LongInt;
Begin
  PopMsg := -1;
  N := SVal(S, 0);
  If (N < 1) Or (N > C^.SN) Then Exit;
  If (C^.SFlg[N - 1] And PopDel) <> 0 Then Exit;
  PopMsg := N - 1;
End;

{ longueur de l'en-tete et de L lignes du corps (TOP) }
Function TopLen(Name : String; L : LongInt) : LongInt;
Var H, N, K, T, Lines : LongInt; Prev, InBody : Boolean;
Begin
  TopLen := 0;
  If Not POpenRead(Name, H) Then Exit;
  T := 0; Lines := 0; Prev := True; InBody := False;
  Repeat
    N := PRead(H, @ScanBuf, SizeOf(ScanBuf));
    K := 0;
    While K < N Do
    Begin
      If ScanBuf[K] = 10 Then
      Begin
        If InBody Then
        Begin
          Inc(Lines);
          If Lines >= L Then
          Begin
            PClose(H);
            TopLen := T + K + 1;
            Exit;
          End;
        End
        Else If Prev Then
        Begin
          InBody := True;
          If L <= 0 Then
          Begin
            PClose(H);
            TopLen := T + K + 1;
            Exit;
          End;
        End;
        Prev := True;
      End
      Else If ScanBuf[K] <> 13 Then Prev := False;
      Inc(K);
    End;
    T := T + N;
  Until N < SizeOf(ScanBuf);
  PClose(H);
  TopLen := T;
End;

Procedure PopAuthTry(C : PCli; U, P : String);
Var Ex, Di : String;
Begin
  If UserCheck(U, P, Ex, Di) Then
  Begin
    AuthOk(C, Ex, Di);
    SnapLoad(C, C^.APath + '\INBOX', True);
    C^.Stage := 1;
    If C^.Svc = SvPop3 Then EmitLn(C, '+OK ' + IStr(C^.SN) + ' message(s) dans la boite de ' + Ex)
    Else EmitLn(C, '#' + IStr(C^.SN));
  End
  Else If C^.Svc = SvPop3 Then AuthFail(C, U, '-ERR [AUTH] Identification refusee')
  Else AuthFail(C, U, '- Identification refusee');
  FillChar(P, SizeOf(P), 0);
End;

Procedure Pop3Retr(C : PCli; K, Lines : LongInt);
Var Sz : LongInt;
Begin
  If Lines < 0 Then
  Begin
    Sz := C^.SSize[K];
    EmitLn(C, '+OK ' + IStr(Sz) + ' octets');
    C^.SFlg[K] := C^.SFlg[K] Or PopRead;
    Inc(StMsgOut);
    Inc(C^.MsgOut);
  End
  Else
  Begin
    Sz := TopLen(MsgFile(C^.FPath, C^.SUid[K]), Lines);
    EmitLn(C, '+OK en-tete et ' + IStr(Lines) + ' ligne(s)');
  End;
  EmitFile(C, MsgFile(C^.FPath, C^.SUid[K]), 0, Sz, True);
  EmitEnd(C);
End;

Procedure Pop3Cmd(C : PCli; L : String);
Var K, N, T : LongInt; Cmd, Arg, A2, S, U, P : String;
Begin
  If C^.AuthStep > 0 Then
  Begin
    C^.AuthStep := 0;
    L := Trim(L);
    If L = '*' Then EmitLn(C, '-ERR AUTH annule')
    Else If B64Dec(L, S) And PlainSplit(S, U, P) Then PopAuthTry(C, U, P)
    Else EmitLn(C, '-ERR AUTH PLAIN mal forme');
    FillChar(S, SizeOf(S), 0); FillChar(P, SizeOf(P), 0);
    Exit;
  End;
  K := Pos(' ', L);
  If K > 0 Then
  Begin
    Cmd := UpStr(Copy(L, 1, K - 1)); Arg := Copy(L, K + 1, 255);
  End
  Else
  Begin
    Cmd := UpStr(Trim(L)); Arg := '';
  End;
  Inc(C^.Cmds);
  If (Cmd = 'PASS') Or (Cmd = 'AUTH') Then C^.Activity := Cmd Else C^.Activity := Clean(Copy(L, 1, 40));
  If Cmd = 'CAPA' Then
  Begin
    EmitLn(C, '+OK Liste des capacites');
    EmitLn(C, 'TOP');
    EmitLn(C, 'UIDL');
    EmitLn(C, 'RESP-CODES');
    EmitLn(C, 'PIPELINING');
    EmitLn(C, 'AUTH-RESP-CODE');
    If C^.Stage = 0 Then
    Begin
      EmitLn(C, 'USER');
      EmitLn(C, 'SASL PLAIN');
    End;
    EmitLn(C, 'IMPLEMENTATION OS2-Zero-MAILSRV-' + AppVer);
    EmitLn(C, '.');
  End
  Else If Cmd = 'QUIT' Then
  Begin
    If C^.Stage = 1 Then
    Begin
      N := PopApply(C);
      EmitLn(C, '+OK ' + IStr(N) + ' message(s) efface(s), au revoir');
    End
    Else EmitLn(C, '+OK Au revoir');
    C^.Quit := True;
  End
  Else If Cmd = 'NOOP' Then EmitLn(C, '+OK')
  Else If C^.Stage = 0 Then
  Begin
    If Cmd = 'USER' Then
    Begin
      C^.AuthUser := Copy(Trim(Arg), 1, 64);
      EmitLn(C, '+OK Mot de passe ?');
    End
    Else If Cmd = 'PASS' Then
    Begin
      If C^.AuthUser = '' Then EmitLn(C, '-ERR USER d''abord')
      Else PopAuthTry(C, C^.AuthUser, Arg);
      FillChar(Arg, SizeOf(Arg), 0); FillChar(L, SizeOf(L), 0);
    End
    Else If Cmd = 'AUTH' Then
    Begin
      Arg := Trim(Arg);
      K := Pos(' ', Arg);
      If K > 0 Then
      Begin
        A2 := Trim(Copy(Arg, K + 1, 255)); Arg := UpStr(Copy(Arg, 1, K - 1));
      End
      Else
      Begin
        A2 := ''; Arg := UpStr(Arg);
      End;
      If Arg = '' Then
      Begin
        EmitLn(C, '+OK Mecanismes');
        EmitLn(C, 'PLAIN');
        EmitLn(C, '.');
      End
      Else If Arg <> 'PLAIN' Then EmitLn(C, '-ERR Mecanisme non pris en charge (PLAIN)')
      Else If A2 = '' Then
      Begin
        C^.AuthStep := 1;
        EmitLn(C, '+ ');
      End
      Else If B64Dec(A2, S) And PlainSplit(S, U, P) Then PopAuthTry(C, U, P)
      Else EmitLn(C, '-ERR AUTH PLAIN mal forme');
      FillChar(S, SizeOf(S), 0); FillChar(P, SizeOf(P), 0); FillChar(A2, SizeOf(A2), 0);
    End
    Else If Cmd = 'APOP' Then
      EmitLn(C, '-ERR APOP non disponible : les mots de passe ne sont gardes que haches (USER/PASS)')
    Else EmitLn(C, '-ERR Identifiez-vous d''abord (USER, PASS)');
  End
  Else If Cmd = 'STAT' Then
  Begin
    N := 0; T := 0;
    For K := 0 To C^.SN - 1 Do
      If (C^.SFlg[K] And PopDel) = 0 Then
      Begin
        Inc(N);
        T := T + C^.SSize[K];
      End;
    EmitLn(C, '+OK ' + IStr(N) + ' ' + IStr(T));
  End
  Else If (Cmd = 'LIST') Or (Cmd = 'UIDL') Then
  Begin
    If Trim(Arg) <> '' Then
    Begin
      K := PopMsg(C, Arg);
      If K < 0 Then EmitLn(C, '-ERR Message inexistant')
      Else If Cmd = 'LIST' Then EmitLn(C, '+OK ' + IStr(K + 1) + ' ' + IStr(C^.SSize[K]))
      Else EmitLn(C, '+OK ' + IStr(K + 1) + ' ' + IStr(C^.SValid) + '.' + IStr(C^.SUid[K]));
    End
    Else
    Begin
      EmitLn(C, '+OK Liste des messages');
      For K := 0 To C^.SN - 1 Do
        If (C^.SFlg[K] And PopDel) = 0 Then
        Begin
          If Cmd = 'LIST' Then EmitLn(C, IStr(K + 1) + ' ' + IStr(C^.SSize[K]))
          Else EmitLn(C, IStr(K + 1) + ' ' + IStr(C^.SValid) + '.' + IStr(C^.SUid[K]));
        End;
      EmitLn(C, '.');
    End;
  End
  Else If Cmd = 'RETR' Then
  Begin
    K := PopMsg(C, Arg);
    If K < 0 Then EmitLn(C, '-ERR Message inexistant') Else Pop3Retr(C, K, -1);
  End
  Else If Cmd = 'TOP' Then
  Begin
    Arg := Trim(Arg);
    N := Pos(' ', Arg);
    K := -1; T := -1;
    If N > 0 Then
    Begin
      K := PopMsg(C, Copy(Arg, 1, N - 1));
      T := SVal(Copy(Arg, N + 1, 20), -1);
    End;
    If (K < 0) Or (T < 0) Then EmitLn(C, '-ERR Syntaxe : TOP message lignes')
    Else Pop3Retr(C, K, T);
  End
  Else If Cmd = 'DELE' Then
  Begin
    K := PopMsg(C, Arg);
    If K < 0 Then EmitLn(C, '-ERR Message inexistant')
    Else
    Begin
      C^.SFlg[K] := C^.SFlg[K] Or PopDel;
      EmitLn(C, '+OK Message ' + IStr(K + 1) + ' efface');
    End;
  End
  Else If Cmd = 'RSET' Then
  Begin
    For K := 0 To C^.SN - 1 Do C^.SFlg[K] := C^.SFlg[K] And Not PopDel;
    EmitLn(C, '+OK ' + IStr(C^.SN) + ' message(s)');
  End
  Else If Cmd = 'APOP' Then EmitLn(C, '-ERR Deja identifie')
  Else EmitLn(C, '-ERR Commande inconnue');
End;

{ --- POP2 : les reponses sont + (bien), - (erreur), #n (nombre de
  messages) et =n (taille du message courant) --- }

Function Pop2Size(C : PCli) : String;
Begin
  If (C^.Cur >= 1) And (C^.Cur <= C^.SN) And ((C^.SFlg[C^.Cur - 1] And PopDel) = 0) Then
    Pop2Size := '=' + IStr(C^.SSize[C^.Cur - 1])
  Else Pop2Size := '=0';
End;

Procedure Pop2Cmd(C : PCli; L : String);
Var K : LongInt; Cmd, Arg, U : String;
Begin
  K := Pos(' ', L);
  If K > 0 Then
  Begin
    Cmd := UpStr(Copy(L, 1, K - 1)); Arg := Trim(Copy(L, K + 1, 255));
  End
  Else
  Begin
    Cmd := UpStr(Trim(L)); Arg := '';
  End;
  Inc(C^.Cmds);
  If Cmd = 'HELO' Then C^.Activity := 'HELO' Else C^.Activity := Clean(Copy(L, 1, 40));
  If Cmd = 'QUIT' Then
  Begin
    If C^.Stage = 1 Then Dummy := PopApply(C);
    EmitLn(C, '+ Au revoir');
    C^.Quit := True;
  End
  Else If Cmd = 'HELO' Then
  Begin
    If C^.Stage = 1 Then
    Begin
      EmitLn(C, '- Deja identifie');
      Exit;
    End;
    K := Pos(' ', Arg);
    If K = 0 Then
    Begin
      EmitLn(C, '- Syntaxe : HELO utilisateur mot-de-passe');
      Exit;
    End;
    U := Copy(Arg, 1, K - 1);
    C^.Cur := 1;
    PopAuthTry(C, U, Copy(Arg, K + 1, 255));
    FillChar(Arg, SizeOf(Arg), 0); FillChar(L, SizeOf(L), 0);
  End
  Else If C^.Stage = 0 Then EmitLn(C, '- HELO d''abord')
  Else If Cmd = 'FOLD' Then
  Begin
    Dummy := PopApply(C);
    FoLoad(C^.APath);
    K := FoFind(Arg);
    If K < 0 Then EmitLn(C, '- Dossier inconnu : ' + Clean(Arg))
    Else
    Begin
      SnapLoad(C, C^.APath + '\' + FoDir[K], True);
      C^.Cur := 1;
      EmitLn(C, '#' + IStr(C^.SN));
    End;
  End
  Else If Cmd = 'READ' Then
  Begin
    If Arg <> '' Then C^.Cur := SVal(Arg, 0);
    EmitLn(C, Pop2Size(C));
  End
  Else If Cmd = 'RETR' Then
  Begin
    If Pop2Size(C) = '=0' Then EmitLn(C, '- Pas de message courant')
    Else
    Begin
      K := C^.Cur - 1;
      EmitFile(C, MsgFile(C^.FPath, C^.SUid[K]), 0, C^.SSize[K], False);
      C^.SFlg[K] := C^.SFlg[K] Or PopRead;
      Inc(StMsgOut);
      Inc(C^.MsgOut);
    End;
  End
  Else If (Cmd = 'ACKS') Or (Cmd = 'ACKD') Then
  Begin
    If (Cmd = 'ACKD') And (C^.Cur >= 1) And (C^.Cur <= C^.SN) Then
      C^.SFlg[C^.Cur - 1] := C^.SFlg[C^.Cur - 1] Or PopDel;
    Inc(C^.Cur);
    EmitLn(C, Pop2Size(C));
  End
  Else If Cmd = 'NACK' Then EmitLn(C, Pop2Size(C))
  Else EmitLn(C, '- Commande inconnue');
End;

{ ==================================================================== }
{ En-tetes et analyse MIME (IMAP : ENVELOPE, BODYSTRUCTURE, parties)    }
{ ==================================================================== }

Var
  HdrBuf : Array[0..16383] Of Byte;
  HdrLen, HdrUid : LongInt;        { HdrLen : en-tete et ligne vide comprise }
  HdrName : String[120];
  MimeBuf : Array[0..8191] Of Byte;
  LrH, LrPos, LrN, LrI : LongInt;
  LrEof : Boolean;
  MpN : LongInt;
  MpHs, MpBs, MpBe, MpLines, MpPar, MpNo : Array[0..MaxPart - 1] Of LongInt;
  MpMulti : Array[0..MaxPart - 1] Of Boolean;
  MpType, MpSub : Array[0..MaxPart - 1] Of String[40];
  MpEnc : Array[0..MaxPart - 1] Of String[30];
  MpParm, MpDisp : Array[0..MaxPart - 1] Of String[200];
  MpBnd : Array[0..MaxPart - 1] Of String[76];
  MimeName : String[120];
  PartHdr : Array[0..4095] Of Byte;
  PartHdrN : LongInt;
  FieldBuf : Array[0..8191] Of Byte;
  FieldN : LongInt;

{ lire l'en-tete d'un message (16 Ko au plus) }
Procedure ReadHdr(Name : String);
Var N, K : LongInt;
Begin
  If Name = HdrName Then Exit;
  HdrName := Name;
  N := ReadSmall(Name, @HdrBuf, SizeOf(HdrBuf));
  If N < 0 Then N := 0;
  HdrLen := N;
  For K := 0 To N - 1 Do
    If HdrBuf[K] = 10 Then
    Begin
      If (K + 1 < N) And (HdrBuf[K + 1] = 10) Then
      Begin
        HdrLen := K + 2;
        Exit;
      End;
      If (K + 2 < N) And (HdrBuf[K + 1] = 13) And (HdrBuf[K + 2] = 10) Then
      Begin
        HdrLen := K + 3;
        Exit;
      End;
    End;
End;

Function UpC(B : LongInt) : LongInt;
Begin
  If (B >= 97) And (B <= 122) Then UpC := B - 32 Else UpC := B;
End;

{ champ d'en-tete (premier seulement), deplie (RFC 5322, 2.2.3) ;
  255 caracteres au plus }
Function HdrGetP(P : PBytes; Len : LongInt; Name : String) : String;
Var K, J, N : LongInt; S : String; Ok, Bol : Boolean;
Begin
  HdrGetP := '';
  N := Length(Name);
  K := 0; Bol := True;
  While K < Len Do
  Begin
    If Bol And (K + N < Len) And (P^[K + N] = 58) Then
    Begin
      Ok := True;
      For J := 1 To N Do If UpC(P^[K + J - 1]) <> UpC(Ord(Name[J])) Then Ok := False;
      If Ok Then
      Begin
        S := '';
        K := K + N + 1;
        While K < Len Do
        Begin
          If P^[K] = 10 Then
          Begin
            If (K + 1 < Len) And ((P^[K + 1] = 32) Or (P^[K + 1] = 9)) Then
            Begin
              If Length(S) < 255 Then S := S + ' ';
              K := K + 2;
              While (K < Len) And ((P^[K] = 32) Or (P^[K] = 9)) Do Inc(K);
            End
            Else Break;
          End
          Else
          Begin
            If (P^[K] <> 13) And (Length(S) < 255) Then
            Begin
              If P^[K] = 9 Then S := S + ' ' Else S := S + Chr(P^[K]);
            End;
            Inc(K);
          End;
        End;
        HdrGetP := Trim(S);
        Exit;
      End;
    End;
    Bol := P^[K] = 10;
    Inc(K);
  End;
End;

Function HdrGet(Name : String) : String;
Begin
  HdrGet := HdrGetP(@HdrBuf, HdrLen, Name);
End;

{ --- lecture ligne par ligne d'un fichier (analyse MIME) --- }

Function LrOpen(Name : String) : Boolean;
Begin
  LrPos := 0; LrN := 0; LrI := 0; LrEof := False;
  LrOpen := POpenRead(Name, LrH);
End;

{ ligne suivante : Off (position), Len (octets, fin de ligne comprise),
  Head (250 premiers caracteres, sans CR LF) }
Function LrNext(Var Off, Len : LongInt; Var Head : String) : Boolean;
Var B : LongInt;
Begin
  LrNext := False;
  Off := LrPos + LrI; Len := 0; Head := '';
  While True Do
  Begin
    If LrI >= LrN Then
    Begin
      If LrEof Then
      Begin
        LrNext := Len > 0;
        Exit;
      End;
      LrPos := LrPos + LrN;
      LrN := PRead(LrH, @MimeBuf, SizeOf(MimeBuf));
      LrI := 0;
      If LrN <= 0 Then
      Begin
        LrN := 0;
        LrEof := True;
        LrNext := Len > 0;
        Exit;
      End;
    End;
    B := MimeBuf[LrI];
    Inc(LrI);
    Inc(Len);
    If B = 10 Then
    Begin
      LrNext := True;
      Exit;
    End;
    If (B <> 13) And (Length(Head) < 250) Then Head := Head + Chr(B);
  End;
End;

{ --- Content-Type et Content-Disposition --- }

{ texte d'IMAP : chaine entre guillemets, caracteres de commande et 8
  bits remplaces (parametres MIME) }
Function QSafe(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '"';
  For K := 1 To Length(S) Do
    If (Ord(S[K]) < 32) Or (Ord(S[K]) > 126) Then R := R + '?'
    Else If (S[K] = '"') Or (S[K] = '\') Then R := R + '\' + S[K]
    Else R := R + S[K];
  QSafe := R + '"';
End;

{ decouper "a/b; x=1; y="2"" : rend la valeur principale, et les
  parametres en liste d'IMAP dans Parm ("X" "1" "Y" "2") ou NIL }
Procedure SplitParams(V : String; Var Main, Parm, Bnd, FileNm : String; KeepBnd : Boolean);
Var K, Q : LongInt; T, Key, Val_ : String; InQ : Boolean;
Begin
  Main := ''; Parm := ''; Bnd := ''; FileNm := '';
  V := V + ';';
  T := ''; InQ := False; Q := 0;
  For K := 1 To Length(V) Do
  Begin
    If V[K] = '"' Then InQ := Not InQ;
    If (V[K] = ';') And Not InQ Then
    Begin
      T := Trim(T);
      If Q = 0 Then Main := T
      Else If Pos('=', T) > 1 Then
      Begin
        Key := UpStr(Trim(Copy(T, 1, Pos('=', T) - 1)));
        Val_ := Trim(Copy(T, Pos('=', T) + 1, 255));
        If (Length(Val_) >= 2) And (Val_[1] = '"') And (Val_[Length(Val_)] = '"') Then
          Val_ := Copy(Val_, 2, Length(Val_) - 2);
        If Key = 'BOUNDARY' Then Bnd := Copy(Val_, 1, 76);
        If (Key = 'FILENAME') Or (Key = 'NAME') Then FileNm := Val_;
        If ((Key <> 'BOUNDARY') Or KeepBnd) And (Length(Parm) + Length(Key) + Length(Val_) < 190) Then
          Parm := Parm + ' ' + QSafe(Key) + ' ' + QSafe(Val_);
      End;
      Inc(Q);
      T := '';
    End
    Else T := T + V[K];
  End;
  If Parm = '' Then Parm := 'NIL' Else Parm := '(' + Copy(Parm, 2, 255) + ')';
End;

Procedure PartFields(K : LongInt; P : PBytes; Len, ParentK : LongInt);
Var V, M, Pm, B, F : String;
Begin
  V := HdrGetP(P, Len, 'Content-Type');
  If V = '' Then
  Begin
    MpType[K] := 'TEXT'; MpSub[K] := 'PLAIN'; MpParm[K] := '("CHARSET" "US-ASCII")'; MpBnd[K] := '';
    If (ParentK >= 0) And (MpSub[ParentK] = 'DIGEST') Then
    Begin
      MpType[K] := 'MESSAGE'; MpSub[K] := 'RFC822'; MpParm[K] := 'NIL';
    End;
  End
  Else
  Begin
    SplitParams(V, M, Pm, B, F, False);
    M := UpStr(M);
    If Pos('/', M) > 1 Then
    Begin
      MpType[K] := Copy(M, 1, Pos('/', M) - 1); MpSub[K] := Copy(M, Pos('/', M) + 1, 40);
    End
    Else
    Begin
      MpType[K] := 'TEXT'; MpSub[K] := 'PLAIN';
    End;
    MpParm[K] := Pm; MpBnd[K] := B;
  End;
  MpMulti[K] := (MpType[K] = 'MULTIPART') And (MpBnd[K] <> '');
  If MpMulti[K] Then MpParm[K] := '("BOUNDARY" ' + QSafe(MpBnd[K]) + ')';
  { message/rfc822 : decrit comme piece jointe (voir Limites) }
  If (MpType[K] = 'MESSAGE') And (MpSub[K] = 'RFC822') Then
  Begin
    MpType[K] := 'APPLICATION'; MpSub[K] := 'OCTET-STREAM';
  End;
  V := UpStr(HdrGetP(P, Len, 'Content-Transfer-Encoding'));
  If V = '' Then V := '7BIT';
  MpEnc[K] := Copy(V, 1, 30);
  V := HdrGetP(P, Len, 'Content-Disposition');
  If V = '' Then MpDisp[K] := 'NIL'
  Else
  Begin
    SplitParams(V, M, Pm, B, F, False);
    MpDisp[K] := '(' + QSafe(UpStr(M)) + ' ' + Pm + ')';
  End;
End;

{ analyser la structure MIME d'un message : table MpXxx (partie 0 : le
  message) ; multiparties imbriquees sur 4 niveaux au plus }
Function MimeParse(Name : String) : Boolean;
Var Off, Len, Cur, D, K, J, Q, PrevEnd, Depth, Cnt : LongInt; H, B : String; InHdr, Hit : Boolean;
    Stk : Array[0..3] Of LongInt;
    Kids : Array[0..MaxPart - 1] Of LongInt;
Begin
  MimeParse := False;
  If Name = MimeName Then
  Begin
    MimeParse := MpN > 0;
    Exit;
  End;
  MimeName := Name;
  MpN := 0;
  If Not LrOpen(Name) Then Exit;
  MpN := 1;
  MpHs[0] := 0; MpBs[0] := 0; MpBe[0] := 0; MpLines[0] := 0; MpPar[0] := -1; MpNo[0] := 0;
  Kids[0] := 0;
  Cur := 0; InHdr := True; PartHdrN := 0; Depth := 0; PrevEnd := 0;
  While LrNext(Off, Len, H) Do
  Begin
    If InHdr Then
    Begin
      If H = '' Then
      Begin
        InHdr := False;
        MpBs[Cur] := Off + Len;
        If Cur = 0 Then PartFields(0, @PartHdr, PartHdrN, -1) Else PartFields(Cur, @PartHdr, PartHdrN, MpPar[Cur]);
        If MpMulti[Cur] And (Depth < 4) Then
        Begin
          Stk[Depth] := Cur;
          Inc(Depth);
        End
        Else MpMulti[Cur] := False;
      End
      Else
        For K := 1 To Length(H) + 2 Do
          If PartHdrN < SizeOf(PartHdr) Then
          Begin
            If K <= Length(H) Then PartHdr[PartHdrN] := Ord(H[K])
            Else If K = Length(H) + 1 Then PartHdr[PartHdrN] := 13
            Else PartHdr[PartHdrN] := 10;
            Inc(PartHdrN);
          End;
    End
    Else
    Begin
      Hit := False;
      If (Length(H) > 2) And (H[1] = '-') And (H[2] = '-') Then
        For D := Depth - 1 DownTo 0 Do
          If Not Hit Then
          Begin
            B := '--' + MpBnd[Stk[D]];
            If Copy(H, 1, Length(B)) = B Then
            Begin
              Hit := True;
              { fin de la partie en cours (et des multiparties internes) }
              If Cur <> Stk[D] Then
              Begin
                MpBe[Cur] := MaxI(MpBs[Cur], PrevEnd);
                For J := D + 1 To Depth - 1 Do MpBe[Stk[J]] := MaxI(MpBs[Stk[J]], PrevEnd);
              End;
              Depth := D + 1;
              If Copy(H, Length(B) + 1, 2) = '--' Then
              Begin
                { fin de la multipartie : epilogue }
                Cur := Stk[D];
                InHdr := False;
              End
              Else If MpN < MaxPart Then
              Begin
                Q := MpN;
                Inc(MpN);
                MpPar[Q] := Stk[D];
                Inc(Kids[Stk[D]]);
                MpNo[Q] := Kids[Stk[D]];
                Kids[Q] := 0;
                MpHs[Q] := Off + Len; MpBs[Q] := Off + Len; MpBe[Q] := Off + Len; MpLines[Q] := 0;
                MpMulti[Q] := False;
                Cur := Q; InHdr := True; PartHdrN := 0;
              End
              Else
              Begin
                Cur := Stk[D];
                InHdr := False;
              End;
            End;
          End;
      If (Not Hit) And (Not MpMulti[Cur]) Then Inc(MpLines[Cur]);
    End;
    { fin du contenu de la ligne (avant CR LF) }
    If (Len >= 2) And (Length(H) + 2 = Len) Then PrevEnd := Off + Len - 2
    Else If (Len >= 1) And (Length(H) + 1 = Len) Then PrevEnd := Off + Len - 1
    Else PrevEnd := Off + Len;
  End;
  PClose(LrH);
  { fin du fichier : les parties ouvertes finissent ici }
  Cnt := LrPos + LrN;
  If InHdr Then
  Begin
    MpBs[Cur] := Cnt;
    If Cur = 0 Then PartFields(0, @PartHdr, PartHdrN, -1) Else PartFields(Cur, @PartHdr, PartHdrN, MpPar[Cur]);
    MpMulti[Cur] := False;
  End;
  For K := 0 To MpN - 1 Do
    If (MpBe[K] <= MpBs[K]) And ((K = 0) Or (K = Cur) Or MpMulti[K]) Then MpBe[K] := Cnt;
  MpBe[0] := Cnt;
  If Cur > 0 Then MpBe[Cur] := MaxI(MpBs[Cur], Cnt);
  For D := 0 To Depth - 1 Do If Stk[D] > 0 Then MpBe[Stk[D]] := Cnt;
  MimeParse := True;
End;

{ partie d'un numero de section (1, 2.1...) ; -1 : inexistante }
Function PartFind(Spec : String) : LongInt;
Var Cur, N, K, J, Q : LongInt; S : String;
Begin
  PartFind := -1;
  If MpN = 0 Then Exit;
  Cur := 0;
  S := Spec + '.';
  N := 0;
  For K := 1 To Length(S) Do
    If S[K] = '.' Then
    Begin
      If N < 1 Then Exit;
      If MpMulti[Cur] Then
      Begin
        Q := -1;
        For J := 1 To MpN - 1 Do
          If (Q < 0) And (MpPar[J] = Cur) And (MpNo[J] = N) Then Q := J;
        If Q < 0 Then Exit;
        Cur := Q;
      End
      Else If N <> 1 Then Exit;
      N := 0;
    End
    Else If S[K] In ['0'..'9'] Then N := N * 10 + Ord(S[K]) - 48
    Else Exit;
  PartFind := Cur;
End;

{ ==================================================================== }
{ IMAP : analyse de la commande, ensembles, chaines, drapeaux           }
{ ==================================================================== }

Var
  TkC : PCli;
  TkP : LongInt;
  TkErr : Boolean;

Function TkEnd : Boolean;
Begin
  TkEnd := TkP >= TkC^.CmdN;
End;

Function TkCh : Char;
Begin
  If TkP < TkC^.CmdN Then TkCh := Chr(TkC^.CmdB[TkP]) Else TkCh := #0;
End;

Procedure TkSp;
Begin
  While (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] = 32) Do Inc(TkP);
End;

{ atome : jusqu'a une espace, une parenthese, un guillemet ou la fin }
Function TkAtom : String;
Var S : String; B : LongInt;
Begin
  TkSp;
  S := '';
  While TkP < TkC^.CmdN Do
  Begin
    B := TkC^.CmdB[TkP];
    If (B = 32) Or (B = 40) Or (B = 41) Or (B = 34) Or (B < 32) Then Break;
    If Length(S) < 255 Then S := S + Chr(B);
    Inc(TkP);
  End;
  TkAtom := S;
End;

{ chaine d'IMAP : atome, "chaine" ou litteral (n CR LF octets) ; Faux si rien }
Function TkAStr(Var S : String) : Boolean;
Var N, K : LongInt; B : LongInt;
Begin
  TkAStr := False;
  TkSp;
  S := '';
  If TkEnd Then Exit;
  B := TkC^.CmdB[TkP];
  If B = 34 Then
  Begin
    Inc(TkP);
    While (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] <> 34) Do
    Begin
      If (TkC^.CmdB[TkP] = 92) And (TkP + 1 < TkC^.CmdN) Then Inc(TkP);
      If Length(S) < 255 Then S := S + Chr(TkC^.CmdB[TkP]);
      Inc(TkP);
    End;
    If TkP >= TkC^.CmdN Then Exit;
    Inc(TkP);
    TkAStr := True;
  End
  Else If B = 123 Then
  Begin
    Inc(TkP);
    N := 0;
    While (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] >= 48) And (TkC^.CmdB[TkP] <= 57) Do
    Begin
      N := N * 10 + TkC^.CmdB[TkP] - 48;
      Inc(TkP);
    End;
    If (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] = 43) Then Inc(TkP);
    If (TkP >= TkC^.CmdN) Or (TkC^.CmdB[TkP] <> 125) Then Exit;
    Inc(TkP);
    If (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] = 13) Then Inc(TkP);
    If (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] = 10) Then Inc(TkP);
    For K := 1 To N Do
      If TkP < TkC^.CmdN Then
      Begin
        If Length(S) < 255 Then S := S + Chr(TkC^.CmdB[TkP]);
        Inc(TkP);
      End;
    TkAStr := True;
  End
  Else
  Begin
    S := TkAtom;
    TkAStr := S <> '';
  End;
End;

{ liste entre parentheses (drapeaux, elements de STATUS) : le texte
  interieur ; sans parentheses, un seul atome }
Function TkList(Var S : String) : Boolean;
Begin
  TkList := False;
  TkSp;
  S := '';
  If TkCh = '(' Then
  Begin
    Inc(TkP);
    While (TkP < TkC^.CmdN) And (TkC^.CmdB[TkP] <> 41) Do
    Begin
      If Length(S) < 255 Then S := S + Chr(TkC^.CmdB[TkP]);
      Inc(TkP);
    End;
    If TkP >= TkC^.CmdN Then Exit;
    Inc(TkP);
    TkList := True;
  End
  Else
  Begin
    S := TkAtom;
    TkList := S <> '';
  End;
End;

{ ensemble de messages (1:3,5,7:*) ; -1 represente * }
Function TkSet(Var N : LongInt; Var Lo, Hi : Array Of LongInt; Max : LongInt) : Boolean;
Var V, A : LongInt; HasA, Rng : Boolean; B : LongInt;
Begin
  TkSet := False;
  TkSp;
  N := 0; V := 0; HasA := False; Rng := False; A := 0;
  If TkEnd Then Exit;
  While True Do
  Begin
    If TkP < TkC^.CmdN Then B := TkC^.CmdB[TkP] Else B := 32;
    If (B >= 48) And (B <= 57) Then
    Begin
      If V > 100000000 Then Exit;
      V := V * 10 + B - 48;
      HasA := True;
    End
    Else If B = 42 Then
    Begin
      If HasA Then Exit;
      V := -1;
      HasA := True;
    End
    Else If B = 58 Then
    Begin
      If (Not HasA) Or Rng Then Exit;
      A := V; V := 0; HasA := False; Rng := True;
    End
    Else If (B = 44) Or (B = 32) Or (B = 41) Or (B = 13) Or (B = 10) Then
    Begin
      If Not HasA Then Exit;
      If (V = 0) Or (Rng And (A = 0)) Then Exit;
      If N >= Max Then Exit;
      If Rng Then
      Begin
        Lo[N] := A; Hi[N] := V;
      End
      Else
      Begin
        Lo[N] := V; Hi[N] := V;
      End;
      Inc(N);
      V := 0; HasA := False; Rng := False;
      If B <> 44 Then
      Begin
        TkSet := True;
        Exit;
      End;
    End
    Else Exit;
    Inc(TkP);
  End;
End;

{ le message de rang I (0...) est-il dans l'ensemble ? (UID ou numero) }
Function InSetOf(C : PCli; I : LongInt; ByUid : Boolean; N : LongInt; Var Lo, Hi : Array Of LongInt) : Boolean;
Var K, V, A, B, Mx, T : LongInt;
Begin
  InSetOf := False;
  If ByUid Then
  Begin
    V := C^.SUid[I];
    If C^.SN > 0 Then Mx := C^.SUid[C^.SN - 1] Else Mx := 0;
  End
  Else
  Begin
    V := I + 1;
    Mx := C^.SN;
  End;
  For K := 0 To N - 1 Do
  Begin
    A := Lo[K]; B := Hi[K];
    If A = -1 Then A := Mx;
    If B = -1 Then B := Mx;
    If A > B Then
    Begin
      T := A; A := B; B := T;
    End;
    If (V >= A) And (V <= B) Then
    Begin
      InSetOf := True;
      Exit;
    End;
  End;
End;

Function InSet(C : PCli; I : LongInt) : Boolean;
Begin
  InSet := InSetOf(C, I, C^.JUid, C^.JRngN, C^.JLo, C^.JHi);
End;

{ --- chaines de reponse --- }

{ chaine entre guillemets, ou litteral si elle contient des caracteres
  de commande ou de 8 bits }
Function IQ(S : String) : String;
Var K : LongInt; R : String; Lit : Boolean;
Begin
  Lit := False;
  For K := 1 To Length(S) Do If (Ord(S[K]) < 32) Or (Ord(S[K]) > 126) Then Lit := True;
  If Lit Then
  Begin
    IQ := '{' + IStr(Length(S)) + '}' + Crlf + S;
    Exit;
  End;
  R := '"';
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = '"') Or (S[K] = '\') Then R := R + '\';
    R := R + S[K];
  End;
  IQ := R + '"';
End;

{ NIL pour une chaine vide }
Function INQ(S : String) : String;
Begin
  If S = '' Then INQ := 'NIL' Else INQ := IQ(S);
End;

Function FlagsStr(F : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (F And FSeen) <> 0 Then S := S + ' \Seen';
  If (F And FAns) <> 0 Then S := S + ' \Answered';
  If (F And FFlag) <> 0 Then S := S + ' \Flagged';
  If (F And FDel) <> 0 Then S := S + ' \Deleted';
  If (F And FDraft) <> 0 Then S := S + ' \Draft';
  If (F And FRecent) <> 0 Then S := S + ' \Recent';
  FlagsStr := '(' + Copy(S, 2, 255) + ')';
End;

{ liste de drapeaux -> masque (mots-cles inconnus ignores) }
Function FlagsOf(S : String) : LongInt;
Var K, F : LongInt; T : String;
Begin
  F := 0;
  S := UpStr(S) + ' ';
  T := '';
  For K := 1 To Length(S) Do
    If S[K] = ' ' Then
    Begin
      If T = '\SEEN' Then F := F Or FSeen
      Else If T = '\ANSWERED' Then F := F Or FAns
      Else If T = '\FLAGGED' Then F := F Or FFlag
      Else If T = '\DELETED' Then F := F Or FDel
      Else If T = '\DRAFT' Then F := F Or FDraft;
      T := '';
    End
    Else If (S[K] <> '(') And (S[K] <> ')') Then T := T + S[K];
  FlagsOf := F;
End;

Procedure Tagged(C : PCli; St, S : String);
Begin
  EmitLn(C, C^.Tag + ' ' + St + ' ' + S);
End;

{ --- ENVELOPE --- }

{ une adresse : "Nom" <boite@hote> ou boite@hote (commentaire) }
Procedure EmitAddr(C : PCli; S : String);
Var Nm, A, Mb, Ho : String; K : LongInt;
Begin
  S := Trim(S);
  Nm := '';
  K := Pos('<', S);
  If K > 0 Then
  Begin
    Nm := Trim(Copy(S, 1, K - 1));
    A := Copy(S, K + 1, 255);
    If Pos('>', A) > 0 Then A := Copy(A, 1, Pos('>', A) - 1);
  End
  Else
  Begin
    A := S;
    K := Pos('(', A);
    If K > 0 Then
    Begin
      Nm := Copy(A, K + 1, 255);
      If Pos(')', Nm) > 0 Then Nm := Copy(Nm, 1, Pos(')', Nm) - 1);
      A := Trim(Copy(A, 1, K - 1));
    End;
  End;
  If (Length(Nm) >= 2) And (Nm[1] = '"') And (Nm[Length(Nm)] = '"') Then Nm := Copy(Nm, 2, Length(Nm) - 2);
  A := Trim(A);
  K := Pos('@', A);
  If K > 0 Then
  Begin
    Mb := Copy(A, 1, K - 1); Ho := Copy(A, K + 1, 255);
  End
  Else
  Begin
    Mb := A; Ho := '';
  End;
  Emit(C, '(' + INQ(Nm) + ' NIL ' + INQ(Mb) + ' ');
  Emit(C, INQ(Ho) + ')');
End;

{ liste d'adresses separees par des virgules (hors guillemets et <>) }
Procedure EmitAddrList(C : PCli; S : String);
Var K, N : LongInt; T : String; InQ, InA : Boolean;
Begin
  S := Trim(S);
  { groupe "nom: a, b;" : le nom du groupe est retire }
  K := Pos(':', S);
  If (K > 0) And (Pos('<', S) > K) And (Pos('"', Copy(S, 1, K)) = 0) Then Delete(S, 1, K);
  If (K > 0) And (Pos('@', S) = 0) Then S := '';
  While (S <> '') And (S[Length(S)] = ';') Do Delete(S, Length(S), 1);
  If Trim(S) = '' Then
  Begin
    Emit(C, 'NIL');
    Exit;
  End;
  Emit(C, '(');
  S := S + ',';
  T := ''; InQ := False; InA := False; N := 0;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '"' Then InQ := Not InQ
    Else If (S[K] = '<') And Not InQ Then InA := True
    Else If (S[K] = '>') And Not InQ Then InA := False;
    If (S[K] = ',') And Not InQ And Not InA Then
    Begin
      If Trim(T) <> '' Then
      Begin
        EmitAddr(C, T);
        Inc(N);
      End;
      T := '';
    End
    Else T := T + S[K];
  End;
  Emit(C, ')');
End;

Procedure EmitEnvelope(C : PCli; Name : String);
Var F, S : String;
Begin
  ReadHdr(Name);
  Emit(C, 'ENVELOPE (' + INQ(HdrGet('Date')) + ' ');
  Emit(C, INQ(HdrGet('Subject')) + ' ');
  F := HdrGet('From');
  EmitAddrList(C, F);
  Emit(C, ' ');
  S := HdrGet('Sender');
  If S = '' Then S := F;
  EmitAddrList(C, S);
  Emit(C, ' ');
  S := HdrGet('Reply-To');
  If S = '' Then S := F;
  EmitAddrList(C, S);
  Emit(C, ' ');
  EmitAddrList(C, HdrGet('To'));
  Emit(C, ' ');
  EmitAddrList(C, HdrGet('Cc'));
  Emit(C, ' ');
  EmitAddrList(C, HdrGet('Bcc'));
  Emit(C, ' ' + INQ(HdrGet('In-Reply-To')) + ' ');
  Emit(C, INQ(HdrGet('Message-ID')) + ')');
End;

{ --- BODYSTRUCTURE (Ext : donnees d'extension) --- }

Procedure EmitPart(C : PCli; P : LongInt; Ext : Boolean);
Var K : LongInt;
Begin
  If MpMulti[P] Then
  Begin
    Emit(C, '(');
    For K := 1 To MpN - 1 Do If MpPar[K] = P Then EmitPart(C, K, Ext);
    Emit(C, ' ' + QSafe(MpSub[P]));
    If Ext Then Emit(C, ' ' + MpParm[P]);
    Emit(C, ')');
  End
  Else
  Begin
    Emit(C, '(' + QSafe(MpType[P]) + ' ' + QSafe(MpSub[P]) + ' ' + MpParm[P] + ' NIL NIL ' + QSafe(MpEnc[P]) + ' ' +
         IStr(MaxI(0, MpBe[P] - MpBs[P])));
    If MpType[P] = 'TEXT' Then Emit(C, ' ' + IStr(MpLines[P]));
    If Ext Then Emit(C, ' NIL ' + MpDisp[P]);
    Emit(C, ')');
  End;
End;

Procedure EmitBodyStr(C : PCli; Name : String; Ext : Boolean);
Begin
  If Ext Then Emit(C, 'BODYSTRUCTURE ') Else Emit(C, 'BODY ');
  If MimeParse(Name) Then EmitPart(C, 0, Ext)
  Else Emit(C, '("TEXT" "PLAIN" ("CHARSET" "US-ASCII") NIL NIL "7BIT" 0 0)');
End;

{ ==================================================================== }
{ IMAP : FETCH                                                          }
{ ==================================================================== }

{ section entre crochets, apres BODY[ ou BODY.PEEK[ }
Function ParseSection(C : PCli; Peek : Boolean) : Boolean;
Var Raw, U, Part, Spec : String; Dp, K : LongInt; Sc : ^TSec;
Begin
  ParseSection := False;
  If C^.FSecN >= MaxSec Then Exit;
  Raw := ''; Dp := 0;
  While TkP < C^.CmdN Do
  Begin
    If (C^.CmdB[TkP] = 93) And (Dp = 0) Then Break;
    If C^.CmdB[TkP] = 40 Then Inc(Dp);
    If C^.CmdB[TkP] = 41 Then Dec(Dp);
    If Length(Raw) < 200 Then Raw := Raw + Chr(C^.CmdB[TkP]);
    Inc(TkP);
  End;
  If TkP >= C^.CmdN Then Exit;
  Inc(TkP);
  Sc := @C^.FSec[C^.FSecN];
  U := UpStr(Raw);
  K := 1;
  While (K <= Length(U)) And (U[K] In ['0'..'9', '.']) Do Inc(K);
  Part := Copy(U, 1, K - 1);
  Spec := Copy(U, K, 255);
  { 1.2.MIME : le point final appartient a la specification }
  If (Part <> '') And (Part[Length(Part)] = '.') Then Delete(Part, Length(Part), 1);
  Sc^.Part := Part; Sc^.Fields := ''; Sc^.Peek := Peek; Sc^.POff := -1; Sc^.PLen := -1;
  If Spec = '' Then
  Begin
    If Part = '' Then Sc^.Kind := SkFull Else Sc^.Kind := SkPart;
  End
  Else If Spec = 'HEADER' Then Sc^.Kind := SkHeader
  Else If Spec = 'TEXT' Then Sc^.Kind := SkText
  Else If Spec = 'MIME' Then
  Begin
    If Part = '' Then Exit;
    Sc^.Kind := SkMime;
  End
  Else If (Copy(Spec, 1, 13) = 'HEADER.FIELDS') Then
  Begin
    If Copy(Spec, 14, 4) = '.NOT' Then Sc^.Kind := SkFieldsNot Else Sc^.Kind := SkFields;
    K := Pos('(', Spec);
    If K = 0 Then Exit;
    Sc^.Fields := ' ' + Trim(Copy(Spec, K + 1, Pos(')', Spec) - K - 1)) + ' ';
  End
  Else Exit;
  Sc^.Lbl := 'BODY[' + Raw + ']';
  { <origine.longueur> }
  If TkCh = '<' Then
  Begin
    Inc(TkP);
    U := '';
    While (TkP < C^.CmdN) And (C^.CmdB[TkP] <> 62) Do
    Begin
      If Length(U) < 30 Then U := U + Chr(C^.CmdB[TkP]);
      Inc(TkP);
    End;
    If TkP >= C^.CmdN Then Exit;
    Inc(TkP);
    K := Pos('.', U);
    If K = 0 Then Exit;
    Sc^.POff := SVal(Copy(U, 1, K - 1), -1); Sc^.PLen := SVal(Copy(U, K + 1, 20), -1);
    If (Sc^.POff < 0) Or (Sc^.PLen < 0) Then Exit;
    Sc^.Lbl := Sc^.Lbl + '<' + IStr(Sc^.POff) + '>';
  End;
  Inc(C^.FSecN);
  ParseSection := True;
End;

Procedure AddSec(C : PCli; Kind : LongInt; Peek : Boolean; L : String);
Begin
  If C^.FSecN >= MaxSec Then Exit;
  C^.FSec[C^.FSecN].Part := ''; C^.FSec[C^.FSecN].Fields := '';
  C^.FSec[C^.FSecN].POff := -1; C^.FSec[C^.FSecN].PLen := -1;
  C^.FSec[C^.FSecN].Lbl := L;
  C^.FSec[C^.FSecN].Kind := Kind;
  C^.FSec[C^.FSecN].Peek := Peek;
  Inc(C^.FSecN);
End;

Function ParseItem(C : PCli) : Boolean;
Var N : String;
Begin
  ParseItem := False;
  TkSp;
  N := '';
  While (TkP < C^.CmdN) And (Chr(C^.CmdB[TkP]) In ['A'..'Z', 'a'..'z', '0'..'9', '.', '-']) Do
  Begin
    If Length(N) < 40 Then N := N + UpCase(Chr(C^.CmdB[TkP]));
    Inc(TkP);
  End;
  If N = '' Then Exit;
  ParseItem := True;
  If N = 'UID' Then C^.FItems := C^.FItems Or FiUid
  Else If N = 'FLAGS' Then C^.FItems := C^.FItems Or FiFlags
  Else If N = 'INTERNALDATE' Then C^.FItems := C^.FItems Or FiDate
  Else If N = 'RFC822.SIZE' Then C^.FItems := C^.FItems Or FiSize
  Else If N = 'ENVELOPE' Then C^.FItems := C^.FItems Or FiEnv
  Else If N = 'BODYSTRUCTURE' Then C^.FItems := C^.FItems Or FiBStr
  Else If N = 'ALL' Then C^.FItems := C^.FItems Or FiFlags Or FiDate Or FiSize Or FiEnv
  Else If N = 'FAST' Then C^.FItems := C^.FItems Or FiFlags Or FiDate Or FiSize
  Else If N = 'FULL' Then C^.FItems := C^.FItems Or FiFlags Or FiDate Or FiSize Or FiEnv Or FiBody
  Else If N = 'RFC822' Then AddSec(C, SkFull, False, 'RFC822')
  Else If N = 'RFC822.HEADER' Then AddSec(C, SkHeader, True, 'RFC822.HEADER')
  Else If N = 'RFC822.TEXT' Then AddSec(C, SkText, False, 'RFC822.TEXT')
  Else If (N = 'BODY') Or (N = 'BODY.PEEK') Then
  Begin
    If TkCh = '[' Then
    Begin
      Inc(TkP);
      ParseItem := ParseSection(C, N = 'BODY.PEEK');
    End
    Else If N = 'BODY' Then C^.FItems := C^.FItems Or FiBody
    Else ParseItem := False;
  End
  Else ParseItem := False;
End;

Function ParseFetch(C : PCli) : Boolean;
Begin
  ParseFetch := False;
  C^.FItems := 0; C^.FSecN := 0;
  TkSp;
  If TkCh = '(' Then
  Begin
    Inc(TkP);
    While True Do
    Begin
      TkSp;
      If TkCh = ')' Then Break;
      If Not ParseItem(C) Then Exit;
    End;
    Inc(TkP);
  End
  Else If Not ParseItem(C) Then Exit;
  ParseFetch := True;
End;

{ lignes de l'en-tete retenues par HEADER.FIELDS (ou .NOT) -> FieldBuf }
Procedure BuildFields(Fields : String; NotIn : Boolean);
Var K, E, J : LongInt; Nm : String; Keep : Boolean;
Begin
  FieldN := 0;
  K := 0; Keep := False;
  While K < HdrLen Do
  Begin
    E := K;
    While (E < HdrLen) And (HdrBuf[E] <> 10) Do Inc(E);
    If (E = K) Or ((E = K + 1) And (HdrBuf[K] = 13)) Then Break;
    If (HdrBuf[K] <> 32) And (HdrBuf[K] <> 9) Then
    Begin
      Nm := '';
      J := K;
      While (J < E) And (HdrBuf[J] <> 58) And (Length(Nm) < 60) Do
      Begin
        Nm := Nm + UpCase(Chr(HdrBuf[J]));
        Inc(J);
      End;
      Keep := (Pos(' ' + Trim(Nm) + ' ', Fields) > 0) <> NotIn;
    End;
    If Keep Then
      For J := K To E Do
        If (J < HdrLen) And (FieldN < SizeOf(FieldBuf) - 2) Then
        Begin
          FieldBuf[FieldN] := HdrBuf[J];
          Inc(FieldN);
        End;
    K := E + 1;
  End;
  FieldBuf[FieldN] := 13; FieldBuf[FieldN + 1] := 10;
  FieldN := FieldN + 2;
End;

Var
  FirstItem : Boolean;

Procedure Sep(C : PCli);
Begin
  If Not FirstItem Then Emit(C, ' ');
  FirstItem := False;
End;

Procedure FetchOne(C : PCli; I : LongInt);
Var Name : String; K, Fs, Off, Len, P, Sh, Kind : LongInt; Seen, Built : Boolean; Sc : ^TSec;
Begin
  Name := MsgFile(C^.FPath, C^.SUid[I]);
  Seen := False;
  For K := 0 To C^.FSecN - 1 Do If Not C^.FSec[K].Peek Then Seen := True;
  If Seen And (Not C^.RdOnly) And ((C^.SFlg[I] And FSeen) = 0) Then
  Begin
    C^.SFlg[I] := C^.SFlg[I] Or FSeen Or 64;
    C^.JDirty := True;
  End
  Else Seen := False;
  Emit(C, '* ' + IStr(I + 1) + ' FETCH (');
  FirstItem := True;
  If ((C^.FItems And FiUid) <> 0) Or C^.JUid Then
  Begin
    Sep(C);
    Emit(C, 'UID ' + IStr(C^.SUid[I]));
  End;
  If ((C^.FItems And FiFlags) <> 0) Or Seen Then
  Begin
    Sep(C);
    Emit(C, 'FLAGS ' + FlagsStr(C^.SFlg[I] And 63));
  End;
  If (C^.FItems And FiDate) <> 0 Then
  Begin
    Sep(C);
    Emit(C, 'INTERNALDATE "' + ImapDate(C^.SDate[I]) + '"');
  End;
  If (C^.FItems And FiSize) <> 0 Then
  Begin
    Sep(C);
    Emit(C, 'RFC822.SIZE ' + IStr(C^.SSize[I]));
  End;
  If (C^.FItems And FiEnv) <> 0 Then
  Begin
    Sep(C);
    EmitEnvelope(C, Name);
  End;
  If (C^.FItems And FiBody) <> 0 Then
  Begin
    Sep(C);
    EmitBodyStr(C, Name, False);
  End;
  If (C^.FItems And FiBStr) <> 0 Then
  Begin
    Sep(C);
    EmitBodyStr(C, Name, True);
  End;
  For K := 0 To C^.FSecN - 1 Do
  Begin
    Sc := @C^.FSec[K];
    Sep(C);
    Fs := FileSize(Name);
    If Fs < 0 Then Fs := 0;
    Off := 0; Len := 0; Built := False;
    Kind := Sc^.Kind;
    If (Sc^.Part <> '') And ((Kind = SkHeader) Or (Kind = SkText) Or (Kind = SkFields) Or (Kind = SkFieldsNot)) Then
      Kind := -1;
    Case Kind Of
      SkFull : Len := Fs;
      SkHeader :
        Begin
          ReadHdr(Name);
          Len := MinI(HdrLen, Fs);
        End;
      SkText :
        Begin
          ReadHdr(Name);
          Off := MinI(HdrLen, Fs); Len := Fs - Off;
        End;
      SkFields, SkFieldsNot :
        Begin
          ReadHdr(Name);
          BuildFields(Sc^.Fields, Kind = SkFieldsNot);
          Len := FieldN; Built := True;
        End;
      SkPart, SkMime :
        If MimeParse(Name) Then
        Begin
          P := PartFind(Sc^.Part);
          If P >= 0 Then
          Begin
            If Kind = SkPart Then
            Begin
              Off := MpBs[P]; Len := MpBe[P] - MpBs[P];
            End
            Else
            Begin
              Off := MpHs[P]; Len := MpBs[P] - MpHs[P];
            End;
          End;
        End;
    End;
    If Len < 0 Then Len := 0;
    If Sc^.POff >= 0 Then
    Begin
      Sh := MinI(Sc^.POff, Len);
      Off := Off + Sh;
      Len := MinI(Sc^.PLen, Len - Sh);
      If Built Then
      Begin
        For P := 0 To Len - 1 Do FieldBuf[P] := FieldBuf[P + Sh];
        Off := 0;
      End;
    End;
    Emit(C, Sc^.Lbl + ' {' + IStr(Len) + '}' + Crlf);
    If Built Then EmitB(C, @FieldBuf, Len) Else EmitFile(C, Name, Off, Len, False);
    If Kind = SkFull Then
    Begin
      Inc(StMsgOut);
      Inc(C^.MsgOut);
    End;
  End;
  Emit(C, ')' + Crlf);
End;

{ ecrire les drapeaux changes par la session (bit 64) dans l'index }
Procedure FlagsWrite(C : PCli);
Var K, J : LongInt; Ch : Boolean;
Begin
  Ch := False;
  For K := 0 To C^.SN - 1 Do If (C^.SFlg[K] And 64) <> 0 Then Ch := True;
  If Not Ch Then Exit;
  Dummy := Ord(IdxLoad(C^.FPath));
  For K := 0 To C^.SN - 1 Do
    If (C^.SFlg[K] And 64) <> 0 Then
    Begin
      J := IdxFind(C^.SUid[K]);
      If J >= 0 Then IxFlg[J] := (IxFlg[J] And FRecent) Or (C^.SFlg[K] And 31);
      C^.SFlg[K] := C^.SFlg[K] And Not 64;
    End;
  Dummy := Ord(IdxSave(C^.FPath));
End;

Procedure FetchStep(C : PCli);
Begin
  While (C^.JPos < C^.SN) And (OutFree(C) >= 8192) And (C^.PcN <= MaxPc - 4) And Not C^.Quit Do
  Begin
    If InSet(C, C^.JPos) Then FetchOne(C, C^.JPos);
    Inc(C^.JPos);
  End;
  If C^.JPos >= C^.SN Then
  Begin
    If C^.JDirty Then FlagsWrite(C);
    C^.Job := JbNone;
    If C^.JUid Then Tagged(C, 'OK', 'UID FETCH termine') Else Tagged(C, 'OK', 'FETCH termine');
  End;
End;

{ ==================================================================== }
{ IMAP : SEARCH                                                         }
{ ==================================================================== }

Const
  MaxSn = 64;
  SnAll = 0; SnFlagOn = 1; SnFlagOff = 2; SnNew = 3; SnOld = 4; SnLarger = 5; SnSmaller = 6; SnSeq = 7; SnUid = 8;
  SnHdr = 9; SnBody = 10; SnText = 11; SnBefore = 12; SnOn = 13; SnSince = 14; SnNot = 15; SnOr = 16; SnAnd = 17;
  SnNone = 18;

Var
  SnN, SrN : LongInt;
  SnK, SnA, SnB, SnV : Array[0..MaxSn - 1] Of LongInt;
  SnS, SnT : Array[0..MaxSn - 1] Of String[100];
  SrLo, SrHi : Array[0..MaxRng - 1] Of LongInt;
  SrTmpN : LongInt;
  SrTmpLo, SrTmpHi : Array[0..MaxRng - 1] Of LongInt;

Function SNew(K : LongInt) : LongInt;
Begin
  If SnN >= MaxSn Then
  Begin
    TkErr := True;
    SNew := 0;
    Exit;
  End;
  SnK[SnN] := K; SnA[SnN] := -1; SnB[SnN] := -1; SnV[SnN] := 0; SnS[SnN] := ''; SnT[SnN] := '';
  SNew := SnN;
  Inc(SnN);
End;

Function SKey : LongInt; Forward;

{ cles jusqu'a la parenthese fermante ou la fin : ET }
Function SList(Paren : Boolean) : LongInt;
Var R, K, A : LongInt;
Begin
  R := -1;
  While Not TkErr Do
  Begin
    TkSp;
    If TkEnd Then Break;
    If Paren And (TkCh = ')') Then
    Begin
      Inc(TkP);
      Paren := False;
      Break;
    End;
    K := SKey;
    If R < 0 Then R := K
    Else
    Begin
      A := SNew(SnAnd);
      SnA[A] := R; SnB[A] := K;
      R := A;
    End;
  End;
  If Paren Then TkErr := True;
  If R < 0 Then R := SNew(SnAll);
  SList := R;
End;

Function SDate : LongInt;
Var S : String; T : LongInt;
Begin
  If Not TkAStr(S) Then TkErr := True;
  T := ParseImapDate(S);
  If T < 0 Then TkErr := True;
  SDate := T;
End;

Function SKey : LongInt;
Var A, R, K : LongInt; W, S : String;
Begin
  TkSp;
  If TkCh = '(' Then
  Begin
    Inc(TkP);
    SKey := SList(True);
    Exit;
  End;
  If TkCh In ['0'..'9', '*'] Then
  Begin
    R := SNew(SnSeq);
    If Not TkSet(SrTmpN, SrTmpLo, SrTmpHi, MaxRng) Then TkErr := True;
    SnV[R] := SrN; SnA[R] := SrTmpN;
    For K := 0 To SrTmpN - 1 Do
      If SrN < MaxRng Then
      Begin
        SrLo[SrN] := SrTmpLo[K]; SrHi[SrN] := SrTmpHi[K];
        Inc(SrN);
      End
      Else TkErr := True;
    SKey := R;
    Exit;
  End;
  W := UpStr(TkAtom);
  R := -1;
  If W = 'ALL' Then R := SNew(SnAll)
  Else If (W = 'ANSWERED') Or (W = 'DELETED') Or (W = 'DRAFT') Or (W = 'FLAGGED') Or (W = 'SEEN') Or (W = 'RECENT') Then
  Begin
    R := SNew(SnFlagOn);
    SnV[R] := FlagsOf('\' + W);
    If W = 'RECENT' Then SnV[R] := FRecent;
  End
  Else If (W = 'UNANSWERED') Or (W = 'UNDELETED') Or (W = 'UNDRAFT') Or (W = 'UNFLAGGED') Or (W = 'UNSEEN') Then
  Begin
    R := SNew(SnFlagOff);
    SnV[R] := FlagsOf('\' + Copy(W, 3, 20));
  End
  Else If W = 'NEW' Then R := SNew(SnNew)
  Else If W = 'OLD' Then R := SNew(SnOld)
  Else If (W = 'LARGER') Or (W = 'SMALLER') Then
  Begin
    If W = 'LARGER' Then R := SNew(SnLarger) Else R := SNew(SnSmaller);
    SnV[R] := SVal(TkAtom, -1);
    If SnV[R] < 0 Then TkErr := True;
  End
  Else If (W = 'FROM') Or (W = 'TO') Or (W = 'CC') Or (W = 'BCC') Or (W = 'SUBJECT') Then
  Begin
    R := SNew(SnHdr);
    SnS[R] := W;
    If Not TkAStr(S) Then TkErr := True;
    SnT[R] := UpStr(Copy(S, 1, 100));
  End
  Else If W = 'HEADER' Then
  Begin
    R := SNew(SnHdr);
    If Not TkAStr(S) Then TkErr := True;
    SnS[R] := UpStr(Copy(S, 1, 100));
    If Not TkAStr(S) Then S := '';
    SnT[R] := UpStr(Copy(S, 1, 100));
  End
  Else If (W = 'BODY') Or (W = 'TEXT') Then
  Begin
    If W = 'BODY' Then R := SNew(SnBody) Else R := SNew(SnText);
    If Not TkAStr(S) Then TkErr := True;
    SnT[R] := UpStr(Copy(S, 1, 100));
  End
  Else If (W = 'BEFORE') Or (W = 'SENTBEFORE') Then
  Begin
    R := SNew(SnBefore);
    SnV[R] := SDate;
  End
  Else If (W = 'ON') Or (W = 'SENTON') Then
  Begin
    R := SNew(SnOn);
    SnV[R] := SDate;
  End
  Else If (W = 'SINCE') Or (W = 'SENTSINCE') Then
  Begin
    R := SNew(SnSince);
    SnV[R] := SDate;
  End
  Else If W = 'NOT' Then
  Begin
    R := SNew(SnNot);
    SnA[R] := SKey;
  End
  Else If W = 'OR' Then
  Begin
    R := SNew(SnOr);
    A := SKey;
    SnA[R] := A;
    SnB[R] := SKey;
  End
  Else If W = 'UID' Then
  Begin
    R := SNew(SnUid);
    If Not TkSet(SrTmpN, SrTmpLo, SrTmpHi, MaxRng) Then TkErr := True;
    SnV[R] := SrN; SnA[R] := SrTmpN;
    For K := 0 To SrTmpN - 1 Do
      If SrN < MaxRng Then
      Begin
        SrLo[SrN] := SrTmpLo[K]; SrHi[SrN] := SrTmpHi[K];
        Inc(SrN);
      End
      Else TkErr := True;
  End
  Else If W = 'KEYWORD' Then
  Begin
    R := SNew(SnNone);
    S := TkAtom;
  End
  Else If W = 'UNKEYWORD' Then
  Begin
    R := SNew(SnAll);
    S := TkAtom;
  End
  Else TkErr := True;
  If R < 0 Then R := 0;
  SKey := R;
End;

{ le texte T (majuscules) est-il dans le fichier, de Off a Off+Len ? }
Function FileHas(Name, T : String; Off, Len : LongInt) : Boolean;
Var H, N, K, J, M, Keep : LongInt; Ok : Boolean;
Begin
  FileHas := False;
  M := Length(T);
  If M = 0 Then
  Begin
    FileHas := True;
    Exit;
  End;
  If Not POpenRead(Name, H) Then Exit;
  If Not PSeek(H, Off) Then
  Begin
    PClose(H);
    Exit;
  End;
  Keep := 0;
  While Len > 0 Do
  Begin
    N := PRead(H, @ScanBuf[Keep], MinI(SizeOf(ScanBuf) - Keep, Len));
    If N <= 0 Then Break;
    Len := Len - N;
    N := N + Keep;
    For K := 0 To N - M Do
      If UpC(ScanBuf[K]) = Ord(T[1]) Then
      Begin
        Ok := True;
        For J := 2 To M Do If UpC(ScanBuf[K + J - 1]) <> Ord(T[J]) Then Ok := False;
        If Ok Then
        Begin
          PClose(H);
          FileHas := True;
          Exit;
        End;
      End;
    { garder la fin (le texte peut etre a cheval sur deux blocs) }
    Keep := MinI(M - 1, N);
    For K := 0 To Keep - 1 Do ScanBuf[K] := ScanBuf[N - Keep + K];
  End;
  PClose(H);
End;

Function SEval(C : PCli; N, I : LongInt) : Boolean;
Var F, D : LongInt; Name, V : String;
Begin
  SEval := False;
  If (N < 0) Or (N >= SnN) Then Exit;
  F := C^.SFlg[I];
  D := C^.SDate[I];
  Case SnK[N] Of
    SnAll : SEval := True;
    SnNone : SEval := False;
    SnFlagOn : SEval := (F And SnV[N]) <> 0;
    SnFlagOff : SEval := (F And SnV[N]) = 0;
    SnNew : SEval := ((F And FRecent) <> 0) And ((F And FSeen) = 0);
    SnOld : SEval := (F And FRecent) = 0;
    SnLarger : SEval := C^.SSize[I] > SnV[N];
    SnSmaller : SEval := C^.SSize[I] < SnV[N];
    SnSeq : SEval := InSetOf(C, I, False, SnA[N], SrLo[SnV[N]], SrHi[SnV[N]]);
    SnUid : SEval := InSetOf(C, I, True, SnA[N], SrLo[SnV[N]], SrHi[SnV[N]]);
    SnBefore : SEval := D < SnV[N];
    SnOn : SEval := (D >= SnV[N]) And (D < SnV[N] + 86400);
    SnSince : SEval := D >= SnV[N];
    SnNot : SEval := Not SEval(C, SnA[N], I);
    SnOr : SEval := SEval(C, SnA[N], I) Or SEval(C, SnB[N], I);
    SnAnd : SEval := SEval(C, SnA[N], I) And SEval(C, SnB[N], I);
    SnHdr :
      Begin
        Name := MsgFile(C^.FPath, C^.SUid[I]);
        ReadHdr(Name);
        V := UpStr(HdrGet(SnS[N]));
        If SnT[N] = '' Then SEval := V <> '' Else SEval := Pos(SnT[N], V) > 0;
      End;
    SnBody :
      Begin
        Name := MsgFile(C^.FPath, C^.SUid[I]);
        ReadHdr(Name);
        SEval := FileHas(Name, SnT[N], HdrLen, MaxI(0, C^.SSize[I] - HdrLen));
      End;
    SnText :
      Begin
        Name := MsgFile(C^.FPath, C^.SUid[I]);
        SEval := FileHas(Name, SnT[N], 0, C^.SSize[I]);
      End;
  End;
End;

{ ==================================================================== }
{ IMAP : etat du dossier choisi, commandes                              }
{ ==================================================================== }

{ rapprocher la session de l'index : EXPUNGE (si permis), FETCH FLAGS
  des drapeaux changes ailleurs, EXISTS et RECENT des nouveaux messages }
Procedure Sync(C : PCli; AllowExp : Boolean);
Var I, J, W, Nf, Added, Rc : LongInt; Dirty : Boolean;
Begin
  If C^.Stage <> 2 Then Exit;
  C^.LastGen := GenCtr;
  Dummy := Ord(IdxLoad(C^.FPath));
  If IxValid <> C^.SValid Then
  Begin
    { dossier supprime puis recree : la session ne le voit plus }
    If AllowExp Then
      While C^.SN > 0 Do
      Begin
        EmitLn(C, '* ' + IStr(C^.SN) + ' EXPUNGE');
        Dec(C^.SN);
      End;
    Exit;
  End;
  J := 0; W := 0; Dirty := False;
  For I := 0 To C^.SN - 1 Do
  Begin
    While (J < IxN) And (IxUid[J] < C^.SUid[I]) Do Inc(J);
    If (J < IxN) And (IxUid[J] = C^.SUid[I]) Then
    Begin
      Nf := (IxFlg[J] And 31) Or (C^.SFlg[I] And (FRecent Or 64));
      C^.SUid[W] := C^.SUid[I]; C^.SSize[W] := C^.SSize[I]; C^.SDate[W] := C^.SDate[I];
      If ((Nf Xor C^.SFlg[I]) And 31) <> 0 Then
      Begin
        If (C^.SFlg[I] And 64) = 0 Then
        Begin
          C^.SFlg[W] := Nf;
          EmitLn(C, '* ' + IStr(W + 1) + ' FETCH (FLAGS ' + FlagsStr(Nf And 63) + ')');
        End
        Else C^.SFlg[W] := C^.SFlg[I];
      End
      Else C^.SFlg[W] := C^.SFlg[I];
      Inc(W); Inc(J);
    End
    Else If AllowExp Then EmitLn(C, '* ' + IStr(W + 1) + ' EXPUNGE')
    Else
    Begin
      C^.SUid[W] := C^.SUid[I]; C^.SSize[W] := C^.SSize[I]; C^.SDate[W] := C^.SDate[I]; C^.SFlg[W] := C^.SFlg[I];
      Inc(W);
    End;
  End;
  C^.SN := W;
  Added := 0;
  While (J < IxN) And (C^.SN < MaxMsg) Do
  Begin
    If (C^.SN = 0) Or (IxUid[J] > C^.SUid[C^.SN - 1]) Then
    Begin
      C^.SUid[C^.SN] := IxUid[J]; C^.SSize[C^.SN] := IxSize[J]; C^.SDate[C^.SN] := IxDate[J];
      C^.SFlg[C^.SN] := IxFlg[J] And 63;
      If ((IxFlg[J] And FRecent) <> 0) And Not C^.RdOnly Then
      Begin
        IxFlg[J] := IxFlg[J] And Not FRecent;
        Dirty := True;
      End;
      Inc(C^.SN);
      Inc(Added);
    End;
    Inc(J);
  End;
  If Dirty Then Dummy := Ord(IdxSave(C^.FPath));
  If Added > 0 Then
  Begin
    Rc := 0;
    For I := 0 To C^.SN - 1 Do If (C^.SFlg[I] And FRecent) <> 0 Then Inc(Rc);
    EmitLn(C, '* ' + IStr(C^.SN) + ' EXISTS');
    EmitLn(C, '* ' + IStr(Rc) + ' RECENT');
  End;
  C^.LastGen := GenCtr;
End;

Procedure Caps(C : PCli);
Begin
  EmitLn(C, '* CAPABILITY IMAP4rev1 LITERAL+ IDLE NAMESPACE UIDPLUS AUTH=PLAIN');
End;

Procedure ImapLoginTry(C : PCli; U, P : String);
Var Ex, Di : String;
Begin
  If UserCheck(U, P, Ex, Di) Then
  Begin
    AuthOk(C, Ex, Di);
    C^.Stage := 1;
    Tagged(C, 'OK', '[CAPABILITY IMAP4rev1 LITERAL+ IDLE NAMESPACE UIDPLUS AUTH=PLAIN] Identification reussie');
  End
  Else AuthFail(C, U, C^.Tag + ' NO [AUTHENTICATIONFAILED] Identification refusee');
  FillChar(P, SizeOf(P), 0);
End;

{ --- dossiers --- }

{ motif de LIST : * tout, % tout sauf / }
Function WMatch(Pat, S : String; Pi, Si : LongInt) : Boolean;
Var K : LongInt;
Begin
  While Pi <= Length(Pat) Do
  Begin
    If Pat[Pi] = '*' Then
    Begin
      For K := Si To Length(S) + 1 Do
        If WMatch(Pat, S, Pi + 1, K) Then
        Begin
          WMatch := True;
          Exit;
        End;
      WMatch := False;
      Exit;
    End;
    If Pat[Pi] = '%' Then
    Begin
      K := Si;
      While True Do
      Begin
        If WMatch(Pat, S, Pi + 1, K) Then
        Begin
          WMatch := True;
          Exit;
        End;
        If (K > Length(S)) Or (S[K] = '/') Then Break;
        Inc(K);
      End;
      WMatch := False;
      Exit;
    End;
    If (Si > Length(S)) Or (Pat[Pi] <> S[Si]) Then
    Begin
      WMatch := False;
      Exit;
    End;
    Inc(Pi); Inc(Si);
  End;
  WMatch := Si > Length(S);
End;

Function HasKids(K : LongInt) : Boolean;
Var J : LongInt;
Begin
  HasKids := False;
  For J := 0 To FoN - 1 Do
    If Copy(FoName[J], 1, Length(FoName[K]) + 1) = FoName[K] + '/' Then HasKids := True;
End;

Procedure DoList(C : PCli; Sub : Boolean);
Var Ref, Pat, Nm, A : String; K : LongInt;
Begin
  If Not TkAStr(Ref) Then Ref := '';
  If Not TkAStr(Pat) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : LIST reference motif');
    Exit;
  End;
  If Sub Then A := 'LSUB' Else A := 'LIST';
  If (Pat = '') And Not Sub Then
  Begin
    EmitLn(C, '* LIST (\Noselect) "/" ""');
    Tagged(C, 'OK', 'LIST termine');
    Exit;
  End;
  If (Pat <> '') And (Pat[1] <> '/') Then Pat := Ref + Pat;
  FoLoad(C^.APath);
  If UpStr(Copy(Pat, 1, 5)) = 'INBOX' Then Pat := 'INBOX' + Copy(Pat, 6, 255);
  For K := 0 To FoN - 1 Do
  Begin
    Nm := FoName[K];
    If WMatch(Pat, Nm, 1, 1) And ((Not Sub) Or FoSub[K]) Then
    Begin
      If Sub Then EmitLn(C, '* LSUB () "/" ' + IQ(Nm))
      Else If HasKids(K) Then EmitLn(C, '* LIST (\HasChildren) "/" ' + IQ(Nm))
      Else EmitLn(C, '* LIST (\HasNoChildren) "/" ' + IQ(Nm));
    End;
  End;
  Tagged(C, 'OK', A + ' termine');
End;

{ creer un dossier et ceux qui le contiennent }
Function MkFolder(C : PCli; Nm : String) : Boolean;
Var K : LongInt; P : String;
Begin
  MkFolder := False;
  For K := 1 To Length(Nm) Do
    If Nm[K] = '/' Then
    Begin
      P := Copy(Nm, 1, K - 1);
      If FoFind(P) < 0 Then
        If FoAdd(C^.APath, P) < 0 Then Exit;
    End;
  If FoFind(Nm) >= 0 Then
  Begin
    MkFolder := True;
    Exit;
  End;
  MkFolder := FoAdd(C^.APath, Nm) >= 0;
End;

Procedure DoCreate(C : PCli);
Var Nm : String; K : LongInt;
Begin
  If Not TkAStr(Nm) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : CREATE dossier');
    Exit;
  End;
  While (Nm <> '') And (Nm[Length(Nm)] = '/') Do Delete(Nm, Length(Nm), 1);
  FoLoad(C^.APath);
  If FoFind(Nm) >= 0 Then Tagged(C, 'NO', '[ALREADYEXISTS] Le dossier existe deja')
  Else If Not FoNameOk(Nm) Then Tagged(C, 'NO', 'Nom de dossier invalide')
  Else
  Begin
    K := FoN;
    If MkFolder(C, Nm) Then
    Begin
      Tagged(C, 'OK', 'CREATE termine');
      LogMsg(Who(C) + ' : dossier ' + Clean(Nm) + ' cr'#130#130'.');
    End
    Else Tagged(C, 'NO', 'Impossible de creer le dossier (' + IStr(MaxFold) + ' au plus)');
    Dummy := K;
  End;
End;

Procedure DoDelete(C : PCli);
Var Nm : String; K, J : LongInt;
Begin
  If Not TkAStr(Nm) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : DELETE dossier');
    Exit;
  End;
  FoLoad(C^.APath);
  K := FoFind(Nm);
  If K = 0 Then Tagged(C, 'NO', 'INBOX ne peut pas etre supprime')
  Else If K < 0 Then Tagged(C, 'NO', '[NONEXISTENT] Dossier inexistant')
  Else If HasKids(K) Then Tagged(C, 'NO', 'Le dossier contient des sous-dossiers')
  Else
  Begin
    If (C^.Stage = 2) And (C^.FPath = C^.APath + '\' + FoDir[K]) Then C^.Stage := 1;
    PurgeDir(C^.APath + '\' + FoDir[K]);
    For J := K To FoN - 2 Do
    Begin
      FoDir[J] := FoDir[J + 1]; FoName[J] := FoName[J + 1]; FoSub[J] := FoSub[J + 1];
    End;
    Dec(FoN);
    Dummy := Ord(FoSave(C^.APath));
    Inc(GenCtr);
    Tagged(C, 'OK', 'DELETE termine');
    LogMsg(Who(C) + ' : dossier ' + Clean(Nm) + ' supprim'#130'.');
  End;
End;

Procedure DoRename(C : PCli);
Var A, B : String; K, J : LongInt;
Begin
  If Not (TkAStr(A) And TkAStr(B)) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : RENAME ancien nouveau');
    Exit;
  End;
  FoLoad(C^.APath);
  K := FoFind(A);
  If K = 0 Then Tagged(C, 'NO', 'INBOX ne peut pas etre renomme')
  Else If K < 0 Then Tagged(C, 'NO', '[NONEXISTENT] Dossier inexistant')
  Else If FoFind(B) >= 0 Then Tagged(C, 'NO', '[ALREADYEXISTS] Le nouveau nom existe deja')
  Else If (Not FoNameOk(B)) Or (Copy(B, 1, Length(A) + 1) = A + '/') Then Tagged(C, 'NO', 'Nom de dossier invalide')
  Else
  Begin
    For J := 1 To FoN - 1 Do
      If Copy(FoName[J], 1, Length(A) + 1) = A + '/' Then FoName[J] := Copy(B + Copy(FoName[J], Length(A) + 1, 255), 1, 100);
    FoName[K] := B;
    Dummy := Ord(FoSave(C^.APath));
    { dossiers qui contiennent le nouveau nom }
    For J := 1 To Length(B) Do
      If (B[J] = '/') And (FoFind(Copy(B, 1, J - 1)) < 0) Then Dummy := FoAdd(C^.APath, Copy(B, 1, J - 1));
    If (C^.Stage = 2) And (C^.FName = A) Then C^.FName := B;
    Tagged(C, 'OK', 'RENAME termine');
  End;
End;

Procedure DoSubscribe(C : PCli; On_ : Boolean);
Var Nm : String; K : LongInt;
Begin
  If Not TkAStr(Nm) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : SUBSCRIBE dossier');
    Exit;
  End;
  FoLoad(C^.APath);
  K := FoFind(Nm);
  If K < 0 Then Tagged(C, 'NO', 'Dossier inexistant')
  Else
  Begin
    If K > 0 Then
    Begin
      FoSub[K] := On_;
      Dummy := Ord(FoSave(C^.APath));
    End;
    If On_ Then Tagged(C, 'OK', 'SUBSCRIBE termine') Else Tagged(C, 'OK', 'UNSUBSCRIBE termine');
  End;
End;

Procedure DoStatus(C : PCli);
Var Nm, It, W, R : String; K, J, N : LongInt;
Begin
  If Not (TkAStr(Nm) And TkList(It)) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : STATUS dossier (elements)');
    Exit;
  End;
  FoLoad(C^.APath);
  K := FoFind(Nm);
  If K < 0 Then
  Begin
    Tagged(C, 'NO', '[NONEXISTENT] Dossier inexistant');
    Exit;
  End;
  Dummy := Ord(IdxLoad(C^.APath + '\' + FoDir[K]));
  R := '';
  It := UpStr(It) + ' ';
  W := '';
  For J := 1 To Length(It) Do
    If It[J] = ' ' Then
    Begin
      N := -1;
      If W = 'MESSAGES' Then N := IxN
      Else If W = 'UIDNEXT' Then N := IxNext
      Else If W = 'UIDVALIDITY' Then N := IxValid
      Else If (W = 'RECENT') Or (W = 'UNSEEN') Then
      Begin
        N := 0;
        For K := 0 To IxN - 1 Do
          If ((W = 'RECENT') And ((IxFlg[K] And FRecent) <> 0)) Or ((W = 'UNSEEN') And ((IxFlg[K] And FSeen) = 0)) Then
            Inc(N);
      End;
      If N >= 0 Then R := R + ' ' + W + ' ' + IStr(N);
      W := '';
    End
    Else W := W + It[J];
  EmitLn(C, '* STATUS ' + IQ(Nm) + ' (' + Copy(R, 2, 255) + ')');
  Tagged(C, 'OK', 'STATUS termine');
End;

Procedure DoSelect(C : PCli; Ro : Boolean);
Var Nm : String; K, Rc, Un : LongInt; Dirty : Boolean;
Begin
  If Not TkAStr(Nm) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : SELECT dossier');
    Exit;
  End;
  If C^.Stage = 2 Then FlagsWrite(C);
  C^.Stage := 1;
  FoLoad(C^.APath);
  K := FoFind(Nm);
  If K < 0 Then
  Begin
    Tagged(C, 'NO', '[NONEXISTENT] Dossier inexistant');
    Exit;
  End;
  SnapLoad(C, C^.APath + '\' + FoDir[K], False);
  C^.FName := FoName[K];
  C^.RdOnly := Ro;
  Rc := 0; Un := 0; Dirty := False;
  For K := 0 To C^.SN - 1 Do
  Begin
    If (C^.SFlg[K] And FRecent) <> 0 Then Inc(Rc);
    If ((C^.SFlg[K] And FSeen) = 0) And (Un = 0) Then Un := K + 1;
  End;
  { \Recent : cette session seulement (les messages ne sont plus nouveaux
    pour les suivantes) }
  If (Rc > 0) And Not Ro Then
  Begin
    For K := 0 To IxN - 1 Do
      If (IxFlg[K] And FRecent) <> 0 Then
      Begin
        IxFlg[K] := IxFlg[K] And Not FRecent;
        Dirty := True;
      End;
    If Dirty Then Dummy := Ord(IdxSave(C^.FPath));
  End;
  EmitLn(C, '* FLAGS (\Answered \Flagged \Deleted \Seen \Draft)');
  If Ro Then EmitLn(C, '* OK [PERMANENTFLAGS ()] Lecture seule')
  Else EmitLn(C, '* OK [PERMANENTFLAGS (\Answered \Flagged \Deleted \Seen \Draft)] Drapeaux permanents');
  EmitLn(C, '* ' + IStr(C^.SN) + ' EXISTS');
  EmitLn(C, '* ' + IStr(Rc) + ' RECENT');
  If Un > 0 Then EmitLn(C, '* OK [UNSEEN ' + IStr(Un) + '] Premier message non lu');
  EmitLn(C, '* OK [UIDVALIDITY ' + IStr(C^.SValid) + '] UID valides');
  EmitLn(C, '* OK [UIDNEXT ' + IStr(C^.SNext) + '] UID suivant');
  C^.Stage := 2;
  C^.LastGen := GenCtr;
  C^.Activity := Clean(Copy(C^.FName, 1, 40));
  If Ro Then Tagged(C, 'OK', '[READ-ONLY] EXAMINE termine') Else Tagged(C, 'OK', '[READ-WRITE] SELECT termine');
End;

{ effacer les messages \Deleted (UidOnly : ceux de l'ensemble JLo/JHi) }
Function Expunge(C : PCli; UidOnly : Boolean) : LongInt;
Var K, N, D, S : LongInt; Del : Boolean;
Begin
  FlagsWrite(C);
  Dummy := Ord(IdxLoad(C^.FPath));
  N := 0; D := 0;
  For K := 0 To IxN - 1 Do
  Begin
    Del := (IxFlg[K] And FDel) <> 0;
    If Del And UidOnly Then
    Begin
      Del := False;
      For S := 0 To C^.SN - 1 Do
        If (C^.SUid[S] = IxUid[K]) And InSetOf(C, S, True, C^.JRngN, C^.JLo, C^.JHi) Then Del := True;
    End;
    If Del Then
    Begin
      Dummy := Ord(PDelete(MsgFile(C^.FPath, IxUid[K])));
      Inc(D);
    End
    Else
    Begin
      IxUid[N] := IxUid[K]; IxFlg[N] := IxFlg[K]; IxSize[N] := IxSize[K]; IxDate[N] := IxDate[K];
      Inc(N);
    End;
  End;
  If D > 0 Then
  Begin
    IxN := N;
    Dummy := Ord(IdxSave(C^.FPath));
    LogMsg(Who(C) + ' : ' + IStr(D) + ' message(s) effac'#130'(s) de ' + Clean(C^.FName) + '.');
  End;
  Expunge := D;
End;

Procedure DoStore(C : PCli);
Var Op, L : String; K, F, Nf : LongInt; Silent : Boolean; Mode : LongInt;
Begin
  If Not TkSet(C^.JRngN, C^.JLo, C^.JHi, MaxRng) Then
  Begin
    Tagged(C, 'BAD', 'Ensemble de messages invalide');
    Exit;
  End;
  Op := UpStr(TkAtom);
  Mode := 0;
  If (Op <> '') And (Op[1] = '+') Then
  Begin
    Mode := 1;
    Delete(Op, 1, 1);
  End
  Else If (Op <> '') And (Op[1] = '-') Then
  Begin
    Mode := 2;
    Delete(Op, 1, 1);
  End;
  Silent := Op = 'FLAGS.SILENT';
  If (Op <> 'FLAGS') And Not Silent Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : STORE ensemble [+|-]FLAGS[.SILENT] (drapeaux)');
    Exit;
  End;
  If Not TkList(L) Then L := '';
  If C^.RdOnly Then
  Begin
    Tagged(C, 'NO', 'Dossier en lecture seule');
    Exit;
  End;
  F := FlagsOf(L);
  For K := 0 To C^.SN - 1 Do
    If InSet(C, K) Then
    Begin
      Nf := C^.SFlg[K] And 31;
      Case Mode Of
        0 : Nf := F;
        1 : Nf := Nf Or F;
        2 : Nf := Nf And Not F;
      End;
      If Nf <> (C^.SFlg[K] And 31) Then C^.SFlg[K] := (C^.SFlg[K] And (FRecent Or 64)) Or Nf Or 64;
      If Not Silent Then
      Begin
        If C^.JUid Then
          EmitLn(C, '* ' + IStr(K + 1) + ' FETCH (UID ' + IStr(C^.SUid[K]) + ' FLAGS ' + FlagsStr(C^.SFlg[K] And 63) + ')')
        Else EmitLn(C, '* ' + IStr(K + 1) + ' FETCH (FLAGS ' + FlagsStr(C^.SFlg[K] And 63) + ')');
      End;
    End;
  FlagsWrite(C);
  If C^.JUid Then Tagged(C, 'OK', 'UID STORE termine') Else Tagged(C, 'OK', 'STORE termine');
End;

Procedure DoCopy(C : PCli);
Var Nm, Dst : String; K, T, N, Uid0, Src0 : LongInt;
Begin
  If Not TkSet(C^.JRngN, C^.JLo, C^.JHi, MaxRng) Or Not TkAStr(Nm) Then
  Begin
    Tagged(C, 'BAD', 'Syntaxe : COPY ensemble dossier');
    Exit;
  End;
  FoLoad(C^.APath);
  K := FoFind(Nm);
  If K < 0 Then
  Begin
    Tagged(C, 'NO', '[TRYCREATE] Dossier inexistant');
    Exit;
  End;
  Dst := C^.APath + '\' + FoDir[K];
  T := 0;
  For K := 0 To C^.SN - 1 Do If InSet(C, K) Then T := T + C^.SSize[K];
  If OverQuota(C^.Acct, T) Then
  Begin
    Tagged(C, 'NO', '[OVERQUOTA] Quota depasse');
    Exit;
  End;
  Dummy := Ord(IdxLoad(Dst));
  Uid0 := IxNext; N := 0; Src0 := 0;
  For K := 0 To C^.SN - 1 Do
    If InSet(C, K) And (IxN < MaxMsg) Then
      If FileCopy(MsgFile(C^.FPath, C^.SUid[K]), MsgFile(Dst, IxNext)) Then
      Begin
        If N = 0 Then Src0 := C^.SUid[K];
        IxUid[IxN] := IxNext; IxFlg[IxN] := (C^.SFlg[K] And 31) Or FRecent; IxSize[IxN] := C^.SSize[K];
        IxDate[IxN] := C^.SDate[K];
        Inc(IxN); Inc(IxNext); Inc(N);
      End;
  Dummy := Ord(IdxSave(Dst));
  If N = 0 Then Tagged(C, 'OK', 'COPY termine (aucun message)')
  Else If N = 1 Then Tagged(C, 'OK', '[COPYUID ' + IStr(IxValid) + ' ' + IStr(Src0) + ' ' + IStr(Uid0) + '] COPY termine')
  Else Tagged(C, 'OK', 'COPY termine (' + IStr(N) + ' messages)');
End;

Procedure DoSearch(C : PCli);
Var R, K : LongInt; S : String;
Begin
  SnN := 0; SrN := 0; TkErr := False;
  TkSp;
  S := '';
  K := TkP;
  If UpStr(TkAtom) = 'CHARSET' Then
  Begin
    If Not TkAStr(S) Then TkErr := True;
    S := UpStr(S);
    If (S <> 'US-ASCII') And (S <> 'UTF-8') Then
    Begin
      Tagged(C, 'NO', '[BADCHARSET (US-ASCII UTF-8)] Jeu de caracteres non pris en charge');
      Exit;
    End;
  End
  Else TkP := K;
  R := SList(False);
  If TkErr Then
  Begin
    Tagged(C, 'BAD', 'Criteres de recherche invalides');
    Exit;
  End;
  Emit(C, '* SEARCH');
  For K := 0 To C^.SN - 1 Do
    If SEval(C, R, K) Then
    Begin
      If C^.JUid Then Emit(C, ' ' + IStr(C^.SUid[K])) Else Emit(C, ' ' + IStr(K + 1));
    End;
  Emit(C, Crlf);
  If C^.JUid Then Tagged(C, 'OK', 'UID SEARCH termine') Else Tagged(C, 'OK', 'SEARCH termine');
End;

Procedure DoFetch(C : PCli);
Begin
  If Not TkSet(C^.JRngN, C^.JLo, C^.JHi, MaxRng) Then
  Begin
    Tagged(C, 'BAD', 'Ensemble de messages invalide');
    Exit;
  End;
  If Not ParseFetch(C) Then
  Begin
    Tagged(C, 'BAD', 'Elements de FETCH invalides');
    Exit;
  End;
  { en-tetes et structure relus (les fichiers du cache peuvent avoir ete
    remplaces) }
  HdrName := ''; MimeName := '';
  C^.Job := JbFetch; C^.JPos := 0; C^.JDirty := False;
  FetchStep(C);
End;

{ --- APPEND : le litteral du message va dans un fichier temporaire --- }

{ debut d'APPEND (le litteral de N octets suit) ; Plus : litteral non synchronise }
Procedure AppendStart(C : PCli; N : LongInt; Plus : Boolean);
Var Nm, L : String; K, Sv : LongInt; Ok : Boolean;
Begin
  Ok := False;
  TkP := 0;
  C^.Tag := TkAtom;
  L := TkAtom;
  C^.DName := '';
  If Not TkAStr(Nm) Then Nm := '';
  C^.AppFlags := 0; C^.AppDate := NowUnix;
  TkSp;
  If TkCh = '(' Then
    If TkList(L) Then C^.AppFlags := FlagsOf(L);
  TkSp;
  If TkCh = '"' Then
  Begin
    If TkAStr(L) Then
    Begin
      K := ParseImapDate(L);
      If K > 0 Then C^.AppDate := K;
    End;
  End;
  C^.AppBox := Nm;
  C^.AppLeft := N;
  C^.DFile := -1;
  If C^.Stage < 1 Then Tagged(C, 'NO', 'Identifiez-vous d''abord')
  Else
  Begin
    FoLoad(C^.APath);
    K := FoFind(Nm);
    Sv := K;
    If K < 0 Then Tagged(C, 'NO', '[TRYCREATE] Dossier inexistant')
    Else If N Div 1024 >= CfgMaxKb Then Tagged(C, 'NO', '[LIMIT] Message trop gros')
    Else If OverQuota(C^.Acct, N) Then Tagged(C, 'NO', '[OVERQUOTA] Quota depasse')
    Else
    Begin
      C^.DName := TempName(C);
      If POpenWrite(C^.DName, 0, C^.DFile) Then
      Begin
        C^.AppBox := C^.APath + '\' + FoDir[Sv];
        Ok := True;
        If Not Plus Then EmitLn(C, '+ Pret pour le message');
      End
      Else
      Begin
        C^.DFile := -1;
        Tagged(C, 'NO', 'Erreur locale (fichier temporaire)');
      End;
    End;
  End;
  C^.WbN := 0;
  C^.DOver := Not Ok;
  { refus et litteral synchronise : le client n'envoie pas le message }
  If (Not Ok) And Not Plus Then C^.AppLeft := 0;
  C^.CmdN := 0;
  Inc(C^.Cmds);
  C^.Activity := 'APPEND ' + Clean(Copy(Nm, 1, 30));
  If Ok Or Plus Then C^.LitWant := -1;          { reste de la ligne a lire }
End;

Procedure AppendEnd(C : PCli);
Var Uid : LongInt;
Begin
  C^.LitWant := 0;
  If C^.DOver Then
  Begin
    If C^.DName <> '' Then Tagged(C, 'NO', 'Erreur d''ecriture du message');
    TempClose(C, True);
    Exit;
  End;
  TempClose(C, False);
  Uid := Deliver(C^.AppBox, C^.DName, C^.AppFlags Or FRecent, C^.AppDate);
  TempClose(C, True);
  If Uid > 0 Then
  Begin
    Tagged(C, 'OK', '[APPENDUID ' + IStr(IxValid) + ' ' + IStr(Uid) + '] APPEND termine');
    Inc(StMsgIn);
  End
  Else Tagged(C, 'NO', 'Impossible d''ajouter le message (dossier plein ?)');
End;

{ --- une commande complete (CmdB) --- }

Procedure ImapExec(C : PCli);
Var Cmd, U, P, S, L : String; K : LongInt;
Begin
  TkC := C; TkP := 0; TkErr := False;
  C^.Tag := TkAtom;
  If C^.Tag = '' Then
  Begin
    EmitLn(C, '* BAD Ligne vide');
    Exit;
  End;
  Cmd := UpStr(TkAtom);
  C^.JUid := False;
  If Cmd = 'UID' Then
  Begin
    C^.JUid := True;
    Cmd := UpStr(TkAtom);
  End;
  Inc(C^.Cmds);
  If (Cmd = 'LOGIN') Or (Cmd = 'AUTHENTICATE') Then C^.Activity := Cmd
  Else If C^.Stage < 2 Then C^.Activity := Clean(Copy(Cmd, 1, 40))
  Else C^.Activity := Clean(Copy(Cmd + ' ' + C^.FName, 1, 40));
  { dossier choisi : changements venus d'autres sessions }
  If (C^.Stage = 2) And (C^.LastGen <> GenCtr) And (Cmd <> 'FETCH') And (Cmd <> 'STORE') And (Cmd <> 'SEARCH') Then
    Sync(C, (Cmd = 'NOOP') Or (Cmd = 'CHECK') Or (Cmd = 'EXPUNGE'));
  If C^.JUid And (Cmd <> 'FETCH') And (Cmd <> 'STORE') And (Cmd <> 'SEARCH') And (Cmd <> 'COPY') And
     (Cmd <> 'EXPUNGE') Then
  Begin
    Tagged(C, 'BAD', 'UID : FETCH, STORE, SEARCH, COPY ou EXPUNGE');
    Exit;
  End;
  If Cmd = 'CAPABILITY' Then
  Begin
    Caps(C);
    Tagged(C, 'OK', 'CAPABILITY termine');
  End
  Else If Cmd = 'NOOP' Then Tagged(C, 'OK', 'NOOP termine')
  Else If Cmd = 'LOGOUT' Then
  Begin
    If C^.Stage = 2 Then FlagsWrite(C);
    EmitLn(C, '* BYE Serveur IMAP d''OS2-Zero : au revoir');
    Tagged(C, 'OK', 'LOGOUT termine');
    C^.Quit := True;
  End
  Else If C^.Stage = 0 Then
  Begin
    If Cmd = 'LOGIN' Then
    Begin
      If TkAStr(U) And TkAStr(P) Then ImapLoginTry(C, U, P)
      Else Tagged(C, 'BAD', 'Syntaxe : LOGIN utilisateur mot-de-passe');
      FillChar(P, SizeOf(P), 0);
    End
    Else If Cmd = 'AUTHENTICATE' Then
    Begin
      S := UpStr(TkAtom);
      If S <> 'PLAIN' Then Tagged(C, 'NO', 'Mecanisme non pris en charge (PLAIN)')
      Else
      Begin
        S := TkAtom;
        If S = '' Then
        Begin
          C^.AuthStep := 1;
          C^.AuthTag := C^.Tag;
          EmitLn(C, '+ ');
        End
        Else If B64Dec(S, L) And PlainSplit(L, U, P) Then ImapLoginTry(C, U, P)
        Else Tagged(C, 'BAD', 'AUTHENTICATE PLAIN mal forme');
      End;
      FillChar(S, SizeOf(S), 0); FillChar(P, SizeOf(P), 0); FillChar(L, SizeOf(L), 0);
    End
    Else If Cmd = 'STARTTLS' Then Tagged(C, 'BAD', 'STARTTLS non disponible')
    Else Tagged(C, 'BAD', 'Identifiez-vous d''abord (LOGIN)');
  End
  Else If (Cmd = 'LOGIN') Or (Cmd = 'AUTHENTICATE') Then Tagged(C, 'BAD', 'Deja identifie')
  Else If (Cmd = 'SELECT') Or (Cmd = 'EXAMINE') Then DoSelect(C, Cmd = 'EXAMINE')
  Else If Cmd = 'CREATE' Then DoCreate(C)
  Else If Cmd = 'DELETE' Then DoDelete(C)
  Else If Cmd = 'RENAME' Then DoRename(C)
  Else If Cmd = 'SUBSCRIBE' Then DoSubscribe(C, True)
  Else If Cmd = 'UNSUBSCRIBE' Then DoSubscribe(C, False)
  Else If Cmd = 'LIST' Then DoList(C, False)
  Else If Cmd = 'LSUB' Then DoList(C, True)
  Else If Cmd = 'STATUS' Then DoStatus(C)
  Else If Cmd = 'NAMESPACE' Then
  Begin
    EmitLn(C, '* NAMESPACE (("" "/")) NIL NIL');
    Tagged(C, 'OK', 'NAMESPACE termine');
  End
  Else If Cmd = 'IDLE' Then
  Begin
    C^.Idle := True;
    C^.IdleT := PTicks;
    C^.AuthTag := C^.Tag;
    EmitLn(C, '+ En attente (DONE pour finir)');
  End
  Else If Cmd = 'APPEND' Then Tagged(C, 'BAD', 'APPEND : litteral {n} attendu')
  Else If C^.Stage < 2 Then Tagged(C, 'BAD', 'Choisissez d''abord un dossier (SELECT)')
  Else If Cmd = 'CHECK' Then Tagged(C, 'OK', 'CHECK termine')
  Else If Cmd = 'CLOSE' Then
  Begin
    If Not C^.RdOnly Then Dummy := Expunge(C, False) Else FlagsWrite(C);
    C^.Stage := 1;
    C^.LastGen := GenCtr;
    Tagged(C, 'OK', 'CLOSE termine');
  End
  Else If Cmd = 'EXPUNGE' Then
  Begin
    If C^.RdOnly Then Tagged(C, 'NO', 'Dossier en lecture seule')
    Else If C^.JUid And Not TkSet(C^.JRngN, C^.JLo, C^.JHi, MaxRng) Then Tagged(C, 'BAD', 'Ensemble de UID invalide')
    Else
    Begin
      K := Expunge(C, C^.JUid);
      Sync(C, True);
      Tagged(C, 'OK', 'EXPUNGE termine');
    End;
  End
  Else If Cmd = 'SEARCH' Then DoSearch(C)
  Else If Cmd = 'FETCH' Then DoFetch(C)
  Else If Cmd = 'STORE' Then DoStore(C)
  Else If Cmd = 'COPY' Then DoCopy(C)
  Else Tagged(C, 'BAD', 'Commande inconnue');
  Dummy := K;
End;

{ reponse a AUTHENTICATE PLAIN (apres + ) }
Procedure ImapAuthLine(C : PCli; L : String);
Var S, U, P : String;
Begin
  C^.AuthStep := 0;
  C^.Tag := C^.AuthTag;
  L := Trim(L);
  If L = '*' Then Tagged(C, 'BAD', 'AUTHENTICATE annule')
  Else If B64Dec(L, S) And PlainSplit(S, U, P) Then ImapLoginTry(C, U, P)
  Else Tagged(C, 'BAD', 'AUTHENTICATE PLAIN mal forme');
  FillChar(S, SizeOf(S), 0); FillChar(P, SizeOf(P), 0); FillChar(L, SizeOf(L), 0);
End;

{ litteral a la fin de CmdB : n ou n+ entre accolades ; rend n (-1 : aucun) }
Function LitAtEnd(C : PCli; Var Plus : Boolean) : LongInt;
Var K, N, M : LongInt;
Begin
  LitAtEnd := -1;
  Plus := False;
  K := C^.CmdN - 1;
  If (K < 2) Or (C^.CmdB[K] <> 125) Then Exit;
  Dec(K);
  If C^.CmdB[K] = 43 Then
  Begin
    Plus := True;
    Dec(K);
  End;
  N := 0; M := 1;
  While (K >= 0) And (C^.CmdB[K] >= 48) And (C^.CmdB[K] <= 57) Do
  Begin
    If M > 100000000 Then Exit;
    N := N + (C^.CmdB[K] - 48) * M;
    M := M * 10;
    Dec(K);
  End;
  If (K < 0) Or (M = 1) Or (C^.CmdB[K] <> 123) Then Exit;
  LitAtEnd := N;
End;

{ nombre de mots (hors litteraux) : APPEND etiquette dossier ... }
Function IsAppend(C : PCli) : Boolean;
Var S : String;
Begin
  TkC := C; TkP := 0;
  S := TkAtom;
  S := UpStr(TkAtom);
  IsAppend := S = 'APPEND';
  If S = 'APPEND' Then
  Begin
    { le dossier doit etre complet avant le litteral du message }
    TkSp;
    IsAppend := TkP < C^.CmdN - 4;
    If (TkP < C^.CmdN) And (C^.CmdB[TkP] = 123) Then IsAppend := False;
  End;
End;

Procedure ImapInput(C : PCli);
Var E, N, K, L : LongInt; Plus : Boolean; S : String;
Begin
  While Not C^.Quit Do
  Begin
    { litteral d'APPEND : vers le fichier temporaire }
    If C^.AppLeft > 0 Then
    Begin
      N := MinI(C^.InN, C^.AppLeft);
      If N <= 0 Then Exit;
      If (C^.DFile >= 0) And Not C^.DOver Then WAdd(C, @C^.InB, N);
      C^.AppLeft := C^.AppLeft - N;
      InDrop(C, N);
      Continue;
    End;
    { petit litteral d'une commande : dans CmdB }
    If C^.LitWant > 0 Then
    Begin
      N := MinI(C^.InN, C^.LitWant);
      If N <= 0 Then Exit;
      For K := 0 To N - 1 Do
      Begin
        C^.CmdB[C^.CmdN] := C^.InB[K];
        Inc(C^.CmdN);
      End;
      C^.LitWant := C^.LitWant - N;
      InDrop(C, N);
      Continue;
    End;
    If C^.LitWant = 0 Then
      If Not (CanRun(C) Or C^.Idle) Then Exit;
    E := LineEnd(C);
    If E < 0 Then
    Begin
      If C^.InN >= InSz Then
      Begin
        C^.InN := 0; C^.CmdN := 0;
        EmitLn(C, '* BAD Ligne trop longue');
      End;
      Exit;
    End;
    L := E;
    If (L > 0) And (C^.InB[L - 1] = 13) Then Dec(L);
    { fin de la ligne d'APPEND (apres le message) }
    If C^.LitWant = -1 Then
    Begin
      InDrop(C, E + 1);
      AppendEnd(C);
      Continue;
    End;
    If C^.Idle Then
    Begin
      S := '';
      For K := 0 To MinI(L, 10) - 1 Do S := S + Chr(C^.InB[K]);
      InDrop(C, E + 1);
      If UpStr(Trim(S)) = 'DONE' Then
      Begin
        C^.Idle := False;
        C^.Tag := C^.AuthTag;
        Tagged(C, 'OK', 'IDLE termine');
      End
      Else EmitLn(C, '* BAD DONE attendu');
      Continue;
    End;
    If C^.AuthStep > 0 Then
    Begin
      S := '';
      For K := 0 To MinI(L, 255) - 1 Do S := S + Chr(C^.InB[K]);
      InDrop(C, E + 1);
      ImapAuthLine(C, S);
      FillChar(S, SizeOf(S), 0);
      Continue;
    End;
    If C^.CmdN + L + 2 > InSz Then
    Begin
      InDrop(C, E + 1);
      C^.CmdN := 0;
      EmitLn(C, '* BAD Commande trop longue');
      Continue;
    End;
    For K := 0 To L - 1 Do
    Begin
      C^.CmdB[C^.CmdN] := C^.InB[K];
      Inc(C^.CmdN);
    End;
    InDrop(C, E + 1);
    N := LitAtEnd(C, Plus);
    If N >= 0 Then
    Begin
      If IsAppend(C) Then AppendStart(C, N, Plus)
      Else If N > 65536 Then
      Begin
        C^.CmdN := 0;
        EmitLn(C, '* BAD Litteral trop grand');
        If Plus Then
        Begin
          { a jeter : le client l'envoie quand meme }
          C^.AppLeft := N; C^.DFile := -1; C^.DOver := True; C^.LitWant := -2;
        End;
      End
      Else
      Begin
        C^.CmdB[C^.CmdN] := 13; C^.CmdB[C^.CmdN + 1] := 10;
        C^.CmdN := C^.CmdN + 2;
        C^.LitWant := N;
        If Not Plus Then EmitLn(C, '+ Pret');
        If N = 0 Then C^.LitWant := 0;
      End;
      Continue;
    End;
    If C^.LitWant = -2 Then
    Begin
      C^.LitWant := 0;
      C^.CmdN := 0;
      Continue;
    End;
    ImapExec(C);
    C^.CmdN := 0;
  End;
End;

{ ==================================================================== }
{ Relais sortant (smarthost) et avis de non-remise                      }
{ ==================================================================== }

Var
  QueueN, QueueT, RelayTries, RelayFirst : LongInt;
  RelayMsg : String[120];

{ adresse d'un ordinateur (a.b.c.d ou nom) ; 0 : introuvable }
{$IFDEF OS2PC}
Function GetHostByName(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';

Function PeekL(A : LongInt) : LongInt;
Var P : PBytes;
Begin
  P := Pointer(A);
  PeekL := P^[0] Or (P^[1] Shl 8) Or (P^[2] Shl 16) Or (P^[3] Shl 24);
End;
{$ENDIF}

Function PResolve(S : String) : LongInt;
Var Ip : LongInt;
{$IFDEF OS2PC}
    H : LongInt; B : TZ;
{$ENDIF}
Begin
  PResolve := 0;
  S := Trim(S);
  If ParseIp(S, Ip) Then
  Begin
    PResolve := Ip;
    Exit;
  End;
  If LoStr(S) = 'localhost' Then
  Begin
    PResolve := $7F000001;
    Exit;
  End;
  {$IFDEF OS2PC}
  ZTo(S, B);
  H := GetHostByName(LongInt(@B));
  If H = 0 Then Exit;
  { hostent d'OS/2 : h_addr_list en +16 }
  Ip := PeekL(PeekL(PeekL(H + 16)));
  PResolve := ((Ip And 255) Shl 24) Or (((Ip Shr 8) And 255) Shl 16) Or (((Ip Shr 16) And 255) Shl 8) Or
              ((Ip Shr 24) And 255);
  {$ENDIF}
End;

{ avis de non-remise dans la boite de l'expediteur local }
Procedure Bounce(C : PCli; Why : String);
Var Lp, D, T, L : String; K, H, Hi, N, Uid : LongInt;
Begin
  If C^.MailFrom = '' Then
  Begin
    LogMsg('Relais : message sans exp'#130'diteur (<>) non remis, aucun avis.');
    Exit;
  End;
  K := -1;
  If LocalDomain(AddrDomain(C^.MailFrom)) Then
  Begin
    Lock;
    K := LocalUser(AddrLocal(C^.MailFrom));
    If K >= 0 Then
    Begin
      Lp := UName[K]; D := UDir[K];
    End;
    Unlock;
  End;
  If K < 0 Then
  Begin
    LogMsg('Relais : avis de non-remise impossible (exp'#130'diteur <' + Clean(C^.MailFrom) + '> non local).');
    Exit;
  End;
  T := DataDir + '\TEMP\BOUNCE.TMP';
  If Not POpenWrite(T, 0, H) Then Exit;
  L := 'Return-Path: <>' + Crlf + 'From: Serveur de courriel <MAILER-DAEMON@' + CfgHost + '>' + Crlf + 'To: <' +
       C^.MailFrom + '>' + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  L := 'Subject: Message non remis (Undelivered Mail Returned to Sender)' + Crlf + 'Date: ' + MailDate(NowUnix) + Crlf +
       'Message-ID: <' + Hex8(NowUnix) + Hex8(PTicks) + '@' + CfgHost + '>' + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  L := 'MIME-Version: 1.0' + Crlf + 'Content-Type: text/plain; charset=us-ascii' + Crlf + 'Auto-Submitted: auto-replied' +
       Crlf + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  L := 'Le Serveur de courriel d''OS2-Zero (' + CfgHost + ') n''a pas pu remettre votre message' + Crlf +
       'aux destinataires suivants :' + Crlf + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  For K := 0 To C^.NRcpt - 1 Do
    If Copy(C^.RAcct[K], 1, 1) = '5' Then
    Begin
      L := '  <' + C^.Rcpt[K] + '>' + Crlf;
      Dummy := PWrite(H, @L[1], Length(L));
    End;
  L := Crlf + 'Raison : ' + Why + Crlf + Crlf + '--- En-tete du message d''origine ---' + Crlf + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  { en-tete du message d'origine (8 Ko au plus) }
  If POpenRead(C^.RBase + '.EML', Hi) Then
  Begin
    N := PRead(Hi, @CopyBuf, 8192);
    PClose(Hi);
    If N > 0 Then
    Begin
      For K := 0 To N - 4 Do
        If (CopyBuf[K] = 13) And (CopyBuf[K + 1] = 10) And (CopyBuf[K + 2] = 13) And (CopyBuf[K + 3] = 10) Then
        Begin
          N := K + 2;
          Break;
        End;
      Dummy := PWrite(H, @CopyBuf, N);
    End;
  End;
  PClose(H);
  Uid := Deliver(BoxRoot + '\' + D + '\INBOX', T, FRecent, NowUnix);
  Dummy := Ord(PDelete(T));
  Inc(StBounce);
  If Uid > 0 Then LogMsg('Relais : avis de non-remise livr'#130' '#133' ' + Lp + '.');
End;

{ lire FILE\Qxxxxxxx.ENV }
Function EnvLoad(C : PCli; Base : String; Var Tries, Next, First : LongInt) : Boolean;
Var N, K : LongInt; L : String;
Begin
  EnvLoad := False;
  N := ReadSmall(Base + '.ENV', @FoRaw, SizeOf(FoRaw));
  If N <= 0 Then Exit;
  C^.MailFrom := ''; C^.NRcpt := 0; Tries := 0; Next := 0; First := NowUnix;
  L := '';
  For K := 0 To N Do
    If (K = N) Or (FoRaw[K] = 10) Then
    Begin
      L := Trim(L);
      If Copy(L, 1, 5) = 'FROM=' Then C^.MailFrom := Copy(L, 6, 100)
      Else If (Copy(L, 1, 3) = 'TO=') And (C^.NRcpt < MaxRcpt) Then
      Begin
        C^.Rcpt[C^.NRcpt] := Copy(L, 4, 100);
        C^.RAcct[C^.NRcpt] := '';
        Inc(C^.NRcpt);
      End
      Else If Copy(L, 1, 6) = 'TRIES=' Then Tries := SVal(Copy(L, 7, 20), 0)
      Else If Copy(L, 1, 5) = 'NEXT=' Then Next := SVal(Copy(L, 6, 20), 0)
      Else If Copy(L, 1, 6) = 'FIRST=' Then First := SVal(Copy(L, 7, 20), 0);
      L := '';
    End
    Else If (FoRaw[K] <> 13) And (Length(L) < 250) Then L := L + Chr(FoRaw[K]);
  EnvLoad := C^.NRcpt > 0;
End;

Procedure EnvSave(C : PCli; Tries, Next, First : LongInt);
Var H, K : LongInt; L : String;
Begin
  If Not POpenWrite(C^.RBase + '.ENV', 0, H) Then Exit;
  L := 'FROM=' + C^.MailFrom + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  For K := 0 To C^.NRcpt - 1 Do
    If Copy(C^.RAcct[K], 1, 1) = '4' Then
    Begin
      L := 'TO=' + C^.Rcpt[K] + Crlf;
      Dummy := PWrite(H, @L[1], Length(L));
    End;
  L := 'TRIES=' + IStr(Tries) + Crlf + 'NEXT=' + IStr(Next) + Crlf + 'FIRST=' + IStr(First) + Crlf;
  Dummy := PWrite(H, @L[1], Length(L));
  PClose(H);
End;

{ fin d'une tentative : destinataires acceptes (2), refuses (5) ou a
  reessayer (4 ou rien) }
Procedure RelayDone(C : PCli; Why : String);
Var K, Ok, Bad, Tmp : LongInt; Ch : String;
Begin
  Ok := 0; Bad := 0; Tmp := 0;
  For K := 0 To C^.NRcpt - 1 Do
  Begin
    If C^.RAcct[K] = '' Then C^.RAcct[K] := '4';
    Ch := Copy(C^.RAcct[K], 1, 1);
    If Ch = '2' Then Inc(Ok)
    Else If Ch = '5' Then Inc(Bad)
    Else
    Begin
      C^.RAcct[K] := '4';
      Inc(Tmp);
    End;
  End;
  Inc(RelayTries);
  If (Tmp > 0) And (RelayTries >= 48) Then
  Begin
    For K := 0 To C^.NRcpt - 1 Do If C^.RAcct[K] = '4' Then C^.RAcct[K] := '5';
    Bad := Bad + Tmp; Tmp := 0;
    Why := 'pas de r'#130'ponse favorable apr'#138's 48 essais (' + Why + ')';
  End;
  If Ok > 0 Then
  Begin
    Inc(StRelayed);
    LogMsg('Relais : message remis '#133' ' + CfgSmart + ' pour ' + IStr(Ok) + ' destinataire(s).');
  End;
  If Bad > 0 Then
  Begin
    If C^.RLine <> '' Then Why := C^.RLine;
    Inc(StRelayFail);
    LogMsg('Relais : ' + IStr(Bad) + ' destinataire(s) refus'#130'(s) : ' + Clean(Why) + '.');
    Bounce(C, Why);
  End;
  If Tmp > 0 Then
  Begin
    EnvSave(C, RelayTries, NowUnix + 300 * MinI(RelayTries, 6), RelayFirst);
    RelayMsg := 'nouvel essai dans ' + IStr(5 * MinI(RelayTries, 6)) + ' min';
    LogMsg('Relais : ' + IStr(Tmp) + ' destinataire(s) en attente (' + Clean(Why) + '), essai ' + IStr(RelayTries) + '.');
  End
  Else
  Begin
    Dummy := Ord(PDelete(C^.RBase + '.ENV'));
    Dummy := Ord(PDelete(C^.RBase + '.EML'));
    RelayMsg := 'envoi termin'#130;
  End;
  C^.RState := 0;
  C^.Quit := True;
End;

Procedure RelaySend(C : PCli; S : String; NextState : LongInt);
Begin
  EmitLn(C, S);
  C^.RState := NextState;
  C^.RT := PTicks;
End;

{ reponse complete du smarthost (code de la derniere ligne) }
Function StrOfBytes(P : PBytes; N : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To N - 1 Do S := S + Chr(P^[K]);
  StrOfBytes := S;
End;

Procedure RelayReply(C : PCli; Code : LongInt; Txt : String);
Var K, N : LongInt; Hd : Array[0..299] Of Byte;
Begin
  Case C^.RState Of
    1 :
      If Code = 220 Then RelaySend(C, 'EHLO ' + CfgHost, 2)
      Else RelayDone(C, IStr(Code) + ' ' + Txt);
    2 :
      If Code = 250 Then RelaySend(C, 'MAIL FROM:<' + C^.MailFrom + '>', 4)
      Else RelaySend(C, 'HELO ' + CfgHost, 3);
    3 :
      If Code = 250 Then RelaySend(C, 'MAIL FROM:<' + C^.MailFrom + '>', 4)
      Else RelayDone(C, IStr(Code) + ' ' + Txt);
    4 :
      If Code = 250 Then
      Begin
        C^.RIdx := 0; C^.ROk := 0;
        RelaySend(C, 'RCPT TO:<' + C^.Rcpt[0] + '>', 5);
      End
      Else
      Begin
        For K := 0 To C^.NRcpt - 1 Do C^.RAcct[K] := Chr(48 + Code Div 100);
        RelayDone(C, IStr(Code) + ' ' + Txt);
      End;
    5 :
      Begin
        C^.RAcct[C^.RIdx] := Chr(48 + MinI(5, MaxI(2, Code Div 100)));
        If Code Div 100 = 2 Then Inc(C^.ROk);
        If Code Div 100 = 5 Then C^.RLine := IStr(Code) + ' ' + Copy(Txt, 1, 80);
        Inc(C^.RIdx);
        If C^.RIdx < C^.NRcpt Then RelaySend(C, 'RCPT TO:<' + C^.Rcpt[C^.RIdx] + '>', 5)
        Else If C^.ROk > 0 Then RelaySend(C, 'DATA', 6)
        Else
        Begin
          EmitLn(C, 'QUIT');
          RelayDone(C, C^.RLine);
        End;
      End;
    6 :
      If Code = 354 Then
      Begin
        { Return-Path: n'est ajoute qu'a la remise finale : le retirer }
        K := 0;
        N := ReadSmall(C^.RBase + '.EML', @Hd, 300);
        If (N > 12) And (UpStr(Copy(StrOfBytes(@Hd, 12), 1, 12)) = 'RETURN-PATH:') Then
        Begin
          While (K < N - 1) And (Hd[K] <> 10) Do Inc(K);
          If Hd[K] = 10 Then Inc(K) Else K := 0;
        End;
        EmitFile(C, C^.RBase + '.EML', K, FileSize(C^.RBase + '.EML') - K, True);
        EmitEnd(C);
        C^.RState := 7;
        C^.RT := PTicks;
      End
      Else
      Begin
        For K := 0 To C^.NRcpt - 1 Do
          If C^.RAcct[K] = '2' Then C^.RAcct[K] := Chr(48 + MinI(5, MaxI(4, Code Div 100)));
        EmitLn(C, 'QUIT');
        RelayDone(C, IStr(Code) + ' ' + Txt);
      End;
    7 :
      Begin
        If Code Div 100 <> 2 Then
          For K := 0 To C^.NRcpt - 1 Do
            If C^.RAcct[K] = '2' Then C^.RAcct[K] := Chr(48 + MinI(5, MaxI(4, Code Div 100)));
        EmitLn(C, 'QUIT');
        RelayDone(C, IStr(Code) + ' ' + Txt);
      End;
  End;
End;

Procedure RelayPoll(C : PCli);
Var L : String; Code : LongInt;
Begin
  While (C^.RState > 0) And NextLine(C, L) Do
  Begin
    If (Length(L) >= 3) And (L[1] In ['1'..'5']) Then
    Begin
      Code := SVal(Copy(L, 1, 3), 0);
      If (Length(L) = 3) Or (L[4] <> '-') Then RelayReply(C, Code, Clean(Copy(L, 5, 100)));
    End;
  End;
  If (C^.RState > 0) And (PTicks - C^.RT > 120000) Then
  Begin
    C^.RState := 0;
    RelayDone(C, 'd'#130'lai d'''#130'passe avec ' + CfgSmart);
  End;
End;

{ nombre de messages en file ; lancer le suivant qui est du }
Procedure QueueScan(Force : Boolean);
Var F : TFind; Nm, Base : String; Sz, Mt, Tries, Next, First, Ip, S, K : LongInt; Dir : Boolean; C : PCli;
Begin
  QueueT := PTicks;
  C := @Cli[MaxCli];
  QueueN := 0; Base := '';
  If PFindOpen(F, DataDir + '\FILE') Then
  Begin
    While PFindNext(F, Nm, Sz, Mt, Dir) Do
      If (Not Dir) And (UpStr(Copy(Nm, Length(Nm) - 3, 4)) = '.ENV') Then
      Begin
        Inc(QueueN);
        If (Base = '') And Not C^.Used Then Base := DataDir + '\FILE\' + Copy(Nm, 1, Length(Nm) - 4);
      End;
    PFindClose(F);
  End;
  If C^.Used Or (Base = '') Then Exit;
  If CfgSmart = '' Then
  Begin
    RelayMsg := 'aucun relais sortant r'#130'gl'#130;
    Exit;
  End;
  { envoi demande : chaque message est du tout de suite (essais gardes) }
  If Force And PFindOpen(F, DataDir + '\FILE') Then
  Begin
    While PFindNext(F, Nm, Sz, Mt, Dir) Do
      If (Not Dir) And (UpStr(Copy(Nm, Length(Nm) - 3, 4)) = '.ENV') Then
      Begin
        C^.RBase := DataDir + '\FILE\' + Copy(Nm, 1, Length(Nm) - 4);
        If EnvLoad(C, C^.RBase, Tries, Next, First) Then
        Begin
          For K := 0 To C^.NRcpt - 1 Do C^.RAcct[K] := '4';
          EnvSave(C, Tries, 0, First);
        End;
      End;
    PFindClose(F);
  End;
  { le premier message du : un seul envoi a la fois }
  If PFindOpen(F, DataDir + '\FILE') Then
  Begin
    Base := '';
    While (Base = '') And PFindNext(F, Nm, Sz, Mt, Dir) Do
      If (Not Dir) And (UpStr(Copy(Nm, Length(Nm) - 3, 4)) = '.ENV') Then
      Begin
        C^.RBase := DataDir + '\FILE\' + Copy(Nm, 1, Length(Nm) - 4);
        If EnvLoad(C, C^.RBase, Tries, Next, First) And (Next <= NowUnix) Then Base := C^.RBase;
      End;
    PFindClose(F);
  End;
  If Base = '' Then Exit;
  If FileSize(Base + '.EML') < 0 Then
  Begin
    Dummy := Ord(PDelete(Base + '.ENV'));
    Exit;
  End;
  RelayTries := Tries; RelayFirst := First;
  C^.Svc := SvRelay; C^.Acct := ''; C^.InN := 0; C^.OutH := 0; C^.OutT := 0; C^.PcN := 0; C^.FH := -1;
  C^.Quit := False; C^.Dead := False; C^.WaitT := 0; C^.Job := JbNone; C^.DFile := -1; C^.DName := ''; C^.BytesIn := 0;
  C^.BytesOut := 0; C^.T0 := PTicks; C^.LastT := PTicks; C^.RLine := ''; C^.FLast := 10;
  For K := 0 To C^.NRcpt - 1 Do C^.RAcct[K] := '';
  C^.Used := True;
  Ip := PResolve(CfgSmart);
  S := -1;
  If Ip <> 0 Then S := PConnect(Ip, CfgSmartPort);
  C^.Sock := S;
  If S < 0 Then
  Begin
    If Ip = 0 Then RelayDone(C, 'ordinateur ' + CfgSmart + ' introuvable')
    Else RelayDone(C, 'connexion impossible '#133' ' + CfgSmart + ':' + IStr(CfgSmartPort));
    C^.Used := False;
    Exit;
  End;
  C^.Ip := Ip;
  C^.RState := 1; C^.RT := PTicks;
  RelayMsg := 'envoi en cours';
  LogMsg('Relais : connexion '#133' ' + CfgSmart + ':' + IStr(CfgSmartPort) + ' (' + IStr(C^.NRcpt) +
         ' destinataire(s), essai ' + IStr(Tries + 1) + ').');
End;

{ ==================================================================== }
{ Boucle du serveur : connexions, clients, file du relais               }
{ ==================================================================== }

Procedure CliPoll(C : PCli);
Var R, Lim : LongInt; L : String;
Begin
  { reponse differee (echec de l'identification) }
  If C^.WaitT <> 0 Then
    If PTicks - C^.WaitT >= 0 Then
    Begin
      C^.WaitT := 0;
      EmitLn(C, C^.WaitMsg);
      If C^.Fails >= CfgTries Then C^.Quit := True;
    End;
  Dummy := Ord(Drain(C));
  If (Not C^.Quit) And (C^.InN < InSz) Then
  Begin
    R := PRecv(C^.Sock, @C^.InB[C^.InN], InSz - C^.InN);
    If R > 0 Then
    Begin
      C^.InN := C^.InN + R;
      C^.LastT := PTicks;
      C^.BytesIn := C^.BytesIn + R;
      CountIn(R);
      RandStir(R Xor PTicks);
    End
    Else If (R = 0) Or (R = -2) Then
    Begin
      If C^.Svc = SvRelay Then
      Begin
        If C^.RState > 0 Then RelayDone(C, 'connexion coup'#130'e par ' + CfgSmart);
      End
      Else If C^.Svc = SvImap Then
      Begin
        If C^.Stage = 2 Then FlagsWrite(C);
      End;
      CliClose(C, 'connexion ferm'#130'e par le client');
      Exit;
    End;
  End;
  Case C^.Svc Of
    SvRelay : RelayPoll(C);
    SvSmtp, SvSubm :
      While Not C^.Quit Do
      Begin
        If C^.DataMode Then
        Begin
          SmtpData(C);
          If C^.DataMode Then Break;
          Continue;
        End;
        If Not CanRun(C) Then Break;
        If Not NextLine(C, L) Then
        Begin
          If C^.InN >= InSz Then
          Begin
            C^.InN := 0;
            EmitLn(C, '500 5.5.6 Ligne trop longue');
          End;
          Break;
        End;
        SmtpCmd(C, L);
      End;
    SvPop2, SvPop3 :
      While CanRun(C) Do
      Begin
        If Not NextLine(C, L) Then
        Begin
          If C^.InN >= InSz Then
          Begin
            C^.InN := 0;
            If C^.Svc = SvPop3 Then EmitLn(C, '-ERR Ligne trop longue') Else EmitLn(C, '- Ligne trop longue');
          End;
          Break;
        End;
        If Trim(L) <> '' Then
        Begin
          If C^.Svc = SvPop3 Then Pop3Cmd(C, L) Else Pop2Cmd(C, L);
        End;
      End;
    SvImap :
      Begin
        If C^.Job = JbFetch Then
          If (OutFree(C) >= 8192) And (C^.PcN <= MaxPc - 4) Then FetchStep(C);
        ImapInput(C);
        If C^.Idle And (C^.Stage = 2) And (C^.LastGen <> GenCtr) And (C^.PcN = 0) Then Sync(C, True);
      End;
  End;
  Dummy := Ord(Drain(C));
  If C^.Quit Then
  Begin
    If C^.RT = 0 Then C^.RT := PTicks;
    If (C^.PcN = 0) Or C^.Dead Or (PTicks - C^.RT > 15000) Then
    Begin
      If C^.Svc = SvRelay Then CliClose(C, 'fin') Else CliClose(C, 'fin de la session');
      Exit;
    End;
  End;
  If C^.Svc = SvRelay Then Exit;
  { delais : identification (60 s) des services a mot de passe,
    inactivite (30 min au moins pendant IDLE) }
  If (C^.Svc In [SvPop2, SvPop3, SvImap]) And (C^.Stage = 0) And (C^.WaitT = 0) And (PTicks - C^.T0 > 60000) Then
  Begin
    Case C^.Svc Of
      SvPop3 : EmitLn(C, '-ERR Delai d''identification depasse');
      SvPop2 : EmitLn(C, '- Delai d''identification depasse');
    Else EmitLn(C, '* BYE Delai d''identification depasse');
    End;
    Dummy := Ord(Drain(C));
    CliClose(C, 'd'#130'lai d''identification');
    Exit;
  End;
  Lim := CfgIdleMin * 60000;
  If C^.Idle And (Lim < 1800000) Then Lim := 1800000;
  If (CfgIdleMin > 0) And (PTicks - C^.LastT > Lim) And (C^.PcN = 0) Then
  Begin
    Case C^.Svc Of
      SvSmtp, SvSubm : EmitLn(C, '421 4.4.2 ' + CfgHost + ' delai d''inactivite depasse');
      SvPop3 : EmitLn(C, '-ERR Delai d''inactivite depasse');
      SvPop2 : EmitLn(C, '- Delai d''inactivite depasse');
    Else EmitLn(C, '* BYE Delai d''inactivite depasse');
    End;
    Dummy := Ord(Drain(C));
    If (C^.Svc = SvImap) And (C^.Stage = 2) Then FlagsWrite(C);
    CliClose(C, 'inactivit'#130);
  End;
End;

Procedure NewClient(Sv, S, Ip : LongInt);
Var K : LongInt; C : PCli; L : String;
Begin
  Inc(StConn[Sv]);
  RandStir(Ip);
  K := 0;
  While (K < MaxCli) And Cli[K].Used Do Inc(K);
  If IpLocked(Ip) Or (K >= MaxCli) Or (CliCount >= CfgMaxCli) Then
  Begin
    Inc(StRefused);
    If IpLocked(Ip) Then LogMsg('Refus de ' + IpStr(Ip) + ' (' + SvcName[Sv] + ') : adresse verrouill'#130'e.')
    Else LogMsg('Refus de ' + IpStr(Ip) + ' (' + SvcName[Sv] + ') : trop de clients (' + IStr(CfgMaxCli) + ' au plus).');
    If IpLocked(Ip) Then
      Case Sv Of
        SvSmtp, SvSubm : L := '421 4.7.0 Adresse verrouillee (trop d''echecs), reessayez plus tard';
        SvPop2 : L := '- Adresse verrouillee (trop d''echecs)';
        SvPop3 : L := '-ERR [AUTH] Adresse verrouillee (trop d''echecs)';
      Else L := '* BYE Adresse verrouillee (trop d''echecs)';
      End
    Else
      Case Sv Of
        SvSmtp, SvSubm : L := '421 4.7.0 Trop de connexions, reessayez plus tard';
        SvPop2 : L := '- Trop de connexions';
        SvPop3 : L := '-ERR [IN-USE] Trop de connexions';
      Else L := '* BYE Trop de connexions';
      End;
    L := L + Crlf;
    Dummy := PSend(S, @L[1], Length(L));
    PSockClose(S);
    Exit;
  End;
  C := @Cli[K];
  C^.Svc := Sv; C^.Sock := S; C^.Ip := Ip; C^.T0 := PTicks; C^.LastT := C^.T0; C^.InN := 0; C^.Stage := 0;
  C^.OutH := 0; C^.OutT := 0; C^.PcN := 0; C^.FH := -1; C^.FLast := 10; C^.Quit := False; C^.Dead := False; C^.Idle := False;
  C^.Auth := False; C^.Acct := ''; C^.APath := ''; C^.Fails := 0; C^.WaitT := 0; C^.Cmds := 0; C^.AuthStep := 0;
  C^.AuthUser := ''; C^.Activity := 'connexion'; C^.BytesIn := 0; C^.BytesOut := 0; C^.MsgIn := 0; C^.MsgOut := 0;
  C^.Helo := ''; C^.Esmtp := False; C^.HasFrom := False; C^.MailFrom := ''; C^.NRcpt := 0; C^.DataMode := False;
  C^.DFile := -1; C^.DName := ''; C^.WbN := 0; C^.FPath := ''; C^.FName := ''; C^.SN := 0; C^.Cur := 1;
  C^.CmdN := 0; C^.LitWant := 0; C^.AppLeft := 0; C^.Job := JbNone; C^.JUid := False; C^.RdOnly := False;
  C^.RState := 0; C^.RT := 0; C^.Tag := '';
  C^.Used := True;
  If CliCount > StMaxCli Then StMaxCli := CliCount;
  LogMsg('Connexion de ' + IpStr(Ip) + ' (' + SvcName[Sv] + ', port ' + IStr(SvcPort[Sv]) + ').');
  Case Sv Of
    SvSmtp, SvSubm : EmitLn(C, '220 ' + CfgHost + ' ESMTP Serveur de courriel OS2-Zero pret');
    SvPop2 : EmitLn(C, '+ POP2 ' + CfgHost + ' Serveur POP2 d''OS2-Zero pret');
    SvPop3 : EmitLn(C, '+OK Serveur POP3 d''OS2-Zero pret');
  Else
    EmitLn(C, '* OK [CAPABILITY IMAP4rev1 LITERAL+ IDLE NAMESPACE UIDPLUS AUTH=PLAIN] Serveur IMAP d''OS2-Zero pret');
  End;
  Dummy := Ord(Drain(C));
End;

Procedure ServerLoop;
Var K, S, Ip, Hi, N : LongInt; R, W : TSockSet; C : PCli; T : String;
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
  N := 0; T := '';
  For K := 0 To NSvc - 1 Do
  Begin
    SrvListen[K] := -1;
    SvcUp[K] := False;
    If SvcPort[K] > 0 Then
    Begin
      SrvListen[K] := PListen(SvcPort[K], 8);
      If SrvListen[K] >= 0 Then
      Begin
        SvcUp[K] := True;
        Inc(N);
        T := T + ' ' + SvcName[K] + ' ' + IStr(SvcPort[K]);
      End
      Else LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SvcPort[K]) + ' (' + SvcName[K] + ' : port d'#130'j'#133 +
                  ' utilis'#130').');
    End;
  End;
  If N = 0 Then
  Begin
    SrvMsg := 'aucun port libre (d'#130'j'#133' utilis'#130's ?) ou aucun service';
    SrvRun := False;
    Exit;
  End;
  For K := 0 To MaxSlot - 1 Do Cli[K].Used := False;
  SrvRun := True; SrvT0 := PTicks; KickAll := False; QueueT := PTicks - 100000;
  LogMsg('Serveur d'#130'marr'#130' (' + Trim(T) + ' ; ' + IStr(NUsers) + ' compte(s), domaines ' + CfgDomains + ').');
  While Not SrvStop Do
  Begin
    FillChar(R, SizeOf(R), 0); FillChar(W, SizeOf(W), 0);
    Hi := 0;
    For K := 0 To NSvc - 1 Do SetAdd(R, SrvListen[K], Hi);
    For K := 0 To MaxSlot - 1 Do
      If Cli[K].Used Then
      Begin
        C := @Cli[K];
        If (C^.WaitT = 0) And Not C^.Quit Then SetAdd(R, C^.Sock, Hi);
        If C^.PcN > 0 Then SetAdd(W, C^.Sock, Hi);
      End;
    Dummy := PSelect(R, W, Hi, 200);
    For K := 0 To NSvc - 1 Do
      If SrvListen[K] >= 0 Then
        Repeat
          S := PAccept(SrvListen[K], Ip);
          If S >= 0 Then NewClient(K, S, Ip);
        Until S < 0;
    For K := 0 To MaxSlot - 1 Do
      If Cli[K].Used Then
      Begin
        C := @Cli[K];
        If KickAll And (C^.Svc <> SvRelay) Then
        Begin
          Case C^.Svc Of
            SvSmtp, SvSubm : EmitLn(C, '421 4.3.2 Le serveur ferme la connexion');
            SvPop3 : EmitLn(C, '-ERR Le serveur ferme la connexion');
            SvPop2 : EmitLn(C, '- Le serveur ferme la connexion');
          Else EmitLn(C, '* BYE Le serveur ferme la connexion');
          End;
          Dummy := Ord(Drain(C));
          CliClose(C, 'd'#130'connect'#130' par l''administrateur');
        End
        Else CliPoll(C);
      End;
    KickAll := False;
    { file du relais : toutes les 15 s (tout de suite apres un ajout ;
      Serveur -> Envoyer la file : tous les messages sont dus) }
    If QueueKick Or (PTicks - QueueT > 15000) Then
    Begin
      QueueScan(QueueForce);
      QueueKick := False; QueueForce := False;
    End;
  End;
  For K := 0 To MaxSlot - 1 Do
    If Cli[K].Used Then
    Begin
      C := @Cli[K];
      Case C^.Svc Of
        SvSmtp, SvSubm : EmitLn(C, '421 4.3.2 Arret du serveur');
        SvPop3 : EmitLn(C, '-ERR Arret du serveur');
        SvPop2 : EmitLn(C, '- Arret du serveur');
        SvImap : EmitLn(C, '* BYE Arret du serveur');
      End;
      If (C^.Svc = SvImap) And (C^.Stage = 2) Then FlagsWrite(C);
      Dummy := Ord(Drain(C));
      CliClose(C, 'arr'#136't du serveur');
    End;
  For K := 0 To NSvc - 1 Do
  Begin
    PSockClose(SrvListen[K]);
    SrvListen[K] := -1;
    SvcUp[K] := False;
  End;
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

Function SetTest(S : String; N : LongInt) : String;
Var C : PCli; K : LongInt; R : String;
Begin
  C := @Cli[0];
  C^.SN := N;
  For K := 0 To N - 1 Do C^.SUid[K] := (K + 1) * 10;
  For K := 1 To Length(S) Do C^.CmdB[K - 1] := Ord(S[K]);
  C^.CmdN := Length(S);
  TkC := C; TkP := 0;
  If Not TkSet(C^.JRngN, C^.JLo, C^.JHi, MaxRng) Then
  Begin
    SetTest := '(refuse)';
    Exit;
  End;
  R := '';
  For K := 0 To N - 1 Do
    If InSetOf(C, K, False, C^.JRngN, C^.JLo, C^.JHi) Then R := R + IStr(K + 1) + ' ';
  SetTest := Trim(R);
End;

Procedure SelfTest;
Var H : TB32; S, T, U, P : String; Ok, N, F : LongInt; Salt : Array[0..3] Of Byte;
Begin
  WriteLn('MAILSRV ', AppVer, ' - auto-test');
  Ok := 0; N := 0;
  S := 'abc';
  Sha256(@S[1], 3, H);
  Check('SHA-256("abc")', HexOf(@H, 32), 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD', Ok, N);
  Salt[0] := Ord('s'); Salt[1] := Ord('a'); Salt[2] := Ord('l'); Salt[3] := Ord('t');
  Pbkdf2('password', @Salt, 4, 4096, H);
  Check('PBKDF2-HMAC-SHA-256 (4096 tours)', HexOf(@H, 32),
        'C5E478D59288C841AA530DB6845C4C8D962893A001CE4E11A4963873AA98134A', Ok, N);
  Check('Base64 (AUTH PLAIN)', B64Enc(#0'paul'#0'motdepasse1'), 'AHBhdWwAbW90ZGVwYXNzZTE=', Ok, N);
  If B64Dec('YWI=', S) Then T := S Else T := '(refuse)';
  Check('Base64 avec =', T, 'ab', Ok, N);
  If B64Dec('AGEAYg==', S) Then T := IStr(Length(S)) + ':' + IStr(Ord(S[1])) + IStr(Ord(S[3])) Else T := '(refuse)';
  Check('Base64 avec octets nuls', T, '4:00', Ok, N);
  S := #0'jean'#0'x1';
  If PlainSplit(S, U, P) Then T := U + '/' + P Else T := '(refuse)';
  Check('AUTH PLAIN (separateurs nuls)', T, 'jean/x1', Ok, N);
  If B64Dec('AHBhdWwAbW90ZGVwYXNzZTE=', S) And PlainSplit(S, U, P) Then S := U + '/' + P Else S := '(refuse)';
  Check('Base64 -> nom/mot', S, 'paul/motdepasse1', Ok, N);
  If B64Dec('VXNlcm5hbWU6', S) Then T := S Else T := '(refuse)';
  Check('Base64 "Username:"', T, 'Username:', Ok, N);
  If ParsePath('<jean@exemple.com> SIZE=100', S, False) Then T := S Else T := '(refuse)';
  Check('chemin SMTP <a@b>', T, 'jean@exemple.com', Ok, N);
  If ParsePath('<>', S, True) Then T := '[' + S + ']' Else T := '(refuse)';
  Check('expediteur vide <>', T, '[]', Ok, N);
  If ParsePath('<a b@c>', S, False) Then T := S Else T := '(refuse)';
  Check('adresse avec espace', T, '(refuse)', Ok, N);
  Check('MAIL ... SIZE=', MailParam(' <a@b> SIZE=12345 BODY=8BITMIME', 'SIZE'), '12345', Ok, N);
  Check('ensemble 2:4,7', SetTest('2:4,7 ', 10), '2 3 4 7', Ok, N);
  Check('ensemble 8:*', SetTest('8:* ', 10), '8 9 10', Ok, N);
  Check('ensemble *:9 (inverse)', SetTest('*:9 ', 10), '9 10', Ok, N);
  Check('ensemble invalide 0', SetTest('0 ', 10), '(refuse)', Ok, N);
  If WMatch('*', 'a/b', 1, 1) And WMatch('%', 'Sent', 1, 1) And Not WMatch('%', 'a/b', 1, 1) And
     WMatch('Archives/%', 'Archives/2026', 1, 1) Then S := 'oui' Else S := 'non';
  Check('motifs de LIST (* et %)', S, 'oui', Ok, N);
  Check('date d''IMAP', ImapDate(UnixTime(2027, 1, 2, 14, 5, 0)), '02-Jan-2027 14:05:00 +0000', Ok, N);
  Check('date RFC 5322', MailDate(UnixTime(2027, 1, 2, 14, 5, 0)), 'Sat, 02 Jan 2027 14:05:00 +0000', Ok, N);
  Check('lecture d''une date d''IMAP', IStr(ParseImapDate('2-Jan-2027 16:05:00 +0200')),
        IStr(UnixTime(2027, 1, 2, 14, 5, 0)), Ok, N);
  Check('drapeaux', FlagsStr(FlagsOf('(\Seen \deleted \Junk)')), '(\Seen \Deleted)', Ok, N);
  { message MIME d'essai }
  S := DataDir + '\TEMP\SELFTEST.EML';
  If POpenWrite(S, 0, F) Then
  Begin
    T := 'From: "Jean Test" <jean@exemple.com>' + Crlf + 'Subject: Essai' + Crlf + ' plie' + Crlf +
         'MIME-Version: 1.0' + Crlf + 'Content-Type: multipart/mixed; boundary="XyZ"' + Crlf + Crlf + 'preambule' + Crlf;
    Dummy := PWrite(F, @T[1], Length(T));
    T := '--XyZ' + Crlf + 'Content-Type: text/plain; charset=utf-8' + Crlf + Crlf + 'Bonjour' + Crlf + '--XyZ' + Crlf +
         'Content-Type: application/pdf; name="a.pdf"' + Crlf + 'Content-Transfer-Encoding: base64' + Crlf + Crlf +
         'QUJD' + Crlf + '--XyZ--' + Crlf;
    Dummy := PWrite(F, @T[1], Length(T));
    PClose(F);
  End;
  HdrName := '';
  ReadHdr(S);
  Check('en-tete deplie (Subject)', HdrGet('subject'), 'Essai plie', Ok, N);
  MimeName := '';
  If MimeParse(S) Then T := IStr(MpN) + ' ' + MpSub[0] + ' ' + MpType[1] + '/' + MpSub[1] + ' ' +
    IStr(MpBe[1] - MpBs[1]) + ' ' + MpEnc[2] + ' ' + IStr(MpBe[2] - MpBs[2])
  Else T := '(echec)';
  Check('analyse MIME (parties)', T, '3 MIXED TEXT/PLAIN 7 BASE64 4', Ok, N);
  Check('section 2', IStr(PartFind('2')), '2', Ok, N);
  Check('section 3 inexistante', IStr(PartFind('3')), '-1', Ok, N);
  Dummy := Ord(PDelete(S));
  WriteLn('Resultat : ', Ok, '/', N);
End;

Procedure Usage;
Begin
  WriteLn('MAILSRV ', AppVer, ' - Serveur de courriel d''OS2-Zero (SMTP, POP2, POP3, IMAP4rev1)');
  WriteLn;
  WriteLn('  MAILSRV                fenetre du serveur');
  WriteLn('  MAILSRV /START         serveur demarre tout de suite (CONFIG.SYS : RUN=)');
  WriteLn('  MAILSRV /MIN           fenetre reduite (avec /START)');
  WriteLn('  MAILSRV /SMTP:n /SUBMISSION:n /POP2:n /POP3:n /IMAP:n');
  WriteLn('                         ports pour cette fois (25, 587, 109, 110, 143 ; 0 : arrete)');
  WriteLn('  MAILSRV /ADDUSER:nom /PASSWORD:motdepasse [/QUOTA:ko]   creer ou changer un compte');
  WriteLn('  MAILSRV /DELUSER:nom   supprimer un compte (les messages restent)');
  WriteLn('  MAILSRV /DOMAINS:a,b   domaines locaux (defaut os2zero.local)');
  WriteLn('  MAILSRV /HOST:nom      nom du serveur (EHLO, Received:)');
  WriteLn('  MAILSRV /SMARTHOST:hote[:port]   relais sortant (vide : aucun)');
  WriteLn('  MAILSRV /SELFTEST      essais (SHA-256, PBKDF2, Base64, IMAP, MIME)');
  WriteLn('  MAILSRV /?             cette aide');
  WriteLn;
  WriteLn('Le serveur n''existe que tant que MAILSRV tourne. Pour l''avoir au demarrage :');
  WriteLn('Options -> Demarrer avec OS/2 (ligne RUN=C:\MAILSRV.EXE /START /MIN de CONFIG.SYS).');
  WriteLn('Pas de TLS : les mots de passe passent en clair sur le reseau ; MAILSRV.USR ne');
  WriteLn('garde qu''un PBKDF2 sale. Pas de relais ouvert : une adresse exterieure n''est');
  WriteLn('acceptee que d''un client identifie (AUTH) et avec un relais sortant.');
End;

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptPort : Array[0..NSvc - 1] Of LongInt;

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
Var K, J, Act, Q, P : LongInt; A, U, Nm, Pw, V : String; Saved : Boolean;
Begin
  OptStart := False; OptMin := False; OptQuit := False;
  For J := 0 To NSvc - 1 Do OptPort[J] := -1;
  Act := 0; Nm := ''; Pw := ''; Q := 0; Saved := False;
  K := 0;
  While K < ParamCount Do
  Begin
    Inc(K);
    A := ParamStr(K);
    If (Length(A) >= 2) And (A[1] = '"') And (A[Length(A)] = '"') Then A := Copy(A, 2, Length(A) - 2);
    U := UpStr(A);
    P := Pos(':', U);
    If (U = '/?') Or (U = '-?') Or (U = '/H') Or (U = '/HELP') Or (U = '--HELP') Then
    Begin
      Usage;
      OptQuit := True;
      Exit;
    End
    Else If U = '/START' Then OptStart := True
    Else If U = '/MIN' Then OptMin := True
    Else If (Copy(U, 1, 6) = '/SMTP:') Or (Copy(U, 1, 12) = '/SUBMISSION:') Or (Copy(U, 1, 6) = '/POP2:') Or
            (Copy(U, 1, 6) = '/POP3:') Or (Copy(U, 1, 6) = '/IMAP:') Then
    Begin
      V := Copy(U, 2, P - 2);
      For J := 0 To NSvc - 1 Do
        If SvcKey[J] = V Then
        Begin
          OptPort[J] := SVal(Copy(A, P + 1, 10), -1);
          If (OptPort[J] < 0) Or (OptPort[J] > 65535) Then
          Begin
            WriteLn('MAILSRV : port invalide (', A, ').');
            OptQuit := True;
            Exit;
          End;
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
    Else If Copy(U, 1, 7) = '/QUOTA:' Then Q := SVal(Copy(A, 8, 12), -1)
    Else If Copy(U, 1, 9) = '/DOMAINS:' Then
    Begin
      CfgDomains := LoStr(Copy(ArgVal(A, 10, K), 1, 200));
      Saved := True;
    End
    Else If Copy(U, 1, 6) = '/HOST:' Then
    Begin
      CfgHost := LoStr(Copy(ArgVal(A, 7, K), 1, 63));
      Saved := True;
    End
    Else If Copy(U, 1, 11) = '/SMARTHOST:' Then
    Begin
      V := ArgVal(A, 12, K);
      CfgSmartPort := 25;
      If Pos(':', V) > 0 Then
      Begin
        CfgSmartPort := SVal(Copy(V, Pos(':', V) + 1, 10), 25);
        V := Copy(V, 1, Pos(':', V) - 1);
      End;
      CfgSmart := Copy(V, 1, 63);
      Saved := True;
    End
    Else If U = '/SELFTEST' Then
    Begin
      SelfTest;
      OptQuit := True;
      Exit;
    End
    Else
    Begin
      WriteLn('MAILSRV : parametre inconnu ', A, ' (MAILSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
  If Saved Then
  Begin
    If CfgSave Then WriteLn('MAILSRV : reglages enregistres (hote ', CfgHost, ', domaines ', CfgDomains, ', relais ',
                            CfgSmart, ').')
    Else WriteLn('MAILSRV : impossible d''ecrire ', DataDir, '\MAILSRV.CFG.');
    If Act = 0 Then OptQuit := Not OptStart;
  End;
  If Act = 1 Then
  Begin
    A := UserSet(Nm, Pw, Q);
    FillChar(Pw, SizeOf(Pw), 0);
    If A = '' Then WriteLn('MAILSRV : compte ', LoStr(Nm), ' enregistre.') Else WriteLn('MAILSRV : ', A);
    OptQuit := True;
  End
  Else If Act = 2 Then
  Begin
    If UserDel(Nm) Then WriteLn('MAILSRV : compte ', Nm, ' supprime (messages gardes).')
    Else WriteLn('MAILSRV : compte ', Nm, ' introuvable.');
    OptQuit := True;
  End;
End;

Procedure ApplyPorts;
Var K : LongInt;
Begin
  For K := 0 To NSvc - 1 Do
  Begin
    If CfgOn[K] Then SvcPort[K] := CfgPort[K] Else SvcPort[K] := 0;
    If OptPort[K] >= 0 Then SvcPort[K] := OptPort[K];
  End;
End;

Procedure CoreInit;
Var K : LongInt;
Begin
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  SemH := 0; SrvRun := False; SrvStop := False; KickAll := False; NetOk := False; QueueKick := False; QueueForce := False;
  For K := 0 To NSvc - 1 Do SrvListen[K] := -1;
  HdrName := ''; MimeName := ''; GenCtr := 1; MsgSeq := NowUnix; RelayMsg := '';
  {$IFDEF OS2PC}
  Dummy := DosCreateMutexSem(0, LongInt(@SemH), 0, 0);
  {$ELSE}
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
  cmStart = 110; cmStop = 111; cmKick = 112; cmQueue = 113;
  cmUsers = 120; cmAddUser = 121;
  cmView0 = 130;                 { 130 a 133 : Connexions, Journal, File d'attente, Statistiques }
  cmSettings = 140; cmPorts = 141; cmRelay = 142; cmAuto = 143;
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
  ViewIx : LongInt;               { 0 connexions, 1 journal, 2 file d'attente, 3 statistiques }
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
    1 : ViewName := 'Journal';
    2 : ViewName := 'File d''attente du relais sortant';
  Else
    ViewName := 'Statistiques';
  End;
End;

{ file d'attente lue par le fil de la fenetre (tampon a lui) }
Var
  QvBuf : Array[0..4095] Of Byte;

Procedure QvLine(Base : String; Var From, Dest : String; Var NTo, Tries, Next : LongInt);
Var N, K : LongInt; L : String;
Begin
  From := ''; Dest := ''; NTo := 0; Tries := 0; Next := 0;
  N := ReadSmall(Base, @QvBuf, SizeOf(QvBuf));
  L := '';
  For K := 0 To N Do
    If (K = N) Or (QvBuf[K] = 10) Then
    Begin
      L := Trim(L);
      If Copy(L, 1, 5) = 'FROM=' Then From := Copy(L, 6, 80)
      Else If Copy(L, 1, 3) = 'TO=' Then
      Begin
        If Dest = '' Then Dest := Copy(L, 4, 80);
        Inc(NTo);
      End
      Else If Copy(L, 1, 6) = 'TRIES=' Then Tries := SVal(Copy(L, 7, 20), 0)
      Else If Copy(L, 1, 5) = 'NEXT=' Then Next := SVal(Copy(L, 6, 20), 0);
      L := '';
    End
    Else If (QvBuf[K] <> 13) And (Length(L) < 200) Then L := L + Chr(QvBuf[K]);
End;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W, X, Cols, Rows, N, Cl, NTo, Tries, Next, Sz, Mt : LongInt; Rc : Array[0..3] Of LongInt;
    S, T, Fr, De, Nm : String; C : PCli; F : TFind; Dir : Boolean;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Cols := (W - 40) Div 8;
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  { bandeau }
  Bar(Hps, 0, 0, W, 34, ClrNavy);
  Txt(Hps, 12, 9, Copy('Serveur de courriel d''OS2-Zero (SMTP, POP2, POP3, IMAP4rev1)', 1, (W - 20) Div 8), ClrWhite);
  { etat }
  Groove(Hps, 8, 48, W - 8, 182, 'Serveur');
  If SrvRun Then
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrGreen);
    S := 'En marche depuis ' + Ago(PTicks - SrvT0) + ' - ' + IStr(CliCount) + ' client(s) - ' + CfgHost;
  End
  Else
  Begin
    Bar(Hps, 20, 64, 32, 76, ClrRed);
    S := 'Arr'#136't'#130;
    If SrvMsg <> '' Then S := S + ' : ' + SrvMsg;
  End;
  Txt(Hps, 40, 62, Copy(S, 1, Cols - 3), 0);
  Txt(Hps, 20, 80, Copy('Comptes : ' + IStr(NUsers) + '   Domaines : ' + CfgDomains, 1, Cols), 0);
  If CfgSmart = '' Then S := 'Relais sortant : aucun (courriel local seulement)'
  Else
  Begin
    S := 'Relais sortant : ' + CfgSmart + ':' + IStr(CfgSmartPort) + ' - ' + IStr(QueueN) + ' en file';
    If RelayMsg <> '' Then S := S + ' (' + RelayMsg + ')';
  End;
  Txt(Hps, 20, 98, Copy(S, 1, Cols), ClrDark);
  { services : une colonne chacun }
  X := (W - 40) Div NSvc;
  For K := 0 To NSvc - 1 Do
  Begin
    If SrvRun And SvcUp[K] Then Cl := ClrGreen
    Else If SrvRun And (SvcPort[K] > 0) Then Cl := ClrRed
    Else Cl := $808080;
    Bar(Hps, 20 + K * X, 124, 30 + K * X, 134, Cl);
    Txt(Hps, 36 + K * X, 120, Copy(SvcName[K], 1, MaxI(1, X Div 8 - 4)), ClrNavy);
    If SvcPort[K] > 0 Then S := 'port ' + IStr(SvcPort[K]) Else S := 'arr'#136't'#130;
    Txt(Hps, 20 + K * X, 138, Copy(S, 1, X Div 8 - 1), 0);
    N := 0;
    For Y := 0 To MaxCli - 1 Do If Cli[Y].Used And (Cli[Y].Svc = K) Then Inc(N);
    Txt(Hps, 20 + K * X, 156, Copy(IStr(N) + ' client(s)', 1, X Div 8 - 1), ClrDark);
  End;
  { vue choisie (menu Affichage) }
  Groove(Hps, 8, 198, W - 8, PaintH - 8, ViewName(ViewIx));
  Rows := (PaintH - 14 - 214) Div 16;
  Y := 214;
  If ViewIx = 0 Then
  Begin
    Txt(Hps, 20, Y, PadR('Service', 11) + PadR('Compte', 11) + PadR('Adresse', 16) + 'Activit'#130, ClrNavy);
    Y := Y + 18; N := 0;
    For K := 0 To MaxSlot - 1 Do
      If Cli[K].Used And (N < Rows - 1) Then
      Begin
        C := @Cli[K];
        If C^.Svc = SvRelay Then S := '(relais)' Else If C^.Acct = '' Then S := '-' Else S := C^.Acct;
        T := C^.Activity;
        If C^.Svc = SvRelay Then T := 'envoi vers ' + CfgSmart
        Else If C^.Idle Then T := 'IDLE (' + Ago(PTicks - C^.IdleT) + ')'
        Else T := T + ' (' + Ago(PTicks - C^.LastT) + ')';
        Txt(Hps, 20, Y, Copy(PadR(SvcName[C^.Svc], 11) + PadR(S, 11) + PadR(IpStr(C^.Ip), 16) + T, 1, Cols), 0);
        Y := Y + 16; Inc(N);
      End;
    If N = 0 Then
    Begin
      If SrvRun Then Txt(Hps, 20, Y, 'Aucun client connect'#130'.', ClrDark)
      Else Txt(Hps, 20, Y, 'Serveur arr'#136't'#130' : Serveur -> D'#130'marrer.', ClrDark);
      If NUsers = 0 Then Txt(Hps, 20, Y + 20, Copy('Aucun compte : Comptes -> Ajouter un compte.', 1, Cols), ClrMaroon)
      Else Txt(Hps, 20, Y + 20, Copy('Pas de TLS : les mots de passe passent en clair sur le r'#130'seau.', 1, Cols),
               ClrMaroon);
    End;
  End
  Else If ViewIx = 1 Then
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
  Else If ViewIx = 2 Then
  Begin
    Txt(Hps, 20, Y, PadR('Exp'#130'diteur', 24) + PadR('Destinataire', 26) + PadL('Essais', 7) + '  Suivant', ClrNavy);
    Y := Y + 18; N := 0;
    If PFindOpen(F, DataDir + '\FILE') Then
    Begin
      While PFindNext(F, Nm, Sz, Mt, Dir) Do
        If (Not Dir) And (UpStr(Copy(Nm, Length(Nm) - 3, 4)) = '.ENV') Then
        Begin
          If N < Rows - 2 Then
          Begin
            QvLine(DataDir + '\FILE\' + Nm, Fr, De, NTo, Tries, Next);
            If NTo > 1 Then De := De + ' +' + IStr(NTo - 1);
            If Next <= NowUnix Then S := 'maintenant' Else S := Ago((Next - NowUnix) * 1000);
            Txt(Hps, 20, Y, Copy(PadR(Fr, 24) + PadR(De, 26) + PadL(IStr(Tries), 7) + '  ' + S, 1, Cols), 0);
            Y := Y + 16;
          End;
          Inc(N);
        End;
      PFindClose(F);
    End;
    If N = 0 Then Txt(Hps, 20, Y, 'Aucun message en attente.', ClrDark)
    Else If N > Rows - 2 Then Txt(Hps, 20, Y, '... ' + IStr(N) + ' message(s) en tout.', ClrDark);
    If CfgSmart = '' Then
      Txt(Hps, 20, PaintH - 30, Copy('Sans relais sortant (Options -> Relais sortant), seul le courriel local est livr'#130'.',
          1, Cols), ClrMaroon)
    Else Txt(Hps, 20, PaintH - 30, Copy('Nouvel essai toutes les 5 '#133' 30 min, avis de non-remise apr'#138's 48 essais.', 1,
             Cols), ClrDark);
  End
  Else
  Begin
    { deux colonnes : libelle, valeur }
    Txt(Hps, 20, Y, 'Connexions SMTP', 0);                    Txt(Hps, 236, Y, IStr(StConn[SvSmtp] + StConn[SvSubm]), ClrNavy);
    Txt(Hps, 20, Y + 18, 'Connexions POP2 / POP3', 0);        Txt(Hps, 236, Y + 18, IStr(StConn[SvPop2]) + ' / ' +
                                                                  IStr(StConn[SvPop3]), ClrNavy);
    Txt(Hps, 20, Y + 36, 'Connexions IMAP', 0);               Txt(Hps, 236, Y + 36, IStr(StConn[SvImap]), ClrNavy);
    Txt(Hps, 20, Y + 54, 'Connexions refus'#130'es', 0);          Txt(Hps, 236, Y + 54, IStr(StRefused), ClrNavy);
    Txt(Hps, 20, Y + 72, 'Identifications', 0);               Txt(Hps, 236, Y + 72, IStr(StLogins), ClrNavy);
    Txt(Hps, 20, Y + 90, 'Echecs d''identification', 0);       Txt(Hps, 236, Y + 90, IStr(StFail), ClrNavy);
    Txt(Hps, 20, Y + 108, 'Adresses verrouill'#130'es', 0);       Txt(Hps, 236, Y + 108, IStr(LockedCount), ClrNavy);
    Txt(Hps, 340, Y, 'Messages re'#135'us', 0);                    Txt(Hps, 540, Y, IStr(StMsgIn), ClrNavy);
    Txt(Hps, 340, Y + 18, 'Messages lus (POP, IMAP)', 0);      Txt(Hps, 540, Y + 18, IStr(StMsgOut), ClrNavy);
    Txt(Hps, 340, Y + 36, 'Relais refus'#130's', 0);               Txt(Hps, 540, Y + 36, IStr(StDenied), ClrNavy);
    Txt(Hps, 340, Y + 54, 'Remis au relais sortant', 0);       Txt(Hps, 540, Y + 54, IStr(StRelayed), ClrNavy);
    Txt(Hps, 340, Y + 72, 'Avis de non-remise', 0);            Txt(Hps, 540, Y + 72, IStr(StBounce), ClrNavy);
    Txt(Hps, 340, Y + 90, 'Octets envoy'#130's', 0);               Txt(Hps, 540, Y + 90, KoStr(StKbOut, StBytesOut), ClrNavy);
    Txt(Hps, 340, Y + 108, 'Octets re'#135'us', 0);                Txt(Hps, 540, Y + 108, KoStr(StKbIn, StBytesIn), ClrNavy);
    If SrvRun Then S := 'En marche depuis ' + Ago(PTicks - SrvT0) Else S := 'Serveur arr'#136't'#130;
    Txt(Hps, 20, Y + 136, Copy(S + ' ; ' + IStr(CliCount) + ' client(s) en ce moment, ' + IStr(StMaxCli) +
        ' au plus.', 1, Cols), ClrDark);
    Txt(Hps, 20, Y + 154, Copy('Compteurs depuis le lancement du programme ; bo'#140'tes dans ' + BoxRoot, 1, Cols), ClrDark);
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
  MAttr(cmQueue, MIA_DISABLED, (Not SrvRun) Or (CfgSmart = ''));
  MAttr(cmAuto, MIA_CHECKED, AutoOn);
  For K := 0 To 3 Do MAttr(cmView0 + K, MIA_CHECKED, K = ViewIx);
End;

{ --- CONFIG.SYS : RUN=...MAILSRV.EXE /START /MIN --- }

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
  If S = '' Then S := 'C:\MAILSRV.EXE';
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
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('MAILSRV', L) > 0) Then On_ := True;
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
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('MAILSRV', U) > 0) Then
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
  Else LogMsg('Ligne RUN=...MAILSRV retir'#130'e de ' + CfgSysPath + '.');
End;

{ --- serveur : fil d'execution --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  { fil preempte par la minuterie : le bureau reste vivant pendant les
    envois et le calcul de PBKDF2 }
  Dummy := KrnTaskCtl(37, 1, 0, 0);
  ServerLoop;
  Dummy := WinPostMsg(MainCl, WM_TIMER, 1, 0);
End;

Function AnyUp : Boolean;
Var K : LongInt;
Begin
  AnyUp := False;
  For K := 0 To NSvc - 1 Do If SvcUp[K] Then AnyUp := True;
End;

Procedure StartServer;
Var T : LongInt;
Begin
  If SrvRun Then Exit;
  ApplyPorts;
  SrvStop := False;
  SrvMsg := '';
  SrvRun := True;
  If DosCreateThread(LongInt(@SrvTid), LongInt(@SrvThread), 0, 0, 262144) <> 0 Then
  Begin
    SrvRun := False;
    SrvMsg := 'impossible de cr'#130'er le fil du serveur';
  End;
  T := PTicks;
  While SrvRun And Not AnyUp And (PTicks - T < 1500) Do PSleep(50);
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('MailSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  DlgOpen(1, 'Param'#138'tres du Serveur de courriel', 560, 432);
  Lbl('Nom du serveur (EHLO, Received:) :', 12, 14, 280);
  Dummy := Entry(idE0, CfgHost, 296, 14, 252, 0);
  Lbl('Domaines locaux (s'#130'par'#130's par des virgules) :', 12, 44, 536);
  Dummy := Entry(idE0 + 1, CfgDomains, 12, 68, 536, 0);
  Lbl('Taille maximale d''un message (Ko) :', 12, 98, 340);
  Dummy := Entry(idE0 + 2, IStr(CfgMaxKb), 360, 98, 90, 0);
  Lbl('Clients en m'#136'me temps (1 '#133' ' + IStr(MaxCli) + ') :', 12, 128, 340);
  Dummy := Entry(idE0 + 3, IStr(CfgMaxCli), 360, 128, 90, 0);
  Lbl('Inactivit'#130' avant d'#130'connexion (min) :', 12, 158, 340);
  Dummy := Entry(idE0 + 4, IStr(CfgIdleMin), 360, 158, 90, 0);
  Lbl('0 : jamais', 458, 158, 96);
  Lbl('Essais de mot de passe par connexion :', 12, 188, 340);
  Dummy := Entry(idE0 + 5, IStr(CfgTries), 360, 188, 90, 0);
  Lbl('Nombre d'''#130'checs avant verrouillage :', 12, 218, 340);
  Dummy := Entry(idE0 + 6, IStr(CfgMaxFail), 360, 218, 90, 0);
  Lbl('Dur'#130'e du verrouillage d''une adresse (min) :', 12, 248, 340);
  Dummy := Entry(idE0 + 7, IStr(CfgLockMin), 360, 248, 90, 0);
  Lbl('Compte de postmaster@ et abuse@ :', 12, 278, 340);
  Dummy := Entry(idE0 + 8, CfgPostmaster, 360, 278, 188, 0);
  Dummy := CheckBox(idChk0, 'AUTH permis sur le port 25 (sinon : port 587 seulement)', CfgAuth25, 12, 310);
  Dummy := CheckBox(idChk0 + 1, 'Journal des connexions et des messages (MAILSRV.LOG)', CfgLog, 12, 336);
  Dummy := CheckBox(idChk0 + 2, 'D'#130'marrer le serveur avec OS/2 (ligne RUN= de CONFIG.SYS)', AutoOn, 12, 362);
  Buttons(396);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure SettingsOk;
Var Mk, Mc, I, T, F, L : LongInt; Hn, Dm, Pm : String; Auto : Boolean;
Begin
  Hn := LoStr(Trim(CtlText(idE0))); Dm := LoStr(Trim(CtlText(idE0 + 1)));
  Mk := SVal(CtlText(idE0 + 2), -1); Mc := SVal(CtlText(idE0 + 3), -1); I := SVal(CtlText(idE0 + 4), -1);
  T := SVal(CtlText(idE0 + 5), -1); F := SVal(CtlText(idE0 + 6), -1); L := SVal(CtlText(idE0 + 7), -1);
  Pm := LoStr(Trim(CtlText(idE0 + 8)));
  If (Hn = '') Or (Pos(' ', Hn) > 0) Or (Dm = '') Then
  Begin
    Dummy := Ask('Nom du serveur et domaines locaux obligatoires, sans espace (exemple : mail.exemple.com).',
                 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Mk < 1) Or (Mk > 102400) Or (Mc < 1) Or (Mc > MaxCli) Or (I < 0) Or (I > 1440) Or (T < 1) Or (T > 10) Or
     (F < 1) Or (F > 100) Or (L < 1) Or (L > 1440) Then
  Begin
    Dummy := Ask('Valeurs permises : message 1 '#133' 102400 Ko, clients 1 '#133' ' + IStr(MaxCli) + ', inactivit'#130' 0 '#133 +
                 ' 1440 min, essais 1 '#133' 10, '#130'checs 1 '#133' 100, verrouillage 1 '#133' 1440 min.', 'Param'#138'tres',
                 MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If (Pm <> '') And (UserFind(Pm) < 0) Then
  Begin
    Dummy := Ask('Le compte ' + Pm + ' n''existe pas (vide : le premier compte).', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Lock;
  CfgHost := Copy(Hn, 1, 63); CfgDomains := Copy(Dm, 1, 200); CfgMaxKb := Mk; CfgMaxCli := Mc; CfgIdleMin := I;
  CfgTries := T; CfgMaxFail := F; CfgLockMin := L; CfgPostmaster := Copy(Pm, 1, 32);
  CfgAuth25 := Checked(idChk0);
  CfgLog := Checked(idChk0 + 1);
  Unlock;
  Auto := Checked(idChk0 + 2);
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\MAILSRV.CFG.', 'Param'#138'tres', MB_OK Or MB_ICONERROR);
  If Auto <> AutoOn Then
    If Not SetAutoStart(Auto) Then
      Dummy := Ask('Impossible de modifier ' + CfgSysPath + ' (disque en lecture seule ?).', 'Param'#138'tres',
                   MB_OK Or MB_ICONERROR);
  DlgClose;
  MenuState;
End;

{ 4 : services et ports }
Procedure OpenPorts;
Var K : LongInt;
Begin
  DlgOpen(4, 'Services et ports du Serveur de courriel', 520, 284);
  Lbl('Service', 12, 10, 300);
  Lbl('Port TCP', 330, 10, 100);
  For K := 0 To NSvc - 1 Do
  Begin
    Case K Of
      SvSmtp : Dummy := CheckBox(idChk0 + K, 'SMTP : r'#130'ception (25)', CfgOn[K], 12, 38 + K * 30);
      SvSubm : Dummy := CheckBox(idChk0 + K, 'Soumission SMTP identifi'#130'e (587)', CfgOn[K], 12, 38 + K * 30);
      SvPop2 : Dummy := CheckBox(idChk0 + K, 'POP2 (109)', CfgOn[K], 12, 38 + K * 30);
      SvPop3 : Dummy := CheckBox(idChk0 + K, 'POP3 (110)', CfgOn[K], 12, 38 + K * 30);
    Else Dummy := CheckBox(idChk0 + K, 'IMAP4rev1 (143)', CfgOn[K], 12, 38 + K * 30);
    End;
    Dummy := Entry(idE0 + K, IStr(CfgPort[K]), 330, 38 + K * 30, 90, 0);
  End;
  Lbl('Un changement red'#130'marre le serveur et coupe les clients.', 12, 194, 500);
  Lbl('Case d'#130'coch'#130'e : service arr'#136't'#130' (port gard'#130').', 12, 216, 500);
  Buttons(248);
End;

Procedure PortsOk;
Var K, J, P : LongInt; Np : Array[0..NSvc - 1] Of LongInt; Restart : Boolean;
Begin
  For K := 0 To NSvc - 1 Do
  Begin
    P := SVal(CtlText(idE0 + K), -1);
    If (P < 1) Or (P > 65535) Then
    Begin
      Dummy := Ask('Les ports doivent '#136'tre entre 1 et 65535.', 'Services et ports', MB_OK Or MB_ICONERROR);
      Exit;
    End;
    Np[K] := P;
    For J := 0 To K - 1 Do
      If Np[J] = P Then
      Begin
        Dummy := Ask('Deux services ne peuvent pas utiliser le m'#136'me port (' + IStr(P) + ').', 'Services et ports',
                     MB_OK Or MB_ICONERROR);
        Exit;
      End;
  End;
  Restart := False;
  For K := 0 To NSvc - 1 Do
  Begin
    If (CfgPort[K] <> Np[K]) Or (CfgOn[K] <> Checked(idChk0 + K)) Then Restart := True;
    CfgPort[K] := Np[K];
    CfgOn[K] := Checked(idChk0 + K);
    OptPort[K] := -1;
  End;
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\MAILSRV.CFG.', 'Services et ports', MB_OK Or MB_ICONERROR);
  DlgClose;
  If Restart And SrvRun Then
  Begin
    StopServer;
    StartServer;
  End
  Else If Not SrvRun Then ApplyPorts;
  MenuState;
End;

{ 5 : relais sortant }
Procedure OpenRelay;
Begin
  DlgOpen(5, 'Relais sortant (smarthost)', 520, 270);
  Lbl('Serveur SMTP qui remet le courriel ext'#130'rieur :', 12, 10, 500);
  Lbl('Nom ou adresse :', 12, 40, 150);
  Dummy := Entry(idE0, CfgSmart, 170, 40, 220, 0);
  Lbl('Port :', 400, 40, 50);
  Dummy := Entry(idE0 + 1, IStr(CfgSmartPort), 450, 40, 58, 0);
  Lbl('Vide : aucun relais (courriel local seulement).', 12, 74, 500);
  Lbl('Seuls les clients identifi'#130's (AUTH) peuvent envoyer vers', 12, 104, 500);
  Lbl('l''ext'#130'rieur : pas de relais ouvert.', 12, 124, 500);
  Lbl('Le relais doit accepter le courriel de cet ordinateur sans', 12, 154, 500);
  Lbl('mot de passe (relais du fournisseur ou du r'#130'seau local).', 12, 174, 500);
  Buttons(232);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure RelayOk;
Var H : String; P : LongInt;
Begin
  H := Trim(CtlText(idE0)); P := SVal(CtlText(idE0 + 1), -1);
  If (P < 1) Or (P > 65535) Or (Pos(' ', H) > 0) Then
  Begin
    Dummy := Ask('Nom sans espace et port entre 1 et 65535.', 'Relais sortant', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  Lock;
  CfgSmart := Copy(H, 1, 63); CfgSmartPort := P;
  Unlock;
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\MAILSRV.CFG.', 'Relais sortant', MB_OK Or MB_ICONERROR);
  If H = '' Then LogMsg('Relais sortant retir'#130' : courriel local seulement.')
  Else LogMsg('Relais sortant : ' + H + ':' + IStr(P) + '.');
  QueueKick := True;
  DlgClose;
  MenuState;
End;

{ 2 : comptes }
Procedure FillUsers;
Var K, H, M, B : LongInt; S, Nm, D : String; Q : LongInt;
Begin
  H := WinWindowFromID(DlgCl, idList);
  Dummy := WinSendMsg(H, LM_DELETEALL, 0, 0);
  For K := 0 To NUsers - 1 Do
  Begin
    Lock;
    Nm := UName[K]; D := UDir[K]; Q := UQuota[K];
    Unlock;
    B := AcctBytes(BoxRoot + '\' + D, M);
    If Q = 0 Then S := 'aucun' Else S := IStr(Q) + ' Ko';
    Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(PadR(Nm, 12) + PadL(IStr(M), 5) + ' msg' + PadL(Octets(B), 8) + '  ' +
                        PadR(S, 10) + D));
  End;
  If NUsers > 0 Then Dummy := WinSendMsg(H, LM_SELECTITEM, 0, 1);
End;

Procedure OpenUsers;
Begin
  DlgOpen(2, 'Comptes du Serveur de courriel', 590, 340);
  Lbl('Comptes (nom, messages, taille, quota, dossier) :', 12, 10, 420);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 420, 206, idList);
  Dummy := Ctl(WC_BUTTON, 'Ajouter...', BS_PUSHBUTTON Or WS_TABSTOP, 444, 36, 134, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Modifier...', BS_PUSHBUTTON Or WS_TABSTOP, 444, 68, 134, 26, idEdit);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 444, 100, 134, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 444, 216, 134, 26, idCancel);
  Lbl('Adresse : nom@' + FirstDomain + ' (et nom+mot@...), quota en Ko.', 12, 252, 570);
  Lbl('Bo'#140'tes : ' + BoxRoot + '\DOSSIER (un fichier .EML par message).', 12, 276, 570);
  Lbl('Mots de passe jamais enregistr'#130's : PBKDF2 sal'#130' dans MAILSRV.USR.', 12, 300, 570);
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
Var K, Q : LongInt;
Begin
  DlgUser := Nm;
  K := UserFind(Nm);
  If K >= 0 Then Q := UQuota[K] Else Q := 51200;
  If Nm = '' Then DlgOpen(3, 'Ajouter un compte', 520, 272)
  Else DlgOpen(3, 'Compte ' + Nm, 520, 272);
  Lbl('Nom du compte :', 12, 14, 170);
  If Nm = '' Then Dummy := Entry(idE0, '', 190, 14, 310, 0) Else Dummy := Entry(idE0, Nm, 190, 14, 310, ES_READONLY);
  Lbl('Mot de passe :', 12, 46, 170);
  Dummy := Entry(idE0 + 1, '', 190, 46, 310, ES_UNREADABLE);
  Lbl('Confirmation :', 12, 78, 170);
  Dummy := Entry(idE0 + 2, '', 190, 78, 310, ES_UNREADABLE);
  Lbl('Quota en Ko :', 12, 110, 170);
  Dummy := Entry(idE0 + 3, IStr(Q), 190, 110, 120, 0);
  Lbl('0 : aucun', 322, 110, 120);
  If Nm = '' Then Lbl('Mot de passe : 8 caract'#138'res au moins, lettres et chiffres.', 12, 146, 496)
  Else Lbl('Mot de passe vide : il ne change pas.', 12, 146, 496);
  Lbl('Nom : lettres sans accents, chiffres, point, - et _.', 12, 170, 496);
  Lbl('Adresse : nom@' + FirstDomain, 12, 194, 496);
  Buttons(234);
  If Nm = '' Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0))
  Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 1));
End;

Procedure AccountOk;
Var Nm, P1, P2, R : String; Q : LongInt;
Begin
  Nm := LoStr(Trim(CtlText(idE0))); P1 := CtlText(idE0 + 1); P2 := CtlText(idE0 + 2); Q := SVal(CtlText(idE0 + 3), -1);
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
  R := UserSet(Nm, P1, Q);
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
            4 : PortsOk;
            5 : RelayOk;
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
              If Ask('Supprimer le compte ' + Nm + ' ? (Ses messages restent sur le disque, dans ' + BoxRoot + '.)',
                     'Comptes', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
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
  ArCmd('H|MAILSRV : couches, fils d''ex'#130'cution et fichiers du Serveur de courriel');
  ArCmd('B|6|24|180|82|B|Clients de courriel|Thunderbird, Outlook,|Courriel d''OS2-Zero,|Python, curl...');
  ArCmd('L|6|108|B|TCP 25 587 109 110 143');
  ArCmd('B|6|128|180|98|K|Fichiers C:\MAILSRV|MAILSRV.CFG r'#130'glages|MAILSRV.USR comptes|MAILSRV.LOG journal|BOITES FILE TEMP');
  ArCmd('B|6|236|180|68|P|Fil de la fen'#136'tre PM|menus, vues, comptes,|param'#138'tres (verrou)');
  ArCmd('B|6|314|180|82|O|Noyau OS2KRNL|fil du serveur pr'#130'-|empt'#130' (KrnTaskCtl 37),|IFS : HPFS, FAT32...');
  ArCmd('Z|198|20|430|378|N|MAILSRV.EXE : fil du serveur (tous les clients)');
  ArCmd('B|206|38|414|38|T|TCPIP32.DLL + pilote (E1000, PCNET, ENA...)|sockets non bloquants ; bsdselect (200 ms)');
  ArCmd('B|206|84|414|68|B|SMTP : 25 (r'#130'ception), 587 (soumission)|EHLO MAIL RCPT DATA ; AUTH PLAIN et LOGIN|' +
    'domaine local : livr'#130' ; ext'#130'rieur : client|identifi'#130' seulement (pas de relais ouvert)');
  ArCmd('B|206|160|414|68|G|POP2 109, POP3 110, IMAP4rev1 143|HELO, USER/PASS, AUTH PLAIN, LOGIN ;|RETR TOP UIDL' +
    ' ; SELECT FETCH STORE COPY|SEARCH APPEND EXPUNGE IDLE NAMESPACE UID');
  ArCmd('B|206|236|414|53|M|Bo'#140'tes : BOITES\COMPTE\INBOX et Fnnn|un fichier .EML par message, INDEX.DAT (UID)');
  ArCmd('B|206|297|414|53|O|File du relais : FILE\Qxxxxxxx.EML et .ENV|smarthost : essai toutes les 5 '#133' 30 min, 48 fois');
  ArCmd('B|206|358|414|38|K|Disques d''OS2-Zero (HPFS, FAT32, NTFS...)|tampons fixes par client (pas de GetMem)');
  ArCmd('D|N|412|76|412|84');
  ArCmd('D|N|412|152|412|160');
  ArCmd('D|N|412|228|412|236');
  ArCmd('D|N|412|289|412|297');
  ArCmd('D|N|412|350|412|358');
  ArCmd('D|B|186|57|206|57');
  ArCmd('A|K|186|176|196|176|196|264|206|264');
  ArCmd('A|K|186|150|194|150|194|120|206|120');
  ArCmd('D|P|186|270|198|270');
  ArCmd('A|O|186|340|202|340|202|323|206|323');
End;

Procedure ArPage2;
Begin
  ArCmd('H|Chemin d''un message : envoi (SMTP), livraison, lecture (IMAP ou POP3)');
  ArCmd('B|10|22|120|18|B|Exp'#130'diteur');
  ArCmd('B|256|22|120|18|N|MAILSRV');
  ArCmd('B|500|22|120|18|G|Destinataire');
  ArCmd('V|B|70|40|396');
  ArCmd('V|N|316|40|396');
  ArCmd('V|G|560|40|396');
  ArCmd('N|4|50|1');
  ArCmd('L|78|44|K|220 ESMTP ; EHLO -> AUTH');
  ArCmd('A|N|316|62|70|62');
  ArCmd('N|4|77|2');
  ArCmd('L|78|71|B|MAIL FROM, RCPT TO:<paul@>');
  ArCmd('A|B|70|89|316|89');
  ArCmd('N|4|104|3');
  ArCmd('L|78|98|B|DATA, lignes, . -> 250 Ok');
  ArCmd('A|B|70|116|316|116');
  ArCmd('N|4|131|4');
  ArCmd('L|324|125|M|TEMP\IN01.TMP -> INBOX\UID.EML');
  ArCmd('T|M|310|133|322|135');
  ArCmd('N|4|158|5');
  ArCmd('L|324|152|G|LOGIN / USER PASS (PBKDF2)');
  ArCmd('A|G|560|170|316|170');
  ArCmd('N|4|185|6');
  ArCmd('L|324|179|N|SELECT INBOX : * 7 EXISTS');
  ArCmd('A|N|316|197|560|197');
  ArCmd('N|4|212|7');
  ArCmd('L|324|206|G|FETCH 7 BODY[] ou RETR 7');
  ArCmd('A|G|560|224|316|224');
  ArCmd('N|4|239|8');
  ArCmd('L|324|233|N|{774} + octets du fichier');
  ArCmd('A|N|316|251|560|251');
  ArCmd('N|4|266|9');
  ArCmd('L|324|260|P|IDLE : * 8 EXISTS (nouveau)');
  ArCmd('A|P|316|278|560|278');
  ArCmd('N|4|293|10');
  ArCmd('L|78|287|R|RCPT ext'#130'rieur : AUTH exig'#130);
  ArCmd('A|R|70|305|316|305');
  ArCmd('N|4|320|11');
  ArCmd('L|324|314|O|FILE\Q*.EML -> smarthost');
  ArCmd('A|O|316|332|626|332');
  ArCmd('N|4|347|12');
  ArCmd('L|324|341|K|STORE \Deleted, EXPUNGE');
  ArCmd('D|K|316|359|560|359');
  ArCmd('N|4|374|13');
  ArCmd('L|78|368|K|QUIT -> 221');
  ArCmd('L|324|368|K|LOGOUT -> * BYE, OK');
  ArCmd('D|K|70|386|560|386');
End;

Procedure ArPage3;
Begin
  ArCmd('H|S'#130'curit'#130' : connexion, identification, relais et limites');
  ArCmd('B|6|24|200|52|B|Nouvelle connexion|adresse verrouill'#130'e ?|trop de clients ? -> 421');
  ArCmd('B|222|24|196|52|R|Echec du mot de passe|1 s d''attente, refus ;|3 essais puis coupure');
  ArCmd('B|434|24|192|52|R|5 '#130'checs d''une adresse|verrouill'#130'e 5 minutes|(r'#130'glable)');
  ArCmd('B|6|92|300|68|G|Comptes (MAILSRV.USR)|PBKDF2-HMAC-SHA-256, sel 16 o,|20 000 tours ; nom inconnu :|m'#136'me' +
    ' calcul ; temps constant');
  ArCmd('B|322|92|304|68|M|Pas de relais ouvert|ext'#130'rieur : client identifi'#130'|(AUTH) et relais sortant ;|sinon' +
    ' 554 5.7.1 (ou 550)');
  ArCmd('A|B|206|50|222|50');
  ArCmd('A|R|418|50|434|50');
  ArCmd('A|B|104|76|104|92');
  ArCmd('A|B|104|84|474|84|474|92');
  ArCmd('Z|4|176|624|108|O|Limites de chaque session');
  ArCmd('B|12|194|200|82|M|SMTP|message <= 10 Mo (SIZE),|32 destinataires,|quota : 452 ou 552,|lignes de 8 Ko');
  ArCmd('B|216|194|200|82|M|POP2, POP3, IMAP|60 s pour s''identifier,|inactivit'#130' 15 min|(IDLE : 30 min),|' +
    'litt'#130'ral <= 64 Ko');
  ArCmd('B|420|194|200|82|M|Disque|un dossier 8.3 par|compte ; dossiers|IMAP Fnnn (noms|jamais sur le disque)');
  ArCmd('L|12|296|R|Pas de TLS (TLS32.DLL n''est qu''un client) : mots de passe en clair sur le');
  ArCmd('L|12|312|R|r'#130'seau ; hors du r'#130'seau local, passer par un tunnel chiffr'#130' (VPN, SSH).');
  ArCmd('L|12|334|K|APOP et CRAM-MD5 refus'#130's : ils demandent le mot de passe en clair sur le');
  ArCmd('L|12|350|K|serveur, qui ne garde qu''un PBKDF2. Aucun mot de passe dans le journal.');
  ArCmd('L|12|372|K|Adresses : <nom@domaine local>, nom+mot@..., postmaster@ et abuse@.');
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
    2 : ArTabName := '2. Message';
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
  S := DataDir + '\MAILSRV.LOG';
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
  HelpBuf : Array[0..2047] Of Byte;
  HelpLen : LongInt;

Procedure HelpAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < 2046 Then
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
  HelpAdd('Le Serveur de courriel re'#135'oit le courriel (SMTP, ports ' + IStr(CfgPort[SvSmtp]) + ' et ' +
          IStr(CfgPort[SvSubm]) + ') et le rend aux clients (POP2 ' + IStr(CfgPort[SvPop2]) + ', POP3 ' +
          IStr(CfgPort[SvPop3]) + ', IMAP ' + IStr(CfgPort[SvImap]) + '). ');
  HelpAdd('Il n''existe que tant que ce programme tourne.'#10#10);
  HelpAdd('1. Options -> Param'#138'tres : nom du serveur et domaines locaux (' + CfgDomains + ').'#10);
  HelpAdd('2. Comptes -> Ajouter un compte : nom, mot de passe (8 caract'#138'res au moins), quota. Adresse : nom@' +
          FirstDomain + '.'#10);
  HelpAdd('3. Serveur -> D'#130'marrer (ou MAILSRV /START).'#10);
  HelpAdd('4. Client de courriel : serveur entrant IMAP (ou POP3) et sortant SMTP 587 avec identification, ');
  HelpAdd('sans chiffrement (ni SSL ni STARTTLS).'#10#10);
  HelpAdd('Options -> Relais sortant : serveur SMTP qui remet le courriel ext'#130'rieur (sinon : local seulement). ');
  HelpAdd('Options -> D'#130'marrer avec OS/2 : ajoute RUN=' + MyExe + ' /START /MIN '#133' CONFIG.SYS.'#10);
  HelpAdd('Affichage : connexions, journal, file d''attente, statistiques.'#10#10);
  HelpAdd('Pas de TLS : hors du r'#130'seau local, passez par un tunnel chiffr'#130' (VPN, SSH). ');
  HelpAdd('F3 : quitter (le serveur s''arr'#136'te).');
  HelpShow('Aide du Serveur de courriel');
End;

Procedure HelpProto;
Begin
  HelpLen := 0;
  HelpAdd('SMTP (RFC 5321) : le client envoie EHLO, MAIL FROM:<exp>, RCPT TO:<dest> (un par destinataire), DATA, ');
  HelpAdd('puis le message termin'#130' par un point seul. R'#130'ponses '#133' 3 chiffres (2xx r'#130'ussi, 3xx suite, ');
  HelpAdd('4xx '#130'chec passager, 5xx refus). Port 587 (RFC 6409) : AUTH PLAIN ou LOGIN obligatoire.'#10#10);
  HelpAdd('POP3 (RFC 1939) : USER, PASS, STAT, LIST, RETR, DELE, TOP, UIDL, QUIT ; les messages DELE sont ');
  HelpAdd('effac'#130's au QUIT. POP2 (RFC 937) : HELO nom mot, READ n, RETR, ACKS, ACKD (effacer), QUIT.'#10#10);
  HelpAdd('IMAP4rev1 (RFC 3501) : commandes '#133' '#130'tiquette (a1 LOGIN...), dossiers (LIST, CREATE, SELECT), ');
  HelpAdd('drapeaux (\Seen, \Deleted...), FETCH de parties MIME, SEARCH, COPY, APPEND, IDLE (RFC 2177) : ');
  HelpAdd('les messages restent sur le serveur.'#10#10);
  HelpAdd('Stockage : un fichier .EML par message dans ' + BoxRoot + '\COMPTE\INBOX (et Fnnn pour les autres ');
  HelpAdd('dossiers IMAP), avec INDEX.DAT (UID, drapeaux, taille, date).');
  HelpShow('Protocoles SMTP, POP2, POP3 et IMAP');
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
          cmStart : StartServer;
          cmStop : StopServer;
          cmKick : If CliCount > 0 Then KickAll := True;
          cmQueue :
            Begin
              QueueForce := True;
              QueueKick := True;
              ViewIx := 2;
            End;
          cmUsers : OpenUsers;
          cmAddUser : OpenAccount('');
          cmView0..cmView0 + 3 : ViewIx := (Mp1 And $FFFF) - cmView0;
          cmSettings : OpenSettings;
          cmPorts : OpenPorts;
          cmRelay : OpenRelay;
          cmAuto :
            If Not SetAutoStart(Not AutoOn) Then
              Dummy := Ask('Impossible de modifier ' + CfgSysPath + ' (disque en lecture seule ?).', 'Options',
                           MB_OK Or MB_ICONERROR);
          cmHelp : Help;
          cmProto : HelpProto;
          cmArch : ArOpen('Architecture du Serveur de courriel', MainFr, MainCl);
          cmAbout :
            Dummy := Ask('Serveur de courriel d''OS2-Zero, version ' + AppVer + '.'#10 +
              'SMTP (RFC 5321, 6409), POP2 (RFC 937), POP3 (RFC 1939), IMAP4rev1 (RFC 3501) ; mots de passe en ' +
              'PBKDF2-HMAC-SHA-256. Programme '#130'crit en Pascal (OS2PC).', 'A propos', MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If CliCount > 0 Then
          If Ask(IStr(CliCount) + ' client(s) connect'#130'(s). Arr'#136'ter le serveur et quitter ?',
                 'Serveur de courriel', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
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
  Dummy := WinRegisterClass(Hab, Z('MailSrvMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('MailSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; ArFrame := 0; ViewIx := 0;
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('MailSrvMain'), Z2('Serveur de courriel'), 0, 0, 0,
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
  MAdd(cmQueue, '~Envoyer la file d''attente');
  MSubEnd;
  MSubBegin(302, '~Comptes');
  MAdd(cmUsers, '~G'#130'rer les comptes...');
  MAdd(cmAddUser, '~Ajouter un compte...');
  MSubEnd;
  MSubBegin(303, 'Affic~hage');
  MAdd(cmView0, '~Connexions en cours');
  MAdd(cmView0 + 1, '~Journal');
  MAdd(cmView0 + 2, '~File d''attente');
  MAdd(cmView0 + 3, '~Statistiques');
  MSubEnd;
  MSubBegin(304, '~Options');
  MAdd(cmSettings, '~Param'#138'tres...');
  MAdd(cmPorts, '~Services et ports...');
  MAdd(cmRelay, '~Relais sortant...');
  MAdd(0, '');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MSubEnd;
  MSubBegin(305, '~Aide');
  MAdd(cmHelp, '~Utilisation'#9'F1');
  MAdd(cmProto, '~Protocoles...');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos du Serveur de courriel');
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
  If OptStart Then StartServer;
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
  ApplyPorts;
  SrvStop := False;
  {$IFDEF OS2PC}
  { lance par CONFIG.SYS avant le bureau : attendre Presentation Manager }
  If OptStart Then WaitDesktop;
  RunWindow;
  Dummy := 0;
  {$ELSE}
  ServerLoop;
  If SrvMsg <> '' Then WriteLn('MAILSRV : ', SrvMsg);
  {$ENDIF}
END.
