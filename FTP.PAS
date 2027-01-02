{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: FTP - clone de la commande ftp (client FTP en mode texte
                d'OS/2 Warp, de Windows et de BSD) : memes options, memes
                commandes interactives (open, user, ls, dir, get, put,
                mget, mput, reget, rename, delete, mkdir...), modes
                passif (EPSV, PASV) et actif (PORT), scripts (-s:),
                fichier NETRC et entree standard redirigee.
}

{ FTP est une commande en mode texte d'OS2-Zero qui reprend la commande
  ftp d'IBM TCP/IP pour OS/2 Warp, de Windows et de BSD. Elle part de
  FTP.PAS du depot NETWORKKIT-P de l'auteur (client FTP de base de
  Turbo Pascal et Free Pascal : open, user, ls, cd, pwd, quit), complete
  pour en faire un vrai client : transferts, jokers, modes de donnees,
  scripts, macros et NETRC.

  Ligne de commande :

    FTP [-v] [-n] [-i] [-d] [-g] [-t] [-p] [-A] [-s:fichier] [-w:taille]
        [-P:port] [hote [port]]
    FTP ftp://[utilisateur[:motdepasse]@]hote[:port]/chemin

    -v          n'affiche pas les reponses du serveur (sauf les erreurs)
    -n          pas d'ouverture de session automatique a la connexion
    -i          pas de confirmation pour mget, mput et mdelete
    -d          debogage : affiche les commandes envoyees au serveur
    -g          pas de jokers dans les noms de fichiers locaux et
                distants (glob)
    -t          trace des connexions de donnees
    -p          mode passif (par defaut ; -a et FTPMODE=active : actif)
    -A          session anonyme (anonymous)
    -s:fichier  lit les commandes dans un fichier (puis l'entree
                standard) ; les reponses aux questions (nom, mot de
                passe) sont lues dans le fichier, comme sous Windows
    -w:taille   taille du tampon de transfert (512 a 32768 octets)
    -P:port     port du serveur (21 par defaut)
    -x:, -r:, -b:, -e : acceptes pour la compatibilite, sans effet
    /?, --help  aide ; --version : version

  Une adresse ftp:// telecharge le fichier nomme (dans le repertoire
  courant) puis quitte, comme la commande ftp de BSD ; si elle se
  termine par '/', la session s'ouvre dans ce repertoire.

  Commandes interactives (invite "ftp> ") : !, $, ?, account, active,
  append, ascii, bell, binary, bye, case, cd, cdup, chmod, close, cr,
  debug, delete, dir, disconnect, epsv, exit, form, get, glob, hash,
  help, idle, image, lcd, literal, lpwd, ls, macdef, mdelete, mdir,
  mget, mkdir, mls, mode, modtime, mput, newer, nlist, open, pass,
  passive, prompt, put, pwd, quit, quote, recv, reget, remotehelp,
  rename, reset, restart, rhelp, rmdir, rstatus, runique, send, site,
  size, status, struct, sunique, system, tenex, trace, type, umask,
  user, verbose. "help commande" donne le detail d'une commande.

  Fonctionnement :
  - connexion de commande : lignes terminees par CR LF, reponses sur
    plusieurs lignes (123-... 123 ...), sequences Telnet (IAC) retirees ;
    421 ou connexion coupee : la session est fermee ;
  - connexion de donnees : passif par defaut (EPSV, puis PASV si le
    serveur ne connait pas EPSV ; l'adresse de PASV est remplacee par
    celle du serveur de la connexion de commande, comme curl), actif
    avec "active" (PORT : une socket d'ecoute sur un port libre) ;
  - ascii : fins de ligne CR LF sur le reseau ; a la reception, elles
    deviennent celles du systeme local (CR LF sous OS/2, LF sous
    Linux ; "cr" le desactive) ; a l'envoi, un LF seul devient CR LF ;
  - apres l'ouverture de session : SYST (binaire d'office pour un
    serveur "UNIX Type: L8", comme BSD) et FEAT : si le serveur
    annonce UTF8, OPTS UTF8 ON et les noms passent de la page 850
    d'OS2-Zero a UTF-8 dans les deux sens ;
  - jokers : mput les developpe sur le disque local (DosFindFirst) ;
    mget et mdelete demandent la liste du repertoire distant (NLST)
    et comparent les noms eux-memes (les serveurs ne developpent pas
    tous les jokers) ;
  - reget et restart : REST (reprise d'un telechargement) ;
  - saisie : une ligne de la console (edition et echo du noyau) ; le
    mot de passe est tape sans echo (KbdCharIn sous OS2-Zero, termios
    sous Linux) ; entree redirigee (FTP < fichier, tube, -s:) : les
    commandes sont lues ligne par ligne et recopiees apres l'invite ;
    fin de fichier : fin de la session (comme "quit") ;
  - NETRC : variable NETRC, sinon %ETC%\NETRC (comme TCP/IP d'IBM),
    %HOME%\NETRC, C:\NETRC (~/.netrc sous Linux) : machine, default,
    login, password, account, macdef (la macro "init" est executee
    apres l'ouverture de session) ;
  - macros : macdef nom (lignes jusqu'a une ligne vide), "$ nom args"
    ($1 a $9 remplaces par les arguments) ;
  - !commande : CMD.EXE /C commande (COMSPEC) ; "!" seul : CMD.EXE.

  Codes de sortie : 0 tout s'est bien passe ; 1 une commande ou un
  transfert a echoue (reponse 4xx ou 5xx du serveur, fichier local
  illisible) ; 2 erreur dans la ligne de commande ; 3 connexion
  impossible (hote inconnu, connexion refusee, coupee) ; 4 ouverture
  de session refusee. Le premier probleme rencontre donne le code.

  Limites : pas d'IPv6 (EPRT et EPSV 2), pas de FTPS (AUTH TLS),
  fichiers de moins de 2 Go, pas d'interruption d'un transfert par
  Ctrl+C (ABOR), modes MODE B/C et STRU R non pris en charge (MODE S,
  STRU F et FORM N seulement, comme la plupart des clients).

  Le programme se compile aussi avec Free Pascal sous Linux
  (fpc -Mtp -O1 -oftp FTP.PAS) pour les essais contre un serveur FTP ;
  les messages en page 850 y sont convertis en UTF-8.

  Origine : FTP.PAS du depot NETWORKKIT-P
  (https://github.com/gladir/NETWORKKIT-P) ; sockets de TCPIP32.DLL
  comme APPS/FTPCLI.PAS (Client FTP) et APPS/FTPSRV.PAS (Serveur FTP).
}

Program Ftp;

{$R-,S-,I-}

{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets, TermIO, NetDB;
{$ENDIF}

Const
  FtpVer = '1.0';
  MaxArgs = 40;
  MaxMac = 16;
  MaxMacLn = 32;
  MaxRep = 64;
  XMax = 32768;
  MaxList = 512;
  CtlTimeout = 120000;          { attente d'une reponse du serveur }
  DataTimeout = 120000;         { silence sur la connexion de donnees }
  AcceptTimeout = 30000;        { mode actif : attente du serveur }

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TZ = Array[0..299] Of Byte;

Var
  Dummy : LongInt;

{ ==================================================================== }
{ Couche du systeme : OS2-Zero (DOSCALLS, KBDCALLS, TCPIP32) ou Linux   }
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
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryHType(H, PType, PAttr : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KCreateProcess(App, Cmd, PAttr, TAttr, Inherit, Flags, Env, Dir, SInfo, PInfo : LongInt) : LongInt; External 'DOSCALLS' Name 'CreateProcessA';
Function KWaitForSingleObject(H, Ms : LongInt) : LongInt; External 'DOSCALLS' Name 'WaitForSingleObject';
Function KGetExitCodeProcess(H, PCode : LongInt) : LongInt; External 'DOSCALLS' Name 'GetExitCodeProcess';
Function KCloseHandle(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KbdCharIn(PKey, Wait, H : LongInt) : LongInt; External 'KBDCALLS';
Function SockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockBind(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'bind';
Function SockListen(S, B : LongInt) : LongInt; External 'TCPIP32' Name 'listen';
Function SockAccept(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'accept';
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SockName(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'getsockname';
Function SockPeer(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'getpeername';
Function SockHostByName(N : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';

Procedure ZTo(Const S : String; Var B : TZ);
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

Function PeekL(A : LongInt) : LongInt;
Begin
  PeekL := PeekB(A) Or (PeekB(A + 1) Shl 8) Or (PeekB(A + 2) Shl 16) Or (PeekB(A + 3) Shl 24);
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

{ millisecondes (compteur qui ne recule pas) }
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

Function PEnv(Const Name : String) : String;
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

{ la poignee est-elle la console (et non un fichier ou un tube) ? }
Function IsTty(H : LongInt) : Boolean;
{$IFDEF OS2PC}
Var T, A : LongInt;
Begin
  T := 0; A := 0;
  If DosQueryHType(H, LongInt(@T), LongInt(@A)) <> 0 Then IsTty := False
  Else IsTty := (T And 255) = 1;
End;
{$ELSE}
Begin
  IsTty := IsATTY(H) = 1;
End;
{$ENDIF}

{ --- fichiers locaux --- }

Function POpenRead(Const Name : String; Var H : LongInt) : Boolean;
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

{ Mode : 0 cree ou remplace ; 1 ajoute a la fin ; 2 ouvre sans tronquer
  (reprise) ; le fichier est cree s'il manque }
Function POpenWrite(Const Name : String; Mode : LongInt; Var H : LongInt) : Boolean;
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

Function PRead(H : LongInt; P : Pointer; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosRead(H, LongInt(P), N, LongInt(@A)) <> 0 Then PRead := -1 Else PRead := A;
End;
{$ELSE}
Begin
  PRead := fpRead(H, PBytes(P)^, N);
End;
{$ENDIF}

Function PWrite(H : LongInt; P : Pointer; N : LongInt) : Boolean;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  PWrite := (DosWrite(H, LongInt(P), N, LongInt(@A)) = 0) And (A = N);
End;
{$ELSE}
Var R, D : LongInt; Q : PBytes;
Begin
  PWrite := False;
  Q := P; D := 0;
  While D < N Do
  Begin
    R := fpWrite(H, Q^[D], N - D);
    If R <= 0 Then Exit;
    D := D + R;
  End;
  PWrite := True;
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

{ dates : secondes depuis le 1er janvier 1970 }
Function UnixTime(Y, Mo, D, H, Mi, S : LongInt) : LongInt;
Var Days, A, Yy, M2 : LongInt;
Begin
  A := (14 - Mo) Div 12;
  Yy := Y + 4800 - A;
  M2 := Mo + 12 * A - 3;
  Days := D + (153 * M2 + 2) Div 5 + 365 * Yy + Yy Div 4 - Yy Div 100 + Yy Div 400 - 32045 - 2440588;
  UnixTime := Days * 86400 + H * 3600 + Mi * 60 + S;
End;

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

{ taille, date (Unix) et dossier ; Faux si le fichier n'existe pas }
Function PInfo(Name : String; Var Size, MTime : LongInt; Var IsDir : Boolean) : Boolean;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; Z : TZ; Dt, Tm : LongInt;
Begin
  PInfo := False;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  ZTo(Name, Z);
  If DosQueryPathInfo(LongInt(@Z), 1, LongInt(@B), 24) <> 0 Then Exit;
  Size := B[12] Or (B[13] Shl 8) Or (B[14] Shl 16) Or (B[15] Shl 24);
  Dt := B[8] Or (B[9] Shl 8); Tm := B[10] Or (B[11] Shl 8);
  If Dt = 0 Then MTime := UnixTime(1980, 1, 1, 0, 0, 0)
  Else MTime := UnixTime(1980 + ((Dt Shr 9) And 127), (Dt Shr 5) And 15, Dt And 31,
                         (Tm Shr 11) And 31, (Tm Shr 5) And 63, (Tm And 31) * 2);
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

Function PExists(Const Name : String) : Boolean;
Var Sz, Mt : LongInt; D : Boolean;
Begin
  PExists := PInfo(Name, Sz, Mt, D);
End;

{ parcours d'un dossier local }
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
  If Dir = '' Then Dir := '.';
  If Dir[Length(Dir)] <> '\' Then Dir := Dir + '\';
  ZTo(Dir + '*', Z);
  If DosFindFirst(LongInt(@Z), LongInt(@F.H), $37, LongInt(@F.B), 320, LongInt(@N), 1) <> 0 Then
  Begin
    PFindOpen := False;
    Exit;
  End;
  F.Open := N > 0;
  F.First := True;
  PFindOpen := True;
End;
{$ELSE}
Begin
  If Dir = '' Then Dir := '.';
  F.Path := Slash(Dir);
  F.D := fpOpenDir(F.Path);
  F.Open := F.D <> Nil;
  PFindOpen := F.Open;
End;
{$ENDIF}

{ entree suivante (. et .. sautes) ; Faux a la fin }
Function PFindNext(Var F : TFind; Var Nm : String; Var IsDir : Boolean) : Boolean;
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
      IsDir := (F.B[24] And $10) <> 0;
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
    If (Nm <> '.') And (Nm <> '..') Then
    Begin
      IsDir := (fpStat(F.Path + '/' + Nm, St) = 0) And fpS_ISDIR(St.st_mode);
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

{ repertoire local courant }
Function PGetCwd : String;
{$IFDEF OS2PC}
Var D, M, L, K : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  D := 0; M := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@M));
  If (D < 1) Or (D > 26) Then D := 3;
  L := 260;
  FillChar(B, SizeOf(B), 0);
  S := Chr(Ord('A') + D - 1) + ':\';
  If DosQueryCurrentDir(0, LongInt(@B), LongInt(@L)) = 0 Then
  Begin
    K := 0;
    While (K < 250) And (B[K] <> 0) Do
    Begin
      S := S + Chr(B[K]);
      Inc(K);
    End;
  End;
  PGetCwd := S;
End;
{$ELSE}
Var S : String;
Begin
  GetDir(0, S);
  PGetCwd := S;
End;
{$ENDIF}

Function PChDir(Dir : String) : Boolean;
{$IFDEF OS2PC}
Var Z : TZ; D : LongInt;
Begin
  PChDir := False;
  If (Length(Dir) >= 2) And (Dir[2] = ':') Then
  Begin
    D := Ord(UpCase(Dir[1])) - Ord('A') + 1;
    If (D < 1) Or (D > 26) Then Exit;
    If DosSetDefaultDisk(D) <> 0 Then Exit;
    Delete(Dir, 1, 2);
    If Dir = '' Then
    Begin
      PChDir := True;
      Exit;
    End;
  End;
  If (Length(Dir) > 1) And (Dir[Length(Dir)] = '\') Then Delete(Dir, Length(Dir), 1);
  ZTo(Dir, Z);
  PChDir := DosSetCurrentDir(LongInt(@Z)) = 0;
End;
{$ELSE}
Begin
  PChDir := fpChDir(Slash(Dir)) = 0;
End;
{$ENDIF}

{ commande de l'interpreteur (COMSPEC, sinon C:\CMD.EXE) ; Cmd vide :
  l'interpreteur seul (EXIT pour revenir) }
Function PShell(Const Cmd : String) : LongInt;
{$IFDEF OS2PC}
Var PInf : Array[0..3] Of LongInt; SInf : Array[0..16] Of LongInt;
    Code, R : LongInt; L : TZ; Sh : String;
Begin
  PShell := -1;
  Sh := PEnv('COMSPEC');
  If Sh = '' Then Sh := 'C:\CMD.EXE';
  If Cmd <> '' Then Sh := Sh + ' /C ' + Cmd;
  FillChar(PInf, SizeOf(PInf), 0);
  FillChar(SInf, SizeOf(SInf), 0);
  SInf[0] := 68;
  ZTo(Sh, L);
  R := KCreateProcess(0, LongInt(@L), 0, 0, 1, 0, 0, 0, LongInt(@SInf[0]), LongInt(@PInf[0]));
  If R <> 0 Then
  Begin
    Dummy := KWaitForSingleObject(PInf[0], -1);
    Code := 0;
    Dummy := KGetExitCodeProcess(PInf[0], LongInt(@Code));
    Dummy := KCloseHandle(PInf[0]);
    PShell := Code;
  End;
End;
{$ELSE}
Var Sh : String;
Begin
  If Cmd = '' Then
  Begin
    Sh := GetEnv('SHELL');
    If Sh = '' Then Sh := '/bin/sh';
    PShell := fpSystem(Sh);
  End
  Else PShell := fpSystem(Cmd);
End;
{$ENDIF}

{ ==================================================================== }
{ Sockets (TCP, IPv4) : adresses en ordre de l'hote (premier octet dans  }
{ les 8 bits de poids fort)                                             }
{ ==================================================================== }

Var
  NetReady : Boolean;

Function PNetInit : Boolean;
Begin
  If Not NetReady Then
  Begin
    {$IFDEF OS2PC}
    Dummy := SockInit;
    {$ENDIF}
    NetReady := True;
  End;
  PNetInit := True;
End;

Function ParseIp(Const S : String; Var Ip : LongInt) : Boolean;
Var K, N, V, Dots : LongInt;
Begin
  ParseIp := False;
  Ip := 0; V := -1; Dots := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If V < 0 Then V := 0;
      V := V * 10 + Ord(S[K]) - 48;
      If V > 255 Then Exit;
    End
    Else If S[K] = '.' Then
    Begin
      If V < 0 Then Exit;
      Ip := (Ip Shl 8) Or V;
      V := -1;
      Inc(Dots);
    End
    Else Exit;
  End;
  If (V < 0) Or (Dots <> 3) Then Exit;
  N := V;
  Ip := (Ip Shl 8) Or N;
  ParseIp := True;
End;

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

{ nom d'hote -> adresse ; Faux s'il est inconnu }
Function PResolve(Const Host : String; Var Ip : LongInt) : Boolean;
{$IFDEF OS2PC}
Var Z : TZ; H, P : LongInt;
Begin
  PResolve := True;
  If ParseIp(Host, Ip) Then Exit;
  ZTo(Host, Z);
  H := SockHostByName(LongInt(@Z));
  If H = 0 Then
  Begin
    PResolve := False;
    Exit;
  End;
  { hostent d'OS/2 : h_addr_list en +16 ; adresse dans l'ordre du reseau }
  P := PeekL(PeekL(H + 16));
  If P = 0 Then
  Begin
    PResolve := False;
    Exit;
  End;
  Ip := (PeekB(P) Shl 24) Or (PeekB(P + 1) Shl 16) Or (PeekB(P + 2) Shl 8) Or PeekB(P + 3);
End;
{$ELSE}
Var H : THostEntry;
Begin
  PResolve := True;
  If ParseIp(Host, Ip) Then Exit;
  If GetHostByName(Host, H) Or ResolveHostByName(Host, H) Then Ip := LongInt(H.Addr.s_addr)
  Else PResolve := False;
End;
{$ENDIF}

{ connexion sortante (bloquante) ; -1 : echec }
Function PConnect(Ip, Port : LongInt) : LongInt;
Var S : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K : LongInt;
{$ELSE}
    A : TInetSockAddr; One : LongInt;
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
  One := 1;
  fpSetSockOpt(S, 6, 1, @One, 4);
  {$ENDIF}
  PConnect := S;
End;

{ socket d'ecoute sur un port libre (mode actif) ; rend son port }
Function PListen(Var Port : LongInt) : LongInt;
Var S : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; K, N : LongInt;
{$ELSE}
    A : TInetSockAddr; Len : TSockLen;
{$ENDIF}
Begin
  PListen := -1;
  {$IFDEF OS2PC}
  S := SockSocket(2, 1, 0);
  If S < 0 Then Exit;
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2;
  If (SockBind(S, LongInt(@A), 16) <> 0) Or (SockListen(S, 1) <> 0) Then
  Begin
    Dummy := SockClose(S);
    Exit;
  End;
  N := 16;
  For K := 0 To 15 Do A[K] := 0;
  Dummy := SockName(S, LongInt(@A), LongInt(@N));
  Port := (A[2] Shl 8) Or A[3];
  {$ELSE}
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then Exit;
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET; A.sin_port := 0; A.sin_addr.s_addr := 0;
  If (fpBind(S, @A, SizeOf(A)) <> 0) Or (fpListen(S, 1) <> 0) Then
  Begin
    fpClose(S);
    Exit;
  End;
  Len := SizeOf(A);
  fpGetSockName(S, @A, @Len);
  Port := ntohs(A.sin_port);
  {$ENDIF}
  PListen := S;
End;

{ adresse locale (Local) ou distante d'une connexion }
Function PSockIp(S : LongInt; Local : Boolean) : LongInt;
{$IFDEF OS2PC}
Var A : Array[0..15] Of Byte; N, K, R : LongInt;
Begin
  N := 16;
  For K := 0 To 15 Do A[K] := 0;
  If Local Then R := SockName(S, LongInt(@A), LongInt(@N))
  Else R := SockPeer(S, LongInt(@A), LongInt(@N));
  If R <> 0 Then PSockIp := 0
  Else PSockIp := (A[4] Shl 24) Or (A[5] Shl 16) Or (A[6] Shl 8) Or A[7];
End;
{$ELSE}
Var A : TInetSockAddr; Len : TSockLen; R : LongInt;
Begin
  Len := SizeOf(A);
  FillChar(A, SizeOf(A), 0);
  If Local Then R := fpGetSockName(S, @A, @Len) Else R := fpGetPeerName(S, @A, @Len);
  If R <> 0 Then PSockIp := 0
  Else PSockIp := LongInt(ntohl(A.sin_addr.s_addr));
End;
{$ENDIF}

{ attente qu'une socket soit lisible (donnees, connexion entrante, fin) }
Type
  TSockSet = Array[0..31] Of LongInt;

Function PWaitRd(S, Ms : LongInt) : Boolean;
Var R : TSockSet; Hi : LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt;
{$ELSE}
    Tv : TTimeVal;
{$ENDIF}
Begin
  PWaitRd := False;
  If (S < 0) Or (S >= 1024) Then Exit;
  FillChar(R, SizeOf(R), 0);
  R[S Shr 5] := 1 Shl (S And 31);
  Hi := S + 1;
  {$IFDEF OS2PC}
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  If Hi > 128 Then Hi := 128;
  PWaitRd := SockSelect(Hi, LongInt(@R), 0, 0, LongInt(@Tv)) > 0;
  {$ELSE}
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  PWaitRd := fpSelect(Hi, @R, Nil, Nil, @Tv) > 0;
  {$ENDIF}
End;

{ connexion entrante (mode actif) ; -1 : aucune dans le delai }
Function PAccept(L, Ms : LongInt) : LongInt;
Var S : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; N : LongInt;
{$ELSE}
    A : TInetSockAddr; Len : TSockLen;
{$ENDIF}
Begin
  PAccept := -1;
  If Not PWaitRd(L, Ms) Then Exit;
  {$IFDEF OS2PC}
  N := 16;
  S := SockAccept(L, LongInt(@A), LongInt(@N));
  {$ELSE}
  Len := SizeOf(A);
  S := fpAccept(L, @A, @Len);
  {$ENDIF}
  PAccept := S;
End;

{ > 0 octets ; 0 fin de la connexion ; < 0 erreur }
Function PRecv(S : LongInt; P : Pointer; N : LongInt) : LongInt;
Begin
  {$IFDEF OS2PC}
  PRecv := SockRecv(S, LongInt(P), N, 0);
  {$ELSE}
  PRecv := fpRecv(S, P, N, 0);
  {$ENDIF}
End;

{ envoie tout le tampon ; Faux si la connexion est coupee }
Function PSendAll(S : LongInt; P : Pointer; N : LongInt) : Boolean;
Var R, D : LongInt; Q : PBytes;
Begin
  PSendAll := False;
  Q := P; D := 0;
  While D < N Do
  Begin
    {$IFDEF OS2PC}
    R := SockSend(S, LongInt(@Q^[D]), N - D, 0);
    {$ELSE}
    R := fpSend(S, @Q^[D], N - D, MSG_NOSIGNAL);
    {$ENDIF}
    If R <= 0 Then Exit;
    D := D + R;
  End;
  PSendAll := True;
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

{ ==================================================================== }
{ Chaines et conversions                                                }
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
  While (S <> '') And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (S <> '') And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9) Or (S[Length(S)] = #13) Or (S[Length(S)] = #10)) Do
    Delete(S, Length(S), 1);
  Trim := S;
End;

Function StrToL(Const S : String; Var V : LongInt) : Boolean;
Var K : LongInt;
Begin
  StrToL := False;
  V := 0;
  If S = '' Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    If V > 214748363 Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
  End;
  StrToL := True;
End;

{ nombre avec des espaces entre les milliers (1 234 567) }
Function NumStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(V);
  R := ''; N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[K] <> '-') Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  NumStr := R;
End;

{ page de code 850 (OS2-Zero) <-> UTF-8 (noms du serveur, terminal Linux) }
Const
  Cp850U : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7,
    $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA,
    $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE,
    $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE,
    $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

Function ToUtf8(Const S : String) : String;
Var K, U : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then
    Begin
      If Length(R) < 255 Then R := R + S[K];
    End
    Else
    Begin
      U := Cp850U[Ord(S[K])];
      If U < $800 Then
      Begin
        If Length(R) < 254 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And 63));
      End
      Else If Length(R) < 253 Then
        R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And 63)) + Chr($80 Or (U And 63));
    End;
  End;
  ToUtf8 := R;
End;

{ UTF-8 -> page 850 ; une suite qui n'est pas de l'UTF-8 reste telle
  quelle ; un caractere absent de la page 850 devient '?' }
Function FromUtf8(Const S : String) : String;
Var K, C, N, U, J : LongInt; R : String; Ok : Boolean;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < $80 Then
    Begin
      R := R + S[K];
      Inc(K);
    End
    Else
    Begin
      If (C And $E0) = $C0 Then Begin N := 1; U := C And $1F; End
      Else If (C And $F0) = $E0 Then Begin N := 2; U := C And $0F; End
      Else If (C And $F8) = $F0 Then Begin N := 3; U := C And $07; End
      Else Begin N := -1; U := 0; End;
      Ok := (N > 0) And (K + N <= Length(S));
      If Ok Then
        For J := 1 To N Do
          If (Ord(S[K + J]) And $C0) <> $80 Then Ok := False
          Else U := (U Shl 6) Or (Ord(S[K + J]) And 63);
      If Not Ok Then
      Begin
        R := R + S[K];
        Inc(K);
      End
      Else
      Begin
        C := 0;
        For J := 128 To 255 Do
          If (C = 0) And (Cp850U[J] = U) Then C := J;
        If C = 0 Then R := R + '?' Else R := R + Chr(C);
        K := K + N + 1;
      End;
    End;
  End;
  FromUtf8 := R;
End;

{ ==================================================================== }
{ Sortie (console ou fichier) et saisie                                 }
{ ==================================================================== }

Var
  OutBuf : Array[0..4095] Of Byte;
  OutN : LongInt;
  InTty : Boolean;              { entree standard = console }
  InBuf : Array[0..1023] Of Byte;
  InPos, InLen : LongInt;
  InEof : Boolean;
  ScrH : LongInt;               { script de -s: (-1 : aucun) }
  ScrBuf : Array[0..1023] Of Byte;
  ScrPos, ScrLen : LongInt;
  ScrName : String;

Procedure OutFlush;
Begin
  If OutN > 0 Then Dummy := Ord(PWrite(1, @OutBuf, OutN));
  OutN := 0;
End;

Procedure OutRaw(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    If OutN >= SizeOf(OutBuf) - 2 Then OutFlush;
    {$IFDEF OS2PC}
    If S[K] = #10 Then
    Begin
      OutBuf[OutN] := 13;
      Inc(OutN);
    End;
    {$ENDIF}
    OutBuf[OutN] := Ord(S[K]);
    Inc(OutN);
  End;
End;

{ message du programme (page 850) }
Procedure Say(Const S : String);
Begin
  {$IFDEF OS2PC}
  OutRaw(S);
  {$ELSE}
  OutRaw(ToUtf8(S));
  {$ENDIF}
End;

Procedure SayLn(Const S : String);
Begin
  Say(S);
  OutRaw(#10);
  OutFlush;
End;

{ ==================================================================== }
{ Etat de la session                                                    }
{ ==================================================================== }

Var
  Verbose, Debug, Trace, Interactive, Prompting, Globbing, Hashing, Bell : Boolean;
  AutoLogin, Anonymous, Passive, Epsv, CrStrip, MapCase, SunQ, RunQ : Boolean;
  PassAuto : Boolean;          { passif refuse : essai en actif }
  Connected, LoggedIn, Utf8 : Boolean;
  Ctl : LongInt;                { socket de la connexion de commande }
  CtlBuf : Array[0..4095] Of Byte;
  CtlPos, CtlLen : LongInt;
  HostName : String;
  HostIp, HostPort, DefPort : LongInt;
  TypeCh : Char;                { A ascii, I binaire, L tenex }
  XferSize : LongInt;
  HashSize : LongInt;
  RestPoint : LongInt;          { restart : position de reprise }
  ExitCode : LongInt;
  FeatEpsv, FeatKnown : Boolean;
  RepCode : LongInt;
  ErrShow : Boolean;            { reponses cachees : erreurs affichees }
  RepN : LongInt;
  RepLn : Array[0..MaxRep - 1] Of String;
  XBuf : Array[0..XMax - 1] Of Byte;
  CvBuf : Array[0..2 * XMax + 1] Of Byte;
  PrevCh : Byte;                { conversion ascii : octet precedent }
  PendCR : Boolean;
  Quitting : Boolean;
  { macros }
  MacN : LongInt;
  MacName : Array[0..MaxMac - 1] Of String[32];
  MacCnt : Array[0..MaxMac - 1] Of LongInt;
  MacLn : Array[0..MaxMac - 1, 0..MaxMacLn - 1] Of String;
  MacDepth : LongInt;
  { ligne de commande analysee }
  ArgC : LongInt;
  ArgV : Array[0..MaxArgs - 1] Of String;
  ArgRest : String;             { texte apres le nom de la commande }
  { NETRC }
  NrLogin, NrPass, NrAcct : String;
  NrFound : Boolean;
  { liste de noms (mget, mput, mdelete) }
  LstN : LongInt;
  LstName : Array[0..MaxList - 1] Of String;

Procedure SetExit(Code : LongInt);
Begin
  If ExitCode = 0 Then ExitCode := Code;
End;

{ la chaine est-elle de l'UTF-8 valide (avec au moins un caractere
  hors ASCII) ? }
Function IsUtf8(Const S : String) : Boolean;
Var K, C, N : LongInt; Hi : Boolean;
Begin
  IsUtf8 := False;
  Hi := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < $80 Then N := 0
    Else If (C And $E0) = $C0 Then N := 1
    Else If (C And $F0) = $E0 Then N := 2
    Else If (C And $F8) = $F0 Then N := 3
    Else Exit;
    If N > 0 Then Hi := True;
    Inc(K);
    While N > 0 Do
    Begin
      If (K > Length(S)) Or ((Ord(S[K]) And $C0) <> $80) Then Exit;
      Inc(K);
      Dec(N);
    End;
  End;
  IsUtf8 := Hi;
End;

{ texte du reseau (reponses, listes) -> affichage ; sous OS2-Zero, l'UTF-8
  (OPTS UTF8, ou texte qui en est) passe en page 850 }
Function FromNet(Const S : String) : String;
Begin
  {$IFDEF OS2PC}
  If Utf8 Or IsUtf8(S) Then FromNet := FromUtf8(S) Else FromNet := S;
  {$ELSE}
  FromNet := S;
  {$ENDIF}
End;

Function ToNet(Const S : String) : String;
Begin
  {$IFDEF OS2PC}
  If Utf8 Then ToNet := ToUtf8(S) Else ToNet := S;
  {$ELSE}
  ToNet := S;
  {$ENDIF}
End;

Procedure NetLn(Const S : String);
Begin
  OutRaw(FromNet(S));
  OutRaw(#10);
  OutFlush;
End;

{ --- saisie --- }

Function ReadStd(Var S : String) : Boolean;
Var C : Byte; Got : Boolean;
Begin
  S := ''; Got := False;
  ReadStd := False;
  Repeat
    If InPos >= InLen Then
    Begin
      If InEof Then
      Begin
        ReadStd := Got;
        Exit;
      End;
      OutFlush;
      InLen := PRead(0, @InBuf, SizeOf(InBuf));
      InPos := 0;
      If InLen <= 0 Then
      Begin
        InLen := 0;
        InEof := True;
        ReadStd := Got;
        Exit;
      End;
    End;
    C := InBuf[InPos];
    Inc(InPos);
    Got := True;
    If C = 10 Then
    Begin
      ReadStd := True;
      Exit;
    End;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
End;

Function ReadScr(Var S : String) : Boolean;
Var C : Byte; Got : Boolean;
Begin
  S := ''; Got := False;
  ReadScr := False;
  Repeat
    If ScrPos >= ScrLen Then
    Begin
      ScrLen := PRead(ScrH, @ScrBuf, SizeOf(ScrBuf));
      ScrPos := 0;
      If ScrLen <= 0 Then
      Begin
        ScrLen := 0;
        ReadScr := Got;
        Exit;
      End;
    End;
    C := ScrBuf[ScrPos];
    Inc(ScrPos);
    Got := True;
    If C = 10 Then
    Begin
      ReadScr := True;
      Exit;
    End;
    If (C <> 13) And (C <> 26) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
End;

{ les questions viennent-elles de la console ? }
Function FromConsole : Boolean;
Begin
  FromConsole := (ScrH < 0) And InTty;
End;

{ mot de passe tape a la console, sans echo }
Function ReadHidden(Var S : String) : Boolean;
{$IFDEF OS2PC}
Var K : Array[0..9] Of Byte; C : LongInt;
Begin
  S := '';
  OutFlush;
  Repeat
    FillChar(K, SizeOf(K), 0);
    If KbdCharIn(LongInt(@K), 0, 0) <> 0 Then
    Begin
      ReadHidden := S <> '';
      Exit;
    End;
    C := K[0];
    If (C = 8) And (S <> '') Then Delete(S, Length(S), 1)
    Else If (C = 27) Then S := ''
    Else If (C >= 32) And (Length(S) < 255) Then S := S + Chr(C);
  Until (C = 13) Or (C = 10);
  OutRaw(#10);
  OutFlush;
  ReadHidden := True;
End;
{$ELSE}
Var T, T2 : Termios; Ok : Boolean;
Begin
  OutFlush;
  Ok := TCGetAttr(0, T) = 0;
  If Ok Then
  Begin
    T2 := T;
    T2.c_lflag := T2.c_lflag And Not (ECHO);
    TCSetAttr(0, TCSANOW, T2);
  End;
  ReadHidden := ReadStd(S);
  If Ok Then TCSetAttr(0, TCSANOW, T);
  OutRaw(#10);
  OutFlush;
End;
{$ENDIF}

{ ligne de reponse a une question (nom, mot de passe, confirmation) :
  du script (-s:), sinon de l'entree standard ; Faux a la fin }
Function AskLine(Const Prompt : String; Hidden : Boolean; Var S : String) : Boolean;
Var Ok : Boolean;
Begin
  Say(Prompt);
  OutFlush;
  Ok := False;
  S := '';
  If ScrH >= 0 Then
  Begin
    Ok := ReadScr(S);
    If Not Ok Then
    Begin
      PClose(ScrH);
      ScrH := -1;
    End;
  End;
  If Not Ok Then
  Begin
    If InTty Then
    Begin
      { console : le noyau fait l'echo (ReadHidden : aucun echo) }
      If Hidden Then Ok := ReadHidden(S) Else Ok := ReadStd(S);
      If Not Ok Then SayLn('');
      AskLine := Ok;
      Exit;
    End;
    Ok := ReadStd(S);
  End;
  { entree non interactive : recopie de la reponse (sauf le mot de passe) }
  If Ok And Not Hidden Then OutRaw(S);
  OutRaw(#10);
  OutFlush;
  AskLine := Ok;
End;

{ question oui / non pour mget, mput, mdelete : rend 1 oui, 0 non,
  2 tous (les confirmations cessent), 3 abandon }
Function Confirm(Const What, Name : String) : LongInt;
Var S : String;
Begin
  Confirm := 1;
  If Not Prompting Then Exit;
  If Not FromConsole Then Exit;
  If Not AskLine(What + ' ' + Name + ' ? ', False, S) Then
  Begin
    Confirm := 3;
    Exit;
  End;
  S := LoStr(Trim(S));
  If (S = '') Or (S[1] = 'o') Or (S[1] = 'y') Then Confirm := 1
  Else If (S[1] = 't') Or (S[1] = 'a') Then
  Begin
    Prompting := False;
    Confirm := 2;
  End
  Else If S[1] = 'q' Then Confirm := 3
  Else Confirm := 0;
End;

{ ==================================================================== }
{ Connexion de commande                                                 }
{ ==================================================================== }

Procedure CtlDrop(Const Why : String);
Begin
  If Ctl >= 0 Then PSockClose(Ctl);
  Ctl := -1;
  If Connected And (Why <> '') Then SayLn(Why);
  Connected := False;
  LoggedIn := False;
  Utf8 := False;
  CtlPos := 0; CtlLen := 0;
End;

{ ligne suivante de la connexion de commande (sequences Telnet IAC
  retirees) ; Faux si la connexion est coupee }
Function CtlLine(Var S : String) : Boolean;
Var C : Byte; Iac : LongInt; T0 : LongInt;
Begin
  CtlLine := False;
  S := ''; Iac := 0;
  T0 := PTicks;
  Repeat
    If CtlPos >= CtlLen Then
    Begin
      If Ctl < 0 Then Exit;
      If Not PWaitRd(Ctl, 1000) Then
      Begin
        If PTicks - T0 > CtlTimeout Then
        Begin
          CtlDrop('ftp : d'#130'lai d'#130'pass'#130' (le serveur ne r'#130'pond pas).');
          Exit;
        End;
        Continue;
      End;
      CtlLen := PRecv(Ctl, @CtlBuf, SizeOf(CtlBuf));
      CtlPos := 0;
      If CtlLen <= 0 Then
      Begin
        CtlLen := 0;
        Exit;
      End;
      T0 := PTicks;
    End;
    C := CtlBuf[CtlPos];
    Inc(CtlPos);
    If Iac = 1 Then
    Begin
      If (C >= 251) And (C <= 254) Then Iac := 2
      Else If C = 255 Then
      Begin
        Iac := 0;
        If Length(S) < 255 Then S := S + #255;
      End
      Else Iac := 0;
    End
    Else If Iac = 2 Then Iac := 0
    Else If C = 255 Then Iac := 1
    Else If C = 10 Then
    Begin
      CtlLine := True;
      Exit;
    End
    Else If (C <> 13) And (C <> 0) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
End;

Function LineCode(Const S : String) : LongInt;
Begin
  If (Length(S) >= 3) And (S[1] >= '1') And (S[1] <= '5') And (S[2] >= '0') And (S[2] <= '9') And
     (S[3] >= '0') And (S[3] <= '9') Then
    LineCode := (Ord(S[1]) - 48) * 100 + (Ord(S[2]) - 48) * 10 + Ord(S[3]) - 48
  Else LineCode := 0;
End;

{ reponse du serveur (une ou plusieurs lignes) ; rend son code (421 si
  la connexion est coupee) ; Show : affichage selon verbose }
Function GetReplyEx(Show : Boolean) : LongInt;
Var S : String; Code, C2 : LongInt; Multi : Boolean;
Begin
  RepN := 0;
  If Not CtlLine(S) Then
  Begin
    CtlDrop('421 Service non disponible : connexion ferm'#130'e par le serveur.');
    RepCode := 421;
    GetReplyEx := 421;
    SetExit(3);
    Exit;
  End;
  Code := LineCode(S);
  Multi := (Code > 0) And (Length(S) >= 4) And (S[4] = '-');
  RepLn[0] := S; RepN := 1;
  If (Show And (Verbose Or (Code >= 400) Or (Code = 0))) Or (ErrShow And ((Code >= 400) Or (Code = 0))) Then NetLn(S);
  While Multi Do
  Begin
    If Not CtlLine(S) Then
    Begin
      CtlDrop('421 Service non disponible : connexion ferm'#130'e par le serveur.');
      RepCode := 421;
      GetReplyEx := 421;
      SetExit(3);
      Exit;
    End;
    If RepN < MaxRep Then
    Begin
      RepLn[RepN] := S;
      Inc(RepN);
    End;
    If (Show And (Verbose Or (Code >= 400))) Or (ErrShow And (Code >= 400)) Then NetLn(S);
    C2 := LineCode(S);
    If (C2 = Code) And ((Length(S) = 3) Or (S[4] = ' ')) Then Multi := False;
  End;
  If Code = 0 Then Code := 500;
  RepCode := Code;
  If Code = 421 Then CtlDrop('');
  GetReplyEx := Code;
End;

Function GetReply : LongInt;
Begin
  GetReply := GetReplyEx(True);
End;

{ texte de la derniere ligne de la reponse, sans son code }
Function RepText : String;
Var S : String;
Begin
  If RepN = 0 Then
  Begin
    RepText := '';
    Exit;
  End;
  S := RepLn[RepN - 1];
  If Length(S) >= 4 Then Delete(S, 1, 4) Else S := '';
  RepText := S;
End;

Function SendCmd(Const S : String) : Boolean;
Var L : String;
Begin
  SendCmd := False;
  If Not Connected Then
  Begin
    SayLn('Non connect'#130'.');
    Exit;
  End;
  If Debug Then
  Begin
    If UpStr(Copy(S, 1, 5)) = 'PASS ' Then SayLn('---> PASS XXXX')
    Else If UpStr(Copy(S, 1, 5)) = 'ACCT ' Then SayLn('---> ACCT XXXX')
    Else
    Begin
      Say('---> ');
      NetLn(ToNet(S));
    End;
  End;
  L := ToNet(S) + #13#10;
  If Not PSendAll(Ctl, @L[1], Length(L)) Then
  Begin
    CtlDrop('421 Service non disponible : connexion perdue.');
    SetExit(3);
    Exit;
  End;
  SendCmd := True;
End;

{ commande et reponse ; rend le code (0 : pas envoyee) }
Function CmdEx(Const S : String; Show : Boolean) : LongInt;
Begin
  If Not SendCmd(S) Then
  Begin
    CmdEx := 0;
    Exit;
  End;
  CmdEx := GetReplyEx(Show);
End;

Function Cmd(Const S : String) : LongInt;
Begin
  Cmd := CmdEx(S, True);
End;

{ commande dont l'echec compte dans le code de sortie }
Function CmdOk(Const S : String) : Boolean;
Var C : LongInt;
Begin
  C := Cmd(S);
  If (C = 0) Or (C >= 400) Then SetExit(1);
  CmdOk := (C >= 200) And (C < 400);
End;

Function NeedConn : Boolean;
Begin
  NeedConn := Connected;
  If Not Connected Then
  Begin
    SayLn('Non connect'#130'.');
    SetExit(1);
  End;
End;

{ ==================================================================== }
{ NETRC                                                                 }
{ ==================================================================== }

Var
  NrH : LongInt;
  NrBuf : Array[0..1023] Of Byte;
  NrPos, NrLen : LongInt;
  NrLastC : Byte;               { caractere qui a termine le dernier mot }

Function NrByte(Var C : Byte) : Boolean;
Begin
  NrByte := False;
  If NrPos >= NrLen Then
  Begin
    NrLen := PRead(NrH, @NrBuf, SizeOf(NrBuf));
    NrPos := 0;
    If NrLen <= 0 Then
    Begin
      NrLen := 0;
      Exit;
    End;
  End;
  C := NrBuf[NrPos];
  Inc(NrPos);
  NrByte := True;
End;

{ mot suivant du fichier NETRC ("..." permis) ; '' a la fin }
Function NrTok : String;
Var C : Byte; S : String; Q : Boolean;
Begin
  S := '';
  NrLastC := 0;
  Repeat
    If Not NrByte(C) Then
    Begin
      NrTok := '';
      Exit;
    End;
  Until Not (C In [9, 10, 13, 32, 44]);
  Q := C = Ord('"');
  If Not Q Then S := Chr(C);
  Repeat
    If Not NrByte(C) Then Break;
    If Q Then
    Begin
      If C = Ord('"') Then Break;
      If C = Ord('\') Then If Not NrByte(C) Then Break;
    End
    Else If C In [9, 10, 13, 32, 44] Then
    Begin
      NrLastC := C;
      Break;
    End;
    If Length(S) < 255 Then S := S + Chr(C);
  Until False;
  NrTok := S;
End;

{ ligne suivante (corps d'une macro) }
Function NrLine(Var S : String) : Boolean;
Var C : Byte; Got : Boolean;
Begin
  S := ''; Got := False;
  NrLine := False;
  While NrByte(C) Do
  Begin
    Got := True;
    If C = 10 Then
    Begin
      NrLine := True;
      Exit;
    End;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  End;
  NrLine := Got;
End;

Function NetrcPath : String;
Var S, D : String;
Begin
  S := PEnv('NETRC');
  If S <> '' Then
  Begin
    NetrcPath := S;
    Exit;
  End;
  {$IFDEF OS2PC}
  D := PEnv('ETC');
  If (D <> '') And PExists(D + '\NETRC') Then
  Begin
    NetrcPath := D + '\NETRC';
    Exit;
  End;
  D := PEnv('HOME');
  If (D <> '') And PExists(D + '\NETRC') Then
  Begin
    NetrcPath := D + '\NETRC';
    Exit;
  End;
  If PExists('C:\NETRC') Then NetrcPath := 'C:\NETRC' Else NetrcPath := '';
  {$ELSE}
  D := PEnv('HOME');
  If (D <> '') And PExists(D + '/.netrc') Then NetrcPath := D + '/.netrc' Else NetrcPath := '';
  {$ENDIF}
End;

Procedure MacAdd(Const Name : String; Var Idx : LongInt);
Var K : LongInt;
Begin
  Idx := -1;
  For K := 0 To MacN - 1 Do
    If MacName[K] = Name Then Idx := K;
  If Idx < 0 Then
  Begin
    If MacN >= MaxMac Then Exit;
    Idx := MacN;
    Inc(MacN);
  End;
  MacName[Idx] := Copy(Name, 1, 32);
  MacCnt[Idx] := 0;
End;

{ renseignements de NETRC pour Host (machine, sinon default) ; les
  macros de l'entree sont enregistrees }
Procedure NetrcLoad(Const Host : String);
Var P, T, V : String; Mine, Done, IsDef : Boolean; Idx : LongInt; L : String;
Begin
  NrFound := False;
  NrLogin := ''; NrPass := ''; NrAcct := '';
  P := NetrcPath;
  If P = '' Then Exit;
  If Not POpenRead(P, NrH) Then Exit;
  NrPos := 0; NrLen := 0;
  Mine := False; Done := False;
  Repeat
    T := NrTok;
    If T = '' Then Break;
    T := LoStr(T);
    IsDef := T = 'default';
    If (T = 'machine') Or IsDef Then
    Begin
      If NrFound Then Done := True
      Else
      Begin
        If IsDef Then Mine := True
        Else
        Begin
          V := NrTok;
          Mine := LoStr(V) = LoStr(Host);
        End;
        If Mine Then NrFound := True;
      End;
    End
    Else If (T = 'login') Or (T = 'password') Or (T = 'passwd') Or (T = 'account') Then
    Begin
      V := NrTok;
      If Mine Then
      Begin
        If T = 'login' Then NrLogin := V
        Else If T = 'account' Then NrAcct := V
        Else NrPass := V;
      End;
    End
    Else If T = 'macdef' Then
    Begin
      V := NrTok;
      { reste de la ligne, puis le corps jusqu'a une ligne vide }
      If NrLastC <> 10 Then Dummy := Ord(NrLine(L));
      Idx := -1;
      If Mine Then MacAdd(V, Idx);
      While NrLine(L) Do
      Begin
        If Trim(L) = '' Then Break;
        If (Idx >= 0) And (MacCnt[Idx] < MaxMacLn) Then
        Begin
          MacLn[Idx, MacCnt[Idx]] := L;
          Inc(MacCnt[Idx]);
        End;
      End;
    End;
  Until Done;
  PClose(NrH);
End;

{ ==================================================================== }
{ Analyse des lignes de commande                                        }
{ ==================================================================== }

Procedure SplitArgs(Const Line : String);
Var K, L : LongInt; S : String; Q : Char; InW : Boolean;
Begin
  ArgC := 0;
  ArgRest := '';
  K := 1; L := Length(Line);
  While (K <= L) And (ArgC < MaxArgs) Do
  Begin
    While (K <= L) And ((Line[K] = ' ') Or (Line[K] = #9)) Do Inc(K);
    If K > L Then Break;
    If ArgC = 1 Then ArgRest := Copy(Line, K, 255);
    S := ''; InW := True;
    Q := #0;
    While (K <= L) And InW Do
    Begin
      If Q <> #0 Then
      Begin
        If Line[K] = Q Then Q := #0 Else S := S + Line[K];
      End
      Else If (Line[K] = '"') Or (Line[K] = '''') Then Q := Line[K]
      Else If (Line[K] = ' ') Or (Line[K] = #9) Then InW := False
      Else S := S + Line[K];
      If InW Then Inc(K);
    End;
    ArgV[ArgC] := S;
    Inc(ArgC);
  End;
  { "!" et "$" colles a la suite : commandes a part }
  If (ArgC > 0) And (Length(ArgV[0]) > 1) And ((ArgV[0][1] = '!') Or (ArgV[0][1] = '$')) Then
  Begin
    S := Trim(Line);
    ArgRest := Trim(Copy(S, 2, 255));
    If ArgC < MaxArgs Then
    Begin
      For K := ArgC DownTo 1 Do ArgV[K] := ArgV[K - 1];
      Inc(ArgC);
    End;
    ArgV[1] := Copy(ArgV[1], 2, 255);
    ArgV[0] := ArgV[0][1];
  End;
End;

{ argument K, sinon question (comme "get" seul sous Windows) }
Function ArgOrAsk(K : LongInt; Const Prompt : String; Var S : String) : Boolean;
Begin
  If K < ArgC Then
  Begin
    S := ArgV[K];
    ArgOrAsk := True;
    Exit;
  End;
  S := '';
  ArgOrAsk := AskLine(Prompt, False, S) And (Trim(S) <> '');
  S := Trim(S);
End;

{ ==================================================================== }
{ Jokers                                                                }
{ ==================================================================== }

Function HasWild(Const S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0) Or (Pos('[', S) > 0);
End;

{ comparaison avec *, ? et [abc] ; NoCase : sans tenir compte de la casse }
Function WildMatch(Const Pat, S : String; NoCase : Boolean) : Boolean;
Var P, K, StarP, StarK, E : LongInt; C, D : Char; Ok, Neg : Boolean;
Begin
  P := 1; K := 1; StarP := 0; StarK := 0;
  While K <= Length(S) Do
  Begin
    If (P <= Length(Pat)) And (Pat[P] = '*') Then
    Begin
      StarP := P; StarK := K;
      Inc(P);
      Continue;
    End;
    Ok := False;
    If P <= Length(Pat) Then
    Begin
      C := S[K];
      If NoCase Then C := UpCase(C);
      If Pat[P] = '?' Then
      Begin
        Ok := True;
        Inc(P);
      End
      Else If (Pat[P] = '[') And (Pos(']', Copy(Pat, P + 1, 255)) > 0) Then
      Begin
        E := P + Pos(']', Copy(Pat, P + 1, 255));
        Neg := (P + 1 < E) And ((Pat[P + 1] = '!') Or (Pat[P + 1] = '^'));
        P := P + 1;
        If Neg Then Inc(P);
        While P < E Do
        Begin
          D := Pat[P];
          If NoCase Then D := UpCase(D);
          If (P + 2 < E) And (Pat[P + 1] = '-') Then
          Begin
            If NoCase Then
            Begin
              If (C >= D) And (C <= UpCase(Pat[P + 2])) Then Ok := True;
            End
            Else If (C >= D) And (C <= Pat[P + 2]) Then Ok := True;
            P := P + 3;
          End
          Else
          Begin
            If C = D Then Ok := True;
            Inc(P);
          End;
        End;
        If Neg Then Ok := Not Ok;
        P := E + 1;
      End
      Else
      Begin
        D := Pat[P];
        If NoCase Then D := UpCase(D);
        Ok := C = D;
        Inc(P);
      End;
    End;
    If Ok Then Inc(K)
    Else If StarP > 0 Then
    Begin
      P := StarP + 1;
      Inc(StarK);
      K := StarK;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (P <= Length(Pat)) And (Pat[P] = '*') Do Inc(P);
  WildMatch := P > Length(Pat);
End;

{ dernier separateur d'un chemin (\ ou / localement, / a distance) }
Function LastSep(Const S : String; Local : Boolean) : LongInt;
Var K : LongInt;
Begin
  LastSep := 0;
  For K := Length(S) DownTo 1 Do
    If (S[K] = '/') Or (Local And ((S[K] = '\') Or ((S[K] = ':') And (K = 2)))) Then
    Begin
      LastSep := K;
      Exit;
    End;
End;

Function BaseName(Const S : String; Local : Boolean) : String;
Begin
  BaseName := Copy(S, LastSep(S, Local) + 1, 255);
End;

Procedure LstAdd(Const S : String);
Begin
  If LstN < MaxList Then
  Begin
    LstName[LstN] := S;
    Inc(LstN);
  End;
End;

{ fichiers locaux qui correspondent a Pat (ajoutes a la liste) }
Procedure LocalGlob(Const Pat : String);
Var F : TFind; Dir, Nm, Pre : String; IsD : Boolean; K, N0 : LongInt;
Begin
  If (Not Globbing) Or Not HasWild(Pat) Then
  Begin
    LstAdd(Pat);
    Exit;
  End;
  K := LastSep(Pat, True);
  Pre := Copy(Pat, 1, K);
  Dir := Pre;
  If (Dir <> '') And (Length(Dir) > 1) And ((Dir[Length(Dir)] = '\') Or (Dir[Length(Dir)] = '/')) And
     Not ((Length(Dir) = 3) And (Dir[2] = ':')) Then Delete(Dir, Length(Dir), 1);
  If Dir = '' Then Dir := '.';
  N0 := LstN;
  If PFindOpen(F, Dir) Then
  Begin
    While PFindNext(F, Nm, IsD) Do
      If (Not IsD) And WildMatch(Copy(Pat, K + 1, 255), Nm, {$IFDEF OS2PC}True{$ELSE}False{$ENDIF}) Then
        LstAdd(Pre + Nm);
    PFindClose(F);
  End;
  If LstN = N0 Then SayLn(Pat + ' : aucun fichier ne correspond.');
End;

{ ==================================================================== }
{ Connexion de donnees                                                  }
{ ==================================================================== }

Var
  DataL : LongInt;              { socket d'ecoute (mode actif) }
  DataQuiet : Boolean;          { liste pour les jokers : reponses cachees }

{ commande de la connexion de donnees (reponses cachees pour les listes
  des jokers, sauf en debogage) }
Function DCmd(Const S : String) : LongInt;
Begin
  If DataQuiet And Not Debug Then
  Begin
    ErrShow := True;
    DCmd := CmdEx(S, False);
    ErrShow := False;
  End
  Else DCmd := Cmd(S);
End;

Procedure DataCleanup;
Begin
  If DataL >= 0 Then PSockClose(DataL);
  DataL := -1;
End;

{ prepare la connexion de donnees : passif (EPSV, PASV) -> socket
  connectee ; actif (PORT) -> socket d'ecoute dans DataL ; -1 : echec
  (Rc : code de la reponse) }
Function DataPrepare(Var Rc : LongInt) : LongInt;
Var C, K, P1, P2, Port, Ip, S, LIp : LongInt; T, N : String; Nums : Array[0..5] Of LongInt;
    Ok : Boolean;
Begin
  DataPrepare := -1;
  Rc := 0;
  DataL := -1;
  If Passive Then
  Begin
    Port := -1;
    If Epsv And ((Not FeatKnown) Or FeatEpsv) Then
    Begin
      C := DCmd('EPSV');
      Rc := C;
      If Not Connected Then Exit;
      If C = 229 Then
      Begin
        { (|||port|) }
        T := RepText;
        K := Pos('|||', T);
        If K > 0 Then
        Begin
          N := '';
          K := K + 3;
          While (K <= Length(T)) And (T[K] >= '0') And (T[K] <= '9') Do
          Begin
            N := N + T[K];
            Inc(K);
          End;
          If Not StrToL(N, Port) Then Port := -1;
        End;
      End
      Else If (C = 500) Or (C = 502) Then
      Begin
        { commande inconnue du serveur : PASV desormais }
        Epsv := False;
        If Debug Then SayLn('EPSV refus'#130' : essai de PASV.');
      End;
    End;
    If Port < 0 Then
    Begin
      C := DCmd('PASV');
      Rc := C;
      If Not Connected Then Exit;
      If C <> 227 Then
      Begin
        If ((C = 500) Or (C = 502)) And PassAuto Then
        Begin
          SayLn('Mode passif refus'#130' : essai en mode actif.');
          Passive := False;
          DataPrepare := DataPrepare(Rc);
          Passive := True;
          Exit;
        End;
        If (C = 500) Or (C = 502) Then SayLn('Mode passif refus'#130'.');
        Exit;
      End;
      { 227 Entering Passive Mode (h1,h2,h3,h4,p1,p2) }
      T := RepText;
      K := 1;
      While (K <= Length(T)) And Not ((T[K] >= '0') And (T[K] <= '9')) Do Inc(K);
      Ok := True;
      For P1 := 0 To 5 Do
      Begin
        N := '';
        While (K <= Length(T)) And (T[K] >= '0') And (T[K] <= '9') Do
        Begin
          N := N + T[K];
          Inc(K);
        End;
        If Not StrToL(N, Nums[P1]) Then Ok := False;
        If (K <= Length(T)) And (T[K] = ',') Then Inc(K);
      End;
      If Not Ok Then
      Begin
        SayLn('R'#130'ponse de PASV illisible.');
        Exit;
      End;
      Port := Nums[4] * 256 + Nums[5];
      Ip := (Nums[0] Shl 24) Or (Nums[1] Shl 16) Or (Nums[2] Shl 8) Or Nums[3];
      If Trace And (Ip <> HostIp) Then
        SayLn('PASV donne ' + IpStr(Ip) + ' : connexion a ' + IpStr(HostIp) + ' (adresse du serveur).');
    End;
    If Trace Then SayLn('Connexion de donn'#130'es : ' + IpStr(HostIp) + ':' + IStr(Port));
    S := PConnect(HostIp, Port);
    If S < 0 Then
    Begin
      SayLn('ftp : connexion de donn'#130'es impossible (' + IpStr(HostIp) + ':' + IStr(Port) + ').');
      Exit;
    End;
    DataPrepare := S;
    Exit;
  End;
  { mode actif }
  Port := 0;
  S := PListen(Port);
  If S < 0 Then
  Begin
    SayLn('ftp : impossible d''ouvrir un port pour la connexion de donn'#130'es.');
    Exit;
  End;
  LIp := PSockIp(Ctl, True);
  If ((HostIp Shr 24) And 255) = 127 Then LIp := $7F000001;
  If LIp = 0 Then LIp := $7F000001;
  P1 := (Port Shr 8) And 255; P2 := Port And 255;
  If Trace Then SayLn('Ecoute de la connexion de donn'#130'es : ' + IpStr(LIp) + ':' + IStr(Port));
  T := IStr((LIp Shr 24) And 255) + ',' + IStr((LIp Shr 16) And 255) + ',' + IStr((LIp Shr 8) And 255) + ',' +
       IStr(LIp And 255) + ',' + IStr(P1) + ',' + IStr(P2);
  C := DCmd('PORT ' + T);
  Rc := C;
  If (C < 200) Or (C >= 300) Then
  Begin
    If Connected And ((C = 500) Or (C = 502)) Then
    Begin
      C := DCmd('EPRT |1|' + IpStr(LIp) + '|' + IStr(Port) + '|');
      Rc := C;
    End;
    If (C < 200) Or (C >= 300) Then
    Begin
      PSockClose(S);
      Exit;
    End;
  End;
  DataL := S;
  DataPrepare := S;
End;

{ ouvre la connexion de donnees et envoie Cmd (REST d'abord si Rest > 0) ;
  rend la socket de donnees ou -1 }
Function DataOpen(Const C : String; Rest : LongInt) : LongInt;
Var S, Rc, A : LongInt;
Begin
  DataOpen := -1;
  S := DataPrepare(Rc);
  If S < 0 Then
  Begin
    SetExit(1);
    Exit;
  End;
  If Rest > 0 Then
  Begin
    Rc := DCmd('REST ' + IStr(Rest));
    If Rc <> 350 Then
    Begin
      SayLn('ftp : le serveur refuse la reprise (REST).');
      If DataL >= 0 Then DataCleanup Else PSockClose(S);
      SetExit(1);
      Exit;
    End;
  End;
  Rc := DCmd(C);
  If (Rc < 100) Or (Rc >= 200) Then
  Begin
    If DataL >= 0 Then DataCleanup Else PSockClose(S);
    If (Rc < 200) Or (Rc >= 300) Then SetExit(1);
    Exit;
  End;
  If DataL >= 0 Then
  Begin
    A := PAccept(DataL, AcceptTimeout);
    DataCleanup;
    If A < 0 Then
    Begin
      SayLn('ftp : le serveur n''a pas ouvert la connexion de donn'#130'es.');
      SetExit(1);
      Dummy := GetReply;
      Exit;
    End;
    S := A;
  End;
  DataOpen := S;
End;

{ --- conversion ascii --- }

{ reseau -> local : CR LF deviennent LF (Linux) ; un LF seul devient
  CR LF (OS/2) }
Function AsciiIn(P : PBytes; N : LongInt) : LongInt;
Var K, O : LongInt; C : Byte;
Begin
  O := 0;
  For K := 0 To N - 1 Do
  Begin
    C := P^[K];
    {$IFDEF OS2PC}
    If (C = 10) And (PrevCh <> 13) Then
    Begin
      CvBuf[O] := 13;
      Inc(O);
    End;
    CvBuf[O] := C;
    Inc(O);
    PrevCh := C;
    {$ELSE}
    If PendCR Then
    Begin
      PendCR := False;
      If C <> 10 Then
      Begin
        CvBuf[O] := 13;
        Inc(O);
      End;
    End;
    If C = 13 Then PendCR := True
    Else
    Begin
      CvBuf[O] := C;
      Inc(O);
    End;
    {$ENDIF}
  End;
  AsciiIn := O;
End;

{ local -> reseau : un LF seul devient CR LF }
Function AsciiOut(P : PBytes; N : LongInt) : LongInt;
Var K, O : LongInt; C : Byte;
Begin
  O := 0;
  For K := 0 To N - 1 Do
  Begin
    C := P^[K];
    If (C = 10) And (PrevCh <> 13) Then
    Begin
      CvBuf[O] := 13;
      Inc(O);
    End;
    CvBuf[O] := C;
    Inc(O);
    PrevCh := C;
  End;
  AsciiOut := O;
End;

{ --- statistiques --- }

Procedure Stats(Bytes, Ms : LongInt; Recv : Boolean);
Var D : Double; C : LongInt; S : String;
Begin
  If Not Verbose Then Exit;
  If Ms <= 0 Then Ms := 1;
  D := (Bytes / 1024.0) / (Ms / 1000.0);
  If D > 20000000.0 Then D := 20000000.0;
  C := Trunc(D * 100.0 + 0.5);
  S := 'ftp : ' + NumStr(Bytes) + ' octets ';
  If Recv Then S := S + 're'#135'us' Else S := S + 'envoy'#130's';
  S := S + ' en ' + IStr(Ms Div 1000) + ',' + Pad2((Ms Mod 1000) Div 10) + ' secondes (' +
       IStr(C Div 100) + ',' + Pad2(C Mod 100) + ' Ko/s).';
  SayLn(S);
End;

Var
  HashOut : Boolean;            { au moins un # affiche (fin de ligne) }

Procedure HashTick(Var Acc : LongInt; N : LongInt);
Begin
  If Not Hashing Then Exit;
  Acc := Acc + N;
  While Acc >= HashSize Do
  Begin
    OutRaw('#');
    HashOut := True;
    Acc := Acc - HashSize;
  End;
  OutFlush;
End;

Procedure HashEnd;
Begin
  If HashOut Then SayLn('');
  HashOut := False;
End;

{ ==================================================================== }
{ Transferts                                                            }
{ ==================================================================== }

Function TypeName(C : Char) : String;
Begin
  If C = 'A' Then TypeName := 'ascii'
  Else If C = 'L' Then TypeName := 'tenex'
  Else TypeName := 'binary';
End;

Function SetType(C : Char) : Boolean;
Var R : LongInt;
Begin
  SetType := False;
  If Not NeedConn Then Exit;
  If C = 'L' Then R := Cmd('TYPE L 8') Else R := Cmd('TYPE ' + C);
  If (R >= 200) And (R < 300) Then
  Begin
    TypeCh := C;
    SetType := True;
  End
  Else SetExit(1);
End;

{ reception dans un fichier local (ou la sortie si Local = '-') ; Mode :
  0 remplace, 1 ajoute, 2 reprise a Rest ; rend Vrai si reussi }
Function RecvFile(Const Verb, Remote, Local : String; Mode, Rest : LongInt) : Boolean;
Var S, H, N, W, Tot, T0, Acc, Idle0 : LongInt; ToOut, Ok, Asc : Boolean; R : LongInt;
Begin
  RecvFile := False;
  If Not NeedConn Then Exit;
  ToOut := Local = '-';
  H := 1;
  If Verbose And Not ToOut Then SayLn('local : ' + Local + '   distant : ' + Remote);
  S := DataOpen(Verb + ' ' + Remote, Rest);
  If S < 0 Then Exit;
  { le fichier local n'est cree qu'une fois le transfert accepte }
  If Not ToOut Then
  Begin
    Ok := POpenWrite(Local, Mode, H);
    If Ok And (Mode = 2) And Not PSeek(H, Rest) Then
    Begin
      PClose(H);
      Ok := False;
    End;
    If Not Ok Then
    Begin
      SayLn('ftp : ' + Local + ' : impossible d'''#130'crire le fichier local.');
      PSockClose(S);
      Dummy := GetReply;
      SetExit(1);
      Exit;
    End;
  End;
  OutFlush;
  Asc := (TypeCh = 'A') And CrStrip;
  PrevCh := 0; PendCR := False;
  Tot := 0; Acc := 0; Ok := True;
  T0 := PTicks; Idle0 := T0;
  Repeat
    If Not PWaitRd(S, 1000) Then
    Begin
      If PTicks - Idle0 > DataTimeout Then
      Begin
        SayLn('ftp : d'#130'lai d'#130'pass'#130' sur la connexion de donn'#130'es.');
        Ok := False;
        Break;
      End;
      Continue;
    End;
    N := PRecv(S, @XBuf, XferSize);
    If N < 0 Then
    Begin
      Ok := False;
      SayLn('ftp : connexion de donn'#130'es coup'#130'e.');
      Break;
    End;
    If N = 0 Then Break;
    Idle0 := PTicks;
    Tot := Tot + N;
    If Asc Then
    Begin
      W := AsciiIn(@XBuf, N);
      If (W > 0) And Not PWrite(H, @CvBuf, W) Then Ok := False;
    End
    Else If Not PWrite(H, @XBuf, N) Then Ok := False;
    If Not Ok Then
    Begin
      SayLn('ftp : ' + Local + ' : erreur d'''#130'criture (disque plein ?).');
      Break;
    End;
    HashTick(Acc, N);
  Until False;
  If Asc And PendCR Then
  Begin
    CvBuf[0] := 13;
    Dummy := Ord(PWrite(H, @CvBuf, 1));
  End;
  T0 := PTicks - T0;
  PSockClose(S);
  If Not ToOut Then PClose(H);
  HashEnd;
  R := GetReply;
  If Bell Then OutRaw(#7);
  If Ok And (R >= 200) And (R < 300) Then
  Begin
    Stats(Tot, T0, True);
    RecvFile := True;
  End
  Else SetExit(1);
End;

{ envoi d'un fichier local ; Verb : STOR, APPE, STOU }
Function SendFile(Const Verb, Local, Remote : String; Rest : LongInt) : Boolean;
Var S, H, N, W, Tot, T0, Acc : LongInt; Ok, Asc : Boolean; R : LongInt; C : String;
Begin
  SendFile := False;
  If Not NeedConn Then Exit;
  If Not POpenRead(Local, H) Then
  Begin
    SayLn('ftp : ' + Local + ' : fichier introuvable.');
    SetExit(1);
    Exit;
  End;
  If (Rest > 0) And Not PSeek(H, Rest) Then
  Begin
    PClose(H);
    SayLn('ftp : ' + Local + ' : reprise impossible.');
    SetExit(1);
    Exit;
  End;
  C := Verb;
  If Remote <> '' Then C := C + ' ' + Remote;
  If Verbose Then
  Begin
    If Remote <> '' Then SayLn('local : ' + Local + '   distant : ' + Remote)
    Else SayLn('local : ' + Local + '   distant : (nom unique choisi par le serveur)');
  End;
  S := DataOpen(C, Rest);
  If S < 0 Then
  Begin
    PClose(H);
    Exit;
  End;
  OutFlush;
  Asc := TypeCh = 'A';
  PrevCh := 0;
  Tot := 0; Acc := 0; Ok := True;
  T0 := PTicks;
  Repeat
    N := PRead(H, @XBuf, XferSize);
    If N < 0 Then
    Begin
      SayLn('ftp : ' + Local + ' : erreur de lecture.');
      Ok := False;
      Break;
    End;
    If N = 0 Then Break;
    If Asc Then
    Begin
      W := AsciiOut(@XBuf, N);
      If Not PSendAll(S, @CvBuf, W) Then Ok := False;
      Tot := Tot + W;
    End
    Else
    Begin
      If Not PSendAll(S, @XBuf, N) Then Ok := False;
      Tot := Tot + N;
    End;
    If Not Ok Then
    Begin
      SayLn('ftp : connexion de donn'#130'es coup'#130'e.');
      Break;
    End;
    HashTick(Acc, N);
  Until False;
  PClose(H);
  PSockClose(S);
  T0 := PTicks - T0;
  HashEnd;
  R := GetReply;
  If Bell Then OutRaw(#7);
  If Ok And (R >= 200) And (R < 300) Then
  Begin
    Stats(Tot, T0, False);
    SendFile := True;
  End
  Else SetExit(1);
End;

{ liste (LIST ou NLST) vers l'ecran, un fichier local ou la liste de
  noms (Collect) }
Function ListTo(Const Verb, Arg, Local : String; Collect, AppendF : Boolean) : Boolean;
Var S, H, N, K, T0, Idle0 : LongInt; ToFile, Ok : Boolean; L : String; R, W : LongInt;
Begin
  ListTo := False;
  If Not NeedConn Then Exit;
  ToFile := (Local <> '') And (Local <> '-') And Not Collect;
  H := -1;
  L := Verb;
  If Arg <> '' Then L := L + ' ' + Arg;
  { la liste passe toujours en ascii (le type n'y change rien, RFC 959) }
  DataQuiet := Collect;
  S := DataOpen(L, 0);
  DataQuiet := False;
  If S < 0 Then Exit;
  If ToFile Then
    If Not POpenWrite(Local, Ord(AppendF), H) Then
    Begin
      SayLn('ftp : ' + Local + ' : impossible de cr'#130'er le fichier local.');
      PSockClose(S);
      Dummy := GetReply;
      SetExit(1);
      Exit;
    End;
  OutFlush;
  L := ''; Ok := True;
  PrevCh := 0; PendCR := False;
  T0 := PTicks; Idle0 := T0;
  Repeat
    If Not PWaitRd(S, 1000) Then
    Begin
      If PTicks - Idle0 > DataTimeout Then
      Begin
        SayLn('ftp : d'#130'lai d'#130'pass'#130' sur la connexion de donn'#130'es.');
        Ok := False;
        Break;
      End;
      Continue;
    End;
    N := PRecv(S, @XBuf, XMax);
    If N < 0 Then
    Begin
      Ok := False;
      Break;
    End;
    If N = 0 Then Break;
    Idle0 := PTicks;
    If ToFile Then
    Begin
      W := AsciiIn(@XBuf, N);
      If Not PWrite(H, @CvBuf, W) Then Ok := False;
    End
    Else
      For K := 0 To N - 1 Do
        If XBuf[K] = 10 Then
        Begin
          If Collect Then
          Begin
            L := Trim(FromNet(L));
            If L <> '' Then LstAdd(L);
          End
          Else NetLn(L);
          L := '';
        End
        Else If (XBuf[K] <> 13) And (Length(L) < 255) Then L := L + Chr(XBuf[K]);
  Until False;
  If L <> '' Then
  Begin
    If Collect Then LstAdd(Trim(FromNet(L))) Else If Not ToFile Then NetLn(L);
  End;
  PSockClose(S);
  If H >= 0 Then PClose(H);
  R := GetReplyEx(Not Collect Or Debug);
  If Ok And (R >= 200) And (R < 300) Then ListTo := True
  Else
  Begin
    If Collect And (R >= 400) Then NetLn(RepLn[0]);
    SetExit(1);
  End;
  Dummy := T0;
End;

{ noms distants qui correspondent a Pat (NLST du repertoire, puis
  comparaison ici) }
Procedure RemoteGlob(Const Pat : String);
Var Dir, P, Nm : String; K, N0, I : LongInt; SaveN : LongInt;
Begin
  If (Not Globbing) Or Not HasWild(Pat) Then
  Begin
    LstAdd(Pat);
    Exit;
  End;
  K := LastSep(Pat, False);
  Dir := Copy(Pat, 1, K);
  P := Copy(Pat, K + 1, 255);
  N0 := LstN;
  If Dir = '' Then Dummy := Ord(ListTo('NLST', '', '', True, False))
  Else Dummy := Ord(ListTo('NLST', Copy(Dir, 1, Length(Dir) - Ord(Length(Dir) > 1)), '', True, False));
  { garder ceux qui correspondent (le serveur peut rendre "dir/nom") }
  SaveN := LstN;
  LstN := N0;
  For I := N0 To SaveN - 1 Do
  Begin
    Nm := BaseName(LstName[I], False);
    If (Nm <> '.') And (Nm <> '..') And WildMatch(P, Nm, False) Then
    Begin
      LstName[LstN] := Dir + Nm;
      Inc(LstN);
    End;
  End;
  If LstN = N0 Then SayLn(Pat + ' : aucun fichier distant ne correspond.');
End;

{ ==================================================================== }
{ Ouverture de session                                                  }
{ ==================================================================== }

Procedure AfterLogin;
Var R, K : LongInt; S : String;
Begin
  LoggedIn := True;
  { SYST : binaire d'office pour un serveur Unix (comme ftp de BSD) }
  R := CmdEx('SYST', Debug);
  If (R = 215) And (Pos('UNIX TYPE: L8', UpStr(RepLn[0])) > 0) Then
  Begin
    If Verbose Then
    Begin
      S := RepLn[0];
      Delete(S, 1, 4);
      SayLn('Syst'#138'me distant : ' + S + '. Transferts en mode binaire.');
    End;
    R := CmdEx('TYPE I', Debug);
    If R = 200 Then TypeCh := 'I';
  End;
  { FEAT : UTF8, EPSV }
  FeatKnown := False; FeatEpsv := False;
  If Connected Then
  Begin
    R := CmdEx('FEAT', Debug);
    If R = 211 Then
    Begin
      FeatKnown := True;
      For K := 0 To RepN - 1 Do
      Begin
        S := UpStr(Trim(RepLn[K]));
        If S = 'EPSV' Then FeatEpsv := True;
        If (S = 'UTF8') And Connected Then
        Begin
          R := CmdEx('OPTS UTF8 ON', Debug);
          If (R >= 200) And (R < 300) Then Utf8 := True;
        End;
      End;
    End;
  End;
End;

Procedure RunMacro(Const Name : String); Forward;

{ USER, PASS, ACCT ; rend Vrai si la session est ouverte }
Function DoLogin(User, Pass, Acct : String) : Boolean;
Var R : LongInt; S, Def : String;
Begin
  DoLogin := False;
  If Not NeedConn Then Exit;
  If User = '' Then
  Begin
    Def := PEnv('USER');
    If Def = '' Then Def := PEnv('LOGNAME');
    If Def = '' Then Def := PEnv('USERNAME');
    If Def <> '' Then S := 'Nom (' + HostName + ':' + Def + ') : '
    Else S := 'Nom (' + HostName + ') : ';
    If Not AskLine(S, False, User) Then
    Begin
      SetExit(4);
      Exit;
    End;
    User := Trim(User);
    If User = '' Then User := Def;
    If User = '' Then
    Begin
      SayLn('Ouverture de session abandonn'#130'e.');
      SetExit(4);
      Exit;
    End;
  End;
  R := Cmd('USER ' + User);
  If R = 331 Then
  Begin
    If Pass = '' Then
      If Not AskLine('Mot de passe : ', True, Pass) Then Pass := '';
    R := Cmd('PASS ' + Pass);
  End;
  If R = 332 Then
  Begin
    If Acct = '' Then
      If Not AskLine('Compte : ', True, Acct) Then Acct := '';
    R := Cmd('ACCT ' + Acct);
  End;
  If (R >= 200) And (R < 300) Then
  Begin
    AfterLogin;
    DoLogin := True;
  End
  Else
  Begin
    SayLn('Ouverture de session refus'#130'e.');
    SetExit(4);
  End;
End;

{ connexion au serveur (et session automatique sauf -n) }
Function DoOpen(Const Host : String; Port : LongInt) : Boolean;
Var Ip, S, R : LongInt; U, P, A : String;
Begin
  DoOpen := False;
  If Connected Then
  Begin
    SayLn('D'#130'j'#133' connect'#130' '#133' ' + HostName + ' ; faites d''abord "close".');
    Exit;
  End;
  Dummy := Ord(PNetInit);
  If Not PResolve(Host, Ip) Then
  Begin
    SayLn('ftp : ' + Host + ' : h'#147'te inconnu.');
    SetExit(3);
    Exit;
  End;
  S := PConnect(Ip, Port);
  If S < 0 Then
  Begin
    SayLn('ftp : connexion impossible ' + #133 + ' ' + Host + ' (' + IpStr(Ip) + ', port ' + IStr(Port) +
          ') : connexion refus'#130'e.');
    SetExit(3);
    Exit;
  End;
  Ctl := S; CtlPos := 0; CtlLen := 0;
  Connected := True; LoggedIn := False; Utf8 := False;
  HostName := Host; HostIp := Ip; HostPort := Port;
  TypeCh := 'A'; FeatKnown := False; FeatEpsv := False;
  If Verbose Then SayLn('Connect'#130' '#133' ' + Host + ' (' + IpStr(Ip) + ').');
  R := GetReply;
  While Connected And (R >= 100) And (R < 200) Do R := GetReply;
  If Not Connected Then Exit;
  If R <> 220 Then
  Begin
    CtlDrop('');
    SetExit(3);
    Exit;
  End;
  DoOpen := True;
  If Not AutoLogin Then Exit;
  U := ''; P := ''; A := '';
  If Anonymous Then
  Begin
    U := 'anonymous';
    P := 'anonymous@';
  End
  Else
  Begin
    NetrcLoad(Host);
    If NrFound Then
    Begin
      U := NrLogin; P := NrPass; A := NrAcct;
    End;
  End;
  If DoLogin(U, P, A) Then RunMacro('init');
End;

Procedure DoClose(Quiet : Boolean);
Var R : LongInt;
Begin
  If Not Connected Then
  Begin
    If Not Quiet Then SayLn('Non connect'#130'.');
    Exit;
  End;
  R := CmdEx('QUIT', Verbose);
  Dummy := R;
  CtlDrop('');
  HostName := '';
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Const
  NCmdHelp = 80;
  CmdHelpName : Array[1..NCmdHelp] Of String[10] = (
    '!', '$', '?', 'account', 'active', 'append', 'ascii', 'bell', 'binary', 'bye', 'case',
    'cd', 'cdup', 'chmod', 'close', 'cr', 'debug', 'delete', 'dir', 'disconnect', 'epsv',
    'exit', 'form', 'get', 'glob', 'hash', 'help', 'idle', 'image', 'lcd', 'literal', 'lpwd',
    'ls', 'macdef', 'mdelete', 'mdir', 'mget', 'mkdir', 'mls', 'mode', 'modtime', 'mput',
    'newer', 'nlist', 'open', 'pass', 'passive', 'prompt', 'put', 'pwd', 'quit', 'quote',
    'recv', 'reget', 'remotehelp', 'rename', 'reset', 'restart', 'rhelp', 'rmdir', 'rstatus',
    'runique', 'send', 'site', 'size', 'status', 'struct', 'sunique', 'system', 'tenex',
    'trace', 'type', 'umask', 'user', 'verbose', 'epsv4', 'lls', 'ldir', 'xmkd', 'xrmd');
  CmdHelpText : Array[1..NCmdHelp] Of String[78] = (
    'ex'#130'cute une commande locale (CMD.EXE) ; seul : interpr'#138'te local',
    'ex'#130'cute une macro ($ nom [arguments])',
    'aide sur les commandes (? [commande])',
    'envoie le compte (ACCT) [compte]',
    'mode actif : le serveur ouvre la connexion de donn'#130'es (PORT)',
    'ajoute un fichier local '#133' un fichier distant (APPE) local [distant]',
    'transferts en mode texte (TYPE A, fins de ligne CR LF)',
    'bip '#133' la fin de chaque transfert (bascule)',
    'transferts en mode binaire (TYPE I)',
    'ferme la session et quitte',
    'noms en majuscules en minuscules pour mget (bascule)',
    'change de r'#130'pertoire distant (CWD) r'#130'pertoire',
    'remonte au r'#130'pertoire distant parent (CDUP)',
    'change les droits d''un fichier distant (SITE CHMOD) mode fichier',
    'ferme la session sans quitter',
    'conversion des fins de ligne en mode ascii (bascule)',
    'd'#130'bogage : affiche les commandes envoy'#130'es (bascule)',
    'supprime un fichier distant (DELE) fichier',
    'liste d'#130'taill'#130'e (LIST) [distant] [fichier-local]',
    'ferme la session sans quitter',
    'essaie EPSV avant PASV en mode passif (bascule)',
    'ferme la session et quitte',
    'format de fichier (seul "non-print" est pris en charge)',
    're'#135'oit un fichier (RETR) distant [local]',
    'jokers dans les noms de fichiers (bascule)',
    'affiche # tous les N octets transf'#130'r'#130's (bascule) [N]',
    'aide sur les commandes (help [commande])',
    'd'#130'lai d''inactivit'#130' du serveur (SITE IDLE) [secondes]',
    'transferts en mode binaire (TYPE I)',
    'change de r'#130'pertoire local [r'#130'pertoire]',
    'envoie une commande telle quelle au serveur',
    'affiche le r'#130'pertoire local',
    'liste des noms (NLST) [distant] [fichier-local]',
    'd'#130'finit une macro (lignes jusqu'''#133' une ligne vide) nom',
    'supprime plusieurs fichiers distants (jokers permis)',
    'liste d'#130'taill'#130'e de plusieurs fichiers distants ... fichier-local',
    're'#135'oit plusieurs fichiers (jokers distants permis)',
    'cr'#130'e un r'#130'pertoire distant (MKD) r'#130'pertoire',
    'liste des noms de plusieurs fichiers distants ... fichier-local',
    'mode de transfert (seul "stream" est pris en charge)',
    'date de modification d''un fichier distant (MDTM) fichier',
    'envoie plusieurs fichiers (jokers locaux permis)',
    're'#135'oit un fichier s''il est plus r'#130'cent que la copie locale',
    'liste des noms (NLST) [distant] [fichier-local]',
    'se connecte '#133' un serveur FTP : h'#147'te [port]',
    'envoie le mot de passe (PASS) [mot de passe]',
    'mode passif (EPSV, PASV) : [on|off|auto], sans argument : bascule',
    'confirmation pour mget, mput et mdelete (bascule)',
    'envoie un fichier (STOR) local [distant]',
    'affiche le r'#130'pertoire distant (PWD)',
    'ferme la session et quitte',
    'envoie une commande telle quelle au serveur',
    're'#135'oit un fichier (RETR) distant [local]',
    'reprend la r'#130'ception d''un fichier (REST) distant [local]',
    'aide du serveur (HELP) [commande]',
    'renomme un fichier distant (RNFR, RNTO) ancien nouveau',
    'efface la file des r'#130'ponses du serveur',
    'reprise '#133' une position pour le prochain get ou put [octets]',
    'aide du serveur (HELP) [commande]',
    'supprime un r'#130'pertoire distant (RMD) r'#130'pertoire',
    #130'tat du serveur (STAT) [fichier]',
    'noms uniques pour les fichiers re'#135'us (bascule)',
    'envoie un fichier (STOR) local [distant]',
    'commande propre au serveur (SITE) texte',
    'taille d''un fichier distant (SIZE) fichier',
    #130'tat de la session (connexion, modes, bascules)',
    'structure de fichier (seule "file" est prise en charge)',
    'noms uniques pour les fichiers envoy'#130's (STOU) (bascule)',
    'type du syst'#138'me distant (SYST)',
    'transferts TENEX (TYPE L 8)',
    'trace des connexions de donn'#130'es (bascule)',
    'type de transfert [ascii|binary|image|tenex]',
    'masque des droits du serveur (SITE UMASK) [masque]',
    'ouvre une session : nom [mot de passe [compte]]',
    'affichage des r'#130'ponses du serveur (bascule)',
    'essaie EPSV avant PASV en mode passif (bascule)',
    'liste du r'#130'pertoire local [motif]',
    'liste du r'#130'pertoire local [motif]',
    'cr'#130'e un r'#130'pertoire distant (MKD) r'#130'pertoire',
    'supprime un r'#130'pertoire distant (RMD) r'#130'pertoire');

Procedure CmdHelp;
Var K, J, Col : LongInt; S, L : String; Found : Boolean;
Begin
  If ArgC > 1 Then
  Begin
    For J := 1 To ArgC - 1 Do
    Begin
      S := LoStr(ArgV[J]);
      Found := False;
      For K := 1 To NCmdHelp Do
        If (Not Found) And (CmdHelpName[K] = S) Then
        Begin
          L := CmdHelpName[K];
          While Length(L) < 12 Do L := L + ' ';
          SayLn(L + CmdHelpText[K]);
          Found := True;
        End;
      If Not Found Then SayLn('?Commande inconnue : ' + ArgV[J]);
    End;
    Exit;
  End;
  SayLn('Les commandes peuvent '#136'tre abr'#130'g'#130'es. Commandes :');
  SayLn('');
  Col := 0; L := '';
  For K := 1 To 75 Do
  Begin
    S := CmdHelpName[K];
    While Length(S) < 13 Do S := S + ' ';
    L := L + S;
    Inc(Col);
    If Col = 6 Then
    Begin
      SayLn(L);
      L := ''; Col := 0;
    End;
  End;
  If L <> '' Then SayLn(L);
  SayLn('');
  SayLn('"help commande" donne le d'#130'tail d''une commande.');
End;

Procedure Usage;
Begin
  SayLn('FTP : transfert de fichiers par le protocole FTP (RFC 959), version ' + FtpVer + '.');
  SayLn('Syntaxe : FTP [-v] [-n] [-i] [-d] [-t] [-g] [-p|-a] [-A] [-s:fichier]');
  SayLn('              [-w:taille] [-P:port] [h'#147'te [port]]');
  SayLn('          FTP ftp://[utilisateur[:mot de passe]@]h'#147'te[:port]/chemin');
  SayLn('  -v          n''affiche pas les r'#130'ponses du serveur (sauf les erreurs)');
  SayLn('  -n          pas d''ouverture de session automatique '#133' la connexion');
  SayLn('  -i          pas de confirmation pour mget, mput et mdelete');
  SayLn('  -d, -t      d'#130'bogage (commandes envoy'#130'es), trace des connexions de donn'#130'es');
  SayLn('  -g          pas de jokers dans les noms de fichiers');
  SayLn('  -p, -a      mode passif (EPSV, PASV : par d'#130'faut), mode actif (PORT)');
  SayLn('  -A          session anonyme (anonymous)');
  SayLn('  -s:fichier  commandes (et r'#130'ponses aux questions) lues dans un fichier');
  SayLn('  -w:taille   taille du tampon de transfert (512 '#133' 32768 octets)');
  SayLn('  -P:port     port du serveur (21 par d'#130'faut)');
  SayLn('Sans h'#147'te, FTP attend des commandes '#133' l''invite "ftp> " (open h'#147'te, help,');
  SayLn('quit). Une adresse ftp:// t'#130'l'#130'charge le fichier nomm'#130' puis quitte.');
  SayLn('NETRC (variable NETRC, %ETC%\NETRC, %HOME%\NETRC ou C:\NETRC) : machine h'#147'te');
  SayLn('login nom password mot-de-passe. FTPMODE=active : mode actif par d'#130'faut.');
  SayLn('Codes de sortie : 0 succ'#138's, 1 commande ou transfert en '#130'chec, 2 erreur de');
  SayLn('syntaxe, 3 connexion impossible ou coup'#130'e, 4 session refus'#130'e.');
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure ProcessLine(Line : String); Forward;

Function OnOff(B : Boolean) : String;
Begin
  If B Then OnOff := 'activ'#130 Else OnOff := 'd'#130'sactiv'#130;
End;

{ bascule : sans argument inverse ; on / off sinon }
Procedure Toggle(Var B : Boolean; Const What : String);
Var S : String;
Begin
  If ArgC > 1 Then
  Begin
    S := LoStr(ArgV[1]);
    If (S = 'on') Or (S = '1') Or (S = 'oui') Then B := True
    Else If (S = 'off') Or (S = '0') Or (S = 'non') Then B := False
    Else B := Not B;
  End
  Else B := Not B;
  SayLn(What + ' : ' + OnOff(B) + '.');
End;

{ nom local d'un fichier distant : sans le chemin ; minuscules (case) ;
  nom unique (runique) }
Function LocalFor(Const Remote : String) : String;
Var S, T : String; K : LongInt;
Begin
  S := BaseName(Remote, False);
  If S = '' Then S := Remote;
  If MapCase And (UpStr(S) = S) Then S := LoStr(S);
  If RunQ And PExists(S) Then
  Begin
    K := 1;
    Repeat
      T := S + '.' + IStr(K);
      Inc(K);
    Until (Not PExists(T)) Or (K > 99);
    If PExists(T) Then
    Begin
      SayLn('ftp : ' + S + ' : pas de nom unique libre.');
      LocalFor := '';
      Exit;
    End;
    SayLn('Re'#135'u sous le nom ' + T);
    S := T;
  End;
  LocalFor := S;
End;

Procedure CmdGet(Reget : Boolean);
Var R, L : String; Sz, Mt : LongInt; D : Boolean; Rest, Mode : LongInt;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Fichier distant : ', R) Then
  Begin
    SayLn('Syntaxe : get fichier-distant [fichier-local]');
    Exit;
  End;
  If ArgC > 2 Then L := ArgV[2]
  Else
  Begin
    L := LocalFor(R);
    If L = '' Then Exit;
  End;
  Rest := 0; Mode := 0;
  If Reget Then
  Begin
    If PInfo(L, Sz, Mt, D) And (Not D) And (Sz > 0) Then
    Begin
      Rest := Sz; Mode := 2;
    End;
  End
  Else If RestPoint > 0 Then
  Begin
    Rest := RestPoint; Mode := 2;
  End;
  RestPoint := 0;
  If Rest > 0 Then SayLn('Reprise '#133' l''octet ' + NumStr(Rest) + '.');
  Dummy := Ord(RecvFile('RETR', R, L, Mode, Rest));
End;

Procedure CmdPut(Verb : String);
Var R, L : String; Rest : LongInt;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Fichier local : ', L) Then
  Begin
    SayLn('Syntaxe : put fichier-local [fichier-distant]');
    Exit;
  End;
  If ArgC > 2 Then R := ArgV[2] Else R := BaseName(L, True);
  If (Verb = 'STOR') And SunQ Then
  Begin
    Verb := 'STOU';
    If ArgC <= 2 Then R := '';
  End;
  Rest := 0;
  If (Verb = 'STOR') And (RestPoint > 0) Then Rest := RestPoint;
  RestPoint := 0;
  Dummy := Ord(SendFile(Verb, L, R, Rest));
End;

Procedure CmdMget;
Var K, I, C : LongInt; L : String;
Begin
  If Not NeedConn Then Exit;
  If ArgC < 2 Then
  Begin
    If Not ArgOrAsk(1, 'Fichiers distants : ', L) Then Exit;
    SplitArgs('mget ' + L);
  End;
  LstN := 0;
  For K := 1 To ArgC - 1 Do RemoteGlob(ArgV[K]);
  I := 0;
  While (I < LstN) And Connected Do
  Begin
    C := Confirm('mget', LstName[I]);
    If C = 3 Then Break;
    If C <> 0 Then
    Begin
      L := LocalFor(LstName[I]);
      If L <> '' Then Dummy := Ord(RecvFile('RETR', LstName[I], L, 0, 0));
    End;
    Inc(I);
  End;
End;

Procedure CmdMput;
Var K, I, C : LongInt; L, R : String;
Begin
  If Not NeedConn Then Exit;
  If ArgC < 2 Then
  Begin
    If Not ArgOrAsk(1, 'Fichiers locaux : ', L) Then Exit;
    SplitArgs('mput ' + L);
  End;
  LstN := 0;
  For K := 1 To ArgC - 1 Do LocalGlob(ArgV[K]);
  I := 0;
  While (I < LstN) And Connected Do
  Begin
    C := Confirm('mput', LstName[I]);
    If C = 3 Then Break;
    If C <> 0 Then
    Begin
      R := BaseName(LstName[I], True);
      If SunQ Then Dummy := Ord(SendFile('STOU', LstName[I], '', 0))
      Else Dummy := Ord(SendFile('STOR', LstName[I], R, 0));
    End;
    Inc(I);
  End;
End;

Procedure CmdMdelete;
Var K, I, C : LongInt; L : String;
Begin
  If Not NeedConn Then Exit;
  If ArgC < 2 Then
  Begin
    If Not ArgOrAsk(1, 'Fichiers distants : ', L) Then Exit;
    SplitArgs('mdelete ' + L);
  End;
  LstN := 0;
  For K := 1 To ArgC - 1 Do RemoteGlob(ArgV[K]);
  I := 0;
  While (I < LstN) And Connected Do
  Begin
    C := Confirm('mdelete', LstName[I]);
    If C = 3 Then Break;
    If C <> 0 Then Dummy := Ord(CmdOk('DELE ' + LstName[I]));
    Inc(I);
  End;
End;

{ ls, dir, nlist : [distant] [fichier-local] }
Procedure CmdList(Const Verb : String);
Var A, L : String;
Begin
  If Not NeedConn Then Exit;
  A := ''; L := '';
  If ArgC > 1 Then A := ArgV[1];
  If ArgC > 2 Then L := ArgV[2];
  If A = '.' Then A := '';
  Dummy := Ord(ListTo(Verb, A, L, False, False));
End;

{ mls, mdir : distants... fichier-local ("-" : l'ecran) }
Procedure CmdMList(Const Verb : String);
Var K : LongInt; L : String;
Begin
  If Not NeedConn Then Exit;
  If ArgC < 3 Then
  Begin
    SayLn('Syntaxe : ' + LoStr(ArgV[0]) + ' fichiers-distants... fichier-local');
    Exit;
  End;
  L := ArgV[ArgC - 1];
  For K := 1 To ArgC - 2 Do
    If Connected Then
    Begin
      If L = '-' Then Dummy := Ord(ListTo(Verb, ArgV[K], '', False, False))
      Else Dummy := Ord(ListTo(Verb, ArgV[K], L, False, K > 1));
    End;
End;

Procedure CmdLcd;
Var D : String;
Begin
  If ArgC > 1 Then
  Begin
    D := ArgV[1];
    If Not PChDir(D) Then
    Begin
      SayLn('ftp : ' + D + ' : r'#130'pertoire local introuvable.');
      SetExit(1);
      Exit;
    End;
  End;
  SayLn('R'#130'pertoire local : ' + PGetCwd);
End;

Procedure CmdType;
Var S : String;
Begin
  If ArgC < 2 Then
  Begin
    SayLn('Type de transfert : ' + TypeName(TypeCh) + '.');
    Exit;
  End;
  S := LoStr(ArgV[1]);
  If (S = 'ascii') Or (S = 'a') Then Dummy := Ord(SetType('A'))
  Else If (S = 'binary') Or (S = 'image') Or (S = 'i') Then Dummy := Ord(SetType('I'))
  Else If (S = 'tenex') Or (S = 'l') Then Dummy := Ord(SetType('L'))
  Else SayLn(ArgV[1] + ' : type inconnu (ascii, binary, image, tenex).');
End;

Procedure CmdStatus;
Begin
  If Connected Then SayLn('Connect'#130' '#133' ' + HostName + ' (' + IpStr(HostIp) + ', port ' + IStr(HostPort) + ').')
  Else SayLn('Non connect'#130'.');
  If Connected Then
  Begin
    If LoggedIn Then SayLn('Session ouverte.') Else SayLn('Session non ouverte.');
    If Utf8 Then SayLn('Noms en UTF-8 (OPTS UTF8 ON).');
  End;
  SayLn('Type : ' + TypeName(TypeCh) + ' ; mode : stream ; format : non-print ; structure : file.');
  If Passive Then SayLn('Mode passif (EPSV : ' + OnOff(Epsv) + ').') Else SayLn('Mode actif (PORT).');
  SayLn('Verbose : ' + OnOff(Verbose) + ' ; bell : ' + OnOff(Bell) + ' ; prompt : ' + OnOff(Prompting) +
        ' ; glob : ' + OnOff(Globbing) + '.');
  SayLn('Debug : ' + OnOff(Debug) + ' ; trace : ' + OnOff(Trace) + ' ; hash : ' + OnOff(Hashing) +
        ' (' + IStr(HashSize) + ' octets).');
  SayLn('Sunique : ' + OnOff(SunQ) + ' ; runique : ' + OnOff(RunQ) + ' ; case : ' + OnOff(MapCase) +
        ' ; cr : ' + OnOff(CrStrip) + '.');
  If RestPoint > 0 Then SayLn('Reprise au prochain transfert : octet ' + NumStr(RestPoint) + '.');
  SayLn('Tampon de transfert : ' + IStr(XferSize) + ' octets ; macros : ' + IStr(MacN) + '.');
  SayLn('R'#130'pertoire local : ' + PGetCwd);
End;

Procedure CmdMacdef;
Var Idx : LongInt; L : String;
Begin
  If ArgC < 2 Then
  Begin
    SayLn('Syntaxe : macdef nom (puis les lignes, termin'#130'es par une ligne vide)');
    Exit;
  End;
  MacAdd(ArgV[1], Idx);
  If Idx < 0 Then
  Begin
    SayLn('ftp : trop de macros (' + IStr(MaxMac) + ' au plus).');
    Exit;
  End;
  If FromConsole Then SayLn('Entrez les lignes de la macro ; une ligne vide la termine.');
  Repeat
    If Not AskLine('', False, L) Then Break;
    If Trim(L) = '' Then Break;
    If MacCnt[Idx] < MaxMacLn Then
    Begin
      MacLn[Idx, MacCnt[Idx]] := L;
      Inc(MacCnt[Idx]);
    End;
  Until False;
End;

{ $ nom args : $1 a $9 remplaces, \$ = $ }
Procedure RunMacroArgs(Const Name : String; First : LongInt);
Var Idx, K, J, N : LongInt; L, S : String; A : Array[1..9] Of String;
Begin
  Idx := -1;
  For K := 0 To MacN - 1 Do
    If MacName[K] = Name Then Idx := K;
  If Idx < 0 Then
  Begin
    If Name <> 'init' Then
    Begin
      SayLn('ftp : ' + Name + ' : macro inconnue.');
      SetExit(1);
    End;
    Exit;
  End;
  If MacDepth >= 8 Then
  Begin
    SayLn('ftp : macros trop imbriqu'#130'es.');
    Exit;
  End;
  For K := 1 To 9 Do
    If First + K - 1 < ArgC Then A[K] := ArgV[First + K - 1] Else A[K] := '';
  Inc(MacDepth);
  For K := 0 To MacCnt[Idx] - 1 Do
  Begin
    If Quitting Then Break;
    L := MacLn[Idx, K];
    S := ''; J := 1;
    While J <= Length(L) Do
    Begin
      If (L[J] = '\') And (J < Length(L)) And (L[J + 1] = '$') Then
      Begin
        S := S + '$';
        J := J + 2;
      End
      Else If (L[J] = '$') And (J < Length(L)) And (L[J + 1] >= '1') And (L[J + 1] <= '9') Then
      Begin
        N := Ord(L[J + 1]) - 48;
        S := S + A[N];
        J := J + 2;
      End
      Else
      Begin
        S := S + L[J];
        Inc(J);
      End;
    End;
    If Verbose Then SayLn('ftp> ' + S);
    ProcessLine(S);
  End;
  Dec(MacDepth);
End;

Procedure RunMacro(Const Name : String);
Begin
  ArgC := 0;
  RunMacroArgs(Name, 1);
End;

Procedure CmdRename;
Var A, B : String; R : LongInt;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Ancien nom : ', A) Then Exit;
  If Not ArgOrAsk(2, 'Nouveau nom : ', B) Then Exit;
  R := Cmd('RNFR ' + A);
  If R = 350 Then Dummy := Ord(CmdOk('RNTO ' + B))
  Else SetExit(1);
End;

Procedure CmdModtime;
Var F, T : String; R, Y, Mo, D, H, Mi, S : LongInt;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Fichier distant : ', F) Then Exit;
  R := CmdEx('MDTM ' + F, Debug);
  If R = 213 Then
  Begin
    T := RepText;
    If (Length(T) >= 14) And StrToL(Copy(T, 1, 4), Y) And StrToL(Copy(T, 5, 2), Mo) And
       StrToL(Copy(T, 7, 2), D) And StrToL(Copy(T, 9, 2), H) And StrToL(Copy(T, 11, 2), Mi) And
       StrToL(Copy(T, 13, 2), S) Then
      SayLn(F + #9 + Pad2(D) + '/' + Pad2(Mo) + '/' + IStr(Y) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + ' TU')
    Else NetLn(RepLn[0]);
  End
  Else
  Begin
    NetLn(RepLn[RepN - 1]);
    SetExit(1);
  End;
End;

Procedure CmdSize;
Var F : String; R : LongInt;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Fichier distant : ', F) Then Exit;
  R := CmdEx('SIZE ' + F, Debug Or Verbose);
  If R = 213 Then
  Begin
    If Not Verbose Then SayLn(F + #9 + RepText);
  End
  Else
  Begin
    If Not Verbose Then NetLn(RepLn[RepN - 1]);
    SetExit(1);
  End;
End;

{ newer : get si le fichier distant est plus recent que la copie locale }
Procedure CmdNewer;
Var R, L, T : String; C, Y, Mo, D, H, Mi, S, RT, Sz, LT : LongInt; IsD : Boolean;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Fichier distant : ', R) Then Exit;
  If ArgC > 2 Then L := ArgV[2] Else L := LocalFor(R);
  If L = '' Then Exit;
  If PInfo(L, Sz, LT, IsD) Then
  Begin
    C := CmdEx('MDTM ' + R, Debug);
    If C = 213 Then
    Begin
      T := RepText;
      If (Length(T) >= 14) And StrToL(Copy(T, 1, 4), Y) And StrToL(Copy(T, 5, 2), Mo) And
         StrToL(Copy(T, 7, 2), D) And StrToL(Copy(T, 9, 2), H) And StrToL(Copy(T, 11, 2), Mi) And
         StrToL(Copy(T, 13, 2), S) Then
      Begin
        RT := UnixTime(Y, Mo, D, H, Mi, S);
        If RT <= LT Then
        Begin
          SayLn('Fichier local ' + L + ' plus r'#130'cent que le fichier distant ' + R + '.');
          Exit;
        End;
      End;
    End;
  End;
  Dummy := Ord(RecvFile('RETR', R, L, 0, 0));
End;

Procedure CmdUser;
Var U, P, A : String;
Begin
  If Not NeedConn Then Exit;
  If Not ArgOrAsk(1, 'Nom : ', U) Then Exit;
  P := ''; A := '';
  If ArgC > 2 Then P := ArgV[2];
  If ArgC > 3 Then A := ArgV[3];
  Dummy := Ord(DoLogin(U, P, A));
End;

Procedure CmdPass;
Var P : String; R : LongInt;
Begin
  If Not NeedConn Then Exit;
  If ArgC > 1 Then P := ArgV[1]
  Else If Not AskLine('Mot de passe : ', True, P) Then Exit;
  R := Cmd('PASS ' + P);
  If (R >= 200) And (R < 300) Then AfterLogin
  Else If R >= 400 Then SetExit(4);
End;

Procedure CmdAccount;
Var P : String;
Begin
  If Not NeedConn Then Exit;
  If ArgC > 1 Then P := ArgV[1]
  Else If Not AskLine('Compte : ', True, P) Then Exit;
  Dummy := Ord(CmdOk('ACCT ' + P));
End;

Procedure CmdPassive;
Var S : String;
Begin
  If ArgC > 1 Then
  Begin
    S := LoStr(ArgV[1]);
    If S = 'on' Then Begin Passive := True; PassAuto := False; End
    Else If S = 'off' Then Passive := False
    Else If S = 'auto' Then Begin Passive := True; PassAuto := True; End
    Else Passive := Not Passive;
  End
  Else Passive := Not Passive;
  If Passive Then SayLn('Mode passif activ'#130' (EPSV puis PASV).')
  Else SayLn('Mode passif d'#130'sactiv'#130' : mode actif (PORT).');
End;

Procedure CmdHash;
Var V : LongInt;
Begin
  If (ArgC > 1) And StrToL(ArgV[1], V) Then
  Begin
    If V < 1 Then V := 1024;
    HashSize := V;
    Hashing := True;
  End
  Else Hashing := Not Hashing;
  If Hashing Then SayLn('Marques # : activ'#130'es (un # tous les ' + IStr(HashSize) + ' octets).')
  Else SayLn('Marques # : d'#130'sactiv'#130'es.');
End;

Procedure CmdRestart;
Var V : LongInt;
Begin
  If (ArgC > 1) And StrToL(ArgV[1], V) Then
  Begin
    RestPoint := V;
    SayLn('Le prochain transfert reprendra '#133' l''octet ' + NumStr(V) + '.');
  End
  Else If ArgC > 1 Then SayLn('Syntaxe : restart octets')
  Else
  Begin
    RestPoint := 0;
    SayLn('Pas de reprise au prochain transfert.');
  End;
End;

Procedure CmdLocalDir;
Var F : TFind; Nm, Dir, Pat : String; IsD : Boolean; N : LongInt;
Begin
  Pat := '*';
  Dir := '.';
  If ArgC > 1 Then
  Begin
    If HasWild(ArgV[1]) Then
    Begin
      N := LastSep(ArgV[1], True);
      If N > 0 Then Dir := Copy(ArgV[1], 1, N);
      Pat := Copy(ArgV[1], N + 1, 255);
    End
    Else Dir := ArgV[1];
  End;
  If Not PFindOpen(F, Dir) Then
  Begin
    SayLn('ftp : ' + Dir + ' : r'#130'pertoire local introuvable.');
    Exit;
  End;
  N := 0;
  While PFindNext(F, Nm, IsD) Do
    If WildMatch(Pat, Nm, {$IFDEF OS2PC}True{$ELSE}False{$ENDIF}) Then
    Begin
      If IsD Then Say('<REP>   ') Else Say('        ');
      {$IFDEF OS2PC}
      SayLn(Nm);
      {$ELSE}
      OutRaw(Nm); OutRaw(#10); OutFlush;
      {$ENDIF}
      Inc(N);
    End;
  PFindClose(F);
  SayLn(IStr(N) + ' fichier(s).');
End;

Procedure CmdSiteArg(Const Verb, Prompt : String);
Var S : String;
Begin
  If Not NeedConn Then Exit;
  If ArgC > 1 Then S := ArgRest
  Else If Prompt <> '' Then
  Begin
    If Not AskLine(Prompt, False, S) Then Exit;
  End
  Else S := '';
  If S <> '' Then Dummy := Ord(CmdOk(Verb + ' ' + S)) Else Dummy := Ord(CmdOk(Verb));
End;

{ commande abregee : le prefixe doit designer une seule commande }
Const
  NCmds = 92;
  CmdNames : Array[1..NCmds] Of String[10] = (
    '!', '$', '?', 'account', 'active', 'append', 'ascii', 'bell', 'binary', 'bye',
    'case', 'cd', 'cdup', 'chmod', 'close', 'cr', 'debug', 'delete', 'dir', 'disconnect',
    'epsv', 'epsv4', 'exit', 'form', 'get', 'glob', 'hash', 'help', 'idle', 'image',
    'lcd', 'ldir', 'literal', 'lls', 'lpwd', 'ls', 'macdef', 'mdelete', 'mdir', 'mget',
    'mkdir', 'mls', 'mode', 'modtime', 'mput', 'newer', 'nlist', 'open', 'pass', 'passive',
    'prompt', 'put', 'pwd', 'quit', 'quote', 'recv', 'reget', 'remotehelp', 'rename', 'reset',
    'restart', 'rhelp', 'rmdir', 'rstatus', 'runique', 'send', 'site', 'size', 'status', 'struct',
    'sunique', 'system', 'tenex', 'trace', 'type', 'umask', 'user', 'verbose', 'xmkd', 'xrmd',
    'xpwd', 'xcwd', 'xcup', 'del', 'md', 'rd', 'ren', 'mkd', 'rmd', 'chdir',
    'mdel', 'bin');

Function Resolve(Const S : String) : String;
Var K, N : LongInt; Found : String;
Begin
  Resolve := '';
  N := 0; Found := '';
  For K := 1 To NCmds Do
  Begin
    If CmdNames[K] = S Then
    Begin
      Resolve := S;
      Exit;
    End;
    If Copy(CmdNames[K], 1, Length(S)) = S Then
    Begin
      Inc(N);
      Found := CmdNames[K];
    End;
  End;
  If N = 1 Then Resolve := Found
  Else If N > 1 Then Resolve := '?';
End;

Procedure ProcessLine(Line : String);
Var C, S : String; V, P : LongInt; R : LongInt;
Begin
  Line := Trim(Line);
  If Line = '' Then Exit;
  SplitArgs(Line);
  If ArgC = 0 Then Exit;
  C := Resolve(LoStr(ArgV[0]));
  If C = '?' Then
  Begin
    SayLn('?Commande ambigu'#137' : ' + ArgV[0]);
    Exit;
  End;
  If C = '' Then
  Begin
    SayLn('?Commande inconnue : ' + ArgV[0] + ' (help : liste des commandes).');
    SetExit(1);
    Exit;
  End;
  If C = '!' Then
  Begin
    OutFlush;
    R := PShell(ArgRest);
    If R < 0 Then SayLn('ftp : interpr'#138'te de commandes introuvable.');
  End
  Else If C = '$' Then
  Begin
    If ArgC < 2 Then SayLn('Syntaxe : $ macro [arguments]')
    Else RunMacroArgs(ArgV[1], 2);
  End
  Else If (C = '?') Or (C = 'help') Then CmdHelp
  Else If C = 'open' Then
  Begin
    If ArgC < 2 Then
    Begin
      If Not AskLine('Vers : ', False, S) Then Exit;
      SplitArgs('open ' + S);
    End;
    If ArgC < 2 Then Exit;
    P := DefPort;
    If (ArgC > 2) And Not StrToL(ArgV[2], P) Then
    Begin
      SayLn('ftp : ' + ArgV[2] + ' : port incorrect.');
      Exit;
    End;
    Dummy := Ord(DoOpen(ArgV[1], P));
  End
  Else If (C = 'close') Or (C = 'disconnect') Then DoClose(False)
  Else If (C = 'bye') Or (C = 'quit') Or (C = 'exit') Then
  Begin
    DoClose(True);
    Quitting := True;
  End
  Else If C = 'user' Then CmdUser
  Else If C = 'pass' Then CmdPass
  Else If C = 'account' Then CmdAccount
  Else If (C = 'quote') Or (C = 'literal') Then
  Begin
    If Not NeedConn Then Exit;
    If ArgC < 2 Then
    Begin
      If Not AskLine('Commande : ', False, S) Then Exit;
    End
    Else S := ArgRest;
    R := Cmd(S);
    While Connected And (R >= 100) And (R < 200) Do R := GetReply;
    If (R = 0) Or (R >= 400) Then SetExit(1);
  End
  Else If C = 'ascii' Then Dummy := Ord(SetType('A'))
  Else If (C = 'binary') Or (C = 'image') Or (C = 'bin') Then Dummy := Ord(SetType('I'))
  Else If C = 'tenex' Then Dummy := Ord(SetType('L'))
  Else If C = 'type' Then CmdType
  Else If C = 'passive' Then CmdPassive
  Else If C = 'active' Then
  Begin
    Passive := False;
    SayLn('Mode actif (PORT) : le serveur ouvre les connexions de donn'#130'es.');
  End
  Else If (C = 'epsv') Or (C = 'epsv4') Then Toggle(Epsv, 'EPSV avant PASV')
  Else If (C = 'ls') Or (C = 'nlist') Then CmdList('NLST')
  Else If C = 'dir' Then CmdList('LIST')
  Else If C = 'mls' Then CmdMList('NLST')
  Else If C = 'mdir' Then CmdMList('LIST')
  Else If (C = 'cd') Or (C = 'xcwd') Or (C = 'chdir') Then
  Begin
    If Not NeedConn Then Exit;
    If Not ArgOrAsk(1, 'R'#130'pertoire distant : ', S) Then Exit;
    If S = '..' Then
    Begin
      R := Cmd('CDUP');
      If R >= 500 Then R := Cmd('CWD ..');
      If (R = 0) Or (R >= 400) Then SetExit(1);
    End
    Else Dummy := Ord(CmdOk('CWD ' + S));
  End
  Else If (C = 'cdup') Or (C = 'xcup') Then
  Begin
    If NeedConn Then Dummy := Ord(CmdOk('CDUP'));
  End
  Else If (C = 'pwd') Or (C = 'xpwd') Then
  Begin
    If NeedConn Then
    Begin
      R := CmdEx('PWD', True);
      If (R = 257) And Not Verbose Then NetLn(RepLn[0]);
      If (R = 0) Or (R >= 400) Then SetExit(1);
    End;
  End
  Else If C = 'lcd' Then CmdLcd
  Else If C = 'lpwd' Then SayLn('R'#130'pertoire local : ' + PGetCwd)
  Else If (C = 'lls') Or (C = 'ldir') Then CmdLocalDir
  Else If (C = 'get') Or (C = 'recv') Then CmdGet(False)
  Else If C = 'reget' Then CmdGet(True)
  Else If C = 'newer' Then CmdNewer
  Else If (C = 'put') Or (C = 'send') Then CmdPut('STOR')
  Else If C = 'append' Then CmdPut('APPE')
  Else If C = 'mget' Then CmdMget
  Else If C = 'mput' Then CmdMput
  Else If (C = 'delete') Or (C = 'del') Then
  Begin
    If Not NeedConn Then Exit;
    If ArgOrAsk(1, 'Fichier distant : ', S) Then Dummy := Ord(CmdOk('DELE ' + S));
  End
  Else If (C = 'mdelete') Or (C = 'mdel') Then CmdMdelete
  Else If (C = 'mkdir') Or (C = 'xmkd') Or (C = 'md') Or (C = 'mkd') Then
  Begin
    If Not NeedConn Then Exit;
    If ArgOrAsk(1, 'R'#130'pertoire : ', S) Then Dummy := Ord(CmdOk('MKD ' + S));
  End
  Else If (C = 'rmdir') Or (C = 'xrmd') Or (C = 'rd') Or (C = 'rmd') Then
  Begin
    If Not NeedConn Then Exit;
    If ArgOrAsk(1, 'R'#130'pertoire : ', S) Then Dummy := Ord(CmdOk('RMD ' + S));
  End
  Else If (C = 'rename') Or (C = 'ren') Then CmdRename
  Else If C = 'size' Then CmdSize
  Else If C = 'modtime' Then CmdModtime
  Else If C = 'restart' Then CmdRestart
  Else If C = 'prompt' Then Toggle(Prompting, 'Confirmations (prompt)')
  Else If C = 'hash' Then CmdHash
  Else If C = 'bell' Then Toggle(Bell, 'Bip (bell)')
  Else If C = 'glob' Then Toggle(Globbing, 'Jokers (glob)')
  Else If C = 'verbose' Then Toggle(Verbose, 'Affichage des r'#130'ponses (verbose)')
  Else If C = 'debug' Then
  Begin
    If (ArgC > 1) And StrToL(ArgV[1], V) Then
    Begin
      Debug := V > 0;
      SayLn('D'#130'bogage : ' + OnOff(Debug) + ' (niveau ' + IStr(V) + ').');
    End
    Else Toggle(Debug, 'D'#130'bogage (debug)');
  End
  Else If C = 'trace' Then Toggle(Trace, 'Trace des connexions de donn'#130'es')
  Else If C = 'cr' Then Toggle(CrStrip, 'Conversion des fins de ligne (cr)')
  Else If C = 'case' Then Toggle(MapCase, 'Noms en minuscules pour mget (case)')
  Else If C = 'sunique' Then Toggle(SunQ, 'Noms uniques '#133' l''envoi (sunique)')
  Else If C = 'runique' Then Toggle(RunQ, 'Noms uniques '#133' la r'#130'ception (runique)')
  Else If C = 'status' Then CmdStatus
  Else If C = 'rstatus' Then CmdSiteArg('STAT', '')
  Else If C = 'system' Then
  Begin
    If NeedConn Then Dummy := Ord(CmdOk('SYST'));
  End
  Else If (C = 'rhelp') Or (C = 'remotehelp') Then CmdSiteArg('HELP', '')
  Else If C = 'site' Then CmdSiteArg('SITE', 'Commande SITE : ')
  Else If C = 'chmod' Then
  Begin
    If Not NeedConn Then Exit;
    If ArgC < 3 Then SayLn('Syntaxe : chmod mode fichier')
    Else Dummy := Ord(CmdOk('SITE CHMOD ' + ArgV[1] + ' ' + ArgV[2]));
  End
  Else If C = 'umask' Then CmdSiteArg('SITE UMASK', '')
  Else If C = 'idle' Then CmdSiteArg('SITE IDLE', '')
  Else If C = 'reset' Then
  Begin
    If NeedConn Then
      While Connected And PWaitRd(Ctl, 200) Do Dummy := GetReply;
  End
  Else If C = 'macdef' Then CmdMacdef
  Else If C = 'mode' Then
  Begin
    If (ArgC < 2) Or (LoStr(ArgV[1]) = 'stream') Or (LoStr(ArgV[1]) = 's') Then
    Begin
      If NeedConn Then Dummy := Ord(CmdOk('MODE S'));
    End
    Else SayLn('Mode ' + ArgV[1] + ' non pris en charge (stream seulement).');
  End
  Else If C = 'struct' Then
  Begin
    If (ArgC < 2) Or (LoStr(ArgV[1]) = 'file') Or (LoStr(ArgV[1]) = 'f') Then
    Begin
      If NeedConn Then Dummy := Ord(CmdOk('STRU F'));
    End
    Else SayLn('Structure ' + ArgV[1] + ' non prise en charge (file seulement).');
  End
  Else If C = 'form' Then
  Begin
    If (ArgC < 2) Or (LoStr(ArgV[1]) = 'non-print') Or (LoStr(ArgV[1]) = 'nonprint') Then
      SayLn('Format : non-print.')
    Else SayLn('Format ' + ArgV[1] + ' non pris en charge (non-print seulement).');
  End;
End;

{ ==================================================================== }
{ Adresse ftp:// (telechargement direct, comme ftp de BSD)              }
{ ==================================================================== }

Function UrlDecode(Const S : String) : String;
Var K, V : LongInt; R : String;
Begin
  R := ''; K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) Then
    Begin
      V := Pos(UpCase(S[K + 1]), '0123456789ABCDEF') * 16 + Pos(UpCase(S[K + 2]), '0123456789ABCDEF') - 17;
      If V >= 0 Then R := R + Chr(V And 255);
      K := K + 3;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  UrlDecode := R;
End;

{ rend Vrai si la session reste ouverte (repertoire), Faux apres un
  telechargement (le programme quitte) }
Function AutoFetch(Url : String) : Boolean;
Var K, P : LongInt; Host, User, Pass, Path, Dir, F : String;
Begin
  AutoFetch := False;
  Delete(Url, 1, 6);
  K := Pos('/', Url);
  If K = 0 Then
  Begin
    Host := Url; Path := '';
  End
  Else
  Begin
    Host := Copy(Url, 1, K - 1);
    Path := Copy(Url, K + 1, 255);
  End;
  User := ''; Pass := '';
  K := Pos('@', Host);
  If K > 0 Then
  Begin
    User := Copy(Host, 1, K - 1);
    Delete(Host, 1, K);
    K := Pos(':', User);
    If K > 0 Then
    Begin
      Pass := UrlDecode(Copy(User, K + 1, 255));
      User := Copy(User, 1, K - 1);
    End;
    User := UrlDecode(User);
  End;
  P := DefPort;
  K := Pos(':', Host);
  If K > 0 Then
  Begin
    If Not StrToL(Copy(Host, K + 1, 255), P) Then P := DefPort;
    Host := Copy(Host, 1, K - 1);
  End;
  If User = '' Then
  Begin
    User := 'anonymous';
    If Pass = '' Then Pass := 'anonymous@';
  End;
  Path := UrlDecode(Path);
  AutoLogin := False;
  If Not DoOpen(Host, P) Then
  Begin
    SetExit(3);
    Exit;
  End;
  If Not DoLogin(User, Pass, '') Then Exit;
  K := LastSep(Path, False);
  Dir := Copy(Path, 1, K);
  F := Copy(Path, K + 1, 255);
  If (Dir <> '') Then
  Begin
    If (Length(Dir) > 1) Then Delete(Dir, Length(Dir), 1);
    If Not CmdOk('CWD ' + Dir) Then Exit;
  End;
  If F = '' Then
  Begin
    AutoFetch := True;
    Exit;
  End;
  If TypeCh <> 'I' Then Dummy := Ord(SetType('I'));
  Dummy := Ord(RecvFile('RETR', F, F, 0, 0));
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  K, V : LongInt;
  A, Host, L, Url : String;
  Port : LongInt;
  Stay : Boolean;

{ recopie d'une commande lue dans un script ou un fichier, sans les mots
  de passe (pass, user nom motdepasse, account) }
Procedure EchoCmd(Const Line : String);
Var S, W : String; K : LongInt;
Begin
  S := Trim(Line);
  K := Pos(' ', S);
  If K = 0 Then W := LoStr(S) Else W := LoStr(Copy(S, 1, K - 1));
  OutRaw('ftp> ');
  If (K > 0) And ((W = 'pass') Or (W = 'account') Or (W = 'acct')) Then SayLn(W + ' XXXX')
  Else If (K > 0) And (W = 'user') Then
  Begin
    S := Trim(Copy(S, K + 1, 255));
    K := Pos(' ', S);
    If K > 0 Then SayLn('user ' + Copy(S, 1, K - 1) + ' XXXX') Else SayLn('user ' + S);
  End
  Else SayLn(S);
End;

Procedure BadOpt(Const S : String);
Begin
  SayLn('ftp : option incorrecte : ' + S);
  SayLn('Tapez FTP /? pour l''aide.');
  Halt(2);
End;

Begin
  Ctl := -1; DataL := -1; ScrH := -1; DataQuiet := False; ErrShow := False; HashOut := False;
  Verbose := True; Debug := False; Trace := False; Interactive := True; Globbing := True;
  Hashing := False; Bell := False; AutoLogin := True; Anonymous := False;
  Passive := True; PassAuto := True; Epsv := True; CrStrip := True; MapCase := False; SunQ := False; RunQ := False;
  Connected := False; LoggedIn := False; Utf8 := False; Quitting := False;
  TypeCh := 'A'; XferSize := XMax; HashSize := 1024; RestPoint := 0; ExitCode := 0;
  DefPort := 21; MacN := 0; MacDepth := 0;
  InPos := 0; InLen := 0; InEof := False; OutN := 0;
  InTty := IsTty(0);
  A := LoStr(PEnv('FTPMODE'));
  If A = 'active' Then Passive := False;
  Host := ''; Port := -1; Url := '';
  K := 1;
  While K <= ParamCount Do
  Begin
    A := ParamStr(K);
    If (A = '/?') Or (A = '-?') Or (A = '-h') Or (A = '--help') Or (A = '/h') Or (A = '/H') Then
    Begin
      Usage;
      Halt(0);
    End
    Else If A = '--version' Then
    Begin
      SayLn('FTP ' + FtpVer + ' - client FTP d''OS2-Zero (d''apr'#138's FTP.PAS de NETWORKKIT-P).');
      Halt(0);
    End
    Else If (Length(A) >= 2) And (A[1] = '-') Then
    Begin
      If (A[2] = 's') And (Length(A) > 3) And (A[3] = ':') Then
      Begin
        ScrName := Copy(A, 4, 255);
        If Not POpenRead(ScrName, ScrH) Then
        Begin
          SayLn('ftp : ' + ScrName + ' : fichier de commandes introuvable.');
          Halt(2);
        End;
        ScrPos := 0; ScrLen := 0;
      End
      Else If ((A[2] = 'w') Or (A[2] = 'x') Or (A[2] = 'r') Or (A[2] = 'b')) And (Length(A) > 3) And (A[3] = ':') Then
      Begin
        If Not StrToL(Copy(A, 4, 255), V) Then BadOpt(A);
        If A[2] = 'w' Then
        Begin
          If V < 512 Then V := 512;
          If V > XMax Then V := XMax;
          XferSize := V;
        End;
      End
      Else If (A[2] = 'P') Then
      Begin
        If (Length(A) > 3) And (A[3] = ':') Then L := Copy(A, 4, 255)
        Else If Length(A) > 2 Then L := Copy(A, 3, 255)
        Else
        Begin
          Inc(K);
          L := ParamStr(K);
        End;
        If Not StrToL(L, DefPort) Then BadOpt(A);
      End
      Else
      Begin
        For V := 2 To Length(A) Do
          Case A[V] Of
            'v' : Verbose := False;
            'n' : AutoLogin := False;
            'i' : Interactive := False;
            'd' : Debug := True;
            'g' : Globbing := False;
            't' : Trace := True;
            'p' : Begin Passive := True; PassAuto := False; End;
            'a' : Passive := False;
            'A' : Anonymous := True;
            'e' : Dummy := 0;
          Else
            BadOpt(A);
          End;
      End;
    End
    Else If Copy(LoStr(A), 1, 6) = 'ftp://' Then Url := A
    Else If Host = '' Then Host := A
    Else If Port < 0 Then
    Begin
      If Not StrToL(A, Port) Then BadOpt(A);
    End
    Else BadOpt(A);
    Inc(K);
  End;
  { pas de confirmations si les commandes ne viennent pas de la console }
  Prompting := Interactive And InTty And (ScrH < 0);
  If Port < 0 Then Port := DefPort;
  Dummy := Ord(PNetInit);
  Stay := True;
  If Url <> '' Then
  Begin
    Stay := AutoFetch(Url);
    If Not Stay Then
    Begin
      DoClose(True);
      OutFlush;
      Halt(ExitCode);
    End;
  End
  Else If Host <> '' Then Dummy := Ord(DoOpen(Host, Port));
  { boucle des commandes }
  While Not Quitting Do
  Begin
    If ScrH >= 0 Then
    Begin
      If Not ReadScr(L) Then
      Begin
        PClose(ScrH);
        ScrH := -1;
        Continue;
      End;
      If Verbose Then EchoCmd(L);
    End
    Else
    Begin
      If InTty Then Say('ftp> ');
      OutFlush;
      If Not ReadStd(L) Then
      Begin
        If InTty Then SayLn('');
        DoClose(True);
        Break;
      End;
      If (Not InTty) And Verbose Then EchoCmd(L);
    End;
    ProcessLine(L);
  End;
  If ScrH >= 0 Then PClose(ScrH);
  OutFlush;
  Halt(ExitCode);
End.
