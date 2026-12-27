{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2 ; Free Pascal 3.2 (-Mtp) pour les essais)
  @description: VCSMIG - Migration de VCS : migre un depot GitHub, GitLab,
                du Serveur Git d'OS2-Zero, Git, SVN, Mercurial ou CVS vers
                Git, SVN ou le Serveur Git d'OS2-Zero, fichiers et
                historique (auteurs, dates, messages, branches, etiquettes).
}

Program VcsMig;

{$R-,S-,I-}

{ Compilation : OS2PC VCSMIG.PAS VCSMIG.EXE
                (essais sous Linux : fpc -Mtp -O1 -ovcsmig VCSMIG.PAS)

  Migration de VCS (dossier Outils reseau du bureau). Le programme copie
  un depot d'un gestionnaire de versions vers un autre, avec les fichiers
  ET l'historique : chaque revision de la source devient une revision de
  la destination (auteur, date, message), avec les branches et les
  etiquettes. Tout le code est ici, sans unite partagee : objets et packs
  de git (SHA-1, zlib, deltas, index v2), protocole "smart HTTP" et git://
  de git (fetch et push), client svn:// (ra_svn) avec l'editeur de commit
  de Subversion (svndiff0), lecture des revlogs de Mercurial (zlib et
  zstd, deltas bdiff) et des fichiers RCS ,v de CVS.

    VCSMIG                fenetre de PM a deux panneaux : la source a
                          gauche, la destination a droite ;
    VCSMIG PROJET.VCM     la meme fenetre, projet ouvert ;
    VCSMIG /SRC:type:adresse /DST:type:adresse [options]
                          migration sans fenetre (journal sur la sortie
                          standard ; /TEST : aussi sur COM1) ;
    VCSMIG /?             liste des options.

  Types : github, gitlab, os2git (Serveur Git d'OS2-Zero), git, svn, hg,
  cvs. Exemples :
    VCSMIG /SRC:git:C:\DEP1 /DST:git:C:\DEP2 /TEST
    VCSMIG /SRC:svn:svn://hote/depot /DST:os2git:projet /AUTHORS:AUTEURS.TXT
    VCSMIG /SRC:hg:C:\VCSMIG\HGDEMO /DST:svn:svn://hote/vide

  Le pivot
  --------
  Toute source est d'abord convertie en un magasin d'objets de git, le
  "pivot" : si la destination est un dossier git, le pivot est ce depot
  lui-meme ; sinon c'est le depot nu <travail>\PIVOT.git. Les objets
  produits sont gardes dans un pack en memoire (Pend) vide dans un vrai
  pack v2 + index (IndexPack) tous les 24 Mo et a la fin ; PendRead permet
  de relire un objet encore en memoire. La destination est ensuite servie
  a partir du pivot :
    - git local : copie des objets (CopyObjects), references dans
      packed-refs (les noms 8.3 du FAT mettraient les fichiers de refs en
      majuscules), copie de travail extraite (Checkout, index DIRC v2) ;
    - git distant ou Serveur Git d'OS2-Zero par http(s) ou git:// :
      envoi (receive-pack) d'un pack fait par Enumerate/MakePack ;
    - Serveur Git d'OS2-Zero designe par un simple nom : C:\GIT\nom.git
      (ROOT= de GITSRV.CFG), cree au besoin ;
    - SVN : une revision SVN par commit git de la branche principale
      (premier parent), dans trunk ; les autres branches deviennent des
      copies dans branches/NOM, les etiquettes des copies dans tags/NOM.
      L'auteur et la date d'origine sont poses par change-rev-prop quand
      le depot a un crochet pre-revprop-change, sinon ils sont ecrits au
      debut du message.

  Les sources
  -----------
    - GitHub, GitLab, git distant, Serveur Git d'OS2-Zero : upload-pack
      par smart HTTP (TLS32.DLL pour https) ou git:// dans
      <travail>\SOURCE.git, puis copie des objets ;
    - git local : lu sur place ;
    - SVN : svn log, puis pour chaque revision les chemins changes
      (get-file, get-dir) ; trunk -> branche principale, branches/X ->
      branche X, tags/X -> etiquette annotee X ; une copie de dossier
      reprend l'arbre de la revision d'origine (RevTree) ;
    - Mercurial : changelog, manifeste et filelogs (revlog v1, entrees de
      64 octets, donnees en ligne ou non, generaldelta), noms encodes du
      dossier store (fncache, dotencode), branches nommees -> branches,
      signets -> branches, .hgtags -> etiquettes ; les deux parents d'une
      fusion sont gardes ;
    - CVS : fichiers ,v du module (et Attic) ; le tronc se reconstruit
      par les deltas inverses, la branche du fournisseur (1.1.1.x) par
      les deltas directs ; les revisions sont regroupees en modifications
      par commitid, sinon par auteur et message identiques a moins de
      5 minutes d'intervalle ; une etiquette pointe sur la modification
      dont l'arbre est exactement celui de l'etiquette, sinon sur un
      commit "Etiquette CVS NOM" fait pour elle.

  Correspondance des auteurs : fichier ou boite "cle = Nom <courriel>"
  (identifiant SVN ou CVS, nom ou courriel git ou Mercurial) ; pour une
  destination git, les commits et les etiquettes deja faits sont reecrits
  (RewriteRefs) ; la signature gpgsig, devenue fausse, est retiree.

  Les fils et le verrou : la fenetre (fil 1) et la migration (fil cree
  par DosCreateThread) partagent les temporaires de chaines d'OS2PC. Un
  semaphore d'exclusion (BigLock) est tenu par le fil de migration, qui
  le rend dans ses pauses (Breathe, DosSleep toutes les 30 ms) et pendant
  les appels reseau bloquants ; les procedures de fenetre le prennent
  pour chaque message. Le bureau reste ainsi libre pendant une longue
  migration ; Migration -> Arreter met MigStop a vrai.

  Les mots de passe et jetons ne restent qu'en memoire : ni le projet
  (.VCM), ni le journal (VCSMIG.LOG) ne les contiennent ; sans mot de
  passe, les variables GITHUB_TOKEN, GITLAB_TOKEN, GIT_USERNAME et
  GIT_PASSWORD sont essayees.

  Limites : SVN seulement par svn:// (pas de http(s) WebDAV) ; Mercurial
  et CVS seulement en dossier local (les branches de CVS autres que celle
  du fournisseur ne sont pas migrees ; les noms tres longs "hashes" du
  store de Mercurial ne sont pas lus) ; une fusion git devient une
  revision lineaire dans SVN ; les liens symboliques sont gardes dans
  git et dans SVN (svn:special) mais pas crees sur le disque. Les depots
  CVS et Mercurial a migrer peuvent aussi etre crees avec les commandes
  cvs et hg d'OS2-Zero. }

{$IFDEF FPC}
{$IFNDEF OS2PC}
Uses Dos, BaseUnix, Unix, Sockets, NetDB;
{$ENDIF}
{$ENDIF}

Const
  AppVer = '1.0';
  Crlf = #13#10;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TOid = Array[0..19] Of Byte;         { empreinte SHA-1 d'un objet de git }
  TLongs = Array[0..$0FFFFFFF] Of LongInt;
  PLongs = ^TLongs;
  TB4 = Array[0..3] Of Byte;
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
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
Function Sock_Init : LongInt; External 'TCPIP32' Name 'sock_init';
Function SockSocket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function SockConnect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function SockShutdown(S, How : LongInt) : LongInt; External 'TCPIP32' Name 'shutdown';
Function SockGetHost(N : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function SockInetAddr(N : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function SockSend(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function SockRecv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SockClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockIoctl(S, C, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'ioctl';
Function SockSelect(N, R, W, E, T : LongInt) : LongInt; External 'TCPIP32' Name 'bsdselect';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function SockHostId : LongInt; External 'TCPIP32' Name 'gethostid';

Type
  TZPath = Array[0..299] Of Byte;

{ chemin ASCIIZ dans un tampon de l'appelant (sur sa pile) : les deux
  fils du programme (fenetre et migration) peuvent ouvrir des fichiers en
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

{ verrou du programme : les chaines temporaires du runtime d'OS2PC
  (concatenations) sont communes aux deux fils (fenetre et migration).
  Le fil de migration garde le verrou et ne le rend que pendant ses
  pauses (Breathe) et ses appels bloquants (reseau) ; la fenetre le
  prend pour chaque message (MainProc, DlgProc). Le semaphore d'OS/2 est
  recursif pour le fil qui le tient. }
Var
  LockSem : LongInt;
  LockOn : Boolean;

Procedure BigLock;
Begin
  {$IFDEF OS2PC}
  If LockOn Then Dummy := DosRequestMutexSem(LockSem, -1);
  {$ENDIF}
End;

Procedure BigUnlock;
Begin
  {$IFDEF OS2PC}
  If LockOn Then Dummy := DosReleaseMutexSem(LockSem);
  {$ENDIF}
End;

{ le travail long (zlib, SHA-1, deltas) cede le processeur au bureau
  toutes les 30 ms : le noyau ne preempte pas un programme de PM }
Var
  BrWork, BrTick : LongInt;
  InWorker : Boolean;                  { vrai dans le fil de migration }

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
    If InWorker Then
    Begin
      BigUnlock;
      Dummy := DosSleep(1);
      BigLock;
    End
    Else Dummy := DosSleep(0);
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

Function PosOf(Const Sub, S : String) : LongInt;
Begin
  PosOf := Pos(Sub, S);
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

{ --- connexions sortantes (client) : TCP et TLS (https sous OS2-Zero) ---
  Une seule connexion a la fois (NSock) : la migration lit la source,
  puis ecrit dans la destination. TLS32.DLL ne garde qu'une session
  (poignee 1). Les appels bloquants se font verrou rendu (BigUnlock). }

Var
  NSock : LongInt;                     { socket ouverte, -1 sinon }
  NTls : Boolean;                      { session TLS sur NSock }
  NetErr : String;                     { derniere erreur reseau }
  MigStop : Boolean;                   { Migration -> Arreter }
  NetRx : Array[0..32767] Of Byte;     { octets recus (NetRecv) }
  NetRxN, NetRxP : LongInt;

{$IFDEF OS2PC}
Function MemL(A : LongInt) : LongInt;
Var P : PLongs;
Begin
  P := Pointer(A);
  MemL := P^[0];
End;
{$ENDIF}

{ adresse IPv4 de Host (ordre du reseau, premier octet en A[0]) }
Function PResolve(Host : String; Var A : TB4) : Boolean;
{$IFDEF OS2PC}
Var Ip, H : LongInt; Zb : TZPath;
Begin
  PResolve := False;
  Ip := SockInetAddr(ZP(Host, Zb));
  If (Ip = -1) Or (Ip = 0) Then
  Begin
    BigUnlock;
    H := SockGetHost(ZP(Host, Zb));
    BigLock;
    If H = 0 Then Exit;
    { hostent d'OS/2 : h_addr_list en +16 }
    Ip := MemL(MemL(MemL(H + 16)));
  End;
  A[0] := Ip And 255; A[1] := (Ip Shr 8) And 255; A[2] := (Ip Shr 16) And 255; A[3] := (Ip Shr 24) And 255;
  PResolve := True;
End;
{$ELSE}
Var H : THostEntry; Ad : in_addr; V : LongInt;
Begin
  PResolve := False;
  If LowStr(Host) = 'localhost' Then Host := '127.0.0.1';
  Ad := StrToHostAddr(Host);
  V := LongInt(Ad.s_addr);
  If V = 0 Then
  Begin
    If GetHostByName(Host, H) Or ResolveHostByName(Host, H) Then V := LongInt(H.Addr.s_addr)
    Else Exit;
  End;
  A[0] := (V Shr 24) And 255; A[1] := (V Shr 16) And 255; A[2] := (V Shr 8) And 255; A[3] := V And 255;
  PResolve := True;
End;
{$ENDIF}

{ attendre qu'une socket soit lisible (Ms : delai) }
Function PWaitRd(S, Ms : LongInt) : Boolean;
Var M : Array[0..31] Of LongInt; K : LongInt;
{$IFDEF OS2PC}
    Tv : Array[0..1] Of LongInt;
{$ELSE}
    Tv : TTimeVal;
{$ENDIF}
Begin
  PWaitRd := False;
  If (S < 0) Or (S >= 1024) Then Exit;
  For K := 0 To 31 Do M[K] := 0;
  M[S Shr 5] := 1 Shl (S And 31);
  BigUnlock;
  {$IFDEF OS2PC}
  Tv[0] := Ms Div 1000; Tv[1] := (Ms Mod 1000) * 1000;
  K := SockSelect(S + 1, LongInt(@M), 0, 0, LongInt(@Tv));
  {$ELSE}
  Tv.tv_sec := Ms Div 1000; Tv.tv_usec := (Ms Mod 1000) * 1000;
  K := fpSelect(S + 1, @M, Nil, Nil, @Tv);
  {$ENDIF}
  BigLock;
  PWaitRd := K > 0;
End;

Procedure NetClose;
Begin
  If NSock < 0 Then Exit;
  {$IFDEF OS2PC}
  If NTls Then Dummy := TlsClose(1);
  Dummy := SockShutdown(NSock, 2);
  Dummy := SockClose(NSock);
  {$ELSE}
  fpShutdown(NSock, 2);
  fpClose(NSock);
  {$ENDIF}
  NSock := -1; NTls := False;
  NetRxN := 0; NetRxP := 0;
End;

{ ouvre une connexion TCP (Tls : puis TLS, https) vers Host:Port }
Function NetOpen(Host : String; Port : LongInt; Tls : Boolean) : Boolean;
Var Ad : TB4; S, R, K : LongInt;
{$IFDEF OS2PC}
    A : Array[0..15] Of Byte; Zb : TZPath; Eb : Array[0..255] Of Byte;
{$ELSE}
    A : TInetSockAddr;
{$ENDIF}
Begin
  NetOpen := False;
  NetClose;
  NetRxN := 0; NetRxP := 0;
  If Not PResolve(Host, Ad) Then
  Begin
    NetErr := 'ordinateur introuvable : ' + Host;
    Exit;
  End;
  {$IFDEF OS2PC}
  S := SockSocket(2, 1, 6);
  If S < 0 Then
  Begin
    NetErr := 'impossible de cr'#130'er un socket (TCP/IP absent ?)';
    Exit;
  End;
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  For K := 0 To 3 Do A[4 + K] := Ad[K];
  BigUnlock;
  R := SockConnect(S, LongInt(@A), 16);
  BigLock;
  If R <> 0 Then
  Begin
    NetErr := 'connexion refus'#130'e : ' + Host + ':' + IStr(Port);
    Dummy := SockClose(S);
    Exit;
  End;
  NSock := S; NTls := False;
  If Tls Then
  Begin
    BigUnlock;
    R := TlsOpen(S, ZP(Host, Zb));
    BigLock;
    If R <> 1 Then
    Begin
      Eb[0] := 0;
      Dummy := TlsError(LongInt(@Eb), 250);
      NetErr := 'connexion s'#130'curis'#130'e impossible avec ' + Host + ' (TLS : ' + GetZStr(@Eb) + ')';
      NetClose;
      Exit;
    End;
    NTls := True;
  End;
  {$ELSE}
  If Tls Then
  Begin
    NetErr := 'https n''est pas offert dans l''essai Linux (TLS32.DLL : OS2-Zero seulement)';
    Exit;
  End;
  S := fpSocket(AF_INET, SOCK_STREAM, 0);
  If S < 0 Then
  Begin
    NetErr := 'impossible de cr'#130'er un socket';
    Exit;
  End;
  FillChar(A, SizeOf(A), 0);
  A.sin_family := AF_INET; A.sin_port := htons(Port);
  A.sin_addr.s_addr := LongWord((Ad[0] Shl 24) Or (Ad[1] Shl 16) Or (Ad[2] Shl 8) Or Ad[3]);
  A.sin_addr := HostToNet(A.sin_addr);
  If fpConnect(S, @A, SizeOf(A)) <> 0 Then
  Begin
    NetErr := 'connexion refus'#130'e : ' + Host + ':' + IStr(Port);
    fpClose(S);
    Exit;
  End;
  R := 0; K := 0;
  NSock := S; NTls := False;
  {$ENDIF}
  NetOpen := True;
End;

{ envoie N octets ; faux si la connexion est perdue }
Function NetSend(P : PBytes; N : LongInt) : Boolean;
Var K, R, L : LongInt;
Begin
  NetSend := False;
  K := 0;
  While K < N Do
  Begin
    If (NSock < 0) Or MigStop Then Exit;
    L := MinI(N - K, 16384);
    BigUnlock;
    {$IFDEF OS2PC}
    If NTls Then R := TlsSend(1, LongInt(@P^[K]), L)
    Else R := SockSend(NSock, LongInt(@P^[K]), L, 0);
    {$ELSE}
    R := fpSend(NSock, @P^[K], L, MSG_NOSIGNAL);
    {$ENDIF}
    BigLock;
    If R <= 0 Then
    Begin
      NetErr := 'connexion perdue (envoi)';
      Exit;
    End;
    K := K + R;
    Breathe(R);
  End;
  NetSend := True;
End;

Function NetSendStr(S : String) : Boolean;
Begin
  If S = '' Then NetSendStr := True Else NetSendStr := NetSend(@S[1], Length(S));
End;

{ recoit dans NetRx : > 0 octets, 0 fin de connexion, -1 erreur ou arret }
Function NetRecvRaw : LongInt;
Var R : LongInt;
Begin
  NetRecvRaw := -1;
  If NSock < 0 Then Exit;
  Repeat
    If MigStop Then
    Begin
      NetErr := 'op'#130'ration arr'#136't'#130'e';
      Exit;
    End;
    {$IFDEF OS2PC}
    If NTls Then
    Begin
      BigUnlock;
      R := TlsRecv(1, LongInt(@NetRx), SizeOf(NetRx));
      BigLock;
      NetRecvRaw := R;
      Exit;
    End;
    {$ENDIF}
    If PWaitRd(NSock, 250) Then
    Begin
      BigUnlock;
      {$IFDEF OS2PC}
      R := SockRecv(NSock, LongInt(@NetRx), SizeOf(NetRx), 0);
      {$ELSE}
      R := fpRecv(NSock, @NetRx, SizeOf(NetRx), 0);
      {$ENDIF}
      BigLock;
      If R < 0 Then NetErr := 'connexion perdue (r'#130'ception)';
      NetRecvRaw := R;
      Exit;
    End;
  Until False;
End;

{ octet suivant du flux (-1 a la fin) }
Function NetByte : LongInt;
Begin
  If NetRxP >= NetRxN Then
  Begin
    NetRxN := NetRecvRaw;
    NetRxP := 0;
    If NetRxN <= 0 Then
    Begin
      NetRxN := 0;
      NetByte := -1;
      Exit;
    End;
  End;
  NetByte := NetRx[NetRxP];
  Inc(NetRxP);
End;

{ --- chaines ASCIIZ, base64, UTF-8 et page 850, dates, URL --- }

Function GetZStr(P : PBytes) : String;
Var S : String; K : LongInt;
Begin
  S := ''; K := 0;
  While (P^[K] <> 0) And (K < 255) Do
  Begin
    S := S + Chr(P^[K]);
    Inc(K);
  End;
  GetZStr := S;
End;

Const
  B64Chars : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

Function B64Enc(S : String) : String;
Var K, V, N : LongInt; O : String;
Begin
  O := ''; K := 1;
  While K <= Length(S) Do
  Begin
    N := MinI(3, Length(S) - K + 1);
    V := Ord(S[K]) Shl 16;
    If N > 1 Then V := V Or (Ord(S[K + 1]) Shl 8);
    If N > 2 Then V := V Or Ord(S[K + 2]);
    O := O + B64Chars[((V Shr 18) And 63) + 1] + B64Chars[((V Shr 12) And 63) + 1];
    If N > 1 Then O := O + B64Chars[((V Shr 6) And 63) + 1] Else O := O + '=';
    If N > 2 Then O := O + B64Chars[(V And 63) + 1] Else O := O + '=';
    K := K + 3;
  End;
  B64Enc := O;
End;

Const
  Cp850U : Array[128..255] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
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

{ texte UTF-8 -> page de code 850 (affichage, noms de fichiers d'OS2-Zero) }
Function U8ToCp(S : String) : String;
Var O : String; K, C, U, N, J : LongInt;
Begin
  O := ''; K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then
    Begin
      O := O + S[K]; Inc(K);
    End
    Else
    Begin
      If (C And $E0) = $C0 Then Begin U := C And $1F; N := 1; End
      Else If (C And $F0) = $E0 Then Begin U := C And $0F; N := 2; End
      Else If (C And $F8) = $F0 Then Begin U := C And 7; N := 3; End
      Else Begin U := -1; N := 0; End;
      Inc(K);
      While (N > 0) And (K <= Length(S)) And ((Ord(S[K]) And $C0) = $80) Do
      Begin
        U := (U Shl 6) Or (Ord(S[K]) And $3F);
        Inc(K); Dec(N);
      End;
      C := Ord('?');
      For J := 128 To 255 Do If Cp850U[J] = U Then C := J;
      O := O + Chr(C);
    End;
  End;
  U8ToCp := O;
End;

{ page de code 850 -> UTF-8 }
Function CpToU8(S : String) : String;
Var O : String; K, U : LongInt;
Begin
  O := '';
  For K := 1 To Length(S) Do
    If Ord(S[K]) < 128 Then O := O + S[K]
    Else
    Begin
      U := Cp850U[Ord(S[K])];
      If U < $800 Then O := O + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else O := O + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  CpToU8 := O;
End;

{ nom de fichier UTF-8 (depot) -> nom sur le disque, et inversement }
Function DiskName(S : String) : String;
Begin
  {$IFDEF OS2PC}
  DiskName := U8ToCp(S);
  {$ELSE}
  DiskName := S;
  {$ENDIF}
End;

Function FromDisk(S : String) : String;
Begin
  {$IFDEF OS2PC}
  FromDisk := CpToU8(S);
  {$ELSE}
  FromDisk := S;
  {$ENDIF}
End;

Function StartsWith(Const S, P : String) : Boolean;
Begin
  StartsWith := (Length(S) >= Length(P)) And (Copy(S, 1, Length(P)) = P);
End;

Function EndsWith(Const S, P : String) : Boolean;
Begin
  EndsWith := (Length(S) >= Length(P)) And (Copy(S, Length(S) - Length(P) + 1, Length(P)) = P);
End;

Function ReplChar(S : String; A, B : Char) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do If S[K] = A Then S[K] := B;
  ReplChar := S;
End;

{ partie de S avant le premier separateur C (S garde la suite) }
Function CutField(Var S : String; C : Char) : String;
Var K : LongInt;
Begin
  K := Pos(C, S);
  If K = 0 Then
  Begin
    CutField := S; S := '';
  End
  Else
  Begin
    CutField := Copy(S, 1, K - 1);
    Delete(S, 1, K);
  End;
End;

{ --- dates : temps Unix (UTC) <-> civil --- }

Procedure CivilOf(T : LongInt; Var Y, Mo, D, H, Mi, S : LongInt);
Var Days, Z, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Days := T Div 86400;
  S := T Mod 86400;
  If S < 0 Then
  Begin
    S := S + 86400; Dec(Days);
  End;
  H := S Div 3600; Mi := (S Div 60) Mod 60; S := S Mod 60;
  Z := Days + 719468;
  If Z >= 0 Then Era := Z Div 146097 Else Era := (Z - 146096) Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then Mo := Mp + 3 Else Mo := Mp - 9;
  If Mo <= 2 Then Inc(Y);
End;

{ 2026-12-27T10:00:00.000000Z (svn:date) }
Function UnixToIso(T : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  CivilOf(T, Y, Mo, D, H, Mi, S);
  UnixToIso := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + 'T' + Pad2(H) + ':' + Pad2(Mi) + ':' + Pad2(S) + '.000000Z';
End;

{ AAAA-MM-JJ HH:MM (affichage, heure du fuseau Tz en minutes) }
Function DateShort(T, Tz : LongInt) : String;
Var Y, Mo, D, H, Mi, S : LongInt;
Begin
  CivilOf(T + Tz * 60, Y, Mo, D, H, Mi, S);
  DateShort := IStr(Y) + '-' + Pad2(Mo) + '-' + Pad2(D) + ' ' + Pad2(H) + ':' + Pad2(Mi);
End;

{ 2026-12-27T10:00:00.123Z, 2026-12-27 10:00:00 +0100 -> temps Unix UTC }
Function IsoToUnix(S : String) : LongInt;
Var Y, Mo, D, H, Mi, Sc, K, Tz, Sg : LongInt;
Begin
  Y := SVal(Copy(S, 1, 4), 1970); Mo := SVal(Copy(S, 6, 2), 1); D := SVal(Copy(S, 9, 2), 1);
  H := SVal(Copy(S, 12, 2), 0); Mi := SVal(Copy(S, 15, 2), 0); Sc := SVal(Copy(S, 18, 2), 0);
  Tz := 0;
  K := 20;
  While (K <= Length(S)) And (S[K] In ['0'..'9', '.', ' ']) Do Inc(K);
  If (K <= Length(S)) And (S[K] In ['+', '-']) Then
  Begin
    If S[K] = '-' Then Sg := -1 Else Sg := 1;
    Tz := Sg * (SVal(Copy(S, K + 1, 2), 0) * 60 + SVal(Copy(S, K + 3, 2), 0));
    If (K + 3 <= Length(S)) And (S[K + 3] = ':') Then
      Tz := Sg * (SVal(Copy(S, K + 1, 2), 0) * 60 + SVal(Copy(S, K + 4, 2), 0));
  End;
  IsoToUnix := UnixTime(Y, Mo, D, H, Mi, Sc) - Tz * 60;
End;

{ fuseau de git : minutes -> +0100 ; +0100 -> minutes }
Function TzStr(M : LongInt) : String;
Var S : String;
Begin
  If M < 0 Then
  Begin
    S := '-'; M := -M;
  End
  Else S := '+';
  TzStr := S + Pad2(M Div 60) + Pad2(M Mod 60);
End;

Function TzVal(S : String) : LongInt;
Var V : LongInt;
Begin
  If Length(S) < 5 Then
  Begin
    TzVal := 0; Exit;
  End;
  V := SVal(Copy(S, 2, 2), 0) * 60 + SVal(Copy(S, 4, 2), 0);
  If S[1] = '-' Then V := -V;
  TzVal := V;
End;

{ --- URL --- }

Type
  TUrl = Record
    Scheme : String[12];
    User, Pass : String[80];
    Host : String[80];
    Port : LongInt;
    Path : String;                     { /chemin (encode) }
  End;

Function UrlSplit(S : String; Var U : TUrl) : Boolean;
Var K : LongInt; A : String;
Begin
  UrlSplit := False;
  U.Scheme := ''; U.User := ''; U.Pass := ''; U.Host := ''; U.Port := 0; U.Path := '/';
  K := Pos('://', S);
  If K < 2 Then Exit;
  U.Scheme := LowStr(Copy(S, 1, K - 1));
  Delete(S, 1, K + 2);
  K := Pos('/', S);
  If K = 0 Then
  Begin
    A := S; S := '/';
  End
  Else
  Begin
    A := Copy(S, 1, K - 1);
    S := Copy(S, K, 255);
  End;
  K := Pos('@', A);
  If K > 0 Then
  Begin
    U.User := Copy(A, 1, K - 1);
    Delete(A, 1, K);
    K := Pos(':', U.User);
    If K > 0 Then
    Begin
      U.Pass := Copy(U.User, K + 1, 80);
      U.User := Copy(U.User, 1, K - 1);
    End;
  End;
  K := Pos(':', A);
  If K > 0 Then
  Begin
    U.Port := SVal(Copy(A, K + 1, 6), 0);
    A := Copy(A, 1, K - 1);
  End;
  U.Host := A;
  If U.Port = 0 Then
  Begin
    If U.Scheme = 'https' Then U.Port := 443
    Else If U.Scheme = 'http' Then U.Port := 80
    Else If U.Scheme = 'svn' Then U.Port := 3690
    Else If U.Scheme = 'git' Then U.Port := 9418;
  End;
  U.Path := S;
  UrlSplit := U.Host <> '';
End;

{ encode un chemin pour une URL (garde les /) }
Function UrlEnc(S : String) : String;
Var O : String; K : LongInt; C : Char;
Begin
  O := '';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If (C In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~', '/']) Then O := O + C
    Else O := O + '%' + UpStr(HexB(Ord(C)));
  End;
  UrlEnc := O;
End;

Function UrlDec(S : String) : String;
Var O : String; K : LongInt;
Begin
  O := ''; K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) And (HexVal(S[K + 1]) >= 0) And (HexVal(S[K + 2]) >= 0) Then
    Begin
      O := O + Chr(HexVal(S[K + 1]) * 16 + HexVal(S[K + 2]));
      K := K + 3;
    End
    Else
    Begin
      O := O + S[K];
      Inc(K);
    End;
  End;
  UrlDec := O;
End;

{ texte d'un tampon (au plus 255 octets) }
Function BufStrAt(Var B : TBuf; Ofs, N : LongInt) : String;
Var S : String;
Begin
  If Ofs + N > B.N Then N := B.N - Ofs;
  If N > 255 Then N := 255;
  If N < 0 Then N := 0;
  If N > 0 Then Move(B.P^[Ofs], S[1], N);
  S[0] := Chr(N);
  BufStrAt := S;
End;

Procedure BufCopy(Var D, S : TBuf);
Begin
  D.N := 0;
  BufMem(D, S.P, S.N);
End;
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


{ --- MD5 (empreintes de svn : close-file, authentification CRAM-MD5) --- }

Type
  TMd5 = Record
    H : Array[0..3] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TB16 = Array[0..15] Of Byte;

Const
  Md5S : Array[0..63] Of LongInt = (7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    4, 11, 16, 23, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21);

Var
  Md5K : Array[0..63] Of LongInt;
  Md5Ready : Boolean;

{ constantes K[i] = partie entiere de abs(sin(i+1)) * 2^32 (RFC 1321) }
Procedure Md5Init(Var C : TMd5);
Const KT : Array[0..63] Of LongInt = (
  LongInt($d76aa478), LongInt($e8c7b756), LongInt($242070db), LongInt($c1bdceee), LongInt($f57c0faf), LongInt($4787c62a),
  LongInt($a8304613), LongInt($fd469501), LongInt($698098d8), LongInt($8b44f7af), LongInt($ffff5bb1), LongInt($895cd7be),
  LongInt($6b901122), LongInt($fd987193), LongInt($a679438e), LongInt($49b40821), LongInt($f61e2562), LongInt($c040b340),
  LongInt($265e5a51), LongInt($e9b6c7aa), LongInt($d62f105d), LongInt($02441453), LongInt($d8a1e681), LongInt($e7d3fbc8),
  LongInt($21e1cde6), LongInt($c33707d6), LongInt($f4d50d87), LongInt($455a14ed), LongInt($a9e3e905), LongInt($fcefa3f8),
  LongInt($676f02d9), LongInt($8d2a4c8a), LongInt($fffa3942), LongInt($8771f681), LongInt($6d9d6122), LongInt($fde5380c),
  LongInt($a4beea44), LongInt($4bdecfa9), LongInt($f6bb4b60), LongInt($bebfbc70), LongInt($289b7ec6), LongInt($eaa127fa),
  LongInt($d4ef3085), LongInt($04881d05), LongInt($d9d4d039), LongInt($e6db99e5), LongInt($1fa27cf8), LongInt($c4ac5665),
  LongInt($f4292244), LongInt($432aff97), LongInt($ab9423a7), LongInt($fc93a039), LongInt($655b59c3), LongInt($8f0ccc92),
  LongInt($ffeff47d), LongInt($85845dd1), LongInt($6fa87e4f), LongInt($fe2ce6e0), LongInt($a3014314), LongInt($4e0811a1),
  LongInt($f7537e82), LongInt($bd3af235), LongInt($2ad7d2bb), LongInt($eb86d391));
Var I : LongInt;
Begin
  If Not Md5Ready Then
  Begin
    For I := 0 To 63 Do Md5K[I] := KT[I];
    Md5Ready := True;
  End;
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE); C.H[3] := $10325476;
  C.N := 0; C.T := 0;
End;

Procedure Md5Block(Var C : TMd5; P : PBytes; O : LongInt);
Var M : Array[0..15] Of LongInt; A, B, Cc, D, F, G, I, T : LongInt;
Begin
  For I := 0 To 15 Do
    M[I] := P^[O + I * 4] Or (P^[O + I * 4 + 1] Shl 8) Or (P^[O + I * 4 + 2] Shl 16) Or (P^[O + I * 4 + 3] Shl 24);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  For I := 0 To 63 Do
  Begin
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
    T := D; D := Cc; Cc := B;
    B := B + Rol(A + F + Md5K[I] + M[G], Md5S[I]);
    A := T;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
End;

Procedure Md5Upd(Var C : TMd5; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  I := 0;
  C.T := C.T + N;
  While I < N Do
  Begin
    If (C.N = 0) And (N - I >= 64) Then
    Begin
      Md5Block(C, P, I);
      I := I + 64;
    End
    Else
    Begin
      C.B[C.N] := P^[I];
      Inc(C.N); Inc(I);
      If C.N = 64 Then
      Begin
        Md5Block(C, @C.B, 0);
        C.N := 0;
      End;
    End;
  End;
End;

Procedure Md5Final(Var C0 : TMd5; Var H : TB16);
Var C : TMd5; L, I, V : LongInt; Pd : Array[0..71] Of Byte;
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
  V := L Shl 3;
  Pd[I] := V And 255; Pd[I + 1] := Sr(V, 8) And 255; Pd[I + 2] := Sr(V, 16) And 255; Pd[I + 3] := Sr(V, 24);
  Pd[I + 4] := Sr(L, 29); Pd[I + 5] := 0; Pd[I + 6] := 0; Pd[I + 7] := 0;
  Md5Upd(C, @Pd, I + 8);
  For I := 0 To 3 Do
  Begin
    V := C.H[I];
    H[I * 4] := V And 255; H[I * 4 + 1] := Sr(V, 8) And 255; H[I * 4 + 2] := Sr(V, 16) And 255; H[I * 4 + 3] := Sr(V, 24);
  End;
End;

Function Md5Hex(P : PBytes; N : LongInt) : String;
Var C : TMd5; H : TB16;
Begin
  Md5Init(C);
  Md5Upd(C, P, N);
  Md5Final(C, H);
  Md5Hex := HexOf(@H, 16);
End;

{ HMAC-MD5 (CRAM-MD5 de svnserve) en hexadecimal }
Function HmacMd5Hex(Key, Msg : String) : String;
Var K : Array[0..63] Of Byte; Pd : Array[0..63] Of Byte; C : TMd5; H : TB16; I : LongInt;
Begin
  FillChar(K, 64, 0);
  If Length(Key) > 64 Then
  Begin
    Md5Init(C); Md5Upd(C, @Key[1], Length(Key)); Md5Final(C, H);
    Move(H, K, 16);
  End
  Else If Key <> '' Then Move(Key[1], K, Length(Key));
  For I := 0 To 63 Do Pd[I] := K[I] Xor $36;
  Md5Init(C); Md5Upd(C, @Pd, 64);
  If Msg <> '' Then Md5Upd(C, @Msg[1], Length(Msg));
  Md5Final(C, H);
  For I := 0 To 63 Do Pd[I] := K[I] Xor $5C;
  Md5Init(C); Md5Upd(C, @Pd, 64); Md5Upd(C, @H, 16);
  Md5Final(C, H);
  HmacMd5Hex := HexOf(@H, 16);
  FillChar(K, 64, 0); FillChar(Pd, 64, 0);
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

{ tout est en memoire : pas de donnees qui arrivent apres coup }
Function ZPullMore : Boolean;
Begin
  ZPullMore := False;
End;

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

Function PendRead(Const H : TOid; Var T : LongInt; Var D : TBuf) : Boolean; Forward;
Function PendHas(Const H : TOid) : Boolean; Forward;

{ lit un objet du depot ouvert (packs, objets libres, puis le pack en
  cours d'ecriture : un objet de git ne depend que de son contenu) }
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
  If LooseRead(H, T, D) Then ObjRead := True
  Else ObjRead := PendRead(H, T, D);
End;

Function ObjExists(Const H : TOid) : Boolean;
Var K : LongInt;
Begin
  ObjExists := True;
  For K := 0 To PackN - 1 Do
    If PackFind(K, H) >= 0 Then Exit;
  ObjExists := PendHas(H) Or PIsFile(LoosePath(H));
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

{ pack (sans deltas) des objets de OutL dans O : PACK v2, objets zlib,
  SHA-1 final ; pour l'envoi (push) }
Function MakePack(Var O : TBuf) : Boolean;
Var I, T : LongInt; D : TBuf; H : TOid; C : TSha1;
Begin
  MakePack := False;
  BufInit(D);
  O.N := 0;
  BufStr(O, 'PACK');
  PutBE32(O, 2); PutBE32(O, OutL.N);
  For I := 0 To OutL.N - 1 Do
  Begin
    If Not ObjRead(OutL.A^[I], T, D) Then
    Begin
      UpErr := 'objet illisible ' + OidHex(OutL.A^[I]) + ' (' + ObjErr + ')';
      BufFree(D);
      Exit;
    End;
    PkObjHdr(O, T, D.N);
    ZDeflate(D.P, 0, D.N, O);
    If MigStop Or BufOom Then
    Begin
      BufFree(D);
      If BufOom Then UpErr := 'm'#130'moire insuffisante' Else UpErr := 'arr'#136't demand'#130;
      Exit;
    End;
  End;
  Sha1Init(C);
  Sha1Upd(C, O.P, O.N);
  Sha1Final(C, H);
  BufOid(O, H);
  BufFree(D);
  MakePack := Not BufOom;
End;
{ ==================================================================== }
{ Indexation d'un pack (recu d'un serveur ou ecrit ici) : index v2    }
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

{ pack complet en memoire (Inb, a partir de PS : PACK ... SHA-1) : resout
  ses deltas et l'ecrit dans GitDir\objects\pack avec son index v2 ;
  rend '' ou l'erreur. Repris de git-receive-pack du Serveur Git. }
Function IndexPack(Var Inb : TBuf; PS : LongInt) : String;
Var Pos, N, I, T, Sz, BO, HL, Used, E, K, Pass, Left, Off, PSz : LongInt;
    BI, H : TOid; Tmp, D, Thin, Ix : TBuf; C : TSha1; Prog : Boolean; Nm, Fn : String; Hd : Array[0..11] Of Byte;
    Ord_ : PLongs; Fh : LongInt;
Begin
  IndexPack := 'pack invalide';
  If Inb.N - PS < 32 Then
  Begin
    IndexPack := 'pack tronqu'#130;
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
    IndexPack := 'm'#130'moire insuffisante';
    Exit;
  End;
  BufInit(Tmp); BufInit(D); BufInit(Thin); BufInit(Ix);
  Pos := 12;
  For I := 0 To N - 1 Do
  Begin
    HL := PackHdrParse(@Inb.P^[PS + Pos], Inb.N - (PS + Pos), T, Sz, BO, BI);
    If HL = 0 Then
    Begin
      IndexPack := 'en-t'#136'te de l''objet ' + IStr(I) + ' invalide';
      RxFree; BufFree(Tmp);
      Exit;
    End;
    ZRaw := False;
    ZSrcPull(Inb, PS + Pos + HL);
    Tmp.N := 0;
    If Not ZRun(Tmp, $7FFFFFFF, Used) Or (Tmp.N <> Sz) Then
    Begin
      IndexPack := 'objet ' + IStr(I) + ' illisible (zlib)';
      RxFree; BufFree(Tmp);
      Exit;
    End;
    E := PS + Pos + HL + Used;
    If Inb.N < E Then
    Begin
      IndexPack := 'pack tronqu'#130;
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
  If Inb.N < PS + Pos + 20 Then
  Begin
    IndexPack := 'pack tronqu'#130;
    RxFree;
    Exit;
  End;
  Sha1Init(C);
  Sha1Upd(C, @Inb.P^[PS], Pos);
  Sha1Final(C, H);
  If OidCmpP(H, Inb.P, PS + Pos) <> 0 Then
  Begin
    IndexPack := 'empreinte du pack incorrecte';
    RxFree;
    Exit;
  End;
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
    IndexPack := IStr(Left) + ' delta(s) sans base';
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
    IndexPack := '';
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
    IndexPack := 'impossible d'''#130'crire le pack';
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
      IndexPack := 'm'#130'moire insuffisante';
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
  IndexPack := '';
End;


{ ==================================================================== }
{ Ecriture d'objets : pack en cours (memoire), vide par morceaux dans   }
{ GitDir\objects\pack (IndexPack) ; arbres faits d'un instantane plat   }
{ ==================================================================== }

Const
  PendMax = 25165824;                  { 24 Mo : le pack est ecrit au-dela }

Var
  Pend : TBuf;                         { PACK v2 en construction }
  PendSet : TOidSet;                   { empreinte -> position dans Pend }
  PendN : LongInt;                     { objets dans Pend }
  PendDir : String;                    { depot qui recoit les objets }
  PendErr : String;
  ObjWritten : LongInt;                { objets ecrits pendant la migration }

Function PendHas(Const H : TOid) : Boolean;
Begin
  PendHas := (PendSet.Cap > 0) And SetHas(PendSet, H);
End;

Function PendRead(Const H : TOid; Var T : LongInt; Var D : TBuf) : Boolean;
Var O, HL, Sz, BO, Used : LongInt; BI : TOid;
Begin
  PendRead := False;
  If PendSet.Cap = 0 Then Exit;
  If Not SetGet(PendSet, H, O) Then Exit;
  HL := PackHdrParse(@Pend.P^[O], MinI(64, Pend.N - O), T, Sz, BO, BI);
  If HL = 0 Then Exit;
  D.N := 0;
  If Not BufNeed(D, Sz + 1) Then Exit;
  If Sz = 0 Then
  Begin
    PendRead := True;
    Exit;
  End;
  ZRaw := False;
  ZSrcMem(Pend.P, O + HL, Pend.N - O - HL);
  If Not ZRun(D, Sz, Used) Then Exit;
  PendRead := D.N = Sz;
End;

{ commence a ecrire dans le depot Dir (GitDir doit etre Dir) }
Procedure PendStart(Dir : String);
Begin
  BufFree(Pend);
  SetFree(PendSet);
  SetInit(PendSet, 4096);
  PendN := 0;
  PendDir := Dir;
  BufStr(Pend, 'PACK');
  PutBE32(Pend, 2); PutBE32(Pend, 0);
End;

{ ecrit le pack en cours (avec son index) ; '' ou l'erreur }
Function PendFlush : String;
Var C : TSha1; H : TOid; R, Sv : String;
Begin
  PendFlush := '';
  If PendN = 0 Then Exit;
  Pend.P^[8] := Sr(PendN, 24); Pend.P^[9] := Sr(PendN, 16) And 255;
  Pend.P^[10] := Sr(PendN, 8) And 255; Pend.P^[11] := PendN And 255;
  Sha1Init(C);
  Sha1Upd(C, Pend.P, Pend.N);
  Sha1Final(C, H);
  BufOid(Pend, H);
  Sv := GitDir;
  GitDir := PendDir;
  R := IndexPack(Pend, 0);
  PacksOpen;
  GitDir := Sv;
  If Sv <> PendDir Then PacksOpen;
  PendFlush := R;
  { nouveau pack vide (les objets sont maintenant dans les packs) }
  PendStart(PendDir);
End;

Procedure PendEnd;
Begin
  BufFree(Pend);
  SetFree(PendSet);
  PendN := 0;
End;

{ objet deja dans un pack du depot ouvert }
Function InPacks(Const H : TOid) : Boolean;
Var K : LongInt;
Begin
  InPacks := True;
  For K := 0 To PackN - 1 Do
    If PackFind(K, H) >= 0 Then Exit;
  InPacks := False;
End;

{ ajoute un objet (type T, N octets en P) ; H recoit son empreinte }
Function ObjPut(T : LongInt; P : PBytes; N : LongInt; Var H : TOid) : Boolean;
Var O : LongInt; R : String;
Begin
  ObjPut := True;
  ObjHash(T, P, N, H);
  If PendHas(H) Then Exit;
  If (GitDir = PendDir) And InPacks(H) Then Exit;
  O := Pend.N;
  PkObjHdr(Pend, T, N);
  ZDeflate(P, 0, N, Pend);
  If BufOom Then
  Begin
    PendErr := 'm'#130'moire insuffisante';
    ObjPut := False;
    Exit;
  End;
  Dummy := Ord(SetAdd(PendSet, H, O));
  Inc(PendN);
  Inc(ObjWritten);
  If Pend.N > PendMax Then
  Begin
    R := PendFlush;
    If R <> '' Then
    Begin
      PendErr := R;
      ObjPut := False;
    End;
  End;
End;

Function ObjPutBuf(T : LongInt; Var B : TBuf; Var H : TOid) : Boolean;
Var Z : Byte;
Begin
  If B.N = 0 Then ObjPutBuf := ObjPut(T, @Z, 0, H)
  Else ObjPutBuf := ObjPut(T, B.P, B.N, H);
End;

{ --- arbres : lecture --- }

{ entree I d'un arbre (contenu D, position Pos) ; faux a la fin }
Function TreeNext(Var D : TBuf; Var Pos : LongInt; Var Mode : LongInt; Var Nm : String; Var H : TOid) : Boolean;
Var J : LongInt;
Begin
  TreeNext := False;
  If Pos >= D.N Then Exit;
  Mode := 0;
  While (Pos < D.N) And (D.P^[Pos] <> 32) Do
  Begin
    Mode := Mode * 8 + (D.P^[Pos] - 48);
    Inc(Pos);
  End;
  Inc(Pos);
  J := Pos;
  While (J < D.N) And (D.P^[J] <> 0) Do Inc(J);
  If J + 21 > D.N Then Exit;
  Nm := BufStrAt(D, Pos, J - Pos);
  OidFrom(D.P, J + 1, H);
  Pos := J + 21;
  TreeNext := True;
End;

{ objet designe par le chemin Path (a/b/c) dans l'arbre Root ; Mode et
  H ; faux s'il n'existe pas }
Function TreeLookup(Root : TOid; Path : String; Var Mode : LongInt; Var H : TOid) : Boolean;
Var D : TBuf; T, Pos, Md : LongInt; Comp, Nm : String; E : TOid; Found : Boolean;
Begin
  TreeLookup := False;
  BufInit(D);
  H := Root; Mode := $4000;
  While Path <> '' Do
  Begin
    Comp := CutField(Path, '/');
    If Comp = '' Then Continue;
    If (Mode And $F000) <> $4000 Then
    Begin
      BufFree(D);
      Exit;
    End;
    If Not ObjRead(H, T, D) Or (T <> OtTree) Then
    Begin
      BufFree(D);
      Exit;
    End;
    Pos := 0; Found := False;
    While TreeNext(D, Pos, Md, Nm, E) Do
      If Nm = Comp Then
      Begin
        Found := True;
        H := E; Mode := Md;
        Break;
      End;
    If Not Found Then
    Begin
      BufFree(D);
      Exit;
    End;
  End;
  BufFree(D);
  TreeLookup := True;
End;

{ --- instantane plat : chemins (UTF-8, '/') tries, mode, empreinte ---
  L'ordre des octets des chemins complets est aussi l'ordre des entrees
  d'un arbre de git (un dossier "a" se compare comme "a/"), d'ou une
  construction des arbres en un seul parcours. Les arbres deja faits
  sont gardes par dossier (DirCache) et seuls les dossiers touches par
  une revision sont refaits. }

Type
  PStr = ^String;
  TSEnt = Record
    P : PStr;
    Mode : LongInt;
    Oid : TOid;
  End;
  TSEnts = Array[0..$3FFFFF] Of TSEnt;
  PSEnts = ^TSEnts;
  TSnap = Record
    E : PSEnts;
    N, Cap : LongInt;
  End;

Function NewPStr(Const S : String) : PStr;
Var P : PStr;
Begin
  GetMem(P, Length(S) + 1);
  Move(S, P^, Length(S) + 1);
  NewPStr := P;
End;

Procedure FreePStr(Var P : PStr);
Begin
  If P <> Nil Then FreeMem(P, Length(P^) + 1);
  P := Nil;
End;

Procedure SnapInit(Var S : TSnap);
Begin
  S.E := Nil; S.N := 0; S.Cap := 0;
End;

Procedure SnapClear(Var S : TSnap);
Var K : LongInt;
Begin
  For K := 0 To S.N - 1 Do FreePStr(S.E^[K].P);
  S.N := 0;
End;

Procedure SnapFree(Var S : TSnap);
Begin
  SnapClear(S);
  If S.E <> Nil Then FreeMem(S.E, S.Cap * SizeOf(TSEnt));
  S.E := Nil; S.Cap := 0;
End;

{ position de Path (Vrai si trouve) ou position d'insertion }
Function SnapFind(Var S : TSnap; Const Path : String; Var Ix : LongInt) : Boolean;
Var Lo, Hi, Mid : LongInt;
Begin
  SnapFind := False;
  Lo := 0; Hi := S.N - 1;
  While Lo <= Hi Do
  Begin
    Mid := (Lo + Hi) Div 2;
    If S.E^[Mid].P^ = Path Then
    Begin
      Ix := Mid;
      SnapFind := True;
      Exit;
    End;
    If S.E^[Mid].P^ < Path Then Lo := Mid + 1 Else Hi := Mid - 1;
  End;
  Ix := Lo;
End;

{ --- arbres deja faits, par dossier --- }
Type
  TDcEnt = Record
    K : PStr;
    H : TOid;
    Ok : Boolean;
  End;
  TDcEnts = Array[0..$3FFFFF] Of TDcEnt;
  PDcEnts = ^TDcEnts;

Var
  DirC : PDcEnts;
  DirCap, DirN : LongInt;

Function StrHash(Const S : String) : LongInt;
Var K, V : LongInt;
Begin
  V := 5381;
  For K := 1 To Length(S) Do V := (V * 33) Xor Ord(S[K]);
  StrHash := V And $7FFFFFFF;
End;

Procedure DirCacheClear;
Var K : LongInt;
Begin
  If DirC <> Nil Then
  Begin
    For K := 0 To DirCap - 1 Do FreePStr(DirC^[K].K);
    FreeMem(DirC, DirCap * SizeOf(TDcEnt));
  End;
  DirC := Nil; DirCap := 0; DirN := 0;
End;

Function DirSlot(Const D : String) : LongInt;
Var I : LongInt;
Begin
  I := StrHash(D) And (DirCap - 1);
  While (DirC^[I].K <> Nil) And (DirC^[I].K^ <> D) Do I := (I + 1) And (DirCap - 1);
  DirSlot := I;
End;

Procedure DirCachePut(Const D : String; Const H : TOid);
Var I, OC, K : LongInt; O : PDcEnts;
Begin
  If DirCap = 0 Then
  Begin
    DirCap := 1024;
    GetMem(DirC, DirCap * SizeOf(TDcEnt));
    FillChar(DirC^, DirCap * SizeOf(TDcEnt), 0);
  End;
  If (DirN + 1) * 2 > DirCap Then
  Begin
    O := DirC; OC := DirCap;
    DirCap := DirCap * 2;
    GetMem(DirC, DirCap * SizeOf(TDcEnt));
    FillChar(DirC^, DirCap * SizeOf(TDcEnt), 0);
    For K := 0 To OC - 1 Do
      If O^[K].K <> Nil Then DirC^[DirSlot(O^[K].K^)] := O^[K];
    FreeMem(O, OC * SizeOf(TDcEnt));
  End;
  I := DirSlot(D);
  If DirC^[I].K = Nil Then
  Begin
    DirC^[I].K := NewPStr(D);
    Inc(DirN);
  End;
  DirC^[I].H := H;
  DirC^[I].Ok := True;
End;

Function DirCacheGet(Const D : String; Var H : TOid) : Boolean;
Var I : LongInt;
Begin
  DirCacheGet := False;
  If DirCap = 0 Then Exit;
  I := DirSlot(D);
  If (DirC^[I].K = Nil) Or Not DirC^[I].Ok Then Exit;
  H := DirC^[I].H;
  DirCacheGet := True;
End;

{ le chemin Path change : ses dossiers parents sont a refaire }
Procedure DirDirty(Path : String);
Var I, K : LongInt;
Begin
  If DirCap = 0 Then Exit;
  K := Length(Path);
  Repeat
    While (K > 0) And (Path[K] <> '/') Do Dec(K);
    If K > 0 Then Path := Copy(Path, 1, K - 1) Else Path := '';
    I := DirSlot(Path);
    If DirC^[I].K <> Nil Then DirC^[I].Ok := False;
    K := Length(Path);
  Until K = 0;
  I := DirSlot('');
  If DirC^[I].K <> Nil Then DirC^[I].Ok := False;
End;

Procedure SnapGrow(Var S : TSnap);
Var Q : PSEnts; C : LongInt;
Begin
  If S.N < S.Cap Then Exit;
  C := S.Cap * 2;
  If C < 256 Then C := 256;
  GetMem(Q, C * SizeOf(TSEnt));
  If S.N > 0 Then Move(S.E^[0], Q^[0], S.N * SizeOf(TSEnt));
  If S.E <> Nil Then FreeMem(S.E, S.Cap * SizeOf(TSEnt));
  S.E := Q; S.Cap := C;
End;

Procedure SnapSet(Var S : TSnap; Const Path : String; Mode : LongInt; Const H : TOid);
Var Ix : LongInt;
Begin
  If Path = '' Then Exit;
  DirDirty(Path);
  If SnapFind(S, Path, Ix) Then
  Begin
    S.E^[Ix].Mode := Mode;
    S.E^[Ix].Oid := H;
    Exit;
  End;
  SnapGrow(S);
  If Ix < S.N Then Move(S.E^[Ix], S.E^[Ix + 1], (S.N - Ix) * SizeOf(TSEnt));
  S.E^[Ix].P := NewPStr(Path);
  S.E^[Ix].Mode := Mode;
  S.E^[Ix].Oid := H;
  Inc(S.N);
End;

Function SnapGet(Var S : TSnap; Const Path : String; Var Mode : LongInt; Var H : TOid) : Boolean;
Var Ix : LongInt; Ok : Boolean;
Begin
  Ok := SnapFind(S, Path, Ix);
  SnapGet := Ok;
  If Ok Then
  Begin
    Mode := S.E^[Ix].Mode;
    H := S.E^[Ix].Oid;
  End;
End;

{ retire Path et tout ce qui est dessous (Path/...) ; nombre retire }
Function SnapDelTree(Var S : TSnap; Const Path : String) : LongInt;
Var Ix, J, K : LongInt; Pre : String;
Begin
  SnapDelTree := 0;
  If Path = '' Then
  Begin
    SnapDelTree := S.N;
    SnapClear(S);
    DirDirty('x');
    Exit;
  End;
  DirDirty(Path);
  DirDirty(Path + '/x');
  Pre := Path + '/';
  If Not SnapFind(S, Path, Ix) Then
  Begin
    Dummy := Ord(SnapFind(S, Pre, Ix));
  End;
  J := Ix;
  While (J < S.N) And ((S.E^[J].P^ = Path) Or StartsWith(S.E^[J].P^, Pre)) Do
  Begin
    If S.E^[J].P^ <> Path Then DirDirty(S.E^[J].P^);
    FreePStr(S.E^[J].P);
    Inc(J);
  End;
  K := J - Ix;
  If K > 0 Then
  Begin
    If J < S.N Then Move(S.E^[J], S.E^[Ix], (S.N - J) * SizeOf(TSEnt));
    S.N := S.N - K;
  End;
  SnapDelTree := K;
End;

{ arbre des entrees [Lo, Hi) qui commencent toutes par Dir/ (Dir : ''
  pour la racine) ; resultat dans H }
Function SnapBuild(Var S : TSnap; Lo, Hi : LongInt; Const Dir : String; Var H : TOid) : Boolean;
Var B : TBuf; I, J, L, K, Md : LongInt; Nm, Sub, Pre : String; E : TOid;
Begin
  SnapBuild := False;
  If DirCacheGet(Dir, H) Then
  Begin
    SnapBuild := True;
    Exit;
  End;
  BufInit(B);
  If Dir = '' Then L := 0 Else L := Length(Dir) + 1;
  I := Lo;
  While I < Hi Do
  Begin
    Nm := Copy(S.E^[I].P^, L + 1, 255);
    K := Pos('/', Nm);
    If K = 0 Then
    Begin
      Md := S.E^[I].Mode;
      E := S.E^[I].Oid;
      Inc(I);
    End
    Else
    Begin
      Nm := Copy(Nm, 1, K - 1);
      If Dir = '' Then Sub := Nm Else Sub := Dir + '/' + Nm;
      Pre := Sub + '/';
      J := I;
      While (J < Hi) And StartsWith(S.E^[J].P^, Pre) Do Inc(J);
      If Not SnapBuild(S, I, J, Sub, E) Then
      Begin
        BufFree(B);
        Exit;
      End;
      Md := $4000;
      I := J;
    End;
    If Md = $4000 Then BufStr(B, '40000 ')
    Else If Md = $A000 Then BufStr(B, '120000 ')
    Else If Md = $E000 Then BufStr(B, '160000 ')
    Else If (Md And $49) <> 0 Then BufStr(B, '100755 ')
    Else BufStr(B, '100644 ');
    BufStr(B, Nm);
    BufByte(B, 0);
    BufOid(B, E);
  End;
  If Not ObjPutBuf(OtTree, B, H) Then
  Begin
    BufFree(B);
    Exit;
  End;
  BufFree(B);
  DirCachePut(Dir, H);
  SnapBuild := True;
End;

{ arbre racine de l'instantane }
Function SnapTree(Var S : TSnap; Var H : TOid) : Boolean;
Begin
  SnapTree := SnapBuild(S, 0, S.N, '', H);
End;

{ ajoute a l'instantane le contenu de l'arbre T sous le prefixe Pre
  ('' : racine) }
Function SnapAddTree(Var S : TSnap; Const T : TOid; Const Pre : String; Depth : LongInt) : Boolean;
Var D : TBuf; Ty, Pos, Md : LongInt; Nm, P : String; E : TOid;
Begin
  SnapAddTree := False;
  If Depth > 60 Then Exit;
  BufInit(D);
  If Not ObjRead(T, Ty, D) Or (Ty <> OtTree) Then
  Begin
    BufFree(D);
    Exit;
  End;
  Pos := 0;
  While TreeNext(D, Pos, Md, Nm, E) Do
  Begin
    If Pre = '' Then P := Nm Else P := Pre + '/' + Nm;
    If (Md And $F000) = $4000 Then
    Begin
      If Not SnapAddTree(S, E, P, Depth + 1) Then
      Begin
        BufFree(D);
        Exit;
      End;
    End
    Else SnapSet(S, P, Md, E);
  End;
  BufFree(D);
  SnapAddTree := True;
End;

{ --- commits et etiquettes : lecture, ecriture --- }

Const
  MaxPar = 16;

Type
  TCInfo = Record
    Tree : TOid;
    NPar : LongInt;
    Par : Array[0..MaxPar - 1] Of TOid;
    AName, AMail, CName, CMail : String[100];
    ATime, ATz, CTime, CTz : LongInt;
    Subject : String[120];             { premiere ligne du message }
    MsgOfs : LongInt;                  { debut du message dans le contenu }
  End;

{ "Nom <courriel> 1700000000 +0100" }
Procedure PersonParse(S : String; Var Nm, Ml : String; Var T, Tz : LongInt);
Var A, B, K : LongInt; R : String;
Begin
  Nm := ''; Ml := ''; T := 0; Tz := 0;
  A := Pos('<', S); B := Pos('>', S);
  If (A = 0) Or (B < A) Then
  Begin
    Nm := Trim(S);
    Exit;
  End;
  Nm := Trim(Copy(S, 1, A - 1));
  Ml := Copy(S, A + 1, B - A - 1);
  R := Trim(Copy(S, B + 1, 255));
  K := Pos(' ', R);
  If K > 0 Then
  Begin
    T := SVal(Copy(R, 1, K - 1), 0);
    Tz := TzVal(Trim(Copy(R, K + 1, 10)));
  End
  Else T := SVal(R, 0);
End;

Function PersonLine(Const Nm, Ml : String; T, Tz : LongInt) : String;
Begin
  PersonLine := Nm + ' <' + Ml + '> ' + IStr(T) + ' ' + TzStr(Tz);
End;

{ D : contenu d'un commit }
Procedure CommitParseInfo(Var D : TBuf; Var C : TCInfo);
Var P, Q : LongInt; S : String; H : TOid; Nm, Ml : String;
Begin
  C.Tree := OidZero; C.NPar := 0;
  C.AName := ''; C.AMail := ''; C.CName := ''; C.CMail := '';
  C.ATime := 0; C.ATz := 0; C.CTime := 0; C.CTz := 0;
  C.Subject := ''; C.MsgOfs := D.N;
  P := 0;
  While P < D.N Do
  Begin
    Q := P;
    If Not BufLine(D, P, S) Then Break;
    If (Q < D.N) And (D.P^[Q] = 10) Then
    Begin
      C.MsgOfs := P;
      Break;
    End;
    If S = '' Then Continue;
    If StartsWith(S, 'tree ') Then Dummy := Ord(OidParse(Copy(S, 6, 40), C.Tree))
    Else If StartsWith(S, 'parent ') Then
    Begin
      If OidParse(Copy(S, 8, 40), H) And (C.NPar < MaxPar) Then
      Begin
        C.Par[C.NPar] := H;
        Inc(C.NPar);
      End;
    End
    Else If StartsWith(S, 'author ') Then
    Begin
      PersonParse(Copy(S, 8, 255), Nm, Ml, C.ATime, C.ATz);
      C.AName := Copy(Nm, 1, 100); C.AMail := Copy(Ml, 1, 100);
    End
    Else If StartsWith(S, 'committer ') Then
    Begin
      PersonParse(Copy(S, 11, 255), Nm, Ml, C.CTime, C.CTz);
      C.CName := Copy(Nm, 1, 100); C.CMail := Copy(Ml, 1, 100);
    End;
  End;
  P := C.MsgOfs;
  If BufLine(D, P, S) Then C.Subject := Copy(S, 1, 120);
End;

Function CommitRead(Const H : TOid; Var C : TCInfo; Var D : TBuf) : Boolean;
Var T : LongInt;
Begin
  CommitRead := False;
  If Not ObjRead(H, T, D) Or (T <> OtCommit) Then Exit;
  CommitParseInfo(D, C);
  CommitRead := True;
End;

{ ecrit un commit ; Msg : message complet (termine par un saut de ligne) }
Function CommitWrite(Var C : TCInfo; Var Msg : TBuf; Var H : TOid) : Boolean;
Var B : TBuf; K : LongInt;
Begin
  BufInit(B);
  BufStr(B, 'tree ' + OidHex(C.Tree) + #10);
  For K := 0 To C.NPar - 1 Do BufStr(B, 'parent ' + OidHex(C.Par[K]) + #10);
  BufStr(B, 'author ' + PersonLine(C.AName, C.AMail, C.ATime, C.ATz) + #10);
  BufStr(B, 'committer ' + PersonLine(C.CName, C.CMail, C.CTime, C.CTz) + #10);
  BufByte(B, 10);
  BufMem(B, Msg.P, Msg.N);
  If (Msg.N = 0) Or (Msg.P^[Msg.N - 1] <> 10) Then BufByte(B, 10);
  CommitWrite := ObjPutBuf(OtCommit, B, H);
  BufFree(B);
End;

{ etiquette annotee }
Function TagWrite(Const Obj : TOid; OT : LongInt; Const Nm, TName, TMail : String; T, Tz : LongInt;
  Var Msg : TBuf; Var H : TOid) : Boolean;
Var B : TBuf;
Begin
  BufInit(B);
  BufStr(B, 'object ' + OidHex(Obj) + #10 + 'type ' + TypeName(OT) + #10 + 'tag ' + Nm + #10);
  BufStr(B, 'tagger ' + PersonLine(TName, TMail, T, Tz) + #10#10);
  BufMem(B, Msg.P, Msg.N);
  If (Msg.N = 0) Or (Msg.P^[Msg.N - 1] <> 10) Then BufByte(B, 10);
  TagWrite := ObjPutBuf(OtTag, B, H);
  BufFree(B);
End;

{ message en texte (normalise : CR LF -> LF, fin par LF) }
Procedure MsgSet(Var M : TBuf; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  M.N := 0;
  For K := 0 To N - 1 Do
    If Not ((P^[K] = 13) And (K + 1 < N) And (P^[K + 1] = 10)) Then BufByte(M, P^[K]);
  While (M.N > 0) And ((M.P^[M.N - 1] = 10) Or (M.P^[M.N - 1] = 32)) Do Dec(M.N);
  BufByte(M, 10);
End;

{ --- correspondance des auteurs : cle (login SVN/CVS, nom ou courriel
  Git/Mercurial) = Nom <courriel> --- }

Const
  MaxAuth = 1000;

Type
  TAuthMap = Record
    N : LongInt;
    Key : Array[0..MaxAuth - 1] Of String[80];
    Nm : Array[0..MaxAuth - 1] Of String[80];
    Ml : Array[0..MaxAuth - 1] Of String[80];
  End;
  PAuthMap = ^TAuthMap;

Var
  AMap : PAuthMap;                     { correspondance choisie }
  ASeen : PAuthMap;                    { auteurs trouves dans la source }

Procedure AuthAdd(M : PAuthMap; K, Nm, Ml : String);
Var I : LongInt;
Begin
  K := Trim(K);
  If K = '' Then Exit;
  For I := 0 To M^.N - 1 Do
    If M^.Key[I] = K Then
    Begin
      If Nm <> '' Then
      Begin
        M^.Nm[I] := Nm; M^.Ml[I] := Ml;
      End;
      Exit;
    End;
  If M^.N >= MaxAuth Then Exit;
  M^.Key[M^.N] := K; M^.Nm[M^.N] := Nm; M^.Ml[M^.N] := Ml;
  Inc(M^.N);
End;

{ ligne "cle = Nom <courriel>" (aussi le format de git svn --authors-file) }
Function AuthLine(M : PAuthMap; S : String) : Boolean;
Var K, A, B : LongInt; Ky, R : String;
Begin
  AuthLine := False;
  S := Trim(S);
  If (S = '') Or (S[1] = '#') Or (S[1] = ';') Then Exit;
  K := Pos('=', S);
  If K = 0 Then Exit;
  Ky := Trim(Copy(S, 1, K - 1));
  R := Trim(Copy(S, K + 1, 255));
  A := Pos('<', R); B := Pos('>', R);
  If R = '' Then Exit;
  If (A > 0) And (B > A) Then AuthAdd(M, Ky, Trim(Copy(R, 1, A - 1)), Copy(R, A + 1, B - A - 1))
  Else AuthAdd(M, Ky, R, '');
  AuthLine := True;
End;

Function AuthLoad(M : PAuthMap; Fn : String) : Boolean;
Var B : TBuf; P : LongInt; S : String;
Begin
  AuthLoad := False;
  BufInit(B);
  If FileLoad(Fn, B, 4194304) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do Dummy := Ord(AuthLine(M, S));
    AuthLoad := True;
  End;
  BufFree(B);
End;

Function AuthSave(M : PAuthMap; Fn : String) : Boolean;
Var B : TBuf; I : LongInt;
Begin
  BufInit(B);
  BufStr(B, '# Correspondance des auteurs (VCSMIG) : cle = Nom <courriel>'#13#10);
  For I := 0 To M^.N - 1 Do
    BufStr(B, M^.Key[I] + ' = ' + M^.Nm[I] + ' <' + M^.Ml[I] + '>'#13#10);
  AuthSave := FileSave(Fn, B.P, B.N);
  BufFree(B);
End;

{ auteur final ; Key : login (SVN, CVS) ou nom ; Ml0 : courriel connu
  (Git, Mercurial) ou '' ; Dom : domaine des courriels fabriques }
Procedure AuthResolve(Key, Ml0, Dom : String; Var Nm, Ml : String);
Var I : LongInt;
Begin
  If ASeen <> Nil Then AuthAdd(ASeen, Key, '', '');
  For I := 0 To AMap^.N - 1 Do
    If (AMap^.Key[I] = Key) Or ((Ml0 <> '') And (AMap^.Key[I] = Ml0)) Or
       ((Ml0 <> '') And (AMap^.Key[I] = Key + ' <' + Ml0 + '>')) Then
    Begin
      Nm := AMap^.Nm[I]; Ml := AMap^.Ml[I];
      If Nm = '' Then Nm := Key;
      Exit;
    End;
  If Key = '' Then Key := 'inconnu';
  Nm := Key;
  If Ml0 <> '' Then Ml := Ml0
  Else If Pos('@', Key) > 0 Then Ml := Key
  Else Ml := Key + '@' + Dom;
End;

{ ==================================================================== }
{ Client HTTP/1.1 (une requete par connexion), https par TLS32.DLL      }
{ ==================================================================== }

Var
  HUser, HPass : String[100];          { identifiants (memoire seulement) }
  HHd : TBuf;                          { en-tetes de la derniere reponse }
  HStatus : LongInt;

Function HHeader(Name : String) : String;
Var I, J, E : LongInt;
Begin
  HHeader := '';
  Name := LowStr(Name);
  I := 0;
  While I < HHd.N Do
  Begin
    E := I;
    While (E < HHd.N) And (HHd.P^[E] <> 10) Do Inc(E);
    J := I;
    While (J < E) And (HHd.P^[J] <> Ord(':')) Do Inc(J);
    If (J < E) And (LowStr(BufStrAt(HHd, I, J - I)) = Name) Then
    Begin
      HHeader := Trim(BufStrAt(HHd, J + 1, E - J - 1));
      Exit;
    End;
    I := E + 1;
  End;
End;

{ lit l'en-tete de la reponse ; le debut du corps reste dans NetRx }
Function HReadHead : Boolean;
Var C, St : LongInt;
Begin
  HReadHead := False;
  HHd.N := 0; St := 0;
  Repeat
    C := NetByte;
    If C < 0 Then
    Begin
      If NetErr = '' Then NetErr := 'le serveur a ferm'#130' la connexion';
      Exit;
    End;
    BufByte(HHd, C);
    { fin : CR LF CR LF (ou LF LF) }
    If C = 10 Then
    Begin
      Inc(St);
      If St = 2 Then
      Begin
        HReadHead := True;
        Exit;
      End;
    End
    Else If C <> 13 Then St := 0;
  Until HHd.N > 65536;
  NetErr := 'en-t'#136'te HTTP trop long';
End;

Function HReadN(Var R : TBuf; N : LongInt) : Boolean;
Var K, C : LongInt;
Begin
  HReadN := False;
  While N > 0 Do
  Begin
    If NetRxP >= NetRxN Then
    Begin
      C := NetByte;
      If C < 0 Then Exit;
      BufByte(R, C);
      Dec(N);
      Continue;
    End;
    K := MinI(N, NetRxN - NetRxP);
    BufMem(R, @NetRx[NetRxP], K);
    NetRxP := NetRxP + K;
    N := N - K;
  End;
  HReadN := Not BufOom;
End;

Function HReadLine : String;
Var S : String; C : LongInt;
Begin
  S := '';
  Repeat
    C := NetByte;
    If (C < 0) Or (C = 10) Then Break;
    If (C <> 13) And (Length(S) < 255) Then S := S + Chr(C);
  Until False;
  HReadLine := S;
End;

{ requete ; Hdr : en-tetes supplementaires (chacun termine par CR LF) ;
  Body : corps envoye ; Resp : corps recu ; rend Vrai si une reponse est
  arrivee (HStatus : code) }
Function HttpReq(Meth, Url, Hdr : String; Var Body, Resp : TBuf) : Boolean;
Var U : TUrl; S, Loc : String; Redir, Len, K, C : LongInt; Chunk : Boolean;
Begin
  HttpReq := False;
  HStatus := 0;
  Redir := 0;
  Repeat
    Resp.N := 0;
    If Not UrlSplit(Url, U) Or ((U.Scheme <> 'http') And (U.Scheme <> 'https')) Then
    Begin
      NetErr := 'adresse non valable : ' + Url;
      Exit;
    End;
    If U.User <> '' Then
    Begin
      HUser := UrlDec(U.User);
      If U.Pass <> '' Then HPass := UrlDec(U.Pass);
    End;
    If Not NetOpen(U.Host, U.Port, U.Scheme = 'https') Then Exit;
    If ((U.Scheme = 'https') And (U.Port = 443)) Or ((U.Scheme = 'http') And (U.Port = 80)) Then S := U.Host
    Else S := U.Host + ':' + IStr(U.Port);
    If Not (NetSendStr(Meth + ' ' + U.Path + ' HTTP/1.1'#13#10'Host: ' + S + #13#10) And
            NetSendStr('User-Agent: git/2.47.0 (VCSMIG ' + AppVer + ', OS2-Zero)'#13#10) And
            NetSendStr('Accept-Encoding: identity'#13#10'Connection: close'#13#10)) Then
    Begin
      NetClose;
      Exit;
    End;
    If HUser <> '' Then
      If Not NetSendStr('Authorization: Basic ' + B64Enc(HUser + ':' + HPass) + #13#10) Then
      Begin
        NetClose;
        Exit;
      End;
    If (Body.N > 0) Or (Meth = 'POST') Or (Meth = 'PUT') Or (Meth = 'PROPFIND') Or (Meth = 'REPORT') Then
      If Not NetSendStr('Content-Length: ' + IStr(Body.N) + #13#10) Then
      Begin
        NetClose;
        Exit;
      End;
    If Not NetSendStr(Hdr + #13#10) Then
    Begin
      NetClose;
      Exit;
    End;
    If Body.N > 0 Then
      If Not NetSend(Body.P, Body.N) Then
      Begin
        NetClose;
        Exit;
      End;
    If Not HReadHead Then
    Begin
      NetClose;
      Exit;
    End;
    S := BufStrAt(HHd, 0, 40);
    K := Pos(' ', S);
    HStatus := SVal(Copy(S, K + 1, 3), 0);
    If HStatus = 0 Then
    Begin
      NetErr := 'r'#130'ponse HTTP non valable de ' + U.Host;
      NetClose;
      Exit;
    End;
    Loc := HHeader('location');
    If ((HStatus = 301) Or (HStatus = 302) Or (HStatus = 303) Or (HStatus = 307) Or (HStatus = 308)) And (Loc <> '') And (Redir < 5) And (Meth <> 'COPY') Then
    Begin
      NetClose;
      If Copy(Loc, 1, 1) = '/' Then
      Begin
        If ((U.Scheme = 'https') And (U.Port = 443)) Or ((U.Scheme = 'http') And (U.Port = 80)) Then
          Loc := U.Scheme + '://' + U.Host + Loc
        Else Loc := U.Scheme + '://' + U.Host + ':' + IStr(U.Port) + Loc;
      End;
      Url := Loc;
      If HStatus = 303 Then Meth := 'GET';
      Inc(Redir);
      Continue;
    End;
    Break;
  Until False;
  { corps }
  Chunk := Pos('chunked', LowStr(HHeader('transfer-encoding'))) > 0;
  Len := -1;
  If Not Chunk Then
  Begin
    S := HHeader('content-length');
    If S <> '' Then Len := SVal(S, -1);
  End;
  If (Meth = 'HEAD') Or (HStatus = 204) Or (HStatus = 304) Then Len := 0;
  If Chunk Then
  Begin
    Repeat
      S := HReadLine;
      K := 0; C := 1;
      While (C <= Length(S)) And (HexVal(S[C]) >= 0) Do
      Begin
        K := K * 16 + HexVal(S[C]);
        Inc(C);
      End;
      If K = 0 Then Break;
      If Not HReadN(Resp, K) Then
      Begin
        NetErr := 'r'#130'ponse tronqu'#130'e';
        NetClose;
        Exit;
      End;
      S := HReadLine;
      Breathe(K);
    Until False;
  End
  Else If Len >= 0 Then
  Begin
    If Not HReadN(Resp, Len) Then
    Begin
      NetErr := 'r'#130'ponse tronqu'#130'e';
      NetClose;
      Exit;
    End;
  End
  Else
  Begin
    { jusqu'a la fermeture }
    Repeat
      C := NetByte;
      If C < 0 Then Break;
      BufByte(Resp, C);
      If NetRxP < NetRxN Then
      Begin
        BufMem(Resp, @NetRx[NetRxP], NetRxN - NetRxP);
        NetRxP := NetRxN;
      End;
    Until False;
  End;
  NetClose;
  HttpReq := Not BufOom;
End;

Function HttpErrText : String;
Begin
  Case HStatus Of
    401 : HttpErrText := 'authentification refus'#130'e (401) : compte ou jeton';
    403 : HttpErrText := 'acc'#138's refus'#130' (403)';
    404 : HttpErrText := 'introuvable (404)';
  Else
    If HStatus = 0 Then HttpErrText := NetErr Else HttpErrText := 'erreur HTTP ' + IStr(HStatus);
  End;
End;

{ ==================================================================== }
{ Protocole de git (version 0) cote client : smart HTTP (http, https)   }
{ et git:// ; recuperation (fetch) et envoi (push)                      }
{ ==================================================================== }

Var
  RRefs : PRefs;                       { references du depot distant }
  RHead : String;                      { cible de HEAD annoncee (symref) }
  RCaps : String;                      { capacites annoncees }
  GitNetErr : String;

Function Hex4(V : LongInt) : String;
Begin
  Hex4 := HexB(V Shr 8) + HexB(V);
End;

Procedure PktAdd(Var B : TBuf; S : String);
Begin
  BufStr(B, Hex4(Length(S) + 4));
  BufStr(B, S);
End;

{ ligne pkt-line de B a Pos ; Fl : 0000 ; S : au plus 255 octets }
Function PktNext(Var B : TBuf; Var Pos : LongInt; Var S : String; Var Fl : Boolean) : Boolean;
Var L, K, V : LongInt;
Begin
  PktNext := False;
  S := ''; Fl := False;
  If Pos + 4 > B.N Then Exit;
  L := 0;
  For K := 0 To 3 Do
  Begin
    V := HexVal(Chr(B.P^[Pos + K]));
    If V < 0 Then Exit;
    L := L * 16 + V;
  End;
  If L < 4 Then
  Begin
    Fl := True;
    Pos := Pos + 4;
    PktNext := True;
    Exit;
  End;
  If Pos + L > B.N Then Exit;
  K := MinI(L - 4, 255);
  If K > 0 Then Move(B.P^[Pos + 4], S[1], K);
  S[0] := Chr(K);
  Pos := Pos + L;
  If (S <> '') And (S[Length(S)] = #10) Then Delete(S, Length(S), 1);
  PktNext := True;
End;

{ annonce des references (a partir de Pos, jusqu'au 0000) }
Function ParseAdvert(Var B : TBuf; Var Pos : LongInt) : Boolean;
Var S, Nm : String; Fl, First : Boolean; H : TOid; K : LongInt;
Begin
  ParseAdvert := False;
  RRefs^.N := 0; RHead := ''; RCaps := '';
  First := True;
  While PktNext(B, Pos, S, Fl) Do
  Begin
    If Fl Then
    Begin
      ParseAdvert := True;
      Exit;
    End;
    If StartsWith(S, 'ERR ') Then
    Begin
      GitNetErr := 'le serveur refuse : ' + Copy(S, 5, 200);
      Exit;
    End;
    If (Length(S) < 41) Or Not OidParse(S, H) Then Continue;
    Nm := SubStr(S, 42, 255);
    K := PosOf(#0, Nm);
    If K > 0 Then
    Begin
      If First Then RCaps := SubStr(Nm, K + 1, 255);
      Nm := Copy(Nm, 1, K - 1);
    End;
    First := False;
    If Nm = 'capabilities^{}' Then Continue;
    If Not EndsWith(Nm, '^{}') Then RefsAdd(RRefs^, Nm, H);
  End;
  { symref=HEAD:refs/heads/main }
  K := PosOf('symref=HEAD:', RCaps);
  If K > 0 Then
  Begin
    RHead := Copy(RCaps, K + 12, 200);
    K := PosOf(' ', RHead);
    If K > 0 Then RHead := Copy(RHead, 1, K - 1);
  End;
  ParseAdvert := True;
End;

Function GitUrlBase(Url : String) : String;
Begin
  While (Url <> '') And (Url[Length(Url)] = '/') Do Delete(Url, Length(Url), 1);
  GitUrlBase := Url;
End;

{ references d'un depot distant (Svc : git-upload-pack ou git-receive-pack) }
Function GitDiscover(Url, Svc : String) : Boolean;
Var Body, R : TBuf; Pos : LongInt; S : String; Fl : Boolean;
Begin
  GitDiscover := False;
  GitNetErr := '';
  BufInit(Body); BufInit(R);
  If StartsWith(LowStr(Url), 'git://') Then
  Begin
    GitNetErr := 'git:// : lecture seulement (fetch)';
    If Svc = 'git-upload-pack' Then GitNetErr := '';
    BufFree(Body); BufFree(R);
    If GitNetErr <> '' Then Exit;
    { annonce lue par GitFetchGit }
    GitDiscover := True;
    Exit;
  End;
  If Not HttpReq('GET', GitUrlBase(Url) + '/info/refs?service=' + Svc, '', Body, R) Then
  Begin
    GitNetErr := NetErr;
    BufFree(Body); BufFree(R);
    Exit;
  End;
  If HStatus <> 200 Then
  Begin
    GitNetErr := HttpErrText;
    BufFree(Body); BufFree(R);
    Exit;
  End;
  Pos := 0;
  { "# service=..." puis 0000 (smart HTTP) }
  If (R.N > 4) And PktNext(R, Pos, S, Fl) And StartsWith(S, '# service=') Then
  Begin
    While PktNext(R, Pos, S, Fl) And Not Fl Do ;
  End
  Else
  Begin
    GitNetErr := 'le serveur ne parle pas le protocole "smart HTTP" de git';
    BufFree(Body); BufFree(R);
    Exit;
  End;
  GitDiscover := ParseAdvert(R, Pos);
  BufFree(Body); BufFree(R);
End;

{ cherche le debut du pack (PACK) apres les lignes NAK/ACK }
Function FindPack(Var R : TBuf; Pos : LongInt) : LongInt;
Var S : String; Fl : Boolean; P0 : LongInt;
Begin
  FindPack := -1;
  While Pos + 4 <= R.N Do
  Begin
    If (R.P^[Pos] = Ord('P')) And (R.P^[Pos + 1] = Ord('A')) And (R.P^[Pos + 2] = Ord('C')) And
       (R.P^[Pos + 3] = Ord('K')) Then
    Begin
      FindPack := Pos;
      Exit;
    End;
    P0 := Pos;
    If Not PktNext(R, Pos, S, Fl) Then Exit;
    If StartsWith(S, 'ERR ') Then
    Begin
      GitNetErr := 'le serveur refuse : ' + Copy(S, 5, 200);
      Exit;
    End;
    If Pos = P0 Then Exit;
  End;
End;

{ corps de la demande : want ... (sans side-band : le pack suit NAK) }
Procedure WantBody(Var Body : TBuf);
Var I : LongInt; Seen : TOidSet; First : Boolean;
Begin
  Body.N := 0;
  SetInit(Seen, RRefs^.N + 16);
  First := True;
  For I := 0 To RRefs^.N - 1 Do
    If StartsWith(RRefs^.Name[I], 'refs/heads/') Or StartsWith(RRefs^.Name[I], 'refs/tags/') Then
      If SetAdd(Seen, RRefs^.Oid[I], 0) Then
      Begin
        If First Then PktAdd(Body, 'want ' + OidHex(RRefs^.Oid[I]) + ' ofs-delta agent=git/2.47.0-vcsmig'#10)
        Else PktAdd(Body, 'want ' + OidHex(RRefs^.Oid[I]) + #10);
        First := False;
      End;
  SetFree(Seen);
  BufStr(Body, '0000');
  PktAdd(Body, 'done'#10);
End;

{ git:// : annonce, demande, pack ; tout dans R }
Function GitFetchGit(Url : String; Var R : TBuf; Var PS : LongInt) : Boolean;
Var U : TUrl; B : TBuf; Pos, C : LongInt;
Begin
  GitFetchGit := False;
  BufInit(B);
  If Not UrlSplit(Url, U) Then
  Begin
    GitNetErr := 'adresse non valable : ' + Url;
    Exit;
  End;
  If Not NetOpen(U.Host, U.Port, False) Then
  Begin
    GitNetErr := NetErr;
    Exit;
  End;
  PktAdd(B, 'git-upload-pack ' + U.Path + #0'host=' + U.Host + #0);
  If Not NetSend(B.P, B.N) Then
  Begin
    GitNetErr := NetErr; NetClose; BufFree(B); Exit;
  End;
  { annonce : lue jusqu'au 0000 }
  R.N := 0; Pos := 0;
  Repeat
    C := NetByte;
    If C < 0 Then
    Begin
      GitNetErr := 'connexion perdue (annonce)'; NetClose; BufFree(B); Exit;
    End;
    BufByte(R, C);
    If (R.N >= 4) And (R.P^[R.N - 4] = 48) And (R.P^[R.N - 3] = 48) And (R.P^[R.N - 2] = 48) And
       (R.P^[R.N - 1] = 48) Then
    Begin
      { 0000 au debut d'une ligne : verifier en relisant les lignes }
      Pos := 0;
      If ParseAdvert(R, Pos) And (Pos = R.N) Then Break;
    End;
  Until R.N > 16777216;
  If RRefs^.N = 0 Then
  Begin
    NetClose; BufFree(B);
    GitFetchGit := True; PS := -1;
    Exit;
  End;
  WantBody(B);
  If Not NetSend(B.P, B.N) Then
  Begin
    GitNetErr := NetErr; NetClose; BufFree(B); Exit;
  End;
  R.N := 0;
  Repeat
    C := NetByte;
    If C < 0 Then Break;
    BufByte(R, C);
    If NetRxP < NetRxN Then
    Begin
      BufMem(R, @NetRx[NetRxP], NetRxN - NetRxP);
      NetRxP := NetRxN;
    End;
  Until BufOom;
  NetClose;
  BufFree(B);
  PS := FindPack(R, 0);
  If PS < 0 Then
  Begin
    If GitNetErr = '' Then GitNetErr := 'pas de pack dans la r'#130'ponse';
    Exit;
  End;
  GitFetchGit := True;
End;

{ recupere tout le depot distant Url dans le depot ouvert (GitDir) :
  pack indexe, references distantes dans RRefs (a ecrire par l'appelant) }
Function GitFetchAll(Url : String) : Boolean;
Var Body, R : TBuf; PS : LongInt; Er : String;
Begin
  GitFetchAll := False;
  BufInit(Body); BufInit(R);
  If StartsWith(LowStr(Url), 'git://') Then
  Begin
    If Not GitFetchGit(Url, R, PS) Then
    Begin
      BufFree(Body); BufFree(R);
      Exit;
    End;
  End
  Else
  Begin
    If Not GitDiscover(Url, 'git-upload-pack') Then
    Begin
      BufFree(Body); BufFree(R);
      Exit;
    End;
    PS := -1;
    If RRefs^.N > 0 Then
    Begin
      WantBody(Body);
      If Not HttpReq('POST', GitUrlBase(Url) + '/git-upload-pack',
           'Content-Type: application/x-git-upload-pack-request'#13#10 +
           'Accept: application/x-git-upload-pack-result'#13#10, Body, R) Then
      Begin
        GitNetErr := NetErr;
        BufFree(Body); BufFree(R);
        Exit;
      End;
      If HStatus <> 200 Then
      Begin
        GitNetErr := HttpErrText;
        BufFree(Body); BufFree(R);
        Exit;
      End;
      PS := FindPack(R, 0);
      If PS < 0 Then
      Begin
        If GitNetErr = '' Then GitNetErr := 'pas de pack dans la r'#130'ponse du serveur';
        BufFree(Body); BufFree(R);
        Exit;
      End;
    End;
  End;
  BufFree(Body);
  If PS >= 0 Then
  Begin
    Er := IndexPack(R, PS);
    If Er <> '' Then
    Begin
      GitNetErr := 'pack re'#135'u : ' + Er;
      BufFree(R);
      Exit;
    End;
    PacksOpen;
  End;
  BufFree(R);
  GitFetchAll := True;
End;

{ envoi : NRef references locales (noms, empreintes) vers Url ; Force :
  remplacer les branches distantes ; rapport dans PushReport }
Var
  PushReport : String;

Function GitPushRefs(Url : String; Var L : TRefs; Force : Boolean) : Boolean;
Var Body, R, Pk : TBuf; I, K, Pos : LongInt; Wants, Haves : TOidList; Old : TOid; S : String; Fl, First,
    Ok : Boolean;
Begin
  GitPushRefs := False;
  PushReport := '';
  If StartsWith(LowStr(Url), 'git://') Then
  Begin
    GitNetErr := 'envoi par git:// non pris en charge : utiliser http:// (compte du serveur)';
    Exit;
  End;
  If Not GitDiscover(Url, 'git-receive-pack') Then Exit;
  BufInit(Body); BufInit(R); BufInit(Pk);
  ListInit(Wants); ListInit(Haves);
  First := True;
  For I := 0 To L.N - 1 Do
  Begin
    K := RefsFind(RRefs^, L.Name[I]);
    If K >= 0 Then Old := RRefs^.Oid[K] Else Old := OidZero;
    If OidEq(Old, L.Oid[I]) Then Continue;
    If (K >= 0) And Not Force Then
      If Not ObjExists(Old) Then
      Begin
        GitNetErr := L.Name[I] + ' existe d'#130'j'#133' sur le serveur avec un autre historique ' +
          '(Options : remplacer les branches existantes)';
        BufFree(Body); BufFree(R); BufFree(Pk); ListFree(Wants); ListFree(Haves);
        Exit;
      End;
    If First Then PktAdd(Body, OidHex(Old) + ' ' + OidHex(L.Oid[I]) + ' ' + L.Name[I] + #0 +
      'report-status agent=git/2.47.0-vcsmig'#10)
    Else PktAdd(Body, OidHex(Old) + ' ' + OidHex(L.Oid[I]) + ' ' + L.Name[I] + #10);
    First := False;
    ListAdd(Wants, L.Oid[I]);
  End;
  If First Then
  Begin
    PushReport := 'd'#130'j'#133' '#133' jour';
    BufFree(Body); BufFree(R); BufFree(Pk); ListFree(Wants); ListFree(Haves);
    GitPushRefs := True;
    Exit;
  End;
  BufStr(Body, '0000');
  For I := 0 To RRefs^.N - 1 Do
    If ObjExists(RRefs^.Oid[I]) Then ListAdd(Haves, RRefs^.Oid[I]);
  SetInit(Sent, 4096); SetInit(Unin, 4096); ListInit(OutL);
  UpErr := '';
  Ok := Enumerate(Wants, Haves) And MakePack(Pk);
  SetFree(Sent); SetFree(Unin); ListFree(OutL);
  If Not Ok Then
  Begin
    GitNetErr := UpErr;
    BufFree(Body); BufFree(R); BufFree(Pk); ListFree(Wants); ListFree(Haves);
    Exit;
  End;
  BufMem(Body, Pk.P, Pk.N);
  BufFree(Pk);
  Ok := HttpReq('POST', GitUrlBase(Url) + '/git-receive-pack',
    'Content-Type: application/x-git-receive-pack-request'#13#10 +
    'Accept: application/x-git-receive-pack-result'#13#10, Body, R);
  BufFree(Body); ListFree(Wants); ListFree(Haves);
  If Not Ok Or (HStatus <> 200) Then
  Begin
    GitNetErr := HttpErrText;
    BufFree(R);
    Exit;
  End;
  Pos := 0; Ok := True;
  While PktNext(R, Pos, S, Fl) And Not Fl Do
  Begin
    If StartsWith(S, 'unpack ') And (S <> 'unpack ok') Then
    Begin
      Ok := False;
      GitNetErr := 'le serveur n''a pas pu d'#130'paqueter : ' + Copy(S, 8, 200);
    End
    Else If StartsWith(S, 'ng ') Then
    Begin
      Ok := False;
      GitNetErr := 'refus'#130' : ' + Copy(S, 4, 200);
    End;
    If Length(PushReport) < 200 Then PushReport := PushReport + S + '; ';
  End;
  BufFree(R);
  GitPushRefs := Ok;
End;

{ ==================================================================== }
{ Projet de migration : source, destination, options ; journal et      }
{ avancement ; ce que montrent les deux panneaux                        }
{ ==================================================================== }

Const
  VkNone = 0; VkGitHub = 1; VkGitLab = 2; VkOs2Git = 3; VkGit = 4; VkSvn = 5; VkHg = 6; VkCvs = 7;
  VkLast = 7;
  MaxShow = 1500;                      { revisions montrees par panneau }
  MaxBr = 200;

Type
  TEnd = Record
    Kind : LongInt;
    Url : String;                      { adresse ou chemin }
    User : String[100];
    Pass : String[100];                { jeton ou mot de passe : memoire seulement }
    Branch : String[100];              { branches a migrer ('' : toutes) }
    Module : String[80];               { CVS : module }
    Layout : Boolean;                  { SVN : trunk/branches/tags }
    Bare : Boolean;                    { Git (destination) : depot nu }
  End;

  TSide = Record
    Title : String[80];                { ligne d'en-tete du panneau }
    Info : String[120];                { resume }
    RevN : LongInt;                    { revisions en tout }
    N : LongInt;                       { revisions montrees }
    Id : Array[0..MaxShow - 1] Of String[12];
    Who : Array[0..MaxShow - 1] Of String[24];
    When : Array[0..MaxShow - 1] Of LongInt;
    Subj : Array[0..MaxShow - 1] Of String[60];
    BrN : LongInt;
    BrName : Array[0..MaxBr - 1] Of String[60];
    BrKind : Array[0..MaxBr - 1] Of Char;   { B branche, T etiquette }
    Ok : Boolean;
  End;
  PSide = ^TSide;

Var
  Src, Dst : TEnd;
  SSide, DSide : PSide;
  OptFilesOnly : Boolean;              { fichiers seulement (dernier etat) }
  OptTags : Boolean;                   { etiquettes }
  OptProv : Boolean;                   { revision d'origine dans le message }
  OptOrigMsg : Boolean;                { SVN destination : auteur et date d'origine dans le message }
  OptForce : Boolean;                  { envoi : remplacer les branches distantes }
  OptMainBr : String[60];              { branche principale (SVN trunk, CVS MAIN, Mercurial default) }
  OptMaxRev : LongInt;                 { 0 : toutes }
  WorkDir : String;                    { dossier de travail (C:\VCSMIG\TRAVAIL) }
  ProjFile : String;                   { projet ouvert }
  AuthFile : String;                   { fichier de correspondance des auteurs }
  { journal }
  LogRing : Array[0..63] Of String[120];
  LogSeq : LongInt;
  LogFile : String;
  LogToStd : Boolean;                  { mode ligne de commande : aussi sur la sortie }
  LogCom1 : Boolean;                   { /TEST : aussi sur COM1 }
  { avancement }
  ProgCur, ProgMax : LongInt;
  ProgText : String[100];
  MigBusy : Boolean;
  MigResult : String[160];
  MigOk : Boolean;
  StatRevs, StatFiles, StatBranches, StatTags : LongInt;

Function KindName(K : LongInt) : String;
Begin
  Case K Of
    VkGitHub : KindName := 'GitHub';
    VkGitLab : KindName := 'GitLab';
    VkOs2Git : KindName := 'Serveur Git d''OS2-Zero';
    VkGit : KindName := 'Git';
    VkSvn : KindName := 'SVN (Subversion)';
    VkHg : KindName := 'Mercurial';
    VkCvs : KindName := 'CVS';
  Else
    KindName := '(aucun)';
  End;
End;

{ mot de la ligne de commande et des projets }
Function KindWord(K : LongInt) : String;
Begin
  Case K Of
    VkGitHub : KindWord := 'github';
    VkGitLab : KindWord := 'gitlab';
    VkOs2Git : KindWord := 'os2git';
    VkGit : KindWord := 'git';
    VkSvn : KindWord := 'svn';
    VkHg : KindWord := 'hg';
    VkCvs : KindWord := 'cvs';
  Else
    KindWord := '';
  End;
End;

Function KindOfWord(S : String) : LongInt;
Var K : LongInt;
Begin
  S := LowStr(S);
  KindOfWord := VkNone;
  For K := 1 To VkLast Do If KindWord(K) = S Then KindOfWord := K;
  If (S = 'mercurial') Then KindOfWord := VkHg;
  If (S = 'subversion') Then KindOfWord := VkSvn;
End;

{ ligne au port serie COM1 (essais) }
Procedure Com1(S : String);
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

{ une ligne du journal : fenetre, fichier VCSMIG.LOG, sortie (ligne de
  commande), COM1 (/TEST). Jamais de mot de passe ni de jeton. }
Procedure LogMsg(S : String);
Var H : LongInt; L : String;
Begin
  LogRing[LogSeq And 63] := Copy(S, 1, 120);
  Inc(LogSeq);
  If LogFile <> '' Then
    If POpenWrite(LogFile, True, H) Then
    Begin
      L := HourStr + ' ' + S + #13#10;
      Dummy := PWrite(H, @L[1], Length(L));
      PClose(H);
    End;
  {$IFDEF OS2PC}
  If LogToStd Then WriteLn(S);
  {$ELSE}
  If LogToStd Then WriteLn(CpToU8(S));       { terminal de Linux en UTF-8 }
  {$ENDIF}
  If LogCom1 Then Com1('VCSMIG : ' + S);
End;

Procedure Prog(Cur, Max : LongInt; T : String);
Begin
  ProgCur := Cur; ProgMax := Max;
  If T <> '' Then ProgText := Copy(T, 1, 100);
End;

Procedure SideClear(P : PSide; T : String);
Begin
  P^.Title := Copy(T, 1, 80);
  P^.Info := '';
  P^.RevN := 0; P^.N := 0; P^.BrN := 0; P^.Ok := False;
End;

Procedure SideRev(P : PSide; Id, Who : String; When : LongInt; Subj : String);
Begin
  Inc(P^.RevN);
  If P^.N >= MaxShow Then Exit;
  P^.Id[P^.N] := Copy(Id, 1, 12);
  P^.Who[P^.N] := Copy(Who, 1, 24);
  P^.When[P^.N] := When;
  P^.Subj[P^.N] := Copy(Subj, 1, 60);
  Inc(P^.N);
End;

Procedure SideBr(P : PSide; Nm : String; K : Char);
Begin
  If P^.BrN >= MaxBr Then Exit;
  P^.BrName[P^.BrN] := Copy(Nm, 1, 60);
  P^.BrKind[P^.BrN] := K;
  Inc(P^.BrN);
End;

{ chemin local (pas une URL) }
Function IsLocalPath(S : String) : Boolean;
Begin
  IsLocalPath := Pos('://', S) = 0;
End;

Function DirOf(S : String) : String;
Begin
  While (Length(S) > 3) And ((S[Length(S)] = '\') Or (S[Length(S)] = '/')) Do Delete(S, Length(S), 1);
  {$IFNDEF OS2PC}
  S := ReplChar(S, '/', '\');
  {$ENDIF}
  DirOf := S;
End;

{ dernier element d'un chemin ou d'une URL, sans .git }
Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  While (S <> '') And ((S[Length(S)] = '/') Or (S[Length(S)] = '\')) Do Delete(S, Length(S), 1);
  K := Length(S);
  While (K > 0) And (S[K] <> '/') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  S := Copy(S, K + 1, 255);
  If LowStr(Copy(S, Length(S) - 3, 4)) = '.git' Then S := Copy(S, 1, Length(S) - 4);
  BaseName := S;
End;

{ URL de git d'une source ou destination de type GitHub, GitLab, Serveur
  Git d'OS2-Zero : "proprietaire/depot" est complete }
Function GitUrlOf(Var E : TEnd) : String;
Var S : String;
Begin
  S := Trim(E.Url);
  If (E.Kind = VkGitHub) And (Pos('://', S) = 0) And (Pos(':', S) = 0) Then S := 'https://github.com/' + S;
  If (E.Kind = VkGitLab) And (Pos('://', S) = 0) And (Pos(':', S) = 0) Then S := 'https://gitlab.com/' + S;
  If (E.Kind = VkOs2Git) And (Pos('://', S) = 0) And (Pos(':', S) = 0) And (Pos('\', S) = 0) Then
    S := 'http://localhost:8080/' + S;
  If (Pos('://', S) > 0) And (E.Kind In [VkGitHub, VkGitLab]) And (LowStr(Copy(S, Length(S) - 3, 4)) <> '.git') Then
    S := S + '.git';
  If (E.Kind = VkOs2Git) And (Pos('://', S) > 0) And (LowStr(Copy(S, Length(S) - 3, 4)) <> '.git') Then
    S := S + '.git';
  GitUrlOf := S;
End;

{ identifiants pour HttpReq : ceux du panneau, sinon GITHUB_TOKEN,
  GITLAB_TOKEN, GIT_USERNAME / GIT_PASSWORD (jamais ecrits nulle part) }
Procedure UseCreds(Var E : TEnd);
Begin
  HUser := E.User; HPass := E.Pass;
  If HPass = '' Then
  Begin
    If E.Kind = VkGitHub Then HPass := PEnv('GITHUB_TOKEN');
    If E.Kind = VkGitLab Then HPass := PEnv('GITLAB_TOKEN');
    If HPass = '' Then HPass := PEnv('GIT_PASSWORD');
  End;
  If HUser = '' Then HUser := PEnv('GIT_USERNAME');
  If (HUser = '') And (HPass <> '') Then
  Begin
    If E.Kind = VkGitLab Then HUser := 'oauth2' Else HUser := 'x-access-token';
  End;
End;

{ ==================================================================== }
{ Depots Git locaux : creation, references, historique, copie des      }
{ objets, reecriture des auteurs, extraction des fichiers (index)       }
{ ==================================================================== }

{ dossier .git d'un depot (Path\.git, ou Path lui-meme s'il est nu) }
Function FindGitDir(Path : String) : String;
Begin
  Path := DirOf(Path);
  FindGitDir := '';
  If PIsDir(Path + '\.git') And PIsFile(Path + '\.git\HEAD') Then FindGitDir := Path + '\.git'
  Else If PIsFile(Path + '\HEAD') And PIsDir(Path + '\objects') Then FindGitDir := Path;
End;

Procedure OpenGit(Dir : String);
Begin
  GitDir := Dir;
  PacksOpen;
End;

{ cree un depot (Bare : nu) ; rend le dossier .git }
Function GitInit(Path : String; Bare : Boolean; Branch, RealName : String) : String;
Var G, C : String;
Begin
  Path := DirOf(Path);
  If Bare Then G := Path Else G := Path + '\.git';
  MkDirs(G + '\objects\pack');
  PMkDir(G + '\objects\info');
  MkDirs(G + '\refs\heads');
  PMkDir(G + '\refs\tags');
  PMkDir(G + '\info');
  If Not PIsFile(G + '\HEAD') Then Dummy := Ord(FileSaveStr(G + '\HEAD', 'ref: refs/heads/' + Branch + #10));
  If Not PIsFile(G + '\config') Then
  Begin
    C := '[core]'#10#9'repositoryformatversion = 0'#10#9'filemode = false'#10;
    If Bare Then C := C + #9'bare = true'#10 Else C := C + #9'bare = false'#10#9'logallrefupdates = true'#10;
    If RealName <> '' Then C := C + '[gitsrv]'#10#9'name = ' + RealName + #10;
    Dummy := Ord(FileSaveStr(G + '\config', C));
  End;
  If Not PIsFile(G + '\description') Then
    Dummy := Ord(FileSaveStr(G + '\description', 'D'#130'p'#147't migr'#130' par VCSMIG (OS2-Zero)'#10));
  GitInit := G;
End;

{ ecrit les references L dans packed-refs (en plus de celles qui y
  sont) ; les references libres du meme nom sont retirees }
Function RefsWriteAll(Var L : TRefs) : Boolean;
Var Old : PRefs; I : LongInt; B : TBuf;
Begin
  New(Old);
  RefsLoad(Old^);
  For I := 0 To L.N - 1 Do RefsAdd(Old^, L.Name[I], L.Oid[I]);
  RefsSort(Old^);
  BufInit(B);
  BufStr(B, '# pack-refs with: sorted '#10);
  For I := 0 To Old^.N - 1 Do BufStr(B, OidHex(Old^.Oid[I]) + ' ' + Old^.Name[I] + #10);
  RefsWriteAll := FileSave(GitDir + '\packed-refs', B.P, B.N);
  BufFree(B);
  For I := 0 To L.N - 1 Do
    If PIsFile(RefPath(L.Name[I])) Then Dummy := Ord(PDelete(RefPath(L.Name[I])));
  Dispose(Old);
End;

Procedure HeadSet(Branch : String);
Begin
  Dummy := Ord(FileSaveStr(GitDir + '\HEAD', 'ref: refs/heads/' + Branch + #10));
End;

{ references a migrer : branches et etiquettes (filtre : liste separee
  par des virgules, '' : toutes) }
Function BranchWanted(Nm, Filter : String) : Boolean;
Var F, One : String;
Begin
  BranchWanted := True;
  If Trim(Filter) = '' Then Exit;
  If Not StartsWith(Nm, 'refs/heads/') Then Exit;
  Nm := Copy(Nm, 12, 120);
  F := Filter;
  While F <> '' Do
  Begin
    One := Trim(CutField(F, ','));
    If (One = Nm) Or (One = '*') Then Exit;
  End;
  BranchWanted := False;
End;

{ --- historique (panneaux) --- }
Type
  TCList = Record
    H : TOidList;
    T : PLongs;
    Cap : LongInt;
  End;

{ commits atteints depuis les references, les plus recents d'abord }
Procedure GitShow(P : PSide; Var L : TRefs);
Var Seen : TOidSet; Q : TOidList; Tm : PLongs; TCap, I, J, K, Best : LongInt; D : TBuf; C : TCInfo;
    Ord_ : PLongs; X : LongInt; H : TOid;
Begin
  P^.RevN := 0; P^.N := 0;
  For I := 0 To L.N - 1 Do
  Begin
    If StartsWith(L.Name[I], 'refs/heads/') Then SideBr(P, Copy(L.Name[I], 12, 100), 'B')
    Else If StartsWith(L.Name[I], 'refs/tags/') Then SideBr(P, Copy(L.Name[I], 11, 100), 'T');
  End;
  SetInit(Seen, 1024); ListInit(Q); BufInit(D);
  TCap := 0; Tm := Nil;
  For I := 0 To L.N - 1 Do
    If StartsWith(L.Name[I], 'refs/heads/') Or StartsWith(L.Name[I], 'refs/tags/') Then
      If SetAdd(Seen, L.Oid[I], 0) Then ListAdd(Q, L.Oid[I]);
  I := 0;
  While (I < Q.N) And Not MigStop Do
  Begin
    H := Q.A^[I];
    If ObjRead(H, K, D) Then
    Begin
      If K = OtTag Then
      Begin
        If TagTarget(D, H, K) Then
          If SetAdd(Seen, H, 0) Then ListAdd(Q, H);
        Q.A^[I] := OidZero;
      End
      Else If K = OtCommit Then
      Begin
        CommitParseInfo(D, C);
        For J := 0 To C.NPar - 1 Do
          If SetAdd(Seen, C.Par[J], 0) Then ListAdd(Q, C.Par[J]);
      End
      Else Q.A^[I] := OidZero;
    End
    Else Q.A^[I] := OidZero;
    Inc(I);
    Breathe(512);
  End;
  { temps des commits, puis tri (les MaxShow plus recents) }
  GetMem(Tm, (Q.N + 1) * 4); GetMem(Ord_, (Q.N + 1) * 4);
  X := 0;
  For I := 0 To Q.N - 1 Do
    If Not OidIsZero(Q.A^[I]) Then
      If CommitRead(Q.A^[I], C, D) Then
      Begin
        Tm^[X] := C.CTime; Ord_^[X] := I;
        Inc(X);
      End;
  P^.RevN := 0;
  For J := 0 To X - 1 Do
  Begin
    If J < MaxShow Then
    Begin
      Best := J;
      For K := J + 1 To X - 1 Do If Tm^[K] > Tm^[Best] Then Best := K;
      K := Tm^[J]; Tm^[J] := Tm^[Best]; Tm^[Best] := K;
      K := Ord_^[J]; Ord_^[J] := Ord_^[Best]; Ord_^[Best] := K;
      If CommitRead(Q.A^[Ord_^[J]], C, D) Then
        SideRev(P, Copy(OidHex(Q.A^[Ord_^[J]]), 1, 7), U8ToCp(C.AName), C.ATime, U8ToCp(C.Subject));
    End
    Else Inc(P^.RevN);
    If (J And 63) = 0 Then Breathe(65536);
  End;
  FreeMem(Tm, (Q.N + 1) * 4); FreeMem(Ord_, (Q.N + 1) * 4);
  SetFree(Seen); ListFree(Q); BufFree(D);
  If TCap < 0 Then TCap := 0;
End;

{ --- copie des objets d'un depot local (GitDir) dans le pack en cours --- }
Function CopyObjects(Var L : TRefs) : Boolean;
Var Wants, Haves : TOidList; I, T : LongInt; Ok : Boolean; D : TBuf; H : TOid;
Begin
  CopyObjects := False;
  ListInit(Wants); ListInit(Haves);
  For I := 0 To L.N - 1 Do ListAdd(Wants, L.Oid[I]);
  SetInit(Sent, 4096); SetInit(Unin, 64); ListInit(OutL);
  UpErr := '';
  LogMsg('Inventaire des objets (commits, arbres, fichiers)...');
  If Not Enumerate(Wants, Haves) Then
  Begin
    LogMsg('Erreur : ' + UpErr);
    SetFree(Sent); SetFree(Unin); ListFree(OutL); ListFree(Wants); ListFree(Haves);
    Exit;
  End;
  LogMsg(IStr(OutL.N) + ' objet(s) '#133' copier.');
  BufInit(D);
  Ok := True;
  For I := 0 To OutL.N - 1 Do
  Begin
    If MigStop Then
    Begin
      Ok := False;
      Break;
    End;
    If Not ObjRead(OutL.A^[I], T, D) Then
    Begin
      LogMsg('Erreur : objet illisible ' + OidHex(OutL.A^[I]) + ' (' + ObjErr + ')');
      Ok := False;
      Break;
    End;
    If Not ObjPutBuf(T, D, H) Then
    Begin
      LogMsg('Erreur : ' + PendErr);
      Ok := False;
      Break;
    End;
    If T = OtCommit Then Inc(StatRevs);
    If (I And 63) = 0 Then Prog(I, OutL.N, 'Copie des objets');
  End;
  CopyObjects := Ok And Not MigStop;
  BufFree(D);
  SetFree(Sent); SetFree(Unin); ListFree(OutL); ListFree(Wants); ListFree(Haves);
End;

{ --- reecriture des auteurs (correspondance) dans le depot ouvert --- }

Var
  RwMap : TOidSet;                     { ancien -> rang dans RwNew }
  RwNew : TOidList;

Function RwGet(Const H : TOid; Var N : TOid) : Boolean;
Var V : LongInt; Ok : Boolean;
Begin
  Ok := SetGet(RwMap, H, V);
  RwGet := Ok;
  If Ok Then N := RwNew.A^[V];
End;

Procedure RwSet(Const H, N : TOid);
Begin
  If SetAdd(RwMap, H, RwNew.N) Then ListAdd(RwNew, N);
End;

{ commit H reecrit (ses parents le sont deja) }
Function RewriteOne(Const H : TOid; Var NH : TOid) : Boolean;
Var D, O : TBuf; P, Q : LongInt; S, Nm, Ml, Nm2, Ml2 : String; T, Tz : LongInt; Px, Pn : TOid; Changed,
    InSig : Boolean;
Begin
  RewriteOne := False;
  BufInit(D); BufInit(O);
  If Not ObjRead(H, T, D) Or (T <> OtCommit) Then
  Begin
    BufFree(D);
    Exit;
  End;
  P := 0; Changed := False; InSig := False;
  While P < D.N Do
  Begin
    Q := P;
    While (Q < D.N) And (D.P^[Q] <> 10) Do Inc(Q);
    If Q = P Then Break;                { ligne vide : message }
    S := BufStrAt(D, P, MinI(Q - P, 255));
    If InSig And (S <> '') And (S[1] = ' ') Then
    Begin
      P := Q + 1;
      Continue;
    End;
    InSig := False;
    If StartsWith(S, 'parent ') And OidParse(Copy(S, 8, 40), Px) Then
    Begin
      If RwGet(Px, Pn) Then
      Begin
        If Not OidEq(Px, Pn) Then Changed := True;
        BufStr(O, 'parent ' + OidHex(Pn) + #10);
      End
      Else BufStr(O, S + #10);
    End
    Else If StartsWith(S, 'author ') Or StartsWith(S, 'committer ') Then
    Begin
      If S[1] = 'a' Then PersonParse(Copy(S, 8, 255), Nm, Ml, T, Tz)
      Else PersonParse(Copy(S, 11, 255), Nm, Ml, T, Tz);
      AuthResolve(Nm, Ml, 'inconnu', Nm2, Ml2);
      If (Nm2 <> Nm) Or (Ml2 <> Ml) Then Changed := True;
      If S[1] = 'a' Then BufStr(O, 'author ') Else BufStr(O, 'committer ');
      BufStr(O, PersonLine(Nm2, Ml2, T, Tz) + #10);
    End
    Else If StartsWith(S, 'gpgsig') Then
    Begin
      { signature : n'est plus valable apres la reecriture }
      InSig := True;
    End
    Else BufMem(O, @D.P^[P], Q - P + 1);
    P := Q + 1;
  End;
  If Not Changed Then
  Begin
    NH := H;
    RewriteOne := True;
  End
  Else
  Begin
    If P < D.N Then BufMem(O, @D.P^[P], D.N - P);
    RewriteOne := ObjPutBuf(OtCommit, O, NH);
  End;
  BufFree(D); BufFree(O);
End;

{ reecrit l'historique de L (commits, etiquettes annotees) ; L est mis a jour }
Function RewriteRefs(Var L : TRefs) : Boolean;
Var Stack : TOidList; Done : TOidSet; I, J, T, Cnt : LongInt; H, NH, Tg : TOid; D, O : TBuf; C : TCInfo;
    Ready : Boolean; P, Q : LongInt; S : String;
Begin
  RewriteRefs := False;
  SetInit(RwMap, 4096); ListInit(RwNew); SetInit(Done, 4096); ListInit(Stack);
  BufInit(D); BufInit(O);
  Cnt := 0;
  For I := 0 To L.N - 1 Do
  Begin
    H := L.Oid[I];
    If ObjRead(H, T, D) And (T = OtTag) Then
      If Not TagTarget(D, H, T) Then Continue;
    If Not ObjRead(H, T, D) Or (T <> OtCommit) Then Continue;
    ListAdd(Stack, H);
    While (Stack.N > 0) And Not MigStop Do
    Begin
      H := Stack.A^[Stack.N - 1];
      If SetHas(Done, H) Then
      Begin
        Dec(Stack.N);
        Continue;
      End;
      If Not CommitRead(H, C, D) Then
      Begin
        Dec(Stack.N);
        Continue;
      End;
      Ready := True;
      For J := 0 To C.NPar - 1 Do
        If Not SetHas(Done, C.Par[J]) Then
        Begin
          ListAdd(Stack, C.Par[J]);
          Ready := False;
        End;
      If Not Ready Then Continue;
      Dec(Stack.N);
      If Not RewriteOne(H, NH) Then
      Begin
        LogMsg('Erreur : r'#130#130'criture de ' + OidHex(H));
        Exit;
      End;
      RwSet(H, NH);
      Dummy := Ord(SetAdd(Done, H, 0));
      Inc(Cnt);
      If (Cnt And 31) = 0 Then Prog(Cnt, 0, 'Correspondance des auteurs : ' + IStr(Cnt) + ' commit(s)');
    End;
  End;
  { references }
  For I := 0 To L.N - 1 Do
  Begin
    H := L.Oid[I];
    If ObjRead(H, T, D) And (T = OtTag) Then
    Begin
      { etiquette annotee : objet et etiqueteur reecrits }
      If TagTarget(D, Tg, T) And RwGet(Tg, NH) And Not OidEq(Tg, NH) Then
      Begin
        O.N := 0;
        P := 0;
        While P < D.N Do
        Begin
          Q := P;
          While (Q < D.N) And (D.P^[Q] <> 10) Do Inc(Q);
          S := BufStrAt(D, P, MinI(Q - P, 255));
          If StartsWith(S, 'object ') Then BufStr(O, 'object ' + OidHex(NH) + #10)
          Else BufMem(O, @D.P^[P], MinI(Q - P + 1, D.N - P));
          P := Q + 1;
          If S = '' Then Break;
        End;
        If P < D.N Then BufMem(O, @D.P^[P], D.N - P);
        If ObjPutBuf(OtTag, O, NH) Then L.Oid[I] := NH;
      End;
    End
    Else If RwGet(H, NH) Then L.Oid[I] := NH;
  End;
  LogMsg('Correspondance des auteurs : ' + IStr(Cnt) + ' commit(s) relus.');
  BufFree(D); BufFree(O);
  SetFree(RwMap); ListFree(RwNew); SetFree(Done); ListFree(Stack);
  RewriteRefs := Not MigStop;
End;

{ --- extraction des fichiers d'un arbre dans un dossier, et index --- }

Var
  IxB : TBuf;                          { entrees de l'index }
  IxN : LongInt;

Procedure IxAdd(Const Path : String; Mode, Size : LongInt; Const H : TOid);
Var K, L : LongInt;
Begin
  For K := 1 To 4 Do PutBE32(IxB, 0);  { ctime, mtime (0 : git relit le fichier) }
  PutBE32(IxB, 0); PutBE32(IxB, 0);    { dev, ino }
  PutBE32(IxB, Mode);
  PutBE32(IxB, 0); PutBE32(IxB, 0);    { uid, gid }
  PutBE32(IxB, Size);
  BufOid(IxB, H);
  L := MinI(Length(Path), $FFF);
  BufByte(IxB, L Shr 8); BufByte(IxB, L And 255);
  BufStr(IxB, Path);
  { 62 + longueur, complete de 1 a 8 octets nuls (multiple de 8) }
  K := 62 + Length(Path);
  Repeat
    BufByte(IxB, 0);
    Inc(K);
  Until (K Mod 8) = 0;
  Inc(IxN);
End;

Function CheckoutTree(Const T : TOid; Dir, Pre : String; Depth : LongInt) : Boolean;
Var D, F : TBuf; Ty, Pos, Md : LongInt; Nm, P : String; E : TOid;
Begin
  CheckoutTree := False;
  If Depth > 60 Then Exit;
  BufInit(D); BufInit(F);
  If Not ObjRead(T, Ty, D) Or (Ty <> OtTree) Then
  Begin
    BufFree(D);
    Exit;
  End;
  PMkDir(Dir);
  Pos := 0;
  While TreeNext(D, Pos, Md, Nm, E) Do
  Begin
    If MigStop Then Break;
    If Pre = '' Then P := Nm Else P := Pre + '/' + Nm;
    If (Md And $F000) = $4000 Then
    Begin
      If Not CheckoutTree(E, Dir + '\' + DiskName(Nm), P, Depth + 1) Then
      Begin
        BufFree(D); BufFree(F);
        Exit;
      End;
    End
    Else If (Md And $F000) <> $E000 Then
    Begin
      If ObjRead(E, Ty, F) Then
      Begin
        If Not FileSave(Dir + '\' + DiskName(Nm), F.P, F.N) Then
          LogMsg('Attention : impossible d'''#130'crire ' + Dir + '\' + DiskName(Nm));
        IxAdd(P, Md, F.N, E);
        Inc(StatFiles);
      End;
    End;
  End;
  BufFree(D); BufFree(F);
  CheckoutTree := True;
End;

{ fichiers du commit H dans Work (dossier du depot non nu) et index }
Function Checkout(Const H : TOid; Work : String) : Boolean;
Var C : TCInfo; D, B : TBuf; Sh : TSha1; Hs : TOid;
Begin
  Checkout := False;
  BufInit(D);
  If Not CommitRead(H, C, D) Then
  Begin
    BufFree(D);
    Exit;
  End;
  BufFree(D);
  BufInit(IxB); IxN := 0;
  StatFiles := 0;
  If Not CheckoutTree(C.Tree, DirOf(Work), '', 0) Then
  Begin
    BufFree(IxB);
    Exit;
  End;
  BufInit(B);
  BufStr(B, 'DIRC'); PutBE32(B, 2); PutBE32(B, IxN);
  BufMem(B, IxB.P, IxB.N);
  Sha1Init(Sh);
  Sha1Upd(Sh, B.P, B.N);
  Sha1Final(Sh, Hs);
  BufOid(B, Hs);
  Checkout := FileSave(GitDir + '\index', B.P, B.N);
  BufFree(B); BufFree(IxB);
End;

{ ==================================================================== }
{ SVN : protocole ra_svn de svnserve (svn://) ; elements ( ... ),       }
{ nombres, mots et chaines "longueur:octets" ; repris de Zero SVN       }
{ (SVN.PAS, partie 7) en chaines courtes et tampons                     }
{ ==================================================================== }

Const
  IkNum = 0; IkStr = 1; IkWord = 2; IkList = 3;
  MaxNode = 65536;

Type
  TNodes = Record
    K : Array[0..MaxNode - 1] Of Byte;
    V : Array[0..MaxNode - 1] Of LongInt;      { nombre, ou position de la chaine }
    L : Array[0..MaxNode - 1] Of LongInt;      { longueur de la chaine }
    First, Next : Array[0..MaxNode - 1] Of LongInt;
  End;
  PNodes = ^TNodes;

Var
  Nd : PNodes;
  NdN : LongInt;
  NdPool : TBuf;                       { octets des chaines }
  RsErr : String;
  SvnRoot : String;                    { URL de la racine du depot }
  SvnUuid : String[60];
  SvnSess : String;                    { URL de la session }
  SvnCaps : String;

Function NdNew(K : LongInt) : LongInt;
Begin
  NdNew := -1;
  If NdN >= MaxNode Then Exit;
  Nd^.K[NdN] := K; Nd^.V[NdN] := 0; Nd^.L[NdN] := 0; Nd^.First[NdN] := -1; Nd^.Next[NdN] := -1;
  NdNew := NdN;
  Inc(NdN);
End;

Procedure RsReset;
Begin
  NdN := 0;
  NdPool.N := 0;
End;

Function RsSkipWs : LongInt;
Var C : LongInt;
Begin
  Repeat
    C := NetByte;
  Until (C <> 32) And (C <> 10) And (C <> 13) And (C <> 9);
  RsSkipWs := C;
End;

{ lit un element ; rend son noeud (-1 : connexion perdue ou erreur) }
Function RsItem(C : LongInt) : LongInt;
Var N, X, Last, V, K, R : LongInt;
Begin
  RsItem := -1;
  If C < 0 Then
  Begin
    RsErr := 'connexion perdue avec svnserve';
    Exit;
  End;
  If C = Ord('(') Then
  Begin
    N := NdNew(IkList);
    If N < 0 Then Begin RsErr := 'r'#130'ponse trop grande'; Exit; End;
    Last := -1;
    Repeat
      C := RsSkipWs;
      If C < 0 Then
      Begin
        RsErr := 'connexion perdue avec svnserve';
        Exit;
      End;
      If C = Ord(')') Then Break;
      X := RsItem(C);
      If X < 0 Then Exit;
      If Last < 0 Then Nd^.First[N] := X Else Nd^.Next[Last] := X;
      Last := X;
    Until False;
    RsItem := N;
    Exit;
  End;
  If (C >= 48) And (C <= 57) Then
  Begin
    V := 0;
    While (C >= 48) And (C <= 57) Do
    Begin
      If V < 200000000 Then V := V * 10 + (C - 48);
      C := NetByte;
    End;
    If C = Ord(':') Then
    Begin
      N := NdNew(IkStr);
      If N < 0 Then Exit;
      Nd^.V[N] := NdPool.N; Nd^.L[N] := V;
      While V > 0 Do
      Begin
        If NetRxP >= NetRxN Then
        Begin
          R := NetByte;
          If R < 0 Then
          Begin
            RsErr := 'connexion perdue avec svnserve';
            Exit;
          End;
          BufByte(NdPool, R);
          Dec(V);
          Continue;
        End;
        K := MinI(V, NetRxN - NetRxP);
        BufMem(NdPool, @NetRx[NetRxP], K);
        NetRxP := NetRxP + K;
        V := V - K;
      End;
      RsItem := N;
      Exit;
    End;
    N := NdNew(IkNum);
    If N < 0 Then Exit;
    Nd^.V[N] := V;
    RsItem := N;
    Exit;
  End;
  If ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Then
  Begin
    N := NdNew(IkWord);
    If N < 0 Then Exit;
    Nd^.V[N] := NdPool.N;
    While ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122)) Or ((C >= 48) And (C <= 57)) Or (C = 45) Do
    Begin
      BufByte(NdPool, C);
      C := NetByte;
    End;
    Nd^.L[N] := NdPool.N - Nd^.V[N];
    RsItem := N;
    Exit;
  End;
  RsErr := 'donn'#130'es r'#130'seau mal form'#130'es (svnserve)';
End;

Function RsRead : LongInt;
Begin
  RsReset;
  RsRead := RsItem(RsSkipWs);
End;

Function ItAt(N, I : LongInt) : LongInt;
Var X : LongInt;
Begin
  ItAt := -1;
  If (N < 0) Or (Nd^.K[N] <> IkList) Then Exit;
  X := Nd^.First[N];
  While (X >= 0) And (I > 0) Do
  Begin
    X := Nd^.Next[X];
    Dec(I);
  End;
  ItAt := X;
End;

Function ItCount(N : LongInt) : LongInt;
Var X, C : LongInt;
Begin
  C := 0;
  If (N >= 0) And (Nd^.K[N] = IkList) Then
  Begin
    X := Nd^.First[N];
    While X >= 0 Do
    Begin
      Inc(C);
      X := Nd^.Next[X];
    End;
  End;
  ItCount := C;
End;

Function NdStr(X : LongInt) : String;
Var S : String; L : LongInt;
Begin
  S := '';
  If (X >= 0) And ((Nd^.K[X] = IkStr) Or (Nd^.K[X] = IkWord)) Then
  Begin
    L := MinI(Nd^.L[X], 255);
    If L > 0 Then Move(NdPool.P^[Nd^.V[X]], S[1], L);
    S[0] := Chr(L);
  End;
  NdStr := S;
End;

Function ItStr(N, I : LongInt) : String;
Begin
  ItStr := NdStr(ItAt(N, I));
End;

Function ItNum(N, I : LongInt) : LongInt;
Var X : LongInt;
Begin
  X := ItAt(N, I);
  If (X >= 0) And (Nd^.K[X] = IkNum) Then ItNum := Nd^.V[X] Else ItNum := -1;
End;

{ chaine complete (peut depasser 255 octets) ajoutee a B }
Procedure ItBuf(N, I : LongInt; Var B : TBuf);
Var X : LongInt;
Begin
  X := ItAt(N, I);
  If (X >= 0) And (Nd^.K[X] = IkStr) And (Nd^.L[X] > 0) Then BufMem(B, @NdPool.P^[Nd^.V[X]], Nd^.L[X]);
End;

{ ( ?x ) }
Function ItOptStr(N, I : LongInt) : String;
Begin
  ItOptStr := ItStr(ItAt(N, I), 0);
End;

{ --- ecriture --- }
Function RsS(Const S : String) : String;
Begin
  RsS := IStr(Length(S)) + ':' + S + ' ';
End;

Function RsOptRev(R : LongInt) : String;
Begin
  If R >= 0 Then RsOptRev := '( ' + IStr(R) + ' ) ' Else RsOptRev := '( ) ';
End;

Function RsSend(S : String) : Boolean;
Var Ok : Boolean;
Begin
  Ok := NetSendStr(S);
  RsSend := Ok;
  If Not Ok Then RsErr := NetErr;
End;

{ ( failure ( ( code message fichier ligne ) ... ) ) -> RsErr }
Procedure RsFail(P : LongInt);
Var L, E, K : LongInt; M : String;
Begin
  L := ItAt(P, 1);
  M := '';
  For K := 0 To ItCount(L) - 1 Do
  Begin
    E := ItAt(L, K);
    If ItStr(E, 1) <> '' Then
    Begin
      If M <> '' Then M := M + ' ; ';
      M := M + ItStr(E, 1);
    End;
  End;
  If M = '' Then M := 'erreur inconnue du serveur';
  RsErr := 'svnserve : ' + U8ToCp(Copy(M, 1, 200));
End;

{ reponse ( success ( params ) ) ; rend le noeud des parametres, -1 sinon }
Function RsResp : LongInt;
Var P : LongInt;
Begin
  RsResp := -1;
  P := RsRead;
  If P < 0 Then Exit;
  If ItStr(P, 0) = 'failure' Then
  Begin
    RsFail(P);
    Exit;
  End;
  If ItStr(P, 0) <> 'success' Then
  Begin
    RsErr := 'r'#130'ponse inattendue de svnserve';
    Exit;
  End;
  RsResp := ItAt(P, 1);
End;

{ demande d'authentification ( ( mecanismes ) domaine ) avant chaque reponse }
Function RsAuth : Boolean;
Var P, M, K : LongInt; Anon, Cram : Boolean; Ch : String;
Begin
  RsAuth := False;
  P := RsResp;
  If P < 0 Then Exit;
  M := ItAt(P, 0);
  If ItCount(M) = 0 Then
  Begin
    RsAuth := True;
    Exit;
  End;
  Anon := False; Cram := False;
  For K := 0 To ItCount(M) - 1 Do
  Begin
    If ItStr(M, K) = 'ANONYMOUS' Then Anon := True;
    If ItStr(M, K) = 'CRAM-MD5' Then Cram := True;
  End;
  If Anon And ((HUser = '') Or Not Cram) Then
  Begin
    If Not RsSend('( ANONYMOUS ( 0: ) ) ') Then Exit;
    P := RsRead;
    If ItStr(P, 0) = 'success' Then
    Begin
      RsAuth := True;
      Exit;
    End;
  End;
  If Not Cram Or (HUser = '') Then
  Begin
    RsErr := 'svnserve demande un compte (utilisateur et mot de passe)';
    Exit;
  End;
  If Not RsSend('( CRAM-MD5 ( ) ) ') Then Exit;
  P := RsRead;
  If ItStr(P, 0) = 'step' Then
  Begin
    Ch := ItStr(ItAt(P, 1), 0);
    If Not RsSend(RsS(HUser + ' ' + HmacMd5Hex(HPass, Ch))) Then Exit;
    P := RsRead;
  End;
  If ItStr(P, 0) <> 'success' Then
  Begin
    RsErr := 'svnserve : compte ou mot de passe refus'#130;
    Exit;
  End;
  RsAuth := True;
End;

{ commande : envoi, authentification, reponse }
Function RsCmd(Cmd, Args : String) : LongInt;
Begin
  RsCmd := -1;
  If Not RsSend('( ' + Cmd + ' ( ' + Args + ') ) ') Then Exit;
  If Not RsAuth Then Exit;
  RsCmd := RsResp;
End;

Function SvnJoin(Const A, B : String) : String;
Begin
  If A = '' Then SvnJoin := B Else SvnJoin := A + '/' + B;
End;

Function SvnOpen(Url : String) : Boolean;
Var U : TUrl; P, K : LongInt;
Begin
  SvnOpen := False;
  RsErr := '';
  If Not UrlSplit(Url, U) Or (U.Scheme <> 'svn') Then
  Begin
    RsErr := 'adresse svn:// attendue : ' + Url;
    Exit;
  End;
  If U.User <> '' Then HUser := U.User;
  While (Url <> '') And (Url[Length(Url)] = '/') Do Delete(Url, Length(Url), 1);
  If Not NetOpen(U.Host, U.Port, False) Then
  Begin
    RsErr := NetErr;
    Exit;
  End;
  { accueil : ( success ( minver maxver ( mecanismes ) ( capacites ) ) ) }
  P := RsResp;
  If P < 0 Then Exit;
  SvnCaps := '';
  For K := 0 To ItCount(ItAt(P, 3)) - 1 Do SvnCaps := SvnCaps + ItStr(ItAt(P, 3), K) + ' ';
  If Not RsSend('( 2 ( edit-pipeline svndiff1 absent-entries depth mergeinfo log-revprops ) ' + RsS(Url) +
      RsS('SVN/1.14.3 (VCSMIG ' + AppVer + ', OS2-Zero)') + '( ) ) ') Then Exit;
  If Not RsAuth Then Exit;
  P := RsResp;
  If P < 0 Then Exit;
  SvnUuid := ItStr(P, 0);
  SvnRoot := ItStr(P, 1);
  SvnSess := Url;
  SvnOpen := True;
End;

Procedure SvnClose;
Begin
  NetClose;
End;

{ la session passe a la racine du depot : chemins relatifs a la racine }
Function SvnToRoot : Boolean;
Begin
  SvnToRoot := True;
  If SvnSess = SvnRoot Then Exit;
  SvnToRoot := RsCmd('reparent', RsS(SvnRoot)) >= 0;
  SvnSess := SvnRoot;
End;

{ chemin de Url par rapport a la racine ('' : la racine) }
Function SvnRelOf(Url : String) : String;
Begin
  While (Url <> '') And (Url[Length(Url)] = '/') Do Delete(Url, Length(Url), 1);
  If StartsWith(Url, SvnRoot) Then Url := Copy(Url, Length(SvnRoot) + 1, 255) Else Url := '';
  While (Url <> '') And (Url[1] = '/') Do Delete(Url, 1, 1);
  SvnRelOf := UrlDec(Url);
End;

Function SvnLatest : LongInt;
Var P : LongInt;
Begin
  P := RsCmd('get-latest-rev', '');
  If P < 0 Then SvnLatest := -1 Else SvnLatest := ItNum(P, 0);
End;

{ 'file', 'dir', 'none' }
Function SvnKind(Path : String; Rev : LongInt) : String;
Var P : LongInt;
Begin
  P := RsCmd('check-path', RsS(Path) + RsOptRev(Rev));
  If P < 0 Then SvnKind := '' Else SvnKind := ItStr(P, 0);
End;

{ contenu d'un fichier ; Ex : svn:executable ; Sp : svn:special }
Function SvnGetFile(Path : String; Rev : LongInt; Var B : TBuf; Var Ex, Sp : Boolean) : Boolean;
Var P, L, E, K, X : LongInt;
Begin
  SvnGetFile := False;
  B.N := 0; Ex := False; Sp := False;
  P := RsCmd('get-file', RsS(Path) + RsOptRev(Rev) + 'true true false ');
  If P < 0 Then Exit;
  L := ItAt(P, 2);
  For K := 0 To ItCount(L) - 1 Do
  Begin
    E := ItAt(L, K);
    If ItStr(E, 0) = 'svn:executable' Then Ex := True;
    If ItStr(E, 0) = 'svn:special' Then Sp := True;
  End;
  { contenu : chaines successives, puis une chaine vide }
  Repeat
    X := RsRead;
    If X < 0 Then Exit;
    If Nd^.K[X] <> IkStr Then
    Begin
      RsErr := 'contenu de fichier mal form'#130;
      Exit;
    End;
    If Nd^.L[X] = 0 Then Break;
    BufMem(B, @NdPool.P^[Nd^.V[X]], Nd^.L[X]);
    Breathe(Nd^.L[X]);
  Until False;
  SvnGetFile := RsResp >= 0;
End;

{ entrees d'un dossier : noms et types dans Names (une par ligne : d ou
  f, puis le nom) }
Function SvnGetDir(Path : String; Rev : LongInt; Var Names : TBuf) : Boolean;
Var P, L, E, K : LongInt;
Begin
  SvnGetDir := False;
  Names.N := 0;
  P := RsCmd('get-dir', RsS(Path) + RsOptRev(Rev) + 'false true ( kind ) ');
  If P < 0 Then Exit;
  L := ItAt(P, 2);
  For K := 0 To ItCount(L) - 1 Do
  Begin
    E := ItAt(L, K);
    If ItStr(E, 1) = 'dir' Then BufStr(Names, 'd') Else BufStr(Names, 'f');
    BufStr(Names, ItStr(E, 0) + #10);
  End;
  SvnGetDir := True;
End;

{ --- historique (log) : garde en memoire avant le travail --- }
Type
  TLogE = Record
    Rev, Date : LongInt;
    Author : String[80];
    MsgO, MsgL : LongInt;              { message dans LogPool }
    ChO, ChN : LongInt;                { chemins changes dans LogPool }
  End;
  TLogEs = Array[0..$7FFFF] Of TLogE;
  PLogEs = ^TLogEs;

Var
  LogE : PLogEs;
  LogN, LogCap : LongInt;
  LogPool : TBuf;

{ chemin change : action (A M D R), type (d f ?), revision de la copie,
  chemin, chemin de la copie }
Procedure ChPut(Act, Kind : Char; CRev : LongInt; Const P, CP : String);
Begin
  BufByte(LogPool, Ord(Act)); BufByte(LogPool, Ord(Kind));
  PutBE32(LogPool, CRev);
  BufByte(LogPool, Length(P)); BufStr(LogPool, P);
  BufByte(LogPool, Length(CP)); BufStr(LogPool, CP);
End;

Procedure ChGet(Var Pos : LongInt; Var Act, Kind : Char; Var CRev : LongInt; Var P, CP : String);
Var L : LongInt;
Begin
  Act := Chr(LogPool.P^[Pos]); Kind := Chr(LogPool.P^[Pos + 1]);
  CRev := BE32(LogPool.P, Pos + 2);
  L := LogPool.P^[Pos + 6];
  P := BufStrAt(LogPool, Pos + 7, L);
  Pos := Pos + 7 + L;
  L := LogPool.P^[Pos];
  CP := BufStrAt(LogPool, Pos + 1, L);
  Pos := Pos + 1 + L;
End;

Procedure LogClear;
Begin
  If LogE <> Nil Then FreeMem(LogE, LogCap * SizeOf(TLogE));
  LogE := Nil; LogN := 0; LogCap := 0;
  LogPool.N := 0;
End;

Procedure LogAddE(Var E : TLogE);
Var Q : PLogEs; C : LongInt;
Begin
  If LogN >= LogCap Then
  Begin
    C := LogCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q, C * SizeOf(TLogE));
    If LogN > 0 Then Move(LogE^[0], Q^[0], LogN * SizeOf(TLogE));
    If LogE <> Nil Then FreeMem(LogE, LogCap * SizeOf(TLogE));
    LogE := Q; LogCap := C;
  End;
  LogE^[LogN] := E;
  Inc(LogN);
End;

{ log de Path (relatif a la session), de la revision R0 a R1, avec les
  chemins changes ; Changed : chemins demandes }
Function SvnLog(Path : String; R0, R1 : LongInt; Changed : Boolean) : Boolean;
Var X, CL, C, CI, K, RP, J : LongInt; E : TLogE; A, Nm : String; Kd : Char; Ms : TBuf;
Begin
  SvnLog := False;
  LogClear;
  If Changed Then A := 'true ' Else A := 'false ';
  If Not RsSend('( log ( ( ' + RsS(Path) + ') ' + RsOptRev(R0) + RsOptRev(R1) + A + 'false 0 false ' +
      'revprops ( 10:svn:author 8:svn:date 7:svn:log ) ) ) ') Then Exit;
  If Not RsAuth Then Exit;
  BufInit(Ms);
  Repeat
    X := RsRead;
    If X < 0 Then
    Begin
      BufFree(Ms);
      Exit;
    End;
    If (Nd^.K[X] = IkWord) And (NdStr(X) = 'done') Then Break;
    If ItStr(X, 0) = 'failure' Then
    Begin
      RsFail(X);
      BufFree(Ms);
      Exit;
    End;
    E.Rev := ItNum(X, 1);
    E.Author := ItOptStr(X, 2);
    E.Date := 0;
    If ItOptStr(X, 3) <> '' Then E.Date := IsoToUnix(ItOptStr(X, 3));
    Ms.N := 0;
    ItBuf(ItAt(X, 4), 0, Ms);
    { proprietes de revision (position 8) }
    RP := ItAt(X, 8);
    For K := 0 To ItCount(RP) - 1 Do
    Begin
      C := ItAt(RP, K);
      Nm := ItStr(C, 0);
      If Nm = 'svn:author' Then E.Author := ItStr(C, 1)
      Else If Nm = 'svn:date' Then E.Date := IsoToUnix(ItStr(C, 1))
      Else If (Nm = 'svn:log') And (Ms.N = 0) Then ItBuf(C, 1, Ms);
    End;
    E.MsgO := LogPool.N; E.MsgL := Ms.N;
    BufMem(LogPool, Ms.P, Ms.N);
    CL := ItAt(X, 0);
    E.ChO := LogPool.N; E.ChN := ItCount(CL);
    For J := 0 To E.ChN - 1 Do
    Begin
      C := ItAt(CL, J);
      A := ItStr(C, 1);
      If A = '' Then A := 'M';
      CI := ItAt(C, 2);
      Nm := ItStr(ItAt(C, 3), 0);
      If Nm = 'dir' Then Kd := 'd' Else If Nm = 'file' Then Kd := 'f' Else Kd := '?';
      ChPut(A[1], Kd, ItNum(CI, 1), ItStr(C, 0), ItStr(CI, 0));
    End;
    LogAddE(E);
    If (LogN And 63) = 0 Then Prog(LogN, 0, 'Historique SVN : ' + IStr(LogN) + ' r'#130'vision(s)');
  Until BufOom;
  BufFree(Ms);
  SvnLog := RsResp >= 0;
End;

{ --- validation : le client pilote l'editeur du serveur --- }
Var
  RsTok : LongInt;

Function NewTok(C : Char) : String;
Begin
  Inc(RsTok);
  NewTok := C + IStr(RsTok);
End;

{ commence une validation (message Msg) ; Vrai si le serveur accepte }
Function SvnCommitBegin(Var Msg : TBuf) : Boolean;
Var B : TBuf; L : String;
Begin
  SvnCommitBegin := False;
  BufInit(B);
  L := IStr(Msg.N) + ':';
  BufStr(B, '( commit ( ' + L);
  BufMem(B, Msg.P, Msg.N);
  BufStr(B, ' ( ) false ( ( 7:svn:log ' + L);
  BufMem(B, Msg.P, Msg.N);
  BufStr(B, ' ) ) ) ) ');
  If Not NetSend(B.P, B.N) Then
  Begin
    RsErr := NetErr;
    BufFree(B);
    Exit;
  End;
  BufFree(B);
  If Not RsAuth Then Exit;
  If RsResp < 0 Then Exit;
  RsTok := 0;
  SvnCommitBegin := True;
End;

{ fin : close-edit ; NewRev : revision creee }
Function SvnCommitEnd(Var NewRev : LongInt) : Boolean;
Var P : LongInt;
Begin
  SvnCommitEnd := False;
  NewRev := -1;
  If Not RsSend('( close-edit ( ) ) ') Then Exit;
  If RsResp < 0 Then Exit;
  If Not RsAuth Then Exit;
  P := RsRead;
  If P < 0 Then Exit;
  If ItStr(P, 0) = 'failure' Then
  Begin
    RsFail(P);
    Exit;
  End;
  NewRev := ItNum(P, 0);
  SvnCommitEnd := NewRev > 0;
End;

{ entier variable de svndiff (7 bits par octet, poids fort d'abord) }
Procedure VInt(Var B : TBuf; V : LongInt);
Var T : Array[0..5] Of Byte; K : LongInt;
Begin
  K := 0;
  Repeat
    T[K] := V And 127;
    V := V Shr 7;
    Inc(K);
  Until V = 0;
  While K > 1 Do
  Begin
    Dec(K);
    BufByte(B, T[K] Or 128);
  End;
  BufByte(B, T[0]);
End;

{ contenu complet d'un fichier : svndiff0, fenetres de 64 Ko de donnees
  nouvelles, envoyees en textdelta-chunk }
Function SvnSendText(Const Tok : String; P : PBytes; N : LongInt) : Boolean;
Var B : TBuf; Ofs, L, H : LongInt;
Begin
  SvnSendText := False;
  BufInit(B);
  If Not RsSend('( apply-textdelta ( ' + RsS(Tok) + '( ) ) ) ') Then Exit;
  { en-tete SVN\0 }
  B.N := 0;
  BufStr(B, 'SVN'#0);
  If Not RsSend('( textdelta-chunk ( ' + RsS(Tok) + '4:') Or Not NetSend(B.P, 4) Or Not RsSend(' ) ) ') Then
  Begin
    BufFree(B);
    Exit;
  End;
  Ofs := 0;
  While Ofs < N Do
  Begin
    L := MinI(N - Ofs, 65536);
    B.N := 0;
    { fenetre : source 0 0, cible L, instructions, donnees nouvelles }
    VInt(B, 0); VInt(B, 0); VInt(B, L);
    If L < 64 Then H := 1 Else If L < 128 Then H := 2 Else If L < 16384 Then H := 3 Else H := 4;
    VInt(B, H); VInt(B, L);
    If L < 64 Then BufByte(B, $80 Or L)
    Else
    Begin
      BufByte(B, $80);
      VInt(B, L);
    End;
    BufMem(B, @P^[Ofs], L);
    If Not RsSend('( textdelta-chunk ( ' + RsS(Tok) + IStr(B.N) + ':') Or Not NetSend(B.P, B.N) Or
       Not RsSend(' ) ) ') Then
    Begin
      BufFree(B);
      Exit;
    End;
    Ofs := Ofs + L;
  End;
  BufFree(B);
  SvnSendText := RsSend('( textdelta-end ( ' + RsS(Tok) + ') ) ');
End;

{ proprietes de revision : svn:author et svn:date (crochet
  pre-revprop-change du serveur) }
Function SvnRevProp(Rev : LongInt; Nm, V : String) : Boolean;
Begin
  SvnRevProp := RsCmd('change-rev-prop', IStr(Rev) + ' ' + RsS(Nm) + RsS(V)) >= 0;
End;

{ le serveur permet-il de changer svn:date ? (essai sur la revision 0 ou
  la derniere, avec sa propre valeur : rien ne change) }
Function SvnRevPropOk(Rev : LongInt) : Boolean;
Var P, L, K : LongInt; D : String;
Begin
  SvnRevPropOk := False;
  P := RsCmd('rev-proplist', IStr(Rev) + ' ');
  If P < 0 Then Exit;
  L := ItAt(P, 0); D := '';
  For K := 0 To ItCount(L) - 1 Do
    If ItStr(ItAt(L, K), 0) = 'svn:date' Then D := ItStr(ItAt(L, K), 1);
  If D = '' Then Exit;
  SvnRevPropOk := SvnRevProp(Rev, 'svn:date', D);
End;

{ ==================================================================== }
{ SVN -> Git : chaque revision est rejouee dans un instantane du        }
{ dossier migre (arbre de git par revision), puis en commits par        }
{ branche (trunk, branches/X, tags/X ou un seul dossier)                }
{ ==================================================================== }

Const
  MaxBrS = 512;

Type
  TBrS = Record
    N : LongInt;
    Path : Array[0..MaxBrS - 1] Of String[120];
    Head : Array[0..MaxBrS - 1] Of TOid;
    Has, Del : Array[0..MaxBrS - 1] Of Boolean;
    TagE : Array[0..MaxBrS - 1] Of LongInt;   { entree du log qui a cree l'etiquette }
  End;
  PBrS = ^TBrS;

Var
  Snap : TSnap;
  RevTree : POids;                     { arbre du dossier migre a chaque revision }
  RevMax : LongInt;
  Brs : PBrS;
  BhBr, BhRev : PLongs;                { historique des branches : (branche, rev) -> commit }
  BhOid : TOidList;
  BhN, BhCap : LongInt;
  ImpRefs : PRefs;                     { references produites par l'import }
  ImpHead : String;                    { branche principale (nom court) }
  SvnPrefix : String;                  { dossier migre, relatif a la racine }

Procedure BhAdd(B, Rev : LongInt; Const H : TOid);
Var Q1, Q2 : PLongs; C : LongInt;
Begin
  If BhN >= BhCap Then
  Begin
    C := BhCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q1, C * 4); GetMem(Q2, C * 4);
    If BhN > 0 Then
    Begin
      Move(BhBr^[0], Q1^[0], BhN * 4); Move(BhRev^[0], Q2^[0], BhN * 4);
    End;
    If BhCap > 0 Then
    Begin
      FreeMem(BhBr, BhCap * 4); FreeMem(BhRev, BhCap * 4);
    End;
    BhBr := Q1; BhRev := Q2; BhCap := C;
  End;
  BhBr^[BhN] := B; BhRev^[BhN] := Rev;
  ListAdd(BhOid, H);
  Inc(BhN);
End;

{ dernier commit de la branche B a la revision Rev ou avant }
Function BhFind(B, Rev : LongInt; Var H : TOid) : Boolean;
Var I : LongInt;
Begin
  BhFind := False;
  For I := BhN - 1 DownTo 0 Do
    If (BhBr^[I] = B) And (BhRev^[I] <= Rev) Then
    Begin
      H := BhOid.A^[I];
      BhFind := True;
      Exit;
    End;
End;

Procedure BhFree;
Begin
  If BhCap > 0 Then
  Begin
    FreeMem(BhBr, BhCap * 4); FreeMem(BhRev, BhCap * 4);
  End;
  BhCap := 0; BhN := 0;
  ListFree(BhOid);
End;

{ dossier de branche d'un chemin (relatif au dossier migre) ; '' hors
  disposition. Disposition simple : la branche est le dossier entier. }
Function BranchDir(Rel : String; Std : Boolean; Var B : String) : Boolean;
Var K : LongInt; R : String;
Begin
  BranchDir := True;
  B := '';
  If Not Std Then Exit;
  If (Rel = 'trunk') Or StartsWith(Rel, 'trunk/') Then
  Begin
    B := 'trunk';
    Exit;
  End;
  If StartsWith(Rel, 'branches/') Or StartsWith(Rel, 'tags/') Then
  Begin
    K := Pos('/', Rel);
    R := Copy(Rel, K + 1, 255);
    If R <> '' Then
    Begin
      K := Pos('/', R);
      If K > 0 Then R := Copy(R, 1, K - 1);
      B := Copy(Rel, 1, Pos('/', Rel)) + R;
      Exit;
    End;
  End;
  BranchDir := False;
End;

Function BrFind(Const P : String; Add : Boolean) : LongInt;
Var I : LongInt;
Begin
  For I := 0 To Brs^.N - 1 Do
    If Brs^.Path[I] = P Then
    Begin
      BrFind := I;
      Exit;
    End;
  BrFind := -1;
  If Not Add Or (Brs^.N >= MaxBrS) Then Exit;
  I := Brs^.N;
  Brs^.Path[I] := P; Brs^.Has[I] := False; Brs^.Del[I] := False; Brs^.TagE[I] := -1;
  Inc(Brs^.N);
  BrFind := I;
End;

{ nom de reference valable pour git }
Function RefSafe(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (Ord(S[K]) <= 32) Or (S[K] In ['~', '^', ':', '?', '*', '[', '\', #127]) Then S[K] := '_';
  While Pos('..', S) > 0 Do S[Pos('..', S)] := '_';
  While (S <> '') And ((S[Length(S)] = '.') Or (S[Length(S)] = '/')) Do Delete(S, Length(S), 1);
  If S = '' Then S := 'sans_nom';
  RefSafe := S;
End;

{ fichier Full (relatif a la racine) a Rev -> instantane (Rel) }
Function SvnFetchFile(Const Full, Rel : String; Rev : LongInt) : Boolean;
Var B : TBuf; Ex, Sp : Boolean; H : TOid; Md : LongInt;
Begin
  SvnFetchFile := False;
  BufInit(B);
  If Not SvnGetFile(Full, Rev, B, Ex, Sp) Then
  Begin
    BufFree(B);
    Exit;
  End;
  Md := $81A4;
  If Ex Then Md := $81ED;
  If Sp And (B.N > 5) And (BufStrAt(B, 0, 5) = 'link ') Then
  Begin
    Move(B.P^[5], B.P^[0], B.N - 5);
    B.N := B.N - 5;
    Md := $A000;
  End;
  If ObjPutBuf(OtBlob, B, H) Then
  Begin
    SnapSet(Snap, Rel, Md, H);
    SvnFetchFile := True;
  End;
  Inc(StatFiles);
  BufFree(B);
End;

{ dossier entier (fichiers et sous-dossiers) a Rev }
Function SvnFetchTree(Const Full, Rel : String; Rev, Depth : LongInt) : Boolean;
Var Nm : TBuf; P : LongInt; S, F, R : String;
Begin
  SvnFetchTree := False;
  If Depth > 40 Then Exit;
  BufInit(Nm);
  If Not SvnGetDir(Full, Rev, Nm) Then
  Begin
    BufFree(Nm);
    Exit;
  End;
  P := 0;
  While BufLine(Nm, P, S) Do
  Begin
    If S = '' Then Continue;
    If Full = '' Then F := Copy(S, 2, 255) Else F := Full + '/' + Copy(S, 2, 255);
    If Rel = '' Then R := Copy(S, 2, 255) Else R := Rel + '/' + Copy(S, 2, 255);
    If S[1] = 'd' Then
    Begin
      If Not SvnFetchTree(F, R, Rev, Depth + 1) Then
      Begin
        BufFree(Nm);
        Exit;
      End;
    End
    Else If Not SvnFetchFile(F, R, Rev) Then
    Begin
      BufFree(Nm);
      Exit;
    End;
  End;
  BufFree(Nm);
  SvnFetchTree := True;
End;

{ message du commit de l'entree I du log }
Procedure SvnMsg(I : LongInt; Var M : TBuf; Const Url : String);
Begin
  MsgSet(M, @LogPool.P^[LogE^[I].MsgO], LogE^[I].MsgL);
  If (M.N <= 1) Then
  Begin
    M.N := 0;
    BufStr(M, '(r' + IStr(LogE^[I].Rev) + ' sans message)'#10);
  End;
  If OptProv Then
  Begin
    BufStr(M, CpToU8(#10'Migr'#130' de SVN : ' + Url + ' r' + IStr(LogE^[I].Rev) + #10));
  End;
End;

Function SvnCommit(I : LongInt; Const Tree : TOid; HasPar : Boolean; Const Par : TOid; Var H : TOid;
  Const Url : String) : Boolean;
Var C : TCInfo; M : TBuf; Nm, Ml : String;
Begin
  BufInit(M);
  SvnMsg(I, M, Url);
  C.Tree := Tree;
  C.NPar := 0;
  If HasPar Then
  Begin
    C.Par[0] := Par;
    C.NPar := 1;
  End;
  AuthResolve(LogE^[I].Author, '', SvnUuid, Nm, Ml);
  C.AName := Nm; C.AMail := Ml; C.CName := Nm; C.CMail := Ml;
  C.ATime := LogE^[I].Date; C.CTime := LogE^[I].Date; C.ATz := 0; C.CTz := 0;
  SvnCommit := CommitWrite(C, M, H);
  BufFree(M);
  Inc(StatRevs);
End;

{ arbre d'un commit }
Function TreeOfCommit(Const H : TOid; Var T : TOid) : Boolean;
Var C : TCInfo; D : TBuf;
Begin
  BufInit(D);
  TreeOfCommit := CommitRead(H, C, D);
  T := C.Tree;
  BufFree(D);
End;

Type
  TChg = Record
    Act, Kind : Char;
    CRev : LongInt;
    Rel : String[255];                 { relatif au dossier migre }
    Full : String[255];                { relatif a la racine }
    CRel : String[255];                { copie : relatif au dossier migre ('' hors du dossier) }
    CIn : Boolean;                     { la copie vient du dossier migre }
  End;
  TChgs = Array[0..$FFFF] Of TChg;
  PChgs = ^TChgs;

{ importe l'historique SVN de Url (Std : trunk/branches/tags) dans le
  depot ouvert ; references dans ImpRefs }
Function SvnImport(Url : String; Std : Boolean) : Boolean;
Var Latest, I, J, K, Pos, N, Md, B, Base : LongInt; Act, Kd : Char; P, CP, R, Bd, Pre, Ref : String;
    Ch : PChgs; T : TChg; Root, Sub, Par, H, Pt : TOid; Aff : Array[0..63] Of LongInt; NAff : LongInt;
    Ok, Exists, HasPar : Boolean; M : TBuf; Nm, Ml : String; X, ChCap : LongInt;
Begin
  SvnImport := False;
  UseCreds(Src);
  If Not SvnOpen(Url) Then
  Begin
    LogMsg('Erreur SVN : ' + RsErr);
    Exit;
  End;
  SvnPrefix := SvnRelOf(Url);
  If Not SvnToRoot Then
  Begin
    LogMsg('Erreur SVN : ' + RsErr);
    SvnClose;
    Exit;
  End;
  Latest := SvnLatest;
  If Std And (SvnKind(SvnJoin(SvnPrefix, 'trunk'), Latest) <> 'dir') Then
  Begin
    LogMsg('SVN : pas de dossier trunk ; disposition simple (une seule branche).');
    Std := False;
  End;
  RsErr := '';
  LogMsg('SVN : racine ' + SvnRoot + ', dossier "' + SvnPrefix + '", derni'#138're r'#130'vision ' + IStr(Latest));
  If Not SvnLog(SvnPrefix, 0, Latest, True) Then
  Begin
    LogMsg('Erreur SVN (log) : ' + RsErr);
    SvnClose;
    Exit;
  End;
  LogMsg('SVN : ' + IStr(LogN) + ' r'#130'vision(s) touchent ce dossier.');
  RevMax := Latest;
  GetMem(RevTree, (Latest + 1) * 20);
  For I := 0 To Latest Do RevTree^[I] := OidZero;
  SnapInit(Snap); DirCacheClear;
  New(Brs); Brs^.N := 0;
  BhN := 0; BhCap := 0; ListInit(BhOid);
  ChCap := 256;
  GetMem(Ch, ChCap * SizeOf(TChg));
  BufInit(M);
  StatRevs := 0; StatFiles := 0;
  If SvnPrefix = '' Then Pre := '' Else Pre := SvnPrefix + '/';
  Ok := True;
  Base := 0;
  For I := 0 To LogN - 1 Do
  Begin
    If MigStop Or Not Ok Then Break;
    If (OptMaxRev > 0) And (I >= OptMaxRev) Then Break;
    Prog(I, LogN, 'SVN r' + IStr(LogE^[I].Rev) + ' (' + IStr(I + 1) + '/' + IStr(LogN) + ')');
    { revisions sautees : meme arbre }
    For J := Base To LogE^[I].Rev - 1 Do
      If (J > 0) And (J <= Latest) And OidIsZero(RevTree^[J]) Then RevTree^[J] := RevTree^[J - 1];
    { chemins changes sous le dossier migre, tries }
    If LogE^[I].ChN > ChCap Then
    Begin
      FreeMem(Ch, ChCap * SizeOf(TChg));
      ChCap := LogE^[I].ChN + 16;
      GetMem(Ch, ChCap * SizeOf(TChg));
    End;
    Pos := LogE^[I].ChO; N := 0;
    For J := 0 To LogE^[I].ChN - 1 Do
    Begin
      ChGet(Pos, Act, Kd, Md, P, CP);
      If (P <> '') And (P[1] = '/') Then Delete(P, 1, 1);
      If (CP <> '') And (CP[1] = '/') Then Delete(CP, 1, 1);
      If (P = SvnPrefix) Or (Pre = '') Or StartsWith(P, Pre) Then
      Begin
        If N >= ChCap Then Continue;
        Ch^[N].Act := Act; Ch^[N].Kind := Kd; Ch^[N].CRev := Md;
        Ch^[N].Full := P;
        If P = SvnPrefix Then Ch^[N].Rel := '' Else Ch^[N].Rel := Copy(P, Length(Pre) + 1, 255);
        Ch^[N].CIn := (CP <> '') And ((CP = SvnPrefix) Or (Pre = '') Or StartsWith(CP, Pre));
        If CP = SvnPrefix Then Ch^[N].CRel := '' Else Ch^[N].CRel := Copy(CP, Length(Pre) + 1, 255);
        If CP = '' Then Ch^[N].CRev := -1;
        If (CP <> '') And Not Ch^[N].CIn Then Ch^[N].CRel := CP;
        Inc(N);
      End;
    End;
    For J := 1 To N - 1 Do
    Begin
      T := Ch^[J];
      K := J - 1;
      While (K >= 0) And (Ch^[K].Rel > T.Rel) Do
      Begin
        Ch^[K + 1] := Ch^[K];
        Dec(K);
      End;
      Ch^[K + 1] := T;
    End;
    { application }
    NAff := 0;
    For J := 0 To N - 1 Do
    Begin
      If Not Ok Then Break;
      T := Ch^[J];
      If BranchDir(T.Rel, Std, Bd) Then
      Begin
        B := BrFind(Bd, True);
        If B >= 0 Then
        Begin
          K := 0;
          While (K < NAff) And (Aff[K] <> B) Do Inc(K);
          If (K = NAff) And (NAff < 64) Then
          Begin
            Aff[NAff] := B;
            Inc(NAff);
          End;
        End;
      End;
      If (T.Act = 'D') Or (T.Act = 'R') Then Dummy := SnapDelTree(Snap, T.Rel);
      If T.Act = 'D' Then Continue;
      Kd := T.Kind;
      If Kd = '?' Then
      Begin
        R := SvnKind(T.Full, LogE^[I].Rev);
        If R = 'dir' Then Kd := 'd' Else If R = 'file' Then Kd := 'f' Else Kd := '-';
      End;
      If Kd = 'd' Then
      Begin
        If (T.Act = 'A') Or (T.Act = 'R') Then
          If T.CRev >= 0 Then
          Begin
            { copie : depuis l'arbre de la revision source, sinon relue }
            If T.CIn And (T.CRev <= Latest) And Not OidIsZero(RevTree^[T.CRev]) And
               TreeLookup(RevTree^[T.CRev], T.CRel, Md, Sub) And ((Md And $F000) = $4000) Then
              Ok := SnapAddTree(Snap, Sub, T.Rel, 0)
            Else Ok := SvnFetchTree(T.Full, T.Rel, LogE^[I].Rev, 0);
          End;
      End
      Else If Kd = 'f' Then Ok := SvnFetchFile(T.Full, T.Rel, LogE^[I].Rev);
      If Not Ok Then LogMsg('Erreur SVN r' + IStr(LogE^[I].Rev) + ' (' + U8ToCp(T.Full) + ') : ' + RsErr);
    End;
    If Not Ok Then Break;
    If Not SnapTree(Snap, Root) Then
    Begin
      LogMsg('Erreur : ' + PendErr);
      Ok := False;
      Break;
    End;
    If LogE^[I].Rev <= Latest Then RevTree^[LogE^[I].Rev] := Root;
    Base := LogE^[I].Rev + 1;
    { commits des branches touchees }
    If Not Std And (NAff = 0) And (N > 0) Then
    Begin
      Aff[0] := BrFind('', True);
      NAff := 1;
    End;
    For K := 0 To NAff - 1 Do
    Begin
      B := Aff[K];
      Bd := Brs^.Path[B];
      If Bd = '' Then
      Begin
        Exists := True;
        Sub := Root;
      End
      Else Exists := TreeLookup(Root, Bd, Md, Sub) And ((Md And $F000) = $4000);
      If Not Exists Then
      Begin
        { dossier vide ou supprime }
        If Brs^.Has[B] Then
        Begin
          J := 0;
          { la branche existe-t-elle encore (dossier vide) ? }
          R := SvnKind(Pre + Bd, LogE^[I].Rev);
          If R <> 'dir' Then
          Begin
            Brs^.Del[B] := True;
            LogMsg('SVN r' + IStr(LogE^[I].Rev) + ' : ' + U8ToCp(Bd) + ' supprim'#130'.');
          End;
        End;
        Continue;
      End;
      HasPar := False;
      If Brs^.Has[B] And Not Brs^.Del[B] Then
      Begin
        Par := Brs^.Head[B];
        HasPar := True;
      End
      Else
      Begin
        { nouvelle branche : copie d'une autre branche ? }
        Brs^.Del[B] := False;
        J := 0;
        While (J < N) And Not HasPar Do
        Begin
          If (Ch^[J].Rel = Bd) And (Ch^[J].CRev >= 0) And Ch^[J].CIn Then
            If BranchDir(Ch^[J].CRel, Std, R) And (R = Ch^[J].CRel) Then
            Begin
              X := BrFind(R, False);
              If X >= 0 Then HasPar := BhFind(X, Ch^[J].CRev, Par);
            End;
          Inc(J);
        End;
        If StartsWith(Bd, 'tags/') Then Brs^.TagE[B] := I;
      End;
      If HasPar And TreeOfCommit(Par, Pt) And OidEq(Pt, Sub) Then H := Par
      Else
      Begin
        If Not SvnCommit(I, Sub, HasPar, Par, H, Url) Then
        Begin
          LogMsg('Erreur : ' + PendErr);
          Ok := False;
          Break;
        End;
      End;
      Brs^.Head[B] := H; Brs^.Has[B] := True;
      BhAdd(B, LogE^[I].Rev, H);
    End;
  End;
  FreeMem(Ch, ChCap * SizeOf(TChg));
  { references }
  If Ok And Not MigStop Then
  Begin
    ImpRefs^.N := 0;
    ImpHead := OptMainBr;
    For B := 0 To Brs^.N - 1 Do
    Begin
      If Not Brs^.Has[B] Or Brs^.Del[B] Then Continue;
      Bd := Brs^.Path[B];
      If (Bd = '') Or (Bd = 'trunk') Then RefsAdd(ImpRefs^, 'refs/heads/' + OptMainBr, Brs^.Head[B])
      Else If StartsWith(Bd, 'branches/') Then
        RefsAdd(ImpRefs^, 'refs/heads/' + RefSafe(Copy(Bd, 10, 120)), Brs^.Head[B])
      Else If StartsWith(Bd, 'tags/') And OptTags Then
      Begin
        Ref := RefSafe(Copy(Bd, 6, 120));
        I := Brs^.TagE[B];
        If I >= 0 Then
        Begin
          SvnMsg(I, M, Url);
          AuthResolve(LogE^[I].Author, '', SvnUuid, Nm, Ml);
          If TagWrite(Brs^.Head[B], OtCommit, Ref, Nm, Ml, LogE^[I].Date, 0, M, H) Then
            RefsAdd(ImpRefs^, 'refs/tags/' + Ref, H);
        End
        Else RefsAdd(ImpRefs^, 'refs/tags/' + Ref, Brs^.Head[B]);
      End;
    End;
    SvnImport := True;
  End;
  BufFree(M);
  SnapFree(Snap); DirCacheClear;
  FreeMem(RevTree, (Latest + 1) * 20);
  Dispose(Brs);
  BhFree;
  LogClear;
  SvnClose;
End;

{ ==================================================================== }
{ Git -> SVN : chaque commit de la branche principale (premier parent)  }
{ devient une revision ; les autres branches sont copiees dans          }
{ branches/NOM, les etiquettes dans tags/NOM (disposition standard)     }
{ ==================================================================== }

Var
  ExpErr : Boolean;
  ExpChg : LongInt;                    { changements de la revision en cours }
  ExpSkipSub : Boolean;

{ message en UTF-8 valable (sinon les octets sont pris en Latin-1) }
Procedure Utf8Fix(Var M : TBuf);
Var I, C, K, Need : LongInt; Ok : Boolean; O : TBuf;
Begin
  Ok := True;
  I := 0;
  While (I < M.N) And Ok Do
  Begin
    C := M.P^[I];
    If C < $80 Then Need := 0
    Else If (C And $E0) = $C0 Then Need := 1
    Else If (C And $F0) = $E0 Then Need := 2
    Else If (C And $F8) = $F0 Then Need := 3
    Else Need := -1;
    If Need < 0 Then Ok := False;
    For K := 1 To Need Do
      If (I + K >= M.N) Or ((M.P^[I + K] And $C0) <> $80) Then Ok := False;
    If Need > 0 Then I := I + Need;
    Inc(I);
  End;
  If Ok Then Exit;
  BufInit(O);
  For I := 0 To M.N - 1 Do
  Begin
    C := M.P^[I];
    If C < $80 Then BufByte(O, C)
    Else
    Begin
      BufByte(O, $C0 Or (C Shr 6)); BufByte(O, $80 Or (C And $3F));
    End;
  End;
  M.N := 0;
  BufMem(M, O.P, O.N);
  BufFree(O);
End;

{ entree d'arbre suivante avec sa cle de tri ('/' apres un dossier) }
Function TNext(Var D : TBuf; Var Pos, Md : LongInt; Var Nm, Key : String; Var H : TOid) : Boolean;
Begin
  TNext := TreeNext(D, Pos, Md, Nm, H);
  If (Md And $F000) = $4000 Then Key := Nm + '/' Else Key := Nm;
End;


Procedure ExpDiff(Const OldT, NewT : TOid; Const Path, Tok : String; Depth : LongInt); Forward;

{ lien symbolique de git (cible) -> fichier "link cible" de SVN }
Procedure LinkPrefix(Var F : TBuf);
Var T : TBuf;
Begin
  BufInit(T);
  BufStr(T, 'link ');
  BufMem(T, F.P, F.N);
  F.N := 0;
  BufMem(F, T.P, T.N);
  BufFree(T);
End;

{ ajoute un fichier (Md : mode de git) }
Procedure ExpAddFile(Const Path, Tok : String; Md : LongInt; Const H : TOid; Opened : Boolean);
Var F : TBuf; T : LongInt; Ft : String; Z : Byte;
Begin
  If ExpErr Then Exit;
  If (Md And $F000) = $E000 Then
  Begin
    If Not ExpSkipSub Then LogMsg('Attention : sous-module ' + Path + ' ignor'#130' (SVN n''en a pas).');
    ExpSkipSub := True;
    Exit;
  End;
  BufInit(F);
  If Not ObjRead(H, T, F) Then
  Begin
    LogMsg('Erreur : fichier illisible ' + Path);
    ExpErr := True;
    BufFree(F);
    Exit;
  End;
  Ft := NewTok('f');
  If Opened Then
    ExpErr := Not RsSend('( open-file ( ' + RsS(Path) + RsS(Tok) + RsS(Ft) + '( ) ) ) ')
  Else
  Begin
    ExpErr := Not RsSend('( add-file ( ' + RsS(Path) + RsS(Tok) + RsS(Ft) + '( ) ) ) ');
    If (Md And $F000) = $A000 Then
      ExpErr := ExpErr Or Not RsSend('( change-file-prop ( ' + RsS(Ft) + RsS('svn:special') + '( ' + RsS('*') + ') ) ) ')
    Else If (Md And $49) <> 0 Then
      ExpErr := ExpErr Or Not RsSend('( change-file-prop ( ' + RsS(Ft) + RsS('svn:executable') + '( ' + RsS('*') + ') ) ) ');
  End;
  If (Md And $F000) = $A000 Then
  Begin
    LinkPrefix(F);
  End;
  If Not ExpErr Then
  Begin
    If F.N = 0 Then
    Begin
      ExpErr := Not SvnSendText(Ft, @Z, 0);
      ExpErr := ExpErr Or Not RsSend('( close-file ( ' + RsS(Ft) + '( ' + RsS(Md5Hex(@Z, 0)) + ') ) ) ');
    End
    Else
    Begin
      ExpErr := Not SvnSendText(Ft, F.P, F.N);
      ExpErr := ExpErr Or Not RsSend('( close-file ( ' + RsS(Ft) + '( ' + RsS(Md5Hex(F.P, F.N)) + ') ) ) ');
    End;
  End;
  Inc(ExpChg);
  Inc(StatFiles);
  BufFree(F);
  Breathe(4096);
End;

{ fichier modifie : proprietes, puis contenu si l'empreinte change }
Procedure ExpModFile(Const Path, Tok : String; OMd, Md : LongInt; Const OH, H : TOid);
Var Ft : String; F : TBuf; T : LongInt; Z : Byte;
Begin
  If ExpErr Then Exit;
  If ((OMd And $F000) <> (Md And $F000)) Then
  Begin
    { fichier <-> lien : remplace }
    ExpErr := Not RsSend('( delete-entry ( ' + RsS(Path) + '( ) ' + RsS(Tok) + ') ) ');
    ExpAddFile(Path, Tok, Md, H, False);
    Exit;
  End;
  Ft := NewTok('f');
  ExpErr := Not RsSend('( open-file ( ' + RsS(Path) + RsS(Tok) + RsS(Ft) + '( ) ) ) ');
  If ((OMd And $49) <> 0) <> ((Md And $49) <> 0) Then
  Begin
    If (Md And $49) <> 0 Then
      ExpErr := ExpErr Or Not RsSend('( change-file-prop ( ' + RsS(Ft) + RsS('svn:executable') + '( ' + RsS('*') + ') ) ) ')
    Else
      ExpErr := ExpErr Or Not RsSend('( change-file-prop ( ' + RsS(Ft) + RsS('svn:executable') + '( ) ) ) ');
  End;
  If Not OidEq(OH, H) And Not ExpErr Then
  Begin
    BufInit(F);
    If Not ObjRead(H, T, F) Then
    Begin
      LogMsg('Erreur : fichier illisible ' + Path);
      ExpErr := True;
    End
    Else
    Begin
      If (Md And $F000) = $A000 Then
      Begin
        LinkPrefix(F);
      End;
      If F.N = 0 Then ExpErr := Not SvnSendText(Ft, @Z, 0) Else ExpErr := Not SvnSendText(Ft, F.P, F.N);
      If F.N = 0 Then
        ExpErr := ExpErr Or Not RsSend('( close-file ( ' + RsS(Ft) + '( ' + RsS(Md5Hex(@Z, 0)) + ') ) ) ')
      Else
        ExpErr := ExpErr Or Not RsSend('( close-file ( ' + RsS(Ft) + '( ' + RsS(Md5Hex(F.P, F.N)) + ') ) ) ');
    End;
    BufFree(F);
  End
  Else ExpErr := ExpErr Or Not RsSend('( close-file ( ' + RsS(Ft) + '( ) ) ) ');
  Inc(ExpChg);
  Inc(StatFiles);
  Breathe(4096);
End;

{ differences entre deux arbres (OidZero : vide) dans le dossier Path,
  ouvert sous le jeton Tok }
Procedure ExpDiff(Const OldT, NewT : TOid; Const Path, Tok : String; Depth : LongInt);
Var Od, Nd2 : TBuf; T, Po, Pn, Mo, Mn : LongInt; No, Nn, Ko, Kn, Dt : String; Ho, Hn : TOid; HasO, HasN : Boolean;
Begin
  If ExpErr Or (Depth > 60) Or MigStop Then
  Begin
    If MigStop Then ExpErr := True;
    Exit;
  End;
  BufInit(Od); BufInit(Nd2);
  If Not OidIsZero(OldT) Then
    If Not ObjRead(OldT, T, Od) Then
    Begin
      LogMsg('Erreur : arbre illisible (' + Path + ')');
      ExpErr := True;
    End;
  If Not OidIsZero(NewT) Then
    If Not ObjRead(NewT, T, Nd2) Then
    Begin
      LogMsg('Erreur : arbre illisible (' + Path + ')');
      ExpErr := True;
    End;
  { passe 1 : suppressions (cle absente du nouvel arbre) }
  Po := 0; Pn := 0;
  HasO := Not ExpErr And TNext(Od, Po, Mo, No, Ko, Ho);
  HasN := Not ExpErr And TNext(Nd2, Pn, Mn, Nn, Kn, Hn);
  While HasO And Not ExpErr Do
  Begin
    If Not HasN Or (Ko < Kn) Then
    Begin
      If (Mo And $F000) <> $E000 Then
      Begin
        ExpErr := Not RsSend('( delete-entry ( ' + RsS(SvnJoin(Path, No)) + '( ) ' + RsS(Tok) + ') ) ');
        Inc(ExpChg);
      End;
      HasO := TNext(Od, Po, Mo, No, Ko, Ho);
    End
    Else If Kn < Ko Then HasN := TNext(Nd2, Pn, Mn, Nn, Kn, Hn)
    Else
    Begin
      HasO := TNext(Od, Po, Mo, No, Ko, Ho);
      HasN := TNext(Nd2, Pn, Mn, Nn, Kn, Hn);
    End;
  End;
  { passe 2 : ajouts et modifications }
  Po := 0; Pn := 0;
  HasO := Not ExpErr And TNext(Od, Po, Mo, No, Ko, Ho);
  HasN := Not ExpErr And TNext(Nd2, Pn, Mn, Nn, Kn, Hn);
  While HasN And Not ExpErr Do
  Begin
    If HasO And (Ko < Kn) Then
    Begin
      HasO := TNext(Od, Po, Mo, No, Ko, Ho);
      Continue;
    End;
    If Not HasO Or (Kn < Ko) Then
    Begin
      { nouveau }
      If (Mn And $F000) = $4000 Then
      Begin
        Dt := NewTok('d');
        ExpErr := Not RsSend('( add-dir ( ' + RsS(SvnJoin(Path, Nn)) + RsS(Tok) + RsS(Dt) + '( ) ) ) ');
        Inc(ExpChg);
        ExpDiff(OidZero, Hn, SvnJoin(Path, Nn), Dt, Depth + 1);
        ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS(Dt) + ') ) ');
      End
      Else ExpAddFile(SvnJoin(Path, Nn), Tok, Mn, Hn, False);
    End
    Else If Not OidEq(Ho, Hn) Or (Mo <> Mn) Then
    Begin
      If (Mn And $F000) = $4000 Then
      Begin
        Dt := NewTok('d');
        ExpErr := Not RsSend('( open-dir ( ' + RsS(SvnJoin(Path, Nn)) + RsS(Tok) + RsS(Dt) + '( ) ) ) ');
        ExpDiff(Ho, Hn, SvnJoin(Path, Nn), Dt, Depth + 1);
        ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS(Dt) + ') ) ');
      End
      Else If ((Mn And $F000) <> $E000) And ((Mo And $F000) <> $E000) Then
        ExpModFile(SvnJoin(Path, Nn), Tok, Mo, Mn, Ho, Hn)
      Else If (Mo And $F000) = $E000 Then ExpAddFile(SvnJoin(Path, Nn), Tok, Mn, Hn, False);
    End;
    If HasO And (Ko = Kn) Then HasO := TNext(Od, Po, Mo, No, Ko, Ho);
    HasN := TNext(Nd2, Pn, Mn, Nn, Kn, Hn);
  End;
  BufFree(Od); BufFree(Nd2);
End;

{ --- correspondance commit -> revision SVN et dossier --- }
Var
  XRev : TOidSet;                      { commit -> rang dans XRevN }
  XRevN, XBrI : PLongs;
  XN, XCap : LongInt;
  XBr : Array[0..MaxBrS - 1] Of String[120];
  XBrN : LongInt;
  XRevOk : Boolean;                    { svn:author et svn:date modifiables }
  XUrl : String;

Procedure XPut(Const H : TOid; Rev, B : LongInt);
Var Q1, Q2 : PLongs; C : LongInt;
Begin
  If XN >= XCap Then
  Begin
    C := XCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q1, C * 4); GetMem(Q2, C * 4);
    If XN > 0 Then
    Begin
      Move(XRevN^[0], Q1^[0], XN * 4); Move(XBrI^[0], Q2^[0], XN * 4);
    End;
    If XCap > 0 Then
    Begin
      FreeMem(XRevN, XCap * 4); FreeMem(XBrI, XCap * 4);
    End;
    XRevN := Q1; XBrI := Q2; XCap := C;
  End;
  If SetAdd(XRev, H, XN) Then
  Begin
    XRevN^[XN] := Rev; XBrI^[XN] := B;
    Inc(XN);
  End;
End;

Function XGet(Const H : TOid; Var Rev, B : LongInt) : Boolean;
Var V : LongInt; Ok : Boolean;
Begin
  Ok := SetGet(XRev, H, V);
  XGet := Ok;
  If Ok Then
  Begin
    Rev := XRevN^[V]; B := XBrI^[V];
  End;
End;

{ message de la revision pour le commit H (contenu D, infos C) }
Procedure ExpMsg(Const H : TOid; Var C : TCInfo; Var D : TBuf; Var M : TBuf);
Var Nm, Ml : String;
Begin
  If C.MsgOfs < D.N Then MsgSet(M, @D.P^[C.MsgOfs], D.N - C.MsgOfs) Else M.N := 0;
  While (M.N > 0) And (M.P^[M.N - 1] = 10) Do Dec(M.N);
  If M.N = 0 Then BufStr(M, '(sans message)');
  BufByte(M, 10);
  If Not XRevOk Or OptOrigMsg Then
  Begin
    AuthResolve(C.AName, C.AMail, 'inconnu', Nm, Ml);
    BufStr(M, #10'Auteur d''origine : ' + Nm + ' <' + Ml + '>'#10'Date d''origine : ' +
      UnixToIso(C.ATime) + #10);
  End;
  If OptProv Then BufStr(M, CpToU8(#10'Migr'#130' de git : commit ' + OidHex(H) + #10));
  Utf8Fix(M);
End;

{ revision faite : auteur et date d'origine }
Procedure ExpRevProps(Rev : LongInt; Var C : TCInfo);
Var Nm, Ml : String;
Begin
  If Not XRevOk Then Exit;
  AuthResolve(C.AName, C.AMail, 'inconnu', Nm, Ml);
  If Not SvnRevProp(Rev, 'svn:author', Nm) Then LogMsg('Attention : ' + RsErr);
  If Not SvnRevProp(Rev, 'svn:date', UnixToIso(C.ATime)) Then LogMsg('Attention : ' + RsErr);
End;

{ ouvre les dossiers de Path (a/b/c) sous la racine d0 ; rend le dernier
  jeton ; Toks : jetons a fermer }
Function ExpOpenPath(Path : String; Var Toks : TBuf; Last : Boolean) : String;
Var Cur, Comp, P, T : String;
Begin
  Cur := 'd0';
  P := '';
  Toks.N := 0;
  While Path <> '' Do
  Begin
    Comp := CutField(Path, '/');
    If Comp = '' Then Continue;
    If (Path = '') And Not Last Then Break;
    P := SvnJoin(P, Comp);
    T := NewTok('d');
    ExpErr := ExpErr Or Not RsSend('( open-dir ( ' + RsS(P) + RsS(Cur) + RsS(T) + '( ) ) ) ');
    BufStr(Toks, T + #10);
    Cur := T;
  End;
  ExpOpenPath := Cur;
End;

Procedure ExpClosePath(Var Toks : TBuf);
Var Ls : Array[0..31] Of String[20]; N, P : LongInt; S : String;
Begin
  N := 0; P := 0;
  While BufLine(Toks, P, S) Do
    If (S <> '') And (N < 32) Then
    Begin
      Ls[N] := S;
      Inc(N);
    End;
  While N > 0 Do
  Begin
    Dec(N);
    ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS(Ls[N]) + ') ) ');
  End;
  ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS('d0') + ') ) ');
End;

{ une revision : commit H (arbre New) dans Dir, depuis l'arbre Old ;
  CopyFrom : '' ou dossier (relatif a XUrl) copie a CopyRev pour creer Dir }
Function ExpCommit(Const H : TOid; Var C : TCInfo; Var D : TBuf; Const OldT : TOid; Dir : String;
  CopyFrom : String; CopyRev : LongInt; Var NewRev : LongInt) : Boolean;
Var M, Toks : TBuf; Tok, Dt, Par : String; K : LongInt;
Begin
  ExpCommit := False;
  BufInit(M); BufInit(Toks);
  ExpMsg(H, C, D, M);
  If Not SvnCommitBegin(M) Then
  Begin
    BufFree(M); BufFree(Toks);
    Exit;
  End;
  ExpErr := False; ExpChg := 0;
  ExpErr := Not RsSend('( open-root ( ( ) ' + RsS('d0') + ') ) ');
  If CopyFrom <> '' Then
  Begin
    { dossier parent ouvert, puis add-dir avec copie }
    K := Length(Dir);
    While (K > 0) And (Dir[K] <> '/') Do Dec(K);
    Par := Copy(Dir, 1, K - 1);
    Tok := ExpOpenPath(Par, Toks, True);
    Dt := NewTok('d');
    ExpErr := ExpErr Or Not RsSend('( add-dir ( ' + RsS(Dir) + RsS(Tok) + RsS(Dt) + '( ' +
      RsS(XUrl + '/' + UrlEnc(CopyFrom)) + IStr(CopyRev) + ' ) ) ) ');
    ExpDiff(OldT, C.Tree, Dir, Dt, 0);
    ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS(Dt) + ') ) ');
  End
  Else
  Begin
    Tok := ExpOpenPath(Dir, Toks, True);
    ExpDiff(OldT, C.Tree, Dir, Tok, 0);
  End;
  ExpClosePath(Toks);
  BufFree(M); BufFree(Toks);
  If ExpErr Then
  Begin
    If RsErr = '' Then RsErr := NetErr;
    { le serveur a pu repondre une erreur : elle arrive avec close-edit }
  End;
  If Not SvnCommitEnd(NewRev) Then Exit;
  ExpRevProps(NewRev, C);
  Inc(StatRevs);
  ExpCommit := Not ExpErr;
End;

{ commit sans changement de fichiers (copie de branche ou etiquette) }
Function ExpCopyDir(Dir, CopyFrom : String; CopyRev : LongInt; Var Msg : TBuf; Var NewRev : LongInt; Au, Ml : String;
  Tm : LongInt) : Boolean;
Var Toks : TBuf; Tok, Dt, Par : String; K : LongInt;
Begin
  ExpCopyDir := False;
  Utf8Fix(Msg);
  If Not SvnCommitBegin(Msg) Then Exit;
  BufInit(Toks);
  ExpErr := Not RsSend('( open-root ( ( ) ' + RsS('d0') + ') ) ');
  K := Length(Dir);
  While (K > 0) And (Dir[K] <> '/') Do Dec(K);
  Par := Copy(Dir, 1, K - 1);
  Tok := ExpOpenPath(Par, Toks, True);
  Dt := NewTok('d');
  ExpErr := ExpErr Or Not RsSend('( add-dir ( ' + RsS(Dir) + RsS(Tok) + RsS(Dt) + '( ' +
    RsS(XUrl + '/' + UrlEnc(CopyFrom)) + IStr(CopyRev) + ' ) ) ) ');
  ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS(Dt) + ') ) ');
  ExpClosePath(Toks);
  BufFree(Toks);
  ExpCopyDir := SvnCommitEnd(NewRev) And Not ExpErr;
  If (NewRev > 0) And XRevOk And (Au <> '') Then
  Begin
    AuthResolve(Au, Ml, 'inconnu', Au, Ml);
    If Not SvnRevProp(NewRev, 'svn:author', Au) Then LogMsg('Attention : ' + RsErr);
    If Not SvnRevProp(NewRev, 'svn:date', UnixToIso(Tm)) Then LogMsg('Attention : ' + RsErr);
  End;
End;

{ cree les dossiers manquants (trunk, branches, tags) }
Function ExpMkDirs(Var Names : TBuf) : Boolean;
Var M : TBuf; P : LongInt; S, Dt : String; NewRev : LongInt;
Begin
  ExpMkDirs := True;
  If Names.N = 0 Then Exit;
  ExpMkDirs := False;
  BufInit(M);
  BufStr(M, CpToU8('Disposition standard (trunk, branches, tags) cr'#130#130'e par VCSMIG'#10));
  Utf8Fix(M);
  If Not SvnCommitBegin(M) Then
  Begin
    BufFree(M);
    Exit;
  End;
  BufFree(M);
  ExpErr := Not RsSend('( open-root ( ( ) ' + RsS('d0') + ') ) ');
  P := 0;
  While BufLine(Names, P, S) Do
    If S <> '' Then
    Begin
      Dt := NewTok('d');
      ExpErr := ExpErr Or Not RsSend('( add-dir ( ' + RsS(S) + RsS('d0') + RsS(Dt) + '( ) ) ) ');
      ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS(Dt) + ') ) ');
    End;
  ExpErr := ExpErr Or Not RsSend('( close-dir ( ' + RsS('d0') + ') ) ');
  ExpMkDirs := SvnCommitEnd(NewRev) And Not ExpErr;
End;

{ chaine du premier parent de H jusqu'a un commit deja migre (Stop) ou
  la racine ; les commits, du plus ancien au plus recent, dans Ch }
Procedure FirstParentChain(H : TOid; Var Ch : TOidList; Var Fork : TOid; Var HasFork : Boolean);
Var C : TCInfo; D : TBuf; R, B, I : LongInt; T : TOid; Seen : TOidSet;
Begin
  Ch.N := 0; HasFork := False;
  BufInit(D); SetInit(Seen, 1024);
  While Not MigStop Do
  Begin
    If XGet(H, R, B) Then
    Begin
      Fork := H;
      HasFork := True;
      Break;
    End;
    If Not SetAdd(Seen, H, 0) Then Break;
    If Not CommitRead(H, C, D) Then Break;
    ListAdd(Ch, H);
    If C.NPar = 0 Then Break;
    H := C.Par[0];
  End;
  { ordre chronologique }
  For I := 0 To Ch.N Div 2 - 1 Do
  Begin
    T := Ch.A^[I];
    Ch.A^[I] := Ch.A^[Ch.N - 1 - I];
    Ch.A^[Ch.N - 1 - I] := T;
  End;
  BufFree(D); SetFree(Seen);
End;

{ rejoue une branche : commits de Head non encore migres, dans Dir }
Function ExpBranch(Const Head : TOid; Dir : String; BIdx : LongInt; Var Done : LongInt; Total : LongInt) : Boolean;
Var Ch : TOidList; Fork, OldT : TOid; HasFork, First : Boolean; I, R, B, NewRev : LongInt; C : TCInfo; D, M : TBuf;
    CopyFrom : String; CopyRev : LongInt;
Begin
  ExpBranch := False;
  ListInit(Ch); BufInit(D); BufInit(M);
  FirstParentChain(Head, Ch, Fork, HasFork);
  OldT := OidZero;
  CopyFrom := ''; CopyRev := 0;
  If HasFork And XGet(Fork, R, B) Then
  Begin
    If Dir <> XBr[B] Then
    Begin
      CopyFrom := XBr[B]; CopyRev := R;
    End;
    If CommitRead(Fork, C, D) Then OldT := C.Tree;
  End;
  First := True;
  If (Ch.N = 0) And (CopyFrom <> '') Then
  Begin
    { la branche pointe sur un commit deja migre : simple copie }
    M.N := 0;
    BufStr(M, 'Branche ' + Dir + ' (copie de ' + CopyFrom + '@' + IStr(CopyRev) + ')'#10);
    If Not ExpCopyDir(Dir, CopyFrom, CopyRev, M, NewRev, '', '', 0) Then
    Begin
      LogMsg('Erreur SVN : ' + RsErr);
      ListFree(Ch); BufFree(D); BufFree(M);
      Exit;
    End;
  End;
  For I := 0 To Ch.N - 1 Do
  Begin
    If MigStop Then Break;
    If (OptMaxRev > 0) And (StatRevs >= OptMaxRev) Then Break;
    If Not CommitRead(Ch.A^[I], C, D) Then
    Begin
      LogMsg('Erreur : commit illisible ' + OidHex(Ch.A^[I]));
      Break;
    End;
    Inc(Done);
    Prog(Done, Total, 'Commit ' + Copy(OidHex(Ch.A^[I]), 1, 7) + ' -> ' + Dir);
    If First And (CopyFrom <> '') Then
    Begin
      If Not ExpCommit(Ch.A^[I], C, D, OldT, Dir, CopyFrom, CopyRev, NewRev) Then
      Begin
        LogMsg('Erreur SVN : ' + RsErr);
        ListFree(Ch); BufFree(D); BufFree(M);
        Exit;
      End;
    End
    Else If Not ExpCommit(Ch.A^[I], C, D, OldT, Dir, '', 0, NewRev) Then
    Begin
      LogMsg('Erreur SVN : ' + RsErr);
      ListFree(Ch); BufFree(D); BufFree(M);
      Exit;
    End;
    First := False;
    OldT := C.Tree;
    XPut(Ch.A^[I], NewRev, BIdx);
    LogMsg('r' + IStr(NewRev) + ' <- ' + Copy(OidHex(Ch.A^[I]), 1, 7) + ' ' + Copy(C.Subject, 1, 50));
  End;
  ListFree(Ch); BufFree(D); BufFree(M);
  ExpBranch := Not MigStop;
End;

{ nombre de commits a rejouer (pour l'avancement) }
Function CountChain(H : TOid) : LongInt;
Var C : TCInfo; D : TBuf; N : LongInt;
Begin
  BufInit(D);
  N := 0;
  While (N < 1000000) And CommitRead(H, C, D) Do
  Begin
    Inc(N);
    If C.NPar = 0 Then Break;
    H := C.Par[0];
    If (N And 255) = 0 Then Breathe(65536);
  End;
  BufFree(D);
  CountChain := N;
End;

{ exporte les references L du depot ouvert (hub) vers Url }
Function SvnExport(Url : String; Std : Boolean; Var L : TRefs; MainBr : String) : Boolean;
Var Latest, I, Main, Done, Total, T, R, B, NewRev : LongInt; Nm, Dir : String; Mk, M, D : TBuf; H, Tg : TOid;
    Ok : Boolean;
    Px, TTm : LongInt; S, TAu, TMl : String; Ci : TCInfo;
Begin
  SvnExport := False;
  UseCreds(Dst);
  While (Url <> '') And (Url[Length(Url)] = '/') Do Delete(Url, Length(Url), 1);
  If Not SvnOpen(Url) Then
  Begin
    LogMsg('Erreur SVN : ' + RsErr);
    Exit;
  End;
  XUrl := Url;
  Latest := SvnLatest;
  If Latest < 0 Then
  Begin
    LogMsg('Erreur SVN : ' + RsErr);
    SvnClose;
    Exit;
  End;
  XRevOk := SvnRevPropOk(Latest);
  If XRevOk Then LogMsg('SVN : le serveur accepte svn:author et svn:date (auteurs et dates conserv'#130's).')
  Else
  Begin
    RsErr := '';
    LogMsg('SVN : le serveur refuse de changer svn:date (crochet pre-revprop-change absent) ;');
    LogMsg('      l''auteur et la date d''origine sont '#130'crits dans chaque message.');
  End;
  { branche principale }
  Main := -1;
  For I := 0 To L.N - 1 Do If L.Name[I] = 'refs/heads/' + MainBr Then Main := I;
  If Main < 0 Then For I := 0 To L.N - 1 Do If L.Name[I] = 'refs/heads/master' Then Main := I;
  If Main < 0 Then For I := 0 To L.N - 1 Do If L.Name[I] = 'refs/heads/main' Then Main := I;
  If Main < 0 Then For I := 0 To L.N - 1 Do If (Main < 0) And StartsWith(L.Name[I], 'refs/heads/') Then Main := I;
  If Main < 0 Then
  Begin
    LogMsg('Erreur : aucune branche '#133' migrer.');
    SvnClose;
    Exit;
  End;
  BufInit(Mk); BufInit(M); BufInit(D);
  If Std Then
  Begin
    If SvnKind('trunk', Latest) <> 'dir' Then BufStr(Mk, 'trunk'#10);
    If SvnKind('branches', Latest) <> 'dir' Then BufStr(Mk, 'branches'#10);
    If SvnKind('tags', Latest) <> 'dir' Then BufStr(Mk, 'tags'#10);
    RsErr := '';
    If Not ExpMkDirs(Mk) Then
    Begin
      LogMsg('Erreur SVN : ' + RsErr);
      BufFree(Mk); BufFree(M); BufFree(D);
      SvnClose;
      Exit;
    End;
  End;
  SetInit(XRev, 4096); XN := 0; XCap := 0; XBrN := 0;
  StatRevs := 0; StatFiles := 0; StatBranches := 0; StatTags := 0;
  ExpSkipSub := False;
  Total := CountChain(L.Oid[Main]);
  Done := 0;
  If Std Then XBr[0] := 'trunk' Else XBr[0] := '';
  XBrN := 1;
  LogMsg('Branche ' + Copy(L.Name[Main], 12, 80) + ' -> ' + XUrl + '/' + XBr[0] + ' (' + IStr(Total) + ' commit(s))');
  Ok := ExpBranch(L.Oid[Main], XBr[0], 0, Done, Total);
  If Ok Then Inc(StatBranches);
  { autres branches }
  For I := 0 To L.N - 1 Do
  Begin
    If Not Ok Or MigStop Then Break;
    If (I = Main) Or Not StartsWith(L.Name[I], 'refs/heads/') Then Continue;
    If Not Std Then
    Begin
      LogMsg('Attention : branche ' + Copy(L.Name[I], 12, 80) + ' non migr'#130'e (disposition simple : une seule branche).');
      Continue;
    End;
    If XBrN >= MaxBrS Then Break;
    Nm := Copy(L.Name[I], 12, 120);
    XBr[XBrN] := 'branches/' + Nm;
    Inc(XBrN);
    LogMsg('Branche ' + Nm + ' -> ' + XUrl + '/branches/' + Nm);
    Ok := ExpBranch(L.Oid[I], XBr[XBrN - 1], XBrN - 1, Done, Total + 1);
    If Ok Then Inc(StatBranches);
  End;
  { etiquettes }
  If Std And OptTags Then
    For I := 0 To L.N - 1 Do
    Begin
      If Not Ok Or MigStop Then Break;
      If Not StartsWith(L.Name[I], 'refs/tags/') Then Continue;
      Nm := Copy(L.Name[I], 11, 120);
      H := L.Oid[I];
      M.N := 0;
      TAu := ''; TMl := ''; TTm := 0;
      If ObjRead(H, T, D) And (T = OtTag) Then
      Begin
        If TagTarget(D, Tg, T) Then H := Tg;
        R := 0;
        { etiqueteur }
        Px := 0;
        While BufLine(D, Px, S) And (S <> '') Do
          If StartsWith(S, 'tagger ') Then PersonParse(Copy(S, 8, 255), TAu, TMl, TTm, T);
        { message de l'etiquette annotee }
        T := 0;
        While (T < D.N - 1) And Not ((D.P^[T] = 10) And (D.P^[T + 1] = 10)) Do Inc(T);
        If T < D.N - 2 Then MsgSet(M, @D.P^[T + 2], D.N - T - 2);
      End;
      If M.N = 0 Then BufStr(M, 'Etiquette ' + Nm + #10);
      If (TAu = '') And CommitRead(H, Ci, D) Then
      Begin
        TAu := Ci.AName; TMl := Ci.AMail; TTm := Ci.ATime;
      End;
      If Not XGet(H, R, B) Then
      Begin
        LogMsg('Attention : '#130'tiquette ' + Nm + ' ignor'#130'e (commit hors des branches migr'#130'es).');
        Continue;
      End;
      Dir := 'tags/' + Nm;
      If Not ExpCopyDir(Dir, XBr[B], R, M, NewRev, TAu, TMl, TTm) Then
      Begin
        LogMsg('Erreur SVN : ' + RsErr);
        Ok := False;
        Break;
      End;
      Inc(StatTags);
      LogMsg('r' + IStr(NewRev) + ' : '#130'tiquette ' + Nm + ' (' + XBr[B] + '@' + IStr(R) + ')');
    End;
  SetFree(XRev);
  If XCap > 0 Then
  Begin
    FreeMem(XRevN, XCap * 4); FreeMem(XBrI, XCap * 4);
  End;
  XCap := 0;
  BufFree(Mk); BufFree(M); BufFree(D);
  SvnClose;
  SvnExport := Ok And Not MigStop;
End;

{ ==================================================================== }
{ Zstandard (RFC 8878), decompression seulement : les revlogs de        }
{ Mercurial recents sont compresses en zstd (morceaux commencant par    }
{ 28 B5 2F FD). Trames, blocs bruts/RLE/compresses, litteraux de        }
{ Huffman (1 ou 4 flux), sequences FSE (predefinies, RLE, decrites,     }
{ reprises), decalages repetes. Pas de dictionnaire.                    }
{ ==================================================================== }

Type
  TFseE = Record
    Sym, Nb : Byte;
    Base : Word;
  End;
  TFse = Record
    AL : LongInt;
    T : Array[0..511] Of TFseE;
  End;
  TCounts = Array[0..255] Of LongInt;

Var
  ZsErr : String;
  ZsP : PBytes;                        { donnees }
  ZsLo, ZsHi : LongInt;                { flux de bits : octets [ZsLo, ZsHi) }
  ZsBit : LongInt;                     { position (en bits depuis ZsLo) }
  { Huffman }
  HufSym, HufNb : Array[0..4095] Of Byte;
  HufMax : LongInt;
  HufOk : Boolean;
  { tables des sequences (reprises d'un bloc a l'autre) }
  FLL, FOF, FML : TFse;
  FOk : Array[0..2] Of Boolean;
  Rep : Array[1..3] Of LongInt;

Const
  LLBase : Array[0..35] Of LongInt = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 20, 22, 24, 28, 32,
    40, 48, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536);
  LLBits : Array[0..35] Of Byte = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4, 6, 7, 8,
    9, 10, 11, 12, 13, 14, 15, 16);
  MLBase : Array[0..52] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
    25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 37, 39, 41, 43, 47, 51, 59, 67, 83, 99, 131, 259, 515, 1027, 2051,
    4099, 8195, 16387, 32771, 65539);
  MLBits : Array[0..52] Of Byte = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 3, 3, 4, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16);
  LLDef : Array[0..35] Of LongInt = (4, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2,
    1, 1, 1, 1, 1, -1, -1, -1, -1);
  MLDef : Array[0..52] Of LongInt = (1, 4, 3, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1, -1, -1);
  OFDef : Array[0..28] Of LongInt = (1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1,
    -1, -1, -1);

Function HighBit(V : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := -1;
  While V <> 0 Do
  Begin
    Inc(N);
    V := Sr(V, 1);
  End;
  HighBit := N;
End;

{ octet I du flux (0 en dehors) }
Function ZsB(I : LongInt) : LongInt;
Begin
  If (I >= ZsLo) And (I < ZsHi) Then ZsB := ZsP^[I] Else ZsB := 0;
End;

{ N bits (N <= 24) a partir du bit B (depuis ZsLo) ; zeros hors du flux }
Function ZsBitsAt(B, N : LongInt) : LongInt;
Var V, I, S : LongInt;
Begin
  If N = 0 Then
  Begin
    ZsBitsAt := 0;
    Exit;
  End;
  If B < 0 Then
  Begin
    { bits sous le debut : zeros (poids faibles) }
    If B + N <= 0 Then ZsBitsAt := 0
    Else ZsBitsAt := ZsBitsAt(0, B + N) Shl (-B);
    Exit;
  End;
  I := ZsLo + (B Shr 3);
  S := B And 7;
  V := ZsB(I) Or (ZsB(I + 1) Shl 8) Or (ZsB(I + 2) Shl 16) Or (ZsB(I + 3) Shl 24);
  ZsBitsAt := Sr(V, S) And ((1 Shl N) - 1);
End;

{ --- flux vers l'arriere (FSE, Huffman, sequences) --- }
Function BkInit(Lo, Hi : LongInt) : Boolean;
Var L : LongInt;
Begin
  BkInit := False;
  ZsLo := Lo; ZsHi := Hi;
  If Hi <= Lo Then Exit;
  L := ZsP^[Hi - 1];
  If L = 0 Then Exit;
  ZsBit := (Hi - 1 - Lo) * 8 + HighBit(L);
  BkInit := True;
End;

Function BkRead(N : LongInt) : LongInt;
Var V : LongInt;
Begin
  If N > 24 Then
  Begin
    V := BkRead(N - 16);
    BkRead := (V Shl 16) Or BkRead(16);
    Exit;
  End;
  ZsBit := ZsBit - N;
  BkRead := ZsBitsAt(ZsBit, N);
End;

Function BkPeek(N : LongInt) : LongInt;
Begin
  BkPeek := ZsBitsAt(ZsBit - N, N);
End;

{ --- FSE : comptes normalises (flux vers l'avant) a partir de l'octet
  Lo ; rend le nombre d'octets lus (0 : erreur) --- }
Function FseReadCounts(Lo, Hi, MaxSym : LongInt; Var C : TCounts; Var AL : LongInt) : LongInt;
Var Remaining, Threshold, NbBits, Sym, Count, Mx, N0, B : LongInt; Prev0 : Boolean;
Begin
  FseReadCounts := 0;
  ZsLo := Lo; ZsHi := Hi;
  B := 0;
  AL := ZsBitsAt(B, 4) + 5;
  B := 4;
  If AL > 9 Then Exit;
  Remaining := (1 Shl AL) + 1;
  Threshold := 1 Shl AL;
  NbBits := AL + 1;
  Sym := 0; Prev0 := False;
  For N0 := 0 To 255 Do C[N0] := 0;
  While (Remaining > 1) And (Sym <= MaxSym) Do
  Begin
    If Prev0 Then
    Begin
      N0 := Sym;
      While ZsBitsAt(B, 16) = $FFFF Do
      Begin
        N0 := N0 + 24;
        B := B + 16;
      End;
      While ZsBitsAt(B, 2) = 3 Do
      Begin
        N0 := N0 + 3;
        B := B + 2;
      End;
      N0 := N0 + ZsBitsAt(B, 2);
      B := B + 2;
      If N0 > MaxSym Then Exit;
      While Sym < N0 Do
      Begin
        C[Sym] := 0;
        Inc(Sym);
      End;
      If Sym > MaxSym Then Break;
    End;
    Mx := (2 * Threshold - 1) - Remaining;
    If ZsBitsAt(B, NbBits - 1) < Mx Then
    Begin
      Count := ZsBitsAt(B, NbBits - 1);
      B := B + NbBits - 1;
    End
    Else
    Begin
      Count := ZsBitsAt(B, NbBits);
      If Count >= Threshold Then Count := Count - Mx;
      B := B + NbBits;
    End;
    Dec(Count);
    If Count < 0 Then Remaining := Remaining + Count Else Remaining := Remaining - Count;
    C[Sym] := Count;
    Inc(Sym);
    Prev0 := Count = 0;
    While (Remaining < Threshold) And (NbBits > 1) Do
    Begin
      Dec(NbBits);
      Threshold := Threshold Shr 1;
    End;
  End;
  If Remaining <> 1 Then Exit;
  FseReadCounts := (B + 7) Shr 3;
End;

Function FseBuild(Var F : TFse; Var C : TCounts; NSym, AL : LongInt) : Boolean;
Var Size, High, Step, Mask, Pos, S, I, N : LongInt; Nxt : Array[0..255] Of LongInt;
Begin
  FseBuild := False;
  F.AL := AL;
  Size := 1 Shl AL;
  High := Size - 1;
  For S := 0 To NSym - 1 Do
    If C[S] = -1 Then
    Begin
      F.T[High].Sym := S;
      Dec(High);
      Nxt[S] := 1;
    End
    Else Nxt[S] := C[S];
  Step := (Size Shr 1) + (Size Shr 3) + 3;
  Mask := Size - 1;
  Pos := 0;
  For S := 0 To NSym - 1 Do
    For I := 1 To C[S] Do
    Begin
      F.T[Pos].Sym := S;
      Repeat
        Pos := (Pos + Step) And Mask;
      Until Pos <= High;
    End;
  If Pos <> 0 Then Exit;
  For I := 0 To Size - 1 Do
  Begin
    S := F.T[I].Sym;
    N := Nxt[S];
    Inc(Nxt[S]);
    F.T[I].Nb := AL - HighBit(N);
    F.T[I].Base := (N Shl F.T[I].Nb) - Size;
  End;
  FseBuild := True;
End;

Procedure FseDefault(Var F : TFse; Which : LongInt);
Var C : TCounts; I : LongInt;
Begin
  For I := 0 To 255 Do C[I] := 0;
  Case Which Of
    0 :
      Begin
        For I := 0 To 35 Do C[I] := LLDef[I];
        Dummy := Ord(FseBuild(F, C, 36, 6));
      End;
    1 :
      Begin
        For I := 0 To 28 Do C[I] := OFDef[I];
        Dummy := Ord(FseBuild(F, C, 29, 5));
      End;
    2 :
      Begin
        For I := 0 To 52 Do C[I] := MLDef[I];
        Dummy := Ord(FseBuild(F, C, 53, 6));
      End;
  End;
End;

{ --- Huffman --- }
{ description de l'arbre a l'octet Lo ; rend les octets lus (0 : erreur) }
Function HufRead(Lo, Hi : LongInt) : LongInt;
Var Hb, N, I, Total, Rest, Last, Pos, Len, W, S, Used : LongInt; Wt : Array[0..255] Of Byte; C : TCounts;
    F : TFse; AL, S1, S2 : LongInt;
  Procedure Put(V : LongInt);
  Begin
    If N < 255 Then Wt[N] := V;
    Inc(N);
  End;
Begin
  HufRead := 0;
  If Lo >= Hi Then Exit;
  Hb := ZsP^[Lo];
  N := 0;
  If Hb < 128 Then
  Begin
    { poids compresses en FSE (deux etats) }
    If Lo + 1 + Hb > Hi Then Exit;
    Used := FseReadCounts(Lo + 1, Lo + 1 + Hb, 255, C, AL);
    If (Used = 0) Or (AL > 6) Then Exit;
    If Not FseBuild(F, C, 256, AL) Then Exit;
    If Not BkInit(Lo + 1 + Used, Lo + 1 + Hb) Then Exit;
    S1 := BkRead(AL); S2 := BkRead(AL);
    Repeat
      Put(F.T[S1].Sym);
      S1 := F.T[S1].Base + BkRead(F.T[S1].Nb);
      If ZsBit < 0 Then
      Begin
        Put(F.T[S2].Sym);
        Break;
      End;
      Put(F.T[S2].Sym);
      S2 := F.T[S2].Base + BkRead(F.T[S2].Nb);
      If ZsBit < 0 Then
      Begin
        Put(F.T[S1].Sym);
        Break;
      End;
    Until N > 255;
    HufRead := 1 + Hb;
  End
  Else
  Begin
    N := Hb - 127;
    If Lo + 1 + (N + 1) Div 2 > Hi Then Exit;
    For I := 0 To N - 1 Do
      If (I And 1) = 0 Then Wt[I] := ZsP^[Lo + 1 + I Div 2] Shr 4
      Else Wt[I] := ZsP^[Lo + 1 + I Div 2] And 15;
    HufRead := 1 + (N + 1) Div 2;
  End;
  If (N = 0) Or (N > 255) Then
  Begin
    HufRead := 0;
    Exit;
  End;
  { dernier poids implicite }
  Total := 0;
  For I := 0 To N - 1 Do
  Begin
    If Wt[I] > 12 Then
    Begin
      HufRead := 0;
      Exit;
    End;
    If Wt[I] > 0 Then Total := Total + (1 Shl (Wt[I] - 1));
  End;
  If Total = 0 Then
  Begin
    HufRead := 0;
    Exit;
  End;
  HufMax := HighBit(Total) + 1;
  Rest := (1 Shl HufMax) - Total;
  If (Rest And (Rest - 1)) <> 0 Then
  Begin
    HufRead := 0;
    Exit;
  End;
  Last := HighBit(Rest) + 1;
  Wt[N] := Last;
  Inc(N);
  If HufMax > 11 Then
  Begin
    HufRead := 0;
    Exit;
  End;
  { table : poids croissants, symboles croissants }
  Pos := 0;
  For W := 1 To HufMax Do
    For S := 0 To N - 1 Do
      If Wt[S] = W Then
      Begin
        Len := 1 Shl (W - 1);
        For I := 0 To Len - 1 Do
        Begin
          HufSym[Pos + I] := S;
          HufNb[Pos + I] := HufMax + 1 - W;
        End;
        Pos := Pos + Len;
      End;
  HufOk := Pos = (1 Shl HufMax);
  If Not HufOk Then HufRead := 0;
End;

{ un flux de Huffman (octets Lo..Hi) -> N symboles ajoutes a O }
Function HufStream(Lo, Hi, N : LongInt; Var O : TBuf) : Boolean;
Var I, X : LongInt;
Begin
  HufStream := False;
  If Not BkInit(Lo, Hi) Then Exit;
  For I := 1 To N Do
  Begin
    X := BkPeek(HufMax);
    BufByte(O, HufSym[X]);
    ZsBit := ZsBit - HufNb[X];
  End;
  HufStream := ZsBit = 0;
End;

{ section des litteraux a Lo -> Lit ; rend les octets lus (0 : erreur) }
Function ZsLiterals(Lo, Hi : LongInt; Var Lit : TBuf) : LongInt;
Var B0, Typ, Sf, Regen, Comp, Hs, H, Streams, P, S1, S2, S3, Each, Used : LongInt;
Begin
  ZsLiterals := 0;
  Lit.N := 0;
  If Lo >= Hi Then Exit;
  B0 := ZsP^[Lo];
  Typ := B0 And 3; Sf := (B0 Shr 2) And 3;
  If Typ <= 1 Then
  Begin
    Case Sf Of
      0, 2 :
        Begin
          Hs := 1; Regen := B0 Shr 3;
        End;
      1 :
        Begin
          Hs := 2; Regen := (B0 Shr 4) + (ZsP^[Lo + 1] Shl 4);
        End;
    Else
      Hs := 3; Regen := (B0 Shr 4) + (ZsP^[Lo + 1] Shl 4) + (ZsP^[Lo + 2] Shl 12);
    End;
    If Typ = 0 Then
    Begin
      If Lo + Hs + Regen > Hi Then Exit;
      BufMem(Lit, @ZsP^[Lo + Hs], Regen);
      ZsLiterals := Hs + Regen;
    End
    Else
    Begin
      If Lo + Hs >= Hi Then Exit;
      For P := 1 To Regen Do BufByte(Lit, ZsP^[Lo + Hs]);
      ZsLiterals := Hs + 1;
    End;
    Exit;
  End;
  { compresses (2) ou sans arbre (3) }
  Case Sf Of
    0, 1 :
      Begin
        Hs := 3;
        H := B0 Or (ZsP^[Lo + 1] Shl 8) Or (ZsP^[Lo + 2] Shl 16);
        Regen := (H Shr 4) And 1023; Comp := (H Shr 14) And 1023;
      End;
    2 :
      Begin
        Hs := 4;
        H := B0 Or (ZsP^[Lo + 1] Shl 8) Or (ZsP^[Lo + 2] Shl 16) Or (ZsP^[Lo + 3] Shl 24);
        Regen := Sr(H, 4) And 16383; Comp := Sr(H, 18) And 16383;
      End;
  Else
    Hs := 5;
    H := B0 Or (ZsP^[Lo + 1] Shl 8) Or (ZsP^[Lo + 2] Shl 16) Or (ZsP^[Lo + 3] Shl 24);
    Regen := Sr(H, 4) And 262143;
    Comp := Sr(H, 22) Or (ZsP^[Lo + 4] Shl 10);
  End;
  If Sf = 0 Then Streams := 1 Else Streams := 4;
  If Lo + Hs + Comp > Hi Then Exit;
  P := Lo + Hs;
  If Typ = 2 Then
  Begin
    Used := HufRead(P, Lo + Hs + Comp);
    If Used = 0 Then
    Begin
      ZsErr := 'table de Huffman invalide';
      Exit;
    End;
    P := P + Used;
  End
  Else If Not HufOk Then Exit;
  If Not BufNeed(Lit, Regen) Then Exit;
  If Streams = 1 Then
  Begin
    If Not HufStream(P, Lo + Hs + Comp, Regen, Lit) Then
    Begin
      ZsErr := 'litt'#130'raux invalides';
      Exit;
    End;
  End
  Else
  Begin
    S1 := ZsP^[P] Or (ZsP^[P + 1] Shl 8);
    S2 := ZsP^[P + 2] Or (ZsP^[P + 3] Shl 8);
    S3 := ZsP^[P + 4] Or (ZsP^[P + 5] Shl 8);
    P := P + 6;
    Each := (Regen + 3) Div 4;
    If (P + S1 + S2 + S3 > Lo + Hs + Comp) Or (Regen < 3 * Each) Then Exit;
    If Not HufStream(P, P + S1, Each, Lit) Or Not HufStream(P + S1, P + S1 + S2, Each, Lit) Or
       Not HufStream(P + S1 + S2, P + S1 + S2 + S3, Each, Lit) Or
       Not HufStream(P + S1 + S2 + S3, Lo + Hs + Comp, Regen - 3 * Each, Lit) Then
    Begin
      ZsErr := 'litt'#130'raux invalides (4 flux)';
      Exit;
    End;
  End;
  ZsLiterals := Hs + Comp;
End;

{ table d'un champ de sequence (mode M) a P ; P avance }
Function ZsTable(Var F : TFse; Which, M : LongInt; Var P : LongInt; Hi, MaxSym, MaxAL : LongInt) : Boolean;
Var C : TCounts; AL, Used : LongInt;
Begin
  ZsTable := False;
  Case M Of
    0 : FseDefault(F, Which);
    1 :
      Begin
        If P >= Hi Then Exit;
        F.AL := 0;
        F.T[0].Sym := ZsP^[P]; F.T[0].Nb := 0; F.T[0].Base := 0;
        Inc(P);
      End;
    2 :
      Begin
        Used := FseReadCounts(P, Hi, MaxSym, C, AL);
        If (Used = 0) Or (AL > MaxAL) Then Exit;
        If Not FseBuild(F, C, MaxSym + 1, AL) Then Exit;
        P := P + Used;
      End;
    3 : If Not FOk[Which] Then Exit;
  End;
  FOk[Which] := True;
  ZsTable := True;
End;

{ bloc compresse (octets Lo..Hi) ajoute a O }
Function ZsBlock(Lo, Hi : LongInt; Var O : TBuf; FrameStart : LongInt) : Boolean;
Var Lit : TBuf; P, N, NSeq, Modes, SL, SO, SM, I, LL, ML, OV, OC, Ofs, LitPos, K, Src, Idx : LongInt;
Begin
  ZsBlock := False;
  BufInit(Lit);
  N := ZsLiterals(Lo, Hi, Lit);
  If N = 0 Then
  Begin
    If ZsErr = '' Then ZsErr := 'litt'#130'raux invalides';
    BufFree(Lit);
    Exit;
  End;
  P := Lo + N;
  If P >= Hi Then NSeq := 0
  Else
  Begin
    NSeq := ZsP^[P];
    If NSeq < 128 Then Inc(P)
    Else If NSeq < 255 Then
    Begin
      NSeq := ((NSeq - 128) Shl 8) + ZsP^[P + 1];
      P := P + 2;
    End
    Else
    Begin
      NSeq := ZsP^[P + 1] + (ZsP^[P + 2] Shl 8) + $7F00;
      P := P + 3;
    End;
  End;
  LitPos := 0;
  If NSeq > 0 Then
  Begin
    Modes := ZsP^[P];
    Inc(P);
    If Not ZsTable(FLL, 0, (Modes Shr 6) And 3, P, Hi, 35, 9) Or
       Not ZsTable(FOF, 1, (Modes Shr 4) And 3, P, Hi, 31, 8) Or
       Not ZsTable(FML, 2, (Modes Shr 2) And 3, P, Hi, 52, 9) Then
    Begin
      ZsErr := 'tables FSE invalides';
      BufFree(Lit);
      Exit;
    End;
    If Not BkInit(P, Hi) Then
    Begin
      ZsErr := 'flux de s'#130'quences invalide';
      BufFree(Lit);
      Exit;
    End;
    SL := BkRead(FLL.AL); SO := BkRead(FOF.AL); SM := BkRead(FML.AL);
    For I := 1 To NSeq Do
    Begin
      OC := FOF.T[SO].Sym;
      K := FML.T[SM].Sym; If K > 52 Then K := 52;
      Idx := FLL.T[SL].Sym; If Idx > 35 Then Idx := 35;
      If OC > 31 Then
      Begin
        ZsErr := 'd'#130'calage invalide';
        BufFree(Lit);
        Exit;
      End;
      OV := (1 Shl OC) + BkRead(OC);
      ML := MLBase[K] + BkRead(MLBits[K]);
      LL := LLBase[Idx] + BkRead(LLBits[Idx]);
      { decalages repetes }
      If OV > 3 Then
      Begin
        Ofs := OV - 3;
        Rep[3] := Rep[2]; Rep[2] := Rep[1]; Rep[1] := Ofs;
      End
      Else
      Begin
        Idx := OV - 1;
        If LL = 0 Then Inc(Idx);
        If Idx = 0 Then Ofs := Rep[1]
        Else If Idx = 3 Then
        Begin
          Ofs := Rep[1] - 1;
          Rep[3] := Rep[2]; Rep[2] := Rep[1]; Rep[1] := Ofs;
        End
        Else If Idx = 1 Then
        Begin
          Ofs := Rep[2];
          Rep[2] := Rep[1]; Rep[1] := Ofs;
        End
        Else
        Begin
          Ofs := Rep[3];
          Rep[3] := Rep[2]; Rep[2] := Rep[1]; Rep[1] := Ofs;
        End;
      End;
      { litteraux puis copie }
      If LitPos + LL > Lit.N Then
      Begin
        ZsErr := 's'#130'quence hors des litt'#130'raux';
        BufFree(Lit);
        Exit;
      End;
      BufMem(O, @Lit.P^[LitPos], LL);
      LitPos := LitPos + LL;
      If (Ofs <= 0) Or (Ofs > O.N - FrameStart) Then
      Begin
        ZsErr := 'd'#130'calage hors des donn'#130'es';
        BufFree(Lit);
        Exit;
      End;
      If Not BufNeed(O, O.N + ML) Then
      Begin
        BufFree(Lit);
        Exit;
      End;
      Src := O.N - Ofs;
      For K := 0 To ML - 1 Do O.P^[O.N + K] := O.P^[Src + K];
      O.N := O.N + ML;
      If I < NSeq Then
      Begin
        SL := FLL.T[SL].Base + BkRead(FLL.T[SL].Nb);
        SM := FML.T[SM].Base + BkRead(FML.T[SM].Nb);
        SO := FOF.T[SO].Base + BkRead(FOF.T[SO].Nb);
      End;
    End;
    If ZsBit <> 0 Then
    Begin
      ZsErr := 'flux de s'#130'quences mal termin'#130;
      BufFree(Lit);
      Exit;
    End;
  End;
  BufMem(O, @Lit.P^[LitPos], Lit.N - LitPos);
  BufFree(Lit);
  ZsBlock := Not BufOom;
End;

{ trames zstd de P[Ofs..Ofs+N) -> O (ajoute) }
Function ZstdDecode(P : PBytes; Ofs, N : LongInt; Var O : TBuf) : Boolean;
Var E, Fhd, Hb, Typ, Sz, Last, K, Start, FcsLen, DidLen : LongInt;
Begin
  ZstdDecode := False;
  ZsErr := '';
  ZsP := P;
  E := Ofs + N;
  While Ofs + 4 <= E Do
  Begin
    { trame sautable }
    If (P^[Ofs + 3] = $18) And (P^[Ofs + 2] = $4D) And (P^[Ofs + 1] = $2A) And ((P^[Ofs] And $F0) = $50) Then
    Begin
      Sz := P^[Ofs + 4] Or (P^[Ofs + 5] Shl 8) Or (P^[Ofs + 6] Shl 16) Or (P^[Ofs + 7] Shl 24);
      Ofs := Ofs + 8 + Sz;
      Continue;
    End;
    If Not ((P^[Ofs] = $28) And (P^[Ofs + 1] = $B5) And (P^[Ofs + 2] = $2F) And (P^[Ofs + 3] = $FD)) Then
    Begin
      ZsErr := 'trame zstd invalide';
      Exit;
    End;
    Fhd := P^[Ofs + 4];
    Ofs := Ofs + 5;
    If (Fhd And $20) = 0 Then Inc(Ofs);          { descripteur de fenetre }
    Case Fhd And 3 Of
      0 : DidLen := 0;
      1 : DidLen := 1;
      2 : DidLen := 2;
    Else
      DidLen := 4;
    End;
    If DidLen > 0 Then
    Begin
      ZsErr := 'dictionnaire zstd non pris en charge';
      Exit;
    End;
    Case Fhd Shr 6 Of
      0 : If (Fhd And $20) <> 0 Then FcsLen := 1 Else FcsLen := 0;
      1 : FcsLen := 2;
      2 : FcsLen := 4;
    Else
      FcsLen := 8;
    End;
    Ofs := Ofs + DidLen + FcsLen;
    Start := O.N;
    Rep[1] := 1; Rep[2] := 4; Rep[3] := 8;
    HufOk := False;
    FOk[0] := False; FOk[1] := False; FOk[2] := False;
    Repeat
      If Ofs + 3 > E Then
      Begin
        ZsErr := 'bloc zstd tronqu'#130;
        Exit;
      End;
      Hb := P^[Ofs] Or (P^[Ofs + 1] Shl 8) Or (P^[Ofs + 2] Shl 16);
      Ofs := Ofs + 3;
      Last := Hb And 1; Typ := (Hb Shr 1) And 3; Sz := Hb Shr 3;
      Case Typ Of
        0 :
          Begin
            If Ofs + Sz > E Then Exit;
            BufMem(O, @P^[Ofs], Sz);
            Ofs := Ofs + Sz;
          End;
        1 :
          Begin
            If Ofs >= E Then Exit;
            For K := 1 To Sz Do BufByte(O, P^[Ofs]);
            Inc(Ofs);
          End;
        2 :
          Begin
            If Ofs + Sz > E Then Exit;
            If Not ZsBlock(Ofs, Ofs + Sz, O, Start) Then Exit;
            Ofs := Ofs + Sz;
          End;
      Else
        ZsErr := 'bloc zstd r'#130'serv'#130;
        Exit;
      End;
      Breathe(Sz);
    Until Last = 1;
    If (Fhd And 4) <> 0 Then Ofs := Ofs + 4;      { somme de controle (non verifiee) }
  End;
  ZstdDecode := Not BufOom;
End;

{ ==================================================================== }
{ Mercurial (depot .hg local) : revlog v1 (index de 64 octets, donnees  }
{ en ligne ou dans .d, zlib, deltas bdiff, generaldelta), journal des   }
{ modifications, manifestes, fichiers ; chaque modification devient un  }
{ commit de git                                                         }
{ ==================================================================== }

Type
  TRevlog = Record
    Name : String;                     { fichier .i }
    Ix : TBuf;                         { index (et donnees si en ligne) }
    Inline, GenD : Boolean;
    DH : LongInt;                      { fichier .d (-1 : aucun) }
    N : LongInt;
    EPos, Start, CLen, ULen, Base, P1, P2 : PLongs;
    Node : POids;
    CRev : LongInt;                    { texte en cache }
    Cache : TBuf;
    Open : Boolean;
  End;
  PRevlog = ^TRevlog;

Var
  HgErr : String;
  HgStore : String;                    { .hg\store ou .hg }
  HgFnc, HgDot, HgStoreOn : Boolean;
  HgCl, HgMf : PRevlog;
  HgFl : Array[0..15] Of PRevlog;      { fichiers ouverts (cache) }
  HgFlNext : LongInt;

Procedure RlClose(Var R : TRevlog);
Begin
  If Not R.Open Then Exit;
  BufFree(R.Ix); BufFree(R.Cache);
  If R.DH >= 0 Then PClose(R.DH);
  If R.N > 0 Then
  Begin
    FreeMem(R.EPos, R.N * 4); FreeMem(R.Start, R.N * 4); FreeMem(R.CLen, R.N * 4);
    FreeMem(R.ULen, R.N * 4); FreeMem(R.Base, R.N * 4); FreeMem(R.P1, R.N * 4);
    FreeMem(R.P2, R.N * 4); FreeMem(R.Node, R.N * 20);
  End;
  R.N := 0; R.Open := False; R.DH := -1;
End;

Function RlOpen(Var R : TRevlog; Name : String) : Boolean;
Var Hd, Pos, I, Cnt, V : LongInt; Dn : String;
Begin
  RlOpen := False;
  R.Open := False; R.N := 0; R.DH := -1; R.CRev := -1;
  R.Name := Name;
  BufInit(R.Ix); BufInit(R.Cache);
  If Not FileLoad(Name, R.Ix, 268435456) Then
  Begin
    HgErr := 'fichier illisible : ' + Name;
    Exit;
  End;
  R.Open := True;
  If R.Ix.N = 0 Then
  Begin
    RlOpen := True;
    Exit;
  End;
  Hd := BE32(R.Ix.P, 0);
  V := Hd And $FFFF;
  If V <> 1 Then
  Begin
    If V = 0 Then HgErr := 'revlog v0 (Mercurial trop ancien) non pris en charge : ' + Name
    Else HgErr := 'format de revlog ' + IStr(V) + ' non pris en charge : ' + Name;
    RlClose(R);
    Exit;
  End;
  R.Inline := (Hd And $10000) <> 0;
  R.GenD := (Hd And $20000) <> 0;
  { nombre d'entrees }
  If R.Inline Then
  Begin
    Pos := 0; Cnt := 0;
    While Pos + 64 <= R.Ix.N Do
    Begin
      Inc(Cnt);
      Pos := Pos + 64 + BE32(R.Ix.P, Pos + 8);
    End;
  End
  Else Cnt := R.Ix.N Div 64;
  R.N := Cnt;
  GetMem(R.EPos, Cnt * 4 + 4); GetMem(R.Start, Cnt * 4 + 4); GetMem(R.CLen, Cnt * 4 + 4);
  GetMem(R.ULen, Cnt * 4 + 4); GetMem(R.Base, Cnt * 4 + 4); GetMem(R.P1, Cnt * 4 + 4);
  GetMem(R.P2, Cnt * 4 + 4); GetMem(R.Node, Cnt * 20 + 20);
  Pos := 0;
  For I := 0 To Cnt - 1 Do
  Begin
    R.EPos^[I] := Pos;
    R.Start^[I] := 0;
    R.CLen^[I] := BE32(R.Ix.P, Pos + 8);
    R.ULen^[I] := BE32(R.Ix.P, Pos + 12);
    R.Base^[I] := BE32(R.Ix.P, Pos + 16);
    R.P1^[I] := BE32(R.Ix.P, Pos + 24);
    R.P2^[I] := BE32(R.Ix.P, Pos + 28);
    OidFrom(R.Ix.P, Pos + 32, R.Node^[I]);
    If R.Inline Then Pos := Pos + 64 + R.CLen^[I] Else Pos := Pos + 64;
  End;
  { decalage des donnees : 6 octets (on garde les 32 bits du bas) }
  For I := 1 To Cnt - 1 Do
    R.Start^[I] := BE32(R.Ix.P, R.EPos^[I] + 2);
  If Not R.Inline Then
  Begin
    Dn := Copy(Name, 1, Length(Name) - 1) + 'd';
    If Not POpenRead(Dn, R.DH) Then
    Begin
      HgErr := 'fichier illisible : ' + Dn;
      RlClose(R);
      Exit;
    End;
  End;
  RlOpen := True;
End;

{ morceau de la revision Rev (decompresse) -> O }
Function RlChunk(Var R : TRevlog; Rev : LongInt; Var O : TBuf) : Boolean;
Var Raw : TBuf; P : PBytes; Ofs, L, Used, Got : LongInt;
Begin
  RlChunk := False;
  O.N := 0;
  L := R.CLen^[Rev];
  If L = 0 Then
  Begin
    RlChunk := True;
    Exit;
  End;
  BufInit(Raw);
  If R.Inline Then
  Begin
    P := R.Ix.P;
    Ofs := R.EPos^[Rev] + 64;
    If Ofs + L > R.Ix.N Then
    Begin
      HgErr := 'revlog tronqu'#130' : ' + R.Name;
      Exit;
    End;
  End
  Else
  Begin
    If Not BufNeed(Raw, L) Then Exit;
    Got := PReadAt(R.DH, R.Start^[Rev], Raw.P, L);
    If Got <> L Then
    Begin
      HgErr := 'revlog tronqu'#130' : ' + R.Name;
      BufFree(Raw);
      Exit;
    End;
    Raw.N := L;
    P := Raw.P; Ofs := 0;
  End;
  Case Chr(P^[Ofs]) Of
    'x' :
      Begin
        If ZInflate(P, Ofs, L, O, Used) Then RlChunk := True
        Else HgErr := 'zlib : revlog illisible ' + R.Name;
      End;
    'u' :
      Begin
        BufMem(O, @P^[Ofs + 1], L - 1);
        RlChunk := True;
      End;
    #0 :
      Begin
        BufMem(O, @P^[Ofs], L);
        RlChunk := True;
      End;
    '(' :
      Begin
        If ZstdDecode(P, Ofs, L, O) Then RlChunk := True
        Else HgErr := 'zstd : ' + ZsErr + ' (' + R.Name + ')';
      End;
  Else
    HgErr := 'morceau de revlog inconnu : ' + R.Name;
  End;
  BufFree(Raw);
End;

{ applique un delta bdiff D a T -> O }
Function BdApply(Var T, D, O : TBuf) : Boolean;
Var P, Last, S, E, L : LongInt;
Begin
  BdApply := False;
  O.N := 0;
  P := 0; Last := 0;
  While P + 12 <= D.N Do
  Begin
    S := BE32(D.P, P); E := BE32(D.P, P + 4); L := BE32(D.P, P + 8);
    P := P + 12;
    If (S < Last) Or (E < S) Or (E > T.N) Or (P + L > D.N) Then Exit;
    BufMem(O, @T.P^[Last], S - Last);
    BufMem(O, @D.P^[P], L);
    P := P + L;
    Last := E;
  End;
  BufMem(O, @T.P^[Last], T.N - Last);
  BdApply := Not BufOom;
End;

{ texte complet de la revision Rev -> O }
Function RlText(Var R : TRevlog; Rev : LongInt; Var O : TBuf) : Boolean;
Var Chain : PLongs; N, Cur, B, K : LongInt; T, D, X : TBuf; FromCache : Boolean;
Begin
  RlText := False;
  O.N := 0;
  If (Rev < 0) Or (Rev >= R.N) Then
  Begin
    HgErr := 'r'#130'vision absente de ' + R.Name;
    Exit;
  End;
  If Rev = R.CRev Then
  Begin
    BufMem(O, R.Cache.P, R.Cache.N);
    RlText := True;
    Exit;
  End;
  GetMem(Chain, (R.N + 1) * 4);
  N := 0; Cur := Rev; FromCache := False;
  Repeat
    If Cur = R.CRev Then
    Begin
      FromCache := True;
      Break;
    End;
    Chain^[N] := Cur;
    Inc(N);
    If R.GenD Then B := R.Base^[Cur] Else
    Begin
      If R.Base^[Cur] = Cur Then B := Cur Else B := Cur - 1;
    End;
    If (B = Cur) Or (B < 0) Or (N > R.N) Then Break;
    Cur := B;
  Until False;
  BufInit(T); BufInit(D); BufInit(X);
  If FromCache Then BufMem(T, R.Cache.P, R.Cache.N)
  Else
  Begin
    Dec(N);
    If Not RlChunk(R, Chain^[N], T) Then
    Begin
      FreeMem(Chain, (R.N + 1) * 4);
      BufFree(T); BufFree(D); BufFree(X);
      Exit;
    End;
  End;
  For K := N - 1 DownTo 0 Do
  Begin
    If Not RlChunk(R, Chain^[K], D) Or Not BdApply(T, D, X) Then
    Begin
      If HgErr = '' Then HgErr := 'delta invalide dans ' + R.Name;
      FreeMem(Chain, (R.N + 1) * 4);
      BufFree(T); BufFree(D); BufFree(X);
      Exit;
    End;
    T.N := 0;
    BufMem(T, X.P, X.N);
  End;
  FreeMem(Chain, (R.N + 1) * 4);
  BufMem(O, T.P, T.N);
  R.Cache.N := 0;
  BufMem(R.Cache, T.P, T.N);
  R.CRev := Rev;
  BufFree(T); BufFree(D); BufFree(X);
  RlText := Not BufOom;
End;

Function RlFind(Var R : TRevlog; Const H : TOid; Guess : LongInt) : LongInt;
Var I : LongInt;
Begin
  RlFind := -1;
  If (Guess >= 0) And (Guess < R.N) And OidEq(R.Node^[Guess], H) Then
  Begin
    RlFind := Guess;
    Exit;
  End;
  For I := R.N - 1 DownTo 0 Do
    If OidEq(R.Node^[I], H) Then
    Begin
      RlFind := I;
      Exit;
    End;
End;

{ nom de fichier du depot -> fichier du magasin : 'data/' + nom + '.i'
  code comme Mercurial (encodedir, majuscules en _x, ~XX, dotencode,
  noms reserves de Windows) }
Function HgHx(V : LongInt) : String;
Const Hd : String[16] = '0123456789abcdef';
Begin
  HgHx := '~' + Hd[(V Shr 4) + 1] + Hd[(V And 15) + 1];
End;

Function HgEncode(Path : String) : String;
Var S, Comp, R, E : String; K, I, L : LongInt; C : Char;
Begin
  S := 'data/' + Path + '.i';
  If Not HgStoreOn Then
  Begin
    HgEncode := S;
    Exit;
  End;
  { encodedir }
  R := '';
  While S <> '' Do
  Begin
    K := Pos('/', S);
    If K = 0 Then
    Begin
      R := R + S;
      S := '';
    End
    Else
    Begin
      Comp := Copy(S, 1, K - 1);
      S := Copy(S, K + 1, 255);
      If EndsWith(Comp, '.i') Or EndsWith(Comp, '.d') Or EndsWith(Comp, '.hg') Then Comp := Comp + '.hg';
      R := R + Comp + '/';
    End;
  End;
  { encodefilename }
  E := '';
  For I := 1 To Length(R) Do
  Begin
    C := R[I];
    If (C >= 'A') And (C <= 'Z') Then E := E + '_' + Chr(Ord(C) + 32)
    Else If C = '_' Then E := E + '__'
    Else If (Ord(C) < 32) Or (Ord(C) > 126) Or (C In ['\', ':', '*', '?', '"', '<', '>', '|']) Then E := E + HgHx(Ord(C))
    Else E := E + C;
  End;
  If Not HgFnc Then
  Begin
    HgEncode := E;
    Exit;
  End;
  { auxencode, element par element }
  R := '';
  S := E;
  While S <> '' Do
  Begin
    K := Pos('/', S);
    If K = 0 Then
    Begin
      Comp := S;
      S := '';
    End
    Else
    Begin
      Comp := Copy(S, 1, K - 1);
      S := Copy(S, K + 1, 255);
    End;
    If Comp <> '' Then
    Begin
      If HgDot And (Comp[1] In ['.', ' ']) Then Comp := HgHx(Ord(Comp[1])) + Copy(Comp, 2, 255)
      Else
      Begin
        L := Pos('.', Comp) - 1;
        If L < 0 Then L := Length(Comp);
        E := Copy(Comp, 1, 3);
        If ((L = 3) And ((E = 'aux') Or (E = 'con') Or (E = 'prn') Or (E = 'nul'))) Or
           ((L = 4) And ((E = 'com') Or (E = 'lpt')) And (Comp[4] >= '1') And (Comp[4] <= '9')) Then
          Comp := Copy(Comp, 1, 2) + HgHx(Ord(Comp[3])) + Copy(Comp, 4, 255);
      End;
      If Comp[Length(Comp)] In ['.', ' '] Then
        Comp := Copy(Comp, 1, Length(Comp) - 1) + HgHx(Ord(Comp[Length(Comp)]));
    End;
    R := R + Comp;
    If K > 0 Then R := R + '/';
  End;
  HgEncode := R;
End;

{ revlog d'un fichier (cache de 16) }
Function HgFile(Const Path : String) : PRevlog;
Var I : LongInt; E, Fn : String; R : PRevlog;
Begin
  HgFile := Nil;
  E := HgEncode(Path);
  If HgFnc And (Length(E) > 120) Then
  Begin
    HgErr := 'nom de fichier trop long pour le magasin (codage par empreinte non pris en charge) : ' + Path;
    Exit;
  End;
  Fn := HgStore + '\' + DiskName(ReplChar(E, '/', '\'));
  For I := 0 To 15 Do
    If (HgFl[I] <> Nil) And (HgFl[I]^.Name = Fn) Then
    Begin
      HgFile := HgFl[I];
      Exit;
    End;
  I := HgFlNext;
  HgFlNext := (HgFlNext + 1) And 15;
  If HgFl[I] <> Nil Then
  Begin
    RlClose(HgFl[I]^);
    Dispose(HgFl[I]);
    HgFl[I] := Nil;
  End;
  New(R);
  If Not RlOpen(R^, Fn) Then
  Begin
    Dispose(R);
    Exit;
  End;
  HgFl[I] := R;
  HgFile := R;
End;

Procedure HgCloseAll;
Var I : LongInt;
Begin
  For I := 0 To 15 Do
    If HgFl[I] <> Nil Then
    Begin
      RlClose(HgFl[I]^);
      Dispose(HgFl[I]);
      HgFl[I] := Nil;
    End;
  If HgCl <> Nil Then
  Begin
    RlClose(HgCl^);
    Dispose(HgCl);
    HgCl := Nil;
  End;
  If HgMf <> Nil Then
  Begin
    RlClose(HgMf^);
    Dispose(HgMf);
    HgMf := Nil;
  End;
End;

{ ouvre le depot Path (dossier qui contient .hg) }
Function HgOpenRepo(Path : String) : Boolean;
Var B : TBuf; P : LongInt; S, Hg : String;
Begin
  HgOpenRepo := False;
  HgErr := '';
  Path := DirOf(Path);
  Hg := Path + '\.hg';
  If Not PIsDir(Hg) Then
  Begin
    If PIsFile(Path + '\00changelog.i') Or PIsDir(Path + '\store') Then Hg := Path
    Else
    Begin
      HgErr := 'pas de d'#130'p'#147't Mercurial (.hg) dans ' + Path;
      Exit;
    End;
  End;
  HgFnc := False; HgDot := False; HgStoreOn := False;
  BufInit(B);
  If FileLoad(Hg + '\requires', B, 65536) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      S := Trim(S);
      If S = 'store' Then HgStoreOn := True
      Else If S = 'fncache' Then HgFnc := True
      Else If S = 'dotencode' Then HgDot := True
      Else If (S = 'exp-revlogv2.2') Or (S = 'revlogv2') Or (S = 'changelogv2') Then
      Begin
        HgErr := 'format Mercurial ' + S + ' non pris en charge';
        BufFree(B);
        Exit;
      End;
    End;
  End;
  B.N := 0;
  If FileLoad(Hg + '\store\requires', B, 65536) Then
  Begin
    P := 0;
    While BufLine(B, P, S) Do
    Begin
      S := Trim(S);
      If S = 'fncache' Then HgFnc := True
      Else If S = 'dotencode' Then HgDot := True
      Else If S = 'store' Then HgStoreOn := True;
    End;
  End;
  BufFree(B);
  If PIsDir(Hg + '\store') Then
  Begin
    HgStore := Hg + '\store';
    HgStoreOn := HgFnc;
    If Not HgFnc Then HgStoreOn := False;
  End
  Else HgStore := Hg;
  New(HgCl); New(HgMf);
  HgCl^.Open := False; HgMf^.Open := False;
  If Not RlOpen(HgCl^, HgStore + '\00changelog.i') Then
  Begin
    If Not PIsFile(HgStore + '\00changelog.i') Then
    Begin
      HgErr := '';
      HgCl^.N := 0;
      HgOpenRepo := True;
      Exit;
    End;
    Exit;
  End;
  If Not RlOpen(HgMf^, HgStore + '\00manifest.i') Then Exit;
  HgOpenRepo := True;
End;

{ modification Rev : manifeste, auteur, date, fuseau, branche, message }
Type
  THgCs = Record
    Mf : TOid;
    User : String;
    Time, Tz : LongInt;
    Branch : String[100];
    Close : Boolean;
    MsgO, MsgL : LongInt;              { message dans le texte }
  End;

Procedure HgParseCs(Var T : TBuf; Var C : THgCs);
Var P, Q, K : LongInt; S, X, E : String;
Begin
  C.Mf := OidZero; C.User := ''; C.Time := 0; C.Tz := 0; C.Branch := 'default'; C.Close := False;
  C.MsgO := T.N; C.MsgL := 0;
  P := 0;
  If BufLine(T, P, S) Then Dummy := Ord(OidParse(Copy(S, 1, 40), C.Mf));
  If BufLine(T, P, S) Then C.User := S;
  If BufLine(T, P, S) Then
  Begin
    K := Pos(' ', S);
    X := Copy(S, 1, K - 1);
    If Pos('.', X) > 0 Then X := Copy(X, 1, Pos('.', X) - 1);
    C.Time := SVal(X, 0);
    S := Copy(S, K + 1, 255);
    K := Pos(' ', S);
    If K > 0 Then
    Begin
      C.Tz := SVal(Copy(S, 1, K - 1), 0);
      E := Copy(S, K + 1, 255);
      { extra : cle:valeur separes par \0 ; \\ \n \0 echappes }
      While E <> '' Do
      Begin
        K := Pos(#0, E);
        If K > 0 Then
        Begin
          X := Copy(E, 1, K - 1);
          E := Copy(E, K + 1, 255);
        End
        Else
        Begin
          X := E;
          E := '';
        End;
        If StartsWith(X, 'branch:') Then C.Branch := Copy(X, 8, 100);
        If X = 'close:1' Then C.Close := True;
      End;
    End
    Else C.Tz := SVal(S, 0);
  End;
  { fichiers, puis ligne vide, puis message }
  While P < T.N Do
  Begin
    Q := P;
    If T.P^[Q] = 10 Then
    Begin
      C.MsgO := Q + 1;
      C.MsgL := T.N - C.MsgO;
      Break;
    End;
    If Not BufLine(T, P, S) Then Break;
  End;
End;

{ ligne de manifeste a Pos : chemin, empreinte, drapeaux ; Pos avance }
Function MfNext(Var M : TBuf; Var Pos : LongInt; Var Path : String; Var H : TOid; Var Fl : Char) : Boolean;
Var Z, E : LongInt;
Begin
  MfNext := False;
  If Pos >= M.N Then Exit;
  Z := Pos;
  While (Z < M.N) And (M.P^[Z] <> 0) Do Inc(Z);
  E := Z;
  While (E < M.N) And (M.P^[E] <> 10) Do Inc(E);
  If Z + 41 > E Then Exit;
  Path := BufStrAt(M, Pos, MinI(Z - Pos, 255));
  Dummy := Ord(HexTo(BufStrAt(M, Z + 1, 40), 1, @H, 20));
  If E > Z + 41 Then Fl := Chr(M.P^[Z + 41]) Else Fl := ' ';
  Pos := E + 1;
  MfNext := True;
End;

{ fichier (empreinte de Mercurial) -> blob de git ; cache }
Var
  HgBlob : TOidSet;
  HgBlobL : TOidList;

Function HgFileBlob(Const Path : String; Const FN : TOid; Fl : Char; Var B : TOid) : Boolean;
Var R : PRevlog; Rev, V, K : LongInt; T : TBuf; Key : TOid;
Begin
  HgFileBlob := False;
  { la cle melange l'empreinte et le drapeau de lien (meme contenu) }
  Key := FN;
  If SetGet(HgBlob, Key, V) Then
  Begin
    B := HgBlobL.A^[V];
    HgFileBlob := True;
    Exit;
  End;
  R := HgFile(Path);
  If R = Nil Then Exit;
  Rev := RlFind(R^, FN, R^.N - 1);
  If Rev < 0 Then
  Begin
    HgErr := 'r'#130'vision de fichier absente : ' + Path;
    Exit;
  End;
  BufInit(T);
  If Not RlText(R^, Rev, T) Then
  Begin
    BufFree(T);
    Exit;
  End;
  { metadonnees de copie : \1\n ... \1\n }
  If (T.N >= 2) And (T.P^[0] = 1) And (T.P^[1] = 10) Then
  Begin
    K := 2;
    While (K + 1 < T.N) And Not ((T.P^[K] = 1) And (T.P^[K + 1] = 10)) Do Inc(K);
    If K + 1 < T.N Then
    Begin
      Move(T.P^[K + 2], T.P^[0], T.N - K - 2);
      T.N := T.N - K - 2;
    End;
  End;
  HgFileBlob := ObjPutBuf(OtBlob, T, B);
  If SetAdd(HgBlob, Key, HgBlobL.N) Then ListAdd(HgBlobL, B);
  Inc(StatFiles);
  BufFree(T);
End;

Function HgMode(Fl : Char) : LongInt;
Begin
  If Fl = 'x' Then HgMode := $81ED
  Else If Fl = 'l' Then HgMode := $A000
  Else HgMode := $81A4;
End;

{ releve (panneau) ou import (Write) }
Function HgImport(Path : String; Write : Boolean; P : PSide) : Boolean;
Var I, J, Mr, Po, Pn, Px, Total : LongInt; T, Mn, Mo, Ms, Tg : TBuf; C : THgCs; Gc : POids; Ci : TCInfo;
    Root, Bl, Ho, Hn, H : TOid; Fo, Fn : Char; No, Nn, S, Nm, Ml, Br : String; HasO, HasN : Boolean;
    Ok : Boolean; Hm : TOid; K, Done : LongInt;
Begin
  HgImport := False;
  If Not HgOpenRepo(Path) Then
  Begin
    LogMsg('Erreur Mercurial : ' + HgErr);
    HgCloseAll;
    Exit;
  End;
  Total := HgCl^.N;
  If Not Write Then
  Begin
    BufInit(T);
    For I := Total - 1 DownTo 0 Do
    Begin
      If MigStop Then Break;
      If (Total - I > MaxShow) Then
      Begin
        Inc(P^.RevN);
        Continue;
      End;
      If Not RlText(HgCl^, I, T) Then Break;
      HgParseCs(T, C);
      S := BufStrAt(T, C.MsgO, MinI(C.MsgL, 120));
      If Pos(#10, S) > 0 Then S := Copy(S, 1, Pos(#10, S) - 1);
      K := Pos('<', C.User);
      If K > 1 Then Nm := Trim(Copy(C.User, 1, K - 1)) Else Nm := C.User;
      SideRev(P, IStr(I) + ':' + Copy(OidHex(HgCl^.Node^[I]), 1, 6), U8ToCp(Nm), C.Time, U8ToCp(S));
      Br := C.Branch;
      K := 0;
      While (K < P^.BrN) And (P^.BrName[K] <> Br) Do Inc(K);
      If K = P^.BrN Then SideBr(P, Br, 'B');
      AuthResolve(Nm, '', 'inconnu', S, Ml);
      Breathe(4096);
    End;
    BufFree(T);
    HgCloseAll;
    HgImport := True;
    Exit;
  End;
  { import }
  GetMem(Gc, (Total + 1) * 20);
  BufInit(T); BufInit(Mn); BufInit(Mo); BufInit(Ms); BufInit(Tg);
  SetInit(HgBlob, 4096); ListInit(HgBlobL);
  SnapInit(Snap); DirCacheClear;
  ImpRefs^.N := 0;
  StatRevs := 0; StatFiles := 0;
  Ok := True; Done := 0;
  For I := 0 To Total - 1 Do
  Begin
    If MigStop Then
    Begin
      Ok := False;
      Break;
    End;
    If (OptMaxRev > 0) And (I >= OptMaxRev) Then Break;
    Prog(I, Total, 'Mercurial : modification ' + IStr(I) + '/' + IStr(Total));
    If Not RlText(HgCl^, I, T) Then
    Begin
      Ok := False;
      Break;
    End;
    HgParseCs(T, C);
    { manifeste : differences avec le precedent (ordre des revisions) }
    Mn.N := 0;
    If Not OidIsZero(C.Mf) Then
    Begin
      Mr := RlFind(HgMf^, C.Mf, I);
      If (Mr < 0) Or Not RlText(HgMf^, Mr, Mn) Then
      Begin
        If HgErr = '' Then HgErr := 'manifeste absent pour la modification ' + IStr(I);
        Ok := False;
        Break;
      End;
    End;
    Po := 0; Pn := 0;
    HasO := MfNext(Mo, Po, No, Ho, Fo);
    HasN := MfNext(Mn, Pn, Nn, Hn, Fn);
    While (HasO Or HasN) And Ok Do
    Begin
      If HasO And (Not HasN Or (No < Nn)) Then
      Begin
        Dummy := SnapDelTree(Snap, No);
        HasO := MfNext(Mo, Po, No, Ho, Fo);
      End
      Else If HasN And (Not HasO Or (Nn < No)) Then
      Begin
        If HgFileBlob(Nn, Hn, Fn, Bl) Then SnapSet(Snap, Nn, HgMode(Fn), Bl) Else Ok := False;
        HasN := MfNext(Mn, Pn, Nn, Hn, Fn);
      End
      Else
      Begin
        If Not OidEq(Ho, Hn) Or (Fo <> Fn) Then
          If HgFileBlob(Nn, Hn, Fn, Bl) Then SnapSet(Snap, Nn, HgMode(Fn), Bl) Else Ok := False;
        HasO := MfNext(Mo, Po, No, Ho, Fo);
        HasN := MfNext(Mn, Pn, Nn, Hn, Fn);
      End;
    End;
    If Not Ok Then Break;
    Mo.N := 0;
    BufMem(Mo, Mn.P, Mn.N);
    If Not SnapTree(Snap, Root) Then
    Begin
      HgErr := PendErr;
      Ok := False;
      Break;
    End;
    { commit }
    Ci.Tree := Root;
    Ci.NPar := 0;
    If (HgCl^.P1^[I] >= 0) And (HgCl^.P1^[I] < I) Then
    Begin
      Ci.Par[Ci.NPar] := Gc^[HgCl^.P1^[I]];
      Inc(Ci.NPar);
    End;
    If (HgCl^.P2^[I] >= 0) And (HgCl^.P2^[I] < I) Then
    Begin
      Ci.Par[Ci.NPar] := Gc^[HgCl^.P2^[I]];
      Inc(Ci.NPar);
    End;
    K := Pos('<', C.User);
    If (K > 0) And (Pos('>', C.User) > K) Then
    Begin
      Nm := Trim(Copy(C.User, 1, K - 1));
      Ml := Copy(C.User, K + 1, Pos('>', C.User) - K - 1);
    End
    Else
    Begin
      Nm := Trim(C.User); Ml := '';
    End;
    AuthResolve(Nm, Ml, 'inconnu', Nm, Ml);
    Ci.AName := Nm; Ci.AMail := Ml; Ci.CName := Nm; Ci.CMail := Ml;
    Ci.ATime := C.Time; Ci.CTime := C.Time;
    Ci.ATz := -(C.Tz Div 60); Ci.CTz := Ci.ATz;
    MsgSet(Ms, @T.P^[C.MsgO], C.MsgL);
    If Ms.N <= 1 Then
    Begin
      Ms.N := 0;
      BufStr(Ms, '(sans message)'#10);
    End;
    If C.Branch <> 'default' Then BufStr(Ms, #10'Branche Mercurial : ' + C.Branch + #10);
    If OptProv Then BufStr(Ms, CpToU8(#10'Migr'#130' de Mercurial : ') + IStr(I) + ':' + OidHex(HgCl^.Node^[I]) + #10);
    If Not CommitWrite(Ci, Ms, H) Then
    Begin
      HgErr := PendErr;
      Ok := False;
      Break;
    End;
    Gc^[I] := H;
    Done := I + 1;
    Inc(StatRevs);
    { branche : la derniere modification de chaque branche }
    If C.Branch = 'default' Then Br := OptMainBr Else Br := RefSafe(C.Branch);
    RefsAdd(ImpRefs^, 'refs/heads/' + Br, H);
  End;
  If Ok Then
  Begin
    Total := Done;
    { etiquettes : .hgtags du dernier manifeste }
    If OptTags And SnapGet(Snap, '.hgtags', K, Bl) And ObjRead(Bl, J, Tg) Then
    Begin
      Px := 0;
      While BufLine(Tg, Px, S) Do
      Begin
        S := Trim(S);
        If (Length(S) < 42) Or Not OidParse(Copy(S, 1, 40), Hm) Then Continue;
        Nm := Trim(Copy(S, 42, 200));
        J := RlFind(HgCl^, Hm, -1);
        If (J >= 0) And (J < Total) Then RefsAdd(ImpRefs^, 'refs/tags/' + RefSafe(Nm), Gc^[J])
        Else If OidIsZero(Hm) Then
        Begin
          { etiquette retiree }
          K := RefsFind(ImpRefs^, 'refs/tags/' + RefSafe(Nm));
          If K >= 0 Then
          Begin
            ImpRefs^.Name[K] := ImpRefs^.Name[ImpRefs^.N - 1];
            ImpRefs^.Oid[K] := ImpRefs^.Oid[ImpRefs^.N - 1];
            Dec(ImpRefs^.N);
          End;
        End;
      End;
    End;
    { signets : branches de git }
    Tg.N := 0;
    If FileLoad(DirOf(Path) + '\.hg\bookmarks', Tg, 1048576) Then
    Begin
      Px := 0;
      While BufLine(Tg, Px, S) Do
        If (Length(S) > 41) And OidParse(Copy(S, 1, 40), Hm) Then
        Begin
          J := RlFind(HgCl^, Hm, -1);
          If (J >= 0) And (J < Total) Then RefsAdd(ImpRefs^, 'refs/heads/' + RefSafe(Trim(Copy(S, 42, 200))), Gc^[J]);
        End;
    End;
    ImpHead := OptMainBr;
  End
  Else LogMsg('Erreur Mercurial : ' + HgErr);
  FreeMem(Gc, (HgCl^.N + 1) * 20);
  BufFree(T); BufFree(Mn); BufFree(Mo); BufFree(Ms); BufFree(Tg);
  SetFree(HgBlob); ListFree(HgBlobL);
  SnapFree(Snap); DirCacheClear;
  HgCloseAll;
  HgImport := Ok And Not MigStop;
End;

{ ==================================================================== }
{ CVS (depot local, fichiers RCS ,v) : tronc de chaque fichier (texte   }
{ complet de la tete, differences inverses vers les revisions plus      }
{ anciennes), regroupement en modifications (meme auteur, meme message, }
{ moins de 5 minutes d'ecart), etiquettes du tronc                      }
{ ==================================================================== }

Type
  TCvsEv = Record
    Time : LongInt;
    F : LongInt;                       { fichier }
    Au : String[40];
    LogO, LogL : LongInt;              { message dans CvLog }
    Blob : TOid;
    Dead : Boolean;
    Rev : String[23];
    Cid : String[24];                  { commitid (CVS 1.12) }
    Cs : LongInt;                      { modification }
  End;
  TCvsEvs = Array[0..$3FFFF] Of TCvsEv;
  PCvsEvs = ^TCvsEvs;
  TPStrs = Array[0..$3FFFFF] Of PStr;
  PPStrs = ^TPStrs;

Var
  CvErr : String;
  CvEv : PCvsEvs;
  CvEvN, CvEvCap : LongInt;
  CvLog : TBuf;                        { messages }
  CvFile : PPStrs;                     { chemins (dans le module) }
  CvFileN, CvFileCap : LongInt;
  CvTagB : TBuf;                       { etiquettes : nom \0 fichier(4) rev \0 }
  { analyse d'un fichier ,v }
  Rx : TBuf;                           { contenu du fichier }
  RxP : LongInt;
  RxPool : TBuf;                       { chaines @...@ sans @@ }
  TkS : String;                        { mot lu }
  TkO, TkL : LongInt;                  { chaine lue (dans RxPool) }

{ jetons : 0 fin, 1 mot, 2 chaine, 3 ';', 4 ':' }
Function CvTok : LongInt;
Var C, St : LongInt;
Begin
  While (RxP < Rx.N) And (Rx.P^[RxP] In [9, 10, 12, 13, 32]) Do Inc(RxP);
  If RxP >= Rx.N Then
  Begin
    CvTok := 0;
    Exit;
  End;
  C := Rx.P^[RxP];
  If C = Ord(';') Then
  Begin
    Inc(RxP);
    CvTok := 3;
    Exit;
  End;
  If C = Ord(':') Then
  Begin
    Inc(RxP);
    CvTok := 4;
    Exit;
  End;
  If C = Ord('@') Then
  Begin
    Inc(RxP);
    TkO := RxPool.N;
    Repeat
      St := RxP;
      While (RxP < Rx.N) And (Rx.P^[RxP] <> Ord('@')) Do Inc(RxP);
      BufMem(RxPool, @Rx.P^[St], RxP - St);
      If RxP >= Rx.N Then Break;
      If (RxP + 1 < Rx.N) And (Rx.P^[RxP + 1] = Ord('@')) Then
      Begin
        BufByte(RxPool, Ord('@'));
        RxP := RxP + 2;
      End
      Else
      Begin
        Inc(RxP);
        Break;
      End;
    Until False;
    TkL := RxPool.N - TkO;
    CvTok := 2;
    Exit;
  End;
  St := RxP;
  While (RxP < Rx.N) And Not (Rx.P^[RxP] In [9, 10, 12, 13, 32, Ord(';'), Ord(':'), Ord('@')]) Do Inc(RxP);
  TkS := BufStrAt(Rx, St, MinI(RxP - St, 255));
  CvTok := 1;
End;

Function CvPeekWord : String;
Var Sv, T : LongInt; S : String;
Begin
  Sv := RxP; S := TkS;
  T := CvTok;
  If T = 1 Then CvPeekWord := TkS Else CvPeekWord := '';
  RxP := Sv; TkS := S;
End;

Function IsRevNum(Const S : String) : Boolean;
Var K : LongInt;
Begin
  IsRevNum := False;
  If (S = '') Or Not (S[1] In ['0'..'9']) Then Exit;
  For K := 1 To Length(S) Do If Not (S[K] In ['0'..'9', '.']) Then Exit;
  IsRevNum := True;
End;

Function DotCount(Const S : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Length(S) Do If S[K] = '.' Then Inc(N);
  DotCount := N;
End;

{ 2024.01.05.10.00.00 ou 99.01.05.10.00.00 -> temps Unix }
Function CvDate(S : String) : LongInt;
Var V : Array[0..5] Of LongInt; K : LongInt;
Begin
  For K := 0 To 5 Do V[K] := SVal(CutField(S, '.'), 0);
  If V[0] < 100 Then V[0] := V[0] + 1900;
  CvDate := UnixTime(V[0], V[1], V[2], V[3], V[4], V[5]);
End;

Procedure CvAddEv(Var E : TCvsEv);
Var Q : PCvsEvs; C : LongInt;
Begin
  If CvEvN >= CvEvCap Then
  Begin
    C := CvEvCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q, C * SizeOf(TCvsEv));
    If CvEvN > 0 Then Move(CvEv^[0], Q^[0], CvEvN * SizeOf(TCvsEv));
    If CvEvCap > 0 Then FreeMem(CvEv, CvEvCap * SizeOf(TCvsEv));
    CvEv := Q; CvEvCap := C;
  End;
  CvEv^[CvEvN] := E;
  Inc(CvEvN);
End;

Function CvAddFile(Const P : String) : LongInt;
Var Q : PPStrs; C : LongInt;
Begin
  If CvFileN >= CvFileCap Then
  Begin
    C := CvFileCap * 2;
    If C < 256 Then C := 256;
    GetMem(Q, C * 4);
    If CvFileN > 0 Then Move(CvFile^[0], Q^[0], CvFileN * 4);
    If CvFileCap > 0 Then FreeMem(CvFile, CvFileCap * 4);
    CvFile := Q; CvFileCap := C;
  End;
  CvFile^[CvFileN] := NewPStr(P);
  CvAddFile := CvFileN;
  Inc(CvFileN);
End;

{ --- lignes (position, longueur dans RxPool) --- }
Type
  TLines = Record
    O, L : PLongs;
    N, Cap : LongInt;
  End;

Procedure LnInit(Var A : TLines);
Begin
  A.O := Nil; A.L := Nil; A.N := 0; A.Cap := 0;
End;

Procedure LnFree(Var A : TLines);
Begin
  If A.Cap > 0 Then
  Begin
    FreeMem(A.O, A.Cap * 4); FreeMem(A.L, A.Cap * 4);
  End;
  LnInit(A);
End;

Procedure LnAdd(Var A : TLines; O, L : LongInt);
Var Q1, Q2 : PLongs; C : LongInt;
Begin
  If A.N >= A.Cap Then
  Begin
    C := A.Cap * 2;
    If C < 256 Then C := 256;
    GetMem(Q1, C * 4); GetMem(Q2, C * 4);
    If A.N > 0 Then
    Begin
      Move(A.O^[0], Q1^[0], A.N * 4); Move(A.L^[0], Q2^[0], A.N * 4);
    End;
    If A.Cap > 0 Then
    Begin
      FreeMem(A.O, A.Cap * 4); FreeMem(A.L, A.Cap * 4);
    End;
    A.O := Q1; A.L := Q2; A.Cap := C;
  End;
  A.O^[A.N] := O; A.L^[A.N] := L;
  Inc(A.N);
End;

{ texte (O, L dans RxPool) -> lignes (avec leur saut de ligne) }
Procedure LnSplit(Var A : TLines; O, L : LongInt);
Var E, S : LongInt;
Begin
  A.N := 0;
  S := O; E := O + L;
  While S < E Do
  Begin
    O := S;
    While (O < E) And (RxPool.P^[O] <> 10) Do Inc(O);
    If O < E Then Inc(O);
    LnAdd(A, S, O - S);
    S := O;
  End;
End;

{ differences de RCS (dL N, aL N) appliquees a A -> B ; faux si invalide }
Function LnApply(Var A, B : TLines; O, L : LongInt) : Boolean;
Var D : TLines; I, Cur, Ln, Cnt, K : LongInt; S : String; Cmd : Char;
Begin
  LnApply := False;
  LnInit(D);
  LnSplit(D, O, L);
  B.N := 0;
  Cur := 0;                            { lignes de A deja recopiees }
  I := 0;
  While I < D.N Do
  Begin
    S := BufStrAt(RxPool, D.O^[I], MinI(D.L^[I], 60));
    Inc(I);
    While (S <> '') And (S[Length(S)] In [#10, #13]) Do Delete(S, Length(S), 1);
    If S = '' Then Continue;
    Cmd := S[1];
    K := Pos(' ', S);
    If (K = 0) Or Not (Cmd In ['a', 'd']) Then
    Begin
      LnFree(D);
      Exit;
    End;
    Ln := SVal(Copy(S, 2, K - 2), -1);
    Cnt := SVal(Copy(S, K + 1, 20), -1);
    If (Ln < 0) Or (Cnt < 0) Then
    Begin
      LnFree(D);
      Exit;
    End;
    If Cmd = 'd' Then
    Begin
      { lignes Ln .. Ln+Cnt-1 (a partir de 1) supprimees }
      If Ln - 1 < Cur Then
      Begin
        LnFree(D);
        Exit;
      End;
      While (Cur < Ln - 1) And (Cur < A.N) Do
      Begin
        LnAdd(B, A.O^[Cur], A.L^[Cur]);
        Inc(Cur);
      End;
      Cur := Cur + Cnt;
    End
    Else
    Begin
      { Cnt lignes ajoutees apres la ligne Ln }
      While (Cur < Ln) And (Cur < A.N) Do
      Begin
        LnAdd(B, A.O^[Cur], A.L^[Cur]);
        Inc(Cur);
      End;
      While (Cnt > 0) And (I < D.N) Do
      Begin
        LnAdd(B, D.O^[I], D.L^[I]);
        Inc(I);
        Dec(Cnt);
      End;
    End;
  End;
  While Cur < A.N Do
  Begin
    LnAdd(B, A.O^[Cur], A.L^[Cur]);
    Inc(Cur);
  End;
  LnFree(D);
  LnApply := True;
End;

Function LnBlob(Var A : TLines; Var H : TOid) : Boolean;
Var B : TBuf; I : LongInt;
Begin
  BufInit(B);
  For I := 0 To A.N - 1 Do BufMem(B, @RxPool.P^[A.O^[I]], A.L^[I]);
  LnBlob := ObjPutBuf(OtBlob, B, H);
  BufFree(B);
End;

{ --- un fichier ,v --- }
Type
  TRcsD = Record
    Rev, Next : String[23];
    Cid : String[24];
    Date : LongInt;
    Au : String[40];
    Dead : Boolean;
    LogO, LogL, TxO, TxL : LongInt;
  End;
  TRcsDs = Array[0..$FFFF] Of TRcsD;
  PRcsDs = ^TRcsDs;

{ evenement d'une revision (texte A) }
Function CvEmit(Var D : TRcsD; F : LongInt; Var A : TLines) : Boolean;
Var E : TCvsEv;
Begin
  CvEmit := False;
  E.Time := D.Date; E.F := F; E.Au := D.Au; E.Dead := D.Dead; E.Rev := D.Rev; E.Cs := -1; E.Cid := D.Cid;
  E.LogO := CvLog.N; E.LogL := D.LogL;
  BufMem(CvLog, @RxPool.P^[D.LogO], D.LogL);
  E.Blob := OidZero;
  If Not E.Dead Then
    If Not LnBlob(A, E.Blob) Then
    Begin
      CvErr := PendErr;
      Exit;
    End;
  CvAddEv(E);
  Inc(StatFiles);
  CvEmit := True;
End;

{ le texte A a-t-il l'empreinte H ? }
Function LnSame(Var A : TLines; Const H : TOid) : Boolean;
Var B : TBuf; I : LongInt; X : TOid;
Begin
  BufInit(B);
  For I := 0 To A.N - 1 Do BufMem(B, @RxPool.P^[A.O^[I]], A.L^[I]);
  ObjHash(OtBlob, B.P, B.N, X);
  LnSame := OidEq(X, H);
  BufFree(B);
End;

Function CvParse(Const Fn : String; F : LongInt) : Boolean;
Var T, I, J, N, Cap : LongInt; Head, W, Sym, Rv : String; Ds, Q : PRcsDs; A, B, X : TLines; E : TCvsEv;
    Found : Boolean; DefBr, LastRv, S0 : String; LastEv, D12 : LongInt;
Begin
  CvParse := False;
  Rx.N := 0; RxPool.N := 0; RxP := 0;
  If Not FileLoad(Fn, Rx, 268435456) Then
  Begin
    CvErr := 'fichier illisible : ' + Fn;
    Exit;
  End;
  Head := ''; DefBr := '';
  Cap := 64; N := 0;
  GetMem(Ds, Cap * SizeOf(TRcsD));
  { administration }
  Repeat
    T := CvTok;
    If T = 0 Then Break;
    If T <> 1 Then Continue;
    W := TkS;
    If IsRevNum(W) And (CvPeekWord = 'date') Then
    Begin
      RxP := RxP - Length(W);
      Break;
    End;
    If W = 'head' Then
    Begin
      If CvTok = 1 Then Head := TkS;
    End
    Else If W = 'branch' Then
    Begin
      T := CvTok;
      If T = 1 Then DefBr := TkS;
    End
    Else If W = 'symbols' Then
    Begin
      Repeat
        T := CvTok;
        If T <> 1 Then Break;
        Sym := TkS;
        If CvTok <> 4 Then Break;
        If CvTok <> 1 Then Break;
        Rv := TkS;
        If (DotCount(Rv) = 1) Or (StartsWith(Rv, '1.1.1.') And (DotCount(Rv) = 3)) Then
        Begin
          BufStr(CvTagB, Sym);
          BufByte(CvTagB, 0);
          PutBE32(CvTagB, F);
          BufStr(CvTagB, Rv);
          BufByte(CvTagB, 0);
        End;
      Until False;
    End;
    While (T <> 3) And (T <> 0) Do T := CvTok;
  Until False;
  { revisions }
  Repeat
    T := CvTok;
    If (T <> 1) Or (TkS = 'desc') Then Break;
    If Not IsRevNum(TkS) Then
    Begin
      While (T <> 3) And (T <> 0) Do T := CvTok;
      Continue;
    End;
    If N >= Cap Then
    Begin
      GetMem(Q, Cap * 2 * SizeOf(TRcsD));
      Move(Ds^[0], Q^[0], N * SizeOf(TRcsD));
      FreeMem(Ds, Cap * SizeOf(TRcsD));
      Ds := Q; Cap := Cap * 2;
    End;
    Ds^[N].Rev := TkS; Ds^[N].Next := ''; Ds^[N].Cid := ''; Ds^[N].Date := 0; Ds^[N].Au := ''; Ds^[N].Dead := False;
    Ds^[N].LogO := 0; Ds^[N].LogL := 0; Ds^[N].TxO := -1; Ds^[N].TxL := 0;
    Repeat
      W := CvPeekWord;
      If (W = '') Or IsRevNum(W) Or (W = 'desc') Then Break;
      T := CvTok;
      Rv := '';
      Repeat
        T := CvTok;
        If (T = 1) And (Rv = '') Then Rv := TkS;
      Until (T = 3) Or (T = 0);
      If W = 'date' Then Ds^[N].Date := CvDate(Rv)
      Else If W = 'author' Then Ds^[N].Au := Copy(Rv, 1, 40)
      Else If W = 'state' Then Ds^[N].Dead := Rv = 'dead'
      Else If W = 'next' Then Ds^[N].Next := Copy(Rv, 1, 23)
      Else If W = 'commitid' Then Ds^[N].Cid := Copy(Rv, 1, 24);
      If T = 0 Then Break;
    Until False;
    Inc(N);
  Until False;
  { desc }
  If TkS = 'desc' Then T := CvTok;
  { textes }
  Repeat
    T := CvTok;
    If T <> 1 Then Break;
    Rv := TkS;
    J := -1;
    For I := 0 To N - 1 Do If Ds^[I].Rev = Rv Then J := I;
    Repeat
      T := CvTok;
      If T <> 1 Then Break;
      W := TkS;
      If (W = 'log') Or (W = 'text') Then
      Begin
        T := CvTok;
        If (T = 2) And (J >= 0) Then
          If W = 'log' Then
          Begin
            Ds^[J].LogO := TkO; Ds^[J].LogL := TkL;
          End
          Else
          Begin
            Ds^[J].TxO := TkO; Ds^[J].TxL := TkL;
          End;
        If W = 'text' Then Break;
      End
      Else
        Repeat
          T := CvTok;
        Until (T = 3) Or (T = 0);
    Until T = 0;
  Until T = 0;
  { tronc : tete (texte complet), puis differences inverses }
  LnInit(A); LnInit(B);
  LastRv := ''; LastEv := -1;
  Rv := Head;
  Found := True;
  While (Rv <> '') And (DotCount(Rv) = 1) And Found Do
  Begin
    J := -1;
    For I := 0 To N - 1 Do If Ds^[I].Rev = Rv Then J := I;
    If (J < 0) Or (Ds^[J].TxO < 0) Then
    Begin
      CvErr := 'r'#130'vision ' + Rv + ' absente de ' + Fn;
      Found := False;
      Break;
    End;
    If Rv = Head Then LnSplit(A, Ds^[J].TxO, Ds^[J].TxL)
    Else
    Begin
      If Not LnApply(A, B, Ds^[J].TxO, Ds^[J].TxL) Then
      Begin
        CvErr := 'diff'#130'rences invalides (' + Rv + ') dans ' + Fn;
        Found := False;
        Break;
      End;
      X := A; A := B; B := X;
    End;
    If Not CvEmit(Ds^[J], F, A) Then
    Begin
      Found := False;
      Break;
    End;
    LastRv := Rv; LastEv := CvEvN - 1;
    Rv := Ds^[J].Next;
  End;
  { branche du fournisseur (cvs import) : 1.1.1.x, differences vers
    l'avant depuis 1.1 ; fait partie du tronc avant 1.2 (ou tant que la
    branche par defaut est 1.1.1) }
  If Found And (LastRv = '1.1') Then
  Begin
    D12 := $7FFFFFFF;
    For I := 0 To N - 1 Do If Ds^[I].Rev = '1.2' Then D12 := Ds^[I].Date;
    Rv := '1.1.1.1';
    While (Rv <> '') And Found Do
    Begin
      J := -1;
      For I := 0 To N - 1 Do If Ds^[I].Rev = Rv Then J := I;
      If (J < 0) Or (Ds^[J].TxO < 0) Then Break;
      If Not LnApply(A, B, Ds^[J].TxO, Ds^[J].TxL) Then
      Begin
        CvErr := 'diff'#130'rences invalides (' + Rv + ') dans ' + Fn;
        Found := False;
        Break;
      End;
      X := A; A := B; B := X;
      If (Ds^[J].Date < D12) Or (DefBr = '1.1.1') Then
      Begin
        If (Rv = '1.1.1.1') And (LastEv >= 0) And Not CvEv^[LastEv].Dead And LnSame(A, CvEv^[LastEv].Blob) Then
        Begin
          { meme contenu que 1.1 : le message de l'import remplace
            "Initial revision" }
          S0 := BufStrAt(CvLog, CvEv^[LastEv].LogO, MinI(CvEv^[LastEv].LogL, 40));
          If StartsWith(S0, 'Initial revision') Then
          Begin
            CvEv^[LastEv].LogO := CvLog.N; CvEv^[LastEv].LogL := Ds^[J].LogL;
            BufMem(CvLog, @RxPool.P^[Ds^[J].LogO], Ds^[J].LogL);
          End;
        End
        Else If Not CvEmit(Ds^[J], F, A) Then Found := False;
      End;
      Rv := Ds^[J].Next;
    End;
  End;
  LnFree(A); LnFree(B);
  FreeMem(Ds, Cap * SizeOf(TRcsD));
  CvParse := Found;
End;

{ parcourt le module : fichiers ,v (Attic : fichiers supprimes) }
Function CvScan(Dir, Rel : String; Depth : LongInt) : Boolean;
Var Ok : Boolean; D : TDirScan; More : Boolean; Nm : String; Names : TBuf; P : LongInt; S, R : String; IsD : Boolean;
Begin
  Ok := True;
  CvScan := True;
  If Depth > 30 Then Exit;
  BufInit(Names);
  More := PDirFirst(Dir, D);
  While More Do
  Begin
    If (D.Nm <> '.') And (D.Nm <> '..') Then
    Begin
      If D.IsDir Then BufStr(Names, 'd') Else BufStr(Names, 'f');
      BufStr(Names, D.Nm + #10);
    End;
    More := PDirNext(D);
  End;
  PDirClose(D);
  P := 0;
  While BufLine(Names, P, S) And Ok Do
  Begin
    If MigStop Then
    Begin
      Ok := False;
      Break;
    End;
    IsD := S[1] = 'd';
    Nm := Copy(S, 2, 255);
    If IsD Then
    Begin
      If (Depth = 0) And (UpStr(Nm) = 'CVSROOT') Then Continue;
      If UpStr(Nm) = 'ATTIC' Then Ok := CvScan(Dir + '\' + Nm, Rel, Depth + 1)
      Else If Rel = '' Then Ok := CvScan(Dir + '\' + Nm, FromDisk(Nm), Depth + 1)
      Else Ok := CvScan(Dir + '\' + Nm, Rel + '/' + FromDisk(Nm), Depth + 1);
    End
    Else If EndsWith(Nm, ',v') Then
    Begin
      R := FromDisk(Copy(Nm, 1, Length(Nm) - 2));
      If Rel <> '' Then R := Rel + '/' + R;
      Prog(CvFileN, 0, 'CVS : ' + Copy(R, 1, 80));
      If Not CvParse(Dir + '\' + Nm, CvAddFile(R)) Then
      Begin
        LogMsg('Erreur CVS : ' + CvErr);
        Ok := False;
      End;
      Breathe(65536);
    End;
  End;
  BufFree(Names);
  CvScan := Ok;
End;

{ tri des evenements (indices) par temps, puis fichier }
Function CvLess(A, B : LongInt) : Boolean;
Begin
  If CvEv^[A].Time <> CvEv^[B].Time Then CvLess := CvEv^[A].Time < CvEv^[B].Time
  Else CvLess := A < B;
End;

Procedure CvSort(Ix : PLongs; N : LongInt);
Var Gap, I, J, T : LongInt;
Begin
  Gap := 1;
  While Gap < N Div 3 Do Gap := Gap * 3 + 1;
  While Gap > 0 Do
  Begin
    For I := Gap To N - 1 Do
    Begin
      T := Ix^[I];
      J := I;
      While (J >= Gap) And CvLess(T, Ix^[J - Gap]) Do
      Begin
        Ix^[J] := Ix^[J - Gap];
        J := J - Gap;
      End;
      Ix^[J] := T;
    End;
    Gap := Gap Div 3;
  End;
End;

Function CvSameLog(A, B : LongInt) : Boolean;
Begin
  If (CvEv^[A].Cid <> '') Or (CvEv^[B].Cid <> '') Then
  Begin
    CvSameLog := CvEv^[A].Cid = CvEv^[B].Cid;
    Exit;
  End;
  CvSameLog := (CvEv^[A].Au = CvEv^[B].Au) And (CvEv^[A].LogL = CvEv^[B].LogL) And
    ((CvEv^[A].LogL = 0) Or SameBytes(@CvLog.P^[CvEv^[A].LogO], @CvLog.P^[CvEv^[B].LogO], CvEv^[A].LogL));
End;

Procedure CvFreeAll;
Var I : LongInt;
Begin
  For I := 0 To CvFileN - 1 Do FreePStr(CvFile^[I]);
  If CvFileCap > 0 Then FreeMem(CvFile, CvFileCap * 4);
  CvFileN := 0; CvFileCap := 0;
  If CvEvCap > 0 Then FreeMem(CvEv, CvEvCap * SizeOf(TCvsEv));
  CvEvN := 0; CvEvCap := 0;
  BufFree(CvLog); BufFree(CvTagB); BufFree(Rx); BufFree(RxPool);
End;

{ dossier du module ; P : panneau (releve) ou Nil (import) }
Function CvsImport(Root, Module : String; P : PSide) : Boolean;
Const Win = 300;
Var Dir, S, Nm, Ml, Tn, Rv : String; Ix, CsLast, CsFirst, CsPos : PLongs; I, J, K, NCs, Cnt, Q, F, Best : LongInt;
    Open : Array[0..63] Of LongInt; NOpen : LongInt; Ci : TCInfo; Ms : TBuf; Root2, H, Prev : TOid; HasPrev, Ok : Boolean;
    CsC : POids; Ord_ : PLongs; Pq : LongInt; Tt : TOid; FLast : PLongs; Found : Boolean;
Begin
  CvsImport := False;
  Root := DirOf(Root);
  If Module <> '' Then Dir := Root + '\' + Module Else Dir := Root;
  If Not PIsDir(Dir) Then
  Begin
    LogMsg('Erreur CVS : module introuvable : ' + Dir);
    Exit;
  End;
  CvEvN := 0; CvEvCap := 0; CvFileN := 0; CvFileCap := 0;
  BufInit(CvLog); BufInit(CvTagB); BufInit(Rx); BufInit(RxPool);
  StatFiles := 0; StatRevs := 0;
  LogMsg('CVS : lecture des fichiers ,v de ' + Dir);
  If Not CvScan(Dir, '', 0) Then
  Begin
    CvFreeAll;
    Exit;
  End;
  LogMsg('CVS : ' + IStr(CvFileN) + ' fichier(s), ' + IStr(CvEvN) + ' r'#130'vision(s) du tronc.');
  { tri et regroupement }
  GetMem(Ix, (CvEvN + 1) * 4);
  For I := 0 To CvEvN - 1 Do Ix^[I] := I;
  CvSort(Ix, CvEvN);
  GetMem(CsLast, (CvEvN + 1) * 4); GetMem(CsFirst, (CvEvN + 1) * 4);
  GetMem(FLast, (CvFileN + 1) * 4);
  For I := 0 To CvFileN Do FLast^[I] := -1;
  NCs := 0; NOpen := 0;
  For I := 0 To CvEvN - 1 Do
  Begin
    J := Ix^[I];
    K := -1;
    For Q := NOpen - 1 DownTo 0 Do
      If (K < 0) And (CvEv^[J].Time - CvEv^[CsLast^[Open[Q]]].Time <= Win) And CvSameLog(J, CsFirst^[Open[Q]]) Then
        K := Open[Q];
    { un fichier une seule fois par modification }
    If (K >= 0) And (FLast^[CvEv^[J].F] = K) Then K := -1;
    If K < 0 Then
    Begin
      K := NCs;
      CsFirst^[K] := J;
      Inc(NCs);
      If NOpen = 64 Then
      Begin
        Move(Open[1], Open[0], 63 * 4);
        Dec(NOpen);
      End;
      Open[NOpen] := K;
      Inc(NOpen);
    End;
    CvEv^[J].Cs := K;
    CsLast^[K] := J;
    FLast^[CvEv^[J].F] := K;
    { modifications fermees (trop anciennes) }
    Q := 0;
    While Q < NOpen Do
      If CvEv^[J].Time - CvEv^[CsLast^[Open[Q]]].Time > Win Then
      Begin
        Move(Open[Q + 1], Open[Q], (NOpen - Q - 1) * 4);
        Dec(NOpen);
      End
      Else Inc(Q);
  End;
  If P <> Nil Then
  Begin
    { releve : modifications, les plus recentes d'abord }
    For K := NCs - 1 DownTo 0 Do
    Begin
      J := CsFirst^[K];
      S := BufStrAt(CvLog, CvEv^[J].LogO, MinI(CvEv^[J].LogL, 120));
      If Pos(#10, S) > 0 Then S := Copy(S, 1, Pos(#10, S) - 1);
      SideRev(P, 'cs' + IStr(K + 1), CvEv^[J].Au, CvEv^[CsLast^[K]].Time, U8ToCp(S));
      AuthResolve(CvEv^[J].Au, '', 'inconnu', Nm, Ml);
    End;
    SideBr(P, 'MAIN (tronc)', 'B');
    Q := 0;
    While Q < CvTagB.N Do
    Begin
      Tn := GetZStr(@CvTagB.P^[Q]);
      Q := Q + Length(Tn) + 1 + 4;
      Rv := GetZStr(@CvTagB.P^[Q]);
      Q := Q + Length(Rv) + 1;
      J := 0;
      While (J < P^.BrN) And (P^.BrName[J] <> Tn) Do Inc(J);
      If J = P^.BrN Then SideBr(P, Tn, 'T');
    End;
    FreeMem(Ix, (CvEvN + 1) * 4); FreeMem(CsLast, (CvEvN + 1) * 4); FreeMem(CsFirst, (CvEvN + 1) * 4);
    FreeMem(FLast, (CvFileN + 1) * 4);
    CvFreeAll;
    CvsImport := True;
    Exit;
  End;
  { evenements par modification (tri par denombrement, ordre des temps garde) }
  GetMem(CsPos, (NCs + 2) * 4); GetMem(Ord_, (CvEvN + 1) * 4);
  For K := 0 To NCs Do CsPos^[K] := 0;
  For I := 0 To CvEvN - 1 Do Inc(CsPos^[CvEv^[I].Cs + 1]);
  For K := 1 To NCs Do CsPos^[K] := CsPos^[K] + CsPos^[K - 1];
  For I := 0 To CvEvN - 1 Do
  Begin
    J := Ix^[I];
    K := CvEv^[J].Cs;
    Ord_^[CsPos^[K]] := J;
    Inc(CsPos^[K]);
  End;
  { CsPos^[K] : fin de K ; debut = fin de K-1 }
  GetMem(CsC, (NCs + 1) * 20);
  SnapInit(Snap); DirCacheClear;
  BufInit(Ms);
  ImpRefs^.N := 0;
  HasPrev := False; Ok := True;
  Pq := 0; Cnt := 0;
  For K := 0 To NCs - 1 Do
  Begin
    If MigStop Then
    Begin
      Ok := False;
      Break;
    End;
    If (OptMaxRev > 0) And (K >= OptMaxRev) Then Break;
    Prog(K, NCs, 'CVS : modification ' + IStr(K + 1) + '/' + IStr(NCs));
    While Pq < CsPos^[K] Do
    Begin
      J := Ord_^[Pq];
      If CvEv^[J].Dead Then Dummy := SnapDelTree(Snap, CvFile^[CvEv^[J].F]^)
      Else SnapSet(Snap, CvFile^[CvEv^[J].F]^, $81A4, CvEv^[J].Blob);
      Inc(Pq);
    End;
    If Not SnapTree(Snap, Root2) Then
    Begin
      LogMsg('Erreur : ' + PendErr);
      Ok := False;
      Break;
    End;
    J := CsFirst^[K];
    Ci.Tree := Root2; Ci.NPar := 0;
    If HasPrev Then
    Begin
      Ci.Par[0] := Prev;
      Ci.NPar := 1;
    End;
    AuthResolve(CvEv^[J].Au, '', 'inconnu', Nm, Ml);
    Ci.AName := Nm; Ci.AMail := Ml; Ci.CName := Nm; Ci.CMail := Ml;
    Ci.ATime := CvEv^[CsLast^[K]].Time; Ci.CTime := Ci.ATime; Ci.ATz := 0; Ci.CTz := 0;
    MsgSet(Ms, @CvLog.P^[CvEv^[J].LogO], CvEv^[J].LogL);
    If Ms.N <= 1 Then
    Begin
      Ms.N := 0;
      BufStr(Ms, '(sans message)'#10);
    End;
    If OptProv Then BufStr(Ms, CpToU8(#10'Migr'#130' de CVS : ' + Dir + #10));
    If Not CommitWrite(Ci, Ms, H) Then
    Begin
      LogMsg('Erreur : ' + PendErr);
      Ok := False;
      Break;
    End;
    CsC^[K] := H;
    Cnt := K + 1;
    Prev := H; HasPrev := True;
    Inc(StatRevs);
  End;
  If Ok And HasPrev Then
  Begin
    RefsAdd(ImpRefs^, 'refs/heads/' + OptMainBr, Prev);
    ImpHead := OptMainBr;
    { etiquettes du tronc : arbre exact des revisions etiquetees }
    If OptTags Then
    Begin
      Q := 0;
      While (Q < CvTagB.N) And Ok Do
      Begin
        Tn := GetZStr(@CvTagB.P^[Q]);
        If RefsFind(ImpRefs^, 'refs/tags/' + RefSafe(Tn)) >= 0 Then
        Begin
          { deja faite : sauter ses entrees }
          Q := Q + Length(Tn) + 1 + 4;
          Q := Q + Length(GetZStr(@CvTagB.P^[Q])) + 1;
          Continue;
        End;
        SnapFree(Snap); SnapInit(Snap); DirCacheClear;
        Best := -1;
        I := 0;
        While I < CvTagB.N Do
        Begin
          S := GetZStr(@CvTagB.P^[I]);
          I := I + Length(S) + 1;
          F := BE32(CvTagB.P, I);
          I := I + 4;
          Rv := GetZStr(@CvTagB.P^[I]);
          I := I + Length(Rv) + 1;
          If S <> Tn Then Continue;
          Found := False;
          For J := 0 To CvEvN - 1 Do
            If (CvEv^[J].F = F) And (CvEv^[J].Rev = Rv) Then Found := True;
          If Not Found And (Rv = '1.1.1.1') Then Rv := '1.1';
          For J := 0 To CvEvN - 1 Do
            If (CvEv^[J].F = F) And (CvEv^[J].Rev = Rv) And Not CvEv^[J].Dead And (CvEv^[J].Cs < Cnt) Then
            Begin
              SnapSet(Snap, CvFile^[F]^, $81A4, CvEv^[J].Blob);
              If CvEv^[J].Cs > Best Then Best := CvEv^[J].Cs;
            End;
        End;
        Q := Q + Length(Tn) + 1 + 4;
        Q := Q + Length(GetZStr(@CvTagB.P^[Q])) + 1;
        If Best < 0 Then Continue;
        If Not SnapTree(Snap, Root2) Then
        Begin
          Ok := False;
          Break;
        End;
        { la premiere modification qui a exactement cet arbre }
        J := Best;
        While (J < Cnt) And (J < Best + 64) Do
        Begin
          If TreeOfCommit(CsC^[J], Tt) And OidEq(Tt, Root2) Then Break;
          Inc(J);
        End;
        If (J < Cnt) And (J < Best + 64) Then H := CsC^[J]
        Else
        Begin
          If Not CommitRead(CsC^[Best], Ci, Ms) Then Ci.ATime := NowUnix;
          Ci.Tree := Root2; Ci.NPar := 1; Ci.Par[0] := CsC^[Best];
          Ms.N := 0;
          BufStr(Ms, 'Etiquette CVS ' + Tn + CpToU8(' (fichiers aux r'#130'visions '#130'tiquet'#130'es)'#10));
          If Not CommitWrite(Ci, Ms, H) Then
          Begin
            Ok := False;
            Break;
          End;
        End;
        RefsAdd(ImpRefs^, 'refs/tags/' + RefSafe(Tn), H);
      End;
    End;
  End;
  BufFree(Ms);
  SnapFree(Snap); DirCacheClear;
  FreeMem(CsC, (NCs + 1) * 20);
  FreeMem(CsPos, (NCs + 2) * 4); FreeMem(Ord_, (CvEvN + 1) * 4);
  FreeMem(Ix, (CvEvN + 1) * 4); FreeMem(CsLast, (CvEvN + 1) * 4); FreeMem(CsFirst, (CvEvN + 1) * 4);
  FreeMem(FLast, (CvFileN + 1) * 4);
  CvFreeAll;
  CvsImport := Ok And Not MigStop;
End;

{ ==================================================================== }
{ Pilote : analyse des deux cotes, migration (source -> depot pivot de  }
{ git -> destination), fichiers seulement                               }
{ ==================================================================== }

Var
  SrcCache : String;                   { URL deja recue dans SOURCE.git }

{ racine des depots du serveur Git d'OS2-Zero (GITSRV.CFG, sinon C:\GIT
  ou D:\GIT) }
Function Os2GitRoot : String;
Var B : TBuf; K, P : LongInt; L, R : String;
Begin
  R := '';
  BufInit(B);
  If FileLoad('C:\GITSRV\GITSRV.CFG', B, 65536) Or FileLoad('D:\GITSRV\GITSRV.CFG', B, 65536) Then
  Begin
    K := 0;
    While BufLine(B, K, L) Do
    Begin
      L := Trim(L);
      P := Pos('=', L);
      If (P > 0) And (UpStr(Trim(Copy(L, 1, P - 1))) = 'ROOT') Then R := Trim(Copy(L, P + 1, 255));
    End;
  End;
  BufFree(B);
  If R = '' Then
  Begin
    If PIsDir('C:\GIT') Or PIsDir('C:\GITSRV') Then R := 'C:\GIT'
    Else If PIsDir('D:\GIT') Or PIsDir('D:\GITSRV') Then R := 'D:\GIT'
    Else R := 'C:\GIT';
  End;
  Os2GitRoot := R;
End;

{ destination ou source Git locale : chemin du depot ('' : distante) }
Function LocalGitPath(Var E : TEnd) : String;
Var U : String;
Begin
  LocalGitPath := '';
  U := Trim(E.Url);
  If E.Kind = VkGit Then
  Begin
    If IsLocalPath(U) Then LocalGitPath := DirOf(U);
    If StartsWith(LowStr(U), 'file://') Then LocalGitPath := DirOf(Copy(U, 8, 255));
  End
  Else If E.Kind = VkOs2Git Then
  Begin
    If Pos('://', U) > 0 Then Exit;
    If (Pos('\', U) > 0) Or (Pos(':', U) > 0) Then LocalGitPath := DirOf(U)
    Else
    Begin
      U := BaseName(U);
      LocalGitPath := Os2GitRoot + '\' + U + '.git';
    End;
  End;
End;

Function IsGitKind(K : LongInt) : Boolean;
Begin
  IsGitKind := (K = VkGit) Or (K = VkGitHub) Or (K = VkGitLab) Or (K = VkOs2Git);
End;

{ references a migrer (branches et etiquettes, sans les ^ pelees) }
Procedure FilterRefs(Var L : TRefs; Filter : String; Tags : Boolean);
Var I, J : LongInt;
Begin
  J := 0;
  For I := 0 To L.N - 1 Do
    If (StartsWith(L.Name[I], 'refs/heads/') And BranchWanted(L.Name[I], Filter)) Or
       (Tags And StartsWith(L.Name[I], 'refs/tags/') And Not EndsWith(L.Name[I], '^{}')) Then
    Begin
      L.Name[J] := L.Name[I]; L.Oid[J] := L.Oid[I];
      Inc(J);
    End;
  L.N := J;
End;

{ depot Git distant -> WorkDir\SOURCE.git (dossier .git rendu, '' : erreur) }
Function FetchSource(Url : String) : String;
Var G : String; I : LongInt;
Begin
  FetchSource := '';
  G := WorkDir + '\SOURCE.git';
  If (SrcCache = Url) And PIsFile(G + '\HEAD') Then
  Begin
    FetchSource := G;
    Exit;
  End;
  If PIsDir(G) Then Dummy := Ord(RmTree(G, 0));
  MkDirs(WorkDir);
  G := GitInit(G, True, 'main', '');
  GitDir := G;
  PacksOpen;
  UseCreds(Src);
  LogMsg('R'#130'ception de ' + Url + ' ...');
  If Not GitFetchAll(Url) Then
  Begin
    LogMsg('Erreur : ' + GitNetErr);
    Exit;
  End;
  { references recues }
  ImpRefs^.N := 0;
  For I := 0 To RRefs^.N - 1 Do RefsAdd(ImpRefs^, RRefs^.Name[I], RRefs^.Oid[I]);
  FilterRefs(ImpRefs^, '', True);
  If Not RefsWriteAll(ImpRefs^) Then LogMsg('Attention : r'#130'f'#130'rences non '#130'crites dans ' + G);
  If RHead <> '' Then Dummy := Ord(FileSaveStr(G + '\HEAD', 'ref: ' + RHead + #10));
  PacksOpen;
  SrcCache := Url;
  LogMsg(IStr(ImpRefs^.N) + ' r'#130'f'#130'rence(s) re'#135'ue(s).');
  FetchSource := G;
End;

{ --- analyse --- }
Procedure ShowGitDir(P : PSide; G : String);
Var L : PRefs;
Begin
  OpenGit(G);
  New(L);
  RefsLoad(L^);
  FilterRefs(L^, '', True);
  GitShow(P, L^);
  P^.Info := IStr(P^.RevN) + ' commit(s), ' + IStr(L^.N) + ' r'#130'f'#130'rence(s) ; ' + G;
  P^.Ok := True;
  Dispose(L);
  PacksClose;
End;

Function AnalyseSrc : Boolean;
Var G, S, Pfx : String; Latest, I : LongInt; Nm : TBuf; K : LongInt;
Begin
  AnalyseSrc := False;
  SideClear(SSide, 'Source : ' + KindName(Src.Kind));
  If ASeen <> Nil Then ASeen^.N := 0;
  If Trim(Src.Url) = '' Then
  Begin
    SSide^.Info := 'Aucune adresse : menu Source -> Propri'#130't'#130's.';
    Exit;
  End;
  LogMsg('Analyse de la source : ' + KindName(Src.Kind) + ' ' + Src.Url);
  Case Src.Kind Of
    VkGit, VkGitHub, VkGitLab, VkOs2Git :
      Begin
        G := LocalGitPath(Src);
        If G <> '' Then
        Begin
          G := FindGitDir(G);
          If G = '' Then
          Begin
            SSide^.Info := 'Pas de d'#130'p'#147't git dans ' + LocalGitPath(Src);
            LogMsg('Erreur : ' + SSide^.Info);
            Exit;
          End;
        End
        Else G := FetchSource(GitUrlOf(Src));
        If G = '' Then
        Begin
          SSide^.Info := 'Erreur : ' + GitNetErr;
          Exit;
        End;
        ShowGitDir(SSide, G);
      End;
    VkSvn :
      Begin
        UseCreds(Src);
        If Not SvnOpen(Trim(Src.Url)) Then
        Begin
          SSide^.Info := 'Erreur : ' + RsErr;
          LogMsg('Erreur SVN : ' + RsErr);
          Exit;
        End;
        Pfx := SvnRelOf(Trim(Src.Url));
        Dummy := Ord(SvnToRoot);
        Latest := SvnLatest;
        If Not SvnLog(Pfx, Latest, 0, False) Then
        Begin
          SSide^.Info := 'Erreur : ' + RsErr;
          SvnClose;
          Exit;
        End;
        For I := 0 To LogN - 1 Do
        Begin
          S := BufStrAt(LogPool, LogE^[I].MsgO, MinI(LogE^[I].MsgL, 120));
          If Pos(#10, S) > 0 Then S := Copy(S, 1, Pos(#10, S) - 1);
          SideRev(SSide, 'r' + IStr(LogE^[I].Rev), U8ToCp(LogE^[I].Author), LogE^[I].Date, U8ToCp(S));
          AuthResolve(LogE^[I].Author, '', SvnUuid, G, S);
        End;
        If Src.Layout Then
        Begin
          BufInit(Nm);
          If SvnKind(SvnJoin(Pfx, 'trunk'), Latest) = 'dir' Then SideBr(SSide, 'trunk', 'B');
          If SvnGetDir(SvnJoin(Pfx, 'branches'), Latest, Nm) Then
          Begin
            K := 0;
            While BufLine(Nm, K, S) Do If S <> '' Then SideBr(SSide, U8ToCp(Copy(S, 2, 80)), 'B');
          End;
          If SvnGetDir(SvnJoin(Pfx, 'tags'), Latest, Nm) Then
          Begin
            K := 0;
            While BufLine(Nm, K, S) Do If S <> '' Then SideBr(SSide, U8ToCp(Copy(S, 2, 80)), 'T');
          End;
          BufFree(Nm);
          RsErr := '';
        End
        Else SideBr(SSide, '(dossier entier)', 'B');
        SSide^.Info := IStr(LogN) + ' r'#130'vision(s), derni'#138're r' + IStr(Latest) + ' ; ' + SvnRoot;
        SSide^.Ok := True;
        LogClear;
        SvnClose;
      End;
    VkHg :
      Begin
        If Not HgImport(Trim(Src.Url), False, SSide) Then
        Begin
          SSide^.Info := 'Erreur : ' + HgErr;
          Exit;
        End;
        SSide^.Info := IStr(SSide^.RevN) + ' modification(s) Mercurial';
        SSide^.Ok := True;
      End;
    VkCvs :
      Begin
        If Not CvsImport(Trim(Src.Url), Trim(Src.Module), SSide) Then
        Begin
          SSide^.Info := 'Erreur : ' + CvErr;
          Exit;
        End;
        SSide^.Info := IStr(SSide^.RevN) + ' modification(s) CVS reconstitu'#130'e(s)';
        SSide^.Ok := True;
      End;
  End;
  If SSide^.Ok Then LogMsg('Source : ' + SSide^.Info);
  AnalyseSrc := SSide^.Ok;
End;

Function AnalyseDst : Boolean;
Var G, S, U : String; Latest, I : LongInt; All : Boolean; L : PRefs;
Begin
  AnalyseDst := False;
  SideClear(DSide, 'Destination : ' + KindName(Dst.Kind));
  If Trim(Dst.Url) = '' Then
  Begin
    DSide^.Info := 'Aucune adresse : menu Destination -> Propri'#130't'#130's.';
    Exit;
  End;
  Case Dst.Kind Of
    VkGit, VkOs2Git :
      Begin
        G := LocalGitPath(Dst);
        If G <> '' Then
        Begin
          If FindGitDir(G) = '' Then
          Begin
            DSide^.Info := 'Nouveau d'#130'p'#147't (cr'#130#130' '#133' la migration) : ' + G;
            DSide^.Ok := True;
          End
          Else ShowGitDir(DSide, FindGitDir(G));
        End
        Else
        Begin
          U := GitUrlOf(Dst);
          UseCreds(Dst);
          If Not GitDiscover(U, 'git-receive-pack') Then
          Begin
            DSide^.Info := 'Erreur : ' + GitNetErr;
            LogMsg('Destination : ' + DSide^.Info);
            Exit;
          End;
          For I := 0 To RRefs^.N - 1 Do
          Begin
            If StartsWith(RRefs^.Name[I], 'refs/heads/') Then SideBr(DSide, Copy(RRefs^.Name[I], 12, 80), 'B')
            Else If StartsWith(RRefs^.Name[I], 'refs/tags/') Then SideBr(DSide, Copy(RRefs^.Name[I], 11, 80), 'T');
          End;
          DSide^.Info := IStr(DSide^.BrN) + ' r'#130'f'#130'rence(s) ; ' + U;
          DSide^.Ok := True;
          NetClose;
          { apres une migration, le pivot contient les commits envoyes :
            l'historique distant s'y lit (aucun telechargement) }
          G := WorkDir + '\PIVOT.git';
          If PIsDir(G) And (RRefs^.N > 0) Then
          Begin
            OpenGit(G);
            All := True;
            For I := 0 To RRefs^.N - 1 Do
              If Not ObjExists(RRefs^.Oid[I]) Then All := False;
            If All Then
            Begin
              New(L);
              L^ := RRefs^;
              FilterRefs(L^, '', True);
              SideClear(DSide, 'Destination : ' + KindName(Dst.Kind));
              GitShow(DSide, L^);
              DSide^.Info := IStr(DSide^.RevN) + ' commit(s), ' + IStr(L^.N) + ' r'#130'f'#130'rence(s) ; ' + U;
              DSide^.Ok := True;
              Dispose(L);
            End;
            PacksClose;
          End;
        End;
      End;
    VkSvn :
      Begin
        UseCreds(Dst);
        If Not SvnOpen(Trim(Dst.Url)) Then
        Begin
          DSide^.Info := 'Erreur : ' + RsErr;
          LogMsg('Destination SVN : ' + RsErr);
          Exit;
        End;
        Latest := SvnLatest;
        If SvnLog('', Latest, 0, False) Then
          For I := 0 To LogN - 1 Do
          Begin
            S := BufStrAt(LogPool, LogE^[I].MsgO, MinI(LogE^[I].MsgL, 120));
            If Pos(#10, S) > 0 Then S := Copy(S, 1, Pos(#10, S) - 1);
            SideRev(DSide, 'r' + IStr(LogE^[I].Rev), U8ToCp(LogE^[I].Author), LogE^[I].Date, U8ToCp(S));
          End;
        DSide^.Info := 'Derni'#138're r'#130'vision r' + IStr(Latest) + ' ; ' + SvnRoot;
        DSide^.Ok := True;
        LogClear;
        SvnClose;
      End;
  Else
    DSide^.Info := 'Destination possible : Git, SVN ou serveur Git d''OS2-Zero.';
  End;
  AnalyseDst := DSide^.Ok;
End;

{ --- migration --- }

{ un seul commit : l'arbre du commit H (fichiers seulement) }
Function FilesOnlyCommit(Const H : TOid; Var NH : TOid) : Boolean;
Var C : TCInfo; D, M : TBuf;
Begin
  FilesOnlyCommit := False;
  BufInit(D); BufInit(M);
  If CommitRead(H, C, D) Then
  Begin
    C.NPar := 0;
    BufStr(M, 'Migration des fichiers depuis ' + KindName(Src.Kind) + ' (sans l''historique)'#10#10);
    BufStr(M, 'Source : ' + CpToU8(Src.Url) + #10'Dernier commit : ' + OidHex(H) + #10);
    C.CTime := NowUnix; C.CTz := 0;
    FilesOnlyCommit := CommitWrite(C, M, NH);
  End;
  BufFree(D); BufFree(M);
End;

Function MainRef(Var L : TRefs) : LongInt;
Var I, M : LongInt;
Begin
  M := -1;
  For I := 0 To L.N - 1 Do If (M < 0) And (L.Name[I] = 'refs/heads/' + ImpHead) Then M := I;
  For I := 0 To L.N - 1 Do If (M < 0) And (L.Name[I] = 'refs/heads/' + OptMainBr) Then M := I;
  For I := 0 To L.N - 1 Do If (M < 0) And (L.Name[I] = 'refs/heads/master') Then M := I;
  For I := 0 To L.N - 1 Do If (M < 0) And (L.Name[I] = 'refs/heads/main') Then M := I;
  For I := 0 To L.N - 1 Do If (M < 0) And StartsWith(L.Name[I], 'refs/heads/') Then M := I;
  MainRef := M;
End;

Function DoMigrate(FilesOnly : Boolean) : Boolean;
Var Hub, Work, G, S, U : String; Ok, DstLocal, Bare : Boolean; I, M, T0 : LongInt; H : TOid;
Begin
  DoMigrate := False;
  MigOk := False;
  T0 := PTicks;
  StatRevs := 0; StatFiles := 0; StatBranches := 0; StatTags := 0; ObjWritten := 0;
  If (Trim(Src.Url) = '') Or (Src.Kind = VkNone) Then
  Begin
    MigResult := 'Choisissez d''abord la source (menu Source).';
    LogMsg(MigResult);
    Exit;
  End;
  If (Trim(Dst.Url) = '') Or Not ((Dst.Kind = VkGit) Or (Dst.Kind = VkSvn) Or (Dst.Kind = VkOs2Git)) Then
  Begin
    MigResult := 'Choisissez d''abord la destination : Git, SVN ou serveur Git d''OS2-Zero.';
    LogMsg(MigResult);
    Exit;
  End;
  If FilesOnly Then LogMsg('=== Migration des fichiers seulement ===') Else LogMsg('=== Migration des fichiers et de l''historique ===');
  LogMsg('Source : ' + KindName(Src.Kind) + ' ' + Src.Url);
  LogMsg('Destination : ' + KindName(Dst.Kind) + ' ' + Dst.Url);
  If AMap^.N > 0 Then LogMsg('Correspondance des auteurs : ' + IStr(AMap^.N) + ' entr'#130'e(s).');
  MkDirs(WorkDir);
  { depot pivot }
  Work := LocalGitPath(Dst);
  DstLocal := (Dst.Kind <> VkSvn) And (Work <> '');
  ImpHead := OptMainBr;
  If DstLocal Then
  Begin
    Bare := Dst.Bare Or (Dst.Kind = VkOs2Git);
    Hub := FindGitDir(Work);
    If Hub = '' Then
    Begin
      Hub := GitInit(Work, Bare, OptMainBr, BaseName(Work));
      LogMsg('D'#130'p'#147't cr'#130#130' : ' + Hub);
    End
    Else Bare := Hub = Work;
  End
  Else
  Begin
    Hub := WorkDir + '\PIVOT.git';
    If PIsDir(Hub) Then Dummy := Ord(RmTree(Hub, 0));
    Hub := GitInit(Hub, True, OptMainBr, '');
    Bare := True;
  End;
  ImpRefs^.N := 0;
  Ok := False;
  { source -> pivot }
  If IsGitKind(Src.Kind) Then
  Begin
    G := LocalGitPath(Src);
    If G <> '' Then G := FindGitDir(G) Else G := FetchSource(GitUrlOf(Src));
    If G = '' Then
    Begin
      MigResult := 'Source git introuvable ou illisible.';
      LogMsg('Erreur : ' + MigResult);
      Exit;
    End;
    OpenGit(G);
    RefsLoad(ImpRefs^);
    FilterRefs(ImpRefs^, Src.Branch, OptTags And Not FilesOnly);
    S := HeadTarget;
    If StartsWith(S, 'refs/heads/') Then ImpHead := Copy(S, 12, 100);
    If ImpRefs^.N = 0 Then
    Begin
      MigResult := 'Aucune branche '#133' migrer dans la source.';
      LogMsg('Erreur : ' + MigResult);
      PacksClose;
      Exit;
    End;
    LogMsg(IStr(ImpRefs^.N) + ' r'#130'f'#130'rence(s) '#133' migrer.');
    PendStart(Hub);
    Ok := CopyObjects(ImpRefs^);
    If Ok And (AMap^.N > 0) Then Ok := RewriteRefs(ImpRefs^);
    If Ok Then
    Begin
      S := PendFlush;
      If S <> '' Then
      Begin
        LogMsg('Erreur : ' + S);
        Ok := False;
      End;
    End;
    PendEnd;
    PacksClose;
    OpenGit(Hub);
  End
  Else
  Begin
    OpenGit(Hub);
    PendStart(Hub);
    Case Src.Kind Of
      VkSvn : Ok := SvnImport(Trim(Src.Url), Src.Layout);
      VkHg : Ok := HgImport(Trim(Src.Url), True, Nil);
      VkCvs : Ok := CvsImport(Trim(Src.Url), Trim(Src.Module), Nil);
    End;
    If Ok Then
    Begin
      S := PendFlush;
      If S <> '' Then
      Begin
        LogMsg('Erreur : ' + S);
        Ok := False;
      End;
    End;
    PendEnd;
    OpenGit(Hub);
    FilterRefs(ImpRefs^, '', OptTags And Not FilesOnly);
  End;
  If Not Ok Or MigStop Then
  Begin
    If MigStop Then MigResult := 'Migration arr'#136't'#130'e.' Else MigResult := 'Migration interrompue (voir le journal).';
    LogMsg(MigResult);
    PacksClose;
    Exit;
  End;
  LogMsg('Pivot git : ' + IStr(ImpRefs^.N) + ' r'#130'f'#130'rence(s), ' + IStr(ObjWritten) + ' objet(s) '#130'crit(s).');
  { fichiers seulement : un commit sans parent sur la branche principale }
  If FilesOnly Then
  Begin
    M := MainRef(ImpRefs^);
    If M < 0 Then
    Begin
      MigResult := 'Aucune branche dans la source.';
      LogMsg('Erreur : ' + MigResult);
      PacksClose;
      Exit;
    End;
    PendStart(Hub);
    Ok := FilesOnlyCommit(ImpRefs^.Oid[M], H);
    S := PendFlush;
    PendEnd;
    OpenGit(Hub);
    If Not Ok Or (S <> '') Then
    Begin
      MigResult := 'Erreur : ' + S + PendErr;
      LogMsg(MigResult);
      PacksClose;
      Exit;
    End;
    S := ImpRefs^.Name[M];
    ImpRefs^.N := 0;
    RefsAdd(ImpRefs^, S, H);
    ImpHead := Copy(S, 12, 100);
    StatRevs := 1;
  End;
  For I := 0 To ImpRefs^.N - 1 Do
    If StartsWith(ImpRefs^.Name[I], 'refs/heads/') Then Inc(StatBranches) Else Inc(StatTags);
  { pivot -> destination }
  If DstLocal Then
  Begin
    If Not RefsWriteAll(ImpRefs^) Then
    Begin
      MigResult := 'Impossible d'''#130'crire les r'#130'f'#130'rences dans ' + Hub;
      LogMsg('Erreur : ' + MigResult);
      PacksClose;
      Exit;
    End;
    M := MainRef(ImpRefs^);
    If M >= 0 Then
    Begin
      HeadSet(Copy(ImpRefs^.Name[M], 12, 100));
      If Not Bare Then
      Begin
        LogMsg('Extraction des fichiers dans ' + Work + ' ...');
        I := StatFiles;
        If Not Checkout(ImpRefs^.Oid[M], Work) Then LogMsg('Attention : extraction incompl'#138'te.');
        LogMsg(IStr(StatFiles) + ' fichier(s) extrait(s).');
        StatFiles := I;
      End;
    End;
    Ok := True;
  End
  Else If Dst.Kind = VkSvn Then
  Begin
    M := MainRef(ImpRefs^);
    If M >= 0 Then S := Copy(ImpRefs^.Name[M], 12, 100) Else S := OptMainBr;
    Ok := SvnExport(Trim(Dst.Url), Dst.Layout, ImpRefs^, S);
  End
  Else
  Begin
    U := GitUrlOf(Dst);
    UseCreds(Dst);
    LogMsg('Envoi vers ' + U + ' ...');
    Ok := GitPushRefs(U, ImpRefs^, OptForce);
    If Not Ok Then LogMsg('Erreur : ' + GitNetErr);
  End;
  PacksClose;
  If Ok And Not MigStop Then
  Begin
    MigOk := True;
    I := (PTicks - T0) Div 1000;
    MigResult := 'Migration termin'#130'e : ' + IStr(StatRevs) + ' r'#130'vision(s), ' + IStr(StatBranches) +
      ' branche(s), ' + IStr(StatTags) + ' '#130'tiquette(s) en ' + IStr(I) + ' s.';
  End
  Else If MigStop Then MigResult := 'Migration arr'#136't'#130'e.'
  Else MigResult := 'Migration '#130'chou'#130'e (voir le journal).';
  LogMsg(MigResult);
  DoMigrate := MigOk;
End;

{ ==================================================================== }
{ Depot git de demonstration (Fichier -> Creer le depot de              }
{ demonstration, ou VCSMIG /DEMO) : cinq commits de deux auteurs, une   }
{ branche dev fusionnee, une etiquette annotee v1.0                     }
{ ==================================================================== }

Var
  DmSnap : TSnap;

Function DmFile(Path, Text : String) : Boolean;
Var H : TOid; B : TBuf; Ok : Boolean;
Begin
  BufInit(B);
  BufStr(B, Text);
  Ok := ObjPutBuf(OtBlob, B, H);
  BufFree(B);
  If Ok Then SnapSet(DmSnap, Path, $81A4, H);
  DmFile := Ok;
End;

Function DmCommit(NPar : LongInt; Const P1, P2 : TOid; Nm, Ml : String; T : LongInt; Msg : String;
  Var H : TOid) : Boolean;
Var C : TCInfo; M : TBuf; Ok : Boolean;
Begin
  Ok := SnapTree(DmSnap, C.Tree);
  C.NPar := NPar; C.Par[0] := P1; C.Par[1] := P2;
  C.AName := Nm; C.AMail := Ml; C.ATime := T; C.ATz := -300;
  C.CName := Nm; C.CMail := Ml; C.CTime := T; C.CTz := -300;
  BufInit(M);
  BufStr(M, CpToU8(Msg) + #10);
  If Ok Then Ok := CommitWrite(C, M, H);
  BufFree(M);
  DmCommit := Ok;
End;

Function MakeDemo(Dir : String) : Boolean;
Var G, S, Pg : String; H1, H2, H3, H4, H5, Ht : TOid; M : TBuf; L : PRefs; Ok : Boolean; T : LongInt;
Begin
  MakeDemo := False;
  Dir := DirOf(Dir);
  If FindGitDir(Dir) <> '' Then
  Begin
    LogMsg('Le d'#130'p'#147't de d'#130'monstration existe d'#130'j'#133' : ' + Dir);
    MakeDemo := True;
    Exit;
  End;
  G := GitInit(Dir, False, 'master', '');
  OpenGit(G);
  PendStart(G);
  SnapInit(DmSnap);
  T := 1767621600;                     { 5 janvier 2026, 9 h (heure de l'Est) }
  Pg := 'Program Bonjour;'#10'Begin'#10'  WriteLn(''Bonjour !'');'#10'End.'#10;
  Ok := DmFile('LISEZMOI.TXT', 'Projet de d'#195#169'monstration de Migration de VCS (OS2-Zero).'#10) And
        DmFile('src/BONJOUR.PAS', Pg) And
        DmCommit(0, OidZero, OidZero, 'Alice Martin', 'alice@exemple.org', T, 'Premier commit : LISEZMOI et BONJOUR.PAS', H1);
  Ok := Ok And DmFile('doc/GUIDE.TXT', 'Guide'#10'====='#10#10'Compiler : OS2PC BONJOUR.PAS'#10) And
        DmCommit(1, H1, OidZero, 'Bruno Tremblay', 'bruno@exemple.org', T + 86400, 'Ajout du guide (doc/GUIDE.TXT)', H2);
  { branche dev }
  Ok := Ok And DmFile('src/BONJOUR.PAS', 'Program Bonjour;'#10'Var I : Integer;'#10'Begin'#10 +
        '  For I := 1 To 3 Do WriteLn(''Bonjour !'');'#10'End.'#10) And
        DmCommit(1, H2, OidZero, 'Bruno Tremblay', 'bruno@exemple.org', T + 2 * 86400, 'dev : trois salutations', H3);
  { master : retour a la version de H2, puis correction du LISEZMOI }
  Ok := Ok And DmFile('src/BONJOUR.PAS', Pg) And
        DmFile('LISEZMOI.TXT', 'Projet de d'#195#169'monstration de Migration de VCS (OS2-Zero).'#10 +
        'Voir doc/GUIDE.TXT.'#10) And
        DmCommit(1, H2, OidZero, 'Alice Martin', 'alice@exemple.org', T + 3 * 86400, 'Correction du LISEZMOI', H4);
  { fusion de dev dans master }
  Ok := Ok And DmFile('src/BONJOUR.PAS', 'Program Bonjour;'#10'Var I : Integer;'#10'Begin'#10 +
        '  For I := 1 To 3 Do WriteLn(''Bonjour !'');'#10'End.'#10) And
        DmCommit(2, H4, H3, 'Alice Martin', 'alice@exemple.org', T + 4 * 86400, 'Fusion de la branche dev', H5);
  BufInit(M);
  BufStr(M, 'Version 1.0'#10);
  Ok := Ok And TagWrite(H5, OtCommit, 'v1.0', 'Alice Martin', 'alice@exemple.org', T + 4 * 86400 + 600, -300, M, Ht);
  BufFree(M);
  SnapFree(DmSnap);
  S := PendFlush;
  PendEnd;
  OpenGit(G);
  If Not Ok Or (S <> '') Then
  Begin
    LogMsg('Erreur : d'#130'p'#147't de d'#130'monstration non cr'#130#130' ' + S);
    Exit;
  End;
  New(L); L^.N := 0;
  RefsAdd(L^, 'refs/heads/master', H5);
  RefsAdd(L^, 'refs/heads/dev', H3);
  RefsAdd(L^, 'refs/tags/v1.0', Ht);
  Ok := RefsWriteAll(L^);
  Dispose(L);
  HeadSet('master');
  If Ok Then Ok := Checkout(H5, Dir);
  If Ok Then LogMsg('D'#130'p'#147't de d'#130'monstration cr'#130#130' : ' + Dir + ' (5 commits, branches master et dev, ' +
    #130'tiquette v1.0)')
  Else LogMsg('Erreur : d'#130'p'#147't de d'#130'monstration incomplet : ' + Dir);
  MakeDemo := Ok;
End;

{ dossier par defaut du depot de demonstration : a cote du dossier de
  travail (C:\VCSMIG\DEMO ou D:\VCSMIG\DEMO) }
Function DemoDir : String;
Begin
  {$IFDEF OS2PC}
  DemoDir := ParentOf(WorkDir) + '\DEMO';
  {$ELSE}
  DemoDir := 'vcsmig-demo';
  {$ENDIF}
End;

{ ==================================================================== }
{ Projet de migration (.VCM) et ligne de commande                       }
{ ==================================================================== }

Procedure DefaultsAll;
Begin
  FillChar(Src, SizeOf(Src), 0); FillChar(Dst, SizeOf(Dst), 0);
  Src.Kind := VkGit; Dst.Kind := VkGit;
  Src.Layout := True; Dst.Layout := True;
  Dst.Bare := False;
  OptFilesOnly := False; OptTags := True; OptProv := False; OptOrigMsg := False; OptForce := False;
  OptMainBr := 'master'; OptMaxRev := 0;
  AuthFile := '';
  If AMap <> Nil Then AMap^.N := 0;
End;

Function BStr(B : Boolean) : String;
Begin
  If B Then BStr := '1' Else BStr := '0';
End;

{ enregistre le projet (jamais de mot de passe ni de jeton) }
Function ProjSave(Fn : String) : Boolean;
Var B : TBuf; I : LongInt;
  Procedure L(Const S : String);
  Begin
    BufStr(B, S + #13#10);
  End;
Begin
  BufInit(B);
  L('; Projet de migration de VCSMIG (OS2-Zero) - aucun mot de passe n''est enregistr'#130);
  L('[VCSMIG]');
  L('Version=1');
  L('SrcType=' + KindWord(Src.Kind));
  L('SrcUrl=' + Src.Url);
  L('SrcUser=' + Src.User);
  L('SrcBranch=' + Src.Branch);
  L('SrcModule=' + Src.Module);
  L('SrcLayout=' + BStr(Src.Layout));
  L('DstType=' + KindWord(Dst.Kind));
  L('DstUrl=' + Dst.Url);
  L('DstUser=' + Dst.User);
  L('DstLayout=' + BStr(Dst.Layout));
  L('DstBare=' + BStr(Dst.Bare));
  L('FilesOnly=' + BStr(OptFilesOnly));
  L('Tags=' + BStr(OptTags));
  L('Provenance=' + BStr(OptProv));
  L('OrigMsg=' + BStr(OptOrigMsg));
  L('Force=' + BStr(OptForce));
  L('MainBranch=' + OptMainBr);
  L('MaxRev=' + IStr(OptMaxRev));
  L('[AUTEURS]');
  For I := 0 To AMap^.N - 1 Do L(AMap^.Key[I] + ' = ' + AMap^.Nm[I] + ' <' + AMap^.Ml[I] + '>');
  ProjSave := FileSave(Fn, B.P, B.N);
  BufFree(B);
End;

Function ProjLoad(Fn : String) : Boolean;
Var B : TBuf; P, K : LongInt; S, Key, V : String; Sect : String;
Begin
  ProjLoad := False;
  BufInit(B);
  If Not FileLoad(Fn, B, 4194304) Then
  Begin
    BufFree(B);
    Exit;
  End;
  DefaultsAll;
  Sect := '';
  P := 0;
  While BufLine(B, P, S) Do
  Begin
    S := Trim(S);
    If (S = '') Or (S[1] = ';') Then Continue;
    If S[1] = '[' Then
    Begin
      Sect := UpStr(S);
      Continue;
    End;
    If Sect = '[AUTEURS]' Then
    Begin
      Dummy := Ord(AuthLine(AMap, S));
      Continue;
    End;
    K := Pos('=', S);
    If K = 0 Then Continue;
    Key := UpStr(Trim(Copy(S, 1, K - 1)));
    V := Trim(Copy(S, K + 1, 255));
    If Key = 'SRCTYPE' Then Src.Kind := KindOfWord(V)
    Else If Key = 'SRCURL' Then Src.Url := V
    Else If Key = 'SRCUSER' Then Src.User := V
    Else If Key = 'SRCBRANCH' Then Src.Branch := V
    Else If Key = 'SRCMODULE' Then Src.Module := V
    Else If Key = 'SRCLAYOUT' Then Src.Layout := V <> '0'
    Else If Key = 'DSTTYPE' Then Dst.Kind := KindOfWord(V)
    Else If Key = 'DSTURL' Then Dst.Url := V
    Else If Key = 'DSTUSER' Then Dst.User := V
    Else If Key = 'DSTLAYOUT' Then Dst.Layout := V <> '0'
    Else If Key = 'DSTBARE' Then Dst.Bare := V <> '0'
    Else If Key = 'FILESONLY' Then OptFilesOnly := V <> '0'
    Else If Key = 'TAGS' Then OptTags := V <> '0'
    Else If Key = 'PROVENANCE' Then OptProv := V <> '0'
    Else If Key = 'ORIGMSG' Then OptOrigMsg := V <> '0'
    Else If Key = 'FORCE' Then OptForce := V <> '0'
    Else If Key = 'MAINBRANCH' Then OptMainBr := Copy(V, 1, 60)
    Else If Key = 'MAXREV' Then OptMaxRev := SVal(V, 0);
  End;
  BufFree(B);
  ProjLoad := True;
End;

{ --- ligne de commande --- }
Var
  CliMode : Boolean;                   { travail sans fenetre }
  CliAnalyse : Boolean;
  CliDemo : String;                    { /DEMO : dossier du depot de demonstration }
  CliQuit : Boolean;
  CliRc : LongInt;

Procedure Usage;
Begin
  WriteLn('VCSMIG ', AppVer, ' - Migration de VCS (OS2-Zero)');
  WriteLn('  VCSMIG                       fenetre (deux panneaux : source et destination)');
  WriteLn('  VCSMIG projet.VCM            ouvre un projet de migration');
  WriteLn('  VCSMIG /SRC:type:adresse /DST:type:adresse [options]   migration sans fenetre');
  WriteLn('Types de source : github gitlab os2git git svn hg cvs ; destination : git svn os2git');
  WriteLn('  /SRC:git:C:\DEP1  /SRC:github:proprietaire/depot  /SRC:svn:svn://hote/depot/projet');
  WriteLn('  /SRC:hg:C:\DEPHG  /SRC:cvs:C:\CVSREPO /MODULE:projet  /DST:os2git:nom (C:\GIT\nom.git)');
  WriteLn('Options :');
  WriteLn('  /SRCUSER:nom /SRCPASS:mdp /DSTUSER:nom /DSTPASS:mdp  comptes (jamais enregistres)');
  WriteLn('  /BRANCH:a,b   branches git a migrer     /MAIN:nom  branche principale (master)');
  WriteLn('  /LAYOUT:STD|SIMPLE   disposition SVN de la source (trunk/branches/tags)');
  WriteLn('  /DSTLAYOUT:STD|SIMPLE   disposition SVN de la destination');
  WriteLn('  /BARE  depot git nu    /AUTHORS:fichier  correspondance des auteurs (cle = Nom <courriel>)');
  WriteLn('  /FILESONLY  fichiers seulement    /NOTAGS  sans etiquettes    /PROV  revision d''origine');
  WriteLn('  /ORIGMSG  auteur et date dans les messages SVN    /FORCE  remplace les branches distantes');
  WriteLn('  /MAX:n  n revisions au plus    /WORK:dossier  dossier de travail    /PROJET:fichier.VCM');
  WriteLn('  /ANALYSE  analyse seulement    /LOG:fichier    /TEST  journal aussi sur COM1');
  WriteLn('  /DEMO[:dossier]  cree le depot git de demonstration (5 commits, 2 branches, v1.0)');
End;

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

{ "type:adresse" }
Function EndSpec(V : String; Var E : TEnd) : Boolean;
Var K : LongInt;
Begin
  EndSpec := False;
  K := Pos(':', V);
  If K = 0 Then Exit;
  E.Kind := KindOfWord(Copy(V, 1, K - 1));
  E.Url := Copy(V, K + 1, 255);
  EndSpec := (E.Kind <> VkNone) And (E.Url <> '');
End;

Procedure ParseArgs;
Var K : LongInt; A, U, V : String;
Begin
  CliMode := False; CliAnalyse := False; CliQuit := False; CliRc := 0; CliDemo := '';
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
      CliQuit := True;
      Exit;
    End
    Else If Copy(U, 1, 5) = '/SRC:' Then
    Begin
      CliMode := True;
      If Not EndSpec(ArgVal(A, 6, K), Src) Then
      Begin
        WriteLn('VCSMIG : source invalide ', A, ' (type:adresse)');
        CliQuit := True; CliRc := 1;
        Exit;
      End;
    End
    Else If Copy(U, 1, 5) = '/DST:' Then
    Begin
      CliMode := True;
      If Not EndSpec(ArgVal(A, 6, K), Dst) Then
      Begin
        WriteLn('VCSMIG : destination invalide ', A, ' (type:adresse)');
        CliQuit := True; CliRc := 1;
        Exit;
      End;
    End
    Else If Copy(U, 1, 9) = '/SRCUSER:' Then Src.User := ArgVal(A, 10, K)
    Else If Copy(U, 1, 9) = '/SRCPASS:' Then Src.Pass := ArgVal(A, 10, K)
    Else If Copy(U, 1, 9) = '/DSTUSER:' Then Dst.User := ArgVal(A, 10, K)
    Else If Copy(U, 1, 9) = '/DSTPASS:' Then Dst.Pass := ArgVal(A, 10, K)
    Else If Copy(U, 1, 8) = '/BRANCH:' Then Src.Branch := ArgVal(A, 9, K)
    Else If Copy(U, 1, 8) = '/MODULE:' Then Src.Module := ArgVal(A, 9, K)
    Else If Copy(U, 1, 6) = '/MAIN:' Then OptMainBr := Copy(ArgVal(A, 7, K), 1, 60)
    Else If Copy(U, 1, 8) = '/LAYOUT:' Then Src.Layout := Copy(U, 9, 3) = 'STD'
    Else If Copy(U, 1, 11) = '/DSTLAYOUT:' Then Dst.Layout := Copy(U, 12, 3) = 'STD'
    Else If U = '/BARE' Then Dst.Bare := True
    Else If Copy(U, 1, 9) = '/AUTHORS:' Then
    Begin
      AuthFile := ArgVal(A, 10, K);
      If Not AuthLoad(AMap, AuthFile) Then
      Begin
        WriteLn('VCSMIG : fichier des auteurs illisible : ', AuthFile);
        CliQuit := True; CliRc := 1;
        Exit;
      End;
    End
    Else If U = '/FILESONLY' Then OptFilesOnly := True
    Else If U = '/NOTAGS' Then OptTags := False
    Else If U = '/PROV' Then OptProv := True
    Else If U = '/ORIGMSG' Then OptOrigMsg := True
    Else If U = '/FORCE' Then OptForce := True
    Else If Copy(U, 1, 5) = '/MAX:' Then OptMaxRev := SVal(Copy(A, 6, 10), 0)
    Else If Copy(U, 1, 6) = '/WORK:' Then WorkDir := DirOf(ArgVal(A, 7, K))
    Else If Copy(U, 1, 5) = '/LOG:' Then LogFile := ArgVal(A, 6, K)
    Else If U = '/ANALYSE' Then
    Begin
      CliMode := True; CliAnalyse := True;
    End
    Else If U = '/TEST' Then LogCom1 := True
    Else If (U = '/DEMO') Or (Copy(U, 1, 6) = '/DEMO:') Then
    Begin
      CliMode := True;
      If Length(A) > 6 Then CliDemo := ArgVal(A, 7, K) Else CliDemo := '*';
    End
    Else If (Copy(U, 1, 8) = '/PROJET:') Or (Copy(U, 1, 9) = '/PROJECT:') Or
      ((A <> '') And (A[1] <> '/') And (Pos('.VCM', U) > 0)) Then
    Begin
      If A[1] = '/' Then V := ArgVal(A, Pos(':', A) + 1, K) Else V := A;
      If Not ProjLoad(V) Then
      Begin
        WriteLn('VCSMIG : projet illisible : ', V);
        CliQuit := True; CliRc := 1;
        Exit;
      End;
      ProjFile := V;
    End
    Else
    Begin
      WriteLn('VCSMIG : param'#138'tre inconnu ', A, ' (VCSMIG /? pour l''aide).');
      CliQuit := True; CliRc := 1;
      Exit;
    End;
  End;
End;

{ travail sans fenetre : analyse, puis migration }
Procedure CliRun;
Var I : LongInt; W : String;
Begin
  LogToStd := True;
  LogMsg('VCSMIG ' + AppVer + ' - Migration de VCS');
  If CliDemo <> '' Then
  Begin
    If CliDemo = '*' Then CliDemo := DemoDir;
    If Not MakeDemo(CliDemo) Then CliRc := 4;
    If (CliRc <> 0) Or (Src.Url = '') Then Exit;
  End;
  Dummy := Ord(AnalyseSrc);
  If SSide^.Ok Then
  Begin
    For I := 0 To MinI(SSide^.N, 8) - 1 Do
      LogMsg('  ' + SSide^.Id[I] + '  ' + DateShort(SSide^.When[I], 0) + '  ' + SSide^.Who[I] + '  ' + SSide^.Subj[I]);
    If SSide^.N > 8 Then LogMsg('  ... (' + IStr(SSide^.RevN) + ' en tout)');
    W := '';
    For I := 0 To SSide^.BrN - 1 Do
      If Length(W) < 180 Then W := W + ' ' + SSide^.BrName[I];
    If W <> '' Then LogMsg('  branches et '#130'tiquettes :' + W);
  End
  Else
  Begin
    LogMsg('Source : ' + SSide^.Info);
    CliRc := 2;
    Exit;
  End;
  If CliAnalyse Then
  Begin
    Dummy := Ord(AnalyseDst);
    LogMsg('Destination : ' + DSide^.Info);
    Exit;
  End;
  If Not DoMigrate(OptFilesOnly) Then CliRc := 3;
  Dummy := Ord(AnalyseDst);
  LogMsg('Destination : ' + DSide^.Info);
  For I := 0 To MinI(DSide^.N, 5) - 1 Do
    LogMsg('  ' + DSide^.Id[I] + '  ' + DateShort(DSide^.When[I], 0) + '  ' + DSide^.Who[I] + '  ' + DSide^.Subj[I]);
  If CliRc = 0 Then LogMsg('VCSMIG : OK') Else LogMsg('VCSMIG : ECHEC (' + IStr(CliRc) + ')');
End;

{ ==================================================================== }
{ Fenetre de Presentation Manager : deux panneaux (source a gauche,     }
{ destination a droite), menus d'OS/2, boites de dialogue grises        }
{ ==================================================================== }

{$IFDEF OS2PC}
Const
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000; WS_DISABLED = $40000000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WC_MLE = $FFFF000A;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  MLS_WORDWRAP = 1; MLS_BORDER = 2; MLS_VSCROLL = 4; MLS_HSCROLL = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143; MLM_SETTEXTLIMIT = $01B0;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163;
  LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SUBMENU = $10; MIS_SEPARATOR = 4;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22; VK_F5 = $24; VK_F9 = $28;
  { commandes }
  cmNew = 100; cmOpen = 101; cmSave = 102; cmSaveAs = 103; cmQuit = 104; cmDemo = 105;
  cmSrcProp = 110; cmSrcAn = 111; cmSrcType = 120;          { + type }
  cmDstProp = 130; cmDstAn = 131; cmDstType = 140;          { + type }
  cmAnalyse = 150; cmMigrate = 151; cmFiles = 152; cmStop = 153; cmAuthors = 154; cmOptions = 155;
  cmRefresh = 160; cmClearLog = 161; cmTags = 162; cmProv = 163;
  cmHelp = 170; cmKinds = 171; cmAbout = 172;
  idOk = 200; idCancel = 201; idType = 202; idHint = 203; idMle = 204;
  idE0 = 210; idChk0 = 230;
  idLbSrc = 400; idLbDst = 401; idLbLog = 402; idBtAn = 410; idBtMig = 411; idBtStop = 412;
  ClrFace = $CCCCCC; ClrNavy = $000080; ClrWhite = $FFFFFF; ClrDark = $404040; ClrGreen = $008000;
  ClrRed = $C00000; ClrGray = $808080; ClrBlack = $000000;
  PanMax = 200;                        { lignes montrees par panneau }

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
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  TxtBuf : Array[0..299] Of Byte;
  ZBuf, ZBuf2 : Array[0..299] Of Byte;
  PaintH, ClW, ClH : LongInt;
  DlgCtl : Array[0..31] Of LongInt;
  NDlgCtl : LongInt;
  InBox : LongInt;
  LbSrc, LbDst, LbLog, BtAn, BtMig, BtStop : LongInt;
  LogShown : LongInt;                  { lignes du journal deja montrees }
  WorkDone, WasBusy : Boolean;
  MigTid : LongInt;
  DlgTypes : Array[0..7] Of LongInt;   { types proposes dans la boite }
  NDlgTypes : LongInt;
  MleBuf : Array[0..16383] Of Byte;
  TickN : LongInt;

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

{ relief : enfonce (Sunk) ou en saillie }
Procedure Frame3D(Hps, X1, Y1, X2, Y2 : LongInt; Sunk : Boolean);
Var A, B : LongInt;
Begin
  If Sunk Then
  Begin
    A := ClrGray; B := ClrWhite;
  End
  Else
  Begin
    A := ClrWhite; B := ClrGray;
  End;
  Bar(Hps, X1, Y1, X2, Y1 + 1, A); Bar(Hps, X1, Y1, X1 + 1, Y2, A);
  Bar(Hps, X1, Y2 - 1, X2, Y2, B); Bar(Hps, X2 - 1, Y1, X2, Y2, B);
End;

Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div 8;
  If N < 4 Then N := 4;
  If Length(S) > N Then S := Copy(S, 1, N - 3) + '...';
  Fit := S;
End;

{ --- disposition --- }
Function PanW : LongInt;
Begin
  PanW := (ClW - 12) Div 2;
End;

Function LbTop : LongInt;
Begin
  LbTop := 80;
End;

Function LbBot : LongInt;
Begin
  LbBot := ClH - 140;
End;

Procedure PlaceKids;
Var Pw : LongInt;
  Procedure At(H, X, YTop, W, Hh : LongInt);
  Begin
    If H <> 0 Then Dummy := WinSetWindowPos(H, 0, X, ClH - YTop - Hh, W, Hh, SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
  End;
Begin
  Pw := PanW;
  At(LbSrc, 4, LbTop, Pw, LbBot - LbTop);
  At(LbDst, 8 + Pw, LbTop, Pw, LbBot - LbTop);
  At(BtAn, 4, ClH - 112, 96, 26);
  At(BtMig, 104, ClH - 112, 96, 26);
  At(BtStop, 204, ClH - 112, 96, 26);
  At(LbLog, 4, ClH - 80, ClW - 8, 56);
End;

Function BrLine(P : PSide) : String;
Var S, T : String; I : LongInt;
Begin
  S := ''; T := '';
  For I := 0 To P^.BrN - 1 Do
    If P^.BrKind[I] = 'T' Then
    Begin
      If Length(T) < 120 Then T := T + ' ' + P^.BrName[I];
    End
    Else If Length(S) < 120 Then S := S + ' ' + P^.BrName[I];
  If S = '' Then S := ' -';
  If T = '' Then T := ' -';
  BrLine := 'Branches :' + S + ' ; '#130'tiquettes :' + T;
End;

Procedure PaintPanel(Hps, X : LongInt; Var E : TEnd; P : PSide; Title : String);
Var Pw : LongInt; S : String;
Begin
  Pw := PanW;
  Bar(Hps, X, 4, X + Pw, 24, ClrNavy);
  Txt(Hps, X + 6, 6, Fit(Title + KindName(E.Kind), Pw - 10), ClrWhite);
  S := E.Url;
  If S = '' Then S := '(aucune : ' + Copy(Title, 1, Length(Title) - 3) + ' -> Propri'#130't'#130's)';
  Txt(Hps, X + 2, 28, Fit('Adresse : ' + S, Pw - 4), ClrBlack);
  S := E.User;
  If S = '' Then S := 'anonyme';
  If E.Pass <> '' Then S := S + ' (mot de passe en m'#130'moire)';
  If (E.Kind = VkCvs) And (E.Module <> '') Then S := S + ' ; module ' + E.Module;
  If (E.Kind = VkSvn) Then
  Begin
    If E.Layout Then S := S + ' ; trunk/branches/tags' Else S := S + ' ; dossier simple';
  End;
  Txt(Hps, X + 2, 44, Fit('Compte : ' + S, Pw - 4), ClrBlack);
  S := P^.Info;
  If S = '' Then S := 'Non analys'#130' (F5 : Analyser)';
  If Copy(S, 1, 6) = 'Erreur' Then Txt(Hps, X + 2, 60, Fit(S, Pw - 4), ClrRed)
  Else Txt(Hps, X + 2, 60, Fit(S, Pw - 4), ClrNavy);
  Txt(Hps, X + 2, LbBot + 4, Fit(BrLine(P), Pw - 4), ClrDark);
End;

Procedure PaintMain(H : LongInt);
Var Hps, Pw, X1, X2, Y, F : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  PaintH := Rc[3];
  Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
  Pw := PanW;
  PaintPanel(Hps, 4, Src, SSide, 'Source : ');
  PaintPanel(Hps, 8 + Pw, Dst, DSide, 'Destination : ');
  { avancement }
  X1 := 306; X2 := ClW - 4; Y := ClH - 112;
  Frame3D(Hps, X1, Y, X2, Y + 26, True);
  Bar(Hps, X1 + 1, Y + 1, X2 - 1, Y + 25, ClrWhite);
  F := 0;
  If MigBusy And (ProgMax > 0) Then
  Begin
    F := ((X2 - X1 - 2) * MinI(ProgCur, ProgMax)) Div ProgMax;
    If (ProgCur > 0) And (F < 1) Then F := 1;
    Bar(Hps, X1 + 1, Y + 1, X1 + 1 + F, Y + 25, ClrNavy);
  End;
  If MigBusy Then S := ProgText
  Else If MigResult <> '' Then S := MigResult
  Else S := 'Pr'#136't';
  If (ProgMax > 0) And MigBusy Then
    S := IStr((100 * MinI(ProgCur, ProgMax)) Div ProgMax) + ' % - ' + S;
  If (ProgMax > 0) And MigBusy And (F > (X2 - X1) Div 2) Then Txt(Hps, X1 + 6, Y + 5, Fit(S, X2 - X1 - 10), ClrWhite)
  Else Txt(Hps, X1 + 6, Y + 5, Fit(S, X2 - X1 - 10), ClrBlack);
  { barre d'etat }
  Frame3D(Hps, 2, ClH - 21, ClW - 2, ClH - 1, True);
  If MigBusy Then S := 'Travail en cours... (Migration -> Arr'#136'ter pour interrompre)'
  Else If ProjFile <> '' Then S := 'Projet : ' + ProjFile
  Else S := 'Projet sans nom';
  S := S + '   |   travail : ' + WorkDir;
  If OptFilesOnly Then S := S + '   |   fichiers seulement';
  Txt(Hps, 8, ClH - 19, Fit(S, ClW - 16), ClrBlack);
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

Function SrcKindOk(K : LongInt) : Boolean;
Begin
  SrcKindOk := (K >= VkGitHub) And (K <= VkLast);
End;

Function DstKindOk(K : LongInt) : Boolean;
Begin
  DstKindOk := (K = VkGit) Or (K = VkSvn) Or (K = VkOs2Git);
End;

Procedure MenuState;
Var K : LongInt;
Begin
  If MenuH = 0 Then Exit;
  For K := VkGitHub To VkLast Do MAttr(cmSrcType + K, MIA_CHECKED, Src.Kind = K);
  For K := VkGitHub To VkLast Do
    If DstKindOk(K) Then MAttr(cmDstType + K, MIA_CHECKED, Dst.Kind = K);
  MAttr(cmAnalyse, MIA_DISABLED, MigBusy);
  MAttr(cmMigrate, MIA_DISABLED, MigBusy);
  MAttr(cmFiles, MIA_DISABLED, MigBusy);
  MAttr(cmSrcAn, MIA_DISABLED, MigBusy);
  MAttr(cmDemo, MIA_DISABLED, MigBusy);
  MAttr(cmDstAn, MIA_DISABLED, MigBusy);
  MAttr(cmStop, MIA_DISABLED, Not MigBusy);
  MAttr(cmTags, MIA_CHECKED, OptTags);
  MAttr(cmProv, MIA_CHECKED, OptProv);
  If BtAn <> 0 Then
  Begin
    Dummy := WinEnableWindow(BtAn, Ord(Not MigBusy));
    Dummy := WinEnableWindow(BtMig, Ord(Not MigBusy));
    Dummy := WinEnableWindow(BtStop, Ord(MigBusy));
  End;
End;

{ --- listes --- }
Procedure LbAdd(Lb : LongInt; S : String);
Begin
  Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(S));
End;

Procedure FillSide(Lb : LongInt; P : PSide);
Var I, K : LongInt; S, W, Dt : String;
Begin
  Dummy := WinSendMsg(Lb, LM_DELETEALL, 0, 0);
  For I := 0 To MinI(P^.N, PanMax) - 1 Do
  Begin
    { panneau de 38 colonnes : identifiant, date jj/mm/aa, prenom, message
      (Entree sur une ligne : la revision en entier) }
    W := P^.Who[I];
    K := Pos(' ', W);
    If K > 1 Then W := Copy(W, 1, K - 1);
    K := Pos('@', W);
    If K > 1 Then W := Copy(W, 1, K - 1);
    If Length(W) > 8 Then W := Copy(W, 1, 8);
    Dt := DateShort(P^.When[I], 0);
    Dt := Copy(Dt, 9, 2) + '/' + Copy(Dt, 6, 2) + '/' + Copy(Dt, 3, 2);
    S := P^.Id[I] + ' ' + Dt + ' ' + W + ' ' + P^.Subj[I];
    LbAdd(Lb, S);
  End;
  If P^.RevN > MinI(P^.N, PanMax) Then
    LbAdd(Lb, '... ' + IStr(P^.RevN - MinI(P^.N, PanMax)) + ' r'#130'vision(s) plus ancienne(s)');
End;

{ ligne du journal coupee aux mots pour la largeur de la liste }
Procedure LogLine(S : String);
Var W, K : LongInt;
Begin
  { un element de liste de PMWIN garde 63 caracteres au plus }
  W := MinI((ClW - 40) Div 8, 62);
  If W < 30 Then W := 30;
  While Length(S) > W Do
  Begin
    K := W;
    While (K > W Div 2) And (S[K] <> ' ') Do Dec(K);
    If K <= W Div 2 Then K := W;
    LbAdd(LbLog, Copy(S, 1, K));
    S := '   ' + Copy(S, K + 1, 255);
  End;
  LbAdd(LbLog, S);
End;

Procedure LogPump;
Var N, I, C : LongInt;
Begin
  If LbLog = 0 Then Exit;
  If LogShown = LogSeq Then Exit;
  If LogSeq - LogShown > 64 Then LogShown := LogSeq - 64;
  While LogShown < LogSeq Do
  Begin
    LogLine(LogRing[LogShown And 63]);
    Inc(LogShown);
  End;
  C := WinSendMsg(LbLog, LM_QUERYITEMCOUNT, 0, 0);
  N := C;
  { PMWIN n'a que 1024 elements de liste pour tout le bureau : le
    journal en garde 80, chaque panneau 200 }
  While N > 80 Do
  Begin
    Dummy := WinSendMsg(LbLog, LM_DELETEITEM, 0, 0);
    Dec(N);
  End;
  I := N - 3;
  If I < 0 Then I := 0;
  Dummy := WinSendMsg(LbLog, LM_SETTOPINDEX, I, 0);
End;

{ --- travail (fil separe) --- }
Var
  WorkKind : LongInt;

Function MigThread(P : LongInt) : LongInt;
Begin
  MigThread := 0;
  BigLock;
  InWorker := True;
  Case WorkKind Of
    1 :
      Begin
        Dummy := Ord(AnalyseSrc);
        If Not MigStop Then Dummy := Ord(AnalyseDst);
      End;
    2 : If DoMigrate(False) Then Dummy := Ord(AnalyseDst);
    3 : If DoMigrate(True) Then Dummy := Ord(AnalyseDst);
    4 : Dummy := Ord(AnalyseSrc);
    5 : Dummy := Ord(AnalyseDst);
    6 :
      If MakeDemo(DemoDir) Then
      Begin
        Src.Kind := VkGit; Src.Url := DemoDir; Src.Branch := '';
        SrcCache := '';
        If Trim(Dst.Url) = '' Then
        Begin
          Dst.Kind := VkGit; Dst.Url := ParentOf(WorkDir) + '\COPIE';
        End;
        Dummy := Ord(AnalyseSrc);
        If Not MigStop Then Dummy := Ord(AnalyseDst);
      End;
  End;
  If WorkKind = 6 Then
  Begin
    If SSide^.Ok Then MigResult := 'D'#130'p'#147't de d'#130'monstration pr'#136't : Migration -> Migrer (F9).'
    Else MigResult := 'D'#130'p'#147't de d'#130'monstration non cr'#130#130'.';
  End
  Else If (WorkKind = 1) Or (WorkKind >= 4) Then
  Begin
    If MigStop Then MigResult := 'Analyse arr'#136't'#130'e.'
    Else MigResult := 'Analyse termin'#130'e.';
  End;
  InWorker := False;
  MigBusy := False;
  WorkDone := True;
  BigUnlock;
  Dummy := WinPostMsg(MainCl, WM_TIMER, 2, 0);
End;

Procedure StartWork(K : LongInt);
Begin
  If MigBusy Then Exit;
  If (K = 2) Or (K = 3) Then
  Begin
    If Not SrcKindOk(Src.Kind) Or (Trim(Src.Url) = '') Then
    Begin
      Dummy := Ask('Choisissez d''abord la source : menu Source -> Propri'#130't'#130's.', 'Migration de VCS',
        MB_OK Or MB_ICONWARNING);
      Exit;
    End;
    If Not DstKindOk(Dst.Kind) Or (Trim(Dst.Url) = '') Then
    Begin
      Dummy := Ask('Choisissez d''abord la destination : menu Destination -> Propri'#130't'#130's.',
        'Migration de VCS', MB_OK Or MB_ICONWARNING);
      Exit;
    End;
    If K = 2 Then
    Begin
      If Ask('Migrer les fichiers et tout l''historique de ' + KindName(Src.Kind) + ' vers ' + KindName(Dst.Kind) +
        ' ?'#10#10 + Fit(Src.Url, 400) + #10'-> ' + Fit(Dst.Url, 400), 'Migrer', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
    End
    Else If Ask('Migrer seulement les fichiers (dernier '#130'tat, sans l''historique) ?', 'Migrer les fichiers',
      MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  End;
  MigStop := False;
  MigBusy := True;
  WorkDone := False;
  MigResult := '';
  ProgCur := 0; ProgMax := 0;
  If K >= 2 Then ProgText := 'Migration...' Else ProgText := 'Analyse...';
  If K = 4 Then ProgText := 'Analyse de la source...';
  If K = 5 Then ProgText := 'Analyse de la destination...';
  If K = 6 Then ProgText := 'Cr'#130'ation du d'#130'p'#147't de d'#130'monstration...';
  WorkKind := K;
  If DosCreateThread(LongInt(@MigTid), LongInt(@MigThread), K, 0, 262144) <> 0 Then
  Begin
    MigBusy := False;
    MigResult := 'Impossible de cr'#130'er le fil de travail.';
  End;
  MenuState;
  Dummy := WinInvalidateRect(MainCl, 0, 0);
End;

{ --- boites --- }
Function Ctl(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - YTop - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (NDlgCtl < 32) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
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
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('VcsMigDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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

Procedure Buttons(X, Y : LongInt);
Begin
  Dummy := Ctl(WC_BUTTON, 'OK', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, X, Y, 90, 26, idOk);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, X + 98, Y, 90, 26, idCancel);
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

{ aide sur la forme de l'adresse selon le type }
Function KindHint(K : LongInt; IsDst : Boolean) : String;
Begin
  Case K Of
    VkGitHub : KindHint := 'proprietaire/depot ou https://github.com/... ; jeton (GITHUB_TOKEN) pour un d'#130'p'#147't priv'#130;
    VkGitLab : KindHint := 'groupe/depot ou https://gitlab.com/... ; jeton (GITLAB_TOKEN) pour un d'#130'p'#147't priv'#130;
    VkOs2Git :
      If IsDst Then KindHint := 'nom (C:\GIT\nom.git sur cet ordinateur) ou http://hote:8080/nom (compte du serveur)'
      Else KindHint := 'nom (C:\GIT\nom.git) ou http://hote:8080/nom ou git://hote/nom.git';
    VkGit :
      If IsDst Then KindHint := 'dossier (C:\DEPOT, cr'#130#130' au besoin) ou http(s):// ou git:// (envoi)'
      Else KindHint := 'dossier du d'#130'p'#147't (C:\DEPOT) ou http(s)://... ou git://...';
    VkSvn : KindHint := 'svn://hote/depot[/dossier] ; trunk/branches/tags si la disposition standard est coch'#130'e';
    VkHg : KindHint := 'dossier du d'#130'p'#147't Mercurial (qui contient .hg), revlog v1 zlib ou zstd';
    VkCvs : KindHint := 'dossier du d'#130'p'#147't CVS (qui contient CVSROOT) et le module, ou le dossier du module';
  Else
    KindHint := '';
  End;
End;

{ 1 : source ; 2 : destination }
Procedure OpenEnd(IsDst : Boolean);
Var E : TEnd; K, Sel, Lb, Y : LongInt;
Begin
  If MigBusy Then Exit;
  If IsDst Then
  Begin
    E := Dst;
    DlgOpen(2, 'Destination de la migration', 470, 330);
  End
  Else
  Begin
    E := Src;
    DlgOpen(1, 'Source de la migration', 470, 356);
  End;
  If DlgFr = 0 Then Exit;
  Lbl('Type de d'#130'p'#147't :', 12, 10, 150);
  Lb := Ctl(WC_LISTBOX, '', WS_TABSTOP, 170, 10, 286, 82, idType);
  NDlgTypes := 0; Sel := 0;
  For K := VkGitHub To VkLast Do
    If (IsDst And DstKindOk(K)) Or (Not IsDst And SrcKindOk(K)) Then
    Begin
      DlgTypes[NDlgTypes] := K;
      Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(KindName(K)));
      If K = E.Kind Then Sel := NDlgTypes;
      Inc(NDlgTypes);
    End;
  Dummy := WinSendMsg(Lb, LM_SELECTITEM, Sel, 1);
  Lbl('Adresse :', 12, 100, 150);
  Dummy := Entry(idE0, E.Url, 170, 100, 286, 0);
  GrayBg(Ctl(WC_STATIC, KindHint(E.Kind, IsDst), SS_TEXT Or DT_WORDBREAK, 12, 126, 446, 34, idHint));
  Lbl('Utilisateur :', 12, 164, 158);
  Dummy := Entry(idE0 + 1, E.User, 170, 164, 286, 0);
  Lbl('Mot de passe :', 12, 190, 158);
  Dummy := Entry(idE0 + 2, E.Pass, 170, 190, 286, ES_UNREADABLE);
  Y := 216;
  If Not IsDst Then
  Begin
    Lbl('Branches git :', 12, Y, 158);
    Dummy := Entry(idE0 + 3, E.Branch, 170, Y, 286, 0);
    Lbl('Module CVS :', 12, Y + 26, 158);
    Dummy := Entry(idE0 + 4, E.Module, 170, Y + 26, 286, 0);
    Y := Y + 52;
    Dummy := CheckBox(idChk0, 'SVN : disposition standard (trunk, branches, tags)', E.Layout, 12, Y);
    Y := Y + 26;
  End
  Else
  Begin
    Dummy := CheckBox(idChk0, 'SVN : disposition standard (trunk, branches, tags)', E.Layout, 12, Y);
    Dummy := CheckBox(idChk0 + 1, 'Git : d'#130'p'#147't nu (sans copie de travail)', E.Bare, 12, Y + 24);
    Y := Y + 50;
  End;
  Lbl('Mot de passe ou jeton : en m'#130'moire seulement.', 12, Y, 446);
  Buttons(12, DlgH - 34);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Function DlgSelType : LongInt;
Var I : LongInt;
Begin
  I := WinSendMsg(WinWindowFromID(DlgCl, idType), LM_QUERYSELECTION, -1, 0);
  If (I >= 0) And (I < NDlgTypes) Then DlgSelType := DlgTypes[I] Else DlgSelType := VkNone;
End;

Procedure EndOk;
Var E : TEnd; IsDst : Boolean;
Begin
  IsDst := DlgKind = 2;
  If IsDst Then E := Dst Else E := Src;
  E.Kind := DlgSelType;
  E.Url := Trim(CtlText(idE0));
  E.User := Trim(CtlText(idE0 + 1));
  E.Pass := CtlText(idE0 + 2);
  E.Layout := Checked(idChk0);
  If IsDst Then E.Bare := Checked(idChk0 + 1)
  Else
  Begin
    E.Branch := Trim(CtlText(idE0 + 3));
    E.Module := Trim(CtlText(idE0 + 4));
  End;
  If E.Kind = VkNone Then
  Begin
    Dummy := Ask('Choisissez un type de d'#130'p'#147't.', 'Migration de VCS', MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If IsDst Then
  Begin
    Dst := E;
    SideClear(DSide, 'Destination');
    Dummy := WinSendMsg(LbDst, LM_DELETEALL, 0, 0);
  End
  Else
  Begin
    Src := E;
    SideClear(SSide, 'Source');
    SrcCache := '';
    Dummy := WinSendMsg(LbSrc, LM_DELETEALL, 0, 0);
  End;
  DlgClose;
End;

{ 3 : options }
Procedure OpenOptions;
Begin
  If MigBusy Then Exit;
  DlgOpen(3, 'Options de la migration', 470, 300);
  If DlgFr = 0 Then Exit;
  Dummy := CheckBox(idChk0, 'Migrer les '#130'tiquettes (tags)', OptTags, 12, 10);
  Dummy := CheckBox(idChk0 + 1, 'Noter la r'#130'vision d''origine dans chaque message', OptProv, 12, 36);
  Dummy := CheckBox(idChk0 + 2, 'SVN : auteur et date d''origine dans les messages', OptOrigMsg, 12, 62);
  Dummy := CheckBox(idChk0 + 3, 'Envoi git : remplacer les branches distantes', OptForce, 12, 88);
  Dummy := CheckBox(idChk0 + 4, 'Fichiers seulement (sans l''historique)', OptFilesOnly, 12, 114);
  Lbl('Branche principale :', 12, 146, 170);
  Dummy := Entry(idE0, OptMainBr, 190, 146, 266, 0);
  Lbl('R'#130'visions au plus (0 : toutes) :', 12, 172, 178);
  Dummy := Entry(idE0 + 1, IStr(OptMaxRev), 190, 172, 266, 0);
  Lbl('Dossier de travail :', 12, 198, 170);
  Dummy := Entry(idE0 + 2, WorkDir, 190, 198, 266, 0);
  Buttons(12, DlgH - 34);
End;

Procedure OptionsOk;
Var S : String;
Begin
  OptTags := Checked(idChk0);
  OptProv := Checked(idChk0 + 1);
  OptOrigMsg := Checked(idChk0 + 2);
  OptForce := Checked(idChk0 + 3);
  OptFilesOnly := Checked(idChk0 + 4);
  S := Trim(CtlText(idE0));
  If S <> '' Then OptMainBr := Copy(RefSafe(S), 1, 60);
  OptMaxRev := SVal(Trim(CtlText(idE0 + 1)), 0);
  If OptMaxRev < 0 Then OptMaxRev := 0;
  S := Trim(CtlText(idE0 + 2));
  If S <> '' Then WorkDir := DirOf(S);
  DlgClose;
End;

{ 4 : correspondance des auteurs (MLE) }
Procedure OpenAuthors;
Var B : TBuf; I, J, H : LongInt; Found : Boolean;
Begin
  If MigBusy Then Exit;
  DlgOpen(4, 'Correspondance des auteurs', 500, 330);
  If DlgFr = 0 Then Exit;
  Lbl('Une ligne par auteur : cl'#130' = Nom <courriel>', 12, 8, 476);
  Lbl('(cl'#130' : identifiant SVN/CVS, nom ou courriel Git/Mercurial)', 12, 30, 476);
  H := Ctl(WC_MLE, '', MLS_BORDER Or MLS_VSCROLL Or WS_TABSTOP, 12, 56, 476, 226, idMle);
  Dummy := WinSendMsg(H, MLM_SETTEXTLIMIT, SizeOf(MleBuf) - 1, 0);
  BufInit(B);
  For I := 0 To AMap^.N - 1 Do
    If B.N < SizeOf(MleBuf) - 200 Then
      BufStr(B, U8ToCp(AMap^.Key[I] + ' = ' + AMap^.Nm[I] + ' <' + AMap^.Ml[I] + '>') + #10);
  { auteurs vus dans la source (migration ou analyse), pas encore
    associes ; les cles sont gardees en UTF-8, la boite est en page 850 }
  For I := 0 To SSide^.N - 1 Do
    If SSide^.Who[I] <> '' Then AuthAdd(ASeen, CpToU8(SSide^.Who[I]), '', '');
  For I := 0 To ASeen^.N - 1 Do
  Begin
    Found := False;
    For J := 0 To AMap^.N - 1 Do If AMap^.Key[J] = ASeen^.Key[I] Then Found := True;
    If Not Found And (B.N < SizeOf(MleBuf) - 200) Then BufStr(B, U8ToCp(ASeen^.Key[I]) + ' = '#10);
  End;
  { sans saut de ligne final : Fin (End) mene au bout de la derniere
    ligne, la ou l'on complete le dernier auteur }
  If (B.N > 0) And (B.P^[B.N - 1] = 10) Then Dec(B.N);
  BufByte(B, 0);
  Move(B.P^[0], MleBuf[0], MinI(B.N, SizeOf(MleBuf)));
  MleBuf[SizeOf(MleBuf) - 1] := 0;
  BufFree(B);
  Dummy := WinSetWindowText(H, LongInt(@MleBuf));
  Buttons(12, DlgH - 34);
  Dummy := WinSetFocus(HWND_DESKTOP, H);
End;

Procedure AuthorsOk;
Var H, I, St : LongInt; S : String;
Begin
  H := WinWindowFromID(DlgCl, idMle);
  FillChar(MleBuf, SizeOf(MleBuf), 0);
  Dummy := WinQueryWindowText(H, SizeOf(MleBuf) - 1, LongInt(@MleBuf));
  AMap^.N := 0;
  St := 0;
  For I := 0 To SizeOf(MleBuf) - 1 Do
  Begin
    If (MleBuf[I] = 10) Or (MleBuf[I] = 13) Or (MleBuf[I] = 0) Then
    Begin
      If I > St Then
      Begin
        S[0] := Chr(MinI(I - St, 255));
        Move(MleBuf[St], S[1], Length(S));
        Dummy := Ord(AuthLine(AMap, CpToU8(S)));
      End;
      St := I + 1;
      If MleBuf[I] = 0 Then Break;
    End;
  End;
  LogMsg('Correspondance des auteurs : ' + IStr(AMap^.N) + ' entr'#130'e(s).');
  DlgClose;
End;

{ 5 : ouvrir ; 6 : enregistrer sous }
Procedure OpenFileBox(K : LongInt);
Var S : String;
Begin
  If MigBusy Then Exit;
  If K = 5 Then DlgOpen(5, 'Ouvrir un projet de migration', 470, 120)
  Else DlgOpen(6, 'Enregistrer le projet de migration', 470, 120);
  If DlgFr = 0 Then Exit;
  Lbl('Fichier du projet (.VCM) :', 12, 12, 446);
  S := ProjFile;
  If S = '' Then S := ParentOf(WorkDir) + '\PROJET.VCM';
  Dummy := Entry(idE0, S, 12, 38, 446, 0);
  Buttons(12, DlgH - 34);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(DlgCl, idE0));
End;

Procedure FileBoxOk;
Var S : String; K : LongInt;
Begin
  S := Trim(CtlText(idE0));
  If S = '' Then Exit;
  If Pos('.', BaseName(S)) = 0 Then S := S + '.VCM';
  K := DlgKind;
  DlgClose;
  If K = 5 Then
  Begin
    If ProjLoad(S) Then
    Begin
      ProjFile := S;
      SideClear(SSide, 'Source'); SideClear(DSide, 'Destination');
      SrcCache := '';
      Dummy := WinSendMsg(LbSrc, LM_DELETEALL, 0, 0);
      Dummy := WinSendMsg(LbDst, LM_DELETEALL, 0, 0);
      LogMsg('Projet ouvert : ' + S);
    End
    Else Dummy := Ask('Projet illisible : ' + S, 'Ouvrir', MB_OK Or MB_ICONERROR);
  End
  Else
  Begin
    MkDirs(ParentOf(S));
    If ProjSave(S) Then
    Begin
      ProjFile := S;
      LogMsg('Projet enregistr'#130' : ' + S + ' (sans mot de passe)');
    End
    Else Dummy := Ask('Impossible d'''#130'crire ' + S, 'Enregistrer', MB_OK Or MB_ICONERROR);
  End;
  Dummy := WinSetWindowText(MainFr, Z('Migration de VCS - ' + BaseName(ProjFile)));
End;

{ --- aide --- }
Var
  HelpBuf : Array[0..2047] Of Byte;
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

Procedure Help;
Begin
  HelpLen := 0;
  HelpAdd('Migration de VCS copie un d'#130'p'#147't (fichiers et historique) d''un gestionnaire de versions vers ');
  HelpAdd('un autre.'#10#10'1. Source -> Propri'#130't'#130's : type et adresse du d'#130'p'#147't d''origine (panneau de ');
  HelpAdd('gauche).'#10'2. Destination -> Propri'#130't'#130's : Git, SVN ou serveur Git d''OS2-Zero (panneau de ');
  HelpAdd('droite).'#10'3. Migration -> Analyser (F5) : lit les deux d'#130'p'#147'ts ; les panneaux montrent ');
  HelpAdd('l''historique, les branches et les '#130'tiquettes.'#10'4. Migration -> Correspondance des auteurs : ');
  HelpAdd('identifiants SVN ou CVS -> Nom <courriel>.'#10'5. Migration -> Migrer (F9) : chaque r'#130'vision ');
  HelpAdd('est rejou'#130'e dans la destination (auteur, date, message) ; Migrer les fichiers seulement : un ');
  HelpAdd('seul commit, le dernier '#130'tat.'#10#10'Le travail se fait dans un fil s'#130'par'#130' : le bureau ');
  HelpAdd('reste libre ; Migration -> Arr'#136'ter l''interrompt. Le journal est aussi '#130'crit dans ');
  HelpAdd('VCSMIG.LOG (C:\VCSMIG, ou D:\VCSMIG sur le CD en direct). Les mots de passe et jetons restent en m'#130'moire et ne sont jamais ');
  HelpAdd('enregistr'#130's dans le projet (.VCM).'#10#10'Sans fen'#136'tre : VCSMIG /SRC:type:adresse ');
  HelpAdd('/DST:type:adresse (VCSMIG /? pour les options).');
  HelpShow('Migration de VCS - Sommaire');
End;

Procedure HelpKinds;
Begin
  HelpLen := 0;
  HelpAdd('Sources :'#10'- GitHub, GitLab : smart HTTP (https), jeton pour un d'#130'p'#147't priv'#130'.'#10);
  HelpAdd('- Serveur Git d''OS2-Zero (GITSRV) : dossier C:\GIT\nom.git, http://hote:8080/nom ou git://.'#10);
  HelpAdd('- Git : dossier local, http(s):// ou git://.'#10'- SVN : svn:// (svnserve), r'#130'vision par ');
  HelpAdd('r'#130'vision ; trunk -> branche principale, branches/X -> branches, tags/X -> '#130'tiquettes.'#10);
  HelpAdd('- Mercurial : dossier local (.hg), revlog v1, zlib ou zstd ; branches nomm'#130'es, signets, .hgtags.'#10);
  HelpAdd('- CVS : d'#130'p'#147't local (fichiers ,v) ; tronc et branche du fournisseur, modifications ');
  HelpAdd('reconstitu'#130'es (commitid, sinon m'#136'me auteur et message a moins de 5 minutes), ');
  HelpAdd(#130'tiquettes du tronc.'#10#10'Destinations :'#10'- Git : dossier (cr'#130#130' au besoin, ');
  HelpAdd('avec la copie de travail) ou envoi (push) par http(s):// ou git://.'#10'- Serveur Git d''OS2-Zero : ');
  HelpAdd('nom (C:\GIT\nom.git) ou http://hote:8080/nom (d'#130'p'#147't cr'#130#130' dans GITSRV, compte exig'#130').'#10);
  HelpAdd('- SVN : svn:// ; un commit par r'#130'vision ; auteur et date conserv'#130's si le serveur a un ');
  HelpAdd('crochet pre-revprop-change, sinon '#130'crits dans le message.'#10#10'Les d'#130'p'#147'ts CVS et ');
  HelpAdd('Mercurial peuvent aussi '#136'tre cr'#130#130's avec les commandes cvs et hg d''OS2-Zero.');
  HelpShow('Types de d'#130'p'#147'ts');
End;

{ --- touches dans les boites --- }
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
  Else If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And (DlgKind <> 4) Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idOk, 0)
  Else If Vk = VK_ESC Then Dummy := WinPostMsg(DlgCl, WM_COMMAND, idCancel, 0);
End;

Function DlgProcI(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProcI := 0;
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
      If ((Mp1 And $FFFF) = idType) And (((Mp1 Shr 16) And $FFFF) = LN_SELECT) Then
      Begin
        K := DlgSelType;
        If K <> VkNone Then SetCtl(idHint, KindHint(K, DlgKind = 2));
      End;
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idOk :
          Case DlgKind Of
            1, 2 : EndOk;
            3 : OptionsOk;
            4 : AuthorsOk;
            5, 6 : FileBoxOk;
          End;
        idCancel : DlgClose;
      End;
    WM_CLOSE : DlgClose;
  Else
    DlgProcI := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  BigLock;
  DlgProc := DlgProcI(H, Msg, Mp1, Mp2);
  BigUnlock;
End;

{ --- fenetre principale --- }
Procedure NewProject;
Begin
  If MigBusy Then Exit;
  DefaultsAll;
  ProjFile := '';
  SrcCache := '';
  SideClear(SSide, 'Source'); SideClear(DSide, 'Destination');
  MigResult := ''; StatRevs := 0; StatFiles := 0;
  Dummy := WinSendMsg(LbSrc, LM_DELETEALL, 0, 0);
  Dummy := WinSendMsg(LbDst, LM_DELETEALL, 0, 0);
  Dummy := WinSetWindowText(MainFr, Z('Migration de VCS'));
End;

Procedure ShowRev(Lb : LongInt; P : PSide);
Var I : LongInt;
Begin
  I := WinSendMsg(Lb, LM_QUERYSELECTION, -1, 0);
  If (I < 0) Or (I >= MinI(P^.N, PanMax)) Then Exit;
  HelpLen := 0;
  HelpAdd('R'#130'vision : ' + P^.Id[I] + #10'Auteur : ' + P^.Who[I] + #10'Date : ' + DateShort(P^.When[I], 0) +
    ' (UTC)'#10#10 + P^.Subj[I]);
  HelpShow('R'#130'vision');
End;

Function MainProcI(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fs, Vk, C, K : LongInt;
Begin
  MainProcI := 0;
  Case Msg Of
    WM_PAINT : PaintMain(H);
    WM_TIMER :
      If (DlgFr = 0) And (InBox = 0) Then
      Begin
        Inc(TickN);
        LogPump;
        If WorkDone Then
        Begin
          WorkDone := False;
          FillSide(LbSrc, SSide);
          FillSide(LbDst, DSide);
        End;
        If MigBusy Or WasBusy Or ((Mp1 And $FFFF) = 2) Then
        Begin
          MenuState;
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
        WasBusy := MigBusy;
      End;
    WM_SIZE :
      Begin
        ClW := Mp2 And $FFFF; ClH := (Mp2 Shr 16) And $FFFF;
        PlaceKids;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CONTROL :
      Begin
        C := Mp1 And $FFFF;
        If ((Mp1 Shr 16) And $FFFF) = LN_ENTER Then
        Begin
          If C = idLbSrc Then ShowRev(LbSrc, SSide);
          If C = idLbDst Then ShowRev(LbDst, DSide);
        End;
      End;
    WM_CHAR :
      Begin
        Fs := Mp1 And $FFFF; Vk := (Mp2 Shr 16) And $FFFF;
        If ((Fs And KC_KEYUP) = 0) And ((Fs And KC_VIRTUALKEY) <> 0) Then
        Begin
          If Vk = VK_F3 Then Dummy := WinPostMsg(H, WM_CLOSE, 0, 0);
          If Vk = VK_F1 Then Help;
          If Vk = VK_F5 Then StartWork(1);
          If Vk = VK_F9 Then StartWork(2);
        End;
      End;
    WM_COMMAND :
      Begin
        C := Mp1 And $FFFF;
        Case C Of
          cmNew : NewProject;
          cmOpen : OpenFileBox(5);
          cmSave :
            If ProjFile = '' Then OpenFileBox(6)
            Else If ProjSave(ProjFile) Then LogMsg('Projet enregistr'#130' : ' + ProjFile + ' (sans mot de passe)');
          cmSaveAs : OpenFileBox(6);
          cmDemo : StartWork(6);
          cmQuit : Dummy := WinPostMsg(H, WM_CLOSE, 0, 0);
          cmSrcProp : OpenEnd(False);
          cmDstProp : OpenEnd(True);
          cmSrcAn : StartWork(4);
          cmDstAn : StartWork(5);
          cmAnalyse, idBtAn : StartWork(1);
          cmMigrate, idBtMig : If OptFilesOnly Then StartWork(3) Else StartWork(2);
          cmFiles : StartWork(3);
          cmStop, idBtStop :
            If MigBusy Then
            Begin
              MigStop := True;
              LogMsg('Arr'#136't demand'#130'...');
            End;
          cmAuthors : OpenAuthors;
          cmOptions : OpenOptions;
          cmTags : OptTags := Not OptTags;
          cmProv : OptProv := Not OptProv;
          cmRefresh :
            Begin
              FillSide(LbSrc, SSide);
              FillSide(LbDst, DSide);
            End;
          cmClearLog :
            Begin
              Dummy := WinSendMsg(LbLog, LM_DELETEALL, 0, 0);
              LogShown := LogSeq;
            End;
          cmHelp : Help;
          cmKinds : HelpKinds;
          cmAbout :
            Dummy := Ask('Migration de VCS, version ' + AppVer + ' (OS2-Zero).'#10#10 +
              'GitHub, GitLab, serveur Git d''OS2-Zero, Git, SVN, Mercurial et CVS vers Git, SVN ou le serveur ' +
              'Git d''OS2-Zero, fichiers et historique.'#10'Git (zlib, SHA-1, packs), svn://, revlog (zstd), RCS : ' +
              #130'crit en Pascal (OS2PC).', 'A propos', MB_OK Or MB_ICONINFO);
        Else
          If (C > cmSrcType) And (C <= cmSrcType + VkLast) And Not MigBusy Then
          Begin
            Src.Kind := C - cmSrcType;
            SideClear(SSide, 'Source');
            SrcCache := '';
            Dummy := WinSendMsg(LbSrc, LM_DELETEALL, 0, 0);
            OpenEnd(False);
          End
          Else If (C > cmDstType) And (C <= cmDstType + VkLast) And Not MigBusy Then
          Begin
            K := C - cmDstType;
            If DstKindOk(K) Then
            Begin
              Dst.Kind := K;
              SideClear(DSide, 'Destination');
              Dummy := WinSendMsg(LbDst, LM_DELETEALL, 0, 0);
              OpenEnd(True);
            End;
          End;
        End;
        MenuState;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_CLOSE :
      Begin
        If MigBusy Then
        Begin
          If Ask('Une migration est en cours. L''arr'#136'ter et quitter ?', 'Migration de VCS',
                 MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
          MigStop := True;
          K := PTicks;
          While MigBusy And (PTicks - K < 10000) Do
          Begin
            BigUnlock;
            PSleep(50);
            BigLock;
          End;
        End;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProcI := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  BigLock;
  MainProc := MainProcI(H, Msg, Mp1, Mp2);
  BigUnlock;
End;

Procedure RunWindow;
Var Fl, CX, CY, W, H, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  InBox := 0;
  If DosCreateMutexSem(0, LongInt(@LockSem), 0, 0) = 0 Then LockOn := True;
  MkDirs(ParentOf(WorkDir));
  If LogFile = '' Then LogFile := ParentOf(WorkDir) + '\VCSMIG.LOG';
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('VcsMigMain'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VcsMigDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_SIZEBORDER Or FCF_TASKLIST;
  MainCl := 0; DlgFr := 0; TickN := 0; LbSrc := 0; LbDst := 0; LbLog := 0; BtAn := 0; BtMig := 0; BtStop := 0;
  LogShown := 0; WorkDone := False; WasBusy := False;
  BigLock;
  If ProjFile <> '' Then
    MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('VcsMigMain'),
                                 Z2('Migration de VCS - ' + BaseName(ProjFile)), 0, 0, 0, LongInt(@MainCl))
  Else
    MainFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('VcsMigMain'),
                                 Z2('Migration de VCS'), 0, 0, 0, LongInt(@MainCl));
  If MainFr = 0 Then
  Begin
    BigUnlock;
    Exit;
  End;
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmNew, '~Nouveau projet de migration');
  MAdd(cmOpen, '~Ouvrir le projet...');
  MAdd(cmSave, '~Enregistrer le projet');
  MAdd(cmSaveAs, 'Enregistrer ~sous...');
  MAdd(0, '');
  MAdd(cmDemo, '~Cr'#130'er le d'#130'p'#147't de d'#130'monstration');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Source');
  MAdd(cmSrcProp, '~Propri'#130't'#130's...');
  MAdd(0, '');
  For K := VkGitHub To VkLast Do MAdd(cmSrcType + K, KindName(K));
  MAdd(0, '');
  MAdd(cmSrcAn, '~Analyser la source');
  MSubEnd;
  MSubBegin(302, '~Destination');
  MAdd(cmDstProp, '~Propri'#130't'#130's...');
  MAdd(0, '');
  MAdd(cmDstType + VkGit, 'Git');
  MAdd(cmDstType + VkSvn, 'SVN (Subversion)');
  MAdd(cmDstType + VkOs2Git, 'Serveur Git d''OS2-Zero');
  MAdd(0, '');
  MAdd(cmDstAn, '~Analyser la destination');
  MSubEnd;
  MSubBegin(303, '~Migration');
  MAdd(cmAnalyse, '~Analyser'#9'F5');
  MAdd(cmMigrate, '~Migrer'#9'F9');
  MAdd(cmFiles, 'Migrer les ~fichiers seulement');
  MAdd(cmStop, 'A~rr'#136'ter');
  MAdd(0, '');
  MAdd(cmAuthors, '~Correspondance des auteurs...');
  MAdd(cmTags, 'Migrer les '#130'~tiquettes');
  MAdd(cmProv, 'R'#130'vision d''~origine dans les messages');
  MAdd(cmOptions, 'O~ptions...');
  MSubEnd;
  MSubBegin(304, '~Affichage');
  MAdd(cmRefresh, '~Rafra'#140'chir les panneaux');
  MAdd(cmClearLog, '~Effacer le journal');
  MSubEnd;
  MSubBegin(305, 'A~ide');
  MAdd(cmHelp, '~Sommaire'#9'F1');
  MAdd(cmKinds, '~Types de d'#130'p'#147'ts...');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de Migration de VCS');
  MSubEnd;
  MenuH := MDone(MainFr);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  W := MinI(632, CX - 8); H := MinI(400, CY - 80);
  ClW := W; ClH := H;
  { enfants : listes des deux panneaux, journal, boutons }
  LbSrc := WinCreateWindow(MainCl, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 0, 0, 10, 10, MainCl, HWND_TOP, idLbSrc, 0, 0);
  LbDst := WinCreateWindow(MainCl, WC_LISTBOX, Z(''), WS_VISIBLE Or WS_TABSTOP, 0, 0, 10, 10, MainCl, HWND_TOP, idLbDst, 0, 0);
  LbLog := WinCreateWindow(MainCl, WC_LISTBOX, Z(''), WS_VISIBLE, 0, 0, 10, 10, MainCl, HWND_TOP, idLbLog, 0, 0);
  BtAn := WinCreateWindow(MainCl, WC_BUTTON, Z('~Analyser'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, 10, 10, MainCl,
    HWND_TOP, idBtAn, 0, 0);
  BtMig := WinCreateWindow(MainCl, WC_BUTTON, Z('~Migrer'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, 10, 10, MainCl,
    HWND_TOP, idBtMig, 0, 0);
  BtStop := WinCreateWindow(MainCl, WC_BUTTON, Z('A~rr'#136'ter'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, 10, 10, MainCl,
    HWND_TOP, idBtStop, 0, 0);
  PlaceKids;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(MainFr, LongInt(@Rc), 0);
  Dummy := WinSetWindowPos(MainFr, HWND_TOP, MaxI(0, (CX - (Rc[2] - Rc[0])) Div 2), MaxI(0, (CY - (Rc[3] - Rc[1])) Div 2),
                           Rc[2] - Rc[0], Rc[3] - Rc[1], SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  LogMsg('Migration de VCS ' + AppVer + '. Choisir la source et la destination (menus');
  LogMsg('Source et Destination -> Propri'#130't'#130's), puis Analyser (F5) et Migrer (F9).');
  Dummy := WinStartTimer(Hab, MainCl, 1, 500);
  MenuState;
  BigUnlock;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  MigStop := True;
End;
{$ENDIF}

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

{ dossier ou l'on peut ecrire (et, si Kc, qui garde la casse des noms :
  le FAT du CD en direct met les noms 8.3 en majuscules, ce qui
  embrouillerait l'index de git d'une copie de travail) }
Function DirWritable(D : String; Kc : Boolean) : Boolean;
Var H : LongInt; Ok, Found : Boolean; Sc : TDirScan; More : Boolean;
Begin
  Ok := False;
  MkDirs(D);
  If PIsDir(D) Then
  Begin
    If POpenWrite(D + '\Essai.tmp', False, H) Then
    Begin
      PClose(H);
      Ok := True;
      If Kc Then
      Begin
        Found := False;
        More := PDirFirst(D, Sc);
        While More Do
        Begin
          If Sc.Nm = 'Essai.tmp' Then Found := True;
          More := PDirNext(Sc);
        End;
        PDirClose(Sc);
        Ok := Found;
      End;
      Dummy := Ord(PDelete(D + '\Essai.tmp'));
    End;
  End;
  DirWritable := Ok;
End;

Procedure CoreInit;
Begin
  FillChar(OidZero, SizeOf(OidZero), 0);
  New(RRefs); RRefs^.N := 0;
  New(ImpRefs); ImpRefs^.N := 0;
  New(AMap); AMap^.N := 0;
  New(ASeen); ASeen^.N := 0;
  New(SSide); New(DSide);
  New(Nd);
  BufInit(NdPool); BufInit(LogPool);
  LogE := Nil; LogN := 0; LogCap := 0;
  CrcInit;
  DefaultsAll;
  SideClear(SSide, 'Source');
  SideClear(DSide, 'Destination');
  LogSeq := 0; LogFile := ''; LogToStd := False; LogCom1 := False;
  SrcCache := '';
  {$IFDEF OS2PC}
  { C: est en lecture seule sur le CD en direct : essai d'ecriture }
  { C:\VCSMIG si C: garde la casse des noms (disque dur), sinon D: (disque
    virtuel du CD en direct), sinon C: tout de meme }
  WorkDir := 'C:\VCSMIG\TRAVAIL';
  If Not DirWritable('C:\VCSMIG', True) Then
    If DirWritable('D:\VCSMIG\TRAVAIL', False) Then WorkDir := 'D:\VCSMIG\TRAVAIL';
  {$ELSE}
  WorkDir := 'vcsmig-travail';
  {$ENDIF}
  ProjFile := '';
  MigStop := False; MigBusy := False;
  Dummy := Ord(PNetInit);
End;

BEGIN
  CoreInit;
  ParseArgs;
  If CliQuit Then Halt(CliRc);
  If CliMode Then
  Begin
    CliRun;
    Halt(CliRc);
  End;
  {$IFDEF OS2PC}
  RunWindow;
  {$ELSE}
  Usage;
  {$ENDIF}
END.
