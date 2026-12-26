{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GAMENET.DLL de OS2-Zero : API cliente du Serveur de jeux
                (GAMESRV, protocole GNP/1) pour les jeux qui se jouent en
                ligne a deux (ou jusqu'a huit) : connexion avec un compte
                (mot de passe ou clef d'acces) ou en invite, salons,
                paquets de jeu relayes en temps reel, resultats,
                classement et envoi des statistiques de GAMERS.DLL.
}

Library GAMENET;

{$IMAGEBASE $00A30000}
{$R-,S-,I-}

{ Compilation : OS2PC GAMENET.PAS   (produit GAMENET.DLL)

  Role
  ----
  Le Serveur de jeux (APPS\GAMESRV.PAS, dossier Outils reseau) relaie les
  paquets des jeux entre les postes OS2-Zero. GAMENET.DLL est le cote
  client : un jeu la charge par DosLoadModule (elle est facultative :
  sans elle, le jeu se joue seul comme avant), ouvre la boite "Jouer en
  ligne" (GnLobby), puis, la partie commencee, envoie ses paquets
  (GnSend) et lit ceux de l'adversaire (GnNext) a chaque tic de sa
  minuterie.

  Fluidite (le systeme ne doit pas ralentir)
  ------------------------------------------
  - Seules la connexion et l'authentification passent par une tache de
    la DLL (DosCreateThread) : resolution du nom, connect(), poignee de
    main GNP/1 et PBKDF2 (4096 tours de HMAC-SHA-256), avec un
    DosSleep(0) tous les 32 tours (le code d'une DLL n'est jamais
    preempte : la tache cede elle-meme le processeur). La boite reste
    vivante pendant ce temps.
  - Ensuite, plus aucune attente : GnNext, GnPoll et GnInfo font un
    select() de duree nulle, lisent ce qui est arrive, repondent au ping
    du serveur et rangent les trames dans une file (16 Ko par
    connexion). Rien ne bloque la minuterie du jeu.
  - Les envois sont de petites trames (1024 octets au plus) ; un jeu
    d'action envoie 10 a 30 paquets par seconde, le serveur en accepte
    120 par seconde et par joueur (reglable).

  Authentification (voir GAMESRV) : le mot de passe ne quitte jamais le
  poste. Le client recoit le sel et le nombre de tours, calcule
  SaltedPassword = PBKDF2(mot de passe, sel, tours) (ou prend la clef de
  32 octets d'un fichier .GSK), envoie la preuve
  ClientKey XOR HMAC(StoredKey, AuthMsg) et verifie la signature du
  serveur HMAC(ServerKey, AuthMsg) : un faux serveur est refuse.

  API (parametres de 32 bits ; chaines ASCIIZ)
  ---
    GnVersion                         version (100 = 1.00)
    GnLobby(HwndCadre, PJeu, PTitre, Places)
                                      boite "Jouer en ligne" (modale) :
                                      serveur, port, joueur, mot de passe
                                      ou fichier de clef (.GSK), envoi des
                                      statistiques ; Partie rapide,
                                      Nouveau salon ou Rejoindre. Rend la
                                      poignee quand la partie commence,
                                      0 si on annule. Le jeu arrete sa
                                      minuterie pendant la boite.
    GnLobbyEx(HwndCadre, PJeu, PTitre, Places, PSalon)
                                      la meme boite (demande 231), avec la
                                      liste des salons ouverts du jeu
                                      (LIST au serveur, toutes les 3 s ;
                                      clic : numero du salon, Entree ou
                                      double-clic : Rejoindre ; bouton
                                      Actualiser) et, une fois dans un
                                      salon, la liste de ses places ;
                                      PSalon (0 : "Partie de ...") est le
                                      nom du salon cree par Nouveau salon
                                      (32 caracteres au plus). GnLobby =
                                      GnLobbyEx sans nom de salon.
    GnOpen(PHote, Port, PJoueur, PSecret, Sorte, PJeu)
                                      connexion (sans boite) ; Sorte 0 mot
                                      de passe, 1 clef (PSecret : 32
                                      octets), 2 invite ; rend la poignee
    GnState(h)                        1 connexion, 2 authentification,
                                      3 pret, 4 dans un salon, 5 partie
                                      commencee ; -1 erreur, -2 fermee
    GnError(h, PBuf, Cb)              dernier message d'erreur
    GnPoll(h)                         lit le reseau ; rend le nombre de
                                      trames en attente
    GnQuick(h, Places) / GnCreate(h, PNom, Places) / GnJoin(h, N)
    GnLeave(h) / GnGo(h) / GnList(h) / GnTop(h)
    GnNext(h, PBuf, Cb, PInfo)        trame suivante : rend son type (0 :
                                      rien, -1 : fermee) ; PInfo[0] taille
                                      copiee, PInfo[1] place de
                                      l'expediteur (DATA, CHAT) ou -1
    GnSend(h, A, PDonnees, Taille)    paquet de jeu (A : place, 255 tous)
    GnChat(h, PTexte)                 message aux joueurs du salon
    GnResult(h, Pointage, Issue)      fin de partie (0 perdu, 1 gagne,
                                      2 nul) : classement Elo du serveur
    GnSyncStats(h)                    envoie les statistiques et trophees
                                      du joueur (GmExport de GAMERS.DLL)
    GnInfo(h, PInfo)                  [0] etat [1] salon [2] ma place
                                      [3] joueurs [4] places [5] graine
                                      [6] ping (ms) [7] place de l'hote
                                      [8] invite (1)
    GnPeerName(h, Place, PBuf, Cb)    nom du joueur d'une place
    GnPing(h)                         mesure du ping (reponse : GnInfo[6])
    GnClose(h)                        BYE et fermeture

  Types rendus par GnNext : $90 salons, $91 salon rejoint, $92 etat du
  salon, $93 joueur parti, $94 debut de partie, $9F erreur, $A0 paquet
  de jeu, $A2 statistiques recues, $A3 message, $A4 classement, $8F fin
  (le serveur ferme), $83 refus. Les trames $90 (liste des salons)
  arrivees pendant la boite servent a la liste et ne vont pas dans la
  file du jeu. Un salon a de 2 a 8 places (8 : Lorenzo Kart).

  Fichiers : C:\GAMENET.INI retient serveur, port, joueur, fichier de
  clef et la case des statistiques (jamais le mot de passe) ;
  C:\GAMENET.TMP sert a l'envoi des statistiques (efface ensuite). }

Const
  NO_ERROR = 0;
  AppVer = 100;
  MaxH = 8;
  RxCap = 4096;
  EvCap = 16384;
  MaxFrame = 1024;
  MaxSl = 8;                 { places d'un salon (8 : Lorenzo Kart ; 6 : Immopolis) }
  MaxRm = 24;                { salons de la liste (LIST) }
  DefPort = 7700;
  PwIterMax = 1000000;
  { etats }
  gsFree = 0; gsConnect = 1; gsAuth = 2; gsReady = 3; gsRoom = 4; gsPlay = 5; gsError = -1; gsClosed = -2;
  { client -> serveur }
  mHello = $01; mAuth = $02; mPing = $05; mSPong = $06; mBye = $0F;
  mList = $10; mCreate = $11; mJoin = $12; mQuick = $13; mLeave = $14; mGo = $15;
  mData = $20; mResult = $21; mStats = $22; mChat = $23; mTop = $24;
  { serveur -> client }
  rChallenge = $81; rWelcome = $82; rDenied = $83; rPong = $85; rSPing = $86; rBye = $8F;
  rRooms = $90; rJoined = $91; rRoomState = $92; rPeerLeft = $93; rStart = $94; rError = $9F;
  rData = $A0; rStatsOk = $A2; rChat = $A3; rTop = $A4;

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  PLong = ^LongInt;
  TB32 = Array[0..31] Of Byte;
  TBlk = Array[0..15] Of Byte;
  TSha = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TRd = Record
    P : PBytes;
    Pos, Len : LongInt;
    Bad : Boolean;
  End;
  THand = Record
    State, Sock, Kind, SPort, Tid : LongInt;
    Host : String[63];
    User : String[32];
    Game : String[16];
    Station : String[32];
    Pw : String[64];
    Key : TB32;
    Err : String[160];
    SrvName, Motd : String[80];
    Sess, Guest, ErrSeq : LongInt;
    RoomId, Slot, NPl, MaxPl, HostSlot, Seed, RoomSt : LongInt;
    Present : Array[0..MaxSl - 1] Of LongInt;
    Names : Array[0..MaxSl - 1] Of String[32];
    Rx : Array[0..RxCap - 1] Of Byte;
    RxLen : LongInt;
    Ev : Array[0..EvCap - 1] Of Byte;
    EvHead, EvLen, EvCount : LongInt;
    TPing, PingMs : LongInt;
    Orphan : Boolean;
    { liste des salons du jeu (reponse ROOMS a GnList) }
    NRm, RmSeq : LongInt;
    RmId : Array[0..MaxRm - 1] Of LongInt;
    RmTxt : Array[0..MaxRm - 1] Of String[60];
  End;

Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryModuleHandle(PName, PH : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, CbFile, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPVal : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function sock_init : LongInt; External 'TCPIP32' Name 'sock_init';
Function socket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function connect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function send(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function recv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function soclose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function gethostbyname(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function inet_addr(P : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function select(PS, NR, NW, NE, Tm : LongInt) : LongInt; External 'TCPIP32' Name 'select';
Function GmExport(PPath : LongInt) : LongInt; External 'GAMERS' Name 'GMEXPORT';

Var
  Dummy : LongInt;
  NetReady : Boolean;
  LobbyOpen : Boolean;       { boite GnLobby ouverte : les listes de salons lui sont gardees }
  Hs : Array[0..MaxH - 1] Of THand;
  ZBuf : Array[0..299] Of Byte;
  RndPool : Array[0..15] Of LongInt;
  RndCtr : LongInt;
  OutB : Array[0..MaxFrame + 15] Of Byte;
  OLen : LongInt;
  StBuf : Array[0..131071] Of Byte;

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

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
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

Function SVal(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(Trim(S), V, E);
  If E <> 0 Then V := Def;
  SVal := V;
End;

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf[K - 1] := Ord(S[K]);
  ZBuf[Length(S)] := 0;
  Z := LongInt(@ZBuf);
End;

{ chaine ASCIIZ -> String (255 au plus) }
Function GetZ(P : LongInt) : String;
Var S : String; B : PBytes; K : LongInt;
Begin
  S := '';
  If P <> 0 Then
  Begin
    B := PBytes(P);
    K := 0;
    While (K < 255) And (B^[K] <> 0) Do
    Begin
      S := S + Chr(B^[K]);
      Inc(K);
    End;
  End;
  GetZ := S;
End;

{ String -> tampon ASCIIZ de Cb octets ; rend la longueur }
Function PutZ(S : String; P, Cb : LongInt) : LongInt;
Var B : PBytes; K, N : LongInt;
Begin
  PutZ := 0;
  If (P = 0) Or (Cb <= 0) Then Exit;
  B := PBytes(P);
  N := Length(S);
  If N > Cb - 1 Then N := Cb - 1;
  For K := 1 To N Do B^[K - 1] := Ord(S[K]);
  B^[N] := 0;
  PutZ := N;
End;

Function HexV(C : Char) : LongInt;
Begin
  Case UpCase(C) Of
    '0'..'9' : HexV := Ord(C) - 48;
    'A'..'F' : HexV := Ord(UpCase(C)) - 55;
  Else
    HexV := -1;
  End;
End;

Function MsNow : LongInt;
Begin
  MsNow := KTicks;
End;

Function Rdtsc : LongInt;
Var V : LongInt;
Begin
  asm
    db 0Fh, 31h
    mov V,eax
  end;
  Rdtsc := V;
End;

{ ==================================================================== }
{ SHA-256, HMAC, PBKDF2 (comme le Serveur de jeux)                      }
{ ==================================================================== }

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

Procedure Hmac(K : PBytes; KN : LongInt; M : PBytes; MN : LongInt; Var Out_ : TB32);
Var Ci, Co : TSha;
Begin
  HmacPre(K, KN, Ci, Co);
  HmacRun(Ci, Co, M, MN, Out_);
End;

{ PBKDF2-HMAC-SHA-256, un bloc ; cede le processeur tous les 32 tours
  (le code d'une DLL n'est pas preempte) }
Procedure Pbkdf2(Var Pw : String; Salt : PBytes; SaltN, Iter : LongInt; Var Out_ : TB32);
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
    If (I And 31) = 0 Then Dummy := DosSleep(0);
  End;
  Out_ := T;
  FillChar(T, 32, 0); FillChar(U, 32, 0);
End;

Procedure RandFill(P : PBytes; N : LongInt);
Var C : TSha; T : TB32; K, I, V : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    ShaInit(C);
    ShaUpd(C, @RndPool, SizeOf(RndPool));
    Inc(RndCtr);
    V := Rdtsc; ShaUpd(C, @V, 4);
    V := MsNow; ShaUpd(C, @V, 4);
    ShaUpd(C, @RndCtr, 4);
    ShaFinal(C, T);
    For I := 0 To 3 Do RndPool[(RndCtr + I) And 15] := RndPool[(RndCtr + I) And 15] Xor
      ((T[I * 4] Shl 24) Or (T[I * 4 + 1] Shl 16) Or (T[I * 4 + 2] Shl 8) Or T[I * 4 + 3]);
    For I := 0 To 31 Do
      If K + I < N Then P^[K + I] := T[I];
    K := K + 32;
  End;
End;

{ ==================================================================== }
{ Trames                                                                }
{ ==================================================================== }

Procedure RdInit(Var R : TRd; P : PBytes; N : LongInt);
Begin
  R.P := P; R.Pos := 0; R.Len := N; R.Bad := False;
End;

Function RB(Var R : TRd) : LongInt;
Begin
  If R.Pos < R.Len Then
  Begin
    RB := R.P^[R.Pos];
    Inc(R.Pos);
  End
  Else
  Begin
    RB := 0;
    R.Bad := True;
  End;
End;

Function R16(Var R : TRd) : LongInt;
Var A : LongInt;
Begin
  A := RB(R);
  R16 := A Or (RB(R) Shl 8);
End;

Function R32(Var R : TRd) : LongInt;
Var A, B, C : LongInt;
Begin
  A := RB(R); B := RB(R); C := RB(R);
  R32 := A Or (B Shl 8) Or (C Shl 16) Or (RB(R) Shl 24);
End;

Function RStr(Var R : TRd) : String;
Var N, K : LongInt; S : String;
Begin
  N := RB(R); S := '';
  For K := 1 To N Do S := S + Chr(RB(R));
  RStr := S;
End;

{ trame sortante dans OutB (une seule a la fois : appels depuis le fil
  de PM ; la tache de connexion a son propre tampon) }
Procedure OInit(T : LongInt);
Begin
  OutB[0] := T; OutB[1] := 0; OutB[2] := 0; OLen := 3;
End;

Procedure OB_(V : LongInt);
Begin
  If OLen < MaxFrame + 3 Then
  Begin
    OutB[OLen] := V And 255;
    Inc(OLen);
  End;
End;

Procedure O16(V : LongInt);
Begin
  OB_(V); OB_(V Shr 8);
End;

Procedure O32(V : LongInt);
Begin
  OB_(V); OB_(V Shr 8); OB_(V Shr 16); OB_(V Shr 24);
End;

Procedure OStr(S : String);
Var K : LongInt;
Begin
  OB_(Length(S));
  For K := 1 To Length(S) Do OB_(Ord(S[K]));
End;

Procedure OBytes(P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do OB_(P^[K]);
End;

{ envoi complet d'un tampon (petites trames : la pile TCP les prend) }
Function SendAll(S : LongInt; P : PBytes; N : LongInt) : Boolean;
Var K, R, Tries : LongInt;
Begin
  K := 0; Tries := 0;
  SendAll := False;
  While K < N Do
  Begin
    R := send(S, LongInt(@P^[K]), N - K, 0);
    If R > 0 Then K := K + R
    Else If R = 0 Then
    Begin
      Inc(Tries);
      If Tries > 200 Then Exit;
      Dummy := DosSleep(5);
    End
    Else Exit;
  End;
  SendAll := True;
End;

Function Valid(H : LongInt) : Boolean;
Begin
  Valid := (H >= 1) And (H <= MaxH) And (Hs[H - 1].State <> gsFree);
End;

Procedure SetErr(I : LongInt; S : String);
Begin
  Hs[I].Err := S;
  Inc(Hs[I].ErrSeq);
End;

Procedure Shut(I : LongInt; S : String);
Begin
  With Hs[I] Do
  Begin
    If Sock >= 0 Then Dummy := soclose(Sock);
    Sock := -1;
    If S <> '' Then SetErr(I, S);
    If State <> gsError Then State := gsClosed;
  End;
End;

{ envoi de la trame OutB sur la connexion I (fil de PM) }
Function OSend(I : LongInt) : Boolean;
Begin
  OSend := False;
  With Hs[I] Do
  Begin
    If (Sock < 0) Or (State < gsReady) Then Exit;
    OutB[1] := (OLen - 3) And 255; OutB[2] := ((OLen - 3) Shr 8) And 255;
    If Not SendAll(Sock, @OutB, OLen) Then
    Begin
      Shut(I, 'La connexion au serveur de jeux est rompue.');
      Exit;
    End;
  End;
  OSend := True;
End;

{ file des trames recues : type, taille (2 octets), donnees }
Procedure EvPush(I, T : LongInt; P : PBytes; N : LongInt);
Var K, Q : LongInt;
Begin
  With Hs[I] Do
  Begin
    If EvLen + N + 3 > EvCap Then Exit;      { file pleine : la trame est perdue }
    Q := (EvHead + EvLen) Mod EvCap;
    Ev[Q] := T; Q := (Q + 1) Mod EvCap;
    Ev[Q] := N And 255; Q := (Q + 1) Mod EvCap;
    Ev[Q] := (N Shr 8) And 255; Q := (Q + 1) Mod EvCap;
    For K := 0 To N - 1 Do
    Begin
      Ev[Q] := P^[K];
      Q := (Q + 1) Mod EvCap;
    End;
    EvLen := EvLen + N + 3;
    Inc(EvCount);
  End;
End;

{ une trame complete arrivee sur une connexion prete (fil de PM) }
Procedure Frame(I, T : LongInt; P : PBytes; N : LongInt);
Var R : TRd; K, V, J, Np, Mx, Rs : LongInt; S, Nm, Hn : String;
Begin
  RdInit(R, P, N);
  With Hs[I] Do
    Case T Of
      rSPing :
        Begin
          V := R32(R);
          OInit(mSPong); O32(V);
          Dummy := Ord(OSend(I));
          Exit;
        End;
      rPong :
        Begin
          PingMs := MsNow - TPing;
          Exit;
        End;
      rJoined :
        Begin
          RoomId := R16(R); Slot := RB(R); MaxPl := RB(R); HostSlot := RB(R);
          If MaxPl > MaxSl Then MaxPl := MaxSl;
          For K := 0 To MaxSl - 1 Do
          Begin
            Present[K] := 0; Names[K] := '';
          End;
          If (Slot >= 0) And (Slot < MaxSl) Then
          Begin
            Present[Slot] := 1; Names[Slot] := User;
          End;
          NPl := 1;
          If State < gsRoom Then State := gsRoom;
        End;
      rRoomState :
        Begin
          V := R16(R); RoomSt := RB(R); K := RB(R); HostSlot := RB(R);
          If K > MaxSl Then K := MaxSl;
          MaxPl := K; NPl := 0;
          For K := 0 To MaxPl - 1 Do
          Begin
            Present[K] := RB(R); Names[K] := RStr(R);
            If Present[K] <> 0 Then Inc(NPl);
          End;
        End;
      rRooms :
        Begin
          { liste des salons : n, puis salon (2), jeu, nom, joueurs, places,
            etat (1 : partie commencee), hote ; gardee pour la boite }
          V := RB(R);
          If V > MaxRm Then V := MaxRm;
          NRm := 0;
          For K := 0 To V - 1 Do
          Begin
            J := R16(R); S := RStr(R); Nm := RStr(R); Np := RB(R); Mx := RB(R); Rs := RB(R); Hn := RStr(R);
            If R.Bad Then Break;
            RmId[NRm] := J;
            If Nm = '' Then Nm := 'Partie de ' + Hn;
            S := IStr(J) + ' ' + IStr(Np) + '/' + IStr(Mx) + ' ' + Nm;
            If Rs <> 0 Then S := S + ' (en jeu)';
            RmTxt[NRm] := Copy(S, 1, 60);
            Inc(NRm);
          End;
          Inc(RmSeq);
          If LobbyOpen Then Exit;
        End;
      rPeerLeft :
        Begin
          K := RB(R);
          If (K >= 0) And (K < MaxSl) Then
          Begin
            If Present[K] <> 0 Then Dec(NPl);
            Present[K] := 0;
          End;
        End;
      rStart :
        Begin
          Seed := R32(R); Slot := RB(R); NPl := RB(R); K := RB(R);
          If K > MaxSl Then K := MaxSl;
          MaxPl := K;
          For K := 0 To MaxPl - 1 Do
          Begin
            Present[K] := RB(R); Names[K] := RStr(R);
          End;
          State := gsPlay;
        End;
      rError :
        Begin
          V := RB(R); S := RStr(R);
          SetErr(I, S);
        End;
      rBye, rDenied :
        Begin
          If T = rDenied Then V := RB(R);
          S := RStr(R);
          If S = '' Then S := 'Le serveur de jeux a ferm'#130' la connexion.';
          EvPush(I, T, P, N);
          Shut(I, S);
          Exit;
        End;
    End;
  EvPush(I, T, P, N);
End;

{ lire ce qui est arrive, sans attendre (fil de PM) }
Procedure Pump(I : LongInt);
Var Fs : Array[0..0] Of LongInt; N, L, T, Guard : LongInt; Tmp : Array[0..MaxFrame + 3] Of Byte;
Begin
  Guard := 0;
  While (Hs[I].State >= gsReady) And (Hs[I].Sock >= 0) And (Guard < 8) Do
  Begin
    Inc(Guard);
    With Hs[I] Do
    Begin
      Fs[0] := Sock;
      If select(LongInt(@Fs[0]), 1, 0, 0, 0) <= 0 Then Exit;
      If RxLen >= RxCap Then Exit;
      N := recv(Sock, LongInt(@Rx[RxLen]), RxCap - RxLen, 0);
      If N <= 0 Then
      Begin
        Shut(I, 'Le serveur de jeux a ferm'#130' la connexion.');
        Exit;
      End;
      RxLen := RxLen + N;
    End;
    { trames completes }
    While Hs[I].RxLen >= 3 Do
      With Hs[I] Do
      Begin
        T := Rx[0];
        L := Rx[1] Or (Rx[2] Shl 8);
        If L > MaxFrame Then
        Begin
          Shut(I, 'Trame invalide du serveur.');
          Exit;
        End;
        If RxLen < L + 3 Then Break;
        Move(Rx[3], Tmp, L);
        Move(Rx[L + 3], Rx[0], RxLen - L - 3);
        RxLen := RxLen - L - 3;
        Frame(I, T, @Tmp, L);
        If Sock < 0 Then Exit;
      End;
  End;
End;

{ ==================================================================== }
{ Tache de connexion et d'authentification                              }
{ ==================================================================== }

{ attendre une trame complete (tache) ; rend son type ou -1 }
Function ThFrame(I : LongInt; Var Pl : Array Of Byte; Var N : LongInt; Ms : LongInt) : LongInt;
Var Fs : Array[0..0] Of LongInt; T0, R, L : LongInt;
Begin
  ThFrame := -1;
  T0 := MsNow;
  With Hs[I] Do
    While True Do
    Begin
      If RxLen >= 3 Then
      Begin
        L := Rx[1] Or (Rx[2] Shl 8);
        If L > MaxFrame Then Exit;
        If RxLen >= L + 3 Then
        Begin
          ThFrame := Rx[0];
          Move(Rx[3], Pl[0], L);
          N := L;
          Move(Rx[L + 3], Rx[0], RxLen - L - 3);
          RxLen := RxLen - L - 3;
          Exit;
        End;
      End;
      If MsNow - T0 > Ms Then Exit;
      If State = gsClosed Then Exit;
      Fs[0] := Sock;
      R := select(LongInt(@Fs[0]), 1, 0, 0, 50);
      If R < 0 Then Exit;
      If R > 0 Then
      Begin
        If RxLen >= RxCap Then Exit;
        R := recv(Sock, LongInt(@Rx[RxLen]), RxCap - RxLen, 0);
        If R <= 0 Then Exit;
        RxLen := RxLen + R;
      End
      Else Dummy := DosSleep(10);
    End;
End;

Procedure ThFail(I : LongInt; S : String);
Begin
  With Hs[I] Do
  Begin
    If Sock >= 0 Then Dummy := soclose(Sock);
    Sock := -1;
    Err := S;
    Inc(ErrSeq);
    State := gsError;
  End;
End;

Procedure ThRun(P : LongInt);
Var I, S, Ip, R, N, T, K, Iter, SKind, L : LongInt;
    A : Array[0..15] Of Byte; Hb : Array[0..299] Of Byte;
    Pl : Array[0..MaxFrame + 3] Of Byte; Ob : Array[0..MaxFrame + 15] Of Byte;
    CN, SN, Salt : TBlk; Sp, Ck, Stk, Sk, X, Proof, Sig : TB32;
    Am : Array[0..399] Of Byte; AmN : LongInt; Rd : TRd; Msg : String; Cs : TSha;
Begin
  I := P;
  With Hs[I] Do
  Begin
    { 1. nom du serveur et connexion }
    For K := 1 To Length(Host) Do Hb[K - 1] := Ord(Host[K]);
    Hb[Length(Host)] := 0;
    Ip := inet_addr(LongInt(@Hb));
    If (Ip = -1) Or (Ip = 0) Then
    Begin
      R := gethostbyname(LongInt(@Hb));
      If R = 0 Then
      Begin
        ThFail(I, 'Serveur de jeux introuvable : ' + Host + '.');
        Exit;
      End;
      Ip := PLong(PLong(PLong(R + 16)^)^)^;
    End;
    S := socket(2, 1, 0);
    If S = -1 Then
    Begin
      ThFail(I, 'Impossible de cr'#130'er la socket (TCP/IP).');
      Exit;
    End;
    FillChar(A, 16, 0);
    A[0] := 16; A[1] := 2; A[2] := (SPort Shr 8) And 255; A[3] := SPort And 255;
    PLong(LongInt(@A[4]))^ := Ip;
    If connect(S, LongInt(@A[0]), 16) <> 0 Then
    Begin
      Dummy := soclose(S);
      ThFail(I, 'Le serveur de jeux ' + Host + ' ne r'#130'pond pas sur le port ' + IStr(SPort) + '.');
      Exit;
    End;
    Sock := S;
    If State = gsClosed Then
    Begin
      ThFail(I, '');
      Exit;
    End;
    State := gsAuth;
    { 2. HELLO }
    RandFill(@CN, 16);
    L := 3;
    Ob[0] := mHello;
    Ob[L] := Ord('G'); Ob[L + 1] := Ord('N'); Ob[L + 2] := Ord('P'); Ob[L + 3] := Ord('1');
    Ob[L + 4] := 1; Ob[L + 5] := 0;
    L := L + 6;
    Ob[L] := Length(User); For K := 1 To Length(User) Do Ob[L + K] := Ord(User[K]); L := L + Length(User) + 1;
    Ob[L] := Length(Game); For K := 1 To Length(Game) Do Ob[L + K] := Ord(Game[K]); L := L + Length(Game) + 1;
    Ob[L] := Length(Station); For K := 1 To Length(Station) Do Ob[L + K] := Ord(Station[K]); L := L + Length(Station) + 1;
    For K := 0 To 15 Do Ob[L + K] := CN[K];
    L := L + 16;
    Ob[1] := (L - 3) And 255; Ob[2] := ((L - 3) Shr 8) And 255;
    If Not SendAll(S, @Ob, L) Then
    Begin
      ThFail(I, 'La connexion au serveur de jeux est rompue.');
      Exit;
    End;
    { 3. CHALLENGE }
    T := ThFrame(I, Pl, N, 15000);
    If T = rDenied Then
    Begin
      RdInit(Rd, @Pl, N); Dummy := RB(Rd); Msg := RStr(Rd);
      ThFail(I, 'Refus du serveur : ' + Msg);
      Exit;
    End;
    If T <> rChallenge Then
    Begin
      ThFail(I, 'Le serveur ne r'#130'pond pas (protocole GNP/1 attendu sur le port ' + IStr(SPort) + ').');
      Exit;
    End;
    RdInit(Rd, @Pl, N);
    For K := 0 To 15 Do SN[K] := RB(Rd);
    For K := 0 To 15 Do Salt[K] := RB(Rd);
    Iter := R32(Rd); SKind := RB(Rd);
    If Rd.Bad Then
    Begin
      ThFail(I, 'R'#130'ponse invalide du serveur.');
      Exit;
    End;
    If SKind = 2 Then FillChar(Sp, 32, 0)
    Else If SKind = 1 Then
    Begin
      If Kind <> 1 Then
      Begin
        ThFail(I, 'Ce compte se connecte avec une clef d''acc'#138's (fichier .GSK), pas un mot de passe.');
        Exit;
      End;
      Sp := Key;
    End
    Else
    Begin
      If Kind <> 0 Then
      Begin
        If Kind = 2 Then ThFail(I, 'Le compte ' + User + ' existe sur ce serveur : entrez son mot de passe.')
        Else ThFail(I, 'Ce compte se connecte avec un mot de passe, pas une clef d''acc'#138's.');
        Exit;
      End;
      If (Iter < 1) Or (Iter > PwIterMax) Then
      Begin
        ThFail(I, 'R'#130'ponse invalide du serveur.');
        Exit;
      End;
      Pbkdf2(Pw, @Salt, 16, Iter, Sp);
    End;
    { 4. preuve }
    AmN := 0;
    Am[0] := Ord('G'); Am[1] := Ord('N'); Am[2] := Ord('P'); Am[3] := Ord('1'); AmN := 4;
    For K := 1 To Length(User) Do Am[AmN + K - 1] := Ord(User[K]);
    AmN := AmN + Length(User);
    Am[AmN] := 0; Inc(AmN);
    For K := 0 To 15 Do Am[AmN + K] := CN[K];
    AmN := AmN + 16;
    For K := 0 To 15 Do Am[AmN + K] := SN[K];
    AmN := AmN + 16;
    For K := 1 To Length(Game) Do Am[AmN + K - 1] := Ord(Game[K]);
    AmN := AmN + Length(Game);
    Msg := 'Client Key';
    Hmac(@Sp, 32, @Msg[1], Length(Msg), Ck);
    Sha256(@Ck, 32, Stk);
    Msg := 'Server Key';
    Hmac(@Sp, 32, @Msg[1], Length(Msg), Sk);
    Hmac(@Stk, 32, @Am, AmN, X);
    For K := 0 To 31 Do Proof[K] := Ck[K] Xor X[K];
    Ob[0] := mAuth; Ob[1] := 32; Ob[2] := 0;
    For K := 0 To 31 Do Ob[3 + K] := Proof[K];
    FillChar(Sp, 32, 0); FillChar(Ck, 32, 0);
    If Not SendAll(S, @Ob, 35) Then
    Begin
      ThFail(I, 'La connexion au serveur de jeux est rompue.');
      Exit;
    End;
    { 5. WELCOME : signature du serveur }
    T := ThFrame(I, Pl, N, 15000);
    If T = rDenied Then
    Begin
      RdInit(Rd, @Pl, N); Dummy := RB(Rd); Msg := RStr(Rd);
      ThFail(I, Msg);
      Exit;
    End;
    If T <> rWelcome Then
    Begin
      ThFail(I, 'Le serveur de jeux ne r'#130'pond plus.');
      Exit;
    End;
    RdInit(Rd, @Pl, N);
    For K := 0 To 31 Do Sig[K] := RB(Rd);
    Sess := R32(Rd); SrvName := RStr(Rd); Motd := RStr(Rd); Guest := RB(Rd);
    If SKind <> 2 Then
    Begin
      Hmac(@Sk, 32, @Am, AmN, X);
      R := 0;
      For K := 0 To 31 Do R := R Or (X[K] Xor Sig[K]);
      If R <> 0 Then
      Begin
        ThFail(I, 'La signature du serveur est fausse : ce n''est pas le vrai serveur de jeux.');
        Exit;
      End;
    End;
    FillChar(Sk, 32, 0);
    If State = gsClosed Then
    Begin
      ThFail(I, '');
      Exit;
    End;
    TPing := MsNow; PingMs := -1;
    State := gsReady;
  End;
End;

{ tache de connexion : si le jeu a abandonne (GnClose pendant la
  connexion), la tache libere elle-meme la poignee }
Function GnThread(P : LongInt) : LongInt;
Begin
  GnThread := 0;
  ThRun(P);
  With Hs[P] Do
    If Orphan Then
    Begin
      If Sock >= 0 Then Dummy := soclose(Sock);
      Sock := -1;
      FillChar(Pw, SizeOf(Pw), 0); FillChar(Key, 32, 0);
      Orphan := False;
      State := gsFree;
    End;
End;

{ ==================================================================== }
{ API                                                                   }
{ ==================================================================== }

Function ExpAddr(N : LongInt) : LongInt;
Var H, P : LongInt; B : Array[0..15] Of Byte;
Begin
  H := 0; P := 0;
  B[0] := Ord('G'); B[1] := Ord('A'); B[2] := Ord('M'); B[3] := Ord('E'); B[4] := Ord('N'); B[5] := Ord('E');
  B[6] := Ord('T'); B[7] := 0;
  If DosQueryModuleHandle(LongInt(@B), LongInt(@H)) = 0 Then
    If DosQueryProcAddr(H, N, 0, LongInt(@P)) <> 0 Then P := 0;
  ExpAddr := P;
End;

Function GnVersion : LongInt;
Begin
  GnVersion := AppVer;
End;

{ nom du poste : variable HOSTNAME, sinon vide (le serveur prend l'IP) }
Function StationName : String;
Var P : LongInt; S : String;
Begin
  P := 0; S := '';
  If DosScanEnv(Z('HOSTNAME'), LongInt(@P)) = 0 Then S := GetZ(P);
  If Length(S) > 32 Then S := Copy(S, 1, 32);
  StationName := S;
End;

{ ouvrir une connexion (Kind 0 : PSecret = mot de passe ASCIIZ ;
  1 : PSecret = clef de 32 octets ; 2 : invite) }
Function GnOpen(PHost, APort, PUser, PSecret, AKind, PGame : LongInt) : LongInt;
Var I, K, Tid : LongInt; B : PBytes;
Begin
  GnOpen := -1;
  If Not NetReady Then
  Begin
    If sock_init <> 0 Then
    Begin
      GnOpen := -2;
      Exit;
    End;
    NetReady := True;
  End;
  I := -1;
  For K := 0 To MaxH - 1 Do If (I < 0) And (Hs[K].State = gsFree) Then I := K;
  If I < 0 Then Exit;
  FillChar(Hs[I], SizeOf(THand), 0);
  If (APort <= 0) Or (APort > 65535) Then APort := DefPort;
  With Hs[I] Do
  Begin
    Sock := -1;
    Host := Copy(Trim(GetZ(PHost)), 1, 63);
    SPort := APort;
    User := Copy(Trim(GetZ(PUser)), 1, 32);
    Game := Copy(UpStr(Trim(GetZ(PGame))), 1, 16);
    Station := StationName;
    Kind := AKind;
    Pw := '';
    If AKind = 0 Then Pw := Copy(GetZ(PSecret), 1, 64)
    Else If (AKind = 1) And (PSecret <> 0) Then
    Begin
      B := PBytes(PSecret);
      For K := 0 To 31 Do Key[K] := B^[K];
    End;
    RoomId := -1; Slot := -1; HostSlot := -1; PingMs := -1;
    State := gsConnect;
    If (Host = '') Or (User = '') Then
    Begin
      Err := 'Indiquez le serveur et le nom du joueur.';
      State := gsError;
      GnOpen := I + 1;
      Exit;
    End;
  End;
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), ExpAddr(90), I, 0, 65536) <> 0 Then
  Begin
    Hs[I].Err := 'Impossible de cr'#130'er la t'#131'che de connexion.';
    Hs[I].State := gsError;
  End;
  Hs[I].Tid := Tid;
  GnOpen := I + 1;
End;

Function GnState(H : LongInt) : LongInt;
Begin
  If Not Valid(H) Then GnState := gsClosed
  Else
  Begin
    If Hs[H - 1].State >= gsReady Then Pump(H - 1);
    GnState := Hs[H - 1].State;
  End;
End;

Function GnError(H, PBuf, Cb : LongInt) : LongInt;
Begin
  If Not Valid(H) Then GnError := PutZ('Connexion inconnue.', PBuf, Cb)
  Else GnError := PutZ(Hs[H - 1].Err, PBuf, Cb);
End;

Function GnPoll(H : LongInt) : LongInt;
Begin
  GnPoll := 0;
  If Not Valid(H) Then Exit;
  Pump(H - 1);
  GnPoll := Hs[H - 1].EvCount;
End;

Function SendSimple(H, T : LongInt) : LongInt;
Begin
  SendSimple := -1;
  If Not Valid(H) Then Exit;
  OInit(T);
  If OSend(H - 1) Then SendSimple := 0;
End;

Function GnQuick(H, MaxP : LongInt) : LongInt;
Begin
  GnQuick := -1;
  If Not Valid(H) Then Exit;
  If (MaxP < 2) Or (MaxP > MaxSl) Then MaxP := 2;
  OInit(mQuick); OStr(Hs[H - 1].Game); OB_(MaxP);
  If OSend(H - 1) Then GnQuick := 0;
End;

Function GnCreate(H, PName, MaxP : LongInt) : LongInt;
Begin
  GnCreate := -1;
  If Not Valid(H) Then Exit;
  If (MaxP < 2) Or (MaxP > MaxSl) Then MaxP := 2;
  OInit(mCreate); OStr(Hs[H - 1].Game); OStr(Copy(GetZ(PName), 1, 32)); OB_(MaxP);
  If OSend(H - 1) Then GnCreate := 0;
End;

Function GnJoin(H, Id : LongInt) : LongInt;
Begin
  GnJoin := -1;
  If Not Valid(H) Then Exit;
  OInit(mJoin); O16(Id);
  If OSend(H - 1) Then GnJoin := 0;
End;

Function GnLeave(H : LongInt) : LongInt;
Begin
  GnLeave := SendSimple(H, mLeave);
  If Valid(H) Then
    With Hs[H - 1] Do
      If State >= gsRoom Then
      Begin
        State := gsReady; RoomId := -1; Slot := -1;
      End;
End;

Function GnGo(H : LongInt) : LongInt;
Begin
  GnGo := SendSimple(H, mGo);
End;

Function GnList(H : LongInt) : LongInt;
Begin
  GnList := -1;
  If Not Valid(H) Then Exit;
  OInit(mList); OStr(Hs[H - 1].Game);
  If OSend(H - 1) Then GnList := 0;
End;

Function GnTop(H : LongInt) : LongInt;
Begin
  GnTop := -1;
  If Not Valid(H) Then Exit;
  OInit(mTop); OStr(Hs[H - 1].Game);
  If OSend(H - 1) Then GnTop := 0;
End;

Function GnPing(H : LongInt) : LongInt;
Begin
  GnPing := -1;
  If Not Valid(H) Then Exit;
  Hs[H - 1].TPing := MsNow;
  OInit(mPing); O32(Hs[H - 1].TPing);
  If OSend(H - 1) Then GnPing := 0;
End;

{ trame suivante ; PInfo[0] : taille copiee, PInfo[1] : place }
Function GnNext(H, PBuf, Cb, PInfo : LongInt) : LongInt;
Var I, T, N, K, Q, From, Skip, C : LongInt; B, Inf : PBytes; Tmp : Array[0..MaxFrame + 3] Of Byte;
Begin
  GnNext := 0;
  If PInfo <> 0 Then
  Begin
    PLong(PInfo)^ := 0; PLong(PInfo + 4)^ := -1;
  End;
  If Not Valid(H) Then
  Begin
    GnNext := -1;
    Exit;
  End;
  I := H - 1;
  Pump(I);
  With Hs[I] Do
  Begin
    If EvLen < 3 Then
    Begin
      If State < 0 Then GnNext := -1;
      Exit;
    End;
    Q := EvHead;
    T := Ev[Q]; N := Ev[(Q + 1) Mod EvCap] Or (Ev[(Q + 2) Mod EvCap] Shl 8);
    Q := (Q + 3) Mod EvCap;
    For K := 0 To N - 1 Do
    Begin
      Tmp[K] := Ev[Q];
      Q := (Q + 1) Mod EvCap;
    End;
    EvHead := Q; EvLen := EvLen - N - 3; Dec(EvCount);
    If EvLen = 0 Then EvHead := 0;
  End;
  From := -1; Skip := 0;
  If (T = rData) And (N >= 1) Then
  Begin
    From := Tmp[0]; Skip := 1;
  End
  Else If (T = rChat) And (N >= 2) Then
  Begin
    From := Tmp[0];
    Skip := 2 + Tmp[1];                      { place, nom : on rend le texte (chaine) }
    If Skip > N Then Skip := N;
  End;
  C := N - Skip;
  If C > Cb Then C := Cb;
  If C < 0 Then C := 0;
  If PBuf <> 0 Then
  Begin
    B := PBytes(PBuf);
    For K := 0 To C - 1 Do B^[K] := Tmp[Skip + K];
  End;
  If PInfo <> 0 Then
  Begin
    PLong(PInfo)^ := C; PLong(PInfo + 4)^ := From;
  End;
  GnNext := T;
End;

Function GnSend(H, Dst, PData, Len : LongInt) : LongInt;
Begin
  GnSend := -1;
  If Not Valid(H) Then Exit;
  If (Len < 0) Or (Len > MaxFrame - 1) Then Exit;
  If Hs[H - 1].State <> gsPlay Then Exit;
  OInit(mData); OB_(Dst);
  If Len > 0 Then OBytes(PBytes(PData), Len);
  If OSend(H - 1) Then GnSend := 0;
End;

Function GnChat(H, PText : LongInt) : LongInt;
Begin
  GnChat := -1;
  If Not Valid(H) Then Exit;
  OInit(mChat); OStr(Copy(GetZ(PText), 1, 200));
  If OSend(H - 1) Then GnChat := 0;
End;

Function GnResult(H, Score, Outcome : LongInt) : LongInt;
Begin
  GnResult := -1;
  If Not Valid(H) Then Exit;
  If (Outcome < 0) Or (Outcome > 2) Then Outcome := 0;
  OInit(mResult); O32(Score); OB_(Outcome);
  If OSend(H - 1) Then GnResult := 0;
End;

{ statistiques du joueur courant de GAMERS.DLL, envoyees par morceaux }
Function GnSyncStats(H : LongInt) : LongInt;
Var Fh, A, N, K, C : LongInt; Nm : String;
Begin
  GnSyncStats := -1;
  If Not Valid(H) Then Exit;
  If Hs[H - 1].State < gsReady Then Exit;
  Nm := 'C:\GAMENET.TMP';
  If GmExport(Z(Nm)) <> 0 Then
  Begin
    Nm := 'D:\GAMENET.TMP';
    If GmExport(Z(Nm)) <> 0 Then
    Begin
      GnSyncStats := -2;
      Exit;
    End;
  End;
  Fh := 0; A := 0; N := 0;
  If DosOpen(Z(Nm), LongInt(@Fh), LongInt(@A), 0, 0, 1, $40, 0) <> NO_ERROR Then
  Begin
    GnSyncStats := -3;
    Exit;
  End;
  If DosRead(Fh, LongInt(@StBuf), SizeOf(StBuf), LongInt(@N)) <> NO_ERROR Then N := 0;
  Dummy := DosClose(Fh);
  Dummy := DosDelete(Z(Nm));
  OInit(mStats); OB_(0);
  If Not OSend(H - 1) Then Exit;
  K := 0;
  While K < N Do
  Begin
    C := N - K;
    If C > 1000 Then C := 1000;
    OInit(mStats); OB_(1); OBytes(@StBuf[K], C);
    If Not OSend(H - 1) Then Exit;
    K := K + C;
    Pump(H - 1);
  End;
  OInit(mStats); OB_(2);
  If OSend(H - 1) Then GnSyncStats := N;
End;

Function GnInfo(H, PInfo : LongInt) : LongInt;
Var P : PBytes;
Begin
  GnInfo := -1;
  If (PInfo = 0) Or Not Valid(H) Then Exit;
  If Hs[H - 1].State >= gsReady Then Pump(H - 1);
  With Hs[H - 1] Do
  Begin
    PLong(PInfo)^ := State; PLong(PInfo + 4)^ := RoomId; PLong(PInfo + 8)^ := Slot;
    PLong(PInfo + 12)^ := NPl; PLong(PInfo + 16)^ := MaxPl; PLong(PInfo + 20)^ := Seed;
    PLong(PInfo + 24)^ := PingMs; PLong(PInfo + 28)^ := HostSlot; PLong(PInfo + 32)^ := Guest;
  End;
  GnInfo := 0;
End;

Function GnPeerName(H, Sl, PBuf, Cb : LongInt) : LongInt;
Begin
  GnPeerName := -1;
  If Not Valid(H) Or (Sl < 0) Or (Sl >= MaxSl) Then Exit;
  GnPeerName := PutZ(Hs[H - 1].Names[Sl], PBuf, Cb);
End;

Function GnClose(H : LongInt) : LongInt;
Var I : LongInt;
Begin
  GnClose := -1;
  If Not Valid(H) Then Exit;
  I := H - 1;
  If Hs[I].Orphan Then Exit;
  With Hs[I] Do
  Begin
    If (State >= gsReady) And (Sock >= 0) Then
    Begin
      OInit(mBye); OStr('');
      Dummy := Ord(OSend(I));
    End;
    { connexion en cours : la tache libere la poignee en sortant }
    If (State = gsConnect) Or (State = gsAuth) Then
    Begin
      Orphan := True;
      State := gsClosed;
      GnClose := 0;
      Exit;
    End;
    If Sock >= 0 Then Dummy := soclose(Sock);
    Sock := -1;
    FillChar(Pw, SizeOf(Pw), 0); FillChar(Key, 32, 0);
    State := gsFree;
  End;
  GnClose := 0;
End;

{ ==================================================================== }
{ Boite "Jouer en ligne" (GnLobby)                                    }
{ ==================================================================== }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_CONTROL = $0030; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_DLGBORDER = $100;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_KEYUP = $40;
  VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  cSilver = 15;
  idHost = 301; idPort = 302; idUser = 303; idPass = 304; idKeyF = 305; idStats = 306; idRoom = 307;
  idStatus = 308; idQuick = 311; idNew = 312; idJoin = 313; idCancel = 314;
  idList = 315; idListLbl = 316; idRefresh = 317;
  LbW = 620; LbH_ = 356;

Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt;
  External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt;
  External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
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
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';

Var
  LbFr, LbCl, LbOwner, LbConn, LbMode, LbErrSeq, LbRes, LbMax, NLbCtl : LongInt;
  LbDone, LbSent, LbStatsDone, LbInRoom : Boolean;
  LbGame : String[16];
  LbName : String[32];                { nom du salon cree par Nouveau salon (GnLobbyEx) }
  LbListKind, LbRmSeq, LbListT, NLbRm : LongInt;  { liste : 0 salons, 1 joueurs du salon }
  LbRmId : Array[0..MaxRm - 1] Of LongInt;
  LbListSig : String;
  LbTitle : String[60];
  LbCtl : Array[0..15] Of LongInt;
  LbKey : TB32;
  ZBuf2 : Array[0..299] Of Byte;
  IniPath : String[40];

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf2[K - 1] := Ord(S[K]);
  ZBuf2[Length(S)] := 0;
  Z2 := LongInt(@ZBuf2);
End;

Function WText(H : LongInt) : String;
Var B : Array[0..299] Of Byte; N, K : LongInt; S : String;
Begin
  S := '';
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 255, LongInt(@B));
  If N > 255 Then N := 255;
  For K := 0 To N - 1 Do If B[K] <> 0 Then S := S + Chr(B[K]);
  WText := S;
End;

Function DItem(Id : LongInt) : LongInt;
Begin
  DItem := WinWindowFromID(LbCl, Id);
End;

Function DText(Id : LongInt) : String;
Begin
  DText := Trim(WText(DItem(Id)));
End;

Procedure DSet(Id : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(DItem(Id), Z(S));
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := cSilver;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function Ctl(Cls : LongInt; T : String; Style, X, YTop, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(LbCl, Cls, Z(T), WS_VISIBLE Or Style, X, LbH_ - YTop - H, W, H, LbCl, HWND_TOP, Id, 0, 0);
  If (NLbCtl < 16) And (C <> 0) And ((Style And WS_TABSTOP) <> 0) Then
  Begin
    LbCtl[NLbCtl] := C;
    Inc(NLbCtl);
  End;
  If Cls = WC_ENTRYFIELD Then Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 100, 0);
  If (Cls = WC_STATIC) Or ((Cls = WC_BUTTON) And ((Style And BS_AUTOCHECKBOX) <> 0)) Then Gray(C);
  Ctl := C;
End;

Procedure Lbl(T : String; X, Y, W : LongInt);
Begin
  Dummy := Ctl(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0);
End;

Function Entry(Id : LongInt; S : String; X, Y, W, Fl : LongInt) : LongInt;
Begin
  Entry := Ctl(WC_ENTRYFIELD, S, ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP Or Fl, X, Y, W, 22, Id);
End;

{ --- C:\GAMENET.INI : serveur, port, joueur, fichier de clef, case des
  statistiques (jamais le mot de passe) --- }
Function ReadText(Nm : String; Var N : LongInt) : Boolean;
Var Fh, A : LongInt;
Begin
  ReadText := False;
  N := 0; Fh := 0; A := 0;
  If DosOpen(Z(Nm), LongInt(@Fh), LongInt(@A), 0, 0, 1, $40, 0) <> NO_ERROR Then Exit;
  If DosRead(Fh, LongInt(@StBuf), 8191, LongInt(@N)) <> NO_ERROR Then N := 0;
  Dummy := DosClose(Fh);
  ReadText := N > 0;
End;

{ valeur de CLE= dans le texte lu (StBuf, N octets) }
Function IniVal(N : LongInt; Key : String) : String;
Var K, J : LongInt; L, S : String;
Begin
  IniVal := '';
  K := 0;
  While K < N Do
  Begin
    L := '';
    While (K < N) And (StBuf[K] <> 10) Do
    Begin
      If (StBuf[K] <> 13) And (Length(L) < 250) Then L := L + Chr(StBuf[K]);
      Inc(K);
    End;
    Inc(K);
    J := Pos('=', L);
    If J > 1 Then
    Begin
      S := UpStr(Trim(Copy(L, 1, J - 1)));
      If S = Key Then
      Begin
        IniVal := Trim(Copy(L, J + 1, 255));
        Exit;
      End;
    End;
  End;
End;

Procedure SaveIni;
Var S : String; Fh, A, W : LongInt;
Begin
  S := '; GAMENET.DLL - Jouer en ligne (le mot de passe n''est jamais enregistre)'#13#10 +
       'SERVEUR=' + DText(idHost) + #13#10 + 'PORT=' + DText(idPort) + #13#10 + 'JOUEUR=' + DText(idUser) + #13#10;
  S := S + 'CLEF=' + DText(idKeyF) + #13#10 + 'STATS=' + IStr(WinSendMsg(DItem(idStats), BM_QUERYCHECK, 0, 0)) + #13#10;
  Fh := 0; A := 0; W := 0;
  If DosOpen(Z(IniPath), LongInt(@Fh), LongInt(@A), Length(S), 0, $12, $22, 0) <> NO_ERROR Then Exit;
  Dummy := DosWrite(Fh, LongInt(@S[1]), Length(S), LongInt(@W));
  Dummy := DosClose(Fh);
End;

{ fichier de clef d'acces (.GSK) cree par le Serveur de jeux :
  [GAMENET 1], SERVEUR=, PORT=, COMPTE=, CLEF= (64 chiffres hex) }
Function LoadKey(Nm : String; Var Why : String) : Boolean;
Var N, K, A, B : LongInt; S : String;
Begin
  LoadKey := False;
  If Not ReadText(Nm, N) Then
  Begin
    Why := 'Fichier de clef introuvable : ' + Nm;
    Exit;
  End;
  S := IniVal(N, 'CLEF');
  If Length(S) <> 64 Then
  Begin
    Why := 'Fichier de clef invalide (CLEF= de 64 chiffres hexad'#130'cimaux attendu).';
    Exit;
  End;
  For K := 0 To 31 Do
  Begin
    A := HexV(S[K * 2 + 1]); B := HexV(S[K * 2 + 2]);
    If (A < 0) Or (B < 0) Then
    Begin
      Why := 'Fichier de clef invalide.';
      Exit;
    End;
    LbKey[K] := A * 16 + B;
  End;
  S := IniVal(N, 'SERVEUR'); If S <> '' Then DSet(idHost, S);
  S := IniVal(N, 'PORT'); If S <> '' Then DSet(idPort, S);
  S := IniVal(N, 'COMPTE'); If S <> '' Then DSet(idUser, S);
  FillChar(StBuf, 8192, 0);
  LoadKey := True;
End;

Procedure Status(S : String);
Begin
  DSet(idStatus, S);
End;

Procedure Buttons(En : Boolean);
Var E : LongInt;
Begin
  If En Then E := 1 Else E := 0;
  Dummy := WinEnableWindow(DItem(idQuick), E);
  Dummy := WinEnableWindow(DItem(idNew), E);
  Dummy := WinEnableWindow(DItem(idJoin), E);
  Dummy := WinEnableWindow(DItem(idRefresh), E);
End;

{ liste de droite : salons ouverts du jeu (dans le hall) ou joueurs du
  salon (dans un salon) ; remplie seulement quand elle change }
Procedure LbFillRooms;
Var K, Sel, Keep : LongInt; Hl : LongInt;
Begin
  If LbConn = 0 Then Exit;
  Hl := DItem(idList);
  With Hs[LbConn - 1] Do
  Begin
    If (LbListKind = 0) And (RmSeq = LbRmSeq) Then Exit;
    Keep := -1;
    Sel := WinSendMsg(Hl, LM_QUERYSELECTION, -1, 0);
    If (LbListKind = 0) And (Sel >= 0) And (Sel < NLbRm) Then Keep := LbRmId[Sel];
    If LbListKind <> 0 Then DSet(idListLbl, 'Salons ouverts :');
    LbListKind := 0; LbRmSeq := RmSeq; LbListSig := '';
    Dummy := WinSendMsg(Hl, LM_DELETEALL, 0, 0);
    NLbRm := NRm;
    For K := 0 To NRm - 1 Do
    Begin
      LbRmId[K] := RmId[K];
      Dummy := WinSendMsg(Hl, LM_INSERTITEM, $FFFF, Z(RmTxt[K]));
    End;
    If NRm = 0 Then Dummy := WinSendMsg(Hl, LM_INSERTITEM, $FFFF, Z('(aucun salon ouvert pour ce jeu)'));
    For K := 0 To NRm - 1 Do
      If RmId[K] = Keep Then Dummy := WinSendMsg(Hl, LM_SELECTITEM, K, 1);
  End;
End;

Procedure LbFillPlayers;
Var K : LongInt; Hl : LongInt; S, Sig : String;
Begin
  If LbConn = 0 Then Exit;
  Hl := DItem(idList);
  With Hs[LbConn - 1] Do
  Begin
    Sig := IStr(RoomId) + ':' + IStr(HostSlot) + ':' + IStr(MaxPl);
    For K := 0 To MaxPl - 1 Do
      If (K < MaxSl) And (Present[K] <> 0) Then Sig := Sig + ',' + Copy(Names[K], 1, 12) Else Sig := Sig + ',-';
    If (LbListKind = 1) And (Sig = LbListSig) Then Exit;
    If LbListKind <> 1 Then DSet(idListLbl, 'Joueurs du salon n'#248' ' + IStr(RoomId) + ' :');
    LbListKind := 1; LbListSig := Sig; NLbRm := 0;
    Dummy := WinSendMsg(Hl, LM_DELETEALL, 0, 0);
    For K := 0 To MaxPl - 1 Do
      If K < MaxSl Then
      Begin
        If Present[K] <> 0 Then
        Begin
          S := IStr(K + 1) + '. ' + Copy(Names[K], 1, 24);
          If K = HostSlot Then S := S + ' [h'#147'te]';
          If K = Slot Then S := S + ' (vous)';
        End
        Else S := IStr(K + 1) + '. (place libre)';
        Dummy := WinSendMsg(Hl, LM_INSERTITEM, $FFFF, Z(S));
      End;
  End;
End;

Procedure LbStart(Mode : LongInt);
Var Host, User, Pw, Kf, Why : String; SrvP, Kind : LongInt; PwZ : Array[0..79] Of Byte; GmZ : Array[0..19] Of Byte;
    K : LongInt;
Begin
  If LbConn <> 0 Then
  Begin
    { deja connecte (apres un refus : salon complet...) : nouvelle demande }
    If GnState(LbConn) = gsReady Then
    Begin
      If (Mode = 3) And (SVal(DText(idRoom), 0) <= 0) Then
      Begin
        Status('Indiquez le num'#130'ro du salon '#133' rejoindre.');
        Exit;
      End;
      LbMode := Mode; LbSent := False;
      Buttons(False);
    End;
    Exit;
  End;
  Kf := DText(idKeyF);
  Kind := 0;
  If Kf <> '' Then
  Begin
    If Not LoadKey(Kf, Why) Then
    Begin
      Status(Why);
      Exit;
    End;
    Kind := 1;
  End;
  Host := DText(idHost); User := DText(idUser);
  SrvP := SVal(DText(idPort), DefPort);
  If (Host = '') Or (User = '') Then
  Begin
    Status('Indiquez le serveur de jeux et votre nom de joueur.');
    Exit;
  End;
  If (Mode = 3) And (SVal(DText(idRoom), 0) <= 0) Then
  Begin
    Status('Indiquez le num'#130'ro du salon '#133' rejoindre.');
    Exit;
  End;
  Pw := WText(DItem(idPass));
  If (Kind = 0) And (Pw = '') Then Kind := 2;
  SaveIni;
  For K := 1 To Length(Pw) Do PwZ[K - 1] := Ord(Pw[K]);
  PwZ[Length(Pw)] := 0;
  For K := 1 To Length(LbGame) Do GmZ[K - 1] := Ord(LbGame[K]);
  GmZ[Length(LbGame)] := 0;
  If Kind = 1 Then LbConn := GnOpen(Z2(Host), SrvP, Z(User), LongInt(@LbKey), 1, LongInt(@GmZ))
  Else LbConn := GnOpen(Z2(Host), SrvP, Z(User), LongInt(@PwZ), Kind, LongInt(@GmZ));
  FillChar(PwZ, SizeOf(PwZ), 0); FillChar(LbKey, 32, 0);
  If LbConn <= 0 Then
  Begin
    LbConn := 0;
    Status('R'#130'seau absent : TCP/IP n''est pas configur'#130'.');
    Exit;
  End;
  LbMode := Mode; LbSent := False;
  LbErrSeq := Hs[LbConn - 1].ErrSeq;
  Buttons(False);
  Status('Connexion '#133' ' + Host + ' (port ' + IStr(SrvP) + ')...');
  Dummy := WinStartTimer(0, LbCl, 1, 150);
End;

Procedure LbCancel;
Begin
  If LbConn <> 0 Then Dummy := GnClose(LbConn);
  LbConn := 0; LbRes := 0;
  LbDone := True;
End;

Procedure RoomButton(InRoom, CanGo : Boolean);
Var E : LongInt;
Begin
  If InRoom <> LbInRoom Then
  Begin
    LbInRoom := InRoom;
    If InRoom Then DSet(idNew, 'Commencer') Else DSet(idNew, 'Nouveau salon');
  End;
  If CanGo Then E := 1 Else E := 0;
  If InRoom Then Dummy := WinEnableWindow(DItem(idNew), E);
End;

{ minuterie (150 ms) : suit la connexion ouverte par la tache de GAMENET,
  sans jamais attendre ; l'interface reste fluide }
Procedure LbTick;
Var Inf : Array[0..8] Of LongInt; St, K : LongInt; E : Array[0..199] Of Byte; S : String;
Begin
  If LbConn = 0 Then Exit;
  FillChar(Inf, SizeOf(Inf), 0);
  If GnInfo(LbConn, LongInt(@Inf)) <> 0 Then St := gsClosed Else St := Inf[0];
  If St < 0 Then
  Begin
    FillChar(E, SizeOf(E), 0);
    Dummy := GnError(LbConn, LongInt(@E), 200);
    S := GetZ(LongInt(@E));
    If S = '' Then S := 'La connexion au serveur de jeux est ferm'#130'e.';
    Dummy := GnClose(LbConn);
    LbConn := 0;
    Dummy := WinStopTimer(0, LbCl, 1);
    RoomButton(False, False);
    Buttons(True);
    Status(S);
    Exit;
  End;
  { refus d'une demande par le serveur (salon complet, inexistant...) }
  If Hs[LbConn - 1].ErrSeq <> LbErrSeq Then
  Begin
    LbErrSeq := Hs[LbConn - 1].ErrSeq;
    If St = gsReady Then
    Begin
      LbMode := 0; LbSent := False;
      RoomButton(False, False);
      Buttons(True);
    End;
    Status(Hs[LbConn - 1].Err);
    Exit;
  End;
  Case St Of
    gsConnect : Status('Connexion au serveur de jeux ' + Hs[LbConn - 1].Host + '...');
    gsAuth : Status('Authentification de ' + Hs[LbConn - 1].User + '...');
    gsReady :
      If (LbMode = 4) And Not LbSent Then
      Begin
        { Actualiser : la liste des salons seulement }
        Dummy := GnList(LbConn);
        LbListT := KTicks; LbMode := 0; LbSent := False;
        Buttons(True);
        If Hs[LbConn - 1].Guest <> 0 Then S := ' (invit'#130')' Else S := '';
        Status('Connect'#130' en tant que ' + Hs[LbConn - 1].User + S + '. Choisissez un salon dans la liste (double-clic : ' +
               'rejoindre), une partie rapide ou un nouveau salon.');
      End
      Else If LbMode = 0 Then
      Begin
        { dans le hall : la liste des salons se renouvelle toutes les 3 s }
        LbFillRooms;
        If KTicks - LbListT >= 3000 Then
        Begin
          LbListT := KTicks;
          Dummy := GnList(LbConn);
        End;
      End
      Else If (LbMode > 0) And Not LbSent Then
      Begin
        If (Not LbStatsDone) And (WinSendMsg(DItem(idStats), BM_QUERYCHECK, 0, 0) <> 0) Then
        Begin
          LbStatsDone := True;
          Status('Envoi des statistiques et des troph'#130'es au serveur...');
          K := GnSyncStats(LbConn);
          If K = -2 Then Status('Statistiques non envoy'#130'es (GAMERS.DLL absente).');
          Exit;
        End;
        Case LbMode Of
          1 : Dummy := GnQuick(LbConn, LbMax);
          2 : Dummy := GnCreate(LbConn, Z(LbName), LbMax);
          3 : Dummy := GnJoin(LbConn, SVal(DText(idRoom), 0));
        End;
        LbSent := True;
        If Hs[LbConn - 1].Guest <> 0 Then S := ' (invit'#130')' Else S := '';
        Status('Connect'#130' en tant que ' + Hs[LbConn - 1].User + S + '. Recherche d''une partie...');
      End;
    gsRoom :
      Begin
        S := 'Salon n'#248' ' + IStr(Inf[1]) + ' : ' + IStr(Inf[3]) + ' joueur(s) sur ' + IStr(Inf[4]);
        { noms des joueurs presents dans le salon }
        E[0] := 0;
        With Hs[LbConn - 1] Do
          For K := 0 To MaxPl - 1 Do
            If (K < MaxSl) And (Present[K] <> 0) And (Length(S) < 150) Then
            Begin
              If E[0] = 0 Then S := S + ' (' Else S := S + ', ';
              S := S + Copy(Names[K], 1, 16);
              If K = HostSlot Then S := S + ' [h'#147'te]';
              E[0] := 1;
            End;
        If E[0] <> 0 Then S := S + ')';
        S := S + '. ';
        If Inf[3] >= Inf[4] Then S := S + 'D'#130'part...'
        Else If Inf[4] > 2 Then S := S + 'En attente d''autres joueurs...'
        Else S := S + 'En attente d''un adversaire...';
        If (Inf[2] = Inf[7]) And (Inf[3] >= 2) And (Inf[3] < Inf[4]) Then S := S + ' (Commencer : partir sans attendre)';
        Status(S);
        RoomButton(True, (Inf[2] = Inf[7]) And (Inf[3] >= 2));
        LbFillPlayers;
      End;
    gsPlay :
      Begin
        Dummy := WinStopTimer(0, LbCl, 1);
        LbRes := LbConn;
        LbDone := True;
      End;
  End;
End;

Procedure LbKeyDown(Fs, Vk : LongInt);
Var F, I, K : LongInt;
Begin
  If (Fs And KC_KEYUP) <> 0 Then Exit;
  If (Fs And KC_VIRTUALKEY) = 0 Then Exit;
  If (Vk = VK_TAB) Or (Vk = VK_BACKTAB) Then
  Begin
    If NLbCtl = 0 Then Exit;
    F := WinQueryFocus(HWND_DESKTOP);
    K := -1;
    For I := 0 To NLbCtl - 1 Do If LbCtl[I] = F Then K := I;
    If K < 0 Then K := 0
    Else If (Vk = VK_BACKTAB) Or ((Fs And KC_SHIFT) <> 0) Then K := (K - 1 + NLbCtl) Mod NLbCtl
    Else K := (K + 1) Mod NLbCtl;
    Dummy := WinSetFocus(HWND_DESKTOP, LbCtl[K]);
    Dummy := WinSendMsg(LbCtl[K], EM_SETSEL, 255 Shl 16, 0);
  End
  Else If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then
  Begin
    If LbConn = 0 Then Dummy := WinPostMsg(LbCl, WM_COMMAND, idQuick, 0);
  End
  Else If Vk = VK_ESC Then Dummy := WinPostMsg(LbCl, WM_COMMAND, idCancel, 0);
End;

{ clic dans la liste : le numero du salon passe dans la case ; double-clic
  ou Entree : Rejoindre }
Procedure LbListNote(Code : LongInt);
Var Sel : LongInt;
Begin
  If LbListKind <> 0 Then Exit;
  Sel := WinSendMsg(DItem(idList), LM_QUERYSELECTION, -1, 0);
  If (Sel < 0) Or (Sel >= NLbRm) Then Exit;
  DSet(idRoom, IStr(LbRmId[Sel]));
  If Code = LN_ENTER Then
    If (LbConn = 0) Or (GnState(LbConn) = gsReady) Then
    Begin
      LbStart(3);
    End;
End;

Function LobbyProc(H, Msg_, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Ps : LongInt;
Begin
  LobbyProc := 0;
  Case Msg_ Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), cSilver);
        Dummy := WinEndPaint(Ps);
      End;
    WM_TIMER : LbTick;
    WM_CHAR : LbKeyDown(Mp1 And $FFFF, (Mp2 Shr 16) And $FFFF);
    WM_CONTROL :
      If (Mp1 And $FFFF) = idList Then
        If (((Mp1 Shr 16) And $FFFF) = LN_SELECT) Or (((Mp1 Shr 16) And $FFFF) = LN_ENTER) Then
          LbListNote((Mp1 Shr 16) And $FFFF);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        idQuick : LbStart(1);
        idNew : If LbInRoom Then Dummy := GnGo(LbConn) Else LbStart(2);
        idJoin : LbStart(3);
        idRefresh : If Not LbInRoom Then LbStart(4);
        idCancel : LbCancel;
      End;
    WM_CLOSE : LbCancel;
  Else
    LobbyProc := WinDefWindowProc(H, Msg_, Mp1, Mp2);
  End;
End;

{ GnLobbyEx : boite modale "Jouer en ligne". Rend la poignee de la
  connexion quand la partie commence (etat gsPlay), 0 si le joueur annule.
  PRoom (0 permis) : nom du salon que cree le bouton Nouveau salon (par
  exemple le circuit et le nombre de tours choisis par l'hote). La liste
  de droite montre les salons ouverts du jeu (Actualiser, puis toutes les
  3 s ; double-clic : rejoindre), puis les joueurs du salon. }
Function GnLobbyEx(HOwner, PGame, PTitle, MaxPl, PRoom : LongInt) : LongInt;
Var Fl, CX, CY, N : LongInt; Rc : Array[0..3] Of LongInt; Q : Array[0..7] Of LongInt; Hst, Prt, Usr, Kf, Sts : String;
Begin
  GnLobbyEx := 0;
  If LbFr <> 0 Then Exit;                        { une seule boite a la fois }
  LbGame := Copy(UpStr(Trim(GetZ(PGame))), 1, 16);
  LbTitle := Copy(Trim(GetZ(PTitle)), 1, 50);
  If LbTitle = '' Then LbTitle := LbGame;
  LbName := '';
  If PRoom <> 0 Then LbName := Copy(Trim(GetZ(PRoom)), 1, 32);
  If (MaxPl < 2) Or (MaxPl > MaxSl) Then MaxPl := 2;
  LbMax := MaxPl; LbOwner := HOwner;
  LbConn := 0; LbRes := 0; LbMode := 0; NLbCtl := 0;
  LbDone := False; LbSent := False; LbStatsDone := False; LbInRoom := False;
  LbListKind := 0; LbRmSeq := -1; LbListT := 0; NLbRm := 0; LbListSig := '';
  IniPath := 'C:\GAMENET.INI';
  Hst := ''; Prt := IStr(DefPort); Usr := ''; Kf := ''; Sts := '1';
  If ReadText(IniPath, N) Then
  Begin
    Hst := IniVal(N, 'SERVEUR'); Usr := IniVal(N, 'JOUEUR'); Kf := IniVal(N, 'CLEF');
    If IniVal(N, 'PORT') <> '' Then Prt := IniVal(N, 'PORT');
    If IniVal(N, 'STATS') <> '' Then Sts := IniVal(N, 'STATS');
  End;
  Dummy := WinRegisterClass(0, Z('GameNetLobby'), ExpAddr(91), $10, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  LbCl := 0;
  LbFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GameNetLobby'), Z2('Jouer en ligne - ' + LbTitle), 0, 0, 0,
                             LongInt(@LbCl));
  If (LbFr = 0) Or (LbCl = 0) Then
  Begin
    If LbFr <> 0 Then Dummy := WinDestroyWindow(LbFr);
    LbFr := 0;
    Exit;
  End;
  LobbyOpen := True;
  If LbMax > 2 Then Lbl('Partie en ligne : ' + LbTitle + ' (2 '#133' ' + IStr(LbMax) + ' joueurs)', 12, 8, 596)
  Else Lbl('Partie en ligne : ' + LbTitle + ' (' + IStr(LbMax) + ' joueurs)', 12, 8, 596);
  Lbl('Serveur :', 12, 38, 116); Dummy := Entry(idHost, Hst, 128, 38, 172, 0);
  Lbl('Port :', 12, 66, 116); Dummy := Entry(idPort, Prt, 128, 66, 60, 0);
  Lbl('Joueur :', 12, 94, 116); Dummy := Entry(idUser, Usr, 128, 94, 172, 0);
  Lbl('Mot de passe :', 12, 122, 116); Dummy := Entry(idPass, '', 128, 122, 172, ES_UNREADABLE);
  Lbl('Clef (.GSK) :', 12, 150, 116); Dummy := Entry(idKeyF, Kf, 128, 150, 172, 0);
  Dummy := Ctl(WC_STATIC, 'Sans mot de passe ni clef : invit'#130' (clef .GSK : Serveur de jeux).',
               SS_TEXT Or DT_WORDBREAK, 12, 176, 288, 34, 0);
  Dummy := Ctl(WC_BUTTON, 'Envoyer mes statistiques', BS_AUTOCHECKBOX Or WS_TABSTOP, 12, 212, 288, 22, idStats);
  If Sts <> '0' Then Dummy := WinSendMsg(DItem(idStats), BM_SETCHECK, 1, 0);
  Lbl('Salon n'#248' :', 12, 240, 116); Dummy := Entry(idRoom, '', 128, 240, 60, 0);
  Lbl('(ou la liste)', 196, 240, 104);
  Dummy := Ctl(WC_STATIC, 'Salons ouverts :', SS_TEXT Or DT_VCENTER, 312, 38, 296, 22, idListLbl);
  Dummy := Ctl(WC_LISTBOX, '', WS_TABSTOP, 312, 62, 296, 200, idList);
  Dummy := Ctl(WC_STATIC, 'Choisissez une partie rapide, un nouveau salon ou un salon '#133' rejoindre (Actualiser : ' +
               'liste des salons du serveur).', SS_TEXT Or DT_WORDBREAK, 12, 270, 596, 44, idStatus);
  Dummy := Ctl(WC_BUTTON, 'Partie rapide', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 12, 320, 110, 28, idQuick);
  Dummy := Ctl(WC_BUTTON, 'Nouveau salon', BS_PUSHBUTTON Or WS_TABSTOP, 128, 320, 116, 28, idNew);
  Dummy := Ctl(WC_BUTTON, 'Rejoindre', BS_PUSHBUTTON Or WS_TABSTOP, 250, 320, 90, 28, idJoin);
  Dummy := Ctl(WC_BUTTON, 'Actualiser', BS_PUSHBUTTON Or WS_TABSTOP, 346, 320, 90, 28, idRefresh);
  Dummy := Ctl(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 528, 320, 80, 28, idCancel);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := LbW; Rc[3] := LbH_;
  Dummy := WinCalcFrameRect(LbFr, LongInt(@Rc), 0);
  CX := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); CY := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  CX := (CX - (Rc[2] - Rc[0])) Div 2; If CX < 0 Then CX := 0;
  CY := (CY - (Rc[3] - Rc[1])) Div 2; If CY < 0 Then CY := 0;
  Dummy := WinSetWindowPos(LbFr, HWND_TOP, CX, CY, Rc[2] - Rc[0], Rc[3] - Rc[1],
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  If HOwner <> 0 Then Dummy := WinEnableWindow(HOwner, 0);
  If Hst = '' Then Dummy := WinSetFocus(HWND_DESKTOP, DItem(idHost))
  Else If Usr = '' Then Dummy := WinSetFocus(HWND_DESKTOP, DItem(idUser))
  Else Dummy := WinSetFocus(HWND_DESKTOP, DItem(idPass));
  { boucle modale : les messages des autres fenetres du programme
    continuent d'etre distribues }
  While Not LbDone Do
  Begin
    If WinGetMsg(0, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      LbCancel;
      Break;
    End;
    Dummy := WinDispatchMsg(0, LongInt(@Q));
  End;
  Dummy := WinStopTimer(0, LbCl, 1);
  If HOwner <> 0 Then Dummy := WinEnableWindow(HOwner, 1);
  Dummy := WinDestroyWindow(LbFr);
  LbFr := 0; LbCl := 0; NLbCtl := 0;
  LobbyOpen := False;
  If HOwner <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, HOwner);
  GnLobbyEx := LbRes;
End;

Function GnLobby(HOwner, PGame, PTitle, MaxPl : LongInt) : LongInt;
Begin
  GnLobby := GnLobbyEx(HOwner, PGame, PTitle, MaxPl, 0);
End;

exports
  GnVersion Index 1 Name 'GNVERSION',
  GnOpen Index 2 Name 'GNOPEN',
  GnState Index 3 Name 'GNSTATE',
  GnError Index 4 Name 'GNERROR',
  GnPoll Index 5 Name 'GNPOLL',
  GnQuick Index 6 Name 'GNQUICK',
  GnCreate Index 7 Name 'GNCREATE',
  GnJoin Index 8 Name 'GNJOIN',
  GnLeave Index 9 Name 'GNLEAVE',
  GnGo Index 10 Name 'GNGO',
  GnList Index 11 Name 'GNLIST',
  GnNext Index 12 Name 'GNNEXT',
  GnSend Index 13 Name 'GNSEND',
  GnChat Index 14 Name 'GNCHAT',
  GnResult Index 15 Name 'GNRESULT',
  GnSyncStats Index 16 Name 'GNSYNCSTATS',
  GnInfo Index 17 Name 'GNINFO',
  GnPeerName Index 18 Name 'GNPEERNAME',
  GnPing Index 19 Name 'GNPING',
  GnClose Index 20 Name 'GNCLOSE',
  GnTop Index 21 Name 'GNTOP',
  GnLobby Index 22 Name 'GNLOBBY',
  GnLobbyEx Index 23 Name 'GNLOBBYEX',
  GnThread Index 90 Name 'GNTHREAD',
  LobbyProc Index 91 Name 'LOBBYPROC';

BEGIN
  NetReady := False; LbFr := 0; LbCl := 0; RndCtr := 0; LobbyOpen := False;
END.
