{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Pilote de systeme de fichiers installable distant RDPDR.IFS
                d'OS2-Zero : lecteurs du client du Bureau a distance
                (unites de disque partagees par le client RDP, canal
                rdpdr de MS-RDPEFS), servis par RDPSRV.EXE.
}

Library RDPDR;

{$R-,S-,I-}
{$IMAGEBASE $00800000}

{ Compilation : OS2PC RDPDR.PAS RDPDR.IFS   (produit RDPDR.IFS)

  Quand un client du Bureau a distance (Connexion Bureau a distance de
  Windows : Ressources locales -> Lecteurs ; FreeRDP : /drive:nom,chemin)
  partage ses disques, le Serveur Bureau a distance d'OS2-Zero (RDPSRV,
  APPS\RDPSRV.PAS) les recoit dans le canal virtuel statique "rdpdr"
  (MS-RDPEFS). Pour que CMD, l'Explorateur, North Commander et tous les
  programmes les voient, chacun devient une unite d'OS2-Zero attachee a
  ce FSD distant (FSA_REMOTE), comme un lecteur reseau de SMB.IFS :

    DosFSAttach("R:", "RDPDR", "\\CLIENT\nom" 0 "identifiant" 0
                "options" 0, cb, FS_ATTACH)

  RDPSRV fait cet appel (le noyau charge C:\RDPDR.IFS a la demande) avec
  la premiere lettre libre a partir de R: (reglable), et detache l'unite
  (FS_DETACH) quand le client retire le lecteur ou quand la session se
  ferme. "identifiant" : DeviceId du lecteur chez le client (decimal) ;
  options "R" : lecture seule (reglage DrivesReadOnly=1 de RDPSRV.CFG).

  Le FSD ne parle pas au reseau : il traduit chaque operation d'OS/2
  (FS_OPENCREATE, FS_READ, FS_FINDFIRST...) en une suite de requetes
  elementaires, chacune etant UNE requete d'E/S (IRP) de MS-RDPEFS :

    1 CREATE   ouvrir ou creer (acces, disposition, options, chemin)
    2 CLOSE    fermer
    3 READ     lire (position, longueur : 60 Ko au plus)
    4 WRITE    ecrire (position, donnees : 60 Ko au plus)
    5 QINFO    FileBasicInformation (attributs, heure) ou
               FileStandardInformation (taille, dossier)
    6 SETINFO  FileEndOfFile (taille), FileDisposition (supprimer a la
               fermeture), FileRename (renommer), FileBasic (heure,
               attributs)
    7 QVOL     FileFsFullSizeInformation / FileFsSizeInformation
    8 QDIR     IRP_MN_QUERY_DIRECTORY (FileDirectoryInformation, masque)

  La requete est deposee dans une boite aux lettres de ce FSD (MbReq :
  en-tete de 16 entiers, chemin en page 850, donnees) ; RDPSRV, qui a
  charge le meme module par DosLoadModule (les DLL et les FSD sont
  communs a tous les processus d'OS2-Zero), la prend a chaque tour de sa
  boucle (RDPDRNEXT), la code en DR_DEVICE_IOREQUEST (noms en UTF-16,
  heures FILETIME), l'envoie au client, et depose la reponse deja
  decodee et verifiee (DR_DEVICE_IOCOMPLETION : statut NTSTATUS, nombre
  d'octets, attributs, taille, heure DOS, entrees de dossier en page
  850) par RDPDRDONE. Pendant ce temps le programme appelant attend par
  DosSleep(1) : le code des DLL n'est pas preempte, l'attente cede le
  processeur aux autres taches, dont celle de RDPSRV. Une seule requete
  a la fois (verrou DrBusy, comme SMB.IFS et VBOXSF.IFS) ; les entrees
  des FS_* (chemin, longueur) sont lues avant l'attente, parce que les
  tampons du routeur IFS du noyau sont communs.

  Garde-fous : si RDPSRV ne prend plus les requetes (10 s : programme
  arrete, session coupee) ou si le client ne repond pas (45 s), l'appel
  echoue (ERROR_NOT_READY, ERROR_UNEXP_NET_ERR) sans bloquer ; RDPDRONLINE(0)
  (fin de session) fait echouer tout de suite la requete en cours. Une
  reponse tardive (numero de sequence different) est ignoree.

  Cache : la derniere liste de dossier (FS_FINDFIRST) sert 3 s aux
  FS_PATHINFO qui suivent (l'Explorateur consulte chaque fichier qu'il
  vient de lister) ; toute modification par ce FSD le vide.
  Debit : chaque requete fait un aller-retour par RDPSRV et le reseau ;
  les programmes lisent et ecrivent souvent par petits morceaux (COPY de
  CMD.EXE : 16 000 octets). Lecture anticipee : une petite lecture
  demande 60 Ko, gardes pour les lectures suivantes du meme fichier.
  Ecriture differee : les petites ecritures contigues d'un meme fichier
  sont regroupees jusqu'a 60 Ko, envoyees avant toute autre operation
  (DrEnter), a la fermeture et par DosResetBuffer (FS_COMMIT) ; une
  erreur d'envoi est rendue par FS_CLOSE ou FS_COMMIT.
  Casse : un client sous Linux ou macOS distingue majuscules et
  minuscules, OS/2 non ; apres un "introuvable", le chemin est refait
  avec la casse des noms du client (FixCase) et la requete reessayee.
  RDPDRLASTERROR rend le texte de la derniere erreur, RDPDRDRIVES les
  unites attachees (bits 0 = A: a 25 = Z:). }

Const
  FS_NAME      = 'RDPDR';
  FS_ATTRIBUTE = 1;                   { FSA_REMOTE }

  NO_ERROR = 0; ERROR_INVALID_FUNCTION = 1; ERROR_FILE_NOT_FOUND = 2; ERROR_PATH_NOT_FOUND = 3;
  ERROR_TOO_MANY_OPEN_FILES = 4; ERROR_ACCESS_DENIED = 5; ERROR_INVALID_HANDLE = 6;
  ERROR_NOT_ENOUGH_MEMORY = 8; ERROR_INVALID_DRIVE = 15; ERROR_NOT_SAME_DEVICE = 17;
  ERROR_NO_MORE_FILES = 18; ERROR_WRITE_PROTECT = 19; ERROR_NOT_READY = 21; ERROR_GEN_FAILURE = 31;
  ERROR_SHARING_VIOLATION = 32; ERROR_NOT_SUPPORTED = 50; ERROR_UNEXP_NET_ERR = 59;
  ERROR_BAD_NET_NAME = 67; ERROR_FILE_EXISTS = 80; ERROR_ALREADY_ASSIGNED = 85;
  ERROR_INVALID_PARAMETER = 87; ERROR_OPEN_FAILED = 110; ERROR_BUFFER_OVERFLOW = 111;
  ERROR_DISK_FULL = 112; ERROR_INVALID_NAME = 123; ERROR_INVALID_LEVEL = 124;
  ERROR_DIR_NOT_EMPTY = 145; ERROR_FILENAME_EXCED_RANGE = 206;

  MaxNd = 26;                          { unites A: a Z: }
  MaxOpen = 64;
  MaxFind = 16;
  FindCap = 262144;                    { liste d'un dossier (une recherche) }
  CacheCap = 65536;                    { derniere liste gardee pour FS_PATHINFO }
  SFD_MAGIC = $52445052;               { 'RPDR' }

  { boite aux lettres partagee avec RDPSRV (meme disposition dans
    APPS\RDPSRV.PAS) : en-tete de 16 entiers, chemin (chaine Pascal) en
    +64, donnees en +328 }
  DrMax = 61440;                       { donnees d'une lecture ou d'une ecriture }
  MbPath = 64;
  MbData = 328;
  MbCap = MbData + DrMax + 64;
  OP_CREATE = 1; OP_CLOSE = 2; OP_READ = 3; OP_WRITE = 4; OP_QINFO = 5; OP_SETINFO = 6;
  OP_QVOL = 7; OP_QDIR = 8;

  { MS-RDPEFS / MS-FSCC }
  GENERIC_READ = LongInt($80000000); GENERIC_WRITE = $40000000;
  FILE_LIST_DIRECTORY = 1; FILE_READ_ATTRIBUTES = $80; FILE_WRITE_ATTRIBUTES = $100;
  DELETE_ACC = $10000; SYNCHRONIZE = $100000;
  FILE_SHARE_RW = 3;
  FILE_OPEN = 1; FILE_CREATE = 2; FILE_OPEN_IF = 3; FILE_OVERWRITE = 4; FILE_OVERWRITE_IF = 5;
  FILE_DIRECTORY_FILE = 1; FILE_SYNCHRONOUS_IO_NONALERT = $20; FILE_NON_DIRECTORY_FILE = $40;
  FILE_ATTRIBUTE_DIRECTORY = $10; FILE_ATTRIBUTE_NORMAL = $80;
  FILE_CREATED = 2;
  FileBasicInformation = 4; FileStandardInformation = 5; FileRenameInformation = 10;
  FileDispositionInformation = 13; FileEndOfFileInformation = 20;
  FileFsSizeInformation = 3; FileFsFullSizeInformation = 7;

  ST_SUCCESS = 0;
  ST_NO_MORE_FILES = LongInt($80000006);
  ST_UNSUCCESSFUL = LongInt($C0000001);
  ST_NOT_IMPLEMENTED = LongInt($C0000002);
  ST_INVALID_HANDLE = LongInt($C0000008);
  ST_INVALID_PARAMETER = LongInt($C000000D);
  ST_NO_SUCH_DEVICE = LongInt($C000000E);
  ST_NO_SUCH_FILE = LongInt($C000000F);
  ST_END_OF_FILE = LongInt($C0000011);
  ST_ACCESS_DENIED = LongInt($C0000022);
  ST_NAME_INVALID = LongInt($C0000033);
  ST_NAME_NOT_FOUND = LongInt($C0000034);
  ST_NAME_COLLISION = LongInt($C0000035);
  ST_PATH_NOT_FOUND = LongInt($C000003A);
  ST_PATH_SYNTAX_BAD = LongInt($C000003B);
  ST_SHARING_VIOLATION = LongInt($C0000043);
  ST_DELETE_PENDING = LongInt($C0000056);
  ST_DISK_FULL = LongInt($C000007F);
  ST_WRITE_PROTECTED = LongInt($C00000A2);
  ST_FILE_IS_A_DIRECTORY = LongInt($C00000BA);
  ST_NOT_SUPPORTED = LongInt($C00000BB);
  ST_DIR_NOT_EMPTY = LongInt($C0000101);
  ST_NOT_A_DIRECTORY = LongInt($C0000103);
  ST_CANNOT_DELETE = LongInt($C0000121);
  ST_OFFLINE = LongInt($E0DD0001);     { RDPSRV absent ou session fermee (interne) }
  ST_TIMEOUT = LongInt($E0DD0002);     { le client ne repond pas (interne) }

Type
  TBA = Array[0..$7FFFFFF] Of Byte;
  PBA = ^TBA;
  TVol = Record
    Used, RO : Boolean;
    Dev : LongInt;                     { DeviceId du lecteur chez le client }
    SpcT, CSpc, CTot, CFree, CBps : LongInt;   { espace (FS_FSINFO), 5 s }
    Share : String[63];                { nom du lecteur chez le client }
    Unc : String[100];                 { \\CLIENT\nom }
  End;
  TOpen = Record
    Used, Wr : Boolean;
    Drv, Fid, Size, Attr : LongInt;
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

Var
  Vols : Array[0..MaxNd - 1] Of TVol;
  Opens : Array[0..MaxOpen - 1] Of TOpen;
  Finds : Array[0..MaxFind - 1] Of TFind;
  MbReq : Array[0..MbCap - 1] Of Byte;          { requete (FSD -> RDPSRV) }
  MbRsp : Array[0..MbCap - 1] Of Byte;          { reponse (RDPSRV -> FSD) }
  MbState : LongInt;                            { 0 libre, 1 posee, 2 prise, 3 repondue, 4 abandonnee }
  MbSeq : LongInt;
  SrvOn : Boolean;                              { RDPSRV en session avec des lecteurs }
  SrvBeat : LongInt;                            { dernier passage de RDPSRV (RDPDRNEXT) }
  DrBusy, InitDone : Boolean;
  LastMsg : String;
  LastPath : String;                            { chemin employe par le dernier DrCall }
  StatRel : String;                             { chemin trouve par StatPath (casse du client) }
  { reponse de la derniere requete }
  RStatus, RFid, RN, RAttr, RSize, RTime, RDir, RLen : LongInt;
  { objet consulte (StatPath) }
  CpAttr, CpSize, CpTime : LongInt;
  { cache de la derniere liste de dossier }
  CacheDrv, CacheT, CacheLen : LongInt;
  CacheDir : String;
  CacheBuf : Array[0..CacheCap - 1] Of Byte;
  { lecture anticipee : 60 Ko lus d'un coup pour un fichier ouvert (les
    programmes lisent souvent par 16 Ko : 4 fois moins d'allers-retours) }
  RaH, RaPos, RaLen : LongInt;
  RaBuf : Array[0..DrMax - 1] Of Byte;
  { ecriture differee : petites ecritures contigues d'un meme fichier
    regroupees jusqu'a 60 Ko ; videes avant toute autre operation (DrEnter),
    a la fermeture et par DosResetBuffer ; erreur rendue a la fermeture }
  WbH, WbDev, WbFid, WbPos, WbLen, WbErr, WbErrH : LongInt;
  WbBuf : Array[0..DrMax - 1] Of Byte;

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

Function SVal(S : String) : LongInt;
Var V, I : LongInt;
Begin
  V := 0;
  For I := 1 To Length(S) Do
    If (S[I] >= '0') And (S[I] <= '9') And (V < 100000000) Then V := V * 10 + Ord(S[I]) - 48;
  SVal := V;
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
{ Boite aux lettres : une requete elementaire (IRP) envoyee par RDPSRV   }
{ ==================================================================== }

Procedure WbFlush; Forward;

{ prendre la boite aux lettres sans vider l'ecriture differee (FS_WRITE) }
Procedure DrEnter0;
Begin
  While DrBusy Do DosSleep(1);
  DrBusy := True;
End;

Procedure DrEnter;
Begin
  DrEnter0;
  If WbLen > 0 Then WbFlush;
End;

Procedure DrLeave;
Begin
  DrBusy := False;
End;

{ deposer la requete et attendre la reponse ; rend le NTSTATUS (ou
  ST_OFFLINE, ST_TIMEOUT) ; reponse dans RFid, RN, RAttr... et MbRsp +
  MbData. PData/NData : donnees d'une ecriture (memoire de l'appelant). }
Function DrCall0(Op, Dev, Fid, A1, A2, A3, A4, A5 : LongInt; Path : String; PData, NData : LongInt) : LongInt;
Var T0, Seq, I : LongInt;
Begin
  RFid := 0; RN := 0; RAttr := 0; RSize := 0; RTime := 0; RDir := 0; RLen := 0;
  RStatus := ST_OFFLINE;
  DrCall0 := ST_OFFLINE;
  If Not SrvOn Or (KTicks - SrvBeat > 10000) Then
  Begin
    LastMsg := 'Le Serveur Bureau a distance (RDPSRV) ne sert plus ce lecteur (session fermee).';
    Exit;
  End;
  If (NData < 0) Or (NData > DrMax) Then NData := 0;
  Inc(MbSeq);
  Seq := MbSeq;
  FillMem(LongInt(@MbReq), MbData, 0);
  WL(LongInt(@MbReq), Seq);
  WL(LongInt(@MbReq) + 4, Op);
  WL(LongInt(@MbReq) + 8, Dev);
  WL(LongInt(@MbReq) + 12, Fid);
  WL(LongInt(@MbReq) + 16, A1);
  WL(LongInt(@MbReq) + 20, A2);
  WL(LongInt(@MbReq) + 24, A3);
  WL(LongInt(@MbReq) + 28, A4);
  WL(LongInt(@MbReq) + 32, A5);
  WL(LongInt(@MbReq) + 36, NData);
  WB(LongInt(@MbReq) + MbPath, Length(Path));
  For I := 1 To Length(Path) Do WB(LongInt(@MbReq) + MbPath + I, Ord(Path[I]));
  If NData > 0 Then MoveMem(PData, LongInt(@MbReq) + MbData, NData);
  MbState := 1;
  T0 := KTicks;
  While (MbState = 1) Or (MbState = 2) Do
  Begin
    DosSleep(1);
    If (MbState = 1) And (Not SrvOn Or (KTicks - SrvBeat > 10000)) Then
    Begin
      MbState := 0;
      LastMsg := 'Le Serveur Bureau a distance (RDPSRV) ne prend plus les requetes.';
      Exit;
    End;
    If KTicks - T0 > 45000 Then
    Begin
      MbState := 0;
      DrCall0 := ST_TIMEOUT; RStatus := ST_TIMEOUT;
      LastMsg := 'Le client du Bureau a distance ne repond pas (45 s).';
      Exit;
    End;
  End;
  If (MbState <> 3) Or (RL(LongInt(@MbRsp)) <> Seq) Then
  Begin
    MbState := 0;
    LastMsg := 'Session du Bureau a distance fermee.';
    Exit;
  End;
  MbState := 0;
  RStatus := RL(LongInt(@MbRsp) + 4);
  RFid := RL(LongInt(@MbRsp) + 8);
  RN := RL(LongInt(@MbRsp) + 12);
  RAttr := RL(LongInt(@MbRsp) + 16);
  RSize := RL(LongInt(@MbRsp) + 20);
  RTime := RL(LongInt(@MbRsp) + 24);
  RDir := RL(LongInt(@MbRsp) + 28);
  RLen := RL(LongInt(@MbRsp) + 36);
  If (RLen < 0) Or (RLen > DrMax) Then RLen := 0;
  DrCall0 := RStatus;
End;

{ Clients sensibles a la casse (FreeRDP sous Linux ou macOS) : OS/2 ne
  l'est pas ; un chemin introuvable est refait avec la casse des noms
  trouves chez le client, composant par composant (dossier liste, nom
  identique sinon identique sans casse). Seulement apres un echec. }
Function FixCase(Dev : LongInt; Path : String) : String;
Var Cur, Rest, C, Nm, Best, Mask : String; K, S, Fid, G, Q, L : LongInt; Found : Boolean;
Begin
  FixCase := Path;
  Cur := '';
  Rest := Path;
  While (Rest <> '') And (Rest[1] = '\') Do Delete(Rest, 1, 1);
  While Rest <> '' Do
  Begin
    K := Pos('\', Rest);
    If K = 0 Then K := Length(Rest) + 1;
    C := Copy(Rest, 1, K - 1);
    Delete(Rest, 1, K);
    If (C = '') Or (Pos('*', C) > 0) Or (Pos('?', C) > 0) Then
    Begin
      Cur := Cur + '\' + C;
      If Rest <> '' Then Cur := Cur + '\' + Rest;
      Rest := '';
      Break;
    End;
    { liste du dossier Cur }
    If Cur = '' Then Mask := '\' Else Mask := Cur;
    S := DrCall0(OP_CREATE, Dev, 0, FILE_LIST_DIRECTORY Or FILE_READ_ATTRIBUTES Or SYNCHRONIZE, FILE_OPEN,
                 FILE_DIRECTORY_FILE Or FILE_SYNCHRONOUS_IO_NONALERT, 0, FILE_SHARE_RW, Mask, 0, 0);
    Best := '';
    Found := False;
    If S = ST_SUCCESS Then
    Begin
      Fid := RFid;
      Mask := Cur + '\*';
      G := 0;
      Repeat
        If G = 0 Then S := DrCall0(OP_QDIR, Dev, Fid, 1, 0, 0, 0, 0, Mask, 0, 0)
        Else S := DrCall0(OP_QDIR, Dev, Fid, 0, 0, 0, 0, 0, '', 0, 0);
        If S <> ST_SUCCESS Then Break;
        Q := 0;
        For K := 1 To RN Do
        Begin
          If Q + 13 > RLen Then Break;
          L := MbRsp[MbData + Q + 12];
          If Q + 13 + L > RLen Then Break;
          Nm[0] := Chr(L);
          Move(MbRsp[MbData + Q + 13], Nm[1], L);
          If Nm = C Then Found := True
          Else If (Best = '') And (UpStr(Nm) = UpStr(C)) Then Best := Nm;
          Q := Q + 13 + L;
        End;
        Inc(G);
      Until Found Or (G > 5000);
      DrCall0(OP_CLOSE, Dev, Fid, 0, 0, 0, 0, 0, '', 0, 0);
    End;
    If Found Or (Best = '') Then Cur := Cur + '\' + C
    Else Cur := Cur + '\' + Best;
    If (Not Found) And (Best = '') Then
    Begin
      { introuvable : le reste tel quel (nom a creer) }
      If Rest <> '' Then Cur := Cur + '\' + Rest;
      Rest := '';
    End;
  End;
  If Cur = '' Then Cur := '\';
  FixCase := Cur;
End;

{ DrCall0, puis un second essai avec la casse du client si le chemin est
  introuvable ; LastPath : chemin reellement employe }
Function DrCall(Op, Dev, Fid, A1, A2, A3, A4, A5 : LongInt; Path : String; PData, NData : LongInt) : LongInt;
Var S : LongInt; P2 : String; Try_ : Boolean;
Begin
  LastPath := Path;
  S := DrCall0(Op, Dev, Fid, A1, A2, A3, A4, A5, Path, PData, NData);
  Try_ := False;
  If (Path <> '') And (Path <> '\') Then
    If Op = OP_CREATE Then
      Try_ := (S = ST_NO_SUCH_FILE) Or (S = ST_NAME_NOT_FOUND) Or (S = ST_PATH_NOT_FOUND)
    Else If (Op = OP_SETINFO) And (A1 = FileRenameInformation) Then
      { FreeRDP rend STATUS_UNSUCCESSFUL quand le dossier de destination
        n'existe pas dans cette casse }
      Try_ := (S = ST_NO_SUCH_FILE) Or (S = ST_NAME_NOT_FOUND) Or (S = ST_PATH_NOT_FOUND) Or (S = ST_UNSUCCESSFUL)
    Else If (Op = OP_QDIR) And ((A1 And 1) <> 0) Then
      Try_ := (S = ST_NO_MORE_FILES) Or (S = ST_NO_SUCH_FILE) Or (S = ST_NAME_NOT_FOUND) Or (S = ST_PATH_NOT_FOUND);
  If Try_ Then
  Begin
    P2 := FixCase(Dev, Path);
    If P2 <> Path Then
    Begin
      LastPath := P2;
      S := DrCall0(Op, Dev, Fid, A1, A2, A3, A4, A5, P2, PData, NData);
    End;
  End;
  DrCall := S;
End;

{ NTSTATUS -> erreur d'OS/2 }
Function NtErr(S : LongInt) : LongInt;
Begin
  Case S Of
    ST_SUCCESS : NtErr := NO_ERROR;
    ST_NO_SUCH_FILE, ST_NAME_NOT_FOUND : NtErr := ERROR_FILE_NOT_FOUND;
    ST_PATH_NOT_FOUND, ST_NOT_A_DIRECTORY : NtErr := ERROR_PATH_NOT_FOUND;
    ST_ACCESS_DENIED, ST_CANNOT_DELETE, ST_FILE_IS_A_DIRECTORY, ST_DELETE_PENDING : NtErr := ERROR_ACCESS_DENIED;
    ST_NAME_COLLISION : NtErr := ERROR_FILE_EXISTS;
    ST_SHARING_VIOLATION : NtErr := ERROR_SHARING_VIOLATION;
    ST_DISK_FULL : NtErr := ERROR_DISK_FULL;
    ST_WRITE_PROTECTED : NtErr := ERROR_WRITE_PROTECT;
    ST_NAME_INVALID, ST_PATH_SYNTAX_BAD : NtErr := ERROR_INVALID_NAME;
    ST_DIR_NOT_EMPTY : NtErr := ERROR_DIR_NOT_EMPTY;
    ST_NO_MORE_FILES : NtErr := ERROR_NO_MORE_FILES;
    ST_INVALID_HANDLE : NtErr := ERROR_INVALID_HANDLE;
    ST_INVALID_PARAMETER : NtErr := ERROR_INVALID_PARAMETER;
    ST_NOT_SUPPORTED, ST_NOT_IMPLEMENTED : NtErr := ERROR_NOT_SUPPORTED;
    ST_NO_SUCH_DEVICE, ST_OFFLINE : NtErr := ERROR_NOT_READY;
    ST_TIMEOUT : NtErr := ERROR_UNEXP_NET_ERR;
  Else
    NtErr := ERROR_GEN_FAILURE;
  End;
End;

{ ==================================================================== }
{ Requetes composees                                                    }
{ ==================================================================== }

Procedure CacheDrop;
Begin
  CacheDrv := -1;
  RaH := -1;
End;

{ ecrire les donnees differees (boite aux lettres deja prise) }
Procedure WbFlush;
Var Done, C, K, St, R : LongInt;
Begin
  R := NO_ERROR;
  Done := 0;
  While Done < WbLen Do
  Begin
    C := WbLen - Done;
    St := DrCall(OP_WRITE, WbDev, WbFid, WbPos + Done, C, 0, 0, 0, '', LongInt(@WbBuf) + Done, C);
    If St <> ST_SUCCESS Then
    Begin
      R := NtErr(St);
      Break;
    End;
    K := MinL(RN, C);
    If K <= 0 Then
    Begin
      R := ERROR_DISK_FULL;
      Break;
    End;
    Done := Done + K;
  End;
  WbLen := 0;
  If R <> NO_ERROR Then
  Begin
    WbErr := R; WbErrH := WbH;
  End;
End;

{ erreur d'une ecriture differee du fichier H (rendue une fois) }
Function WbTake(H : LongInt) : LongInt;
Begin
  WbTake := NO_ERROR;
  If (WbErr <> NO_ERROR) And (WbErrH = H) Then
  Begin
    WbTake := WbErr;
    WbErr := NO_ERROR;
  End;
End;

Procedure DrClose(D, Fid : LongInt);
Begin
  DrCall(OP_CLOSE, Vols[D].Dev, Fid, 0, 0, 0, 0, 0, '', 0, 0);
End;

{ attributs, taille et heure d'un objet ouvert (CpAttr, CpSize, CpTime) }
Function InfoOf(D, Fid : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := DrCall(OP_QINFO, Vols[D].Dev, Fid, FileBasicInformation, 0, 0, 0, 0, '', 0, 0);
  If S <> ST_SUCCESS Then
  Begin
    InfoOf := S;
    Exit;
  End;
  CpAttr := RAttr And $37; CpTime := RTime; CpSize := 0;
  If (CpAttr And $10) = 0 Then
  Begin
    S := DrCall(OP_QINFO, Vols[D].Dev, Fid, FileStandardInformation, 0, 0, 0, 0, '', 0, 0);
    If S <> ST_SUCCESS Then
    Begin
      InfoOf := S;
      Exit;
    End;
    CpSize := RSize;
    If RDir <> 0 Then CpAttr := CpAttr Or $10;
  End;
  InfoOf := ST_SUCCESS;
End;

{ objet \Rel dans la derniere liste (3 s) : vrai s'il y est }
Function CacheHit(D : LongInt; Rel : String) : Boolean;
Var K, P, L : LongInt; Dir, Nm, S : String;
Begin
  CacheHit := False;
  If (CacheDrv <> D) Or (KTicks - CacheT > 3000) Or (Rel = '') Then Exit;
  K := Length(Rel);
  While (K > 0) And (Rel[K] <> '\') Do Dec(K);
  If K = 0 Then Dir := '' Else Dir := Copy(Rel, 1, K - 1);
  Nm := UpStr(Copy(Rel, K + 1, 255));
  If UpStr(Dir) <> CacheDir Then Exit;
  P := 0;
  While P + 13 <= CacheLen Do
  Begin
    L := CacheBuf[P + 12];
    If (L = 0) Or (P + 13 + L > CacheLen) Then Exit;
    S[0] := Chr(L);
    Move(CacheBuf[P + 13], S[1], L);
    If UpStr(S) = Nm Then
    Begin
      CpAttr := RL(LongInt(@CacheBuf[P])); CpSize := RL(LongInt(@CacheBuf[P + 4]));
      CpTime := RL(LongInt(@CacheBuf[P + 8]));
      CacheHit := True;
      Exit;
    End;
    P := P + 13 + L;
  End;
End;

{ consulter \Rel : 0, ERROR_FILE_NOT_FOUND, ERROR_PATH_NOT_FOUND... ;
  CpAttr, CpSize, CpTime }
Function StatPath(D : LongInt; Rel : String) : LongInt;
Var S, Fid : LongInt;
Begin
  StatRel := Rel;
  If Rel = '' Then
  Begin
    CpAttr := $10; CpSize := 0; CpTime := (1 Shl 21) Or (1 Shl 16);
    StatPath := NO_ERROR;
    Exit;
  End;
  If CacheHit(D, Rel) Then
  Begin
    StatPath := NO_ERROR;
    Exit;
  End;
  S := DrCall(OP_CREATE, Vols[D].Dev, 0, FILE_READ_ATTRIBUTES Or SYNCHRONIZE, FILE_OPEN, 0, 0, FILE_SHARE_RW,
              '\' + Rel, 0, 0);
  If S <> ST_SUCCESS Then
  Begin
    StatPath := NtErr(S);
    Exit;
  End;
  Fid := RFid;
  StatRel := Copy(LastPath, 2, 255);
  S := InfoOf(D, Fid);
  DrClose(D, Fid);
  StatPath := NtErr(S);
End;

{ ouvrir \Rel (Acc, Opt) et poser FileBasicInformation (heure DOS T, 0 :
  inchangee ; attributs d'OS/2 A, -1 : inchanges) }
Function SetBasic(D, Fid, T, A : LongInt) : LongInt;
Begin
  If A < 0 Then A := 0 Else A := A And $27;
  If A = 0 Then A := FILE_ATTRIBUTE_NORMAL;
  SetBasic := NtErr(DrCall(OP_SETINFO, Vols[D].Dev, Fid, FileBasicInformation, T, A, 0, 0, '', 0, 0));
End;

Function SetPathBasic(D : LongInt; Rel : String; T, A : LongInt) : LongInt;
Var S, Fid : LongInt;
Begin
  If Vols[D].RO Then
  Begin
    SetPathBasic := ERROR_WRITE_PROTECT;
    Exit;
  End;
  S := StatPath(D, Rel);
  If S <> NO_ERROR Then
  Begin
    SetPathBasic := S;
    Exit;
  End;
  { les dossiers n'ont pas d'heure modifiable chez tous les clients }
  If (CpAttr And $10) <> 0 Then
  Begin
    SetPathBasic := NO_ERROR;
    Exit;
  End;
  If A < 0 Then A := CpAttr;
  S := DrCall(OP_CREATE, Vols[D].Dev, 0, GENERIC_READ Or FILE_WRITE_ATTRIBUTES Or SYNCHRONIZE, FILE_OPEN,
              FILE_NON_DIRECTORY_FILE, 0, FILE_SHARE_RW, '\' + Rel, 0, 0);
  If S <> ST_SUCCESS Then
  Begin
    SetPathBasic := NtErr(S);
    Exit;
  End;
  Fid := RFid;
  CacheDrop;
  SetPathBasic := SetBasic(D, Fid, T, A);
  DrClose(D, Fid);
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

{ Chemin complet (R:\A\B) -> chemin dans le lecteur (A\B) }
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

{ comparaison avec jokers (sans casse), regles d'OS/2 (comme VBOXSF.IFS) }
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
      Vols[I].Used := False; Vols[I].RO := False;
    End;
    For I := 0 To MaxOpen - 1 Do Opens[I].Used := False;
    For I := 0 To MaxFind - 1 Do Finds[I].Used := False;
    MbState := 0; MbSeq := 0; SrvOn := False; SrvBeat := 0;
    DrBusy := False;
    CacheDrv := -1; CacheLen := 0; CacheT := 0; CacheDir := '';
    RaH := -1; RaLen := 0; WbLen := 0; WbErr := NO_ERROR; WbErrH := -1;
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
    flag 0 (FS_ATTACH) : attacher l'unite pDev ("R:") ; pParm :
    "\\CLIENT\nom" 0 "DeviceId" 0 "options" 0 (donne par RDPSRV) ;
    1 (FS_DETACH) : detacher (aucune requete au client : RDPSRV fait cet
    appel lui-meme, il ne pourrait pas y repondre) ;
    2 (FS_ATTACH_INFO) : pParm <- "\\CLIENT\nom" 0 "" 0 "" 0. }
Function FS_ATTACH(Flag, PDev, PVpfsd, PCdfsd, PParm, PLen : LongInt) : LongInt;
Var D, P, I, K, Dev : LongInt; Name, S, Opt : String;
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
        Dev := SVal(S);
        Opt := '';
        If (PLen <> 0) And (P - PParm < RL(PLen)) Then Opt := UpStr(GetZ(P));
        If (Copy(Name, 1, 2) <> '\\') Or (S = '') Or (Length(Name) > 100) Then
        Begin
          LastMsg := 'Les lecteurs du client sont attaches par le Serveur Bureau a distance (RDPSRV).';
          FS_ATTACH := ERROR_BAD_NET_NAME;
          Exit;
        End;
        K := Length(Name);
        While (K > 0) And (Name[K] <> '\') Do Dec(K);
        Vols[D].Used := True;
        Vols[D].RO := Pos('R', Opt) > 0;
        Vols[D].Dev := Dev;
        Vols[D].SpcT := 0;
        Vols[D].Unc := Name;
        Vols[D].Share := Copy(Name, K + 1, 63);
        If CacheDrv = D Then CacheDrop;
        LastMsg := '';
        FS_ATTACH := NO_ERROR;
      End;
    1 :
      Begin
        If Not Vols[D].Used Then
        Begin
          FS_ATTACH := ERROR_INVALID_DRIVE;
          Exit;
        End;
        For I := 0 To MaxOpen - 1 Do
          If Opens[I].Used And (Opens[I].Drv = D) Then Opens[I].Used := False;
        For I := 0 To MaxFind - 1 Do
          If Finds[I].Used And (Finds[I].Drv = D) Then
          Begin
            If Finds[I].Buf <> 0 Then DosFreeMem(Finds[I].Buf);
            Finds[I].Buf := 0;
            Finds[I].Used := False;
          End;
        If CacheDrv = D Then CacheDrop;
        Vols[D].Used := False;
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
        S := Vols[D].Unc;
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

{ ---------------------------------------------------------------------
  FS_OPENCREATE : ouvrir ou creer (usOpenFlag : bits 0-3 si le fichier
  existe : 0 echec, 1 ouvrir, 2 remplacer ; bits 4-7 s'il n'existe pas :
  0 echec, 1 creer) -> une IRP_MJ_CREATE (disposition FILE_OPEN,
  FILE_CREATE, FILE_OPEN_IF, FILE_OVERWRITE ou FILE_OVERWRITE_IF), puis
  FileBasicInformation et FileStandardInformation. }
Function FS_OPENCREATE(Pcdfsi, Pcdfsd, PName, ICurDirEnd, Psffsi, Psffsd, OpenMode, OpenFlag,
                       PAction, Attr, PEABuf, PGenFlag : LongInt) : LongInt;
Var D, R, H, I, IfEx, IfNew, Disp, Acc, S, Fid, Info, Act, A : LongInt; Rel : String; Wr, RoProbe : Boolean;
Begin
  D := -1;
  If Psffsi <> 0 Then D := RL(Psffsi + 4);
  If (D < 0) Or (D >= MaxNd) Then D := -1
  Else If Not Vols[D].Used Then D := -1;
  If D < 0 Then D := DrvOf(Pcdfsi, PName);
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
  If Length(Rel) > 250 Then
  Begin
    FS_OPENCREATE := ERROR_FILENAME_EXCED_RANGE;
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
  Wr := ((OpenMode And 7) <> 0) Or (IfEx = 2);
  RoProbe := False;
  If Vols[D].RO Then
  Begin
    If Wr Or (IfEx = 0) Then
    Begin
      FS_OPENCREATE := ERROR_WRITE_PROTECT;
      Exit;
    End;
    { ouvrir ou creer en lecture seule : ouvrir seulement }
    If IfNew = 1 Then RoProbe := True;
    IfNew := 0;
  End;
  If IfEx = 0 Then Disp := FILE_CREATE
  Else If IfEx = 1 Then
  Begin
    If IfNew = 1 Then Disp := FILE_OPEN_IF Else Disp := FILE_OPEN;
  End
  Else If IfNew = 1 Then Disp := FILE_OVERWRITE_IF
  Else Disp := FILE_OVERWRITE;
  If Wr Then Acc := GENERIC_READ Or GENERIC_WRITE Or SYNCHRONIZE
  Else Acc := GENERIC_READ Or SYNCHRONIZE;
  A := Attr And $27;
  If Disp <> FILE_OPEN Then A := A Or $20;
  If A = 0 Then A := FILE_ATTRIBUTE_NORMAL;
  DrEnter;
  If Wr Or (Disp <> FILE_OPEN) Then CacheDrop;
  S := DrCall(OP_CREATE, Vols[D].Dev, 0, Acc, Disp, FILE_NON_DIRECTORY_FILE Or FILE_SYNCHRONOUS_IO_NONALERT, A,
              FILE_SHARE_RW, '\' + Rel, 0, 0);
  Fid := RFid; Info := RN;
  If S = ST_SUCCESS Then
  Begin
    S := InfoOf(D, Fid);
    If (S = ST_SUCCESS) And ((CpAttr And $10) <> 0) Then S := ST_FILE_IS_A_DIRECTORY;
    If S <> ST_SUCCESS Then DrClose(D, Fid);
  End;
  DrLeave;
  If S = ST_SUCCESS Then R := NO_ERROR
  Else If (S = ST_NAME_COLLISION) And (IfEx = 0) Then R := ERROR_OPEN_FAILED
  Else If RoProbe And ((S = ST_NO_SUCH_FILE) Or (S = ST_NAME_NOT_FOUND)) Then R := ERROR_WRITE_PROTECT
  Else R := NtErr(S);
  If (R = ERROR_FILE_EXISTS) And (IfEx = 0) Then R := ERROR_OPEN_FAILED;
  If R = NO_ERROR Then
  Begin
    Opens[H].Used := True; Opens[H].Drv := D; Opens[H].Wr := Wr;
    Opens[H].Fid := Fid;
    Opens[H].Size := CpSize; Opens[H].Attr := CpAttr And $37;
    WL(Psffsd, H + 1);
    WL(Psffsd + 4, SFD_MAGIC);
    WL(Psffsi + 8, CpTime); WL(Psffsi + 12, CpTime); WL(Psffsi + 16, CpTime);
    WL(Psffsi + 20, Opens[H].Size);
    WL(Psffsi + 24, 0);
    WL(Psffsi + 52, Opens[H].Attr);
    If (Info = FILE_CREATED) Or (Disp = FILE_CREATE) Then Act := 2
    Else If IfEx = 2 Then Act := 3
    Else Act := 1;
    If PAction <> 0 Then WL(PAction, Act);
    If PGenFlag <> 0 Then WL(PGenFlag, 0);
  End;
  FS_OPENCREATE := R;
End;

Function FS_CLOSE(CType, IOFlag, Psffsi, Psffsd : LongInt) : LongInt;
Var H, D, R : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then
  Begin
    FS_CLOSE := ERROR_INVALID_HANDLE;
    Exit;
  End;
  R := NO_ERROR;
  DrEnter;                                       { vide l'ecriture differee }
  R := WbTake(H);
  If CType = 2 Then
  Begin
    D := Opens[H].Drv;
    Opens[H].Used := False;
    WL(Psffsd + 4, 0);
    If Vols[D].Used Then DrClose(D, Opens[H].Fid);
    If Opens[H].Wr Then CacheDrop;
    If RaH = H Then RaH := -1;
    If WbErrH = H Then WbErr := NO_ERROR;
  End;
  DrLeave;
  FS_CLOSE := R;
End;

Function FS_READ(Psffsi, Psffsd, PData, PLen, IOFlag : LongInt) : LongInt;
Var H, D, Pos0, N0, Done, C, K, St, R, P : LongInt;
Begin
  Done := 0; R := NO_ERROR;
  N0 := 0;
  If PLen <> 0 Then N0 := RL(PLen);
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else
  Begin
    D := Opens[H].Drv;
    Pos0 := RL(Psffsi + 24);
    DrEnter;
    While Done < N0 Do
    Begin
      P := Pos0 + Done;
      { dans la lecture anticipee }
      If (RaH = H) And (P >= RaPos) And (P < RaPos + RaLen) Then
      Begin
        K := MinL(N0 - Done, RaPos + RaLen - P);
        MoveMem(LongInt(@RaBuf) + P - RaPos, PData + Done, K);
        Done := Done + K;
        Continue;
      End;
      { fin du fichier deja vue par la lecture anticipee }
      If (RaH = H) And (RaLen < DrMax) And (P = RaPos + RaLen) Then Break;
      C := MinL(N0 - Done, DrMax);
      If C < DrMax Then
      Begin
        { petite lecture : 60 Ko demandes, gardes pour les suivantes }
        St := DrCall(OP_READ, Vols[D].Dev, Opens[H].Fid, P, DrMax, 0, 0, 0, '', 0, 0);
        RaH := -1;
        If St = ST_END_OF_FILE Then Break;
        If St <> ST_SUCCESS Then
        Begin
          R := NtErr(St);
          Break;
        End;
        K := MinL(MinL(RN, RLen), DrMax);
        If K <= 0 Then Break;
        MoveMem(LongInt(@MbRsp) + MbData, LongInt(@RaBuf), K);
        RaH := H; RaPos := P; RaLen := K;
        Continue;
      End;
      St := DrCall(OP_READ, Vols[D].Dev, Opens[H].Fid, Pos0 + Done, C, 0, 0, 0, '', 0, 0);
      If St = ST_END_OF_FILE Then Break;
      If St <> ST_SUCCESS Then
      Begin
        R := NtErr(St);
        Break;
      End;
      K := MinL(MinL(RN, RLen), C);
      If K <= 0 Then Break;
      MoveMem(LongInt(@MbRsp) + MbData, PData + Done, K);
      Done := Done + K;
      If K < C Then Break;
    End;
    DrLeave;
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
  N0 := 0;
  If PLen <> 0 Then N0 := RL(PLen);
  H := OpenOf(Psffsd);
  If H < 0 Then R := ERROR_INVALID_HANDLE
  Else If Not Opens[H].Wr Then R := ERROR_ACCESS_DENIED
  Else
  Begin
    D := Opens[H].Drv;
    Pos0 := RL(Psffsi + 24);
    DrEnter0;
    CacheDrop;
    { ecriture differee d'un autre fichier, non contigue ou trop grande : videe }
    If (WbLen > 0) And ((WbH <> H) Or (Pos0 <> WbPos + WbLen) Or (WbLen + N0 > DrMax)) Then WbFlush;
    R := WbTake(H);
    If (R = NO_ERROR) And (N0 > 0) And (N0 < DrMax) Then
    Begin
      If WbLen = 0 Then
      Begin
        WbH := H; WbDev := Vols[D].Dev; WbFid := Opens[H].Fid; WbPos := Pos0;
      End;
      MoveMem(PData, LongInt(@WbBuf) + WbLen, N0);
      WbLen := WbLen + N0;
      Done := N0;
    End;
    While (R = NO_ERROR) And (Done < N0) Do
    Begin
      C := MinL(N0 - Done, DrMax);
      St := DrCall(OP_WRITE, Vols[D].Dev, Opens[H].Fid, Pos0 + Done, C, 0, 0, 0, '', PData + Done, C);
      If St <> ST_SUCCESS Then
      Begin
        R := NtErr(St);
        Break;
      End;
      K := MinL(RN, C);
      If K <= 0 Then
      Begin
        R := ERROR_DISK_FULL;
        Break;
      End;
      Done := Done + K;
      If K < C Then Break;
    End;
    DrLeave;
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
  Else If Len < 0 Then R := ERROR_INVALID_PARAMETER
  Else
  Begin
    D := Opens[H].Drv;
    DrEnter;
    CacheDrop;
    R := NtErr(DrCall(OP_SETINFO, Vols[D].Dev, Opens[H].Fid, FileEndOfFileInformation, Len, 0, 0, 0, '', 0, 0));
    DrLeave;
    If R = NO_ERROR Then
    Begin
      Opens[H].Size := Len;
      WL(Psffsi + 20, Len);
    End;
  End;
  FS_NEWSIZE := R;
End;

Function FS_COMMIT(CType, IOFlag, Psffsi, Psffsd : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := OpenOf(Psffsd);
  If H < 0 Then FS_COMMIT := ERROR_INVALID_HANDLE
  Else
  Begin
    DrEnter;                                     { vide l'ecriture differee }
    FS_COMMIT := WbTake(H);
    DrLeave;
  End;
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
  Else If Vols[Opens[H].Drv].RO Then R := ERROR_WRITE_PROTECT
  Else
  Begin
    D := Opens[H].Drv;
    T := (RW(PData + 8) Shl 16) Or RW(PData + 10);
    A := Opens[H].Attr;
    If CbData >= 24 Then A := RL(PData + 20);
    DrEnter;
    CacheDrop;
    R := SetBasic(D, Opens[H].Fid, T, A);
    DrLeave;
    If R = NO_ERROR Then
    Begin
      If T <> 0 Then WL(Psffsi + 16, T);
      Opens[H].Attr := A And $27;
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
  T := 0; A := -1;
  If (Flag And 1) <> 0 Then
  Begin
    If CbData < 22 Then
    Begin
      FS_PATHINFO := ERROR_BUFFER_OVERFLOW;
      Exit;
    End;
    T := (RW(PData + 8) Shl 16) Or RW(PData + 10);
    If CbData >= 24 Then A := RL(PData + 20);
  End;
  DrEnter;
  If (Flag And 1) = 0 Then
  Begin
    R := StatPath(D, Rel);
    If R = NO_ERROR Then R := PutStatus(PData, CbData, Level, CpAttr, CpSize, CpTime);
  End
  Else If Rel = '' Then R := ERROR_ACCESS_DENIED
  Else R := SetPathBasic(D, Rel, T, A);
  DrLeave;
  FS_PATHINFO := R;
End;

Function FS_FILEATTRIBUTE(Flag, Pcdfsi, Pcdfsd, PName, ICurDirEnd, PAttr : LongInt) : LongInt;
Var D, R, A : LongInt; Rel : String;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    FS_FILEATTRIBUTE := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  A := 0;
  If (Flag And 1) <> 0 Then A := RW(PAttr);
  DrEnter;
  If (Flag And 1) = 0 Then
  Begin
    R := StatPath(D, Rel);
    If R = NO_ERROR Then WW(PAttr, CpAttr And $37);
  End
  Else If Rel = '' Then R := ERROR_ACCESS_DENIED
  Else R := SetPathBasic(D, Rel, 0, A);
  DrLeave;
  FS_FILEATTRIBUTE := R;
End;

{ y a-t-il autre chose que . et .. dans le dossier ouvert Fid ? }
Function DirHasFiles(D, Fid : LongInt; Rel : String) : Boolean;
Var S, P, L, K, Guard : LongInt; Nm, Mask : String;
Begin
  DirHasFiles := True;
  If Rel = '' Then Mask := '\*' Else Mask := '\' + Rel + '\*';
  Guard := 0;
  Repeat
    If Guard = 0 Then S := DrCall(OP_QDIR, Vols[D].Dev, Fid, 1, 0, 0, 0, 0, Mask, 0, 0)
    Else S := DrCall(OP_QDIR, Vols[D].Dev, Fid, 0, 0, 0, 0, 0, '', 0, 0);
    If (S = ST_NO_MORE_FILES) Or ((Guard = 0) And ((S = ST_NO_SUCH_FILE) Or (S = ST_NAME_NOT_FOUND))) Then
    Begin
      DirHasFiles := False;
      Exit;
    End;
    If S <> ST_SUCCESS Then Exit;
    P := 0;
    For K := 1 To RN Do
    Begin
      If P + 13 > RLen Then Break;
      L := MbRsp[MbData + P + 12];
      If P + 13 + L > RLen Then Break;
      Nm[0] := Chr(L);
      Move(MbRsp[MbData + P + 13], Nm[1], L);
      If (Nm <> '.') And (Nm <> '..') And (Nm <> '') Then Exit;
      P := P + 13 + L;
    End;
    Inc(Guard);
  Until Guard > 8;
End;

{ supprimer un fichier ou un dossier vide : ouvrir avec l'acces DELETE,
  FileDispositionInformation, fermer (le client supprime a la fermeture) }
Function RemovePath(D : LongInt; Rel : String; Dir : Boolean) : LongInt;
Var R, S, Fid, Opt : LongInt;
Begin
  If (Rel = '') Or HasWild(Rel) Then
  Begin
    RemovePath := ERROR_ACCESS_DENIED;
    Exit;
  End;
  If Vols[D].RO Then
  Begin
    RemovePath := ERROR_WRITE_PROTECT;
    Exit;
  End;
  DrEnter;
  CacheDrop;
  R := StatPath(D, Rel);
  If (R = ERROR_FILE_NOT_FOUND) And Dir Then R := ERROR_PATH_NOT_FOUND;
  If R = NO_ERROR Then
  Begin
    { comme HPFS : pas de dossier par DosDelete, ni de fichier en lecture seule }
    If Dir <> ((CpAttr And $10) <> 0) Then
    Begin
      If Dir Then R := ERROR_PATH_NOT_FOUND Else R := ERROR_ACCESS_DENIED;
    End
    Else If Not Dir And ((CpAttr And 1) <> 0) Then R := ERROR_ACCESS_DENIED
    Else
    Begin
      If Dir Then Opt := FILE_DIRECTORY_FILE Else Opt := FILE_NON_DIRECTORY_FILE;
      { FreeRDP 2 (Linux) trouve un dossier sans tenir compte de la casse
        mais garde le chemin demande, qu'il ne sait ensuite ni lister ni
        supprimer : chemin refait avec la casse du client }
      If Dir Then Rel := Copy(FixCase(Vols[D].Dev, '\' + StatRel), 2, 255) Else Rel := StatRel;
      S := DrCall(OP_CREATE, Vols[D].Dev, 0, DELETE_ACC Or FILE_READ_ATTRIBUTES Or SYNCHRONIZE Or FILE_LIST_DIRECTORY,
                  FILE_OPEN, Opt, 0, FILE_SHARE_RW Or 4, '\' + Rel, 0, 0);
      R := NtErr(S);
      If S = ST_SUCCESS Then
      Begin
        Fid := RFid;
        { un dossier non vide n'est pas supprime (certains clients le
          videraient) ; chemin avec la casse du client (LastPath) }
        If Dir And DirHasFiles(D, Fid, Copy(LastPath, 2, 255)) Then R := ERROR_ACCESS_DENIED
        Else R := NtErr(DrCall(OP_SETINFO, Vols[D].Dev, Fid, FileDispositionInformation, 1, 0, 0, 0, '', 0, 0));
        DrClose(D, Fid);
      End;
      If R = ERROR_DIR_NOT_EMPTY Then R := ERROR_ACCESS_DENIED;
    End;
  End;
  DrLeave;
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
Var D, R, S : LongInt; Rel : String;
Begin
  D := DrvOf(Pcdfsi, PName);
  If D < 0 Then
  Begin
    FS_MKDIR := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PName);
  If (Rel = '') Or HasWild(Rel) Or (Length(Rel) > 250) Then
  Begin
    FS_MKDIR := ERROR_ACCESS_DENIED;
    Exit;
  End;
  If Vols[D].RO Then
  Begin
    FS_MKDIR := ERROR_WRITE_PROTECT;
    Exit;
  End;
  DrEnter;
  CacheDrop;
  S := DrCall(OP_CREATE, Vols[D].Dev, 0, GENERIC_READ Or GENERIC_WRITE Or SYNCHRONIZE, FILE_CREATE,
              FILE_DIRECTORY_FILE Or FILE_SYNCHRONOUS_IO_NONALERT, FILE_ATTRIBUTE_DIRECTORY, FILE_SHARE_RW,
              '\' + Rel, 0, 0);
  If S = ST_SUCCESS Then DrClose(D, RFid);
  R := NtErr(S);
  If (R = ERROR_FILE_EXISTS) Or (R = ERROR_GEN_FAILURE) Then R := ERROR_ACCESS_DENIED;
  DrLeave;
  FS_MKDIR := R;
End;

{ renommer ou deplacer dans le meme lecteur : FileRenameInformation }
Function FS_MOVE(Pcdfsi, Pcdfsd, PSrc, ISrcEnd, PDst, IDstEnd, Flags : LongInt) : LongInt;
Var D, R, S, Fid : LongInt; Src, Dst : String;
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
  If (Src = '') Or (Dst = '') Or HasWild(Src) Or HasWild(Dst) Or (Length(Dst) > 250) Then
  Begin
    FS_MOVE := ERROR_ACCESS_DENIED;
    Exit;
  End;
  If Vols[D].RO Then
  Begin
    FS_MOVE := ERROR_WRITE_PROTECT;
    Exit;
  End;
  DrEnter;
  CacheDrop;
  R := StatPath(D, Src);
  If R = NO_ERROR Then
  Begin
    { casse du client (voir RemovePath) }
    If (CpAttr And $10) <> 0 Then Src := Copy(FixCase(Vols[D].Dev, '\' + StatRel), 2, 255) Else Src := StatRel;
    { la destination ne doit pas exister (sauf le meme nom, autre casse) }
    If (UpStr(Src) <> UpStr(Dst)) And (StatPath(D, Dst) = NO_ERROR) Then R := ERROR_ACCESS_DENIED
    Else
    Begin
      S := DrCall(OP_CREATE, Vols[D].Dev, 0, DELETE_ACC Or FILE_READ_ATTRIBUTES Or SYNCHRONIZE, FILE_OPEN, 0, 0,
                  FILE_SHARE_RW Or 4, '\' + Src, 0, 0);
      R := NtErr(S);
      If S = ST_SUCCESS Then
      Begin
        Fid := RFid;
        R := NtErr(DrCall(OP_SETINFO, Vols[D].Dev, Fid, FileRenameInformation, 0, 0, 0, 0, '\' + Dst, 0, 0));
        DrClose(D, Fid);
      End;
      If R = ERROR_FILE_EXISTS Then R := ERROR_ACCESS_DENIED;
    End;
  End;
  DrLeave;
  FS_MOVE := R;
End;

Function FS_COPY(Flag, Pcdfsi, Pcdfsd, PSrc, ISrcEnd, PDst, IDstEnd, NameType : LongInt) : LongInt;
Begin
  FS_COPY := ERROR_NOT_SUPPORTED;                  { le noyau copie lui-meme }
End;

{ verifier un repertoire courant (flag 0) }
Function FS_CHDIR(Flag, Pcdfsi, Pcdfsd, PDir, ICurDirEnd : LongInt) : LongInt;
Var D, R : LongInt; Rel : String;
Begin
  FS_CHDIR := NO_ERROR;
  If Flag <> 0 Then Exit;
  D := DrvOf(Pcdfsi, PDir);
  If D < 0 Then
  Begin
    FS_CHDIR := ERROR_INVALID_DRIVE;
    Exit;
  End;
  Rel := RelOf(PDir);
  DrEnter;
  R := StatPath(D, Rel);
  If (R = NO_ERROR) And ((CpAttr And $10) = 0) Then R := ERROR_PATH_NOT_FOUND;
  If R = ERROR_FILE_NOT_FOUND Then R := ERROR_PATH_NOT_FOUND;
  DrLeave;
  FS_CHDIR := R;
End;

{ ---- recherches : le dossier est lu en entier (IRP_MN_QUERY_DIRECTORY,
  FileDirectoryInformation, masque *) dans un tampon de la recherche ;
  enregistrements : attributs, taille, heure DOS, nom (chaine Pascal) ---- }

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
Var D, S, P, P0, K, Q, L, Fid, Guard, T, A, Sz : LongInt; Nm, Mask, Rel2 : String; Ok : Boolean;
Begin
  D := Finds[F].Drv;
  S := DrCall(OP_CREATE, Vols[D].Dev, 0, FILE_LIST_DIRECTORY Or FILE_READ_ATTRIBUTES Or SYNCHRONIZE, FILE_OPEN,
              FILE_DIRECTORY_FILE Or FILE_SYNCHRONOUS_IO_NONALERT, 0, FILE_SHARE_RW, '\' + Rel, 0, 0);
  If S <> ST_SUCCESS Then
  Begin
    S := NtErr(S);
    If (S = ERROR_FILE_NOT_FOUND) Or (S = ERROR_GEN_FAILURE) Then S := ERROR_PATH_NOT_FOUND;
    ListDir := S;
    Exit;
  End;
  Fid := RFid;
  { casse du client (FixCase) ; FreeRDP 2 ouvre sans erreur un dossier
    ecrit dans une autre casse, mais la liste echoue : DrCall la refait }
  Rel2 := Copy(LastPath, 2, 255);
  T := (1 Shl 21) Or (1 Shl 16);
  { heure du dossier pour . et .. }
  If Rel <> '' Then
    If DrCall(OP_QINFO, Vols[D].Dev, Fid, FileBasicInformation, 0, 0, 0, 0, '', 0, 0) = ST_SUCCESS Then T := RTime;
  P := 0; Finds[F].N := 0;
  { . et .. dans un sous-dossier (comme HPFS) }
  If Rel <> '' Then
  Begin
    FindPut(F, P, $10, 0, T, '.');
    FindPut(F, P, $10, 0, T, '..');
  End;
  P0 := P;
  If Rel2 = '' Then Mask := '\*' Else Mask := '\' + Rel2 + '\*';
  Ok := True;
  Guard := 0;
  Repeat
    If Guard = 0 Then S := DrCall(OP_QDIR, Vols[D].Dev, Fid, 1, 0, 0, 0, 0, Mask, 0, 0)
    Else S := DrCall(OP_QDIR, Vols[D].Dev, Fid, 0, 0, 0, 0, 0, '', 0, 0);
    If S = ST_NO_MORE_FILES Then Break;
    If (Guard = 0) And ((S = ST_NO_SUCH_FILE) Or (S = ST_NAME_NOT_FOUND)) Then Break;
    If S <> ST_SUCCESS Then
    Begin
      Ok := False;
      Break;
    End;
    Q := 0;
    For K := 1 To RN Do
    Begin
      If Q + 13 > RLen Then Break;
      L := MbRsp[MbData + Q + 12];
      If Q + 13 + L > RLen Then Break;
      Nm[0] := Chr(L);
      Move(MbRsp[MbData + Q + 13], Nm[1], L);
      A := RL(LongInt(@MbRsp) + MbData + Q) And $37;
      Sz := RL(LongInt(@MbRsp) + MbData + Q + 4);
      If (A And $10) <> 0 Then Sz := 0;
      If (Nm <> '') And (Nm <> '.') And (Nm <> '..') Then
        FindPut(F, P, A, Sz, RL(LongInt(@MbRsp) + MbData + Q + 8), Nm);
      Q := Q + 13 + L;
    End;
    Inc(Guard);
  Until (Guard > 40000) Or (P + 300 > FindCap);
  DrClose(D, Fid);
  { fin de la liste : enregistrement de nom vide }
  If P + 13 <= FindCap Then FillMem(Finds[F].Buf + P, 13, 0);
  Finds[F].Pos := 0;
  If Ok Then
  Begin
    { copie pour les FS_PATHINFO qui suivent }
    If P - P0 <= CacheCap Then
    Begin
      MoveMem(Finds[F].Buf + P0, LongInt(@CacheBuf), P - P0);
      CacheLen := P - P0;
      CacheDir := UpStr(Rel);
      CacheDrv := D;
      CacheT := KTicks;
    End;
    ListDir := NO_ERROR;
  End
  Else ListDir := NtErr(S);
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
  A := 0; Sz := 0; T := 0;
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
  If (F < 0) Or (Length(Dir) > 240) Then
  Begin
    WL(PcMatch, 0);
    If F < 0 Then FS_FINDFIRST := ERROR_TOO_MANY_OPEN_FILES Else FS_FINDFIRST := ERROR_FILENAME_EXCED_RANGE;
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
  DrEnter;
  R := ListDir(F, Dir);
  DrLeave;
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

{ niveau 1 : FSALLOCATE (FileFsFullSizeInformation, sinon
  FileFsSizeInformation, de la racine) ; niveau 2 : FSINFO (nom du
  volume : le nom du lecteur chez le client) }
Function FS_FSINFO(Flag, HVpb, PData, CbData, Level : LongInt) : LongInt;
Var D, R, S, I, Fid, Spu, Bps, Tot, Fre, U : LongInt; Nm : String;
Begin
  D := HVpb;
  If (D < 0) Or (D >= MaxNd) Then D := -1
  Else If Not Vols[D].Used Then D := -1;
  If D < 0 Then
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
    WL(PData, $52440000 Or (Vols[D].Dev And $FFFF));
    Nm := UpStr(Copy(Vols[D].Share, 1, 11));
    WB(PData + 4, Length(Nm));
    For I := 1 To Length(Nm) Do WB(PData + 4 + I, Ord(Nm[I]));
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
  DrEnter;
  S := DrCall(OP_CREATE, Vols[D].Dev, 0, FILE_LIST_DIRECTORY Or FILE_READ_ATTRIBUTES Or SYNCHRONIZE, FILE_OPEN,
              FILE_DIRECTORY_FILE, 0, FILE_SHARE_RW, '\', 0, 0);
  R := NtErr(S);
  If S = ST_SUCCESS Then
  Begin
    Fid := RFid;
    S := DrCall(OP_QVOL, Vols[D].Dev, Fid, FileFsFullSizeInformation, 0, 0, 0, 0, '', 0, 0);
    If S <> ST_SUCCESS Then S := DrCall(OP_QVOL, Vols[D].Dev, Fid, FileFsSizeInformation, 0, 0, 0, 0, '', 0, 0);
    R := NtErr(S);
    If S = ST_SUCCESS Then
    Begin
      { octets par unite d'allocation du client (FreeRDP sous Linux :
        4096 secteurs d'un octet), ramenes a des secteurs de 512 octets }
      Spu := RTime; Bps := RDir; Tot := RAttr; Fre := RSize;
      If (Bps < 1) Or (Bps > 65536) Then Bps := 512;
      If (Spu < 1) Or (Spu > 65536) Then Spu := 8;
      U := Spu * Bps;
      If (U < 1) Or (U > 16777216) Then U := 4096;
      Bps := 512;
      If U >= 512 Then Spu := U Div 512
      Else
      Begin
        Spu := 1;
        Tot := (Tot Div 512) * U; Fre := (Fre Div 512) * U;
      End;
      WL(PData, 0);
      WL(PData + 4, Spu);
      WL(PData + 8, Tot);
      WL(PData + 12, Fre);
      WW(PData + 16, Bps);
      Vols[D].CSpc := Spu; Vols[D].CTot := Tot;
      Vols[D].CFree := Fre; Vols[D].CBps := Bps;
      Vols[D].SpcT := KTicks;
    End;
    DrClose(D, Fid);
  End;
  DrLeave;
  { client injoignable : l'unite reste attachee (valeurs nulles) }
  If R <> NO_ERROR Then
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

{ ==================================================================== }
{ Cote serveur (RDPSRV)                                                 }
{ ==================================================================== }

{ requete en attente -> PBuf (Cb octets au plus) ; rend sa longueur, 0 s'il
  n'y en a pas. Chaque appel dit aussi que RDPSRV est la. }
Function RdpdrNext(PBuf, Cb : LongInt) : LongInt;
Var N : LongInt;
Begin
  If Not InitDone Then FS_INIT(0, 0, 0);
  RdpdrNext := 0;
  SrvBeat := KTicks;
  If (MbState <> 1) Or (PBuf = 0) Then Exit;
  N := MbData + RL(LongInt(@MbReq) + 36);
  If (N > Cb) Or (N > MbCap) Then Exit;
  MoveMem(LongInt(@MbReq), PBuf, N);
  MbState := 2;
  RdpdrNext := N;
End;

{ reponse a la requete prise (numero de sequence en tete) ; rend 1 si elle
  est acceptee }
Function RdpdrDone(PBuf, Len : LongInt) : LongInt;
Begin
  RdpdrDone := 0;
  SrvBeat := KTicks;
  If (MbState <> 2) Or (PBuf = 0) Or (Len < MbData) Or (Len > MbCap) Then Exit;
  If RL(PBuf) <> RL(LongInt(@MbReq)) Then Exit;
  MoveMem(PBuf, LongInt(@MbRsp), Len);
  If RL(LongInt(@MbRsp) + 36) > Len - MbData Then WL(LongInt(@MbRsp) + 36, Len - MbData);
  MbState := 3;
  RdpdrDone := 1;
End;

{ On = 1 : session avec des lecteurs ; 0 : fin de session (la requete en
  cours echoue tout de suite) }
Function RdpdrOnline(On_ : LongInt) : LongInt;
Begin
  If Not InitDone Then FS_INIT(0, 0, 0);
  SrvOn := On_ <> 0;
  SrvBeat := KTicks;
  If Not SrvOn Then
    If (MbState = 1) Or (MbState = 2) Then MbState := 4;
  RdpdrOnline := 1;
End;

{ unites attachees (bit 0 = A:) }
Function RdpdrDrives : LongInt;
Var I, M : LongInt;
Begin
  If Not InitDone Then FS_INIT(0, 0, 0);
  M := 0;
  For I := 0 To MaxNd - 1 Do If Vols[I].Used Then M := M Or (1 Shl I);
  RdpdrDrives := M;
End;

{ texte de la derniere erreur (ASCIIZ, Cb octets au plus) ; rend sa longueur }
Function RdpdrLastError(PBuf, Cb : LongInt) : LongInt;
Begin
  If (PBuf <> 0) And (Cb > 0) Then PutZ(PBuf, LastMsg, Cb);
  RdpdrLastError := Length(LastMsg);
End;

Exports
  FS_ATTACH, FS_ATTRIBUTE, FS_CHDIR, FS_CHGFILEPTR, FS_CLOSE, FS_COMMIT, FS_COPY, FS_DELETE,
  FS_EXIT, FS_FILEATTRIBUTE, FS_FILEINFO, FS_FINDCLOSE, FS_FINDFIRST, FS_FINDFROMNAME,
  FS_FINDNEXT, FS_FLUSHBUF, FS_FSCTL, FS_FSINFO, FS_INIT, FS_MKDIR, FS_MOUNT, FS_MOVE,
  FS_NAME, FS_NEWSIZE, FS_OPENCREATE, FS_PATHINFO, FS_READ, FS_RMDIR, FS_SHUTDOWN, FS_WRITE,
  RdpdrNext Name 'RDPDRNEXT',
  RdpdrDone Name 'RDPDRDONE',
  RdpdrOnline Name 'RDPDRONLINE',
  RdpdrDrives Name 'RDPDRDRIVES',
  RdpdrLastError Name 'RDPDRLASTERROR';

BEGIN
  InitDone := False;
  FS_INIT(0, 0, 0);
END.
