{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote de systeme de fichiers installable distant VBOXSF.IFS
                de OS/2-0 : dossiers partages de VirtualBox (service HGCM
                VBoxSharedFolders du peripherique VMMDev).
}

Library VBOXSF;

{$R-,S-,I-}
{$IMAGEBASE $00EC0000}

{ Compilation : OS2PC VBOXSF.PAS VBOXSF.IFS   (produit VBOXSF.IFS)

  Les "Dossiers partages" de VirtualBox (Configuration de la machine,
  Dossiers partages : nom BACKUP, chemin sur l'hote) ne passent pas par
  le reseau : les Additions invitee les lisent par le peripherique
  d'integration VMMDev (PCI 80EEh:CAFEh, VBOXGST.DLL), en appels HGCM
  (Host-Guest Communication Manager) au service "VBoxSharedFolders" de
  l'hote. Windows les montre sous le nom \\VBOXSVR\BACKUP, mais VBOXSVR
  n'est pas un serveur SMB : SMB.IFS ne le trouve pas (DNS).

  VBOXSF.IFS est un FSD distant (FSA_REMOTE), comme SMB.IFS ; le noyau le
  charge a la demande (C:\VBOXSF.IFS) au premier DosFSAttach :

    DosFSAttach("Z:", "VBOXSF", "BACKUP" 0 "" 0 "" 0 ["L" 0], cb, FS_ATTACH)

  ("\\VBOXSVR\BACKUP" est aussi accepte). Il programme le VMMDev comme
  le pilote VBoxSF des Additions pour Windows :
    - requetes HGCM Connect (service VBoxSharedFolders), Call32 et
      Disconnect : bloc en memoire (en-tete de 24 octets, version
      10001h) dont l'adresse physique est ecrite dans le port du VMMDev
      (BAR0) ; reponse differee (VINF_HGCM_ASYNC_EXECUTE) : attente du
      drapeau VBOX_HGCM_REQ_DONE ; parametres 32 et 64 bits et tampons
      LinAddr (la region des DLL est projetee a l'identique : adresse
      lineaire = adresse physique) ;
    - fonctions du service (shflsvc.h) : MAP_FOLDER (nom du partage,
      separateur \, sans casse), CREATE (ouvrir, creer, remplacer,
      consulter : SHFLCREATEPARMS), READ, WRITE, CLOSE, LIST (SHFLDIRINFO),
      INFORMATION (SHFLFSOBJINFO : taille, heures, attributs ; SHFLVOLINFO :
      espace du volume), REMOVE, RENAME, FLUSH, UNMAP_FOLDER ;
    - noms en UTF-16 (le defaut du service, comme Windows) convertis depuis
      et vers la page de codes 850 ; heures RTTIMESPEC (ns depuis 1970)
      converties en date et heure DOS ; attributs DOS de RTFSOBJATTR.
  Les points d'entree FS_* sont ceux d'un FSD d'OS/2 (convention _System) ;
  le noyau les appelle avec le numero d'unite comme hVPB (3 = D:, 25 = Z:).
  Le VMMDev doit connaitre l'invite (ReportGuestInfo) : VBOXGST.DLL le
  fait (souris integree, ecran) ; VBOXSF.IFS l'appelle, ou le fait lui-meme
  si VBOXGST.DLL manque. VBOXSFLASTERROR rend le texte de la derniere erreur
  (boites de l'Explorateur OS2-Zero).

  Transport d'essai : VBOXSFTEST(adresse IPv4, port) envoie les requetes
  HGCM (et le contenu de leurs tampons) par TCP a un simulateur de l'hote
  au lieu du port du VMMDev (essais dans QEMU, qui n'a pas de VMMDev).
  Sans appel a VBOXSFTEST, seul le vrai VMMDev est utilise. }

Const
  FS_NAME      = 'VBOXSF';
  FS_ATTRIBUTE = 1;                   { FSA_REMOTE }

  NO_ERROR = 0; ERROR_INVALID_FUNCTION = 1; ERROR_FILE_NOT_FOUND = 2; ERROR_PATH_NOT_FOUND = 3;
  ERROR_TOO_MANY_OPEN_FILES = 4; ERROR_ACCESS_DENIED = 5; ERROR_INVALID_HANDLE = 6;
  ERROR_NOT_ENOUGH_MEMORY = 8; ERROR_INVALID_DRIVE = 15; ERROR_NOT_SAME_DEVICE = 17;
  ERROR_NO_MORE_FILES = 18; ERROR_WRITE_PROTECT = 19; ERROR_GEN_FAILURE = 31;
  ERROR_SHARING_VIOLATION = 32; ERROR_LOCK_VIOLATION = 33; ERROR_NOT_SUPPORTED = 50;
  ERROR_BAD_NETPATH = 53; ERROR_UNEXP_NET_ERR = 59; ERROR_BAD_NET_NAME = 67;
  ERROR_FILE_EXISTS = 80; ERROR_ALREADY_ASSIGNED = 85; ERROR_INVALID_PARAMETER = 87;
  ERROR_OPEN_FAILED = 110; ERROR_BUFFER_OVERFLOW = 111; ERROR_DISK_FULL = 112;
  ERROR_INVALID_NAME = 123; ERROR_INVALID_LEVEL = 124; ERROR_DIR_NOT_EMPTY = 145;
  ERROR_FILENAME_EXCED_RANGE = 206;

  MaxNd = 26;                          { unites A: a Z: }
  MaxOpen = 64;
  MaxFind = 16;
  DatSz = 65536;                       { tampon des donnees (lecture, ecriture, LIST) }
  FindCap = 262144;                    { liste d'un dossier (une recherche) }
  SFD_MAGIC = $46534256;               { 'VBSF' }

  { VMMDev et HGCM (VMMDev.h, VMMDevCoreTypes.h) }
  HDR_VERSION = $10001;
  REQ_GUESTINFO = 50; REQ_HGCM_CONNECT = 60; REQ_HGCM_DISCONNECT = 61; REQ_HGCM_CALL32 = 62;
  VINF_HGCM_ASYNC_EXECUTE = 2903;
  HGCM_REQ_DONE = 1;
  PT_32 = 1; PT_64 = 2; PT_LIN = 4; PT_LIN_IN = 5; PT_LIN_OUT = 6;
  LOC_LOCALHOST_EXISTING = 2;

  { service VBoxSharedFolders (shflsvc.h) }
  FN_CREATE = 3; FN_CLOSE = 4; FN_READ = 5; FN_WRITE = 6; FN_LIST = 8; FN_INFORMATION = 9;
  FN_REMOVE = 11; FN_UNMAP_FOLDER = 13; FN_RENAME = 14; FN_FLUSH = 15; FN_MAP_FOLDER = 17;
  CF_LOOKUP = $1; CF_DIRECTORY = $4;
  CF_ACT_OPEN_IF_EXISTS = $0; CF_ACT_FAIL_IF_EXISTS = $10; CF_ACT_OVERWRITE_IF_EXISTS = $30;
  CF_ACT_CREATE_IF_NEW = $0; CF_ACT_FAIL_IF_NEW = $100;
  CF_ACCESS_READ = $1000; CF_ACCESS_WRITE = $2000; CF_ACCESS_ATTR_WRITE = $20000;
  SHFL_PATH_NOT_FOUND = 1; SHFL_FILE_NOT_FOUND = 2; SHFL_FILE_EXISTS = 3; SHFL_FILE_CREATED = 4;
  SHFL_FILE_REPLACED = 5;
  INFO_SET = 1; INFO_SIZE = 4; INFO_FILE = 8; INFO_VOLUME = $10;
  REMOVE_FILE = 1; REMOVE_DIR = 2;
  RENAME_FILE = 1; RENAME_DIR = 2;
  { RTFSOBJATTR.fMode }
  FM_TYPE_MASK = $F000; FM_TYPE_DIR = $4000; FM_TYPE_FILE = $8000;
  VERR_NO_MORE_FILES = -201;

  { page de codes 850 -> Unicode (80h a FFh) }
  Cp850 : Array[0..127] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC,
    $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8,
    $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE,
    $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C,
    $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF,
    $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2,
    $25A0, $00A0);

Type
  TBA = Array[0..$7FFFFFF] Of Byte;
  PBA = ^TBA;
  TVol = Record
    Used, Mapped : Boolean;
    Root : LongInt;                    { SHFLROOT du partage }
    SpcT, CSpc, CTot, CFree, CBps : LongInt;   { espace (FS_FSINFO), 5 s }
    Share : String[63];
  End;
  TOpen = Record
    Used, Wr : Boolean;
    Drv, Size, Attr, HLo, HHi : LongInt;   { SHFLHANDLE (64 bits) }
  End;
  TFind = Record
    Used : Boolean;
    Drv, Buf, N, Pos, Attr : LongInt;
    Mask : String;
  End;

{ acces a la memoire par adresse }
Type
  PB1 = ^Byte; PW2 = ^Word; PL4 = ^LongInt;

Function RB(A : LongInt) : LongInt;
Var Q : PB1;
Begin
  Q := Pointer(A);
  RB := Q^;
End;

Function RW(A : LongInt) : LongInt;
Var Q : PW2;
Begin
  Q := Pointer(A);
  RW := Q^;
End;

Function RL(A : LongInt) : LongInt;
Var Q : PL4;
Begin
  Q := Pointer(A);
  RL := Q^;
End;

Procedure WB(A, V : LongInt);
Var Q : PB1;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Procedure WW(A, V : LongInt);
Var Q : PW2;
Begin
  Q := Pointer(A);
  Q^ := V And $FFFF;
End;

Procedure WL(A, V : LongInt);
Var Q : PL4;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PFail, CbFail, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(Hmod, Ordinal, PName, PAddr : LongInt) : LongInt; External 'DOSCALLS';

Var
  Vols : Array[0..MaxNd - 1] Of TVol;
  Opens : Array[0..MaxOpen - 1] Of TOpen;
  Finds : Array[0..MaxFind - 1] Of TFind;
  ReqMem : Array[0..1023 + 15] Of Byte;         { requete HGCM }
  DatMem : Array[0..DatSz + 15] Of Byte;        { donnees }
  StrMem : Array[0..2047 + 15] Of Byte;         { deux chemins SHFLSTRING de 1 Ko }
  PrmMem : Array[0..255 + 15] Of Byte;          { SHFLCREATEPARMS, SHFLFSOBJINFO, SHFLVOLINFO }
  Req, Dat, Str1, Str2, Prm : LongInt;
  NParm : LongInt;                              { parametres deja poses (Call32) }
  IoPort, PciAddr, ClientId : LongInt;
  DevState : LongInt;                           { 0 pas encore vu, 1 pret, -1 absent, -2 hors service }
  HgBusy, InitDone : Boolean;
  LastMsg : String;
  { reponse de CREATE }
  CpLo, CpHi, CpRes : LongInt;
  CpAttr, CpSize, CpTime : LongInt;
  { transport d'essai (TCP) }
  TstIp, TstPort, TstSock : LongInt;
  FSock, FConn, FSend, FRecv, FClose, FInit, FSys : LongInt;
  TstA, TstN, TstT : Array[0..15] Of LongInt;
  NameZ : Array[0..63] Of Byte;

{ ==================================================================== }
{ Memoire et chaines                                                    }
{ ==================================================================== }

Procedure MoveMem(S, D, N : LongInt);
Begin
  If N > 0 Then Move(PBA(S)^[0], PBA(D)^[0], N);
End;

Procedure FillMem(D, N, V : LongInt);
Begin
  If N > 0 Then FillChar(PBA(D)^[0], N, V);
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function UpStr(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If (S[I] >= 'a') And (S[I] <= 'z') Then S[I] := Chr(Ord(S[I]) - 32);
  UpStr := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function GetZ(A : LongInt) : String;
Var S : String;
Begin
  S := '';
  If A <> 0 Then
    While (RB(A) <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(RB(A));
      Inc(A);
    End;
  GetZ := S;
End;

Procedure PutZ(A : LongInt; S : String; Cb : LongInt);
Var I : LongInt;
Begin
  If Cb <= 0 Then Exit;
  If Length(S) > Cb - 1 Then S := Copy(S, 1, Cb - 1);
  For I := 1 To Length(S) Do WB(A + I - 1, Ord(S[I]));
  WB(A + Length(S), 0);
End;

{ ==================================================================== }
{ Heures : RTTIMESPEC (ns depuis 1970, 64 bits) <-> date et heure DOS     }
{ ==================================================================== }

Function DaysFrom(Y, M, D : LongInt) : LongInt;
Var A, Era, Yoe, Doy, Doe : LongInt;
Begin
  If M <= 2 Then Y := Y - 1;
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then A := M - 3 Else A := M + 9;
  Doy := (153 * A + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFrom := Era * 146097 + Doe - 719468;
End;

Function UnixToDos(T : LongInt) : LongInt;
Var Days, Secs, Z, Era, Doe, Yoe, Y, Doy, Mp, D, M : LongInt;
Begin
  If T < 315532800 Then T := 315532800;     { 1er janvier 1980 }
  Days := T Div 86400;
  Secs := T Mod 86400;
  Z := Days + 719468;
  Era := Z Div 146097;
  Doe := Z - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
  If Y > 2107 Then Y := 2107;
  UnixToDos := ((((Y - 1980) Shl 9) Or (M Shl 5) Or D) Shl 16) Or
               (((Secs Div 3600) Shl 11) Or (((Secs Div 60) Mod 60) Shl 5) Or ((Secs Mod 60) Div 2));
End;

Function DosToUnix(T : LongInt) : LongInt;
Var Dt, Tm, Y, M, D : LongInt;
Begin
  Dt := (T Shr 16) And $FFFF;
  Tm := T And $FFFF;
  Y := 1980 + (Dt Shr 9);
  M := (Dt Shr 5) And 15;
  D := Dt And 31;
  If (M < 1) Or (M > 12) Then M := 1;
  If D < 1 Then D := 1;
  DosToUnix := DaysFrom(Y, M, D) * 86400 + (Tm Shr 11) * 3600 + ((Tm Shr 5) And 63) * 60 +
               (Tm And 31) * 2;
End;

{ RTTIMESPEC en A -> date et heure DOS }
Function NsDos(A : LongInt) : LongInt;
Var F, L : Double; Lo, Hi : LongInt;
Begin
  Lo := RL(A); Hi := RL(A + 4);
  If (Lo = 0) And (Hi = 0) Then
  Begin
    NsDos := (1 Shl 21) Or (1 Shl 16);
    Exit;
  End;
  L := Lo;
  If L < 0 Then L := L + 4294967296.0;
  F := (Hi * 4294967296.0 + L) / 1000000000.0;
  If F < 315532800.0 Then F := 315532800.0;
  If F > 2147483000.0 Then F := 2147483000.0;
  NsDos := UnixToDos(Trunc(F));
End;

{ date et heure DOS -> RTTIMESPEC en A (8 octets) }
Procedure DosNs(T, A : LongInt);
Var F, H : Double; Hi, Lo : LongInt;
Begin
  F := DosToUnix(T) * 1000000000.0;
  H := Int(F / 4294967296.0);
  Hi := Trunc(H);
  F := F - H * 4294967296.0;
  If F >= 2147483648.0 Then Lo := Trunc(F - 4294967296.0) Else Lo := Trunc(F);
  WL(A, Lo); WL(A + 4, Hi);
End;

{ entier de 64 bits non signe en A -> LongInt (plafonne a 2 Go - 1) }
Function Cap64(A : LongInt) : LongInt;
Begin
  If (RL(A + 4) <> 0) Or (RL(A) < 0) Then Cap64 := $7FFFFFFF Else Cap64 := RL(A);
End;

Function Dbl64(A : LongInt) : Double;
Var L : Double;
Begin
  L := RL(A);
  If L < 0 Then L := L + 4294967296.0;
  Dbl64 := RL(A + 4) * 4294967296.0 + L;
End;

{ SHFLFSOBJINFO en A -> CpAttr (attributs d'OS/2), CpSize, CpTime }
Procedure InfoOf(A : LongInt);
Var M : LongInt;
Begin
  CpSize := Cap64(A);
  CpTime := NsDos(A + 24);                       { modification }
  M := RL(A + 48);
  CpAttr := (M Shr 16) And $27;
  If (M And FM_TYPE_MASK) = FM_TYPE_DIR Then
  Begin
    CpAttr := (CpAttr Or $10) And Not 1;
    CpSize := 0;
  End
  { hote Unix : pas de droit d'ecriture = lecture seule }
  Else If ((M And $1FF) <> 0) And ((M And $92) = 0) Then CpAttr := CpAttr Or 1;
End;

{ RTFSOBJATTR.fMode d'un fichier (attributs d'OS/2 A) ou d'un dossier }
Function ModeOf(A : LongInt; Dir : Boolean) : LongInt;
Var M : LongInt;
Begin
  If Dir Then M := FM_TYPE_DIR Or $1FF Or ($10 Shl 16)
  Else
  Begin
    M := FM_TYPE_FILE Or ((A And $27) Shl 16);
    If (A And 1) <> 0 Then M := M Or $124 Else M := M Or $1A4;   { 0444, 0644 }
  End;
  ModeOf := M;
End;

{ ==================================================================== }
{ Noms : page de codes 850 <-> UTF-16 (SHFLSTRING)                       }
{ ==================================================================== }

{ SHFLSTRING de S en A (u16Size, u16Length, UTF-16 + NUL) ; rend sa taille }
Function MkStr(A : LongInt; S : String) : LongInt;
Var I, C : LongInt;
Begin
  If Length(S) > 500 Then S := Copy(S, 1, 500);
  For I := 1 To Length(S) Do
  Begin
    C := Ord(S[I]);
    If C >= 128 Then C := Cp850[C - 128];
    WW(A + 4 + (I - 1) * 2, C);
  End;
  WW(A + 4 + Length(S) * 2, 0);
  WW(A, Length(S) * 2 + 2);
  WW(A + 2, Length(S) * 2);
  MkStr := 4 + Length(S) * 2 + 2;
End;

{ caractere Unicode -> page 850 ('_' s'il n'y est pas) }
Function UniCp(C : LongInt) : Char;
Var I : LongInt;
Begin
  UniCp := '_';
  If (C >= 32) And (C < 128) Then
  Begin
    UniCp := Chr(C);
    Exit;
  End;
  For I := 0 To 127 Do
    If Cp850[I] = C Then
    Begin
      UniCp := Chr(128 + I);
      Exit;
    End;
End;

{ nom UTF-16 de Len octets en A ; Ok faux s'il depasse 255 caracteres }
Function UniStr(A, Len : LongInt; Var Ok : Boolean) : String;
Var S : String; I, N : LongInt;
Begin
  S := '';
  N := Len Div 2;
  Ok := N <= 255;
  For I := 0 To MinL(N, 255) - 1 Do S := S + UniCp(RW(A + I * 2));
  UniStr := S;
End;

{ ==================================================================== }
{ VMMDev : PCI, ports, requetes                                         }
{ ==================================================================== }

Procedure OutL(P, V : LongInt);
Begin
  asm
    mov edx,P
    mov eax,V
    out dx,eax
  end;
End;

Function InL(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  asm
    mov edx,P
    in eax,dx
    mov R,eax
  end;
  InL := R;
End;

Function PciRead(A, Reg : LongInt) : LongInt;
Begin
  OutL($CF8, A Or (Reg And $FC));
  PciRead := InL($CFC);
End;

Procedure PciWrite(A, Reg, V : LongInt);
Begin
  OutL($CF8, A Or (Reg And $FC));
  OutL($CFC, V);
End;

Function FindDev : Boolean;
Var Bus, Dev, A, Bar : LongInt;
Begin
  FindDev := False;
  PciAddr := 0;
  For Bus := 0 To 3 Do
    For Dev := 0 To 31 Do
    Begin
      A := $80000000 Or (Bus Shl 16) Or (Dev Shl 11);
      If (PciAddr = 0) And (PciRead(A, 0) = $CAFE80EE) Then PciAddr := A;
    End;
  If PciAddr = 0 Then Exit;
  Bar := PciRead(PciAddr, $10);
  If (Bar And 1) = 0 Then Exit;
  IoPort := Bar And $FFFC;
  PciWrite(PciAddr, 4, PciRead(PciAddr, 4) Or 7);
  FindDev := IoPort <> 0;
End;

{ appel d'un point d'entree _System (quatre arguments au plus) }
Function Call4(F, A, B, C, D : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
  Begin
    asm
      mov eax,D
      push eax
      mov eax,C
      push eax
      mov eax,B
      push eax
      mov eax,A
      push eax
      mov eax,F
      call eax
      add esp,16
      mov R,eax
    end;
  End;
  Call4 := R;
End;

{ preparer une requete de Size octets (en-tete compris) }
Procedure NewReq(Typ, Size : LongInt);
Begin
  FillMem(Req, Size, 0);
  WL(Req, Size); WL(Req + 4, HDR_VERSION); WL(Req + 8, Typ);
  WL(Req + 12, -1);
End;

{ ---- transport d'essai : la requete et ses tampons par TCP ---- }

Function TstAll(Recv : Boolean; A, N : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  TstAll := False;
  K := 0;
  While K < N Do
  Begin
    If Recv Then R := Call4(FRecv, TstSock, A + K, N - K, 0)
    Else R := Call4(FSend, TstSock, A + K, N - K, 0);
    If R <= 0 Then Exit;
    K := K + R;
  End;
  TstAll := True;
End;

Function TstOpen : Boolean;
Var A : Array[0..15] Of Byte; S : LongInt;
Begin
  TstOpen := TstSock >= 0;
  If TstSock >= 0 Then Exit;
  Call4(FInit, 0, 0, 0, 0);
  S := Call4(FSock, 2, 1, 6, 0);
  If S < 0 Then Exit;
  Call4(FSys, S, 0, 0, 0);
  FillMem(LongInt(@A[0]), 16, 0);
  A[0] := 16; A[1] := 2; A[2] := (TstPort Shr 8) And 255; A[3] := TstPort And 255;
  WL(LongInt(@A[4]), TstIp);
  If Call4(FConn, S, LongInt(@A[0]), 16, 0) <> 0 Then
  Begin
    Call4(FClose, S, 0, 0, 0);
    Exit;
  End;
  TstSock := S;
  TstOpen := True;
End;

{ envoi : taille, requete, contenu des tampons LinAddr ; reponse : la
  requete et les tampons (memes tailles) }
Function TstXmit : Boolean;
Var N, I, Cnt, P, Nb : LongInt;
Begin
  TstXmit := False;
  If Not TstOpen Then Exit;
  N := RL(Req);
  Nb := 0;
  If RL(Req + 8) = REQ_HGCM_CALL32 Then
  Begin
    Cnt := RL(Req + 40);
    For I := 0 To Cnt - 1 Do
    Begin
      P := Req + 44 + I * 12;
      If ((RL(P) = PT_LIN) Or (RL(P) = PT_LIN_IN) Or (RL(P) = PT_LIN_OUT)) And (Nb < 16) Then
      Begin
        TstA[Nb] := RL(P + 8); TstN[Nb] := RL(P + 4);
        If TstA[Nb] = 0 Then TstN[Nb] := 0;
        Inc(Nb);
      End;
    End;
  End;
  If Not TstAll(False, LongInt(@N), 4) Then Exit;
  If Not TstAll(False, Req, N) Then Exit;
  For I := 0 To Nb - 1 Do
    If Not TstAll(False, TstA[I], TstN[I]) Then Exit;
  If Not TstAll(True, Req, N) Then Exit;
  For I := 0 To Nb - 1 Do
    If Not TstAll(True, TstA[I], TstN[I]) Then Exit;
  TstXmit := True;
End;

Procedure TstDrop;
Begin
  If TstSock >= 0 Then Call4(FClose, TstSock, 0, 0, 0);
  TstSock := -1;
End;

{ envoyer la requete preparee ; rend le code de l'hote (VINF/VERR) : celui
  du VMMDev, puis celui de la fonction du service (Call32) }
Function Xmit : LongInt;
Var R, T0, Typ : LongInt;
Begin
  Typ := RL(Req + 8);
  If TstIp <> 0 Then
  Begin
    If Not TstXmit Then
    Begin
      TstDrop;
      Xmit := -2900;
      LastMsg := 'Simulateur de l''hote VirtualBox injoignable (VBOXSFTEST).';
      Exit;
    End;
  End
  Else
  Begin
    OutL(IoPort, Req);
    If RL(Req + 12) = VINF_HGCM_ASYNC_EXECUTE Then
    Begin
      { reponse differee : l'hote pose VBOX_HGCM_REQ_DONE }
      T0 := KTicks;
      While (RL(Req + 24) And HGCM_REQ_DONE) = 0 Do
      Begin
        DosSleep(1);
        If KTicks - T0 > 120000 Then
        Begin
          { le bloc reste a l'hote : ne plus s'en servir }
          DevState := -2;
          LastMsg := 'L''hote VirtualBox ne repond plus (requete HGCM sans reponse).';
          Xmit := -40;                            { VERR_TIMEOUT }
          Exit;
        End;
      End;
    End;
  End;
  R := RL(Req + 12);
  If R = VINF_HGCM_ASYNC_EXECUTE Then R := 0;
  If (R >= 0) And (Typ >= REQ_HGCM_CONNECT) And (Typ <= REQ_HGCM_CALL32) Then R := RL(Req + 28);
  Xmit := R;
End;

{ ---- Call32 : en-tete, puis les parametres un a un ---- }

Procedure CallBegin(Fn, N : LongInt);
Begin
  NewReq(REQ_HGCM_CALL32, 44 + N * 12);
  WL(Req + 32, ClientId); WL(Req + 36, Fn); WL(Req + 40, N);
  NParm := 0;
End;

Procedure P32(V : LongInt);
Begin
  WL(Req + 44 + NParm * 12, PT_32); WL(Req + 48 + NParm * 12, V);
  Inc(NParm);
End;

Procedure P64(Lo, Hi : LongInt);
Begin
  WL(Req + 44 + NParm * 12, PT_64); WL(Req + 48 + NParm * 12, Lo); WL(Req + 52 + NParm * 12, Hi);
  Inc(NParm);
End;

Procedure PBuf(T, A, N : LongInt);
Begin
  WL(Req + 44 + NParm * 12, T); WL(Req + 48 + NParm * 12, N); WL(Req + 52 + NParm * 12, A);
  Inc(NParm);
End;

{ valeur 32 bits du parametre I apres l'appel }
Function PVal(I : LongInt) : LongInt;
Begin
  PVal := RL(Req + 48 + I * 12);
End;

{ ==================================================================== }
{ Erreurs                                                               }
{ ==================================================================== }

{ code IPRT (VERR_*) -> erreur d'OS/2 }
Function SfErr(R : LongInt) : LongInt;
Begin
  If R >= 0 Then
  Begin
    SfErr := NO_ERROR;
    Exit;
  End;
  Case R Of
    -102, -78 : SfErr := ERROR_FILE_NOT_FOUND;
    -103, -126 : SfErr := ERROR_PATH_NOT_FOUND;
    -10, -38, -127 : SfErr := ERROR_ACCESS_DENIED;
    -113 : SfErr := ERROR_WRITE_PROTECT;
    -105 : SfErr := ERROR_FILE_EXISTS;
    -114 : SfErr := ERROR_SHARING_VIOLATION;
    -116 : SfErr := ERROR_LOCK_VIOLATION;
    -106 : SfErr := ERROR_TOO_MANY_OPEN_FILES;
    -104, -58 : SfErr := ERROR_INVALID_NAME;
    -120 : SfErr := ERROR_FILENAME_EXCED_RANGE;
    -125 : SfErr := ERROR_DIR_NOT_EMPTY;
    -119 : SfErr := ERROR_NOT_SAME_DEVICE;
    -152, -128 : SfErr := ERROR_DISK_FULL;
    -4 : SfErr := ERROR_INVALID_HANDLE;
    -2 : SfErr := ERROR_INVALID_PARAMETER;
    -12, -36, -37 : SfErr := ERROR_NOT_SUPPORTED;
    -2900 : SfErr := ERROR_BAD_NETPATH;
    VERR_NO_MORE_FILES : SfErr := ERROR_NO_MORE_FILES;
  Else
    SfErr := ERROR_UNEXP_NET_ERR;
  End;
End;

{ ==================================================================== }
{ Connexion au service et partages                                      }
{ ==================================================================== }

Procedure HgEnter;
Begin
  While HgBusy Do DosSleep(1);
  HgBusy := True;
End;

Procedure HgLeave;
Begin
  HgBusy := False;
End;

{ l'invite doit etre connue du VMMDev : VBOXGST.DLL (ReportGuestInfo,
  version de l'hote...) ; sans lui, ReportGuestInfo ici }
Procedure GuestReady;
Var H, F, R : LongInt; Fail : Array[0..63] Of Byte; P : Array[0..7] Of LongInt;
Begin
  H := 0; F := 0; R := 0;
  PutZ(LongInt(@NameZ), 'VBOXGST', 64);
  If DosLoadModule(LongInt(@Fail), 64, LongInt(@NameZ), LongInt(@H)) = 0 Then
  Begin
    PutZ(LongInt(@NameZ), 'VBOXGUESTREQUEST', 64);
    If DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@F)) = 0 Then
    Begin
      FillMem(LongInt(@P), 32, 0);
      P[0] := 1;
      R := Call4(F, LongInt(@P), 0, 0, 0);
    End;
  End;
  If R = 1 Then Exit;
  NewReq(REQ_GUESTINFO, 32);
  WL(Req + 24, $00010004); WL(Req + 28, $41000);    { interface du VMMDev, OS/2 Warp 3 }
  OutL(IoPort, Req);
End;

{ peripherique et service : 0 ou erreur d'OS/2 (LastMsg) }
Function DevEnsure : LongInt;
Var R : LongInt;
Begin
  DevEnsure := NO_ERROR;
  If DevState = 1 Then Exit;
  DevEnsure := ERROR_BAD_NETPATH;
  If DevState = -2 Then
  Begin
    LastMsg := 'L''hote VirtualBox ne repond plus : redemarrez OS/2-0.';
    Exit;
  End;
  If TstIp = 0 Then
  Begin
    If (IoPort = 0) And Not FindDev Then
    Begin
      DevState := -1;
      LastMsg := 'Ce PC n''est pas une machine virtuelle VirtualBox (pas de VMMDev, PCI 80EE:CAFE).';
      Exit;
    End;
    GuestReady;
  End;
  NewReq(REQ_HGCM_CONNECT, 168);
  WL(Req + 32, LOC_LOCALHOST_EXISTING);
  PutZ(Req + 36, 'VBoxSharedFolders', 128);
  R := Xmit;
  If R < 0 Then
  Begin
    If R = -2900 Then
      LastMsg := 'Service VBoxSharedFolders absent de l''hote VirtualBox (code ' + IStr(R) + ').'
    Else
      LastMsg := 'Connexion au service VBoxSharedFolders refusee (code ' + IStr(R) + ').';
    Exit;
  End;
  ClientId := RL(Req + 164);
  DevState := 1;
  DevEnsure := NO_ERROR;
End;

{ partage de l'unite D : MAP_FOLDER si besoin }
Function VolEnsure(D : LongInt) : LongInt;
Var R, L : LongInt;
Begin
  VolEnsure := NO_ERROR;
  If Vols[D].Mapped Then Exit;
  R := DevEnsure;
  VolEnsure := R;
  If R <> NO_ERROR Then Exit;
  L := MkStr(Str1, Vols[D].Share);
  CallBegin(FN_MAP_FOLDER, 4);
  PBuf(PT_LIN_IN, Str1, L);
  P32(0);                                      { SHFLROOT rendu }
  P32($5C);                                    { separateur \ }
  P32(0);                                      { noms sans casse }
  R := Xmit;
  If R < 0 Then
  Begin
    If (R = -102) Or (R = -103) Or (R = -78) Or (R = -2) Then
    Begin
      LastMsg := 'Le dossier partage ' + Vols[D].Share + ' n''existe pas dans les parametres de la machine ' +
                 'VirtualBox (Configuration, Dossiers partages).';
      VolEnsure := ERROR_BAD_NET_NAME;
    End
    Else
    Begin
      LastMsg := 'VirtualBox refuse le dossier partage ' + Vols[D].Share + ' (code ' + IStr(R) + ').';
      VolEnsure := SfErr(R);
      If SfErr(R) = ERROR_UNEXP_NET_ERR Then VolEnsure := ERROR_BAD_NET_NAME;
    End;
    Exit;
  End;
  Vols[D].Root := PVal(1);
  Vols[D].Mapped := True;
End;

Procedure VolUnmap(D : LongInt);
Begin
  If Not Vols[D].Mapped Then Exit;
  If DevState = 1 Then
  Begin
    CallBegin(FN_UNMAP_FOLDER, 1);
    P32(Vols[D].Root);
    Xmit;
  End;
  Vols[D].Mapped := False;
End;

{ ==================================================================== }
{ Requetes sur les fichiers                                             }
{ ==================================================================== }

{ CREATE de \Rel (Flags SHFL_CF_*, Mode : fMode d'un nouvel objet) ; code
  IPRT ; CpLo/CpHi (SHFL_HANDLE_NIL : rien d'ouvert), CpRes, CpAttr,
  CpSize, CpTime }
Function SfCreate(D : LongInt; Rel : String; Flags, Mode : LongInt) : LongInt;
Var R, L : LongInt;
Begin
  FillMem(Prm, 108, 0);
  WL(Prm, -1); WL(Prm + 4, -1);
  WL(Prm + 12, Flags);
  WL(Prm + 16 + 48, Mode);
  L := MkStr(Str1, '\' + Rel);
  CallBegin(FN_CREATE, 3);
  P32(Vols[D].Root);
  PBuf(PT_LIN_IN, Str1, L);
  PBuf(PT_LIN, Prm, 108);
  R := Xmit;
  CpLo := RL(Prm); CpHi := RL(Prm + 4); CpRes := RL(Prm + 8);
  If R < 0 Then
  Begin
    CpLo := -1; CpHi := -1;
  End
  Else InfoOf(Prm + 16);
  SfCreate := R;
End;

Function Opened : Boolean;
Begin
  Opened := Not ((CpLo = -1) And (CpHi = -1));
End;

Procedure SfClose(D, Lo, Hi : LongInt);
Begin
  CallBegin(FN_CLOSE, 2);
  P32(Vols[D].Root);
  P64(Lo, Hi);
  Xmit;
End;

{ consulter \Rel : 0, ERROR_FILE_NOT_FOUND, ERROR_PATH_NOT_FOUND... ;
  CpAttr, CpSize, CpTime }
Function StatPath(D : LongInt; Rel : String) : LongInt;
Var R : LongInt;
Begin
  If Rel = '' Then
  Begin
    CpAttr := $10; CpSize := 0; CpTime := (1 Shl 21) Or (1 Shl 16);
    StatPath := NO_ERROR;
    Exit;
  End;
  R := SfCreate(D, Rel, CF_LOOKUP Or CF_ACT_FAIL_IF_NEW, 0);
  If Opened Then SfClose(D, CpLo, CpHi);
  If R < 0 Then StatPath := SfErr(R)
  Else If CpRes = SHFL_PATH_NOT_FOUND Then StatPath := ERROR_PATH_NOT_FOUND
  Else If CpRes <> SHFL_FILE_EXISTS Then StatPath := ERROR_FILE_NOT_FOUND
  Else StatPath := NO_ERROR;
End;

{ INFORMATION sur un objet ouvert : Flags SHFL_INFO_*, Cb octets en Prm }
Function SfInfo(D, Lo, Hi, Flags, Cb : LongInt) : LongInt;
Begin
  CallBegin(FN_INFORMATION, 5);
  P32(Vols[D].Root);
  P64(Lo, Hi);
  P32(Flags);
  P32(Cb);
  PBuf(PT_LIN, Prm, Cb);
  SfInfo := Xmit;
End;

{ heure de modification (DOS, 0 inchangee) et attributs (-1 inchanges)
  d'un objet ouvert }
Function SfSetBasic(D, Lo, Hi, T, A : LongInt; Dir : Boolean) : LongInt;
Begin
  FillMem(Prm, 92, 0);
  If T <> 0 Then DosNs(T, Prm + 24);
  If (A >= 0) And Not Dir Then WL(Prm + 48, ModeOf(A, False));
  SfSetBasic := SfErr(SfInfo(D, Lo, Hi, INFO_SET Or INFO_FILE, 92));
End;

{ changer l'heure et les attributs de \Rel }
Function SetPathBasic(D : LongInt; Rel : String; T, A : LongInt) : LongInt;
Var R : LongInt; Dir : Boolean; Lo, Hi : LongInt;
Begin
  R := StatPath(D, Rel);
  If R <> NO_ERROR Then
  Begin
    SetPathBasic := R;
    Exit;
  End;
  Dir := (CpAttr And $10) <> 0;
  If Dir Then
    R := SfCreate(D, Rel, CF_DIRECTORY Or CF_ACT_OPEN_IF_EXISTS Or CF_ACT_FAIL_IF_NEW Or CF_ACCESS_READ, 0)
  Else
    R := SfCreate(D, Rel, CF_ACT_OPEN_IF_EXISTS Or CF_ACT_FAIL_IF_NEW Or CF_ACCESS_READ Or CF_ACCESS_ATTR_WRITE, 0);
  If R < 0 Then
  Begin
    SetPathBasic := SfErr(R);
    Exit;
  End;
  If Not Opened Then
  Begin
    SetPathBasic := ERROR_FILE_NOT_FOUND;
    Exit;
  End;
  Lo := CpLo; Hi := CpHi;
  SetPathBasic := SfSetBasic(D, Lo, Hi, T, A, Dir);
  SfClose(D, Lo, Hi);
End;

{ ==================================================================== }
{ Chemins                                                                }
{ ==================================================================== }

{ Unite (0..25) d'une operation : CDFSI, sinon la lettre du chemin }
Function DrvOf(Pcdfsi, PName : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := -1;
  If Pcdfsi <> 0 Then D := RL(Pcdfsi);
  If ((D < 0) Or (D >= MaxNd)) And (PName <> 0) Then
    If RB(PName + 1) = 58 Then D := Ord(UpCase(Chr(RB(PName)))) - 65;
  If (D < 0) Or (D >= MaxNd) Then D := -1
  Else If Not Vols[D].Used Then D := -1;
  DrvOf := D;
End;

{ Chemin complet (Z:\A\B) -> chemin dans le partage (A\B) }
Function RelOf(PName : LongInt) : String;
Var S : String;
Begin
  S := GetZ(PName);
  If (Length(S) >= 2) And (S[2] = ':') Then Delete(S, 1, 2);
  While (S <> '') And (S[1] = '\') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  RelOf := S;
End;

Function HasWild(S : String) : Boolean;
Begin
  HasWild := (Pos('*', S) > 0) Or (Pos('?', S) > 0);
End;

{ comparaison avec jokers (sans casse), regles d'OS/2 : *.* et * : tout ;
  NOM.* accepte aussi NOM ; un masque termine par un point (*. ou A*.) :
  noms sans extension seulement ; ? accepte aussi l'absence de caractere
  en fin de nom ou devant le point du nom }
Function MatchMask(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  If (M = '*.*') Or (M = '*') Then
  Begin
    MatchMask := True;
    Exit;
  End;
  N := UpStr(N); M := UpStr(M);
  If (Length(M) > 1) And (M[Length(M)] = '.') And (N <> '.') And (N <> '..') Then
  Begin
    While (M <> '') And (M[Length(M)] = '.') Do Delete(M, Length(M), 1);
    If (M = '') Or (Pos('.', N) > 0) Then
    Begin
      MatchMask := False;
      Exit;
    End;
  End;
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J < Length(M)) And (M[J] = '?') And (N[I] = '.') And ((M[J + 1] = '.') Or (M[J + 1] = '?')) Then Inc(J)
    Else If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin MatchMask := False; Exit; End;
  End;
  While (J <= Length(M)) And ((M[J] = '*') Or (M[J] = '.') Or (M[J] = '?')) Do Inc(J);
  MatchMask := J > Length(M);
End;

{ attributs d'OS/2 : caches, systeme et repertoires seulement s'ils sont demandes }
Function AttrOk(A, Want : LongInt) : Boolean;
Begin
  AttrOk := ((A And $16) And Not Want) = 0;
End;

{ FILESTATUS (niveau 1, 24 octets ; niveau 2 : + cbList, 28 octets) }
Function PutStatus(A, Cb, Level, Attr, Size, T : LongInt) : LongInt;
Begin
  PutStatus := NO_ERROR;
  If ((Level = 1) And (Cb < 24)) Or ((Level = 2) And (Cb < 28)) Then
  Begin
    PutStatus := ERROR_BUFFER_OVERFLOW;
    Exit;
  End;
  WW(A, (T Shr 16) And $FFFF); WW(A + 2, T And $FFFF);
  WW(A + 4, (T Shr 16) And $FFFF); WW(A + 6, T And $FFFF);
  WW(A + 8, (T Shr 16) And $FFFF); WW(A + 10, T And $FFFF);
  WL(A + 12, Size);
  WL(A + 16, ((Size + 4095) Div 4096) * 4096);
  WL(A + 20, Attr And $37);
  If Level = 2 Then WL(A + 24, 4);
End;

{ ==================================================================== }
{ Points d'entree du FSD                                                }
{ ==================================================================== }

Function FS_INIT(PParm, PDevHlp, PMiniFsd : LongInt) : LongInt;
Var I : LongInt;
Begin
  If Not InitDone Then
  Begin
    For I := 0 To MaxNd - 1 Do
    Begin
      Vols[I].Used := False; Vols[I].Mapped := False;
    End;
    For I := 0 To MaxOpen - 1 Do Opens[I].Used := False;
    For I := 0 To MaxFind - 1 Do Finds[I].Used := False;
    Req := (LongInt(@ReqMem) + 15) And Not 15;
    Dat := (LongInt(@DatMem) + 15) And Not 15;
    Str1 := (LongInt(@StrMem) + 15) And Not 15;
    Str2 := Str1 + 1024;
    Prm := (LongInt(@PrmMem) + 15) And Not 15;
    IoPort := 0; PciAddr := 0; ClientId := 0; DevState := 0;
    TstIp := 0; TstPort := 0; TstSock := -1;
    HgBusy := False;
    LastMsg := '';
    InitDone := True;
  End;
  FS_INIT := NO_ERROR;
End;

{ pas de volume sur un disque : un FSD distant ne reconnait aucun volume }
Function FS_MOUNT(Flag, PVpfsi, PVpfsd, HVpb, PBoot : LongInt) : LongInt;
Begin
  FS_MOUNT := ERROR_INVALID_FUNCTION;
End;

{ ---------------------------------------------------------------------
  FS_ATTACH(flag, pDev, pvpfsd, pcdfsd, pParm, pLen)
    flag 0 (FS_ATTACH) : attacher l'unite pDev ("Z:") ; pParm : ASCIIZ
    nom du dossier partage (BACKUP ou \\VBOXSVR\BACKUP), puis deux chaines
    (utilisateur, mot de passe : ignorees) et des options facultatives
    ("L" : connexion differee, au premier acces) ;
    1 (FS_DETACH) : detacher ;
    2 (FS_ATTACH_INFO) : pParm <- "\\VBOXSVR\nom" 0 "" 0 "" 0 (*pLen :
    taille du tampon, puis octets ecrits). }
Function FS_ATTACH(Flag, PDev, PVpfsd, PCdfsd, PParm, PLen : LongInt) : LongInt;
Var D, R, P, I, K : LongInt; Name, S, Opt : String;
Begin
  FS_ATTACH := ERROR_INVALID_PARAMETER;
  If Not InitDone Then FS_INIT(0, 0, 0);
  If PDev = 0 Then Exit;
  D := Ord(UpCase(Chr(RB(PDev)))) - 65;
  If (D < 0) Or (D >= MaxNd) Then Exit;
  Case Flag Of
    0 :
      Begin
        If PParm = 0 Then Exit;
        If Vols[D].Used Then
        Begin
          FS_ATTACH := ERROR_ALREADY_ASSIGNED;
          Exit;
        End;
        Name := GetZ(PParm);
        P := PParm + Length(Name) + 1;
        S := GetZ(P); P := P + Length(S) + 1;
        S := GetZ(P); P := P + Length(S) + 1;
        Opt := '';
        If (PLen <> 0) And (P - PParm < RL(PLen)) Then Opt := UpStr(GetZ(P));
        { \\VBOXSVR\nom ou nom }
        For I := 1 To Length(Name) Do If Name[I] = '/' Then Name[I] := '\';
        While (Name <> '') And ((Name[Length(Name)] = '\') Or (Name[Length(Name)] = ' ')) Do
          Delete(Name, Length(Name), 1);
        While (Name <> '') And (Name[1] = ' ') Do Delete(Name, 1, 1);
        If Copy(Name, 1, 2) = '\\' Then
        Begin
          Delete(Name, 1, 2);
          K := Pos('\', Name);
          If K > 0 Then Delete(Name, 1, K) Else Name := '';
        End;
        If (Name = '') Or (Pos('\', Name) > 0) Or HasWild(Name) Or (Length(Name) > 63) Then
        Begin
          LastMsg := 'Nom de dossier partage incorrect : tapez le nom donne dans VirtualBox (par exemple BACKUP).';
          FS_ATTACH := ERROR_BAD_NET_NAME;
          Exit;
        End;
        HgEnter;
        Vols[D].Used := True; Vols[D].Mapped := False; Vols[D].SpcT := 0;
        Vols[D].Share := Name;
        LastMsg := '';
        If Pos('L', Opt) > 0 Then R := NO_ERROR
        Else R := VolEnsure(D);
        If R <> NO_ERROR Then Vols[D].Used := False;
        HgLeave;
        FS_ATTACH := R;
      End;
    1 :
      Begin
        If Not Vols[D].Used Then
        Begin
          FS_ATTACH := ERROR_INVALID_DRIVE;
          Exit;
        End;
        HgEnter;
        For I := 0 To MaxOpen - 1 Do
          If Opens[I].Used And (Opens[I].Drv = D) Then
          Begin
            If Vols[D].Mapped And (DevState = 1) Then SfClose(D, Opens[I].HLo, Opens[I].HHi);
            Opens[I].Used := False;
          End;
        For I := 0 To MaxFind - 1 Do
          If Finds[I].Used And (Finds[I].Drv = D) Then
          Begin
            If Finds[I].Buf <> 0 Then DosFreeMem(Finds[I].Buf);
            Finds[I].Used := False;
          End;
        VolUnmap(D);
        Vols[D].Used := False;
        HgLeave;
        FS_ATTACH := NO_ERROR;
      End;
    2 :
      Begin
        If Not Vols[D].Used Then
        Begin
          FS_ATTACH := ERROR_INVALID_DRIVE;
          Exit;
        End;
        If (PParm = 0) Or (PLen = 0) Then Exit;
        S := '\\VBOXSVR\' + Vols[D].Share;
        K := Length(S) + 3;
        If RL(PLen) < K Then
        Begin
          WL(PLen, K);
          FS_ATTACH := ERROR_BUFFER_OVERFLOW;
          Exit;
        End;
        PutZ(PParm, S, 256);
        WB(PParm + Length(S) + 1, 0);
        WB(PParm + Length(S) + 2, 0);
        WL(PLen, K);
        FS_ATTACH := NO_ERROR;
      End;
  End;
End;

{ ---------------------------------------------------------------------
  FS_OPENCREATE : ouvrir ou creer (usOpenFlag : bits 0-3 si le fichier
  existe : 0 echec, 1 ouvrir, 2 remplacer ; bits 4-7 s'il n'existe pas :
  0 echec, 1 creer). }
Function FS_OPENCREATE(Pcdfsi, Pcdfsd, PName, ICurDirEnd, Psffsi, Psffsd, OpenMode, OpenFlag,
                       PAction, Attr, PEABuf, PGenFlag : LongInt) : LongInt;
Var D, R, H, I, IfEx, IfNew, Fl, St, Act, Acc : LongInt; Rel : String; Wr, Exists : Boolean;
Begin
  D := -1;
  If Psffsi <> 0 Then D := RL(Psffsi + 4);
  If (D < 0) Or (D >= MaxNd) Or Not Vols[D].Used Then D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    FS_OPENCREATE := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  If Rel = '' Then
  Begin
    FS_OPENCREATE := ERROR_ACCESS_DENIED;
    Exit;
  End;
  If HasWild(Rel) Then
  Begin
    FS_OPENCREATE := ERROR_INVALID_NAME;
    Exit;
  End;
  H := -1;
  For I := MaxOpen - 1 DownTo 0 Do If Not Opens[I].Used Then H := I;
  If H < 0 Then
  Begin
    FS_OPENCREATE := ERROR_TOO_MANY_OPEN_FILES;
    Exit;
  End;
  IfEx := OpenFlag And $0F;
  IfNew := (OpenFlag Shr 4) And $0F;
  If (IfEx > 2) Or (IfNew > 1) Or ((IfEx = 0) And (IfNew = 0)) Then
  Begin
    FS_OPENCREATE := ERROR_INVALID_PARAMETER;
    Exit;
  End;
  Case OpenMode And 7 Of
    0 : Acc := CF_ACCESS_READ;
    1 : Acc := CF_ACCESS_WRITE;
  Else
    Acc := CF_ACCESS_READ Or CF_ACCESS_WRITE;
  End;
  Wr := (OpenMode And 7) <> 0;
  If IfEx = 2 Then Acc := Acc Or CF_ACCESS_WRITE;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then
  Begin
    { existe-t-il, et est-ce un dossier ? }
    R := StatPath(D, Rel);
    Exists := R = NO_ERROR;
    If R = ERROR_FILE_NOT_FOUND Then R := NO_ERROR;
    If R = NO_ERROR Then
    Begin
      If Exists And ((CpAttr And $10) <> 0) Then R := ERROR_ACCESS_DENIED
      Else If Exists And (IfEx = 0) Then R := ERROR_OPEN_FAILED
      Else If Not Exists And (IfNew = 0) Then R := ERROR_OPEN_FAILED
      Else If Exists And Wr And ((CpAttr And 1) <> 0) Then R := ERROR_ACCESS_DENIED;
    End;
    If R = NO_ERROR Then
    Begin
      Fl := Acc;
      If IfEx = 2 Then Fl := Fl Or CF_ACT_OVERWRITE_IF_EXISTS
      Else If IfEx = 0 Then Fl := Fl Or CF_ACT_FAIL_IF_EXISTS
      Else Fl := Fl Or CF_ACT_OPEN_IF_EXISTS;
      If IfNew = 0 Then Fl := Fl Or CF_ACT_FAIL_IF_NEW Else Fl := Fl Or CF_ACT_CREATE_IF_NEW;
      St := SfCreate(D, Rel, Fl, ModeOf(Attr Or $20, False));
      If St < 0 Then R := SfErr(St)
      Else If Not Opened Then
      Begin
        If CpRes = SHFL_PATH_NOT_FOUND Then R := ERROR_PATH_NOT_FOUND
        Else R := ERROR_OPEN_FAILED;
      End;
    End;
  End;
  HgLeave;
  If R = NO_ERROR Then
  Begin
    Opens[H].Used := True; Opens[H].Drv := D; Opens[H].Wr := Wr;
    Opens[H].HLo := CpLo; Opens[H].HHi := CpHi;
    Opens[H].Size := CpSize; Opens[H].Attr := CpAttr And $37;
    If CpRes = SHFL_FILE_REPLACED Then Opens[H].Size := 0;
    WL(Psffsd, H + 1);
    WL(Psffsd + 4, SFD_MAGIC);
    WL(Psffsi + 8, CpTime); WL(Psffsi + 12, CpTime); WL(Psffsi + 16, CpTime);
    WL(Psffsi + 20, Opens[H].Size);
    WL(Psffsi + 24, 0);
    WL(Psffsi + 52, Opens[H].Attr);
    Case CpRes Of
      SHFL_FILE_EXISTS : Act := 1;
      SHFL_FILE_CREATED : Act := 2;
    Else
      Act := 3;
    End;
    If PAction <> 0 Then WL(PAction, Act);
    If PGenFlag <> 0 Then WL(PGenFlag, 0);
  End;
  FS_OPENCREATE := R;
End;

Function OpenOf(Psffsd : LongInt) : LongInt;
Var H : LongInt;
Begin
  OpenOf := -1;
  If Psffsd = 0 Then Exit;
  If RL(Psffsd + 4) <> SFD_MAGIC Then Exit;
  H := RL(Psffsd) - 1;
  If (H >= 0) And (H < MaxOpen) Then
    If Opens[H].Used Then OpenOf := H;
End;

Function FS_CLOSE(CType, IOFlag, Psffsi, Psffsd : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then
  Begin
    FS_CLOSE := ERROR_INVALID_HANDLE;
    Exit;
  End;
  If CType = 2 Then
  Begin
    HgEnter;
    If Vols[Opens[H].Drv].Mapped And (DevState = 1) Then SfClose(Opens[H].Drv, Opens[H].HLo, Opens[H].HHi);
    HgLeave;
    Opens[H].Used := False;
    WL(Psffsd + 4, 0);
  End;
  FS_CLOSE := NO_ERROR;
End;

Function FS_READ(Psffsi, Psffsd, PData, PLen, IOFlag : LongInt) : LongInt;
Var H, D, Pos0, N0, Done, C, K, St, R : LongInt;
Begin
  Done := 0; R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    D := Opens[H].Drv;
    N0 := RL(PLen);
    Pos0 := RL(Psffsi + 24);
    HgEnter;
    While Done < N0 Do
    Begin
      C := MinL(N0 - Done, DatSz);
      CallBegin(FN_READ, 5);
      P32(Vols[D].Root);
      P64(Opens[H].HLo, Opens[H].HHi);
      P64(Pos0 + Done, 0);
      P32(C);
      PBuf(PT_LIN_OUT, Dat, C);
      St := Xmit;
      If St < 0 Then
      Begin
        R := SfErr(St);
        Break;
      End;
      K := MinL(PVal(3), C);
      If K <= 0 Then Break;
      MoveMem(Dat, PData + Done, K);
      Done := Done + K;
      If K < C Then Break;
    End;
    HgLeave;
    If Pos0 + Done > Opens[H].Size Then
    Begin
      Opens[H].Size := Pos0 + Done;
      WL(Psffsi + 20, Opens[H].Size);
    End;
    WL(Psffsi + 24, Pos0 + Done);
  End;
  WL(PLen, Done);
  If (R <> NO_ERROR) And (Done > 0) Then R := NO_ERROR;
  FS_READ := R;
End;

Function FS_WRITE(Psffsi, Psffsd, PData, PLen, IOFlag : LongInt) : LongInt;
Var H, D, Pos0, N0, Done, C, K, St, R : LongInt;
Begin
  Done := 0; R := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If Not Opens[H].Wr Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    D := Opens[H].Drv;
    N0 := RL(PLen);
    Pos0 := RL(Psffsi + 24);
    HgEnter;
    While Done < N0 Do
    Begin
      C := MinL(N0 - Done, DatSz);
      MoveMem(PData + Done, Dat, C);
      CallBegin(FN_WRITE, 5);
      P32(Vols[D].Root);
      P64(Opens[H].HLo, Opens[H].HHi);
      P64(Pos0 + Done, 0);
      P32(C);
      PBuf(PT_LIN_IN, Dat, C);
      St := Xmit;
      If St < 0 Then
      Begin
        R := SfErr(St);
        Break;
      End;
      K := MinL(PVal(3), C);
      If K <= 0 Then
      Begin
        R := ERROR_DISK_FULL;
        Break;
      End;
      Done := Done + K;
      If K < C Then Break;
    End;
    HgLeave;
    If Pos0 + Done > Opens[H].Size Then Opens[H].Size := Pos0 + Done;
    WL(Psffsi + 24, Pos0 + Done);
    WL(Psffsi + 20, Opens[H].Size);
  End;
  WL(PLen, Done);
  If (R <> NO_ERROR) And (Done > 0) Then R := NO_ERROR;
  FS_WRITE := R;
End;

Function FS_CHGFILEPTR(Psffsi, Psffsd, Offset, MType, IOFlag : LongInt) : LongInt;
Var H, NP : LongInt;
Begin
  FS_CHGFILEPTR := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then
  Begin
    FS_CHGFILEPTR := ERROR_INVALID_HANDLE;
    Exit;
  End;
  Case MType Of
    0 : NP := Offset;
    1 : NP := RL(Psffsi + 24) + Offset;
    2 : NP := Opens[H].Size + Offset;
  Else
    Begin
      FS_CHGFILEPTR := ERROR_INVALID_FUNCTION;
      Exit;
    End;
  End;
  If NP < 0 Then
  Begin
    FS_CHGFILEPTR := 131;                        { ERROR_NEGATIVE_SEEK }
    Exit;
  End;
  WL(Psffsi + 24, NP);
End;

Function FS_NEWSIZE(Psffsi, Psffsd, Len, IOFlag : LongInt) : LongInt;
Var H, D, R : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If Not Opens[H].Wr Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    D := Opens[H].Drv;
    HgEnter;
    FillMem(Prm, 92, 0);
    WL(Prm, Len);
    R := SfErr(SfInfo(D, Opens[H].HLo, Opens[H].HHi, INFO_SET Or INFO_SIZE, 92));
    HgLeave;
    If R = NO_ERROR Then
    Begin
      Opens[H].Size := Len;
      WL(Psffsi + 20, Len);
    End;
  End;
  FS_NEWSIZE := R;
End;

Function FS_COMMIT(CType, IOFlag, Psffsi, Psffsd : LongInt) : LongInt;
Var H, D : LongInt;
Begin
  FS_COMMIT := NO_ERROR;
  H := OpenOf(Psffsd);
  If H < 0 Then
  Begin
    FS_COMMIT := ERROR_INVALID_HANDLE;
    Exit;
  End;
  If Not Opens[H].Wr Then Exit;
  D := Opens[H].Drv;
  HgEnter;
  CallBegin(FN_FLUSH, 2);
  P32(Vols[D].Root);
  P64(Opens[H].HLo, Opens[H].HHi);
  Xmit;
  HgLeave;
End;

{ informations d'un fichier ouvert : niveaux 1 et 2 (heures, attributs) }
Function FS_FILEINFO(Flag, Psffsi, Psffsd, Level, PData, CbData, IOFlag : LongInt) : LongInt;
Var H, D, R, T, A : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If (Level <> 1) And (Level <> 2) Then R := ERROR_INVALID_LEVEL
  Else If (Flag And 1) = 0 Then
    R := PutStatus(PData, CbData, Level, Opens[H].Attr, Opens[H].Size, RL(Psffsi + 16))
  Else If CbData < 22 Then R := ERROR_BUFFER_OVERFLOW
  Else
  Begin
    D := Opens[H].Drv;
    T := (RW(PData + 8) Shl 16) Or RW(PData + 10);
    A := -1;
    If CbData >= 24 Then A := RL(PData + 20);
    HgEnter;
    R := SfSetBasic(D, Opens[H].HLo, Opens[H].HHi, T, A, False);
    HgLeave;
    If R = NO_ERROR Then
    Begin
      If T <> 0 Then WL(Psffsi + 16, T);
      If A >= 0 Then Opens[H].Attr := A And $27;
    End;
  End;
  FS_FILEINFO := R;
End;

Function FS_PATHINFO(Flag, Pcdfsi, Pcdfsd, PName, ICurDirEnd, Level, PData, CbData : LongInt) : LongInt;
Var D, R, T, A : LongInt; Rel, S : String;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    FS_PATHINFO := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  If HasWild(Rel) Then
  Begin
    FS_PATHINFO := ERROR_INVALID_NAME;
    Exit;
  End;
  R := NO_ERROR;
  If ((Level = 5) Or (Level = 7)) And ((Flag And 1) = 0) Then
  Begin
    S := Chr(65 + D) + ':\' + Rel;
    If Length(S) + 1 > CbData Then R := ERROR_BUFFER_OVERFLOW Else PutZ(PData, S, CbData);
    FS_PATHINFO := R;
    Exit;
  End;
  If (Level <> 1) And (Level <> 2) Then
  Begin
    FS_PATHINFO := ERROR_INVALID_LEVEL;
    Exit;
  End;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then
  Begin
    If (Flag And 1) = 0 Then
    Begin
      R := StatPath(D, Rel);
      If R = NO_ERROR Then R := PutStatus(PData, CbData, Level, CpAttr, CpSize, CpTime);
    End
    Else If Rel = '' Then R := ERROR_ACCESS_DENIED
    Else If CbData < 22 Then R := ERROR_BUFFER_OVERFLOW
    Else
    Begin
      T := (RW(PData + 8) Shl 16) Or RW(PData + 10);
      A := -1;
      If CbData >= 24 Then A := RL(PData + 20);
      R := SetPathBasic(D, Rel, T, A);
    End;
  End;
  HgLeave;
  FS_PATHINFO := R;
End;

Function FS_FILEATTRIBUTE(Flag, Pcdfsi, Pcdfsd, PName, ICurDirEnd, PAttr : LongInt) : LongInt;
Var D, R : LongInt; Rel : String;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    FS_FILEATTRIBUTE := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then
  Begin
    If (Flag And 1) = 0 Then
    Begin
      R := StatPath(D, Rel);
      If R = NO_ERROR Then WW(PAttr, CpAttr And $37);
    End
    Else If Rel = '' Then R := ERROR_ACCESS_DENIED
    Else R := SetPathBasic(D, Rel, 0, RW(PAttr));
  End;
  HgLeave;
  FS_FILEATTRIBUTE := R;
End;

{ supprimer un fichier ou un dossier vide }
Function RemovePath(D : LongInt; Rel : String; Dir : Boolean) : LongInt;
Var R, L : LongInt;
Begin
  If (Rel = '') Or HasWild(Rel) Then
  Begin
    RemovePath := ERROR_ACCESS_DENIED;
    Exit;
  End;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then R := StatPath(D, Rel);
  If (R = ERROR_FILE_NOT_FOUND) And Dir Then R := ERROR_PATH_NOT_FOUND;
  If R = NO_ERROR Then
  Begin
    { comme HPFS : pas de dossier par DosDelete, ni de fichier en lecture
      seule }
    If Dir <> ((CpAttr And $10) <> 0) Then
    Begin
      If Dir Then R := ERROR_PATH_NOT_FOUND Else R := ERROR_ACCESS_DENIED;
    End
    Else If Not Dir And ((CpAttr And 1) <> 0) Then R := ERROR_ACCESS_DENIED
    Else
    Begin
      L := MkStr(Str1, '\' + Rel);
      CallBegin(FN_REMOVE, 3);
      P32(Vols[D].Root);
      PBuf(PT_LIN_IN, Str1, L);
      If Dir Then P32(REMOVE_DIR) Else P32(REMOVE_FILE);
      R := SfErr(Xmit);
      If Dir And (R = ERROR_DIR_NOT_EMPTY) Then R := ERROR_ACCESS_DENIED;
    End;
  End;
  HgLeave;
  RemovePath := R;
End;

Function FS_DELETE(Pcdfsi, Pcdfsd, PFile, ICurDirEnd : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := DrvOf(Pcdfsi, PFile);
  If D < 0 Then FS_DELETE := ERROR_INVALID_DRIVE
  Else FS_DELETE := RemovePath(D, RelOf(PFile), False);
End;

Function FS_RMDIR(Pcdfsi, Pcdfsd, PName, ICurDirEnd : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then FS_RMDIR := ERROR_INVALID_DRIVE
  Else FS_RMDIR := RemovePath(D, RelOf(PName), True);
End;

Function FS_MKDIR(Pcdfsi, Pcdfsd, PName, ICurDirEnd, PEABuf, Flags : LongInt) : LongInt;
Var D, R, St : LongInt; Rel : String;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    FS_MKDIR := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  If (Rel = '') Or HasWild(Rel) Then
  Begin
    FS_MKDIR := ERROR_ACCESS_DENIED;
    Exit;
  End;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then
  Begin
    St := SfCreate(D, Rel, CF_DIRECTORY Or CF_ACT_FAIL_IF_EXISTS Or CF_ACT_CREATE_IF_NEW Or CF_ACCESS_READ,
                   ModeOf(0, True));
    If Opened Then SfClose(D, CpLo, CpHi);
    R := SfErr(St);
    If (R = NO_ERROR) And (CpRes <> SHFL_FILE_CREATED) Then
    Begin
      If CpRes = SHFL_PATH_NOT_FOUND Then R := ERROR_PATH_NOT_FOUND Else R := ERROR_ACCESS_DENIED;
    End;
    If R = ERROR_FILE_EXISTS Then R := ERROR_ACCESS_DENIED;
  End;
  HgLeave;
  FS_MKDIR := R;
End;

{ renommer ou deplacer dans le meme partage }
Function FS_MOVE(Pcdfsi, Pcdfsd, PSrc, ISrcEnd, PDst, IDstEnd, Flags : LongInt) : LongInt;
Var D, R, L1, L2 : LongInt; Src, Dst : String; Dir : Boolean;
Begin
  D := DrvOf(Pcdfsi, PSrc);
  If D < 0 Then
  Begin
    FS_MOVE := ERROR_INVALID_DRIVE;
    Exit;
  End;
  If (PDst <> 0) And (RB(PDst + 1) = 58) Then
    If Ord(UpCase(Chr(RB(PDst)))) - 65 <> D Then
    Begin
      FS_MOVE := ERROR_NOT_SAME_DEVICE;
      Exit;
    End;
  Src := RelOf(PSrc); Dst := RelOf(PDst);
  If (Src = '') Or (Dst = '') Or HasWild(Src) Or HasWild(Dst) Then
  Begin
    FS_MOVE := ERROR_ACCESS_DENIED;
    Exit;
  End;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then R := StatPath(D, Src);
  If R = NO_ERROR Then
  Begin
    Dir := (CpAttr And $10) <> 0;
    { la destination ne doit pas exister (sauf le meme nom, autre casse) }
    If (UpStr(Src) <> UpStr(Dst)) And (StatPath(D, Dst) = NO_ERROR) Then R := ERROR_ACCESS_DENIED
    Else
    Begin
      L1 := MkStr(Str1, '\' + Src);
      L2 := MkStr(Str2, '\' + Dst);
      CallBegin(FN_RENAME, 4);
      P32(Vols[D].Root);
      PBuf(PT_LIN_IN, Str1, L1);
      PBuf(PT_LIN_IN, Str2, L2);
      If Dir Then P32(RENAME_DIR) Else P32(RENAME_FILE);
      R := SfErr(Xmit);
      If R = ERROR_FILE_EXISTS Then R := ERROR_ACCESS_DENIED;
    End;
  End;
  HgLeave;
  FS_MOVE := R;
End;

Function FS_COPY(Flag, Pcdfsi, Pcdfsd, PSrc, ISrcEnd, PDst, IDstEnd, NameType : LongInt) : LongInt;
Begin
  FS_COPY := ERROR_NOT_SUPPORTED;                  { le noyau copie lui-meme }
End;

{ verifier un repertoire courant (flag 0) }
Function FS_CHDIR(Flag, Pcdfsi, Pcdfsd, PDir, ICurDirEnd : LongInt) : LongInt;
Var D, R : LongInt;
Begin
  FS_CHDIR := NO_ERROR;
  If Flag <> 0 Then Exit;
  D := DrvOf(Pcdfsi, PDir);
  If D < 0 Then
  Begin
    FS_CHDIR := ERROR_INVALID_DRIVE;
    Exit;
  End;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then
  Begin
    R := StatPath(D, RelOf(PDir));
    If (R = NO_ERROR) And ((CpAttr And $10) = 0) Then R := ERROR_PATH_NOT_FOUND;
    If R = ERROR_FILE_NOT_FOUND Then R := ERROR_PATH_NOT_FOUND;
  End;
  HgLeave;
  FS_CHDIR := R;
End;

{ ---- recherches : le dossier est lu en entier (LIST, SHFLDIRINFO) dans
  un tampon de la recherche ; enregistrements : attributs, taille, heure
  DOS, nom (chaine Pascal) ---- }

Procedure FindPut(F : LongInt; Var P : LongInt; A, Sz, T : LongInt; Nm : String);
Begin
  If P + 13 + Length(Nm) + 13 > FindCap Then Exit;
  WL(Finds[F].Buf + P, A);
  WL(Finds[F].Buf + P + 4, Sz);
  WL(Finds[F].Buf + P + 8, T);
  WB(Finds[F].Buf + P + 12, Length(Nm));
  MoveMem(LongInt(@Nm[1]), Finds[F].Buf + P + 13, Length(Nm));
  P := P + 13 + Length(Nm);
  Inc(Finds[F].N);
End;

Function ListDir(F : LongInt; Rel : String) : LongInt;
Var D, St, P, I, Cnt, Got, E, NSz, Lo, Hi, Guard : LongInt; Nm : String; Ok : Boolean;
Begin
  D := Finds[F].Drv;
  St := SfCreate(D, Rel, CF_DIRECTORY Or CF_ACT_OPEN_IF_EXISTS Or CF_ACT_FAIL_IF_NEW Or CF_ACCESS_READ, 0);
  If (St < 0) Or Not Opened Then
  Begin
    St := SfErr(St);
    If (St = NO_ERROR) Or (St = ERROR_FILE_NOT_FOUND) Then St := ERROR_PATH_NOT_FOUND;
    ListDir := St;
    Exit;
  End;
  Lo := CpLo; Hi := CpHi;
  P := 0; Finds[F].N := 0;
  { . et .. dans un sous-dossier (comme HPFS) }
  If Rel <> '' Then
  Begin
    FindPut(F, P, $10, 0, CpTime, '.');
    FindPut(F, P, $10, 0, CpTime, '..');
  End;
  Guard := 0;
  Repeat
    CallBegin(FN_LIST, 8);
    P32(Vols[D].Root);
    P64(Lo, Hi);
    P32(0);                                    { SHFL_LIST_NONE }
    P32(DatSz);
    PBuf(PT_LIN_IN, 0, 0);                     { pas de filtre : tout }
    PBuf(PT_LIN_OUT, Dat, DatSz);
    P32(0);
    P32(0);
    St := Xmit;
    If St < 0 Then Break;
    Got := MinL(PVal(3), DatSz);
    Cnt := PVal(7);
    If Cnt <= 0 Then Break;
    E := Dat;
    For I := 1 To Cnt Do
    Begin
      If E + 126 > Dat + Got Then Break;
      NSz := RW(E + 122);
      Nm := UniStr(E + 126, RW(E + 124), Ok);
      If Ok And (Nm <> '') And (Nm <> '.') And (Nm <> '..') Then
      Begin
        InfoOf(E);
        FindPut(F, P, CpAttr, CpSize, CpTime, Nm);
      End;
      E := E + 126 + NSz;
    End;
    Inc(Guard);
  Until Guard > 4096;
  { fin de la liste : enregistrement de nom vide }
  If P + 13 <= FindCap Then FillMem(Finds[F].Buf + P, 13, 0);
  SfClose(D, Lo, Hi);
  Finds[F].Pos := 0;
  If (St >= 0) Or (St = VERR_NO_MORE_FILES) Then ListDir := NO_ERROR Else ListDir := SfErr(St);
End;

{ entrees suivantes (niveaux 1 et 2) a partir de l'enregistrement Pos }
Function DoFind(F, PData, CbData, PcMatch, Level : LongInt) : LongInt;
Var Want, Cnt, FPos, Prev, P, A, Sz, T, NPos, Need, R : LongInt; Nm : String;
Begin
  If (Level <> 1) And (Level <> 2) Then
  Begin
    DoFind := ERROR_INVALID_LEVEL;
    Exit;
  End;
  Want := RL(PcMatch);
  If Want <= 0 Then Want := 1;
  If Level = 2 Then NPos := 32 Else NPos := 28;
  Cnt := 0; FPos := 0; Prev := -1;
  R := NO_ERROR;
  While Cnt < Want Do
  Begin
    Nm := '';
    While Finds[F].Pos >= 0 Do
    Begin
      If Finds[F].Pos + 13 > FindCap Then
      Begin
        Finds[F].Pos := -1;
        Break;
      End;
      P := Finds[F].Buf + Finds[F].Pos;
      If RB(P + 12) = 0 Then
      Begin
        Finds[F].Pos := -1;
        Break;
      End;
      Nm[0] := Chr(RB(P + 12));
      MoveMem(P + 13, LongInt(@Nm[1]), Length(Nm));
      A := RL(P); Sz := RL(P + 4); T := RL(P + 8);
      Finds[F].Pos := Finds[F].Pos + 13 + Length(Nm);
      If MatchMask(Nm, Finds[F].Mask) And AttrOk(A, Finds[F].Attr) Then Break;
      Nm := '';
    End;
    If Nm = '' Then Break;
    If Prev >= 0 Then FPos := (FPos + 3) And Not 3;
    Need := NPos + 2 + Length(Nm);
    If FPos + Need > CbData Then
    Begin
      Finds[F].Pos := Finds[F].Pos - 13 - Length(Nm);
      If Cnt = 0 Then R := ERROR_BUFFER_OVERFLOW;
      Break;
    End;
    WL(PData + FPos, 0);
    WW(PData + FPos + 4, (T Shr 16) And $FFFF); WW(PData + FPos + 6, T And $FFFF);
    WW(PData + FPos + 8, (T Shr 16) And $FFFF); WW(PData + FPos + 10, T And $FFFF);
    WW(PData + FPos + 12, (T Shr 16) And $FFFF); WW(PData + FPos + 14, T And $FFFF);
    WL(PData + FPos + 16, Sz);
    WL(PData + FPos + 20, ((Sz + 4095) Div 4096) * 4096);
    WL(PData + FPos + 24, A);
    If Level = 2 Then WL(PData + FPos + 28, 4);
    WB(PData + FPos + NPos, Length(Nm));
    PutZ(PData + FPos + NPos + 1, Nm, Length(Nm) + 1);
    If Prev >= 0 Then WL(PData + Prev, FPos - Prev);
    Prev := FPos;
    FPos := FPos + Need;
    Inc(Cnt);
  End;
  WL(PcMatch, Cnt);
  If (Cnt = 0) And (R = NO_ERROR) Then R := ERROR_NO_MORE_FILES;
  DoFind := R;
End;

Function FindOf(Pfsfsd : LongInt) : LongInt;
Var F : LongInt;
Begin
  FindOf := -1;
  If Pfsfsd = 0 Then Exit;
  If RL(Pfsfsd + 4) <> SFD_MAGIC Then Exit;
  F := RL(Pfsfsd) - 1;
  If (F >= 0) And (F < MaxFind) Then
    If Finds[F].Used Then FindOf := F;
End;

Procedure FindFree(F : LongInt);
Begin
  If Finds[F].Buf <> 0 Then DosFreeMem(Finds[F].Buf);
  Finds[F].Buf := 0;
  Finds[F].Used := False;
End;

Function FS_FINDFIRST(Pcdfsi, Pcdfsd, PName, ICurDirEnd, Attr, Pfsfsi, Pfsfsd, PData, CbData,
                      PcMatch, Level, Flags : LongInt) : LongInt;
Var D, R, F, I, K : LongInt; Rel, Dir, Mask : String;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    If PcMatch <> 0 Then WL(PcMatch, 0);
    FS_FINDFIRST := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  K := Length(Rel);
  While (K > 0) And (Rel[K] <> '\') Do Dec(K);
  Dir := Copy(Rel, 1, K - 1);
  If K = 0 Then Dir := '';
  Mask := Copy(Rel, K + 1, 255);
  If Mask = '' Then Mask := '*';
  F := -1;
  For I := MaxFind - 1 DownTo 0 Do If Not Finds[I].Used Then F := I;
  If F < 0 Then
  Begin
    WL(PcMatch, 0);
    FS_FINDFIRST := ERROR_TOO_MANY_OPEN_FILES;
    Exit;
  End;
  Finds[F].Used := True; Finds[F].Drv := D; Finds[F].Attr := Attr; Finds[F].Mask := Mask;
  Finds[F].Buf := 0;
  If DosAllocMem(LongInt(@Finds[F].Buf), FindCap, $13) <> 0 Then Finds[F].Buf := 0;
  If Finds[F].Buf = 0 Then
  Begin
    Finds[F].Used := False;
    WL(PcMatch, 0);
    FS_FINDFIRST := ERROR_NOT_ENOUGH_MEMORY;
    Exit;
  End;
  FillMem(Finds[F].Buf, 16, 0);
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then R := ListDir(F, Dir);
  HgLeave;
  If R = NO_ERROR Then
  Begin
    WL(Pfsfsd, F + 1);
    WL(Pfsfsd + 4, SFD_MAGIC);
    R := DoFind(F, PData, CbData, PcMatch, Level);
  End
  Else WL(PcMatch, 0);
  If R <> NO_ERROR Then
  Begin
    FindFree(F);
    If Pfsfsd <> 0 Then WL(Pfsfsd + 4, 0);
  End;
  FS_FINDFIRST := R;
End;

Function FS_FINDNEXT(Pfsfsi, Pfsfsd, PData, CbData, PcMatch, Level, Flag : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := FindOf(Pfsfsd);
  If F < 0 Then FS_FINDNEXT := ERROR_INVALID_HANDLE
  Else FS_FINDNEXT := DoFind(F, PData, CbData, PcMatch, Level);
End;

Function FS_FINDFROMNAME(Pfsfsi, Pfsfsd, PData, CbData, PcMatch, Level, Position, PName, Flags : LongInt) : LongInt;
Begin
  FS_FINDFROMNAME := FS_FINDNEXT(Pfsfsi, Pfsfsd, PData, CbData, PcMatch, Level, Flags);
End;

Function FS_FINDCLOSE(Pfsfsi, Pfsfsd : LongInt) : LongInt;
Var F : LongInt;
Begin
  F := FindOf(Pfsfsd);
  If F >= 0 Then
  Begin
    FindFree(F);
    WL(Pfsfsd + 4, 0);
  End;
  FS_FINDCLOSE := NO_ERROR;
End;

{ niveau 1 : FSALLOCATE (SHFLVOLINFO) ; niveau 2 : FSINFO (nom du
  volume : le nom du partage) }
Function FS_FSINFO(Flag, HVpb, PData, CbData, Level : LongInt) : LongInt;
Var D, R, St, I, Bpu, Bps, Lo, Hi : LongInt; S : String; F : Double;
Begin
  D := HVpb;
  If (D < 0) Or (D >= MaxNd) Or Not Vols[D].Used Then
  Begin
    FS_FSINFO := ERROR_INVALID_DRIVE;
    Exit;
  End;
  If (Flag And 1) <> 0 Then
  Begin
    FS_FSINFO := ERROR_ACCESS_DENIED;
    Exit;
  End;
  If Level = 2 Then
  Begin
    If CbData < 17 Then
    Begin
      FS_FSINFO := ERROR_BUFFER_OVERFLOW;
      Exit;
    End;
    FillMem(PData, 17, 0);
    S := UpStr(Copy(Vols[D].Share, 1, 11));
    WB(PData + 4, Length(S));
    For I := 1 To Length(S) Do WB(PData + 4 + I, Ord(S[I]));
    FS_FSINFO := NO_ERROR;
    Exit;
  End;
  If Level <> 1 Then
  Begin
    FS_FSINFO := ERROR_INVALID_LEVEL;
    Exit;
  End;
  If CbData < 18 Then
  Begin
    FS_FSINFO := ERROR_BUFFER_OVERFLOW;
    Exit;
  End;
  If (Vols[D].SpcT <> 0) And (KTicks - Vols[D].SpcT < 5000) Then
  Begin
    WL(PData, 0);
    WL(PData + 4, Vols[D].CSpc); WL(PData + 8, Vols[D].CTot);
    WL(PData + 12, Vols[D].CFree); WW(PData + 16, Vols[D].CBps);
    FS_FSINFO := NO_ERROR;
    Exit;
  End;
  HgEnter;
  R := VolEnsure(D);
  If R = NO_ERROR Then
  Begin
    St := SfCreate(D, '', CF_DIRECTORY Or CF_ACT_OPEN_IF_EXISTS Or CF_ACT_FAIL_IF_NEW Or CF_ACCESS_READ, 0);
    R := SfErr(St);
    If (R = NO_ERROR) And Opened Then
    Begin
      Lo := CpLo; Hi := CpHi;
      FillMem(Prm, 40, 0);
      St := SfInfo(D, Lo, Hi, INFO_VOLUME, 40);
      R := SfErr(St);
      If R = NO_ERROR Then
      Begin
        Bpu := RL(Prm + 16); Bps := RL(Prm + 20);
        If (Bps < 512) Or (Bps > 65536) Then Bps := 512;
        If (Bpu < Bps) Or (Bpu > $1000000) Then Bpu := 4096;
        If Bpu < Bps Then Bps := Bpu;
        WL(PData, 0);
        WL(PData + 4, Bpu Div Bps);
        F := Dbl64(Prm) / Bpu;
        If F > 2147483647.0 Then F := 2147483647.0;
        WL(PData + 8, Trunc(F));
        F := Dbl64(Prm + 8) / Bpu;
        If F > 2147483647.0 Then F := 2147483647.0;
        WL(PData + 12, Trunc(F));
        WW(PData + 16, Bps);
        Vols[D].CSpc := RL(PData + 4); Vols[D].CTot := RL(PData + 8);
        Vols[D].CFree := RL(PData + 12); Vols[D].CBps := RW(PData + 16);
        Vols[D].SpcT := KTicks;
      End;
      SfClose(D, Lo, Hi);
    End;
  End;
  HgLeave;
  { hote injoignable : l'unite reste attachee (valeurs nulles) }
  If (R <> NO_ERROR) And (R <> ERROR_ACCESS_DENIED) Then
  Begin
    WL(PData, 0); WL(PData + 4, 1); WL(PData + 8, 0);
    WL(PData + 12, 0); WW(PData + 16, 512);
    R := NO_ERROR;
  End;
  FS_FSINFO := R;
End;

Function FS_FLUSHBUF(HVpb, Flag : LongInt) : LongInt;
Begin
  FS_FLUSHBUF := NO_ERROR;
End;

Function FS_FSCTL(PArgdat, IArgType, Func, PParm, LenParm, PLenParmIO, PData, LenData, PLenDataIO : LongInt) : LongInt;
Begin
  FS_FSCTL := ERROR_INVALID_FUNCTION;
End;

Function FS_EXIT(Uid, Pid, Pdb : LongInt) : LongInt;
Begin
  FS_EXIT := NO_ERROR;
End;

Function FS_SHUTDOWN(SType, Reserved : LongInt) : LongInt;
Begin
  FS_SHUTDOWN := NO_ERROR;
End;

{ texte de la derniere erreur (ASCIIZ, Cb octets au plus) ; rend sa longueur }
Function VbsfLastError(PBuf, Cb : LongInt) : LongInt;
Begin
  If (PBuf <> 0) And (Cb > 0) Then PutZ(PBuf, LastMsg, Cb);
  VbsfLastError := Length(LastMsg);
End;

{ essais : 1 si le VMMDev de VirtualBox est la (sans rien changer) }
Function VbsfPresent : LongInt;
Begin
  If Not InitDone Then FS_INIT(0, 0, 0);
  VbsfPresent := 0;
  If TstIp <> 0 Then VbsfPresent := 1
  Else If (IoPort <> 0) Or FindDev Then VbsfPresent := 1;
End;

{ transport d'essai : Ip (IPv4, ordre du reseau) et Port du simulateur de
  l'hote ; Ip = 0 : retour au VMMDev. Rend 0 ou une erreur d'OS/2. }
Function VbsfTest(Ip, Port : LongInt) : LongInt;
Var H, I : LongInt; Fail : Array[0..63] Of Byte;
Begin
  If Not InitDone Then FS_INIT(0, 0, 0);
  VbsfTest := ERROR_INVALID_PARAMETER;
  HgEnter;
  TstDrop;
  DevState := 0;
  For I := 0 To MaxNd - 1 Do Vols[I].Mapped := False;
  TstIp := 0;
  If Ip <> 0 Then
  Begin
    H := 0;
    PutZ(LongInt(@NameZ), 'TCPIP32', 64);
    If DosLoadModule(LongInt(@Fail), 64, LongInt(@NameZ), LongInt(@H)) = 0 Then
    Begin
      FSock := 0; FConn := 0; FSend := 0; FRecv := 0; FClose := 0; FInit := 0; FSys := 0;
      PutZ(LongInt(@NameZ), 'socket', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FSock));
      PutZ(LongInt(@NameZ), 'connect', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FConn));
      PutZ(LongInt(@NameZ), 'send', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FSend));
      PutZ(LongInt(@NameZ), 'recv', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FRecv));
      PutZ(LongInt(@NameZ), 'soclose', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FClose));
      PutZ(LongInt(@NameZ), 'sock_init', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FInit));
      PutZ(LongInt(@NameZ), 'sosystem', 64); DosQueryProcAddr(H, 0, LongInt(@NameZ), LongInt(@FSys));
      If (FSock <> 0) And (FConn <> 0) And (FSend <> 0) And (FRecv <> 0) And (FClose <> 0) Then
      Begin
        TstIp := Ip; TstPort := Port;
        VbsfTest := NO_ERROR;
      End;
    End;
  End
  Else VbsfTest := NO_ERROR;
  HgLeave;
End;

Exports
  FS_ATTACH, FS_ATTRIBUTE, FS_CHDIR, FS_CHGFILEPTR, FS_CLOSE, FS_COMMIT, FS_COPY, FS_DELETE,
  FS_EXIT, FS_FILEATTRIBUTE, FS_FILEINFO, FS_FINDCLOSE, FS_FINDFIRST, FS_FINDFROMNAME,
  FS_FINDNEXT, FS_FLUSHBUF, FS_FSCTL, FS_FSINFO, FS_INIT, FS_MKDIR, FS_MOUNT, FS_MOVE,
  FS_NAME, FS_NEWSIZE, FS_OPENCREATE, FS_PATHINFO, FS_READ, FS_RMDIR, FS_SHUTDOWN, FS_WRITE,
  VbsfLastError Name 'VBOXSFLASTERROR',
  VbsfPresent Name 'VBOXSFPRESENT',
  VbsfTest Name 'VBOXSFTEST';

BEGIN
  InitDone := False;
  FS_INIT(0, 0, 0);
END.
