{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: GOPHSRV - Serveur Gopher d'OS2-Zero (dossier Outils
                reseau) : publie un dossier (C:\GOPHER par defaut) dans
                l'espace Gopher (RFC 1436, port 70) : menus faits des
                fichiers gophermap ou de la liste du dossier, textes,
                binaires, images, liens Web (URL:), recherche plein
                texte (type 7) et Gopher+ minimal ; fenetre de
                Presentation Manager a l'arbre (apercu du menu comme un
                client Gopher, dossiers publies, editeur de gophermap,
                connexions, statistiques, journal, parametres).
}

Program GophSrv;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\GOPHSRV.PAS GOPHSRV.EXE

  Serveur Gopher d'OS2-Zero (groupe Outils reseau du bureau). Tout le
  code est ici : le protocole Gopher, la lecture des gophermap, la
  recherche, le Gopher+ et la fenetre de PM.

    GOPHSRV               fenetre du serveur (menus deroulants d'OS/2,
                          arbre a gauche, panneau a droite) ; le serveur
                          demarre avec la fenetre ;
    GOPHSRV /START        la meme fenetre, lancee par la ligne RUN= de
                          CONFIG.SYS (Options -> Demarrer avec OS2-Zero) :
                          le programme attend que le bureau soit pret ;
    GOPHSRV /MIN          fenetre reduite (avec /START) ;
    GOPHSRV /PORT:n       port d'ecoute (70 par defaut), pour cette fois ;
    GOPHSRV /ROOT:dossier dossier publie, pour cette fois ;
    GOPHSRV /SAMPLE       recree le site d'exemple dans le dossier publie
                          puis quitte ;
    GOPHSRV /?            aide des parametres.

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est une tache (fil d'execution) du programme et s'arrete avec lui ;
  fermer la fenetre arrete le serveur Gopher. Pour qu'il soit la au
  demarrage, la ligne RUN=C:\GOPHSRV.EXE /START /MIN est ecrite dans
  CONFIG.SYS (et enlevee) par Options -> Demarrer avec OS2-Zero.

  Protocole (RFC 1436) : le client ouvre une connexion TCP (port 70),
  envoie un selecteur suivi de CR LF (pour une recherche : selecteur,
  tabulation, mots cherches) ; le serveur repond puis ferme. Un menu est
  fait de lignes "Tnom<TAB>selecteur<TAB>hote<TAB>port" terminees par un
  point seul. Types servis : 0 texte, 1 menu, 7 recherche, 5 archive,
  9 binaire, g GIF, I image, s son, d document, ; video, h page Web
  (selecteur URL:adresse : le serveur rend une petite page HTML qui y
  mene), i information, 3 erreur.

  Selecteurs : chemins depuis le dossier publie, avec des /
  ("/docs/os2zero.txt"). Les selecteurs sont confines au dossier : un
  composant vide, "." ou "..", une lettre de lecteur (:) ou une barre
  oblique inverse sont refuses (erreur 3). Un selecteur prefixe d'un
  type ("0/docs/a.txt", ancienne habitude de certains clients) est aussi
  compris.

  Menus : un dossier qui contient un fichier gophermap (ou GOPHMAP.TXT
  sur un disque FAT en 8.3) est servi d'apres lui, a la maniere de
  Gophernicus et de Bucktooth :
    - une ligne avec des tabulations est un element :
      Tnom<TAB>selecteur<TAB>hote<TAB>port ; l'hote et le port manquants
      sont ceux de ce serveur ; un selecteur relatif (sans / au debut)
      part du dossier du gophermap ; sans selecteur, le nom sert de
      selecteur relatif ; "URL:http://..." donne un lien Web (type h) ;
    - une ligne sans tabulation est du texte (element i) ;
    - # commentaire (ignore) ; * ajoute la liste du dossier et termine ;
      . seul termine le menu.
  Sans gophermap, le menu est la liste du dossier (Options -> Listes
  automatiques) : dossiers d'abord, puis fichiers avec leur taille et
  leur date ; le type vient de l'extension (TXT, PAS... 0 ; HTM h ; GIF
  g ; JPG, PNG, BMP I ; ZIP, ARJ, LZH 5 ; WAV, MP3, MID s ; PDF d...),
  sinon des premiers octets (texte ou binaire). Les noms qui commencent
  par un point et les gophermap ne sont pas montres.

  Textes : fins de ligne CR LF, point double au debut d'une ligne, point
  seul a la fin (RFC 1436) ; le texte en page de codes 850 (celui
  d'OS2-Zero) est envoye en UTF-8 (Options -> Texte en UTF-8) ; un
  fichier deja en UTF-8 passe tel quel. Les binaires partent tels quels
  jusqu'a la fermeture.

  Recherche (type 7, Options -> Recherche plein texte) : "selecteur d'un
  dossier<TAB>mots" cherche tous les mots (sans tenir compte des
  majuscules ni des accents) dans les noms et dans les textes du dossier
  et de ses sous-dossiers (600 fichiers et 256 Ko par fichier au plus) ;
  la reponse est un menu des fichiers trouves avec la ligne trouvee.
  Pour les clients du Web (curl gopher://hote/7/?mots), "selecteur?mots"
  sans tabulation est lu de la meme facon, et "/URL:..." comme "URL:...".

  Gopher+ (minimal, Options -> Gopher+) : les elements des menus portent
  un cinquieme champ "+" ; "selecteur<TAB>+" rend la donnee precedee de
  +-1 (texte et menu, termine par un point) ou +taille (binaire) ;
  "selecteur<TAB>!" rend les attributs (+INFO, +ADMIN, +VIEWS) ;
  "selecteur<TAB>$" rend un +INFO par element d'un menu.

  Fluidite : la tache du serveur attend le reseau dans bsdselect (50 ms)
  ; tout est non bloquant ; plusieurs clients a la fois (32 connexions) ;
  un fichier est lu et envoye par morceaux de 4 Ko quand la connexion
  peut recevoir ; la fenetre lit les compteurs une fois par seconde et
  passe ses commandes a la tache par une file. Aucune AnsiString : les
  deux fils n'utilisent que des chaines courtes et des tampons a eux.

  Fichiers : C:\GOPHSRV\GOPHSRV.CFG (reglages), GOPHSRV.LOG (journal) ;
  D:\GOPHSRV si C: n'est pas accessible en ecriture (CD-ROM d'OS2-Zero).
  Le dossier publie par defaut est GOPHER sur le meme lecteur
  (C:\GOPHER) ; s'il n'existe pas, un site d'exemple y est cree (page
  d'accueil en francais sur OS2-Zero, documents, liens vers d'autres
  serveurs Gopher, une image GIF et une archive ZIP).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre ; dossiers gophdata et gopher). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 70;
  MaxConn = 32;
  ReqCap = 1024;
  Chunk = 4096;
  MaxList = 256;
  Crlf = #13#10;
  HistN = 60;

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
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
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
{$ENDIF}

{ nom de fichier a zero final dans un tampon de l'appelant (les deux
  fils s'en servent : chacun a le sien, sur sa pile) }
{$IFDEF OS2PC}
Function ZL(Const S : String; Var B : TZ) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  B[Length(S)] := 0;
  ZL := LongInt(@B);
End;
{$ENDIF}

{$IFNDEF OS2PC}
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

{ taille d'un fichier ouvert (le pointeur revient au debut) }
Function PSize(H : LongInt) : LongInt;
{$IFDEF OS2PC}
Var P, Q : LongInt;
Begin
  P := 0; Q := 0;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
  Dummy := DosSetFilePtr(H, 0, 0, LongInt(@Q));
  PSize := P;
End;
{$ELSE}
Var P : LongInt;
Begin
  P := fpLSeek(H, 0, SEEK_END);
  fpLSeek(H, 0, SEEK_SET);
  PSize := P;
End;
{$ENDIF}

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

{ --- contenu d'un dossier (chaque appelant a son propre TFind) --- }

Type
  TFind = Record
    {$IFDEF OS2PC}
    H : LongInt;
    Buf : Array[0..1023] Of Byte;
    {$ELSE}
    R : SearchRec;
    {$ENDIF}
    Name : String;
    Size, Date : LongInt;   { Date : AAAAMMJJ }
    Dir : Boolean;
  End;

{$IFDEF OS2PC}
Procedure FindFill(Var F : TFind);
Var N, D : LongInt;
Begin
  F.Name := '';
  For N := 0 To F.Buf[28] - 1 Do F.Name := F.Name + Chr(F.Buf[29 + N]);
  F.Size := F.Buf[16] Or (F.Buf[17] Shl 8) Or (F.Buf[18] Shl 16) Or (F.Buf[19] Shl 24);
  F.Dir := (F.Buf[24] And $10) <> 0;
  D := F.Buf[12] Or (F.Buf[13] Shl 8);
  F.Date := ((D Shr 9) + 1980) * 10000 + ((D Shr 5) And 15) * 100 + (D And 31);
End;
{$ELSE}
Procedure FindFill(Var F : TFind);
Var Dt : DateTime;
Begin
  F.Name := F.R.Name;
  F.Size := F.R.Size;
  F.Dir := (F.R.Attr And Directory) <> 0;
  UnpackTime(F.R.Time, Dt);
  F.Date := Dt.Year * 10000 + Dt.Month * 100 + Dt.Day;
End;
{$ENDIF}

Function PFindFirst(Spec : String; Var F : TFind) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt; B : TZ;
Begin
  PFindFirst := False;
  F.H := -1; N := 1;
  If DosFindFirst(ZL(Spec, B), LongInt(@F.H), $11, LongInt(@F.Buf), 1024, LongInt(@N), 1) <> 0 Then
  Begin
    F.H := -1;
    Exit;
  End;
  FindFill(F);
  PFindFirst := True;
End;
{$ELSE}
Begin
  FindFirst(UnixName(Spec), AnyFile, F.R);
  PFindFirst := DosError = 0;
  If DosError = 0 Then FindFill(F);
End;
{$ENDIF}

Function PFindNext(Var F : TFind) : Boolean;
{$IFDEF OS2PC}
Var N : LongInt;
Begin
  PFindNext := False;
  If F.H = -1 Then Exit;
  N := 1;
  If DosFindNext(F.H, LongInt(@F.Buf), 1024, LongInt(@N)) <> 0 Then Exit;
  FindFill(F);
  PFindNext := True;
End;
{$ELSE}
Begin
  FindNext(F.R);
  PFindNext := DosError = 0;
  If DosError = 0 Then FindFill(F);
End;
{$ENDIF}

Procedure PFindClose(Var F : TFind);
Begin
  {$IFDEF OS2PC}
  If F.H <> -1 Then Dummy := DosFindClose(F.H);
  F.H := -1;
  {$ELSE}
  FindClose(F.R);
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
  If (SockBind(S, LongInt(@A), 16) <> 0) Or (SockListen(S, 8) <> 0) Then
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
  If (fpBind(S, @A, SizeOf(A)) <> 0) Or (fpListen(S, 8) <> 0) Then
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

Function NowStr : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  PNow(Y, Mo, D, H, Mi, S);
  NowStr := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S);
End;

Function DateStr(D : LongInt) : String;
Begin
  DateStr := IStr(D Div 10000) + '-' + Pad2((D Div 100) Mod 100) + '-' + Pad2(D Mod 100);
End;

Function Octets(N : LongInt) : String;
Begin
  If N < 0 Then N := 0;
  If N < 10240 Then Octets := IStr(N) + ' o'
  Else If N < 10485760 Then Octets := IStr(N Div 1024) + ' Ko'
  Else Octets := IStr(N Div 1048576) + ' Mo';
End;

Function Duree(S : LongInt) : String;
Begin
  If S < 0 Then S := 0;
  If S >= 86400 Then Duree := IStr(S Div 86400) + ' j ' + IStr((S Div 3600) Mod 24) + ' h'
  Else If S >= 3600 Then Duree := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60) + ' min'
  Else Duree := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s';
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
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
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
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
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

Function ReadFileBuf(Name : String; Var B : TBuf; Max : LongInt) : Boolean;
Var H, N : LongInt;
Begin
  ReadFileBuf := False;
  BufInit(B);
  If Not POpenRead(Name, H) Then Exit;
  Repeat
    If Not BufGrow(B, 16384) Then Break;
    N := PRead(H, @B.P^[B.Len], MinI(16384, Max - B.Len));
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
  If N > 0 Then WriteFileBuf := PWrite(H, P, N) = N Else WriteFileBuf := True;
  PClose(H);
End;

Function WriteFileStr(Name : String; Var B : TBuf) : Boolean;
Begin
  WriteFileStr := WriteFileBuf(Name, B.P, B.Len);
End;

{ ==================================================================== }
{ Page de codes 850 <-> UTF-8, comparaison sans accents                 }
{ ==================================================================== }

Const
  Cp850 : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);
  { lettre de base des lettres accentuees de la page 850 ('.' : garder) }
  FoldSrc : String[128] =
    'CUEAAAACEEEIIIAA' + 'E..OOOUUYOUO.O..' + 'AIOUNN..........' + '.....AAA........' +
    '......AA........' + '..EEEIIII.....I.' + 'O.OOOO...UUUYY..' + '................';

Var
  Fold : Array[0..255] Of Byte;

Procedure FoldInit;
Var K : LongInt;
Begin
  For K := 0 To 255 Do Fold[K] := K;
  For K := Ord('a') To Ord('z') Do Fold[K] := K - 32;
  For K := 128 To 255 Do If FoldSrc[K - 127] <> '.' Then Fold[K] := Ord(FoldSrc[K - 127]);
End;

Function FoldStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := Chr(Fold[Ord(S[K])]);
  FoldStr := S;
End;

{ un caractere de la page 850 en UTF-8 }
Procedure Utf8Put(Var B : TBuf; C : LongInt);
Var U : LongInt;
Begin
  If C < 128 Then
  Begin
    BufAddC(B, C);
    Exit;
  End;
  U := Cp850[C];
  If U < $800 Then
  Begin
    BufAddC(B, $C0 Or (U Shr 6)); BufAddC(B, $80 Or (U And 63));
  End
  Else
  Begin
    BufAddC(B, $E0 Or (U Shr 12)); BufAddC(B, $80 Or ((U Shr 6) And 63)); BufAddC(B, $80 Or (U And 63));
  End;
End;

{ 0 : ASCII seulement ; 1 : UTF-8 valide (avec des caracteres hors
  ASCII) ; 2 : autre (page 850) ; une suite coupee a la fin compte pour
  valide }
Function TextKind(P : PBytes; N : LongInt) : LongInt;
Var K, C, M, J : LongInt; Hi : Boolean;
Begin
  Hi := False;
  K := 0;
  While K < N Do
  Begin
    C := P^[K];
    If C < 128 Then Inc(K)
    Else
    Begin
      Hi := True;
      If (C And $E0) = $C0 Then M := 1
      Else If (C And $F0) = $E0 Then M := 2
      Else If (C And $F8) = $F0 Then M := 3
      Else
      Begin
        TextKind := 2;
        Exit;
      End;
      If (C = $C0) Or (C = $C1) Then
      Begin
        TextKind := 2;
        Exit;
      End;
      For J := 1 To M Do
        If K + J < N Then
          If (P^[K + J] And $C0) <> $80 Then
          Begin
            TextKind := 2;
            Exit;
          End;
      K := K + M + 1;
    End;
  End;
  If Hi Then TextKind := 1 Else TextKind := 0;
End;

{ chaine de la page 850 (ou deja en UTF-8) -> UTF-8 }
Function ToUtf8(S : String) : String;
Var B : TBuf; K : LongInt; R : String;
Begin
  If (S = '') Or (TextKind(@S[1], Length(S)) <> 2) Then
  Begin
    ToUtf8 := S;
    Exit;
  End;
  BufInit(B);
  For K := 1 To Length(S) Do Utf8Put(B, Ord(S[K]));
  R := '';
  K := 0;
  While (K < B.Len) And (Length(R) < 255) Do
  Begin
    { ne pas couper une suite UTF-8 }
    If (B.P^[K] >= $C0) And (Length(R) > 251) Then Break;
    R := R + Chr(B.P^[K]);
    Inc(K);
  End;
  BufFree(B);
  ToUtf8 := R;
End;

{ chaine UTF-8 -> page 850 ('?' pour un caractere absent) ; une chaine
  qui n'est pas en UTF-8 est rendue telle quelle }
Function From8(S : String) : String;
Var K, C, U, J : LongInt; R : String;
Begin
  If (S = '') Or (TextKind(@S[1], Length(S)) <> 1) Then
  Begin
    From8 := S;
    Exit;
  End;
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then
    Begin
      R := R + Chr(C);
      Inc(K);
    End
    Else
    Begin
      If (C And $E0) = $C0 Then
      Begin
        U := (C And 31) Shl 6;
        If K + 1 <= Length(S) Then U := U Or (Ord(S[K + 1]) And 63);
        K := K + 2;
      End
      Else If (C And $F0) = $E0 Then
      Begin
        U := (C And 15) Shl 12;
        If K + 2 <= Length(S) Then U := U Or ((Ord(S[K + 1]) And 63) Shl 6) Or (Ord(S[K + 2]) And 63);
        K := K + 3;
      End
      Else
      Begin
        U := -1;
        K := K + 4;
      End;
      C := Ord('?');
      For J := 128 To 255 Do If Cp850[J] = U Then C := J;
      R := R + Chr(C);
    End;
  End;
  From8 := R;
End;

{ ==================================================================== }
{ Etat du serveur, reglages, journal                                    }
{ ==================================================================== }

Var
  DataDir : String;
  CfgPort, CfgMaxConn, CfgIdle : LongInt;
  CfgRoot, CfgHost, CfgAdmin : String;
  CfgListing, CfgSearch, CfgPlus, CfgUtf8, CfgLog : Boolean;
  OptPort : LongInt;
  OptRoot : String;
  OptStart, OptMin, OptQuit : Boolean;
  { serveur en marche }
  SrvPort, SrvListen, SrvTid, SrvT0 : LongInt;
  SrvRun, SrvStop, NetOk : Boolean;
  SrvMsg : String;
  { journal (anneau lu par la fenetre) }
  LogRing : Array[0..199] Of String[110];
  LogSeq : LongInt;
  { statistiques }
  StConn, StRefused, StReq, StMenus, StTexts, StBins, StSearch, StErrors, StPlus, StBytes : LongInt;
  TopSel : Array[0..31] Of String[60];
  TopCnt : Array[0..31] Of LongInt;
  HistReq, HistOut, HistConn : Array[0..HistN - 1] Of LongInt;
  HistPos, SecReq, SecOut, LastHouse : LongInt;
  { file des commandes de la fenetre vers la tache du serveur }
  QOp, QArg : Array[0..15] Of LongInt;
  QHead, QTail : LongInt;

Const
  qKick = 1; qKickAll = 2;

Function RootDir : String;
Begin
  If OptRoot <> '' Then RootDir := OptRoot Else RootDir := CfgRoot;
End;

Procedure PickDir;
Var T : String; H : LongInt;
Begin
  T := PEnv('GOPHSRV_DIR');
  If T <> '' Then DataDir := T
  Else
  Begin
    {$IFDEF OS2PC}
    DataDir := 'C:\GOPHSRV';
    If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
    If POpenWrite(DataDir + '\GOPHSRV.TMP', False, H) Then
    Begin
      PClose(H);
      Dummy := Ord(PDelete(DataDir + '\GOPHSRV.TMP'));
    End
    Else DataDir := 'D:\GOPHSRV';
    {$ELSE}
    DataDir := 'gophdata';
    H := 0;
    {$ENDIF}
  End;
  If Not PIsDir(DataDir) Then Dummy := Ord(PMkDir(DataDir));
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
  WriteLn(L);
  Flush(Output);
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Then Exit;
  If POpenWrite(DataDir + '\GOPHSRV.LOG', True, H) Then
  Begin
    L := L + Crlf;
    Dummy := PWrite(H, @L[1], Length(L));
    PClose(H);
  End;
End;

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgMaxConn := MaxConn; CfgIdle := 60;
  {$IFDEF OS2PC}
  CfgRoot := Copy(DataDir, 1, 2) + '\GOPHER';
  {$ELSE}
  CfgRoot := 'gopher';
  {$ENDIF}
  CfgHost := ''; CfgAdmin := 'Administrateur du serveur Gopher d''OS2-Zero';
  CfgListing := True; CfgSearch := True; CfgPlus := True; CfgUtf8 := True; CfgLog := True;
End;

Procedure CfgLoad;
Var B : TBuf; K, P : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  If Not ReadFileBuf(DataDir + '\GOPHSRV.CFG', B, 65536) Then Exit;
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
        Else If Key = 'ROOT' Then
        Begin
          If V <> '' Then CfgRoot := V;
        End
        Else If Key = 'HOST' Then CfgHost := Copy(V, 1, 64)
        Else If Key = 'ADMIN' Then CfgAdmin := Copy(V, 1, 100)
        Else If Key = 'MAXCONNECTIONS' Then CfgMaxConn := SVal(V, MaxConn)
        Else If Key = 'IDLESECONDS' Then CfgIdle := SVal(V, 60)
        Else If Key = 'LISTING' Then CfgListing := V <> '0'
        Else If Key = 'SEARCH' Then CfgSearch := V <> '0'
        Else If Key = 'GOPHERPLUS' Then CfgPlus := V <> '0'
        Else If Key = 'UTF8' Then CfgUtf8 := V <> '0'
        Else If Key = 'LOG' Then CfgLog := V <> '0';
      End;
      L := '';
    End
    Else If (B.P^[K] <> 13) And (Length(L) < 250) Then L := L + Chr(B.P^[K]);
  BufFree(B);
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If (CfgMaxConn < 1) Or (CfgMaxConn > MaxConn) Then CfgMaxConn := MaxConn;
  If (CfgIdle < 10) Or (CfgIdle > 3600) Then CfgIdle := 60;
  While (Length(CfgRoot) > 3) And ((CfgRoot[Length(CfgRoot)] = '\') Or (CfgRoot[Length(CfgRoot)] = '/')) Do
    Delete(CfgRoot, Length(CfgRoot), 1);
End;

Function CfgSave : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufAdd(B, '; Serveur Gopher d''OS2-Zero (GOPHSRV)' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'Root=' + CfgRoot + Crlf);
  BufAdd(B, 'Host=' + CfgHost + Crlf);
  BufAdd(B, 'Admin=' + CfgAdmin + Crlf);
  BufAdd(B, 'MaxConnections=' + IStr(CfgMaxConn) + Crlf);
  BufAdd(B, 'IdleSeconds=' + IStr(CfgIdle) + Crlf);
  BufAdd(B, 'Listing=' + IStr(Ord(CfgListing)) + Crlf);
  BufAdd(B, 'Search=' + IStr(Ord(CfgSearch)) + Crlf);
  BufAdd(B, 'GopherPlus=' + IStr(Ord(CfgPlus)) + Crlf);
  BufAdd(B, 'Utf8=' + IStr(Ord(CfgUtf8)) + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  CfgSave := WriteFileStr(DataDir + '\GOPHSRV.CFG', B);
  BufFree(B);
End;

{ selecteur le plus demande : compte (tache du serveur) }
Procedure TopAdd(S : String);
Var K, Lo : LongInt;
Begin
  S := Copy(S, 1, 60);
  For K := 0 To 31 Do
    If (TopCnt[K] > 0) And (TopSel[K] = S) Then
    Begin
      Inc(TopCnt[K]);
      Exit;
    End;
  Lo := 0;
  For K := 1 To 31 Do If TopCnt[K] < TopCnt[Lo] Then Lo := K;
  TopSel[Lo] := S;
  TopCnt[Lo] := 1;
End;

Procedure StatsReset;
Var K : LongInt;
Begin
  StConn := 0; StRefused := 0; StReq := 0; StMenus := 0; StTexts := 0; StBins := 0; StSearch := 0; StErrors := 0;
  StPlus := 0; StBytes := 0;
  For K := 0 To 31 Do
  Begin
    TopSel[K] := ''; TopCnt[K] := 0;
  End;
  For K := 0 To HistN - 1 Do
  Begin
    HistReq[K] := 0; HistOut[K] := 0; HistConn[K] := 0;
  End;
  SecReq := 0; SecOut := 0;
End;

{ ==================================================================== }
{ Selecteurs, types, menus                                              }
{ ==================================================================== }

Function TypeName(T : Char) : String;
Begin
  Case T Of
    '0' : TypeName := 'texte';
    '1' : TypeName := 'menu';
    '2' : TypeName := 'annuaire CSO';
    '3' : TypeName := 'erreur';
    '4' : TypeName := 'BinHex';
    '5' : TypeName := 'archive';
    '6' : TypeName := 'uuencode';
    '7' : TypeName := 'recherche';
    '8' : TypeName := 'Telnet';
    '9' : TypeName := 'binaire';
    'g' : TypeName := 'image GIF';
    'I' : TypeName := 'image';
    's' : TypeName := 'son';
    'd' : TypeName := 'document';
    ';' : TypeName := 'vid'#130'o';
    'h' : TypeName := 'page Web';
    'i' : TypeName := 'information';
    'T' : TypeName := 'tn3270';
    'p' : TypeName := 'image PNG';
  Else
    TypeName := 'type ' + T;
  End;
End;

Function ExtOf(Nm : String) : String;
Var K : LongInt;
Begin
  ExtOf := '';
  For K := Length(Nm) DownTo 1 Do
  Begin
    If (Nm[K] = '/') Or (Nm[K] = '\') Then Exit;
    If Nm[K] = '.' Then
    Begin
      ExtOf := UpStr(Copy(Nm, K + 1, 10));
      Exit;
    End;
  End;
End;

Function InList(E, L : String) : Boolean;
Begin
  InList := (E <> '') And (Pos(' ' + E + ' ', ' ' + L + ' ') > 0);
End;

{ type Gopher d'un fichier : extension, sinon premiers octets }
Function FileType(Path : String) : Char;
Var E : String; H, N, K, Ctl : LongInt; B : Array[0..511] Of Byte; T : Char;
Begin
  E := ExtOf(Path);
  If InList(E, 'TXT MD ME NFO ASC LOG INI CFG CMD BAT PAS PP INC C H CPP HPP BAS FOR F77 ASM CSV PY SH REXX ' +
               'LST DIZ 1ST TEXT GPH CSS JS JSON XML MAK DEF RC TEX DIF SQL ADA MOD COB RS GO JAVA PL TCL TSV') Then
    T := '0'
  Else If InList(E, 'HTM HTML XHTML SHTML') Then T := 'h'
  Else If E = 'GIF' Then T := 'g'
  Else If InList(E, 'JPG JPEG PNG BMP PCX TIF TIFF ICO PPM PGM PBM TGA WEBP') Then T := 'I'
  Else If InList(E, 'WAV MP3 MID MIDI VOC OGG FLAC AU AIF AIFF MOD XM S3M') Then T := 's'
  Else If InList(E, 'PDF PS DOC DOCX RTF ODT XLS XLSX ODS PPT PPTX DVI') Then T := 'd'
  Else If InList(E, 'ZIP ARJ LZH ZOO ARC PAK 7Z RAR TAR GZ TGZ BZ2 XZ Z LHA CAB') Then T := '5'
  Else If InList(E, 'MP4 AVI MPG MPEG MKV MOV WEBM FLI FLC') Then T := ';'
  Else If E = 'HQX' Then T := '4'
  Else If InList(E, 'UUE UU') Then T := '6'
  Else If InList(E, 'EXE DLL COM SYS BIN ISO IMG IFS DRV OBJ LIB O A SO') Then T := '9'
  Else
  Begin
    { regarder les premiers octets }
    T := '9';
    If POpenRead(Path, H) Then
    Begin
      N := PRead(H, @B, 512);
      PClose(H);
      Ctl := 0;
      If N >= 0 Then
      Begin
        For K := 0 To N - 1 Do
          If (B[K] = 0) Or ((B[K] < 32) And (B[K] <> 9) And (B[K] <> 10) And (B[K] <> 13) And (B[K] <> 12) And
             (B[K] <> 26)) Then Inc(Ctl);
        If Ctl = 0 Then T := '0';
      End;
    End;
  End;
  FileType := T;
End;

Function MimeOf(T : Char; Path : String) : String;
Var E : String;
Begin
  E := ExtOf(Path);
  Case T Of
    '0' : MimeOf := 'text/plain';
    '1', '7' : MimeOf := 'application/gopher-menu';
    'g' : MimeOf := 'image/gif';
    'I' :
      If E = 'PNG' Then MimeOf := 'image/png'
      Else If E = 'BMP' Then MimeOf := 'image/bmp'
      Else MimeOf := 'image/jpeg';
    'h' : MimeOf := 'text/html';
    '5' : If E = 'ZIP' Then MimeOf := 'application/zip' Else MimeOf := 'application/octet-stream';
    's' :
      If E = 'MP3' Then MimeOf := 'audio/mpeg'
      Else If E = 'WAV' Then MimeOf := 'audio/x-wav'
      Else MimeOf := 'audio/basic';
    'd' : If E = 'PDF' Then MimeOf := 'application/pdf' Else MimeOf := 'application/octet-stream';
  Else
    MimeOf := 'application/octet-stream';
  End;
End;

{ nom a ne pas montrer dans une liste (fichiers caches et gophermap) }
Function Hidden(Nm : String) : Boolean;
Var U : String;
Begin
  U := UpStr(Nm);
  Hidden := (Nm = '') Or (Nm[1] = '.') Or (U = 'GOPHERMAP') Or (U = 'GOPHMAP.TXT');
End;

Function JoinSel(DirSel, Rel : String) : String;
Begin
  If (DirSel = '') Or (DirSel[Length(DirSel)] <> '/') Then DirSel := DirSel + '/';
  While (Rel <> '') And (Rel[1] = '/') Do Delete(Rel, 1, 1);
  JoinSel := DirSel + Rel;
End;

Function ParentSel(Sel : String) : String;
Begin
  While (Length(Sel) > 1) And (Sel[Length(Sel)] = '/') Do Delete(Sel, Length(Sel), 1);
  While (Length(Sel) > 1) And (Sel[Length(Sel)] <> '/') Do Delete(Sel, Length(Sel), 1);
  If Sel = '' Then Sel := '/';
  ParentSel := Sel;
End;

{ selecteur -> chemin dans le dossier publie ; Canon : forme propre du
  selecteur ("/docs/a.txt") ; False : selecteur refuse (sortie du
  dossier, lecteur, caracteres interdits) }
Function SelPath(Root, Sel : String; Var Path, Canon : String) : Boolean;
Var K : LongInt; C : String; Ch : Char;
Begin
  SelPath := False;
  Path := Root; Canon := '';
  If Length(Sel) > 200 Then Exit;
  { ancienne habitude : type devant le selecteur ("0/docs/a.txt") }
  If (Length(Sel) >= 2) And (Sel[1] <> '/') And (Sel[2] = '/') And (Pos(Sel[1], '0123456789ghIsdp;') > 0) Then
    Delete(Sel, 1, 1);
  Sel := Sel + '/';
  C := '';
  For K := 1 To Length(Sel) Do
  Begin
    Ch := Sel[K];
    If Ch = '/' Then
    Begin
      If C <> '' Then
      Begin
        If (C = '.') Or (C = '..') Then Exit;
        {$IFDEF OS2PC}
        Path := Path + '\' + C;
        {$ELSE}
        Path := Path + '/' + C;
        {$ENDIF}
        Canon := Canon + '/' + C;
        C := '';
      End;
    End
    Else
    Begin
      If (Ord(Ch) < 32) Or (Ch = '\') Or (Ch = ':') Or (Ch = '*') Or (Ch = '?') Or (Ch = '"') Or (Ch = '<') Or
         (Ch = '>') Or (Ch = '|') Then Exit;
      C := C + Ch;
    End;
  End;
  If Canon = '' Then Canon := '/';
  If Length(Path) > 250 Then Exit;
  SelPath := True;
End;

Function PathJoin(Dir, Nm : String) : String;
Begin
  {$IFDEF OS2PC}
  PathJoin := Dir + '\' + Nm;
  {$ELSE}
  PathJoin := Dir + '/' + Nm;
  {$ENDIF}
End;

{ fichier gophermap d'un dossier ('' : aucun) }
Function MapFile(Dir : String) : String;
Begin
  MapFile := '';
  If PKind(PathJoin(Dir, 'gophermap')) = 1 Then MapFile := PathJoin(Dir, 'gophermap')
  Else If PKind(PathJoin(Dir, 'GOPHMAP.TXT')) = 1 Then MapFile := PathJoin(Dir, 'GOPHMAP.TXT');
End;

{ --- ecriture d'un menu --- }

Type
  TMenuCtx = Record
    Host : String[64];
    Port : LongInt;
    Plus, Utf : Boolean;
    Count : LongInt;
  End;

Procedure MLine(Var B : TBuf; Var M : TMenuCtx; T : Char; Disp, Sel, Host : String; Port : LongInt);
Begin
  If M.Utf Then Disp := ToUtf8(Disp);
  BufAddC(B, Ord(T));
  BufAdd(B, Disp); BufAddC(B, 9);
  BufAdd(B, Sel); BufAddC(B, 9);
  BufAdd(B, Host); BufAddC(B, 9);
  BufAdd(B, IStr(Port));
  If M.Plus And (T <> 'i') And (T <> '3') Then BufAdd(B, #9'+');
  BufAdd(B, Crlf);
  Inc(M.Count);
End;

Procedure MInfo(Var B : TBuf; Var M : TMenuCtx; S : String);
Begin
  MLine(B, M, 'i', S, 'fake', '(NULL)', 0);
End;

Procedure MErr(Var B : TBuf; Var M : TMenuCtx; S : String);
Begin
  MLine(B, M, '3', S, 'fake', '(NULL)', 0);
End;

Type
  TEnt = Record
    Nm : String[100];
    Sz, Dt : LongInt;
    Dir : Boolean;
  End;
  TEnts = Array[0..MaxList - 1] Of TEnt;
  PEnts = ^TEnts;

Function EntLess(Var A, B : TEnt) : Boolean;
Begin
  If A.Dir <> B.Dir Then EntLess := A.Dir
  Else EntLess := FoldStr(A.Nm) < FoldStr(B.Nm);
End;

{ entrees d'un dossier, triees (dossiers d'abord) ; rend leur nombre }
Function ReadDir(Dir : String; E : PEnts) : LongInt;
Var F : TFind; N, K, J : LongInt; T : TEnt; Ok : Boolean;
Begin
  N := 0;
  Ok := PFindFirst(PathJoin(Dir, '*'), F);
  While Ok Do
  Begin
    If (F.Name <> '.') And (F.Name <> '..') And Not Hidden(F.Name) And (Length(F.Name) <= 100) And (N < MaxList) Then
    Begin
      E^[N].Nm := F.Name; E^[N].Sz := F.Size; E^[N].Dt := F.Date; E^[N].Dir := F.Dir;
      Inc(N);
    End;
    Ok := PFindNext(F);
  End;
  PFindClose(F);
  For K := 1 To N - 1 Do
  Begin
    T := E^[K];
    J := K - 1;
    While (J >= 0) And EntLess(T, E^[J]) Do
    Begin
      E^[J + 1] := E^[J];
      Dec(J);
    End;
    E^[J + 1] := T;
  End;
  ReadDir := N;
End;

{ menu fait de la liste d'un dossier }
Procedure ListDir(Var B : TBuf; Var M : TMenuCtx; Dir, DirSel : String; Parent : Boolean);
Var E : PEnts; N, K : LongInt; D : String;
Begin
  GetMem(E, SizeOf(TEnts));
  If E = Nil Then Exit;
  N := ReadDir(Dir, E);
  If Parent And (DirSel <> '/') Then MLine(B, M, '1', '.. (dossier parent)', ParentSel(DirSel), M.Host, M.Port);
  For K := 0 To N - 1 Do
    If E^[K].Dir Then MLine(B, M, '1', E^[K].Nm + '/', JoinSel(DirSel, E^[K].Nm), M.Host, M.Port)
    Else
    Begin
      If Length(E^[K].Nm) < 28 Then D := PadR(E^[K].Nm, 28) Else D := E^[K].Nm + ' ';
      D := D + PadL(Octets(E^[K].Sz), 8) + ' ' + DateStr(E^[K].Dt);
      MLine(B, M, FileType(PathJoin(Dir, E^[K].Nm)), D, JoinSel(DirSel, E^[K].Nm), M.Host, M.Port);
    End;
  If N = 0 Then MInfo(B, M, '(dossier vide)');
  FreeMem(E, SizeOf(TEnts));
End;

{ menu d'un dossier d'apres son gophermap (Gophernicus, Bucktooth) }
Procedure MapDir(Var B : TBuf; Var M : TMenuCtx; Dir, DirSel, MapF : String);
Var Src : TBuf; K, P, Port : LongInt; L, Disp, Rest, Sel, Host, PortS : String; T : Char; Stop : Boolean;

  Function Cut(Var S : String) : String;
  Var Q : LongInt;
  Begin
    Q := Pos(#9, S);
    If Q = 0 Then
    Begin
      Cut := S;
      S := '';
    End
    Else
    Begin
      Cut := Copy(S, 1, Q - 1);
      S := Copy(S, Q + 1, 255);
    End;
  End;

Begin
  If Not ReadFileBuf(MapF, Src, 65536) Then
  Begin
    MErr(B, M, 'gophermap illisible');
    Exit;
  End;
  L := ''; Stop := False;
  For K := 0 To Src.Len Do
  Begin
    If Stop Then Break;
    If (K = Src.Len) Or (Src.P^[K] = 10) Then
    Begin
      If (K = Src.Len) And (L = '') Then Break;
      If L = '.' Then Stop := True
      Else If L = '*' Then
      Begin
        ListDir(B, M, Dir, DirSel, False);
        Stop := True;
      End
      Else If Not ((L <> '') And (L[1] = '#')) Then
      Begin
        P := Pos(#9, L);
        If P = 0 Then MInfo(B, M, L)
        Else
        Begin
          T := L[1];
          If P = 1 Then
          Begin
            T := 'i'; Disp := '';
          End
          Else Disp := Copy(L, 2, P - 2);
          Rest := Copy(L, P + 1, 255);
          Sel := Cut(Rest); Host := Trim(Cut(Rest)); PortS := Trim(Cut(Rest));
          If (T = 'i') Or (T = '3') Then MLine(B, M, T, Disp, 'fake', '(NULL)', 0)
          Else
          Begin
            If Sel = '' Then Sel := Disp;
            If Host = '' Then
            Begin
              Host := M.Host;
              Port := SVal(PortS, M.Port);
              If (Copy(Sel, 1, 4) <> 'URL:') And ((Sel = '') Or (Sel[1] <> '/')) Then Sel := JoinSel(DirSel, Sel);
            End
            Else Port := SVal(PortS, 70);
            MLine(B, M, T, Disp, Sel, Host, Port);
          End;
        End;
      End;
      L := '';
    End
    Else If (Src.P^[K] <> 13) And (Length(L) < 255) Then L := L + Chr(Src.P^[K]);
  End;
  BufFree(Src);
End;

{ menu d'un dossier (sans le point final) }
Procedure DirMenu(Var B : TBuf; Var M : TMenuCtx; Dir, DirSel : String);
Var F : String;
Begin
  F := MapFile(Dir);
  If F <> '' Then MapDir(B, M, Dir, DirSel, F)
  Else If CfgListing Then
  Begin
    MInfo(B, M, 'Contenu de ' + DirSel);
    MInfo(B, M, '');
    ListDir(B, M, Dir, DirSel, True);
  End
  Else MErr(B, M, 'Ce dossier n''a pas de gophermap (listes automatiques d'#130'sactiv'#130'es).');
End;

{ --- recherche plein texte (type 7) --- }

{ position de W (deja replie) dans P^[0..N-1] replie ; -1 : absent }
Function FindIn(P : PBytes; N : LongInt; W : String) : LongInt;
Var K, J, L : LongInt; Ok : Boolean;
Begin
  FindIn := -1;
  L := Length(W);
  If L = 0 Then
  Begin
    FindIn := 0;
    Exit;
  End;
  For K := 0 To N - L Do
    If Fold[P^[K]] = Ord(W[1]) Then
    Begin
      Ok := True;
      J := 2;
      While Ok And (J <= L) Do
      Begin
        If Fold[P^[K + J - 1]] <> Ord(W[J]) Then Ok := False;
        Inc(J);
      End;
      If Ok Then
      Begin
        FindIn := K;
        Exit;
      End;
    End;
End;

{ ligne du texte autour de la position At }
Function LineAt(P : PBytes; N, At : LongInt) : String;
Var A, Z_ : LongInt; S : String;
Begin
  A := At;
  While (A > 0) And (P^[A - 1] <> 10) And (At - A < 30) Do Dec(A);
  Z_ := At;
  While (Z_ < N) And (P^[Z_] <> 10) And (P^[Z_] <> 13) And (Z_ - A < 66) Do Inc(Z_);
  S := '';
  While A < Z_ Do
  Begin
    If P^[A] = 9 Then S := S + ' ' Else If P^[A] >= 32 Then S := S + Chr(P^[A]);
    Inc(A);
  End;
  LineAt := Trim(S);
End;

Type
  TQ = Record
    Path : String;
    Sel : String[200];
  End;
  TQs = Array[0..63] Of TQ;
  PQs = ^TQs;

Procedure SearchSite(Var B : TBuf; Var M : TMenuCtx; Dir, DirSel, Query : String);
Var W : Array[0..7] Of String[40]; NW, K, J, QH, QT, Hits, Scanned, Pos0 : LongInt; Q : PQs; E : PEnts;
    N : LongInt; S, CurDir, CurSel, P, Snip, Orig : String; T : Char; Ok, NameOk : Boolean; Tx : TBuf;
Begin
  Orig := From8(Trim(Query));
  Query := FoldStr(Orig);
  NW := 0; S := '';
  For K := 1 To Length(Query) + 1 Do
    If (K > Length(Query)) Or (Query[K] = ' ') Then
    Begin
      If (S <> '') And (NW < 8) Then
      Begin
        W[NW] := Copy(S, 1, 40);
        Inc(NW);
      End;
      S := '';
    End
    Else S := S + Query[K];
  MInfo(B, M, 'Recherche de '#174 + Copy(Orig, 1, 60) + #175' dans ' + DirSel);
  MInfo(B, M, '');
  If NW = 0 Then
  Begin
    MErr(B, M, 'Aucun mot '#133' chercher.');
    Exit;
  End;
  GetMem(Q, SizeOf(TQs));
  GetMem(E, SizeOf(TEnts));
  If (Q = Nil) Or (E = Nil) Then Exit;
  QH := 0; QT := 1; Q^[0].Path := Dir; Q^[0].Sel := DirSel;
  Hits := 0; Scanned := 0;
  While (QH < QT) And (Scanned < 600) And (Hits < 60) Do
  Begin
    CurDir := Q^[QH].Path; CurSel := Q^[QH].Sel;
    Inc(QH);
    N := ReadDir(CurDir, E);
    For K := 0 To N - 1 Do
    Begin
      If (Scanned >= 600) Or (Hits >= 60) Then Break;
      P := PathJoin(CurDir, E^[K].Nm);
      If E^[K].Dir Then
      Begin
        If (QT < 64) And (Length(P) < 240) Then
        Begin
          Q^[QT].Path := P; Q^[QT].Sel := Copy(JoinSel(CurSel, E^[K].Nm), 1, 200);
          Inc(QT);
        End;
      End
      Else
      Begin
        Inc(Scanned);
        S := FoldStr(E^[K].Nm);
        NameOk := True;
        For J := 0 To NW - 1 Do If Pos(W[J], S) = 0 Then NameOk := False;
        T := FileType(P);
        Ok := NameOk; Snip := '';
        If (Not Ok) And (T = '0') And (E^[K].Sz <= 262144) Then
          If ReadFileBuf(P, Tx, 262144) Then
          Begin
            Ok := True; Pos0 := -1;
            For J := 0 To NW - 1 Do
              If Ok Then
              Begin
                If J = 0 Then
                Begin
                  Pos0 := FindIn(Tx.P, Tx.Len, W[J]);
                  If Pos0 < 0 Then Ok := False;
                End
                Else If FindIn(Tx.P, Tx.Len, W[J]) < 0 Then Ok := False;
              End;
            If Ok And (Pos0 >= 0) Then Snip := LineAt(Tx.P, Tx.Len, Pos0);
            BufFree(Tx);
          End;
        If Ok Then
        Begin
          Inc(Hits);
          MLine(B, M, T, Copy(JoinSel(CurSel, E^[K].Nm), 2, 200), JoinSel(CurSel, E^[K].Nm), M.Host, M.Port);
          If Snip <> '' Then MInfo(B, M, '    ' + Snip);
        End;
      End;
    End;
  End;
  FreeMem(E, SizeOf(TEnts));
  FreeMem(Q, SizeOf(TQs));
  MInfo(B, M, '');
  MInfo(B, M, IStr(Hits) + ' fichier(s) trouv'#130'(s) parmi ' + IStr(Scanned) + ' examin'#130'(s).');
  MLine(B, M, '1', 'Retour '#133' ' + DirSel, DirSel, M.Host, M.Port);
End;

{ ==================================================================== }
{ Site d'exemple (cree au premier demarrage, ou par Site -> Recreer le  }
{ site d'exemple) : textes en page de codes 850, comme les fichiers     }
{ d'OS2-Zero ; ils partent en UTF-8.                                    }
{ ==================================================================== }

Const
  SmpGif : Array[0..296] Of Byte = (
    $47, $49, $46, $38, $37, $61, $20, $00, $20, $00, $82, $00, $00, $C0, $C0, $C0, $00, $00, $80, $FF, $FF,
    $FF, $00, $80, $00, $FF, $FF, $00, $80, $00, $00, $00, $00, $00, $00, $80, $80, $2C, $00, $00, $00, $00,
    $20, $00, $20, $00, $40, $08, $F6, $00, $01, $08, $1C, $48, $B0, $A0, $C1, $83, $05, $0D, $04, $08, $30,
    $A0, $A1, $C3, $87, $0D, $09, $48, $9C, $48, $51, $E2, $42, $03, $02, $15, $06, $28, $C0, $91, $A3, $80,
    $8F, $1D, $0B, $7C, $1C, $F9, $F1, $80, $49, $93, $17, $33, $2E, $0C, $C9, $B2, $E3, $C9, $97, $30, $53,
    $02, $D0, $08, $B1, $E6, $80, $8A, $38, $09, $C8, $A4, $F9, $70, $E4, $C3, $9C, $15, $77, $AE, $0C, $49,
    $B2, $68, $D1, $98, $01, $30, $CE, $5C, $C8, $B4, $A9, $D3, $A7, $50, $93, $AA, $8C, $4A, $B5, $AA, $52,
    $9E, $36, $1D, $02, $A5, $28, $94, $61, $4F, $A3, $60, $83, $4A, $5D, $EA, $D5, $A1, $4F, $AD, $5B, $2D,
    $8E, $D5, $C8, $72, $64, $C8, $97, $23, $91, $5E, $1D, $DA, $11, $2C, $58, $B9, $53, $5B, $B6, $84, $C9,
    $F7, $C0, $4E, $03, $80, $03, $0B, $1E, $4C, $B8, $F0, $55, $C3, $88, $13, $03, $9E, $5A, $B5, $B1, $D3,
    $B9, $65, $B3, $DE, $4C, $AB, $73, $ED, $42, $C9, $68, $D3, $76, $85, $68, $D7, $A8, $58, $C8, $9C, $3B,
    $93, $FC, $3C, $35, $B4, $80, $9F, $94, $37, $7F, $3D, $6D, $D6, $33, $57, $CB, $1B, $89, $82, $AC, $6B,
    $14, $2F, $D9, $B6, $B3, $39, $C2, $2D, $F9, $B2, $2B, $6E, $D1, $BC, $4F, $FA, $D6, $FB, $B6, $6F, $6F,
    $D8, $C4, $8B, $1B, $47, $89, $3C, $B9, $EE, $E5, $CC, $21, $3B, $9E, $3E, $16, $A1, $F5, $EB, $04, $03,
    $02, $00, $3B);
  SmpZip : Array[0..217] Of Byte = (
    $50, $4B, $03, $04, $14, $00, $00, $00, $08, $00, $00, $60, $97, $5D, $E5, $5D, $BC, $2B, $60, $00, $00,
    $00, $6D, $00, $00, $00, $0C, $00, $00, $00, $4C, $49, $53, $45, $5A, $4D, $4F, $49, $2E, $54, $58, $54,
    $73, $2C, $4A, $CE, $C8, $2C, $4B, $55, $48, $51, $4F, $AD, $48, $CD, $2D, $C8, $01, $B2, $4A, $15, $8A,
    $53, $8B, $CA, $52, $4B, $8B, $14, $DC, $F3, $0B, $32, $52, $8B, $80, $72, $FE, $C1, $46, $BA, $51, $A9,
    $45, $F9, $7A, $BC, $5C, $CE, $A9, $0A, $69, $99, $40, $3D, $40, $F1, $D4, $E2, $12, $B0, $D2, $4C, $85,
    $C4, $B2, $D4, $64, $05, $A0, $DE, $92, $CA, $82, $54, $05, $53, $05, $8D, $44, $88, $A9, $9A, $0A, $05,
    $89, $40, $53, $FC, $03, $3C, $82, $83, $C2, $80, $7A, $01, $50, $4B, $01, $02, $14, $03, $14, $00, $00,
    $00, $08, $00, $00, $60, $97, $5D, $E5, $5D, $BC, $2B, $60, $00, $00, $00, $6D, $00, $00, $00, $0C, $00,
    $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $80, $01, $00, $00, $00, $00, $4C, $49, $53, $45, $5A,
    $4D, $4F, $49, $2E, $54, $58, $54, $50, $4B, $05, $06, $00, $00, $00, $00, $01, $00, $01, $00, $3A, $00,
    $00, $00, $8A, $00, $00, $00, $00, $00);

Procedure SL(Var B : TBuf; S : String);
Begin
  BufAdd(B, S);
  BufAdd(B, Crlf);
End;

Function SmpWrite(Name : String; Var B : TBuf) : Boolean;
Begin
  SmpWrite := WriteFileStr(Name, B);
  BufFree(B);
End;

{ nom du gophermap a ecrire : gophermap, ou GOPHMAP.TXT si le disque
  n'accepte que les noms 8.3 }
Function MapWrite(Dir : String; Var B : TBuf) : Boolean;
Var Ok : Boolean;
Begin
  Ok := WriteFileBuf(PathJoin(Dir, 'gophermap'), B.P, B.Len);
  If Not Ok Then Ok := WriteFileBuf(PathJoin(Dir, 'GOPHMAP.TXT'), B.P, B.Len);
  BufFree(B);
  MapWrite := Ok;
End;

Function CreateSample(Root : String) : Boolean;
Var B : TBuf; Ok : Boolean; D : String;
Begin
  CreateSample := False;
  If Not PIsDir(Root) Then Dummy := Ord(PMkDir(Root));
  If Not PIsDir(Root) Then Exit;
  { page d'accueil }
  BufInit(B);
  SL(B, '# Page d''accueil du serveur Gopher d''OS2-Zero (fichier gophermap).');
  SL(B, '# Une ligne sans tabulation est du texte ; une ligne avec des');
  SL(B, '# tabulations est un lien : Tnom<TAB>selecteur<TAB>hote<TAB>port.');
  SL(B, '+------------------------------------------------------------+');
  SL(B, '|            Serveur Gopher d''OS2-Zero                       |');
  SL(B, '|   un syst'#138'me compatible OS/2 Warp, '#130'crit en Pascal         |');
  SL(B, '+------------------------------------------------------------+');
  SL(B, '');
  SL(B, 'Bienvenue ! Ce serveur Gopher tourne sur OS2-Zero : il n''existe');
  SL(B, 'que tant que le programme GOPHSRV.EXE est charg'#130'.');
  SL(B, '');
  SL(B, '1Documents sur OS2-Zero'#9'docs');
  SL(B, '0Lisez-moi : comment ce site est fait'#9'LISEZMOI.TXT');
  SL(B, '1Images et fichiers'#9'fichiers');
  SL(B, '1Liens vers d''autres serveurs Gopher'#9'liens');
  SL(B, '7Rechercher dans ce site'#9'/');
  SL(B, '');
  SL(B, 'hSite Web d''OS2-Zero'#9'URL:https://www.gladir.com/os2-0');
  SL(B, 'hD'#130'p'#147't GitHub d''OS2-Zero'#9'URL:https://github.com/gladir/OS2-0');
  SL(B, '');
  SL(B, 'Modifiez cette page dans le Serveur Gopher (Site -> Editeur de');
  SL(B, 'gophermap) ou dans le Bloc-notes : c''est le fichier gophermap');
  SL(B, 'du dossier publi'#130'.');
  Ok := MapWrite(Root, B);
  { lisez-moi }
  BufInit(B);
  SL(B, 'LISEZMOI - le site Gopher d''exemple d''OS2-Zero');
  SL(B, '==============================================');
  SL(B, '');
  SL(B, 'Ce site est le dossier publi'#130' par le Serveur Gopher (GOPHSRV) :');
  SL(B, RootDir + ' par d'#130'faut. Chaque dossier devient un menu Gopher.');
  SL(B, '');
  SL(B, 'Un dossier qui contient un fichier "gophermap" est servi d''apr'#138's');
  SL(B, 'lui (fa'#135'on Gophernicus et Bucktooth) :');
  SL(B, '');
  SL(B, '  - une ligne sans tabulation est du texte (type i) ;');
  SL(B, '  - une ligne avec des tabulations est un lien :');
  SL(B, '      Tnom<TAB>s'#130'lecteur<TAB>h'#147'te<TAB>port');
  SL(B, '    T est le type : 0 texte, 1 menu, 7 recherche, 9 binaire,');
  SL(B, '    5 archive, g image GIF, I image, s son, h page Web ;');
  SL(B, '    sans h'#147'te ni port, ce serveur ; un s'#130'lecteur sans / au');
  SL(B, '    d'#130'but part du dossier du gophermap ;');
  SL(B, '  - "URL:https://..." comme s'#130'lecteur donne un lien Web (h) ;');
  SL(B, '  - # commence un commentaire, * ajoute la liste du dossier,');
  SL(B, '    un point seul termine le menu.');
  SL(B, '');
  SL(B, 'Un dossier sans gophermap est montr'#130' tel quel : sous-dossiers,');
  SL(B, 'puis fichiers avec leur taille et leur date ; le type vient de');
  SL(B, 'l''extension (TXT 0, GIF g, JPG I, ZIP 5, EXE 9...).');
  SL(B, '');
  SL(B, 'Les textes sont '#130'crits dans la page de codes 850 d''OS2-Zero et');
  SL(B, 'partent en UTF-8 ; la recherche (type 7) trouve les mots dans les');
  SL(B, 'noms et dans les textes, sans tenir compte des accents.');
  Ok := SmpWrite(PathJoin(Root, 'LISEZMOI.TXT'), B) And Ok;
  { documents }
  D := PathJoin(Root, 'docs');
  If Not PIsDir(D) Then Dummy := Ord(PMkDir(D));
  BufInit(B);
  SL(B, 'Documents sur OS2-Zero');
  SL(B, '======================');
  SL(B, 'Les fichiers de ce dossier (liste automatique, apr'#138's le symbole *) :');
  SL(B, '');
  SL(B, '*');
  Ok := MapWrite(D, B) And Ok;
  BufInit(B);
  SL(B, 'OS2-Zero');
  SL(B, '========');
  SL(B, '');
  SL(B, 'OS2-Zero est un syst'#138'me d''exploitation compatible OS/2 (Warp 3,');
  SL(B, 'avec des apports de Warp 4) '#130'crit enti'#138'rement en Pascal : amorce,');
  SL(B, 'chargeur, noyau 32 bits, biblioth'#138'ques du syst'#138'me (DOSCALLS,');
  SL(B, 'PMWIN, PMGPI...), syst'#138'mes de fichiers (HPFS, NTFS, FAT32...),');
  SL(B, 'bureau (Workplace Shell), applications et jeux.');
  SL(B, '');
  SL(B, 'Tout est compil'#130' par OS2PC, le compilateur Pascal du syst'#138'me.');
  SL(B, 'Le r'#130'sultat est un CD-ROM amor'#135'able : le syst'#138'me en direct, et');
  SL(B, 'l''installation sur un disque dur.');
  SL(B, '');
  SL(B, 'Le dossier Outils r'#130'seau du bureau r'#130'unit les clients (FTP, SSH,');
  SL(B, 'Gopher, IRC, Usenet...) et les serveurs : Web, SSH, Bureau '#133);
  SL(B, 'distance, ZeroSMB, Serveur de jeux et ce Serveur Gopher.');
  SL(B, '');
  SL(B, 'Site Web : https://www.gladir.com/os2-0');
  Ok := SmpWrite(PathJoin(D, 'OS2ZERO.TXT'), B) And Ok;
  BufInit(B);
  SL(B, 'Le protocole Gopher');
  SL(B, '===================');
  SL(B, '');
  SL(B, 'Gopher (RFC 1436, 1993) vient de l''Universit'#130' du Minnesota. Le');
  SL(B, 'client ouvre une connexion TCP sur le port 70, envoie un s'#130'lecteur');
  SL(B, 'suivi de CR LF ; le serveur r'#130'pond puis ferme la connexion.');
  SL(B, '');
  SL(B, 'Un menu est fait de lignes :');
  SL(B, '');
  SL(B, '    Tnom<TAB>s'#130'lecteur<TAB>h'#147'te<TAB>port');
  SL(B, '');
  SL(B, 'termin'#130'es par un point seul. Le premier caract'#138're T donne le');
  SL(B, 'type de l'''#130'l'#130'ment : 0 texte, 1 menu, 7 recherche, 9 binaire,');
  SL(B, 'g image GIF, I image, i information, h page Web...');
  SL(B, '');
  SL(B, 'Une recherche (type 7) envoie le s'#130'lecteur, une tabulation et');
  SL(B, 'les mots cherch'#130's ; la r'#130'ponse est un menu.');
  SL(B, '');
  SL(B, 'Gopher+ ajoute des attributs (+INFO, +ADMIN, +VIEWS) demand'#130's');
  SL(B, 'par "s'#130'lecteur<TAB>!" et des r'#130'ponses pr'#130'c'#130'd'#130'es d''une taille.');
  Ok := SmpWrite(PathJoin(D, 'GOPHER.TXT'), B) And Ok;
  { liens vers d'autres serveurs }
  D := PathJoin(Root, 'liens');
  If Not PIsDir(D) Then Dummy := Ord(PMkDir(D));
  BufInit(B);
  SL(B, 'Quelques serveurs Gopher publics sur Internet :');
  SL(B, '');
  SL(B, '1Floodgap (gopher.floodgap.com)'#9'/'#9'gopher.floodgap.com'#9'70');
  SL(B, '7Veronica-2 : recherche dans tout l''espace Gopher'#9'/v2/vs'#9'gopher.floodgap.com'#9'70');
  SL(B, '1SDF Public Access UNIX System (sdf.org)'#9'/'#9'sdf.org'#9'70');
  SL(B, '1Quux.org'#9'/'#9'gopher.quux.org'#9'70');
  SL(B, '');
  SL(B, '1Retour '#133' l''accueil'#9'/');
  Ok := MapWrite(D, B) And Ok;
  { images et fichiers : sans gophermap (liste automatique) }
  D := PathJoin(Root, 'fichiers');
  If Not PIsDir(D) Then Dummy := Ord(PMkDir(D));
  Ok := WriteFileBuf(PathJoin(D, 'LOGO.GIF'), @SmpGif, SizeOf(SmpGif)) And Ok;
  Ok := WriteFileBuf(PathJoin(D, 'EXEMPLE.ZIP'), @SmpZip, SizeOf(SmpZip)) And Ok;
  BufInit(B);
  SL(B, 'Ce dossier n''a pas de gophermap : le serveur en montre la liste,');
  SL(B, 'avec le type de chaque fichier tir'#130' de son extension (GIF : g,');
  SL(B, 'ZIP : 5, TXT : 0).');
  Ok := SmpWrite(PathJoin(D, 'NOTES.TXT'), B) And Ok;
  CreateSample := Ok;
End;

{ ==================================================================== }
{ Connexions et requetes (tache du serveur)                             }
{ ==================================================================== }

Const
  csFree = 0; csReq = 1; csSend = 2;

Type
  TConn = Record
    State, Sock, Ip, T0, TLast : LongInt;
    Req : Array[0..ReqCap - 1] Of Byte;
    ReqLen : LongInt;
    Out : TBuf;
    OutPos : LongInt;
    FH : LongInt;                     { fichier en cours d'envoi, -1 : aucun }
    FText, FConv, FKnown, FBol : Boolean;
    Sel : String[80];
    Typ : Char;
    Sent : LongInt;
  End;

Var
  Conns : Array[0..MaxConn - 1] Of TConn;
  SrvRoot : String;

Function ConnCount : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  For C := 0 To MaxConn - 1 Do If Conns[C].State <> csFree Then Inc(N);
  ConnCount := N;
End;

Procedure ConnClose(C : LongInt; Why : String);
Begin
  If Conns[C].State = csFree Then Exit;
  If Why <> '' Then
    LogMsg(IpStr(Conns[C].Ip) + ' ' + Conns[C].Sel + ' : ' + Why + '.');
  If Conns[C].FH <> -1 Then PClose(Conns[C].FH);
  Conns[C].FH := -1;
  PSockClose(Conns[C].Sock);
  BufFree(Conns[C].Out);
  Conns[C].Sock := -1;
  Conns[C].State := csFree;
End;

{ fin normale d'une reponse }
Procedure Finish(C : LongInt);
Begin
  LogMsg(IpStr(Conns[C].Ip) + ' ' + Conns[C].Sel + ' (' + TypeName(Conns[C].Typ) + ', ' + Octets(Conns[C].Sent) + ')');
  Conns[C].Sel := '';
  ConnClose(C, '');
End;

Function OurHost(PeerIp : LongInt) : String;
Begin
  If CfgHost <> '' Then OurHost := CfgHost
  Else If (PeerIp Shr 24) = 127 Then OurHost := '127.0.0.1'
  Else If MyIpAddr <> 0 Then OurHost := IpStr(MyIpAddr)
  Else OurHost := 'localhost';
End;

{ morceau suivant du fichier : converti (texte) ou tel quel (binaire) }
Procedure Refill(C : LongInt);
Var Bf : Array[0..Chunk - 1] Of Byte; N, K, V : LongInt;
Begin
  Conns[C].Out.Len := 0; Conns[C].OutPos := 0;
  N := PRead(Conns[C].FH, @Bf, Chunk);
  If N <= 0 Then
  Begin
    PClose(Conns[C].FH);
    Conns[C].FH := -1;
    If Conns[C].FText Then
    Begin
      If Not Conns[C].FBol Then BufAdd(Conns[C].Out, Crlf);
      BufAdd(Conns[C].Out, '.' + Crlf);
    End;
    Exit;
  End;
  If Not Conns[C].FText Then
  Begin
    BufAddB(Conns[C].Out, @Bf, N);
    Exit;
  End;
  If Not Conns[C].FKnown Then
  Begin
    { UTF-8 deja : tel quel ; sinon page 850 -> UTF-8 }
    Conns[C].FConv := CfgUtf8 And (TextKind(@Bf, N) <> 1);
    Conns[C].FKnown := True;
  End;
  For K := 0 To N - 1 Do
  Begin
    V := Bf[K];
    If V = 10 Then
    Begin
      BufAdd(Conns[C].Out, Crlf);
      Conns[C].FBol := True;
    End
    Else If (V <> 13) And (V <> 26) Then
    Begin
      If Conns[C].FBol And (V = 46) Then BufAddC(Conns[C].Out, 46);
      Conns[C].FBol := False;
      If Conns[C].FConv Then Utf8Put(Conns[C].Out, V) Else BufAddC(Conns[C].Out, V);
    End;
  End;
End;

{ envoyer ce qui peut l'etre (plusieurs morceaux par tour) }
Procedure Pump(C : LongInt);
Var N, Tries : LongInt;
Begin
  Tries := 0;
  While (Conns[C].State = csSend) And (Tries < 32) Do
  Begin
    Inc(Tries);
    If Conns[C].OutPos >= Conns[C].Out.Len Then
    Begin
      If Conns[C].FH = -1 Then
      Begin
        Finish(C);
        Exit;
      End;
      Refill(C);
    End
    Else
    Begin
      N := PSend(Conns[C].Sock, @Conns[C].Out.P^[Conns[C].OutPos], Conns[C].Out.Len - Conns[C].OutPos);
      If N < 0 Then
      Begin
        ConnClose(C, 'connexion coup'#130'e par le client');
        Exit;
      End;
      If N = 0 Then Exit;
      Conns[C].OutPos := Conns[C].OutPos + N;
      Conns[C].Sent := Conns[C].Sent + N;
      StBytes := StBytes + N; SecOut := SecOut + N;
      Conns[C].TLast := PTicks;
    End;
  End;
End;

{ reponse a un selecteur URL: (lien Web) : petite page HTML }
Procedure UrlPage(Var B : TBuf; U : String);
Var K : LongInt;
Begin
  For K := 1 To Length(U) Do
    If (U[K] = '"') Or (U[K] = '<') Or (U[K] = '>') Or (Ord(U[K]) < 32) Then U[K] := '_';
  BufAdd(B, '<!DOCTYPE html>' + Crlf + '<html><head><meta charset="utf-8">' + Crlf);
  BufAdd(B, '<meta http-equiv="refresh" content="2;URL=' + U + '">' + Crlf);
  BufAdd(B, '<title>Lien Web</title></head><body>' + Crlf);
  BufAdd(B, '<p>Ce lien quitte l''espace Gopher pour le Web :</p>' + Crlf);
  BufAdd(B, '<p><a href="' + U + '">' + U + '</a></p>' + Crlf);
  BufAdd(B, '<p><small>Serveur Gopher d''OS2-Zero (GOPHSRV)</small></p></body></html>' + Crlf);
End;

{ attributs Gopher+ d'un fichier ou d'un dossier }
Procedure PlusAttr(Var B : TBuf; Var M : TMenuCtx; T : Char; Disp, Canon, Path : String; Sz, Dt : LongInt);
Begin
  BufAdd(B, '+INFO: '); BufAddC(B, Ord(T)); BufAdd(B, ToUtf8(Disp)); BufAddC(B, 9);
  BufAdd(B, Canon); BufAddC(B, 9); BufAdd(B, M.Host); BufAddC(B, 9); BufAdd(B, IStr(M.Port) + #9'+' + Crlf);
  BufAdd(B, '+ADMIN:' + Crlf);
  BufAdd(B, ' Admin: ' + ToUtf8(CfgAdmin) + Crlf);
  If Dt > 0 Then BufAdd(B, ' Mod-Date: ' + DateStr(Dt) + ' <' + IStr(Dt) + '000000>' + Crlf);
  BufAdd(B, '+VIEWS:' + Crlf);
  If T = '1' Then BufAdd(B, ' application/gopher+-menu: <' + IStr(MaxI(1, Sz Div 1024)) + 'k>' + Crlf)
  Else BufAdd(B, ' ' + MimeOf(T, Path) + ': <' + IStr(MaxI(1, (Sz + 1023) Div 1024)) + 'k>' + Crlf);
  BufAdd(B, '+ABSTRACT:' + Crlf);
  BufAdd(B, ' ' + ToUtf8(TypeName(T)) + ', serveur Gopher d''OS2-Zero' + Crlf);
End;

{ date et taille d'un fichier ou dossier par sa liste }
Procedure StatOf(Path : String; Var Sz, Dt : LongInt);
Var F : TFind;
Begin
  Sz := 0; Dt := 0;
  If PFindFirst(Path, F) Then
  Begin
    Sz := F.Size; Dt := F.Date;
  End;
  PFindClose(F);
End;

{ requete complete : preparer la reponse }
Procedure Respond(C : LongInt);
Var L, Sel, F1, F2, Query, Plus, Path, Canon : String; K, Kd, H, Sz, Dt : LongInt; M : TMenuCtx; T : Char;
    Tm : TBuf; Ln : String;

  Function Cut(Var S : String) : String;
  Var Q : LongInt;
  Begin
    Q := Pos(#9, S);
    If Q = 0 Then
    Begin
      Cut := S;
      S := '';
    End
    Else
    Begin
      Cut := Copy(S, 1, Q - 1);
      S := Copy(S, Q + 1, 255);
    End;
  End;

  Procedure Fail(S : String);
  Begin
    Inc(StErrors);
    Conns[C].Typ := '3';
    MErr(Conns[C].Out, M, S);
    BufAdd(Conns[C].Out, '.' + Crlf);
  End;

Begin
  L := '';
  For K := 0 To Conns[C].ReqLen - 1 Do
  Begin
    If (Conns[C].Req[K] = 13) Or (Conns[C].Req[K] = 10) Then Break;
    If Length(L) < 255 Then L := L + Chr(Conns[C].Req[K]);
  End;
  Sel := Cut(L); F1 := Cut(L); F2 := Cut(L);
  Query := ''; Plus := '';
  If F2 <> '' Then
  Begin
    Query := F1; Plus := F2;
  End
  Else If (F1 = '+') Or (F1 = '!') Or (F1 = '$') Or ((Length(F1) > 1) And (F1[1] = '+') And (Pos(' ', F1) = 0)) Then
    Plus := F1
  Else Query := F1;
  { clients du Web (curl, navigateurs) : URL:... precede d'une barre, et
    mots de recherche apres un ? (selecteur?mots) quand il n'y a pas de
    tabulation }
  If Copy(Sel, 1, 5) = '/URL:' Then Delete(Sel, 1, 1);
  If (Query = '') And (Copy(Sel, 1, 4) <> 'URL:') And (Pos('?', Sel) > 0) Then
  Begin
    K := Pos('?', Sel);
    Query := Copy(Sel, K + 1, 255);
    Sel := Copy(Sel, 1, K - 1);
  End;
  Inc(StReq); Inc(SecReq);
  If Plus <> '' Then Inc(StPlus);
  M.Host := OurHost(Conns[C].Ip); M.Port := SrvPort; M.Plus := CfgPlus; M.Utf := CfgUtf8; M.Count := 0;
  If Sel = '' Then Conns[C].Sel := '/' Else Conns[C].Sel := Copy(Clean(Sel), 1, 80);
  If Query <> '' Then Conns[C].Sel := Copy(Conns[C].Sel + ' ? ' + Clean(Query), 1, 80);
  Conns[C].Out.Len := 0; Conns[C].OutPos := 0; Conns[C].Typ := '1';
  Conns[C].State := csSend; Conns[C].TLast := PTicks;
  If Copy(Sel, 1, 4) = 'URL:' Then
  Begin
    Inc(StTexts);
    Conns[C].Typ := 'h';
    UrlPage(Conns[C].Out, Copy(Sel, 5, 250));
  End
  Else If Not SelPath(SrvRoot, Sel, Path, Canon) Then
    Fail('S'#130'lecteur refus'#130' : ' + Clean(Copy(Sel, 1, 60)))
  Else
  Begin
    TopAdd(Canon);
    Kd := PKind(Path);
    If Kd = 2 Then
    Begin
      If Query <> '' Then
      Begin
        If Not CfgSearch Then Fail('La recherche est d'#130'sactiv'#130'e sur ce serveur.')
        Else
        Begin
          Inc(StSearch);
          Conns[C].Typ := '7';
          If (Plus <> '') And (Plus[1] = '+') Then BufAdd(Conns[C].Out, '+-1' + Crlf);
          SearchSite(Conns[C].Out, M, Path, Canon, Query);
          BufAdd(Conns[C].Out, '.' + Crlf);
        End;
      End
      Else If CfgPlus And (Plus = '$') Then
      Begin
        { un +INFO par element du menu }
        Inc(StMenus);
        BufInit(Tm);
        M.Plus := True;
        DirMenu(Tm, M, Path, Canon);
        BufAdd(Conns[C].Out, '+-1' + Crlf);
        Ln := '';
        For K := 0 To Tm.Len - 1 Do
          If Tm.P^[K] = 10 Then
          Begin
            If (Ln <> '') And (Ln[1] <> 'i') Then BufAdd(Conns[C].Out, '+INFO: ' + Ln + Crlf);
            Ln := '';
          End
          Else If (Tm.P^[K] <> 13) And (Length(Ln) < 240) Then Ln := Ln + Chr(Tm.P^[K]);
        BufFree(Tm);
        BufAdd(Conns[C].Out, '.' + Crlf);
      End
      Else If CfgPlus And (Plus = '!') Then
      Begin
        StatOf(Path, Sz, Dt);
        BufAdd(Conns[C].Out, '+-1' + Crlf);
        PlusAttr(Conns[C].Out, M, '1', Canon, Canon, Path, 0, Dt);
        BufAdd(Conns[C].Out, '.' + Crlf);
      End
      Else
      Begin
        Inc(StMenus);
        If CfgPlus And (Plus <> '') And (Plus[1] = '+') Then BufAdd(Conns[C].Out, '+-1' + Crlf);
        DirMenu(Conns[C].Out, M, Path, Canon);
        BufAdd(Conns[C].Out, '.' + Crlf);
      End;
    End
    Else If Kd = 1 Then
    Begin
      T := FileType(Path);
      Conns[C].Typ := T;
      If CfgPlus And (Plus = '!') Then
      Begin
        StatOf(Path, Sz, Dt);
        BufAdd(Conns[C].Out, '+-1' + Crlf);
        K := Length(Canon);
        While (K > 1) And (Canon[K - 1] <> '/') Do Dec(K);
        PlusAttr(Conns[C].Out, M, T, Copy(Canon, K, 100), Canon, Path, Sz, Dt);
        BufAdd(Conns[C].Out, '.' + Crlf);
      End
      Else If Not POpenRead(Path, H) Then Fail('Fichier illisible : ' + Canon)
      Else
      Begin
        Sz := PSize(H);
        Conns[C].FH := H; Conns[C].FBol := True; Conns[C].FKnown := False; Conns[C].FConv := False;
        Conns[C].FText := T = '0';
        If T = '0' Then
        Begin
          Inc(StTexts);
          If CfgPlus And (Plus <> '') And (Plus[1] = '+') Then BufAdd(Conns[C].Out, '+-1' + Crlf);
        End
        Else
        Begin
          Inc(StBins);
          If CfgPlus And (Plus <> '') And (Plus[1] = '+') Then BufAdd(Conns[C].Out, '+' + IStr(Sz) + Crlf);
        End;
      End;
    End
    Else Fail('''' + Clean(Copy(Canon, 1, 60)) + ''' n''existe pas sur ce serveur.');
  End;
  Pump(C);
End;

Procedure OnAccept(ASock, AIp : LongInt);
Var C, K : LongInt; S : String;
Begin
  Inc(StConn);
  C := -1;
  If ConnCount < CfgMaxConn Then
    For K := MaxConn - 1 DownTo 0 Do If Conns[K].State = csFree Then C := K;
  If C < 0 Then
  Begin
    Inc(StRefused);
    LogMsg('Refus de ' + IpStr(AIp) + ' : serveur complet (' + IStr(CfgMaxConn) + ' connexions).');
    S := '3Serveur Gopher occup'#130', r'#130'essayez plus tard.'#9'fake'#9'(NULL)'#9'0' + Crlf + '.' + Crlf;
    Dummy := PSend(ASock, @S[1], Length(S));
    PSockClose(ASock);
    Exit;
  End;
  Conns[C].State := csReq; Conns[C].Sock := ASock; Conns[C].Ip := AIp;
  Conns[C].T0 := PTicks; Conns[C].TLast := PTicks;
  Conns[C].ReqLen := 0; BufInit(Conns[C].Out); Conns[C].OutPos := 0;
  Conns[C].FH := -1; Conns[C].Sel := ''; Conns[C].Typ := ' '; Conns[C].Sent := 0;
End;

Procedure OnRead(C : LongInt);
Var N, K : LongInt; Done : Boolean;
Begin
  If Conns[C].ReqLen >= ReqCap Then
  Begin
    Respond(C);
    Exit;
  End;
  N := PRecv(Conns[C].Sock, @Conns[C].Req[Conns[C].ReqLen], ReqCap - Conns[C].ReqLen);
  If N = -1 Then Exit;
  If N <= 0 Then
  Begin
    { fin sans CR LF : la requete est ce qui est venu }
    If Conns[C].ReqLen > 0 Then Respond(C) Else ConnClose(C, '');
    Exit;
  End;
  Done := False;
  For K := Conns[C].ReqLen To Conns[C].ReqLen + N - 1 Do If Conns[C].Req[K] = 10 Then Done := True;
  Conns[C].ReqLen := Conns[C].ReqLen + N;
  If Done Or (Conns[C].ReqLen >= ReqCap) Then Respond(C);
End;

{ commande de la fenetre (file lue par la tache du serveur) }
Procedure QPush(Op, Arg : LongInt);
Var N : LongInt;
Begin
  N := (QTail + 1) Mod 16;
  If N = QHead Then Exit;
  QOp[QTail] := Op; QArg[QTail] := Arg;
  QTail := N;
End;

Procedure DoCommands;
Var Op, Arg, C : LongInt;
Begin
  While QHead <> QTail Do
  Begin
    Op := QOp[QHead]; Arg := QArg[QHead];
    QHead := (QHead + 1) Mod 16;
    Case Op Of
      qKick :
        If (Arg >= 0) And (Arg < MaxConn) Then ConnClose(Arg, 'd'#130'connect'#130' par l''administrateur');
      qKickAll :
        For C := 0 To MaxConn - 1 Do ConnClose(C, 'd'#130'connect'#130' par l''administrateur');
    End;
  End;
End;

{ toutes les secondes : delais et historique }
Procedure Housekeeping;
Var C, Now_ : LongInt;
Begin
  Now_ := PTicks;
  For C := 0 To MaxConn - 1 Do
    If Conns[C].State = csReq Then
    Begin
      If Now_ - Conns[C].T0 > 30000 Then ConnClose(C, 'pas de s'#130'lecteur en 30 s');
    End
    Else If Conns[C].State = csSend Then
      If Now_ - Conns[C].TLast > CfgIdle * 1000 Then ConnClose(C, 'client inactif');
  HistReq[HistPos] := SecReq; HistOut[HistPos] := SecOut; HistConn[HistPos] := ConnCount;
  HistPos := (HistPos + 1) Mod HistN;
  SecReq := 0; SecOut := 0;
  LastHouse := Now_;
End;

Procedure ServerLoop;
Var L, S, Ip, C, N, MaxFd, K : LongInt; R, W : TFdMask;
Begin
  SrvMsg := '';
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvMsg := 'TCP/IP indisponible (pas de carte r'#130'seau ?)';
    LogMsg(SrvMsg + '.');
    Exit;
  End;
  SrvRoot := RootDir;
  If Not PIsDir(SrvRoot) Then
    If CreateSample(SrvRoot) Then LogMsg('Site d''exemple cr'#130#130' dans ' + SrvRoot + '.');
  L := PListen(SrvPort);
  If L < 0 Then
  Begin
    SrvMsg := 'le port ' + IStr(SrvPort) + ' est d'#130'j'#133' utilis'#130;
    LogMsg('Impossible d'''#130'couter sur le port ' + IStr(SrvPort) + '.');
    Exit;
  End;
  SrvListen := L;
  For C := 0 To MaxConn - 1 Do
  Begin
    Conns[C].State := csFree; Conns[C].Sock := -1; Conns[C].FH := -1; BufInit(Conns[C].Out);
  End;
  SrvT0 := PTicks; LastHouse := PTicks;
  SrvRun := True;
  LogMsg('Serveur Gopher d'#130'marr'#130' sur le port ' + IStr(SrvPort) + ', dossier publi'#130' ' + SrvRoot + '.');
  While Not SrvStop Do
  Begin
    FdZero(R); FdZero(W);
    FdSet(R, L); MaxFd := L + 1;
    For C := 0 To MaxConn - 1 Do
      If Conns[C].State <> csFree Then
      Begin
        If Conns[C].State = csReq Then FdSet(R, Conns[C].Sock) Else FdSet(W, Conns[C].Sock);
        If Conns[C].Sock + 1 > MaxFd Then MaxFd := Conns[C].Sock + 1;
      End;
    N := PSelect(R, W, MaxFd, 50);
    If N > 0 Then
    Begin
      If FdIsSet(R, L) Then
        For K := 1 To 8 Do
        Begin
          S := PAccept(L, Ip);
          If S < 0 Then Break;
          OnAccept(S, Ip);
        End;
      For C := 0 To MaxConn - 1 Do
        If Conns[C].State = csReq Then
        Begin
          If FdIsSet(R, Conns[C].Sock) Then OnRead(C);
        End
        Else If Conns[C].State = csSend Then
          If FdIsSet(W, Conns[C].Sock) Then Pump(C);
    End;
    DoCommands;
    If PTicks - LastHouse >= 1000 Then Housekeeping;
  End;
  For C := 0 To MaxConn - 1 Do ConnClose(C, '');
  PSockClose(L);
  SrvListen := -1;
  SrvRun := False;
  LogMsg('Serveur Gopher arr'#136't'#130'.');
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Procedure Usage;
Begin
  WriteLn('GOPHSRV - Serveur Gopher d''OS2-Zero, version ', AppVer);
  WriteLn;
  WriteLn('  GOPHSRV               fenetre du serveur (le serveur demarre avec elle)');
  WriteLn('  GOPHSRV /START        lance par CONFIG.SYS (RUN=) : attend le bureau');
  WriteLn('  GOPHSRV /MIN          fenetre reduite');
  WriteLn('  GOPHSRV /PORT:n       port d''ecoute (70 par defaut), pour cette fois');
  WriteLn('  GOPHSRV /ROOT:dossier dossier publie, pour cette fois');
  WriteLn('  GOPHSRV /SAMPLE       recree le site d''exemple puis quitte');
  WriteLn;
  WriteLn('Reglages : ', DataDir, '\GOPHSRV.CFG ; journal : ', DataDir, '\GOPHSRV.LOG');
End;

Procedure ParseArgs;
Var K : LongInt; A, U : String;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0; OptRoot := '';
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
    Else If Copy(U, 1, 6) = '/PORT:' Then
    Begin
      OptPort := SVal(Copy(A, 7, 10), 0);
      If (OptPort < 1) Or (OptPort > 65535) Then
      Begin
        WriteLn('GOPHSRV : port invalide (', Copy(A, 7, 10), ').');
        OptQuit := True;
        Exit;
      End;
    End
    Else If Copy(U, 1, 6) = '/ROOT:' Then
    Begin
      OptRoot := Copy(A, 7, 200);
      While (Length(OptRoot) > 3) And ((OptRoot[Length(OptRoot)] = '\') Or (OptRoot[Length(OptRoot)] = '/')) Do
        Delete(OptRoot, Length(OptRoot), 1);
    End
    Else If U = '/SAMPLE' Then
    Begin
      If CreateSample(RootDir) Then WriteLn('GOPHSRV : site d''exemple ecrit dans ', RootDir, '.')
      Else WriteLn('GOPHSRV : impossible d''ecrire le site d''exemple dans ', RootDir, '.');
      OptQuit := True;
    End
    Else
    Begin
      WriteLn('GOPHSRV : parametre inconnu ', A, ' (GOPHSRV /? pour l''aide).');
      OptQuit := True;
      Exit;
    End;
  End;
End;

Procedure CoreInit;
Begin
  SrvListen := -1; SrvRun := False; SrvStop := False; NetOk := False; MyIpAddr := 0;
  QHead := 0; QTail := 0; LogSeq := 0; HistPos := 0;
  FoldInit;
  StatsReset;
  {$IFNDEF OS2PC}
  { client parti avant la fin : pas de SIGPIPE }
  fpSignal(SIGPIPE, SignalHandler(SIG_IGN));
  {$ENDIF}
  PickDir;
  CfgLoad;
End;

{$IFDEF OS2PC}
{ ==================================================================== }
{ Console du Serveur Gopher (Presentation Manager)                      }
{ Arbre a gauche (comme le Serveur Web et le Serveur de jeux), panneau  }
{ a droite, barre d'outils et barre d'etat. La tache du serveur tourne  }
{ a cote ; la fenetre lit ses compteurs une fois par seconde et lui     }
{ passe des commandes par une file (QPush).                             }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CONTROL = $0030; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MINIMIZE = $400;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_ERROR = $40; MB_QUERY = $10;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_PAGEUP = $11;
  VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163;
  LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166;
  LN_SELECT = 1; LN_ENTER = 5;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { couleurs de PM (index) }
  cBlue = 1; cRed = 2; cPink = 3; cGreen = 4; cCyan = 5; cYellow = 6; cDGray = 7; cGray = 8; cNavy = 9;
  cMaroon = 10; cPurple = 11; cDGreen = 12; cTeal = 13; cBrown = 14; cSilver = 15; cWhite = -2; cBlack = -1;
  { dimensions }
  TbH = 32; SbH = 22; HdrH = 44; RowH = 18;
  { noeuds de l'arbre }
  nkServer = 1; nkPreview = 2; nkFolders = 3; nkMap = 4; nkConn = 5; nkStats = 6; nkLog = 7; nkSettings = 8;
  MaxNode = 10;
  { commandes }
  cmQuit = 100; cmPadMap = 101; cmPadLog = 102;
  cmStart = 110; cmStop = 111; cmRestart = 112; cmKickAll = 113; cmKick = 114; cmClient = 115; cmSettings = 116;
  cmPvHome = 120; cmPvBack = 121; cmPvOpen = 122;
  cmNewDir = 130; cmEditMap = 131; cmFoldPv = 132;
  cmMapLink = 140; cmMapText = 141; cmMapEdit = 142; cmMapDel = 143; cmMapUp = 144; cmMapDown = 145;
  cmMapSave = 146; cmMapReload = 147; cmMapDir = 148;
  cmSample = 150; cmRefresh = 151;
  cmAuto = 160; cmListing = 161; cmSearch = 162; cmPlus = 163; cmUtf8 = 164; cmApply = 165; cmStatReset = 166;
  cmHelp = 170; cmProto = 171; cmArch = 172; cmAbout = 173;
  cmNode0 = 180;  { cmNode0 + sorte : aller a un noeud (menu Affichage) }
  idOk = 200; idCancel = 201; idList = 205; idDlgList = 206; idCtl = 300; idAutoChk = 301;
  idE0 = 210;
  MaxCtl = 40; MaxLbl = 40; MaxLine = 220;
  MaxPv = 300; MaxMap = 200; MaxFold = 100;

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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, Frame, Client, MenuHw, Hps, CW, CH, TreeW : LongInt;
  GQmsg : Array[0..7] Of LongInt;
  TxtBuf : Array[0..299] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  { arbre }
  NNode, NSel, NTop : LongInt;
  NKind, NLev : Array[0..MaxNode - 1] Of LongInt;
  NKids : Array[0..MaxNode - 1] Of Boolean;
  ExpServer : Boolean;
  SelKind : LongInt;
  { panneau }
  NCtl, NLbl, ListH, ListY, FieldN : LongInt;
  CtlH, CtlX, CtlY, CtlW, CtlHt, CtlFl, CtlId : Array[0..MaxCtl - 1] Of LongInt;
  LblX, LblY, LblC : Array[0..MaxLbl - 1] Of LongInt;
  LblS : Array[0..MaxLbl - 1] Of String[80];
  ListHdr : String[80];
  LCur : Array[0..MaxLine - 1] Of String[90];
  LNew : Array[0..MaxLine - 1] Of String[90];
  LKey : Array[0..MaxLine - 1] Of LongInt;
  NCur, NNew : LongInt;
  Detail : String;
  StatusMsg : String;
  LastLogSeq, TickN, LastConnN : LongInt;
  WasRun : Boolean;
  BtnX, BtnRow : LongInt;
  { apercu du menu (comme un client Gopher) }
  PvN, PvTop, PvCur, PvMode : LongInt;
  PvT : Array[0..MaxPv - 1] Of Char;
  PvD : Array[0..MaxPv - 1] Of String[80];
  PvS : Array[0..MaxPv - 1] Of String[200];
  PvH : Array[0..MaxPv - 1] Of String[40];
  PvP : Array[0..MaxPv - 1] Of LongInt;
  PvSel, PvTitle : String;
  PvHist : Array[0..15] Of String[200];
  PvHistN : LongInt;
  PvQuery : String;
  { dossiers publies }
  FoldN : LongInt;
  FoldSel : Array[0..MaxFold - 1] Of String[200];
  { editeur de gophermap }
  MapN, MapEdit : LongInt;
  MapL : Array[0..MaxMap - 1] Of String;
  MapSel, MapPath, MapName : String;
  MapDirty, MapNew : Boolean;
  { boites }
  DlgFr, DlgCl, DlgKind, DlgH, NDlgCtl : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  IcX, IcY, IcS : LongInt;

Procedure PutZ(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do TxtBuf[K - 1] := Ord(S[K]);
  TxtBuf[Length(S)] := 0;
End;

Function WinText(H : LongInt) : String;
Var B : Array[0..299] Of Byte; N, K : LongInt; S : String;
Begin
  S := '';
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 255, LongInt(@B));
  If N > 255 Then N := 255;
  For K := 0 To N - 1 Do
  Begin
    If B[K] = 0 Then Break;
    S := S + Chr(B[K]);
  End;
  WinText := S;
End;

{ coordonnee signee sur 16 bits (message de la souris) }
Function SW16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= 32768 Then V := V - 65536;
  SW16 := V;
End;

Function Owner : LongInt;
Begin
  If DlgFr <> 0 Then Owner := DlgFr Else Owner := Frame;
End;

Procedure Msg(S : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Owner, Z(S), Z2('Serveur Gopher'), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

Procedure MsgErr(S : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Owner, Z(S), Z2('Serveur Gopher'), 0, MB_OK Or MB_ERROR Or MB_MOVEABLE);
End;

Function Ask(S : String) : Boolean;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, Owner, Z(S), Z2('Serveur Gopher'), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) =
         MBID_YES;
End;

{ lancer un programme (sans attendre) avec un argument }
Function RunPgm(Exe, Arg : String) : Boolean;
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
  RunPgm := DosExecPgm(LongInt(@Fail), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z2(Exe)) = 0;
End;

{ --- dessin (coordonnees de la zone client, Y vers le bas) --- }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  FBar(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  FBar(X, Y1, X, Y2, C);
End;

Procedure DLine(X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Box(X1, Y1, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1, C); HLine(X1, X2, Y2, C);
  VLine(X1, Y1, Y2, C); VLine(X2, Y1, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1, Lt); VLine(X1, Y1, Y2, Lt);
  HLine(X1, X2, Y2, Dk); VLine(X2, Y1, Y2, Dk);
End;

{ relief d'OS/2 Warp }
Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
  FBar(X1, Y1, X2, Y2, cSilver);
  Edge(X1, Y1, X2, Y2, cWhite, cGray);
End;

Procedure Sunken(X1, Y1, X2, Y2, F : LongInt);
Begin
  FBar(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, F);
  Edge(X1, Y1, X2, Y2, cGray, cWhite);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div 8;
  If N < 0 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 3) + '...' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

{ --- petites icones 16 x 16 dessinees (echelle IcS) --- }

Procedure IR(X1, Y1, X2, Y2, C : LongInt);
Begin
  FBar(IcX + X1 * IcS, IcY + Y1 * IcS, IcX + (X2 + 1) * IcS - 1, IcY + (Y2 + 1) * IcS - 1, C);
End;

Procedure IBox(X1, Y1, X2, Y2, C : LongInt);
Begin
  IR(X1, Y1, X2, Y1, C); IR(X1, Y2, X2, Y2, C); IR(X1, Y1, X1, Y2, C); IR(X2, Y1, X2, Y2, C);
End;

{ icone d'un type Gopher (apercu du menu) }
Procedure TypeIcon(T : Char; X, Y : LongInt);
Begin
  IcX := X; IcY := Y; IcS := 1;
  Case T Of
    '1' :
      Begin
        IR(1, 3, 6, 4, cBrown); IR(1, 5, 14, 13, cYellow); IBox(1, 5, 14, 13, cBrown); IR(2, 6, 13, 6, cWhite);
      End;
    '0' :
      Begin
        IR(3, 1, 12, 14, cWhite); IBox(3, 1, 12, 14, cBlack); IR(5, 4, 10, 4, cGray); IR(5, 7, 10, 7, cGray);
        IR(5, 10, 9, 10, cGray);
      End;
    '7' :
      Begin
        IBox(2, 2, 9, 9, cNavy); IR(3, 3, 8, 8, cCyan); IR(9, 9, 10, 10, cNavy); IR(10, 10, 13, 13, cBrown);
        IR(11, 11, 14, 14, cBrown);
      End;
    'h' :
      Begin
        IR(3, 2, 12, 13, cBlue); IR(2, 4, 13, 11, cBlue); IR(5, 4, 8, 6, cGreen); IR(8, 8, 11, 11, cGreen);
        IR(4, 9, 5, 10, cGreen); IBox(3, 2, 12, 13, cNavy);
      End;
    'g', 'I', 'p' :
      Begin
        IR(1, 2, 14, 13, cWhite); IBox(1, 2, 14, 13, cBlack); IR(2, 3, 13, 8, cCyan); IR(3, 9, 7, 12, cGreen);
        IR(8, 10, 13, 12, cDGreen); IR(10, 4, 11, 5, cYellow);
      End;
    's' :
      Begin
        IR(2, 6, 4, 10, cDGray); IR(5, 4, 6, 12, cDGray); IR(7, 2, 8, 14, cDGray); IR(10, 5, 10, 11, cBlue);
        IR(12, 3, 12, 13, cBlue);
      End;
    '5', '9', '4', '6', 'd', ';' :
      Begin
        IR(2, 2, 13, 13, cNavy); IR(4, 2, 11, 6, cSilver); IR(9, 3, 10, 5, cNavy); IR(4, 9, 11, 13, cWhite);
        IR(5, 10, 10, 10, cGray); IR(5, 12, 10, 12, cGray);
      End;
    '3' :
      Begin
        IR(2, 2, 13, 13, cRed); IR(4, 4, 5, 5, cWhite); IR(6, 6, 9, 9, cWhite); IR(10, 10, 11, 11, cWhite);
        IR(10, 4, 11, 5, cWhite); IR(4, 10, 5, 11, cWhite);
      End;
    '8', 'T' :
      Begin
        IR(1, 2, 14, 12, cBlack); IR(3, 4, 4, 5, cGreen); IR(5, 6, 6, 7, cGreen); IR(3, 8, 4, 9, cGreen);
        IR(7, 9, 11, 9, cGreen); IR(5, 13, 10, 14, cGray);
      End;
  Else
    Begin
      IR(3, 1, 12, 14, cSilver); IBox(3, 1, 12, 14, cBlack); IR(6, 5, 9, 6, cNavy); IR(8, 7, 9, 9, cNavy);
      IR(8, 11, 9, 12, cNavy);
    End;
  End;
End;

{ icone d'un noeud de l'arbre }
Procedure Icon(K, X, Y, Sc : LongInt);
Begin
  IcX := X; IcY := Y; IcS := Sc;
  Case K Of
    nkServer :
      Begin
        { tour du serveur et terrier (taupe stylisee : le "gopher") }
        IR(1, 1, 7, 14, cGray); IBox(1, 1, 7, 14, cBlack); IR(2, 3, 6, 3, cDGray); IR(2, 5, 6, 5, cDGray);
        If SrvRun Then IR(3, 11, 4, 12, cGreen) Else IR(3, 11, 4, 12, cRed);
        IR(9, 6, 14, 12, cBrown); IR(10, 4, 13, 6, cBrown); IR(10, 5, 10, 5, cBlack); IR(13, 5, 13, 5, cBlack);
        IR(11, 7, 12, 7, cWhite); IR(8, 13, 15, 14, cDGreen);
      End;
    nkPreview :
      Begin
        IR(0, 1, 15, 14, cWhite); IBox(0, 1, 15, 14, cBlack); IR(1, 2, 14, 3, cNavy);
        IR(2, 5, 4, 7, cYellow); IR(6, 6, 12, 6, cNavy); IR(2, 9, 4, 11, cWhite); IBox(2, 9, 4, 11, cBlack);
        IR(6, 10, 11, 10, cNavy); IR(2, 12, 13, 12, cGray);
      End;
    nkFolders :
      Begin
        IR(1, 3, 6, 4, cBrown); IR(1, 5, 14, 13, cYellow); IBox(1, 5, 14, 13, cBrown); IR(2, 6, 13, 6, cWhite);
      End;
    nkMap :
      Begin
        IR(1, 1, 10, 14, cWhite); IBox(1, 1, 10, 14, cBlack); IR(3, 4, 8, 4, cBlue); IR(3, 7, 7, 7, cBlue);
        IR(3, 10, 6, 10, cBlue); IR(12, 2, 13, 10, cYellow); IBox(12, 2, 13, 10, cBrown); IR(12, 11, 13, 12, cBrown);
      End;
    nkConn :
      Begin
        IR(0, 2, 7, 8, cBlack); IR(1, 3, 6, 7, cCyan); IR(3, 9, 4, 10, cGray);
        IR(8, 6, 15, 12, cBlack); IR(9, 7, 14, 11, cCyan); IR(11, 13, 12, 14, cGray);
        IR(5, 12, 9, 12, cRed); IR(5, 10, 5, 12, cRed);
      End;
    nkStats :
      Begin
        IR(1, 14, 14, 14, cBlack); IR(1, 1, 1, 14, cBlack);
        IR(3, 9, 5, 13, cBlue); IR(7, 5, 9, 13, cRed); IR(11, 2, 13, 13, cGreen);
      End;
    nkLog :
      Begin
        IR(2, 0, 13, 15, cWhite); IBox(2, 0, 13, 15, cBlack);
        IR(4, 3, 11, 3, cBlue); IR(4, 6, 11, 6, cBlue); IR(4, 9, 11, 9, cBlue); IR(4, 12, 9, 12, cBlue);
      End;
    nkSettings :
      Begin
        IR(5, 1, 10, 14, cGray); IR(1, 5, 14, 10, cGray); IR(3, 3, 12, 12, cGray);
        IR(6, 6, 9, 9, cWhite); IBox(3, 3, 12, 12, cDGray);
      End;
  End;
End;

Function KindName(K : LongInt) : String;
Begin
  Case K Of
    nkServer : KindName := 'Serveur Gopher (local)';
    nkPreview : KindName := 'Aper'#135'u du menu';
    nkFolders : KindName := 'Dossiers publi'#130's';
    nkMap : KindName := 'Editeur de gophermap';
    nkConn : KindName := 'Connexions';
    nkStats : KindName := 'Statistiques';
    nkLog : KindName := 'Journal';
    nkSettings : KindName := 'Param'#138'tres';
  Else
    KindName := '';
  End;
End;

Function KindHelp(K : LongInt) : String;
Begin
  Case K Of
    nkServer : KindHelp := 'Gopher (RFC 1436) sur TCP ' + IStr(SrvPort) + ', dossier ' + RootDir + '.';
    nkPreview : KindHelp := 'Le menu tel qu''un client Gopher le re'#135'oit (double-clic : ouvrir).';
    nkFolders : KindHelp := 'Chaque dossier sous ' + RootDir + ' est un menu Gopher.';
    nkMap :
      If MapNew Then KindHelp := 'Dossier ' + MapSel + ' : nouveau gophermap, '#133' enregistrer.'
      Else If MapDirty Then KindHelp := 'Dossier ' + MapSel + ' : gophermap modifi'#130', '#133' enregistrer.'
      Else KindHelp := 'Dossier ' + MapSel + ' : ' + MapName;
    nkConn : KindHelp := 'Clients servis en ce moment (plusieurs '#133' la fois).';
    nkStats : KindHelp := 'Requ'#136'tes, trafic et s'#130'lecteurs les plus demand'#130's.';
    nkLog : KindHelp := 'Ev'#130'nements et requ'#136'tes (' + DataDir + '\GOPHSRV.LOG).';
    nkSettings : KindHelp := 'R'#130'glages du serveur (' + DataDir + '\GOPHSRV.CFG).';
  Else
    KindHelp := '';
  End;
End;

{ --- CONFIG.SYS : RUN=...GOPHSRV.EXE /START /MIN --- }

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
  If S = '' Then S := 'C:\GOPHSRV.EXE';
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
        If (Copy(L, 1, 4) = 'RUN=') And (Pos('GOPHSRV', L) > 0) Then On_ := True;
        L := '';
      End
      Else If Length(L) < 250 Then L := L + Chr(B.P^[K]);
    BufFree(B);
  End;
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
      If (Copy(U, 1, 4) = 'RUN=') And (Pos('GOPHSRV', U) > 0) Then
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

{ --- tache du serveur --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  ServerLoop;
  SrvRun := False;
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
    SrvMsg := 'impossible de cr'#130'er la t'#131'che du serveur';
    Exit;
  End;
  { la tache ouvre le port ; un echec la termine tout de suite }
  T := PTicks;
  While SrvRun And (SrvListen < 0) And (PTicks - T < 3000) Do PSleep(50);
End;

Procedure StopServer;
Var T : LongInt;
Begin
  If Not SrvRun Then Exit;
  SrvStop := True;
  T := PTicks;
  While SrvRun And (PTicks - T < 5000) Do PSleep(50);
End;

{ adresse gopher:// de ce serveur }
Function SelfHost : String;
Begin
  If CfgHost <> '' Then SelfHost := CfgHost
  Else If MyIpAddr <> 0 Then SelfHost := IpStr(MyIpAddr)
  Else SelfHost := 'localhost';
End;

Function SelfUrl(T : Char; Sel : String) : String;
Var S : String;
Begin
  S := 'gopher://' + SelfHost;
  If SrvPort <> 70 Then S := S + ':' + IStr(SrvPort);
  If (Sel = '') Or (Sel = '/') Then SelfUrl := S + '/'
  Else SelfUrl := S + '/' + T + Sel;
End;

{ ==================================================================== }
{ Arbre                                                                 }
{ ==================================================================== }

Procedure AddNode(K, Lv : LongInt; Kids : Boolean);
Begin
  If NNode >= MaxNode Then Exit;
  NKind[NNode] := K; NLev[NNode] := Lv; NKids[NNode] := Kids;
  Inc(NNode);
End;

Procedure BuildTree;
Var I : LongInt;
Begin
  NNode := 0;
  AddNode(nkServer, 0, True);
  If ExpServer Then
  Begin
    AddNode(nkPreview, 1, False);
    AddNode(nkFolders, 1, False);
    AddNode(nkMap, 1, False);
    AddNode(nkConn, 1, False);
    AddNode(nkStats, 1, False);
    AddNode(nkLog, 1, False);
    AddNode(nkSettings, 1, False);
  End;
  NSel := 0;
  For I := 0 To NNode - 1 Do If NKind[I] = SelKind Then NSel := I;
End;

Function TreeRows : LongInt;
Begin
  TreeRows := MaxI(1, (CH - TbH - SbH - 8) Div RowH);
End;

Procedure PaintTree;
Var I, Y, X, Rows, Y0, D : LongInt; S : String;
Begin
  Y0 := TbH;
  Sunken(0, Y0, TreeW - 1, CH - SbH - 1, cWhite);
  Rows := TreeRows;
  If NSel < NTop Then NTop := NSel;
  If NSel >= NTop + Rows Then NTop := NSel - Rows + 1;
  If NTop > MaxI(0, NNode - Rows) Then NTop := MaxI(0, NNode - Rows);
  If NTop < 0 Then NTop := 0;
  For I := NTop To MinI(NNode - 1, NTop + Rows - 1) Do
  Begin
    Y := Y0 + 4 + (I - NTop) * RowH;
    X := 16 + NLev[I] * 16;
    { traits pointilles d'OS/2 }
    If NLev[I] > 0 Then
    Begin
      D := 0;
      While D < 8 Do
      Begin
        FBar(X - 10 + D, Y + 8, X - 10 + D, Y + 8, cGray);
        Inc(D, 2);
      End;
      D := 0;
      While D < RowH Do
      Begin
        FBar(X - 10, Y - 9 + D, X - 10, Y - 9 + D, cGray);
        Inc(D, 2);
      End;
    End;
    If NKids[I] Then
    Begin
      FBar(X - 14, Y + 4, X - 6, Y + 12, cWhite);
      Box(X - 14, Y + 4, X - 6, Y + 12, cGray);
      HLine(X - 12, X - 8, Y + 8, cBlack);
      If Not ExpServer Then VLine(X - 10, Y + 6, Y + 10, cBlack);
    End;
    Icon(NKind[I], X - 2, Y + 1, 1);
    Case NKind[I] Of
      nkServer : S := 'Serveur Gopher';
      nkPreview : S := 'Aper'#135'u';
      nkMap : S := 'Gophermap';
      nkFolders : S := 'Dossiers';
    Else
      S := KindName(NKind[I]);
    End;
    S := Fit(S, TreeW - X - 22);
    If I = NSel Then
    Begin
      FBar(X + 17, Y, X + 19 + Length(S) * 8, Y + 17, cNavy);
      OutTxt(X + 18, Y + 1, S, cWhite, cNavy);
    End
    Else OutTxt(X + 18, Y + 1, S, cBlack, cWhite);
  End;
End;

{ ==================================================================== }
{ Panneau de droite : controles, etiquettes, listes                     }
{ ==================================================================== }

Function PanX0 : LongInt;
Begin
  PanX0 := TreeW + 4;
End;

Function PanX1 : LongInt;
Begin
  PanX1 := CW - 1;
End;

Function PanY0 : LongInt;
Begin
  PanY0 := TbH + HdrH;
End;

Function PanY1 : LongInt;
Begin
  PanY1 := CH - SbH - 1;
End;

{ position reelle d'un controle (indicateurs : 1 largeur jusqu'au bord,
  2 hauteur jusqu'aux boutons, 4 colle en bas, 8 hauteur jusqu'aux
  boutons en laissant la ligne de details, 16 hauteur jusqu'a deux
  rangees de boutons) }
Procedure PlaceCtl(I : LongInt);
Var X, Y, W, H : LongInt;
Begin
  X := PanX0 + CtlX[I]; Y := PanY0 + CtlY[I]; W := CtlW[I]; H := CtlHt[I];
  If (CtlFl[I] And 4) <> 0 Then Y := PanY1 - CtlY[I];
  If (CtlFl[I] And 1) <> 0 Then W := PanX1 - 8 - X;
  If (CtlFl[I] And 2) <> 0 Then H := PanY1 - 40 - Y;
  If (CtlFl[I] And 8) <> 0 Then H := PanY1 - 62 - Y;
  If (CtlFl[I] And 16) <> 0 Then H := PanY1 - 70 - Y;
  If X + W > PanX1 - 6 Then W := PanX1 - 6 - X;
  If W < 20 Then W := 20;
  If H < 18 Then H := 18;
  Dummy := WinSetWindowPos(CtlH[I], 0, X, CH - Y - H, W, H, SWP_MOVE Or SWP_SIZE);
End;

Function AddCtl(Cls, Style : LongInt; Txt : String; X, Y, W, H, Fl, Id : LongInt) : LongInt;
Var Hw : LongInt;
Begin
  AddCtl := 0;
  If NCtl >= MaxCtl Then Exit;
  Hw := WinCreateWindow(Client, Cls, Z(Txt), WS_VISIBLE Or WS_TABSTOP Or Style, 0, 0, W, H, Client, HWND_TOP, Id, 0, 0);
  If Hw = 0 Then Exit;
  CtlH[NCtl] := Hw; CtlX[NCtl] := X; CtlY[NCtl] := Y; CtlW[NCtl] := W; CtlHt[NCtl] := H; CtlFl[NCtl] := Fl;
  CtlId[NCtl] := Id;
  PlaceCtl(NCtl);
  Inc(NCtl);
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(Hw, EM_SETTEXTLIMIT, 200, 0);
  AddCtl := Hw;
End;

Function CtlById(Id : LongInt) : LongInt;
Var I : LongInt;
Begin
  CtlById := 0;
  For I := 0 To NCtl - 1 Do If CtlId[I] = Id Then CtlById := CtlH[I];
End;

Procedure AddLbl(X, Y : LongInt; S : String; C : LongInt);
Begin
  If NLbl >= MaxLbl Then Exit;
  LblX[NLbl] := X; LblY[NLbl] := Y; LblS[NLbl] := S; LblC[NLbl] := C;
  Inc(NLbl);
End;

Procedure GrayBg(H : LongInt);
Var C : LongInt;
Begin
  C := cSilver;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function Field(Lbl, Val : String; Y, W : LongInt) : LongInt;
Begin
  AddLbl(10, Y + 2, Lbl, cBlack);
  Field := AddCtl(WC_ENTRYFIELD, ES_AUTOSCROLL Or ES_MARGIN, Val, 200, Y, W, 20, 0, idCtl + 10 + FieldN);
  Inc(FieldN);
End;

Function ChkBox(Lbl : String; On_ : Boolean; X, Y, Id : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := AddCtl(WC_BUTTON, BS_AUTOCHECKBOX, Lbl, X, Y, Length(Lbl) * 8 + 28, 20, 0, Id);
  GrayBg(H);
  If On_ Then Dummy := WinSendMsg(H, BM_SETCHECK, 1, 0);
  ChkBox := H;
End;

Function Checked(Id : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(CtlById(Id), BM_QUERYCHECK, 0, 0) = 1;
End;

Function FieldVal(N : LongInt) : String;
Begin
  FieldVal := Trim(WinText(CtlById(idCtl + 10 + N)));
End;

{ bouton en bas du panneau (BtnRow 1 : rangee du dessus) }
Procedure Btn(S : String; Cmd : LongInt);
Var W : LongInt;
Begin
  W := Length(S) * 8 + 12;
  If BtnRow = 1 Then Dummy := AddCtl(WC_BUTTON, BS_PUSHBUTTON, S, BtnX, 62, W, 26, 4, Cmd)
  Else Dummy := AddCtl(WC_BUTTON, BS_PUSHBUTTON, S, BtnX, 32, W, 26, 4, Cmd);
  BtnX := BtnX + W + 6;
End;

Procedure BtnRow2;
Begin
  BtnRow := 1; BtnX := 6;
End;

Procedure BtnRow1;
Begin
  BtnRow := 0; BtnX := 6;
End;

{ liste du panneau (police a chasse fixe : colonnes alignees) }
Procedure MakeList(Hdr : String; Y, Fl : LongInt);
Begin
  ListHdr := Hdr; ListY := Y;
  If Hdr = '' Then ListH := AddCtl(WC_LISTBOX, 0, '', 6, Y, 100, 100, 1 Or Fl, idList)
  Else ListH := AddCtl(WC_LISTBOX, 0, '', 6, Y + 20, 100, 100, 1 Or Fl, idList);
  NCur := 0;
End;

Function LSel : LongInt;
Var R : LongInt;
Begin
  If ListH = 0 Then R := -1 Else R := WinSendMsg(ListH, LM_QUERYSELECTION, -1, 0);
  If (R < 0) Or (R >= NCur) Then R := -1;
  LSel := R;
End;

Procedure LPut(S : String; Key : LongInt);
Begin
  If NNew >= MaxLine Then Exit;
  LNew[NNew] := Copy(S, 1, 90); LKey[NNew] := Key;
  Inc(NNew);
End;

{ mettre la liste a jour sans tout effacer (la selection et le defilement
  restent ou ils sont) }
Procedure LSync;
Var K : LongInt;
Begin
  If ListH = 0 Then Exit;
  For K := 0 To MinI(NCur, NNew) - 1 Do
    If LCur[K] <> LNew[K] Then
    Begin
      Dummy := WinSendMsg(ListH, LM_SETITEMTEXT, K, Z(LNew[K]));
      LCur[K] := LNew[K];
    End;
  While NCur > NNew Do
  Begin
    Dec(NCur);
    Dummy := WinSendMsg(ListH, LM_DELETEITEM, NCur, 0);
  End;
  While NCur < NNew Do
  Begin
    Dummy := WinSendMsg(ListH, LM_INSERTITEM, -1, Z(LNew[NCur]));
    LCur[NCur] := LNew[NCur];
    Inc(NCur);
  End;
End;

Procedure ClearPanel;
Var I : LongInt;
Begin
  For I := 0 To NCtl - 1 Do Dummy := WinDestroyWindow(CtlH[I]);
  NCtl := 0; NLbl := 0; ListH := 0; ListHdr := ''; FieldN := 0; NCur := 0; NNew := 0; Detail := '';
  BtnRow1;
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure InvalBand(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

{ ==================================================================== }
{ Apercu du menu : ce qu'un client Gopher recoit, dessine comme dans le }
{ Client Gopher d'OS2-Zero (une icone par type, liens en bleu marine)   }
{ ==================================================================== }

{ zone de l'apercu }
Function PvX0 : LongInt;
Begin
  PvX0 := PanX0 + 6;
End;

Function PvY0 : LongInt;
Begin
  PvY0 := PanY0 + 22;
End;

Function PvX1 : LongInt;
Begin
  PvX1 := PanX1 - 8;
End;

Function PvY1 : LongInt;
Begin
  PvY1 := PanY1 - 40;
End;

Function PvRows : LongInt;
Begin
  PvRows := MaxI(1, (PvY1 - PvY0 - 4) Div 18);
End;

Procedure PvAdd(T : Char; D, S, H : String; P : LongInt);
Begin
  If PvN >= MaxPv Then Exit;
  PvT[PvN] := T; PvD[PvN] := Copy(D, 1, 80); PvS[PvN] := Copy(S, 1, 200); PvH[PvN] := Copy(H, 1, 40); PvP[PvN] := P;
  Inc(PvN);
End;

{ lignes d'un menu (texte brut d'un TBuf) -> elements de l'apercu }
Procedure PvParse(Var B : TBuf);
Var K, F : LongInt; Fl : Array[0..3] Of String; Ln : String;

  Procedure Take;
  Var J, P0 : LongInt; T : Char;
  Begin
    If (Ln = '') Or (Ln = '.') Then Exit;
    T := Ln[1];
    For J := 0 To 3 Do Fl[J] := '';
    F := 0; P0 := 2;
    For J := 2 To Length(Ln) + 1 Do
      If (J > Length(Ln)) Or (Ln[J] = #9) Then
      Begin
        If F <= 3 Then Fl[F] := Copy(Ln, P0, J - P0);
        Inc(F);
        P0 := J + 1;
      End;
    PvAdd(T, From8(Fl[0]), Fl[1], Fl[2], SVal(Fl[3], 70));
  End;

Begin
  Ln := '';
  For K := 0 To B.Len - 1 Do
    If B.P^[K] = 10 Then
    Begin
      Take;
      Ln := '';
    End
    Else If (B.P^[K] <> 13) And (Length(Ln) < 255) Then Ln := Ln + Chr(B.P^[K]);
  Take;
End;

Procedure PvClear;
Begin
  PvN := 0; PvTop := 0; PvCur := -1;
End;

{ charger un selecteur local dans l'apercu (Query : mots d'une recherche) }
Procedure PvLoad(Sel, Query : String);
Var Path, Canon : String; B : TBuf; M : TMenuCtx; Kd, K, Wc : LongInt; T : Char; Ln : String;

  { ligne d'un texte, coupee aux espaces a la largeur de l'apercu }
  Procedure PvText(S : String);
  Var Q : LongInt;
  Begin
    While Length(S) > Wc Do
    Begin
      Q := Wc + 1;
      While (Q > Wc Div 2) And (S[Q] <> ' ') Do Dec(Q);
      If Q <= Wc Div 2 Then Q := Wc + 1;
      PvAdd(' ', Copy(S, 1, Q - 1), '', '', 0);
      While (Q <= Length(S)) And (S[Q] = ' ') Do Inc(Q);
      S := Copy(S, Q, 255);
    End;
    PvAdd(' ', S, '', '', 0);
  End;

Begin
  Wc := (PvX1 - PvX0 - 28) Div 8;
  If Wc < 20 Then Wc := 20;
  If Wc > 78 Then Wc := 78;
  PvClear;
  PvMode := 0;
  If Sel = '' Then Sel := '/';
  PvSel := Sel; PvQuery := Query;
  If Not SelPath(RootDir, Sel, Path, Canon) Then
  Begin
    PvAdd('3', 'S'#130'lecteur refus'#130' : ' + Sel, '', '', 0);
    Exit;
  End;
  PvSel := Canon;
  M.Host := SelfHost; M.Port := SrvPort; M.Plus := False; M.Utf := False; M.Count := 0;
  Kd := PKind(Path);
  If Kd = 2 Then
  Begin
    BufInit(B);
    If Query <> '' Then SearchSite(B, M, Path, Canon, Query) Else DirMenu(B, M, Path, Canon);
    PvParse(B);
    BufFree(B);
    If Query <> '' Then PvTitle := 'Recherche dans ' + Canon Else PvTitle := 'Menu ' + Canon;
  End
  Else If Kd = 1 Then
  Begin
    T := FileType(Path);
    PvTitle := 'Fichier ' + Canon + ' (' + TypeName(T) + ')';
    If T = '0' Then
    Begin
      PvMode := 1;
      If ReadFileBuf(Path, B, 65536) Then
      Begin
        Ln := '';
        For K := 0 To B.Len Do
          If (K = B.Len) Or (B.P^[K] = 10) Then
          Begin
            If (K < B.Len) Or (Ln <> '') Then PvText(From8(Ln));
            Ln := '';
          End
          Else If B.P^[K] = 9 Then
          Begin
            Repeat
              Ln := Ln + ' ';
            Until (Length(Ln) Mod 8 = 0) Or (Length(Ln) >= 240);
          End
          Else If (B.P^[K] >= 32) And (Length(Ln) < 240) Then Ln := Ln + Chr(B.P^[K]);
        BufFree(B);
      End;
    End
    Else
    Begin
      PvAdd('i', 'Fichier ' + TypeName(T) + ' : le client Gopher l''enregistre ou l''affiche.', '', '', 0);
      PvAdd(T, Canon, Canon, SelfHost, SrvPort);
    End;
  End
  Else PvAdd('3', '''' + Canon + ''' n''existe pas sur ce serveur.', '', '', 0);
End;

Procedure PvGo(Sel, Query : String);
Begin
  If PvHistN >= 16 Then
  Begin
    Move(PvHist[1], PvHist[0], SizeOf(PvHist[0]) * 15);
    PvHistN := 15;
  End;
  PvHist[PvHistN] := PvSel;
  Inc(PvHistN);
  PvLoad(Sel, Query);
End;

Function PvLocal(I : LongInt) : Boolean;
Begin
  PvLocal := (PvH[I] = SelfHost) And (PvP[I] = SrvPort);
End;

Procedure PaintPreview;
Var X0, Y0, X1, Y1, I, Y, Th, Ty, N : LongInt; S : String; T : Char;
Begin
  X0 := PvX0; Y0 := PvY0; X1 := PvX1; Y1 := PvY1;
  If PvQuery <> '' Then
  Begin
    S := 'gopher://' + SelfHost;
    If SrvPort <> 70 Then S := S + ':' + IStr(SrvPort);
    S := S + '/7' + PvSel + '%09' + PvQuery;
  End
  Else If PvMode = 1 Then S := SelfUrl('0', PvSel) Else S := SelfUrl('1', PvSel);
  OutTxt(X0 + 2, PanY0 + 3, Fit(S, X1 - X0 - 4), cNavy, cSilver);
  Sunken(X0, Y0, X1, Y1, cWhite);
  { barre de defilement (moitie haute : page precedente, basse : suivante) }
  FBar(X1 - 16, Y0 + 1, X1 - 1, Y1 - 1, cSilver);
  VLine(X1 - 17, Y0 + 1, Y1 - 1, cGray);
  N := PvRows;
  Th := Y1 - Y0 - 4;
  Ty := Y0 + 2;
  If PvN > N Then
  Begin
    Th := MaxI(12, (Y1 - Y0 - 4) * N Div PvN);
    Ty := Y0 + 2 + (Y1 - Y0 - 4 - Th) * PvTop Div MaxI(1, PvN - N);
  End;
  Raised(X1 - 15, Ty, X1 - 2, Ty + Th);
  HLine(X1 - 15, X1 - 2, Ty + Th + 1, cBlack);
  VLine(X1 - 1, Ty, Ty + Th + 1, cBlack);
  If PvTop > MaxI(0, PvN - N) Then PvTop := MaxI(0, PvN - N);
  For I := PvTop To MinI(PvN - 1, PvTop + N - 1) Do
  Begin
    Y := Y0 + 3 + (I - PvTop) * 18;
    T := PvT[I];
    If T = ' ' Then OutTxt(X0 + 4, Y, Fit(PvD[I], X1 - X0 - 26), cBlack, cWhite)
    Else If T = 'i' Then OutTxt(X0 + 24, Y, Fit(PvD[I], X1 - X0 - 44), cBlack, cWhite)
    Else
    Begin
      TypeIcon(T, X0 + 4, Y);
      S := Fit(PvD[I], X1 - X0 - 44);
      If T = '3' Then OutTxt(X0 + 24, Y, S, cRed, cWhite)
      Else If I = PvCur Then
      Begin
        FBar(X0 + 22, Y - 1, X0 + 25 + Length(S) * 8, Y + 16, cNavy);
        OutTxt(X0 + 24, Y, S, cWhite, cNavy);
      End
      Else If PvLocal(I) Then OutTxt(X0 + 24, Y, S, cNavy, cWhite)
      Else OutTxt(X0 + 24, Y, S, cPurple, cWhite);
    End;
  End;
End;

Procedure PvInval;
Begin
  InvalBand(PanX0, PanY0, PanX1 + 1, PvY1 + 1);
End;

Procedure PvScroll(D : LongInt);
Begin
  PvTop := PvTop + D;
  If PvTop > PvN - PvRows Then PvTop := PvN - PvRows;
  If PvTop < 0 Then PvTop := 0;
  PvInval;
End;

{ montrer l'element choisi }
Procedure PvShow;
Begin
  If PvCur < 0 Then Exit;
  If PvCur < PvTop Then PvTop := PvCur;
  If PvCur >= PvTop + PvRows Then PvTop := PvCur - PvRows + 1;
End;

{ element suivant (ou precedent) qui est un lien }
Procedure PvMove(D : LongInt);
Var I : LongInt;
Begin
  If PvMode = 1 Then
  Begin
    PvScroll(D);
    Exit;
  End;
  I := PvCur;
  Repeat
    I := I + D;
  Until (I < 0) Or (I >= PvN) Or ((PvT[I] <> 'i') And (PvT[I] <> '3') And (PvT[I] <> ' '));
  If (I >= 0) And (I < PvN) Then
  Begin
    PvCur := I;
    PvShow;
    PvInval;
  End;
End;

{ ==================================================================== }
{ Dossiers publies                                                      }
{ ==================================================================== }

Procedure FillFolders;
Var QH, Nf, K, J : LongInt; Sz : LongInt; E : PEnts; Path, Canon, S : String;
Begin
  FoldN := 0;
  GetMem(E, SizeOf(TEnts));
  If E = Nil Then Exit;
  FoldSel[0] := '/'; FoldN := 1; QH := 0;
  While QH < FoldN Do
  Begin
    If SelPath(RootDir, FoldSel[QH], Path, Canon) Then
    Begin
      K := ReadDir(Path, E);
      Nf := 0; Sz := 0;
      For J := 0 To K - 1 Do
        If E^[J].Dir Then
        Begin
          If FoldN < MaxFold Then
          Begin
            FoldSel[FoldN] := Copy(JoinSel(FoldSel[QH], E^[J].Nm), 1, 200);
            Inc(FoldN);
          End;
        End
        Else
        Begin
          Inc(Nf); Sz := Sz + E^[J].Sz;
        End;
      If MapFile(Path) <> '' Then S := 'gophermap' Else S := 'liste auto';
      If Length(FoldSel[QH]) < 24 Then Canon := PadR(FoldSel[QH], 24) Else Canon := FoldSel[QH] + ' ';
      LPut(Canon + PadL(IStr(Nf), 6) + PadL(Octets(Sz), 9) + '  ' + S, QH);
    End;
    Inc(QH);
  End;
  FreeMem(E, SizeOf(TEnts));
End;

{ ==================================================================== }
{ Editeur de gophermap                                                  }
{ ==================================================================== }

Function MapShow(L : String) : String;
Var P, J, F, P0 : LongInt; Fl : Array[0..3] Of String; S : String;
Begin
  L := From8(L);
  If L = '' Then
  Begin
    MapShow := '';
    Exit;
  End;
  If L = '.' Then MapShow := '.   (fin du menu)'
  Else If L = '*' Then MapShow := '*   (liste automatique du dossier)'
  Else If L[1] = '#' Then MapShow := L
  Else
  Begin
    P := Pos(#9, L);
    If P = 0 Then MapShow := '    ' + L
    Else
    Begin
      For J := 0 To 3 Do Fl[J] := '';
      F := 0; P0 := 2;
      For J := 2 To Length(L) + 1 Do
        If (J > Length(L)) Or (L[J] = #9) Then
        Begin
          If F <= 3 Then Fl[F] := Copy(L, P0, J - P0);
          Inc(F);
          P0 := J + 1;
        End;
      If (L[1] = 'i') Or (L[1] = '3') Then S := '    ' + Fl[0]
      Else
      Begin
        If Fl[1] = '' Then Fl[1] := Fl[0];
        S := '[' + L[1] + '] ' + Fl[0] + '  -> ' + Fl[1];
        If Fl[2] <> '' Then
        Begin
          S := S + ' @ ' + Fl[2];
          If Fl[3] <> '' Then S := S + ':' + Fl[3];
        End;
      End;
      MapShow := S;
    End;
  End;
End;

{ charger le gophermap d'un dossier ; sans gophermap, partir de la liste
  du dossier (un nouveau gophermap, pas encore enregistre) }
Function MapLoad(Sel : String) : Boolean;
Var Path, Canon, F, L : String; B : TBuf; K : LongInt; E : PEnts; N : LongInt;
Begin
  MapLoad := False;
  If Not SelPath(RootDir, Sel, Path, Canon) Then Exit;
  If Not PIsDir(Path) Then Exit;
  MapSel := Canon; MapPath := Path; MapN := 0; MapDirty := False;
  F := MapFile(Path);
  If F <> '' Then
  Begin
    MapNew := False;
    MapName := F;
    If ReadFileBuf(F, B, 65536) Then
    Begin
      L := '';
      For K := 0 To B.Len Do
        If (K = B.Len) Or (B.P^[K] = 10) Then
        Begin
          If ((K < B.Len) Or (L <> '')) And (MapN < MaxMap) Then
          Begin
            MapL[MapN] := L;
            Inc(MapN);
          End;
          L := '';
        End
        Else If (B.P^[K] <> 13) And (Length(L) < 255) Then L := L + Chr(B.P^[K]);
      BufFree(B);
    End;
  End
  Else
  Begin
    MapNew := True; MapDirty := True;
    MapName := PathJoin(Path, 'gophermap');
    MapL[0] := 'Menu de ' + Canon; MapL[1] := ''; MapN := 2;
    GetMem(E, SizeOf(TEnts));
    If E <> Nil Then
    Begin
      N := ReadDir(Path, E);
      For K := 0 To N - 1 Do
        If MapN < MaxMap Then
        Begin
          If E^[K].Dir Then MapL[MapN] := '1' + E^[K].Nm + #9 + E^[K].Nm
          Else MapL[MapN] := FileType(PathJoin(Path, E^[K].Nm)) + E^[K].Nm + #9 + E^[K].Nm;
          Inc(MapN);
        End;
      FreeMem(E, SizeOf(TEnts));
    End;
    If (Canon <> '/') And (MapN < MaxMap) Then
    Begin
      MapL[MapN] := '1Retour'#9 + ParentSel(Canon);
      Inc(MapN);
    End;
  End;
  MapLoad := True;
End;

Function MapSave : Boolean;
Var B : TBuf; K : LongInt; Ok : Boolean;
Begin
  BufInit(B);
  For K := 0 To MapN - 1 Do
  Begin
    BufAdd(B, MapL[K]);
    BufAdd(B, Crlf);
  End;
  Ok := WriteFileBuf(MapName, B.P, B.Len);
  If (Not Ok) And MapNew Then
  Begin
    MapName := PathJoin(MapPath, 'GOPHMAP.TXT');
    Ok := WriteFileBuf(MapName, B.P, B.Len);
  End;
  BufFree(B);
  If Ok Then
  Begin
    MapDirty := False; MapNew := False;
    LogMsg('Gophermap enregistr'#130' : ' + MapName + '.');
  End;
  MapSave := Ok;
End;

{ ==================================================================== }
{ Contenu des listes                                                    }
{ ==================================================================== }

Procedure FillList;
Var C, K, J, Best, Bi : LongInt; S : String; Done : Array[0..31] Of Boolean;
Begin
  NNew := 0;
  Case SelKind Of
    nkConn :
      Begin
        For C := 0 To MaxConn - 1 Do
          If Conns[C].State <> csFree Then
          Begin
            If Conns[C].State = csReq Then S := 'requ'#136'te' Else S := 'envoi';
            LPut(PadR(IpStr(Conns[C].Ip), 16) + PadR(S, 8) + PadL(Octets(Conns[C].Sent), 9) +
                 PadL(IStr((PTicks - Conns[C].T0) Div 1000) + ' s', 7) + ' ' + Conns[C].Sel, C);
          End;
        If NNew = 0 Then
          LPut('(aucune connexion en cours ; ' + IStr(StConn) + ' depuis le d'#130'marrage)', -1);
      End;
    nkLog :
      { sans la date (elle est dans GOPHSRV.LOG) : l'heure suffit ici }
      For K := MaxI(0, LogSeq - 200) To LogSeq - 1 Do
        If (Length(LogRing[K Mod 200]) > 11) And (LogRing[K Mod 200][5] = '-') Then
          LPut(Copy(LogRing[K Mod 200], 12, 110), K)
        Else LPut(LogRing[K Mod 200], K);
    nkStats :
      Begin
        For K := 0 To 31 Do Done[K] := False;
        For J := 0 To 31 Do
        Begin
          Best := 0; Bi := -1;
          For K := 0 To 31 Do
            If (Not Done[K]) And (TopCnt[K] > Best) Then
            Begin
              Best := TopCnt[K]; Bi := K;
            End;
          If Bi >= 0 Then
          Begin
            Done[Bi] := True;
            LPut(PadL(IStr(TopCnt[Bi]), 8) + '  ' + TopSel[Bi], Bi);
          End;
        End;
        If NNew = 0 Then LPut('(aucune requ'#136'te pour l''instant)', -1);
      End;
    nkFolders : FillFolders;
    nkMap : For K := 0 To MapN - 1 Do LPut(MapShow(MapL[K]), K);
  End;
  LSync;
End;

{ details de la ligne choisie (sous la liste) }
Procedure FillDetail;
Var I, K : LongInt; S, P, Cn : String;
Begin
  I := LSel;
  S := '';
  If I >= 0 Then
  Begin
    K := LKey[I];
    Case SelKind Of
      nkConn :
        If (K >= 0) And (K < MaxConn) And (Conns[K].State = csReq) Then
          S := IpStr(Conns[K].Ip) + ' : connect'#130', en attente du s'#130'lecteur.'
        Else If (K >= 0) And (K < MaxConn) And (Conns[K].State <> csFree) Then
          S := IpStr(Conns[K].Ip) + ' : ' + Conns[K].Sel + ' (' + TypeName(Conns[K].Typ) + ')';
      nkFolders :
        If (K >= 0) And (K < FoldN) Then
          If SelPath(RootDir, FoldSel[K], P, Cn) Then S := P + '  ->  ' + SelfUrl('1', Cn);
      nkStats :
        If (K >= 0) And (K < 32) Then S := TopSel[K] + ' : ' + IStr(TopCnt[K]) + ' requ'#136'te(s).';
    End;
  End;
  If S <> Detail Then
  Begin
    Detail := S;
    InvalBand(PanX0, PanY1 - 60, PanX1 + 1, PanY1 - 38);
  End;
End;

{ ==================================================================== }
{ Construction du panneau                                               }
{ ==================================================================== }

Procedure BuildPanel;
Begin
  ClearPanel;
  Case SelKind Of
    nkServer :
      Begin
        Dummy := ChkBox('D'#130'marrer avec OS2-Zero (ligne RUN= de CONFIG.SYS)', AutoStartOn, 10, 196, idAutoChk);
        If SrvRun Then Btn('Arr'#136'ter', cmStop) Else Btn('D'#130'marrer', cmStart);
        Btn('Red'#130'marrer', cmRestart);
        Btn('Client Gopher', cmClient);
        Btn('Bloc-notes', cmPadMap);
      End;
    nkPreview :
      Begin
        Btn('Accueil', cmPvHome);
        Btn('Pr'#130'c'#130'dent', cmPvBack);
        Btn('Ouvrir', cmPvOpen);
        Btn('Client Gopher', cmClient);
      End;
    nkFolders :
      Begin
        MakeList('Dossier                 Fichiers   Taille  Menu', 4, 8);
        Btn('Nouveau dossier...', cmNewDir);
        Btn('Gophermap', cmEditMap);
        Btn('Aper'#135'u', cmFoldPv);
      End;
    nkMap :
      Begin
        MakeList('', 4, 16);
        BtnRow2;
        Btn('Lien...', cmMapLink);
        Btn('Texte...', cmMapText);
        Btn('Modifier', cmMapEdit);
        Btn('Supprimer', cmMapDel);
        Btn('Haut', cmMapUp);
        Btn('Bas', cmMapDown);
        BtnRow1;
        Btn('Enregistrer', cmMapSave);
        Btn('Recharger', cmMapReload);
        Btn('Dossier...', cmMapDir);
        Btn('Bloc-notes', cmPadMap);
      End;
    nkConn :
      Begin
        MakeList('Adresse         Etat      Envoy'#130'  Dur'#130'e S'#130'lecteur', 4, 8);
        Btn('D'#130'connecter', cmKick);
        Btn('Tout d'#130'connecter', cmKickAll);
      End;
    nkStats :
      Begin
        MakeList('Requ'#136'tes  S'#130'lecteur le plus demand'#130, 168, 2);
        Btn('Remettre '#133' z'#130'ro', cmStatReset);
        Btn('Actualiser', cmRefresh);
      End;
    nkLog :
      Begin
        MakeList('', 4, 2);
        Btn('Actualiser', cmRefresh);
        Btn('Bloc-notes', cmPadLog);
      End;
    nkSettings :
      Begin
        Dummy := Field('Port TCP :', IStr(CfgPort), 4, 70);
        Dummy := Field('Dossier publi'#130' :', CfgRoot, 26, 230);
        Dummy := Field('Nom d''h'#147'te annonc'#130' :', CfgHost, 48, 230);
        Dummy := Field('Connexions (1 '#133' ' + IStr(MaxConn) + ') :', IStr(CfgMaxConn), 70, 70);
        Dummy := Field('Inactivit'#130' (secondes) :', IStr(CfgIdle), 92, 70);
        Dummy := Field('Administrateur :', CfgAdmin, 114, 230);
        AddLbl(10, 138, 'Nom d''h'#147'te vide : l''adresse IP de ce poste.', cGray);
        Dummy := ChkBox('Listes automatiques', CfgListing, 10, 160, idCtl + 30);
        Dummy := ChkBox('Recherche (type 7)', CfgSearch, 220, 160, idCtl + 31);
        Dummy := ChkBox('Gopher+', CfgPlus, 10, 184, idCtl + 32);
        Dummy := ChkBox('Texte en UTF-8', CfgUtf8, 120, 184, idCtl + 33);
        Dummy := ChkBox('Journal', CfgLog, 280, 184, idCtl + 34);
        Btn('Appliquer', cmApply);
        Btn('Site d''exemple...', cmSample);
      End;
  End;
  FillList;
  If (SelKind = nkLog) And (NCur > 0) Then Dummy := WinSendMsg(ListH, LM_SETTOPINDEX, MaxI(0, NCur - 12), 0);
  Redraw;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Procedure PaintToolbar;
Var X, J : LongInt;

  Procedure TBtn(Ic : LongInt; Dis : Boolean);
  Var C : LongInt;
  Begin
    Edge(X, 4, X + 25, TbH - 5, cWhite, cGray);
    IcX := X + 5; IcY := 8; IcS := 1;
    Case Ic Of
      1 : Begin
            If Dis Then C := cGray Else C := cGreen;
            For J := 0 To 6 Do VLine(IcX + 4 + J, IcY + 1 + J, IcY + 14 - J, C);
          End;
      2 : If Dis Then IR(3, 3, 12, 12, cGray) Else IR(3, 3, 12, 12, cRed);
      3 : Begin
            IR(2, 3, 4, 12, cNavy);
            For J := 0 To 5 Do VLine(IcX + 7 + J, IcY + 2 + J, IcY + 13 - J, cGreen);
          End;
      4 : Begin
            IBox(3, 3, 12, 12, cDGreen); IR(10, 1, 14, 5, cSilver); IR(11, 2, 13, 4, cDGreen); IR(8, 3, 9, 3, cDGreen);
          End;
      5 : Icon(nkPreview, IcX, IcY, 1);
      6 : Icon(nkMap, IcX, IcY, 1);
      7 : Begin
            IR(0, 2, 15, 13, cBlue); IR(1, 3, 14, 12, cCyan); IR(3, 5, 6, 8, cGreen); IR(8, 7, 12, 11, cGreen);
            IR(6, 0, 9, 1, cBrown); IR(5, 14, 10, 15, cBrown);
          End;
    End;
    Inc(X, 28);
  End;

Begin
  FBar(0, 0, CW - 1, TbH - 1, cSilver);
  HLine(0, CW - 1, TbH - 1, cGray); HLine(0, CW - 1, 0, cWhite);
  X := 6;
  TBtn(1, SrvRun); TBtn(2, Not SrvRun); TBtn(3, False);
  Inc(X, 8); VLine(X - 5, 5, TbH - 6, cGray); VLine(X - 4, 5, TbH - 6, cWhite);
  TBtn(4, False);
  Inc(X, 8); VLine(X - 5, 5, TbH - 6, cGray); VLine(X - 4, 5, TbH - 6, cWhite);
  TBtn(5, False); TBtn(6, False); TBtn(7, Not SrvRun);
  If SrvRun Then
  Begin
    FBar(CW - 120, 11, CW - 111, 20, cGreen); OutTxt(CW - 104, 7, 'En marche', cBlack, cSilver);
  End
  Else
  Begin
    FBar(CW - 120, 11, CW - 111, 20, cRed); OutTxt(CW - 104, 7, 'Arr'#136't'#130, cBlack, cSilver);
  End;
  Box(CW - 120, 11, CW - 111, 20, cBlack);
End;

Procedure PaintHeader;
Var X, Y : LongInt;
Begin
  X := PanX0; Y := TbH;
  FBar(X, Y, PanX1, Y + HdrH - 1, cWhite);
  HLine(X, PanX1, Y + HdrH - 1, cGray);
  Icon(SelKind, X + 6, Y + 6, 2);
  OutTxt(X + 46, Y + 4, Fit(KindName(SelKind), PanX1 - X - 50), cNavy, cWhite);
  OutTxt(X + 46, Y + 22, Fit(KindHelp(SelKind), PanX1 - X - 50), cGray, cWhite);
End;

{ accueil : deux colonnes de valeurs }
Procedure PaintServer;
Var X, Y, X2 : LongInt; S : String;

  Procedure Row(L, V : String);
  Begin
    OutTxt(X, Y, L, cBlack, cSilver);
    OutTxt(X2, Y, Fit(V, PanX1 - X2 - 6), cNavy, cSilver);
    Inc(Y, 18);
  End;

Begin
  X := PanX0 + 10; X2 := PanX0 + 166; Y := PanY0 + 6;
  If SrvRun Then S := 'en marche depuis ' + Duree((PTicks - SrvT0) Div 1000)
  Else If SrvMsg <> '' Then S := 'arr'#136't'#130' : ' + SrvMsg
  Else S := 'arr'#136't'#130;
  Row('Etat :', S);
  Row('Adresse :', SelfUrl('1', '/'));
  Row('Dossier publi'#130' :', RootDir);
  If CfgHost = '' Then S := SelfHost + ' (adresse IP)' Else S := CfgHost;
  Row('Nom d''h'#147'te :', S);
  Row('Connexions :', IStr(ConnCount) + ' / ' + IStr(CfgMaxConn) + ' (' + IStr(StConn) + ' depuis le d'#130'marrage)');
  Row('Requ'#136'tes :', IStr(StReq) + ' (' + IStr(StMenus) + ' menus, ' + IStr(StTexts) + ' textes, ' + IStr(StBins) +
      ' binaires)');
  Row('Recherches :', IStr(StSearch) + ', erreurs ' + IStr(StErrors) + ', refus ' + IStr(StRefused));
  Row('Trafic envoy'#130' :', Octets(StBytes));
  If CfgPlus Then S := 'oui (' + IStr(StPlus) + ' requ'#136'te(s))' Else S := 'non';
  Row('Gopher+ :', S);
  If CfgUtf8 Then S := 'UTF-8 (page 850 convertie)' Else S := 'tel quel (sans conversion)';
  Row('Texte :', S);
End;

{ statistiques : compteurs et graphique des requetes par seconde }
Procedure PaintStats;
Var X, Y, X2, Gw, Gh, Gy, K, V, Mx, P, Px, Py, Qx, Qy : LongInt;

  Procedure Row(L, V1 : String);
  Begin
    OutTxt(X, Y, L, cBlack, cSilver);
    OutTxt(X2, Y, Fit(V1, PanX1 - X2 - 6), cNavy, cSilver);
    Inc(Y, 18);
  End;

Begin
  X := PanX0 + 10; X2 := PanX0 + 150; Y := PanY0 + 4;
  Row('Requ'#136'tes :', IStr(StReq) + ' (menus ' + IStr(StMenus) + ', textes ' + IStr(StTexts) + ', binaires ' +
      IStr(StBins) + ')');
  Row('Recherches :', IStr(StSearch) + ', Gopher+ ' + IStr(StPlus) + ', erreurs ' + IStr(StErrors));
  Row('Connexions :', IStr(StConn) + ', refus'#130'es ' + IStr(StRefused) + ', trafic ' + Octets(StBytes));
  Gw := PanX1 - PanX0 - 20; Gh := 52; Gy := PanY0 + 60;
  Mx := 1;
  For K := 0 To HistN - 1 Do If HistReq[K] > Mx Then Mx := HistReq[K];
  OutTxt(X, Gy, Fit('Requ'#136'tes par seconde, 60 derni'#138'res secondes (max ' + IStr(Mx) + ')', Gw), cBlack, cSilver);
  Sunken(X, Gy + 18, X + Gw - 1, Gy + 18 + Gh, cBlack);
  For K := 1 To 3 Do HLine(X + 1, X + Gw - 2, Gy + 18 + K * Gh Div 4, cDGray);
  Qx := 0; Qy := 0;
  For K := 0 To HistN - 1 Do
  Begin
    P := (HistPos + K) Mod HistN;
    V := HistReq[P];
    Px := X + 2 + K * (Gw - 5) Div (HistN - 1);
    Py := Gy + 18 + Gh - 2 - V * (Gh - 4) Div Mx;
    If K > 0 Then DLine(Qx, Qy, Px, Py, cGreen);
    Qx := Px; Qy := Py;
  End;
End;

Procedure PaintStatus;
Var Y, X2 : LongInt; S : String;
Begin
  Y := CH - SbH;
  FBar(0, Y, CW - 1, CH - 1, cSilver);
  HLine(0, CW - 1, Y, cWhite);
  X2 := CW - 200;
  Sunken(2, Y + 2, X2 - 4, CH - 3, cSilver);
  OutTxt(6, Y + 3, Fit(StatusMsg, X2 - 14), cBlack, cSilver);
  Sunken(X2, Y + 2, CW - 3, CH - 3, cSilver);
  If SrvRun Then S := 'Port ' + IStr(SrvPort) + ', ' + IStr(ConnCount) + ' conn.'
  Else S := 'Serveur arr'#136't'#130;
  OutTxt(X2 + 4, Y + 3, Fit(S, CW - X2 - 10), cBlack, cSilver);
End;

Procedure PaintPanel;
Var K : LongInt;
Begin
  FBar(PanX0 - 3, TbH, PanX0 - 1, CH - SbH - 1, cSilver);
  FBar(PanX0, PanY0, PanX1, PanY1, cSilver);
  PaintHeader;
  Case SelKind Of
    nkServer : PaintServer;
    nkPreview : PaintPreview;
    nkStats : PaintStats;
  End;
  For K := 0 To NLbl - 1 Do
    OutTxt(PanX0 + LblX[K], PanY0 + LblY[K], Fit(LblS[K], PanX1 - PanX0 - LblX[K] - 4), LblC[K], cSilver);
  If ListHdr <> '' Then
  Begin
    Raised(PanX0 + 6, PanY0 + ListY, PanX1 - 8, PanY0 + ListY + 19);
    OutTxt(PanX0 + 10, PanY0 + ListY + 2, Fit(ListHdr, PanX1 - PanX0 - 20), cBlack, cSilver);
  End;
  If (Detail <> '') And (SelKind <> nkMap) Then OutTxt(PanX0 + 8, PanY1 - 58, Fit(Detail, PanX1 - PanX0 - 14), cNavy, cSilver);
End;

Procedure Paint(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  PaintToolbar;
  PaintTree;
  PaintPanel;
  PaintStatus;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Selection, geometrie                                                  }
{ ==================================================================== }

Procedure Layout;
Var I : LongInt;
Begin
  TreeW := MinI(210, MaxI(150, CW * 25 Div 100));
  For I := 0 To NCtl - 1 Do PlaceCtl(I);
End;

Procedure Select(N : LongInt);
Begin
  If (N < 0) Or (N >= NNode) Then Exit;
  NSel := N;
  SelKind := NKind[N];
  BuildPanel;
End;

Procedure GoNode(K : LongInt);
Var I : LongInt;
Begin
  ExpServer := True;
  SelKind := K;
  BuildTree;
  For I := 0 To NNode - 1 Do If NKind[I] = K Then NSel := I;
  Select(NSel);
End;

Procedure Toggle;
Begin
  ExpServer := Not ExpServer;
  If Not ExpServer Then SelKind := nkServer;
  BuildTree;
  If Not ExpServer Then Select(0) Else Redraw;
End;

{ ==================================================================== }
{ Boites (fenetres de dialogue faites a la main)                        }
{ ==================================================================== }

Var
  DlgSel : String;

Function Ctl(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - YTop - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (NDlgCtl < 32) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
  Begin
    DlgCtl[NDlgCtl] := C;
    Inc(NDlgCtl);
  End;
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 200, 0);
  Ctl := C;
End;

Procedure Lbl(T : String; X, Y, W : LongInt);
Begin
  GrayBg(Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Function DText(Id : LongInt) : String;
Begin
  DText := WinText(WinWindowFromID(DlgCl, Id));
End;

Procedure DlgOpen(Kind : LongInt; Title : String; W, H : LongInt);
Var Fl, CX, CY : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If DlgFr <> 0 Then Exit;
  DlgKind := Kind; NDlgCtl := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GophSrvDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  If DlgFr = 0 Then Exit;
  DlgH := H;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinEnableWindow(Frame, 0);
End;

Procedure DlgClose;
Begin
  If DlgFr = 0 Then Exit;
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; NDlgCtl := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Redraw;
End;

Procedure Buttons(Y : LongInt; Ok : String);
Begin
  Dummy := Ctl(WC_BUTTON, Ok, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, Y, MaxI(90, Length(Ok) * 8 + 20), 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, MaxI(110, Length(Ok) * 8 + 40), Y, 90, 26, idCancel);
End;

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, Id);
End;

Procedure DFocus(Id : LongInt);
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, Id));
End;

{ champs d'une ligne de gophermap }
Procedure MapFields(L : String; Var T, D, S, H, P : String);
Var J, F, P0 : LongInt; Fl : Array[0..3] Of String;
Begin
  For J := 0 To 3 Do Fl[J] := '';
  T := ''; D := ''; S := ''; H := ''; P := '';
  If L = '' Then Exit;
  If Pos(#9, L) = 0 Then
  Begin
    D := L;
    Exit;
  End;
  T := L[1];
  F := 0; P0 := 2;
  For J := 2 To Length(L) + 1 Do
    If (J > Length(L)) Or (L[J] = #9) Then
    Begin
      If F <= 3 Then Fl[F] := Copy(L, P0, J - P0);
      Inc(F);
      P0 := J + 1;
    End;
  D := Fl[0]; S := Fl[1]; H := Fl[2]; P := Fl[3];
End;

{ 1 : lien du gophermap (nouveau, ou MapEdit) }
Procedure OpenLink(Idx : LongInt);
Var T, D, S, H, P : String;
Begin
  MapEdit := Idx;
  T := '1'; D := ''; S := ''; H := ''; P := '';
  If Idx >= 0 Then MapFields(MapL[Idx], T, D, S, H, P);
  If Idx >= 0 Then DlgOpen(1, 'Modifier le lien', 470, 286) Else DlgOpen(1, 'Nouveau lien du menu', 470, 286);
  Lbl('Type :', 12, 14, 150);
  Dummy := Entry(idE0, T, 170, 14, 40);
  Lbl('0 1 7 9 5 g I s d h', 220, 14, 240);
  Lbl('Texte affich'#130' :', 12, 44, 150);
  Dummy := Entry(idE0 + 1, D, 170, 44, 286);
  Lbl('S'#130'lecteur :', 12, 74, 150);
  Dummy := Entry(idE0 + 2, S, 170, 74, 286);
  Lbl('H'#147'te :', 12, 104, 150);
  Dummy := Entry(idE0 + 3, H, 170, 104, 286);
  Lbl('Port :', 12, 134, 150);
  Dummy := Entry(idE0 + 4, P, 170, 134, 80);
  Lbl('H'#147'te et port vides : ce serveur.', 12, 164, 446);
  Lbl('S'#130'lecteur sans / au d'#130'but : depuis ce dossier.', 12, 186, 446);
  Lbl('Lien Web : type h, s'#130'lecteur URL:https://...', 12, 208, 446);
  Buttons(246, 'OK');
  DFocus(idE0 + 1);
End;

Procedure MapPut(L : String);
Var K, At : LongInt;
Begin
  If MapEdit >= 0 Then MapL[MapEdit] := L
  Else
  Begin
    If MapN >= MaxMap Then
    Begin
      MsgErr('Le gophermap a d'#130'j'#133' ' + IStr(MaxMap) + ' lignes.');
      Exit;
    End;
    At := LSel + 1;
    If (At <= 0) Or (At > MapN) Then At := MapN;
    For K := MapN DownTo At + 1 Do MapL[K] := MapL[K - 1];
    MapL[At] := L;
    Inc(MapN);
  End;
  MapDirty := True;
End;

Procedure LinkOk;
Var T, D, S, H, P, L : String;
Begin
  T := Trim(DText(idE0)); D := DText(idE0 + 1); S := Trim(DText(idE0 + 2)); H := Trim(DText(idE0 + 3));
  P := Trim(DText(idE0 + 4));
  If Length(T) <> 1 Then
  Begin
    MsgErr('Le type est un seul caract'#138're (1 menu, 0 texte, 7 recherche, 9 binaire, h page Web...).');
    Exit;
  End;
  If (Pos(#9, D) > 0) Or (D = '') Then
  Begin
    MsgErr('Donnez le texte affich'#130' du lien.');
    Exit;
  End;
  If (P <> '') And ((SVal(P, 0) < 1) Or (SVal(P, 0) > 65535)) Then
  Begin
    MsgErr('Port invalide (1 '#133' 65535).');
    Exit;
  End;
  L := T + D + #9 + S;
  If (H <> '') Or (P <> '') Then L := L + #9 + H + #9 + P;
  DlgClose;
  MapPut(L);
  BuildPanel;
End;

{ 2 : ligne de texte du gophermap }
Procedure OpenText(Idx : LongInt);
Var T, D, S, H, P : String;
Begin
  MapEdit := Idx;
  D := '';
  If Idx >= 0 Then MapFields(MapL[Idx], T, D, S, H, P);
  If Idx >= 0 Then DlgOpen(2, 'Modifier le texte', 500, 120) Else DlgOpen(2, 'Nouvelle ligne de texte', 500, 120);
  Lbl('Texte :', 12, 14, 70);
  Dummy := Entry(idE0, D, 84, 14, 404);
  Lbl('(une ligne vide est permise)', 12, 42, 400);
  Buttons(78, 'OK');
  DFocus(idE0);
End;

Procedure TextOk;
Var D : String;
Begin
  D := DText(idE0);
  If Pos(#9, D) > 0 Then
  Begin
    MsgErr('Le texte ne peut pas contenir de tabulation.');
    Exit;
  End;
  DlgClose;
  MapPut(D);
  BuildPanel;
End;

{ 3 : nouveau dossier }
Procedure OpenNewDir(Parent : String);
Begin
  DlgSel := Parent;
  DlgOpen(3, 'Nouveau dossier publi'#130, 470, 150);
  Lbl('Dans le dossier : ' + Parent, 12, 14, 446);
  Lbl('Nom :', 12, 44, 70);
  Dummy := Entry(idE0, '', 84, 44, 372);
  Lbl('Le dossier devient un menu Gopher.', 12, 74, 446);
  Buttons(110, 'Cr'#130'er');
  DFocus(idE0);
End;

Procedure NewDirOk;
Var Nm, Path, Canon : String; K : LongInt; Bad : Boolean;
Begin
  Nm := Trim(DText(idE0));
  Bad := (Nm = '') Or (Nm = '.') Or (Nm = '..') Or (Nm[1] = '.');
  For K := 1 To Length(Nm) Do
    If Pos(Nm[K], '/\:*?"<>|') > 0 Then Bad := True;
  If Bad Then
  Begin
    MsgErr('Nom de dossier invalide.');
    Exit;
  End;
  If Not SelPath(RootDir, JoinSel(DlgSel, Nm), Path, Canon) Then
  Begin
    MsgErr('Nom de dossier invalide.');
    Exit;
  End;
  If Not PMkDir(Path) Then
  Begin
    MsgErr('Impossible de cr'#130'er ' + Path + '.');
    Exit;
  End;
  DlgClose;
  LogMsg('Dossier cr'#130#130' : ' + Path + '.');
  StatusMsg := 'Dossier ' + Canon + ' cr'#130#130'.';
  GoNode(nkFolders);
End;

{ 4 : texte d'aide (liste) }
Const
  NProto = 33;
  ProtoTxt : Array[0..NProto - 1] Of String[72] = (
    'LE PROTOCOLE GOPHER (RFC 1436, TCP, port 70)',
    '',
    'Le client ouvre une connexion, envoie un s'#130'lecteur et CR LF ;',
    'le serveur r'#130'pond puis ferme la connexion.',
    '  client -> serveur : /docs<CR><LF>',
    '  serveur -> client : un menu, un texte ou un fichier',
    '',
    'MENU : une ligne par '#130'l'#130'ment, un point seul '#133' la fin',
    '  Tnom<TAB>s'#130'lecteur<TAB>h'#147'te<TAB>port<CR><LF>',
    '  T : 0 texte, 1 menu, 7 recherche, 9 binaire, 5 archive,',
    '      g GIF, I image, s son, d document, h page Web (URL:),',
    '      i information, 3 erreur',
    '',
    'TEXTE : lignes CR LF, point doubl'#130' en d'#130'but de ligne, un point',
    '  seul '#133' la fin ; BINAIRE : jusqu'''#133' la fermeture.',
    '',
    'RECHERCHE (type 7) : s'#130'lecteur<TAB>mots<CR><LF> ;',
    '  la r'#130'ponse est un menu des fichiers trouv'#130's.',
    '',
    'GOPHER+ (minimal) : 5e champ "+" dans les menus ;',
    '  s'#130'lecteur<TAB>+ : donn'#130'e pr'#130'c'#130'd'#130'e de +-1 ou +taille ;',
    '  s'#130'lecteur<TAB>! : attributs +INFO, +ADMIN, +VIEWS ;',
    '  s'#130'lecteur<TAB>$ : un +INFO par '#130'l'#130'ment d''un menu.',
    '',
    'GOPHERMAP (Gophernicus, Bucktooth) : le menu d''un dossier',
    '  texte sans tabulation : information (i)',
    '  Tnom<TAB>s'#130'lecteur<TAB>h'#147'te<TAB>port : lien',
    '  s'#130'lecteur relatif : depuis le dossier ; sans h'#147'te : ici',
    '  # commentaire ; * liste du dossier ; . fin du menu',
    '',
    'SECURITE : s'#130'lecteurs confin'#130's au dossier publi'#130' (.., C:, \',
    '  refus'#130's) ; 32 connexions ; 30 s pour envoyer la requ'#136'te ;',
    '  aucun fichier hors du dossier n''est lu.');
  NArch = 30;
  ArchTxt : Array[0..NArch - 1] Of String[72] = (
    'ARCHITECTURE DU SERVEUR GOPHER (GOPHSRV.EXE)',
    '',
    ' Client Gopher (GOPHERCL, curl, Lynx...)',
    '        |  TCP, port 70 : s'#130'lecteur CR LF',
    '        v',
    ' TCPIP32.DLL (sockets non bloquants, bsdselect)',
    '        |',
    ' +-------------------- GOPHSRV.EXE ---------------------+',
    ' | Fil du serveur (DosCreateThread, pile de 256 Ko)     |',
    ' |   boucle : bsdselect 50 ms -> accept, recv, send     |',
    ' |   32 connexions : requ'#136'te -> r'#130'ponse -> fermeture    |',
    ' |   SelPath : s'#130'lecteur -> chemin, confin'#130' au dossier  |',
    ' |   DirMenu : gophermap ou liste du dossier            |',
    ' |   SearchSite : recherche plein texte (type 7)        |',
    ' |   Refill : fichier par morceaux de 4 Ko (UTF-8)      |',
    ' |       ^ compteurs, journal        | file QPush       |',
    ' |       |                           v                  |',
    ' | Fil de la fen'#136'tre (Presentation Manager)             |',
    ' |   arbre, aper'#135'u du menu, '#130'diteur de gophermap,       |',
    ' |   connexions, statistiques, journal, param'#138'tres      |',
    ' +------------------------------------------------------+',
    '      |                   |                    |',
    '  C:\GOPHER         C:\GOPHSRV            CONFIG.SYS',
    '  dossier publi'#130'    GOPHSRV.CFG, .LOG     RUN=C:\GOPHSRV.EXE',
    '                                         /START /MIN',
    '',
    ' Le serveur n''existe que tant que GOPHSRV.EXE tourne :',
    ' fermer la fen'#136'tre l''arr'#136'te. Options -> D'#130'marrer avec',
    ' OS2-Zero ajoute la ligne RUN= dans CONFIG.SYS (ou l''enl'#138've).',
    '');

Procedure OpenHelpText(Arch : Boolean);
Var H, K : LongInt;
Begin
  If Arch Then DlgOpen(4, 'Architecture du Serveur Gopher', 600, 380)
  Else DlgOpen(4, 'Protocole Gopher', 600, 380);
  H := Ctl(WC_LISTBOX, '', WS_TABSTOP, 10, 10, 580, 316, idDlgList);
  If Arch Then For K := 0 To NArch - 1 Do Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(ArchTxt[K]))
  Else For K := 0 To NProto - 1 Do Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(ProtoTxt[K]));
  Dummy := Ctl(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 10, 340, 90, 26, idOk);
End;

{ 5 : dossier dont on edite le gophermap }
Procedure OpenMapDir;
Begin
  DlgOpen(5, 'Gophermap d''un dossier', 470, 130);
  Lbl('S'#130'lecteur du dossier :', 12, 14, 190);
  Dummy := Entry(idE0, MapSel, 200, 14, 256);
  Lbl('/ : le dossier publi'#130' ; /docs : un sous-dossier.', 12, 46, 446);
  Buttons(88, 'Ouvrir');
  DFocus(idE0);
End;

Procedure MapDirOk;
Var S : String;
Begin
  S := Trim(DText(idE0));
  If Not MapLoad(S) Then
  Begin
    MsgErr('''' + S + ''' n''est pas un dossier du site.');
    Exit;
  End;
  DlgClose;
  GoNode(nkMap);
End;

{ 6 : mots d'une recherche (apercu) }
Procedure OpenSearch(Sel : String);
Begin
  DlgSel := Sel;
  DlgOpen(6, 'Recherche dans ' + Sel, 470, 120);
  Lbl('Mots :', 12, 14, 70);
  Dummy := Entry(idE0, '', 84, 14, 372);
  Buttons(70, 'Chercher');
  DFocus(idE0);
End;

Procedure SearchOk;
Var S : String;
Begin
  S := Trim(DText(idE0));
  DlgClose;
  If S = '' Then Exit;
  PvGo(DlgSel, S);
  Redraw;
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

Function DlgProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Ps : LongInt;
Begin
  DlgProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), cSilver);
        Dummy := WinEndPaint(Ps);
      End;
    WM_CHAR : DlgKey(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : LinkOk;
            2 : TextOk;
            3 : NewDirOk;
            5 : MapDirOk;
            6 : SearchOk;
          Else
            DlgClose;
          End;
        idCancel : DlgClose;
      End;
    WM_CLOSE : DlgClose;
  Else
    DlgProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure MenuState;
Var A : LongInt;

  Procedure Chk(Id : LongInt; On_ : Boolean);
  Var V : LongInt;
  Begin
    If On_ Then V := MIA_CHECKED Else V := 0;
    Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (V Shl 16));
  End;

Begin
  If MenuHw = 0 Then Exit;
  If SrvRun Then A := MIA_DISABLED Else A := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmStart Or $10000, MIA_DISABLED Or (A Shl 16));
  If SrvRun Then A := 0 Else A := MIA_DISABLED;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmStop Or $10000, MIA_DISABLED Or (A Shl 16));
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, cmKickAll Or $10000, MIA_DISABLED Or (A Shl 16));
  Chk(cmAuto, AutoStartOn);
  Chk(cmListing, CfgListing);
  Chk(cmSearch, CfgSearch);
  Chk(cmPlus, CfgPlus);
  Chk(cmUtf8, CfgUtf8);
End;

Procedure DoStart;
Begin
  SrvPort := CfgPort;
  If OptPort > 0 Then SrvPort := OptPort;
  StartServer;
  If SrvRun Then StatusMsg := 'Serveur Gopher d'#130'marr'#130' sur le port ' + IStr(SrvPort) + '.'
  Else StatusMsg := 'Le serveur ne d'#130'marre pas : ' + SrvMsg + '.';
  WasRun := SrvRun;
End;

Procedure DoStop;
Begin
  If ConnCount > 0 Then
    If Not Ask(IStr(ConnCount) + ' client(s) en cours. Arr'#136'ter le serveur Gopher ?') Then Exit;
  StopServer;
  StatusMsg := 'Serveur Gopher arr'#136't'#130'.';
  WasRun := False;
End;

Function FileOk(F : String) : Boolean;
Begin
  FileOk := PKind(F) = 1;
End;

Procedure OpenClient(Url : String);
Begin
  If Not FileOk('C:\GOPHERCL.EXE') Then MsgErr('Le Client Gopher (C:\GOPHERCL.EXE) n''est pas install'#130'.')
  Else If RunPgm('C:\GOPHERCL.EXE', Url) Then StatusMsg := 'Client Gopher : ' + Url
  Else MsgErr('Impossible de lancer le Client Gopher.');
End;

Procedure OpenPad(F : String);
Begin
  If Not FileOk('C:\NOTEPAD.EXE') Then MsgErr('Le Bloc-notes (C:\NOTEPAD.EXE) n''est pas install'#130'.')
  Else If Not RunPgm('C:\NOTEPAD.EXE', F) Then MsgErr('Impossible de lancer le Bloc-notes.')
  Else StatusMsg := 'Bloc-notes : ' + F;
End;

Procedure PvOpen;
Var I : LongInt; T : Char;
Begin
  I := PvCur;
  If (I < 0) Or (I >= PvN) Then Exit;
  T := PvT[I];
  If (T = 'i') Or (T = '3') Or (T = ' ') Then Exit;
  If Copy(PvS[I], 1, 4) = 'URL:' Then
  Begin
    Msg('Lien Web : ' + Copy(PvS[I], 5, 200) + #10#10'Le Client Gopher l''ouvre dans le Navigateur Web.');
    Exit;
  End;
  If Not PvLocal(I) Then
  Begin
    If Ask('Lien vers un autre serveur : gopher://' + PvH[I] + ':' + IStr(PvP[I]) + '/' + T + Copy(PvS[I], 1, 100) +
           #10#10'L''ouvrir dans le Client Gopher ?') Then
      OpenClient('gopher://' + PvH[I] + ':' + IStr(PvP[I]) + '/' + T + PvS[I]);
    Exit;
  End;
  If T = '7' Then OpenSearch(PvS[I])
  Else
  Begin
    PvGo(PvS[I], '');
    Redraw;
  End;
End;

Procedure ApplySettings;
Var P, OldPort, K : LongInt; R : String;
Begin
  OldPort := CfgPort;
  P := SVal(FieldVal(0), -1);
  If (P < 1) Or (P > 65535) Then
  Begin
    MsgErr('Port invalide (1 '#133' 65535).');
    Exit;
  End;
  R := FieldVal(1);
  While (Length(R) > 3) And (R[Length(R)] = '\') Do Delete(R, Length(R), 1);
  If R = '' Then
  Begin
    MsgErr('Donnez le dossier publi'#130'.');
    Exit;
  End;
  If Not PIsDir(R) Then
  Begin
    If Not Ask('Le dossier ' + R + ' n''existe pas. Le cr'#130'er avec le site d''exemple ?') Then Exit;
    If Not CreateSample(R) Then
    Begin
      MsgErr('Impossible de cr'#130'er ' + R + '.');
      Exit;
    End;
  End;
  CfgPort := P;
  CfgRoot := R;
  CfgHost := FieldVal(2);
  For K := 1 To Length(CfgHost) Do If (CfgHost[K] <= ' ') Or (CfgHost[K] = #9) Then CfgHost[K] := '-';
  CfgMaxConn := SVal(FieldVal(3), CfgMaxConn);
  CfgIdle := SVal(FieldVal(4), CfgIdle);
  CfgAdmin := FieldVal(5);
  CfgListing := Checked(idCtl + 30);
  CfgSearch := Checked(idCtl + 31);
  CfgPlus := Checked(idCtl + 32);
  CfgUtf8 := Checked(idCtl + 33);
  CfgLog := Checked(idCtl + 34);
  If (CfgMaxConn < 1) Or (CfgMaxConn > MaxConn) Then CfgMaxConn := MaxConn;
  If (CfgIdle < 10) Or (CfgIdle > 3600) Then CfgIdle := 60;
  If Not CfgSave Then
  Begin
    MsgErr('Impossible d'''#130'crire ' + DataDir + '\GOPHSRV.CFG.');
    Exit;
  End;
  SrvRoot := RootDir;
  LogMsg('Param'#138'tres modifi'#130's (dossier publi'#130' ' + RootDir + ').');
  StatusMsg := 'Param'#138'tres enregistr'#130's.';
  If SrvRun And (CfgPort <> OldPort) And (OptPort = 0) Then
    If Ask('Le port a chang'#130'. Red'#130'marrer le serveur Gopher maintenant ?') Then
    Begin
      StopServer;
      DoStart;
    End;
  BuildPanel;
  MenuState;
End;

Procedure ToggleOpt(Var B : Boolean; Nm : String);
Begin
  B := Not B;
  Dummy := Ord(CfgSave);
  If B Then StatusMsg := Nm + ' : oui.' Else StatusMsg := Nm + ' : non.';
  If SelKind = nkSettings Then BuildPanel;
End;

Procedure MapCmd(Cmd : LongInt);
Var I : LongInt; S : String;
Begin
  I := LSel;
  Case Cmd Of
    cmMapLink : OpenLink(-1);
    cmMapText : OpenText(-1);
    cmMapEdit :
      If I < 0 Then Msg('Choisissez d''abord une ligne du gophermap.')
      Else If Pos(#9, MapL[I]) > 0 Then OpenLink(I)
      Else OpenText(I);
    cmMapDel :
      If I >= 0 Then
      Begin
        While I < MapN - 1 Do
        Begin
          MapL[I] := MapL[I + 1];
          Inc(I);
        End;
        Dec(MapN);
        MapDirty := True;
        BuildPanel;
      End;
    cmMapUp, cmMapDown :
      If I >= 0 Then
      Begin
        If (Cmd = cmMapUp) And (I > 0) Then
        Begin
          S := MapL[I]; MapL[I] := MapL[I - 1]; MapL[I - 1] := S;
          Dec(I);
        End
        Else If (Cmd = cmMapDown) And (I < MapN - 1) Then
        Begin
          S := MapL[I]; MapL[I] := MapL[I + 1]; MapL[I + 1] := S;
          Inc(I);
        End;
        MapDirty := True;
        FillList;
        Dummy := WinSendMsg(ListH, LM_SELECTITEM, I, 1);
        Redraw;
      End;
    cmMapSave :
      If MapSave Then
      Begin
        StatusMsg := 'Gophermap enregistr'#130' : ' + MapName;
        BuildPanel;
      End
      Else MsgErr('Impossible d'''#130'crire ' + MapName + '.');
    cmMapReload :
      If (Not MapDirty) Or Ask('Abandonner les modifications du gophermap ?') Then
      Begin
        Dummy := Ord(MapLoad(MapSel));
        BuildPanel;
      End;
    cmMapDir :
      If (Not MapDirty) Or Ask('Abandonner les modifications du gophermap ?') Then OpenMapDir;
  End;
End;

Procedure DoCmd(Cmd : LongInt);
Var I : LongInt; F, Sel : String;
Begin
  Case Cmd Of
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmPadMap :
      Begin
        If SelKind = nkMap Then
        Begin
          If MapDirty Then
          Begin
            If Not Ask('Enregistrer le gophermap avant de l''ouvrir dans le Bloc-notes ?') Then Exit;
            If Not MapSave Then
            Begin
              MsgErr('Impossible d'''#130'crire ' + MapName + '.');
              Exit;
            End;
          End;
          F := MapName;
        End
        Else F := MapFile(RootDir);
        If F = '' Then MsgErr('Le dossier publi'#130' n''a pas de gophermap (Site -> Editeur de gophermap).')
        Else OpenPad(F);
      End;
    cmPadLog : OpenPad(DataDir + '\GOPHSRV.LOG');
    cmStart : DoStart;
    cmStop : DoStop;
    cmRestart :
      Begin
        If SrvRun Then StopServer;
        DoStart;
      End;
    cmKick :
      If SelKind = nkConn Then
      Begin
        I := LSel;
        If (I < 0) Or (LKey[I] < 0) Then Msg('Choisissez d''abord une connexion dans la liste.')
        Else QPush(qKick, LKey[I]);
      End;
    cmKickAll : If SrvRun Then QPush(qKickAll, 0);
    cmClient :
      If (SelKind = nkPreview) And (PvCur >= 0) And (PvCur < PvN) And (PvT[PvCur] <> 'i') And (PvT[PvCur] <> '3') And
         (Copy(PvS[PvCur], 1, 4) <> 'URL:') Then
        OpenClient('gopher://' + PvH[PvCur] + ':' + IStr(PvP[PvCur]) + '/' + PvT[PvCur] + PvS[PvCur])
      Else If SelKind = nkPreview Then OpenClient(SelfUrl('1', PvSel))
      Else OpenClient(SelfUrl('1', '/'));
    cmSettings : GoNode(nkSettings);
    cmPvHome :
      Begin
        PvGo('/', '');
        Redraw;
      End;
    cmPvBack :
      If PvHistN > 0 Then
      Begin
        Dec(PvHistN);
        PvLoad(PvHist[PvHistN], '');
        Redraw;
      End;
    cmPvOpen : PvOpen;
    cmNewDir :
      Begin
        Sel := '/';
        I := LSel;
        If (SelKind = nkFolders) And (I >= 0) And (LKey[I] >= 0) And (LKey[I] < FoldN) Then Sel := FoldSel[LKey[I]];
        OpenNewDir(Sel);
      End;
    cmEditMap, cmFoldPv :
      Begin
        I := LSel;
        Sel := '/';
        If (I >= 0) And (LKey[I] >= 0) And (LKey[I] < FoldN) Then Sel := FoldSel[LKey[I]];
        If Cmd = cmFoldPv Then
        Begin
          PvGo(Sel, '');
          GoNode(nkPreview);
        End
        Else If (Not MapDirty) Or Ask('Abandonner les modifications du gophermap ouvert ?') Then
        Begin
          If MapLoad(Sel) Then GoNode(nkMap);
        End;
      End;
    cmMapLink, cmMapText, cmMapEdit, cmMapDel, cmMapUp, cmMapDown, cmMapSave, cmMapReload, cmMapDir :
      If SelKind = nkMap Then MapCmd(Cmd) Else GoNode(nkMap);
    cmSample :
      If Ask('Recr'#130'er le site d''exemple dans ' + RootDir + ' ? Les fichiers d''exemple sont r'#130#130'crits ; ' +
             'vos autres fichiers restent.') Then
      Begin
        If CreateSample(RootDir) Then
        Begin
          StatusMsg := 'Site d''exemple '#130'crit dans ' + RootDir + '.';
          LogMsg(StatusMsg);
        End
        Else MsgErr('Impossible d'''#130'crire le site d''exemple dans ' + RootDir + '.');
        If SelKind = nkPreview Then PvLoad(PvSel, '');
        If SelKind = nkMap Then Dummy := Ord(MapLoad(MapSel));
        BuildPanel;
      End;
    cmRefresh :
      Begin
        If SelKind = nkPreview Then PvLoad(PvSel, PvQuery);
        If SelKind = nkMap Then DoCmd(cmMapReload) Else BuildPanel;
      End;
    cmAuto :
      Begin
        If Not SetAutoStart(Not AutoStartOn) Then MsgErr('Impossible de modifier ' + CfgSysPath + '.')
        Else If AutoStartOn Then
        Begin
          StatusMsg := 'Le serveur Gopher d'#130'marrera avec OS2-Zero (RUN= dans CONFIG.SYS).';
          LogMsg('Ligne RUN= ajout'#130'e dans ' + CfgSysPath + '.');
        End
        Else
        Begin
          StatusMsg := 'Le serveur Gopher ne d'#130'marrera plus avec OS2-Zero.';
          LogMsg('Ligne RUN= enlev'#130'e de ' + CfgSysPath + '.');
        End;
        If SelKind = nkServer Then BuildPanel;
      End;
    cmListing : ToggleOpt(CfgListing, 'Listes automatiques');
    cmSearch : ToggleOpt(CfgSearch, 'Recherche plein texte');
    cmPlus : ToggleOpt(CfgPlus, 'Gopher+');
    cmUtf8 : ToggleOpt(CfgUtf8, 'Texte en UTF-8');
    cmApply : ApplySettings;
    cmStatReset :
      Begin
        StatsReset;
        BuildPanel;
      End;
    cmHelp :
      Msg('Serveur Gopher : publie le dossier ' + RootDir + ' dans l''espace Gopher (port ' + IStr(SrvPort) + '). ' +
          'Chaque dossier est un menu (gophermap ou liste). Aper'#135'u : le menu tel qu''un client le voit. ' +
          'Fermer la fen'#136'tre arr'#136'te le serveur.');
    cmProto : OpenHelpText(False);
    cmArch : OpenHelpText(True);
    cmAbout :
      Msg('Serveur Gopher d''OS2-Zero, version ' + AppVer + '.'#10 +
          'Gopher (RFC 1436) : menus, gophermap, textes, binaires, recherche plein texte, Gopher+ minimal. ' +
          'Ecrit en Pascal (OS2PC).');
  Else
    If (Cmd > cmNode0) And (Cmd <= cmNode0 + nkSettings) Then
    Begin
      If (Cmd - cmNode0 = nkPreview) And (PvN = 0) Then PvLoad('/', '');
      GoNode(Cmd - cmNode0);
    End;
  End;
  If ((Cmd = cmStart) Or (Cmd = cmStop) Or (Cmd = cmRestart)) And (SelKind = nkServer) Then BuildPanel;
  MenuState;
  Redraw;
End;

{ ==================================================================== }
{ Souris, clavier, minuterie                                            }
{ ==================================================================== }

Procedure Click(X, Y : LongInt; Dbl : Boolean);
Var I, Lx, Mid : LongInt;
Begin
  { barre d'outils }
  If Y < TbH Then
  Begin
    If (Y >= 4) And (Y <= TbH - 5) Then
    Begin
      If (X >= 6) And (X < 32) Then DoCmd(cmStart)
      Else If (X >= 34) And (X < 60) Then DoCmd(cmStop)
      Else If (X >= 62) And (X < 88) Then DoCmd(cmRestart)
      Else If (X >= 98) And (X < 124) Then DoCmd(cmRefresh)
      Else If (X >= 134) And (X < 160) Then DoCmd(cmNode0 + nkPreview)
      Else If (X >= 162) And (X < 188) Then DoCmd(cmNode0 + nkMap)
      Else If (X >= 190) And (X < 216) Then DoCmd(cmClient);
    End;
    Exit;
  End;
  { arbre }
  If (X < TreeW) And (Y < CH - SbH) Then
  Begin
    I := NTop + (Y - TbH - 4) Div RowH;
    If (I < 0) Or (I >= NNode) Then Exit;
    Lx := 16 + NLev[I] * 16;
    If NKids[I] And (X >= Lx - 16) And (X <= Lx - 4) Then
    Begin
      Toggle;
      Exit;
    End;
    If Dbl And NKids[I] Then Toggle
    Else If I <> NSel Then
    Begin
      If (NKind[I] = nkPreview) And (PvN = 0) Then PvLoad('/', '');
      Select(I);
    End;
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
    Exit;
  End;
  { apercu }
  If (SelKind = nkPreview) And (Y >= PvY0) And (Y <= PvY1) And (X >= PvX0) And (X <= PvX1) Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
    If X >= PvX1 - 16 Then
    Begin
      Mid := PvY0 + (PvY1 - PvY0) Div 2;
      If PvN > PvRows Then Mid := PvY0 + 2 + (PvY1 - PvY0 - 4) * (PvTop + PvRows Div 2) Div PvN;
      If Y < Mid Then PvScroll(-PvRows) Else PvScroll(PvRows);
      Exit;
    End;
    I := PvTop + (Y - PvY0 - 3) Div 18;
    If (I < 0) Or (I >= PvN) Then Exit;
    If (PvT[I] = 'i') Or (PvT[I] = '3') Or (PvT[I] = ' ') Then Exit;
    PvCur := I;
    PvInval;
    If Dbl Then PvOpen;
  End;
End;

Function Key(Mp1, Mp2 : LongInt) : Boolean;
Var Fs, Vk : LongInt;
Begin
  Key := False;
  Fs := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
  If (Fs And KC_KEYUP) <> 0 Then Exit;
  If (Fs And KC_VIRTUALKEY) = 0 Then Exit;
  Key := True;
  If SelKind = nkPreview Then
    Case Vk Of
      VK_UP :
        Begin
          PvMove(-1);
          Exit;
        End;
      VK_DOWN :
        Begin
          PvMove(1);
          Exit;
        End;
      VK_PAGEUP :
        Begin
          PvScroll(-PvRows);
          Exit;
        End;
      VK_PAGEDOWN :
        Begin
          PvScroll(PvRows);
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          PvOpen;
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          DoCmd(cmPvBack);
          Exit;
        End;
    End;
  Case Vk Of
    VK_UP : If NSel > 0 Then Select(NSel - 1);
    VK_DOWN : If NSel < NNode - 1 Then Select(NSel + 1);
    VK_HOME : Select(0);
    VK_END : Select(NNode - 1);
    VK_RIGHT : If Not ExpServer Then Toggle;
    VK_LEFT : If ExpServer Then Toggle;
    VK_F1 : DoCmd(cmHelp);
    VK_F3 : DoCmd(cmQuit);
    VK_F5 : DoCmd(cmRefresh);
  Else
    Key := False;
  End;
End;

{ une fois par seconde : rien de lourd (les listes ne changent que les
  lignes modifiees ; pas de rafraichissement sous une boite ouverte) }
Procedure Tick;
Begin
  Inc(TickN);
  If WasRun <> SrvRun Then
  Begin
    WasRun := SrvRun;
    If Not SrvRun Then StatusMsg := 'Serveur Gopher arr'#136't'#130' : ' + SrvMsg;
    MenuState;
    BuildPanel;
    Exit;
  End;
  If DlgFr <> 0 Then Exit;
  InvalBand(0, 0, CW, TbH);
  InvalBand(0, CH - SbH, CW, CH);
  Case SelKind Of
    nkServer : InvalBand(PanX0, PanY0, PanX1 + 1, PanY0 + 190);
    nkStats :
      Begin
        InvalBand(PanX0, PanY0, PanX1 + 1, PanY0 + 134);
        If TickN Mod 2 = 0 Then FillList;
      End;
    nkConn :
      Begin
        FillList; FillDetail;
      End;
    nkLog :
      If LastLogSeq <> LogSeq Then
      Begin
        LastLogSeq := LogSeq;
        FillList;
        If NCur > 0 Then Dummy := WinSendMsg(ListH, LM_SETTOPINDEX, MaxI(0, NCur - 12), 0);
      End;
  End;
End;

Function ClientProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg_ Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        Layout;
      End;
    WM_PAINT : Paint(H);
    WM_BUTTON1DOWN :
      Begin
        Click(SW16(Mp1), CH - 1 - SW16(Mp1 Shr 16), False);
        ClientProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        Click(SW16(Mp1), CH - 1 - SW16(Mp1 Shr 16), True);
        ClientProc := 1;
      End;
    WM_CHAR :
      If Key(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
    WM_COMMAND :
      If (Mp1 And $FFFF) = idAutoChk Then
      Begin
        If AutoStartOn <> Checked(idAutoChk) Then DoCmd(cmAuto);
      End
      Else DoCmd(Mp1 And $FFFF);
    WM_CONTROL :
      If (Mp1 And $FFFF) = idList Then
      Begin
        If ((Mp1 Shr 16) And $FFFF) = LN_SELECT Then FillDetail
        Else If ((Mp1 Shr 16) And $FFFF) = LN_ENTER Then
          Case SelKind Of
            nkFolders : DoCmd(cmFoldPv);
            nkMap : DoCmd(cmMapEdit);
          End;
      End
      Else If ((Mp1 And $FFFF) = idAutoChk) And (((Mp1 Shr 16) And $FFFF) = 1) Then
      Begin
        If AutoStartOn <> Checked(idAutoChk) Then DoCmd(cmAuto);
      End;
    WM_TIMER : Tick;
    WM_CLOSE :
      Begin
        If MapDirty Then
          If Ask('Le gophermap de ' + MapSel + ' a '#130't'#130' modifi'#130'. L''enregistrer avant de quitter ?') Then
            Dummy := Ord(MapSave);
        If SrvRun And (ConnCount > 0) Then
          If Not Ask(IStr(ConnCount) + ' client(s) en cours. Fermer le Serveur Gopher (le serveur s''arr'#136'te) ?') Then
            Exit;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    ClientProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MenuClose(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := (Count Shr 8) And 255;
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure Sep;
Begin
  MnItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 90, '~Fichier');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmPadMap, 'Ouvrir le ~gophermap dans le Bloc-notes');
  MnItem(MIS_TEXT, 0, cmPadLog, 'Ouvrir le ~journal dans le Bloc-notes');
  Sep;
  MnItem(MIS_TEXT, 0, cmQuit, '~Quitter' + #9 + 'F3');
  MenuClose(H1, 4);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 91, '~Serveur');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmStart, '~D'#130'marrer');
  MnItem(MIS_TEXT, 0, cmStop, '~Arr'#136'ter');
  MnItem(MIS_TEXT, 0, cmRestart, '~Red'#130'marrer');
  Sep;
  MnItem(MIS_TEXT, 0, cmKickAll, '~Tout d'#130'connecter');
  MnItem(MIS_TEXT, 0, cmClient, 'Ouvrir dans le ~Client Gopher');
  Sep;
  MnItem(MIS_TEXT, 0, cmSettings, '~Param'#138'tres...');
  MenuClose(H1, 8);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 92, 'S~ite');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmNode0 + nkPreview, '~Aper'#135'u du menu');
  MnItem(MIS_TEXT, 0, cmNode0 + nkFolders, '~Dossiers publi'#130's');
  MnItem(MIS_TEXT, 0, cmNode0 + nkMap, '~Editeur de gophermap');
  Sep;
  MnItem(MIS_TEXT, 0, cmNewDir, '~Nouveau dossier...');
  MnItem(MIS_TEXT, 0, cmMapDir, '~Gophermap d''un dossier...');
  Sep;
  MnItem(MIS_TEXT, 0, cmSample, '~Recr'#130'er le site d''exemple...');
  MenuClose(H1, 8);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 93, 'A~ffichage');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmNode0 + nkServer, '~Accueil');
  MnItem(MIS_TEXT, 0, cmNode0 + nkConn, '~Connexions');
  MnItem(MIS_TEXT, 0, cmNode0 + nkStats, '~Statistiques');
  MnItem(MIS_TEXT, 0, cmNode0 + nkLog, '~Journal');
  Sep;
  MnItem(MIS_TEXT, 0, cmRefresh, 'A~ctualiser' + #9 + 'F5');
  MenuClose(H1, 6);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 94, '~Options');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmAuto, '~D'#130'marrer avec OS2-Zero (CONFIG.SYS)');
  Sep;
  MnItem(MIS_TEXT, 0, cmListing, '~Listes automatiques');
  MnItem(MIS_TEXT, 0, cmSearch, '~Recherche plein texte (type 7)');
  MnItem(MIS_TEXT, 0, cmPlus, '~Gopher+');
  MnItem(MIS_TEXT, 0, cmUtf8, '~Texte en UTF-8');
  MenuClose(H1, 6);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 95, '~Aide');
  H1 := MenuOpen;
  MnItem(MIS_TEXT, 0, cmHelp, '~Utilisation' + #9 + 'F1');
  MnItem(MIS_TEXT, 0, cmProto, '~Protocole Gopher...');
  MnItem(MIS_TEXT, 0, cmArch, 'A~rchitecture...');
  Sep;
  MnItem(MIS_TEXT, 0, cmAbout, '~A propos du Serveur Gopher');
  MenuClose(H1, 5);
  MenuClose(H0, 6);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure RunWindow;
Var Fl, Sw, Sh, Fw, Fh : LongInt;
Begin
  If Not NetOk Then NetOk := PNetInit;
  ExpServer := True;
  SelKind := nkServer;
  StatusMsg := 'Pr'#136't.';
  NCtl := 0; DlgFr := 0; TickN := 0; LastLogSeq := -1; PvN := 0; PvHistN := 0; PvSel := '/'; PvQuery := '';
  MapN := 0; MapSel := '/'; MapName := ''; MapDirty := False; MapNew := False; FoldN := 0; MapEdit := -1;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('GOPHSRVCONSOLE'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('GophSrvDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GOPHSRVCONSOLE'), Z2('Serveur Gopher'), 0, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Exit;
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 640); Fh := MinI(Sh - 24, 456);
  If Sw >= 800 Then
  Begin
    Fw := 720; Fh := MinI(Sh - 40, 520);
  End;
  CW := Fw - 8; CH := Fh - 48;
  TreeW := 160;
  { le serveur demarre avec la fenetre (et s'arrete avec elle) }
  DoStart;
  Dummy := Ord(MapLoad('/'));
  { /MIN : placer d'abord la fenetre a sa vraie taille (PMWIN retient
    cette position pour Restaurer), puis la reduire }
  If OptMin Then Fl := SWP_SIZE Or SWP_MOVE
  Else Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh, Fl);
  If OptMin Then Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  BuildTree;
  Select(0);
  MenuState;
  Dummy := WinStartTimer(Hab, Client, 1, 1000);
  If Not OptMin Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  While WinGetMsg(Hab, LongInt(@GQmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@GQmsg));
  Dummy := WinStopTimer(Hab, Client, 1);
  StopServer;
  Dummy := WinDestroyWindow(Frame);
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
  If SrvMsg <> '' Then WriteLn('GOPHSRV : ', SrvMsg);
  {$ENDIF}
END.
