{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: ZeroSMB - serveur de fichiers SMB2/SMB3 d'OS2-Zero,
                compatible Windows (Explorateur, NET USE), Samba
                (smbclient) et impacket : des dossiers d'OS2-Zero
                partages sur le reseau, toujours avec un compte et un mot
                de passe (NTLMv2), messages signes, chiffrement SMB3.
}

Program ZeroSMB;

{$R-,S-,I-}

{ Compilation : OS2PC ZEROSMB.PAS ZEROSMB.EXE

  ZeroSMB est le serveur de fichiers "a la Windows" d'OS2-Zero (groupe
  Outils reseau du bureau). Tout le code est ici : SMB2/SMB3, NTLMv2 dans
  SPNEGO, signature, chiffrement, DCE/RPC de srvsvc et la fenetre de PM.

    ZEROSMB               fenetre du serveur (menus deroulants d'OS/2) ;
    ZEROSMB /START        la meme fenetre, serveur demarre tout de suite
                          (ligne RUN=C:\ZEROSMB.EXE /START de CONFIG.SYS :
                          Options -> Demarrer avec OS/2 ; le programme
                          attend alors le bureau) ;
    ZEROSMB /MIN          fenetre reduite (avec /START) ;
    ZEROSMB /PORT:n       port d'ecoute (445 par defaut), pour cette fois ;
    ZEROSMB /ADDUSER:nom /PASSWORD:motdepasse
                          cree ou change un compte puis quitte ;
    ZEROSMB /DELUSER:nom  supprime un compte puis quitte ;
    ZEROSMB /SHARE:NOM=dossier[,R|W]
                          cree ou change un partage (R : lecture seule,
                          W : lecture et ecriture) puis quitte ;
    ZEROSMB /UNSHARE:NOM  supprime un partage puis quitte ;
    ZEROSMB /RIGHT:NOM,compte,R|W|N
                          droit d'un compte sur un partage puis quitte ;
    ZEROSMB /SET:cle=valeur
                          un reglage de ZEROSMB.INI puis quitte ;
    ZEROSMB /TEST         essais internes (vecteurs connus des algorithmes,
                          chemins, noms Unicode) sur la sortie standard ;
                          /TEST:COM1 : copie sur le port serie (lancement
                          sans console) ; code de sortie 0 si tout
                          reussit ;
    ZEROSMB /AUDIT        verification de la securite (comme Aide ->
                          Verifier la securite) ;
    ZEROSMB /?            aide des parametres (sans fenetre).

  Aucun processus ne tourne si le programme n'est pas lance : le serveur
  est un fil (DosCreateThread) du programme et s'arrete avec lui. Il
  n'est lance au demarrage d'OS/2 que si CONFIG.SYS contient la ligne
  RUN= (aucune par defaut).

  Protocole (MS-SMB2) : TCP 445 (transport direct : longueur de 24 bits
  devant chaque message) et, en option, 139 (session NetBIOS : demande de
  session acceptee, meme cadre ensuite).
    - SMB1 n'est jamais servi : une negociation SMB1 (premier message de
      Windows XP a 10, d'impacket) recoit la reponse SMB2 qui fait passer
      le client a SMB2 ("SMB 2.???" -> 02FF), sinon la connexion est
      fermee, comme Windows Server ;
    - dialectes 2.0.2, 2.1, 3.0, 3.0.2 et 3.1.1 (minimum reglable) ;
      3.1.1 : contextes de negociation (integrite de la pre-
      authentification SHA-512, chiffrement AES-128-GCM ou AES-128-CCM,
      signature AES-CMAC) ;
    - SESSION_SETUP : SPNEGO (RFC 4178) et NTLMSSP NTLMv2 seulement (ni
      LM, ni NTLMv1, ni anonyme, ni invite), MIC verifie, mechListMIC ;
    - signature : HMAC-SHA256 (2.x), AES-128-CMAC (3.x, cle SP800-108),
      exigee par defaut ; chiffrement : en-tete de transformation SMB3,
      AES-128-CCM (3.0, 3.0.2) ou AES-128-GCM (3.1.1), exigeable ;
    - commandes : NEGOTIATE, SESSION_SETUP, LOGOFF, TREE_CONNECT,
      TREE_DISCONNECT, CREATE, CLOSE, FLUSH, READ, WRITE, LOCK, IOCTL
      (FSCTL_VALIDATE_NEGOTIATE_INFO, FSCTL_PIPE_TRANSCEIVE ; DFS refuse),
      CANCEL, ECHO, QUERY_DIRECTORY, CHANGE_NOTIFY (non pris en charge),
      QUERY_INFO, SET_INFO ; requetes composees (compound) ;
    - IPC$ : tube \PIPE\srvsvc, DCE/RPC (bind, NetrShareEnum,
      NetrShareGetInfo, NetrServerGetInfo) : liste des partages pour
      l'Explorateur de Windows et "smbclient -L".

  Fichiers partages : chaque partage est un dossier d'OS2-Zero (C:, D:,
  HPFS, NTFS, FAT32...). Noms en Unicode (UTF-16) cote reseau, en page
  de code 850 cote OS/2 ; un nom qui n'a pas d'equivalent en 850 est
  refuse. Le chemin demande est verifie avant tout acces : pas de "..",
  pas de ".", pas de chemin absolu ni d'unite, pas de nom de peripherique
  (CON, NUL, COM1, LPT1, CLOCK$...), pas de caracteres generiques ni de
  flux (":") : il reste toujours sous le dossier du partage. Chaque
  partage est en lecture seule ou en lecture et ecriture, et chaque
  compte y a un droit (aucun, lecture, lecture et ecriture).

  Comptes : aucun partage n'est offert sans compte. Tant qu'aucun compte
  n'existe, le serveur refuse de demarrer (fenetre et journal le disent) ;
  si le dernier compte est supprime pendant qu'il tourne, toute ouverture
  de session recoit STATUS_ACCESS_DENIED. Pas de compte invite. Mot de
  passe : 8 caracteres au moins, lettres et chiffres ; il n'est jamais
  enregistre : ZEROSMB.USR garde le hachage NT (MD4, ce que NTLM exige),
  chiffre par une cle aleatoire de 128 bits (ZEROSMB.KEY, creee au premier
  demarrage) et scelle (HMAC-SHA256). Verrouillage d'une adresse et d'un
  compte apres plusieurs echecs (nombre et duree reglables), une seconde
  d'attente apres chaque echec.

  Fichiers : C:\ZEROSMB\ZEROSMB.INI (reglages et partages), ZEROSMB.USR
  (comptes), ZEROSMB.KEY (cle), ZEROSMB.LOG (journal) ; D:\ZEROSMB si C:
  n'est pas accessible en ecriture (CD-ROM d'OS2-Zero).

  Un serveur en marche relit ZEROSMB.USR et ZEROSMB.INI quand un autre
  programme les change (ZEROSMB /ADDUSER... lance dans une Fenetre OS/2) :
  date et taille comparees toutes les 2 secondes ; les sessions d'un
  compte supprime sont fermees ; le port ne change qu'au demarrage
  suivant.

  Fils d'execution : le fil de PM (fenetre, menus, boites) et le fil du
  serveur, qui sert toutes les connexions (16 au plus) par une boucle
  select (bsdselect de TCPIP32) : sockets non bloquantes, un tampon de
  reception par connexion, file d'envoi. Les deux fils sont cooperatifs
  (PM n'est pas preempte) : le fil du serveur rend la main dans select et
  pendant les longues listes de fichiers ; la fenetre ne gele jamais.
  Consequence : une fonction de PM qui attend dans une boucle de messages
  (WinMessageBox) laisse tourner le serveur, qui se sert des tampons Z et
  Z2 ; les boites de message ont donc leurs propres tampons (Ask).

  Sous Free Pascal (Linux), le meme source donne le serveur pour les
  essais (sans fenetre ; dossier de donnees zsmbdata, partages par
  /SHARE:). }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  DefPort = 445;
  MaxUsers = 32;
  MaxShares = 32;
  MaxIpTrack = 32;
  MaxConn = 16;
  MaxSess = 32;
  MaxTree = 64;
  MaxOpen = 256;
  MaxLocks = 64;
  MaxIo = 65536;            { lecture, ecriture et transaction au plus }
  RxCap = 73728;            { un message SMB2 (et l'en-tete de transformation) }
  Crlf = #13#10;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;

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
Function DosSetFileSize(H, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosResetBuffer(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFileInfo(H, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetPathInfo(PName, Level, PInfo, Cb, Flags : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSInfo(Disk, Level, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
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

Var
  ZBuf, ZBuf2 : Array[0..299] Of Byte;

{ chaine -> chaine C (deux tampons : deux chaines dans un meme appel) ;
  le fil du serveur et celui de PM sont cooperatifs : un appel n'est
  jamais interrompu entre Z() et l'appel qui lit le tampon }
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

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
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

Function HexBytes(P : PBytes; N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To N - 1 Do If Length(S) < 250 Then S := S + HexB(P^[K]);
  HexBytes := S;
End;

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (UpCase(C) >= 'A') And (UpCase(C) <= 'F') Then HexVal := Ord(UpCase(C)) - 55
  Else HexVal := -1;
End;

{ chaine hexadecimale -> octets ; Faux si elle n'a pas N octets }
Function HexTo(S : String; P : PBytes; N : LongInt) : Boolean;
Var K, A, B : LongInt;
Begin
  HexTo := False;
  If Length(S) <> N * 2 Then Exit;
  For K := 0 To N - 1 Do
  Begin
    A := HexVal(S[K * 2 + 1]); B := HexVal(S[K * 2 + 2]);
    If (A < 0) Or (B < 0) Then Exit;
    P^[K] := A * 16 + B;
  End;
  HexTo := True;
End;

{ decalage logique a droite (1 <= N <= 31) }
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

{ comparaison non signee : A < B }
Function ULess(A, B : LongInt) : Boolean;
Begin
  ULess := (A Xor LongInt($80000000)) < (B Xor LongInt($80000000));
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

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := (V Shr 24) And 255; P^[O + 1] := (V Shr 16) And 255;
  P^[O + 2] := (V Shr 8) And 255; P^[O + 3] := V And 255;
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

Procedure UnixToDos(U : LongInt; Var Dt, Tm : LongInt);
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  UnixSplit(U, Y, Mo, D, H, Mi, S);
  If Y < 1980 Then
  Begin
    Y := 1980; Mo := 1; D := 1; H := 0; Mi := 0; S := 0;
  End;
  If Y > 2107 Then Y := 2107;
  Dt := ((Y - 1980) Shl 9) Or (Mo Shl 5) Or D;
  Tm := (H Shl 11) Or (Mi Shl 5) Or (S Div 2);
End;

{ secondes Unix -> FILETIME (100 ns depuis 1601), 8 octets en P }
Procedure FileTimeOf(U : LongInt; P : PBytes);
Var V : Array[0..7] Of LongInt; Acc : Array[0..10] Of LongInt; M : Array[0..2] Of LongInt;
    K, J, C, T : LongInt;
Begin
  { secondes depuis 1601 = secondes Unix + 11644473600 (2B6109100h) }
  V[0] := $00; V[1] := $91; V[2] := $10; V[3] := $B6; V[4] := $02; V[5] := 0; V[6] := 0; V[7] := 0;
  C := 0;
  For K := 0 To 7 Do
  Begin
    If K < 4 Then T := V[K] + ((U Shr (K * 8)) And 255) + C Else T := V[K] + C;
    V[K] := T And 255; C := T Shr 8;
  End;
  { fois 10 000 000 (989680h) }
  M[0] := $80; M[1] := $96; M[2] := $98;
  For K := 0 To 10 Do Acc[K] := 0;
  For K := 0 To 7 Do
    For J := 0 To 2 Do Acc[K + J] := Acc[K + J] + V[K] * M[J];
  C := 0;
  For K := 0 To 7 Do
  Begin
    T := Acc[K] + C;
    P^[K] := T And 255;
    C := T Shr 8;
  End;
End;

{ FILETIME (8 octets) -> secondes Unix ; 0 ou -1 (pas de changement) : -1 }
Function UnixOfFileTime(P : PBytes) : LongInt;
Var W : Array[0..3] Of LongInt; K, R, Q, A, B : LongInt; Allz, All1 : Boolean;
Begin
  Allz := True; All1 := True;
  For K := 0 To 7 Do
  Begin
    If P^[K] <> 0 Then Allz := False;
    If P^[K] <> 255 Then All1 := False;
  End;
  If Allz Or All1 Then
  Begin
    UnixOfFileTime := -1;
    Exit;
  End;
  { mots de 16 bits, poids fort d'abord ; division par 10 000 000 en deux
    temps (10 000 puis 1 000) : restes toujours < 2^16 * 10^4 }
  For K := 0 To 3 Do W[K] := G16(P, (3 - K) * 2);
  R := 0;
  For K := 0 To 3 Do
  Begin
    A := R * 65536 + W[K];
    { A < 10000 * 65536 + 65536 : tient dans 31 bits }
    W[K] := A Div 10000; R := A Mod 10000;
  End;
  R := 0;
  For K := 0 To 3 Do
  Begin
    A := R * 65536 + W[K];
    W[K] := A Div 1000; R := A Mod 1000;
  End;
  { secondes depuis 1601 (35 bits au plus pour les dates utiles) }
  Q := W[2] * 65536 + W[3];       { 32 bits bas (peut etre negatif) }
  B := W[1];                      { bits 32 a 47 }
  { moins 11644473600 = 2 * 2^32 + B6109100h }
  B := B - 2;
  If ULess(Q, LongInt($B6109100)) Then Dec(B);
  Q := Q - LongInt($B6109100);
  If B < 0 Then UnixOfFileTime := 0
  Else If (B > 0) Or (Q < 0) Then UnixOfFileTime := $7FFFFFFF
  Else UnixOfFileTime := Q;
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

{ retirer N octets du debut }
Procedure BufDrop(Var B : TBuf; N : LongInt);
Begin
  If N >= B.Len Then B.Len := 0
  Else If N > 0 Then
  Begin
    Move(B.P^[N], B.P^[0], B.Len - N);
    B.Len := B.Len - N;
  End;
End;

{ ==================================================================== }
{ Fichiers (OS/2 : Dos* ; Linux : appels POSIX)                         }
{ ==================================================================== }

Const
  { codes d'erreur d'OS/2 rendus par les fonctions P* }
  ER_NONE = 0; ER_NOFILE = 2; ER_NOPATH = 3; ER_DENIED = 5; ER_HANDLE = 6; ER_EXISTS = 80;
  ER_DISKFULL = 112; ER_NOTEMPTY = 145; ER_BADNAME = 123; ER_OTHER = 31;
  FA_RO = 1; FA_HIDDEN = 2; FA_SYSTEM = 4; FA_DIR = $10; FA_ARCH = $20;

Type
  { etat d'un fichier ou d'un dossier }
  TStat = Record
    Attr, Size, CTime, ATime, MTime : LongInt;     { temps : secondes Unix }
  End;

{$IFNDEF OS2PC}
Function LxName(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = '\' Then S[K] := '/';
  LxName := S;
End;

Function LxErr : LongInt;
Var E : LongInt;
Begin
  E := fpGetErrno;
  Case E Of
    ESysENOENT : LxErr := ER_NOFILE;
    ESysENOTDIR : LxErr := ER_NOPATH;
    ESysEACCES, ESysEPERM, ESysEROFS : LxErr := ER_DENIED;
    ESysEEXIST : LxErr := ER_EXISTS;
    ESysENOSPC : LxErr := ER_DISKFULL;
    ESysENOTEMPTY : LxErr := ER_NOTEMPTY;
  Else
    LxErr := ER_OTHER;
  End;
End;
{$ENDIF}

Function PStat(Name : String; Var St : TStat) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; R : LongInt;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  R := DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24);
  If R <> 0 Then
  Begin
    If R = 3 Then PStat := ER_NOPATH Else PStat := ER_NOFILE;
    Exit;
  End;
  St.CTime := DosToUnix(G16(@B, 0), G16(@B, 2));
  St.ATime := DosToUnix(G16(@B, 4), G16(@B, 6));
  St.MTime := DosToUnix(G16(@B, 8), G16(@B, 10));
  If G16(@B, 0) = 0 Then St.CTime := St.MTime;
  If G16(@B, 4) = 0 Then St.ATime := St.MTime;
  St.Size := G32(@B, 12);
  St.Attr := G32(@B, 20) And $37;
  If (St.Attr And FA_DIR) <> 0 Then St.Size := 0;
  PStat := ER_NONE;
End;
{$ELSE}
Var S : Stat;
Begin
  If fpStat(LxName(Name), S) <> 0 Then
  Begin
    PStat := LxErr;
    Exit;
  End;
  St.Attr := 0;
  If fpS_ISDIR(S.st_mode) Then St.Attr := FA_DIR;
  If (S.st_mode And 128) = 0 Then St.Attr := St.Attr Or FA_RO;
  St.Size := S.st_size;
  If St.Attr And FA_DIR <> 0 Then St.Size := 0;
  St.MTime := S.st_mtime; St.ATime := S.st_atime; St.CTime := S.st_ctime;
  PStat := ER_NONE;
End;
{$ENDIF}

{ ouvrir un fichier ; Disp : 1 ouvrir s'il existe, 2 creer (echec s'il
  existe), 3 ouvrir ou creer, 4 remplacer s'il existe, 5 remplacer ou
  creer ; rend un code d'erreur d'OS/2 }
Function PFOpen(Name : String; Wr : Boolean; Disp : LongInt; Var H : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A, Fl, Md, R : LongInt;
Begin
  H := 0; A := 0;
  Case Disp Of
    1 : Fl := $01;
    2 : Fl := $10;
    3 : Fl := $11;
    4 : Fl := $02;
  Else
    Fl := $12;
  End;
  If Wr Then Md := $42 Else Md := $40;
  R := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, Fl, Md, 0);
  If R = 110 Then R := ER_EXISTS;
  PFOpen := R;
End;
{$ELSE}
Var Fl : LongInt;
Begin
  If Wr Then Fl := O_RDWR Else Fl := O_RDONLY;
  Case Disp Of
    2 : Fl := Fl Or O_CREAT Or O_EXCL;
    3 : Fl := Fl Or O_CREAT;
    4 : Fl := Fl Or O_TRUNC;
    5 : Fl := Fl Or O_CREAT Or O_TRUNC;
  End;
  H := fpOpen(LxName(Name), Fl, 420);
  If H < 0 Then PFOpen := LxErr Else PFOpen := ER_NONE;
End;
{$ENDIF}

Procedure PFClose(H : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosClose(H);
  {$ELSE}
  fpClose(H);
  {$ENDIF}
End;

{ lire N octets a la position Off ; rend le nombre lu ou -1 }
Function PFRead(H, Off : LongInt; P : PBytes; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  A := 0;
  If DosSetFilePtr(H, Off, 0, LongInt(@A)) <> 0 Then
  Begin
    PFRead := -1;
    Exit;
  End;
  A := 0;
  If DosRead(H, LongInt(P), N, LongInt(@A)) <> 0 Then PFRead := -1 Else PFRead := A;
End;
{$ELSE}
Begin
  If fpLSeek(H, Off, Seek_Set) < 0 Then PFRead := -1
  Else PFRead := fpRead(H, P^, N);
End;
{$ENDIF}

Function PFSize(H : LongInt) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte;
Begin
  If DosQueryFileInfo(H, 1, LongInt(@B), 24) <> 0 Then PFSize := 0 Else PFSize := G32(@B, 12);
End;
{$ELSE}
Var S : Stat;
Begin
  If fpFStat(H, S) <> 0 Then PFSize := 0 Else PFSize := S.st_size;
End;
{$ENDIF}

Function PFSetSize(H, N : LongInt) : LongInt;
Begin
  {$IFDEF OS2PC}
  PFSetSize := DosSetFileSize(H, N);
  {$ELSE}
  If fpFTruncate(H, N) <> 0 Then PFSetSize := LxErr Else PFSetSize := 0;
  {$ENDIF}
End;

{ ecrire N octets a la position Off (au-dela de la fin : fichier agrandi) ;
  rend le nombre ecrit ou -1 }
Function PFWrite(H, Off : LongInt; P : PBytes; N : LongInt) : LongInt;
{$IFDEF OS2PC}
Var A : LongInt;
Begin
  PFWrite := -1;
  If Off > PFSize(H) Then
    If DosSetFileSize(H, Off) <> 0 Then Exit;
  A := 0;
  If DosSetFilePtr(H, Off, 0, LongInt(@A)) <> 0 Then Exit;
  A := 0;
  If N = 0 Then
  Begin
    PFWrite := 0;
    Exit;
  End;
  If DosWrite(H, LongInt(P), N, LongInt(@A)) <> 0 Then Exit;
  PFWrite := A;
End;
{$ELSE}
Begin
  If fpLSeek(H, Off, Seek_Set) < 0 Then PFWrite := -1
  Else PFWrite := fpWrite(H, P^, N);
End;
{$ENDIF}

Procedure PFFlush(H : LongInt);
Begin
  {$IFDEF OS2PC}
  Dummy := DosResetBuffer(H);
  {$ELSE}
  fpFSync(H);
  {$ENDIF}
End;

Function PMkDir(Name : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  PMkDir := DosCreateDir(Z(Name), 0);
  {$ELSE}
  If fpMkDir(LxName(Name), 493) <> 0 Then PMkDir := LxErr Else PMkDir := 0;
  {$ENDIF}
End;

Function PRmDir(Name : String) : LongInt;
{$IFDEF OS2PC}
Var R : LongInt;
Begin
  R := DosDeleteDir(Z(Name));
  If (R = 5) Or (R = 16) Then R := ER_NOTEMPTY;
  PRmDir := R;
End;
{$ELSE}
Begin
  If fpRmDir(LxName(Name)) <> 0 Then PRmDir := LxErr Else PRmDir := 0;
End;
{$ENDIF}

Function PDelete(Name : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  PDelete := DosDelete(Z(Name));
  {$ELSE}
  If fpUnlink(LxName(Name)) <> 0 Then PDelete := LxErr Else PDelete := 0;
  {$ENDIF}
End;

Function PMove(Src, Dst : String) : LongInt;
Begin
  {$IFDEF OS2PC}
  PMove := DosMove(Z(Src), Z2(Dst));
  {$ELSE}
  If fpRename(LxName(Src), LxName(Dst)) <> 0 Then PMove := LxErr Else PMove := 0;
  {$ENDIF}
End;

{ date de derniere ecriture (Unix, -1 : sans changement) et attributs
  (-1 : sans changement) }
Function PSetInfo(Name : String; MTime, Attr : LongInt) : LongInt;
{$IFDEF OS2PC}
Var B : Array[0..63] Of Byte; D, T, R : LongInt;
Begin
  R := DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24);
  If R <> 0 Then
  Begin
    PSetInfo := R;
    Exit;
  End;
  { FILESTATUS3 : dates de creation et d'acces a zero (inchangees) }
  S16(@B, 0, 0); S16(@B, 2, 0); S16(@B, 4, 0); S16(@B, 6, 0);
  If MTime <> -1 Then
  Begin
    UnixToDos(MTime, D, T);
    S16(@B, 8, D); S16(@B, 10, T);
  End
  Else
  Begin
    S16(@B, 8, 0); S16(@B, 10, 0);
  End;
  If Attr <> -1 Then S32(@B, 20, Attr And $27) Else S32(@B, 20, G32(@B, 20) And $27);
  PSetInfo := DosSetPathInfo(Z(Name), 1, LongInt(@B), 24, 0);
End;
{$ELSE}
Var T : TUTimBuf; St : TStat;
Begin
  PSetInfo := 0;
  If MTime <> -1 Then
  Begin
    T.actime := MTime; T.modtime := MTime;
    If fpUTime(LxName(Name), @T) <> 0 Then PSetInfo := LxErr;
  End;
  If (Attr <> -1) And (PStat(Name, St) = 0) Then
    If (Attr And FA_RO) <> 0 Then fpChmod(LxName(Name), 292) Else fpChmod(LxName(Name), 420);
End;
{$ENDIF}

{ espace d'une unite : unites d'allocation totales et libres, octets par
  unite (Linux : valeurs fixes) }
Procedure PDiskFree(Path : String; Var Total, Free, Unit_ : LongInt);
{$IFDEF OS2PC}
Var B : Array[0..31] Of Byte; D : LongInt;
Begin
  Total := 65536; Free := 32768; Unit_ := 4096;
  If (Length(Path) < 2) Or (Path[2] <> ':') Then Exit;
  D := Ord(UpCase(Path[1])) - 64;
  If DosQueryFSInfo(D, 1, LongInt(@B), 18) <> 0 Then Exit;
  Unit_ := G32(@B, 4) * G16(@B, 16);
  If Unit_ <= 0 Then Unit_ := 512;
  Total := G32(@B, 8); Free := G32(@B, 12);
End;
{$ELSE}
Begin
  Total := 262144; Free := 131072; Unit_ := 4096;
  If Path = '' Then Exit;
End;
{$ENDIF}

{ --- liste d'un dossier --- }
Type
  TFindRec = Record
    Name : String;
    St : TStat;
  End;

Var
  {$IFDEF OS2PC}
  FindBuf : Array[0..4095] Of Byte;
  {$ELSE}
  FindDir : PDir;
  FindPath : String;
  {$ENDIF}
  FindH : LongInt;

Procedure FindTake(Var F : TFindRec);
{$IFDEF OS2PC}
Var K, N : LongInt;
Begin
  F.St.CTime := DosToUnix(G16(@FindBuf, 4), G16(@FindBuf, 6));
  F.St.ATime := DosToUnix(G16(@FindBuf, 8), G16(@FindBuf, 10));
  F.St.MTime := DosToUnix(G16(@FindBuf, 12), G16(@FindBuf, 14));
  If G16(@FindBuf, 4) = 0 Then F.St.CTime := F.St.MTime;
  If G16(@FindBuf, 8) = 0 Then F.St.ATime := F.St.MTime;
  F.St.Size := G32(@FindBuf, 16);
  F.St.Attr := G32(@FindBuf, 24) And $37;
  If (F.St.Attr And FA_DIR) <> 0 Then F.St.Size := 0;
  N := FindBuf[28];
  F.Name := '';
  For K := 0 To N - 1 Do F.Name := F.Name + Chr(FindBuf[29 + K]);
End;
{$ELSE}
Begin
  F.Name := '';
End;
{$ENDIF}

{ premier element du dossier Dir (sans "." ni "..") ; Faux s'il n'y en a pas }
Function PFindFirst(Dir : String; Var F : TFindRec) : Boolean;
{$IFDEF OS2PC}
Var N, R : LongInt; Opened : Boolean;
Begin
  PFindFirst := False;
  If (Dir <> '') And (Dir[Length(Dir)] <> '\') Then Dir := Dir + '\';
  FindH := -1; N := 1;
  R := DosFindFirst(Z(Dir + '*'), LongInt(@FindH), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  { le descripteur reste ouvert meme quand DosFindNext rend "plus de
    fichiers" : toujours le fermer (sinon, un dossier vide par liste et
    les descripteurs du processus s'epuisent) }
  Opened := R = 0;
  While (R = 0) And (N > 0) Do
  Begin
    FindTake(F);
    If (F.Name <> '.') And (F.Name <> '..') Then
    Begin
      PFindFirst := True;
      Exit;
    End;
    N := 1;
    R := DosFindNext(FindH, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
  End;
  If Opened Then Dummy := DosFindClose(FindH);
  FindH := -1;
End;
{$ELSE}
Var E : PDirent;
Begin
  PFindFirst := False;
  FindPath := LxName(Dir);
  If (FindPath <> '') And (FindPath[Length(FindPath)] <> '/') Then FindPath := FindPath + '/';
  FindDir := fpOpenDir(FindPath);
  If FindDir = Nil Then Exit;
  Repeat
    E := fpReadDir(FindDir^);
    If E = Nil Then
    Begin
      fpCloseDir(FindDir^);
      FindDir := Nil;
      Exit;
    End;
    F.Name := StrPas(@E^.d_name[0]);
  Until (F.Name <> '.') And (F.Name <> '..');
  If PStat(FindPath + F.Name, F.St) <> 0 Then F.St.Attr := 0;
  PFindFirst := True;
End;
{$ENDIF}

Function PFindNext(Var F : TFindRec) : Boolean;
{$IFDEF OS2PC}
Var N, R : LongInt;
Begin
  PFindNext := False;
  If FindH = -1 Then Exit;
  Repeat
    N := 1;
    R := DosFindNext(FindH, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    If (R <> 0) Or (N = 0) Then
    Begin
      Dummy := DosFindClose(FindH);
      FindH := -1;
      Exit;
    End;
    FindTake(F);
  Until (F.Name <> '.') And (F.Name <> '..');
  PFindNext := True;
End;
{$ELSE}
Var E : PDirent;
Begin
  PFindNext := False;
  If FindDir = Nil Then Exit;
  Repeat
    E := fpReadDir(FindDir^);
    If E = Nil Then
    Begin
      fpCloseDir(FindDir^);
      FindDir := Nil;
      Exit;
    End;
    F.Name := StrPas(@E^.d_name[0]);
  Until (F.Name <> '.') And (F.Name <> '..');
  If PStat(FindPath + F.Name, F.St) <> 0 Then F.St.Attr := 0;
  PFindNext := True;
End;
{$ENDIF}

Procedure PFindClose;
Begin
  {$IFDEF OS2PC}
  If FindH <> -1 Then Dummy := DosFindClose(FindH);
  FindH := -1;
  {$ELSE}
  If FindDir <> Nil Then fpCloseDir(FindDir^);
  FindDir := Nil;
  {$ENDIF}
End;

{ ==================================================================== }
{ Sockets                                                               }
{ ==================================================================== }

Type
  TFdSet = Array[0..31] Of LongInt;

Var
  MyIpAddr : LongInt;

Function PNetInit : Boolean;
Begin
  {$IFDEF OS2PC}
  PNetInit := Sock_Init = 0;
  { gethostid de TCPIP32 rend l'adresse dans l'ordre du reseau (octets
    en memoire 10 0 2 15) : remise dans l'ordre de l'hote, comme les
    adresses des clients }
  MyIpAddr := SockHostId;
  MyIpAddr := ((MyIpAddr And $FF) Shl 24) Or ((MyIpAddr And $FF00) Shl 8) Or (Sr(MyIpAddr, 8) And $FF00) Or
              (Sr(MyIpAddr, 24) And $FF);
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
  fpShutdown(S, 2);
  fpClose(S);
  {$ENDIF}
End;

Procedure FdClear(Var F : TFdSet);
Var K : LongInt;
Begin
  For K := 0 To 31 Do F[K] := 0;
End;

Procedure FdAdd(Var F : TFdSet; S : LongInt);
Begin
  If (S >= 0) And (S < 1024) Then F[S Shr 5] := F[S Shr 5] Or (1 Shl (S And 31));
End;

Function FdHas(Var F : TFdSet; S : LongInt) : Boolean;
Begin
  FdHas := (S >= 0) And (S < 1024) And (((F[S Shr 5] Shr (S And 31)) And 1) <> 0);
End;

{ attendre qu'une des sockets soit lisible (R) ou inscriptible (W) ;
  MaxFd : plus grand descripteur ; Ms : delai ; rend le nombre de prets }
Function PSelect(Var R, W : TFdSet; MaxFd, Ms : LongInt) : LongInt;
Var K : LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt;
{$ELSE}
    Tv : TTimeVal;
{$ENDIF}
Begin
  {$IFDEF OS2PC}
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  K := SockSelect(MaxFd + 1, LongInt(@R), LongInt(@W), 0, LongInt(@Tv));
  {$ELSE}
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  K := fpSelect(MaxFd + 1, @R, @W, Nil, @Tv);
  {$ENDIF}
  If K < 0 Then
  Begin
    FdClear(R); FdClear(W);
    PSleep(10);
  End;
  PSelect := K;
End;


{ ==================================================================== }
{ Tables : SHA-256, AES, MD4/MD5, SHA-512, page de code 850            }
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
  Md5K : Array[0..63] Of LongInt = (
    LongInt($D76AA478), LongInt($E8C7B756), $242070DB, LongInt($C1BDCEEE), LongInt($F57C0FAF), $4787C62A,
    LongInt($A8304613), LongInt($FD469501), $698098D8, LongInt($8B44F7AF), LongInt($FFFF5BB1), LongInt($895CD7BE),
    $6B901122, LongInt($FD987193), LongInt($A679438E), $49B40821, LongInt($F61E2562), LongInt($C040B340),
    $265E5A51, LongInt($E9B6C7AA), LongInt($D62F105D), $02441453, LongInt($D8A1E681), LongInt($E7D3FBC8),
    $21E1CDE6, LongInt($C33707D6), LongInt($F4D50D87), $455A14ED, LongInt($A9E3E905), LongInt($FCEFA3F8),
    $676F02D9, LongInt($8D2A4C8A), LongInt($FFFA3942), LongInt($8771F681), $6D9D6122, LongInt($FDE5380C),
    LongInt($A4BEEA44), $4BDECFA9, LongInt($F6BB4B60), LongInt($BEBFBC70), $289B7EC6, LongInt($EAA127FA),
    LongInt($D4EF3085), $04881D05, LongInt($D9D4D039), LongInt($E6DB99E5), $1FA27CF8, LongInt($C4AC5665),
    LongInt($F4292244), $432AFF97, LongInt($AB9423A7), LongInt($FC93A039), $655B59C3, LongInt($8F0CCC92),
    LongInt($FFEFF47D), LongInt($85845DD1), $6FA87E4F, LongInt($FE2CE6E0), LongInt($A3014314), $4E0811A1,
    LongInt($F7537E82), LongInt($BD3AF235), $2AD7D2BB, LongInt($EB86D391));
  Md5S : Array[0..15] Of Byte = (7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21);
  Md4S : Array[0..11] Of Byte = (3, 7, 11, 19, 3, 5, 9, 13, 3, 9, 11, 15);
  Md4K2 : Array[0..15] Of Byte = (0, 4, 8, 12, 1, 5, 9, 13, 2, 6, 10, 14, 3, 7, 11, 15);
  Md4K3 : Array[0..15] Of Byte = (0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15);
  S5K : Array[0..159] Of LongInt = (
    $428A2F98, LongInt($D728AE22), $71374491, $23EF65CD, LongInt($B5C0FBCF), LongInt($EC4D3B2F),
    LongInt($E9B5DBA5), LongInt($8189DBBC), $3956C25B, LongInt($F348B538), $59F111F1, LongInt($B605D019),
    LongInt($923F82A4), LongInt($AF194F9B), LongInt($AB1C5ED5), LongInt($DA6D8118), LongInt($D807AA98), LongInt($A3030242),
    $12835B01, $45706FBE, $243185BE, $4EE4B28C, $550C7DC3, LongInt($D5FFB4E2),
    $72BE5D74, LongInt($F27B896F), LongInt($80DEB1FE), $3B1696B1, LongInt($9BDC06A7), $25C71235,
    LongInt($C19BF174), LongInt($CF692694), LongInt($E49B69C1), LongInt($9EF14AD2), LongInt($EFBE4786), $384F25E3,
    $0FC19DC6, LongInt($8B8CD5B5), $240CA1CC, $77AC9C65, $2DE92C6F, $592B0275,
    $4A7484AA, $6EA6E483, $5CB0A9DC, LongInt($BD41FBD4), $76F988DA, LongInt($831153B5),
    LongInt($983E5152), LongInt($EE66DFAB), LongInt($A831C66D), $2DB43210, LongInt($B00327C8), LongInt($98FB213F),
    LongInt($BF597FC7), LongInt($BEEF0EE4), LongInt($C6E00BF3), $3DA88FC2, LongInt($D5A79147), LongInt($930AA725),
    $06CA6351, LongInt($E003826F), $14292967, $0A0E6E70, $27B70A85, $46D22FFC,
    $2E1B2138, $5C26C926, $4D2C6DFC, $5AC42AED, $53380D13, LongInt($9D95B3DF),
    $650A7354, LongInt($8BAF63DE), $766A0ABB, $3C77B2A8, LongInt($81C2C92E), $47EDAEE6,
    LongInt($92722C85), $1482353B, LongInt($A2BFE8A1), $4CF10364, LongInt($A81A664B), LongInt($BC423001),
    LongInt($C24B8B70), LongInt($D0F89791), LongInt($C76C51A3), $0654BE30, LongInt($D192E819), LongInt($D6EF5218),
    LongInt($D6990624), $5565A910, LongInt($F40E3585), $5771202A, $106AA070, $32BBD1B8,
    $19A4C116, LongInt($B8D2D0C8), $1E376C08, $5141AB53, $2748774C, LongInt($DF8EEB99),
    $34B0BCB5, LongInt($E19B48A8), $391C0CB3, LongInt($C5C95A63), $4ED8AA4A, LongInt($E3418ACB),
    $5B9CCA4F, $7763E373, $682E6FF3, LongInt($D6B2B8A3), $748F82EE, $5DEFB2FC,
    $78A5636F, $43172F60, LongInt($84C87814), LongInt($A1F0AB72), LongInt($8CC70208), $1A6439EC,
    LongInt($90BEFFFA), $23631E28, LongInt($A4506CEB), LongInt($DE82BDE9), LongInt($BEF9A3F7), LongInt($B2C67915),
    LongInt($C67178F2), LongInt($E372532B), LongInt($CA273ECE), LongInt($EA26619C), LongInt($D186B8C7), $21C0C207,
    LongInt($EADA7DD6), LongInt($CDE0EB1E), LongInt($F57D4F7F), LongInt($EE6ED178), $06F067AA, $72176FBA,
    $0A637DC5, LongInt($A2C898A6), $113F9804, LongInt($BEF90DAE), $1B710B35, $131C471B,
    $28DB77F5, $23047D84, $32CAAB7B, $40C72493, $3C9EBE0A, $15C9BEBC,
    $431D67C4, LongInt($9C100D4C), $4CC5D4BE, LongInt($CB3E42B6), $597F299C, LongInt($FC657E2A),
    $5FCB6FAB, $3AD6FAEC, $6C44198C, $4A475817);
  S5H : Array[0..15] Of LongInt = (
    $6A09E667, LongInt($F3BCC908), LongInt($BB67AE85), LongInt($84CAA73B), $3C6EF372, LongInt($FE94F82B), LongInt($A54FF53A), $5F1D36F1,
    $510E527F, LongInt($ADE682D1), LongInt($9B05688C), $2B3E6C1F, $1F83D9AB, LongInt($FB41BD6B), $5BE0CD19, $137E2179);
  U850 : Array[128..255] Of Word = (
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

Type
  TSha = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TSha5 = Record
    H : Array[0..15] Of LongInt;      { (poids fort, poids faible) x 8 }
    B : Array[0..127] Of Byte;
    N, T : LongInt;
  End;
  TB16 = Array[0..15] Of Byte;
  TB32 = Array[0..31] Of Byte;
  TB64 = Array[0..63] Of Byte;
  TAesKey = Record
    Rk : Array[0..43] Of LongInt;
  End;
  TMd = Record
    H : Array[0..3] Of LongInt;
    B : Array[0..63] Of Byte;
    N, Len : LongInt;
    Four : Boolean;
  End;
  TRc4 = Record
    S : Array[0..255] Of Byte;
    I, J : LongInt;
  End;

Var
  Xt2 : Array[0..255] Of Byte;
  Te0, Te1, Te2, Te3 : Array[0..255] Of LongInt;
  RndPool : Array[0..63] Of LongInt;
  RndCtr : LongInt;

{ --- SHA-256 et HMAC-SHA256 --- }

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
Var K, M : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    M := 64 - C.N;
    If M > N - K Then M := N - K;
    Move(P^[K], C.B[C.N], M);
    C.N := C.N + M;
    K := K + M;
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
  For I := 0 To 7 Do S32B(@Out_, I * 4, C.H[I]);
End;

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha;
Begin
  ShaInit(C);
  ShaUpd(C, P, N);
  ShaFinal(C, Out_);
End;

{ HMAC-SHA256 de M puis M2 }
Procedure Hmac2(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; M2 : PBytes; M2N : LongInt; Var Out_ : TB32);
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
  If MN > 0 Then ShaUpd(C, M, MN);
  If M2N > 0 Then ShaUpd(C, M2, M2N);
  ShaFinal(C, Inner);
  For I := 0 To 63 Do Kb[I] := Kb[I] Xor $36 Xor $5C;
  ShaInit(C);
  ShaUpd(C, @Kb, 64);
  ShaUpd(C, @Inner, 32);
  ShaFinal(C, Out_);
End;

Procedure Hmac(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; Var Out_ : TB32);
Begin
  Hmac2(K, KN, M, MN, Nil, 0, Out_);
End;

{ SP800-108, mode compteur, HMAC-SHA256, L = 128 : derivation des cles
  de SMB 3 (Label et Context avec leur zero final) }
Procedure Kdf108(Key : PBytes; Lbl : String; Ctx : PBytes; CtxN : LongInt; Var Out_ : TB16);
Var B : Array[0..199] Of Byte; N, K : LongInt; T : TB32;
Begin
  S32B(@B, 0, 1);
  N := 4;
  For K := 1 To Length(Lbl) Do
  Begin
    B[N] := Ord(Lbl[K]); Inc(N);
  End;
  B[N] := 0; B[N + 1] := 0;
  N := N + 2;
  For K := 0 To CtxN - 1 Do B[N + K] := Ctx^[K];
  N := N + CtxN;
  S32B(@B, N, 128);
  N := N + 4;
  Hmac(Key, 16, @B, N, T);
  For K := 0 To 15 Do Out_[K] := T[K];
End;

{ --- SHA-512 (integrite de la pre-authentification de SMB 3.1.1) :
  mots de 64 bits en deux LongInt --- }

Procedure R64(H, L, N : LongInt; Var OH, OL : LongInt);
Begin
  If N = 32 Then
  Begin
    OH := L; OL := H;
  End
  Else If N > 32 Then R64(L, H, N - 32, OH, OL)
  Else
  Begin
    OH := Sr(H, N) Or (L Shl (32 - N));
    OL := Sr(L, N) Or (H Shl (32 - N));
  End;
End;

Procedure Add64(Var H, L : LongInt; H2, L2 : LongInt);
Var T : LongInt;
Begin
  T := L + L2;
  H := H + H2;
  If ULess(T, L) Then Inc(H);
  L := T;
End;

Procedure Sha5Init(Var C : TSha5);
Var I : LongInt;
Begin
  For I := 0 To 15 Do C.H[I] := S5H[I];
  C.N := 0; C.T := 0;
End;

Procedure Sha5Block(Var C : TSha5);
Var W : Array[0..159] Of LongInt; S : Array[0..15] Of LongInt;
    I, J, AH, AL, BH, BL, T1H, T1L, T2H, T2L, XH, XL : LongInt;
Begin
  For I := 0 To 31 Do W[I] := G32B(@C.B, I * 4);
  For I := 16 To 79 Do
  Begin
    { s0 = ROTR1 ^ ROTR8 ^ SHR7 de W[i-15] }
    R64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 1, AH, AL);
    R64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 8, BH, BL);
    XH := Sr(W[(I - 15) * 2], 7);
    XL := Sr(W[(I - 15) * 2 + 1], 7) Or (W[(I - 15) * 2] Shl 25);
    T1H := AH Xor BH Xor XH; T1L := AL Xor BL Xor XL;
    { s1 = ROTR19 ^ ROTR61 ^ SHR6 de W[i-2] }
    R64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 19, AH, AL);
    R64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 61, BH, BL);
    XH := Sr(W[(I - 2) * 2], 6);
    XL := Sr(W[(I - 2) * 2 + 1], 6) Or (W[(I - 2) * 2] Shl 26);
    T2H := AH Xor BH Xor XH; T2L := AL Xor BL Xor XL;
    XH := W[(I - 16) * 2]; XL := W[(I - 16) * 2 + 1];
    Add64(XH, XL, T1H, T1L);
    Add64(XH, XL, W[(I - 7) * 2], W[(I - 7) * 2 + 1]);
    Add64(XH, XL, T2H, T2L);
    W[I * 2] := XH; W[I * 2 + 1] := XL;
  End;
  For I := 0 To 15 Do S[I] := C.H[I];
  For I := 0 To 79 Do
  Begin
    { T1 = h + S1(e) + ch(e,f,g) + K + W }
    R64(S[8], S[9], 14, AH, AL);
    R64(S[8], S[9], 18, BH, BL);
    R64(S[8], S[9], 41, XH, XL);
    T1H := AH Xor BH Xor XH; T1L := AL Xor BL Xor XL;
    Add64(T1H, T1L, S[14], S[15]);
    Add64(T1H, T1L, (S[8] And S[10]) Xor ((Not S[8]) And S[12]), (S[9] And S[11]) Xor ((Not S[9]) And S[13]));
    Add64(T1H, T1L, S5K[I * 2], S5K[I * 2 + 1]);
    Add64(T1H, T1L, W[I * 2], W[I * 2 + 1]);
    { T2 = S0(a) + maj(a,b,c) }
    R64(S[0], S[1], 28, AH, AL);
    R64(S[0], S[1], 34, BH, BL);
    R64(S[0], S[1], 39, XH, XL);
    T2H := AH Xor BH Xor XH; T2L := AL Xor BL Xor XL;
    Add64(T2H, T2L, (S[0] And S[2]) Xor (S[0] And S[4]) Xor (S[2] And S[4]),
          (S[1] And S[3]) Xor (S[1] And S[5]) Xor (S[3] And S[5]));
    For J := 7 DownTo 1 Do
    Begin
      S[J * 2] := S[(J - 1) * 2]; S[J * 2 + 1] := S[(J - 1) * 2 + 1];
    End;
    { e = d + T1 (d est maintenant en 4), a = T1 + T2 }
    Add64(S[8], S[9], T1H, T1L);
    S[0] := T1H; S[1] := T1L;
    Add64(S[0], S[1], T2H, T2L);
  End;
  For I := 0 To 7 Do Add64(C.H[I * 2], C.H[I * 2 + 1], S[I * 2], S[I * 2 + 1]);
End;

Procedure Sha5Upd(Var C : TSha5; P : PBytes; N : LongInt);
Var K, M : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    M := 128 - C.N;
    If M > N - K Then M := N - K;
    Move(P^[K], C.B[C.N], M);
    C.N := C.N + M;
    K := K + M;
    If C.N = 128 Then
    Begin
      Sha5Block(C);
      C.N := 0;
    End;
  End;
  C.T := C.T + N;
End;

Procedure Sha5Final(Var C0 : TSha5; Var Out_ : TB64);
Var C : TSha5; L, I : LongInt; Pd : Array[0..143] Of Byte;
Begin
  C := C0;
  L := C.T;
  Pd[0] := $80;
  I := 1;
  While ((C.N + I) Mod 128) <> 112 Do
  Begin
    Pd[I] := 0;
    Inc(I);
  End;
  FillChar(Pd[I], 16, 0);
  Pd[I + 11] := Sr(L, 29);
  S32B(@Pd, I + 12, L Shl 3);
  Sha5Upd(C, @Pd, I + 16);
  For I := 0 To 15 Do S32B(@Out_, I * 4, C.H[I]);
End;

{ H := SHA-512(H || P[0..N-1]) (pre-authentification de SMB 3.1.1) }
Procedure PreauthAdd(Var H : TB64; P : PBytes; N : LongInt);
Var C : TSha5;
Begin
  Sha5Init(C);
  Sha5Upd(C, @H, 64);
  Sha5Upd(C, P, N);
  Sha5Final(C, H);
End;

{ --- AES-128 (tables T), CMAC, CCM et GCM --- }

Procedure AesInitTables;
Var I, V, S, S2 : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    V := I Shl 1;
    If V > 255 Then V := (V Xor $1B) And 255;
    Xt2[I] := V;
  End;
  For I := 0 To 255 Do
  Begin
    S := SBox[I]; S2 := Xt2[S];
    Te0[I] := (S2 Shl 24) Or (S Shl 16) Or (S Shl 8) Or (S2 Xor S);
    Te1[I] := Ror(Te0[I], 8);
    Te2[I] := Ror(Te0[I], 16);
    Te3[I] := Ror(Te0[I], 24);
  End;
End;

Procedure AesSetKey(Var K : TAesKey; Key : PBytes);
Var I, T, Rc : LongInt;
Begin
  For I := 0 To 3 Do K.Rk[I] := G32B(Key, I * 4);
  Rc := 1;
  For I := 4 To 43 Do
  Begin
    T := K.Rk[I - 1];
    If (I And 3) = 0 Then
    Begin
      T := (SBox[Sr(T, 16) And 255] Shl 24) Or (SBox[Sr(T, 8) And 255] Shl 16) Or (SBox[T And 255] Shl 8) Or
           SBox[Sr(T, 24) And 255];
      T := T Xor (Rc Shl 24);
      Rc := Xt2[Rc];
    End;
    K.Rk[I] := K.Rk[I - 4] Xor T;
  End;
End;

{ chiffrer un bloc de 16 octets (Src = Dst permis) }
Procedure AesBlock(Var K : TAesKey; Src, Dst : PBytes);
Var S0, S1, S2, S3, T0, T1, T2, T3, R : LongInt;
Begin
  S0 := G32B(Src, 0) Xor K.Rk[0]; S1 := G32B(Src, 4) Xor K.Rk[1];
  S2 := G32B(Src, 8) Xor K.Rk[2]; S3 := G32B(Src, 12) Xor K.Rk[3];
  For R := 1 To 9 Do
  Begin
    T0 := Te0[Sr(S0, 24) And 255] Xor Te1[Sr(S1, 16) And 255] Xor Te2[Sr(S2, 8) And 255] Xor Te3[S3 And 255] Xor
          K.Rk[R * 4];
    T1 := Te0[Sr(S1, 24) And 255] Xor Te1[Sr(S2, 16) And 255] Xor Te2[Sr(S3, 8) And 255] Xor Te3[S0 And 255] Xor
          K.Rk[R * 4 + 1];
    T2 := Te0[Sr(S2, 24) And 255] Xor Te1[Sr(S3, 16) And 255] Xor Te2[Sr(S0, 8) And 255] Xor Te3[S1 And 255] Xor
          K.Rk[R * 4 + 2];
    T3 := Te0[Sr(S3, 24) And 255] Xor Te1[Sr(S0, 16) And 255] Xor Te2[Sr(S1, 8) And 255] Xor Te3[S2 And 255] Xor
          K.Rk[R * 4 + 3];
    S0 := T0; S1 := T1; S2 := T2; S3 := T3;
  End;
  T0 := (SBox[Sr(S0, 24) And 255] Shl 24) Or (SBox[Sr(S1, 16) And 255] Shl 16) Or (SBox[Sr(S2, 8) And 255] Shl 8) Or
        SBox[S3 And 255];
  T1 := (SBox[Sr(S1, 24) And 255] Shl 24) Or (SBox[Sr(S2, 16) And 255] Shl 16) Or (SBox[Sr(S3, 8) And 255] Shl 8) Or
        SBox[S0 And 255];
  T2 := (SBox[Sr(S2, 24) And 255] Shl 24) Or (SBox[Sr(S3, 16) And 255] Shl 16) Or (SBox[Sr(S0, 8) And 255] Shl 8) Or
        SBox[S1 And 255];
  T3 := (SBox[Sr(S3, 24) And 255] Shl 24) Or (SBox[Sr(S0, 16) And 255] Shl 16) Or (SBox[Sr(S1, 8) And 255] Shl 8) Or
        SBox[S2 And 255];
  S32B(Dst, 0, T0 Xor K.Rk[40]); S32B(Dst, 4, T1 Xor K.Rk[41]);
  S32B(Dst, 8, T2 Xor K.Rk[42]); S32B(Dst, 12, T3 Xor K.Rk[43]);
End;

{ double dans GF(2^128) (sous-cles de CMAC) }
Procedure CmacDbl(Var B : TB16);
Var I, C : LongInt;
Begin
  C := B[0] Shr 7;
  For I := 0 To 14 Do B[I] := ((B[I] Shl 1) Or (B[I + 1] Shr 7)) And 255;
  B[15] := (B[15] Shl 1) And 255;
  If C <> 0 Then B[15] := B[15] Xor $87;
End;

{ AES-128-CMAC (RFC 4493) de M (N octets) }
Procedure AesCmac(Var K : TAesKey; M : PBytes; N : LongInt; Var Out_ : TB16);
Var L, X, Last : TB16; I, J, Nb : LongInt; Full : Boolean;
Begin
  For I := 0 To 15 Do L[I] := 0;
  AesBlock(K, @L, @L);
  CmacDbl(L);                       { K1 }
  Nb := (N + 15) Div 16;
  Full := (Nb > 0) And ((N Mod 16) = 0);
  If Nb = 0 Then Nb := 1;
  If Not Full Then CmacDbl(L);      { K2 }
  For I := 0 To 15 Do
  Begin
    J := (Nb - 1) * 16 + I;
    If J < N Then Last[I] := M^[J]
    Else If J = N Then Last[I] := $80
    Else Last[I] := 0;
    Last[I] := Last[I] Xor L[I];
  End;
  For I := 0 To 15 Do X[I] := 0;
  For J := 0 To Nb - 2 Do
  Begin
    For I := 0 To 15 Do X[I] := X[I] Xor M^[J * 16 + I];
    AesBlock(K, @X, @X);
  End;
  For I := 0 To 15 Do X[I] := X[I] Xor Last[I];
  AesBlock(K, @X, @Out_);
End;

{ AES-128-CCM de SMB 3 : nombre a usage unique de 11 octets, etiquette de
  16 octets, longueur sur 4 octets. Dec : dechiffrer et verifier Tag ;
  sinon chiffrer et ecrire Tag. Src = Dst permis. }
Function AesCcm(Var K : TAesKey; Nonce : PBytes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt;
                Dst, Tag : PBytes; Dec : Boolean) : Boolean;
Var X, A, S, B : TB16; I, J, M, Ctr, D : LongInt;
Begin
  { compteur : A_i = 03 | nonce | i }
  A[0] := 3;
  For I := 0 To 10 Do A[1 + I] := Nonce^[I];
  { dechiffrement d'abord (le code d'authentification porte sur le clair) }
  If Dec Then
  Begin
    Ctr := 1; J := 0;
    While J < N Do
    Begin
      S32B(@A, 12, Ctr);
      AesBlock(K, @A, @S);
      M := MinI(16, N - J);
      For I := 0 To M - 1 Do Dst^[J + I] := Src^[J + I] Xor S[I];
      J := J + 16; Inc(Ctr);
    End;
  End;
  { CBC-MAC : B0, puis longueur et donnees associees, puis le clair }
  X[0] := $7B;
  If AadN = 0 Then X[0] := $3B;
  For I := 0 To 10 Do X[1 + I] := Nonce^[I];
  S32B(@X, 12, N);
  AesBlock(K, @X, @X);
  If AadN > 0 Then
  Begin
    J := -2;
    While J < AadN Do
    Begin
      For I := 0 To 15 Do
      Begin
        If J + I = -2 Then B[I] := (AadN Shr 8) And 255
        Else If J + I = -1 Then B[I] := AadN And 255
        Else If J + I < AadN Then B[I] := Aad^[J + I]
        Else B[I] := 0;
        X[I] := X[I] Xor B[I];
      End;
      AesBlock(K, @X, @X);
      J := J + 16;
    End;
  End;
  J := 0;
  While J < N Do
  Begin
    M := MinI(16, N - J);
    If Dec Then For I := 0 To M - 1 Do X[I] := X[I] Xor Dst^[J + I]
    Else For I := 0 To M - 1 Do X[I] := X[I] Xor Src^[J + I];
    AesBlock(K, @X, @X);
    J := J + 16;
  End;
  { S0 pour l'etiquette }
  S32B(@A, 12, 0);
  AesBlock(K, @A, @S);
  For I := 0 To 15 Do X[I] := X[I] Xor S[I];
  AesCcm := True;
  If Dec Then
  Begin
    D := 0;
    For I := 0 To 15 Do D := D Or (X[I] Xor Tag^[I]);
    AesCcm := D = 0;
    Exit;
  End;
  For I := 0 To 15 Do Tag^[I] := X[I];
  Ctr := 1; J := 0;
  While J < N Do
  Begin
    S32B(@A, 12, Ctr);
    AesBlock(K, @A, @S);
    M := MinI(16, N - J);
    For I := 0 To M - 1 Do Dst^[J + I] := Src^[J + I] Xor S[I];
    J := J + 16; Inc(Ctr);
  End;
End;

{ multiplication dans GF(2^128) (GHASH) : X := X * H }
Procedure GfMul(Var X : TB16; Var H : TB16);
Var Z0, Z1, Z2, Z3, V0, V1, V2, V3, W, I, J, L : LongInt;
Begin
  Z0 := 0; Z1 := 0; Z2 := 0; Z3 := 0;
  V0 := G32B(@H, 0); V1 := G32B(@H, 4); V2 := G32B(@H, 8); V3 := G32B(@H, 12);
  For I := 0 To 3 Do
  Begin
    W := G32B(@X, I * 4);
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
  S32B(@X, 0, Z0); S32B(@X, 4, Z1); S32B(@X, 8, Z2); S32B(@X, 12, Z3);
End;

Procedure Ghash(Var X, H : TB16; P : PBytes; N : LongInt);
Var J, I, M : LongInt;
Begin
  J := 0;
  While J < N Do
  Begin
    M := MinI(16, N - J);
    For I := 0 To M - 1 Do X[I] := X[I] Xor P^[J + I];
    GfMul(X, H);
    J := J + 16;
  End;
End;

{ AES-128-GCM, nombre a usage unique de 12 octets, etiquette de 16 }
Function AesGcm(Var K : TAesKey; Nonce : PBytes; Aad : PBytes; AadN : LongInt; Src : PBytes; N : LongInt;
                Dst, Tag : PBytes; Dec : Boolean) : Boolean;
Var H, X, Ctr, S, Ln : TB16; I, J, M, C, D : LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    H[I] := 0; X[I] := 0;
  End;
  AesBlock(K, @H, @H);
  For I := 0 To 11 Do Ctr[I] := Nonce^[I];
  Ghash(X, H, Aad, AadN);
  If Dec Then Ghash(X, H, Src, N);
  C := 2; J := 0;
  While J < N Do
  Begin
    S32B(@Ctr, 12, C);
    AesBlock(K, @Ctr, @S);
    M := MinI(16, N - J);
    For I := 0 To M - 1 Do Dst^[J + I] := Src^[J + I] Xor S[I];
    J := J + 16; Inc(C);
  End;
  If Not Dec Then Ghash(X, H, Dst, N);
  For I := 0 To 15 Do Ln[I] := 0;
  Ln[3] := Sr(AadN, 29); S32B(@Ln, 4, AadN Shl 3);
  Ln[11] := Sr(N, 29); S32B(@Ln, 12, N Shl 3);
  Ghash(X, H, @Ln, 16);
  S32B(@Ctr, 12, 1);
  AesBlock(K, @Ctr, @S);
  For I := 0 To 15 Do X[I] := X[I] Xor S[I];
  AesGcm := True;
  If Dec Then
  Begin
    D := 0;
    For I := 0 To 15 Do D := D Or (X[I] Xor Tag^[I]);
    AesGcm := D = 0;
  End
  Else For I := 0 To 15 Do Tag^[I] := X[I];
End;

{ --- MD4 et MD5 (RFC 1320 et 1321), HMAC-MD5, RC4 : NTLM --- }

Procedure MdBlock(Var C : TMd);
Var M : Array[0..15] Of LongInt; X : Array[0..3] Of LongInt;
    I, T, A, B, Cc, D, F, G, S : LongInt;
Begin
  For I := 0 To 15 Do M[I] := G32(@C.B, I * 4);
  For I := 0 To 3 Do X[I] := C.H[I];
  If C.Four Then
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
    End
  Else
    For I := 0 To 63 Do
    Begin
      T := (4 - (I And 3)) And 3;
      A := X[T]; B := X[(T + 1) And 3]; Cc := X[(T + 2) And 3]; D := X[(T + 3) And 3];
      If I < 16 Then
      Begin
        F := (B And Cc) Or ((Not B) And D); G := I;
      End
      Else If I < 32 Then
      Begin
        F := (D And B) Or ((Not D) And Cc); G := (5 * I + 1) And 15;
      End
      Else If I < 48 Then
      Begin
        F := B Xor Cc Xor D; G := (3 * I + 5) And 15;
      End
      Else
      Begin
        F := Cc Xor (B Or (Not D)); G := (7 * I) And 15;
      End;
      X[T] := B + Rol(A + F + Md5K[I] + M[G], Md5S[(I Shr 4) * 4 + (I And 3)]);
    End;
  For I := 0 To 3 Do C.H[I] := C.H[I] + X[I];
End;

Procedure MdInit(Var C : TMd; Four : Boolean);
Begin
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE); C.H[3] := $10325476;
  C.N := 0; C.Len := 0; C.Four := Four;
End;

Procedure MdAdd(Var C : TMd; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[I];
    Inc(C.N);
    If C.N = 64 Then
    Begin
      MdBlock(C);
      C.N := 0;
    End;
  End;
  C.Len := C.Len + N;
End;

Procedure MdDone(Var C : TMd; Var Out_ : TB16);
Var Zb : Array[0..7] Of Byte; L, I : LongInt;
Begin
  L := C.Len;
  Zb[0] := $80;
  MdAdd(C, @Zb, 1);
  Zb[0] := 0;
  While C.N <> 56 Do MdAdd(C, @Zb, 1);
  Zb[0] := (L Shl 3) And 255; Zb[1] := (L Shr 5) And 255; Zb[2] := (L Shr 13) And 255; Zb[3] := (L Shr 21) And 255;
  Zb[4] := (L Shr 29) And 7; Zb[5] := 0; Zb[6] := 0; Zb[7] := 0;
  MdAdd(C, @Zb, 8);
  For I := 0 To 3 Do S32(@Out_, I * 4, C.H[I]);
End;

Procedure Md5Of(P : PBytes; N : LongInt; Var Out_ : TB16);
Var C : TMd;
Begin
  MdInit(C, False);
  MdAdd(C, P, N);
  MdDone(C, Out_);
End;

{ HMAC-MD5 de M puis M2 (cle de 64 octets au plus) }
Procedure HmacMd5(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; M2 : PBytes; M2N : LongInt; Var Out_ : TB16);
Var C : TMd; Pd : Array[0..63] Of Byte; In0 : TB16; I : LongInt;
Begin
  For I := 0 To 63 Do
    If I < KN Then Pd[I] := K^[I] Xor $36 Else Pd[I] := $36;
  MdInit(C, False);
  MdAdd(C, @Pd, 64);
  If MN > 0 Then MdAdd(C, M, MN);
  If M2N > 0 Then MdAdd(C, M2, M2N);
  MdDone(C, In0);
  For I := 0 To 63 Do Pd[I] := Pd[I] Xor ($36 Xor $5C);
  MdInit(C, False);
  MdAdd(C, @Pd, 64);
  MdAdd(C, @In0, 16);
  MdDone(C, Out_);
End;

Procedure Rc4Init(Var R : TRc4; K : PBytes; N : LongInt);
Var I, J, T : LongInt;
Begin
  For I := 0 To 255 Do R.S[I] := I;
  J := 0;
  For I := 0 To 255 Do
  Begin
    J := (J + R.S[I] + K^[I Mod N]) And 255;
    T := R.S[I]; R.S[I] := R.S[J]; R.S[J] := T;
  End;
  R.I := 0; R.J := 0;
End;

Procedure Rc4(Var R : TRc4; Src, Dst : PBytes; N : LongInt);
Var K, T : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    R.I := (R.I + 1) And 255;
    R.J := (R.J + R.S[R.I]) And 255;
    T := R.S[R.I]; R.S[R.I] := R.S[R.J]; R.S[R.J] := T;
    Dst^[K] := Src^[K] Xor R.S[(R.S[R.I] + R.S[R.J]) And 255];
  End;
End;

{ --- aleatoire : SHA-256 d'un reservoir brasse avec le compteur de
  cycles, l'heure et les evenements du reseau --- }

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
    For I := 0 To 7 Do RndPool[(RndCtr + I) And 63] := RndPool[(RndCtr + I) And 63] Xor G32B(@T, I * 4);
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
{ Noms : page de code 850 (OS/2) <-> UTF-16LE (SMB)                     }
{ ==================================================================== }

{ caractere 850 -> Unicode }
Function U16Of(C : LongInt) : LongInt;
Begin
  If C < 128 Then U16Of := C Else U16Of := U850[C];
End;

{ Unicode -> caractere 850 ; -1 : pas d'equivalent }
Function C850Of(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  C850Of := -1;
  If U < 128 Then
  Begin
    C850Of := U;
    Exit;
  End;
  For K := 128 To 255 Do
    If U850[K] = U Then
    Begin
      C850Of := K;
      Exit;
    End;
End;

{ chaine 850 -> UTF-16LE en P[O] ; rend le nombre d'octets }
Function Uni16(P : PBytes; O : LongInt; S : String) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S16(P, O + (I - 1) * 2, U16Of(Ord(S[I])));
  Uni16 := Length(S) * 2;
End;

{ UTF-16LE (N octets) -> chaine 850 ; Ok faux si un caractere n'a pas
  d'equivalent (ou chaine de plus de 255 caracteres) }
Function UniStr(P : PBytes; O, N : LongInt; Var Ok : Boolean) : String;
Var S : String; K, C : LongInt;
Begin
  S := '';
  Ok := (N >= 0) And ((N And 1) = 0) And (N <= 510);
  K := 0;
  While Ok And (K + 1 < N) Do
  Begin
    C := C850Of(G16(P, O + K));
    If C < 0 Then Ok := False Else S := S + Chr(C);
    K := K + 2;
  End;
  UniStr := S;
End;

{ majuscules d'un nom 850 (comparaisons sans tenir compte de la casse) }
Function Up850(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 97) And (C <= 122) Then C := C - 32
    Else
      Case C Of
        129 : C := 154; 130 : C := 144; 132 : C := 142; 134 : C := 143; 135 : C := 128; 145 : C := 146;
        148 : C := 153; 164 : C := 165; 160 : C := 181; 131 : C := 182; 133 : C := 183; 136 : C := 210;
        137 : C := 211; 138 : C := 212; 139 : C := 216; 140 : C := 215; 141 : C := 222; 161 : C := 214;
        162 : C := 224; 147 : C := 226; 149 : C := 227; 163 : C := 233; 150 : C := 234; 151 : C := 235;
        155 : C := 157; 198 : C := 199; 228 : C := 229; 236 : C := 237; 208 : C := 209;
      End;
    S[K] := Chr(C);
  End;
  Up850 := S;
End;


{ ==================================================================== }
{ Reglages, comptes, partages, journal, verrouillage                    }
{ ==================================================================== }

Const
  { dialectes }
  D202 = $0202; D210 = $0210; D300 = $0300; D302 = $0302; D311 = $0311;
  { droits d'un compte sur un partage }
  RtNone = 0; RtRead = 1; RtWrite = 2;

Var
  DataDir : String[79];
  StampUsr, StampIni : LongInt;     { taille et date des fichiers lus ou ecrits }
  CfgPort, CfgMinDialect, CfgEncrypt, CfgMaxFail, CfgLockMin : LongInt;
  CfgNetBios, CfgSignReq, CfgLog : Boolean;
  CfgSrvName : String[15];
  { comptes : hachage NT dechiffre en memoire seulement }
  NUsers : LongInt;
  UName : Array[0..MaxUsers - 1] Of String[20];
  UHash : Array[0..MaxUsers - 1] Of TB16;
  UWeak : Array[0..MaxUsers - 1] Of Boolean;
  UFailN, UFailT : Array[0..MaxUsers - 1] Of LongInt;
  UsrKey : TB16;
  UsrKeyOk : Boolean;
  UsrBad : LongInt;             { lignes de ZEROSMB.USR rejetees (sceau faux) }
  { partages }
  NShares : LongInt;
  ShName : Array[0..MaxShares - 1] Of String[20];
  ShPath : Array[0..MaxShares - 1] Of String[120];
  ShRem : Array[0..MaxShares - 1] Of String[48];
  ShRO : Array[0..MaxShares - 1] Of Boolean;
  ShDef : Array[0..MaxShares - 1] Of LongInt;
  ShAcl : Array[0..MaxShares - 1] Of String[250];
  { journal recent (fenetre) }
  LogRing : Array[0..31] Of String[120];
  LogSeq : LongInt;
  { echecs par adresse }
  FailIp, FailN, FailT : Array[0..MaxIpTrack - 1] Of LongInt;
  StatConn, StatFail, StatRefused : LongInt;

Function DialectName(D : LongInt) : String;
Begin
  Case D Of
    D202 : DialectName := '2.0.2';
    D210 : DialectName := '2.1';
    D300 : DialectName := '3.0';
    D302 : DialectName := '3.0.2';
    D311 : DialectName := '3.1.1';
  Else
    DialectName := '?';
  End;
End;

Function DialectOf(S : String) : LongInt;
Begin
  S := Trim(S);
  If S = '2.0.2' Then DialectOf := D202
  Else If S = '2.1' Then DialectOf := D210
  Else If S = '3.0' Then DialectOf := D300
  Else If S = '3.0.2' Then DialectOf := D302
  Else If S = '3.1.1' Then DialectOf := D311
  Else DialectOf := 0;
End;

Function DirWritable(D : String) : Boolean;
Var H : LongInt;
Begin
  DirWritable := False;
  If PFOpen(D + '\ZEROSMB.TMP', True, 5, H) = 0 Then
  Begin
    PFClose(H);
    Dummy := PDelete(D + '\ZEROSMB.TMP');
    DirWritable := True;
  End;
End;

Function IsDir(D : String) : Boolean;
Var St : TStat;
Begin
  IsDir := (PStat(D, St) = 0) And ((St.Attr And FA_DIR) <> 0);
End;

Procedure PickDir;
Var T : String;
Begin
  T := PEnv('ZEROSMB_DIR');
  If T <> '' Then
  Begin
    DataDir := T;
    If Not IsDir(DataDir) Then Dummy := PMkDir(DataDir);
    Exit;
  End;
  {$IFDEF OS2PC}
  DataDir := 'C:\ZEROSMB';
  If Not IsDir(DataDir) Then Dummy := PMkDir(DataDir);
  If DirWritable(DataDir) Then Exit;
  DataDir := 'D:\ZEROSMB';
  If Not IsDir(DataDir) Then Dummy := PMkDir(DataDir);
  {$ELSE}
  DataDir := 'zsmbdata';
  If Not IsDir(DataDir) Then Dummy := PMkDir(DataDir);
  {$ENDIF}
End;

{ fichier entier en memoire }
Function ReadFileBuf(Name : String; Var B : TBuf; Max : LongInt) : Boolean;
Var H, N, Off : LongInt;
Begin
  ReadFileBuf := False;
  BufInit(B);
  If PFOpen(Name, False, 1, H) <> 0 Then Exit;
  Off := 0;
  Repeat
    If Not BufGrow(B, 16384) Then Break;
    N := PFRead(H, Off, @B.P^[B.Len], 16384);
    If N > 0 Then
    Begin
      B.Len := B.Len + N; Off := Off + N;
    End;
  Until (N <= 0) Or (B.Len >= Max);
  PFClose(H);
  ReadFileBuf := True;
End;

Function WriteFileBuf(Name : String; P : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  WriteFileBuf := False;
  If PFOpen(Name, True, 5, H) <> 0 Then Exit;
  WriteFileBuf := PFWrite(H, 0, P, N) = N;
  PFClose(H);
End;

{ ligne suivante de B a partir de K (fin de ligne retiree) }
Function NextLine(Var B : TBuf; Var K : LongInt; Var L : String) : Boolean;
Begin
  NextLine := K < B.Len;
  L := '';
  While (K < B.Len) And (B.P^[K] <> 10) Do
  Begin
    If (B.P^[K] <> 13) And (Length(L) < 255) Then L := L + Chr(B.P^[K]);
    Inc(K);
  End;
  If K < B.Len Then Inc(K);
End;

{ page 850 -> ASCII pour la console de Linux }
Function Plain(S : String) : String;
Var K : LongInt;
Begin
  {$IFNDEF OS2PC}
  For K := 1 To Length(S) Do
    Case Ord(S[K]) Of
      130, 136, 137, 138, 144, 210, 211, 212 : S[K] := 'e';
      131, 132, 133, 134, 160 : S[K] := 'a';
      135 : S[K] := 'c';
      139, 140, 141, 161 : S[K] := 'i';
      147, 148, 149, 162 : S[K] := 'o';
      150, 151, 129, 163 : S[K] := 'u';
    End;
  {$ELSE}
  K := 0;
  {$ENDIF}
  Plain := S;
End;

Procedure LogMsg(S : String);
Var H, P : LongInt; L : String;
    St : TStat;
Begin
  L := NowStr + ' ' + S;
  LogRing[LogSeq And 31] := Copy(L, 1, 120);
  Inc(LogSeq);
  {$IFNDEF OS2PC}
  WriteLn(Plain(L));
  {$ENDIF}
  If (Not CfgLog) Or (DataDir = '') Then Exit;
  If PStat(DataDir + '\ZEROSMB.LOG', St) <> 0 Then St.Size := 0;
  { journal limite a 1 Mo : l'ancien devient ZEROSMB.OLD }
  If St.Size > 1048576 Then
  Begin
    Dummy := PDelete(DataDir + '\ZEROSMB.OLD');
    Dummy := PMove(DataDir + '\ZEROSMB.LOG', DataDir + '\ZEROSMB.OLD');
    St.Size := 0;
  End;
  If PFOpen(DataDir + '\ZEROSMB.LOG', True, 3, H) = 0 Then
  Begin
    L := L + Crlf;
    P := PFSize(H);
    Dummy := PFWrite(H, P, @L[1], Length(L));
    PFClose(H);
  End;
End;

{ --- reglages et partages (ZEROSMB.INI) --- }

Procedure CfgDefaults;
Begin
  CfgPort := DefPort; CfgNetBios := False; CfgMinDialect := D202; CfgSignReq := True; CfgEncrypt := 1;
  CfgMaxFail := 5; CfgLockMin := 15; CfgLog := True; CfgSrvName := 'OS2-ZERO';
End;

Function RightChar(R : LongInt) : String;
Begin
  Case R Of
    RtWrite : RightChar := 'W';
    RtRead : RightChar := 'R';
  Else
    RightChar := 'N';
  End;
End;

Function RightOfChar(S : String; Def : LongInt) : LongInt;
Begin
  S := UpStr(Trim(S));
  If S = 'W' Then RightOfChar := RtWrite
  Else If S = 'R' Then RightOfChar := RtRead
  Else If S = 'N' Then RightOfChar := RtNone
  Else RightOfChar := Def;
End;

Function ShareFind(S : String) : LongInt;
Var K : LongInt;
Begin
  ShareFind := -1;
  For K := 0 To NShares - 1 Do If UpStr(ShName[K]) = UpStr(S) Then ShareFind := K;
End;

{ empreinte (date et taille) d'un fichier, pour voir s'il a change }
Function FileStamp(Name : String) : LongInt;
Var St : TStat;
Begin
  If PStat(Name, St) <> 0 Then FileStamp := 0
  Else FileStamp := St.MTime Xor (St.Size * 7919) Xor 1;
End;

{ un reglage general (cle en majuscules) ; Faux : cle inconnue }
Function CfgKey(Key, V : String) : Boolean;
Begin
  CfgKey := True;
  If Key = 'PORT' Then CfgPort := SVal(V, DefPort)
  Else If Key = 'NETBIOS' Then CfgNetBios := V <> '0'
  Else If Key = 'MINDIALECT' Then CfgMinDialect := DialectOf(V)
  Else If Key = 'REQUIRESIGNING' Then CfgSignReq := V <> '0'
  Else If Key = 'ENCRYPTION' Then CfgEncrypt := SVal(V, 1)
  Else If Key = 'MAXFAILURES' Then CfgMaxFail := SVal(V, 5)
  Else If Key = 'LOCKMINUTES' Then CfgLockMin := SVal(V, 15)
  Else If Key = 'LOG' Then CfgLog := V <> '0'
  Else If Key = 'SERVERNAME' Then CfgSrvName := Copy(UpStr(V), 1, 15)
  Else CfgKey := False;
End;

{ valeurs hors bornes : valeurs par defaut }
Procedure CfgClamp;
Begin
  If (CfgPort < 1) Or (CfgPort > 65535) Then CfgPort := DefPort;
  If CfgMinDialect = 0 Then CfgMinDialect := D202;
  If (CfgEncrypt < 0) Or (CfgEncrypt > 2) Then CfgEncrypt := 1;
  If (CfgMaxFail < 1) Or (CfgMaxFail > 100) Then CfgMaxFail := 5;
  If (CfgLockMin < 0) Or (CfgLockMin > 1440) Then CfgLockMin := 15;
  If CfgSrvName = '' Then CfgSrvName := 'OS2-ZERO';
End;

Procedure CfgLoad;
Var B : TBuf; K, P, Sh : LongInt; L, Key, V : String;
Begin
  CfgDefaults;
  NShares := 0;
  If Not ReadFileBuf(DataDir + '\ZEROSMB.INI', B, 262144) Then Exit;
  K := 0; Sh := -1;
  While NextLine(B, K, L) Do
  Begin
    L := Trim(L);
    If (L = '') Or (L[1] = ';') Then Continue;
    If L[1] = '[' Then
    Begin
      Sh := -1;
      If (UpStr(Copy(L, 1, 7)) = '[SHARE ') And (L[Length(L)] = ']') And (NShares < MaxShares) Then
      Begin
        V := Trim(Copy(L, 8, Length(L) - 8));
        If (V <> '') And (ShareFind(V) < 0) Then
        Begin
          Sh := NShares;
          Inc(NShares);
          ShName[Sh] := Copy(V, 1, 20); ShPath[Sh] := ''; ShRem[Sh] := ''; ShRO[Sh] := True;
          ShDef[Sh] := RtRead; ShAcl[Sh] := '';
        End;
      End;
      Continue;
    End;
    P := Pos('=', L);
    If P = 0 Then Continue;
    Key := UpStr(Trim(Copy(L, 1, P - 1))); V := Trim(Copy(L, P + 1, 255));
    If Sh >= 0 Then
    Begin
      If Key = 'PATH' Then ShPath[Sh] := Copy(V, 1, 120)
      Else If Key = 'COMMENT' Then ShRem[Sh] := Copy(V, 1, 48)
      Else If Key = 'READONLY' Then ShRO[Sh] := V <> '0'
      Else If Key = 'DEFAULT' Then ShDef[Sh] := RightOfChar(V, RtRead)
      Else If Key = 'USERS' Then ShAcl[Sh] := Copy(V, 1, 250);
    End
    Else Dummy := Ord(CfgKey(Key, V));
  End;
  BufFree(B);
  StampIni := FileStamp(DataDir + '\ZEROSMB.INI');
  { partages sans dossier : ignores }
  K := 0;
  While K < NShares Do
    If ShPath[K] = '' Then
    Begin
      For P := K To NShares - 2 Do
      Begin
        ShName[P] := ShName[P + 1]; ShPath[P] := ShPath[P + 1]; ShRem[P] := ShRem[P + 1];
        ShRO[P] := ShRO[P + 1]; ShDef[P] := ShDef[P + 1]; ShAcl[P] := ShAcl[P + 1];
      End;
      Dec(NShares);
    End
    Else Inc(K);
  CfgClamp;
End;

Function CfgSave : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufAdd(B, '; ZeroSMB - serveur de fichiers SMB d''OS2-Zero' + Crlf);
  BufAdd(B, '[ZeroSMB]' + Crlf);
  BufAdd(B, 'Port=' + IStr(CfgPort) + Crlf);
  BufAdd(B, 'NetBIOS=' + IStr(Ord(CfgNetBios)) + Crlf);
  BufAdd(B, 'MinDialect=' + DialectName(CfgMinDialect) + Crlf);
  BufAdd(B, 'RequireSigning=' + IStr(Ord(CfgSignReq)) + Crlf);
  BufAdd(B, 'Encryption=' + IStr(CfgEncrypt) + Crlf);
  BufAdd(B, 'MaxFailures=' + IStr(CfgMaxFail) + Crlf);
  BufAdd(B, 'LockMinutes=' + IStr(CfgLockMin) + Crlf);
  BufAdd(B, 'Log=' + IStr(Ord(CfgLog)) + Crlf);
  BufAdd(B, 'ServerName=' + CfgSrvName + Crlf);
  For K := 0 To NShares - 1 Do
  Begin
    BufAdd(B, Crlf + '[Share ' + ShName[K] + ']' + Crlf);
    BufAdd(B, 'Path=' + ShPath[K] + Crlf);
    BufAdd(B, 'Comment=' + ShRem[K] + Crlf);
    BufAdd(B, 'ReadOnly=' + IStr(Ord(ShRO[K])) + Crlf);
    BufAdd(B, 'Default=' + RightChar(ShDef[K]) + Crlf);
    BufAdd(B, 'Users=' + ShAcl[K] + Crlf);
  End;
  CfgSave := WriteFileBuf(DataDir + '\ZEROSMB.INI', B.P, B.Len);
  StampIni := FileStamp(DataDir + '\ZEROSMB.INI');
  BufFree(B);
End;

{ droit explicite d'un compte dans la liste "nom=W,nom=R" ; -1 : absent }
Function AclGet(Acl, Nm : String) : LongInt;
Var P, Q : LongInt; E : String;
Begin
  AclGet := -1;
  Nm := UpStr(Nm);
  While Acl <> '' Do
  Begin
    P := Pos(',', Acl);
    If P = 0 Then P := Length(Acl) + 1;
    E := Copy(Acl, 1, P - 1);
    Delete(Acl, 1, P);
    Q := Pos('=', E);
    If (Q > 0) And (UpStr(Trim(Copy(E, 1, Q - 1))) = Nm) Then AclGet := RightOfChar(Copy(E, Q + 1, 5), RtNone);
  End;
End;

Function AclSet(Acl, Nm : String; R : LongInt) : String;
Var P, Q : LongInt; E, O : String;
Begin
  O := '';
  While Acl <> '' Do
  Begin
    P := Pos(',', Acl);
    If P = 0 Then P := Length(Acl) + 1;
    E := Copy(Acl, 1, P - 1);
    Delete(Acl, 1, P);
    Q := Pos('=', E);
    If (Q > 0) And (UpStr(Trim(Copy(E, 1, Q - 1))) <> UpStr(Nm)) Then
    Begin
      If O <> '' Then O := O + ',';
      O := O + E;
    End;
  End;
  If R >= 0 Then
  Begin
    If O <> '' Then O := O + ',';
    O := O + Nm + '=' + RightChar(R);
  End;
  AclSet := Copy(O, 1, 250);
End;

{ droit effectif d'un compte sur un partage (lecture seule : au plus R) }
Function ShareRight(Sh : LongInt; Nm : String) : LongInt;
Var R : LongInt;
Begin
  R := AclGet(ShAcl[Sh], Nm);
  If R < 0 Then R := ShDef[Sh];
  If ShRO[Sh] And (R > RtRead) Then R := RtRead;
  ShareRight := R;
End;

Function RightName(R : LongInt) : String;
Begin
  Case R Of
    RtWrite : RightName := 'Lecture et '#130'criture';
    RtRead : RightName := 'Lecture';
  Else
    RightName := 'Aucun acc'#138's';
  End;
End;

{ nom de partage : 1 a 20 caracteres, lettres, chiffres, _ - $ . }
Function ShareNameOk(S : String) : Boolean;
Var K : LongInt; Ok : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 20) And (UpStr(S) <> 'IPC$');
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '_', '-', '$', '.']) Then Ok := False;
  ShareNameOk := Ok;
End;

{ dossier d'un partage : chemin complet (X:\... sous OS/2) }
Function NormDir(S : String) : String;
Var K : LongInt;
Begin
  S := Trim(S);
  {$IFDEF OS2PC}
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  If (Length(S) >= 2) And (S[2] = ':') Then S[1] := UpCase(S[1]);
  {$ELSE}
  K := 0;
  While (Length(S) > 1) And (S[Length(S)] = '/') Do Delete(S, Length(S), 1);
  {$ENDIF}
  NormDir := S;
End;

{ creer ou changer un partage ; rend '' ou la raison du refus }
Function ShareSet(Old, Nm, Path, Rem : String; RO : Boolean; Def : LongInt; Acl : String) : String;
Var K : LongInt;
Begin
  ShareSet := '';
  Nm := Trim(Nm);
  Path := NormDir(Path);
  If Not ShareNameOk(Nm) Then
  Begin
    ShareSet := 'Nom de partage invalide : 1 '#133' 20 caract'#138'res (lettres, chiffres, _ - $ .), autre que IPC$.';
    Exit;
  End;
  {$IFDEF OS2PC}
  If (Length(Path) < 3) Or (Path[2] <> ':') Or (Path[3] <> '\') Then
  Begin
    ShareSet := 'Le dossier doit '#136'tre un chemin complet (ex. D:\PARTAGE).';
    Exit;
  End;
  {$ENDIF}
  If Not IsDir(Path) Then
  Begin
    ShareSet := 'Le dossier ' + Path + ' n''existe pas.';
    Exit;
  End;
  K := ShareFind(Nm);
  If (K >= 0) And (UpStr(Old) <> UpStr(Nm)) Then
  Begin
    ShareSet := 'Le partage ' + Nm + ' existe d'#130'j'#133'.';
    Exit;
  End;
  If Old <> '' Then K := ShareFind(Old);
  If K < 0 Then
  Begin
    If NShares >= MaxShares Then
    Begin
      ShareSet := 'Trop de partages (' + IStr(MaxShares) + ' au plus).';
      Exit;
    End;
    K := NShares;
    Inc(NShares);
  End;
  ShName[K] := Nm; ShPath[K] := Path; ShRem[K] := Copy(Rem, 1, 48); ShRO[K] := RO; ShDef[K] := Def;
  ShAcl[K] := Acl;
  If Not CfgSave Then ShareSet := 'Impossible d'''#130'crire ' + DataDir + '\ZEROSMB.INI.'
  Else LogMsg('Partage ' + Nm + ' = ' + Path + ' enregistr'#130'.');
End;

Function ShareDel(Nm : String) : Boolean;
Var K, J : LongInt;
Begin
  ShareDel := False;
  K := ShareFind(Nm);
  If K < 0 Then Exit;
  For J := K To NShares - 2 Do
  Begin
    ShName[J] := ShName[J + 1]; ShPath[J] := ShPath[J + 1]; ShRem[J] := ShRem[J + 1];
    ShRO[J] := ShRO[J + 1]; ShDef[J] := ShDef[J + 1]; ShAcl[J] := ShAcl[J + 1];
  End;
  Dec(NShares);
  ShareDel := CfgSave;
  LogMsg('Partage ' + Nm + ' supprim'#130'.');
End;

{ --- comptes (ZEROSMB.USR) ---
  Ligne : nom:drapeaux:hachage chiffre:sceau. Le hachage NT est masque
  par AES-128(cle, SHA-256("ZeroSMB:" + NOM)) avec la cle de ZEROSMB.KEY
  (aleatoire, creee au premier demarrage) ; le sceau (HMAC-SHA256 tronque)
  refuse une ligne modifiee ou copiee d'un autre serveur. NTLM a besoin du
  hachage NT lui-meme : ce chiffrement protege une copie du seul fichier
  ZEROSMB.USR, pas une copie du dossier entier. }

Procedure KeyLoad;
Var B : TBuf; K : LongInt; L : String;
Begin
  UsrKeyOk := False;
  If ReadFileBuf(DataDir + '\ZEROSMB.KEY', B, 4096) Then
  Begin
    K := 0;
    While NextLine(B, K, L) Do
    Begin
      L := Trim(L);
      If (L <> '') And (L[1] <> ';') And HexTo(L, @UsrKey, 16) Then UsrKeyOk := True;
    End;
    BufFree(B);
    Exit;
  End;
  { premiere fois : cle aleatoire }
  RandFill(@UsrKey, 16);
  L := '; ZeroSMB : cle des comptes (ne pas copier ni publier)' + Crlf + HexBytes(@UsrKey, 16) + Crlf;
  UsrKeyOk := WriteFileBuf(DataDir + '\ZEROSMB.KEY', @L[1], Length(L));
End;

Procedure UsrMask(Nm : String; Var M : TB16);
Var T : TB32; K : TAesKey; S : String;
Begin
  S := 'ZeroSMB:' + UpStr(Nm);
  Sha256(@S[1], Length(S), T);
  AesSetKey(K, @UsrKey);
  AesBlock(K, @T, @M);
End;

Function UsrSeal(Nm, Fl, Enc : String) : String;
Var T : TB32; S : String;
Begin
  S := 'ZeroSMB-USR:' + Nm + ':' + Fl + ':' + Enc;
  Hmac(@UsrKey, 16, @S[1], Length(S), T);
  UsrSeal := HexBytes(@T, 8);
End;

Procedure UsersLoad;
Var B : TBuf; K, J, P1, P2, P3 : LongInt; L, Nm, Fl, Enc, Mac : String; M, H : TB16;
Begin
  NUsers := 0; UsrBad := 0;
  If Not UsrKeyOk Then Exit;
  If Not ReadFileBuf(DataDir + '\ZEROSMB.USR', B, 65536) Then Exit;
  K := 0;
  While NextLine(B, K, L) Do
  Begin
    L := Trim(L);
    If (L = '') Or (L[1] = ';') Then Continue;
    P1 := Pos(':', L);
    If P1 < 2 Then Continue;
    Nm := Copy(L, 1, P1 - 1);
    Delete(L, 1, P1);
    P2 := Pos(':', L);
    If P2 < 1 Then Continue;
    Fl := Copy(L, 1, P2 - 1);
    Delete(L, 1, P2);
    P3 := Pos(':', L);
    If P3 < 1 Then Continue;
    Enc := Copy(L, 1, P3 - 1);
    Mac := Copy(L, P3 + 1, 255);
    If (UpStr(Mac) <> UsrSeal(Nm, Fl, UpStr(Enc))) Or Not HexTo(Enc, @H, 16) Or (NUsers >= MaxUsers) Or
       (Length(Nm) > 20) Then
    Begin
      Inc(UsrBad);
      Continue;
    End;
    UsrMask(Nm, M);
    For J := 0 To 15 Do UHash[NUsers][J] := H[J] Xor M[J];
    UName[NUsers] := Nm;
    UWeak[NUsers] := Pos('W', Fl) > 0;
    UFailN[NUsers] := 0; UFailT[NUsers] := 0;
    Inc(NUsers);
  End;
  BufFree(B);
  StampUsr := FileStamp(DataDir + '\ZEROSMB.USR');
  FillChar(M, 16, 0); FillChar(H, 16, 0);
End;

Function UsersSave : Boolean;
Var B : TBuf; K, J : LongInt; M, E : TB16; Fl, Enc : String;
Begin
  UsersSave := False;
  If Not UsrKeyOk Then Exit;
  BufInit(B);
  BufAdd(B, '; ZeroSMB : comptes (nom:drapeaux:hachage NT chiffre:sceau) - jamais de mot de passe' + Crlf);
  For K := 0 To NUsers - 1 Do
  Begin
    UsrMask(UName[K], M);
    For J := 0 To 15 Do E[J] := UHash[K][J] Xor M[J];
    If UWeak[K] Then Fl := 'W' Else Fl := '-';
    Enc := HexBytes(@E, 16);
    BufAdd(B, UName[K] + ':' + Fl + ':' + Enc + ':' + UsrSeal(UName[K], Fl, Enc) + Crlf);
  End;
  UsersSave := WriteFileBuf(DataDir + '\ZEROSMB.USR', B.P, B.Len);
  StampUsr := FileStamp(DataDir + '\ZEROSMB.USR');
  BufFree(B);
  FillChar(M, 16, 0); FillChar(E, 16, 0);
End;

Function UserFind(S : String) : LongInt;
Var K : LongInt;
Begin
  UserFind := -1;
  For K := 0 To NUsers - 1 Do If UpStr(UName[K]) = UpStr(S) Then UserFind := K;
End;

{ regle de Windows : 1 a 20 caracteres, sans " / \ [ ] : ; | = , + * ?
  < > @ ni caracteres de controle ; lettres non accentuees (le hachage
  NTLMv2 met le nom en majuscules) }
Function UserNameOk(S : String) : Boolean;
Var K : LongInt; Ok, Vis : Boolean;
Begin
  Ok := (Length(S) >= 1) And (Length(S) <= 20) And (S[1] <> ' ') And (S[Length(S)] <> ' ');
  Vis := False;
  For K := 1 To Length(S) Do
  Begin
    If (Ord(S[K]) < 32) Or (Ord(S[K]) > 126) Then Ok := False
    Else If S[K] In ['"', '/', '\', '[', ']', ':', ';', '|', '=', ',', '+', '*', '?', '<', '>', '@'] Then Ok := False;
    If (S[K] <> ' ') And (S[K] <> '.') Then Vis := True;
  End;
  UserNameOk := Ok And Vis;
End;

{ 8 caracteres au moins, lettres et chiffres ; rend '' ou la raison }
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

{ mot de passe acceptable mais faible : moins de 12 caracteres, moins de
  trois sortes de caracteres, ou contenant le nom du compte (le drapeau
  est calcule a la creation ; le mot de passe n'est pas garde) }
Function PasswordWeak(Nm, S : String) : Boolean;
Var K, N : LongInt; Lo, Hi, Di, Ot : Boolean;
Begin
  Lo := False; Hi := False; Di := False; Ot := False;
  For K := 1 To Length(S) Do
    If S[K] In ['a'..'z'] Then Lo := True
    Else If S[K] In ['A'..'Z'] Then Hi := True
    Else If S[K] In ['0'..'9'] Then Di := True
    Else Ot := True;
  N := Ord(Lo) + Ord(Hi) + Ord(Di) + Ord(Ot);
  PasswordWeak := (Length(S) < 12) Or (N < 3) Or ((Length(Nm) >= 3) And (Pos(UpStr(Nm), UpStr(S)) > 0)) Or
                  (Pos('PASSWORD', UpStr(S)) > 0) Or (Pos('MOTDEPASSE', UpStr(S)) > 0) Or
                  (Pos('123456', S) > 0) Or (Pos('AZERTY', UpStr(S)) > 0) Or (Pos('QWERTY', UpStr(S)) > 0);
End;

{ creer ou changer un compte ; rend '' ou la raison du refus }
Function UserSet(Nm, Pw : String) : String;
Var K : LongInt; S : String; C : TMd; B : Array[0..199] Of Byte; N : LongInt;
Begin
  UserSet := '';
  Nm := Trim(Nm);
  If Not UserNameOk(Nm) Then
  Begin
    UserSet := 'Nom de compte invalide : 1 '#133' 20 caract'#138'res, sans accents ni " / \ [ ] : ; | = , + * ? < > @.';
    Exit;
  End;
  S := PasswordProblem(Pw);
  If S <> '' Then
  Begin
    UserSet := S;
    Exit;
  End;
  If Not UsrKeyOk Then
  Begin
    UserSet := 'Cl'#130' des comptes illisible (' + DataDir + '\ZEROSMB.KEY).';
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
    UFailN[K] := 0; UFailT[K] := 0;
  End;
  UName[K] := Nm;
  { hachage NT : MD4 du mot de passe en UTF-16LE }
  N := Uni16(@B, 0, Pw);
  MdInit(C, True);
  MdAdd(C, @B, N);
  MdDone(C, UHash[K]);
  FillChar(B, SizeOf(B), 0);
  UWeak[K] := PasswordWeak(Nm, Pw);
  If Not UsersSave Then UserSet := 'Impossible d''enregistrer ' + DataDir + '\ZEROSMB.USR.'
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
    UName[J] := UName[J + 1]; UHash[J] := UHash[J + 1]; UWeak[J] := UWeak[J + 1];
    UFailN[J] := UFailN[J + 1]; UFailT[J] := UFailT[J + 1];
  End;
  Dec(NUsers);
  FillChar(UHash[NUsers], 16, 0);
  UserDel := UsersSave;
  { droits explicites du compte retires des partages }
  For J := 0 To NShares - 1 Do ShAcl[J] := AclSet(ShAcl[J], Nm, -1);
  Dummy := Ord(CfgSave);
  LogMsg('Compte ' + Nm + ' supprim'#130'.');
End;

{ --- verrouillage apres des echecs (adresse et compte) --- }

Function IpLocked(Ip : LongInt) : Boolean;
Var K : LongInt;
Begin
  IpLocked := False;
  If CfgLockMin = 0 Then Exit;
  For K := 0 To MaxIpTrack - 1 Do
    If (FailIp[K] = Ip) And (FailN[K] >= CfgMaxFail) Then
    Begin
      If PTicks - FailT[K] < CfgLockMin * 60000 Then IpLocked := True
      Else FailN[K] := 0;
    End;
End;

Function UserLocked(U : LongInt) : Boolean;
Begin
  UserLocked := False;
  If (CfgLockMin = 0) Or (U < 0) Or (U >= NUsers) Then Exit;
  If UFailN[U] >= CfgMaxFail Then
  Begin
    If PTicks - UFailT[U] < CfgLockMin * 60000 Then UserLocked := True
    Else UFailN[U] := 0;
  End;
End;

Procedure AuthFail(Ip, U : LongInt);
Var K, Best : LongInt;
Begin
  Inc(StatFail);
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
  If (FailN[Best] = CfgMaxFail) And (CfgLockMin > 0) Then
    LogMsg('Adresse ' + IpStr(Ip) + ' verrouill'#130'e ' + IStr(CfgLockMin) + ' min apr'#138's ' + IStr(CfgMaxFail) +
           ' '#130'checs.');
  If (U >= 0) And (U < NUsers) Then
  Begin
    Inc(UFailN[U]);
    UFailT[U] := PTicks;
    If (UFailN[U] = CfgMaxFail) And (CfgLockMin > 0) Then
      LogMsg('Compte ' + UName[U] + ' verrouill'#130' ' + IStr(CfgLockMin) + ' min apr'#138's ' + IStr(CfgMaxFail) +
             ' '#130'checs.');
  End;
End;

Procedure AuthOk(Ip, U : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxIpTrack - 1 Do If FailIp[K] = Ip Then FailN[K] := 0;
  If (U >= 0) And (U < NUsers) Then UFailN[U] := 0;
End;

Function LockedCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  If CfgLockMin > 0 Then
  Begin
    For K := 0 To MaxIpTrack - 1 Do
      If (FailN[K] >= CfgMaxFail) And (PTicks - FailT[K] < CfgLockMin * 60000) Then Inc(N);
    For K := 0 To NUsers - 1 Do
      If (UFailN[K] >= CfgMaxFail) And (PTicks - UFailT[K] < CfgLockMin * 60000) Then Inc(N);
  End;
  LockedCount := N;
End;


{ ==================================================================== }
{ SPNEGO (RFC 4178) et NTLMSSP (MS-NLMP) cote serveur                   }
{ ==================================================================== }

Const
  { UNICODE, REQUEST_TARGET, SIGN, SEAL, NTLM, ALWAYS_SIGN,
    EXTENDED_SESSIONSECURITY, VERSION, 128, KEY_EXCH, 56 }
  NtMask = LongInt($E2088235);
  OidNtlm : Array[0..11] Of Byte = ($06, $0A, $2B, $06, $01, $04, $01, $82, $37, $02, $02, $0A);
  OidSpnego : Array[0..7] Of Byte = ($06, $06, $2B, $06, $01, $05, $05, $02);

{ en-tete DER en P[O] (fin E) : etiquette, longueur, taille de l'en-tete }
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

Procedure DerHdr(Var B : TBuf; Tag, Len : LongInt);
Var H : Array[0..3] Of Byte;
Begin
  H[0] := Tag;
  If Len < 128 Then
  Begin
    H[1] := Len;
    BufAddB(B, @H, 2);
  End
  Else If Len < 256 Then
  Begin
    H[1] := $81; H[2] := Len;
    BufAddB(B, @H, 3);
  End
  Else
  Begin
    H[1] := $82; H[2] := (Len Shr 8) And 255; H[3] := Len And 255;
    BufAddB(B, @H, 4);
  End;
End;

{ Dst := Tag(Src) }
Procedure DerWrap(Var Dst : TBuf; Tag : LongInt; Var Src : TBuf);
Begin
  BufInit(Dst);
  DerHdr(Dst, Tag, Src.Len);
  BufAddB(Dst, Src.P, Src.Len);
  BufFree(Src);
End;

Var
  SpnMicO, SpnMicN : LongInt;      { mechListMIC du dernier jeton lu }

{ jeton SPNEGO : trouve le jeton NTLMSSP (Tok), la liste des mecanismes
  (Mech, avec son en-tete 30) et le mechListMIC ; rend 1 (NegTokenInit),
  2 (NegTokenResp), 3 (NTLMSSP nu) ou 0 (illisible) }
Function SpnParse(P : PBytes; N : LongInt; Var TokO, TokN, MechO, MechN : LongInt) : LongInt;
Var O, E, T, L, H, T2, L2, H2, Kind, Q, QE : LongInt;
Begin
  SpnParse := 0;
  TokO := 0; TokN := 0; MechO := 0; MechN := 0;
  SpnMicO := 0; SpnMicN := 0;
  If (N >= 8) And (P^[0] = Ord('N')) And (P^[1] = Ord('T')) And (P^[2] = Ord('L')) And (P^[3] = Ord('M')) Then
  Begin
    TokO := 0; TokN := N;
    SpnParse := 3;
    Exit;
  End;
  O := 0; E := N;
  If Not DerAt(P, O, E, T, L, H) Then Exit;
  If T = $60 Then
  Begin
    { GSS-API : OID de SPNEGO puis [0] NegTokenInit }
    O := O + H; E := O + L;
    If Not DerAt(P, O, E, T, L, H) Or (T <> 6) Then Exit;
    O := O + H + L;
    If Not DerAt(P, O, E, T, L, H) Or (T <> $A0) Then Exit;
    Kind := 1;
  End
  Else If T = $A1 Then Kind := 2
  Else If T = $A0 Then Kind := 1
  Else Exit;
  O := O + H; E := O + L;
  If Not DerAt(P, O, E, T, L, H) Or (T <> $30) Then Exit;
  O := O + H; E := O + L;
  While O < E Do
  Begin
    If Not DerAt(P, O, E, T, L, H) Then Exit;
    Q := O + H; QE := Q + L;
    If (Kind = 1) And (T = $A0) Then
    Begin
      MechO := Q; MechN := L;
    End
    Else If ((Kind = 1) And (T = $A2)) Or ((Kind = 2) And (T = $A2)) Then
    Begin
      If DerAt(P, Q, QE, T2, L2, H2) And (T2 = 4) Then
      Begin
        TokO := Q + H2; TokN := L2;
      End;
    End;
    If (T = $A3) And DerAt(P, Q, QE, T2, L2, H2) And (T2 = 4) Then
    Begin
      SpnMicO := Q + H2; SpnMicN := L2;
    End;
    O := QE;
  End;
  SpnParse := Kind;
End;

{ NegTokenInit de la reponse a NEGOTIATE : mecanisme NTLMSSP seul }
Procedure SpnInit(Var Out_ : TBuf);
Var A, B : TBuf;
Begin
  BufInit(A);
  BufAddB(A, @OidNtlm, 12);
  DerWrap(B, $30, A);
  DerWrap(A, $A0, B);
  DerWrap(B, $30, A);
  DerWrap(A, $A0, B);
  BufInit(B);
  BufAddB(B, @OidSpnego, 8);
  BufAddB(B, A.P, A.Len);
  BufFree(A);
  DerWrap(Out_, $60, B);
End;

{ NegTokenResp : etat (0 accepte, 1 a poursuivre, 2 refuse), jeton, MIC }
Procedure SpnResp(Var Out_ : TBuf; State : LongInt; Tok : PBytes; TokN : LongInt; Mic : PBytes; MicN : LongInt;
                  WithMech : Boolean);
Var A, B, S : TBuf; X : Array[0..2] Of Byte;
Begin
  BufInit(S);
  X[0] := $0A; X[1] := 1; X[2] := State;
  BufInit(A);
  BufAddB(A, @X, 3);
  DerWrap(B, $A0, A);
  BufAddB(S, B.P, B.Len);
  BufFree(B);
  If WithMech Then
  Begin
    BufInit(A);
    BufAddB(A, @OidNtlm, 12);
    DerWrap(B, $A1, A);
    BufAddB(S, B.P, B.Len);
    BufFree(B);
  End;
  If TokN > 0 Then
  Begin
    BufInit(A);
    BufAddB(A, Tok, TokN);
    DerWrap(B, $04, A);
    DerWrap(A, $A2, B);
    BufAddB(S, A.P, A.Len);
    BufFree(A);
  End;
  If MicN > 0 Then
  Begin
    BufInit(A);
    BufAddB(A, Mic, MicN);
    DerWrap(B, $04, A);
    DerWrap(A, $A3, B);
    BufAddB(S, A.P, A.Len);
    BufFree(A);
  End;
  DerWrap(A, $30, S);
  DerWrap(Out_, $A1, A);
End;

Function IsNtlm(P : PBytes; O, N, Typ : LongInt) : Boolean;
Begin
  IsNtlm := (N >= 12) And (P^[O] = Ord('N')) And (P^[O + 1] = Ord('T')) And (P^[O + 2] = Ord('L')) And
            (P^[O + 3] = Ord('M')) And (P^[O + 4] = Ord('S')) And (P^[O + 5] = Ord('S')) And
            (P^[O + 6] = Ord('P')) And (P^[O + 7] = 0) And (G32(P, O + 8) = Typ);
End;

Procedure NtField(P : PBytes; F, Len, Ofs : LongInt);
Begin
  S16(P, F, Len); S16(P, F + 2, Len); S32(P, F + 4, Ofs);
End;

Function AvPut(P : PBytes; O, Id : LongInt; S : String) : LongInt;
Begin
  S16(P, O, Id); S16(P, O + 2, Length(S) * 2);
  AvPut := 4 + Uni16(P, O + 4, S);
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] In ['A'..'Z'] Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

{ cle derivee de NTLM : MD5(cle exportee + constante + 0) }
Procedure NtKey(Var Kx : TB16; Magic : String; Var Out_ : TB16);
Var B : Array[0..99] Of Byte; K : LongInt;
Begin
  For K := 0 To 15 Do B[K] := Kx[K];
  For K := 1 To Length(Magic) Do B[15 + K] := Ord(Magic[K]);
  B[16 + Length(Magic)] := 0;
  Md5Of(@B, 17 + Length(Magic), Out_);
End;

{ ==================================================================== }
{ Etat du serveur SMB : connexions, sessions, arbres, ouvertures        }
{ ==================================================================== }

Const
  ST_OK = 0;
  ST_MORE = LongInt($C0000016);
  ST_INVALID_INFO_CLASS = LongInt($C0000003);
  ST_INFO_LENGTH = LongInt($C0000004);
  ST_INVALID_HANDLE = LongInt($C0000008);
  ST_INVALID_PARAM = LongInt($C000000D);
  ST_NO_SUCH_FILE = LongInt($C000000F);
  ST_INVALID_DEVREQ = LongInt($C0000010);
  ST_EOF = LongInt($C0000011);
  ST_DENIED = LongInt($C0000022);
  ST_TOO_SMALL = LongInt($C0000023);
  ST_NAME_INVALID = LongInt($C0000033);
  ST_NAME_NOT_FOUND = LongInt($C0000034);
  ST_NAME_COLLISION = LongInt($C0000035);
  ST_PATH_NOT_FOUND = LongInt($C000003A);
  ST_LOCK_NOT_GRANTED = LongInt($C0000055);
  ST_DELETE_PENDING = LongInt($C0000056);
  ST_LOGON_FAILURE = LongInt($C000006D);
  ST_RANGE_NOT_LOCKED = LongInt($C000007E);
  ST_DISK_FULL = LongInt($C000007F);
  ST_NO_RESOURCES = LongInt($C000009A);
  ST_IS_DIRECTORY = LongInt($C00000BA);
  ST_NOT_SUPPORTED = LongInt($C00000BB);
  ST_NAME_DELETED = LongInt($C00000C9);
  ST_BAD_NETNAME = LongInt($C00000CC);
  ST_NOT_ACCEPTED = LongInt($C00000D0);
  ST_PIPE_EMPTY = LongInt($C00000D9);
  ST_DIR_NOT_EMPTY = LongInt($C0000101);
  ST_NOT_DIRECTORY = LongInt($C0000103);
  ST_FILE_CLOSED = LongInt($C0000128);
  ST_FS_DRIVER = LongInt($C000019C);
  ST_SESSION_DELETED = LongInt($C0000203);
  ST_NOT_FOUND = LongInt($C0000225);
  ST_LOCKED_OUT = LongInt($C0000234);
  ST_NOT_REPARSE = LongInt($C0000275);
  ST_NO_PREAUTH = LongInt($C05D0000);
  ST_OVERFLOW = LongInt($80000005);
  ST_NO_MORE_FILES = LongInt($80000006);
  { commandes }
  C_NEGOTIATE = 0; C_SESSION_SETUP = 1; C_LOGOFF = 2; C_TREE_CONNECT = 3; C_TREE_DISCONNECT = 4;
  C_CREATE = 5; C_CLOSE = 6; C_FLUSH = 7; C_READ = 8; C_WRITE = 9; C_LOCK = 10; C_IOCTL = 11;
  C_CANCEL = 12; C_ECHO = 13; C_QUERY_DIRECTORY = 14; C_CHANGE_NOTIFY = 15; C_QUERY_INFO = 16;
  C_SET_INFO = 17; C_OPLOCK_BREAK = 18;
  { genres d'ouverture }
  OK_FILE = 1; OK_DIR = 2; OK_PIPE = 3;

Type
  TConn = Record
    Used, Nb, NbDone, Negotiated, Closing, NoAcctLogged, CtxEnc, CtxSign : Boolean;
    Sock, Ip, T0, LastT, HoldUntil, RxLen, OutPos, Dialect, Cipher, SignAlg : LongInt;
    ClientCaps, ClientSec, NDial, BytesIn, BytesOut, Reqs : LongInt;
    Dial : Array[0..15] Of LongInt;
    ClientGuid : TB16;
    Preauth : TB64;
    Rx : PBytes;
    Out : TBuf;
  End;
  TSess = Record
    Used, Valid, SignReq, EncData, Spnego, Dead, KeyX, Logged : Boolean;
    Conn, IdLo, IdHi, User, NegFlags, T0, NSign, NFail : LongInt;
    UserName : String[20];
    Chal : Array[0..7] Of Byte;
    SessKey, SignKey, EncKey, DecKey : TB16;
    EncK, DecK, SignK : TAesKey;
    Preauth : TB64;
    NegMsg, ChalMsg, MechList : TBuf;
    EncNonce : LongInt;
  End;
  TTree = Record
    Used, Ipc : Boolean;
    Sess, Id, Right : LongInt;
    ShName : String[20];
  End;
  TOpen = Record
    Used, Wr, DelPending, ListDone : Boolean;
    Conn, Sess, Tree, Kind, H, Gen, ListPos, MaxFrag, FragLeft, RpcCtx : LongInt;
    Path : String;
    Rel : String[120];
    List, PipeIn, PipeOut : TBuf;
  End;
  TLock = Record
    Used, Excl : Boolean;
    Op, Off, Len : LongInt;
  End;

Var
  Cn : Array[0..MaxConn - 1] Of TConn;
  Ss : Array[0..MaxSess - 1] Of TSess;
  Tr : Array[0..MaxTree - 1] Of TTree;
  Op : Array[0..MaxOpen - 1] Of TOpen;
  Lk : Array[0..MaxLocks - 1] Of TLock;
  SrvGuid : TB16;
  SrvStartFt : Array[0..7] Of Byte;
  SidSeq, TidSeq, OpGen : LongInt;
  { requete en cours }
  Rq, Rp : PBytes;          { requete (en-tete compris), reponse (en-tete compris) }
  RqN, RpLen, RSt, CurC, CurS, CurT, ReqSess0, ReqSess1, LastOpen : LongInt;
  NoResp, CurEnc, SignFinal : Boolean;
  SrvRun, SrvStop : Boolean;
  SrvPort : LongInt;
  SrvMsg : String;
  NetOk : Boolean;
  SrvListen, SrvListen2 : LongInt;

Function ConnCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxConn - 1 Do If Cn[K].Used Then Inc(N);
  ConnCount := N;
End;

Function SessCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxSess - 1 Do If Ss[K].Used And Ss[K].Valid Then Inc(N);
  SessCount := N;
End;

Function OpenCount(S : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To MaxOpen - 1 Do
    If Op[K].Used And ((S < 0) Or (Op[K].Sess = S)) And (Op[K].Kind = OK_FILE) Then Inc(N);
  OpenCount := N;
End;

Procedure LockDropOpen(O : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxLocks - 1 Do If Lk[K].Used And (Lk[K].Op = O) Then Lk[K].Used := False;
End;

{ fermer une ouverture ; suppression differee faite a la derniere
  fermeture du meme chemin }
Procedure OpenClose(O : LongInt);
Var K, Other, R : LongInt; Who : String;
Begin
  If Not Op[O].Used Then Exit;
  If (Op[O].Kind = OK_FILE) And (Op[O].H <> -1) Then PFClose(Op[O].H);
  Op[O].H := -1;
  LockDropOpen(O);
  If Op[O].DelPending Then
  Begin
    Other := -1;
    For K := 0 To MaxOpen - 1 Do
      If (K <> O) And Op[K].Used And (Op[K].Kind <> OK_PIPE) And (UpStr(Op[K].Path) = UpStr(Op[O].Path)) Then Other := K;
    If Other >= 0 Then Op[Other].DelPending := True
    Else
    Begin
      If Op[O].Kind = OK_DIR Then R := PRmDir(Op[O].Path) Else R := PDelete(Op[O].Path);
      If (Op[O].Sess >= 0) And (Op[O].Sess < MaxSess) Then Who := Ss[Op[O].Sess].UserName Else Who := '?';
      If R = 0 Then LogMsg(Who + ' : supprim'#130' ' + Op[O].Path)
      Else LogMsg(Who + ' : suppression impossible de ' + Op[O].Path + ' (erreur ' + IStr(R) + ')');
    End;
  End;
  BufFree(Op[O].List); BufFree(Op[O].PipeIn); BufFree(Op[O].PipeOut);
  Op[O].Used := False;
End;

Procedure TreeDrop(T : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxOpen - 1 Do If Op[K].Used And (Op[K].Tree = T) Then OpenClose(K);
  Tr[T].Used := False;
End;

Procedure SessDrop(S : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxTree - 1 Do If Tr[K].Used And (Tr[K].Sess = S) Then TreeDrop(K);
  For K := 0 To MaxOpen - 1 Do If Op[K].Used And (Op[K].Sess = S) Then OpenClose(K);
  BufFree(Ss[S].NegMsg); BufFree(Ss[S].ChalMsg); BufFree(Ss[S].MechList);
  FillChar(Ss[S].SessKey, 16, 0); FillChar(Ss[S].SignKey, 16, 0);
  FillChar(Ss[S].EncKey, 16, 0); FillChar(Ss[S].DecKey, 16, 0);
  Ss[S].Used := False; Ss[S].Valid := False;
End;

Procedure ConnDrop(C : LongInt);
Var K : LongInt;
Begin
  If Not Cn[C].Used Then Exit;
  For K := 0 To MaxSess - 1 Do
    If Ss[K].Used And (Ss[K].Conn = C) Then
    Begin
      If Ss[K].Valid Then LogMsg('D'#130'connexion de ' + Ss[K].UserName + ' (' + IpStr(Cn[C].Ip) + ').');
      SessDrop(K);
    End;
  For K := 0 To MaxOpen - 1 Do If Op[K].Used And (Op[K].Conn = C) Then OpenClose(K);
  PSockClose(Cn[C].Sock);
  If Cn[C].Rx <> Nil Then FreeMem(Cn[C].Rx, RxCap);
  Cn[C].Rx := Nil;
  BufFree(Cn[C].Out);
  Cn[C].Used := False;
End;

Function SessFind(C, Lo, Hi : LongInt) : LongInt;
Var K : LongInt;
Begin
  SessFind := -1;
  If (Lo = 0) And (Hi = 0) Then Exit;
  For K := 0 To MaxSess - 1 Do
    If Ss[K].Used And (Ss[K].Conn = C) And (Ss[K].IdLo = Lo) And (Ss[K].IdHi = Hi) And Not Ss[K].Dead Then SessFind := K;
End;

{ session par son identifiant seul (en-tete de transformation) }
Function SessById(C, Lo, Hi : LongInt) : LongInt;
Begin
  SessById := SessFind(C, Lo, Hi);
End;

Function TreeFind(S, Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  TreeFind := -1;
  For K := 0 To MaxTree - 1 Do If Tr[K].Used And (Tr[K].Sess = S) And (Tr[K].Id = Id) Then TreeFind := K;
End;

{ identifiant de fichier (16 octets) : index, generation, verification }
Procedure PutFid(P : PBytes; O : LongInt);
Begin
  S32(P, 0, O); S32(P, 4, Op[O].Gen);
  S32(P, 8, Op[O].Gen Xor LongInt($5A3C9E17)); S32(P, 12, Op[O].Conn + $4F500000);
End;

Function AllFF(P : PBytes; N : LongInt) : Boolean;
Var K : LongInt;
Begin
  AllFF := True;
  For K := 0 To N - 1 Do If P^[K] <> $FF Then AllFF := False;
End;

{ ouverture designee par FileId (P) pour la requete en cours ; -1 }
Function FidOpen(P : PBytes) : LongInt;
Var O : LongInt;
Begin
  FidOpen := -1;
  If AllFF(P, 16) Then
  Begin
    { requete liee (compound) : derniere ouverture }
    If (LastOpen >= 0) And Op[LastOpen].Used Then FidOpen := LastOpen;
    Exit;
  End;
  O := G32(P, 0);
  If (O < 0) Or (O >= MaxOpen) Then Exit;
  If Not Op[O].Used Or (Op[O].Gen <> G32(P, 4)) Or (G32(P, 8) <> (Op[O].Gen Xor LongInt($5A3C9E17))) Or
     (Op[O].Conn <> CurC) Or (Op[O].Sess <> CurS) Then Exit;
  FidOpen := O;
End;

{ ==================================================================== }
{ Chemins : nom Unicode du client -> chemin d'OS/2 sous le partage      }
{ ==================================================================== }

{ nom de peripherique d'OS/2 ou de DOS (avec ou sans extension) }
Function IsDevice(C : String) : Boolean;
Var P : LongInt; B : String;
Begin
  B := UpStr(C);
  P := Pos('.', B);
  If P > 0 Then B := Copy(B, 1, P - 1);
  B := Trim(B);
  IsDevice := (B = 'CON') Or (B = 'PRN') Or (B = 'AUX') Or (B = 'NUL') Or (B = 'CLOCK$') Or (B = 'KBD$') Or
              (B = 'MOUSE$') Or (B = 'SCREEN$') Or (B = 'POINTER$') Or (B = 'CONIN$') Or (B = 'CONOUT$') Or
              ((Length(B) = 4) And ((Copy(B, 1, 3) = 'COM') Or (Copy(B, 1, 3) = 'LPT')) And (B[4] In ['0'..'9']));
End;

{ verifie un chemin relatif (850, separateurs deja en \) : rend '' ou la
  raison du refus ; le chemin ne peut pas sortir du partage }
Function RelCheck(R : String) : String;
Var K : LongInt; C : String; Ch : Char;
Begin
  RelCheck := '';
  If Length(R) > 200 Then
  Begin
    RelCheck := 'chemin trop long';
    Exit;
  End;
  If (R <> '') And (R[1] = '\') Then
  Begin
    RelCheck := 'chemin absolu';
    Exit;
  End;
  For K := 1 To Length(R) Do
  Begin
    Ch := R[K];
    If (Ord(Ch) < 32) Or (Ch In [':', '*', '?', '"', '<', '>', '|', '/']) Then
    Begin
      RelCheck := 'caract'#138're interdit';
      Exit;
    End;
  End;
  C := '';
  For K := 1 To Length(R) + 1 Do
    If (K > Length(R)) Or (R[K] = '\') Then
    Begin
      If (C = '') And (K <= Length(R)) Then
      Begin
        RelCheck := 'composant vide';
        Exit;
      End;
      If (C = '.') Or (C = '..') Then
      Begin
        RelCheck := '. ou .. refus'#130;
        Exit;
      End;
      If (C <> '') And IsDevice(C) Then
      Begin
        RelCheck := 'nom de p'#130'riph'#130'rique';
        Exit;
      End;
      C := '';
    End
    Else C := C + R[K];
End;

{ nom UTF-16 (P[O], N octets) -> chemin relatif verifie ; Ok faux : nom
  refuse (Why : raison) }
Function RelName(P : PBytes; O, N : LongInt; Var Ok : Boolean; Var Why : String) : String;
Var S : String; K : LongInt;
Begin
  RelName := '';
  Why := '';
  S := UniStr(P, O, N, Ok);
  If Not Ok Then
  Begin
    Why := 'caract'#138're hors de la page 850';
    Exit;
  End;
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  { "\" final toleree (dossier) }
  While (Length(S) > 0) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  Why := RelCheck(S);
  Ok := Why = '';
  RelName := S;
End;

{ chemin complet d'OS/2 : dossier du partage + relatif }
Function FullPath(Sh : LongInt; R : String) : String;
Var B : String;
Begin
  B := ShPath[Sh];
  If R = '' Then
  Begin
    FullPath := B;
    Exit;
  End;
  {$IFNDEF OS2PC}
  If (B <> '') And (B[Length(B)] <> '/') Then B := B + '\';
  {$ELSE}
  If (B <> '') And (B[Length(B)] <> '\') Then B := B + '\';
  {$ENDIF}
  FullPath := B + R;
End;

Function ParentOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') Do Dec(K);
  If K <= 1 Then ParentOf := S
  Else If (K = 3) And (S[2] = ':') Then ParentOf := Copy(S, 1, 3)
  Else ParentOf := Copy(S, 1, K - 1);
End;

Function BaseOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> '/') Do Dec(K);
  BaseOf := Copy(S, K + 1, 255);
End;

{ comparaison avec caracteres generiques (* ?, et < > " de Windows) }
Function WildMatch(N, M : String) : Boolean;
Var I, J, Si, Sj : LongInt; C : Char;
Begin
  N := Up850(N); M := Up850(M);
  For I := 1 To Length(M) Do
    If M[I] = '<' Then M[I] := '*' Else If M[I] = '>' Then M[I] := '?' Else If M[I] = '"' Then M[I] := '.';
  If (M = '*') Or (M = '*.*') Or (M = '') Then
  Begin
    WildMatch := True;
    Exit;
  End;
  I := 1; J := 1; Si := 0; Sj := 0;
  While I <= Length(N) Do
  Begin
    If J <= Length(M) Then C := M[J] Else C := #0;
    If (C = '?') Or ((C <> #0) And (C <> '*') And (C = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If C = '*' Then
    Begin
      Si := I; Sj := J;
      Inc(J);
    End
    Else If Sj > 0 Then
    Begin
      Inc(Si);
      I := Si; J := Sj + 1;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  WildMatch := J > Length(M);
End;

{ code d'erreur d'OS/2 -> statut NT }
Function NtOfErr(E : LongInt) : LongInt;
Begin
  Case E Of
    0 : NtOfErr := ST_OK;
    ER_NOFILE : NtOfErr := ST_NAME_NOT_FOUND;
    ER_NOPATH : NtOfErr := ST_PATH_NOT_FOUND;
    ER_DENIED, 19 : NtOfErr := ST_DENIED;
    ER_EXISTS, 183 : NtOfErr := ST_NAME_COLLISION;
    ER_DISKFULL, 39 : NtOfErr := ST_DISK_FULL;
    ER_NOTEMPTY : NtOfErr := ST_DIR_NOT_EMPTY;
    ER_BADNAME, 206 : NtOfErr := ST_NAME_INVALID;
    32, 33 : NtOfErr := LongInt($C0000043);
  Else
    NtOfErr := ST_DENIED;
  End;
End;

{ attributs SMB d'un etat de fichier }
Function SmbAttr(Var St : TStat) : LongInt;
Var A : LongInt;
Begin
  A := St.Attr And $37;
  If A = 0 Then A := $80;
  SmbAttr := A;
End;

{ numero de fichier (FileId de l'index, 8 octets) : hachage du chemin }
Procedure IndexOf(S : String; P : PBytes);
Var T : TB32; K : LongInt;
Begin
  S := Up850(S);
  Sha256(@S[1], Length(S), T);
  For K := 0 To 7 Do P^[K] := T[K];
  P^[7] := P^[7] And $7F;
End;


{ ==================================================================== }
{ Moteur SMB2/SMB3                                                     }
{ ==================================================================== }

Var
  RpMem : PBytes;               { reponse en cours (en-tete + corps) }
  Chain : TBuf;                 { reponses d'une chaine composee }
  PreauthRespSess, DropSessAfter : LongInt;
  KickConn : Array[0..MaxConn - 1] Of Boolean;
  RefId : LongInt;

{ --- lecture de la requete (corps a partir de 64) --- }
Function RB(O : LongInt) : LongInt;
Begin
  If 64 + O < RqN Then RB := Rq^[64 + O] Else RB := 0;
End;

Function RW(O : LongInt) : LongInt;
Begin
  If 64 + O + 1 < RqN Then RW := G16(Rq, 64 + O) Else RW := 0;
End;

Function RD(O : LongInt) : LongInt;
Begin
  If 64 + O + 3 < RqN Then RD := G32(Rq, 64 + O) Else RD := 0;
End;

{ --- ecriture de la reponse (corps a partir de 64) --- }
Procedure WB(O, V : LongInt);
Begin
  Rp^[64 + O] := V And 255;
End;

Procedure WW(O, V : LongInt);
Begin
  S16(Rp, 64 + O, V);
End;

Procedure WD(O, V : LongInt);
Begin
  S32(Rp, 64 + O, V);
End;

{ corps de N octets mis a zero }
Procedure Body(N : LongInt);
Begin
  FillChar(Rp^[64], N, 0);
  RpLen := 64 + N;
End;

Procedure ErrBody;
Begin
  Body(9);
  WW(0, 9);
End;

{ reponse d'erreur }
Procedure Fail(St : LongInt);
Begin
  RSt := St;
  ErrBody;
End;

{ le champ (O, L) de la requete (depuis l'en-tete) est-il dedans ? }
Function InReq(O, L : LongInt) : Boolean;
Begin
  InReq := (L = 0) Or ((O >= 64) And (L >= 0) And (O + L <= RqN));
End;

{ --- signature et chiffrement --- }

Procedure SignCompute(S : LongInt; P : PBytes; N : LongInt; Var Sig : TB16);
Var T : TB32; K : LongInt;
Begin
  If (Cn[Ss[S].Conn].Dialect >= D300) And (Cn[Ss[S].Conn].SignAlg = 1) Then AesCmac(Ss[S].SignK, P, N, Sig)
  Else
  Begin
    Hmac(@Ss[S].SignKey, 16, P, N, T);
    For K := 0 To 15 Do Sig[K] := T[K];
  End;
End;

Procedure SignMsg(S : LongInt; P : PBytes; N : LongInt);
Var Sig : TB16; K : LongInt;
Begin
  S32(P, 16, G32(P, 16) Or 8);
  FillChar(P^[48], 16, 0);
  SignCompute(S, P, N, Sig);
  For K := 0 To 15 Do P^[48 + K] := Sig[K];
  Inc(Ss[S].NSign);
End;

Function SignOk(S : LongInt; P : PBytes; N : LongInt) : Boolean;
Var Sig, Got : TB16; K : LongInt;
Begin
  For K := 0 To 15 Do
  Begin
    Got[K] := P^[48 + K];
    P^[48 + K] := 0;
  End;
  SignCompute(S, P, N, Sig);
  For K := 0 To 15 Do P^[48 + K] := Got[K];
  SignOk := SameBytes(@Sig, @Got, 16);
End;

{ chiffre Src (N octets) pour la session S : Dst recoit l'en-tete de
  transformation (52 octets) puis le message chiffre }
Procedure EncryptMsg(S : LongInt; Src : PBytes; N : LongInt; Var Dst : TBuf);
Var H : Array[0..51] Of Byte; Ok : Boolean;
Begin
  FillChar(H, 52, 0);
  H[0] := $FD; H[1] := Ord('S'); H[2] := Ord('M'); H[3] := Ord('B');
  Inc(Ss[S].EncNonce);
  S32(@H, 20, Ss[S].EncNonce);
  RandFill(@H[24], 7);
  If Cn[Ss[S].Conn].Cipher = 2 Then RandFill(@H[31], 1);
  S32(@H, 36, N);
  S16(@H, 42, 1);
  S32(@H, 44, Ss[S].IdLo); S32(@H, 48, Ss[S].IdHi);
  BufInit(Dst);
  If Not BufGrow(Dst, 52 + N) Then Exit;
  If Cn[Ss[S].Conn].Cipher = 2 Then
    Ok := AesGcm(Ss[S].EncK, @H[20], @H[20], 32, Src, N, @Dst.P^[52], @H[4], False)
  Else
    Ok := AesCcm(Ss[S].EncK, @H[20], @H[20], 32, Src, N, @Dst.P^[52], @H[4], False);
  Move(H, Dst.P^[0], 52);
  Dst.Len := 52 + N;
End;

{ dechiffre un message (en-tete de transformation en P) en place :
  rend la session ou -1 }
Function DecryptMsg(C : LongInt; P : PBytes; N : LongInt) : LongInt;
Var S, L : LongInt; Ok : Boolean;
Begin
  DecryptMsg := -1;
  If N < 52 + 64 Then Exit;
  S := SessById(C, G32(P, 44), G32(P, 48));
  If (S < 0) Or Not Ss[S].Valid Or (Cn[C].Dialect < D300) Or (Cn[C].Cipher = 0) Then Exit;
  L := G32(P, 36);
  If (L <> N - 52) Or (G16(P, 42) <> 1) Then Exit;
  If Cn[C].Cipher = 2 Then
    Ok := AesGcm(Ss[S].DecK, @P^[20], @P^[20], 32, @P^[52], L, @P^[52], @P^[4], True)
  Else
    Ok := AesCcm(Ss[S].DecK, @P^[20], @P^[20], 32, @P^[52], L, @P^[52], @P^[4], True);
  If Ok Then DecryptMsg := S;
End;

{ --- etat d'un fichier pour les reponses --- }

Function OpenStat(O : LongInt; Var St : TStat) : Boolean;
Var R : LongInt;
Begin
  R := PStat(Op[O].Path, St);
  If (R <> 0) And (Op[O].Kind = OK_DIR) Then
  Begin
    { racine d'un disque : pas d'etat sous OS/2 }
    St.Attr := FA_DIR; St.Size := 0; St.MTime := NowUnix; St.CTime := St.MTime; St.ATime := St.MTime;
    R := 0;
  End;
  If (R = 0) And (Op[O].Kind = OK_FILE) And (Op[O].H <> -1) Then St.Size := PFSize(Op[O].H);
  OpenStat := R = 0;
End;

Function AllocOf(Sz : LongInt) : LongInt;
Begin
  AllocOf := (Sz + 4095) And Not 4095;
End;

{ temps (creation, acces, ecriture, changement) a P }
Procedure PutTimes(P : PBytes; Var St : TStat);
Begin
  FileTimeOf(St.CTime, @P^[0]);
  FileTimeOf(St.ATime, @P^[8]);
  FileTimeOf(St.MTime, @P^[16]);
  FileTimeOf(St.MTime, @P^[24]);
End;

{ ==================================================================== }
{ NEGOTIATE                                                             }
{ ==================================================================== }

Function DialectAllowed(D : LongInt) : Boolean;
Begin
  DialectAllowed := ((D = D202) Or (D = D210) Or (D = D300) Or (D = D302) Or (D = D311)) And (D >= CfgMinDialect);
End;

Procedure NegResp(C, D : LongInt);
Var Spn : TBuf; Sm, Caps, O, Cnt : LongInt;
Begin
  Body(64);
  WW(0, 65);
  Sm := 1;
  If CfgSignReq Then Sm := 3;
  WW(2, Sm);
  WW(4, D);
  Move(SrvGuid, Rp^[64 + 8], 16);
  Caps := 0;
  If (D >= D300) And (D <> D311) And (CfgEncrypt > 0) And ((Cn[C].ClientCaps And $40) <> 0) Then Caps := Caps Or $40;
  WD(24, Caps);
  WD(28, MaxIo); WD(32, MaxIo); WD(36, MaxIo);
  FileTimeOf(NowUnix, @Rp^[64 + 40]);
  Move(SrvStartFt, Rp^[64 + 48], 8);
  If D = D311 Then FillChar(Rp^[64 + 48], 8, 0);
  SpnInit(Spn);
  WW(56, 128); WW(58, Spn.Len);
  Move(Spn.P^[0], Rp^[128], Spn.Len);
  RpLen := 128 + Spn.Len;
  BufFree(Spn);
  If D = D311 Then
  Begin
    { contextes : integrite (SHA-512), chiffrement, signature }
    While (RpLen And 7) <> 0 Do
    Begin
      Rp^[RpLen] := 0; Inc(RpLen);
    End;
    WD(60, RpLen);
    O := RpLen; Cnt := 0;
    FillChar(Rp^[O], 8 + 38, 0);
    S16(Rp, O, 1); S16(Rp, O + 2, 38);
    S16(Rp, O + 8, 1); S16(Rp, O + 10, 32); S16(Rp, O + 12, 1);
    RandFill(@Rp^[O + 14], 32);
    O := O + 46; Inc(Cnt);
    If Cn[C].CtxEnc Then
    Begin
      While (O And 7) <> 0 Do
      Begin
        Rp^[O] := 0; Inc(O);
      End;
      FillChar(Rp^[O], 12, 0);
      S16(Rp, O, 2); S16(Rp, O + 2, 4); S16(Rp, O + 8, 1); S16(Rp, O + 10, Cn[C].Cipher);
      O := O + 12; Inc(Cnt);
    End;
    If Cn[C].CtxSign Then
    Begin
      While (O And 7) <> 0 Do
      Begin
        Rp^[O] := 0; Inc(O);
      End;
      FillChar(Rp^[O], 12, 0);
      S16(Rp, O, 8); S16(Rp, O + 2, 4); S16(Rp, O + 8, 1); S16(Rp, O + 10, Cn[C].SignAlg);
      O := O + 12; Inc(Cnt);
    End;
    WW(6, Cnt);
    RpLen := O;
  End;
End;

Procedure DoNegotiate(C : LongInt);
Var N, K, D, Best, O, E, T, L, J, Cnt : LongInt; HasPre, CipherSeen : Boolean;
Begin
  If Cn[C].Negotiated Then
  Begin
    { second NEGOTIATE : interdit, la connexion est fermee }
    Cn[C].Closing := True;
    NoResp := True;
    Exit;
  End;
  N := RW(2);
  If (RW(0) <> 36) Or (N < 1) Or (N > 64) Or Not InReq(64 + 36, N * 2) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  Cn[C].ClientSec := RW(4);
  Cn[C].ClientCaps := RD(8);
  Move(Rq^[64 + 12], Cn[C].ClientGuid, 16);
  Best := 0;
  Cn[C].NDial := 0; Cn[C].CtxEnc := False; Cn[C].CtxSign := False;
  For K := 0 To N - 1 Do
  Begin
    D := RW(36 + K * 2);
    If K < 16 Then Cn[C].Dial[K] := D;
    If DialectAllowed(D) And (D > Best) Then Best := D;
  End;
  Cn[C].NDial := MinI(N, 16);
  If Best = 0 Then
  Begin
    LogMsg(IpStr(Cn[C].Ip) + ' : aucun dialecte commun (minimum ' + DialectName(CfgMinDialect) + ').');
    Fail(ST_NOT_SUPPORTED);
    Cn[C].Closing := True;
    Exit;
  End;
  Cn[C].Dialect := Best;
  Cn[C].Cipher := 0; Cn[C].SignAlg := 0;
  If Best >= D300 Then
  Begin
    Cn[C].SignAlg := 1;
    If (Best < D311) And (CfgEncrypt > 0) And ((Cn[C].ClientCaps And $40) <> 0) Then Cn[C].Cipher := 1;
  End;
  If Best = D311 Then
  Begin
    { contextes du client }
    HasPre := False; CipherSeen := False;
    O := RD(28); Cnt := RW(32);
    Cn[C].SignAlg := 1;
    For K := 1 To Cnt Do
    Begin
      While (O And 7) <> 0 Do Inc(O);
      If Not InReq(O, 8) Then Break;
      T := G16(Rq, O); L := G16(Rq, O + 2);
      If Not InReq(O + 8, L) Then Break;
      E := O + 8;
      If (T = 1) And (L >= 4) Then
      Begin
        For J := 0 To G16(Rq, E) - 1 Do
          If (E + 4 + J * 2 + 1 < O + 8 + L) And (G16(Rq, E + 4 + J * 2) = 1) Then HasPre := True;
      End
      Else If (T = 2) And (L >= 2) Then
      Begin
        CipherSeen := True;
        For J := 0 To G16(Rq, E) - 1 Do
          If E + 2 + J * 2 + 1 < O + 8 + L Then
          Begin
            D := G16(Rq, E + 2 + J * 2);
            If (CfgEncrypt > 0) And (D = 2) Then Cn[C].Cipher := 2;
            If (CfgEncrypt > 0) And (D = 1) And (Cn[C].Cipher = 0) Then Cn[C].Cipher := 1;
          End;
      End
      Else If (T = 8) And (L >= 2) Then
      Begin
        Cn[C].CtxSign := True;
        Cn[C].SignAlg := -1;
        For J := 0 To G16(Rq, E) - 1 Do
          If E + 2 + J * 2 + 1 < O + 8 + L Then
          Begin
            D := G16(Rq, E + 2 + J * 2);
            If D = 1 Then Cn[C].SignAlg := 1;
            If (D = 0) And (Cn[C].SignAlg < 0) Then Cn[C].SignAlg := 0;
          End;
        If Cn[C].SignAlg < 0 Then Cn[C].SignAlg := 1;
      End;
      O := E + L;
    End;
    Cn[C].CtxEnc := CipherSeen;
    If Not HasPre Then
    Begin
      Fail(ST_INVALID_PARAM);
      Cn[C].Closing := True;
      Exit;
    End;
    FillChar(Cn[C].Preauth, 64, 0);
    PreauthAdd(Cn[C].Preauth, Rq, RqN);
  End;
  Cn[C].Negotiated := True;
  NegResp(C, Best);
End;

{ negociation SMB1 de plusieurs protocoles : seule la bascule vers SMB2
  est acceptee (SMB1 est toujours refuse) }
Procedure DoSmb1(C : LongInt; P : PBytes; N : LongInt);
Var K, Bc : LongInt; S : String; Wild, Two : Boolean;
Begin
  NoResp := True;
  Cn[C].Closing := True;
  If Cn[C].Negotiated Or (N < 35) Or (P^[4] <> $72) Then
  Begin
    LogMsg(IpStr(Cn[C].Ip) + ' : requ'#136'te SMB1 refus'#130'e (SMB1 n''est pas servi).');
    Exit;
  End;
  Bc := G16(P, 33);
  K := 35; S := ''; Wild := False; Two := False;
  While (K < N) And (K < 35 + Bc) Do
  Begin
    If P^[K] = 0 Then
    Begin
      If S = 'SMB 2.???' Then Wild := True;
      If S = 'SMB 2.002' Then Two := True;
      S := '';
    End
    Else If (P^[K] <> 2) Or (S <> '') Then
    Begin
      If Length(S) < 40 Then S := S + Chr(P^[K]);
    End;
    Inc(K);
  End;
  If Not (Wild Or (Two And DialectAllowed(D202))) Then
  Begin
    LogMsg(IpStr(Cn[C].Ip) + ' : client SMB1 seul refus'#130' (SMB1 n''est pas servi).');
    Exit;
  End;
  { reponse SMB2 NEGOTIATE }
  Cn[C].Closing := False;
  NoResp := False;
  FillChar(Rp^[0], 64, 0);
  Rp^[0] := $FE; Rp^[1] := Ord('S'); Rp^[2] := Ord('M'); Rp^[3] := Ord('B');
  S16(Rp, 4, 64); S16(Rp, 14, 1); S32(Rp, 16, 1);
  If Wild Then
    NegResp(C, $02FF)
  Else
  Begin
    Cn[C].Dialect := D202; Cn[C].Negotiated := True;
    NegResp(C, D202);
  End;
  RSt := 0;
End;

{ ==================================================================== }
{ SESSION_SETUP : SPNEGO + NTLMv2                                       }
{ ==================================================================== }

Procedure NtChallenge(S : LongInt; Var B : TBuf);
Var M : Array[0..511] Of Byte; F, N, Ti, Dn : LongInt; Ft : Array[0..7] Of Byte;
Begin
  FillChar(M, SizeOf(M), 0);
  M[0] := Ord('N'); M[1] := Ord('T'); M[2] := Ord('L'); M[3] := Ord('M'); M[4] := Ord('S'); M[5] := Ord('S');
  M[6] := Ord('P'); M[7] := 0;
  S32(@M, 8, 2);
  F := (Ss[S].NegFlags And NtMask) Or $00800000 Or $00020000 Or $200 Or 1 Or 4 Or $80000 Or $8000 Or $02000000;
  Ss[S].NegFlags := F;
  S32(@M, 20, F);
  Move(Ss[S].Chal, M[24], 8);
  M[48] := 6; M[49] := 1; S16(@M, 50, 7601); M[55] := 15;
  N := 56;
  Dn := Uni16(@M, N, CfgSrvName);
  NtField(@M, 12, Dn, N);
  N := N + Dn;
  Ti := N;
  N := N + AvPut(@M, N, 2, CfgSrvName);
  N := N + AvPut(@M, N, 1, CfgSrvName);
  N := N + AvPut(@M, N, 4, LowStr(CfgSrvName));
  N := N + AvPut(@M, N, 3, LowStr(CfgSrvName));
  S16(@M, N, 7); S16(@M, N + 2, 8);
  FileTimeOf(NowUnix, @Ft);
  Move(Ft, M[N + 4], 8);
  N := N + 12;
  S32(@M, N, 0);
  N := N + 4;
  NtField(@M, 40, N - Ti, Ti);
  BufInit(B);
  BufAddB(B, @M, N);
End;

{ cle derivee de NTLM sur les Kl premiers octets de la cle }
Procedure NtKeyN(Var Kx : TB16; Kl : LongInt; Magic : String; Var Out_ : TB16);
Var B : Array[0..99] Of Byte; K : LongInt;
Begin
  For K := 0 To Kl - 1 Do B[K] := Kx[K];
  For K := 1 To Length(Magic) Do B[Kl - 1 + K] := Ord(Magic[K]);
  B[Kl + Length(Magic)] := 0;
  Md5Of(@B, Kl + 1 + Length(Magic), Out_);
End;

{ signature NTLM (GSS_GetMIC, securite de session etendue) d'un message,
  numero de sequence 0 : version 1, somme de 8 octets, numero }
Procedure NtMic(S : LongInt; ToClient : Boolean; P : PBytes; N : LongInt; Var Out_ : TB16);
Var SignK, SealK, H : TB16; R : TRc4; Sq : Array[0..3] Of Byte; Kl : LongInt; Cs : Array[0..7] Of Byte;
Begin
  Kl := 16;
  If (Ss[S].NegFlags And $20000000) = 0 Then
  Begin
    If (Ss[S].NegFlags And LongInt($80000000)) <> 0 Then Kl := 7 Else Kl := 5;
  End;
  If ToClient Then
  Begin
    NtKeyN(Ss[S].SessKey, 16, 'session key to server-to-client signing key magic constant', SignK);
    NtKeyN(Ss[S].SessKey, Kl, 'session key to server-to-client sealing key magic constant', SealK);
  End
  Else
  Begin
    NtKeyN(Ss[S].SessKey, 16, 'session key to client-to-server signing key magic constant', SignK);
    NtKeyN(Ss[S].SessKey, Kl, 'session key to client-to-server sealing key magic constant', SealK);
  End;
  FillChar(Sq, 4, 0);
  HmacMd5(@SignK, 16, @Sq, 4, P, N, H);
  Move(H, Cs, 8);
  If (Ss[S].NegFlags And $40000000) <> 0 Then
  Begin
    Rc4Init(R, @SealK, 16);
    Rc4(R, @Cs, @Cs, 8);
  End;
  FillChar(Out_, 16, 0);
  Out_[0] := 1;
  Move(Cs, Out_[4], 8);
End;

{ derivation des cles de SMB a partir de la cle de session }
Procedure SessKeys(S : LongInt);
Var C : LongInt; Ctx : Array[0..15] Of Byte; Lb : String;
Begin
  C := Ss[S].Conn;
  If Cn[C].Dialect < D300 Then
  Begin
    Ss[S].SignKey := Ss[S].SessKey;
    Exit;
  End;
  If Cn[C].Dialect = D311 Then
  Begin
    Kdf108(@Ss[S].SessKey, 'SMBSigningKey', @Ss[S].Preauth, 64, Ss[S].SignKey);
    Kdf108(@Ss[S].SessKey, 'SMBS2CCipherKey', @Ss[S].Preauth, 64, Ss[S].EncKey);
    Kdf108(@Ss[S].SessKey, 'SMBC2SCipherKey', @Ss[S].Preauth, 64, Ss[S].DecKey);
  End
  Else
  Begin
    Lb := 'SmbSign'#0;
    Move(Lb[1], Ctx, 8);
    Kdf108(@Ss[S].SessKey, 'SMB2AESCMAC', @Ctx, 8, Ss[S].SignKey);
    Lb := 'ServerOut'#0;
    Move(Lb[1], Ctx, 10);
    Kdf108(@Ss[S].SessKey, 'SMB2AESCCM', @Ctx, 10, Ss[S].EncKey);
    Lb := 'ServerIn '#0;
    Move(Lb[1], Ctx, 10);
    Kdf108(@Ss[S].SessKey, 'SMB2AESCCM', @Ctx, 10, Ss[S].DecKey);
  End;
  AesSetKey(Ss[S].SignK, @Ss[S].SignKey);
  AesSetKey(Ss[S].EncK, @Ss[S].EncKey);
  AesSetKey(Ss[S].DecK, @Ss[S].DecKey);
End;

Function NewSess(C : LongInt) : LongInt;
Var K, J : LongInt;
Begin
  NewSess := -1;
  For K := 0 To MaxSess - 1 Do
    If Not Ss[K].Used Then
    Begin
      FillChar(Ss[K], SizeOf(TSess), 0);
      BufInit(Ss[K].NegMsg); BufInit(Ss[K].ChalMsg); BufInit(Ss[K].MechList);
      Ss[K].Used := True; Ss[K].Conn := C; Ss[K].User := -1; Ss[K].T0 := PTicks;
      Inc(SidSeq);
      Ss[K].IdLo := (SidSeq Shl 8) Or K;
      RandFill(@J, 4);
      Ss[K].IdHi := (J And $7FFF0000) Or $1000;
      Ss[K].Preauth := Cn[C].Preauth;
      NewSess := K;
      Exit;
    End;
End;

{ ouverture de session finie : NTLM AUTHENTICATE (A, N octets) }
Function NtAuth(S : LongInt; A : PBytes; N : LongInt; Var Why : String) : LongInt;
Var C, U, NtL, NtO, DL, DO_, UL, UO, KL, KO, Fl, K, Av, AvId, AvL : LongInt;
    UpU : Array[0..127] Of Byte; V2, Proof, Base, Mic, Got : TB16; R : TRc4; Ok, HasMic : Boolean;
    Nm : String; M : TBuf;
Begin
  NtAuth := ST_LOGON_FAILURE;
  C := Ss[S].Conn;
  Why := 'message NTLM illisible';
  If (N < 64) Or Not IsNtlm(A, 0, N, 3) Then Exit;
  NtL := G16(A, 20); NtO := G32(A, 24);
  DL := G16(A, 28); DO_ := G32(A, 32);
  UL := G16(A, 36); UO := G32(A, 40);
  KL := G16(A, 52); KO := G32(A, 56);
  Fl := G32(A, 60);
  If (NtO < 0) Or (NtO + NtL > N) Or (DO_ < 0) Or (DO_ + DL > N) Or (UO < 0) Or (UO + UL > N) Or (UL > 128) Or
     (KO < 0) Or (KO + KL > N) Then Exit;
  Nm := UniStr(A, UO, UL, Ok);
  If Not Ok Then Nm := '?';
  Ss[S].UserName := Copy(Nm, 1, 20);
  If (UL = 0) And (NtL = 0) Then
  Begin
    Why := 'acc'#138's anonyme refus'#130;
    NtAuth := ST_DENIED;
    Exit;
  End;
  If NtL <= 24 Then
  Begin
    Why := 'NTLMv1 ou LM refus'#130' (NTLMv2 seulement)';
    Exit;
  End;
  If NtL < 16 + 28 Then Exit;
  U := UserFind(Nm);
  Ss[S].User := U;
  If (U < 0) Or Not Ok Then
  Begin
    Why := 'compte inconnu';
    Exit;
  End;
  If UserLocked(U) Then
  Begin
    Why := 'compte verrouill'#130;
    NtAuth := ST_LOCKED_OUT;
    Exit;
  End;
  { NTOWFv2 = HMAC-MD5(hachage NT, MAJ(nom) + domaine) }
  For K := 0 To UL - 1 Do UpU[K] := A^[UO + K];
  K := 0;
  While K < UL Do
  Begin
    If (UpU[K] >= 97) And (UpU[K] <= 122) And (UpU[K + 1] = 0) Then UpU[K] := UpU[K] - 32;
    K := K + 2;
  End;
  HmacMd5(@UHash[U], 16, @UpU, UL, @A^[DO_], DL, V2);
  HmacMd5(@V2, 16, @Ss[S].Chal, 8, @A^[NtO + 16], NtL - 16, Proof);
  If Not SameBytes(@Proof, @A^[NtO], 16) Then
  Begin
    Why := 'mot de passe incorrect';
    Exit;
  End;
  If (A^[NtO + 16] <> 1) Or (A^[NtO + 17] <> 1) Then Exit;
  HmacMd5(@V2, 16, @Proof, 16, Nil, 0, Base);
  Ss[S].NegFlags := Ss[S].NegFlags And Fl;
  If ((Fl And $40000000) <> 0) And (KL = 16) Then
  Begin
    Rc4Init(R, @Base, 16);
    Rc4(R, @A^[KO], @Ss[S].SessKey, 16);
    Ss[S].NegFlags := Ss[S].NegFlags Or $40000000;
  End
  Else
  Begin
    Ss[S].SessKey := Base;
    Ss[S].NegFlags := Ss[S].NegFlags And Not $40000000;
  End;
  { MIC du message AUTHENTICATE (MsvAvFlags bit 2) }
  HasMic := False;
  Av := NtO + 16 + 28;
  While Av + 4 <= NtO + NtL Do
  Begin
    AvId := G16(A, Av); AvL := G16(A, Av + 2);
    If AvId = 0 Then Break;
    If (AvId = 6) And (AvL >= 4) And ((G32(A, Av + 4) And 2) <> 0) Then HasMic := True;
    Av := Av + 4 + AvL;
  End;
  If HasMic And (N >= 88) Then
  Begin
    Move(A^[72], Got, 16);
    FillChar(A^[72], 16, 0);
    BufInit(M);
    BufAddB(M, Ss[S].NegMsg.P, Ss[S].NegMsg.Len);
    BufAddB(M, Ss[S].ChalMsg.P, Ss[S].ChalMsg.Len);
    BufAddB(M, A, N);
    HmacMd5(@Ss[S].SessKey, 16, M.P, M.Len, Nil, 0, Mic);
    BufFree(M);
    Move(Got, A^[72], 16);
    If Not SameBytes(@Mic, @Got, 16) Then
    Begin
      Why := 'MIC NTLM incorrect';
      Exit;
    End;
  End;
  FillChar(V2, 16, 0); FillChar(Base, 16, 0);
  Why := '';
  NtAuth := ST_OK;
End;

Procedure SetupResp(Tok : PBytes; TokN, Flags : LongInt);
Begin
  Body(8);
  WW(0, 9); WW(2, Flags);
  If TokN > 0 Then
  Begin
    WW(4, 72); WW(6, TokN);
    Move(Tok^[0], Rp^[72], TokN);
    RpLen := 72 + TokN;
  End
  Else
  Begin
    Rp^[72] := 0;
    RpLen := 73;
  End;
End;

Procedure DoSessionSetup(C : LongInt);
Var S, SO, SN, Kind, TokO, TokN, MechO, MechN, St, Fl, MicO, MicN : LongInt; Tok : PBytes; B, R : TBuf;
    Why : String; Mic : TB16; Ok : Boolean;
Begin
  If Not Cn[C].Negotiated Or (Cn[C].Dialect = $02FF) Then
  Begin
    Fail(ST_DENIED);
    Exit;
  End;
  SO := RW(12); SN := RW(14);
  If (RW(0) <> 25) Or Not InReq(SO, SN) Or (SN = 0) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  If (RB(2) And 1) <> 0 Then
  Begin
    { liaison d'un canal (multicanal) : non servie }
    Fail(ST_NOT_SUPPORTED);
    Exit;
  End;
  Tok := @Rq^[SO];
  If NUsers = 0 Then
  Begin
    If Not Cn[C].NoAcctLogged Then
      LogMsg(IpStr(Cn[C].Ip) + ' : refus'#130' - aucun compte n''est cr'#130#130', aucun partage n''est offert.');
    Cn[C].NoAcctLogged := True;
    Inc(StatRefused);
    Fail(ST_DENIED);
    Exit;
  End;
  If IpLocked(Cn[C].Ip) Then
  Begin
    LogMsg(IpStr(Cn[C].Ip) + ' : refus'#130' (adresse verrouill'#130'e).');
    Inc(StatRefused);
    Fail(ST_LOCKED_OUT);
    Cn[C].HoldUntil := PTicks + 1000;
    Exit;
  End;
  S := CurS;
  If ReqSess0 Or ReqSess1 <> 0 Then
  Begin
    If S < 0 Then
    Begin
      Fail(ST_SESSION_DELETED);
      Exit;
    End;
    If Ss[S].Valid Then
    Begin
      { nouvelle authentification d'une session ouverte : refusee }
      Fail(ST_NOT_SUPPORTED);
      Exit;
    End;
  End
  Else
  Begin
    S := NewSess(C);
    If S < 0 Then
    Begin
      Fail(ST_NO_RESOURCES);
      Exit;
    End;
    CurS := S;
  End;
  If Cn[C].Dialect = D311 Then PreauthAdd(Ss[S].Preauth, Rq, RqN);
  Kind := SpnParse(Tok, SN, TokO, TokN, MechO, MechN);
  MicO := SpnMicO; MicN := SpnMicN;
  If Kind = 0 Then
  Begin
    SessDrop(S); CurS := -1;
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  If Kind <> 3 Then Ss[S].Spnego := True;
  If (Kind = 1) And (MechN > 0) And (Ss[S].MechList.Len = 0) Then BufAddB(Ss[S].MechList, @Tok^[MechO], MechN);
  If Ss[S].ChalMsg.Len = 0 Then
  Begin
    { premier tour : NTLM NEGOTIATE -> CHALLENGE }
    If (TokN = 0) Or Not IsNtlm(Tok, TokO, TokN, 1) Then
    Begin
      If Kind = 1 Then
      Begin
        { pas de jeton NTLMSSP (ou jeton optimiste d'un autre mecanisme) :
          proposer NTLMSSP }
        SpnResp(R, 1, Nil, 0, Nil, 0, True);
        RSt := ST_MORE;
        SetupResp(R.P, R.Len, 0);
        BufFree(R);
        PreauthRespSess := S;
        Exit;
      End;
      LogMsg(IpStr(Cn[C].Ip) + ' : m'#130'canisme d''authentification refus'#130' (NTLMv2 seulement).');
      SessDrop(S); CurS := -1;
      Fail(ST_LOGON_FAILURE);
      Exit;
    End;
    BufAddB(Ss[S].NegMsg, @Tok^[TokO], TokN);
    If TokN >= 16 Then Ss[S].NegFlags := G32(Tok, TokO + 12);
    RandFill(@Ss[S].Chal, 8);
    NtChallenge(S, B);
    BufAddB(Ss[S].ChalMsg, B.P, B.Len);
    If Ss[S].Spnego Then
    Begin
      SpnResp(R, 1, B.P, B.Len, Nil, 0, True);
      BufFree(B);
    End
    Else R := B;
    RSt := ST_MORE;
    SetupResp(R.P, R.Len, 0);
    BufFree(R);
    PreauthRespSess := S;
    Exit;
  End;
  { second tour : NTLM AUTHENTICATE }
  If TokN = 0 Then
  Begin
    SessDrop(S); CurS := -1;
    Fail(ST_LOGON_FAILURE);
    Exit;
  End;
  St := NtAuth(S, @Tok^[TokO], TokN, Why);
  If (St = ST_OK) And Ss[S].Spnego And (MicN > 0) And (Ss[S].MechList.Len > 0) Then
  Begin
    NtMic(S, False, Ss[S].MechList.P, Ss[S].MechList.Len, Mic);
    If (MicN <> 16) Or Not SameBytes(@Mic, @Tok^[MicO], 16) Then
    Begin
      St := ST_LOGON_FAILURE;
      Why := 'mechListMIC incorrect';
    End;
  End;
  If (St = ST_OK) And (CfgEncrypt = 2) And ((Cn[C].Dialect < D300) Or (Cn[C].Cipher = 0)) Then
  Begin
    St := ST_DENIED;
    Why := 'chiffrement exig'#130', le client ne chiffre pas (dialecte ' + DialectName(Cn[C].Dialect) + ')';
  End;
  If St <> ST_OK Then
  Begin
    LogMsg(IpStr(Cn[C].Ip) + ' : ouverture de session refus'#130'e pour "' + Ss[S].UserName + '" (' + Why + ').');
    AuthFail(Cn[C].Ip, Ss[S].User);
    Cn[C].HoldUntil := PTicks + 1000;
    SessDrop(S); CurS := -1;
    If St = ST_LOCKED_OUT Then Fail(ST_LOCKED_OUT) Else If St = ST_DENIED Then Fail(ST_DENIED)
    Else Fail(ST_LOGON_FAILURE);
    Exit;
  End;
  AuthOk(Cn[C].Ip, Ss[S].User);
  Ss[S].UserName := UName[Ss[S].User];
  Ss[S].Valid := True;
  Ss[S].T0 := PTicks;
  Ss[S].SignReq := CfgSignReq Or ((Cn[C].ClientSec And 2) <> 0);
  SessKeys(S);
  Fl := 0;
  If (CfgEncrypt = 2) And (Cn[C].Dialect >= D300) Then
  Begin
    Ss[S].EncData := True;
    Fl := 4;
  End;
  If Ss[S].Spnego Then
  Begin
    If (MicN > 0) And (Ss[S].MechList.Len > 0) Then
    Begin
      NtMic(S, True, Ss[S].MechList.P, Ss[S].MechList.Len, Mic);
      SpnResp(R, 0, Nil, 0, @Mic, 16, False);
    End
    Else SpnResp(R, 0, Nil, 0, Nil, 0, False);
    SetupResp(R.P, R.Len, Fl);
    BufFree(R);
  End
  Else SetupResp(Nil, 0, Fl);
  BufFree(Ss[S].NegMsg); BufFree(Ss[S].ChalMsg);
  SignFinal := True;
  Ok := Ss[S].SignReq;
  Why := 'non';
  If Ok Then Why := 'oui';
  If Ss[S].EncData Then Why := Why + ', chiffrement exig'#130
  Else If Cn[C].Cipher > 0 Then Why := Why + ', chiffrement possible';
  LogMsg(Ss[S].UserName + ' connect'#130' depuis ' + IpStr(Cn[C].Ip) + ' (SMB ' + DialectName(Cn[C].Dialect) +
         ', signature ' + Why + ').');
End;

Procedure DoLogoff;
Begin
  Body(4);
  WW(0, 4);
  DropSessAfter := CurS;
  LogMsg(Ss[CurS].UserName + ' : fin de session (' + IpStr(Cn[CurC].Ip) + ').');
End;

{ ==================================================================== }
{ TREE_CONNECT / TREE_DISCONNECT                                        }
{ ==================================================================== }

Procedure DoTreeConnect;
Var PO, PL, K, T, Sh, R : LongInt; Nm : String; Ok : Boolean;
Begin
  PO := RW(4); PL := RW(6);
  If (RW(0) <> 9) Or Not InReq(PO, PL) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  Nm := UniStr(Rq, PO, PL, Ok);
  If Not Ok Then
  Begin
    Fail(ST_BAD_NETNAME);
    Exit;
  End;
  K := Length(Nm);
  While (K > 0) And (Nm[K] <> '\') Do Dec(K);
  Nm := Copy(Nm, K + 1, 255);
  Sh := -1; R := RtNone;
  If UpStr(Nm) <> 'IPC$' Then
  Begin
    Sh := ShareFind(Nm);
    If (Sh < 0) Or (NUsers = 0) Then
    Begin
      LogMsg(Ss[CurS].UserName + ' : partage inconnu "' + Nm + '".');
      Fail(ST_BAD_NETNAME);
      Exit;
    End;
    R := ShareRight(Sh, Ss[CurS].UserName);
    If R = RtNone Then
    Begin
      LogMsg(Ss[CurS].UserName + ' : acc'#138's refus'#130' au partage ' + ShName[Sh] + '.');
      Fail(ST_DENIED);
      Exit;
    End;
    If Not IsDir(ShPath[Sh]) Then
    Begin
      LogMsg('Partage ' + ShName[Sh] + ' : dossier ' + ShPath[Sh] + ' introuvable.');
      Fail(ST_BAD_NETNAME);
      Exit;
    End;
  End;
  T := -1;
  For K := 0 To MaxTree - 1 Do If (T < 0) And Not Tr[K].Used Then T := K;
  If T < 0 Then
  Begin
    Fail(ST_NO_RESOURCES);
    Exit;
  End;
  Inc(TidSeq);
  Tr[T].Used := True; Tr[T].Sess := CurS; Tr[T].Id := TidSeq; Tr[T].Right := R;
  Tr[T].Ipc := Sh < 0;
  If Sh < 0 Then Tr[T].ShName := 'IPC$' Else Tr[T].ShName := ShName[Sh];
  CurT := T;
  Body(16);
  WW(0, 16);
  If Sh < 0 Then
  Begin
    WB(2, 2);
    WD(12, $001F01FF);
  End
  Else
  Begin
    WB(2, 1);
    If Ss[CurS].EncData Then WD(4, $8030) Else WD(4, $30);
    If R = RtWrite Then WD(12, $001F01FF) Else WD(12, $001200A9);
    LogMsg(Ss[CurS].UserName + ' -> ' + ShName[Sh] + ' (' + RightName(R) + ').');
  End;
End;

Procedure DoTreeDisconnect;
Begin
  TreeDrop(CurT);
  Body(4);
  WW(0, 4);
End;

{ ==================================================================== }
{ CREATE / CLOSE                                                        }
{ ==================================================================== }

Function NewOpen : LongInt;
Var K : LongInt;
Begin
  NewOpen := -1;
  For K := 0 To MaxOpen - 1 Do
    If Not Op[K].Used Then
    Begin
      Op[K].Used := True; Op[K].Wr := False; Op[K].DelPending := False; Op[K].ListDone := False;
      Op[K].Conn := CurC; Op[K].Sess := CurS; Op[K].Tree := CurT; Op[K].H := -1; Op[K].ListPos := 0;
      Op[K].Path := ''; Op[K].Rel := ''; Op[K].MaxFrag := 4280; Op[K].FragLeft := 0; Op[K].RpcCtx := -1;
      BufInit(Op[K].List); BufInit(Op[K].PipeIn); BufInit(Op[K].PipeOut);
      Inc(OpGen);
      Op[K].Gen := OpGen;
      NewOpen := K;
      Exit;
    End;
End;

Procedure CreateResp(O, Action : LongInt; Var St : TStat);
Begin
  Body(89);
  WW(0, 89);
  WD(4, Action);
  If Op[O].Kind = OK_PIPE Then
    WD(56, $80)
  Else
  Begin
    PutTimes(@Rp^[64 + 8], St);
    WD(40, AllocOf(St.Size)); WD(48, St.Size);
    WD(56, SmbAttr(St));
  End;
  PutFid(@Rp^[64 + 64], O);
  LastOpen := O;
End;

Procedure DoCreate;
Var NO, NL, Disp, Opts, Acc, O, R, Action, H, Sh : LongInt; Rel, Why, Full : String; Ok, Exists, WantW, IsD : Boolean;
    St : TStat;
Begin
  NO := RW(44); NL := RW(46);
  If (RW(0) <> 57) Or Not InReq(NO, NL) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  Disp := RD(36); Opts := RD(40); Acc := RD(24);
  If Tr[CurT].Ipc Then
  Begin
    Rel := UpStr(UniStr(Rq, NO, NL, Ok));
    If (Rel <> '') And (Rel[1] = '\') Then Delete(Rel, 1, 1);
    If Rel <> 'SRVSVC' Then
    Begin
      Fail(ST_NAME_NOT_FOUND);
      Exit;
    End;
    O := NewOpen;
    If O < 0 Then
    Begin
      Fail(ST_NO_RESOURCES);
      Exit;
    End;
    Op[O].Kind := OK_PIPE; Op[O].Path := 'srvsvc'; Op[O].Wr := True;
    FillChar(St, SizeOf(St), 0);
    CreateResp(O, 1, St);
    Exit;
  End;
  Sh := ShareFind(Tr[CurT].ShName);
  If Sh < 0 Then
  Begin
    Fail(ST_NAME_DELETED);
    Exit;
  End;
  Rel := RelName(Rq, NO, NL, Ok, Why);
  If Not Ok Then
  Begin
    LogMsg(Ss[CurS].UserName + ' : nom refus'#130' (' + Why + ').');
    Fail(ST_NAME_INVALID);
    Exit;
  End;
  If (Disp < 0) Or (Disp > 5) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  Full := FullPath(Sh, Rel);
  { demande d'ecriture ? }
  WantW := ((Acc And $500D0156) <> 0) Or ((Disp <> 1) And (Disp <> 3)) Or ((Opts And $1000) <> 0);
  If (Tr[CurT].Right < RtWrite) And (((Acc And $500D0156) <> 0) Or (Disp = 0) Or (Disp = 4) Or (Disp = 5) Or
     ((Opts And $1000) <> 0)) Then
  Begin
    Fail(ST_DENIED);
    Exit;
  End;
  Exists := PStat(Full, St) = 0;
  If (Not Exists) And (Rel = '') Then
  Begin
    Exists := True;
    St.Attr := FA_DIR; St.Size := 0; St.MTime := NowUnix; St.CTime := St.MTime; St.ATime := St.MTime;
  End;
  Action := 1;
  If Exists Then
  Begin
    IsD := (St.Attr And FA_DIR) <> 0;
    If Disp = 2 Then
    Begin
      Fail(ST_NAME_COLLISION);
      Exit;
    End;
    If IsD And ((Opts And $40) <> 0) Then
    Begin
      Fail(ST_IS_DIRECTORY);
      Exit;
    End;
    If (Not IsD) And ((Opts And 1) <> 0) Then
    Begin
      Fail(ST_NOT_DIRECTORY);
      Exit;
    End;
    If IsD And ((Disp = 0) Or (Disp = 4) Or (Disp = 5)) Then
    Begin
      Fail(ST_INVALID_PARAM);
      Exit;
    End;
    If (Rel = '') And ((Opts And $1000) <> 0) Then
    Begin
      Fail(ST_DENIED);
      Exit;
    End;
  End
  Else
  Begin
    If (Disp = 1) Or (Disp = 4) Then
    Begin
      If (Rel <> '') And Not IsDir(ParentOf(Full)) Then Fail(ST_PATH_NOT_FOUND) Else Fail(ST_NAME_NOT_FOUND);
      Exit;
    End;
    If Tr[CurT].Right < RtWrite Then
    Begin
      Fail(ST_DENIED);
      Exit;
    End;
    If Not IsDir(ParentOf(Full)) Then
    Begin
      Fail(ST_PATH_NOT_FOUND);
      Exit;
    End;
    IsD := (Opts And 1) <> 0;
    If IsD Then
    Begin
      R := PMkDir(Full);
      If R <> 0 Then
      Begin
        Fail(NtOfErr(R));
        Exit;
      End;
      LogMsg(Ss[CurS].UserName + ' : dossier cr'#130#130' ' + Full);
    End;
    Action := 2;
  End;
  O := NewOpen;
  If O < 0 Then
  Begin
    Fail(ST_NO_RESOURCES);
    Exit;
  End;
  Op[O].Path := Full; Op[O].Rel := Copy(Rel, 1, 120);
  If IsD Then Op[O].Kind := OK_DIR Else Op[O].Kind := OK_FILE;
  Op[O].Wr := (Tr[CurT].Right = RtWrite) And (WantW Or ((Acc And $02000000) <> 0));
  If Not IsD Then
  Begin
    H := -1;
    If Not Exists Then R := PFOpen(Full, True, 2, H)
    Else If (Disp = 0) Or (Disp = 4) Or (Disp = 5) Then
    Begin
      R := PFOpen(Full, True, 4, H);
      If Disp = 0 Then Action := 0 Else Action := 3;
    End
    Else
    Begin
      R := PFOpen(Full, Op[O].Wr, 1, H);
      If (R <> 0) And Op[O].Wr And ((Acc And $500D0156) = 0) Then
      Begin
        { acces maximal demande sur un fichier en lecture seule }
        Op[O].Wr := False;
        R := PFOpen(Full, False, 1, H);
      End;
    End;
    If R <> 0 Then
    Begin
      Op[O].Used := False;
      Fail(NtOfErr(R));
      Exit;
    End;
    Op[O].H := H;
    If Not Exists Then LogMsg(Ss[CurS].UserName + ' : fichier cr'#130#130' ' + Full);
  End;
  If (Opts And $1000) <> 0 Then Op[O].DelPending := True;
  If Not OpenStat(O, St) Then FillChar(St, SizeOf(St), 0);
  CreateResp(O, Action, St);
End;

Procedure DoClose;
Var O : LongInt; St : TStat; Ok : Boolean;
Begin
  O := FidOpen(@Rq^[64 + 8]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  Body(60);
  WW(0, 60);
  If ((RW(2) And 1) <> 0) And (Op[O].Kind <> OK_PIPE) Then
  Begin
    Ok := OpenStat(O, St);
    If Ok Then
    Begin
      WW(2, 1);
      PutTimes(@Rp^[64 + 8], St);
      WD(40, AllocOf(St.Size)); WD(48, St.Size); WD(56, SmbAttr(St));
    End;
  End;
  OpenClose(O);
End;

Procedure DoFlush;
Var O : LongInt;
Begin
  O := FidOpen(@Rq^[64 + 8]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  If (Op[O].Kind = OK_FILE) And (Op[O].H <> -1) Then PFFlush(Op[O].H);
  Body(4);
  WW(0, 4);
End;

{ ==================================================================== }
{ srvsvc (DCE/RPC sur le tube \PIPE\srvsvc)                            }
{ ==================================================================== }

Const
  SrvsvcUuid : Array[0..15] Of Byte = ($C8, $4F, $32, $4B, $70, $16, $D3, $01, $12, $78, $5A, $47, $BF, $6E, $E1, $88);
  NdrUuid : Array[0..15] Of Byte = ($04, $5D, $88, $8A, $EB, $1C, $C9, $11, $9F, $E8, $08, $00, $2B, $10, $48, $60);
  BtfnUuid : Array[0..7] Of Byte = ($2C, $1C, $B7, $6C, $12, $98, $40, $45);

Procedure B4(Var B : TBuf; V : LongInt);
Var X : Array[0..3] Of Byte;
Begin
  S32(@X, 0, V);
  BufAddB(B, @X, 4);
End;

Procedure BAlign(Var B : TBuf);
Var Z : Array[0..3] Of Byte;
Begin
  FillChar(Z, 4, 0);
  If (B.Len And 3) <> 0 Then BufAddB(B, @Z, 4 - (B.Len And 3));
End;

Procedure BRef(Var B : TBuf);
Begin
  RefId := RefId + 4;
  B4(B, RefId);
End;

{ chaine NDR conformante et variable (avec le zero final) }
Procedure BWStr(Var B : TBuf; S : String);
Var X : Array[0..511] Of Byte; N : LongInt;
Begin
  B4(B, Length(S) + 1); B4(B, 0); B4(B, Length(S) + 1);
  N := Uni16(@X, 0, S);
  X[N] := 0; X[N + 1] := 0;
  BufAddB(B, @X, N + 2);
  BAlign(B);
End;

{ partages visibles par le compte de la session }
Function ShareVisible(K, S : LongInt) : Boolean;
Begin
  ShareVisible := ShareRight(K, Ss[S].UserName) > RtNone;
End;

{ en-tete d'un PDU (16 octets) }
Procedure RpcHdr(Var B : TBuf; Typ, CallId : LongInt);
Var H : Array[0..15] Of Byte;
Begin
  FillChar(H, 16, 0);
  H[0] := 5; H[2] := Typ; H[3] := 3; H[4] := $10;
  S32(@H, 12, CallId);
  BufAddB(B, @H, 16);
End;


{ lecture NDR : chaine conformante et variable a O ; rend la position
  apres la chaine (alignee sur 4) }
Function NdrStr(P : PBytes; O, E : LongInt; Var S : String) : LongInt;
Var Ac : LongInt; Ok : Boolean;
Begin
  S := '';
  If O + 12 > E Then
  Begin
    NdrStr := E;
    Exit;
  End;
  Ac := G32(P, O + 8);
  If (Ac < 0) Or (Ac > 256) Or (O + 12 + Ac * 2 > E) Then
  Begin
    NdrStr := E;
    Exit;
  End;
  S := UniStr(P, O + 12, Ac * 2, Ok);
  If (S <> '') And (S[Length(S)] = #0) Then Delete(S, Length(S), 1);
  O := O + 12 + Ac * 2;
  NdrStr := (O + 3) And Not 3;
End;

{ pointeur unique vers une chaine : saute }
Function NdrUStr(P : PBytes; O, E : LongInt) : LongInt;
Var S : String;
Begin
  If O + 4 > E Then NdrUStr := E
  Else If G32(P, O) = 0 Then NdrUStr := O + 4
  Else NdrUStr := NdrStr(P, O + 4, E, S);
End;

{ entree d'un partage (niveau 0, 1 ou 501) : partie fixe }
Procedure ShFixed(Var B : TBuf; Lv, Typ : LongInt);
Begin
  BRef(B);
  If Lv >= 1 Then
  Begin
    B4(B, Typ);
    BRef(B);
  End;
  If Lv = 501 Then B4(B, 0);
End;

Procedure ShStrings(Var B : TBuf; Lv : LongInt; Nm, Rem : String);
Begin
  BWStr(B, Nm);
  If Lv >= 1 Then BWStr(B, Rem);
End;

{ talon de la reponse a une operation de srvsvc ; Fault : code d'erreur }
Procedure SrvsvcCall(O, Opn : LongInt; P : PBytes; SO, E : LongInt; Var St : TBuf; Var Fault : LongInt);
Var Q, Lv, K, N, Res, Sh : LongInt; Nm : String;
Begin
  Fault := 0;
  BufInit(St);
  RefId := $00020000;
  Case Opn Of
    15 :
      Begin
        { NetrShareEnum }
        Q := NdrUStr(P, SO, E);
        If Q + 8 > E Then
        Begin
          Fault := $1C010003;
          Exit;
        End;
        Lv := G32(P, Q);
        Q := Q + 8;
        If (Q + 4 <= E) And (G32(P, Q) <> 0) Then Q := Q + 12 Else Q := Q + 4;
        Q := Q + 4;
        Res := 0;
        If Q + 4 <= E Then Res := G32(P, Q);
        B4(St, Lv); B4(St, Lv);
        If (Lv <> 0) And (Lv <> 1) Then
        Begin
          B4(St, 0); B4(St, 0); B4(St, 0); B4(St, 124);
          Exit;
        End;
        N := 1;
        For K := 0 To NShares - 1 Do If ShareVisible(K, Op[O].Sess) Then Inc(N);
        BRef(St);
        B4(St, N);
        BRef(St);
        B4(St, N);
        For K := 0 To NShares - 1 Do If ShareVisible(K, Op[O].Sess) Then ShFixed(St, Lv, 0);
        ShFixed(St, Lv, LongInt($80000003));
        For K := 0 To NShares - 1 Do If ShareVisible(K, Op[O].Sess) Then ShStrings(St, Lv, ShName[K], ShRem[K]);
        ShStrings(St, Lv, 'IPC$', 'IPC distant');
        B4(St, N);
        If Res <> 0 Then
        Begin
          BRef(St); B4(St, 0);
        End
        Else B4(St, 0);
        B4(St, 0);
      End;
    16 :
      Begin
        { NetrShareGetInfo }
        Q := NdrUStr(P, SO, E);
        Q := NdrStr(P, Q, E, Nm);
        If Q + 4 > E Then
        Begin
          Fault := $1C010003;
          Exit;
        End;
        Lv := G32(P, Q);
        B4(St, Lv);
        Sh := ShareFind(Nm);
        If (Sh >= 0) And Not ShareVisible(Sh, Op[O].Sess) Then Sh := -1;
        If (Sh < 0) And (UpStr(Nm) <> 'IPC$') Then
        Begin
          B4(St, 0); B4(St, 2310);
          Exit;
        End;
        If (Lv <> 0) And (Lv <> 1) And (Lv <> 501) And (Lv <> 1005) Then
        Begin
          B4(St, 0);
          If (Lv = 2) Or (Lv = 502) Then B4(St, 5) Else B4(St, 124);
          Exit;
        End;
        BRef(St);
        If Lv = 1005 Then
        Begin
          If (Sh >= 0) And Ss[Op[O].Sess].EncData Then B4(St, $8000) Else B4(St, 0);
        End
        Else If Sh >= 0 Then
        Begin
          ShFixed(St, Lv, 0);
          ShStrings(St, Lv, ShName[Sh], ShRem[Sh]);
        End
        Else
        Begin
          ShFixed(St, Lv, LongInt($80000003));
          ShStrings(St, Lv, 'IPC$', 'IPC distant');
        End;
        B4(St, 0);
      End;
    21 :
      Begin
        { NetrServerGetInfo }
        Q := NdrUStr(P, SO, E);
        If Q + 4 > E Then
        Begin
          Fault := $1C010003;
          Exit;
        End;
        Lv := G32(P, Q);
        B4(St, Lv);
        If (Lv <> 100) And (Lv <> 101) Then
        Begin
          B4(St, 0); B4(St, 124);
          Exit;
        End;
        BRef(St);
        B4(St, 500);
        BRef(St);
        If Lv = 101 Then
        Begin
          B4(St, 6); B4(St, 1); B4(St, $9003);
          BRef(St);
        End;
        BWStr(St, CfgSrvName);
        If Lv = 101 Then BWStr(St, 'ZeroSMB - OS2-Zero');
        B4(St, 0);
      End;
  Else
    Fault := $1C010002;
  End;
End;

{ PDU de resultat d'un contexte de presentation (BIND_ACK) }
Procedure BindResult(Var B : TBuf; Res, Reason : LongInt; Syn : PBytes);
Var X : Array[0..23] Of Byte;
Begin
  FillChar(X, 24, 0);
  S16(@X, 0, Res); S16(@X, 2, Reason);
  If Syn <> Nil Then
  Begin
    Move(Syn^[0], X[4], 16);
    S32(@X, 20, 2);
  End;
  BufAddB(B, @X, 24);
End;

{ un PDU complet en P (N octets) recu sur le tube O }
Procedure RpcPdu(O : LongInt; P : PBytes; N : LongInt);
Var Typ, CallId, K, J, Nc, Q, NT, Res, Reason, Opn, SO, Fault, Chunk, Pos_, Fl : LongInt;
    B, St : TBuf; Ab, Tr_ : Boolean; X : Array[0..15] Of Byte;
Begin
  Typ := P^[2];
  CallId := G32(P, 12);
  BufInit(B);
  If (Typ = 11) Or (Typ = 14) Then
  Begin
    { BIND ou ALTER_CONTEXT }
    If N < 28 Then Exit;
    Op[O].MaxFrag := MinI(G16(P, 16), 4280);
    If Op[O].MaxFrag < 1024 Then Op[O].MaxFrag := 1024;
    If Typ = 11 Then RpcHdr(B, 12, CallId) Else RpcHdr(B, 15, CallId);
    S16(@X, 0, Op[O].MaxFrag); S16(@X, 2, Op[O].MaxFrag);
    K := G32(P, 20);
    If K = 0 Then K := $53F0;
    S32(@X, 4, K);
    BufAddB(B, @X, 8);
    If Typ = 11 Then
    Begin
      S16(@X, 0, 13);
      BufAddB(B, @X, 2);
      BufAdd(B, '\PIPE\srvsvc'#0);
    End
    Else
    Begin
      S16(@X, 0, 0);
      BufAddB(B, @X, 2);
    End;
    BAlign(B);
    Nc := P^[24];
    FillChar(X, 4, 0);
    X[0] := Nc;
    BufAddB(B, @X, 4);
    Q := 28;
    For K := 1 To Nc Do
    Begin
      If Q + 24 > N Then Break;
      NT := P^[Q + 2];
      Ab := SameBytes(@P^[Q + 4], @SrvsvcUuid, 16) And (G16(P, Q + 20) = 3);
      Res := 2; Reason := 1; Tr_ := False;
      If Ab Then Reason := 2;
      For J := 0 To NT - 1 Do
        If Q + 24 + J * 20 + 20 <= N Then
        Begin
          If SameBytes(@P^[Q + 24 + J * 20], @NdrUuid, 16) And (G32(P, Q + 24 + J * 20 + 16) = 2) Then Tr_ := True;
          If SameBytes(@P^[Q + 24 + J * 20], @BtfnUuid, 8) Then
          Begin
            Res := 3; Reason := 0;
          End;
        End;
      If Ab And Tr_ Then
      Begin
        BindResult(B, 0, 0, @NdrUuid);
        Op[O].RpcCtx := G16(P, Q);
      End
      Else BindResult(B, Res, Reason, Nil);
      Q := Q + 24 + NT * 20;
    End;
    S16(B.P, 8, B.Len);
    BufAddB(Op[O].PipeOut, B.P, B.Len);
    BufFree(B);
    Exit;
  End;
  If Typ <> 0 Then Exit;
  { REQUEST }
  Opn := G16(P, 22);
  SO := 24;
  If (P^[3] And $80) <> 0 Then SO := 40;
  If ((P^[3] And 3) <> 3) Or (G16(P, 20) <> Op[O].RpcCtx) Or (Op[O].RpcCtx < 0) Then Fault := $1C00001C
  Else SrvsvcCall(O, Opn, P, SO, N - G16(P, 10), St, Fault);
  If Fault <> 0 Then
  Begin
    RpcHdr(B, 3, CallId);
    FillChar(X, 16, 0);
    S16(@X, 4, G16(P, 20));
    S32(@X, 8, Fault);
    BufAddB(B, @X, 16);
    S16(B.P, 8, B.Len);
    BufAddB(Op[O].PipeOut, B.P, B.Len);
    BufFree(B); BufFree(St);
    Exit;
  End;
  { reponse en fragments }
  Pos_ := 0;
  Repeat
    Chunk := MinI(St.Len - Pos_, Op[O].MaxFrag - 24);
    B.Len := 0;
    RpcHdr(B, 2, CallId);
    Fl := 0;
    If Pos_ = 0 Then Fl := 1;
    If Pos_ + Chunk >= St.Len Then Fl := Fl Or 2;
    B.P^[3] := Fl;
    FillChar(X, 8, 0);
    S32(@X, 0, St.Len - Pos_);
    S16(@X, 4, G16(P, 20));
    BufAddB(B, @X, 8);
    BufAddB(B, @St.P^[Pos_], Chunk);
    S16(B.P, 8, B.Len);
    BufAddB(Op[O].PipeOut, B.P, B.Len);
    Pos_ := Pos_ + Chunk;
  Until Pos_ >= St.Len;
  BufFree(B); BufFree(St);
End;

{ donnees ecrites dans le tube : traiter les PDU complets }
Procedure PipeWrite(O : LongInt; P : PBytes; N : LongInt);
Var L : LongInt;
Begin
  BufAddB(Op[O].PipeIn, P, N);
  While Op[O].PipeIn.Len >= 16 Do
  Begin
    L := G16(Op[O].PipeIn.P, 8);
    If (L < 16) Or (Op[O].PipeIn.P^[0] <> 5) Then
    Begin
      Op[O].PipeIn.Len := 0;
      Exit;
    End;
    If L > Op[O].PipeIn.Len Then Exit;
    RpcPdu(O, Op[O].PipeIn.P, L);
    BufDrop(Op[O].PipeIn, L);
  End;
End;

{ prendre au plus Max octets du fragment en cours ; More : il en reste }
Function PipeTake(O : LongInt; Dst : PBytes; Max : LongInt; Var More : Boolean) : LongInt;
Var N : LongInt;
Begin
  More := False;
  PipeTake := 0;
  If Op[O].PipeOut.Len = 0 Then Exit;
  If Op[O].FragLeft <= 0 Then
  Begin
    Op[O].FragLeft := Op[O].PipeOut.Len;
    If Op[O].PipeOut.Len >= 10 Then Op[O].FragLeft := MinI(G16(Op[O].PipeOut.P, 8), Op[O].PipeOut.Len);
  End;
  N := MinI(Max, Op[O].FragLeft);
  Move(Op[O].PipeOut.P^[0], Dst^[0], N);
  BufDrop(Op[O].PipeOut, N);
  Op[O].FragLeft := Op[O].FragLeft - N;
  More := Op[O].FragLeft > 0;
  PipeTake := N;
End;

{ ==================================================================== }
{ READ / WRITE / LOCK                                                   }
{ ==================================================================== }

Procedure DoRead;
Var O, L, Off, N : LongInt; More : Boolean;
Begin
  O := FidOpen(@Rq^[64 + 16]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  L := RD(4); Off := RD(8);
  If (L < 0) Or (L > MaxIo) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  Body(16);
  WW(0, 17); WB(2, 80);
  If Op[O].Kind = OK_PIPE Then
  Begin
    N := PipeTake(O, @Rp^[80], L, More);
    If N = 0 Then
    Begin
      Fail(ST_PIPE_EMPTY);
      Exit;
    End;
    If More Then RSt := ST_OVERFLOW;
  End
  Else
  Begin
    If Op[O].Kind <> OK_FILE Then
    Begin
      Fail(ST_INVALID_DEVREQ);
      Exit;
    End;
    If (RD(12) <> 0) Or (Off < 0) Then
    Begin
      Fail(ST_EOF);
      Exit;
    End;
    N := 0;
    If L > 0 Then
    Begin
      N := PFRead(Op[O].H, Off, @Rp^[80], L);
      If N <= 0 Then
      Begin
        Fail(ST_EOF);
        Exit;
      End;
      If N < RD(32) Then
      Begin
        Fail(ST_EOF);
        Exit;
      End;
    End;
  End;
  WD(4, N);
  RpLen := 80 + N;
  If N = 0 Then
  Begin
    Rp^[80] := 0; RpLen := 81;
  End;
  Inc(Cn[CurC].BytesOut, N);
End;

Procedure DoWrite;
Var O, DO_, L, Off, N : LongInt;
Begin
  O := FidOpen(@Rq^[64 + 16]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  DO_ := RW(2); L := RD(4); Off := RD(8);
  If (L < 0) Or (L > MaxIo) Or Not InReq(DO_, L) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  If Op[O].Kind = OK_PIPE Then
  Begin
    PipeWrite(O, @Rq^[DO_], L);
    N := L;
  End
  Else
  Begin
    If Op[O].Kind <> OK_FILE Then
    Begin
      Fail(ST_INVALID_DEVREQ);
      Exit;
    End;
    If Not Op[O].Wr Then
    Begin
      Fail(ST_DENIED);
      Exit;
    End;
    If (Off = -1) And (RD(12) = -1) Then Off := PFSize(Op[O].H)
    Else If (RD(12) <> 0) Or (Off < 0) Then
    Begin
      Fail(ST_DISK_FULL);
      Exit;
    End;
    N := 0;
    If L > 0 Then N := PFWrite(Op[O].H, Off, @Rq^[DO_], L);
    If N <> L Then
    Begin
      Fail(ST_DISK_FULL);
      Exit;
    End;
  End;
  Body(17);
  WW(0, 17); WD(4, N);
  Inc(Cn[CurC].BytesIn, N);
End;

Function LockConflict(O, Off, Len : LongInt; Excl : Boolean) : Boolean;
Var K : LongInt;
Begin
  LockConflict := False;
  If Len = 0 Then Exit;
  For K := 0 To MaxLocks - 1 Do
    If Lk[K].Used And (Lk[K].Len > 0) And (UpStr(Op[Lk[K].Op].Path) = UpStr(Op[O].Path)) Then
      If ULess(Off, Lk[K].Off + Lk[K].Len) And ULess(Lk[K].Off, Off + Len) Then
        If (Lk[K].Op <> O) And (Excl Or Lk[K].Excl) Then LockConflict := True
        Else If (Lk[K].Op = O) And Excl And Lk[K].Excl Then LockConflict := True;
End;

Procedure DoLock;
Var O, N, K, J, Off, Len, Fl, Fr : LongInt;
Begin
  O := FidOpen(@Rq^[64 + 8]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  N := RW(2);
  If (N < 1) Or Not InReq(64 + 24, N * 24) Or (Op[O].Kind <> OK_FILE) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  For K := 0 To N - 1 Do
  Begin
    Off := RD(24 + K * 24);
    Len := RD(32 + K * 24);
    If (RD(28 + K * 24) <> 0) Or (Off < 0) Then Off := $7FFFFFF0;
    If (RD(36 + K * 24) <> 0) Or (Len < 0) Then Len := $7FFFFFFF - Off;
    Fl := RD(40 + K * 24);
    If (Fl And 4) <> 0 Then
    Begin
      Fr := -1;
      For J := 0 To MaxLocks - 1 Do
        If (Fr < 0) And Lk[J].Used And (Lk[J].Op = O) And (Lk[J].Off = Off) And (Lk[J].Len = Len) Then Fr := J;
      If Fr < 0 Then
      Begin
        Fail(ST_RANGE_NOT_LOCKED);
        Exit;
      End;
      Lk[Fr].Used := False;
    End
    Else
    Begin
      If LockConflict(O, Off, Len, (Fl And 2) <> 0) Then
      Begin
        Fail(ST_LOCK_NOT_GRANTED);
        Exit;
      End;
      Fr := -1;
      For J := 0 To MaxLocks - 1 Do If (Fr < 0) And Not Lk[J].Used Then Fr := J;
      If Fr < 0 Then
      Begin
        Fail(ST_NO_RESOURCES);
        Exit;
      End;
      Lk[Fr].Used := True; Lk[Fr].Op := O; Lk[Fr].Off := Off; Lk[Fr].Len := Len; Lk[Fr].Excl := (Fl And 2) <> 0;
    End;
  End;
  Body(4);
  WW(0, 4);
End;

{ ==================================================================== }
{ IOCTL                                                                 }
{ ==================================================================== }

Procedure DoIoctl;
Var Code, IO, IL, MaxO, O, N, K, D : LongInt; More, Ok : Boolean;
Begin
  Code := RD(4);
  IO := RD(24); IL := RD(28); MaxO := RD(44);
  If (RW(0) <> 57) Or Not InReq(IO, IL) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  Body(48);
  WW(0, 49); WD(4, Code);
  Move(Rq^[64 + 8], Rp^[64 + 8], 16);
  WD(24, 112); WD(32, 112);
  RpLen := 112;
  If Code = $00140204 Then
  Begin
    { FSCTL_VALIDATE_NEGOTIATE_INFO : la negociation n'a pas ete alteree }
    Ok := (IL >= 24) And (G32(Rq, IO) = Cn[CurC].ClientCaps) And SameBytes(@Rq^[IO + 4], @Cn[CurC].ClientGuid, 16) And
          (G16(Rq, IO + 20) = Cn[CurC].ClientSec) And (G16(Rq, IO + 22) = Cn[CurC].NDial) And
          (IL >= 24 + Cn[CurC].NDial * 2);
    If Ok Then
      For K := 0 To Cn[CurC].NDial - 1 Do
        If G16(Rq, IO + 24 + K * 2) <> Cn[CurC].Dial[K] Then Ok := False;
    If Not Ok Then
    Begin
      LogMsg(IpStr(Cn[CurC].Ip) + ' : VALIDATE_NEGOTIATE_INFO diff'#130'rent, connexion ferm'#130'e (attaque ?).');
      Cn[CurC].Closing := True;
      NoResp := True;
      Exit;
    End;
    If MaxO < 24 Then
    Begin
      Fail(ST_INVALID_PARAM);
      Exit;
    End;
    D := 0;
    If (Cn[CurC].Dialect >= D300) And (Cn[CurC].Dialect <> D311) And (CfgEncrypt > 0) And
       ((Cn[CurC].ClientCaps And $40) <> 0) Then D := $40;
    S32(Rp, 112, D);
    Move(SrvGuid, Rp^[116], 16);
    If CfgSignReq Then S16(Rp, 132, 3) Else S16(Rp, 132, 1);
    S16(Rp, 134, Cn[CurC].Dialect);
    WD(36, 24); WD(40, 1);
    RpLen := 136;
    Exit;
  End;
  If (Code = $00060194) Or (Code = $000601B0) Then
  Begin
    { referrals DFS : ZeroSMB n'est pas un serveur DFS }
    Fail(ST_FS_DRIVER);
    Exit;
  End;
  If Code = $0011C017 Then
  Begin
    { FSCTL_PIPE_TRANSCEIVE }
    O := FidOpen(@Rq^[64 + 8]);
    If (O < 0) Or (Op[O].Kind <> OK_PIPE) Then
    Begin
      If O < 0 Then Fail(ST_FILE_CLOSED) Else Fail(ST_INVALID_DEVREQ);
      Exit;
    End;
    PipeWrite(O, @Rq^[IO], IL);
    N := PipeTake(O, @Rp^[112], MinI(MaxO, MaxIo), More);
    WD(36, N); WD(40, 1);
    RpLen := 112 + N;
    If More Then RSt := ST_OVERFLOW;
    Exit;
  End;
  If Code = $000900A8 Then
  Begin
    Fail(ST_NOT_REPARSE);
    Exit;
  End;
  If (Code = $001401FC) Or (Code = $00144064) Then
  Begin
    Fail(ST_NOT_SUPPORTED);
    Exit;
  End;
  Fail(ST_INVALID_DEVREQ);
End;

{ ==================================================================== }
{ QUERY_DIRECTORY                                                       }
{ ==================================================================== }

Procedure ListAdd(Var B : TBuf; Nm : String; Var St : TStat);
Var X : Array[0..279] Of Byte;
Begin
  X[0] := Length(Nm);
  Move(Nm[1], X[1], Length(Nm));
  S32(@X, 1 + Length(Nm), St.Attr);
  S32(@X, 5 + Length(Nm), St.Size);
  S32(@X, 9 + Length(Nm), St.CTime);
  S32(@X, 13 + Length(Nm), St.ATime);
  S32(@X, 17 + Length(Nm), St.MTime);
  BufAddB(B, @X, 21 + Length(Nm));
End;

Procedure ListBuild(O : LongInt; Pat : String);
Var F : TFindRec; St : TStat; Ok : Boolean; N : LongInt;
Begin
  Op[O].List.Len := 0;
  Op[O].ListPos := 0;
  If WildMatch('.', Pat) Then
  Begin
    If Not OpenStat(O, St) Then FillChar(St, SizeOf(St), 0);
    St.Attr := St.Attr Or FA_DIR;
    ListAdd(Op[O].List, '.', St);
    If Op[O].Rel <> '' Then Ok := PStat(ParentOf(Op[O].Path), St) = 0;
    St.Attr := St.Attr Or FA_DIR; St.Size := 0;
    ListAdd(Op[O].List, '..', St);
  End;
  N := 0;
  If PFindFirst(Op[O].Path, F) Then
    Repeat
      If WildMatch(F.Name, Pat) Then ListAdd(Op[O].List, F.Name, F.St);
      Inc(N);
      If (N And 63) = 0 Then PSleep(0);
    Until (Op[O].List.Len > 4000000) Or Not PFindNext(F);
  PFindClose;
End;

{ une entree de classe Cls en P ; rend sa longueur }
Function DirEntry(Cls : LongInt; P : PBytes; O : LongInt; Var Nm : String; Var St : TStat) : LongInt;
Var NO, NL : LongInt; Ix : Array[0..7] Of Byte;
Begin
  NL := Length(Nm) * 2;
  Case Cls Of
    1 : NO := 64;
    2 : NO := 68;
    3 : NO := 94;
    12 : NO := 12;
    37 : NO := 104;
    38 : NO := 80;
  Else
    NO := 64;
  End;
  FillChar(P^[0], NO, 0);
  Dummy := Uni16(P, NO, Nm);
  If Cls = 12 Then
  Begin
    S32(P, 8, NL);
  End
  Else
  Begin
    PutTimes(@P^[8], St);
    If (St.Attr And FA_DIR) = 0 Then
    Begin
      S32(P, 40, St.Size); S32(P, 48, AllocOf(St.Size));
    End;
    S32(P, 56, SmbAttr(St));
    S32(P, 60, NL);
    If (Cls = 37) Or (Cls = 38) Then
    Begin
      If (Nm = '.') Or (Nm = '..') Then IndexOf(Op[O].Path, @Ix) Else IndexOf(Op[O].Path + '\' + Nm, @Ix);
      If Cls = 37 Then Move(Ix, P^[96], 8) Else Move(Ix, P^[72], 8);
    End;
  End;
  DirEntry := NO + NL;
End;

Procedure DoQueryDirectory;
Var O, Cls, Fl, NO, NL, MaxO, Pos_, Last, L, K, N, J : LongInt; Pat : String; Ok : Boolean; St : TStat;
    Nm : String;
Begin
  O := FidOpen(@Rq^[64 + 8]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  Cls := RB(2); Fl := RB(3);
  NO := RW(24); NL := RW(26); MaxO := RD(28);
  If (Op[O].Kind <> OK_DIR) Or Not InReq(NO, NL) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  If (Cls <> 1) And (Cls <> 2) And (Cls <> 3) And (Cls <> 12) And (Cls <> 37) And (Cls <> 38) Then
  Begin
    Fail(ST_INVALID_INFO_CLASS);
    Exit;
  End;
  If MaxO > MaxIo Then MaxO := MaxIo;
  If ((Fl And $11) <> 0) Or Not Op[O].ListDone Then
  Begin
    Pat := UniStr(Rq, NO, NL, Ok);
    If Not Ok Then
    Begin
      Fail(ST_NO_SUCH_FILE);
      Exit;
    End;
    ListBuild(O, Pat);
    Op[O].ListDone := True;
    If Op[O].List.Len = 0 Then
    Begin
      Fail(ST_NO_SUCH_FILE);
      Exit;
    End;
  End;
  If Op[O].ListPos >= Op[O].List.Len Then
  Begin
    Fail(ST_NO_MORE_FILES);
    Exit;
  End;
  Pos_ := 0; Last := -1; N := 0;
  While Op[O].ListPos < Op[O].List.Len Do
  Begin
    K := Op[O].ListPos;
    Nm := '';
    For J := 1 To Op[O].List.P^[K] Do Nm := Nm + Chr(Op[O].List.P^[K + J]);
    L := Length(Nm);
    St.Attr := G32(Op[O].List.P, K + 1 + L);
    St.Size := G32(Op[O].List.P, K + 5 + L);
    St.CTime := G32(Op[O].List.P, K + 9 + L);
    St.ATime := G32(Op[O].List.P, K + 13 + L);
    St.MTime := G32(Op[O].List.P, K + 17 + L);
    { place : 104 + nom ; ne pas depasser MaxO }
    If Pos_ + 104 + L * 2 > MaxO Then Break;
    If Last >= 0 Then S32(Rp, 72 + Last, Pos_ - Last);
    Last := Pos_;
    Pos_ := Pos_ + DirEntry(Cls, @Rp^[72 + Pos_], O, Nm, St);
    Op[O].ListPos := K + 21 + L;
    Inc(N);
    If (Fl And 2) <> 0 Then Break;
    While (Pos_ And 7) <> 0 Do
    Begin
      Rp^[72 + Pos_] := 0; Inc(Pos_);
    End;
  End;
  If N = 0 Then
  Begin
    Fail(ST_INFO_LENGTH);
    Exit;
  End;
  { la derniere entree n'a pas de bourrage }
  FillChar(Rp^[64], 8, 0);
  WW(0, 9); WW(2, 72); WD(4, Pos_);
  RpLen := 72 + Pos_;
  Nm := '';
End;

{ ==================================================================== }
{ QUERY_INFO / SET_INFO                                                 }
{ ==================================================================== }

{ descripteur de securite minimal : Tout le monde, controle total ou
  lecture selon le droit du partage }
Function SecDesc(P : PBytes; Info : LongInt; Wr, IsD : Boolean) : LongInt;
Var N, C : LongInt;
Const Everyone : Array[0..11] Of Byte = (1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0);
Begin
  FillChar(P^[0], 20, 0);
  P^[0] := 1;
  C := $8000;
  N := 20;
  If (Info And 1) <> 0 Then
  Begin
    S32(P, 4, N);
    Move(Everyone, P^[N], 12);
    N := N + 12;
  End;
  If (Info And 2) <> 0 Then
  Begin
    S32(P, 8, N);
    Move(Everyone, P^[N], 12);
    N := N + 12;
  End;
  If (Info And 4) <> 0 Then
  Begin
    C := C Or 4;
    S32(P, 16, N);
    P^[N] := 2; P^[N + 1] := 0; S16(P, N + 2, 28); S16(P, N + 4, 1); S16(P, N + 6, 0);
    P^[N + 8] := 0;
    If IsD Then P^[N + 9] := 3 Else P^[N + 9] := 0;
    S16(P, N + 10, 20);
    If Wr Then S32(P, N + 12, $001F01FF) Else S32(P, N + 12, $001200A9);
    Move(Everyone, P^[N + 16], 12);
    N := N + 28;
  End;
  S16(P, 2, C);
  SecDesc := N;
End;

Procedure DoQueryInfo;
Var O, Typ, Cls, MaxO, N, Sh, T, Fr, Un, Want : LongInt; St : TStat; P : PBytes; Ok, IsD : Boolean; Nm : String;
Begin
  O := FidOpen(@Rq^[64 + 24]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  Typ := RB(2); Cls := RB(3); MaxO := RD(4);
  If MaxO > MaxIo Then MaxO := MaxIo;
  P := @Rp^[72];
  FillChar(P^[0], 512, 0);
  N := -1; Want := 0;
  If Op[O].Kind = OK_PIPE Then
  Begin
    If (Typ = 1) And (Cls = 5) Then
    Begin
      S32(P, 0, 4096); S32(P, 8, 0); S32(P, 16, 1); P^[20] := 1; N := 24;
    End
    Else
    Begin
      Fail(ST_NOT_SUPPORTED);
      Exit;
    End;
  End
  Else If Typ = 1 Then
  Begin
    Ok := OpenStat(O, St);
    If Not Ok Then
    Begin
      Fail(ST_NAME_NOT_FOUND);
      Exit;
    End;
    IsD := (St.Attr And FA_DIR) <> 0;
    If IsD Then St.Size := 0;
    Case Cls Of
      4 :
        Begin
          PutTimes(P, St); S32(P, 32, SmbAttr(St)); N := 40;
        End;
      5 :
        Begin
          S32(P, 0, AllocOf(St.Size)); S32(P, 8, St.Size); S32(P, 16, 1);
          P^[20] := Ord(Op[O].DelPending); P^[21] := Ord(IsD); N := 24;
        End;
      6 :
        Begin
          IndexOf(Op[O].Path, P); N := 8;
        End;
      7, 16, 17 : N := 4;
      8 :
        Begin
          If Op[O].Wr Then S32(P, 0, $001F01FF) Else S32(P, 0, $001200A9);
          N := 4;
        End;
      14 : N := 8;
      18 :
        Begin
          PutTimes(P, St); S32(P, 32, SmbAttr(St));
          S32(P, 40, AllocOf(St.Size)); S32(P, 48, St.Size); S32(P, 56, 1);
          P^[60] := Ord(Op[O].DelPending); P^[61] := Ord(IsD);
          IndexOf(Op[O].Path, @P^[64]);
          If Op[O].Wr Then S32(P, 76, $001F01FF) Else S32(P, 76, $001200A9);
          Nm := '\' + Op[O].Rel;
          S32(P, 96, Length(Nm) * 2);
          Dummy := Uni16(P, 100, Nm);
          N := 100 + Length(Nm) * 2;
          Want := 100;
        End;
      22 :
        Begin
          If IsD Then N := 0
          Else
          Begin
            S32(P, 4, 14); S32(P, 8, St.Size); S32(P, 16, AllocOf(St.Size));
            Dummy := Uni16(P, 24, '::$DATA');
            N := 38;
            Want := 24;
          End;
        End;
      28 :
        Begin
          S32(P, 0, St.Size); N := 16;
        End;
      34 :
        Begin
          PutTimes(P, St); S32(P, 32, AllocOf(St.Size)); S32(P, 40, St.Size); S32(P, 48, SmbAttr(St)); N := 56;
        End;
      35 :
        Begin
          S32(P, 0, SmbAttr(St)); N := 8;
        End;
    Else
      Begin
        Fail(ST_INVALID_INFO_CLASS);
        Exit;
      End;
    End;
  End
  Else If Typ = 2 Then
  Begin
    Sh := ShareFind(Tr[CurT].ShName);
    If Sh < 0 Then
    Begin
      Fail(ST_NAME_DELETED);
      Exit;
    End;
    Case Cls Of
      1 :
        Begin
          IndexOf(ShName[Sh], @P^[8]);
          FillChar(P^[12], 4, 0);
          S32(P, 12, Length(ShName[Sh]) * 2);
          Dummy := Uni16(P, 18, ShName[Sh]);
          N := 18 + Length(ShName[Sh]) * 2;
          Want := 18;
        End;
      3, 7 :
        Begin
          PDiskFree(ShPath[Sh], T, Fr, Un);
          If Un < 512 Then Un := 512;
          S32(P, 0, T); S32(P, 8, Fr);
          If Cls = 3 Then
          Begin
            S32(P, 16, Un Div 512); S32(P, 20, 512); N := 24;
          End
          Else
          Begin
            S32(P, 16, Fr); S32(P, 24, Un Div 512); S32(P, 28, 512); N := 32;
          End;
        End;
      4 :
        Begin
          S32(P, 0, 7); S32(P, 4, $20); N := 8;
        End;
      5 :
        Begin
          S32(P, 0, 6); S32(P, 4, 255); S32(P, 8, 8);
          Dummy := Uni16(P, 12, 'NTFS');
          N := 20;
          Want := 12;
        End;
      11 :
        Begin
          S32(P, 0, 512); S32(P, 4, 512); S32(P, 8, 512); S32(P, 12, 512); S32(P, 16, 3); N := 28;
        End;
    Else
      Begin
        Fail(ST_INVALID_INFO_CLASS);
        Exit;
      End;
    End;
  End
  Else If Typ = 3 Then
  Begin
    N := SecDesc(P, RD(16), Tr[CurT].Right = RtWrite, Op[O].Kind = OK_DIR);
    If MaxO < N Then
    Begin
      { taille necessaire }
      FillChar(Rp^[64], 9, 0);
      WW(0, 9); WD(4, 4);
      S32(Rp, 72, N);
      RSt := ST_TOO_SMALL;
      RpLen := 76;
      Exit;
    End;
  End
  Else
  Begin
    Fail(ST_NOT_SUPPORTED);
    Exit;
  End;
  If (Want = 0) And (MaxO < N) Then
  Begin
    Fail(ST_INFO_LENGTH);
    Exit;
  End;
  If MaxO < Want Then
  Begin
    Fail(ST_INFO_LENGTH);
    Exit;
  End;
  If MaxO < N Then
  Begin
    N := MaxO;
    RSt := ST_OVERFLOW;
  End;
  FillChar(Rp^[64], 8, 0);
  WW(0, 9); WW(2, 72); WD(4, N);
  RpLen := 72 + N;
  If N = 0 Then
  Begin
    Rp^[72] := 0; RpLen := 73;
  End;
End;

Procedure DoSetInfo;
Var O, Typ, Cls, BL, BO, R, Sh, K, H, MT, At : LongInt; Ok, Repl : Boolean; Rel, Why, Full : String; St : TStat;
    F : TFindRec;
Begin
  O := FidOpen(@Rq^[64 + 16]);
  If O < 0 Then
  Begin
    Fail(ST_FILE_CLOSED);
    Exit;
  End;
  Typ := RB(2); Cls := RB(3); BL := RD(4); BO := RW(8);
  If Not InReq(BO, BL) Then
  Begin
    Fail(ST_INVALID_PARAM);
    Exit;
  End;
  If (Op[O].Kind = OK_PIPE) Or (Tr[CurT].Right < RtWrite) Then
  Begin
    Fail(ST_DENIED);
    Exit;
  End;
  Body(2);
  WW(0, 2);
  If Typ = 3 Then Exit;
  If Typ <> 1 Then
  Begin
    Fail(ST_NOT_SUPPORTED);
    Exit;
  End;
  Case Cls Of
    4 :
      Begin
        If BL < 36 Then
        Begin
          Fail(ST_INFO_LENGTH);
          Exit;
        End;
        MT := UnixOfFileTime(@Rq^[BO + 16]);
        At := G32(Rq, BO + 32);
        If At = 0 Then At := -1
        Else If At = $80 Then At := 0
        Else At := At And $27;
        If (MT >= 0) Or (At >= 0) Then
        Begin
          R := PSetInfo(Op[O].Path, MT, At);
          If R <> 0 Then Fail(NtOfErr(R));
        End;
      End;
    10 :
      Begin
        { renommer : nom relatif a la racine du partage }
        If BL < 20 Then
        Begin
          Fail(ST_INFO_LENGTH);
          Exit;
        End;
        Repl := Rq^[BO] <> 0;
        K := G32(Rq, BO + 16);
        If (K < 0) Or (20 + K > BL) Or (Op[O].Rel = '') Then
        Begin
          Fail(ST_INVALID_PARAM);
          Exit;
        End;
        If (K >= 2) And (G16(Rq, BO + 20) = Ord('\')) Then Rel := RelName(Rq, BO + 22, K - 2, Ok, Why)
        Else Rel := RelName(Rq, BO + 20, K, Ok, Why);
        If (Not Ok) Or (Rel = '') Then
        Begin
          LogMsg(Ss[CurS].UserName + ' : nouveau nom refus'#130' (' + Why + ').');
          Fail(ST_NAME_INVALID);
          Exit;
        End;
        Sh := ShareFind(Tr[CurT].ShName);
        If Sh < 0 Then
        Begin
          Fail(ST_NAME_DELETED);
          Exit;
        End;
        Full := FullPath(Sh, Rel);
        If Full = Op[O].Path Then Exit;
        If (PStat(Full, St) = 0) And (Up850(Full) <> Up850(Op[O].Path)) Then
        Begin
          If (Not Repl) Or ((St.Attr And FA_DIR) <> 0) Then
          Begin
            Fail(ST_NAME_COLLISION);
            Exit;
          End;
          For K := 0 To MaxOpen - 1 Do
            If Op[K].Used And (Op[K].Kind = OK_FILE) And (Up850(Op[K].Path) = Up850(Full)) Then
            Begin
              Fail(ST_DENIED);
              Exit;
            End;
          R := PDelete(Full);
          If R <> 0 Then
          Begin
            Fail(NtOfErr(R));
            Exit;
          End;
        End;
        If (Op[O].Kind = OK_FILE) And (Op[O].H <> -1) Then
        Begin
          PFClose(Op[O].H);
          Op[O].H := -1;
        End;
        R := PMove(Op[O].Path, Full);
        If R = 0 Then
        Begin
          LogMsg(Ss[CurS].UserName + ' : renomm'#130' ' + Op[O].Path + ' -> ' + Full);
          Op[O].Path := Full; Op[O].Rel := Copy(Rel, 1, 120);
        End;
        If Op[O].Kind = OK_FILE Then
        Begin
          If PFOpen(Op[O].Path, Op[O].Wr, 1, H) = 0 Then Op[O].H := H;
        End;
        If R <> 0 Then Fail(NtOfErr(R));
      End;
    13, 64 :
      Begin
        If BL < 1 Then
        Begin
          Fail(ST_INFO_LENGTH);
          Exit;
        End;
        If Op[O].Rel = '' Then
        Begin
          Fail(ST_DENIED);
          Exit;
        End;
        Op[O].DelPending := (Rq^[BO] And 1) <> 0;
        If Op[O].DelPending And (Op[O].Kind = OK_DIR) Then
        Begin
          { un dossier non vide ne peut pas etre supprime }
          If PFindFirst(Op[O].Path, F) Then
          Begin
            PFindClose;
            Op[O].DelPending := False;
            Fail(ST_DIR_NOT_EMPTY);
          End;
        End;
      End;
    19, 14, 16 : ;
    20 :
      Begin
        If BL < 8 Then
        Begin
          Fail(ST_INFO_LENGTH);
          Exit;
        End;
        If (Op[O].Kind <> OK_FILE) Or Not Op[O].Wr Then
        Begin
          Fail(ST_DENIED);
          Exit;
        End;
        If (G32(Rq, BO + 4) <> 0) Or (G32(Rq, BO) < 0) Then
        Begin
          Fail(ST_DISK_FULL);
          Exit;
        End;
        R := PFSetSize(Op[O].H, G32(Rq, BO));
        If R <> 0 Then Fail(NtOfErr(R));
      End;
  Else
    Fail(ST_INVALID_INFO_CLASS);
  End;
End;

{ ==================================================================== }
{ Traitement d'un message                                               }
{ ==================================================================== }

Procedure Dispatch(C, Cmd : LongInt);
Begin
  Case Cmd Of
    C_NEGOTIATE : DoNegotiate(C);
    C_SESSION_SETUP : DoSessionSetup(C);
    C_LOGOFF : DoLogoff;
    C_TREE_CONNECT : DoTreeConnect;
    C_TREE_DISCONNECT : DoTreeDisconnect;
    C_CREATE : DoCreate;
    C_CLOSE : DoClose;
    C_FLUSH : DoFlush;
    C_READ : DoRead;
    C_WRITE : DoWrite;
    C_LOCK : DoLock;
    C_IOCTL : DoIoctl;
    C_CANCEL : NoResp := True;
    C_ECHO :
      Begin
        Body(4);
        WW(0, 4);
      End;
    C_QUERY_DIRECTORY : DoQueryDirectory;
    C_CHANGE_NOTIFY : Fail(ST_NOT_SUPPORTED);
    C_QUERY_INFO : DoQueryInfo;
    C_SET_INFO : DoSetInfo;
  Else
    Fail(ST_NOT_SUPPORTED);
  End;
End;

{ en-tete de la reponse }
Procedure FillHdr(Cmd : LongInt);
Var Cr : LongInt;
Begin
  FillChar(Rp^[0], 64, 0);
  Rp^[0] := $FE; Rp^[1] := Ord('S'); Rp^[2] := Ord('M'); Rp^[3] := Ord('B');
  S16(Rp, 4, 64);
  S16(Rp, 6, G16(Rq, 6));
  S32(Rp, 8, RSt);
  S16(Rp, 12, Cmd);
  Cr := G16(Rq, 14);
  If Cr < 1 Then Cr := 1;
  If Cr > 64 Then Cr := 64;
  S16(Rp, 14, Cr);
  S32(Rp, 16, 1 Or (G32(Rq, 16) And 4));
  Move(Rq^[24], Rp^[24], 8);
  S32(Rp, 32, G32(Rq, 32));
  If CurT >= 0 Then S32(Rp, 36, Tr[CurT].Id) Else S32(Rp, 36, G32(Rq, 36));
  If Cmd = C_NEGOTIATE Then S32(Rp, 36, 0);
  If CurS >= 0 Then
  Begin
    S32(Rp, 40, Ss[CurS].IdLo); S32(Rp, 44, Ss[CurS].IdHi);
  End
  Else If Cmd <> C_NEGOTIATE Then
  Begin
    S32(Rp, 40, G32(Rq, 40)); S32(Rp, 44, G32(Rq, 44));
  End;
End;

{ envoyer un message (en-tete de 4 octets du transport direct) }
Procedure QueueOut(C : LongInt; P : PBytes; N : LongInt);
Var H : Array[0..3] Of Byte;
Begin
  H[0] := 0; H[1] := (N Shr 16) And 255; H[2] := (N Shr 8) And 255; H[3] := N And 255;
  BufAddB(Cn[C].Out, @H, 4);
  BufAddB(Cn[C].Out, P, N);
End;

Function NeedTree(Cmd : LongInt) : Boolean;
Begin
  NeedTree := (Cmd >= C_TREE_DISCONNECT) And (Cmd <> C_CANCEL) And (Cmd <> C_ECHO) And (Cmd <> C_OPLOCK_BREAK);
End;

{ message SMB2 (eventuellement compose) P[0..N-1] ; EncS : session du
  message chiffre ou -1 }
Procedure ProcessSmb2(C : LongInt; P : PBytes; N, EncS : LongInt);
Var O, Nx, L, Cmd, Fl, S, Last : LongInt; Signed, DoSign : Boolean; E : TBuf;
Begin
  Chain.Len := 0;
  O := 0;
  CurS := -1; CurT := -1; LastOpen := -1; DropSessAfter := -1;
  CurC := C;
  CurEnc := EncS >= 0;
  Last := -1;
  Repeat
    If (O + 64 > N) Or (P^[O] <> $FE) Or (P^[O + 1] <> Ord('S')) Or (G16(P, O + 4) <> 64) Then
    Begin
      Cn[C].Closing := True;
      Break;
    End;
    Nx := G32(P, O + 20);
    If Nx <> 0 Then
    Begin
      If (Nx < 64) Or ((Nx And 7) <> 0) Or (O + Nx > N) Then
      Begin
        Cn[C].Closing := True;
        Break;
      End;
      L := Nx;
    End
    Else L := N - O;
    Rq := @P^[O]; RqN := L; Rp := RpMem;
    Cmd := G16(Rq, 12); Fl := G32(Rq, 16);
    RSt := ST_OK; NoResp := False; SignFinal := False; PreauthRespSess := -1;
    RpLen := 64;
    Inc(Cn[C].Reqs);
    Signed := (Fl And 8) <> 0;
    If (Fl And 4) <> 0 Then
    Begin
      If O = 0 Then
      Begin
        Fail(ST_INVALID_PARAM);
        CurS := -1;
      End;
    End
    Else
    Begin
      ReqSess0 := G32(Rq, 40); ReqSess1 := G32(Rq, 44);
      CurS := SessFind(C, ReqSess0, ReqSess1);
      CurT := -1;
      If CurS >= 0 Then CurT := TreeFind(CurS, G32(Rq, 36));
    End;
    If (Fl And 2) <> 0 Then NoResp := True
    Else If RSt <> ST_OK Then NoResp := False
    Else If (Not Cn[C].Negotiated) And (Cmd <> C_NEGOTIATE) Then
    Begin
      Fail(ST_DENIED);
      Cn[C].Closing := True;
    End
    Else If (Cmd = C_NEGOTIATE) Or ((Cmd = C_ECHO) And (ReqSess0 Or ReqSess1 = 0)) Then Dispatch(C, Cmd)
    Else If Cmd = C_SESSION_SETUP Then
    Begin
      If (CurS >= 0) And Ss[CurS].Valid And Signed And Not SignOk(CurS, Rq, RqN) Then Fail(ST_DENIED)
      Else Dispatch(C, Cmd);
    End
    Else If (CurS < 0) Or Not Ss[CurS].Valid Then
    Begin
      CurS := -1;
      Fail(ST_SESSION_DELETED);
    End
    Else If (Not CurEnc) And Ss[CurS].EncData Then
    Begin
      LogMsg(Ss[CurS].UserName + ' : requ'#136'te non chiffr'#130'e refus'#130'e (chiffrement exig'#130').');
      Fail(ST_DENIED);
    End
    Else If (Not CurEnc) And Signed And Not SignOk(CurS, Rq, RqN) Then
    Begin
      LogMsg(Ss[CurS].UserName + ' : signature incorrecte, requ'#136'te refus'#130'e.');
      Fail(ST_DENIED);
    End
    Else If (Not CurEnc) And (Not Signed) And Ss[CurS].SignReq And (Cmd <> C_CANCEL) Then
    Begin
      LogMsg(Ss[CurS].UserName + ' : requ'#136'te non sign'#130'e refus'#130'e (signature exig'#130'e).');
      Fail(ST_DENIED);
    End
    Else If NeedTree(Cmd) And (CurT < 0) Then Fail(ST_NAME_DELETED)
    Else Dispatch(C, Cmd);
    If Not NoResp Then
    Begin
      FillHdr(Cmd);
      If Nx <> 0 Then
        While (RpLen And 7) <> 0 Do
        Begin
          Rp^[RpLen] := 0; Inc(RpLen);
        End;
      If Nx <> 0 Then S32(Rp, 20, RpLen);
      If (PreauthRespSess >= 0) And (Cn[C].Dialect = D311) And Ss[PreauthRespSess].Used Then
        PreauthAdd(Ss[PreauthRespSess].Preauth, Rp, RpLen);
      If (Cmd = C_NEGOTIATE) And (Cn[C].Dialect = D311) And (RSt = ST_OK) Then PreauthAdd(Cn[C].Preauth, Rp, RpLen);
      S := CurS;
      DoSign := False;
      If (S >= 0) And Ss[S].Valid And Not CurEnc Then
        DoSign := SignFinal Or Ss[S].SignReq Or Signed;
      If (RSt = ST_SESSION_DELETED) Or (Cmd = C_NEGOTIATE) Then DoSign := False;
      If DoSign Then SignMsg(S, Rp, RpLen);
      Last := Chain.Len;
      BufAddB(Chain, Rp, RpLen);
    End;
    O := O + Nx;
  Until (Nx = 0) Or Cn[C].Closing;
  If Chain.Len > 0 Then
  Begin
    If CurEnc And Ss[EncS].Used And Ss[EncS].Valid Then
    Begin
      EncryptMsg(EncS, Chain.P, Chain.Len, E);
      QueueOut(C, E.P, E.Len);
      BufFree(E);
    End
    Else QueueOut(C, Chain.P, Chain.Len);
  End;
  If Last < 0 Then Last := 0;
  If (DropSessAfter >= 0) And Ss[DropSessAfter].Used Then SessDrop(DropSessAfter);
End;

{ une trame du transport (type T, P[0..N-1]) }
Procedure ProcessFrame(C, T : LongInt; P : PBytes; N : LongInt);
Var S : LongInt; X : Array[0..3] Of Byte;
Begin
  If T = $85 Then Exit;
  If T = $81 Then
  Begin
    { demande de session NetBIOS (port 139) : acceptee }
    If Cn[C].Nb And Not Cn[C].NbDone Then
    Begin
      Cn[C].NbDone := True;
      X[0] := $82; X[1] := 0; X[2] := 0; X[3] := 0;
      BufAddB(Cn[C].Out, @X, 4);
    End
    Else Cn[C].Closing := True;
    Exit;
  End;
  If (T <> 0) Or (N < 4) Then
  Begin
    Cn[C].Closing := True;
    Exit;
  End;
  If (P^[0] = $FF) And (P^[1] = Ord('S')) And (P^[2] = Ord('M')) And (P^[3] = Ord('B')) Then
  Begin
    Rp := RpMem;
    Rq := P; RqN := N;
    DoSmb1(C, P, N);
    If Not NoResp Then QueueOut(C, Rp, RpLen);
    Exit;
  End;
  If (P^[0] = $FD) And (P^[1] = Ord('S')) And (P^[2] = Ord('M')) And (P^[3] = Ord('B')) Then
  Begin
    S := DecryptMsg(C, P, N);
    If S < 0 Then
    Begin
      LogMsg(IpStr(Cn[C].Ip) + ' : message chiffr'#130' illisible, connexion ferm'#130'e.');
      Cn[C].Closing := True;
      Exit;
    End;
    ProcessSmb2(C, @P^[52], N - 52, S);
    Exit;
  End;
  If (P^[0] = $FE) And (P^[1] = Ord('S')) And (P^[2] = Ord('M')) And (P^[3] = Ord('B')) Then
  Begin
    ProcessSmb2(C, P, N, -1);
    Exit;
  End;
  Cn[C].Closing := True;
End;

{ trames completes du tampon de reception }
Procedure ConnFeed(C : LongInt);
Var L, T : LongInt;
Begin
  While (Cn[C].RxLen >= 4) And Not Cn[C].Closing Do
  Begin
    T := Cn[C].Rx^[0];
    L := (Cn[C].Rx^[1] Shl 16) Or (Cn[C].Rx^[2] Shl 8) Or Cn[C].Rx^[3];
    If L > RxCap - 4 Then
    Begin
      Cn[C].Closing := True;
      Exit;
    End;
    If Cn[C].RxLen < 4 + L Then Exit;
    Cn[C].LastT := PTicks;
    ProcessFrame(C, T, @Cn[C].Rx^[4], L);
    If Cn[C].Used Then
    Begin
      Move(Cn[C].Rx^[4 + L], Cn[C].Rx^[0], Cn[C].RxLen - 4 - L);
      Cn[C].RxLen := Cn[C].RxLen - 4 - L;
    End;
  End;
End;

Procedure ConnFlush(C : LongInt);
Var N : LongInt;
Begin
  If (Cn[C].Out.Len = 0) Or (PTicks < Cn[C].HoldUntil) Then Exit;
  N := PSend(Cn[C].Sock, Cn[C].Out.P, MinI(Cn[C].Out.Len, 65536));
  If N < 0 Then Cn[C].Closing := True
  Else If N > 0 Then BufDrop(Cn[C].Out, N);
End;

Procedure AcceptOn(L : LongInt; Nb : Boolean);
Var S, Ip, K, C : LongInt;
Begin
  S := PAccept(L, Ip);
  If S < 0 Then Exit;
  C := -1;
  For K := 0 To MaxConn - 1 Do If (C < 0) And Not Cn[K].Used Then C := K;
  If C < 0 Then
  Begin
    LogMsg(IpStr(Ip) + ' : trop de connexions, refus'#130'e.');
    PSockClose(S);
    Exit;
  End;
  FillChar(Cn[C], SizeOf(TConn), 0);
  GetMem(Cn[C].Rx, RxCap);
  BufInit(Cn[C].Out);
  Cn[C].Used := True; Cn[C].Sock := S; Cn[C].Ip := Ip; Cn[C].Nb := Nb;
  Cn[C].T0 := PTicks; Cn[C].LastT := PTicks; Cn[C].HoldUntil := 0;
  KickConn[C] := False;
  Inc(StatConn);
  RandStir(Ip);
  If IpLocked(Ip) Then
  Begin
    LogMsg(IpStr(Ip) + ' : connexion refus'#130'e (adresse verrouill'#130'e).');
    Inc(StatRefused);
    Cn[C].Closing := True;
  End;
End;

{ un tour de la boucle du serveur (attente au plus Ms) }
Var
  LastStampChk : LongInt;
  KeepNm : Array[0..MaxUsers - 1] Of String[20];
  KeepN, KeepT : Array[0..MaxUsers - 1] Of LongInt;

{ compte supprime : ses sessions sont fermees }
Procedure SessPurge;
Var S : LongInt;
Begin
  For S := 0 To MaxSess - 1 Do
    If Ss[S].Used And Ss[S].Valid And (UserFind(Ss[S].UserName) < 0) And Not KickConn[Ss[S].Conn] Then
    Begin
      LogMsg('Compte ' + Ss[S].UserName + ' supprim'#130' : connexion de ' + IpStr(Cn[Ss[S].Conn].Ip) + ' ferm'#130'e.');
      KickConn[Ss[S].Conn] := True;
    End;
End;

Procedure ServerStep(Ms : LongInt);
Var R, W : TFdSet; K, Mx, N : LongInt; Ok : Boolean;
Begin
  FdClear(R); FdClear(W);
  Mx := SrvListen;
  FdAdd(R, SrvListen);
  If SrvListen2 >= 0 Then
  Begin
    FdAdd(R, SrvListen2);
    Mx := MaxI(Mx, SrvListen2);
  End;
  For K := 0 To MaxConn - 1 Do
    If Cn[K].Used Then
    Begin
      If Cn[K].Out.Len < 262144 Then FdAdd(R, Cn[K].Sock);
      If (Cn[K].Out.Len > 0) And (PTicks >= Cn[K].HoldUntil) Then FdAdd(W, Cn[K].Sock);
      Mx := MaxI(Mx, Cn[K].Sock);
    End;
  N := PSelect(R, W, Mx, Ms);
  If N > 0 Then
  Begin
    If FdHas(R, SrvListen) Then AcceptOn(SrvListen, False);
    If (SrvListen2 >= 0) And FdHas(R, SrvListen2) Then AcceptOn(SrvListen2, True);
  End;
  For K := 0 To MaxConn - 1 Do
    If Cn[K].Used Then
    Begin
      If (N > 0) And FdHas(R, Cn[K].Sock) And Not Cn[K].Closing Then
      Begin
        N := PRecv(Cn[K].Sock, @Cn[K].Rx^[Cn[K].RxLen], RxCap - Cn[K].RxLen);
        If (N = 0) Or (N = -2) Then Cn[K].Closing := True
        Else If N > 0 Then
        Begin
          Cn[K].RxLen := Cn[K].RxLen + N;
          RandStir(N + K);
          ConnFeed(K);
        End;
        N := 1;
      End;
      If Cn[K].Used Then
      Begin
        Ok := True;
        If Cn[K].Out.Len > 0 Then ConnFlush(K);
        { delais : sans session 60 s, inactive 15 min }
        If (Not Cn[K].Closing) And (PTicks - Cn[K].LastT > 900000) Then Cn[K].Closing := True;
        If (Not Cn[K].Closing) And (PTicks - Cn[K].T0 > 60000) Then
        Begin
          Ok := False;
          For Mx := 0 To MaxSess - 1 Do If Ss[Mx].Used And Ss[Mx].Valid And (Ss[Mx].Conn = K) Then Ok := True;
          If Not Ok Then Cn[K].Closing := True;
        End;
        If KickConn[K] Then
        Begin
          KickConn[K] := False;
          LogMsg('Connexion de ' + IpStr(Cn[K].Ip) + ' ferm'#130'e par l''administrateur.');
          Cn[K].Closing := True;
        End;
        If Cn[K].Closing And ((Cn[K].Out.Len = 0) Or (PTicks - Cn[K].LastT > 2000)) Then ConnDrop(K);
      End;
    End;
  { comptes ou reglages changes par un autre programme (ZEROSMB /ADDUSER...) :
    relus toutes les 2 s ; le port ne change qu'au prochain demarrage }
  If PTicks - LastStampChk > 2000 Then
  Begin
    LastStampChk := PTicks;
    If FileStamp(DataDir + '\ZEROSMB.USR') <> StampUsr Then
    Begin
      { garder les echecs comptes par compte (verrouillage) }
      For K := 0 To NUsers - 1 Do
      Begin
        KeepNm[K] := UName[K]; KeepN[K] := UFailN[K]; KeepT[K] := UFailT[K];
      End;
      Mx := NUsers;
      UsersLoad;
      For K := 0 To Mx - 1 Do
      Begin
        N := UserFind(KeepNm[K]);
        If N >= 0 Then
        Begin
          UFailN[N] := KeepN[K]; UFailT[N] := KeepT[K];
        End;
      End;
      SessPurge;
      LogMsg('Comptes relus (ZEROSMB.USR modifi'#130') : ' + IStr(NUsers) + ' compte(s).');
      If NUsers = 0 Then LogMsg('Plus aucun compte : aucun partage n''est offert.');
    End;
    If FileStamp(DataDir + '\ZEROSMB.INI') <> StampIni Then
    Begin
      CfgLoad;
      LogMsg('R'#130'glages relus (ZEROSMB.INI modifi'#130') : ' + IStr(NShares) + ' partage(s).');
    End;
  End;
End;

{ demarrer l'ecoute ; '' ou la raison de l'echec }
Function SrvOpen : String;
Begin
  SrvOpen := '';
  If NUsers = 0 Then
  Begin
    SrvOpen := 'Aucun compte : cr'#130'ez un compte (menu Comptes) avant de d'#130'marrer le serveur.';
    Exit;
  End;
  If Not NetOk Then NetOk := PNetInit;
  If Not NetOk Then
  Begin
    SrvOpen := 'La pile TCP/IP (TCPIP32) ne r'#130'pond pas.';
    Exit;
  End;
  SrvListen := PListen(CfgPort);
  If SrvListen < 0 Then
  Begin
    SrvOpen := 'Le port ' + IStr(CfgPort) + ' est d'#130'j'#133' utilis'#130' ou refus'#130'.';
    Exit;
  End;
  SrvListen2 := -1;
  If CfgNetBios Then
  Begin
    SrvListen2 := PListen(139);
    If SrvListen2 < 0 Then LogMsg('Port 139 (NetBIOS) indisponible, ignor'#130'.');
  End;
  SrvPort := CfgPort;
  FileTimeOf(NowUnix, @SrvStartFt);
  RandFill(@SrvGuid, 16);
  SrvRun := True;
  SrvStop := False;
  LogMsg('Serveur d'#130'marr'#130' : ' + IpStr(MyIpAddr) + ', port ' + IStr(CfgPort) + ', ' + IStr(NShares) +
         ' partage(s), ' + IStr(NUsers) + ' compte(s).');
End;

Procedure SrvClose;
Var K : LongInt;
Begin
  For K := 0 To MaxConn - 1 Do If Cn[K].Used Then ConnDrop(K);
  PSockClose(SrvListen);
  If SrvListen2 >= 0 Then PSockClose(SrvListen2);
  SrvListen := -1; SrvListen2 := -1;
  SrvRun := False;
  LogMsg('Serveur arr'#136't'#130' (port ' + IStr(SrvPort) + ' ferm'#130').');
End;


{ ==================================================================== }
{ CONFIG.SYS : RUN=...ZEROSMB.EXE /START                                }
{ ==================================================================== }

Function CfgSysPath : String;
Var S : String;
Begin
  {$IFDEF OS2PC}
  S := PEnv('OS2_BOOTDRIVE');
  If S = '' Then S := 'C:';
  CfgSysPath := Copy(S, 1, 2) + '\CONFIG.SYS';
  {$ELSE}
  S := '';
  CfgSysPath := DataDir + '\CONFIG.SYS';
  {$ENDIF}
End;

Function MyExe : String;
Var S : String;
Begin
  S := ParamStr(0);
  If S = '' Then S := 'C:\ZEROSMB.EXE';
  {$IFDEF OS2PC}
  { lance depuis CMD.EXE par "ZEROSMB" : ParamStr(0) n'a ni unite ni
    extension ; RUN= veut le chemin complet }
  S := UpStr(S);
  If Pos('.', S) = 0 Then S := S + '.EXE';
  If Pos(':', S) = 0 Then
  Begin
    If (S <> '') And (S[1] = '\') Then S := Copy(CfgSysPath, 1, 2) + S
    Else S := Copy(CfgSysPath, 1, 2) + '\' + S;
  End;
  MyExe := S;
  {$ELSE}
  MyExe := S;
  {$ENDIF}
End;

Function IsAutoLine(L : String) : Boolean;
Begin
  L := UpStr(Trim(L));
  IsAutoLine := (Copy(L, 1, 4) = 'RUN=') And (Pos('ZEROSMB', L) > 0);
End;

Function AutoStartOn : Boolean;
Var B : TBuf; K : LongInt; L : String; On_ : Boolean;
Begin
  On_ := False;
  If ReadFileBuf(CfgSysPath, B, 262144) Then
  Begin
    K := 0;
    While NextLine(B, K, L) Do If IsAutoLine(L) Then On_ := True;
    BufFree(B);
  End;
  AutoStartOn := On_;
End;

{ ajoute ou retire la ligne RUN= (une seule) ; les autres lignes restent }
Function SetAutoStart(On_ : Boolean) : Boolean;
Var B, O : TBuf; K : LongInt; L : String; Done, Ok : Boolean;
Begin
  SetAutoStart := False;
  Ok := ReadFileBuf(CfgSysPath, B, 262144);
  {$IFDEF OS2PC}
  If Not Ok Then Exit;
  {$ENDIF}
  BufInit(O);
  Done := False;
  K := 0;
  While NextLine(B, K, L) Do
    If IsAutoLine(L) Then
    Begin
      If On_ And Not Done Then
      Begin
        BufAdd(O, 'RUN=' + MyExe + ' /START' + Crlf);
        Done := True;
      End;
    End
    Else BufAdd(O, L + Crlf);
  If On_ And Not Done Then BufAdd(O, 'RUN=' + MyExe + ' /START' + Crlf);
  SetAutoStart := WriteFileBuf(CfgSysPath, O.P, O.Len);
  If On_ Then LogMsg('CONFIG.SYS : ligne RUN=' + MyExe + ' /START ajout'#130'e.')
  Else LogMsg('CONFIG.SYS : ligne RUN= de ZeroSMB retir'#130'e.');
  BufFree(B); BufFree(O);
End;

{ ==================================================================== }
{ Verification de la securite                                           }
{ ==================================================================== }

Const
  MaxSec = 32;
  SevOk = 0; SevWarn = 1; SevCrit = 2;
  { corrections }
  FxNone = 0; FxSign = 1; FxEnc = 2; FxDialect = 3; FxLock = 4; FxLog = 5; FxPort = 6; FxAuto = 7; FxNb = 8;
  FxShareRO = 100; FxShareDef = 200;

Var
  SecN : LongInt;
  SecSev, SecFix : Array[0..MaxSec - 1] Of LongInt;
  SecTitle : Array[0..MaxSec - 1] Of String[80];
  SecInfo : Array[0..MaxSec - 1] Of String[160];
  SecAdv : Array[0..MaxSec - 1] Of String[200];

Procedure SecAdd(Sev, Fix : LongInt; T, I, A : String);
Begin
  If SecN >= MaxSec Then Exit;
  SecSev[SecN] := Sev; SecFix[SecN] := Fix;
  SecTitle[SecN] := Copy(T, 1, 80); SecInfo[SecN] := Copy(I, 1, 160); SecAdv[SecN] := Copy(A, 1, 200);
  Inc(SecN);
End;

Function EmptyNtHash(Var H : TB16) : Boolean;
Const E : Array[0..15] Of Byte = ($31, $D6, $CF, $E0, $D1, $6A, $E9, $31, $B7, $3C, $59, $D7, $E0, $C0, $89, $C0);
Begin
  EmptyNtHash := SameBytes(@H, @E, 16);
End;

{ tous les comptes ont-ils l'ecriture sur le partage K ? }
Function AllWrite(K : LongInt) : Boolean;
Var U : LongInt; A : Boolean;
Begin
  A := (NUsers > 0) And Not ShRO[K];
  For U := 0 To NUsers - 1 Do If ShareRight(K, UName[U]) <> RtWrite Then A := False;
  AllWrite := A;
End;

Function AnyWrite(K : LongInt) : Boolean;
Var U : LongInt; A : Boolean;
Begin
  A := False;
  For U := 0 To NUsers - 1 Do If ShareRight(K, UName[U]) = RtWrite Then A := True;
  AnyWrite := A;
End;

Procedure SecAnalyze(AutoOn : Boolean);
Var K, N, W : LongInt; S : String; IsRoot, IsSys : Boolean;
Begin
  SecN := 0;
  { comptes }
  If NUsers = 0 Then
    SecAdd(SevCrit, FxNone, 'Aucun compte', 'Sans compte, ZeroSMB n''offre aucun partage et refuse de d'#130'marrer.',
           'Cr'#130'ez un compte (menu Comptes -> Nouveau compte) avec un mot de passe long.')
  Else
    SecAdd(SevOk, FxNone, IStr(NUsers) + ' compte(s)', 'Seuls les comptes cr'#130#130's ici ouvrent une session ; ' +
           'pas d''invit'#130' ni d''acc'#138's anonyme.', '');
  N := 0; S := '';
  For K := 0 To NUsers - 1 Do
    If UWeak[K] Then
    Begin
      Inc(N);
      If Length(S) < 100 Then
      Begin
        If S <> '' Then S := S + ', ';
        S := S + UName[K];
      End;
    End;
  If N > 0 Then
    SecAdd(SevWarn, FxNone, 'Mots de passe faibles (' + IStr(N) + ')', 'Comptes : ' + S + '.',
           'Choisissez au moins 12 caract'#138'res m'#130'lant majuscules, minuscules, chiffres et symboles ' +
           '(Comptes -> Modifier).')
  Else If NUsers > 0 Then
    SecAdd(SevOk, FxNone, 'Mots de passe', 'Aucun mot de passe faible connu (12 caract'#138'res et 3 sortes au moins).', '');
  N := 0; S := '';
  For K := 0 To NUsers - 1 Do
    If EmptyNtHash(UHash[K]) Then
    Begin
      Inc(N);
      S := S + UName[K] + ' ';
    End;
  If N > 0 Then
    SecAdd(SevCrit, FxNone, 'Compte sans mot de passe', 'Comptes : ' + S, 'Donnez-leur un mot de passe ou supprimez-les.');
  If UsrBad > 0 Then
    SecAdd(SevCrit, FxNone, 'ZEROSMB.USR modifi'#130, IStr(UsrBad) + ' ligne(s) au sceau incorrect ont '#130't'#130' ignor'#130'es.',
           'Le fichier des comptes a '#130't'#130' modifi'#130' hors de ZeroSMB : recr'#130'ez les comptes concern'#130's.');
  { partages }
  If NShares = 0 Then
    SecAdd(SevOk, FxNone, 'Aucun partage', 'Rien n''est partag'#130'.', '');
  For K := 0 To NShares - 1 Do
  Begin
    IsRoot := (Length(ShPath[K]) <= 3) And (Length(ShPath[K]) >= 2) And (ShPath[K][2] = ':');
    IsSys := IsRoot And (UpCase(ShPath[K][1]) = UpCase(CfgSysPath[1]));
    If IsRoot And AnyWrite(K) Then
    Begin
      If IsSys Then
        SecAdd(SevCrit, FxShareRO + K, 'Partage ' + ShName[K] + ' : disque syst'#138'me en '#130'criture',
               ShPath[K] + ' (avec CONFIG.SYS et le noyau) est modifiable par le r'#130'seau.',
               'Partagez un sous-dossier, ou mettez ce partage en lecture seule (Corriger).')
      Else
        SecAdd(SevWarn, FxShareRO + K, 'Partage ' + ShName[K] + ' : racine de ' + ShPath[K] + ' en '#130'criture',
               'Tout le disque est modifiable par le r'#130'seau.', 'Partagez plut'#147't un sous-dossier, ou lecture seule.');
    End
    Else If AllWrite(K) And (NUsers > 1) Then
      SecAdd(SevWarn, FxShareDef + K, 'Partage ' + ShName[K] + ' : '#130'criture pour tous',
             'Tous les comptes peuvent modifier ou effacer ' + ShPath[K] + '.',
             'Donnez la lecture par d'#130'faut et l'''#130'criture aux seuls comptes qui en ont besoin (Corriger).')
    Else
    Begin
      If ShRO[K] Then S := 'lecture seule' Else S := 'droits par compte';
      SecAdd(SevOk, FxNone, 'Partage ' + ShName[K], ShPath[K] + ' (' + S + ').', '');
    End;
    If Not IsDir(ShPath[K]) Then
      SecAdd(SevWarn, FxNone, 'Partage ' + ShName[K] + ' : dossier absent', ShPath[K] + ' n''existe pas.',
             'Recr'#130'ez le dossier ou supprimez le partage.');
  End;
  { protocole }
  SecAdd(SevOk, FxNone, 'SMB1 refus'#130, 'SMB1 (CIFS, faille EternalBlue) n''est jamais servi ; NTLMv1 et LM non plus.', '');
  If CfgSignReq Then
    SecAdd(SevOk, FxNone, 'Signature exig'#130'e', 'Chaque message d''une session est sign'#130' (HMAC-SHA256 ou AES-CMAC).', '')
  Else
    SecAdd(SevWarn, FxSign, 'Signature non exig'#130'e', 'Un client peut ouvrir une session sans signer : les messages ' +
           'peuvent '#136'tre modifi'#130's en route.', 'Exigez la signature (Corriger).');
  If CfgEncrypt = 0 Then
    SecAdd(SevWarn, FxEnc, 'Chiffrement d'#130'sactiv'#130, 'Les fichiers circulent en clair sur le r'#130'seau.',
           'Permettez le chiffrement AES (SMB 3) : Corriger.')
  Else If CfgEncrypt = 1 Then
    SecAdd(SevOk, FxNone, 'Chiffrement permis', 'AES-128-CCM/GCM si le client le demande (SMB 3).',
           'Pour l''exiger de tous : Options -> Chiffrement exig'#130' (les clients SMB 2 seront refus'#130's).')
  Else
    SecAdd(SevOk, FxNone, 'Chiffrement exig'#130, 'Toute session SMB 3 est chiffr'#130'e ; SMB 2 est refus'#130'.', '');
  If CfgMinDialect < D300 Then
    SecAdd(SevWarn, FxDialect, 'Dialecte minimum ' + DialectName(CfgMinDialect),
           'SMB 2.x ne chiffre pas et signe en HMAC-SHA256.', 'Exigez SMB 3.0 au moins (Corriger).')
  Else
    SecAdd(SevOk, FxNone, 'Dialecte minimum ' + DialectName(CfgMinDialect), 'SMB 3 : chiffrement possible, AES-CMAC.', '');
  If CfgLockMin = 0 Then
    SecAdd(SevWarn, FxLock, 'Verrouillage d'#130'sactiv'#130, 'Un attaquant peut essayer des mots de passe sans limite.',
           'Verrouillez 15 min apr'#138's 5 '#130'checs (Corriger).')
  Else
    SecAdd(SevOk, FxNone, 'Verrouillage', IStr(CfgLockMin) + ' min apr'#138's ' + IStr(CfgMaxFail) +
           ' '#130'checs (par adresse et par compte).', '');
  If Not CfgLog Then
    SecAdd(SevWarn, FxLog, 'Journal d'#130'sactiv'#130, 'Les connexions et les refus ne sont pas gard'#130's dans ZEROSMB.LOG.',
           'Activez le journal (Corriger).')
  Else SecAdd(SevOk, FxNone, 'Journal', DataDir + '\ZEROSMB.LOG (jamais de mot de passe).', '');
  If CfgPort <> 445 Then
    SecAdd(SevWarn, FxPort, 'Port ' + IStr(CfgPort), 'Les clients Windows n''utilisent que le port 445.',
           'Revenez au port 445 (Corriger), ou filtrez ce port.');
  If CfgNetBios Then
    SecAdd(SevWarn, FxNb, 'Port 139 (NetBIOS) ouvert', 'Une porte de plus ; inutile aux clients r'#130'cents.',
           'Fermez le port 139 (Corriger).');
  If AutoOn Then
    SecAdd(SevWarn, FxAuto, 'D'#130'marrage avec OS/2', 'Le serveur '#130'coute d'#138's le d'#130'marrage (CONFIG.SYS : RUN=).',
           'Gardez-le si c''est voulu ; sinon retirez la ligne (Corriger).')
  Else
    SecAdd(SevOk, FxNone, 'Pas de d'#130'marrage automatique', 'ZeroSMB ne d'#130'marre que si on le lance.', '');
  N := SessCount; W := LockedCount;
  If N > 0 Then
  Begin
    S := '';
    For K := 0 To MaxSess - 1 Do
      If Ss[K].Used And Ss[K].Valid And (Length(S) < 120) Then
        S := S + Ss[K].UserName + '@' + IpStr(Cn[Ss[K].Conn].Ip) + ' ';
    SecAdd(SevOk, FxNone, IStr(N) + ' session(s) ouverte(s)', S, 'Menu Sessions pour d'#130'connecter un client inconnu.');
  End;
  If W > 0 Then
    SecAdd(SevWarn, FxNone, IStr(W) + ' verrouillage(s) en cours', 'Des mots de passe ont '#130't'#130' essay'#130's sans succ'#138's.',
           'Consultez le journal.');
End;

Function SecScore : LongInt;
Var K, P : LongInt;
Begin
  P := 100;
  For K := 0 To SecN - 1 Do
    If SecSev[K] = SevCrit Then P := P - 30 Else If SecSev[K] = SevWarn Then P := P - 8;
  If P < 0 Then P := 0;
  SecScore := P;
End;

{ applique la correction F ; rend le texte de ce qui a ete fait }
Function SecApply(F : LongInt) : String;
Var R : String;
Begin
  R := '';
  SecApply := '';
  If F = FxSign Then
  Begin
    CfgSignReq := True; R := 'Signature exig'#130'e.';
  End
  Else If F = FxEnc Then
  Begin
    CfgEncrypt := 1; R := 'Chiffrement permis.';
  End
  Else If F = FxDialect Then
  Begin
    CfgMinDialect := D300; R := 'Dialecte minimum : SMB 3.0.';
  End
  Else If F = FxLock Then
  Begin
    CfgLockMin := 15; CfgMaxFail := 5; R := 'Verrouillage : 15 min apr'#138's 5 '#130'checs.';
  End
  Else If F = FxLog Then
  Begin
    CfgLog := True; R := 'Journal activ'#130'.';
  End
  Else If F = FxPort Then
  Begin
    CfgPort := 445; R := 'Port 445 (au prochain d'#130'marrage du serveur).';
  End
  Else If F = FxNb Then
  Begin
    CfgNetBios := False; R := 'Port 139 ferm'#130' (au prochain d'#130'marrage).';
  End
  Else If F = FxAuto Then
  Begin
    If SetAutoStart(False) Then SecApply := 'Ligne RUN= retir'#130'e de CONFIG.SYS.'
    Else SecApply := 'CONFIG.SYS n''a pas pu '#136'tre modifi'#130'.';
    Exit;
  End
  Else If (F >= FxShareRO) And (F < FxShareRO + MaxShares) And (F - FxShareRO < NShares) Then
  Begin
    ShRO[F - FxShareRO] := True; R := 'Partage ' + ShName[F - FxShareRO] + ' en lecture seule.';
  End
  Else If (F >= FxShareDef) And (F < FxShareDef + MaxShares) And (F - FxShareDef < NShares) Then
  Begin
    ShDef[F - FxShareDef] := RtRead; ShAcl[F - FxShareDef] := '';
    R := 'Partage ' + ShName[F - FxShareDef] + ' : lecture par d'#130'faut.';
  End
  Else Exit;
  Dummy := Ord(CfgSave);
  LogMsg('S'#130'curit'#130' : ' + R);
  SecApply := R;
End;

Function SevName(S : LongInt) : String;
Begin
  If S = SevCrit Then SevName := 'Critique' Else If S = SevWarn Then SevName := 'Avertissement' Else SevName := 'OK';
End;

{ ==================================================================== }
{ Sortie texte (console, et COM1 pour /TEST)                            }
{ ==================================================================== }

Var
  ToCom : Boolean;

Procedure ComOut(S : String);
{$IFDEF OS2PC}
Var I, C : LongInt;
Begin
  S := S + #13#10;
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
Begin
  If S = '' Then Exit;
End;
{$ENDIF}

Procedure Say(S : String);
Begin
  WriteLn(Plain(S));
  If ToCom Then ComOut(S);
End;

{ ==================================================================== }
{ Essais (/TEST)                                                        }
{ ==================================================================== }

Var
  TestOk, TestN : LongInt;

Procedure Check(Nm, Got, Want : String);
Begin
  Inc(TestN);
  If UpStr(Got) = UpStr(Want) Then
  Begin
    Say('  ' + Nm + ' : bon');
    Inc(TestOk);
  End
  Else Say('  ' + Nm + ' : ECHEC (' + Copy(Got, 1, 80) + ' au lieu de ' + Copy(Want, 1, 80) + ')');
End;

Procedure CheckB(Nm : String; Got, Want : Boolean);
Begin
  If Got = Want Then Check(Nm, 'oui', 'oui') Else Check(Nm, 'non', 'oui');
End;

Function Hx(P : PBytes; N : LongInt) : String;
Begin
  Hx := HexBytes(P, N);
End;

Procedure FromHex(S : String; P : PBytes);
Begin
  Dummy := Ord(HexTo(S, P, Length(S) Div 2));
End;

Function SelfTest : Boolean;
Var H, H3 : TB16; H2 : TB32; H5 : TB64; C : TMd; S, T : String; K, N, L : LongInt; R : TRc4; Ak : TAesKey;
    B : Array[0..511] Of Byte; X : Array[0..255] Of Byte; Kb : Array[0..63] Of Byte; Ok : Boolean;
    C5 : TSha5;
Begin
  TestOk := 0; TestN := 0;
  Say('ZeroSMB ' + AppVer + ' : essais des algorithmes et des contr'#147'les');
  { MD4, MD5, SHA }
  S := 'abc';
  MdInit(C, True); MdAdd(C, @S[1], 3); MdDone(C, H);
  Check('MD4 (RFC 1320)', Hx(@H, 16), 'A448017AAF21D8525FC10AE87AA6729D');
  Md5Of(@S[1], 3, H);
  Check('MD5 (RFC 1321)', Hx(@H, 16), '900150983CD24FB0D6963F7D28E17F72');
  Sha256(@S[1], 3, H2);
  Check('SHA-256 (FIPS 180-4)', Hx(@H2, 32), 'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD');
  Sha5Init(C5); Sha5Upd(C5, @S[1], 3); Sha5Final(C5, H5);
  Check('SHA-512 abc', Hx(@H5, 32), 'DDAF35A193617ABACC417349AE20413112E6FA4E89A97EA20A9EEEE64B55D39A');
  Check('SHA-512 abc (fin)', Hx(@H5[32], 32), '2192992A274FC1A836BA3C23A3FEEBBD454D4423643CE80E2A9AC94FA54CA49F');
  S := 'abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu';
  Sha5Init(C5); Sha5Upd(C5, @S[1], Length(S)); Sha5Final(C5, H5);
  Check('SHA-512 112 octets', Hx(@H5, 32), '8E959B75DAE313DA8CF4F72814FC143F8F7779C6EB9F7FA17299AEADB6889018');
  { HMAC }
  For K := 0 To 19 Do Kb[K] := $0B;
  S := 'Hi There';
  HmacMd5(@Kb, 16, @S[1], 8, Nil, 0, H);
  Check('HMAC-MD5 (RFC 2104)', Hx(@H, 16), '9294727A3638BB1C13F48EF8158BFC9D');
  Hmac(@Kb, 20, @S[1], 8, H2);
  Check('HMAC-SHA256 (RFC 4231)', Hx(@H2, 32), 'B0344C61D8DB38535CA8AFCEAF0BF12B881DC200C9833DA726E9376C2E32CFF7');
  S := 'Key';
  Rc4Init(R, @S[1], 3);
  S := 'Plaintext';
  Rc4(R, @S[1], @B, 9);
  Check('RC4', Hx(@B, 9), 'BBF316E8D940AF0AD3');
  { AES, CMAC }
  For K := 0 To 15 Do Kb[K] := K;
  AesSetKey(Ak, @Kb);
  FromHex('00112233445566778899AABBCCDDEEFF', @B);
  AesBlock(Ak, @B, @B);
  Check('AES-128 (FIPS 197)', Hx(@B, 16), '69C4E0D86A7B0430D8CDB78070B4C55A');
  FromHex('2B7E151628AED2A6ABF7158809CF4F3C', @Kb);
  AesSetKey(Ak, @Kb);
  AesCmac(Ak, @B, 0, H);
  Check('AES-CMAC vide (RFC 4493)', Hx(@H, 16), 'BB1D6929E95937287FA37D129B756746');
  FromHex('6BC1BEE22E409F96E93D7E117393172AAE2D8A571E03AC9C9EB76FAC45AF8E5130C81C46A35CE411', @B);
  FromHex('E5FBC1191A0A52EFF69F2445DF4F9B17AD2B417BE66C3710', @B[40]);
  AesCmac(Ak, @B, 16, H);
  Check('AES-CMAC 16 (RFC 4493)', Hx(@H, 16), '070A16B46B4D4144F79BDD9DD04A287C');
  AesCmac(Ak, @B, 40, H);
  Check('AES-CMAC 40 (RFC 4493)', Hx(@H, 16), 'DFA66747DE9AE63030CA32611497C827');
  AesCmac(Ak, @B, 64, H);
  Check('AES-CMAC 64 (RFC 4493)', Hx(@H, 16), '51F0BEBF7E3B9D92FC49741779363CFE');
  { GCM : NIST, cas 4 }
  FromHex('FEFFE9928665731C6D6A8F9467308308', @Kb);
  AesSetKey(Ak, @Kb);
  FromHex('CAFEBABEFACEDBADDECAF888', @X);
  FromHex('FEEDFACEDEADBEEFFEEDFACEDEADBEEFABADDAD2', @X[16]);
  FromHex('D9313225F88406E5A55909C5AFF5269A86A7A9531534F7DA2E4C303D8A318A72', @B);
  FromHex('1C3C0C95956809532FCF0E2449A6B525B16AEDF5AA0DE657BA637B39', @B[32]);
  Ok := AesGcm(Ak, @X, @X[16], 20, @B, 60, @B[100], @X[64], False);
  Check('AES-128-GCM chiffre (NIST cas 4)', Hx(@B[100], 16), '42831EC2217774244B7221B784D0D49C');
  Check('AES-128-GCM '#130'tiquette', Hx(@X[64], 16), '5BC94FBC3221A5DB94FAE95AE7121A47');
  Ok := AesGcm(Ak, @X, @X[16], 20, @B[100], 60, @B[200], @X[64], True);
  CheckB('AES-128-GCM d'#130'chiffre et v'#130'rifie', Ok And SameBytes(@B, @B[200], 60), True);
  X[64] := X[64] Xor 1;
  Ok := AesGcm(Ak, @X, @X[16], 20, @B[100], 60, @B[200], @X[64], True);
  CheckB('AES-128-GCM refuse une '#130'tiquette fausse', Ok, False);
  { CCM : 11 octets de nonce, 16 d'etiquette (comme SMB 3) }
  For K := 0 To 15 Do Kb[K] := K;
  AesSetKey(Ak, @Kb);
  For K := 0 To 10 Do X[K] := 16 + K;
  For K := 0 To 31 Do X[16 + K] := K;
  For K := 0 To 39 Do B[K] := K;
  Ok := AesCcm(Ak, @X, @X[16], 32, @B, 40, @B[100], @X[64], False);
  Check('AES-128-CCM chiffre', Hx(@B[100], 20), '4C6E7FD8C4B857AC8605E3682E6E90A13179CA4A');
  Check('AES-128-CCM '#130'tiquette', Hx(@X[64], 16), '0A3067BC5E2C8ABDCFD56559077EBB4C');
  Ok := AesCcm(Ak, @X, @X[16], 32, @B[100], 40, @B[200], @X[64], True);
  CheckB('AES-128-CCM d'#130'chiffre et v'#130'rifie', Ok And SameBytes(@B, @B[200], 40), True);
  { SP800-108 (derivation des cles de SMB 3) }
  For K := 0 To 15 Do Kb[K] := K;
  For K := 0 To 63 Do X[K] := K;
  Kdf108(@Kb, 'SMBSigningKey', @X, 64, H);
  Check('SP800-108 SMBSigningKey (3.1.1)', Hx(@H, 16), 'F7E5401ECC6E79EF9EAB401B05004E4F');
  S := 'SmbSign'#0;
  Kdf108(@Kb, 'SMB2AESCMAC', @S[1], 8, H);
  Check('SP800-108 SMB2AESCMAC (3.0)', Hx(@H, 16), '6234814CBB8EA9227440EBFEB5EACBE1');
  { NTLMv2 : MS-NLMP 4.2.4 }
  N := Uni16(@B, 0, 'Password');
  MdInit(C, True); MdAdd(C, @B, N); MdDone(C, H);
  Check('hachage NT (MS-NLMP 4.2.2)', Hx(@H, 16), 'A4F49C406510BDCAB6824EE7C30FD852');
  K := Uni16(@B, 0, 'USER');
  K := K + Uni16(@B, K, 'Domain');
  HmacMd5(@H, 16, @B, K, Nil, 0, H);
  Check('NTOWFv2 (MS-NLMP 4.2.4)', Hx(@H, 16), '0C868A403BFD7A93A3001EF22EF02E3F');
  FillChar(B, 100, 0);
  FromHex('0123456789ABCDEF', @B);
  B[8] := 1; B[9] := 1;
  For K := 0 To 7 Do B[8 + 16 + K] := $AA;
  L := 8 + 28;
  S16(@B, L, 2); S16(@B, L + 2, 12); L := L + 4 + Uni16(@B, L + 4, 'Domain');
  S16(@B, L, 1); S16(@B, L + 2, 12); L := L + 4 + Uni16(@B, L + 4, 'Server');
  L := L + 8;
  HmacMd5(@H, 16, @B, L, Nil, 0, H3);
  Check('NTProofStr (MS-NLMP 4.2.4)', Hx(@H3, 16), '68CD0AB851E51C96AABC927BEBEF6A1C');
  HmacMd5(@H, 16, @H3, 16, Nil, 0, H);
  Check('SessionBaseKey (MS-NLMP 4.2.4)', Hx(@H, 16), '8DE40CCADBC14A82F15CB0AD0DE95CA3');
  Rc4Init(R, @H, 16);
  FillChar(X, 16, $55);
  Rc4(R, @X, @X, 16);
  Check('EncryptedRandomSessionKey (4.2.4)', Hx(@X, 16), 'C5DAD2544FC9799094CE1CE90BC9D03E');
  { noms : UTF-16 <-> 850 }
  S := 'Caf'#130' '#135'a';
  N := Uni16(@B, 0, S);
  Check('850 -> UTF-16', Hx(@B, N), '430061006600E9002000E7006100');
  T := UniStr(@B, 0, N, Ok);
  CheckB('UTF-16 -> 850 (aller-retour)', Ok And (T = S), True);
  S16(@B, 0, $20AC);
  T := UniStr(@B, 0, 2, Ok);
  CheckB('UTF-16 hors de 850 refus'#130' (euro)', Ok, False);
  Check('majuscules 850', Up850('d'#130'j'#133), 'D'#144'J'#183);
  { chemins : jamais hors du partage }
  Check('chemin a\b.txt', RelCheck('a\b.txt'), '');
  CheckB('chemin ..\x refus'#130, RelCheck('..\x') <> '', True);
  CheckB('chemin a\..\..\x refus'#130, RelCheck('a\..\..\x') <> '', True);
  CheckB('chemin \x refus'#130' (absolu)', RelCheck('\x') <> '', True);
  CheckB('chemin C:x refus'#130, RelCheck('C:x') <> '', True);
  CheckB('chemin a\.\b refus'#130, RelCheck('a\.\b') <> '', True);
  CheckB('chemin a\\b refus'#130, RelCheck('a\\b') <> '', True);
  CheckB('chemin CON refus'#130, RelCheck('CON') <> '', True);
  CheckB('chemin a\nul.txt refus'#130, RelCheck('a\nul.txt') <> '', True);
  CheckB('chemin COM1 refus'#130, RelCheck('x\COM1') <> '', True);
  CheckB('chemin CLOCK$ refus'#130, RelCheck('CLOCK$') <> '', True);
  CheckB('chemin a*b refus'#130, RelCheck('a*b') <> '', True);
  CheckB('chemin CONSOLE.TXT permis', RelCheck('CONSOLE.TXT') = '', True);
  CheckB('motif *.TXT', WildMatch('LISEZMOI.TXT', '*.txt'), True);
  CheckB('motif A?C', WildMatch('ABD', 'A?C'), False);
  { comptes }
  CheckB('mot de passe court refus'#130, PasswordProblem('abc123') <> '', True);
  CheckB('mot de passe sans chiffre refus'#130, PasswordProblem('abcdefghij') <> '', True);
  CheckB('mot de passe faible signal'#130, PasswordWeak('jean', 'jean2026xx'), True);
  CheckB('mot de passe fort', PasswordWeak('jean', 'Vert-Lac-92-Tuile'), False);
  CheckB('nom de compte invalide', UserNameOk('a/b'), False);
  CheckB('droit d''un compte (Users=)', AclGet('jean=W,marie=R', 'MARIE') = RtRead, True);
  Say('ZeroSMB /TEST : ' + IStr(TestOk) + ' / ' + IStr(TestN) + ' bons');
  SelfTest := TestOk = TestN;
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Procedure Usage;
Begin
  Say('ZeroSMB ' + AppVer + ' - serveur de fichiers SMB2/SMB3 d''OS2-Zero (compatible Windows)');
  Say('');
  Say('  ZEROSMB                 fen'#136'tre du serveur (Outils r'#130'seau)');
  Say('  ZEROSMB /START          serveur d'#130'marr'#130' tout de suite (CONFIG.SYS : RUN=)');
  Say('  ZEROSMB /MIN            fen'#136'tre r'#130'duite (avec /START)');
  Say('  ZEROSMB /PORT:n         port d'''#130'coute (445 par d'#130'faut)');
  Say('  ZEROSMB /ADDUSER:nom /PASSWORD:motdepasse   cr'#130'er ou changer un compte');
  Say('  ZEROSMB /DELUSER:nom    supprimer un compte');
  Say('  ZEROSMB /SHARE:NOM=dossier[,R|W]   partager un dossier (lecture ou '#130'criture)');
  Say('  ZEROSMB /UNSHARE:NOM    retirer un partage');
  Say('  ZEROSMB /RIGHT:NOM,compte,R|W|N    droit d''un compte sur un partage');
  Say('  ZEROSMB /SET:cl'#130'=valeur  r'#130'glage (Port, MinDialect, RequireSigning,');
  Say('                          Encryption, MaxFailures, LockMinutes, Log, NetBIOS)');
  Say('  ZEROSMB /AUDIT          v'#130'rification de la s'#130'curit'#130);
  Say('  ZEROSMB /TEST[:COM1]    essais des algorithmes (:COM1 : aussi sur COM1)');
  Say('  ZEROSMB /?              cette aide');
  Say('');
  Say('SMB 2.0.2 a 3.1.1, NTLMv2 seulement, signature exig'#130'e, chiffrement AES.');
  Say('SMB1, l''invit'#130' et l''acc'#138's anonyme sont toujours refus'#130's.');
  Say('Sans compte, aucun partage n''est offert. Donn'#130'es : ' + DataDir);
End;

Procedure SecPrint;
Var K : LongInt;
Begin
  SecAnalyze(AutoStartOn);
  Say('ZeroSMB : v'#130'rification de la s'#130'curit'#130' - note ' + IStr(SecScore) + ' / 100');
  For K := 0 To SecN - 1 Do
  Begin
    Say('[' + SevName(SecSev[K]) + '] ' + SecTitle[K]);
    Say('    ' + SecInfo[K]);
    If SecAdv[K] <> '' Then Say('    -> ' + SecAdv[K]);
  End;
End;

Var
  OptStart, OptMin, OptQuit : Boolean;
  OptPort, ExitCode_ : LongInt;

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
Var K, P, Act, R : LongInt; A, U, Nm, Pw, V, W : String;
Begin
  OptStart := False; OptMin := False; OptQuit := False; OptPort := 0; ExitCode_ := 0;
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
        Say('ZeroSMB : port invalide (' + Copy(A, 7, 10) + ').');
        OptQuit := True; ExitCode_ := 2;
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
    Else If Copy(U, 1, 7) = '/SHARE:' Then
    Begin
      V := ArgVal(A, 8, K);
      P := Pos('=', V);
      W := 'R';
      If (Length(V) > 2) And (V[Length(V) - 1] = ',') Then
      Begin
        W := UpCase(V[Length(V)]);
        Delete(V, Length(V) - 1, 2);
      End;
      If P < 2 Then A := 'forme : /SHARE:NOM=dossier[,R|W]'
      Else If W = 'W' Then A := ShareSet('', Copy(V, 1, P - 1), Copy(V, P + 1, 255), '', False, RtWrite, '')
      Else A := ShareSet('', Copy(V, 1, P - 1), Copy(V, P + 1, 255), '', True, RtRead, '');
      If A = '' Then Say('ZeroSMB : partage ' + Copy(V, 1, P - 1) + ' enregistr'#130'.')
      Else
      Begin
        Say('ZeroSMB : ' + A); ExitCode_ := 1;
      End;
      OptQuit := True;
    End
    Else If Copy(U, 1, 9) = '/UNSHARE:' Then
    Begin
      If ShareDel(ArgVal(A, 10, K)) Then Say('ZeroSMB : partage retir'#130'.')
      Else
      Begin
        Say('ZeroSMB : partage introuvable.'); ExitCode_ := 1;
      End;
      OptQuit := True;
    End
    Else If Copy(U, 1, 7) = '/RIGHT:' Then
    Begin
      V := ArgVal(A, 8, K) + ',';
      P := Pos(',', V);
      R := ShareFind(Copy(V, 1, P - 1));
      Delete(V, 1, P);
      P := Pos(',', V);
      Nm := Copy(V, 1, P - 1);
      W := UpStr(Copy(V, P + 1, 1));
      If (R < 0) Or (UserFind(Nm) < 0) Or (W = '') Then
      Begin
        Say('ZeroSMB : forme /RIGHT:PARTAGE,compte,R|W|N (partage et compte existants).'); ExitCode_ := 1;
      End
      Else
      Begin
        ShAcl[R] := AclSet(ShAcl[R], Nm, RightOfChar(W, RtNone));
        Dummy := Ord(CfgSave);
        Say('ZeroSMB : ' + Nm + ' sur ' + ShName[R] + ' : ' + RightName(ShareRight(R, Nm)) + '.');
      End;
      Nm := '';
      OptQuit := True;
    End
    Else If Copy(U, 1, 5) = '/SET:' Then
    Begin
      V := ArgVal(A, 6, K);
      P := Pos('=', V);
      If (P < 2) Or Not CfgKey(UpStr(Copy(V, 1, P - 1)), Copy(V, P + 1, 255)) Then
      Begin
        Say('ZeroSMB : r'#130'glage inconnu (' + V + ').'); ExitCode_ := 1;
      End
      Else
      Begin
        CfgClamp;
        Dummy := Ord(CfgSave);
        Say('ZeroSMB : ' + V + ' enregistr'#130'.');
      End;
      OptQuit := True;
    End
    Else If U = '/AUDIT' Then
    Begin
      SecPrint;
      OptQuit := True;
      Exit;
    End
    Else If (U = '/TEST') Or (U = '/SELFTEST') Or (U = '/TEST:COM1') Then
    Begin
      { /TEST : sortie standard (sur la console serie, elle va deja sur
        COM1) ; /TEST:COM1 : copie directe sur le port, pour un lancement
        sans console (STARTUP.CMD, objet du bureau) }
      ToCom := U = '/TEST:COM1';
      If Not SelfTest Then ExitCode_ := 1;
      ToCom := False;
      OptQuit := True;
      Exit;
    End
    Else
    Begin
      Say('ZeroSMB : param'#138'tre inconnu ' + A + ' (ZEROSMB /? pour l''aide).');
      OptQuit := True; ExitCode_ := 2;
      Exit;
    End;
  End;
  If Act = 1 Then
  Begin
    A := UserSet(Nm, Pw);
    FillChar(Pw, SizeOf(Pw), 0);
    If A = '' Then Say('ZeroSMB : compte ' + Nm + ' enregistr'#130'.')
    Else
    Begin
      Say('ZeroSMB : ' + A); ExitCode_ := 1;
    End;
    OptQuit := True;
  End
  Else If Act = 2 Then
  Begin
    If UserDel(Nm) Then Say('ZeroSMB : compte ' + Nm + ' supprim'#130'.')
    Else
    Begin
      Say('ZeroSMB : compte ' + Nm + ' introuvable.'); ExitCode_ := 1;
    End;
    OptQuit := True;
  End;
  If OptPort > 0 Then CfgPort := OptPort;
End;

Procedure CoreInit;
Begin
  AesInitTables;
  RndPool[0] := PRdtsc; RndPool[1] := PTicks; RndPool[2] := NowUnix;
  SrvListen := -1; SrvListen2 := -1;
  GetMem(RpMem, MaxIo + 2048);
  BufInit(Chain);
  PickDir;
  CfgLoad;
  KeyLoad;
  UsersLoad;
  RandFill(@SrvGuid, 16);
End;


{$IFDEF OS2PC}
{ ==================================================================== }
{ Fenetre du serveur (Presentation Manager)                             }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MINIMIZE = $400;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40; ES_UNREADABLE = $80;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E; VK_F1 = $20; VK_F3 = $22;
  { commandes des menus }
  cmQuit = 100; cmStart = 110; cmStop = 111;
  cmShNew = 120; cmShProp = 121; cmShDel = 122;
  cmUsNew = 130; cmUsEdit = 131; cmUsDel = 132;
  cmSess = 140; cmKickAll = 141;
  cmOpts = 150; cmAuto = 151; cmLog = 152;
  cmHelp = 160; cmArch = 161; cmSec = 162; cmAbout = 163;
  { controles des boites }
  idOk = 200; idCancel = 201; idAdd = 202; idPw = 203; idDel = 204; idList = 205; idList2 = 206;
  idE0 = 210; idChk0 = 230; idRad0 = 240; idSecFix = 260; idSecSave = 261; idKick = 262; idRefresh = 263;
  idRtW = 264; idRtR = 265; idRtN = 266; idRtD = 267;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrNavy = $000080; ClrWhite = $FFFFFF; ClrDark = $404040; ClrGreen = $008000;
  ClrRed = $C00000; ClrOrange = $C06000;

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
  PaintH : LongInt;
  SrvTid : LongInt;
  DlgCtl : Array[0..39] Of LongInt;
  NDlgCtl : LongInt;
  DlgUser : String[20];
  DlgShare : String[20];
  DlgAcl : String[250];
  ShSel, SecSel, AutoCache : LongInt;
  ArFrame : LongInt;
  SessRow : Array[0..MaxConn - 1] Of LongInt;
  NSessRow : LongInt;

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

{ boite de message : ses propres tampons. WinMessageBox attend dans une
  boucle de messages : le fil du serveur tourne pendant ce temps et se
  sert de ZBuf et ZBuf2 (noms de fichiers) ; le texte, relu a chaque
  dessin de la boite, serait remplace par un chemin }
Var
  AskTxt : Array[0..1023] Of Byte;
  AskCap : Array[0..299] Of Byte;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Var Ow : LongInt;
Begin
  Ow := MainFr;
  If DlgFr <> 0 Then Ow := DlgFr;
  PutZ(LongInt(@AskTxt), Text);
  PutZ(LongInt(@AskCap), Cap);
  Ask := WinMessageBox(HWND_DESKTOP, Ow, LongInt(@AskTxt), LongInt(@AskCap), 0, Fl Or MB_MOVEABLE);
End;

{ texte de plus de 255 caracteres : trois morceaux mis bout a bout }
Function AskL(T1, T2, T3, Cap : String; Fl : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Length(T1) Do
  Begin
    AskTxt[N] := Ord(T1[K]); Inc(N);
  End;
  For K := 1 To Length(T2) Do
  Begin
    AskTxt[N] := Ord(T2[K]); Inc(N);
  End;
  For K := 1 To Length(T3) Do
  Begin
    AskTxt[N] := Ord(T3[K]); Inc(N);
  End;
  AskTxt[N] := 0;
  PutZ(LongInt(@AskCap), Cap);
  AskL := WinMessageBox(HWND_DESKTOP, MainFr, LongInt(@AskTxt), LongInt(@AskCap), 0, Fl Or MB_MOVEABLE);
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

Function Ago(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  If S >= 3600 Then Ago := IStr(S Div 3600) + ' h ' + Pad2((S Div 60) Mod 60) + ' min'
  Else Ago := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s';
End;

Function EncName : String;
Begin
  Case CfgEncrypt Of
    0 : EncName := 'chiffrement : non';
    2 : EncName := 'chiffrement exig'#130;
  Else
    EncName := 'chiffrement permis';
  End;
End;

{ resume des droits d'un partage }
Function ShareSummary(K : LongInt) : String;
Var S : String;
Begin
  If ShRO[K] Then S := 'lecture seule'
  Else If ShDef[K] = RtWrite Then S := 'tous : lecture et '#130'criture'
  Else If ShDef[K] = RtRead Then S := 'tous : lecture'
  Else S := 'par d'#130'faut : aucun acc'#138's';
  If ShAcl[K] <> '' Then S := S + ' ; ' + ShAcl[K];
  ShareSummary := S;
End;

Const
  ShRow0 = 150;
  ShRowH = 16;
  ShRows = 6;

Procedure PaintMain(H : LongInt);
Var Hps, K, Y, W, Ln : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  W := Rc[2]; PaintH := Rc[3];
  Ln := (W - 40) Div 8;
  Bar(Hps, 0, 0, W, PaintH, ClrFace);
  Bar(Hps, 0, 0, W, 30, ClrNavy);
  Txt(Hps, 12, 7, 'ZeroSMB - serveur de fichiers SMB2/SMB3 compatible Windows', ClrWhite);
  { etat }
  Groove(Hps, 8, 42, W - 8, 124, 'Serveur');
  If SrvRun Then
  Begin
    Bar(Hps, 20, 58, 32, 70, ClrGreen);
    S := 'En marche : \\' + IpStr(MyIpAddr) + ', port ' + IStr(SrvPort) + '   sessions : ' + IStr(SessCount) +
         '   fichiers : ' + IStr(OpenCount(-1));
  End
  Else
  Begin
    Bar(Hps, 20, 58, 32, 70, ClrRed);
    S := 'Arr'#136't'#130;
    If SrvMsg <> '' Then S := S + ' : ' + SrvMsg;
  End;
  Txt(Hps, 40, 56, Copy(S, 1, Ln - 3), 0);
  S := 'SMB ' + DialectName(CfgMinDialect) + ' '#133' 3.1.1 ; NTLMv2 ; ';
  If CfgSignReq Then S := S + 'signature exig'#130'e ; ' Else S := S + 'signature permise ; ';
  Txt(Hps, 20, 76, Copy(S + EncName, 1, Ln), ClrDark);
  If NUsers = 0 Then
    Txt(Hps, 20, 96, 'Aucun compte : aucun partage n''est offert (Comptes -> Nouveau compte).', ClrRed)
  Else
  Begin
    S := 'Comptes : ' + IStr(NUsers) + '   partages : ' + IStr(NShares) + '   d'#130'marrage avec OS/2 : ';
    If AutoCache = 1 Then S := S + 'oui' Else S := S + 'non';
    Txt(Hps, 20, 96, S, 0);
  End;
  { partages }
  Groove(Hps, 8, 136, W - 8, ShRow0 + ShRows * ShRowH + 10, 'Partages (\\' + CfgSrvName + ')');
  If NShares = 0 Then Txt(Hps, 20, ShRow0 + 2, 'Aucun partage (Partages -> Nouveau partage).', ClrDark);
  For K := 0 To MinI(NShares, ShRows) - 1 Do
  Begin
    Y := ShRow0 + 2 + K * ShRowH;
    If K = ShSel Then Bar(Hps, 14, Y, W - 14, Y + ShRowH, ClrNavy);
    If K = ShSel Then
    Begin
      Txt(Hps, 20, Y, PadR(ShName[K], 10), ClrWhite);
      Txt(Hps, 108, Y, Copy(PadR(ShPath[K], 22) + ' ' + ShareSummary(K), 1, (W - 124) Div 8), ClrWhite);
    End
    Else
    Begin
      Txt(Hps, 20, Y, PadR(ShName[K], 10), ClrNavy);
      Txt(Hps, 108, Y, Copy(PadR(ShPath[K], 22) + ' ' + ShareSummary(K), 1, (W - 124) Div 8), 0);
    End;
  End;
  If NShares > ShRows Then Txt(Hps, W - 120, ShRow0 + ShRows * ShRowH - 14, '(+' + IStr(NShares - ShRows) + ')', ClrDark);
  { journal }
  Y := ShRow0 + ShRows * ShRowH + 24;
  Groove(Hps, 8, Y, W - 8, PaintH - 8, 'Journal');
  Txt(Hps, 20, Y + 14, Copy('Connexions : ' + IStr(StatConn) + '    '#130'checs : ' + IStr(StatFail) +
      '    refus : ' + IStr(StatRefused) + '    verrouillages : ' + IStr(LockedCount), 1, Ln), 0);
  Y := Y + 34;
  K := (PaintH - 12 - Y) Div 16;
  For Ln := MaxI(0, LogSeq - K) To LogSeq - 1 Do
  Begin
    { la date du jour est sous-entendue : l'heure seulement }
    S := LogRing[Ln And 31];
    If (Length(S) > 11) And (S[5] = '-') And (S[11] = ' ') Then Delete(S, 1, 11);
    Txt(Hps, 20, Y, Copy(S, 1, (W - 40) Div 8), ClrDark);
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

Procedure MenuAttr(Id : LongInt; Dis, Chk : Boolean);
Var A : LongInt;
Begin
  If Dis Then A := MIA_DISABLED Else A := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (A Shl 16));
  If Chk Then A := MIA_CHECKED Else A := 0;
  Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (A Shl 16));
End;

Procedure MenuState;
Begin
  If MenuH = 0 Then Exit;
  MenuAttr(cmStart, SrvRun, False);
  MenuAttr(cmStop, Not SrvRun, False);
  MenuAttr(cmShProp, NShares = 0, False);
  MenuAttr(cmShDel, NShares = 0, False);
  MenuAttr(cmUsEdit, NUsers = 0, False);
  MenuAttr(cmUsDel, NUsers = 0, False);
  MenuAttr(cmKickAll, ConnCount = 0, False);
  MenuAttr(cmAuto, False, AutoCache = 1);
End;

{ --- serveur : fil --- }

Function SrvThread(P : LongInt) : LongInt;
Begin
  SrvThread := 0;
  While Not SrvStop Do ServerStep(200);
  SrvClose;
  Dummy := WinPostMsg(MainCl, WM_TIMER, 1, 0);
End;

Procedure StartServer;
Begin
  If SrvRun Then Exit;
  SrvMsg := SrvOpen;
  If SrvMsg <> '' Then
  Begin
    LogMsg('D'#130'marrage refus'#130' : ' + SrvMsg);
    Exit;
  End;
  If DosCreateThread(LongInt(@SrvTid), LongInt(@SrvThread), 0, 0, 262144) <> 0 Then
  Begin
    SrvMsg := 'impossible de cr'#130'er le fil du serveur';
    SrvStop := True;
    SrvClose;
  End;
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
  If (NDlgCtl < 40) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ZeroSmbDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  Dummy := Ctl(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP Or WS_GROUP, 12, Y, 90, 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 110, Y, 90, 26, idCancel);
End;

Function Entry(Id : LongInt; S : String; X, Y, W : LongInt; Fl : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or Fl, X, Y, W, 22, Id);
End;

Function CheckBox(Id : LongInt; S : String; On_ : Boolean; X, Y : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ctl(WC_BUTTON, S, BS_AUTOCHECKBOX Or WS_TABSTOP Or WS_GROUP, X, Y, Length(S) * 8 + 28, 22, Id);
  GrayBg(C);
  If On_ Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  CheckBox := C;
End;

Function Radio(Id : LongInt; S : String; On_, First : Boolean; X, Y : LongInt) : LongInt;
Var C, St : LongInt;
Begin
  St := BS_AUTORADIOBUTTON Or WS_TABSTOP;
  If First Then St := St Or WS_GROUP;
  C := Ctl(WC_BUTTON, S, St, X, Y, Length(S) * 8 + 28, 22, Id);
  GrayBg(C);
  If On_ Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  Radio := C;
End;

Function LbSel(Id : LongInt) : LongInt;
Begin
  LbSel := WinSendMsg(WinWindowFromID(DlgCl, Id), LM_QUERYSELECTION, -1, 0);
End;

Procedure LbClear(Id : LongInt);
Begin
  Dummy := WinSendMsg(WinWindowFromID(DlgCl, Id), LM_DELETEALL, 0, 0);
End;

Procedure LbAdd(Id : LongInt; S : String);
Begin
  Dummy := WinSendMsg(WinWindowFromID(DlgCl, Id), LM_INSERTITEM, -1, Z(S));
End;

Procedure LbPick(Id, I : LongInt);
Begin
  Dummy := WinSendMsg(WinWindowFromID(DlgCl, Id), LM_SELECTITEM, I, 1);
End;

{ ---- 1 : options ---- }

Procedure OpenOptions;
Begin
  DlgOpen(1, 'Options de ZeroSMB', 560, 392);
  Lbl('Port d'''#130'coute (TCP, 445 pour Windows) :', 12, 12, 360);
  Dummy := Entry(idE0, IStr(CfgPort), 380, 12, 90, 0);
  Lbl('Dialecte minimum (2.0.2 2.1 3.0 3.0.2 3.1.1) :', 12, 40, 384);
  Dummy := Entry(idE0 + 1, DialectName(CfgMinDialect), 400, 40, 70, 0);
  Dummy := CheckBox(idChk0, 'Signature exig'#130'e (recommand'#130')', CfgSignReq, 12, 70);
  Lbl('Chiffrement (SMB 3, AES-128-CCM ou GCM) :', 12, 98, 400);
  Dummy := Radio(idRad0, 'D'#130'sactiv'#130, CfgEncrypt = 0, True, 24, 122);
  Dummy := Radio(idRad0 + 1, 'Permis', CfgEncrypt = 1, False, 160, 122);
  Dummy := Radio(idRad0 + 2, 'Exig'#130' (refuse SMB 2)', CfgEncrypt = 2, False, 270, 122);
  Lbl(#144'checs avant verrouillage (adresse et compte) :', 12, 156, 380);
  Dummy := Entry(idE0 + 2, IStr(CfgMaxFail), 400, 156, 70, WS_GROUP);
  Lbl('Dur'#130'e du verrouillage (min, 0 : d'#130'sactiv'#130') :', 12, 184, 380);
  Dummy := Entry(idE0 + 3, IStr(CfgLockMin), 400, 184, 70, 0);
  Lbl('Nom du serveur (NetBIOS, 15 caract'#138'res) :', 12, 212, 380);
  Dummy := Entry(idE0 + 4, CfgSrvName, 400, 212, 140, 0);
  Dummy := CheckBox(idChk0 + 1, 'Journal (ZEROSMB.LOG)', CfgLog, 12, 242);
  Dummy := CheckBox(idChk0 + 2, 'Port 139 aussi (NetBIOS, anciens clients)', CfgNetBios, 12, 268);
  Dummy := CheckBox(idChk0 + 3, 'D'#130'marrer avec OS/2 (CONFIG.SYS : RUN=)', AutoCache = 1, 12, 294);
  Lbl('SMB1, l''invit'#130', NTLMv1 et LM sont toujours refus'#130's.', 12, 322, 540);
  Buttons(354);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure OptionsOk;
Var P, D, F, L, E : LongInt; Restart, Auto : Boolean; Nm : String;
Begin
  P := SVal(CtlText(idE0), -1); D := DialectOf(CtlText(idE0 + 1));
  F := SVal(CtlText(idE0 + 2), -1); L := SVal(CtlText(idE0 + 3), -1);
  Nm := UpStr(Trim(CtlText(idE0 + 4)));
  If (P < 1) Or (P > 65535) Or (D = 0) Or (F < 1) Or (F > 100) Or (L < 0) Or (L > 1440) Or (Nm = '') Or
     (Length(Nm) > 15) Then
  Begin
    Dummy := Ask('Valeurs permises : port 1 '#133' 65535 ; dialecte 2.0.2, 2.1, 3.0, 3.0.2 ou 3.1.1 ; '#130'checs 1 '#133' 100 ; ' +
                 'verrouillage 0 '#133' 1440 min ; nom de 1 '#133' 15 caract'#138'res.', 'Options', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  E := 1;
  If Checked(idRad0) Then E := 0;
  If Checked(idRad0 + 2) Then E := 2;
  Restart := SrvRun And ((P <> SrvPort) Or (Checked(idChk0 + 2) <> CfgNetBios));
  CfgPort := P; CfgMinDialect := D; CfgMaxFail := F; CfgLockMin := L; CfgSrvName := Nm; CfgEncrypt := E;
  CfgSignReq := Checked(idChk0); CfgLog := Checked(idChk0 + 1); CfgNetBios := Checked(idChk0 + 2);
  Auto := Checked(idChk0 + 3);
  If Not CfgSave Then
    Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\ZEROSMB.INI.', 'Options', MB_OK Or MB_ICONERROR);
  If Auto <> (AutoCache = 1) Then
  Begin
    If Not SetAutoStart(Auto) Then
      Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Options', MB_OK Or MB_ICONERROR);
    AutoCache := Ord(AutoStartOn);
  End;
  LogMsg('Options enregistr'#130'es.');
  DlgClose;
  If Restart Then
  Begin
    StopServer;
    StartServer;
  End;
  MenuState;
End;

{ ---- 2 : comptes ---- }

Procedure FillUsers;
Var K : LongInt; S : String;
Begin
  LbClear(idList);
  For K := 0 To NUsers - 1 Do
  Begin
    S := UName[K];
    If UWeak[K] Then S := PadR(S, 16) + 'mot de passe faible';
    LbAdd(idList, S);
  End;
  If NUsers > 0 Then LbPick(idList, 0);
End;

Procedure OpenUsers;
Begin
  DlgOpen(2, 'Comptes de ZeroSMB', 520, 290);
  Lbl('Comptes qui peuvent ouvrir une session :', 12, 10, 380);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 36, 330, 190, idList);
  Dummy := Ctl(WC_BUTTON, 'Nouveau...', BS_PUSHBUTTON Or WS_TABSTOP, 354, 36, 154, 26, idAdd);
  Dummy := Ctl(WC_BUTTON, 'Mot de passe...', BS_PUSHBUTTON Or WS_TABSTOP, 354, 68, 154, 26, idPw);
  Dummy := Ctl(WC_BUTTON, 'Supprimer', BS_PUSHBUTTON Or WS_TABSTOP, 354, 100, 154, 26, idDel);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 354, 200, 154, 26, idCancel);
  Lbl('Seul le hachage NT est gard'#130' (chiffr'#130', ZEROSMB.USR).', 12, 234, 500);
  Lbl('Pas d''invit'#130' ; sans compte, rien n''est partag'#130'.', 12, 256, 500);
  FillUsers;
End;

Function SelUser : String;
Var I : LongInt;
Begin
  SelUser := '';
  I := LbSel(idList);
  If (I >= 0) And (I < NUsers) Then SelUser := UName[I];
End;

{ ---- 3 : un compte (nouveau, ou nouveau mot de passe) ---- }

Procedure OpenAccount(Nm : String);
Begin
  DlgUser := Nm;
  If Nm = '' Then DlgOpen(3, 'Nouveau compte', 440, 214)
  Else DlgOpen(3, 'Mot de passe de ' + Nm, 440, 214);
  Lbl('Nom du compte :', 12, 14, 180);
  If Nm = '' Then Dummy := Entry(idE0, '', 200, 14, 220, 0) Else Dummy := Entry(idE0, Nm, 200, 14, 220, ES_READONLY);
  Lbl('Mot de passe :', 12, 46, 180);
  Dummy := Entry(idE0 + 1, '', 200, 46, 220, ES_UNREADABLE);
  Lbl('Confirmation :', 12, 78, 180);
  Dummy := Entry(idE0 + 2, '', 200, 78, 220, ES_UNREADABLE);
  Lbl('8 caract'#138'res au moins, lettres et chiffres ;', 12, 108, 420);
  Lbl('12 et plus, avec majuscules et symboles : conseill'#130'.', 12, 128, 420);
  Buttons(174);
  If Nm = '' Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0))
  Else Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0 + 1));
End;

Procedure AccountOk;
Var Nm, P1, P2, R : String; U : LongInt;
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
  SetCtl(idE0 + 1, ''); SetCtl(idE0 + 2, '');
  If R <> '' Then
  Begin
    Dummy := Ask(R, 'Compte', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  U := UserFind(Nm);
  SrvMsg := '';
  If (U >= 0) And UWeak[U] Then
    Dummy := Ask('Compte enregistr'#130', mais le mot de passe est faible (moins de 12 caract'#138'res, peu de sortes ' +
                 'de caract'#138'res ou nom du compte dedans). Aide -> V'#130'rifier la s'#130'curit'#130' le signale.',
                 'Compte', MB_OK Or MB_ICONWARNING);
  DlgClose;
  OpenUsers;
End;

{ ---- 4 : un partage ---- }

Procedure FillRights;
Var K, R : LongInt; S : String;
Begin
  LbClear(idList2);
  For K := 0 To NUsers - 1 Do
  Begin
    R := AclGet(DlgAcl, UName[K]);
    If R < 0 Then S := 'par d'#130'faut' Else S := RightName(R);
    LbAdd(idList2, PadR(UName[K], 21) + S);
  End;
End;

Procedure OpenShare(Nm : String);
Var K, Def : LongInt; Path, Rem : String; RO : Boolean;
Begin
  DlgShare := Nm;
  K := ShareFind(Nm);
  If K >= 0 Then
  Begin
    Path := ShPath[K]; Rem := ShRem[K]; RO := ShRO[K]; Def := ShDef[K]; DlgAcl := ShAcl[K];
    DlgOpen(4, 'Propri'#130't'#130's du partage ' + Nm, 600, 410);
  End
  Else
  Begin
    Path := 'D:\PARTAGE'; Rem := ''; RO := False; Def := RtRead; DlgAcl := '';
    DlgOpen(4, 'Nouveau partage', 600, 410);
  End;
  Lbl('Nom du partage :', 12, 12, 170);
  Dummy := Entry(idE0, Nm, 190, 12, 200, 0);
  Lbl('Dossier d''OS2-Zero :', 12, 42, 170);
  Dummy := Entry(idE0 + 1, Path, 190, 42, 396, 0);
  Lbl('Commentaire :', 12, 72, 170);
  Dummy := Entry(idE0 + 2, Rem, 190, 72, 396, 0);
  Dummy := CheckBox(idChk0, 'Lecture seule pour tous (aucune '#130'criture)', RO, 12, 102);
  Lbl('Acc'#138's par d'#130'faut des comptes :', 12, 130, 300);
  Dummy := Radio(idRad0, 'Lecture et '#130'criture', Def = RtWrite, True, 24, 154);
  Dummy := Radio(idRad0 + 1, 'Lecture', Def = RtRead, False, 220, 154);
  Dummy := Radio(idRad0 + 2, 'Aucun', Def = RtNone, False, 330, 154);
  Lbl('Droit de chaque compte :', 12, 184, 300);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 12, 208, 400, 140, idList2);
  Dummy := Ctl(WC_BUTTON, #144'criture', BS_PUSHBUTTON Or WS_TABSTOP, 424, 208, 162, 26, idRtW);
  Dummy := Ctl(WC_BUTTON, 'Lecture', BS_PUSHBUTTON Or WS_TABSTOP, 424, 240, 162, 26, idRtR);
  Dummy := Ctl(WC_BUTTON, 'Aucun acc'#138's', BS_PUSHBUTTON Or WS_TABSTOP, 424, 272, 162, 26, idRtN);
  Dummy := Ctl(WC_BUTTON, 'Par d'#130'faut', BS_PUSHBUTTON Or WS_TABSTOP, 424, 304, 162, 26, idRtD);
  Buttons(372);
  FillRights;
  If NUsers > 0 Then LbPick(idList2, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure ShareRightSet(R : LongInt);
Var I : LongInt;
Begin
  I := LbSel(idList2);
  If (I < 0) Or (I >= NUsers) Then Exit;
  DlgAcl := AclSet(DlgAcl, UName[I], R);
  FillRights;
  LbPick(idList2, I);
End;

Procedure ShareOk;
Var Def : LongInt; R, Nm, Path : String;
Begin
  Def := RtRead;
  If Checked(idRad0) Then Def := RtWrite;
  If Checked(idRad0 + 2) Then Def := RtNone;
  Nm := Trim(CtlText(idE0)); Path := NormDir(CtlText(idE0 + 1));
  If (Path <> '') And Not IsDir(Path) And (Length(Path) > 3) Then
    If Ask('Le dossier ' + Path + ' n''existe pas. Le cr'#130'er ?', 'Partage', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
      Dummy := PMkDir(Path);
  R := ShareSet(DlgShare, Nm, Path, CtlText(idE0 + 2), Checked(idChk0), Def, DlgAcl);
  If R <> '' Then
  Begin
    Dummy := Ask(R, 'Partage', MB_OK Or MB_ICONERROR);
    Exit;
  End;
  ShSel := ShareFind(Nm);
  DlgClose;
  MenuState;
End;

{ ---- 5 : sessions ---- }

Procedure FillSessions;
Var S, C : LongInt; Line, St : String; Seen : Boolean;
Begin
  LbClear(idList);
  NSessRow := 0;
  For C := 0 To MaxConn - 1 Do
    If Cn[C].Used Then
    Begin
      Seen := False;
      For S := 0 To MaxSess - 1 Do
        If Ss[S].Used And Ss[S].Valid And (Ss[S].Conn = C) Then
        Begin
          St := '';
          If Ss[S].EncData Or (Cn[C].Cipher > 0) Then St := 'chiffr'#130'e possible' Else St := 'en clair';
          If Ss[S].EncData Then St := 'chiffr'#130'e';
          Line := PadR(Ss[S].UserName, 12) + PadR(IpStr(Cn[C].Ip), 16) + PadR(DialectName(Cn[C].Dialect), 10) +
                  PadR(IStr(OpenCount(S)) + ' fich.', 9) + Ago(PTicks - Ss[S].T0);
          LbAdd(idList, Line);
          If NSessRow < MaxConn Then
          Begin
            SessRow[NSessRow] := C; Inc(NSessRow);
          End;
          Seen := True;
        End;
      If Not Seen Then
      Begin
        LbAdd(idList, PadR('(aucune)', 12) + PadR(IpStr(Cn[C].Ip), 16) + 'connexion sans session');
        If NSessRow < MaxConn Then
        Begin
          SessRow[NSessRow] := C; Inc(NSessRow);
        End;
      End;
    End;
  If NSessRow = 0 Then LbAdd(idList, 'Aucun client connect'#130'.')
  Else LbPick(idList, 0);
End;

Procedure OpenSessions;
Begin
  DlgOpen(5, 'Sessions : clients connect'#130's', 600, 300);
  Lbl(' Compte      Adresse         Dialecte  Ouverts  Dur'#130'e', 12, 10, 560);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 12, 34, 576, 200, idList);
  Dummy := Ctl(WC_BUTTON, 'D'#130'connecter', BS_PUSHBUTTON Or WS_TABSTOP, 12, 262, 130, 26, idKick);
  Dummy := Ctl(WC_BUTTON, 'Actualiser', BS_PUSHBUTTON Or WS_TABSTOP, 150, 262, 130, 26, idRefresh);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 458, 262, 130, 26, idCancel);
  FillSessions;
End;

Procedure KickSel;
Var I : LongInt;
Begin
  I := LbSel(idList);
  If (I < 0) Or (I >= NSessRow) Then Exit;
  If Ask('D'#130'connecter le client ' + IpStr(Cn[SessRow[I]].Ip) + ' ?', 'Sessions', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then
    Exit;
  KickConn[SessRow[I]] := True;
  PSleep(400);
  FillSessions;
End;

{ ---- 7 : verification de la securite ---- }

Const
  SecRow0 = 64;
  SecRowH = 16;
  SecRows = 16;

Function SevColor(S : LongInt) : LongInt;
Begin
  If S = SevCrit Then SevColor := ClrRed Else If S = SevWarn Then SevColor := ClrOrange Else SevColor := ClrGreen;
End;

Procedure PaintSec(Hps, W : LongInt);
Var K, Y, C, F, Nc, Nw, No, Top : LongInt; S : String;
Begin
  Nc := 0; Nw := 0; No := 0;
  For K := 0 To SecN - 1 Do
    If SecSev[K] = SevCrit Then Inc(Nc) Else If SecSev[K] = SevWarn Then Inc(Nw) Else Inc(No);
  Groove(Hps, 8, 10, W - 8, 52, 'R'#130'sultat');
  C := ClrGreen;
  If Nw > 0 Then C := ClrOrange;
  If Nc > 0 Then C := ClrRed;
  Bar(Hps, 18, 24, 150, 44, C);
  Txt(Hps, 26, 26, 'Note ' + IStr(SecScore) + ' / 100', ClrWhite);
  Bar(Hps, 168, 29, 178, 39, ClrRed);
  Txt(Hps, 184, 26, IStr(Nc) + ' critique(s)', 0);
  Bar(Hps, 300, 29, 310, 39, ClrOrange);
  Txt(Hps, 316, 26, IStr(Nw) + ' avertissement(s)', 0);
  Bar(Hps, 470, 29, 480, 39, ClrGreen);
  Txt(Hps, 486, 26, IStr(No) + ' OK', 0);
  Top := 0;
  If SecSel >= SecRows Then Top := SecSel - SecRows + 1;
  Groove(Hps, 8, SecRow0 - 4, W - 8, SecRow0 + SecRows * SecRowH + 6, '');
  For K := Top To MinI(SecN, Top + SecRows) - 1 Do
  Begin
    Y := SecRow0 + (K - Top) * SecRowH + 1;
    F := 0;
    If K = SecSel Then
    Begin
      Bar(Hps, 12, Y, W - 12, Y + SecRowH, ClrNavy);
      F := ClrWhite;
    End;
    C := SevColor(SecSev[K]);
    Bar(Hps, 16, Y + 1, 128, Y + 15, C);
    Txt(Hps, 20, Y, SevName(SecSev[K]), ClrWhite);
    S := SecTitle[K];
    If SecFix[K] <> FxNone Then S := S + '  [Corriger]';
    Txt(Hps, 136, Y, Copy(S, 1, (W - 150) Div 8), F);
  End;
  Y := SecRow0 + SecRows * SecRowH + 12;
  If (SecSel >= 0) And (SecSel < SecN) Then
  Begin
    Txt(Hps, 12, Y, Copy(SecInfo[SecSel], 1, (W - 20) Div 8), 0);
    Txt(Hps, 12, Y + 16, Copy(SecInfo[SecSel], (W - 20) Div 8 + 1, (W - 20) Div 8), 0);
    If SecAdv[SecSel] <> '' Then
    Begin
      Txt(Hps, 12, Y + 34, Copy(#175' ' + SecAdv[SecSel], 1, (W - 20) Div 8), ClrNavy);
      Txt(Hps, 12, Y + 50, Copy(SecAdv[SecSel], (W - 20) Div 8 - 1, (W - 20) Div 8), ClrNavy);
    End;
  End
  Else Txt(Hps, 12, Y, 'Cliquez une ligne : le d'#130'tail et le conseil s''affichent ici.', ClrDark);
End;

Procedure OpenSecurity;
Var K : LongInt;
Begin
  AutoCache := Ord(AutoStartOn);
  SecAnalyze(AutoCache = 1);
  SecSel := -1;
  For K := SecN - 1 DownTo 0 Do If (SecSel < 0) And (SecSev[K] = SevCrit) Then SecSel := K;
  For K := SecN - 1 DownTo 0 Do If (SecSel < 0) And (SecSev[K] = SevWarn) Then SecSel := K;
  If SecSel < 0 Then SecSel := 0;
  DlgOpen(7, 'V'#130'rifier la s'#130'curit'#130' de ZeroSMB', 620, 450);
  Dummy := Ctl(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, 414, 110, 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Corriger', BS_PUSHBUTTON Or WS_TABSTOP, 130, 414, 110, 26, idSecFix);
  Dummy := Ctl(WC_BUTTON, 'Enregistrer le rapport', BS_PUSHBUTTON Or WS_TABSTOP, 248, 414, 200, 26, idSecSave);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idOk));
End;

Procedure SecFixSel;
Var S : String; K, Old : LongInt;
Begin
  If (SecSel < 0) Or (SecSel >= SecN) Or (SecFix[SecSel] = FxNone) Then
  Begin
    Dummy := Ask('Ce point ne se corrige pas automatiquement : suivez le conseil affich'#130'.', 'S'#130'curit'#130,
                 MB_OK Or MB_ICONINFO);
    Exit;
  End;
  If Ask('Corriger : ' + SecTitle[SecSel] + ' ?'#10 + SecAdv[SecSel], 'S'#130'curit'#130,
         MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  S := SecApply(SecFix[SecSel]);
  AutoCache := Ord(AutoStartOn);
  SecAnalyze(AutoCache = 1);
  Old := SecSel;
  SecSel := -1;
  For K := SecN - 1 DownTo 0 Do If (SecSel < 0) And (SecSev[K] = SevCrit) Then SecSel := K;
  For K := SecN - 1 DownTo 0 Do If (SecSel < 0) And (SecSev[K] = SevWarn) Then SecSel := K;
  If SecSel < 0 Then SecSel := MinI(Old, SecN - 1);
  Dummy := WinInvalidateRect(DlgCl, 0, 1);
  If S <> '' Then Dummy := Ask(S, 'S'#130'curit'#130, MB_OK Or MB_ICONINFO);
End;

Procedure SecSave;
Var B : TBuf; K : LongInt; Ok : Boolean;
Begin
  BufInit(B);
  BufAdd(B, 'ZeroSMB : verification de la securite - ' + NowStr + Crlf);
  BufAdd(B, 'Note : ' + IStr(SecScore) + ' / 100' + Crlf + Crlf);
  For K := 0 To SecN - 1 Do
  Begin
    BufAdd(B, '[' + SevName(SecSev[K]) + '] ' + SecTitle[K] + Crlf);
    BufAdd(B, '    ' + SecInfo[K] + Crlf);
    If SecAdv[K] <> '' Then BufAdd(B, '    -> ' + SecAdv[K] + Crlf);
  End;
  Ok := WriteFileBuf(DataDir + '\SECURITE.TXT', B.P, B.Len);
  BufFree(B);
  If Ok Then Dummy := Ask('Rapport enregistr'#130' : ' + DataDir + '\SECURITE.TXT', 'S'#130'curit'#130, MB_OK Or MB_ICONINFO)
  Else Dummy := Ask('Impossible d'''#130'crire ' + DataDir + '\SECURITE.TXT.', 'S'#130'curit'#130, MB_OK Or MB_ICONERROR);
End;

Procedure SecClick(Mp1 : LongInt; Dbl : Boolean);
Var X, Y, K, Top : LongInt;
Begin
  X := Mp1 And $FFFF;
  Y := DlgH - 1 - ((Mp1 Shr 16) And $FFFF);
  If (X < 12) Or (X > 608) Or (Y < SecRow0) Then Exit;
  K := (Y - SecRow0) Div SecRowH;
  If K >= SecRows Then Exit;
  Top := 0;
  If SecSel >= SecRows Then Top := SecSel - SecRows + 1;
  K := K + Top;
  If K >= SecN Then Exit;
  SecSel := K;
  Dummy := WinInvalidateRect(DlgCl, 0, 1);
  If Dbl And (SecFix[K] <> FxNone) Then SecFixSel;
End;


{ ==================================================================== }
{ Aide -> Architecture : schemas en plusieurs pages                     }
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
  ArBtnY = 406;
  ArPages = 5;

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
  If X1 > X2 Then
  Begin
    T := X1; X1 := X2; X2 := T;
  End;
  If Y1 > Y2 Then
  Begin
    T := Y1; Y1 := Y2; Y2 := T;
  End;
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
Begin
  If K < ArNF Then ArI := SVal(ArF[K], 0) Else ArI := 0;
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
    If Length(ArF[3]) > 1 Then ArText(X + 2, Y - 1, ArF[3], $FFFFFF) Else ArText(X + 6, Y - 1, ArF[3], $FFFFFF);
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

{ 1. pile reseau }
Procedure ArPage1;
Begin
  ArCmd('H|ZeroSMB : du c'#131'ble au fichier partag'#130' (pile r'#130'seau d''OS2-Zero)');
  ArCmd('B|6|24|196|67|B|Client SMB|Explorateur Windows,|smbclient, impacket|\\OS2-ZERO\PARTAGE');
  ArCmd('L|112|94|B|TCP 445');
  ArCmd('B|6|114|196|67|K|Carte r'#130'seau|e1000, NE2000, PCnet,|RTL8139, VirtIO...|(QEMU, VirtualBox)');
  ArCmd('B|6|196|196|67|O|Pilote scrut'#130'|NETREQUEST : sans IRQ,|appel'#130' par TCPIP32|(trames Ethernet)');
  ArCmd('B|6|278|196|82|G|TCPIP32.DLL|IP, ARP, TCP ;|socket, bind, listen,|accept, recv, send,|bsdselect');
  ArCmd('D|B|104|91|104|114');
  ArCmd('D|K|104|181|104|196');
  ArCmd('D|O|104|263|104|278');
  ArCmd('Z|214|20|414|382|N|ZEROSMB.EXE');
  ArCmd('B|222|40|398|67|N|Fil du serveur (DosCreateThread)|bsdselect : 16 connexions non bloquantes,|' +
        'trames du transport direct (4 octets),|attente de 200 ms : la fen'#136'tre reste libre');
  ArCmd('B|222|118|398|82|R|Moteur SMB2 / SMB3|SMB1 refus'#130' ; 2.0.2, 2.1, 3.0, 3.0.2, 3.1.1|' +
        'SPNEGO + NTLMv2 : comptes de ZEROSMB.USR|signature HMAC-SHA256 ou AES-CMAC|chiffrement AES-128-CCM ou GCM');
  ArCmd('B|222|212|398|67|T|Partages et droits|nom UTF-16 -> page 850, chemin v'#130'rifi'#130'|' +
        '(jamais hors du dossier partag'#130') ;|droit du compte : lecture, '#130'criture, aucun');
  ArCmd('B|222|290|398|82|K|Fichiers d''OS2-Zero (DOSCALLS)|DosOpen, DosRead, DosWrite, DosFindFirst,|' +
        'DosMove, DosDelete, DosSetPathInfo...|routeur IFS du noyau : HPFS, FAT32,|NTFS, disque virtuel...');
  ArCmd('A|G|202|319|212|319|212|73|222|73');
  ArCmd('D|N|420|107|420|118');
  ArCmd('D|N|420|200|420|212');
  ArCmd('D|N|420|279|420|290');
  ArCmd('L|222|378|K|IPC$ : srvsvc (DCE/RPC) liste les partages');
End;

{ 2. echange SMB2 }
Procedure ArPage2;
Begin
  ArCmd('H|'#144'change SMB2 : n'#130'gociation, NTLMv2 en trois messages, fichiers');
  ArCmd('B|20|22|144|18|B|Client');
  ArCmd('B|468|22|144|18|N|ZeroSMB');
  ArCmd('V|B|92|40|350');
  ArCmd('V|N|540|40|350');
  ArCmd('N|4|46|1');
  ArCmd('L|100|40|K|NEGOTIATE : dialectes, GUID, contextes (3.1.1)');
  ArCmd('A|K|92|58|540|58');
  ArCmd('N|4|72|2');
  ArCmd('L|100|66|N|dialecte choisi, SPNEGO (NTLMSSP), sel SHA-512');
  ArCmd('A|N|540|84|92|84');
  ArCmd('N|4|98|3');
  ArCmd('L|100|92|G|SESSION_SETUP : NTLM NEGOTIATE');
  ArCmd('A|G|92|110|540|110');
  ArCmd('N|4|124|4');
  ArCmd('L|100|118|G|MORE_PROCESSING : NTLM CHALLENGE (d'#130'fi 8 o)');
  ArCmd('A|G|540|136|92|136');
  ArCmd('N|4|150|5');
  ArCmd('L|100|144|G|SESSION_SETUP : NTLM AUTHENTICATE (NTLMv2, MIC)');
  ArCmd('A|G|92|162|540|162');
  ArCmd('N|4|176|6');
  ArCmd('L|100|172|R|v'#130'rifie ; '#130'chec : LOGON_FAILURE, 1 s, verrouillage');
  ArCmd('T|R|534|178|546|180');
  ArCmd('N|4|202|7');
  ArCmd('L|100|196|G|SUCCESS sign'#130' (mechListMIC) : cl'#130's d'#130'riv'#130'es');
  ArCmd('A|G|540|214|92|214');
  ArCmd('N|4|228|8');
  ArCmd('L|100|222|M|TREE_CONNECT \\serveur\PARTAGE -> droit du compte');
  ArCmd('D|M|92|240|540|240');
  ArCmd('N|4|254|9');
  ArCmd('L|100|248|M|CREATE nom (chemin v'#130'rifi'#130') -> identifiant');
  ArCmd('D|M|92|266|540|266');
  ArCmd('N|4|280|10');
  ArCmd('L|100|274|O|READ / WRITE (64 Ko), QUERY_DIRECTORY, INFO');
  ArCmd('D|O|92|292|540|292');
  ArCmd('N|4|306|11');
  ArCmd('L|100|300|O|IOCTL VALIDATE_NEGOTIATE ; DFS refus'#130);
  ArCmd('D|O|92|318|540|318');
  ArCmd('N|4|332|12');
  ArCmd('L|100|326|K|CLOSE, TREE_DISCONNECT, LOGOFF');
  ArCmd('D|K|92|344|540|344');
  ArCmd('L|20|360|K|Apr'#138's 7 : chaque message est sign'#130' (ou chiffr'#130' : en-t'#136'te 0xFD SMB) ;');
  ArCmd('L|20|376|K|non sign'#130' alors que la signature est exig'#130'e : ACCESS_DENIED.');
End;

{ 3. cles }
Procedure ArPage3;
Begin
  ArCmd('H|D'#130'rivation des cl'#130's : NTLMv2 -> cl'#130' de session -> SP800-108');
  ArCmd('B|6|24|196|52|K|Mot de passe|jamais gard'#130' ni '#130'crit');
  ArCmd('B|6|90|196|67|P|Hachage NT|MD4(UTF-16) ;|ZEROSMB.USR : AES|+ sceau HMAC-SHA256');
  ArCmd('B|6|172|196|67|G|NTOWFv2|HMAC-MD5(hachage NT,|MAJ(compte)+domaine)');
  ArCmd('B|6|254|196|82|G|NTProofStr|HMAC-MD5(NTOWFv2,|d'#130'fi du serveur +|blob du client) :|compar'#130' au client');
  ArCmd('A|P|104|76|104|90');
  ArCmd('A|G|104|157|104|172');
  ArCmd('A|G|104|239|104|254');
  ArCmd('B|214|24|396|67|B|Cl'#130' de session|SessionBaseKey = HMAC-MD5(NTOWFv2, NTProofStr)|' +
        'KEY_EXCH : cl'#130' du client d'#130'chiffr'#130'e par RC4|= ExportedSessionKey (16 octets)');
  ArCmd('A|G|202|294|208|294|208|57|214|57');
  ArCmd('B|214|104|396|52|K|SMB 2.0.2 et 2.1|signature : HMAC-SHA256(cl'#130' de session)[0..15]');
  ArCmd('B|214|168|396|82|R|SMB 3.0 et 3.0.2 : SP800-108 (HMAC-SHA256)|' +
        'sign. : "SMB2AESCMAC", "SmbSign" -> AES-CMAC|chiffrement : "SMB2AESCCM", "ServerOut"|' +
        'd'#130'chiffrement : "SMB2AESCCM", "ServerIn "|AES-128-CCM (nonce 11 o)');
  ArCmd('B|214|262|396|82|M|SMB 3.1.1 : contexte = empreinte SHA-512|' +
        'pr'#130'-authentification : NEGOTIATE + SESSION_SETUP|"SMBSigningKey" -> AES-CMAC|' +
        '"SMBS2CCipherKey", "SMBC2SCipherKey"|AES-128-GCM (nonce 12 o) ou CCM');
  ArCmd('A|B|420|91|420|104');
  ArCmd('A|B|610|62|620|62|620|209|610|209');
  ArCmd('A|B|620|209|620|303|610|303');
  ArCmd('L|214|352|K|Message chiffr'#130' : en-t'#136'te 0xFD SMB (52 o), '#130'tiquette 16 o,');
  ArCmd('L|214|368|K|donn'#130'es associ'#130'es = octets 20 '#133' 51 de l''en-t'#136'te.');
End;

{ 4. partages -> dossiers }
Procedure ArPage4;
Begin
  ArCmd('H|Partages -> dossiers d''OS2-Zero : nom, contr'#147'les, droits');
  ArCmd('B|6|24|300|52|B|Nom demand'#130' par le client|\\OS2-ZERO\DOCS\Rapports\'#130't'#130'.txt');
  ArCmd('B|6|90|300|52|K|UTF-16LE -> page de codes 850|caract'#138're sans '#130'quivalent : refus'#130);
  ArCmd('B|6|156|300|112|R|Contr'#147'les (OBJECT_NAME_INVALID)|"." et ".." refus'#130's|' +
        'absolu, X:, \\ en t'#136'te : refus'#130's|* ? < > " et contr'#147'le : refus'#130's|' +
        'CON NUL AUX PRN COM1 LPT1 CLOCK$...|longueur 200 au plus');
  ArCmd('B|6|282|300|52|G|Chemin d''OS2-Zero|D:\PARTAGE\Rapports\'#130't'#130'.txt');
  ArCmd('A|B|156|76|156|90');
  ArCmd('A|K|156|142|156|156');
  ArCmd('A|R|156|268|156|282');
  ArCmd('B|320|24|306|112|T|ZEROSMB.INI|[Share DOCS]|Path=D:\PARTAGE|ReadOnly=0|Default=R|Users=jean=W,marie=N');
  ArCmd('B|320|150|306|97|N|Droit effectif (TREE_CONNECT)|jean : lecture et '#130'criture|' +
        'marie : aucun acc'#138's (ACCESS_DENIED)|autres comptes : lecture|lecture seule : au plus lecture');
  ArCmd('B|320|262|306|82|M|Sans compte|aucun partage n''est offert :|serveur non d'#130'marr'#130' ;|' +
        'SESSION_SETUP : ACCESS_DENIED|(pas d''invit'#130', pas d''anonyme)');
  ArCmd('A|T|473|136|473|150');
  ArCmd('L|6|350|K|IPC$ : tube \PIPE\srvsvc, NetShareEnumAll (niveaux 0 et 1),');
  ArCmd('L|6|366|K|NetShareGetInfo, NetServerGetInfo ; les partages sans droit sont cach'#130's.');
End;

{ 5. fils et demarrage }
Procedure ArPage5;
Begin
  ArCmd('H|Fils, d'#130'marrage avec OS/2 et fin du serveur');
  ArCmd('B|6|24|300|97|B|Fil de la fen'#136'tre (PM)|menus, bo'#140'tes, minuterie de 1 s|' +
        'jamais de travail long ici|demande : SrvStop, KickConn|(drapeaux lus par le serveur)');
  ArCmd('B|326|24|300|97|R|Fil du serveur|ServerStep : bsdselect 200 ms|' +
        'connexions 16, sessions 32,|arbres 64, ouvertures 256,|verrous 64');
  ArCmd('D|N|306|72|326|72');
  ArCmd('L|6|128|K|PM est coop'#130'ratif : chaque fil ne c'#130'de la main qu''en attente');
  ArCmd('L|6|144|K|(select, DosSleep) : les tables ne changent pas en cours de lecture.');
  ArCmd('B|6|172|300|82|G|CONFIG.SYS|RUN=C:\ZEROSMB.EXE /START|ajout'#130'e ou retir'#130'e par|' +
        'Options -> D'#130'marrer avec OS/2');
  ArCmd('B|326|172|300|82|G|/START|attend Presentation Manager|(KrnSesCtl 10), puis ouvre|' +
        'la fen'#136'tre et le serveur');
  ArCmd('A|G|306|213|326|213');
  ArCmd('B|6|270|300|82|M|Quitter|clients connect'#130's : confirmation|' +
        'SrvStop -> sockets ferm'#130'es,|port 445 lib'#130'r'#130);
  ArCmd('B|326|270|300|82|K|C:\ZEROSMB (ou D:\ZEROSMB)|ZEROSMB.INI : r'#130'glages, partages|' +
        'ZEROSMB.USR : hachages chiffr'#130's|ZEROSMB.KEY, ZEROSMB.LOG');
  ArCmd('L|6|364|K|Sans la ligne RUN=, ZeroSMB ne tourne que lanc'#130' '#133' la main.');
End;

Procedure ArPage(N : LongInt);
Begin
  Case N Of
    1 : ArPage1;
    2 : ArPage2;
    3 : ArPage3;
    4 : ArPage4;
    5 : ArPage5;
  End;
End;

Procedure ArPaint;
Var S : String;
Begin
  ArFill(0, 0, ArW, ArClientH, $CCCCCC);
  ArPage(ArCur);
  S := 'Page ' + IStr(ArCur) + ' / ' + IStr(ArPages);
  ArText(ArW - 8 - Length(S) * 8, 2, S, $404040);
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
        If Id = 1 Then
        Begin
          If ArCur > 1 Then Dec(ArCur);
          Dummy := WinInvalidateRect(H, 0, 1);
        End
        Else If Id = 2 Then
        Begin
          If ArCur < ArPages Then Inc(ArCur);
          Dummy := WinInvalidateRect(H, 0, 1);
        End
        Else ArDone := True;
      End;
    WM_CHAR :
      Begin
        Fl := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fl And $40) = 0) And ((Fl And 2) <> 0) Then
        Begin
          If (Vk = $0F) Or (Vk = $1E) Or (Vk = $08) Then ArDone := True
          Else If (Vk = $15) Or (Vk = $17) Then
          Begin
            If Vk = $15 Then Dec(ArCur) Else Inc(ArCur);
            If ArCur < 1 Then ArCur := 1;
            If ArCur > ArPages Then ArCur := ArPages;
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

{ fenetre modale des schemas, boutons Precedent / Suivant / Fermer }
Procedure ArOpen(Title : String; Owner, OwnerCl : LongInt);
Var Fl, Fw, Fh, Sw, Sh, K : LongInt; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt;
Begin
  ArCur := 1;
  Dummy := WinRegisterClass(Hab, Z('ZSMBARCH'), LongInt(@ArProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  ArClient := 0;
  ArFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ZSMBARCH'), Z2(Title), 0, 0, 0, LongInt(@ArClient));
  If ArFrame = 0 Then Exit;
  Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z('< Pr'#130'c'#130'dent'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           6, ArClientH - ArBtnY - 26, 130, 26, ArClient, HWND_TOP, 1, 0, 0);
  Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z('Suivant >'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           144, ArClientH - ArBtnY - 26, 130, 26, ArClient, HWND_TOP, 2, 0, 0);
  Dummy := WinCreateWindow(ArClient, WC_BUTTON, Z('Fermer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           ArW - 104, ArClientH - ArBtnY - 26, 98, 26, ArClient, HWND_TOP, 99, 0, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := ArW; Rc[3] := ArClientH;
  Dummy := WinCalcFrameRect(ArFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  K := MaxI(0, (Sh - Fh) Div 2);
  Fl := MaxI(0, (Sw - Fw) Div 2);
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

{ ==================================================================== }
{ Boites : clavier et messages                                          }
{ ==================================================================== }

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

Procedure DlgCancel;
Begin
  If DlgKind = 3 Then
  Begin
    DlgClose;
    OpenUsers;
  End
  Else DlgClose;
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
        If DlgKind = 7 Then PaintSec(Hps, Rc[2]);
        Dummy := WinEndPaint(Hps);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        If DlgKind = 7 Then SecClick(Mp1, Msg = WM_BUTTON1DBLCLK);
        DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR : DlgKey(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1 : OptionsOk;
            3 : AccountOk;
            4 : ShareOk;
          Else
            DlgClose;
          End;
        idCancel : DlgCancel;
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
            Begin
              If NUsers = 1 Then
                Nm := Nm + ' ?'#10'C''est le dernier compte : plus aucun partage ne sera offert'
              Else Nm := Nm + ' ?';
              If Ask('Supprimer le compte ' + Nm, 'Comptes', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              Begin
                Dummy := Ord(UserDel(SelUser));
                SessPurge;
                If NUsers = 0 Then LogMsg('Plus aucun compte : aucun partage n''est offert.');
                FillUsers;
              End;
            End;
          End;
        idRtW : ShareRightSet(RtWrite);
        idRtR : ShareRightSet(RtRead);
        idRtN : ShareRightSet(RtNone);
        idRtD : ShareRightSet(-1);
        idKick : KickSel;
        idRefresh : FillSessions;
        idSecFix : SecFixSel;
        idSecSave : SecSave;
      End;
    WM_CLOSE : DlgCancel;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure OpenLog;
Var Args : Array[0..299] Of Byte; Res : Array[0..1] Of LongInt; Fail_ : Array[0..259] Of Byte; S : String;
    K, P : LongInt;
Begin
  S := 'C:\NOTEPAD.EXE';
  P := 0;
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Inc(P);
  S := DataDir + '\ZEROSMB.LOG';
  For K := 1 To Length(S) Do
  Begin
    Args[P] := Ord(S[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Dummy := DosExecPgm(LongInt(@Fail_), 260, 1, LongInt(@Args), 0, LongInt(@Res), Z('C:\NOTEPAD.EXE'));
End;

Procedure Help;
Begin
  { chaines de 255 caracteres au plus : le texte est fait de morceaux }
  Dummy := AskL('ZeroSMB partage des dossiers d''OS2-Zero avec Windows (Explorateur : \\' + IpStr(MyIpAddr) +
    '), Linux (smbclient, mount.cifs) ou macOS, en SMB 2 et 3.'#10#10,
    '1. Comptes -> Nouveau compte (8 caract'#138'res au moins, lettres et chiffres).'#10 +
    '2. Partages -> Nouveau partage : nom, dossier, droits de chaque compte.'#10,
    '3. Serveur -> D'#130'marrer (ou ZEROSMB /START ; Options -> D'#130'marrer avec OS/2).',
    'Aide de ZeroSMB (1/2)', MB_OK Or MB_ICONINFO);
  Dummy := AskL('Sans compte, aucun partage n''est offert. Pas d''invit'#130', pas d''acc'#138's anonyme, pas de SMB1 ' +
    'ni de NTLMv1. La signature est exig'#130'e ; le chiffrement AES est permis (SMB 3).'#10#10,
    'Aide -> V'#130'rifier la s'#130'curit'#130' : points faibles et corrections.'#10,
    'Ligne de commande : ZEROSMB /? ; journal : ' + DataDir + '\ZEROSMB.LOG.', 'Aide de ZeroSMB (2/2)',
    MB_OK Or MB_ICONINFO);
End;

Procedure ShareClick(Mp1 : LongInt; Dbl : Boolean);
Var Y, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Dummy := WinQueryWindowRect(MainCl, LongInt(@Rc));
  Y := Rc[3] - 1 - ((Mp1 Shr 16) And $FFFF);
  If Y < ShRow0 + 2 Then Exit;
  K := (Y - ShRow0 - 2) Div ShRowH;
  If (K < 0) Or (K >= MinI(NShares, ShRows)) Then Exit;
  ShSel := K;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
  If Dbl Then OpenShare(ShName[K]);
End;

Var
  MainSig : LongInt;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
      { boite ou schemas ouverts : rien a redessiner (sinon PM redessine
        sans arret sous la fenetre modale) }
      If (ArFrame = 0) And (DlgFr = 0) Then
      Begin
        { redessiner seulement si l'etat affiche a change (pas de
          scintillement chaque seconde) }
        Fs := LogSeq * 7 + SessCount * 131 + OpenCount(-1) * 1031 + StatConn * 3 + StatFail * 13 + StatRefused * 17 +
              LockedCount * 19 + Ord(SrvRun) * 65537 + NShares * 257 + NUsers * 4099 + AutoCache * 11;
        If Fs <> MainSig Then
        Begin
          MainSig := Fs;
          MenuState;
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
      End;
    WM_SIZE : Dummy := WinInvalidateRect(H, 0, 0);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        ShareClick(Mp1, Msg = WM_BUTTON1DBLCLK);
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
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
              StartServer;
              If SrvMsg <> '' Then Dummy := Ask(SrvMsg, 'ZeroSMB', MB_OK Or MB_ICONWARNING);
            End;
          cmStop : StopServer;
          cmShNew : OpenShare('');
          cmShProp : If (ShSel >= 0) And (ShSel < NShares) Then OpenShare(ShName[ShSel]);
          cmShDel :
            If (ShSel >= 0) And (ShSel < NShares) Then
              If Ask('Retirer le partage ' + ShName[ShSel] + ' ? (le dossier ' + ShPath[ShSel] + ' reste)',
                     'Partages', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              Begin
                Dummy := Ord(ShareDel(ShName[ShSel]));
                If ShSel >= NShares Then ShSel := NShares - 1;
              End;
          cmUsNew : OpenAccount('');
          cmUsEdit, cmUsDel : OpenUsers;
          cmSess : OpenSessions;
          cmKickAll :
            If Ask('D'#130'connecter tous les clients ?', 'Sessions', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
              For Fs := 0 To MaxConn - 1 Do If Cn[Fs].Used Then KickConn[Fs] := True;
          cmOpts : OpenOptions;
          cmAuto :
            Begin
              If Not SetAutoStart(AutoCache <> 1) Then
                Dummy := Ask('Impossible de modifier ' + CfgSysPath + '.', 'Options', MB_OK Or MB_ICONERROR);
              AutoCache := Ord(AutoStartOn);
            End;
          cmLog : OpenLog;
          cmHelp : Help;
          cmArch : ArOpen('Architecture de ZeroSMB', MainFr, MainCl);
          cmSec : OpenSecurity;
          cmAbout :
            Dummy := Ask('ZeroSMB ' + AppVer + ' - serveur de fichiers SMB2/SMB3 d''OS2-Zero.'#10 +
              'Dialectes 2.0.2 '#133' 3.1.1, NTLMv2, signature HMAC-SHA256 / AES-CMAC, chiffrement AES-128-CCM / GCM.'#10 +
              #144'crit en Pascal (OS2PC), sans biblioth'#138'que externe.', 'A propos de ZeroSMB', MB_OK Or MB_ICONINFO);
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If SrvRun And (ConnCount > 0) Then
          If Ask(IStr(ConnCount) + ' client(s) connect'#130'(s), ' + IStr(OpenCount(-1)) + ' fichier(s) ouvert(s).'#10 +
                 'Arr'#136'ter le serveur et quitter ?', 'ZeroSMB', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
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
  Dummy := WinRegisterClass(Hab, Z('ZeroSmbMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('ZeroSmbDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; ArFrame := 0; ShSel := 0; SecSel := -1;
  AutoCache := Ord(AutoStartOn);
  MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('ZeroSmbMain'), Z2('ZeroSMB'), 0, 0, 0,
                               LongInt(@MainCl));
  If MainFr = 0 Then Exit;
  MStart;
  MSubBegin(300, '~Serveur');
  MAdd(cmStart, '~D'#130'marrer');
  MAdd(cmStop, '~Arr'#136'ter');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Partages');
  MAdd(cmShNew, '~Nouveau partage...');
  MAdd(cmShProp, '~Propri'#130't'#130's...');
  MAdd(cmShDel, '~Supprimer');
  MSubEnd;
  MSubBegin(302, '~Comptes');
  MAdd(cmUsNew, '~Nouveau compte...');
  MAdd(cmUsEdit, '~Modifier...');
  MAdd(cmUsDel, '~Supprimer...');
  MSubEnd;
  MSubBegin(303, 'S~essions');
  MAdd(cmSess, '~Clients connect'#130's...');
  MAdd(cmKickAll, '~D'#130'connecter tous les clients');
  MSubEnd;
  MSubBegin(304, '~Options');
  MAdd(cmOpts, '~Param'#138'tres...');
  MAdd(cmAuto, '~D'#130'marrer avec OS/2 (CONFIG.SYS)');
  MAdd(0, '');
  MAdd(cmLog, 'Afficher le ~journal');
  MSubEnd;
  MSubBegin(305, '~Aide');
  MAdd(cmHelp, '~Aide de ZeroSMB'#9'F1');
  MAdd(cmArch, 'A~rchitecture...');
  MAdd(cmSec, '~V'#130'rifier la s'#130'curit'#130'...');
  MAdd(0, '');
  MAdd(cmAbout, 'A ~propos de ZeroSMB');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(632, CX); H := MinI(420, CY - 60);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  { /MIN (ligne RUN= de CONFIG.SYS) : placer d'abord la fenetre a sa vraie
    taille (PMWIN retient cette position pour Restaurer), puis la reduire ;
    reduite dans le meme appel, elle n'avait pas de taille et disparaissait
    a Restaurer }
  If OptMin Then Fl := SWP_SIZE Or SWP_MOVE
  Else Fl := SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE;
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], Fl);
  If OptMin Then Dummy := WinSetWindowPos(MainFr, HWND_TOP, 0, 0, 0, 0, SWP_MINIMIZE Or SWP_SHOW);
  Dummy := WinStartTimer(Hab, MainCl, 1, 1000);
  If NUsers = 0 Then LogMsg('Aucun compte : aucun partage n''est offert (Comptes -> Nouveau compte).');
  If OptStart Then StartServer;
  MenuState;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  StopServer;
End;

{ lance par CONFIG.SYS (RUN=) : attendre Presentation Manager et le bureau }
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

BEGIN
  CoreInit;
  ParseArgs;
  If OptQuit Then Halt(ExitCode_);
  If OptStart Then WaitDesktop;
  RunWindow;
END.
{$ENDIF}
{ ==================================================================== }
{ Programme principal sous Linux (essais du moteur, sans fenetre)       }
{ ==================================================================== }

{$IFNDEF OS2PC}
Var
  Msg_ : String;
Begin
  CoreInit;
  ParseArgs;
  If OptQuit Then Halt(ExitCode_);
  Msg_ := SrvOpen;
  If Msg_ <> '' Then
  Begin
    Say('ZeroSMB : ' + Msg_);
    Halt(1);
  End;
  While Not SrvStop Do ServerStep(200);
  SrvClose;
End.
{$ENDIF}
